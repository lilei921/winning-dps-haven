# surg_anes_schedule

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_schedule` |
| 对象类型 | TABLE |
| 表注释 | 手术麻醉安排 |
| 字段数 | 46 |
| 主键 | `surgical_anesthesia_plan_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `surgical_anesthesia_plan_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `mrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `surgery_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `surgery_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `surgery_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 12 | `surgical_incision_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `surgical_incision_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `surgical_incision_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `incision_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `incision_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `incision_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `surgery_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `surgery_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `surgery_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `surgery_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `icd9_cm3_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `icd9_cm3_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `surgical_anesthesia_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `surgical_anesthesia_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `surgical_anesthesia_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `surgical_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surgical_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `surgical_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `surgical_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `surgical_position_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `surgical_position_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `clin_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `clin_order_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 40 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 43 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 45 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；46 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
