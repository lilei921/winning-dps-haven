# Restish 调用方法

## 任务准备

官方 Restish 2.3.0、Node.js 18+，任务提供的 DF 网关、账号、机构、可信契约、授权范围及私有文件目录。真实调用的网络出站范围由任务启动机制或运行环境保证仅允许目标 origin（包括重定向的目的地）；Restish 会跟随重定向，路径校验不替代网络边界。运行条件未具备时，阻塞受影响的真实调用。

默认读取 Skill 自身 `assets/config.json`（[模板](../assets/config.example.json)）；可用 `--config` 指定任务专用文件。`baseUrl` 为 HTTP(S) 网关 origin，`userId`、字符串 `orgId`、`passwordEnv` 为任务账号信息；密码经环境变量注入，或使用仅保存在本机私有配置的 `password`。可选 `integrationSpec` 指定匹配目标部署的可信本地 OpenAPI 3.0.x JSON，路径相对于配置文件；产品契约须声明已确认同源 `/dataintegration` 网关。默认使用 Skill 内置快照。

## 过程文件目录

配置、请求、响应及错误等过程文件统一放入项目 `.cache/df-api-service/`，并确认 `.cache` 已被 Git 忽略。新调用采用以下结构，既有平铺文件可保留：

~~~text
.cache/df-api-service/
├── config/
│   └── <env>_<org-id>.json
└── <env>/
    └── <org-id>/
        └── <yyyyMMdd>/
            └── <UTC时间>_<operation>_<对象ID>/
                ├── request.json
                ├── response.json
                └── response.json.stderr
~~~

环境使用简短稳定的别名，不直接使用完整 URL；机构使用字符串 `orgId`，避免机构重名、改名或路径特殊字符。每次调用使用独立的 `<UTC时间>_<operation>_<对象ID>` 目录，时间格式为 `yyyyMMddTHHmmssZ`；列表等无单对象 ID 的操作可省略对象 ID 或使用后缀 `list`。请求和响应固定命名为 `request.json`、`response.json`，重复调用不得覆盖历史文件。原始响应可能包含密码密文及其他敏感字段，只能存放在授权的私有位置。

Restish 登录会话仍由 helper 保存在 OS 临时目录 `df-restish-*`，不混入业务过程文件目录。

## 认证与会话

~~~shell
node "<skill-dir>/scripts/df-auth.mjs" login
~~~

仅在尚未确定机构时，先运行 `node "<skill-dir>/scripts/df-auth.mjs" hospitals`（不需要 orgId 或密码）；登录已包含机构查询、匹配和 DF 前端密码加密，不需要重复查询。登录输出当前任务 `restish.json` 的绝对路径（下文 `<session>`）；helper 准备受保护的 Profile，公开认证调用不携带 Token。`<skill-dir>` 为当前实际安装目录。切换环境、机构或身份时重新登录。

## 发现操作

~~~shell
restish --rsh-config "<session>" --rsh-profile task df-integration --help
restish --rsh-config "<session>" --rsh-profile task df-integration save-job --help
~~~

Integration 采用 `/api/v1/` 产品契约生成命令。Frame 数据源使用 [已确认的对外路径](datasource.md) 与 Restish 原生 HTTP 命令。命令、业务参数及实际副作用以 Help、契约和对应功能域知识为准。

## 执行请求并保存原生结果

`df-call.mjs <session> <body-file|-> <response-file> -- <Restish 原生命令及参数>`。`-` 表示不提供 stdin；输入和响应以文件描述符传输，stdout 与 stderr 分开保存，输出路径须不存在。

~~~shell
node "<skill-dir>/scripts/df-call.mjs" "<session>" page-request.json page-response.json -- df-integration page-etl-job <org-id>
node "<skill-dir>/scripts/df-call.mjs" "<session>" job-request.json job-response.json -- df-integration get-job-detail
node "<skill-dir>/scripts/df-call.mjs" "<session>" job-dto.json save-response.json -- df-integration save-job <org-id>
node "<skill-dir>/scripts/df-call.mjs" "<session>" - datasource-response.json -- get /portalService/dfDiDatasource/get/<id>
~~~

复杂 JSON 通过 stdin 文件传输；`@file` 对裸长整数存在精度风险。字符串 ID 保持字符串，涉及超安全整数或精确小数时依据实际传输证据，不擅自修改类型。下载保留原生字节；上传按实际 multipart 契约准备字段与文件参数，具体以目标接口验收为准。

契约与实际调用不符时，可使用 Restish 原生 HTTP Method 和已确认的相对路径（`/dataintegration/api/v1/`、`/portalService/dfDiDatasource/`）。调用入口仅保留当前任务会话、原生响应与单次请求的保护：禁止覆盖认证/机构 Header、目标 origin、Profile、输出格式或重试；禁用缓存、自动分页与重放，默认超时 30s。常用原生请求参数支持 `-H`/`--rsh-header`、`-q`/`--rsh-query`、`-c`/`--rsh-content-type`、`-t`/`--rsh-timeout`（独立值或等号），以及 `--rsh-validate`、`--rsh-ca-cert`、`--rsh-max-body-size`。业务长参数由 Restish 解析；生成命令的机构位置参数与 DTO 内机构由调用方根据会话核对，服务端授权为最终边界。

CLI 退出码与 DF 业务成功分别判断；HTTP 200 不代表业务成功。失败保留已取得的原始响应和 stderr；401、超时或结果未知时先核实状态，必要时重新认证，不自动重发。

## 会话保留与清理

默认保留临时认证会话，便于后续检查与复用；任务结束或异常中断后均不自动清理。仅在用户明确要求清理时执行：

~~~shell
node "<skill-dir>/scripts/df-auth.mjs" logout "<session>"
~~~

`logout` 只清理本地临时认证材料，不撤销服务端 Token。
