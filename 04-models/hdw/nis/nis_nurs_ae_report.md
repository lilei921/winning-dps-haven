# nis_nurs_ae_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nis_nurs_ae_report` |
| 对象类型 | TABLE |
| 表注释 | 安全事件报告单 |
| 字段数 | 47 |
| 主键 | `nurs_ae_report_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `nurs_ae_report_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `nurs_ae_report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `scheduled_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 15 | `occupation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `occupation_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `diagnosis_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `diagnosis_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `event_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `event_location_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `event_location_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `event_type_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 26 | `event_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `event_level_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 28 | `event_level_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `expertise_concept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `expertise_concept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `professional_title_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 32 | `professional_title_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `ae_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `person_class_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 35 | `person_class_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 38 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 41 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 44 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；47 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
