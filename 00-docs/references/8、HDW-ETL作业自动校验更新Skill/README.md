# DataFactory 作业自动配置脚本

这套脚本用于通过 DataFactory 后台 API 只读导出、批量创建或更新 `/webui-datafactory/processdesign` 下的作业流程，避免在页面上手工拖拽配置。

它不是独立产品，也不包含 UI。给其他开发人员拷贝时，重点是把脚本、配置模板、API 说明和交接上下文一起给过去。

## 建议拷贝的文件

- `scripts/df_job_client.py`：登录、认证头、通用 DataFactory 作业读写 API 客户端。
- `scripts/df_batch_transform.py`：批量创建子流程、挂载主流程、更新既有子流程增量条件。
- `scripts/df_export_transform_sql.py`：只读导出主流程下每个 `SubTransform` 的 `ExecuteScript.script`，每个转换一个 `.sql` 文件。
- `scripts/df_etl_v2_client.py`：新版 DataFactory（`/dataintegration`，job/task 模型）客户端：登录、作业/任务查询、SQL 提取、保存。
- `scripts/df_export_etl_v2_sql.py`：新版环境只读导出 job 下每个 task 的 `ExecuteScript` SQL，产物与 v1 导出目录同构。
- `scripts/df_update_etl_v2_sql.py`：新版环境把本地 `.sql` 回写到 task（默认 dry-run，`--execute` 才保存）。
- `scripts/df_update_transform_sql.py`：把本地 `<转换名称>.sql` 覆盖回对应 DataFactory 转换；执行前强制导出带时间戳备份。
- `scripts/df_add_transform_sql.py`：把一个本地 `.sql` 新增为 DataFactory `ExecuteScript` 子转换，并挂到父流程画布。
- `scripts/build_odr_dws_ads_catalog_kb.py`：把桌面 `ODR_DWS_ADS表清单.xlsx` 转成本地 ODR DWS/ADS 任务清单知识库。
- `scripts/dolphinscheduler_odr_runner.py`：按专业清单和 ADS->DWS 依赖重跑海豚调度 DWS/ADS 任务。
- `scripts/build_hdw_target_table_kb.py`：把桌面 `HDW目标表结构.xlsx` 转成本地 JSONL/JSON 知识库。
- `scripts/build_ods_source_table_kb.py`：把桌面 `ODS数据源表结构说明.csv` 转成本地 JSONL/JSON 知识库。
- `scripts/build_shouma_db_metadata_kb.py`：把桌面 `手麻数据库元数据字典.sql` 转成本地 JSONL/JSON 知识库。
- `scripts/build_icu_db_metadata_kb.py`：把桌面 `重症表结构说明.csv` 转成本地 JSONL/JSON 知识库。
- `scripts/build_clinical_lab_db_metadata_kb.py`：把桌面 `临床检验元数据字典.sql` 转成本地 JSONL/JSON 知识库。
- `scripts/build_winex_pe_db_metadata_kb.py`：把桌面 `WiNEX-WiNEX体检中心-数据字典.docx` 转成本地 JSONL/JSON 知识库。
- `scripts/check_sql_runtime_rollback.py`：校验修复后在数据库事务中回滚执行生成 SQL，检查语法、表字段、类型转换和运行时报错，验证不落库。
- `scripts/build_hospital_review_2025_quality_indicator_kb.py`：把桌面 `三级医院评审（2025年版）质量指标清单.csv` 转成本地 JSONL/JSON 知识库。
- `config/*.example.json`：登录、批量建作业、既有子流程增量条件的配置模板。
- `config/dolphinscheduler_config.example.json`：ODR 海豚调度连接与接口配置模板。
- `references/datafactory-api.md`：已确认的 DataFactory API 契约和 payload 结构。
- `references/hdw-target-table-structure/`：HDW 目标表结构知识库，包含逐字段 JSONL、表级索引和元数据。
- `references/ods-source-table-structure/`：ODS 数据源表结构知识库，包含逐字段 JSONL、表级索引、直接关联索引和元数据。
- `references/ods-table-manifest/`：ODS 表归属 schema 知识库；生成、校验、修复 SQL 时必须先按表名解析归属 schema，再写 `<schema>.<table>`。
- `references/shouma-db-metadata/`：手麻业务系统数据库元数据知识库；生成或修复麻醉、手术、手麻相关标签逻辑时，用于查证源系统表、字段、类型、主键和中文说明。
- `references/icu-db-metadata/`：重症 ICU 业务系统元数据知识库；生成或修复重症、ICU、危重症相关标签逻辑时，用于查证源系统表、字段、类型、主键和中文说明。
- `references/clinical-lab-db-metadata/`：临床检验业务系统元数据知识库；生成或修复 LIS、检验报告、标本、危急值、TAT、质控相关标签逻辑时，用于查证源系统表、字段、类型、主键和中文说明。
- `references/winex-pe-db-metadata/`：WiNEX 体检中心元数据知识库；生成或修复体检、健康体检、体检报告、导检、体检危急值、体检检验/检查相关标签逻辑时，用于查证源系统表、字段、类型、主键和中文说明。
- `references/hdw-sql-validation/post-repair-runtime-check-standard.md`：SQL 修复后强制回滚执行校验标准；交付或覆盖 DF 前必须确认语法、逻辑、类型转换不报错。
- `references/hospital-review-2025-quality-indicators/`：三级医院评审（2025年版）质量指标知识库，包含逐指标 JSONL、指标编码索引、依赖索引和元数据。
- `references/odr-dws-ads-catalog/`：ODR DWS/ADS 任务清单知识库，内置 `ODR_DWS_ADS表清单.xlsx` 的专业、ADS、DWS 和 ADS->DWS 依赖关系。
- `docs/LLM_HANDOFF.md`：给其他大模型接手时可直接粘贴的上下文。
- `tests/`：回归测试，便于修改后确认核心逻辑没有坏。

