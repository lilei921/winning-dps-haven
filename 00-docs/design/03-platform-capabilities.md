# 03 面向 Agent 的平台能力

## 目标

推动 DF、BI 和 BI 知识图谱平台从主要面向 Human 的交互模式演进为面向 Human 与 Agent 的专业能力体系，使两类使用者在 Haven Workspace 通过工程化方式开展工作。依据 [02 AI-Native 总体设计](02-workspace-architecture.md#三ai-native-设计) 和 [01 设计原则](01-design-principles.md)：GUI / API / MCP 共享产品原生业务逻辑、权限、校验、执行与反馈能力，避免形成两套实现。

## AI-Native 产品能力要求

面向真实 Agent 任务设计和验收原生能力，而不只围绕 GUI 页面或对话助手设计接口。以下六项是 Haven 场景的设计参考，不是外部行业标准、强制统一接口或产品成熟度评分体系。按实际任务覆盖必要能力，不要求每个只读接口同时满足全部执行特征。

| 特征 | 目标要求 | 最小验证依据 |
| --- | --- | --- |
| Discoverable · 能力可发现 | 能找到适用的原生能力、对象、参数及范围 | 真实 Tool Schema / API 契约、对象和环境定位 |
| Understandable · 语义可理解 | 对象、字段、业务规则、返回及错误语义清晰 | 可解释的实际参数和返回、来源、版本、适用条件 |
| Actionable · 能力可执行 | 在权限及确认范围内调用原生读写与执行能力 | 实际调用并核实所操作的对象、配置和结果 |
| Observable · 执行可观测 | 获得真实状态、日志、必要结果及可定位失败原因 | 实际执行状态、日志或对应查询证据 |
| Verifiable · 结果可验证 | 支持必要校验、测试、实际结果比对及证据追溯 | 与实际配置、环境及业务预期关联的测试与结果 |
| Governable · 过程可治理 | 原生权限、环境、版本、责任、审批与数据访问边界 | 真实授权、访问范围及操作/结果引用；不由 LLM 自行豁免 |

MCP 可支持发现、理解及执行的一部分能力，但 MCP 化不等于 AI-Native 化。优先复用已存在的原生 API、MCP、GUI 和日志能力，按真实闭环缺口开放结构化、可定位的操作与反馈。不得为了 Agent 再实现 DF 执行引擎、BI 计算引擎或图谱管理规则，不新增统一 Gateway、工具治理平台或固定编排。

```mermaid
flowchart TD
 H["Human"] --> G["GUI"]
 A["Agent"] --> M["API / MCP"]
 G --> P["各产品自己的统一原生能力<br/>业务规则 / 权限 / 校验 / 执行 / 反馈"]
 M --> P
 P --> D["DF"]
 P --> B["BI"]
 P --> K["BI 知识图谱"]
```

逻辑图表示每个产品自身 GUI 与程序调用复用同一底层能力，并非三产品共享一个物理引擎。

### 产品级演进重点

| 产品 | 从主要面向 Human 的能力，演进到 Human / Agent 共用能力 |
| --- | --- |
| DF · Data Engineering | 从可视化配置与调试到可查询 Job / Task / Node、细粒度修改、结构化校验错误、按需原生测试、状态/日志/结果与配置交付；详细能力见下文 DF |
| BI · BI Engineering | 从指标配置与可视化消费到资产发现、技术口径研发、原生计算、分子分母及明细、组件/筛选/展示验证及配置交付；ChatBI / 自然语言问数是消费场景，Haven 当前聚焦研发场景，详见下文 BI |
| BI 知识图谱 · Knowledge Infrastructure | 从知识门户与辅助问答到按任务检索、Context Retrieval、GraphRAG、血缘、影响分析及证据化知识服务；提供可追溯的来源、版本与适用条件，支持按权威归属受控审核和回流，不采用其全自动研发流程；详见下文协同边界 |

能力要求由实际专业任务驱动，目标能力与已有实现、调用实测及实际业务结果明确区分。Haven 的体系级能力关系见 [02](02-workspace-architecture.md#从产品级-ai-native-到体系级-ai-native)。

讨论依据：[39 · AI-Native 产品与 Haven 体系转型](../discussions/transcripts/39-2026-12-08-ai-native-product-and-workspace.html)。

## 面向 Agent 的现有平台能力整合

围绕真实专业任务，Human / Agent 使用 Haven 中的业务知识、工程资产、Instructions、Skill 与环境上下文，按需发现并调用下表能力；原生 API / MCP / GUI / DB Tools 承担确定性操作与强制权限。不新增统一 MCP Gateway、二次平台、固定工作流编排或统一 Agent Runtime。逻辑架构见 [02](02-workspace-architecture.md#面向-agent-的能力整合与工程反馈)。

| 平台 | 能力定位 | Agent 的目标用法 |
| --- | --- | --- |
| Haven / Git | Knowledge & Engineering Workspace | 获取固定版本的上下文，修改、比较及版本化资产 |
| BI 知识图谱平台 | Knowledge Discovery / Serving | 知识及资产检索、GraphRAG、关系、血缘、影响分析、按需规则查询 |
| DF | Data Engineering | 数据源及模型查询、Job / Task / Node 配置、SQL 测试、执行、日志、原生导出 |
| BI | BI Engineering | 数据集、指标技术口径、画布配置、原生计算及展示查询、配置导出 |
| WxP MCP | Model Discovery | 按需发现 WiNEX 模型画布、表、字段及关系，结合实际环境核实 |
| DB | Data Exploration & Verification | 实际元数据、数据探索、SQL 及独立业务证据 |
| TFS | Task Management | 获取任务和责任、审批、记录版本及实际交付证据 |

一次典型任务：从 TFS 与 Haven 固定版本获得业务依据 → 按需用图谱发现相关资产及影响范围 → 通过 WxP / DB 获取必要源模型或真实数据证据 → 修改工程资产、调用 DF 原生工具调试 → 按需用 BI 原生查询验证实际数据产品 → 按 [04](04-data-engineering.md#4-研发工程反馈循环) 形成经过测试的交付物与证据。工具按实际需求选择，缺少图谱不阻断其他已获准的 Git / DF / BI / DB 路径。

### BI 知识图谱平台协同边界

知识资产化的专业知识体系、规范与能力要求由 Haven 从第一性原理设计并用代表性资产验证；知识管理、存储、图谱关系、索引、检索及知识服务的产品能力由 BI 知识图谱平台承接。回流持续化由 Haven 实现专业增量治理工作流，按授权调用图谱原生写入、更新及查询能力；不将回流工作流交由图谱平台的全自动研发流程，也不在 Haven 重建知识平台。具体权威归属和同步契约在对接阶段逐类验证。

优先评估其知识目录、混合检索、GraphRAG、政策和指标查询、模型与工程资产关联、上下游血缘及影响分析等独立能力；规则校验、知识治理、入图与同步按真实需求及权限评估。**整合平台能力，不采用其全自动研发流程或固定步骤研发编排。** 当前是目标能力与对接方案设计，尚未完成正式对接及独立能力验证；不以是否入图作为研发准入条件。

坚持 One Rule One Owner：Haven/Git 保持现有知识与工程资产的版本化维护入口，图谱可按固定版本引用、索引或受控同步；TFS 保持任务、决策与验收事实；DF / BI / DB 保持实际配置与运行事实。对接时再逐类核实图谱特有资产的权威归属、身份及版本引用、读写权限和同步差异，不假设已有完整同步或双向自动覆盖，不重复维护同一业务规则，不将患者明细及凭据入共享 Git 或未经授权入图。图谱检索结果不能代替正式政策或真实运行证据。

### 已有技术基础与待验证能力

| 能力 | 仓库事实及证据 | 仍需验证 |
| --- | --- | --- |
| DF 原生 API | [实测调用](../../08-knowledge/df/api/README.md)、[OpenAPI 契约](../../08-knowledge/df/integration-openapi/README.md)；已观察 Job/Task 查询、保存及回读、运行与日志；[df-api-service](skills/df-api-service.md) 已统一采用 Restish，[真实 DF POC](../references/restish-poc-df/README.md) 覆盖机构查询、登录、原生 DTO 传输、配置修改回读及 DF 调试 SUCCESS；[df-etl-development](skills/df-etl-development.md) 执行定义已实现 | 目标运行机及跨环境验收、业务修改后的成功运行和独立验数、完整参数与调度采集、Native DTO 跨环境部署；POC 或实现完成不等于完整业务及生产验收 |
| WxP MCP | [WxP 查询知识与采集记录](../../08-knowledge/wxp-mcp/README.md) 涵盖 WiNEX HIS、病案、护理文书、EMR 模型发现 | 具体模型适用性、实际数据库字段与语义，模块枚举缺口 |
| BI | [BI 产品知识](../../08-knowledge/bi/README.md) 及本设计的目标能力 | 实际配置修改、计算、明细、筛选与画布查询、导出能力及权限 |
| 知识图谱 | [协同讨论](../discussions/transcripts/29-2026-12-03-reef-knowledge-graph-platform-integration.html) 中对功能资料的分析 | 可独立调用能力、真实 API/MCP、固定版本引用与受控入图 |

优先通过实际任务完成最小闭环，识别阻塞交付的原生工具缺口；不要求全部工具均 MCP 化后才开展研发。讨论依据：[38](../discussions/transcripts/38-2026-12-07-agent-platform-integration-and-engineering-loop.html)。

## DF

| 能力域 | 目标能力 |
| --- | --- |
| 数据源与元数据 | 查询数据源身份、表、字段、类型及结构；不暴露凭据 |
| SQL | 校验、测试执行及获取结果 |
| 数据集成与加工 | 查询、创建、更新作业；支持 SQL 与源目标映射 |
| 调度 | 配置调度规则、任务依赖 |
| 运行与诊断 | 触发执行、查询状态、读取日志及结果 |
| 配置 | 导出、比较、导入作业及调度配置 |

元数据查询可以帮助源系统知识核实，但数据库结构不能自动证明业务语义。

### Source Discovery 所需能力

两个核心流程共享 [11 源系统探索](11-source-system-knowledge.md#源系统探索source-discovery)。优先复用现有 DB / DF GUI、API、MCP；以下是能力需求，不代表工具已经实现。

| 能力 | 最小要求 |
| --- | --- |
| 资源身份 | 定位实际环境、授权数据源及系统实例，核实连接身份 |
| Metadata | 按需获取 schema、表/视图、字段、类型、注释、约束及可获得的键关系，区分实际 catalog 与配置快照 |
| Data Profiling | 获准、有界、只读查询必要分布、空值、重复、枚举、时间范围及关联基数 |
| 取数验证 | 执行必要查询，取得可定位的结果、范围及失败原因；不可自动退回其他环境 |
| 数据与权限 | 原生权限约束，限制查询范围和数据量，不将患者明细、敏感连接及凭据写入共享 Git |

Agent 负责语义判断、证据核对及知识组织，工具执行元数据获取和 SQL。不预建统一扫描服务、元数据平台、生成引擎或重复 MCP 封装。

### 知识与工程增量治理能力

按 [07](07-asset-feedback-and-reuse.md) 真实需求复用文件解析、元数据查询、脱敏清洗、差异比对、确定性校验、受控写入及结果查询能力；专业语义、资产归属及审核由对应责任人判断。知识图谱写入、更新及索引须实际验证，不默认双写或引入独立回流服务。实施交付不依赖知识库写入完成。

### OpenAPI 与 CLI Runtime

采用 **OpenAPI as Contract · CLI as Runtime · Skill as Method**。DF 统一采用官方 Restish v2.3.0 作为 API CLI Runtime，Human 和 Agent 共用产品既有 Nginx 网关、原生业务逻辑与权限。Agent 负责专业决策，Skill 提供可复用调用及研发方法，Restish 执行确定性请求；不逐接口重建 CLI、MCP Tool、SDK 或独立 HTTP Runtime。BI 等其他产品按真实契约与实际场景验证后复用此方案，不预设已完成接入。

| 设计维度 | 正式要求 |
| --- | --- |
| 产品契约 | 每个微服务负责发布与部署版本匹配的独立 OpenAPI，优先 3.0.x；Frame 推进 Swagger 2.0 向 OpenAPI 3.x 标准化，Integration 完善现有契约。不强制合并微服务契约。 |
| 网关与发现 | 对外 paths、servers 与实际 Nginx 路由一致；优先相对 server，例外按 Path / Operation 声明，不暴露内部地址作为调用入口。operationId 稳定、易读；明确可调用业务范围。 |
| 原生传输 | 准确描述 Method、参数、请求响应、认证、业务错误及异步状态、文件媒体类型；Schema 反映实际 HTTP Wire Format，已按 String 序列化的 Java Long 声明为 string，保留实际数值语义，不批量改写所有 int64。优先修正产品发布契约，不长期维护第二套完整契约。 |
| 环境与版本 | 契约版本与环境、机构、身份分开管理；兼容环境可复用同版本契约，不兼容时按部署选择。任务启动前提供明确目标、可信契约、授权和必要配置；Skill 独立运行，不依赖全局注册、固定 Workspace 或逐机器手工导入。 |
| 安全与结果 | 复用原生认证授权及机构隔离，限定目标 origin 与任务范围；配置写入、执行及未知副作用须具备授权。区分传输结果、业务结果和运行终态，写入或执行结果未知先核实，不自动重放。 |

P0 优先补齐 Frame 契约标准化、Integration 真实路由/参数/模型及认证声明、非交互接入和目标运行环境验收；P1 按真实任务补充运行状态、日志、文件传输及业务闭环证据。产品发布契约由产品研发承担，具体调用及认证实现由 [df-api-service 专项设计](skills/df-api-service.md) 维护，接口契约快照与实测用法见 [DF 产品知识](../../08-knowledge/df/README.md)。选型与验证记录见 [OpenAPI CLI 讨论](../discussions/2026-12-12-openapi-cli-runtime.md)。未验证的目标环境、业务操作或部署能力不得据实现完成宣称验收通过。

### ETL 开发与回流

DF 面向 Agent 优先采用 Native API First，通过 df-api-service 使用 Restish 读写原生对象，按任务需要落盘至获准目录或 Workspace、读取、编辑及 Diff；不要求将完整 DTO、日志或批量资产传入 LLM Context，不以 MCP 注册为前置条件。ETL 专业研发方法见 [df-etl-development 专项设计](skills/df-etl-development.md)。Human 仍可使用 GUI；其他平台按实际能力选择 API 或 MCP。

研发使用 JobDetail、各类型 Task DTO、必要 ScheduleJobDto 及独立 SQL；按授权调用原生查询、保存、调试、日志及数据验证，Build 回读并同步已测试配置，遵循 [04 工程资产契约](04-data-engineering.md#71-作业sql模型依赖及唯一维护入口)。部署使用已验证的原生导入机制，Package 与 Deploy 独立于日常研发，见 [06](06-implementation-delivery.md#3-标准版本发布)。不默认对生产作业直接写入。

| 优先级 | 原生能力建设与验证 |
| --- | --- |
| P0 | Job 查询、导出、导入；Task 查询、修改、独立执行（核对依赖）；执行结果及日志查询 |
| P1 | Node 查询与修改、配置校验、Job 创建、Task 新增 |
| P2 | 调度配置与发布 |

优先验证已存在 DEV 作业的 API 研发闭环与原生配置采集，独立验证部署契约，不让后者阻塞前者。不为每个接口新建 MCP Tool、SDK、CLI 或 ETL DSL。只有真实重复工作证明需要时才提取最小确定性文件处理方法。

## BI

业务范围包括运营决策、质量指标、公立医院绩效考核三个板块。下表为三个板块可共用的技术能力规划，不代表独立平台或独立实现。

| 能力域 | 目标能力 |
| --- | --- |
| 数据集 | 查询及维护数据集 |
| 指标与计算 | 查询、创建、更新指标、表达式、过滤条件 |
| 测试 | 执行指标计算、获取测试结果 |
| 画布与组件 | 查询、创建、更新画布、图表、表格及筛选器 |
| 页面与发布 | 配置布局、发布、查询实际版本 |
| 配置 | 导出、比较、导入指标及呈现配置 |

### BI 原生研发反馈能力

BI 采用 [bi-api-service](skills/bi-api-service.md) 统一两份独立 Metric / Server 契约的 Restish 调用方法，通过 [bi-development](skills/bi-development.md) 开展技术口径、加工、指标、模型及展示研发。契约离线派生及执行定义已实现，真实 Restish、认证、网关与业务闭环待验证。

BI 原生配置应用、实际指标计算、原生聚合及明细查询、筛选和画布/组件结果验证、配置导出，是闭合数据研发反馈的关键目标能力。按变更范围核对实际配置、统计期间、数据水位、筛选参数和展示结果；直接数据库查询可用于独立预期及诊断，但不能证明 BI 实际展示正确。缺少原生 API/MCP 时，可复用获准 GUI 的真实查询及证据；无可靠证据时明确 BLOCKED，不模拟成功。

DF、BI 的 Edit / Validate / Test / Build 执行与验收统一见 [04](04-data-engineering.md#4-研发工程反馈循环)。DF 资产和配置一致性见 [04](04-data-engineering.md#71-作业sql模型依赖及唯一维护入口)。Compile 是 SQL/配置校验的工程抽象，Build 是从已测试的实际配置导出并形成可版本化产物，不引入独立编译器或构建平台。

## API、MCP、Skill

- API：产品原生确定性操作与权限边界。
- MCP：向 Agent 暴露结构化产品能力，优先复用已有 API。
- Skill：专业场景方法及工具使用指导，不重复实现 API。
- Agent：理解需求、判断语义、选择工具及验证结果。
- Haven：提供持久化共享上下文和工程资产。

能力按真实场景增量开放。为标准版本发布、现场适配与回流提供实际配置查询、导出、比较、导入及验证能力，支持定位实际部署版本；交付见 [06](06-implementation-delivery.md)，增量治理见 [07](07-asset-feedback-and-reuse.md)。优先验证元数据、SQL、ETL 配置、指标配置与测试，再按需扩展调度、画布、页面与发布。对生产写入和执行沿用平台现有权限与发布机制。

## 政策与指标专业能力

通用文件转换优先评估已有 file-to-md Skill；其现有能力以表结构类文档为重点，不能直接假定对所有政策版式、公式、脚注均保真。政策提取与指标解析使用独立专业方法，具体标准由产品领域维护，Skill 引用而不复制规则与受控字典。政策解析、指标解析 Skill 的整理及实现待真实案例验证；先沿用现有 7 列、42 列规范，不建设统一编排引擎。关键业务语义仍分别由 Human 审批。详见 [08](08-policy-knowledge-and-extraction.md)、[09](09-indicator-knowledge-and-analysis.md)。

## 实施路线

1. 建立 Haven 基础规范，迁入一个真实业务专题的政策原件及对应 Markdown、指标、源系统知识和模型（须先确认访问控制及资料授权）。
2. 使用 Git 和 TFS 完成一个端到端数据产品，识别实际缺失能力。
3. DF、BI 优先开放阻塞交付的原生能力及 MCP，支持配置可版本化；按实际任务评估知识图谱独立知识服务、证据和受控同步能力，不以正式对接完成为研发前置条件。
4. 沉淀成熟 Skill，逐步提高源系统复用、影响分析、测试和交付效率。

本文件区分目标能力与实测基础；DF 现有 API 实测范围见产品知识，尚未完成 API 研发闭环及 Native DTO 跨环境部署验收，BI 能力仍按真实任务核实。

## 待讨论：环境选择与连接能力

DF、BI、数据库工具及 MCP 应能使用明确选择的环境和受权限控制的连接，提供可核实的资源身份。诊断优先只读访问；机构级 Environment Profile、数据源及客户端原生配置的组织边界见 [10-config](../../10-config/README.md)。任务启动前按明确环境引用提供获准工具、数据源及 Workspace，优先复用已配置的 Runtime 和原生连接；动态装配能力需验证，不预设所有 MCP 均支持动态环境选择。

## 待讨论：MCP 资产归属

Haven 拟集中维护面向业务任务的 Agent、Skill、MCP 使用资产或引用；DF/BI 产品原生 API 和产品 MCP 实现仍由各产品研发仓库维护。实际连接、凭据、权限及客户端原生配置沿用现有机制，避免重复维护。详见[Agent 资产目录与职责边界](../discussions/05-2026-11-28-agent-assets.md)。
