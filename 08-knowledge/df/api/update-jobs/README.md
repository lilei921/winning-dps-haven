# 批量更新作业：updateJobs

## 接口与实测结果

2026-12-11（UTC+8），对测试副本 `542391252549632` 调用 `POST /dataintegration/api/v1/job/updateJobs?orgId=490029692674048`，HTTP 200、`success=true`；列表回查 `remark` 从 `API测试副本` 变为 `API批量更新测试`。[请求](request.json) | [响应](response.json) | [更新前](before-response.json) | [更新后](after-response.json) | [回查请求](page-request.json)。

## 请求与调用

请求体是作业对象数组，本次仅一项，以列表回查对象为基础变更 `remark`；此副本的任务查询为空，不应将列表中的空 `tasks` 直接用于更新有任务的作业。先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 批量保存测试副本；该接口实际写入作业。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/updateJobs?orgId=490029692674048' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@request.json'
```

本次 `success=true`、`errorDetail=null`；仅验证了一个作业的备注更新和列表回查，未验证多作业、带任务作业、最小字段及失败回滚。其他内部副作用未核实。
