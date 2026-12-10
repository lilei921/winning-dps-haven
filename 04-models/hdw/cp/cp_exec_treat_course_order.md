# cp_exec_treat_course_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cp_exec_treat_course_order` |
| 对象类型 | TABLE |
| 表注释 | 临床路径执行疗程医嘱 |
| 字段数 | 35 |
| 主键 | `cp_exec_treat_course_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cp_exec_treat_course_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cli_path_execution_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `cli_path_treat_course_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `treat_course_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 7 | `cli_order_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `treat_course_days_max` | smallint | — | — | — | 否 | 否 | — | — |
| 9 | `treat_course_days_min` | smallint | — | — | — | 否 | 否 | — | — |
| 10 | `treat_course_cost_max` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 11 | `treat_course_cost_min` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 12 | `treat_course_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `treat_course_start_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `treat_course_start_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `treat_course_start_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `treat_course_complete_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `treat_course_complete_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `treat_course_complete_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `treat_course_complete_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `hospital_day` | smallint | — | — | — | 否 | 否 | — | — |
| 21 | `treat_course_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `treat_course_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `treat_course_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 26 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 27 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 29 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 32 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；35 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
