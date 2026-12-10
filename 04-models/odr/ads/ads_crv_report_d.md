# ads_crv_report_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_crv_report_d` |
| 对象类型 | TABLE |
| 表注释 | ads_危急值(crv)_危急值报告 |
| 字段数 | 11 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `crv_rptd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院危急值接获数 |
| 2 | `crv_same_day_treat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 当日处置住院危急值数 |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 4 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（危急值发现） |
| 5 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 7 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 8 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 9 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 10 | `crv_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊危急值报告数 |
| 11 | `crv_30min_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 30分钟内完成通报的门诊危急值报告数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；11 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
