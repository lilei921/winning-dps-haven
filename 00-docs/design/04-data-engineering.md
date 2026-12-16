# 04 数据研发工程化设计

## 1. 定位与目标

数据研发工程化（Data Engineering）将已确认的业务定义转化为可执行、可验证、可复用的模型、SQL、ETL 和 BI 工程资产，适用于政策或场景驱动的指标及技术口径研发、来源适配、模型扩展、作业开发、非指标型数据应用及服务、缺陷修复及优化。已有资产满足需求时直接复用，不重复研发。以真实平台反馈驱动迭代，形成 Edit / Validate / Test / Build / Review / Commit 的最小工程闭环。

以实际研发反馈缩短迭代周期、提高交付质量并积累可复用资产；遵循 [01 设计原则](01-design-principles.md)，不建设独立编译器、构建引擎或重复平台。具有正式业务依据的工程任务可按实际缺口直接进入。

通用职责、审批、门禁由 [05](05-roles-and-collaboration.md) 维护，原生产品能力由 [03](03-platform-capabilities.md) 维护，政策指标生命周期由 [12](12-policy-indicator-lifecycle.md) 维护，场景驱动按 [02](02-workspace-architecture.md#业务生命周期) 与 05 的业务确认及交接契约处理；正式发布、现场选型和独立业务验证由 [06 实施可信业务交付](06-implementation-delivery.md) 维护；尚未进入权威资产的研发、诊断及实施候选增量按 [07](07-asset-feedback-and-reuse.md) 独立治理，已正式交付的共享资产不重复回流。

## 2. 总体研发架构

工程资产是研发对象，研发流程是改变并验证资产的方法。Haven 提供固定版本的业务、模型及工程 Context，Human / Agent 使用获准 DF、BI、DB 和 Git 原生能力取得真实执行反馈，形成可复现交付。工程资产的具体组织和维护契约见第 5—7 节。

```mermaid
flowchart TD
  C["已确认业务需求 / 指标 / 源知识 / 模型契约"] --> A["工程资产 · Model / SQL / ETL / BI"]
  A --> E["Edit · Validate · Test"]
  E --> F{"必要测试通过？"}
  F -->|否| D["Diagnose / Fix"]
  D --> E
  F -->|是| B["Build · Review · Commit"]
  P["DF / BI / DB / Git 原生能力"] -.真实反馈.-> E
  B --> O["可追溯工程资产 / 测试证据 / TFS 引用"]
  O --> I["按交付目标进入独立实施验证"]
```

政策变更以已确认条款及共享规则为输入，沿指标专题、复合/派生编码、标签及模型契约识别实际影响；未变且经核实适用的定义和工程实现直接复用。指标专题可独立交付，跨专题共享依赖纳入同一影响与验证范围。业务确认按设计 08、09、10、12，不以目录路径替代依赖或审批。

场景驱动的现场来源、厂商版本、业务流程差异或实践反馈，同样可触发指标技术口径、源目标映射、模型、SQL/ETL 与 BI 的增量研发。沿实际依赖识别变更影响，引用 08、09 已确认的业务定义及政策来源约束；仅技术实现变化时保持业务语义及目标契约，按 06 开展候选来源核实、必要研发及实际验证。源模型及取数知识归 03-sources，目标模型、SQL/ETL、BI 分别按原专业归属维护。涉及业务语义变化或政策约束无法满足时，按 05 反馈对应业务责任人核实正式依据及适用范围，完成必要确认和审批；强制约束未满足时不得交付对应政策业务结果。来源适配的证据与最终验证按 06 执行；不把语义变化伪装成来源适配。

| 类型 | 内容 | 权威来源 / 归属 |
| --- | --- | --- |
| 输入 | 任务、范围、责任、必要审批和验收条件 | TFS |
| 输入 | 已确认业务定义与数据需求；按需引用政策、指标、标签、统计粒度或场景规则、数据服务契约 | 01-policies / 02-indicators / 07-use-cases / TFS 或其他获准业务依据的固定引用 |
| 输入 | 实际系统、厂商、产品版本及获准 Data Source 引用（按任务需要） | Site Context / 通用 Environment Profile / 实际源端 |
| 输入（可选） | 已有 Source Model、业务语义、编码及取数知识 | 03-sources |
| 输入（可选） | 现有 Target Model（ODS、HDW、ODR）和工程实现 | 04-models / 05-etl / 06-bi |
| 输入 | DF、BI、SQL 研发知识、工具及环境引用 | 08-knowledge / 09-agent-assets / 10-config（按机构定位环境） |
| 输出 | 经确认的模型增量 | 04-models |
| 输出 | SQL、源目标映射、完整 Job 配置及必要调度 | 05-etl |
| 输出 | BI 技术口径、画布等实际变更（按需） | 06-bi |
| 输出（按需） | 新增或完善 Source Model、语义、取数知识及证据 | 03-sources / 08-knowledge |
| 输出 | 远程可追溯 Commit、调试自测证据、适用条件及限制 | Git / TFS / 实际运行环境 |

不要求每项输入或输出均产生文件，按任务引用已有资产、版本及证据；Git 不保存患者明细、凭据或运行状态。

## 3. 数据研发工作流程

### 3.1 工作流程

```mermaid
flowchart TD
  T["TFS · 已触发研发任务 / 业务依据 / 环境引用"] --> E{"Entry Gate · Task Readiness"}
  E -->|满足| A["理解业务定义 / 检索资产 / 影响分析"]
  E -->|缺失| X["阻塞 / 反馈责任人"]
  R["Haven · 知识及固定版本资产"] -.-> A
  A --> SM{"必要 Source Model 知识充分？"}
  SM -->|是| M{"Target Model 满足需求？"}
  SM -->|否| SD["Source Discovery · 按需探索"]
  DS["获准实际数据源"] --> SD
  F -.授权访问.-> DS
  SD --> SQ{"必要取数条件明确？"}
  SQ -->|否| X
  SQ -->|是| SK["新增 / 完善源模型及取数知识"]
  SK --> R
  SK --> M
  M -->|是| S["复用目标模型 / 源目标映射 / SQL 研发"]
  M -->|否| N["目标模型设计 / 扩展"]
  N --> S
  S --> J["ETL Job / Task 配置（按需）"]
  J --> B["BI / 数据服务及应用对接（按需）"]
  B --> V["实际调试 / 开发自测"]
  F["已准备的获准环境 · DEV / UAT 等"] -.-> V
  V --> Q{"自测通过？"}
  Q -->|否| D["定位并修复"]
  D --> A
  Q -->|是| K["同步 SQL / 导出配置 / Review"]
  K --> G{"研发交付检查"}
  G -->|失败或缺失| D
  G -->|满足| C["Git Commit & Push"]
  C --> H["核实远程版本 / 更新 TFS 交付引用"]
  H -.固定资产与证据.-> I["独立部署应用 / 实施验证（明确触发时）"]
  H --> R
  classDef gate fill:#fff4df,stroke:#d97706,color:#78350f
  class E,SM,SQ,M,Q,G gate
```

图为典型路径，不是固定串行状态机。设计研发由 TFS 任务明确触发和流转，模型、ETL、BI 按实际缺口跳过、复用或并行。正式执行前按 [05 Entry Gate](05-roles-and-collaboration.md#82-entry-gate准入门禁) 核实任务、上游固定输入及已准备的执行环境；涉及原生工具时由启动机制提供获准资源，专业 Agent 核实真实连接、对象及权限。环境绑定按 [10-config](../../10-config/README.md) 管理；离线设计不代表实际运行通过。研发成果按正常交付契约提交，后续部署或知识回流按各自显式任务开展。

Source Discovery 与 Target Model 设计可按实际依赖并行，最终确认源目标映射可行性。源知识充分时复用并核实必要差异；不足时按 [11](11-source-system-knowledge.md#源系统探索source-discovery) 从获准数据源探索，不要求已有完整 Source Model。目标模型设计仍是对应专业责任；数据开发人员或 Agent 可在明确职责与授权下兼任。业务语义问题反馈产品或对应业务责任人，模型不足反馈模型设计，平台能力不足反馈工具研发。不得将缺少数据或不明确的业务规则自行转化为默认值。

### 3.2 执行步骤与必要验收

| 步骤 | 核心工作 | 必要产物 / 通过条件 |
| --- | --- | --- |
| 1. 需求理解 | 阅读已确认业务定义、数据需求及实际验收契约；指标型需求按需核实标签、时间及计数单位 | 正式业务依据和必要审批可追溯；无关键业务歧义 |
| 2. 检索与影响分析 | 查找已有模型、SQL、Job、Task、BI、源知识 | 明确复用、缺口及受影响依赖 |
| 3a. Source Discovery（按需） | 复用已有源知识；缺失时通过获准数据源探索表字段、语义、关联和取数方法 | 必要取数条件有可信依据；新增可复用源知识按 [11 源系统知识](11-source-system-knowledge.md) 沉淀 |
| 3b. Target Model 设计 | 复用或设计粒度、字段、主键、类型、关联、目标契约 | 对应专业责任人确认必要变更，源目标映射可行 |
| 4. SQL 研发 | 抽取、关联、转换、标签计算、增量加工 | 源字段真实可用、逻辑符合业务定义和目标模型 |
| 5. ETL 配置 | 按 Job 边界配置 Task、变量、依赖、增量、调度 | 配置完整，不假设未经验证的导入能力 |
| 6. 数据消费实现（按需） | BI 技术口径、画布，或获准数据服务及应用对接 | 与业务定义、模型及实际消费契约一致；外部应用实现仍归原系统 |
| 7. 调试与开发自测 | 在获准环境执行受影响 SQL、ETL、BI 或数据服务，验证实际结果及边界 | 真实运行证据、预期实际对照、必要回归 |
| 8. 资产同步与 Review | 同步独立 SQL 与实际配置，导出并比较 | 脚本和配置一致，变更范围、限制可追溯 |
| 9. 提交推送 | 按约定直接 Commit & Push，核实远程版本 | TFS 引用 Commit、路径、证据、适用范围和限制 |

Human 可利用 DF GUI，Agent 优先使用已授权且已核实的 DF 原生 API；SQL 与配置同步遵循[工程资产契约](#71-作业sql模型依赖及唯一维护入口)。运行结果未知先核实实际状态，再安全重试。缺少环境、权限、真实字段或必要证据时，按 [05 角色与协作](05-roles-and-collaboration.md) 记录 BLOCKED，不虚构结果。

## 4. 研发工程反馈循环

宏观研发流程描述业务任务的交接与交付，以下循环描述一次任务内部可反复执行的研发机制。数据开发 Human / Agent 使用软件工程中的 Edit、Compile / Validate、Test、Build、Review 等概念，使每次修改得到真实平台反馈；不建设独立编译器、构建引擎、状态机或强制所有任务经过全部环节。工具能力及整合由 [03](03-platform-capabilities.md) 维护，ETL 资产契约见第 7 节。

```mermaid
flowchart TD
 C["Context · 已确认业务依据 / 固定资产 / 实际环境"] --> E["Edit · SQL / 模型 / DF Job Task / BI 配置"]
 E --> V["Validate · 语法、字段、类型、映射及配置"]
 V --> T["Test · SQL / DF Task 原生测试"]
 T --> I["Integration Test · 必要完整 Job 与上下游验证"]
 I --> B["BI Test · 必要原生指标、明细、画布查询"]
 B --> G{"必要测试有通过证据？"}
 V & T & I & B -.失败或不确定.-> D["Diagnose · 实际错误 / 日志 / 数据差异"]
 G -->|FAIL / BLOCKED| D
 D -->|获准技术修复| E
 D -->|语义、权限或必要证据缺失| H["反馈责任人 / 解除阻塞"]
 H -.补足输入.-> C
 G -->|PASS| K["Build · 回读 / 同步已测试配置"]
 K --> R{"Review · Diff / 配置一致性 / 测试证据"}
 R -->|失败或不一致| D
 R -->|通过| P["Commit & Push / TFS 交付引用"]
 P --> O["按实际交付目标实施验证 / 必要授权发布"]
```

| 软件工程抽象 | 数据研发动作与证据 |
| --- | --- |
| Context | 获取 TFS 范围、已确认业务定义、模型/工程基线、适用环境及权限；按需调用图谱、WxP、DF、BI、DB |
| Edit | 在获准范围修改实际 SQL、模型、Job / Task / Node 或 BI 配置 |
| Compile / Validate | 复用已有 SQL/配置校验，核对语法、表字段、类型、关联、映射、参数及依赖；未提供独立校验能力时以实际原生测试补证，不假定存在编译接口 |
| Unit Test | SQL 或实际 Task 的必要独立执行、返回状态、日志和结果核对 |
| Integration Test | 按影响范围验证完整 Job、上下游依赖、目标模型、增量/去重及数据结果 |
| End-to-End Test | 涉及 BI 时使用 BI 原生实际计算、聚合/明细、筛选、画布/组件查询与验证 |
| Build | 从已测试实际配置形成可版本化产物，遵循第 7 节资产契约 |
| Review | 对比 Git Diff、实际配置及测试证据，按第 8 节完成交付检查 |
| Commit & Push | 远程固定资产版本和 TFS 交付引用；Release / Deploy 与独立验证按 06 进行 |

### 4.1 SQL 型 ETL 与 DF 原生调试

```mermaid
flowchart LR
 S["固定 SQL / Job 基线"] --> E["修改 SQL"]
 E --> A["DF Native API / GUI<br/>应用到实际 Task / Node"]
 A --> T["原生校验、测试<br/>状态 / 日志 / 结果"]
 T --> Q{"通过？"}
 Q -->|失败：诊断| E
 Q -->|通过| X["必要集成测试"]
 X --> B["Build · 回读已测试实际配置<br/>Native DTO / SQL 同步"]
 B --> R["Review / Commit"]
```

优先定位真实环境、机构、Job / Task / Node，应用最小变更，读取实际保存配置，运行必要测试。资产同步、非 SQL Task 及迭代期间的构建要求见第 7 节。完整 Job、上下游及增量测试按实际依赖及变更范围决定；多个 Task 单独通过不等同于完整 Job 通过。历史 df-job-auto-config / df-job-export Skill 提供参考方法；[DF ETL Development 设计](skills/df-etl-development.md) 提供基于 DF 原生能力的创建、复用、修改、校验、测试、诊断与构建方法，[执行 Skill](../../.agents/skills/df-etl-development/SKILL.md) 已实现，真实研发闭环待验证。DF API 调用统一使用 df-api-service；具体操作、参数和格式引用现行产品知识，不在此重写。

| 实际反馈 | 诊断与迭代方向 |
| --- | --- |
| SQL 语法 / 不存在的字段 | 核对原生错误、元数据、环境及源模型，修复实际脚本 |
| 类型 / 主键 / 数据量异常 | 核对模型契约、映射、关联基数、粒度、去重、过滤及增量 |
| 性能或执行超时 | 先核实实际执行状态；在获准范围分析执行计划及必要 SQL 优化 |
| BI 结果偏差 | 对齐版本、参数、水位、范围与粒度，定位 BI / ETL / 模型或业务定义差异 |
| 业务语义、环境权限或必要证据缺失 | BLOCKED，反馈实际责任人，不降低业务口径或越权运行 |

技术修复可在授权内迭代，运行结果未知先查询状态，不盲目重复写入、回填或调度。未确认原因、所需权限不足或无法取得必要证据时停止受影响范围，独立无阻塞任务可继续。修复后复验实际影响范围，不重复无关测试。

### 4.2 BI 原生研发反馈

专业执行方法见 [bi-development](skills/bi-development.md)；BI API 调用由 bi-api-service 提供。生成目标数据表的 BI 加工配置与 DF 调度按加工目的归入 05-etl；应用技术口径、BI 数据模型配置、画布和页面归入 06-bi，同一原生对象保留唯一维护入口及必要引用。Native DTO / 原生导出包的工程格式按实际导入、回读与依赖完整性验证确定。

```mermaid
flowchart LR
 D["已确认指标 / 模型 / ETL 结果"] --> E["修改 BI 数据集、技术口径或画布配置"]
 E --> A["BI 原生 API / MCP / GUI 应用与计算"]
 A --> Q["原生查询 · 聚合 / 明细 / 筛选 / 展示"]
 Q --> G{"实际结果与预期一致？"}
 G -->|FAIL · 诊断对应边界| E
 G -->|PASS| B["Build · 实际配置导出 / Review / Commit"]
```

在获准环境使用原生接口或 GUI 查询实际配置、指标计算、必要分子分母及明细、筛选/期间、画布组件结果；对齐统计粒度、水位、参数及业务预期。直接数据库 SQL 是有用的独立参照或诊断工具，不能代替实际 BI 查询；若无实际查询/展示证据，不能宣称对应验证通过。BI 或上游缺陷按实际根因反馈并复验。目标原生能力及可用性见 [03 平台能力](03-platform-capabilities.md)；不能假定现有 BI 已支持所需全部 API、MCP 或配置往返。无可靠原生导出时记录真实阻塞，不编造完整快照。

## 5. 工程资产体系

工程资产按稳定专业责任组织，不因作业、来源适配或现场而复制知识。业务定义由 02-indicators 维护，源系统身份、兼容族、模型及取数知识由 03-sources 维护，DF/BI 产品元数据、API、MCP 由 08-knowledge 对应产品维护。

| 研发对象 | 权威资产位置 | 研发与交付对象 |
| --- | --- | --- |
| Model | 04-models | ODS、HDW、ODR 模型契约，引用 [11 表级模型资产](11-source-system-knowledge.md#表级模型资产)；模型设计责任按 [05 角色与协作](05-roles-and-collaboration.md) |
| SQL / ETL | 05-etl | 独立 SQL、DF Job / Task / Node、映射、原生配置快照、依赖及调度；Job 是作业组织边界，Task 是研发及实现复用边界，部署按固定版本聚合必要资产 |
| BI | 06-bi | 已确认业务定义对应的技术口径、数据集、画布及必要配置；使用已验证的原生查询或导出能力 |

资产组织遵循 Semantic Path、Business First、Context Locality、Compatibility First / Equal Implementation、Flat First。路径表达语义，但不证明全部适用条件；不同对象通过路径、固定版本及真实依赖连接。仅按实际需求增加并行实现，不增加 SQL 生成框架、继承引擎、Registry、额外 CLI 或强制元数据 Schema。

## 6. ETL 资产组织

### 6.1 整体目录

按加工目的区分基础及共享数据加工与业务专用加工。基础数据按数据体系组织，业务专用加工按业务领域组织；模型归属、业务归属与 Job / Task 实现是独立维度，不强制镜像目录。以下为已确认的目标结构；现有质量指标资产已按此结构归集，尚无资产的领域不预建目录。

```text
05-etl/
├── README.md
├── lake/
│   ├── 5x/                  # 来源系统 → Job
│   └── winex/               # 当前单一 Job，实际拆分后再按系统组织
├── hdw/
│   ├── gp/
│   │   ├── 5x/
│   │   ├── 5x-winex/
│   │   ├── winex/
│   │   ├── upload/
│   │   └── non-standard/    # 有实际资产时建立
│   └── mssql/
│       ├── 5x/
│       ├── 5x-winex/
│       ├── winex/
│       ├── upload/
│       └── non-standard/    # 有实际资产时建立
├── odr/
│   ├── dws/
│   └── ads/
├── quality-indicators/
│   ├── README.md
│   └── gp/                  # MSSQL 有实际资产时建立
│       ├── ods/
│       └── specialty-qc/    # 其他业务领域按实际资产建立
├── operations/
├── performance-assessment/
└── schedules/
```

| 路径 | 数据路径与资产 |
| --- | --- |
| lake/ | 业务系统 → 数据湖；公版体系 → 实际来源系统（按需）→ Job |
| hdw/ | 业务系统或湖 → HDW；目标数据库（GP / MSSQL）→ 公版集成类别 → Job |
| odr/dws/、odr/ads/ | HDW 及真实依赖 → 通用或跨业务板块共享 ODR 加工；只维护一份 |
| quality-indicators/<目标数据库>/ods/ | 质量指标共用源数据准备：业务系统 → 独立标签前置 ODS；保留原生同步 Job 或实际导出批次 |
| quality-indicators/<目标数据库>/<业务领域>/<专题>/ | 质量指标专用加工，包括标签前置、DWS、ADS 等实际实现；按稳定业务专题组织 |
| operations/ | 运营决策专用加工 |
| performance-assessment/ | 公立医院绩效考核专用加工 |
| schedules/ | 独立或跨 Job / 领域的 DF 调度定义，引用实际 Job |

#### 6.1.1 归属与业务链路

按作业为何存在、所服务的稳定业务目标决定归属，不因目标表写入 HDW 或 ODR 就归入同名 ETL 目录。患者、就诊、医嘱等基础集成仍归 hdw；通用住院就诊宽表等共享加工归 odr；神经系统质控专用 ADS 归 quality-indicators/gp/specialty-qc/神经系统专业/；运营成本分析专用 ADS 和国考专用 ADS 分别归 operations 与 performance-assessment。共享加工只维护一次，下游引用；真实跨板块复用后再评估提升为公共能力，不因潜在复用提前抽象。暂不增加 shared/ 包装层。

```mermaid
flowchart TD
  S["医院业务系统"] --> H["HDW 基础集成 · GP / MSSQL"]
  S --> L["Lake · 业务系统入湖"]
  L --> H
  H --> O["共享 ODR · DWS / ADS / DIM"]
  S --> P["质量指标共用 ODS 同步"]
  H --> Q["质量指标 · 专用标签前置 / DWS / ADS"]
  P --> Q
  O --> Q
  H --> A["运营决策专用加工"]
  O --> A
  H --> B["绩效考核专用加工"]
  O --> B
  Q --> C["BI / 其他业务应用 / 数据服务"]
  A --> C
  B --> C
  H --> C
  O --> C
```

图表示加工职责与候选依赖，非固定执行顺序；标签前置可直接读取 HDW，也可按需要读取独立 ODS。04-models 仍按真实模型归属维护 ods_win60、hdw、odr；标签前置写入的 HDW 表仍属 HDW 模型，业务专用 ADS 仍属 ODR 模型，不因 ETL 目录组织拆分或复制模型。01-policies、02-indicators、05-etl、06-bi 使用相同稳定业务语义导航，03-sources 和 04-models 通过引用提供源系统知识和模型契约；不强制各目录完全同构。

#### 6.1.2 质量指标业务域

quality-indicators 的业务分类与 02-indicators/quality-indicators 的七个业务知识领域保持语义协同；医院评审是跨领域应用入口。ETL 按实际加工契约组织，不强制镜像指标目录或预建空目录。共用标签前置 ODS 放在 quality-indicators/<目标数据库>/ods/，由各专题引用，不在每个专业重复同步；如果经核实变为跨板块通用同步再调整公共归属。标签前置是加工类型，按实际业务归属组织，不单设全局一级目录或统一 label-prep/ 包装层。

专题仅有一种实际加工资产时直接维护 Job、Task；出现多种成组加工资产且有组织收益时，再在专题内按 label-prep/、dws/、ads/ 等实际加工类型细分。业务板块 → 目标数据库 → 业务领域 → 业务专题 → 加工类型（按需）→ Task / Job / SQL。保留第 3 节 Task 优先方案及 Job 原生边界。未出现真实资产的领域或加工类型不预建空目录。

国家基线与地方 Overlay 的业务适用规则仍由设计 08、09 维护。完全沿用国家口径时复用 ETL；仅改变评价阈值通常不修改 ETL；仅修改 BI 统计范围且下游能满足时在 BI 配置处理；新增标签或真实计算语义差异按需增加 Task、扩展或维护并行实现。政策来源、业务语义差异与源系统兼容差异分别表达，不按国家/省份复制全套作业。

DIM 是模型类别，不自动建立 ETL 层；实际维表加工归真实 Job 所属场景。不为了目录对称性创建空目录。

#### 6.1.3 HDW、Lake 与质量指标工程资产

ETL 工程资产先按稳定的加工目的与业务领域确定归属。当目标数据库构成明确的实现、研发验证和现场实施边界时，优先按目标数据库组织，再按实际业务专题、集成类别及 Job / Task 组织；业务语义、模型契约与共享知识仍由各专业统一维护。

HDW 工程资产优先按稳定的实施选型条件组织：现场 HDW 目标数据库已确定，先选 gp/（Greenplum）或 mssql/（SQL Server），再选 5x、5x-winex、winex、upload 或确有资产的 non-standard，最后按实际 Job / Task 检索和复用。两种数据库是平等工程实现；业务定义、源系统知识和目标模型仍分别由原专业归属维护，不重复定义，不预设继承、方言转换或代码生成。原业务分类可保留在清单中，不强制增加目录层级。

质量指标工程资产先按目标数据库组织（GP / MSSQL，仅建立真实实现），再按共用 ODS 与实际业务领域组织；同一数据库下的共用 ODS 只维护一次，专科质控保留 Task 优先的来源系统适配。共用 ODS 同步按目标数据库 → ods → 目标 schema → 实际 DF Job 组织（如 `quality-indicators/gp/ods/ods_win60/winex_batch1/`）。每种目标数据库维护一份 `catalog.md`，记录真实 Job 名称、ID、源目标 schema 和原生导出入口；不按 HDW 公版组合或指标专业复制 ODS Job。目标 schema 是物理模型边界，不证明源系统兼容性或作业可替代性。现场根据实际表依赖、系统版本及环境选择最小必要的 Job / Task；只建立实际存在的数据库实现。原生 Excel、结构化配置及依赖按采集版本一致性管理，未核实的新旧快照不得混同。当前入口见 [质量指标 ODS](../../05-etl/quality-indicators/gp/ods/README.md)。

Lake 管理业务系统入湖，按 5x、winex 公版体系优先，按实际来源系统及 Job 组织；当前 WiNEX 只有一个入湖 Job，直接归档，实际拆分后再按系统细分。湖 → HDW 仍属 HDW，入湖与标签前置 ODS 不混同。

公版类别下 catalog.md 就近记录实际工程资产和发版范围、源目标关系（以核实事实为准）；原始发版声明未确认版本或方言时保留原件及文本，不复制为未经核实的多个实现清单。Job 是原生配置交付单元、Task 是细粒度研发单元。发版版本通过 06 的固定 Git Tag / Commit 与实际发布范围记录表达，不为每次发版复制目录。迁移时保留原件、真实名称及 ID，不按同名覆盖不同快照；归档不等同于部署、测试或发布通过。当前资产及清单入口见 [HDW](../../05-etl/hdw/README.md) 与 [Lake](../../05-etl/lake/README.md)。

普通 Job 继续使用平级文件及按需子目录：

```text
hdw/gp/winex/WiNEX-患者信息/
├── README.md
├── WiNEX-患者信息_20261201094934.xlsx
└── WiNEX-患者信息.json
```

原文件名、真实 Job 名称和 ID 保留，不以目录名修改 DF 配置。已有 SQL、映射及依赖说明按需就近保存。独立调度引用实际执行的 Job，按输入就绪和真实前驱组织，不预设所有任务必须经过 ODS 或 HDW。

### 6.2 专科质控：同数据库内按专题、Task 集中

#### 6.2.1 多源系统组合

Winning 5X、60 在专科质控中是公司级系统组合基线，涵盖多个业务系统；不是单个产品的版本号。一个 SQL 可以同时依赖病案、HIS、EMR、护理、康复、LIS、RIS、随访等多个系统及 ODS/HDW 表。不同厂商、产品版本、部署差异、关联和增量方式均可能导致实现不兼容。现场系统组合是实现的适用条件，而非知识库全局分类维度。

公版与第三方适配采用相同组织方式。禁止无语义的 variants/v001、v002 等独立变体分类。一个 Task 只在其实际依赖和目标契约不兼容且需要并行维护时新增实现；不为医院全部系统组合预建目录或复制 SQL。

#### 6.2.2 专题内部组织

简单专题仍可按单 Job 直接保存完整配置与 SQL；存在多个兼容实现且需要横向 Review 时，采用 **目标数据库内的业务专题 → Task / 目标加工逻辑 → 系统组合 SQL**，同时保留原生 Job 配置的归档边界。

以仓库已有神经系统专业 5X、60 两份 Job、五个同名 SQL 为例，现有资产组织如下；Native DTO 试点按第 7 节补充，不批量迁移历史配置：

```text
05-etl/quality-indicators/gp/specialty-qc/
├── README.md
└── 神经系统专业/
    ├── README.md
    ├── jobs/
    │   ├── winning-5x/
    │   │   ├── 神经系统专业_5X_20261202091826.xlsx
    │   │   ├── 神经系统专业_5X.json
    │   │   └── table-dependencies.md
    │   └── winning-60/
    │       ├── 神经系统专业_60_20261201112357.xlsx
    │       ├── 神经系统专业_60.json
    │       └── table-dependencies.md
    ├── neu_qctag_inp_cag/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    ├── neu_qctag_inp_cas/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    ├── neu_qctag_inp_ci/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    ├── neu_qctag_inp_ep_cse/
    │   ├── winning-5x.sql
    │   └── winning-60.sql
    └── neu_qctag_inp_pd/
        ├── winning-5x.sql
        └── winning-60.sql
```

专题 README 是导航：引用政策、已审批指标与目标模型，说明真实 Job、Task、并行实现和必要限制。jobs/ 按实际配置归档，保留已有原始 Excel（含时间戳）、模型化 JSON、Job 级依赖与 Task/Node 对应关系；新研发配置优先按第 7 节 Native DTO 契约维护；同一组合有多个实际 Job 时按真实 Job 名增加必要层级，不合并配置。Task 目录只维护实际完整 SQL 及需要的适用说明。目标表能唯一标识加工逻辑时用表名；同表多 Task 或一个 Task 多目标时按真实稳定 Task 标识，保留执行顺序和节点对应关系，不为了一个表拆开原生 Job。

已有专科质控专题采用统一 Task 优先组织，即使当前只有一套实现，也只建立真实 Job 和 Task 目录，不预建空版本。门诊管理专业_5X 与 门诊管理_60 经 SQL 专业标识及三个同名写入目标核对后归入门诊管理专业；门诊专项和住院专项保留各自专题，不凭同名目标表合并实现。语义及模型兼容性仍需验证。

#### 6.2.3 系统组合命名

在同一 Task 目录中集中全部实际需要的兼容实现：

```text
neu_qctag_inp_ep_cse/
├── README.md
├── winning-5x.sql
├── winning-60.sql
├── winning-60__emr-a-3x.sql
├── emr-a-3x__medical-records-b-4x__rehab-c-2x.sql
└── emr-a-5x__medical-records-b-4x__rehab-c-2x.sql
```

后三份仅为第三方组合命名示例，不代表已存在、已实现或已验证。规则：

| 类型 | 语义 |
| --- | --- |
| winning-5x / winning-60 | 公司级标准组合 |
| winning-60__emr-a-3x | 在 60 组合基础上替换 EMR 适配条件 |
| emr-a-3x__medical-records-b-4x__rehab-c-2x | 多厂商组合的显著依赖差异 |

`__` 分隔业务系统条件；`-` 连接系统、厂商/产品兼容族，产品有歧义时补充名称。多条件使用稳定系统标识顺序（例如按系统标识排序），使用 03-sources 受控分类及其短名对应关系。上例 rehab 是 rehabilitation 的示意短名。不得以简写制造歧义；完整依赖的权威说明就近放 SQL 头部或 Task README，不强制把所有系统和小版本编码进文件名。路径应可在 Windows 下正常使用；过长时用有业务语义且唯一的短名并记录完整适用条件，不退化为无语义编号。

若两份 SQL 使用相同厂商但不同小版本，先比较实际表、字段、编码、有效记录、关联、增量及模型契约。兼容时扩展已有实现的验证范围；只有不兼容且需长期并行维护时才另存具有真实差异标识的 SQL。现场未使用的系统变更不构成新实现。不同 SQL 方言、目标模型版本或业务口径确有差异时明确说明，不把业务语义差异伪装为厂商适配。

## 7. 工程资产契约与依赖

### 7.1 作业、SQL、模型依赖及唯一维护入口

| 资产 | 职责 |
| --- | --- |
| Native Job / Task DTO JSON | 工程配置源码。JobDetail 组织 Job 与 Task，具体类型 Task DTO 承载加工配置，按实际需求保存 ScheduleJobDto 及参数 |
| 独立 SQL | SQL 型 Task 日常研发及横向 Review 的唯一文本维护入口；保留完整脚本、变量和执行顺序 |
| 现有原始 XLSX / Model-oriented JSON | 保留历史发版、对照及追溯依据；Excel 仍是已知原生交付格式，不作为每次研发 Build 的必选产物 |
| table-dependencies.md | 实际读写表、schema、对应 Task/Node、临时表排除、模型引用、待核实事项 |
| README.md 或 SQL 文件头 | 实现适用条件、来源与验证依据；引用而非重复维护已有事实 |

研发按 Job / Task 粒度组织工程源码，Node 是精确编辑粒度，不另拆成独立配置文件。配置型 Task（Configuration First）以 Native DTO JSON 为维护入口；SQL 型 Task（SQL First）以独立 SQL 为逻辑维护入口，DTO 中对应脚本由实际应用及回读同步。Job 内必要 Task 摘要用于组织关系，完整 Task 逻辑只在对应 Task 文件维护。原生对象、落盘结构、字段保留及语义差异比较以 [DF 配置存储规范](../../08-knowledge/df/configuration-schema.md) 为准。

仅调整资产组织时，保持原始 SQL 字节、Excel/JSON 原件、Job/Task/Node ID、变量、依赖及执行顺序不变。迁移前后核对覆盖、引用及实际配置语义；不因格式迁移改业务逻辑。按 Job、Task ID 和实际脚本 Node 映射独立 SQL；同一 Task 多 Node 时分别维护并保留顺序。已有依赖清单优先就近更新，不新增重复的 manifest、mapping.yaml 或 lineage Registry。物理模型提取、未知字段与冲突处理统一按 [11](11-source-system-knowledge.md#表级模型资产)。

DF 原生 API 是 Agent 研发入口；更新已有对象先读取最新完整 DTO、核对固定 Git 基线与并发差异、仅应用本次变更，保存后回读核对。经过必要测试后 Build 回读实际 Job / 受影响 Task 及必要依赖，同步 Native DTO、独立 SQL 和受影响知识。配置与被测对象一致且测试证据适用才可 Review / Commit；允许明确验证的服务端生成字段差异，不将失败、未验证快照混入正式交付基线。现有作业可直接开展研发，不要求先完成跨环境恢复。

Build 形成经过测试的工程源码版本；Package 基于固定 Git 版本按交付范围生成部署对象或原生 Excel，Deploy 负责目标环境适配与独立验证，见 [06](06-implementation-delivery.md#3-标准版本发布)。不将完整 UpgradeJobDto 作为日常维护源码，不强制每次 Build 导出 Excel 或生成部署包，不假定从源码直接生成 UpgradeJobDto 已经验证。BI 按已验证的原生导出或配置查询能力形成必要资产。

### 7.2 实现适用条件与知识复用

每个实际并行实现要能够从本目录定位以下最小事实，内容已在 SQL 头部表达时 README 仅引用：

| 内容 | 说明 |
| --- | --- |
| 业务目标 | 专题、Task、目标标签表及对应已审批指标/标签引用 |
| 来源 | 原始 Job、Task/Node、导出快照、必要的 Git Commit |
| 实际系统依赖 | System、Vendor、Product、Compatibility Family、具体已知版本和 03-sources 引用；未知标记待核实 |
| 物理依赖 | 实际 ODS/HDW/其他 schema.table、源表字段与语义、目标模型契约及粒度/主键 |
| 兼容条件 | 有效状态、编码、跨系统关联及基数、增量/删除处理、数据库方言、变量和必要平台能力 |
| 证据与限制 | 已观察、已验证、待核实、已知不兼容范围；业务和技术验证依据 |

#### 7.2.1 Job / Task 业务系统依赖清单

为支持最小改动量选型，每个实际需要比较的 Task 实现应可定位其真正依赖的业务系统及适用条件，采用就近 Markdown 表格（Task README 或 SQL 文件头已有事实时直接引用，不重复建文件）。Job 级依赖是所用 Task 与 Job 自身依赖的汇总，不重复维护另一份系统事实；原生配置和 table-dependencies.md 仍承担物理依赖记录。

| 字段 | 含义 |
| --- | --- |
| system | 03-sources 医院系统字典的受控代码；未知归属标记待核实 |
| vendor / product / compatibility_family / version | 已观察或已确认的实现适用条件及版本范围；未知不可猜测 |
| physical_dependency / knowledge_ref | 实际读取的表、字段、源模型或上游映射引用 |
| condition | 必需/条件依赖及实际触发范围，关键语义、关联和增量要求按已有资产引用 |
| evidence / status | SQL、Job 配置、实际元数据或验证证据及核实状态 |

SQL 读取 ODS/HDW 不等于直接依赖某业务系统；须沿已知映射核实必要的间接来源，无法判断时保留未知。实际依赖或兼容条件缺少源知识时，按 [11 Source Discovery](11-source-system-knowledge.md#源系统探索source-discovery) 从获准数据源补充证据，再维护对应 Task 的依赖及适用条件，不猜测或无差别扫描。只有已核实不依赖才标为不适用，未登记不代表无依赖。对比现场清单时仅检查实际相关的依赖及传递影响，不能仅凭组合名、表名前缀或 SQL 静态观察认定兼容。初期随真实选型任务补充，不批量推断所有已有作业的厂商版本。

同一兼容族的产品知识在 03-sources 维护一次，具体 Task 只记录其真正依赖的条件。跨系统且能跨 Job 复用的关联、增量方法放 08-knowledge/technical/etl/；当前 SQL 特有逻辑留在 SQL；现场专有配置不进入共享资产。

资产支持以下四个复用粒度，现场选型由 [06](06-implementation-delivery.md) 维护；不要求必须有现成完整 SQL：

1. 完整 Job 复用：全部实际依赖、契约、配置兼容。不同基线 Task 可在依赖及目标契约兼容时组合，但必须验证完整 Job 的配置、Task 依赖、模型、增量及业务结果；各 Task 单独通过不等于整 Job 通过。
2. Task / SQL 复用：保留未受影响的逻辑，仅适配变化部分。
3. 源系统知识复用：已知表、业务语义、编码、数据获取、跨系统关联及兼容差异。
4. 业务与模型知识复用：在新组合中基于统一业务定义及目标模型重新实现。

现有 60 的 neu_qctag_inp_ci.sql 约 1,913 行，存在 main 增量、base/diag、order、emr/chart、ct/lab/evt、fu、final 等逻辑块；源系统变化需同时检查 main、关联、增量及受影响下游，不只替换字段。保持完整 ExecuteScript SQL，逻辑模块化即可；出现真实重复开发或一致性问题才提取公共数据能力，优先复用已有 HDW/ODS。不预建抽象层、SQL 拼装器或公共片段库。

## 8. 工程交付与验收

| 契约 | 本流程的必要检查 |
| --- | --- |
| Entry Gate | 任务明确、正式业务依据及必要审批有效；源模型缺失可进入探索，运行前环境、实际数据源、工具、权限可用 |
| Execution Boundary | 遵守 [05 角色与协作](05-roles-and-collaboration.md) 的专业职责及原生权限，不擅自改变业务定义、虚构源模型或越权生产写入 |
| 研发交付检查 | 必要源字段、语义及映射有可信依据；实际调试、自测、回归及资产同步满足要求，新增可复用源知识已归档或纳入本次提交，已知限制明确 |
| Exit Gate | 研发交付检查通过，Commit & Push 成功且远程可追溯，TFS 能引用交付物和证据 |

研发交付检查在提交前进行，Exit Gate 在远程版本核实后完成，避免循环条件。沿用通用门禁，不新增固定人工审批。测试证据关联实际环境/对象、被测配置版本或可核实引用、范围、数据水位、结果及限制；Review 核实实际 Diff、脚本与导出配置、节点及依赖完整性，发现配置漂移或缺失时按影响复验。

自测按实际受影响范围覆盖源字段及业务含义、类型、有效记录、空值和异常值、重复、关联键及基数、编码、时间边界、增量、删除重算、目标粒度及主键、DF 配置和调度、目标表及下游指标一致性。缺失数据不可静默当作否值或降低业务标准。资产完整性及 Build 依据第 7 节。不以 SQL 语法、DF 成功日志或同源待测逻辑作为业务正确性的唯一证据。

研发交付不等于正式发布或现场验收；独立业务验证及发布按 [06](06-implementation-delivery.md) 执行，专业职责和验收边界按 [05](05-roles-and-collaboration.md)。

交接依 [05](05-roles-and-collaboration.md)，通过 TFS 引用已确认输入、交付 Commit、资产路径、适用条件、证据及限制。不新增强制 handoff 文件。发现通用缺陷回到研发，按影响范围复验；未变化的业务审批不重复。

对同一业务目标的不同实现横向 Review，核实是否实现同一已审批语义。

真实案例：Winning 5X 与 60 的 neu_qctag_inp_ep_cse.sql 中，EP_WCA_FLAG、EP_WCA_PREG_FLAG 的年龄锚点、月经史、宣教数据来源存在静态观察差异。政策要求的月经周期正常、年度至少一次咨询、患者或照料者、人数统计仍需结合已审批业务口径和 BI 验证。详见 [09 指标解析](09-indicator-knowledge-and-analysis.md#6-实际案例育龄期女性癫痫患者妊娠宣教执行率)；本设计不修订业务口径、不判定最终指标错误。

## 9. Agent 与研发效能

Data Engineer Human / Agent 按 [05 专业职责](05-roles-and-collaboration.md#23-数据开发data-engineer) 执行本设计的研发场景，使用获准原生工具取得反馈；专业职责不在此重新定义。

```mermaid
flowchart TD
  T["TFS Task"] --> A["Data Engineer · Human / Agent"]
  K["Haven Knowledge"] --> A
  S["Skill · 专业方法"] --> A
  A --> M["原生 Tool / MCP"]
  F["Environment Profile"] --> M
  M --> D["DF / BI / DB / Git"]
  D --> A
  A --> O["交付资产及验证证据"]
```

先通过真实任务核实工具能力及重复工作，再按需沉淀 Skill 至 09-agent-assets；环境选择、调试及数据诊断等已有方法按需共享，不按步骤拆分 Agent，不重复 MCP 封装。平台专有知识归 08-knowledge 对应产品。

### 9.1 研发效能度量

先基于真实、同类任务在 TFS/现有执行日志记录基线及结果，不新增度量平台或预设效率提升比例。优先观察修改到测试反馈的实际耗时、Task 研发总耗时、人工操作及介入耗时；按真实任务扩展首次测试通过率、错误诊断与修复耗时、Build/交付耗时、BI 端到端验证耗时。区分执行等待、人工投入、返工和阻塞，核对任务范围及复杂度；不以工具调用次数代表价值。实施效能仍按 06 评估。

## 10. 最小实践与验证

沿用 [12](12-policy-indicator-lifecycle.md) 的神经系统专业案例，选择已确认业务输入及真实 Job/Task，核实模型、SQL、配置、DEV/UAT 调试、自测及远程交付路径。首个实践选择真实 Job/Task 或有明确业务依据的最小 SQL 变更，实际读回并应用、测试、取得错误或结果反馈、必要修复、导出与一致性校验；涉及 BI 时核实真实 BI 查询。若审批、连接或工具尚未具备，明确阻塞。

通过标准：能从 TFS 和固定 Git 版本恢复任务、复用已有资产、取得真实调试及必要测试结果、同步并提交实际变更，再由实施验证取得独立业务证据。研发效能按第 9 节观察。

当前状态：Native API First + Native DTO First 为目标研发路线；原生 API 查询及原值保存已有实测，API 业务修改、运行验数、Build 和跨环境部署仍须按案例验证。

讨论原文：[30 · 数据开发与实施验证核心流程](../discussions/transcripts/30-2026-12-03-data-development-and-implementation-validation.html)。

资产目录迁移记录及验收依据见 [固定历史设计](https://github.com/lilei921/winning-dps-haven/blob/fdcd9384b19d1235afaab918b58f6b8943af6537/00-docs/design/09-etl-assets-and-directory-design.md#7-迁移计划与验收)。目录整理不代表实际 DF 部署、数据正确性或业务验收通过。门诊专项与门诊管理专业 Winning 60 的 outp_qctag_enc 写入同名目标而脚本不同，保留真实归属，待核实模型、语义、增量与调度冲突风险。

讨论依据：[38 · 平台能力整合与研发工程反馈](../discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.html)。

## 11. 讨论依据

[12 DF 作业、来源适配与调度目录](../discussions/12-2026-12-01-df-jobs-and-schedules.md) · [19 DF 作业模型化 JSON](../discussions/19-2026-12-01-df-model-oriented-json.md) · [20 源系统与数据仓库模型资产](../discussions/20-2026-12-01-source-and-warehouse-model-assets.md) · [21 多源系统适配](../discussions/transcripts/21-2026-12-02-specialty-qc-multi-system-adaptation.html) · [22 语义路径与兼容性](../discussions/transcripts/22-2026-12-02-semantic-path-and-source-compatibility.html)。历史讨论用于追溯，当前规范以正式设计及实际工程知识为准。

[34 · ETL 业务领域优先目录规划](../discussions/transcripts/34-2026-12-04-etl-business-domain-directory.html)。
