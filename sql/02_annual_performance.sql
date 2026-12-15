CREATE OR REPLACE VIEW `masi_analytics.vw_masi_annual_summary` AS
WITH yearly_bounds AS (
  SELECT DISTINCT
    trade_year,
    FIRST_VALUE(close_price) OVER (PARTITION BY trade_year ORDER BY trade_date ASC) AS year_open_close,
    FIRST_VALUE(close_price) OVER (PARTITION BY trade_year ORDER BY trade_date DESC) AS year_end_close
  FROM `masi_analytics.vw_masi_metrics`
)

SELECT
  m.trade_year,
  COUNT(*) AS trading_days,
  ROUND(MIN(m.close_price), 2) AS yearly_low,
  ROUND(MAX(m.close_price), 2) AS yearly_high,
  ROUND(MAX(y.year_end_close), 2) AS year_end_close,
  ROUND((MAX(y.year_end_close) - MAX(y.year_open_close)) / NULLIF(MAX(y.year_open_close), 0) * 100, 2) AS annual_return_pct,
  ROUND(AVG(m.rolling_volatility_30d), 4) AS avg_volatility_30d,
  ROUND(MIN(m.drawdown_pct), 2) AS max_drawdown_pct
FROM `masi_analytics.vw_masi_metrics` m
JOIN yearly_bounds y
  ON m.trade_year = y.trade_year
GROUP BY m.trade_year
ORDER BY m.trade_year ASC;