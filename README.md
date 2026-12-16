# Haven

AI-Native Data Engineering Workspace

> Haven 原名 Reef，2026 年 12 月 4 日完成 GitHub 仓库更名。历史讨论及原始聊天记录保留原始名称。

面向数据产品全生命周期的共享工程工作空间，连接产品、模型设计、数据开发、实施验证、工具研发人员与 Agent。

以 Git 管理共享知识和工程资产，以 TFS 串联需求与任务，以 DF / BI 承担执行与运行。

## AI-Native 建设定位

面向 Human 与 Agent 共同参与的专业数据研发与协作，建设六大目标：AI-Native 化、知识资产化、研发工程化、协作专业化、交付可信化、回流持续化。DF、BI 与 BI 知识图谱平台承担各自原生产品能力，Haven 组织可信知识、研发反馈、协作和资产生命周期。当前为设计与验证目标，完整能力尚待实际验证。详见下列设计文档。

## 设计文档

- [01 设计原则](00-docs/design/01-design-principles.md)
- [02 工作空间架构](00-docs/design/02-workspace-architecture.md)
- [03 面向 Agent 的平台能力](00-docs/design/03-platform-capabilities.md)
- [04 数据研发工程化](00-docs/design/04-data-engineering.md)
- [05 角色与协作](00-docs/design/05-roles-and-collaboration.md)
- [06 实施可信业务交付](00-docs/design/06-implementation-delivery.md)
- [07 可复用知识与工程增量回流](00-docs/design/07-asset-feedback-and-reuse.md)
- [08 政策知识与解读设计](00-docs/design/08-policy-knowledge-and-extraction.md)
- [09 指标业务知识与解析设计](00-docs/design/09-indicator-knowledge-and-analysis.md)
- [10 质量指标目录设计](00-docs/design/10-quality-indicator-directory-design.md)
- [11 业务源系统知识库](00-docs/design/11-source-system-knowledge.md)
- [12 政策变更与指标落地生命周期](00-docs/design/12-policy-indicator-lifecycle.md)

Skill 专项设计：[df-api-service](00-docs/design/skills/df-api-service.md)、[df-etl-development](00-docs/design/skills/df-etl-development.md)、[bi-api-service](00-docs/design/skills/bi-api-service.md)、[bi-development](00-docs/design/skills/bi-development.md)。

核心执行场景：设计研发、资产检索、部署应用、知识回流。场景入口、专业责任及执行要求由对应设计文档维护。

## 汇报与讲解材料

- [Haven 建设方案与实践规划](00-docs/presentations/README.md)：汇报内容母版、领导汇报版与团队内部讲解版 HTML，依据固定设计版本整理，不替代现行设计规范。
- [37 · 汇报与团队讲解方案讨论原文](00-docs/discussions/transcripts/37-2026-12-07-haven-presentation-planning.html)

- [38 · Agent 平台能力整合与数据研发工程化](00-docs/discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.html)

- [39 · AI-Native 产品与 Haven 体系转型](00-docs/discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)（HTML 原始讨论及图表）

## 讨论记录

- [设计讨论](00-docs/discussions/)：问题背景、方案与决策过程。
- [历史对话归档索引](00-docs/discussions/transcripts/README.md)：HTML 阅读版、原始 Markdown 归档及恢复限制。

历史讨论仅供追溯，现行规则以设计及实际资产为准。

## 目录导航

| 目录 | 内容 |
| --- | --- |
| [00-docs/](00-docs/) | 设计、讨论、计划、汇报、发版记录与[受保护参考资料](00-docs/references/README.md) |
| [01-policies/](01-policies/README.md) | 政策原件、转换与解读 |
| [02-indicators/](02-indicators/README.md) | 指标业务定义、共享语义与解析标准 |
| [03-sources/](03-sources/README.md) | 源系统知识及模型 |
| [04-models/](04-models/README.md) | 数据仓库模型 |
| [05-etl/](05-etl/README.md) | ETL 作业、SQL 与配置 |
| [06-bi/](06-bi/README.md) | BI 技术口径、画布与配置 |
| [07-use-cases/](07-use-cases/) | 用数场景（按实际资产建设） |
| [08-knowledge/](08-knowledge/README.md) | 产品及通用专业知识 |
| [09-agent-assets/](09-agent-assets/) | Agent、[Skill](09-agent-assets/skills/README.md) 及 MCP 接入资产 |
| [10-config/](10-config/README.md) | 机构、环境及系统清单 |

## 当前阶段

**设计与验证阶段，尚未正式定稿。**

design/ 是当前候选方案，discussions/ 保存问题背景、观点、备选方案、案例和图示；合并到 main 仅表示保存当前讨论基线，不代表正式评审通过或实施授权。区分明确的现状与需求、候选设计建议、假设性示例及未决问题。后续按讨论更新，不提前冻结目录、格式和流程。

