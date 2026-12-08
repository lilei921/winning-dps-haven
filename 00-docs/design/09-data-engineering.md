# 09 数据研发工程化设计

## 1. 定位与目标

数据研发工程化（Data Engineering）将已确认的业务定义转化为可执行、可验证、可复用的模型、SQL、ETL 和 BI 工程资产，适用于新增指标、模型扩展、作业开发、缺陷修复及优化。已有资产满足需求时直接复用，不重复研发。以真实平台反馈驱动迭代，形成 Edit / Validate / Test / Build / Review / Commit 的最小工程闭环。

05-etl 管理真实数据加工实现：DF Job、Task、Node、映射、SQL、原生配置快照与调度。业务定义归 02-indicators；源系统身份、兼容族、模型及取数知识归 03-sources；独立 ODS、HDW、ODR 的模型契约归 04-models；DF 产品元数据、API、MCP 归 08-knowledge/df。ETL 目录不重复维护这些知识，以引用连接。

设计目标是让 Human 和 Agent 按业务目标找到现有实现、比较差异、选择最小改动基线，并将现场成果回流可复用知识。遵循 [01 设计原则](01-design-principles.md) 的 Semantic Path、Business First、Context Locality、Compatibility First / Equal Implementation、Flat First、KISS/YAGNI。路径包含语义，不承担全部适用条件。Job 是原生配置与交付边界，Task 是差异研发和实现复用边界，二者不能混同。现阶段不增加 SQL 生成框架、继承引擎、Registry、CLI 或强制元数据 Schema。

通用职责、审批、门禁由 [03](03-roles-and-collaboration.md) 维护，原生产品能力由 [04](04-platform-capabilities.md) 维护，业务输入由 [11](11-policy-indicator-lifecycle.md) 维护；正式发布、现场选型、独立业务验证和回流由 [06 实施验证与持续复用](06-implementation-and-reuse.md) 维护。

## 2. 总体研发架构

