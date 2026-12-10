# consult_apply

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `consult_apply` |
| 对象类型 | TABLE |
| 表注释 | 住院会诊申请 |
| 字段数 | 71 |
| 主键 | `inp_consult_apply_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `inp_consult_apply_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `inp_emr_set_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `admission_number` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `bed_service_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_service_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `encounter_age` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `encounter_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `encounter_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `encounter_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `current_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `current_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `current_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `inpatient_emr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `apply_consult_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 23 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `apply_consult_employee_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `apply_consult_employee_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `apply_consult_employee_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `confirm_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `confirm_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `confirm_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `super_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `super_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `super_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `consultation_request_ext_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `consultation_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `consultation_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `consultation_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `consultation_purpose` | text | — | — | — | 否 | 否 | — | — |
| 41 | `consult_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `consult_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `consult_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `consult_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `consult_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `consult_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `consult_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `consult_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `consult_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `consult_completed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `consult_location` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 52 | `case_content` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 53 | `main_diagnosis_content` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 54 | `diagnosis_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 55 | `consult_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `consult_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `consult_order_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `consult_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `consult_cancel_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 65 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 67 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 68 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；71 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
