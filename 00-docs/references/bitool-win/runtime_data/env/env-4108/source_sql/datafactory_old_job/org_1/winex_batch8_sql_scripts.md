# 作业: winex_batch8 - SQL脚本

共 15 个子作业

## 子作业 1 (job536287665688576 - inpatient_emr_archive)


```sql
select
INPATIENT_EMR_ARCHIVE.INP_EMR_ARCHIVE_ID `inp_emr_archive_id`,
cast(0 as INTEGER) `lake_del_flag`,
now() `lake_modified_at`,
INPATIENT_EMR_ARCHIVE.ARCHIVE_INTERVAL_DAYS `archive_interval_days`,
INPATIENT_EMR_ARCHIVE.ARCHIVE_CONSUMING_HOURS `archive_consuming_hours`,
INPATIENT_EMR_ARCHIVE.ARCHIVE_DELAY_HOURS `archive_delay_hours`,
INPATIENT_EMR_ARCHIVE.RECALL_ARCHIVE_AT `recall_archive_at`,
INPATIENT_EMR_ARCHIVE.ARCHIVE_RECALL_AT `archive_recall_at`,
INPATIENT_EMR_ARCHIVE.MODIFIED_BY `modified_by`,
INPATIENT_EMR_ARCHIVE.CANCEL_ARCHIVE_FLAG `cancel_archive_flag`,
INPATIENT_EMR_ARCHIVE.CREATED_BY `created_by`,
INPATIENT_EMR_ARCHIVE.MODIFIED_AT `modified_at`,
INPATIENT_EMR_ARCHIVE.HOSPITAL_SOID `hospital_soid`,
INPATIENT_EMR_ARCHIVE.DEPT_ID `dept_id`,
INPATIENT_EMR_ARCHIVE.CREATED_AT `created_at`,
INPATIENT_EMR_ARCHIVE.IS_DEL `is_del`,
INPATIENT_EMR_ARCHIVE.EMPLOYEE_ID `employee_id`,
INPATIENT_EMR_ARCHIVE.INP_EMR_ARCHIVED_AT `inp_emr_archived_at`,
INPATIENT_EMR_ARCHIVE.INP_RHB_RECORD_ID `inp_rhb_record_id`,
INPATIENT_EMR_ARCHIVE.INP_EMR_ARCHIVE_STATUS `inp_emr_archive_status`,
INPATIENT_EMR_ARCHIVE.INP_EMR_ARCHIVE_TYPE_CODE `inp_emr_archive_type_code`
from
`INPATIENT_EMR_ARCHIVE` `INPATIENT_EMR_ARCHIVE`
where
INPATIENT_EMR_ARCHIVE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 2 (job536287651667968 - inp_emr_ca_signature_record)


```sql
select
INP_EMR_CA_SIGNATURE_RECORD.INP_EMR_CA_SIGNATURE_RECORD_ID `inp_emr_ca_signature_record_id`,
cast(0 as INTEGER) `lake_del_flag`,
cast(INP_EMR_CA_SIGNATURE_RECORD.SIGNATURE_PATH as STRING) `signature_path`,
now() `lake_modified_at`,
INP_EMR_CA_SIGNATURE_RECORD.SIGN_TYPE_CODE `sign_type_code`,
INP_EMR_CA_SIGNATURE_RECORD.SIGNED_AT `signed_at`,
INP_EMR_CA_SIGNATURE_RECORD.DATA_ELEMENT_GROUP_NO `data_element_group_no`,
INP_EMR_CA_SIGNATURE_RECORD.CREATED_BY `created_by`,
INP_EMR_CA_SIGNATURE_RECORD.MODIFIED_BY `modified_by`,
INP_EMR_CA_SIGNATURE_RECORD.MODIFIED_AT `modified_at`,
INP_EMR_CA_SIGNATURE_RECORD.IS_DEL `is_del`,
INP_EMR_CA_SIGNATURE_RECORD.CREATED_AT `created_at`,
INP_EMR_CA_SIGNATURE_RECORD.SUBMIT_BY_NAME `submit_by_name`,
INP_EMR_CA_SIGNATURE_RECORD.HOSPITAL_SOID `hospital_soid`,
INP_EMR_CA_SIGNATURE_RECORD.EXPERTISE_CONCEPT_ID `expertise_concept_id`,
INP_EMR_CA_SIGNATURE_RECORD.SUBMIT_BY `submit_by`,
cast(INP_EMR_CA_SIGNATURE_RECORD.CA_SIGNATURE_RESPONSE as STRING) `ca_signature_response`,
INP_EMR_CA_SIGNATURE_RECORD.CA_ACTION_CODE `ca_action_code`,
INP_EMR_CA_SIGNATURE_RECORD.CA_SIGNATURE_ID `ca_signature_id`,
INP_EMR_CA_SIGNATURE_RECORD.CA_SUCCESS_FLAG `ca_success_flag`,
INP_EMR_CA_SIGNATURE_RECORD.ENCOUNTER_ID `encounter_id`,
INP_EMR_CA_SIGNATURE_RECORD.INP_EMR_RECORD_ID `inp_emr_record_id`,
INP_EMR_CA_SIGNATURE_RECORD.INP_EMR_SET_ID `inp_emr_set_id`
from
`INP_EMR_CA_SIGNATURE_RECORD` `INP_EMR_CA_SIGNATURE_RECORD`
where
INP_EMR_CA_SIGNATURE_RECORD.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 3 (job536287656427520 - inp_emr_set_esign)


```sql
select
INP_EMR_SET_ESIGN.INP_EMR_SET_ESIGN_ID `inp_emr_set_esign_id`,
now() `lake_modified_at`,
INP_EMR_SET_ESIGN.SIGNED_SOURCE_CODE `signed_source_code`,
cast(0 as INTEGER) `lake_del_flag`,
INP_EMR_SET_ESIGN.DISPLAY_SIGNED_AT `display_signed_at`,
INP_EMR_SET_ESIGN.DIAGNOSIS_GROUP_NO `diagnosis_group_no`,
INP_EMR_SET_ESIGN.MODIFIED_BY `modified_by`,
INP_EMR_SET_ESIGN.DATA_ELEMENT_GROUP_NO `data_element_group_no`,
INP_EMR_SET_ESIGN.SIGNED_CODE `signed_code`,
INP_EMR_SET_ESIGN.MODIFIED_AT `modified_at`,
INP_EMR_SET_ESIGN.CREATED_BY `created_by`,
INP_EMR_SET_ESIGN.HOSPITAL_SOID `hospital_soid`,
INP_EMR_SET_ESIGN.CREATED_AT `created_at`,
INP_EMR_SET_ESIGN.IS_DEL `is_del`,
INP_EMR_SET_ESIGN.EXPERTISE_CODE `expertise_code`,
INP_EMR_SET_ESIGN.SIGNATURE_URL `signature_url`,
INP_EMR_SET_ESIGN.SIGNED_AT `signed_at`,
cast(INP_EMR_SET_ESIGN.ES_DOCTOR_NAME as STRING) `es_doctor_name`,
INP_EMR_SET_ESIGN.ES_DATA_ELEMENT_CONCEPT_ID `es_data_element_concept_id`,
INP_EMR_SET_ESIGN.ES_DOCTOR_NO `es_doctor_no`,
INP_EMR_SET_ESIGN.ES_DOCTOR_ID `es_doctor_id`,
INP_EMR_SET_ESIGN.INP_EMR_SET_ID `inp_emr_set_id`,
INP_EMR_SET_ESIGN.ENCOUNTER_ID `encounter_id`
from
`INP_EMR_SET_ESIGN` `INP_EMR_SET_ESIGN`
where
INP_EMR_SET_ESIGN.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 4 (job536287661146112 - inp_emr_set_quote_cli_order)


```sql
select
INP_EMR_SET_QUOTE_CLI_ORDER.EMR_SET_QUOTE_CLI_ORDER_ID `emr_set_quote_cli_order_id`,
cast(0 as INTEGER) `lake_del_flag`,
INP_EMR_SET_QUOTE_CLI_ORDER.MODIFIED_BY `modified_by`,
now() `lake_modified_at`,
INP_EMR_SET_QUOTE_CLI_ORDER.MODIFIED_AT `modified_at`,
INP_EMR_SET_QUOTE_CLI_ORDER.CREATED_BY `created_by`,
INP_EMR_SET_QUOTE_CLI_ORDER.CREATED_AT `created_at`,
INP_EMR_SET_QUOTE_CLI_ORDER.IS_DEL `is_del`,
INP_EMR_SET_QUOTE_CLI_ORDER.HOSPITAL_SOID `hospital_soid`,
INP_EMR_SET_QUOTE_CLI_ORDER.ORDER_ITEM_ID `order_item_id`,
INP_EMR_SET_QUOTE_CLI_ORDER.ORDER_ID `order_id`,
INP_EMR_SET_QUOTE_CLI_ORDER.ENCOUNTER_ID `encounter_id`,
INP_EMR_SET_QUOTE_CLI_ORDER.INP_EMR_SET_ID `inp_emr_set_id`
from
`INP_EMR_SET_QUOTE_CLI_ORDER` `INP_EMR_SET_QUOTE_CLI_ORDER`
where
INP_EMR_SET_QUOTE_CLI_ORDER.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 5 (job536287641755648 - onc_treatment_order)


