# DF 常见报错模式与分层归因对照表

本表与 `scripts/lib/sanitize-and-parse.mjs` 及 `scripts/lib/df-client.mjs` 中的全部真实分类码 **1:1 严格对齐**。

---

## 1. 作业级与调度层异常

| 分类码 | 典型特征 | 常见根因 | 下一步核查 / 交接动作 |
| --- | --- | --- | --- |
| `JOB_LEVEL_INTERCEPT` | 作业 `state` 为 `STOP` / `FAILURE`，耗时 0~1s；0 子任务或全未启动；`stateHistory` 含 `stop by serial_discard strategy` | 前序实例未结束触发串行抛弃策略、手动中止或调度无上线子任务 | 核对 `blockingInstanceLookup.attempts` 和候选实例时间线。仅凭运行时长无法确认阻塞或卡死 |
| `SUB_PROCESS_FAILURE` | 失败节点为 `taskType = SUB_PROCESS`，且达到 3 层递归上限或子流程无明细任务 | 嵌套子流程内部异常且未能继续展开 | 按 `subProcessPath` 定位对应子流程调度作业，再以 `job` 模式单独排查 |

---

## 2. 任务级业务、数据库与 Flink 引擎异常

| 分类码 | 典型关键词（最底层 `Caused by`） | 常见根因 | 配置快照核对重点（`configEvidence`） |
| --- | --- | --- | --- |
| `DDL_SCHEMA_MISMATCH` | PG/GP `column "<col>" of relation "<table>" does not exist` / `relation "..." does not exist` / `value too long for type`；Oracle `ORA-00904` / `ORA-00942` / `ORA-01722` / `ORA-12899`；MySQL `Unknown column` / `Table '...' doesn't exist` | 目标库未同步建列、列名/表名拼写不一致、字段类型或长度超限 | 查看 `configEvidence.target`、`matchedColumns` / `matchedMappings`；确认需补目标表 DDL，还是交 `df-etl-development` 修改输出映射 |
| `DATA_CONSTRAINT_VIOLATION` | Flink `Column '<col>' is NOT NULL, however, a null value is being written into it`；PG `violates not-null/unique constraint` / `duplicate key`；Oracle `ORA-00001` / `ORA-01400`；MySQL `Duplicate entry` / `cannot be null` | 源端关键字段为空、维表映射函数（如 `basedataorganization(...)`）查无结果返回 `NULL`，或主键去重缺失 | **必看 `configEvidence.matchedMappings`**，区分源字段为空还是 `sourceType: "fun"` 映射函数未命中；修复交 `df-etl-development` |
| `SOURCE_SQL_ERROR` | `SQLServerException` / `附近有语法错误` / `Syntax error` / `Invalid object name`；MySQL `error in your SQL syntax`；Oracle `ORA-00933` / `ORA-00936` / `ORA-00923` / `ORA-00907` | 源端自定义 `SqlInput.script` 混用异构数据库方言（如在 SQL Server 中启用带 `\|\|` 的 Oracle SQL），或 `whereString` 拼接语法错误 | **必看 `configEvidence.matchedSqlSnippets`** 命中的非注释行号及上下文；修复 SQL 交 `df-etl-development` |
| `FLINK_MEMORY_OR_CHECKPOINT` | `OutOfMemoryError` / `Java heap space` / `Metaspace` / `Direct buffer memory` / `Checkpoint expired` / `Checkpoint was declined` / `NoResourceAvailableException` / `TaskManager ... lost` | Flink 作业内存溢出、Checkpoint 超时、网络缓冲或 Slot 不足、TaskManager 心跳失联 | 检查 Flink 集群资源、作业并行度/内存参数及数据倾斜（大表 Join/增量窗口过大） |
| `CONNECTION_OR_TIMEOUT` | `Connection refused` / `timed out` / `SocketTimeout` / `authentication failed` / `permission denied` / `Lock wait timeout` / `Communications link failure` / `ORA-12170` / `ORA-12541` / `ORA-01017` / `Access denied` | 数据源网络抖动、账号密码或权限变更、长事务锁等待超时 | 结合 `historySummary.trendPattern` 区分偶发与持续，先排查数据源连通性与权限（注意反证：若同作业内有同源库成功子任务，禁止臆断源库断连） |
| `CONFIG_EMPTY_OR_INVALID` | `connections cannot be empty` | 任务画布未配置步骤/连线或缺少数据源引用 | 交 `df-etl-development` 核查 `stepList`、`hopList` 与连接配置 |
| `UNKNOWN_TASK_ERROR` | 未落入上述规则的其他任务级 `Exception` / `Error` | 特定 UDF、定制算子或第三方驱动异常 | 直接引用 `causeChainSample` 最底层 `Caused by` 原文定位，不臆测 |

---

## 3. 引擎回传、日志服务与诊断边界态

| 分类码 | 典型特征 | 常见根因 | 处理规则 |
| --- | --- | --- | --- |
| `ENGINE_RESULT_NULL` | `Exception Start ~ End` 仅含 `Error Source: EngineJobResult` 与 `null` | Worker 未捕获到 Flink 详细异常栈（如 `engine/execute` 提交后 `get-token` 轮询抛 `JobSubmitFailedException`） | 直接查看脚本自动回溯的 `precedingEngineContext`（提交到的 `flink-address`、dataengine 节点与耗时） |
| `STREAM_NEVER_STARTED` | 实时流 `streamJobPage` 记录为 `FAILURE`，但 `startTime = null`、`logPath = null` | 实时流任务在提交阶段即失败，或为已下线流作业的历史遗留记录 | 结合 `latestSubmitTime` 核对调度是否已下线，并核查 `configEvidence` 源/目标表 |
| `LOG_SERVICE_UNAVAILABLE` | `readLog` 返回 `view task instance log error: null` | Worker 日志 RPC 服务重启/不可达或日志文件无法读取 | 仅能确认日志读取失败。列出已知 Worker、影响作业数和时长，缺失项标明未知。其他任务独立诊断，不推测 SQL 或源库故障 |
| `LOG_NOT_READY` | `readLog` 返回 `data: null` | 任务处于 `SUBMITTED_SUCCESS` 排队态尚未启动，或日志尚未落盘 | 查任务组队列 `schedule/pageTaskGroupQueue` 与 Worker 负载 |
| `NO_EXCEPTION_MARKER` | 日志非空但全程未出现 `Exception Start/End` 标记 | 非标准 Flink 日志格式（如 Shell/Procedure 任务）或进程被外部强杀 | 直接查看脚本自动抽取的 `autoErrorContext` 关键报错行与 `logTruncated` 状态 |
| `INSPECT_ERROR` | 单任务拉取日志或查子任务时发生 RPC 超时/网络失败（已被脚本容错隔离） | 单次接口调用瞬时超时，不影响同批次其他任务诊断 | 先区分流程与任务查询失败。用 instance 的流程或任务入口交叉核对，不重复相同请求 |
