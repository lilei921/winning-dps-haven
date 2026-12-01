-- TARGET_TABLE: YY_ZDDMK
-- 映射率：27.8%（已匹配 10/36，未匹配 26）
-- 主源表：WINDBA.DIAGNOSIS_PRINCIPAL（门诊）和 WINDBA.INP_PATIENT_ENC_DIAGNOSIS（住院）
-- 粒度：同机构同诊断编码一条；取修改/创建时间最新的记录，门诊优先打破并列
-- 两源 UNION ALL 后按机构+编码聚合；同组字段均从同一最新记录取值
-- 就诊级主诊断标志不当作字典属性；源表先过滤空机构/编码/时间
SELECT
    TO_CHAR(u."HOSPITAL_SOID") AS yljgdm, -- 诊断记录所属机构; 置信度:高
    MAX(u."DIAGNOSIS_CODE") KEEP (DENSE_RANK LAST ORDER BY u."EVENT_AT", u."SOURCE_RANK", u."SOURCE_RECORD_ID") AS zddmkey, -- 最新诊断内部代码；目标 numeric(12) 精度需运行验证; 置信度:中
    u."DIAGNOSIS_NO" AS id, -- 诊断业务编码；按机构和编码去重; 置信度:高
    MAX(u."DIAGNOSIS_DESC") KEEP (DENSE_RANK LAST ORDER BY u."EVENT_AT", u."SOURCE_RANK", u."SOURCE_RECORD_ID") AS name, -- 最新诊断描述; 置信度:高
    NULL AS py, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS wb, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS xwmc, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS icd9, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS icd10, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS yjjbdm, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS yjjbmc, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    MAX(u."INSUR_DIAGNOSIS_NO") KEEP (DENSE_RANK LAST ORDER BY u."EVENT_AT", u."SOURCE_RANK", u."SOURCE_RECORD_ID") AS ybzddm, -- 最新医保诊断编码; 置信度:高
    MAX(u."INSUR_DIAGNOSIS_NAME") KEEP (DENSE_RANK LAST ORDER BY u."EVENT_AT", u."SOURCE_RANK", u."SOURCE_RECORD_ID") AS ybzdmc, -- 最新医保诊断名称; 置信度:高
    NULL AS jlzt, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS sybz, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS memo, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS zxlb, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS tsbzdm, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS nbzddm, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS nbzdmc, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS crbdm, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS crbmc, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS sqsbbz, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS shzdbz, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS ybdm, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS sxbz, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS zddl, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS baid, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS bazdmc, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS dbzzdbz, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS sqzdbz, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS sypl, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    CASE WHEN MAX(u."IS_DEL") KEEP (DENSE_RANK LAST ORDER BY u."EVENT_AT", u."SOURCE_RANK", u."SOURCE_RECORD_ID") = 0 THEN 1 ELSE 0 END AS iscurrent, -- 最新记录的逻辑删除状态推导当前标志; 置信度:中
    MAX(u."EVENT_AT") AS gxrq, -- 最近一次来源记录时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    MAX(u."SOURCE_RECORD_ID") KEEP (DENSE_RANK LAST ORDER BY u."EVENT_AT", u."SOURCE_RANK", u."SOURCE_RECORD_ID") AS lsnid -- 最新诊断记录主键；门诊/住院来自不同主键空间; 置信度:中
FROM (
    SELECT
        o."HOSPITAL_SOID" AS "HOSPITAL_SOID",
        o."DIAGNOSIS_NO" AS "DIAGNOSIS_NO",
        o."DIAGNOSIS_CODE" AS "DIAGNOSIS_CODE",
        o."DIAGNOSIS_DESC" AS "DIAGNOSIS_DESC",
        o."INSUR_DIAGNOSIS_NO" AS "INSUR_DIAGNOSIS_NO",
        o."INSUR_DIAGNOSIS_NAME" AS "INSUR_DIAGNOSIS_NAME",
        o."IS_DEL" AS "IS_DEL",
        COALESCE(o."MODIFIED_AT", o."CREATED_AT") AS "EVENT_AT",
        o."DIAGNOSIS_PRINCIPAL_ID" AS "SOURCE_RECORD_ID",
        1 AS "SOURCE_RANK"
    FROM WINDBA."DIAGNOSIS_PRINCIPAL" o
    WHERE o."HOSPITAL_SOID" IS NOT NULL
      AND o."DIAGNOSIS_NO" IS NOT NULL
      AND o."DIAGNOSIS_CODE" IS NOT NULL
      AND (o."MODIFIED_AT" IS NOT NULL OR o."CREATED_AT" IS NOT NULL)
    UNION ALL
    SELECT
        i."HOSPITAL_SOID" AS "HOSPITAL_SOID",
        i."DIAGNOSIS_NO" AS "DIAGNOSIS_NO",
        i."DIAGNOSIS_CODE" AS "DIAGNOSIS_CODE",
        i."DIAGNOSIS_DESC" AS "DIAGNOSIS_DESC",
        i."INSUR_DIAGNOSIS_NO" AS "INSUR_DIAGNOSIS_NO",
        i."INSUR_DIAGNOSIS_NAME" AS "INSUR_DIAGNOSIS_NAME",
        i."IS_DEL" AS "IS_DEL",
        COALESCE(i."MODIFIED_AT", i."CREATED_AT") AS "EVENT_AT",
        i."PATIENT_ENCOUNTER_DIAGNOSIS_ID" AS "SOURCE_RECORD_ID",
        0 AS "SOURCE_RANK"
    FROM WINDBA."INP_PATIENT_ENC_DIAGNOSIS" i
    WHERE i."HOSPITAL_SOID" IS NOT NULL
      AND i."DIAGNOSIS_NO" IS NOT NULL
      AND i."DIAGNOSIS_CODE" IS NOT NULL
      AND (i."MODIFIED_AT" IS NOT NULL OR i."CREATED_AT" IS NOT NULL)
) u
GROUP BY u."HOSPITAL_SOID", u."DIAGNOSIS_NO"
