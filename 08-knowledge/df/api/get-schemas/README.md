# 查询数据源 Schema 列表：getSchemas

## 接口与实测结果

- 用途：查询指定数据源下可用的 Schema 列表，用于配置 `sourceSchemaName`、`targetSchemaName`、`schemaName`。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/basic/getSchemas?orgId=490029647110144`
- 实测时间：2026-12-15 16:24（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）分别对 Greenplum 与 SQL Server 数据源实测均成功。
- 完整报文：[GP 请求](request-gp.json) | [GP 响应](response-gp.json) | [MSSQL 请求](request-mssql.json) | [MSSQL 响应](response-mssql.json)。

## 请求与返回

- Query 参数：`orgId`（必需，须与当前会话机构一致）。
- Body：`{"datasourceId": "<字符串数据源ID>"}`（对应 OpenAPI `MetadataParam`）。
- 实测返回 `data` 为 Schema 名称字符串数组：
  - Greenplum（`331555549422239744`）：返回 45 个 Schema（含 `public`、`ods_win60`、`windba` 等）。
  - SQL Server（`331546995994869761`）：返回 14 个 Schema（含 `dbo`、`INFORMATION_SCHEMA` 等）。
  - Paimon 数据湖（`523079731211452417`，2026-12-17 补测）：返回 41 个 Schema，**坑点**：每项字符串外层自带双引号（如 `'"default"'`、`'"wn-bigdatatest"'`），而 Frame `dfDiDatasource/get/{id}` 的 `schemas[].schemaName` 不带双引号，绑定 `targetSchemaName` 时须去除多余引号。

## 样本边界

本次仅在 `172.17.1.96:8888` 验证了 Greenplum 和 SQL Server 两类可达数据源；数据源不可达、无 Schema 概念（如部分数据湖/文件型）或无效 `datasourceId` 的返回形态未测试。
