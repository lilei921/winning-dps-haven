# 18 · DF、BI 核心支撑平台知识目录

2026-12-01，用户提出 DF 与 BI 是 Reef 的重要支撑和基础平台，是否将产品知识直接维护于 08-knowledge/df/ 和 08-knowledge/bi/，而非 technical 下。确认采用产品领域优先、通用知识分类辅助的组织方式。

DF、BI 产品知识包括产品功能、内部元数据、对象关系、API、MCP、配置、研发操作、产品版本差异及部署机制，分别由 df/、bi/ 承载。technical/ 保留并聚焦不依赖特定产品的通用技术知识，例如增量抽取、数据一致性验证和粒度控制。DF 如何配置增量抽取则属于 DF 专有知识。

本次迁移两个现有产品知识目录，建立 08-knowledge/README.md 作为统一导航，更新现行设计及 05-etl、06-bi、ETL 规范等引用，不引入 platforms/ 中间层，不改变工程资产与 Agent 资产边界。历史讨论及原始聊天保留当时路径，查阅现行知识使用新导航。

相关设计：[02 工作空间架构](../design/02-workspace-architecture.md)、[知识导航](../../08-knowledge/README.md)。原始聊天：[18](transcripts/18-2026-12-01-core-platform-knowledge.html)。
