# 流程：历史运行监控与报错日志排查

> **优先使用 [df-log-diagnosis](../../../df-log-diagnosis/SKILL.md)**。先确认目标机构，再按范围选择巡检、单作业或实例诊断。下文仅供核对底层接口，沿用同一机构、只读边界和脱敏要求。
>
> 适用场景：排查**已调度运行或历史运行**的周期作业、实时流作业及单任务失败原因（只读诊断）。<br>
> 分工说明：如果你正在**主动提交单任务调试并验数**，请走 [debug-and-verify.md](debug-and-verify.md)；本流程用于排查线上/历史运行状态与日志。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。**日志与实例参数可能含连接信息或业务数据，禁止整段贴入对话或提交共享 Git**。

---

## 步骤 1：先定位目标对象并拉取监控 / 流程实例列表

### 入口 A：从周期 / 实时流监控分页筛选调度作业

```shell
printf '%s\n' '{"index":1,"size":20,"searchKey":"<作业名称>","key":{}}' > "$WORK/01-mon-req.json"

# 周期调度监控分页：
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-mon-req.json" "$WORK/01-batch-mon.json" -- df-integration batch-job-page <org-id>

# 实时流调度监控分页（注意重名后缀 -1，先用 df-integration --help | grep -i streamJobPage 确认路由）：
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/01-mon-req.json" "$WORK/01-stream-mon.json" -- df-integration stream-job-page-1 <org-id>
```

### 入口 B：已知调度作业 ID，直接查历史流程实例（`ProcessInstance`）

> **关键坑点**：`get-job-logs` **无 Query 参数**（切勿在命令末尾传 `<org-id>`），`key.id` 必须是**调度作业 ID**（不是集成 `jobId`），缺 `key.id` 会报“入参id信息不存在”。

```shell
printf '%s\n' '{"index":1,"size":20,"key":{"id":"<sched-job-id>","orgId":"<org-id>"}}' > "$WORK/02-jlogs-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-jlogs-req.json" "$WORK/02-jlogs-res.json" -- df-integration get-job-logs
```

> 若排查的是调度调试日志，另可查 `df-integration get-job-debug-logs`（Body 传 `{"id":"<sched-job-id>","orgId":"<org-id>"}`）。

---

## 步骤 2：定位目标任务运行实例 ID（两条路径）

### 路径 2A：从流程实例下钻子任务实例（契约已核对，待有运行实例环境实测）
从 `02-jlogs-res.json -> data[]` 取出单条 `ProcessInstance` 对象剥信封保存为 `$WORK/03-proc-inst.json`：

```shell
# 查该流程实例下的全部任务实例（取目标任务实例 id）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-proc-inst.json" "$WORK/03-tinsts-res.json" -- df-integration get-task-instances

# 可选：查流程日志详情
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-proc-inst.json" "$WORK/03-jlog-detail.json" -- df-integration get-job-log-detail
```

### 路径 2B：直接按集成 Task 查该任务全部历史运行实例（已实测）
按 [inspect-canvas.md](inspect-canvas.md) 取得 `get-task-detail -> data` 保存为 `$WORK/03-task-detail.json`：

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/03-task-detail.json" "$WORK/03-tlogs-res.json" -- df-integration get-task-logs
```

- 从 `data[]` 按运行时间、`state` 找到目标失败/异常实例，记下其原始 `id`（`<task-instance-id>`，样本为 number，保持原始值）。
- 如遇不认识的状态码，实时查询平台标准状态枚举树（无 Body 传 `-`）：
  - 任务状态：`df-integration get-task-execution-status`（`100` 运行中 / `200` 成功 / `300` 失败及子状态）
  - 流程状态：`df-integration get-workflow-execution-status`

---

## 步骤 3：分段读取运行日志并定位根因

```shell
# skip 从 0 开始，每次取 200 行；下一页 skip = 当前 skip + 上页返回的 data.lineNum
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/04-readlog-0.json" -- df-integration read-log <task-instance-id> 0 200
```

- **读取边界**：
  - 实例仍处排队态（`SUBMITTED_SUCCESS`，`startTime`/`logPath` 为 `null`）时，`read-log` 返回 `data: null`，属正常现象。
  - 已结束实例（`SUCCESS`/`FAILURE`/`KILL`）读到 `data.lineNum === 0` 表示已到末尾；运行中返回 `0` 行不代表后续无新日志。
- **排障归因顺序**：结合 [inspect-canvas.md](inspect-canvas.md) 核查画布配置与真实报错栈，按链路定位断点：配置/语法错误 → 连接/权限 → 源端无数据/上游未同步 → 关联键或过滤条件 → 字段类型/主键冲突 → 目标写入。
