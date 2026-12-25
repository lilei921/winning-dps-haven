# 分页查询 ETL 参数：pageEtlParameter

- 用途：分页查询当前机构可见的 ETL 变量/参数清单（含 `GLOBAL`/`ORG`/`JOB`/`TASK` 作用域）。
- 方法与路径：`POST /dataintegration/api/v1/basic/pageEtlParameter?orgId=<orgId>`（Query `orgId` 必需，Body `PageSet`；Restish 命令 `df-integration page-etl-parameter <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，`count=121`。
- 核心字段：`id`、`orgId`、`paramScope`（`SYSTEM`/`GLOBAL`/`ORG`/`JOB`/`TASK`）、`jobId`、`taskId`、`paramKey`、`paramDirect`（`IN`/`OUT`）、`paramType`（`VARCHAR` 等）、`paramValue`、`isEnable`。
- 样本报文：[请求](request.json) | [响应样本（前 5 条）](response-sample.json)。
