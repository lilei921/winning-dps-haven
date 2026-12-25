# 流程：新建与修改 DF Task（含从零拼装 `TableInput → TableOutput`）

> 适用场景：新建持久化 DF Task 并从零拼装步骤/连线/映射，或修改已有 DF Task 的步骤配置并核查生成 SQL。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 前置确认（任一不明确即暂停）
- 目标 `<org-id>`、所属 Job、源/目标数据源与 Schema、源表与目标表（及写入模式 `merge`/`update`、过滤条件 `whereString`）已明确，并已获得写入授权。
- **Flink 引擎硬约束**：**源表与目标表 `tableName` 不可同名**（即使设置不同 `tableAlias`，也会在 Flink Catalog 冲突报 `ValidationException: Unknown target column`）。

---

## 路径 A：从零新建并拼装 `TableInput → TableOutput`

### 步骤 1：获取持久化空 DF Task 基线
1. 若任务尚未存在：按 [create-job.md](create-job.md) 或 [update-job.md](update-job.md) 经 `save-job` 传入 `{id: null, operateType: "ADD", taskType: "DF", ...}` 初始化持久化 `taskId`（**不要手造 `taskId`**）。
2. 经 `page-etl-job` → `get-task-details` 取出该 Task 的单条摘要，剥外层信封保存为 `$WORK/01-task-summary.json`。
3. 拉取完整空图基线（初始 `stepList: []`、`hopList: []`）：

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-task-summary.json" "$WORK/02-task-detail-res.json" -- df-integration get-task-detail
```

剥外层信封保存 `data` 为 `$WORK/02-task-base.json`。

### 步骤 2：获取原生步骤模板并分配 3 个雪花 ID

```shell
# 2a. 获取 15 类原生步骤模板（传入 01-task-summary.json）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-task-summary.json" "$WORK/03-templates-res.json" -- df-integration create-step-template

# 2b. 连续申请 3 个字符串雪花 ID：输入步骤 ID、输出步骤 ID、Hop 连线 ID（不猜 ID）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/04-id-in.json" -- df-integration get-id
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/04-id-out.json" -- df-integration get-id
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/04-id-hop.json" -- df-integration get-id
```

从 `03-templates-res.json -> data[]` 分别提取 `stepType === "TableInput"` 与 `stepType === "TableOutput"` 两个模板对象，分别赋值 `id` 为 `<in-step-id>`、`<out-step-id>`，并核对 `orgId`、`jobId`、`taskId` 为当前任务值。

### 步骤 3：刷新源表与目标表元数据（均无持久化副作用）

1. **组装并刷新 `TableInput`**（写入 `$WORK/05-in-step-req.json`）：填好 `stepName`、`datasourceId`、`schemaName`、`tableName`、`tableAlias`、`isMain: 1`、`whereString`（不含 `WHERE` 关键字，如 `"1 = 0"`）、`locations`（**必须为 JSON 字符串**如 `"{\"x\":160,\"y\":160}"`）。

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/05-in-step-req.json" "$WORK/05-in-table-res.json" -- df-integration load-task-table <org-id>
```

将 `05-in-table-res.json -> data` 返回的 `table`、`columns`（以及 `tableId = data.table.id`）写回 `TableInput` 步骤对象。

2. **组装并刷新 `TableOutput`**（写入 `$WORK/06-out-step-req.json`）：填好 `stepName`、`operateType`（必填 `"merge"` 或 `"update"`）、`datasourceId`、`schemaName`、`tableName`（**不可与源表同名**）、`locations`（JSON 字符串如 `"{\"x\":460,\"y\":160}"`）。

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-out-step-req.json" "$WORK/06-out-step-res.json" -- df-integration reload-task-step <org-id>
```

直接使用 `06-out-step-res.json -> data`（已含最新 `table`、`columns`、`mappings` 骨架）作为 `TableOutput` 步骤对象。

### 步骤 4：组装连线与自动映射，并补齐 `sourceTableId`

以 `$WORK/02-task-base.json` 为底稿生成 `$WORK/07-map-req.json`：
- `stepList`: `[<TableInput步骤>, <TableOutput步骤>]`
- `hopList`:
```json
[
  {
    "id": "<hop-id>",
    "orgId": "<org-id>",
    "jobId": "<job-id>",
    "taskId": "<task-id>",
    "fromStepId": "<in-step-id>",
    "toStepId": "<out-step-id>"
  }
]
```

调用自动映射（无持久化副作用）：

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/07-map-req.json" "$WORK/07-map-res.json" -- df-integration generate-mapping
```

取 `07-map-res.json -> data` 保存为 `$WORK/08-save-task-req.json`，并做**强制核查与补齐**：
- 检查 `TableOutput.mappings[]`：确认每条映射的 `sourceType`（`"field"`/`"fun"`）、`sourceStepId`、`sourceColumnName`、`targetTableId`、`targetColumnName` 正确，**尤其检查并补齐 `sourceTableId`（取源 `TableInput.tableId`）**；按业务要求核对主键 `isPrimarykey`、非空列与字段转换。
- 检查所有步骤的 `locations`、`lookup` 保持为**字符串**（不可改对象/布尔）；源表与目标表 `tableName` 不同名。

