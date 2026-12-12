# Restish POC：A01–A11

本目录集中保存 Restish 2.3.0 的验证脚本、合成 OpenAPI 契约、复现说明和结果报告。测试只访问 `127.0.0.1:18081`、`127.0.0.1:18082` 两个临时 Mock，不读取真实 DF 配置，不发送真实凭据。

## 前置条件

- Python 3.10+，仅使用标准库。
- Restish 2.3.0 已加入 `PATH`，或通过 `RESTISH_BIN` 指定可执行文件。
- 本机 18081、18082 端口空闲。
- 从仓库根目录执行，原始 DF 快照位于 `08-knowledge/df/`。

## 执行

```sh
# A01-A05；非 Linux 环境会将 Linux 项记录为 BLOCKED
python -X utf8 00-docs/references/restish-poc/run_poc.py --suite all

# 只验证 A01 契约加载
python -X utf8 00-docs/references/restish-poc/run_poc.py --suite a01

# 只验证 A02-A05
python -X utf8 00-docs/references/restish-poc/run_poc.py --suite a02-a05

# A06-A11；任一 FAIL 返回非零状态
python -X utf8 00-docs/references/restish-poc/run_a06_a11.py

# A06 独立客户端隔离诊断
python -X utf8 00-docs/references/restish-poc/diagnose_a06.py
```

Windows PowerShell 可直接执行相同命令。测试脚本会启动并在结束时关闭两个 Mock；任何 `FAIL` 都代表实际验收未通过，不能仅因脚本成功运行就视为通过。

## 文件职责

- `convert_swagger2.py`：将 Frame Swagger 2.0 快照确定性转换为 POC 专用 OpenAPI 3.0.3；不修改原始快照。
- `run_poc.py`：公共 Mock/Restish 执行能力及 A01–A05 验证。
- `run_a06_a11.py`：DTO、文件、错误、安全和 Agent 执行边界验证。
- `diagnose_a06.py`：用 Restish、curl 和 Python 原样字节发送交叉定位 A06。
- `agent_exec.py`：A11 的最薄操作 allowlist 执行入口，不透传任意 Restish 全局参数。
- `forbidden_helper.py`：A10 的合成 helper；只有远程契约非法触发本地执行时才会创建 marker。
- `fixtures/`：所有合成 OpenAPI 契约，不包含真实患者、账号或 Token。
- `generated/`：本机绝对路径配置、转换契约和合成输入，不入库。
- `evidence/`：退出码、stdout/stderr、实际请求、文件和 DTO hash，不入库。

## 结果与边界

- [A01–A05 结果](2026-12-12-openapi-cli-a01-a05-results.md)
- [A06–A11 结果](2026-12-12-openapi-cli-a06-a11-results.md)

A04/A10/A11 中的 Header 和 Token 都是合成值，不代表 DF 真实认证已经验证。A11 的 allowlist 是 POC 最薄执行入口，不是 Restish 内置权限，也不能替代服务端授权。Frame 临时转换不代表产品对外路由已修正。

当前 A06 的 `@file` 长整数精确保留验证失败，A05 Linux 尚未执行，因此 A 组和 P0 门槛尚未通过。
