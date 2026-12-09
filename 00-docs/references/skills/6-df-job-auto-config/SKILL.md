---
name: df-job-auto-config
description: Use when Codex needs to create, update, inspect, or repair DataFactory data integration jobs. Supports old `/webui-datafactory/processdesign` jobs via existing scripts/API, and new `/webui-datafactory/dataIntegrationJob` jobs via the new dataintegration API and in-app browser workflow. Especially useful for generating generic extraction packages with `TableInput to TableOutput`, adding multiple target tables under a topic/job group, cloning proven task graph structures, validating `stepList`/`hopList`/mappings, and avoiding old dfDiJob/dfScWorkflow payloads on the new page.
---

# DataFactory Job Auto Config

Always identify which DataFactory page/model is being used before changing data.

## Route By Page

1. For old `/webui-datafactory/processdesign`:
   - Use `references/datafactory-api.md`.
   - Use `scripts/df_job_client.py` and `scripts/df_batch_transform.py`.
   - Treat `SubTransform`, parent/child workflows, and `dfScWorkflow` payloads as old-page concepts.

2. For new `/webui-datafactory/dataIntegrationJob`:
   - Do not reuse old `dfDiJob/save`, `SubTransform`, or `dfScWorkflow` assumptions.
   - Prefer the new service prefix `/dataintegration`.
   - Use the in-app browser to confirm visible state when page behavior matters.
   - Prefer the scripted automation path in `scripts/new_page_job_runner.py` for script-input jobs.
   - Use ad-hoc API automation only after confirming the new API shape for the current task.
   - Read `references/new-data-integration-observations.md` when creating or repairing new-page extraction packages.

## Recommended Fast Path

For the common "one parent job + many script-input child tasks + optional scheduling"
flow on the new page, prefer this order:

1. Parse the multi-target SQL file with the ASCII-first block convention:
   - preferred: `--- TARGET_TABLE: table_name ---`
   - compatible: `-- 目标表: public.table_name`
   - SQL files must be UTF-8. Chinese comments and literals must stay readable after save and readback.
   - Default delivery is select-only mapping SQL. Do not expect `insert into`.
2. Run `scripts/new_page_job_runner.py` to:
   - resolve org, topic, and datasource IDs,
   - create or repair the parent job shell,
   - clone a proven `SqlInput -> TableOutput` task template,
   - rebuild source columns, target columns, and exact-name mappings,
   - optionally attach the parent job to scheduling,
   - emit one final JSON summary.
3. Only fall back to hand-built API calls or browser-only repair when the runner
   reports a backend-state problem or a missing template.

Example:

```powershell
$skill = Get-ChildItem 'C:\Users\shiyi\.codex\skills' | Where-Object { $_.Name -like 'DF*Skill' } | Select-Object -First 1
$runner = Join-Path $skill.FullName 'scripts\new_page_job_runner.py'
python $runner `
  --org-name '卫宁5X' `
  --topic-parent-name '5xHIS+WiNEX' `
  --topic-name '输血信息' `
  --job-name '5X-血型鉴定回写检验5.0' `
  --source-datasource '检验50' `
  --source-schema 'dbo' `
  --target-datasource 'HDW_greenplum' `
  --target-schema 'public' `
  --target-table 'medtech_lis_report' `
  --target-table 'medtech_lis_report_result' `
  --sql-file 'D:\Get-tfs-file\223487\映射SQL_血型鉴定_to_medtech_lis_report.sql' `
  --schedule
```

## New Page Core Facts

- The visible URL may be `/webui-datafactory/dataIntegrationJob`, but the actual micro-app assets are usually under `webui-integration`.
- The new API service prefix is lowercase `/dataintegration`, for example `/dataintegration/api/v1/job/saveJob`.
- The old uppercase `/dataIntegration/...` prefix can return 404 for the new app.
- A new-page extraction package is a job with one or more `DF` tasks.
- Each saved extraction task should normally have one supported input step and one output step:
  - table-input mode: `TableInput -> TableOutput`.
  - script-input mode: `ScriptInput -> TableOutput` or the exact script-input step type observed in the current app.
  - `hopList`: one edge from input step to output step.
  - output mappings on `TableOutput.mappings`.
- Input-mode default: if the task is a single-table extraction, use table-input mode by default. For all other extraction cases, use script-input mode by default unless the user explicitly requests table mode.
- A job/task shell can exist while its task graph is still empty. Do not treat shell creation as complete.

