-- TARGET_TABLE: YY_SFDXMK
-- 映射率：46.2%（已匹配 18/39，未匹配 21）
-- 主源表：WINDBA.CHARGING_ITEM_CATEGORY
-- 表关联：无
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 医院SOID对应机构编码; 置信度:高
    s."CHARGING_ITEM_CATEGORY_ID" AS dxmkey, -- 收费大项目主键; 置信度:高
    s."CHARGING_ITEM_CATEGORY_NO" AS id, -- 收费大项目编码；目标长度32需数据验证; 置信度:高
    s."CHARGING_ITEM_CATEGORY_NAME" AS name, -- 收费大项目名称; 置信度:高
    s."PINYIN" AS py, -- 拼音码; 置信度:高
    s."WUBI" AS wb, -- 五笔码; 置信度:高
    NULL AS xtbz, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."OUTP_INVOICE_ITEM_CODE") AS mzfp_id, -- 门诊发票项目代码；目标长度8需数据验证; 置信度:高
    NULL AS mzfp_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."INP_INVOICE_ITEM_CODE") AS zyfp_id, -- 住院发票项目代码；目标长度8需数据验证; 置信度:高
    NULL AS zyfp_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."OUTP_ACCOUNTING_SUBJECT_CODE") AS mzkj_id, -- 门诊会计科目代码；目标长度8需数据验证; 置信度:高
    NULL AS mzkj_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."INP_ACCOUNTING_SUBJECT_CODE") AS zykj_id, -- 住院会计科目代码；目标长度8需数据验证; 置信度:高
    NULL AS zykj_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."ACCOUNTING_ITEM_CODE") AS hsxm_id, -- 核算项目代码；目标长度8需数据验证; 置信度:中
    NULL AS hsxm_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."MEDICAL_RECORD_ITEM_CODE") AS baxm_id, -- 病案项目代码；目标长度8需数据验证; 置信度:高
    NULL AS baxm_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS ypbz, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS tsbz, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS memo, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."OUTP_INSURACE_ITEM_CODE") AS mzyb_id, -- 门诊医保项目代码；目标长度8需数据验证; 置信度:高
    NULL AS mzyb_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    TO_CHAR(s."INP_INSURACE_ITEM_CODE") AS zyyb_id, -- 住院医保项目代码；目标长度8需数据验证; 置信度:高
    NULL AS zyyb_mc, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS yptjbz, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS cljmbz, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS ftbz, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS mzkdksbl, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS mzybbl, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS mzzxksbl, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS zykdksbl, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS zyybbl, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    NULL AS zyzxksbl, -- 来源表无可靠的同义字段或业务规则; 置信度:未匹配
    CASE WHEN s."IS_DEL" = 0 THEN 1 ELSE 0 END AS iscurrent, -- 由逻辑删除标志转换历史维状态; 置信度:高
    COALESCE(s."MODIFIED_AT", s."CREATED_AT") AS gxrq, -- 最后修改时间回退创建时间; 置信度:高
    'WIN60' AS sys_id, -- 现有作业约定的系统标识; 置信度:高
    s."CHARGING_ITEM_CATEGORY_ID" AS lsnid -- 来源主键作为历史流水号; 置信度:高
FROM WINDBA."CHARGING_ITEM_CATEGORY" s
