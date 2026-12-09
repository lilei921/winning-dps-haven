-- TARGET_TABLE: EMR_BLWJJGNRK
-- 门诊与住院分别按当前病历记录取数，UNION ALL 保留两路完整 NCLOB 正文
-- 旧目标表的短数字键无法容纳部分 WiNEX 19 位 ID，超范围置空，不截断
SELECT
    CASE WHEN LENGTH(TO_CHAR(o."HOSPITAL_SOID")) <= 32 THEN TO_CHAR(o."HOSPITAL_SOID") END AS yljgdm, -- 门诊段落医院 SOID; 置信度:高
    CASE WHEN s."ENCOUNTER_ID" BETWEEN 0 AND 999999999 THEN s."ENCOUNTER_ID" END AS syxh, -- 门诊就诊 ID；超出目标 numeric(9) 置空; 置信度:中
    CASE WHEN s."EMR_SET_ID" BETWEEN 0 AND 999999999999 THEN s."EMR_SET_ID" END AS qtbljlxh, -- 门诊病历主键；超出目标 numeric(12) 置空; 置信度:中
    NULL AS blwjdm, -- 门诊病历主表无可靠模板编码来源; 置信度:未匹配
    CASE WHEN LENGTH(TO_CHAR(c."EMR_CLASS_CODE")) <= 12 THEN TO_CHAR(c."EMR_CLASS_CODE") END AS mxfldm, -- 门诊病历分类代码; 置信度:中
    CASE WHEN o."SEQ_NO" BETWEEN 0 AND 2147483647 THEN o."SEQ_NO" END AS wjjg_index, -- 段落排序序号；超出 int 置空; 置信度:中
    CASE WHEN LENGTH(o."EMR_SECTION_WIN_ID") <= 64 THEN o."EMR_SECTION_WIN_ID" END AS wjjgdm, -- 门诊段落卫宁标识；超长置空; 置信度:中
    CASE WHEN LENGTH(o."EMR_SECTION_NAME") <= 255 THEN o."EMR_SECTION_NAME" END AS wjjgmc, -- 门诊段落名称；超长置空; 置信度:中
    CASE WHEN LENGTH(o."EMR_SECTION_DISPLAY_NAME") <= 255 THEN o."EMR_SECTION_DISPLAY_NAME" END AS wjjgxsmc, -- 门诊段落显示名称；超长置空; 置信度:中
    o."EMR_SECTION_PLAIN_TEXT" AS wbnr, -- 门诊段落完整纯文本; 置信度:高
    CASE WHEN LENGTH(TO_CHAR(o."EMR_SECTION_CONCEPT_ID")) <= 64 THEN TO_CHAR(o."EMR_SECTION_CONCEPT_ID") END AS wjjgbqid, -- 段落概念标识；标签口径待确认; 置信度:低
    CASE WHEN LENGTH(o."EMR_SECTION_DISPLAY_NAME") <= 256 THEN o."EMR_SECTION_DISPLAY_NAME" END AS wjjgbqmc, -- 段落显示名称；标签名称口径待确认; 置信度:低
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
    CASE WHEN LENGTH(TO_CHAR(n."HOSPITAL_SOID")) <= 32 THEN TO_CHAR(n."HOSPITAL_SOID") END AS yljgdm, -- 住院段落医院 SOID; 置信度:高
    CASE WHEN n."ENCOUNTER_ID" BETWEEN 0 AND 999999999 THEN n."ENCOUNTER_ID" END AS syxh, -- 住院就诊 ID；超出目标 numeric(9) 置空; 置信度:中
    CASE WHEN i."INP_EMR_SET_ID" BETWEEN 0 AND 999999999999 THEN i."INP_EMR_SET_ID" END AS qtbljlxh, -- 住院病历主键；超出目标 numeric(12) 置空; 置信度:中
    CASE WHEN LENGTH(t."EMR_MRT_NO") <= 64 THEN t."EMR_MRT_NO" END AS blwjdm, -- 住院病历模板编码; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(c."EMR_CLASS_CODE")) <= 12 THEN TO_CHAR(c."EMR_CLASS_CODE") END AS mxfldm, -- 住院病历分类代码; 置信度:中
    CASE WHEN n."SEQ_NO" BETWEEN 0 AND 2147483647 THEN n."SEQ_NO" END AS wjjg_index, -- 住院段落排序序号; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(n."INP_EMR_SECTION_WIN_ID")) <= 64 THEN TO_CHAR(n."INP_EMR_SECTION_WIN_ID") END AS wjjgdm, -- 住院段落卫宁标识；超长置空; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(n."INP_EMR_SECTION_NAME")) <= 255 THEN TO_CHAR(n."INP_EMR_SECTION_NAME") END AS wjjgmc, -- 住院段落名称；超长置空; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(n."INP_EMR_SECTION_DISPLAY_NAME")) <= 255 THEN TO_CHAR(n."INP_EMR_SECTION_DISPLAY_NAME") END AS wjjgxsmc, -- 住院段落显示名称；超长置空; 置信度:中
    n."INP_EMR_SECTION_PLAIN_TEXT" AS wbnr, -- 住院段落完整纯文本; 置信度:高
    CASE WHEN LENGTH(TO_CHAR(n."INP_EMR_SECTION_CONCEPT_ID")) <= 64 THEN TO_CHAR(n."INP_EMR_SECTION_CONCEPT_ID") END AS wjjgbqid, -- 段落概念标识；标签口径待确认; 置信度:低
    CASE WHEN LENGTH(TO_CHAR(n."INP_EMR_SECTION_DISPLAY_NAME")) <= 256 THEN TO_CHAR(n."INP_EMR_SECTION_DISPLAY_NAME") END AS wjjgbqmc, -- 段落显示名称；标签名称口径待确认; 置信度:低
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
