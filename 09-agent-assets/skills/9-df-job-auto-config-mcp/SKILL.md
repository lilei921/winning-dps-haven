---
name: df-job-auto-config-mcp
description: 通过 df-96 MCP 工具创建、修复、检查、调试和调度新版 DataFactory（/webui-datafactory/dataIntegrationJob）数据集成作业，替代原有的原生 HTTP API 调用。支持两种方式：单任务修改、排查和调试由 Agent 直接调用 MCP 工具；多表批量建作业走配套 MCP Python 脚本（scripts/mcp_job_runner.py）。不适用于旧版 /webui-datafactory/processdesign 作业。
---

# DataFactory 作业自动配置（MCP 版）

本技能统一通过 `df-96` MCP 工具完成**新版** DataFactory（`/webui-datafactory/dataIntegrationJob`）作业的创建、修复、校验、调试与加入调度。

> **使用边界**
> - **前置必读平台手册**：调用任何 DF MCP 工具前，先读 [08-knowledge/df/mcp/df-mcp-user-guide.md](../../../08-knowledge/df/mcp/df-mcp-user-guide.md)（重点看「常用操作链路」与「注意事项」中的真机避坑规则）；涉及作业导出或模型化 JSON 时同步参考 [08-knowledge/df/configuration-schema.md](../../../08-knowledge/df/configuration-schema.md)。
> - **仅支持新版页面**（`etlType: 0`，`taskType: "DF"`）。如果用户明确要求处理旧版 `/webui-datafactory/processdesign`（`dfDiJob` / `dfScWorkflow` / `SubTransform`），请停止并改用原技能 `6-df-job-auto-config`。
> - **绝不猜参数**：写操作前必须先核对真实工具参数——直接调 MCP 时先用 `ToolSearch` 查 schema，跑脚本时先运行 `python3 scripts/mcp_job_runner.py --inspect-tools`。
> - 完整接口替换清单与实测状态见 [references/api-to-mcp-map.md](references/api-to-mcp-map.md)。

## 选择执行路径

| 使用场景 | 推荐路径 | 原因 |
| --- | --- | --- |
| 修改单个任务、微调 SQL、排查报错、查看作业状态、触发调试看日志 | **路径 A：Agent 直接调 MCP 工具** | 交互快，出错可以直接看日志当场修复。 |
| 一次批量创建/修复多张表（多表 SQL 文件或批量表抽取）、源库表清单很大（>1 MB） | **路径 B：跑 MCP 批量脚本（`scripts/mcp_job_runner.py`）** | 避免大元数据撑爆对话上下文，自动保真 UTF-8 中文、做精确字段映射和结构校验；跑完后可配合 `--debug` 或路径 A 做实机调试。 |

两条路径都只连 `df-96` MCP（自动读取 `.mcp.json`，不打印 Token），不直接发原 `/dataintegration` HTTP 请求。

## 必填输入与默认规则

必填项：
- `orgId`（多机构环境下必须明确，不能只凭主题名猜测机构）
- `topicName`（存在同名子主题时同时提供 `topicParentName`）
- `jobName`
- `sourceDatasource` 与 `sourceSchemaName`
- `targetDatasource` 与 `targetSchemaName`（仅当目标数据源是 `HDW_greenplum` 且用户未填 schema 时，才默认 `public`）
- `targetTables`（明确的目标表列表）
- `inputMode`：
  - 单表抽取默认用 `table`（`TableInput -> TableOutput`）
  - 多表或带映射 SQL 抽取默认用 `script`（`SqlInput -> TableOutput`）
- `script` 模式需提供 UTF-8 映射 SQL 文件，支持 `--- TARGET_TABLE: table_name ---`（同时兼容 `-- 目标表：public.table_name`），只放 `SELECT` 查询。

机构切换规则：
- HTTP 模式下当前机构由 `.mcp.json` 中的 `Accept-system-org` 请求头决定。
- 临时切换机构时，给脚本传 `--org-id <orgId>` 单次覆盖，不要修改共享 `.mcp.json`。
- Agent 直接调 MCP 执行写入前，必须确认当前会话的机构与目标 `orgId` 一致。

---

## 路径 A：Agent 直接调用 MCP 工具（单任务 / 修复 / 调试）

调用任意 `mcp__df-96__*` 工具前，先用 `ToolSearch` 加载实时定义，确认真实入参名和是否需要 `confirmed: true`。

### 第 1 步：查元数据与已有作业（只读）

1. 查主题、产品、数据源：
   - `topic_tree` → 找到目标主题 `topicId`。
   - `datasource_page` → 按名称精确匹配源/目标 `datasourceId`。
   - `product_list` → 不确定 `productId` 时核实（通常为 `"2"`）。
