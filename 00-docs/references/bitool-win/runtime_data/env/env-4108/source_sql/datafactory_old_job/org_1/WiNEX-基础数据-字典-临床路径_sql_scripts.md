# 作业: WiNEX-基础数据-字典-临床路径 - SQL脚本

共 2 个子作业

## 子作业 1 (job380531027156396033 - DICT_CLIN_PATHWAY)


```sql
select
cast(CLINICAL_PATHWAY.CLI_PATH_ID as STRING) `clin_pathway_id`,
basedataorganization(CAST(CLINICAL_PATHWAY.HOSPITAL_SOID AS VARCHAR),
'id') `hospital_soid`,
'WIN60' `sys_soid`,
cast(CLINICAL_PATHWAY.CLI_PATH_ID as STRING) `clin_pathway_no`,
cast(CLINICAL_PATHWAY.CLI_PATH_NAME as STRING) `clin_pathway_name`,
CLINICAL_PATHWAY.PINYIN `pinyin`,
CLINICAL_PATHWAY.WUBI `wubi`,
cast(CLINICAL_PATHWAY_ENTRY_RULE.DIAGNOSIS_CONCEPT_ID as STRING) `exec_standard_code`,
cast(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE as STRING) `standard_disease_id`,
valueset(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE,
'value_no') `standard_disease_no`,
valueset(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE,
'value_desc') `standard_disease_name`,
cast(CLINICAL_PATHWAY.STD_HOSP_STAY_DAYS_MIN as INTEGER) `inp_day_upper_limit`,
cast(CLINICAL_PATHWAY.STD_HOSP_STAY_DAYS_MAX as INTEGER) `inp_day_lower_limit`,
CLINICAL_PATHWAY.HOSP_STAY_COST_MIN `charge_upper_limit`,
CLINICAL_PATHWAY.HOSP_STAY_COST_MAX `charge_day_lower_limit`,
CLINICAL_PATHWAY.CREATED_AT `oprt_at`,
cast(CLINICAL_PATHWAY.IS_DEL as SMALLINT) `is_del`,
CLINICAL_PATHWAY.CREATED_AT `created_at`,
CLINICAL_PATHWAY.MODIFIED_AT `modified_at`,
basedataorganization(CAST(CLINICAL_PATHWAY.HOSPITAL_SOID AS VARCHAR),
'id') `hosp_scope_soid`,
'WIN60' `sys_data_source`,
'0' `is_sync`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(CLINICAL_PATHWAY.MODIFIED_AT as string) `source_table_created_at`,
cast(NOW() AS string) `local_table_created_at`
from
`CLINICAL_PATHWAY` `CLINICAL_PATHWAY`
left join
`CLINICAL_PATHWAY_ENTRY_RULE` `CLINICAL_PATHWAY_ENTRY_RULE`
on CLINICAL_PATHWAY.CLI_PATH_ID = CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ID
and CLINICAL_PATHWAY.HOSPITAL_SOID = CLINICAL_PATHWAY_ENTRY_RULE.HOSPITAL_SOID
and CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CATEG_CODE=399017139
```

## 子作业 2 (job380732312946206721 - DICT_CP_DISEASE_X_DX)


```sql
select
cast(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_ID as STRING) `id`,
basedataorganization(CAST(CLINICAL_PATHWAY_ENTRY_RULE.HOSPITAL_SOID AS VARCHAR),
'id') `hospital_soid`,
'WIN60' `sys_soid`,
cast(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE as STRING) `standard_disease_id`,
valueset(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE,
'value_no') `standard_disease_no`,
valueset(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE,
'value_desc') `standard_disease_name`,
valueset(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE,
'value_no') `dx_id`,
valueset(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE,
'value_no') `dx_no`,
valueset(CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CODE,
'value_desc') `dx_name`,
'1' `current_status`,
cast(cast(CLINICAL_PATHWAY_ENTRY_RULE.IS_DEL as int) AS SMALLINT) `is_del`,
CLINICAL_PATHWAY_ENTRY_RULE.CREATED_AT `created_at`,
CLINICAL_PATHWAY_ENTRY_RULE.MODIFIED_AT `modified_at`,
basedataorganization(CAST(CLINICAL_PATHWAY_ENTRY_RULE.HOSPITAL_SOID AS VARCHAR),
'id') `hosp_scope_soid`,
'WIN60' `sys_data_source`,
'0' `is_sync`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(CLINICAL_PATHWAY_ENTRY_RULE.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`CLINICAL_PATHWAY_ENTRY_RULE` `CLINICAL_PATHWAY_ENTRY_RULE`
where
CLINICAL_PATHWAY_ENTRY_RULE.CLI_PATH_ENTRY_RULE_CATEG_CODE=399017139
```

