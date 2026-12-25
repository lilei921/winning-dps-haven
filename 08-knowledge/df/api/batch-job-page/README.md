# 分页查询周期作业监控：batchJobPage

- 用途：查询离线周期调度作业运行监控分页列表。
- 方法与路径：`POST /dataintegration/api/v1/log/batchJobPage?orgId=<orgId>`（Query `orgId` 必需，Body `PageSet`；Restish 命令 `df-integration batch-job-page <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回空数组（`count=0`，当前机构无运行中周期监控记录）。
- 样本报文：[请求](request.json) | [响应](response.json)。
