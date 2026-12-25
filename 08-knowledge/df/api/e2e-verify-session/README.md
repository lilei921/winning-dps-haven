# DF Skill 端到端与多任务实测会话记录（2026-12-17～2026-12-18）

本目录沉淀基于 `df-api-service`（Restish + `df-call.mjs`）与 `df-etl-development` 在 DEV 环境实机验证通过的**跨接口会话证据与脱敏样本**，涵盖新建集成 Job、新建 5 类 Task（`DF`/`DATAX`/`SQL`/`SHELL`/`PROCEDURE`）、从零编排 DF 画布、数据预览、真机调试与分页读日志、离线调度闭环、导出→删除→导入恢复往返等完整场景。单接口契约仍以同级 kebab-case 目录及 `df-api-service/references/` 为准。

- **示例环境**：DEV 网关 `http://192.0.2.96:8888/`，测试机构 `800000000000003`（`demo-org`），目标数据源 `demo_warehouse`（`800000000000000002`，Schema `public`）。
- **样本使用范围**：实测结果来自当时的 DEV 会话。文中的网络地址、机构、数据源和运行对象标识已替换为示例值，跨文件引用保持一致，不可用于现场请求。
- **脱敏说明**：目录内不含任何账号密码、JWT Token、数据源密文或真实患者业务数据；`getTaskLogs` / `readLog` 样本已裁剪全局与机构环境变量参数块（标注 `_redactionNote`）。

---

## 一、实测结果总览

