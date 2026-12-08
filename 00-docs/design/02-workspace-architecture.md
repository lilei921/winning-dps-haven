# 02 工作空间架构

> 阅读版：[02 工作空间架构（HTML）](02-workspace-architecture.html)。下载或在本地仓库中用浏览器打开；本 Markdown 是唯一权威设计源，HTML 为派生呈现，不独立维护设计语义。

## 一、建设背景、目标与边界

### 建设背景

医疗质量指标、运营决策、公立医院绩效考核等业务共享模型和数据工程能力，但存在政策、统计语义、系统厂商与版本、现场环境差异。知识分散、跨平台人工操作、重复研发与调试、现场适配、质量核对和经验回流，是本设计拟解决的典型问题；其普遍程度及耗时需通过真实任务验证，不预设量化收益。

### Haven 的定位

Haven 是面向数据产品全生命周期的 AI-Native Data Engineering Workspace。它将政策、指标、业务源系统知识、数据仓库模型、SQL、BI 实现及可复用方法沉淀为共享、可版本化的资产，使 Human 和 Agent 基于同一套已确认的上下文协作。

数据产品有两个基础输入：政策及已确认业务需求定义统计或应用目标，业务源系统定义可获得的数据及其语义。两者共同约束模型与工程实现，不能用源系统现状擅自改变业务口径；语义一致性约束见 [01 设计原则](01-design-principles.md)。

### 建设目标

以业务为中心，以事实和证据为基础，以知识驱动研发，以统一契约支撑多种实现，以独立验证保障关键交付，以现场回流推动持续演进。

| 建设目标 | 对应架构机制 |
| --- | --- |
| AI-Native 化 | 产品级原生能力与体系级专业工作方式相互促进 |
| 知识资产化 | 可信业务知识、工程资产、语义化路径、版本及渐进积累 |
| 研发工程化 | 原生工具真实反馈，Edit / Validate / Test / Build / Review |
| 协作专业化 | Human / Agent / Skill / Tool，必要 Human Gate 与证据交接 |
| 实施复用化 | 固定版本、最小改动量选型、独立验证与回流 |

### 建设范围与边界

Haven 是工作空间，而非新的 BI、ETL、任务管理或运行平台。不重建 DF、BI、知识图谱、数据库、TFS 或 Agent Runtime，不以全自动化为目标。复用原生产品、权限和运行机制，以知识资产、专业协作、研发反馈及实际业务成果为核心。当前处于设计与验证阶段；目标架构、已整理资产、实测能力与实际业务成效必须区分。[01 设计原则](01-design-principles.md) 定义取舍，[04 平台能力](04-platform-capabilities.md) 定义产品能力要求。

## 二、AI-Native 总体设计

### 什么是 AI-Native

AI-Native 是以 Human 与 AI Agent 共同参与业务和工程活动为基本前提，重新设计产品能力、知识组织、交互方式、执行机制及反馈闭环。对 Haven 而言，Agent 是授权范围内的专业执行者与原生能力使用者，Human 承担专业责任、业务判断及必要审批。AI-Native 不等同于聊天助手、MCP 化或无人化。

传统以 Human 为主要操作者的产品，通过 GUI 提供专业能力；AI-Assisted 模式引入辅助生成或分析，但仍主要由 Human 跨系统操作。AI-Native 模式使 Human 与 Agent 都成为专业能力的使用者，Agent 按任务选择可信上下文及原生工具，取得真实反馈，按根因迭代。三种模式仅为场景分析框架，不是严格行业分类。

### 为什么采用 AI-Native

数据产品研发需要理解政策、指标及源系统语义，并跨 DF、BI、数据库及知识服务开展配置、测试、验证与交付。仅在现有 Human 工作方式上增加聊天或内容生成能力，不能消除跨平台操作、上下文缺失及执行反馈断裂。

Haven 将可信知识、专业协作、原生能力和真实研发反馈组织为共同的工程工作方式，使 Agent 能够在授权范围内完成实际专业任务，使 Human 聚焦必要的业务判断、专业决策及验收。建设价值以研发效率、交付质量、实施复用和实际业务成果衡量，而非工具数量或自动化程度；具体效能仍需真实任务验证。

### 从产品级 AI-Native 到体系级 AI-Native

```mermaid
flowchart TD
 H["Human · 目标 / 责任 / 必要审批"] <--> A["专业执行 · Human / Agent<br/>可信上下文 / Skill / Tool / Feedback"]
 A <--> G["Haven / Git<br/>体系级 AI-Native · 知识 / 工程资产 / 版本与协作"]
 A <-->|原生能力 / 真实反馈| D["产品级 AI-Native · DF<br/>工程配置 / 执行 / 测试"]
 A <-->|原生能力 / 真实反馈| B["产品级 AI-Native · BI<br/>计算 / 原生查询 / 展示"]
 A <-->|独立知识服务 / 证据| K["产品级 AI-Native · BI 知识图谱<br/>检索 / 血缘 / 影响分析"]
 A <-->|按需授权调用| W["WxP / DB · 实际模型及数据"]
 A --> V["真实业务成果 / 独立验证 / 回流"]
 V --> G
```

产品级 AI-Native 解决单个产品的专业能力如何被 Agent 有效使用；体系级 AI-Native 解决跨产品的可信上下文、协作责任、研发反馈和工程资产生命周期。两者相互促进，以真实业务任务发现产品能力缺口，再以原生能力支撑实际研发。图示是目标能力关系，不增加架构域、运行时或平台层，也不表示三类产品已经完成 AI-Native 化。

具体产品能力设计与对接边界由 [04](04-platform-capabilities.md) 维护。Haven 的四项核心能力及反馈闭环见下文。

讨论依据：[39 · AI-Native 产品与 Haven 体系转型](../discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)。

### 四项核心能力

```mermaid
flowchart TD
  V["建设目标 · 效率 / 质量 / 复用 / 组织能力"] --> K["01 知识工程<br/>可信上下文 / 资产化 / 渐进积累"]
  V --> P["02 面向 Agent 的平台能力整合<br/>原生 DF / BI / 知识图谱 / WxP / DB"]
  V --> E["03 数据研发工程化<br/>Edit / Validate / Test / Build / Review"]
  V --> R["04 实施验证与持续复用<br/>独立验证 / 版本选型 / 回流"]
  K & P & E & R --- H["Human / Agent 专业协作<br/>专业责任 / Instructions / Skill / Tool / Gate"]
  H --- F["原生产品与工程基础<br/>Git / TFS / Agent Runtime / 实际环境"]
```

| 核心能力 | 解决的问题 | 主要专项设计 |
| --- | --- | --- |
| 知识工程 | 能否理解真实业务及获得可信研发上下文 | 01、05、07、08、09、10 |
| 面向 Agent 的平台能力整合 | 能否按任务可靠调用原生知识、配置、执行及查询能力 | 04 |
| 数据研发工程化 | 能否依据实际反馈持续修改、测试和构建 | 09、12 |
| 实施验证与持续复用 | 能否保证交付结果可信，持续减少重复实施 | 06、13 |

