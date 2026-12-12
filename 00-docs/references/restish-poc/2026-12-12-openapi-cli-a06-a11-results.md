# Restish POC：A06–A11 验证结果

- 日期：2026-12-12
- 方案：[OpenAPI 驱动的 Agent CLI 方案与验证计划](../discussions/2026-12-12-openapi-cli-runtime.md)
- 环境：Restish 2.3.0；Windows 11 10.0.26300；PowerShell 5.1；Python 3.12.10
- 范围：本机两个 Mock、合成 DTO/文件/凭据；未调用真实 DF
- 结论：**A06 FAIL；A07–A11 PASS。A 组及 P0 门槛未通过，当前不进入真实 DF B 组验证。**

## 1. 结果汇总

| ID | 结果 | 实测结论 |
| --- | --- | --- |
| A06 | **FAIL** | stdin 输入完整保留所有字段和值；`@file` 输入发生长整数精度损失，不满足 DTO 无损门槛。 |
| A07 | PASS | JSON 与 XLSX 经无 filter、无显式 `-o`、无 collection 的 stdout 字节重定向后，SHA-256 与 fixture 完全一致；stderr 为空，XLSX ZIP 结构及合成单元格可读取。 |
| A08 | PASS | multipart 产生两个同名 `files` part；文件名、`application/octet-stream`、各文件 hash 及 `orgId=org-synthetic-1` 全部正确。 |
| A09 | PASS | 401/403/429/500 和超时均非零退出；HTTP 200 业务失败仍退出 0 并保留原始业务响应；默认配置下失败 POST 只请求 1 次；缺少凭据在发送前失败，请求数为 0。 |
| A10 | PASS | 公开操作不发送 Token；受保护操作发送合成 Token；跨 origin Operation server 在请求前阻断；跨端口 redirect 的第二个 origin 未收到 Token；远程契约中的 external-tool 未执行。 |
| A11 | PASS | 两个 API 的命令和认证配置边界独立；最薄 Agent allowlist 拒绝内部管理操作且请求数为 0；错误凭据仍被 Mock 服务端以 403 拒绝。 |

## 2. A06 阻断证据

合成输入同时包含：

- `9007199254740993`
- `9223372036854775807`
- `-9223372036854775808`
- `null`、嵌套数组、未知字段、中文和多行 SQL

最终复跑中，两种输入方式的 HTTP 调用退出码均为 0，但 Mock 无损解析请求体后得到不同结果：

| 字段 | 原始值 | `@./A06-payload.json` | stdin |
| --- | --- | --- | --- |
| `safeInteger` | `9007199254740993` | **`9007199254740992`** | `9007199254740993` |
| `maxInt64` | `9223372036854775807` | **`9223372036854776000`** | `9223372036854775807` |
| `minInt64` | `-9223372036854775808` | **`-9223372036854776000`** | `-9223372036854775808` |

其余字段在两种方式下保持一致。stdin 和文件输入都会重新序列化 JSON，因此字段顺序、空白和原始输入 hash 不同；本项以**解析后的值、类型和完整字段一致**为判定依据，没有要求 JSON 文本逐字节相同。

该结果说明 Restish 2.3.0 的通用 `@file` 路径不能用于承诺原生 DTO 无损。stdin 可作为已验证路径，但方案明确要求文件和 stdin 均验证，不能在未记录决策的情况下把失败项改成 PASS。

### A06 环境与 Python 隔离复测

使用 `diagnose_a06.py` 对同一磁盘文件、同一 Mock 和同一组合成整数进行交叉验证：

| 调用方式 | 长整数是否完整 |
| --- | --- |
| Restish generated `@file` | **否，复现精度损失** |
| Restish generated `@file` + 显式 `application/json` | **否，仍复现** |
| Restish generic HTTP `@file` | **否，复现** |
| Restish generated stdin | 是 |
| Restish generic HTTP stdin | 是 |
| curl `--data-binary @file` | 是 |
| Python `http.client` 原样字节发送 | 是 |

磁盘文件经 Python `json.loads` 解析也与原始值完全一致。因此可以排除 Python JSON 生成、Python Mock 解析和原始 HTTP 传输；问题稳定定位在 **Restish 2.3.0 的 `@file` 结构化请求体解析路径**，显式指定 JSON 不能规避。是否为 Windows 特有的 Restish 行为尚未验证，需在 Linux 复测后才能判断平台范围。

隔离复测原始证据：`evidence/A06-diagnosis.json`。

执行时注意：Windows whole-body 文件参数采用工作目录下的 `@./A06-payload.json`。测试中 `@D:/...` 会被解析为名为 `@D` 的对象字段，而不是文件路径，因此不作为合法的文件调用方式。

## 3. 文件与表单证据

### A07 原始响应

| 响应 | SHA-256 | 结果 |
| --- | --- | --- |
| JSON | `cb5ae3caf925a5166338b4dc123c2b7f4db899e5ac9ab768d682cbcbf86b65b1` | 保存文件与 fixture 逐字节一致 |
| XLSX | `ab3fe3e2045df444cfd00048c753b43d523ce7c9961d4a1eafa8e7a5e0b1f9f1` | 保存文件与 fixture 逐字节一致，ZIP/工作表可读取 |

本项只证明 HTTP 解压后的响应体路径无损，不用于推导请求输入无损。

### A08 multipart

- 输入：`first.txt`（含中文 UTF-8）和 `second.bin`（含 `00`、`ff` 等合成二进制字节）。
- 线上形态：两个 `files` part，文件名和每个文件 SHA-256 均与源文件一致。
- 两个文件 part 均按契约使用 `application/octet-stream`。
- 独立 `orgId` part 的值精确为 `org-synthetic-1`。

## 4. 错误与安全边界

A09 共记录 7 次预期请求：四种 HTTP 错误各 1 次、HTTP 200 业务失败 1 次、超时 1 次、失败 POST 1 次；缺凭据请求为 0。HTTP 状态错误用 `--rsh-retry 0` 做确定性检查，失败 POST 使用默认重试配置，未开启 `--rsh-retry-unsafe`。

**HTTP 200 业务失败退出码仍为 0**，所以 Skill 必须继续执行原生业务码和异步终态断言，不能把 Restish 退出码当作业务成功。

A10 的 redirect 先从 DEV Mock 接收合成 Token，再跳转至 UAT Mock；UAT 收到 1 次请求但未收到 `X-POC-Token`。不可信契约指定的本地 Python helper 没有创建执行 marker，且认证操作在发送前失败。本项只覆盖当前合成场景，不代替真实 DF Token 过期、机构隔离及公开接口测试。

A11 使用 `agent_exec.py` 显式允许两个只读操作，不允许任意 Restish 全局参数透传。内部管理操作虽然存在于 OpenAPI 和 Restish Help，但正式 POC 执行入口拒绝调用。该保护是最薄适配层，不是服务端权限；错误凭据的 403 结果独立证明 Mock 服务端授权仍然生效。

## 5. 证据位置与后续决策

原始结果：`00-docs/references/restish-poc/evidence/results-a06-a11.json`。逐项命令、退出码、stdout/stderr、请求次数、Header、请求体和文件 hash 均保存在本机 `evidence/`，按约定不入 Git。

当前应先处理阻断项：

1. 使用相同 A06 DTO 和 Mock 对照 mcp2cli，或定位并修复 Restish `@file` 数字精度问题后复测；也可正式评估“仅允许 stdin”的约束，但不能直接视为原验收通过。
2. A05 Linux 仍需补测。
3. 在 A 组门槛满足前，不进入需要真实凭据及环境授权的 B 组，不据此确定 Restish 最终选型。
