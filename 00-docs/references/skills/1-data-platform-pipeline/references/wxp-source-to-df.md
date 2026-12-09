# WXP Source To DF New-Page Delivery

Use this reference when the source table comes from WXP and the target table comes from an HDW dictionary or DF target metadata.

## Source Metadata

- Prefer `wxp-mcp` tool `table_analysis`.
- Arguments:
  - `tableName`: source table name, usually uppercase.
  - `projectName`: default `WiNEX` unless the user provides another WXP project.
- Keep raw output in `work/<SOURCE_TABLE>.table_analysis.json` when building downstream mapping or DF tasks.
- Keep a compact field summary in `work/<SOURCE_TABLE>.summary.json` for mapping prompts.

Use these fields for mapping:

| WXP JSON path | Meaning |
| --- | --- |
| `tableName` | source physical table |
| `className` | source logical/Chinese table name |
| `fields[].fieldName` | source column |
| `fields[].displayName` | source column label |
| `fields[].dataType` | Java/data type |
| `fields[].attrLen` | length |
| `fields[].isPk` | primary key |
| `fields[].nullable` | nullable |
| `fields[].description` | business description |
| `fields[].references[]` | referenced entities |
| `fields[].relations[]` | downstream relations |

## Session Failures

If WXP returns authentication/session errors, stop source extraction and ask the user for a fresh Session. Useful user guidance:

1. Log in to WxP operation center.
2. Open the user menu in the upper right.
3. Click "查看Session".
4. Copy the Session value.
5. Update `WXP_TENANTSESSION` in the `wxp-mcp` MCP configuration.

Do not fabricate source columns when WXP metadata cannot be read.

## Mapping SQL

- Generate select-only SQL, not `INSERT`.
- Use one block per target table:

```sql
--- TARGET_TABLE: inp_obs_nb_birth_condi ---
SELECT
    SOURCE.COL AS target_col
FROM SOURCE;
```

- Use target fields as the checklist.
- Prefer exact field-name matches first, then Chinese label/description matches.
- Use `NULL AS target_col` for unresolved target fields and record why.
- Constants and functions are acceptable for system fields when the target dictionary or local DF conventions require them.

## DF New-Page Safety

For `/webui-datafactory/dataIntegrationJob`, always validate the page-visible path:

1. Query `/dataintegration/api/v1/job/pageEtlJob` with the same org and search term the UI uses.
2. Select the exact job row by `jobName`.
3. Call `/dataintegration/api/v1/task/getTaskDetails` with that visible job row.
4. Select the target task by exact `taskName` or target `tableName`.
5. Call `/dataintegration/api/v1/task/getTaskDetail` with that visible task row.
6. Require non-empty `stepList`, `hopList`, and output mappings.

Important: `getJobDetails` can expose a secondary backend/org path for the same job id. Do not claim success from that path unless the page-visible path also shows the graph.

If a task shell exists but is empty, repair that shell rather than creating a duplicate. If a duplicate or old-page `dfDiJob` was created accidentally, clean it up or report the exact residual id.
