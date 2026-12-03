# 02 工作空间架构

## 整体逻辑架构

> Exploration / Brainstorming：基于当前讨论基线整合的逻辑架构，不是最终设计、物理部署拓扑或强制流程。

```mermaid
flowchart TD
  subgraph COL["01 角色协作层"]
    direction TB
    R["产品 · 模型设计 · 数据开发 · 实施验证 · 工具研发"]
    HA["Human / Agent 协作"]
    TFS["TFS：需求、任务、问题、验收"]
    R --- HA
    HA --- TFS
  end

  subgraph REEF["02 共享工程资产层 · winning-dps-reef"]
    direction TB
    DOC["00-docs / AGENTS.md：设计与协作规范"]
    subgraph IN["业务需求与知识输入"]
      direction LR
      P["01-policies：原文、转换、解读"]
      I["02-indicators：指标业务定义"]
      S["03-sources：源系统知识"]
      P --> I
    end
    subgraph ENG["数据工程资产"]
      direction TB
      M["04-models：ODS / HDW / ODR（DWS、ADS、DIM）"]
      E["05-etl：映射、SQL、作业、调度配置"]
      M --> E
    end
    subgraph OUT["数据消费与应用资产"]
      direction LR
      B["06-bi：运营决策 / 质量指标 / 公立医院绩效考核<br/>指标技术口径、画布、页面"]
      U["07-use-cases：数据应用场景"]
    end
    K["08-knowledge：DF / BI 平台知识、通用知识、实施案例、诊断经验"]
    G["Git：Commit / Branch / PR / Tag / Release"]
    I --> M
    S --> M
    S --> E
    I --> B
    E --> B
    M --> U
    E --> U
    B -.按需引用.-> U
    DOC -.- IN
    K -.- ENG
    OUT --- G
  end

  subgraph CAP["03 Agent 能力与环境上下文"]
    direction TB
    A["09-agent-assets：Agent / Skill / MCP 接入资产"]
    C["10-config：Environment Profile / 资源引用"]
    RT["Human / Agent Runtime：按需加载资产及环境"]
    A --> RT
    C --> RT
  end

  subgraph RUN["04 实际运行与工具平台 · 选定 DEV / UAT / 医院现场"]
    direction TB
    TOOL["Native API / MCP / Database Tools：受控访问"]
    DF["DF：集成、加工、调度、日志"]
    BI["BI：三大业务板块<br/>共享指标、测试、画布、发布能力"]
    SRC["实际业务源系统"]
    HDW["实际 HDW 数据库"]
    ODR["实际 ODR 数据库"]
    APP["其他数据应用 / 数据服务"]
    TOOL --> DF
    TOOL --> BI
    TOOL --> SRC
    TOOL --> HDW
    TOOL --> ODR
    DF --> SRC
    DF --> HDW
    DF --> ODR
    BI --> HDW
    BI --> ODR
    APP --> HDW
    APP --> ODR
  end

  subgraph VAL["05 交付与价值实现"]
    direction TB
    PROD["BI：运营决策 / 质量指标 / 公立医院绩效考核<br/>及其他业务数据应用"]
    CHECK["现场实施验证、问题诊断、复验"]
    VALUE["实际使用、业务价值及商业价值核实"]
    PROD --> CHECK
    PROD --> VALUE
    FB["可复用资产、适用条件、验证及诊断经验回流"]
    CHECK --> FB
    VALUE --> FB
  end

  HA <-->|读取、修改及协作| REEF
  TFS -.任务与版本引用.-> G
  REEF <-->|按需读取知识和交付资产| RT
  HA <--> RT
  RT <-->|确定性调用与实际结果| TOOL
  BI --> PROD
  APP --> PROD
  G -.发布基线与选型.-> CHECK
  FB -->|Review 后回流对应目录| REEF
  CHECK -.问题、责任及验收证据.-> TFS
```

五个部分是逻辑职责分组，不要求每次任务逐层执行。09-agent-assets 和 10-config 仍属于同一个 Reef Git 仓库，此处单独绘制以突出 Agent 能力和环境上下文。00-docs、08-knowledge 及 Git 版本管理服务于全部共享资产，不只作用于图中相邻节点。箭头表示依赖、调用、信息及回流关系，不限定数据库之间的数据加工顺序。DF、BI 原生 API/MCP 能力仍需实际核实；其他应用由其实际运行系统承载。