## Actual Debugging After Delivery

- After saving and reading back each new or modified extraction task, automatically start a real DF debug run for that task. Do not count SQL preview, save success, test submission, or an older successful instance as a passing debug.
- On the new page, resolve the exact visible task through `pageEtlJob -> getTaskDetails -> getTaskDetail`. Capture existing run IDs before calling `testTask` with the current task graph and worker group; follow only the new instance until a terminal state, then inspect its log and read/write counts.
- If the new instance fails, use the error log to make the smallest relevant SQL, mapping, step, datasource, or metadata correction. Save, read back, and debug the affected task again. Continue this repair-and-retest loop while the cause is evidenced and the fix is safe.
- Require a fresh `SUCCESS` for every changed task before reporting the package complete. A successful 0-row run proves execution only, not business-field correctness. If the cause cannot be safely resolved, or access/business rules are missing, stop and report the task, instance ID, error, and needed input; never claim success or repeat the same failing run indefinitely.
- Inspect the task's write mode and debug scope before running; debugging may write target data. Do not start whole-job scheduling, change unrelated tasks, or alter permissions merely to force a passing run.

## Input Contract

Use these inputs for generic new-page extraction packages:

- target org or org name
- topic parent name
- topic or job-group name
- job name
- source datasource name
- `sourceSchemaName`
- target datasource name
- `targetSchemaName`
- target table list
- optional source-table naming rule
- optional input mode: `table` or `script`
- optional script SQL and script output columns when input mode is `script`

For script-input jobs, prefer one SQL file containing one block per target table
instead of pasting many ad-hoc SQL snippets into the prompt.

Schema handling rules:

- Treat the target org as required input in multi-org environments.
- Resolve the target org before any job lookup, creation, repair, or scheduling step.
- Do not guess the org from topic name alone when multiple orgs exist.
- Treat `sourceSchemaName` and `targetSchemaName` as first-class input variables.
- If the user explicitly provides a schema, use it exactly.
- If the user does not provide `targetSchemaName` and the target datasource is `HDW_greenplum`, default to `public`.
- If the user does not provide another datasource's schema, use a known-good environment default only when one is already verified in the current run.
- If schema-related validation fails, a target table cannot be found, or the backend reports a schema/table conflict, stop and ask the user to confirm the schema instead of silently guessing.
- For new-page APIs, prefer the field names `sourceSchemaName` and `targetSchemaName`. Do not assume older short names such as `sourceSchema` or `targetSchema` will be accepted.

## New Page Generic Workflow

Use this when the user asks to create or update a new data integration extraction package.

Execution mode guidance:

- Default to `safe` mode unless the user explicitly asks for a faster run.
- `safe` mode still performs real writes. It is not a draft mode.
- `fast` mode may also perform real writes, but should reduce intermediate checks and rely more on a final consolidated verification pass.
- In `safe` mode, improve speed by batching preparation work instead of removing critical validation:
  - resolve org, topic, datasource, product, and target-table metadata once per run, then reuse them across all target tasks;
  - parse all script SQL blocks before creating or repairing any task shells;
  - prefetch a pool of IDs from `/dataintegration/api/v1/basic/getId` and consume them locally for steps, tables, columns, mappings, and hops;
  - create or repair all requested task shells first, then perform graph repair in sequence;
  - prefer one final consolidated verification pass after all target tasks are saved, instead of repeating the same full readback after every small sub-step;
  - keep mandatory checkpoints, but avoid duplicate re-queries when the same data was already confirmed in the current stage.

1. Collect target inputs:
   - target org or org name.
   - topic parent and topic/group name.
   - job name.
   - source datasource name and `sourceSchemaName`.
   - target datasource name and `targetSchemaName`.
   - target tables.
   - optional source table naming rule, commonly `WN_` + uppercase target table.
   - input mode:
     - `table` for single-table extraction by default, using the existing `TableInput -> TableOutput` path.
     - `script` for every non-single-table extraction by default, using `ScriptInput -> TableOutput`.
     - If the user explicitly overrides the mode, follow the user after confirming required metadata is available.
   - for script input, collect `sourceSql` or one SQL per target table. Also collect expected SQL output columns if the system cannot infer them from metadata.
   - if the job name or topic contains Chinese, send it through Python `requests` with UTF-8 JSON or a Python unicode literal. Do not rely on inline PowerShell console text for Chinese names.
   - if the user already has a multi-target SQL file, do not manually copy its SQL into shell commands; pass the file path to `scripts/new_page_job_runner.py`.

