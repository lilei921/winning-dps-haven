# mahp_treatment

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_treatment` |
| 对象类型 | TABLE |
| 表注释 | 首页治疗信息 |
| 字段数 | 120 |
| 主键 | `mahp_id`、`hospital_soid`、`sys_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `mahp_id` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 2 | `mahp_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 3 | `person_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 4 | `inpatient_count` | integer | — | — | — | 否 | 否 | — | — |
| 5 | `encounter_id` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 6 | `imrn` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 7 | `clinical_pathway_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `clinical_pathway_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `clinical_pathway_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `clinical_pathway_cmpl_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `clinical_pathway_cmpl_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `clinical_pathway_cmpl_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `quit_clinical_pathway_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `cli_pathway_mutation_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 15 | `cli_pathway_mutation_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `cli_pathway_mutation_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `cli_pathway_mutation_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 18 | `single_disease_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 19 | `single_disease_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 20 | `single_disease_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `tcm_clinical_pathway_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 22 | `tcm_clinical_pathway_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 23 | `tcm_clinical_pathway_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `tcm_product_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 25 | `tcm_product_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 26 | `tcm_product_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `use_tcm_treat_equip_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 28 | `use_tcm_treat_equip_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 29 | `use_tcm_treat_equip_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `use_tcm_treat_tech_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 31 | `use_tcm_treat_tech_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 32 | `use_tcm_treat_tech_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `tcm_diff_treat_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 34 | `tcm_diff_treat_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 35 | `tcm_diff_treat_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 36 | `ventil_used_days` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 37 | `ventil_used_hours` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 38 | `icu_hours` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 39 | `op1_inci_antibiotic_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `op1_inci_antibiotic_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `op1_inci_antibiotic_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `op1_inci_antibiotic_hours` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 43 | `op1_inci_antibiotic_comb_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 44 | `op1_inci_antibiotic_comb_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 45 | `op1_inci_antibiotic_comb_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `op1_inci_antibiotic_ddd` | numeric(10,2) | — | 10 | 2 | 否 | 否 | — | — |
| 47 | `consult_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 48 | `consult_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 49 | `consult_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 50 | `in_hosp_consult_count` | smallint | — | — | — | 否 | 否 | — | — |
| 51 | `out_hosp_consult_count` | smallint | — | — | — | 否 | 否 | — | — |
| 52 | `other_consult` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 53 | `followup_visit_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 54 | `followup_visit_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 55 | `followup_visit_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 56 | `followup_visit_weeks` | smallint | — | — | — | 否 | 否 | — | — |
| 57 | `followup_visit_months` | smallint | — | — | — | 否 | 否 | — | — |
| 58 | `followup_visit_years` | smallint | — | — | — | 否 | 否 | — | — |
| 59 | `followup_visit_due_time` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `emergency_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `emergency_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 62 | `emergency_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `emergency_method_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 64 | `emergency_method_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `emergency_method_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `emergency_count` | smallint | — | — | — | 否 | 否 | — | — |
| 67 | `emergency_count_success` | smallint | — | — | — | 否 | 否 | — | — |
| 68 | `coma_days_before_adm` | smallint | — | — | — | 否 | 否 | — | — |
| 69 | `coma_hrs_before_adm` | smallint | — | — | — | 否 | 否 | — | — |
| 70 | `coma_mins_before_adm` | smallint | — | — | — | 否 | 否 | — | — |
| 71 | `coma_days_after_adm` | smallint | — | — | — | 否 | 否 | — | — |
| 72 | `coma_hrs_after_adm` | smallint | — | — | — | 否 | 否 | — | — |
| 73 | `coma_mins_after_adm` | smallint | — | — | — | 否 | 否 | — | — |
| 74 | `nursing_grade_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 75 | `nursing_grade_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 76 | `nursing_grade_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 77 | `special_care_days` | smallint | — | — | — | 否 | 否 | — | — |
| 78 | `premium_care_days` | smallint | — | — | — | 否 | 否 | — | — |
| 79 | `premium_care_hours` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 80 | `first_grade_care_days` | smallint | — | — | — | 否 | 否 | — | — |
| 81 | `second_grade_care_days` | smallint | — | — | — | 否 | 否 | — | — |
| 82 | `third_grade_care_days` | smallint | — | — | — | 否 | 否 | — | — |
| 83 | `critical_illness_notice_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `critical_illness_notice_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 85 | `critical_illness_notice_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 86 | `emergency_occurrence_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `emergency_occurrence_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 88 | `emergency_occurrence_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 89 | `intractable_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `intractable_case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 91 | `intractable_case_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 92 | `special_demand_patient_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `special_demand_patient_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 94 | `special_demand_patient_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 95 | `infusion_reaction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 96 | `infusion_reaction_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 97 | `infusion_reaction_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 98 | `transfusion_reaction_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 99 | `transfusion_reaction_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 100 | `transfusion_reaction_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 101 | `erythrocyte` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 102 | `haematoblast` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 103 | `plasm` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 104 | `whole_blood` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 105 | `self_recovery` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 106 | `ricim` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 107 | `cryoprecipitate` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 108 | `transfusion_other` | numeric(12,2) | — | 12 | 2 | 否 | 否 | — | — |
| 109 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 110 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 111 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 112 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 113 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 114 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 115 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 116 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 117 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 118 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 119 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 120 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；120 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
