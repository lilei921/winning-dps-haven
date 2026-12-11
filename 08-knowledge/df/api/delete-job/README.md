# 删除作业：deleteJob

## 接口与实测结果

2026-12-11（UTC+8），分别删除本次创建的两个 `OFFLINE`、列表中无调度的测试作业副本，两个请求均 HTTP 200、`success=true`，删除后对应的列表查询均未再返回目标 ID。

| 测试副本 | 内容 | 请求和响应 | 列表回查 |
|---|---|---|---|
| `542391252549632` | 任务列表为空 | [请求](empty-copy-request.json)、[响应](empty-copy-response.json) | [删除前](empty-copy-before.json)、[删除后](empty-copy-after.json) |
| `542392249348096` | 曾复制 9 条任务 | [请求](task-copy-request.json)、[响应](task-copy-response.json) | [删除前](task-copy-before.json)、[删除后](task-copy-after.json) |

列表请求分别见 [原作业名搜索](../copy-job/page-request.json)和[测试名称搜索](../copy-job/page-with-tasks-request.json)。列表回查不代表关联数据已全部物理删除；原作业不在删除目标中。

## 请求与调用

请求体为对应作业的完整列表对象。先在当前终端设置 `DF_AUTHORIZATION`：

```powershell
# 删除请求中的作业及相关任务；调用前必须确认目标和影响。
curl.exe -X POST 'http://172.17.1.96:8888/dataintegration/api/v1/job/deleteJob' `
  -H 'Content-Type: application/json' `
  -H 'accept-system-org: 490029692674048' `
  -H "authorization: $env:DF_AUTHORIZATION" `
  --data-binary '@empty-copy-request.json'
```

只测试两个本次创建的离线副本；未验证已加入调度、在线、跨组织、重复删除或底层关联数据清理。
