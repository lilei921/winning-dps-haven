# ae_med_surg_event

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ae_med_surg_event` |
| 对象类型 | TABLE |
| 表注释 | 医疗不良事件_手术事件 |
| 字段数 | 38 |
| 主键 | `ae_med_surg_event_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ae_med_surg_event_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `find_mistake_stage` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 4 | `find_mistake_stage_comment` | text | — | — | — | 否 | 否 | — | — |
| 5 | `mistake_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `mistake_type_comment` | text | — | — | — | 否 | 否 | — | — |
| 7 | `surg_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 8 | `surg_standard_process` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `surg_standard_process_comment` | text | — | — | — | 否 | 否 | — | — |
| 10 | `factor_work_process` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 11 | `factor_work_process_comment` | text | — | — | — | 否 | 否 | — | — |
| 12 | `factor_personal` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 13 | `factor_personal_comment` | text | — | — | — | 否 | 否 | — | — |
| 14 | `factor_device` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 15 | `factor_device_comment` | text | — | — | — | 否 | 否 | — | — |
| 16 | `factor_comm` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 17 | `factor_comm_comment` | text | — | — | — | 否 | 否 | — | — |
| 18 | `factor_other` | text | — | — | — | 否 | 否 | — | — |
| 19 | `intervention_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `intervention_no_comment` | text | — | — | — | 否 | 否 | — | — |
| 21 | `intervention_med` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `intervention_med_comment` | text | — | — | — | 否 | 否 | — | — |
| 23 | `intervention_other` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `intervention_other_comment` | text | — | — | — | 否 | 否 | — | — |
| 25 | `aft_process_condition` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `pat_other_condition` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 28 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 29 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 30 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 32 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 35 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 37 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；38 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
