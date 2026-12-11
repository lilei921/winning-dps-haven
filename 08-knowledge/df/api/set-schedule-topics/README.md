# 设置调度主题：setScheduleTopics

`POST /dataintegration/api/v1/schedule/setScheduleTopics`；`application/json`；2026-12-11 在组织 `490029692674048` 实测。网关前缀 `http://172.17.1.96:8888`，请求头 `accept-system-org: 490029692674048`、`authorization: <authorization>`。认证信息未保存。

## 入参和调用关系

请求为数组，传入目标调度作业 `id`、`orgId` 和原主题 `topicId="99"`。

[请求](request.json) | [响应](response.json)。需要作业和任务对象的请求来自已有 `getScheduleJob` 或 `getTaskDetails` 的数据；具体完整字段以本次请求为准。

## 返回与边界

HTTP 200、`success=true`、`data="调度任务已归类！"`；[回查](../schedule-session/after-writes.json)主题仍为 `99`。这是实际写入，仅验证原值。

HTTP 200 不等于业务成功。仅验证本次一个组织、一个作业及请求体，其他入参、权限和场景未测试。执行接口可能运行真实任务；保存与更新接口实际写入。
