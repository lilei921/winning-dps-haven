# New Data Integration Observations

Use this reference for `/webui-datafactory/dataIntegrationJob` and the `webui-integration` micro-app.

## Page And App

- Browser URL: `/webui-datafactory/dataIntegrationJob`.
- Actual new frontend assets: `/webui-integration/js/...`.
- New service config: `window.appService.dataintegration = "/dataintegration"`.
- Scheduling service config: `window.appService.dispatchCenterService = "/dispatchCenterService"`.
- Do not use old `/dataIntegration/api/v1/dfDiJob/save` for this page.

## Visible Structure

- The left panel contains topic categories.
- The main list contains jobs and expandable task rows.
- Top actions include `新增作业`, `导入`, `导出`, `归类`, `加入调度`, and `刷新`.
- Job setup modal title: `设置作业`.
- The modal has metadata table search and task table sections.
- A simple extraction task is represented by `库表输入 -> 库表输出`.
- After clicking `加入调度`, the page can navigate away from data integration and land in the schedule center page `/webui-datafactory/scheduleJob`.
- The schedule center landing page shows a left theme tree, a right schedule list, and top actions such as `新增编排`, `归类`, `备注上线`, `批量上线`, `批量下线`, and `刷新`.
- Opening a target schedule row can lead into a dedicated schedule editor page rather than completing everything on the list page.
- The observed schedule editor contains fields such as `调度编排名称`, `主题分类`, `调度优先级`, `集群管理`, `工作节点`, `租户`, `备注`, `执行策略`, and advanced options including `通知策略` and `失败策略`.

## Observed New API Endpoints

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

## Important Behavior

- The current environment is multi-org. The target org must be identified before creating, repairing, or scheduling a job.
- Topic names and job names alone are not enough to disambiguate records across orgs.
- `saveJob` can create the job and task rows but may leave task `stepList` and `hopList` empty.
- Empty `stepList` means the extraction package is only a shell.
- Use `getTaskDetail` to verify the persisted graph for every task.
- `getTaskDetails` is safer when called with the full job object returned by `getJobDetails`. Sending only `jobId` or `{jobId, orgId}` can still fail with `jobId and orgId is null!`.
- `saveTaskDf` returns HTTP 200 even when `success` is false. Always inspect the JSON body.
- `saveTaskDf` updates existing tasks and may fail if the task payload omits `createTime`.
- `saveJob` can create rows whose `type` looks like `EnteringLake` even though the real `taskType` is `DF`. Use `taskType`, `stepList`, `hopList`, and mappings as the true completion signal.
- Chinese job names are easy to corrupt if injected from an inline PowerShell console string. Prefer Python `requests` with UTF-8 JSON or Python unicode escape literals for exact job names.
- Chinese `tableComment` text can also be corrupted when sent from an inline console path. Preserve exact job and task names first; comments can be omitted or repaired later.
- For new-page payloads, the schema fields should be `sourceSchemaName` and `targetSchemaName`.
- If the user does not provide `targetSchemaName` and the target datasource is `HDW_greenplum`, the current preferred default is `public`.
- `getJobDetail` is not a reliable primary lookup for reconstructing a saved new-page job from only `id`; in observed calls it can return an almost empty shell object.
- `getTaskDetail` is more reliable when called with the exact task object returned by `getTaskDetails`.
- `getTables` can return broad fuzzy-match results even when a specific `tableNameLike` is provided. Exact table selection should be done client-side by exact normalized table name.
- In the current environment, `/dataintegration/api/v1/job/pageEtlJob` is a more useful primary job-list API than `/dataintegration/api/v1/job/getJobDetails` for checking whether a target job already exists in the current org.
- Browser refresh button may leave stale expanded rows. Reload the page if the API and visible list disagree.
- For scheduling, visible same-name presence is not enough. A row can be only a shell if columns such as `主题分类`, `调度周期`, and `父级调度` are still `-`.
- A stronger observed pattern is: trigger `加入调度`, land on `scheduleJob`, open the target schedule object, complete the schedule editor form, save, then re-check the list row.
- A more trustworthy formal schedule row should resemble known-good rows in the same org, for example having a real `所属机构`, a non-empty `主题分类`, and a non-empty `调度周期`.
- For the observed `WN_DataUpLoad-药品管理` case, a row with `所属机构 = 三方中间库` but `主题分类 = -` and `调度周期 = -` was not considered a successful formal schedule entry.
- Treat `加入调度` as incomplete when the browser lands on `scheduleJob` but the target row still looks like a shell.
- Treat the schedule step as incomplete when the editor form has not been saved yet or when the list row still falls back to shell placeholders after returning from the editor.

## Backend Dirty-State Signals

- A job shell can be created successfully while task creation fails later because of backend dirty state or stale cache.
- A representative failure was `Duplicate key CheckTableVo{tableName='cli_diag_system_mapping', schemaName='ods'}` during creation of an unrelated package.
- Another representative failure pattern is an unrelated-table duplicate-key error involving tables such as `chart_item_value`.
- If the conflicting table in the error is unrelated to the current requested target tables, do not treat it as a user-input or mapping mistake.
- In that case, keep the created job shell, report the exact job ID, and stop retrying blind task creation.
- On the next attempt, first re-query the exact job in the intended org and topic. If the shell already exists, prefer repairing that shell instead of creating a second copy.
- Suggested next actions are: backend cleanup or restart by an administrator, waiting for the service state to clear, or user-side UI completion if the page can still proceed manually.

## Scheduling Backend Status

