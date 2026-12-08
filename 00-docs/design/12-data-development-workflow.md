# 12 数据开发工作流程

## 1. 定位与适用范围

数据开发（Data Development）是 Haven 的核心工程子流程之一，将已确认的业务定义转化为可执行、可验证、可复用的模型、SQL、ETL 和按需 BI 工程资产。适用于新增指标、模型扩展、作业开发、技术缺陷修复及优化。具有正式业务依据的工程任务可直接进入；已有资产满足需求时复用，不重复研发。

本文件维护研发执行路径及阶段交付。通用角色、职责、权限、审批和门禁由 [03](03-roles-and-collaboration.md) 维护；源系统知识见 [05](05-source-system-knowledge.md)，ETL 资产组织及唯一维护入口见 [09](09-etl-assets-and-directory-design.md)，业务输入见 [11](11-policy-indicator-lifecycle.md)，现场选型、独立数据验证与交付见 [13](13-implementation-validation-workflow.md)。不重新定义上述规则。

## 2. 工作流程

```mermaid
flowchart TD
  T["TFS · 研发任务 / 已确认业务依据"] --> E{"Entry Gate"}
  E -->|满足| A["理解指标 / 检索资产 / 影响分析"]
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
  J --> B["BI 技术口径 / 画布（按需）"]
  B --> V["实际调试 / 开发自测"]
  F["获准环境 · DEV / UAT 等"] -.-> V
  V --> Q{"自测通过？"}
  Q -->|否| D["定位并修复"]
  D --> A
  Q -->|是| K["同步 SQL / 导出配置 / Review"]
  K --> G{"研发交付检查"}
  G -->|失败或缺失| D
  G -->|满足| C["Git Commit & Push"]
  C --> H["核实远程版本 / 更新 TFS 交付引用"]
  H --> I["实施验证（按实际交付目标）"]
  H --> R
  classDef gate fill:#fff4df,stroke:#d97706,color:#78350f
  class E,SM,SQ,M,Q,G gate
```

图为典型路径，不是固定串行状态机。模型、ETL、BI 按实际缺口跳过、复用或并行，实际依赖决定先后。首次查询、配置或调试实际环境前先选择 Environment Profile，核实连接身份及权限；离线设计不代表实际运行通过。

