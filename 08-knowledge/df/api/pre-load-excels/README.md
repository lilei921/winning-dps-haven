# 预加载作业升级 Excel：preLoadExcels

- 用途：上传由 `job/exportJobs` 导出的 XLSX 文件，解析并返回待确认导入的 `UpgradeJobDto`。
- 方法与路径：`POST /dataintegration/api/v1/upgrade/preLoadExcels?orgId=<orgId>`。
- **Restish Multipart 上传实测用法（重要）**：OpenAPI 误将 `files` 声明为 Query 参数，不可直接用生成命令传文件；也不可将手工拼接的 multipart 原始字节经 stdin 传入（Restish 报 `multipart bodies must be an object`）。实测通过命令为：
  ```shell
  node "<skill-dir>/scripts/df-call.mjs" "<session>" - "<resp.json>" -- post "/dataintegration/api/v1/upgrade/preLoadExcels?orgId=<orgId>" -c multipart/form-data "files:@<file.xlsx>"
  ```
- 实测时间：2026-12-17（UTC+8），上传由隔离作业导出的 38KB XLSX 文件，HTTP 200，`success=true`，返回 `UpgradeJobDto`（含 `jobList`、`datasourceList`、`mergedDatasourceList`、`topicList`、`productList`、`clusterList`、`parameterGroupList` 等 17 个顶层字段，`jobList[0]` 含 `existFlag` 与 `upgradeOperate`）。
- 脱敏结构样本：[响应样本](response-sample.json)（已裁剪列表并对数据源/集群敏感字段脱敏）。
