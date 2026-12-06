# DashBasket — Quick-Commerce Dark Store Unit Economics & SLA Leakage Analytics

An end-to-end **Operations & P&L Data Analytics** project diagnosing 12-minute delivery SLA breaches, SKU stockout cancellations, and per-order contribution margin (CM1) compression across a 12-store Delhi NCR quick-commerce network.

## Business Problem
Quick-commerce platforms operate on razor-thin unit economics. While top-line order volume grew steadily across Jan–Jun 2026 (18,000 orders), network Contribution Margin (CM1) stagnated at **₹38.85/order** due to elevated evening SLA breaches (**30.6%**) and cancellations (**10.1%**, costing **₹10.48L in lost GMV**).

## Tech Stack & Architecture
- **Data Cleaning & Warehousing:** SQLite + SQL (`ROW_NUMBER()` deduplication, casing standardization, anomaly repair, analytical views)
- **Statistical Analysis & Visualization:** Python (`pandas`, `numpy`, `scipy.stats`, `matplotlib`, `seaborn`)
- **Interactive BI Dashboard:** Standalone HTML + Chart.js with zone filtering & What-If Margin Simulator

## Key Analytical Findings
- **Localized Bottlenecks:** 3 of 12 stores (`DS07` Noida Sec 18, `DS08` Noida Sec 62, `DS11` Rohini) average **40.1% SLA breach** vs. **28.2%** at healthy stores, creating a **₹12.7/order** CM1 gap.
- **Statistically Significant Peak Margin Drag:** Peak-hour (8–10 AM, 6–9 PM) orders earn **₹32.07 CM1** vs. **₹46.90** off-peak (Welch's t-test, `p = 1.68e-40`).
- **Stockout Leakage:** SKU stockouts account for **46.3% of all cancellations** (**₹5.06L lost GMV**), concentrated in Fresh Produce, Frozen, and Dairy.

## Repository Structure
```text
quick_commerce_unit_economics/
├── data/
│   ├── raw/          # 5 relational raw CSV tables (with realistic data quality issues)
│   └── clean/        # Cleaned CSV exports + SQLite database (quick_commerce.db)
├── sql/
│   ├── 01_data_cleaning_and_views.sql
│   └── 02_unit_economics_and_sla_analysis.sql
├── python/
│   └── analysis_and_charts.py
├── charts/           # 4 publication-grade PNG charts
├── dashboard/
│   └── quick_commerce_dashboard.html
├── docs/
│   └── executive_summary.md
└── README.md
```

## Resume Bullet Points (Copy-Paste Ready)
- **Quick-Commerce Unit Economics & SLA Diagnostics (SQL, Python, BI Dashboard):** Built an end-to-end relational analytics pipeline across 18,000+ orders and 5 tables (SQLite/SQL CTEs & window functions), identifying 3 bottleneck dark stores driving a **₹12.7/order** CM1 gap and **₹10.48L** in cancellation GMV loss.
- Validated peak-hour contribution margin compression via Welch's t-test (`p < 0.001`) and built an interactive HTML BI dashboard with a What-If Margin Recovery Simulator projecting annualized profit recovery through shift re-staggering and perishable safety-stock alerts.
