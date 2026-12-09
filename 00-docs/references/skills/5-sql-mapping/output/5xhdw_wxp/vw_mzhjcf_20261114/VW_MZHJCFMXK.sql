-- TARGET_TABLE: VW_MZHJCFMXK
-- 映射率：24/84 = 28.6%
-- 与 VW_MZCFK/VW_MZCFMXK 沿用相同处方主表及医嘱、药品、就诊来源表
-- 处方头一行一 RECIPE_ID；明细一行一 CLI_ORDER_ITEM_ID；明细 cfxh = 处方头 xh
-- ghxh = OUTPATIENT_ENCOUNTER.ENCOUNTER_ID；patid = 同一次就诊的 PERSON_ID
-- 草药多处方共用医嘱时不重复分配明细；未知外部代码与枚举保留 NULL
SELECT
    TO_CHAR(li."HOSPITAL_SOID") AS yljgdm, -- 处方明细机构标识; 置信度:高
    TO_CHAR(ci."CLI_ORDER_ITEM_ID") AS xh, -- 医嘱项主键；一行一处方项; 置信度:高
    TO_CHAR(li."RECIPE_ID") AS cfxh, -- 处方主键；关联处方头 xh; 置信度:高
    CASE WHEN med."MEDICINE_ID" BETWEEN 0 AND 999999999 THEN med."MEDICINE_ID" END AS cd_idm, -- 药品标识，超出目标 numeric(9) 时置空; 置信度:中
    NULL AS gg_idm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS dxmdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN LENGTH(COALESCE(med."MEDICINE_PRIMARY_NO", TO_CHAR(med."MEDICINE_CODE"), ci."CS_NO")) <= 64 THEN COALESCE(med."MEDICINE_PRIMARY_NO", TO_CHAR(med."MEDICINE_CODE"), ci."CS_NO") END AS ypdm, -- 药品主编码优先，药品代码及临床服务编码兜底; 置信度:中
    TO_CHAR(med."RETAIL_PACK_UNIT_CODE") AS ypdw, -- 零售价包装单位值集 ID；目标单位编码口径需复核; 置信度:中
    CASE WHEN ABS(med."RETAIL_PACK_CONV_FACTOR") < 100000000 THEN ROUND(med."RETAIL_PACK_CONV_FACTOR", 4) END AS ypxs, -- 零售包装换算系数，按目标 numeric(12,4) 限幅; 置信度:中
    CASE WHEN ABS(COALESCE(di."PRESCRIBED_UNIT_CONV_FACTOR", hi."PRESCRIBED_UNIT_CONV_FACTOR")) < 100000000 THEN ROUND(COALESCE(di."PRESCRIBED_UNIT_CONV_FACTOR", hi."PRESCRIBED_UNIT_CONV_FACTOR"), 4) END AS ykxs, -- 开立单位换算系数，按目标 numeric(12,4) 限幅; 置信度:中
    NULL AS ypfj, -- 来源未发现可靠药品进价; 置信度:未匹配
    NULL AS ylsj, -- 医嘱参考价不等于药品零售价; 置信度:未匹配
    NULL AS ypyf, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS pcdm, -- WXP 频次值集 ID 不是目标两字符频次代码; 置信度:未匹配
    CASE WHEN ABS(ROUND(COALESCE(di."DOSE", hi."DOSE", ci."DOSE"), 3)) < 100000000000 THEN ROUND(COALESCE(di."DOSE", hi."DOSE", ci."DOSE"), 3) END AS ypjl, -- 处方项或医嘱项剂量，按目标 numeric(14,3) 限幅; 置信度:高
    TO_CHAR(COALESCE(di."DOSE_UNIT_CODE", hi."DOSE_UNIT_CODE", ci."DOSE_UNIT_CODE")) AS jldw, -- 剂量单位值集 ID；目标外部单位编码口径待复核; 置信度:中
    NULL AS dwlb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN COALESCE(do1."DAYS_OF_USE", ho."DAYS_OF_USE", co."DAYS_OF_USE") BETWEEN 0 AND 32767 THEN COALESCE(do1."DAYS_OF_USE", ho."DAYS_OF_USE", co."DAYS_OF_USE") END AS ts, -- 草药/西成药医嘱实际用药天数；临床医嘱兜底; 置信度:高
    CASE WHEN ABS(ROUND(ci."PRESCRIBED_QTY", 2)) < 100000000 THEN ROUND(ci."PRESCRIBED_QTY", 2) END AS ypsl, -- 医嘱项开立数量；按目标两位小数和范围; 置信度:高
    CASE WHEN ho."TOTAL_QUANTITY" BETWEEN 0 AND 32767 THEN ho."TOTAL_QUANTITY" END AS cfts, -- 中草药总剂数；西成药为空; 置信度:高
    CASE WHEN LENGTH(ci."ADVICE") <= 256 THEN ci."ADVICE" END AS memo, -- 医嘱项嘱托，超长置空; 置信度:中
    NULL AS shbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS mzdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yhdj, -- 来源未发现可靠优惠单价; 置信度:未匹配
    CASE WHEN LENGTH(ci."CS_NO") <= 64 THEN ci."CS_NO" END AS lcxmdm, -- 临床服务编码；超长置空; 置信度:高
    NULL AS yylsj, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS clbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN LENGTH(COALESCE(di."MEDICINE_NAME", hi."MEDICINE_NAME", med."MED_GOODS_NAME", csd."DRUG_CHEMICAL_NAME", ci."CS_NAME")) <= 256 THEN COALESCE(di."MEDICINE_NAME", hi."MEDICINE_NAME", med."MED_GOODS_NAME", csd."DRUG_CHEMICAL_NAME", ci."CS_NAME") END AS ypmc, -- 医嘱药名、商品名、药品服务名和临床服务名依次兜底；超长置空; 置信度:高
    NULL AS sqdsjxm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqdxmbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ybspbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS fzxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS psbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS bglx, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS bgdh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS bgzt, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS txzt, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ldclbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ldcfxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ldmxxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ybjzbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS mzypzyk, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ekbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN ci."URGENT_FLAG" IN (1, 98175) THEN 1 WHEN ci."URGENT_FLAG" IN (0, 2, 98176) THEN 0 END AS jjbz, -- 医嘱项加急标志；WXP 98175=是、98176=否; 置信度:高
    NULL AS zfdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN ho."DAY_QUANTITY" BETWEEN 0 AND 32767 THEN ho."DAY_QUANTITY" END AS ryjs, -- 草药每日剂数，西药处方为空; 置信度:高
    NULL AS zdfq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS bbzl, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqdjjbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sbid, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lcsbid, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS tzyy, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS tfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfypsl, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN di."SELF_PROVIDED_FLAG" IN (1, 98175) THEN 1 WHEN di."SELF_PROVIDED_FLAG" IN (0, 2, 98176) THEN 0 END AS zbybz, -- 西药医嘱项自备药标志；草药为空; 置信度:高
    NULL AS yjqrbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yqrsl, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zldwlb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cxsl, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqdgroupno, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ssbfybz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yyyxrq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yywyxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yyzt, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS qdbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS wzdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS wzpcxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ctxm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS wzkfdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS tm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sjczysdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sjzlfabdxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS xdfmxxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS isnew, -- 目标新增记录标志不能用患者初诊标志代替; 置信度:未匹配
    TO_CHAR(ci."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 医嘱项最后修改时间字符串; 置信度:高
    NULL AS timetempstr, -- 目标是 varbinary(8)，不得写入来源时间戳; 置信度:未匹配
    ci."CREATED_AT" AS createtime, -- 医嘱项创建时间; 置信度:高
    ci."MODIFIED_AT" AS gxrq, -- 医嘱项最后修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标志; 置信度:高
    NULL AS lsnid, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    TO_CHAR(CASE WHEN NVL(li."RECIPE_IS_DEL", 0) = 1 OR NVL(co."IS_DEL", 0) = 1 OR NVL(ci."IS_DEL", 0) = 1 OR NVL(di."IS_DEL", 0) = 1 OR NVL(hi."IS_DEL", 0) = 1 THEN 1 ELSE 0 END) AS isdelete, -- 处方、医嘱或医嘱项逻辑删除; 置信度:高
    NULL AS timetempstr_cdc, -- 目标是 varbinary(10)，没有已核实的 CDC 二进制来源; 置信度:未匹配
    NULL AS v5xh -- 来源无可靠字段或业务转换规则; 置信度:未匹配
FROM (
    SELECT 'H' AS "RECIPE_KIND", hr."RECIPE_ID", hr."ENCOUNTER_ID",
           ci0."CLI_ORDER_ID", ci0."CLI_ORDER_ITEM_ID", hr."HOSPITAL_SOID",
           hr."IS_DEL" AS "RECIPE_IS_DEL"
    FROM WINDBA."HERB_RECIPE" hr
    JOIN (
        SELECT "CLI_ORDER_ID" FROM WINDBA."HERB_RECIPE"
        GROUP BY "CLI_ORDER_ID" HAVING COUNT(DISTINCT "RECIPE_ID") = 1
    ) unique_herb ON unique_herb."CLI_ORDER_ID" = hr."CLI_ORDER_ID"
    JOIN WINDBA."CLINICAL_ORDER_ITEM" ci0 ON ci0."CLI_ORDER_ID" = hr."CLI_ORDER_ID"
    JOIN WINDBA."HERB_ORDER_ITEM" hi0 ON hi0."CLI_ORDER_ITEM_ID" = ci0."CLI_ORDER_ITEM_ID"
    UNION ALL
    SELECT 'D', dr."RECIPE_ID", dr."ENCOUNTER_ID", ci0."CLI_ORDER_ID",
           ci0."CLI_ORDER_ITEM_ID", dr."HOSPITAL_SOID", dr."IS_DEL"
    FROM WINDBA."DRUG_ORDER_ITEM" di0
    JOIN WINDBA."DRUG_RECIPE" dr ON dr."RECIPE_ID" = di0."RECIPE_ID"
    JOIN WINDBA."CLINICAL_ORDER_ITEM" ci0 ON ci0."CLI_ORDER_ITEM_ID" = di0."CLI_ORDER_ITEM_ID"
) li
JOIN WINDBA."CLINICAL_ORDER_ITEM" ci ON ci."CLI_ORDER_ITEM_ID" = li."CLI_ORDER_ITEM_ID"
JOIN WINDBA."CLINICAL_ORDER" co ON co."CLI_ORDER_ID" = li."CLI_ORDER_ID"
    AND co."ENCOUNTER_ID" = li."ENCOUNTER_ID"
JOIN WINDBA."OUTPATIENT_ENCOUNTER" e ON e."ENCOUNTER_ID" = li."ENCOUNTER_ID"
LEFT JOIN WINDBA."HERB_ORDER_ITEM" hi ON li."RECIPE_KIND" = 'H'
    AND hi."CLI_ORDER_ITEM_ID" = ci."CLI_ORDER_ITEM_ID"
LEFT JOIN WINDBA."DRUG_ORDER_ITEM" di ON li."RECIPE_KIND" = 'D'
    AND di."CLI_ORDER_ITEM_ID" = ci."CLI_ORDER_ITEM_ID"
LEFT JOIN WINDBA."HERB_ORDER" ho ON li."RECIPE_KIND" = 'H'
    AND ho."CLI_ORDER_ID" = co."CLI_ORDER_ID"
LEFT JOIN WINDBA."DRUG_ORDER" do1 ON li."RECIPE_KIND" = 'D'
    AND do1."CLI_ORDER_ID" = co."CLI_ORDER_ID"
LEFT JOIN WINDBA."MEDICINE" med ON med."MEDICINE_ID" = COALESCE(di."MEDICINE_ID", hi."MEDICINE_ID")
LEFT JOIN WINDBA."CLINICAL_SERVICE_DRUG" csd ON li."RECIPE_KIND" = 'D'
    AND csd."CS_ID" = med."CS_ID";
