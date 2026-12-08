# 作业: winex_batch7 - SQL脚本

共 15 个子作业

## 子作业 1 (job536287080525824 - exec_action_record)


```sql
select
EXEC_ACTION_RECORD.EXEC_ACTION_RECORD_ID `exec_action_record_id`,
now() `lake_modified_at`,
EXEC_ACTION_RECORD.INSTRUCTOR_OPERATED_BY `instructor_operated_by`,
cast(0 as INTEGER) `lake_del_flag`,
EXEC_ACTION_RECORD.VERIFIED_AT `verified_at`,
EXEC_ACTION_RECORD.MODIFIED_AT `modified_at`,
EXEC_ACTION_RECORD.CREATED_AT `created_at`,
EXEC_ACTION_RECORD.HOSPITAL_SOID `hospital_soid`,
EXEC_ACTION_RECORD.IS_DEL `is_del`,
EXEC_ACTION_RECORD.OPERATED_BY `operated_by`,
EXEC_ACTION_RECORD.DEPT_ID `dept_id`,
EXEC_ACTION_RECORD.VERIFIED_BY `verified_by`,
EXEC_ACTION_RECORD.WARD_ID `ward_id`,
EXEC_ACTION_RECORD.OPERATED_AT `operated_at`,
EXEC_ACTION_RECORD.BIZ_EVENT_ID `biz_event_id`,
EXEC_ACTION_RECORD.EXEC_ACTION_TYPE_CODE `exec_action_type_code`
from
`EXEC_ACTION_RECORD` `EXEC_ACTION_RECORD`
where
EXEC_ACTION_RECORD.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 2 (job536287085649920 - exec_plan_result)


```sql
select
EXEC_PLAN_RESULT.EXEC_PLAN_RESULT_ID `exec_plan_result_id`,
cast(0 as INTEGER) `lake_del_flag`,
EXEC_PLAN_RESULT.MODIFIED_AT `modified_at`,
EXEC_PLAN_RESULT.REQUEST_SOURCE_CODE `request_source_code`,
now() `lake_modified_at`,
EXEC_PLAN_RESULT.IS_DEL `is_del`,
EXEC_PLAN_RESULT.CREATED_AT `created_at`,
EXEC_PLAN_RESULT.EXEC_PLAN_RESULT_STATUS `exec_plan_result_status`,
EXEC_PLAN_RESULT.BILLING_STATUS `billing_status`,
EXEC_PLAN_RESULT.HOSPITAL_SOID `hospital_soid`,
EXEC_PLAN_RESULT.EXEC_PLAN_ID `exec_plan_id`,
EXEC_PLAN_RESULT.EXEC_PLAN_TYPE_CODE `exec_plan_type_code`,
EXEC_PLAN_RESULT.EXEC_ORDER_TYPE_CODE `exec_order_type_code`,
EXEC_PLAN_RESULT.EXEC_ORDER_ITEM_ID `exec_order_item_id`,
EXEC_PLAN_RESULT.EXEC_ORDER_ID `exec_order_id`,
EXEC_PLAN_RESULT.LINKAGE_ID `linkage_id`,
EXEC_PLAN_RESULT.EXEC_REVOKE_ID `exec_revoke_id`,
EXEC_PLAN_RESULT.EXEC_ACTION_RECORD_ID `exec_action_record_id`
from
`EXEC_PLAN_RESULT` `EXEC_PLAN_RESULT`
where
EXEC_PLAN_RESULT.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 3 (job536287090237440 - medtech_report_clinical_order)


```sql
select
MEDTECH_REPORT_CLINICAL_ORDER.MEDTECH_RPT_CLI_ORDER_ID `medtech_rpt_cli_order_id`,
cast(0 as INTEGER) `lake_del_flag`,
MEDTECH_REPORT_CLINICAL_ORDER.CLI_ORDER_REQUISITION_NO `cli_order_requisition_no`,
now() `lake_modified_at`,
MEDTECH_REPORT_CLINICAL_ORDER.ARCHIVE_ENCOUNTER_ID `archive_encounter_id`,
MEDTECH_REPORT_CLINICAL_ORDER.MODIFIED_AT `modified_at`,
MEDTECH_REPORT_CLINICAL_ORDER.ARCHIVE_TAG_FLAG `archive_tag_flag`,
MEDTECH_REPORT_CLINICAL_ORDER.ARCHIVE_TAG_TIME `archive_tag_time`,
MEDTECH_REPORT_CLINICAL_ORDER.ARCHIVE_TAG_BY `archive_tag_by`,
MEDTECH_REPORT_CLINICAL_ORDER.CREATED_AT `created_at`,
MEDTECH_REPORT_CLINICAL_ORDER.EXEC_ORDER_PLAN_ID `exec_order_plan_id`,
MEDTECH_REPORT_CLINICAL_ORDER.EXEC_PLAN_ID `exec_plan_id`,
MEDTECH_REPORT_CLINICAL_ORDER.EXEC_ORDER_ID `exec_order_id`,
MEDTECH_REPORT_CLINICAL_ORDER.HOSPITAL_SOID `hospital_soid`,
MEDTECH_REPORT_CLINICAL_ORDER.IS_DEL `is_del`,
MEDTECH_REPORT_CLINICAL_ORDER.MEDTECH_RPT_ID `medtech_rpt_id`
from
`MEDTECH_REPORT_CLINICAL_ORDER` `MEDTECH_REPORT_CLINICAL_ORDER`
where
MEDTECH_REPORT_CLINICAL_ORDER.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 4 (job536287099625472 - medtech_report_type)


```sql
select
MEDTECH_REPORT_TYPE.MEDTECH_RPT_TYPE_ID `medtech_rpt_type_id`,
cast(0 as INTEGER) `lake_del_flag`,
MEDTECH_REPORT_TYPE.DISPALY_ORI_REPORT_FLAG `dispaly_ori_report_flag`,
now() `lake_modified_at`,
MEDTECH_REPORT_TYPE.SEQ_NO `seq_no`,
MEDTECH_REPORT_TYPE.REPEAT_SEND_METHOD `repeat_send_method`,
MEDTECH_REPORT_TYPE.MODIFIED_AT `modified_at`,
MEDTECH_REPORT_TYPE.IS_DEL `is_del`,
MEDTECH_REPORT_TYPE.CREATED_AT `created_at`,
MEDTECH_REPORT_TYPE.HOSPITAL_SOID `hospital_soid`,
MEDTECH_REPORT_TYPE.CHECK_REVOKE_STATUS_FLAG `check_revoke_status_flag`,
MEDTECH_REPORT_TYPE.APPLICATION_VERSION_NO `application_version_no`,
cast(MEDTECH_REPORT_TYPE.CHECK_RULES as STRING) `check_rules`,
cast(MEDTECH_REPORT_TYPE.MEMO as STRING) `memo`,
MEDTECH_REPORT_TYPE.THIRD_PARTY_INTEGRATION_FLAG `third_party_integration_flag`,
cast(MEDTECH_REPORT_TYPE.REPORT_INVOKED_URL as STRING) `report_invoked_url`,
MEDTECH_REPORT_TYPE.ENABLED_FLAG `enabled_flag`,
MEDTECH_REPORT_TYPE.ORG_NO `org_no`,
MEDTECH_REPORT_TYPE.REPORT_INVOKED_METHOD_CODE `report_invoked_method_code`,
cast(MEDTECH_REPORT_TYPE.ORG_NAME as STRING) `org_name`,
cast(MEDTECH_REPORT_TYPE.SYS_NAME as STRING) `sys_name`,
MEDTECH_REPORT_TYPE.ORG_ID `org_id`,
MEDTECH_REPORT_TYPE.MEDTECH_CLASS_CODE `medtech_class_code`,
MEDTECH_REPORT_TYPE.CLASSIF_CODE `classif_code`,
MEDTECH_REPORT_TYPE.SYS_NO `sys_no`,
MEDTECH_REPORT_TYPE.WUBI `wubi`,
MEDTECH_REPORT_TYPE.PINYIN `pinyin`,
cast(MEDTECH_REPORT_TYPE.EXT_MEDTECH_REPORT_TYPE_NAME as STRING) `ext_medtech_report_type_name`,
MEDTECH_REPORT_TYPE.EXT_MEDTECH_REPORT_TYPE_NO `ext_medtech_report_type_no`,
cast(MEDTECH_REPORT_TYPE.MEDTECH_RPT_TYPE_ALIAS as STRING) `medtech_rpt_type_alias`,
cast(MEDTECH_REPORT_TYPE.MEDTECH_RPT_TYPE_NO as STRING) `medtech_rpt_type_no`,
cast(MEDTECH_REPORT_TYPE.MEDTECH_RPT_TYPE_NAME as STRING) `medtech_rpt_type_name`
from
`MEDTECH_REPORT_TYPE` `MEDTECH_REPORT_TYPE`
where
MEDTECH_REPORT_TYPE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 5 (job531340790874112 - nis_chart_base_template)


