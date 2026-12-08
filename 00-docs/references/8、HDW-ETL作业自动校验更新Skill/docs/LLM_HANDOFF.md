# 给其他大模型的交接上下文

下面内容可以直接粘贴给其他大模型，用于接手这套 DataFactory 作业自动配置脚本。

```text
你正在协助维护一套 DataFactory 作业自动配置脚本。目标不是做独立产品，而是让开发人员通过脚本批量创建或更新 DataFactory `/webui-datafactory/processdesign` 作业，避免手工拖拽。

请优先阅读这些文件：
1. README.md
2. references/datafactory-api.md
3. references/ods-table-manifest/README.md
4. references/shouma-db-metadata/README.md
5. references/icu-db-metadata/README.md
6. references/clinical-lab-db-metadata/README.md
7. references/winex-pe-db-metadata/README.md
8. scripts/df_job_client.py
9. scripts/df_batch_transform.py
10. scripts/df_export_transform_sql.py
11. scripts/df_update_transform_sql.py
12. scripts/df_add_transform_sql.py
13. config/*.example.json
14. tests/

核心边界：
- 不读取 Chrome cookies、localStorage、浏览器 profile 或本机密码库。
- 登录只通过 `config/df_login_config.json` 或命令行参数完成。
- 真实密码、token、`DF_*` 环境变量不能写入文档、提交或输出给大模型。
- `/dataIntegration/api/v1/dfDiJob/save` 和 `/dispatchCenterService/api/v1/dfScWorkflow/save` 都是真实写接口。
- 必须先执行只读 `fetch`，再 `generate`，再 `dry-run`，人工核对后才能执行 `save-*`。
- 生成、校验或修复 SQL 时，必须先用 `references/ods-table-manifest/ods_table_manifest.table_to_schema_index.json` 确认 ODS 表归属 schema，不得默认写成 `ods_win60.<table>`。
- 生成、校验或修复麻醉、手术、手麻相关 SQL 时，必须参考 `references/shouma-db-metadata/` 查证手麻源系统表、字段、类型、主键和中文说明；如果只在手麻源系统存在、ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
- 生成、校验或修复重症、ICU、危重症相关 SQL 时，必须参考 `references/icu-db-metadata/` 查证 ICU 源系统表、字段、类型、主键和中文说明；如果只在 ICU 源系统存在、ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
- 生成、校验或修复临床检验、LIS、检验报告、标本、危急值、TAT、质控相关 SQL 时，必须参考 `references/clinical-lab-db-metadata/` 查证检验源系统表、字段、类型、主键和中文说明；如果只在检验源系统存在、ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
- 生成、校验或修复体检、健康体检、体检报告、导检、体检危急值、体检检验/检查相关 SQL 时，必须参考 `references/winex-pe-db-metadata/` 查证 WiNEX 体检中心源系统表、字段、类型、主键和中文说明；如果只在体检源系统存在、ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
- 校验修复后生成的 SQL，交付或覆盖 DF 前必须先跑静态校验和回滚执行校验；回滚执行校验使用 `scripts/check_sql_runtime_rollback.py`，用于发现语法、表/字段、逻辑表达式和类型转换运行时报错，不得在未运行时声称脚本确保不报错。

主要脚本：
- `scripts/df_job_client.py`
  - `login`：登录并输出 `DF_TOKEN`、`DF_TOKEY`、`DF_TICKET`、`DF_ACCEPT_SYSTEM_ORG`。
  - `hospitals`：查询登录机构。
  - `list-jobs`：只读搜索作业。
  - `get-job`：只读获取作业详情。
  - `save`：通用保存 payload，默认 dry-run。

- `scripts/df_batch_transform.py`
  - 批量创建 `TableInput -> TableOutput` 子流程。
  - 可新建主流程骨架。
  - 可把子流程挂到主流程。
  - 可批量更新既有子流程的 `TableInput.whereString` 增量条件。

- `scripts/df_export_transform_sql.py`
  - 只读导出父流程下每个 `SubTransform` 的 `ExecuteScript.script`。
  - 每个转换导出为一个 `<转换名称>.sql` 文件。
  - 输出 `manifest.json`，记录转换 ID、实际作业名、脚本路径、文件大小和空脚本。
  - 不调用任何 DataFactory 保存接口。

- `scripts/df_update_transform_sql.py`
  - 把本地 `<转换名称>.sql` 覆盖回对应 DataFactory 子转换。
  - 必须从导出目录 `manifest.json` 读取 `transformName` 和 `transformId`。
  - 每次都会先导出 `runs/<父流程名称>_sql_backup_<YYYYMMDD_HHMMSS>/` 备份。
  - 默认只生成备份、`update_plan.json` 和 payload；只有加 `--execute` 才调用保存接口。
  - 保存后会回读验证 DF 里的 `ExecuteScript.script` 是否与本地 SQL 完全一致。

- `scripts/df_add_transform_sql.py`
  - 把一个本地 `.sql` 新增为 DataFactory `ExecuteScript` 子转换。
  - 使用已有 `ExecuteScript` 转换作为模板，复用数据库、schema 和节点配置。
  - 先导出 `runs/<父流程名称>_sql_add_backup_<YYYYMMDD_HHMMSS>/` 备份。
  - 默认只生成 `add_plan.json` 和子转换 payload；只有加 `--execute` 才保存新子转换并更新父流程画布。
  - 保存后会回读验证新子转换脚本，以及父流程中是否有唯一 `SubTransform` 引用。

常见任务 1：批量新增子流程
1. 复制 `config/df_batch_transform.example.json` 为 `config/df_batch_transform.json`。
2. 人工确认并填写：
   - `parent_id` / `parent_name`
   - `job_group_id`
   - `sample_child_id`
   - `sample_parent_id`，仅新建主流程时需要
   - `source_db`
   - `target_db`
   - `tables`
3. 执行顺序：
   - `fetch`
   - 新建主流程时先 `generate-parent-skeleton` 和 `save-parent-skeleton`
   - `generate`
   - `dry-run`
   - `save-children`
   - `generate-parent`
   - `dry-run`
   - `save-parent`
   - `verify`

常见任务 2：批量更新既有子流程增量条件
1. 复制 `config/df_existing_incremental.example.json` 为 `config/df_existing_incremental.json`。
2. 填写 `parent_id` 或 `parent_name`。
3. 用 `incremental_time_field_candidates` 配置真实字段优先级，例如：
   `db_last_update_date`, `update_date`, `last_update_date`, `modified_at`, `modified_time`, `update_time`
4. 如果真实字段都没有，但现场确认后未来会补字段，才允许设置：
   - `force_incremental_time_field`: 例如 `timetemp`
   - `force_incremental_time_field_confirmed`: `true`
5. 执行顺序：
   - `fetch-existing-children`
   - `generate-existing-incremental`
   - `dry-run-existing-incremental`
   - `save-existing-incremental`
   - `verify-existing-incremental`

增量条件格式：
`binary_time(TABLE.field) BETWEEN ${lowerbound} \nAND ${upperbound}`

字段选择规则：
1. 先从子流程 `TableInput.columns` 中按 `incremental_time_field_candidates` 找真实存在字段。
2. 找不到真实字段时，如果配置了 `force_incremental_time_field` 且 `force_incremental_time_field_confirmed=true`，才硬加该字段。
3. 否则进入 `missing`，不保存。

常见任务 3：导出父流程下所有转换 SQL
1. 确认目标是 `jobType=job` 的父流程。
2. 优先按主流程名称导出：
   `python3 -B scripts/df_export_transform_sql.py --job-name 麻醉专业质控_副本`
3. 如果终端中文编码导致名称参数异常，改用主流程 ID：
   `python3 -B scripts/df_export_transform_sql.py --job-id 504552230138460160`
4. 默认输出目录是 `runs/<父流程名称>_sql_export/`。
5. 导出规则：
   - 父流程 `jsonDetail.steps` 里的 `SubTransform.data.jobId` 是子转换 ID。
   - 子转换详情里的 `ExecuteScript` 节点保存 SQL，字段路径是 `jsonDetail.steps[*].data.script`。
   - 每个转换输出一个 `<转换名称>.sql`。
   - 空脚本也输出空文件，并在 `manifest.json` 里标记 `empty=true`。

常见任务 4：把本地 SQL 覆盖回 DataFactory 子转换
1. 源目录必须是导出目录，包含 `manifest.json` 和 `<转换名称>.sql`。
2. 先生成备份和计划，不保存：
   `python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export`
3. 核对输出中的：
   - `backupDir`
   - `updateDir`
   - `planned`
   - `changed`
   - `emptyScripts`
   - `skipped`
4. 确认后再真实覆盖：
   `python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --execute`
5. 只覆盖某个转换时追加 `--transform-name`，例如：
   `python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --transform-name DICT_SURG_OPERATION_MAHP_副本 --execute`
6. 如果中文路径或名称参数不稳定，使用 ASCII 目录或 `--job-id`：
   `python3 -B scripts/df_update_transform_sql.py --source-dir runs/anesthesia_sql --job-id 504552230138460160 --execute`
7. 覆盖规则：
   - 按 `transformName + ".sql"` 精确匹配本地脚本。
   - 子转换必须只有一个 `ExecuteScript` 节点。
   - 只改 `jsonDetail.steps[*].data.script`。
   - 空 SQL 文件会覆盖为空脚本，必须在计划里显式确认。
   - 每次真实写入前必须已有带时间戳备份目录。

常见任务 5：把本地 SQL 新增到 DataFactory 父作业下
1. 源目录必须是导出目录，包含 `manifest.json`；SQL 文件可以不在原 manifest 中。
2. 先生成备份和计划，不保存：
   `python3 -B scripts/df_add_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --sql-file dws_aers_main_d.sql --job-id 504552230138460160 --template-transform-name DICT_SURG_OPERATION_MAHP_副本`
3. 核对输出中的：
   - `backupDir`
   - `addDir`
   - `transformName`
   - `sqlChars`
   - `planFile`
4. 确认后再真实新增：
   `python3 -B scripts/df_add_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --sql-file dws_aers_main_d.sql --job-id 504552230138460160 --template-transform-name DICT_SURG_OPERATION_MAHP_副本 --execute`
5. 新增成功后，用导出工具刷新原导出目录：
   `python3 -B scripts/df_export_transform_sql.py --job-id 504552230138460160 --out-dir runs/麻醉专业质控_副本_sql_export`
6. 新增规则：
   - 新转换名默认取 SQL 文件名去掉 `.sql`。
   - 模板转换必须只有一个 `ExecuteScript` 节点。
   - 先保存新子转换，再保存父流程引用。
   - 回读验证必须同时确认脚本一致和父流程引用唯一。

修改代码后必须跑：
`python3 -B -m unittest discover -s tests`

不要建议直接手改 DataFactory 数据库。优先通过 API dry-run 和 save 流程，保留回读校验结果。
```
