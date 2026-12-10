# dial_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `dial_main` |
| 对象类型 | TABLE |
| 表注释 | 血透记录主表 |
| 字段数 | 57 |
| 主键 | `dial_main_no`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `dial_main_no` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `dial_recipe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `appt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `clin_req_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `pre_dial_sbp` | smallint | — | — | — | 否 | 否 | — | — |
| 14 | `pre_dial_dbp` | smallint | — | — | — | 否 | 否 | — | — |
| 15 | `pre_dial_temp` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 16 | `pre_dial_rr` | smallint | — | — | — | 否 | 否 | — | — |
| 17 | `pre_dial_pr` | smallint | — | — | — | 否 | 否 | — | — |
| 18 | `pre_dial_hr` | smallint | — | — | — | 否 | 否 | — | — |
| 19 | `pre_dial_bld_vol` | numeric(9,3) | — | 9 | 3 | 否 | 否 | — | — |
| 20 | `pre_dial_bld_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `catheter_condition_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 22 | `avf_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 23 | `new_avf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `checkin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `nurse_checkin_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `audit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `nurse_audit_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `thread_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `thread_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `a_thread_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `a_thread_count` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `v_thread_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `v_thread_count` | smallint | — | — | — | 否 | 否 | — | — |
| 34 | `complication_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 35 | `complication_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `complication_record_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `complication_doctor_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `complication_process_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 39 | `ar_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 40 | `ar_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `ar_record_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `ar_process_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 43 | `special_shift_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 44 | `special_shift_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `special_shift_record_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 51 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 54 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；57 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
