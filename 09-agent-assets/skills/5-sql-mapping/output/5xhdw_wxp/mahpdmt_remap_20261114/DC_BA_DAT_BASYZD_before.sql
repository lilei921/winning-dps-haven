SELECT
    NULL AS id, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzlsh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."HOSPITAL_SOID" AS yljgdm, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS yljgmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS jzlb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS bah, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS basyid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zdxh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zddm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."DIAGNOSIS_NAME" AS zdmc, -- 中文含义一致；置信度:中
    NULL AS zldm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zlmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zgqkdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zgqkmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS rybqdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."ADMISSION_CONDITION_NAME" AS rybqmc, -- 中文含义一致；置信度:中
    NULL AS zdlb, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zdlbmc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zdlx, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."DIAGNOSIS_TYPE_NAME" AS zdlxmc, -- 中文含义一致；置信度:中
    NULL AS jlzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS sjzt, -- 未找到可靠的单字段对应关系；置信度:未匹配
    'WIN60' AS sys_id, -- 指定固定系统标志；置信度:高
    s."MODIFIED_AT" AS gxrq, -- 通用业务字段对应，待核对粒度；置信度:低
    NULL AS jlscsj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS lsnid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isNew, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrqtimestr, -- 按主源表字段 MODIFIED_AT 取值；置信度:高
    s."CREATED_AT" AS timetempstr, -- 按主源表字段 CREATED_AT 取值；置信度:高
    s."CREATED_AT" AS createtime, -- 按主源表字段 CREATED_AT 取值；置信度:高
    NULL AS isdelete, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS timetempstr_cdc, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS zyhm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mzh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS patid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hzxm -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."INP_EMR_MAHP_DIAG" s;