```sql
select
NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_ID `chart_template_id`,
NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_NO `chart_template_no`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_NAME as STRING) `chart_template_name`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_SHOW_NAME as STRING) `chart_template_show_name`,
NIS_CHART_BASE_TEMPLATE.SHORTCUT `shortcut`,
NIS_CHART_BASE_TEMPLATE.WUBI `wubi`,
NIS_CHART_BASE_TEMPLATE.PINYIN `pinyin`,
NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_STATUS `chart_template_status`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_NOTE as STRING) `chart_template_note`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_DESC as STRING) `chart_template_desc`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_SCRIPT as STRING) `chart_template_script`,
NIS_CHART_BASE_TEMPLATE.BELONG_CHART_TEMPLATE_ID `belong_chart_template_id`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_WIDTH_STYLE as STRING) `chart_template_width_style`,
NIS_CHART_BASE_TEMPLATE.CHART_SYNC_TYPE_CODE `chart_sync_type_code`,
NIS_CHART_BASE_TEMPLATE.SEQ_NO `seq_no`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_REFER_FORMAT as STRING) `chart_template_refer_format`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_PRINT_PAGE_SET as STRING) `chart_print_page_set`,
NIS_CHART_BASE_TEMPLATE.CHART_LANGUAGE `chart_language`,
NIS_CHART_BASE_TEMPLATE.HOSPITAL_SOID `hospital_soid`,
NIS_CHART_BASE_TEMPLATE.CREATED_BY `created_by`,
NIS_CHART_BASE_TEMPLATE.CREATED_AT `created_at`,
NIS_CHART_BASE_TEMPLATE.IS_DEL `is_del`,
NIS_CHART_BASE_TEMPLATE.MODIFIED_AT `modified_at`,
NIS_CHART_BASE_TEMPLATE.MODIFIED_BY `modified_by`,
cast(NIS_CHART_BASE_TEMPLATE.CHART_TEMP_REFER_FORMAT_BLOB as STRING) `chart_temp_refer_format_blob`,
now() `lake_modified_at`,
NIS_CHART_BASE_TEMPLATE.CHART_TEMPLATE_SYNC_FLAG `chart_template_sync_flag`,
cast(0 as INTEGER) `lake_del_flag`
from
`NIS_CHART_BASE_TEMPLATE` `NIS_CHART_BASE_TEMPLATE`
where
NIS_CHART_BASE_TEMPLATE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 6 (job531346575536128 - nis_inspection)


```sql
select
NIS_INSPECTION.NIS_INSPECTION_ID `nis_inspection_id`,
NIS_INSPECTION.ENCOUNTER_ID `encounter_id`,
NIS_INSPECTION.NIS_INSPECTION_DAILY_ID `nis_inspection_daily_id`,
NIS_INSPECTION.BIZ_ROLE_ID `biz_role_id`,
NIS_INSPECTION.INSPECTION_WARD_ID `inspection_ward_id`,
NIS_INSPECTION.INSPECTED_AT `inspected_at`,
NIS_INSPECTION.NURS_LV_CODE `nurs_lv_code`,
NIS_INSPECTION.INSPECTED_BY `inspected_by`,
cast(NIS_INSPECTION.BED_NO as STRING) `bed_no`,
NIS_INSPECTION.INSPECTION_MODE_CODE `inspection_mode_code`,
NIS_INSPECTION.HOSPITAL_SOID `hospital_soid`,
NIS_INSPECTION.CREATED_AT `created_at`,
NIS_INSPECTION.IS_DEL `is_del`,
NIS_INSPECTION.INSPECTION_NOTE `inspection_note`,
cast(NIS_INSPECTION.MEMO as STRING) `memo`,
NIS_INSPECTION.MODIFIED_AT `modified_at`,
NIS_INSPECTION.CREATED_BY `created_by`,
NIS_INSPECTION.MODIFIED_BY `modified_by`,
NIS_INSPECTION.NIS_INSPECTION_PLAN_ID `nis_inspection_plan_id`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`NIS_INSPECTION` `NIS_INSPECTION`
where
NIS_INSPECTION.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 7 (job536287094870016 - nis_mobile_blood_exe)


