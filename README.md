# Haven

AI-Native Data Engineering Workspace

> Haven 原名 Reef，2026 年 12 月 4 日完成 GitHub 仓库更名。历史讨论及原始聊天记录保留原始名称。

面向数据产品全生命周期的共享工程工作空间，连接产品、模型设计、数据开发、实施验证、工具研发人员与 Agent。

以 Git 管理共享知识和工程资产，以 TFS 串联需求与任务，以 DF / BI 承担执行与运行。

## AI-Native 建设定位

AI-Native 是以 Human 与 AI Agent 共同参与业务与工程活动为基本前提，重新设计知识组织、产品交互、原生能力、执行机制及反馈闭环。AI 不只是辅助功能；Agent 是在授权范围内使用专业能力、获取反馈并迭代的执行者，Human 仍承担专业责任及必要审批。

产品级 AI-Native：DF、BI 与 BI 知识图谱平台面向 Human 和 Agent 共同提供专业能力，GUI / API / MCP 复用相同原生业务规则、权限和执行机制；知识及执行结果可追溯、可验证。MCP 化、聊天助手与全自动化均不等同于 AI-Native。

体系级 AI-Native：Haven 连接产品级能力、可信上下文、专业协作、研发反馈与资产生命周期，使跨平台数据研发、验证及交付成为完整工作体系。由真实任务驱动产品能力演进，按实证评价研发效率及质量，不重建产品或运行平台。

设计原则见 [01](00-docs/design/01-design-principles.md)，整体关系见 [02](00-docs/design/02-workspace-architecture.md)，产品能力要求见 [03](00-docs/design/03-platform-capabilities.md)。当前为设计与验证目标，不代表产品已经完成转型。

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

六大建设目标：AI-Native 化、知识资产化、研发工程化、协作专业化、交付可信化、回流持续化。知识资产化由 Haven 定义专业知识体系与能力要求并进行设计验证，BI 知识图谱平台承接知识管理及服务实现；Haven 负责专业研发、协作、可信业务交付和持续增量回流工作流。交付与回流独立执行、独立验收。专业 Agent 按需组合知识图谱、DF、BI、WxP MCP、DB 原生能力，通过 Edit / Validate / Test / Build / Review 获取真实研发反馈；完整能力及闭环仍待实际验证。

核心执行场景：设计研发（TFS 任务）、资产检索、部署应用、知识回流。各场景独立显式触发、按 [05](00-docs/design/05-roles-and-collaboration.md) 的 Entry Gate 检查任务、环境、输入资产及权限后自主执行。设计研发形成可信知识与工程资产；[06](00-docs/design/06-implementation-delivery.md) 依据现场准备开展最小改动量检索及选型，选定资产按明确任务部署、适配、独立验证及授权交付；[07](00-docs/design/07-asset-feedback-and-reuse.md) 在现场稳定运行后按回流任务获准采集、暂存、治理及写入可信共享增量。部署与回流双向流动，交付不等待回流。

## 汇报与讲解材料

- [Haven 建设方案与实践规划](00-docs/presentations/README.md)：汇报内容母版、领导汇报版与团队内部讲解版 HTML，依据固定设计版本整理，不替代现行设计规范。
- [37 · 汇报与团队讲解方案讨论原文](00-docs/discussions/transcripts/37-2026-12-07-haven-presentation-planning.html)

- [38 · Agent 平台能力整合与数据研发工程化](00-docs/discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.html)

- [39 · AI-Native 产品与 Haven 体系转型](00-docs/discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)（HTML 原始讨论及图表）

## 讨论记录

按讨论形成顺序连续编号，文件名采用 `NN-YYYY-MM-DD-topic.md`；需要完整保留原始图表时，讨论原文可采用同名规则的 `.html`；新增讨论使用下一个编号，不按日期重置。

- [01 · 2026-11-28 Reef 工作空间与资产生命周期头脑风暴](00-docs/discussions/01-2026-11-28-reef-workspace-brainstorm.md)

