-- Bootstrap an empty warehouse. Existing tables are retained; this is not a migration.
IF DB_ID(N'DW_Northwind') IS NULL
    CREATE DATABASE DW_Northwind;
GO

USE DW_Northwind;
GO
-- Guard against a failed USE batch in clients that continue executing.
IF DB_NAME() <> N'DW_Northwind'
    THROW 50001, 'Expected DW_Northwind database context.', 1;

SET XACT_ABORT ON;
BEGIN TRY
    BEGIN TRANSACTION;

    IF OBJECT_ID(N'dbo.Products', N'U') IS NULL
        CREATE TABLE dbo.Products (
            ProductID INT PRIMARY KEY,
            ProductName NVARCHAR(40) NOT NULL,
            Category NVARCHAR(40) NOT NULL
        );

    IF OBJECT_ID(N'dbo.Customers', N'U') IS NULL
        CREATE TABLE dbo.Customers (
            CustomerID NCHAR(5) PRIMARY KEY,
            CompanyName NVARCHAR(40) NOT NULL,
            City NVARCHAR(15) NULL,
            Country NVARCHAR(15) NULL
        );

    IF OBJECT_ID(N'dbo.Employees', N'U') IS NULL
        CREATE TABLE dbo.Employees (
            EmployeeID INT PRIMARY KEY,
            FirstName NVARCHAR(10) NOT NULL,
            LastName NVARCHAR(20) NOT NULL,
            Reports INT NULL
        );

    IF OBJECT_ID(N'dbo.Suppliers', N'U') IS NULL
        CREATE TABLE dbo.Suppliers (
            SupplierID INT PRIMARY KEY,
            CompanyName NVARCHAR(40) NOT NULL,
            Country NVARCHAR(15) NULL
        );

    IF OBJECT_ID(N'dbo.[Time]', N'U') IS NULL
        CREATE TABLE dbo.[Time] (
            ID INT IDENTITY(1,1) PRIMARY KEY,
            [Date] DATE NOT NULL,
            [Year] INT NOT NULL,
            [Month] NVARCHAR(20) NOT NULL,
            [Day] INT NOT NULL,
            CONSTRAINT UQ_Time_Date UNIQUE ([Date])
        );

    IF OBJECT_ID(N'dbo.Orders', N'U') IS NULL
        CREATE TABLE dbo.Orders (
            ProductID INT NOT NULL,
            CustomerID NCHAR(5) NOT NULL,
            EmployeeID INT NOT NULL,
            SupplierID INT NOT NULL,
            TimeID INT NOT NULL,
            Price FLOAT NOT NULL,
            Amount INT NOT NULL,

            CONSTRAINT FK_Orders_Products
                FOREIGN KEY (ProductID) REFERENCES dbo.Products(ProductID),

            CONSTRAINT FK_Orders_Customers
                FOREIGN KEY (CustomerID) REFERENCES dbo.Customers(CustomerID),

            CONSTRAINT FK_Orders_Employees
                FOREIGN KEY (EmployeeID) REFERENCES dbo.Employees(EmployeeID),

            CONSTRAINT FK_Orders_Suppliers
                FOREIGN KEY (SupplierID) REFERENCES dbo.Suppliers(SupplierID),

            CONSTRAINT FK_Orders_Time
                FOREIGN KEY (TimeID) REFERENCES dbo.[Time](ID)
        );
    -- Nonclustered indexes support joins and FK checks without changing mappings.
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Orders') AND name = N'IX_Orders_ProductID')
        CREATE INDEX IX_Orders_ProductID ON dbo.Orders (ProductID);
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Orders') AND name = N'IX_Orders_CustomerID')
        CREATE INDEX IX_Orders_CustomerID ON dbo.Orders (CustomerID);
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Orders') AND name = N'IX_Orders_EmployeeID')
        CREATE INDEX IX_Orders_EmployeeID ON dbo.Orders (EmployeeID);
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Orders') AND name = N'IX_Orders_SupplierID')
        CREATE INDEX IX_Orders_SupplierID ON dbo.Orders (SupplierID);
    IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id = OBJECT_ID(N'dbo.Orders') AND name = N'IX_Orders_TimeID')
        CREATE INDEX IX_Orders_TimeID ON dbo.Orders (TimeID);
    -- Existing warehouses may predate the uniqueness constraint.
    IF NOT EXISTS (SELECT 1 FROM sys.key_constraints WHERE parent_object_id = OBJECT_ID(N'dbo.Time') AND name = N'UQ_Time_Date')
        ALTER TABLE dbo.[Time] ADD CONSTRAINT UQ_Time_Date UNIQUE ([Date]);


    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0 ROLLBACK TRANSACTION;
    THROW;
END CATCH;
GO
