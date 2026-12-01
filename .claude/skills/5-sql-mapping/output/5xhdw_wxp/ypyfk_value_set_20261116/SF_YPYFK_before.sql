SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS ypyfkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS py, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS dyyplb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jlkzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    'WIN60' AS sys_id, -- 指定固定系统标志；置信度:高
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."MEDICINE_DOSAGE_ROUTE" s;
