# 分页查询消息源：pageMsgSource

- 用途：查询 Kafka/消息步骤（`KafaInputs`/`Messages`）可选消息源列表。
- 方法与路径：`POST /dataintegration/api/v1/basic/pageMsgSource?orgId=<orgId>`（Query `orgId` 必需，Body `{"pageNum":1,"pageSize":50,"searchKey":null}`；Restish 命令 `df-integration page-msg-source <org-id>`）。
- 实测时间：2026-12-17（UTC+8），机构 `490029647110144`，HTTP 200，`success=true`，返回空数组（当前环境未配置消息源，`count=0`）。
- 样本报文：[请求](request.json) | [响应](response.json)。