```sql
select
ONC_TREATMENT_ORDER.ONC_TREATMENT_ORDER_ID `onc_treatment_order_id`,
cast(0 as INTEGER) `lake_del_flag`,
now() `lake_modified_at`,
ONC_TREATMENT_ORDER.MODIFIED_BY `modified_by`,
ONC_TREATMENT_ORDER.MODIFIED_AT `modified_at`,
ONC_TREATMENT_ORDER.CREATED_BY `created_by`,
ONC_TREATMENT_ORDER.CREATED_AT `created_at`,
ONC_TREATMENT_ORDER.IS_DEL `is_del`,
ONC_TREATMENT_ORDER.HOSPITAL_SOID `hospital_soid`,
ONC_TREATMENT_ORDER.CLI_ORDER_STATUS `cli_order_status`,
cast(ONC_TREATMENT_ORDER.`VERSION` as DECIMAL(38,
0)) `version`,
cast(ONC_TREATMENT_ORDER.EXAM_PURPOSE as STRING) `exam_purpose`,
cast(ONC_TREATMENT_ORDER.NOTES as STRING) `notes`,
cast(ONC_TREATMENT_ORDER.CLINICAL_SUMMARY as STRING) `clinical_summary`,
ONC_TREATMENT_ORDER.EXTERNAL_PROVISION_FLAG `external_provision_flag`,
ONC_TREATMENT_ORDER.DRIP_RATE `drip_rate`,
ONC_TREATMENT_ORDER.DAYS_OF_USE `days_of_use`,
ONC_TREATMENT_ORDER.DRIP_RATE_UNIT_CODE `drip_rate_unit_code`,
cast(ONC_TREATMENT_ORDER.DRIP_RATE_DESC as STRING) `drip_rate_desc`,
ONC_TREATMENT_ORDER.DO_NOT_PRINT_FLAG `do_not_print_flag`,
ONC_TREATMENT_ORDER.FIRST_EXEC_TIME `first_exec_time`,
ONC_TREATMENT_ORDER.FIRST_DAY_EXEC_COUNT `first_day_exec_count`,
ONC_TREATMENT_ORDER.LAST_DAY_EXEC_COUNT `last_day_exec_count`,
ONC_TREATMENT_ORDER.REPEAT_EXEC_CODE `repeat_exec_code`,
ONC_TREATMENT_ORDER.LAST_EXEC_TIME `last_exec_time`,
ONC_TREATMENT_ORDER.RECOMMEND_EXEC_CODE `recommend_exec_code`,
ONC_TREATMENT_ORDER.CLI_ORDER_SCENARIO_CODE `cli_order_scenario_code`,
ONC_TREATMENT_ORDER.EXEC_DEPT_ID `exec_dept_id`,
ONC_TREATMENT_ORDER.EXEC_HOSPITAL_ID `exec_hospital_id`,
ONC_TREATMENT_ORDER.EXEC_HOSPITAL_AREA_ID `exec_hospital_area_id`,
ONC_TREATMENT_ORDER.START_AT `start_at`,
ONC_TREATMENT_ORDER.TERMINATION_REQUESTED_AT `termination_requested_at`,
ONC_TREATMENT_ORDER.ORDER_PERIOD_CODE `order_period_code`,
ONC_TREATMENT_ORDER.FREQ_CODE `freq_code`,
ONC_TREATMENT_ORDER.DOSAGE_ROUTE_CODE `dosage_route_code`,
ONC_TREATMENT_ORDER.ORDER_TYPE_CODE `order_type_code`,
ONC_TREATMENT_ORDER.SEQ_NO `seq_no`,
ONC_TREATMENT_ORDER.ORDER_TEMPLATE_SEQ_NO `order_template_seq_no`,
ONC_TREATMENT_ORDER.CLI_ORDER_REQUISITION_NO `cli_order_requisition_no`,
ONC_TREATMENT_ORDER.NO_GROUPING_FLAG `no_grouping_flag`,
cast(ONC_TREATMENT_ORDER.ORDER_TEMPLATE_NAME as STRING) `order_template_name`,
ONC_TREATMENT_ORDER.TPL_CLINICAL_ORDER_ORDER_ID `tpl_clinical_order_order_id`,
ONC_TREATMENT_ORDER.CLINICAL_ORDER_REQUISITION_ID `clinical_order_requisition_id`,
ONC_TREATMENT_ORDER.CLINICAL_ORDER_TEMPLATE_ID `clinical_order_template_id`,
ONC_TREATMENT_ORDER.CLI_ORDER_ID `cli_order_id`,
ONC_TREATMENT_ORDER.ONC_TREATMENT_COURSE_ID `onc_treatment_course_id`
from
`ONC_TREATMENT_ORDER` `ONC_TREATMENT_ORDER`
where
ONC_TREATMENT_ORDER.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 6 (job536287646642176 - onc_treatment_order_item)


```sql
select
ONC_TREATMENT_ORDER_ITEM.ONC_TREATMENT_ORDER_ITEM_ID `onc_treatment_order_item_id`,
cast(0 as INTEGER) `lake_del_flag`,
ONC_TREATMENT_ORDER_ITEM.CREATED_BY `created_by`,
ONC_TREATMENT_ORDER_ITEM.CREATED_AT `created_at`,
ONC_TREATMENT_ORDER_ITEM.MODIFIED_BY `modified_by`,
now() `lake_modified_at`,
ONC_TREATMENT_ORDER_ITEM.MODIFIED_AT `modified_at`,
cast(ONC_TREATMENT_ORDER_ITEM.COLLECTION_NOTE as STRING) `collection_note`,
ONC_TREATMENT_ORDER_ITEM.IS_DEL `is_del`,
ONC_TREATMENT_ORDER_ITEM.HOSPITAL_SOID `hospital_soid`,
cast(ONC_TREATMENT_ORDER_ITEM.COLLECTION_TIME_REQ as STRING) `collection_time_req`,
ONC_TREATMENT_ORDER_ITEM.TREATMENT_METHOD_CODE `treatment_method_code`,
ONC_TREATMENT_ORDER_ITEM.PHYSIOLOGICAL_PERIOD_CODE `physiological_period_code`,
ONC_TREATMENT_ORDER_ITEM.PARENT_EXAM_ITEM_CATEGORY_ID `parent_exam_item_category_id`,
ONC_TREATMENT_ORDER_ITEM.COLLECTION_METHOD_CODE `collection_method_code`,
ONC_TREATMENT_ORDER_ITEM.SPECI_CODE `speci_code`,
cast(ONC_TREATMENT_ORDER_ITEM.SPECI_DESC as STRING) `speci_desc`,
ONC_TREATMENT_ORDER_ITEM.EXAM_ITEM_CATEGORY_ID `exam_item_category_id`,
ONC_TREATMENT_ORDER_ITEM.RESERVED_DRUG_FLAG `reserved_drug_flag`,
ONC_TREATMENT_ORDER_ITEM.DESENSITIZAT_FLAG `desensitizat_flag`,
ONC_TREATMENT_ORDER_ITEM.FOR_SKIN_TEST_USE_FLAG `for_skin_test_use_flag`,
ONC_TREATMENT_ORDER_ITEM.AST_FREE_FLAG `ast_free_flag`,
ONC_TREATMENT_ORDER_ITEM.SELF_ADMINISTRATION_FLAG `self_administration_flag`,
ONC_TREATMENT_ORDER_ITEM.AST_NEEDED_FLAG `ast_needed_flag`,
ONC_TREATMENT_ORDER_ITEM.FASTING_FLAG `fasting_flag`,
ONC_TREATMENT_ORDER_ITEM.SELF_PROVIDED_FLAG `self_provided_flag`,
ONC_TREATMENT_ORDER_ITEM.DRUG_USE_INTENTION_CODE `drug_use_intention_code`,
ONC_TREATMENT_ORDER_ITEM.PSYCHOTROPICS_CODE `psychotropics_code`,
ONC_TREATMENT_ORDER_ITEM.ANTIBACTRL_LEVEL_CODE `antibactrl_level_code`,
ONC_TREATMENT_ORDER_ITEM.LINKAGE_FLAG `linkage_flag`,
ONC_TREATMENT_ORDER_ITEM.EXEC_RULE_ID `exec_rule_id`,
ONC_TREATMENT_ORDER_ITEM.NUTRITION_CATEGORY_CODE `nutrition_category_code`,
ONC_TREATMENT_ORDER_ITEM.URGENT_FLAG `urgent_flag`,
ONC_TREATMENT_ORDER_ITEM.DO_NOT_CHARGE_FLAG `do_not_charge_flag`,
ONC_TREATMENT_ORDER_ITEM.ONC_VAR_DOSAGE_FLAG `onc_var_dosage_flag`,
cast(ONC_TREATMENT_ORDER_ITEM.ADVICE as STRING) `advice`,
ONC_TREATMENT_ORDER_ITEM.BLIND_STATE_NO `blind_state_no`,
ONC_TREATMENT_ORDER_ITEM.ONC_VAR_DOSAGE `onc_var_dosage`,
ONC_TREATMENT_ORDER_ITEM.PRESCRIBED_UNIT_CONV_FACTOR `prescribed_unit_conv_factor`,
ONC_TREATMENT_ORDER_ITEM.REF_COST `ref_cost`,
ONC_TREATMENT_ORDER_ITEM.PRESCRIBED_QTY `prescribed_qty`,
ONC_TREATMENT_ORDER_ITEM.PRESCRIBED_UNIT_CODE `prescribed_unit_code`,
ONC_TREATMENT_ORDER_ITEM.REF_PRICE `ref_price`,
ONC_TREATMENT_ORDER_ITEM.DOSAGE_CONV_FACTOR `dosage_conv_factor`,
ONC_TREATMENT_ORDER_ITEM.MINIMAL_DOSAGE_UNIT_CODE `minimal_dosage_unit_code`,
ONC_TREATMENT_ORDER_ITEM.STORAGE_ID `storage_id`,
ONC_TREATMENT_ORDER_ITEM.MINIMAL_DOSAGE `minimal_dosage`,
ONC_TREATMENT_ORDER_ITEM.DOSE `dose`,
ONC_TREATMENT_ORDER_ITEM.DOSE_UNIT_CODE `dose_unit_code`,
ONC_TREATMENT_ORDER_ITEM.STORAGE_HOSPITAL_AREA_ID `storage_hospital_area_id`,
cast(ONC_TREATMENT_ORDER_ITEM.GOODS_NAME as STRING) `goods_name`,
ONC_TREATMENT_ORDER_ITEM.GOODS_NO `goods_no`,
ONC_TREATMENT_ORDER_ITEM.GOODS_ID `goods_id`,
cast(ONC_TREATMENT_ORDER_ITEM.ORDER_ITEM_CONTENT as STRING) `order_item_content`,
cast(ONC_TREATMENT_ORDER_ITEM.GOODS_SPEC as STRING) `goods_spec`,
ONC_TREATMENT_ORDER_ITEM.CS_TYPE_CODE `cs_type_code`,
cast(ONC_TREATMENT_ORDER_ITEM.CS_SET_NAME as STRING) `cs_set_name`,
ONC_TREATMENT_ORDER_ITEM.PINYIN `pinyin`,
cast(ONC_TREATMENT_ORDER_ITEM.CS_NAME as STRING) `cs_name`,
ONC_TREATMENT_ORDER_ITEM.CS_SET_ID `cs_set_id`,
ONC_TREATMENT_ORDER_ITEM.WUBI `wubi`,
ONC_TREATMENT_ORDER_ITEM.CS_NO `cs_no`,
ONC_TREATMENT_ORDER_ITEM.SEQ_NO `seq_no`,
ONC_TREATMENT_ORDER_ITEM.TPL_CLINICAL_ORDER_ITEM_ID `tpl_clinical_order_item_id`,
ONC_TREATMENT_ORDER_ITEM.CS_ID `cs_id`,
ONC_TREATMENT_ORDER_ITEM.ONC_TREATMENT_ORDER_ID `onc_treatment_order_id`
from
`ONC_TREATMENT_ORDER_ITEM` `ONC_TREATMENT_ORDER_ITEM`
where
ONC_TREATMENT_ORDER_ITEM.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 7 (job531340974956544 - pe_ex_question)