### 步骤 5：单次保存、回读与生成 SQL 核查

```shell
# 5a. 保存完整 TaskDfDto（超时或结果不明严禁重发，先执行 5b 回读）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/08-save-task-req.json" "$WORK/08-save-task-res.json" -- df-integration save-task-df <org-id>

# 5b. 回读完整配置（传入 01-task-summary.json）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-task-summary.json" "$WORK/09-after-detail-res.json" -- df-integration get-task-detail

# 5c. 剥信封保存 09-after-detail-res.json -> data 为 09-task-actual.json，生成 Flink SQL 核查
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/09-task-actual.json" "$WORK/10-gen-sql-res.json" -- df-integration generate-sql
```

- **验收标准**：按步骤 ID / `stepType`（**不按 `stepList` 数组下标**，返回顺序可能变动，列 ID 可能重建）核对节点、连线、映射与 `whereString`；检查 `10-gen-sql-res.json -> data` 的 Flink SQL 过滤与写入语义安全无误。需要调试试跑转 [debug-and-verify.md](debug-and-verify.md)。

---

## 路径 B：修改已有 DF Task

1. 经 `page-etl-job` → `get-task-details` → `get-task-detail` 拉取完整 `TaskDfDto`，剥外层信封保存为 `$WORK/01-task-base.json`（**不要传调度任务对象或调度任务 ID**）。
2. 若涉及增改表字段，按路径 A 步骤 3 用 `load-task-table` / `reload-task-step` 刷新对应步骤；若为 `ExecuteScript` 节点且对应独立 SQL 工程资产，先改仓库 SQL 文件再同步到 `sqlScript`。
3. 仅修改目标步骤/连线/映射，保留其余未变动节点与字段；核对 `locations`/`lookup` 为字符串且无外层响应信封。
4. 按路径 A 步骤 5 执行单次 `save-task-df <org-id>` → `get-task-detail` 回读核对 → 按需 `generate-sql`。

---

## 路径 C：其他常用 DF 画布步骤编排与预览（`SqlInput` / `TableJoin` / `ExecuteScript` / `NlpInput`）

以下节点均在同一套 `TaskDfDto`（`stepList` + `hopList`）内编排，模板同样来自 `create-step-template`、ID 来自 `get-id`、保存与回读同样走路径 A 步骤 5（字段枚举详见 [../step.md](../step.md)）：

- **`SqlInput → TableOutput`（脚本输入）**：
  1. 在 `SqlInput` 步骤填入 `stepName`、`datasourceId`、`schemaName`、`sqlScript`（参数用 `${paramKey}`）、`tableAlias` 与字符串 `locations`。
  2. **按需预览 SQL 输出列（高风险：会实际执行 SQL，核实只读/副作用后再用）**：将该输入步骤对象保存为 `$WORK/sql-prev-req.json`，调 `node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/sql-prev-req.json" "$WORK/sql-prev-res.json" -- df-integration preview-task-sql <org-id>` 获取输出列元数据。
  3. 用 `reload-task-step` 刷新下游 `TableOutput`，配置 `hopList` 并核对 `mappings` 后 `save-task-df` → `get-task-detail` 回读 → `generate-sql`。
- **`TableJoin`（多表库表合并）**：
  1. 分别对多个 `TableInput`（仅主表设 `isMain: 1`，其余 `0`，分别设不冲突的 `tableAlias`）调用 `load-task-table`。
  2. 在 `TableJoin` 步骤配好 `joins[]`（`joinType` 用 `leftjoin`/`innerjoin`/`rightjoin`/`fulljoin`/`crossjoin`，关联键比较符 `=`/`>`/`<`/`>=`/`<=`/`!=`），并将所有上游 `TableInput` → `TableJoin` → `TableOutput` 的 `hopList` 接齐。
  3. 核查关联基数（防多对多数据翻倍）、非空过滤与输出映射，再 `save-task-df` → 回读 → `generate-sql`。
- **`ExecuteScript`（顺序执行脚本节点）**：
  1. 核实 `datasourceId`、`schemaName` 与 `sqlScript`；若对应仓库独立 SQL 资产，先改 SQL 文件再同步。
  2. `ExecuteScript` 不强制连接 `TableOutput` 或 `mappings`；保持现有上下游连线，保存后经 `get-task-detail` 回读（普通/ODR 作业勿混用 `tag-sql` 控制器）。
- **`NlpInput`（NLP 规则与脚本调试，按需）**：
  1. 可先调只读 `df-integration nlp-test <org-id>`（Body 如 `{"text":"...","rule":{"exclusions":[],"matches":["([0-9]+)"]},"processType":"REGEX"}`）验证正则规则。
  2. 按需调 `df-integration nlp-sql-debug`（传入输入步骤与 SQL，注意执行副作用）核查返回 `data.meta` 与 `data.data`。
