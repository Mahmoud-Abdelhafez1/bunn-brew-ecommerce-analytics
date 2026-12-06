-- ============================================================================
-- Project: Bunn & Brew - E-Commerce Analytics Database Setup
-- Database: BunnBrewDB (Microsoft SQL Server / SSMS)
-- Purpose: Complete Production DDL, Staging, DML, Constraints, Indexes, Views, and Audit
-- ============================================================================

-- ----------------------------------------------------------------------------
-- STEP 1: CREATE DATABASE IF NOT EXISTS
-- ----------------------------------------------------------------------------
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = N'BunnBrewDB')
BEGIN
    PRINT 'Creating database BunnBrewDB...';
    CREATE DATABASE BunnBrewDB;
END
GO

USE BunnBrewDB;
GO

-- ----------------------------------------------------------------------------
-- STEP 2: CREATE PRODUCTION TABLE: dbo.Orders
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Orders', N'U') IS NOT NULL DROP TABLE dbo.Orders;
GO

PRINT 'Creating production table dbo.Orders...';
CREATE TABLE dbo.Orders (
    order_ref           VARCHAR(30)     NOT NULL,
    order_datetime      DATETIME2(0)    NOT NULL,
    customer_name       NVARCHAR(150)   NOT NULL,
    phone               VARCHAR(30)     NULL,
    governorate         NVARCHAR(50)    NOT NULL,
    address_note        NVARCHAR(300)   NULL,
    order_channel       VARCHAR(40)     NOT NULL,
    product_name        NVARCHAR(150)   NOT NULL,
    product_type        VARCHAR(50)     NOT NULL,
    quantity            INT             NOT NULL,
    unit_price_egp      DECIMAL(10, 2)  NOT NULL,
    coupon_code         VARCHAR(30)     NULL,
    delivery_fee_egp    DECIMAL(10, 2)  NOT NULL,
    order_total_egp     DECIMAL(10, 2)  NOT NULL,
    delivery_status     VARCHAR(40)     NOT NULL,
    customer_rating     TINYINT         NULL,

    -- Constraints & Primary Key
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (order_ref),
    CONSTRAINT CK_Orders_Quantity CHECK (quantity > 0),
    CONSTRAINT CK_Orders_UnitPrice CHECK (unit_price_egp > 0),
    CONSTRAINT CK_Orders_OrderTotal CHECK (order_total_egp >= 0),
    CONSTRAINT CK_Orders_Rating CHECK (customer_rating IS NULL OR customer_rating BETWEEN 1 AND 5),
    CONSTRAINT CK_Orders_DeliveryStatus CHECK (delivery_status IN ('Delivered', 'Out for delivery', 'Returned', 'Cancelled')),
    CONSTRAINT CK_Orders_Channel CHECK (order_channel IN ('Instagram DM', 'WhatsApp', 'Website'))
);
GO

-- ----------------------------------------------------------------------------
-- STEP 3: CREATE PERFORMANCE INDEXES
-- ----------------------------------------------------------------------------
PRINT 'Creating performance indexes...';
CREATE NONCLUSTERED INDEX IX_Orders_OrderDatetime ON dbo.Orders (order_datetime);
CREATE NONCLUSTERED INDEX IX_Orders_Governorate ON dbo.Orders (governorate);
CREATE NONCLUSTERED INDEX IX_Orders_ProductType ON dbo.Orders (product_type);
CREATE NONCLUSTERED INDEX IX_Orders_DeliveryStatus ON dbo.Orders (delivery_status);
CREATE NONCLUSTERED INDEX IX_Orders_OrderChannel ON dbo.Orders (order_channel);
GO

-- ----------------------------------------------------------------------------
-- STEP 4: STAGING TABLE & BULK LOAD PIPELINE (SSMS Direct Loading)
-- ----------------------------------------------------------------------------
IF OBJECT_ID(N'dbo.Orders_Staging', N'U') IS NOT NULL DROP TABLE dbo.Orders_Staging;
GO

