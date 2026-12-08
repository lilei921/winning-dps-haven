# Haven 建设方案与实践规划 · 汇报内容母版

> 日期：2026-12-08；设计基线：[`977f10f081cb47d8a7d4708df881d729c145abd8`](https://github.com/lilei921/winning-dps-haven/commit/977f10f081cb47d8a7d4708df881d729c145abd8)。
> 本文为汇报材料，不是新增设计规则。当前处于 Exploration / Brainstorming，真实闭环、Agent 能力及成效尚待实证。

## 汇报视图

- [领导汇报版 HTML](leadership.html)：24 个主题页，20～30 分钟，聚焦业务挑战、整体架构、价值、进展及试点支持。
- [团队讲解版 HTML](team.html)：52 个主题页，60～90 分钟，聚焦专业设计、工作方法、案例演示及验收。

## 统一叙事

WHY AI-NATIVE → PRODUCT EVOLUTION → WHY HAVEN → WHAT → HOW → CASE → VALUE → ROADMAP。我们不是为了使用 AI 而建设 Haven，而是为了适应 AI-Native 工作模式，重新思考数据产品应该如何设计、研发、验证、交付和持续演进。Human / Agent 使用同一套可信知识和工程资产，面向 Agent 整合知识图谱、DF、BI、WxP MCP、DB 原生能力，通过 Edit–Validate–Test–Build–Review 研发反馈循环加快真实研发，实际业务结果独立验证，合格增量持续回流。



## 01 · Haven

**面向数据产品全生命周期的 AI-Native 研发与交付体系**

| 主题 | 内容 |
| --- | --- |
| 业务目标 | 可信数据产品 |
| 工程目标 | 知识和工程资产复用 |
| 组织目标 | 持续积累专业能力 |

讲解与边界：我们不是为了使用 AI 而建设 Haven，而是为了适应 AI-Native 工作模式，重新思考数据产品应该如何设计、研发、验证、交付和持续演进。以知识和工程资产为基础，以人机协同为执行方式，以实际业务结果为验收依据。当前是设计与验证阶段，不是生产上线发布。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)

## 02 · 什么是 AI-Native？

**以 Human 与 AI Agent 共同参与业务和工程活动为基本前提，重新设计产品能力、知识组织、交互方式、执行机制及反馈闭环。**

Human-Centric → AI-Assisted → AI-Native；从以人为主要操作者，到 Human 与 Agent 共同使用原生能力。

| 维度 | Human-Centric | AI-Assisted | AI-Native |
| --- | --- | --- | --- |
| 主要使用者 | Human | Human（AI 辅助） | Human + Agent |
| 交互与执行 | GUI · 人工操作 | GUI + AI 助手 · 辅助生成 | GUI / API / MCP · 授权执行 |
| 上下文与反馈 | 人工查找与检查 | AI 辅助问答及分析 | 可信上下文、原生反馈、迭代验证 |

