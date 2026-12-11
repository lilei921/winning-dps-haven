# 复制任务：copyTask

## 接口与实测结果

2026-12-11（UTC+8），在 [隔离作业副本](../copy-job/README.md) `542392249348096` 中，复制任务 `542392254431232`。HTTP 200、`success=true`；任务列表从 9 条增至 10 条，新增 `542392759275520`。随后该新任务通过 [deleteTask](../delete-task/README.md) 删除。

[请求](request.json) | [响应](response.json) | [复制前任务](with-tasks-before-response.json) | [复制后任务](after-response.json) | [任务列表请求](job-with-tasks-request.json)。最初无任务的另一个副本回查见 [before-response.json](before-response.json)，没有以该副本执行复制。

## 请求与调用

请求体为副本任务列表的一条完整任务对象，含 `id`、`jobId`、`orgId`、`taskType`、数据源和 Schema 等。先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 复制所选任务，接口会实际新增任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/copyTask' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

本次 `success=true`，响应不含新任务 ID，采用列表前后 ID 差异确认新增项。仅测试一条 DF 任务，未核对复制后全部步骤与原任务的语义一致性、其他类型或跨组织行为。
