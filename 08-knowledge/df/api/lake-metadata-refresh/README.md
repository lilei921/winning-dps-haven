# 触发入湖元数据刷新：lakeMetadata/refresh

- 用途：触发一键入湖作业的元数据刷新任务（写操作/异步触发）。
- 方法与路径：`POST /dataintegration/api/v1/job/lakeMetadata/refresh?orgId=<orgId>`（Restish 命令 `df-integration refresh <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回 `data.{accepted, alreadyProcessing, requiresSave}`。
- 完整报文：[请求](request.json) | [响应](response.json)。
