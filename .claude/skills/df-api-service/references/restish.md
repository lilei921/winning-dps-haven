# Restish 调用方法

## 任务配置与认证

需要官方 Restish 2.3.0、Node.js 18+、私有会话目录及已授权网关。Restish 会跟随重定向；在跨域转发验收完成前，真实执行环境必须只允许目标 origin，不能仅依赖客户端路径检查。

`assets/config.json`：`baseUrl`（HTTP(S) origin）、`userId`、字符串 `orgId`、`passwordEnv`（优先；密码经环境变量注入）或仅保存在私有本机配置的 `password`。可用 `--config` 指定文件；只查询机构时不需要 orgId 或密码。可选 `integrationSpec` 指定与目标部署匹配的可信本地 OpenAPI 3.0.x JSON；相对路径以配置文件所在目录解析，须声明已确认 `/dataintegration` 同源网关。默认使用随 Skill 分发的去环境地址快照，并补入已确认的网关前缀。

认证 helper 通过 Restish 调用公开机构查询和登录，检查机构唯一匹配，使用 DF 前端加密算法，生成独立临时会话。公开请求不携带 Token。登录输出 `restish.json` 路径，受保护请求使用 `task` Profile；`gateway.json` 用于 Restish 原生 HTTP 请求，单 API 注册避免同 origin 匹配歧义。禁止输出或手工复制 Token。

## 发现操作

~~~shell
restish --rsh-config "<session>" --rsh-profile task df-integration --help
restish --rsh-config "<session>" --rsh-profile task df-integration save-job --help
~~~

Integration 直接从完整产品 `/api/v1/` 路径生成命令，不维护逐接口操作清单。框架管理、MCP 等内部接口不属于本 Skill。原生参数形态以实际 Help 和契约为准。Frame Swagger 2.0 尚未与对外路由对齐，已确认的 Frame 数据源路径使用 Restish 原生 HTTP 命令；不生成臆造的接口契约。

## 执行与文件传输

`df-call.mjs <session> <read|write> <body-file|-> <response-file> -- <Restish 原生命令及参数>`。`-` 表示不从文件提供 stdin。输入/输出为原始文件描述符，兼容 Windows 和 Linux，避免 Shell 重编码。stdout 与 stderr 分别保存；输出文件须不存在。原生业务参数直接传给 Restish，禁用自动重试、缓存、分页；默认请求超时 30s，可用 `--rsh-timeout` 调整。

示例（具体 Job/Task 请求 DTO 与必填位置参数按契约和 Help 确认）：

~~~shell
node "<skill-dir>/scripts/df-call.mjs" "<session>" read page-request.json page-response.json -- df-integration page-etl-job <org-id>
node "<skill-dir>/scripts/df-call.mjs" "<session>" read job-request.json job-response.json -- df-integration get-job-detail
node "<skill-dir>/scripts/df-call.mjs" "<session>" write job-dto.json save-response.json -- df-integration save-job <org-id>
node "<skill-dir>/scripts/df-call.mjs" "<session>" read - datasource-response.json -- get /portalService/dfDiDatasource/get/<id>
~~~

前两类复杂 JSON 通过 stdin 文件传输，不用 `@file` 重建 JSON DTO。裸长整数与高精度小数仍须在实际输入路径验证；原始响应字节保存不等同于输入精度已验收。二进制下载保持原生输出；上传按真实 multipart 契约使用 Restish 原生 `--rsh-content-type multipart` 和字段/文件参数，先在目标环境核验字段及媒体类型。

契约暂缺或声明与真实调用不符时，可以使用同一 Restish 的原生 `get/post/put/patch/delete/head/options` 与已证实的相对网关路径，仅限 `/dataintegration/api/v1/` 和 `/portalService/dfDiDatasource/`。如确需扩展产品路径，先确认真实路由及授权范围。`--rsh-query`、`--rsh-header`、`--rsh-content-type`、`--rsh-timeout`、`--rsh-max-body-size` 为可用原生长参数；不得覆盖 origin、会话、认证/机构 Header 或输出与重试设置。机构 Query 必须与本次会话一致，位置参数也由调用方核对。`read/write` 是副作用声明，不是服务端授权机制。

CLI 退出码只代表 CLI/HTTP 结果；按真实响应判断业务成功，异步任务必须另查本次运行终态。失败时保留已取得的响应与 stderr，未知结果先回查，不自动重发。

## 结束会话

~~~shell
node "<skill-dir>/scripts/df-auth.mjs" logout "<session>"
~~~

只清理本地临时认证材料，不撤销服务端 Token。异常中断后清理私有目录。真实目标环境的写入、调度、文件导入导出、跨平台及安全边界按场景验收，不以 Mock 或命令可发现代替业务成功。
