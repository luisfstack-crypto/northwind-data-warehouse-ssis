-- Run after the package, against the same stable source snapshot used by SSIS.
USE DW_Northwind;
GO
SET NOCOUNT ON;

-- Count each source extraction independently of the target, including expected
-- fact eligibility (date and non-null keys); a missing or duplicate Time row
-- must not distort the expected fact count.
WITH Counts AS (
    SELECT 'Products' AS Entity,
        (SELECT COUNT_BIG(*) FROM Northwind.dbo.Products p
         JOIN Northwind.dbo.Categories c ON c.CategoryID=p.CategoryID) AS Expected,
        (SELECT COUNT_BIG(*) FROM dbo.Products) AS Actual
    UNION ALL SELECT 'Customers', (SELECT COUNT_BIG(*) FROM Northwind.dbo.Customers),
        (SELECT COUNT_BIG(*) FROM dbo.Customers)
    UNION ALL SELECT 'Employees', (SELECT COUNT_BIG(*) FROM Northwind.dbo.Employees),
        (SELECT COUNT_BIG(*) FROM dbo.Employees)
    UNION ALL SELECT 'Suppliers', (SELECT COUNT_BIG(*) FROM Northwind.dbo.Suppliers),
        (SELECT COUNT_BIG(*) FROM dbo.Suppliers)
    UNION ALL SELECT 'Time', (SELECT COUNT_BIG(DISTINCT CAST(OrderDate AS DATE)) FROM Northwind.dbo.Orders),
        (SELECT COUNT_BIG(*) FROM dbo.[Time])
    UNION ALL SELECT 'Orders', (SELECT COUNT_BIG(*) FROM Northwind.dbo.[Order Details] d
        JOIN Northwind.dbo.Orders o ON o.OrderID=d.OrderID
        JOIN Northwind.dbo.Products p ON p.ProductID=d.ProductID
        WHERE o.OrderDate IS NOT NULL AND o.CustomerID IS NOT NULL
          AND o.EmployeeID IS NOT NULL AND p.SupplierID IS NOT NULL),
        (SELECT COUNT_BIG(*) FROM dbo.Orders)
)
SELECT *, CASE WHEN Expected=Actual THEN 'PASS' ELSE 'FAIL' END AS Status FROM Counts;

-- Check orphan rows even if a constraint was disabled.
WITH Checks AS (
    SELECT 'Fact required columns null' AS CheckName, COUNT_BIG(*) AS Violations
    FROM dbo.Orders WHERE ProductID IS NULL OR CustomerID IS NULL OR EmployeeID IS NULL
        OR SupplierID IS NULL OR TimeID IS NULL OR Price IS NULL OR Amount IS NULL
    UNION ALL SELECT 'Product required columns null', COUNT_BIG(*) FROM dbo.Products
        WHERE ProductName IS NULL OR Category IS NULL
    UNION ALL SELECT 'Customer company null', COUNT_BIG(*) FROM dbo.Customers WHERE CompanyName IS NULL
    UNION ALL SELECT 'Employee name null', COUNT_BIG(*) FROM dbo.Employees WHERE FirstName IS NULL OR LastName IS NULL
    UNION ALL SELECT 'Supplier company null', COUNT_BIG(*) FROM dbo.Suppliers WHERE CompanyName IS NULL
    UNION ALL SELECT 'Time required columns null', COUNT_BIG(*) FROM dbo.[Time]
        WHERE [Date] IS NULL OR [Year] IS NULL OR [Month] IS NULL OR [Day] IS NULL
    UNION ALL SELECT 'Orphan product', COUNT_BIG(*) FROM dbo.Orders o
        LEFT JOIN dbo.Products p ON p.ProductID=o.ProductID WHERE p.ProductID IS NULL
    UNION ALL SELECT 'Orphan customer', COUNT_BIG(*) FROM dbo.Orders o
        LEFT JOIN dbo.Customers c ON c.CustomerID=o.CustomerID WHERE c.CustomerID IS NULL
    UNION ALL SELECT 'Orphan employee', COUNT_BIG(*) FROM dbo.Orders o
        LEFT JOIN dbo.Employees e ON e.EmployeeID=o.EmployeeID WHERE e.EmployeeID IS NULL
    UNION ALL SELECT 'Orphan supplier', COUNT_BIG(*) FROM dbo.Orders o
        LEFT JOIN dbo.Suppliers s ON s.SupplierID=o.SupplierID WHERE s.SupplierID IS NULL
    UNION ALL SELECT 'Orphan time', COUNT_BIG(*) FROM dbo.Orders o
        LEFT JOIN dbo.[Time] t ON t.ID=o.TimeID WHERE t.ID IS NULL
    UNION ALL SELECT 'Invalid price or quantity', COUNT_BIG(*) FROM dbo.Orders WHERE Price<0 OR Amount<=0
    UNION ALL SELECT 'Duplicate date groups', COUNT_BIG(*) FROM (
        SELECT [Date] FROM dbo.[Time] GROUP BY [Date] HAVING COUNT_BIG(*)>1
    ) d
    UNION ALL SELECT 'Invalid date attributes', COUNT_BIG(*) FROM dbo.[Time]
        WHERE [Year]<>YEAR([Date]) OR [Day]<>DAY([Date])
    UNION ALL SELECT 'Missing or inactive expected FKs', COUNT_BIG(*) FROM
        (VALUES ('FK_Orders_Products'),('FK_Orders_Customers'),('FK_Orders_Employees'),
                ('FK_Orders_Suppliers'),('FK_Orders_Time')) expected(FKName)
        LEFT JOIN sys.foreign_keys fk ON fk.name=expected.FKName
            AND fk.parent_object_id=OBJECT_ID(N'dbo.Orders')
        WHERE fk.object_id IS NULL OR fk.is_disabled=1 OR fk.is_not_trusted=1
)
SELECT *, CASE WHEN Violations=0 THEN 'PASS' ELSE 'FAIL' END AS Status FROM Checks;