2. Resolve IDs from current system data:
   - Resolve the target org ID from `/dataintegration/api/v1/basic/getSysOrgs` or another verified org source.
   - Get topic tree with `/dataintegration/api/v1/basic/getTopicTree`.
   - Get datasource IDs from the datasource API used by the current app.
   - Get products with `/dataintegration/api/v1/basic/getEtlProducts` if product ID is not known.
   - Avoid hard-coding org IDs, topic IDs, datasource IDs, product IDs, or schemas unless the user explicitly wants the same environment values.
   - In `safe` mode, fetch these shared metadata objects once and cache them for the whole run instead of re-requesting them per target table.

3. Before creating, check existing jobs:
   - Prefer `/dataintegration/api/v1/job/pageEtlJob` or another current-page list API to inspect existing jobs in the target org.
   - Use `/dataintegration/api/v1/job/getJobDetails` only as a secondary lookup when its payload shape is already known to work for the current environment.
   - Check exact job name, org ID, and topic ID.
   - If an exact job exists, update or repair it instead of creating a duplicate unless the user asks for a copy.
   - If a similarly named copy exists, use it only as a template or evidence, not as the requested target.
   - In multi-org environments, always scope the check to the intended target org. Do not trust an unscoped job list.
   - When an exact job already exists, inspect whether it is only a shell before deciding to create anything new.
   - If the exact job already has the expected tasks but one or more tasks still have empty `stepList`, treat it as a repair flow, not a create-new flow.
   - If the exact job already has complete tasks with valid `stepList`, `hopList`, and mappings, report success or continue to scheduling instead of recreating the job.
   - When the user is looking at the new page, treat `pageEtlJob -> getTaskDetails -> getTaskDetail` as the authoritative visible path. Do not rely only on `/job/getJobDetails`, because the same job id can expose a secondary org/backend task row that is not the task the UI opens.
   - If the visible path has an empty target task but `/job/getJobDetails` shows a complete same-name task under another `orgId`, repair the visible task row instead of claiming completion. Match by target `tableName` as well as `taskName`, because a visible shell can initially be named with lowercase table name.

4. Create or update the job shell with `/dataintegration/api/v1/job/saveJob`:
   - Include generic job fields such as `jobName`, `orgId`, `topicId`, `productId`, source/target datasource IDs, `sourceSchemaName`, `targetSchemaName`, `etlType: 0`, and `tasks`.
   - For each target table task, set `taskType: "DF"` and `operateType: "ADD"` for new rows.
   - Verify the job exists after saving.
   - Re-query the saved row by exact `id` and inspect the persisted `jobName`, especially when the name contains Chinese.
   - If the saved name appears as `????` or mojibake, immediately fix it with a second `saveJob` call using a Python unicode literal such as `WN_DataUpLoad-\u836f\u54c1\u7ba1\u7406`.
   - Treat Chinese `tableComment` or other descriptive text as lower priority than the exact job and task names. If inline console encoding may corrupt comments, omit or repair the comment later rather than risking a broken create call.
   - Do not use the returned task `type` field as the main DF completion signal. New-page `saveJob` can return rows whose `type` looks like `EnteringLake` while the real `taskType` is still `DF`.
   - In `safe` mode, prefer one shell save that includes all requested target tasks for the job, rather than one `saveJob` call per target table.

5. Verify every task after job save:
   - Call `/dataintegration/api/v1/task/getTaskDetails`.
   - Call `/dataintegration/api/v1/task/getTaskDetail` for each task.
   - Confirm `stepList`, `hopList`, and mappings are present.
   - If `stepList` is empty, the extraction package is not complete.
   - For `getTaskDetails`, prefer sending the full job object returned by `getJobDetails` rather than only `{jobId, orgId}`. In observed new-page behavior, the minimal payload can still fail with `jobId and orgId is null!`.
   - For `getTaskDetail`, prefer sending the exact task object returned by `getTaskDetails` rather than a hand-built minimal object.
   - Use this verification phase as the retry gate. Do not blindly call `saveJob` again if the exact job and task shell already exist.
   - In `safe` mode, use this as a stage gate:
     - one verification pass after shell creation to confirm the intended task set exists;
     - one final verification pass after all task graphs are saved;
     - optional scheduling verification only after the DF graph stage is complete.
   - Do not perform a full repeated detail read after every tiny in-memory adjustment when no write occurred between those checks.

