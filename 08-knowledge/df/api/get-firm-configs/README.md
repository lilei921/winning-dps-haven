# 查询来源厂商配置：getFirmConfigs

## 接口与实测结果

- 用途：查询平台可用来源厂商列表，对应新版集成作业表单“来源厂商”下拉选项（绑定至 `JobDetail.firmId`）。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/knowledge/getFirmConfigs?orgId=490029647110144`
- 实测时间：2026-12-15 16:23（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。HTTP 200，`success=true`，返回 98 家厂商记录。
- 样本文件：[请求](request.json) | [响应样本（卫宁健康 + 前 5 条）](response-sample.json)。

## 请求与绑定验证

- Query 参数：`orgId`（必需，须与当前会话一致）；Body 传 `{}`（对应 OpenAPI `DkFirmConfig`）。注：OpenAPI 虽声明了 `Authorization` header 参数，通过 `df-api-service` 的受保护 Profile 自动注入即可。
- 返回字段：`id`（string）、`code`、`name`、`shortName`、`groupName`、`dkVersion`、`isEnable`、`isDel`。
- **实测绑定核实**：
  - 返回记录 `{"id": "952437", "code": "wnjk", "name": "卫宁健康"}` 与 96 环境存量作业中的 `firmId="952437"` 匹配，且在 [saveJob](../save-job/README.md) 从零新建隔离测试作业中成功写入并回读一致。
  - 部分历史旧作业的 `firmId`（如 `"102914335293440"`）可能源自更早版本的字典表；新建作业以当前环境 `knowledge/getFirmConfigs` 返回为准。
  - 对照实测 `task/queryBaseDataFirmNames` 在 96 环境仍报 `10001`（下游地址缺少 URL scheme），新版集成页面实际使用本接口。
