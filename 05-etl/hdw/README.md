# HDW 基础数据集成

本目录管理医院业务系统及数据湖向 HDW 集成的实际 ETL 作业。以统一的 HDW 模型为目标，针对不同源系统组合、数据提供方式和执行环境维护可复用的 DF Job / Task、映射、SQL 及原生配置快照，为 ODR、BI 和其他数据应用提供基础数据。

上级入口：[ETL 作业资产](../README.md)。

## 1. 数据链路与职责边界

```mermaid
flowchart LR
    S["医院业务系统"] --> H["HDW 基础数据集成"]
    S --> L["数据湖 · lake/"]
    L --> H
    H --> O["ODR · DWS / ADS"]
    H --> B["BI / 数据服务 / 患者 360"]
    O --> B
```

- 业务系统入湖独立归 [lake/](../lake/README.md)。HDW 基础集成包括业务系统直接集成至 HDW，以及从数据湖集成至 HDW；HDW 模型自身不设 ODS 层。
- 患者、就诊、医嘱等通用基础数据集成归本目录；通用及跨业务板块共享 ODR 加工归 [odr/](../odr/)。
- 质量指标专用标签前置 ODS、专科质控标签及专用加工归 [quality-indicators/](../quality-indicators/README.md)，即使其输出表物理上位于 HDW，也不归本目录。
- 源系统知识归 [03-sources/](../../03-sources/)，标准 HDW 模型归 [04-models/hdw/](../../04-models/hdw/README.md)。不同集成实现共享统一目标模型，不按源系统组合重复维护 HDW 模型。

## 2. 目录、清单与发版版本

现场每家医院的 HDW 目标数据库先确定，工程资产按目标数据库 → 公版集成类别 → 实际 Job / Task 组织。GP 和 MSSQL 是平等、独立的工程实现，共享业务定义及标准模型，不建立方言转换或配置继承机制。

| 公版类别 | Greenplum | SQL Server |
| --- | --- | --- |
| 5x | [gp/5x/catalog.md](gp/5x/catalog.md)（94 份） | [mssql/5x/catalog.md](mssql/5x/catalog.md)（94 份） |
| winex | [gp/winex/catalog.md](gp/winex/catalog.md)（54 份） | [mssql/winex/catalog.md](mssql/winex/catalog.md)（54 份） |
| 5x-winex | [gp/5x-winex/catalog.md](gp/5x-winex/catalog.md)（24 份） | [mssql/5x-winex/catalog.md](mssql/5x-winex/catalog.md)（24 份） |
| upload | [gp/upload/catalog.md](gp/upload/catalog.md)（50 份） | [mssql/upload/catalog.md](mssql/upload/catalog.md)（50 份） |

各数据库的非公版作业按真实资产在对应 `non-standard/` 建立，不预建空目录。公版类别不是模型版本或单一源系统版本。目录只用于缩小检索范围；具体适用性由真实依赖和证据判断。

### 2.1 发版范围与来源

