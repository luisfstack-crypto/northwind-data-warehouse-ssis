# Data architecture

[Español](architecture.es.md)

```mermaid
flowchart LR
    A["Northwind OLTP"] --> B["SSIS Package.dtsx"]
    B --> C["OLE DB extraction, SQL transformation, load"]
    C --> D["DW_Northwind"]
    D --> E["SQL analytics and reporting"]
```

Both catalogs are expected to reside on the same SQL Server instance because the fact source query references the warehouse date dimension from the Northwind connection.

## Dimensional model

```mermaid
erDiagram
    Products ||--o{ Orders : ProductID
    Customers ||--o{ Orders : CustomerID
    Employees ||--o{ Orders : EmployeeID
    Suppliers ||--o{ Orders : SupplierID
    Time ||--o{ Orders : TimeID
    Products {
        int ProductID PK
        nvarchar ProductName
        nvarchar Category
    }
    Customers {
        nchar CustomerID PK
        nvarchar CompanyName
        nvarchar City
        nvarchar Country
    }
    Employees {
        int EmployeeID PK
        nvarchar FirstName
        nvarchar LastName
        int Reports
    }
    Suppliers {
        int SupplierID PK
        nvarchar CompanyName
        nvarchar Country
    }
    Time {
        int ID PK
        date Date UK
        int Year
        nvarchar Month
        int Day
    }
    Orders {
        int ProductID FK
        nchar CustomerID FK
        int EmployeeID FK
        int SupplierID FK
        int TimeID FK
        float Price
        int Amount
    }
```

One fact row is produced per eligible Northwind order-detail line, assuming each date maps to one dimension record. The five foreign keys are mandatory; the original source order ID is absent. Date uniqueness is enforced by the revised DDL; the original diagram predates this constraint. The time ID is generated on each full load. See the [dictionary](data-dictionary.md) for types and lineage.

![Original star schema in SSMS](screenshots/13_diagrama_estrella.png)
