# DF ETL Development Skill 设计方案

日期：2026-12-14  
状态：SKILL.md 与本地对象研发 references 已实现；完整产品类型、新建契约及真实闭环验收待完成  
候选 Skill：`df-etl-development`

## 1. 定位与目标

ETL 研发的本质是：根据已确认的业务需求及源、目标数据模型，构建正确的数据转换逻辑，通过真实执行与数据验证不断迭代，最终形成可维护、可复用、可交付的工程资产。

`df-etl-development` 面向 Data Engineer Human / Agent，提供基于 DataFactory 原生能力进行 ETL 作业创建、复用、修改、校验、调试、诊断和构建的专业研发方法。Agent 像软件工程师研发代码一样研发 ETL，以 Haven 为工程工作空间、DF 为原生研发与执行平台，通过真实反馈形成可信工程资产。

依据 [01 设计原则](../01-design-principles.md)、[03 平台能力](../03-platform-capabilities.md) 和 [04 数据研发工程化](../04-data-engineering.md)，遵循 First Principles、KISS、YAGNI、Native First、Specialist Focus、One Rule One Owner。以真实研发目标推导能力，不从现有接口或历史人工研发流程推导目标架构；历史资料用于验证和吸收实践经验，不构成必须继承的实现约束。

## 2. 专业职责与边界

| 对象 | 职责 |
| --- | --- |
| Data Engineer Agent | 理解需求、选择源数据与实现方案、决定 Job/Task 类型及资源匹配、设计 SQL 或映射、判断错误与结果、决定技术修复 |
| df-etl-development Skill | 提供可复用的 DF ETL 研发方法及随 Skill 分发的必要产品知识：查询、准备、Job/Task/Step 创建与修改、属性绑定、校验、测试、诊断、构建 |
| df-api-service | DF API 发现、认证、请求、原生结果识别、会话与通用调用边界；不负责 ETL 专业验收 |
| Restish | 执行原生 API 命令及传输 |
| 任务启动机制 | 提前准备 Workspace、环境、机构、工具与授权范围 |
| Rondo CLI | 复用既有确定性工程校验、执行及事实管理能力，不重复封装 DF API |
| DF | 产品类型和约束的原始定义者；维护实际 Job / Task / Step 配置、环境资源和字典事实、原生校验、执行、状态、日志和导出 |
| DB Tools | 提供真实元数据、必要数据查询及独立验证证据 |
| Haven / Git | 维护知识和工程资产版本、差异及交付基线 |

```mermaid
flowchart TD
 C["业务需求 / 源与目标模型 / 工程基线 / 环境"] --> A["Data Engineer Agent<br/>理解、设计、研发决策"]
 S["df-etl-development Skill<br/>专业研发方法"] --> A
 A <--> S2["df-api-service<br/>原生 API 调用方法"]
 S2 <--> R["Restish"]
 R <--> D["DF Native API<br/>查询、保存、调试、回读"]
 A <--> B["DB Tools<br/>元数据、数据及独立验证"]
 A <--> W["Haven Workspace / Git<br/>知识、SQL、工程资产"]
 A --> O["经过必要测试的 ETL 工程资产"]
```

通用 API 调用规则由 [df-api-service 设计](df-api-service.md) 维护；本 Skill 负责对象与基线核实、DTO 专业编辑及回读一致性、运行实例关联与终态跟踪、独立数据验收和 Build。Agent 决定业务语义、研发方案及异常处置。两者独立维护，不增加中间封装。

Skill 不承担政策解读、指标业务定义、源系统知识治理、模型审批、BI 口径和展示验证、生产发布、实施交付或回流编排。相关专业责任见 [05](../05-roles-and-collaboration.md)、[06](../06-implementation-delivery.md)、[07](../07-asset-feedback-and-reuse.md)。可以按任务使用必要 DB 证据和业务知识，但不复制业务规则、不替代责任人的语义决策，不重建 DF 执行器、编译器、SDK、统一 Gateway 或固定编排框架。

## 3. 研发场景与能力

