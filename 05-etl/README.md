# ETL 作业资产

本目录管理实际 ETL 作业、任务、映射、SQL 与调度配置，按加工目的组织作业资产。

## 目录结构

| 目录 | 内容 |
| --- | --- |
| [lake/](lake/README.md) | 业务系统入湖作业，分为 [5x/](lake/5x/) 和 [winex/](lake/winex/) |
| [hdw/](hdw/README.md) | HDW 集成作业，按目标数据库分为 [gp/](hdw/gp/)（Greenplum）和 [mssql/](hdw/mssql/)（SQL Server） |
| [quality-indicators/](quality-indicators/README.md) | 质量指标专用加工作业，包括标签前置和专科质控 |
| [odr/](odr/) | 通用及共享 ODR 加工作业 |
| [schedules/](schedules/) | 独立调度流 |

## HDW 作业检索

先按目标数据库选择实现，再按现场源系统组合或数据提供方式选择公版类别。

| 公版类别 | Greenplum | SQL Server |
| --- | --- | --- |
| 5X | [gp/5x](hdw/gp/5x/catalog.md) | [mssql/5x](hdw/mssql/5x/catalog.md) |
| WiNEX | [gp/winex](hdw/gp/winex/catalog.md) | [mssql/winex](hdw/mssql/winex/catalog.md) |
| 5X + WiNEX | [gp/5x-winex](hdw/gp/5x-winex/catalog.md) | [mssql/5x-winex](hdw/mssql/5x-winex/catalog.md) |
| 第三方中间库 | [gp/upload](hdw/gp/upload/catalog.md) | [mssql/upload](hdw/mssql/upload/catalog.md) |

非公版作业按实际资产在对应数据库目录下维护。具体适用条件、作业清单及发版信息见 [HDW 目录](hdw/README.md)。

### HDW 作业检索

先按现场 HDW 目标数据库类型选择对应目录，再按公版集成类别检索作业清单。

| 公版类别 | Greenplum（GP） | SQL Server（MSSQL） |
| --- | --- | --- |
| 5x | [gp/5x](hdw/gp/5x/catalog.md) | [mssql/5x](hdw/mssql/5x/catalog.md) |
| winex | [gp/winex](hdw/gp/winex/catalog.md) | [mssql/winex](hdw/mssql/winex/catalog.md) |
| 5x-winex | [gp/5x-winex](hdw/gp/5x-winex/catalog.md) | [mssql/5x-winex](hdw/mssql/5x-winex/catalog.md) |
| upload | [gp/upload](hdw/gp/upload/catalog.md) | [mssql/upload](hdw/mssql/upload/catalog.md) |

具体适用条件及资产说明见 [HDW 入口](hdw/README.md)。

## 资产组织

以实际 Job 为原生配置归档和交付单元，完整保留作业配置及其中的表、字段结构快照；同一稳定 Task 的并行 SQL 实现可集中维护。具体作业的组织方式和说明在对应子目录维护。新增业务专用加工目录以实际作业资产为依据。
