# surg_schedule

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_schedule` |
| 对象类型 | TABLE |
| 表注释 | 手术安排 |
| 字段数 | 77 |
| 主键 | `surg_schedule_no`、`encounter_type_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surg_schedule_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `clin_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `clin_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `clin_order_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `clin_order_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `encounter_type_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 12 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `surgery_seq` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `prescribing_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `prescribing_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `prescribing_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `prescribing_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `prescribing_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `prescribing_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `prescribing_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `prescribing_ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `prescribing_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `surg_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `surg_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 28 | `surgery_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `surgery_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `surgery_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 31 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 34 | `incision_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `incision_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `incision_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `surgery_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `surgery_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `surgery_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `planned_surgery_date` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `planned_surgery_time` | character varying(10) | 10 | — | — | 否 | 否 | — | — |
| 42 | `surgery_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `surgical_approach_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `surgical_approach_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `surgical_approach_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 46 | `surgery_duration` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `surgery_duration_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `surgery_duration_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `surgery_duration_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 50 | `operating_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `anesthetic_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `operation_count` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `consecutive_operation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `planned_reoperation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `blood_preparation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `autologous_blood_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `special_demand` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 58 | `preoperative_labtest_index` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 59 | `infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `unplanned_reoperation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `major_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `surgery_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `surgery_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `surgery_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `mini_invasive_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 67 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 68 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 69 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 71 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 73 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 74 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；77 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
