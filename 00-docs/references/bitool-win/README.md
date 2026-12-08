# 指标运维工具（重构工作区）

**状态：P1 S1 进行中（M1 已达成，2026-11-13）**

- 工作树：`app/`、`tests/`、`scripts/`、`config/`、`docs/`（从基线复制，已纳入 git）
- 只读基线：[`老的文件资料/`](老的文件资料/)（`make baseline-verify` 校验 165 个文件）
- 重构方案：[`重构方案.md`](重构方案.md)
- 重构计划：[`重构计划.md`](重构计划.md)
- 当前进展与决策：[`docs/status/2026-11-13-P0.md`](docs/status/2026-11-13-P0.md)
- API 与角色：[`docs/API.md`](docs/API.md)
- 主工作台界面（v5，支持浅色/深色/跟随系统）：[`docs/design/工作台重新设计-v5.md`](docs/design/工作台重新设计-v5.md)
- 健康检查：`GET /api/health`（version / git / schema / generator / queue）
- 真实环境试点 Runbook：[`docs/pilot-runbook.md`](docs/pilot-runbook.md)
- 密钥管理：[`docs/secrets.md`](docs/secrets.md)

## 快速开始

```bash
make install          # uv + Python 3.12 虚拟环境（.venv）
make check            # lint + 全量测试
make test-quick       # 68 个纯逻辑用例，秒级
make baseline-verify  # 校验老资料只读基线未被修改
```

认证：默认关闭；设置 `METRICS_AUTH_TOKEN`（或 `METRICS_AUTH_TOKENS` / `config/auth_tokens.json` 多令牌）后，`/api/*` 需要 `Authorization: Bearer <token>`（`/api/health` 与静态资源放行）。角色：viewer/operator/reviewer/admin。

Python 版本：3.12（D1 采用计划默认值，`requires-python >=3.11`）。Web 技术栈：stdlib + 原生 ES Modules（D2 默认值）。

## MCP 接口（四端脚本 / 四端结果值）

`mcp_server/` 把「四端脚本」「四端结果值」开放为 MCP 工具，供 Claude Desktop、Cursor 或自研 Agent 调用；
只读，数据来自本机运行中的指标运维工具服务。文档见 [`docs/mcp-server.md`](docs/mcp-server.md)。

```bash
make mcp            # stdio 传输（本机 MCP 客户端）
make mcp-http       # Streamable HTTP（默认 127.0.0.1:8766/mcp，浏览器可直接调用）
make mcp-smoke      # 真实链路冒烟：握手 → 列工具 → 取脚本 → 取结果值
make mcp-demo       # 浏览器 Demo 页面：http://127.0.0.1:8811
```

工具：`metrics_health`、`metrics_list_canvases`、`metrics_list_indicators`、
`metrics_get_four_end_scripts`、`metrics_list_runs`、`metrics_get_four_end_results`。

## 当前基线

| 项 | 值 |
|---|---|
| 全量测试 | **938 passed / 1 skipped / 2 xfailed / 0 failed**（62s） |
| 纯逻辑用例 | 68 passed |
| lint | ruff（E9/F63/F7/F82）通过 |
| 基线校验 | 165 文件与 `baseline.sha256` 一致 |
| 黄金样例 | 3 画布 / 267 指标 SQL 哈希 |
| P0 验收 | `make acceptance` 全 PASS（真实 env-8228） |

2 个 xfailed 是基线生成器行为与测试预期的已知差异，已在测试中标注 `FIXME(P0)`，P0 不改生成器，P1 由 GeneratorAdapter 契约确认后处理。

## 目录约定

- `app/`：现有代码；P0 新代码按方案 4.2 节放到 `app/infra/`、`app/domain/` 等，旧路径保留兼容。
- `tests/fixtures/`：测试夹具；原先依赖仓库根 `source_sql/` 的用例已改为读夹具，禁止再写仓库配置。
- `老的文件资料/`：只读，不直接在其上开发；需要对照时用 diff。

## 只读 Case API（P0-05）

```bash
GET  /api/cases/export?env=&state=   # CSV
GET  /api/cases?env=&system=&state=&q=&limit=&offset=
GET  /api/cases/{case_id}
GET  /api/cases/summary?env=
GET  /api/issues?env=&case_id=&cause=
GET  /api/index/summary
GET  /api/cases/{case_id}/readiness
POST /api/cases/{case_id}/readiness   # 计算 G0–G2 并推进 Case
POST /api/cases/{case_id}/generate|verify|drilldown   # 转调旧端点，按 Case 上下文执行
GET  /api/cases/{case_id}/state
GET  /api/cases/{case_id}/timeline
GET  /api/cases/reconcile?env=
GET  /api/audit?actor=&limit=
GET/POST /api/schedules
POST /api/schedules/tick
GET  /api/alerts?env=
GET  /api/hospital-profile
GET  /api/cases/{id}/profile-audit
POST /api/cases/{id}/assistant/attribution   # body {"use_llm": true} 可选
GET  /api/cases/{id}/assistant/delivery-doc
POST /api/issues/{id}/acknowledge|resolve|reopen|wontfix
POST /api/issues/{id}/evidence
GET/POST /api/cases/{id}/approvals
GET  /api/cases/{id}/delivery
POST /api/cases/{id}/manifest
POST /api/cases/{id}/deliver
POST /api/cases/{id}/package    # ZIP + sha256
GET  /api/cases/{id}/package/download
POST /api/index/rebuild        # {"env": ["env-8228"]} 可选
```

## 下一步（S0 剩余）

1. P0-03 黄金样例（3 个画布的 SQL 哈希 + 状态）。
2. P0-06 Readiness G0–G2（环境/解析/覆盖率）。
4. P0-07 ExecutionGuard 接入 `/api/run-folder`。
5. P0-08 manifest v0、P0-09 验收脚本。

## 索引（P0-04）

```bash
make index                      # 扫描 runtime_data，写入 runtime_data/_control/case_store.sqlite3
python -m app.infra.file_indexer --runtime-root ../bi-canvas-value-tool/runtime_data --db /tmp/case.db --json
```
