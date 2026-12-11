# DF 任务调试：testDfTask

## 接口与实测结果

2026-12-11（UTC+8），`POST /dataintegration/api/v1/task/testDfTask`。HTTP 200、`success=false`，`errorDetail.code=10001`、提示内部错误；回查未发现任务实例。

[请求](request.json) | [响应](response.json)。[实例回查](logs-response-final.json)。

## 请求与调用

使用隔离 DF 作业的任务 `542395060625408`。为避免写入业务目标，先在副本中移除输出步骤和所有连接，回查确认仅 9 条 TableInput/TableJoin 步骤、0 条连接，再提交；该非完整任务无法证明完整 DF 任务的运行结果。 请求组织为 `490029692674048`。先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 使用保存的样本调用；执行类接口会实际提交任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/testDfTask' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 样本边界

完整字段以请求和响应文件为准。仅验证上述样本，HTTP 200 不能代替 `success` 或实例最终状态；未测试其他机构、认证失败和其他参数组合。

## 指定 5X 作业完整任务测试

2026-12-11（UTC+8），用户指定作业 `5X-手术麻醉执行记录_副本_202612111400`（`jobId=542372807651328`、`orgId=490029692674048`）下有 9 条任务。本次选择 `surg_exec_record`（`taskId=542372812279808`）；提交前重新查询完整任务详情，包含 10 个步骤和 9 条连接，将 `workerGroup` 设置为 `default`。该请求包含库表输出步骤，实际提交了一次任务运行。

- `testDfTask` 返回 HTTP 200、`success=true`、`data="成功！"`，表示提交被接受。[请求](5x-request.json) | [响应](5x-response.json)。
- 提交前有 1 条实例，随后新增任务实例 `542398055546880`、流程实例 `542398049968128`；依提交前后 ID 差异关联本次请求，并发提交时仍需进一步核对。[提交前](5x-before-logs.json) | [新增实例](5x-after-logs-02.json)。
- 实例先后观察到 `SUBMITTED_SUCCESS`、`RUNNING_EXECUTION`、`SUCCESS`；记录开始时间为 `2026-12-11 15:44:00`，结束时间为 `2026-12-11 15:46:41`。[运行中](5x-after-logs-03.json) | [终态](5x-after-logs-07.json)。
- [作业查询](5x-page-response.json) | [任务列表](5x-tasks-response.json) | [最新任务详情](5x-detail-response.json)。实例回查中的敏感运行参数已脱敏。

本次最终状态为 `SUCCESS`，但未单独核验目标表写入行数或内容；不能据此推断其他任务或其他组织的运行结果。