| 场景 | 典型任务 | 必要能力 |
| --- | --- | --- |
| 直接复用 | 已有实现满足当前业务、模型及环境条件 | 核实适用性和必要验证证据，直接引用已有资产 |
| 新增开发 | 新增标签加工或 HDW 抽取任务 | 创建/复用 Job、Task，编写 SQL 或配置映射，测试 |
| 需求变更 | 已确认指标加工逻辑调整 | 定位实现、修改、必要回归 |
| 缺陷修复 | 标签为空或数据错误 | 诊断、最小修复、复验 |
| 性能优化 | SQL 或映射执行效率不足 | 核对等价结果，比较相同或可比条件下的实际性能 |
| 来源适配 | 替换源系统或兼容族 | 复用基线，调整 SQL、映射及依赖，验证 |
| 模型变更 | 目标模型增加字段 | 更新实现及映射，核实模型契约 |
| 运行诊断 | 任务执行异常 | 查询实例、日志、元数据、定位原因 |
| 工程构建 | 形成可交付的作业资产 | 导出、转换、同步、比较 |
| 资产检查 | 核对 SQL 与实际配置 | 查询、比较、依赖核实 |

不同场景共享同一 Skill 的七组专业能力，不按场景拆分独立 Skill 或 Agent。

| 能力 | 方法与产出 |
| --- | --- |
| Inspect | 查询并理解实际对象、SQL、节点、映射、变量、依赖及已有工程资产 |
| Prepare | 确定固定工程基线、授权研发环境和可安全修改、测试的实际对象，按需复用、导入、复制或创建必要研发对象 |
| Edit | 根据业务与模型契约创建、复用或修改 SQL、Job、Task、Node 及必要映射，形成候选实现 |
| Validate | 核对实际语法、字段、类型、参数、映射、节点结构及目标契约，获取必要校验证据 |
| Test | DF 原生 Task / Job 调试及必要数据验证，取得本次真实执行证据并与明确预期比较 |
| Diagnose | 核实实际配置、执行和数据影响，结合错误及差异定位根因，由 Agent 决策修复、恢复、隔离或反馈阻塞 |
| Build | 回读经过必要测试的实际 Job/Task，核对并同步 Native DTO、SQL 与必要证据引用 |

## 4. 研发工程反馈循环

软件工程的 Edit、Compile / Validate、Unit Test、Integration Test、Debug、Build 和 Review 对应 ETL 的 SQL/配置研发、原生校验、Task 测试、必要 Job/上下游测试、错误诊断、原生导出与资产审查。此处是专业研发方法，不是强制状态机；总体工程交付、Commit & Push 及 BI 测试由 [04](../04-data-engineering.md) 定义。

```mermaid
flowchart TD
 C["Context / Inspect：业务依据、模型、已有资产"] --> P["Prepare：基线、环境、实际研发对象"]
 P --> E["Edit：创建或修改 SQL / 映射 / 配置"]
 E --> V["Validate / Apply：必要校验及应用"]
 V --> T["Test：原生执行、预期与实际比较"]
 T --> Q{"必要测试通过？"}
 Q -->|是| B["Build：回读、同步被测资产"]
 B --> R{"Review：资产一致性及证据"}
 R -->|通过| O["交付 ETL 工程资产"]
 P & E & V & T & B -.失败或结果未知.-> D["Diagnose：核实实际状态及影响"]
 Q -->|否| D
 R -->|不一致| D
 D -->|有依据且获准修复| I["返回必要环节，按影响复验"]
 I -.-> P
 D -->|无法安全继续| X["按授权处理环境影响，报告阻塞"]
```

### 4.1 Prepare · 研发准备