6. Generate or repair task graphs:
   - For script-input mode, prefer `scripts/new_page_job_runner.py` over turn-local one-off code.
   - Prefer cloning a proven same-shape task from an existing saved new-page job when available.
   - For table-input mode, clone `TableInput`, `TableOutput`, `hopList`, columns, and output mappings.
   - For table-input mode, never leave cloned source-table state in place. After cloning a proven `TableInput -> TableOutput` graph, rewrite the input step `tableName`, `logicTableName`, `tableAlias`, `datasourceId`, `schemaName`, source table object, source columns, and all output mappings to the current source table.
   - When table-input jobs use the common incremental condition, rewrite `TableInput.whereString` to the current source table alias, for example `WN_TARGET_TABLE.MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}`. Do not leave a template table such as `WN_OUTP_DX_PRINCIPAL` in `whereString`.
   - Verify table-input graph semantics by locating one `TableInput`, one `TableOutput`, and one hop whose `fromStepId` is the input step ID and whose `toStepId` is the output step ID. Do not rely on `stepList` order alone; the backend can read back steps as `TableOutput, TableInput` even when the hop direction is correct.
   - For script-input mode, clone a proven script-input task from the same new page before automating. Do not guess the script step type or payload field names if they have not been observed in the current environment.
   - Replace all job/task/org IDs with the target job/task IDs.
   - Generate new IDs via `/dataintegration/api/v1/basic/getId` for copied steps, source tables, columns, mappings, and hops.
   - Reuse the target task's existing target `tableId` when saving the output table.
   - Keep the target task's `createTime`; `saveTaskDf` updates can fail if `etl_task.create_time` is null.
   - For a generic extraction package, it is usually more robust to clone only the proven two-step graph shape, rebuild source and target tables and columns from `getTables` plus `getColumns`, then call `/dataintegration/api/v1/task/generateMapping`.
   - In table-input mode, rebuild source table metadata from `getTables` plus `getColumns`.
   - In script-input mode, source columns come from the SQL output, not from a physical source table. Prefer an API-supported SQL metadata/preview endpoint if observed; otherwise require the user to provide output column names and types, or clone them from an existing same-SQL-shape task.
   - In script-input mode, save the SQL text on the input step exactly where the observed script-input template stores it. Preserve datasource, schema, alias, and script-specific fields from the template unless the user provided replacements.
   - In `safe` mode, parse and normalize every script SQL block before the first write, then reuse the parsed aliases and target-column plan during graph generation.
   - Observed backend field names for script input:
     - step type is `SqlInput`.
     - SQL text is stored on the input step as `sqlScript`.
     - script source table is usually a view-like source table named and aliased as `sqlTable`.
     - the output step remains `TableOutput`.
     - `TableOutput.operateType` should use the backend enum value `merge`; do not send `"ADD"` as a step `operateType`.
     - keep the visible component node names at the default labels `脚本输入` and `库表输出` unless the user explicitly requests custom names.
   - In observed new-page UI, the saved script-input node is displayed on the canvas as `SQL转换`, while the palette item is named `脚本输入`.
   - Keep the visible default component labels as `脚本输入` and `库表输出`. Do not rename them unless the user explicitly requests it.
   - In observed script-input mappings, source fields are exposed as `sqlTable.<column_name>` in the `库表输出` mapping tab. Do not build source mappings from a physical `WN_` source table in script mode.
   - In script-input mode, open or clone the `库表输出` mapping tab after SQL output columns exist, then use the page's mapping behavior equivalent to `刷新并智能填充` or `/dataintegration/api/v1/task/generateMapping`; verify that each mapped source field uses the `sqlTable.` prefix.
   - If target fields remain mapped to `点击输入`, treat the script-input task as incomplete even if the graph saves.
   - When parsing a script SQL `select` list, find the top-level `FROM` only. Do not split on `FROM` inside subqueries or `OUTER APPLY`.
   - When saving SQL that contains Chinese literals or comments, write through a UTF-8 Python file or Unicode literals. Do not pass the SQL through an inline PowerShell pipeline that can turn Chinese text into `????`.
   - When rebuilding metadata, assign fresh IDs for each cloned source column, target column, source table, step, and hop. Keep the target task's own output `tableId`.
   - Do not trust fuzzy `tableNameLike` search results by themselves. `getTables` can return many near matches. When the exact table is known, match it client-side by exact lowercase table name after the response is returned.
   - Save the graph with `/dataintegration/api/v1/task/saveTaskDf`.
   - In `safe` mode, save all requested task graphs first, then run one consolidated verification summary that reports per-task step types, source-column count, target-column count, mapping count, and whether SQL text was preserved.
   - For table-input final verification, also report each task's source table, `whereString`, hop direction, target column count, and mapping count. Treat any cloned-template table name in `whereString` as a failed repair even if mappings are present.
   - Script-input hard rules learned from `surg_anes_post_visit`:
     - Task-shell creation uses `task.operateType: "ADD"` in `saveJob`; DF graph steps must not use `"ADD"` as `stepList[*].operateType`.
     - Use `SqlInput.operateType = null` and `TableOutput.operateType = "merge"` unless a freshly cloned working template proves otherwise.
     - Use `SqlInput.sqlScript` for the SQL body and keep the script source table named and aliased as `sqlTable`.
     - Keep component node names at the defaults `脚本输入` and `库表输出` unless the user explicitly requests custom node labels.
     - When parsing SQL aliases, locate the top-level `SELECT ... FROM`; do not stop at `FROM` inside subqueries, scalar subselects, or `OUTER APPLY`.
     - When manually creating SQL output columns, include non-null defaults on every column: `autoIncrement1: 0`, `isPrimarykey: 0`, `notNull: 0`, `checked: 1`, and `columnScale: 0`.
     - Missing `autoIncrement1` causes a PostgreSQL not-null failure on `etl_task_column.auto_increment_1`; fix the payload, then retry `saveTaskDf`.
     - Map SQL aliases to target columns by exact lowercase name equality only. Report unmatched target columns; do not fuzzy-map near names unless the user provides an explicit mapping.
     - Prefer Markdown script block markers in the ASCII format `--- TARGET_TABLE: table_name ---` to avoid Chinese console encoding issues. For backward compatibility, also accept markers like `-- 目标表：table_name`, `--- 目标表：table_name ---`, and full-width or half-width colons. Parse all blocks before creating task shells; if only one block is parsed from a multi-table file, stop and fix the parser instead of creating a partial job.
     - After saving, verify `SqlInput.sqlScript` still contains the intended Chinese text, not `????`; if not, repair through a UTF-8 Python file or Unicode literals.
     - When the SQL can be expressed without a CTE, prefer a plain `SELECT` or inline derived table over `WITH` so the script is easier to review and maintain.
     - A successful script-input task should verify as one `SqlInput`, one `TableOutput`, one hop, non-empty source columns, target columns, and mappings.
     - If the SQL file contains more source aliases than the target table has columns, keep only exact-name mappings and leave the extra source aliases unmapped; do not force fuzzy mappings.

