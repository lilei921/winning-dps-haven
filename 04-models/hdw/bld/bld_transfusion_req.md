# bld_transfusion_req

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `bld_transfusion_req` |
| 对象类型 | TABLE |
| 表注释 | 输血申请单 |
| 字段数 | 87 |
| 主键 | `bld_transfusion_req_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `bld_transfusion_req_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `newborn_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `his_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `req_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `req_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `req_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `req_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `req_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `req_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `req_ward_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `req_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `req_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `req_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `req_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `req_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `exam_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `exam_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `exam_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `void_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `void_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `void_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `confirm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `urgent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `past_disease_desc` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 36 | `exam_purpose_desc` | character varying(255) | 255 | — | — | 否 | 否 | — | — |
| 37 | `bt_consent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `bt_location_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `bt_location_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `bt_location_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `bt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `superior_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `superior_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `superior_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `director_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `director_doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `director_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `pat_bld_type` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `pat_bld_type_no` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `pat_bld_type_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `rh_bld_type` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `rh_bld_type_no` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `rh_bld_type_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `bld_antibody_screening` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `hbsag` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 56 | `req_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `req_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `hiv` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 59 | `anti_hcv` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 60 | `syphilis` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 61 | `plt` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 62 | `past_mat_hx` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 63 | `hgb` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 64 | `hct_percent` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 65 | `alt` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 66 | `bt_hx` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 67 | `reserve_bld_appt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `req_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `req_receive_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `req_receive_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `req_receive_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `req_receive_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 73 | `req_receive_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `req_receive_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `req_receive_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 76 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 77 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 78 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 79 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 81 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 83 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 84 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 85 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 86 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；87 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
