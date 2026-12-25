# DF API References

面向 DF API 调用的可移植参考知识。按当前任务渐进读取相关文件；不需要外部 Workspace 即可使用本目录。

| 功能域 | 读取入口 |
|---|---|
| 登录、机构、Token | [authentication.md](authentication.md) |
| 集成作业、复制、导出、加入调度 | [job.md](job.md) |
| 任务、原生配置、步骤、SQL、测试与预览 | [task.md](task.md) |
| 调度、上线、执行设置、队列 | [schedule.md](schedule.md) |
| 数据源、连通性测试、集群 | [datasource.md](datasource.md) |
| 表、字段、ETL 参数、值域 | [metadata.md](metadata.md) |
| 工作组、环境 | [environment.md](environment.md) |
| 运行实例、日志 | [log.md](log.md) |
| Excel 导入与升级 | [upgrade.md](upgrade.md) |

## 执行与命令目录

- [Restish 调用方法](restish.md)：认证、命令调用模板、JSON/文件传输、错误处理及会话保留与按需清理。
- [全量命令目录](catalog.md)：Restish v2.3.0 基于内置 Integration OpenAPI（277 个 `/api/v1/` 操作）生成的全部 276 个顶层可见 `df-integration` 命令快照（另 1 个 `deprecated` 操作隐藏）。切换外部契约或升级快照后运行 `node "<skill-dir>/scripts/df-catalog.mjs"` 一键刷新，并运行 `node "<skill-dir>/scripts/df-catalog.mjs" --check` 核对全部文档标注命令与路由映射。

各功能域表中的 `Restish 命令` 列已按内置 OpenAPI 3.2.1 实测核对，可直接作为 `df-call.mjs <session> <body-file|-> <response-file> -- <Restish 命令>` 的后半段执行。**注意：单命令 `--help` 不显示 HTTP 路径**；使用外部 `integrationSpec`、目标环境版本不同，或调用带数字后缀（如 `-1`）的重名写命令前，须先执行顶层 `restish ... df-integration --help | grep -i <path>` 核对命令与真实 HTTP 路由映射，再按 `restish ... df-integration <cmd> --help` 核对参数。

## 契约与检索

- [集成 OpenAPI](openapi/openapi.json)：OpenAPI 3.0.1，文档版本 3.2.1。按 paths 中的 Method + Path 查找操作及 parameters、requestBody、responses，通过 $ref 递归查看 components.schemas。
- [Frame Swagger](openapi/frame-swagger.json)：Swagger 2.0，文档版本 1.0。按 paths 检索 Method + Path，请求体见 parameters 中 in: body，模型在 definitions；覆盖数据源等框架接口。
- 两份契约保留原有 paths、操作、模型、字段及类型，仅去除采集环境的服务地址（集成 servers、Frame host）。原始契约是服务端声明，不保证网关路径一致，也不保证全部接口已实测。已观察的网关路径以各功能域说明为准，其他接口按实际环境核实，不机械追加前缀。

功能域表中的 effect 描述已观察的接口副作用，供 [Skill 执行方法](../SKILL.md) 判断操作类型。DF 接口样本多为 success/errorDetail/data 信封，也有直接 DTO、其他信封和二进制文件；以实际契约和对应接口知识为准，不将样本视为最小必填 DTO。

## 来源和维护

- 实测证据来源：Haven 仓库目录 `08-knowledge/df/api/`（初版基线 commit 48d2f0bd0e9dab5bed27dbdeea5a0ef8cefbe6ba；2026-12-15 补充了作业发现接口与 `saveJob` 从零新建；2026-12-17～18 补充了调度/步骤/状态/参数全作用域发现接口、从零拼装 `TableInput → TableOutput` 及刷新接口无副作用验证、调度删除及 `batchCreateSchedule` 避坑实测、一键入湖/整库同步/ODR 从零新建、`lakeMetadata/*`、`tag-sql` 边界、`saveJobShares` 共享与撤销、`exportJobs` → `preLoadExcels` → `saveUpgradeJob` 往返与 `adaptMetadataCase`、五类任务新建与 `SHELL` 首建重置二次保存、`PROCEDURE` 顶层 `taskDetail` 回显以及 `SUBMITTED_SUCCESS` 到 `FAILURE` 日志分页读取实测，跨接口实测归档见 `e2e-verify-session`）。各表“来源记录”对应该目录下同名子目录的 README.md；原始请求、响应、历史证据保留在原处。此路径仅用于维护追溯，不是 Skill 运行依赖。
- 集成契约来源：同一提交 08-knowledge/df/integration-openapi/openapi/openapi.json，采集日期 2026-12-11；Frame 契约来源：同一提交 08-knowledge/df/frame-openapi/openapi/swagger.json，采集日期 2026-12-11。两者采集环境的版本兼容性及全部业务行为未验证。
- 功能域说明是对权威证据的分发投影，区分成功、失败、只观察路由以及未验证的行为。修改权威知识后按需更新投影和来源版本；不在两处独立定义规则。真实环境地址、凭据、业务 ID、完整原始报文、患者数据不随 Skill 分发。
