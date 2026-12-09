# 38 · Agent 平台能力整合与数据研发工程化

## 用户

刚刚我看了一下，有2块的逻辑和流程是不是少了？一个是整合目前的bi知识图谱平台、df和bi工具，面向agent的方式进行整合。第二个是etl开发，抽象为类似编程的流程：修改、编译、测试、build等机制，比如修改SQL、df原生mcp测试、测试通过后导出、测试报错继续修改、bi的展示原生查询等。这两块没有体现，因为研发过程，也是目前比较耗时的环节。

## 助手

是的，这两块确实没有得到充分体现，而且我认为不是简单补充两页汇报内容的问题，而是**当前汇报对 Haven 核心研发能力的表达存在明显不足**。

我重新核对了仓库中的 04-platform-capabilities.md、09-etl-assets-and-directory-design.md、12-data-development-workflow.md，以及之前关于 BI 知识图谱平台和 DF 原生研发的讨论。

目前汇报比较充分地体现了知识工程、业务流程、专业协作和实施复用，但是对于以下两个问题讲得不够深入：

- **Agent 如何整合现有的知识、数据和工具能力，形成完整的专业研发环境？**
- **Agent 如何像软件工程师开发代码一样，完成数据模型、SQL、ETL、BI 的迭代研发、调试、测试和构建？**

这两个问题实际上关系到 Haven 能否真正解决目前数据研发耗时较长的问题，也是 Haven 从知识管理走向 AI-Native Data Engineering 的关键。

# 一、重新认识 Haven 的核心能力体系

我建议将 Haven 的核心能力进一步提炼为四部分。

```mermaid
flowchart TD
 H["Haven<br/>AI-Native Data Engineering Workspace"]
 H --> K["01 知识工程<br/>政策 · 指标 · 源系统 · 模型 · 工程知识"]
 H --> I["02 面向 Agent 的能力整合<br/>知识图谱 · DF · BI · DB · API / MCP"]
 H --> E["03 数据研发工程化<br/>Edit → Validate → Test → Build → Review"]
 H --> V["04 实施验证与持续复用<br/>选型 · 适配 · 对账 · 交付 · 回流"]
 K --> A["Human / Agent 专业协作贯穿全过程"]
 I --> A
 E --> A
 V --> A
```

| 核心能力 | 解决的问题 |
|---|---|
| 知识工程 | Agent 如何理解业务、获取可信上下文 |
| 面向 Agent 的能力整合 | Agent 如何使用现有平台开展工作 |
| 数据研发工程化 | Agent 如何完成高效率、可迭代的研发 |
| 实施验证与持续复用 | 如何保证数据正确并降低后续交付成本 |

之前的汇报重点集中在第一、第四部分，而第二、第三部分主要以平台能力清单和宏观研发流程的形式呈现，没有形成完整的机制说明。

# 二、第一块：面向 Agent 的现有平台能力整合

## 2.1 不应该只是介绍现有平台，而应该介绍如何形成统一研发环境

目前汇报中主要描述了 DF、BI、知识图谱平台分别具有什么能力，但没有说明 Agent 如何在一次专业任务中组合使用这些能力。

这两者有本质区别。

我们真正希望实现的是：**将目前分散在不同系统、不同操作界面中的专业能力，整合为 Agent 可以按任务自主调用的研发能力。**

```mermaid
flowchart TD
 T["TFS · 业务需求与研发任务<br/>Human · 专业责任与必要审批"] --> A["Agent Runtime<br/>产品 Agent · 模型 Agent · 数据开发 Agent · 实施验证 Agent<br/>Instructions · Skill · Tool Selection · Context"]
 A <--> H["Haven / Git Workspace<br/>共享知识 · 工程资产 · 专业方法 · 环境上下文"]
 H --> M["面向 Agent 的工具能力接入<br/>原生 MCP / API / DB Tools · 授权与环境选择"]
 M --> K["BI 知识图谱平台<br/>知识检索 / GraphRAG<br/>依赖关系 / 血缘分析<br/>资产发现 / 影响分析"]
 M --> D["DF<br/>Job / Task / Node<br/>SQL / 配置修改<br/>执行 / 日志 / 导出"]
 M --> B["BI<br/>指标及技术口径<br/>指标计算 / 原生查询<br/>画布 / 组件 / 发布"]
 M --> W["DB / WxP MCP<br/>源模型 / 元数据<br/>数据探索 / SQL 查询<br/>取数证据 / 数据验证"]
 K --> R["真实研发结果 · 验证证据 · 资产回流"]
 D --> R
 B --> R
 W --> R
```

