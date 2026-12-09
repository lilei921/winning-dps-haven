---
name: data-platform-pipeline
description: Use as the lightweight single entry point for WN_Data_Platform delivery requirements that chain source-table structure discovery from multiple possible sources, TFS latest-bound file download, HDW target DDL/Excel parsing, mapping SQL reuse or generation, and DataFactory new-page job creation or repair. Trigger when the user asks to read WXP/wxp-mcp source table structure, use source naming rules such as WN_ + target table, use provided source documents or metadata, generate mapping SQL, or create a DF extraction package from source and target tables. Route sub-work to db-table-analysis, file-to-md, sql-mapping, and df-job-auto-config instead of duplicating their detailed rules.
---

# Data Platform Pipeline

Use this skill as the coordinator for the common requirement delivery flow. Keep it light: decide the stage order, pass clean inputs to the specialized skill, collect the stage artifacts, and stop on unsafe ambiguity.

## Delegation Map

| Stage | Primary skill | Responsibility |
| --- | --- | --- |
| WXP source table structure | `db-table-analysis` | Fetch WXP table metadata through `wxp-mcp` `table_analysis`; normalize fields for mapping and optional analysis docs. |
| Requirement files and HDW DDL | `data-platform-mcp` | Find the newest bound TFVC changeset, download all retrievable files, execute only requested target-table DDL. |
| Document normalization | `etl-mapping-flow` | Coordinate source and target structure normalization before mapping. |
| File conversion | `file-to-md` | Convert Word, Excel, PDF, SQL, or text structure files to Markdown when needed. |
| Mapping SQL | `sql-mapping` | Generate or repair select-only mapping SQL and mapping quality notes. |
| DataFactory delivery | `df-job-auto-config` | Create or repair DF extraction jobs, actually debug every changed task to success, and optionally schedule. |

Do not copy detailed rules from the delegated skills into this skill. When a stage begins, load the delegated skill and follow its current instructions. Users should only need to invoke this pipeline skill; sub-skills are internal routing targets, not extra user-facing invocation requirements.

## Required Inputs

- requirement ID
- source table structure source: a document, WXP `sourceTableName` plus optional `projectName`, explicit source table list/rule, live DF metadata, downloaded DDL, or another user-provided source location
- org name
- topic parent name
- topic name
- job name
- source datasource and schema
- target datasource and schema

## Optional Inputs

- target structure document
- HDW dictionary workbook and target sheet/table name
- target table list
- mapping SQL file
- DDL file hint
- output root
- whether to add scheduling
- execution mode: `safe` or `fast`

## Defaults

