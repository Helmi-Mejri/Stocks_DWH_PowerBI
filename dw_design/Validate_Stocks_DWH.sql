USE [Stocks_DWH];
SET NOCOUNT ON;
SELECT COUNT_BIG(*) AS AcceptedRows, COUNT(DISTINCT Company_key) AS Tickers,
 COUNT(DISTINCT Date_key) AS ObservedDates, SUM(Volume) AS Shares,
 SUM(Traded_Value) AS EstimatedValueTND,
 SUM(CAST(Outlier_Flag AS bigint)) AS FlaggedJumps,
 SUM(CASE WHEN Traded_Flag=0 THEN 1 ELSE 0 END) AS NoTrades
FROM dbo.Fact_TradingDaily;
SELECT COUNT_BIG(*) AS RejectedRows FROM dbo.Rejected_Prices;
SELECT COUNT_BIG(*) AS RawRows FROM dbo.stg_Prices;
SELECT COUNT_BIG(*) AS UniqueRawRows FROM (SELECT DISTINCT * FROM dbo.stg_Prices) x;
SELECT Sector_Name_EN, COUNT(DISTINCT f.Company_key) AS Tickers, COUNT_BIG(*) AS FactRows,
 SUM(f.Traded_Value) AS EstValueTND FROM dbo.Fact_TradingDaily f JOIN dbo.Dim_Sector s ON s.Sector_key=f.Sector_key GROUP BY Sector_Name_EN;
SELECT SUM(Market_Cap_MTND) AS SnapshotMTND FROM dbo.Dim_Company;
SELECT Date_key,Company_key,COUNT(*) AS Duplicates FROM dbo.Fact_TradingDaily GROUP BY Date_key,Company_key HAVING COUNT(*)>1;
SELECT COUNT_BIG(*) AS OHLCInconsistencies FROM dbo.Fact_TradingDaily WHERE Close_Price>High_Price OR Close_Price<Low_Price;
-- Reference: 185865 rows, 88 tickers, 3236 sessions, 2700033606 shares, 27 rejects.
-- ETL report says 58 flagged moves; independent source reproduction gives 56; verify actual backup.
