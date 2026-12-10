# neu_qctag_inp_ci

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `neu_qctag_inp_ci` |
| 对象类型 | TABLE |
| 表注释 | 神经系统专项_脑梗死 |
| 字段数 | 106 |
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
| 11 | `record_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 12 | `dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `attending_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `attending_doctor_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `attending_doctor_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `primary_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 19 | `primary_diag_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 20 | `ci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `aci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `aci_effi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 23 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 24 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 25 | `onset_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 26 | `arrival_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 27 | `em_visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 28 | `ct_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 29 | `lab_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 30 | `ivt_drug_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 31 | `artery_punct_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 32 | `reperf_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `reperfusion_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 34 | `nihss_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 35 | `mtici_grade` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `ci_nihss_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 38 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 39 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `surg_oprt_no` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 41 | `surg_oprt_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 42 | `surg_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `surg_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `surg_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `ci_24hed_ct30m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 46 | `ci_24hed_hcct_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 47 | `ci_24hed_lab45m_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `ci_24hed_hlab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `ci_45h_ivt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `ci_45h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `ci_6h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `ci_6h_reperf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 53 | `aci_6h_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `aci_6h_reperf_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `ci_ivt_dnt60_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 56 | `ci_ivt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `ci_6h_alvo_evt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `ci_6h_alvo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `ci_ndis_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `ci_ndis_dapt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `ci_apt48_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `ci_nwlk_dvt48_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `ci_nwlk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `ci_statin_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `ci_af_acg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `ci_af_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `ci_vasc7_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `ci_swlw_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `ci_rehab_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `ci_24hadm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `ci_24hevt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `ci_24hevt_pimg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `ci_24hevt_dpt90_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `ci_24hevt_prt60_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `ci_24hevt_recan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `ci_24hevt_neoem_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `ci_24hevt_sich_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `ci_24hevt_dth_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `death_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `ci_htn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `ci_dm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `ci_disat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `ci_disstat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `ci_htn_ahtn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `ci_dm_adm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `ci_af_disacg_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `mrs_90d_score` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 89 | `ci_24hevt_mrs90_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `ci_24hevt_mrs02_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `ci_24hevt_dth90_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `current_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `hospital_area_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `hospital_area_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 96 | `hospital_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 98 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 99 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 100 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 101 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 102 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 103 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 104 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 105 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；106 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
