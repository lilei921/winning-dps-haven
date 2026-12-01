# BI 研发入口

本目录管理 BI 实际指标技术口径、画布、页面及相关可版本化配置，不重复保存 BI 产品内部元数据或通用 API/MCP 知识。

## 业务板块

- [运营决策](operations/)
- [质量指标](quality-indicators/)
- [公立医院绩效考核](performance-assessment/)

## 按任务获取研发上下文

| 需要了解 | 唯一知识入口 |
| --- | --- |
| BI 对象、产品元数据及配置规则 | [BI 产品知识](../08-knowledge/technical/bi/README.md)、[models](../08-knowledge/technical/bi/models/) |
| BI API 与 MCP | [API 知识](../08-knowledge/technical/bi/api/)、[MCP 知识](../08-knowledge/technical/bi/mcp/) |
| 政策、业务指标与标签需求 | [政策](../01-policies/)、[指标](../02-indicators/) |
| 数据仓库模型与上游加工 | [模型](../04-models/)、[ETL 研发入口](../05-etl/README.md) |
| 研发方法与工具 | [Agent Skills](../09-agent-assets/skills/)、[MCP 接入资产](../09-agent-assets/mcp/) |
| 实际环境 | [10-config](../10-config/) |
| 现场经验与诊断 | [implementations](../08-knowledge/implementations/)、[troubleshooting](../08-knowledge/troubleshooting/) |

从具体指标、画布或页面出发按需加载上下文；独有实现约束随资产维护。优先复用 BI 原生能力开展研发与验证，见 [04 平台能力](../00-docs/design/04-platform-capabilities.md)。产品接口与元数据尚待核实，不能依据目录存在推断能力已开放。
