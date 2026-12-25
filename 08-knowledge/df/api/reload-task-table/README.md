# 刷新任务表元数据：reloadTaskTable

## 接口与实测结果

- 方法：`POST`；地址：`http://172.17.1.96:8888/dataintegration/api/v1/task/reloadTaskTable`。
- 2026-12-11（UTC+8），使用组织 `490029692674048` 下任务 `542372812279808` 的 `TableInput` 步骤，HTTP 200，`success=true`。
- 本次返回 `TH_BASIC_OPERATION_ROOM` 表及 24 个字段。[请求](request.json) | [响应](response.json)。

## 请求头与调用

先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 刷新输入步骤的表和字段元数据。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/reloadTaskTable?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 请求参数

Query 参数 `orgId` 为 `490029692674048`。请求体是 [任务详情](../generate-mapping/task-detail-response.json) 中的第一条 `TableInput` 步骤对象，包含 `taskId`、`jobId`、`orgId`、`stepType`、`datasourceId`、`schemaName` 和 `tableName` 等字段。完整请求见 [request.json](request.json)，最小必需字段未验证。

## 返回结果

`success=true`、`errorDetail=null`；`data.table` 为表对象，`data.columns` 为字段数组，本次 24 项。字段的具体属性以[响应](response.json)为准。HTTP 200 仍需检查业务状态。

## 样本边界

2026-12-11 测试了一个已有任务的表输入步骤。2026-12-17 在新建隔离空 DF 任务上补充实测：OpenAPI 中本接口 `operationId` 为 `loadTaskTable`（Restish 命令为 `df-integration load-task-table <org-id>`，非 `reload-task-table`）；传入新建 `TableInput` 模板（`HDW_greenplum.public.value_mapping`）返回 `data.{table, columns}`（12 列），调用后立即经 `getTaskDetail` 回读确认 `stepList` 仍为 `0` 项，**证实本接口不直接持久化步骤**。
