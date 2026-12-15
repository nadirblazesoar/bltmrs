CREATE OR REPLACE VIEW `masi_analytics.vw_masi_metrics` AS
WITH base_calculations AS (
  SELECT
    trade_date,
    EXTRACT(YEAR FROM trade_date) AS trade_year,
    EXTRACT(MONTH FROM trade_date) AS trade_month,
    open_price,
    high_price,
    low_price,
    close_price,

    -- 1. العائد اليومي (%) مقارنة بيوم التداول السابق
    ROUND(
      (close_price - LAG(close_price) OVER (ORDER BY trade_date))
      / NULLIF(LAG(close_price) OVER (ORDER BY trade_date), 0) * 100,
      4
    ) AS daily_return_pct,

    -- 2. العائد التراكمي (%) منذ أول يوم في الفترة (2021-01-04)
    ROUND(
      (close_price - FIRST_VALUE(close_price) OVER (ORDER BY trade_date))
      / NULLIF(FIRST_VALUE(close_price) OVER (ORDER BY trade_date), 0) * 100,
      2
    ) AS cumulative_return_pct,

    -- 3. المتوسطات المتحركة لـ 20 يوم و 50 يوم
    ROUND(
      AVG(close_price) OVER (
        ORDER BY trade_date
        ROWS BETWEEN 19 PRECEDING AND CURRENT ROW
      ),
      2
    ) AS sma_20,

    ROUND(
      AVG(close_price) OVER (
        ORDER BY trade_date
        ROWS BETWEEN 49 PRECEDING AND CURRENT ROW
      ),
      2
    ) AS sma_50,

    -- 4. أعلى قمة وصل ليها المؤشر من البداية حتى لكل تاريخ (لحساب Drawdown)
    MAX(close_price) OVER (
      ORDER BY trade_date
      ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS running_peak,

    -- 5. مدى التذبذب اليومي بين أعلى وأدنى سعر (%)
    ROUND((high_price - low_price) / NULLIF(open_price, 0) * 100, 2) AS intraday_range_pct

  FROM `masi_analytics.raw_masi_daily`
)

SELECT
  trade_date,
  trade_year,
  trade_month,
  open_price,
  high_price,
  low_price,
  close_price,
  daily_return_pct,
  cumulative_return_pct,
  sma_20,
  sma_50,

  -- إشارة الاتجاه العام للسوق (Trend Signal)
  CASE
    WHEN sma_20 > sma_50 THEN 'Bullish (Uptrend)'
    WHEN sma_20 < sma_50 THEN 'Bearish (Downtrend)'
    ELSE 'Neutral'
  END AS market_trend,

  -- 6. التقلب المتحرك لـ 30 يوم (Rolling 30-Day Volatility)
  ROUND(
    STDDEV(daily_return_pct) OVER (
      ORDER BY trade_date
      ROWS BETWEEN 29 PRECEDING AND CURRENT ROW
    ),
    4
  ) AS rolling_volatility_30d,

  running_peak,

  -- 7. نسبة الانخفاض من القمة (Drawdown %)
  ROUND((close_price - running_peak) / NULLIF(running_peak, 0) * 100, 2) AS drawdown_pct,

  intraday_range_pct

FROM base_calculations;