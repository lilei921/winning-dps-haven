# 运行实例与日志

已实测网关路径前缀：`/dataintegration/api/v1/`。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体传 `-`）。

任务配置 ID、任务实例 ID、流程实例 ID 和队列记录 ID 分别取自实际响应。实例相关数据可能含连接密码或密钥，不分发原始日志。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | common/getTaskExecutionStatus | `df-integration get-task-execution-status` | read | 无 Query、无 Body（传 `-`） | data 为 3 级分组任务状态枚举树（`100` 运行中 / `200` 成功 / `300` 失败及全部子状态码与中文名） | get-task-execution-status |
| POST | common/getWorkflowExecutionStatus | `df-integration get-workflow-execution-status` | read | 无 Query、无 Body（传 `-`） | data 为 3 级分组流程状态枚举树（`100` 运行中 / `200` 成功 / `300` 失败及全部子状态码与中文名） | get-workflow-execution-status |
| POST | task/getTaskLogs | `df-integration get-task-logs` | read | 完整 getTaskDetail.data（无 Query） | data 任务实例数组，含 id、state、运行参数与时间；实例 id 样本为 number，保持原始类型和值 | get-task-logs |
| POST | log/readLog | `df-integration read-log <task-instance-id> <skip-line-num> <limit>` | read | Query taskInstanceId（实例 id）、skipLineNum、limit；无 Body（传 `-`） | data 对象，lineNum 为返回行数、message 为日志文本；实例处于 `SUBMITTED_SUCCESS` 未开跑时返回 `data: null`，已结束样本到末尾 `lineNum=0` | read-log |
| POST | log/batchJobPage | `df-integration batch-job-page <org-id>` | read | Query orgId；Body PageSet（index、size、key） | data 周期调度监控分页数组、count（96 样本为空） | batch-job-page |
| POST | log/streamJobPage | `df-integration stream-job-page-1 <org-id>` | read | Query orgId；Body PageSet（index、size、key；注意重名后缀 `-1`） | data 实时流调度监控分页数组、count（96 样本为空） | stream-job-page |
| POST | log/getJobLogs | `df-integration get-job-logs` | read | **无 Query**；Body PageSet 且 `key.id` 为调度作业 ID、`key.orgId` 为机构 ID | data 流程实例数组（`ProcessInstance`）；缺 `key.id` 报“入参id信息不存在”；切勿传 `<org-id>` 位置参数以免覆盖 Body | get-job-logs |
| POST | log/getTaskInstances | `df-integration get-task-instances` | read | 契约：无 Query；Body 为 `getJobLogs` 返回的单条 `ProcessInstance` | 仅契约核对，96 当前调度无运行实例故未取到非空响应 | — |
| POST | log/getJobLogDetail | `df-integration get-job-log-detail` | read | 契约：无 Query；Body 为 `getJobLogs` 返回的单条 `ProcessInstance` | 仅契约核对，96 当前调度无运行实例故未取到非空响应 | — |

## 实例字段与分页

- `getTaskLogs` 返回实例 ID、任务关联、状态及时间等实际字段；列表顺序不保证对应本次提交。标准状态码可实时查询 `common/getTaskExecutionStatus` / `common/getWorkflowExecutionStatus`；已观察 `SUBMITTED_SUCCESS`、`RUNNING_EXECUTION`、`SUCCESS`、`FAILURE`、`KILL` 等，调度流程另见 [schedule](schedule.md)。不将未识别状态当成终态，专业调用方依据执行前基线差集关联本次实例。
- `readLog` 下一偏移 = 当前 `skipLineNum` + 返回 `lineNum`；实例处于 `SUBMITTED_SUCCESS`（`startTime`/`logPath` 为 `null`）时 `readLog` 返回 `data: null` 属正常，已结束实例的空页（`lineNum=0`）可判断当前日志读完，运行中的空页不能证明以后无日志。保留实际状态和错误，HTTP/业务成功与任务最终状态分别判断。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
