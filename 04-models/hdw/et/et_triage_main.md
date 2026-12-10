# et_triage_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `et_triage_main` |
| 对象类型 | TABLE |
| 表注释 | 急诊预检分诊主表 |
| 字段数 | 43 |
| 主键 | `id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `in_hospital_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `input_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `patient_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `group_event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `update_count` | smallint | — | — | — | 否 | 否 | — | — |
| 7 | `status` | smallint | — | — | — | 否 | 否 | — | — |
| 8 | `last_status_change_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `year` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `month` | smallint | — | — | — | 否 | 否 | — | — |
| 11 | `day` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `treatment_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `triage_number` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `reception_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `triage_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `triage_index` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `reception_dept_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `reception_department_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `reception_department_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `reception_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `reception_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `reception_status` | smallint | — | — | — | 否 | 否 | — | — |
| 23 | `automatic_groupevent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `transfer_to` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `transfer_to_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `first_direction` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `first_direction_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `his_register_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `sort_index` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `snapshot_batch` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 31 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 33 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 34 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 35 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 37 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 40 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 42 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；43 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