不要拷贝真实配置和本机产物：

- `config/df_login_config.json`
- `config/df_batch_transform.json`
- `config/df_existing_incremental.json`
- `config/dolphinscheduler_config.json`
- `fetched/`
- `__pycache__/`
- `.DS_Store`

## 运行前提

- Python 3.10+。
- Node.js 可用。登录时脚本会用 Node.js 的 `crypto` 模块复刻前端 AES-CBC 密码加密逻辑。
- 能访问目标 DataFactory 地址。
- 已确认目标机构、主题分类/主题分组、源数据源、目标数据源。

## ODR DWS/ADS 海豚调度重跑

适用场景：用户要求重跑某个专业的 DWS 和 ADS 作业。任务清单来自 `references/odr-dws-ads-catalog/`，执行时固定先 DWS、后 ADS，并按清单去重。

配置文件：
```bash
cp config/dolphinscheduler_config.example.json config/dolphinscheduler_config.json
```

只生成执行计划，不触发海豚调度：
```bash
python3 -B scripts/dolphinscheduler_odr_runner.py 疼痛专业
```

指定日期和 flag：
```bash
python3 -B scripts/dolphinscheduler_odr_runner.py 疼痛专业 --dt 20260614 --flag 0
```

确认计划后真实执行：
```bash
python3 -B scripts/dolphinscheduler_odr_runner.py 疼痛专业 --dt 20260614 --flag 0 --execute
```

执行规则：
- `dt` 不指定时默认为昨天，格式为 `yyyyMMdd`。
- `flag` 不指定时默认为 `0`。
- ADS 的依赖 DWS 以 `odr_dws_ads_catalog.ads_dependency_index.json` 为准，并合并专业映射中的 DWS。
- 同名 DWS 或 ADS 任务只执行一次。
- 找不到专业、任务或依赖时，不猜测任务名，输出缺口。
- 真实执行完成后输出成功任务清单和失败任务清单。

## 登录

复制模板：

```bash
cp config/df_login_config.example.json config/df_login_config.json
```

填写：

```json
{
  "base_url": "http://DataFactory地址:端口",
  "user_id": "用户名",
  "password": "密码",
  "org_id": "登录机构ID",
  "locale": "zh_CN",
  "tokey": "datafactory"
}
```

