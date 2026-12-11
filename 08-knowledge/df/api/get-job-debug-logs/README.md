# 查询调度作业调试记录：getJobDebugLogs

`POST /dataintegration/api/v1/schedule/getJobDebugLogs`，请求类型 `application/json`。2026-12-11 在组织 `490029692674048` 实测；网关地址为 `http://172.17.1.96:8888`。本次查询使用用户授权的组织 `490029692674048`。

请求头：`Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

## 入参和调用关系

传入调度作业 `id` 与 `orgId`。

[完整请求](request.json) | [响应报文](response.json)。

## 实测返回

`data=[]`；没有返回调试记录，不证明无其他类型的执行记录。

除上述业务失败外，本次 HTTP 200 且 `success=true`、`errorDetail=null`；HTTP 200 不等于业务成功。其他信封字段与实际值见响应报文。上述结论仅适用于本次数据与请求，未验证必填最小集合、跨组织、认证错误及其他枚举。

执行和调试提交后再次查询见 [回查响应](after-execution-response.json)，返回 5 条：3 条 `STOP`，2 条 `RUNNING_EXECUTION`；其中 STOP 的历史显示串行丢弃策略。不能仅凭此确定每条实例与具体提交的对应关系。

用户随后自行停止作业；[最新回查](../schedule-session/user-stopped-processes.json)显示 5 条实例均为 `STOP`。此前观察到的 `RUNNING_EXECUTION` 是历史快照。
