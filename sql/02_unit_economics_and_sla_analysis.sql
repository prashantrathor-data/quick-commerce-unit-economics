-- ============================================================================
-- 02_unit_economics_and_sla_analysis.sql
-- Purpose: Executive SQL queries for dark store benchmarking, SLA leakage,
--          peak-hour bottlenecks, and category cancellation loss.
-- ============================================================================

-- Query 1: Dark Store Unit Economics & SLA Leaderboard (with Window Ranking)
WITH store_perf AS (
    SELECT
        ds.store_id,
        ds.store_name,
        ds.city_zone,
        ds.cluster_type,
        COUNT(*) AS total_orders,
        SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END) AS delivered_orders,
        ROUND(100.0 * SUM(CASE WHEN o.order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancel_rate_pct,
        ROUND(100.0 * SUM(CASE WHEN o.order_status = 'Delivered' AND o.sla_breached = 1 THEN 1 ELSE 0 END)
            / NULLIF(SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END), 0), 2) AS sla_breach_pct,
        ROUND(AVG(CASE WHEN o.order_status = 'Delivered' THEN o.total_delivery_min END), 2) AS avg_delivery_min,
        ROUND(AVG(o.picker_time_min), 2) AS avg_picker_min,
        ROUND(AVG(CASE WHEN o.order_status = 'Delivered' THEN o.net_order_value END), 2) AS avg_order_value_inr,
        ROUND(SUM(o.cm1_inr) / NULLIF(SUM(CASE WHEN o.order_status = 'Delivered' THEN 1 ELSE 0 END), 0), 2) AS cm1_per_delivered_order,
        ROUND(SUM(o.cm1_inr), 2) AS total_cm1_inr,
        ROUND(SUM(o.sla_voucher_cost_inr), 2) AS total_voucher_leakage_inr
    FROM v_orders_clean o
    JOIN dark_stores ds ON o.store_id = ds.store_id
    GROUP BY ds.store_id, ds.store_name, ds.city_zone, ds.cluster_type
)
SELECT
    *,
    RANK() OVER (ORDER BY cm1_per_delivered_order DESC) AS profitability_rank,
    RANK() OVER (ORDER BY sla_breach_pct DESC) AS worst_sla_rank
FROM store_perf
ORDER BY cm1_per_delivered_order DESC;

-- Query 2: Peak vs Off-Peak SLA & Contribution Margin Gap
SELECT
    CASE WHEN is_peak_hour = 1 THEN 'Peak (8-10 AM, 6-9 PM)' ELSE 'Off-Peak' END AS demand_window,
    COUNT(*) AS total_orders,
    ROUND(100.0 * SUM(CASE WHEN order_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS cancel_rate_pct,
    ROUND(100.0 * SUM(sla_breached) / NULLIF(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END), 0), 2) AS sla_breach_pct,
    ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN total_delivery_min END), 2) AS avg_delivery_min,
    ROUND(AVG(rider_payout_inr), 2) AS avg_rider_payout_inr,
    ROUND(SUM(cm1_inr) / NULLIF(SUM(CASE WHEN order_status = 'Delivered' THEN 1 ELSE 0 END), 0), 2) AS cm1_per_order_inr
FROM v_orders_clean
GROUP BY is_peak_hour;

-- Query 3: Cancellation Root-Cause GMV & Cost Leakage
SELECT
    cancellation_reason,
    COUNT(*) AS cancelled_orders,
    ROUND(100.0 * COUNT(*) / SUM(COUNT(*)) OVER (), 1) AS share_of_cancels_pct,
    ROUND(SUM(gross_merchandise_value), 2) AS lost_gmv_inr,
    ROUND(SUM(rider_payout_inr + packaging_cost_inr), 2) AS sunk_fulfillment_loss_inr
FROM v_orders_clean
WHERE order_status = 'Cancelled'
GROUP BY cancellation_reason
ORDER BY lost_gmv_inr DESC;

-- Query 4: Category-Level Stockout & Margin Efficiency
SELECT
    primary_category,
    COUNT(*) AS total_orders,
    ROUND(100.0 * SUM(CASE WHEN cancellation_reason = 'SKU Stockout' THEN 1 ELSE 0 END) / COUNT(*), 2) AS stockout_cancel_pct,
    ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN gross_margin_inr END), 2) AS avg_gross_margin_inr,
    ROUND(AVG(CASE WHEN order_status = 'Delivered' THEN cm1_inr END), 2) AS avg_cm1_inr
FROM v_orders_clean
GROUP BY primary_category
ORDER BY stockout_cancel_pct DESC;
