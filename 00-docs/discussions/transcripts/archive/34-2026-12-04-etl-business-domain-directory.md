# 34 · ETL 业务领域优先目录规划

## 用户

随着方案设计的推进，我感觉 05-etl\label-prep 这个目录的规划有些问题了。
标签前置服务的还是质量指标，思考下05-etl的目录该如何调整？

## 助手

# 05-etl 目录重新规划

我认同你的判断。随着 Haven 的政策、指标、模型、数据开发及实施验证流程逐步明确，`05-etl/label-prep` 暴露出来的并不只是目录命名问题，而是**业务归属、数据加工层次与工程实现方式混在了同一个分类维度中**。

这次应该重新审视整个 `05-etl`，而不是简单地给 `label-prep` 改名。

## 一、现有目录存在的问题

根据仓库当前的 `05-etl/README.md`，目前的一级分类为：

```text
05-etl/
├── hdw/
├── label-prep/
├── odr/
└── schedules/
```

这四个目录实际上使用了不同的分类依据。

| 目录 | 分类依据 | 实际含义 |
|---|---|---|
| `hdw` | 数据仓库层次 | 基础数据集成 |
| `label-prep` | 技术加工方式 | 标签计算所需的数据准备 |
| `odr` | 数据仓库层次 | 面向业务需求的数据加工 |
| `schedules` | 工程对象类型 | 作业调度与依赖编排 |

其中，`label-prep` 的问题最明显。

标签前置不是一个独立业务领域，而是满足质量指标计算需求的一种技术实现方式。如果未来某个质量指标不再需要标签前置，而是直接通过 HDW、DWS 或 ADS 实现，难道它对应的工程资产就要迁移到另一个业务入口？

显然不应该。

**业务目标相对稳定，技术实现方式则会随着模型、数据源和平台能力的演进而变化。目录应该优先表达相对稳定的业务目标。**

## 二、从第一性原理重新确定 ETL 的分类依据

ETL 的本质是将源数据加工为满足某种数据消费需求的数据资产。

从加工目的来看，可以分为两大类：

| 类型 | 目的 | 特征 |
|---|---|---|
| 基础数据加工 | 建设可复用的医院数据资产 | 不依赖某个具体指标或业务产品 |
| 业务数据加工 | 满足特定业务领域的数据需求 | 受业务定义、政策及指标变化驱动 |

例如：

- 患者信息、就诊信息、医嘱信息集成至 HDW，属于基础数据加工。
- 专科质控标签前置、指标专用 ADS，属于质量指标业务加工。
- 医院运营分析专用汇总表，属于运营决策业务加工。
- 公立医院绩效考核专用数据加工，属于绩效考核业务加工。
- 被多个业务板块共同使用的 DWS、DIM 加工，属于共享数据加工。

**判断 ETL 作业归属的核心依据，应该是它为什么存在，而不仅仅是它将数据写到了哪里。**

## 三、重新设计整体数据加工架构

```mermaid
flowchart TD
  S["医院业务系统 / 数据湖"]
  subgraph F["基础及共享数据加工"]
    H["HDW 基础集成"]
    O["共享 ODR · DWS / ADS / DIM"]
    H --> O
  end
  subgraph P["质量指标专用取数"]
    OD["标签前置 ODS<br/>按实际需求同步"]
  end
  S --> H
  S --> OD
  F --> A["运营决策<br/>业务专用加工<br/>DWS / ADS"]
  F --> Q["质量指标<br/>标签前置加工<br/>业务专用 DWS<br/>业务专用 ADS"]
  F --> B["绩效考核<br/>业务专用加工<br/>DWS / ADS"]
  P -.-> Q
  A --> C["BI 指标 / 画布 / 其他业务应用 / 数据服务"]
  Q --> C
  B --> C
```

按加工目的划分职责，实际数据依赖决定执行顺序，并非固定串行链路。

这里需要明确三个独立维度。

