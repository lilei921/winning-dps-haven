# et_in_patient

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `et_in_patient` |
| 对象类型 | TABLE |
| 表注释 | 急诊入科患者表 |
| 字段数 | 100 |
| 主键 | `id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `input_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `triage_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `patient_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `active_regist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `area_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `bed_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `bed_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `bed_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `department` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `department_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `department_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `in_hosp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `out_hosp_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `out_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 17 | `out_dx` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `out_dx_name` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 19 | `nursing_level` | integer | — | — | — | 否 | 否 | — | — |
| 20 | `doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 22 | `nurse_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `nurse_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `first_doctor_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `first_doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `triage_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 27 | `triage_level` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `return_to` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `change_triage_level_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `first_direction` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `first_direction_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `transfer_to` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `transfer_to_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `in_hosp_ward` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `in_hosp_ward_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 36 | `in_hosp_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `in_hosp_department` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `in_hosp_department_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `in_hosp_department_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `status` | smallint | — | — | — | 否 | 否 | — | — |
| 41 | `reception_status` | smallint | — | — | — | 否 | 否 | — | — |
| 42 | `patient_type` | smallint | — | — | — | 否 | 否 | — | — |
| 43 | `drug_allergy_hx` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 44 | `dx_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `dx_name` | character varying(512) | 512 | — | — | 否 | 否 | — | — |
| 46 | `meal_attention` | integer | — | — | — | 否 | 否 | — | — |
| 47 | `delivery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 48 | `neonatal_score` | numeric(9,4) | — | 9 | 4 | 否 | 否 | — | — |
| 49 | `neonatal_weight` | numeric(9,0) | — | 9 | 0 | 否 | 否 | — | — |
| 50 | `stage_labor` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 51 | `is_same_room_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `is_lock_bed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `attention_tag_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `is_auto_out_hosp_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `rescue_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `is_unplan_back_rescue_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `is_doa_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `rescue_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `is_abnormal_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `is_temp_infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `ohca_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `rosc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `ihca_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `ihca_cpr_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `rosc_success_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `cpr_qc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `comatose_post_cpr_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `ttm_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `ecpr_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `ecpr_avc_ecc_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 73 | `septic_shock_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `ss_atb_in1h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `trauma_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `s_trauma_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `tp_iss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `surg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `surg_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `ed_or_time` | numeric(9,2) | — | 9 | 2 | 否 | 否 | 0 | — |
| 81 | `stp_ps24h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `ed_ivc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `ed_ivc_evc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `remark` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 85 | `sort_index` | smallint | — | — | — | 否 | 否 | — | — |
| 86 | `edis_mapping_key` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `edis_batch` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 90 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 91 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 92 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 93 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 94 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 96 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 97 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 98 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 99 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；100 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
