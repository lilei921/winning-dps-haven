# 09 ETL 工程资产与目录设计

## 1. 定位及设计边界

05-etl 管理真实数据加工实现：DF Job、Task、Node、映射、SQL、原生配置快照与调度。业务定义归 02-indicators；源系统身份、兼容族、模型及取数知识归 03-sources；独立 ODS、HDW、ODR 的模型契约归 04-models；DF 产品元数据、API、MCP 归 08-knowledge/df。ETL 目录不重复维护这些知识，以引用连接。

设计目标是让 Human 和 Agent 按业务目标找到现有实现、比较差异、选择最小改动基线，并将现场成果回流可复用知识。遵循 [01 设计原则](01-design-principles.md) 的 Semantic Path、Business First、Context Locality、Compatibility First / Equal Implementation、Flat First、KISS/YAGNI。路径包含语义，不承担全部适用条件。Job 是原生配置与交付边界，Task 是差异研发和实现复用边界，二者不能混同。现阶段不增加 SQL 生成框架、继承引擎、Registry、CLI 或强制元数据 Schema。

## 2. 整体目录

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

### 2.1 归属与业务链路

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

### 2.2 质量指标业务域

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

## 3. 专科质控：业务优先、Task 集中

### 3.1 多源系统组合

Winning 5X、60 在专科质控中是公司级系统组合基线，涵盖多个业务系统；不是单个产品的版本号。一个 SQL 可以同时依赖病案、HIS、EMR、护理、康复、LIS、RIS、随访等多个系统及 ODS/HDW 表。不同厂商、产品版本、部署差异、关联和增量方式均可能导致实现不兼容。现场系统组合是实现的适用条件，而非知识库全局分类维度。

公版与第三方适配采用相同组织方式。禁止无语义的 variants/v001、v002 等独立变体分类。一个 Task 只在其实际依赖和目标契约不兼容且需要并行维护时新增实现；不为医院全部系统组合预建目录或复制 SQL。

### 3.2 专题内部组织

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

### 3.3 系统组合命名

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

### Edit / Test / Build 与 ETL 资产关系

