# 01 Reef 设计原则

## 定位与目标

Reef 是 AI-Native Data Engineering Workspace，而非新的 BI、ETL、任务管理或运行平台。它将政策、指标、业务源系统知识、数据仓库模型、SQL、BI 实现及可复用方法沉淀为共享、可版本化的资产，使人和 Agent 基于同一套已确认的上下文协作。

数据产品有两个基础输入：政策与指标定义统计目标，业务源系统定义可获得的数据及其语义。两者共同约束模型与工程实现，不能用源系统现状擅自改变政策口径。

## 原则

- Shared Context：共享持久化业务及工程上下文，不要求共享物理工作目录、进程或 LLM 会话。独立 Workspace 和分支通过 Git 同步。
- Domain First：从真实业务语义和数据事实出发，而非以工具或页面为中心。
- Specialist Focus：产品、模型、数据开发、工具研发各自负责专业决策；Agent 是专业角色能力的延伸。
- Human-in-the-Loop：现阶段以 Human 与 Agent 专业协同为主，不追求全流程无人化。关键业务语义由 Human 评审确认，确定性、可验证的工作优先自动化；根据实际业务实践逐步完善协作及自动化能力。
- Policy Fidelity：政策原文存底，Markdown 作为 Agent 主要读取入口；忠实转换与专业解读分开，冲突时以原文为准。
- Knowledge as Code：政策解读、指标定义、模型、映射、SQL 和可版本化配置本身就是知识；不额外强制撰写总结。
- Knowledge-Driven Engineering：Agent 基于已核实的业务知识、产品结构、研发规范及实际配置开展研发。知识有唯一维护位置，Skill 按任务渐进加载必要上下文；不凭 LLM 记忆推断产品行为，验证后的经验按需回流。
- One Rule One Owner：每项事实和规则有唯一权威维护位置，下游引用而不重复定义。
- Domain Ownership / Context Locality：知识按所属专业领域确定唯一维护位置，工程资产入口提供就近的知识引用；Agent 从当前任务按需加载，不为方便读取而复制知识或混淆职责。
- Semantic Path / Business First：路径优先表达稳定业务对象与真实知识归属；政策的应用场景、评审章节、地方选用关系通过 README 和相对链接表达，不因不同使用场景复制权威知识。
- Flat First / Progressive Structure：平级文件与目录混合，独立文件直接存放；实际出现成组资产、并行口径或兼容实现时才增加目录层级。不将逻辑分类机械映射为目录，不预建空专题、版本目录。README 承担导航、来源、适用范围和关联关系，知识正文仍归其唯一维护者。
- Compatibility First / Equal Implementation：按真实模型、语义、取数及执行兼容性决定是否需要并行实现；公版和第三方适配采用一致的资产组织方式，文件名使用有意义的兼容族或系统组合标识，不用无语义序号。不同技术实现不能隐式改变同一业务定义。
- Knowledge Locality：相同业务目标的并行实现就近维护，单系统事实、跨系统通用方法、具体加工 SQL 各有唯一归属；原生 Job 配置与 Task 研发组织分离但保持可追溯和一致。详见 [05](05-source-system-knowledge.md)、[09](09-etl-assets-and-directory-design.md)。
- Traceability：业务指标可追溯至政策依据、源系统及适用版本、标准模型和技术实现。
- Tool-Agnostic：不限定 Claude Code、Codex、Multica 或其他 Agent 工具；统一交付物而非工作方式。Agent 按任务读取上下文，不全量加载。
- Programmable Platform / Native First：Human 优先使用 DF、BI 原生 GUI，Agent 优先通过原生 API / MCP 查询、修改、调试和验证；Skill 沉淀专业方法。Reef 管理共享工程资产和版本基线，经过验证的实现回流 Reef，不重复建设产品已有开发、调试或运行能力。
- KISS / YAGNI：只建设实际需要的能力。不预建 Reef CLI、Server、Portal、Registry、知识图谱或复杂编排系统。

## 安全与边界

业务资产正式迁入前，仓库须具备适当访问控制并确认资料授权。当前设计不包含真实医院模型、厂商内部资料或患者数据。禁止提交患者明细、真实病历、账号密码、连接密钥等敏感数据；测试使用合成或获准的脱敏数据。业务系统知识的维护应尊重厂商授权和院方数据管理要求。
