# 作业: WiNEX-基础数据-字典-组织 - SQL脚本

共 11 个子作业

## 子作业 1 (job312122808912525312 - dict_dept_x_ward-科室病区对应)


```sql
select
cast(C.ORG_ID as STRING) `ward_id`,
cast(B.ORG_ID as STRING) `dept_id`,
basedataorganization(CAST(IFNULL(ORGANIZATION_CORRELATION.TARGET_ORG_ID,
B.HOSPITAL_SOID) AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
C.ORG_NO `ward_no`,
C.ORG_NAME `ward_name`,
B.ORG_NO `dept_no`,
B.ORG_NAME `dept_name`,
'1' `current_status`,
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
`BUSINESS_UNIT_CORRELATION` `A`
on A.SOURCE_ORG_ID = B.ORG_ID
and A.IS_DEL = 0
inner join
`ORGANIZATION` `C`
on A.TARGET_ORG_ID = C.ORG_ID
and C.IS_DEL = 0
AND C.ORG_STATUS = 98360
left join
`ORGANIZATION_CORRELATION` `ORGANIZATION_CORRELATION`
on B.ORG_ID = ORGANIZATION_CORRELATION.SOURCE_ORG_ID
and B.HOSPITAL_SOID = ORGANIZATION_CORRELATION.HOSPITAL_SOID
and ORGANIZATION_CORRELATION.TARGET_ORG_TYPE_CODE = 152637
AND ORGANIZATION_CORRELATION.IS_DEL = 0
where
B.IS_DEL = 0
AND B.ORG_STATUS = '98360'
AND B.ORG_TYPE_CODE IN (
'230267'
)
```

## 子作业 2 (job312120865439823872 - dict_dept字典-科室)