7. Handle backend dirty-state failures carefully:
   - If task creation fails with a duplicate-key or table-check error that references a table unrelated to the current request, treat it as a backend dirty-state or cache issue instead of a user-input issue.
   - A representative example is `Duplicate key CheckTableVo{tableName='cli_diag_system_mapping', schemaName='ods'}` while creating tasks for a different package.
   - Another representative example is a duplicate-key or check-table error on an unrelated table such as `chart_item_value` while creating a completely different extraction package.
   - Do not keep retrying blind task creation when the reported conflicting table is outside the requested target tables.
   - Preserve the created job shell if it already exists, report the exact job ID, and tell the user the task-creation step was blocked by backend state.
   - In that state, recommend one of: system-admin cleanup or restart, waiting for backend state to clear, or user-side UI completion if the page can still proceed manually.
   - Before any retry after this kind of failure, re-query by exact job name in the intended org and topic:
     - if no exact job exists, a clean create can be attempted later;
     - if an exact shell job exists, prefer repairing that existing shell instead of creating another duplicate;
     - if the shell now has tasks but empty `stepList`, continue from graph repair;
     - if the shell is already complete, do not retry creation.
   - Do not interpret a later success from the same skill as proof that the earlier failure was user error. Treat it as evidence that the backend state changed between attempts.

8. Final validation:
   - Re-query each task detail.
   - Report job ID, topic/group, source/target datasources, schemas, task names, step count, hop count, and mapping count.
   - If using the browser, reload the page when visible list data appears stale.
   - For new-page jobs opened from the list, final validation must include the visible-page path: exact row from `/dataintegration/api/v1/job/pageEtlJob`, children from `/dataintegration/api/v1/task/getTaskDetails`, and the target child detail from `/dataintegration/api/v1/task/getTaskDetail`. If this path reads empty, the task is incomplete even when a secondary detail path reads complete.

