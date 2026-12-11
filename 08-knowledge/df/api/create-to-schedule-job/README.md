# 集成作业生成调度：createToScheduleJob

`POST /dataintegration/api/v1/schedule/createToScheduleJob`；JSON 请求；2026-12-11 在组织 `490029692674048` 测试。该接口实际保存调度及相关数据。

从集成作业列表选择 `id=542372807651328` 的对象，填入对应的 9 条任务，设置 `executionModes=["BATCH"]` 和 `workCluster="1"`，以该完整作业对象作为请求体。请求头包括 `accept-system-org: 490029692674048` 和 `authorization: <authorization>`；认证值未保存。[请求](request.json) | [响应](response.json)。

本次 HTTP 200、`success=true`、`data="成功！"`。此作业原已有 BATCH 调度；[保存前](../schedule-session/continue-before/response.json)与[保存后](../schedule-session/continue-after/response.json)的调度作业均为 `OFFLINE`，9 条任务及 9 条关系的 ID 保持不变；[按名称回查列表](after-list-response.json)只有原有调度 `542387322699776` 一条。具体时间字段和其他内部副作用可能发生变化。

本次未测试未加入调度的作业、空任务、多个执行模式、错误认证或跨机构场景，不能推断新建时行为。HTTP 200 应结合 `success` 判断。
