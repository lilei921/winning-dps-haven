# ads_outp_schedule_attend_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_outp_schedule_attend_d` |
| 对象类型 | TABLE |
| 表注释 | ADS层-门诊排班出班单元汇总表 |
| 字段数 | 12 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出诊） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 8 | `visit_period_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊时段维度键 |
| 9 | `sch_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊出诊单元数 |
| 10 | `ontime_sch_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 准时出诊门诊单元数 |
| 11 | `plan_sch_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 计划门诊单元数 |
| 12 | `stop_sch_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 停诊门诊单元数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；12 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
