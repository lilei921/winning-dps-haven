# outp_health_status

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_health_status` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊-健康概况 |
| 字段数 | 42 |
| 主键 | `encounter_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `last_menses_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 8 | `gestation_week` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `gestation_day` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `physiological_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `physiological_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `physiological_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `pathological_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `pathological_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `pathological_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `phy_exam_hgt` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 17 | `phy_exam_wt` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 18 | `bmi_index` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 19 | `bmi_index_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `bmi_index_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `bmi_index_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `abotype_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `abotype_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `abotype_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `rh_dtype_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `rh_dtype_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `rh_dtype_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 36 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `physiological_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `physiological_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `physiological_period_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；42 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
