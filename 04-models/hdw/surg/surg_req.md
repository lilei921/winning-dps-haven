# surg_req

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_req` |
| 对象类型 | TABLE |
| 表注释 | 手术操作申请单 |
| 字段数 | 118 |
| 主键 | `surg_req_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_req_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `req_ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `req_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `req_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `cli_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `surg_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `planned_surgery_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `operation_count` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `pre_surg_diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `pre_surg_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `pre_surg_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `surg_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 35 | `surg_oprt_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 36 | `icd9_cm3_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `icd9_cm3_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `surgery_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `surgery_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `surgery_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `surgical_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `surgical_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `surgical_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `surgical_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `surgical_position_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `surgical_position_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `surgery_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `surgery_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `surgery_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `surgical_anesthesia_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `surgical_anesthesia_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `surgical_anesthesia_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 56 | `surg_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `surg_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `surg_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `instructor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `instructor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `instructor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `surgeon_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `surgeon_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `surgeon_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `surg_assistant1_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `surg_assistant1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `surg_assistant1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 68 | `surg_assistant2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `surg_assistant2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `surg_assistant2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `anes_exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `anes_exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 73 | `anes_exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `anesthesiologist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `anesthesiologist_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `anesthesiologist_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 77 | `consecutive_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `consecutive_surgery` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `major_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `planned_reoperation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `unplanned_reoperation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `mini_invasive_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `implant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `artificial_implant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `multi_drug_resistant_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `hepatitis_antigen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `hbv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `hcv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `syphilis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `hiv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `infectious_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `infectious_disease_name` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 94 | `blood_preparation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `autologous_blood_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `frozen_section_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `surgical_consultation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 98 | `anesthesia_consultation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `multidisciplinary_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 100 | `special_infection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 101 | `inid_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 102 | `special_demand` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 103 | `req_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 104 | `req_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 105 | `req_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 106 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 107 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 108 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 109 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 110 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 111 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 112 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 114 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 115 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 116 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 117 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 118 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；118 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
