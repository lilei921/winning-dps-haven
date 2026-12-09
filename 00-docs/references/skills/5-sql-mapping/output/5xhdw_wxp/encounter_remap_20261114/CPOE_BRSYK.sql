-- TARGET_TABLE: CPOE_BRSYK
-- 映射率：37.3%（已匹配 57/153，未匹配 96）
-- 主源表：WINDBA.INP_ENCOUNTER s；仅使用此主表，无关联
-- 更新时间使用主表 MODIFIED_AT；当前调度未配置增量边界参数
-- 数值键超出目标精度置空，不截断
SELECT
    CASE WHEN LENGTH(TO_CHAR(s."HOSPITAL_SOID")) <= 32 THEN TO_CHAR(s."HOSPITAL_SOID") END AS yljgdm, -- HOSPITAL_SOID 语义对应；超长置空; 置信度:中
    CASE WHEN s."EMPI" BETWEEN 0 AND 999999999 THEN s."EMPI" END AS emrxh, -- EMPI 语义对应；超出目标 DECIMAL(9) 置空; 置信度:中
    CASE WHEN s."ENCOUNTER_ID" BETWEEN 0 AND 999999999 THEN s."ENCOUNTER_ID" END AS syxh, -- ENCOUNTER_ID 语义对应；超出目标 DECIMAL(9) 置空; 置信度:中
    CASE WHEN s."PERSON_ID" BETWEEN 0 AND 999999999 THEN s."PERSON_ID" END AS patid, -- PERSON_ID 语义对应；超出目标 DECIMAL(9) 置空; 置信度:中
    CASE WHEN LENGTH(s."IMRN") <= 24 THEN s."IMRN" END AS blh, -- IMRN 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."OMRN") <= 24 THEN s."OMRN" END AS mzh, -- OMRN 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."PERSON_NAME") <= 64 THEN s."PERSON_NAME" END AS hzxm, -- PERSON_NAME 语义对应；超长置空; 置信度:中
    NULL AS py, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."IDCARD_NO") <= 20 THEN s."IDCARD_NO" END AS sfzh, -- IDCARD_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."GENDER_NO") <= 4 THEN s."GENDER_NO" END AS sex, -- GENDER_NO 语义对应；超长置空; 置信度:中
    CASE WHEN REGEXP_LIKE(s."AGE", '^[0-9]+$') AND TO_NUMBER(s."AGE") <= 2147483647 THEN TO_NUMBER(s."AGE") END AS brnl, -- 年龄文本转数值并检查范围; 置信度:中
    CASE WHEN LENGTH(s."AGE") <= 16 THEN s."AGE" END AS xsnl, -- AGE 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."BIRTH_DATE") <= 32 THEN s."BIRTH_DATE" END AS birth, -- BIRTH_DATE 语义对应；超长置空; 置信度:中
    CASE WHEN s."INP_STATUS_CODE" BETWEEN 0 AND 9999999999 THEN s."INP_STATUS_CODE" END AS brzt, -- INP_STATUS_CODE 语义对应；超出目标 INTEGER(10) 置空; 置信度:中
    NULL AS ycqbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."CURRENT_DEPT_NO") <= 32 THEN s."CURRENT_DEPT_NO" END AS ksdm, -- CURRENT_DEPT_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CURRENT_DEPT_NAME") <= 32 THEN s."CURRENT_DEPT_NAME" END AS ksmc, -- CURRENT_DEPT_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CURRENT_WARD_NO") <= 32 THEN s."CURRENT_WARD_NO" END AS bqdm, -- CURRENT_WARD_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CURRENT_WARD_NAME") <= 32 THEN s."CURRENT_WARD_NAME" END AS bqmc, -- CURRENT_WARD_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."INP_DOC_NO") <= 32 THEN s."INP_DOC_NO" END AS ysdm, -- INP_DOC_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."INP_DOC_NAME") <= 64 THEN s."INP_DOC_NAME" END AS ysxm, -- INP_DOC_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CURRENT_BED_NO") <= 32 THEN s."CURRENT_BED_NO" END AS cwdm, -- CURRENT_BED_NO 语义对应；超长置空; 置信度:中
    NULL AS hldm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hlmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ssdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ssmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS czyh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."CREATED_AT" AS lrrq, -- CREATED_AT 语义对应; 置信度:高
    s."ADM_AT" AS ryrq, -- ADM_AT 语义对应; 置信度:高
    NULL AS rqrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN REGEXP_LIKE(SUBSTR(s."DISCHARGED_FROM_HOSPITAL_DATE",1,10), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$') THEN TO_DATE(SUBSTR(s."DISCHARGED_FROM_HOSPITAL_DATE",1,10), 'YYYY-MM-DD') END AS cyrq, -- 出院日期文本；异常日期需运行核验; 置信度:中
    NULL AS cqrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wzjb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wzjbmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yjdx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yjbj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."ADM_PATH_NO") <= 2 THEN s."ADM_PATH_NO" END AS ryfs, -- ADM_PATH_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ADM_PATH_NAME") <= 32 THEN s."ADM_PATH_NAME" END AS ryfsmc, -- ADM_PATH_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DISCH_OUTCOME_NO") <= 2 THEN s."DISCH_OUTCOME_NO" END AS cyfs, -- DISCH_OUTCOME_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DISCH_OUTCOME_NAME") <= 32 THEN s."DISCH_OUTCOME_NAME" END AS cyfsmc, -- DISCH_OUTCOME_NAME 语义对应；超长置空; 置信度:中
    NULL AS gdxmrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jgbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yebz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."MED_INSUR_TYPE_NO") <= 32 THEN s."MED_INSUR_TYPE_NO" END AS ybdm, -- MED_INSUR_TYPE_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."MED_INSUR_TYPE_NAME") <= 64 THEN s."MED_INSUR_TYPE_NAME" END AS ybsm, -- MED_INSUR_TYPE_NAME 语义对应；超长置空; 置信度:中
    NULL AS pzlx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."PERSON_CATEGORY_NO") <= 2 THEN s."PERSON_CATEGORY_NO" END AS brlx, -- PERSON_CATEGORY_NO 语义对应；超长置空; 置信度:中
    NULL AS pzh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."CARD_NO") <= 32 THEN s."CARD_NO" END AS cardno, -- CARD_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CARD_TYPE_NO") <= 2 THEN s."CARD_TYPE_NO" END AS cardtype, -- CARD_TYPE_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."SOCIAL_SECURITY_NO") <= 32 THEN s."SOCIAL_SECURITY_NO" END AS sbkh, -- SOCIAL_SECURITY_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."HEALTH_CARD_NO") <= 32 THEN s."HEALTH_CARD_NO" END AS qtkh, -- HEALTH_CARD_NO 语义对应；超长置空; 置信度:中
    NULL AS dwbm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."CONTACT_NAME") <= 32 THEN s."CONTACT_NAME" END AS lxr, -- CONTACT_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CONTACT_RELATIONSHIP_NO") <= 32 THEN s."CONTACT_RELATIONSHIP_NO" END AS lxrgx, -- CONTACT_RELATIONSHIP_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CONTACT_PHONE") <= 16 THEN s."CONTACT_PHONE" END AS lxrdh, -- CONTACT_PHONE 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CONTACT_ADDR_DETAIL") <= 64 THEN s."CONTACT_ADDR_DETAIL" END AS lxrdz, -- CONTACT_ADDR_DETAIL 语义对应；超长置空; 置信度:中
    CASE WHEN s."INP_COUNT" BETWEEN 0 AND 9999999999 THEN s."INP_COUNT" END AS zycs, -- INP_COUNT 语义对应；超出目标 INTEGER(10) 置空; 置信度:中
    NULL AS zhye, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ybljje, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tcljje, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS centerid, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS memo, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyzddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cyzdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS opsdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS opsmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bagxbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qjcybz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS brnlsm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blgdbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS brnldw, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yexh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blgdsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gbbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzzdys, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hlzdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hlzmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ylzdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ylzmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS sfbrbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS islcljbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zdqrbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."MARITAL_STATUS_NO") <= 4 THEN s."MARITAL_STATUS_NO" END AS hyzk, -- MARITAL_STATUS_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."OCCUPATION_NO") <= 4 THEN s."OCCUPATION_NO" END AS zydm, -- OCCUPATION_NO 语义对应；超长置空; 置信度:中
    NULL AS csddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qxdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."NATION_NO") <= 4 THEN s."NATION_NO" END AS mzdm, -- NATION_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."NATIONALITY_NO") <= 4 THEN s."NATIONALITY_NO" END AS gjdm, -- NATIONALITY_NO 语义对应；超长置空; 置信度:中
    NULL AS jgssdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jgqxdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gzdw, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwdz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwdh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dwyb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkdh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hkyb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dqdz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gdbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ybjkid, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS gmxx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jynx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS brxz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cssj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS whcd, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dqdz_s, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dqdz_x, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dqdzdh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dqdzyb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxdw, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS lxyb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bscsz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zjxy, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."CHIEF_DOC_NO") <= 32 THEN s."CHIEF_DOC_NO" END AS zzysdm, -- CHIEF_DOC_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."CHIEF_DOC_NAME") <= 64 THEN s."CHIEF_DOC_NAME" END AS zzysxm, -- CHIEF_DOC_NAME 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DUTY_DOC_NO") <= 32 THEN s."DUTY_DOC_NO" END AS zrysdm, -- DUTY_DOC_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."DUTY_DOC_NAME") <= 64 THEN s."DUTY_DOC_NAME" END AS zrysxm, -- DUTY_DOC_NAME 语义对应；超长置空; 置信度:中
    NULL AS xxh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bmjb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS drgbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blno, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN LENGTH(s."ADM_DEPT_NO") <= 32 THEN s."ADM_DEPT_NO" END AS ryksdm, -- ADM_DEPT_NO 语义对应；超长置空; 置信度:中
    CASE WHEN LENGTH(s."ADM_WARD_NO") <= 32 THEN s."ADM_WARD_NO" END AS rybqdm, -- ADM_WARD_NO 语义对应；超长置空; 置信度:中
    NULL AS gdsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ygdsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzzdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cbzdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wtbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hzfxlb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    CASE WHEN s."HOSPITAL_SOID" BETWEEN 0 AND 9999999999 THEN s."HOSPITAL_SOID" END AS qyid, -- HOSPITAL_SOID 语义对应；超出目标 INTEGER(10) 置空; 置信度:中
    NULL AS qymc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS isca, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cfbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ybjszt, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS dbzzddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS scgdsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yhdnh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS tsbahm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS isnew, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    TO_CHAR(s."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 主表修改时间; 置信度:高
    s."CREATED_AT" AS timetempstr, -- 沿用主表创建时间；目标为 varbinary，运行前需验证转换; 置信度:低
    s."CREATED_AT" AS createtime, -- 主表创建时间; 置信度:高
    s."MODIFIED_AT" AS gxrq, -- 主表修改时间; 置信度:高
    'WIN60' AS sys_id, -- 用户约定系统常量; 置信度:高
    s."ID" AS lsnid, -- ID 语义对应; 置信度:高
    CASE WHEN LENGTH(TO_CHAR(s."IS_DEL")) <= 2 THEN TO_CHAR(s."IS_DEL") END AS isdelete, -- IS_DEL 语义对应；超长置空; 置信度:中
    NULL AS timetempstr_cdc -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
FROM WINDBA."INP_ENCOUNTER" s
