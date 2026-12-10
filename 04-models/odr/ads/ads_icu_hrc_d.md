# ads_icu_hrc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_icu_hrc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_重症医学(ICU)_人力资源配置 |
| 字段数 | 23 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（快照时间(HRC.snapshot_at)） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | — |
| 4 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 5 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | — |
| 6 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | now() | — |
| 7 | `employee_key` | numeric | — | 19 | 0 | 否 | 否 | — | 员工代理键 |
| 9 | `snapshot_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 快照时间 |
| 10 | `dept_id` | character varying | 64 | — | — | 否 | 否 | — | 科室标识 |
| 11 | `dept_no` | character varying | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_name` | character varying | 128 | — | — | 否 | 否 | — | — |
| 13 | `emp_type` | character varying | 64 | — | — | 否 | 否 | — | 人员类型 |
| 14 | `is_icu_doctor` | numeric | — | — | — | 否 | 否 | — | ICU医师标志 |
| 15 | `is_icu_nurse` | numeric | — | — | — | 否 | 否 | — | ICU护士标志 |
| 16 | `full_time_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全职标志 |
| 17 | `active_staff_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 在册在职标志 |
| 18 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | — |
| 20 | `is_del` | numeric | — | — | — | 否 | 否 | — | — |
| 21 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `icu_doctor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU医师标志 |
| 24 | `icu_nurse_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ICU护士标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；23 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
