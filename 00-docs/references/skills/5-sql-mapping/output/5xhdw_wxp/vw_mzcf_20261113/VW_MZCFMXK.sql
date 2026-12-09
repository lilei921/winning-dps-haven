-- TARGET_TABLE: VW_MZCFMXK
-- 映射率：32.0%（已匹配 24/75，未匹配 51）
-- 来源粒度：处方头一行一 RECIPE_ID；明细一行一 CLI_ORDER_ITEM_ID
-- 关联：草药按 CLI_ORDER_ID；西成药明细按 RECIPE_ID；处方头 xh = 明细 cfxh
-- 核心：ghxh = OUTPATIENT_ENCOUNTER.ENCOUNTER_ID；patid = 该就诊的 PERSON_ID
-- 草药多处方共用同一医嘱时，明细无法可靠分配，暂不映射该组明细
SELECT
    TO_CHAR(li."HOSPITAL_SOID") AS yljgdm, -- 处方明细机构标识; 置信度:高
    TO_CHAR(ci."CLI_ORDER_ITEM_ID") AS xh, -- 医嘱项主键；一行一处方项; 置信度:高
    TO_CHAR(li."RECIPE_ID") AS cfxh, -- 处方主键；关联处方头 xh; 置信度:高
    NULL AS cd_idm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gg_idm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS dxmdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(COALESCE(di."MEDICINE_NAME", hi."MEDICINE_NAME", med."MED_GOODS_NAME", csd."DRUG_CHEMICAL_NAME", ci."CS_NAME")) <= 256 THEN COALESCE(di."MEDICINE_NAME", hi."MEDICINE_NAME", med."MED_GOODS_NAME", csd."DRUG_CHEMICAL_NAME", ci."CS_NAME") END AS ypmc, -- 医嘱药名、商品名、药品服务名和临床服务名依次兜底；超长置空; 置信度:高
    CASE WHEN LENGTH(COALESCE(med."MEDICINE_PRIMARY_NO", TO_CHAR(med."MEDICINE_CODE"), ci."CS_NO")) <= 64 THEN COALESCE(med."MEDICINE_PRIMARY_NO", TO_CHAR(med."MEDICINE_CODE"), ci."CS_NO") END AS ypdm, -- 药品主编码优先，药品代码及临床服务编码兜底; 置信度:中
    CASE WHEN LENGTH(med."PACK_SPEC") <= 256 THEN med."PACK_SPEC" END AS ypgg, -- 药品商品包装规格；超长置空; 置信度:高
    TO_CHAR(med."RETAIL_PACK_UNIT_CODE") AS ypdw, -- 零售价包装单位值集 ID；目标单位编码口径需复核; 置信度:中
    ROUND(med."RETAIL_PACK_CONV_FACTOR", 4) AS dwxs, -- 零售价包装换算系数；目标单位系数口径需复核; 置信度:中
    ROUND(COALESCE(di."PRESCRIBED_UNIT_CONV_FACTOR", hi."PRESCRIBED_UNIT_CONV_FACTOR"), 4) AS ykxs, -- 开立单位换算系数；目标药库系数口径需复核; 置信度:中
    NULL AS ypfj, -- 所列来源表没有已核实的药品进价字段; 置信度:未匹配
    NULL AS ylsj, -- 医嘱项参考价格不等于零售价，待定价表或规则; 置信度:未匹配
    CASE WHEN ABS(ROUND(ci."PRESCRIBED_QTY", 2)) < 100000000 THEN ROUND(ci."PRESCRIBED_QTY", 2) END AS ypsl, -- 医嘱项开立数量；按目标两位小数和范围; 置信度:高
    CASE WHEN COALESCE(do1."DAYS_OF_USE", ho."DAYS_OF_USE", co."DAYS_OF_USE") BETWEEN 0 AND 32767 THEN COALESCE(do1."DAYS_OF_USE", ho."DAYS_OF_USE", co."DAYS_OF_USE") END AS ts, -- 草药/西成药医嘱实际用药天数；临床医嘱兜底; 置信度:高
    CASE WHEN ho."TOTAL_QUANTITY" BETWEEN 0 AND 32767 THEN ho."TOTAL_QUANTITY" END AS cfts, -- 中草药总剂数；西成药为空; 置信度:高
    NULL AS zfdj, -- 未找到可靠的自费单价口径; 置信度:未匹配
    NULL AS yhdj, -- 未找到可靠的优惠单价口径; 置信度:未匹配
    CASE WHEN LENGTH(ci."ADVICE") <= 1024 THEN ci."ADVICE" END AS memo, -- 医嘱项嘱托；与旧版备注口径需复核; 置信度:中
    NULL AS shbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS flzfdj, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS txbl, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN LENGTH(ci."CS_NO") <= 64 THEN ci."CS_NO" END AS lcxmdm, -- 临床服务编码；超长置空; 置信度:高
    CASE WHEN LENGTH(ci."CS_NAME") <= 128 THEN ci."CS_NAME" END AS lcxmmc, -- 临床服务名称；超长置空; 置信度:高
    NULL AS zbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yjqrbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrczyh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yylsj, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qrksdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS clbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS hjmxxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS hy_idm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS hy_pdxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbfwje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbfwwje, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbtsbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS gbtsbl, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS fpzh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS bgdh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS bgzt, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS txzt, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS hzlybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS bglx, -- 来源无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN ABS(ROUND(ci."PRESCRIBED_QTY", 2)) < 100000000 THEN ROUND(ci."PRESCRIBED_QTY", 2) END AS lcxmsl, -- 临床服务开立数量; 置信度:高
    NULL AS dydm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    ci."RESERVE_DATE" AS yyrq, -- 医嘱项预约日期; 置信度:高
    CASE WHEN LENGTH(ci."RESERVE_EXEC_PLACE") <= 64 THEN ci."RESERVE_EXEC_PLACE" END AS yydd, -- 医嘱项预约执行地点；超长置空; 置信度:高
    NULL AS zysx, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS lcjsdj, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yjspbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS sbid, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS tjbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ktsl, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS sqdgroupno, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS ssbfybz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    ROUND(ci."CLI_ORDER_ITEM_COST", 4) AS zje, -- 医嘱项金额，按目标四位小数; 置信度:高
    NULL AS tmxxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yyyxrq, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yywyxh, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yyzt, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS qdbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS sbclbz, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS sjczysdm, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS yqrsl, -- 来源无可靠字段或业务规则; 置信度:未匹配
    NULL AS isnew, -- 来源无可靠字段或业务规则; 置信度:未匹配
    TO_CHAR(ci."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 医嘱项最后修改时间字符串; 置信度:高
    NULL AS timetempstr, -- 目标为 varbinary(8)，不能直接写入来源时间戳; 置信度:未匹配
    ci."CREATED_AT" AS createtime, -- 医嘱项创建时间; 置信度:高
    ci."MODIFIED_AT" AS gxrq, -- 医嘱项最后修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标志; 置信度:高
    NULL AS lsnid, -- 来源无可靠字段或业务规则; 置信度:未匹配
    TO_CHAR(CASE WHEN NVL(li."RECIPE_IS_DEL", 0) = 1 OR NVL(co."IS_DEL", 0) = 1 OR NVL(ci."IS_DEL", 0) = 1 OR NVL(di."IS_DEL", 0) = 1 OR NVL(hi."IS_DEL", 0) = 1 THEN 1 ELSE 0 END) AS isdelete, -- 处方、医嘱或医嘱项逻辑删除; 置信度:高
    NULL AS timetempstr_cdc -- 来源无可靠字段或业务规则; 置信度:未匹配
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
