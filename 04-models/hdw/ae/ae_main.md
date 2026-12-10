# ae_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `ae_main` |
| 对象类型 | TABLE |
| 表注释 | 不良事件主表 |
| 字段数 | 249 |
| 主键 | `adverse_event_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `adverse_event_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `adverse_event_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `reject_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 4 | `first_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `first_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 6 | `event_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 7 | `event_level1_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 8 | `rpt_by_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 9 | `rpt_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `rpt_by_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 11 | `rpt_by_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `rpt_by_ward_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 13 | `rpt_by_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `rpt_by_position_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 15 | `rpt_by_position_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `rpt_by_title_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 17 | `rpt_by_title_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `rpt_by_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `party_by_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `anonymous_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `event_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `event_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 23 | `event_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `event_ward_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 25 | `event_ward_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 26 | `event_ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `party_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 28 | `party_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `party_by_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `party_by_dept_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `party_by_ward_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 32 | `party_by_ward_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 33 | `party_by_position_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 34 | `party_by_position_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `party_by_title_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 36 | `party_by_title_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `party_by_title_year` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 38 | `party_by_identity` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `party_by_service_year` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 40 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `biz_role_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `biz_role_full_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 43 | `biz_role_age` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `biz_role_birth_date` | date | — | — | — | 否 | 否 | — | — |
| 45 | `biz_role_gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `biz_role_gender_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 47 | `biz_role_weight` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 48 | `biz_role_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 49 | `biz_role_phone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 52 | `encounter_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `encounter_type_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 54 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `med_record_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `inp_med_record_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `outp_med_record_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 58 | `diag_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 59 | `pat_disea_condition` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 60 | `pat_disea_condition_other_desc` | character varying(2000) | 2000 | — | — | 否 | 否 | — | — |
| 61 | `adverse_event_level_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 62 | `head_nurse_event_level_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 63 | `event_possible_reason` | text | — | — | — | 否 | 否 | — | — |
| 64 | `event_process_desc` | text | — | — | — | 否 | 否 | — | — |
| 65 | `event_possible_reason_analysis` | text | — | — | — | 否 | 否 | — | — |
| 66 | `event_early_stage_condition` | text | — | — | — | 否 | 否 | — | — |
| 67 | `event_severity_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 68 | `event_assess` | text | — | — | — | 否 | 否 | — | — |
| 69 | `event_improvement` | text | — | — | — | 否 | 否 | — | — |
| 70 | `event_other_comment` | text | — | — | — | 否 | 否 | — | — |
| 71 | `schedule_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `event_level2_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 73 | `dept_advice` | text | — | — | — | 否 | 否 | — | — |
| 74 | `head_nurse_advice` | text | — | — | — | 否 | 否 | — | — |
| 75 | `event_subject` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 76 | `function_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 77 | `function_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `other_worker` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 79 | `other_worker_advice` | text | — | — | — | 否 | 否 | — | — |
| 80 | `find_by` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `find_by_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `find_by_dept_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 83 | `find_by_dept_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 84 | `find_by_ward_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 85 | `find_by_ward_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 86 | `find_by_position_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 87 | `find_by_position_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 88 | `find_by_title_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 89 | `find_by_title_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 90 | `find_by_title_year` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 91 | `find_by_identity` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `find_by_service_year` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 93 | `nursing_level_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 94 | `bfr_event_pat_status_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 95 | `bfr_event_pat_self_status_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `adverse_event_predict_level` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 97 | `aft_event_pat_consequence` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 98 | `aft_event_pat_inj_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 99 | `find_by_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 100 | `party_by_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 101 | `party_by_nursing_level_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 102 | `pat_disea_condition_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 103 | `event_at_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 104 | `rpt_by_service_year` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 105 | `rpt_by_title_year` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 106 | `qualify_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 107 | `unqualify_reason` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 108 | `date_type` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 109 | `find_by_phone` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 110 | `find_by_nurse_level_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 111 | `pat_nation_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 112 | `proactive_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 113 | `event_admin` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 114 | `transfer_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 115 | `event_handle` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 116 | `event_place` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 117 | `event_other_desc` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 118 | `bed_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 119 | `rpt_by_age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 120 | `find_by_age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 121 | `find_by_edu` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 122 | `pat_admit_at` | character varying(24) | 24 | — | — | 否 | 否 | — | — |
| 123 | `pat_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 124 | `bfr_event_24_med` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 125 | `bfr_event_24_med_comment` | text | — | — | — | 否 | 否 | — | — |
| 126 | `aft_event_diag_and_pat_status` | text | — | — | — | 否 | 否 | — | — |
| 127 | `other_affect_person` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 128 | `quick_rpt_reason` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 129 | `quick_rpt_reason_comment` | text | — | — | — | 否 | 否 | — | — |
| 130 | `pat_bld_pressure` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 131 | `pat_heart_rate` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 132 | `pat_breath_rate` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 133 | `pat_self_care_score` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 134 | `mistake_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 135 | `inj_degree` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 136 | `nursing_worker_activity` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 137 | `nurse_activity` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 138 | `nurse_activity_comment` | text | — | — | — | 否 | 否 | — | — |
| 139 | `nursing_worker_leave_reason` | text | — | — | — | 否 | 否 | — | — |
| 140 | `nursing_worker_leave_at` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 141 | `imdt_notice_person` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 142 | `imdt_notice_doc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 143 | `pat_relationship` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 144 | `pat_relationship_comment` | text | — | — | — | 否 | 否 | — | — |
| 145 | `imdt_handle` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 146 | `imdt_handle_advice` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 147 | `bonus_deduction_desc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 148 | `pat_self_care` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 149 | `pat_edu` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 150 | `factor_pat` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 151 | `factor_policy` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 152 | `factor_nursing` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 153 | `factor_other` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 154 | `sp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 155 | `sp_comment` | text | — | — | — | 否 | 否 | — | — |
| 156 | `event_type_comment` | text | — | — | — | 否 | 否 | — | — |
| 157 | `rpt_gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 158 | `rpt_gender_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 159 | `event_level1_def` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 160 | `event_level2_def` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 161 | `event_level3_def` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 162 | `event_level4_def` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 163 | `chief_complaint` | text | — | — | — | 否 | 否 | — | — |
| 164 | `rpt_by_service_dept_year` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 165 | `rpt_by_train_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 166 | `worker_count` | smallint | — | — | — | 否 | 否 | — | — |
| 167 | `pat_count` | smallint | — | — | — | 否 | 否 | — | — |
| 168 | `level1_nursing_pat_count` | smallint | — | — | — | 否 | 否 | — | — |
| 169 | `premium_care_pat_count` | smallint | — | — | — | 否 | 否 | — | — |
| 170 | `surg_pat_count` | smallint | — | — | — | 否 | 否 | — | — |
| 171 | `pat_disea_type` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 172 | `pat_body_temp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 173 | `brf_event_pat_mc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 174 | `brf_event_pat_mc_comment` | text | — | — | — | 否 | 否 | — | — |
| 175 | `brf_event_pat_sport` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 176 | `brf_event_pat_disabled` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 177 | `brf_event_pat_comment` | text | — | — | — | 否 | 否 | — | — |
| 178 | `inj_degree_comment` | text | — | — | — | 否 | 否 | — | — |
| 179 | `aft_event_pat_bld_pressure` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 180 | `aft_event_pat_heart_rate` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 181 | `aft_event_pat_breath_rate` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 182 | `aft_event_pat_body_temp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 183 | `aft_event_pat_mc` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 184 | `aft_event_pat_mc_comment` | text | — | — | — | 否 | 否 | — | — |
| 185 | `aft_event_pat_sport` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 186 | `aft_event_pat_disabled` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 187 | `aft_event_pat_comment` | text | — | — | — | 否 | 否 | — | — |
| 188 | `aft_event_inj_degree` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 189 | `aft_event_inj_degree_comment` | text | — | — | — | 否 | 否 | — | — |
| 190 | `aft_event_sp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 191 | `aft_event_sp_comment` | text | — | — | — | 否 | 否 | — | — |
| 192 | `expect_treat_effect` | text | — | — | — | 否 | 否 | — | — |
| 193 | `notice_family_flag` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 194 | `notice_family_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 195 | `notice_family_fail_reason` | text | — | — | — | 否 | 否 | — | — |
| 196 | `on_call_nurse` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 197 | `factor_environment` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 198 | `factor_technology` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 199 | `factor_device` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 200 | `dept_similar_event_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 201 | `current_year_event_count` | smallint | — | — | — | 否 | 否 | — | — |
| 202 | `party_by_proactive_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 203 | `dept_criticism_and_edu` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 204 | `dept_bp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 205 | `dept_bp_amount` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 206 | `pat_transfer_record` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 207 | `dept_proactive_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 208 | `nursing_dept_bp` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 209 | `nursing_dept_bp_amount` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 210 | `nursing_dept_discuss_empl` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 211 | `nursing_dept_tracking` | text | — | — | — | 否 | 否 | — | — |
| 212 | `head_nurse_fill_desc` | text | — | — | — | 否 | 否 | — | — |
| 213 | `comment` | text | — | — | — | 否 | 否 | — | — |
| 214 | `exam_name` | text | — | — | — | 否 | 否 | — | — |
| 215 | `drug_name` | text | — | — | — | 否 | 否 | — | — |
| 216 | `tracking_improvement` | text | — | — | — | 否 | 否 | — | — |
| 217 | `aft_event_pat_desc` | text | — | — | — | 否 | 否 | — | — |
| 218 | `factor_pat_comment` | text | — | — | — | 否 | 否 | — | — |
| 219 | `factor_policy_comment` | text | — | — | — | 否 | 否 | — | — |
| 220 | `factor_nursing_comment` | text | — | — | — | 否 | 否 | — | — |
| 221 | `factor_environment_comment` | text | — | — | — | 否 | 否 | — | — |
| 222 | `factor_technology_comment` | text | — | — | — | 否 | 否 | — | — |
| 223 | `factor_device_comment` | text | — | — | — | 否 | 否 | — | — |
| 224 | `event_level2_type_comment` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 225 | `ward_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 226 | `event_main_appearance` | text | — | — | — | 否 | 否 | — | — |
| 227 | `notice_doc_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 228 | `doc_visit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 229 | `pat_occupation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 230 | `pat_occupation_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 231 | `nursing_dept_discuss_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 232 | `brf_event_pat_status_comment` | text | — | — | — | 否 | 否 | — | — |
| 233 | `bre_event_self_status_comment` | text | — | — | — | 否 | 否 | — | — |
| 234 | `aft_event_pat_inj_comment` | text | — | — | — | 否 | 否 | — | — |
| 235 | `rpt_by_email` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 236 | `pat_med_type` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 237 | `addition_rpt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 238 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 239 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 240 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 241 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 242 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 243 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 244 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 245 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 246 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 247 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 248 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 249 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；249 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
