# 作业: WiNEX-基础数据-字典-收费项目 - SQL脚本

共 3 个子作业

## 子作业 1 (job312143980953810944 - dict_charge_item_category-字典-收费项目分类)


```sql
select
cast(A.CHARGING_ITEM_CATEGORY_ID as STRING) `charge_item_category_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
IFNULL(A.CHARGING_ITEM_CATEGORY_NO,
'-1') `charge_item_category_no`,
A.CHARGING_ITEM_CATEGORY_NAME `charge_item_category_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
cast(A.OUTP_INVOICE_ITEM_CODE as STRING) `outp_invoice_item_code`,
valueset(A.OUTP_INVOICE_ITEM_CODE,
'value_no') `outp_invoice_item_no`,
valueset(A.OUTP_INVOICE_ITEM_CODE,
'value_desc') `outp_invoice_item_name`,
cast(A.INP_INVOICE_ITEM_CODE as STRING) `inp_invoice_item_code`,
valueset(A.INP_INVOICE_ITEM_CODE,
'value_no') `inp_invoice_item_no`,
valueset(A.INP_INVOICE_ITEM_CODE,
'value_desc') `inp_invoice_item_name`,
cast(A.OUTP_ACCOUNTING_SUBJECT_CODE as STRING) `outp_accounting_subject_code`,
valueset(A.OUTP_ACCOUNTING_SUBJECT_CODE,
'value_no') `outp_accounting_subject_no`,
valueset(A.OUTP_ACCOUNTING_SUBJECT_CODE,
'value_desc') `outp_accounting_subject_name`,
cast(A.INP_ACCOUNTING_SUBJECT_CODE as STRING) `inp_accounting_subject_code`,
valueset(A.INP_ACCOUNTING_SUBJECT_CODE,
'value_no') `inp_accounting_subject_no`,
valueset(A.INP_ACCOUNTING_SUBJECT_CODE,
'value_desc') `inp_accounting_subject_name`,
cast(A.OUTP_ACCOUNTING_ITEM_CODE as STRING) `outp_accounting_item_code`,
valueset(A.OUTP_ACCOUNTING_ITEM_CODE,
'value_no') `outp_accounting_item_no`,
valueset(A.OUTP_ACCOUNTING_ITEM_CODE,
'value_desc') `outp_accounting_item_name`,
cast(A.INP_ACCOUNTING_ITEM_CODE as STRING) `inp_accounting_item_code`,
valueset(A.INP_ACCOUNTING_ITEM_CODE,
'value_no') `inp_accounting_item_no`,
valueset(A.INP_ACCOUNTING_ITEM_CODE,
'value_desc') `inp_accounting_item_name`,
cast(A.ACCOUNTING_ITEM_CODE as STRING) `accounting_item_code`,
valueset(A.ACCOUNTING_ITEM_CODE,
'value_no') `accounting_item_no`,
valueset(A.ACCOUNTING_ITEM_CODE,
'value_desc') `accounting_item_name`,
cast(A.MEDICAL_RECORD_ITEM_CODE as STRING) `medical_record_item_code`,
valueset(A.MEDICAL_RECORD_ITEM_CODE,
'value_no') `medical_record_item_no`,
valueset(A.MEDICAL_RECORD_ITEM_CODE,
'value_desc') `medical_record_item_name`,
cast(A.NURSE_CALCULATE_SUBJECT_CODE as STRING) `nurse_calculate_subject_code`,
valueset(A.NURSE_CALCULATE_SUBJECT_CODE,
'value_no') `nurse_calculate_subject_no`,
valueset(A.NURSE_CALCULATE_SUBJECT_CODE,
'value_desc') `nurse_calculate_subject_name`,
cast(A.OUTP_INSURACE_ITEM_CODE as STRING) `outp_insurace_item_code`,
valueset(A.OUTP_INSURACE_ITEM_CODE,
'value_no') `outp_insurace_item_no`,
valueset(A.OUTP_INSURACE_ITEM_CODE,
'value_desc') `outp_insurace_item_name`,
cast(A.INP_INSURACE_ITEM_CODE as STRING) `inp_insurace_item_code`,
valueset(A.INP_INSURACE_ITEM_CODE,
'value_no') `inp_insurace_item_no`,
valueset(A.INP_INSURACE_ITEM_CODE,
'value_desc') `inp_insurace_item_name`,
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
`CHARGING_ITEM_CATEGORY` `A`
where
A.ENABLED_FLAG = '98175'
```

