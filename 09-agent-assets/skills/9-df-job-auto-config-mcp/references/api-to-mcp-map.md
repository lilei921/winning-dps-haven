# 原 HTTP API 到 `df-96` MCP 工具对照表

本对照表基于：
- 原技能 [6-df-job-auto-config](../../6-df-job-auto-config/SKILL.md) 及其脚本 `scripts/new_page_job_runner.py`；
- **`2026-12-09` 真机 `http://172.17.1.96:8888/dataintegration/mcp` 实测 `tools/list` Schema（144 个注册工具，27 个目标工具全部存在，参见 [df-mcp-user-guide.md](../../../../08-knowledge/df/mcp/df-mcp-user-guide.md)）**及读写/调试/调度实测结果；
- 既有实测技能 [7-df-job-export](../../7-df-job-export/SKILL.md) 与 `.claude/skills/8-df-fullsync-clone/SKILL.md`。

## 1. 完整接口替换清单（已核对真机 `inputSchema`）

| 业务环节 | 原 HTTP API 端点 | 对应 `df-96` MCP 工具 | 真机核实状态 | 真实入参 / 行为记录 |
| --- | --- | --- | --- | --- |
| 鉴权与切机构 | `/portalService/.../login` + `Accept-system-org` | `.mcp.json` 中 `Authorization` + `Accept-system-org` 请求头 | **真机已测通** | 无/失效 Token 时 DF 网关返回 HTTP 200 + `{"success":false,"errorDetail":{"code":"401",...}}`，客户端已拦截报错 |
| 系统机构标识 | `/portalService/portal/login/getHospitalInfo` | 由 `--org-id` 或 `.mcp.json` `Accept-system-org` 提供 | **真机已核实** | 注意：`task_queryOrg` 是查业务医疗机构字典（需 `dbId`+`token`），**不是**系统登录机构列表 |
| 查询数据源 | `/portalService/dfDiDatasource/list` | `datasource_page` / `datasource_getDetail` | **真机已测通** | `{ pageIndex, pageSize, name?, orgId? }`，返回 `content` 列表，含 `datasourceId`、`name`（敏感字段已脱敏） |
| 查询主题树 | `/dataintegration/api/v1/basic/getTopicTree` | `topic_tree` | **真机已测通** | `{ keyWords?, topicType?, orgId? }`，返回数组（每节点含 `id`、`topicName`、`childes`） |
| 查询产品列表 | `/dataintegration/api/v1/basic/getEtlProducts` | `product_list` | Schema 已核实 | `{ query: {...} }`（全局平台数据） |
| 查询表清单 | `/dataintegration/api/v1/basic/getTables` | `meta_getTables` | **真机已测通** | `{ datasourceId, schemaName, orgId? }`，返回数组；客户端按表名精确匹配并保留源库原始大小写 |
| 查询列清单 | `/dataintegration/api/v1/basic/getColumns` | `meta_getColumns` | **真机已测通** | `{ datasourceId, schemaName, tableName, orgId? }`，返回完整列元数据（含 `autoIncrement1`、`columnTypeFlink`、`position`） |
| 申请唯一 ID | `/dataintegration/api/v1/basic/getId` | `basic_genId` | **真机已测通** | `{}`（无入参），直接返回字符串 ID（避免 JS/JSON 大整数精度丢失） |
| 分页查作业 | `/dataintegration/api/v1/job/pageEtlJob` | `job_page` | **真机已测通** | `{ pageIndex, pageSize, searchKey?, orgId? }`，返回 `content` 数组 |
| 查作业详情 | `/dataintegration/api/v1/job/getJobDetails` / `getJobDetail` | `job_getDetail` | **真机已测通** | `{ jobId, orgId? }`，返回完整 `JobDetail` 对象 |
| 保存作业壳 | `/dataintegration/api/v1/job/saveJob` | `job_save` | **真机已测通** | `{ jobJson: "<JSON字符串>", confirmed: true, orgId? }`；更新时必须基于 `job_getDetail` 完整回传，任务 `operateType` 仅接受 `NONE/ADD/EDIT/DELETE` |
| 删除临时/误建作业 | 原手删 | `job_delete` | **真机已测通** | `{ jobId: "<字符串ID>", confirmed: true, orgId? }`，删除作业及关联任务 |
| 查子任务列表 | `/dataintegration/api/v1/task/getTaskDetails` | `task_getDetails` | **真机已测通** | `{ jobId, etlType, orgId? }`（`etlType` 必填，普通 DF 为 `0`） |
| 查任务图详情 | `/dataintegration/api/v1/task/getTaskDetail` | `task_getTaskDetail` | **真机已测通** | `{ taskId, taskType, jobId?, orgId? }`；**实测证实 `stepList` 可能反序返回 `['TableOutput', 'TableInput']`**，校验必须按 `stepType` 与 `hop` 方向 |
| 获取节点模板 | `/dataintegration/api/v1/task/createStepTemplate` | `task_stepTemplate` | Schema 已核实 | `{ taskId, jobId, orgId? }`（只读） |
| 自动生成映射 | `/dataintegration/api/v1/task/generateMapping` | `task_generateMapping` | Schema 已核实 | `{ taskJson: "<JSON字符串>", orgId? }`（只读） |
| 保存 DF 任务图 | `/dataintegration/api/v1/task/saveTaskDf` | `task_saveDf` | **真机已测通** | `{ taskJson: "<JSON字符串>", confirmed: true, orgId? }`；实测写入后可直接由 DF Flink 引擎转换 SQL 并成功执行 |
| 触发任务调试 | 原脚本未自动化 | `task_testDf` / `task_test` | **真机已测通** | `{ taskJson: "<JSON字符串>", confirmed: true, orgId? }`；**注意返回 `data` 是命令 ID，不是 `taskInstanceId`**，轮询须按 `before_ids` 差集匹配新实例 |
| 查调试记录 | 原手工查监控 | `task_debugLogs` | **真机已测通** | `{ taskJson: "<完整TaskDetail JSON>", orgId? }`，秒级返回实例列表（含 `state`：`SUBMITTED_SUCCESS`/`RUNNING_EXECUTION`/`SUCCESS`/`FAILURE`） |
| 查运行实例/日志 | 原手工查监控 | `monitor_pageTaskInstance` / `log_getTaskLogs` / `read_job_log` | `read_job_log` **已测通**，余 Schema 已核实 | `read_job_log({ taskInstanceId: int, skipLineNum, limit })` 返回 `{"lineNum", "message"}`，真实读写行数在 `metrics select-count: X   insert-count: Y` 中；`monitor_pageTaskInstance` 必须带过滤条件避免慢查 |
| 停止调试 | 原未覆盖 | `task_stopDebug` | **真机已测通** | `{ taskJson: "<完整TaskInstance JSON>", confirmed: true, orgId? }`（注意传的是 `TaskInstance` 不是 `TaskDetail`） |
| 单任务加入调度 | `/dataintegration/api/v1/job/createSchedule` | `job_createSchedule` | **真机已测通** | `{ jobJson: "<完整JobDetail JSON>", confirmed: true, orgId? }`，默认建为 `BATCH` + `OFFLINE` |
| 批量加入调度 | `/dataintegration/api/v1/job/batchCreateSchedule` | `job_batchCreateSchedule` | Schema 已核实 | `{ jobIds: ["..."], workCluster: "1", executionModes: ["BATCH"], confirmed: true, orgId? }` |
| 调度列表/详情/保存/删除 | `/dispatchCenterService/...` + 浏览器 | `schedule_page` / `schedule_getJob` / `schedule_saveJob` / `schedule_deleteJob` | **全部真机已测通** | `schedule_page({ pageSet: { index, size, searchKey } })`（**切勿传 `etlJobId` 否则可能挂起**）；`schedule_getJob({ jobDto: { id } })`；`schedule_saveJob({ jobDto, confirmed: true })`；`schedule_deleteJob({ jobDto, confirmed: true })` |
| 导出 XLSX 备份 | 原未集成 | `job_export` | 既有实测 | 交由 `7-df-job-export` 处理大 Base64 落盘 |

