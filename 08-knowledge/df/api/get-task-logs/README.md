# 查询任务运行记录：getTaskLogs

## 接口与实测结果

- 用途：查询任务的运行实例记录，可用于观察测试任务的执行状态。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/getTaskLogs`
- 请求类型：`application/json`
- 实测时间：2026-12-11 14:01:24（UTC+8）。HTTP 200、`success=true`，`data` 为包含 4 条实例记录的数组。
- [完整请求](request.json) | [完整响应](response.json) | [请求来源：任务详情响应](detail-response.json)。原始响应约 578,185 字节，格式化 JSON 文件保留了完整内容。
- 本接口返回运行实例和参数，不是日志正文。读取日志文本可参考 [testTask 实测中的 readLog 调用](../test-task/README.md#运行状态与日志)。

## 请求头与调用

| 名称 | 本次值 | 说明 |
|---|---|---|
| `Content-Type` | `application/json` | JSON 请求体 |
| `Accept` | `application/json` | 期望 JSON 响应 |
| `accept-system-org` | `490029647110144` | 当前请求组织 |
| `authorization` | `<authorization>` | 认证值，不记录真实凭据 |

在 `request.json` 所在目录执行，先在当前终端设置 `DF_AUTHORIZATION`，并按实际环境替换地址和组织：

```powershell
# 使用任务详情对象查询其运行实例。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/getTaskLogs' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029647110144' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

本次先调用 [getTaskDetail](../get-task-detail/README.md)，将其响应 `data` 对象原样作为请求体，不包含外层响应信封。已核对 [request.json](request.json) 与 [detail-response.json](detail-response.json) 中 `data` 一致。

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`jobId`、`orgId` | string | 任务 `542323724328960`、作业 `542323719725056`、组织 `490029647110144` |
| `taskName`、`taskType`、`type` | string | `inp_settlement-住院结算`、`DF`、`DF` |
| `tableId`、`tableName`、`schemaName` | string | 目标表 ID `542323723378688`、表名 `inp_settlement`、Schema `public` |
| `sourceDatasourceId`、`targetDatasourceId` | string | 源与目标数据源 ID |
| `stepList`、`hopList` | array | 本次任务详情含 9 个步骤和 8 条连接 |
| 其他字段 | 多种 | 任务及步骤的完整字段见[任务详情文档](../get-task-detail/README.md)和实际请求 |

本次只验证完整对象可以查询，尚未验证必填字段或最小请求体。

## 返回结果

### 顶层字段

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `success` | boolean | `true`，查询接口业务成功 |
| `errorDetail` | null | `null`，失败响应未测试 |
| `data` | array | 任务实例数组，本次 4 项 |
| `appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` | null | 本次均为 `null` |
| `blockInWarn` | boolean | `false`；具体含义未验证 |

本次 4 条记录均为 `testFlag=1`、`state=FAILURE`：

| 实例 ID `id` | 开始时间 | 结束时间 |
|---|---|---|
| `542372297412608` | `2026-12-11 13:58:40` | `2026-12-11 13:59:00` |
| `542369667710976` | `2026-12-11 13:47:57` | `2026-12-11 13:48:17` |
| `542333247483904` | `2026-12-11 11:19:40` | `2026-12-11 11:20:02` |
| `542325537648640` | `2026-12-11 10:48:21` | `2026-12-11 10:48:42` |

响应中 `id`、`processInstanceId` 等部分 ID 为 JSON number，而 `etlJobId`、`etlTaskId`、`orgId` 为 string；处理 ID 时应保留原值，避免精度损失。

### 实例字段 `data[]`

