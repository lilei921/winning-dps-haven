# DF ETL Development Skill 设计方案

日期：2026-12-09  
状态：设计阶段，待实现及真实环境验证  
候选 Skill：`df-etl-development`

## 1. 定位与目标

ETL 研发的本质是：根据已确认的业务需求及源、目标数据模型，构建正确的数据转换逻辑，通过真实执行与数据验证不断迭代，最终形成可维护、可复用、可交付的工程资产。

`df-etl-development` 面向 Data Engineer Human / Agent，提供基于 DataFactory 原生能力进行 ETL 作业创建、复用、修改、校验、调试、诊断和构建的专业研发方法。Agent 像软件工程师研发代码一样研发 ETL，以 Haven 为工程工作空间、DF 为原生研发与执行平台，通过真实反馈形成可信工程资产。

依据 [01 设计原则](../../../00-docs/design/01-design-principles.md)、[03 平台能力](../../../00-docs/design/03-platform-capabilities.md) 和 [04 数据研发工程化](../../../00-docs/design/04-data-engineering.md)，遵循 First Principles、KISS、YAGNI、Native First、Specialist Focus、One Rule One Owner。以真实研发目标推导能力，不从现有接口或历史人工研发流程推导目标架构；历史资料用于验证和吸收实践经验，不构成必须继承的实现约束。

## 2. 专业职责与边界

| 对象 | 职责 |
| --- | --- |
| Data Engineer Agent | 理解需求、选择源数据与实现方案、设计 SQL 或映射、判断错误与结果、决定技术修复 |
| df-etl-development Skill | 提供可复用的 DF ETL 研发方法：定位、创建与修改、校验、测试、诊断、构建 |
| DF MCP / API | 暴露结构化原生能力及操作反馈，沿用产品权限和确认契约 |
| DF | 维护实际 Job / Task / Node 配置、原生规则、校验、执行、状态、日志和导出 |
| DB Tools | 提供真实元数据、必要数据查询及独立验证证据 |
| Haven / Git | 维护知识和工程资产版本、差异及交付基线 |

```mermaid
flowchart TD
 C["业务需求 / 源与目标模型 / 工程基线 / 环境"] --> A["Data Engineer Agent<br/>理解、设计、研发决策"]
 S["df-etl-development Skill<br/>专业研发方法"] --> A
 A <--> D["DF 原生 MCP<br/>配置、校验、调试、导出"]
 A <--> B["DB Tools<br/>元数据、数据及独立验证"]
 A <--> W["Haven Workspace / Git<br/>知识、SQL、工程资产"]
 A --> O["经过必要测试的 ETL 工程资产"]
```

Skill 不承担政策解读、指标业务定义、源系统知识治理、模型审批、BI 口径和展示验证、生产发布、实施交付或回流编排。相关专业责任见 [05](../../../00-docs/design/05-roles-and-collaboration.md)、[06](../../../00-docs/design/06-implementation-delivery.md)、[07](../../../00-docs/design/07-asset-feedback-and-reuse.md)。可以按任务使用必要 DB 证据和业务知识，但不复制业务规则、不替代责任人的语义决策，不重建 DF 执行器、编译器、SDK、统一 Gateway 或固定编排框架。

## 3. 研发场景与能力

| 场景 | 典型任务 | 必要能力 |
| --- | --- | --- |
| 新增开发 | 新增标签加工或 HDW 抽取任务 | 创建/复用 Job、Task，编写 SQL 或配置映射，测试 |
| 需求变更 | 已确认指标加工逻辑调整 | 定位实现、修改、必要回归 |
| 缺陷修复 | 标签为空或数据错误 | 诊断、最小修复、复验 |
| 来源适配 | 替换源系统或兼容族 | 复用基线，调整 SQL、映射及依赖，验证 |
| 模型变更 | 目标模型增加字段 | 更新实现及映射，核实模型契约 |
| 运行诊断 | 任务执行异常 | 查询实例、日志、元数据、定位原因 |
| 工程构建 | 形成可交付的作业资产 | 导出、转换、同步、比较 |
| 资产检查 | 核对 SQL 与实际配置 | 查询、比较、依赖核实 |

不同场景共享同一 Skill 的六组专业能力，不按场景拆分独立 Skill 或 Agent。

