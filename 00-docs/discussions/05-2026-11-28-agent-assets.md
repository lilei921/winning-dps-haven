# Agent 资产目录与职责边界

> 2026-11-28 · Exploration / Brainstorming。用户提出 09-skills/ 范围不足，应覆盖 Skill、MCP、Agent 等资产。本轮已同意将一级目录调整为 09-agent-assets/，纳入当前候选方案，不代表整体设计正式定稿。

## 1. 背景

Reef 是人和 Agent 共同使用的工程工作空间。原 09-skills/ 仅体现可复用专业工作方法，不能覆盖角色定义、工具能力和必要的接入资产。产品、模型设计、数据开发、实施、工具研发等角色均可能自主沉淀 Agent 资产。共享目标是专业能力与方法的复用，不强制统一 Agent Framework、Runtime、固定 Agent 数量或多 Agent 编排。

## 2. 命名备选

| 名称 | 取舍 |
| --- | --- |
| 09-agent-assets/ | 推荐，明确是 Agent 相关资产集合，覆盖 Agent、Skill、MCP 等 |
| 09-agents/ | 简短，但可能仅指 Agent 定义；与下级 agents/ 容易语义重复 |
| 09-ai/ | 简短，但可能包括模型、算法等不相关资产 |
| 09-agentic/ | 表达 Agent 化，目录语义不够直接 |
| 09-harness/ | 偏运行基础设施，Reef 暂不建设统一 Harness |
| 09-skills/ | 仅覆盖专业方法，范围不足 |

用户已确认采用 09-agent-assets/，同步调整当前目录规划及其他讨论文档的现行引用；保留命名备选及原始背景供追溯。本轮不创建空资产目录。

## 3. 目录示意

```text
09-agent-assets/
├── agents/
│   ├── policy-analyst/
│   ├── indicator-analyst/
│   ├── data-modeler/
│   ├── data-engineer/
│   └── implementation-engineer/
├── skills/
│   ├── policy-analysis/
│   ├── indicator-definition/
│   ├── model-design/
│   ├── etl-development/
│   ├── implementation-validation/
│   └── indicator-diagnosis/
└── mcp/
    ├── df/
    ├── bi/
    └── database/
```

以上名称均为候选示例，不代表现有 Agent、MCP 或已确定的角色拆分。按实际资产创建；可采用各运行工具原生支持的 Agent Instructions、SKILL.md、MCP 描述及配置模板等格式。初期不预建 prompts/、workflows/、hooks/、scripts/ 等独立公共目录，专属提示词、脚本、示例和验证用例可随对应资产维护，确有跨资产复用需求再调整。

## 4. 职责边界

| 资产 | 职责 | 例子 |
| --- | --- | --- |
| Agent | 专业角色、目标、语义决策、责任边界 | 实施 Agent 判断验证路径与问题归属 |
| Skill | 可复用场景方法及必要操作指导 | 指标诊断、明细集合比对 |
| MCP | 工具能力接入、结构化操作；由原生服务执行确定性查询或操作 | 查询 DF 作业、BI 口径、获准数据库元数据 |
| Knowledge | 已核实事实、业务知识及历史经验 | 08-knowledge/ 中脱敏故障案例；具体业务知识就近存放 |
| Config | 任务对应的环境及资源关联 | 10-config/environments/ 中 Environment Profile |

```mermaid
flowchart TD
  U["人 / 任务"] --> A["Agent：专业判断"]
  A -.按需使用.-> S["Skill：场景方法"]
  A --> M["MCP / 原生工具"]
  S -.按需使用.-> M
  K["01—08：业务及工程资产"] -.按需读取.-> A
  E["10-config：环境及资源引用"] -.明确任务环境.-> A
  M --> P["DF / BI / 数据库 / 其他获准系统"]
  P --> R["实际查询或执行结果"]
  R --> A
```

此图表示关系而非强制流程，Agent 可以直接使用原生工具，不要求所有任务都经过 Skill 或 MCP。

## 5. MCP 资产与产品研发、环境配置的关系

不将所有 MCP Server 实现复制到 Reef。DF、BI 原生 API 与产品专属 MCP 实现仍在相应产品研发仓库维护，独立发布；其他外部 MCP 也优先复用原生服务。Reef 的 mcp/ 可按需保存可共享的工具能力说明、版本或仓库引用、无敏感信息的接入模板、使用示例及必要验证；优先引用已有权威说明，不重复维护 API 或工具 Schema。只有确有 Reef 专属且无法归属其他仓库的工具实现时，再讨论其源码归属，不预建通用 MCP Server。

| 内容 | 维护位置 |
| --- | --- |
| Agent 定义、Skill | 09-agent-assets/ |
| 可共享 MCP 接入资产及引用 | 09-agent-assets/mcp/ |
| 产品 MCP Server / API 源码 | DF、BI 等产品研发仓库 |
| 环境标识及资源关系 | 10-config/environments/ |
| 实际 MCP 客户端配置、启动、认证、连接参数 | 原生客户端 / Runtime / 受控配置 |
| 密码、Token、医院敏感连接信息 | 受控秘密或本地运行环境，不进入共享 Git |

同一个 Agent 和 Skill 可在不同环境复用；按任务选择 Environment Profile，工具权限由真实服务落实。不能凭目录配置获得额外权限或假设当前 MCP 已支持动态切换。

## 6. 使用示例（假设）

实施工程师执行某医院出院人次指标对账：
1. Agent 理解业务目标、确定验证边界及排查路径。
2. 按需复用 implementation-validation 或 indicator-diagnosis Skill。
3. 读取政策、指标、源系统、HDW/ODR、SQL、BI 配置和已知问题。
4. 使用任务明确的 Environment Profile 定位对应环境，调用可用 MCP 或原生数据库工具获取实际事实。
5. Agent 比较独立预期与实际结果，定位差异、输出证据及责任环节；回流经验证的知识及方法。

角色判断、业务规则、操作能力、环境配置各自维护一次，不在 Agent Instructions、Skill、MCP 文档之间复制相同规则。

## 7. 未决事项

具体 Agent 角色及资产格式；客户端原生发现和加载方式；MCP 接入模板及源代码归属；Agent/Skill 测试与版本复用；各角色的维护责任。实际工具能力尚待核实，不新增 Registry、统一安装器、编排平台或专用运行框架。当前仓库仅沉淀候选方案，不提交真实医院敏感数据或凭据。
