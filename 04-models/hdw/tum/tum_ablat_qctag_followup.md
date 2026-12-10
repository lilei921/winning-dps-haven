# tum_ablat_qctag_followup

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `tum_ablat_qctag_followup` |
| 对象类型 | TABLE |
| 表注释 | 肿瘤消融治疗_随访报告 |
| 字段数 | 58 |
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
| 11 | `procedure_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `procedure_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `followup_id` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `followup_source` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `followup_win_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 17 | `followup_win_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `followup_status_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `followup_status_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `enh_img_res_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `enh_img_res_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `enh_img_res_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `ablt_fup_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `ablt_loc_ctrl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `fup_30d_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `death_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `fup_6m_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `surv_6m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `fup_1y_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `surv_1y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `fup_2y_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `surv_2y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `fup_3y_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `surv_3y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `fup_5y_win_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `surv_5y_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `effect_follow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `lost_follow_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 40 | `upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `upload_recv_org` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 42 | `upload_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 43 | `upload_rpt_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 50 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 52 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 53 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 55 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 57 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；58 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
