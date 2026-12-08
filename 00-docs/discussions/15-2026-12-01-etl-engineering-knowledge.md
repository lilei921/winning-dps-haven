# 15 · ETL 工程知识与 Agent 研发上下文

2026-12-01 用户提出：对于每类作业的操作、研发规范、数据结构等，需要形成知识，让 Agent 在研发时不迷路。

## 三层知识

| 层次 | 维护位置 | 内容 |
| --- | --- | --- |
| DF 产品通用知识 | `08-knowledge/technical/df/` | Job、Task、Node、Step、Mapping、配置结构、任务类型、操作、调试、调度、环境机制 |
| ETL 场景研发规范 | `08-knowledge/technical/etl/` | HDW、标签前置 ODS、专科质控、DWS、ADS、调度的研发与验证 |
| 具体作业知识 | 对应 Job 目录的 README.md（按需） | 作业适用范围、源系统、特殊规则、差异及验证注意事项；引用已有配置而非重复记录 |

工程资产保留实际配置；Knowledge 表达可复用事实、语义和规范；Skill 提供任务方法；MCP 接入确定性产品能力；Agent 负责专业判断。产品研发与数据开发共同核实产品知识，数据开发维护场景规范，相关责任角色评审业务和模型语义。

## 渐进式加载

确定实际 Job、Task 类型和环境 → 查阅对应研发规范、源系统与目标模型 → 按需查阅 DF 结构与操作 → 使用适用 Skill 和原生能力修改、调试 → 对照数据和口径验证 → Human Review 后回流。不要全量加载，不以运行成功代替业务验证。

## 建设顺序与当前资产

P0：以 5X 患者域作业为首例，梳理对象模型、Excel/JSON 配置结构、HDW 集成规范和开发调试流程。P1：专科质控规范及四个公版差异、完善必要 Skill。P2：DWS、ADS 及实际故障案例。具体知识须结合 DF 源码、设计文档、导出实例、运行实证及专业评审，标记适用版本和未确认问题。

落实时发现 main 已新增 `etl-mapping-flow`、`sql-mapping`、`df-job-auto-config` 等 Skill；后者包含新旧 DF 页面/API 区分和任务调试方法。因此先建立 [工程知识入口](../../08-knowledge/technical/README.md) 并引用现有资产，不立即新建职责重叠的 etl-development Skill，不把历史采集的 API 或操作经验当作所有版本的事实。后续若确有跨场景编排缺口再决定是否新增 Skill。

原始聊天：[15 · ETL 工程知识与 Agent 研发上下文](transcripts/15-2026-12-01-etl-engineering-knowledge.html)。
