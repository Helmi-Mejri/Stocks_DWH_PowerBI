# Tunisian Equity Market Intelligence: Phase 2 (Data Warehouse and ETL)

Tunis Business School, academic year 2026-2027. Supervisor: Dr. Sabrine Benzarti.
Team: Arij Ben Aicha, Emna Nait Ibourk, Helmi Mejri, Hiba Souissi.

This package builds the data warehouse `Stocks_DWH` (SQL Server) and loads it
from four CSV files with one SSIS package.

## 1. Contents

| File | Purpose |
|---|---|
| `Stocks_DWH_Create_FINAL.sql` | Creates the database, 4 staging tables, 4 dimensions, the fact table, the reject table, keys and constraints |
| `profiling_raw_data_script.sql` | Data profiling queries (run after staging is loaded) |
| `Package.dtsx` | SSIS package: staging, reset, 4 dimension loads, fact load |
| `Stocks_DWH_1.bak` | Backup of the loaded warehouse |
| `Star_schema__document.pdf` | Star schema diagram, grain, measures, hierarchies |
| `BI_data_dictionary.pdf` | Data dictionary (table, column, type, description, source column) |
| `Measure_definitions.pdf` | One page of measure definitions |
| `ETL_Report.pdf` | Control flow, data flows, cleaning rules, row-count reconciliation |

## 2. Requirements

- SQL Server and SSMS. Backup created on: **[SQL Server version 17.0.1000.7]**
- Visual Studio with the SQL Server Integration Services Projects extension
  (package built with tools version 17.0).
- The four source CSV files (Kaggle "Tunisian Stock Market" and the Hugging Face
  metadata file): `ALL_DATA.csv`, `sotcks_list.csv`, `stocks_market_cap.csv`,
  `tunisia.csv`.

## 3. Option A: restore the loaded warehouse (fastest)

1. In SSMS, right-click Databases, then Restore Database, then Device.
2. Select `Stocks_DWH_1.bak` and restore it as `Stocks_DWH`.
3. If the restore fails with a version error, the backup comes from a newer
   SQL Server than yours. Use Option B.

## 4. Option B: rebuild from scripts and run the package

1. Open `Stocks_DWH_Create_FINAL.sql` in SSMS and run it (F5). It drops and
   recreates `Stocks_DWH`, so it can be run again at any time.
2. Open the SSIS solution (`.sln`) in Visual Studio and open `Package.dtsx`.
3. **Change the file paths.** The package was built with the CSV files in
   `C:\Users\MSI\Desktop\Stocks_project\`. Edit the four flat-file connection
   managers so they point to the folder where the CSV files are on your machine:
   - `CSV_ALL_DATA` (`ALL_DATA.csv`)
   - `stocks_list connection` (`sotcks_list.csv`)
   - `Market_cap connection` (`stocks_market_cap.csv`)
   - `metadata_manager` (`tunisia.csv`)
4. Check the OLE DB connection `localhost.Stocks_DWH`. If SQL Server is not
   on `localhost`, change the server name.
5. Run the package (Start). Optional: run `profiling_raw_data_script.sql` once the
   staging tables are loaded.

## 5. Package order (control flow)

`Truncate_staging` > `Load_staging` > `Resett_DW` > `Load_Dim_TradingStatus` >
`Load_Dim_Sector` > `Load_Dim_Date` > `Flag_trading_sessions` >
`Load_Dim_Company` > `Load_Fact_TradingDaily`

## 6. Re-runnability

Every run empties the staging tables, deletes the fact and dimension rows,
reseeds the identity (surrogate key) columns and truncates `Rejected_Prices`
before loading. Running the package twice gives identical row counts.

## 7. Expected row counts

| Table | Rows |
|---|---|
| stg_Prices | 187,987 |
| stg_StocksList / stg_MarketCap | 88 / 88 |
| stg_Metadata | 70 |
| Dim_TradingStatus | 2 |
| Dim_Sector | 15 (14 sectors + Unknown) |
| Dim_Date | 4,748 (2010-01-01 to 2022-12-31) |
| Dim_Company | 88 |
| Fact_TradingDaily | 185,865 |
| Rejected_Prices | 27 |

Fact check: 187,987 staged - 2,095 duplicates = 185,892 read;
185,892 - 27 rejected = 185,865 loaded.

## 8. Notes

- Traded value is an estimate (Volume x Close); the source has no traded value.
- Prices are not adjusted for splits. Daily moves above 30% (56 rows) are
  flagged with `Outlier_Flag = 1`, not deleted.
- Market capitalisation is assumed to be in million TND (checked against BIAT).
- `Cap_Band`: Large if cap is 500 or more, Mid if 100 or more, otherwise Small.
- `Sector_Type`: Defensive = Consumer non-durables, Health technology,
  Retail trade, Distribution services; Unknown = Unclassified; all others Cyclical.