```sql
select
NIS_MOBILE_BLOOD_EXE.NIS_MOBILE_BLOOD_EXE_ID `nis_mobile_blood_exe_id`,
NIS_MOBILE_BLOOD_EXE.DESTROYED_BY `destroyed_by`,
NIS_MOBILE_BLOOD_EXE.DESTROYED_AT `destroyed_at`,
NIS_MOBILE_BLOOD_EXE.BATCH_OPERATION_ID `batch_operation_id`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`,
NIS_MOBILE_BLOOD_EXE.DESTROY_TYPE_NO `destroy_type_no`,
cast(NIS_MOBILE_BLOOD_EXE.BLOOD_MATCH_RESULT as STRING) `blood_match_result`,
cast(NIS_MOBILE_BLOOD_EXE.BLOOD_TYPE_REVIEW as STRING) `blood_type_review`,
cast(NIS_MOBILE_BLOOD_EXE.ANTI_SCREEN as STRING) `anti_screen`,
cast(NIS_MOBILE_BLOOD_EXE.BLOOD_MATCH_METHOD as STRING) `blood_match_method`,
NIS_MOBILE_BLOOD_EXE.BLOOD_MATCHED_AT `blood_matched_at`,
NIS_MOBILE_BLOOD_EXE.RECEIVED_INSTRUCTOR_BY `received_instructor_by`,
NIS_MOBILE_BLOOD_EXE.REVOKE_REASON `revoke_reason`,
cast(NIS_MOBILE_BLOOD_EXE.PAT_RH_TYPE_DESC as STRING) `pat_rh_type_desc`,
NIS_MOBILE_BLOOD_EXE.SEND_BLOOD_BY `send_blood_by`,
NIS_MOBILE_BLOOD_EXE.PAT_ABO_TYPE_DESC `pat_abo_type_desc`,
NIS_MOBILE_BLOOD_EXE.TRANSFUSED_INSTRUCTOR_BY `transfused_instructor_by`,
NIS_MOBILE_BLOOD_EXE.TEST_AT `test_at`,
NIS_MOBILE_BLOOD_EXE.TRANSFER2_BY `transfer2_by`,
NIS_MOBILE_BLOOD_EXE.TRANSFUSED_OUT_TIME_RESON `transfused_out_time_reson`,
NIS_MOBILE_BLOOD_EXE.TRANSFER_AT `transfer_at`,
NIS_MOBILE_BLOOD_EXE.OUTP_CERT_ID `outp_cert_id`,
NIS_MOBILE_BLOOD_EXE.HOSPITAL_SOID `hospital_soid`,
NIS_MOBILE_BLOOD_EXE.APPLY_NO `apply_no`,
NIS_MOBILE_BLOOD_EXE.TRANSFER_BY `transfer_by`,
NIS_MOBILE_BLOOD_EXE.MODIFIED_AT `modified_at`,
NIS_MOBILE_BLOOD_EXE.CREATED_BY `created_by`,
NIS_MOBILE_BLOOD_EXE.MODIFIED_BY `modified_by`,
NIS_MOBILE_BLOOD_EXE.CREATED_AT `created_at`,
NIS_MOBILE_BLOOD_EXE.IS_DEL `is_del`,
cast(NIS_MOBILE_BLOOD_EXE.RECYCLE_DESC as STRING) `recycle_desc`,
cast(NIS_MOBILE_BLOOD_EXE.DELIVER_BY_NAME as STRING) `deliver_by_name`,
NIS_MOBILE_BLOOD_EXE.WARD_ID `ward_id`,
NIS_MOBILE_BLOOD_EXE.BLOOD_BATCH_NO `blood_batch_no`,
cast(NIS_MOBILE_BLOOD_EXE.RECEIVE_DESC as STRING) `receive_desc`,
NIS_MOBILE_BLOOD_EXE.RECYCLED_AT `recycled_at`,
NIS_MOBILE_BLOOD_EXE.END_CHECK_BY `end_check_by`,
NIS_MOBILE_BLOOD_EXE.RECYCLED_BY `recycled_by`,
NIS_MOBILE_BLOOD_EXE.ENDED_BY `ended_by`,
NIS_MOBILE_BLOOD_EXE.ENDED_AT `ended_at`,
NIS_MOBILE_BLOOD_EXE.RECEIVED_BY `received_by`,
NIS_MOBILE_BLOOD_EXE.RECEIVE_CHECK_BY `receive_check_by`,
NIS_MOBILE_BLOOD_EXE.TRANSFUSE_CHECK_BY `transfuse_check_by`,
NIS_MOBILE_BLOOD_EXE.TRANSFUSED_BY `transfused_by`,
NIS_MOBILE_BLOOD_EXE.TRANSFUSED_AT `transfused_at`,
NIS_MOBILE_BLOOD_EXE.BLOOD_BARCODE `blood_barcode`,
NIS_MOBILE_BLOOD_EXE.RECEIVED_AT `received_at`,
NIS_MOBILE_BLOOD_EXE.CLI_ORDER_ID `cli_order_id`,
NIS_MOBILE_BLOOD_EXE.MOBILE_BLOOD_EXE_STATUS `mobile_blood_exe_status`,
NIS_MOBILE_BLOOD_EXE.DOSAGE_UNIT_NAME `dosage_unit_name`,
NIS_MOBILE_BLOOD_EXE.EXPIRE_TIME `expire_time`,
NIS_MOBILE_BLOOD_EXE.PROVIDED_AT `provided_at`,
NIS_MOBILE_BLOOD_EXE.RH_TYPE_NAME `rh_type_name`,
NIS_MOBILE_BLOOD_EXE.BLOOD_DOSAGE `blood_dosage`,
NIS_MOBILE_BLOOD_EXE.COMPONENT_NAME `component_name`,
NIS_MOBILE_BLOOD_EXE.COMPONENT_CODE `component_code`,
NIS_MOBILE_BLOOD_EXE.BLOOD_TYPE_NAME `blood_type_name`,
NIS_MOBILE_BLOOD_EXE.ENCOUNTER_ID `encounter_id`,
NIS_MOBILE_BLOOD_EXE.NIS_MOBILE_EXE_ID `nis_mobile_exe_id`,
NIS_MOBILE_BLOOD_EXE.PROVIDE_CODE `provide_code`
from
`NIS_MOBILE_BLOOD_EXE` `NIS_MOBILE_BLOOD_EXE`
where
NIS_MOBILE_BLOOD_EXE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 8 (job531346579709952 - nis_mobile_exe)


