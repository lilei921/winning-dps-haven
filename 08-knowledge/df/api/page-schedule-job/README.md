# 分页查询调度作业：pageEtlScheduleJob

## 接口与结果

`POST /schedule/pageEtlScheduleJob`，JSON 请求体；2026-12-11，组织 `490029692674048`。按作业全名查询返回 HTTP 200、`success=true`、`count=1` 和一条 `data`；空对象返回 `count=132`、本页 10 条。`count` 与分页、过滤结合的完整规则未做边界验证。

请求头使用 `Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048` 和 `authorization: <authorization>`；真实认证值未保存。接口地址的网关前缀为 `http://172.17.1.96:8888/dataintegration/api/v1`。

## 入参和对照

| 字段 | 本次值及说明 |
|---|---|
| `index` | number，`1`；请求页码 |
| `size` | number，`15`；请求页大小 |
| `searchKey` | string，作业名称 `5X-手术麻醉执行记录_副本_202612111400` |
| `key` | object，`{}`；其他过滤项未验证 |

[按名称请求](request-by-name.json) | [响应](response-by-name.json) | [空对象请求](request-empty-object.json) | [响应](response-empty-object.json)。空对象结果为本次观察，不据此定义默认分页契约；字段是否必填、模糊匹配规则、跨组织和空结果未验证。

## 返回和调用关系

顶层 `data` 是调度作业数组，`count` 本次为 `1`，`success=true`、`errorDetail=null`；完整信封见原始响应。选择 `data[0]` 后，其 `id` 是**调度作业 ID**，`jobId` 是来源集成作业 ID。将调度作业 `id` 和 `orgId` 传入 [getScheduleJob](../get-schedule-job/README.md) 或 [getScheduleChild](../get-schedule-child/README.md)，本次都成功返回 9 条调度任务。

列表本次 `scheduleTasks=[]`、`relations=[]`、`children=[]`，但 `total=9`；详情查询实际返回 9 条任务，不能用空数组断言没有任务。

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

仅测试一个组织、上述两种查询请求；HTTP 200 应结合 `success` 判断。调度作业和任务均处于离线状态，未测试上线和执行。
