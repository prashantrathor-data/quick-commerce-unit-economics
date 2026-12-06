"""
DashBasket Quick-Commerce Unit Economics & SLA Leakage Analysis
Runs SQLite cleaning views, statistical hypothesis tests (Welch's t-test),
and exports clean KPI tables and charts.
"""
import sqlite3
import pandas as pd
from scipy import stats

def run_pipeline(db_path="../data/clean/quick_commerce.db"):
    conn = sqlite3.connect(db_path)
    df = pd.read_sql_query("SELECT * FROM v_orders_clean", conn)
    delivered = df[df["order_status"] == "Delivered"]

    peak_cm1 = delivered[delivered["is_peak_hour"] == 1]["cm1_inr"]
    offpeak_cm1 = delivered[delivered["is_peak_hour"] == 0]["cm1_inr"]
    t_stat, p_val = stats.ttest_ind(peak_cm1, offpeak_cm1, equal_var=False)

    print(f"Total Clean Orders: {len(df):,}")
    print(f"Delivered Orders:   {len(delivered):,}")
    print(f"Cancel Rate:        {(df['order_status']=='Cancelled').mean()*100:.2f}%")
    print(f"SLA Breach Rate:    {delivered['sla_breached'].mean()*100:.2f}%")
    print(f"Avg CM1 / Order:    INR {delivered['cm1_inr'].mean():.2f}")
    print(f"Peak vs Off-Peak CM1 Welch t-test: t={t_stat:.2f}, p={p_val:.4e}")
    conn.close()

if __name__ == "__main__":
    run_pipeline()
