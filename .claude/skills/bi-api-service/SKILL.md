---
name: bi-api-service
description: 基于 BI Metric、Server 原生契约和 Restish 发现及执行 BI API，适用于认证、指标、口径、加工、模型、计算、画布、组件、页面及文件传输。
---

# bi-api-service（经 Restish 暴露的 BI API 工具箱）

本 Skill 提供 BI 原生 API（Metric 1229 操作 + Server 607 操作）的离线契约发现、单接口 Schema 透视、会话隔离与基于官方 Restish 2.3.0 的原生字节调用能力。认证与会话由 `bi-auth.mjs` 负责，业务执行经 `bi-call.mjs` 安全壳透传原生命令与字节流；独立使用不依赖 Haven Workspace。

> 按功能域查阅全部实测接口、副作用与坑点：[references/README.md](references/README.md)<br>
> 离线检索与文档一致性校验：`node "<skill-dir>/scripts/bi-catalog.mjs" lookup <keyword>` / `inspect <metric|server> <method> <path>` / `--check`

## 高频暴露 API 与脚本速查

完成会话建立（推荐 `export BI_ACCESS_TOKEN="<token-or-v1-cookie>" && export BI_SESSION="$(node "<skill-dir>/scripts/bi-auth.mjs" session --config <task-config.json>)"`）后，统一经 `bi-call.mjs "$BI_SESSION" <body-file|-> <response-file> -- <命令>` 调用（无请求体传 `-`）：

| 命令（脚本 / Restish 网关路径） | 服务 | 类型 | 作用 | 示例 |
| --- | --- | --- | --- | --- |
| `bi-auth.mjs orgs` | Server | 公开只读 | 查询用户可登录机构列表 | `node "<skill-dir>/scripts/bi-auth.mjs" orgs --config cfg.json` |
| `bi-auth.mjs session` | 网关/双服务 | 会话 | 从环境变量注入 JWT 或 `v1.` Cookie 建立隔离会话 | `BI_SESSION="$(node "<skill-dir>/scripts/bi-auth.mjs" session --config cfg.json)"` |
| `bi-auth.mjs verify` | Server | 只读 | 脱敏回验当前会话身份与机构 | `node "<skill-dir>/scripts/bi-auth.mjs" verify "$BI_SESSION"` |
| `bi-auth.mjs login` | Server | 认证 | RSA-OAEP-SHA256 登录（仅免验证码或显式提供验证码） | `BI_SESSION="$(node "<skill-dir>/scripts/bi-auth.mjs" login --config cfg.json)"` |
| `bi-auth.mjs logout` | 本地/Server | 清理 | 清理临时会话（加 `--remote` 同步远端注销） | `node "<skill-dir>/scripts/bi-auth.mjs" logout "$BI_SESSION"` |
| `get /prod-api/auth/getUserByToken` | Server | 只读 | 查询当前登录用户与机构 | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" - out.json -- get /prod-api/auth/getUserByToken` |
| `get /prod-api/auth/getRouters` | Server | 只读 | 查询用户可见菜单与报表路由 | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" - out.json -- get /prod-api/auth/getRouters` |
| `post /prod-api/appIndicator/v2/queryIndicatorList` | Metric | 只读 | 分页检索指标列表 | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" q.json out.json -- post /prod-api/appIndicator/v2/queryIndicatorList -c application/json` |
| `get /prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode` | Metric | 只读 | 按业务编码查指标详情与口径 | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" - out.json -- get "/prod-api/appIndicator/v2/queryIndicatorDetailByBusinessCode?indicatorBusinessCode=..."` |
| `get /prod-api/appIndicator/getCaliberDefineDetail` | Metric | 只读 | 按口径编码查口径定义 | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" - out.json -- get "/prod-api/appIndicator/getCaliberDefineDetail?caliberCode=..."` |
| `post /prod-api/appIndicator/v2/saveIndicatorInfo` | Metric | 写入 | 保存指标与口径明细（`IndicatorInfoNewReq`） | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" dto.json out.json -- post /prod-api/appIndicator/v2/saveIndicatorInfo -c application/json` |
| `post /prod-api/appIndicator/v3/deliverGuide/trial-runs` | Metric | 高危执行 | 发起专业级异步试算（须传 `sysCode`+`reportId`+非空 `caliberCodes`） | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" req.json out.json -- post /prod-api/appIndicator/v3/deliverGuide/trial-runs -c application/json` |
| `post /prod-api/dvDataModel/list` | Server | 只读 | 分页查询数据模型列表（非 `/pageList`） | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" q.json out.json -- post /prod-api/dvDataModel/list -c application/json` |
| `post /prod-api/dvDataModel/cal` / `paraCal` | Server | 只读/计算 | 单模型计算 / 批量画布组件计算 | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" req.json out.json -- post /prod-api/dvDataModel/cal -c application/json` |
| `get /prod-api/report/get/{id}` | Server | 只读 | 查询报表元数据（`screenIds`、`linkFilterId`） | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" - out.json -- get /prod-api/report/get/<reportId>` |
| `get /prod-api/screen/get/{id}` | Server | 只读 | 查询画布定义与组件 `config` | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" - out.json -- get /prod-api/screen/get/<screenId>` |
| `post /prod-api/screen/saveAllInfo` | Server | 写入 | 保存画布及组件实例（`DvScreenSaveDto`） | `node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" dto.json out.json -- post /prod-api/screen/saveAllInfo -c application/json` |

