# modifier_hdw_full_columns knowledge base

## Source

- Source workbook: `C:\Users\Administrator\Desktop\modifier_hdw_full_columns_20260611.xlsx`
- Main sheet: `完整合并`
- Summary sheet: `汇总`

The workbook summary sheet says `合并总行数=2034`, but the actual readable `完整合并` sheet contains 1734 non-empty records. The local KB uses the 1734 effective rows and keeps the summary-sheet values in `metadata.json` for audit.

## Files

- `modifier_hdw_full_columns.records.jsonl`
  One record per effective row. Use this as the primary source when generating SQL logic.

- `modifier_hdw_full_columns.table_index.json`
  Index by normalized HDW table name.

- `modifier_hdw_full_columns.target_field_index.json`
  Index by both `hdw_table.target_field` and bare `target_field`.

- `modifier_hdw_full_columns.code_index.json`
  Index by modifier code.

- `modifier_hdw_full_columns.source_table_index.json`
  Index by source table name.

- `modifier_hdw_full_columns.source_field_index.json`
  Index by both `source_table.source_field` and bare `source_field`.

- `metadata.json`
  Build metadata, source columns, output files, and record counts.

## How To Use

When generating or repairing HDW extraction SQL:

1. Look up the target field in `modifier_hdw_full_columns.target_field_index.json`.
2. Read matching rows from `modifier_hdw_full_columns.records.jsonl`.
3. Prefer rows where `relation_source` is `modifier与HDW均已关联`.
4. Use `dependency_expression`, `business_description`, `source_table_name`, and `source_field_name` as additional evidence for flag logic.
5. If this KB only provides a business expression like `TAG:xxx = 是` but no source table/field, treat it as a business standard, not executable SQL by itself. Combine it with ODS metadata before generating logic.

Recommended precedence for SQL generation:

1. HDW target metadata for required target columns.
2. ODS source metadata for executable source fields.
3. This modifier KB for business expression, label meaning, and target/source association.
4. Hospital review indicator KB for regulatory definition and dependencies.

## Rebuild

```powershell
$py='C:\Users\Administrator\.cache\codex-runtimes\codex-primary-runtime\dependencies\python\python.exe'
& $py .\references\modifier-hdw-full-columns\scripts\build_modifier_hdw_full_columns_kb.py --source 'C:\Users\Administrator\Desktop\modifier_hdw_full_columns_20260611.xlsx' --out-dir .\references\modifier-hdw-full-columns
```

