# 从调度任务查询集成任务详情

## 调用关系与实测

2026-12-11，在组织 `490029692674048` 下，从 [schedule/getScheduleJob 响应](../get-schedule-job/response-by-id.json)的 `data.scheduleTasks[0]` 取得调度任务及其内嵌 `task` 对象，将该 **`task` 对象**作为 `POST /dataintegration/api/v1/task/getTaskDetail` 的 JSON 请求体。HTTP 200，`success=true`，返回集成任务对象，含 2 条步骤。

| 数据 | 本次 ID / 说明 |
|---|---|
| `scheduleTasks[0].id` | `542387323211776`，调度任务 ID |
| `scheduleTasks[0].scheduleJobId` | `542387322699776`，调度作业 ID |
| `scheduleTasks[0].taskId` | `542372910428160`，关联集成任务 ID |
| `scheduleTasks[0].task.id` | `542372910428160`，与 `taskId` 一致 |
| `getTaskDetail` 响应 `data.id` | `542372910428160`，返回的是集成任务详情，而非调度任务对象 |

[本次完整请求](request-integration-task.json) | [完整响应](response-integration-task.json)。请求头为 `Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；认证值未保存。接口本身的参数、响应结构及其他样本见 [getTaskDetail](../get-task-detail/README.md)。

## 边界

本次仅以一个调度任务内嵌的完整 `task` 对象查询；未验证直接传调度任务对象、仅传 `taskId`、其他任务类型或失败场景。`getTaskExecuteSettings` 用于获取执行设置，本地源码显示在部分条件下可能修复重复 JobRun；它不等同于上述集成任务详情查询；本次实测见 [getTaskExecuteSettings](../get-task-execute-settings/README.md)。
