# 停止任务实例：stopTask

## 接口与实测结果

2026-12-11（UTC+8），`POST /dataintegration/api/v1/task/stopTask`。对本次 Shell 测试实例调用，HTTP 200、`success=true`。调用前 `SUBMITTED_SUCCESS`；即时回查仍为该状态，稍后回查为 `KILL`。

[请求](request.json) | [响应](response.json)。[停止前实例](before-logs-response.json) | [停止后即时回查](after-logs-response.json) | [稍后回查](../test-shell-task/logs-response-final.json)。

## 请求与调用

请求为 [停止前实例](before-logs-response.json) 中的目标记录，任务实例 `542394921758720`、流程实例 `542394917400576`。仅验证本次 Shell 测试实例，不代表所有运行状态或任务类型均可停止。 请求组织为 `490029692674048`。先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 使用保存的样本调用；执行类接口会实际提交任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/stopTask' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 样本边界

完整字段以请求和响应文件为准。仅验证上述样本，HTTP 200 不能代替 `success` 或实例最终状态；未测试其他机构、认证失败和其他参数组合。

实例回查响应及停止请求中的运行参数可能包含密钥；保存的样本已将敏感参数值替换为 `<redacted>`，其余状态和实例 ID 保留。
