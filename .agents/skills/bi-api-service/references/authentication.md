# 认证与会话

Server 契约中的认证入口包括（Swagger 内部路径以 `/api/v1/` 开头；经 `8090` 前端网关访问时，`/prod-api/<path>` 重写为后端 `/api/v1/<path>`）：

| Method | Swagger Path | 用途 | 核实状态 |
| --- | --- | --- | --- |
| GET | /api/v1/auth/password-key | 获取一次性登录 RSA 公钥与 `keyId` | 已实测（`8090/prod-api/auth/password-key` 与 `15004` 均 HTTP 200） |
| GET | /api/v1/auth/getUserOrgList | 按 `userName` 查询用户可登录机构列表 | 已实测（公开免登录，返回 `orgid`、`orgName`、`isManagementAuthority`） |
| GET | /api/v1/auth/session | HttpOnly Cookie 会话探针（不返回 Token） | 已实测（返回 `authenticated` 布尔值） |
| POST | /api/v1/auth/loginRsa | PC 端主登录入口（`RSA-OAEP-SHA256`） | 前端源码已核实；目标环境启用了图形验证码校验 |
| POST | /api/v1/auth/login | 旧登录入口 | 仅契约声明；前端注释明确新登录不回退旧 AES 登录 |
| POST | /api/v1/auth/loginUnencrypted | 非加密登录入口 | 未核实，未经授权不使用 |
| POST | /api/v1/auth/switchOrg | 切换机构 | 仅契约与前端源码声明，待实测 |
| GET | /api/v1/auth/getUserByToken | 获取当前登录用户信息与机构 | 已实测（`8090` 网关与 `15004` 直连、Cookie 与 Bearer 双模式均 PASS） |
| POST | /api/v1/auth/logout | 注销远端会话 | 仅契约与前端源码声明，待实测 |

## 已核实的前端认证协议（依据 `172.17.1.163:8090` 前端源码）

1. **密码加密**：每次提交重新调用 `GET /prod-api/auth/password-key` 获取 `{ keyId, publicKey }`（SPKI DER Base64），使用 **`RSA-OAEP` + `SHA-256`（`MGF1-SHA256`）** 加密 UTF-8 密码并 Base64 编码，提交至 `POST /prod-api/auth/loginRsa`（字段含 `username`、`password`、`keyId`、`orgId`、`isManagerOrgFlag`，启用验证码时还需 `code`、`uuid`）。
2. **认证请求头与会话 Cookie（已真机实测 PASS）**：与 DF（`Authorization: datafactory@<token>`）不同，BI 支持以下两种已实测鉴权方式，且同一会话 JWT 在 `8090` 统一网关、直连 `16002`（Metric）与直连 `15004`（Server）之间通用：
   - **Bearer Token 模式（推荐，API/Restish 标准）**：`Authorization: Bearer <jwt>`（存在 `plat_token` 时同时携带 `plat-token`，默认附带 `X-LOCALE: zh_CN`）。
   - **浏览器会话 Cookie 模式**：页面刷新后前端不发送 `Authorization` 头，改由浏览器自动携带 `WiNEX_BI_SESSION_<port>`（如 `WiNEX_BI_SESSION_15004`）与 `WiNEX_BI_PLAT_SESSION_<port>`。其实测值为 `v1.<base64(jwt)>` 封装格式；`bi-auth.mjs session` 原生兼容裸 JWT、`Bearer <jwt>` 以及直接粘贴该 `v1.<base64(jwt)>` Cookie 值（自动解码为标准 JWT 注入 `Authorization: Bearer`）。
3. **业务响应判定**：包含 `success` 字段的接口以 `success === true` 为准（HTTP 状态常为 200）；失败详情见 `errorDetail.{code, message, detailMsg}`。
4. **已知边界与实测阻塞**：
   - 目标环境 `POST /prod-api/auth/loginRsa` 启用了图形验证码（`/prod-api/captchaImage`）且有失败次数限制。**严禁自动识别、破解或绕过验证码**。
   - Server 契约中的 `POST /api/v1/auth/tools/accessToken` 已在授权下对明文与前端标准 AES-256-CBC 密文各测试一次，均返回 `10052: 验证失败-5！`，不可直接作为免验证码登录入口。

## 任务会话管理（`scripts/bi-auth.mjs`）

所有会话配置均生成在 OS 临时目录（`bi-restish-*`），文件权限强制 `0600`（满足 Restish 2.3.0 校验要求）：

1. **查询机构（公开免登录）**：
   ```shell
   node "<skill-dir>/scripts/bi-auth.mjs" orgs --config "<task-config.json>"
   ```
2. **令牌注入模式（推荐，兼容已开启图形验证码的环境）**：在外部正规登录（如浏览器完成验证码登录）后，仅通过环境变量注入临时令牌——支持直接传入 `Authorization` 里的 `Bearer` JWT，或直接传入 Chrome DevTools → Application → Cookies 中 `WiNEX_BI_SESSION_<port>` 的 `v1.<base64(jwt)>` 原始值（勿通过命令行参数传入，勿写入仓库）：
   ```shell
   export BI_ACCESS_TOKEN="<token>"
   # 如存在 plat_token：export BI_PLAT_TOKEN="<plat-token>"
   export BI_SESSION="$(node "<skill-dir>/scripts/bi-auth.mjs" session --config "<task-config.json>")"
   ```
   建立会话后，应优先用 `bi-call.mjs` 调用 `get /prod-api/auth/getUserByToken` 回验实际用户与机构上下文，再按需验证 Metric 与 Server 双服务权限。
3. **RSA 登录模式**（仅限已确认关闭图形验证码的环境，或人工提供 `--code` 与 `--uuid`）：
   ```shell
   export BI_PASSWORD="<password>"
   export BI_SESSION="$(node "<skill-dir>/scripts/bi-auth.mjs" login --config "<task-config.json>")"
   ```
4. **清理与注销**：任务结束或异常中断后执行清理；仅确认会话归属本任务且需要使远端 Token 失效时追加 `--remote`：
   ```shell
   node "<skill-dir>/scripts/bi-auth.mjs" logout "$BI_SESSION" [--remote]
   ```

不提交真实配置、凭据、Cookie 或 Token 至共享 Git；不将 Token 或包含明文数据库密码的响应（如 `/prod-api/dvDataSource/listAll`）打印到对话。
