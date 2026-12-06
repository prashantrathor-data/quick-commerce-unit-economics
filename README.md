# Quick-Commerce Unit Economics & SLA Analysis (Delhi NCR)

Analysis of 18,000 orders across 12 Delhi NCR dark stores (Jan-Jun 2026) to diagnose why per-order contribution margin (CM1) stayed stuck at ₹38.85 despite growing order volume.

## Problem Statement
10-minute delivery platforms lose margin fast when peak-hour SLA breaches trigger delay vouchers and SKU stockouts cause cancellations. I modeled store-level P&L, picker bottlenecks, and cancellation loss across 5 relational tables (`orders`, `dark_stores`, `sku_catalog`, `order_items`, `rider_shifts`).

## Key Findings
- **3 bottleneck stores drive most of the drag:** `DS07` (Noida Sec 18), `DS08` (Noida Sec 62), and `DS11` (Rohini) average **40.1% SLA breaches** vs. **28.2%** across the remaining 9 stores, creating a **₹12.7/order CM1 gap**.
- **Peak-hour margin drop is statistically significant:** Orders during 8-10 AM and 6-9 PM average **₹32.07 CM1** vs. **₹46.90** off-peak (Welch's t-test, `p < 0.001`).
- **Stockouts are the #1 cancellation driver:** SKU stockouts cause **46.3% of all cancellations** (₹5.06L lost GMV), mostly in Fresh Produce, Frozen, and Dairy.

<img src="charts/01_margin_waterfall.png" alt="CM1 Waterfall" width="750">

<img src="charts/02_store_sla_vs_margin.png" alt="Store SLA vs Margin" width="750">

## Tools Used
- **SQL (SQLite):** Webhook deduplication (`ROW_NUMBER()`), text normalization, store benchmarking views, window rankings.
- **Python:** `pandas`, `scipy.stats` (Welch's t-test), `matplotlib` / `seaborn`.
- **Dashboard:** Interactive HTML + Chart.js dashboard (`dashboard/quick_commerce_dashboard.html`) with zone filters and a margin recovery simulator.

## How to Run
Run the analysis script from the `python/` directory: `python3 analysis_and_charts.py`
