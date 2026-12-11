# 预览任务 SQL：previewTaskSql

## 接口与实测结果

2026-12-11（UTC+8），使用作业 `542372807651328` 下任务 `542372812279808` 的输入步骤和源数据源 `309704052944293888`，提交 `SELECT 1 AS api_test_value`。HTTP 200，`success=true`，返回一行 `api_test_value=1`。[请求](request.json) | [响应](response.json)。

## 请求与调用

请求为 [reloadTaskTable 输入步骤](../reload-task-table/request.json) 加本次 `sqlScript`；`taskId` 标识所属任务，`datasourceId` 标识查询数据源，query 参数 `orgId` 为组织。先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 执行只读常量查询以验证预览。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/previewTaskSql?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

本次 `data` 为包含一行对象的数组，字段名由 SQL 别名决定。仅验证常量 SELECT，未测试其他 SQL、参数、数据源及权限；该接口会向数据源提交 SQL，应确认内容后调用。
