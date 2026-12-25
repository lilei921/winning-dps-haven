# 流程：作业加入离线调度、上线/下线与异常处理

> 适用场景：将已建好的集成 Job 加入离线调度（BATCH）、回查真实调度 ID，以及对调度作业执行上线、下线或清理重复子任务。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 前置确认（高风险写操作，任一不明确即暂停）
- 已确认目标 `<org-id>`、目标集成 Job、目标执行集群 `workCluster` 及调度操作授权（上线后可能按 Cron 自动触发真实运行）。
- **ID 严禁混用**：集成 `jobId` ≠ 调度作业 `id`；集成 `taskId` ≠ 调度任务 `scheduleTasks[].id`（仅内嵌 `scheduleTasks[].task` 可交给 `get-task-detail`）。

---

## 路径 A：集成作业加入离线调度（防重复子任务）

### 步骤 1：定位集成 Job 并核实集群 ID

```shell
# 1a. 查目标集成 Job（从 data[] 剥信封取出单条对象保存为 01-job-item.json）
printf '%s\n' '{"index":1,"size":20,"searchKey":"<作业名称>","key":{"shareFlag":-1}}' > "$WORK/01-page-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-page-req.json" "$WORK/01-page-res.json" -- df-integration page-etl-job <org-id>

# 1b. 确认该 Job 下已有有效任务（无任务不能创建有效调度）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-job-item.json" "$WORK/01-tasks-res.json" -- df-integration get-task-details

# 1c. 查可用集群 ID（必须取字符串 clusterId，切勿取超安全整数的裸数字 id）
printf '%s\n' '{}' > "$WORK/02-cluster-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-cluster-req.json" "$WORK/02-cluster-res.json" -- df-integration get-df-cluster-managers <org-id>
```

> 按需先调 `check-batch-and-stream`（此时传完整 Job + 真实 `tasks`）确认模式支持。

### 步骤 2：组装并调用 `batch-create-schedule`

写入 `$WORK/03-batch-sched-req.json`：

```json
{
  "executionModes": ["BATCH"],
  "workCluster": "<cluster-id>",
  "jobList": [
    {
      "...": "<01-job-item.json 完整列表对象>",
      "tasks": []
    }
  ]
}
```

#### [红线写前检查]
- **`jobList[].tasks` 必须保持空数组 `[]`**！严禁把步骤 1b 的 `get-task-details` 数据预填进 `jobList[].tasks`，否则服务端会生成 2 条同 `taskId` 的重复 `scheduleTasks`，导致后续 `get-schedule-job` / `delete-schedule-job` 报 `10001: Duplicate key EtlTask`。
- `executionModes` 勿同时传 `["STREAMING", "BATCH"]`（曾触发重复键失败）。

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-batch-sched-req.json" "$WORK/03-batch-sched-res.json" -- df-integration batch-create-schedule <org-id>
```

### 步骤 3：回查新调度作业 ID 与子任务（成功响应不含新 ID）

```shell
# 3a. 分页查调度列表，按名称匹配出新调度作业 ID（<sched-job-id>）
printf '%s\n' '{"index":1,"size":50,"searchKey":"<作业名称>","key":{}}' > "$WORK/04-spage-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-spage-req.json" "$WORK/04-spage-res.json" -- df-integration page-etl-schedule-job <org-id>

# 3b. 用新调度 ID 拉取完整调度详情（确认 scheduleTasks 数量正确且无重复 taskId）
printf '%s\n' '{"id":"<sched-job-id>","orgId":"<org-id>"}' > "$WORK/05-sdetail-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/05-sdetail-req.json" "$WORK/05-sdetail-res.json" -- df-integration get-schedule-job
```

---

## 路径 B：调度作业上线 / 下线

### 上线调度作业（须有明确上线授权并核对 Cron）
1. 按路径 A 步骤 3b 调用 `get-schedule-job`，剥信封保存 `data` 为 `$WORK/06-sched-detail.json`。
2. （可选预检）`node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-sched-detail.json" "$WORK/06-chk-res.json" -- df-integration schedule-check-online`（空数组不保证满足全部上线条件）。
3. 拉取父级上线设置对象：
   `node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-sched-detail.json" "$WORK/07-onlineset-res.json" -- df-integration schedule-job-online-set`
4. 剥信封取 `07-onlineset-res.json -> data` 保存为 `$WORK/08-online-req.json`，**显式将所需上线的子任务 `scheduleTasks[i].checkOnline` 设为 `1`**（全为 `0` 会失败），核对 `crontab` 与执行策略。
5. 单次提交上线并回查：
   `node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/08-online-req.json" "$WORK/08-online-res.json" -- df-integration schedule-online`
