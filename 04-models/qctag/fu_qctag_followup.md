# fu_qctag_followup

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `fu_qctag_followup` |
| 对象类型 | TABLE |
| 表注释 | 患者随访报告(通用) |
| 字段数 | 59 |
| 主键 | `followup_id`、`hosp_scope_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `followup_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `followup_rec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 10 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 11 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `gender_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `gender_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `biz_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `biz_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 16 | `followup_win_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 17 | `followup_win_unit` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 18 | `followup_win_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `followup_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `followup_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `bdi_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `bdi_6m_gos_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `cvd_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `neu_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `onc_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `onc_tumor_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `pain_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `htx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `ltx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `lutx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `rtx_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `ren_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `hsct_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `rad_impl_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `tum_ablat_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `ecmo_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `chemo_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `pe_fu_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `pe_abnormal_fu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `followup_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `std_followup_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `post_followup_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `fu_edu_done_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `fu_suggestion` | text | — | — | — | 否 | 否 | — | — |
| 45 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 49 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 51 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 53 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 54 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 56 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；59 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
