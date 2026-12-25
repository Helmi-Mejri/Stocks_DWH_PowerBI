# Tunisian Equity Market Intelligence: BVMT Stocks Data Warehouse

Business Intelligence project on the Tunis Stock Exchange (BVMT).
The project loads daily stock prices from four CSV files into a SQL Server star-schema
data warehouse, cleans the data with an SSIS package, and presents the results in a
Power BI dashboard.

Tunis Business School, academic year 2026-2027.
Team: Arij Ben Aicha, Emna Nait Ibourk, Helmi Mejri, Hiba Souissi.

## Project structure

| Folder | Contents |
|---|---|
| `data_raw/` | Original source CSV files: `ALL_DATA.csv` (daily prices), `sotcks_list.csv` (stock list), `stocks_market_cap.csv` (market cap), `tunisia.csv` (market and sector metadata) |
| `dw_design/` | Star schema diagram and document, data dictionary, measure definitions, SQL scripts (`Stocks_DWH_Create_FINAL .sql` creates the database and tables, `profiling_raw_data_script .sql` profiles staged data, `Validate_Stocks_DWH.sql` checks the loaded warehouse) |
| `etl/` | SSIS solution `Stocks_DWH_ETL/`, database backup `Stocks_DWH.bak`, ETL report |
| `dashboard/` | Power BI file `BVMT.pbix`, Video Preview (see Dashboard preview below), DAX measures list `DAX_Measures.pdf` |
| `report/` | Use case proposal and insights report |
| `presentation/` | Final presentation slides |

## Data warehouse

The warehouse name is `Stocks_DWH`. It uses a star schema:

- **Dimensions:** `Dim_Date`, `Dim_Sector`, `Dim_Company`, `Dim_TradingStatus`
- **Fact table:** `Fact_TradingDaily` (daily trading data per company: open, high, low,
  close, volume, estimated traded value)
- **Staging tables:** `stg_Prices`, `stg_StocksList`, `stg_MarketCap`, `stg_Metadata`
- **Reject table:** `Rejected_Prices` (rows rejected by the ETL rules)

Key facts after the load:

- 187,987 price rows staged, 185,865 rows loaded into `Fact_TradingDaily`, 27 rows rejected.
- 88 companies, 15 sectors (14 sectors plus Unknown), 4,748 dates (2010-01-01 to 2022-12-31).

## Dashboard preview
[▶ Watch the dashboard preview](https://drive.google.com/file/d/1uv4Eh6pNl96zpKTVNn2hfzWX0P5kwoM6/view?usp=sharing)

## Key insights

- **Market activity:** estimated traded value fell from 2,313.5 MTND in 2010 to 875.0 MTND
  in 2019, then rose to 1,112.3 MTND in 2022 (+27.1% vs 2019, still below 2010).
  Active tickers grew from 57 in 2010 to 83 in 2022. Full-period estimated traded value
  is 16.90 billion TND.
- **Sector concentration:** Finance is the largest sector, with 35.6% of full-period
  traded value and 50.4% of market capitalisation. 20 tickers have an Unknown sector in
  the source metadata.
- **Liquidity:** CC is the most liquid stock with at least 252 sessions
  (about 403,000 TND per day), followed by SFBT (376,000) and SAH (303,000).
- **Leadership rotation:** the top annual return changed every year (AMS 2010, ICF 2018,
  SERVI 2020, AETEC 2022). Over the full period, MGR had the highest compounded price
  return (357.2%, excluding flagged days).
- **Concentration:** the mean daily top-five share of traded value was 58.2% over the
  period and 61.2% in 2022, above the provisional 60% level.
- **Risk:** defensive stocks had lower median annualised volatility (25.8% vs 28.2%) and
  smaller median drawdown (-58.6% vs -71.6%) than cyclical stocks.
- **Seasonality:** February had the highest mean daily traded value (6.04 MTND);
  August had the lowest (3.84 MTND).
- **Diversification:** Consumer durables and Process industries had the lowest sector
  correlation (-0.13); a simple equal-weight pair had 16.0% annualised volatility,
  against 29.7% and 16.1% for the two sectors alone.

All figures come from the project's CSVs and are descriptive. They do not prove causality
or form an investment recommendation. See `report/Insights_Report.pdf` for the full answers
to the 12 project questions.

## Tools used

- **SQL Server** and **SSMS** for the database
- **Visual Studio** with SQL Server Integration Services (SSIS) for the ETL package
- **Power BI Desktop** for the dashboard (3 report pages, 44 DAX measures)

## How to run

1. **Restore the backup (fastest):** in SSMS, restore `etl/Stocks_DWH.bak` as `Stocks_DWH`.
2. **Or rebuild from scratch:**
   - Run `dw_design/Stocks_DWH_Create_FINAL .sql` in SSMS. It drops and recreates `Stocks_DWH`.
   - Open `etl/Stocks_DWH_ETL/Stocks_DWH_ETL.slnx` in Visual Studio.
   - Edit the four CSV connection managers in `Package.dtsx` so they point to your copy
     of `data_raw/`.
   - Check the OLE DB connection `localhost.Stocks_DWH`, then run the package.
3. **Open the dashboard:** open `dashboard/BVMT.pbix` in Power BI Desktop and press
   **Refresh**. The model connects to the `Stocks_DWH` database.

See `etl/Stocks_DWH_ETL/README.md` for the full ETL steps, package order, and row-count
reconciliation.
