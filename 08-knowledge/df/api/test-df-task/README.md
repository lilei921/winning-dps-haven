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
