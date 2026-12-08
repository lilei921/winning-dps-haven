# 作业: WiNEX-危急处置 - SQL脚本

共 7 个子作业

## 子作业 1 (job379268888813074492 - CV_DETAIL_LIS)


```sql
select
cast(LIS_CV_DETAIL.LIS_CV_DETAIL_ID as STRING) `lis_cv_detail_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(LIS_CV_DETAIL.CV_REPORT_ID as STRING) `cv_report_id`,
cast(LIS_CV_DETAIL.LABTEST_INDEX_CODE as STRING) `labtest_index_code`,
cast(LIS_CV_DETAIL.LABTEST_INDEX_NO as STRING) `labtest_index_no`,
cast(LIS_CV_DETAIL.LABTEST_INDEX_NAME as STRING) `labtest_index_name`,
cast(LIS_CV_DETAIL.LABTEST_RESULT_TYPE_CODE as STRING) `labtest_result_type_code`,
cast(LIS_CV_DETAIL.LABTEST_RESULT as STRING) `labtest_result`,
cast(LIS_CV_DETAIL.LABTEST_RESULT_UNIT_CODE as STRING) `labtest_result_unit_code`,
cast(LIS_CV_DETAIL.LABTEST_RESULT_UNIT_NO as STRING) `labtest_result_unit_no`,
cast(LIS_CV_DETAIL.LABTEST_RESULT_UNIT as STRING) `labtest_result_unit`,
cast(LIS_CV_DETAIL.LABTEST_REF_VALUE as STRING) `labtest_ref_value`,
cast(LIS_CV_DETAIL.LABTEST_RESULT_STATUS as STRING) `labtest_result_status`,
valueset(LIS_CV_DETAIL.LABTEST_RESULT_STATUS,
'value_no') `labtest_result_status_no`,
valueset(LIS_CV_DETAIL.LABTEST_RESULT_STATUS,
'value_desc') `labtest_result_status_name`,
cast(LIS_CV_DETAIL.IS_DEL as SMALLINT) `is_del`,
LIS_CV_DETAIL.CREATED_AT `created_at`,
LIS_CV_DETAIL.MODIFIED_AT `modified_at`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(LIS_CV_DETAIL.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'WIN60' `sys_data_source`,
'${HOSPITAL_SOID}' `hosp_scope_soid`
from
`LIS_CV_DETAIL` `LIS_CV_DETAIL`
where
LIS_CV_DETAIL.MODIFIED_AT BETWEEN ${lowerbound}   
AND ${upperbound}
```

## 子作业 2 (job379270432853817351 - CV_DETAIL_RIS)


```sql
select
cast(EXAM_CV_DETAIL.EXAM_CV_DETAIL_ID as STRING) `exam_cv_detail_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(EXAM_CV_DETAIL.CV_REPORT_ID as STRING) `cv_report_id`,
cast(EXAM_CV_DETAIL.EXAM_ITEM_NO as STRING) `exam_item_no`,
cast(EXAM_CV_DETAIL.EXAM_ITEM_NAME as STRING) `exam_item_name`,
cast(EXAM_CV_DETAIL.EXAM_ITEM_RESULT as STRING) `exam_item_result`,
cast(EXAM_CV_DETAIL.IS_DEL as SMALLINT) `is_del`,
EXAM_CV_DETAIL.CREATED_AT `created_at`,
EXAM_CV_DETAIL.MODIFIED_AT `modified_at`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(EXAM_CV_DETAIL.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'WIN60' `sys_data_source`,
'${HOSPITAL_SOID}' `hosp_scope_soid`
from
`EXAM_CV_DETAIL` `EXAM_CV_DETAIL`
where
EXAM_CV_DETAIL.MODIFIED_AT BETWEEN ${lowerbound}   
AND ${upperbound}
```

## 子作业 3 (job379271792210966529 - CV_NOTIFICATION_OBJECT)


```sql
select
cast(CV_NOTIFICATION_OBJECT.CV_NOTIFICATION_OBJECT_ID as STRING) `cv_notification_object_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(CV_NOTIFICATION_OBJECT.CV_REPORT_ACTION_LOG_ID as STRING) `cv_report_action_log_id`,
cast(CV_NOTIFICATION_OBJECT.CV_NOTIFIED_PARTY_ROLE_CODE as STRING) `cv_notified_party_role_code`,
valueset(CV_NOTIFICATION_OBJECT.CV_NOTIFIED_PARTY_ROLE_CODE,
'value_no') `cv_notified_party_role_no`,
valueset(CV_NOTIFICATION_OBJECT.CV_NOTIFIED_PARTY_ROLE_CODE,
'value_desc') `cv_notified_party_role_name`,
CV_NOTIFICATION_OBJECT.CV_NOTIFI_TIME `cv_notifi_time`,
cast(CV_NOTIFICATION_OBJECT.SYS_CATALOG_CODE as STRING) `sys_catalog_code`,
valueset(CV_NOTIFICATION_OBJECT.SYS_CATALOG_CODE,
'value_no') `sys_catalog_no`,
valueset(CV_NOTIFICATION_OBJECT.SYS_CATALOG_CODE,
'value_desc') `sys_catalog_name`,
cast(CV_NOTIFICATION_OBJECT.VERSION_NO as STRING) `version_no`,
cast(CV_NOTIFICATION_OBJECT.SUPPLIER_ID as STRING) `supplier_id`,
organization(CV_NOTIFICATION_OBJECT.SUPPLIER_ID,
'org_no') `supplier_no`,
organization(CV_NOTIFICATION_OBJECT.SUPPLIER_ID,
'org_name') `supplier_name`,
cast(CV_NOTIFICATION_OBJECT.MEMO as STRING) `memo`,
cast(CV_NOTIFICATION_OBJECT.EMPLOYEE_ID as STRING) `employee_id`,
employeeinfo(CV_NOTIFICATION_OBJECT.EMPLOYEE_ID,
'employee_no') `employee_no`,
employeeinfo(CV_NOTIFICATION_OBJECT.EMPLOYEE_ID,
'employee_name') `employee_name`,
cast(CV_NOTIFICATION_OBJECT.BIZ_ROLE_ID as STRING) `biz_role_id`,
cast(CV_NOTIFICATION_OBJECT.BU_ID as STRING) `bu_id`,
cast(CV_NOTIFICATION_OBJECT.IS_DEL as SMALLINT) `is_del`,
CV_NOTIFICATION_OBJECT.CREATED_AT `created_at`,
CV_NOTIFICATION_OBJECT.MODIFIED_AT `modified_at`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(CV_NOTIFICATION_OBJECT.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'WIN60' `sys_data_source`,
'${HOSPITAL_SOID}' `hosp_scope_soid`
from
`CV_NOTIFICATION_OBJECT` `CV_NOTIFICATION_OBJECT`
where
CV_NOTIFICATION_OBJECT.MODIFIED_AT BETWEEN ${lowerbound}   
AND ${upperbound}
```

## 子作业 4 (job379273697028962305 - CV_RECALL)


```sql
select
cast(CRITICAL_VALUE_RECALL.CV_REPORT_ACTION_LOG_ID as STRING) `cv_report_action_log_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(CRITICAL_VALUE_RECALL.CV_RECALL_REASON as STRING) `cv_recall_reason`,
cast(CRITICAL_VALUE_RECALL.IS_DEL as SMALLINT) `is_del`,
CRITICAL_VALUE_RECALL.CREATED_AT `created_at`,
CRITICAL_VALUE_RECALL.MODIFIED_AT `modified_at`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(CRITICAL_VALUE_RECALL.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'WIN60' `sys_data_source`,
'${HOSPITAL_SOID}' `hosp_scope_soid`
from
`CRITICAL_VALUE_RECALL` `CRITICAL_VALUE_RECALL`
where
CRITICAL_VALUE_RECALL.MODIFIED_AT BETWEEN ${lowerbound}   
AND ${upperbound}
```

## 子作业 5 (job379271162998257665 - CV_RECEIPT)


```sql
select
cast(CRITICAL_VALUE_RECEIPT.CV_REPORT_ACTION_LOG_ID as STRING) `cv_report_action_log_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(CRITICAL_VALUE_RECEIPT.CV_REPLY_CONTENT as STRING) `cv_reply_content`,
cast(CRITICAL_VALUE_RECEIPT.IS_DEL as SMALLINT) `is_del`,
CRITICAL_VALUE_RECEIPT.CREATED_AT `created_at`,
CRITICAL_VALUE_RECEIPT.MODIFIED_AT `modified_at`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(CRITICAL_VALUE_RECEIPT.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'WIN60' `sys_data_source`,
'${HOSPITAL_SOID}' `hosp_scope_soid`
from
`CRITICAL_VALUE_RECEIPT` `CRITICAL_VALUE_RECEIPT`
where
CRITICAL_VALUE_RECEIPT.MODIFIED_AT BETWEEN ${lowerbound}   
AND ${upperbound}
```

## 子作业 6 (job379266659725047808 - CV_REPORT)


```sql
select
cast(CRITICAL_VALUE_REPORT.CV_REPORT_ID as STRING) `cv_report_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(CRITICAL_VALUE_REPORT.SVC_REQ_ID as STRING) `svc_req_id`,
CRITICAL_VALUE_REPORT.CV_REPORT_CREATED_AT `cv_report_created_at`,
cast(CRITICAL_VALUE_REPORT.CV_PROCESS_ID as STRING) `cv_process_id`,
cast(CRITICAL_VALUE_REPORT.ENCOUNTER_ID as STRING) `encounter_id`,
cast(CRITICAL_VALUE_REPORT.ENCOUNTER_TYPE_CODE as STRING) `encounter_type_code`,
valueset(CRITICAL_VALUE_REPORT.ENCOUNTER_TYPE_CODE,
'value_no') `encounter_type_no`,
valueset(CRITICAL_VALUE_REPORT.ENCOUNTER_TYPE_CODE,
'value_desc') `encounter_type_name`,
CRITICAL_VALUE_REPORT.ENC_REG_SEQ_NO `enc_reg_seq_no`,
cast(CRITICAL_VALUE_REPORT.SYS_CATALOG_CODE as STRING) `sys_catalog_code`,
valueset(CRITICAL_VALUE_REPORT.SYS_CATALOG_CODE,
'value_no') `sys_catalog_no`,
valueset(CRITICAL_VALUE_REPORT.SYS_CATALOG_CODE,
'value_desc') `sys_catalog_name`,
cast(CRITICAL_VALUE_REPORT.VERSION_NO as STRING) `version_no`,
cast(CRITICAL_VALUE_REPORT.SUPPLIER_ID as STRING) `supplier_id`,
organization(CRITICAL_VALUE_REPORT.SUPPLIER_ID,
'org_no') `supplier_no`,
organization(CRITICAL_VALUE_REPORT.SUPPLIER_ID,
'org_name') `supplier_name`,
cast(CRITICAL_VALUE_REPORT.RETEST_FLAG as STRING) `retest_flag`,
cast(CRITICAL_VALUE_REPORT.INST_LOSE_FLAG as STRING) `inst_lose_flag`,
cast(CRITICAL_VALUE_REPORT.CV_ACTIVITY_CODE as STRING) `cv_activity_code`,
valueset(CRITICAL_VALUE_REPORT.CV_ACTIVITY_CODE,
'value_no') `cv_activity_no`,
valueset(CRITICAL_VALUE_REPORT.CV_ACTIVITY_CODE,
'value_desc') `cv_activity_name`,
cast(CRITICAL_VALUE_REPORT.CRITICAL_LEVEL_CODE as STRING) `critical_level_code`,
valueset(CRITICAL_VALUE_REPORT.CRITICAL_LEVEL_CODE,
'value_no') `critical_level_no`,
valueset(CRITICAL_VALUE_REPORT.CRITICAL_LEVEL_CODE,
'value_desc') `critical_level_name`,
cast(CRITICAL_VALUE_REPORT.CV_CONTENT as STRING) `cv_content`,
cast(CRITICAL_VALUE_REPORT.CV_PUB_OVERTIME_FLAG as STRING) `cv_pub_overtime_flag`,
cast(CRITICAL_VALUE_REPORT.SPECIMEN_CODE as STRING) `specimen_code`,
valueset(CRITICAL_VALUE_REPORT.SPECIMEN_CODE,
'value_no') `specimen_no`,
valueset(CRITICAL_VALUE_REPORT.SPECIMEN_CODE,
'value_desc') `specimen_name`,
CRITICAL_VALUE_REPORT.SPECIMEN_COLLECT_AT `specimen_collect_at`,
cast(CRITICAL_VALUE_REPORT.SPECI_NO as STRING) `speci_no`,
CRITICAL_VALUE_REPORT.SPECI_NAME `speci_name`,
CRITICAL_VALUE_REPORT.INSTRUMENT_NO `instrument_no`,
cast(CRITICAL_VALUE_REPORT.EXAM_SERVICE_TYPE_NAME as STRING) `exam_service_type_name`,
cast(CRITICAL_VALUE_REPORT.EXAM_DEVICE_TYPE_NAME as STRING) `exam_device_type_name`,
cast(CRITICAL_VALUE_REPORT.INPATIENT_WARD_ID as STRING) `inpatient_ward_id`,
organization(CRITICAL_VALUE_REPORT.INPATIENT_WARD_ID,
'org_no') `inpatient_ward_no`,
organization(CRITICAL_VALUE_REPORT.INPATIENT_WARD_ID,
'org_name') `inpatient_ward_name`,
cast(CRITICAL_VALUE_REPORT.INPATIENT_DEPT_ID as STRING) `inpatient_dept_id`,
organization(CRITICAL_VALUE_REPORT.INPATIENT_DEPT_ID,
'org_no') `inpatient_dept_no`,
organization(CRITICAL_VALUE_REPORT.INPATIENT_DEPT_ID,
'org_name') `inpatient_dept_name`,
cast(CRITICAL_VALUE_REPORT.HOSPITAL_AREA_ID as STRING) `hospital_area_id`,
cast(CRITICAL_VALUE_REPORT.IS_DEL as SMALLINT) `is_del`,
CRITICAL_VALUE_REPORT.CREATED_AT `created_at`,
CRITICAL_VALUE_REPORT.MODIFIED_AT `modified_at`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(CRITICAL_VALUE_REPORT.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'WIN60' `sys_data_source`,
'${HOSPITAL_SOID}' `hosp_scope_soid`
from
`CRITICAL_VALUE_REPORT` `CRITICAL_VALUE_REPORT`
where
CRITICAL_VALUE_REPORT.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 7 (job379274564612356096 - CV_REPORT_ACTION_LOG)


```sql
select
cast(CV_REPORT_ACTION_LOG.CV_REPORT_ACTION_LOG_ID as STRING) `cv_report_action_log_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(CV_REPORT_ACTION_LOG.CV_REPORT_ID as STRING) `cv_report_id`,
cast(CV_REPORT_ACTION_LOG.CV_ACTIVITY_CODE as STRING) `cv_activity_code`,
valueset(CV_REPORT_ACTION_LOG.CV_ACTIVITY_CODE,
'value_no') `cv_activity_no`,
valueset(CV_REPORT_ACTION_LOG.CV_ACTIVITY_CODE,
'value_desc') `cv_activity_name`,
cast(CV_REPORT_ACTION_LOG.BIZ_EVENT_ID as STRING) `biz_event_id`,
cast(CV_REPORT_ACTION_LOG.ACTION_BY_DEPT_ID as STRING) `action_by_dept_id`,
organization(CV_REPORT_ACTION_LOG.ACTION_BY_DEPT_ID,
'org_no') `action_by_dept_no`,
organization(CV_REPORT_ACTION_LOG.ACTION_BY_DEPT_ID,
'org_name') `action_by_dept_name`,
cast(CV_REPORT_ACTION_LOG.ACTION_BY as STRING) `action_by`,
employeeinfo(CV_REPORT_ACTION_LOG.ACTION_BY,
'employee_no') `action_no`,
employeeinfo(CV_REPORT_ACTION_LOG.ACTION_BY,
'employee_name') `action_name`,
CV_REPORT_ACTION_LOG.ACTION_AT `action_at`,
cast(CV_REPORT_ACTION_LOG.OVERTIME_FLAG as STRING) `overtime_flag`,
cast(CV_REPORT_ACTION_LOG.MEMO as STRING) `memo`,
cast(CV_REPORT_ACTION_LOG.OPERATOR_ROLE_CODE as STRING) `operator_role_code`,
valueset(CV_REPORT_ACTION_LOG.OPERATOR_ROLE_CODE,
'value_no') `operator_role_no`,
valueset(CV_REPORT_ACTION_LOG.OPERATOR_ROLE_CODE,
'value_desc') `operator_role_name`,
cast(CV_REPORT_ACTION_LOG.CV_REPLY_CONTENT as STRING) `cv_reply_content`,
cast(CV_REPORT_ACTION_LOG.REACTION_DURATION as INTEGER) `reaction_duration`,
cast(CV_REPORT_ACTION_LOG.IS_DEL as SMALLINT) `is_del`,
CV_REPORT_ACTION_LOG.CREATED_AT `created_at`,
CV_REPORT_ACTION_LOG.MODIFIED_AT `modified_at`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(CV_REPORT_ACTION_LOG.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'WIN60' `sys_data_source`,
'${HOSPITAL_SOID}' `hosp_scope_soid`
from
`CV_REPORT_ACTION_LOG` `CV_REPORT_ACTION_LOG`
where
CV_REPORT_ACTION_LOG.MODIFIED_AT BETWEEN ${lowerbound}   
AND ${upperbound}
```

