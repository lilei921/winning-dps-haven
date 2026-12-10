# fu_qctag_plan

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `fu_qctag_plan` |
| 对象类型 | TABLE |
| 表注释 | 患者随访计划(通用) |
| 字段数 | 70 |
| 主键 | `fu_plan_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `fu_plan_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `fu_plan_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `fu_plan_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 4 | `fu_plan_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 12 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `bdi_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 16 | `cvd_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 17 | `neu_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 18 | `onc_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `pain_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `htx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `ltx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `lutx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `rtx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `ren_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `hsct_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `rad_impl_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `tum_ablat_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `ecmo_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `chemo_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `pe_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `followup_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `followup_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 33 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 35 | `fu_win_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `fu_enc_30d_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `followup_30d_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `fu_win_3m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `fu_enc_3m_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `followup_3m_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 41 | `fu_win_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `fu_enc_6m_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `followup_6m_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 44 | `fu_win_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `fu_enc_1y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `followup_1y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 47 | `fu_win_2y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `fu_enc_2y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `followup_2y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `fu_win_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `fu_enc_3y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `followup_3y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `fu_win_5y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `fu_enc_5y_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `followup_5y_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 62 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 63 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
