USE Stocks_DWH;
GO

SELECT 'stg_Prices' AS tbl, COUNT(*) AS n FROM dbo.stg_Prices
UNION ALL SELECT 'stg_StocksList', COUNT(*) FROM dbo.stg_StocksList
UNION ALL SELECT 'stg_MarketCap',  COUNT(*) FROM dbo.stg_MarketCap
UNION ALL SELECT 'stg_Metadata',   COUNT(*) FROM dbo.stg_Metadata;

SELECT
  SUM(CASE WHEN NULLIF(LTRIM(RTRIM([Open])),  '') IS NULL THEN 1 ELSE 0 END) AS missing_open,
  SUM(CASE WHEN NULLIF(LTRIM(RTRIM([High])),  '') IS NULL THEN 1 ELSE 0 END) AS missing_high,
  SUM(CASE WHEN NULLIF(LTRIM(RTRIM([Low])),   '') IS NULL THEN 1 ELSE 0 END) AS missing_low,
  SUM(CASE WHEN NULLIF(LTRIM(RTRIM([Close])), '') IS NULL THEN 1 ELSE 0 END) AS missing_close,
  SUM(CASE WHEN NULLIF(LTRIM(RTRIM([Volume])),'') IS NULL THEN 1 ELSE 0 END) AS missing_volume
FROM dbo.stg_Prices;

SELECT (SELECT COUNT(*) FROM dbo.stg_Prices) AS total_rows,
       (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM dbo.stg_Prices) d) AS distinct_rows,
       (SELECT COUNT(*) FROM dbo.stg_Prices)
     - (SELECT COUNT(*) FROM (SELECT DISTINCT * FROM dbo.stg_Prices) d) AS duplicate_rows;

SELECT [Ticker], COUNT(*) - COUNT(DISTINCT [Date]) AS duplicate_rows
FROM dbo.stg_Prices GROUP BY [Ticker]
HAVING COUNT(*) > COUNT(DISTINCT [Date])
ORDER BY duplicate_rows DESC;

SELECT COUNT(*) AS bad_dates FROM dbo.stg_Prices WHERE TRY_CONVERT(DATE, [Date], 23) IS NULL;

SELECT MIN(TRY_CONVERT(DATE,[Date],23)) AS first_date, MAX(TRY_CONVERT(DATE,[Date],23)) AS last_date,
       COUNT(DISTINCT [Date]) AS distinct_dates, COUNT(DISTINCT [Ticker]) AS tickers
FROM dbo.stg_Prices;

SELECT * FROM dbo.stg_Prices
WHERE DATENAME(WEEKDAY, TRY_CONVERT(DATE,[Date],23)) IN ('Saturday','Sunday');

SELECT COUNT(*) AS rows_with_missing_price
FROM (SELECT DISTINCT * FROM dbo.stg_Prices) d
WHERE NULLIF(LTRIM(RTRIM([Open])),'') IS NULL OR NULLIF(LTRIM(RTRIM([High])),'') IS NULL
   OR NULLIF(LTRIM(RTRIM([Low])),'')  IS NULL OR NULLIF(LTRIM(RTRIM([Close])),'') IS NULL;

SELECT COUNT(*) AS valid_rows
FROM (SELECT DISTINCT * FROM dbo.stg_Prices) d
WHERE NULLIF(LTRIM(RTRIM([Open])),'') IS NOT NULL AND NULLIF(LTRIM(RTRIM([High])),'') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM([Low])),'')  IS NOT NULL AND NULLIF(LTRIM(RTRIM([Close])),'') IS NOT NULL;

SELECT COUNT(*) AS zero_volume
FROM (SELECT DISTINCT * FROM dbo.stg_Prices) d
WHERE TRY_CAST(NULLIF(LTRIM(RTRIM([Volume])),'') AS BIGINT) = 0;

SELECT SUM(CASE WHEN TRY_CAST([Close] AS FLOAT) > TRY_CAST([High] AS FLOAT) + 0.000001 THEN 1 ELSE 0 END) AS close_above_high,
       SUM(CASE WHEN TRY_CAST([Close] AS FLOAT) < TRY_CAST([Low]  AS FLOAT) - 0.000001 THEN 1 ELSE 0 END) AS close_below_low
FROM (SELECT DISTINCT * FROM dbo.stg_Prices) d
WHERE NULLIF(LTRIM(RTRIM([High])),'') IS NOT NULL AND NULLIF(LTRIM(RTRIM([Low])),'') IS NOT NULL
  AND NULLIF(LTRIM(RTRIM([Close])),'') IS NOT NULL;
;WITH p AS (
  SELECT [Ticker], TRY_CONVERT(DATE,[Date],23) AS d, TRY_CAST([Close] AS FLOAT) AS c
  FROM (SELECT DISTINCT * FROM dbo.stg_Prices) x
  WHERE NULLIF(LTRIM(RTRIM([Open])),'') IS NOT NULL AND NULLIF(LTRIM(RTRIM([High])),'') IS NOT NULL
    AND NULLIF(LTRIM(RTRIM([Low])),'')  IS NOT NULL AND NULLIF(LTRIM(RTRIM([Close])),'') IS NOT NULL),
r AS (SELECT [Ticker], d, c, c / NULLIF(LAG(c) OVER (PARTITION BY [Ticker] ORDER BY d), 0) - 1 AS ret FROM p)
SELECT COUNT(*) AS moves_over_30pct FROM r WHERE ABS(ret) > 0.30;

SELECT DISTINCT p.[Ticker] FROM dbo.stg_Prices p
LEFT JOIN dbo.stg_Metadata m ON m.[ticker] = p.[Ticker] WHERE m.[ticker] IS NULL ORDER BY 1;

SELECT m.[ticker] FROM dbo.stg_Metadata m
LEFT JOIN (SELECT DISTINCT [Ticker] FROM dbo.stg_Prices) p ON p.[Ticker] = m.[ticker]
WHERE p.[Ticker] IS NULL;

SELECT [name], COUNT(*) AS n_tickers FROM dbo.stg_Metadata GROUP BY [name] HAVING COUNT(*) > 1;

SELECT [sector], COUNT(*) AS n FROM dbo.stg_Metadata GROUP BY [sector] ORDER BY n DESC;

SELECT [market], COUNT(*) AS n FROM dbo.stg_Metadata GROUP BY [market];

SELECT MIN(TRY_CAST([Market Cap] AS FLOAT)) AS min_cap, MAX(TRY_CAST([Market Cap] AS FLOAT)) AS max_cap
FROM dbo.stg_MarketCap;
GO