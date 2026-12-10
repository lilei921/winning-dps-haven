# rmt_inp_qctag_enc_gd

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `rmt_inp_qctag_enc_gd` |
| 对象类型 | TABLE |
| 表注释 | 限制类技术_住院就诊事实表(广东) |
| 字段数 | 77 |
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
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `admit_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `discharge_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `first_exam_ther_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `first_trans_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `mahp_upload_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `total_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 20 | `inp_48h_trans_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `inp_8h_ord_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `high_abn_cost_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `death_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `irrev_disch_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `med_dispute_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `inp_day_count` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 28 | `main_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `main_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `main_dx_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 31 | `cvd_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `neuro_vasc_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `peri_vasc_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `comp_intv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `spine_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `arthro_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `hip_repl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `knee_repl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `resp_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `nasal_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `lary_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `gi_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `thor_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `gyne_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `uro_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `gensurg_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `peds_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `peds_surg_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `peds_resp_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `peds_gi_endo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `gdrt_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `gdrt_compl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `unplan_readmit31d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 58 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 60 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 61 | `created_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 62 | `modified_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 63 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 64 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 65 | `local_created_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `local_modified_at` | timestamp(6) without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `vad_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `islet_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `mskgrf_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `cornea_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `cmfd_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `omft_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `death_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `fu_win_30d_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `followup_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；77 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
