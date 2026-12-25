---
name: df-api-service
description: >-
  通过 Restish 2.3.0 暴露并调用 DF（DataFactory）原生 REST API。
  提供经 Restish 自动生成的命令清单、实时参数查询（--help）、认证会话脚本与通用调用约定，
  供 Agent 及上层业务 Skill（如 df-etl-development）直接调用。
---

# df-api-service（经 Restish 暴露的 DF API 工具箱）

本 Skill 直接把 DF 通过 OpenAPI 暴露给 Restish 的原生 API 命令提供给 Agent 与上层业务 Skill 使用，认证与会话隔离由 `df-auth.mjs` 负责，业务执行经 `df-call.mjs` 安全壳透传原生 Restish 命令与原始字节流。

> 按功能域查阅全部已实测接口与坑点：[references/README.md](references/README.md)<br>
> 完整实时命令快照（277 个 Integration 操作 / 276 个顶层可见命令，1 个 `deprecated` 隐藏）：[references/catalog.md](references/catalog.md)（契约更新后执行 `node "<skill-dir>/scripts/df-catalog.mjs"` 刷新，并用 `--check` 校验文档命令一致性）

## 高频暴露 API 速查

完成 `export DF_SESSION="$(node "<skill-dir>/scripts/df-auth.mjs" login)"` 后，会话 Profile 已自动注入 `Authorization: datafactory@<token>` 与 `Accept-system-org: <orgId>`，直接经 `df-call.mjs "$DF_SESSION" <body-file|-> <response-file> -- <Restish 命令>` 调用即可（无请求体传 `-`）：

| 命令（Restish API / 认证脚本） | 类型 | 作用 | 示例 |
| --- | --- | --- | --- |
| `df-auth.mjs hospitals` | 认证 | 查询当前账号可登录机构列表 | `node "<skill-dir>/scripts/df-auth.mjs" hospitals` |
| `df-auth.mjs login` | 认证 | 加密登录并生成当前任务 Restish 会话（支持 `--config <file>`） | `DF_SESSION="$(node "<skill-dir>/scripts/df-auth.mjs" login [--config <file>])"` |
| `df-integration page-etl-job <org-id>` | 只读 | 分页查询集成作业列表 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" page.json out.json -- df-integration page-etl-job 7` |
| `df-integration get-job-detail` | 只读 | 查询单个集成作业详情（含 `tasks`） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" job.json out.json -- df-integration get-job-detail` |
| `df-integration save-job <org-id>` | 写入 | 新建或快照式更新集成作业 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" job-dto.json out.json -- df-integration save-job 7` |
| `df-integration export-job [--multi-file]` | 导出 | 导出作业为 XLSX（默认单文件） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" jobs.json jobs.xlsx -- df-integration export-job` |
| `df-integration delete-job` | 高危写入 | 删除指定集成作业（不可逆） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" job.json out.json -- df-integration delete-job` |
| `df-integration get-task-details` | 只读 | 查询作业下全部任务列表 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" job.json out.json -- df-integration get-task-details` |
| `df-integration get-task-detail` | 只读 | 查询单个任务完整配置（`stepList`/`hopList`） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" task.json out.json -- df-integration get-task-detail` |
| `df-integration save-task-df <org-id>` | 写入 | 保存 DF 类型任务配置 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" task-dto.json out.json -- df-integration save-task-df 7` |
| `df-integration test-df-task` | 高危写入 | 调试运行 DF 任务（可能访问真实数据） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" task-dto.json out.json -- df-integration test-df-task` |
| `df-integration page-etl-schedule-job <org-id>` | 只读 | 分页查询调度作业列表 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" page.json out.json -- df-integration page-etl-schedule-job 7` |
| `df-integration get-schedule-job` | 只读 | 查询调度作业详情（含 `scheduleTasks`） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" sched.json out.json -- df-integration get-schedule-job` |
| `df-integration schedule-online` | 高危写入 | 上线调度作业/任务 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" online.json out.json -- df-integration schedule-online` |
| `post /portalService/dfDiDatasource/list` | 只读 | 查询 Frame 数据源列表（原生 HTTP） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" page.json out.json -- post /portalService/dfDiDatasource/list` |
| `get /portalService/dfDiDatasource/get/<id>` | 只读 | 按 ID 查询数据源详情（原生 HTTP） | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" - out.json -- get /portalService/dfDiDatasource/get/<id>` |
| `df-integration get-task-logs` | 只读 | 查询任务运行实例列表 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" task.json out.json -- df-integration get-task-logs` |
| `df-integration read-log <task-instance-id> <skip> <limit>` | 只读 | 分段读取任务实例运行日志 | `node "<skill-dir>/scripts/df-call.mjs" "$DF_SESSION" - out.json -- df-integration read-log 123 0 200` |

> 以上为高频入口；全部 9 个功能域（认证、作业、任务、调度、数据源、元数据、环境、日志、导入升级）的精确命令与实测坑点见 [references/README.md](references/README.md)。

## 动态发现与查看参数

不需要死记参数结构，随时直接问 Restish；**单命令 `--help` 不显示 HTTP 路由 Path**，使用外部 `integrationSpec`、目标环境版本不同，或调用带数字后缀（如 `-1`）的重名写命令前，必须先经顶层 `df-integration --help` 核对命令名与真实 `METHOD /path` 映射，避免重名后缀漂移导致静默打错接口：

```shell
# 查看全部已暴露的 Integration API 命令及真实路由（防漂移核对优先用此命令过滤 Path）
restish --rsh-config "$DF_SESSION" --rsh-profile task df-integration --help
restish --rsh-config "$DF_SESSION" --rsh-profile task df-integration --help | grep -i "updateRemark"

# 查看某个 API 的参数、请求体示例与响应 Schema（不含 HTTP Path）
restish --rsh-config "$DF_SESSION" --rsh-profile task df-integration save-job --help
```

## 通用调用约定

1. **认证与会话隔离**：通过 `df-auth.mjs login` 生成独立临时会话（`Authorization: datafactory@<token>` 与 `Accept-system-org: <orgId>` 已自动注入，绝不向对话输出 Token 或密码）；切换环境/机构时重新登录，任务结束或异常中断后执行 `node "<skill-dir>/scripts/df-auth.mjs" logout "$DF_SESSION"` 清理本地材料（详细规则见 [references/restish.md](references/restish.md)）。
2. **统一经 `df-call.mjs` 执行**：调用入口固定绑定当前任务会话，自动禁用缓存/重试/分页、拦截受保护 Header 覆盖与跨机构 Query，并以文件描述符分离保存原始 `stdout` 与 `.stderr`（输出文件路径须不存在，避免覆盖已有证据）。
3. **三层结果判定与防重发**：DF 业务失败和 401 常返回 HTTP 200（CLI 退出码为 0），必须检查响应 JSON 的 `success === true`；异步任务提交成功不代表运行终态。写入、删除、执行及副作用不明的操作须有授权；结果未知或超时先回查状态，**不自动重发**。
4. **大整数 ID 精度与原始 DTO**：所有雪花 ID 保持字符串，保留原生字段及类型；复杂 JSON 经 `df-call.mjs` 的 `<body-file>`（stdin 文件）传输，**不传 `-o json`、不使用 `@file`**，避免 64 位整数经 `float64` 丢精度。
5. **二进制导出与敏感信息保护**：导出 XLSX 等二进制文件直接落盘到私有目录并校验文件头，严禁把二进制内容、凭据、真实配置或含密钥/患者数据的响应打印到对话或提交至共享 Git。
