# resp_qctag_inp_enc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `resp_qctag_inp_enc` |
| 对象类型 | TABLE |
| 表注释 | 呼吸内科_住院就诊记录表 |
| 字段数 | 56 |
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
| 8 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 9 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 10 | `stat_date` | date | — | — | — | 否 | 否 | — | — |
| 11 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `atnd_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `atnd_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `atnd_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 17 | `main_dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `main_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `main_dx_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `pte_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `copd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `aecopd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `cap_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 24 | `dvt_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `pte_diag_chk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `pte_risk_strat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `pte_high_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `pte_major_bleed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `abg_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `chest_img_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `ecg_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `echo_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `anti_inf_pre_samp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `thrombolysis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `anti_coag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `neb_bronchdil_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `mv_therapy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `imv_therapy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `cap_sev_eval_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `cap_low_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `inp_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 46 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 48 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 49 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 50 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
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
