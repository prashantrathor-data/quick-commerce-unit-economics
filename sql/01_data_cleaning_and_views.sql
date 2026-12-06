-- ============================================================================
-- 01_data_cleaning_and_views.sql
-- Purpose: Deduplicate webhook retries, normalize category casing, fix
--          negative picker_time anomalies, and compute order-level P&L view.
-- ============================================================================

DROP VIEW IF EXISTS v_orders_clean;

CREATE VIEW v_orders_clean AS
WITH deduplicated AS (
    SELECT
        *,
        ROW_NUMBER() OVER (PARTITION BY order_id ORDER BY order_timestamp ASC) AS rn
    FROM orders_raw
),
standardized AS (
    SELECT
        order_id,
        customer_id,
        store_id,
        order_timestamp,
        SUBSTR(order_timestamp, 1, 7) AS order_month,
        CAST(STRFTIME('%H', order_timestamp) AS INTEGER) AS order_hour,
        delivered_timestamp,
        CASE LOWER(TRIM(primary_category))
            WHEN 'dairy & bread' THEN 'Dairy & Bread'
            WHEN 'fresh produce' THEN 'Fresh Produce'
            WHEN 'snacks & beverages' THEN 'Snacks & Beverages'
            WHEN 'personal care' THEN 'Personal Care'
            WHEN 'home & kitchen' THEN 'Home & Kitchen'
            WHEN 'packaged staples' THEN 'Packaged Staples'
            WHEN 'frozen & ice cream' THEN 'Frozen & Ice Cream'
            ELSE primary_category
        END AS primary_category,
        item_count,
        gross_merchandise_value,
        discount_inr,
        delivery_fee_inr,
        handling_fee_inr,
        net_order_value,
        cogs_inr,
        rider_payout_inr,
        packaging_cost_inr,
        payment_gateway_fee_inr,
        sla_voucher_cost_inr,
        distance_km,
        ABS(picker_time_min) AS picker_time_min,
        rider_wait_min,
        total_delivery_min,
        order_status,
        COALESCE(cancellation_reason, 'None') AS cancellation_reason,
        sla_breached,
        is_peak_hour,
        COALESCE(rider_id, 'UNASSIGNED') AS rider_id
    FROM deduplicated
    WHERE rn = 1
)
SELECT
    s.*,
    -- Gross Margin (Revenue - COGS) for delivered orders, 0 for cancelled
    CASE
        WHEN s.order_status = 'Delivered' THEN ROUND(s.net_order_value - s.cogs_inr, 2)
        ELSE 0.0
    END AS gross_margin_inr,
    -- Contribution Margin 1 (CM1 = Gross Margin - Variable Fulfillment & SLA Costs)
    CASE
        WHEN s.order_status = 'Delivered' THEN ROUND(
            (s.net_order_value - s.cogs_inr)
            - (s.rider_payout_inr + s.packaging_cost_inr + s.payment_gateway_fee_inr + s.sla_voucher_cost_inr),
            2
        )
        ELSE ROUND(-(s.rider_payout_inr + s.packaging_cost_inr), 2)
    END AS cm1_inr
FROM standardized s;
