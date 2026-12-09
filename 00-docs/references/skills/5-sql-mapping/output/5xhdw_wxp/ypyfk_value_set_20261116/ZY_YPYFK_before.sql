SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- DOSAGE_ROUTE.HOSPITAL_SOID，按字段含义对应；置信度:高
    s."DOSAGE_ROUTE_ID" AS ypyfkey, -- DOSAGE_ROUTE.DOSAGE_ROUTE_ID，按字段含义对应；置信度:高
    TO_CHAR(s."DOSAGE_ROUTE_CODE") AS id, -- DOSAGE_ROUTE.DOSAGE_ROUTE_CODE，按字段含义对应；置信度:高
    s."DOSAGE_ROUTE_NAME" AS name, -- DOSAGE_ROUTE.DOSAGE_ROUTE_NAME，按字段含义对应；置信度:高
    s."PINYIN" AS py, -- DOSAGE_ROUTE.PINYIN，按字段含义对应；置信度:高
    s."WUBI" AS wb, -- DOSAGE_ROUTE.WUBI，按字段含义对应；置信度:高
    NULL AS zbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."DOSAGE_ROUTE_TYPE_CODE" AS lb, -- DOSAGE_ROUTE.DOSAGE_ROUTE_TYPE_CODE，按字段含义对应；置信度:高
    s."ENABLED_FLAG" AS jlzt, -- DOSAGE_ROUTE.ENABLED_FLAG，按字段含义对应；置信度:高
    s."MEMO" AS memo, -- DOSAGE_ROUTE.MEMO，按字段含义对应；置信度:高
    NULL AS tmdybz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS iscurrent, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- DOSAGE_ROUTE.MODIFIED_AT，按字段含义对应；置信度:高
    'WIN60' AS sys_id, -- 固定系统标识；置信度:高
    NULL AS lsnid -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
FROM WINDBA."DOSAGE_ROUTE" s;
