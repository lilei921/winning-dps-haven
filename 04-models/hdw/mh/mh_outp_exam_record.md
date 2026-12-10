# mh_outp_exam_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mh_outp_exam_record` |
| 对象类型 | TABLE |
| 表注释 | 孕产妇产检-体格检查记录 |
| 字段数 | 154 |
| 主键 | `prenatal_care_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `prenatal_care_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `prenatal_care_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `pregnancy_document_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `healthcare_manual_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `patient_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 11 | `nutritional_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `nutritional_status_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 13 | `neck_exam_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 14 | `ppwt_weight` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 15 | `cw_weight` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 16 | `left_nipple_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `left_nipple_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 18 | `right_nipple_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `right_nipple_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 20 | `breast_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `breast_exam_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 22 | `heart_rhythm_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `heart_exam_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 24 | `heart_rhythm_exam_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 25 | `pulse` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 26 | `height` | numeric(6,2) | — | 6 | 2 | 否 | 否 | — | — |
| 27 | `body_temp` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 28 | `dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 29 | `sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 30 | `recheck_dbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 31 | `recheck_sbp` | numeric(3,0) | — | 3 | 0 | 否 | 否 | — | — |
| 32 | `lung_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 33 | `liver_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 34 | `spleen_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 35 | `spine_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 36 | `ext_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 37 | `edema_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `teeth_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `kjr_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `fh_not_palpable_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `fh_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 42 | `fh_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `fh_ratio` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `fh_height` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 45 | `maternal_ac` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 46 | `number_of_fetuses` | smallint | — | — | — | 否 | 否 | — | — |
| 47 | `ctg_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 48 | `fetal_position01_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `fetal_fhr01_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 50 | `fetal_fhr01_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 51 | `fetal_pmi01` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `rc_fetal_fhr01_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 53 | `abnormal_fhr01_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 54 | `fetal_position02_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `fetal_fhr02_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 56 | `fetal_fhr02_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `fetal_pmi02` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `rc_fetal_fhr02_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 59 | `abnormal_fhr02_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 60 | `fetal_position03_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `fetal_fhr03_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 62 | `fetal_fhr03_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `fetal_pmi03` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `rc_fetal_fhr03_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 65 | `abnormal_fhr03_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 66 | `fetal_position04_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 67 | `fetal_fhr04_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 68 | `fetal_fhr04_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 69 | `fetal_pmi04` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `rc_fetal_fhr04_bpm` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 71 | `abnormal_fhr04_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 72 | `obstetric_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 73 | `gynecologic_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 74 | `vulva_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `vulva_oterh_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 76 | `vagina_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 77 | `vagina_oterh_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 78 | `cervix_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 79 | `cervix_oterh_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 80 | `multiparous` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 81 | `un_pelvimetry` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 82 | `pelvimetry_isd` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 83 | `pelvimetry_icd` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 84 | `pelvimetry_ecd` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 85 | `pelvimetry_itd` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 86 | `murmur` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `physical_note` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 88 | `presentation01_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 89 | `rc_presentation01_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 90 | `presentation02_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 91 | `rc_presentation02_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 92 | `presentation03_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 93 | `rc_presentation03_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 94 | `presentation04_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 95 | `rc_presentation04_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 96 | `rc_engagement_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 97 | `rc_fetal_movement` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 98 | `proteinuria_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 99 | `present_hx` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 100 | `down_syndrome_screen` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 101 | `amniocentesis` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 102 | `nipt` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 103 | `psych_assessment` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 104 | `nt_scan` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 105 | `ogtt` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 106 | `blood_test` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 107 | `ultrasound` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 108 | `ecg` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 109 | `vaginal_discharge` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 110 | `mri` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 111 | `quad_screen` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 112 | `anatomy_scan` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 113 | `gbs` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 114 | `other_note` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 115 | `disease_dx_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 116 | `disease_dx_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 117 | `pregnancy_risk_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 118 | `green_risk_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 119 | `yellow_risk_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 120 | `orange_risk_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 121 | `red_risk_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 122 | `purple_risk_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 123 | `plan` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 124 | `next_prenatal_exam_date` | date | — | — | — | 否 | 否 | — | — |
| 125 | `risk_level_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 126 | `high_risk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 127 | `preg_ci_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 128 | `critical_care_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 129 | `diagnostic_studies` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 130 | `medications` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 131 | `abnormal_labs` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 132 | `reduced_number_pnv` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `re_sched_pna_date` | date | — | — | — | 否 | 否 | — | — |
| 134 | `vte_ra` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 135 | `assessment_summary` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 136 | `entry_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 137 | `entry_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 138 | `inspection_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 139 | `inspection_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 140 | `doctor_by_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 141 | `doctor_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 142 | `current_status` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 143 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 144 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 145 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 146 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 147 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 148 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 149 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 150 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 151 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 152 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 153 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 154 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；154 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
