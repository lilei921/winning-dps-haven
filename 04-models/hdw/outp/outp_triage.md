# outp_triage

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_triage` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊分诊 |
| 字段数 | 74 |
| 主键 | `triage_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `triage_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `triage_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `queue_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `sign_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `waitlist_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `origin_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `age` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `triage_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `triage_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `triage_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `call_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `call_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `call_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `trans_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `trans_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `trans_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `queue_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `queue_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `queue_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `queue_category` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `queue_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `queue_category_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `jump_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `jump_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `jump_type_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 38 | `triage_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `triage_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `triage_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `outp_clinic_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `outp_clinic_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `outp_clinic_room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `outp_clinic_desk_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `outp_clinic_desk_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `outp_clinic_desk_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 47 | `first_triage_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `first_call_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `last_call_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `plus_number_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `transfer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `call_number` | integer | — | — | — | 否 | 否 | — | — |
| 55 | `missed_number` | integer | — | — | — | 否 | 否 | — | — |
| 56 | `missed_reminder_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `missed_reminder_number` | integer | — | — | — | 否 | 否 | — | — |
| 58 | `triage_memo` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 59 | `suspend_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `noon_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `noon_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `noon_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 63 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 64 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 65 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 66 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 68 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 70 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 71 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 72 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 73 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；74 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
