SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- MRAS_DIM_WARD.HOSPITAL_SOID，按字段含义对应；置信度:高
    s."MRAS_DIM_WARD_ID" AS bqkey, -- MRAS_DIM_WARD.MRAS_DIM_WARD_ID，按字段含义对应；置信度:高
    s."WARD_NO" AS id, -- MRAS_DIM_WARD.WARD_NO，按字段含义对应；置信度:高
    s."WARD_NAME" AS name, -- MRAS_DIM_WARD.WARD_NAME，按字段含义对应；置信度:高
    s."PINYIN" AS py, -- MRAS_DIM_WARD.PINYIN，按字段含义对应；置信度:高
    s."WUBI" AS wb, -- MRAS_DIM_WARD.WUBI，按字段含义对应；置信度:高
    TO_CHAR(s."HOSPITAL_AREA_ID") AS yydm, -- MRAS_DIM_WARD.HOSPITAL_AREA_ID，按字段含义对应；置信度:中
    NULL AS yymc, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS cws, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS lb, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS jlzt, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS memo, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS yydm2, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS sy_sdbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS sy_netaddr, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS orderno, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS jcbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS tsbqbz, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS yzzxczyh, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    NULL AS iscurrent, -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- MRAS_DIM_WARD.MODIFIED_AT，按字段含义对应；置信度:高
    'WIN60' AS sys_id, -- 固定系统标识；置信度:高
    NULL AS lsnid -- 来源表无可靠字段对应，待业务规则确认；置信度:未匹配
FROM WINDBA."MRAS_DIM_WARD" s;
