# 删除任务：deleteTask

## 接口与实测结果

2026-12-11（UTC+8），删除本次新建的 [任务副本](../copy-task/README.md) `542392759275520`，HTTP 200、`success=true`；其所属隔离作业的任务列表从 10 条回到 9 条，目标 ID 不再出现。[请求](request.json) | [响应](response.json) | [删除前](before-response.json) | [删除后](after-response.json)。

## 请求与调用

请求体为复制后列表中选出的任务对象，包括 `id`、`orgId`、`jobId` 和调度状态。先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 删除请求中的任务；调用前须确认对象和影响。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/deleteTask' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

本次 `success=true`、`errorDetail=null`。仅验证一条新复制的离线 DF 任务及列表回查，未检查底层所有关联记录，也未测试已调度任务或重复删除。
