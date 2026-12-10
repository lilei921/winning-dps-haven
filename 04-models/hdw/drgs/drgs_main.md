# drgs_main

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `drgs_main` |
| 对象类型 | TABLE |
| 表注释 | DRGS首页信息 |
| 字段数 | 245 |
| 主键 | `drgs_main_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `drgs_main_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 3 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 4 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 5 | `encounter_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `encounter_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `encounter_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 8 | `enc_reg_seq_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 9 | `inp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `outp_med_record_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 12 | `identity_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `identity_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 14 | `identity_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 15 | `identity_no` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 16 | `payment_method_no` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 17 | `payment_method_name` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 18 | `admit_count` | integer | — | — | — | 否 | 否 | — | — |
| 19 | `health_card_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `full_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 21 | `gender_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `gender_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `gender_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `birth_date` | date | — | — | — | 否 | 否 | — | — |
| 25 | `age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 26 | `nationality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `nationality_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `nationality_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `less_one_year_age` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 30 | `newborn_weight` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 31 | `newborn_admit_weight` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `birth_city` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `native_address` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 34 | `nation_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `nation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 36 | `nation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 37 | `idcard_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `idcard_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 39 | `idcard_type_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 40 | `idcard_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `professional_title_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `professional_title_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `professional_title_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `marital_status_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `marital_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `marital_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `current_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 48 | `current_telephone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `current_address_zipcode` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 50 | `hukou_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 51 | `hukou_telephone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 52 | `hukou_address_zipcode` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 53 | `company_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `company_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 55 | `company_telephone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `company_zipcode` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 57 | `contact_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 58 | `contact_relationship` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `contact_address` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 60 | `contact_telephone` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 61 | `admitted_path_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 62 | `admitted_path_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 63 | `admitted_path_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `treat_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 65 | `admit_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 66 | `admit_confirm_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 67 | `admitted_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 68 | `admitted_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 69 | `admitted_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 70 | `admitted_area_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 71 | `admitted_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 72 | `admitted_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 73 | `transfer_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `transfer_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `transfer_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `discharge_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 77 | `discharged_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 78 | `discharged_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 79 | `discharged_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `discharged_area_dept_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 81 | `discharged_area_dept_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 82 | `discharged_area_dept_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 83 | `inp_day_count` | integer | — | — | — | 否 | 否 | — | — |
| 84 | `tcm_diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 85 | `tcm_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `tcm_diag_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 87 | `outp_diag_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `outp_diag_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `outp_diag_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 90 | `cli_pthwy` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `homemade_tcm` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `tcm_med_equipment` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `tcm_med_technology` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `bzsh` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `tcm_main_disea_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 96 | `tcm_main_disea_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 97 | `tcm_main_symp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 98 | `tcm_main_symp_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 99 | `tcm_admit_condition_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 100 | `tcm_admit_condition_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `tcm_discharge_condition_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 102 | `tcm_discharge_condition_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `main_diag_disea_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 104 | `main_diag_disea_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 105 | `tumor_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 106 | `tumor_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 107 | `main_diag_treat_result_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 108 | `main_diag_treat_result_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 109 | `admit_condition_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 110 | `admit_condition_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 111 | `injury_psy` | character varying(20) | 20 | — | — | 否 | 否 | — | — |
| 112 | `injury_psn_ex_rsn_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 113 | `injury_psn_ex_rsn_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 114 | `path_diag_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 115 | `path_diag_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 116 | `path_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 117 | `allergy_drug` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 118 | `drug_sens_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 119 | `autopsy_condition` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 120 | `rescue_count` | integer | — | — | — | 否 | 否 | — | — |
| 121 | `rescue_success_count` | integer | — | — | — | 否 | 否 | — | — |
| 122 | `abo_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 123 | `abo_bld_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 124 | `abo_bld_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 125 | `rh_bld_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `rh_bld_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 127 | `rh_bld_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 128 | `bld_adverse_reaction_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 129 | `sstrslt_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 130 | `post_bleed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 131 | `director_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 132 | `director_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 133 | `director_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 134 | `resi_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 135 | `resi_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 136 | `resi_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 137 | `atnd_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 138 | `atnd_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 139 | `atnd_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 140 | `chief_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 141 | `chief_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 142 | `chief_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 143 | `duty_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 144 | `duty_nurse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 145 | `duty_nurse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 146 | `pg_doc_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 147 | `pg_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 148 | `pg_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 149 | `intern_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 150 | `intern_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 151 | `intern_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 152 | `coder_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 153 | `coder_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 154 | `coder_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 155 | `case_qlty_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 156 | `case_qlty_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 157 | `qc_doctor_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 158 | `qc_doc_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 159 | `qc_doc_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 160 | `qc_nurse_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 161 | `qc_nurse_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 162 | `qc_nurse_name` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 163 | `qc_at` | date | — | — | — | 否 | 否 | — | — |
| 164 | `discharge_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 165 | `discharge_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 166 | `recv_org_name1` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 167 | `recv_org_name2` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 168 | `re_in_hosp31_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 169 | `re_in_hosp31_purp` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 170 | `before_hosp_coma_day_count` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 171 | `before_hosp_coma_hour_count` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 172 | `before_hosp_coma_min_count` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 173 | `after_hosp_coma_day_count` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 174 | `after_hosp_coma_hour_count` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 175 | `after_hosp_coma_min_count` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 176 | `inp_total_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 177 | `self_pay_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 178 | `out_of_pocket_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 179 | `other_amount` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 180 | `gen_med_serv_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 181 | `tcm_st_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 182 | `tcm_st_consult_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 183 | `gen_treat_oprt_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 184 | `nurs_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 185 | `other_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 186 | `path_diag_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 187 | `lab_diag_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 188 | `img_diag_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 189 | `cli_diag_item_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 190 | `no_surg_treat_item_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 191 | `cli_phy_treat_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 192 | `surg_treat_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 193 | `surg_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 194 | `anes_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 195 | `rhab_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 196 | `tcm_diag_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 197 | `tcm_treat_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 198 | `tcm_treat_ex_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 199 | `tcm_orthopedic_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 200 | `tcm_acup_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 201 | `tcm_msg_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 202 | `tcm_anrct_treat_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 203 | `tcm_special_treat_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 204 | `tcm_other_treat_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 205 | `tcm_special_pcx_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 206 | `bzss` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 207 | `wstrn_med_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 208 | `antibacteria_med_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 209 | `tcm_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 210 | `tcm_prepj_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 211 | `tcm_herbal_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 212 | `bld_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 213 | `abumin_prod_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 214 | `globulin_prod_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 215 | `coagj_prod_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 216 | `cytokines_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 217 | `dmm_check_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 218 | `dmm_treat_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 219 | `dmm_surg_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 220 | `dmm_other_fee` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 221 | `branch_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 222 | `branch_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 223 | `before_surg_inp_day_count` | numeric(18,2) | — | 18 | 2 | 否 | 否 | — | — |
| 224 | `surg_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 225 | `day_surg_pat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 226 | `re_in_hosp_day_count` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 227 | `drgs_type_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 228 | `drgs_type_name` | character varying(256) | 256 | — | — | 否 | 否 | — | — |
| 229 | `drgs_weight` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 230 | `risk_ass_degree_no` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 231 | `risk_ass_degree_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 232 | `standard_total_cost` | numeric(19,4) | — | 19 | 4 | 否 | 否 | — | — |
| 233 | `standard_day_count` | numeric(5,1) | — | 5 | 1 | 否 | 否 | — | — |
| 234 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 235 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 236 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 237 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 238 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 239 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 240 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 241 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 242 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 243 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 244 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 245 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；245 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
