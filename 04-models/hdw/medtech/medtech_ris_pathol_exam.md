# medtech_ris_pathol_exam

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_pathol_exam` |
| 对象类型 | TABLE |
| 表注释 | 病理检查报告 |
| 字段数 | 108 |
| 主键 | `medtech_ris_pathol_exam_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_ris_pathol_exam_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `clin_order_item_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `clin_order_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 13 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `medtech_ris_report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `req_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `req_dept_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `add_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `first_diag_doctor_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `first_diag_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `first_diag_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `second_diag_doctor_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `second_diag_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `second_diag_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `review_doctor_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `review_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `review_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `publish_doctor_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `publish_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `publish_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `report_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `report_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `exam_site_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 43 | `exam_property_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `general_findings` | text | — | — | — | 否 | 否 | — | — |
| 45 | `microscope_findings` | text | — | — | — | 否 | 否 | — | — |
| 46 | `diag_content` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 47 | `add_comments` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 48 | `neg_pos_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `neg_pos_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `color_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `ris_report_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `ris_report_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `pathol_exam_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `pathol_exam_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `pathol_exam_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `sample_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `speci_barcode` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `speci_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `speci_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `speci_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `fix_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `fix_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `standard_fix_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `dehydrate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `stain_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `stain_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `section_quality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `section_quality_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `surg_quick_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `hpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `cpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `mpd_pathol_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `release_on_time_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `qc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `qc_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `iqa_eqa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `lab_iqa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `lab_eqa_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `lab_iqa_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `lab_eqa_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `lab_sqc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `lab_sqc_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `surg_quick_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `surg_quick_dx_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `paraffin_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `paraffin_dx_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `surg_quick_dx_x_paraffin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `pathol_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `pathol_dx_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `pathol_dx_full_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `pathol_dx_code_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `pathol_dx_x_clin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `charge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `pdf_release_url` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 95 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 96 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 97 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 98 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 99 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 100 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 102 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 103 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 104 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 105 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `spec_exam_desc` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 108 | `req_dept_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；108 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
