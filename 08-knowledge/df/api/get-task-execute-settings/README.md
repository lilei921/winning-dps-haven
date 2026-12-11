# 查询调度任务执行设置：getTaskExecuteSettings

## 接口及实测

- `POST /dataintegration/api/v1/schedule/getTaskExecuteSettings`，请求类型 `application/json`。
- 2026-12-11 在组织 `490029692674048` 下，以调度任务 `542387323211776` 测试：HTTP 200，`success=true`，返回所属调度作业的执行设置对象，包含 9 条调度任务及 9 条关系。
- 接口名称虽为查询，本地源码显示，当前组织为所属组织时可能修复重复 JobRun 记录；现场部署与本地代码版本是否一致未核实。接口响应不证明有无其他副作用。
- [请求](by-id-request.json) | [完整响应](by-id-response.json) | [调用前调度详情](before-response.json) | [调用后调度详情](after-response.json)。

## 调用关系与入参

1. 通过 [pageEtlScheduleJob](../page-schedule-job/README.md) 查询调度作业，使用调度作业 `id` 和 `orgId` 调用 [getScheduleJob](../get-schedule-job/README.md)。
2. 选择响应 `data.scheduleTasks[]` 中的一条，将该调度任务的 `id` 和 `orgId` 传给本接口。示例中的 `id` 是**调度任务 ID**，不是来源集成任务 `taskId`，也不是调度作业 `scheduleJobId`。
3. 本次响应 `data` 为**父调度作业对象**，而不是单条任务对象；通过 `data.scheduleTasks[]` 的 `id` 匹配所选任务。本次返回 9 条任务，所选任务存在其中。

| 请求字段 | 本次值 / 来源 |
|---|---|
| `id` | `"542387323211776"`；`getScheduleJob.data.scheduleTasks[0].id` |
| `orgId` | `"490029692674048"`；对应调度任务所属组织 |

| 请求体 | HTTP / 业务结果 | 报文 |
|---|---|---|
| 仅 `id` | 200 / `success=false`，提示未找到调度任务父级作业信息 | [请求](id-only-request.json)、[响应](id-only-response.json) |
| `id` 和 `orgId` | 200 / `success=true`，返回父调度作业及 9 条任务 | [请求](by-id-request.json)、[响应](by-id-response.json) |

当前请求头为 `Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`。认证值未保存。请求样本仅验证一种组织与任务，不能推断跨组织或全部必填规则。

下面示例会实际访问接口；因其可能修复数据，调用前应确认环境和目标任务。在请求文件目录运行，先设置 `DF_AUTHORIZATION`：

```powershell
# 查询指定调度任务的执行设置。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/schedule/getTaskExecuteSettings' `
  -H 'Content-Type: application/json' `
  -H 'Accept: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@by-id-request.json'
```

## 返回结果

顶层 `success=true`、`errorDetail=null`、`data` 为对象；`appid`、`traceid`、`hostip`、`hostport`、`warnCode`、`warnMsg` 本次均为 `null`，`blockInWarn=false`。错误响应本次 `data=null`；HTTP 200 不等于业务成功。

| 路径 | 本次类型和值 / 说明 |
|---|---|
| `data.id`、`orgId`、`jobId` | string；调度作业 `542387322699776`、组织 `490029692674048`、来源集成作业 `542372807651328` |
| `data.name`、`executionMode`、`scheduleType` | string；作业名称、`BATCH`、`NORMAL` |
| `data.releaseState`、`checkOnline` | `OFFLINE`、`1`；`checkOnline` 具体语义未验证，不表示作业已上线 |
| `data.scheduleTasks` | array，9 条；每项为调度任务设置 |
| `data.children` | array，9 条；本次与 `scheduleTasks` 内容完全相同，其他类型未验证 |
| `data.relations` | array，9 条调度节点关系；含 `preNodeId`、`postNodeId` 等，详见原始响应 |
| `data.scheduleJobs` | array，本次为空；不能推广至其他调度类型 |
| `data.scheduleTasks[].id`、`scheduleJobId`、`taskId` | string；调度任务 ID、调度作业 ID、集成任务 ID |
| `data.scheduleTasks[].name`、`taskType`、`taskExecuteType`、`releaseState` | string；首条为 `surg_anes_exec_record`、`DF`、`BATCH`、`OFFLINE` |
| `data.scheduleTasks[].checkOnline` | number；本次 9 条均为 `0`，不能据此推断该接口标记了目标任务 |
| `data.scheduleTasks[].task` | object；关联集成任务。其详情可通过 [task/getTaskDetail](../get-schedule-task-detail/README.md) 查询 |
| `data.scheduleTasks[].jobRun` | object；本次 9 条均有，首条含 `id`、`orgId`、`jobId`、`taskId`、`lowerBound`、`upperBound`、`startTs`、`endTs`、`mainColumn`、`mainColumnType` 等；业务取值含义未逐项验证 |
| `data.scheduleTasks[].workerGroup`、`failRetryTimes`、`failRetryInterval` | string / number；首条为 `default`、`0`、`1`，其他字段见原始响应 |

## 回查与样本边界

调用前后均通过 `getScheduleJob` 读取同一作业。两个响应中 9 条关系数组顺序不同；按关系 ID 排序后两个完整 JSON 响应一致。此对照仅覆盖该查询接口暴露的数据，**不能证明数据库中没有发生修复或其他副作用**。

仅对一个组织、一个离线 BATCH 调度任务测试上述两种请求；未测试其他任务类型、无效 ID、跨组织、认证失败及多个作业。未执行调度或上线。
