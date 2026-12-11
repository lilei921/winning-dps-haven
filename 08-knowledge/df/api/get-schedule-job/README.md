# 查询调度作业详情：getScheduleJob

## 接口与调用关系

`POST /schedule/getScheduleJob`，JSON 请求体；2026-12-11 在组织 `490029692674048` 测试。先通过 [pageEtlScheduleJob](../page-schedule-job/README.md) 取得单条调度作业对象，从中取 `id` 和 `orgId`。注意 `id` 为调度作业 ID，`jobId` 是集成作业 ID，不可混用。

请求头使用 `Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048` 和 `authorization: <authorization>`；真实认证值未保存。接口地址的网关前缀为 `http://172.17.1.96:8888/dataintegration/api/v1`。

## 入参及实测

| 请求 | HTTP / 业务结果 | 报文 |
|---|---|---|
| `{"id":"542387322699776"}` | 200 / `success=false`，提示未能获取调度 ID 或组织 ID | [请求](request-id-only.json)、[响应](response-id-only.json) |
| `{"id":"542387322699776","orgId":"490029692674048"}` | 200 / `success=true`，返回目标调度作业 | [请求](request-by-id.json)、[响应](response-by-id.json) |
| 列表返回的完整单条对象 | 200 / `success=true`，返回目标调度作业 | [请求](request-full-row.json)、[响应](response-full-row.json) |

上述两字段组合本次成功；不能仅凭此样本确定所有条件下的最小必需字段或跨组织权限。

## 返回结果

顶层 `success=true`、`errorDetail=null`、`data` 为对象而非数组；失败时本次 `data=null`。调度作业基础字段如下：

| 字段 | 本次类型及说明 |
|---|---|
| `id`、`orgId`、`jobId` | string；调度作业 ID、组织 ID、来源集成作业 ID。本次分别为 `542387322699776`、`490029692674048`、`542372807651328` |
| `name`、`executionMode`、`scheduleType` | string；名称、执行模式 `BATCH`、调度类型 `NORMAL` |
| `releaseState`、`releaseFlag`、`executeState` | string / number；本次 `OFFLINE`、`0`、`0`，标志完整语义未验证 |
| `useCron`、`crontab`、`startTime`、`endTime`、`timezoneId` | number / null / string；本次为 `1`、`null`、起止时间及 `Asia/Shanghai`，不能由此推断执行计划已生效 |
| `executionType`、`failureStrategy`、`warningType` | string；本次为 `SERIAL_DISCARD`、`CONTINUE`、`NONE`，其他枚举未验证 |
| `workerGroup`、`tenantCode`、`environmentCode`、`workCluster`、`workHandler` | string / number；本次为 `default`、`default`、`-1`、`1`、`1` |
| `timeout`、`timeoutFlag`、`timeoutNotifyStrategy` | number / string；本次为 `0`、`CLOSE`、`FAILED` |
| `taskPriority`、`taskGroupId`、`taskGroupPriority` | string / number；本次为 `MEDIUM`、`1`、`1` |
| `scheduleJobs`、`scheduleTasks`、`relations`、`children` | array；不同接口填充情况不同，见各自结果 |
| `total`、`releaseCount`、`successCount` | number；各接口结果可能不同，不要跨接口假定语义和值相同 |
| `shared`、`editable`、`orgName` | boolean / string / null；不同接口返回值不同，判断规则未验证 |
| 其他字段 | 完整字段及类型见对应原始响应；本次大量可选字段为 `null` |

本次详情的关联对象如下：

| 路径 | 类型及本次结果 |
|---|---|
| `data.job` | object；关联集成作业，其 `id=542372807651328`，`tasks=[]` |
| `data.scheduleTasks` | array；9 条调度任务；每项 `id` 为调度任务 ID，`scheduleJobId`、`jobId`、`taskId` 分别关联调度作业、集成作业和集成任务 |
| `data.children` | array；本次 9 条，内容与 `scheduleTasks` 完全相同；不能推广为所有场景均相同 |
| `data.relations` | array；9 条关系，包含 `id`、`scheduleJobId`、`nodeType`、`preNodeId`、`postNodeId`、组织 ID 和条件等；其中一个样本的 `preNodeId="0"`，语义未进一步验证 |
| `data.scheduleJobs`、`parentSchedule` | 空数组、`null`；本次未返回子调度作业或父调度对象 |

首条调度任务 `id=542387323211776`、`taskId=542372910428160`、`taskExecuteType=BATCH`、`releaseState=OFFLINE`。完整字段、配置和关系见[响应](response-by-id.json)。列表的 `total=9`，而详情本次 `total=0`，应分别以对应接口返回为准；不能据此认为详情没有任务。

仅验证一个组织、一个离线 BATCH 调度作业；未测试不存在 ID、跨组织、其他调度类型、错误认证及上线结果。HTTP 200 应结合 `success` 判断。
