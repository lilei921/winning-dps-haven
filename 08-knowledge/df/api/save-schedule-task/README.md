# 保存调度任务：saveScheduleTask

`POST /dataintegration/api/v1/schedule/saveScheduleTask`；`application/json`；2026-12-11 在组织 `490029692674048` 实测。网关前缀 `http://172.17.1.96:8888`，请求头 `accept-system-org: 490029692674048`、`authorization: <authorization>`。认证信息未保存。

## 入参和调用关系

以当前 `getScheduleJob` 返回的一个离线调度任务完整对象作为请求，原值保存。

[请求](request.json) | [响应](response.json)。需要作业和任务对象的请求来自已有 `getScheduleJob` 或 `getTaskDetails` 的数据；具体完整字段以本次请求为准。

## 返回与边界

HTTP 200、`success=true`、`data="成功！"`；回查该任务仍为 `OFFLINE`，更新时间变为 `2026-12-11 15:21:28`。只验证一次已有任务原值保存。

HTTP 200 不等于业务成功。仅验证本次一个组织、一个作业及请求体，其他入参、权限和场景未测试。执行接口可能运行真实任务；保存与更新接口实际写入。
