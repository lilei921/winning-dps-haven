# Restish 调用方法

## 前置约束（已真机核实）

- 必须使用官方 **Restish 2.3.0**。
- **配置文件权限强制 `0600`**：Restish 2.3.0 在 Unix/macOS 上会检查 `--rsh-config` 权限，若对 group/world 可读会直接报错退出（`credentials in config should be kept private (chmod 600)`）。通过 `bi-auth.mjs` / `bi-catalog.mjs` 生成的临时配置均自动设置 `0600`。

## 离线发现与参数查询

1. 优先用 `bi-catalog.mjs` 按路径或关键字检索精确路由（避免在 Restish `--help` 中面对数百个 `dv-1..dv-392` 重名后缀命令）：
   ```shell
   node "<skill-dir>/scripts/bi-catalog.mjs" lookup queryIndicatorList
   node "<skill-dir>/scripts/bi-catalog.mjs" --check
   ```
2. 需要查看某个具体非重名操作的请求体与 Schema 示例时，可创建 `chmod 600` 的临时离线配置（`base_url: "http://127.0.0.1:1"` + 绝对 `spec_files` 路径）执行：
   ```shell
   restish --rsh-config "<discovery-config>" --rsh-profile task bi-metric query-indicator-list-using-post --help
   restish --rsh-config "<discovery-config>" --rsh-profile task bi-server login-rsa-using-post --help
   ```
   注意：Restish 顶层与单命令 `--help` 均不打印原始 HTTP Path，禁止凭猜测调用带数字后缀的命令。

## 任务配置与统一调用壳（`bi-auth.mjs` + `bi-call.mjs`）

将 [config.example.json](../assets/config.example.json) 复制至任务私有路径（如 `assets/config.json`，已加入 `.gitignore`），填写目标环境的 `baseUrl`、`gatewayPrefix`（默认 `/prod-api`）、`username`、`orgId` 及环境变量名，**不要在文件中明文写入真实 Token 或密码**。

```shell
# 1. 建立隔离临时会话（示例为令牌注入模式；免验证码环境可用 login）
export BI_ACCESS_TOKEN="<private-token>"
export BI_SESSION="$(node "<skill-dir>/scripts/bi-auth.mjs" session --config "<task-config.json>")"

# 2. 经 bi-call.mjs 执行原生网关 HTTP 调用（无请求体传 -；输出文件必须尚不存在）
node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" - user.json -- get /prod-api/auth/getUserByToken
node "<skill-dir>/scripts/bi-call.mjs" "$BI_SESSION" req.json ind.json -- post /prod-api/appIndicator/v2/queryIndicatorList -c application/json

# 3. 清理本地临时会话（需同步注销远端会话时追加 --remote）
node "<skill-dir>/scripts/bi-auth.mjs" logout "$BI_SESSION"
```

### 直连服务端点（可选）

仅当任务明确授权直连独立后端端口（或具备匹配目标部署的可信对外 OpenAPI）时，才在任务配置中显式提供 `metricBaseUrl` / `serverBaseUrl`（及可选外部 `metricSpec` / `serverSpec`），此时 `bi-auth.mjs` 会注册对应 `bi-metric` / `bi-server` 服务，允许通过 `bi-call.mjs` 调用 `bi-metric <cmd>` / `bi-server <cmd>`；默认只开放受 `gatewayPrefix` 约束的网关原生 HTTP 调用。

> **真机实测坑点**：原 BI Swagger 声明了 7 个 `securitySchemes`（含 `W-FLOW`、`X-DEBUG` 等非鉴权头），Restish 2.3.0 对声明了 `security` 的生成命令会校验 credential bindings 并报错退出。`bi-auth.mjs` 在生成临时运行时契约时会自动剥离这些冗余 `security` 声明，统一由 `profiles.task.headers` 注入真实会话头（已在 `16002` Metric 与 `15004` Server 直连实测通过）。

## 安全壳约束与原生字节保真

- **会话与环境变量隔离**：`bi-call.mjs` 仅接受 `bi-auth.mjs` 生成的 OS 临时会话（`bi-restish-*`），自动清除 `RSH_*` 与配置的密码/令牌环境变量，拦截对 `Authorization`、`plat-token`、`Cookie`、`Host`、`Proxy-Authorization` 等受保护 Header 的覆盖。
- **固定安全旗标**：自动附加 `--rsh-retry 0 --rsh-no-cache --rsh-no-paginate`（默认 `--rsh-timeout 30s`），禁止开启不安全重试或覆盖 Runtime 参数；stdout 与 `.stderr` 以 `wx` 模式分别落盘至不存在的私有文件。
- **大整数保真**：请求体通过 `<body-file>` 以文件描述符直传 `stdin`，**不使用 `@file`、不传 `-o json`**，避免 64 位长整数（如雪花 ID `detailId` / `screenId` / `reportId`）发生浮点精度损失。
- **三层结果判定与防重发**：BI 业务失败和 401 常返回 HTTP 200（CLI 退出码 0），必须校验响应 JSON 的 `success === true`；异步试算/加工提交成功不代表执行终态。写入、删除、执行结果未知时先回查状态，**绝不自动重发**。
- **敏感材料保护**：严禁把 Token、密码、真实配置文件或含数据库明文凭据的响应输出到对话或提交至共享 Git。