四项核心能力是功能视角，四个逻辑域是职责与事实归属视角；二者不一一对应。研发、验证及回流跨域开展，Human / Agent 协作贯穿各项能力，不增加架构域或独立系统。Data Engineering Agent Harness 是能力建设视角，不改变 Haven 的正式定位。

## 三、整体架构与平台协作

### 整体逻辑架构

> Exploration / Brainstorming：当前设计基线的逻辑架构，不是物理部署拓扑或强制执行流程。专业角色、交接、门禁及验收规则由 [03 角色与协作](03-roles-and-collaboration.md) 维护。

Haven 是面向数据产品全生命周期的 AI-Native Data Engineering Workspace。以 TFS 为任务协作入口，以 Human / Agent 承担专业执行，以 Git 为共享知识与工程资产基座，以 DF / BI / DB 等实际环境承担运行和事实验证。架构按职责分为四个域，实施验证与知识回流贯穿各域，而不是独立的末端流水线或额外系统。

```mermaid
flowchart TD
  subgraph TASK["任务协作域 · TFS"]
    direction LR
    T["需求 / 任务 / 问题<br/>责任 / 审批 / 验收"]
  end

  subgraph EXEC["专业执行域 · Human / Agent"]
    direction TB
    R["五类专业角色<br/>产品 · 模型设计 · 数据开发<br/>工具研发 · 实施验证"]
    H["Human + Agent + Skill + Tool<br/>专业责任 · 语义判断 · 场景方法 · 确定性操作"]
    E["按任务执行与验证<br/>Entry Gate → Execution Boundary → Exit Gate<br/>原生 Runtime / GUI / 工具选择"]
    R --> H --> E
  end

  subgraph HAVEN["共享资产域 · Haven / Git"]
    direction TB
    GOV["00-docs / AGENTS.md（规划）<br/>设计、原则与协作契约"]
    BIZ["业务与源系统知识<br/>01-policies · 02-indicators · 03-sources"]
    ENG["数据工程资产<br/>04-models · 05-etl · 06-bi"]
    KNOW["应用与实践知识<br/>07-use-cases · 08-knowledge"]
    CAP["能力、现场系统及环境上下文<br/>09-agent-assets · 10-config"]
    BIZ --> ENG
    ENG --> KNOW
    GOV -.- BIZ
    CAP -.- ENG
    G["Git · Commit / Branch / Tag / Release<br/>共享资产版本、交付基线、差异及回流"]
    KNOW --- G
  end

  subgraph RUN["实际运行域 · 原生服务 / DEV / UAT / 医院现场"]
    direction TB
    A["原生 GUI / API / MCP / Database Tools<br/>环境身份与授权 · 强制权限边界"]
    subgraph DISC["按需知识与模型服务 · 不等同运行事实"]
      direction LR
      KG["BI 知识图谱平台<br/>检索 / 血缘 / 影响分析（待验证）"]
      WX["WxP MCP<br/>模型 / 实体 / 字段发现"]
    end
    A --> KG & WX
    subgraph PLATFORM["执行与运行事实"]
      direction LR
      DF["DF<br/>集成 / 加工 / 调度 / 日志"]
      BI["BI<br/>指标 / 测试 / 画布 / 发布"]
      DB["DB / 业务源系统 / 湖（如适用）<br/>独立 ODS / HDW / ODR"]
    end
    A --> DF & BI & DB
    DF --- DB
    BI --- DB
    OUT["实际数据产品<br/>运营决策 / 质量指标 / 公立医院绩效考核<br/>其他业务应用 / 数据服务"]
    BI --> OUT
    DB --> OUT
  end

  T -->|任务、范围、审批及责任| R
  E <-->|按需加载、研发及回流| HAVEN
  T -.固定 Git 版本及证据引用.-> G
  E <-->|受控调用 / 查询 / 执行反馈| A
  G -.固定版本引用 / 按需受控同步.-> KG
  G -.发布基线及现场选型.-> E
  OUT -->|实际交付结果| V["实施验证 · 贯穿研发与交付<br/>独立预期 / 对账 / 诊断 / 复验 / 价值核实"]
  DB -->|源数据及运行证据| V
  E <-->|研发自测 / 实际反馈 / 问题修复与复验| V
  V -.问题、证据、验收结论.-> T
  V -->|经确认的可复用资产及经验| HAVEN

  classDef role fill:#e6f4ef,stroke:#0d9488,color:#164e46
  classDef context fill:#eef2ff,stroke:#6366f1,color:#312e81
  classDef verification fill:#fff4df,stroke:#d97706,color:#78350f
  class R,H,E role
  class GOV,BIZ,ENG,KNOW,CAP,G context
  class V verification
```

图中实施验证节点表示专业活动及闭环关系，与专业执行域内的实施验证角色对应，不代表独立部署组件、额外岗位或固定人工关卡。角色可以兼任，研发自测与交付验证均不可省略；证据要求、权限约束及实际通过条件以 03 为准。箭头表示任务、依赖、操作、证据及回流关系，不限定数据库之间的加工顺序，也不要求任务依次经过四个域。具体协作图及政策流程分别见 [03](03-roles-and-collaboration.md) 和 [11](11-policy-indicator-lifecycle.md)。

#### 四个架构域与职责

| 架构域 | 核心职责 | 边界 |
| --- | --- | --- |
| 任务协作域（TFS） | 需求、任务、责任人、问题、审批及验收，关联固定 Git 版本及运行证据 | 不复制完整业务知识、代码或运行数据 |
| 专业执行域（Human / Agent） | 专业角色承担语义判断及责任，Skill 提供方法，Tool 提供确定性操作；按任务准入、执行和验证 | 不预设统一 Agent Framework、固定 Agent 数量或额外 Gate Service；不能代替必要 Human 审批 |
| 共享资产域（Haven / Git） | 00–10 的设计、业务知识、模型、ETL、BI、应用场景、实践知识、Agent 资产及环境引用；版本和回流 | 09、10 与其他目录同属 Haven Git 仓库；不保存任务状态、实际运行状态或凭据 |
| 实际运行域（DF / BI / DB 等原生服务） | 原生执行、实际部署配置、数据和运行结果；按需使用 BI 知识图谱、WxP 模型服务等外部能力 | 知识检索及模型发现不等同实际部署或数据事实；不以 Git 配置或 Agent 声明替代实际运行证据；原生实现仍归各产品仓库 |