CREATE TABLE dbo.Orders_Staging (
    order_ref           NVARCHAR(100),
    order_datetime      NVARCHAR(100),
    customer_name       NVARCHAR(200),
    phone               NVARCHAR(100),
    governorate         NVARCHAR(100),
    address_note        NVARCHAR(500),
    order_channel       NVARCHAR(100),
    product_name        NVARCHAR(200),
    product_type        NVARCHAR(100),
    quantity            NVARCHAR(100),
    unit_price_egp      NVARCHAR(100),
    coupon_code         NVARCHAR(100),
    delivery_fee_egp    NVARCHAR(100),
    order_total_egp     NVARCHAR(100),
    delivery_status     NVARCHAR(100),
    customer_rating     NVARCHAR(100)
);
GO

-- If loading from CSV directly inside SSMS, execute this block:
/*
BULK INSERT dbo.Orders_Staging
FROM 'C:\Users\l\Downloads\bunn_brew_orders_cleaned.csv'
WITH (
    FORMAT = 'CSV',
    FIRSTROW = 2,
    FIELDQUOTE = '"',
    CODEPAGE = '65001',
    KEEPNULLS,
    TABLOCK
);

TRUNCATE TABLE dbo.Orders;

INSERT INTO dbo.Orders (
    order_ref, order_datetime, customer_name, phone, governorate,
    address_note, order_channel, product_name, product_type,
    quantity, unit_price_egp, coupon_code, delivery_fee_egp,
    order_total_egp, delivery_status, customer_rating
)
SELECT
    LTRIM(RTRIM(order_ref)),
    TRY_CONVERT(DATETIME2(0), order_datetime),
    LTRIM(RTRIM(customer_name)),
    NULLIF(LTRIM(RTRIM(phone)), ''),
    LTRIM(RTRIM(governorate)),
    NULLIF(LTRIM(RTRIM(address_note)), ''),
    LTRIM(RTRIM(order_channel)),
    LTRIM(RTRIM(product_name)),
    LTRIM(RTRIM(product_type)),
    TRY_CONVERT(INT, quantity),
    TRY_CONVERT(DECIMAL(10,2), unit_price_egp),
    NULLIF(LTRIM(RTRIM(coupon_code)), ''),
    TRY_CONVERT(DECIMAL(10,2), delivery_fee_egp),
    TRY_CONVERT(DECIMAL(10,2), order_total_egp),
    LTRIM(RTRIM(delivery_status)),
    TRY_CONVERT(TINYINT, TRY_CONVERT(FLOAT, customer_rating))
FROM dbo.Orders_Staging;
*/
GO

-- ----------------------------------------------------------------------------
-- STEP 5: BUSINESS ANALYTICS & REPORTING VIEWS
-- ----------------------------------------------------------------------------

-- 1. Core KPIs View
IF OBJECT_ID(N'dbo.vw_CoreKPIs', N'V') IS NOT NULL DROP VIEW dbo.vw_CoreKPIs;
GO
CREATE VIEW dbo.vw_CoreKPIs AS
SELECT
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS DeliveredOrders,
    CAST(ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) / COUNT(*), 2) AS DECIMAL(5,2)) AS DeliveryRatePct,
    CAST(ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Returned' THEN 1 ELSE 0 END) / COUNT(*), 2) AS DECIMAL(5,2)) AS ReturnRatePct,
    CAST(ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Cancelled' THEN 1 ELSE 0 END) / COUNT(*), 2) AS DECIMAL(5,2)) AS CancellationRatePct,
    SUM(order_total_egp) AS GrossRevenueEGP,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp ELSE 0 END) AS NetRealizedRevenueEGP,
    CAST(ROUND(AVG(order_total_egp), 2) AS DECIMAL(10,2)) AS GrossAOV,
    CAST(ROUND(AVG(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp END), 2) AS DECIMAL(10,2)) AS DeliveredAOV,
    CAST(ROUND(AVG(CAST(customer_rating AS FLOAT)), 2) AS DECIMAL(3,2)) AS AvgCSAT
FROM dbo.Orders;
GO

-- 2. Daily Sales Trend View
IF OBJECT_ID(N'dbo.vw_DailySales', N'V') IS NOT NULL DROP VIEW dbo.vw_DailySales;
GO
CREATE VIEW dbo.vw_DailySales AS
SELECT
    CAST(order_datetime AS DATE) AS OrderDate,
    DATENAME(WEEKDAY, order_datetime) AS DayOfWeek,
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS DeliveredOrders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp ELSE 0 END) AS RealizedRevenueEGP,
    CAST(ROUND(AVG(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp END), 2) AS DECIMAL(10,2)) AS DailyDeliveredAOV
