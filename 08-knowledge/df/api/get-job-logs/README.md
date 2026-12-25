# 分页查询调度作业流程实例：getJobLogs

- 用途：按调度作业 ID 分页查询流程运行实例列表（单条记录可作为 `log/getTaskInstances` 与 `log/getJobLogDetail` 的入参）。
- 方法与路径：`POST /dataintegration/api/v1/log/getJobLogs`（**无 Query 参数**，Restish 命令 `df-integration get-job-logs`；切勿额外传 `<org-id>` 位置参数，否则会覆盖 Body）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`：
  - `key: {}` 缺 ID 报 `入参id信息不存在`；
  - `{"index":1,"size":10,"key":{"id":"<scheduleJobId>","orgId":"490029647110144"}}` 返回 HTTP 200、`success=true`（所测离线调度当前 `count=0`）。
- 样本报文：[请求](request.json) | [响应](response.json)。