```sql
select
NIS_MOBILE_EXE.NIS_MOBILE_EXE_ID `nis_mobile_exe_id`,
NIS_MOBILE_EXE.EXEC_PLAN_ID `exec_plan_id`,
NIS_MOBILE_EXE.BIZ_ROLE_ID `biz_role_id`,
NIS_MOBILE_EXE.NIS_MOBILE_FLOW_CODE `nis_mobile_flow_code`,
NIS_MOBILE_EXE.NIS_MOBILE_EXE_STATUS `nis_mobile_exe_status`,
NIS_MOBILE_EXE.ENCOUNTER_ID `encounter_id`,
NIS_MOBILE_EXE.NIS_MOBILE_CLASS_ID `nis_mobile_class_id`,
NIS_MOBILE_EXE.NIS_MOBILE_EXE_AT `nis_mobile_exe_at`,
NIS_MOBILE_EXE.PLANNED_EXEC_AT `planned_exec_at`,
NIS_MOBILE_EXE.NIS_MOBILE_EXE_END_AT `nis_mobile_exe_end_at`,
NIS_MOBILE_EXE.NIS_MOBILE_EXE_END_BY `nis_mobile_exe_end_by`,
NIS_MOBILE_EXE.NIS_MOBILE_EXE_BY `nis_mobile_exe_by`,
NIS_MOBILE_EXE.NIS_MOBILE_EXE_CHECK_BY `nis_mobile_exe_check_by`,
NIS_MOBILE_EXE.NIS_MOBILE_EXE_NOTE `nis_mobile_exe_note`,
NIS_MOBILE_EXE.NIS_MOBILE_END_CHECK_BY `nis_mobile_end_check_by`,
NIS_MOBILE_EXE.EXE_DOSAGE_UNIT_CODE `exe_dosage_unit_code`,
NIS_MOBILE_EXE.EXE_DOSAGE `exe_dosage`,
NIS_MOBILE_EXE.CLI_ORDER_ID `cli_order_id`,
NIS_MOBILE_EXE.EXEC_ROUTE_CODE `exec_route_code`,
NIS_MOBILE_EXE.WARD_ID `ward_id`,
NIS_MOBILE_EXE.DEPT_ID `dept_id`,
NIS_MOBILE_EXE.CREATED_BY `created_by`,
NIS_MOBILE_EXE.MODIFIED_AT `modified_at`,
NIS_MOBILE_EXE.MODIFIED_BY `modified_by`,
NIS_MOBILE_EXE.PRINTED_FLAG `printed_flag`,
NIS_MOBILE_EXE.IS_DEL `is_del`,
NIS_MOBILE_EXE.CREATED_AT `created_at`,
NIS_MOBILE_EXE.MEDICINE_BATCH_NO `medicine_batch_no`,
NIS_MOBILE_EXE.FILL_PRES_STATUS `fill_pres_status`,
NIS_MOBILE_EXE.HOSPITAL_SOID `hospital_soid`,
NIS_MOBILE_EXE.NIS_VENOUS_LINE_ID `nis_venous_line_id`,
NIS_MOBILE_EXE.EXCLU_STAT_FLAG `exclu_stat_flag`,
NIS_MOBILE_EXE.INSTRUCTOR_EXEC_BY `instructor_exec_by`,
now() `lake_modified_at`,
NIS_MOBILE_EXE.CHECK_EXE_DOSAGE `check_exe_dosage`,
NIS_MOBILE_EXE.MED_LIQUID_PREPARE_CODE `med_liquid_prepare_code`,
cast(0 as INTEGER) `lake_del_flag`
from
`NIS_MOBILE_EXE` `NIS_MOBILE_EXE`
where
NIS_MOBILE_EXE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 9 (job531346583916544 - nst_encounter)


```sql
select
NST_ENCOUNTER.NST_ENCOUNTER_ID `nst_encounter_id`,
cast(NST_ENCOUNTER.FULL_NAME as STRING) `full_name`,
NST_ENCOUNTER.NST_RECORD_ID `nst_record_id`,
NST_ENCOUNTER.GENDER_CODE `gender_code`,
NST_ENCOUNTER.FIRST_ADMITTED_TO_WARD_AT `first_admitted_to_ward_at`,
NST_ENCOUNTER.ADMITTED_AT `admitted_at`,
NST_ENCOUNTER.ADMITTED_TO_WARD_AT `admitted_to_ward_at`,
NST_ENCOUNTER.ENCOUNTER_ID `encounter_id`,
NST_ENCOUNTER.BIZ_ROLE_ID `biz_role_id`,
NST_ENCOUNTER.TRANSFER_FROM_WARD_AT `transfer_from_ward_at`,
NST_ENCOUNTER.DISCHARGED_OUTCOME_CODE `discharged_outcome_code`,
NST_ENCOUNTER.DISCHARGED_FROM_WARD_AT `discharged_from_ward_at`,
NST_ENCOUNTER.DEATH_AT `death_at`,
NST_ENCOUNTER.DEATH_TIME_STR `death_time_str`,
NST_ENCOUNTER.DISCHARGED_FROM_HOSPITAL_AT `discharged_from_hospital_at`,
NST_ENCOUNTER.INPATIENT_STATUS `inpatient_status`,
cast(NST_ENCOUNTER.RESPONSIBLE_DOCTOR_NAME as STRING) `responsible_doctor_name`,
NST_ENCOUNTER.RESPONSIBLE_DOCTOR_ID `responsible_doctor_id`,
cast(NST_ENCOUNTER.RESPONSIBLE_NURSE_NAME as STRING) `responsible_nurse_name`,
NST_ENCOUNTER.RESPONSIBLE_NURSE_ID `responsible_nurse_id`,
NST_ENCOUNTER.BIRTH_AT `birth_at`,
cast(NST_ENCOUNTER.AGE as STRING) `age`,
NST_ENCOUNTER.CURRENT_DEPT_ID `current_dept_id`,
NST_ENCOUNTER.CURRENT_WARD_ID `current_ward_id`,
NST_ENCOUNTER.ADM_ROOM_ID `adm_room_id`,
cast(NST_ENCOUNTER.CURRENT_DEPT_NAME as STRING) `current_dept_name`,
cast(NST_ENCOUNTER.CURRENT_WARD_NAME as STRING) `current_ward_name`,
cast(NST_ENCOUNTER.ALLERGY_INFO as STRING) `allergy_info`,
cast(NST_ENCOUNTER.DIAG_NAME as STRING) `diag_name`,
cast(NST_ENCOUNTER.RISK_ASSESSMENT as STRING) `risk_assessment`,
cast(NST_ENCOUNTER.ADM_ROOM_NAME as STRING) `adm_room_name`,
NST_ENCOUNTER.BED_NO `bed_no`,
NST_ENCOUNTER.NST_ENCOUNTER_TAGS `nst_encounter_tags`,
NST_ENCOUNTER.NST_ENCOUNTER_UPDATE_AT `nst_encounter_update_at`,
cast(NST_ENCOUNTER.NST_ENCOUNTER_CONTENT as STRING) `nst_encounter_content`,
NST_ENCOUNTER.NEWBORN_FLAG `newborn_flag`,
NST_ENCOUNTER.SEQ_NO `seq_no`,
cast(NST_ENCOUNTER.IMRN as STRING) `imrn`,
cast(NST_ENCOUNTER.DIET_DESC as STRING) `diet_desc`,
NST_ENCOUNTER.DIET_ORDER_IDS `diet_order_ids`,
NST_ENCOUNTER.NST_OPERATION_AT `nst_operation_at`,
cast(NST_ENCOUNTER.ENCOUNTER_BACKGROUND as STRING) `encounter_background`,
NST_ENCOUNTER.HOSPITAL_SOID `hospital_soid`,
NST_ENCOUNTER.IS_DEL `is_del`,
NST_ENCOUNTER.CREATED_AT `created_at`,
NST_ENCOUNTER.MODIFIED_AT `modified_at`,
NST_ENCOUNTER.CREATED_BY `created_by`,
NST_ENCOUNTER.MODIFIED_BY `modified_by`,
now() `lake_modified_at`,
cast(NST_ENCOUNTER.MED_INSTI_INSUR_NAME as STRING) `med_insti_insur_name`,
cast(0 as INTEGER) `lake_del_flag`,
NST_ENCOUNTER.TIME_STAMP `time_stamp`,
NST_ENCOUNTER.BACKGROUND_EDIT_BY `background_edit_by`,
NST_ENCOUNTER.BED_RENT_FLAG `bed_rent_flag`,
NST_ENCOUNTER.GRAVIDITY `gravidity`,
NST_ENCOUNTER.PARITY `parity`,
NST_ENCOUNTER.ATTENDING_DOCTOR_ID `attending_doctor_id`,
cast(NST_ENCOUNTER.ATTENDING_DOCTOR_NAME as STRING) `attending_doctor_name`
from
`NST_ENCOUNTER` `NST_ENCOUNTER`
where
NST_ENCOUNTER.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 10 (job531346588561408 - nst_record)


