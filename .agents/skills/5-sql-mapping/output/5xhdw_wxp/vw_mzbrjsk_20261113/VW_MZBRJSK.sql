-- VW_MZBRJSK (门诊病人结算)
-- 映射率：26.0%（已匹配 26/100，未匹配 74）
-- 主源表：WINDBA.SETTLEMENT；粒度：一行一结算单
-- 关联：PERSON 按 PERSON_ID；INVOICE 按 INVOICE_ID，均为主键关联
-- 就诊关联：仅在 SETTLEMENT_ENCOUNTER 唯一指向一个 ENCOUNTER_ID 时取值，避免重复结算行
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 结算单医院标识; 置信度:高
    NULL AS sjh, -- 结算单流水号不等于收据号，未发现独立收据号; 置信度:未匹配
    TO_CHAR(s."PERSON_ID") AS patid, -- 结算单患者标识; 置信度:高
    NULL AS ghsjh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    e."ENC_REG_SEQ_NO" AS ghxh, -- 门诊就诊登记流水号；挂号序号口径需复核; 置信度:中
    TO_CHAR(v."INVOICE_NO") AS fph, -- 结算单关联票据号; 置信度:高
    NULL AS fpjxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(COALESCE(s."PAYMENT_SETTLED_EMPLOYEE_NO", s."CREATE_EMPLOYEE_NO")) <= 16 THEN COALESCE(s."PAYMENT_SETTLED_EMPLOYEE_NO", s."CREATE_EMPLOYEE_NO") END AS czyh, -- 支付结算人员编码，创建人员编码兜底；超出目标长度 16 时置空，待人工核对; 置信度:中
    s."SETTLED_AT" AS sfrq, -- 结算日期时间; 置信度:高
    CASE WHEN LENGTH(s."CREATED_DEPT_NO") <= 32 THEN s."CREATED_DEPT_NO" END AS sfksdm, -- 结算单创建科室编码；收费科室口径需复核；超出目标长度 32 时置空，待人工核对; 置信度:中
    CASE WHEN LENGTH(e."ENC_DEPT_NO") <= 32 THEN e."ENC_DEPT_NO" END AS ksdm, -- 就诊科室编码；超出目标长度 32 时置空，待人工核对; 置信度:中
    CASE WHEN LENGTH(p."FULL_NAME") <= 64 THEN p."FULL_NAME" END AS hzxm, -- 患者主档姓名；超出目标长度 64 时置空，待人工核对; 置信度:中
    CASE WHEN LENGTH(p."OMRN") <= 24 THEN p."OMRN" END AS blh, -- 门诊号；与原病历号口径需复核；超出目标长度 24 时置空，待人工核对; 置信度:中
    NULL AS ybdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS pzh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(p."IDCARD_NO") <= 20 THEN p."IDCARD_NO" END AS sfzh, -- 患者主档身份证号；超出目标长度 20 时置空，待人工核对; 置信度:中
    NULL AS ylxm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zddm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dnzhye, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS lnzhye, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dwbm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS brlx, -- 来源无可靠字段或业务规则; 置信度:未匹配
    ROUND(s."SETTLEMENT_RETAIL_AMOUNT", 4) AS zje, -- 结算单零售总金额；按目标精度保留 4 位小数; 置信度:高
    NULL AS zfyje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    ROUND(s."SETTLEMENT_DISCOUNT_AMOUNT", 4) AS yhje, -- 结算单优惠金额；按目标精度保留 4 位小数; 置信度:高
    NULL AS deje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    ROUND(s."SETTLEMENT_SELF_PAYING_AMOUNT", 4) AS zfje, -- 结算单自负金额；按目标精度保留 4 位小数; 置信度:高
    NULL AS zpje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zph, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS xjje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    ROUND(s."SETTLEMENT_ROUNDING_AMOUNT", 4) AS srje, -- 结算单舍入金额；按目标精度保留 4 位小数; 置信度:高
    NULL AS qkbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qkje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zxlsh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(s."SETTLEMENT_SEQ_NO") <= 36 THEN s."SETTLEMENT_SEQ_NO" END AS jslsh, -- 结算单流水号；超出目标长度 36 时置空，待人工核对; 置信度:中
    NULL AS ybjszt, -- 来源医保状态值集与目标 smallint 枚举未建立转换关系; 置信度:未匹配
    NULL AS zhbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tsjh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS jlzt, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(s."IDENTITY_NO") <= 32 THEN s."IDENTITY_NO" END AS cardno, -- 当次结算读取的身份标识号码；不一定是卡号；超出目标长度 32 时置空，待人工核对; 置信度:中
    NULL AS cardtype, -- 来源身份标识类型值集与目标两字符编码未建立转换关系; 置信度:未匹配
    NULL AS ghsfbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS mjzbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN ABS(se."ENCOUNTER_SEQ_NO") < 1000000000000 THEN se."ENCOUNTER_SEQ_NO" END AS jcxh, -- 单就诊结算的就诊序号；超出目标数值范围时置空，待人工核对; 置信度:中
    CASE WHEN LENGTH(s."MEMO") <= 128 THEN s."MEMO" END AS memo, -- 结算备注；超出目标长度 128 时置空，待人工核对; 置信度:中
    NULL AS tcljje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zytcljje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ylkje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ylkysje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ylksqxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ylkzxlsh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(p."MED_CARD_NO") <= 32 THEN p."MED_CARD_NO" END AS ylcardno, -- 患者主档医保卡号；超出目标长度 32 时置空，待人工核对; 置信度:中
    NULL AS qfbsje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS flzfje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tjbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrczyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tcljbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS centerid, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tsghyhje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tszlyhje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yflsh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tsyhje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS spzlx, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbtsbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbfwwje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS bdyhkje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS bdyhklsh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ffpbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS zlje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tjmfbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS jmje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tfbdyhslbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yzje, -- 需明确应收金额与零售金额的业务口径; 置信度:未匹配
    NULL AS lcyhje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS khyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    s."CREATED_AT" AS lrrq, -- 结算单创建时间; 置信度:高
    NULL AS syldyhje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS syldyhbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS hzdybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dfbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dfqsjh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yhdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fpdybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fpdyrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fpdyczyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS isnew, -- 来源无可靠字段或业务规则; 置信度:未匹配
    TO_CHAR(s."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 结算单更新时间字符串; 置信度:高
    NULL AS timetempstr, -- 目标为 varbinary(8)，不能写入来源时间戳; 置信度:未匹配
    s."CREATED_AT" AS createtime, -- 结算单创建时间; 置信度:高
    s."MODIFIED_AT" AS gxrq, -- 结算单更新时间; 置信度:高
    'WIN60' AS sys_id, -- 约定的系统标志; 置信度:高
    NULL AS lsnid, -- 来源无可靠字段或业务规则; 置信度:未匹配
    TO_CHAR(s."IS_DEL") AS isdelete, -- 结算单逻辑删除标志; 置信度:高
    NULL AS timetempstr_cdc, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yllb, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yydm -- 来源无可靠字段或业务规则; 置信度:未匹配
FROM WINDBA."SETTLEMENT" s
LEFT JOIN WINDBA."PERSON" p ON p."PERSON_ID" = s."PERSON_ID"
LEFT JOIN WINDBA."INVOICE" v ON v."INVOICE_ID" = s."INVOICE_ID"
LEFT JOIN (
    SELECT "SETTLEMENT_ID", "HOSPITAL_SOID",
           MAX("ENCOUNTER_ID") AS "ENCOUNTER_ID",
           MAX("ENCOUNTER_SEQ_NO") AS "ENCOUNTER_SEQ_NO"
    FROM WINDBA."SETTLEMENT_ENCOUNTER"
    WHERE "IS_DEL" = 0
    GROUP BY "SETTLEMENT_ID", "HOSPITAL_SOID"
    HAVING COUNT(DISTINCT "ENCOUNTER_ID") = 1
) se ON se."SETTLEMENT_ID" = s."SETTLEMENT_ID"
    AND se."HOSPITAL_SOID" = s."HOSPITAL_SOID"
LEFT JOIN WINDBA."OUTPATIENT_ENCOUNTER" e ON e."ENCOUNTER_ID" = se."ENCOUNTER_ID";
