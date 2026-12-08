# 作业: WiNEX-基础数据-字典-员工 - SQL脚本

共 4 个子作业

## 子作业 1 (job314517708399742976 - dict_employee_x_bill_dept员工与核算科室对应关系)


```sql
select
cast(A.EMPLOYEE_ID as STRING) `employee_id`,
cast(B.ORG_ID as STRING) `bill_dept_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
A.EMPLOYEE_NO `employee_no`,
A.EMPLOYEE_NAME `employee_name`,
B.ORG_NO `bill_dept_no`,
B.ORG_NAME `bill_dept_name`,
'1' `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`EMPLOYEE_INFO` `A`
inner join
`ORGANIZATION_X_EMPLOYEE` `C`
on A.EMPLOYEE_ID = C.EMPLOYEE_ID
and C.IS_DEL =0
AND C.ORGANIZATION_X_EMPLOYEE_TYPE=399633176
inner join
`ORGANIZATION` `B`
on C.ORG_ID = B.ORG_ID
and B.IS_DEL = 0
and B.ORG_TYPE_CODE in (
'230267',
'152638')
left join
`ORGANIZATION_CORRELATION` `F`
on F.SOURCE_ORG_ID = C.ORG_ID
and C.HOSPITAL_SOID = F.HOSPITAL_SOID
and F.TARGET_ORG_TYPE_CODE = '152637'
AND F.IS_DEL = 0
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 2 (job312142331686369280 - dict_employee_x_dept-字典-员工科室对应关系)


```sql
select
cast(C.EMPLOYEE_ID as STRING) `employee_id`,
cast(B.ORG_ID as STRING) `dept_id`,
cast(basedataorganization(CAST(C.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
C.EMPLOYEE_NO `employee_no`,
C.EMPLOYEE_NAME `employee_name`,
B.ORG_NO `dept_no`,
B.ORG_NAME `dept_name`,
cast(A.ORGANIZATION_X_EMPLOYEE_TYPE as STRING) `dept_x_employee_type_code`,
valueset(A.ORGANIZATION_X_EMPLOYEE_TYPE,
'value_no') `dept_x_employee_type_no`,
valueset(A.ORGANIZATION_X_EMPLOYEE_TYPE,
'value_desc') `dept_x_employee_type_name`,
'1' `current_status`,
cast(CAST(B.IS_DEL as INTEGER) AS SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(C.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
'1' `is_sync`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(B.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`ORGANIZATION` `B`
inner join
`ORGANIZATION_X_EMPLOYEE` `A`
on B.ORG_ID = A.ORG_ID
and A.IS_DEL = 0
inner join
`EMPLOYEE_INFO` `C`
on A.EMPLOYEE_ID = C.EMPLOYEE_ID
and A.HOSPITAL_SOID = C.HOSPITAL_SOID
and C.IS_DEL = 0
where
B.ORG_TYPE_CODE IN (
'230267',
     '152638'
)
AND B.ORG_STATUS = '98360'
AND C.EMPLOYEE_ID IS NOT NULL
```

## 子作业 3 (job312142832050059264 - dict_employee-员工代码)


```sql
select
cast(CAST(A.EMPLOYEE_ID AS VARCHAR(64)) AS STRING) `employee_id`,
cast(basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
A.EMPLOYEE_NO `employee_no`,
A.EMPLOYEE_NAME `employee_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
cast(C.ORG_ID as STRING) `dept_id`,
B.ORG_NO `dept_no`,
B.ORG_NAME `dept_name`,
cast(BUSINESS_UNIT_X_BU_TYPE.ORG_ID as STRING) `ward_id`,
cast(BUSINESS_UNIT_X_BU_TYPE.ORG_ID as STRING) `ward_no`,
cast(A.BIRTH_DATE as DATE) `birth_date`,
cast(A.GENDER_CODE as STRING) `sex_code`,
valueset(A.GENDER_CODE,
'value_no') `sex_no`,
valueset(A.GENDER_CODE,
'value_desc') `sex_name`,
cast(A.MARITAL_STATUS_CODE as STRING) `marital_status`,
valueset(A.MARITAL_STATUS_CODE,
'value_no') `marital_status_no`,
valueset(A.MARITAL_STATUS_CODE,
'value_desc') `marital_status_name`,
cast(A.EMPLOYMENT_TYPE_CODE as STRING) `employee_type_code`,
valueset(A.EMPLOYMENT_TYPE_CODE,
'value_no') `employee_type_no`,
valueset(A.EMPLOYMENT_TYPE_CODE,
'value_desc') `employee_type_name`,
cast(A.EXPERTISE_CODE as STRING) `highest_expertise_code`,
valueset(A.EXPERTISE_CODE,
'value_no') `highest_expertise_no`,
valueset(A.EXPERTISE_CODE,
'value_desc') `highest_expertise_name`,
cast(A.EMPLOYMENT_STATUS as STRING) `employee_status`,
valueset(A.EMPLOYMENT_STATUS,
'value_no') `employee_status_no`,
valueset(A.EMPLOYMENT_STATUS,
'value_desc') `employee_status_name`,
cast(A.PERSONAL_WORK_START_DATE as DATE) `entry_date_at`,
cast(A.PERSONAL_WORK_END_DATE as DATE) `resign_date_at`,
A.EMPLOYEE_INTRO `employee_intro_desc`,
D.IDCARD_NO `employee_id_no`,
E.CONTACT_NO `employee_phone`,
EMPLOYEE_MEDINS_INFO_CODE.MEDINS_INFO_CODE `medins_info_no`,
EMPLOYEE_MEDINS_INFO_CODE.LOCAL_MEDINS_INFO_NO `local_medins_info_no`,
'1' `current_status`,
cast(CAST(A.IS_DEL as INT) AS SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
cast(A.USER_ID as varchar) `user_id`,
cast(C.ADMIN_POSITION_CODE as varchar) `admin_position_code`,
valueset(C.ADMIN_POSITION_CODE,
'value_no') `admin_position_no`,
valueset(C.ADMIN_POSITION_CODE,
'value_desc') `admin_position_name`,
cast(A.EMPLOYEE_SPECIALTY as STRING) `nurscategory`,
cast(A.EMPLOYEE_SPECIALTY as STRING) `employee_specialty`,
MICI_DOCTOR_INFO_SH.NATIONAL_MED_LIST_CODG_NO `national_medins_info_no`,
A.PORTRAIT_URL `portrait_url`,
A.SIGNATURE_URL `signature_url`,
A.SIGNATURE_HASH `signature_hash`
from
`EMPLOYEE_INFO` `A`
inner join
`ORGANIZATION_X_EMPLOYEE` `C`
on A.EMPLOYEE_ID = C.EMPLOYEE_ID
and C.IS_DEL =0
AND A.IS_DEL=0
AND C.ORGANIZATION_X_EMPLOYEE_TYPE='399566319'
inner join
`ORGANIZATION` `B`
on C.ORG_ID = B.ORG_ID
left join
`EMPLOYEE_IDCARD` `D`
on D.EMPLOYEE_ID = A.EMPLOYEE_ID
and D.IS_DEL = 0
AND D.IDCARD_TYPE_CODE = 152626
left join
`EMPLOYEE_TELECOM` `E`
on E.EMPLOYEE_ID = A.EMPLOYEE_ID
and E.IS_DEL = 0
AND E.CONTACT_CODE = 152790
left join
`BUSINESS_UNIT_X_BU_TYPE` `BUSINESS_UNIT_X_BU_TYPE`
on B.ORG_ID = BUSINESS_UNIT_X_BU_TYPE.ORG_ID
and BUSINESS_UNIT_X_BU_TYPE.IS_DEL = 0
AND BUSINESS_UNIT_X_BU_TYPE.BU_TYPE_CODE in(
399001826,
399001827,
399001828,
399001829)
left join
`EMPLOYEE_MEDINS_INFO_CODE` `EMPLOYEE_MEDINS_INFO_CODE`
on A.EMPLOYEE_ID = EMPLOYEE_MEDINS_INFO_CODE.EMPLOYEE_ID
and A.HOSPITAL_SOID = EMPLOYEE_MEDINS_INFO_CODE.HOSPITAL_SOID
left join
`MICI_DOCTOR_INFO_SH` `MICI_DOCTOR_INFO_SH`
on A.EMPLOYEE_NO = MICI_DOCTOR_INFO_SH.DOCTOR_NO
```

## 子作业 4 (job312141614426830848 - dict_medical_team_x_employee-字典-医疗组与医生对应关系)


```sql
select
cast(B.ORG_ID as STRING) `medical_team_id`,
cast(A.EMPLOYEE_ID as STRING) `employee_id`,
cast(basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.ORG_NO `medical_team_no`,
B.ORG_NAME `medical_team_name`,
IFNULL(C.EMPLOYEE_NO,
'NA') `employee_no`,
C.EMPLOYEE_NAME `employee_name`,
cast(CAST(B.IS_DEL as INTEGER) AS SMALLINT) `is_del`,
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
`ORGANIZATION` `B`
inner join
`ORGANIZATION_X_EMPLOYEE` `A`
on B.ORG_ID = A.ORG_ID
and A.IS_DEL = 0
inner join
`EMPLOYEE_INFO` `C`
on A.EMPLOYEE_ID = C.EMPLOYEE_ID
and C.IS_DEL = 0
left join
`ORGANIZATION_CORRELATION` `ORGANIZATION_CORRELATION`
on B.ORG_ID = ORGANIZATION_CORRELATION.SOURCE_ORG_ID
and B.HOSPITAL_SOID = ORGANIZATION_CORRELATION.HOSPITAL_SOID
and ORGANIZATION_CORRELATION.TARGET_ORG_TYPE_CODE = 152637
AND ORGANIZATION_CORRELATION.IS_DEL = 0
where
B.ORG_TYPE_CODE = '959932'
AND B.ORG_STATUS = '98360'
AND A.EMPLOYEE_ID IS NOT NULL
```

