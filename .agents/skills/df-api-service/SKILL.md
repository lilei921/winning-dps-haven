---
name: df-api-service
description: 根据 Haven 中 08-knowledge/df/api 的接口文档，登录 DataFactory 并以可配置用例验证指定 HTTP 请求和响应；适用于接口复测、入参及返回结构核对。
---

# DataFactory HTTP 接口测试

使用 Node.js 18+ 和 `scripts/http-test.mjs`，无需安装依赖。仓库内 Skill 为候选资产，不代表已安装或现场验证。

1. 先读目标 `08-knowledge/df/api/` 中的 README、请求和响应样本，确定方法、完整网关路径、query、请求体、认证、预期结果和副作用。历史样本中的 ID、密码、脱敏值和业务数据不能直接当作当前环境有效值。
2. 将 `assets/config.example.json` 复制为仓库外的本地配置文件（下例以 `C:/temp/df-api-service.local.json` 为例），填写 `baseUrl`、`userId`、`orgId`，通过 `password` 或 `passwordEnv` 提供密码。`baseUrl` 必须是无路径的 HTTP(S) 服务地址。不要将含凭据的配置提交到仓库。可先运行 `hospitals` 查询机构；配置中的 `orgId` 必填，未知时可先填占位值，查询后替换。
3. 根据 `assets/case.example.json` 创建用例，声明 `effect: "read"` 或 `effect: "write"`，填写实际请求、可选的请求结构样本 `requestSample` 和响应结构样本 `responseSample`（相对用例文件路径），以及期望 HTTP 状态、业务 success 和字段类型。样本只验证字段的存在性和非 null 值的类型，不代表完整接口契约；空数组不验证元素，null 不限制类型。对二进制响应使用 `responseType: "binary"`。GET 用例可参考 `assets/case.get.example.json`：用 `query` 传参、不设 `body`。
4. 在仓库根目录执行：

```powershell
node .agents/skills/df-api-service/scripts/http-test.mjs hospitals --config C:/temp/df-api-service.local.json
node .agents/skills/df-api-service/scripts/http-test.mjs login --config C:/temp/df-api-service.local.json
node .agents/skills/df-api-service/scripts/http-test.mjs run --config C:/temp/df-api-service.local.json --case path/to/case.json
node .agents/skills/df-api-service/scripts/http-test.mjs run --config C:/temp/df-api-service.local.json --case path/to/case.json --show-response --response-out C:/temp/response.json
```

`run` 支持任意 HTTP 方法：GET/HEAD 通过 `query` 传参且不能带 `body`，POST 等在 `body` 中传 JSON。`--show-response` 打印响应正文；`--response-out <文件>` 保存响应正文（JSON 格式化，二进制按原始字节）。两者可同时使用，且在断言失败时也会输出，便于串联请求和排查；响应可能含敏感数据，默认不打印，请勿把输出或保存文件提交到仓库。

`run` 复用配置文件 `auth` 中与当前服务、用户和机构匹配的 token；距离到期不足一分钟、有效期不可解析或身份不匹配时重新登录并更新配置。只读用例遇到 HTTP 401 时，无论响应格式如何，最多重新登录并重试一次；写入用例不自动重试。`login` 强制重新登录并更新配置；`logout` 从配置中删除 `auth`，不使服务端 token 失效。配置文件包含 token，须保存在仓库外并限制访问。`hospitals` 会输出机构 ID 和名称；其他命令通常只输出检查结果及字段路径，除非显式使用上述响应输出参数。

`run` 只执行指定用例，支持任意相对网关路径、GET/POST 等方法、query 和 JSON 请求体，以覆盖目录中包括嵌套和多操作文档的接口。对写入、删除、调试和调度，先核对并获得目标环境、机构及目标对象的明确授权，准备回读和清理方案；用例必须声明 `effect: "write"` 并传入 `--allow-write`，调用后按接口文档回读。对于副作用不确定的接口按 write 处理。`effect` 由用例作者声明，脚本无法判断实际副作用。读取请求体的资源引用、数据库或作业 ID 必须替换成现场值。

用例结果为 PASS 表示本次请求满足列出的检查，并不证明接口所有参数或后续异步任务成功。结构样本来自单次快照时，动态字段和不同数据导致的差异需人工判断；未执行的用例不算通过。HTTP 或断言不符返回非零退出码。不要把敏感响应保存到仓库。
