# 查询来源系统配置：getSysConfigs

## 接口与实测结果

- 用途：查询平台可用来源业务系统列表，对应新版集成作业表单“来源系统”下拉选项（绑定至 `JobDetail.sourceSysId`）。
- 方法：`POST`
- 地址：`http://172.17.1.96:8888/dataintegration/api/v1/knowledge/getSysConfigs?orgId=490029647110144`
- 实测时间：2026-12-15 16:25（UTC+8），使用官方 Restish v2.3.0（`df-api-service`）实测。HTTP 200，`success=true`，返回 48 条业务系统记录。
- 样本文件：[请求](request.json) | [响应样本（HIS + 前 5 条）](response-sample.json)。

## 请求与绑定验证

- Query 参数：`orgId`（必需，须与当前会话一致）；Body 传 `{}`（对应 OpenAPI `DkSysConfig`）。
- 返回字段：`id`（string）、`code`、`name`、`shortName`、`versionNo`、`systemType`、`dkVersion`、`isEnable`、`isDel`、`commonNames`。
- **实测绑定核实**：
  - 取 `{"id": "6200000000000000013", "code": "hisxxglxt", "name": "HIS信息管理系统"}` 的 `id` 填入 `JobDetail.sourceSysId`，在 [saveJob](../save-job/README.md) 从零新建隔离测试作业中成功写入并回读一致。
  - 部分存量旧作业的 `sourceSysId`（如 `"335479274865948672"`）可能源自早期字典表；新建作业以当前环境 `knowledge/getSysConfigs` 返回为准。
  - 对照实测 `task/queryBaseDataSystemNames` 在 96 环境仍报 `10001`（下游地址缺少 URL scheme），新版集成页面实际使用本接口。