## 子作业 2 (job312144234356881408 - dict_charge_item_group-字典-收费组套项目)


```sql
select
cast(A.MED_INISTI_CHARGING_ITEM_GR_ID as STRING) `charge_item_group_id`,
cast(D.CHARGING_ITEM_ID as STRING) `charge_item_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
B.CHARGING_ITEM_NO `charge_item_group_no`,
B.CHARGING_ITEM_NAME `charge_item_group_name`,
B.PINYIN `pinyin`,
B.WUBI `wubi`,
D.CHARGING_ITEM_NO `charge_item_no`,
cast(D.CHARGING_ITEM_NAME as STRING) `charge_item_name`,
cast(D.CHARGE_UNIT as STRING) `item_unit`,
cast(D.CHARGING_ITEM_SPEC as STRING) `item_spec`,
cast(F.UNIT_PRICE*A.SUB_CHARGING_ITEM_QTY as varchar) `item_price`,
cast(A.PRICE_CALC_RATIO as STRING) `charge_ratio`,
'1' `current_status`,
cast(0 as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`
from
`MED_INISTI_CHARGING_ITEM_GROUP` `A`
inner join
`CHARGING_ITEM` `B`
on A.CHARGING_ITEM_ID = B.CHARGING_ITEM_ID
and A.HOSPITAL_SOID = B.HOSPITAL_SOID
inner join
`MED_INSTI_CHARGING_ITEM` `C`
on A.MED_INSTI_CHARGING_ITEM_ID = C.MED_INSTI_CHARGING_ITEM_ID
and A.HOSPITAL_SOID = C.HOSPITAL_SOID
left join
`CHARGING_ITEM` `D`
on C.CHARGING_ITEM_ID = D.CHARGING_ITEM_ID
and C.HOSPITAL_SOID = D.HOSPITAL_SOID
left join
`MED_INSTI_CHARGING_ITEM_PRICE` `E`
on C.MED_INSTI_CHARGING_ITEM_ID = E.MED_INSTI_CHARGING_ITEM_ID
and C.HOSPITAL_SOID = E.HOSPITAL_SOID
and E.PRICE_CLASS_CODE='399543775'
left join
`CHARGING_ITEM_PRICE` `F`
on E.PRICE_ID = F.PRICE_ID
and E.HOSPITAL_SOID = F.HOSPITAL_SOID
where
A.PRICE_CALC_RATIO IS NOT NULL
```

## 子作业 3 (job312143615881590792 - dict_charge_item-字典-收费项目)


```sql
select
cast(A.CHARGING_ITEM_ID as STRING) `charge_item_id`,
cast(C.CHARGING_ITEM_CATEGORY_ID as STRING) `charge_item_category_id`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
A.CHARGING_ITEM_NO `charge_item_no`,
A.CHARGING_ITEM_NAME `charge_item_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
C.CHARGING_ITEM_CATEGORY_NO `charge_item_category_no`,
C.CHARGING_ITEM_CATEGORY_NAME `charge_item_category_name`,
cast(C.OUTP_INVOICE_ITEM_CODE as STRING) `outp_invoice_item_code`,
valueset(C.OUTP_INVOICE_ITEM_CODE,
'value_no') `outp_invoice_item_no`,
valueset(C.OUTP_INVOICE_ITEM_CODE,
'value_desc') `outp_invoice_item_name`,
cast(C.INP_INVOICE_ITEM_CODE as STRING) `inp_invoice_item_code`,
valueset(C.INP_INVOICE_ITEM_CODE,
'value_no') `inp_invoice_item_no`,
valueset(C.INP_INVOICE_ITEM_CODE,
'value_desc') `inp_invoice_item_name`,
cast(C.OUTP_ACCOUNTING_SUBJECT_CODE as STRING) `outp_accounting_subject_code`,
valueset(C.OUTP_ACCOUNTING_SUBJECT_CODE,
'value_no') `outp_accounting_subject_no`,
valueset(C.OUTP_ACCOUNTING_SUBJECT_CODE,
'value_desc') `outp_accounting_subject_name`,
cast(C.INP_ACCOUNTING_SUBJECT_CODE as STRING) `inp_accounting_subject_code`,
valueset(C.INP_ACCOUNTING_SUBJECT_CODE,
'value_no') `inp_accounting_subject_no`,
valueset(C.INP_ACCOUNTING_SUBJECT_CODE,
'value_desc') `inp_accounting_subject_name`,
cast(C.OUTP_ACCOUNTING_ITEM_CODE as STRING) `outp_accounting_item_code`,
valueset(C.OUTP_ACCOUNTING_ITEM_CODE,
'value_no') `outp_accounting_item_no`,
valueset(C.OUTP_ACCOUNTING_ITEM_CODE,
'value_desc') `outp_accounting_item_name`,
cast(C.INP_ACCOUNTING_ITEM_CODE as STRING) `inp_accounting_item_code`,
cast(CSS.MEDICAL_RECORD_ITEM_CODE as STRING) `medical_record_item_code`,
valueset(CSS.MEDICAL_RECORD_ITEM_CODE,
'value_no') `medical_record_item_no`,
valueset(CSS.MEDICAL_RECORD_ITEM_CODE,
'value_desc') `medical_record_item_name`,
A.CHARGE_UNIT `item_unit`,
A.CHARGING_ITEM_SPEC `item_spec`,
cast(E.UNIT_PRICE as STRING) `item_price`,
MED_INSUR_BASIC_DATA.MED_INSUR_BASIC_DATA_NO `national_med_insur_no`,
MED_INSUR_BASIC_DATA.LOCAL_CODE_NO `med_insur_internal_no`,
A.PRICE_NO `price_no`,
cast(A.HVC_FLAG as STRING) `hvc_flag`,
cast(A.MATERIAL_FLAG as STRING) `material_flag`,
cast(A.SPECIAL_DEMAND_FLAG as STRING) `special_demand_flag`,
cast(A.NATIONAL_THERAPY_FLAG as STRING) `national_therapy_flag`,
A.MEMO `memo`,
cast(A.CHARGING_ITEM_ID as STRING) `source_serial_no`,
CASE A.ENABLED_FLAG
WHEN 98175 
THEN '1'
ELSE '2'
END `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
'WIN60' `sys_data_source`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`CHARGING_ITEM` `A`
left join
`MED_INSTI_CHARGING_ITEM` `B`
on A.CHARGING_ITEM_ID = B.CHARGING_ITEM_ID
and A.HOSPITAL_SOID = B.HOSPITAL_SOID
and B.IS_DEL = 0
AND B.ENABLED_FLAG = '98175'
left join
`COMMODITY_STATISTICS_SUBJECT` `CSS`
on B.MED_INSTI_CHARGING_ITEM_ID = CSS.MED_INSTI_CHARGING_ITEM_ID
and CSS.MED_INSTI_CHARGING_ITEM_ID IS NOT NULL
inner join
`CHARGING_ITEM_CATEGORY` `C`
on B.CHARGING_ITEM_CATEGORY_ID = C.CHARGING_ITEM_CATEGORY_ID
and B.HOSPITAL_SOID = C.HOSPITAL_SOID
left join
`MED_INSTI_CHARGING_ITEM_PRICE` `D`
on B.MED_INSTI_CHARGING_ITEM_ID = D.MED_INSTI_CHARGING_ITEM_ID
and B.HOSPITAL_SOID = D.HOSPITAL_SOID
and D.PRICE_CLASS_CODE = '399543775'
AND D.IS_DEL = 0
AND D.ENABLED_FLAG = '98175'
left join
`CHARGING_ITEM_PRICE` `E`
on D.PRICE_ID = E.PRICE_ID
and D.HOSPITAL_SOID = E.HOSPITAL_SOID
left join
`BASIC_DATA_MAPPING` `BASIC_DATA_MAPPING`
on A.CHARGING_ITEM_ID = BASIC_DATA_MAPPING.HIS_BASIC_DATA_ID
and BASIC_DATA_MAPPING.IS_DEL = 0
left join
`MED_INSUR_BASIC_DATA` `MED_INSUR_BASIC_DATA`
on BASIC_DATA_MAPPING.MED_INSUR_BASIC_DATA_ID = MED_INSUR_BASIC_DATA.MED_INSUR_BASIC_DATA_ID
and MED_INSUR_BASIC_DATA.IS_DEL = 0
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