| 部分 | 核心职责 |
| --- | --- |
| 角色协作 | 各专业角色与 Agent 协作，TFS 管理任务、问题与验收；实施验证可由研发兼任，职责不可省略，具体见 [03](03-roles-and-collaboration.md) |
| 共享工程资产 | Git 管理政策、指标、源系统知识、模型、ETL、BI、应用场景和实践知识 |
| Agent 与环境 | Agent 负责专业语义判断、Skill 提供可复用方法、MCP 接入能力，Environment Profile 明确目标资源；沿用原生 Runtime |
| 运行与工具 | DF、BI、数据库及其他系统提供实际数据、运行配置、执行结果与权限 |
| 交付与价值 | 标准版本选型、现场最小适配、独立验证、诊断、复验、实际业务使用和资产回流 |

### 两条需求主线与两个闭环

- Policy-Driven：政策和指标驱动，交付合规统计、质量指标及 BI 数据产品。
- Scenario-Driven：医院业务问题驱动，复用 HDW/ODR 等数据资产形成实际应用，可使用 BI，也可通过其他获准系统实现。
- 正向建设与反向诊断：从业务定义到实现，从实际结果反向核对 BI、数据加工、模型、源数据和政策依据；独立验证证据优先，定位后由专业责任人修复。
- 发布与复用回流：Git Tag 固定标准发布点，按目标环境及实际兼容条件选择已有资产，最小适配、验证、交付、回流；后续现场复用经过验证的资产，不默认采用最新版本。

Reef 不承载数据库实际数据、DF/BI 运行时或 TFS 任务状态；不强制统一 Agent Framework、独立环境管理、Registry 或全量血缘平台。实际连接、权限与凭据由现有运行机制管理，未核实的能力不视为已实现。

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

以上为依赖关系，不是强制执行顺序；已有模型、加工结果和指标可复用。源系统知识设计见 [05](05-source-system-knowledge.md)。

## 目录规划

```text
winning-dps-reef/
├── README.md
├── AGENTS.md
├── 00-docs/
│   ├── design/
│   ├── discussions/
│   └── releases/
├── 01-policies/
│   ├── README.md
│   ├── quality-indicators/
│   │   ├── 综合政策、核心制度、年度目标等独立文件
│   │   ├── 评审总标准、采集评价指南及第一、二章提取等平级文件
│   │   ├── specialty-qc/
│   │   └── medical-technology/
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
│   ├── label-prep/
│   │   ├── ods/
│   │   └── specialty-qc/
│   ├── odr/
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
    └── environments/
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
| 10-config/ | 环境标识、逻辑资源关系及非敏感连接引用 | 实施及相关人员，具体维护职责待讨论 |
| 00-docs/、AGENTS.md | 工程设计、导航及公共协作规范 | 共同维护 |

一级目录统一采用两位数字编号加英文领域名称，编号仅用于导航，不代表强制流程；二级及以下目录不强制编号。目录树为目标组织示意，不等同当前物理目录。已初始化的基础目录暂可保留；新增专题及细分目录仅按实际资产创建，不为逻辑分类或未来需求新增空目录。01、02 采用扁平优先的混合文件与目录组织方式。AGENTS.md 为规划文件，待公共协作规范明确后建立。除政策转换文档等明确约定外，不强制统一文件格式。模型体系见下文；具体表、字段和加工依赖以实际工程为准。DF、BI 产品源代码继续在自身研发仓库维护。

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

下游的 ODR DWS 和 ADS 均可使用 HDW 数据进行加工。HDW 同时为 BI 应用供数，并通过开放数据服务为患者 360 提供查询数据。

## 业务源系统知识

03-sources 按业务系统 / 厂商-产品兼容族两级核心路径组织，例如 emr/winning-5x、emr/winning-60。系统级通用业务对象与产品级模型、取数和兼容性知识分别维护；小版本差异就近记录，实质不兼容才分族。政策声明来源、指标实际数据需求及现场真实系统分别记录；实际源模型与仓库 ODS/HDW/ODR 模型独立维护。详见 [05 业务源系统知识库](05-source-system-knowledge.md)。

## ETL 作业资产

`05-etl/` 按数据路径、HDW 类别或实际业务专题分类；DF 实际 Job 是原生配置归档与交付单元，Task 是 SQL 研发及复用单元。不以目标表拆分多表 DF 作业；同一 Task 的并行 SQL 可集中维护。原始导出文件保留时间戳；结构化配置 JSON 使用稳定名称。SQL 型任务可按需独立保存 SQL，同一执行逻辑只有一个日常维护入口。

Human 优先在 DF GUI 修改和调试，Agent 优先使用 DF 原生 API / MCP；验证通过后导出、比较、Review 并回流 Reef。JSON 用于结构化阅读、比较和版本管理，不要求每次修改先编辑 JSON，也不假定 DF 支持 JSON 导入。具体目录、配置与 SQL 一致性、适用条件、迁移及回流设计见 [09 ETL 工程资产与目录设计](09-etl-assets-and-directory-design.md)，平台能力见 [04](04-platform-capabilities.md)。

### 专科质控多源系统适配

专科质控标签前置作业可能同时读取病案、EMR、HIS、康复、随访等多个系统。Winning 5X、60 表示公司级系统组合基线，不代表单一系统版本；第三方混合组合与公版属于同类实现。

目标结构（适用于具有多个并行实现的专题，不改变 DF Job 执行边界）：

```text
05-etl/label-prep/specialty-qc/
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