```sql
select
cast(A.ORG_ID as STRING) `dept_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
'WIN60' `sys_soid`,
A.ORG_NO `dept_no`,
A.ORG_NAME `dept_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
A.SHORTCUT `dept_abbr`,
cast(basedataorganization(CAST(IFNULL(ORGANIZATION_CORRELATION.TARGET_ORG_ID,
A.HOSPITAL_SOID) AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
CAST(A.HOSPITAL_SOID AS VARCHAR) `hospital_no`,
cast(M.ORG_NAME as STRING) `hospital_name`,
cast('${HOSPITAL_SOID}' as STRING) `branch_id`,
CAST(A.HOSPITAL_SOID AS VARCHAR) `branch_no`,
cast(M.ORG_NAME as STRING) `branch_name`,
cast(O.ORG_ID as STRING) `bill_dept_id`,
O.ORG_NO `bill_dept_no`,
cast(O.ORG_NAME as STRING) `bill_dept_name`,
J.MED_INSUR_BASIC_DATA_NO `insur_dept_no`,
J.MED_INSUR_BASIC_DATA_NAME `insur_dept_name`,
'-1' `group_dept_no`,
J.MED_INSUR_BASIC_DATA_NO `statistics_dept_no`,
cast(J.MED_INSUR_BASIC_DATA_NAME as STRING) `statistics_dept_name`,
cast(case E.BU_TYPE_CODE
when 256002 then '152189'
when 256003 then '152189'
when 399001826 then '152189'
when 399001827 then '152189'
when 399001828 then '152189'
when 399001829 then '152189'
when 399626307 then '152189'
when 399629785 then '152189'
when 399629786 then '152189'
when 399694528 then '152189'
when 256004 then '152190'
when 399001830 then '152190'
when 399001835 then '152190'
when 256005 then '152191'
when 399014671 then '152191'
when 399014672 then '152191'
when 399552173 then '152191'
when 399556328 then '152191'
when 399693621 then '152191'
when 399695042 then '152191'
when 256008 then '152192'
when 256006 then '152192'
when 256007 then '152192'
when 256009 then '152192'
when 399552172 then '152192'
when 399571246 then '152192'
when 399662139 then '152192'
else '152193'
end as STRING) `dept_category_code`,
valueset(E.BU_TYPE_CODE,
'value_no') `dept_category_no`,
cast(G.ENCOUNTER_TYPE_CODE as STRING) `dept_enc_type_code`,
CASE CAST(G.ENCOUNTER_TYPE_CODE AS VARCHAR(32))
WHEN '138138' 
THEN '1'
WHEN '138139' 
THEN '2'
WHEN '145236' 
THEN '3'
WHEN '145235' 
THEN '4'
WHEN '399629249' 
THEN '5'
WHEN '138141' 
THEN '6'
END `dept_enc_type_no`,
valueset(G.ENCOUNTER_TYPE_CODE,
'value_desc') `dept_enc_type_name`,
A.ORG_NO `stat_standard_no`,
cast(A.ORG_NAME as STRING) `stat_standard_name`,
CASE
WHEN CAST(A.ORG_STATUS AS VARCHAR(64)) = '98360' 
THEN '1'
ELSE '2'
END `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
'1' `is_sync`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
cast(A2.ORG_ID as  varchar) `master_dept_id`,
A2.ORG_NO `master_dept_no`,
cast(A2.ORG_NAME as STRING) `master_dept_name`
from
`ORGANIZATION` `A`
left join
`ORGANIZATION_CORRELATION` `ORGANIZATION_CORRELATION`
on ORGANIZATION_CORRELATION.SOURCE_ORG_ID = A.ORG_ID
and A.HOSPITAL_SOID = ORGANIZATION_CORRELATION.HOSPITAL_SOID
and ORGANIZATION_CORRELATION.TARGET_ORG_TYPE_CODE = 152637
AND ORGANIZATION_CORRELATION.IS_DEL = 0
left join
`ORGANIZATION_CORRELATION` `C`
on C.SOURCE_ORG_ID = A.ORG_ID
and A.HOSPITAL_SOID = C.HOSPITAL_SOID
and C.TARGET_ORG_TYPE_CODE = 152639
AND C.IS_DEL = 0
inner join
`BUSINESS_UNIT_X_BU_TYPE` `E`
on A.ORG_ID = E.ORG_ID
and A.HOSPITAL_SOID = E.HOSPITAL_SOID
and E.IS_DEL = 0
AND E.BU_TYPE_CODE not in (
399001826,
399001827,
399001828,
399001829)
left join
`ORGANIZATION_X_ENCOUNTER_TYPE` `G`
on A.ORG_ID = G.ORG_ID
and A.HOSPITAL_SOID = G.HOSPITAL_SOID
and G.IS_DEL = 0
left join
`BASIC_DATA_MAPPING` `H`
on A.ORG_ID = H.HIS_BASIC_DATA_ID
and H.IS_DEL = 0
left join
`MED_INSUR_BASIC_DATA` `J`
on H.MED_INSUR_BASIC_DATA_ID = J.MED_INSUR_BASIC_DATA_ID
and J.IS_DEL = 0
left join
`ORGANIZATION` `M`
on M.ORG_ID = ORGANIZATION_CORRELATION.TARGET_ORG_ID
left join
`ORGANIZATION` `O`
on C.TARGET_ORG_ID = O.ORG_ID
left join
`ORGANIZATION` `A2`
on A.PARENT_ORG_ID = A2.ORG_ID
where
A.ORG_TYPE_CODE IN (
'230267',
     '152638'
)
```

## 子作业 3 (job500389554278070275 - dict_dept科室层级更新)


```sql
select
sqlTable.dept_id `dept_id`,
sqlTable.hosp_scope_soid `hosp_scope_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.dept_level1_id `dept_level1_id`,
sqlTable.dept_level1_no `dept_level1_no`,
sqlTable.dept_level1_name `dept_level1_name`,
sqlTable.dept_level2_id `dept_level2_id`,
sqlTable.dept_level2_no `dept_level2_no`,
sqlTable.dept_level2_name `dept_level2_name`,
sqlTable.dept_level3_id `dept_level3_id`,
sqlTable.dept_level3_no `dept_level3_no`,
sqlTable.dept_level3_name `dept_level3_name`,
sqlTable.dept_level4_id `dept_level4_id`,
sqlTable.dept_level4_no `dept_level4_no`,
sqlTable.dept_level4_name `dept_level4_name`,
sqlTable.dept_level5_id `dept_level5_id`,
sqlTable.dept_level5_no `dept_level5_no`,
sqlTable.dept_level5_name `dept_level5_name`,
sqlTable.dept_level6_id `dept_level6_id`,
sqlTable.dept_level6_no `dept_level6_no`,
sqlTable.dept_level6_name `dept_level6_name`
from
`sqlTable` `sqlTable`
```