2. 检查目标机构下是否已有同名作业：
   - `job_page(pageIndex=1, pageSize=50, searchKey=<jobName>)` → 同时核对 `jobName`、`orgId` 和 `topicId`。
   - 如果作业已存在：调 `job_getDetail(jobId=...)` 和 `task_getDetails(etlType=0, jobId=...)`，再逐任务调 `task_getTaskDetail(taskId=..., taskType="DF", jobId=...)`：
     - 不存在 → 新建作业；
     - 已有作业但缺子任务或 `stepList` 为空 → **走修复流程**，不重复建同名作业；
     - 已有完整 `stepList`、`hopList` 和映射 → 跳过新建，直接进入调试或调度。
3. 查库表与字段：
   - `meta_getTables(datasourceId=..., schemaName=...)` → 注意大库可能返回 8,000+ 张表（超过 1 MB），大结果先落盘再用脚本按精确表名过滤，保留源库真实大小写。
   - `meta_getColumns` → 拉取按 `position` 排序的字段清单。

### 第 2 步：创建或修复作业空壳（`job_save`）

1. 构造作业对象：`etlType: 0`、`releaseState: "OFFLINE"`，填齐机构、主题、产品、源/目标数据源和 schema。
2. 子任务 `operateType` 规则：
   - 新增任务填 `"ADD"`；
   - 修改已有任务填 `"EDIT"`（填 `"NONE"` 服务端会静默忽略更新，不要填 `"MODIFY"`）；
   - 未改动的兄弟任务原样保留。
3. 调 `job_save` 保存（实时 schema 要求 `confirmed` 时传 `true`）。
4. **保存后立刻回查**：
   - 调 `job_getDetail` + `task_getDetails`；
   - 核实中文 `jobName` 没有变成 `????`；
   - 返回行里 `type` 显示为 `EnteringLake` 不代表失败，以 `taskType == "DF"` 和 `stepList` 非空为准。

### 第 3 步：构造并保存任务图（`task_saveDf`）

1. 优先用 `task_getTaskDetail` 克隆一个同机构已跑通的同形态任务模板（`SqlInput -> TableOutput` 或 `TableInput -> TableOutput`）；没有模板时再查 `task_stepTemplate`。
2. 用 `basic_genId` 为复制出的 step、源表、字段、映射、hop 分配全新 ID。
3. **必须遵守的硬规则**：
   - 目标输出表复用任务原有的 `tableId`，保留原 `createTime`（为空会保存失败）。
   - `stepList[*].operateType` **绝对不能填 `"ADD"`**：`SqlInput.operateType` 为 `null`，`TableOutput.operateType` 为 `"merge"`。
   - 节点默认名称保持 `脚本输入` / `库表输出`（`table` 模式为 `库表输入` / `库表输出`）。
   - **`script` 模式**：
     - UTF-8 SQL 填入 `SqlInput.sqlScript`，脚本源表名和别名保持 `sqlTable`。
     - 提取 SQL 列别名时只找**最外层 `SELECT ... FROM`**（不要被子查询、`OUTER APPLY` 或 `WITH` CTE 截断）。
     - 手工构造 SQL 输出列必须补齐非空默认值：`autoIncrement1: 0`、`isPrimarykey: 0`、`notNull: 0`、`checked: 1`、`columnScale: 0`（漏掉 `autoIncrement1` 会触发数据库非空报错）。
     - 按**精确小写字段名**映射到目标列（或调 `task_generateMapping` 确认全部来源以 `sqlTable.` 开头），未匹配的目标列如实列出，严禁模糊乱连。
   - **`table` 模式**：
     - 完整替换源表 `tableName`、`logicTableName`、`tableAlias`、数据源、schema、字段和映射。
     - 把 `TableInput.whereString` 里的旧模板表名改写成当前源表名，残留旧模板表名视为修复失败。
4. 调 `task_saveDf` 保存，并检查返回体（HTTP 200 里仍可能带 `success: false`）。
5. **保存后立刻回查**：
   - 调 `task_getTaskDetail(taskId=..., taskType="DF", jobId=...)`；
   - **不要依赖 `stepList` 数组顺序**（后端可能返回 `[TableOutput, SqlInput]`），按 `stepType` 和 `hop.fromStepId -> toStepId` 核对方向、字段数、映射数以及中文 SQL 是否完好。

### 第 4 步：真实调试验证（必做）

保存成功或 SQL 预览通过**不等于完成**。每个新建或改动过的任务都必须跑一次真调试：

1. 调试前先用 `monitor_pageTaskInstance`（或 `monitor_lastestTaskInstance`，注意服务端原拼写是 `lastest`）记下已有的旧实例 ID。
2. 确认目标环境与写入模式（调试可能真实写入目标表，未获明确授权严禁在生产环境调试）。
3. 调 `task_testDf`（或 `task_test`）触发调试。
4. 只跟踪**新生成**的实例 ID，轮询直到终态（`SUCCESS` / `FAILURE` / `STOP`）。
5. 用 `task_debugLogs` / `log_getTaskLogs` / `read_job_log` 拉取日志并检查读写行数：
   - 0 行 `SUCCESS` 必须明确标注为**仅执行通过（未验证业务字段）**；
   - 失败时按日志做最小范围修复 → 重保存 → 仅重测受影响任务；缺少业务规则或权限时立即停止并汇报阻塞点，不死循环重试。

