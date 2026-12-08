-- =============================================================================
-- 目标表：public.BLD_QCTAG_TRANSFUSION（输血专项_输血用血统计）
-- 数据来源：ods_wn_lis（输血系统 XK_* 业务表）
-- 变更依据：PL_60805_V24_20240102 需求号 238798
--           新增字段 RBC_COMPONENT_FLAG（红细胞类成分标志）
--           新增字段 ABSCR_DONE_FLAG   （输血前抗体筛检完成标志）
-- 生成方式：沿用 2-输血\df-etl备份\BLD_QCTAG_TRANSFUSION.sql 原有 INSERT/UPDATE 风格做增量改造
-- 数据库    ：Greenplum 6.x / PostgreSQL 9.4 语法
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 第一步：插入新增记录
-- -----------------------------------------------------------------------------
INSERT INTO public.BLD_QCTAG_TRANSFUSION (
    BLD_TRANFUSION_ID,
    PERSON_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    COMPONENT_CODE,
    COMPONENT_NO,
    COMPONENT_NAME,
    RBC_COMPONENT_FLAG,
    BLD_DISPENSE_UNIT_QTY,
    BLD_DISPENSE_ML_VOL,
    BLD_TRANFUSION_START_AT,
    BLD_TRANFUSION_END_AT,
    TRANS_SCENE_NO,
    TRANS_SCENE_NAME,
    BLD_CROSSMATCHING_TEST_FLAG,
    ABSCR_DONE_FLAG,
    SELF_BLD_FLAG,
    BLD_ADVERSE_REACTION_FLAG,
    BLD_ADVERSE_REACTION_AT,
    ADVERSE_REPORT_FLAG,
    SURG_LEVEL_1_FLAG,
    SURG_LEVEL_2_FLAG,
    SURG_LEVEL_3_FLAG,
    SURG_LEVEL_4_FLAG,
    CURRENT_STATUS,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    LOCAL_TABLE_CREATED_AT
)
SELECT
    -- 院内用血记录标识：取输血发血明细流水号
    prod.SERIALNO::VARCHAR                                  AS BLD_TRANFUSION_ID,
    -- 个人信息标识
    XK.PATIENTID                                            AS PERSON_ID,
    -- 就诊标识
    XK.CURENO                                               AS ENCOUNTER_ID,
    -- 就诊类型代码：术语 97746（138138门诊/138139急诊/138140体检/145235住院/138141其他）
    CASE
        WHEN XK.WARDORREG = '0' THEN '138138'
        WHEN XK.WARDORREG = '1' THEN '145235'
        WHEN XK.WARDORREG = '2' THEN '138139'
        WHEN XK.WARDORREG = '3' THEN '138140'
        ELSE '138141'
    END                                                     AS ENCOUNTER_TYPE_CODE,
    -- 就诊类型编码：1门诊/2急诊/3体检/4住院/10其他
    CASE
        WHEN XK.WARDORREG = '0' THEN '1'
        WHEN XK.WARDORREG = '1' THEN '4'
        WHEN XK.WARDORREG = '2' THEN '2'
        WHEN XK.WARDORREG = '3' THEN '3'
        ELSE '10'
    END                                                     AS ENCOUNTER_TYPE_NO,
    -- 就诊类型名称
    CASE
        WHEN XK.WARDORREG = '0' THEN '门诊'
        WHEN XK.WARDORREG = '1' THEN '住院'
        WHEN XK.WARDORREG = '2' THEN '急诊'
        WHEN XK.WARDORREG = '3' THEN '体检'
        ELSE '其他'
    END                                                     AS ENCOUNTER_TYPE_NAME,
    -- 成分码 / 成分码编码
    prod.COMPONENTCODE                                      AS COMPONENT_CODE,
    prod.COMPONENTCODE                                      AS COMPONENT_NO,
    -- 成分码名称：取血液品种字典名称
    COALESCE(BLOODDIC.BLOODBREEDNAME, '')                   AS COMPONENT_NAME,
    -- 【新增】红细胞类成分标志（98175是 / 98176否）
    -- 依据：XK_BLOODBREEDDIC.MAINTYPENAME 为血液品种大类名称，
    --       DETAILTYPENAME 为细类名称，BLOODBREEDNAME 为品种名称；
    --       红细胞类成分包含悬浮红细胞、去白细胞悬浮红细胞、洗涤红细胞、
    --       浓缩红细胞、少白红细胞、辐照红细胞、冰冻解冻去甘油红细胞等，
    --       统一以名称中包含“红细胞”判定（三个层级任一命中即为红细胞类）。
    CASE
        WHEN COALESCE(BLOODDIC.MAINTYPENAME, '')   LIKE '%红细胞%'
          OR COALESCE(BLOODDIC.DETAILTYPENAME, '') LIKE '%红细胞%'
          OR COALESCE(BLOODDIC.BLOODBREEDNAME, '') LIKE '%红细胞%'
        THEN '98175'
        ELSE '98176'
    END                                                     AS RBC_COMPONENT_FLAG,
    -- 输血单位量 / 输血毫升量
    inout.AMOUNT                                            AS BLD_DISPENSE_UNIT_QTY,
    COALESCE(inout.MLAMOUNT, 0)                             AS BLD_DISPENSE_ML_VOL,
    -- 输血开始时间 / 输血结束时间
    prod.INFUSION_BEGTIME                                   AS BLD_TRANFUSION_START_AT,
    prod.INFUSION_ENDTIME                                   AS BLD_TRANFUSION_END_AT,
    -- 输血场景分类编码：1术中/2病区/3ICU/4急诊/5门诊/6产房新生儿/7介入手术室
    CASE
        WHEN XK.WARDORREG = '0' THEN '5'
        WHEN XK.SURGERYFLAG = '1' THEN '1'
        WHEN UPPER(XK.WARDNAME) LIKE '%ICU%' THEN '3'
        WHEN XK.WARDORREG = '2' THEN '4'
        WHEN UPPER(XK.WARDNAME) LIKE '%产房%'
          OR UPPER(XK.WARDNAME) LIKE '%新生儿%' THEN '6'
        WHEN UPPER(XK.WARDNAME) LIKE '%手术室%'
          OR UPPER(XK.APPLYDEPTNAME) LIKE '%介入%' THEN '7'
        ELSE '2'
    END                                                     AS TRANS_SCENE_NO,
    -- 输血场景分类说明
    CASE
        WHEN XK.WARDORREG = '0' THEN '门诊用血'
        WHEN XK.SURGERYFLAG = '1' THEN '术中输血'
        WHEN UPPER(XK.WARDNAME) LIKE '%ICU%' THEN 'ICU 用血'
        WHEN XK.WARDORREG = '2' THEN '急诊用血'
        WHEN UPPER(XK.WARDNAME) LIKE '%产房%'
          OR UPPER(XK.WARDNAME) LIKE '%新生儿%' THEN '产房/新生儿用血'
        WHEN UPPER(XK.WARDNAME) LIKE '%手术室%'
          OR UPPER(XK.APPLYDEPTNAME) LIKE '%介入%' THEN '介入手术室用血'
        ELSE '病区用血'
    END                                                     AS TRANS_SCENE_NAME,
    -- 交叉配血试验标志：LISTTYPE='0'（备血/配血单）为是
    CASE
        WHEN prod.LISTTYPE = '0' THEN '98175'
        ELSE '98176'
    END                                                     AS BLD_CROSSMATCHING_TEST_FLAG,
    -- 【新增】输血前抗体筛检完成标志（98175是 / 98176否）
    -- 依据：XK_LIST.SERUMANTIBODY 为申请单上登记的“不规则抗体筛查（血清抗体）”结果，
    --       在 5X 映射中对应 HDW 字段 bld_antibody_screening；
    --       有筛检结果（非空且非“未查/未做/未检”占位值）即视为输血前抗体筛检已完成。
    CASE
        WHEN COALESCE(TRIM(XK.SERUMANTIBODY), '') <> ''
         AND TRIM(XK.SERUMANTIBODY) NOT IN ('未查', '未做', '未检', '未检测', '-', '/')
        THEN '98175'
        ELSE '98176'
    END                                                     AS ABSCR_DONE_FLAG,
    -- 自体输血标志：血袋出入库记录挂有自体血标识
    CASE
        WHEN inout.SELFBLOODID IS NOT NULL THEN '98175'
        ELSE '98176'
    END                                                     AS SELF_BLD_FLAG,
    -- 输血不良反应标志
    CASE
        WHEN prod.ADVERSEREACTIONFLAG = '1' THEN '98175'
        ELSE '98176'
    END                                                     AS BLD_ADVERSE_REACTION_FLAG,
    -- 输血反应时间
    prod.ADVERSEREACTIONTIME                                AS BLD_ADVERSE_REACTION_AT,
    -- 不良反应上报标志
    CASE
        WHEN prod.ADVERSEREACTIONFLAG = '1' THEN '98175'
        ELSE '98176'
    END                                                     AS ADVERSE_REPORT_FLAG,
    -- 手术等级 1~4 级标志：取申请单登记的手术级别
    CASE
        WHEN XK.OPERATIONLEVEL LIKE '%1%'
          OR XK.OPERATIONLEVEL LIKE '%一级%' THEN '98175'
        ELSE '98176'
    END                                                     AS SURG_LEVEL_1_FLAG,
    CASE
        WHEN XK.OPERATIONLEVEL LIKE '%2%'
          OR XK.OPERATIONLEVEL LIKE '%二级%' THEN '98175'
        ELSE '98176'
    END                                                     AS SURG_LEVEL_2_FLAG,
    CASE
        WHEN XK.OPERATIONLEVEL LIKE '%3%'
          OR XK.OPERATIONLEVEL LIKE '%三级%' THEN '98175'
        ELSE '98176'
    END                                                     AS SURG_LEVEL_3_FLAG,
    CASE
        WHEN XK.OPERATIONLEVEL LIKE '%4%'
          OR XK.OPERATIONLEVEL LIKE '%四级%' THEN '98175'
        ELSE '98176'
    END                                                     AS SURG_LEVEL_4_FLAG,
    -- 当前记录状态：1启用
    '1'                                                     AS CURRENT_STATUS,
    -- 机构/院区/系统 SOID
    bop.ID                                                  AS HOSP_SCOPE_SOID,
    bop.ID                                                  AS HOSPITAL_SOID,
    'WN_LIS'                                                AS SYS_SOID,
    -- 逻辑删除与时间戳
    0                                                       AS IS_DEL,
    now()                                                   AS CREATED_AT,
    now()                                                   AS MODIFIED_AT,
    now()                                                   AS LOCAL_TABLE_CREATED_AT
