# 单任务加入调度：singleCreateSchedule

## 接口与实测结果

2026-12-11（UTC+8），调用 `POST /dataintegration/api/v1/job/singleCreateSchedule`，HTTP 200。使用无调度、无任务的测试副本，返回 `success=false`，提示“未发现此作业对应的调度任务!”。本次未创建调度。 [请求](request.json) | [响应](response.json)。

## 请求与调用

请求是新建的测试作业列表对象，`id=542391252549632`。已有调度并可成功加入单任务的场景未验证。 请求组织为 `490029692674048`，先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 使用本次请求体调用接口。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/singleCreateSchedule' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

## 返回与样本边界

本次 `data=null`，错误内容见响应的 `errorDetail`；HTTP 200 不表示业务成功。只测试本次输入，不能推断有效输入的执行结果；未测试跨组织、错误认证及其他配置。