6. 再次调用 `get-schedule-job`，核实父作业与目标子任务均为 `ONLINE` 且 Cron 符合预期（`tag-online` 仅作备注标记，不是真实上线）。

### 下线调度作业
1. 调用 `get-schedule-job` 剥信封保存 `data` 为 `$WORK/09-offline-req.json`。
2. 执行 `node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/09-offline-req.json" "$WORK/09-offline-res.json" -- df-integration schedule-job-offline`。
3. 再次调用 `get-schedule-job` 核实父作业与子任务均为 `OFFLINE`（注意：下线后 Cron 配置仍会保留；停止运行中实例不等于下线）。

---

## 路径 C：修改调度配置 / Cron 与单次触发

### 修改调度作业或子任务配置
1. 查齐所需的环境选项（见 `df-etl-development/references/attribute-binding.md`）：租户 `get-tenant-list`（取 `tenantCode`）、偏移 `get-offset-types`、告警组 `get-normal-alert-groups`、任务组 `get-task-groups`、工作组 `get-worker-groups`；调度枚举（`executionType`、`failureStrategy`、`warningType`、`startMode` 等）见 `df-api-service/references/schedule.md`。
2. 如需核对 Cron 表达式语义，可先调用只读翻译：
   ```shell
   printf '%s\n' '{"second":"0","minute":"0","hour":"1","day":"*","month":"*","week":"?","year":"*"}' > "$WORK/10-cron-req.json"
   node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/10-cron-req.json" "$WORK/10-cron-res.json" -- df-integration cron-translate
   ```
   （翻译字符串仅作辅助参考，不证明引擎实际触发时间。）
3. 按路径 A 步骤 3b 调用 `get-schedule-job` 剥信封取完整调度对象（保留 `scheduleTasks` 与 `relations`），仅改目标配置后单次保存（超时禁重发）：
   - 改父级调度作业：`node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/11-save-sched-req.json" "$WORK/11-save-sched-res.json" -- df-integration save-schedule-job <org-id>`
   - 仅改单条调度子任务（传 `scheduleTasks[i]` 完整对象）：`... -- df-integration save-schedule-task <org-id>`
4. 再次调用 `get-schedule-job` 回读核对变更与保留配置（保存后时间字段变化属正常）。

### 单次手动触发执行（`execute-once`，高风险运行操作）
> **前置警惕**：`get-execute-settings` / `get-task-execute-settings` 在源码层面存在可能修复重复 `JobRun` 的写入副作用；`execute-once` 会实际触发调度运行且样本未返回唯一实例 ID，动手前须明确运行授权并拍实例基线。

1. 先按 `df-api-service/references/log.md` 经 `get-job-logs`（**无 Query**，Body 传 `{"index":1,"size":20,"key":{"id":"<sched-job-id>","orgId":"<org-id>"}}`）记录已有流程实例基线。
2. 拉取执行设置对象：
   ```shell
   printf '%s\n' '{"id":"<sched-job-id>","orgId":"<org-id>"}' > "$WORK/12-execset-req.json"
   node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/12-execset-req.json" "$WORK/12-execset-res.json" -- df-integration get-execute-settings <org-id>
   ```
3. 剥信封取 `data` 保存为 `$WORK/13-execonce-req.json`：核实勾选的目标子项（`checkOnline: 1`），并确认 `commandParam`、`extendParams` 为字符串 `"{}"` 后单次提交：
   ```shell
   node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/13-execonce-req.json" "$WORK/13-execonce-res.json" -- df-integration execute-once
   ```
4. 轮询 `get-job-logs`（及对应任务的 `get-task-logs`），对照执行前基线差集追踪新流程/任务实例状态（若无法唯一关联实例，如实报告为 `BLOCKED`）。

---

## 异常处理：清理重复 `taskId` 子任务（`10001: Duplicate key EtlTask`）

若因历史误操作导致 `get-schedule-job` 或 `delete-schedule-job` 报重复键：
1. 调用 `get-schedule-child`（Body 传 `{"id":"<sched-job-id>","orgId":"<org-id>"}`）取得完整子任务列表，找出重复的 `scheduleTasks[]` 对象。
2. 将多余的单条 `scheduleTasks[]` 对象剥信封传给 `delete-schedule-task` 逐条清理。
3. 清理完成后重新执行 `get-schedule-job`（或按需执行 `delete-schedule-job` 删除离线调度作业并经 `page-etl-schedule-job` 回查确认）。
