---
name: df-job-auto-config
description: 当 Codex 需要处理 DataFactory processdesign 作业时使用，包括构建、检查、安全提交作业流程设计 payload，导出 ExecuteScript SQL，将本地 SQL 覆盖回转换作业，或按用户要求“执行/调试某作业下的具体子转换”；适用于通过 dfDiJob/dfScWorkflow API 分析既有作业 JSON、定位 SubTransform 子转换、调用 DF 设计器调试接口直接触发子转换、生成 payload、只读导出脚本或保存 DF 作业配置。
---

# DataFactory 作业自动配置

处理 DataFactory `/webui-datafactory/processdesign` 相关作业配置时使用这个 skill。

## DF 子转换调试/执行

当用户说“执行某作业下的某个子转换”“调试某作业下的某个子转换”或类似表达时，按 `references/datafactory-api.md` 的“DF 子转换调试执行”执行：

1. 先登录并获取 DF 认证头，优先使用 `config/df_login_config.json` 和 `scripts/df_job_client.py login`。
2. 用父作业名称检索 `dfDiJob/list`，读取父作业 `jsonDetail.steps`，从 `SubTransform.data.jobName` 精确匹配用户指定的子转换，取得 `SubTransform.data.jobId`。
3. 读取子转换详情 `GET /dataIntegration/api/v1/dfDiJob/get/{childJobId}`，确认 `jobType=transform`，并保留原始 `jsonDetail`。
4. 优先调用 DF 设计器调试接口 `POST /dataIntegration/api/v1/jobExecution/testJob`，payload 为 `{id, jobType, jsonDetail}`；请求体必须按 UTF-8 字节发送。
5. 用返回的 `testId` 轮询 `GET /dataIntegration/api/v1/jobExecution/testJobResult/{testId}`，直到 `status != RUNNING`，报告 `status`、`stepMap`、`finishedIds`、`failedIds`。
6. 如果用户要求的是“执行/调试具体子转换”，不要为了这件事主动创建调度中心任务绑定；只有调试接口不可用且用户明确确认创建/触发调度任务时，才考虑 `jobInfoAll/save`、`jobInfoAll/trigger` 等写接口。
7. 如果用户要求不用调试接口、通过调度中心执行某 DF 页面作业下的“所有作业”，必须以前端页面实际展示的子作业范围为准。`jobInfoAll/transforms/{jobInfoId}` 返回但前端页面不显示的底层转换、前置转换或隐藏转换不得主动设为 `run=true`；需要保留在 payload 中时设为 `run=false`。

## ODR 海豚调度重跑

当用户要求“重跑某个专业的 DWS/ADS 作业”或“重新执行某专业海豚调度任务”时，使用本地 ODR 清单知识库和海豚调度执行工具：

1. 先读取 `references/odr-dws-ads-catalog/`，以 `odr_dws_ads_catalog.profession_index.json` 定位专业，以 `odr_dws_ads_catalog.ads_dependency_index.json` 补齐 ADS 依赖的 DWS。
2. 执行顺序固定为先 DWS、后 ADS；同名任务只执行一次，不得重复触发。
3. 海豚调度连接信息读取 `config/dolphinscheduler_config.json`，模板为 `config/dolphinscheduler_config.example.json`；真实配置文件可由用户自行修改，不要把明文密码写入交付说明。
4. 默认参数：`dt` 为昨天日期，格式 `yyyyMMdd`；`flag` 默认为 `0`。用户显式指定时按用户指定值执行。
5. 海豚调度 3.1.8 启动参数必须按前端格式传入 `startParams`：普通 JSON 对象字符串，例如 `{"dt":"20250101","flag":"0"}`；不得传 `globalParams`，也不得把 `startParams` 传成 `[{"prop":"dt",...}]` 属性数组。属性数组会被接口忽略，实例会继续使用流程默认 `${system.biz.date}`，导致实际脚本仍按默认业务日期运行。
6. 触发后至少抽查一个任务日志；涉及参数修复或用户指定 `dt` 时，必须确认日志 `raw script` 或 `[1.Run]` 行中出现用户指定日期，再报告成功。
7. 先不带 `--execute` 做计划确认；真实执行时使用 `scripts/dolphinscheduler_odr_runner.py <专业名称> --execute`，执行完成后返回成功任务清单和失败任务清单。
8. 如果找不到专业、ADS、DWS 或海豚调度任务，不猜测任务名，输出清单缺口并停止对应任务。

## 工作流程