- Output root: `D:\Get-tfs-file\{requirementId}\`.
- Execution mode: `safe`.
- Latest-bound changeset only, unless the user asks for history or comparison.
- Target schema for `HDW_greenplum`: `public` when the user does not provide one.
- Mapping SQL delivery format: select-only SQL, UTF-8, one `--- TARGET_TABLE: table_name ---` block per target table for multi-table DF jobs.
- WXP project: default to `WiNEX` unless the user provides another project name.

## Source Resolution Principles

- Treat source structure and source table naming as pluggable strategies, not fixed assumptions.
- WXP source lookup is only one supported source location. Use it when the user explicitly asks for WXP or provides WXP table/project inputs.
- When the source is WXP, automatically load and use `db-table-analysis`; do not require the user to mention or invoke `db-table-analysis` separately.
- `WN_` + target table name is only one supported source naming convention. Use it when the user explicitly provides that rule or the requirement context clearly says the source tables follow that rule.
- Also accept source structures from user-provided DDL/Excel/Word/PDF/TXT documents, downloaded TFS files, existing mapping SQL, live DataFactory metadata, database table metadata, or any other source location the user specifies.
- When multiple source strategies are possible, prefer the explicit user instruction. If still ambiguous, stop and ask for the source location/rule instead of inventing fields or table names.

## WXP Source Fast Path

Use this path when the user provides a WXP source table name and an HDW target table structure file, even when there is no TFS requirement ID.

1. **Read WXP source structure**
   - Automatically delegate to `db-table-analysis` and its `wxp-mcp` `table_analysis` path; the user does not need to invoke `db-table-analysis` separately.
   - Save the raw table metadata and a compact field list under the current workspace `work/` folder when generating downstream artifacts.
   - If authentication fails, ask for a fresh WXP Session and update the MCP config rather than inventing source fields.
   - For exact WXP rules and error handling, read `references/wxp-source-to-df.md`.

2. **Read target structure**
   - Use `file-to-md` for Excel/Word/PDF/SQL target dictionaries.
   - For HDW workbooks, locate the exact target table or sheet name before extracting fields.
   - Compare workbook target columns with live DF target metadata when creating a DataFactory task; include extra live metadata columns in the task graph if DF requires them.

3. **Generate mapping SQL**
   - Use `sql-mapping`.
   - Prefer a select-only SQL block with `--- TARGET_TABLE: target_table ---`.
   - Do not leave missing target fields unexplained; use `NULL`, constants, functions, or explicit notes.

4. **Create or repair the DF new-page extraction task**
   - Use `df-job-auto-config`.
   - Prefer the new `/webui-datafactory/dataIntegrationJob` API path unless the user explicitly names the old process-design page.
   - When repairing an existing new-page job, validate through the same visible `pageEtlJob -> getTaskDetails -> getTaskDetail` path that the UI uses.
   - Treat any task that is complete only through a secondary org/backend path as incomplete until the visible page path also reads non-empty `stepList`, `hopList`, and mappings.
   - After saving, automatically run and verify a fresh DF debug instance for the task. On failure, inspect its log, repair the specific cause, save and debug again; apply the stop conditions below if a safe fix is unavailable.

## Standard Flow

1. **Bundle requirement files**
   - Use `data-platform-mcp`.
   - Resolve the root work item and child tasks.
   - Select the newest linked TFVC changeset.
   - Download every retrievable file to the output root, preserving basenames.
   - Write `.logs\download-summary.json`.

2. **Execute target DDL when requested**
   - Use `data-platform-mcp`.
   - Scope execution to the requested or inferred target tables.
   - Prefer the DDL file that matches the requirement subject, explicit hint, or target table names.
   - Write `.logs\execution-summary.json`.

3. **Prepare mapping SQL**
   - Reuse a provided mapping SQL first.
   - If no mapping SQL is provided, search the output root for existing mapping SQL before generating a new one.
   - If generation is required, use `etl-mapping-flow`; let it call `file-to-md` and `sql-mapping`.
   - If the generator cannot handle the available source/target formats, stop with a clear skip reason instead of silently inventing SQL.

4. **Resolve DF target tables**
   - Use the explicit target table list when provided.
   - Otherwise use `.logs\execution-summary.json`.
   - Otherwise infer target tables from downloaded target DDL.
   - Stop if no target tables can be resolved.

5. **Deliver DataFactory job**
   - Use `df-job-auto-config`.
   - For new `/webui-datafactory/dataIntegrationJob` jobs, pass the mapping SQL file as script input.
   - Pass org, topic parent, topic, job name, source/target datasource, schemas, target tables, and scheduling flag.
   - Treat an empty DF shell as incomplete. Require final persisted validation from the delegated skill.

6. **Debug every delivered extraction task**
   - Use `df-job-auto-config` to actually debug each task created or changed in this run; SQL preview and a successful save are not substitutes.
   - Follow each newly created run instance to `SUCCESS`, checking its log and read/write counts. If it fails, fix the evidenced SQL, mapping, metadata, or connection issue, save, and rerun that task until it succeeds.
   - Keep retries scoped to the affected task. Do not change unrelated jobs, data, scheduling, or permissions to obtain a passing status. Stop and report the failed task and exact blocker when repair needs unknown business rules, missing access, or unsafe changes.

## Completion Check For WXP-To-DF Work

Report complete only when all are true:

- WXP source structure was fetched from `wxp-mcp` or the user provided a source DDL fallback.
- Target table fields were parsed from the provided HDW dictionary or target metadata.
- Mapping SQL exists as a UTF-8 select-only block for each target table.
- The new-page DF task is visible under the requested org/job and the visible-page open path reads back non-empty graph and mappings.
- Every task created or changed in this run has a fresh DF debug instance in `SUCCESS`; report 0-row runs as execution-only validation.
- Any accidental old-page `dfDiJob` records created during repair were removed or clearly reported as residual cleanup.

## Fast Path Script

Use the bundled runner when all required inputs are known and the default flow is appropriate:

```powershell
python C:\Users\shiyi\.codex\skills\data-platform-pipeline\scripts\run_pipeline.py `
  --work-item-id 223487 `
  --source-doc "C:\path\to\source-structure.sql" `
  --org-name "example-org" `
  --topic-parent-name "example-topic-parent" `
  --topic-name "example-topic" `
  --job-name "example-job-name" `
  --source-datasource "example-source-datasource" `
  --source-schema dbo `
  --target-datasource "example-target-datasource" `
  --target-schema public `
  --schedule
```

For repeatable runs, copy and edit `config.example.json`, then run:

```powershell
python C:\Users\shiyi\.codex\skills\data-platform-pipeline\scripts\run_pipeline.py `
  --config "C:\path\to\pipeline-config.json"
```

## Stage Artifacts

Report these when present:

- `.logs\download-summary.json`
- `.logs\execution-summary.json`
- normalized source Markdown
- normalized target Markdown
- reused or generated mapping SQL path
- `.logs\pipeline-summary.json`
- DF job ID, target tasks, mapping counts, and scheduling verification when requested

## Stop Conditions

Stop and report the exact blocked stage when:

- no latest changeset can be resolved;
- no target DDL or target table list can be identified;
- schema validation fails or the target schema is ambiguous;
- mapping SQL is missing and cannot be generated from available files;
- a multi-table SQL file parses fewer blocks than expected;
- the DF runner creates only a shell or returns failed validation;
- a changed DF task cannot be debugged to `SUCCESS` after evidence-based, safely scoped repair;
- scheduling was requested but only a shell schedule row is visible.

## Guardrails

- Do not execute unrelated SQL files just because they were downloaded.
- Do not fall back to older changesets without explicit user request.
- Do not rename downloaded TFS files except to avoid same-folder basename collisions with `__2`, `__3`, etc.
- Do not duplicate DataFactory API details here; use `df-job-auto-config`.
- Do not duplicate field-mapping rules here; use `sql-mapping`.
- Keep logs under `.logs` so the requirement folder stays focused on business files and generated SQL.
- Keep final answers short: output directory, stage status, important artifact paths, DF validation, and any skipped stage reason.
