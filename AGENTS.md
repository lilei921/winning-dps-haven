# Haven Agent 总路由（AGENTS.md）

本文件是仓库面向 Agent 的统一入口与路由地图，**仅负责定位权威路径与串联顺序，不重复抄写各目录正文**。动手前按任务范围按需读取对应文件，不整仓全读。

---

## 1. `01`–`06` 资产分层与双向串联路由

`01`–`06` 按资产归属分治存储、通过跨层关系串联（多对多关系，不靠目录嵌套表达从属）：

| 层级 | 目录入口 | 核心资产与归属 | 上游依赖 / 衔接关系 |
| --- | --- | --- | --- |
| **01 政策** | [01-policies/README.md](01-policies/README.md) | 政策原件、忠实 Markdown、7 列提取、解读与地方差异 | 业务源头（规则见 [08 政策设计](00-docs/design/08-policy-knowledge-and-extraction.md)） |
| **02 指标** | [02-indicators/README.md](02-indicators/README.md) | 指标业务定义、原子/修饰词/维度共享语义、标签需求与校验 | 依据 `01-policies` 条款；输出业务口径与标签需求（规则见 [09 指标设计](00-docs/design/09-indicator-knowledge-and-analysis.md)） |
| **03 源系统** | [03-sources/README.md](03-sources/README.md) | 医院业务系统字典、厂商/产品/版本源表模型与取数事实 | 现实数据约束（规则见 [11 源系统设计](00-docs/design/11-source-system-knowledge.md)） |
| **04 模型** | [04-models/README.md](04-models/README.md) | 数仓表级模型契约（`ods_win60` / `hdw` / `odr`） | 承接 `03-sources`，为 `05-etl` 和 `06-bi` 提供表契约 |
| **05 ETL** | [05-etl/README.md](05-etl/README.md) | 入湖、HDW（GP/MSSQL）、质量指标专项加工与调度配置 | 读 `03-sources`/`04-models`，写 `04-models`，实现 `02-indicators` 标签与口径 |
| **06 BI** | [06-bi/README.md](06-bi/README.md) | BI 指标技术口径、画布与页面配置 | 实现 `02-indicators` 业务指标，查询 `04-models`（ADS/DWS/标签表） |

### 串联检索方向
- **正向影响评估（政策/需求变更 → 工程落地）**：按 `01-policies` → `02-indicators`（先查复用、公式依赖与标签需求）→ 核对 `03-sources` / `04-models` 能力缺口 → 定位 `05-etl` → 核对 `06-bi`。完整交接边界见 [12 政策变更与指标落地生命周期](00-docs/design/12-policy-indicator-lifecycle.md)。
- **反向根因溯源（BI 异常/零值/报错 → 业务与源头）**：按 `06-bi`（核对指标编码与事实表字段）→ `05-etl`（核对 SQL/DF 作业读写逻辑）→ `04-models` / `03-sources`（核对物理表字段与值域）→ `02-indicators` / `01-policies`（核对业务口径与政策原文）。

### 现有端到端最小闭环参考（神经系统 · 癫痫）
- 政策：[01-policies/.../癫痫与惊厥性癫痫持续状态/README.md](01-policies/quality-indicators/national/03-specialty-qc/05-神经系统专业/癫痫与惊厥性癫痫持续状态/README.md)
- 指标与影响分析：[02-indicators/.../癫痫与惊厥性癫痫持续状态/README.md](02-indicators/quality-indicators/specialty-qc/神经系统专业/癫痫与惊厥性癫痫持续状态/README.md)、[癫痫政策影响分析.md](02-indicators/quality-indicators/specialty-qc/神经系统专业/癫痫政策影响分析.md)
- 源表与数仓模型：[03-sources/his/winning/winex/v6.0/](03-sources/his/winning/winex/v6.0/README.md)、[04-models/ods_win60/README.md](04-models/ods_win60/README.md)、[04-models/hdw/README.md](04-models/hdw/README.md)
- 标签前置 ETL：[05-etl/.../神经系统专业/README.md](05-etl/quality-indicators/specialty-qc/神经系统专业/README.md)（`neu_qctag_inp_ep_cse/winning-5x.sql`、`winning-60.sql`）
- BI 溯源实证：[08-knowledge/bi/指标溯源记录-育龄期女性癫痫患者妊娠宣教执行率.md](08-knowledge/bi/指标溯源记录-育龄期女性癫痫患者妊娠宣教执行率.md)

