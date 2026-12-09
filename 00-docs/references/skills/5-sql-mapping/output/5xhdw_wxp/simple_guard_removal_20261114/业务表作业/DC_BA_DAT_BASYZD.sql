-- TARGET_TABLE: DC_BA_DAT_BASYZD
-- 映射率：80.6%（已匹配 29/36，未匹配 7）
-- 主源表：WINDBA.MAHP_DMTS_CLINICAL_DIAGNOSIS s
-- 关联：明细 MAHP_DMTS_ID + HOSPITAL_SOID 对应病案首页；保留明细记录粒度
-- 已按要求直接使用源字段；目标长度和数值精度待运行验证
SELECT
    s."MAHP_DMTS_CLINI_DIAGNOSIS_ID" AS id, -- MAHP_DMTS_CLINICAL_DIAGNOSIS.MAHP_DMTS_CLINI_DIAGNOSIS_ID 业务字段对应；类型兼容; 置信度:中
    TO_CHAR(p."ENCOUNTER_ID") AS jzlsh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(p."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS yljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzlb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    p."MAHP_NO" AS bah, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(p."MAHP_DMTS_ID") AS basyid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SEQ_NO" AS zdxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAGNOSIS_NO" AS zddm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAGNOSIS_NAME" AS zdmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAG_TREATMENT_NO" AS zldm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAG_TREATMENT_NAME" AS zlmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DISCHARGE_CONDITION_NO" AS zgqkdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DISCHARGE_CONDITION_NAME" AS zgqkmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ADMISSION_CONDITION_NO" AS rybqdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ADMISSION_CONDITION_NAME" AS rybqmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAG_PRIMARY_FLAG_NO" AS zdlb, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAG_PRIMARY_FLAG_NAME" AS zdlbmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAGNOSIS_TYPE_NO" AS zdlx, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DIAGNOSIS_TYPE_NAME" AS zdlxmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS jlzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sjzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    s."MODIFIED_AT" AS gxrq, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    s."CREATED_AT" AS jlscsj, -- MAHP_DMTS_CLINICAL_DIAGNOSIS.CREATED_AT 业务字段对应；类型兼容; 置信度:中
    s."MAHP_DMTS_CLINI_DIAGNOSIS_ID" AS lsnid, -- MAHP_DMTS_CLINICAL_DIAGNOSIS.MAHP_DMTS_CLINI_DIAGNOSIS_ID 业务字段对应；类型兼容; 置信度:中
    NULL AS isnew, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(s."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    s."CREATED_AT" AS timetempstr, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:低
    s."CREATED_AT" AS createtime, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    TO_CHAR(s."IS_DEL") AS isdelete, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS timetempstr_cdc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    p."IMRN" AS zyhm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS mzh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(p."PERSON_ID") AS patid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    p."FULL_NAME" AS hzxm -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
FROM WINDBA."MAHP_DMTS_CLINICAL_DIAGNOSIS" s
JOIN WINDBA."MAHP_DMTS_MAIN" p
  ON p."MAHP_DMTS_ID" = s."MAHP_DMTS_ID"
 AND p."HOSPITAL_SOID" = s."HOSPITAL_SOID"