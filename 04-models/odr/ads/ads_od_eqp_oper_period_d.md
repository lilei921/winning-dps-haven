# ads_od_eqp_oper_period_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_od_eqp_oper_period_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_运营决策(od)_设备运营周期汇总表 |
| 字段数 | 11 |
| 主键 | `hospital_key`, `sys_soid`, `hospital_soid`, `dept_key`, `time_key` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 是 | 是 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 是 | 是 | — | 时间代理键（统计日期） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 是 | 是 | — | 科室维度键（运营周期不按科室汇总，固定为0） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 是 | 是 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统标识 |
| 7 | `eqp_inc_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 设备收费金额 |
| 8 | `eqp_lrg_inc_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 万元以上设备收费金额 |
| 9 | `eqp_cost_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 设备运行成本金额 |
| 10 | `eqp_depre_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 设备折旧金额 |
| 11 | `eqp_use_dur` | numeric | — | 19 | 4 | 否 | 否 | — | 设备使用时长 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；11 列，主键 hospital_key, sys_soid, hospital_soid, dept_key, time_key。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
