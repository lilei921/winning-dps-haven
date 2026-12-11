# 修改队列优先级：modifyPriority

## 接口与本次结果

`POST /dataintegration/api/v1/schedule/modifyPriority`，本次参数放在 URL 查询串，无 JSON 请求体。2026-12-11，在 `172.17.1.96:8888`、组织 `490029692674048` 测试。请求头 `accept-system-org: 490029692674048`、`authorization: <authorization>`；凭据未保存。

[请求说明](request.json) | [完整响应](response.json) | [HTTP 状态](http-status.txt)。HTTP 200，但 `success=false`，`errorDetail.code` 和 `message` 为 `非隶属机构，无操作权限`，`data=null`，不能视为成功。

## 入参和调用关系

通过 [pageTaskGroupQueue](../page-task-group-queue/README.md) 按目标作业名称筛选，选取队列记录 ID `542391863111680`，关联任务 `surg_anes_exec_record`、流程实例 `542391854116864`。本次查询参数：`id=542391863111680`、`priority=2`、`orgId=490029692674048`；`priority=2` 为队列当前值。

测试前队列状态 `RELEASE`、`inQueue=0`、优先级 `2`，关联流程 `STOP`；[队列前快照](../schedule-session/queue-before-response.json) | [流程前快照](../schedule-session/process-before-response.json)。测试后[队列](../schedule-session/queue-after-response.json)仍为相同状态、优先级与 `forceStart=0`，关联流程仍为 `STOP`；[调度作业](../schedule-session/job-after-response.json)仍为 `OFFLINE`。这些回查不能证明其他内部数据没有变化。

## 样本边界

本次仅使用一个已释放的队列记录，未验证等待中的队列或业务成功路径。当地代码中控制器的归属校验使用调度任务类型，而下游队列服务将 ID 作为队列 ID；现场实际部署版本和本次权限失败原因尚未确认，不能仅凭错误确定该差异是根因。队列 ID、调度任务 ID 和流程实例 ID 不可混为一谈。