1. 先阅读 `references/datafactory-api.md`，确认当前 API 契约和 payload 结构。
2. 做 DF 抽取作业校验、问题定位、ETL 修复或上线验证时，先阅读 `references/df-job-validation-general-rules/`，按通用规则确认环境、导出备份、分析 HDW 结果、追踪 ODS 依赖链、识别知识库缺口和执行上线后复核。
3. 生成、校验或修复 SQL 时，先读取 `references/ods-table-manifest/`，按 `ods_table_manifest.table_to_schema_index.json` 确认每张 ODS 表的归属 schema；校验或修复任何 `*_FLAG` 字段前，先读取 `references/hdw-flag-atomic-semantics/`，按 `hdw_flag_atomic_semantics.field_index.json` 确认目标 FLAG 的原子语义、判定主题、数据来源和脚本判定逻辑；寻找业务口径来源表时，先读取 `references/source-lineage-selection-rules/`，必须从业务系统知识库、三方数据字典/三方结果表、ODS manifest、ODS 字段和样本中确认来源，不得扫描或使用 HDW 数据库 `public` schema 下的结果表作为业务来源；遇到 `HDW_VALUE=0`、全 `98176`、全 NULL、标签命中数异常回落或 ODS 有记录但 HDW 标签未命中时，同时读取 `references/etl-zero-value-repair-rules/`，先区分 ETL 映射问题、知识库缺口和真实业务无值；不得默认把所有表写成 `ods_win60.<table>`，也不得脱离原子语义臆造 FLAG 逻辑。
4. 校验、解释或修复涉及编码值、术语、字典映射、`value_id`/`value_desc`、`public.value_set` 关联时，先读取 `references/value-set-terminology/`；同一个编码存在多条字典记录时，必须结合业务域、来源字段、上下游表和其他限定字段判断，不得只按 `value_id` 单字段武断解释。
5. 生成、校验或修复麻醉、手术、手麻相关 SQL 时，读取 `references/shouma-db-metadata/`，用手麻源系统表、字段、类型、主键和中文说明辅助判断标签逻辑；如果手麻源系统有字段但 ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
6. 生成、校验或修复重症、ICU、危重症相关 SQL 时，读取 `references/icu-db-metadata/`，用 ICU 源系统表、字段、类型、主键和中文说明辅助判断标签逻辑；如果 ICU 源系统有字段但 ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
7. 生成、校验或修复临床检验、LIS、检验报告、标本、危急值、TAT、质控相关 SQL 时，读取 `references/clinical-lab-db-metadata/`，用检验源系统表、字段、类型、主键和中文说明辅助判断标签逻辑；遇到 LIS 质控标签、`98175/98176`、硬编码 FLAG、报告/标本质控修复、明细表 EXISTS、回收/异常/危急值/不合格标本逻辑时，同时读取 `references/clinical-lab-qctag-repair-rules/`；如果检验源系统有字段但 ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
8. 生成、校验或修复体检、健康体检、体检报告、导检、体检危急值、体检检验/检查相关 SQL 时，读取 `references/winex-pe-db-metadata/`，用 WiNEX 体检中心源系统表、字段、类型、主键和中文说明辅助判断标签逻辑；如果体检源系统有字段但 ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
9. 生成、校验或修复康复、康复治疗、康复评估、康复随访、治疗师排班、康复订单、确费记录和康复闭环相关 SQL 时，读取 `references/rehab-clinical-db-metadata/`，用卫宁康复临床生态软件源系统表、字段、类型、主键、非空、默认值、备注和中文说明辅助判断标签逻辑；如果康复源系统有字段但 ODS 未确认落地，必须作为知识库缺口说明，不能直接臆造可执行 SQL。
10. 校验修复后生成的 SQL，交付或覆盖 DF 前必须通过静态校验、乱码硬校验和数据库回滚执行校验：使用 `scripts/validate_hdw_sql_against_kb.py` 检查字段、flag、schema 和禁用模式，使用 `scripts/df_sql_encoding_guard.py` 提供的 `validate_sql_text_not_garbled` 检查本地 SQL、payload SQL 和 DF 回读 SQL 是否存在乱码、替换字符、问号串或常见 mojibake 片段，使用 `scripts/check_sql_runtime_rollback.py` 检查语法、表/字段存在性、逻辑表达式、类型转换和运行时报错；现场数据库连接信息直接读取 `C:\Users\Administrator\Desktop\新版skill\DF作业自动校验更新Skill\config\postgresql_connections.json`（相对路径为 `config/postgresql_connections.json`），当前配置使用 `password` 字段，不再要求 `password_env`；如果数据库不可用，必须说明“运行校验未完成”，不得声称脚本确保不报错，且不得在任何输出中展示密码。
11. 优化或更新任何 DF ExecuteScript SQL 时，乱码校验是硬门禁：只要本地 SQL、生成 payload、保存前脚本或保存后 DF 回读脚本中出现乱码，不得执行 `--execute`，不得报告“已更新/已完成”；必须先修复编码或中文内容，再重新执行 dry-run、乱码校验、回滚校验和 DF 回读校验。
12. 生成或优化 DF ExecuteScript SQL 的主临时表增量捕获时，必须用主业务表关联各个从表/明细表后再 `UNION` 各个增量来源，主临时表只能返回主业务表主键和机构/院区主键；不得直接把从表主键字段投影进主临时表。若主从表字段类型不一致，可先生成规范化的从表增量临时表避免关联条件强类型转换，但最终 `UNION` 分支仍必须由主业务表别名输出主键。
13. 如果缺少 API 凭据，在本地使用 `scripts/df_job_client.py login` 获取 `DF_TOKEN` 等导出变量；不要让用户在聊天里粘贴密码或浏览器 token。
14. 优先执行只读调用：建模新的保存 payload 前，先列出作业或读取既有作业详情。
15. 如果主流程包含 `SubTransform` 或 `SubJob` 节点，建模保存前要读取每个引用的 `jobId`；主流程画布只保存引用，子流程记录各自保存自己的 `jsonDetail`。
16. 使用 `scripts/df_job_client.py payload` 在本地生成或编辑 payload。
17. 先运行不带 `--execute` 的 `scripts/df_job_client.py save ...`，检查 dry-run 请求。
18. 只有在用户明确确认目标作业/作业组，并确认确实要写入 DataFactory 后，才可以加 `--execute`。

## 认证

不要读取 Chrome cookies、密码、本地存储或浏览器 profile 数据。登录入参优先使用 `config/df_login_config.json`：

```json
{
  "base_url": "http://172.17.1.96:8888",
  "user_id": "<user id>",
  "password": "<password>",
  "org_id": "<org id>",
  "locale": "zh_CN",
  "tokey": "datafactory"
}
```

`config/df_login_config.json` 已被 git 忽略。保留 `config/df_login_config.example.json` 作为模板。

配置填写完成后运行：

```bash
python3 scripts/df_job_client.py hospitals
python3 scripts/df_job_client.py login
```

如果登录 `orgId` 不确定，先运行 `hospitals`。`login` 命令会使用与 DataFactory 前端一致的 AES-CBC 逻辑加密密码，调用 `/portalService/portal/login/userLogin`，并输出 shell 导出变量：

