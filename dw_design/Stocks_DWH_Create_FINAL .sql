USE master;
GO
IF DB_ID('Stocks_DWH') IS NOT NULL
BEGIN
    ALTER DATABASE Stocks_DWH SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Stocks_DWH;
END;
GO
CREATE DATABASE Stocks_DWH;
GO
USE Stocks_DWH;
GO

CREATE TABLE dbo.stg_Prices
(
    [Ticker] VARCHAR(50), [Date] VARCHAR(50),
    [Open] VARCHAR(50), [High] VARCHAR(50), [Low] VARCHAR(50), [Close] VARCHAR(50),
    [Volume] VARCHAR(50)
);
CREATE TABLE dbo.stg_StocksList
(
    [name] VARCHAR(100), [ticker] VARCHAR(50)
);
CREATE TABLE dbo.stg_MarketCap
(
    [Ticker] VARCHAR(50), [Market Cap] VARCHAR(50)
);
CREATE TABLE dbo.stg_Metadata
(
    [name] VARCHAR(150), [ticker] VARCHAR(50), [market] VARCHAR(50), [sector] VARCHAR(80)
);
GO

CREATE TABLE dbo.Dim_Date
(
    Date_key            INT IDENTITY(1,1) NOT NULL,
    Full_Date           DATE NOT NULL,
    Day_Number          INT,
    Day_Name            NVARCHAR(20),
    Month_Number        INT,
    Month_Name          NVARCHAR(20),
    Quarter_Number      INT,
    Year_Number         INT,
    Is_Weekend          BIT,
    Is_Trading_Session  BIT,
    CONSTRAINT PK_Dim_Date PRIMARY KEY (Date_key)
);
GO

CREATE TABLE dbo.Dim_Sector
(
    Sector_key          INT IDENTITY(1,1) NOT NULL,
    Sector_Name_EN      NVARCHAR(80) NOT NULL,
    Sector_Name_FR      NVARCHAR(80),
    Sector_Type         NVARCHAR(20),
    CONSTRAINT PK_Dim_Sector PRIMARY KEY (Sector_key)
);
GO

CREATE TABLE dbo.Dim_Company
(
    Company_key         INT IDENTITY(1,1) NOT NULL,
    Ticker              NVARCHAR(20) NOT NULL,
    Company_Name        NVARCHAR(100),
    Legal_Name          NVARCHAR(150),
    Market_Name         NVARCHAR(20),
    Market_Cap_MTND     DECIMAL(12,1),
    Cap_Band            NVARCHAR(10),
    First_Trading_Date  DATE,
    Last_Trading_Date   DATE,
    CONSTRAINT PK_Dim_Company PRIMARY KEY (Company_key)
);
GO

CREATE TABLE dbo.Dim_TradingStatus
(
    Status_key          INT IDENTITY(1,1) NOT NULL,
    Status_Name         NVARCHAR(30) NOT NULL,
    CONSTRAINT PK_Dim_TradingStatus PRIMARY KEY (Status_key)
);
GO

CREATE TABLE dbo.Fact_TradingDaily
(
    Date_key        INT NOT NULL,
    Company_key     INT NOT NULL,
    Sector_key      INT NOT NULL,
    Status_key      INT NOT NULL,
    Open_Price      DECIMAL(12,4) NOT NULL,
    High_Price      DECIMAL(12,4) NOT NULL,
    Low_Price       DECIMAL(12,4) NOT NULL,
    Close_Price     DECIMAL(12,4) NOT NULL,
    Volume          BIGINT NOT NULL,
    Traded_Value    DECIMAL(18,2) NOT NULL,
    Daily_Return    DECIMAL(12,6) NULL,
    Traded_Flag     TINYINT NOT NULL,
    Outlier_Flag    TINYINT NOT NULL,
    CONSTRAINT PK_Fact_TradingDaily PRIMARY KEY (Date_key, Company_key),
    CONSTRAINT FK_Fact_Date    FOREIGN KEY (Date_key)    REFERENCES dbo.Dim_Date(Date_key),
    CONSTRAINT FK_Fact_Company FOREIGN KEY (Company_key) REFERENCES dbo.Dim_Company(Company_key),
    CONSTRAINT FK_Fact_Sector  FOREIGN KEY (Sector_key)  REFERENCES dbo.Dim_Sector(Sector_key),
    CONSTRAINT FK_Fact_Status  FOREIGN KEY (Status_key)  REFERENCES dbo.Dim_TradingStatus(Status_key)
);
GO


CREATE TABLE dbo.Rejected_Prices
(
    Ticker VARCHAR(50), [Date] VARCHAR(50), [Open] VARCHAR(50), [High] VARCHAR(50),
    [Low] VARCHAR(50), [Close] VARCHAR(50), [Volume] VARCHAR(50),
    Reject_Reason NVARCHAR(100) NOT NULL DEFAULT N'Missing Open/High/Low/Close price'
);
GO

ALTER TABLE dbo.Dim_Date          ADD CONSTRAINT UQ_Dim_Date_Full_Date  UNIQUE (Full_Date);
ALTER TABLE dbo.Dim_Company       ADD CONSTRAINT UQ_Dim_Company_Ticker  UNIQUE (Ticker);
ALTER TABLE dbo.Dim_Sector        ADD CONSTRAINT UQ_Dim_Sector_Name     UNIQUE (Sector_Name_EN);
ALTER TABLE dbo.Dim_TradingStatus ADD CONSTRAINT UQ_Dim_Status_Name     UNIQUE (Status_Name);
GO

SELECT name AS table_name FROM sys.tables ORDER BY name;
GO




