# 更新作业备注：updateRemark

## 接口与实测结果

2026-12-11（UTC+8），对测试副本 `542391252549632` 调用 `POST /dataintegration/api/v1/job/updateRemark?orgId=490029692674048`，HTTP 200、`success=true`；列表回查该作业的 `remark` 由 `null` 变为 `API测试副本`。[请求](request.json) | [响应](response.json) | [更新前](before-response.json) | [更新后](after-response.json) | [回查请求](page-request.json)。

## 请求与调用

请求体的 `jobId` 为副本作业 ID、`orgId` 为组织 ID、`remark` 为新备注；本次未传 `taskId`。先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 更新测试副本的作业备注；该接口实际写入。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/updateRemark?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

`success` 为 `true`，`errorDetail` 为 `null`，完整字段见响应。仅测试一个非空作业备注；空备注、任务备注、跨组织和失败情况均未验证。回查仅覆盖列表字段。