9. Continue to schedule center after job creation when the user wants the new-page job added to scheduling:
   - Preferred attach-phase verification order:
     - first verify through a scheduling API when available;
     - otherwise verify through the schedule center list;
     - never use popup close as the only success signal.
   - For a newly created job or a newly added extraction task, add scheduling only to the periodic/BATCH schedule by default.
     - Do not automatically add new extraction tasks to realtime/STREAM schedules, even when the containing job already has realtime schedules for older tasks.
     - Add realtime/STREAM scheduling only when the user explicitly asks for realtime scheduling.
     - Verify at task level, not only job level: the expected child task must read back with a non-empty BATCH `scheduleTasks` entry.
   - If the user only asks for `加入调度`, the workflow may stop after the attach phase, but only after verifying that the target job really generated a schedule task rather than merely closing the popup.
   - Observed attach-phase UI pattern:
     - click `加入调度`;
     - a popup appears;
     - check the target job;
     - choose the execution mode;
     - click `确定`;
     - the popup closes.
   - Do not treat popup close by itself as success. After `确定`, verify that a schedule task was actually generated for the target job.
   - Treat `加入调度` as the minimum post-create follow-up for new-page extraction jobs unless the user explicitly asks to stop at job creation.
   - Use `browser:control-in-app-browser` to trigger the visible `加入调度` action from the new data integration page when page behavior matters.
   - Do not treat a same-name row in the schedule center list as enough by itself; distinguish a formal schedule entry from an empty shell row.
   - If the target row still looks incomplete after landing on the schedule list, open that schedule object and continue in its editor page instead of stopping at the list view.
   - The observed formal schedule flow is: trigger `加入调度`, land on `/webui-datafactory/scheduleJob`, open the target schedule object, complete the scheduling form, save, then re-check the list row.
   - The schedule editor can require fields such as `调度编排名称`, `主题分类`, `调度优先级`, `集群管理`, `工作节点`, `租户`, `备注`, `执行策略`, and advanced options like `通知策略` and `失败策略`.
   - The minimum formal success signal for this step is:
     - the page navigates to `/webui-datafactory/scheduleJob`, and
     - the target schedule object can be opened in its editor page, and
     - the required scheduling form is saved, and
     - the schedule center list shows the target job name as a non-shell row.
   - Prefer matching the target row against a known-good same-org schedule pattern. At minimum, verify visible columns such as `所属机构`, `主题分类`, and `调度周期`.
   - If the row only shows the job name but fields like `主题分类`, `调度周期`, or `父级调度` are still empty placeholders, treat the schedule step as incomplete and report that it is only a shell.
   - Do not assume `新增编排`, `归类`, `备注上线`, or `批量上线` are required every time. First follow the observed editor-form path for the target schedule object, and only continue into extra list actions when the user-observed workflow clearly requires them.
   - Treat formal scheduling as partially observation-driven in this environment until the exact save route is confirmed. If the browser trail is unstable or the editor save cannot be verified, stop and report incomplete scheduling rather than claiming success.
   - Do not infer backend scheduling routes directly from frontend helper names. Names such as `singleCreateSchedule`, `batchCreateSchedule`, `getDfClusterManagers`, `getWorkerGroupList`, `getTenantList`, and `testExecuteJob` are useful clues but are not enough by themselves to prove callable API paths.
   - Treat `dispatchCenterService` as the likely scheduling service boundary for the new page, but require live verification before using guessed URI mappings. Do not assume these helpers map directly to `/dataintegration/api/v1/...` or to a guessed `/dispatchCenterService/api/v1/...` controller path.
   - Observed backend clue for attach-phase verification:
     - `POST /dispatchCenterService/api/v1/jobInfoAll/saveScheduleJob` is real.
     - It accepts `jobIds` as a string, not a JSON array.
     - A response like `调度任务创建成功` is only a candidate success signal and must still be followed by verification that the target job now has a generated schedule task.
   - Newly verified new-page scheduling routes:
     - `POST /dataintegration/api/v1/job/batchCreateSchedule` is the real backend route used by the `加入调度` popup that asks for execution mode and cluster.
     - The popup submit payload shape is `{ executionModes, workCluster, jobList }`.
     - `jobList` must contain real new-page job objects from `/dataintegration/api/v1/job/pageEtlJob`; heavily simplified fake objects can trigger `10001` or misleading duplicate checks.
     - `POST /dataintegration/api/v1/job/createSchedule` is the real single-row route used by the visible `加入调度` button on an individual child-task row.
     - The single-row flow does not use a bare child task. It rebuilds the parent job object, then sets `tasks` to exactly one real child task object returned by `/dataintegration/api/v1/task/getTaskDetails`.
     - `POST /dataintegration/api/v1/job/singleCreateSchedule` is not the creation route for this step; in observed runs it expects an already existing schedule task and can return `未发现此作业对应的调度任务!`.
     - If `batchCreateSchedule` returns `非隶属机构，无操作权限`, switch the auth context to the target job's `orgId` before retrying.
     - If `batchCreateSchedule` returns `已存在同类型的同名的调度作业`, do not keep creating. Re-read the parent job through `/dataintegration/api/v1/job/pageEtlJob` and inspect its `scheduleJobs` and `scheduleState` again.
     - After `batchCreateSchedule` returns success, re-read the exact parent job through `/dataintegration/api/v1/job/pageEtlJob` and verify `scheduleState = 1`, `scheduleJobs` is non-empty, and every expected child task has at least one `scheduleTasks` entry. A success response alone is not enough.

   - Preferred verification signals for `已生成调度任务`:
     - `GET /dispatchCenterService/api/v1/jobInfoAll/getBatchExecuteJobList?diJobId=<jobId>` returns a non-empty `data` array for the target job; or
     - the schedule center list shows a target row whose scheduling fields are no longer shell placeholders.
     - If the dispatch-center verification endpoint returns a gateway or service error such as HTTP 502, do not convert that error into success or failure by itself. Report the dispatch-center check as unavailable and use DataIntegration readback evidence only if it confirms parent and child schedule records.
   - Negative verification signals:
     - `getBatchExecuteJobList` returns `[]`;
     - the schedule list only shows a same-name shell row;
     - fields such as topic category, schedule cycle, or parent schedule are still `-` or other empty placeholders.
   - Additional verified success signal on the new data integration page:
     - `/dataintegration/api/v1/job/pageEtlJob` returns the target job with `scheduleState = 1` and a non-empty `scheduleJobs` array.
     - A generated `scheduleJobs[0]` commonly contains fields such as `executionMode = BATCH`, `scheduleType = NORMAL`, `useCron = 1`, `workerGroup = default`, `tenantCode = default`, `workCluster = 1`, and `releaseState = OFFLINE`.
   - Do not stop at `scheduleJobs` existence alone when the job contains multiple extraction tasks.
     - Re-query the parent job through `/dataintegration/api/v1/job/pageEtlJob`.
     - Verify every expected target transform or task now has a non-empty `scheduleTasks` array.
     - If only the first transform is attached while later requested transforms are missing, treat scheduling as incomplete and continue with parent-job sync or repair instead of claiming success.
   - Observed repair pattern for multi-transform scheduling:
     - an early schedule-create pass can attach only the first transform;
     - a later parent-job save or sync pass can backfill the remaining transforms into the generated schedule task set;
     - therefore verify exact expected transform names, not merely "a schedule exists".
   - Prefer `/dataintegration/api/v1/job/pageEtlJob` over `/dataintegration/api/v1/job/getJobDetail` when validating new-page scheduling state.
     - Observed runs showed `getJobDetail` temporarily returning `scheduleJobs = []` and `scheduleState = 0` even after scheduling had already succeeded.
     - In the same period, `pageEtlJob` already showed the correct `scheduleJobs` and `scheduleState = 1`.
   - Treat `scheduleJobs[0].crontab = null` on the new page as a display-sync gap, not immediate proof that formal scheduling failed, when all of the following are true:
     - the schedule center already has a formal `transfer` schedule with the expected `scheduleConf`;
     - `/dataintegration/api/v1/job/pageEtlJob` already shows `scheduleState = 1` and non-empty `scheduleJobs`;
     - the new data integration page still leaves `scheduleJobs[0].crontab` empty.
   - In that state, report a sync gap between the schedule center and the new-page shell instead of claiming that schedule creation failed.

