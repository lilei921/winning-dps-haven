# 分页查询任务组队列：pageTaskGroupQueue

`POST /dataintegration/api/v1/schedule/pageTaskGroupQueue`，请求类型 `application/json`。2026-12-11 在组织 `490029692674048` 实测；网关地址为 `http://172.17.1.96:8888`。本次查询使用用户授权的组织 `490029692674048`。

请求头：`Content-Type: application/json`、`Accept: application/json`、`accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

## 入参和调用关系

请求 `index=1`、`size=10`、`key={}`；此接口接收分页对象，不是调度任务对象。

[完整请求](request.json) | [响应报文](response.json)。

## 实测返回

`data` 为数组、本页 10 项，`count=249067`；样本包含其他作业的队列，不能作为目标任务队列。项含 `id`、`taskId`、`taskName`、`groupId`、`priority`、`status`、`inQueue`、`forceStart` 等。

除上述业务失败外，本次 HTTP 200 且 `success=true`、`errorDetail=null`；HTTP 200 不等于业务成功。其他信封字段与实际值见响应报文。上述结论仅适用于本次数据与请求，未验证必填最小集合、跨组织、认证错误及其他枚举。

以 `key.processName` 按目标作业名称筛选，[请求](target-request.json)、[响应](target-response.json)返回 11 条队列记录，来自不同流程实例，不能将它们都认作本次提交产生。