```sql
select
NST_RECORD.NST_RECORD_ID `nst_record_id`,
NST_RECORD.NST_DEPT_ID `nst_dept_id`,
NST_RECORD.NST_WARD_ID `nst_ward_id`,
NST_RECORD.NST_RECORD_DAY `nst_record_day`,
NST_RECORD.NST_WARD_SHIFT_ID `nst_ward_shift_id`,
NST_RECORD.CURRENT_WARD_ID `current_ward_id`,
NST_RECORD.NST_SHIFT_ITEM_ID `nst_shift_item_id`,
NST_RECORD.NST_SHIFT_BEG_TIME `nst_shift_beg_time`,
NST_RECORD.NST_SHIFT_END_TIME_TODAY_FLAG `nst_shift_end_time_today_flag`,
NST_RECORD.NST_SHIFT_TYPE_CODE `nst_shift_type_code`,
cast(NST_RECORD.NST_SHIFT_ITEM_NAME as STRING) `nst_shift_item_name`,
NST_RECORD.NST_SHIFT_BEG_TIME_TODAY_FLAG `nst_shift_beg_time_today_flag`,
NST_RECORD.NST_SHIFT_END_TIME `nst_shift_end_time`,
NST_RECORD.NST_RECORD_STATUS `nst_record_status`,
NST_RECORD.NST_RECORD_SHIFT_BY `nst_record_shift_by`,
cast(NST_RECORD.NST_RECORD_SHIFT_DESC as STRING) `nst_record_shift_desc`,
NST_RECORD.NST_RECORD_SHIFT_AT `nst_record_shift_at`,
NST_RECORD.NST_RECORD_TAKE_OVER_AT `nst_record_take_over_at`,
NST_RECORD.NST_RECORD_TAKE_OVER_BY `nst_record_take_over_by`,
NST_RECORD.NST_RECORD_VERIFY_BY `nst_record_verify_by`,
NST_RECORD.NST_RECORD_VERIFY_STATUS `nst_record_verify_status`,
cast(NST_RECORD.NST_RECORD_TAKE_OVER_DESC as STRING) `nst_record_take_over_desc`,
NST_RECORD.NST_RECORD_VERIFY_AT `nst_record_verify_at`,
NST_RECORD.NST_SHIFT_ENCOUNTER_COUNT_NUMB `nst_shift_encounter_count_numb`,
NST_RECORD.REPORT_TEMPLATE_ID `report_template_id`,
NST_RECORD.IS_DEL `is_del`,
NST_RECORD.HOSPITAL_SOID `hospital_soid`,
NST_RECORD.CREATED_AT `created_at`,
NST_RECORD.CREATED_BY `created_by`,
NST_RECORD.NST_PRINT_TYPE_CODE `nst_print_type_code`,
NST_RECORD.MODIFIED_AT `modified_at`,
NST_RECORD.WARD_BED_GROUP_ID `ward_bed_group_id`,
now() `lake_modified_at`,
cast(NST_RECORD.NST_RECORD_DESC as STRING) `nst_record_desc`,
NST_RECORD.MODIFIED_BY `modified_by`,
cast(0 as INTEGER) `lake_del_flag`
from
`NST_RECORD` `NST_RECORD`
where
NST_RECORD.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 11 (job531346592849920 - outp_doctor_schedule)


```sql
select
OUTP_DOCTOR_SCHEDULE.OUTP_DOCTOR_SCHEDULE_ID `outp_doctor_schedule_id`,
OUTP_DOCTOR_SCHEDULE.SCHEDULE_DOCTOR_ID `schedule_doctor_id`,
OUTP_DOCTOR_SCHEDULE.OUTP_SCHED_ID `outp_sched_id`,
OUTP_DOCTOR_SCHEDULE.HOSPITAL_SOID `hospital_soid`,
OUTP_DOCTOR_SCHEDULE.IS_DEL `is_del`,
OUTP_DOCTOR_SCHEDULE.CREATED_AT `created_at`,
OUTP_DOCTOR_SCHEDULE.MODIFIED_AT `modified_at`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`
from
`OUTP_DOCTOR_SCHEDULE` `OUTP_DOCTOR_SCHEDULE`
where
OUTP_DOCTOR_SCHEDULE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 12 (job531346597740544 - outp_emr_section)


```sql
select
OUTP_EMR_SECTION.OUT_EMR_SECTION_ID `out_emr_section_id`,
OUTP_EMR_SECTION.EMR_SECTION_DISPLAY_NAME `emr_section_display_name`,
OUTP_EMR_SECTION.EMR_ID `emr_id`,
OUTP_EMR_SECTION.EMR_RECORD_CONTENT_ID `emr_record_content_id`,
OUTP_EMR_SECTION.EMR_SECTION_NAME `emr_section_name`,
OUTP_EMR_SECTION.EMR_SECTION_WIN_ID `emr_section_win_id`,
OUTP_EMR_SECTION.EMR_SECTION_LEVEL `emr_section_level`,
cast(OUTP_EMR_SECTION.EMR_SECTION_PLAIN_TEXT as STRING) `emr_section_plain_text`,
cast(OUTP_EMR_SECTION.EMR_SECTION_CONTENT as STRING) `emr_section_content`,
OUTP_EMR_SECTION.SEQ_NO `seq_no`,
OUTP_EMR_SECTION.HOSPITAL_SOID `hospital_soid`,
OUTP_EMR_SECTION.EMR_SECTION_CONCEPT_ID `emr_section_concept_id`,
OUTP_EMR_SECTION.IS_DEL `is_del`,
OUTP_EMR_SECTION.CREATED_AT `created_at`,
OUTP_EMR_SECTION.MODIFIED_BY `modified_by`,
OUTP_EMR_SECTION.CREATED_BY `created_by`,
OUTP_EMR_SECTION.MODIFIED_AT `modified_at`,
now() `lake_modified_at`,
cast(0 as INTEGER) `lake_del_flag`,
OUTP_EMR_SECTION.INTERNET_BUY_FLAG `internet_buy_flag`
from
`OUTP_EMR_SECTION` `OUTP_EMR_SECTION`
where
OUTP_EMR_SECTION.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 13 (job531346602377216 - outp_schedule)


