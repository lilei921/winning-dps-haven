# 作业: WiNEX-基础数据-其他 - SQL脚本

共 13 个子作业

## 子作业 1 (job448292717668591619 - dict_customer_type)


```sql
select
cast(sqlTable.customer_type_id as STRING) `customer_type_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.customer_type_no `customer_type_no`,
cast(sqlTable.customer_type_name as STRING) `customer_type_name`,
cast(sqlTable.customer_type_lv_code as STRING) `customer_type_lv_code`,
cast(sqlTable.customer_type_lv_no as STRING) `customer_type_lv_no`,
cast(sqlTable.customer_type_lv_name as STRING) `customer_type_lv_name`,
cast(sqlTable.customer_type_category_code as STRING) `customer_type_category_code`,
cast(sqlTable.customer_type_category_no as STRING) `customer_type_category_no`,
cast(sqlTable.customer_type_category_name as STRING) `customer_type_category_name`,
cast(sqlTable.member_level_code as STRING) `member_level_code`,
cast(sqlTable.member_level_no as STRING) `member_level_no`,
cast(sqlTable.member_level_name as STRING) `member_level_name`,
cast(sqlTable.commercial_insurance_flag as STRING) `commercial_insurance_flag`,
cast(sqlTable.customer_kinsman_flag as STRING) `customer_kinsman_flag`,
cast(sqlTable.relevance_firm_flag as STRING) `relevance_firm_flag`,
cast(sqlTable.allow_sign_identity_flag as STRING) `allow_sign_identity_flag`,
cast(sqlTable.enabled_flag as STRING) `enabled_flag`,
cast(sqlTable.display_seq as STRING) `display_seq`,
cast(sqlTable.display_name as STRING) `display_name`,
cast(sqlTable.memo as STRING) `memo`,
cast(sqlTable.is_del as SMALLINT) `is_del`,
sqlTable.created_at `created_at`,
sqlTable.modified_at `modified_at`,
sqlTable.hosp_scope_soid `hosp_scope_soid`,
sqlTable.sys_data_source `sys_data_source`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(sqlTable.source_table_created_at as STRING) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
sqlTable.font_color `font_color`,
sqlTable.back_ground_color `back_ground_color`,
cast(sqlTable.icon_base64 as STRING) `icon_base64`,
sqlTable.display_mode `display_mode`
from
`sqlTable` `sqlTable`
```

## 子作业 2 (job312138655194363904 - dict_dx_mahp-字典-病案诊断)


```sql
select
cast(cast(B.CLI_DIAG_ID as varchar) AS STRING) `dx_mahp_id`,
cast(case
when B.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end as STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.CLI_DIAG_NO `dx_mahp_no`,
B.CLI_DIAG_NAME `dx_mahp_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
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
B.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`CLI_DIAG` `B`
inner join
`CLI_DIAG_CODE_SYSTEM` `E`
on B.DIAG_CODE_SYSTEM_ID = E.DIAG_CODE_SYSTEM_ID
left join
`CLI_DIAG_SYSTEM_MAPPING` `F`
on E.DIAG_CODE_SYSTEM_ID = F.TARGET_DIAG_CODE_SYSTEM_ID
and F.IS_DEL=0
where
E.DIAG_CODE_SYSTEM_ID IN (
'494849',
     '399303856'
)
```

## 子作业 3 (job445398964637696 - dict_dx_mahp-数据裂变)


```sql
select
sqlTable.dx_mahp_id `dx_mahp_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.dx_mahp_no `dx_mahp_no`,
sqlTable.dx_mahp_name `dx_mahp_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.dx_english_name `dx_english_name`,
sqlTable.icd_version_no `icd_version_no`,
sqlTable.icd_version_name `icd_version_name`,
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

## 子作业 4 (job312139799803148288 - dict_frequency-字典-频次)


```sql
select
cast(FREQUENCY.FREQ_ID as STRING) `frequency_id`,
basedataorganization(CAST(FREQUENCY.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
FREQUENCY.FREQ_NO `frequency_no`,
cast(FREQUENCY.FREQ_NAME as STRING) `frequency_name`,
cast(FREQUENCY.FREQ_NAME_CN as STRING) `frequency_cn_name`,
FREQUENCY.SHORTCUT `shortcut`,
cast(FREQUENCY.FREQ_TIMES as STRING) `freq_count`,
cast(FREQUENCY.FREQ_PERIOD as STRING) `freq_period`,
cast(FREQUENCY.FREQ_PERIOD_UNIT_CODE as STRING) `freq_period_unit_code`,
valueset(FREQUENCY.FREQ_PERIOD_UNIT_CODE,
'value_no') `freq_period_unit_no`,
valueset(FREQUENCY.FREQ_PERIOD_UNIT_CODE,
'value_desc') `freq_period_unit_name`,
'1' `current_status`,
cast(FREQUENCY.IS_DEL as SMALLINT) `is_del`,
FREQUENCY.CREATED_AT `created_at`,
FREQUENCY.MODIFIED_AT `modified_at`,
basedataorganization(CAST(FREQUENCY.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(FREQUENCY.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`FREQUENCY` `FREQUENCY`
where
FREQUENCY.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 5 (job312140261512132612 - dict_med_disp_window-字典-发药窗口)


```sql
select
cast(B.STORAGE_WIN_ID as STRING) `med_disp_window_id`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
B.STORAGE_WIN_NO `med_disp_window_no`,
B.STORAGE_WIN_NAME `med_disp_window_name`,
cast(a.STORAGE_WIN_SERVICE_TYPE_CODE as STRING) `window_type_code`,
cast(valueset(a.STORAGE_WIN_SERVICE_TYPE_CODE,
'value_no') AS STRING) `window_type_no`,
cast(valueset(a.STORAGE_WIN_SERVICE_TYPE_CODE,
'value_desc') AS STRING) `window_type_name`,
'1' `current_status`,
cast(B.IS_DEL as SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
B.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`STORAGE_WINDOW` `B`
inner join
`STORAGE_WINDOW_SERVICE_TYPE` `a`
on B.STORAGE_WIN_ID = a.STORAGE_WIN_ID
and a.STORAGE_WIN_SERVICE_TYPE_CODE  in (
'399212752',
'399212751')
where
B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 6 (job312140867102521344 - dict_med_insur_category-字典-院内医疗保险分类)


```sql
select
cast(B.MED_INSUR_CATEGORY_ID as STRING) `med_insur_category_id`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
cast(B.MED_INSUR_CATEGORY_ID as STRING) `med_insur_category_no`,
B.MED_INSUR_CATEGORY_NAME `med_insur_category_name`,
'1' `current_status`,
cast(B.IS_DEL as SMALLINT) `is_del`,
B.CREATED_AT `created_at`,
B.MODIFIED_AT `modified_at`,
basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
B.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`MED_INSUR_CATEGORY` `B`
where
B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 7 (job312140590077130752 - dict_med_insur-字典-院内医疗保险)


```sql
select
cast(MED_INSTI_MEDICAL_INSURANCE.MED_INSTI_INSUR_ID as STRING) `med_insur_id`,
cast(MED_INSUR_CATEGORY.MED_INSUR_CATEGORY_ID as STRING) `med_insur_category_id`,
basedataorganization(CAST(MED_INSTI_MEDICAL_INSURANCE.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
MED_INSTI_MEDICAL_INSURANCE.MED_INSTI_INSUR_NO `med_insur_no`,
cast(MED_INSTI_MEDICAL_INSURANCE.MED_INSTI_INSUR_NAME as STRING) `med_insur_name`,
MED_INSTI_MEDICAL_INSURANCE.PINYIN `pinyin`,
MED_INSTI_MEDICAL_INSURANCE.WUBI `wubi`,
cast(MED_INSUR_CATEGORY.MED_INSUR_CATEGORY_ID as STRING) `med_insur_category_no`,
MED_INSUR_CATEGORY.MED_INSUR_CATEGORY_NAME `med_insur_category_name`,
cast(MED_INSTI_MEDICAL_INSURANCE.MED_INSUR_TYPE_CODE as STRING) `med_insur_type_code`,
valueset(MED_INSTI_MEDICAL_INSURANCE.MED_INSUR_TYPE_CODE,
'value_no') `med_insur_type_no`,
valueset(MED_INSTI_MEDICAL_INSURANCE.MED_INSUR_TYPE_CODE,
'value_desc') `med_insur_type_name`,
cast(MED_INSTI_MEDICAL_INSURANCE.RECONCILIATION_CYCLE_CODE as STRING) `reconciliation_cycle_code`,
valueset(MED_INSTI_MEDICAL_INSURANCE.RECONCILIATION_CYCLE_CODE,
'value_no') `reconciliation_cycle_no`,
valueset(MED_INSTI_MEDICAL_INSURANCE.RECONCILIATION_CYCLE_CODE,
'value_desc') `reconciliation_cycle_name`,
MED_INSTI_MEDICAL_INSURANCE.MEDICINE_SELF_PAY_RATIO `medicine_self_pay_ratio`,
MED_INSTI_MEDICAL_INSURANCE.NON_MEDICINE_SELF_PAY_RATIO `non_medicine_self_pay_ratio`,
cast(MED_INSTI_MEDICAL_INSURANCE.SETTLEMENT_PRIORITY as INTEGER) `settlement_priority`,
cast(MED_INSTI_MEDICAL_INSURANCE.DUAL_CHANNEL_MEDICINE_FLAG as STRING) `dual_channel_medicine_flag`,
cast(MED_INSTI_MEDICAL_INSURANCE.CONTRACT_REQUIRED_FLAG as STRING) `contract_required_flag`,
'1' `current_status`,
cast(MED_INSTI_MEDICAL_INSURANCE.IS_DEL as SMALLINT) `is_del`,
MED_INSTI_MEDICAL_INSURANCE.CREATED_AT `created_at`,
MED_INSTI_MEDICAL_INSURANCE.MODIFIED_AT `modified_at`,
basedataorganization(CAST(MED_INSTI_MEDICAL_INSURANCE.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(MED_INSTI_MEDICAL_INSURANCE.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`MED_INSTI_MEDICAL_INSURANCE` `MED_INSTI_MEDICAL_INSURANCE`
inner join
`MED_INSUR_CATEGORY` `MED_INSUR_CATEGORY`
on MED_INSTI_MEDICAL_INSURANCE.MED_INSTI_INTERFACE_ID = MED_INSUR_CATEGORY.MED_INSTI_INTERFACE_ID
and MED_INSUR_CATEGORY.IS_DEL=0
where
MED_INSTI_MEDICAL_INSURANCE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 8 (job312139232867465228 - dict_surg_operation_mahp-字典-病案首页手术操作)


```sql
select
cast(cast(B.SURGERY_CLASS_OP_ID AS varchar) AS STRING) `surg_operation_mahp_id`,
case
when B.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
B.SURGERY_CLASS_OP_NO `surg_operation_mahp_no`,
B.SURGERY_CLASS_OP_NAME `surg_operation_mahp_name`,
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
B.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`SURGERY_CLASSITY_OPERATE` `B`
where
SURGERY_CODE_SYSTEM_ID = '399113173'
AND  B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 9 (job447463784812544 - dict_surg_operation_mahp-数据裂变)


```sql
select
sqlTable.surg_operation_mahp_id `surg_operation_mahp_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.surg_operation_mahp_no `surg_operation_mahp_no`,
sqlTable.surg_operation_mahp_name `surg_operation_mahp_name`,
sqlTable.surg_type_code `surg_type_code`,
sqlTable.surg_type_no `surg_type_no`,
sqlTable.surg_type_name `surg_type_name`,
sqlTable.surg_level_no `surg_level_no`,
sqlTable.surg_level_name `surg_level_name`,
sqlTable.category_code `category_code`,
sqlTable.category_no `category_no`,
sqlTable.category_name `category_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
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

## 子作业 10 (job316011193059737602 - dict_surg_operation(winex))


```sql
select
cast(A.ICD9_CM3_CODE as STRING) `surg_operation_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WN_SM' `sys_soid`,
A.ICD9_CM3_CODE `surg_operation_no`,
B.CS_NAME `surg_operation_name`,
cast(A.SURGERY_TYPE_CODE as STRING) `surg_type_code`,
cast(valueset(A.SURGERY_TYPE_CODE,
'value_no') AS STRING) `surg_type_no`,
cast(valueset(A.SURGERY_TYPE_CODE,
'value_desc') AS STRING) `surg_type_name`,
cast(valueset(A.SURGERY_LEVEL_CODE,
'value_no') AS STRING) `surg_level_no`,
cast(valueset(A.SURGERY_LEVEL_CODE,
'value_desc') AS STRING) `surg_level_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
'1' `current_status`,
cast(cast(A.IS_DEL as smallint) AS SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
A.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`CLINICAL_SERVICE_SURGERY` `A`
inner join
`CLINICAL_SERVICE` `B`
on A.CS_ID = B.CS_ID
and A.HOSPITAL_SOID = B.HOSPITAL_SOID
where
A.ICD9_CM3_CODE is not null
and (
A.ICD9_CM3_CODE <> ''
OR A.ICD9_CM3_CODE <> ' '
)
and A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 11 (job312140048911251508 - dict_unit-字典-单位)


```sql
select
cast(a.VALUE_ID as STRING) `unit_id`,
case
when a.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(a.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
a.VALUE_NO `unit_no`,
a.VALUE_DESC `unit_name`,
a.WUBI `symbol_cn_name`,
a.PINYIN `symbol_en_name`,
'1' `current_status`,
cast(a.IS_DEL as SMALLINT) `is_del`,
a.CREATED_AT `created_at`,
a.MODIFIED_AT `modified_at`,
case
when a.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(a.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`,
'WIN60' `sys_data_source`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(a.MODIFIED_AT as varchar) `source_table_created_at`,
cast(now() AS varchar) `local_table_created_at`
from
`VALUE_SET` `a`
where
CODE_SYSTEM_ID IN (
97864,
     256532
)
```

## 子作业 12 (job445397461413888 - dict_unit-数据裂变)


```sql
select
sqlTable.unit_id `unit_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.unit_no `unit_no`,
sqlTable.unit_name `unit_name`,
sqlTable.symbol_cn_name `symbol_cn_name`,
sqlTable.symbol_en_name `symbol_en_name`,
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

## 子作业 13 (job456229136479283202 - service_channel)


```sql
select
cast(SERVICE_CHANNEL.SERVICE_CHANNEL_ID as STRING) `service_channel_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(SERVICE_CHANNEL.SERVICE_CHANNEL_ID as STRING) `service_channel_no`,
cast(SERVICE_CHANNEL.SERVICE_CHANNEL_NAME as STRING) `service_channel_name`,
cast(SERVICE_CHANNEL.SERVICE_CHANNEL_TYPE_CODE as STRING) `service_channel_type_code`,
valueset(SERVICE_CHANNEL.SERVICE_CHANNEL_TYPE_CODE,
'value_no') `service_channel_type_no`,
valueset(SERVICE_CHANNEL.SERVICE_CHANNEL_TYPE_CODE,
'value_desc') `service_channel_type_name`,
cast(SERVICE_CHANNEL.IS_DEL as SMALLINT) `is_del`,
SERVICE_CHANNEL.CREATED_AT `created_at`,
SERVICE_CHANNEL.MODIFIED_AT `modified_at`,
'${HOSPITAL_SOID}' `hosp_scope_soid`,
'WIN60' `sys_data_source`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(SERVICE_CHANNEL.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`SERVICE_CHANNEL` `SERVICE_CHANNEL`
where
SERVICE_CHANNEL.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

