# 导入与升级

本域区分已实测导出与仅有契约的导入。导出见 [job](job.md) 的 exportJobs（实测 XLSX）。以下为集成 OpenAPI 3.2.1 的服务端路径，不是已实测网关路径；使用目标环境确认网关映射。

| Method | 契约 Path | 请求 | 响应与边界 |
|---|---|---|---|
| POST | /api/v1/upgrade/preLoadExcels | query files、query orgId；契约没有声明 requestBody，文件实际传输编码须核实 | 预加载 Excel 的契约；不能仅根据 query binary 声明认定实际 Multipart 字段及编码，未以本 Skill 验证 |
| POST | /api/v1/upgrade/saveUpgradeJob | query orgId；JSON UpgradeJobDto（按原生 Schema） | 实际写入；本次知识快照仅提供契约，未以本 Skill 验证导入成功 |

完整 DTO、字段与响应见 [集成 OpenAPI](openapi/openapi.json) 的对应 paths、components.schemas。导入不从导出成功推导；以实际预加载响应、导入结果及回读确认。其他升级操作按契约和目标版本核实。来源：集成 OpenAPI 快照，版本及来源见 [README](README.md)。
