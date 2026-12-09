# DF ETL Maintenance Skill 设计方案

日期：2026-12-09  
状态：设计方案已记录，待实现及真实环境验证  
候选 Skill：`df-etl-maintenance`

## 1. 背景与目标

从 [HDW-ETL 作业自动校验更新 Skill](../../../00-docs/references/8、HDW-ETL作业自动校验更新Skill/) 中提取与 DF ETL 作业维护有关的专业方法，将原有 Python + REST API 操作方式切换为 DF 原生 MCP，形成独立、通用的 MCP Native Skill。适用于 HDW、标签前置、ODS 抽取及其他由 DF 承载的 ETL 作业，而非仅服务于专科质控。

遵循第一性原理、KISS、YAGNI、Native First、One Rule One Owner。目标不是逐行移植旧 API 脚本，也不是重新实现 DF 执行引擎、统一 Gateway 或独立编排框架，而是验证 Agent 使用原生平台完成研发反馈循环的能力。

## 2. 职责与边界

Skill 聚焦 DF ETL 作业查询、配置与 SQL 修改、原生调试、日志分析、修复重试和配置导出。Agent 负责专业语义判断、SQL 修改及结果判断；Skill 负责可复用场景方法；DF MCP 负责确定性操作；DF 负责原生权限、规则和实际执行；Haven Workspace / Git 负责工程资产版本化。

```mermaid
flowchart TD
 A["Human / Agent"] --> S["df-etl-maintenance Skill"]
 S --> M["DF 原生 MCP"]
 M --> D["DataFactory"]
 A --> W["Haven Workspace / Git"]
 D --> F["实际配置、调试实例、日志、结果、导出"]
 F --> A
```

不纳入通用 Skill：政策指标业务规则、源系统知识库、FLAG 专项修复规则、专科质控标准输出、四端指标验证、DolphinScheduler 专项客户端、现场交付和资产回流编排。按任务引用对应专业知识及能力，不复制知识。

## 3. 与历史参考 Skill 的关系

| Skill | 定位 | 机制 |
| --- | --- | --- |
| [6-df-job-auto-config](../../../00-docs/references/skills/6-df-job-auto-config/SKILL.md) | 作业创建、配置、修复 | Python / REST API，新旧模型适配 |
| [7-df-job-export](../../../00-docs/references/skills/7-df-job-export/SKILL.md) | 原生作业导出、文件落盘及校验 | MCP 优先、REST 兜底 |
| df-etl-maintenance（候选） | 作业维护、调试和工程反馈 | DF 原生 MCP |

历史 6、7 Skill 已归入受保护的参考资料区，仅供研究、对照和提取已验证方法，不属于 Haven 当前 Skill 资产或默认编排。先独立建立候选 Skill 并验证最小闭环，按实际需要吸收历史方法，不维护重复实现，也不改动参考资料。

## 4. MCP 能力映射

以 [DF MCP 使用指南](../../../08-knowledge/df/mcp/df-mcp-user-guide.md) 为工具知识入口；实际调用须核对目标环境实时 Tool Schema、版本、权限和行为。下表为已记录的能力，不代表完整链路已经实测。

| 功能 | DF 原生 MCP |
| --- | --- |
| 作业查询与定位 | `job_page`、`job_getDetail` |
| 任务列表及详情 | `task_getDetails`、`task_getTaskDetail` |
| SQL 提取 | 从完整任务详情中的真实节点提取 |
| DF / SQL 任务维护 | `task_saveDf`、`task_saveSql` |
| 节点模板和字段映射 | `task_stepTemplate`、`task_generateMapping` |
| 数据源及表字段 | `datasource_page`、`datasource_getDetail`、`meta_getSchemas`、`meta_getTables`、`meta_getColumns` |
| SQL 输入预览 | `task_previewSql`（按实际节点类型适用） |
| 原生任务调试 | `task_testDf`、`task_testSql` |
| 调试记录、实例及日志 | `task_debugLogs`、`monitor_pageTaskInstance`、`log_getTaskLogs`、`get_job_log_detail`、`read_job_log` |
| 作业原生导出 | `job_export`，参考已有导出落盘方法 |
| 调度执行（按需、另行授权） | `get_execute_settings`、`execute_job_once` |

原有 PostgreSQL 事务回滚执行校验尚无明确等价 DF MCP 工具；需要时使用已获准的 DB 工具及独立验证方法，不能将 SQL 预览等同于回滚验证。旧版 processdesign 的 MCP 兼容性待核实。job_export 已有成功及特定机构失败记录，不能默认全部环境可用。

## 5. 研发反馈循环

遵循 [04 数据研发工程化设计](../../../00-docs/design/04-data-engineering.md)；仅查询时不强制修改、测试、Build 等环节。

```mermaid
flowchart TD
 D["Discover：环境、机构、Job、Task"] --> R["Read：读取完整配置与基线"]
 R --> E["Edit：修改 SQL 或必要配置"]
 E --> V["Validate：字段、类型、参数、映射及业务规则"]
 V --> A["Apply：MCP 更新任务并回读"]
 A --> T["Test：原生调试、获取新实例与日志"]
 T --> Q{"测试及必要验证通过？"}
 Q -->|失败且有明确修复依据| E
 Q -->|通过| B["Build：原生导出、同步 SQL 与配置"]
 B --> W["Review：Diff、测试证据与交付"]
 Q -->|无法安全修复或证据不足| X["记录 BLOCKED 和原因"]
```

