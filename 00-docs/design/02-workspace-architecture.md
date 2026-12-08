# 02 工作空间架构

## 从产品级 AI-Native 到体系级 AI-Native

Haven 延续 [01 AI-Native 设计思想](01-design-principles.md#ai-native-设计思想)。传统以 Human 为主要操作者的产品，通过 GUI 提供专业能力；AI-Assisted 模式引入辅助生成或分析，但仍主要由 Human 跨系统操作。AI-Native 模式使 Human 与 Agent 都成为专业能力的使用者，Agent 按任务选择可信上下文及原生工具，取得真实反馈，按根因迭代；Human 保持专业责任、决策和必要审批。三种模式仅为场景分析框架，不是严格行业分类。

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

## 整体逻辑架构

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
    E["按任务执行与验证<br/>Entry Gate → Execution Boundary → Exit Gate<br/>原生 Runtime / GUI"]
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

  subgraph RUN["实际运行域 · DEV / UAT / 医院现场"]
    direction TB
    A["原生 GUI / API / MCP / Database Tools<br/>环境身份与授权 · 强制权限边界"]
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
  E <-->|受控调用与真实结果| A
  G -.发布基线及现场选型.-> E
  OUT -->|实际交付结果| V["实施验证 · 贯穿研发与交付<br/>独立预期 / 对账 / 诊断 / 复验 / 价值核实"]
  DB -->|源数据及运行证据| V
  E <-->|开发验证及问题修复| V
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

### 四个架构域与职责

| 架构域 | 核心职责 | 边界 |
| --- | --- | --- |
| 任务协作域（TFS） | 需求、任务、责任人、问题、审批及验收，关联固定 Git 版本及运行证据 | 不复制完整业务知识、代码或运行数据 |
| 专业执行域（Human / Agent） | 专业角色承担语义判断及责任，Skill 提供方法，Tool 提供确定性操作；按任务准入、执行和验证 | 不预设统一 Agent Framework、固定 Agent 数量或额外 Gate Service；不能代替必要 Human 审批 |
| 共享资产域（Haven / Git） | 00–10 的设计、业务知识、模型、ETL、BI、应用场景、实践知识、Agent 资产及环境引用；版本和回流 | 09、10 与其他目录同属 Haven Git 仓库；不保存任务状态、实际运行状态或凭据 |
| 实际运行域（DF / BI / DB 等） | 数据、实际部署配置、运行结果、原生 API / MCP、权限及其他数据应用 | 不以 Git 配置或 Agent 声明替代实际运行事实；产品源码和原生 MCP 实现仍归各产品仓库 |

原生 Runtime 属于专业执行域；其所需的 Agent Instructions、Skill、MCP 接入资产及 Environment Profile 等持久化上下文属于 Haven 共享资产域；实际连接、认证、工具权限和运行状态由原生机制管理。00-docs、08-knowledge 及 Git 版本管理作用于全部共享资产，不仅限于图中相邻节点。DF、BI 原生能力及环境选择能力仍需实际核实。

### 三个权威事实来源

| 事实类型 | 权威来源 | 典型引用 |
| --- | --- | --- |
| 任务与决策事实 | TFS | Work Item、责任人、审批范围、验收结论 |
| 知识与工程资产事实 | Haven / Git | Commit SHA / Tag、路径、资产差异及适用条件 |
| 实际运行与数据事实 | DF / BI / DB 等实际系统 | 环境与资源身份、部署版本、运行日志、数据水位、查询结果 |

同一次交付通过 TFS 关联所用 Git 版本及实际运行证据，不能用其中一个事实来源替代另外两个。Git Commit 不代表审批或验收通过，TFS 任务完成不代表实际部署成功，运行成功不代表业务计算正确。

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

## 面向 Agent 的能力整合与工程反馈

Haven 的四项核心能力是知识工程、面向 Agent 的平台能力整合、数据研发工程化、实施验证与持续复用。Human / Agent 的专业协作贯穿各项能力。能力整合与工程反馈是专业执行域的内部能力视角，不新增架构域、运行平台或固定 Agent 数量；可理解为 Data Engineering Agent Harness 的设计特征，不改变 Haven 的 AI-Native Data Engineering Workspace 定位。

```mermaid
flowchart TD
 T["TFS · 任务 / 责任 / 审批"] --> A["专业执行 · Human / Agent / Skill<br/>原生 Runtime / 工具选择"]
 A <-->|可信上下文、编辑、版本| G["Haven / Git<br/>政策、指标、源知识、模型、工程资产"]
 A <-->|按任务选择、原生 API / MCP / DB Tools| K["BI 知识图谱平台<br/>知识发现、关系、血缘、影响分析"]
 A <-->|获准修改、校验、测试、日志、导出| D["DF<br/>Job / Task / Node / SQL"]
 A <-->|配置、原生查询、明细、展示验证| B["BI<br/>指标 / 数据集 / 画布"]
 A <-->|模型发现| W["WxP MCP"]
 A <-->|实际元数据、SQL、数据证据| DB["DB / 业务源系统"]
 D & B & DB --> V["实际运行证据 / 独立业务验证"]
 V --> A
 A -->|已验证资产 Build / Review / Commit| G
 A -->|交付与验收引用| T
 G -.固定来源引用 / 按需受控同步.-> K
```

知识图谱是候选公共知识服务而非研发控制器；按场景核实并复用可独立调用的能力，设计验证不依赖其自动研发流程或正式对接完成。图中连接表示能力组合，不表示新增 Gateway、统一 SDK 或同步服务。实际环境、权限和工具能力由原生机制核实，图谱或模型元数据不能代替实际部署的数据事实。能力职责、证据与对接边界由 [04 平台能力](04-platform-capabilities.md) 维护。

专业任务内部形成 Context → Edit → Validate → Test → Build → Review → Commit 的迭代研发反馈；失败按根因反馈修改，必要的 BI 原生查询作为端到端研发测试。具体执行及验收由 [12 数据开发工作流程](12-data-development-workflow.md#研发工程反馈循环) 维护，ETL 资产契约由 [09](09-etl-assets-and-directory-design.md) 维护。该循环嵌入数据开发子流程，现场适配也可按需复用，不代替 [13](13-implementation-validation-workflow.md) 独立业务验证。

讨论依据：[38 · Agent 平台能力整合与数据研发工程化](../discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.md)。

## 业务资产依赖链路

```mermaid
flowchart TD
  P[政策原文与解读] --> I[指标业务定义]
  S[源系统：类型、厂商、产品、版本、源模型] --> M[数据仓库模型]
  I --> M
  S --> E[源数据映射与 ETL]
  M --> E
  I --> B[BI 指标技术口径]
  E --> B
  B --> C[画布、页面与数据产品]
```

以上为持久化业务及工程资产的依赖关系，不是强制执行顺序，也不是实际数据库数据流。已有模型、加工结果和指标可复用；实际实现及数据通过授权环境核实，实施验证按 [03](03-roles-and-collaboration.md) 执行。源系统知识设计见 [05](05-source-system-knowledge.md)。

## 目录规划

```text
winning-dps-haven/
├── README.md
├── AGENTS.md
├── 00-docs/
│   ├── design/
│   ├── discussions/
│   └── releases/
├── 01-policies/
│   ├── README.md
│   ├── quality-indicators/
│   │   ├── README.md
│   │   ├── national/             # 国家基线及配套依据
│   │   │   ├── specialty-qc/
│   │   │   └── medical-technology/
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
│   ├── operations/
│   ├── performance-assessment/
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
| 08-knowledge/ | DF、BI 核心支撑平台知识、通用业务与技术知识、参考资料、实施案例与诊断经验 | 各角色 |
| 09-agent-assets/ | Agent 定义、可复用 Skill、MCP 接入资产及引用 | 各角色 |
| 10-config/ | 通用环境与现场上下文；现场系统清单、Environment Profile、数据源及工具资源引用 | 实施验证及环境责任人，真实现场上下文在获准私有环境维护 |
| 00-docs/、AGENTS.md | 工程设计、导航及公共协作规范 | 共同维护 |

一级目录统一采用两位数字编号加英文领域名称，编号仅用于导航，不代表强制流程；二级及以下目录不强制编号；政策指南存在明确章节顺序时按设计 07 保留原编号。目录树为目标组织示意，不等同当前物理目录。已初始化的基础目录暂可保留；新增专题及细分目录按真实知识及维护边界创建；综合政策或指南中已存在的独立业务内容可通过有来源的摘录建立知识入口，不为无内容的逻辑分类或未来需求新增空目录。01、02 采用扁平优先的混合文件与目录组织方式。AGENTS.md 为规划文件，待公共协作规范明确后建立。除政策转换文档等明确约定外，不强制统一文件格式。模型体系见下文；具体表、字段和加工依赖以实际工程为准。DF、BI 产品源代码继续在自身研发仓库维护。

## BI 业务板块

用户明确 BI 包括运营决策、质量指标、公立医院绩效考核三个业务板块；指标技术口径、画布、页面是各板块共用的工程资产类型，不是业务板块。当前目录树采用业务领域优先的候选组织方式，英文命名分别为 operations、quality-indicators、performance-assessment；具体命名和内部目录粒度待确认。各板块复用 HDW/ODR 模型及 ETL，跨板块共用资产保留唯一维护位置并引用，不预设独立运行系统或独立发布周期。医院评审等政策专题可按实际业务归属组织，不另设第四个 BI 板块。详见[BI 三个业务板块及资产组织](../discussions/06-2026-11-28-bi-business-domains.md)。

## 数据模型体系

- ODS（标签前置源数据同步）：独立模型资产，如 `04-models/ods_win60/`，与 HDW 共库、独立 schema，不属于 HDW。
- HDW（医院数据中心）：独立的数据模型体系，维护于 `04-models/hdw/`。
- ODR（临床数据仓库）：独立的数据模型体系，维护于 `04-models/odr/`，包含 DWS、ADS 两个数据层及 DIM 维度表，分别维护于 `dws/`、`ads/`、`dim/`。

DIM 为维度表类别，不定义为独立加工层。目录体现模型归属，不预设所有表的加工路径或依赖关系。

### 表级模型资产与作业快照

03-sources 与 04-models 按实际系统/模型归属独立维护表级 Markdown，一张表在同一适用版本及 schema 下只维护一次；HDW 初期按表名扁平组织，不按 5X、WiNEX 等 ETL 适配类别拆分。05-etl 保留完整作业配置和导出原件，内嵌模型结构为作业快照；可从中提取模型候选资产，但需保留来源、标记核实状态和冲突。HDW 辅助输入表归 04-models，不因 SOURCE 标记归入 03-sources。具体提取、核实与引用约定统一见 [05 业务源系统知识库](05-source-system-knowledge.md#表级模型资产)，案例见 [20](../discussions/20-2026-12-01-source-and-warehouse-model-assets.md)。

### HDW 数据集成与标签前置

| 用途 | 数据路径 |
| --- | --- |
| HDW 数据集成 | 业务系统 → HDW。HDW 模型自身没有 ODS 层。 |
| 湖仓集成 | 业务系统 → 湖 → HDW。业务数据先入湖，再从湖集成到 HDW。 |
| 标签前置（取业务源数据） | 业务系统 → ODS → HDW 标签前置表。这里的 ODS 与 HDW 位于同一数据库，使用独立 schema，供标签前置取数。 |
| 标签前置（复用 HDW 数据） | HDW → HDW 标签前置表。部分标签前置表直接使用已有 HDW 数据。 |

下游的 ODR DWS 和 ADS 均可使用 HDW 数据进行加工。HDW 同时为 BI 应用供数，并通过开放数据服务为患者 360 提供查询数据。基础及共享加工、质量指标专用 ODS 及各业务专用加工的职责与依赖图见 [09 整体目录](09-etl-assets-and-directory-design.md#2-整体目录)；业务专用加工的目录归属不改变其物理数据路径和模型契约。

## 业务源系统知识

03-sources 按业务系统 / 厂商-产品兼容族两级核心路径组织，例如 emr/winning-5x、emr/winning-60。系统级通用业务对象与产品级模型、取数和兼容性知识分别维护；小版本差异就近记录，实质不兼容才分族。政策声明来源、指标实际数据需求及现场真实系统分别记录；实际源模型与仓库 ODS/HDW/ODR 模型独立维护。Data Source 是实际事实来源，Source Model 是可选知识输入和增量输出；两个核心流程共享 Source Discovery，从获准数据源发现、核实并沉淀缺失知识，不要求接入前具备完整源模型。详见 [05 业务源系统知识库](05-source-system-knowledge.md)。

## ETL 作业资产

`05-etl/` 按加工目的组织：hdw/ 管理基础数据集成，odr/ 管理通用及跨业务板块共享加工，quality-indicators/、operations/、performance-assessment/ 管理各业务专用加工，schedules/ 管理独立或跨领域调度。质量指标内部按六个稳定业务领域及专题组织，共用标签前置 ODS 归 quality-indicators/ods/，标签前置、DWS、ADS 等加工类型仅在专题实际需要时细分。04-models 保持模型归属不变，跨领域共享加工唯一维护并引用；不为尚无资产的目录预建结构。现有质量指标资产已完成目录迁移；实际入口见 [05-etl README](../../05-etl/README.md)。DF 实际 Job 是原生配置归档与交付单元，Task 是 SQL 研发及复用单元。不以目标表拆分多表 DF 作业；同一 Task 的并行 SQL 可集中维护。原始导出文件保留时间戳；结构化配置 JSON 使用稳定名称。SQL 型任务可按需独立保存 SQL，同一执行逻辑只有一个日常维护入口。

Human 优先在 DF GUI 修改和调试，Agent 优先使用 DF 原生 API / MCP；验证通过后导出、比较、Review 并回流 Haven。JSON 用于结构化阅读、比较和版本管理，不要求每次修改先编辑 JSON，也不假定 DF 支持 JSON 导入。具体目录、配置与 SQL 一致性、适用条件、迁移及回流设计见 [09 ETL 工程资产与目录设计](09-etl-assets-and-directory-design.md)，平台能力见 [04](04-platform-capabilities.md)。

### 专科质控多源系统适配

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

## 工程知识与 Agent 研发上下文

按三层沉淀工程知识：DF、BI 核心支撑平台的专有知识分别放在 `08-knowledge/df/`、`08-knowledge/bi/`，不依赖特定产品的 ETL 各加工场景可复用规范放在 `08-knowledge/technical/etl/`，具体作业独有的适用条件、例外与验证注意事项随 `05-etl/<类别>/<Job>/README.md` 就近维护。模型和源系统事实仍在各自领域目录。已有 SQL、映射、配置和 Skill references 已表达的事实以链接引用，不重复抄写。

Agent 先确定任务及实际作业类型，再按需读取专业知识、现有工程资产、源系统与目标模型；通过适用 Skill 和 DF 原生能力研发、调试、验证并回流。优先复用现有 `etl-mapping-flow`、`sql-mapping`、`df-job-auto-config` 等资产，暂不增加重叠的通用 Skill。知识必须区分已观察、已验证与待核实，逐步按真实案例建设。入口：[工程知识导航](../../08-knowledge/README.md)，讨论见 [15](../discussions/15-2026-12-01-etl-engineering-knowledge.md)。

### 产品技术知识与领域研发入口

DF、BI 是 Haven 数据工程的核心支撑平台，产品功能、内部元数据、对象模型、API、MCP 接口、使用规范、版本差异及部署机制等专有知识分别归入 `08-knowledge/df/`、`08-knowledge/bi/`。两者直接作为 `08-knowledge/` 的子目录，不再归于 `technical/`；`technical/` 专注不依赖具体产品的通用数据工程方法及技术规范。两者按实际资料使用 `references/`（原始参考资料）、`models/`（产品内部元数据及模型知识）、`api/`、`mcp/`。原始文档与转换或提炼知识通过来源及适用版本关联，不重复维护原生 Tool Schema。已在 Skill references 中维护的资料先引用，后续按职责评审归属，不直接复制。

| 对象 | 唯一维护位置 |
| --- | --- |
| 业务源系统表结构与语义 | `03-sources/` |
| ODS、HDW、ODR 数据模型 | `04-models/` |
| ETL Job、Task、Mapping 等实际工程配置 | `05-etl/` |
| BI Metric、Canvas、Page 等实际工程配置 | `06-bi/` |
| DF、BI 产品内部元数据结构与产品行为知识 | `08-knowledge/<product>/` |
| MCP 接入资产（非敏感配置模板等） | `09-agent-assets/mcp/` |
| DF、BI 产品及其原生 MCP Server 实现 | 各自产品研发仓库 |
| 实际部署、执行及运行状态 | DF、BI 实际环境 |

知识的物理维护位置不等于读取入口。`05-etl/README.md` 和 `06-bi/README.md` 是领域级研发导航，引用实际资产、相关产品知识、业务定义、模型、Skill 与环境约定，Agent 按当前任务选择必要上下文。具体 Job 或 BI 资产的独有知识仍就近维护；不复制通用产品知识，不建设额外 Registry。产品内部模型不能替代业务数据模型，产品配置定义也不能替代实际部署实例。讨论演进见 [16](../discussions/16-2026-12-01-df-bi-product-knowledge.md)、[17](../discussions/17-2026-12-01-domain-ownership-and-context-locality.md)、[18](../discussions/18-2026-12-01-core-platform-knowledge.md)；当前目录以本设计及 [知识导航](../../08-knowledge/README.md) 为准。

## 政策与指标业务知识

01-policies 保存政策原件、忠实 Markdown、7 列结构化提取、专业解读及必要差异对照；按 quality-indicators、operations、performance-assessment 三个业务板块组织。质量指标目录为 national/（完整国家基线及配套依据）、local/<省市>/（完整地方政策与差异）、ncis/<调查年度>/（采集与填报要求，非独立行政发文层级）。原件及派生文件就近保存，国家评审总标准和指南不拆原件，五章引用由 README 导航。地方在已确认国家基线上继承、覆盖、扩展，不删减国家基线；按实际场景和政策版本选择，不全局覆盖国家口径。现有政策资产已按该结构迁移，具体文件及待核实状态以政策 README 为准。详见 [07 政策知识与解读设计](07-policy-knowledge-and-extraction.md)。

02-indicators 维护 standards（专业方法和约束）、semantics（共享受控业务语义）、quality-indicators（质量指标）、operations（运营决策）等实际业务资产。公立医院绩效考核等有实际资产再建立。按专业、病种、技术等业务对象归集指标、标签需求、字典及修饰词需求、调研和校验。国家基础定义直接保存；地方仅维护已确认的新增或实质差异，优先复用其他来源的等价定义；成组差异按需建立来源子目录。NCIS 选用及独立采集语义按实际应用映射，不能覆盖国家或地方评审口径。政策适用范围与技术实现适用范围分别管理。详见 [08 指标业务知识与解析设计](08-indicator-knowledge-and-analysis.md)。

现阶段政策解读与指标解析分别经 Human 审批；技术数据可获得性不能改变政策语义。政策规定的数据来源、采集路径和佐证要求留在政策知识；指标明确所需业务数据与口径；实际厂商模型和取数方法由 03-sources、04-models、05-etl 维护。

## 事实边界

| 事实 | 权威来源 |
| --- | --- |
| 政策原文 | 发文机构；Haven 保存授权副本或可追溯引用 |
| 政策 Markdown 转换 | Haven，派生自对应政策原文；冲突时以原文为准 |
| 已确认政策解读及指标定义 | Haven |
| 已核实的源系统模型和语义知识 | Haven，引用实际元数据、版本及依据 |
| 标准仓库模型设计 | Haven |
| SQL 源代码、可版本化期望配置 | Haven |
| 实际数据库结构 | 对应数据库或源系统 |
| 已部署作业、调度状态与执行结果 | DF |
| 已发布指标、画布、页面与计算结果 | BI |
| 需求、责任人、任务与验收状态 | TFS |

Haven 保存设计、已知知识和期望状态；运行系统提供实际状态。关键配置优先具备导入、导出、比较和验证能力，初期不强制完整 GitOps 或配置漂移治理平台。

## 关联与追溯

以稳定的指标编码、模型名称、源系统身份（类型、厂商、产品、版本）、文件引用和 Git 版本建立必要关联。ETL 记录适用源系统及源目标映射，BI 技术口径引用业务指标和实际使用的 ODR ADS 等模型，画布引用指标。无需另建全量血缘 Registry；按实际需求增强自动化影响分析。

## 资产生命周期

标准版本通过 Git Tag 固定发布基线；现场实施优先选型复用，验证后回流可复用增量。发布、现场适配、回流及选型规范见 [06](06-release-and-implementation-reuse.md)。

## 待讨论：数据应用场景

HDW、ODR 不仅服务于 BI 指标和画布，还支撑业务场景驱动的数据应用、规则、数据服务及其他消费方式。拟将可跨医院复用的应用场景作为独立资产，引用已有模型、ETL、BI 等实现，记录业务目标、适用条件、交付与验证、实际价值和限制。当前目录规划为 07-use-cases/，按实际资产创建；场景粒度和分类仍待讨论。详见[数据应用场景与商业价值复用](../discussions/03-2026-11-28-data-use-cases-and-business-value.md)。

## 现场上下文与环境配置

按使用场景组织而非按 Markdown/YAML 格式划分目录。10-config/env/ 组织非现场专属 DEV、UAT 等通用环境；10-config/sites/ 是 Site Context 的逻辑入口，按现场聚合 Site System Inventory（systems.md）及该现场专属 Environment Profile（prod.yaml、uat.yaml 等，按实际需要平铺）。结构、关联及安全边界统一见 [10-config](../../10-config/README.md)。

Site System Inventory 维护部署事实及数据提供方式；Environment Profile 维护 mcpServers、dataSources、resources 等执行上下文，系统实例与数据源通过资源引用关联，允许共库、多数据源及经中间库供数。Profile 引用适用清单，不重复维护厂商、产品、版本；不同环境仅在部署事实及适用范围相同时共享清单。真实现场清单和配置在获准私有环境或原生平台维护；公共仓库仅提供非敏感模板、示意及获准公开引用。清单与选型契约见 [13](13-implementation-validation-workflow.md)，探索方法见 [05](05-source-system-knowledge.md)。不新建环境管理平台；实际工具契约仍需实证。

## 待讨论：Agent 资产目录

当前目录规划采用 09-agent-assets/ 统一组织 Agent、Skill、MCP 等资产，下设 agents/、skills/、mcp/（按需）。与 10-config/、DF/BI 产品源代码及原生 Runtime 配置明确边界，不建设统一 Agent Framework。组织形式及尚待讨论的具体资产见[Agent 资产目录与职责边界](../discussions/05-2026-11-28-agent-assets.md)。

## 待讨论：参考资料归属

按资料所支撑的业务对象或工程资产就近组织，而非按文件格式集中。政策原文及官方配套依据归入 01-policies/ 对应专题；厂商资料归入 03-sources/ 对应系统、产品及版本；其他领域参考资料随所属资产维护。跨领域通用资料放在 08-knowledge/references/，与已核实知识、实施案例及诊断经验区分。通过来源、版本、适用范围及引用建立追溯，不重复存储。按授权保存原件，必要时转换 Markdown 或提炼独立知识；不得将外部观点当作已确认指标口径。详见[参考资料与知识资产归属](../discussions/07-2026-11-30-reference-materials-and-knowledge.md)。用户确认保留 08-knowledge/，当前目录包括 df/、bi/、references/、business/、technical/、implementations/、troubleshooting/；其他细分目录按需建立。
