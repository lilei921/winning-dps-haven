# SQL 任务调试：testSqlTask

## 接口与实测结果

2026-12-11（UTC+8），`POST /dataintegration/api/v1/task/testSqlTask`。提交返回 HTTP 200、`success=true`，表示被接受；回查实例 `542394903805952` 最初为 `SUBMITTED_SUCCESS`，随后变为 `SUCCESS`。

[请求](request.json) | [响应](response.json)。[初次实例回查](logs-response-final.json) | [最终实例回查](logs-response-latest.json)。

## 请求与调用

使用 [新建 SQL 任务](../save-task-sql/response-with-table.json)，脚本 `SELECT 1 AS api_test_value`、工作组 `default`。最终实例状态为 `SUCCESS`；未核对日志正文。 请求组织为 `490029692674048`。先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 使用保存的样本调用；执行类接口会实际提交任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/testSqlTask' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 样本边界

完整字段以请求和响应文件为准。仅验证上述样本，HTTP 200 不能代替 `success` 或实例最终状态；未测试其他机构、认证失败和其他参数组合。

实例回查响应及停止请求中的运行参数可能包含密钥；保存的样本已将敏感参数值替换为 `<redacted>`，其余状态和实例 ID 保留。