### 第 5 步：可选加入调度（MCP）

仅当用户要求加入调度时执行：
1. 默认只加 **`BATCH`（周期）调度**；除非用户明确要求，绝不自动加入 `STREAM` 实时调度。
2. 向已有作业追加子任务时优先调单任务 `job_createSchedule`，新建整作业时可调 `job_batchCreateSchedule`。
3. 必须通过 `job_page` + `task_getDetails` + `schedule_page` / `schedule_getJob` 核验：
   - 父作业 `scheduleState == 1` 且 `scheduleJobs` 非空；
   - 每个本次变更的子任务都有非空的 `scheduleTasks`；
   - 检查调度中心字段不是空壳（主题、周期/cron、工作组有值）。如果 `job_page` 里 `crontab` 为空但 `schedule_getJob` 显示正式调度正常，如实报告为列表同步延迟，不误判失败。

### 第 6 步：可选导出备份

若需要把作业导出为 XLSX 归档到 `05-etl/`，转交 `df-job-export` 技能执行。

---

## 路径 B：MCP 批量脚本（`scripts/mcp_job_runner.py`）

适合一次创建/修复多张表，或表结构返回过大的场景。脚本只依赖 Python 3 标准库。

### 1. 首次连机先查工具参数（纯只读）

```bash
python3 scripts/mcp_job_runner.py --inspect-tools --org-id <orgId>
```

### 2. 先做只读预演（`--dry-run`，不改线上任何配置）

```bash
python3 scripts/mcp_job_runner.py \
  --dry-run \
  --org-id <orgId> \
  --topic-parent-name "5xHIS+WiNEX" \
  --topic-name "输血信息" \
  --job-name "5X-血型鉴定回写检验5.0" \
  --source-datasource "检验50" \
  --source-schema "dbo" \
  --target-datasource "HDW_greenplum" \
  --target-schema "public" \
  --target-table "medtech_lis_report" \
  --target-table "medtech_lis_report_result" \
  --sql-file "/path/to/mapping.sql" \
  --dump-dir "./df-mcp-preview"
```

### 3. 确认预演结果无误后正式执行

去掉 `--dry-run`，按需加上 `--debug`（保存后自动跑 MCP 调试）和 `--schedule`（自动加 `BATCH` 调度）：

```bash
python3 scripts/mcp_job_runner.py \
  --org-id <orgId> \
  --topic-parent-name "5xHIS+WiNEX" \
  --topic-name "输血信息" \
  --job-name "5X-血型鉴定回写检验5.0" \
  --source-datasource "检验50" \
  --source-schema "dbo" \
  --target-datasource "HDW_greenplum" \
  --target-schema "public" \
  --target-table "medtech_lis_report" \
  --target-table "medtech_lis_report_result" \
  --sql-file "/path/to/mapping.sql" \
  --debug \
  --schedule
```

单表模式可传 `--input-mode table` 与 `--source-table-prefix WN_`（或显式 `--source-table <源表名>`）。

---

## 安全护栏与异常处理

- **无关表重复键报错（后端脏状态）**：如果 `job_save` 报类似 `Duplicate key CheckTableVo{tableName='cli_diag_system_mapping', schemaName='ods'}`，而报错表不在本次目标表清单里，属于 DF 后端缓存脏数据，**立刻停止盲目重试**，保留已建作业 ID，汇报冲突表并请管理员清缓存后再查重修复。
- **不猜 Schema**：目标表查不到或 schema 冲突时，直接停下来找用户确认。
- **不静默假成功**：`stepList` 为空不算建完；`success: false` 必须报错；`operateType: "NONE"` 不会更新已有任务；任何日志与报错严禁输出 `.mcp.json` 中的 Token 或密码。
- **生产红线**：未确认目标环境身份及授权前，严禁写入、调试或上线生产作业。

## 完成标准

只有全部满足以下条件才能回报完成：
1. 目标机构和主题下存在精确同名作业，中文名称无乱码，无重复空壳。
2. 每个目标任务通过 `task_getTaskDetail` 回查确认：节点类型正确、连线方向正确、源/目标列数与精确映射数正确（未匹配字段明确列出）、中文 SQL 无乱码（或 `table` 模式 `whereString` 无旧模板表名残留）。
3. 每个新建或改动过的任务都有一次**新触发**的 MCP 调试实例跑到 `SUCCESS`，并汇报读写行数（0 行需标明仅执行通过）。
4. 若要求加调度，父作业 `scheduleState == 1`，每个目标子任务都有 `BATCH` 调度记录，且已通过 `schedule_page` / `schedule_getJob` 核对非空壳。
