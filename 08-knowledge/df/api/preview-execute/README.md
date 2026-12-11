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

## 指定 5X 作业完整任务预览

2026-12-11（UTC+8），使用作业 `5X-手术麻醉执行记录_副本_202612111400` 下的 `surg_exec_record`（`taskId=542372812279808`），读取完整任务详情并将 `workerGroup` 设置为 `default` 后调用。`previewExecute` 返回 HTTP 200、`success=true` 和预览 key；[请求](5x-request.json) | [响应](5x-response.json)。

将该 key 放入 `preview` 请求后轮询：[请求](5x-preview-request.json) | [首次响应](5x-preview-response-01.json) | [提交中](5x-preview-response-02.json) | [完成响应](5x-preview-response-05.json)。最终响应 `success=true`、`jobSubmitState=SUBMITTED`、`doneState=true`、`doneWithNoSuccess=false`，`data.data` 有 100 行。这里的 `SUBMITTED` 是返回的提交状态，预览完成以 `doneState` 和实际数据为准，不能把它当作最终任务实例状态。

完成响应中的数据行包含实际业务信息，保存样本已将每行非空字段值替换为 `<redacted>`，保留字段名、空值和行数；未保存可识别的业务值。另一次 DF 调试的实例结果见 [testDfTask 测试](../test-df-task/README.md#指定-5x-作业完整任务测试)。