## 2. 真机实测踩坑备忘

1. **分页大小 `pageSize` / `size` 严禁超过 100**：2026-12-09 真机实测 `datasource_page` 传 `pageSize=100` 正常，传 `101` 直接抛 `java.lang.reflect.InvocationTargetException`。脚本已默认设为 100 并强制封顶。
2. **`monitor_pageTaskInstance` 不带过滤会慢查，`schedule_page` 传 `etlJobId` 会挂起**：调试轮询优先走秒级返回的 `task_debugLogs`；查调度列表只传 `searchKey` 并在客户端按 `jobId` 精确匹配。
3. **查找模板任务时不要先调 `job_getDetail`**：实测部分存量作业（如 `5X-护理(5.0)`）调 `job_getDetail` 会抛 Java 反射异常，直接拿 `job_page` 里的 `id` 调 `task_getDetails(etlType=0)` 即可。
4. **`read_job_log` 单次按字节截断**：即便传 `limit=2000`，单次可能只返回约 930 行，必须翻页循环读到 `message` 为空或 `lineNum == 0` 才能拿到结尾报错堆栈和 Flink `select-count / insert-count`。
5. **`task_testDf` 返回命令 ID 而非 `taskInstanceId`，`task_stopDebug` 入参是 `TaskInstance` JSON**：调试轮询必须按 `before_ids` 差集锁定新实例。
6. **`task_getTaskDetail` 的 `stepList` 顺序不固定**：真机实测返回 `['TableOutput', 'TableInput']`，必须按 `stepType` 和 `hop.fromStepId -> toStepId` 校验。
7. **写工具全部带 `confirmed: true` 保护**：`job_save`、`job_delete`、`task_saveDf`、`task_testDf`、`task_stopDebug`、`job_createSchedule`、`job_batchCreateSchedule`、`schedule_saveJob`、`schedule_deleteJob` 均要求 `confirmed: true`。
8. **旧版页面不支持**：旧版 `/webui-datafactory/processdesign`（`/dataIntegration/api/v1/dfDiJob/*`）服务端未提供对应 MCP 工具，仍由原 `6-df-job-auto-config` 维护。
