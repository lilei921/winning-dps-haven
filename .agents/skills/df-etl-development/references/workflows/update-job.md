# 流程：修改已有 Job（改备注 / 修改标签作业 / 完整 `save-job` 改属性或追加任务）

> 适用场景：修改存量集成作业的备注、主属性、任务组织，或修改标签作业配置。<br>
> 会话前提：已执行 `DF_SESSION="$(node "$DF_API_DIR/scripts/df-auth.mjs" login)"`，`$WORK` 为本次独立私有目录；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 前置确认与路径分流（任一不明确即暂停）
- 已确认目标 `<org-id>`、目标作业名称/ID、作业类型、本次修改范围与写入授权。
- **路径分流**：
  - **仅改备注** → 走「路径 1：快速改备注（`update-remark-1`）」。
  - **修改标签作业** → 走「路径 2：标签作业更新（`df-integration update`，不走 `save-job`）」。
  - **修改普通 / 一键入湖 / 整库同步 / ODR 主属性或追加任务** → 走「路径 3：完整 `save-job` 路径」。

---

## 路径 1：仅修改备注（快速路径）

1. **先防漂移核对重名后缀**：执行 `restish --rsh-config "$DF_SESSION" --rsh-profile task df-integration --help | grep -i "updateRemark"`，确认 `POST /dataintegration/api/v1/job/updateRemark` 对应 `update-remark-1`（而非 schedule 的 `update-remark`）。
2. **执行更新**：

```shell
printf '%s\n' '{"jobId":"<job-id>","orgId":"<org-id>","remark":"<新备注>"}' > "$WORK/01-remark-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-remark-req.json" "$WORK/01-remark-res.json" -- df-integration update-remark-1 <org-id>
```

3. **回读验收**：用 `page-etl-job` 按作业名回查，确认 `remark` 已生效且其他字段未变。

---

## 路径 2：修改标签作业（`tagJob/update`，仅核对契约，待真机实测）

1. 先经 `page-etl-job` 与 `get-task-details` 查回当前标签作业及已有任务（拿到 `jobId` 与每个已有任务的 `taskId`、`taskName`、`tableName`）。
2. 先核对路由防漂移：`restish --rsh-config "$DF_SESSION" --rsh-profile task df-integration --help | grep -i "tagJob"`，确认 `POST /dataintegration/api/v1/tagJob/update` 对应 `update`。
3. 组装 `$WORK/02-tag-update-req.json`（保留 `jobId`、已有 `tasks[].taskId` 及未变动配置，仅改目标字段）：
```json
{
  "jobId": "<job-id>",
  "jobName": "<标签作业名>",
  "topicId": "<topic-id>",
  "productId": "<product-id>",
  "targetDatasourceId": "<target-ds-id>",
  "targetSchemaName": "<target-schema>",
  "targetTables": ["<目标表名>"],
  "tasks": [
    {
      "taskId": "<已有任务id-新增任务省略>",
      "taskName": "<标签任务名>",
      "tableName": "<目标表名>"
    }
  ],
  "executionModes": ["BATCH"],
  "remark": "<备注>"
}
```
4. 单次提交并双回读（超时或结果不明**严禁重发**，先回读）：
```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-tag-update-req.json" "$WORK/03-tag-update-res.json" -- df-integration update <org-id>
```
5. 按路径 3 步骤 5 经 `page-etl-job` 与 `get-task-details` 回读确认变更及原有任务保留（首次在目标环境执行须核实保留任务与未修改字段行为）。

---

## 路径 3：修改普通 / 一键入湖 / 整库同步 / ODR 主属性或追加任务（`save-job`）

### 步骤 1：定位目标 Job 并剥离响应信封

```shell
printf '%s\n' '{"index":1,"size":20,"searchKey":"<作业名称>","key":{"shareFlag":-1}}' > "$WORK/01-page-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-page-req.json" "$WORK/01-page-res.json" -- df-integration page-etl-job <org-id>
```

- 从 `01-page-res.json` 的 `data[]` 按 `id` 或精确 `jobName` 取出**单条完整 Job 对象**，**剥掉外层响应信封**保存为 `$WORK/02-job-base.json`（保留全部原生字段与字符串 ID）。
- 注意：列表对象中的 `tasks: []` 只是占位，**绝不代表该作业没有任务**。

### 步骤 2：拉取当前真实任务列表（防清空原任务）

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-job-base.json" "$WORK/02-tasks-res.json" -- df-integration get-task-details
```

- 确认 `success === true`；记录 `02-tasks-res.json` 中的 `data` 数组（原任务条数与全部 `taskId` 作为变更基线）。

### 步骤 3：组装候选配置（写入 `$WORK/03-save-req.json`）

以 `$WORK/02-job-base.json` 为底稿生成 `$WORK/03-save-req.json`：
1. **必做替换**：将顶层 `tasks` 替换为步骤 2 的 `02-tasks-res.json -> data` 数组。
2. **局部修改**：仅改动本次目标字段（若改了主题/产品/数据源/Schema，先按 [create-job.md](create-job.md) 步骤 1 实时查真 ID）；其余未涉及字段（含存量旧 `sourceSysId`/`firmId`）原样保留。
3. **如需追加新 DF/入湖/整库任务**：在现有 `tasks` 数组末尾追加一项（不删改已有项）：

```json
{
  "id": null,
  "taskName": "<新任务名>",
  "tableName": "<目标表名>",
  "schemaName": "<schema>",
  "sourceDatasourceId": "<source-ds-id>",
  "targetDatasourceId": "<target-ds-id>",
  "taskType": "DF",
  "operateType": "ADD"
}
```

#### [写前检查]
- 绝不含外层信封字段（`success`/`appid`）；`id` 与 `orgId` 保持原字符串且 `orgId === "<org-id>"`。
- **核心防呆**：若步骤 2 的 `data` 非空，候选请求的 `tasks` 长度必须 `>= 原任务数`，严禁拿列表空 `tasks` 覆盖。

### 步骤 4：单次保存

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-save-req.json" "$WORK/04-save-res.json" -- df-integration save-job <org-id>
```

- **若超时或结果不明：严禁自动重发**，直接执行步骤 5 回读核实是否已生效。

### 步骤 5：双回读验收

```shell
# 5a. 重新分页查回作业，剥信封取同一 id 的单条对象保存为 05-job-after.json
printf '%s\n' '{"index":1,"size":20,"searchKey":"<更新后作业名>","key":{"shareFlag":-1}}' > "$WORK/05-page-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/05-page-req.json" "$WORK/05-page-res.json" -- df-integration page-etl-job <org-id>

# 5b. 用 05-job-after.json 回查真实任务列表
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/05-job-after.json" "$WORK/06-tasks-after.json" -- df-integration get-task-details
```

- **验收通过标准**：本次修改字段已按预期变化；所有未改字段与原有任务 ID 完整保留（追加任务时可见服务端生成的新 `taskId`）；原值保存时 `updateTime` 变化属正常现象。
