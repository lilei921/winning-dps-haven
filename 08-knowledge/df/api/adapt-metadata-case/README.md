# 适配作业元数据大小写：adaptMetadataCase

- 用途：批量适配指定作业的表名、字段名大小写与类型同步。
- 方法与路径：`POST /dataintegration/api/v1/upgrade/adaptMetadataCase?orgId=<orgId>`（Restish 命令 `df-integration adapt-metadata-case <org-id>`）。
- 请求体：`{"jobIds": ["<jobId>"], "typeSyncMode": "CASE_ONLY" | "ACTUAL_METADATA"}`。
- 实测时间：2026-12-17（UTC+8），对仅含 `ExecuteScript` 步骤的隔离测试作业提交 `CASE_ONLY`，HTTP 200，`success=true`，返回结构化汇总 `data.{requestedCount, successCount, unchangedCount, failedCount, warningCount, results:[{jobId, status, schemaUpdated, tableUpdated, columnUpdated, mappingUpdated, errorCode, message, ...}]}`；该样本单条结果为 `status="FAILED", errorCode="UNSUPPORTED_JOB_TYPE"`（表明并非所有作业/步骤类型均适用大小写适配）。
- 完整报文：[请求](request.json) | [响应](response.json)。
