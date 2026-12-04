# 质量指标 ETL 工程资产

按稳定业务领域、专题组织质量指标专用数据加工；共用 ODS 同步只维护一次。标签前置、DWS、ADS 是加工类型，出现成组资产时才在专题内细分。保留原生 Job 配置与 Task 优先 SQL 实现，模型契约仍归 04-models。

| 实际资产 | 入口 |
| --- | --- |
| 共用标签前置 ODS | [ods/](ods/README.md) |
| 专科质控 | [specialty-qc/](specialty-qc/README.md) |

医院评审、医疗技术、单病种、核心制度、医院管理等按真实业务专用作业增量建立；共享实现引用唯一维护位置，不为未出现资产预建目录。政策和业务定义分别参见 [政策](../../01-policies/quality-indicators/README.md)、[指标](../../02-indicators/quality-indicators/README.md)；源系统及模型见 [03-sources](../../03-sources/README.md)、[04-models](../../04-models/)；[ETL 设计 09](../../00-docs/design/09-etl-assets-and-directory-design.md)。

2026-12-04 从旧 label-prep 目录迁移现有资产，保留原始配置、脚本、依赖清单和历史证据；不代表实际部署或业务验收通过。
