-- TARGET_TABLE: DC_BA_DAT_BASYSS
-- 映射率：83.8%（已匹配 57/68，未匹配 11）
-- 主源表：WINDBA.MAHP_DMTS_CLINICAL_OPERATION s
-- 关联：明细 MAHP_DMTS_ID + HOSPITAL_SOID 对应病案首页；保留明细记录粒度
-- 已按要求直接使用源字段；目标长度和数值精度待运行验证
SELECT
    s."MAHP_DMTS_CLINI_OPERATION_ID" AS id, -- MAHP_DMTS_CLINICAL_OPERATION.MAHP_DMTS_CLINI_OPERATION_ID 业务字段对应；类型兼容; 置信度:中
    TO_CHAR(p."ENCOUNTER_ID") AS jzlsh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(p."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS yljgmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzlb, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    p."MAHP_NO" AS bah, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    TO_CHAR(p."MAHP_DMTS_ID") AS basyid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SEQ_NO" AS sssxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPERATION_NO" AS ssczdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPERATION_NAME" AS ssczmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPERATION_PERFORMED_AT" AS ssrq, -- MAHP_DMTS_CLINICAL_OPERATION.OPERATION_PERFORMED_AT 业务字段对应；类型兼容; 置信度:中
    s."OPERATION_START_AT" AS sskssj, -- MAHP_DMTS_CLINICAL_OPERATION.OPERATION_START_AT 业务字段对应；类型兼容; 置信度:中
    s."OPERATION_END_AT" AS ssjssj, -- MAHP_DMTS_CLINICAL_OPERATION.OPERATION_END_AT 业务字段对应；类型兼容; 置信度:中
    s."OPERATION_GRADE_NO" AS ssdjdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPERATION_GRADE_NAME" AS ssdjmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SURGEON_NO" AS zdysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SURGEON_NAME" AS zdysmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."FIRST_ASSISTANT_NO" AS dyzsdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."FIRST_ASSISTANT_NAME" AS dyzsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SECOND_ASSISTANT_NO" AS dezsdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SECOND_ASSISTANT_NAME" AS dezsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INCISION_POSITION_HEALING_NO" AS qkyhdjdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INCISION_POSITION_HEALING_NAME" AS qkyhdjmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INCISION_GRADE_NO" AS qkdjdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INCISION_GRADE_NAME" AS qkdjmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS sqzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sqzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS shzddm, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS shzdmc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    s."ANES_MODE_NO" AS mzfsdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ANES_MODE_NAME" AS mzfsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ANESTHESIA_REACTION_NO" AS mzfydm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ANESTHESIA_REACTION_NAME" AS mzfymc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ANES_DOCT_NO" AS mzysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ANES_DOCT_NAME" AS mzysmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPER_DEPT_NO" AS ssksdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPER_DEPT_NAME" AS ssksmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPER_CMPL_NO" AS ssbfzdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPER_CMPL_NAME" AS ssbfzmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."MIN_INVA_SURGERY_NO" AS wcssbzdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."MIN_INVA_SURGERY_NAME" AS wcssbz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."PRIMARY_OPERATION_NO" AS zcbz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SURGERY_INFECTION_NO" AS isssgr, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS sjzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jlzt, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    s."MODIFIED_AT" AS gxrq, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    s."CREATED_AT" AS jlscsj, -- MAHP_DMTS_CLINICAL_OPERATION.CREATED_AT 业务字段对应；类型兼容; 置信度:中
    s."MAHP_DMTS_CLINI_OPERATION_ID" AS lsnid, -- MAHP_DMTS_CLINICAL_OPERATION.MAHP_DMTS_CLINI_OPERATION_ID 业务字段对应；类型兼容; 置信度:中
    s."SURGICAL_SITE_INFECTION_NO" AS ssbwgr, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."PRE_OPER_ANTIBIOTIC_USED_NO" AS sqgybz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."UNPLANNED_REOPERATION_NO" AS cfsssbz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPERATION_SCHEDULED_NO" AS zqssbz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."EMERGENCY_OPERATION_NO" AS qjssbz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."PRE_OPER_ANTIBIOTIC_USED_NO" AS ywylbz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS isnew, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(s."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    s."CREATED_AT" AS timetempstr, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:低
    s."CREATED_AT" AS createtime, -- 当前明细/首页主表时间；timetempstr 的目标 varbinary 转换需运行验证; 置信度:高
    TO_CHAR(s."IS_DEL") AS isdelete, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS timetempstr_cdc, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    p."IMRN" AS zyhm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS mzh, -- 三张 MAHP 来源表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(p."PERSON_ID") AS patid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    p."FULL_NAME" AS hzxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OPER_CONTINUED_HOURS" AS sscxsj, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ANES_ASA_GRADE_NO" AS mzfjdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ANES_ASA_GRADE_NAME" AS mzfjmc -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
FROM WINDBA."MAHP_DMTS_CLINICAL_OPERATION" s
JOIN WINDBA."MAHP_DMTS_MAIN" p
  ON p."MAHP_DMTS_ID" = s."MAHP_DMTS_ID"
 AND p."HOSPITAL_SOID" = s."HOSPITAL_SOID"