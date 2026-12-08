# 作业: WiNEX-基础数据-字典-时间 - SQL脚本

共 1 个子作业

## 子作业 1 (job312132652977567744 - dict_holiday-字典-节假日)


```sql
select
cast(HOLIDAY.TIME_RESOURCE_ID as STRING) `holiday_id`,
cast(HOLIDAY.HOSPITAL_SOID as STRING) `hospital_soid`,
'WIN60' `sys_soid`,
cast(HOLIDAY.HOLIDAY_TYPE_CODE as STRING) `holiday_type_code`,
valueset(HOLIDAY.HOLIDAY_TYPE_CODE,
'value_no') `holiday_type_no`,
valueset(HOLIDAY.HOLIDAY_TYPE_CODE,
'value_desc') `holiday_type_name`,
cast(HOLIDAY.START_AT as STRING) `start_at`,
cast(HOLIDAY.END_AT as STRING) `end_at`,
'1' `current_status`,
cast(HOLIDAY.IS_DEL as SMALLINT) `is_del`,
HOLIDAY.CREATED_AT `created_at`,
HOLIDAY.MODIFIED_AT `modified_at`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(HOLIDAY.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
'1' `hosp_scope_soid`
from
`HOLIDAY` `HOLIDAY`
```