```bash
export DF_TOKEN='<portal_accessToken>'
export DF_TOKEY='datafactory'
export DF_TICKET='<portal_jti>'
export DF_ACCEPT_SYSTEM_ORG='<org id>'
```

命令行参数会覆盖配置文件里的值。如果要使用其他配置文件，在子命令前传入 `--config`：

```bash
python3 scripts/df_job_client.py --config /path/to/df_login_config.json login
```

如果需要非交互执行且不想把密码写入配置文件，把密码放到临时环境变量中，并在配置里设置 `password_env`，或传入 `--password-env`；不要把明文密码作为命令行参数传递。

如果用户已经有当前 DataFactory token，设置：

```bash
export DF_TOKEN='<Bearer value from DataFactory session>'
export DF_TOKEY='datafactory'
export DF_TICKET='<optional PORTAL_JTI>'
export DF_ACCEPT_SYSTEM_ORG='<optional org id>'
```

前端发送的认证头格式是 `Authorization: {DF_TOKEY}@{DF_TOKEN}`。

## 客户端

示例：

```bash
python3 scripts/df_job_client.py payload --kind job --name codex-test --group-id 493723258228537345
python3 scripts/df_job_client.py save --kind job --payload payload.json
python3 scripts/df_job_client.py hospitals
python3 scripts/df_job_client.py login
python3 scripts/df_job_client.py list-jobs --name-like ODS同步
python3 scripts/df_job_client.py get-job 501364402332596226
```

`save` 命令默认是 dry-run。它会打印准确的 endpoint、headers 结构和 JSON body。只有检查确认后才使用 `--execute`。

## 新版 DataFactory（/dataintegration，job/task 模型）

当目标环境前端是 `/webui-integration/`，且 `/dataIntegration/api/v1/dfDiJob/*` 返回 nginx 404、
`/dataintegration/actuator/health` 返回 `{"status":"UP"}` 时，说明这是新版环境，按
`references/datafactory-etl-v2-api.md` 执行，不要沿用 `dfDiJob` 契约，也不要写一次性脚本：

1. 登录、机构查询与 v1 相同（`/portalService/portal/login/*`）。
2. 只读导出用 `scripts/df_export_etl_v2_sql.py`，回写用 `scripts/df_update_etl_v2_sql.py`。
3. 作业详情必须传 `{"id","orgId"}`；只传 `id` 会得到 `tasks=[]`，传 `jobId` 会报
   `非隶属机构，无操作权限`。
4. SQL 在 `jsonDetail` 之外的新位置：`task.stepList[i].sqlScript`（`stepType=ExecuteScript`）；
   保存接口是 `/dataintegration/api/v1/task/saveTaskDf`，body 为整包 task 对象。
5. `job/pageEtlJob` 忽略查询条件与分页，作业名匹配必须本地精确比对。
6. 导出目录仍为 `runs/<jobName>_sql_export/`（`manifest.json` 带 `apiStyle=etl-v2`），
   因此静态校验、乱码校验、回滚校验脚本可直接复用；写入仍遵循备份、dry-run、回读逐字校验。

## 导出流程下转换 SQL

当用户要求“导出某个流程作业下每个转换的脚本/SQL”时，使用只读导出工具 `scripts/df_export_transform_sql.py`，不要写一次性脚本。这个工具只调用 `dfDiJob/list` 和 `dfDiJob/get/{id}`，不会调用任何保存接口。

适用结构：

- 父流程是 `jobType=job`。
- 父流程 `jsonDetail.steps` 中包含 `SubTransform` 节点。
- 每个 `SubTransform.data.jobId` 指向一个独立的 `jobType=transform` 记录。
- 子转换的脚本节点通常是 `ExecuteScript`，SQL 存在 `jsonDetail.steps[*].data.script`。

推荐命令：

```bash
python3 -B scripts/df_export_transform_sql.py --job-name 麻醉专业质控_副本
```

如果终端中文编码影响参数传递，优先使用主流程 ID：

```bash
python3 -B scripts/df_export_transform_sql.py --job-id 504552230138460160
```

默认输出到 `runs/<流程作业名称>_sql_export/`。每个转换导出一个 `<转换名称>.sql` 文件，并生成 `manifest.json`，记录父流程、转换 ID、实际作业名、脚本来源路径、文件路径、字符数和空脚本列表。如果某个转换的 `ExecuteScript.script` 为空，仍按原名导出空 `.sql` 文件，并在 `manifest.json` 的 `empty=true` 标记。

## 本地 SQL 覆盖回 DataFactory 转换

当用户要求“把 runs 目录下的 SQL 脚本覆盖回 DF 作业/转换”时，使用 `scripts/df_update_transform_sql.py`，不要写一次性脚本。这个工具按 `manifest.json` 里的 `transformName` 和 `transformId` 建立映射，并按 `<转换名称>.sql` 精确匹配本地文件。

安全流程：

1. 先确认源目录包含 `manifest.json` 和待覆盖的 `.sql` 文件。
2. 先运行不带 `--execute` 的命令；工具会只读 DataFactory，强制在 `runs/<父流程名称>_sql_backup_<时间戳>/` 导出当前脚本备份，并在 `runs/<父流程名称>_sql_update_<时间戳>/` 生成 `update_plan.json` 和 payload。
3. 核对 `update_plan.json`：确认 `planned`、`changed`、`newEmpty`、`skipped`、`backupDir` 和目标父流程。
4. 只有用户明确确认覆盖后，才加 `--execute`。
5. `--execute` 会调用 `/dataIntegration/api/v1/dfDiJob/save` 保存每个子转换，然后回读校验 `ExecuteScript.script` 是否与本地 SQL 完全一致。

推荐命令：

```bash
python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export
python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --execute
```

只覆盖指定转换时，追加 `--transform-name <转换名称>`；可重复传多个名称。计划、保存和校验只作用于被选中的转换，但备份仍会先按父流程导出当前 DF 脚本。