---

## 2. `08-knowledge` 平台与工具必读路由（调用前先读）

`08-knowledge/` 维护跨业务复用的**平台手册、MCP 避坑规则与通用技术方法**。涉及下列平台操作时，**必须先读对应指南再调用工具**：

| 操作场景 | 必读入口 | 重点关注 |
| --- | --- | --- |
| **调用 DataFactory MCP（`df-96` 等）** | [08-knowledge/df/mcp/df-mcp-user-guide.md](08-knowledge/df/mcp/df-mcp-user-guide.md) | 常用操作链路（L260–L271）与真机避坑注意事项（L307–L326）：整份回传、`basic_genId`、静默丢映射、`task_testDf` 日志排查、免密 `task_previewSql` |
| **DF 作业导出与模型化 JSON** | [08-knowledge/df/configuration-schema.md](08-knowledge/df/configuration-schema.md)、[08-knowledge/df/README.md](08-knowledge/df/README.md) | 配置结构规范与原生导出往返约束 |
| **查询 WiNEX 源模型（`wxp-mcp`）** | [08-knowledge/wxp-mcp/wxp-mcp-user-guide.md](08-knowledge/wxp-mcp/wxp-mcp-user-guide.md) | 设计态表/字段/值集/血缘查法（设计态仍须对照现场物理元数据核实） |
| **BI 指标体系、接口与图谱平台** | [08-knowledge/bi/README.md](08-knowledge/bi/README.md)、[08-knowledge/README.md](08-knowledge/README.md) | BI API 梳理、溯源记录与 BI 知识图谱平台资料 |
| **跨作业通用 ETL 方法** | [08-knowledge/technical/etl/README.md](08-knowledge/technical/etl/README.md) | 通用数据加工与研发模式 |
| **环境与机构配置** | [10-config/README.md](10-config/README.md) | 执行环境、目标环境与系统清单（不把真实凭据写入仓库） |

---

## 3. Skill 分布说明

- **运行时已安装 Skill**：`.agents/skills/`（及 `.claude/skills/`），已包含 `df-etl-development`、`9-df-job-auto-config-mcp`、`7-df-job-export`、`1-data-platform-pipeline` 等。
- **候选与设计基线 Skill**：[09-agent-assets/skills/README.md](09-agent-assets/skills/README.md)，包含 [df-etl-development](09-agent-assets/skills/df-etl-development/SKILL.md) 与 [policy-pdf-parser](09-agent-assets/skills/policy-pdf-parser/SKILL.md)；`policy-pdf-parser` 尚未同步到 `.agents/skills/` 前，执行政策专题拆分与解读任务时应主动参考对应 `SKILL.md`。

---

## 4. 硬性约束

1. **区分状态，不伪造结论**：文件存在 ≠ 已审批/已核实；明确区分 `draft`、DF/WxP 快照（`snapshot`）、已核实资产与业务审批状态。
2. **禁止覆写受保护参考资料**：`00-docs/references/` 为受保护参考资料（见 [00-docs/references/README.md](00-docs/references/README.md)），只读不改。
3. **大体积元数据先落盘再过滤**：全库表清单、大 Base64 导出或整包 JSON 避免直接塞进对话上下文。
4. **写操作须显式确认与回读校验**：调用 DF MCP 写入/调试/调度接口前确认目标环境与机构 ID，保存后回读核对。
