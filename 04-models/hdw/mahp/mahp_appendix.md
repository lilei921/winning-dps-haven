# mahp_appendix

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_appendix` |
| 对象类型 | TABLE |
| 表注释 | 首页附页 |
| 字段数 | 190 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `acute_disease_record_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 3 | `mdt_record_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 4 | `day_surgery_record_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 5 | `teaching_round_record_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 6 | `special_ward_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 7 | `record_discussed_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `traffic_accident_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 9 | `pathology_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 10 | `surgical_patient_type_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 11 | `surgical_patient_type_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `surgical_patient_type_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `outcome_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 14 | `in_hosp_inform_related_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `woman_status` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 16 | `woman_status_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 17 | `woman_status_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `successful_rescue_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `moderate_burn_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 20 | `in_hosp_transfusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 21 | `in_hosp_infusion_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 22 | `infusion_react_drug_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 23 | `infusion_react_clinical_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 24 | `in_hosp_infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `infected_site_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 26 | `infection_name_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 27 | `oper_relev_infection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `post_oper_infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 29 | `post_oper_infection_name_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 30 | `inva_oper_relev_infection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `neonatus_infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 32 | `neonatus_infected_decease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 33 | `hemodialysis_infection_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `oper_within_3day_in_hosp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 35 | `adm_pri_diag_within_7day_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `disch_pri_diag_out_hosp_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 37 | `unplanned_reoper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 38 | `interval_btw_disch_adm_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 39 | `interval_btw_disch_adm_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 40 | `interval_btw_disch_adm_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 41 | `sf_pp_diag_conform_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `sf_pp_diag_conform_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 43 | `sf_pp_diag_conform_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 44 | `mts_diag_conform_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `mts_diag_conform_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 46 | `mts_diag_conform_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 47 | `iatrog_pneum_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `iatrog_acd_harm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `iatrog_acd_sw_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 50 | `iatrog_acd_lw_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 51 | `in_hosp_fall_bedfall_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `fall_cause_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 53 | `fall_cause_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 54 | `fall_cause_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 55 | `in_hosp_fall_severity_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `in_hosp_fall_severity_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 57 | `in_hosp_fall_severity_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 58 | `in_hosp_re_fall_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 59 | `in_hosp_fall_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 60 | `in_hosp_bedfall_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `reentry_reoper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 62 | `round_oper_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 63 | `po_oper_sdeath_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `re_oper_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 65 | `re_soper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 66 | `pci_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `cagb_oper_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `hemo_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 69 | `diff_dise_re_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 70 | `unplanned_readm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `wrong_medication_decease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `press_sore_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `press_sore_time_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 74 | `press_sore_time_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 75 | `press_sore_time_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 76 | `press_sore_stages_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `press_sore_stages_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 78 | `press_sore_stages_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 79 | `infectious_disease_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 80 | `infectious_disease_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 81 | `infectious_disease_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 82 | `infectious_disease_report_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `artif_airway_esc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `qc_intro_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `invalid_qc_rea_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `invalid_qc_rea_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 87 | `invalid_qc_rea_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 88 | `manage_drgs_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `manage_drgs_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 90 | `manage_drgs_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 91 | `in_hosp_viability_score` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 92 | `out_hosp_viability_score` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 93 | `no_use_drug_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `tcm_accurate_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `use_cpd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `bcsi_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `out_hosp_dunv` | numeric(20,3) | — | 20 | 3 | 否 | 否 | — | — |
| 98 | `phy_cons_use_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `phy_cons_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 100 | `phy_cons_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 101 | `phy_cons_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 102 | `phy_cons_tools_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 103 | `phy_cons_tools_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 104 | `phy_cons_tools_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 105 | `phy_cons_rea_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 106 | `phy_cons_rea_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 107 | `phy_cons_rea_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 108 | `antibiotic_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 109 | `antibiotic_used_aims_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 110 | `antibiotic_used_aims_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 111 | `antibiotic_used_aims_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 112 | `antibiotic_used_schema_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 113 | `antibiotic_used_schema_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 114 | `antibiotic_used_schema_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `antibiotic_used_days` | smallint | — | — | — | 否 | 否 | — | — |
| 116 | `antibacterial_etiol_exam_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 117 | `asop_used_antibacterial_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 118 | `asop_used_antibacterial_days` | smallint | — | — | — | 否 | 否 | — | — |
| 119 | `antibacterial_used_kind_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `antibacterial_used_kind_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 121 | `antibacterial_used_kind_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 122 | `prev_antibacterial_used_days` | smallint | — | — | — | 否 | 否 | — | — |
| 123 | `antibacterial_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 124 | `antibacterial_drug_duration` | smallint | — | — | — | 否 | 否 | — | — |
| 125 | `antibacterial_drug_joint_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 126 | `antibacterial_drug_joint_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 127 | `antibacterial_drug_joint_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 128 | `antibacterial_drug_joint_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 129 | `antibacterial_name1` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 130 | `antibacterial_name2` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 131 | `antibacterial_name3` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 132 | `antibacterial_name4` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 133 | `antibacterial_name5` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 134 | `antibacterial_name6` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 135 | `before_asop_dose_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 136 | `before_hipr_dose_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 137 | `pre_hyst_dose_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 138 | `main_drug_selected_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 139 | `clinical_pathway_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 140 | `clinical_pathway_manage_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 141 | `clinical_pathway_manage_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 142 | `clinical_pathway_manage_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 143 | `clinical_pathway_dise_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 144 | `quit_clin_pthwy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 145 | `clin_pthwy_vart_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 146 | `clin_pthwy_vart_rea_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 147 | `icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 148 | `tr_in_icu_cond_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 149 | `tr_in_icu_cond_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 150 | `tr_in_icu_cond_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 151 | `unplan_re_icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 152 | `re_icu_interval_day_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 153 | `re_icu_interval_day_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 154 | `re_icu_interval_day_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 155 | `icu_days` | smallint | — | — | — | 否 | 否 | — | — |
| 156 | `tr_in_icu_death_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 157 | `cvc_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 158 | `cvc_used_infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 159 | `cvc_used_days` | smallint | — | — | — | 否 | 否 | — | — |
| 160 | `bm_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 161 | `bm_used_infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 162 | `bm_used_lungs_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 163 | `bm_used_rbh_days` | smallint | — | — | — | 否 | 否 | — | — |
| 164 | `cath_used_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 165 | `cath_used_infected_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 166 | `cath_used_days` | smallint | — | — | — | 否 | 否 | — | — |
| 167 | `tr_out_icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 168 | `re_icu_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 169 | `re_icu_used_cvc_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 170 | `re_icu_used_cvc_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 171 | `re_icu_used_bm_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 172 | `re_icu_used_bm_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 173 | `re_icu_used_cath_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 174 | `re_icu_use_cat_infect_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 175 | `in_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 176 | `in_method_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 177 | `out_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 178 | `out_method_desc` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 179 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 180 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 181 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 182 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 183 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 184 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 185 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 186 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 187 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 188 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 189 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 190 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；190 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
