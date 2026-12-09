-- TARGET_TABLE: VW_MZCFK
-- 映射率：21.4%（已匹配 21/98，未匹配 77）
-- 来源粒度：处方头一行一 RECIPE_ID；明细一行一 CLI_ORDER_ITEM_ID
-- 关联：草药按 CLI_ORDER_ID；西成药明细按 RECIPE_ID；处方头 xh = 明细 cfxh
-- 核心：ghxh = OUTPATIENT_ENCOUNTER.ENCOUNTER_ID；patid = 该就诊的 PERSON_ID
-- 草药多处方共用同一医嘱时，明细无法可靠分配，暂不映射该组明细
SELECT
    TO_CHAR(r."HOSPITAL_SOID") AS yljgdm, -- 处方机构标识; 置信度:高
    TO_CHAR(r."RECIPE_ID") AS xh, -- 处方主键；供明细 cfxh 关联; 置信度:高
    NULL AS jssjh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS hjxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN r."SEQ_NO" BETWEEN -2147483648 AND 2147483647 THEN r."SEQ_NO" END AS cfxh, -- 处方排序号；超出目标 INTEGER 范围置空; 置信度:高
    NULL AS czyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    r."CREATED_AT" AS lrrq, -- 处方创建时间; 置信度:高
    TO_CHAR(e."PERSON_ID") AS patid, -- 门诊就诊关联的患者标识; 置信度:高
    CASE WHEN LENGTH(COALESCE(e."PATIENT_NAME", p."FULL_NAME")) <= 64 THEN COALESCE(e."PATIENT_NAME", p."FULL_NAME") END AS hzxm, -- 本次就诊患者姓名，患者主档姓名兜底；超长置空; 置信度:高
    NULL AS ybdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(p."PINYIN") <= 64 THEN p."PINYIN" END AS py, -- 患者姓名拼音码；超长置空; 置信度:中
    CASE WHEN LENGTH(p."WUBI") <= 64 THEN p."WUBI" END AS wb, -- 患者姓名五笔码；超长置空; 置信度:中
    CASE WHEN LENGTH(e."VISITED_DOCTOR_NO") <= 32 THEN e."VISITED_DOCTOR_NO" END AS ysdm, -- 就诊医生编码；可能与处方开立医生不同; 置信度:中
    CASE WHEN LENGTH(e."ENC_DEPT_NO") <= 32 THEN e."ENC_DEPT_NO" END AS ksdm, -- 本次就诊科室编码；可能与开立科室不同; 置信度:中
    NULL AS yfdm, -- 药房标识不等于药房代码，需字典关联; 置信度:未匹配
    NULL AS qrczyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrksdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS pyczyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS pyrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN ho."TOTAL_QUANTITY" BETWEEN 0 AND 32767 THEN ho."TOTAL_QUANTITY" END AS cfts, -- 中草药总剂数；西成药为空; 置信度:高
    NULL AS txh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS sfckdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS pyckdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fyckdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS jsbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS jlzt, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS cflx, -- 草药/西成药分类与旧版 smallint 枚举未建立转换规则; 置信度:未匹配
    CASE WHEN r."INFUSION_RECIPE_FLAG" IN (0, 1) THEN r."INFUSION_RECIPE_FLAG" END AS sycfbz, -- 西成药处方输液标志；草药为空; 置信度:高
    NULL AS tscfbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS pybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN e."ENCOUNTER_TIMES" BETWEEN 0 AND 999999999999 THEN e."ENCOUNTER_TIMES" END AS jcxh, -- 本患者门诊就诊次数；旧版就诊序号口径需复核; 置信度:中
    CASE WHEN LENGTH(COALESCE(ho."MEMO", co."CLINICAL_NOTES")) <= 128 THEN COALESCE(ho."MEMO", co."CLINICAL_NOTES") END AS memo, -- 草药备注或医嘱临床备注；超长置空; 置信度:中
    ROUND(r."RECIPE_AMOUNT", 4) AS zje, -- 处方金额，按目标四位小数; 置信度:高
    NULL AS zfyje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yhje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zfje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS srje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fph, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fpjxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tfbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tfje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fyckxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS sqdxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yflsh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ejygksdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ejygbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ksfyzd_xh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dpxsbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS pyqr, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zpwzbh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zpbh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fptfbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fptfje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS xzks_id, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ylxzbh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qy_id, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ydybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tmqrbz_yf, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tmhdbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    TO_CHAR(e."ENCOUNTER_ID") AS ghxh, -- 门诊就诊号；按用户确认口径; 置信度:高
    NULL AS wsbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS kddz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS kd_sj, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS kd_lxdh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS isnew, -- 来源无可靠字段或业务规则; 置信度:未匹配
    TO_CHAR(r."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 处方最后修改时间字符串; 置信度:高
    NULL AS timetempstr, -- 目标为 varbinary(8)，不能直接写入来源时间戳; 置信度:未匹配
    r."CREATED_AT" AS createtime, -- 处方创建时间; 置信度:高
    r."MODIFIED_AT" AS gxrq, -- 处方最后修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标志; 置信度:高
    NULL AS lsnid, -- 来源无可靠字段或业务规则; 置信度:未匹配
    TO_CHAR(CASE WHEN NVL(r."IS_DEL", 0) = 1 OR NVL(co."IS_DEL", 0) = 1 THEN 1 ELSE 0 END) AS isdelete, -- 处方或关联医嘱逻辑删除; 置信度:高
    NULL AS timetempstr_cdc, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS wsts, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS cftszddm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS cftszdmc, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yscfbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yxpybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qdbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qdrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS cywsms, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yxtybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tfsdbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS lybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS cyyfts, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS lyczyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS lyrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS xdfxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dyxdf_idm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yqdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zcydjbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tjbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS jyczyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ybtscf, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dycs, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qdlsh -- 来源无可靠字段或业务规则; 置信度:未匹配
FROM (
    SELECT hr."RECIPE_ID", hr."HOSPITAL_SOID", hr."CLI_ORDER_ID", hr."ENCOUNTER_ID",
           hr."SEQ_NO", hr."RECIPE_AMOUNT", CAST(NULL AS NUMBER(1)) AS "INFUSION_RECIPE_FLAG",
           hr."IS_DEL", hr."CREATED_AT", hr."MODIFIED_AT"
    FROM WINDBA."HERB_RECIPE" hr
    UNION ALL
    SELECT dr."RECIPE_ID", dr."HOSPITAL_SOID", anchor."CLI_ORDER_ID", dr."ENCOUNTER_ID",
           dr."SEQ_NO", dr."RECIPE_AMOUNT", dr."INFUSION_RECIPE_FLAG",
           dr."IS_DEL", dr."CREATED_AT", dr."MODIFIED_AT"
    FROM WINDBA."DRUG_RECIPE" dr
    LEFT JOIN WINDBA."CLINICAL_ORDER_ITEM" anchor
      ON anchor."CLI_ORDER_ITEM_ID" = dr."CLI_ORDER_ITEM_ID"
) r
JOIN WINDBA."OUTPATIENT_ENCOUNTER" e ON e."ENCOUNTER_ID" = r."ENCOUNTER_ID"
LEFT JOIN WINDBA."PERSON" p ON p."PERSON_ID" = e."PERSON_ID"
LEFT JOIN WINDBA."CLINICAL_ORDER" co ON co."CLI_ORDER_ID" = r."CLI_ORDER_ID"
LEFT JOIN WINDBA."HERB_ORDER" ho ON ho."CLI_ORDER_ID" = r."CLI_ORDER_ID";