登录并导出认证变量：

```bash
eval "$(python3 -B scripts/df_job_client.py login)"
```

如果不确定机构 ID：

```bash
python3 -B scripts/df_job_client.py hospitals
```

## 新版环境（/dataintegration，job/task 模型）

2026 之后的 DataFactory 前端是 `/webui-integration/`，API 前缀是 `/dataintegration`，
模型为 `job -> tasks[] -> stepList[]`，SQL 在 `stepList[i].sqlScript`。这类环境上
`/dataIntegration/api/v1/dfDiJob/*` 不存在（nginx 404），必须改用本节的脚本。
完整契约见 `references/datafactory-etl-v2-api.md`。

导出（只读）：

```bash
python -B scripts/df_export_etl_v2_sql.py \
  --base-url http://192.1.53.31 --org-id 1 --job-name 肿瘤专业_60
```

`config/df_login_config.json` 里的账号密码可直接复用，不同环境只需覆盖
`--base-url` 与 `--org-id`（机构 ID 用 `scripts/df_job_client.py hospitals` 查）。

回写（先 dry-run，确认后再 `--execute`）：

```bash
python -B scripts/df_update_etl_v2_sql.py \
  --base-url http://192.1.53.31 --org-id 1 \
  --source-dir runs/肿瘤专业_60_sql_export

python -B scripts/df_update_etl_v2_sql.py \
  --base-url http://192.1.53.31 --org-id 1 \
  --source-dir runs/肿瘤专业_60_sql_export --execute
```

规则与 v1 一致：先导出带时间戳备份、只改 `sqlScript`、空脚本需显式 `--allow-empty`、
保存后回读逐字比对。导出目录仍是 `runs/<jobName>_sql_export/`（`<taskName>.sql` +
`manifest.json`，`apiStyle=etl-v2`），因此静态校验、回滚校验脚本可直接复用。

## 导出流程下转换 SQL

适用场景：父流程已经存在，需要把它下面引用的每个转换脚本导出成本地 SQL 文件。脚本只读 DataFactory，不会保存或修改作业。

按作业名导出：

```bash
python3 -B scripts/df_export_transform_sql.py --job-name 麻醉专业质控_副本
```

如果当前终端传中文参数不稳定，改用主流程 ID：

```bash
python3 -B scripts/df_export_transform_sql.py --job-id 504552230138460160
```

也可以指定输出目录：

```bash
python3 -B scripts/df_export_transform_sql.py --job-id 504552230138460160 --out-dir runs/anesthesia_sql
```

导出规则：

- 先定位 `jobType=job` 的父流程。
- 从父流程 `jsonDetail.steps` 读取所有 `SubTransform.data.jobId`。
- 逐个读取子转换详情，提取 `ExecuteScript` 节点的 `data.script`。
- 每个转换写一个 `<转换名称>.sql` 文件；如果同名会自动加序号。
- 输出目录里会生成 `manifest.json`，记录父流程、转换 ID、实际作业名、脚本来源路径、文件大小和空脚本。

## HDW-ETL 调试修复流水线

适用场景：连接 DataFactory 和现场 HDW/PostgreSQL 数据库，基于指标知识库、ODS/HDW 知识库和现场数据，对 HDW-ETL ExecuteScript 脚本做调试、修复和回写前校验。

也可以直接双击启动本地 Web 页面：

```text
start_hdw_etl_web.bat
```

默认监听：

```text
http://127.0.0.1:8765
```

Web 页面只是本地控制台，后端调用同一个 `scripts/hdw_etl_debug_repair.py`。页面默认不保存 DF，也不触发 DF 设计器调试；只有勾选“执行 DF 回写”或“触发 DF 设计器调试”后，才会追加对应危险参数。

第一次运行建议只导出和校验，生成修复工作区，不保存 DF：

```bash
python3 -B scripts/hdw_etl_debug_repair.py --job-id 504552230138460160 --transform-name ANES_EXEC_QCTAG_RPT_副本 --profession 麻醉专业
```

如果已有导出目录，也可以跳过 DF 导出，只校验本地脚本：

