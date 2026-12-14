# 运行实例与日志

已实测网关路径前缀：`/dataintegration/api/v1/`。下表 Path 为此前缀下的相对路径，调用时拼成完整 Path。

任务配置 ID、任务实例 ID、流程实例 ID 和队列记录 ID 分别取自实际响应。实例相关数据可能含连接密码或密钥，不分发原始日志。

| Method | Path | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|
| POST | task/getTaskLogs | read | 完整 getTaskDetail.data | data 任务实例数组，含 id、state、运行参数与时间；实例 id 样本为 number，保持原始类型和值 | get-task-logs |
| POST | log/readLog | read | Query taskInstanceId（实例 id）、skipLineNum、limit；无 Body | data 对象，lineNum 为返回行数、message 为日志文本；已结束样本到末尾 lineNum=0 | read-log |

## 实例字段与分页

- getTaskLogs 返回实例 ID、任务关联、状态及时间等实际字段；列表顺序不保证对应本次提交。已观察 SUBMITTED_SUCCESS、RUNNING_EXECUTION、SUCCESS、FAILURE、KILL 等；调度流程另见 [schedule](schedule.md)。未枚举所有状态，不将未识别状态当成终态。专业调用方依据本次任务关联实例。
- 下一偏移 = 当前 skipLineNum + 返回 lineNum；已结束实例的空页可判断当前日志读完，运行中的空页不能证明以后无日志。保留实际状态和错误，HTTP/业务成功与任务最终状态分别判断。

来源记录对应 [README](README.md) 中的实测证据目录；字段定义按目标版本核对内置契约。除明确说明外，不将样本视为最小必填集合或跨版本保证。
