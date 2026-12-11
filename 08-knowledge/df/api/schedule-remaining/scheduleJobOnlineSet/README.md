# 获取调度作业上线设置：scheduleJobOnlineSet

`POST /dataintegration/api/v1/schedule/scheduleJobOnlineSet`，请求类型 `application/json`。2026-12-11 在组织 `490029692674048` 实测；网关地址为 `http://172.17.1.96:8888`。本次查询使用用户授权的组织 `490029692674048`。

请求头：`Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

## 入参和调用关系

传入完整调度作业详情。

[完整请求](request.json) | [响应报文](response.json)。

## 实测返回

`data` 为父调度作业对象，`id=542387322699776`、`checkOnline=1`、`releaseState=OFFLINE`；`scheduleTasks` 含 9 项，其 `checkOnline` 本次均为 `0`。这是设置数据，不等于已上线。

除上述业务失败外，本次 HTTP 200 且 `success=true`、`errorDetail=null`；HTTP 200 不等于业务成功。其他信封字段与实际值见响应报文。上述结论仅适用于本次数据与请求，未验证必填最小集合、跨组织、认证错误及其他枚举。