| 序号 | 验证场景 | 日期 | 关键 Restish / API 链路 | 结果 | 核心证据与关键样本 |
| --- | --- | --- | --- | --- | --- |
| 1 | 环境资源实时发现 | 12-17 / 12-18 | `get-topic-tree`、`get-etl-products`、`dfDiDatasource/list`、`get-schemas`、`get-tables`、`get-firm-configs`、`get-sys-configs`、`get-worker-groups`、`get-df-cluster-managers`、`get-tenant-list`、`list-group`、`page-etl-parameter` | **PASS** | 实时查出 265 主题、8 产品、12 数据源、45 GP Schema、1,191 表、98 厂商、48 系统、5 工作组、5 集群、4 租户、8 组函数；复现 Paimon Schema 外层带双引号 |
| 2 | 新建普通作业（`etlType=0`）并回读 | 12-17 / 12-18 | `save-job` → `page-etl-job` → `get-job-detail` → `get-task-details` | **PASS** | `12-17` 新建 `test_skill_e2e_20261217`（`800000000000004`）；`12-18` 新建 `ai_demo_create_job_20261218`（首建 `800000000000016`，重建 `800000000000027`）。样本：[01-save-job-req.json](01-save-job-req.json) \| [01-save-job-resp.json](01-save-job-resp.json) \| [01-page-job-after.json](01-page-job-after.json) \| [02-e2e-create-job-req.json](02-e2e-create-job-req.json) \| [02-e2e-create-job-resp.json](02-e2e-create-job-resp.json) |
| 3 | 新建 `DF` 任务 + 模板发现 + 从零拼画布生成 SQL | 12-17 / 12-18 | `save-job(operateType="ADD", taskType="DF")` → `create-step-template`（15 类模板）→ `get-id` → `load-task-table` → `reload-task-step` → `generate-mapping` → `save-task-df` → `generate-sql` | **PASS** | `12-17` 任务 `e2e_df_zero_write`（`800000000000005`）自动完成 17/17 映射并生成含 `where 1 = 0` 的零写入 Flink SQL；`12-18` 任务 `ai_demo_df_task_1`（`800000000000017` / 重建 `800000000000028`）`create-step-template` 返回全部 15 类步骤模板。样本：[03-df-generate-sql-resp.json](03-df-generate-sql-resp.json) |
| 4 | `DF` 数据预览 | 12-17 | `preview-execute` → `preview`（Body `{"key": data.key}`） | **PASS** | 返回 `doneState: true, doneWithNoSuccess: false`，验证 `previewExecute.data.key` 正确传参。样本：[04-df-preview-poll-req.json](04-df-preview-poll-req.json) \| [04-df-preview-poll-resp.json](04-df-preview-poll-resp.json) |
| 5 | 新建 `DATAX` 任务并回读 | 12-18 | `save-task-datax` → `get-task-detail` | **PASS** | `ai_demo_datax_task_1`（`800000000000019` / 重建 `800000000000031`，表 `public.ae_nursing_ae_fall`），回读 `isCustomize=1`、`jvmXms=1`、`jvmXmx=1`、`limitSpeedByte=1048576`、`limitSpeedRecord=1000` 及 `customizeJson` 一致。样本：[05-save-datax-req.json](05-save-datax-req.json) \| [05-save-datax-detail-resp.json](05-save-datax-detail-resp.json) |
| 6 | 新建 `SQL` 任务并回读 + 常量查询调试 `SUCCESS` | 12-17 / 12-18 | `save-task-sql` → `get-task-detail` → `test-sql-task` → `get-task-logs` → `read-log` | **PASS** | `12-18` `ai_demo_sql_task_1`（`800000000000021` / 重建 `800000000000029`，`sqlType=0`、`displayRows=10`、`sqlScript="SELECT 1 AS demo_ok;"`）；`12-17` `e2e_const_sql`（`800000000000007`）1 秒跑出 **`SUCCESS`**（实例 `800000000000010`）并读回日志。样本：[06-save-sql-req.json](06-save-sql-req.json) \| [06-save-sql-detail-resp.json](06-save-sql-detail-resp.json) \| [09-e2e-save-sql-req.json](09-e2e-save-sql-req.json) \| [09-sql-debug-test-resp.json](09-sql-debug-test-resp.json) |
| 7 | 新建 `SHELL` 任务（首建重置 + 二次保存）并回读 | 12-18 | `save-task-shell(ADD)` → `get-task-detail` → `save-task-shell(更新 taskDetail)` → `get-task-detail` | **PASS** | `ai_demo_shell_task_1`（`800000000000023` / 重建 `800000000000030`，表 `public.ae_nursing_ae_pu`）。**两次实测均复现**：首次 `ADD` 后端重置 `taskDetail` 为默认占位注释，拿回读对象二次保存后落库 `echo ai_demo_shell_ok`。样本：[07-save-shell-add-req.json](07-save-shell-add-req.json) \| [07-save-shell-add-resp.json](07-save-shell-add-resp.json) \| [07-save-shell-update-resp.json](07-save-shell-update-resp.json) |
| 8 | 新建 `PROCEDURE` 任务并回读（页面回显核验） | 12-18 | `save-task-procedure` → `get-task-detail` | **PASS** | `ai_demo_procedure_task_1`（`800000000000025` / 重建 `800000000000032`，表 `public.ae_nursing_ae_pu_inevita`），顶层 `taskDetail="CALL demo_proc();"` 落库且在 DEV 前端「设置脚本」框确认回显。样本：[08-save-procedure-req.json](08-save-procedure-req.json) \| [08-save-procedure-detail-resp.json](08-save-procedure-detail-resp.json) |
| 9 | `DF` 真机调试跑通 `SUCCESS`（含同表名负向对照） | 12-17 | `get-task-logs`（基线）→ `test-df-task` → `get-task-logs`（差集关联） | **PASS** | 同表名（`ae_nursing_ae_burn → ae_nursing_ae_burn`）触发 Flink `ValidationException: Unknown target column`（`800000000000012`, `FAILURE`）；改用异名源表（`ae_main → ae_nursing_ae_burn`, `whereString="1 = 0"`）后 1 秒跑出 **`SUCCESS`**（实例 `800000000000014`）。样本：[10-df-debug-logs-redacted.json](10-df-debug-logs-redacted.json) |
| 10 | 调试实例跟踪与日志分段读取 | 12-17 / 12-18 | `get-task-logs` → `read-log <instanceId> <skip> <limit>`（循环累加 `lineNum`） | **PASS** | • `12-17` SQL 成功实例 `800000000000010` 读回 80 行日志：[09-sql-debug-logs-redacted.json](09-sql-debug-logs-redacted.json) \| [09-sql-debug-readlog-redacted.json](09-sql-debug-readlog-redacted.json)<br>• `12-18` 空画布 DF 实例 `800000000000034`：在 `SUBMITTED_SUCCESS` 期间 `read-log` 返回 `data: null`；进入执行转 `FAILURE`（`11:04:34`）后分页 `skip=0→200→400→600→800→1000` 完整读回 **875 行**（各页 `lineNum=200,200,200,200,75,0`），第 664–665 行精准定位 `java.lang.IllegalArgumentException: connections cannot be empty` |
| 11 | 离线调度闭环（建调度→查详情→删调度） | 12-17 | `batch-create-schedule(tasks: [])` → `page-schedule-job` → `get-schedule-job` → `delete-schedule-job` | **PASS** | 建出离线调度 `800000000000015`（含 `DF`+`SQL` 2 条无重复子任务），`get-schedule-job` 回查正常，`delete-schedule-job` 一次删净后列表剩 `0` 条。样本：[11-schedule-batch-create-req.json](11-schedule-batch-create-req.json) \| [11-schedule-batch-create-resp.json](11-schedule-batch-create-resp.json) \| [11-schedule-page-resp.json](11-schedule-page-resp.json) \| [11-schedule-delete-after-resp.json](11-schedule-delete-after-resp.json) |
| 12 | 导出 → 删除 → 导入升级恢复往返 | 12-17 | `export-job` → `delete-job` → `preLoadExcels`（Multipart）→ `save-upgrade-job` → `page-etl-job` / `get-task-details` | **PASS** | 导出 `68,702 B` 原生 XLSX（ZIP 头 `504b`）→ 删除原作业回查剩 `0` 条 → Multipart 预加载解析成功 → 导入后原作业 `800000000000004` 及 2 条任务（`DF` `800000000000005`、`SQL` `800000000000007`）完整恢复。样本：[12-upgrade-save-resp.json](12-upgrade-save-resp.json) \| [12-upgrade-restored-page-resp.json](12-upgrade-restored-page-resp.json) \| [12-upgrade-restored-tasks-resp.json](12-upgrade-restored-tasks-resp.json) |
| 13 | 清理零残留与脚本自动化测试 | 12-17 | `delete-job` → `page-etl-job` / `page-schedule-job` + `df-auth.mjs logout` + `node --test` | **PASS** | `12-17` 测试作业与调度均清理至 `0` 条：[12-clean-after-jobs-resp.json](12-clean-after-jobs-resp.json)；本地会话已清理；脚本单测与集成测试全通过 |