FROM dbo.Orders
GROUP BY CAST(order_datetime AS DATE), DATENAME(WEEKDAY, order_datetime);
GO

-- 3. Governorate Performance View
IF OBJECT_ID(N'dbo.vw_GovernorateAnalysis', N'V') IS NOT NULL DROP VIEW dbo.vw_GovernorateAnalysis;
GO
CREATE VIEW dbo.vw_GovernorateAnalysis AS
SELECT
    governorate,
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS DeliveredOrders,
    CAST(ROUND(100.0 * SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) / COUNT(*), 2) AS DECIMAL(5,2)) AS FulfillmentRatePct,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp ELSE 0 END) AS RealizedRevenueEGP,
    SUM(delivery_fee_egp) AS TotalDeliveryFeesCollectedEGP,
    CAST(ROUND(AVG(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp END), 2) AS DECIMAL(10,2)) AS DeliveredAOV
FROM dbo.Orders
GROUP BY governorate;
GO

-- 4. Product Category & SKU Performance View
IF OBJECT_ID(N'dbo.vw_ProductPerformance', N'V') IS NOT NULL DROP VIEW dbo.vw_ProductPerformance;
GO
CREATE VIEW dbo.vw_ProductPerformance AS
SELECT
    product_type,
    product_name,
    COUNT(*) AS TimesOrdered,
    SUM(quantity) AS TotalUnitsSold,
    AVG(unit_price_egp) AS OfficialUnitPriceEGP,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp ELSE 0 END) AS RealizedRevenueEGP
FROM dbo.Orders
GROUP BY product_type, product_name;
GO

-- 5. Sales Channel & Customer Rating View
IF OBJECT_ID(N'dbo.vw_ChannelCSAT', N'V') IS NOT NULL DROP VIEW dbo.vw_ChannelCSAT;
GO
CREATE VIEW dbo.vw_ChannelCSAT AS
SELECT
    order_channel,
    COUNT(*) AS TotalOrders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN 1 ELSE 0 END) AS DeliveredOrders,
    SUM(CASE WHEN delivery_status = 'Delivered' THEN order_total_egp ELSE 0 END) AS RealizedRevenueEGP,
    COUNT(customer_rating) AS RatingsCount,
    CAST(ROUND(AVG(CAST(customer_rating AS FLOAT)), 2) AS DECIMAL(3,2)) AS AvgCSAT
FROM dbo.Orders
GROUP BY order_channel;
GO

-- ----------------------------------------------------------------------------
-- STEP 6: DATA QUALITY VERIFICATION QUERIES
-- ----------------------------------------------------------------------------
PRINT '--- RUNNING SQL QUALITY VERIFICATION ---';

SELECT '1. Total Records Count' AS CheckName, COUNT(*) AS Result, 3870 AS Expected FROM dbo.Orders;
SELECT '2. Duplicate order_ref' AS CheckName, COUNT(order_ref) - COUNT(DISTINCT order_ref) AS Result, 0 AS Expected FROM dbo.Orders;
SELECT '3. Missing Customer Name' AS CheckName, COUNT(*) AS Result, 0 AS Expected FROM dbo.Orders WHERE customer_name IS NULL;
SELECT '4. Missing Governorate' AS CheckName, COUNT(*) AS Result, 0 AS Expected FROM dbo.Orders WHERE governorate IS NULL;
SELECT '5. Missing Product Name' AS CheckName, COUNT(*) AS Result, 0 AS Expected FROM dbo.Orders WHERE product_name IS NULL;

-- Query 6: Core Business KPIs Snapshot
SELECT * FROM dbo.vw_CoreKPIs;
GO
