# 查询租户列表：getTenantList

- 用途：查询平台可用执行租户列表，用于调度作业/任务配置 `tenantCode`。
- 方法与路径：`POST /dataintegration/api/v1/basic/getTenantList`（无 Query、无 Body；Restish 命令 `df-integration get-tenant-list`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回 4 条租户（`hdw`、`root` 等）。
- 核心字段：`id`（number）、`tenantCode`（string，绑定调度 `tenantCode`）、`description`、`queueId`。
- 完整报文：[响应](response.json)。
