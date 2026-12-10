# ae_med_surg_unplan_resurg

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ae_med_surg_unplan_resurg` |
| 对象类型 | TABLE |
| 表注释 | 医疗不良事件_非计划再手术 |
| 字段数 | 45 |
| 主键 | `event_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `event_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `adm_main_dx` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `first_surg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `plan_resurg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `first_surgeon_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `first_surgeon_title` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `plan_resurg_surgeon_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `plan_resurg_surgeon_title` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `post_first_surg_condition` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 10 | `resurg_reason` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 11 | `dept_opinion` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 12 | `dept_director_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `ms_dept_opinion` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `sign_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `pat_mistake` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 16 | `site_mistake` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 17 | `in_surg_accident` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `foreign_matter_leftover` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 19 | `other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `mistake_stage` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `factor_process` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `factor_process_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 23 | `factor_device` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `factor_device_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `factor_person` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `factor_person_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 27 | `factor_comm` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `factor_comm_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 29 | `intervention_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `intervention_no_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `intervention_med` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `intervention_med_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 33 | `intervention_other` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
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
