# ae_nursing_ar_infusion

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ae_nursing_ar_infusion` |
| 对象类型 | TABLE |
| 表注释 | 护理不良事件_输液不良反应 |
| 字段数 | 34 |
| 主键 | `ae_nursing_ar_infusion_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ae_nursing_ar_infusion_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `infusion_reaction` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `infusion_reaction_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 5 | `factor_work_process` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `factor_work_process_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 7 | `factor_personal` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `factor_personal_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 9 | `factor_drug` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `factor_drug_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 11 | `factor_comm` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `factor_comm_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 13 | `intervention_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `intervention_no_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 15 | `intervention_med` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `intervention_other` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 17 | `intervention_other_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 18 | `aft_process_condition` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `aft_process_condition_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 20 | `intervention_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 21 | `bact_culture_result` | text | — | — | — | 否 | 否 | — | — |
| 22 | `factor_consumable` | text | — | — | — | 否 | 否 | — | — |
| 23 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 24 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 25 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 26 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 28 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 31 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；34 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
