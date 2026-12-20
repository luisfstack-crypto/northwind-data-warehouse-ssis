# SSIS project

Open [ETL_Northwind.slnx](ETL_Northwind/ETL_Northwind.slnx) in a supported Visual Studio installation. The project contains [Package.dtsx](ETL_Northwind/Package.dtsx), the project manifest, solution, parameters and database metadata. The target is SQL Server 2025 and both OLE DB connections use integrated Windows authentication on localhost.

The full-refresh package deletes the warehouse, loads five dimensions concurrently where scheduling allows, then loads the Orders fact after all five succeed. See [installation](../docs/installation.md) and [ETL flow](../docs/etl-process.md).
