# HDW 基础数据集成

本目录管理医院业务系统及数据湖向 HDW 集成的实际 ETL 作业。以统一的 HDW 模型为目标，针对不同源系统组合、数据提供方式和执行环境维护可复用的 DF Job / Task、映射、SQL 及原生配置快照，为 ODR、BI 和其他数据应用提供基础数据。

上级入口：[ETL 研发入口](../README.md)；目录及资产契约：[09 ETL 工程资产与目录设计](../../00-docs/design/09-etl-assets-and-directory-design.md)。

## 1. 数据链路与职责边界

```mermaid
flowchart LR
    S["医院业务系统"] --> H["HDW 基础数据集成"]
    S --> L["数据湖"]
    L --> H
    H --> O["ODR · DWS / ADS"]
    H --> B["BI / 数据服务 / 患者 360"]
    O --> B
```

- HDW 基础集成包括业务系统直接集成至 HDW，以及从数据湖集成至 HDW；HDW 模型自身不设 ODS 层。
- 患者、就诊、医嘱等通用基础数据集成归本目录；通用及跨业务板块共享 ODR 加工归 [odr/](../odr/)。
- 质量指标专用标签前置 ODS、专科质控标签及专用加工归 [quality-indicators/](../quality-indicators/README.md)，即使其输出表物理上位于 HDW，也不归本目录。
- 源系统知识归 [03-sources/](../../03-sources/)，标准 HDW 模型归 [04-models/hdw/](../../04-models/hdw/README.md)。不同集成实现共享统一目标模型，不按源系统组合重复维护 HDW 模型。

## 2. 当前目录与适用场景

### 2.1 公版及非公版

| 目录 | 集成类别 | 当前代表性资产 |
| --- | --- | --- |
| [5x/](5x/) | 卫宁 5X 系统公版集成 | [5X-患者域](5x/5X-患者域/) |
| [5x-winex/](5x-winex/) | 5X + WiNEX 系统组合公版集成 | [5X-患者域](5x-winex/5X-患者域/) |
| [winex/](winex/) | WiNEX 公版集成 | [WiNEX-患者信息](winex/WiNEX-患者信息/README.md) |
| [upload/](upload/) | 通过数据上传／第三方中间库提供数据的公版集成 | [WN_DataUpLoad-患者域](upload/WN_DataUpLoad-患者域/) |
| [non-standard/](non-standard/) | 公版无法直接覆盖、确需独立维护的非公版集成 | 当前仅有占位文件，尚无作业资产 |

上述四种公版与一种非公版是 HDW 集成实现类别，不是 HDW 模型版本，也不是单一源系统的产品版本或专科质控系统兼容族。目录名称提供检索线索，实际适用条件以 Job / Task 依赖、现场系统及已核实的配置为准。同名 Job 不代表配置、映射或适用条件相同。

### 2.2 现有版本批次

[V6.0.2612/](V6.0.2612/) 保留现有版本批次的原始组织和导出文件。

| 子目录 | 当前内容 |
| --- | --- |
| [05 公版作业](V6.0.2612/05%20公版作业/) | 5xHIS+WiNEX、WiNEX、三方中间库、卫宁5X 四类 |
| [06 入湖作业](V6.0.2612/06%20入湖作业/) | 5X HIS、手术麻醉、检查、急诊、LIS、院感及 WiNEX 入湖导出文件 |
| [07 公版作业（MSSQL）](V6.0.2612/07%20公版作业（MSSQL）/) | 5xHIS+WiNEX、WiNEX、三方中间库、卫宁5X 四类 |

该批次与上面的四类公版样例同时存在。尚未逐个核实两者的 Job 对应关系、版本差异、执行方言及复用范围，不应仅凭名称合并、覆盖或认定兼容。目录名不等同于已核实的 Git 正式发布 Tag 或现场部署状态。入湖作业暂保留原组织，不将其误认作 HDW 自身的 ODS 层；后续按实际资产和独立维护需求评估归属。

## 3. Job / Task 与工程资产

以实际 DF Job 为完整配置归档和交付单元，按真实作业名称组织目录；Task 是研发、测试及复用的细粒度单元。不因一个 Job 包含多个目标表而拆分原生配置。

