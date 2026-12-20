# Installation and execution

## Requirements

- Windows with SQL Server 2025 (the checked-in `TargetServerVersion` is `SQLServer2025`).
- SQL Server Management Studio (SSMS).
- Visual Studio with the [SQL Server Integration Services Projects extension](https://learn.microsoft.com/en-us/sql/ssdt/) supporting that target and the `.slnx` solution format.
- Microsoft OLE DB Driver for SQL Server installed for the runtime architecture used by SSIS (`MSOLEDBSQL.1`).
- Northwind sample database with the classic Orders, Order Details, Products, Categories, Customers, Employees and Suppliers schema. Obtain the sample from [Microsoft SQL Server samples](https://github.com/microsoft/sql-server-samples/tree/master/samples/databases/northwind-pubs).
- Permissions to create the warehouse, read the source and insert/delete warehouse rows.

## Steps

1. Create a database named `Northwind`, select it in SSMS, and execute Microsoft’s classic `instnwnd.sql` sample script in that database. Keep a stable source snapshot during extraction and reconciliation.
2. Open [01_create_data_warehouse.sql](../sql/01_create_data_warehouse.sql) in SSMS and execute on that instance. It creates missing tables, indexes and date uniqueness. Existing duplicate dates must be investigated before the uniqueness constraint can be added. It is not a general migration for arbitrary schema changes.
3. Open [ETL_Northwind.slnx](../ssis/ETL_Northwind/ETL_Northwind.slnx) in Visual Studio. Open Package.dtsx and edit the two package-level OLE DB connections: CN_Northwind → Northwind; CN_DW_Northwind → DW_Northwind. Both currently point to localhost using Windows integrated security. Specify your local instance and test both connections. Use one server because of the cross-database Time join. The project uses EncryptSensitiveWithUserKey; re-enter sensitive connection settings locally if needed.
4. Inspect source SQL and destination mappings and validate the package in Visual Studio. The optional [source queries](../sql/03_source_queries.sql) are for inspection; the Orders query requires a populated Time dimension.
5. **Warning: running Package.dtsx deletes all existing warehouse rows before reloading.** Use a dedicated development warehouse and prevent concurrent readers/writers or overlapping runs. The [manual cleanup](../sql/02_clean_data_warehouse.sql) is optional and destructive; the package already cleans the destination.
6. Run Package.dtsx, checking every task's status and error output. On failure, correct the cause and rerun the full package.
7. Run [04_data_validation.sql](../sql/04_data_validation.sql), [06_data_quality_checks.sql](../sql/06_data_quality_checks.sql) and [05_business_analysis.sql](../sql/05_business_analysis.sql) after success. Investigate failed checks and exclusions before interpreting analytics.

The optional [fact migration proposal](../sql/migrations/01_fact_design_proposal.sql) requires changing and retesting SSIS mappings first. Leave it unapplied for the supplied package.