| 维度 | 表达内容 | 管理位置 |
|---|---|---|
| Business Domain | 服务于什么业务 | `05-etl` 业务目录 |
| Data Layer | 数据存储在哪个模型层 | `04-models` |
| Job / Task | 如何实现数据加工 | `05-etl` 内部工程资产 |

三个维度相互关联，但不应该强制采用相同的物理目录结构。

## 四、推荐的 05-etl 整体目录方案

建议采用 **基础数据加工 + 业务领域优先（Business Domain First）** 的混合组织方式。

```text
05-etl/
├── README.md               # ETL 总体研发导航
├── hdw/                    # 基础数据集成
│   ├── 5x/
│   ├── 5x-winex/
│   ├── winex/
│   ├── upload/
│   └── non-standard/
├── odr/                    # 通用及跨业务共享加工
│   ├── dws/
│   └── ads/
├── quality-indicators/     # 质量指标业务专用加工
│   ├── README.md
│   ├── ods/                # 质量指标共用源数据准备
│   ├── hospital-assessment/ # 医院评审
│   ├── specialty-qc/       # 专科质控
│   ├── medical-technology/ # 医疗技术
│   ├── single-disease/     # 单病种
│   ├── core-systems/       # 核心制度
│   └── hospital-management/ # 医院管理
├── operations/             # 运营决策专用加工
├── performance-assessment/ # 绩效考核专用加工
└── schedules/              # 独立或跨领域调度
```

上述是目标逻辑结构，不要求一次性建立全部目录。没有真实工程资产的业务领域，暂不初始化空目录。

### 为什么保留 hdw 和 odr？

HDW 基础数据集成是整个 Haven 的公共数据基础，不应该因为某个业务板块使用它，就将其划入该业务板块。

ODR 则需要重新明确边界：

**根目录下的 `odr/` 只管理通用加工及跨业务领域共享的 ODR 作业，不再无差别收纳所有写入 ODR 的作业。**

例如：

| 加工内容 | 建议归属 |
|---|---|
| 通用住院就诊宽表 | `05-etl/odr/dws/` |
| 通用患者信息集成 | `05-etl/hdw/` |
| 神经系统质控专用 ADS | `05-etl/quality-indicators/specialty-qc/神经系统专业/` |
| 医院运营成本分析专用 ADS | `05-etl/operations/` |
| 国考指标专用 ADS | `05-etl/performance-assessment/` |

暂时不增加 `shared/` 统一包装 HDW 和 ODR，避免没有实际收益的目录层次及迁移成本。

## 五、quality-indicators 内部目录如何设计？

我认为不应该简单地将 `label-prep` 整体移动进去，形成：

```text
quality-indicators/
└── label-prep/
    ├── ods/
    └── specialty-qc/
```

这种方式虽然解决了一级目录归属问题，但质量指标内部仍然是技术实现优先。

更合理的方式是与 `02-indicators/quality-indicators` 的业务分类保持一致。

### 5.1 专科质控采用业务专题优先

以目前已有的神经系统专业为例：

```text
05-etl/
└── quality-indicators/
    └── specialty-qc/
        ├── README.md
        ├── 神经系统专业/
        │   ├── README.md
        │   ├── jobs/
        │   │   ├── winning-5x/
        │   │   └── winning-60/
        │   ├── neu_qctag_inp_cag/
        │   ├── neu_qctag_inp_cas/
        │   ├── neu_qctag_inp_ci/
        │   ├── neu_qctag_inp_ep_cse/
        │   └── neu_qctag_inp_pd/
        ├── 门诊管理专业/
        ├── 门诊专项/
        └── 住院专项/
```

保留此前已经确定的 Task 优先方案。

目前仓库中已经整理了：

| 业务专题 | DF Job | Task 目录 | SQL 实现 |
|---:|---:|---:|---:|
| 4 | 6 | 21 | 29 |

这些资产内部的结构不需要重新设计，仅调整上级业务归属路径。

### 5.2 如果未来增加 DWS、ADS 怎么办？

当一个专题实际出现多种成组的加工资产时，再按需要增加加工类型目录。

