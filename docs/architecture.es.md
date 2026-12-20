# Arquitectura de datos

[English](architecture.md)

```mermaid
flowchart LR
    A["Northwind OLTP"] --> B["Paquete SSIS Package.dtsx"]
    B --> C["Extracción OLE DB, transformación SQL y carga"]
    C --> D["DW_Northwind"]
    D --> E["Análisis e informes SQL"]
```

Ambas bases deben residir en la misma instancia de SQL Server, ya que la consulta de origen de la tabla de hechos utiliza la dimensión de fechas del almacén desde la conexión a Northwind.

## Modelo dimensional

El diagrama conserva los nombres reales de las tablas y columnas de SQL Server. Las etiquetas en español describen las relaciones.

```mermaid
erDiagram
    Products ||--o{ Orders : "Producto"
    Customers ||--o{ Orders : "Cliente"
    Employees ||--o{ Orders : "Empleado"
    Suppliers ||--o{ Orders : "Proveedor"
    Time ||--o{ Orders : "Fecha"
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

Se genera una fila de hechos por cada línea de detalle elegible de Northwind, siempre que cada fecha corresponda a una única fila de la dimensión. Las cinco claves foráneas son obligatorias y el identificador de pedido original no se conserva. El DDL revisado garantiza la unicidad de las fechas. La captura del diagrama original es anterior a esta restricción. El ID de fecha se genera en cada carga completa. Consulta el [diccionario de datos](data-dictionary.md) para conocer los tipos y el origen de cada atributo.

![Esquema en estrella original en SSMS](screenshots/13_diagrama_estrella.png)
