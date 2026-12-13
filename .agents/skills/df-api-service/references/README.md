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

## Restish 验证入口

[Restish 调用方法](restish.md)：当前阶段一验证的认证、显式任务配置及原生命令。

## 契约与检索

- [集成 OpenAPI](openapi/openapi.json)：OpenAPI 3.0.1，文档版本 3.2.1。按 paths 中的 Method + Path 查找操作及 parameters、requestBody、responses，通过 $ref 递归查看 components.schemas。
- [Frame Swagger](openapi/frame-swagger.json)：Swagger 2.0，文档版本 1.0。按 paths 检索 Method + Path，请求体见 parameters 中 in: body，模型在 definitions；覆盖数据源等框架接口。
- 两份契约保留原有 paths、操作、模型、字段及类型，仅去除采集环境的服务地址（集成 servers、Frame host）。原始契约是服务端声明，不保证网关路径一致，也不保证全部接口已实测。已观察的网关路径以各功能域说明为准，其他接口按实际环境核实，不机械追加前缀。

功能域表中的 effect 是执行脚本的防误操作声明；对运行、写入及未确认副作用的接口按 write 处理，不代表只读权限或服务端鉴权。普通 DF 接口样本多为 success/errorDetail/data 信封，但也有直接 DTO、其他信封和二进制文件。按对应契约、实际响应判断 HTTP 结果、业务结果与异步终态，不强制统一信封。保留原生 ID 类型与精度；长整型 JSON 采用实际执行路径已验证的无损方式，不将样本当作最小 DTO。

## 来源和维护

- 实测证据来源：Haven 仓库 Git commit 48d2f0bd0e9dab5bed27dbdeea5a0ef8cefbe6ba，目录 08-knowledge/df/api/。各表“来源记录”对应该目录下同名子目录的 README.md；原始请求、响应、历史证据保留在原处。此路径仅用于维护追溯，不是 Skill 运行依赖。
- 集成契约来源：同一提交 08-knowledge/df/integration-openapi/openapi/openapi.json，采集日期 2026-12-11；Frame 契约来源：同一提交 08-knowledge/df/frame-openapi/openapi/swagger.json，采集日期 2026-12-11。两者采集环境的版本兼容性及全部业务行为未验证。
- 功能域说明是对权威证据的分发投影，区分成功、失败、只观察路由以及未验证的行为。修改权威知识后按需更新投影和来源版本；不在两处独立定义规则。真实环境地址、凭据、业务 ID、完整原始报文、患者数据不随 Skill 分发。
