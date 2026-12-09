# DF 产品知识

DF 是 Haven 核心支撑平台。本目录维护产品专有知识，包括功能、模型、接口、配置、操作、版本差异与部署机制；通用数据工程方法见 [technical/](../technical/README.md)。

## 资料归属

- [references/](references/)：获准保存的 DF 原始设计、数据库及 MCP 文档。
- [models/](models/)：DF 产品内部表结构、对象关系、字段语义等元数据知识，不是 HDW/ODR 模型。
- [api/](api/)：DF API 契约及必要使用边界。
- [mcp/](mcp/)：DF MCP Tool 能力、参数/返回语义及必要示例；原生 Tool Schema 可直接获取时只补充必要知识，不重复维护。

上述目录按资料到位逐步填充，知识注明依据及适用产品版本。MCP 接入模板归入 [09-agent-assets/mcp](../../09-agent-assets/mcp/)，场景操作方法归入对应 Skill，产品源码由 DF 研发仓库维护。实际作业见 [ETL 研发入口](../../05-etl/README.md)。

## 当前入口

- [DF 作业配置的导出结构](configuration-schema.md)：Model-oriented JSON 试点规范及导出映射；不是 DF API Schema。
- [DF 表结构清单](models/df-tables.md)：2026-12-01 从 `winning_datafactory_dev` 实测采集的 36 张正式表 + 6 张 Excel 导出涉及的表字段、主键与注释，以及 DF 作业导出 JSON 的 sheet 与表模型对应关系。
- [DataFactory MCP 使用指南](mcp/df-mcp-user-guide.md)：基于工具描述整理的功能清单、操作链路和参数示例；现场调用以实际注册工具及 schema 为准。
- [DF ETL Development 设计](../../09-agent-assets/skills/df-etl-development/DESIGN.md)：面向 DF 原生能力的 ETL 研发候选 Skill，待实现与验证。
- [df-job-auto-config Skill](../../00-docs/references/skills/6-df-job-auto-config/SKILL.md)：历史作业配置、研发与调试方法，仅供参考；先识别实际产品页面和版本。
- [旧版 Process Design API 观察](../../00-docs/references/skills/6-df-job-auto-config/references/datafactory-api.md)。
- [新版 Data Integration 观察](../../00-docs/references/skills/6-df-job-auto-config/references/new-data-integration-observations.md)。
- [知识导航](../README.md)中的平台能力设计：Native First 和验证回流流程、待验证能力。

上述 Skill 和 references 是已存在的工程资料，引用而不复制；实际接口、字段和权限须以当前目标环境核实，不直接套用旧版 payload。不得将页面观察或样例推断为所有版本的产品契约。

## 待补充

以真实作业和 DF 产品实现验证 Job/Task/Node/Step/Mapping 的完整关系、各任务类型的配置结构、开发调试及调度语义。仅在需要且获得证据时增加文档。
