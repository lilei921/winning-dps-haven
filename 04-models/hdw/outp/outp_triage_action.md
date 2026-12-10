# outp_triage_action

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_triage_action` |
| 对象类型 | TABLE |
| 表注释 | 门诊就诊分诊操作 |
| 字段数 | 65 |
| 主键 | `triage_action_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `triage_action_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `triage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `triage_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `queue_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `waitlist_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `origin_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `sign_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `triage_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `triage_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `triage_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `call_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `call_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `call_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `trans_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `trans_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `trans_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `encounter_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `encounter_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `encounter_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `encounter_register_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `encounter_register_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `encounter_register_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `triage_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `triage_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `triage_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `outp_clinic_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `outp_clinic_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `outp_clinic_area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `outp_clinic_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `outp_clinic_room_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `outp_clinic_room_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `outp_clinic_desk_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `outp_clinic_desk_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `outp_clinic_desk_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 36 | `visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `plus_number_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `transfer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `suspend_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `queue_category` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `queue_category_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `queue_category_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 43 | `jump_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `jump_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `jump_type_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `triaging_operator_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `triaging_operator_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `triaging_operator_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 49 | `triaged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `triage_action_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `queue_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `queue_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `queue_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 57 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 62 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；65 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
