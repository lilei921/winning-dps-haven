# ODS Table Manifest Knowledge Base

Source file: `C:\Users\Administrator\Desktop\ods_table_manifest.md`  
Generated at: `2026-06-13T16:41:49`

## Purpose

This KB records the authoritative schema ownership for ODS tables. When generating, validating, or repairing SQL, resolve each source table through this KB first and write the qualified table as `<schema_name>.<table_name>`.

## Files

- `ods_table_manifest.tables.jsonl`: one table per line, including `schema_name`, `table_name`, `qualified_table_name`, field count, source script, and definition line.
- `ods_table_manifest.schema_index.json`: grouped table list by schema.
- `ods_table_manifest.table_to_schema_index.json`: table-name to owning schema lookup for SQL generation and validation.
- `metadata.json`: generation metadata, schema counts, and duplicate table names.

## Scale

- Schemas: 6
- Tables: 265

## Schema Distribution

| Schema | Tables |
|---|---:|
| `ods_blsj` | 15 |
| `ods_nms` | 5 |
| `ods_win60` | 171 |
| `ods_wn_icu` | 21 |
| `ods_wn_lis` | 28 |
| `ods_wn_sm` | 25 |

## Reuse Rules

1. Before writing or repairing SQL, look up every ODS table in `ods_table_manifest.table_to_schema_index.json`.
2. Use the manifest-qualified name, for example `ods_wn_sm.th_busi_operation_info`, instead of assuming `ods_win60`.
3. If a table name appears under multiple schemas, do not guess. Use field metadata and business context to choose; if still ambiguous, report the table as a KB gap.
4. If a SQL script references an ODS table with a schema that is not listed for that table, treat it as a schema mismatch and fix it before delivery.
5. Keep `references/ods-source-table-structure/` as the field-level KB; use this manifest KB as the table-schema ownership KB.
