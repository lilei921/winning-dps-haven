# 作业: WiNEX-基础数据-字典-位置 - SQL脚本

共 4 个子作业

## 子作业 1 (job312123843999643648 - dict_bed-字典-床位)


```sql
select
cast(B.INPAT_BED_SERVICE_ID as STRING) `bed_id`,
cast(A.WARD_ID as STRING) `ward_id`,
cast(B.INPAT_ROOM_ID as STRING) `room_id`,
cast(basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
cast(B.BED_NO as STRING) `bed_no`,
B.BED_NO `bed_name`,
'145235' `encounter_type_code`,
'4' `encounter_type_no`,
cast(B.BED_TYPE_CODE as STRING) `bed_type_code`,
valueset(B.BED_TYPE_CODE,
'value_no') `bed_type_no`,
valueset(B.BED_TYPE_CODE,
'value_desc') `bed_type_name`,
'399297209' `bed_status_code`,
'1' `bed_status_no`,
organization(A.WARD_ID,
'org_no') `ward_no`,
organization(A.WARD_ID,
'org_name') `ward_name`,
cast(B.DEPT_ID as STRING) `dept_id`,
organization(B.DEPT_ID,
'org_no') `dept_no`,
organization(B.DEPT_ID,
'org_name') `dept_name`,
A.INPAT_ROOM_NO `room_no`,
A.ROOM_NAME `room_name`,
cast(A.ROOM_TYPE_CODE as STRING) `room_type_code`,
valueset(A.ROOM_TYPE_CODE,
'value_no') `room_type_no`,
valueset(A.ROOM_TYPE_CODE,
'value_desc') `room_type_name`,
cast(B.MEDICAL_TEAM_ID as STRING) `medical_team_id`,
organization(B.MEDICAL_TEAM_ID,
'org_no') `medical_team_no`,
organization(B.MEDICAL_TEAM_ID,
'org_name') `medical_team_name`,
cast(B.BED_ATTRIBUTE_CODE as STRING) `bed_attribute_code`,
valueset(B.BED_ATTRIBUTE_CODE,
'value_no') `bed_attribute_no`,
valueset(B.BED_ATTRIBUTE_CODE,
'value_desc') `bed_attribute_name`,
cast(B.BED_AGE_TYPE_CODE as STRING) `bed_age_type_code`,
valueset(B.BED_AGE_TYPE_CODE,
'value_no') `bed_age_type_no`,
valueset(B.BED_AGE_TYPE_CODE,
'value_desc') `bed_age_type_name`,
cast(B.BED_SEX_TYPE_CODE as STRING) `bed_sex_type_code`,
valueset(B.BED_SEX_TYPE_CODE,
'value_no') `bed_sex_type_no`,
valueset(B.BED_SEX_TYPE_CODE,
'value_desc') `bed_sex_type_name`,
organization(A.LOCATION_ID,
'org_no') `location_desc`,
valueset(B.ENABLED_FLAG,
'value_no') `current_status`,
cast(B.IS_DEL as SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(B.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`INPATIENT_BED_SERVICE` `B`
inner join
`INPATIENT_ROOM` `A`
on A.INPAT_ROOM_ID = B.INPAT_ROOM_ID
AND B.HOSPITAL_SOID = A.HOSPITAL_SOID
left join
`ORGANIZATION_CORRELATION` `ORGANIZATION_CORRELATION`
on ORGANIZATION_CORRELATION.SOURCE_ORG_ID = COALESCE(B.DEPT_ID,
A.WARD_ID)
AND ORGANIZATION_CORRELATION.TARGET_ORG_TYPE_CODE = 152637
AND ORGANIZATION_CORRELATION.IS_DEL = 0
AND B.HOSPITAL_SOID = ORGANIZATION_CORRELATION.HOSPITAL_SOID
where
B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 2 (job312131224900941824 - dict_clinic_area-字典-诊区)


```sql
select
cast(B.CLINIC_AREA_ID as STRING) `clinic_area_id`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
cast(organization(B.BU_ID,
'org_no') AS STRING) `clinic_area_no`,
cast(organization(B.BU_ID,
'org_name') AS STRING) `clinic_area_name`,
cast(B.TRIAGE_SERVICE_CLASS_CODE as STRING) `triage_class_code`,
cast(valueset(B.TRIAGE_SERVICE_CLASS_CODE,
'value_no') AS STRING) `triage_class_no`,
cast(valueset(B.TRIAGE_SERVICE_CLASS_CODE,
'value_desc') AS STRING) `triage_class_name`,
cast(B.WAITING_MODE_CODE as STRING) `waiting_mode_code`,
cast(valueset(B.WAITING_MODE_CODE,
'value_no') AS STRING) `waiting_mode_no`,
cast(valueset(B.WAITING_MODE_CODE,
'value_desc') AS STRING) `waiting_mode_name`,
'1' `current_status`,
cast(B.IS_DEL as SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(B.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`CLINIC_AREA` `B`
where
B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
AND  B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 3 (job312131645807736832 - dict_clinic_room-字典-诊间)


```sql
select
cast(B.CLINIC_ROOM_ID as STRING) `clinic_room_id`,
cast(B.CLINIC_AREA_ID as STRING) `clinic_area_id`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
cast(B.CLINIC_ROOM_ID as STRING) `clinic_room_no`,
B.CLINIC_ROOM_NAME `clinic_room_name`,
cast(organization(CLINIC_AREA.BU_ID,
'org_no') AS STRING) `clinic_area_no`,
cast(organization(CLINIC_AREA.BU_ID,
'org_name') AS STRING) `clinic_area_name`,
'1' `current_status`,
cast(B.IS_DEL as SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
B.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(B.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`CLINIC_ROOM` `B`
left join
`CLINIC_AREA` `CLINIC_AREA`
on B.CLINIC_AREA_ID = CLINIC_AREA.CLINIC_AREA_ID
and B.HOSPITAL_SOID = CLINIC_AREA.HOSPITAL_SOID
where
B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 4 (job312145439095207936 - dict_inp_room-字典-住院病房)


```sql
select
cast(INPATIENT_ROOM.INPAT_ROOM_ID as STRING) `inp_room_id`,
cast(INPATIENT_ROOM.WARD_ID as STRING) `ward_id`,
basedataorganization(CAST(INPATIENT_ROOM.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
INPATIENT_ROOM.INPAT_ROOM_NO `inp_room_no`,
cast(INPATIENT_ROOM.ROOM_NAME as STRING) `inp_room_name`,
organization(INPATIENT_ROOM.WARD_ID,
'org_no') `ward_no`,
organization(INPATIENT_ROOM.WARD_ID,
'org_name') `ward_name`,
cast(INPATIENT_BED_SERVICE.DEPT_ID as STRING) `dept_id`,
organization(INPATIENT_BED_SERVICE.DEPT_ID,
'org_no') `dept_no`,
organization(INPATIENT_BED_SERVICE.DEPT_ID,
'org_name') `dept_name`,
cast(INPATIENT_ROOM.ROOM_GRADE_CODE as STRING) `room_grade_code`,
valueset(INPATIENT_ROOM.ROOM_GRADE_CODE,
'value_no') `room_grade_no`,
valueset(INPATIENT_ROOM.ROOM_GRADE_CODE,
'value_desc') `room_grade_name`,
cast(INPATIENT_ROOM.ROOM_TYPE_CODE as STRING) `room_type_code`,
valueset(INPATIENT_ROOM.ROOM_TYPE_CODE,
'value_no') `room_type_no`,
valueset(INPATIENT_ROOM.ROOM_TYPE_CODE,
'value_desc') `room_type_name`,
cast(INPATIENT_ROOM.ROOM_CLASS_CODE as STRING) `room_class_code`,
valueset(INPATIENT_ROOM.ROOM_CLASS_CODE,
'value_no') `room_class_no`,
valueset(INPATIENT_ROOM.ROOM_CLASS_CODE,
'value_desc') `room_class_name`,
cast(INPATIENT_ROOM.VIRTUAL_ROOM_FLAG as STRING) `virtual_room_flag`,
organization(INPATIENT_ROOM.LOCATION_ID,
'org_desc') `location_desc`,
'1' `current_status`,
cast(INPATIENT_ROOM.IS_DEL as SMALLINT) `is_del`,
INPATIENT_ROOM.CREATED_AT `created_at`,
INPATIENT_ROOM.MODIFIED_AT `modified_at`,
basedataorganization(CAST(INPATIENT_ROOM.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`INPATIENT_ROOM` `INPATIENT_ROOM`
inner join
`INPATIENT_BED_SERVICE` `INPATIENT_BED_SERVICE`
on INPATIENT_ROOM.INPAT_ROOM_ID = INPATIENT_BED_SERVICE.INPAT_ROOM_ID
and INPATIENT_ROOM.HOSPITAL_SOID = INPATIENT_BED_SERVICE.HOSPITAL_SOID
where
INPATIENT_ROOM.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