工程资产是研发对象，研发流程是改变并验证资产的方法。Haven 提供固定版本的业务、模型及工程 Context，Human / Agent 使用获准 DF、BI、DB 和 Git 原生能力取得真实执行反馈，形成可复现交付。模型契约由 [05](05-source-system-knowledge.md#表级模型资产) 及 04-models 维护，源系统知识归 03-sources，BI 技术口径和画布归 06-bi，ETL 资产规则在本文维护。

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

## 3. 工程资产体系与 ETL 目录

### 3.1 整体目录

按加工目的区分基础及共享数据加工与业务专用加工。基础数据按数据体系组织，业务专用加工按业务领域组织；模型归属、业务归属与 Job / Task 实现是独立维度，不强制镜像目录。以下为已确认的目标结构；现有质量指标资产已按此结构归集，尚无资产的领域不预建目录。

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
│   ├── README.md
│   ├── ods/
│   ├── resource-operation/    # 按实际资产建立
│   ├── service-quality-safety/ # 按实际资产建立
│   ├── hospital-assessment/   # 仅评审专用加工（如确有需要）
│   ├── specialty-qc/
│   ├── medical-technology/
│   ├── single-disease/
│   ├── core-systems/
│   └── hospital-management/
├── operations/
├── performance-assessment/
└── schedules/
```

| 路径 | 数据路径与资产 |
| --- | --- |
| hdw/ | 基础数据集成：业务系统 → HDW，或湖 → HDW；四种既有公版集成类别与非公版；按实际 Job 归档 |
| odr/dws/、odr/ads/ | HDW 及真实依赖 → 通用或跨业务板块共享 ODR 加工；只维护一份 |
| quality-indicators/ods/ | 质量指标共用源数据准备：业务系统 → 独立标签前置 ODS；保留原生同步 Job 或实际导出批次 |
| quality-indicators/<业务领域>/<专题>/ | 质量指标专用加工，包括标签前置、DWS、ADS 等实际实现；按稳定业务专题组织 |
| operations/ | 运营决策专用加工 |
| performance-assessment/ | 公立医院绩效考核专用加工 |
| schedules/ | 独立或跨 Job / 领域的 DF 调度定义，引用实际 Job |

#### 3.1.1 归属与业务链路

按作业为何存在、所服务的稳定业务目标决定归属，不因目标表写入 HDW 或 ODR 就归入同名 ETL 目录。患者、就诊、医嘱等基础集成仍归 hdw；通用住院就诊宽表等共享加工归 odr；神经系统质控专用 ADS 归 quality-indicators/specialty-qc/神经系统专业/；运营成本分析专用 ADS 和国考专用 ADS 分别归 operations 与 performance-assessment。共享加工只维护一次，下游引用；真实跨板块复用后再评估提升为公共能力，不因潜在复用提前抽象。暂不增加 shared/ 包装层。

```mermaid
flowchart TD
  S["医院业务系统 / 数据湖"] --> H["HDW 基础集成"]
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

图表示加工职责与候选依赖，非固定执行顺序；标签前置可直接读取 HDW，也可按需要读取独立 ODS。04-models 仍按真实模型归属维护 ods_win60、hdw、odr；标签前置写入的 HDW 表仍属 HDW 模型，业务专用 ADS 仍属 ODR 模型，不因 ETL 目录迁移拆分或复制模型。01-policies、02-indicators、05-etl、06-bi 使用相同稳定业务语义导航，03-sources 和 04-models 通过引用提供源系统知识和模型契约；不强制各目录完全同构。

#### 3.1.2 质量指标业务域

quality-indicators 的业务分类与 02-indicators/quality-indicators 的七个业务知识领域保持语义协同；医院评审是跨领域应用入口。ETL 按实际加工契约组织，不强制镜像指标目录或预建空目录。共用标签前置 ODS 放在 quality-indicators/ods/，由各专题引用，不在每个专业重复同步；如果经核实变为跨板块通用同步再调整公共归属。标签前置是加工类型，不再是全局一级目录，也不强制在质量指标下建立统一 label-prep/ 包装层。

专题仅有一种实际加工资产时直接维护 Job、Task；出现多种成组加工资产且有组织收益时，再在专题内按 label-prep/、dws/、ads/ 等实际加工类型细分。业务板块 → 业务领域 → 业务专题 → 加工类型（按需）→ Task / Job / SQL。保留第 3 节 Task 优先方案及 Job 原生边界。未出现真实资产的领域或加工类型不预建空目录。

国家基线与地方 Overlay 的业务适用规则仍由设计 07、08 维护。完全沿用国家口径时复用 ETL；仅改变评价阈值通常不修改 ETL；仅修改 BI 统计范围且下游能满足时在 BI 配置处理；新增标签或真实计算语义差异按需增加 Task、扩展或维护并行实现。政策来源、业务语义差异与源系统兼容差异分别表达，不按国家/省份复制全套作业。

DIM 是模型类别，不自动建立 ETL 层；实际维表加工归真实 Job 所属场景。业务系统到湖的独立作业有实际资产且需要独立管理时再建立 lake/。不为了目录对称性创建空目录。HDW 的 5x、5x-winex、winex、upload、non-standard 是现有集成类别，不是专科质控系统兼容族，也不等同 03-sources 的单系统产品版本。当前 hdw/V6.0.2612/ 下还有真实的版本批次目录（公版、入湖、MSSQL），暂保留原件及原组织，先核实是否为发布快照、不同执行方言或可复用独立作业，再逐步归集；不按名称直接覆盖既有四类样例。

普通 Job 继续使用平级文件及按需子目录：

```text
hdw/winex/WiNEX-患者信息/
├── README.md
├── WiNEX-患者信息_20261201094934.xlsx
└── WiNEX-患者信息.json
```

原文件名、真实 Job 名称和 ID 保留，不以目录名修改 DF 配置。已有 SQL、映射及依赖说明按需就近保存。独立调度引用实际执行的 Job，按输入就绪和真实前驱组织，不预设所有任务必须经过 ODS 或 HDW。

### 3.2 专科质控：业务优先、Task 集中

#### 3.2.1 多源系统组合

Winning 5X、60 在专科质控中是公司级系统组合基线，涵盖多个业务系统；不是单个产品的版本号。一个 SQL 可以同时依赖病案、HIS、EMR、护理、康复、LIS、RIS、随访等多个系统及 ODS/HDW 表。不同厂商、产品版本、部署差异、关联和增量方式均可能导致实现不兼容。现场系统组合是实现的适用条件，而非知识库全局分类维度。

公版与第三方适配采用相同组织方式。禁止无语义的 variants/v001、v002 等独立变体分类。一个 Task 只在其实际依赖和目标契约不兼容且需要并行维护时新增实现；不为医院全部系统组合预建目录或复制 SQL。

#### 3.2.2 专题内部组织

简单专题仍可按单 Job 直接保存完整配置与 SQL；存在多个兼容实现且需要横向 Review 时，采用 **业务专题 → Task / 目标加工逻辑 → 系统组合 SQL**，同时保留原生 Job 配置的归档边界。

以仓库已有神经系统专业 5X、60 两份 Job、五个同名 SQL 为例，目标结构：

```text
05-etl/quality-indicators/specialty-qc/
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

专题 README 是导航：引用政策、已审批指标与目标模型，说明真实 Job、Task、并行实现和必要限制。jobs/ 按实际配置归档，保留原始 Excel（含时间戳）、模型化 JSON、Job 级依赖与 Task/Node 对应关系；同一组合有多个实际 Job 时按真实 Job 名增加必要层级，不合并配置。Task 目录只维护实际完整 SQL 及需要的适用说明。目标表能唯一标识加工逻辑时用表名；同表多 Task 或一个 Task 多目标时按真实稳定 Task 标识，保留执行顺序和节点对应关系，不为了一个表拆开原生 Job。

已有专科质控专题采用统一 Task 优先组织，即使当前只有一套实现，也只建立真实 Job 和 Task 目录，不预建空版本。门诊管理专业_5X 与 门诊管理_60 经 SQL 专业标识及三个同名写入目标核对后归入门诊管理专业；门诊专项和住院专项保留各自专题，不凭同名目标表合并实现。语义及模型兼容性仍需验证。

#### 3.2.3 系统组合命名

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



## 4. 作业、SQL、模型依赖及唯一维护入口

| 资产 | 职责 |
| --- | --- |
| 原始 XLSX | DF 导出证据，保留原件、真实 Job/Task/Node 与配置 |
| 模型化 JSON | 完整结构化配置快照，便于阅读与差异比较；不假定可直接导入 DF |
| 独立 SQL | SQL 型 Task 日常研发和横向 Review 的唯一文本维护入口；保留完整脚本、变量和执行顺序 |
| table-dependencies.md | 实际读写表、schema、对应 Task/Node、临时表排除、模型引用、待核实事项 |
| README.md 或 SQL 文件头 | 实现适用条件、来源与验证依据；引用而非重复维护已有事实 |

初次迁移仅移动原 SQL，保持字节内容；原 Excel 与 JSON 不裁剪。按 Job、Task ID 和实际脚本 Node（如 ExecuteScript）映射独立 SQL；同一 Task 多 Node 时分别维护并保存顺序。已有依赖清单优先就近更新链接，不新增重复的 manifest、mapping.yaml 或 lineage Registry。SQL 依赖清单记载配置观察事实，不等同经数据库核实的模型。物理模型提取、未知字段与冲突处理统一按 [05](05-source-system-knowledge.md#表级模型资产)。

原生 DF GUI/API/MCP 仍是运行和验证入口。SQL 与 JSON 中的脚本字段是不同用途的同一逻辑：独立 SQL 用于研发，Excel/JSON 记录实际导出时点；不得分别手改两个独立权威版本。离线修改 SQL 后，使用 DF 原生方式应用到对应节点并测试，重新导出完整配置，核对脚本一致及必要变量、节点、依赖、调度。DF 现场直接改动时先导出比较并 Review，合入独立 SQL 后同步对应快照。未同步或未验证时明确状态，不宣称已部署或发布；保留历史原始导出。DF 原生导入使用已验证的格式，不臆造 JSON 导入能力。

作业导出、模型化 JSON 格式、Excel 校验沿用 [DF 产品知识](../../08-knowledge/df/README.md)、[df-job-export Skill](../../09-agent-assets/skills/7-df-job-export/SKILL.md) 和实际 DF 能力；本方案不重新定义导出格式、强制配置编辑流程或重复技术规范。 

独立 SQL、原生实际配置及导出快照的一致性是 Build 的必要契约；非 SQL Task 直接维护原生映射、节点及配置。工程循环及各阶段实际操作统一见 [研发工程反馈循环](#7-研发工程反馈循环)。无法核实导出与被测配置一致时不宣称 Build 通过；不要求每次编辑都构建完整 JSON 或全量导入 Job。

## 5. 实现适用条件与知识复用

每个实际并行实现要能够从本目录定位以下最小事实，内容已在 SQL 头部表达时 README 仅引用：

| 内容 | 说明 |
| --- | --- |
| 业务目标 | 专题、Task、目标标签表及对应已审批指标/标签引用 |
| 来源 | 原始 Job、Task/Node、导出快照、必要的 Git Commit |
| 实际系统依赖 | System、Vendor、Product、Compatibility Family、具体已知版本和 03-sources 引用；未知标记待核实 |
| 物理依赖 | 实际 ODS/HDW/其他 schema.table、源表字段与语义、目标模型契约及粒度/主键 |
| 兼容条件 | 有效状态、编码、跨系统关联及基数、增量/删除处理、数据库方言、变量和必要平台能力 |
| 证据与限制 | 已观察、已验证、待核实、已知不兼容范围；业务和技术验证依据 |

### 5.1 Job / Task 业务系统依赖清单

为支持最小改动量选型，每个实际需要比较的 Task 实现应可定位其真正依赖的业务系统及适用条件，采用就近 Markdown 表格（Task README 或 SQL 文件头已有事实时直接引用，不重复建文件）。Job 级依赖是所用 Task 与 Job 自身依赖的汇总，不重复维护另一份系统事实；原生配置和 table-dependencies.md 仍承担物理依赖记录。

| 字段 | 含义 |
| --- | --- |
| system | 03-sources 医院系统字典的受控代码；未知归属标记待核实 |
| vendor / product / compatibility_family / version | 已观察或已确认的实现适用条件及版本范围；未知不可猜测 |
| physical_dependency / knowledge_ref | 实际读取的表、字段、源模型或上游映射引用 |
| condition | 必需/条件依赖及实际触发范围，关键语义、关联和增量要求按已有资产引用 |
| evidence / status | SQL、Job 配置、实际元数据或验证证据及核实状态 |

SQL 读取 ODS/HDW 不等于直接依赖某业务系统；须沿已知映射核实必要的间接来源，无法判断时保留未知。实际依赖或兼容条件缺少源知识时，按 [05 Source Discovery](05-source-system-knowledge.md#源系统探索source-discovery) 从获准数据源补充证据，再维护对应 Task 的依赖及适用条件，不猜测或无差别扫描。只有已核实不依赖才标为不适用，未登记不代表无依赖。对比现场清单时仅检查实际相关的依赖及传递影响，不能仅凭组合名、表名前缀或 SQL 静态观察认定兼容。初期随真实选型任务补充，不批量推断所有已有作业的厂商版本。

同一兼容族的产品知识在 03-sources 维护一次，具体 Task 只记录其真正依赖的条件。跨系统且能跨 Job 复用的关联、增量方法放 08-knowledge/technical/etl/；当前 SQL 特有逻辑留在 SQL；现场专有配置不进入共享资产。

四种复用按成本和证据选择，不要求必须有现成完整 SQL：

1. 完整 Job 复用：全部实际依赖、契约、配置兼容。
2. Task / SQL 复用：保留未受影响的逻辑，仅适配变化部分。
3. 源系统知识复用：已知表、业务语义、编码、数据获取、跨系统关联及兼容差异。
4. 业务与模型知识复用：在新组合中基于统一业务定义及目标模型重新实现。

现有 60 的 neu_qctag_inp_ci.sql 约 1,913 行，存在 main 增量、base/diag、order、emr/chart、ct/lab/evt、fu、final 等逻辑块；源系统变化需同时检查 main、关联、增量及受影响下游，不只替换字段。保持完整 ExecuteScript SQL，逻辑模块化即可；出现真实重复开发或一致性问题才提取公共数据能力，优先复用已有 HDW/ODS。不预建抽象层、SQL 拼装器或公共片段库。

## 6. 数据研发流程

### 6.1 工作流程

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

### 6.2 执行步骤与必要验收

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

Human 优先利用 DF GUI，Agent 优先使用已核实的原生 API / MCP；SQL 与配置同步遵循[工程资产契约](#4-作业sql模型依赖及唯一维护入口)。运行结果未知先核实实际状态，再安全重试。缺少环境、权限、真实字段或必要证据时，按 03 记录 BLOCKED，不虚构结果。



## 7. 研发工程反馈循环

宏观研发流程描述业务任务的交接与交付，以下循环描述一次任务内部可反复执行的研发机制。数据开发 Human / Agent 使用软件工程中的 Edit、Compile / Validate、Test、Build、Review 等概念，使每次修改得到真实平台反馈；不建设独立编译器、构建引擎、状态机或强制所有任务经过全部环节。工具能力及整合由 [04](04-platform-capabilities.md) 维护，ETL 资产契约见本文第 4、5 节。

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
| Commit & Push | 远程固定资产版本和 TFS 交付引用；Release / Deploy 与独立验证按 06 进行 |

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

Build 的最小成果是必要测试通过、与实际被测配置一致且可追溯的工程资产及证据。DF 依据本文第 4 节的原生 Excel / JSON / SQL 契约；BI 按已验证的实际原生导出或查询配置能力形成必要资产。测试记录对应环境/对象、配置版本或可核实引用、范围、数据水位、结果和限制；发现配置变化或导出不一致时按影响复验。通过 Review 后固定 Git Commit 并关联 TFS；不把本地或远程 Commit 当成实际部署成功。

研发自测与 06 的独立业务验证不相互替代，允许复用已有可靠证据，业务定义与必要 Human 审批仍由 03/11 维护。

### 研发效能度量

先基于真实、同类任务在 TFS/现有执行日志记录基线及结果，不新增度量平台或预设效率提升比例。优先观察修改到测试反馈的实际耗时、Task 研发总耗时、人工操作及介入耗时；按真实任务扩展首次测试通过率、错误诊断与修复耗时、Build/交付耗时、BI 端到端验证耗时。区分执行等待、人工投入、返工和阻塞，核对任务范围及复杂度；不以工具调用次数代表价值。实施效能仍按 06 评估。

首个实践沿用神经系统专业真实 Job/Task 或有明确业务依据的最小 SQL 变更：实际读回并应用、测试、取得错误/结果反馈、必要修复、导出与一致性校验；涉及 BI 时验证真实 BI 查询。只在获准 DEV/UAT 环境执行，当前仅为设计，完整循环及效能数据尚待实证。讨论依据：[38](../discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.html)。

## 8. 门禁、自测及交接

| 契约 | 本流程的必要检查 |
| --- | --- |
| Entry Gate | 任务明确、正式业务依据及必要审批有效；源模型缺失可进入探索，运行前环境、实际数据源、工具、权限可用 |
| Execution Boundary | 遵守 03 专业职责及原生权限，不擅自改变指标定义、虚构源模型或越权生产写入 |
| 研发交付检查 | 必要源字段、语义及映射有可信依据；实际调试、自测、回归及资产同步满足要求，新增可复用源知识已归档或纳入本次提交，已知限制明确 |
| Exit Gate | 研发交付检查通过，Commit & Push 成功且远程可追溯，TFS 能引用交付物和证据 |

研发交付检查在提交前进行，Exit Gate 在远程版本核实后完成，避免循环条件。沿用通用门禁，不新增固定人工审批。

自测覆盖受影响范围的字段、类型、空值、重复、关联基数、编码、时间边界、增量、删除重算、目标粒度和下游回归；按本文资产契约和实际风险确定范围。不以 SQL 语法、DF 成功日志或同源待测逻辑作为业务正确性的唯一证据。

研发交付不等于正式发布或现场验收。实施验证职责不可省略，研发人员可兼任，在 DEV/UAT 或实际交付环境依据 [06](06-implementation-and-reuse.md) 取得独立业务证据。若本任务需完整业务验收，必须通过该验证才可完成对应验收。

交接依 [03](03-roles-and-collaboration.md)，通过 TFS 引用已确认输入、交付 Commit、资产路径、适用条件、证据及限制。不新增强制 handoff 文件。发现通用缺陷回到研发，按影响范围复验；未变化的业务审批不重复。

对同一业务目标的不同实现横向 Review，核实是否实现同一已审批语义。

真实案例：Winning 5X 与 60 的 neu_qctag_inp_ep_cse.sql 中，EP_WCA_FLAG、EP_WCA_PREG_FLAG 的年龄锚点、月经史、宣教数据来源存在静态观察差异。政策要求的月经周期正常、年度至少一次咨询、患者或照料者、人数统计仍需结合已审批业务口径和 BI 验证。详见 [08 指标解析](08-indicator-knowledge-and-analysis.md#6-实际案例育龄期女性癫痫患者妊娠宣教执行率)；本设计不修订业务口径、不判定最终指标错误。

## 9. Agent 与能力落地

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

## 10. 最小实践与验收

沿用 [11](11-policy-indicator-lifecycle.md) 的神经系统专业案例，选择已确认业务输入及真实 Job/Task，核实模型、SQL、配置、DEV/UAT 调试、自测及远程交付路径。若审批、连接或工具尚未具备，明确阻塞。

通过标准：能从 TFS 和固定 Git 版本恢复任务、复用已有资产、取得真实调试及必要测试结果、同步并提交实际变更，再由实施验证取得独立业务证据。初期观察模型及 Task 复用率、研发周期、自测结果，不新增指标采集平台。

当前状态：流程设计基线；实际 Agent、Skill、工具权限、MCP 能力及真实数据验证尚需按案例核实。

讨论原文：[30 · 数据开发与实施验证核心流程](../discussions/transcripts/30-2026-12-03-data-development-and-implementation-validation.html)。

资产目录迁移记录及验收依据见 [固定历史设计](https://github.com/lilei921/winning-dps-haven/blob/fdcd9384b19d1235afaab918b58f6b8943af6537/00-docs/design/09-etl-assets-and-directory-design.md#7-迁移计划与验收)。目录整理不代表实际 DF 部署、数据正确性或业务验收通过。门诊专项与门诊管理专业 Winning 60 的 outp_qctag_enc 写入同名目标而脚本不同，保留真实归属，待核实模型、语义、增量与调度冲突风险。

## 11. 讨论依据

[12 DF 作业、来源适配与调度目录](../discussions/12-2026-12-01-df-jobs-and-schedules.md) · [19 DF 作业模型化 JSON](../discussions/19-2026-12-01-df-model-oriented-json.md) · [20 源系统与数据仓库模型资产](../discussions/20-2026-12-01-source-and-warehouse-model-assets.md) · [21 多源系统适配](../discussions/transcripts/21-2026-12-02-specialty-qc-multi-system-adaptation.html) · [22 语义路径与兼容性](../discussions/transcripts/22-2026-12-02-semantic-path-and-source-compatibility.html)。历史讨论用于追溯，当前规范以正式设计及实际工程知识为准。

[34 · ETL 业务领域优先目录规划](../discussions/transcripts/34-2026-12-04-etl-business-domain-directory.html)。

