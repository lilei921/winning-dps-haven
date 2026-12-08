# 作业: WiNEX-基础数据-字典-就诊科目服务 - SQL脚本

共 3 个子作业

## 子作业 1 (job312135408199088128 - dict_register_category-字典-挂号类别)


```sql
select
cast(B.ESS_CATEGORY_ID as STRING) `register_category_id`,
cast(basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.ESS_CATEGORY_NO `register_category_no`,
B.ESS_CATEGORY_NAME `register_category_name`,
cast(C.ENCOUNTER_TYPE_CODE as STRING) `parent_register_category_id`,
valueset(C.ENCOUNTER_TYPE_CODE,
'value_no') `parent_register_category_no`,
valueset(C.ENCOUNTER_TYPE_CODE,
'value_desc') `parent_register_category_name`,
cast(B.ESS_CATEGORY_STATISTIC_CODE as STRING) `ess_category_statistic_code`,
valueset(B.ESS_CATEGORY_STATISTIC_CODE,
'value_no') `ess_category_statistic_no`,
valueset(B.ESS_CATEGORY_STATISTIC_CODE,
'value_desc') `ess_category_statistic_name`,
'1' `current_status`,
cast(B.IS_DEL as SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
'1' `is_sync`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
NOW() `local_modified_at`,
cast(B.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
cast(B.ESS_CATEGORY_CODE as varchar) `ess_category_code`,
valueset(B.ESS_CATEGORY_CODE,
'value_no') `ess_category_no`,
valueset(B.ESS_CATEGORY_CODE,
'value_desc') `ess_category_name`
from
`ESS_CATEGORY` `B`
left join
`ESS_CATE_RELATED_ENC_TYPE` `C`
on C.ESS_CATEGORY_ID = B.ESS_CATEGORY_ID
where
B.IS_DEL = 0
```

## 子作业 2 (job427502032971622401 - enc_subject_service-就诊科目服务)


