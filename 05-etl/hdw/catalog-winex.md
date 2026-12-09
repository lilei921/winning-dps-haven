# HDW 原发版清单 · winex

原始 Sheet：winex；原件、版本及数据库归属见 [HDW 入口](README.md)。本文件保留原声明的作业、目标表、来源表关系，原 Excel 未明确数据库类型及发版版本，暂不作为 GP 或 MSSQL 已核实清单。

共 55 个不同作业名称、247 个不同目标表名称、252 个作业—目标表条目、1494 条来源表关系（保留原有重复关系）。同一目标表条目中的来源表按原顺序逐项列示。
| 作业 | 目标表 | 来源表 |
| --- | --- | --- |
| WiNEX-临床路径 | cp_exec | CLI_PATH_EXECUTION<br>INPATIENT_ENCOUNTER<br>CLINICAL_PATHWAY<br>ORGANIZATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-临床路径 | cp_order | CLI_PATH_ORDER<br>CLI_PATH_EXECUTION<br>INPATIENT_ENCOUNTER<br>CLI_PATH_ORDER_ITEM<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-临床路径 | cp_exec_treat_course_order | CLI_PATH_EXEC_TREAT_COURSE<br>CLI_PATH_EXEC_COURSE_ORDER<br>INPATIENT_ENCOUNTER<br>CLI_PATH_EXECUTION<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-临床路径 | cp_exec_variation | CLI_PATH_EXEC_VARIATION<br>INPATIENT_ENCOUNTER<br>CLI_PATH_EXECUTION<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-临床路径 | cp_exec_treat_course | CLI_PATH_EXEC_TREAT_COURSE<br>CLI_PATH_EXECUTION<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-临床路径 | cp_treatement_course | CLI_PATH_TREATEMENT_COURSE<br>CLINICAL_PATHWAY<br>CLINICAL_ORDER_TEMPLATE<br>EMPLOYEE_INFO<br>VALUE_SET<br>basedata_organization |
| WiNEX-临床路径 | cp_clinical_order_template | CLINICAL_ORDER_TEMPLATE<br>EMPLOYEE_INFO<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-临床路径 | cp_clinical_order | TPL_CLINICAL_ORDER_ORDER<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-临床路径 | cp_clinical_order_item | TPL_CLINICAL_ORDER_ITEM<br>CLINICAL_SERVICE<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-体检信息 | pe_encounter | PE_ENCOUNTER<br>VALUE_SET<br>EMPLOYEE_INFO<br>PE_PERSON<br>PE_PARAMETER<br>PE_PARAMETER_VALUE<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-体检信息 | pe_encounter_order | PE_ORDER<br>PE_PERSON<br>PE_ENCOUNTER<br>basedata_organization |
| WiNEX-体检信息 | pe_encounter_order_item | PE_ORDER_ITEM<br>VALUE_SET<br>PE_ENCOUNTER<br>PE_PERSON<br>basedata_organization<br>value_mapping |
| WiNEX-体检信息 | pe_report | PE_REPORT<br>PE_PERSON<br>PE_ENCOUNTER<br>basedata_organization |
| WiNEX-体检信息 | pe_result | PE_RESULT<br>PE_PERSON<br>PE_ENCOUNTER<br>basedata_organization |
| WiNEX-体检信息 | crm_pe_record | PE_CUSTOMER_RECORD<br>basedata_organization |
| WiNEX-危急处置 | cv_report | CRITICAL_VALUE_REPORT<br>CRITICAL_VALUE_PROCESS<br>ROLE<br>CV_REPORT_ACTION_LOG<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-危急处置 | cv_detail_lis | LIS_CV_DETAIL<br>VALUE_SET<br>CRITICAL_VALUE_REPORT<br>basedata_organization<br>value_mapping |
| WiNEX-危急处置 | cv_detail_ris | EXAM_CV_DETAIL<br>VALUE_SET<br>CRITICAL_VALUE_REPORT<br>basedata_organization |
| WiNEX-危急处置 | cv_receipt | CRITICAL_VALUE_RECEIPT<br>basedata_organization |
| WiNEX-危急处置 | cv_notification_object | CV_NOTIFICATION_OBJECT<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-危急处置 | cv_recall | CRITICAL_VALUE_RECALL<br>basedata_organization |
| WiNEX-危急处置 | cv_report_action_log | CV_REPORT_ACTION_LOG<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-基础数据-其他 | dict_unit | sqlTable<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_dx_mahp | sqlTable<br>CLI_DIAG<br>CLI_DIAG_CODE_SYSTEM<br>CLI_DIAG_SYSTEM_MAPPING<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_surg_operation_mahp | sqlTable<br>SURGERY_CLASSITY_OPERATE<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_frequency | FREQUENCY<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_med_disp_window | STORAGE_WINDOW<br>STORAGE_WINDOW_SERVICE_TYPE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_med_insur | MED_INSTI_MEDICAL_INSURANCE<br>MED_INSUR_CATEGORY<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_med_insur_category | MED_INSUR_CATEGORY<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_surg_operation | CLINICAL_SERVICE_SURGERY<br>CLINICAL_SERVICE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-其他 | dict_customer_type | sqlTable |
| WiNEX-基础数据-其他 | service_channel | SERVICE_CHANNEL<br>VALUE_SET |
| WiNEX-基础数据-字典-临床路径 | dict_clin_pathway | CLINICAL_PATHWAY<br>CLINICAL_PATHWAY_ENTRY_RULE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-临床路径 | dict_cp_disease_x_dx | CLINICAL_PATHWAY_ENTRY_RULE<br>basedata_organization |
| WiNEX-基础数据-字典-位置 | dict_bed | INPATIENT_BED_SERVICE<br>INPATIENT_ROOM<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-基础数据-字典-位置 | dict_clinic_area | CLINIC_AREA<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-基础数据-字典-位置 | dict_clinic_room | CLINIC_ROOM<br>ORGANIZATION<br>CLINIC_AREA<br>basedata_organization |
| WiNEX-基础数据-字典-位置 | dict_inp_room | INPATIENT_ROOM<br>INPATIENT_BED_SERVICE<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-基础数据-字典-医疗服务 | dict_service_item | CLINICAL_SERVICE<br>CHARGING_ITEM<br>BS_SELF<br>basedata_organization |
| WiNEX-基础数据-字典-医疗服务 | dict_service_med | CLINICAL_SERVICE_MEDICATION<br>KNW_RULE_ITEM<br>CLINICAL_SERVICE_DRUG<br>CLINICAL_SERVICE_DRUG_EXT<br>MEDICINE<br>KNW_RULE_DEFAULT_DOSE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-员工 | dict_medical_team_x_employee | ORGANIZATION<br>ORGANIZATION_X_EMPLOYEE<br>EMPLOYEE_INFO<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-基础数据-字典-员工 | dict_employee_x_dept | ORGANIZATION<br>ORGANIZATION_X_EMPLOYEE<br>EMPLOYEE_INFO<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-员工 | dict_employee | EMPLOYEE_INFO<br>ORGANIZATION_X_EMPLOYEE<br>ORGANIZATION<br>EMPLOYEE_IDCARD<br>EMPLOYEE_TELECOM<br>BUSINESS_UNIT_X_BU_TYPE<br>EMPLOYEE_MEDINS_INFO_CODE<br>MICI_DOCTOR_INFO_SH<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-员工 | dict_employee_x_bill_dept | EMPLOYEE_INFO<br>ORGANIZATION_X_EMPLOYEE<br>ORGANIZATION<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-基础数据-字典-就诊科目服务 | enc_subject_service | sqlTable<br>ENC_SUBJ_SERVICE<br>ORGANIZATION<br>VALUE_SET<br>ESS_RELATED_CATEGORY<br>basedata_organization<br>ESS_CATEGORY |
| WiNEX-基础数据-字典-就诊科目服务 | dict_register_category | ESS_CATEGORY<br>ESS_CATE_RELATED_ENC_TYPE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-支付方式 | dict_payment_method | MED_INSTI_PAYMENT_METHOD<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-收费项目 | dict_charge_item | CHARGING_ITEM<br>MED_INSTI_CHARGING_ITEM<br>COMMODITY_STATISTICS_SUBJECT<br>CHARGING_ITEM_CATEGORY<br>MED_INSTI_CHARGING_ITEM_PRICE<br>CHARGING_ITEM_PRICE<br>BASIC_DATA_MAPPING<br>MED_INSUR_BASIC_DATA<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-收费项目 | dict_charge_item_category | CHARGING_ITEM_CATEGORY<br>basedata_organization<br>VALUE_SET |
| WiNEX-基础数据-字典-收费项目 | dict_charge_item_group | MED_INISTI_CHARGING_ITEM_GROUP<br>CHARGING_ITEM<br>MED_INSTI_CHARGING_ITEM<br>MED_INSTI_CHARGING_ITEM_PRICE<br>CHARGING_ITEM_PRICE<br>basedata_organization |
| WiNEX-基础数据-字典-时间 | dict_holiday | HOLIDAY<br>VALUE_SET |
| WiNEX-基础数据-字典-组织 | dict_drug_supplier | sqlTable<br>ORGANIZATION<br>ENTERPRISE<br>ORGANIZATION_TELECOM<br>basedata_organization |
| WiNEX-基础数据-字典-组织 | dict_dept | ORGANIZATION<br>ORGANIZATION_CORRELATION<br>BUSINESS_UNIT_X_BU_TYPE<br>ORGANIZATION_X_ENCOUNTER_TYPE<br>BASIC_DATA_MAPPING<br>MED_INSUR_BASIC_DATA<br>VALUE_SET<br>basedata_organization<br>sqlTable |
| WiNEX-基础数据-字典-组织 | dict_ward | ORGANIZATION<br>ORGANIZATION_CORRELATION<br>BUSINESS_UNIT_X_BU_TYPE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-组织 | dict_dept_x_ward | ORGANIZATION<br>BUSINESS_UNIT_CORRELATION<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-基础数据-字典-组织 | dict_pharmacy | DRUG_STORAGE<br>ORGANIZATION<br>PHARMACY<br>ORGANIZATION_X_ENCOUNTER_TYPE<br>basedata_organization<br>VALUE_SET |
| WiNEX-基础数据-字典-组织 | dict_storage_drug | DRUG_STORAGE<br>ORGANIZATION<br>ORGANIZATION_X_ENCOUNTER_TYPE<br>basedata_organization |
| WiNEX-基础数据-字典-组织 | dict_storage_subs | SUBSTANCE_STORAGE<br>ORGANIZATION<br>basedata_organization<br>VALUE_SET |
| WiNEX-基础数据-字典-组织 | dict_drug_manufacturer | ORGANIZATION<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-基础数据-字典-组织 | dict_medical_team | ORGANIZATION<br>MEDICAL_TEAM<br>ORGANIZATION_X_EMPLOYEE<br>EMPLOYEE_INFO<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_inp_route | sqlTable<br>VALUE_SET<br>CODE_SYSTEM<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_outp_route | sqlTable<br>VALUE_SET<br>CODE_SYSTEM<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_dosage_form | sqlTable<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_pharm | sqlTable<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine | MEDICINE<br>CLINICAL_SERVICE_MEDICATION<br>MEDICINE_DETAIL<br>CLINICAL_SERVICE_DRUG<br>CLINICAL_SERVICE_DRUG_EXT<br>MEDICINE_HOSPITAL_SETTINGS<br>MEDICATION_DOSAGE_ROUTE<br>CLINICAL_SERVICE<br>BASIC_DATA_MAPPING<br>MED_INSUR_BASIC_DATA<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_ext | MEDICINE<br>MEDICINE_DETAIL<br>MEDICINE_HOSPITAL_SETTINGS<br>MEDICINE_REGION_SETTINGS<br>MEDICINE_EXTENDED_ATTRIBUTE<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_price | MEDICINE_PRICE<br>MEDICINE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_pack_unit | MEDICINE_PACKING_UNIT<br>MEDICINE<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_insurance | MEDICINE<br>SELF_AFFORDING_RATIO<br>BASIC_DATA_MAPPING<br>MED_INSUR_BASIC_DATA<br>MED_INSTI_INSUR_CLASS<br>MEDICINE_HOSPITAL_SETTINGS<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_attr_ext | MEDICINE<br>CLINICAL_SERVICE_MEDICATION<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-字典-药品商品 | dict_medicine_neg_expire | MED_NEGOTIATION_EXPIRY_DATE<br>MEDICINE<br>basedata_organization |
| WiNEX-基础数据-字典-诊断 | dict_dx | sqlTable<br>CLI_DIAG<br>BASIC_DATA_MAPPING<br>MED_INSUR_BASIC_DATA<br>CLI_DIAG_CODE_SYSTEM<br>CLI_DIAG_SYSTEM_MAPPING<br>CLI_DIAG_MAPPING<br>DIAG_CODE_SYSTEM_WHITE_LIST<br>basedata_organization |
| WiNEX-基础数据-术语 | ref_admin_division | sqlTable<br>ADMINISTRATIVE_DIVISION<br>basedata_organization |
| WiNEX-基础数据-术语 | value_set | VALUE_SET |
| WiNEX-基础数据-电子病历字典 | emr_dict_class | EMR_CLASS<br>basedata_organization |
| WiNEX-基础数据-诊断字典映射 | cli_diag_system_mapping | CLI_DIAG_SYSTEM_MAPPING<br>VALUE_SET<br>basedata_organization |
| WiNEX-基础数据-诊断字典映射 | cli_diag_mapping | CLI_DIAG_MAPPING<br>basedata_organization |
| WiNEX-住院医嘱(新) | inp_clinic_order_item | INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>CLINICAL_SERVICE<br>INP_CLI_ORDER_EXT<br>INP_CLI_ORDER_ITEM_EXT<br>INP_CLINCAL_GCP_INFO<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-住院医嘱(新) | inp_clinic_order_item_herb | INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院医嘱(新) | inp_clinic_order_item_drug | INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>CLINICAL_SERVICE_MEDICATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院医嘱(新) | inp_clinic_order_item_adt | INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院医嘱(新) | inp_clinic_order_item_antibact | INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院医嘱(新) | inp_clinic_order_item_patr | INP_PSYCHOTROPICS_REC_INFO<br>INP_CLI_ORDER<br>INP_CLI_ORDER_ITEM<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-住院发药 | inp_med_disp_detail | INP_MED_DISPENSE_DETAIL<br>MEDICINE<br>CLINICAL_SERVICE_MEDICATION<br>VALUE_SET<br>INPATIENT_ENCOUNTER<br>INP_MEDICATION_DISPENSE<br>INP_MED_DISPENSE_PLAN<br>INP_MED_DISP_REQ_ORDER_ITEM<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping<br>INP_MED_RETURN_DETAIL<br>INP_MEDICATION_RETURN |
| WiNEX-药品采购 | med_purch_stock_bill | MED_PURCHASE_STOCK_IN_BILL<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-药品采购 | med_purch_stock_bill_dtl | MED_PURCHASE_STOCK_BILL_DETAIL<br>MEDICINE<br>ORGANIZATION<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊医嘱 | outp_clinic_order | CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>HERB_ORDER<br>DRUG_ORDER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-门诊医嘱 | outp_clinic_order_item | CLINICAL_ORDER_ITEM<br>CLINICAL_SERVICE<br>VALUE_SET<br>SERVICE_REQUISITION<br>HERB_RECIPE<br>DRUG_ORDER_ITEM<br>DRUG_RECIPE<br>CLINIC_ORDER_ORDER_DETAIL<br>SERVICE_PURCH_ORDER_DETAIL<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-门诊医嘱 | outp_clinic_order_item_herb | HERB_ORDER_ITEM<br>CLINICAL_ORDER_ITEM<br>MEDICINE<br>HERB_RECIPE<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊医嘱 | outp_clinic_order_item_drug | DRUG_ORDER_ITEM<br>CLINICAL_ORDER_ITEM<br>MEDICINE<br>VALUE_SET<br>DRUG_ORDER<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>DRUG_RECIPE<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-门诊医嘱 | outp_clinic_order_item_anti | CLINICAL_ORDER_ITEM<br>CLINICAL_SERVICE_DRUG<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>basedata_organization |
| WiNEX-门诊医嘱 | outp_clinic_order_item_patr | PSYCHOTROPICS_RECEIVER_INFO<br>CLINICAL_ORDER_ITEM<br>VALUE_SET<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-门诊发药 | outp_med_disp_detail | OUTP_MED_DISPENSE_DETAIL<br>MEDICINE<br>CLINICAL_SERVICE_MEDICATION<br>OUTPATIENT_ENCOUNTER<br>OUTP_MEDICATION_DISPENSE<br>MED_DISPENSE_REQ_ORDER_ITEM<br>SERVICE_PURCH_ORDER_DETAIL_EXT<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping<br>OUTP_MED_RETURN_DETAIL<br>OUTP_MEDICATION_RETURN |
| WiNEX-孕产建卡 | mh_pregnancy_document | PREGNANCY_DOCUMENT<br>OUTPATIENT_PREGNANCY_ENCOUNTER<br>OUTPATIENT_RECORD<br>PREGNANT_PERSON<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-孕产建卡 | mh_outp_followup | PREGNANCY_FOLLOWUP_RECORD<br>EMPLOYEE_INFO<br>VALUE_SET<br>basedata_organization |
| WiNEX-孕妇产检 | mh_prenatal_care_record | OUTPATIENT_PREGNANCY_ENCOUNTER<br>PREGNANCY_DOCUMENT<br>CIS_OUTPATIENT_ENCOUNTER<br>PERSON<br>PERSONAL_ADDRESS<br>PERSONAL_IDENTIFICATION<br>PREG_DOC_SUPPLEMENTARY_INFO<br>FAMILY_MEMBER<br>PERSONAL_TELECOM<br>OUTPATIENT_ENCOUNTER<br>OBS_EMR<br>OBS_EMR_REVIEW_DIAG_DETAIL<br>VALUE_SET<br>EMPLOYEE_INFO<br>value_mapping |
| WiNEX-孕妇产检 | mh_prenatal_past_hx | OUTPATIENT_PREGNANCY_ENCOUNTER<br>PREGNANCY_DOCUMENT<br>CIS_OUTPATIENT_ENCOUNTER<br>PERSON<br>PERSONAL_PREGNANT_HISTORY<br>PERSONAL_DISEASE_HISTORY<br>PREGNANT_HISTORY_DETAIL<br>OBS_EMR<br>OBS_EMR_FIRST_DIAG_DETAIL<br>OBS_EMR_REVIEW_DIAG_DETAIL |
| WiNEX-孕妇产检 | mh_prenatal_surgery_hx | PERSONAL_SURGERY_HISTORY<br>PERSON<br>CIS_OUTPATIENT_ENCOUNTER<br>OUTPATIENT_PREGNANCY_ENCOUNTER<br>PREGNANCY_DOCUMENT |
| WiNEX-孕妇产检 | mh_outp_exam_record | OUTPATIENT_PREGNANCY_ENCOUNTER<br>PREGNANCY_DOCUMENT<br>CIS_OUTPATIENT_ENCOUNTER<br>OBS_EMR<br>OBS_EMR_FIRST_DIAG_DETAIL<br>OBS_FIRST_EXAM<br>OBS_EMR_REVIEW_DIAG_DETAIL<br>OBS_FIRST_DIAGNOSE_GUIDANC<br>OBS_FIRST_PHY_EXAM<br>OBS_REVIEW_PHY_EXAM<br>OBS_REVIEW_EXAM<br>PRE_PREGNCY_HEALTH_ASSESSMENT<br>PREGNANCY_FETAL_CHECK<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>EMPLOYEE_INFO |
| WiNEX-产科就诊 | inp_obs_mat_enc | INPAT_ENCOUNTER_MATERNITY<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-产科就诊 | INP_OBS_NB_ENC | INPATIENT_ENCOUNTER<br>INPAT_ENCOUNTER_NEWBORN<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>value_mapping<br>basedata_organization |
| WiNEX-产科就诊 | inp_obs_nb_death | NEWBORN_DEATH_REGISTER<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-产科就诊 | inp_obs_nb_apgar | NEWBORN_APGAR<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-产科就诊 | inp_obs_mat_dlvr | INPAT_OBS_DELIVERY<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>value_mapping<br>basedata_organization |
| WiNEX-产科就诊 | inp_obs_mat_dlvr_dtl | INPAT_OBS_DLVR_DETAIL<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>INPAT_OBS_DELIVERY<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-产科就诊 | inp_obs_mat_dlvr_fetus | INPAT_OBS_DLVR_FETUS<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-产科就诊 | inp_obs_case_death | MATERNAL_DEATH_RECORD<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-会诊信息 | consult_apply | INPATIENT_CONSULT_APPLY<br>INPATIENT_ENCOUNTER<br>INPATIENT_BED_SERVICE<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-会诊信息 | consult_invitation | INP_CONSULT_INVITATION<br>ORGANIZATION<br>EMPLOYEE_INFO<br>INPATIENT_CONSULT_APPLY<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-会诊信息 | consult_reply | INPATIENT_CONSULT_REPLY<br>ORGANIZATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>INPATIENT_CONSULT_APPLY<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-住院就诊 | inp_encounter | INPATIENT_ENCOUNTER<br>INPATIENT_RECORD<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_insurance | INPATIENT_INSURANCE<br>VALUE_SET<br>INPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_register | INPAT_REGISTER<br>INPATIENT_ENCOUNTER<br>INPATIENT_ROOM<br>INPATIENT_BED_SERVICE<br>EMPLOYEE_INFO<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_discharge | INPAT_DISCHARGE<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_participant | INPATIENT_PARTICIPANT<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_bed | INPAT_BED_IN_USE<br>INPATIENT_ROOM<br>INPATIENT_BED_SERVICE<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_nursing | INP_CLI_ORDER_ITEM<br>VALUE_SET<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping<br>CLINICAL_SERVICE |
| WiNEX-住院就诊 | inp_adm | INPAT_ADMITTED<br>VALUE_SET<br>EMPLOYEE_INFO<br>INPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_medical_team | INPATIENT_MEDICAL_TEAM<br>INPATIENT_ENCOUNTER<br>EMPLOYEE_INFO<br>ORGANIZATION<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_appointment | INPAT_APPOINTMENT<br>INPATIENT_ROOM<br>INPATIENT_BED_SERVICE<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_transfer | INPAT_TRANSFER<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION<br>INPATIENT_BED_SERVICE<br>INPAT_TRANSFER_PARTICIPANT<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_contact | INPATIENT_CONTACT<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_record | INPATIENT_RECORD<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_adm_notice | INPAT_ADMISSION_CERTIFICATE<br>INPAT_REGISTER<br>OUTPAT_CERTIFICATE<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | inp_certificate | INPAT_CERTIFICATE<br>INPAT_CERTIFICATE_ATTRIBUTE<br>INPATIENT_BED_SERVICE<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-住院就诊 | crm_inp_record | INPAT_ENCOUNTER_CUSTOMER<br>basedata_organization<br>VALUE_SET<br>ORGANIZATION<br>value_mapping |
| WiNEX-住院就诊 | inp_dept_trace | INPAT_DEPT_TRACE<br>INPATIENT_ENCOUNTER<br>basedata_organization<br>VALUE_SET<br>ORGANIZATION<br>value_mapping |
| WiNEX-住院就诊 | inp_bed_trace | INPAT_BED_TRACE<br>INPATIENT_ENCOUNTER<br>INPATIENT_ROOM<br>INPATIENT_BED_SERVICE<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>ORGANIZATION |
| WiNEX-住院就诊 | inp_encounter_status | INPAT_ENCOUNTER_STATUS<br>INPATIENT_ENCOUNTER<br>basedata_organization<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION |
| WiNEX-住院诊断 | inp_dx | INP_PATIENT_ENC_DIAGNOSIS<br>INPATIENT_ENCOUNTER<br>INP_TCM_DIAGNOSIS_INFO<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院诊断 | inp_dx_tcm | INP_TCM_DIAGNOSIS_INFO<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>INP_PATIENT_ENC_DIAGNOSIS<br>ORGANIZATION_CORRELATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院诊断 | inp_dx_tcm_relationship | INP_TCM_DIAGNOSIS_ASSOCIATE<br>INP_PATIENT_ENC_DIAGNOSIS<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-分诊候诊 | outp_triage | TRIAGE<br>OUTPATIENT_ENCOUNTER<br>EMPLOYEE_INFO<br>CLINIC_ROOM<br>CLINIC_DESK<br>OUTPATIENT_RECORD<br>OUTP_SCHEDULE<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-分诊候诊 | outp_triage_call_action | CALL_ACTION<br>VALUE_SET<br>TRIAGE<br>OUTPATIENT_ENCOUNTER<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-分诊候诊 | outp_triage_action | TRIAGE_ACTION<br>VALUE_SET<br>CLINIC_AREA<br>CLINIC_ROOM<br>CLINIC_DESK<br>TRIAGE<br>OUTPATIENT_ENCOUNTER<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-分诊候诊 | triage_waitlist | WAITLIST<br>VALUE_SET<br>CLINIC_AREA<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-分诊候诊 | triage_waitlist_scope | WAITLIST_TRIAGE_SCOPE<br>ENC_SUBJ_SERVICE<br>VALUE_SET<br>basedata_organization |
| WiNEX-分诊候诊 | triage_role_queue | ROLE_WAITING_INFORMATION<br>VALUE_SET<br>ROLE_WAITING_INFORMATION_ES<br>CLINIC_AREA<br>CLINIC_ROOM<br>CLINIC_DESK<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping<br>ORGANIZATION |
| WiNEX-分诊候诊 | triage_role_queue_action | ROLE_WAITING_ACTION<br>VALUE_SET<br>CLINIC_ROOM<br>CLINIC_DESK<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-排班号源 | outp_schedule_time_segment | OUTP_SCHEDULE_TIME_SEGMENT<br>basedata_organization |
| WiNEX-排班号源 | outp_number_pool | OUTP_NUMBER_POOL<br>ESS_CATEGORY<br>ENC_SUBJ_SERVICE<br>OUTP_ENC_CHARGE_SERVICE<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-排班号源 | outp_number | OUTP_NUMBER<br>basedata_organization |
| WiNEX-排班号源 | outp_substitute | OUTP_SUBSTITUTE<br>ENC_SUBJ_SERVICE<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-排班号源 | outp_schedule | OUTP_SCHEDULE<br>ESS_CATEGORY<br>ENC_SUBJ_SERVICE<br>ORGANIZATION<br>VALUE_SET<br>OUTP_ENC_CHARGE_SERVICE<br>basedata_organization<br>value_mapping |
| WiNEX-排班号源 | outp_schedule_doctor | OUTP_DOCTOR_SCHEDULE<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-门诊就诊 | outp_encounter | OUTPATIENT_ENCOUNTER<br>OUTPATIENT_RECORD<br>EMPLOYEE_INFO<br>ORGANIZATION<br>ENC_SUBJ_SERVICE<br>RESEARCH_PROJECT<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊就诊 | outp_insurance | INSURANCE<br>VALUE_SET<br>OUTPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-门诊就诊 | outp_register | REGISTER<br>EMPLOYEE_INFO<br>ESS_CATEGORY<br>OUTPATIENT_ENCOUNTER<br>APPOINTMENT<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊就诊 | outp_appointment | APPOINTMENT<br>ESS_CATEGORY<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping<br>OUTP_APPOINTMENT_BREAK |
| WiNEX-门诊就诊 | outp_record | OUTPATIENT_RECORD<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊就诊 | outp_contact | OUTPATIENT_CONTACT<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊就诊 | outp_certificate | OUTPAT_CERTIFICATE<br>VALUE_SET<br>SICK_LEAVE_CERTIFICATE<br>CERTIFICATE_DIAGNOSTIC<br>OUTPATIENT_ENCOUNTER<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-门诊就诊 | crm_outp_record | ENCOUNTER_PREMIUM_CUSTOMER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊就诊 | outp_doctor_reception | DOCTOR_RECEPTION<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-门诊诊断 | outp_dx_principal | DIAGNOSIS_PRINCIPAL<br>DIAGNOSIS_ENCOUNTER<br>OUTPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>ORGANIZATION<br>EMPLOYEE_INFO<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-患者信息 | person | PERSON<br>PERSON_AGGREGATE<br>VALUE_SET<br>value_mapping<br>basedata_organization |
| WiNEX-患者信息 | person_address | PERSONAL_ADDRESS<br>VALUE_SET<br>value_mapping<br>basedata_organization |
| WiNEX-患者信息 | person_contact | VALUE_SET<br>PERSONAL_TELECOM<br>BIZ_ROLE_CONTACT<br>ROLE<br>basedata_organization<br>value_mapping |
| WiNEX-患者信息 | person_identification | PERSONAL_IDENTIFICATION<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-患者信息 | person_identity | PERSONAL_IDENTITY<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-患者健康体征 | person_health_condition | ENCOUNTER_HEALTH_STATUS<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping<br>INPAT_HEALTH_CONDITION<br>INPATIENT_ENCOUNTER |
| WiNEX-患者健康史 | person_allergy_hx | PERSONAL_ALLERGY_HISTORY<br>VALUE_SET<br>MEDICINE_ALLERGY_HISTORY<br>NON_MEDICINE_ALLERGY_HISTORY<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-患者健康史 | person_med_allergy_test_hx | MEDICINE_ALLERGY_TEST_HISTORY<br>VALUE_SET<br>EMPLOYEE_INFO<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-手术麻醉安排 | surg_schedule | INP_SURGICAL_PLAN<br>INPATIENT_ENCOUNTER<br>EMPLOYEE_INFO<br>ORGANIZATION<br>VALUE_SET<br>INP_CLINICAL_ORDER_ITEM<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-手术麻醉安排 | surg_anes_schedule | INP_SURGICAL_ANESTHESIA_PLAN<br>CLINICAL_SERVICE<br>INP_SURGICAL_PLAN<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>basedata_organization<br>INPATIENT_ENCOUNTER |
| WiNEX-手术麻醉安排 | surg_operator_schedule | INP_SURGICAL_OPERATOR_PLAN<br>INP_SURGICAL_PLAN<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>INPATIENT_ENCOUNTER |
| WiNEX-手术麻醉安排 | surg_statistic | INP_SURGICAL_PLAN<br>PERSON<br>ORGANIZATION_CORRELATION<br>EMPLOYEE_INFO<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-护理健康教育文书 | chart_main | NHE_ARCHIVE<br>INPATIENT_ENCOUNTER<br>ORGANIZATION<br>EMPLOYEE_INFO<br>VALUE_SET<br>basedata_organization |
| WiNEX-护理文书 | chart_item_value | CHART_ITEM_VALUE<br>INPATIENT_ENCOUNTER<br>NIS_CHART_ITEM<br>NIS_CHART_LIST<br>CHART_MAIN<br>VALUE_SET<br>basedata_organization |
| WiNEX-护理文书 | chart_item_value_vital_sign | CHART_ITEM_VALUE<br>INPATIENT_ENCOUNTER<br>CHART_MAIN<br>VALUE_SET<br>basedata_organization |
| WiNEX-护理文书 | chart_main | CHART_MAIN<br>INPATIENT_ENCOUNTER<br>CHART_MAIN_CLASS<br>NIS_CHART_BASE_TEMPLATE<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-移动护理 | nis_mobile_exec | NIS_MOBILE_EXE<br>INPATIENT_ENCOUNTER<br>EXEC_PLAN<br>NIS_MOBILE_EXE_EXT<br>EMPLOYEE_INFO<br>ORGANIZATION_CORRELATION<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-检查信息 | medtech_ris_report | EXAM_TASK<br>EXAM_ENCOUNTER<br>EXAM_REPORT<br>EXAM_CHARGE_ITEM<br>EXAM_ATTACHMENT<br>EXAM_EQUIPMENT<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>EXAM_CRITICAL_VALUES |
| WiNEX-检查信息 | medtech_ris_report_result | EXAM_REPORT<br>EXAM_TASK<br>EXAM_ENCOUNTER<br>EXAM_REGISTER_ITEM<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization |
| WiNEX-检查信息 | medtech_ris_report_ext | sqlTable |
| WiNEX-检查信息 | medtech_ris_report_picture | EXAM_IMG_RELATIONSHIP<br>EXAM_REPORT<br>EXAM_TASK<br>MODALITY_PERF_PROC_STEP<br>EXAM_ENCOUNTER<br>basedata_organization |
| WiNEX-申请单(新) | surg_req | INP_SURGICAL_PLAN<br>INP_SURGICAL_ANESTHESIA_PLAN<br>INPATIENT_ENCOUNTER<br>INP_SURGICAL_OPERATOR_PLAN<br>INP_CLI_ORDER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping<br>SURGICAL_ORDER_ITEM<br>CLINICAL_ORDER_ITEM<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>PERSON<br>SURGICAL_ANESTHESIA<br>SURGICAL_OPERATOR |
| WiNEX-申请单(新) | medtech_ris_req | INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>CLINICAL_SERVICE<br>CLINICAL_SERVICE_CATEGORY<br>INP_EXAM_ORDER_ITEM_EXAM_ITEM<br>basedata_organization<br>value_mapping<br>EXAM_ORDER_ITEM<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>CLINICAL_ORDER_ITEM<br>PERSON<br>EXAM_ORDER_ITEM_EXAM_ITEM |
| WiNEX-申请单(新) | medtech_lis_req_item | INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>CLINICAL_SERVICE<br>CLINICAL_SERVICE_CATEGORY<br>basedata_organization<br>value_mapping<br>LABTEST_ORDER_ITEM<br>CLINICAL_ORDER_ITEM<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>PERSON |
| WiNEX-申请单(新) | medtech_lis_req | INP_CLI_ORDER_ITEM<br>INP_CLI_ORDER<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>CLINICAL_SERVICE<br>CLINICAL_SERVICE_CATEGORY<br>basedata_organization<br>value_mapping<br>LABTEST_ORDER_ITEM<br>CLINICAL_ORDER_ITEM<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>PERSON |
| WiNEX-申请单(新) | medtech_ris_req_item | INP_CLI_ORDER_ITEM<br>INPATIENT_ENCOUNTER<br>INP_CLI_ORDER<br>CLINICAL_SERVICE<br>CLINICAL_SERVICE_CATEGORY<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping<br>EXAM_ORDER_ITEM<br>CLINICAL_ORDER_ITEM<br>CLINICAL_ORDER<br>OUTPATIENT_ENCOUNTER<br>PERSON |
| WiNEX-住院电子病历 | inp_emr_section | INPATIENT_EMR_SECTION<br>INPATIENT_EMR_SET<br>INPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping<br>VALUE_SET |
| WiNEX-住院电子病历 | inp_emr | INPATIENT_EMR_SET<br>INPATIENT_ENCOUNTER<br>INPATIENT_EMR_RECORD<br>EMR_CLASS<br>EMPLOYEE_INFO<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-住院电子病历 | inp_emr_content | INPATIENT_EMR_SET<br>INP_EMR_ATTACHMENT<br>VALUE_SET<br>INPATIENT_EMR_CONTENT<br>INPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-住院电子病历 | inp_emr_section_de | INP_EMR_SECTION_DATA_ELEMENT<br>INPATIENT_EMR_SET<br>INPATIENT_ENCOUNTER<br>basedata_organization |
| WiNEX-急诊会诊病历 | et_emr | INPATIENT_EMR_SET<br>EMR_CLASS<br>OUTPATIENT_ENCOUNTER<br>EMPLOYEE_INFO<br>VALUE_SET<br>ORGANIZATION<br>basedata_organization<br>value_mapping |
| WiNEX-急诊会诊病历 | et_emr_content | INPATIENT_EMR_SET<br>INP_EMR_ATTACHMENT<br>INPATIENT_EMR_CONTENT<br>OUTPATIENT_ENCOUNTER<br>basedata_organization |
| WiNEX-急诊会诊病历 | et_emr_section | INPATIENT_EMR_SECTION<br>INPATIENT_EMR_SET<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-急诊会诊病历 | et_emr_section_de | INP_EMR_SECTION_DATA_ELEMENT<br>INPATIENT_EMR_SET<br>OUTPATIENT_ENCOUNTER<br>basedata_organization |
| WiNEX-急诊病历 | et_emr | EMG_EMR_SET<br>EMR_CLASS<br>EMG_EMR_RESOURCE<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-急诊病历 | et_emr_content | EMG_EMR_CONTENT<br>EMG_EMR_SET<br>OUTPATIENT_ENCOUNTER<br>EMG_EMR_RESOURCE<br>basedata_organization<br>ORGANIZATION_CORRELATION |
| WiNEX-急诊病历 | et_emr_section | EMG_EMR_SECTION<br>EMG_EMR_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>OUTPATIENT_ENCOUNTER<br>value_mapping<br>VALUE_SET |
| WiNEX-急诊病历 | et_emr_section_de | EMG_EMR_DATA_ELEMENT<br>EMG_EMR_SET<br>VALUE_SET<br>basedata_organization |
| WiNEX-门急诊诊疗信息页 | outp_emr_trtip | OUTP_EMR_TRTIP<br>OUTP_EMR_TRTIP_PERSONAL_ADDR<br>OUTP_EMR_TRTIP_ALLERGY<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门急诊诊疗信息页 | outp_emr_trtip_diag | OUTP_EMR_TRTIP_DIAG<br>OUTP_EMR_TRTIP<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门急诊诊疗信息页 | outp_emr_trtip_surgery | OUTP_EMR_TRTIP_SURGERY<br>OUTP_EMR_TRTIP<br>basedata_organization |
| WiNEX-门急诊诊疗信息页 | outp_emr_trtip_latest_cost | OUTP_EMR_TRTIP_LATEST_COST<br>OUTP_EMR_TRTIP<br>basedata_organization |
| WiNEX-门诊电子病历 | outp_emr | EMR_SET<br>OUTPATIENT_ENCOUNTER<br>EMR_TEMPLATE<br>EMR_TEMPLATE_CLASS<br>CLINICAL_DOCUMENT<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-门诊电子病历 | outp_emr_content | EMR_RECORD_CONTENT<br>EMR_SET<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>value_mapping<br>ORGANIZATION_CORRELATION |
| WiNEX-门诊电子病历 | outp_emr_section | OUTP_EMR_SECTION<br>EMR_SET<br>OUTPATIENT_ENCOUNTER<br>VALUE_SET<br>basedata_organization<br>EMPLOYEE_INFO<br>value_mapping |
| WiNEX-门诊电子病历 | outp_emr_section_de | OUTP_EMR_DATA_ELEMENT<br>EMR_SET<br>OUTPATIENT_ENCOUNTER<br>basedata_organization |
| WiNEX -病案首页 | mahp_chemotherapy | MAHP_DMTS_CHEMOTHERAPY<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_clin_dx | MAHP_DMTS_CLINICAL_DIAGNOSIS<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_clin_surg | MAHP_DMTS_CLINICAL_OPERATION<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_cost | MAHP_DMTS_COST<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_drug_allergen | MAHP_DMTS_DRUG_ALLERGEN<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_encounter | MAHP_DMTS_ENCOUNTER<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_gestation | MAHP_DMTS_GESTATION<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_tumour | MAHP_DMTS_TUMOUR<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_treatment | MAHP_DMTS_TREATMENT<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_icd_dx | MAHP_DMTS_ICD_DIAGNOSIS<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_transfusion | MAHP_DMTS_TRANSFUSION<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_icd_surg | MAHP_DMTS_ICD_OPERATION<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_icu | MAHP_DMTS_ICU<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_referral | MAHP_DMTS_REFERRAL<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_qc | MAHP_DMTS_QC<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_main | MAHP_DMTS_MAIN<br>INPATIENT_ENCOUNTER<br>MAHP_DMTS_PATIENT<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX -病案首页 | mahp_patient | MAHP_DMTS_PATIENT<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_newborn | MAHP_DMTS_NEWBORN<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_medtech | MAHP_DMTS_EXAM<br>MAHP_DMTS_MAIN<br>basedata_organization |
| WiNEX -病案首页 | mahp_extension | MAHP_DMTS_EXTENSION<br>MAHP_DMTS_MAIN<br>MAHP_ELEMENT<br>basedata_organization |
| WiNEX -病案首页 | mahp_appendix | sqlTable |
| WiNEX -病案首页 | mahp_stat_report | sqlTable |
| WiNEX-住院费用 | inp_settlement | INPATIENT_SETTLEMENT<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization<br>value_mapping |
| WiNEX-住院费用 | inp_settlement_detail | INPATIENT_SETTLEMENT_DETAIL<br>INPATIENT_BED_SERVICE<br>CHARGING_ITEM_CATEGORY<br>MEDICAL_SERVICE<br>EMPLOYEE_INFO<br>VALUE_SET<br>ORGANIZATION<br>INSUR_INP_BILL_DETAIL<br>INP_SETTLEMENT_DETAIL_EXT<br>basedata_organization<br>value_mapping |
| WiNEX-住院费用 | inp_bill | INPATIENT_BILL<br>INPATIENT_ENCOUNTER<br>VALUE_SET<br>EMPLOYEE_INFO<br>INPATIENT_BILL_DETAIL<br>basedata_organization<br>value_mapping |
| WiNEX-住院费用 | inp_bill_detail | INPATIENT_BILL_DETAIL<br>INPATIENT_BED_SERVICE<br>CHARGING_ITEM_CATEGORY<br>SUBSTANCE<br>MEDICAL_SERVICE<br>INPATIENT_ENCOUNTER<br>EMPLOYEE_INFO<br>ORGANIZATION<br>INPATIENT_BILL_DETAIL_EXT<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-住院费用 | inp_settlement_payment | SETTLEMENT_PAYMENT<br>MED_INSTI_PAYMENT_METHOD<br>INPATIENT_SETTLEMENT<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-住院费用 | inp_settlement_x_invoice | INP_INVOICE<br>INP_ELECTRONIC_INVOICE_EXT<br>INP_BIZ_SETTLEMENT_INVOICE<br>INPATIENT_SETTLEMENT<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-医保结算单 | insur_settlement_reim_detail | SETTLEMENT_INSUR_REIM_DETAIL<br>SETTLEMENT<br>SETTLEMENT_ENCOUNTER<br>OUTPATIENT_ENCOUNTER<br>basedata_organization<br>VALUE_SET<br>value_mapping<br>ORGANIZATION |
| WiNEX-医保结算单 | insur_settlement_reim_item | SETTLEMENT_INSUR_REIM_ITEM<br>SETTLEMENT_INSUR_REIM_DETAIL<br>SETTLEMENT<br>SETTLEMENT_ENCOUNTER<br>OUTPATIENT_ENCOUNTER<br>basedata_organization |
| WiNEX-医保结算单 | inp_insur_sett_reim_detail | INP_SETT_INSUR_REIM_DETAIL<br>INPATIENT_SETTLEMENT<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization<br>value_mapping<br>VALUE_SET |
| WiNEX-医保结算单 | inp_insur_sett_reim_item | INP_SETT_INSUR_REIM_ITEM<br>INP_SETT_INSUR_REIM_DETAIL<br>INPATIENT_SETTLEMENT<br>INPATIENT_ENCOUNTER<br>ORGANIZATION_CORRELATION<br>basedata_organization |
| WiNEX-费用票据 | outp_invoice | INVOICE<br>VALUE_SET<br>basedata_organization |
| WiNEX-费用票据 | outp_invoice_fin_detail | INVOICE_ISSUE_FINANCE_DETAIL<br>INVOICE<br>VALUE_SET<br>basedata_organization |
| WiNEX-费用票据 | inp_invoice | INP_INVOICE<br>VALUE_SET<br>basedata_organization |
| WiNEX-费用票据 | inp_invoice_fin_detail | INP_INVOICE_ISSUE_FIN_DETAIL<br>INP_INVOICE<br>basedata_organization |
| WiNEX-门诊费用 | outp_settlement | SETTLEMENT<br>CHARGING_WINDOW<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊费用 | outp_settlement_detail | SETTLEMENT_DETAIL<br>CHARGING_ITEM<br>MEDICINE<br>CHARGING_ITEM_CATEGORY<br>MEDICAL_SERVICE<br>OUTPATIENT_ENCOUNTER<br>ORGANIZATION<br>EMPLOYEE_INFO<br>VALUE_SET<br>basedata_organization<br>value_mapping |
| WiNEX-门诊费用 | outp_bill | BILL<br>VALUE_SET<br>BILL_DETAIL<br>OUTPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-门诊费用 | outp_bill_detail | BILL_DETAIL<br>CHARGING_ITEM<br>CHARGING_ITEM_CATEGORY<br>MEDICINE<br>MEDICAL_SERVICE<br>ORGANIZATION<br>VALUE_SET<br>OUTPATIENT_ENCOUNTER<br>basedata_organization<br>value_mapping |
| WiNEX-门诊费用 | outp_svc_purch_order | SERVICE_PURCH_ORDER<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization<br>OUTPATIENT_ENCOUNTER |
| WiNEX-门诊费用 | outp_svc_purch_order_dtl | SERVICE_PURCH_ORDER_DETAIL<br>VALUE_SET<br>basedata_organization |
| WiNEX-统一收费 | uni_charge | CHARGE<br>VALUE_SET<br>EMPLOYEE_INFO<br>basedata_organization |
| WiNEX-统一收费 | uni_payment | PAYMENT<br>MED_INSTI_PAYMENT_METHOD<br>EMPLOYEE_INFO<br>VALUE_SET<br>basedata_organization |
| WiNEX-药品库存 | med_stock_batch | MEDICINE_STOCK_BATCH<br>VALUE_SET<br>basedata_organization |
| WiNEX-药品库存 | med_stock_batch_dtl | MEDICINE_STOCK_BATCH_DETAIL<br>basedata_organization |
| WiNEX-药品库存 | med_stock_batch_prc_trc | MEDICINE_STOCK_BAT_PRICE_TRACE<br>basedata_organization |
| WiNEX-药品库存 | med_stock_batch_trc | MEDICINE_STOCK_BATCH_TRACE<br>VALUE_SET<br>basedata_organization |
| WiNEX-药品库存 | med_pur_stock_in_bill | MED_PURCHASE_STOCK_IN_BILL<br>basedata_organization<br>VALUE_SET |
| WiNEX-药品库存 | med_pur_stock_in_bill_dtl | MED_PURCHASE_STOCK_BILL_DETAIL<br>basedata_organization<br>VALUE_SET |
| WiNEX-科研项目 | gcp_proj_info | RESEARCH_PROJECT<br>VALUE_SET<br>ORGANIZATION<br>EMPLOYEE_INFO<br>basedata_organization |