执行步骤由 [12 研发工程反馈循环](12-data-development-workflow.md#研发工程反馈循环) 定义，本节只维护资产契约。对 SQL 型 Task，独立 SQL 是日常研发文本入口；对非 SQL 型 Task，原生映射、节点及配置是实际修改对象，不强制抽出 SQL 或发明配置语言。

| 阶段 | 资产关系 |
| --- | --- |
| Edit | 从固定 Job/Task 基线读取实际依赖、模型与脚本；修改独立 SQL 或必要原生配置 |
| Validate / Test | 在获准开发/测试环境应用到实际 Job / Task / Node，读取实际配置和执行反馈；测试日志与结果记录实际对象、范围和版本 |
| Build | 必要测试通过后导出**同一已测试配置**的完整原生 Job，保留原始 Excel，按已验证映射转换 JSON；同步 SQL、模型引用、依赖、变量、映射及调度等受影响资产 |
| Review | 核实独立 SQL 与实际导出脚本一致、节点/配置完整、测试证据对应该配置及实际 Diff；发现漂移、缺失或修改后按影响范围重新测试 |
| Commit / Release | 固定可追溯研发产物及证据引用；正式发布与实际部署另按 06/13 核实 |

迭代调试期间不要求每次编辑都构建完整 JSON 或全 Job 导入；优先实际最小变更及原生测试反馈。无法确认导出与测试的配置一致性时，不宣称构建通过；真实原始导出可按既有规范留存，不将失败、未验证快照混作正式交付基线。Build 不是独立构建服务或新格式；复用 DF 原生导出与现有转换工具。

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

## 6. 现场选型、研发、验证及回流

作业研发和交付执行路径见 [12 数据开发工作流程](12-data-development-workflow.md)；现场选型、适配及检出表验证见 [13 实施验证工作流程](13-implementation-validation-workflow.md)。本文件维护 Job/Task、SQL、配置及适用条件的专业资产规则。

遵循 [06 版本发布、现场回流与实施复用](06-release-and-implementation-reuse.md)。获取现场真实业务范围、各系统及版本、实际源和目标模型、必要平台能力；以专题为入口检索 Job/Task，先核实硬性业务/模型条件，再选择已验证且改动和验证成本最低的候选。允许不同 Task 来自不同基线，最终仍按实际 Job 完整配置执行与验证。不能仅因多个 Task 各自通过就认定整 Job 兼容。无合适 SQL 时复用单系统、跨系统、指标和目标模型知识进行差异研发。

验证至少覆盖实际受影响范围：源字段和业务含义、有效记录、编码、关联键及基数、去重、缺失与异常值、目标粒度/主键、增量及删除重算、DF 配置和调度、目标表及下游指标一致性。对同一目标的不同实现横向 Review，核实它们是否实现同一已审批语义；缺失数据不可静默当作否值或降低业务标准。产品确认业务问题，模型人员确认模型契约，数据开发核实实现和平台执行，记录真实验证结果。

真实案例：Winning 5X 与 60 的 neu_qctag_inp_ep_cse.sql 中，EP_WCA_FLAG、EP_WCA_PREG_FLAG 的年龄锚点、月经史、宣教数据来源存在静态观察差异。政策要求的月经周期正常、年度至少一次咨询、患者或照料者、人数统计仍需结合已审批业务口径和 BI 验证。详见 [08 指标解析](08-indicator-knowledge-and-analysis.md#6-实际案例育龄期女性癫痫患者妊娠宣教执行率)；本设计不修订业务口径、不判定最终指标错误。

| 回流成果 | 位置及处理 |
| --- | --- |
| 业务口径修订 | 02-indicators，经产品评审；识别全部受影响实现 |
| 单系统事实、新产品及版本差异 | 03-sources，对应系统/兼容族 |
| 标准及 ODS 模型 | 04-models，经模型核实 |
| 兼容范围扩展 | 更新已有适用条件和验证依据，不复制 SQL |
| 真实并行实现 | 同一 Task 目录，按有语义的系统组合命名；完整 DF 配置按 Job 归档 |
| 通用缺陷修复 | Review 所有受影响并行实现，不只修当前现场 |
| 跨系统方法及实施经验 | 08-knowledge/technical/etl/、implementations/，仅可复用知识 |
| 现场专有参数、敏感数据 | 现场管理，不进入共享知识库 |

实际回流引用所选基线与交付 Git Commit/Tag、配置和验证证据；Git 记录发布历史，文件名的兼容族不是年度发布版本。TFS 管理实施、验收与回流记录，DF/BI 管理真实部署与运行。不无差别回流现场分支，不建立另一套运行状态库。

## 7. 迁移计划与验收

### 7.1 业务归属迁移与验收

| 迁移前路径 | 当前路径 / 处理 |
| --- | --- |
| 05-etl/label-prep/ods/ | 05-etl/quality-indicators/ods/ |
| 05-etl/label-prep/specialty-qc/ | 05-etl/quality-indicators/specialty-qc/ |
| 05-etl/hdw/ | 保持不变 |
| 05-etl/odr/ | 保留通用及共享加工；实际业务专用作业经核实后归入相应板块 |
| 05-etl/schedules/ | 保留独立及跨领域调度 |

2026-12-04 基于固定 Commit `b124babc1da529bff5cfcf6473ae4d1c575e993e` 实施目录迁移：现有标签前置 ODS 同步批次及四个专科质控专题共 55 个原始文件迁至 quality-indicators/，其中 7 份 Excel、7 份 JSON、29 份 SQL、12 份 Markdown。保留原始 Blob、Job/Task/Node ID、配置内容、Task 优先结构及固定历史链接，新增业务入口 README 并同步现行引用。ODS 批次包含 15 个同步 Task；odr/dws、odr/ads 当前仅有占位文件，HDW 历史版本包不在此次迁移范围。目录迁移不代表实际 DF 部署或业务验证通过。历史讨论原文及固定历史版本引用不改写。

### 7.2 已完成的专题内部 Task 优先迁移及验收依据

迁移前 05-etl/label-prep/specialty-qc/ 有六个作业目录：神经系统专业_5X、神经系统专业_60、门诊管理专业_5X、门诊管理_60、门诊专项_60、住院专项_60。以神经系统专业作为首个多实现目录迁移案例，随后核实其他专题的 Job、Task、Node 与目标，迁移现有四套剩余 Job。

- 固定迁移基线，清点各 Job 的 Excel/JSON/SQL/依赖清单、实际 ID、目标、已有引用和内容 SHA；核实 Task 是否同一业务加工目标。
- 迁移两份神经系统配置到 jobs/winning-5x 与 jobs/winning-60，五组独立 SQL 按目标逻辑集中到对应 Task 目录；保留所有原始字节和原始文件名记录，更新旧相对链接与 Job/Task/Node 映射。必要时记录真实导出中 Task 与 SQL 对应关系，不推断未知信息。
- 迁移前后核对文件数、SHA、SQL 与 JSON 的脚本内容（仅有明确格式规范的换行等差异才允许记录后忽略）、Task/Node 覆盖、变量、依赖说明及引用；对无法核实的差异标记待核实，不修改业务逻辑以求一致。
- 其他专题及 HDW 历史版本包按真实资产和复用需求逐步整理；不批量重构 SQL，不创造假设三方目录，不自动将不同业务专题合并。
- 实际 DF 重新部署、数据正确性和小版本兼容性需在授权环境通过 MCP/数据库/DF 验证；目录迁移本身不构成上线或业务审批。

迁移后应能从专题找到完整 Job 配置，从同一 Task 找到各实现，从实现追溯原 Job/Node、源系统知识和目标模型；所有已存原始导出及可复用 SQL 不丢失，无重复日常维护入口，无断链。现有四个专题、六套 Job、21 个 Task 目录、29 份 SQL 已完成专题内部 Task 优先迁移及上级业务归属迁移，见 [专科质控总入口](../../05-etl/quality-indicators/specialty-qc/README.md)。保留原始 Excel、JSON、SQL 内容及原始依赖清单的事实，仅调整路径和引用；未执行 SQL 或实际 DF 验证。门诊专项与门诊管理专业的 Winning 60 outp_qctag_enc 写入同名目标但脚本不同，保留真实归属，待核实模型、语义、增量与调度冲突风险。03-sources 资产尚未迁移。

## 8. 讨论依据

[12 DF 作业、来源适配与调度目录](../discussions/12-2026-12-01-df-jobs-and-schedules.md) · [19 DF 作业模型化 JSON](../discussions/19-2026-12-01-df-model-oriented-json.md) · [20 源系统与数据仓库模型资产](../discussions/20-2026-12-01-source-and-warehouse-model-assets.md) · [21 多源系统适配](../discussions/transcripts/21-2026-12-02-specialty-qc-multi-system-adaptation.html) · [22 语义路径与兼容性](../discussions/transcripts/22-2026-12-02-semantic-path-and-source-compatibility.html)。历史讨论用于追溯，当前规范以正式设计及实际工程知识为准。

[34 · ETL 业务领域优先目录规划](../discussions/transcripts/34-2026-12-04-etl-business-domain-directory.html)。