- [02 · 2026-11-28 实施验证与端到端问题定位](00-docs/discussions/02-2026-11-28-implementation-validation-and-diagnosis.md)

- [03 · 2026-11-28 数据应用场景与商业价值复用](00-docs/discussions/03-2026-11-28-data-use-cases-and-business-value.md)

- [04 · 2026-11-28 环境配置与 MCP / 数据库连接](00-docs/discussions/04-2026-11-28-environment-profiles-and-connections.md)

- [05 · 2026-11-28 Agent 资产目录与职责边界](00-docs/discussions/05-2026-11-28-agent-assets.md)

- [06 · 2026-11-28 BI 三个业务板块及资产组织](00-docs/discussions/06-2026-11-28-bi-business-domains.md)

- [07 · 2026-11-30 参考资料与知识资产归属](00-docs/discussions/07-2026-11-30-reference-materials-and-knowledge.md)

- [08 · 2026-11-30 Reef 与知识图谱平台的关系及融合设计](00-docs/discussions/08-2026-11-30-knowledge-graph-integration.md)

- [09 · 2026-11-30 知识资产组织与最小业务闭环](00-docs/discussions/09-2026-11-30-knowledge-assets-and-pilot.md)

- [10 · 2026-11-30 Human-in-the-Loop 专业协作与分段自动化](00-docs/discussions/10-2026-11-30-human-in-the-loop.md)

- [11 · 2026-12-01 HDW 数据集成、标签前置与患者 360 供数](00-docs/discussions/11-2026-12-01-hdw-data-paths.md)

- [12 · 2026-12-01 DF 作业、来源适配与调度目录](00-docs/discussions/12-2026-12-01-df-jobs-and-schedules.md)

- [13 · 2026-12-01 首个质量指标案例需要哪些材料](00-docs/discussions/13-2026-12-01-first-indicator-case.md)

- [14 · 2026-12-01 DF 原生开发、调试与配置回流](00-docs/discussions/14-2026-12-01-df-native-development-and-versioning.md)

- [15 · 2026-12-01 ETL 工程知识与 Agent 研发上下文](00-docs/discussions/15-2026-12-01-etl-engineering-knowledge.md)

- [16 · 2026-12-01 DF、BI 产品技术知识与元数据归属](00-docs/discussions/16-2026-12-01-df-bi-product-knowledge.md)

- [17 · 2026-12-01 领域归属与上下文就近发现](00-docs/discussions/17-2026-12-01-domain-ownership-and-context-locality.md)

- [18 · 2026-12-01 DF、BI 核心支撑平台知识目录](00-docs/discussions/18-2026-12-01-core-platform-knowledge.md)

- [19 · 2026-12-01 DF 作业模型化 JSON 存储](00-docs/discussions/19-2026-12-01-df-model-oriented-json.md)

- [20 · 2026-12-01 源系统与数据仓库模型资产](00-docs/discussions/20-2026-12-01-source-and-warehouse-model-assets.md)