| 能力 | 方法与产出 |
| --- | --- |
| Inspect | 获取实际环境及对象身份、SQL、节点、映射、变量、依赖和配置基线 |
| Edit | 根据业务与模型契约创建、复用或修改 SQL、Job、Task、Node 及必要映射，形成候选实现 |
| Validate | 核对实际语法、字段、类型、参数、映射、节点结构及目标契约，获取必要校验证据 |
| Test | DF 原生 Task / Job 调试及必要数据验证，获取本次执行状态、日志与结果 |
| Diagnose | 结合实际错误、元数据和结果差异，定位根因，由 Agent 决策修复或反馈阻塞 |
| Build | 从经过必要测试的实际 Job 导出，转换并同步 SQL、配置快照及必要证据引用 |

## 4. 研发工程反馈循环

软件工程的 Edit、Compile / Validate、Unit Test、Integration Test、Debug、Build 和 Review 对应 ETL 的 SQL/配置研发、原生校验、Task 测试、必要 Job/上下游测试、错误诊断、原生导出与资产审查。此处是专业研发方法，不是强制状态机；总体工程交付、Commit & Push 及 BI 测试由 [04](../../../00-docs/design/04-data-engineering.md) 定义。

```mermaid
flowchart TD
 C["Context：已确认需求、模型、基线、环境"] --> E["Edit：创建、复用或修改 SQL / 映射 / 配置"]
 E --> V["Validate / Apply：必要校验及应用至授权研发环境"]
 V --> T["Test：原生执行、日志、结果及必要数据验证"]
 T --> Q{"必要测试有通过证据？"}
 Q -->|失败，有依据且获准修复| D["Diagnose：定位实际问题"]
 D --> E
 Q -->|业务依据、权限或必要证据缺失| X["明确 BLOCKED，反馈责任人"]
 Q -->|通过| B["Build：导出、转换、同步实际被测资产"]
 B --> R["Review：Diff、配置一致性及证据"]
 R -->|不一致| D
 R -->|通过| O["交付 ETL 工程资产"]
```

- Context：只获取当前任务所需业务依据、模型契约、工程基线、环境及权限。已有作业按真实 Job / Task / Node 身份定位；新作业按真实源、目标模型和已有原生模板设计。
- Edit / Apply：SQL 型任务优先修改独立 SQL，再应用到对应节点；非 SQL 型任务直接研发原生配置。变更限于任务范围，检查实际基线与并发漂移，应用后回读确认。
- Validate / Test：优先复用原生校验及调试；必要时使用获准 DB 工具。缺少独立校验接口时以真实测试补证，不假定已存在编译接口。根据影响范围选择 Task、Job、上下游及必要数据验证。
- Diagnose：根据本次真实执行反馈区分配置、运行、数据和业务语义问题，只有新证据支持时才重试。语义未确认、权限不足或不能安全执行时反馈责任人。
- Build / Review：从已验证实际配置生成资产，核实变更范围、被测配置、导出结果及 SQL 一致性；必要测试或构建失败时不宣称研发交付完成。

按任务选择执行路径。例如只读查询只需 Inspect；排障可以止于 Diagnose；单独导出只需原生导出及文件核实，不等同于新研发成果已通过 Build。新增、修改和修复任务按必要验证完成闭环。Apply 是向获准研发环境应用实现，不等同于生产发布。

## 5. SQL、DF 与 Haven 工程资产

