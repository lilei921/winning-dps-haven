# cv_report_action_log

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `cv_report_action_log` |
| 对象类型 | TABLE |
| 表注释 | 危急值报告操作记录 |
| 字段数 | 32 |
| 主键 | `cv_report_action_log_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `cv_report_action_log_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `cv_report_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `cv_activity_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `cv_activity_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `cv_activity_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 6 | `biz_event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `action_by_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `action_by_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `action_by_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `action_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `action_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `action_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `action_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `overtime_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `memo` | character varying(4000) | 4000 | — | — | 否 | 否 | — | — |
| 16 | `operator_role_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `operator_role_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `operator_role_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 19 | `cv_reply_content` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 20 | `reaction_duration` | integer | — | — | — | 否 | 否 | — | — |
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