## New Page API Map

Use these endpoints only for the new page:

- `POST /dataintegration/api/v1/basic/getTopicTree`
- `POST /dataintegration/api/v1/basic/getEtlProducts`
- `POST /dataintegration/api/v1/basic/getTables`
- `POST /dataintegration/api/v1/basic/getColumns`
- `POST /dataintegration/api/v1/basic/getId`
- `POST /dataintegration/api/v1/job/getJobDetails`
- `POST /dataintegration/api/v1/job/getJobDetail`
- `POST /dataintegration/api/v1/job/saveJob`
- `POST /dataintegration/api/v1/task/getTaskDetails`
- `POST /dataintegration/api/v1/task/getTaskDetail`
- `POST /dataintegration/api/v1/task/createStepTemplate`
- `POST /dataintegration/api/v1/task/saveTaskDf`
- `POST /dataintegration/api/v1/task/generateMapping`

## Authentication Pattern

Use the existing login script to get headers when API work is needed:

```powershell
$skill = Get-ChildItem 'C:\Users\shiyi\.codex\skills' | Where-Object { $_.Name -like 'DF*Skill' } | Select-Object -First 1
$loginScript = Join-Path $skill.FullName 'scripts\df_job_client.py'
$envLines = python $loginScript login --org-id <org_id>
foreach ($line in $envLines) {
  if ($line -match '^export\s+([^=]+)=(.*)$') {
    Set-Item -Path Env:$($matches[1]) -Value $matches[2].Trim("'")
  }
}
$headers = @{
  'Content-Type'='application/json;charset=UTF-8'
  'X-LOCALE'=$env:DF_LOCALE
  'Authorization'=($env:DF_TOKEY + '@' + $env:DF_TOKEN)
  'Accept-system-org'='<org_id>'
}
```

