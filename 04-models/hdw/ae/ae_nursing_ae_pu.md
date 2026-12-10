# ae_nursing_ae_pu

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ae_nursing_ae_pu` |
| 对象类型 | TABLE |
| 表注释 | 护理不良事件_压疮事件 |
| 字段数 | 56 |
| 主键 | `ae_nursing_ae_pu_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `ae_nursing_ae_pu_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `event_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `event_location` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `bfr_admit_pu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `bfr_admit_pu_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 6 | `bfr_admit_pu_site` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `bfr_admit_pu_stage` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `inp_pu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `pu_site` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 10 | `accompany_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `perception` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `humidity` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `activity_ability` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `mobility` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 15 | `nutrient_intake_capacity` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `friction_shear` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `skin_condition` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `incontinence_condition` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `basic_condition` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `surg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `pu_score_method` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `pu_score_method_other` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 23 | `fall_assess_high_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `position_conversion` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `position_conversion_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `reduce_friction_shear` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 27 | `stress_reliever` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `nutrition_support` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `inp_pu_stage` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 30 | `process_method` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `mental_condition` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `nursing_method` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `braden_score` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 34 | `pu_other_site` | text | — | — | — | 否 | 否 | — | — |
| 35 | `pu_other_site_area` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `pu_site2` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `pu_site3` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `pu_site4` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `pu_site2_area` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `pu_site3_area` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `pu_site4_area` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `apply_inevita_pu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `stress_reliever_comment` | text | — | — | — | 否 | 否 | — | — |
| 44 | `nutrition_support_comment` | text | — | — | — | 否 | 否 | — | — |
| 45 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 47 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 48 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 53 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 54 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；56 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