-- Optional attributes: informational counts, permitted by the current schema.
SELECT 'Customers.City' AS Attribute, COUNT_BIG(*) AS NullRows FROM dbo.Customers WHERE City IS NULL
UNION ALL SELECT 'Customers.Country', COUNT_BIG(*) FROM dbo.Customers WHERE Country IS NULL
UNION ALL SELECT 'Employees.Reports', COUNT_BIG(*) FROM dbo.Employees WHERE Reports IS NULL
UNION ALL SELECT 'Suppliers.Country', COUNT_BIG(*) FROM dbo.Suppliers WHERE Country IS NULL;

-- Mutually exclusive source exclusions (first matching reason wins).
-- A missing dimension product due to Category exclusion is a potential FK failure,
-- because the fact SQL itself does not filter CategoryID.
WITH Classification AS (
    SELECT CASE WHEN o.OrderID IS NULL THEN 'Missing order'
                WHEN p.ProductID IS NULL THEN 'Missing product'
                WHEN o.OrderDate IS NULL THEN 'Missing order date'
                WHEN o.CustomerID IS NULL THEN 'Missing customer ID'
                WHEN o.EmployeeID IS NULL THEN 'Missing employee ID'
                WHEN p.SupplierID IS NULL THEN 'Missing supplier ID'
                WHEN NOT EXISTS (SELECT 1 FROM dbo.[Time] t WHERE t.[Date]=CAST(o.OrderDate AS DATE))
                    THEN 'Missing target date'
                ELSE 'Selected by fact SQL' END AS Reason
    FROM Northwind.dbo.[Order Details] d
    LEFT JOIN Northwind.dbo.Orders o ON o.OrderID=d.OrderID
    LEFT JOIN Northwind.dbo.Products p ON p.ProductID=d.ProductID
)
SELECT Reason, COUNT_BIG(*) AS DetailRows FROM Classification GROUP BY Reason;

SELECT p.ProductID, p.CategoryID FROM Northwind.dbo.Products p
LEFT JOIN Northwind.dbo.Categories c ON c.CategoryID=p.CategoryID
WHERE c.CategoryID IS NULL;

-- Reconcile gross revenue at Northwind's four-place monetary precision.
WITH SourceTotals AS (
    SELECT COALESCE(SUM(CAST(d.UnitPrice AS DECIMAL(19,4))*d.Quantity),0) AS GrossSales
    FROM Northwind.dbo.[Order Details] d
    JOIN Northwind.dbo.Orders o ON o.OrderID=d.OrderID
    JOIN Northwind.dbo.Products p ON p.ProductID=d.ProductID
    WHERE o.OrderDate IS NOT NULL AND o.CustomerID IS NOT NULL
      AND o.EmployeeID IS NOT NULL AND p.SupplierID IS NOT NULL
), TargetTotals AS (
    SELECT COALESCE(SUM(CAST(Price AS DECIMAL(19,4))*Amount),0) AS GrossSales FROM dbo.Orders
)
SELECT s.GrossSales AS Expected, t.GrossSales AS Actual,
       CASE WHEN s.GrossSales=t.GrossSales THEN 'PASS' ELSE 'FAIL' END AS Status
FROM SourceTotals s CROSS JOIN TargetTotals t;

-- Repeated projected rows merit investigation. Distinct orders can yield identical
-- values on the seven stored columns; this result cannot establish duplication.
SELECT ProductID, CustomerID, EmployeeID, SupplierID, TimeID, Price, Amount,
       COUNT_BIG(*) AS RepeatedRows
FROM dbo.Orders
GROUP BY ProductID, CustomerID, EmployeeID, SupplierID, TimeID, Price, Amount
HAVING COUNT_BIG(*)>1;
