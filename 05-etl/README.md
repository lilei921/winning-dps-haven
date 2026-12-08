# ETL 研发入口

本目录管理实际 ETL 作业、任务、映射、SQL 与调度配置，以实际 Job 为原生配置归档和交付单元；同一稳定 Task 的并行 SQL 实现可集中维护。DF 产品内部元数据与接口知识不在此重复维护。

## 作业资产

按加工目的组织基础及共享数据加工与业务专用加工。现有标签前置 ODS 和专科质控资产已归入 quality-indicators/；运营决策、绩效考核专用加工按实际资产建立，不预建空目录。模型归属仍由 04-models 维护。

| 分类 | 入口 |
| --- | --- |
| HDW 集成 | [hdw/](hdw/) |
| 质量指标专用加工 | [quality-indicators/](quality-indicators/README.md) |
| 通用及共享 ODR 加工 | [odr/](odr/) |
| 独立调度流 | [schedules/](schedules/) |

目录组织、系统组合语义命名、Job/Task 边界、SQL 与配置快照一致性、迁移及回流见 [数据研发工程化](../00-docs/design/04-data-engineering.md)。专科质控目标结构采用业务专题优先，同一 Task 的公版和混合系统实现集中维护；现有四个专题、六套 Job 已完成 Task 优先目录迁移，见 [专科质控入口](quality-indicators/specialty-qc/README.md)。

## 按任务获取研发上下文

| 需要了解 | 唯一知识入口 |
| --- | --- |
| DF 对象、产品元数据及配置结构 | [DF 产品知识](../08-knowledge/df/README.md)、[models](../08-knowledge/df/models/)、[导出结构](../08-knowledge/df/configuration-schema.md) |
| DF API 与 MCP | [API 知识](../08-knowledge/df/api/)、[MCP 知识](../08-knowledge/df/mcp/)、[DF 现有资料与方法](../08-knowledge/df/README.md#当前入口) |
| ETL 场景研发与验证 | [ETL 知识](../08-knowledge/technical/etl/README.md) |
| 业务定义、源系统与目标模型 | [指标](../02-indicators/)、[源系统](../03-sources/)、[数据仓库模型](../04-models/) |
| 研发方法与工具 | [Agent Skills](../09-agent-assets/skills/)、[MCP 接入资产](../09-agent-assets/mcp/) |
| 实际环境 | [10-config](../10-config/) |
| 现场经验与诊断 | [implementations](../08-knowledge/implementations/)、[troubleshooting](../08-knowledge/troubleshooting/) |

按当前 Job、Task 和变更范围选择上下文；具体作业的特殊知识在对应目录按需维护。优先复用 DF 原生研发、调试、验证和配置回流能力，见 [平台原生能力](../00-docs/design/03-platform-capabilities.md)。现场选型、独立验证及发布见 [实施可信业务交付](../00-docs/design/06-implementation-delivery.md)，增量治理见 [可复用知识与工程增量回流](../00-docs/design/07-asset-feedback-and-reuse.md)。总体数据链路见 [总体架构](../00-docs/design/02-workspace-architecture.md)。目录入口不是全量阅读清单。

## 作业与模型关联

Job README 按需引用实际使用的源系统及数据仓库表模型。作业内的表和字段结构作为配置快照完整保留；从中沉淀独立模型时按真实系统归属分类，而非 SOURCE/TARGET 标记，先记录快照及差异，核实后再确认。详见 [表级模型资产与提取约定](../00-docs/design/11-source-system-knowledge.md#表级模型资产)。