FROM ods_wn_lis.XK_PROVIDEBLOOD prod
INNER JOIN ods_wn_lis.XK_LIST XK
        ON prod.APPLYNO = XK.APPLYNO
INNER JOIN ods_wn_lis.XK_BLOODINOUT inout
        ON prod.BLOODINOUTID = inout.BLOODINOUTID
LEFT  JOIN ods_wn_lis.XK_BLOODBREEDDIC BLOODDIC
        ON inout.BLOODBREEDID = BLOODDIC.BLOODBREEDID
INNER JOIN public.basedata_organization bop
        ON XK.HOSPITALCODE = bop.CODE
WHERE prod.INFUSION_BEGTIME IS NOT NULL
  AND prod.SENDFLAG = 20
  AND NOT EXISTS (
          SELECT 1
          FROM public.BLD_QCTAG_TRANSFUSION E
          WHERE E.BLD_TRANFUSION_ID = prod.SERIALNO::VARCHAR
            AND E.HOSP_SCOPE_SOID   = bop.ID
            AND E.SYS_SOID          = 'WN_LIS'
      );


-- -----------------------------------------------------------------------------
-- 第二步：更新已存在记录
-- -----------------------------------------------------------------------------
UPDATE public.BLD_QCTAG_TRANSFUSION TGT
SET
    PERSON_ID = XK.PATIENTID,
    ENCOUNTER_ID = XK.CURENO,
    ENCOUNTER_TYPE_CODE = CASE
        WHEN XK.WARDORREG = '0' THEN '138138'
        WHEN XK.WARDORREG = '1' THEN '145235'
        WHEN XK.WARDORREG = '2' THEN '138139'
        WHEN XK.WARDORREG = '3' THEN '138140'
        ELSE '138141'
    END,
    ENCOUNTER_TYPE_NO = CASE
        WHEN XK.WARDORREG = '0' THEN '1'
        WHEN XK.WARDORREG = '1' THEN '4'
        WHEN XK.WARDORREG = '2' THEN '2'
        WHEN XK.WARDORREG = '3' THEN '3'
        ELSE '10'
    END,
    ENCOUNTER_TYPE_NAME = CASE
        WHEN XK.WARDORREG = '0' THEN '门诊'
        WHEN XK.WARDORREG = '1' THEN '住院'
        WHEN XK.WARDORREG = '2' THEN '急诊'
        WHEN XK.WARDORREG = '3' THEN '体检'
        ELSE '其他'
    END,
    COMPONENT_CODE = prod.COMPONENTCODE,
    COMPONENT_NO = prod.COMPONENTCODE,
    COMPONENT_NAME = COALESCE(BLOODDIC.BLOODBREEDNAME, ''),
    -- 【新增】红细胞类成分标志
    RBC_COMPONENT_FLAG = CASE
        WHEN COALESCE(BLOODDIC.MAINTYPENAME, '')   LIKE '%红细胞%'
          OR COALESCE(BLOODDIC.DETAILTYPENAME, '') LIKE '%红细胞%'
          OR COALESCE(BLOODDIC.BLOODBREEDNAME, '') LIKE '%红细胞%'
        THEN '98175'
        ELSE '98176'
    END,
    BLD_DISPENSE_UNIT_QTY = inout.AMOUNT,
    BLD_DISPENSE_ML_VOL = COALESCE(inout.MLAMOUNT, 0),
    BLD_TRANFUSION_START_AT = prod.INFUSION_BEGTIME,
    BLD_TRANFUSION_END_AT = prod.INFUSION_ENDTIME,
    TRANS_SCENE_NO = CASE
        WHEN XK.WARDORREG = '0' THEN '5'
        WHEN XK.SURGERYFLAG = '1' THEN '1'
        WHEN UPPER(XK.WARDNAME) LIKE '%ICU%' THEN '3'
        WHEN XK.WARDORREG = '2' THEN '4'
        WHEN UPPER(XK.WARDNAME) LIKE '%产房%'
          OR UPPER(XK.WARDNAME) LIKE '%新生儿%' THEN '6'
        WHEN UPPER(XK.WARDNAME) LIKE '%手术室%'
          OR UPPER(XK.APPLYDEPTNAME) LIKE '%介入%' THEN '7'
        ELSE '2'
    END,
    TRANS_SCENE_NAME = CASE
        WHEN XK.WARDORREG = '0' THEN '门诊用血'
        WHEN XK.SURGERYFLAG = '1' THEN '术中输血'
        WHEN UPPER(XK.WARDNAME) LIKE '%ICU%' THEN 'ICU 用血'
        WHEN XK.WARDORREG = '2' THEN '急诊用血'
        WHEN UPPER(XK.WARDNAME) LIKE '%产房%'
          OR UPPER(XK.WARDNAME) LIKE '%新生儿%' THEN '产房/新生儿用血'
        WHEN UPPER(XK.WARDNAME) LIKE '%手术室%'
          OR UPPER(XK.APPLYDEPTNAME) LIKE '%介入%' THEN '介入手术室用血'
        ELSE '病区用血'
    END,
    BLD_CROSSMATCHING_TEST_FLAG = CASE
        WHEN prod.LISTTYPE = '0' THEN '98175'
        ELSE '98176'
    END,
    -- 【新增】输血前抗体筛检完成标志
    ABSCR_DONE_FLAG = CASE
        WHEN COALESCE(TRIM(XK.SERUMANTIBODY), '') <> ''
         AND TRIM(XK.SERUMANTIBODY) NOT IN ('未查', '未做', '未检', '未检测', '-', '/')
        THEN '98175'
        ELSE '98176'
    END,
    SELF_BLD_FLAG = CASE
        WHEN inout.SELFBLOODID IS NOT NULL THEN '98175'
        ELSE '98176'
    END,
    BLD_ADVERSE_REACTION_FLAG = CASE
        WHEN prod.ADVERSEREACTIONFLAG = '1' THEN '98175'
        ELSE '98176'
    END,
    BLD_ADVERSE_REACTION_AT = prod.ADVERSEREACTIONTIME,
    ADVERSE_REPORT_FLAG = CASE
        WHEN prod.ADVERSEREACTIONFLAG = '1' THEN '98175'
        ELSE '98176'
    END,
    SURG_LEVEL_1_FLAG = CASE
        WHEN XK.OPERATIONLEVEL LIKE '%1%'
          OR XK.OPERATIONLEVEL LIKE '%一级%' THEN '98175'
        ELSE '98176'
    END,
    SURG_LEVEL_2_FLAG = CASE
        WHEN XK.OPERATIONLEVEL LIKE '%2%'
          OR XK.OPERATIONLEVEL LIKE '%二级%' THEN '98175'
        ELSE '98176'
    END,
    SURG_LEVEL_3_FLAG = CASE
        WHEN XK.OPERATIONLEVEL LIKE '%3%'
          OR XK.OPERATIONLEVEL LIKE '%三级%' THEN '98175'
        ELSE '98176'
    END,
    SURG_LEVEL_4_FLAG = CASE
        WHEN XK.OPERATIONLEVEL LIKE '%4%'
          OR XK.OPERATIONLEVEL LIKE '%四级%' THEN '98175'
        ELSE '98176'
    END,
    CURRENT_STATUS = '1',
    IS_DEL = 0,
    MODIFIED_AT = now(),
    LOCAL_TABLE_CREATED_AT = now()
