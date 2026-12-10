# 数据仓库模型导航

本目录按实际数据体系维护目标及共享表级模型，区分来源系统知识与数据仓库模型契约；不按 Job 复制模型，不因共用数据库混淆归属。现有模型的版本、字段和语义核实状态见各模型索引。

| 模型体系 | 入口 |
| --- | --- |
| HDW | [hdw/](hdw/README.md)：已观察表模型及核实状态 |
| HDW · 质量指标标签前置表 | [qctag/](qctag/README.md)：表名含 `qctag` 的 215 张前置表 |
| 独立 ODS · ods_win60 | [ods_win60/](ods_win60/README.md)：WiNEX 同步层表模型及证据 |
| ODR | [DWS](odr/dws/README.md)、[ADS](odr/ads/README.md)、[DIM](odr/dim/README.md)：odr60 分层表模型（catalog 直读） |

表级模型组织、提取和核实契约见[源系统知识与模型设计](../00-docs/design/11-source-system-knowledge.md#表级模型资产)。
