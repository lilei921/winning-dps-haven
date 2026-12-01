# ETL 研发入口

本目录管理实际 ETL 作业、任务、映射、SQL 与调度配置，以实际 Job 为归档单元。DF 产品内部元数据与接口知识不在此重复维护。

## 作业资产

| 分类 | 入口 |
| --- | --- |
| HDW 集成 | [hdw/](hdw/) |
| 标签前置 | [label-prep/](label-prep/) |
| ODR 加工 | [odr/](odr/) |
| 独立调度流 | [schedules/](schedules/) |

## 按任务获取研发上下文

| 需要了解 | 唯一知识入口 |
| --- | --- |
| DF 对象、产品元数据及配置结构 | [DF 产品知识](../08-knowledge/technical/df/README.md)、[models](../08-knowledge/technical/df/models/)、[导出结构](../08-knowledge/technical/df/configuration-schema.md) |
| DF API 与 MCP | [API 知识](../08-knowledge/technical/df/api/)、[MCP 知识](../08-knowledge/technical/df/mcp/)、[DF 现有资料与方法](../08-knowledge/technical/df/README.md#当前入口) |
| ETL 场景研发与验证 | [ETL 知识](../08-knowledge/technical/etl/README.md) |
| 业务定义、源系统与目标模型 | [指标](../02-indicators/)、[源系统](../03-sources/)、[数据仓库模型](../04-models/) |
| 研发方法与工具 | [Agent Skills](../09-agent-assets/skills/)、[MCP 接入资产](../09-agent-assets/mcp/) |
| 实际环境 | [10-config](../10-config/) |
| 现场经验与诊断 | [implementations](../08-knowledge/implementations/)、[troubleshooting](../08-knowledge/troubleshooting/) |

按当前 Job、Task 和变更范围选择上下文；具体作业的特殊知识在对应目录按需维护。优先复用 DF 原生研发、调试、验证和配置回流能力，见 [04 平台能力](../00-docs/design/04-platform-capabilities.md)。目录入口不是全量阅读清单。
