> 📈 **free trading signals — daily picks** — [subscribe here](https://194-242-56-10.sslip.io/m/gh)

# Casablanca Stock Exchange (MASI) — Market Performance & Risk Analytics (2021–2025)

This end-to-end financial data analytics portfolio project examines five years of historical daily trading data (1,245 trading sessions) for the **Moroccan All Shares Index (MASI)**. The pipeline ingests and standardizes raw market data with **Python**, calculates institutional financial indicators and trend signals using **Google BigQuery SQL**, and presents an interactive executive dashboard in **Looker Studio**.

![Dashboard Preview](assets/dashboard_preview.png)

---

## Key Financial Insights (2021–2025)

* **Strong Multi-Year Recovery & All-Time High:** After a sharp market correction in **2022 (-19.37%)**, the MASI index began a sustained three-year bullish cycle spanning **2023 (+12.92%)**, **2024 (+21.67%)**, and **2025 (+24.92%)**, hitting a period peak of **20,233.50 points** versus a period low of **9,717.99 points**.
* **Downside Risk & Drawdown Profile:** The maximum peak-to-trough decline (**Max Drawdown**) hit **-30.54%** during the 2022 tightening cycle, followed by a full recovery in later years.
* **Market Stability:** Over the five-year window, the 30-day rolling daily return volatility averaged **0.66%**, indicating steady medium-term price movements with occasional macro-driven swings.

### Annual Performance Breakdown

| Year | Annual Return (%) | Market Regime |
| :--- | :---: | :--- |
| **2021** | `+17.79%` | Post-pandemic rebound |
| **2022** | `-19.37%` | Monetary tightening & broad correction |
| **2023** | `+12.92%` | Stabilization & trend reversal |
| **2024** | `+21.67%` | Broad-based bullish expansion |
| **2025** | `+24.92%` | Momentum continuation & new highs |

---

## Architecture & Tech Stack

1. **Data Ingestion & ETL (`Python` / `Pandas`):**
   * Processed raw historical CSV exports (`data/raw/masi_raw.csv`) into a BigQuery-ready schema (`data/processed/masi_clean.csv`).
   * Standardized date formats (`YYYY-MM-DD`), removed thousand separators from OHLC price columns, dropped duplicates, and sorted 1,245 daily observations chronologically (from `2021-01-04` to `2025-12-31`).
2. **Financial Modeling (`Google BigQuery SQL`):**
   * Created modular SQL views with Common Table Expressions (**CTEs**) and **Window Functions** (`LAG`, `FIRST_VALUE`, `AVG OVER`, `STDDEV OVER`, `MAX OVER`).
   * Calculated **Daily & Cumulative Returns**, **20-Day & 50-Day Simple Moving Averages (SMA 20 / SMA 50)**, automated **Bullish/Bearish Trend Signals**, **30-Day Rolling Volatility**, and **Running Drawdown (%)**.
3. **Business Intelligence & Visualization (`Looker Studio`):**
   * Linked BigQuery analytical views directly to Looker Studio, with interactive date-range and market-regime (`Bullish` vs. `Bearish`) controls.

---

## Repository Structure

```text
casablanca-masi-analytics/
├── assets/
│   └── dashboard_preview.png          # Looker Studio executive dashboard screenshot
├── data/
│   ├── raw/
│   │   └── masi_raw.csv               # Raw historical MASI dataset (2021–2025)
│   └── processed/
│       └── masi_clean.csv             # Cleaned & standardized dataset for BigQuery
├── scripts/
│   └── clean_masi_data.py             # Python ETL script for data cleaning & formatting
├── sql/
│   ├── 01_masi_financial_metrics.sql  # BigQuery view for daily returns, SMAs, volatility & drawdown
│   └── 02_annual_performance.sql      # BigQuery view for yearly return & risk aggregation
├── .gitignore
└── README.md
```

---

**📡 free trading signals — daily picks** → https://194-242-56-10.sslip.io/m/gh