讲解与边界：这是 Haven 场景的分析框架，不是严格行业分类。AI-Native 不等于增加聊天窗口、提供几个 MCP Tool 或全自动化，不放弃 GUI。Human 保留专业责任、业务判断及必要审批。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[04 面向 Agent 的平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[39 AI-Native 原始讨论与图表](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)

## 03 · 为什么需要 AI-Native？

**不是产品缺少专业功能，而是面向 Human 设计的操作方式使 Agent 难以高效、可靠地完成完整研发。**

传统：Human 操作多个系统并手工组织反馈。目标：Human 专业决策，Agent 在授权内组合知识图谱 / Git、DF、DB、BI，取得真实反馈并迭代。

| 传统研发中的问题 | AI-Native 的机制 |
| --- | --- |
| 人工跨平台查找、传递上下文 | 可信上下文、共享知识与原生能力组合 |
| 重复页面操作、修改到反馈耗时 | 原生 API / MCP，Edit–Test–Fix 迭代 |
| 个人知识与项目经验难复用 | 以业务语义组织可版本化资产、Skill 与实践回流 |
| 跨平台研发存在断点 | 原生查询、独立验证与证据交付 |

讲解与边界：效率瓶颈是需要真实任务测量的假设，不承诺效率提升比例。AI 生成 SQL 不等于完整研发；减少人工操作不等于降低质量标准。原有组织工作模式升级内容合并至本页及 Haven 核心能力页。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[04 面向 Agent 的平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[39 AI-Native 原始讨论与图表](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)

## 04 · DF、BI、知识图谱平台如何向 AI-Native 演进？

**Human 与 Agent 使用相同的产品原生能力，只是交互方式不同；不为 Agent 再实现一套执行、计算或知识治理引擎。**

Human → GUI；Agent → API / MCP；两者使用各产品自身统一原生能力。DF、BI 与知识图谱仍是各自独立产品。

| 产品 | 演进重点 |
| --- | --- |
| DF · Data Engineering | Job / Task / Node 发现、细粒度配置、原生测试、日志与导出 |
| BI · BI Engineering | 指标及数据集研发、原生计算、明细与画布验证、配置交付 |
| BI 知识图谱 · Knowledge Infrastructure | 按任务检索、GraphRAG、血缘、影响分析、来源版本证据及受控回流 |

讲解与边界：ChatBI / 自然语言问数是数据消费场景，Haven 当前聚焦 BI Engineering。知识图谱作为独立知识服务，不采用全自动研发流程。所有能力是演进要求，不能以注册工具、功能介绍或原型证明完整实现。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[04 面向 Agent 的平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[39 AI-Native 原始讨论与图表](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)

## 05 · 从产品级 AI-Native 到体系级 AI-Native

**单个产品提供可用原生能力，Haven 将知识、工具、角色、研发反馈与资产生命周期整合为完整专业工作体系。**

业务目标 → Haven 体系级 AI-Native ↔ 专业 Human / Agent 按需使用 DF、BI、知识图谱产品级原生能力；结合 DB、WxP、Git、TFS 和真实环境获得验证与回流。

| 层次 | 建设目标 |
| --- | --- |
| 产品级 AI-Native | DF、BI、知识图谱平台具备 Human / Agent 共用的专业原生能力 |
| 体系级 AI-Native | Haven 整合可信上下文、专业协作、迭代研发、独立验证与持续复用 |

讲解与边界：两层相互促进：真实业务任务驱动产品能力建设，原生能力支撑跨产品研发。图示是逻辑能力关系，不增加架构域、统一 Runtime 或 Gateway，不代表产品已经完成转型。引出 Haven 四项核心能力。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[04 面向 Agent 的平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[39 AI-Native 原始讨论与图表](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)

## 06 · 医疗数据产品：跨专业、跨系统、跨现场

**三大业务领域共享数据工程能力，但政策、统计口径和数据来源存在真实差异。**

| 主题 | 内容 |
| --- | --- |
| 医疗质量指标 | 医院评审、专科质控、单病种、医疗技术、NCIS |
| 运营决策 | 运营分析、管理决策与业务应用 |
| 公立医院绩效考核 | 绩效监测、指标统计与评价分析 |

政策与业务需求 → 源系统与数据事实 → 模型及加工 → 数据产品与业务应用

讲解与边界：从自身业务出发，而不是从 AI 模型或工具功能出发。除 BI 外，也存在患者 360 等数据服务及应用场景；本次优先验证质量指标。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[07 政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/07-policy-knowledge-and-extraction.md)

## 07 · 真正的挑战在知识、协作和交付

**AI 能提升个人执行效率，但如果上下文不可信、业务契约不清晰，错误可能被放大。**

| 挑战 | 典型表现 | 潜在影响 |
| --- | --- | --- |
| 知识分散 | 政策、表格、SQL、作业及经验分散 | 查找与理解成本 |
| 协作断层 | 产品、模型、开发、实施上下文不同 | 信息传递损失 |
| 语义偏差 | 政策、指标、标签、SQL、BI 可能不一致 | 数据质量风险 |
| 现场差异 | 厂商、产品、版本与部署差异 | 重复适配 |
| 经验未回流 | 现场问题处理未成为通用资产 | 重复投入 |
| 验证不足 | 只核对运行成功或聚合数 | 定位与验收困难 |
| 高频研发与调试 | 跨页面修改配置、测试、日志、BI 查询和导出 | 修改到反馈周期长，待试点度量 |

讲解与边界：语义差异已在神经系统案例的静态分析中观察到；其余挑战属于待实测的业务假设，不能当成全团队已有量化结论。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 08 · Haven 的四项核心能力

**知识理解、工具能力、研发反馈、可信交付构成完整闭环；Human / Agent 专业协作贯穿全过程。**

| 主题 | 内容 |
| --- | --- |
| 01 · 知识工程 | 政策、指标、源系统、模型及可信工程知识 |
| 02 · 面向 Agent 的能力整合 | 知识图谱、DF、BI、WxP、DB 的原生能力组合 |
| 03 · 数据研发工程化 | Edit → Validate → Test → Build → Review 的反馈循环 |
| 04 · 实施验证与持续复用 | 选型、适配、独立验证、交付、回流 |

讲解与边界：四项核心能力是功能视角，四个逻辑域是职责与事实归属视角，不一一对应。研发反馈、验证及回流跨域开展。Agent Harness 是专业能力建设视角，不新增 Runtime。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 09 · 四个逻辑域，一套协作闭环

**TFS 管任务，Human / Agent 做专业工作，Haven / Git 管共享资产，实际系统承担运行和验证。**

逻辑关系：TFS → 专业执行；专业执行 ↔ Haven / Git、专业执行 ↔ 原生服务（DF / BI / DB 提供真实运行事实；知识图谱、WxP 提供按需知识及模型服务）。研发反馈与实施验证、交付和回流是跨域机制，不新增架构域。

讲解与边界：四域是职责及事实归属视角，不是物理部署或固定串行流程。知识图谱及 WxP 是按需原生服务，不等同实际运行事实；知识图谱正式协同待实证。跨域研发反馈、独立验证及资产回流贯穿研发和交付。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)

## 10 · 三个权威事实来源不能相互替代

**交付通过 TFS 关联固定 Git 版本及实际运行证据。**

| 事实 | 权威来源 | 例子 |
| --- | --- | --- |
| 任务与决策 | TFS | 责任、审批、验收范围、Work Item |
| 知识与工程资产 | Haven / Git | Commit、Tag、路径、适用条件 |
| 实际运行与数据 | DF / BI / DB | 配置、日志、水位、数据查询结果 |

讲解与边界：Git Commit 不等于审批通过；TFS 完成不等于真实部署成功；运行成功不等于业务计算正确。三个来源是交付协作事实类别，图谱检索或 WxP 模型知识不能替代正式政策、固定 Git、TFS 审批或实际数据库。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)

## 11 · 两个基础输入共同约束工程实现

**政策和业务需求定义要解决什么；实际源系统定义能取得什么数据及其语义。**

政策/业务需求 → 指标定义；实际源系统 → 源模型及取数；两者共同约束模型、ETL、BI / 数据产品。

讲解与边界：业务语义不能由技术实现反推修改。缺少源字段时，产品与实施、开发共同核实限制并裁决业务方案。此图是资产依赖关系，不是数据库物理链路。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)

## 12 · 从实际业务问题推导最小充分设计

**First Principles、KISS、YAGNI：当前是设计验证阶段，不为未形成的历史兼容承诺增加抽象。**

| 主题 | 内容 |
| --- | --- |
| First Principles | 实际业务目标、数据事实、约束和成本 |
| KISS / YAGNI | 复用原生能力，不预建平台、Registry、编排引擎 |
| Specialist Focus | 角色负责专业判断，按实际任务协作 |
| One Rule One Owner | 规则由唯一权威维护处拥有，不复制 |

讲解与边界：设计原则不是机械检查清单。真实外部契约、政策原件、已确认事实和安全约束必须保留；不为历史包袱保留无价值机制。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)

## 13 · 目录本身就是知识、索引和上下文

**让 Human 与 Agent 能够依业务语义发现资产，而不是每次遍历全部仓库。**