| 资产 | 用途 |
| --- | --- |
| 原始 Excel（带导出时间戳） | 保留 DF 原生导出证据及完整配置 |
| 模型化 JSON（稳定名称） | 结构化配置快照，用于检索、解读和版本比较；不假定可直接导入 DF |
| 独立 SQL（按需） | SQL 型 Task 的日常文本研发入口，与实际脚本 Node 对应 |
| Job README / table-dependencies.md（按需） | 实际源目标依赖、适用条件、模型引用、差异和验证限制 |

映射型、同步型等非 SQL Task 优先维护实际 DF 原生映射、节点及配置，不强制拆出 SQL。独立 SQL 与原生配置中的脚本不得作为两个独立权威版本维护。源、目标和辅助输入表按真实归属关联模型；作业内嵌表结构仅为配置快照，不能直接当作已核实的标准模型。

现有案例：[WiNEX-患者信息](winex/WiNEX-患者信息/README.md)，包含原始 Excel、JSON、五个 Task 的源目标模型引用，以及待验证问题。其他现有患者域样例按实际需要逐步补充依赖和适用条件，不推断未核实信息。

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

必要测试通过后导出同一已测试配置，保留原始 Excel，转换 JSON 并同步实际变更的 SQL、依赖及模型引用；Review 后提交 Git。具体操作和证据要求以 [12 数据开发工作流程](../../00-docs/design/12-data-development-workflow.md) 及 [09 资产契约](../../00-docs/design/09-etl-assets-and-directory-design.md) 为准。缺少环境、权限或运行证据时记录实际限制，不宣称测试、部署或发布通过。

## 5. 现场选型与复用

新医院实施时，依据现场业务系统清单、实际数据提供方式、源系统厂商及版本、数据库方言、HDW 目标模型及 DF 能力检索候选作业。先核实实际依赖与兼容性，再选择满足要求且改动、验证成本最低的基线；不默认最新批次最适用。

源模型缺失时，从获准数据源按需进行 Source Discovery，补充实际表字段及语义知识后再确认选型。可按实际依赖复用 Job 或 Task，组合后须验证必要的完整 Job 及上下游结果。

现场适配与验证完成后，将通用修复和有复用价值的增量回流对应资产，保留确需并行维护的实现及适用条件，不按每家医院复制整套公版。现场选型、独立验证、发布及回流遵循 [06 版本发布与实施复用](../../00-docs/design/06-release-and-implementation-reuse.md) 和 [13 实施验证工作流程](../../00-docs/design/13-implementation-validation-workflow.md)。

## 6. 按任务获取研发上下文

| 需要了解 | 知识入口 |
| --- | --- |
| 源系统、厂商、版本及源模型 | [03-sources](../../03-sources/)、[05 业务源系统知识](../../00-docs/design/05-source-system-knowledge.md) |
| HDW 目标模型 | [04-models/hdw](../../04-models/hdw/README.md) |
| DF 产品、配置、API / MCP | [08-knowledge/df](../../08-knowledge/df/README.md) |
| 通用 ETL 研发规范 | [08-knowledge/technical/etl](../../08-knowledge/technical/etl/README.md) |
| 字段映射与 SQL 研发 | [etl-mapping-flow](../../09-agent-assets/skills/3-etl-mapping-flow/)、[sql-mapping](../../09-agent-assets/skills/5-sql-mapping/) |
| DF 作业配置与导出 | [df-job-auto-config](../../09-agent-assets/skills/6-df-job-auto-config/)、[df-job-export](../../09-agent-assets/skills/7-df-job-export/SKILL.md) |
| 环境与现场配置 | [10-config](../../10-config/README.md) |
| 总体数据链路与平台能力 | [02 Workspace 架构](../../00-docs/design/02-workspace-architecture.md)、[04 平台能力](../../00-docs/design/04-platform-capabilities.md) |

本 README 是 HDW 集成资产的导航入口，不是全量阅读清单或独立研发规范。按当前任务读取必要上下文；通用知识由对应专项维护，作业独有的依赖、例外及验证事实就近记录。
