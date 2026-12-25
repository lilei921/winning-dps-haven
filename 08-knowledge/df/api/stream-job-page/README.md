# 分页查询实时作业监控：streamJobPage

- 用途：查询实时流调度作业运行监控分页列表。
- 方法与路径：`POST /dataintegration/api/v1/log/streamJobPage?orgId=<orgId>`（Query `orgId` 必需，Body `PageSet`；Restish 命令 `df-integration stream-job-page <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回空数组（`count=0`）。
- 样本报文：[请求](request.json) | [响应](response.json)。
