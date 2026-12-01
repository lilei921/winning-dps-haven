SELECT
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS ypjxkey, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."FORM_NAME" AS name, -- 中文含义一致；主源候选低置信度；置信度:低
    s."PINYIN" AS py, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    s."WUBI" AS wb, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    NULL AS color, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS fzbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zxcbz, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS iscurrent, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；主源候选低置信度；置信度:低
    'WIN60' AS sys_id, -- 指定固定系统标志；置信度:高
    NULL AS lsnid -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."IMIS_MDS_DRUG_FORM_DICT" s;
