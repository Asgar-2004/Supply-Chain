-- Star schema: 4 dimension tables + 2 fact tables

CREATE DATABASE IF NOT EXISTS supply_chain
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE supply_chain;

-- Drop in child-to-parent order (safe re-run)
DROP TABLE IF EXISTS Fact_Inventory;
DROP TABLE IF EXISTS Fact_Orders;
DROP TABLE IF EXISTS Dim_Product;
DROP TABLE IF EXISTS Dim_Supplier;
DROP TABLE IF EXISTS Dim_Warehouse;
DROP TABLE IF EXISTS Dim_Customer;

-- ================= Dimension Tables =================

CREATE TABLE Dim_Supplier (
    Supplier_ID        VARCHAR(6)   PRIMARY KEY,
    Supplier_Name      VARCHAR(50)  NOT NULL,
    Supplier_Country   VARCHAR(50)  NOT NULL,
    Supplier_City      VARCHAR(50)  NOT NULL,
    Supplier_Tier      CHAR(1)      NOT NULL,
    Reliability_Score  DECIMAL(5,2) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Dim_Warehouse (
    Warehouse_ID      VARCHAR(4)  PRIMARY KEY,
    Warehouse_City    VARCHAR(50) NOT NULL,
    Warehouse_Country VARCHAR(50) NOT NULL,
    Warehouse_Region  VARCHAR(50) NOT NULL,
    Capacity_Units    INT         NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Dim_Customer (
    Customer_ID       VARCHAR(9)  PRIMARY KEY,
    Customer_Region   VARCHAR(50) NOT NULL,
    Customer_Country  VARCHAR(50) NOT NULL,
    Customer_City     VARCHAR(50) NOT NULL,
    Customer_Segment  VARCHAR(50) NOT NULL
) ENGINE=InnoDB;

CREATE TABLE Dim_Product (
    Product_ID           VARCHAR(7)    PRIMARY KEY,
    Product_Name         VARCHAR(60)   NOT NULL,
    Category              VARCHAR(30)  NOT NULL,
    Sub_Category           VARCHAR(30) NOT NULL,
    Unit_Cost             DECIMAL(10,2) NOT NULL,
    Unit_Price            DECIMAL(10,2) NOT NULL,
    Primary_Supplier_ID   VARCHAR(6)    NOT NULL,
    FOREIGN KEY (Primary_Supplier_ID) REFERENCES Dim_Supplier(Supplier_ID)
) ENGINE=InnoDB;

-- ================= Fact Tables =================

CREATE TABLE Fact_Orders (
    Order_ID                VARCHAR(9)    PRIMARY KEY,
    Customer_ID             VARCHAR(9)    NOT NULL,
    Product_ID              VARCHAR(7)    NOT NULL,
    Supplier_ID              VARCHAR(6)   NOT NULL,
    Warehouse_ID              VARCHAR(4)  NOT NULL,
    Order_Date              DATE          NOT NULL,
    Ship_Date                DATE         NOT NULL,
    Promised_Delivery_Date   DATE         NOT NULL,
    Actual_Delivery_Date     DATE         NOT NULL,
    Ship_Mode                VARCHAR(20)  NOT NULL,
    Carrier                   VARCHAR(30) NOT NULL,
    Order_Quantity           INT          NOT NULL,
    Shipped_Quantity         INT          NOT NULL,
    Unit_Price               DECIMAL(10,2) NOT NULL,
    Unit_Cost                DECIMAL(10,2) NOT NULL,
    Revenue                  DECIMAL(12,2) NOT NULL,
    COGS                      DECIMAL(12,2) NOT NULL,
    Shipping_Cost             DECIMAL(10,2) NOT NULL,
    Processing_Days          INT          NOT NULL,
    Transit_Days              INT         NOT NULL,
    Delay_Days                INT         NOT NULL,
    Delivery_Status           VARCHAR(20) NOT NULL,
    Fill_Rate_Pct             DECIMAL(5,2) NOT NULL,
    FOREIGN KEY (Customer_ID)  REFERENCES Dim_Customer(Customer_ID),
    FOREIGN KEY (Product_ID)  REFERENCES Dim_Product(Product_ID),
    FOREIGN KEY (Supplier_ID) REFERENCES Dim_Supplier(Supplier_ID),
    FOREIGN KEY (Warehouse_ID) REFERENCES Dim_Warehouse(Warehouse_ID),
    INDEX idx_orders_date (Order_Date),
    INDEX idx_orders_customer (Customer_ID),
    INDEX idx_orders_product (Product_ID)
) ENGINE=InnoDB;

CREATE TABLE Fact_Inventory (
    Inventory_ID     BIGINT AUTO_INCREMENT PRIMARY KEY,
    Product_ID       VARCHAR(7)  NOT NULL,
    Warehouse_ID      VARCHAR(4) NOT NULL,
    Snapshot_Date    DATE        NOT NULL,
    Stock_On_Hand    INT         NOT NULL,
    Reorder_Level    INT         NOT NULL,
    Safety_Stock     INT         NOT NULL,
    Units_Received   INT         NOT NULL,
    Units_Shipped    INT         NOT NULL,
    Days_Of_Supply   DECIMAL(6,1) NOT NULL,
    Stockout_Flag    TINYINT     NOT NULL,
    FOREIGN KEY (Product_ID)   REFERENCES Dim_Product(Product_ID),
    FOREIGN KEY (Warehouse_ID) REFERENCES Dim_Warehouse(Warehouse_ID),
    INDEX idx_inv_snapshot (Snapshot_Date),
    INDEX idx_inv_product_wh (Product_ID, Warehouse_ID)
) ENGINE=InnoDB;

SET GLOBAL local_infile = 1;

USE supply_chain;
SET FOREIGN_KEY_CHECKS = 0;

-- Loading Data into tables. USE CSV files and change the path to what you have

LOAD DATA LOCAL INFILE 'C:/Backup/ExcelR/Internship/Internship 2/DA_P1329 Dataset/DA_P1329 Dataset/csv/Dim_Supplier.csv'
INTO TABLE Dim_Supplier
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Backup/ExcelR/Internship/Internship 2/DA_P1329 Dataset/DA_P1329 Dataset/csv/Dim_Warehouse.csv'
INTO TABLE Dim_Warehouse
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Backup/ExcelR/Internship/Internship 2/DA_P1329 Dataset/DA_P1329 Dataset/csv/Dim_Customer.csv'
INTO TABLE Dim_Customer
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Backup/ExcelR/Internship/Internship 2/DA_P1329 Dataset/DA_P1329 Dataset/csv/Dim_Product.csv'
INTO TABLE Dim_Product
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

LOAD DATA LOCAL INFILE 'C:/Backup/ExcelR/Internship/Internship 2/DA_P1329 Dataset/DA_P1329 Dataset/csv/Fact_Orders.csv'
INTO TABLE Fact_Orders
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Order_ID, Customer_ID, Product_ID, Supplier_ID, Warehouse_ID,
 Order_Date, Ship_Date, Promised_Delivery_Date, Actual_Delivery_Date,
 Ship_Mode, Carrier, Order_Quantity, Shipped_Quantity, Unit_Price, Unit_Cost,
 Revenue, COGS, Shipping_Cost, Processing_Days, Transit_Days, Delay_Days,
 Delivery_Status, Fill_Rate_Pct);

LOAD DATA LOCAL INFILE 'C:/Backup/ExcelR/Internship/Internship 2/DA_P1329 Dataset/DA_P1329 Dataset/csv/Fact_Inventory.csv'
INTO TABLE Fact_Inventory
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS
(Product_ID, Warehouse_ID, Snapshot_Date, Stock_On_Hand, Reorder_Level,
 Safety_Stock, Units_Received, Units_Shipped, Days_Of_Supply, Stockout_Flag);

-- Quick check
SELECT 'Dim_Supplier' AS tbl, COUNT(*) AS row_count FROM Dim_Supplier
UNION ALL SELECT 'Dim_Warehouse', COUNT(*) FROM Dim_Warehouse
UNION ALL SELECT 'Dim_Customer', COUNT(*) FROM Dim_Customer
UNION ALL SELECT 'Dim_Product', COUNT(*) FROM Dim_Product
UNION ALL SELECT 'Fact_Orders', COUNT(*) FROM Fact_Orders
UNION ALL SELECT 'Fact_Inventory', COUNT(*) FROM Fact_Inventory;

-- ///////////// Queries ///////////////

-- 1 Total Revenue

SELECT CONCAT('₹', ROUND(SUM(Revenue) / 1000000.0, 2), 'M') AS Total_Revenue
FROM Fact_Orders;

-- 2 Gross Profit

SELECT 
    CONCAT('₹', ROUND(SUM(Revenue - COGS) / 1000000.0, 2), 'M') AS Gross_Profit_Millions
FROM Fact_Orders;

-- Gross Profit %

SELECT 
    CONCAT(ROUND(SUM(Revenue - COGS) * 100.0 / SUM(Revenue), 1), '%') AS Gross_Margin_Percentage
FROM Fact_Orders;

-- Fill Rate

SELECT 
    CONCAT(ROUND(AVG(Fill_Rate_Pct), 1), '%') AS Average_Fill_Rate
FROM Fact_Orders;

-- Avg Delay Days
 
SELECT 
    ROUND(AVG(Delay_Days), 2) AS Avg_Delay_Days
FROM Fact_Orders
WHERE Delivery_Status IN ('Delayed', 'Slightly Delayed');

-- Revenue per Cust.

SELECT 
    CONCAT('₹ ', FORMAT(ROUND((SELECT SUM(Revenue) FROM Fact_Orders) / COUNT(Customer_ID), 0), '##,##,###')) AS Revenue_Per_Customer
FROM Dim_Customer;

-- Total Orders

SELECT 
    FORMAT(COUNT(Order_ID), '##,##,###') AS Total_Orders
FROM Fact_Orders;

-- /////////////////// -- Monthly Revenue and Difference

WITH MonthlyRevenue AS (
    SELECT 
        YEAR(Order_Date) AS Order_Year,
        MONTH(Order_Date) AS Month_Number,
        DATE_FORMAT(Order_Date, '%M') AS Month_Name,
        SUM(Revenue) AS Total_Revenue
    FROM Fact_Orders
    GROUP BY YEAR(Order_Date), MONTH(Order_Date), DATE_FORMAT(Order_Date, '%M')
),
YearlyBase AS (
    SELECT 
        curr.Month_Number,
        curr.Month_Name AS Month,
        prev.Total_Revenue AS Prev_Rev,
        curr.Total_Revenue AS Curr_Rev
    FROM MonthlyRevenue curr
    INNER JOIN MonthlyRevenue prev 
        ON curr.Month_Number = prev.Month_Number 
        AND curr.Order_Year = prev.Order_Year + 1
),
FinalData AS (
    -- 1. Monthly Side-by-Side Breakdown
    SELECT 
        Month,
        CONCAT('₹', ROUND(Prev_Rev / 1000000.0, 2), 'M') AS Prev_Year_Revenue,
        CONCAT('₹', ROUND(Curr_Rev / 1000000.0, 2), 'M') AS Curr_Year_Revenue,
        CONCAT(CASE WHEN Curr_Rev > Prev_Rev THEN '+' ELSE '' END, ROUND(((Curr_Rev - Prev_Rev) * 100.0) / Prev_Rev, 1), '%') AS Percent_Change,
        Month_Number AS Sort_Key
    FROM YearlyBase

    UNION ALL

    -- 2. Grand Total Row
    SELECT 
        'GRAND TOTAL' AS Month,
        CONCAT('₹', ROUND(SUM(Prev_Rev) / 1000000.0, 2), 'M') AS Prev_Year_Revenue,
        CONCAT('₹', ROUND(SUM(Curr_Rev) / 1000000.0, 2), 'M') AS Curr_Year_Revenue,
        CONCAT(CASE WHEN SUM(Curr_Rev) > SUM(Prev_Rev) THEN '+' ELSE '' END, ROUND(((SUM(Curr_Rev) - SUM(Prev_Rev)) * 100.0) / SUM(Prev_Rev), 1), '%') AS Percent_Change,
        99 AS Sort_Key
    FROM YearlyBase
)
SELECT 
    Month,
    Prev_Year_Revenue,
    Curr_Year_Revenue,
    Percent_Change
FROM FinalData
ORDER BY Sort_Key;

-- ////////////// Total Units Ordered and its Revenue by Sub-Category

SELECT 
    p.Sub_Category AS Subcategory,
    FORMAT(SUM(f.Order_Quantity), '##,##,###') AS Total_Units_Ordered,
    CONCAT('₹', FORMAT(ROUND(SUM(f.Revenue - f.COGS), 0), '##,##,###')) AS Total_Profit
FROM Fact_Orders f
JOIN Dim_Product p 
    ON f.Product_ID = p.Product_ID
GROUP BY p.Sub_Category
ORDER BY SUM(f.Order_Quantity) DESC;

-- ///////////////// Delivery Status

WITH CarrierMetrics AS (
    -- Step 1: Gather raw counts per carrier
    SELECT 
        Carrier,
        COUNT(Order_ID) AS Order_Count,
        SUM(CASE WHEN Delivery_Status = 'On-Time' THEN 1 ELSE 0 END) AS On_Time_Count,
        SUM(CASE WHEN Delivery_Status = 'Slightly Delayed' THEN 1 ELSE 0 END) AS Slightly_Delayed_Count,
        SUM(CASE WHEN Delivery_Status = 'Delayed' THEN 1 ELSE 0 END) AS Delayed_Count
    FROM Fact_Orders
    GROUP BY Carrier
),
CombinedResults AS (
    -- Step 2: Format individual carrier rows
    SELECT 
        Carrier,
        FORMAT(Order_Count, '##,##,###') AS Total_Orders,
        FORMAT(On_Time_Count, '##,##,###') AS On_Time_Orders,
        CONCAT(ROUND(On_Time_Count * 100.0 / Order_Count, 1), '%') AS On_Time_Pct,
        FORMAT(Slightly_Delayed_Count, '##,##,###') AS Slightly_Delayed_Orders,
        CONCAT(ROUND(Slightly_Delayed_Count * 100.0 / Order_Count, 1), '%') AS Slightly_Delayed_Pct,
        FORMAT(Delayed_Count, '##,##,###') AS Delayed_Orders,
        CONCAT(ROUND(Delayed_Count * 100.0 / Order_Count, 1), '%') AS Delayed_Pct,
        0 AS Row_Type_Sort,        -- Pins carriers to the top
        Order_Count AS Volume_Sort -- Sorts carriers by size
    FROM CarrierMetrics

    UNION ALL

    -- Step 3: Append the global Total / Average summary row
    SELECT 
        'Overall Total / Avg' AS Carrier,
        FORMAT(SUM(Order_Count), '##,##,###') AS Total_Orders,
        FORMAT(SUM(On_Time_Count), '##,##,###') AS On_Time_Orders,
        CONCAT(ROUND(SUM(On_Time_Count) * 100.0 / SUM(Order_Count), 1), '%') AS On_Time_Pct,
        FORMAT(SUM(Slightly_Delayed_Count), '##,##,###') AS Slightly_Delayed_Orders,
        CONCAT(ROUND(SUM(Slightly_Delayed_Count) * 100.0 / SUM(Order_Count), 1), '%') AS Slightly_Delayed_Pct,
        FORMAT(SUM(Delayed_Count), '##,##,###') AS Delayed_Orders,
        CONCAT(ROUND(SUM(Delayed_Count) * 100.0 / SUM(Order_Count), 1), '%') AS Delayed_Pct,
        1 AS Row_Type_Sort,        -- Forces this row to the absolute bottom
        0 AS Volume_Sort
    FROM CarrierMetrics
)
-- Step 4: Final output sorting
SELECT 
    Carrier, Total_Orders, 
    On_Time_Orders, On_Time_Pct, 
    Slightly_Delayed_Orders, Slightly_Delayed_Pct, 
    Delayed_Orders, Delayed_Pct
FROM CombinedResults
ORDER BY Row_Type_Sort ASC, Volume_Sort DESC;

-- ///////////////// Revenue by region both years

WITH RegionalRevenue AS (
    -- Step 1: Calculate the yearly and total revenue per region
    SELECT 
        c.Customer_Region AS Region,
        SUM(CASE WHEN YEAR(f.Order_Date) = 2023 THEN f.Revenue ELSE 0 END) AS Rev_2023,
        SUM(CASE WHEN YEAR(f.Order_Date) = 2024 THEN f.Revenue ELSE 0 END) AS Rev_2024,
        SUM(f.Revenue) AS Total_Rev
    FROM Fact_Orders f
    JOIN Dim_Customer c 
        ON f.Customer_ID = c.Customer_ID
    GROUP BY c.Customer_Region
),
CategoryRankings AS (
    -- Step 2: Rank product categories within each region by total revenue
    SELECT 
        c.Customer_Region AS Region,
        p.Category AS Top_Category,
        ROW_NUMBER() OVER (
            PARTITION BY c.Customer_Region 
            ORDER BY SUM(f.Revenue) DESC
        ) AS Category_Rank
    FROM Fact_Orders f
    JOIN Dim_Customer c ON f.Customer_ID = c.Customer_ID
    JOIN Dim_Product p ON f.Product_ID = p.Product_ID
    GROUP BY c.Customer_Region, p.Category
)
-- Step 3: Combine everything and format the currency fields
SELECT 
    r.Region,
    CONCAT('₹', FORMAT(ROUND(r.Rev_2023, 0), '##,##,###')) AS Revenue_2023,
    CONCAT('₹', FORMAT(ROUND(r.Rev_2024, 0), '##,##,###')) AS Revenue_2024,
    CONCAT('₹', FORMAT(ROUND(r.Total_Rev, 0), '##,##,###')) AS Total_Combined_Revenue,
    cr.Top_Category AS Top_Performing_Category
FROM RegionalRevenue r
JOIN CategoryRankings cr 
    ON r.Region = cr.Region 
    AND cr.Category_Rank = 1  -- Only pulls the #1 category for each region
ORDER BY r.Total_Rev DESC;

-- /////////// Profit made by Suppliers

SELECT 
    s.Supplier_Name AS Supplier,
    CONCAT('₹', FORMAT(ROUND(SUM(CASE WHEN YEAR(f.Order_Date) = 2023 THEN (f.Revenue - f.COGS) ELSE 0 END), 0), '##,##,###')) AS Profit_2023,
    CONCAT('₹', FORMAT(ROUND(SUM(CASE WHEN YEAR(f.Order_Date) = 2024 THEN (f.Revenue - f.COGS) ELSE 0 END), 0), '##,##,###')) AS Profit_2024,
    CONCAT('₹', FORMAT(ROUND(SUM(f.Revenue - f.COGS), 0), '##,##,###')) AS Total_Combined_Profit,
    CONCAT(ROUND(SUM(f.Revenue - f.COGS) * 100.0 / SUM(f.Revenue), 1), '%') AS Profit_Margin
FROM Fact_Orders f
JOIN Dim_Supplier s 
    ON f.Supplier_ID = s.Supplier_ID
GROUP BY s.Supplier_ID, s.Supplier_Name
ORDER BY SUM(f.Revenue - f.COGS) DESC;