- The scheduling-related frontend service boundary appears to be `dispatchCenterService`, not `dataintegration`.
- Frontend helper names such as `singleCreateSchedule`, `batchCreateSchedule`, `getDfClusterManagers`, `getWorkerGroupList`, `getTenantList`, and `testExecuteJob` were observed in built assets.
- Those helper names are useful clues but do not by themselves prove the final callable API mapping in this environment.
- Direct probing of guessed routes under `/dispatchCenterService/api/v1/...` returned unresolved-mapping or 404-style responses, so the exact formal-schedule save controller path is still unconfirmed.
- Repeated live browser observations confirmed the conceptual formal-schedule flow, but did not yet produce a stable continuous evidence trail for exact editor-submit automation in this environment.
- Therefore, formal scheduling should remain observation-driven unless the current run visibly confirms the editor save and the final non-shell row.
- For new-page attach via `/dataintegration/api/v1/job/batchCreateSchedule`, the successful API response can be followed by a reliable DataIntegration readback: `pageEtlJob.scheduleState = 1`, non-empty `scheduleJobs`, and every expected child task has a non-empty `scheduleTasks` array.
- `GET /dispatchCenterService/api/v1/jobInfoAll/getBatchExecuteJobList?diJobId=<jobId>` is a useful independent check when available, but gateway failures such as HTTP 502 should be reported as an unavailable dispatch-center check rather than overriding a positive DataIntegration readback.

## Reusable Graph Clone Pattern

When a proven same-shape task exists:

1. Read source task detail and target task detail.
2. Copy the source `stepList` and `hopList`.
3. Replace `orgId`, `jobId`, and `taskId`.
4. Generate new IDs for copied steps, source table, columns, mappings, and hops using `getId`.
5. Reuse the target task's existing target `tableId` for the output step/table.
6. Rewrite mapping references:
   - `sourceStepId` with the new input step ID.
   - `sourceTableId` with the new source table ID.
   - `targetTableId` with the target task table ID.
7. Preserve the target task's `createTime`.
8. Save with `saveTaskDf`.
9. Re-query `getTaskDetail` and verify graph and mapping counts.

## Generic Extraction Defaults

- Task type: `DF`.
- Job `etlType`: `0`.
- Default task graph: `TableInput -> TableOutput`.
- Input-mode default: single-table extraction uses table-input mode by default. All other extraction cases use script-input mode by default unless the user explicitly overrides the mode.
- In table-input clone flows, rewrite the cloned input step and source table metadata to the current source table. This includes `tableName`, `logicTableName`, `tableAlias`, datasource, schema, table object, source columns, and output mappings.
- Observed script-input graph pattern: palette item `脚本输入`, saved canvas node label `SQL转换`, output node `库表输出`.
- Observed script-input backend shape: `SqlInput -> TableOutput`, SQL stored as `SqlInput.sqlScript`, source table named `sqlTable`, and `TableOutput.operateType` accepts `merge` rather than `ADD`.
- In script-input mode, `库表输出` mappings expose SQL output columns as `sqlTable.<column_name>`, for example `sqlTable.hospital_soid`.
- In script-input mode, target rows that still show source as `点击输入` are unmapped and should fail validation until refreshed or manually mapped.
- The mapping tab offers `刷新`, `智能填充`, `刷新并智能填充`, and `输入列统一`; prefer the equivalent of `刷新并智能填充` after SQL output columns are available.
- For SQL alias extraction, parse the top-level `SELECT ... FROM` only; subqueries can contain their own `FROM` and must not truncate the outer select list.
- Chinese SQL text should be sent through UTF-8 Python files or Unicode literals, not inline PowerShell text, to avoid persisted `????` in `sqlScript` or step names.
- Common source table naming rule: uppercase target table prefixed with `WN_`.
- Common incremental condition on input: `MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}` when the template uses it.
- When cloning table-input tasks, rewrite `TableInput.whereString` to use the current source table alias, for example `WN_OUTP_TRIAGE.MODIFIED_AT BETWEEN ${lowerbound} AND ${upperbound}`. A leftover template source such as `WN_OUTP_DX_PRINCIPAL.MODIFIED_AT ...` is a failed repair.
- A robust generic build path is:
  1. create the job shell with target tasks,
  2. fetch source and target metadata with `getTables` and `getColumns`,
  3. clone a proven two-step DF graph shape,
  4. rebuild source and target step, table, and column IDs,
  5. call `generateMapping`,
  6. save with `saveTaskDf`,
  7. re-query every task.
- For verification, do not rely on the order of `stepList`. The backend can return `TableOutput, TableInput` for a valid graph. Validate by finding one `TableInput`, one `TableOutput`, and a hop from input step ID to output step ID, then check mapping count and incremental `whereString`.

Do not assume the `WN_` rule or incremental condition if the existing template or user request says otherwise.

## Script Input Lessons From `surg_anes_post_visit`

- Existing job shell was reused instead of duplicated: `5x-麻醉执行记录（测试）`, job ID `475462023397376`.
- Target task shell `surg_anes_post_visit` was added with `saveJob`; after that, graph repair used `saveTaskDf`.
- Step `operateType` is strict: `ADD` is valid for a new task row in `saveJob`, but invalid for `stepList[*].operateType`; backend accepts `TableOutput.operateType = "merge"` and `SqlInput.operateType = null`.
- Script SQL belongs in `SqlInput.sqlScript`; the script source table is `sqlTable`.
- SQL alias parsing must find the outer top-level `FROM`, because scalar subqueries and `OUTER APPLY` can contain nested `FROM` tokens.
- Manual SQL output columns must set `autoIncrement1: 0`; missing it causes `etl_task_column.auto_increment_1` not-null failure.
- Exact mapping is safer than fuzzy mapping. If SQL aliases do not exactly match target columns, report the unmapped target fields instead of guessing.
- Always verify Chinese SQL text after save. If it appears as `????`, repair by sending the SQL through a UTF-8 Python file or Unicode literals.
