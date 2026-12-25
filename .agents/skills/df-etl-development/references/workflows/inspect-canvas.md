# 流程：查看画布与下钻溯源（集成任务画布 / 调度编排画布）

> 适用场景：纯只读查看 DF 集成任务的步骤画布（节点、连线、过滤条件、字段映射、脚本与生成 SQL），或查看调度编排画布（任务依赖 DAG、定时与策略），用于需求摸底、改前基线核对与指标/数据异常反向溯源。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 路径选择
- **看某个集成作业下任务的步骤图、字段映射、过滤条件或 SQL** → 走「路径 A：集成任务画布」。
- **看调度作业的任务依赖 DAG、定时 Cron、执行策略，或从调度下钻到具体任务画布** → 走「路径 B：调度编排画布」。
- **看标签作业内 `ExecuteScript` 步骤的版本化 SQL** → 先按路径 A 取得 `jobId`/`taskId`/`stepId`，再转 [tag-sql.md](tag-sql.md)。

---

## 路径 A：查看集成任务步骤画布（3~4 步）

### 步骤 1：定位目标集成 Job（必须保留完整单条对象）

```shell
printf '%s\n' '{"index":1,"size":20,"searchKey":"<作业名称>","key":{"shareFlag":-1}}' > "$WORK/01-page-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-page-req.json" "$WORK/01-page-res.json" -- df-integration page-etl-job <org-id>
```

- 从 `01-page-res.json -> data[]` 精确匹配单条目标 Job，**剥掉外层信封**保存为 `$WORK/02-job-item.json`（不能只传 `{"id": ...}`）。

### 步骤 2：拉取作业下全部任务摘要

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-job-item.json" "$WORK/02-tasks-res.json" -- df-integration get-task-details
```

- 从 `02-tasks-res.json -> data[]` 按 `taskName` / `tableName` / `id` 选出目标任务，剥外层信封保存单条任务对象为 `$WORK/03-task-summary.json`。

### 步骤 3：读取完整任务画布（`stepList` + `hopList`）

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-task-summary.json" "$WORK/04-canvas-res.json" -- df-integration get-task-detail
```

剥外层信封取 `04-canvas-res.json -> data` 保存为 `$WORK/04-canvas.json`，按任务类型阅读画布核心结构：
- **DF 任务（`taskType === "DF"`）**：
  - **节点**：`stepList[]`（`id`、`stepName`、`stepType`、`datasourceId`、`schemaName`、`tableName`、`tableAlias`、`whereString`、`sqlScript`、`operateType`、`locations` 字符串）。注意：`stepList` 数组顺序不保证等于执行顺序，**必须按 `hopList` 还原上下游拓扑**。
  - **连线**：`hopList[]`（`fromStepId` → `toStepId` 构成 DAG 有向边）。
  - **关联与映射**：`TableJoin` 看 `joins[]`（`joinType`、关联步骤与条件）；`TableOutput` 看 `mappings[]`（`sourceType`、`sourceStepId`、`sourceColumnName` → `targetColumnName`、`isPrimarykey`、`operateType`）。
- **SQL / Shell / DataX / Procedure 任务**：分别查看 `taskSql`（`datasourceId`/`sqlType`/`sqlScript`）、顶层 `taskDetail` / `taskShell`、`taskDatax`。

### 步骤 4（可选，仅 DF 画布）：预览画布生成的 Flink SQL

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-canvas.json" "$WORK/05-gen-sql-res.json" -- df-integration generate-sql
```

- `05-gen-sql-res.json -> data` 为当前画布生成的 SQL 字符串（只读预览，不执行、不保证运行正确）。

---

## 路径 B：查看调度编排依赖画布（2~3 步）

### 步骤 1：定位调度作业 ID（勿混用集成 `jobId`）

```shell
printf '%s\n' '{"index":1,"size":50,"searchKey":"<调度作业名>","key":{}}' > "$WORK/01-spage-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-spage-req.json" "$WORK/01-spage-res.json" -- df-integration page-etl-schedule-job <org-id>
```

- 从 `01-spage-res.json -> data[]` 取出目标调度作业的字符串 `id`（`<sched-job-id>`）。注意：列表响应里的空 `scheduleTasks`/`relations` 不代表没有子任务。

### 步骤 2：拉取完整调度画布（`scheduleTasks` + `relations`）

```shell
printf '%s\n' '{"id":"<sched-job-id>","orgId":"<org-id>"}' > "$WORK/02-sdetail-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-sdetail-req.json" "$WORK/02-sdetail-res.json" -- df-integration get-schedule-job
```

- **读取调度画布**：`data.scheduleTasks[]`（子任务节点、坐标 `locations`、`releaseState`、工作组/重试/超时配置）+ `data.relations[]`（任务间上下游依赖边）+ 父级 `crontab`/`executionMode`/`executionType`/`failureStrategy`。
- **异常兜底**：若 `get-schedule-job` 报 `10001: Duplicate key EtlTask`，改用 `df-integration get-schedule-child`（相同请求体）读取子项，并按 [schedule-job.md](schedule-job.md) 异常处理清理重复子任务。

### 步骤 3（按需下钻）：从调度画布钻取单个任务的步骤画布或下发参数

- **下钻集成步骤画布**：从 `02-sdetail-res.json -> data.scheduleTasks[i].task` 取出**内嵌的 `task` 对象**（**绝不能传外层 `scheduleTasks[i]` 或调度任务 ID**）保存为 `$WORK/03-embedded-task.json`，再调用路径 A 步骤 3 的 `get-task-detail`。
- **查看引擎实际下发参数（敏感，谨慎使用）**：将单条 `scheduleTasks[i]` 对象传给 `df-integration get-execute-param`；响应 `data` 为含 `connections`/`steps`/`hops`/`jobRun` 的 JSON 字符串，**可能含明文或密文数据库连接密码，严禁打印到对话或提交至 Git**。
