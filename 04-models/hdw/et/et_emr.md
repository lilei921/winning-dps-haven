# et_emr

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `et_emr` |
| 对象类型 | TABLE |
| 表注释 | 急诊电子病历 |
| 字段数 | 67 |
| 主键 | `emg_emr_record_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `emg_emr_record_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `emg_emr_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `emg_emr_set_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `emg_rhb_record_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `rhb_dir_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `emr_class_code` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `emr_class_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 8 | `emr_class_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 9 | `emg_emr_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `emg_emr_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `emg_emr_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `emg_emr_title` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `emergency_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `omrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `hospital_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `treat_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `treat_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `treat_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `enc_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `enc_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `enc_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `text_section_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `structured_data_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `pdf_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `emr_resource_location` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 34 | `mrt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `emr_monitor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `submitted_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `submitted_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `submitted_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `submitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `withdrawn_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `withdrawn_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `withdrawn_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `withdrawn_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `emr_created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `emr_created_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `emr_created_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `emr_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `ip_address` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `printed_count` | smallint | — | — | — | 否 | 否 | — | — |
| 50 | `is_latest` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `seq_no` | integer | — | — | — | 否 | 否 | — | — |
| 52 | `reviewed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `reviewed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `reviewed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `reviewed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 57 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 59 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 61 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 64 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；67 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
