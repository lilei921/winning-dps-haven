# Post-Repair Runtime Check Standard

After SQL validation/repair, the generated scripts must pass both static validation and rollback-only runtime validation before delivery or DataFactory overwrite.

## Required Checks

1. Static KB validation:
   - target columns are complete
   - flag fields have real logic or documented unresolved KB gaps
   - no direct hardcoded unresolved `98176`
   - ODS table schema ownership matches `references/ods-table-manifest/`
   - no forbidden patterns such as `SELECT *`, `WITH`, or unresolved placeholders

2. Runtime rollback validation:
   - execute each generated SQL file against the target HDW database inside a transaction
   - replace `${TIMESTAMP}` with a safe timestamp literal during validation
   - rollback after each script, never commit validation writes
   - verify syntax, source/target table existence, column existence, type conversion, function usage, and executable join logic

3. Type conversion review:
   - numeric casts must guard non-numeric text before casting
   - timestamp/date casts must use real timestamp/date fields or verified parseable values
   - joins must not rely on unverified casts/functions in ordinary `ON` conditions
   - CASE expressions must return compatible types for the target column

## Reusable Command

```powershell
python scripts/check_sql_runtime_rollback.py --sql-dir runs/<job>_sql_export --out-dir runs/<validation_dir>
```

Database connection settings are read from `C:\Users\Administrator\Desktop\新版skill\DF作业自动校验更新Skill\config\postgresql_connections.json` (relative path `config/postgresql_connections.json`). The live config uses the `password` field; do not print the password in reports or handoff notes.

The report is written to:

```text
runs/<validation_dir>/runtime_rollback_check_report.json
```

## Delivery Rule

Do not mark SQL repair as complete if runtime rollback validation was not run. If the database is unavailable, state clearly that runtime validation is pending and do not claim the script is guaranteed error-free.
