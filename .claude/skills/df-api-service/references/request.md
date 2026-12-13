# 请求与响应

执行入口为 `scripts/df-api.mjs`；职责及通用执行边界见 [SKILL.md](../SKILL.md)。以下为本入口支持的参数及传输方式。

## 配置及路径

默认读取 Skill 自身 `assets/config.json`，可通过 `--config` 指定其他配置。配置包含 baseUrl、userId、orgId、passwordEnv（或本地 password）；仅查询机构时可暂不填 orgId。命令行相对文件路径以当前工作目录为准。

## 请求参数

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

## 请求体及认证

body、bodyFile、multipart 三选一；文件字段和样本路径相对于请求 JSON。内联配置中的 `${orgId}` 使用当前机构 ID。Multipart boundary 由客户端生成，上传字段和编码以实际契约为准。DF 默认认证自动设置 Authorization 和机构头；Token 复用保存在本地配置中，logout 仅删除本地缓存，不撤销服务端会话。只读 DF 请求遇 401 最多重新登录并重试一次；显式 expect.status=401 时不重试。


超出 JavaScript 安全整数范围的数值 JSON 使用 bodyFile 原样发送；解析或修改原生响应时采用无损方式。

## 响应及断言

--output 保存响应正文字节（HTTP 客户端解压后，不经过 JSON 重序列化；JSON、文本、Excel 等均可）；--show-response 将文本正文输出到 stdout，二进制请使用 --output；--meta-out 保存状态、响应头及字节数。状态与断言结果输出到 stderr。HTTP 错误及断言失败时仍交付已取得的响应。无状态断言时默认要求 HTTP 2xx；明确期望非 2xx 可用于负向测试。JSON 断言不会改写原始响应。


~~~shell
node "<skill-dir>/scripts/df-api.mjs" request --request request.json --show-response --meta-out meta.json
~~~
