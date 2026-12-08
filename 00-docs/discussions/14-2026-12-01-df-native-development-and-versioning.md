# 14 · DF 原生开发、调试与配置回流

2026-12-01 确认：HDW 四个公版作业均可包含多个数据表抽取任务，Task 的实现可能是源表、字段映射、节点配置或 SQL，不等同于 SQL。以实际 Job 归档，保留原始 Excel，JSON 存储以 [DF 作业配置规范](../../08-knowledge/df/configuration-schema.md) 为准，不强制拆分 Task 或抽离 SQL。

JSON 解决结构化阅读、差异比较和版本积累，但直接修改 JSON 后再反复导入 DF 会增加开发调试成本。当前采用 Human + DF GUI 开发验证，验证通过后导出并回流 Reef；后续逐步使用 DF 原生 API / MCP 实现 Agent 对 Job、Task、Node 的操作和测试，由 Human 保留关键语义与变更评审。

设计与能力优先级分别见 [01 设计原则](../design/01-design-principles.md)、[02 工作空间架构](../design/02-workspace-architecture.md)、[04 平台能力](../design/04-platform-capabilities.md)；目录和作业资产约定见 [12](12-2026-12-01-df-jobs-and-schedules.md)。原生 API、Task 独立执行及 JSON 往返能力需实测，当前不建设 Reef ETL 编辑器、Registry 或自定义配置语言。

原始聊天：[14 · DF 原生开发、调试与配置回流](transcripts/14-2026-12-01-df-native-development-and-versioning.html)。
