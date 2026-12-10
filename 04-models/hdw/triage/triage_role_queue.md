# triage_role_queue

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `triage_role_queue` |
| 对象类型 | TABLE |
| 表注释 | 分诊角色排队 |
| 字段数 | 90 |
| 主键 | `role_waiting_information_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `role_waiting_information_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `waitlist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `sign_seq_no` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 5 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `waitlist_seq_no` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 8 | `origin_seq_no` | numeric(19,0) | — | 19 | 0 | 否 | 否 | — | — |
| 9 | `first_triage_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `age` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `triage_service_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `triage_service_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `triage_service_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `queue_resource_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `ess_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `ess_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `queue_business_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `encounter_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `queue_registration_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `queue_registration_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `queue_registration_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `queue_registration_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `queue_regist_shift_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `queue_regist_shift_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `queue_regist_shift_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `queue_regist_appointed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `queue_regist_time_period` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 36 | `queue_regist_sched_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `queue_regist_sched_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `queue_regist_sched_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 39 | `triage_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `triage_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `triage_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `queue_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `queue_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `queue_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `triage_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `queue_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `call_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `call_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `call_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `first_call_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `last_call_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `trans_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `trans_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `trans_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 55 | `plus_number_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `transfer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `suspend_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `triage_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `triage_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `triage_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 62 | `outp_clinic_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `outp_clinic_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `outp_clinic_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 65 | `outp_clinic_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `outp_clinic_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `outp_clinic_room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 68 | `outp_clinic_desk_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `outp_clinic_desk_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `outp_clinic_desk_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 71 | `queue_category` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `queue_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `queue_category_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `jump_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `jump_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `jump_type_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `triage_memo` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 78 | `queue_resource_category_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 80 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 81 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 82 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 83 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 84 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 86 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 87 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 88 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 89 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 90 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；90 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
