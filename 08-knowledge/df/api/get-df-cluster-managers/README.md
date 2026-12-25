# 查询数据集成集群管理器：getDfClusterManagers

## 接口与实测结果

- 用途：查询当前机构可用的数据集成计算/采集集群配置，可用于核实 `JobDetail.workCluster` 与 `clusterId`。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/env/getDfClusterManagers?orgId=490029647110144`
- 实测时间：2026-12-15 16:23（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。HTTP 200，`success=true`，返回 5 条集群记录。
- 脱敏报文：[请求](request.json) | [脱敏响应](response.json)（已对 `hostAccounts`、`hostPassword`、`restAccounts`、`restPassword`、`extraInfo` 做脱敏处理）。

## 请求与关键坑点

- Query 参数：`orgId`（必需，须与当前会话一致）；Body 传空对象 `{}`。
- **精度坑点（重要）**：返回对象同时包含字符串字段 `clusterId`（如 `"332892727380215808"`）与裸 JSON 整数字段 `id`（`332892727380215808`，超出 JS 安全整数上限 `2^53-1`）。**绑定 `workCluster` 或集群引用时必须使用字符串 `clusterId`，不要使用 `id`**。
- **敏感字段**：模型含宿主机及 REST 账号/密码字段（本次样本密码为 `null`，`hostAccounts` 非空），按敏感响应妥善保护、不得原文入库。
- 集群列表亦可对照 Frame `GET /portalService/dfDiDatasource/getClusterList` 核实。