```sql
select
OUTP_SCHEDULE.OUTP_SCHED_ID `outp_sched_id`,
OUTP_SCHEDULE.ESS_CATEGORY_ID `ess_category_id`,
OUTP_SCHEDULE.OUTP_WEEKLY_SCHED_DETAIL_ID `outp_weekly_sched_detail_id`,
OUTP_SCHEDULE.OUTP_DATE_SPEC_SCHED_DTL_ID `outp_date_spec_sched_dtl_id`,
OUTP_SCHEDULE.CLINIC_AREA_ID `clinic_area_id`,
OUTP_SCHEDULE.ESS_ID `ess_id`,
OUTP_SCHEDULE.ENC_DEPT_ID `enc_dept_id`,
OUTP_SCHEDULE.TEMPORARY_SCHEDULE_FLAG `temporary_schedule_flag`,
OUTP_SCHEDULE.ENC_CHARGE_SERVICE_ID `enc_charge_service_id`,
OUTP_SCHEDULE.ESS_TYPE_CODE `ess_type_code`,
OUTP_SCHEDULE.SCHEDULE_MODE_CODE `schedule_mode_code`,
OUTP_SCHEDULE.NOON_TYPE_CODE `noon_type_code`,
OUTP_SCHEDULE.NOON_START_TIME `noon_start_time`,
OUTP_SCHEDULE.SCHEDULED_DATE `scheduled_date`,
OUTP_SCHEDULE.NOON_END_TIME `noon_end_time`,
OUTP_SCHEDULE.DAY_OF_WEEK_CODE `day_of_week_code`,
OUTP_SCHEDULE.BACKUP_ALLOWED_FLAG `backup_allowed_flag`,
OUTP_SCHEDULE.RESOURCE_QTY `resource_qty`,
OUTP_SCHEDULE.REGISTER_NUMBER_STEP `register_number_step`,
OUTP_SCHEDULE.REGISTER_NUMBER_LIMIT_CODE `register_number_limit_code`,
OUTP_SCHEDULE.RES_POOL_DIST_CODE `res_pool_dist_code`,
OUTP_SCHEDULE.SCHEDULE_OPERATED_AT `schedule_operated_at`,
OUTP_SCHEDULE.HOLIDAY_TYPE_CODE `holiday_type_code`,
OUTP_SCHEDULE.SCHEDULE_OPERATED_BY `schedule_operated_by`,
OUTP_SCHEDULE.SCHEDULE_STATUS `schedule_status`,
OUTP_SCHEDULE.HOLIDAY_SCHEDULE_FLAG `holiday_schedule_flag`,
OUTP_SCHEDULE.ENABLED_FLAG `enabled_flag`,
OUTP_SCHEDULE.HOSPITAL_SOID `hospital_soid`,
OUTP_SCHEDULE.SCHEDULE_OPEN_MODE_CODE `schedule_open_mode_code`,
OUTP_SCHEDULE.SCHEDULE_OPEN_CHANNELS `schedule_open_channels`,
cast(OUTP_SCHEDULE.MEMO as STRING) `memo`,
cast(OUTP_SCHEDULE.OUTP_SVC_CLOSED_REASON as STRING) `outp_svc_closed_reason`,
cast(OUTP_SCHEDULE.OUTP_SVC_CLOSED_PROMPT as STRING) `outp_svc_closed_prompt`,
cast(OUTP_SCHEDULE.OUTP_SVC_CLOSED_REASON_EXT as STRING) `outp_svc_closed_reason_ext`,
OUTP_SCHEDULE.OUTP_SVC_CLOSED_BY `outp_svc_closed_by`,
OUTP_SCHEDULE.OUTP_SVC_CLOSED_AT `outp_svc_closed_at`,
OUTP_SCHEDULE.DUTY_TAG_CODE_SET `duty_tag_code_set`,
OUTP_SCHEDULE.CREATED_AT `created_at`,
OUTP_SCHEDULE.OUTP_REPLACE_SCHED_ID `outp_replace_sched_id`,
OUTP_SCHEDULE.IS_DEL `is_del`,
OUTP_SCHEDULE.SAME_DAY_USED_FLAG `same_day_used_flag`,
cast(OUTP_SCHEDULE.VISIT_ADDRESS as STRING) `visit_address`,
OUTP_SCHEDULE.MODIFIED_AT `modified_at`,
OUTP_SCHEDULE.NUMBER_LIMIT_FLAG `number_limit_flag`,
cast(OUTP_SCHEDULE.NUMBER_LIMIT_REASON as STRING) `number_limit_reason`,
OUTP_SCHEDULE.LIMITED_FLAG `limited_flag`,
OUTP_SCHEDULE.ESS_CATEGORY_CLASS_CODE `ess_category_class_code`,
OUTP_SCHEDULE.PATIENT_NOTIFY_FLAG `patient_notify_flag`,
cast(OUTP_SCHEDULE.OPT_SPECIALITY_IDS as STRING) `opt_speciality_ids`,
OUTP_SCHEDULE.ESS_STATISTIC_CLASS_CODE `ess_statistic_class_code`,
OUTP_SCHEDULE.TAG_ID_SET `tag_id_set`,
OUTP_SCHEDULE.REGISTER_NUMBER_LIMIT_DES `register_number_limit_des`,
OUTP_SCHEDULE.ENC_DEPT_NAME `enc_dept_name`,
OUTP_SCHEDULE.ENC_DEPT_NO `enc_dept_no`,
OUTP_SCHEDULE.RES_POOL_DIST_DES `res_pool_dist_des`,
OUTP_SCHEDULE.SCHEDULE_STATUS_DES `schedule_status_des`,
OUTP_SCHEDULE.CLINIC_ROOM_ID `clinic_room_id`,
OUTP_SCHEDULE.HOLIDAY_TYPE_DES `holiday_type_des`,
OUTP_SCHEDULE.ESS_TYPE_DES `ess_type_des`,
OUTP_SCHEDULE.SCHEDULE_OPEN_MODE_DES `schedule_open_mode_des`,
OUTP_SCHEDULE.SCHEDULE_MODE_DES `schedule_mode_des`,
OUTP_SCHEDULE.DAY_OF_WEEK_DES `day_of_week_des`,
OUTP_SCHEDULE.NOON_TYPE_DES `noon_type_des`,
OUTP_SCHEDULE.OUTP_SVC_CLOSED_TYPE_CODE `outp_svc_closed_type_code`,
cast(0 as INTEGER) `lake_del_flag`,
now() `lake_modified_at`
from
`OUTP_SCHEDULE` `OUTP_SCHEDULE`
where
OUTP_SCHEDULE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 14 (job531346606997504 - pe_critical_report)


```sql
select
PE_CRITICAL_REPORT.PE_CRITICAL_REPORT_ID `pe_critical_report_id`,
PE_CRITICAL_REPORT.ENCOUNTER_ID `encounter_id`,
PE_CRITICAL_REPORT.CRITICAL_TYPE_CODE `critical_type_code`,
PE_CRITICAL_REPORT.SVC_REQ_ID `svc_req_id`,
PE_CRITICAL_REPORT.FOLLOW_FLAG `follow_flag`,
PE_CRITICAL_REPORT.PE_FOLLOW_ID `pe_follow_id`,
PE_CRITICAL_REPORT.CRITICAL_SOURCE_CODE `critical_source_code`,
PE_CRITICAL_REPORT.CRITICAL_REPORT_AT `critical_report_at`,
cast(PE_CRITICAL_REPORT.CRITICAL_CONTENT as STRING) `critical_content`,
cast(PE_CRITICAL_REPORT.CRITICAL_VALUE as STRING) `critical_value`,
PE_CRITICAL_REPORT.CRITICAL_LEVEL `critical_level`,
cast(PE_CRITICAL_REPORT.PE_ITEM_NAME as STRING) `pe_item_name`,
PE_CRITICAL_REPORT.CRITICAL_ACTIVITY_CODE `critical_activity_code`,
PE_CRITICAL_REPORT.PE_ITEM_ID `pe_item_id`,
PE_CRITICAL_REPORT.PE_ITEM_NODE_ID `pe_item_node_id`,
cast(PE_CRITICAL_REPORT.PE_ITEM_NODE_NAME as STRING) `pe_item_node_name`,
cast(PE_CRITICAL_REPORT.MEDTECH_REPORT_NO as STRING) `medtech_report_no`,
cast(PE_CRITICAL_REPORT.LABTEST_INDEX_NO as STRING) `labtest_index_no`,
cast(PE_CRITICAL_REPORT.LABTEST_INDEX_NAME as STRING) `labtest_index_name`,
PE_CRITICAL_REPORT.PROCESSED_BY `processed_by`,
PE_CRITICAL_REPORT.PROCESSED_AT `processed_at`,
PE_CRITICAL_REPORT.IS_DEL `is_del`,
PE_CRITICAL_REPORT.CREATED_AT `created_at`,
PE_CRITICAL_REPORT.HOSPITAL_SOID `hospital_soid`,
cast(PE_CRITICAL_REPORT.PROCESSED_RESULT as STRING) `processed_result`,
PE_CRITICAL_REPORT.MODIFIED_AT `modified_at`,
PE_CRITICAL_REPORT.CREATED_BY `created_by`,
PE_CRITICAL_REPORT.MODIFIED_BY `modified_by`,
cast(PE_CRITICAL_REPORT.CRITICAL_EXT_ID as STRING) `critical_ext_id`,
PE_CRITICAL_REPORT.LABTEST_RESULT_STATUS `labtest_result_status`,
PE_CRITICAL_REPORT.SEQ_NO `seq_no`,
PE_CRITICAL_REPORT.CRITICAL_EXT_NO `critical_ext_no`,
PE_CRITICAL_REPORT.NOTIFIED_AT `notified_at`,
cast(PE_CRITICAL_REPORT.LABTEST_RESULT as STRING) `labtest_result`,
PE_CRITICAL_REPORT.FOLLOWUP_DOC_ID `followup_doc_id`,
PE_CRITICAL_REPORT.FIRST_FOLLOWUP_AT `first_followup_at`,
PE_CRITICAL_REPORT.NOTIFIED_DOC_ID `notified_doc_id`,
PE_CRITICAL_REPORT.NOTIFIED_TYPE_CODE `notified_type_code`,
cast(PE_CRITICAL_REPORT.NOT_FOLLOWUP_REMARK as STRING) `not_followup_remark`,
PE_CRITICAL_REPORT.FOLLOWUP_PLAN_DAYS `followup_plan_days`,
cast(0 as INTEGER) `lake_del_flag`,
PE_CRITICAL_REPORT.FOLLOWUP_PLAN_DAYS_UNIT_CODE `followup_plan_days_unit_code`,
PE_CRITICAL_REPORT.NOTIFIED_FLAG `notified_flag`,
now() `lake_modified_at`
from
`PE_CRITICAL_REPORT` `PE_CRITICAL_REPORT`
where
PE_CRITICAL_REPORT.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 15 (job531346611613696 - pe_encounter)