目标逻辑架构：表达能力组合关系，不代表新建统一 MCP Gateway 或所有接口已完成对接。

这里的整合不是重新研发一套大而全的平台，也不是将所有功能迁移到 Haven，而是让各平台的能力能够被 Agent 直接发现、理解和调用。

## 2.2 明确各平台在 Agent 研发体系中的定位

| 平台 | 能力定位 | Agent 如何使用 |
|---|---|---|
| Haven / Git | Knowledge & Engineering Workspace | 阅读、修改、比较、维护知识和工程资产 |
| BI 知识图谱平台 | Knowledge Discovery | 发现知识、检索关联资产、分析血缘及变更影响 |
| DF | Data Engineering | 修改 SQL、配置作业、执行测试、读取日志、导出配置 |
| BI | BI Engineering | 修改技术口径、执行指标计算、查询画布及展示结果 |
| WxP MCP | Model Discovery | 查询 WiNEX 业务系统模型、实体、字段及关系 |
| DB | Data Exploration & Verification | 探索实际数据、验证 SQL、核对业务结果 |
| TFS | Task Management | 获取任务、明确责任、记录审批与交付证据 |

其中 WxP MCP 也是值得在汇报中增加的实际案例。目前仓库已经积累了 WiNEX HIS、病案管理、护理文书、电子病历等模块的模型查询知识和实际采集记录。

这说明 Haven 并不需要完全依靠人工维护所有源模型知识，可以利用已有模型平台能力进行渐进积累。

## 2.3 BI 知识图谱平台的整合应该更加明确

之前我们讨论时确定，暂不采用知识图谱平台的全自动开发流程，但这并不意味着不整合知识图谱平台。

应当区分两个层面：

| 整合内容 | 建议 |
|---|---|
| 知识检索、GraphRAG | 复用 |
| 政策与指标知识查询 | 复用 |
| 模型、ETL、BI 资产关联 | 复用 |
| 上下游依赖及血缘分析 | 复用 |
| 变更影响分析 | 复用 |
| 规则校验及知识治理 | 按实际需求评估复用 |
| 知识入图、资产同步 | 按权威归属受控对接 |
| 全自动研发流程 | 暂不采用 |
| 固定多步骤研发编排 | 暂不采用 |

**整合平台能力，不等于采用平台的研发流程。**

Haven 负责定义专业工作模式、工程契约和资产管理方式；知识图谱平台提供可以被独立调用的知识服务；DF 和 BI 提供实际研发与运行能力。

最终哪些知识由 Git 维护、哪些由其他平台维护、如何建立版本引用和同步机制，需要在实际对接时进一步确认，避免双重维护。

---

# 三、第二块：数据研发工程化

这部分我认为应该提升为独立的核心章节，甚至是 Haven 汇报中最重要的技术章节之一。

## 3.1 将数据研发抽象为软件工程研发过程

传统软件研发已经具有非常成熟的工作模式：

```mermaid
flowchart LR
 E["Edit"] --> C["Compile"] --> T["Test"] --> B["Build"] --> R["Review"]
 T -.失败 → 修改 → 重新测试.-> E
 R --> D["Commit → Release → Deploy"]
```

Agent 在代码研发领域能够高效工作，一个重要原因就是已经具备这样的确定性反馈机制。

Agent 可以修改代码，可以通过编译器发现错误，可以执行测试，可以根据测试结果继续修改，直到形成符合交付要求的构建产物。

数据研发同样可以建立类似机制。

| 软件工程 | 数据工程 |
|---|---|
| Source Code | SQL、模型定义、Job/Task 配置、BI 技术口径 |
| IDE / Editor | Haven Workspace |
| Edit | 修改 SQL、模型、DF 作业及 BI 配置 |
| Compile / Validate | SQL 解析、语法、字段、类型、映射及配置校验 |
| Unit Test | SQL 测试、Task 独立执行、结果核对 |
| Integration Test | 完整 Job 执行及上下游依赖验证 |
| End-to-End Test | BI 原生指标查询、明细及画布结果验证 |
| Build | 原生配置导出、结构化转换、工程资产同步 |
| Code Review | SQL Diff、配置 Diff、模型及测试证据评审 |
| Commit / Push | Git 版本化研发成果 |
| Release / Deploy | 标准版本发布及现场实施 |

其中 Compile 和 Build 是软件工程意义上的抽象，不需要真的为 DF 建设独立编译器或构建系统。