| 原则 | 落地方式 |
| --- | --- |
| Semantic Path / Business First | 业务对象优先，稳定且有意义的系统、专题、厂商和版本命名 |
| Flat First | 平级文件与目录混合，真实内容出现后再拆分 |
| Context Locality | 说明、源引用和适用差异就近维护 |
| One Rule One Owner | README 负责导航，业务定义与技术实现各自唯一维护 |

讲解与边界：路径是知识的一部分，但不是全部兼容条件。任务按 README、业务专题、固定引用渐进加载；不要求复制所有规则或建设统一图谱。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[10 质量指标目录](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/10-quality-indicator-directory-design.md)

## 14 · 共享资产体系：业务知识驱动工程

**00–10 按专业权威归属组织，让知识可追溯、实现可复用、经验可回流。**

知识工程：知识建设 → 知识组织 → 按任务发现与使用 → 验证及增量回流 ↻。

| 资产组 | 目录 | 内容 |
| --- | --- | --- |
| 设计与治理 | 00-docs | 原则、架构、流程、协作契约；受保护参考资料与汇报 |
| 业务及源系统知识 | 01-policies / 02-indicators / 03-sources | 政策、指标、源系统及取数语义 |
| 工程资产 | 04-models / 05-etl / 06-bi | 模型、SQL、DF Job、BI 口径和画布 |
| 应用与实践 | 07-use-cases / 08-knowledge | 应用场景、DF/BI/WxP 知识、验证方法和经验 |
| 能力及执行上下文 | 09-agent-assets / 10-config | Agent、Skill、工具引用、现场与环境 |

讲解与边界：知识工程是建设、组织、按任务使用及验证回流的闭环。Context Engineering 按业务对象渐进加载 Git 知识、按需查询图谱 / WxP / 实际数据源。00-docs/references 默认只读，presentations 不是规范；08-knowledge/wxp-mcp 维护实际查询知识。没有真实资产不预建细分目录，不提交患者明细或敏感配置。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[07 政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/07-policy-knowledge-and-extraction.md)、[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)

## 15 · 政策知识：从原文到可信的专业解读

**原件、忠实转换、结构化提取与专业判断分别表达，政策解读不等于指标解析。**

原件及适用版本 → 忠实 Markdown → 适用的 7 列提取 → 差异解读 → Human Gate 1

| 政策组织 | 规则 |
| --- | --- |
| 国家基线 | 保留国家正式政策和适用历史依据 |
| 地方覆盖 / 扩展 | 在适用国家基线基础上确认地方调整与新增；不全局覆盖国家定义 |
| NCIS 年度采集 | 独立采集及映射要求，不视为与国家、地方并列行政层级 |

讲解与边界：国家政策采用已实施五章编号导航 01–05；大型政策按业务专题、条款细粒度组织，保留原章节编号及原文定位。具体替代、废止、生效及地方适用关系必须核实正式依据。

依据：[07 政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/07-policy-knowledge-and-extraction.md)、[10 质量指标目录](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/10-quality-indicator-directory-design.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)

## 16 · 指标业务定义独立于政策和技术实现

**业务对象决定知识归属，语义决定是否复用，政策来源决定适用范围。**

已审批政策 / 已确认业务需求 → 统一指标语义与标签 → 标准、字典及自动校验 → Human Gate 2

| 对象 | 权威内容 |
| --- | --- |
| 政策提取 | 01：原文出处、提取和解读 |
| 业务定义 | 02：42 列业务定义、统计对象、公式、时间、过滤、标签与数据需求 |
| 技术口径 | 06：实际计算、维度及呈现 |
| 映射 | 固定政策版本、指标编码与实际适用关系 |

讲解与边界：国家、地方、NCIS 或医院场景若真实业务语义相同可复用；存在真实差异则保留，不强行合并。现有标准和字典版本关系仍需产品确认。

