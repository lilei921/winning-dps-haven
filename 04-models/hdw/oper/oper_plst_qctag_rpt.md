# oper_plst_qctag_rpt

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `oper_plst_qctag_rpt` |
| 对象类型 | TABLE |
| 表注释 | 整形美容_手术操作报告表 |
| 字段数 | 61 |
| 主键 | `oper_plst_rpt_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `oper_plst_rpt_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `gender_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `gender_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `surg_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `surg_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `surg_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `surgeon_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `surgeon_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `surgeon_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 21 | `surgery_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `surgery_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `surgery_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `surg_incision_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `surg_incision_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `surg_incision_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `incision_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `incision_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `incision_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `statistic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `stat_date` | date | — | — | — | 否 | 否 | — | — |
| 32 | `plas_surg_dept_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `i_incision_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `implant_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `flap_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `revision_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `blepharo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `hair_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `vag_tighten_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `proph_abx_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `wound_heal_a_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `ssi_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `early_folliculitis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `rectal_injury_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `flap_vasc_crisis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `vasc_crisis_ident_48h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 53 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 54 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 56 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 58 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 59 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；61 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
