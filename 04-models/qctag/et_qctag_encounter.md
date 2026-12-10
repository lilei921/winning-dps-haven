# et_qctag_encounter

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `et_qctag_encounter` |
| 对象类型 | TABLE |
| 表注释 | 急诊急救专项_急诊登记记录 |
| 字段数 | 36 |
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
| 8 | `in_hosp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `out_hosp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `visit_way_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `visit_way_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `visit_way_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `department_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `department_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `department_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `first_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `first_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `first_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `return_to_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `return_to_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `return_to_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 29 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 31 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 33 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；36 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
