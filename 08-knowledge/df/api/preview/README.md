# 读取预览结果：preview

## 接口与实测结果

2026-12-11（UTC+8），调用 `POST /dataintegration/api/v1/task/preview`，HTTP 200。使用未关联预览会话的 key，返回 `success=false`，提示“预览信息的缓存已经过期，请重新预览。” [请求](request.json) | [响应](response.json)。

## 请求与调用

本次 key 是人为构造的不存在的值；没有调用 `previewExecute` 获取有效 key，预览成功返回和轮询行为未验证。 请求组织为 `490029692674048`，先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 使用本次请求体调用接口。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/task/preview' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 返回与样本边界

本次 `data=null`，错误内容见响应的 `errorDetail`；HTTP 200 不表示业务成功。只测试本次输入，不能推断有效输入的执行结果；未测试跨组织、错误认证及其他配置。
