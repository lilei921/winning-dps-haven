# crv_qctag_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `crv_qctag_rpt` |
| 对象类型 | TABLE |
| 表注释 | 闭环管理_危急值报告 |
| 字段数 | 45 |
| 主键 | `cv_report_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cv_report_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `inp_critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `op_critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `er_critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `critical_item_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `critical_item_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `critical_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `notify_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `treat_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 22 | `critical_rpt_cost_min` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 23 | `notify_30min_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `critical_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `critical_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `lab_critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `lab_critical_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `exam_critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `exam_critical_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `micro_critical_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `micro_critical_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `today_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 35 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 37 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 38 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
