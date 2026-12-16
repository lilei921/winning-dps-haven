# BI 产品知识

面向 Human 与 Agent 的 BI 产品技术知识，不保存具体指标、画布或页面实现。

BI 是 Haven 核心支撑平台。产品专有功能、版本差异与部署机制等知识按需在此维护。

## 资料归属

| 目录 | 内容 |
| --- | --- |
| [references/](references/) | 获准保存的 BI 原始设计、数据库、API、MCP 等参考文档 |
| [models/](models/) | BI 产品内部数据表、指标与数据集、画布、组件、页面等对象的元数据及关联知识 |
| [api/](api/) | BI 原生 API 契约及必要操作边界 |
| [metric-openapi/](metric-openapi/) | 指标服务 Swagger 2.0 快照、接口索引及模型索引 |
| [server-openapi/](server-openapi/) | server 服务 Swagger 2.0 快照，覆盖画布、屏幕、组件及其他已发布接口 |
| [mcp/](mcp/) | BI MCP 能力及 Tool 使用语义、必要示例；原生 Schema 可获取时不重复维护 |

原始文档与提炼知识通过来源、适用产品版本关联。

已采集 2026-12-14 的指标服务和 server 服务 Swagger 契约，具体来源、范围和未核实事项见对应目录。契约发布不代表业务接口已逐项实测，BI 产品内部表结构、MCP 及发布机制仍待核实。

## Restish 契约派生

原始 Metric 和 Server Swagger 是权威快照。为 BI API Service 分发独立 OpenAPI 3.0.3 发现契约，统一复用现有 Swagger 转换器。生成过程仅为维护工作，不是 Skill 运行前置依赖。

在仓库中执行（Python 3，路径可按实际位置调整）：

~~~shell
python 08-knowledge/bi/generate-restish-contracts.py --source-dir 08-knowledge/bi --converter 00-docs/references/restish-poc/convert_swagger2.py --output-dir .agents/skills/bi-api-service/references/openapi
python 08-knowledge/bi/generate-restish-contracts.py --source-dir 08-knowledge/bi --converter 00-docs/references/restish-poc/convert_swagger2.py --output-dir .agents/skills/bi-api-service/references/openapi --check
~~~

将生成的两份文件原样同步至 `.claude/skills/bi-api-service/references/openapi/`。保留原始契约；派生快照不直接用于真实环境调用。已检查 1207 + 602 个操作、Schema 数目、参数类型及引用，重复生成字节一致（不等同完整 OpenAPI 规范验证）；Restish 实际 Help 与登录、路由、传输仍需目标环境验证。