```bash
python3 -B scripts/df_update_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --transform-name DICT_SURG_OPERATION_MAHP_副本 --execute
```

如果中文路径或名称传参不稳定，使用 ASCII 路径或显式主流程 ID：

```bash
python3 -B scripts/df_update_transform_sql.py --source-dir runs/anesthesia_sql --job-id 504552230138460160 --execute
```

覆盖约束：

- 每个目标子转换必须只有一个 `ExecuteScript` 节点；否则跳过，不保存。
- 只覆盖 `jsonDetail.steps[*].data.script`，不得改动父流程画布或其他节点配置。
- 本地 `.sql` 文件优先按 UTF-8/UTF-8 BOM 读取；遇到 Windows ANSI/GBK 文件时按 GB18030 兼容读取。
- 覆盖前和覆盖后必须执行乱码硬校验：调用 `validate_sql_text_not_garbled` 校验本地 SQL、payload 中的 SQL 和 DF 回读 SQL；任一环节发现乱码、替换字符、问号串或常见 mojibake 片段时必须停止，不得保存或报告完成。
- 空 `.sql` 文件会覆盖为空脚本；执行前必须在计划中显式看见 `newEmpty=true`。
- 带时间戳备份目录是写入前置条件，不能跳过。

## 批量修复主题转换冗余空白行

当 DF 脚本因 Windows 换行重复转换出现大量空白行时，使用
`scripts/df_repair_theme_transform_newlines.py`。工具按前端主题和父作业名称模式筛选可见子转换，
默认只生成备份与修复计划；只有显式传入 `--execute` 才保存。

```bash
python3 -B scripts/df_repair_theme_transform_newlines.py \
  --config config/df_public_login_config.json \
  --theme 专科质控 \
  --parent-pattern '*_60*'

python3 -B scripts/df_repair_theme_transform_newlines.py \
  --config config/df_public_login_config.json \
  --theme 专科质控 \
  --parent-pattern '*_60*' \
  --execute
```

需要在每个正常 SQL 结束分号后保留恰好一行空行时，增加
`--mode statement-spacing`。该模式忽略字符串、标识符、Dollar Quote 和注释中的分号；同一物理行包含多个语句时会停止对应转换，避免自动拆分 SQL。

安全约束：

- 每个转换保存前备份原始作业 JSON 和原始 SQL。
- 只删除 SQL 字符串、双引号标识符、Dollar Quote 和块注释之外的空白行。
- 清理前后非空行内容和顺序必须逐字一致，否则停止该转换。
- 保存后逐个回读并与 payload 中全部 `ExecuteScript.script` 做全文一致性校验。
- 不调用 `testJob`，不会执行 SQL。

## 按主题分类导出指定后缀转换 SQL

当用户要求每个主题分类一个文件夹、每个子转换一个 SQL 文件时，使用
`scripts/df_export_all_themes_suffix_sql.py`。默认只导出名称严格以 `_60` 结尾的前端可见子转换，
目录结构固定为 `<输出目录>/<主题分类>/<子转换名>.sql`。

```bash
python3 -B scripts/df_export_all_themes_suffix_sql.py \
  --config config/df_public_login_config.json \
  --suffix _60 \
  --out-dir runs/df_all_themes_60_sql_export
```

导出前必须检查同一主题内是否存在同名但不同 ID 的子转换；发现冲突时生成 `manifest.json` 并停止，
不得改名或覆盖。存在重名且仍需导出全部转换时，使用 `--layout parent-subdir`，目录结构变为
`<主题分类>/<父作业名>/<子转换名>.sql`。所有主题分类都创建目录，没有匹配转换的主题保留为空目录。

## 本地 SQL 新增为 DataFactory 转换

当用户要求“把某个本地 SQL 脚本新增到 DF 父作业下”时，使用 `scripts/df_add_transform_sql.py`。这个工具会新建一个 `jobType=transform` 的 `ExecuteScript` 子转换，并在父流程 `jsonDetail.steps` 追加一个 `SubTransform` 节点，同时添加 `Start -> SubTransform -> End` 两条连线。

安全流程：

1. 源目录必须包含 `manifest.json`，SQL 文件可以在该目录下或传绝对路径。
2. 先运行不带 `--execute` 的命令；工具会只读 DataFactory，先导出 `runs/<父流程名称>_sql_add_backup_<时间戳>/` 备份，并生成 `runs/<父流程名称>_sql_add_<时间戳>/add_plan.json`。
3. 使用 `--template-transform-name` 或 `--template-transform-id` 指定一个已有 `ExecuteScript` 转换作为模板，复用数据库、schema、节点形态等配置。
4. 确认 `add_plan.json` 后才加 `--execute`。
5. `--execute` 会先保存新子转换，再保存更新后的父流程，最后回读验证子转换脚本和父流程引用。

推荐命令：

```bash
python3 -B scripts/df_add_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --sql-file dws_aers_main_d.sql --job-id 504552230138460160 --template-transform-name DICT_SURG_OPERATION_MAHP_副本
python3 -B scripts/df_add_transform_sql.py --source-dir runs/麻醉专业质控_副本_sql_export --sql-file dws_aers_main_d.sql --job-id 504552230138460160 --template-transform-name DICT_SURG_OPERATION_MAHP_副本 --execute
```

新增约束：

- 新转换名称默认取 SQL 文件 stem；如果要改名，显式传 `--transform-name`。
- 如果 DataFactory 已存在同名 `transform`，工具会停止，避免重复新增。
- 本地 SQL 编码读取规则与覆盖工具一致：优先 UTF-8/UTF-8 BOM，失败后 GB18030。
- 写入完成后，建议用 `df_export_transform_sql.py --out-dir <原导出目录>` 刷新 `manifest.json`。

## 批量追加子流程