---

## 二、2026-12-18 重建后的演示作业状态与逐项明细

2026-12-18 首建演示作业 `ai_demo_create_job_20261218`（ID `800000000000016`）在 DEV 侧被外部移除后，同日按 Skill 规范重建为 **`800000000000027`**（`releaseState=OFFLINE`，创建时间 `2026-12-18 10:47:57`），用于前端页面核验，挂接的 5 类任务均已逐条调用 `get-task-detail` 回读确认：

| 任务名称 | `taskType` | 首建 ID（09:xx 样本） | 重建 ID（10:47 现存） | 目标表 | 回读确认要点 |
| --- | --- | --- | --- | --- | --- |
| `ai_demo_df_task_1` | `DF` | `800000000000017` | `800000000000028` | `public.ae_nursing_ae_burn` | 空画布（`stepList: []`）；`create-step-template` 返回 15 个步骤模板；空画布调试实例 `800000000000034` 完整走通日志分页读取 |
| `ai_demo_sql_task_1` | `SQL` | `800000000000021` | `800000000000029` | `public.ae_nursing_ae_conduit` | `taskSql.datasourceId="800000000000000002"`、`sqlType=0`、`displayRows=10`、`sqlScript="SELECT 1 AS demo_ok;"` |
| `ai_demo_shell_task_1` | `SHELL` | `800000000000023` | `800000000000030` | `public.ae_nursing_ae_pu` | 首次 `ADD` 被后端重置为 `############ Please enter the shell script ############`，二次保存后落库 `taskDetail="echo ai_demo_shell_ok"` |
| `ai_demo_datax_task_1` | `DATAX` | `800000000000019` | `800000000000031` | `public.ae_nursing_ae_fall` | `isCustomize=1`、`jvmXms=1`、`jvmXmx=1`、`limitSpeedByte=1048576`、`limitSpeedRecord=1000`、`customizeJson` 为合法 streamreader/streamwriter JSON |
| `ai_demo_procedure_task_1` | `PROCEDURE` | `800000000000025` | `800000000000032` | `public.ae_nursing_ae_pu_inevita` | 顶层 `taskDetail="CALL demo_proc();"`，页面「设置脚本」框确认正确回显 |

### 2026-12-18 空画布 DF 调试与分页读日志记录

