# NLP 正则规则测试：nlpRuleTest

## 接口与实测结果

2026-12-11（UTC+8），`POST /dataintegration/api/v1/task/nlpRuleTest?orgId=490029692674048`。使用 REGEX，文本 `API-123` 和正则 `([0-9]+)`，HTTP 200、`success=true`，`data="123"`。

[请求](request.json) | [响应](response.json)。

## 请求与调用

规则包含 `matches`、`exclusions`；本次是无敏感信息的自造样本。未验证 GPT、GROOVY、排除规则及其他正则。 请求组织为 `490029692674048`。先在当前终端设置 `DF_AUTHORIZATION`，在本目录调用：

```powershell
# 使用保存的样本调用；执行类接口会实际提交任务。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/nlpRuleTest?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 样本边界

完整字段以请求和响应文件为准。仅验证上述样本，HTTP 200 不能代替 `success` 或实例最终状态；未测试其他机构、认证失败和其他参数组合。