依据：[07 政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/07-policy-knowledge-and-extraction.md)、[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[10 质量指标目录](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/10-quality-indicator-directory-design.md)

## 17 · 源系统知识：以实际兼容性为依据

**同一医院的多个系统可能来自不同厂商和版本，不能仅依据产品名判断兼容。**

| 维度 | 需要维护的知识 |
| --- | --- |
| System | HIS、EMR、MR、LIS、PACS 等 |
| Vendor / Product / Version | 厂商、具体产品、产品版本和兼容族 |
| Schema / Semantics | 表、字段、键、粒度、枚举、状态及时间语义 |
| Differences / Evidence | 补丁、现场差异、取数方法、限制及证据 |

讲解与边界：03-sources 记录业务系统自身模型；04-models 记录数据仓库模型。最新仓库已记录 WiNEX v6.0 归档及源模型积累，但不等于现场数据兼容性完成验证。

依据：[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 18 · 数据模型：明确源、目标与实际数据链路

**政策与源系统知识共同约束模型契约；模型归属不等同于作业归属。**

| 模型层 | 定位 |
| --- | --- |
| 03-sources | 源系统自身表及语义 |
| 04-models / ODS | 特定场景独立 ODS，和 HDW 平级 |
| 04-models / HDW | 基础数据整合、共享数据资产 |
| 04-models / ODR | DWS / ADS / DIM 等面向应用的模型 |
| BI / 数据服务 | 技术指标、画布及其他数据应用 |

讲解与边界：一般链路为业务系统→HDW；湖仓适用时业务系统→湖→HDW；标签前置按实际链路使用独立 ODS 或 HDW。不能假定所有数据必须经过全部层。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)

## 19 · ETL：Job 交付完整性，Task 复用粒度

**按业务目标和实际系统组合组织实现，避免把同一 Task 的多个版本分散维护。**

| 工程对象 | 职责 |
| --- | --- |
| Job | 原生作业配置、依赖、调度、完整交付 |
| Task | 研发、比较差异及复用边界 |
| SQL | 便于专业评审和维护的实际逻辑 |
| JSON / 原始导出 | 原生配置快照，保留导入导出所需事实 |
| 依赖清单 | 关联源系统、模型和兼容性证据 |

讲解与边界：专科质控已有 Task 优先迁移；SQL 与实际原生配置应同步核实，不能只改 Git 而未同步真实 DF。选取不同 Task 组合时需核实完整 Job。

依据：[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 20 · BI 与其他数据应用：复用语义，而不是复制口径

**将经过确认的指标业务定义、模型契约和技术口径关联，支持画布与其他业务应用。**

| 主题 | 内容 |
| --- | --- |
| 06-bi | 技术口径、指标计算、画布配置、发布及验证 |
| 07-use-cases | 患者 360 等实际业务应用与复用机会 |
| 08-knowledge | DF / BI 原生产品知识、通用研发及验证方法 |

讲解与边界：技术口径归工程实现，不能在 BI 中擅自改变业务统计对象；应用价值不限于 BI。实际 API、配置导入导出、发布和调试能力需实测。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)

## 21 · 将现有平台整合为 Agent 的专业研发环境

**不是重新建平台，而是让 Agent 按任务获取可信上下文、选择原生工具、取得真实反馈并沉淀资产。**

TFS → 专业 Human / Agent；Agent ↔ Haven/Git，并直接按需调用知识图谱、DF、BI、WxP MCP、DB 原生能力，不通过 Git 中转；真实反馈驱动修改与验证，通过后回流资产。

讲解与边界：Agent 直接读取 Git 与调用原生服务，不通过 Git 路由工具调用。图示是跨域能力组合而非串行路由或物理部署。知识图谱是待验证的独立知识服务，不成为控制器或准入条件；WxP 模型知识与 DB 实际数据事实须区分。当前部分 DF/WxP 已有实测记录，BI/图谱完整对接待核实。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[WxP MCP 实测知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/08-knowledge/wxp-mcp/README.md)、[知识图谱协同讨论](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/discussions/transcripts/29-2026-12-03-reef-knowledge-graph-platform-integration.md)

## 22 · 与知识图谱平台协同：能力需求先于对接

**复用独立知识服务能力，不采用其全自动研发流程；设计验证阶段先验证实际需求及能力匹配。**

| 维度 | Haven | 知识图谱平台 |
| --- | --- | --- |
| 关注点 | 专业工作模式、知识契约、工程资产与验证 | 知识检索 / GraphRAG / 关系 / 血缘 / 影响分析 |
| 当前关系 | 保持 Git 工程资产维护权威 | 按任务评估复用、受控对接 |
| 未来方向 | 提出经过实践验证的能力需求 | 核实接口、版本引用、权威归属和同步边界 |

讲解与边界：不将知识图谱平台现有自动化流程作为 Haven 强制设计约束，不预建额外全量图谱、选型引擎或全自动编排。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)

## 23 · 五类专业角色：明确职责与交付物

**角色表示专业责任，不等于固定岗位或固定 Agent 数量。**

| 角色 | 责任 | 交付物 |
| --- | --- | --- |
| 产品 | 政策、指标语义及业务决策 | 政策解读、指标定义及审批 |
| 模型设计 | 粒度、关系、模型契约 | 模型及必要变更 |
| 数据开发 | SQL、DF、BI 研发、自测 | 工程资产、调试证据 |
| 实施验证 | 选型、适配、独立核对及验收 | 选型清单、检出结果、结论 |
| 工具研发 | 原生平台与工具能力 | 可验证工具能力 |

讲解与边界：研发人员可以兼任验证角色，但不能省略独立预期与真实证据。职责聚焦，按任务实际缺口交接，不要求所有任务经过所有角色。

依据：[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 24 · Human、Agent、Skill、Tool 各司其职

**把语义决策与确定性操作分离，专业角色拥有责任，工具承担可靠执行。**

| 主题 | 内容 |
| --- | --- |
| Human | 业务决策、责任承担、必要审批及授权 |
| Agent | 专业理解、语义判断、分析及执行 |
| Skill | 可复用的专业场景工作方法 |
| Tool | 确定性查询、配置、执行、取证 |

讲解与边界：Instructions 定义专业职责和边界，Skill 引用专业规范而非复制，Tool 复用原生 API / MCP / GUI；强制权限由 Runtime、API 和数据库控制。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)、[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)

## 25 · 门禁：把必要判断与证据放在正确位置

**以准入、执行边界、交付门禁及必要 Human Gate 保障可信交接，不新增审批引擎。**

Entry Gate → 专业执行 / Execution Boundary → Exit Gate → Handoff

| 门禁 | 要求 |
| --- | --- |
| Entry | 任务范围、已确认依据、必要授权及输入 |
| Execution | 按授权操作；明确环境；不擅自改业务语义 |
| Exit | 交付物、证据、版本、限制与结论 |
| Human Gate 1 / 2 | 政策解读和指标业务定义正式审批 |

讲解与边界：PASS / FAIL / BLOCKED 必须基于证据。TFS 管理任务及审批，原生平台执行权限约束。具体映射及 Agent Eval 待实证。

依据：[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)

## 26 · 以可信资产交接，而不是口头上下文

**交接明确责任、输入版本、交付物、证据和待解决事项。**

| 交接 | 最小输入 / 输出 |
| --- | --- |
| 产品 → 模型 / 开发 | 已确认指标定义、政策来源、标签与数据需求 |
| 模型 → 开发 | 目标粒度、字段、键、增量契约 |
| 开发 → 实施验证 | 固定工程版本、依赖、适用条件、自测及限制 |
| 验证 → 对应责任人 | 独立预期、实际结果、首个差异、证据 |
| 交付 → 回流 | 实际交付版本、验收及可复用增量 |

讲解与边界：交接不强制 JSON/YAML 协议。业务语义问题回产品，模型问题回模型设计，通用工程缺陷回数据开发，工具问题回工具研发。