```sql
select
cast(ENC_SUBJ_SERVICE.ESS_ID as STRING) `ess_id`,
case
when ENC_SUBJ_SERVICE.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(ENC_SUBJ_SERVICE.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
cast(ENC_SUBJ_SERVICE.CLINIC_AREA_ESS_ID as STRING) `clinic_area_ess_id`,
cast(ENC_SUBJ_SERVICE.ESS_EXPIRY_DATE_ID as STRING) `ess_expiry_date_id`,
ENC_SUBJ_SERVICE.ESS_NO `ess_no`,
cast(ENC_SUBJ_SERVICE.ESS_NAME as STRING) `ess_name`,
cast(ENC_SUBJ_SERVICE.ESS_NAME_2ND as STRING) `ess_name_2nd`,
cast(ENC_SUBJ_SERVICE.ESS_DESC as STRING) `ess_desc`,
cast(ESS_RELATED_CATEGORY.ESS_CATEGORY_ID as varchar) `register_category_id`,
esscategory(      cast(ESS_RELATED_CATEGORY.ESS_CATEGORY_ID as varchar),
'ESS_CATEGORY_NO'    ) `register_category_no`,
esscategory(      cast(ESS_RELATED_CATEGORY.ESS_CATEGORY_ID as varchar),
'ESS_CATEGORY_NAME'    ) `register_category_name`,
ENC_SUBJ_SERVICE.PINYIN `pinyin`,
ENC_SUBJ_SERVICE.WUBI `wubi`,
'${HOSPITAL_SOID}' `branch_id`,
'${HOSPITAL_SOID}' `branch_no`,
cast(ENC_SUBJ_SERVICE.ENC_DEPT_ID as STRING) `enc_dept_id`,
organization(ENC_SUBJ_SERVICE.ENC_DEPT_ID,
'org_no') `enc_dept_no`,
organization(ENC_SUBJ_SERVICE.ENC_DEPT_ID,
'org_name') `enc_dept_name`,
cast(ENC_SUBJ_SERVICE.MEDICAL_TEAM_ID as STRING) `medical_team_id`,
organization(ENC_SUBJ_SERVICE.MEDICAL_TEAM_ID,
'org_no') `medical_team_no`,
organization(ENC_SUBJ_SERVICE.MEDICAL_TEAM_ID,
'org_name') `medical_team_name`,
cast(ENC_SUBJ_SERVICE.ESS_TYPE_CODE as STRING) `ess_type_code`,
valueset(ENC_SUBJ_SERVICE.ESS_TYPE_CODE,
'value_no') `ess_type_no`,
valueset(ENC_SUBJ_SERVICE.ESS_TYPE_CODE,
'value_desc') `ess_type_name`,
cast(ENC_SUBJ_SERVICE.ESS_GENERIC_FLAG as STRING) `ess_generic_flag`,
cast(ENC_SUBJ_SERVICE.TRIAGE_FLAG as STRING) `triage_flag`,
cast(ENC_SUBJ_SERVICE.ENABLED_FLAG as STRING) `enabled_flag`,
cast(ENC_SUBJ_SERVICE.SINGLE_ENCOUNTER_MODE_FLAG as STRING) `single_encounter_mode_flag`,
cast(ENC_SUBJ_SERVICE.ENCOUNTER_MODE_CODE as STRING) `encounter_mode_code`,
cast(ENC_SUBJ_SERVICE.APPOINTMENT_NUM_TAKE_CODE as STRING) `appointment_num_take_code`,
cast(ENC_SUBJ_SERVICE.HANDLE_SLOT_CNL_TYPE_CODE as STRING) `handle_slot_cnl_type_code`,
cast(ENC_SUBJ_SERVICE.IS_DEL as SMALLINT) `is_del`,
ENC_SUBJ_SERVICE.CREATED_AT `created_at`,
ENC_SUBJ_SERVICE.MODIFIED_AT `modified_at`,
case
when ENC_SUBJ_SERVICE.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(ENC_SUBJ_SERVICE.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(ENC_SUBJ_SERVICE.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`ENC_SUBJ_SERVICE` `ENC_SUBJ_SERVICE`
left join
`ESS_RELATED_CATEGORY` `ESS_RELATED_CATEGORY`
on ENC_SUBJ_SERVICE.ESS_ID = ESS_RELATED_CATEGORY.ESS_ID
and ESS_RELATED_CATEGORY.IS_DEL = 0
where
ENC_SUBJ_SERVICE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 3 (job445397926141952 - enc_subject_service-数据裂变)


```sql
select
sqlTable.ess_id `ess_id`,
sqlTable.org_id `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.clinic_area_ess_id `clinic_area_ess_id`,
sqlTable.ess_expiry_date_id `ess_expiry_date_id`,
sqlTable.ess_no `ess_no`,
sqlTable.ess_name `ess_name`,
sqlTable.ess_name_2nd `ess_name_2nd`,
sqlTable.ess_desc `ess_desc`,
sqlTable.register_category_id `register_category_id`,
sqlTable.register_category_no `register_category_no`,
sqlTable.register_category_name `register_category_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.branch_id `branch_id`,
sqlTable.branch_no `branch_no`,
sqlTable.branch_name `branch_name`,
sqlTable.enc_dept_id `enc_dept_id`,
sqlTable.enc_dept_no `enc_dept_no`,
sqlTable.enc_dept_name `enc_dept_name`,
sqlTable.medical_team_id `medical_team_id`,
sqlTable.medical_team_no `medical_team_no`,
sqlTable.medical_team_name `medical_team_name`,
sqlTable.ess_type_code `ess_type_code`,
sqlTable.ess_type_no `ess_type_no`,
sqlTable.ess_type_name `ess_type_name`,
sqlTable.ess_generic_flag `ess_generic_flag`,
sqlTable.triage_flag `triage_flag`,
sqlTable.enabled_flag `enabled_flag`,
sqlTable.single_encounter_mode_flag `single_encounter_mode_flag`,
sqlTable.encounter_mode_code `encounter_mode_code`,
sqlTable.appointment_num_take_code `appointment_num_take_code`,
sqlTable.handle_slot_cnl_type_code `handle_slot_cnl_type_code`,
sqlTable.stat_standard_no `stat_standard_no`,
sqlTable.stat_standard_name `stat_standard_name`,
sqlTable.source_serial_no `source_serial_no`,
cast(sqlTable.is_del as SMALLINT) `is_del`,
sqlTable.created_at `created_at`,
sqlTable.modified_at `modified_at`,
sqlTable.org_id `hosp_scope_soid`,
sqlTable.sys_data_source `sys_data_source`,
sqlTable.is_sync `is_sync`,
sqlTable.local_created_at `local_created_at`,
sqlTable.local_modified_at `local_modified_at`,
sqlTable.source_table_created_at `source_table_created_at`,
sqlTable.local_table_created_at `local_table_created_at`
from
`sqlTable` `sqlTable`
```

