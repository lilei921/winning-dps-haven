# 立即执行一次：executeOnce

`POST /dataintegration/api/v1/schedule/executeOnce`，请求类型 `application/json`。2026-12-11 在组织 `490029692674048` 实测；网关地址为 `http://172.17.1.96:8888`。此接口实际改变状态或提交执行，本次已获用户授权。

请求头：`Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

## 入参和调用关系

使用已选中单个调度任务的执行设置，`commandParam`、`extendParams` 均为字符串 `"{}"`。

[完整请求](request.json) | [响应报文](response.json)。

## 实测返回

HTTP 200、`success=true`、`data="成功！"`，表示提交成功；[关联集成任务运行记录查询](task-logs-response.json)当次返回空数组，尚不能确认运行实例及最终状态。

除上述业务失败外，本次 HTTP 200 且 `success=true`、`errorDetail=null`；HTTP 200 不等于业务成功。其他信封字段与实际值见响应报文。上述结论仅适用于本次数据与请求，未验证必填最小集合、跨组织、认证错误及其他枚举。

后续 [getJobDebugLogs 回查](../schedule-session/latest-processes.json)返回 5 条实例，其中 3 条 `STOP`、2 条 `RUNNING_EXECUTION`；无法仅依据现有信息将每条实例准确对应到某次提交。