```sql
select
PE_EX_QUESTION.PE_EX_QUESTION_ID `pe_ex_question_id`,
PE_EX_QUESTION.PERSON_ID `person_id`,
cast(PE_EX_QUESTION.PE_QUESTION_TITLE as STRING) `pe_question_title`,
PE_EX_QUESTION.ENCOUNTER_ID `encounter_id`,
PE_EX_QUESTION.COMPLETE_AT `complete_at`,
PE_EX_QUESTION.HOSPITAL_SOID `hospital_soid`,
PE_EX_QUESTION.MODIFIED_AT `modified_at`,
PE_EX_QUESTION.IS_DEL `is_del`,
PE_EX_QUESTION.SOURCE_CODE `source_code`,
PE_EX_QUESTION.CREATED_AT `created_at`,
PE_EX_QUESTION.CREATED_BY `created_by`,
PE_EX_QUESTION.MODIFIED_BY `modified_by`,
PE_EX_QUESTION.PE_APPOINTMENT_ID `pe_appointment_id`,
PE_EX_QUESTION.PE_QUESTION_SCORE `pe_question_score`,
PE_EX_QUESTION.QUESTION_TYPE_CODE `question_type_code`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`PE_EX_QUESTION` `PE_EX_QUESTION`
where
PE_EX_QUESTION.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 8 (job531346616975360 - pe_followup_plan)


```sql
select
PE_FOLLOWUP_PLAN.PE_FOLLOWUP_PLAN_ID `pe_followup_plan_id`,
PE_FOLLOWUP_PLAN.ENCOUNTER_ID `encounter_id`,
cast(PE_FOLLOWUP_PLAN.FOLLOWUP_DOC_NAME as STRING) `followup_doc_name`,
PE_FOLLOWUP_PLAN.FOLLOWUP_DOC_ID `followup_doc_id`,
PE_FOLLOWUP_PLAN.FOLLOWUP_TYPE `followup_type`,
PE_FOLLOWUP_PLAN.FIRST_FOLLOWUP_AT `first_followup_at`,
PE_FOLLOWUP_PLAN.FOLLOWUP_PROMPT_AT `followup_prompt_at`,
PE_FOLLOWUP_PLAN.FOLLOWUP_PLAN_COUNT `followup_plan_count`,
PE_FOLLOWUP_PLAN.FOLLOWUP_PLAN_STATUS `followup_plan_status`,
PE_FOLLOWUP_PLAN.FOLLOWUP_PLAN_DAYS `followup_plan_days`,
cast(PE_FOLLOWUP_PLAN.ABNORMAL_RESULT_CONTENT as STRING) `abnormal_result_content`,
cast(PE_FOLLOWUP_PLAN.CRITICAL_VALUE as STRING) `critical_value`,
PE_FOLLOWUP_PLAN.CREATED_AT `created_at`,
cast(PE_FOLLOWUP_PLAN.MEMO as STRING) `memo`,
PE_FOLLOWUP_PLAN.HOSPITAL_SOID `hospital_soid`,
PE_FOLLOWUP_PLAN.IS_DEL `is_del`,
PE_FOLLOWUP_PLAN.CREATED_BY `created_by`,
PE_FOLLOWUP_PLAN.MODIFIED_AT `modified_at`,
PE_FOLLOWUP_PLAN.FOLLOWUP_PLAN_DAYS_UNIT_CODE `followup_plan_days_unit_code`,
PE_FOLLOWUP_PLAN.MODIFIED_BY `modified_by`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`PE_FOLLOWUP_PLAN` `PE_FOLLOWUP_PLAN`
where
PE_FOLLOWUP_PLAN.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 9 (job531346621362176 - pe_order_item)


