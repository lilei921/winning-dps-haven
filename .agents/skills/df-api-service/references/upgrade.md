# 导入与升级

已实测网关路径前缀：`/dataintegration/api/v1/upgrade/`。导出见 [job](job.md) 的 `exportJobs`（原生 XLSX）。通过 `node "<skill-dir>/scripts/df-call.mjs" "<session>" <body-file|-> <response-file> -- <Restish 命令>` 执行（无请求体或 Multipart 文件上传参数传 `-`）。

| Method | Path | Restish 命令 | effect | 请求（已观察的组合） | 响应与已知边界 | 来源记录 |
|---|---|---|---|---|---|---|
| POST | preLoadExcels | `post "/dataintegration/api/v1/upgrade/preLoadExcels?orgId=<orgId>" -c multipart/form-data "files:@<file.xlsx>"` | read | Query `orgId`；stdin 传 `-`，通过 Restish 原生 `-c multipart/form-data "files:@<xlsx>"` 上传 | OpenAPI 误将 `files` 标成 Query，生成命令 `pre-load-excels` 不可传文件，也不接受手工拼接 multipart 二进制 stdin（报 `multipart bodies must be an object`）；实测原生 shorthand 返回 17 个顶层字段的完整 `UpgradeJobDto`（含 `jobList[].existFlag`/`upgradeOperate`） | pre-load-excels |
| POST | saveUpgradeJob | `df-integration save-upgrade-job <org-id>` | write | Query `orgId`；Body 为 `preLoadExcels.data`（`UpgradeJobDto`），写入前核实每条作业的 `existFlag` 与 `upgradeOperate`（`ADD`/`UPDATE`/`SKIP`） | **实际写入接口（可能新增或覆盖作业及关联资源）**；实测删除隔离作业后提交 `preLoadExcels.data`（`upgradeOperate="ADD"`）返回 `success=true`，经 `pageEtlJob` 回查确认原 ID 作业完整恢复落库 | save-upgrade-job |
| POST | adaptMetadataCase | `df-integration adapt-metadata-case <org-id>` | write | Query `orgId`；Body `{"jobIds":["<jobId>"],"typeSyncMode":"CASE_ONLY"\|"ACTUAL_METADATA"}` | 返回汇总 `{requestedCount, successCount, unchangedCount, failedCount, warningCount, results:[...]}`；仅含 `ExecuteScript` 步骤的作业实测返回单条 `status="FAILED", errorCode="UNSUPPORTED_JOB_TYPE"`，并非所有作业/步骤均适用 | adapt-metadata-case |

## 导入往返注意事项

- `exportJobs` → `preLoadExcels` → 核查 `UpgradeJobDto` → `saveUpgradeJob` → `pageEtlJob`/`getTaskDetails` 回查，已在单作业隔离场景完成端到端往返验证；多作业批量覆盖与跨机构资源合并（`mergedDatasourceList`）须按目标环境核实。
- `preLoadExcels` 返回的 `datasourceList`/`clusterList` 可能包含环境连接信息，落盘结果须保留在私有临时目录，禁止提交至共享 Git。
- 完整 DTO 定义见 [集成 OpenAPI](openapi/openapi.json) 的 `components.schemas.UpgradeJobDto`；来源记录对应 [README](README.md) 中的实测证据目录。
