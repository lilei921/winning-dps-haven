# dws_inp_discharged_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_discharged_d` |
| 对象类型 | TABLE |
| 表注释 | 住院出院业务表 |
| 字段数 | 145 |
| 主键 | `sys_soid`, `encounter_id`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 是 | — | HOSPITAL_KEY；ODR60既有字段，按数据库实表结构 |
| 2 | `hospital_no` | character varying | 32 | — | — | 否 | 否 | — | HOSPITAL_NO；ODR60既有字段，按数据库实表结构 |
| 3 | `med_insti_no` | character varying | 64 | — | — | 否 | 否 | — | MED_INSTI_NO；ODR60既有字段，按数据库实表结构 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL_TIME；ODR60既有字段，按数据库实表结构 |
| 5 | `inpat_discharge_id` | character varying | 64 | — | — | 否 | 否 | — | INPAT_DISCHARGE_ID；ODR60既有字段，按数据库实表结构 |
| 6 | `encounter_id` | character varying | 128 | — | — | 是 | 是 | — | ENCOUNTER_ID；ODR60既有字段，按数据库实表结构 |
| 7 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | PERSON_ID；ODR60既有字段，按数据库实表结构 |
| 8 | `discharge_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGE_TYPE_KEY；ODR60既有字段，按数据库实表结构 |
| 9 | `discharge_type_no` | character varying | 64 | — | — | 否 | 否 | — | DISCHARGE_TYPE_NO；ODR60既有字段，按数据库实表结构 |
| 10 | `discharge_type_name` | character varying | 64 | — | — | 否 | 否 | — | DISCHARGE_TYPE_NAME；ODR60既有字段，按数据库实表结构 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGE_OUTCOME_KEY；ODR60既有字段，按数据库实表结构 |
| 12 | `discharge_outcome_no` | character varying | 64 | — | — | 否 | 否 | — | DISCHARGE_OUTCOME_NO；ODR60既有字段，按数据库实表结构 |
| 13 | `discharge_outcome_name` | character varying | 64 | — | — | 否 | 否 | — | DISCHARGE_OUTCOME_NAME；ODR60既有字段，按数据库实表结构 |
| 14 | `discharge_recall_way_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGE_RECALL_WAY_KEY；ODR60既有字段，按数据库实表结构 |
| 15 | `discharge_recall_way_no` | character varying | 64 | — | — | 否 | 否 | — | DISCHARGE_RECALL_WAY_NO；ODR60既有字段，按数据库实表结构 |
| 16 | `discharge_recall_way_name` | character varying | 64 | — | — | 否 | 否 | — | DISCHARGE_RECALL_WAY_NAME；ODR60既有字段，按数据库实表结构 |
| 17 | `operated_key` | numeric | — | 19 | 0 | 否 | 否 | — | OPERATED_KEY；ODR60既有字段，按数据库实表结构 |
| 18 | `operated_no` | character varying | 64 | — | — | 否 | 否 | — | OPERATED_NO；ODR60既有字段，按数据库实表结构 |
| 19 | `operated_name` | character varying | 64 | — | — | 否 | 否 | — | OPERATED_NAME；ODR60既有字段，按数据库实表结构 |
| 20 | `operated_at` | timestamp without time zone | — | — | — | 否 | 否 | — | OPERATED_AT；ODR60既有字段，按数据库实表结构 |
| 21 | `actual_inpat_days` | numeric | — | 19 | 0 | 否 | 否 | — | ACTUAL_INPAT_DAYS；ODR60既有字段，按数据库实表结构 |
| 22 | `admitted_at` | timestamp without time zone | — | — | — | 否 | 否 | — | ADMITTED_AT；ODR60既有字段，按数据库实表结构 |
| 23 | `admitted_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | ADMITTED_DEPT_KEY；ODR60既有字段，按数据库实表结构 |
| 24 | `admitted_dept_no` | character varying | 32 | — | — | 否 | 否 | — | ADMITTED_DEPT_NO；ODR60既有字段，按数据库实表结构 |
| 25 | `admitted_dept_name` | character varying | 64 | — | — | 否 | 否 | — | ADMITTED_DEPT_NAME；ODR60既有字段，按数据库实表结构 |
| 26 | `admitted_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | ADMITTED_WARD_KEY；ODR60既有字段，按数据库实表结构 |
| 27 | `admitted_ward_no` | character varying | 32 | — | — | 否 | 否 | — | ADMITTED_WARD_NO；ODR60既有字段，按数据库实表结构 |
| 28 | `admitted_ward_name` | character varying | 64 | — | — | 否 | 否 | — | ADMITTED_WARD_NAME；ODR60既有字段，按数据库实表结构 |
| 29 | `admitted_room_no` | character varying | 32 | — | — | 否 | 否 | — | ADMITTED_ROOM_NO；ODR60既有字段，按数据库实表结构 |
| 30 | `admitted_bed_no` | character varying | 32 | — | — | 否 | 否 | — | ADMITTED_BED_NO；ODR60既有字段，按数据库实表结构 |
| 31 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | DISCHARGED_AT；ODR60既有字段，按数据库实表结构 |
| 32 | `discharged_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGED_DEPT_KEY；ODR60既有字段，按数据库实表结构 |
| 33 | `discharged_dept_no` | character varying | 32 | — | — | 否 | 否 | — | DISCHARGED_DEPT_NO；ODR60既有字段，按数据库实表结构 |
| 34 | `discharged_dept_name` | character varying | 256 | — | — | 否 | 否 | — | DISCHARGED_DEPT_NAME；ODR60既有字段，按数据库实表结构 |
| 35 | `discharged_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGED_WARD_KEY；ODR60既有字段，按数据库实表结构 |
| 36 | `discharged_ward_no` | character varying | 32 | — | — | 否 | 否 | — | DISCHARGED_WARD_NO；ODR60既有字段，按数据库实表结构 |
| 37 | `discharged_ward_name` | character varying | 256 | — | — | 否 | 否 | — | DISCHARGED_WARD_NAME；ODR60既有字段，按数据库实表结构 |
| 38 | `discharged_room_no` | character varying | 32 | — | — | 否 | 否 | — | DISCHARGED_ROOM_NO；ODR60既有字段，按数据库实表结构 |
| 39 | `medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | MEDICAL_GROUP_KEY；ODR60既有字段，按数据库实表结构 |
| 40 | `medical_group_no` | character varying | 64 | — | — | 否 | 否 | — | MEDICAL_GROUP_NO；ODR60既有字段，按数据库实表结构 |
| 41 | `medical_group_name` | character varying | 64 | — | — | 否 | 否 | — | MEDICAL_GROUP_NAME；ODR60既有字段，按数据库实表结构 |
| 42 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | DOCTOR_KEY；ODR60既有字段，按数据库实表结构 |
| 43 | `doctor_no` | character varying | 32 | — | — | 否 | 否 | — | DOCTOR_NO；ODR60既有字段，按数据库实表结构 |
| 44 | `doctor_name` | character varying | 64 | — | — | 否 | 否 | — | DOCTOR_NAME；ODR60既有字段，按数据库实表结构 |
| 45 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | MEDINSUR_CATEGORY_KEY；ODR60既有字段，按数据库实表结构 |
| 46 | `medinsur_category_no` | character varying | 64 | — | — | 否 | 否 | — | MEDINSUR_CATEGORY_NO；ODR60既有字段，按数据库实表结构 |
| 47 | `medinsur_category_name` | character varying | 64 | — | — | 否 | 否 | — | MEDINSUR_CATEGORY_NAME；ODR60既有字段，按数据库实表结构 |
| 48 | `full_name` | character varying | 256 | — | — | 否 | 否 | — | FULL_NAME；ODR60既有字段，按数据库实表结构 |
| 49 | `discharged_bed_no` | character varying | 32 | — | — | 否 | 否 | — | DISCHARGED_BED_NO；ODR60既有字段，按数据库实表结构 |
| 50 | `biz_role_id` | character varying | 64 | — | — | 否 | 否 | — | BIZ_ROLE_ID；ODR60既有字段，按数据库实表结构 |
| 51 | `imrn` | character varying | 24 | — | — | 否 | 否 | — | IMRN；ODR60既有字段，按数据库实表结构 |
| 52 | `area_key` | numeric | — | 19 | 0 | 否 | 否 | — | AREA_KEY；ODR60既有字段，按数据库实表结构 |
| 53 | `area_no` | character varying | 64 | — | — | 否 | 否 | — | AREA_NO；ODR60既有字段，按数据库实表结构 |
| 54 | `area_name` | character varying | 100 | — | — | 否 | 否 | — | AREA_NAME；ODR60既有字段，按数据库实表结构 |
| 55 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | GENDER_KEY；ODR60既有字段，按数据库实表结构 |
| 56 | `gender_no` | character varying | 64 | — | — | 否 | 否 | — | GENDER_NO；ODR60既有字段，按数据库实表结构 |
| 57 | `gender_name` | character varying | 64 | — | — | 否 | 否 | — | GENDER_NAME；ODR60既有字段，按数据库实表结构 |
| 58 | `inp_days_key` | numeric | — | 19 | 0 | 否 | 否 | — | INP_DAYS_KEY；ODR60既有字段，按数据库实表结构 |
| 59 | `discharged_qty` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGED_QTY；ODR60既有字段，按数据库实表结构 |
| 60 | `outp_referral_inp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | OUTP_REFERRAL_INP_FLAG；ODR60既有字段，按数据库实表结构 |
| 61 | `baby_flag` | numeric | — | 4 | 0 | 否 | 否 | — | BABY_FLAG；ODR60既有字段，按数据库实表结构 |
| 62 | `important_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IMPORTANT_PATIENT_FLAG；ODR60既有字段，按数据库实表结构 |
| 63 | `clinical_pathway_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CLINICAL_PATHWAY_FLAG；ODR60既有字段，按数据库实表结构 |
| 64 | `observation_flag` | numeric | — | 4 | 0 | 否 | 否 | — | OBSERVATION_FLAG；ODR60既有字段，按数据库实表结构 |
| 65 | `hospital_soid` | character varying | 32 | — | — | 否 | 是 | — | HOSPITAL_SOID；ODR60既有字段，按数据库实表结构 |
| 66 | `is_del` | smallint | — | 16 | 0 | 否 | 否 | — | IS_DEL；ODR60既有字段，按数据库实表结构 |
| 67 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | SYS_SOID；ODR60既有字段，按数据库实表结构 |
| 68 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | CREATED_AT；ODR60既有字段，按数据库实表结构 |
| 69 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | MODIFIED_AT；ODR60既有字段，按数据库实表结构 |
| 70 | `settlement_at` | timestamp without time zone | — | — | — | 否 | 否 | — | SETTLEMENT_AT；ODR60既有字段，按数据库实表结构 |
| 71 | `death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DEATH_FLAG；ODR60既有字段，按数据库实表结构 |
| 72 | `nutr_risk_exam_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_RISK_EXAM_FLAG；ODR60既有字段，按数据库实表结构 |
| 73 | `nutr_risk_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_RISK_FLAG；ODR60既有字段，按数据库实表结构 |
| 74 | `nutr_treat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_TREAT_FLAG；ODR60既有字段，按数据库实表结构 |
| 75 | `dm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DM_FLAG；ODR60既有字段，按数据库实表结构 |
| 76 | `nutr_assess_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_ASSESS_FLAG；ODR60既有字段，按数据库实表结构 |
| 77 | `ri_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RI_FLAG；ODR60既有字段，按数据库实表结构 |
| 78 | `ri_reduce_flag` | numeric | — | 4 | 0 | 否 | 否 | — | RI_REDUCE_FLAG；ODR60既有字段，按数据库实表结构 |
| 79 | `nutr_outgut_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_OUTGUT_FLAG；ODR60既有字段，按数据库实表结构 |
| 80 | `nutr_outgut_event_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_OUTGUT_EVENT_FLAG；ODR60既有字段，按数据库实表结构 |
| 81 | `nutr_ingut_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_INGUT_FLAG；ODR60既有字段，按数据库实表结构 |
| 82 | `nutr_ingut_event_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_INGUT_EVENT_FLAG；ODR60既有字段，按数据库实表结构 |
| 83 | `nutr_meal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_MEAL_FLAG；ODR60既有字段，按数据库实表结构 |
| 84 | `nutr_meal_event_flag` | numeric | — | 4 | 0 | 否 | 否 | — | NUTR_MEAL_EVENT_FLAG；ODR60既有字段，按数据库实表结构 |
| 85 | `hospitalization_times` | numeric | — | 19 | 0 | 否 | 否 | — | HOSPITALIZATION_TIMES；ODR60既有字段，按数据库实表结构 |
| 86 | `discharged_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGED_DIAG_KEY；ODR60既有字段，按数据库实表结构 |
| 87 | `discharged_diag_no` | character varying | 64 | — | — | 否 | 否 | — | DISCHARGED_DIAG_NO；ODR60既有字段，按数据库实表结构 |
| 88 | `discharged_diag_name` | character varying | 256 | — | — | 否 | 否 | — | DISCHARGED_DIAG_NAME；ODR60既有字段，按数据库实表结构 |
| 89 | `severity_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | SEVERITY_LEVEL_KEY；ODR60既有字段，按数据库实表结构 |
| 90 | `severity_level_no` | character varying | 16 | — | — | 否 | 否 | — | SEVERITY_LEVEL_NO；ODR60既有字段，按数据库实表结构 |
| 91 | `severity_level_name` | character varying | 64 | — | — | 否 | 否 | — | SEVERITY_LEVEL_NAME；ODR60既有字段，按数据库实表结构 |
| 92 | `disc_status` | character varying | 20 | — | — | 否 | 否 | — | DISC_STATUS；ODR60既有字段，按数据库实表结构 |
| 93 | `birth_date` | date | — | — | — | 否 | 否 | — | BIRTH_DATE；ODR60既有字段，按数据库实表结构 |
| 94 | `age` | integer | — | 32 | 0 | 否 | 否 | — | AGE；ODR60既有字段，按数据库实表结构 |
| 95 | `idcard_no` | character varying | 64 | — | — | 否 | 否 | — | IDCARD_NO；ODR60既有字段，按数据库实表结构 |
| 96 | `admitted_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | ADMITTED_DIAG_KEY；ODR60既有字段，按数据库实表结构 |
| 97 | `admitted_diag_no` | character varying | 64 | — | — | 否 | 否 | — | ADMITTED_DIAG_NO；ODR60既有字段，按数据库实表结构 |
| 98 | `admitted_diag_name` | character varying | 256 | — | — | 否 | 否 | — | ADMITTED_DIAG_NAME；ODR60既有字段，按数据库实表结构 |
| 99 | `hospital_name` | character varying | 64 | — | — | 否 | 否 | — | HOSPITAL_NAME；ODR60既有字段，按数据库实表结构 |
| 100 | `bed_no` | character varying | 32 | — | — | 否 | 否 | — | BED_NO；ODR60既有字段，按数据库实表结构 |
| 101 | `group_name` | character varying | 64 | — | — | 否 | 否 | — | GROUP_NAME；ODR60既有字段，按数据库实表结构 |
| 102 | `outp_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | OUTP_ENCOUNTER_ID；ODR60既有字段，按数据库实表结构 |
| 103 | `is_accompany_flag` | numeric | — | 4 | 0 | 否 | 否 | — | IS_ACCOMPANY_FLAG；ODR60既有字段，按数据库实表结构 |
| 104 | `adm_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | ADM_DEPT_KEY；ODR60既有字段，按数据库实表结构 |
| 105 | `adm_ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | ADM_WARD_KEY；ODR60既有字段，按数据库实表结构 |
| 106 | `outp_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | OUTP_DIAG_KEY；ODR60既有字段，按数据库实表结构 |
| 107 | `outp_diag_no` | character varying | 32 | — | — | 否 | 否 | — | OUTP_DIAG_NO；ODR60既有字段，按数据库实表结构 |
| 108 | `critical_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CRITICAL_FLAG；ODR60既有字段，按数据库实表结构 |
| 109 | `oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | OPER_FLAG；ODR60既有字段，按数据库实表结构 |
| 110 | `outp_diag_name` | character varying | 64 | — | — | 否 | 否 | — | OUTP_DIAG_NAME；ODR60既有字段，按数据库实表结构 |
| 111 | `admitted_start_at` | timestamp without time zone | — | — | — | 否 | 否 | — | ADMITTED_START_AT；ODR60既有字段，按数据库实表结构 |
| 112 | `discharged_order_at` | timestamp without time zone | — | — | — | 否 | 否 | — | DISCHARGED_ORDER_AT；ODR60既有字段，按数据库实表结构 |
| 113 | `medinsur_type_key` | numeric | — | 10 | 0 | 否 | 否 | — | MEDINSUR_TYPE_KEY；ODR60既有字段，按数据库实表结构 |
| 114 | `localtion` | numeric | — | 6 | 0 | 否 | 否 | — | LOCALTION；ODR60既有字段，按数据库实表结构 |
| 115 | `statistic_flag` | numeric | — | 4 | 0 | 否 | 否 | — | STATISTIC_FLAG；ODR60既有字段，按数据库实表结构 |
| 116 | `aad_flag` | numeric | — | 4 | 0 | 否 | 否 | — | AAD_FLAG；ODR60既有字段，按数据库实表结构 |
| 117 | `armymen_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ARMYMEN_FLAG；ODR60既有字段，按数据库实表结构 |
| 118 | `local_pat_flag` | numeric | — | 4 | 0 | 否 | 否 | — | LOCAL_PAT_FLAG；ODR60既有字段，按数据库实表结构 |
| 119 | `accept_vte_risk_assess_flag` | numeric | — | 6 | 0 | 否 | 否 | — | ACCEPT_VTE_RISK_ASSESS_FLAG；ODR60既有字段，按数据库实表结构 |
| 120 | `hospital_area_id` | character varying | 64 | — | — | 否 | 否 | — | HOSPITAL_AREA_ID；ODR60既有字段，按数据库实表结构 |
| 121 | `sameday_settle_flag` | numeric | — | 9 | 0 | 否 | 否 | — | SAMEDAY_SETTLE_FLAG；ODR60既有字段，按数据库实表结构 |
| 122 | `critically_ill_days` | numeric | — | 19 | 0 | 否 | 否 | — | CRITICALLY_ILL_DAYS；ODR60既有字段，按数据库实表结构 |
| 123 | `cost_center_dept_key` | numeric | — | 10 | 0 | 否 | 否 | — | COST_CENTER_DEPT_KEY；ODR60既有字段，按数据库实表结构 |
| 124 | `medical_order_death_flag` | numeric | — | 4 | 0 | 否 | 否 | — | MEDICAL_ORDER_DEATH_FLAG；ODR60既有字段，按数据库实表结构 |
| 125 | `medical_order_discharge_flag` | numeric | — | 4 | 0 | 否 | 否 | — | MEDICAL_ORDER_DISCHARGE_FLAG；ODR60既有字段，按数据库实表结构 |
| 126 | `medical_order_radiotherapy_chemotherapy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | MEDICAL_ORDER_RADIOTHERAPY_CHEMOTHERAPY_FLAG；ODR60既有字段，按数据库实表结构 |
| 127 | `out_ward_use_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | OUT_WARD_USE_DRUG_FLAG；ODR60既有字段，按数据库实表结构 |
| 128 | `critical_illness_flag` | numeric | — | 5 | 0 | 否 | 否 | — | CRITICAL_ILLNESS_FLAG；ODR60既有字段，按数据库实表结构 |
| 129 | `critical_new_flag` | numeric | — | 5 | 0 | 否 | 否 | — | CRITICAL_NEW_FLAG；ODR60既有字段，按数据库实表结构 |
| 130 | `illness_flag` | numeric | — | 5 | 0 | 否 | 否 | — | ILLNESS_FLAG；ODR60既有字段，按数据库实表结构 |
| 131 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | HOSP_SCOPE_SOID；ODR60既有字段，按数据库实表结构 |
| 132 | `bld_order_flag` | numeric | — | 4 | 0 | 否 | 否 | — | BLD_ORDER_FLAG；ODR60既有字段，按数据库实表结构 |
| 133 | `medinsur_per_flag` | numeric | — | 19 | 0 | 否 | 否 | — | MEDINSUR_PER_FLAG；ODR60既有字段，按数据库实表结构 |
| 134 | `septic_shock_flag` | integer | — | 32 | 0 | 否 | 否 | — | SEPTIC_SHOCK_FLAG；ODR60既有字段，按数据库实表结构 |
| 135 | `wnbb_source_flag` | numeric | — | 4 | 0 | 否 | 否 | — | WNBB_SOURCE_FLAG；ODR60既有字段，按数据库实表结构 |
| 136 | `ttm_flag` | integer | — | 32 | 0 | 否 | 否 | — | TTM_FLAG；ODR60既有字段，按数据库实表结构 |
| 137 | `admitted_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | ADMITTED_HOSP_SCOPE_KEY；ODR60既有字段，按数据库实表结构 |
| 138 | `admitted_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | ADMITTED_HOSPITAL_KEY；ODR60既有字段，按数据库实表结构 |
| 139 | `discharged_hosp_scope_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGED_HOSP_SCOPE_KEY；ODR60既有字段，按数据库实表结构 |
| 140 | `discharged_hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | DISCHARGED_HOSPITAL_KEY；ODR60既有字段，按数据库实表结构 |
| 141 | `source_encounter_id` | character varying | 64 | — | — | 否 | 否 | — | SOURCE_ENCOUNTER_ID；ODR60既有字段，按数据库实表结构 |
| 142 | `eicu_dept_flag` | numeric | — | 4 | 0 | 否 | 否 | — | EICU科室标志；1:是(出院科室∈{EICU}),0:否; DICT物化:DICT_DEPT.科室∈{EICU} |
| 143 | `prehospital_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院前心脏骤停标志 1:是(心脏骤停首发于医院外),0:否; TAG物化:院前心脏骤停标志 |
| 144 | `inhospital_ca_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 院内心脏骤停标志 1:是(心脏骤停首发于医院内),0:否; TAG物化:院内心脏骤停标志 |
| 145 | `alive_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出院存活标志 1:是(出院方式≠死亡),0:否; DICT物化:DICT_DISCHARGE_MODE.出院方式 ≠ 死亡 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；145 列，主键 sys_soid, encounter_id, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
