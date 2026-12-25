# Restish 调用方法

## 任务准备

官方 Restish 2.3.0、Node.js 18+，任务提供的 DF 网关、账号、机构、可信契约、授权范围及私有文件目录。真实调用的网络出站范围由任务启动机制或运行环境保证仅允许目标 origin（包括重定向的目的地）；Restish 会跟随重定向，路径校验不替代网络边界。运行条件未具备时，阻塞受影响的真实调用。

默认读取 Skill 自身 `assets/config.json`（[模板](../assets/config.example.json)）；可用 `--config` 指定任务专用文件。`baseUrl` 为 HTTP(S) 网关 origin，`userId`、字符串 `orgId`、`passwordEnv` 为任务账号信息；密码经环境变量注入，或使用仅保存在本机私有配置的 `password`。可选 `integrationSpec` 指定匹配目标部署的可信本地 OpenAPI 3.0.x JSON，路径相对于配置文件；产品契约须声明已确认同源 `/dataintegration` 网关。默认使用 Skill 内置快照。

## 过程文件

配置、请求、响应及错误按任务需要保存在获准的私有目录，路径与命名由调用方确定；确保输出文件不覆盖已有证据，敏感文件不进入共享 Git，实际访问权限由运行环境保护。使用 Haven 时可选择已忽略的 `.cache/df-api-service/`，无需依赖项目目录或固定目录层级。

Restish 登录会话由 helper 保存在 OS 临时目录 `df-restish-*`。

## 认证与会话

~~~shell
node "<skill-dir>/scripts/df-auth.mjs" login
# 使用任务专用配置文件时：
node "<skill-dir>/scripts/df-auth.mjs" login --config /path/to/config.json
~~~

仅在尚未确定机构时，先运行 `node "<skill-dir>/scripts/df-auth.mjs" hospitals`（不需要 orgId 或密码）；登录已包含机构查询、匹配和 DF 前端密码加密，不需要重复查询。登录输出当前任务 `restish.json` 的绝对路径（下文 `<session>`）；helper 准备受保护的 Profile，公开认证调用不携带 Token。`<skill-dir>` 为当前实际安装目录。切换环境、机构或身份时重新登录。

## 发现操作与命令目录

高频及已实测接口的精确命令已直接标注在各功能域表的 `Restish 命令` 列（入口见 [README.md](README.md)），全量 Integration 顶层可见命令快照见 [catalog.md](catalog.md)。**注意：单命令 `--help` 不显示 HTTP 路由 Path**；使用外部 `integrationSpec`、目标环境版本不同，或调用带数字后缀（如 `-1`）的重名写命令前，必须先通过顶层 `df-integration --help` 按 Path 核对命令映射，再查看单条命令的完整参数、Body 示例与响应 Schema：

~~~shell
restish --rsh-config "<session>" --rsh-profile task df-integration --help
restish --rsh-config "<session>" --rsh-profile task df-integration --help | grep -i "updateRemark"
restish --rsh-config "<session>" --rsh-profile task df-integration save-job --help
~~~

升级或切换 OpenAPI 契约后，可离线刷新全量命令快照并自动校验全部文档中的命令与路由映射：

~~~shell
node "<skill-dir>/scripts/df-catalog.mjs"
# 校验 SKILL.md 与 references/*.md 中的命令名及表格路由是否与当前契约一致：
node "<skill-dir>/scripts/df-catalog.mjs" --check
# 使用外部契约生成或校验（离线模式自动忽略采集环境 servers，不写入真实地址）：
node "<skill-dir>/scripts/df-catalog.mjs" --spec /path/to/openapi.json --output /tmp/catalog.md
node "<skill-dir>/scripts/df-catalog.mjs" --check --spec /path/to/openapi.json
~~~

Integration 采用 `/api/v1/` 产品契约生成命令。Frame 数据源及少量未收录于 OpenAPI 的接口使用已确认的相对路径与 Restish 原生 HTTP 命令。命令、业务参数及实际副作用以 Help、契约和对应功能域知识为准。

## 执行请求并保存原生结果

`df-call.mjs <session> <body-file|-> <response-file> -- <Restish 原生命令及参数>`。`-` 表示不提供 stdin；输入和响应以文件描述符传输，stdout 与 stderr 分开保存，输出路径须不存在。

~~~shell
node "<skill-dir>/scripts/df-call.mjs" "<session>" page-request.json page-response.json -- df-integration page-etl-job <org-id>
node "<skill-dir>/scripts/df-call.mjs" "<session>" job-request.json job-response.json -- df-integration get-job-detail
node "<skill-dir>/scripts/df-call.mjs" "<session>" job-dto.json save-response.json -- df-integration save-job <org-id>
node "<skill-dir>/scripts/df-call.mjs" "<session>" - datasource-response.json -- get /portalService/dfDiDatasource/get/<id>
~~~

复杂 JSON 通过 stdin 文件传输；`@file` 对裸长整数存在精度风险。字符串 ID 保持字符串，涉及超安全整数或精确小数时依据实际传输证据，不擅自修改类型。下载保留原生字节；Multipart 文件上传时 `<body-file>` 传 `-`，通过 Restish 原生 `-c multipart/form-data "<field>:@<file>"` 传递（不可手工拼接 multipart 原始字节经 stdin 传入，详见 [upgrade.md](upgrade.md)）。

契约与实际调用不符时，可使用 Restish 原生 HTTP Method 和已确认的相对路径（`/dataintegration/api/v1/`、`/portalService/dfDiDatasource/`）。调用入口仅保留当前任务会话、原生响应与单次请求的保护：禁止覆盖认证/机构 Header、目标 origin、Profile、输出格式或重试；禁用缓存、自动分页与重放，默认超时 30s。常用原生请求参数支持 `-H`/`--rsh-header`、`-q`/`--rsh-query`、`-c`/`--rsh-content-type`、`-t`/`--rsh-timeout`（独立值或等号），以及 `--rsh-validate`、`--rsh-ca-cert`、`--rsh-max-body-size`。业务长参数由 Restish 解析；生成命令的机构位置参数与 DTO 内机构由调用方根据会话核对，服务端授权为最终边界。

CLI 退出码与 DF 业务成功分别判断；HTTP 200 不代表业务成功。失败保留已取得的原始响应和 stderr；401、超时或结果未知时先核实状态，必要时重新认证，不自动重发。

## 会话生命周期

同一任务、环境、机构和身份内复用会话。任务结束或异常中断后，默认使用以下命令清理不再需要的本地认证材料；明确要求继续保留当前会话时，仅在获准的受保护私有位置保留，不跨任务复用 Token。过程证据按任务要求独立保存。

~~~shell
node "<skill-dir>/scripts/df-auth.mjs" logout "<session>"
~~~

`logout` 只清理本地临时认证材料，不撤销服务端 Token。异常中断无法即时执行清理时，由调用方或运行环境在恢复后处理残留会话。