批量创建 `TableInput -> TableOutput` 子流程并挂到既有主流程时，优先使用 `scripts/df_batch_transform.py`，不要再为每批表写临时脚本。

先从模板复制配置并填写：

```bash
cp config/df_batch_transform.example.json config/df_batch_transform.json
```

配置文件里放批量任务参数：

- `parent_id` / `parent_name`：要追加子流程的主流程。
- `job_group_id`：主流程所在作业组；`fetch` 会解析出主题分类和主题分组名称。
- `sample_parent_id`：可选；新建主流程时填写同类主流程 ID，用作开始/结束和子流程节点模板。
- `sample_child_id`：同类 `TableInput -> TableOutput` 子流程，用作节点结构模板。
- `base_transform_id`：可选；用于校验本次表是否存在于原始全量配置流程里。
- `source_db` / `target_db`：源库和目标库信息；每次批量建作业前都必须向用户确认主题分类/主题分组、源头和目标分别是哪一个，不能默认沿用上一次配置。
- `tables`：要批量追加的源表清单。
- `incremental_where_enabled`：是否给 `TableInput` 增加增量时间条件。
- `incremental_time_field_candidates`：增量时间字段候选列表，默认包含 `db_last_update_date`、`update_date`、`last_update_date`、`modified_at`、`modified_time`、`update_time`、`timetemp`。
- `force_incremental_time_field`：真实字段都找不到时才使用的强制时间字段；这类硬加字段必须先由人工确认。
- `force_incremental_time_field_confirmed`：只有明确设置为 `true` 时，程序才允许使用 `force_incremental_time_field`，否则直接报错并停止。
- `allowed_unmapped_target_columns`：允许未映射的目标字段，默认只放 `lake_modified_at`、`lake_del_flag`。

推荐执行顺序：

```bash
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json fetch
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json generate-parent-skeleton
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json save-parent-skeleton
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json generate
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json dry-run
eval "$(python3 -B scripts/df_job_client.py login)"
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json save-children
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json generate-parent
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json dry-run
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json save-parent
python3 scripts/df_batch_transform.py --config config/df_batch_transform.json verify
```

`fetch` 会只读抓取主题分类/主题分组、主流程、样例子流程、源/目标字段和同名作业状态。需要新建主流程时，配置 `parent_name` 和 `sample_parent_id`，先执行 `generate-parent-skeleton` 和 `save-parent-skeleton` 获取真实主流程 ID，再继续生成子流程。`generate` 会先检查字段和未映射白名单，再生成子流程 payload。`save-parent-skeleton`、`save-children` 和 `save-parent` 是真实写入步骤，执行前必须确认 dry-run、目标主流程、主题分类/主题分组、源库和目标库。

## 批量更新既有子流程增量条件

给既有主流程下的既有 `TableInput -> TableOutput` 子流程批量补 `TableInput.whereString` 时，也使用 `scripts/df_batch_transform.py`，不要再写一次性脚本。

先从模板复制配置并填写：

```bash
cp config/df_existing_incremental.example.json config/df_existing_incremental.json
```

推荐执行顺序：

```bash
python3 scripts/df_batch_transform.py --config config/df_existing_incremental.json fetch-existing-children
python3 scripts/df_batch_transform.py --config config/df_existing_incremental.json generate-existing-incremental
python3 scripts/df_batch_transform.py --config config/df_existing_incremental.json dry-run-existing-incremental
eval "$(python3 -B scripts/df_job_client.py login)"
python3 scripts/df_batch_transform.py --config config/df_existing_incremental.json save-existing-incremental
python3 scripts/df_batch_transform.py --config config/df_existing_incremental.json verify-existing-incremental
```

`generate-existing-incremental` 会按 `incremental_time_field_candidates` 选择字段，并使用当前 `TableInput.asName` 和源字段原名生成形如 `binary_time(表别名.字段名) BETWEEN ${lowerbound} AND ${upperbound}` 的条件；找不到候选字段的子流程会进入 `missing`，不会保存。如果现场确认后需要硬加未来才会补上的字段，配置 `force_incremental_time_field` 和 `force_incremental_time_field_confirmed=true`，否则程序会拒绝生成这种硬加条件。

## 安全

- 将 `/dataIntegration/api/v1/dfDiJob/save` 和 `/dispatchCenterService/api/v1/dfScWorkflow/save` 视为真实写接口。
- 未明确目标、未获得用户确认前，不要对类似生产的系统执行保存请求。
- 只有更新既有作业时才保留现有 `id`；新建时省略 `id` 或设置为 `null`。
- 对于子作业和子转换，先保存主流程；如果主流程仍然使用临时 `new_*` id，前端会告警。
- 对于引用子转换的既有主流程，要分别检查并更新子级 `transform` 记录；只修改主流程 `job` 画布不会改变 `MovingInventory` 的源库、目标库或表配置。

## 源系统知识库补充

- 生成、校验或修复输血、血库、血液成分、输血申请、配血、发血、输血记录、输血反应和输血质控相关 SQL 时，读取 `references/transfusion-db-metadata/`，用输血业务系统源表、字段、类型、主键、默认值和中文说明辅助判断标签逻辑。
- 输血知识库只能证明源系统字段存在；如果 ODS 清单或实际库表未确认落地，必须报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。
- 生成、校验或修复院感、医院感染监测、环境卫生监测、手卫生、抗菌药物、微生物、多重耐药菌、疑似病例预警和感染上报相关 SQL 时，读取 `references/infection-control-db-metadata/`，用卫宁健康院感管理软件源表、字段、类型、主键、可空和中文说明辅助判断标签逻辑。
- 院感知识库只能证明源系统字段存在；如果 ODS 清单或实际库表未确认落地，必须报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。
- 生成、校验或修复检查、影像、放射、RIS、PACS、登记、预约、排班、技师、报告、质控、图像处理、设备维修和知情同意相关 SQL 时，读取 `references/imaging-db-metadata/`，用卫宁健康影像信息管理软件源表、字段、类型、主键、可空、备注和中文说明辅助判断标签逻辑。
- 影像知识库只能证明源系统字段存在；如果 ODS 清单或实际库表未确认落地，必须报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。
- 生成、校验或修复不良事件、AERS、医疗安全、护理不良事件、药品不良反应、输血不良反应、跌倒坠床、压疮、导管脱落、事件上报、审核、转发、跟踪、考核、预警和鱼骨图分析相关 SQL 时，读取 `references/adverse-event-db-metadata/`，用卫宁医院安全（不良）事件管理软件源表、字段、类型、主键、可空、备注和中文说明辅助判断标签逻辑。
- 不良事件知识库只能证明源系统字段存在；如果 ODS 清单或实际库表未确认落地，必须报告“源系统字段存在，ODS 落地/可执行来源未确认”，不要直接臆造可执行 SQL。

