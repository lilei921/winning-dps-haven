# DF 产品知识

DF 是 Haven 核心支撑平台。本目录维护产品专有知识，包括功能、模型、接口、配置、操作、版本差异与部署机制。

## 资料归属

- 面向 Agent 的 Job、Task、Step 与关联属性语义及研发方法，统一维护在 [df-etl-development references](../../.agents/skills/df-etl-development/references/)，随完整 Skill 分发；本目录保留原始证据，不重复维护同义文档。
- [references/](references/)：获准保存的 DF 原始设计、数据库及 MCP 文档。
- [models/](models/)：DF 产品内部表结构、对象关系、字段语义等元数据知识，不是 HDW/ODR 模型。
- [api/](api/)：DF API 真实请求、响应、调用顺序及实测行为。
- [integration-openapi/](integration-openapi/)：原生 OpenAPI 契约快照、接口及模型索引。
- [mcp/](mcp/)：DF MCP Tool 能力、参数/返回语义及必要示例；原生 Tool Schema 可直接获取时只补充必要知识，不重复维护。

上述目录按资料到位逐步填充，知识注明依据及适用产品版本。

## 当前入口

- [集成调度 API 契约快照](integration-openapi/README.md)：基于 Swagger OpenAPI 整理的全量接口索引、请求响应及模型结构；具体运行行为和目标版本仍须核实。
- [DF API 调用说明](api/README.md)：原生调用链与实测报文。
- [DF 作业配置存储规范](configuration-schema.md)：Native DTO 目标工程契约、原生部署对象与已有 Model-oriented JSON 对照格式。
- [DF 表结构清单](models/df-tables.md)：2026-12-01 从 `winning_datafactory_dev` 实测采集的 36 张正式表 + 6 张 Excel 导出涉及的表字段、主键与注释，以及 DF 作业导出 JSON 的 sheet 与表模型对应关系。
- [DataFactory MCP 使用指南](mcp/df-mcp-user-guide.md)：基于工具描述整理的功能清单、操作链路和参数示例；现场调用以实际注册工具及 schema 为准。

实际接口、字段和权限须以当前目标环境核实，不直接套用旧版 payload。不得将页面观察或样例推断为所有版本的产品契约。

## 待补充

以真实作业和 DF 产品实现验证 Job/Task/Node/Step/Mapping 的完整关系、各任务类型的配置结构、开发调试及调度语义。仅在需要且获得证据时增加文档。
