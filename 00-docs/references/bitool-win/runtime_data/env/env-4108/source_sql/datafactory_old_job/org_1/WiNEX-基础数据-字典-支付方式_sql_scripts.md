# 作业: WiNEX-基础数据-字典-支付方式 - SQL脚本

共 1 个子作业

## 子作业 1 (job312133419629230080 - dict_payment_method-字典-支付方式)


```sql
select
cast(B.PAYMENT_METHOD_CODE as STRING) `payment_method_id`,
cast(basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
valueset(B.PAYMENT_METHOD_CODE,
'value_no') `payment_method_no`,
valueset(B.PAYMENT_METHOD_CODE,
'value_desc') `payment_method_name`,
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
`MED_INSTI_PAYMENT_METHOD` `B`
where
B.ENABLED_FLAG = '98175'
```

