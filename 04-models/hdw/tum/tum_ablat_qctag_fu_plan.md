# tum_ablat_qctag_fu_plan

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `tum_ablat_qctag_fu_plan` |
| 对象类型 | TABLE |
| 表注释 | 肿瘤消融治疗_随访计划 |
| 字段数 | 50 |
| 主键 | `encounter_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `encounter_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 8 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `fu_plan_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `fu_plan_id` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 13 | `fu_plan_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `fu_plan_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `procedure_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `ablt_fup_plan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `fu_win_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `fu_enc_30d_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `followup_30d_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 21 | `fu_win_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `fu_enc_6m_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `followup_6m_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `fu_win_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `fu_enc_1y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `followup_1y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `fu_win_2y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `fu_enc_2y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `followup_2y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `fu_win_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `fu_enc_3y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `followup_3y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 33 | `fu_win_5y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `fu_enc_5y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `followup_5y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 36 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 40 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 42 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 45 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 47 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 49 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；50 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