Source Discovery 与 Target Model 设计可按实际依赖并行，最终确认源目标映射可行性。源知识充分时复用并核实必要差异；不足时按 [05](05-source-system-knowledge.md#源系统探索source-discovery) 从获准数据源探索，不要求已有完整 Source Model。目标模型设计仍是对应专业责任；数据开发人员或 Agent 可在明确职责与授权下兼任。指标语义问题反馈产品，模型不足反馈模型设计，平台能力不足反馈工具研发。不得将缺少数据或不明确的业务规则自行转化为默认值。

## 3. 输入与交付物

政策变更以已确认条款及共享规则为输入，沿指标专题、复合/派生编码、标签及模型契约识别实际影响；未变且经核实适用的定义和工程实现直接复用。指标专题可独立交付，跨专题共享依赖纳入同一影响与验证范围。业务确认按设计 07、08、10、11，不以目录路径替代依赖或审批。

| 类型 | 内容 | 权威来源 / 归属 |
| --- | --- | --- |
| 输入 | 任务、范围、责任、必要审批和验收条件 | TFS |
| 输入 | 已确认指标、标签、统计粒度、数据需求及政策依据（按需） | 01-policies / 02-indicators 固定版本 |
| 输入 | 实际系统、厂商、产品版本及获准 Data Source 引用（按任务需要） | Site Context / 通用 Environment Profile / 实际源端 |
| 输入（可选） | 已有 Source Model、业务语义、编码及取数知识 | 03-sources |
| 输入（可选） | 现有 Target Model（ODS、HDW、ODR）和工程实现 | 04-models / 05-etl / 06-bi |
| 输入 | DF、BI、SQL 研发知识、工具及环境引用 | 08-knowledge / 09-agent-assets / 10-config/env |
| 输出 | 经确认的模型增量 | 04-models |
| 输出 | SQL、源目标映射、完整 Job 配置及必要调度 | 05-etl |
| 输出 | BI 技术口径、画布等实际变更（按需） | 06-bi |
| 输出（按需） | 新增或完善 Source Model、语义、取数知识及证据 | 03-sources / 08-knowledge |
| 输出 | 远程可追溯 Commit、调试自测证据、适用条件及限制 | Git / TFS / 实际运行环境 |

不要求每项输入或输出均产生文件，按任务引用已有资产、版本及证据；Git 不保存患者明细、凭据或运行状态。

## 4. 执行步骤与必要验收

| 步骤 | 核心工作 | 必要产物 / 通过条件 |
| --- | --- | --- |
| 1. 需求理解 | 阅读指标解析、标签、时间、计数单位、数据需求 | 正式业务依据和必要审批可追溯；无关键业务歧义 |
| 2. 检索与影响分析 | 查找已有模型、SQL、Job、Task、BI、源知识 | 明确复用、缺口及受影响依赖 |
| 3a. Source Discovery（按需） | 复用已有源知识；缺失时通过获准数据源探索表字段、语义、关联和取数方法 | 必要取数条件有可信依据；新增可复用源知识按 05 沉淀 |
| 3b. Target Model 设计 | 复用或设计粒度、字段、主键、类型、关联、目标契约 | 对应专业责任人确认必要变更，源目标映射可行 |
| 4. SQL 研发 | 抽取、关联、转换、标签计算、增量加工 | 源字段真实可用、逻辑符合业务定义和目标模型 |
| 5. ETL 配置 | 按 Job 边界配置 Task、变量、依赖、增量、调度 | 配置完整，不假设未经验证的导入能力 |
| 6. BI 配置（按需） | 技术口径、分子分母、过滤、聚合、画布绑定 | 与业务定义、模型一致 |
| 7. 调试与开发自测 | 在获准环境执行受影响 SQL、ETL、BI，验证数据及边界 | 真实运行证据、预期实际对照、必要回归 |
| 8. 资产同步与 Review | 同步独立 SQL 与实际配置，导出并比较 | 脚本和配置一致，变更范围、限制可追溯 |
| 9. 提交推送 | 按约定直接 Commit & Push，核实远程版本 | TFS 引用 Commit、路径、证据、适用范围和限制 |

Human 优先利用 DF GUI，Agent 优先使用已核实的原生 API / MCP；SQL 与配置同步遵循 [09](09-etl-assets-and-directory-design.md#4-作业sql模型依赖及唯一维护入口)。运行结果未知先核实实际状态，再安全重试。缺少环境、权限、真实字段或必要证据时，按 03 记录 BLOCKED，不虚构结果。

## 研发工程反馈循环

宏观研发流程描述业务任务的交接与交付，以下循环描述一次任务内部可反复执行的研发机制。数据开发 Human / Agent 使用软件工程中的 Edit、Compile / Validate、Test、Build、Review 等概念，使每次修改得到真实平台反馈；不建设独立编译器、构建引擎、状态机或强制所有任务经过全部环节。工具能力及整合由 [04](04-platform-capabilities.md) 维护，ETL 资产契约由 [09](09-etl-assets-and-directory-design.md) 维护。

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
 G -->|PASS| K["Build · 原生导出 / 转换 / 同步已测试配置"]
 K --> R{"Review · Diff / 配置一致性 / 测试证据"}
 R -->|失败或不一致| D
 R -->|通过| P["Commit & Push / TFS 交付引用"]
 P --> O["按实际交付目标实施验证 / 必要授权发布与回流"]
```

| 软件工程抽象 | 数据研发动作与证据 |
| --- | --- |
| Context | 获取 TFS 范围、已确认业务定义、模型/工程基线、适用环境及权限；按需调用图谱、WxP、DF、BI、DB |
| Edit | 在获准范围修改实际 SQL、模型、Job / Task / Node 或 BI 配置 |
| Compile / Validate | 复用已有 SQL/配置校验，核对语法、表字段、类型、关联、映射、参数及依赖；未提供独立校验能力时以实际原生测试补证，不假定存在编译接口 |
| Unit Test | SQL 或实际 Task 的必要独立执行、返回状态、日志和结果核对 |
| Integration Test | 按影响范围验证完整 Job、上下游依赖、目标模型、增量/去重及数据结果 |
| End-to-End Test | 涉及 BI 时使用 BI 原生实际计算、聚合/明细、筛选、画布/组件查询与验证 |
| Build | 必要测试通过后从实际已测试配置原生导出，转换、同步对应 SQL/配置/模型依赖；不构建另一套配置语言 |
| Review | 对比 Git Diff、实际配置、测试覆盖范围和证据引用；变更或漂移须重新核实并按影响复验 |
| Commit & Push | 远程固定资产版本和 TFS 交付引用；Release / Deploy 与独立验证按 06、13 进行 |

### SQL 型 ETL 与 DF 原生调试

```mermaid
flowchart LR
 S["固定 SQL / Job 基线"] --> E["修改 SQL"]
 E --> A["DF MCP / API / GUI<br/>应用到实际 Task / Node"]
 A --> T["原生校验、测试<br/>状态 / 日志 / 结果"]
 T --> Q{"通过？"}
 Q -->|失败：诊断| E
 Q -->|通过| X["必要集成测试"]
 X --> B["Build · 导出完整实际 Job<br/>Excel / JSON / SQL 同步"]
 B --> R["Review / Commit"]
```

优先定位真实环境、机构、Job / Task / Node，应用最小变更，读取实际保存配置，运行必要测试。SQL 文本和 DF 配置须保持一致；不每次编辑都生成全量 JSON 或导入整 Job。非 SQL Task 直接修改原生配置。完整 Job、上下游及增量测试按实际依赖及变更范围决定；多个 Task 单独通过不等同于完整 Job 通过。已有 df-job-auto-config / df-job-export Skill 提供方法，具体操作、参数和格式引用现行产品知识，不在此重写。

| 实际反馈 | 诊断与迭代方向 |
| --- | --- |
| SQL 语法 / 不存在的字段 | 核对原生错误、元数据、环境及源模型，修复实际脚本 |
| 类型 / 主键 / 数据量异常 | 核对模型契约、映射、关联基数、粒度、去重、过滤及增量 |
| 性能或执行超时 | 先核实实际执行状态；在获准范围分析执行计划及必要 SQL 优化 |
| BI 结果偏差 | 对齐版本、参数、水位、范围与粒度，定位 BI / ETL / 模型或业务定义差异 |
| 业务语义、环境权限或必要证据缺失 | BLOCKED，反馈实际责任人，不降低业务口径或越权运行 |

技术修复可在授权内迭代，运行结果未知先查询状态，不盲目重复写入、回填或调度。未确认原因、所需权限不足或无法取得必要证据时停止受影响范围，独立无阻塞任务可继续。修复后复验实际影响范围，不重复无关测试。

### BI 原生研发反馈

```mermaid
flowchart LR
 D["已确认指标 / 模型 / ETL 结果"] --> E["修改 BI 数据集、技术口径或画布配置"]
 E --> A["BI 原生 API / MCP / GUI 应用与计算"]
 A --> Q["原生查询 · 聚合 / 明细 / 筛选 / 展示"]
 Q --> G{"实际结果与预期一致？"}
 G -->|FAIL · 诊断对应边界| E
 G -->|PASS| B["Build · 实际配置导出 / Review / Commit"]
```

在获准环境使用原生接口或 GUI 查询实际配置、指标计算、必要分子分母及明细、筛选/期间、画布组件结果；对齐统计粒度、水位、参数及业务预期。直接数据库 SQL 是有用的独立参照或诊断工具，不能代替实际 BI 查询；若无实际查询/展示证据，不能宣称对应验证通过。BI 或上游缺陷按实际根因反馈并复验。目标原生能力及可用性见 04；不能假定现有 BI 已支持所需全部 API、MCP 或配置往返。无可靠原生导出时记录真实阻塞，不编造完整快照。

### Build、研发交付与独立验证

Build 的最小成果是必要测试通过、与实际被测配置一致且可追溯的工程资产及证据。DF 依据 09 的原生 Excel / JSON / SQL 契约；BI 按已验证的实际原生导出或查询配置能力形成必要资产。测试记录对应环境/对象、配置版本或可核实引用、范围、数据水位、结果和限制；发现配置变化或导出不一致时按影响复验。通过 Review 后固定 Git Commit 并关联 TFS；不把本地或远程 Commit 当成实际部署成功。

研发自测与 13 的独立业务验证不相互替代，允许复用已有可靠证据，业务定义与必要 Human 审批仍由 03/11 维护。

### 研发效能度量

先基于真实、同类任务在 TFS/现有执行日志记录基线及结果，不新增度量平台或预设效率提升比例。优先观察修改到测试反馈的实际耗时、Task 研发总耗时、人工操作及介入耗时；按真实任务扩展首次测试通过率、错误诊断与修复耗时、Build/交付耗时、BI 端到端验证耗时。区分执行等待、人工投入、返工和阻塞，核对任务范围及复杂度；不以工具调用次数代表价值。实施效能仍按 13 评估。

首个实践沿用神经系统专业真实 Job/Task 或有明确业务依据的最小 SQL 变更：实际读回并应用、测试、取得错误/结果反馈、必要修复、导出与一致性校验；涉及 BI 时验证真实 BI 查询。只在获准 DEV/UAT 环境执行，当前仅为设计，完整循环及效能数据尚待实证。讨论依据：[38](../discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.html)。

## 5. 门禁、自测及交接

| 契约 | 本流程的必要检查 |
| --- | --- |
| Entry Gate | 任务明确、正式业务依据及必要审批有效；源模型缺失可进入探索，运行前环境、实际数据源、工具、权限可用 |
| Execution Boundary | 遵守 03 专业职责及原生权限，不擅自改变指标定义、虚构源模型或越权生产写入 |
| 研发交付检查 | 必要源字段、语义及映射有可信依据；实际调试、自测、回归及资产同步满足要求，新增可复用源知识已归档或纳入本次提交，已知限制明确 |
| Exit Gate | 研发交付检查通过，Commit & Push 成功且远程可追溯，TFS 能引用交付物和证据 |

研发交付检查在提交前进行，Exit Gate 在远程版本核实后完成，避免循环条件。沿用通用门禁，不新增固定人工审批。

自测覆盖受影响范围的字段、类型、空值、重复、关联基数、编码、时间边界、增量、删除重算、目标粒度和下游回归；按 [09](09-etl-assets-and-directory-design.md) 和实际风险确定范围。不以 SQL 语法、DF 成功日志或同源待测逻辑作为业务正确性的唯一证据。

研发交付不等于正式发布或现场验收。实施验证职责不可省略，研发人员可兼任，在 DEV/UAT 或实际交付环境依据 [13](13-implementation-validation-workflow.md) 取得独立业务证据。若本任务需完整业务验收，必须通过该验证才可完成对应验收。

交接依 [03](03-roles-and-collaboration.md)，通过 TFS 引用已确认输入、交付 Commit、资产路径、适用条件、证据及限制。不新增强制 handoff 文件。发现通用缺陷回到研发，按影响范围复验；未变化的业务审批不重复。

## 6. Agent 与能力落地

Data Engineer Agent 是候选专业执行者，覆盖指标理解、资产检索、模型分析（按授权）、SQL 研发、作业配置、调试、自测及提交。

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

| 候选能力（非独立 Skill 清单） | Data Engineer | Implementation Agent |
| --- | --- | --- |
| indicator-understanding / source-system-analysis（含按需 Source Discovery，见 05） | 是 | 是 |
| model-design / sql-development | 是 | 按需 |
| etl-development / asset-selection / environment-selection | 是 | 是 |
| data-verification / data-diagnosis / asset-feedback | 是 | 是 |
| verification-table | 按需 | 是 |

先通过真实任务核实工具能力和重复工作，再按需沉淀 Skill 至 09-agent-assets；平台专有知识仍归 08-knowledge/df、bi。共享环境选择、调试、数据验证等方法，不按操作步骤拆分 Agent，不引入额外编排器或重复 MCP 封装。

## 7. 最小落地与验收

沿用 [11](11-policy-indicator-lifecycle.md) 的神经系统专业案例，选择已确认业务输入及真实 Job/Task，核实模型、SQL、配置、DEV/UAT 调试、自测及远程交付路径。若审批、连接或工具尚未具备，明确阻塞。

通过标准：能从 TFS 和固定 Git 版本恢复任务、复用已有资产、取得真实调试及必要测试结果、同步并提交实际变更，再由实施验证取得独立业务证据。初期观察模型及 Task 复用率、研发周期、自测结果，不新增指标采集平台。

当前状态：流程设计基线；实际 Agent、Skill、工具权限、MCP 能力及真实数据验证尚需按案例核实。

讨论原文：[30 · 数据开发与实施验证核心流程](../discussions/transcripts/30-2026-12-03-data-development-and-implementation-validation.html)。
