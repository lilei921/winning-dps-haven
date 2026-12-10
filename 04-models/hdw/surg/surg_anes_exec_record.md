# surg_anes_exec_record

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `surg_anes_exec_record` |
| 对象类型 | TABLE |
| 表注释 | 麻醉执行记录 |
| 字段数 | 140 |
| 主键 | `anes_exec_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `anes_exec_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `surg_exec_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `surg_schedule_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 9 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `surg_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 13 | `surg_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 14 | `anes_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 15 | `anes_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 16 | `surg_room_entered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `surg_room_exited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `resus_room_entered_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `resus_room_exited_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 20 | `abo_blood_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `abo_blood_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `abo_blood_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `rh_blood_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `rh_blood_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `rh_blood_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `surg_oprt_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `surg_oprt_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `surg_oprt_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 29 | `anes_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `anes_mode_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `anes_mode_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 32 | `surg_pos_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `surg_pos_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `surg_pos_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 35 | `fasting_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `pre_surg_spec_cond_desc` | character varying(1024) | 1024 | — | — | 否 | 否 | — | — |
| 37 | `anes_pos_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 38 | `anes_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 39 | `anes_complication_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 40 | `anes_complication_flag` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `anes_asa_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `anes_asa_grade_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `anes_asa_grade_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `anes_effect_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 45 | `anes_accident_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `anes_accident_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `anes_accident_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 48 | `pre_anes_medicine_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 49 | `pre_anes_medicine_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `pre_anes_medicine_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 51 | `anesthesiologist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `anesthesiologist_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `anesthesiologist_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 54 | `anesthesiologist_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 55 | `anesthesiologist_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 56 | `anesthesiologist2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `anesthesiologist2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `anesthesiologist2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 59 | `anesthesiologist2_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `anesthesiologist2_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 61 | `anesthesiologist3_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `anesthesiologist3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `anesthesiologist3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 64 | `anesthesiologist3_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 65 | `anesthesiologist3_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `anesthesiologist4_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `anesthesiologist4_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `anesthesiologist4_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 69 | `anesthesiologist4_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 70 | `anesthesiologist4_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 71 | `anes_assistant1_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `anes_assistant1_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `anes_assistant1_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 74 | `anes_assistant1_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 75 | `anes_assistant1_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 76 | `anes_assistant2_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `anes_assistant2_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `anes_assistant2_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 79 | `anes_assistant2_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 80 | `anes_assistant2_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 81 | `anes_assistant3_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `anes_assistant3_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `anes_assistant3_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 84 | `anes_assistant3_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 85 | `anes_assistant3_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 86 | `anes_assistant4_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `anes_assistant4_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `anes_assistant4_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 89 | `anes_assistant4_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 90 | `anes_assistant4_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 91 | `pacu_anesthesiologist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `pacu_anesthesiologist_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 93 | `pacu_anesthesiologist_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 94 | `anal_anesthesiologist_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `anal_anesthesiologist_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `anal_anesthesiologist_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 97 | `pacu_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `pacu_nurse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `pacu_nurse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 100 | `bleed_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 101 | `urine_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 102 | `total_input_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 103 | `infusion_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 104 | `blood_transfusion_vol` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 105 | `endotra_intubat_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 106 | `respiration_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 107 | `respiration_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 108 | `respiration_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `puncture_process_desc` | character varying(2048) | 2048 | — | — | 否 | 否 | — | — |
| 110 | `pre_pacu_temp` | numeric(5,2) | — | 5 | 2 | 否 | 否 | — | — |
| 111 | `icu_plan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 112 | `trachea_extubation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 113 | `unplanned_endotra_intubat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 114 | `anes_in24_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 115 | `anes_in24_cardiacarrest_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 116 | `anes_crit_allergy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 117 | `crit_allergy_epinephrine_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 118 | `vc_complication_over72_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 119 | `cvp_complication_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 120 | `ei_hoarseness_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 121 | `anes_new_coma_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 122 | `anes_surg_cancel_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 123 | `surg_prepare_pat_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 124 | `substitute_anes_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 125 | `req_substitute_anes_by_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 126 | `anesthetic_room_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 127 | `mini_invasive_surgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 128 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 129 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 130 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 131 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 132 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 133 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 134 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 135 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 136 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 137 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 138 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 139 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 140 | `pro_anti_1st_admin_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 抗生素使用时间 |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；140 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