```sql
select
PE_ORDER_ITEM.PE_ORDER_ITEM_ID `pe_order_item_id`,
cast(PE_ORDER_ITEM.PE_ITEM_NAME as STRING) `pe_item_name`,
PE_ORDER_ITEM.ENCOUNTER_ID `encounter_id`,
PE_ORDER_ITEM.PE_RIS_REPORT_ID `pe_ris_report_id`,
PE_ORDER_ITEM.PE_ITEM_ID `pe_item_id`,
PE_ORDER_ITEM.PE_ORDER_ID `pe_order_id`,
PE_ORDER_ITEM.PE_ITEM_STATUS_CODE `pe_item_status_code`,
PE_ORDER_ITEM.PE_ITEM_CATEGORY_ID `pe_item_category_id`,
PE_ORDER_ITEM.PE_ITEM_TYPE_CODE `pe_item_type_code`,
PE_ORDER_ITEM.LOGGING_DOC_ID `logging_doc_id`,
PE_ORDER_ITEM.EXAM_AT `exam_at`,
PE_ORDER_ITEM.PE_ITEM_COMPLETE_TYPE_CODE `pe_item_complete_type_code`,
PE_ORDER_ITEM.LOGGING_DOC_NO `logging_doc_no`,
cast(PE_ORDER_ITEM.EXAM_DOC_NO as STRING) `exam_doc_no`,
cast(PE_ORDER_ITEM.EXAM_DOC_NAME as STRING) `exam_doc_name`,
PE_ORDER_ITEM.EXAM_DOC_ID `exam_doc_id`,
cast(PE_ORDER_ITEM.LOGGING_DOC_NAME as STRING) `logging_doc_name`,
PE_ORDER_ITEM.LOGGING_AT `logging_at`,
cast(PE_ORDER_ITEM.REVIEW_DOC_NO as STRING) `review_doc_no`,
PE_ORDER_ITEM.AUXILIARY_EXAM_DOC_NO `auxiliary_exam_doc_no`,
PE_ORDER_ITEM.REVIEW_DOC_ID `review_doc_id`,
PE_ORDER_ITEM.AUXILIARY_EXAM_DOC_NAME `auxiliary_exam_doc_name`,
PE_ORDER_ITEM.REVIEW_AT `review_at`,
PE_ORDER_ITEM.AUXILIARY_EXAM_DOC_ID `auxiliary_exam_doc_id`,
cast(PE_ORDER_ITEM.LABTEST_BARCODE_NO as STRING) `labtest_barcode_no`,
PE_ORDER_ITEM.POSTIVE_FLAG `postive_flag`,
cast(PE_ORDER_ITEM.PE_COMMENT as STRING) `pe_comment`,
cast(PE_ORDER_ITEM.REVIEW_DOC_NAME as STRING) `review_doc_name`,
cast(PE_ORDER_ITEM.MEDTECH_REPORT_NO as STRING) `medtech_report_no`,
PE_ORDER_ITEM.SPEC_STATUS `spec_status`,
PE_ORDER_ITEM.MEDTECH_RPT_ID `medtech_rpt_id`,
PE_ORDER_ITEM.SEQ_NO `seq_no`,
cast(PE_ORDER_ITEM.MEDTECH_RPT_TYPE_NAME as STRING) `medtech_rpt_type_name`,
PE_ORDER_ITEM.MEDTECH_RPT_TYPE_ID `medtech_rpt_type_id`,
cast(PE_ORDER_ITEM.ABANDON_REASON as STRING) `abandon_reason`,
PE_ORDER_ITEM.POSTPONED_TO `postponed_to`,
PE_ORDER_ITEM.QC_REVIEW_STATUS `qc_review_status`,
PE_ORDER_ITEM.QC_DOC_ID `qc_doc_id`,
PE_ORDER_ITEM.QC_UNQUALIFIED_FLAG `qc_unqualified_flag`,
cast(PE_ORDER_ITEM.REJECT_COMMENT as STRING) `reject_comment`,
PE_ORDER_ITEM.PE_REVIEW_STATUS `pe_review_status`,
PE_ORDER_ITEM.QC_DOC_NO `qc_doc_no`,
PE_ORDER_ITEM.HOSPITAL_SOID `hospital_soid`,
PE_ORDER_ITEM.QC_REVIEW_AT `qc_review_at`,
cast(PE_ORDER_ITEM.QC_UNQUALIFIED_COMMENT as STRING) `qc_unqualified_comment`,
PE_ORDER_ITEM.QC_DOC_NAME `qc_doc_name`,
PE_ORDER_ITEM.IS_DEL `is_del`,
PE_ORDER_ITEM.CREATED_AT `created_at`,
PE_ORDER_ITEM.MODIFIED_BY `modified_by`,
PE_ORDER_ITEM.PE_COMMENT_AUTO_FLAG `pe_comment_auto_flag`,
PE_ORDER_ITEM.MODIFIED_AT `modified_at`,
PE_ORDER_ITEM.CREATED_BY `created_by`,
PE_ORDER_ITEM.REVIEW_REIECT_FLAG `review_reiect_flag`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`PE_ORDER_ITEM` `PE_ORDER_ITEM`
where
PE_ORDER_ITEM.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 10 (job531346626523136 - pe_person)


```sql
select
PE_PERSON.PERSON_ID `person_id`,
cast(PE_PERSON.FULL_NAME as STRING) `full_name`,
PE_PERSON.GENDER_CODE `gender_code`,
cast(PE_PERSON.SECOND_NAME as STRING) `second_name`,
PE_PERSON.BIRTH_DATE `birth_date`,
PE_PERSON.IDCARD_NO `idcard_no`,
PE_PERSON.MED_CARD_NO `med_card_no`,
PE_PERSON.HEALTH_CARD_NO `health_card_no`,
PE_PERSON.CARD_NO `card_no`,
PE_PERSON.PHONE_NO `phone_no`,
PE_PERSON.OMRN `omrn`,
cast(PE_PERSON.PAT_EMAIL as STRING) `pat_email`,
PE_PERSON.MARITAL_STATUS_CODE `marital_status_code`,
PE_PERSON.NATION_CODE `nation_code`,
PE_PERSON.NATIONALITY_CODE `nationality_code`,
PE_PERSON.PINYIN `pinyin`,
PE_PERSON.RELIGION_CODE `religion_code`,
PE_PERSON.PORTRAIT_URL `portrait_url`,
PE_PERSON.WUBI `wubi`,
cast(PE_PERSON.ADDR_DETAIL as STRING) `addr_detail`,
PE_PERSON.OCCUPATION_CODE `occupation_code`,
PE_PERSON.PROFESSIONAL_TITLE_CODE `professional_title_code`,
PE_PERSON.DOCUMENT_TYPE_CODE `document_type_code`,
PE_PERSON.MPI `mpi`,
PE_PERSON.EMPLOYEE_NO `employee_no`,
PE_PERSON.PERSONNEL_CATEGORY_CODE `personnel_category_code`,
PE_PERSON.REAL_NAME_AUTH_LEVEL_CODE `real_name_auth_level_code`,
PE_PERSON.CREATION_CHANNEL_CODE `creation_channel_code`,
PE_PERSON.PREMIUM_CUSTOMER_FLAG `premium_customer_flag`,
PE_PERSON.HIS_PATIENT_ID `his_patient_id`,
PE_PERSON.EDUCATION_CODE `education_code`,
PE_PERSON.HUMAN_SPECIES_CODE `human_species_code`,
PE_PERSON.LANGUAGE_CODE `language_code`,
PE_PERSON.LEADER_NO `leader_no`,
PE_PERSON.SCORE `score`,
PE_PERSON.HOSPITAL_SOID `hospital_soid`,
PE_PERSON.CONTACT_COUNTRY_CODE `contact_country_code`,
PE_PERSON.IS_DEL `is_del`,
cast(PE_PERSON.MEMO as STRING) `memo`,
PE_PERSON.CONTACT_POSTAL_NO `contact_postal_no`,
PE_PERSON.CREATED_AT `created_at`,
PE_PERSON.MODIFIED_AT `modified_at`,
PE_PERSON.MODIFIED_BY `modified_by`,
PE_PERSON.SECOND_TELEPHONE_NO `second_telephone_no`,
PE_PERSON.CREATED_BY `created_by`,
cast(PE_PERSON.PE_DISEASE_HISTORY as STRING) `pe_disease_history`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`PE_PERSON` `PE_PERSON`
where
PE_PERSON.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 11 (job531346630844416 - pe_report)