需要的是利用 DF、BI 已有原生能力，形成等价的工程研发反馈闭环。

## 3.2 完整的数据研发工程闭环

建议新增下面这张图，作为 Haven 的核心架构图之一。

```mermaid
flowchart TD
 T["研发任务 · 已确认业务定义<br/>TFS / Policy / Indicator"] --> C["Context · 获取研发上下文<br/>Git / 知识图谱 / 源模型 / DB"]
 C --> E["Edit · 修改工程资产<br/>SQL / Model / Job / Task / BI"]
 E --> V["Validate · 静态及配置校验<br/>SQL / 字段 / 类型 / 参数 / 依赖"]
 V --> T1["Test · DF 原生测试<br/>Task / Job 执行、日志、实际结果"]
 T1 --> T2["Integration Test · 集成测试<br/>目标数据、加工链路及依赖验证"]
 T2 --> T3["BI Test · 原生查询与验证<br/>指标计算、明细、筛选与画布结果"]
 T3 --> G{"测试通过？<br/>实际证据"}
 G -->|FAIL · 错误诊断 → 继续修改| E
 G -->|PASS| B["Build · 构建工程交付产物<br/>原生导出 / JSON 转换 / SQL 同步"]
 B --> R["Review · 研发交付评审<br/>Git Diff / 配置一致性 / 测试证据"]
 R -.Review 不通过 → 修复及复验.-> E
 R --> P["Commit & Push<br/>固定工程资产版本及 TFS 交付引用"]
 P --> I["Release / Implementation<br/>实施验证 / 必要授权发布 / 知识回流"]
```

目标研发循环。任一实际测试失败均可提前进入诊断；BI、模型及完整 Job 测试按任务影响范围执行，不强制所有任务遍历全部环节。

这张图与原来的数据开发流程图有所区别。

原有流程图偏向**业务任务如何流转以及如何形成工程资产**，而这张图重点体现**一次研发任务内部，Agent 如何反复修改、执行、获取反馈并逐步完成研发**。

两个层次都需要保留。

---

# 四、ETL 研发：进一步细化 Agent 的工作方式

## 4.1 SQL 型 Task 的研发循环

例如目前专科质控中的标签前置 SQL，Agent 可以按照以下方式工作。

```mermaid
flowchart TD
 S["读取 Haven 中的 SQL"] --> E["Agent 修改 SQL<br/>结合业务定义、模型和已有实现"]
 E --> M["DF MCP / API 应用修改<br/>定位实际 Job / Task / Node"]
 M --> T["DF 原生测试执行<br/>获取执行状态、日志、结果"]
 T --> G{"测试通过？"}
 G -->|报错诊断及修改| E
 G --> X["DF 原生 Job 导出<br/>实际配置、原始 Excel、结构化 JSON"]
 X --> C["同步、Review、Commit<br/>SQL 与实际配置一致性核对"]
```

这里尤其需要强调：**Agent 不需要每修改一次 SQL，就生成一次完整 JSON，再导入整个作业。**

对于已有 SQL 型 Task：

- 独立 SQL 是便于研发、修改和评审的文本维护入口。
- DF MCP 是应用修改、执行测试及获取反馈的工具入口。
- 原生 Excel 和 JSON 是实际配置的版本化快照。
- 验证通过后，再导出、转换并同步对应工程资产。

这种设计能够显著缩短理论上的研发反馈路径，实际效率提升幅度由试点测量。

## 4.2 测试反馈如何驱动 Agent 继续研发

| DF 或数据库返回的问题 | Agent 的后续处理 |
|---|---|
| SQL 语法错误 | 根据实际错误信息修改 SQL |
| 表或字段不存在 | 查询元数据、源模型及实际环境 |
| 数据类型不匹配 | 核对目标模型及字段映射 |
| 主键冲突 | 检查数据粒度、关联基数及去重 |
| 数据量异常 | 检查过滤条件、关联及增量逻辑 |
| 执行超时 | 分析实际执行计划及 SQL 性能 |
| 指标计算差异 | 检查上下游实现及已确认业务语义 |
| 配置或权限不足 | 明确阻塞，反馈对应责任人 |

对于技术问题，Agent 可以在授权范围内自主进行修改、测试和迭代。

对于业务口径不明确、环境权限不足或真实数据证据缺失的问题，Agent 不应该为了让测试通过而自行降低业务标准。

## 4.3 当前其实已经具备部分技术基础

