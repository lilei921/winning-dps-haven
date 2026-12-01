# 原始聊天 17 · 领域归属与上下文就近发现

2026-12-01。保存可见讨论原话，界面图示转换为等价 Markdown/Mermaid；不包含内部工具调用。聊天中的提案与当时状态不替代当前设计。

## 用户

上述方案没有问题，我有个想法，不知道对不对，比如 05-etf 的作业，其实保存的表就是df的或者bi的，是不是存在  05-etf 更近呢？但是我也感觉那边是作业，不是元数据。我很纠结

## 助手

你的纠结实际上涉及两个不同的目录组织原则：**按技术产品组织，还是按工程资产的业务职责组织。**

从第一性原理出发，我建议维持原方案：DF、BI 产品自身的元数据模型放在 `08-knowledge/technical/`，实际作业和指标配置分别放在 `05-etl/`、`06-bi/`。

但需要建立清晰的引用关系，让 Agent 在研发时能够就近找到相关产品知识。

## 一、从数据的性质判断归属

以 DF 作业为例，有三个不同层次的内容。

| 层次 | 内容 | 归属 |
|---|---|---|
| Definition（定义） | DF 作业表结构、字段含义、Task 与 Node 的关联规则 | `08-knowledge/technical/df/` |
| Instance（实例） | 5X 患者域的具体作业、任务、映射及节点配置 | `05-etl/hdw/5x/` |
| Runtime（运行） | 实际部署作业、执行状态、执行日志 | DF 运行环境 |

可以将其类比为软件研发中的 Class、Object 和 Runtime。

- DF 产品元数据模型相当于 Class，定义作业的数据结构和行为。
- Reef 中的具体作业配置相当于 Object 的可序列化表达。
- DF 中正在执行的作业相当于 Runtime。

三者高度关联，但具有不同的维护职责和生命周期。

## 二、为什么不放在 `05-etl`？

假设采用下面的结构：

```text
05-etl/
├── df-metadata/
├── df-api/
├── df-mcp/
├── hdw/
├── label-prep/
├── odr/
└── schedules/
```

短期看起来比较集中，但长期存在几个问题。

| 问题 | 原因 |
|---|---|
| 职责混杂 | ETL 业务实现与 DF 产品技术知识混在一起 |
| 生命周期不同 | DF 产品升级与 HDW 作业变更不一定同步 |
| 知识复用受限 | DF 产品知识也可能用于诊断、实施验证和其他数据应用 |
| 技术耦合 | ETL 是工程领域，DF 是承担该领域工作的工具产品 |
| 维护职责不同 | 产品元数据主要由工具研发核实，ETL 作业主要由数据开发维护 |

同样，BI 产品内部指标表、画布表的结构，与某个质量指标的具体计算口径也不是同一类资产。

## 三、推荐架构：产品知识与工程实例分离

```mermaid
flowchart BT
    subgraph K["08-knowledge/technical"]
        D["DF 产品知识：Models · API · MCP · 规范"]
        B["BI 产品知识：Models · API · MCP · 规范"]
    end
    E["05-etl：ETL 工程资产 / Job · Task · Mapping / HDW · ODS · ODR"] -.引用知识.-> D
    I["06-bi：BI 工程资产 / Metric · Canvas · Page / 运营决策 · 质量 · 绩效"] -.引用知识.-> B
    R["DF / BI 实际运行环境"] --- E
    R --- I
```

**产品知识描述结构和规则，工程资产描述具体实现。**

## 四、但你的“就近存放”思路有价值

Agent 在研发 ETL 时，确实不应该到处寻找 DF 相关知识。

解决这个问题不一定要移动目录，可以在 `05-etl/README.md` 中建立领域级知识导航。

```text
05-etl/
├── README.md                    # ETL 研发入口
├── hdw/
├── label-prep/
├── odr/
└── schedules/

06-bi/
├── README.md                    # BI 研发入口
├── operations/
├── quality-indicators/
└── performance-assessment/
```

例如，`05-etl/README.md` 提供以下导航：

| 研发所需上下文 | 知识入口 |
|---|---|
| DF 产品对象及内部模型 | `08-knowledge/technical/df/models/` |
| DF 作业配置结构 | `08-knowledge/technical/df/configuration-schema.md` |
| DF API、MCP | `08-knowledge/technical/df/` |
| ETL 研发规范 | `08-knowledge/technical/etl/` |
| 业务源系统模型 | `03-sources/` |
| HDW、ODR 模型 | `04-models/` |
| ETL 研发 Skill | `09-agent-assets/skills/` |

这样既满足了知识的专业归属，又满足了 Agent 的就近发现需求。

## 五、进一步提炼一个设计原则

**Domain Ownership + Context Locality（领域归属与上下文就近发现）**

- 知识按照所属领域确定唯一维护位置。
- 在工程资产入口提供相关知识的引用。
- Agent 从当前任务出发，按需加载相关上下文。
- 不为了读取方便而复制知识或混淆目录职责。

这与现有的 One Rule One Owner、Progressive Disclosure 原则是一致的。

## 六、最终建议

| 目录 | 定位 |
|---|---|
| `03-sources/` | 医院业务系统知识与元数据 |
| `04-models/` | 数据仓库业务模型 |
| `05-etl/` | ETL 具体工程实现 |
| `06-bi/` | BI 具体工程实现 |
| `08-knowledge/technical/df/` | DF 产品技术知识与元数据 |
| `08-knowledge/technical/bi/` | BI 产品技术知识与元数据 |
| `09-agent-assets/` | 专业研发方法与工具接入 |

我建议保留之前的目录方案，同时增加 `05-etl/README.md` 和 `06-bi/README.md` 作为领域研发入口。

**知识存放位置与知识读取入口，不必是同一个位置。**

这个区分可以解决你目前的纠结，而且适用于整个 Reef 工程，而不仅是 DF 和 BI。本轮仅讨论设计，尚未修改仓库。

## 用户

修改仓库吧，把上次和本次的讨论原始聊天，也记录下来。
