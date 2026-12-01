-- TARGET_TABLE: OUTP_JZJLK
-- 映射率：46.2%（已匹配 43/93，未匹配 50）
-- 主源表：WINDBA.OUTP_ENCOUNTER s；仅使用此主表，无关联
-- 更新时间使用主表 MODIFIED_AT；当前调度未配置增量边界参数
-- 已按要求直接使用源字段；目标长度和数值精度待运行验证
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ID" AS xh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ENCOUNTER_ID" AS ghxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."PERSON_ID" AS patid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OMRN" AS blh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."MED_INSUR_TYPE_NO" AS ybdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CARD_NO" AS cardno, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."PERSON_NAME" AS hzxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS py, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."GENDER_NO" AS sex, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    CASE WHEN REGEXP_LIKE(SUBSTR(s."BIRTH_DATE",1,10), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') THEN TO_DATE(SUBSTR(s."BIRTH_DATE",1,10), 'YYYY-MM-DD') END AS birth, -- BIRTH_DATE 日期文本；异常日期需运行核验; 置信度:中
    NULL AS dwdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csd_s, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csd_x, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."IDCARD_NO" AS sfzh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS lxdz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."PERSON_MOBILE" AS lxdh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS yzbm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxr, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ylxm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dyid, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dymc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS pzh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."CARD_TYPE_NO" AS cardtype, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CREATED_AT" AS lrrq, -- CREATED_AT 语义对应; 置信度:高
    NULL AS zjrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."REGISTERED_OPERATOR_NO" AS czyh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS czrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."REGISTERED_AT" AS ghrq, -- REGISTERED_AT 语义对应; 置信度:高
    s."ENC_DEPT_NO" AS ksdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ENC_DEPT_NAME" AS ksmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."VISITED_DOC_NO" AS ysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."VISITED_DOC_NAME" AS ysmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS ghhx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."APPOINTMENT_ID" AS yyxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS cfzbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ghlb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS kmdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS kmmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS pzlx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jssjh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jsbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."VISITED_DOC_NO" AS ghysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."VISITED_DOC_NAME" AS ghysmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ENC_DEPT_NO" AS ghksdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ENC_DEPT_NAME" AS ghksmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."MED_INSUR_TYPE_NAME" AS ybsm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS pzlxsm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."ENC_DOC_EXPERTISE_NO" AS zjdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ENC_DOC_EXPERTISE_NAME" AS zjmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS sdbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sdysdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sdysxm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS scjzysdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS scjzsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."VISITED_DOC_NO" AS jzysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."VISITED_DOC_NAME" AS jzysmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    CASE WHEN REGEXP_LIKE(SUBSTR(s."VISITED_DATE",1,10), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') THEN TO_DATE(SUBSTR(s."VISITED_DATE",1,10), 'YYYY-MM-DD') END AS jzsj, -- VISITED_DATE 日期文本；异常日期需运行核验; 置信度:中
    s."INIT_VISIT_FLAG" AS fzbz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS jlzt, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzlgbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS memo, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."NOON_TYPE_NO" AS zqdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."NOON_TYPE_NAME" AS zqmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS ylxmmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dbzddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dbzdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS shbzh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."REG_CHANNEL_TYPE_CODE" AS lybz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."EMPI" AS emrxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS tsbzdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tsbzmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cfjzzt, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bmjb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yysjd, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jsyy, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS isnew, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(s."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 主表修改时间; 置信度:高
    s."CREATED_AT" AS timetempstr, -- 沿用主表创建时间；目标为 varbinary，运行前需验证转换; 置信度:低
    s."CREATED_AT" AS createtime, -- 主表创建时间; 置信度:高
    s."MODIFIED_AT" AS gxrq, -- 主表修改时间; 置信度:高
    'WIN60' AS sys_id, -- 用户约定系统常量; 置信度:高
    s."ID" AS lsnid, -- ID 语义对应; 置信度:高
    TO_CHAR(s."IS_DEL") AS isdelete, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS timetempstr_cdc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tran_id, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tran_begin_lsn -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
FROM WINDBA."OUTP_ENCOUNTER" s