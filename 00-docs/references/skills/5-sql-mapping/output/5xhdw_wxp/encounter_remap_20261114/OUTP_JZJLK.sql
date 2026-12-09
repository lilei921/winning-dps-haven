-- TARGET_TABLE: OUTP_JZJLK
-- 映射率：46.2%（已匹配 43/93，未匹配 50）
-- 主源表：WINDBA.OUTP_ENCOUNTER s；仅使用此主表，无关联
-- 更新时间使用主表 MODIFIED_AT；当前调度未配置增量边界参数
-- 数值键超出目标精度置空，不截断
SELECT
    CASE WHEN LENGTH(TO_CHAR(s."HOSPITAL_SOID")) <= 32 THEN TO_CHAR(s."HOSPITAL_SOID") END AS yljgdm, -- HOSPITAL_SOID 语义对应；超长置空; 置信度:中
    CASE WHEN s."ID" BETWEEN 0 AND 999999999999 THEN s."ID" END AS xh, -- ID 语义对应；超出目标 NUMERIC(12) 置空; 置信度:中
    CASE WHEN s."ENCOUNTER_ID" BETWEEN 0 AND 999999999999 THEN s."ENCOUNTER_ID" END AS ghxh, -- ENCOUNTER_ID 语义对应；超出目标 NUMERIC(12) 置空; 置信度:中
    CASE WHEN s."PERSON_ID" BETWEEN 0 AND 999999999999 THEN s."PERSON_ID" END AS patid, -- PERSON_ID 语义对应；超出目标 NUMERIC(12) 置空; 置信度:中
    CASE WHEN LENGTH(s."OMRN") <= 24 THEN s."OMRN" END AS blh, -- OMRN 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."MED_INSUR_TYPE_NO") <= 32 THEN s."MED_INSUR_TYPE_NO" END AS ybdm, -- MED_INSUR_TYPE_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CARD_NO") <= 32 THEN s."CARD_NO" END AS cardno, -- CARD_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."PERSON_NAME") <= 64 THEN s."PERSON_NAME" END AS hzxm, -- PERSON_NAME 语义对应；超长置空; 置信度:中
    NULL AS py, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."GENDER_NO") <= 4 THEN s."GENDER_NO" END AS sex, -- GENDER_NO 语义对应；超长置空; 置信度:中
    CASE WHEN REGEXP_LIKE(SUBSTR(s."BIRTH_DATE",1,10), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') THEN TO_DATE(SUBSTR(s."BIRTH_DATE",1,10), 'YYYY-MM-DD') END AS birth, -- BIRTH_DATE 日期文本；异常日期需运行核验; 置信度:中
    NULL AS dwdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csd_s, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS csd_x, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."IDCARD_NO") <= 64 THEN s."IDCARD_NO" END AS sfzh, -- IDCARD_NO 语义对应；超长置空; 置信度:中
    NULL AS lxdz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."PERSON_MOBILE") <= 16 THEN s."PERSON_MOBILE" END AS lxdh, -- PERSON_MOBILE 语义对应；超长置空; 置信度:中
    NULL AS yzbm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxr, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ylxm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dyid, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dymc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS pzh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."CARD_TYPE_NO") <= 2 THEN s."CARD_TYPE_NO" END AS cardtype, -- CARD_TYPE_NO 语义对应；超长置空; 置信度:中
    s."CREATED_AT" AS lrrq, -- CREATED_AT 语义对应; 置信度:高
    NULL AS zjrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."REGISTERED_OPERATOR_NO") <= 32 THEN s."REGISTERED_OPERATOR_NO" END AS czyh, -- REGISTERED_OPERATOR_NO 语义对应；超长置空; 置信度:中
    NULL AS czrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."REGISTERED_AT" AS ghrq, -- REGISTERED_AT 语义对应; 置信度:高
    CASE WHEN LENGTH(s."ENC_DEPT_NO") <= 12 THEN s."ENC_DEPT_NO" END AS ksdm, -- ENC_DEPT_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ENC_DEPT_NAME") <= 32 THEN s."ENC_DEPT_NAME" END AS ksmc, -- ENC_DEPT_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."VISITED_DOC_NO") <= 12 THEN s."VISITED_DOC_NO" END AS ysdm, -- VISITED_DOC_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."VISITED_DOC_NAME") <= 32 THEN s."VISITED_DOC_NAME" END AS ysmc, -- VISITED_DOC_NAME 语义对应；超长置空; 置信度:中
    NULL AS ghhx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN s."APPOINTMENT_ID" BETWEEN 0 AND 999999999999 THEN s."APPOINTMENT_ID" END AS yyxh, -- APPOINTMENT_ID 语义对应；超出目标 DECIMAL(12) 置空; 置信度:中
    NULL AS cfzbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ghlb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS kmdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS kmmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS pzlx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jssjh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jsbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."VISITED_DOC_NO") <= 12 THEN s."VISITED_DOC_NO" END AS ghysdm, -- VISITED_DOC_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."VISITED_DOC_NAME") <= 32 THEN s."VISITED_DOC_NAME" END AS ghysmc, -- VISITED_DOC_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ENC_DEPT_NO") <= 12 THEN s."ENC_DEPT_NO" END AS ghksdm, -- ENC_DEPT_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ENC_DEPT_NAME") <= 32 THEN s."ENC_DEPT_NAME" END AS ghksmc, -- ENC_DEPT_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."MED_INSUR_TYPE_NAME") <= 64 THEN s."MED_INSUR_TYPE_NAME" END AS ybsm, -- MED_INSUR_TYPE_NAME 语义对应；超长置空; 置信度:中
    NULL AS pzlxsm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jzbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."ENC_DOC_EXPERTISE_NO") <= 12 THEN s."ENC_DOC_EXPERTISE_NO" END AS zjdm, -- ENC_DOC_EXPERTISE_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ENC_DOC_EXPERTISE_NAME") <= 32 THEN s."ENC_DOC_EXPERTISE_NAME" END AS zjmc, -- ENC_DOC_EXPERTISE_NAME 语义对应；超长置空; 置信度:中
    NULL AS sdbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sdysdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sdysxm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS scjzysdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS scjzsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."VISITED_DOC_NO") <= 12 THEN s."VISITED_DOC_NO" END AS jzysdm, -- VISITED_DOC_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."VISITED_DOC_NAME") <= 32 THEN s."VISITED_DOC_NAME" END AS jzysmc, -- VISITED_DOC_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN REGEXP_LIKE(SUBSTR(s."VISITED_DATE",1,10), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') THEN TO_DATE(SUBSTR(s."VISITED_DATE",1,10), 'YYYY-MM-DD') END AS jzsj, -- VISITED_DATE 日期文本；异常日期需运行核验; 置信度:中
    CASE WHEN s."INIT_VISIT_FLAG" BETWEEN 0 AND 9999999999 THEN s."INIT_VISIT_FLAG" END AS fzbz, -- INIT_VISIT_FLAG 语义对应；超出目标 INTEGER(10) 置空; 置信度:中
    NULL AS jlzt, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzlgbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS memo, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."NOON_TYPE_NO") <= 12 THEN s."NOON_TYPE_NO" END AS zqdm, -- NOON_TYPE_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."NOON_TYPE_NAME") <= 32 THEN s."NOON_TYPE_NAME" END AS zqmc, -- NOON_TYPE_NAME 语义对应；超长置空; 置信度:中
    NULL AS ylxmmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dbzddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dbzdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS shbzh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN s."REG_CHANNEL_TYPE_CODE" BETWEEN 0 AND 9999999999 THEN s."REG_CHANNEL_TYPE_CODE" END AS lybz, -- REG_CHANNEL_TYPE_CODE 语义对应；超出目标 INTEGER(10) 置空; 置信度:中
    CASE WHEN s."EMPI" BETWEEN 0 AND 999999999999 THEN s."EMPI" END AS emrxh, -- EMPI 语义对应；超出目标 DECIMAL(12) 置空; 置信度:中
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
    CASE WHEN LENGTH(TO_CHAR(s."IS_DEL")) <= 8 THEN TO_CHAR(s."IS_DEL") END AS isdelete, -- IS_DEL 语义对应；超长置空; 置信度:中
    NULL AS timetempstr_cdc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tran_id, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tran_begin_lsn -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
FROM WINDBA."OUTP_ENCOUNTER" s