## 子作业 4 (job312142424028166144 - dict_drug_manufacturer-药品生产商)


```sql
select
cast(B.ORG_ID as STRING) `drug_mfr_id`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
B.ORG_NO `drug_mfr_no`,
B.ORG_NAME `drug_mfr_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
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
`ORGANIZATION` `B`
left join
`ORGANIZATION_CORRELATION` `A`
on A.SOURCE_ORG_ID = B.ORG_ID
and A.TARGET_ORG_TYPE_CODE = '152637'
where
B.ORG_TYPE_CODE = '152643'
AND B.IS_DEL = 0
AND B.ORG_STATUS = '98360'
AND B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 5 (job445399072423936 - dict_drug_supplier-数据裂变)


```sql
select
sqlTable.drug_supplier_id `drug_supplier_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.drug_supplier_no `drug_supplier_no`,
sqlTable.drug_supplier_name `drug_supplier_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.bank_name `bank_name`,
sqlTable.bank_account `bank_account`,
sqlTable.address `address`,
sqlTable.zipcode `zipcode`,
sqlTable.contact_name `contact_name`,
sqlTable.contact_phone `contact_phone`,
sqlTable.contact_email `contact_email`,
sqlTable.memo `memo`,
sqlTable.assignee_name `assignee_name`,
sqlTable.assignee_id_no `assignee_id_no`,
sqlTable.purchase_company_no `purchase_company_no`,
sqlTable.purchase_company_name `purchase_company_name`,
sqlTable.purchase_platform_no `purchase_platform_no`,
sqlTable.purchase_platform_name `purchase_platform_name`,
sqlTable.fax `fax`,
sqlTable.client_name `client_name`,
sqlTable.business_scope `business_scope`,
sqlTable.permit_no `permit_no`,
sqlTable.permit_valid_period `permit_valid_period`,
sqlTable.tax_reg_code `tax_reg_code`,
sqlTable.assign_period `assign_period`,
sqlTable.assign_date `assign_date`,
sqlTable.license_no `license_no`,
sqlTable.license_valid_period `license_valid_period`,
sqlTable.qa_agreement `qa_agreement`,
sqlTable.stat_standard_no `stat_standard_no`,
sqlTable.stat_standard_name `stat_standard_name`,
sqlTable.source_serial_no `source_serial_no`,
sqlTable.current_status `current_status`,
cast(sqlTable.is_del as SMALLINT) `is_del`,
sqlTable.created_at `created_at`,
sqlTable.modified_at `modified_at`,
sqlTable.hosp_scope_soid `hosp_scope_soid`,
sqlTable.sys_data_source `sys_data_source`,
sqlTable.is_sync `is_sync`,
sqlTable.local_created_at `local_created_at`,
sqlTable.local_modified_at `local_modified_at`,
cast(sqlTable.source_table_created_at as STRING) `source_table_created_at`,
sqlTable.local_table_created_at `local_table_created_at`
from
`sqlTable` `sqlTable`
```

## 子作业 6 (job312141992383952896 - dict_drug_supplier-药品供应商)


