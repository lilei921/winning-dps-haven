# nis_mobile_exec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `nis_mobile_exec` |
| 对象类型 | TABLE |
| 表注释 | 移动护理执行记录 |
| 字段数 | 61 |
| 主键 | `nis_mobile_exe_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `nis_mobile_exe_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `nis_mobile_exe_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `exec_plan_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `nis_mobile_exe_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `nis_mobile_exe_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `nis_mobile_exe_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `nis_mobile_exe_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `nis_mobile_class_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `nis_mobile_flow_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `nis_mobile_flow_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `nis_mobile_flow_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `cli_planned_exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `nis_scheduled_exec_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `nis_mobile_exe_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `nis_mobile_exe_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `nis_mobile_exe_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `nis_mobile_exe_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `nis_mobile_exe_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 25 | `nis_mobile_exe_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `nis_mobile_exe_end_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `nis_mobile_exe_end_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `nis_mobile_exe_end_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `nis_mobile_end_check_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `nis_mobile_end_check_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `nis_mobile_end_check_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `nis_mobile_exe_note` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 33 | `exe_dosage` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 34 | `exe_dosage_unit_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `exe_dosage_unit_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `exe_dosage_unit_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 37 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `exec_route_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `exec_route_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `exec_route_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `ward_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `nis_venous_line_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `medicine_batch_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `nis_adverse_reaction_desc` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 51 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 52 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 53 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 55 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