```bash
python3 -B scripts/hdw_etl_debug_repair.py --sql-dir runs/麻醉专业质控_副本_sql_export --transform-name ANES_EXEC_QCTAG_RPT_副本 --profession 麻醉专业
```

工具会在 `runs/hdw_etl_debug_repair_<YYYYMMDD_HHMMSS>/` 下生成：

- `current_sql/`：本次调试的线上 SQL 副本和 `manifest.json`。
- `current_validation/`：乱码校验、知识库静态校验、数据库事务回滚校验结果。
- `repair_sql/`：可直接编辑的修复 SQL 工作区。
- `pipeline_report.json` 和 `pipeline_report.md`：本次流水线报告。

修复 `repair_sql/` 中的脚本后，复跑同一工具并传入 `--repair-dir`，工具会再次执行门禁校验，并默认只生成 DF dry-run 回写计划：

```bash
python3 -B scripts/hdw_etl_debug_repair.py --job-id 504552230138460160 --transform-name ANES_EXEC_QCTAG_RPT_副本 --profession 麻醉专业 --repair-dir runs/hdw_etl_debug_repair_20260806_101500/repair_sql
```

确认 `update_plan.json` 后，才允许显式保存到 DF：

```bash
python3 -B scripts/hdw_etl_debug_repair.py --job-id 504552230138460160 --transform-name ANES_EXEC_QCTAG_RPT_副本 --profession 麻醉专业 --repair-dir runs/hdw_etl_debug_repair_20260806_101500/repair_sql --execute-update
```

安全规则：

- 不传 `--execute-update` 时不会调用 DF 保存接口。
- 不传 `--execute-df-debug` 时不会调用 DF 设计器 `testJob` 调试执行接口。
- `--execute-df-debug` 会实际触发设计器调试执行，可能执行 SQL，应只在确认目标环境后使用。
- 修复 SQL 未通过乱码校验或数据库回滚校验时，不生成 DF 回写计划。
- 数据库不可用时会在报告中写明“运行校验未完成”；如需强制失败，追加 `--require-runtime-check`。

## 本地 SQL 覆盖回 DataFactory 转换

适用场景：已经有一个导出目录，里面包含 `manifest.json` 和一组 `<转换名称>.sql`，需要把这些本地脚本按文件名覆盖回对应的 DataFactory 转换。

先做计划和备份，不保存：

```bash
python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export
```

确认 `update_plan.json` 后再真实覆盖：

```bash
python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --execute
```

只覆盖指定转换时，追加 `--transform-name`；该参数可重复传多个转换名称：

```bash
python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --transform-name DICT_SURG_OPERATION_MAHP_副本 --execute
```

如果中文路径或作业名在终端里不稳定，可继续使用 ASCII 输出目录，或者显式传主流程 ID：

```bash
python3 -B scripts/df_update_transform_sql.py --source-dir runs/anesthesia_sql --job-id 504552230138460160 --execute
```

覆盖规则：

- 必须从 `source-dir/manifest.json` 读取父流程和子转换 ID。
- 本地 SQL 文件按 `transformName + ".sql"` 精确匹配。
- 本地 SQL 文件优先按 UTF-8/UTF-8 BOM 读取；如果是 Windows ANSI/GBK 编辑保存，会按 GB18030 兼容读取。
- 每个子转换必须只有一个 `ExecuteScript` 节点；否则跳过并写入计划里的 `skipped`。
- 只更新 `jsonDetail.steps[*].data.script`，保留原作业其他字段。
- 每次运行都会先在 `runs/<父流程名称>_sql_backup_<YYYYMMDD_HHMMSS>/` 导出当前 DF 脚本和 `manifest.json`。
- 同时在 `runs/<父流程名称>_sql_update_<YYYYMMDD_HHMMSS>/` 写入 `update_plan.json`、待保存 payload、保存响应和回读验证结果。
- 不带 `--execute` 时不会保存；带 `--execute` 后会调用 `/dataIntegration/api/v1/dfDiJob/save`，然后回读校验脚本内容是否与本地文件一致。

## 本地 SQL 新增为 DataFactory 转换

