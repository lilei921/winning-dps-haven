SELECT
    NULL AS yljgdm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS qtbljlxh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS hissyxh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS name, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS wjlj, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS mldm, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS memo, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS syxh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isNew, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."MODIFIED_AT" AS gxrqtimestr, -- 按主源表字段 MODIFIED_AT 取值；置信度:高
    s."CREATED_AT" AS timetempstr, -- 按主源表字段 CREATED_AT 取值；置信度:高
    s."CREATED_AT" AS createtime, -- 按主源表字段 CREATED_AT 取值；置信度:高
    NULL AS gxrq, -- 未找到可靠的单字段对应关系；置信度:未匹配
    'WIN60' AS sys_id, -- 指定固定系统标志；置信度:高
    NULL AS lsnid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS isdelete, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS pat_type, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS patid, -- 未找到可靠的单字段对应关系；置信度:未匹配
    NULL AS blh, -- 未找到可靠的单字段对应关系；置信度:未匹配
    s."PATIENT_NAME" AS hzxm, -- 中文含义一致；主源候选低置信度；置信度:低
    NULL AS cjsj -- 未找到可靠的单字段对应关系；置信度:未匹配
FROM WINDBA."EMR_RECORD" s;