```sql
select
cast(B.ORG_ID as STRING) `drug_supplier_id`,
case
when B.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
B.ORG_NO `drug_supplier_no`,
B.ORG_NAME `drug_supplier_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
A.OPENING_BANK `bank_name`,
A.OPENING_BANK_ACCOUNT `bank_account`,
C.CONTACT_NO `contact_phone`,
'1' `current_status`,
cast(B.IS_DEL as SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
case
when B.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(B.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`ORGANIZATION` `B`
left join
`ENTERPRISE` `A`
on B.ORG_ID = A.ORG_ID
and B.HOSPITAL_SOID = A.HOSPITAL_SOID
and A.IS_DEL=0
left join
`ORGANIZATION_TELECOM` `C`
on A.ORG_ID = C.ORG_ID
and A.HOSPITAL_SOID = C.HOSPITAL_SOID
and C.IS_DEL=0
AND C.CONTACT_CODE='152790'
where
B.ORG_TYPE_CODE = '152642'
AND B.IS_DEL = 0
AND B.ORG_STATUS = '98360'
AND B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 7 (job312144180669790216 - dict_medical_team-医疗组)


```sql
select
cast(B.ORG_ID as STRING) `medical_team_id`,
cast(basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.ORG_NO `medical_team_no`,
B.ORG_NAME `medical_team_name`,
cast(D.EMPLOYEE_ID as STRING) `leader_id`,
D.EMPLOYEE_NO `leader_no`,
D.EMPLOYEE_NAME `leader_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
cast(A.HOSPITAL_SCOPE_FLAG as STRING) `all_hospital_valid_flag`,
cast(E.TARGET_ORG_ID as STRING) `dept_id`,
G.ORG_NO `dept_no`,
G.ORG_NAME `dept_name`,
cast(CAST(B.IS_DEL as INTEGER) AS SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
NOW() `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(B.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`ORGANIZATION` `B`
inner join
`MEDICAL_TEAM` `A`
on A.ORG_ID = B.ORG_ID
AND A.IS_DEL = 0
left join
`ORGANIZATION_X_EMPLOYEE` `C`
on A.ORG_ID = C.ORG_ID
AND C.IS_DEL = 0
AND C.MEDICAL_TEAM_ROLE_CODE = '399464698'
left join
`EMPLOYEE_INFO` `D`
on D.EMPLOYEE_ID = C.EMPLOYEE_ID
AND D.IS_DEL = 0
left join
`ORGANIZATION_CORRELATION` `E`
on E.SOURCE_ORG_ID = A.ORG_ID
AND E.TARGET_ORG_TYPE_CODE = '230267'
AND E.IS_DEL = 0
left join
`ORGANIZATION_CORRELATION` `ORGANIZATION_CORRELATION`
on ORGANIZATION_CORRELATION.SOURCE_ORG_ID = A.ORG_ID
AND ORGANIZATION_CORRELATION.TARGET_ORG_TYPE_CODE = '152637'
AND ORGANIZATION_CORRELATION.IS_DEL = 0
left join
`ORGANIZATION` `G`
on G.ORG_ID = E.TARGET_ORG_ID
where
B.ORG_TYPE_CODE = '959932'
AND B.IS_DEL = 0
AND B.ORG_STATUS = '98360'
```

## 子作业 8 (job312139110460897280 - dict_pharmacy-药房)


```sql
select
cast(B.ORG_ID as STRING) `pharmacy_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
B.ORG_NO `pharmacy_no`,
B.ORG_NAME `pharmacy_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
valueset(D.ENCOUNTER_TYPE_CODE,
'value_no') `sys_no`,
valueset(D.ENCOUNTER_TYPE_CODE,
'value_desc') `sys_name`,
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
`DRUG_STORAGE` `A`
inner join
`ORGANIZATION` `B`
on A.DRUG_STORAGE_ID = B.ORG_ID
and B.ORG_STATUS = '98360'
inner join
`PHARMACY` `C`
on A.DRUG_STORAGE_ID = C.DRUG_STORAGE_ID
and C.IS_DEL=0
inner join
`ORGANIZATION_X_ENCOUNTER_TYPE` `D`
on B.ORG_ID = D.ORG_ID
and D.IS_DEL=0
where
A.DRUG_STORAGE_TYPE_CODE = 307231
AND A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 9 (job312140302314321928 - dict_storage_drug-药库)


```sql
select
cast(B.ORG_ID as STRING) `storage_drug_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
B.ORG_NO `storage_drug_no`,
B.ORG_NAME `storage_drug_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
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
`DRUG_STORAGE` `A`
inner join
`ORGANIZATION` `B`
on A.DRUG_STORAGE_ID = B.ORG_ID
and B.IS_DEL=0
AND B.ORG_STATUS='98360'
inner join
`ORGANIZATION_X_ENCOUNTER_TYPE` `D`
on B.ORG_ID = D.ORG_ID
and D.IS_DEL=0
where
A.DRUG_STORAGE_TYPE_CODE = '307230'
AND A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 10 (job312141588657027072 - dict_storage_subs-库房)


```sql
select
cast(B.ORG_ID as STRING) `storage_subs_id`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
B.ORG_NO `storage_subs_no`,
B.ORG_NAME `storage_subs_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
valueset(A.SUBSTANCE_STORAGE_LEVEL_CODE,
'value_no') `storage_subs_level_no`,
valueset(A.SUBSTANCE_STORAGE_LEVEL_CODE,
'value_desc') `storage_subs_level_name`,
'1' `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`SUBSTANCE_STORAGE` `A`
inner join
`ORGANIZATION` `B`
on A.SUBSTANCE_STORAGE_ID = B.ORG_ID
and B.IS_DEL=0
AND B.ORG_STATUS='98360'
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 11 (job312122074473117752 - dict_ward字典-病区代码)


```sql
select
cast(A.ORG_ID as STRING) `ward_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
'WIN60' `sys_soid`,
A.ORG_NO `ward_no`,
A.ORG_NAME `ward_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
A.SHORTCUT `ward_abbr`,
A.ORG_NO `stat_standard_no`,
cast(A.ORG_NAME as STRING) `stat_standard_name`,
'1' `current_status`,
basedataorganization(CAST(IFNULL(ORGANIZATION_CORRELATION.TARGET_ORG_ID,
A.HOSPITAL_SOID) AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
cast(CAST(A.IS_DEL as int) AS SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`ORGANIZATION` `A`
left join
`ORGANIZATION_CORRELATION` `ORGANIZATION_CORRELATION`
on A.ORG_ID = ORGANIZATION_CORRELATION.SOURCE_ORG_ID
and A.HOSPITAL_SOID = ORGANIZATION_CORRELATION.HOSPITAL_SOID
and ORGANIZATION_CORRELATION.TARGET_ORG_TYPE_CODE = 152637
AND ORGANIZATION_CORRELATION.IS_DEL = 0
inner join
`BUSINESS_UNIT_X_BU_TYPE` `BUSINESS_UNIT_X_BU_TYPE`
on A.ORG_ID = BUSINESS_UNIT_X_BU_TYPE.ORG_ID
and A.IS_DEL = BUSINESS_UNIT_X_BU_TYPE.IS_DEL
inner join
`VALUE_SET` `VALUE_SET`
on (
(
BUSINESS_UNIT_X_BU_TYPE.BU_TYPE_CODE = 256003
AND VALUE_SET.VALUE_ID=98175
)
OR (
BUSINESS_UNIT_X_BU_TYPE.BU_TYPE_CODE = VALUE_SET.VALUE_ID
AND VALUE_SET.PARENT_VALUE_ID = 256003
and VALUE_SET.IS_DEL = 0
)
)
```