FROM ods_wn_lis.XK_PROVIDEBLOOD prod
INNER JOIN ods_wn_lis.XK_LIST XK
        ON prod.APPLYNO = XK.APPLYNO
INNER JOIN ods_wn_lis.XK_BLOODINOUT inout
        ON prod.BLOODINOUTID = inout.BLOODINOUTID
LEFT  JOIN ods_wn_lis.XK_BLOODBREEDDIC BLOODDIC
        ON inout.BLOODBREEDID = BLOODDIC.BLOODBREEDID
INNER JOIN public.basedata_organization bop
        ON XK.HOSPITALCODE = bop.CODE
WHERE TGT.SYS_SOID        = 'WN_LIS'
  AND TGT.BLD_TRANFUSION_ID = prod.SERIALNO::VARCHAR
  AND TGT.HOSP_SCOPE_SOID = bop.ID;


-- =============================================================================
-- 字段来源与口径说明
-- =============================================================================
-- 1. 主表 XK_PROVIDEBLOOD（输血发血/配血明细），过滤 SENDFLAG=20（已发血）
--    且 INFUSION_BEGTIME IS NOT NULL（已实际输注）。
-- 2. RBC_COMPONENT_FLAG（本次新增）：
--    来源 ods_wn_lis.XK_BLOODBREEDDIC 的 MAINTYPENAME（大类）/ DETAILTYPENAME（细类）
--    / BLOODBREEDNAME（品种名），任一含“红细胞”判为 98175(是)，否则 98176(否)。
--    关联链路：XK_PROVIDEBLOOD.BLOODINOUTID → XK_BLOODINOUT.BLOODBREEDID
--            → XK_BLOODBREEDDIC.BLOODBREEDID。
--    风险提示：源库当前为空，未能用实际 MAINTYPENAME 取值反查；若上线后发现
--            字典大类使用编码而非中文名，需改为 MAINTYPEID 白名单匹配。
-- 3. ABSCR_DONE_FLAG（本次新增）：
--    来源 ods_wn_lis.XK_LIST.SERUMANTIBODY（血清/不规则抗体筛查结果），
--    5X 映射中该字段对应 HDW bld_antibody_screening。非空且非占位值判为已完成。
--    风险提示：若该院将抗体筛检结果记录在 LIS 检验项目结果（LIS_RESULT）而非
--            输血申请单，需改为按抗体筛查项目 EXISTS 判定。
-- 4. 值域统一：所有标志类字段取术语 98175:是 / 98176:否。
-- 5. 幂等策略：INSERT 用 NOT EXISTS 防重（主键 BLD_TRANFUSION_ID + HOSP_SCOPE_SOID
--    + SYS_SOID），UPDATE 负责已存在记录的字段刷新，可反复执行。
-- 6. PostgreSQL/Greenplum 语法：now() 取当前时间，::VARCHAR 显式转型，
--    UPPER() 做大小写不敏感匹配；未使用 SELECT *，全部字段显式列出。
-- =============================================================================