Prefer Python `requests` for Chinese names because PowerShell console encoding can corrupt Chinese strings in inline scripts.

For the new helper runner:

- `scripts/new_page_job_runner.py` logs in through the same config file and
  updates `Accept-system-org` after resolving the requested org.
- It emits a single JSON summary that is safe to keep as the run result record.

## Browser Guidance

Use `browser:control-in-app-browser` when:

- the user asks to observe or operate the visible page.
- API state and visible page state disagree.
- a modal, dropdown, or tree choice must be confirmed visually.
- the workflow includes new-page `加入调度` and success must be verified by page navigation plus formal schedule-row presence rather than same-name shell presence.

Expect browser actions to be slow. The in-app browser may log external Statsig timeout errors; these are usually browser-plugin overhead, not DataFactory failures.

## Safety Rules

- Never apply old-page payloads to the new page.
- Never claim completion after only `saveJob` if task details have empty `stepList`.
- Never claim new-page completion from a secondary `/job/getJobDetails` path when the page-visible `pageEtlJob` path opens an empty task.
- Never ignore `success: false` from the new API just because HTTP status is 200.
- Preserve existing user or system-created records unless the user explicitly approves deletion.
- If an accidental record is created, identify exact job and task IDs before deleting.
- When repairing a job, report whether changes are on the requested exact job or on a similarly named copy.
- Never claim formal scheduling success when only a shell row is visible or when the editor save path was not actually verified in the current run.
- Never silently change schemas after a schema-related failure. Either use a known verified default or ask the user to confirm.

## Completion Criteria

For a new-page extraction package, consider the task complete only when all are true:

- Exact job name exists under the intended org and topic/group.
- Expected tasks exist and no unexpected target tasks were added unless requested.
- Each task has the expected input mode:
  - table-input mode: `TableInput`, `TableOutput`, and one connecting hop.
  - script-input mode: the observed script-input step, `TableOutput`, one connecting hop, and persisted SQL.
- Each output step has mappings or the user explicitly asked for an unmapped shell.
- For script-input jobs built from a multi-target SQL file, every requested target
  table block was parsed before the first write and every requested child task
  appears in the final summary.
- A final API re-query confirms the persisted state.
- The reported schemas match the requested or defaulted `sourceSchemaName` and `targetSchemaName`.
- If the request includes adding the job to scheduling, the browser has navigated to `/webui-datafactory/scheduleJob` and the schedule center list visibly contains a formal target row rather than a same-name empty shell row.
- If the user only requested `加入调度`, success still requires proof that the target job now has a generated schedule task after the popup `确定` step.
- If scheduling was requested, the target schedule object has been saved through its editor form or is otherwise proven to have non-shell scheduling fields after the final schedule-list recheck.
- If the browser observation is incomplete, the editor save cannot be confirmed, the row still looks like a shell, or task creation is blocked by unrelated backend duplicate-key state, report the incomplete step instead of complete.
