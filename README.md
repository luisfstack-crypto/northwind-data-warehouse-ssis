# Northwind Data Warehouse | SQL Server & SSIS

[Español](README.es.md)

A sales analytics data warehouse built from the Northwind transactional database. It uses a dimensional star schema and an SSIS full-refresh ETL pipeline, with SQL queries for business analysis and data quality reconciliation.

![SQL Server](https://img.shields.io/badge/SQL_Server-2025-CC2927?logo=microsoftsqlserver&logoColor=white) ![SSIS](https://img.shields.io/badge/SSIS-ETL-0078D4) ![T-SQL](https://img.shields.io/badge/T--SQL-Analytics-555555)

![Northwind data warehouse architecture overview](docs/social-preview.png)

## Project Overview

The project models product-level sales details alongside customer, employee, supplier and date dimensions. The original ETL is implemented in Visual Studio and documented from its actual package metadata. The repository also contains reproducible SQL and historical screenshots.

## Business Problem

Operational order tables are normalized for transactions. Analysts need a consistent way to summarize sales by time, product category, customer geography, employee and supplier without repeatedly assembling transactional joins.

## Project Objectives

- Build a relational star schema with enforced dimensional relationships.
- Implement a repeatable full-refresh extraction and load.
- Reconcile data counts, exclusions, referential integrity and gross sales.
- Provide interpretable queries for business intelligence.

## Technology Stack

| Component | Role |
| --- | --- |
| SQL Server 2025 | Project target; relational warehouse |
| SSIS + Visual Studio | ETL development and execution |
| Microsoft OLE DB Driver | Source and destination connectivity |
| SSMS + T-SQL | Schema, validation and analytics |
| Northwind | Sample transactional data |

## Data Architecture

```mermaid
flowchart LR
    NW["Northwind OLTP"] --> SSIS["SSIS ETL"]
    SSIS --> DW["DW_Northwind"]
    DW --> SQL["SQL analytics"]
```

Northwind is read through package-level OLE DB connections. SQL source queries perform joins, filtering and attribute derivation; OLE DB destinations populate DW_Northwind. Both databases must reside on the same instance for the fact date lookup. [Architecture](docs/architecture.md).

## Dimensional Modeling

Orders is a fact table at **eligible order-detail-line grain**. It references Products, Customers, Employees, Suppliers and Time. The revised DDL adds date uniqueness and supporting fact FK indexes while retaining the SSIS destination column definitions.

![Star schema in SSMS](docs/screenshots/13_diagrama_estrella.png)

See the [ER diagram](docs/architecture.md) and [data dictionary](docs/data-dictionary.md).

## ETL Pipeline

The package first deletes the warehouse data, loads all five dimensions through direct OLE DB flows, then loads Orders once all five have succeeded. The source fact query joins order details, orders, products and warehouse Time.

![SSIS control flow](docs/screenshots/06_flujo_control.png)

![Products data flow](docs/screenshots/07_dataflow_products.png)

![Products source-target mappings](docs/screenshots/09_mappings_products.png)

[Control-flow diagram and transformation details](docs/etl-process.md).

## Data Quality & Validation

[Quality SQL](sql/06_data_quality_checks.sql) compares extraction and destination counts, checks required values, orphan rows, FK status, dates, quantities and prices, and reconciles gross revenue. It reports source exclusions and repeated projected rows for investigation. Source order identifiers are absent, so repeated rows cannot establish duplicated orders.

## Business Analytics & SQL Queries

[Ten analytical queries](sql/05_business_analysis.sql) cover gross revenue, annual and monthly trends, top products, customer volume, country, employee, category, supplier share and month-on-month growth. They demonstrate CTEs, aggregation, ranking, window functions and LAG.

Gross sales equal unit price × quantity. Discounts are unavailable in the warehouse, so net sales and distinct order counts cannot be derived reliably.

## Project Structure

```text
.
├── README.md
├── README.es.md
├── .gitignore
├── docs/
│   ├── architecture.md
│   ├── architecture.es.md
│   ├── data-dictionary.md
│   ├── etl-process.md
│   ├── etl-process.es.md
│   ├── installation.md
│   ├── audit.md
│   ├── verification.md
│   ├── github-presentation.md
│   ├── social-preview.png
│   ├── social-preview.es.png
│   ├── screenshots/
│   └── academic-reference/
├── sql/
│   ├── 01_create_data_warehouse.sql
│   ├── 02_clean_data_warehouse.sql
│   ├── 03_source_queries.sql
│   ├── 04_data_validation.sql
│   ├── 05_business_analysis.sql
│   ├── 06_data_quality_checks.sql
│   └── migrations/
└── ssis/
    ├── README.md
    └── ETL_Northwind/
```

## Getting Started

1. Install the SQL Server 2025 target, SSMS, Visual Studio with SSIS Projects, and Microsoft OLE DB Driver. Install classic Northwind.
2. Execute [warehouse DDL](sql/01_create_data_warehouse.sql) in SSMS.
3. Open [the SSIS solution](ssis/ETL_Northwind/ETL_Northwind.slnx) and test both package connections.
4. Run Package.dtsx in Visual Studio.
5. Run [validation](sql/04_data_validation.sql), [quality checks](sql/06_data_quality_checks.sql) and [analytics](sql/05_business_analysis.sql).

**The package deletes all destination rows before performing a full refresh.** Use a dedicated development warehouse and avoid simultaneous ETL runs. See [complete installation instructions](docs/installation.md).

## Execution Results

The following screenshots record the original academic run. They show the package completion, table counts and joined query output. The revised SQL was also tested independently in SQL Server 2022 using the package’s six source queries; two refresh cycles passed all 22 scripted checks. The SSIS 2025 runtime remains unverified. See [verification results](docs/verification.md).

![Historical successful SSIS execution](docs/screenshots/10_ejecucion_exitosa.png)

![Historical warehouse record counts](docs/screenshots/11_conteo_registros.png)

![Historical joined query result](docs/screenshots/12_consulta_general.png)

[Complete gallery (13 screenshots)](docs/screenshots/README.md).

## Technical Decisions

- Retain package mappings and source natural dimension keys; generate a date key.
- Keep the full-refresh workflow and make the standalone cleanup transactional.
- Enforce unique dates and index fact foreign keys.
- Use decimal casts for gross analytics while retaining the mapped FLOAT price.
- Document changes requiring a fact reload in the [optional migration proposal](sql/migrations/01_fact_design_proposal.sql).

## Limitations

The fact lacks a source order-line key and discount; the price is approximate FLOAT. Full refresh may leave partial data on failure. Observed dates only are loaded, dimension history is overwritten, and source exclusions are possible. No reporting dashboard is included.

## Future Improvements

Preserve OrderID and Discount with validated mapping changes, migrate price to DECIMAL, enforce a fact key, implement staging and atomic publication, add reject logging and incremental loads. See the [technical audit](docs/audit.md).

## Author

**Ek Pech Luis Alfonso** · [GitHub](https://github.com/luisfstack-crypto)

Originally developed as coursework at Universidad Tecnológica Metropolitana, based on a classroom reference. The [original report and attribution](docs/academic-reference/README.md) are preserved.