例如未来神经系统专业的工程资产比较丰富：

```text
quality-indicators/
└── specialty-qc/
    └── 神经系统专业/
        ├── README.md
        ├── label-prep/
        │   ├── jobs/
        │   ├── neu_qctag_inp_cag/
        │   └── neu_qctag_inp_ep_cse/
        ├── dws/
        └── ads/
```

这里 `label-prep` 依然是一个有价值的技术名称，只是不再适合作为全局一级分类。

目录优先级变成：

```text
业务板块
  → 业务领域
    → 业务专题
      → 加工类型（按需）
        → Task / Job / SQL
```

这样既保证知识的集中性，也避免提前创建大量没有实际内容的目录，符合 Flat First 和 YAGNI 原则。

## 六、标签前置 ODS 应该放在哪里？

这是本次调整中比较特殊的一类资产。

当前标签前置 ODS 的主要作用是，将 HDW 未能提供但质量指标计算所需的业务数据同步到独立 schema，供标签前置作业使用。

它具有两个特征：

- 属于质量指标专用的数据准备能力。
- 可能被多个专业、多个标签前置作业共同使用。

因此，建议放在：

```text
05-etl/quality-indicators/ods/
```

而不是分散到各个专科质控目录。

```mermaid
flowchart TD
  S["HIS / EMR / LIS / 病案等"] --> O["质量指标共用 ODS 同步作业<br/>quality-indicators/ods/"]
  O --> N["神经系统专业<br/>标签计算"]
  O --> M["门诊管理专业<br/>标签计算"]
  O --> X["其他专业<br/>标签计算"]
  N --> H["HDW 标签前置表及实际下游加工"]
  M --> H
  X --> H
```

质量指标内部共享数据准备能力

如果后续发现某个 ODS 作业已经成为跨业务板块的通用同步能力，再根据实际情况调整为公共 ODS 加工资产。

不要因为未来可能被复用，就提前将其抽象为全局公共能力。

## 七、04-models 是否也需要同步调整？

**暂时不需要。**

`04-models` 与 `05-etl` 的管理对象不同。

```text
04-models/
├── ods_win60/
├── hdw/
└── odr/
    ├── dws/
    ├── ads/
    └── dim/
```

模型目录表达的是数据模型归属、Schema、表结构和数据契约。

ETL 目录表达的是数据加工目的、业务归属和具体实现。

例如，神经系统专业的标签前置作业虽然移动到了 `quality-indicators` 下，但它写入的 HDW 标签前置表仍然属于 HDW 模型。

没有必要为了 ETL 目录的一致性，将模型再拆分或复制一份。

## 八、调整后 Haven 的业务知识链路

这是本次目录调整更大的价值所在。

此前，一个 Agent 接到神经系统专业的质量指标研发任务，需要在不同技术分类下寻找资产。调整以后，从政策到最终 BI 实现，可以沿着一致的业务语义进行检索。

```mermaid
flowchart TD
  Q["质量指标 · 神经系统专业"] --> P["01-policies<br/>政策依据与解读<br/>quality-indicators / specialty-qc"]
  P --> I["02-indicators<br/>指标定义与标签需求<br/>quality-indicators / specialty-qc"]
  I --> E["05-etl<br/>数据加工实现<br/>quality-indicators / specialty-qc"]
  E <--> S["03-sources<br/>源系统知识"]
  E <--> M["04-models<br/>模型契约"]
  E --> B["06-bi<br/>技术口径与画布<br/>quality-indicators / specialty-qc"]
  B --> V["实施验证与知识回流"]
```

不同专业资产仍然独立维护，但业务语义形成了贯穿各阶段的共同索引。

| 资产目录 | 优先组织维度 |
|---|---|
| `01-policies` | 业务领域、政策来源及版本 |
| `02-indicators` | 业务领域、业务对象 |
| `03-sources` | 业务系统、厂商及兼容族 |
| `04-models` | 数据模型归属 |
| `05-etl` | 加工目的、业务领域及工程实现 |
| `06-bi` | 业务领域、指标及应用 |

