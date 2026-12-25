# 流程：调试运行、数据预览与日志验收

> 适用场景：对已保存的 DF / SQL / Shell 任务执行数据预览或调试运行，精确关联本次新运行实例，拉取终态与完整日志，必要时中止实例。<br>
> 会话前提：已取得 `$DF_SESSION`、独立私有目录 `$WORK`；每步检查 CLI 退出码为 `0` 且 `success === true`。

## 前置确认（高风险执行，任一不明确即暂停）
- **副作用评估**：`test-*-task`、`preview-execute` 与 `preview-task-sql` 均可能读取或写入真实业务数据！动手前必须核实数据源、目标表写入模式、过滤条件（如测试用 `whereString: "1 = 0"` 或隔离表）及运行授权。
- **验收预期（Expected）**：提交前先依据业务规则/独立查询定义预期，不以运行结果反推预期。

---

## 步骤 1：获取完整 Task、核实工作组并拍“执行前实例基线”

```shell
# 1a. 查可用工作组（按任务环境确认实际 workerGroup 名称，不硬套样本值）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/01-wg-res.json" -- df-integration get-worker-groups

# 1b. 取最新持久化完整 Task（00-task-summary.json 来自 get-task-details.data[]），剥信封保存 data 为 02-task-detail.json
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/00-task-summary.json" "$WORK/02-detail-res.json" -- df-integration get-task-detail

# 1c. [必做] 拍执行前实例基线：记录当前 data[].id 集合，防止提交后误判历史实例
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-task-detail.json" "$WORK/03-logs-before.json" -- df-integration get-task-logs
```

基于 `$WORK/02-task-detail.json` 生成 `$WORK/04-run-req.json`，将 `workerGroup` 设为步骤 1a 核实后的可用工作组（如为 Shell 调试，确认可执行命令已写入顶层 `taskDetail`）。

---

## 步骤 2（可选，仅 DF 任务）：执行数据预览

> 注意：`preview-execute` 会重新读取持久化 Task 并可能访问真实源库；预览数据按敏感业务数据处理，禁止打印到对话或提交共享 Git。

```shell
# 2a. 提交预览，取响应 05-prev-exec-res.json 中的 data.key 字符串（不是整个 data 对象）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-run-req.json" "$WORK/05-prev-exec-res.json" -- df-integration preview-execute <org-id>

# 2b. 轮询预览结果（Body 必须为 {"key":"<data.key>"}，切勿把 data 对象再包一层 key；每次轮询换新输出文件名）
printf '%s\n' '{"key":"<data.key>"}' > "$WORK/06-prev-poll-req.json"
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/06-prev-poll-req.json" "$WORK/06-prev-poll-01.json" -- df-integration preview
```

- 持续轮询直至 `data.doneState === true`；检查 `data.doneWithNoSuccess === false` 及结果数据（`jobSubmitState: "SUBMITTED"` 不是终态）。

---

## 步骤 3：提交单次调试运行并锁定新实例

按任务类型执行对应命令（**只提交一次；若超时或结果不明严禁重发**，直接查步骤 3b 核实是否产生新实例）：

```shell
# DF 任务：
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/04-run-req.json" "$WORK/07-test-res.json" -- df-integration test-df-task
# SQL 任务：   -- df-integration test-sql-task
# Shell 任务： -- df-integration test-shell-task
```

- **提交成功仅代表任务已入队，绝不代表运行成功**，且响应不保证返回实例 ID。
- **3b. 轮询并按基线差集关联本次新实例**（每次轮询用新输出文件名如 `08-logs-01.json`、`08-logs-02.json`）：

```shell
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/02-task-detail.json" "$WORK/08-logs-01.json" -- df-integration get-task-logs
```

- 对比 `03-logs-before.json` 的 `data[].id` 集合，找出**新增的实例记录**（同时核对任务身份与提交时间，**绝不盲取列表第一条/最新一条**；若无法唯一关联则标记 `BLOCKED`）。
- 跟踪该实例 `state` 直至真实终态：`SUCCESS`、`FAILURE` 或 `KILL`（`SUBMITTED_SUCCESS`、`RUNNING_EXECUTION` 为中间态；完整状态码可查 `get-task-execution-status`）。

---

## 步骤 4：分段读取运行日志（与按需中止）

```shell
# 4a. 分段读取日志（instance-id 保持原始值；下一页 skip = 当前 skip + 上页返回的 data.lineNum）
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" - "$WORK/09-readlog-0.json" -- df-integration read-log <task-instance-id> 0 200
```

- 已终态实例返回 `data.lineNum === 0` 表示读到末尾；运行中实例返回空页不代表已无后续日志；**排队态（`SUBMITTED_SUCCESS`，`startTime`/`logPath` 为 `null`）调用 `read-log` 会返回 `data: null`**，须持续轮询 `get-task-logs` 待实例进入运行或终态后再读。
- 空画布 DF 任务（`stepList: []`）调试终态为 `FAILURE`，日志报错 `java.lang.IllegalArgumentException: connections cannot be empty`。
- 日志可能含连接信息或业务数据，仅提取关键报错/摘要用于诊断，不整段贴入共享文档或 Git。

### 按需中止运行中实例

```shell
# 将 08-logs-*.json 中目标实例单条记录剥信封保存为 10-stop-req.json
node "$DF_API_DIR/scripts/df-call.mjs" "$DF_SESSION" "$WORK/10-stop-req.json" "$WORK/10-stop-res.json" -- df-integration stop-task
```

- 停止请求成功不代表已即时停掉，继续轮询 `get-task-logs` 直到该实例状态变为 `KILL`。

## 验收判定规则
- **L2 运行正确**：已关联本次真实新实例 + 终态为 `SUCCESS` + 日志无异常报错。
- **L3 数据正确**：涉及数据变更时须另外做独立 DB 查询核实条数/粒度/主键/映射；零行成功仅在独立证据确认预期为零行时方可通过。
