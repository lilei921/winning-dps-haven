# 查询入湖元数据汇总：lakeMetadata/summary

- 用途：查询一键入湖作业（`etlType=1`）的元数据准备汇总状态与执行就绪标志。
- 方法与路径：`POST /dataintegration/api/v1/job/lakeMetadata/summary?orgId=<orgId>`（Restish 命令 `df-integration summary <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，对新建隔离一键入湖作业实测 HTTP 200，`success=true`。
- 返回核心字段：`total`、`metadataReady`、`canPrepare`、`canExecute`、`dispatcherEnabled`，以及 7 种表级状态计数：`WAITING`、`PENDING`、`RUNNING`、`SUCCESS`、`FAILED`、`MISSING`、`STALE`。
- 完整报文：[请求](request.json) | [响应](response.json)。