V6.0.2612 原始发版包：GP 222 份（原 05 公版作业）、MSSQL 222 份（原 07 公版作业（MSSQL））、入湖 7 份（原 06 入湖作业，已归 [lake/](../lake/README.md)）。迁移前固定 [Git 快照](https://github.com/lilei921/winning-dps-haven/tree/d68e2fbe92162759e145a4cf0c97303ce5524925/05-etl/hdw/V6.0.2612) 保留原目录；原始文件字节不变，原业务分类见各公版清单。四个 2026-12-01 患者域样例目标数据源 ID 均为 331555549422239744、schema public，与 WiNEX 样例已记录的 Greenplum 目标一致，按该配置证据归 GP。样例与发版导出分别保留，未比较内部配置，不将样例视为发版基线或用其覆盖原件。

正式发布由发布范围记录和固定 Git Tag / Commit 表达，不为每次发布复制目录；仓库快照本身不证明全部资产已正式发布或实际部署。当前未创建正式 Tag，也未执行 DF 部署或验证。

### 2.2 原发版清单（待确认归属）

原件：[HDW公版作业表清单.xlsx](HDW公版作业表清单.xlsx)，原件 Blob SHA `385e97e0b90137f4e6bf894630abc25302ad682b`。按 Sheet 拆为四份 Markdown，暂就近保留于 HDW 根目录，因为原件没有标注数据库类型及发版版本。确认后将实际关系归入对应数据库/公版类别的 catalog.md，不建立独立 release-catalog/ 或未经核实的重复清单。

| Sheet | 作业名称数 | 目标表条目数 | 来源关系数 |
| --- | ---: | ---: | ---: |
| [卫宁5x](catalog-5x.md) | 150 | 664 | 2527 |
| [winex](catalog-winex.md) | 55 | 252 | 1494 |
| [5xhis+winex](catalog-5x-winex.md) | 24 | 112 | 766 |
| [三方中间库](catalog-upload.md) | 50 | 379 | 444 |
| 合计（类别相加） | 279 | 1407 | 5231 |

原声明与 V6.0.2612 导出范围并不等同；清单及实际导出均不以文件名直接判定覆盖或内部 Job 对应。UAT 采集及实施选型时核对清单、实际 Job、目标表、来源表及差异；未确认的信息不作为已验证依赖。

## 3. Job / Task 与工程资产

以实际 DF Job 为完整配置归档和交付单元，按真实作业名称组织目录；Task 是研发、测试及复用的细粒度单元。不因一个 Job 包含多个目标表而拆分原生配置。

| 资产 | 用途 |
| --- | --- |
| 原始 Excel（带导出时间戳） | 保留 DF 原生导出证据及完整配置 |
| 模型化 JSON（稳定名称） | 结构化配置快照，用于检索、解读和版本比较；不假定可直接导入 DF |
| 独立 SQL（按需） | SQL 型 Task 的日常文本研发入口，与实际脚本 Node 对应 |
| Job README / table-dependencies.md（按需） | 实际源目标依赖、适用条件、模型引用、差异和验证限制 |

映射型、同步型等非 SQL Task 优先维护实际 DF 原生映射、节点及配置，不强制拆出 SQL。独立 SQL 与原生配置中的脚本不得作为两个独立权威版本维护。源、目标和辅助输入表按真实归属关联模型；作业内嵌表结构仅为配置快照，不能直接当作已核实的标准模型。

现有案例：[WiNEX-患者信息](gp/winex/WiNEX-患者信息/README.md)，包含原始 Excel、JSON、五个 Task 的源目标模型引用，以及待验证问题。其他现有患者域样例按实际需要逐步补充依赖和适用条件，不推断未核实信息。

## 4. 研发、测试及回流

```mermaid
flowchart LR
    C["确定源系统 / 目标模型 / Job 基线"] --> E["Edit · 映射 / SQL / 原生配置"]
    E --> T["Validate / Test · DF 原生校验与测试"]
    T --> G{"必要测试通过？"}
    G -->|否 · 诊断修复| E
    G -->|是| B["Build · 导出 / 转换 / 同步"]
    B --> R["Review / Commit"]
```

Human 优先通过 DF GUI，Agent 优先使用已核实的 DF API / MCP，在获准环境内修改、调试和测试实际 Job / Task / Node。

重点核实受影响的源目标字段及映射、数据类型、主键与粒度、编码及值域转换、关联基数、增量水位、重复与删除处理、必要上下游数据结果。按实际加工逻辑和变更风险选择测试范围，不以配置保存成功或单个 Task 成功代替必要的完整 Job 验证。

必要测试通过后导出同一已测试配置，保留原始 Excel，转换 JSON 并同步实际变更的 SQL、依赖及模型引用；Review 后提交 Git。具体操作和证据要求见 [数据研发工程化](../../00-docs/design/04-data-engineering.md)。缺少环境、权限或运行证据时记录实际限制，不宣称测试、部署或发布通过。

## 5. 现场选型与复用

新医院实施时，先由现场 Environment Profile 确定 HDW 目标数据库（GP 或 MSSQL），再依据现场业务系统清单、实际数据提供方式、源系统厂商及版本、HDW 目标模型及 DF 能力检索对应公版类别候选作业。先核实实际依赖与兼容性，再选择满足要求且改动、验证成本最低的基线；不默认最新批次最适用。

源模型缺失时，从获准数据源按需进行 Source Discovery，补充实际表字段及语义知识后再确认选型。可按实际依赖复用 Job 或 Task，组合后须验证必要的完整 Job 及上下游结果。

现场适配与验证完成后，将通用修复和有复用价值的增量回流对应资产，保留确需并行维护的实现及适用条件，不按每家医院复制整套公版。现场选型、独立验证及发布见 [实施交付](../../00-docs/design/06-implementation-delivery.md)，增量回流见 [资产回流与复用](../../00-docs/design/07-asset-feedback-and-reuse.md)。

## 6. 按任务获取研发上下文

| 需要了解 | 知识入口 |
| --- | --- |
| 源系统、厂商、版本及源模型 | [源系统知识导航](../../03-sources/README.md) |
| HDW 目标模型 | [04-models/hdw](../../04-models/hdw/README.md) |
| DF 产品、配置、API / MCP | [08-knowledge/df](../../08-knowledge/df/README.md) |
| 通用 ETL 研发规范 | [08-knowledge/technical/etl](../../08-knowledge/technical/etl/README.md) |
| 字段映射与 SQL 研发 | [etl-mapping-flow](../../09-agent-assets/skills/3-etl-mapping-flow/)、[sql-mapping](../../09-agent-assets/skills/5-sql-mapping/) |
| DF 作业配置与导出 | [df-job-auto-config](../../09-agent-assets/skills/6-df-job-auto-config/)、[df-job-export](../../09-agent-assets/skills/7-df-job-export/SKILL.md) |
| 环境与现场配置 | [10-config](../../10-config/README.md) |

本 README 是 HDW 集成资产的导航入口，不是全量阅读清单或独立研发规范。按当前任务读取必要上下文；通用知识由对应专项维护，作业独有的依赖、例外及验证事实就近记录。