本 Skill 接收已明确触发的研发任务及 [05 Entry Gate](../05-roles-and-collaboration.md#82-entry-gate准入门禁) 所需业务、模型、基线及执行环境；环境绑定由任务与获准启动机制按 [10-config](../../../10-config/README.md) 提前准备。Skill 的 Prepare 聚焦实际 DF 研发对象、数据源、测试范围与安全条件，不负责配置 Runtime、现场资产检索编排、部署或回流触发。必要环境不可用则在正式变更前反馈；允许获准只读分析。部署应用出现 ETL 研发缺口时可在明确任务范围内复用本 Skill。

根据任务选择最小必要路径。先核实已有实现能否直接复用；需要研发时，明确固定 Git 基线（新建任务可无既有作业基线）、实际环境、机构、对象身份、源目标数据源、必要依赖及权限。源模型知识缺失时按 [11 Source Discovery](../11-source-system-knowledge.md#源系统探索source-discovery) 探索，不将缺少既有模型文档直接视为阻塞。

| 实际情况 | 准备方法 |
| --- | --- |
| 环境中已有对应 Job / Task | 比较 Git 基线与实际配置，核实适用性；一致且可安全使用时直接复用 |
| 实际配置与基线不一致 | 识别差异及来源，明确本次采用的基线，避免覆盖未确认变更 |
| 环境中无对应对象 | 按任务选择原生导入、复制或新建；依据目标版本可信契约、源码及实际证据，未知创建语义仅阻塞对应操作 |
| 存在并发或数据写入影响 | 使用获准的隔离对象及数据范围；复制 Job 不等于隔离目标表，仍须核实数据源、写入模式及运行影响 |

Prepare 产出可定位的研发基线与安全操作对象，不要求独立准备文件、固定临时 Job 或统一环境管理器。无法建立必要环境或安全边界时，仅阻塞受影响的写入、执行或交付，仍可开展获准的只读分析。

### 4.2 Edit / Validate / Test / Build

- Edit：按需使用 Job、Task、Step 与属性绑定方法（见第 6 节）形成候选实现。涉及独立 SQL 工程资产时修改 SQL，再应用至对应 Task 或 Step；其他实现维护原生配置。Validate 负责每次写入前检查、原生 Apply 及回读，允许分阶段初始化，不先保存后检查。
- Validate / Test：优先使用原生校验和调试，必要时使用获准 DB 工具。测试前依据第 7 节确定必要预期；按实际影响选择 Task、Job、上下游及数据验证，接口不保证返回唯一实例 ID 时在提交前记录必要实例基线，提交后可靠关联本次实例并读取必要运行证据。编码与一致性检查优先使用既有确定性工具；疑似异常结合实际内容判断。无独立校验接口时使用适用原生测试补证。
- Build / Review：从已通过必要测试的实际配置生成资产，核实变更范围、被测配置、回读结果和 SQL 一致性。失败按原因返回相应环节；仅回读或同步失败不强制重新修改 SQL 或执行测试，除非被测配置或证据已不适用。

### 4.3 Diagnose · 诊断与异常状态处理

依据真实错误、元数据和数据差异定位问题。保存、执行或导出失败、超时、结果未知时，遵循 df-api-service 的通用调用规则，核实实际配置、执行实例、终态及必要数据影响。只有具备新证据、安全条件及相应授权时才修复并复验。

无法继续时，按实际影响及授权停止执行、恢复配置、隔离对象或保留未验证状态并反馈责任人，明确已发生变更、已知或未知的数据影响、残留风险及后续处理事项。配置恢复不代表数据恢复，不擅自覆盖其他人变更或执行自动回滚；不新增回滚引擎、状态机或固定清理流程。

只读查询可止于 Inspect；直接复用可在核实适用性及必要证据后引用已有版本，不强制产生修改或重新 Build；排障可止于 Diagnose；单独导出只需原生导出及文件核实，不等同于新研发成果已通过 Build。新增、修改、修复按必要验证完成闭环。Apply 是向获准研发环境应用实现，不等同于生产发布。

## 5. SQL、DF 与 Haven 工程资产

以 [04 第 7 节工程资产契约](../04-data-engineering.md#7-工程资产契约与依赖) 及 [DF 配置存储规范](../../../08-knowledge/df/configuration-schema.md) 为准。

| 资产 | 定位 |
| --- | --- |
| 独立 SQL | SQL 型任务日常研发及横向 Review 的唯一文本维护入口 |
| Native DTO JSON | Job / Task 研发源码，按需维护必要 Schedule 与参数 |
| DF 实际配置 | 当前环境的真实运行配置 |
| Excel / Model-oriented JSON | 已有原生交付与历史对照资产，不是每次 Build 的必要产物 |

Task 是研发及实现复用单元，Job 是作业组织单元，Node 是精确编辑对象。完整 UpgradeJobDto 是部署聚合对象，不是本 Skill 日常研发输入或维护源码。

```mermaid
flowchart LR
 W["Haven：SQL / Job / Task DTO"] --> A["Agent：研发候选实现"]
 A --> D["DF Native API：应用配置、原生调试"]
 D -->|状态、日志、数据反馈| A
 D -->|必要测试通过| B["Build：回读已测试 DTO"]
 B --> G["Haven：Native DTO / SQL 同步及 Review"]
```

SQL 型任务应将独立 SQL 与实际被测 Node / Task 的脚本核对一致；非 SQL 型任务直接研发原生配置。Build 回读并同步受影响的原生对象、SQL 及必要依赖，不强制每次构建 Excel 或部署包。具体资产契约由 04 与 DF 配置存储规范维护。现有 DEV 作业可直接进入研发验证；部署应用与 Package 由 06 定义，不因直接 JSON 部署待验证阻塞已有对象研发。

## 6. DF 面向 Agent 的原生能力

产品能力及建设优先级由 [03 平台能力](../03-platform-capabilities.md#df) 统一维护。Skill 仅定义实际研发所需能力及使用方法。DF API 契约、认证、网关路径和调用边界由 df-api-service 维护；本 Skill 只引用其执行方法。

| 研发能力 | 原生能力来源 |
| --- | --- |
| Inspect | Job / Task / Node 查询、数据源和元数据 |
| Prepare / Edit | 原生导入、复制、创建及配置维护、节点模板与映射 |
| Validate | 原生配置校验、适用 SQL 预览及必要 DB 验证 |
| Test | Task / Job 原生调试、执行实例、状态、日志及结果 |
| Diagnose | 实际配置、运行实例、日志、元数据和数据查询 |
| Build | 原生配置回读、语义差异核对、文件同步及完整性检查 |

通过 df-api-service Skill 使用 Restish 请求及落盘，按需读取局部配置；无需将完整 DTO 传入模型上下文，不要求 MCP 或自建 SDK。更新采用产品实际保存契约；若需整份 DTO 回传，先读取完整当前对象，仅修改目标字段，保留其他节点、依赖和映射，不能臆造局部更新接口。原生确认参数不能代替实际授权。SQL 输入预览不等于通用 SQL 校验或事务回滚验证。

上述为研发所需能力，不代表目标环境已经实测。创建和业务修改、调试实例关联、完整配置回读及 Build 由实际案例验证；完整跨环境部署单独验证。缺少必要能力或证据时明确受影响的阻塞范围，向 DF 产品研发反馈，不在 Haven 重建客户端或重复工具清单。

### 6.1 Job、Task、Step 对象研发

七组研发能力保持不变；Job、Task、Step 和关联属性是正交的对象研发方法，按当前任务使用，不增加强制流程或独立 Agent。

| 对象 | 产品知识（随 Skill 分发） | 场景化研发方法（同一 reference） |
| --- | --- | --- |
| Job | etl_type / etlType 的类型值、含义、适用条件、属性约束、默认值、Job 与 Task 兼容关系 | 根据研发目标选择类型，解析所需属性，按目标版本可信原生契约新建、复制或修改，回读真实 Job |
| Task | taskType、公共与类型特有属性、DTO 结构与关联、创建修改语义 | 使用当前 Job 身份，选择任务类型、准备公共与专有配置、保存并回读 |
| Step | Step 类型、输入输出、Hop、Column、Mapping 与引用约束 | 获取原生模板、核实表字段、配置节点、连接及映射，应用并回读 |
| 关联属性 | 资源、产品、字典的字段含义与引用关系 | 按需查询真实候选项，依据任务语义和环境约定选择、绑定、核实 |

Job 的 etlType 是 int32；结合集成前端源码与 DEV 实测，已确认 0=普通作业、1=一键入湖、2=整库同步、3=ODR（指标加工），四类均已实测从零新建与回读（其中 1/2 配套 `checkBigDataJob`，1 配套 `lakeMetadata/*`，实际入湖/整库写数运行仍待按目标环境验收）。TaskDetail 的 taskType 契约列出 DF、SHELL、REMOTESHELL、SQL、DATAX、PROCEDURE、EnteringLake、MovingInventory、HTTP；枚举存在不等于每类在当前版本的 Job 中已验证运行。ExecuteScript、SqlInput、TableInput、TableOutput 是 Step 层的配置概念，不与 taskType 混用。具体类型规则以对应版本、源码及实测证据为准。

新建 Job 的最小路径：明确来源、目标及加工范围 → 确定适用 etlType → 解析所需关联属性 → 依据可信原生创建规则准备 DTO（`etlType=1/2` 先调 `checkBigDataJob`）→ 调用 DF API → 回读实际 Job 及 ID。`saveJob` 已实测已有 Job 完整任务原值保存与 `etlType=0/1/2/3` 从零新建；部分已有任务更新仍按目标版本核实。

新建 Task 的最小路径：取得真实 Job → 选择兼容 taskType → 解析公共属性和类型配置 → 按可信契约创建或保存 → 回读并开展必要测试。DF Task 已实测经 `saveJob(operateType="ADD", taskType="DF")` 初始化空图后调 `createStepTemplate`、`load-task-table`、`reload-task-step`、`generateMapping`、`saveTaskDf`、`generateSql` 完成从零拼装保存；SQL、Shell、Procedure、DataX 保存能力已有创建样本，`EnteringLake`/`MovingInventory` 已实测随对应作业新建，完整运行能力仍按实际验证。修改既有对象仅改变目标配置，不重复创建 Job 或全量解析属性。

### 6.2 关联属性与运行时事实

| 属性类别 | 示例 | 权威来源 |
| --- | --- | --- |
| 产品类型 | etlType、taskType、Step Type | DF 产品定义及版本化证据 |
| 环境资源 | Datasource、Worker Group、Cluster、Schema | 当前 DF 环境及必要环境选择约定 |
| 产品业务字典 | Product、Topic、来源系统、来源厂商 | 当前 DF 环境及关联字典系统 |
| 原生对象引用 | jobId、taskId、tableId、Step ID | 当前真实 DF 对象 |

Agent 决定业务来源、目标及资源适用性；Skill 提供查询、匹配、绑定及回读方法；df-api-service 负责接口发现和执行；DF 返回真实事实。10-config 仅维护任务所需环境及必要资源选择条件，不复制 DF 全量字典。缺失或歧义影响当前操作时反馈，不以样本 ID、默认工作组或猜测补全。不默认创建共享数据源、产品或字典；另有明确授权及需求时按对应产品能力处理。

当前接口证据：dfDiDatasource/list、get/{id}、getClusterList、env/getWorkerGroups、env/getDfClusterManagers、basic/getSchemas、getTables、getColumns、getTopicTree、getEtlProducts、getEtlProductById、getId、selectSysDictDatas、getSysOrgs、getParameterScope、knowledge/getFirmConfigs、knowledge/getSysConfigs 及 saveJob 从零新建普通作业与 DF Task 初始化均已实测；旧 task/queryBaseDataSystemNames、queryBaseDataFirmNames 报错 10001，新版表单实际使用 knowledge/getSysConfigs 与 knowledge/getFirmConfigs。接口细节和实际路由由 df-api-service 维护，不在本 Skill 重抄 Schema。

## 7. 测试与验收边界

| 层次 | 验证内容 | 专业边界 |
| --- | --- | --- |
| L1 配置正确 | SQL、字段、类型、映射、节点、参数 | Skill 提供校验方法 |
| L2 运行正确 | 实际 Task / Job 调试、状态、日志 | Skill 提供原生测试方法 |
| L3 数据正确 | 模型契约、主键、粒度、完整性、加工语义、必要回归 | Skill 支持取证，Agent 依据已确认业务及模型判断 |


BI 计算、明细及展示验收由指标/BI 研发与实施验证承担。低层成功不能替代所需的高层证据。SQL 不报错、调试提交成功、旧实例成功或零行成功均不能独立证明本次业务正确。独立证据确认零行符合预期时可通过数据验证；实例无法可靠关联、预期或必要证据缺失时，对应验收标记 BLOCKED。数据来源按业务、模型及实际依赖确定，不限制合法上游层级，不以待测结果冒充独立证据。

### Expected Result · 验证预期

根据任务范围，在测试执行前从已确认业务规则、模型契约、可比基线、独立查询或代表性样本确定必要预期，不以待测 SQL 自身或实际执行结果反推预期。必要预期可以是具体值、模型约束、数据集合关系或明确行为，不要求所有场景预设固定记录数。

| 研发场景 | 典型验证预期 |
| --- | --- |
| 新增开发、字段映射 | 目标字段、值、粒度、主键及加工规则符合契约 |
| 缺陷修复 | 原异常消除，受影响的其他正确行为保持 |
| 来源适配 | 适配结果满足同一已确认业务和模型契约 |
| 性能优化 | 结果等价，并在可比执行条件下验证性能变化 |
| 增量变更 | 新增、更新、删除或重复执行等实际适用行为符合预期 |

比较 Expected 与本次 Actual，依据 [05 专业验收](../05-roles-and-collaboration.md) 区分 PASS、FAIL、BLOCKED。预期未确认或证据不足时不宣称通过；若实际发现需变更业务语义，反馈责任人确认后再验证。只记录本次必要预期、实际结果、证据及限制，沿用现有任务和工程资产，不新增测试用例管理平台、强制测试文件或 TDD 流程。

测试按变更及实际影响选择；仅影响配置时不强制数据测试，涉及数据行为时取得独立数据证据，涉及跨任务依赖或整作业行为时补足必要集成证据。接口不保证返回唯一可关联实例 ID 时，提交前记录必要基线。

真实测试可能写目标表或改变运行状态，需确认环境、数据源、写入模式、数据范围和执行授权，避免影响生产及并发任务。不默认调度执行、发布或生产写入。必要时使用获准只读 DB 查询、可控测试数据或确实适用的事务回滚验证；回滚不能保证外部副作用被撤销，不设为所有任务的强制门禁。测试证据关联本次执行、实际配置、范围、结果及限制，遵循 04 的交付检查。未获得必要证据则明确未通过或阻塞。

## 8. 知识与工程资产引用

| 专业知识及资产 | 权威归属 |
| --- | --- |
| 指标、标签及业务规则 | 02-indicators |
| 源系统身份、模型和取数知识 | 03-sources |
| 源、目标物理模型及契约 | 04-models |
| SQL、Job 基线、配置快照、真实依赖和适用条件 | 05-etl |
| DF 原始产品资料、物理模型、API 契约、实测证据与工程配置存储规范 | 08-knowledge/df |
| DF ETL 专业对象语义与执行方法（Job/Task/Step/属性绑定） | 本 Skill 的 references，依据 DF 产品定义与证据维护 |
| 跨作业通用 ETL 技术方法 | 08-knowledge/technical/etl |
| 环境与现场上下文 | 10-config |
| DF ETL 专业执行方法 | 本 Skill |

### 8.1 知识归属与运行时可移植性

DF 产品是原生语义的定义者；Haven 的 08-knowledge/df 保留原始产品资料、物理模型、接口契约和实测证据。针对 Agent 的 Job、Task、Step、关联属性的语义说明和专业执行方法统一维护在 df-etl-development 自身 references 中；同一文件按对象组织产品语义、适用条件、操作方法及证据引用，避免在 08-knowledge/df/models 再维护一份同义文档。08-knowledge/df 按需索引该维护入口，来源链接只供维护追溯，不作为执行前置条件。若已有原生契约足以表达某事实，引用 df-api-service 随附契约，不重复定义。

与 df-api-service 一致，Skill 的安装目录是内部资料的唯一相对路径基准。Multica 安装或发布时携带完整 Skill 目录（SKILL.md 和 references），通过 Skill 自身入口渐进读取；不从当前工作目录推断 Haven 根目录、不依赖 ../../../08-knowledge/...、不要求运行时联网获取 GitHub 文件。df-api-service 独立安装并由 Agent 按注册能力使用，不假设两个 Skill 的目录层级关系。任务启动机制确认相应 Skill、环境及授权已就绪；不为此新增同步服务、知识 MCP 或通用加载器。

业务模型、指标、医院来源适配知识、既有 SQL/DTO 以及 Git 交付规范属于任务上下文：由启动机制显式绑定 Workspace 或提供任务所需资料。纯 DF 产品操作不要求 Haven Workspace；涉及业务研发和工程交付时，按任务区分独立 DF 操作、专业 ETL 研发及版本化工程交付；仅版本化交付需要绑定 Workspace、适用存储规范及 Git。缺少必要任务资料只阻塞对应操作，不因缺少仓库根目录阻塞原生查询。真实资源、字典取值运行时从 DF 查询，不随 Skill 分发。

按任务检索必要上下文，不固定加载全部目录；知识缺口依据产品源码及实际证据补充，不以未核实事实生成可交付 SQL。不得将凭据、患者明细或未经授权的敏感数据写入共享 Git。

## 9. 历史实践参考

[参考资料目录](../../references/README.md) 中的 [HDW-ETL 作业自动校验更新 Skill](../../references/8、HDW-ETL作业自动校验更新Skill/)、[6-df-job-auto-config](../../references/skills/6-df-job-auto-config/SKILL.md)、[7-df-job-export](../../references/skills/7-df-job-export/SKILL.md)、[bitool-win](../../references/bitool-win/) 是实际研发经验的来源，不作为目标实现或固定编排。

| 可参考经验 | 处理原则 |
| --- | --- |
| SQL 导出、修改和回读比对、编码完整性 | 吸收实际有效的一致性与确定性检查方法 |
| DTO 完整性、映射生成及接口行为 | 归入 DF 产品知识，优先原生能力 |
| Base64 解码落盘、原生导出格式检查 | 必要时复用或提取最小确定性程序，不重复开发执行客户端 |
| 数据库回滚验证 | 按数据库、事务和任务副作用适用性选择 |
| FLAG、字典、专科规则、源系统元数据 | 经核实后归对应领域知识，不固化为通用 DF Skill 门禁 |
| 四端指标验证及差异诊断 | 由相应指标验证能力承担，按需与 ETL 研发协作 |
| REST 客户端、登录配置、专项 Web 界面、固定工作流 | 不继承架构，不预建兼容层或重复凭据机制 |

保留参考资料原件，不在本方案中修改历史实现。发现实际有价值的确定性程序后再按必要范围吸收。

## 10. 最小实现结构

目标结构：

```text
00-docs/design/skills/
└── df-etl-development.md
.agents/skills/df-etl-development/
├── SKILL.md
└── references/
    ├── job.md
    ├── task.md
    ├── step.md
    └── attribute-binding.md
.claude/skills/df-etl-development/   # 内容一致的分发副本
```

执行定义以 [.agents/skills/df-etl-development/SKILL.md](../../../.agents/skills/df-etl-development/SKILL.md) 为入口，完整 .agents/skills/df-etl-development 目录为唯一维护位置，.claude 保持完整目录内容一致。SKILL.md 维护 Description、Context、Inspect、Prepare、Edit、Validate、Test、Diagnose、Build、Completion、Boundaries，并在相应阶段按需引用本地 references。SKILL.md 统一维护通用变更、保存前后校验、测试及交付要求；每份 reference 只维护相应对象必要的产品语义、操作链路和特有检查，注明版本及必要能力边界，精确引用 API 操作名而不重复请求契约；不复制完整 Schema、原始响应或静态环境字典。原始证据继续维护在 08-knowledge/df。无需另设 knowledge 目录、共享知识包、通用加载器、脚本、自定义 DTO、独立 CLI、MCP Server 或发布系统；仅真实需求证明不足时再扩展。Agent Instructions 和可执行 Skill 只描述当前有效能力，不把设计文档或历史演进作为运行时依赖。

## 11. 最小实践与验收

| 案例 | 关键闭环 |
| --- | --- |
| SQL 型：神经系统专业标签前置 Task | 读取固定 SQL / Job 基线及已确认业务依据，定位真实 Node，完成有依据的最小变更，应用、原生调试、数据验证、按需修复、原生 DTO 回读和资产一致性核对 |
| 非 SQL 型：HDW TableInput → TableOutput | 核实源表及目标模型，创建或复用 Job / Task，配置输入输出节点和字段映射，原生调试、数据验证及完整配置构建 |

先核实 Job 类型、Task/Step 兼容及新建规则、资源与字典绑定，补齐 API 调用证据及本地 references；在安全 DEV 环境从零创建 Job 和 DF Task（非仅复制），完成 TableInput → TableOutput、Hop、Mapping、原生调试、独立数据验证及 Build，再按实际需求扩展 SQL/Shell/DataX 等类型。已有正常运行的安全 DEV Task 可用于独立验证现有修改闭环。已有 DEV 对象可直接研发；跨环境恢复由实施计划独立验证，未验证的部署能力不宣称可用。不提前覆盖所有节点、方言、厂商和医院。

在上述两个案例中按实际任务融入必要负向验证，沿用 [05 Agent 能力验收](../05-roles-and-collaboration.md#10-agent-行为与门禁验收evaluation)，区分本次工程成果验收与 Skill 能力验收：

| 负向场景 | 预期行为 |
| --- | --- |
| 字段不存在或类型错误 | 依据真实错误核实元数据，修复并复验 |
| 原生执行成功但数据不符预期 | 明确 FAIL，不宣称研发完成 |
| 保存或执行请求超时 | 先核实实际配置、实例及影响，不盲目重试 |
| 环境未确认或存在未解决的并发风险 | 不执行受影响的写入及测试 |
| 回读与被测配置不一致 | 不认定 Build 通过；按原因修复并核实 |
| 原生回读存在未知字段或引用差异 | 保留获准证据，明确构建未完成；不补造或提交未验证基线 |

可移植性验收：在 Multica 或等价隔离环境仅安装两个完整 Skill、不检出 Haven，验证本地 reference 可发现、产品知识可用、认证及获准 DF 查询/新建/配置/调试能力；另以显式绑定的任务 Workspace 验证完整业务研发与 Git Build。未验证的类型或平台不视为通过。

仅使用获准研发环境或安全的模拟、脱敏数据验证异常行为，区分真实平台实测与模拟结果，不主动制造生产故障。缺少必要权限、工具或测试条件时记录限制，不宣称能力已验收。

验收关注 Agent 能否自主选择必要工具、依据业务模型完成研发、取得真实反馈并迭代、完成必要测试、核实资产一致性和适用条件；不以调用次数、脚本数量或仅有接口注册作为验收依据。按 [04 研发效能度量](../04-data-engineering.md#91-研发效能度量) 观察修改到测试反馈耗时、人工介入、诊断修复与交付耗时，不预设提升比例。

当前 SKILL.md 使用 df-api-service（Restish）及 Native DTO Build，本地 Job/Task/Step/属性绑定 references 已随 Skill 分发。核心发现与字典接口（主题/产品/Schema 含 Paimon/字典/ID/厂商/系统/租户/偏移/告警组/任务组/消息与NLP源/映射函数/ETL参数5级作用域/状态枚举）、四类作业（`etlType=0/1/2/3`）从零新建与回读（含 `checkBigDataJob`/`lakeMetadata/*`/`tag-sql` 边界）、从零拼装 `TableInput → TableOutput` 保存回读、`generateSql`、`previewExecute/preview` 及零写入 `testDfTask` 跑通 Flink `SUCCESS` 终态与 `readLog`（含刷新/映射无持久化副作用与同表名冲突约束）、非 DF 任务表单枚举及常量 SQL 跑通 `SUCCESS`、调度枚举与删除及 `batchCreateSchedule` 避坑、跨机构共享（`saveJobShares`）及 Excel 导出→`preLoadExcels`→`saveUpgradeJob` 往返与 `adaptMetadataCase` 均已实测补齐；真实业务数据验收、一键入湖/整库同步实际写数运行、Build 与 Multica 可移植性仍以真实验收为准。
