# inp_health_condition

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_health_condition` |
| 对象类型 | TABLE |
| 表注释 | 住院入院健康概况 |
| 字段数 | 48 |
| 主键 | `encounter_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `phy_exam_hgt` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 8 | `phy_exam_wt` | numeric(6,3) | — | 6 | 3 | 否 | 否 | — | — |
| 9 | `phy_exam_temp` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 10 | `phy_exam_dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 11 | `phy_exam_sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 12 | `heart_rate` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 13 | `sphygmus_times_min` | numeric(5,0) | — | 5 | 0 | 否 | 否 | — | — |
| 14 | `bmi_index` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 15 | `bmi_index_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `bmi_index_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `bmi_index_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `physiological_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `physiological_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `physiological_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `pathological_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `pathological_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `pathological_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `last_menses_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `gestation_week` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `gestation_day` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `expected_birth_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `abotype_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `abotype_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `abotype_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `rh_dtype_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `rh_dtype_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `rh_dtype_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `severity_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `severity_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `severity_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 39 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 40 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 42 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 45 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；48 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
