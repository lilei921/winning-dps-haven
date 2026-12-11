# 查询调度作业子项：getScheduleChild

## 接口与调用关系

`POST /schedule/getScheduleChild`，JSON 请求体；2026-12-11 在组织 `490029692674048` 测试。从 [pageEtlScheduleJob](../page-schedule-job/README.md) 的单条作业对象取调度作业 `id` 和 `orgId`；该 `id` 不等于来源集成作业 `jobId`。

请求头使用 `Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048` 和 `authorization: <authorization>`；真实认证值未保存。接口地址的网关前缀为 `http://172.17.1.96:8888/dataintegration/api/v1`。

## 入参与返回

| 请求体 | 本次结果 | 报文 |
|---|---|---|
| `{"id":"542387322699776","orgId":"490029692674048"}` | HTTP 200，`success=true`，返回调度作业和 9 条任务 | [请求](request-by-id.json)、[响应](response-by-id.json) |
| 调度列表中的完整单条对象 | HTTP 200，`success=true`，返回调度作业和 9 条任务 | [请求](request-full-row.json)、[响应](response-full-row.json) |

返回顶层 `data` 是对象，包含 `scheduleTasks`、`children` 各 9 项及 `relations` 9 项；子任务 ID 与关联字段的含义见 [getScheduleJob](../get-schedule-job/README.md)。完整返回字段与值见原始报文；本次 `scheduleJobs=[]`，不能推广为其他调度类型无子作业。

使用完整列表对象请求时，本接口保留的 `orgName=2604-5x`、`editable=true`、`total=9`，与 `getScheduleJob` 本次返回的 `null`、`false`、`0` 不同；不能假设两个接口的同名字段等价。未验证这些值的生成规则或在其他请求体下是否相同。

仅测试一个组织及一个离线 BATCH 调度作业，未测试缺参、无效 ID、跨组织、其他类型或错误响应。HTTP 200 应结合 `success` 判断。