依据：[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)、[06 发布与实施复用](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/06-release-and-implementation-reuse.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 27 · 政策变化不意味着全链路重做

**政策版本变化、指标语义变化、工程实现变化是独立判断；按影响范围进行最小增量研发。**

政策差异 → Human Gate 1 → 指标语义差异 → Human Gate 2 → 按实际缺口复用或增量研发 → 必要验证、发布与回流。

讲解与边界：核实原件和适用范围、差异解读、Human Gate 1、指标分析与 Human Gate 2。语义不变时可更新映射并复用已有实现；语义变化后也只改受影响资产。运营需求可从已确认业务定义直接进入。

依据：[07 政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/07-policy-knowledge-and-extraction.md)、[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)

## 28 · 数据开发：从确认的业务语义到可复用工程资产

**检索优先、按差异研发、实际调试、自测及版本化交付。**

三个流程层次：业务生命周期（11）决定工程范围 → 数据开发（12）或实施验证（13）按任务选择 → 任务内部研发反馈按需复用。

已确认定义 → 检索 / Source Discovery → 模型及差异分析 → SQL / ETL / BI → 实际调试及自测 → Commit & Push

| 关键判断 | 处理方式 |
| --- | --- |
| 已有模型和实现满足 | 复用，不重做 |
| 源知识不足 | 获准 Source Discovery，必要时补充源模型 |
| 模型或实现缺口 | 在专业责任和授权范围内增量修改 |
| 运行或自测未通过 | 记录问题、证据及限制，修复再验证 |

讲解与边界：示范研发任务可以独立启动，依赖已确认的正式业务依据。Git 提交不代替实际 DF/BI 运行证据；涉及业务语义变化反馈产品。

依据：[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)

## 29 · Source Discovery：没有源模型也可以逐步积累

**从获准实际数据源出发，逐步沉淀可核实的源模型及取数知识。**

识别环境及数据源 → Metadata 查询 → 有界 Data Profiling → 语义与取数核实 → 03-sources 增量回流

讲解与边界：源模型是可选输入；真实数据源和授权才是探索前提。结构不自动证明业务语义。核实粒度、关联基数、枚举及时间，必要业务语义由责任人确认。未知不伪装为已核实。

依据：[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 30 · 软件工程与数据工程：建立等价的研发机制

**Agent 研发的关键不是一次性生成 SQL，而是能获取确定性反馈、持续修改直至满足验收。**

| 软件工程 | 数据工程 |
| --- | --- |
| Source Code / Edit | SQL、模型、Job/Task 配置、BI 技术口径 |
| Compile / Validate | SQL 解析、字段、类型、映射、配置校验 |
| Unit Test | SQL / DF Task 原生测试、状态及结果 |
| Integration Test | 必要完整 Job、上下游、增量和目标数据 |
| End-to-End Test | BI 原生计算、明细、筛选、画布结果 |
| Build / Review | 实际配置原生导出、转换同步、Git Diff 与测试证据 |
| Commit / Release / Deploy | 固定资产版本、标准发布及现场实施 |

讲解与边界：Compile / Build 是软件工程抽象；复用产品原生能力，不新增编译器、构建引擎、ETL DSL 或固定状态机。

依据：[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)

## 31 · 一次研发任务内部的工程反馈循环

**Context → Edit → Validate → Test → Build → Review。失败由真实错误及数据差异驱动修复，而非手工反复页面操作。**

Context → Edit → Validate → DF Test → 必要集成及 BI Test → PASS Build → Review → Commit；失败或 Review 不一致 → Diagnose → 修复复验 / BLOCKED。

讲解与边界：业务生命周期决定实际工程范围；数据开发与实施验证可连续或独立启动；本循环是任务内部反馈机制，现场适配也可按需复用。模型、完整 Job、BI 按影响范围测试；失败或 Review 不一致反馈诊断，未知先查询状态，不替代独立业务验证。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 32 · ETL 研发：修改 SQL，直接获得 DF 原生反馈

**不必每次修改都生成完整 JSON、导入整个作业；独立 SQL 便于编辑，DF 原生工具负责真实调试，验证后导出构建。**

固定 SQL/Job → 编辑 → DF 原生应用与测试 → FAIL 修复、PASS 必要集成测试与实际完整 Job 导出 → Review / Commit。

讲解与边界：非 SQL Task 使用原生配置；Build 必须对应同一实际被测配置，核实节点、依赖及变量等。导出与转换不是每次编辑的前置条件。现有 DF Skill 提供配置及导出方法，完整循环待实证。

依据：[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[DF 配置 Skill](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/09-agent-assets/skills/6-df-job-auto-config/SKILL.md)、[DF 导出 Skill](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/09-agent-assets/skills/7-df-job-export/SKILL.md)、[配置规范](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/08-knowledge/df/configuration-schema.md)

## 33 · 真实错误反馈驱动专业诊断与修复

**技术问题在授权范围内迭代，业务语义、环境权限及必要证据缺失则明确阻塞。**

| 原生反馈 | 诊断及后续动作 |
| --- | --- |
| SQL 语法 / 表字段缺失 | 实际错误、源模型、元数据、环境核实 |
| 类型 / 主键 / 数据量异常 | 模型、映射、粒度、关联基数、去重与增量 |
| 执行超时 | 先查询实际状态，获准分析执行计划与性能 |
| BI 指标差异 | 对齐版本、统计范围、水位、筛选与粒度，定位实际根因 |
| 业务、权限或证据不足 | BLOCKED，反馈对应专业责任人，不降低口径 |

讲解与边界：不可通过删除业务条件让测试通过，不盲目重复写入或回填；修复只复验实际影响范围。必要 Human 决策和独立验证不省略。

依据：[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 34 · BI 原生研发：从指标配置到实际展示反馈

**数据库 SQL 可以作为独立参照，但不能证明 BI 实际指标、下钻或画布显示正确。**

已确认业务 → 修改 BI 配置 → 原生应用、计算及查询 → FAIL 按根因修复 → PASS 导出、Review、Commit。

讲解与边界：测试范围包括实际指标计算、必要分子分母和明细、筛选/统计期间及画布组件。没有 API/MCP 可用时复用获准 GUI；缺少可靠原生结果或导出证据明确 BLOCKED。BI 所需能力尚未全部实证。

依据：[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)、[BI 产品知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/08-knowledge/bi/README.md)

## 35 · 实施验证：从现场真实条件出发

**与数据开发连续或独立启动，先核实适用业务，再选择最小改动的实现，最后独立验证。**

现场系统清单 → 兼容性与最小改动选型 → 环境选择及差异适配 → 配置 / 调试 → 检出表及独立核对 → 验收与回流

| 三类核心清单 | 生命周期 |
| --- | --- |
| Site System Inventory | 输入：现场系统身份、厂商、产品、版本及证据 |
| Job Selection List | 中间产物：候选基线、差异、改动和复验范围 |
| Verification Table | 输出：独立预期、实际结果及差异 |

讲解与边界：仅核对当前任务实际依赖，不要求完整调查全院所有系统。真实环境与权限通过原生机制确认；检出表是验证产物，不是新的统一生产模型。

依据：[06 发布与实施复用](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/06-release-and-implementation-reuse.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 36 · 反向诊断：找到首个不一致边界

**先建立独立业务预期，再由实际结果反向定位问题；按影响范围复验。**

| 证据边界 | 要核实什么 |
| --- | --- |
| 业务定义 / 预期 | 固定语义、统计粒度、范围、水位及独立参照 |
| 源系统 | 记录是否存在、有效性、时间、枚举和关联 |
| ODS / HDW / ODR / 标签 | 实际链路中的映射、转换、增量及计数 |
| BI | 实际分子分母、明细、聚合与技术口径 |
| 处理 | 漏计、多计、重复、未知；按根因反馈、复验 |

讲解与边界：独立预期不能以同源待测 SQL 为唯一真值；保留预期独有和实际独有对象，不能只比交集。患者级数据保留在获准环境，TFS 引用结论与证据。

依据：[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 37 · 发布版本与实际现场版本分开管理

**Git Tag 固定标准发布基线，实施时绑定真实适用版本；不默认选最新。**

| 版本维度 | 需固定的内容 |
| --- | --- |
| 政策组合 | 国家基线、地方覆盖、独立 NCIS 要求及适用时间 |
| 指标定义 | 已确认编码、Policy Mapping、固定 Commit |
| 工程实现 | 模型、Job/Task、SQL、BI 的 Tag / Commit 和路径 |
| 现场 | 系统清单、环境、实际部署及验证证据 |

讲解与边界：实际发布遵循既定年度节奏和真实范围；Tag 不代表仓库全部资产已验证或实际部署。新旧口径切换或历史重算需明确业务审批和复验范围。

依据：[06 发布与实施复用](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/06-release-and-implementation-reuse.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 38 · 最小改动量选型：按真实依赖比较

**先核实政策、口径、目标模型与数据可用性，再比较兼容性、改动量及复验成本。**

| 候选实现（假设） | 现场：HIS/EMR Winning 60 + 第三方 MR | 判断 |
| --- | --- | --- |
| Winning 5X | 可能涉及多个系统差异 | 比较实际依赖 |
| Winning 60 | 可能主要涉及病案适配 | 候选，待证据核实 |
| Winning 60 + 第三方 MR | 可能少量调整 | 优先核实实际存在性与兼容性 |

讲解与边界：这是设计推演，不表示第三方 MR 组合已存在或验证。系统版本相同不意味着字段及语义一致；未知保持待核实。源知识缺失时进行 Source Discovery。

依据：[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[06 发布与实施复用](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/06-release-and-implementation-reuse.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 39 · 每一次有效实施，都为下一次积累能力

**标准资产→现场选型→适配验证→可复用增量回流→后续发布及实施。**

标准资产 → 最小改动量选型 → 多现场适配验证 → 可复用增量 → 后续标准资产。

讲解与边界：回流的是经过确认、适用条件明确的通用增量，不是整套医院分支或患者数据；实际现场问题按根因修复。长期可支撑 BI 和其他业务应用。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[06 发布与实施复用](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/06-release-and-implementation-reuse.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 40 · 主案例：育龄期女性癫痫患者妊娠宣教执行率

**已有真实政策、指标解析、标签与 Winning 5X / 60 SQL 资产；端到端业务结果尚未验证。**

政策与指南 → 指标 / 标签 → 源模型 / 目标模型 → 5X / 60 SQL / DF → BI 口径 → 独立验证与回流

| 已记录静态观察 | 待核实风险 |
| --- | --- |
| 统计对象 | 人数 vs 出院人次、年度去重 |
| 育龄期条件 | 年龄、月经状态和生育可能 |
| 咨询要求 | 一年内至少一次咨询及取数依据 |
| 技术差异 | 年龄锚点、月经史、宣教来源 |

讲解与边界：案例指标代码 RATE_IP_WDO_DIS_PAT_CNT_EP_WCA_PREG。不能把未记录绝经直接等同月经周期正常；不能把单次住院文书自动当作年度咨询证据。静态差异不等于认定最终结果错误。

依据：[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 41 · 案例第一步：确认政策与指标语义

**从正式原件裁决业务条件，固定已确认语义；保留尚未决策的取数限制。**

| 专业检查 | 输出 |
| --- | --- |
| 正式政策及指南版本 | 原件位置、适用范围及政策关系 |
| 年龄、月经状态、生育可能 | 产品确认的业务条件、未知处理 |
| 年度咨询及计数粒度 | 时间锚点、对象键、分子分母、去重 |
| 标签与指标关系 | 统一定义、映射、共享字典及审批引用 |

讲解与边界：现有政策提取和指标清单是待核实输入，不是假定已审批。演示可打开仓库真实资产，检查标准版本和政策映射；实际修改需走对应业务审批。

依据：[07 政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/07-policy-knowledge-and-extraction.md)、[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)

## 42 · 案例第二步：对比已有实现并选择最小改动

**以统一语义比较 5X 与 60 SQL、源字段、目标模型和完整 Job 依赖。**

| 演示对象 | 核实重点 |
| --- | --- |
| Job / Task | 按专题查找同一 Task 的不同实现 |
| 5X / 60 SQL | 年龄锚点、月经史、宣教取数及真实差异 |
| 源目标模型 | 字段、粒度、关联和取数证据 |
| 实际 DF / BI | 配置、调试结果、数据水位和最终口径 |

讲解与边界：不直接将不同版本 SQL 合并为万能脚本。先由产品裁决语义，源模型和数据开发确认必要适配，再做运行验证。已有 SQL 迁移不等于 SQL 已运行。

依据：[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)

## 43 · 案例研发演示：真实资产上的一次 Edit–Test–Build

**以神经系统专业 SQL 型 Task 的最小变更为试点；以下是演示计划，不是已经运行成功的结果。**

| 演示环节 | 实际操作与证据 |
| --- | --- |
| Context | 固定指标、源模型、Job / Task / Node 及实际 DEV/UAT 环境 |
| Edit / Validate | 从现有 SQL 出发，按已确认业务要求改动；核对字段及配置 |
| DF Test / Diagnose | 原生测试、读状态和日志；如出现真实错误，按根因修复复验 |
| BI Test（按影响） | 实际 BI 原生查询与独立预期对照 |
| Build / Review | 原生导出同一已测试 Job；保留 Excel、转换 JSON、同步 SQL；核对 Diff |
| Commit / Handoff | 固定工程版本及 TFS 证据，交接独立实施验证 |

讲解与边界：真实试点需审批、授权环境、实际工具及数据。没有条件就展示已有资产和明确的阻塞，不编造报错或测试通过。测量单次修改到反馈、Task 总耗时与人工介入耗时。

依据：[08 指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/08-indicator-knowledge-and-analysis.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)、[DF 导出 Skill](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/09-agent-assets/skills/7-df-job-export/SKILL.md)

## 44 · 同样是 40%，明细仍可能错

**示意检出表：两边分子分母相同，但六个业务对象中四个存在差异。**

预期和实际均 40%，但 4/6 个对象存在差异。虚构样本。

| 对象 | 预期分母 | 实际分母 | 预期分子 | 实际分子 | 结论 |
| --- | --- | --- | --- | --- | --- |
| V001 | 1 | 1 | 1 | 1 | 一致 |
| V002 | 1 | 1 | 0 | 0 | 一致 |
| V003 | 1 | 1 | 1 | 0 | 分子漏计 |
| V004 | 1 | 0 | 0 | 0 | 分母漏计 |
| V005 | 0 | 1 | 0 | 0 | 分母多计 |
| V006 | 1 | 1 | 0 | 1 | 分子多计 |
| 合计 | 5 | 5 | 2 | 2 | 4 个对象差异 |

讲解与边界：设计 13 的虚构样本，非真实医院数据。预期和实际均 2/5=40%；明细差异仍需诊断、修复与复验。不能以结果一样替代业务正确性。

依据：[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 45 · 辅助案例：从作业资产到可复用知识

**以 WiNEX-患者信息作业展示作业解析，以多厂商组合假设展示实施选型。**

| 主题 | 内容 |
| --- | --- |
| 真实资产：WiNEX-患者信息 | DF 原始配置、源目标模型关系、SQL 与工程化存储 |
| 假设场景：多厂商组合 | 病案、EMR、康复等系统来自不同产品及版本，按 Task 真实依赖选型 |

讲解与边界：团队现场演示：先打开 01/02 业务知识；再查看 03-sources、05-etl Job/Task；最后展示现场清单、候选选型与示意检出表。不要声称假设组合已上线。

依据：[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 46 · 复用现有平台，把真实缺口转化为能力需求

**Haven 不重建平台；按 Edit–Test–Build 真实闭环中的阻塞优先补足原生工具能力。**

| DF 目标能力 | BI 目标能力 |
| --- | --- |
| 数据源、表字段和元数据 | 指标定义及技术口径 |
| SQL 校验和执行 | 指标计算、调试、明细与聚合 |
| Job / Task 配置与导入导出 | 画布配置管理及发布 |
| 运行、日志、调度与差异 | 版本、实际配置及结果验证 |

讲解与边界：上述是目标能力需求，不表示全部可调用。MCP / API 复用原生执行，实际身份与授权由原生平台控制，产品 MCP 源码仍归各产品仓库。

依据：[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 47 · AI-Native 产品的六项能力要求

**MCP 化不等于 AI-Native 化。按实际专业任务评价必要能力及真实证据，不以工具数量或自动化程度衡量。**

| 特征 | Haven 场景下的最小要求 |
| --- | --- |
| Discoverable · 能力可发现 | 可定位适用能力、对象、参数及范围 |
| Understandable · 语义可理解 | 工具语义、业务规则、来源版本、返回和错误可解释 |
| Actionable · 能力可执行 | 按权限调用原生操作并核实实际对象 |
| Observable · 执行可观测 | 获取真实状态、日志、必要结果及失败原因 |
| Verifiable · 结果可验证 | 确定性校验、测试、结果比对和可追溯证据 |
| Governable · 过程可治理 | 原生权限、环境、版本、责任和必要审批边界 |

讲解与边界：六项为 Haven 的设计参考，不是外部行业标准或统一成熟度评分；不要求所有只读工具满足全部执行能力。优先通过真实任务识别原生能力缺口，不新增 Gateway 或治理平台。

依据：[01 设计原则](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/01-design-principles.md)、[04 面向 Agent 的平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[39 AI-Native 原始讨论与图表](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)

## 48 · 已有技术基础，不从零建设

**DF 与 WxP 已有可追溯的工具清单、Skill、配置规范和模型采集记录；完整 Agent 反馈闭环仍需验证。**

| 主题 | 内容 |
| --- | --- |
| 144 | DF-96 注册 MCP 工具（2026-12-01 tools/list） |
| 24 | DF-96 工具功能域 |
| WxP MCP | WiNEX HIS、病案、护理文书、EMR 模型发现与采集记录 |

| 证据 | 可验证范围 / 局限 |
| --- | --- |
| DF 配置与导出 Skill | 现有操作方法及部分实测导出案例；工具名或注册不证明所有接口可用 |
| DF 模型与配置规范 | 原生 Excel、模型化 JSON、独立 SQL；不能假定 JSON 直接导入 |
| BI / 知识图谱 | 能力目标已明确；原生接口、权限、结果及正式对接待实证 |

讲解与边界：演示仓库中的真实文档，不宣称 144 个工具逐项调用通过。以实际任务核实 Job/Task 修改、测试、日志、导出和 BI 查询；优先修复阻塞。

依据：[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[DF-96 工具清单](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/08-knowledge/df/mcp/df-96-tool-list.md)、[DF 配置 Skill](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/09-agent-assets/skills/6-df-job-auto-config/SKILL.md)、[DF 导出 Skill](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/09-agent-assets/skills/7-df-job-export/SKILL.md)、[配置规范](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/08-knowledge/df/configuration-schema.md)、[WxP MCP 实测知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/08-knowledge/wxp-mcp/README.md)、[BI 产品知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/08-knowledge/bi/README.md)

## 49 · 当前已有设计基线和部分真实资产整理

**严格区分设计、静态资产整理、已验证运行和实际效果。**

| 主题 | 内容 |
| --- | --- |
| 13 | 现行设计文档（README 列表） |
| 5 / 2 | 专业角色 / 核心工程子流程 |
| 4 / 6 | 专科质控专题 / Job |
| 21 / 29 | Task 目录 / SQL 文件 |

| 已有 | 仍待实际验证 |
| --- | --- |
| 架构、角色、知识资产、研发和实施流程设计 | 专业 Agent / Skill、工具权限、完整业务闭环 |
| 国家、地方、NCIS 第一轮归集及专题目录整理 | 逐项正式政策、语义审批及复用映射 |
| 专科质控 Job / Task / SQL 迁移 | 实际运行、数据一致性、效率提升 |

讲解与边界：数字来自现行 README 和设计 09 的迁移记录，不是重新全仓统计，也不是通过验证的数量。最新源模型沉淀按仓库实际记录核实。DF-96 已采集 144 个注册工具、24 个功能域，配置和导出 Skill 有部分实测记录；WxP MCP 有 WiNEX 模型采集记录。完整 DF / BI 研发反馈闭环、图谱对接和效能数据尚待验证。当前仍为 Exploration / Brainstorming。

依据：[02 工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md)、[05 业务源系统知识](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/05-source-system-knowledge.md)、[07 政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/07-policy-knowledge-and-extraction.md)、[09 ETL 资产设计](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/09-etl-assets-and-directory-design.md)、[10 质量指标目录](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/10-quality-indicator-directory-design.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 50 · 价值必须用可比任务的真实证据度量

**先积累传统执行模式基线和试点真实结果，不预设效率提升百分比。**

| 优先指标 | 建议定义 |
| --- | --- |
| 研发周期 | 同类范围从确认输入到工程资产交付的时间 |
| 实施周期 | 现场识别至验证交付的时间 |
| Task 复用率 | 实际复用 Task / 本次需实施 Task，区分直接复用与适配 |
| 首次验证通过率 | 首次独立验证通过任务 / 已实际执行首次验证任务 |
| 现场问题重复发生 | 按同类已知根因及可比统计范围观察 |
| 研发反馈速度 | 单次修改至真实测试反馈的耗时 |
| Task 总耗时与人工介入 | 记录执行、等待、人工操作与返工；按同类任务比较 |
| 研发测试及交付 | 首次测试通过率、诊断修复、Build 与 BI 端到端验证耗时 |

讲解与边界：记录任务复杂度、数据可用性、实际人工返工与复验范围；优先利用 TFS 与 Git 现有证据，不建设额外度量平台。AI 交付质量与人工修正成本可随真实试点增量评估。

依据：[06 发布与实施复用](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/06-release-and-implementation-reuse.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 51 · 先完成一个真实闭环，再逐步扩展

**当前目标不是全自动化，而是以最小案例验证必要能力及收益。**

| 阶段 | 目标与验收 |
| --- | --- |
| 1 · 设计与资产基础（当前） | 候选架构、流程及可用于试点的真实资产 |
| 2 · 最小业务闭环 | 神经系统指标：真实审批、Edit–Test–Build、BI 原生查询（按影响）、独立数据核对与回流 |
| 3 · Agent 与平台能力 | 按实际阻塞完善 Skill、MCP、权限和专业任务交付 |
| 4 · 多现场复用 | 多系统、多版本选型，实际复用及质量对比 |
| 5 · 规模化推广 | 扩展业务板块，持续积累与渐进自动化 |

讲解与边界：五阶段已纳入 02 架构验证与演进路线，可以交叉推进，不是强制流水线。先完成真实业务闭环，再按实际阻塞验证原生能力及多现场复用。

依据：[02 架构验证与演进路线](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/02-workspace-architecture.md#八架构验证与演进路线)、[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[06 发布与实施复用](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/06-release-and-implementation-reuse.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)、[12 数据开发流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/12-data-development-workflow.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

## 52 · 本次希望形成的共识与支持

**确定一个真实指标试点，验证工作方式，再决定推广和能力建设。**

| 主题 | 内容 |
| --- | --- |
| 业务范围 | 确认代表性神经系统指标及正式政策 / 指标责任人 |
| 协作支持 | 产品、模型、开发、实施验证与工具研发参与 |
| 环境与权限 | 获得必要测试环境、DF/BI 原生工具、图谱独立知识服务及获准数据 |
| 验收共识 | 审批、固定版本、独立证据、缺口记录和回流 |

讲解与边界：领导版结束时明确支持事项，不预先承诺未实证的效率和人员投入。团队版落实到真实 TFS 任务、责任及可验收产物。

依据：[03 角色与协作](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/03-roles-and-collaboration.md)、[04 平台能力](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/04-platform-capabilities.md)、[11 政策与指标生命周期](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/11-policy-indicator-lifecycle.md)、[13 实施验证流程](https://github.com/lilei921/winning-dps-haven/blob/977f10f081cb47d8a7d4708df881d729c145abd8/00-docs/design/13-implementation-validation-workflow.md)

