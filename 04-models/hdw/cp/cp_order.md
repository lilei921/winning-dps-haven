# cp_order

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cp_order` |
| 对象类型 | TABLE |
| 表注释 | 临床路径医嘱 |
| 字段数 | 45 |
| 主键 | `cli_path_order_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cli_path_order_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cli_path_exec_treat_course_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `cli_path_execution_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `inpat_enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 12 | `order_period_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `order_period_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `order_period_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `cli_order_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `cli_order_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cli_order_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `prescribed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `drug_use_intention_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `drug_use_intention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `drug_use_intention_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `exec_hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `exec_hospital_area_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `exec_hospital_area_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `exec_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `exec_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `exec_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surgical_plan_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `gcp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `cli_path_order_change_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `cli_order_closed_cycle_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `cli_order_closed_cycle_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `cli_order_closed_cycle_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 36 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 37 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 39 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 42 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；45 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
