-- All revenue is gross merchandise sales before discounts, freight or taxes.
-- A fact row represents a loaded order detail, not a unique customer order.
USE DW_Northwind;
GO

-- 1. How much gross revenue was loaded? Sum line values; zero rows give NULL.
SELECT SUM(CAST(Price AS DECIMAL(19,4)) * Amount) AS GrossSales
FROM dbo.Orders;

-- 2. How does annual revenue compare? Each result summarizes one calendar year.
SELECT t.[Year], SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
FROM dbo.Orders o JOIN dbo.[Time] t ON t.ID = o.TimeID
GROUP BY t.[Year] ORDER BY t.[Year];

-- 3. How does revenue evolve monthly? Chronological totals reveal seasonality.
SELECT DATEFROMPARTS(t.[Year], MONTH(t.[Date]), 1) AS MonthStart,
       SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
FROM dbo.Orders o JOIN dbo.[Time] t ON t.ID = o.TimeID
GROUP BY DATEFROMPARTS(t.[Year], MONTH(t.[Date]), 1)
ORDER BY MonthStart;

-- 4. Which products lead revenue? Rank ties equally; return ten products.
WITH ProductSales AS (
    SELECT p.ProductID, p.ProductName,
           SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
    FROM dbo.Orders o JOIN dbo.Products p ON p.ProductID = o.ProductID
    GROUP BY p.ProductID, p.ProductName
)
SELECT TOP (10) *, RANK() OVER (ORDER BY GrossSales DESC) AS RevenueRank
FROM ProductSales ORDER BY GrossSales DESC, ProductID;

-- 5. Which customers purchase the most units? Quantity ranks measure volume.
WITH CustomerSales AS (
    SELECT c.CustomerID, c.CompanyName, SUM(CAST(o.Amount AS BIGINT)) AS Units,
           SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
    FROM dbo.Orders o JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
    GROUP BY c.CustomerID, c.CompanyName
)
SELECT *, DENSE_RANK() OVER (ORDER BY Units DESC) AS VolumeRank
FROM CustomerSales ORDER BY Units DESC, CustomerID;

-- 6. Where are customers generating revenue? Unknown country is a separate group.
SELECT COALESCE(c.Country, N'(Unknown)') AS CustomerCountry,
       SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
FROM dbo.Orders o JOIN dbo.Customers c ON c.CustomerID = o.CustomerID
GROUP BY c.Country ORDER BY GrossSales DESC;

-- 7. Which employees have the highest attributed sales? Detail count is workload,
-- not order count; employees with no loaded lines show zero.
SELECT e.EmployeeID, e.FirstName, e.LastName,
       COUNT_BIG(o.EmployeeID) AS DetailRows,
       COALESCE(SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount),0) AS GrossSales
FROM dbo.Employees e LEFT JOIN dbo.Orders o ON o.EmployeeID = e.EmployeeID
GROUP BY e.EmployeeID, e.FirstName, e.LastName ORDER BY GrossSales DESC;

-- 8. Which product categories generate revenue? Compare category totals.
SELECT p.Category, SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
FROM dbo.Orders o JOIN dbo.Products p ON p.ProductID = o.ProductID
GROUP BY p.Category ORDER BY GrossSales DESC;

-- 9. How concentrated is revenue by supplier? Shares sum to ~100% after rounding.
WITH SupplierSales AS (
    SELECT s.SupplierID, s.CompanyName,
           SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
    FROM dbo.Orders o JOIN dbo.Suppliers s ON s.SupplierID = o.SupplierID
    GROUP BY s.SupplierID, s.CompanyName
)
SELECT *, CAST(100.0 * GrossSales / NULLIF(SUM(GrossSales) OVER (),0)
               AS DECIMAL(9,2)) AS RevenueSharePct
FROM SupplierSales ORDER BY GrossSales DESC, SupplierID;

-- 10. How quickly does revenue change month to month? Compare only consecutive
-- observed months; missing months, first month and zero baseline yield NULL.
WITH Monthly AS (
    SELECT DATEFROMPARTS(t.[Year], MONTH(t.[Date]),1) AS MonthStart,
           SUM(CAST(o.Price AS DECIMAL(19,4)) * o.Amount) AS GrossSales
    FROM dbo.Orders o JOIN dbo.[Time] t ON t.ID = o.TimeID
    GROUP BY DATEFROMPARTS(t.[Year], MONTH(t.[Date]),1)
), Previous AS (
    SELECT *, LAG(GrossSales) OVER (ORDER BY MonthStart) AS PreviousSales,
           LAG(MonthStart) OVER (ORDER BY MonthStart) AS PreviousMonth
    FROM Monthly
)
SELECT MonthStart, GrossSales, PreviousSales,
       CASE WHEN DATEDIFF(MONTH, PreviousMonth, MonthStart) = 1
            THEN CAST(100.0 * (GrossSales - PreviousSales)
                 / NULLIF(PreviousSales,0) AS DECIMAL(19,2)) END AS GrowthPct
FROM Previous ORDER BY MonthStart;