> 全部 7 个功能域（认证、指标、口径、加工、计算/试算、数据模型、画布/页面）的完整接口表、副作用与已知坑点见 [references/README.md](references/README.md)。

## 离线发现与参数查询

BI 两份契约存在大量重复 `operationId`（Restish 会生成 `dv-1..dv-392` 等数字后缀命令且 `--help` 不显示 HTTP Path），不要盲选带后缀命令；优先用 `bi-catalog.mjs` 精确定位路径与请求体 Schema：

```shell
node "<skill-dir>/scripts/bi-catalog.mjs" lookup dvDataModel --service server
node "<skill-dir>/scripts/bi-catalog.mjs" inspect metric post /prod-api/appIndicator/v2/saveIndicatorInfo
node "<skill-dir>/scripts/bi-catalog.mjs" --check
```

## 通用调用约定

1. **会话隔离与权限 `0600`**：统一经 `bi-auth.mjs` 在 OS 临时目录建立 `0600` 会话配置（满足 Restish 2.3.0 强制要求）；同一 JWT 经实测在 `8090` 网关、直连 `16002` Metric 与直连 `15004` Server 通用。开启图形验证码的环境通过 `BI_ACCESS_TOKEN`（兼容 `Bearer` JWT 与浏览器 `WiNEX_BI_SESSION_<port>` 的 `v1.<base64(jwt)>` 原值）注入，**严禁破解或绕过验证码**。
2. **统一经 `bi-call.mjs` 执行**：强制 `--rsh-retry 0 --rsh-no-cache --rsh-no-paginate`，自动过滤 `RSH_*` 与密钥环境变量，校验 `/prod-api/` 网关范围并拦截覆盖 `Authorization` / `plat-token` / `Cookie` 等受保护 Header，stdout 与 `.stderr` 以 `wx` 模式分别落盘。
3. **三层结果判定与防重发**：BI 业务失败和 401 常返回 HTTP 200（退出码 0），必须检查响应 JSON 的 `success === true`（错误看 `errorDetail`）；异步试算提交成功不代表执行终态。写入、删除（含高危 GET）、执行结果未知时先回查，**绝不自动重发**。
4. **大整数 ID 与 JSON 字符串保真**：请求体通过 `<body-file>` 经 `stdin` 直传，**不用 `@file`、不传 `-o json`**；保留雪花 ID 字符串类型及 `screen.config` / `dependIndexJson` 原生 JSON 字符串类型。
5. **二进制与敏感信息保护**：导出 ZIP 落盘至私有路径保留原始字节；严禁将 Token、密码、真实配置或含数据库明文凭据的响应（如 `dvDataSource/listAll`）打印到对话或提交至共享 Git。