我重新阅读了现有 DF MCP 工具清单及相关 Skill。

| DF-96 MCP 工具清单 | 工具功能域 |
|---|---|
| 144 | 24 |
| 已实际获取的注册工具 | 数据源、作业、任务、日志等 |

相关资产已经包括：

| 现有资产 | 用途 |
|---|---|
| [DF MCP 工具清单](https://github.com/lilei921/winning-dps-haven/blob/main/08-knowledge/df/mcp/df-mcp-user-guide.md) | 原生工具发现及能力分析 |
| [df-job-auto-config Skill](https://github.com/lilei921/winning-dps-haven/blob/main/09-agent-assets/skills/6-df-job-auto-config/SKILL.md) | 作业配置、研发及修复 |
| [df-job-export Skill](https://github.com/lilei921/winning-dps-haven/blob/main/09-agent-assets/skills/7-df-job-export/SKILL.md) | 原生作业导出及校验 |
| [DF 作业配置存储规范](https://github.com/lilei921/winning-dps-haven/blob/main/08-knowledge/df/configuration-schema.md) | JSON 转换与版本化存储 |
| [DF 产品模型](https://github.com/lilei921/winning-dps-haven/blob/main/08-knowledge/df/models/df-tables.md) | Job、Task、Node 等产品元数据 |
| [WxP MCP 知识](https://github.com/lilei921/winning-dps-haven/blob/main/08-knowledge/wxp-mcp/README.md) | 源模型发现及查询 |

这部分应该在汇报中作为已有技术基础展示，而不是完全以未来设想的方式介绍。

需要区分的是，144 个工具已经完成清单采集，但不代表所有工具均经过实际调用验证。完整的 Agent 研发闭环仍需实证。

---

# 五、BI 研发也需要形成类似的工程闭环

如果只有 ETL 的工程化研发，而 BI 仍然完全依赖人员进入页面进行配置、查询和验证，那么整个数据工程链路仍然存在断点。

BI 需要形成自己的研发反馈循环。

```mermaid
flowchart TD
 S["已确认的指标业务定义<br/>统一语义、统计粒度及计算规则"] --> E["Agent 修改 BI 工程配置<br/>数据集 / 技术口径 / 画布组件"]
 E --> B["BI 原生 API / MCP<br/>应用变更、执行指标计算"]
 B --> Q["BI 原生查询<br/>聚合结果、业务明细、筛选条件"]
 Q --> G{"验证通过？"}
 G -->|定位 BI / ETL / 模型问题| E
 G --> X["导出 BI 配置及研发成果<br/>版本化 / Review / Commit"]
```

BI 原生查询非常关键，因为直接使用数据库 SQL 模拟 BI 指标计算，不能证明实际 BI 展示结果正确。

真正需要验证的是：

| 验证层次 | 验证内容 |
|---|---|
| 数据层 | HDW、ODR、标签及目标数据是否正确 |
| 指标层 | BI 实际计算结果是否正确 |
| 明细层 | 分子、分母、业务对象及下钻结果 |
| 展示层 | 画布、组件、筛选、统计期间及交互 |
| 业务层 | 是否符合已经确认的业务定义 |

BI 原生指标查询、明细获取、画布验证及配置导出能力，应当成为下一阶段工具研发的重要能力需求。目前仓库中的 BI 产品知识尚未证明这些接口全部可用。

---

# 六、重新定义研发效率提升的来源

这两块内容补充以后，Haven 的价值才能更加完整地体现。

之前我们主要强调知识复用和现场实施复用，但研发效率提升实际上来自多个环节。

| 效率提升环节 | 主要机制 |
|---|---|
| 业务理解 | 政策及指标知识复用 |
| 研发准备 | 知识图谱检索、源模型发现、影响分析 |
| SQL 研发 | Agent 基于已有资产进行增量修改 |
| DF 配置 | 原生 MCP/API 操作，减少人工页面配置 |
| 调试测试 | 自动获取日志、错误诊断、修改及重新测试 |
| BI 研发 | 原生指标配置、计算与展示验证 |
| 工程交付 | 验证后原生导出、转换、Diff、版本管理 |
| 现场实施 | 最小改动量选型、适配及知识回流 |

其中研发、调试和测试涉及大量高频操作，可能是 AI-Native 模式下最值得优先投入的提效环节。

建议新增以下研发度量，用来验证价值，而不是单纯统计 Agent 执行了多少次工具调用。

| 研发指标 | 衡量目标 |
|---|---|
| 单次修改到测试反馈的耗时 | 研发反馈速度 |
| 单个 Task 研发总耗时 | 实际研发效率 |
| 人工操作及介入耗时 | 人员投入成本 |
| 首次测试通过率 | 研发质量 |
| 错误诊断及修复耗时 | Agent 自主研发能力 |
| 工程资产同步及交付耗时 | Build 与交付效率 |
| BI 端到端验证耗时 | 完整数据产品研发效率 |

---

# 七、重新调整汇报整体结构

我建议将原来的十个章节调整为十二个章节，并提升新增两块的优先级。

| 章节 | 主题 | 调整 |
|---:|---|---|
| 01 | 背景与业务挑战 | 保留，增加研发调试耗时问题 |
| 02 | Haven 建设愿景与目标 | 强化 |
| 03 | Haven 整体架构 | 调整 |
| 04 | 知识工程与共享资产体系 | 保留 |
| 05 | 面向 Agent 的平台能力整合 | **新增核心章节** |
| 06 | 专业角色与人机协同 | 保留 |
| 07 | 数据产品端到端业务流程 | 保留 |
| 08 | 数据研发工程化 | **新增核心章节** |
| 09 | 版本、现场实施与知识回流 | 保留 |
| 10 | 实际业务案例 | 增加 Agent 研发调试案例 |
| 11 | 平台能力建设与技术演进 | 聚焦实际能力缺口 |
| 12 | 当前进展、建设价值与落地路线 | 增加研发效能评价 |

领导版建议从 16 页扩展至约 19～20 页，团队讲解版从 39 页扩展至约 46～48 页。重点增加整合架构、软件工程与数据工程对照、ETL 研发循环、BI 研发循环及实际案例演示。

# 八、正式设计文档是否需要同步调整？

需要，但不必新增大量设计文档。

经过重新阅读，现有设计实际上已经包含部分机制，只是没有充分抽象和串联。

| 设计文档 | 建议调整 |
|---|---|
| 02-workspace-architecture.md | 增加面向 Agent 的平台能力整合逻辑架构 |
| 04-platform-capabilities.md | 明确知识图谱、DF、BI、WxP、DB 的能力整合及职责 |
| 09-etl-assets-and-directory-design.md | 明确 Edit、Test、Build 各阶段的工程资产关系 |
| 12-data-development-workflow.md | 增加完整研发反馈循环及 DF、BI 子流程 |
| presentation-plan.md | 更新汇报主线和章节 |
| overview.md | 增加两块核心内容 |
| leadership.html | 增加领导汇报级图示及价值说明 |
| team.html | 增加详细研发机制及案例 |

遵循 One Rule One Owner 原则，04 负责平台能力及整合边界，09 负责 ETL 工程资产规范，12 负责研发过程，不重复维护相同规则。

本轮先完成了缺口分析及候选设计，尚未修改仓库，也未实际调用 DF、BI 或知识图谱平台验证完整循环。

---

# 九、最终思考：Haven 是否可以理解为数据工程领域的 Agent Harness？

从这两块内容进一步深入思考，我认为 Haven 已经具备了数据工程领域 Agent Harness 的设计特征。

```mermaid
flowchart TD
 H["Haven<br/>Data Engineering Agent Harness"]
 H --> C["Context Engineering<br/>政策 · 指标 · 源模型 · 工程资产 · 知识图谱"]
 H --> P["Professional Capability<br/>Instructions · Skill · Human / Agent"]
 H --> T["Tool Integration<br/>DF · BI · DB · WxP · MCP / API"]
 H --> F["Engineering Feedback Loop<br/>Edit · Validate · Test · Build · Review"]
 H --> A["Asset Lifecycle<br/>Commit · Release · Deploy · Validate · Reuse"]
```

它为专业 Agent 提供可信上下文、专业工作方法、原生工具、确定性研发反馈、工程交付机制和持续积累能力。

不过，我不建议因此修改 Haven 的正式定位，也不需要额外建设一套 Harness Runtime。仍然保持 **AI-Native Data Engineering Workspace** 的总体定位，Agent Harness 作为其中的专业能力建设视角。

**知识工程解决 Agent 懂不懂业务的问题，平台能力整合解决 Agent 能不能做的问题，研发工程化解决 Agent 能不能持续迭代、正确完成的问题，实施验证则解决最终交付结果是否可信的问题。**

补充这两块之后，整个 Haven 的设计逻辑和汇报逻辑才真正形成完整闭环。
