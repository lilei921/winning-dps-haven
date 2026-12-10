# outer_medtech_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outer_medtech_report` |
| 对象类型 | TABLE |
| 表注释 | 外院医技报告 |
| 字段数 | 94 |
| 主键 | `outer_medtech_report_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `outer_medtech_report_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `source_channel_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `source_channel_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `source_channel_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `medtech_rpt_name` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `report_type_no` | smallint | — | — | — | 否 | 否 | — | — |
| 13 | `category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `caterory_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `origin_report_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 16 | `report_pdf_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `medical_image_webview_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `medical_institution_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `medical_institution_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `ext_medtech_rpt_assoc_no_value` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `ext_medtech_rpt_assoc_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `ext_medtech_rpt_pdf_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `ext_medtech_image_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 24 | `pathology_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `pathology_diagnosis_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 26 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `patient_ext_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `id_no_type_out` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `gender_name` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 31 | `birth_at` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 33 | `age_of_month` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 34 | `age_of_day` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 35 | `age_of_hour` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 36 | `ward_ext_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `ward_ext_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `dept_ext_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `dept_ext_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `exec_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `release_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `release_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `ext_clinical_summary` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 46 | `evaluation_content` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 47 | `evaluation_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `evaluation_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `inspection_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `inspection_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `speci_text` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 53 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `exam_purpose` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 55 | `bar_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `sample_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `specimen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `collection_site` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 59 | `inspection_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `inspection_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `applicant_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `applicant_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `release_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 64 | `release_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `check_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 66 | `interpretation` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 67 | `conclusion` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 68 | `image_rpt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `radiology_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 70 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `check_operator_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `release_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 74 | `apply_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `evaluation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `sample_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `project_mutual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `project_mutual_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `recognition_status_no` | smallint | — | — | — | 否 | 否 | — | — |
| 80 | `reason` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 81 | `memo` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 82 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 84 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 85 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 86 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 87 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 88 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 90 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 91 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 92 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 93 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；94 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
