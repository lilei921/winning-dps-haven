# 下线调度任务：scheduleTaskOffline

`POST /dataintegration/api/v1/schedule/scheduleTaskOffline`；JSON 请求；2026-12-11 在组织 `490029692674048` 测试。该接口实际改变调度状态。

使用 `getScheduleJob` 返回的完整调度任务对象作为请求体；其中 `id` 为调度任务 ID，区别于集成任务 `taskId`。[请求](request.json) | [响应](response.json)。请求头包括 `accept-system-org: 490029692674048` 和 `authorization: <authorization>`，未保存认证值。

本次 HTTP 200、`success=true`、`data="成功！"`。请求之前测试作业和任务已经 `OFFLINE`，随后[查询](../schedule-session/continue-after/response.json)仍为 `OFFLINE`；因此只验证了对已下线任务调用的响应，**没有验证在线任务下线的状态转换**。
