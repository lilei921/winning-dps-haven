# inp_emr

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `inp_emr` |
| 对象类型 | TABLE |
| 表注释 | 住院电子病历 |
| 字段数 | 80 |
| 主键 | `inpatient_emr_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inpatient_emr_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `inpatient_emr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `emr_class_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `emr_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `emr_class_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `emr_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `emr_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `emr_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `emr_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 11 | `cd_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `cd_concept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `cd_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `emr_set_title` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 15 | `emr_set_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `emr_set_submit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `emr_set_submiter_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `emr_set_submiter_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `emr_set_submiter_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `text_section_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `structured_data_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `pdf_exist_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `file_store_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `emr_resource_location` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 25 | `pdf_page_index` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 26 | `mrt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `template_head` | text | — | — | — | 否 | 否 | — | — |
| 28 | `interaction_rule_content` | text | — | — | — | 否 | 否 | — | — |
| 29 | `major_version` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `minor_version` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `fix_version` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `emr_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `emr_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `emr_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `es_id` | integer | — | — | — | 否 | 否 | — | — |
| 46 | `mr_created_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `mr_created_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `mr_created_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `mr_modified_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `mr_modified_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `mr_modified_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `mr_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `archived_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `archived_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `archived_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `archived_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 57 | `archived_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `reviewed_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `reviewed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `reviewed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 61 | `reviewed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `withdrawn_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `withdrawn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `withdrawn_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `withdrawn_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `served_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 68 | `emr_editor_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 70 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 71 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 72 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 74 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 76 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 77 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 78 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；80 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