适用场景：导出目录里有一个新的 `.sql` 文件，它还不在 `manifest.json` 的转换列表里，需要新建一个 `ExecuteScript` 子转换，并挂到既有父流程下面。

先做计划和备份，不保存：

```bash
python3 -B scripts/df_add_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --sql-file dws_aers_main_d.sql --job-id 504552230138460160 --template-transform-name DICT_SURG_OPERATION_MAHP_副本
```

确认 `add_plan.json` 后再真实新增：

```bash
python3 -B scripts/df_add_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --sql-file dws_aers_main_d.sql --job-id 504552230138460160 --template-transform-name DICT_SURG_OPERATION_MAHP_副本 --execute
```

新增规则：

- 新转换名称默认使用 SQL 文件名去掉 `.sql` 后的名称，也可传 `--transform-name` 指定。
- `--template-transform-name` 或 `--template-transform-id` 指向一个已有 `ExecuteScript` 转换，用来复用数据库、schema 和节点配置。
- 工具会先检查同名 `transform` 是否已存在，避免重复新增。
- 每次运行都会先在 `runs/<父流程名称>_sql_add_backup_<YYYYMMDD_HHMMSS>/` 导出当前 DF 脚本、`manifest.json` 和原始父作业 JSON。
- 带 `--execute` 时先保存新子转换，再更新父作业 `SubTransform` 引用，最后回读校验脚本内容和父作业引用。

## 批量创建子流程并挂到主流程

适用场景：给某个主流程批量新增 `TableInput -> TableOutput` 子流程。

复制模板：

```bash
cp config/df_batch_transform.example.json config/df_batch_transform.json
```

必须人工确认后再填写：

- `parent_id` / `parent_name`：目标主流程；新建主流程时填 `parent_name` 和 `sample_parent_id`。
- `job_group_id`：主题分类/主题分组下的作业组 ID。
- `sample_child_id`：同类 `TableInput -> TableOutput` 子流程，用作节点模板。
- `source_db`：源数据源。
- `target_db`：目标数据源。
- `tables`：本次要创建的源表清单。

推荐顺序：

```bash
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json fetch
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json generate
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json dry-run
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json save-children
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json generate-parent
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json dry-run
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json save-parent
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json verify
```

新建主流程时，在 `fetch` 后先执行：

```bash
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json generate-parent-skeleton
python3 -B scripts/df_batch_transform.py --config config/df_batch_transform.json save-parent-skeleton
```

## 批量更新既有子流程增量条件

适用场景：主流程和子流程已经存在，只需要给子流程的 `TableInput.whereString` 补增量条件。

复制模板：

```bash
cp config/df_existing_incremental.example.json config/df_existing_incremental.json
```

填写：

- `parent_id` 或 `parent_name`。
- `incremental_time_field_candidates`：优先使用的真实字段，例如 `modified_time`、`modified_at`、`timetemp`。
- `force_incremental_time_field`：真实字段都找不到时才硬加的字段。
- `force_incremental_time_field_confirmed`：只有人工确认后才能设为 `true`。
- 增量条件会使用当前 `TableInput.asName` 和源字段原名；关闭增量时会清理模板里继承下来的 `whereString`。

推荐顺序：

```bash
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json fetch-existing-children
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json generate-existing-incremental
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json dry-run-existing-incremental
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json save-existing-incremental
python3 -B scripts/df_batch_transform.py --config config/df_existing_incremental.json verify-existing-incremental
```

## 安全约束

- 先 `fetch`，再 `generate`，再 `dry-run`，最后才保存。
- `save-*` 都是真实写入 DataFactory，执行前必须核对 dry-run 输出。
- `df_update_transform_sql.py --execute` 也是真实写入；必须确认已经生成带时间戳备份和 `update_plan.json`。
- 不要读取或复制浏览器 cookie、localStorage、Chrome profile。
- 不要把真实密码、token、`DF_*` 环境变量提交或发给大模型。
- 硬加字段必须人工确认，脚本会要求 `force_incremental_time_field_confirmed=true`。

## 验证

修改脚本后运行：

```bash
python3 -B -m unittest discover -s tests
```
