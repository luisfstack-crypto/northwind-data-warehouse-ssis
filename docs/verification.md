# Verification results

Validation performed locally on December 20, 2026 in an isolated SQL Server 2022 Developer Edition container (16.0.4325.4), using Microsoft's classic Northwind sample. The checked-in SSIS project targets SQL Server 2025.

## SQL execution

The six original OLE DB source SELECTs were extracted directly from Package.dtsx and used in SQL INSERT statements against DW_Northwind. This exercises the schema and SQL transformations, while bypassing the SSIS data flow and provider runtime.

- Executed the warehouse DDL repeatedly, including after loading; existing rows were retained.
- Executed manual cleanup and SQL-based loads twice, with dimensions first and facts last.
- Successfully executed scripts 03, 04, 05 and 06 after each load.
- All 22 PASS/FAIL rows in the quality script returned PASS on both cycles and after rerunning the DDL.
- Confirmed that duplicate dates and orphan fact inserts were rejected by constraints.

| Table | Expected | Actual |
| --- | ---: | ---: |
| Products | 77 | 77 |
| Customers | 91 | 91 |
| Employees | 9 | 9 |
| Suppliers | 29 | 29 |
| Time | 480 | 480 |
| Orders (detail rows) | 2,155 | 2,155 |

Gross sales reconciliation returned 1,354,458.5900 on both sides at four-decimal price precision. The source classification selected 2,155 detail rows, with no exclusions for this sample. Optional Employees.Reports contained one null. Results apply to this fixture and execution only.

## Static verification

- Parsed the XML for all five SSIS project files and verified the solution project reference, package presence, seven executable tasks and ten logical-AND precedence constraints.
- Compared the SSIS project files, thirteen screenshots and both original academic documents byte-for-byte with their original Git versions.
- Parsed the five Mermaid diagrams with Mermaid; checked active Markdown fence balance, relative links and image files.
- Verified the social preview dimensions of 1280 × 640.

## Pending runtime validation

Windows, Visual Studio SSIS designer, SQL Server 2025 and the MSOLEDBSQL.1 provider were unavailable for this test. Building the project, running Package.dtsx itself, verifying provider conversions/mappings in that runtime and testing SSIS-level failure recovery remain pending. The commented fact migration has not been applied. The screenshots in the gallery are from the original academic run.
