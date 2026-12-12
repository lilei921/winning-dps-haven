# OpenAPI CLI POC：A01–A05 验证结果

- 日期：2026-12-12
- 方案：[OpenAPI 驱动的 Agent CLI 方案与验证计划](../discussions/2026-12-12-openapi-cli-runtime.md)
- 范围：A01、A02、A03、A04、A05 Windows
- 结论：上述已执行范围 **PASS**；A05 Linux **BLOCKED**，因此 A 组及整体 P0 门槛尚未通过。

## 1. 执行环境

| 项 | 值 |
| --- | --- |
| Restish | 2.3.0 |
| Restish Windows 可执行文件 SHA-256 | `b3d0311176ba4ecf12c03dcc03d96f281b3bcf46bb669b342e7189e06ac8351c` |
| OS | Windows 11，10.0.26300 |
| 调用 Shell | Windows PowerShell 5.1 |
| Python | 3.12.10 |
| 网络目标 | 仅 `127.0.0.1:18081`、`127.0.0.1:18082` |
| 真实 DF / 真实凭据 | 未调用 / 未使用 |

复现入口及文件职责见 [POC README](README.md)。原始证据位于本机 `00-docs/references/restish-poc/evidence/`，包含实际命令、退出码、stdout/stderr 和 Mock 请求记录；该目录按约定不入 Git。

## 2. 结果汇总

| ID | 结果 | 实际证据与结论 |
| --- | --- | --- |
| A01 | PASS | Integration 原始 OpenAPI 3.0.1 和 Frame 临时转换的 OpenAPI 3.0.3 均成功生成 Help，退出码为 0、stderr 为空；关键 Job/Task/文件/数据源命令可发现；operationId 无缺失或重复；所有本地 `$ref` 均可解析。 |
| A02 | PASS | 3 次调用退出码均为 0；Mock 依次精确收到 `GET /dataintegration/api/v1/example`、`GET /portalService/example`、`POST /userService/example`，证明 Operation > Path > 全局的覆盖语义，无重复前缀。 |
| A03 | PASS | 4 次调用退出码均为 0；显式 dev/uat Profile 分别命中 `127.0.0.1:18081/dev-gateway/ping` 和 `127.0.0.1:18082/uat-gateway/ping`；Profile `server_variables` 分别生成 `/gateway/v1/ping`、`/gateway/v2/ping`；总请求数为 4，无未选目标请求。 |
| A04 | PASS | 使用同一契约和配置交替执行 DEV → UAT → DEV，3 次退出码均为 0；实际实例、路径和合成 `X-POC-Profile` 标记依次严格匹配 dev/uat/dev，无重新注册或上下文串用。 |
| A05 Windows | PASS | 使用空 HOME/USERPROFILE、空缓存目录、不同工作目录和显式 `--rsh-config`，Help 与调用退出码均为 0；stdin 为 DEVNULL，无交互阻塞，只命中指定 DEV Mock。 |
| A05 Linux | BLOCKED | 本次没有执行 Linux 验证；需在 Linux 安装同版本 Restish 后复跑同一脚本，并将证据纳入报告。 |

## 3. 契约事实与转换边界

| 契约 | SHA-256 | 路径 / 操作 / Schema | 本地引用 |
| --- | --- | --- | --- |
| Integration 原始快照 | `9574971fa03f7783de395231fa186f778dd155ba136ad8b7425623b91f039b74` | 284 / 323 / 333 | 923，全部可解析，无外部引用 |
| Frame 原始 Swagger 2.0 | `1955faf3bd839b371c891503066988000d37cfe8ece1979ab0ab5496d64fe3d2` | 158 / 158 / 75 | 原始文件未修改 |
| Frame POC 转换 OpenAPI 3.0.3 | `af8d6fe559fdea7e59e06f49506be847484a375cacdbf44b11339e0746c08405` | 158 / 158 / 75 | 273，全部可解析，无外部引用 |

Frame 转换仅用于 POC：迁移 Body/formData、响应、参数和 definitions 引用，不修改原始快照，不代表产品已升级契约，也未声称已解决真实 Nginx 路由、安全方案或业务 Schema 缺口。Help 中出现的中文命令名及自动数字后缀未发生冲突，但产品仍应提供稳定、易读的 `operationId`。

## 4. 已确认能力与未覆盖范围

本次可确认 Restish 2.3.0 支持：

- 通过本地绝对路径 `spec_files` 和显式配置加载契约，无需 `api connect`。
- 相对全局 server、Path/Operation 覆盖、替代地址选择和 Profile `server_variables`。
- 同一契约下的 Profile 环境切换与独立合成 Header。
- Windows 空缓存和不同工作目录下的非交互执行。

本次不能据此推导：

- DF 真实 Nginx 路由、Token/机构认证和权限已经正确。
- 复杂 DTO、文件上传下载、错误处理或写操作保护已经通过。
- Linux 可移植性已经通过。
- Restish 已完成最终选型，或 A 组/P0 门槛已经整体通过。

A06–A11 已继续执行，结果见 [后续验证报告](2026-12-12-openapi-cli-a06-a11-results.md)：A06 文件输入长整数精度损失，A07–A11 通过。A 组和 P0 门槛仍未通过。
