# ETL process

[Español](etl-process.es.md)

```mermaid
flowchart TD
    A["Limpiar tablas DW (Execute SQL)"] --> P["DFT Products"]
    A --> C["DFT Customers"]
    A --> E["DFT Employees"]
    A --> S["DFT Suppliers"]
    A --> T["DFT Time"]
    P --> O["DFT Orders"]
    C --> O
    E --> O
    S --> O
    T --> O
```

All ten precedence constraints are success dependencies; the five dimension tasks can run concurrently and all must succeed before Orders. Cleanup deletes Orders first, then Time, Products, Customers, Employees and Suppliers. The package uses direct OLE DB Source (SQL command) → OLE DB Destination (fast load, TABLOCK and CHECK_CONSTRAINTS) in every data flow. SQL performs the transformations; there are no separate lookup or conversion tasks.

| Task | Extraction / transformation |
| --- | --- |
| Products | Inner join Categories; flatten category name. |
| Customers | Project ID, company, city, country. |
| Employees | Rename ReportsTo to Reports. |
| Suppliers | Project ID, company, country. |
| Time | Distinct non-null order dates, cast to DATE and derive year, month name (session language), day; target creates ID. |
| Orders | Join Order Details, Orders, Products and destination Time on date; require customer, employee and supplier IDs; map historical UnitPrice and Quantity. |

The Orders source exposes Price as DT_CY and Amount as DT_I2, while the destination metadata expects DT_R8 (FLOAT) and DT_I4 (INT). The current mappings are preserved. The date join excludes null or missing dates. Products missing a matching category may be absent from the product dimension while still selected for the fact, causing an FK rejection. Optional attributes can remain null. The package lacks rejected-row auditing and a warehouse-wide transaction. A failed load may leave an incomplete warehouse; avoid concurrent runs and rerun the complete package after fixing the cause.

The standalone [source SQL](../sql/03_source_queries.sql) uses explicit schemas and equivalent queries. The [manual cleanup](../sql/02_clean_data_warehouse.sql) is transactional, but the existing embedded cleanup is unchanged.

![Control flow](screenshots/06_flujo_control.png)
![Products data flow](screenshots/07_dataflow_products.png)
![Products mappings](screenshots/09_mappings_products.png)