**一致的是业务语义，而不是强制所有目录拥有相同结构。**

这对于 Human 和 Agent 的上下文检索、政策变更影响分析、现场实施选型以及工程资产复用都有直接价值。

## 九、国家和地方指标差异如何处理？

结合现行国家基线与地方 Overlay 设计，ETL 层也不应该提前按照国家、省份拆分全套作业。

| 地方差异 | ETL 处理方式 |
|---|---|
| 完全沿用国家指标 | 直接复用已有 ETL |
| 仅调整评价阈值 | 通常不需要修改 ETL |
| 仅调整 BI 统计范围 | 在实际能够满足需求的下游配置中处理 |
| 新增标签需求 | 增加对应 Task 或扩展加工逻辑 |
| 标签计算语义发生变化 | 按真实业务差异维护并行实现 |
| 业务系统厂商不同 | 沿用 Task 优先的多系统适配机制 |

不能因为某地发布了新的政策，就复制整个专科质控的 ETL 目录。

政策差异、业务口径差异和技术实现差异应该分别管理。

## 十、迁移范围及设计文档调整

### 目录迁移

| 当前路径 | 调整后路径 |
|---|---|
| `05-etl/label-prep/ods/` | `05-etl/quality-indicators/ods/` |
| `05-etl/label-prep/specialty-qc/` | `05-etl/quality-indicators/specialty-qc/` |
| `05-etl/hdw/` | 保持不变 |
| `05-etl/odr/` | 保留，收敛为通用及共享加工 |
| `05-etl/schedules/` | 保留，管理独立及跨领域调度 |

已有 ODR 作业应在确认其真实业务用途后再决定是否迁移，不能仅凭目标表名称判断。

### 设计文档

本次方案涉及以下现行设计：

| 文档 | 调整内容 |
|---|---|
| [01-design-principles.md](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/01-design-principles.md) | 现有 Business First、Domain Ownership 原则已经覆盖，无需新增原则 |
| [02-workspace-architecture.md](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/02-workspace-architecture.md) | 更新整体目录及数据加工架构 |
| [09-etl-assets-and-directory-design.md](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/09-etl-assets-and-directory-design.md) | 作为本次目录规划的权威设计文档 |
| [12-data-development-workflow.md](https://github.com/lilei921/winning-dps-haven/blob/main/00-docs/design/12-data-development-workflow.md) | 核实引用及业务研发检索入口 |
| `13-implementation-validation-workflow.md` | 核实现场选型、验证案例及引用路径 |
| 各级 README、Skill | 同步实际资产路径和导航 |

迁移过程只调整目录和必要引用，不修改 SQL 业务逻辑、原生 Job ID、Task ID、Excel 原件及 JSON 配置内容。

## 十一、最终建议

本次调整应当确立以下架构：

```text
05-etl/
├── hdw/                     # 基础数据集成
├── odr/                     # 通用及共享加工
├── quality-indicators/      # 质量指标专用加工
├── operations/              # 运营决策专用加工
├── performance-assessment/  # 绩效考核专用加工
└── schedules/               # 独立及跨领域调度
```

核心原则可以归纳为：

- **基础数据按照数据体系组织。**
- **业务专用加工按照业务领域组织。**
- **共享加工资产只维护一份。**
- **技术加工类型根据实际需要在业务专题内部细分。**
- **继续保留 Job 归档、Task 优先、多系统适配的现有设计。**

这样不仅解决了 `label-prep` 的归属问题，也为未来运营决策、绩效考核及更多业务加工资产的积累预留了清晰的组织方式，而不需要引入新的管理机制。

本次已直接读取 GitHub 当前的架构、ETL 专项设计及相关 README。尚未逐一核实 ODS 批次、ODR 作业和 HDW 历史版本包的实际业务依赖，因此这些资产的进一步归类需要以真实配置为依据。当前仅完成方案分析，尚未修改仓库或提交 Commit。
