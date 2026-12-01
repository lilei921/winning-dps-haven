-- TARGET_TABLE: CPOE_BRSYK
-- 映射率：37.3%（已匹配 57/153，未匹配 96）
-- 主源表：WINDBA.INP_ENCOUNTER s；仅使用此主表，无关联
-- 更新时间使用主表 MODIFIED_AT；当前调度未配置增量边界参数
-- 已按要求直接使用源字段；目标长度和数值精度待运行验证
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."EMPI" AS emrxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ENCOUNTER_ID" AS syxh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."PERSON_ID" AS patid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."IMRN" AS blh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OMRN" AS mzh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."PERSON_NAME" AS hzxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS py, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."IDCARD_NO" AS sfzh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."GENDER_NO" AS sex, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    CASE WHEN REGEXP_LIKE(s."AGE", '^[0-9]+$') AND TO_NUMBER(s."AGE") <= 2147483647 THEN TO_NUMBER(s."AGE") END AS brnl, -- 年龄文本转数值并检查范围; 置信度:中
    s."AGE" AS xsnl, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."BIRTH_DATE" AS birth, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INP_STATUS_CODE" AS brzt, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS ycqbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."CURRENT_DEPT_NO" AS ksdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CURRENT_DEPT_NAME" AS ksmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CURRENT_WARD_NO" AS bqdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CURRENT_WARD_NAME" AS bqmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INP_DOC_NO" AS ysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INP_DOC_NAME" AS ysxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CURRENT_BED_NO" AS cwdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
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
    s."ADM_PATH_NO" AS ryfs, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ADM_PATH_NAME" AS ryfsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DISCH_OUTCOME_NO" AS cyfs, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DISCH_OUTCOME_NAME" AS cyfsmc, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS gdxmrq, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS jgbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS yebz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."MED_INSUR_TYPE_NO" AS ybdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."MED_INSUR_TYPE_NAME" AS ybsm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS pzlx, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."PERSON_CATEGORY_NO" AS brlx, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS pzh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."CARD_NO" AS cardno, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CARD_TYPE_NO" AS cardtype, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."SOCIAL_SECURITY_NO" AS sbkh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."HEALTH_CARD_NO" AS qtkh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS dwbm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS zhbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."CONTACT_NAME" AS lxr, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CONTACT_RELATIONSHIP_NO" AS lxrgx, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CONTACT_PHONE" AS lxrdh, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CONTACT_ADDR_DETAIL" AS lxrdz, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."INP_COUNT" AS zycs, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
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
    s."MARITAL_STATUS_NO" AS hyzk, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."OCCUPATION_NO" AS zydm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS csddm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS qxdm, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."NATION_NO" AS mzdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."NATIONALITY_NO" AS gjdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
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
    s."CHIEF_DOC_NO" AS zzysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."CHIEF_DOC_NAME" AS zzysxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DUTY_DOC_NO" AS zrysdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."DUTY_DOC_NAME" AS zrysxm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS xxh, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS bmjb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS drgbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS blno, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."ADM_DEPT_NO" AS ryksdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    s."ADM_WARD_NO" AS rybqdm, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS gdsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS ygdsj, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS mzzdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS cbzdmc, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS wtbz, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    NULL AS hzfxlb, -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
    s."HOSPITAL_SOID" AS qyid, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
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
    TO_CHAR(s."IS_DEL") AS isdelete, -- 来源字段直接赋值；目标长度和数值精度待运行验证；置信度:中
    NULL AS timetempstr_cdc -- 主表无可靠字段或缺少转换口径; 置信度:未匹配
FROM WINDBA."INP_ENCOUNTER" s