```sql
select
PE_REPORT.PE_REPORT_ID `pe_report_id`,
PE_REPORT.ASSIGN_DOCTOR_ID `assign_doctor_id`,
PE_REPORT.ENCOUNTER_ID `encounter_id`,
PE_REPORT.FIST_SUMMARY_DATE `fist_summary_date`,
PE_REPORT.ASSIGN_AT `assign_at`,
PE_REPORT.PRE_SUMMARY_STATUS `pre_summary_status`,
cast(PE_REPORT.PRE_SUMMARY_COMMENT as STRING) `pre_summary_comment`,
cast(PE_REPORT.PRE_SUMMARY_DOC_NO as STRING) `pre_summary_doc_no`,
PE_REPORT.PRE_SUMMARY_DOC_ID `pre_summary_doc_id`,
PE_REPORT.PRE_SUMMARY_AT `pre_summary_at`,
cast(PE_REPORT.PRE_SUMMARY_DOC_NAME as STRING) `pre_summary_doc_name`,
PE_REPORT.SUMMARY_DOC_ID `summary_doc_id`,
PE_REPORT.VERIFY_DOC_ID `verify_doc_id`,
cast(PE_REPORT.SUMMARY_DOC_NAME as STRING) `summary_doc_name`,
cast(PE_REPORT.SUMMARY_DOC_NO as STRING) `summary_doc_no`,
cast(PE_REPORT.VERIFY_DOC_NO as STRING) `verify_doc_no`,
cast(PE_REPORT.VERIFY_DOC_NAME as STRING) `verify_doc_name`,
cast(PE_REPORT.VERIFY_COMMENT as STRING) `verify_comment`,
PE_REPORT.REVIEW_DOC_NO `review_doc_no`,
cast(PE_REPORT.REVIEW_DOC_NAME as STRING) `review_doc_name`,
PE_REPORT.REVIEW_DOC_ID `review_doc_id`,
PE_REPORT.REJECT_COMMENT `reject_comment`,
PE_REPORT.PE_REVIEW_AT `pe_review_at`,
PE_REPORT.REJECT_STATUS `reject_status`,
cast(PE_REPORT.PE_SUGGESTION as STRING) `pe_suggestion`,
cast(PE_REPORT.PE_HEPATITIS_SUMMARY as STRING) `pe_hepatitis_summary`,
cast(PE_REPORT.PE_SUMMARY as STRING) `pe_summary`,
PE_REPORT.PE_SUMMARY_AT `pe_summary_at`,
PE_REPORT.PE_VERIFY_AT `pe_verify_at`,
cast(PE_REPORT.PE_HEPATITIS_SUGGESTION as STRING) `pe_hepatitis_suggestion`,
cast(PE_REPORT.PE_CONCLUSION as STRING) `pe_conclusion`,
PE_REPORT.REPORT_PRINT_STATUS `report_print_status`,
PE_REPORT.REPORT_PRINT_OPERATOR_ID `report_print_operator_id`,
PE_REPORT.REPORT_PRINT_COUNT `report_print_count`,
PE_REPORT.REPORT_PRINT_DATE `report_print_date`,
cast(PE_REPORT.REPORT_PRINT_OPERATOR_NAME as STRING) `report_print_operator_name`,
PE_REPORT.REPORT_DELIVER_STATUS `report_deliver_status`,
PE_REPORT.REPORT_DELIVER_OPERATOR_ID `report_deliver_operator_id`,
cast(PE_REPORT.REPORT_DELIVER_OPERATOR_NAME as STRING) `report_deliver_operator_name`,
PE_REPORT.REPORT_UPLOAD_DATE `report_upload_date`,
PE_REPORT.REPORT_DELIVER_DATE `report_deliver_date`,
PE_REPORT.REPORT_UPLOAD_OPERATOR_ID `report_upload_operator_id`,
cast(PE_REPORT.REPORT_DELIVER_MEMO as STRING) `report_deliver_memo`,
PE_REPORT.REPORT_UPLOAD_STATUS `report_upload_status`,
cast(PE_REPORT.REPORT_UPLOAD_OPERATOR_NAME as STRING) `report_upload_operator_name`,
PE_REPORT.REPORT_SIGN_STATUS `report_sign_status`,
PE_REPORT.REPORT_NEED_PRINT_FLAG `report_need_print_flag`,
cast(PE_REPORT.REPORT_SIGN_OPERATOR_NAME as STRING) `report_sign_operator_name`,
PE_REPORT.REPORT_NEED_EXPRESS_FLAG `report_need_express_flag`,
PE_REPORT.REPORT_SIGN_OPERATOR_ID `report_sign_operator_id`,
PE_REPORT.REPORT_SIGN_DATE `report_sign_date`,
PE_REPORT.REPORT_EXPRESS_DATE `report_express_date`,
PE_REPORT.REPORT_EXPRESSED_FLAG `report_expressed_flag`,
cast(PE_REPORT.REPORT_EXPRESS_OPERATOR_NAME as STRING) `report_express_operator_name`,
cast(PE_REPORT.REPORT_EXPRESS_ADDR as STRING) `report_express_addr`,
PE_REPORT.REPORT_EXPRESS_OPERATOR_ID `report_express_operator_id`,
cast(PE_REPORT.REPORT_EXPRESS_TEL as STRING) `report_express_tel`,
cast(PE_REPORT.PDF_RELEASE_URL as STRING) `pdf_release_url`,
PE_REPORT.PDF_RELEASE_FLAG `pdf_release_flag`,
PE_REPORT.PDF_RELEASE_AT `pdf_release_at`,
cast(PE_REPORT.REPORT_EXPRESS_RECIPIENT as STRING) `report_express_recipient`,
cast(PE_REPORT.REPORT_EXPRESS_NUMBER as STRING) `report_express_number`,
cast(PE_REPORT.REPORT_MEMO as STRING) `report_memo`,
PE_REPORT.INTERPRET_DOC_NO `interpret_doc_no`,
PE_REPORT.INTERPRET_AT `interpret_at`,
PE_REPORT.INTERPRET_DURATION `interpret_duration`,
PE_REPORT.INTERPRET_DOC_ID `interpret_doc_id`,
cast(PE_REPORT.INTERPRET_DOC_NAME as STRING) `interpret_doc_name`,
PE_REPORT.INTERPRET_TYPE_CODE `interpret_type_code`,
PE_REPORT.CREATED_AT `created_at`,
PE_REPORT.INTERPRET_STATUS_CODE `interpret_status_code`,
cast(PE_REPORT.INTERPRET_CONTENT as STRING) `interpret_content`,
PE_REPORT.IS_DEL `is_del`,
PE_REPORT.HOSPITAL_SOID `hospital_soid`,
PE_REPORT.MODIFIED_AT `modified_at`,
PE_REPORT.OVERDUE_FLAG `overdue_flag`,
PE_REPORT.MODIFIED_BY `modified_by`,
PE_REPORT.REPORT_REVIEW_DOC_ID `report_review_doc_id`,
PE_REPORT.REPORT_REVIEW_FLAG `report_review_flag`,
PE_REPORT.CREATED_BY `created_by`,
PE_REPORT.REPORT_RECEIVE_TYPE_CODE `report_receive_type_code`,
PE_REPORT.REPORT_REVIEW_AT `report_review_at`,
cast(PE_REPORT.REPORT_REVIEW_DOC_NAME as STRING) `report_review_doc_name`,
cast(PE_REPORT.PRE_SUMMARY_MEMO as STRING) `pre_summary_memo`,
cast(0 as INTEGER) `lake_del_flag`,
now() `lake_modified_at`,
PE_REPORT.REPORT_EXPORT_FLAG `report_export_flag`,
PE_REPORT.PRE_SUMMARY_CANCEL_FLAG `pre_summary_cancel_flag`
from
`PE_REPORT` `PE_REPORT`
where
PE_REPORT.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 12 (job531346635358208 - pe_ris_report)


```sql
select
PE_RIS_REPORT.PE_RIS_REPORT_ID `pe_ris_report_id`,
cast(PE_RIS_REPORT.PE_RIS_REPORT_NAME as STRING) `pe_ris_report_name`,
PE_RIS_REPORT.ENCOUNTER_ID `encounter_id`,
cast(PE_RIS_REPORT.EXAM_POSITION as STRING) `exam_position`,
cast(PE_RIS_REPORT.EXAM_FINDINGS as STRING) `exam_findings`,
cast(PE_RIS_REPORT.EXAM_RESULT as STRING) `exam_result`,
cast(PE_RIS_REPORT.EXAM_DATA_RECORD as STRING) `exam_data_record`,
cast(PE_RIS_REPORT.MEDTECH_REPORT_NO as STRING) `medtech_report_no`,
cast(PE_RIS_REPORT.EXAM_PURPOSE as STRING) `exam_purpose`,
PE_RIS_REPORT.INSPECTION_AT `inspection_at`,
PE_RIS_REPORT.INSPECTION_OPERATOR_ID `inspection_operator_id`,
cast(PE_RIS_REPORT.INSPECTION_OPERATOR_NAME as STRING) `inspection_operator_name`,
cast(PE_RIS_REPORT.INSPECTION_OPERATOR_NO as STRING) `inspection_operator_no`,
PE_RIS_REPORT.REVIEW_AT `review_at`,
PE_RIS_REPORT.REVIEW_DOC_ID `review_doc_id`,
cast(PE_RIS_REPORT.REVIEW_DOC_NO as STRING) `review_doc_no`,
PE_RIS_REPORT.MEDTECH_RPT_TYPE_ID `medtech_rpt_type_id`,
cast(PE_RIS_REPORT.MEDTECH_RPT_TYPE_NO as STRING) `medtech_rpt_type_no`,
PE_RIS_REPORT.RELEASED_AT `released_at`,
cast(PE_RIS_REPORT.REVIEW_DOC_NAME as STRING) `review_doc_name`,
PE_RIS_REPORT.IMPORT_AT `import_at`,
cast(PE_RIS_REPORT.MEDTECH_RPT_TYPE_NAME as STRING) `medtech_rpt_type_name`,
PE_RIS_REPORT.CRITICAL_FLAG `critical_flag`,
PE_RIS_REPORT.HOSPITAL_SOID `hospital_soid`,
PE_RIS_REPORT.IS_DEL `is_del`,
PE_RIS_REPORT.POSTIVE_FLAG `postive_flag`,
PE_RIS_REPORT.MODIFIED_AT `modified_at`,
PE_RIS_REPORT.CREATED_AT `created_at`,
now() `lake_modified_at`,
PE_RIS_REPORT.CREATED_BY `created_by`,
PE_RIS_REPORT.MODIFIED_BY `modified_by`,
cast(0 as INTEGER) `lake_del_flag`
from
`PE_RIS_REPORT` `PE_RIS_REPORT`
where
PE_RIS_REPORT.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 13 (job531346644848640 - register)


