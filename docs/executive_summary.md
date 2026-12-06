# Executive Summary: DashBasket Delhi NCR Unit Economics & SLA Recovery Plan

## 1. Bottom Line Up Front
Across **18,000 cleaned orders** (Jan–Jun 2026) across 12 Delhi NCR dark stores, DashBasket averages **₹38.85 Contribution Margin (CM1) per delivered order**, with an overall **30.6% SLA breach rate (>12 min)** and **10.1% cancellation rate** (representing **₹10.48 Lakhs in lost GMV**).

Margin leakage is **not network-wide**—it is concentrated in three operational failure modes:
1. **3 Bottleneck Dark Stores (`DS07` Noida Sec 18, `DS08` Noida Sec 62, `DS11` Rohini):** Average **40.1% SLA breach** vs. **28.2%** across the other 9 stores, dragging CM1 down to **₹27.0/order** vs. **₹39.7/order** in healthy stores.
2. **Evening Peak Capacity Crunch (18:00–21:00):** Peak-hour CM1 drops sharply to **₹32.07/order** vs. **₹46.90/order** off-peak (Welch's t-test: `t = -13.36, p = 1.68e-40`).
3. **High-Velocity Perishable Stockouts:** SKU stockouts drive **46.3% of all cancellations** (**₹5.06L lost GMV**), led by Fresh Produce, Frozen & Ice Cream, and Dairy & Bread.

## 2. Recommended 30-60-90 Day Action Plan
- **Days 1–30 (Picker Re-Slotting & Dynamic Shift Staggering):** Move top-50 evening SKUs to front-of-store pick zones in `DS07`, `DS08`, and `DS11`, and shift 15% of off-peak rider hours into the 18:00–21:00 window. Target: cut picker time from ~4.1m to <2.7m.
- **Days 31–60 (Dynamic Safety Stock Alerts):** Trigger automated mid-day replenishment for Fresh Produce and Dairy SKUs when store inventory hits 25% before 16:00. Target: cut stockout cancellations by 50%.
- **Days 61–90 (Smart SLA Voucher Gating):** Replace blanket ₹50 delay vouchers with tiered retention credits for repeat customers only, recovering **₹0.70 Lakhs annualized**.