以 [04 第 7 节工程资产契约](../../../00-docs/design/04-data-engineering.md#7-工程资产契约与依赖) 及 [DF 配置存储规范](../../../08-knowledge/df/configuration-schema.md) 为准。

| 资产 | 定位 |
| --- | --- |
| 独立 SQL | SQL 型任务日常研发及横向 Review 的唯一文本维护入口 |
| DF 实际配置 | 当前环境的真实运行配置 |
| 原生 XLSX | DF Job 完整原生导出快照及证据 |
| 模型化 JSON | 依已验证映射形成的完整配置快照，用于阅读、Diff 和审查 |

Task 是研发及实现复用单元，Job 是原生配置及构建单元，Node 是具体配置和脚本所在对象。不是四套独立维护入口。

```mermaid
flowchart LR
 W["Haven：业务、模型、SQL / Job 基线"] --> A["Agent：研发候选实现"]
 A --> D["DF：应用配置、原生调试"]
 D -->|状态、日志、数据反馈| A
 D -->|必要测试通过| B["Build：原生 Job 导出"]
 B --> G["Haven：SQL / XLSX / JSON 同步及 Review"]
```

SQL 型任务应将本地 SQL、实际被测 Node / Task 和导出脚本核对一致；多节点脚本保留对应关系和执行顺序。非 SQL 型任务直接维护节点及字段映射，不强制生成 SQL。Build 保留原始导出，按已验证映射转换 JSON，更新受影响依赖及适用条件；不分别手改两份权威逻辑，不在每轮编辑中强制重新构建完整配置。DF 实际配置发生外部变化时先比较、核实并按影响复验，不覆盖无关变更。

原生导入格式以真实能力为准，不假定模型化 JSON 可直接导入。导出与被测配置的一致性不能核实时保留事实及限制，不将未验证快照混入正式交付基线。最终提交、发布和实施验收分别沿用现有工程及交付规范。

## 6. DF 面向 Agent 的原生能力

从真实任务推导目标能力，以 [DF MCP 使用指南](../../../08-knowledge/df/mcp/df-mcp-user-guide.md) 为现有产品知识入口，调用前核对目标环境实际 Tool Schema、权限与行为。

| 研发能力 | 已记录的原生工具或机制 | 待验证事项 |
| --- | --- | --- |
| 定位与读取 | job_page、job_getDetail、task_getDetails、task_getTaskDetail | 真实环境和对象身份、完整配置 |
| 创建/复用 Job | job_save、job_copyJob | 新建及复制语义、实际环境适用性 |
| 创建/修改 Task | task_saveDf、task_saveSql、task_stepTemplate、task_generateMapping | SQL 型及节点映射型任务，保留完整结构 |
| 元数据 | datasource_page、datasource_getDetail、meta_getSchemas、meta_getTables、meta_getColumns | 真实数据源、schema、字段与类型 |
| 校验与预览 | task_previewSql、原生配置校验及必要 DB 验证 | SQL 输入预览不是通用 SQL 编译或回滚执行校验 |
| 原生测试 | task_testDf、task_testSql、job_test | 执行范围、真实实例关联、终态及影响 |
| 状态与日志 | task_debugLogs、monitor_pageTaskInstance、log_getTaskLogs、get_job_log_detail、read_job_log | 当前测试实例的可定位反馈 |
| 构建 | job_export | 原生文件落盘、完整性及与被测配置一致 |
| 恢复工程资产 | DF 原生导入 | MCP 可用性及导入导出往返尚未确认 |

表内工具为仓库记载，非实测结论，不在 Skill 内复制工具参数手册。现有 task_saveDf 更新需先读取完整 TaskDfDto，仅修改目标字段后整份回传，保留 stepList、hopList、映射等无关配置；task_saveSql 等按实际 DTO 契约处理。原生确认参数（如 confirmed）不能代替用户授权和平台权限。

目标能力优先级按真实闭环影响确定：

| 优先级 | 产品原生能力要求 |
| --- | --- |
| P0 | 精确对象定位、读取和修改；Task / Job 原生测试；可关联执行实例及结构化错误、日志和结果；原生导入导出 |
| P1 | 独立 SQL / 配置校验；配置版本或并发冲突检查；细粒度数据预览与测试范围控制 |

当前优先复用已记录的完整 DTO 及原生调试机制，真实案例证明存在缺口时向 DF 产品研发反馈，优先改进产品原生能力，不为目标能力逐项新增 MCP Tool 或在 Haven 重建客户端。并发检查列为产品改进方向不代表当前可忽略覆盖风险；无法可靠避免覆盖时停止写入。旧版 processdesign 兼容性及部分环境的 job_export 能力仍待验证。

## 7. 测试与验收边界

| 层次 | 验证内容 | 专业边界 |
| --- | --- | --- |
| L1 配置正确 | SQL、字段、类型、映射、节点、参数 | Skill 提供校验方法 |
| L2 运行正确 | 实际 Task / Job 调试、状态、日志 | Skill 提供原生测试方法 |
| L3 数据正确 | 模型契约、主键、粒度、完整性、加工语义、必要回归 | Skill 支持取证，Agent 依据已确认业务及模型判断 |
| L4 业务产品正确 | 指标分子分母、BI 明细、计算和展示 | 指标/BI 研发与实施验证，按专业职责协作 |

低层成功不能替代高层证据。SQL 不报错、调试提交成功、旧实例成功或零行成功均不能独立证明本次业务正确。测试按变更范围选择，涉及增量、去重、上下游或完整 Job 的变更须覆盖必要集成证据；业务预期不得只用待测 SQL 自身推导。

真实测试可能写目标表或改变运行状态，需确认环境、数据源、写入模式、数据范围和执行授权，避免影响生产及并发任务。不默认调度执行、发布或生产写入。必要时使用获准只读 DB 查询、可控测试数据或确实适用的事务回滚验证；回滚不能保证外部副作用被撤销，不设为所有任务的强制门禁。测试证据关联本次执行、实际配置、范围、结果及限制，遵循 04 的交付检查。未获得必要证据则明确未通过或阻塞。

## 8. 知识与工程资产引用

| 专业知识及资产 | 权威归属 |
| --- | --- |
| 指标、标签及业务规则 | 02-indicators |
| 源系统身份、模型和取数知识 | 03-sources |
| 源、目标物理模型及契约 | 04-models |
| SQL、Job 基线、配置快照、真实依赖和适用条件 | 05-etl |
| DF 产品知识、配置结构和 MCP 参数 | 08-knowledge/df |
| 跨作业通用 ETL 技术方法 | 08-knowledge/technical/etl |
| 环境与现场上下文 | 10-config |
| DF ETL 专业执行方法 | 本 Skill |

按任务检索必要上下文，不固定加载全部目录，不在 Skill 内复制知识、规则、接口文档或现场配置。知识缺口反馈对应责任人，按实际证据补充权威资产；不以未核实事实生成可交付 SQL。不得将凭据、患者明细或未经授权的敏感数据写入共享 Git。

## 9. 历史实践参考

[参考资料目录](../../../00-docs/references/README.md) 中的 [HDW-ETL 作业自动校验更新 Skill](../../../00-docs/references/8、HDW-ETL作业自动校验更新Skill/)、[6-df-job-auto-config](../../../00-docs/references/skills/6-df-job-auto-config/SKILL.md)、[7-df-job-export](../../../00-docs/references/skills/7-df-job-export/SKILL.md)、[bitool-win](../../../00-docs/references/bitool-win/) 是实际研发经验的来源，不作为目标实现或固定编排。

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

```text
09-agent-assets/skills/df-etl-development/
├── DESIGN.md
└── SKILL.md   # 待实现
```

第一版只实现 SKILL.md，建议包含 Description、Context、Inspect、Edit、Validate、Test、Diagnose、Build、Completion、Boundaries。围绕当前专业职责、方法、结果与必要边界，不解释历史演进，不复制产品知识或全局工程规范。按实际需要引用既有知识。只有真实场景证明需要独立确定性程序时才添加脚本，不预建 scripts、config、references、templates、独立 CLI、MCP Server 或发布包。

## 11. 最小实践与验收

| 案例 | 关键闭环 |
| --- | --- |
| SQL 型：神经系统专业标签前置 Task | 读取固定 SQL / Job 基线及已确认业务依据，定位真实 Node，完成有依据的最小变更，应用、原生调试、数据验证、按需修复、完整 Job 导出和资产一致性核对 |
| 非 SQL 型：HDW TableInput → TableOutput | 核实源表及目标模型，创建或复用 Job / Task，配置输入输出节点和字段映射，原生调试、数据验证及完整配置构建 |

先完成 SQL 型最小闭环，再验证非 SQL 型创建/复用能力；优先复用已有安全研发环境和真实任务。必要时验证已导出 Job 在获准环境中的原生恢复能力，未验证的导入能力不宣称可用。不提前覆盖所有节点、方言、厂商和医院。

验收关注 Agent 能否自主选择必要工具、依据业务模型完成研发、取得真实反馈并迭代、完成必要测试、核实资产一致性和适用条件；不以调用次数、脚本数量或仅有接口注册作为验收依据。按 [04 研发效能度量](../../../00-docs/design/04-data-engineering.md#91-研发效能度量) 观察修改到测试反馈耗时、人工介入、诊断修复与交付耗时，不预设提升比例。

本方案仅定义目标设计与最小实践，尚未实现 SKILL.md，未执行真实 DF MCP 测试、创建、修改、导入、导出或部署。实际可用能力、授权及测试结果以真实环境验证为准。
