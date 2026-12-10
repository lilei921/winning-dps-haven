# outp_visit_action_log

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `outp_visit_action_log` |
| 对象类型 | TABLE |
| 表注释 | 门诊接诊操作日志 |
| 字段数 | 32 |
| 主键 | `visit_action_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `visit_action_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `original_encounter_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `original_encounter_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `original_encounter_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `new_encounter_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `new_encounter_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `new_encounter_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `visited_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `visited_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `visited_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `visited_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `visited_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `visited_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `visit_action_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 22 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 23 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 24 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 26 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 29 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；32 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
