# 调度上线：未勾选任务：scheduleOnline

`POST /dataintegration/api/v1/schedule/scheduleOnline`，请求类型 `application/json`。2026-12-11 在组织 `490029692674048` 实测；网关地址为 `http://172.17.1.96:8888`。此接口实际改变状态或提交执行，本次已获用户授权。

请求头：`Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

## 入参和调用关系

传入 `scheduleJobOnlineSet.data` 的完整对象，9 个任务的 `checkOnline` 均为 `0`。

[完整请求](request.json) | [响应报文](response.json)。

## 实测返回

HTTP 200 但 `success=false`，错误为 `请至少勾选一个子任务信息`；这次没有成功上线。

本次 HTTP 200 但业务失败；HTTP 200 不等于业务成功。其他信封字段与实际值见响应报文。上述结论仅适用于本次数据与请求，未验证必填最小集合、跨组织、认证错误及其他枚举。

## 勾选部分任务

同一接口的另一次请求将调度任务 `542387323211776` 的 `checkOnline` 设为 `1`，其他任务为 `0`。[完整请求](selected-request.json) | [响应报文](selected-response.json)。

HTTP 200、`success=true`、`data="成功！"`；[回查](../schedule-session/after-online.json)显示父调度作业及所选任务为 `ONLINE`，其余 8 条任务为 `OFFLINE`。上线不代表执行已完成。

后续用户停止流程后，查询发现作业仍为 `ONLINE` 且 `crontab=0 0/10 * * * ?`；随后已[下线并回查](../schedule-job-offline/README.md)。用户表示未设置 Cron，具体写入来源未核实。