## HDW 生成脚本直接更新 DF 子转换

当用户要求“把刚生成/修复的 HDW 抽取脚本直接更新到 DF 上面作业对应子转换”时，优先使用 `scripts/df_update_hdw_output_sql.py`，不要再手工复制 SQL、手工改名或重写一次性脚本。

详细流程读取 `references/hdw-generated-sql-direct-update.md`。核心顺序：

1. 在 HDW 生成项目中完成生成、schema 路由、静态校验和数据库事务回滚执行校验。
2. 用父作业 ID 或父作业名调用 dry-run：
   ```bash
   python -B scripts/df_update_hdw_output_sql.py --output-dir <hdw-output-dir> --job-id <parent_job_id> --stamp <stamp>
   ```
3. 确认 `planned/changed/emptyScripts/skipped` 正常后，再执行：
   ```bash
   python -B scripts/df_update_hdw_output_sql.py --output-dir <hdw-output-dir> --job-id <parent_job_id> --stamp <stamp>_exec --execute
   ```
4. 读取 `save_result.json` 和 `verify_result.json`，必须确认 `failed=[]`、`mismatched=[]`，再向用户报告已更新。

工具默认把 DF 子转换名 `<目标表>_60` 映射到本地生成文件 `<目标表>.sql`；只更新单个子转换时传 `--transform-name <子转换名>`。
## Profession Indicator Catalog

When validating or repairing any professional quality-control job, first read
`references/profession-indicator-catalog/` if the task involves indicator
definitions, policy formulas, business caliber, source-system hints, dictionary
dependencies, data-quality output, or reform suggestions. Use
`profession_indicator_catalog.profession_index.json` to locate the profession,
then use `profession_indicator_catalog.records.jsonl` for the original policy
definition, formula, business logic, calculation method, filter condition, tag
requirement, dependent terms/dictionaries, and source-system/source-subject
hints. Treat this catalog as the baseline for discussion with quality-control,
medical-affairs, and business departments. It does not replace ODS metadata,
business-system dictionaries, source-lineage rules, DF/DWS/ADS SQL evidence, or
runtime data validation.

For validation standard-output workbooks, the `政策说明` column must only read
the indicator catalog policy-explanation/original-explanation field
(`profession_indicator_catalog.explanation_original`). Do not fall back to the
policy formula, indicator meaning, canvas name, or canvas indicator code. If the
catalog value is blank or `/`, state that the indicator catalog did not provide a
separate policy explanation.

For validation standard-output workbooks, the `业务规范` column must be generated
from the matching profession's indicator-catalog records. Locate rows by
profession plus indicator code/name, then summarize catalog definition, formula,
business logic, business calculation, filter condition, tag requirement,
dependent terms, and dependent dictionaries into business-reviewable numbered
rules. For a composite/canvas indicator row, directly merge the business rules
of its formula atomic indicators in formula order, mark the first atomic rules
with `分子：`, mark the second atomic rules with `分母：`, and renumber them
continuously. For an atomic or other non-composite（非复合）indicator row, output only
that indicator's own business rules and do not include `分子` or `分母` wording in
the `业务规范` cell. Do not add `分子` or `分母` wording to the `指标名称` column, and
do not write labels or words such as `指标清单依据`, `政策要求`, `政策说明`,
`业务计算规则`, `分子规则`, `分母规则`, `判断对象`, `标签/纳入规则`, `排除条件`, or
`数据证据` in this cell. Do not write generic business rules detached from the
corresponding profession catalog.

For validation standard-output workbooks, output row order must follow the
matching profession indicator catalog order. If the workbook covers only a
canvas subset, still sort included rows by the catalog source row rather than by
canvas order, main/atomic grouping, script generation order, or repair status.

For validation standard-output workbooks, the `指标类型` column must directly use
the matching profession indicator catalog's `indicator_type` value. Do not infer,
normalize, or rewrite it from canvas evidence, HDW table names, indicator-code
prefixes, or manual judgement. If the catalog value is missing, write the
actionable missing-catalog message instead of guessing.

For validation standard-output workbooks, the `是否出数` column must be based on
a direct read-only database query against the HDW result table and the
`HDW_FLAG` field listed in the row. For FLAG-based indicators, query
`HDW表.HDW_FLAG字段` and count only `98175` as a hit; `98176` is an explicit
non-hit, and other non-empty values must not be counted as hits. Record total
rows, `98175` hit count, `98176` non-hit count, and any other non-empty abnormal
value count under the row's statistical filters; write `是` only when the
`98175` hit count is greater than 0, and write `否` when the `98175` hit count is
0 with the queried table, flag field, filters, period, and counts. Do not infer
output status from static SQL review, canvas parsing, DF generation status, or a
statement that the database was not connected. For indicators without FLAG
fields, query the corresponding HDW measure column or result-record count
directly before writing `是` or `否`.

