# 35 · Haven 整体设计框架

## 用户

详细阐述目前的设计框架

## 助手

# Haven 整体设计框架

**AI-Native Data Engineering Workspace（AI 原生数据工程工作空间）**

Haven 的定位并不是单纯的 BI 知识库、指标管理平台、ETL 作业仓库，也不是一个全自动数据开发 Agent，而是面向数据产品全生命周期，连接业务知识、工程资产、专业人员、Agent 和执行平台的共享工程工作空间。

我已核对 GitHub 上 `winning-dps-haven` 仓库的当前目录、README 和设计文档清单。目前整体框架已经形成 13 份专项设计文档，仍处于 Exploration / Brainstorming 阶段，尚未正式冻结。

仓库：[winning-dps-haven](https://github.com/lilei921/winning-dps-haven)

## 一、建设目标

从第一性原理出发，Haven 要解决的是数据产品研发过程中，业务知识、数据知识、工程实现与现场实施经验之间相互割裂的问题。

| 传统研发面临的问题 | Haven 的解决思路 |
|---|---|
| 政策解读依赖个人经验 | 政策原文、解读知识持久化 |
| 指标口径不统一 | 建立经过业务确认的指标知识 |
| 业务系统、厂商、版本差异大 | 建立源系统知识库 |
| 数据模型与 ETL 作业脱节 | 统一管理模型、SQL 和作业资产 |
| 公版作业难以适应现场差异 | 基于来源兼容性选择最小改动方案 |
| 实施经验无法有效回流 | 现场验证、适配成果与知识回流 |
| Agent 缺少专业研发上下文 | 提供结构化知识、Skill、MCP 和专业规范 |
| 全自动研发结果不可控 | 专业角色分工、人工审批、分阶段验收 |

最终目标是建立一套**可理解、可追溯、可执行、可验证、可复用、可持续演进**的数据工程体系。

Haven 不以追求全自动化率为首要目标，而是以数据产品的业务正确性、工程交付质量和知识复用效率为核心目标。

## 二、整体逻辑架构

当前架构可以概括为：**四个架构域、三个权威事实来源、两条需求主线、两个业务闭环、两个核心工程子流程。**

```mermaid
flowchart TD
    T["任务协作域 · TFS<br/>需求 · 任务 · 责任 · 审批 · 验收"]
    H["专业执行域 · Human / Agent<br/>产品 / 模型设计 / 数据开发 / 实施验证 / 工具研发 / 专业协作<br/>Knowledge + Skill + Tool<br/>准入门禁 → 专业执行 → 交付门禁"]
    G["共享资产域 · Haven / Git<br/>业务知识：政策 / 指标 / 源系统<br/>数据工程资产：数据模型 / ETL / BI<br/>应用与支撑知识：用数场景 / 平台知识 / Agent 资产 / 环境配置<br/>Commit · Branch · Tag · Release"]
    R["实际运行域<br/>原生 GUI / API / MCP / Database Tools<br/>DF：集成与加工 / BI：指标与画布 / DB：数据与模型<br/>DEV / UAT / 医院现场"]
    O["数据产品与业务应用<br/>运营决策 · 医疗质量指标 · 公立医院绩效考核 · 其他用数场景"]
    V["实施验证与知识回流<br/>独立验证 · 差异诊断 · 修复复验 · 验收交付"]
    T --> H
    H <--> G
    G <--> R
    R --> O --> V
    V -->|回流 Haven| G
    V -->|更新 TFS| T
```

### 2.1 四个架构域

| 架构域 | 核心职责 | 承载者 |
|---|---|---|
| 任务协作域 | 管理工作、责任与审批 | TFS |
| 专业执行域 | 理解、判断、研发与验证 | Human / Agent |
| 共享资产域 | 知识、工程资产与版本管理 | Haven / Git |
| 实际运行域 | 执行作业、运行数据产品 | DF / BI / DB |

四个域之间保持职责分离，不要求重新建设一套统一的平台。

### 2.2 三个权威事实来源

这是当前设计中非常重要的架构约束。

| 权威来源 | 管理的事实 |
|---|---|
| TFS | 做什么、谁负责、是否审批、是否验收 |
| Git | 使用什么政策、指标、模型、SQL、配置及版本 |
| DF / BI / DB | 实际部署了什么、执行结果是什么、数据是否正确 |

Git Commit 成功不代表作业已经部署，DF 作业运行成功不代表指标业务正确，Agent 声明任务完成也不代表业务审批已经通过。

三类事实通过版本和证据关联，而不是相互复制。

### 2.3 两条需求主线

Haven 并不局限于政策驱动的 BI 研发。

**Policy-Driven：政策驱动**

政策 → 指标 → 数据需求 → 模型 → ETL → BI → 验收

主要服务于医疗质量指标、公立医院绩效考核等有明确政策与统计要求的业务。

**Scenario-Driven：场景驱动**

业务问题 → 数据需求 → 资产复用 → 数据应用 → 价值验证

主要服务于医院运营决策、患者 360、临床数据服务以及其他非 BI 用数场景。

### 2.4 两个业务闭环

**闭环一：正向研发与反向诊断**

```mermaid
flowchart LR
    A[业务定义] -->|正向研发| B[模型] --> C[ETL] --> D[BI / 应用]
    D -.-> E[独立验证与根因定位] -.-> A
```

定位首个不一致边界，由责任角色修复

**闭环二：标准发布与现场回流**

```mermaid
flowchart TD
    A[标准资产发布] --> B[现场识别与选型]
    B --> C[最小差异适配]
    C --> D[实施验证与交付]
    D --> E[可复用知识回流]
    E -->|积累与演进| A
```

每次研发、实施、诊断，既是知识的消费过程，也是知识的生产过程。经过验证的知识和工程资产将成为下一次研发与实施的输入。

---

## 三、Workspace 目录体系

截至目前，仓库已经形成以下一级目录。相比初期设计，政策与指标、源系统与目标模型、ETL 与 BI 工程资产已经有了明确的职责边界。

```text
winning-dps-haven/
├── 00-docs/
├── 01-policies/
├── 02-indicators/
├── 03-sources/
├── 04-models/
├── 05-etl/
├── 06-bi/
├── 07-use-cases/
├── 08-knowledge/
├── 09-agent-assets/
├── 10-config/
└── README.md
```

| 目录 | 定位 | 核心内容 |
|---|---|---|
| `00-docs` | 架构治理 | 设计原则、设计方案、讨论记录 |
| `01-policies` | 政策知识 | 原件、Markdown、政策提取与解读 |
| `02-indicators` | 指标业务知识 | 指标定义、标签需求、业务口径 |
| `03-sources` | 源系统知识 | 系统、厂商、版本、源模型、取数规则 |
| `04-models` | 数据模型 | ODS、HDW、ODR、DWS、ADS、DIM |
| `05-etl` | 数据加工资产 | Job、Task、SQL、映射、调度 |
| `06-bi` | BI 工程资产 | 技术口径、画布、页面 |
| `07-use-cases` | 数据应用 | 业务场景、适用条件、价值证据 |
| `08-knowledge` | 支撑知识 | DF、BI、通用技术、实施与诊断经验 |
| `09-agent-assets` | Agent 能力 | Agent、Skill、MCP 接入资产 |
| `10-config` | 环境上下文 | 环境、现场系统清单、连接资源引用 |

### 3.1 目录设计的核心思想

**目录本身就是知识、索引和上下文的一部分。**

例如：

```text
03-sources/emr/winning-60/
```

这个路径本身就包含三项信息：

- 业务系统：EMR
- 厂商：Winning
- 产品兼容族：60 系列

Agent 可以从路径获取必要上下文，而不是读取一份无业务语义的 `v001` 或 `variant002` 配置后，再推断其适用场景。

同时，当前设计遵循 Flat First 原则：平级文件与文件夹可以混合存放，只有实际存在成组资产、并行实现或复用价值时才增加目录层级。

### 3.2 不是所有知识都放在 `08-knowledge`

这是 Haven 与传统集中式知识库的重要区别。

政策本身就是知识，指标定义本身就是知识，模型、SQL、Job 配置同样是知识。

因此：

- 政策知识归属于 `01-policies`。
- 指标知识归属于 `02-indicators`。
- 源系统知识归属于 `03-sources`。
- 工程实现归属于 `04-models`、`05-etl`、`06-bi`。
- 跨领域、平台级、通用实践知识才归属于 `08-knowledge`。

避免为了建设知识库，再复制一套相同的业务规则和工程资产。

---

## 四、政策与指标知识体系

这部分是整个 Haven 业务知识体系的起点，也是 Agent 进行数据研发时判断业务正确性的依据。

### 4.1 三大业务板块

目前政策、指标及 BI 产品围绕三个业务板块组织：

| 业务板块 | English | 核心目标 |
|---|---|---|
| 运营决策 | Operations | 提升医院运营管理效率 |
| 医疗质量指标 | Quality Indicators | 医疗质量监测、评价与持续改进 |
| 公立医院绩效考核 | Performance Assessment | 满足绩效考核与医院管理要求 |

三者共享源系统知识、数据模型、ETL 能力及 BI 平台能力，但分别维护自身的业务知识。

### 4.2 政策知识：`01-policies`

当前医疗质量指标的政策目录规划如下：

```text
01-policies/
├── quality-indicators/
│   ├── README.md
│   ├── national/
│   │   ├── 国家评审标准及指南
│   │   ├── 医疗质量指标汇编
│   │   ├── specialty-qc/
│   │   └── medical-technology/
│   ├── local/
│   │   ├── 云南省/
│   │   ├── 山东省/
│   │   ├── 河北省/
│   │   ├── 河南省/
│   │   ├── 重庆市/
│   │   ├── 江苏省/
│   │   └── 浙江省/
│   └── ncis/
│       └── 2025/
├── operations/
└── performance-assessment/
```

政策知识在逻辑上分为四种资产。

| 资产 | 作用 |
|---|---|
| PDF / Word 原件 | 原始政策证据 |
| Markdown | 忠实转换，供 Human 和 Agent 阅读 |
| 结构化政策提取 | 提取指标、公式、统计范围及政策要求 |
| 政策解读 | 分析业务含义、版本变化、适用条件和疑义 |

特别需要区分：Markdown 转换是对原文的忠实表达，政策解读则包含专业判断。两者不能混为一谈。

### 4.3 国家、地方与 NCIS 的关系

医疗质量指标采用 **Baseline + Overlay（基线与覆盖）** 模型。

```mermaid
flowchart TD
    A["国家标准 National Baseline<br/>完整保留，不被地方删除"]
    A --> B["未调整<br/>继承国家"]
    A --> C["已调整<br/>覆盖定义"]
    A --> D["地方新增<br/>扩展指标"]
    B --> E[地方实际适用指标集合]
    C --> E
    D --> E
    E -.-> F["NCIS：独立采集、填报及应用映射"]
```

假设国家有 A、B、C 三个指标，地方调整了 B，并新增 D。

| 指标 | 国家定义 | 地方要求 | 地方实际采用 |
|---|---|---|---|
| A | A | 无 | A |
| B | B | B′ | B′ |
| C | C | 无 | C |
| D | 无 | D | D |

国家的 B 和地方的 B′ 都需要保留。地方仅在其适用范围内覆盖国家定义，不影响国家标准及其他地方的使用。

NCIS 则作为独立采集、填报和应用要求管理，不参与国家与地方之间的行政层级覆盖。

这个设计可以避免为每个省份完整复制一套质量指标，也可以避免将不同统计口径错误合并。

---

### 4.4 指标知识：`02-indicators`

指标业务知识回答的是：

> 一个指标究竟统计什么、为什么统计、依据是什么，以及需要哪些业务数据。

而不是直接回答 SQL 如何编写。

```text
02-indicators/
├── README.md
├── standards/
├── semantics/
├── operations/
└── quality-indicators/
    ├── README.md
    ├── catalog.csv
    ├── hospital-assessment/
    ├── specialty-qc/
    ├── medical-technology/
    ├── single-disease/
    ├── core-systems/
    └── hospital-management/
```

其中有三个重要组成部分。

**第一部分：指标建设规范 `standards/`**

包括指标建设规范、指标解析标准、元数据登记模板、修饰词建立标准、自动校验规则等。

**第二部分：共享业务语义 `semantics/`**

包括原子指标、业务域编码、度量单位、修饰词、分析维度、数据字典等。

这些资产构成统一的业务语义基础。

**第三部分：具体指标业务知识**

以神经系统专业为例：

```text
specialty-qc/神经系统专业/
├── README.md
├── indicators.csv
├── tag-requirements.csv
├── modifier-requirements.md
├── dictionary-requirements.csv
├── validation.md
└── 原始调研落地清单.xlsx
```

| 资产 | 主要职责 |
|---|---|
| `indicators.csv` | 指标定义、公式、分子分母、统计条件 |
| `tag-requirements.csv` | 标签的业务定义及判定要求 |
| `modifier-requirements.md` | 修饰词复用及新增需求 |
| `dictionary-requirements.csv` | 编码、值域和字典需求 |
| `validation.md` | 校验结果、业务疑义及限制 |
| 原始 Excel | 调研和历史协作证据 |

当前指标清单沿用已有的 42 列主体解析标准，不重新发明一套指标元数据结构。

### 4.5 质量指标全局知识索引

最新仓库已经增加：

[`02-indicators/quality-indicators/catalog.csv`](https://github.com/lilei921/winning-dps-haven/blob/main/02-indicators/quality-indicators/catalog.csv)

该 Catalog 从质量指标核查协作 Excel 的目录 Sheet 中提取，承担专题级导航功能。

| 源表已登记复合指标 | 已登记数量的专题 |
|---:|---:|
| 959 | 38 |

原始协作清单中的复合指标数量

| 章节 | 数量 |
|---|---:|
| 第一章 | 34 |
| 第二章 | 109 |
| 第三章 | 705 |
| 第五章 | 111 |

另有 11 个医疗技术专题未登记指标数量。以上为历史协作清单快照，不代表全部质量指标数量、已审批数量或上线进度。

Catalog 的作用是帮助 Agent 了解业务全貌，定位专题及知识入口，而不是管理研发任务进度。

人员分工、完成状态、验证进度等易变事实仍由任务及验证系统负责。

---

## 五、业务源系统知识库

`03-sources` 是 Haven 中非常重要的一层。它解决的是不同医院、不同厂商、不同业务系统之间的数据差异问题。

### 5.1 源系统目录组织

目标结构示意：

```text
03-sources/
├── README.md
├── 医院系统字典.md
├── his/
│   ├── winning-5x/
│   └── winning-60/
├── emr/
│   ├── winning-5x/
│   ├── winning-60/
│   └── vendor-a-3x/
├── mr/
├── lis/
├── pacs/
└── ...
```

每个业务系统及产品兼容族，按实际需要积累以下知识：

| 知识类型 | 内容 |
|---|---|
| 产品知识 | 厂商、产品、版本及适用范围 |
| Source Model | 表、字段、类型、主键 |
| 业务对象 | 患者、就诊、医嘱、诊断、手术等 |
| 关联关系 | 跨表关联及关联基数 |
| 数据语义 | 字段含义、编码、值域 |
| 取数知识 | 有效记录、业务状态、时间选择 |
| 版本差异 | 不同产品版本的兼容与不兼容变化 |
| 已知问题 | 数据质量、业务限制及核实依据 |

### 5.2 兼容族优先，而非产品版本优先

例如 Winning 6.0.1、6.0.2、6.0.3，如果实际业务模型、数据语义及取数逻辑兼容，则可以归入同一个 `winning-60` 兼容族。

不需要仅仅因为产品升级，就复制完整的知识、SQL 和 ETL 作业。

只有出现真实且必须并行维护的不兼容差异时，才增加实现。

### 5.3 Source Discovery：源系统探索

目前设计已经明确，完整的 Source Model 不是数据开发的强制前置条件。

```mermaid
flowchart TD
    A[数据开发 / 实施验证任务] --> B{已有源系统知识是否充分？}
    B -->|是| C[复用已有 Source Model]
    B -->|否| D[访问获准数据源]
    D --> E[探索表、字段及取数规则]
    E --> F[沉淀源模型知识]
    C --> G[模型映射、SQL 研发与验证]
    F --> G
```

对于一个新厂商、新业务系统，只要有获准的数据源、必要的业务依据和探索能力，就可以开始相关研发工作。

随着研发推进，逐步积累源模型及取数知识，而不是先完成整个医院的源系统知识库，再开展实际业务研发。

这也是 YAGNI 原则在数据工程中的具体体现。

---

## 六、数据模型架构

`04-models` 负责数据模型及模型契约的统一管理。

### 6.1 模型体系

```text
04-models/
├── ods_win60/
├── hdw/
└── odr/
    ├── dws/
    ├── ads/
    └── dim/
```

| 模型 | 定位 |
|---|---|
| ODS | 部分标签前置业务需要的源数据同步模型 |
| HDW | 医院数据中心模型 |
| ODR | 临床数据仓库模型 |
| DWS | ODR 中的数据汇总与服务层 |
| ADS | ODR 中的应用数据层 |
| DIM | 维度表 |

ODS 与 HDW 可以位于同一个物理数据库中，但使用独立 schema，模型归属彼此独立。

### 6.2 整体数据加工链路

```mermaid
flowchart TD
    A[HIS / EMR / MR / LIS / 其他系统]
    A --> B[直接集成]
    A --> C[数据湖]
    A --> D[独立 ODS]
    subgraph H[HDW 医院数据中心]
        E[标准业务数据]
        F[标签前置表]
    end
    B --> E
    C --> E
    D --> F
    E --> G["ODR 临床数据仓库<br/>DWS / ADS / DIM"]
    F --> G
    F --> I[患者 360 等]
    G --> J[BI 指标 / 画布 / 数据应用]
```

示意图：并非所有业务均经过全部数据层，按实际数据需求选择加工链路。

当前明确的主要数据路径包括：

| 场景 | 数据链路 |
|---|---|
| 标准数据集成 | 业务系统 → HDW |
| 湖仓集成 | 业务系统 → 湖 → HDW |
| 标签前置 | 业务系统 → 独立 ODS → HDW 标签前置表 |
| 基于 HDW 的标签加工 | HDW → HDW 标签前置表 |
| 数据仓库加工 | HDW → ODR |
| 对外数据服务 | HDW → 患者 360 等业务应用 |

HDW 自身没有 ODS 层，不为了满足传统数仓分层理论而增加不必要的数据层。

---

## 七、ETL 工程资产体系

`05-etl` 是业务知识向可执行工程资产转化的核心目录。

### 7.1 整体目录设计

```text
05-etl/
├── README.md
├── hdw/
│   ├── 5x/
│   ├── 5x-winex/
│   ├── winex/
│   ├── upload/
│   └── non-standard/
├── odr/
│   ├── dws/
│   └── ads/
├── quality-indicators/
│   ├── ods/
│   ├── hospital-assessment/
│   ├── specialty-qc/
│   ├── medical-technology/
│   ├── single-disease/
│   ├── core-systems/
│   └── hospital-management/
├── operations/
├── performance-assessment/
└── schedules/
```

这是目标规划，并非所有细分目录均已建立。

最新设计已经不再将 `label-prep` 作为一级 ETL 分类。

原因在于，标签前置是一种技术加工方式，而质量指标才是其所属的业务领域。随着业务发展，同一专题可能同时存在 ODS、标签前置、DWS 和 ADS 加工。

以业务专题为核心组织，更有利于 Human 和 Agent 理解完整的数据链路。

### 7.2 HDW 五类实现

HDW 数据集成目前包含四类公版和一类非公版。

| 类型 | 说明 |
|---|---|
| `5x` | Winning 5X 公版 |
| `5x-winex` | 5X 与 WiNEX 混合场景 |
| `winex` | WiNEX 公版 |
| `upload` | 第三方中间库公版 |
| `non-standard` | 非公版实现 |

### 7.3 专科质控：Task 优先

目前已经完成四个专科质控专题、六套 Job 的 Task 优先目录迁移。

以神经系统专业为例：

```text
specialty-qc/神经系统专业/
├── README.md
├── jobs/
│   ├── winning-5x/
│   │   ├── 原始导出.xlsx
│   │   ├── Job.json
│   │   └── table-dependencies.md
│   └── winning-60/
│       ├── 原始导出.xlsx
│       ├── Job.json
│       └── table-dependencies.md
├── neu_qctag_inp_cag/
│   ├── winning-5x.sql
│   └── winning-60.sql
├── neu_qctag_inp_cas/
├── neu_qctag_inp_ci/
├── neu_qctag_inp_ep_cse/
│   ├── winning-5x.sql
│   └── winning-60.sql
└── neu_qctag_inp_pd/
```

上面简化了原生文件名称，重点展示目录设计。

这一设计在逻辑上同时保留两种视角。

| **Job 视角** | **Task 视角** |
|---|---|
| 面向平台执行 | 面向业务研发 |
| Job 配置 | 统一加工目标 |
| Task 节点 | 不同厂商实现 |
| 依赖与调度 | 不同版本 SQL |
| 完整原生资产 | 实现比较与复用 |

Job 仍然是 DF 原生执行对象，Task 则成为同一业务加工逻辑的集中维护入口。

### 7.4 多源系统适配

现场一个 SQL 可能同时依赖 HIS、EMR、病案、康复等多个业务系统，而且这些系统可能来自不同厂商。

因此，作业选型不能简单以“医院是 Winning 60 版本”为判断条件。

每个 Job / Task 需要按实际情况明确业务系统依赖、兼容条件、目标模型及验证证据。

可能出现的并行实现：

```text
neu_qctag_inp_ep_cse/
├── winning-5x.sql
├── winning-60.sql
└── winning-60__emr-a-3x.sql
```

第三个文件表示以 Winning 60 实现为基础，存在 EMR 兼容差异，是命名示例，并不表示该 SQL 已经存在。

不同厂商实现具有同等工程地位，不为第三方适配另外建设一套资产体系。

---

## 八、BI 工程资产与数据应用

### 8.1 BI 资产：`06-bi`

```text
06-bi/
├── operations/
│   ├── metrics/
│   ├── canvases/
│   └── pages/
├── quality-indicators/
│   ├── metrics/
│   ├── canvases/
│   └── pages/
└── performance-assessment/
    ├── metrics/
    ├── canvases/
    └── pages/
```

需要严格区分 `02-indicators` 和 `06-bi`。

| 对比 | 02-indicators | 06-bi |
|---|---|---|
| 性质 | 指标业务定义 | 指标技术实现 |
| 主要责任 | 产品 | 数据开发 |
| 统计公式 | 业务公式 | 可执行计算表达式 |
| 分子分母 | 业务筛选规则 | 数据字段、标签与查询 |
| 数据来源 | 业务数据要求 | 实际模型及字段映射 |
| 是否依赖 BI 平台 | 否 | 是 |

业务定义不能因为 BI 技术实现困难而被擅自修改。

### 8.2 数据应用场景：`07-use-cases`

Haven 的目标不仅是建设 BI 产品，还包括复用已有的数据资产，产生更多医院业务价值。

例如：

| 场景 | 复用的数据能力 |
|---|---|
| 患者 360 | 患者、就诊、诊疗过程数据 |
| 临床科研 | 疾病、治疗、检查及结局数据 |
| 医疗质量预警 | 质量指标、标签及业务事件 |
| 医院运营分析 | 资源、效率、收入、成本数据 |
| 临床辅助管理 | 患者筛选、业务规则、数据服务 |

这部分需要逐步沉淀实际业务问题、适用条件、实现方式、数据依赖及价值证据。

不限定必须使用 BI 实现，也不预先为每个潜在场景建设产品。

---

## 九、专业角色与人机协作

目前定义了五类专业角色。

| 角色 | 核心职责 | 主要维护资产 |
|---|---|---|
| Product | 政策解读、指标解析、业务确认 | 01、02 |
| Data Modeler | 模型设计、粒度、字段、模型契约 | 04 |
| Data Engineer | 取数、SQL、ETL、BI 研发 | 03、05、06 |
| Platform Engineer | DF / BI 平台能力、API、MCP、工具缺陷 | 产品研发仓库 |
| Implementation Engineer | 现场选型、适配、独立验证及回流 | 现场上下文、验证证据及相关资产 |

### 9.1 专业角色协作架构

```mermaid
flowchart TD
    P["产品 Product<br/>政策解读 / 指标解析"] --> H[Human 业务审批]
    H --> M["模型设计 Data Modeler<br/>模型 / 粒度 / 契约"]
    H --> D["数据开发 Data Engineer<br/>SQL / ETL / BI / 自测"]
    M --> D
    T["工具研发 Platform Engineer<br/>平台能力 / API / MCP"] --- D
    D --> I["实施验证 Implementation<br/>选型 / 对账 / 验收"]
    T --- I
    I -.-> P
    I --> G["Haven / Git<br/>工程交付与知识回流"]
    T --> G
```

按实际任务增量协作，不要求每次研发均经过全部角色。

专业角色不是固定的组织岗位，也不意味着必须建设五个独立 Agent。

一个数据开发人员可以兼任模型设计和实施验证角色，但需要遵守各自的专业职责和验收要求。

### 9.2 Human、Agent、Skill、Tool 的职责关系

这是当前 AI-Native 设计的基础。

| 对象 | 核心职责 |
|---|---|
| Knowledge | 提供事实、规则、业务语义和工程知识 |
| Skill | 提供专业方法、操作指导、交付要求 |
| Agent | 理解任务、专业判断、调用工具、组织验证 |
| Tool / MCP / API | 提供确定性的查询、修改、执行能力 |
| Human | 承担专业责任、关键业务确认和必要审批 |

例如，数据开发 Agent 不能仅凭 SQL 能执行，就认定业务定义正确。

同样，Skill 不应该重复维护指标口径和数据库知识，而应该引导 Agent 按任务读取权威资产。

### 9.3 Agent 门禁与验收

01 **Entry Gate**

任务、业务依据、必要审批、环境与权限是否满足

↓

02 **Execution Boundary**

专业职责、业务契约、原生权限和操作边界

↓

03 **Exit Gate**

实际交付物、固定版本、验证证据及限制是否完整

除此之外，当前明确两个必须保留的 Human Gate：

| 人工门禁 | 审批内容 |
|---|---|
| Human Gate 1 | 政策解读与适用范围确认 |
| Human Gate 2 | 指标解析、业务口径及数据需求确认 |

门禁是专业交付契约，不意味着需要额外开发 Gate Service 或复杂的 Agent 编排平台。

---

## 十、完整业务生命周期

以新增或修改一项医疗质量指标为例，当前全流程如下。

1. **政策归档与转换**

   01-policies

   原件保存、Markdown 转换、来源及版本登记。

2. **政策解读与差异分析**

   01-policies · Human Gate 1

   明确政策语义、适用条件、国家与地方差异。

3. **指标解析与业务确认**

   02-indicators · Human Gate 2

   指标定义、标签、字典、原子指标、修饰词需求。

4. **影响分析与资产复用**

   03 / 04 / 05 / 06

   判断已有数据和工程资产是否满足要求。

5. **数据模型与 SQL 研发**

   03-sources / 04-models / 05-etl

   按需探索源模型、扩展目标模型、开发加工逻辑。

6. **ETL / BI 工程实现**

   05-etl / 06-bi

   Job、Task、技术口径及画布配置。

7. **开发调试、自测与提交**

   DF / BI / DB / Git

   实际调试、核实数据、Review、Commit & Push。

8. **实施适配与独立验证**

   Implementation & Validation

   现场选型、检出表、差异分析、修复复验。

9. **发布、验收与知识回流**

   TFS / Git / 实际运行系统

   固定交付版本、记录验收事实、沉淀可复用资产。

需要强调的是，这不是固定的九阶段串行状态机。

例如政策仅修改指标名称，而没有改变统计口径，就没有必要修改模型、SQL 和 BI 技术口径。

如果只是某个现场的 EMR 表结构变化，则可以直接进入源模型探索、SQL 适配及实施验证，不需要重新审批未变化的政策和指标定义。

**所有工作均基于实际影响范围增量开展。**

---

## 十一、两个核心工程子流程

随着设计逐步深入，当前已将实际工程工作进一步归纳为两个独立但相互协作的子流程。

### 11.1 数据开发流程

数据开发的目标是将已确认的业务定义转化为经过调试验证的工程资产。

```mermaid
flowchart TD
    A[已确认业务定义 / TFS任务] --> B[资产检索与影响分析]
    B --> C{源知识充分?}
    C -->|否| D[Source Discovery]
    D --> E[沉淀源模型与取数知识]
    C -->|是| F[目标模型分析]
    E --> F
    F --> G[模型复用或设计]
    G --> H[SQL研发]
    H --> I[ETL / BI配置]
    I --> J[实际调试与自测]
    J --> K{通过?}
    K -->|否| H
    K -->|是| L[资产同步与Review]
    L --> M[Commit & Push]
    M --> N[核实远程版本]
    N --> O[实施验证]
```

数据开发的最终交付物包括模型增量、SQL、完整 Job 配置、必要 BI 配置、远程 Git Commit 及调试自测证据。

这里不以提交 Git 为实际业务验收通过的标志。

### 11.2 实施验证流程

实施验证既适用于新医院实施，也适用于现有医院的指标核查、版本升级、数据异常诊断和研发验收。

```mermaid
flowchart TD
    A[现场业务系统清单] --> C[兼容性分析]
    B[已有Job / Task资产] --> C
    C --> D[最小改动量作业选型]
    D --> E[选择环境及数据源]
    E --> F[差异适配与调试]
    F --> G[构建独立业务预期]
    F --> H[获取实际加工结果]
    G --> I[生成检出表]
    H --> I
    I --> J{数据验证通过?}
    J -->|否| K[根因定位及修复]
    K --> F
    J -->|是| L[授权交付与部署复验]
    L --> M[验收及知识回流]
```

这一流程有三个非常重要的清单。

| 清单 | 生命周期 | 核心作用 |
|---|---|---|
| Site System Inventory | 长期输入 | 登记医院业务系统、厂商、产品、版本 |
| Job Selection List | 中间产物 | 比较候选实现、差异及选型结果 |
| Verification Table | 验证输出 | 检出数据差异、核实业务正确性 |

三张表分别解决现场有什么、应该选什么、最终结果是否正确的问题。

### 11.3 最小改动量选型机制

选择标准实现时，不默认最新版本最好，也不默认原厂公版一定最适合。

优先满足以下硬性条件：政策与业务定义一致、目标模型一致、必要源数据可取得、实际平台能力满足要求。

在满足硬性条件的候选资产之间，再比较兼容性、SQL 修改成本、配置调整成本、复验成本和后续维护成本。

其本质可以理解为一个带约束条件的工程成本最小化问题：

$$
\min(C_{\text{适配}}+C_{\text{验证}}+C_{\text{维护}})
$$

前提是业务语义和必要技术契约必须得到满足。

### 11.4 检出表：实施验证的核心

检出表不是简单地比较两个统计数字，而是将业务预期与实际结果落实到可核对的业务对象粒度。

下面是设计文档中的示意案例：

| 就诊 ID | 预期分母 | 实际分母 | 预期分子 | 实际分子 | 结论 |
|---|---:|---:|---:|---:|---|
| V001 | 1 | 1 | 1 | 1 | 一致 |
| V002 | 1 | 1 | 0 | 0 | 一致 |
| V003 | 1 | 1 | 1 | 0 | 分子漏计 |
| V004 | 1 | 0 | 0 | 0 | 分母漏计 |
| V005 | 0 | 1 | 0 | 0 | 分母多计 |
| V006 | 1 | 1 | 0 | 1 | 分子多计 |
| 合计 | 5 | 5 | 2 | 2 | 存在四处对象级差异 |

| 预期指标值 | 实际指标值 |
|---|---|
| **40%** | **40%** |
| 2 / 5 | 2 / 5 |

**汇总一致，但明细并不正确**

🟩🟩🟧🟧🟧🟧

2 个对象一致；4 个对象存在差异

即便实际指标值与预期值完全相同，也不能证明统计口径正确。

因此，实施验证必须尽可能基于独立业务预期和实际对象明细开展，不允许简单重复待测 SQL，将其输出作为正确答案。

---

## 十二、环境与现场上下文

`10-config` 解决 Human 和 Agent 在不同医院、不同环境执行研发及验证时的上下文问题。

```text
10-config/
├── README.md
├── env/
│   └── dev-96.yaml
└── sites/
    ├── README.md
    ├── systems.template.md
    └── <site-id>/
        ├── systems.md
        ├── prod.yaml
        └── uat.yaml
```

其中 `<site-id>` 是逻辑结构，真实现场配置在获准的私有环境中维护。

### 12.1 Site System Inventory

`systems.md` 主要登记业务系统部署事实。

示例：

| 系统 | 厂商 | 产品版本 | 兼容族 |
|---|---|---|---|
| HIS | Winning | 6.0.1 | winning-60 |
| EMR | Winning | 6.0.2 | winning-60 |
| MR | 厂商 A | 3.2.1 | vendor-a-3x |
| LIS | Winning | 5.2 | winning-5x |

实际兼容族需要根据现场模型和取数条件核实，不能仅凭版本号认定。

### 12.2 Environment Profile

结构化 YAML 配置沿用现有三个层次：

```yaml
mcpServers:
  # MCP 工具引用

dataSources:
  # 实际数据源引用

resources:
  # 业务资源与工具、数据源的绑定
```

Site System Inventory 负责登记现场有什么，Environment Profile 负责描述如何通过获准工具访问实际资源。

两者保持职责分离，不重复登记相同事实。

Agent 不能依靠全局可变的默认环境进行操作，更不能在未明确目标环境时默认连接生产数据库。

---

## 十三、平台能力与 Agent 工程体系

### 13.1 DF / BI 是原生执行平台

Haven 不重复建设 DF 和 BI 已有的研发及运行能力。

```mermaid
flowchart TD
    A["Human / Agent<br/>专业知识 · 任务理解 · 研发决策"]
    A --> H["Human<br/>原生 GUI"]
    A --> G["Agent<br/>原生 API / MCP"]
    H --> D["DF<br/>数据源及元数据<br/>Job / Task 开发<br/>执行、调试与日志<br/>调度与资产导出"]
    G --> D
    H --> B["BI<br/>指标技术口径<br/>指标查询及测试<br/>画布与页面<br/>配置导出与发布"]
    G --> B
```

以上为当前规划的必要能力范围，不表示所有 API / MCP 已实现或验证通过。

当原生 API 或 MCP 存在能力缺口时，再由工具研发角色补充。

不应该首先建设一套 Haven 专用工具，重新封装所有已有平台能力。

### 13.2 Agent 资产目录

```text
09-agent-assets/
├── agents/
├── skills/
└── mcp/
```

| 资产 | 作用 |
|---|---|
| Agents | 专业角色的任务能力及职责边界 |
| Skills | 专业工作方法、研发规范、验收指导 |
| MCP | 工具接入配置、接口引用及非敏感模板 |

当前规划的专业能力包括政策解读、指标解析、Source Discovery、模型设计、SQL 研发、ETL 开发、资产选型、环境选择、数据验证、问题诊断、检出表生成及知识回流等。

这些是候选能力，不意味着每项能力都必须实现为独立 Skill，更不意味着每个操作步骤都需要一个 Agent。

### 13.3 Agent 如何获得研发上下文

```text
TFS Task
    │
    ▼
专业 Agent
    │
    ├── 任务与业务依据
    ├── 指标及标签知识
    ├── 源系统及模型知识
    ├── 已有 SQL / Job / BI 资产
    ├── 相关 Skill
    ├── DF / BI 平台知识
    └── Environment Profile
              │
              ▼
         原生 MCP / API
              │
              ▼
         执行与结果验证
```

Agent 按任务渐进加载必要知识，而不是将整个仓库内容一次性塞入 LLM Context。

这也是目录语义、README 导航、知识唯一归属和专业职责设计的价值所在。

### 13.4 与知识图谱平台的关系

当前设计不依赖知识图谱平台的全自动研发流程，也不围绕其现有功能反向设计 Haven。

先从实际业务出发，明确 Haven 所需要的知识检索、关联、追溯、影响分析及工程执行能力。

等 Haven 的能力边界明确后，再评估哪些能力适合由知识图谱平台承载，哪些能力应由 Git、DF、BI 或其他原生系统提供。

---

## 十四、版本发布与持续演进

Haven 的长期价值不仅来自研发效率，还来自资产经过真实业务使用后持续积累。

```mermaid
flowchart TD
    A[标准版本发布] --> B[现场选型] --> C[最小适配] --> D[验证交付] --> E[现场经验提炼] --> F[可复用资产回流] --> A
    H["Haven<br/>共享资产"]
```

版本与交付体系通过 Git 原生能力支撑。

| 对象 | 用途 |
|---|---|
| Commit | 记录实际知识及工程变更 |
| Branch | 按需要隔离并行研发 |
| Tag | 固定正式发布基线 |
| Release | 记录版本发布信息 |
| TFS | 关联任务、责任、审批、验收与交付版本 |

现场实施不强制使用最新 Release，而是选择兼容性满足、适配成本最低、已有验证证据充分的版本。

现场发现的问题需要区分是标准实现缺陷、厂商适配差异、现场个性化需求，还是单纯的环境配置问题。

具有通用价值的内容回流到对应权威资产；不具有通用价值的现场差异，不强行进入标准版本。

---

## 十五、设计原则体系

目前设计原则文档已经不再简单罗列原则，而是按照适用场景分组，明确原则的边界和取舍方式。

| 原则类别 | 核心原则 |
|---|---|
| 全局架构 | First Principles、Evidence First、KISS、YAGNI |
| 知识组织 | Semantic Path、Knowledge as Code、One Rule One Owner、Flat First |
| 专业协作 | Specialist Focus、Shared Context、Human-in-the-Loop |
| 工程复用 | Contract First、Compatibility First、Reuse First、Minimal Change |
| 平台执行 | Native First、Tool-Agnostic、Native Preservation |
| 生命周期 | Immutable Baseline、Verified Feedback、Desired State / Actual State Separation |
| 质量保障 | Independent Verification、Root Cause First |

其中，最能体现 Haven 当前设计特点的是以下六项：

**1. Knowledge as Code**

真实的政策、指标、模型、SQL 和配置本身就是知识，通过 Git 持续维护。

**2. Semantic Path**

目录表达业务语义和适用上下文，而不是单纯承担文件存放功能。

**3. Specialist Focus**

Human 和 Agent 都遵守专业职责，不追求无边界的全能 Agent。

**4. Native First**

优先利用 DF、BI、Git、TFS 等系统的原生能力，不重复造轮子。

**5. Reuse First / Minimal Change**

新需求、新现场优先复用满足业务条件的已有工程资产，只处理真实差异。

**6. Independent Verification**

真正的交付质量必须建立在业务和实际数据证据之上，而不是 Agent 自我声明或作业执行成功。

---

## 十六、当前设计成熟度

从仓库最新内容看，需要将设计完成度、资产落地情况与运行能力明确区分。

| 模块 | 当前状态 |
|---|---|
| 整体架构与设计原则 | 已形成设计基线 |
| 专业角色与协作门禁 | 已形成设计基线 |
| 国家、地方、NCIS 政策组织 | 已完成目录归集 |
| 质量指标 Catalog | 已生成初始专题索引 |
| 指标知识与共享语义 | 已有实际资产，持续完善 |
| 源系统知识库 | 已建立框架，逐步积累 |
| 数据模型体系 | 已建立目录及部分模型资产 |
| 专科质控 Task 优先组织 | 四个专题、六套 Job 已迁移 |
| 数据开发流程 | 已形成流程设计 |
| 实施验证流程 | 已形成流程设计 |
| 现场业务系统清单 | 已形成模板及契约 |
| Environment Profile | 已有 DEV 配置及现场规划 |
| 专业 Agent / Skill | 待真实任务驱动完善 |
| DF / BI MCP 能力 | 待逐项核实 |
| 端到端真实业务闭环 | 尚需验证 |
| 知识图谱平台对接 | 暂不实施 |

本次已读取仓库的 13 份设计文档及关键目录 README，但没有连接 DF、BI 或医院数据库，因此不能确认实际运行、业务验收及全部 MCP 能力。另发现 `09-agent-assets/README.md` 当前不存在，Agent 资产的详细落地情况仍需进一步核实。

## 十七、完整设计文档索引

| 编号 | 设计文档 |
|---|---|
| 01 | [设计原则](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/01-design-principles.md) |
| 02 | [工作空间架构](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/02-workspace-architecture.md) |
| 03 | [角色与协作](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/03-roles-and-collaboration.md) |
| 04 | [平台能力](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/04-platform-capabilities.md) |
| 05 | [业务源系统知识库](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/05-source-system-knowledge.md) |
| 06 | [版本发布、现场回流与实施复用](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/06-release-and-implementation-reuse.md) |
| 07 | [政策知识与解读](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/07-policy-knowledge-and-extraction.md) |
| 08 | [指标业务知识与解析](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/08-indicator-knowledge-and-analysis.md) |
| 09 | [ETL 工程资产与目录设计](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/09-etl-assets-and-directory-design.md) |
| 10 | [质量指标目录设计](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/10-quality-indicator-directory-design.md) |
| 11 | [政策变更与指标落地生命周期](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/11-policy-indicator-lifecycle.md) |
| 12 | [数据开发工作流程](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/12-data-development-workflow.md) |
| 13 | [实施验证工作流程](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/13-implementation-validation-workflow.md) |

---

## 十八、整体判断与下一阶段重点

从第一性原理出发，我认为目前 Haven 已经形成了四个相互支撑的核心体系。

| 核心体系 | 说明 |
|---|---|
| **Knowledge System** — 知识体系 | 政策、指标、源系统、模型及工程知识。 |
| **Engineering System** — 工程体系 | 模型、SQL、ETL、BI、发布与复用。 |
| **Collaboration System** — 协作体系 | 专业角色、Human、Agent、Skill 与门禁。 |
| **Verification System** — 验证体系 | 开发自测、独立验证、根因诊断及知识回流。 |

以上四个体系是我基于当前设计文档做的归纳，并不是新增的四个平台或目录。

现阶段不宜继续大规模扩展架构，而应优先以一个真实质量指标完成最小业务闭环。神经系统专业中的“育龄期女性癫痫患者妊娠宣教执行率”已经具有部分政策、指标解析及工程资产，可以作为候选案例，但仍需解决业务定义中的人数与出院人次、月经周期、生育可能及宣教时间等待核实问题。

通过真实案例检验政策知识是否充分、指标解析是否可执行、源模型是否可发现、ETL 资产是否可复用、MCP 是否可支撑研发，以及最终能否通过独立检出表证明业务正确。

**Haven 最终要形成的，不只是一个越来越丰富的知识仓库，而是一套能够在真实数据工程活动中不断积累知识、复用知识、验证知识和修正知识的 AI-Native 工程体系。**
