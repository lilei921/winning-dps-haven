-- TARGET_TABLE: YY_ZDDMK
-- 映射率：27.8%（已匹配 10/36，未匹配 26）
-- 主源表：WINDBA.DIAGNOSIS_PRINCIPAL（门诊）和 WINDBA.INP_PATIENT_ENC_DIAGNOSIS（住院）
-- 粒度：同机构同诊断编码一条；取修改/创建时间最新的记录，门诊优先打破并列
-- 两源 UNION ALL 后按机构+编码去重；就诊级主诊断标志不当作字典属性
SELECT
    TO_CHAR(d."HOSPITAL_SOID") AS yljgdm, -- 诊断记录所属机构; 置信度:高
    d."DIAGNOSIS_CODE" AS zddmkey, -- 诊断内部代码；目标 numeric(12) 精度需运行验证; 置信度:中
    d."DIAGNOSIS_NO" AS id, -- 诊断业务编码；按机构和编码去重; 置信度:高
    d."DIAGNOSIS_DESC" AS name, -- 诊断描述; 置信度:高
    NULL AS py, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS wb, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS xwmc, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS icd9, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS icd10, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS yjjbdm, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    NULL AS yjjbmc, -- 两张就诊诊断表无可靠的字典级字段或转换口径; 置信度:未匹配
    d."INSUR_DIAGNOSIS_NO" AS ybzddm, -- 医保诊断编码; 置信度:高
    d."INSUR_DIAGNOSIS_NAME" AS ybzdmc, -- 医保诊断名称; 置信度:高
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
    CASE WHEN d."IS_DEL" = 0 THEN 1 ELSE 0 END AS iscurrent, -- 最新记录的逻辑删除状态推导当前标志; 置信度:中
    COALESCE(d."MODIFIED_AT", d."CREATED_AT") AS gxrq, -- 最近一次来源记录时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    d."SOURCE_RECORD_ID" AS lsnid -- 最近一次诊断记录主键；门诊/住院来自不同主键空间; 置信度:中
FROM (
    SELECT u.*,
           ROW_NUMBER() OVER (
               PARTITION BY u."HOSPITAL_SOID", u."DIAGNOSIS_NO"
               ORDER BY COALESCE(u."MODIFIED_AT", u."CREATED_AT") DESC NULLS LAST,
                        u."SOURCE_RANK", u."SOURCE_RECORD_ID" DESC
           ) AS "RN"
    FROM (
        SELECT
            o."HOSPITAL_SOID" AS "HOSPITAL_SOID",
            o."DIAGNOSIS_NO" AS "DIAGNOSIS_NO",
            o."DIAGNOSIS_CODE" AS "DIAGNOSIS_CODE",
            o."DIAGNOSIS_DESC" AS "DIAGNOSIS_DESC",
            o."INSUR_DIAGNOSIS_NO" AS "INSUR_DIAGNOSIS_NO",
            o."INSUR_DIAGNOSIS_NAME" AS "INSUR_DIAGNOSIS_NAME",
            o."IS_DEL" AS "IS_DEL",
            o."CREATED_AT" AS "CREATED_AT",
            o."MODIFIED_AT" AS "MODIFIED_AT",
            o."DIAGNOSIS_PRINCIPAL_ID" AS "SOURCE_RECORD_ID",
            0 AS "SOURCE_RANK"
        FROM WINDBA."DIAGNOSIS_PRINCIPAL" o
        UNION ALL
        SELECT
            i."HOSPITAL_SOID" AS "HOSPITAL_SOID",
            i."DIAGNOSIS_NO" AS "DIAGNOSIS_NO",
            i."DIAGNOSIS_CODE" AS "DIAGNOSIS_CODE",
            i."DIAGNOSIS_DESC" AS "DIAGNOSIS_DESC",
            i."INSUR_DIAGNOSIS_NO" AS "INSUR_DIAGNOSIS_NO",
            i."INSUR_DIAGNOSIS_NAME" AS "INSUR_DIAGNOSIS_NAME",
            i."IS_DEL" AS "IS_DEL",
            i."CREATED_AT" AS "CREATED_AT",
            i."MODIFIED_AT" AS "MODIFIED_AT",
            i."PATIENT_ENCOUNTER_DIAGNOSIS_ID" AS "SOURCE_RECORD_ID",
            1 AS "SOURCE_RANK"
        FROM WINDBA."INP_PATIENT_ENC_DIAGNOSIS" i
    ) u
    WHERE u."HOSPITAL_SOID" IS NOT NULL
      AND u."DIAGNOSIS_NO" IS NOT NULL
      AND u."DIAGNOSIS_CODE" IS NOT NULL
      AND COALESCE(u."MODIFIED_AT", u."CREATED_AT") IS NOT NULL
) d
WHERE d."RN" = 1
