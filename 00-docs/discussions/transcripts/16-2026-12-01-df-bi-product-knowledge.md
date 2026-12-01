# 原始聊天 16 · DF、BI 产品技术知识与元数据归属

2026-12-01。保存可见讨论原话，界面图示转换为等价 Markdown/Mermaid；不包含内部工具调用。聊天中的提案与当时状态不替代当前设计。

## 用户

对于 df bi 产品的相关文档，应该保存到哪里呢？比如 df 的mcp，df 数据表的模型等等

## 助手

建议按照**知识所属对象**组织，而不是按照文件格式或资料来源组织。

DF、BI 产品自身的技术文档、内部数据模型、API、MCP 接口说明等，都属于产品技术知识，应该与医院业务源系统模型、HDW/ODR 数据模型以及实际 ETL 作业配置明确区分。

现有的 `08-knowledge/technical/df/` 就是比较合适的入口，BI 可以采用相同的组织方式。

## 一、建议目录结构

```text
08-knowledge/
├── references/
├── business/
├── technical/
│   ├── df/
│   │   ├── README.md
│   │   ├── references/             # 产品原始参考资料
│   │   ├── models/                 # DF 产品内部数据模型
│   │   ├── api/                    # DF API 接口知识
│   │   ├── mcp/                    # DF MCP 能力及接口说明
│   │   ├── job-model.md            # 作业对象模型
│   │   ├── configuration-schema.md # 作业配置数据结构
│   │   ├── development.md          # 产品操作与研发知识
│   │   └── debugging.md            # 产品调试机制
│   │
│   ├── bi/
│   │   ├── README.md
│   │   ├── references/
│   │   ├── models/
│   │   ├── api/
│   │   ├── mcp/
│   │   ├── metric-model.md
│   │   ├── canvas-model.md
│   │   └── development.md
│   │
│   └── etl/                       # ETL 场景研发规范
│       ├── README.md
│       └── hdw.md
├── implementations/
└── troubleshooting/
```

上述为目标组织结构，随实际资料增加目录，不提前创建所有空文件。

## 二、重点区分三类数据模型

Reef 中实际上存在三种性质完全不同的数据模型。

| 模型类型 | 内容 | 存放位置 |
|---|---|---|
| 业务源系统模型 | HIS、EMR、LIS、PACS、病案等业务系统表结构 | `03-sources/` |
| 数据仓库模型 | HDW、ODR、DWS、ADS、DIM | `04-models/` |
| 产品内部数据模型 | DF 作业表、任务表、节点表；BI 指标表、画布表等 | `08-knowledge/technical/<product>/models/` |

```mermaid
flowchart TD
    A["业务源系统模型：HIS / EMR / LIS / PACS / 病案"] --> B["03-sources/"]
    C["数据仓库模型：HDW / ODR / DWS / ADS / DIM"] --> D["04-models/"]
    E["工具产品内部模型：DF Job / Task / BI Metric / Canvas"] --> F["08-knowledge/technical/df 或 bi/models/"]
```

DF 自身的数据表结构不应该放到 `04-models/`，因为它不是数据仓库的业务模型，而是 Agent 理解 DF 产品运行机制所需要的技术知识。

## 三、MCP 应该如何存放？

MCP 需要区分知识、接入资产和产品实现。

| 内容 | 存放位置 |
|---|---|
| DF MCP 原始设计文档 | `08-knowledge/technical/df/references/` |
| DF MCP Tool 接口说明、参数及返回结构 | `08-knowledge/technical/df/mcp/` |
| BI MCP Tool 接口说明 | `08-knowledge/technical/bi/mcp/` |
| MCP 接入配置模板 | `09-agent-assets/mcp/` |
| MCP 场景化使用方法 | 对应 Skill |
| MCP Server 产品源代码 | DF、BI 自身研发仓库 |

举例来说，Agent 要通过 DF MCP 修改一个集成任务：

- 从 `technical/df/models/` 理解作业对象及数据关系。
- 从 `technical/df/mcp/` 了解可调用的 Tool 及接口契约。
- 从 `technical/etl/hdw.md` 获取 HDW 研发规范。
- 从 `05-etl/` 获取实际作业配置。
- 通过 Skill 指导研发、调试和验证。

如果 MCP 原生接口已经能够返回完整的 Tool Schema，则知识文档只补充使用边界、业务语义和必要示例，不重复维护接口定义。

## 四、原始文档与提炼知识的关系

假设取得 DF 产品数据库设计说明书，可以这样保存：

```text
08-knowledge/technical/df/
├── references/
│   └── DF数据库设计说明书.xlsx
├── models/
│   ├── README.md
│   ├── job.md
│   ├── task.md
│   └── scheduling.md
└── README.md
```

原始文档保留在 `references/`，转换或提炼后的 Markdown 放在对应知识目录，明确引用来源及适用产品版本。

这样既方便 Human 查阅原件，也方便 Agent 按需加载知识。

## 五、整个 Reef 的知识体系

| 知识领域 | 主要内容 | 位置 |
|---|---|---|
| 政策知识 | 政策原文、解读 | `01-policies/` |
| 指标知识 | 指标定义、统计口径、标签需求 | `02-indicators/` |
| 源系统知识 | 厂商、版本、表结构、业务语义 | `03-sources/` |
| 数据模型知识 | 标准数据仓库模型 | `04-models/` |
| ETL 实现知识 | 作业、映射、SQL、配置 | `05-etl/` |
| BI 实现知识 | 指标实现、画布、页面 | `06-bi/` |
| 数据应用知识 | 业务应用与数据使用场景 | `07-use-cases/` |
| 产品技术知识 | DF、BI 原理、内部模型、API、MCP | `08-knowledge/technical/` |
| 专业研发方法 | Agent、Skill、MCP 接入资产 | `09-agent-assets/` |

**不需要将所有知识集中到 `08-knowledge/`。Reef 整个仓库本身就是一个按专业领域组织的知识库。**

`08-knowledge/` 主要承载跨资产复用的知识，以及无法直接由业务定义、模型、配置和代码表达的技术知识与经验。

当前建议先完善 DF、BI 产品知识目录，后续结合已有 Skill 内的 API 和产品知识进行归属评审，避免重复维护。本轮尚未修改仓库。
