# Technical audit

## Confirmed findings and remediation

| Finding in original repository | Effect / action |
| --- | --- |
| Unclosed README code fences, incomplete tree, incorrect case in file links | Replaced with bilingual READMEs and linked documentation; originals preserved. |
| Source, screenshots and academic references separated by Spanish folder names | Consolidated under sql/ and docs/; SSIS files retained together. |
| FLOAT monetary fact price | Approximate arithmetic; the OLE DB source exposes currency (DT_CY), but the destination metadata expects double precision (DT_R8). Analytics cast to four-decimal precision; migration proposes DECIMAL. |
| Fact has no PK, OrderID, or Discount | No defensible distinct order counts, duplicate identity, or net revenue; optional design proposal requires remapping. |
| Time dates originally unconstrained | Multiple matching dates can multiply facts. Revised DDL enforces unique date and fails on pre-existing duplicate dates. |
| No supporting fact FK indexes | Added five named nonclustered indexes to revised bootstrap. |
| Original DDL and manual cleanup not repeat-safe/atomic respectively | Bootstrap guards object creation; manual cleanup is transactional. Package cleanup remains separately embedded. |
| Non-null key/date filters and inner joins | Excluded records are possible; reconciliation and exclusion reports added. Missing category can also cause fact FK failure. |
| Warehouse full refresh has no global transaction | Failure can expose partial data. Documented recovery and single-run requirement. |
| Localhost, integrated security, MSOLEDBSQL.1, SQLServer2025, EncryptSensitiveWithUserKey | Documented configuration and runtime prerequisites; no passwords found in the checked-in connection strings. |
| Date labels depend on SQL session language; regenerated identity keys | Analytics group by numeric month/date. Keys are not stable across refreshes. |
| No tracked bin/obj/ISPAC outputs; .database, .dtproj, .slnx, Project.params are project files | Preserved project metadata and extended ignore rules for local artifacts. |
| Historical screenshots only | Evidence preserved and clearly dated as original execution. No new runtime result claimed. |

## Future improvements

- Preserve source order-line key and discount; use exact decimal prices and enforce fact uniqueness after mapping validation.
- Add stage-and-publish full refresh, explicit reject logging, load ID, incremental loading and orchestration.
- Evaluate unknown dimension members, slowly changing dimensions, date spine, and source change tracking.
- Review query plans before replacing or adding indexes; no benchmark was performed.
- Test SSIS failure recovery and repeated refresh on Windows; the SQL-only repeatability check is recorded in [verification](verification.md).

The optional migration is a commented design proposal. Its activation requires a separate warehouse, mapping changes, reload and validation.
