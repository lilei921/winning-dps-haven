# BI 产品知识

面向 Human 与 Agent 的 BI 产品技术知识，不保存具体指标、画布或页面实现；实际工程资产见 [BI 研发入口](../../06-bi/README.md)。

BI 是 Haven 核心支撑平台。产品专有功能、版本差异与部署机制等知识按需在此维护；通用数据工程方法见 [technical/](../technical/README.md)。

## 资料归属

| 目录 | 内容 |
| --- | --- |
| [references/](references/) | 获准保存的 BI 原始设计、数据库、API、MCP 等参考文档 |
| [models/](models/) | BI 产品内部数据表、指标与数据集、画布、组件、页面等对象的元数据及关联知识 |
| [api/](api/) | BI 原生 API 契约及必要操作边界 |
| [mcp/](mcp/) | BI MCP 能力及 Tool 使用语义、必要示例；原生 Schema 可获取时不重复维护 |

原始文档与提炼知识通过来源、适用产品版本关联。MCP 接入模板见 [09-agent-assets/mcp](../../09-agent-assets/mcp/)，场景操作方法由对应 Skill 维护，产品源代码在 BI 产品研发仓库。

现阶段尚未核实 BI 产品内部表结构、API、MCP 及发布机制；仅初始化目录，不推断接口或模型。平台目标能力见 [03 平台能力](../../00-docs/design/03-platform-capabilities.md)。
