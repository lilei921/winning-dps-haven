# ETL 作业资产

本目录管理实际 ETL 作业、任务、映射、SQL 与调度配置，按加工目的组织作业资产。

## 目录结构

| 目录 | 内容 |
| --- | --- |
| [lake/](lake/README.md) | 业务系统入湖作业 |
| [hdw/](hdw/README.md) | HDW 集成作业（GP / MSSQL） |
| [quality-indicators/](quality-indicators/README.md) | 质量指标专用加工作业，包括标签前置和专科质控 |
| [odr/](odr/) | 通用及共享 ODR 加工作业 |
| [schedules/](schedules/) | 独立调度流 |

## 资产组织

以实际 Job 为原生配置归档和交付单元，完整保留作业配置及其中的表、字段结构快照；同一稳定 Task 的并行 SQL 实现可集中维护。具体作业的组织方式和说明在对应子目录维护。新增业务专用加工目录以实际作业资产为依据。
