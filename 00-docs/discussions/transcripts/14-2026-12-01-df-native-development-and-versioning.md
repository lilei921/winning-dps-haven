# 原始聊天 14 · DF 原生开发、调试与配置回流

2026-12-01。按可见聊天顺序保存用户与助手的讨论原话；界面图表以等价 Markdown/Mermaid 表达，交互控件不保留。不含内部工具调用。聊天中的提案和当时状态不替代当前设计。

## 用户

方案可行，但是有个问题，就是如果我对这个作业进行调整、修改，很难操作？毕竟是json，需要导入到系统，然后才能调试验证

## 助手

这个问题实际上比目录结构更重要，涉及 **Reef 中的 ETL 资产如何维护、调试、验证和发布**。

目前的 JSON 是对 DF Excel 导出配置的结构化表达，主要解决了 Git 版本管理、差异比较以及 Agent 阅读的问题，但没有解决数据开发人员的实际开发体验。

如果每次修改都需要：

```mermaid
flowchart TD
    A[修改 JSON] --> B[转换为 DF 可导入格式]
    B --> C[导入 DF]
    C --> D[执行与调试]
    D --> E{验证通过?}
    E -->|否| A
    E -->|是| F[提交 Git]
```

那么开发和调试成本反而可能比直接使用 DF 更高。

**Reef 不应该为了实现 Git 化管理，而强制数据开发人员放弃 DF 原生开发能力。**

## 一、应该区分两种开发模式

