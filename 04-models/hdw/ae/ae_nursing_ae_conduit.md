# ae_nursing_ae_conduit

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ae_nursing_ae_conduit` |
| 对象类型 | TABLE |
| 表注释 | 护理不良事件_管路事件 |
| 字段数 | 70 |
| 主键 | `ae_nursing_ae_conduit_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ae_nursing_ae_conduit_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pat_consciousness` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `bfr_cs_sedative_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `bfr_cs_restraint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 6 | `self_extubat_count` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 7 | `event_accompany_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `accompany_by` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `accompany_other_by` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 10 | `event_activity` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `event_other_activity` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 12 | `mistake_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `mistake_type_other` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 14 | `unplan_extub_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `ett_conduit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `conduit_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `conduit_type_other` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 18 | `conduit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `fix_conduit_material` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `fix_conduit_material_other` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 21 | `reintubation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `fix_method_process` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `fix_method_process_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 24 | `event_reason` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `factor_phys_behave` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `factor_phys_behave_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 27 | `factor_work_process` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `factor_work_process_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 29 | `factor_personal` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `factor_personal_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 31 | `factor_comm` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `factor_comm_comment` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 33 | `factor_other` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `event_possible_reason` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `intervention_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `intervention_no_comment` | text | — | — | — | 否 | 否 | — | — |
| 37 | `intervention_med` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `intervention_med_comment` | text | — | — | — | 否 | 否 | — | — |
| 39 | `intervention_other` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `intervention_other_comment` | text | — | — | — | 否 | 否 | — | — |
| 41 | `type_comment` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `extubation_damage` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `conduit_fixing_method` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `tape_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `in_conduit_object` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 46 | `restraint_belt` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `conduit_slip_worker_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `restraint` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `restraint_other` | text | — | — | — | 否 | 否 | — | — |
| 50 | `in_conduit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 51 | `self_extubat_count_comment` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `complication` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `bleed_vol` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `bleed_vol_comment` | text | — | — | — | 否 | 否 | — | — |
| 55 | `conduit_type1_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `conduit_type2_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `conduit_type3` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `restraint_site` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 61 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 62 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 64 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 66 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 67 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 68 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 69 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；70 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
