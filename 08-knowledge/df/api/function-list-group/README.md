# 查询映射函数分组列表：functionListGroup

- 用途：查询字段映射表达式（`mappings[].sourceType="fun"`）支持的内置 SQL/转换函数分组与说明。
- 方法与路径：`POST /dataintegration/api/v1/basic/functionListGroup`（无 Query、无 Body）。
- **Restish 命令名注意**：OpenAPI 中本接口 `operationId` 为 `listGroup`，故 Restish 生成命令为 `df-integration list-group`（非 `function-list-group`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回 8 个函数分组（每组含 `sub[]`，项字段 `sqlFunc`、`keyword`、`group`、`desc`）。
- 样本报文：[响应样本（每组前 2 项）](response-sample.json)。