[历史对话归档索引](00-docs/discussions/transcripts/README.md)（HTML 阅读版、原始 Markdown 归档及恢复限制）。历史对话阅读入口：[14](00-docs/discussions/transcripts/14-2026-12-01-df-native-development-and-versioning.html)、[15](00-docs/discussions/transcripts/15-2026-12-01-etl-engineering-knowledge.html)、[16](00-docs/discussions/transcripts/16-2026-12-01-df-bi-product-knowledge.html)、[17](00-docs/discussions/transcripts/17-2026-12-01-domain-ownership-and-context-locality.html)、[18](00-docs/discussions/transcripts/18-2026-12-01-core-platform-knowledge.html)、[19](00-docs/discussions/transcripts/19-2026-12-01-df-model-oriented-json.html)、[20](00-docs/discussions/transcripts/20-2026-12-01-source-and-warehouse-model-assets.html)、[21 多源系统适配](00-docs/discussions/transcripts/21-2026-12-02-specialty-qc-multi-system-adaptation.html)、[22 语义路径与兼容性](00-docs/discussions/transcripts/22-2026-12-02-semantic-path-and-source-compatibility.html)、[23 政策与指标目录规划](00-docs/discussions/transcripts/23-2026-12-02-policy-and-indicator-directory-planning.html)、[24 扁平优先](00-docs/discussions/transcripts/24-2026-12-02-flat-first-policy-and-indicator-organization.html)、[25 政策归属与评审章节](00-docs/discussions/transcripts/25-2026-12-02-policy-ownership-and-assessment-chapters.html)、[26 质量指标目录规划](00-docs/discussions/transcripts/26-2026-12-03-quality-indicator-directory-design.html)、[27 政策变更到指标落地全生命周期](00-docs/discussions/transcripts/27-2026-12-03-policy-indicator-lifecycle.html)、[28 角色协作、职责边界与 Agent 门禁验收](00-docs/discussions/transcripts/28-2026-12-03-roles-collaboration-and-agent-gates.html)、[29 知识图谱平台协同](00-docs/discussions/transcripts/29-2026-12-03-reef-knowledge-graph-platform-integration.html)、[30 数据开发与实施验证](00-docs/discussions/transcripts/30-2026-12-03-data-development-and-implementation-validation.html)、[31 现场业务系统清单](00-docs/discussions/transcripts/31-2026-12-04-site-system-inventory.html)。原始聊天仅供追溯，当前规范以 design/ 和对应工程知识为准。

## 目录导航

研发入口：[政策](01-policies/README.md)、[指标](02-indicators/README.md)、[源系统](03-sources/README.md)、[ETL](05-etl/README.md)、[BI](06-bi/README.md)、[工程知识](08-knowledge/README.md)。

初始目录结构见 [02 工作空间架构](00-docs/design/02-workspace-architecture.md#目录规划)。现有基础目录中仍有 `.gitkeep` 占位；后续按实际资产采用平级文件与目录混合组织，不预建空专题、版本及其他细分目录。01、02 目标结构见 08、09，质量指标专题目录与知识导航详见 [10](00-docs/design/10-quality-indicator-directory-design.md)；03-sources 详见 [11](00-docs/design/11-source-system-knowledge.md)，05-etl 详见 [04](00-docs/design/04-data-engineering.md)。05-etl 专科质控现有四个专题、六套 Job 已完成 Task 优先目录迁移，见 [专科质控入口](05-etl/quality-indicators/specialty-qc/README.md)；其他目标结构按实际资产逐步整理。目录初始化不代表整体设计定稿或已有真实业务资产。

Agent 技能与参考入口：[Skill 资产](09-agent-assets/skills/README.md)、[参考资料](00-docs/references/README.md)。

现场与环境上下文入口：[10-config](10-config/README.md)。研发机构与医院现场平级，业务系统清单及 Environment Profile 按机构聚合；现有研发、测试配置分别归 `10-config/winning-96/dev.yaml`、`10-config/winning-150/uat.yaml`，真实医院上下文在获准私有环境维护。已有 Source Model 是可选输入，数据开发与实施验证共享 [Source Discovery](00-docs/design/11-source-system-knowledge.md#源系统探索source-discovery)，按需从获准数据源积累源模型知识。

## 当前阶段

**讨论、思考、头脑风暴（Exploration / Brainstorming），尚未定稿。**

design/ 是当前候选方案，discussions/ 保存问题背景、观点、备选方案、案例和图示；合并到 main 仅表示保存当前讨论基线，不代表正式评审通过或实施授权。区分明确的现状与需求、候选设计建议、假设性示例及未决问题。后续按讨论更新，不提前冻结目录、格式和流程。

政策目录按三个正式业务板块组织：[医疗质量指标](01-policies/quality-indicators/README.md)、[运营决策](01-policies/operations/README.md)、[公立医院绩效考核](01-policies/performance-assessment/README.md)。医疗质量指标及公立医院绩效考核均已有政策资产；质量指标已按国家基线、地方差异和 NCIS 年度采集归集。
