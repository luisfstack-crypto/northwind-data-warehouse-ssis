# Data dictionary

All warehouse tables use the dbo schema. Dimensions retain source natural keys except Time, which uses a generated identity. PK = primary key, FK = foreign key, UK = unique key (added by the revised DDL). Nullable fields are explicitly marked.

| Table | Column | SQL type / nullability | Key | Meaning | Northwind source | Transformation |
| --- | --- | --- | --- | --- | --- | --- |
| Products | ProductID | INT NOT NULL | PK | Product identifier | Products.ProductID | Direct |
| Products | ProductName | NVARCHAR(40) NOT NULL | | Product label | Products.ProductName | Direct |
| Products | Category | NVARCHAR(40) NOT NULL | | Merchandise category | Categories.CategoryName | Inner join by CategoryID |
| Customers | CustomerID | NCHAR(5) NOT NULL | PK | Customer identifier | Customers.CustomerID | Direct |
| Customers | CompanyName | NVARCHAR(40) NOT NULL | | Customer name | Customers.CompanyName | Direct |
| Customers | City | NVARCHAR(15) NULL | | Customer city | Customers.City | Direct |
| Customers | Country | NVARCHAR(15) NULL | | Customer country | Customers.Country | Direct |
| Employees | EmployeeID | INT NOT NULL | PK | Employee identifier | Employees.EmployeeID | Direct |
| Employees | FirstName | NVARCHAR(10) NOT NULL | | Given name | Employees.FirstName | Direct |
| Employees | LastName | NVARCHAR(20) NOT NULL | | Family name | Employees.LastName | Direct |
| Employees | Reports | INT NULL | | Manager identifier | Employees.ReportsTo | Rename; no self FK |
| Suppliers | SupplierID | INT NOT NULL | PK | Supplier identifier | Suppliers.SupplierID | Direct |
| Suppliers | CompanyName | NVARCHAR(40) NOT NULL | | Supplier name | Suppliers.CompanyName | Direct |
| Suppliers | Country | NVARCHAR(15) NULL | | Supplier country | Suppliers.Country | Direct |
| Time | ID | INT IDENTITY NOT NULL | PK | Warehouse date key | Destination generated | Identity |
| Time | Date | DATE NOT NULL | UK | Order calendar date | Orders.OrderDate | Cast to DATE, distinct non-null |
| Time | Year | INT NOT NULL | | Calendar year | Orders.OrderDate | YEAR |
| Time | Month | NVARCHAR(20) NOT NULL | | Month label | Orders.OrderDate | DATENAME, session language |
| Time | Day | INT NOT NULL | | Day of month | Orders.OrderDate | DAY |
| Orders | ProductID | INT NOT NULL | FK → Products | Ordered item | Order Details.ProductID | Direct |
| Orders | CustomerID | NCHAR(5) NOT NULL | FK → Customers | Purchasing customer | Orders.CustomerID | Join by OrderID, filter non-null |
| Orders | EmployeeID | INT NOT NULL | FK → Employees | Assigned employee | Orders.EmployeeID | Join by OrderID, filter non-null |
| Orders | SupplierID | INT NOT NULL | FK → Suppliers | Product supplier | Products.SupplierID | Join by ProductID, filter non-null |
| Orders | TimeID | INT NOT NULL | FK → Time.ID | Order date key | Orders.OrderDate | Join warehouse date after casting |
| Orders | Price | FLOAT NOT NULL | | Historical unit price | Order Details.UnitPrice | Rename and target conversion |
| Orders | Amount | INT NOT NULL | | Units on detail line | Order Details.Quantity | Rename and widen |

Orders has no primary key, original OrderID or discount. Its seven stored attributes do not uniquely identify the source order detail.
