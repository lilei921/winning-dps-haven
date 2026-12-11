---
name: df-api-service
description: 调用 DataFactory 原生 API，支持认证、HTTP 请求、原生响应、文件上传下载和可选断言；适用于 DF 研发、资产采集、部署、运行诊断和接口测试。
---

# DF API Service

使用 Node.js 18+ 和 scripts/df-api.mjs，无需额外依赖。

## 接口知识

- [OpenAPI 契约](../../../08-knowledge/df/integration-openapi/README.md)：接口索引、请求响应和模型。
- [API 实测知识](../../../08-knowledge/df/api/README.md)：网关路径、认证、真实报文、调用顺序和副作用。

按 HTTP Method + 完整 Path 定位接口，结合目标版本和实际调用核实契约。不能直接复用样本中的环境 ID、凭据或业务数据。

## 执行方法

1. 配置统一维护在 `.agents/skills/df-api-service/assets/config.json`（已被 Git 忽略）。首次使用时复制同目录的 `config.example.json` 并填写目标服务 origin（baseUrl）、userId、字符串 orgId、passwordEnv（或 password）。使用 hospitals 查询机构时可暂不填 orgId。`.agents` 与 `.claude` 的 Skill 共用该配置，无需重复维护。
2. 根据 assets/request.post.example.json、assets/request.get.example.json 构造请求。普通调用不需要 expect；按需添加断言。
3. 执行以下命令（仓库根目录）：

~~~powershell
node .agents/skills/df-api-service/scripts/df-api.mjs hospitals
node .agents/skills/df-api-service/scripts/df-api.mjs login
node .agents/skills/df-api-service/scripts/df-api.mjs request --request request.json --output response.json
node .agents/skills/df-api-service/scripts/df-api.mjs request --request request.json --show-response --meta-out meta.json
node .agents/skills/df-api-service/scripts/df-api.mjs logout
~~~

默认配置路径相对于脚本所在仓库定位，与当前工作目录无关。特殊环境或测试可通过 `--config` 显式指定其他本地配置。

## 请求与响应

| 字段 | 含义 |
|---|---|
| method, path | GET、POST、PUT、PATCH、DELETE、HEAD、OPTIONS 等 fetch 支持的方法；同源相对网关路径 |
| effect | read 或 write，按接口实际副作用声明 |
| query, headers | Query 标量/数组；扩展请求头 |
| body | 内联 JSON |
| bodyFile | 原样发送的请求文件，默认 JSON；其他格式通过 headers 指定 Content-Type |
| multipart | 表单字段，可用数组重复同名字段；文件对象如 {"file":"job.xlsx","contentType":"application/octet-stream"} |
| auth | 默认 df；契约要求无需 DF 登录时使用 none |
| timeoutMs | 请求超时，默认 30000 毫秒 |
| responseType | auto（默认）、json、text 或 binary |
| expect | 可选 status、success、fields（点分字段路径与类型） |
| requestSample, responseSample | 可选 JSON 结构样本，只检查存在性及类型，不代表完整契约 |

body、bodyFile、multipart 三选一；文件字段和样本路径相对于请求 JSON。内联配置中的 `${orgId}` 使用当前机构 ID。Multipart boundary 由客户端生成，上传字段和编码以实际契约为准。DF 默认认证自动设置 Authorization 和机构头；Token 复用保存在本地配置中，logout 仅删除本地缓存。只读 DF 请求遇 401 最多重新登录并重试一次；显式 expect.status=401 时不重试。

--output 保存响应正文字节（HTTP 客户端解压后，不经过 JSON 重序列化；JSON、文本、Excel 等均可）；--show-response 将文本正文输出到 stdout，二进制请使用 --output；--meta-out 保存状态、响应头及字节数。状态与断言结果输出到 stderr。HTTP 错误及断言失败时仍交付已取得的响应。无状态断言时默认要求 HTTP 2xx；明确期望非 2xx 可用于负向测试。JSON 断言不会改写原始响应。

## 边界

- 在当前任务授权的环境、机构、对象及操作范围内执行。写入、删除、执行及副作用不明的请求声明 write 并传 --allow-write；不自动重试写入。HTTP 方法本身不能判断副作用。
- 保留原生 DTO、字段和值。超出 JavaScript 安全整数范围的数值 JSON 用 bodyFile 原样发送；原生响应直接保存，后续修改使用无损处理，不擅自改变 ID 类型。
- 区分 HTTP、API 业务结果与异步任务终态；回读、运行实例关联、业务判断和交付由调用方按场景负责。
- 配置、Token、原始请求/响应和响应头可能含敏感信息，使用授权位置保存，不提交共享 Git。logout 不等同于服务端撤销会话。