原生 Runtime 属于专业执行域；其所需的 Agent Instructions、Skill、MCP 接入资产及 Environment Profile 等持久化上下文属于 Haven 共享资产域；实际连接、认证、工具权限和运行状态由原生机制管理。00-docs、08-knowledge 及 Git 版本管理作用于全部共享资产，不仅限于图中相邻节点。DF、BI 原生能力及环境选择能力仍需实际核实。知识图谱及 WxP 是按需使用的原生服务，而非必经流程或新增架构域；其部署位置不由本逻辑图规定。知识图谱正式协同仍待实证。

### 三个权威事实来源

| 事实类型 | 权威来源 | 典型引用 |
| --- | --- | --- |
| 任务与决策事实 | TFS | Work Item、责任人、审批范围、验收结论 |
| 知识与工程资产事实 | Haven / Git | Commit SHA / Tag、路径、资产差异及适用条件 |
| 实际运行与数据事实 | DF / BI / DB 等实际系统 | 环境与资源身份、部署版本、运行日志、数据水位、查询结果 |

同一次交付通过 TFS 关联所用 Git 版本及实际运行证据，不能用其中一个事实来源替代另外两个。Git Commit 不代表审批或验收通过，TFS 任务完成不代表实际部署成功，运行成功不代表业务计算正确。