```sql
select
PE_ENCOUNTER.ENCOUNTER_ID `encounter_id`,
cast(PE_ENCOUNTER.EXAM_NO as STRING) `exam_no`,
PE_ENCOUNTER.BIZ_ROLE_ID `biz_role_id`,
PE_ENCOUNTER.PE_REGISTER_STATUS `pe_register_status`,
PE_ENCOUNTER.PERSON_ID `person_id`,
PE_ENCOUNTER.ORG_ID `org_id`,
cast(PE_ENCOUNTER.DEPARTMENT_FULL_NAME as STRING) `department_full_name`,
cast(PE_ENCOUNTER.ORG_NAME as STRING) `org_name`,
cast(PE_ENCOUNTER.DEPARTMENT_NAME as STRING) `department_name`,
PE_ENCOUNTER.DEPARTMENT_ID `department_id`,
PE_ENCOUNTER.PE_COMPANY_RECORD_ID `pe_company_record_id`,
PE_ENCOUNTER.PE_COMPANY_GROUP_ID `pe_company_group_id`,
PE_ENCOUNTER.INIT_VISIT_FLAG `init_visit_flag`,
cast(PE_ENCOUNTER.PE_COMPANY_EMPLOYEE_NO as STRING) `pe_company_employee_no`,
PE_ENCOUNTER.PE_CATEGORY_ID `pe_category_id`,
PE_ENCOUNTER.CS_CHANNEL_TYPE_CODE `cs_channel_type_code`,
PE_ENCOUNTER.PE_ENCOUNTER_STATUS `pe_encounter_status`,
PE_ENCOUNTER.VISITED_AT `visited_at`,
PE_ENCOUNTER.PE_PACKAGE_ID `pe_package_id`,
cast(PE_ENCOUNTER.PE_PACKAGE_NAME as STRING) `pe_package_name`,
cast(PE_ENCOUNTER.PE_TIMERANGE_NAME as STRING) `pe_timerange_name`,
PE_ENCOUNTER.PE_APPOINTED_FLAG `pe_appointed_flag`,
PE_ENCOUNTER.PE_TIMERANGE_NUMBER_ID `pe_timerange_number_id`,
PE_ENCOUNTER.PE_APPOINTED_AT `pe_appointed_at`,
PE_ENCOUNTER.PE_PRIVACY_LEVEL_CODE `pe_privacy_level_code`,
PE_ENCOUNTER.PE_APP_CHANNEL_ID `pe_app_channel_id`,
PE_ENCOUNTER.PE_VIP_LEVEL_CODE `pe_vip_level_code`,
cast(PE_ENCOUNTER.MEMO as STRING) `memo`,
PE_ENCOUNTER.LOCKED_FLAG `locked_flag`,
PE_ENCOUNTER.SEQ_NO `seq_no`,
PE_ENCOUNTER.LOCKED_AT `locked_at`,
PE_ENCOUNTER.HOSPITAL_SOID `hospital_soid`,
PE_ENCOUNTER.CREATED_AT `created_at`,
PE_ENCOUNTER.IS_DEL `is_del`,
PE_ENCOUNTER.LOCKED_BY `locked_by`,
cast(PE_ENCOUNTER.LOCKED_BY_NAME as STRING) `locked_by_name`,
PE_ENCOUNTER.CREATED_BY `created_by`,
cast(PE_ENCOUNTER.PE_REGISTER_SEQ_NO as STRING) `pe_register_seq_no`,
PE_ENCOUNTER.MODIFIED_BY `modified_by`,
PE_ENCOUNTER.MODIFIED_AT `modified_at`,
PE_ENCOUNTER.PE_REGISTERED_AT `pe_registered_at`,
PE_ENCOUNTER.PE_REGISTER_OPERATOR_ID `pe_register_operator_id`,
PE_ENCOUNTER.CANCEL_METHOD_CODE `cancel_method_code`,
PE_ENCOUNTER.CANCELING_BY `canceling_by`,
cast(PE_ENCOUNTER.PE_REGISTER_OPERATOR_NAME as STRING) `pe_register_operator_name`,
cast(PE_ENCOUNTER.CANCEL_REASON as STRING) `cancel_reason`,
PE_ENCOUNTER.CANCELED_AT `canceled_at`,
PE_ENCOUNTER.GD_RECOVERY_AT `gd_recovery_at`,
PE_ENCOUNTER.GD_PRINT_FLAG `gd_print_flag`,
PE_ENCOUNTER.GD_RECOVERY_BY `gd_recovery_by`,
PE_ENCOUNTER.PE_AREA_ID `pe_area_id`,
cast(PE_ENCOUNTER.GD_RECOVERY_BY_NAME as STRING) `gd_recovery_by_name`,
PE_ENCOUNTER.GD_RECOVERY_FLAG `gd_recovery_flag`,
PE_ENCOUNTER.PE_BREAKFAST_ID `pe_breakfast_id`,
PE_ENCOUNTER.ENCOUNTER_TYPE_CODE `encounter_type_code`,
PE_ENCOUNTER.HOSPITAL_AREA_ID `hospital_area_id`,
cast(PE_ENCOUNTER.ENCOUNTER_CAUSE as STRING) `encounter_cause`,
PE_ENCOUNTER.ENCOUNTER_SITE_CODE `encounter_site_code`,
cast(PE_ENCOUNTER.REPLACE_MEMO as STRING) `replace_memo`,
PE_ENCOUNTER.PICKUP_BREAKFAST_AT `pickup_breakfast_at`,
cast(PE_ENCOUNTER.COMPANY_GROUP_LIMIT_CONTENT as STRING) `company_group_limit_content`,
PE_ENCOUNTER.PE_COMPANY_INVOICE_TITLE_ID `pe_company_invoice_title_id`,
PE_ENCOUNTER.SEND_BREAKFAST_BY `send_breakfast_by`,
cast(PE_ENCOUNTER.GD_MEMO as STRING) `gd_memo`,
PE_ENCOUNTER.RECHECK_FLAG `recheck_flag`,
cast(PE_ENCOUNTER.GOODS_MEMO as STRING) `goods_memo`,
PE_ENCOUNTER.RECOMMENDER_ID `recommender_id`,
cast(PE_ENCOUNTER.DISEASE_HISTORY_MEMO as STRING) `disease_history_memo`,
PE_ENCOUNTER.RECHECK_COUNT `recheck_count`,
PE_ENCOUNTER.GD_PRINT_AT `gd_print_at`,
cast(0 as INTEGER) `lake_del_flag`,
now() `lake_modified_at`
from
`PE_ENCOUNTER` `PE_ENCOUNTER`
where
PE_ENCOUNTER.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

