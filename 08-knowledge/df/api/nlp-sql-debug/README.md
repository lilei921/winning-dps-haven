# NLP SQL 调试：nlpSqlDebug

## 接口与实测结果

2026-12-11（UTC+8），`POST /dataintegration/api/v1/task/nlpSqlDebug`。使用已有表输入步骤，SQL 为 `SELECT 1 AS api_test_value`，HTTP 200、`success=true`；`data.data` 返回一行 `api_test_value=1`，`data.meta` 返回表及字段元数据。

[请求](request.json) | [响应](response.json)。

## 请求与调用

请求复用 [SQL 预览输入](../preview-task-sql/request.json)，本次是 TableInput 步骤而非真实 NLP 步骤；未验证 NLP 数据源与非空业务数据。 请求组织为 `490029692674048`。先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 使用保存的样本调用；执行类接口会实际提交任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/nlpSqlDebug' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 样本边界

完整字段以请求和响应文件为准。仅验证上述样本，HTTP 200 不能代替 `success` 或实例最终状态；未测试其他机构、认证失败和其他参数组合。
