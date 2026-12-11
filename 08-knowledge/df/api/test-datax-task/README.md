# DataX 任务调试：testDataXTask

## 接口与实测结果

2026-12-11（UTC+8），`POST /dataintegration/api/v1/task/testDataXTask`。HTTP 200、`success=false`，`errorDetail.code=10001`、提示内部错误；回查未发现任务实例。

[请求](request.json) | [响应](response.json)。[实例回查](logs-response-final.json)。

## 请求与调用

使用 [新建 DataX 任务](../save-task-datax/response-with-table.json)，自定义为一条常量 streamreader / streamwriter 任务，不连接业务读写库。根因未确认，无法证明有效 DataX 配置能否运行。 请求组织为 `490029692674048`。先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 使用保存的样本调用；执行类接口会实际提交任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/testDataXTask' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 样本边界

完整字段以请求和响应文件为准。仅验证上述样本，HTTP 200 不能代替 `success` 或实例最终状态；未测试其他机构、认证失败和其他参数组合。
