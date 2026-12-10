# mahp_qc

> 核实状态：由 hdw-163 MCP 直读 Greenplum `pg_catalog` 生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键/唯一约束与分区属性。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | HDW |
| 数据库 | `HOSPITAL_HDW_GA2604` |
| 数据库类型 | Greenplum（PostgreSQL） |
| Schema | `public` |
| 表名 | `mahp_qc` |
| 对象类型 | TABLE |
| 表注释 | 首页质量管理信息 |
| 字段数 | 131 |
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
| 7 | `readm_plan_within_month_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 8 | `readm_plan_within_month_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 9 | `readm_plan_within_month_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 10 | `diagnosed_within_3day_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 11 | `diagnosed_within_3day_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 12 | `diagnosed_within_3day_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 13 | `readmission_reason` | character varying(128) | 128 | — | — | 否 | 否 | — | — |
| 14 | `inpat_outpat_diag_acc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 15 | `inpat_outpat_diag_acc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 16 | `inpat_outpat_diag_acc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 17 | `adm_dischg_diag_acc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 18 | `adm_dischg_diag_acc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 19 | `adm_dischg_diag_acc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 20 | `preop_postop_diag_acc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 21 | `preop_postop_diag_acc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 22 | `preop_postop_diag_acc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 23 | `radia_patho_diag_acc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 24 | `radia_patho_diag_acc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 25 | `radia_patho_diag_acc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 26 | `tcm_cli_dischg_diag_acc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 27 | `tcm_cli_dischg_diag_acc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 28 | `tcm_cli_dischg_diag_acc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 29 | `tcm_adm_dischg_diag_acc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 30 | `tcm_adm_dischg_diag_acc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 31 | `tcm_adm_dischg_diag_acc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 32 | `cli_patho_diag_acc_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 33 | `cli_patho_diag_acc_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 34 | `cli_patho_diag_acc_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 35 | `same_disease_readmission_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 36 | `same_disease_readmission_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 37 | `same_disease_readmission_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 38 | `hosp_infection_count` | smallint | — | — | — | 否 | 否 | — | — |
| 39 | `death_in_anes_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 40 | `death_in_anes_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 41 | `death_in_anes_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 42 | `autopsy_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 43 | `autopsy_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 44 | `autopsy_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 45 | `ma_quality_code` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 46 | `ma_quality_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 47 | `ma_quality_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 48 | `surgical_first_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 49 | `surgical_first_case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 50 | `surgical_first_case_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 51 | `treat_first_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 52 | `treat_first_case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 53 | `treat_first_case_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 54 | `exam_first_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 55 | `exam_first_case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 56 | `exam_first_case_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 57 | `diagnosis_first_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 58 | `diagnosis_first_case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 59 | `diagnosis_first_case_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 60 | `educational_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 61 | `educational_case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 62 | `educational_case_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 63 | `scientific_case_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 64 | `scientific_case_no` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 65 | `scientific_case_name` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 66 | `completion_chk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 67 | `completion_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 68 | `required_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 69 | `required_pass_qty` | numeric(9,2) | — | 9 | 2 | 否 | 否 | — | — |
| 70 | `main_dx_chk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 71 | `main_dx_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 72 | `main_dx_icd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 73 | `other_dx_chk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 74 | `other_dx_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 75 | `other_dx_icd_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 76 | `surg_oprt_chk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 77 | `surg_oprt_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 78 | `surg_oprt_icd_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 79 | `cost_info_chk_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 80 | `cost_info_pass_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 81 | `qc_excellent_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 82 | `mahp_qc_mer_tl_01_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 83 | `mahp_qc_mer_tl_02_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 84 | `mahp_qc_mer_tl_02_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 85 | `mahp_qc_mer_tl_03_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 86 | `mahp_qc_mer_tl_04_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 87 | `mahp_qc_mer_me_01_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 88 | `mahp_qc_mer_me_01_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 89 | `mahp_qc_mer_me_02_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 90 | `mahp_qc_mer_me_02_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 91 | `mahp_qc_mer_me_03_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 92 | `mahp_qc_mer_me_03_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 93 | `mahp_qc_mer_dt_01_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 94 | `mahp_qc_mer_dt_01_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 95 | `mahp_qc_mer_dt_02_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 96 | `mahp_qc_mer_dt_02_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 97 | `mahp_qc_mer_dt_03_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 98 | `mahp_qc_mer_dt_03_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 99 | `mahp_qc_mer_dt_04_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 100 | `mahp_qc_mer_dt_05_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 101 | `mahp_qc_mer_dt_05_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 102 | `mahp_qc_mer_dt_06_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 103 | `mahp_qc_mer_dt_06_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 104 | `mahp_qc_mer_dt_07_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 105 | `mahp_qc_mer_dt_08_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 106 | `mahp_qc_mer_dt_08_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 107 | `mahp_qc_mer_tq_01_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 108 | `mahp_qc_mer_tq_01_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 109 | `mahp_qc_mer_tq_02_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 110 | `mahp_qc_mer_tq_03_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 111 | `mahp_qc_mer_tq_04_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 112 | `mahp_qc_mer_tq_05_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 113 | `mahp_qc_mer_tq_06_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 114 | `mahp_qc_mer_tq_07_00` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 115 | `mahp_qc_mer_tq_08_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 116 | `mahp_qc_mer_tq_08_02` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 117 | `mahp_qc_mer_tq_09_00` | character varying(16) | 16 | — | — | 否 | 否 | — | — |
| 118 | `mahp_qc_mer_tq_09_01` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 119 | `upload_flag` | character varying(8) | 8 | — | — | 否 | 否 | — | — |
| 120 | `hospital_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 121 | `sys_soid` | character varying(64) | 64 | — | — | 是 | 是 | — | — |
| 122 | `is_del` | smallint | — | — | — | 否 | 否 | — | — |
| 123 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 124 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | clock_timestamp() | — |
| 125 | `hosp_scope_soid` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 126 | `sys_data_source` | character varying(32) | 32 | — | — | 否 | 否 | — | — |
| 127 | `is_sync` | character varying(8) | 8 | — | — | 否 | 否 | '0'::character varying | — |
| 128 | `local_created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 129 | `local_modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | — |
| 130 | `source_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |
| 131 | `local_table_created_at` | character varying(64) | 64 | — | — | 否 | 否 | — | — |

## 来源与核实

- 来源：hdw-163 MCP（DBX）直读数据库 catalog，库 `HOSPITAL_HDW_GA2604` / schema `public`。
- 查询时间：2026-12-10；131 列。
- 未核实项：业务语义、外键/唯一约束、分区与物理存储属性。