| 字段 | 类型（本次） | 本次值 / 说明 |
|---|---|---|
| `id`、`name` | number、string | 实例 ID 和名称；最新实例为 `542372297412608`、`inp_settlement-住院结算_DEBUG` |
| `taskType`、`taskExecuteType` | string | `DF`、`BATCH`；任务类型与执行类型 |
| `processInstanceId`、`processInstanceName` | number、string | 流程实例 ID 和名称 |
| `projectCode`、`taskCode`、`taskDefinitionVersion` | number、string、number | 项目标识、任务编码和定义版本 |
| `state` | string | 运行状态；此次列表均为 `FAILURE`，此前轮询还观察到 `SUBMITTED_SUCCESS`、`RUNNING_EXECUTION` |
| `firstSubmitTime`、`submitTime`、`startTime`、`endTime` | string / null | 首次提交、提交、开始和结束时间；运行中部分时间可为 `null` |
| `host`、`masterHost` | string / null | 工作节点和主节点相关地址；本次 `masterHost` 为 `null` |
| `executePath`、`logPath` | string | 执行路径和日志路径；具体值见完整响应 |
| `retryTimes`、`maxRetryTimes`、`retryInterval` | number | 重试次数、最大次数和间隔；单位和完整规则未验证 |
| `workerGroup`、`environmentCode`、`environmentConfig` | string、number、null | 本次为 `default`、`-1`、`null` |
| `executorId`、`executorName` | number、string | 执行用户 ID 和名称 |
| `etlJobId`、`etlTaskId`、`orgId` | string | 对应作业、任务和组织 ID |
| `testFlag` | number | 本次均为 `1`，测试实例标记；其他取值未验证 |
| `taskComplete`、`subProcess`、`dependTask`、`conditionsTask`、`switchTask`、`blockingTask`、`firstRun`、`dynamic` | boolean | 任务状态或类型相关标志；最新实例 `taskComplete=true`，其余均为 `false` |
| `taskParams` | string | JSON 编码的运行参数字符串，不是直接嵌套对象；结构见下文 |
| `taskGroupPriority`、`taskInstancePriority`、`processInstancePriority` | number / string / null | 任务组、任务实例和流程实例优先级相关字段 |
| `taskGroupId`、`delayTime`、`dryRun` | number | 任务组、延迟及试运行相关字段，具体取值规则未验证 |
| `cpuQuota`、`memoryMax` | number | 资源配额相关字段，本次均为 `-1`，单位和语义未验证 |
| `pid`、`appLink` | number、null | 进程 ID 和应用链接，本次分别为 `0`、`null` |
| `alertFlag`、`flag`、`isCache`、`cacheKey` | string / null | 告警、有效性及缓存相关字段；枚举含义未验证 |
| `processInstance`、`processDefine`、`taskDefine`、`processDefinitionName` | null | 本次均为 `null` |
| `dependency`、`conditionsParameters`、`switchDependency`、`dependentResult`、`conditionResult` | null | 本次均为 `null`，依赖及条件相关字段 |
| `duration`、`varPool` | null | 本次均为 `null` |
| `orgName`、`shareOrgIds`、`shareOrgNames`、`subPorcessInstanceId` | null | 本次均为 `null`；字段名 `subPorcessInstanceId` 按实际响应保留 |

### `taskParams` 字符串

最新实例的 `taskParams` 长约 126,345 个字符，可作为 JSON 再解析一次。本次解析后为对象，包含 `orgId`、`jobId`、`etlTaskId`、`localParams`、`connections`、`steps`、`hops`、`mode`、`limit`、`type`、`clusterId`、`jobRun` 等字段；其中 `steps` 为 3 项、`hops` 为 2 项，属于运行参数结构，不能与请求中的画布步骤数量直接等同。完整原值见 [response.json](response.json)。本次 `connections` 中的 `password` 均为 `null`；运行参数还可能包含环境和连接信息，分享报文时应按实际内容处理。

## 样本边界

本次只查询一个已有 DF 任务，返回的 4 条均为测试失败实例。未测试无记录、其他状态或任务类型、分页、排序规则、最小请求体和失败响应；不能据此推断实例总量上限或默认排序。接口 `success=true` 只表示查询成功，运行结果应查看各实例的 `state`。
