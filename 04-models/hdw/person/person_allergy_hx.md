# person_allergy_hx

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `person_allergy_hx` |
| 对象类型 | TABLE |
| 表注释 | 患者过敏史 |
| 字段数 | 40 |
| 主键 | `personal_allergy_history_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `personal_allergy_history_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pat_scope_id` | smallint | — | — | — | 否 | 否 | 127 | — |
| 4 | `allergen_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `allergen_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `allergen_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `allergen_class_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `allergen_class_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `allergen_class_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `allergen_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `allergen_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `allergen_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `allergy_result_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `allergy_result_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `allergy_result_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `allergy_symptom` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `allergen_criticality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `allergen_criticality_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `allergen_criticality_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `diagnosed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `allergy_history_source_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `allergy_history_source_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `allergy_history_source_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `operated_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `operated_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `operated_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `source_hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 30 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 31 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 32 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 34 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 37 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；40 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
