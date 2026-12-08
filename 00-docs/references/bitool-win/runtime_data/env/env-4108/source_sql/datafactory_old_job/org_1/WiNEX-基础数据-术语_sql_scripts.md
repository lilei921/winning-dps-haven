# 作业: WiNEX-基础数据-术语 - SQL脚本

共 3 个子作业

## 子作业 1 (job426445576243505153 - ref_admin_division)


```sql
select
cast(ADMINISTRATIVE_DIVISION.ADMIN_DIV_ID as varchar) `admin_division_code`,
case
when ADMINISTRATIVE_DIVISION.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(ADMINISTRATIVE_DIVISION.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
ADMINISTRATIVE_DIVISION.LAST_NODE_ADMIN_DIV_NO `admin_division_no`,
cast(ADMINISTRATIVE_DIVISION.LAST_NODE_ADMIN_DIV_NAME as STRING) `admin_division_name`,
cast(ADMINISTRATIVE_DIVISION.PARENT_ADMIN_DIV_ID as varchar) `parent_admin_division_code`,
ADMINISTRATIVE_DIVISION_PARENT.LAST_NODE_ADMIN_DIV_NO `parent_admin_division_no`,
cast(ADMINISTRATIVE_DIVISION_PARENT.LAST_NODE_ADMIN_DIV_NAME as STRING) `parent_admin_division_name`,
ADMINISTRATIVE_DIVISION.PINYIN `pinyin`,
ADMINISTRATIVE_DIVISION.WUBI `wubi`,
case
when ADMINISTRATIVE_DIVISION.ENABLED_FLAG=98361 then '2'
else '1'
end `current_status`,
cast(cast(ADMINISTRATIVE_DIVISION.IS_DEL as int) AS SMALLINT) `is_del`,
ADMINISTRATIVE_DIVISION.CREATED_AT `created_at`,
ADMINISTRATIVE_DIVISION.MODIFIED_AT `modified_at`,
case
when ADMINISTRATIVE_DIVISION.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(ADMINISTRATIVE_DIVISION.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
CAST(ADMINISTRATIVE_DIVISION.CREATED_AT AS VARCHAR) `source_table_created_at`,
CAST(NOW() AS VARCHAR) `local_table_created_at`
from
`ADMINISTRATIVE_DIVISION` `ADMINISTRATIVE_DIVISION`
inner join
`ADMINISTRATIVE_DIVISION` `ADMINISTRATIVE_DIVISION_PARENT`
on ADMINISTRATIVE_DIVISION.PARENT_ADMIN_DIV_ID = ADMINISTRATIVE_DIVISION_PARENT.ADMIN_DIV_ID
and ADMINISTRATIVE_DIVISION.IS_DEL=0
and ADMINISTRATIVE_DIVISION_PARENT.IS_DEL=0
where
ADMINISTRATIVE_DIVISION.CODE_SYSTEM_ID='97819'
```

## 子作业 2 (job445397674004480 - ref_admin_division-数据裂变)


```sql
select
sqlTable.admin_division_code `admin_division_code`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
cast(sqlTable.serial_no as INTEGER) `serial_no`,
sqlTable.admin_division_no `admin_division_no`,
sqlTable.admin_division_name `admin_division_name`,
sqlTable.admin_division_type_code `admin_division_type_code`,
sqlTable.admin_division_type_no `admin_division_type_no`,
sqlTable.admin_division_type_name `admin_division_type_name`,
sqlTable.parent_admin_division_code `parent_admin_division_code`,
sqlTable.parent_admin_division_no `parent_admin_division_no`,
sqlTable.parent_admin_division_name `parent_admin_division_name`,
sqlTable.zip_code `zip_code`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.current_status `current_status`,
cast(sqlTable.is_del as SMALLINT) `is_del`,
sqlTable.created_at `created_at`,
sqlTable.modified_at `modified_at`,
sqlTable.hosp_scope_soid `hosp_scope_soid`,
sqlTable.sys_data_source `sys_data_source`,
sqlTable.is_sync `is_sync`,
sqlTable.local_created_at `local_created_at`,
sqlTable.local_modified_at `local_modified_at`,
sqlTable.source_table_created_at `source_table_created_at`,
sqlTable.local_table_created_at `local_table_created_at`
from
`sqlTable` `sqlTable`
```

## 子作业 3 (job492815044804608 - value_set)


```sql
select
cast(VALUE_SET.VALUE_ID as STRING) `value_id`,
cast(VALUE_SET.CONCEPT_DESC_ID as STRING) `concept_desc_id`,
cast(VALUE_SET.CONCEPT_ID as STRING) `concept_id`,
cast(VALUE_SET.CODE_SYSTEM_ID as STRING) `code_system_id`,
cast(VALUE_SET.VALUE_NO as STRING) `value_no`,
cast(VALUE_SET.VALUE_DESC as STRING) `value_desc`,
VALUE_SET.PINYIN `pinyin`,
VALUE_SET.WUBI `wubi`,
VALUE_SET.VALUE_STATUS `value_status`,
cast(VALUE_SET.DESCRIPTION as STRING) `description`,
cast(VALUE_SET.PARENT_VALUE_ID as STRING) `parent_value_id`,
'${HOSPITAL_SOID}' `hospital_soid`,
'WIN60' `sys_soid`,
cast(VALUE_SET.IS_DEL as SMALLINT) `is_del`,
VALUE_SET.CREATED_AT `created_at`,
VALUE_SET.MODIFIED_AT `modified_at`,
CAST(now() AS VARCHAR) `source_table_created_at`,
CAST(now() AS VARCHAR) `local_table_created_at`
from
`VALUE_SET` `VALUE_SET`
where
VALUE_SET.MODIFIED_AT between ${lowerbound} and ${upperbound}
```