这三个来源是交付协作的权威事实类别，不排斥政策发文机构、WxP 原生模型元数据或知识图谱特有资产各自的来源权威。知识图谱检索及索引结果不能替代正式政策、固定 Git 版本、TFS 审批或实际运行事实；WxP 模型知识不能替代实际现场数据库结构及业务数据。图谱独有资产的权威归属在对接时确认，见 [04](04-platform-capabilities.md#bi-知识图谱平台协同边界)。

### 面向 Agent 的能力整合与工程反馈

平台能力整合与研发反馈是跨越任务协作域、专业执行域、共享资产域和实际运行域的机制，由专业执行者按任务组合能力，不是专业执行域内的独立组件或新建平台。各产品级原生能力、目标要求及证据见 [04](04-platform-capabilities.md)。

Human / Agent 从 TFS 确定任务及责任，从 Haven / Git 获取固定知识及工程基线，按实际需要调用知识图谱、WxP、DF、BI、DB 的原生能力，取得真实反馈并按专业责任修复，验证通过后回流资产与证据引用。总体连接关系已纳入上方四域逻辑架构，不另建一套平台架构图。

知识图谱是候选公共知识服务而非研发控制器；按场景核实并复用可独立调用的能力，设计验证不依赖其自动研发流程或正式对接完成。总体架构图中的连接表示能力组合，不表示新增 Gateway、统一 SDK 或同步服务。实际环境、权限和工具能力由原生机制核实，图谱或模型元数据不能代替实际部署的数据事实。能力职责、证据与对接边界由 [04 平台能力](04-platform-capabilities.md) 维护。

任务内部迭代研发的架构关系见下文“研发工程反馈循环”，具体执行由 [12](12-data-development-workflow.md#研发工程反馈循环) 维护。

讨论依据：[38 · Agent 平台能力整合与数据研发工程化](../discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.html)。

## 四、业务生命周期与工程流程

### 三个流程层次

```mermaid
flowchart TD
  P["政策变更 / 已确认业务需求"] --> B["业务生命周期 · 11<br/>政策解读、指标定义、按影响复用或增量研发"]
  S["实际源系统 / 现场条件"] --> B
  B --> D["数据开发 · 12<br/>模型 / SQL / ETL / BI"]
  B --> I["实施验证 · 13<br/>选型 / 适配 / 独立验证"]
  D -->|工程交付版本及证据| I
  D <-->|实际研发反馈| F["任务内部研发循环<br/>Context / Edit / Validate / Test / Build / Review"]
  I -.必要适配复用研发循环.-> F
  I --> R["可信业务交付 / 发布与回流 · 06"]
  R -.后续业务及现场复用.-> B
```

业务生命周期决定做什么、是否需要工程变更；工程工作流程决定如何形成可复用工程成果或完成实际现场交付；任务内部反馈循环决定如何反复修改、取得证据并通过必要测试。三个层次不是三个流水线或系统。政策驱动任务按 [11](11-policy-indicator-lifecycle.md) 进行必要 Human Gate 1 / 2；已确认非政策业务需求、已有资产复用及纯技术修复按实际范围进入 12 或 13，不虚构政策审批。政策变化不必然意味着指标语义变化；指标语义变化也不必然要求全链路重做。

### 两条需求主线与两个闭环

- Policy-Driven：政策和指标驱动，交付合规统计、质量指标及 BI 数据产品；按 03、11 执行必要业务审批。
- Scenario-Driven：医院业务问题驱动，复用 HDW/ODR 等数据资产形成实际应用，可使用 BI，也可通过其他获准系统实现；已有正式业务依据的工程任务直接进入实际变更范围。
- 正向建设与反向诊断：从已确认的业务定义、模型和工程资产到实际运行结果；实施验证基于独立预期及真实证据反向核对 BI、加工、模型、源数据和政策依据，定位后由对应专业责任人修复，按实际影响复验。
- 发布与复用回流：Git Tag 固定标准发布点，按目标环境及实际兼容条件选择已有资产，最小适配、验证、授权交付、实际部署复验及回流；后续现场复用经过验证的资产，不默认采用最新版本。

```mermaid
flowchart LR
  T["TFS · 任务及已确认业务依据"] --> E["专业执行 · 按需研发 / 复用"]
  G["Haven / Git · 版本化资产"] --> E
  E --> R["实际运行 · DF / BI / DB"]
  R --> V{"独立证据验证<br/>及必要验收"}
  V -->|PASS| D["授权交付 / 实际部署复验"]
  V -->|FAIL / BLOCKED| F["反馈对应责任人<br/>修复或解除阻塞"]
  F --> E
  D -->|可复用知识、配置、经验| G
  D -->|验收及版本引用| T
  D -.实际部署异常.-> F
  G -.下一次选型复用.-> E
```

此图用于说明整体闭环，不另定义任务状态机或审批规则；具体准入、异常路由及门禁语义见 03。验证贯穿开发、发布前和实际部署后的必要环节，可由研发人员兼任实施验证；未获得必要证据时不得宣称通过。可复用验证方法与脱敏证据按实际资产归属就近维护，任务验收引用保留在 TFS，实际数据与运行结果保留在获准环境。

Haven 不承载数据库实际数据、DF/BI 运行时或 TFS 任务状态；不强制统一 Agent Framework、独立环境管理、Registry 或全量血缘平台。实际连接、权限与凭据由现有运行机制管理，未核实的能力不视为已实现。

### 业务资产依赖链路

```mermaid
flowchart TD
  P[政策原文与解读] --> I[指标业务定义]
  Q[已确认非政策业务需求] --> I
  S[源系统：类型、厂商、产品、版本、源模型] --> M[数据仓库模型]
  I --> M
  S --> E[源数据映射与 ETL]
  M --> E
  I --> B[BI 指标技术口径]
  E --> B
  B --> C[画布、页面与数据产品]
  M --> U[其他数据应用 / 数据服务]
  E --> U
```

以上为持久化业务及工程资产的依赖关系，不是强制执行顺序，也不是实际数据库数据流。已有模型、加工结果和指标可复用；实际实现及数据通过授权环境核实，实施验证按 [03](03-roles-and-collaboration.md) 执行。源系统知识设计见 [05](05-source-system-knowledge.md)。

### 两个核心工程子流程

已确认业务知识驱动数据开发；已有兼容工程资产可直接进入实施验证。两个子流程均基于 Haven 共享知识与工程资产，通过 TFS、Git 和实际平台关联任务、版本及运行证据。不是两个独立系统或强制串行流水线。

```mermaid
flowchart TD
  P["业务知识建设 · 政策 / 指标"] --> D
  P --> I
  D["数据开发<br/>模型 / SQL / ETL / BI<br/>调试 / 自测 / Commit & Push"] --> I["实施验证<br/>最小改动量选型 / 环境 / 适配<br/>检出表 / 数据核对 / 验收"]
  S["现场业务系统清单"] --> I
  E["Site Context / Environment Profile"] -.执行资源.-> I
  E -.执行资源.-> D
  D -.知识缺口.-> SD["Source Discovery · 按需探索"]
  I -.知识缺口.-> SD
  DS["实际数据源"] --> SD
  E -.授权访问引用.-> DS
  SD --> SK["03-sources · 源模型与取数知识"]
  SK --> R
  D <--> R["Haven · 共享知识与工程资产"]
  I <--> R
  I -.工程缺口与修复.-> D
  I -.业务语义问题.-> P
  R --- T["TFS / Git"]
  R --- F["DF / BI / DB / MCP"]
  classDef dev fill:#e0f2fe,stroke:#0284c7,color:#075985
  classDef imp fill:#dcfce7,stroke:#16a34a,color:#166534
  class D dev
  class I imp
```

具体执行及阶段产物见 [12 数据开发工作流程](12-data-development-workflow.md)、[13 实施验证工作流程](13-implementation-validation-workflow.md)。开发自测与独立业务验证不可相互替代，实施验证可由研发兼任，贯穿实际交付。实际患者级检出表留在获准环境，可复用检出逻辑按资产归属回流。

### 研发工程反馈循环

```mermaid
flowchart TD
 C["Context · 已确认业务 / 固定资产 / 实际环境"] --> E["Edit · SQL / 模型 / DF / BI"]
 E --> V["Validate · 原生校验 / 字段 / 类型 / 依赖"]
 V --> T["Test · DF Task / 必要集成及 BI 原生查询"]
 V -.失败.-> X["Diagnose · 实际错误 / 日志 / 差异"]
 T --> G{"必要测试有通过证据？"}
 G -->|FAIL / BLOCKED| X
 X -->|获准修复| E
 X -->|语义 / 权限 / 证据缺失| H["反馈对应责任人"]
 H -.补足输入.-> C
 G -->|PASS| B["Build · 同一已测试实际配置原生导出 / 转换 / 同步"]
 B --> R{"Review · Diff / 一致性 / 证据"}
 R -->|不通过| X
 R -->|通过| K["Commit / Push · TFS 版本及证据引用"]
```

研发自测以真实配置和实际运行反馈为依据；Compile 是校验的工程抽象，Build 是原生导出与版本化产物形成，不另造编译器、构建平台或配置语言。SQL 型 Task 优先最小编辑及 DF 原生测试，涉及 BI 时按影响范围核对原生计算、明细、筛选及实际展示；缺少必要证据不得宣称通过。具体执行与验收见 [12](12-data-development-workflow.md#研发工程反馈循环)，ETL 资产规范见 [09](09-etl-assets-and-directory-design.md)，平台能力见 [04](04-platform-capabilities.md)。研发自测不替代 [13](13-implementation-validation-workflow.md) 独立业务验证。

## 五、知识工程与共享资产

### 知识工程与 Context Engineering

```mermaid
flowchart LR
 K["知识建设<br/>原件 / 指标 / 源模型 / 工程资产"] --> O["知识组织<br/>语义路径 / README / 版本 / 关联"]
 O --> U["知识使用<br/>按任务发现 / 渐进加载 / 原生查询"]
 U --> R["知识演进<br/>研发 / 验证 / 增量修订 / 回流"]
 R --> K
```

按任务和业务对象获取最小充分上下文：先识别已确认业务依据、适用条件及工程资产，再从 Git 和领域 README 渐进加载；按需通过图谱（待验证）、WxP MCP、实际数据库补充发现、核实模型与数据事实。源模型不足时按获准数据源开展 Source Discovery，核实后沉淀到 03-sources，不将未核实的检索结果当作正式知识。经验、错误修复及可复用增量经实际核实回到唯一权威维护位置。详细原则见 [01](01-design-principles.md)，源知识见 [05](05-source-system-knowledge.md)，平台见 [04](04-platform-capabilities.md)，研发方法见 [12](12-data-development-workflow.md)。不新增检索平台、向量数据库或 Registry。

### 目录规划

```text
winning-dps-haven/
├── README.md
├── AGENTS.md
├── 00-docs/
│   ├── design/
│   ├── discussions/
│   ├── references/              # 受保护参考资料，默认只读
│   ├── presentations/           # 汇报与讲解，不是设计权威
│   └── releases/                # 按实际发布资产
├── 01-policies/
│   ├── README.md
│   ├── quality-indicators/
│   │   ├── README.md
│   │   ├── national/             # 国家基线及配套依据
│   │   │   ├── 01-resource-operation/
│   │   │   ├── 02-service-quality-safety/
│   │   │   ├── 03-specialty-qc/
│   │   │   ├── 04-single-disease/
│   │   │   └── 05-medical-technology/
│   │   ├── local/<省市>/         # 完整原件与增量解读
│   │   └── ncis/<调查年度>/      # 独立采集与填报要求
│   ├── operations/
│   └── performance-assessment/
├── 02-indicators/
│   ├── README.md
│   ├── standards/
│   ├── semantics/
│   ├── quality-indicators/
│   └── operations/
├── 03-sources/
│   ├── README.md
│   └── <system>/<vendor-product-family>/
├── 04-models/
│   ├── ods_win60/
│   ├── hdw/
│   └── odr/
│       ├── dws/
│       ├── ads/
│       └── dim/
├── 05-etl/
│   ├── hdw/
│   ├── odr/
│   ├── quality-indicators/
│   │   ├── ods/
│   │   └── specialty-qc/
│   ├── operations/              # 按实际资产建立
│   ├── performance-assessment/  # 按实际资产建立
│   └── schedules/
├── 06-bi/
│   ├── operations/
│   │   ├── metrics/
│   │   ├── canvases/
│   │   └── pages/
│   ├── quality-indicators/
│   │   ├── metrics/
│   │   ├── canvases/
│   │   └── pages/
│   └── performance-assessment/
│       ├── metrics/
│       ├── canvases/
│       └── pages/
├── 07-use-cases/
├── 08-knowledge/
│   ├── README.md
│   ├── df/
│   ├── bi/
│   ├── wxp-mcp/                  # 原生元数据查询知识
│   ├── references/
│   ├── business/
│   ├── technical/
│   ├── implementations/
│   └── troubleshooting/
├── 09-agent-assets/
│   ├── agents/
│   ├── skills/
│   └── mcp/
└── 10-config/
    ├── env/                         # 非现场专属 DEV / UAT 等环境
    └── sites/                       # Site Context，公共仓库仅模板及说明
        └── <site-id>/               # 逻辑路径，真实配置在获准私有环境
            ├── systems.md
            ├── prod.yaml
            └── uat.yaml
```

| 目录 | 内容 | 维护角色 |
| --- | --- | --- |
| 01-policies/ | 按政策自身业务属性组织的原件、忠实 Markdown、结构化政策提取及独立解读 | 产品 |
| 02-indicators/ | 指标建设规范、共享语义、按业务对象归集的指标定义、标签与其他需求、调研和校验 | 产品 |
| 03-sources/ | 按业务系统与厂商-产品兼容族组织的业务对象、源模型、取数、版本差异知识 | 数据开发主维护，模型及产品协作核实 |
| 04-models/ | 独立 ODS（如 ods_win60）、HDW（医院数据中心）、ODR（临床数据仓库，含 DWS、ADS 层及 DIM 表）的模型、粒度、表字段与关联 | 模型设计 |
| 05-etl/ | 源目标映射、完整 Job 配置、同一 Task 的并行 SQL 实现及调度配置 | 数据开发 |
| 06-bi/ | 运营决策、质量指标、公立医院绩效考核三个业务板块的指标技术口径、画布及页面配置 | 数据开发 |
| 07-use-cases/ | 可跨医院复用的数据应用场景、适用条件及价值证据 | 各相关角色 |
| 08-knowledge/ | DF、BI 核心支撑平台知识、WxP 元数据查询知识、通用业务与技术知识、参考资料、实施案例与诊断经验 | 各角色 |
| 09-agent-assets/ | Agent 定义、可复用 Skill、MCP 接入资产及引用 | 各角色 |
| 10-config/ | 通用环境与现场上下文；现场系统清单、Environment Profile、数据源及工具资源引用 | 实施验证及环境责任人，真实现场上下文在获准私有环境维护 |
| 00-docs/、AGENTS.md | 工程设计、导航及公共协作规范；references 默认只读，presentations 为设计提炼 | 共同维护，受保护资料变更须明确说明 |

一级目录统一采用两位数字编号加英文领域名称，编号仅用于导航，不代表强制流程；二级及以下目录不强制编号；政策指南存在明确章节顺序时按设计 07 保留原编号。目录树仅展示总体职责及必要的稳定导航，不等同完整当前物理目录。政策五章采用已实施的编号结构；其他细粒度目录及状态以各领域 README 和专项设计为准，不在 02 重复逐级维护。已初始化的基础目录暂可保留；新增专题及细分目录按真实知识及维护边界创建；综合政策或指南中已存在的独立业务内容可通过有来源的摘录建立知识入口，不为无内容的逻辑分类或未来需求新增空目录。01、02 采用扁平优先的混合文件与目录组织方式。AGENTS.md 为规划文件，待公共协作规范明确后建立。除政策转换文档等明确约定外，不强制统一文件格式。模型体系见下文；具体表、字段和加工依赖以实际工程为准。DF、BI 产品源代码继续在自身研发仓库维护。`00-docs/references/` 是 [受保护参考资料区](../references/README.md)，默认只读，修改需特殊说明，不作为日常输出或唯一事实来源；`00-docs/presentations/` 是[汇报材料](../presentations/README.md)，依据固定设计版本整理，不定义新的工程规则。

### 政策与指标业务知识

01-policies 保存政策原件、忠实 Markdown、7 列结构化提取、专业解读及必要差异对照；按 quality-indicators、operations、performance-assessment 三个业务板块组织。质量指标目录为 national/（完整国家基线及配套依据）、local/<省市>/（完整地方政策与差异）、ncis/<调查年度>/（采集与填报要求，非独立行政发文层级）。原件及派生文件就近保存，国家评审总标准和指南不拆原件，五章引用由 README 导航。地方在已确认国家基线上继承、覆盖、扩展，不删减国家基线；按实际场景和政策版本选择，不全局覆盖国家口径。现有政策资产已按该结构迁移，具体文件及待核实状态以政策 README 为准。详见 [07 政策知识与解读设计](07-policy-knowledge-and-extraction.md)。

02-indicators 维护 standards（专业方法和约束）、semantics（共享受控业务语义）、quality-indicators（质量指标）、operations（运营决策）等实际业务资产。公立医院绩效考核等有实际资产再建立。按资源配置与运行、医疗服务能力与质量安全、专业、病种、技术、核心制度及医院管理七个业务领域归集指标、标签需求、字典及修饰词需求、调研和校验；医院评审为跨领域应用入口。专题粒度与政策及研发任务协同，不复制政策编号；详见 [10](10-quality-indicator-directory-design.md)。国家基础定义直接保存；地方仅维护已确认的新增或实质差异，优先复用其他来源的等价定义；成组差异按需建立来源子目录。NCIS 选用及独立采集语义按实际应用映射，不能覆盖国家或地方评审口径。政策适用范围与技术实现适用范围分别管理。详见 [08 指标业务知识与解析设计](08-indicator-knowledge-and-analysis.md)。

现阶段政策解读与指标解析分别经 Human 审批；技术数据可获得性不能改变政策语义。政策规定的数据来源、采集路径和佐证要求留在政策知识；指标明确所需业务数据与口径；实际厂商模型和取数方法由 03-sources、04-models、05-etl 维护。

### 业务源系统知识

03-sources 按业务系统 / 厂商-产品兼容族两级核心路径组织，例如 emr/winning-5x、emr/winning-60。系统级通用业务对象与产品级模型、取数和兼容性知识分别维护；小版本差异就近记录，实质不兼容才分族。政策声明来源、指标实际数据需求及现场真实系统分别记录；实际源模型与仓库 ODS/HDW/ODR 模型独立维护。Data Source 是实际事实来源，Source Model 是可选知识输入和增量输出；两个核心流程共享 Source Discovery，从获准数据源发现、核实并沉淀缺失知识，不要求接入前具备完整源模型。详见 [05 业务源系统知识库](05-source-system-knowledge.md)。

### 数据模型体系

- ODS（标签前置源数据同步）：独立模型资产，如 `04-models/ods_win60/`，与 HDW 共库、独立 schema，不属于 HDW。
- HDW（医院数据中心）：独立的数据模型体系，维护于 `04-models/hdw/`。
- ODR（临床数据仓库）：独立的数据模型体系，维护于 `04-models/odr/`，包含 DWS、ADS 两个数据层及 DIM 维度表，分别维护于 `dws/`、`ads/`、`dim/`。

DIM 为维度表类别，不定义为独立加工层。目录体现模型归属，不预设所有表的加工路径或依赖关系。

#### 表级模型资产与作业快照

03-sources 与 04-models 按实际系统/模型归属独立维护表级 Markdown，一张表在同一适用版本及 schema 下只维护一次；HDW 初期按表名扁平组织，不按 5X、WiNEX 等 ETL 适配类别拆分。05-etl 保留完整作业配置和导出原件，内嵌模型结构为作业快照；可从中提取模型候选资产，但需保留来源、标记核实状态和冲突。HDW 辅助输入表归 04-models，不因 SOURCE 标记归入 03-sources。具体提取、核实与引用约定统一见 [05 业务源系统知识库](05-source-system-knowledge.md#表级模型资产)，案例见 [20](../discussions/20-2026-12-01-source-and-warehouse-model-assets.md)。

### ETL 作业资产

`05-etl/` 按加工目的组织：hdw/ 管理基础数据集成，odr/ 管理通用及跨业务板块共享加工，quality-indicators/、operations/、performance-assessment/ 管理各业务专用加工，schedules/ 管理独立或跨领域调度。质量指标内部按实际稳定业务领域及专题组织，共用标签前置 ODS 归 quality-indicators/ods/，标签前置、DWS、ADS 等加工类型仅在专题实际需要时细分。04-models 保持模型归属不变，跨领域共享加工唯一维护并引用；不为尚无资产的目录预建结构。现有质量指标资产已完成目录迁移；实际入口见 [05-etl README](../../05-etl/README.md)。DF 实际 Job 是原生配置归档与交付单元，Task 是 SQL 研发及复用单元。不以目标表拆分多表 DF 作业；同一 Task 的并行 SQL 可集中维护。原始导出文件保留时间戳；结构化配置 JSON 使用稳定名称。SQL 型任务可按需独立保存 SQL，同一执行逻辑只有一个日常维护入口。

Human 优先在 DF GUI 修改和调试，Agent 优先使用 DF 原生 API / MCP；验证通过后导出、比较、Review 并回流 Haven。JSON 用于结构化阅读、比较和版本管理，不要求每次修改先编辑 JSON，也不假定 DF 支持 JSON 导入。具体目录、配置与 SQL 一致性、适用条件、迁移及回流设计见 [09 ETL 工程资产与目录设计](09-etl-assets-and-directory-design.md)，平台能力见 [04](04-platform-capabilities.md)。

#### 专科质控多源系统适配

专科质控标签前置作业可能同时读取病案、EMR、HIS、康复、随访等多个系统。Winning 5X、60 表示公司级系统组合基线，不代表单一系统版本；第三方混合组合与公版属于同类实现。

目标结构（适用于具有多个并行实现的专题，不改变 DF Job 执行边界）：

```text
05-etl/quality-indicators/specialty-qc/
└── 神经系统专业/
    ├── README.md
    ├── jobs/
    │   ├── winning-5x/
    │   └── winning-60/
    └── neu_qctag_inp_ep_cse/
        ├── winning-5x.sql
        ├── winning-60.sql
        └── winning-60__emr-a-3x.sql
```

第三方组合为命名示例，不代表真实存在的实现。Job 配置、原始 Excel 和 JSON 仍完整保存；同一稳定 Task / 目标加工逻辑的并行 SQL 集中维护，原生 Excel/JSON 内嵌 SQL 为配置快照，独立 SQL 是日常文本研发入口；应用到 DF 验证后重新导出并核对脚本及配置一致性。目标表名只有能唯一标识 Task 逻辑时才用作目录名；多任务同表或多目标任务用真实稳定 Task 标识。简单专题不强制预建 jobs/ 或 Task 子目录。现阶段保留完整 SQL，在 SQL 内划分业务逻辑块；出现实际重复才提取公共加工或复用已有 HDW/ODS，不建设模板引擎。文件名仅用于快速检索，完整依赖、源系统组合、兼容版本、关联、增量、目标契约和验证范围就近记录。详细规则见 [09](09-etl-assets-and-directory-design.md#3-专科质控业务优先task-集中)，现场选型及回流见 [06](06-release-and-implementation-reuse.md)。现有神经系统专业、门诊管理专业、门诊专项、住院专项均已完成专题内部 Task 优先迁移及上级业务归属迁移，见 [实际资产](../../05-etl/quality-indicators/specialty-qc/README.md)。同名目标表不必然表示同一业务加工逻辑，跨专题实现保留真实 Job 归属，待核实可复用性。

### BI 业务板块

用户明确 BI 包括运营决策、质量指标、公立医院绩效考核三个业务板块；指标技术口径、画布、页面是各板块共用的工程资产类型，不是业务板块。当前目录树采用业务领域优先的候选组织方式，英文命名分别为 operations、quality-indicators、performance-assessment；具体命名和内部目录粒度待确认。各板块复用 HDW/ODR 模型及 ETL，跨板块共用资产保留唯一维护位置并引用，不预设独立运行系统或独立发布周期。医院评审等政策专题可按实际业务归属组织，不另设第四个 BI 板块。详见[BI 三个业务板块及资产组织](../discussions/06-2026-11-28-bi-business-domains.md)。

### 工程知识与 Agent 研发上下文

按三层沉淀工程知识：DF、BI 核心支撑平台的专有知识分别放在 `08-knowledge/df/`、`08-knowledge/bi/`，不依赖特定产品的 ETL 各加工场景可复用规范放在 `08-knowledge/technical/etl/`，具体作业独有的适用条件、例外与验证注意事项随 `05-etl/<类别>/<Job>/README.md` 就近维护。模型和源系统事实仍在各自领域目录。已有 SQL、映射、配置和 Skill references 已表达的事实以链接引用，不重复抄写。

Agent 先确定任务及实际作业类型，再按需读取专业知识、现有工程资产、源系统与目标模型；通过适用 Skill 和 DF 原生能力研发、调试、验证并回流。优先复用现有 `etl-mapping-flow`、`sql-mapping`、`df-job-auto-config` 等资产，暂不增加重叠的通用 Skill。知识必须区分已观察、已验证与待核实，逐步按真实案例建设。入口：[工程知识导航](../../08-knowledge/README.md)，讨论见 [15](../discussions/15-2026-12-01-etl-engineering-knowledge.md)。

#### 产品技术知识与领域研发入口

DF、BI 是 Haven 数据工程的核心支撑平台，产品功能、内部元数据、对象模型、API、MCP 接口、使用规范、版本差异及部署机制等专有知识分别归入 `08-knowledge/df/`、`08-knowledge/bi/`。WxP 元数据平台的原生查询方法及已核实采集记录归入 [`08-knowledge/wxp-mcp/`](../../08-knowledge/wxp-mcp/README.md)，源系统表级模型与语义仍归 `03-sources/`。BI 知识图谱平台按 04 评估独立知识服务，不预建其专属知识目录。两者直接作为 `08-knowledge/` 的子目录，不再归于 `technical/`；`technical/` 专注不依赖具体产品的通用数据工程方法及技术规范。两者按实际资料使用 `references/`（原始参考资料）、`models/`（产品内部元数据及模型知识）、`api/`、`mcp/`。原始文档与转换或提炼知识通过来源及适用版本关联，不重复维护原生 Tool Schema。已在 Skill references 中维护的资料先引用，后续按职责评审归属，不直接复制。

| 对象 | 唯一维护位置 |
| --- | --- |
| 业务源系统表结构与语义 | `03-sources/` |
| ODS、HDW、ODR 数据模型 | `04-models/` |
| ETL Job、Task、Mapping 等实际工程配置 | `05-etl/` |
| BI Metric、Canvas、Page 等实际工程配置 | `06-bi/` |
| DF、BI 产品内部元数据结构与产品行为知识 | `08-knowledge/<product>/` |
| WxP MCP 元数据查询方法与采集记录 | `08-knowledge/wxp-mcp/` |
| MCP 接入资产（非敏感配置模板等） | `09-agent-assets/mcp/` |
| DF、BI 产品及其原生 MCP Server 实现 | 各自产品研发仓库 |
| 实际部署、执行及运行状态 | DF、BI 实际环境 |

知识的物理维护位置不等于读取入口。`05-etl/README.md` 和 `06-bi/README.md` 是领域级研发导航，引用实际资产、相关产品知识、业务定义、模型、Skill 与环境约定，Agent 按当前任务选择必要上下文。具体 Job 或 BI 资产的独有知识仍就近维护；不复制通用产品知识，不建设额外 Registry。产品内部模型不能替代业务数据模型，产品配置定义也不能替代实际部署实例。讨论演进见 [16](../discussions/16-2026-12-01-df-bi-product-knowledge.md)、[17](../discussions/17-2026-12-01-domain-ownership-and-context-locality.md)、[18](../discussions/18-2026-12-01-core-platform-knowledge.md)；当前目录以本设计及 [知识导航](../../08-knowledge/README.md) 为准。

### 待讨论：Agent 资产目录

当前目录规划采用 09-agent-assets/ 统一组织 Agent、Skill、MCP 等资产，下设 agents/、skills/、mcp/（按需）。与 10-config/、DF/BI 产品源代码及原生 Runtime 配置明确边界，不建设统一 Agent Framework。组织形式及尚待讨论的具体资产见[Agent 资产目录与职责边界](../discussions/05-2026-11-28-agent-assets.md)。

## 六、实际运行与实施复用

### HDW 数据集成与标签前置

| 用途 | 数据路径 |
| --- | --- |
| HDW 数据集成 | 业务系统 → HDW。HDW 模型自身没有 ODS 层。 |
| 湖仓集成 | 业务系统 → 湖 → HDW。业务数据先入湖，再从湖集成到 HDW。 |
| 标签前置（取业务源数据） | 业务系统 → ODS → HDW 标签前置表。这里的 ODS 与 HDW 位于同一数据库，使用独立 schema，供标签前置取数。 |
| 标签前置（复用 HDW 数据） | HDW → HDW 标签前置表。部分标签前置表直接使用已有 HDW 数据。 |

下游的 ODR DWS 和 ADS 均可使用 HDW 数据进行加工。HDW 同时为 BI 应用供数，并通过开放数据服务为患者 360 提供查询数据。基础及共享加工、质量指标专用 ODS 及各业务专用加工的职责与依赖图见 [09 整体目录](09-etl-assets-and-directory-design.md#2-整体目录)；业务专用加工的目录归属不改变其物理数据路径和模型契约。

### 现场上下文与环境配置

按使用场景组织而非按 Markdown/YAML 格式划分目录。10-config/env/ 组织非现场专属 DEV、UAT 等通用环境；10-config/sites/ 是 Site Context 的逻辑入口，按现场聚合 Site System Inventory（systems.md）及该现场专属 Environment Profile（prod.yaml、uat.yaml 等，按实际需要平铺）。结构、关联及安全边界统一见 [10-config](../../10-config/README.md)。

Site System Inventory 维护部署事实及数据提供方式；Environment Profile 维护 mcpServers、dataSources、resources 等执行上下文，系统实例与数据源通过资源引用关联，允许共库、多数据源及经中间库供数。Profile 引用适用清单，不重复维护厂商、产品、版本；不同环境仅在部署事实及适用范围相同时共享清单。真实现场清单和配置在获准私有环境或原生平台维护；公共仓库仅提供非敏感模板、示意及获准公开引用。清单与选型契约见 [13](13-implementation-validation-workflow.md)，探索方法见 [05](05-source-system-knowledge.md)。不新建环境管理平台；实际工具契约仍需实证。

### 资产生命周期

标准版本通过 Git Tag 固定发布基线；现场实施优先选型复用，验证后回流可复用增量。发布、现场适配、回流及选型规范见 [06](06-release-and-implementation-reuse.md)。

### 待讨论：数据应用场景

HDW、ODR 不仅服务于 BI 指标和画布，还支撑业务场景驱动的数据应用、规则、数据服务及其他消费方式。拟将可跨医院复用的应用场景作为独立资产，引用已有模型、ETL、BI 等实现，记录业务目标、适用条件、交付与验证、实际价值和限制。当前目录规划为 07-use-cases/，按实际资产创建；场景粒度和分类仍待讨论。详见[数据应用场景与商业价值复用](../discussions/03-2026-11-28-data-use-cases-and-business-value.md)。

## 七、架构治理与事实边界

### 事实边界

| 事实 | 权威来源 |
| --- | --- |
| 政策原文 | 发文机构；Haven 保存授权副本或可追溯引用 |
| 政策 Markdown 转换 | Haven，派生自对应政策原文；冲突时以原文为准 |
| 已确认政策解读及指标定义 | Haven |
| 已核实的源系统模型和语义知识 | Haven，引用实际元数据、版本及依据 |
| 标准仓库模型设计 | Haven |
| SQL 源代码、可版本化期望配置 | Haven |
| WxP 模型元数据及原生查询结果 | WxP；Haven 保存有依据的采集记录与核实后的知识，不等同实际现场数据库 |
| 知识图谱检索、关系与索引 | 图谱服务返回及其原始来源引用；专有资产权威归属待对接确认，不替代原文、Git、TFS 或实际运行证据 |
| 实际数据库结构 | 对应数据库或源系统 |
| 已部署作业、调度状态与执行结果 | DF |
| 已发布指标、画布、页面与计算结果 | BI |
| 需求、责任人、任务与验收状态 | TFS |

Haven 保存设计、已知知识和期望状态；运行系统提供实际状态。关键配置优先具备导入、导出、比较和验证能力，初期不强制完整 GitOps 或配置漂移治理平台。

### 关联与追溯

以稳定的指标编码、模型名称、源系统身份（类型、厂商、产品、版本）、文件引用和 Git 版本建立必要关联。ETL 记录适用源系统及源目标映射，BI 技术口径引用业务指标和实际使用的 ODR ADS 等模型，画布引用指标。无需另建全量血缘 Registry；按实际需求增强自动化影响分析。

### 待讨论：参考资料归属

按资料所支撑的业务对象或工程资产就近组织，而非按文件格式集中。政策原文及官方配套依据归入 01-policies/ 对应专题；厂商资料归入 03-sources/ 对应系统、产品及版本；其他领域参考资料随所属资产维护。跨领域通用资料放在 08-knowledge/references/，与已核实知识、实施案例及诊断经验区分。通过来源、版本、适用范围及引用建立追溯，不重复存储。按授权保存原件，必要时转换 Markdown 或提炼独立知识；不得将外部观点当作已确认指标口径。详见[参考资料与知识资产归属](../discussions/07-2026-11-30-reference-materials-and-knowledge.md)。用户确认保留 08-knowledge/，当前目录包括 df/、bi/、references/、business/、technical/、implementations/、troubleshooting/；其他细分目录按需建立。

### 权限、环境与待验证能力

实际环境的身份、权限、连接及凭据由原生机制管理；公共仓库仅保留获准的非敏感模板与引用，真实患者级数据和检出明细留在获准环境。所有专业交付与必要 Human Gate 以 [03](03-roles-and-collaboration.md) 为准。设计不能代替实际能力验证；具体未核实能力由 [04](04-platform-capabilities.md)、[12](12-data-development-workflow.md)、[13](13-implementation-validation-workflow.md) 维护。

## 八、架构验证与演进路线

整体架构通过真实业务闭环检验，不以文档数量、工具注册数量或 Agent 调用次数验收。以下阶段是建设重点，可按实际任务交叉推进，不是强制流水线。

| 阶段 | 最小验证目标 | 专项依据 |
| --- | --- | --- |
| 1 · 设计及资产基础（当前） | 统一总体架构、专业知识、代表性真实工程资产及适用条件；区分整理与已验证 | 01、05、07、08、09、10 |
| 2 · 最小业务闭环 | 神经系统专业代表性指标：原件核实、两次必要审批、实际工程研发、独立业务验证及回流 | [11 最小闭环](11-policy-indicator-lifecycle.md#6-最小闭环神经系统专业)、12、13 |
| 3 · Agent 与产品能力验证 | 在真实 DEV/UAT 任务中验证 DF Edit–Test–Build、必要 BI 原生查询、WxP 模型发现及按需知识图谱服务；按阻塞优先补足能力 | 04、12 |
| 4 · 多场景及多现场复用 | 实际多系统、厂商、版本的选型、适配、验证和回流 | 06、13 |
| 5 · 规模化推广及持续演进 | 扩展业务专题和应用场景，基于真实成效渐进提高自动化及复用 | 04、06、07-use-cases |

代表性案例入口：[神经系统专业政策](../../01-policies/quality-indicators/national/03-specialty-qc/README.md)、[指标资产](../../02-indicators/quality-indicators/specialty-qc/神经系统专业/README.md)、[ETL 资产](../../05-etl/quality-indicators/specialty-qc/神经系统专业/)。实际审批、运行验证和效能数据仍待实证；不将汇报中的虚构检出表示例作为真实医院结果。已积累技术基础及待验证能力见 [04](04-platform-capabilities.md#已有技术基础与待验证能力)。

### 建设价值与效能验证

| 价值维度 | 观察方向 | 权威规则 / 证据入口 |
| --- | --- | --- |
| 研发效率 | 修改至测试反馈耗时、Task 研发周期、人工介入、诊断修复及 Build 耗时 | [12](12-data-development-workflow.md#研发效能度量) |
| 交付质量 | 首次独立验证通过、真实数据差异、现场问题重复发生 | [13](13-implementation-validation-workflow.md) |
| 实施复用 | Task 复用率、实际适配量、实施周期 | [06](06-release-and-implementation-reuse.md)、[13](13-implementation-validation-workflow.md) |
| 平台能力 | 原生能力能否在授权范围完成真实专业任务、获得可核实反馈 | [04](04-platform-capabilities.md) |
| 业务价值 | 实际数据产品的交付效果、适用性与业务限制 | TFS 真实验收、[06](06-release-and-implementation-reuse.md)、[07-use-cases](../../07-use-cases/) |

基于同类可比任务的真实 TFS、Git 及运行证据积累基线，区分实际耗时、等待、人工投入和任务复杂度；不新建度量平台，不预设效率提升比例。

## 九、专项设计索引

02 负责全局目标、逻辑架构、能力关系与总体生命周期；专项设计拥有专业规则，不在总体架构重复维护。汇报材料依据固定设计版本提炼，不是第二套设计权威。

| 专项 | 主要职责 |
| --- | --- |
| [01 设计原则](01-design-principles.md) | 设计原则、适用场景与取舍 |
| [03 角色与协作](03-roles-and-collaboration.md) | 专业职责、交接、门禁、验收 |
| [04 面向 Agent 的平台能力](04-platform-capabilities.md) | 原生能力、产品级 AI-Native 与整合边界 |
| [05 业务源系统知识](05-source-system-knowledge.md) | 源模型、兼容性、Source Discovery |
| [06 版本发布与实施复用](06-release-and-implementation-reuse.md) | 版本、选型、适配、回流 |
| [07 政策知识与解读](07-policy-knowledge-and-extraction.md) | 政策资产及解读 |
| [08 指标业务知识与解析](08-indicator-knowledge-and-analysis.md) | 指标语义与专业规则 |
| [09 ETL 工程资产](09-etl-assets-and-directory-design.md) | Job / Task、SQL、配置及目录契约 |
| [10 质量指标目录](10-quality-indicator-directory-design.md) | 质量指标领域、专题及知识导航 |
| [11 政策变更与指标落地](11-policy-indicator-lifecycle.md) | 业务生命周期与增量决策 |
| [12 数据开发工作流程](12-data-development-workflow.md) | 数据研发、测试及 Build 反馈 |
| [13 实施验证工作流程](13-implementation-validation-workflow.md) | 现场验证、诊断及业务验收 |

汇报入口：[Haven 建设方案与实践规划](../presentations/README.md)。
