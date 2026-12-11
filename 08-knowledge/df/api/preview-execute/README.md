# 任务预览执行：previewExecute

## 接口与实测结果

2026-12-11（UTC+8），`POST /dataintegration/api/v1/task/previewExecute`。HTTP 200、`success=false`，错误码 `10001`、提示内部错误；未获得预览 key。

[请求](request.json) | [响应](response.json)。

## 请求与调用

使用 [无输出 DF 测试副本](../test-df-task/read-only-detail-response.json)；控制器会重新读取持久化任务，本次已先保存并回查无输出步骤。非完整任务的失败不能代表完整 DF 预览不可用。 请求组织为 `490029692674048`。先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 使用保存的样本调用；执行类接口会实际提交任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/previewExecute' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 样本边界

完整字段以请求和响应文件为准。仅验证上述样本，HTTP 200 不能代替 `success` 或实例最终状态；未测试其他机构、认证失败和其他参数组合。
