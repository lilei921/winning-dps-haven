-- TARGET_TABLE: VW_MZHJCFK
-- 映射率：25/128 = 19.5%
-- 与 VW_MZCFK/VW_MZCFMXK 沿用相同处方主表及医嘱、药品、就诊来源表
-- 处方头一行一 RECIPE_ID；明细一行一 CLI_ORDER_ITEM_ID；明细 cfxh = 处方头 xh
-- ghxh = OUTPATIENT_ENCOUNTER.ENCOUNTER_ID；patid = 同一次就诊的 PERSON_ID
-- 草药多处方共用医嘱时不重复分配明细；未知外部代码与枚举保留 NULL
SELECT
    TO_CHAR(r."HOSPITAL_SOID") AS yljgdm, -- 处方机构标识; 置信度:高
    TO_CHAR(r."RECIPE_ID") AS xh, -- 处方主键；供明细 cfxh 关联; 置信度:高
    NULL AS czyh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    r."CREATED_AT" AS lrrq, -- 处方创建时间; 置信度:高
    TO_CHAR(e."PERSON_ID") AS patid, -- 门诊就诊关联的患者标识; 置信度:高
    CASE WHEN LENGTH(COALESCE(e."PATIENT_NAME", p."FULL_NAME")) <= 64 THEN COALESCE(e."PATIENT_NAME", p."FULL_NAME") END AS hzxm, -- 本次就诊患者姓名，患者主档姓名兜底；超长置空; 置信度:高
    CASE WHEN LENGTH(p."PINYIN") <= 64 THEN p."PINYIN" END AS py, -- 患者姓名拼音码；超长置空; 置信度:中
    CASE WHEN LENGTH(p."WUBI") <= 64 THEN p."WUBI" END AS wb, -- 患者姓名五笔码；超长置空; 置信度:中
    CASE WHEN LENGTH(e."VISITED_DOCTOR_NO") <= 32 THEN e."VISITED_DOCTOR_NO" END AS ysdm, -- 就诊医生编码；可能与处方开立医生不同; 置信度:中
    CASE WHEN LENGTH(e."ENC_DEPT_NO") <= 32 THEN e."ENC_DEPT_NO" END AS ksdm, -- 本次就诊科室编码；可能与开立科室不同; 置信度:中
    NULL AS yfdm, -- 来源药房标识不等于药房代码，缺少字典关联; 置信度:未匹配
    NULL AS sfksdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS qrczyh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS qrrq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN ho."TOTAL_QUANTITY" BETWEEN 0 AND 32767 THEN ho."TOTAL_QUANTITY" END AS cfts, -- 中草药总剂数；西成药为空; 置信度:高
    NULL AS jlzt, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cflx, -- 草药/西药处方类型与目标 smallint 枚举未建立转换规则; 置信度:未匹配
    CASE WHEN r."INFUSION_RECIPE_FLAG" IN (1, 98175) THEN 1 WHEN r."INFUSION_RECIPE_FLAG" IN (0, 2, 98176) THEN 0 END AS sycfbz, -- 西药处方输液标志，草药处方为空; 置信度:高
    NULL AS tscfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    TO_CHAR(e."ENCOUNTER_ID") AS ghxh, -- 门诊就诊号；按用户确认口径; 置信度:高
    CASE WHEN LENGTH(COALESCE(ho."MEMO", co."CLINICAL_NOTES")) <= 64 THEN COALESCE(ho."MEMO", co."CLINICAL_NOTES") END AS memo, -- 草药备注或医嘱备注，超出目标 64 字符时置空; 置信度:中
    NULL AS shbz1, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shbz2, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shbz3, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shczyh1, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shczyh2, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shczyh3, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN r."SELF_PAYMENT_FLAG" IN (1, 98175) THEN 1 WHEN r."SELF_PAYMENT_FLAG" IN (0, 2, 98176) THEN 0 END AS zfcfbz, -- 处方自费标志; 置信度:高
    NULL AS jzbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS djbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS djje, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ybbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ybshbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS tjtdxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zjbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS qrksdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS qxczyh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    co."CANCELLED_AT" AS qxrq, -- 关联医嘱作废时间；仅医嘱作废时有值; 置信度:中
    NULL AS qxjlzt, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS xdfxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS xdfmc, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jsdjfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqdxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shbz4memo, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shbz5, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shbz4, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN r."PAEDIATRICS_RECIPE_FLAG" IN (1, 98175) THEN 1 WHEN r."PAEDIATRICS_RECIPE_FLAG" IN (0, 2, 98176) THEN 0 END AS ekbz, -- 西药处方儿科标志，草药处方无该字段; 置信度:高
    NULL AS tz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS dmjsbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lyrsfz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lyrdh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS eknlsm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lyrxm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lyrxb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ejygksdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ejygbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shczyh5, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS pskssj, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shczyh6, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfypyf, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfzddm, -- 所列处方来源表没有处方诊断编码，不能以医嘱编码代替; 置信度:未匹配
    NULL AS cfjyfs, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cftszddm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfzdmc, -- 所列处方来源表没有处方诊断名称; 置信度:未匹配
    NULL AS medtype, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ybbfz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS brsfzh, -- 仅有证件号码而无证件类型校验时，不能保证一定是身份证号; 置信度:未匹配
    NULL AS wsftsbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqdid, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zfdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN ho."DAY_QUANTITY" BETWEEN 0 AND 32767 THEN ho."DAY_QUANTITY" END AS ryjs, -- 草药每日剂数，西药处方为空; 置信度:高
    CASE WHEN r."CHRONIC_DISEASE_FLAG" IN (1, 98175) THEN 1 WHEN r."CHRONIC_DISEASE_FLAG" IN (0, 2, 98176) THEN 0 END AS ismxb, -- 处方慢病标志; 置信度:高
    NULL AS islnb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN LENGTH(ho."MEMO") <= 255 THEN ho."MEMO" END AS cymemo, -- 草药处方备注，超长置空; 置信度:高
    NULL AS bzdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS bzmc, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS qy_id, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zxczyh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zxczyxm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zxsj, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS hbjzxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cffzxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS wsbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfzdfbrq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfzdcfzlb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zhdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zhmc, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zbbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jmcfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cybbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cftszdmc, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS medtypemc, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ybbfzmc, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqdlb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS fylb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ssxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS qmsyxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS signeddata, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS dqczy, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS dqrq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS tjsfjkbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS tjzdxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS v5xh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jccfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS shbz6, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS kdbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS alcfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN COALESCE(ho."DAYS_OF_USE", co."DAYS_OF_USE") BETWEEN 0 AND 32767 THEN COALESCE(ho."DAYS_OF_USE", co."DAYS_OF_USE") END AS cfyyts, -- 草药或临床医嘱用药天数; 置信度:中
    NULL AS cyrycs, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cydjts, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cyjzzl, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jldw, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cymrjl, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS isnew, -- 目标新增记录标志不能用患者初诊标志代替; 置信度:未匹配
    TO_CHAR(r."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 处方最后修改时间字符串; 置信度:高
    NULL AS timetempstr, -- 目标是 varbinary(8)，不得写入来源时间戳; 置信度:未匹配
    r."CREATED_AT" AS createtime, -- 处方创建时间; 置信度:高
    r."MODIFIED_AT" AS gxrq, -- 处方最后修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标志; 置信度:高
    NULL AS lsnid, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    TO_CHAR(CASE WHEN NVL(r."IS_DEL", 0) = 1 OR NVL(co."IS_DEL", 0) = 1 THEN 1 ELSE 0 END) AS isdelete, -- 处方或关联医嘱逻辑删除; 置信度:高
    NULL AS timetempstr_cdc, -- 目标是 varbinary(10)，没有已核实的 CDC 二进制来源; 置信度:未匹配
    NULL AS ccfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yscfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqdlbdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cflybz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS pslx -- 来源无可靠字段或业务转换规则; 置信度:未匹配
FROM (
    SELECT hr."RECIPE_ID", hr."HOSPITAL_SOID", hr."CLI_ORDER_ID", hr."ENCOUNTER_ID",
           hr."SEQ_NO", hr."RECIPE_AMOUNT", CAST(NULL AS NUMBER(19)) AS "INFUSION_RECIPE_FLAG",
           CAST(NULL AS NUMBER(19)) AS "PAEDIATRICS_RECIPE_FLAG",
           hr."CHRONIC_DISEASE_FLAG", hr."SELF_PAYMENT_FLAG",
           hr."IS_DEL", hr."CREATED_AT", hr."MODIFIED_AT"
    FROM WINDBA."HERB_RECIPE" hr
    UNION ALL
    SELECT dr."RECIPE_ID", dr."HOSPITAL_SOID", anchor."CLI_ORDER_ID", dr."ENCOUNTER_ID",
           dr."SEQ_NO", dr."RECIPE_AMOUNT", dr."INFUSION_RECIPE_FLAG",
           dr."PAEDIATRICS_RECIPE_FLAG", dr."CHRONIC_DISEASE_FLAG", dr."SELF_PAYMENT_FLAG",
           dr."IS_DEL", dr."CREATED_AT", dr."MODIFIED_AT"
    FROM WINDBA."DRUG_RECIPE" dr
    LEFT JOIN WINDBA."CLINICAL_ORDER_ITEM" anchor
      ON anchor."CLI_ORDER_ITEM_ID" = dr."CLI_ORDER_ITEM_ID"
) r
JOIN WINDBA."OUTPATIENT_ENCOUNTER" e ON e."ENCOUNTER_ID" = r."ENCOUNTER_ID"
LEFT JOIN WINDBA."PERSON" p ON p."PERSON_ID" = e."PERSON_ID"
LEFT JOIN WINDBA."CLINICAL_ORDER" co ON co."CLI_ORDER_ID" = r."CLI_ORDER_ID"
LEFT JOIN WINDBA."HERB_ORDER" ho ON ho."CLI_ORDER_ID" = r."CLI_ORDER_ID";
