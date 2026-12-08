# 作业: WiNEX-基础数据-字典-诊断 - SQL脚本

共 2 个子作业

## 子作业 1 (job312132949330311180 - dict_dx-字典-院内诊断)


```sql
select
cast(cast(B.CLI_DIAG_ID AS varchar) AS STRING) `dx_id`,
cast(case
when B.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end as STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.CLI_DIAG_NO `dx_no`,
B.CLI_DIAG_NAME `dx_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
D.TARGET_CLI_DIAG_NO `icd10_no`,
C.MED_INSUR_BASIC_DATA_NO `insur_dx_no`,
C.MED_INSUR_BASIC_DATA_NAME `insur_dx_name`,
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
`CLI_DIAG` `B`
left join
`BASIC_DATA_MAPPING` `A`
on B.CLI_DIAG_ID = A.HIS_BASIC_DATA_ID
and A.BASIC_DATA_CATEGORY_CODE='399554839'
AND  A.IS_DEL=0
left join
`MED_INSUR_BASIC_DATA` `C`
on A.MED_INSUR_BASIC_DATA_ID = C.MED_INSUR_BASIC_DATA_ID
and C.IS_DEL=0
inner join
`CLI_DIAG_CODE_SYSTEM` `E`
on B.DIAG_CODE_SYSTEM_ID = E.DIAG_CODE_SYSTEM_ID
left join
`CLI_DIAG_SYSTEM_MAPPING` `F`
on E.DIAG_CODE_SYSTEM_ID = F.TARGET_DIAG_CODE_SYSTEM_ID
and F.IS_DEL=0
left join
`CLI_DIAG_MAPPING` `D`
on B.CLI_DIAG_ID = D.SOURCE_CLI_DIAG_ID
and F.CLI_DIAG_SYSTEM_MAPPING_ID = D.CLI_DIAG_SYSTEM_MAPPING_ID
and D.IS_DEL=0
inner join
`DIAG_CODE_SYSTEM_WHITE_LIST` `DIAG_CODE_SYSTEM_WHITE_LIST`
on B.DIAG_CODE_SYSTEM_ID = DIAG_CODE_SYSTEM_WHITE_LIST.DIAG_CODE_SYSTEM_ID
and (
B.HOSPITAL_SOID=DIAG_CODE_SYSTEM_WHITE_LIST.HOSPITAL_SOID
OR B.HOSPITAL_SOID=10
)
AND DIAG_CODE_SYSTEM_WHITE_LIST.IS_DEL=0
where
B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
AND E.DIAG_CODE_SYSTEM_ID IN (
'494849',
     '399303856'
)
```

## 子作业 2 (job445398795378688 - dict_dx-数据裂变)


```sql
select
sqlTable.dx_id `dx_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
cast(sqlTable.serial_no as INTEGER) `serial_no`,
sqlTable.dx_no `dx_no`,
sqlTable.dx_name `dx_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.dx_english_name `dx_english_name`,
sqlTable.icd10_no `icd10_no`,
sqlTable.insur_dx_no `insur_dx_no`,
sqlTable.insur_dx_name `insur_dx_name`,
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

