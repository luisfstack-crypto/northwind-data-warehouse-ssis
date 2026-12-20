-- Inspect table counts and a sample of fact rows (gross sales before discount).
USE DW_Northwind;
GO

SELECT 'Products' AS Tabla, COUNT(*) AS Total FROM dbo.Products
UNION ALL
SELECT 'Customers', COUNT(*) FROM dbo.Customers
UNION ALL
SELECT 'Employees', COUNT(*) FROM dbo.Employees
UNION ALL
SELECT 'Suppliers', COUNT(*) FROM dbo.Suppliers
UNION ALL
SELECT 'Time', COUNT(*) FROM dbo.[Time]
UNION ALL
SELECT 'Orders', COUNT(*) FROM dbo.Orders;
GO



SELECT TOP 20
    p.ProductName AS Producto,
    p.Category AS Categoria,
    c.CompanyName AS Cliente,
    c.City AS CiudadCliente,
    c.Country AS PaisCliente,
    e.FirstName + ' ' + e.LastName AS Empleado,
    s.CompanyName AS Proveedor,
    s.Country AS PaisProveedor,
    t.[Date] AS FechaPedido,
    t.[Year] AS Anio,
    t.[Month] AS Mes,
    t.[Day] AS Dia,
    o.Price AS Precio,
    o.Amount AS Cantidad,
    CAST(o.Price AS DECIMAL(19,4)) * o.Amount AS GrossSales
FROM dbo.Orders o
INNER JOIN dbo.Products p
    ON o.ProductID = p.ProductID
INNER JOIN dbo.Customers c
    ON o.CustomerID = c.CustomerID
INNER JOIN dbo.Employees e
    ON o.EmployeeID = e.EmployeeID
INNER JOIN dbo.Suppliers s
    ON o.SupplierID = s.SupplierID
INNER JOIN dbo.[Time] t
    ON o.TimeID = t.ID
ORDER BY t.[Date], o.ProductID, o.CustomerID;
GO