- **实例信息**：`id=800000000000034`，`name="ai_demo_df_task_1_DEBUG"`，`workerGroup="default"`，`processInstanceName="DEBUG_ai_demo_create_job_20261218(demo-org)_ai_demo_df_task_1-1-20261218110036408"`。
- **阶段 1（排队等待）**：`11:00:36` 提交后连续 3 次轮询 `get-task-logs` 均为 `state="SUBMITTED_SUCCESS"`，`startTime`/`endTime`/`host`/`logPath` 均为 `null`；此时调用 `read-log 800000000000034 0 200` 返回 `success: true, data: null`。
- **阶段 2（执行结束并完整分页读日志）**：`11:04:34` 进入执行并结束，转为 `state="FAILURE"`，`host="192.0.2.96:6813"`，`logPath="/example/log/6810-6810/logs/20261218/800000000000028_800000000000003/1/800000000000033/800000000000034.log"`。按 `skip = skip + lineNum` 连续分页读取：
  - `skip=0, limit=200` → `lineNum=200`
  - `skip=200, limit=200` → `lineNum=200`
  - `skip=400, limit=200` → `lineNum=200`
  - `skip=600, limit=200` → `lineNum=200`
  - `skip=800, limit=200` → `lineNum=75`
  - `skip=1000, limit=200` → `lineNum=0`（读完，共 875 行）
- **根因定位**（第 664–665 行）：`java.lang.IllegalArgumentException: connections cannot be empty`（与空画布 `stepList=[]` 完全吻合）。

---

## 三、本轮实测确认的关键坑点与行为边界

1. **`preview-execute` 返回对象而非纯字符串**（12-17）：`preview-execute` 响应 `data` 为 `{ "key": "...", ... }`，轮询 `preview` 时 Body 须传 `{"key": previewExecute.data.key}`，不可外包一层。
2. **`save-task-sql` 新建必填 `sourceDatasourceId`**（12-17）：`etl_task.source_datasource_id` 为数据库非空列，漏传报 `10001`。
3. **Flink 同表名冲突约束**（12-17）：`TableInput` 与 `TableOutput` 的 `tableName` 相同时（即使配置不同 `tableAlias`）触发 `ValidationException: Unknown target column`；换用异名源表后 1 秒跑通 `SUCCESS`。
4. **`SHELL` 首次新建会重置 `taskDetail`**（12-18 两次复现）：`save-task-shell` 执行 `operateType="ADD"` 时，后端会忽略入参脚本并将顶层 `taskDetail` 重置为默认占位注释（`############ Please enter the shell script ############`），须拿回读对象再调一次 `save-task-shell` 才能写入可执行脚本。
5. **`PROCEDURE` 脚本落顶层 `taskDetail`**（12-18 实测）：传入顶层 `taskDetail` 即可保存并在前端「设置脚本」框回显。
6. **`SUBMITTED_SUCCESS` 阶段 `read-log` 返回 `data: null`**（12-18 实测）：实例未分配到 Worker 执行前 `startTime`/`logPath` 为 `null`，`read-log` 返回 `data: null` 属正常中间态，需持续轮询 `get-task-logs` 至进入运行态或终态再读日志。
7. **记录已删除时的误导性报错**（12-18 实测）：当 Job/Task 已被删除后，拿旧对象调用 `get-job-detail`、`get-task-details` 或 `get-task-detail` 会返回 `success: false` 且提示 `非隶属机构，无操作权限`，而非“对象不存在”；排查记录是否仍存在须以 `page-etl-job` 列表回查为准。

---

## 四、已知未覆盖边界（供后续按需补测）

- **任务调试成功态**：`DATAX`、`SHELL`、`REMOTESHELL`、`PROCEDURE` 尚未在 DEV 验证可真实跑出 `SUCCESS` 终态（`SHELL` 此前仅验证提交与 `stop-task` 停至 `KILL`）。
- **表单细项与前端专属按钮**：`SQL` 任务 `sqlType=1`（非查询 SQL）及 `preSql`/`preSqls`、`postSql`/`postSqls`、`variables` 的生效结构未实测；`SHELL` 页面「生成perl模板（`dim`/`dws`/`ads`）」与各页「格式化」「选区」「定位还原」「美化布局」无对应 OpenAPI 接口（推测为纯前端功能）。
- **高级步骤与参数写操作**：`NlpInput`、`FlinkScript` 的表单字段及 `TableJoin` / `KafaInputs` / `FlinkRegister` / `FlinkSql` 等组件完整连线编排未做端到端实测；变量管理写接口（`save-etl-parameter` / `update-etl-parameter` / `delete-etl-parameter-by-id`）尚未实测。
- **大数据写入运行**：一键入湖（`etlType=1`）与整库同步（`etlType=2`）仅验证从零新建、回读与 `lakeMetadata/*`，实际写数运行与真实业务 L3 数据验收待按具体业务表开展。