重新核对仓库中的 [04 · DF / BI 平台能力](https://github.com/lilei921/winning-dps-reef/blob/main/00-docs/design/04-platform-capabilities.md)，现有设计已经提出 API、MCP 和配置版本化的方向，可以在此基础上进一步明确。

### 模式 A：Human 主导，DF 原生开发

适合当前阶段，充分利用现有 DF 能力。

```mermaid
flowchart TD
    A[Reef：选择基线作业] --> B[DF：导入或复用已有作业]
    B --> C[Human：可视化修改配置]
    C --> D[DF：调试与执行]
    D --> E{验证通过?}
    E -->|否| C
    E -->|是| F[导出 Excel]
    F --> G[转换 JSON]
    G --> H[Git Diff / Human Review]
    H --> I[Commit]
```

这种模式下，JSON 主要用于：

- 配置版本管理和差异比较。
- Agent 阅读、分析和影响评估。
- 不同医院现场的作业选型。
- 已验证资产的积累与复用。

数据开发人员不需要直接编辑 JSON。

### 模式 B：Agent 主导，DF 原生 API / MCP 开发

这是后续更值得推进的方向。

```mermaid
flowchart TD
    A[Agent：读取 Reef 作业及相关知识] --> B[Agent：分析并制定修改方案]
    B --> C[Human Review]
    C --> D[DF API / MCP：更新开发环境作业]
    D --> E[DF API / MCP：执行测试]
    E --> F{验证通过?}
    F -->|否| D
    F -->|是| G[导出最新作业配置]
    G --> H[Git Diff / Human Review]
    H --> I[Commit]
```

Agent 不必每次都修改整个 JSON，而是通过 DF 提供的原生接口直接操作具体对象。

例如：

- 修改某个 Task 的字段映射。
- 修改某个节点的 SQL。
- 新增某张目标表的抽取任务。
- 调整增量抽取条件。
- 执行单个 Task 并读取日志。

这样，Human 和 Agent 使用的是同一套 DF 产品能力，只是操作入口不同。

## 二、重新明确 Reef 和 DF 的定位

```mermaid
flowchart TD
    R[Reef · 共享工程资产：原始导出 / JSON 配置 / 模型与知识] -->|选择基线| D[DF · 开发与执行平台：配置修改 / 调试执行 / 结果验证]
    D -->|验证后回流| R
    H[Human · DF GUI] --> D
    A[Agent · DF API / MCP] --> D
```

| 职责 | Reef | DF |
|---|:---:|:---:|
| 作业版本管理 | ✓ | |
| 配置差异比较 | ✓ | |
| 知识积累与复用 | ✓ | |
| 可视化配置开发 | | ✓ |
| 作业修改与调试 | | ✓ |
| 实际任务执行 | | ✓ |
| 执行日志与运行状态 | | ✓ |
| 标准发布基线 | ✓ | |
| 实际部署状态 | | ✓ |

Reef 管理经过确认的工程资产，DF 承载实际开发和运行能力。

## 三、DF 工具研发需要重点补充哪些能力？

从实际数据开发场景出发，我建议将 DF 的能力建设按照以下优先级推进。

| 优先级 | 能力 | 用途 |
|---|---|---|
| P0 | Job 查询与导出 | 获取完整作业配置 |
| P0 | Job 导入 | 复用 Reef 中的基线资产 |
| P0 | Task 查询与修改 | 支持任务级精细调整 |
| P0 | Task 独立执行 | 避免每次调试整个作业 |
| P0 | 执行结果与日志查询 | 支持 Agent 自主诊断 |
| P1 | Node 查询与修改 | 精确修改节点、SQL、映射 |
| P1 | 作业配置校验 | 提前发现配置错误 |
| P1 | Job 创建与 Task 新增 | 支持完整的数据开发 |
| P2 | 调度配置与发布 | 支持部署自动化 |

这里不意味着每项能力都要单独开发一个 MCP Tool。应该优先复用 DF 已有 API，再根据实际场景封装。

## 四、JSON 文件是否还需要保留？

**需要，但不应将其定位为唯一的开发入口。**

| 资产 | 定位 |
|---|---|
| Excel | 原始导出、追溯、现有 DF 导入载体 |
| JSON | 可阅读、可比较、可版本化的结构化配置 |
| SQL | SQL 型任务按需独立维护 |
| DF Job | 实际可编辑、可调试、可执行的作业实例 |

后续如果 DF 原生支持 JSON 的完整导入、导出，可以进一步取消 Excel 与 JSON 之间的转换环节。

但目前还没有必要为了 Reef 单独设计一个新的 ETL 配置语言或开发一套 ETL 编辑器。

## 五、分阶段推进

**01 现阶段：资产沉淀**

Human + DF GUI + Reef Git

完善作业目录、Excel 和 JSON 保存规则。DF 中修改和验证，完成后回流 Reef。

**02 下一阶段：人机协同开发**

Human + Agent + DF API / MCP

Agent 分析配置、修改任务、执行测试，Human 负责必要的业务和技术评审。

**03 成熟阶段：工程化交付**

Reef + DF + 自动化工作流

实现标准版本选型、现场适配、测试验证、配置回流和受控发布。

## 六、建议新增设计原则：Native First

建议在 Reef 的 `01-design-principles.md` 中增加：

> **Native First（原生能力优先）**
>
> Reef 优先复用 DF、BI 等产品的原生配置、开发、调试、执行及发布能力。
>
> Human 通过产品原生 GUI 开展工作，Agent 优先通过产品原生 API / MCP 开展工作。
>
> Reef 负责工程资产的沉淀、共享、版本管理及复用，不重复建设产品已有的开发和运行能力。
>
> 经过验证的配置与实现应回流 Reef，形成可追溯、可复用的工程资产。

这也符合整个 Reef 的人机协同定位，不要求一开始就实现全自动开发。

**最终目标不是让 Agent 学会编辑复杂的 DF JSON，而是让 Agent 具备使用 DF 进行数据开发的能力。**

本轮已核对仓库现有平台能力设计，未发现仓库内已有的转换或部署脚本。DF 当前实际开放的 API、Task 独立执行能力以及 JSON 往返导入能力尚未验证，上述接口属于建设建议，尚未修改仓库。

## 用户

我觉得有道理，可以的。

## 助手

已完成仓库调整，并提交 PR。

**[PR #14：以 DF Job 组织 ETL 资产并明确原生开发与回流](https://github.com/lilei921/winning-dps-reef/pull/14)**

## 1. 目录调整

```text
05-etl/
├── hdw/
│   ├── 5x/
│   │   └── 5X-患者域/
│   ├── 5x-winex/
│   │   └── 5X-患者域/
│   ├── winex/
│   │   └── WiNEX-患者信息/
│   ├── upload/
│   │   └── WN_DataUpLoad-患者域/
│   └── non-standard/
├── label-prep/
│   ├── ods/
│   └── specialty-qc/
│       ├── 门诊专项_60/
│       ├── 住院专项_60/
│       └── 神经系统专业_60/
├── odr/
└── schedules/
```

四个 HDW 公版均按实际 Job 归档，JSON 采用稳定文件名，原始 Excel 保留导出时间戳。

## 2. 设计文档更新

| 文档 | 修改内容 |
|---|---|
| `01-design-principles.md` | 扩充已有 Native First 原则 |
| `02-workspace-architecture.md` | 明确 ETL 作业组织粒度及资产边界 |
| `04-platform-capabilities.md` | 明确 DF 原生开发、验证、回流及能力建设优先级 |
| `12-2026-12-01-df-jobs-and-schedules.md` | 修正以目标表组织作业的设计 |
| `14-2026-12-01-df-native-development-and-versioning.md` | 新增本次讨论记录 |
| `README.md` | 更新讨论记录导航 |

## 3. 确定开发协作模式

```mermaid
flowchart TD
    A[Reef 共享工程资产] --> B[选择作业基线]
    B --> C[Human · DF GUI]
    B --> D[Agent · DF API / MCP]
    C --> E[DF 开发与调试]
    D --> E
    E --> F{验证通过}
    F -->|否| E
    F -->|是| G[导出与配置比较]
    G --> H[Human Review]
    H --> I[Git Commit]
    I --> A
```

当前优先采用 Human 主导模式，逐步完善 Agent 原生开发能力。不要求直接编辑 JSON，不重复建设 ETL 编辑器。

## 4. 校验与提交状态

- 17 个非占位 ETL 文件的 Git Blob SHA 校验一致
- 原始 Excel、JSON、SQL 内容完整保留
- 未引入新配置格式、Registry 或额外工具
- Commit 已创建
- DF 原生 API、Task 独立执行及 JSON 往返导入能力仍待实际验证
- Commit：[db63f36](https://github.com/lilei921/winning-dps-reef/commit/db63f364fcb20e48ca27124a0030fa0d009a81c5)
- PR #14：待合并

本次仅调整目录组织、设计规范和协作方式，未修改任何实际 ETL 抽取逻辑。