```sql
select
REGISTER.REGISTER_ID `register_id`,
REGISTER.ENCOUNTER_ID `encounter_id`,
REGISTER.BIZ_RESOURCE_ID `biz_resource_id`,
REGISTER.ESS_CHANNEL_ID `ess_channel_id`,
REGISTER.SERVICE_CHANNEL_ID `service_channel_id`,
REGISTER.ADDITIONAL_NUMBER_FLAG `additional_number_flag`,
REGISTER.BIZ_RESOURCE_NO `biz_resource_no`,
REGISTER.ENC_LAG_PAY_FLAG `enc_lag_pay_flag`,
REGISTER.INIT_VISIT_FLAG `init_visit_flag`,
REGISTER.ESS_CATEGORY_ID `ess_category_id`,
REGISTER.CS_CHANNEL_TYPE_CODE `cs_channel_type_code`,
REGISTER.ENC_SERVICE_LEVEL_CODE `enc_service_level_code`,
REGISTER.ENC_FREE_TYPE_CODE `enc_free_type_code`,
REGISTER.ENCOUNTER_CHARGE_STATUS `encounter_charge_status`,
cast(REGISTER.FREE_CHARGE_REASON as STRING) `free_charge_reason`,
REGISTER.REGISTERED_AT `registered_at`,
REGISTER.CANCEL_SERVICE_CHANNEL_ID `cancel_service_channel_id`,
REGISTER.CANCEL_METHOD_CODE `cancel_method_code`,
REGISTER.CANCEL_CS_CHANNEL_TYPE_CODE `cancel_cs_channel_type_code`,
REGISTER.REGISTERING_OPERATOR_ID `registering_operator_id`,
REGISTER.CANCELING_OPERATOR_ID `canceling_operator_id`,
REGISTER.REGISTERED_EXPIRED_AT `registered_expired_at`,
REGISTER.CANCELED_AT `canceled_at`,
cast(REGISTER.VISIT_LOCATION as STRING) `visit_location`,
cast(REGISTER.CANCEL_REASON as STRING) `cancel_reason`,
REGISTER.ORIGINAL_INPAT_ENCOUNTER_ID `original_inpat_encounter_id`,
REGISTER.CHECKED_IN_OPERATOR_ID `checked_in_operator_id`,
REGISTER.CHECKED_IN_AT `checked_in_at`,
REGISTER.HOSPITAL_SOID `hospital_soid`,
REGISTER.IS_DEL `is_del`,
REGISTER.CREATED_AT `created_at`,
REGISTER.MODIFIED_AT `modified_at`,
REGISTER.REFERENCE_BY `reference_by`,
REGISTER.CANCEL_TYPE_CODE `cancel_type_code`,
REGISTER.ENC_SERVICE_LEVEL_DES `enc_service_level_des`,
REGISTER.ENC_CHARGE_SERVICE_ID `enc_charge_service_id`,
REGISTER.REGISTERING_ESS_CHANNEL_ID `registering_ess_channel_id`,
REGISTER.BACK_NUM_APPLY_STATUS `back_num_apply_status`,
REGISTER.CANCEL_METHOD_DES `cancel_method_des`,
REGISTER.CS_CHANNEL_TYPE_DES `cs_channel_type_des`,
REGISTER.ENCOUNTER_CHARGE_STATUS_DES `encounter_charge_status_des`,
REGISTER.ENC_FREE_TYPE_DES `enc_free_type_des`,
REGISTER.CANCEL_CS_CHANNEL_TYPE_DES `cancel_cs_channel_type_des`,
REGISTER.CANCEL_TYPE_DES `cancel_type_des`,
REGISTER.EXPIRED_AT_CHANGE_REASON_CODE `expired_at_change_reason_code`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`REGISTER` `REGISTER`
where
REGISTER.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 14 (job531346649477120 - settlement)


```sql
select
SETTLEMENT.SETTLEMENT_ID `settlement_id`,
SETTLEMENT.SETTLEMENT_BATCH_ID `settlement_batch_id`,
SETTLEMENT.PERSONAL_IDENTITY_ID `personal_identity_id`,
SETTLEMENT.STATEMENT_ID `statement_id`,
SETTLEMENT.BILL_ID `bill_id`,
cast(SETTLEMENT.BILL_TYPE_DISPLAY as STRING) `bill_type_display`,
SETTLEMENT.CHRG_WIN_ID `chrg_win_id`,
SETTLEMENT.BILL_TYPE_CODE `bill_type_code`,
SETTLEMENT.IDENTITY_NO `identity_no`,
SETTLEMENT.POS_CODE `pos_code`,
SETTLEMENT.VALID_FLAG `valid_flag`,
SETTLEMENT.CREATED_AT `created_at`,
SETTLEMENT.MODIFIED_AT `modified_at`,
SETTLEMENT.HOSPITAL_SOID `hospital_soid`,
SETTLEMENT.IS_DEL `is_del`,
SETTLEMENT.BIZ_ROLE_ID `biz_role_id`,
SETTLEMENT.SETTLEMENT_SEQ_NO `settlement_seq_no`,
SETTLEMENT.PERSON_ID `person_id`,
SETTLEMENT.INSURANCE_REIMBURSE_TYPE_CODE `insurance_reimburse_type_code`,
SETTLEMENT.CHARGE_ID `charge_id`,
SETTLEMENT.SETTLEMENT_STATUS `settlement_status`,
SETTLEMENT.SETTLEMENT_RETAIL_AMOUNT `settlement_retail_amount`,
SETTLEMENT.SETTLEMENT_STANDARD_AMOUNT `settlement_standard_amount`,
SETTLEMENT.SETTLEMENT_DISCOUNT_AMOUNT `settlement_discount_amount`,
SETTLEMENT.SETTLEMENT_ACCOUNT_STATUS `settlement_account_status`,
SETTLEMENT.SETL_SUBJ_ROUNDING_AMOUNT `setl_subj_rounding_amount`,
SETTLEMENT.SETTLEMENT_INSUR_REIM_AMOUNT `settlement_insur_reim_amount`,
SETTLEMENT.POST_INSUR_REIM_DEDUCTION_FLAG `post_insur_reim_deduction_flag`,
SETTLEMENT.CREATE_EMPLOYEE_NO `create_employee_no`,
SETTLEMENT.REFUND_SETTLEMENT_ID `refund_settlement_id`,
SETTLEMENT.SETTLEMENT_ROUNDING_AMOUNT `settlement_rounding_amount`,
SETTLEMENT.SETTLEMENT_SELF_PAYING_AMOUNT `settlement_self_paying_amount`,
SETTLEMENT.CREATED_BY `created_by`,
SETTLEMENT.PAYMENT_SETTLED_BY `payment_settled_by`,
SETTLEMENT.PAYMENT_SETTLED_EMPLOYEE_NO `payment_settled_employee_no`,
SETTLEMENT.POS_CPT_ID `pos_cpt_id`,
SETTLEMENT.SETTLEMENT_BOOK_KEPT_TYPE_CODE `settlement_book_kept_type_code`,
SETTLEMENT.SETTLEMENT_ROUNDING_BALANCE `settlement_rounding_balance`,
SETTLEMENT.SETTLED_AT `settled_at`,
SETTLEMENT.SETTLEMENT_BOOK_KEPT_BATCH_ID `settlement_book_kept_batch_id`,
SETTLEMENT.BILL_TYPE_CPT_ID `bill_type_cpt_id`,
SETTLEMENT.SETTLEMENT_STATUS_CPT_ID `settlement_status_cpt_id`,
SETTLEMENT.INSURANCE_REIM_TYPE_CPT_ID `insurance_reim_type_cpt_id`,
SETTLEMENT.OUTP_BOOK_KEPT_RULE_ID `outp_book_kept_rule_id`,
SETTLEMENT.SETTLEMENT_BOOK_KEPT_STATUS `settlement_book_kept_status`,
SETTLEMENT.GUARANTOR_PARTY_ID `guarantor_party_id`,
SETTLEMENT.SETL_ACCOUNT_STATUS_CPT_ID `setl_account_status_cpt_id`,
SETTLEMENT.INTERFACE_DEVELOPER_REG_ID `interface_developer_reg_id`,
SETTLEMENT.REFUND_PURPOSE_CODE `refund_purpose_code`,
cast(SETTLEMENT.SETTLEMENT_STATUS_DISPLAY as STRING) `settlement_status_display`,
SETTLEMENT.CHARGING_HOSPITAL_ID `charging_hospital_id`,
cast(SETTLEMENT.SETL_ACCOUNT_STATUS_DISPLAY as STRING) `setl_account_status_display`,
SETTLEMENT.MERGE_SETTLEMENT_FLAG `merge_settlement_flag`,
SETTLEMENT.DEDUCTIBLE_FLAG `deductible_flag`,
SETTLEMENT.TXN_TERMINAL_NO `txn_terminal_no`,
SETTLEMENT.IP_ADDRESS `ip_address`,
SETTLEMENT.MAC_ADDRESS `mac_address`,
SETTLEMENT.INVOICE_ID `invoice_id`,
cast(SETTLEMENT.SETTLE_GENERATION_TYPE_DISPLAY as STRING) `settle_generation_type_display`,
SETTLEMENT.APPROTION_INVOICE_IDS `approtion_invoice_ids`,
SETTLEMENT.SETTLE_GENERATION_TYPE_CODE `settle_generation_type_code`,
SETTLEMENT.START_SETTLED_AT `start_settled_at`,
SETTLEMENT.CREATED_DEPT_ID `created_dept_id`,
SETTLEMENT.INSURANCE_REIMBURSE_TYPE_DES `insurance_reimburse_type_des`,
SETTLEMENT.SETTLE_DETAIL_ROUNDING_BALANCE `settle_detail_rounding_balance`,
SETTLEMENT.CREATED_DEPT_NAME `created_dept_name`,
SETTLEMENT.SETTLE_BEFORE_SALES_RET_AMT `settle_before_sales_ret_amt`,
SETTLEMENT.MED_INSUR_ORG_ID `med_insur_org_id`,
SETTLEMENT.SETTLEMENT_DATA_SOURCE_DISPLAY `settlement_data_source_display`,
SETTLEMENT.CREATED_DEPT_NO `created_dept_no`,
SETTLEMENT.REFUND_PURPOSE_DES `refund_purpose_des`,
SETTLEMENT.POS_DES `pos_des`,
SETTLEMENT.SETT_BOOK_KEPT_STATUS_DES `sett_book_kept_status_des`,
SETTLEMENT.INTERNET_BUY_FLAG `internet_buy_flag`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`,
SETTLEMENT.MEMO `memo`
from
`SETTLEMENT` `SETTLEMENT`
where
SETTLEMENT.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 15 (job531346653990912 - settlement_detail)


```sql
select
SETTLEMENT_DETAIL.SETTLEMENT_DETAIL_ID `settlement_detail_id`,
SETTLEMENT_DETAIL.SERVICE_PURCH_ORDER_ID `service_purch_order_id`,
SETTLEMENT_DETAIL.SETTLEMENT_ID `settlement_id`,
SETTLEMENT_DETAIL.BILL_DETAIL_ID `bill_detail_id`,
SETTLEMENT_DETAIL.COMMODITY_TYPE_CODE `commodity_type_code`,
SETTLEMENT_DETAIL.COMMODITY_NO `commodity_no`,
SETTLEMENT_DETAIL.COMMODITY_ID `commodity_id`,
SETTLEMENT_DETAIL.ENCOUNTER_ID `encounter_id`,
SETTLEMENT_DETAIL.SERVICE_PURCH_ORDER_DETAIL_ID `service_purch_order_detail_id`,
cast(SETTLEMENT_DETAIL.COMMODITY_NAME_CHINESE as STRING) `commodity_name_chinese`,
SETTLEMENT_DETAIL.COMMODITY_PACK_UNIT_ID `commodity_pack_unit_id`,
cast(SETTLEMENT_DETAIL.COMMODITY_SPEC as STRING) `commodity_spec`,
cast(SETTLEMENT_DETAIL.COMMODITY_PACK_UNIT_DESC as STRING) `commodity_pack_unit_desc`,
SETTLEMENT_DETAIL.COMMODITY_UNIT_CODE `commodity_unit_code`,
SETTLEMENT_DETAIL.RETAIL_PRICE_DENOMINATOR `retail_price_denominator`,
SETTLEMENT_DETAIL.RETAIL_PRICE_NUMERATOR `retail_price_numerator`,
SETTLEMENT_DETAIL.SELF_PAYING_FLAG `self_paying_flag`,
SETTLEMENT_DETAIL.STANDARD_AMOUNT `standard_amount`,
SETTLEMENT_DETAIL.DISCOUNT_PRICE `discount_price`,
SETTLEMENT_DETAIL.STANDARD_PRICE `standard_price`,
SETTLEMENT_DETAIL.RETAIL_PRICE `retail_price`,
SETTLEMENT_DETAIL.STANDARD_PRICE_ID `standard_price_id`,
SETTLEMENT_DETAIL.RETAIL_QTY `retail_qty`,
SETTLEMENT_DETAIL.DISCOUNT_AMOUNT `discount_amount`,
SETTLEMENT_DETAIL.RETAIL_AMOUNT `retail_amount`,
SETTLEMENT_DETAIL.RETAIL_ROUNDING_BALANCE `retail_rounding_balance`,
SETTLEMENT_DETAIL.PRICE_DEFINITION_ID `price_definition_id`,
SETTLEMENT_DETAIL.PRICE_CLASS_CODE `price_class_code`,
SETTLEMENT_DETAIL.CHARGING_ITEM_CATEGORY_ID `charging_item_category_id`,
SETTLEMENT_DETAIL.COST_CENTER_DEPT_ID `cost_center_dept_id`,
SETTLEMENT_DETAIL.PRESCRIBING_DOC_TEAM_ID `prescribing_doc_team_id`,
SETTLEMENT_DETAIL.EXEC_DEPT_ID `exec_dept_id`,
SETTLEMENT_DETAIL.REFUND_SETTLEMENT_DETAIL_ID `refund_settlement_detail_id`,
SETTLEMENT_DETAIL.COMMODITY_PRESCRIBED_QTY `commodity_prescribed_qty`,
SETTLEMENT_DETAIL.MS_ID `ms_id`,
SETTLEMENT_DETAIL.IS_DEL `is_del`,
SETTLEMENT_DETAIL.CLI_ORDER_ITEM_ID `cli_order_item_id`,
SETTLEMENT_DETAIL.HOSPITAL_SOID `hospital_soid`,
SETTLEMENT_DETAIL.CREATED_AT `created_at`,
SETTLEMENT_DETAIL.TOTAL_QUANTITY `total_quantity`,
SETTLEMENT_DETAIL.CLI_ORDER_ID `cli_order_id`,
SETTLEMENT_DETAIL.COMMODITY_TYPE_CPT_ID `commodity_type_cpt_id`,
SETTLEMENT_DETAIL.PRESCRIBING_DEPT_ID `prescribing_dept_id`,
SETTLEMENT_DETAIL.MODIFIED_AT `modified_at`,
SETTLEMENT_DETAIL.PRESCRIBED_BY `prescribed_by`,
SETTLEMENT_DETAIL.PRESCRIBING_DOCTOR_ID `prescribing_doctor_id`,
SETTLEMENT_DETAIL.BASIC_PACK_UNIT_CODE `basic_pack_unit_code`,
SETTLEMENT_DETAIL.INSUR_LIMIT_ROUNDING_BALANCE `insur_limit_rounding_balance`,
SETTLEMENT_DETAIL.RETAIL_PRICE_UNIT_FACTOR `retail_price_unit_factor`,
SETTLEMENT_DETAIL.NON_UPLOAD_INSUR_FLAG `non_upload_insur_flag`,
SETTLEMENT_DETAIL.INSURANCE_LIMIT_PRICE `insurance_limit_price`,
SETTLEMENT_DETAIL.INSURANCE_LIMIT_AMOUNT `insurance_limit_amount`,
cast(SETTLEMENT_DETAIL.LOCAL_PRODUCT_NAME as STRING) `local_product_name`,
SETTLEMENT_DETAIL.INSUR_REIM_LEVEL_CODE `insur_reim_level_code`,
SETTLEMENT_DETAIL.LOCAL_PRODUCT_NO `local_product_no`,
cast(SETTLEMENT_DETAIL.NATIONAL_CATALOG_PRODUCT_NAME as STRING) `national_catalog_product_name`,
SETTLEMENT_DETAIL.NATIONAL_CATALOG_PRODUCT_NO `national_catalog_product_no`,
SETTLEMENT_DETAIL.INSUR_REIM_RATIO `insur_reim_ratio`,
SETTLEMENT_DETAIL.PRESCRIBING_HOSPITAL_ID `prescribing_hospital_id`,
SETTLEMENT_DETAIL.EXEC_HOSPITAL_ID `exec_hospital_id`,
SETTLEMENT_DETAIL.MIN_PACK_UNIT_CONV_FLAG `min_pack_unit_conv_flag`,
SETTLEMENT_DETAIL.EXEC_HOSPITAL_SOID `exec_hospital_soid`,
SETTLEMENT_DETAIL.AFTER_INSUR_RULE_DIS_AMOUNT `after_insur_rule_dis_amount`,
SETTLEMENT_DETAIL.COST_CENTER_HOSPITAL_ID `cost_center_hospital_id`,
SETTLEMENT_DETAIL.BEFORE_DISCOUNT_AMOUNT `before_discount_amount`,
SETTLEMENT_DETAIL.AFTER_INSUR_CASHIER_DIS_AMOUNT `after_insur_cashier_dis_amount`,
cast(SETTLEMENT_DETAIL.EXEC_DEPT_LOC_DESC as STRING) `exec_dept_loc_desc`,
SETTLEMENT_DETAIL.EXEC_DEPT_WIN_ID `exec_dept_win_id`,
cast(SETTLEMENT_DETAIL.EXEC_DEPT_WIN_DESC as STRING) `exec_dept_win_desc`,
SETTLEMENT_DETAIL.EXEC_DEPT_LOC_ID `exec_dept_loc_id`,
SETTLEMENT_DETAIL.BEFORE_SALES_RETAIL_AMOUNT `before_sales_retail_amount`,
SETTLEMENT_DETAIL.BEFORE_SALES_RETAIL_PRICE `before_sales_retail_price`,
SETTLEMENT_DETAIL.PRESCRIBING_DOCTOR_NO `prescribing_doctor_no`,
SETTLEMENT_DETAIL.COMMODITY_TYPE_DES `commodity_type_des`,
SETTLEMENT_DETAIL.PRICE_CLASS_DES `price_class_des`,
SETTLEMENT_DETAIL.PRESCRIBING_DOC_TEAM_NAME `prescribing_doc_team_name`,
SETTLEMENT_DETAIL.PRESCRIBED_BY_NO `prescribed_by_no`,
SETTLEMENT_DETAIL.COST_CENTER_DEPT_NAME `cost_center_dept_name`,
SETTLEMENT_DETAIL.INSUR_CATALOG_TYPE_CODE `insur_catalog_type_code`,
SETTLEMENT_DETAIL.PRESCRIBING_DEPT_NAME `prescribing_dept_name`,
SETTLEMENT_DETAIL.INSUR_REIM_LEVEL_NAME `insur_reim_level_name`,
SETTLEMENT_DETAIL.PRESCRIBING_DEPT_NO `prescribing_dept_no`,
SETTLEMENT_DETAIL.PRESCRIBED_BY_NAME `prescribed_by_name`,
SETTLEMENT_DETAIL.EXEC_DEPT_NAME `exec_dept_name`,
SETTLEMENT_DETAIL.PRESCRIBING_DOCTOR_NAME `prescribing_doctor_name`,
SETTLEMENT_DETAIL.COST_CENTER_DEPT_NO `cost_center_dept_no`,
SETTLEMENT_DETAIL.EXEC_DEPT_NO `exec_dept_no`,
SETTLEMENT_DETAIL.PRESCRIBING_DOC_TEAM_NO `prescribing_doc_team_no`,
SETTLEMENT_DETAIL.INTERNET_BUY_FLAG `internet_buy_flag`,
SETTLEMENT_DETAIL.DISCOUNT_INTERFACE_ID `discount_interface_id`,
SETTLEMENT_DETAIL.DISCOUNT_BATCH_SERIAL_NUM `discount_batch_serial_num`,
SETTLEMENT_DETAIL.PRICING_CLASS_SETTING_ID `pricing_class_setting_id`,
SETTLEMENT_DETAIL.DISCOUNT_BATCH_NO `discount_batch_no`,
SETTLEMENT_DETAIL.PRICING_CLASS_CODE `pricing_class_code`,
SETTLEMENT_DETAIL.PRICING_CLASS_DES `pricing_class_des`,
SETTLEMENT_DETAIL.ORIGINAL_COMMODITY_RETAIL_PRICE `original_commodity_retail_price`,
SETTLEMENT_DETAIL.ORIGINAL_COMMODITY_ID `original_commodity_id`,
SETTLEMENT_DETAIL.ORIGINAL_COMMODITY_RETAIL_QTY `original_commodity_retail_qty`,
cast(0 as INTEGER) `lake_del_flag`,
now() `lake_modified_at`
from
`SETTLEMENT_DETAIL` `SETTLEMENT_DETAIL`
where
SETTLEMENT_DETAIL.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

