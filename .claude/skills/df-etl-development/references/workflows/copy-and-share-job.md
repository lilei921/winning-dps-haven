# 流程：作业复制与跨机构共享 / 撤销

> 适用场景：基于存量集成作业复制出独立副本（含连带任务），或将集成作业共享给其他机构 / 撤销共享并回查核实。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 前置确认（任一不明确即暂停）
- 目标 `<org-id>`、源作业名称/ID、操作类型（复制或共享/撤销）及写入授权已明确。
- **隔离提醒**：复制作业配置**不等于隔离目标表**！副本任务默认仍指向原目标数据源与目标表，调试或运行副本前必须修改目标表或增加安全过滤条件。

---

## 路径 A：复制作业（含连带任务）

### 步骤 1：拍“复制前列表基线”并补齐源作业真实 `tasks`

```shell
# 1a. 查源作业列表（同时作为复制前基线，记录已有作业 ID 集合）
printf '%s\n' '{"index":1,"size":50,"searchKey":"<源作业名称>","key":{"shareFlag":-1}}' > "$WORK/01-page-before-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-page-before-req.json" "$WORK/01-page-before-res.json" -- df-integration page-etl-job <org-id>
```

- 剥外层信封，从 `data[]` 取出源作业单条对象保存为 `$WORK/02-src-job.json`。

```shell
# 1b. 若需要连带复制源作业下的任务，必须拉取真实任务列表（空 tasks 样本会产出空任务副本）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-src-job.json" "$WORK/02-src-tasks-res.json" -- df-integration get-task-details
```

- 以 `$WORK/02-src-job.json` 为底稿生成 `$WORK/03-copy-req.json`，将 `tasks` 替换为 `02-src-tasks-res.json -> data`（切勿传外层响应信封）。

### 步骤 2：单次执行复制

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-copy-req.json" "$WORK/04-copy-res.json" -- df-integration copy-job <org-id>
```

- **成功提示不含新作业 ID**；若超时或结果不明，**严禁重发**，直接执行步骤 3 核实是否已生成副本。

### 步骤 3：差集定位新副本 ID 并回查任务列表

```shell
# 3a. 再次分页查询，与 01-page-before-res.json 对比找出新增的副本 Job，剥信封保存为 05-new-job.json
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-page-before-req.json" "$WORK/05-page-after-res.json" -- df-integration page-etl-job <org-id>

# 3b. 回查新副本下的真实任务列表
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/05-new-job.json" "$WORK/06-new-tasks-res.json" -- df-integration get-task-details
```

- **验收标准**：确认拿到新副本的独立 `id`，且 `06-new-tasks-res.json -> data[]` 任务数量与源作业预期一致。

---

## 路径 B：跨机构共享与撤销

### 步骤 1：查询当前共享基线（与可选目标机构确认）

```shell
# 1a. 查当前作业已共享记录（无 Body 传 -；注意记录内 id/jobId/orgId/shareOrgId 返回为 JSON 整数）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/01-shares-before.json" -- df-integration get-job-shares <job-id> <org-id>
```

> 如需核对目标机构 ID，可查 `df-integration get-sys-orgs`（仅用于查平台机构字典，不代表当前账号登录权限）。

### 步骤 2：提交共享或撤销（必须走原生 HTTP 平铺 JSON）

> **关键坑点**：OpenAPI 误将 `saveJobShares` 声明为外层 `{request, userName}` 包装，真机实测实际接收**平铺 `JobShareRequest`**，且提交的 `shareOrgIds` 是**目标完整共享机构列表**（覆盖语义：新增共享需保留已有目标机构，全部撤销传 `[]`）。

- 写入 `$WORK/02-share-req.json`（撤销全部共享时将 `shareOrgIds` 设为 `[]`）：

```json
{
  "jobId": "<job-id>",
  "orgId": "<org-id>",
  "shareOrgIds": ["<target-org-id-1>"]
}
```

- 单次执行（超时禁重发）：

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-share-req.json" "$WORK/03-share-res.json" \
  -- post "/dataintegration/api/v1/job/saveJobShares?orgId=<org-id>"
```

### 步骤 3：回查确认共享状态

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/04-shares-after.json" -- df-integration get-job-shares <job-id> <org-id>
```

- **验收标准**：共享后 `04-shares-after.json -> data[]` 包含目标 `shareOrgId` 记录；撤销全部共享后返回空数组 `[]`。
