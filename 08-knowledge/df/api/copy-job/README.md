# 复制作业：copyJob

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/job/copyJob?orgId=490029692674048`。
- 2026-12-11（UTC+8），传入作业 `542372807651328` 的列表对象，HTTP 200、`success=true`，返回 `data="成功！"`。
- 列表回查从 1 条增加至 2 条，新增离线作业 `542391252549632`；但查询该副本的任务列表返回空数组，不能据成功响应认定任务已复制。原请求中的 `tasks=[]`。
- [请求](request.json) | [响应](response.json) | [列表请求](page-request.json) | [复制前](before-response.json) | [复制后](after-response.json) | [副本任务回查](../copy-task/before-response.json)。
- 再次调用时，将已有作业的 9 条任务放入 `tasks`，并设置可识别的测试名称；返回 `success=true`，回查新作业 `542392249348096` 含 9 条任务。[请求](request-with-tasks.json) | [响应](response-with-tasks.json) | [作业回查](page-with-tasks-response.json) | [任务回查](../copy-task/with-tasks-before-response.json)。两次请求不止 `tasks` 一处不同，不能仅凭结果确定空任务副本的原因。
- 两个新建的测试副本均在测试结束后通过 [deleteJob](../delete-job/README.md) 删除并回查。

## 调用

设置当前终端 `DF_AUTHORIZATION` 后，在本目录运行：

```powershell
# 根据已有作业创建副本；该接口实际写入作业。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/copyJob?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 入参与边界

请求体为 `pageEtlJob.data[0]` 完整作业对象；`orgId` 为当前组织。接口返回不包含新作业 ID，需通过列表前后差异或其他方式回查。仅按此对象测试，未验证最小字段、其他组织和复制任务为空的原因；字段含义及持久化副作用以现场版本为准。

## 2026-12-11 任务接口测试副本

为后续任务接口测试创建了两个离线副本：`542394297061376`（包含 SQL、Shell、Procedure、DataX 四条新建任务）及 `542395055280128`（从现有作业复制任务，用于无输出 DF 调试）。[四类任务创建副本](task-test-after.json) | [任务列表请求](task-test-tasklist-request.json) | [任务列表响应](task-test-tasklist-response.json) | [DF 副本](df-test-after.json)。这些副本和四条测试任务目前保留，未删除。
