# 17 · 领域归属与上下文就近发现

用户认可产品知识归属方案，同时提出 DF/BI 作业配置与产品元数据高度关联，是否应将元数据就近存放在 05-etl 或 06-bi。

确认将 Definition（产品结构与规则）、Instance（实际工程配置）和 Runtime（实际部署与执行状态）分开。产品元数据维护于 08-knowledge/technical/df 或 bi；工程实例维护于 05-etl 或 06-bi；运行事实由 DF/BI 提供。产品升级、工程变更和运行状态的生命周期不同，不因读取方便而混淆职责。

以 05-etl/README.md 和 06-bi/README.md 提供就近研发入口，引用产品知识、业务定义、模型、Skill、环境与实际资产。按当前任务渐进加载必要上下文，不复制知识。Domain Ownership / Context Locality 与 One Rule One Owner、Knowledge-Driven Engineering 一致。

相关设计：[01 设计原则](../design/01-design-principles.md)、[02 工作空间架构](../design/02-workspace-architecture.md#产品技术知识与领域研发入口)。原始聊天：[17](transcripts/17-2026-12-01-domain-ownership-and-context-locality.html)。
