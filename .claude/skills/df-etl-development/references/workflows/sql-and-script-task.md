# 流程：新建与修改 SQL / Shell / DataX / Procedure Task

> 适用场景：在已有普通作业（`etlType=0`）下新建或修改 SQL、Shell/RemoteShell、DataX、Procedure 类型任务。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 前置确认（任一不明确即暂停）
- 目标 `<org-id>`、所属 `jobId`（所属作业应先经 `page-etl-job` 核实存在）、任务类型、执行数据源、目标 Schema/表名与写入授权已明确。
- 若对应仓库中的独立 SQL 工程资产，**以仓库 SQL 文件为唯一文本维护入口**，先改文件再写入 DF。

---

## 路径 A：新建 SQL Task（高频）

### 步骤 1：核实数据源与表属性
按 [create-job.md](create-job.md) 步骤 1 确认：
- 作业归属 `jobId` 与 `orgId`（字符串）
- `sourceDatasourceId` 与 `targetDatasourceId`（**均须传入**，`etl_task.source_datasource_id` 实测为数据库非空列）
- 执行 SQL 实际目标数据源 `taskSql.datasourceId`、目标 `schemaName` 与有效目标 `tableName`

### 步骤 2：组装最小合法 `TaskSqlDto`（写入 `$WORK/01-save-sql-req.json`）

```json
{
  "orgId": "<org-id>",
  "jobId": "<job-id>",
  "taskName": "<任务名称>",
  "taskType": "SQL",
  "type": "SQL",
  "operateType": "ADD",
  "sourceDatasourceId": "<source-ds-id>",
  "sourceSchemaName": "<source-schema>",
  "targetDatasourceId": "<target-ds-id>",
  "schemaName": "<target-schema>",
  "tableName": "<目标表名>",
  "preSql": [],
  "postSql": [],
  "taskSql": {
    "datasourceId": "<exec-ds-id>",
    "sqlType": 0,
    "displayRows": 100,
    "sqlScript": "<SQL 脚本>"
  }
}
```

#### [写前检查]
- `taskSql.sqlType`：**`0` = 查询 SQL，`1` = 非查询 SQL**（勿猜值）。
- 脚本写在 `taskSql.sqlScript`（顶层 `taskDetail` 不可替代 `taskSql.sqlScript`）。
- `sourceDatasourceId`、`targetDatasourceId`、`tableName` 均已填写且 ID 均为字符串。

### 步骤 3：单次保存并回读验收

```shell
# 3a. 保存 SQL Task（超时或结果不明严禁重发，先执行 3b 回查）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-save-sql-req.json" "$WORK/01-save-sql-res.json" -- df-integration save-task-sql <org-id>

# 3b. 经所属 Job 回查任务列表（02-job.json 为 page-etl-job 剥信封单条对象）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-job.json" "$WORK/02-tasks-res.json" -- df-integration get-task-details

# 3c. 从 02-tasks-res.json -> data[] 取出新任务保存为 03-task-summary.json，回读完整详情
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-task-summary.json" "$WORK/03-task-detail-res.json" -- df-integration get-task-detail
```

- **验收标准**：回读详情的 `jobId`、`orgId`、`taskName`、`taskSql.datasourceId`、`taskSql.sqlType`、`taskSql.sqlScript` 与预期完全一致。需要执行测试转 [debug-and-verify.md](debug-and-verify.md)。

---

## 路径 B：修改已有 SQL / Shell / DataX / Procedure Task

1. 经 `page-etl-job` → `get-task-details` → `get-task-detail` 拉取目标任务完整对象，**剥掉外层信封**保存为 `$WORK/01-task-base.json`。
2. 仅修改目标脚本/配置字段（SQL 改 `taskSql.sqlScript`/`sqlType`/`datasourceId`；Shell 核对 `taskDetail` 与 `taskShell`；DataX 改 `taskDatax`），保留原有 `id`、`jobId`、`orgId` 及未改动属性。
3. 调对应类型保存命令（一次调用，超时禁重发），随后经 `get-task-detail` 回读核对脚本与属性。

---

## 其他非 DF 类型新建差异速查（同路径 A 流程与回读）

公共基础字段同路径 A（均需 `orgId`、`jobId`、`taskName`、`operateType: "ADD"`、`sourceDatasourceId`、`targetDatasourceId`、`schemaName`、有效 `tableName`），仅类型字段与命令不同：

| 类型 | Restish 保存命令 | 特有字段与已实测注意点 |
| --- | --- | --- |
| **SHELL / REMOTESHELL** | `df-integration save-task-shell <org-id>` | `taskType`/`type: "SHELL"`，`taskShell: {"shellScript": "..."}`；**实测调试执行实际消费顶层 `taskDetail` 而非 `taskShell.shellScript`，且首次 `operateType: "ADD"` 新建时后端会将 `taskDetail` 重置为默认占位注释，须先 `get-task-detail` 回读对象再二次 `save-task-shell` 写入真实脚本**。远程 Shell 勾选 `isRemoteShell` 后须经 `sourceDatasourceId` 绑定 SSH 数据源（`taskType` 为 `"REMOTESHELL"`） |
| **DATAX** | `df-integration save-task-datax <org-id>` | `taskType`/`type: "DATAX"`，`taskDatax: {"isCustomize": 1, "customizeJson": "...", "limitSpeedByte": ..., "limitSpeedRecord": ..., "jvmXms": ..., "jvmXmx": ...}`；创建成功不代表可无错运行 |
| **PROCEDURE** | `df-integration save-task-procedure <org-id>` | `taskType`/`type: "PROCEDURE"`，**脚本写入顶层 `taskDetail`（如 `"CALL demo_proc();"`）实测可保存并在前端「设置脚本」框回显**；需有效目标 `tableName` |

## 常见报错速查
- `10001`（`etl_task.source_datasource_id` 非空或缺少目标表名）：补齐 `sourceDatasourceId` 与有效 `tableName`。
- 误用 `tag-sql` 命令编辑常规 SQL/ExecuteScript：普通/ODR 作业实测报不存在，`tag-sql` 仅适用于特定 `tagJob` 体系。
