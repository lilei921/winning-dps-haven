# 作业: WiNEX-基础数据-字典-药品商品 - SQL脚本

共 15 个子作业

## 子作业 1 (job330062434181185536 - dict_medicine_attr_ext)


```sql
select
CAST(a.MEDICINE_ID AS VARCHAR) || '_' ||  CAST(b.CS_ID AS VARCHAR) || '_' || IFNULL(CAST(b.MEDICINE_SUB_TYPE_CODE AS VARCHAR),
'') `medicine_ext_attribute_id`,
basedataorganization(CAST(a.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
cast(a.MEDICINE_ID as STRING) `medicine_id`,
cast(0 as SMALLINT) `seq_no`,
'399623116' `medicine_attribute_type`,
cast(b.MEDICINE_SUB_TYPE_CODE as STRING) `medicine_attribute_code`,
cast(valueset(b.MEDICINE_SUB_TYPE_CODE,
'value_desc') AS STRING) `medicine_attribute_name`,
cast(a.IS_DEL as SMALLINT) `is_del`,
a.CREATED_AT `created_at`,
a.MODIFIED_AT `modified_at`,
cast(a.CREATED_AT as STRING) `source_table_created_at`,
cast(cast(NOW() AS varchar) AS STRING) `local_table_created_at`,
basedataorganization(CAST(a.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`
from
`MEDICINE` `a`
inner join
`CLINICAL_SERVICE_MEDICATION` `b`
on a.CS_ID = b.CS_ID
and a.HOSPITAL_SOID = b.HOSPITAL_SOID
where
a.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 2 (job312141897894672384 - dict_medicine_dosage_form-字典-药品剂型)


```sql
select
cast(A.VALUE_ID as STRING) `med_dosage_form_id`,
case
when A.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
A.VALUE_NO `med_dosage_form_no`,
A.VALUE_DESC `med_dosage_form_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
'1' `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
case
when A.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`,
A.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`VALUE_SET` `A`
where
A.CODE_SYSTEM_ID = '97830'
AND A.IS_DEL = 0
AND A.VALUE_STATUS = '98360'
AND A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 3 (job445398566363136 - dict_medicine_dosage_form-数据裂变)