When BI-skills provides an ADS/DWS/ODS statistical dependency chain, do not
assume the indicator has no HDW target merely because the chain does not expose
an `_flag` field. Most specialty quality-control indicators land on
`mahp_qctag_*` result-table `_flag` fields, but a smaller number land on shared
encounter, visit, or other public HDW result tables and may use a measure column
or record count rather than a FLAG. For these shared encounter/visit indicators,
do not assign the HDW table from a hard-coded public-table name or indicator
name alone. First parse the DWS statistical chain, such as the DWS table used by
the ADS calculation, and identify the actual HDW table used by that DWS logic.
Then locate the real target from the DF `专科质控` child transform SQL, BI
dependency target tables, DWS SQL/statistical chain, local HDW metadata, and现场数据库表字段；
只有检查完这些证据后仍不能确认 HDW 结果表或度量字段时，才写 HDW 映射缺失提示。

For validation standard-output workbooks, `数据来源明细表` must come only from
ODS source tables that are actually used by the HDW-ETL script. Prefer
DataFactory frontend-visible child transform SQL under theme `专科质控` and the
matching profession job group; if that DF evidence is unavailable, fall back to
BI dependency ODS table evidence and state that fallback in `校验修复结果`.
Display each table only as `ODS表名(表中文名)`, for example
`ods_win60.inpatient_encounter(住院就诊表)`. Do not use ADS, DWS, HDW, DIM,
`public` result tables, canvas target tables, or generic source-system subjects
as the data-source detail table. Do not output `数据来源明细字段`; it is temporarily
removed from the standard template and schema.
For the `数据来源系统` column, identify the Chinese business-system name from the
actual ODS source tables used by the HDW-ETL script. If the indicator catalog
does not provide source-system/source-subject hints, do not write a missing
catalog-source message when ODS table evidence exists; use the business system
behind the actual ODS table instead. If no ODS table has been parsed yet, write
`需从实际HDW-ETL脚本使用的ODS表识别业务系统中文名`.

For shared/public HDW tables such as `bi_his_inbed_daily`, `inp_qctag_encounter`,
`outp_encounter`, and similar common encounter/bed/visit result tables, do not
infer `数据来源系统` or `数据来源明细表` from the HDW table name, HDW Chinese table
comment, or an assumed common/third-party source label. First locate the
HDW-ETL script that produces the public HDW table, parse the actual ODS source
tables used by that script, and then determine the Chinese business-system name
from those ODS tables. If the corresponding HDW-ETL script or ODS evidence has
not been located, write the missing-evidence message above instead of guessing;
do not write `三方业务源`, `公共业务源`, `床位管理台账`, or other source labels based only
on the public HDW table.

## Professional HDW-ETL Validation Standard Output

When the user says `<XX专业>，HDW-ETL脚本校验，并对校验的问题进行修复，生成修复后的标准输出文件`
or uses equivalent wording, handle it as a professional HDW-ETL validation,
repair, and standard-output task.

Required workflow:

1. Call and use `C:\Users\Administrator\Desktop\新版skill\BI-skills` as the
   BI/canvas/indicator evidence source for the requested profession.
2. Generate strictly in single-profession mode from the profession named by
   the user. Do not use `tools/prepare_all_profession_validation_output.py` or
   any all-profession batch processor for a single-profession deliverable. Do
   not first generate all profession rows and then filter them. Limit reads and
   row generation to the requested profession's indicator catalog, matching
   BI-skills canvas directory, corresponding `专科质控` DataFactory child
   transform SQL, and matching HDW target table evidence. HDW target table
   evidence must come from the actual BI dependency chain, DF HDW-ETL script
   target, DWS SQL/statistical chain, local HDW metadata, and现场数据库结构；不得把目标表识别限制死为
   `mahp_qctag_*` 结果表，也不得限制为 `_flag` 字段。公共就诊类指标必须解析 DWS
   统计链路实际使用的 HDW 表，不能只按指标名称硬映射到公共就诊表。
3. Use the provided `<XX专业>` indicator catalog as the baseline for
   collaboration with hospital business departments.
4. Validate the HDW-ETL scripts, repair confirmed issues when the local KB,
   ODS/source metadata, DataFactory evidence, and runtime validation provide
   enough evidence, then generate the repaired standard output workbook.
5. The output workbook must support quality-control, medical-affairs, and
   business-department review before implementation.

The standard output must include these content groups:

- Basic information: `专业`, `指标名称`, `政策要求`, `政策计算公式` or the
  equivalent policy calculation explanation.
- Business standard: `业务规范`, `业务计算标准`.
- Calculation standard: `统计口径`, `数据来源系统`, `数据来源明细表`,
  `依赖的数据字典`.
- Data quality information: `是否出数`, `业务系统是否需要改造`.
- Reform information: `业务系统是否需要改造`, `改造类型`, `改造方式`.
  Derive these strictly from business-source availability and HDW_FLAG output:
  if data cannot be obtained from the business-system medical record, assessment
  form, or system function and the HDW_FLAG query has no data, write
  `业务系统是否需要改造=是`; if the business-system source can provide the data and the
  HDW_FLAG query has data, write `业务系统是否需要改造=否`. When `业务系统是否需要改造=是`,
  set `改造类型` from the data source: medical record -> `病历模板`,
  assessment form -> `评估表单`, otherwise `系统功能`; set `改造方式`
  respectively to `增加病历节点：<具体病历节点>`,
  `增加评估表单：<具体评估表单>`, or `增加系统功能：<具体系统功能>`.
  Only write `病历模板` when the actual business source is an EMR/medical-record
  document, medical-record node, or clearly named Chinese 病历 source. Do not infer
  `病历模板` merely because an ODS/HDW table or field name contains English words
  such as `record`, `rec`, or generic business-record terms; ICU, nursing,
  catheter, shift, LIS, surgery-anesthesia, and other operational records should
  be classified as `系统功能` unless the source is explicitly a medical-record form
  or assessment form.
  When `业务系统是否需要改造=否`, write `改造类型=无需改造` and `改造方式=无`.

