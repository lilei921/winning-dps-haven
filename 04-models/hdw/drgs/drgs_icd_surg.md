# drgs_icd_surg

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `drgs_icd_surg` |
| 对象类型 | TABLE |
| 表注释 | DRGS首页手术及操作分类列表 |
| 字段数 | 212 |
| 主键 | `drgs_icd_operation_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `drgs_icd_operation_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `drgs_icd_operation_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `mahp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 5 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 7 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 8 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `primary_operation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `primary_operation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 11 | `primary_operation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `primary_tcm_operation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 13 | `primary_tcm_operation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 14 | `primary_tcm_operation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `operation_count` | smallint | — | — | — | 否 | 否 | — | — |
| 16 | `operation_performed_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 17 | `operation_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 18 | `operation_end_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 19 | `operation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `operation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 21 | `operation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `doctor_operation_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `surg_level_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `surg_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `surg_level_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `operation_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `operation_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `operation_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `operation_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `operation_category_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `operation_category_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `surgeon_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `surgeon_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `surgeon_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `first_assistant_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `first_assistant_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `first_assistant_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `second_assistant_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `second_assistant_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `second_assistant_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `surg_site_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `surg_site_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `surg_site_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 44 | `incision_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `incision_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `incision_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `incision_position_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `incision_position_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `incision_position_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `healing_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `healing_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `healing_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `incision_position_healing_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `incision_position_healing_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `incision_position_healing_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `operation_scheduled_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 57 | `operation_scheduled_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `operation_scheduled_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 59 | `anes_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 60 | `anes_mode_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 61 | `anes_mode_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 62 | `anes_mode_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `anes_doct_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `anes_doct_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `anes_doct_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `anes_asa_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 67 | `anes_asa_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 68 | `anes_asa_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 69 | `oper_risk_nnis_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `oper_risk_nnis_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 71 | `oper_risk_nnis_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 72 | `have_dsa_radiography_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `have_dsa_radiography_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 74 | `have_dsa_radiography_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `incision_infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `incision_infected_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 77 | `incision_infected_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `oper_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `oper_cmpl_flag_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 80 | `oper_cmpl_flag_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `oper_cmpl_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `oper_cmpl_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 83 | `oper_cmpl_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 84 | `anes_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `anes_cmpl_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 86 | `anes_cmpl_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 87 | `anes_cmpl_name_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 88 | `pre_oper_antibiotic_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `pre_oper_antibiotic_used_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 90 | `pre_oper_antibiotic_used_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `pre_oper_antibiotic_used_time` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 92 | `operclean_antibiotic_used_days` | smallint | — | — | — | 否 | 否 | — | — |
| 93 | `unexpected_reoperation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `unexpected_reoperation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 95 | `unexpected_reoperation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `surgical_objects_left_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `surgical_objects_left_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 98 | `surgical_objects_left_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `post_oper_bleeding_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 100 | `post_oper_bleeding_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 101 | `post_oper_bleeding_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `post_oper_wound_disrupt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 103 | `post_oper_wound_disrupt_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 104 | `post_oper_wound_disrupt_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `post_oper_dvt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 106 | `post_oper_dvt_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 107 | `post_oper_dvt_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `post_oper_metab_disorder_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 109 | `post_oper_metab_disorder_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 110 | `post_oper_metab_disorder_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `post_oper_respir_failure_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 112 | `post_oper_respir_failure_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 113 | `post_oper_respir_failure_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 114 | `post_oper_pulmo_embol_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 115 | `post_oper_pulmo_embol_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 116 | `post_oper_pulmo_embol_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 117 | `post_oper_septicemia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 118 | `post_oper_septicemia_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 119 | `post_oper_septicemia_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `post_oper_hip_joint_fract_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 121 | `post_oper_hip_joint_fract_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 122 | `post_oper_hip_joint_fract_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 123 | `emergency_operation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 124 | `emergency_operation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 125 | `emergency_operation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `pre_oper_hosp_days` | integer | — | — | — | 否 | 否 | — | — |
| 127 | `oper_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 128 | `oper_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 129 | `oper_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 130 | `seq_no` | smallint | — | — | — | 否 | 否 | — | — |
| 131 | `mahp_list_uuid` | character varying(36) | 36 | — | — | 否 | 否 | — | — |
| 132 | `doctor_operation_str` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 133 | `days_urgery_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 134 | `days_urgery_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 135 | `days_urgery_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 136 | `mahp_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 137 | `mahp_report_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 138 | `mahp_report_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 139 | `mahp_report_platforms_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 140 | `mahp_report_platforms_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 141 | `mahp_report_platforms_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 142 | `oper_continued_hours` | numeric(8,2) | — | 8 | 2 | 否 | 否 | — | — |
| 143 | `anesthesia_end_time` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 144 | `new_surgical_technology_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 145 | `new_surgical_technology_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 146 | `new_surgical_technology_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 147 | `anesthesia_assistant_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 148 | `anesthesia_assistant_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 149 | `anesthesia_assistant_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 150 | `collateral_operation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 151 | `collateral_operation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 152 | `collateral_operation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 153 | `surgical_category_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 154 | `surgical_category_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 155 | `surgical_category_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 156 | `intraoperative_check_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 157 | `intraoperative_check_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 158 | `intraoperative_check_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 159 | `surgery_infection_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 160 | `surgery_infection_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 161 | `surgery_infection_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 162 | `surgery_skin_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 163 | `surgery_skin_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 164 | `surgery_skin_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 165 | `intraoperative_frozen_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 166 | `intraoperative_frozen_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 167 | `intraoperative_frozen_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 168 | `reoperative_plan_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 169 | `reoperative_plan_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 170 | `reoperative_plan_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 171 | `intra_blood_loss_vol` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 172 | `intra_blood_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 173 | `intra_blood_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 174 | `intra_blood_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 175 | `intra_blood_transfusion_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 176 | `intra_blood_transfusion_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 177 | `intra_blood_transfusion_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 178 | `intra_blood_transfusion_vol` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 179 | `antibiotics_during_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 180 | `antibiotics_during_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 181 | `antibiotics_during_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 182 | `antibiotics_during_oper_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 183 | `antibiotics_during_oper_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 184 | `antibiotics_during_oper_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 185 | `surgical_complication_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 186 | `surgical_complication_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 187 | `surgical_complication_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 188 | `anaesthesia_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 189 | `anaesthesia_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 190 | `anaesthesia_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 191 | `pre_drugs_categories_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 192 | `pre_drugs_categories_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 193 | `pre_drugs_categories_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 194 | `drug_after_combination_op_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 195 | `drug_after_combination_op_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 196 | `drug_after_combination_op_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 197 | `op_after_dose_date` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 198 | `surgical_address_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 199 | `surgical_address_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 200 | `surgical_address_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 201 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 202 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 203 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 204 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 205 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 206 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 207 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 208 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 209 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 210 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 211 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 212 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；212 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
