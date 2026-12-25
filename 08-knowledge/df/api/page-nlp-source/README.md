# 分页查询 NLP 数据源：pageNlpSource

- 用途：查询 `NlpInput` 步骤可选 NLP 数据源。
- 方法与路径：`POST /dataintegration/api/v1/basic/pageNlpSource?orgId=<orgId>`（Query `orgId` 必需，Body `PageSet`；Restish 命令 `df-integration page-nlp-source <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回空数组（`count=0`）。
- 样本报文：[请求](request.json) | [响应](response.json)。
