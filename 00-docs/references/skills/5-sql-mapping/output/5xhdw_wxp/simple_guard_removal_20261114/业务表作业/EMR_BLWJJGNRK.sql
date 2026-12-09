-- TARGET_TABLE: EMR_BLWJJGNRK
-- 门诊与住院分别按当前病历记录取数，UNION ALL 保留两路完整 NCLOB 正文
-- 已按要求直接使用源字段；目标长度和数值精度待运行验证
SELECT
    TO_CHAR(o."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:高
    s."ENCOUNTER_ID" AS syxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."EMR_SET_ID" AS qtbljlxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS blwjdm, -- 门诊病历主表无可靠模板编码来源; 置信度:未匹配
    TO_CHAR(c."EMR_CLASS_CODE") AS mxfldm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    o."SEQ_NO" AS wjjg_index, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    o."EMR_SECTION_WIN_ID" AS wjjgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    o."EMR_SECTION_NAME" AS wjjgmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    o."EMR_SECTION_DISPLAY_NAME" AS wjjgxsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    o."EMR_SECTION_PLAIN_TEXT" AS wbnr, -- 门诊段落完整纯文本; 置信度:高
    TO_CHAR(o."EMR_SECTION_CONCEPT_ID") AS wjjgbqid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    o."EMR_SECTION_DISPLAY_NAME" AS wjjgbqmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    NULL AS isnew, -- 没有目标 isNew 业务口径; 置信度:未匹配
    TO_CHAR(o."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 门诊段落修改时间字符串; 置信度:高
    o."CREATED_AT" AS timetempstr, -- 沿用创建时间；目标 varbinary 需运行验证; 置信度:中
    o."CREATED_AT" AS createtime, -- 门诊段落创建时间; 置信度:高
    o."MODIFIED_AT" AS gxrq, -- 门诊段落修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    o."OUT_EMR_SECTION_ID" AS lsnid, -- 门诊段落主键保留于 bigint 血缘字段; 置信度:中
    CASE WHEN o."IS_DEL" IN (0, 1) THEN TO_CHAR(o."IS_DEL") END AS isdelete, -- 门诊段落逻辑删除标志; 置信度:中
    NULL AS timetempstr_cdc -- 没有 CDC 二进制时间戳来源; 置信度:未匹配
FROM WINDBA."OUTP_EMR_SECTION" o
JOIN WINDBA."EMR_SET" s
  ON s."EMR_ID" = o."EMR_ID" AND s."HOSPITAL_SOID" = o."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMR_CLASS" c
  ON c."EMR_CLASS_ID" = s."EMR_CLASS_ID" AND c."HOSPITAL_SOID" = s."HOSPITAL_SOID"
UNION ALL
SELECT
    TO_CHAR(n."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:高
    n."ENCOUNTER_ID" AS syxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    i."INP_EMR_SET_ID" AS qtbljlxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    t."EMR_MRT_NO" AS blwjdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(c."EMR_CLASS_CODE") AS mxfldm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    n."SEQ_NO" AS wjjg_index, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(n."INP_EMR_SECTION_WIN_ID") AS wjjgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(n."INP_EMR_SECTION_NAME") AS wjjgmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(n."INP_EMR_SECTION_DISPLAY_NAME") AS wjjgxsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    n."INP_EMR_SECTION_PLAIN_TEXT" AS wbnr, -- 住院段落完整纯文本; 置信度:高
    TO_CHAR(n."INP_EMR_SECTION_CONCEPT_ID") AS wjjgbqid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    TO_CHAR(n."INP_EMR_SECTION_DISPLAY_NAME") AS wjjgbqmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    NULL AS isnew, -- 没有目标 isNew 业务口径; 置信度:未匹配
    TO_CHAR(n."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 住院段落修改时间字符串; 置信度:高
    n."CREATED_AT" AS timetempstr, -- 沿用创建时间；目标 varbinary 需运行验证; 置信度:中
    n."CREATED_AT" AS createtime, -- 住院段落创建时间; 置信度:高
    n."MODIFIED_AT" AS gxrq, -- 住院段落修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    n."INP_EMR_SECTION_ID" AS lsnid, -- 住院段落主键保留于 bigint 血缘字段; 置信度:中
    CASE WHEN n."IS_DEL" IN (0, 1) THEN TO_CHAR(n."IS_DEL") END AS isdelete, -- 住院段落逻辑删除标志; 置信度:中
    NULL AS timetempstr_cdc -- 没有 CDC 二进制时间戳来源; 置信度:未匹配
FROM WINDBA."INPATIENT_EMR_SECTION" n
JOIN WINDBA."INPATIENT_EMR_SET" i
  ON i."INP_EMR_SET_ID" = n."INP_EMR_SET_ID" AND i."HOSPITAL_SOID" = n."HOSPITAL_SOID"
JOIN WINDBA."INPATIENT_EMR_CONTENT" ic
  ON ic."INP_EMR_CONTENT_ID" = n."INP_EMR_CONTENT_ID"
  AND ic."INP_EMR_SET_ID" = i."INP_EMR_SET_ID"
  AND ic."INP_EMR_RECORD_ID" = i."INP_EMR_RECORD_ID"
  AND ic."HOSPITAL_SOID" = i."HOSPITAL_SOID" AND ic."IS_DEL" = 0
LEFT JOIN WINDBA."EMR_TEMPLATE" t
  ON t."EMR_MRT_ID" = i."INP_MRT_ID" AND t."HOSPITAL_SOID" = i."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMR_CLASS" c
  ON c."EMR_CLASS_ID" = i."INP_EMR_CLASS_ID" AND c."HOSPITAL_SOID" = i."HOSPITAL_SOID"