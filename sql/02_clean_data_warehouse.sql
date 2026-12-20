-- DESTRUCTIVE: manual full-refresh cleanup. The package already performs cleanup.
USE DW_Northwind;
GO
-- Guard against a failed USE batch in clients that continue executing.
IF DB_NAME() <> N'DW_Northwind'
    THROW 50001, 'Expected DW_Northwind database context.', 1;

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;
    DELETE FROM dbo.Orders;
    DELETE FROM dbo.[Time];
    DELETE FROM dbo.Products;
    DELETE FROM dbo.Customers;
    DELETE FROM dbo.Employees;
    DELETE FROM dbo.Suppliers;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