第三方组合为命名示例，不代表真实存在的实现。Job 配置、原始 Excel 和 JSON 仍完整保存；同一稳定 Task / 目标加工逻辑的并行 SQL 集中维护，原生 Excel/JSON 内嵌 SQL 为配置快照，独立 SQL 是日常文本研发入口；应用到 DF 验证后重新导出并核对脚本及配置一致性。目标表名只有能唯一标识 Task 逻辑时才用作目录名；多任务同表或多目标任务用真实稳定 Task 标识。简单专题不强制预建 jobs/ 或 Task 子目录。现阶段保留完整 SQL，在 SQL 内划分业务逻辑块；出现实际重复才提取公共加工或复用已有 HDW/ODS，不建设模板引擎。文件名仅用于快速检索，完整依赖、源系统组合、兼容版本、关联、增量、目标契约和验证范围就近记录。详细规则见 [09](09-etl-assets-and-directory-design.md#3-专科质控业务优先task-集中)，现场选型及回流见 [06](06-release-and-implementation-reuse.md)。现有神经系统专业、门诊管理专业、门诊专项、住院专项均已按此结构迁移，见 [实际资产](../../05-etl/label-prep/specialty-qc/README.md)。同名目标表不必然表示同一业务加工逻辑，跨专题实现保留真实 Job 归属，待核实可复用性。

## 工程知识与 Agent 研发上下文

按三层沉淀工程知识：DF、BI 核心支撑平台的专有知识分别放在 `08-knowledge/df/`、`08-knowledge/bi/`，不依赖特定产品的 ETL 各加工场景可复用规范放在 `08-knowledge/technical/etl/`，具体作业独有的适用条件、例外与验证注意事项随 `05-etl/<类别>/<Job>/README.md` 就近维护。模型和源系统事实仍在各自领域目录。已有 SQL、映射、配置和 Skill references 已表达的事实以链接引用，不重复抄写。

Agent 先确定任务及实际作业类型，再按需读取专业知识、现有工程资产、源系统与目标模型；通过适用 Skill 和 DF 原生能力研发、调试、验证并回流。优先复用现有 `etl-mapping-flow`、`sql-mapping`、`df-job-auto-config` 等资产，暂不增加重叠的通用 Skill。知识必须区分已观察、已验证与待核实，逐步按真实案例建设。入口：[工程知识导航](../../08-knowledge/README.md)，讨论见 [15](../discussions/15-2026-12-01-etl-engineering-knowledge.md)。

### 产品技术知识与领域研发入口

DF、BI 是 Reef 数据工程的核心支撑平台，产品功能、内部元数据、对象模型、API、MCP 接口、使用规范、版本差异及部署机制等专有知识分别归入 `08-knowledge/df/`、`08-knowledge/bi/`。两者直接作为 `08-knowledge/` 的子目录，不再归于 `technical/`；`technical/` 专注不依赖具体产品的通用数据工程方法及技术规范。两者按实际资料使用 `references/`（原始参考资料）、`models/`（产品内部元数据及模型知识）、`api/`、`mcp/`。原始文档与转换或提炼知识通过来源及适用版本关联，不重复维护原生 Tool Schema。已在 Skill references 中维护的资料先引用，后续按职责评审归属，不直接复制。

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

01-policies 保存政策原件、忠实 Markdown、7 列结构化政策提取与独立解读；固定按 quality-indicators、operations、performance-assessment 三个业务板块建目录，当前既有政策全部归入质量指标，其余两板块仅 README。板块内以政策业务属性归集，原件与派生文件就近存放，不全局按格式分层。医疗质量指标板块的总体评审标准、采集与评价指南、地方实施细则、第一和第二章提取、其他独立政策和综合汇编直接放板块根目录；专科质控、医疗技术按真实资产成组。第三章和第五章所涉独立政策按自身业务属性归入专科质控或医疗技术目录，由 quality-indicators/README.md 记录正式五章业务导航、历史归集顺序、适用版本及实际文件链接，不复制原件。第四章无独立政策文件时不预建空专题目录。正式适用性以政策及配套指南核实为准。详见 [07 政策知识与解读设计](07-policy-knowledge-and-extraction.md)。

02-indicators 维护 standards（专业方法和约束）、semantics（共享受控业务语义）、quality-indicators（质量指标）、operations（运营决策）等实际业务资产。公立医院绩效考核等有实际资产再建立。按专业、病种、技术等业务对象归集指标、标签需求、字典及修饰词需求、调研和校验。单一基线直接保存文件；地方或版本差异只有达到实际成组维护需要时才建立子目录。政策适用范围与技术实现适用范围分别管理。详见 [08 指标业务知识与解析设计](08-indicator-knowledge-and-analysis.md)。

现阶段政策解读与指标解析分别经 Human 审批；技术数据可获得性不能改变政策语义。政策规定的数据来源、采集路径和佐证要求留在政策知识；指标明确所需业务数据与口径；实际厂商模型和取数方法由 03-sources、04-models、05-etl 维护。

## 事实边界

| 事实 | 权威来源 |
| --- | --- |
| 政策原文 | 发文机构；Reef 保存授权副本或可追溯引用 |
| 政策 Markdown 转换 | Reef，派生自对应政策原文；冲突时以原文为准 |
| 已确认政策解读及指标定义 | Reef |
| 已核实的源系统模型和语义知识 | Reef，引用实际元数据、版本及依据 |
| 标准仓库模型设计 | Reef |
| SQL 源代码、可版本化期望配置 | Reef |
| 实际数据库结构 | 对应数据库或源系统 |
| 已部署作业、调度状态与执行结果 | DF |
| 已发布指标、画布、页面与计算结果 | BI |
| 需求、责任人、任务与验收状态 | TFS |

Reef 保存设计、已知知识和期望状态；运行系统提供实际状态。关键配置优先具备导入、导出、比较和验证能力，初期不强制完整 GitOps 或配置漂移治理平台。

## 关联与追溯

以稳定的指标编码、模型名称、源系统身份（类型、厂商、产品、版本）、文件引用和 Git 版本建立必要关联。ETL 记录适用源系统及源目标映射，BI 技术口径引用业务指标和实际使用的 ODR ADS 等模型，画布引用指标。无需另建全量血缘 Registry；按实际需求增强自动化影响分析。

## 资产生命周期

标准版本通过 Git Tag 固定发布基线；现场实施优先选型复用，验证后回流可复用增量。发布、现场适配、回流及选型规范见 [06](06-release-and-implementation-reuse.md)。

## 待讨论：数据应用场景

HDW、ODR 不仅服务于 BI 指标和画布，还支撑业务场景驱动的数据应用、规则、数据服务及其他消费方式。拟将可跨医院复用的应用场景作为独立资产，引用已有模型、ETL、BI 等实现，记录业务目标、适用条件、交付与验证、实际价值和限制。当前目录规划为 07-use-cases/，按实际资产创建；场景粒度和分类仍待讨论。详见[数据应用场景与商业价值复用](../discussions/03-2026-11-28-data-use-cases-and-business-value.md)。

## 待讨论：环境配置

同一 Reef 资产需要面向 DEV、UAT 及不同医院现场运行或验证。当前讨论方案采用 10-config/environments/，以 Environment Profile 关联业务源系统、HDW、ODR、DF、BI 的逻辑资源及连接引用，区分共享非敏感配置与实际连接、凭据及运行事实。目录纳入当前规划；实际配置格式、维护职责和原生连接机制仍待讨论，不创建真实现场配置或环境管理平台。详见[环境配置与连接](../discussions/04-2026-11-28-environment-profiles-and-connections.md)。

## 待讨论：Agent 资产目录

当前目录规划采用 09-agent-assets/ 统一组织 Agent、Skill、MCP 等资产，下设 agents/、skills/、mcp/（按需）。与 10-config/、DF/BI 产品源代码及原生 Runtime 配置明确边界，不建设统一 Agent Framework。组织形式及尚待讨论的具体资产见[Agent 资产目录与职责边界](../discussions/05-2026-11-28-agent-assets.md)。

## 待讨论：参考资料归属

按资料所支撑的业务对象或工程资产就近组织，而非按文件格式集中。政策原文及官方配套依据归入 01-policies/ 对应专题；厂商资料归入 03-sources/ 对应系统、产品及版本；其他领域参考资料随所属资产维护。跨领域通用资料放在 08-knowledge/references/，与已核实知识、实施案例及诊断经验区分。通过来源、版本、适用范围及引用建立追溯，不重复存储。按授权保存原件，必要时转换 Markdown 或提炼独立知识；不得将外部观点当作已确认指标口径。详见[参考资料与知识资产归属](../discussions/07-2026-11-30-reference-materials-and-knowledge.md)。用户确认保留 08-knowledge/，当前目录包括 df/、bi/、references/、business/、technical/、implementations/、troubleshooting/；其他细分目录按需建立。
