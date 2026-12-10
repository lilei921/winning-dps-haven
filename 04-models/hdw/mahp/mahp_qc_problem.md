# mahp_qc_problem

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_qc_problem` |
| 对象类型 | TABLE |
| 表注释 | 首页质控问题 |
| 字段数 | 33 |
| 主键 | `qc_problem_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `qc_problem_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `qc_result_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `qc_scene_object_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `qc_scene_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `qc_scene_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `qc_group_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `qc_group_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `qc_group_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `qc_item_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `qc_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `qc_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `qc_rule_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `qc_rule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `qc_rule_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `qc_problem_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `qc_question_describe` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 21 | `qc_analysis_result` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 22 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 25 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 27 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 30 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；33 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
