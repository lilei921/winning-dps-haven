# outp_qctag_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_qctag_enc` |
| 对象类型 | TABLE |
| 表注释 | 门诊专项_就诊登记 |
| 字段数 | 56 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `emr_record_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `std_dx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `outp_med_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `ntr_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `ntr_op_complaint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 31 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 33 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 35 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `ped_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `ntr_emm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `ntr_bca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `chief_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `deputy_chief_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `attending_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `outp_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `outp_senior_doc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `init_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `revisit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `emer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `triage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `triage_lv4_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `reg_person_ceshi_qty` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `wait_duration_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | 就诊等待时长(分钟) |
| 54 | `scheduled_appointed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | 预约就诊标志 |
| 55 | `additional_number_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | 加号就诊标志 |
| 56 | `endo_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | 内分泌科标志 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
