Select * from factinternetsales;
Select * from fact_internet_sales_new;
Select count(*) from fact_internet_sales_new;
Select * from dim_products;
Select * from dim_customers;
Select * from dim_sales_territory;
Select * from dim_date;

DROP TABLE IF EXISTS sales;

CREATE TABLE Sales AS
SELECT * FROM factinternetsales
UNION ALL
SELECT * FROM fact_internet_sales_new;

SELECT COUNT(*) FROM sales;   -- must be 60398

SELECT 
s.*,
p.Englishproductname as productname
FROM Sales s
left join dim_products p 
ON s.productkey = p.ProductKey;

SElECT COUNT(*) 
FROM Sales s
LEFT JOIN dim_products p
ON s.productkey = p.ProductKey
WHERE p.ProductKey IS NULL;

DESCRIBE dim_customers;
DESCRIBE dim_products;

SELECT s.*,
p.EnglishProductName AS ProductName,
  p.`Unit price` AS ProductUnitPrice,
CONCAT_WS(' ',c.FirstName,c.MiddleName,c.LastName) AS CustomerFullName
FROM Sales s
LEFT JOIN dim_products p ON s.ProductKey = p.ProductKey
LEFT JOIN dim_customers c ON s.ProductKey = p.ProductKey;

SELECT
    s.OrderDateKey,

    -- First convert the key into a date
    STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d') AS OrderDate,

    YEAR(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) AS Year,
    MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) AS Monthno,
    MONTHNAME(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) AS Monthfullname,

    CONCAT('Q', QUARTER(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d'))) AS Quarter,

    DATE_FORMAT(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d'), '%Y-%b') AS YearMonth,

    -- Monday = 1 through Sunday = 7
    WEEKDAY(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) + 1 AS Weekdayno,
    DAYNAME(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) AS Weekdayname,

    -- Financial year assumed to start in April
    CASE
        WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) >= 4
            THEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) - 3
        ELSE MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) + 9
    END AS FinancialMonth,

    CONCAT(
        'FQ',
        QUARTER(
            DATE_ADD(
                STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d'),
                INTERVAL 9 MONTH
            )
        )
    ) AS FinancialQuarter

FROM Sales s;

SELECT
    s.UnitPrice,
    s.OrderQuantity,
    s.UnitPriceDiscountPct,
    s.UnitPrice * s.OrderQuantity
        * (1 - s.UnitPriceDiscountPct / 100.0) AS SalesAmount
FROM Sales s;

describe Sales;

SELECT
    s.ProductStandardCost,
    s.OrderQuantity,
    s.ProductStandardCost * s.OrderQuantity AS ProductionCost
FROM Sales s;

SELECT
    s.UnitPrice * s.OrderQuantity
        * (1 - s.UnitPriceDiscountPct / 100.0) AS SalesAmount,
    s.ProductStandardCost * s.OrderQuantity AS ProductionCost,
    (s.UnitPrice * s.OrderQuantity
        * (1 - s.UnitPriceDiscountPct / 100.0))
        - (s.ProductStandardCost * s.OrderQuantity) AS Profit
FROM Sales s;

SELECT
    YEAR(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) AS `Year`,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 1
             THEN s.SalesAmount ELSE 0 END) AS January,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 2
             THEN s.SalesAmount ELSE 0 END) AS February,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 3
             THEN s.SalesAmount ELSE 0 END) AS March,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 4
             THEN s.SalesAmount ELSE 0 END) AS April,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 5
             THEN s.SalesAmount ELSE 0 END) AS May,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 6
             THEN s.SalesAmount ELSE 0 END) AS June,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 7
             THEN s.SalesAmount ELSE 0 END) AS July,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 8
             THEN s.SalesAmount ELSE 0 END) AS August,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 9
             THEN s.SalesAmount ELSE 0 END) AS September,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 10
             THEN s.SalesAmount ELSE 0 END) AS October,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 11
             THEN s.SalesAmount ELSE 0 END) AS November,
    SUM(CASE WHEN MONTH(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) = 12
             THEN s.SalesAmount ELSE 0 END) AS December
FROM Sales s
GROUP BY `Year`
ORDER BY `Year`;

SELECT
    YEAR(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR(8)), '%Y%m%d')) AS `Year`,
    SUM(s.SalesAmount) AS TotalSales
FROM Sales s
GROUP BY `Year`
ORDER BY `Year`;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d'),
        '%Y-%m'
    ) AS YearMonth,
    SUM(s.SalesAmount) AS TotalSales
FROM Sales s
GROUP BY YearMonth
ORDER BY YearMonth;


SELECT
    CONCAT(
        'Q',
        QUARTER(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d'))
    ) AS Quarter,
    SUM(s.SalesAmount) AS TotalSales
FROM Sales s
GROUP BY CONCAT(
    'Q',
    QUARTER(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d'))
)
ORDER BY MIN(QUARTER(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')));


SELECT
    YEAR(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d')) AS `Year`,
    SUM(s.SalesAmount) AS TotalSalesAmount,
    SUM(s.ProductStandardCost * s.OrderQuantity) AS TotalProductionCost
FROM Sales s
GROUP BY YEAR(STR_TO_DATE(CAST(s.OrderDateKey AS CHAR), '%Y%m%d'))
ORDER BY `Year`;


#Production Performance
SELECT
    p.ProductKey,
    p.EnglishProductName AS ProductName,
    SUM(s.SalesAmount) AS TotalSales,
    SUM(s.OrderQuantity) AS TotalQuantity,
    SUM(s.ProductStandardCost * s.OrderQuantity) AS ProductionCost,
    SUM(s.SalesAmount)
        - SUM(s.ProductStandardCost * s.OrderQuantity) AS Profit
FROM Sales s
LEFT JOIN dim_products p
    ON s.ProductKey = p.ProductKey
GROUP BY p.ProductKey, p.EnglishProductName
ORDER BY TotalSales DESC;

# Customer Performance
SELECT
    c.CustomerKey,
    CONCAT_WS(' ', c.FirstName, c.MiddleName, c.LastName) AS CustomerName,
    SUM(s.SalesAmount) AS TotalSales,
    SUM(s.OrderQuantity) AS TotalQuantity,
    COUNT(DISTINCT s.SalesOrderNumber) AS OrderCount
FROM Sales s
LEFT JOIN dim_customers c
    ON s.CustomerKey = c.CustomerKey
GROUP BY c.CustomerKey, c.FirstName, c.MiddleName, c.LastName
ORDER BY TotalSales DESC;

# Region Performance
SELECT
    t.SalesTerritoryRegion AS Region,
    SUM(s.SalesAmount) AS TotalSales,
    SUM(s.OrderQuantity) AS TotalQuantity,
    COUNT(DISTINCT s.SalesOrderNumber) AS OrderCount
FROM Sales s
LEFT JOIN dim_sales_territory t
    ON s.SalesTerritoryKey = t.SalesTerritoryKey
GROUP BY t.SalesTerritoryRegion
ORDER BY TotalSales DESC;

SELECT
    SUM(s.SalesAmount) AS TotalSales,
    SUM(s.SalesAmount)
        - SUM(s.ProductStandardCost * s.OrderQuantity) AS TotalProfit,
    COUNT(DISTINCT s.SalesOrderNumber) AS TotalOrders,
    SUM(s.OrderQuantity) AS TotalUnitsSold
FROM Sales s;

