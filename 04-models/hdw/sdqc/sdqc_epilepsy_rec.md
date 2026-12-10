# sdqc_epilepsy_rec

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `sdqc_epilepsy_rec` |
| 对象类型 | TABLE |
| 表注释 | 癫痫类神经系统疾病医疗记录 |
| 字段数 | 65 |
| 主键 | `epilepsy_rec_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `epilepsy_rec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `epilepsy_rec_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 5 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `visited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `outp_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 10 | `inp_encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `inpatient_emr_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `inpatient_emr_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `mahp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `seizure_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `seizure_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `seizure_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `ett_times` | smallint | — | — | — | 否 | 否 | 0 | — |
| 22 | `dead_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `dead_date_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `followup_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `education_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 26 | `education_content` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 27 | `first_line_failure` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `second_line_failure` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `underlying_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 30 | `neuepi_3mo_old_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `neuepi_complete_rec_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `neuepi_aeds_3mo_old_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `neuepi_ar_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `neuepi_img_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `neuepi_eeg_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `neuepi_screening_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `neuepi_gestation_edu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `neuepi_wofca_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 39 | `neuepi_surg_scheduled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `neuepi_post_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 41 | `neuepi_post_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 42 | `neuepi_dx_surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `neuepi_post_aeds_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `neuepi_gcse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 45 | `neuepi_gcse_within_1h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `neuepi_gcse_apply_sitr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `neuepi_rcse_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `neuepi_rcse_anes_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `neuepi_rcse_intub_mv_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `neuepi_gcse_eeg_in24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `neuepi_gcse_neia_in72h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `neuepi_gcse_cfree_in72h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `neuepi_gcse_etiological_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 55 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 56 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 57 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 58 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 59 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 62 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 63 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 64 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；65 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