After the list is generated, the coordination sequence is fixed: first ask
quality-control to review the caliber and reform plan, then use a pipeline mode
to review data and implement system reform. Data-quality improvement suggestions
must be concrete actions such as system reform, template additions, assessment
form additions, or dictionary mapping maintenance, and should be coordinated
with quality-control and medical-affairs.

## Validation Output Standard Template

When producing validation output, repair-result output, or post-repair
validation result workbooks for any profession, first read
`references/validation-output-standard-template/`. Use
`validation_output_standard_template.xlsx` as the workbook template and
`schema.json` as the authoritative sheet/header contract. Also read
`column_content_rules.md` before filling any row; it is the authoritative
contract for precise column content and non-vague status wording.

Mandatory output contract:

- Output exactly one sheet: `校验结果标准输出`.
- Keep the columns in exactly the order defined by `schema.json`.
- The workbook is for hospital quality-control, medical-affairs, clinical, and
  business departments. Prefer Chinese business descriptions in all
  user-facing narrative cells; do not write technical explanations, SQL,
  schema names, English table names, or English field names unless the specific
  column contract explicitly requires them, such as `数据来源明细表`, `HDW表`, or
  `HDW_FLAG字段`.
- Do not output removed or intermediate columns such as `标签需求`, `SQL片段`,
  `ADS结果`, `DWS结果`, `HDW结果`, `协同建议`, `备注`, `Gap标志`, `缺表标志`, or
  `修复状态说明`, `业务筛选条件`.
- Merge any former `标签需求` or `业务筛选条件` content into `业务规范`.
- Generate `业务规范` from the matching profession indicator-catalog records:
  composite/canvas indicator rows directly merge the business rules of their
  formula atomic indicators in formula order and explicitly mark `分子：` and
  `分母：`, while atomic or other non-composite（非复合）indicator rows keep only their own
  rules and must not include `分子` or `分母` wording. Preserve catalog counting
  and exclusion semantics, and do not add other labels in this cell. Do not
  write English table names in `业务规范`; when source-table evidence must be
  referenced, use the Chinese table name or Chinese business object name.
- Sort output rows by the matching profession indicator catalog order.
- Fill `指标类型` directly from the matching profession indicator-catalog row; do
  not infer or rewrite it.
- The `依赖的数据字典` column must contain only concrete Chinese dictionary
  dependency names. Allowed values are `ICD-10诊断字典`, `ICD-9-CM-3手术操作字典`,
  `标准术语字典`, `肿瘤TNM/分期结构化值集`, `医嘱项目/药品治疗规则字典`,
  `检查项目/影像项目规则字典`, `检验项目/分子病理项目规则字典`,
  `病理诊断/病理项目规则字典`, and `住院就诊/出院转归业务字典`. Output one or more of
  these Chinese names only; do not output `DICT_*`, `TAG:*`, English codes,
  source table names, explanations, missing-evidence text, or other wording in
  this cell.
- `数据来源明细表` must be the ODS source tables used in the HDW-ETL script, and
  must display only as `ODS表名(表中文名)`. Prefer the corresponding DataFactory
  `专科质控` child transform SQL for the profession. Do not output
  `数据来源明细字段`. For shared/public HDW tables, first trace the HDW-ETL script
  that generates that HDW table and use its actual ODS source tables; never
  derive the source system or detail table from the HDW table name itself.
- For every composite/canvas indicator, output the composite row first, then
  output the corresponding atomic indicator rows in formula order. For ordinary
  ratio metrics, keep the formula order, but the `指标名称` column must display
  each indicator's original name only and must not add `分子` or `分母` wording.
- In the `统计时间` column, write only the business time field's Chinese meaning,
  such as `出院时间`, `手术开始时间`, or `报告审核时间`. Do not write concrete date
  ranges, start/end dates, or a statistical-period sentence in this column.
- Populate `HDW字段中文注释` from
  `references/hdw-target-table-structure/hdw_target_table_structure.table_index.json`
  by matching `HDW表 + HDW_FLAG字段` to `fields[].column_description`. Do not treat
  an empty database `col_description` as proof that the local knowledge base has
  no Chinese comment.
- Use `ODS缺表提示` as the missing-table column name. Do not output the former
  missing-table column name in standard workbooks.
- Give explicit statuses for `是否出数`, `业务系统是否需要改造`, `改造类型`, and `改造方式`
  on non-composite rows; for composite-indicator rows, keep
  `业务系统是否需要改造`, `改造类型`, and `改造方式` blank. Do not use vague
  placeholders such as `待校验`.
- `业务系统是否需要改造` must be only `是` or `否` on non-composite rows. Do not write
  explanatory text in this cell; put reasons in `建议或不建议原因` or `校验修复结果`.
- For `指标类型=复合指标`, leave `业务系统是否需要改造`, `改造类型`, and `改造方式`
  blank; only atomic/tag rows carry reform judgement.
- For atomic/tag rows with no output, write `改造方式` at the tag granularity:
  identify the specific missing tag and fill `增加<标签中文名>标签结构化记录`; do not
  write broad indicator-level reform wording when only one tag has no data.
- For discharge-count indicators that are confirmed by operation codes and diagnosis
  codes, write `改造方式=确认手术编码和诊断编码`.
- Do not use vague placeholders such as `待确认`, `待补充`, `未知`, `不详`, `无`,
  `N/A`, `--`, blank cells, or `可能需要` as final conclusions. If evidence is
  missing, write the exact missing evidence, affected judgement, and next action
  in the relevant cell.
- Each output row must be actionable for quality-control, medical-affairs, and
  implementation teams: policy basis, business rule, source system/table/field,
  dictionary dependency, missing table prompt, repair status, and reform
  decision must all be explicit.