| 阶段 | 方法及必要结果 |
| --- | --- |
| Discover | 明确目标环境、机构、作业和任务，按实际对象身份定位；不能按相似名称猜测 |
| Read | 获取任务完整原始配置，保留变更前基线及必要 SQL |
| Edit | Agent 根据需求和专业证据修改独立 SQL 或必要配置，保持 UTF-8 |
| Validate | 核对字段、类型、数据源、参数、映射和业务规则；按需用原生预览或获准数据库验证 |
| Apply | 只修改目标字段，通过原生 MCP 保存；回读比对实际配置，核实无无关变化 |
| Test / Observe | 在授权环境启动新的调试实例，获取真实终态、日志、必要读写计数；提交成功不等于测试通过 |
| Repair | 依据错误做最小修复，重新应用和调试；没有新证据不盲目重试 |
| Build | 导出实际验证通过的原生作业配置，同步独立 SQL 和对应快照 |
| Review | Git Diff、配置一致性、测试证据和业务预期审核；记录未解决问题 |

Apply 是将修改应用到获准开发或测试环境以获取真实反馈，不等于生产发布。Build 是原生导出形成可版本化成果，不新增编译器、构建平台或自定义配置格式。

## 6. 关键工程规则

- 修改前准确定位环境、机构、Job、Task、Node，取得真实配置基线；必要时比较修改前后的变化，避免覆盖其他人变更。
- `task_saveDf` 当前要求先读取完整 TaskDfDto，只修改目标字段后整份回传；保留 stepList、hopList、字段映射、数据源及其他非目标配置。SQL 类型任务按实际 TaskSqlDto 和对应工具处理，不臆造仅凭 taskId/sqlScript 的局部更新接口。
- 区分 SqlInput、ExecuteScript、TableInput 等实际节点及任务类型；仅在映射确需变化时更新相关配置。
- 真实写入和调试遵守原生权限及确认契约（如 confirmed）；调试可能写目标表，先核实环境、写入模式和执行范围，不默认生产写入或调度执行。
- 保存后回读确认；原生调试须取得本次新实例的真实终态和日志，不以旧成功实例或零行成功代替业务验收。
- 静态风险、运行错误、业务结果异常分别处理；未解决的必要风险或缺少证据时不宣称完成。
- 保留 Dry-run 思想：以本地变更差异、原生预览和实际授权为依据，不新增独立回写计划框架。
- 通过原生导出形成完整配置快照，核对独立 SQL 与配置一致；大 Base64 文件参考已有导出方法落盘，不复制凭据或患者明细至共享 Git。
- 缺少真实 MCP 能力或授权时明确阻塞，不在候选 Skill 中重建 REST 客户端或重复封装 MCP。

## 7. 最小 Skill 结构与知识引用

```text
09-agent-assets/skills/
└── df-etl-maintenance/
    ├── DESIGN.md   # 当前设计
    └── SKILL.md    # 待实现
```

第一版只建设 SKILL.md，不预建 scripts、config、独立 MCP Server、编号或发布包。建议章节：Description、Context、Discovery、Inspect、Edit & Apply、Validate & Test、Repair、Build、Delivery、Boundaries。交付内容为变更后的 SQL、实际作业配置、测试证据、未解决问题（按实际场景）。

权威知识入口：DF MCP 及配置规范位于 08-knowledge/df；工程反馈循环与资产契约位于 04-data-engineering.md；源系统知识位于 03-sources；模型资产位于 04-models；ETL 工程资产位于 05-etl；环境上下文位于 10-config。Skill 引用而不重复维护这些内容。

## 8. 与指标验证能力协作

[bitool-win](../../../00-docs/references/bitool-win/) 的四端 SQL 生成、结果一致性、差异诊断及下钻属于相对独立的验证能力。数据研发或实施验证 Agent 可按实际问题组合使用：指标验证发现异常 → 定位实际 DF 作业 → df-etl-maintenance 修改与原生测试 → 按需重新加工 → 重新执行指标及独立业务验证。DF 运行成功、四端一致、业务口径正确是不同层次的证据，不相互替代。无需为该协作新增固定编排平台。

## 9. 实施与验收计划

| 阶段 | 内容 | 验收 |
| --- | --- | --- |
| 1 | 提取独立候选 SKILL.md | 专业职责清晰，DF 操作使用原生 MCP，不复制知识和客户端 |
| 2 | 选取已有 SQL 型 ETL 作业验证 | 完成查询、修改、调试、日志、修复、导出及配置一致性检查 |
| 3 | 按实际需要验证其他节点与任务类型 | 验证 TableInput、SqlInput、ExecuteScript 等适用范围，不提前宣称通用 |
| 4 | Review 历史 6、7 DF Skills 的可复用方法 | 按实际需要吸收已验证能力，避免重复实现 |

优先阶段 1、2，不提前大范围重构。当前仅保存方案；尚未实现候选 Skill，尚未进行真实 DF MCP 闭环测试。后续实施以 [03 平台能力](../../../00-docs/design/03-platform-capabilities.md) 和 [04 数据研发工程化](../../../00-docs/design/04-data-engineering.md) 为准。
