# medtech_ris_report

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `medtech_ris_report` |
| 对象类型 | TABLE |
| 表注释 | 检查医技报告 |
| 字段数 | 127 |
| 主键 | `medtech_rpt_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `medtech_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `medtech_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `medtech_rpt_title` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `medtech_rpt_title_info` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `medtech_rpt_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 6 | `medtech_rpt_type_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `medtech_rpt_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `medtech_rpt_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 23 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `idcard_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `idcard_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `clinical_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 37 | `exam_purpose` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 38 | `pathology_type_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `speci_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `speci_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `speci_text` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 42 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 46 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 48 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `inspection_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `inspection_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `inspection_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 52 | `inspection_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `check_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `check_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `check_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `check_operator_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `evaluation_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `evaluation_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `evaluation_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 60 | `evaluation_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `evaluation_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 62 | `infectious_disease_rpt_info` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `infectious_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `infectious_disease_rpt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `critical_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `cv_report_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `cv_report_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `cv_report_es` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `color_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `medtech_rpt_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `medtech_rpt_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `medtech_rpt_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `medtech_rpt_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 76 | `ca_info` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 77 | `ca_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 78 | `medtech_rpt_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 79 | `exam_rpt_list` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 80 | `image_ftp_address` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 81 | `cli_order_requisition_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 82 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `clin_order_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 84 | `clin_order_item_no` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 85 | `cli_order_req_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `cli_order_req_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 87 | `cli_order_req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 88 | `exam_ext_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `exam_ext_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 90 | `public_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 91 | `publisher_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `publisher_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `publisher_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 94 | `approve_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 95 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 97 | `qc_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 98 | `qc_result_no` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `rads_check_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 100 | `image_art_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 101 | `pl_mri_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 102 | `pi_rads_risk_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 103 | `mg_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 104 | `bi_rads_risk_assess_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 105 | `ce_ct_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 106 | `ce_ct_cme_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 107 | `device_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `device_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 109 | `printed_count` | smallint | — | — | — | 否 | 否 | 0 | — |
| 110 | `postive_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 111 | `tumor_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 112 | `charge_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 113 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 115 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 116 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 117 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 118 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 119 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 121 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 122 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 123 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 124 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 125 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `message_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 127 | `card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | 设备编号；由第三方自行上传，与DEVICE_NO仪器型号区分 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；127 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
