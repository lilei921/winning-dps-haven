# 调度任务执行参数查询：getExecuteParam

`POST /dataintegration/api/v1/schedule/getExecuteParam`，请求类型 `application/json`。2026-12-11 在组织 `490029692674048` 实测；网关地址为 `http://172.17.1.96:8888`。本次查询使用用户授权的组织 `490029692674048`。

请求头：`Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

## 入参和调用关系

传入调度作业详情 `scheduleTasks[0]` 完整任务对象；`id` 为调度任务 ID，`taskId` 为集成任务 ID。

[完整请求](request.json) | [响应报文](response.json)。

## 实测返回

`data` 是 JSON **字符串**，解析后含 `orgId`、`jobId`、`etlTaskId`、`mode=BATCH`、`connections` 2 项、`steps` 3 项、`hops` 2 项及 `jobRun` 等。响应中两个数据源 `password` 非空，保存报文已替换为 `<redacted>`；其他字段保留，不能视为原始完整响应。

除上述业务失败外，本次 HTTP 200 且 `success=true`、`errorDetail=null`；HTTP 200 不等于业务成功。其他信封字段与实际值见响应报文。上述结论仅适用于本次数据与请求，未验证必填最小集合、跨组织、认证错误及其他枚举。
