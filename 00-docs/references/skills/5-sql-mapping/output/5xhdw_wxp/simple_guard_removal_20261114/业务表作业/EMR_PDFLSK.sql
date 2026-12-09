-- TARGET_TABLE: EMR_PDFLSK
-- 门诊/住院分别保留每条病历内容历史记录，不限制为当前版本
-- 住院 PDF 路径未找到可靠来源，WJLJ 保留 NULL；不可将正文或 HTML 路径冒充 PDF
-- 已按要求直接使用源字段；目标长度和数值精度待运行验证
SELECT
    TO_CHAR(o."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:高
    o."EMR_SET_ID" AS qtbljlxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    r."ENCOUNTER_ID" AS hissyxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."EMR_SET_TITLE" AS name, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    CASE WHEN LENGTH(CASE WHEN s."EMR_ID" = r."EMR_ID" AND s."STAMPED_RESOURCE_LOCATION" IS NOT NULL THEN s."STAMPED_RESOURCE_LOCATION" WHEN REGEXP_LIKE(r."EMR_RESOURCE_LOCATION", '\.pdf([?]|$)', 'i') THEN r."EMR_RESOURCE_LOCATION" END) <= 256 THEN CASE WHEN s."EMR_ID" = r."EMR_ID" AND s."STAMPED_RESOURCE_LOCATION" IS NOT NULL THEN s."STAMPED_RESOURCE_LOCATION" WHEN REGEXP_LIKE(r."EMR_RESOURCE_LOCATION", '\.pdf([?]|$)', 'i') THEN r."EMR_RESOURCE_LOCATION" END END AS wjlj, -- 当前签章 PDF 位置或历史记录中明确 .pdf 的资源位置; 置信度:中
    TO_CHAR(c."EMR_CLASS_CODE") AS mldm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    NULL AS memo, -- 没有与 PDF 历史文件对应的备注; 置信度:未匹配
    r."ENCOUNTER_ID" AS syxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS isnew, -- 没有旧目标 isNew 业务口径; 置信度:未匹配
    TO_CHAR(o."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 门诊内容修改时间字符串; 置信度:高
    o."CREATED_AT" AS timetempstr, -- 沿用创建时间；目标 varbinary 需运行验证; 置信度:中
    o."CREATED_AT" AS createtime, -- 门诊内容创建时间; 置信度:高
    o."MODIFIED_AT" AS gxrq, -- 门诊内容修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    o."EMR_RECORD_CONTENT_ID" AS lsnid, -- 门诊历史内容主键; 置信度:高
    CASE WHEN o."IS_DEL" IN (0, 1) THEN TO_CHAR(o."IS_DEL") END AS isdelete, -- 门诊内容逻辑删除标志; 置信度:中
    2 AS pat_type, -- 门诊病历类型；目标字典约定 2=门诊; 置信度:高
    s."PERSON_ID" AS patid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    p."OMRN" AS blh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(r."PATIENT_NAME") AS hzxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    o."CREATED_AT" AS cjsj -- 门诊历史内容创建时间; 置信度:高
FROM WINDBA."EMR_RECORD_CONTENT" o
JOIN WINDBA."EMR_RECORD" r
  ON r."EMR_ID" = o."EMR_ID" AND r."EMR_SET_ID" = o."EMR_SET_ID"
  AND r."HOSPITAL_SOID" = o."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMR_SET" s
  ON s."EMR_SET_ID" = o."EMR_SET_ID" AND s."HOSPITAL_SOID" = o."HOSPITAL_SOID"
LEFT JOIN WINDBA."PERSON" p
  ON p."PERSON_ID" = s."PERSON_ID" AND p."HOSPITAL_SOID" = s."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMR_CLASS" c
  ON c."EMR_CLASS_ID" = s."EMR_CLASS_ID" AND c."HOSPITAL_SOID" = s."HOSPITAL_SOID"
UNION ALL
SELECT
    TO_CHAR(n."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:高
    n."INP_EMR_SET_ID" AS qtbljlxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    r."ENCOUNTER_ID" AS hissyxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(i."INP_EMR_SET_TITLE") AS name, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    NULL AS wjlj, -- 住院内容及历史记录没有 PDF 文件位置；HTML_PATH 和患者附件不是对应的 PDF; 置信度:未匹配
    TO_CHAR(c."EMR_CLASS_CODE") AS mldm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:低
    NULL AS memo, -- 没有与 PDF 历史文件对应的备注; 置信度:未匹配
    r."ENCOUNTER_ID" AS syxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS isnew, -- 没有旧目标 isNew 业务口径; 置信度:未匹配
    TO_CHAR(n."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 住院内容修改时间字符串; 置信度:高
    n."CREATED_AT" AS timetempstr, -- 沿用创建时间；目标 varbinary 需运行验证; 置信度:中
    n."CREATED_AT" AS createtime, -- 住院内容创建时间; 置信度:高
    n."MODIFIED_AT" AS gxrq, -- 住院内容修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    n."INP_EMR_CONTENT_ID" AS lsnid, -- 住院历史内容主键; 置信度:高
    CASE WHEN n."IS_DEL" IN (0, 1) THEN TO_CHAR(n."IS_DEL") END AS isdelete, -- 住院内容逻辑删除标志; 置信度:中
    1 AS pat_type, -- 住院病历类型；目标字典约定 1=住院; 置信度:高
    e."PERSON_ID" AS patid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    e."IMRN" AS blh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(e."FULL_NAME") AS hzxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    n."CREATED_AT" AS cjsj -- 住院历史内容创建时间; 置信度:高
FROM WINDBA."INPATIENT_EMR_CONTENT" n
JOIN WINDBA."INPATIENT_EMR_RECORD" r
  ON r."INP_EMR_RECORD_ID" = n."INP_EMR_RECORD_ID"
  AND r."INP_EMR_SET_ID" = n."INP_EMR_SET_ID"
  AND r."HOSPITAL_SOID" = n."HOSPITAL_SOID"
LEFT JOIN WINDBA."INPATIENT_EMR_SET" i
  ON i."INP_EMR_SET_ID" = n."INP_EMR_SET_ID" AND i."HOSPITAL_SOID" = n."HOSPITAL_SOID"
LEFT JOIN WINDBA."INPATIENT_ENCOUNTER" e
  ON e."ENCOUNTER_ID" = r."ENCOUNTER_ID" AND e."HOSPITAL_SOID" = r."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMR_CLASS" c
  ON c."EMR_CLASS_ID" = i."INP_EMR_CLASS_ID" AND c."HOSPITAL_SOID" = i."HOSPITAL_SOID"