```sql
select
sqlTable.med_dosage_form_id `med_dosage_form_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.med_dosage_form_no `med_dosage_form_no`,
sqlTable.med_dosage_form_name `med_dosage_form_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.tcm_or_wm_flag `tcm_or_wm_flag`,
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

## 子作业 4 (job312143585816819712 - dict_medicine_ext-字典-药品商品扩展属性)


```sql
select
cast(A.MEDICINE_ID as STRING) `medicine_id`,
cast(basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
A.MEDICINE_PRIMARY_NO `medicine_primary_no`,
A.COMMODITY_NAME_CHINESE `commodity_name_chinese`,
A.COMMODITY_NAME_ENGLISH `commodity_name_english`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
cast(C.NEDL_FLAG as STRING) `nedl_flag`,
cast(C.NATION_MONITORED_MEDICINE_FLAG as STRING) `nation_monitored_medicine_flag`,
cast(H.PROV_BASIC_MEDICINE_FLAG as STRING) `prov_basic_medicine_flag`,
cast(H.PROV_MONITORED_MEDICINE_FLAG as STRING) `prov_monitored_medicine_flag`,
cast(H.CITY_BASIC_MEDICINE_FLAG as STRING) `city_basic_medicine_flag`,
cast(H.CITY_MONITORED_MEDICINE_FLAG as STRING) `city_monitored_medicine_flag`,
cast(H.DUAL_CHANNEL_MEDICINE_FLAG as STRING) `dual_channel_medicine_flag`,
cast(F.SELECTED_MEDICINE_FLAG as STRING) `selected_medicine_flag`,
cast(F.NEGOTIATION_MEDICINE_FLAG as STRING) `negotiation_medicine_flag`,
cast(F.OUTP_SELF_PAYMENT_FLAG as STRING) `outp_self_payment_flag`,
cast(F.HOSP_SELF_PAYMENT_FLAG as STRING) `hosp_self_payment_flag`,
cast(H.GCP_FLAG as STRING) `gcp_flag`,
cast(H.GMP_FLAG as STRING) `gmp_flag`,
cast(F.HERBAL_EXTRACT_FLAG as STRING) `herbal_extract_flag`,
cast(F.TARGETED_MEDICINE_FLAG as STRING) `targeted_medicine_flag`,
cast(F.INFUSION_MEDICINE_FLAG as STRING) `infusion_medicine_flag`,
cast(H.EXT_PRESCRIPTION_MED_FLAG as STRING) `ext_prescription_med_flag`,
cast(F.SPECIAL_MEDICINE_IN_HOSP_FLAG as STRING) `special_medicine_in_hosp_flag`,
cast(F.CONFUSABLE_MEDICINE_FLAG as STRING) `confusable_medicine_flag`,
cast(F.MEDICINE_TAKE_OUT_FLAG as STRING) `medicine_take_out_flag`,
cast(F.DESENSITIZAT_FLAG as STRING) `desensitizat_flag`,
cast(F.ALLOW_SELF_PROVIDED_FLAG as STRING) `allow_self_provided_flag`,
cast(F.ALLOW_EXT_PROVISION_FLAG as STRING) `allow_ext_provision_flag`,
cast(F.DELIVERY_ALLOWED_FLAG as STRING) `delivery_allowed_flag`,
cast(F.TEMPORARY_MEDICINE_FLAG as STRING) `temporary_medicine_flag`,
cast(F.OUT_OF_CATA_SELF_PREPARED_FLAG as STRING) `out_of_cata_self_prepared_flag`,
J.MEDICINE_ATTRIBUTE_VALUE `small_pack_flag`,
K.MEDICINE_ATTRIBUTE_VALUE `attr3_flag`,
L.MEDICINE_ATTRIBUTE_VALUE `attr4_flag`,
'1' `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`
from
`MEDICINE` `A`
left join
`MEDICINE_DETAIL` `C`
on A.MEDICINE_ID = C.MEDICINE_ID
AND A.HOSPITAL_SOID = C.HOSPITAL_SOID
AND C.IS_DEL = 0
left join
`MEDICINE_HOSPITAL_SETTINGS` `F`
on A.MEDICINE_ID = F.MEDICINE_ID
AND A.HOSPITAL_SOID = F.HOSPITAL_SOID
AND F.IS_DEL = 0
left join
`MEDICINE_REGION_SETTINGS` `H`
on A.MEDICINE_ID = H.MEDICINE_ID
AND A.HOSPITAL_SOID = H.HOSPITAL_SOID
AND H.IS_DEL = 0
left join
`MEDICINE_EXTENDED_ATTRIBUTE` `J`
on A.MEDICINE_ID = J.MEDICINE_ID
AND A.HOSPITAL_SOID = J.HOSPITAL_SOID
AND J.IS_DEL = 0
AND J.MEDICINE_ATTRIBUTE_CODE = '399630130'
left join
`MEDICINE_EXTENDED_ATTRIBUTE` `K`
on A.MEDICINE_ID = K.MEDICINE_ID
AND A.HOSPITAL_SOID = K.HOSPITAL_SOID
AND K.IS_DEL = 0
AND K.MEDICINE_ATTRIBUTE_CODE = '399466901'
left join
`MEDICINE_EXTENDED_ATTRIBUTE` `L`
on A.MEDICINE_ID = L.MEDICINE_ID
AND A.HOSPITAL_SOID = L.HOSPITAL_SOID
AND L.IS_DEL = 0
AND L.MEDICINE_ATTRIBUTE_CODE = '399466900'
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 5 (job312142971636496384 - dict_medicine_inp_route-字典-药品给药途径(住院))


```sql
select
cast(VALUE_SET.VALUE_ID as STRING) `inp_route_id`,
case
when VALUE_SET.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(VALUE_SET.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
cast(VALUE_SET.VALUE_NO as STRING) `inp_route_no`,
cast(VALUE_SET.VALUE_DESC as STRING) `inp_route_name`,
VALUE_SET.PINYIN `pinyin`,
VALUE_SET.WUBI `wubi`,
'1' `current_status`,
cast(VALUE_SET.IS_DEL as SMALLINT) `is_del`,
VALUE_SET.CREATED_AT `created_at`,
VALUE_SET.MODIFIED_AT `modified_at`,
cast(NOW() AS TIMESTAMP(3)) `local_created_at`,
cast(NOW() AS TIMESTAMP(3)) `local_modified_at`,
cast(VALUE_SET.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`,
case
when VALUE_SET.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(VALUE_SET.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`
from
`VALUE_SET` `VALUE_SET`
inner join
`CODE_SYSTEM` `CODE_SYSTEM`
on VALUE_SET.CODE_SYSTEM_ID = CODE_SYSTEM.CODE_SYSTEM_ID
and VALUE_SET.HOSPITAL_SOID = CODE_SYSTEM.HOSPITAL_SOID
and CODE_SYSTEM.CODE_SYSTEM_ID='97829'
where
VALUE_SET.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 6 (job445398213750784 - dict_medicine_inp_route-数据裂变)


```sql
select
sqlTable.inp_route_id `inp_route_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.inp_route_no `inp_route_no`,
sqlTable.inp_route_name `inp_route_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.dosage_route_type_no `dosage_route_type_no`,
sqlTable.dosage_route_type_name `dosage_route_type_name`,
sqlTable.infusion_flag `infusion_flag`,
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

## 子作业 7 (job312144773375277056 - dict_medicine_insurance-字典-药品医疗保险)


```sql
select
cast(B.MEDICINE_ID as STRING) `medicine_id`,
cast(F.MED_INSTI_INSUR_CLASS_ID as STRING) `insurance_id`,
cast(basedataorganization(CAST(B.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.MEDICINE_PRIMARY_NO `medicine_primary_no`,
B.COMMODITY_NAME_CHINESE `commodity_name_chinese`,
B.COMMODITY_NAME_ENGLISH `commodity_name_english`,
F.MED_INSTI_INSUR_CLASS_NO `insurance_no`,
F.MED_INSTI_INSUR_CLASS_NAME `insurance_name`,
E.MED_INSUR_BASIC_DATA_NO `insur_item_no`,
E.MED_INSUR_BASIC_DATA_NAME `insur_item_name`,
cast(MEDICINE_HOSPITAL_SETTINGS.OUTP_SELF_PAYMENT_FLAG as STRING) `outp_self_payment_flag`,
cast(MEDICINE_HOSPITAL_SETTINGS.HOSP_SELF_PAYMENT_FLAG as STRING) `inp_self_payment_flag`,
cast(SELF_AFFORDING_RATIO.OUTP_SELF_AFFORDING_RATIO as DECIMAL(16,
4)) `outp_self_payment_ratio`,
cast(SELF_AFFORDING_RATIO.INP_SELF_AFFORDING_RATIO as DECIMAL(16,
4)) `inp_self_payment_ratio`,
cast(SELF_AFFORDING_RATIO.MED_INSUR_HIGH_PRICE_FLAG as STRING) `med_insurance_high_price_flag`,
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
`MEDICINE` `B`
left join
`SELF_AFFORDING_RATIO` `SELF_AFFORDING_RATIO`
on B.MEDICINE_ID = SELF_AFFORDING_RATIO.COMMODITY_ID
and B.HOSPITAL_SOID = SELF_AFFORDING_RATIO.HOSPITAL_SOID
and SELF_AFFORDING_RATIO.IS_DEL=0
AND SELF_AFFORDING_RATIO.COMMODITY_TYPE_CODE=255655
inner join
`BASIC_DATA_MAPPING` `D`
on B.MEDICINE_ID = D.HIS_BASIC_DATA_ID
AND D.IS_DEL = 0
left join
`MED_INSUR_BASIC_DATA` `E`
on D.MED_INSUR_BASIC_DATA_ID = E.MED_INSUR_BASIC_DATA_ID
AND E.IS_DEL = 0
inner join
`MED_INSTI_INSUR_CLASS` `F`
on D.MED_INSTI_INSUR_CLASS_ID = F.MED_INSTI_INSUR_CLASS_ID
AND F.IS_DEL = 0
left join
`MEDICINE_HOSPITAL_SETTINGS` `MEDICINE_HOSPITAL_SETTINGS`
on B.MEDICINE_ID = MEDICINE_HOSPITAL_SETTINGS.MEDICINE_ID
and B.HOSPITAL_SOID = MEDICINE_HOSPITAL_SETTINGS.HOSPITAL_SOID
and MEDICINE_HOSPITAL_SETTINGS.IS_DEL=0
where
B.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 8 (job402791069631084545 - dict_medicine_neg_expire药品谈判药有效期)


```sql
select
cast(MED_NEGOTIATION_EXPIRY_DATE.MED_NEGOTIATION_EXPIRY_DATE_ID as STRING) `medicine_neg_expire_no`,
cast(MED_NEGOTIATION_EXPIRY_DATE.MEDICINE_ID as STRING) `medicine_id`,
basedataorganization(CAST(MED_NEGOTIATION_EXPIRY_DATE.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hospital_soid`,
'WIN60' `sys_soid`,
MEDICINE.MEDICINE_PRIMARY_NO `medicine_primary_no`,
cast(MEDICINE.COMMODITY_NAME_CHINESE as STRING) `commodity_name_chinese`,
cast(MEDICINE.COMMODITY_NAME_ENGLISH as STRING) `commodity_name_english`,
MED_NEGOTIATION_EXPIRY_DATE.EFFECTIVE_AT `effective_at`,
MED_NEGOTIATION_EXPIRY_DATE.EXPIRED_AT `expire_at`,
'1' `current_status`,
cast(MED_NEGOTIATION_EXPIRY_DATE.IS_DEL as SMALLINT) `is_del`,
MED_NEGOTIATION_EXPIRY_DATE.CREATED_AT `created_at`,
MED_NEGOTIATION_EXPIRY_DATE.MODIFIED_AT `modified_at`,
basedataorganization(CAST(MED_NEGOTIATION_EXPIRY_DATE.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
'WIN60' `sys_data_source`,
'0' `is_sync`,
cast(now() AS TIMESTAMP(3)) `local_created_at`,
cast(now() AS TIMESTAMP(3)) `local_modified_at`,
cast(MED_NEGOTIATION_EXPIRY_DATE.CREATED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`MED_NEGOTIATION_EXPIRY_DATE` `MED_NEGOTIATION_EXPIRY_DATE`
left join
`MEDICINE` `MEDICINE`
on MED_NEGOTIATION_EXPIRY_DATE.MEDICINE_ID = MEDICINE.MEDICINE_ID
and MED_NEGOTIATION_EXPIRY_DATE.HOSPITAL_SOID = MEDICINE.HOSPITAL_SOID
where
MED_NEGOTIATION_EXPIRY_DATE.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 9 (job312142662398851072 - dict_medicine_outp_route-字典-药品给药途径(门诊))


```sql
select
cast(A.VALUE_ID as STRING) `outp_route_id`,
case
when A.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
A.VALUE_NO `outp_route_no`,
A.VALUE_DESC `outp_route_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
'1' `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
case
when A.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`,
A.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`VALUE_SET` `A`
inner join
`CODE_SYSTEM` `CODE_SYSTEM`
on A.CODE_SYSTEM_ID = CODE_SYSTEM.CODE_SYSTEM_ID
and A.HOSPITAL_SOID = CODE_SYSTEM.HOSPITAL_SOID
and CODE_SYSTEM.CODE_SYSTEM_ID='97829'
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 10 (job445398339846144 - dict_medicine_outp_route-数据裂变)


```sql
select
sqlTable.outp_route_id `outp_route_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.outp_route_no `outp_route_no`,
sqlTable.outp_route_name `outp_route_name`,
sqlTable.pinyin `pinyin`,
sqlTable.wubi `wubi`,
sqlTable.dosage_route_type_no `dosage_route_type_no`,
sqlTable.dosage_route_type_name `dosage_route_type_name`,
sqlTable.infusion_flag `infusion_flag`,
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

## 子作业 11 (job312144369648351232 - dict_medicine_pack_unit-字典-药品包装单位)


```sql
select
cast(A.MEDICINE_ID as STRING) `medicine_id`,
valueset(A.PACK_UNIT_CODE,
'value_no') `pack_unit_no`,
cast(basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.MEDICINE_PRIMARY_NO `medicine_primary_no`,
B.COMMODITY_NAME_CHINESE `commodity_name_chinese`,
B.COMMODITY_NAME_ENGLISH `commodity_name_english`,
valueset(A.PACK_UNIT_CODE,
'value_desc') `pack_unit_name`,
cast(A.PACK_UNIT_USE_TYPE_CODE as STRING) `pack_unit_use_type_code`,
valueset(A.PACK_UNIT_USE_TYPE_CODE,
'value_no') `pack_unit_use_type_no`,
valueset(A.PACK_UNIT_USE_TYPE_CODE,
'value_desc') `pack_unit_use_type_name`,
A.REF_PACK_UNIT_CONV_FACTOR `ref_pack_unit_conv_factor`,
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
`MEDICINE_PACKING_UNIT` `A`
inner join
`MEDICINE` `B`
on A.MEDICINE_ID = B.MEDICINE_ID
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
AND B.COMMODITY_ENABLE_FLAG = '98360'
```

## 子作业 12 (job312141367466211328 - dict_medicine_pharm-字典-药理分类)


```sql
select
cast(A.VALUE_ID as STRING) `pharm_category_id`,
case
when A.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hospital_soid`,
'WIN60' `sys_soid`,
A.VALUE_NO `pharm_category_no`,
A.VALUE_DESC `pharm_category_name`,
cast(A.PARENT_VALUE_ID as STRING) `parent_pharm_category_id`,
cast(VALUE_SET.VALUE_NO as STRING) `parent_pharm_category_no`,
cast(VALUE_SET.VALUE_DESC as STRING) `parent_pharm_category_name`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
'1' `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
case
when A.HOSPITAL_SOID=10 then '10'
else basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"')
end `hosp_scope_soid`,
A.CREATED_AT `local_created_at`,
NOW() `local_modified_at`,
cast(NOW() AS varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`VALUE_SET` `A`
left join
`VALUE_SET` `VALUE_SET`
on A.PARENT_VALUE_ID = VALUE_SET.VALUE_ID
and A.HOSPITAL_SOID = VALUE_SET.HOSPITAL_SOID
where
A.CODE_SYSTEM_ID = '98051'
AND A.IS_DEL = 0
AND A.VALUE_STATUS = '98360'
AND A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 13 (job447460989751296 - dict_medicine_pharm-数据裂变)


```sql
select
sqlTable.pharm_category_id `pharm_category_id`,
sqlTable.hospital_soid `hospital_soid`,
sqlTable.sys_soid `sys_soid`,
sqlTable.pharm_category_no `pharm_category_no`,
sqlTable.pharm_category_name `pharm_category_name`,
sqlTable.parent_pharm_category_id `parent_pharm_category_id`,
sqlTable.parent_pharm_category_no `parent_pharm_category_no`,
sqlTable.parent_pharm_category_name `parent_pharm_category_name`,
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
cast(sqlTable.source_table_created_at as STRING) `source_table_created_at`,
sqlTable.local_table_created_at `local_table_created_at`
from
`sqlTable` `sqlTable`
```

## 子作业 14 (job312144032493418496 - dict_medicine_price-字典-药品价格)


```sql
select
cast(A.MEDICINE_ID as STRING) `medicine_id`,
cast(A.MEDICINE_PRICE_ID as STRING) `medicine_price_no`,
cast(basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
B.MEDICINE_PRIMARY_NO `medicine_primary_no`,
B.COMMODITY_NAME_CHINESE `commodity_name_chinese`,
B.COMMODITY_NAME_ENGLISH `commodity_name_english`,
cast(A.WHOLESALE_PRICE as DECIMAL(16,
4)) `wholesale_price`,
cast(A.PURCHASE_PRICE as DECIMAL(16,
4)) `purchase_price`,
cast(A.RETAIL_PRICE as DECIMAL(16,
4)) `retail_price`,
cast(A.PRICE_CALC_MODE_CODE as STRING) `price_calc_mode_code`,
valueset(A.PRICE_CALC_MODE_CODE,
'value_no') `price_calc_mode_no`,
valueset(A.PRICE_CALC_MODE_CODE,
'value_desc') `price_calc_mode_desc`,
cast(A.PRICE_ADDITION as DECIMAL(16,
4)) `price_addition`,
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
`MEDICINE_PRICE` `A`
inner join
`MEDICINE` `B`
on A.MEDICINE_ID = B.MEDICINE_ID
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

## 子作业 15 (job312143280874141696 - dict_medicine-字典-药品商品)


```sql
select
cast(A.MEDICINE_ID as STRING) `medicine_id`,
cast(basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') AS STRING) `hospital_soid`,
'WIN60' `sys_soid`,
A.MEDICINE_PRIMARY_NO `medicine_primary_no`,
A.COMMODITY_NAME_CHINESE `commodity_name_chinese`,
A.COMMODITY_NAME_ENGLISH `commodity_name_english`,
A.PINYIN `pinyin`,
A.WUBI `wubi`,
cast(A.VALID_PERIOD_IN_MONTH as INTEGER) `valid_period_in_month`,
cast(A.CS_ID as STRING) `med_adn_id`,
B.CADN_NO `med_adn_no`,
B.CADN_CHINESE `med_adn_chinese_name`,
B.CADN_ENGLISH `med_adn_english_name`,
B.CADN_CHINESE `med_chemical_formula`,
cast(A.CS_ID as STRING) `cs_id`,
CLINICAL_SERVICE.CS_NO `cs_no`,
cast(CLINICAL_SERVICE.CS_NAME as STRING) `cs_name`,
cast(B.MEDICINE_TYPE_CODE as STRING) `med_type_code`,
valueset(B.MEDICINE_TYPE_CODE,
'value_no') `med_type_no`,
valueset(B.MEDICINE_TYPE_CODE,
'value_desc') `med_type_name`,
cast(B.PHARMACOLOGY_CLASS_CODE as STRING) `med_pharm_id`,
valueset(B.PHARMACOLOGY_CLASS_CODE,
'value_no') `med_pharm_no`,
valueset(B.PHARMACOLOGY_CLASS_CODE,
'value_desc') `med_pharm_name`,
cast(B.MEDICINE_DOSAGE_FORM_CODE as STRING) `med_dosage_form_id`,
valueset(B.MEDICINE_DOSAGE_FORM_CODE,
'value_no') `med_dosage_form_no`,
valueset(B.MEDICINE_DOSAGE_FORM_CODE,
'value_desc') `med_dosage_form_name`,
cast(G.DOSAGE_ROUTE_TYPE_CODE as STRING) `med_dosage_route_id`,
valueset(G.DOSAGE_ROUTE_TYPE_CODE,
'value_no') `med_dosage_route_no`,
valueset(G.DOSAGE_ROUTE_TYPE_CODE,
'value_desc') `med_dosage_route_name`,
A.PACK_SPEC `medicine_spec`,
cast(A.BASIC_PACK_UNIT_CODE as STRING) `basic_pack_unit_code`,
valueset(A.BASIC_PACK_UNIT_CODE,
'value_no') `basic_pack_unit_no`,
valueset(A.BASIC_PACK_UNIT_CODE,
'value_desc') `basic_pack_unit_name`,
cast(A.RETAIL_PACK_CONV_FACTOR as DECIMAL(16,
4)) `retail_pack_conv_factor`,
cast(A.RETAIL_PACK_UNIT_CODE as STRING) `retail_pack_unit_code`,
valueset(A.RETAIL_PACK_UNIT_CODE,
'value_no') `retail_pack_unit_no`,
valueset(A.RETAIL_PACK_UNIT_CODE,
'value_desc') `retail_pack_unit_name`,
cast(A.MANUFACT_TYPE_CODE as STRING) `manufact_type_code`,
valueset(A.MANUFACT_TYPE_CODE,
'value_no') `manufact_type_no`,
valueset(A.MANUFACT_TYPE_CODE,
'value_desc') `manufact_type_name`,
cast(A.MEDICINE_SOURCE_CODE as STRING) `medicine_source_code`,
valueset(A.MEDICINE_SOURCE_CODE,
'value_no') `medicine_source_no`,
valueset(A.MEDICINE_SOURCE_CODE,
'value_desc') `medicine_source_name`,
cast(A.HIGH_RISK_MEDICINE_LEVEL_CODE as STRING) `high_risk_medicine_level_code`,
valueset(A.HIGH_RISK_MEDICINE_LEVEL_CODE,
'value_no') `high_risk_medicine_level_no`,
valueset(A.HIGH_RISK_MEDICINE_LEVEL_CODE,
'value_desc') `high_risk_medicine_level_name`,
cast(A.MANUFACTURER_ID as STRING) `drug_mfr_id`,
organization(A.MANUFACTURER_ID,
'org_no') `drug_mfr_no`,
organization(A.MANUFACTURER_ID,
'org_name') `drug_mfr_name`,
cast(F.DEFAULT_SUPPLIER_ID as STRING) `drug_supplier_id`,
organization(F.DEFAULT_SUPPLIER_ID,
'org_no') `drug_supplier_no`,
organization(F.DEFAULT_SUPPLIER_ID,
'org_name') `drug_supplier_name`,
organization(A.MANUFACTURER_ID,
'org_no') `manufacturer_no`,
organization(A.MANUFACTURER_ID,
'org_name') `manufacturer_name`,
C.APPROVAL_NO `approval_license_no`,
C.APPROVAL_LICENSE_EXPIRY_DATE `approval_license_expiry_date`,
C.MEDICINE_BAR_CODE `medicine_bar_code`,
cast(F.HERB_ATTR_TYPE_CODE as STRING) `herb_attr_type_code`,
valueset(F.HERB_ATTR_TYPE_CODE,
'value_no') `herb_attr_type_no`,
valueset(F.HERB_ATTR_TYPE_CODE,
'value_desc') `herb_attr_type_name`,
cast(D.PSYCHOTROPICS_CODE as STRING) `psychotropics_code`,
valueset(D.PSYCHOTROPICS_CODE,
'value_no') `psychotropics_no`,
valueset(D.PSYCHOTROPICS_CODE,
'value_desc') `psychotropics_name`,
cast(C.ANTIBACTRL_LEVEL_CODE as STRING) `antibactrl_level_code`,
valueset(C.ANTIBACTRL_LEVEL_CODE,
'value_no') `antibactrl_level_no`,
valueset(C.ANTIBACTRL_LEVEL_CODE,
'value_desc') `antibactrl_level_name`,
cast(D.SOLVENT_FLAG as STRING) `solvent_flag`,
cast(D.COMPOUND_PRESC_FLAG as STRING) `compound_presc_flag`,
cast(E.SLOW_RELEASE_PREPARATION_FLAG as STRING) `slow_release_prep_flag`,
cast(E.BIOLOGICAL_AGENTS_FLAG as STRING) `biologic_agent_flag`,
'98176' `injection_flag`,
cast(E.LACTATION_PRUDENT_FLAG as STRING) `lactation_prudent_flag`,
cast(C.BASIC_PACK_UNIT_DDD_VALUE as DECIMAL(16,
4)) `ddd_value`,
cast(C.BASIC_PACK_UNIT_DDD_VALUE as DECIMAL(16,
4)) `ddd_dose`,
cast(C.DDD_UNIT_CODE as STRING) `ddd_unit_code`,
valueset(C.DDD_UNIT_CODE,
'value_no') `ddd_unit_no`,
valueset(C.DDD_UNIT_CODE,
'value_desc') `ddd_unit_desc`,
cast(C.OTC_FLAG as STRING) `otc_flag`,
cast(C.OTC_CLASS_CODE as STRING) `otc_class_code`,
valueset(C.OTC_CLASS_CODE,
'value_no') `otc_class_no`,
valueset(C.OTC_CLASS_CODE,
'value_desc') `otc_class_desc`,
cast(C.LIGHT_AVOID_FLAG as STRING) `light_avoid_flag`,
cast(C.AST_REQIRED_FLAG as STRING) `ast_reqired_flag`,
cast(C.AST_FREE_FLAG as STRING) `ast_free_flag`,
C.AST_VALID_PERIOD `ast_valid_period`,
cast(C.AST_VALID_PERIOD_UNIT_CODE as STRING) `ast_valid_period_unit_code`,
valueset(C.AST_VALID_PERIOD_UNIT_CODE,
'value_no') `ast_valid_period_unit_no`,
valueset(C.AST_VALID_PERIOD_UNIT_CODE,
'value_desc') `ast_valid_period_unit_desc`,
C.MEDICINE_MENU_URL `medicine_menu_url`,
C.PKG_DESC_URL `pkg_desc_url`,
C.STORAGE_DESC `storage_desc`,
cast(F.MEDICINE_PRESC_AUTH_TYPE_CODE as STRING) `medicine_presc_auth_type_code`,
valueset(F.MEDICINE_PRESC_AUTH_TYPE_CODE,
'value_no') `medicine_presc_auth_type_no`,
valueset(F.MEDICINE_PRESC_AUTH_TYPE_CODE,
'value_desc') `medicine_presc_auth_type_desc`,
cast(F.ANTITUMOR_HOSP_MGT_LEVEL_CODE as STRING) `antitumor_hosp_mgt_level_code`,
valueset(F.ANTITUMOR_HOSP_MGT_LEVEL_CODE,
'value_no') `antitumor_hosp_mgt_level_no`,
valueset(F.ANTITUMOR_HOSP_MGT_LEVEL_CODE,
'value_desc') `antitumor_hosp_mgt_level_desc`,
MED_INSUR_BASIC_DATA.MED_INSUR_BASIC_DATA_NO `national_med_insur_no`,
CAST(A.HAS_OCCURRED_BUSINESS_FLAG AS VARCHAR) `has_occurred_business_flag`,
'1' `current_status`,
cast(A.IS_DEL as SMALLINT) `is_del`,
A.CREATED_AT `created_at`,
A.MODIFIED_AT `modified_at`,
basedataorganization(CAST(A.HOSPITAL_SOID AS VARCHAR),
'id',
'is_del=="0"') `hosp_scope_soid`,
'WIN60' `sys_data_source`,
NOW() `local_created_at`,
NOW() `local_modified_at`,
cast(A.MODIFIED_AT as varchar) `source_table_created_at`,
cast(NOW() AS varchar) `local_table_created_at`
from
`MEDICINE` `A`
inner join
`CLINICAL_SERVICE_MEDICATION` `B`
on A.CS_ID = B.CS_ID
AND A.HOSPITAL_SOID = B.HOSPITAL_SOID
left join
`MEDICINE_DETAIL` `C`
on A.MEDICINE_ID = C.MEDICINE_ID
AND A.HOSPITAL_SOID = C.HOSPITAL_SOID
AND C.IS_DEL = 0
left join
`CLINICAL_SERVICE_DRUG` `D`
on A.CS_ID = D.CS_ID
AND A.HOSPITAL_SOID = D.HOSPITAL_SOID
AND D.IS_DEL = 0
left join
`CLINICAL_SERVICE_DRUG_EXT` `E`
on A.CS_ID = E.CS_ID
AND A.HOSPITAL_SOID = E.HOSPITAL_SOID
AND E.IS_DEL = 0
left join
`MEDICINE_HOSPITAL_SETTINGS` `F`
on A.MEDICINE_ID = F.MEDICINE_ID
AND A.HOSPITAL_SOID = F.HOSPITAL_SOID
AND F.IS_DEL = 0
left join
`MEDICATION_DOSAGE_ROUTE` `G`
on A.CS_ID = G.CS_ID
AND A.HOSPITAL_SOID = G.HOSPITAL_SOID
AND G.IS_DEL = 0
left join
`CLINICAL_SERVICE` `CLINICAL_SERVICE`
on A.CS_ID = CLINICAL_SERVICE.CS_ID
AND A.HOSPITAL_SOID = CLINICAL_SERVICE.HOSPITAL_SOID
AND CLINICAL_SERVICE.IS_DEL = 0
AND CS_CATEGORY_ID IN(
'98094',
'98095',
'98096',
'98097')
inner join
`BASIC_DATA_MAPPING` `BASIC_DATA_MAPPING`
on A.MEDICINE_ID = BASIC_DATA_MAPPING.HIS_BASIC_DATA_ID
inner join
`MED_INSUR_BASIC_DATA` `MED_INSUR_BASIC_DATA`
on BASIC_DATA_MAPPING.MED_INSUR_BASIC_DATA_ID = MED_INSUR_BASIC_DATA.MED_INSUR_BASIC_DATA_ID
where
A.MODIFIED_AT BETWEEN ${lowerbound} 
AND ${upperbound}
```

