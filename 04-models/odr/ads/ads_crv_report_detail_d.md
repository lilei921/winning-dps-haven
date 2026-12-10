# ads_crv_report_detail_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_crv_report_detail_d` |
| 对象类型 | TABLE |
| 表注释 | ads_危急值(crv)_危急值报告明细表 |
| 字段数 | 34 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（危急值发现时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `critical_value_id` | character varying | 64 | — | — | 否 | 否 | — | 危急值标识 |
| 9 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院编号 |
| 10 | `encounter_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊标识 |
| 11 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 12 | `encounter_type_code` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型代码 |
| 13 | `encounter_type_no` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型编码 |
| 14 | `encounter_type_name` | character varying | 128 | — | — | 否 | 否 | — | 就诊类型名称 |
| 15 | `encounter_type_id` | character varying | 64 | — | — | 否 | 否 | — | 就诊类型标识 |
| 16 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 17 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | 科室编码 |
| 18 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | 科室名称 |
| 19 | `notify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 通报时间 |
| 20 | `critical_value_type` | character varying | 64 | — | — | 否 | 否 | — | 危急值来源类型 |
| 21 | `source_id` | character varying | 64 | — | — | 否 | 否 | — | 源系统标识 |
| 22 | `source_system` | character varying | 64 | — | — | 否 | 否 | — | 源系统 |
| 23 | `notify_30min_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 危急值30分钟内通报完成标志 |
| 24 | `critical_item_id` | character varying | 64 | — | — | 否 | 否 | — | 危急值项目标识 |
| 25 | `critical_item_name` | character varying | 256 | — | — | 否 | 否 | — | 危急值项目名称 |
| 26 | `treatment_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 危急值处置时间 |
| 27 | `critical_report_duration_min` | numeric | — | 18 | 2 | 否 | 否 | — | 危急值报告耗时（分钟） |
| 28 | `inp_critical_value_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院患者危急值标志 |
| 29 | `treatment_same_day_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 当日处置标志 |
| 30 | `op_critical_value_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊患者危急值标志 |
| 31 | `emg_critical_value_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 急诊患者危急值标志 |
| 32 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 33 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 34 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；34 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
