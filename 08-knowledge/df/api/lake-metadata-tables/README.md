# 查询入湖元数据表状态：lakeMetadata/tables

- 用途：分页查询一键入湖作业下各表的元数据状态与错误信息。
- 方法与路径：`POST /dataintegration/api/v1/job/lakeMetadata/tables?orgId=<orgId>`（Restish 命令 `df-integration tables <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`。
- 返回结构：`data.{rows: [{taskId, tableId, tableName, status, errorCode, errorMessage, errorDetail, refreshedAt, error}], total}`。
- 完整报文：[请求](request.json) | [响应](response.json)。
