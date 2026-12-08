-- =============================================================================
-- 目标表：public.BLD_QCTAG_SAMPLE（输血专项_检验标本统计）
-- 数据来源：ods_wn_lis（LIS 检验主表 LIS_LIST + 科室字典 SYS_DEPT）
-- 变更依据：PL_60805_V24_20240102 需求号 238798
--           新增字段 BLD_DONOR_FLAG    （供血者标志）
--           新增字段 CM_SAMPLE_FLAG    （交叉配血标本标志）
--           新增字段 OUTSRC_SAMPLE_FLAG（标本外送标志）
-- 生成方式：沿用 2-输血\df-etl备份\BLD_QCTAG_SAMPLE.sql 原有 INSERT/UPDATE 风格做增量改造
-- 数据库    ：Greenplum 6.x / PostgreSQL 9.4 语法
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 第一步：插入新增记录
-- -----------------------------------------------------------------------------
INSERT INTO public.BLD_QCTAG_SAMPLE (
    BLD_QCTAG_SAMPLE_ID,
    BARCODE,
    SPECIMEN_ID,
    SPECIMEN_NO,
    SPECIMEN_NAME,
    BLD_DISPENSE_ID,
    PERSON_ID,
    RECIPIENT_FLAG,
    BLD_DONOR_FLAG,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    SAMPLED_POSITION_CODE,
    SAMPLED_POSITION_NAME,
    COLLECT_SOURCE,
    COLLECT_TYPE,
    SAMPLED_AT,
    CM_SAMPLE_FLAG,
    OUTSRC_SAMPLE_FLAG,
    SIGN_AT,
    EXEC_AT,
    EXEC_DEPT_ID,
    EXEC_DEPT_NO,
    EXEC_DEPT_NAME,
    RECHECK_FLAG,
    RECHECK_PASS_FLAG,
    RECHECK_AT,
    RECHECK_DOC_BY,
    RECHECK_DOC_BY_NO,
    RECHECK_DOC_BY_NAME,
    UNQUAL_SPC_FLAG,
    SPECI_TYPE_ERROR_FLAG,
    CONTAINER_ERROR_FLAG,
    VOLUMN_ERROR_FLAG,
    ANTICOAGULANT_FLAG,
    ANTICOAGULANT_FAIL_FLAG,
    HEMOCULTURE_FLAG,
    HEMOCULTURE_FAIL_FLAG,
    BLD_DEPT_FLAG,
    PUBLISH_AT,
    MEMO,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    LOCAL_TABLE_CREATED_AT
)
SELECT
    -- 输血检验标本管理标签ID：取 LIS 申请号
    LIS.APPLYNO::VARCHAR                                    AS BLD_QCTAG_SAMPLE_ID,
    -- 标本条形码
    COALESCE(LIS.TECHNO::VARCHAR, '')                       AS BARCODE,
    -- 标本种类标识 / 编码 / 名称
    LIS.SAMPLECODE                                          AS SPECIMEN_ID,
    LIS.SAMPLECODE                                          AS SPECIMEN_NO,
    LIS.SAMPLENAME                                          AS SPECIMEN_NAME,
    -- 发血单标识：LIS 侧无发血单主键，沿用申请号占位
    COALESCE(LIS.APPLYNO::VARCHAR, '-1')                    AS BLD_DISPENSE_ID,
    -- 个人信息标识
    COALESCE(LIS.PATIENTID, '0')                            AS PERSON_ID,
    -- 受血者标志：与供血者标志互斥，患者标本默认为受血者
    CASE
        WHEN COALESCE(LIS.SAMPLENAME, '')    LIKE '%血袋%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%供血者%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%献血%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%血袋%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%供血者%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%献血%'
        THEN '98176'
        ELSE '98175'
    END                                                     AS RECIPIENT_FLAG,
    -- 【新增】供血者标志（98175是 / 98176否）
    -- 依据：LIS_LIST 记录的是院内患者标本，供血者（血袋）标本在标本名称
    --       SAMPLENAME 或采集标本来源 COLLECTSOURCE 中以“血袋/供血者/献血”标识；
    --       命中则为供血者标本，与 RECIPIENT_FLAG 互斥取值。
    CASE
        WHEN COALESCE(LIS.SAMPLENAME, '')    LIKE '%血袋%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%供血者%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%献血%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%血袋%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%供血者%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%献血%'
        THEN '98175'
        ELSE '98176'
    END                                                     AS BLD_DONOR_FLAG,
    -- 就诊标识
    COALESCE(LIS.CURENO, '')                                AS ENCOUNTER_ID,
    -- 就诊类型代码：术语 97746
    CASE
        WHEN LIS.WARDORREG = '0' THEN '138138'
        WHEN LIS.WARDORREG = '1' THEN '145235'
        WHEN LIS.WARDORREG = '2' THEN '138139'
        ELSE '138141'
    END                                                     AS ENCOUNTER_TYPE_CODE,
    -- 就诊类型编码
    CASE
        WHEN LIS.WARDORREG = '0' THEN '1'
        WHEN LIS.WARDORREG = '1' THEN '4'
        WHEN LIS.WARDORREG = '2' THEN '2'
        ELSE '10'
    END                                                     AS ENCOUNTER_TYPE_NO,
    -- 就诊类型名称
    CASE
        WHEN LIS.WARDORREG = '0' THEN '门诊'
        WHEN LIS.WARDORREG = '1' THEN '住院'
        WHEN LIS.WARDORREG = '2' THEN '急诊'
        ELSE '其他'
    END                                                     AS ENCOUNTER_TYPE_NAME,
    -- 采集部位代码 / 名称
    LIS.COLLECTPARTCODE                                     AS SAMPLED_POSITION_CODE,
    LIS.COLLECTPARTNAME                                     AS SAMPLED_POSITION_NAME,
    -- 采集标本来源
    LIS.COLLECTSOURCE                                       AS COLLECT_SOURCE,
    -- 采集方式：LIS_LIST 无对应字段，保留空串（原 ETL 口径）
    ''                                                      AS COLLECT_TYPE,
    -- 采样时间
    LIS.SAMPLETIME                                          AS SAMPLED_AT,
    -- 【新增】交叉配血标本标志（98175是 / 98176否）
    -- 依据：ods_wn_lis.LIS_LIST.INSTNAME 为检验项目组套名称，
    --       交叉配血相关组套名称含“交叉配血”或“配血”；
    --       本 ETL 已放开过滤范围，同时纳入血型鉴定与交叉配血标本。
    CASE
        WHEN COALESCE(LIS.INSTNAME, '') LIKE '%交叉配血%'
          OR COALESCE(LIS.INSTNAME, '') LIKE '%配血%'
        THEN '98175'
        ELSE '98176'
    END                                                     AS CM_SAMPLE_FLAG,
    -- 【新增】标本外送标志（98175是 / 98176否）
    -- 依据：ods_wn_lis.LIS_LIST.SRCLAB（标本来源实验室）与 TARGETLAB（标本目标实验室）
    --       为 LIS 标本外送/委托检验的登记字段；TARGETLAB 非空且与 SRCLAB 不同
    --       表示标本被送往其他实验室检测，即外送标本。
    CASE
        WHEN COALESCE(TRIM(LIS.TARGETLAB), '') <> ''
         AND COALESCE(TRIM(LIS.TARGETLAB), '') <> COALESCE(TRIM(LIS.SRCLAB), '')
        THEN '98175'
        ELSE '98176'
    END                                                     AS OUTSRC_SAMPLE_FLAG,
    -- 标本签收时间 / 执行时间
    LIS.RECEIVETIME                                         AS SIGN_AT,
    LIS.VERIFYDATE                                          AS EXEC_AT,
    -- 执行科室标识 / 编码 / 名称
    DEPT.DEPTID::VARCHAR                                    AS EXEC_DEPT_ID,
    DEPT.DEPTCODE                                           AS EXEC_DEPT_NO,
    DEPT.DEPTNAME                                           AS EXEC_DEPT_NAME,
    -- 复检标志：LIS_LIST.REDO 非 0 表示重做/复检
    CASE
        WHEN LIS.REDO = 0 THEN '98176'
        ELSE '98175'
    END                                                     AS RECHECK_FLAG,
    -- 复检合格标志：源系统无对应登记项，按原 ETL 口径固定为否
    '98176'                                                 AS RECHECK_PASS_FLAG,
    -- 复检时间：源系统无对应登记项
    NULL::TIMESTAMP                                         AS RECHECK_AT,
    -- 复检医生代码 / 编码 / 名称：取审核者
    COALESCE(LIS.VERIFIERCODE, '')                          AS RECHECK_DOC_BY,
    COALESCE(LIS.VERIFIERCODE, '')                          AS RECHECK_DOC_BY_NO,
    COALESCE(LIS.VERIFIERNAME, '')                          AS RECHECK_DOC_BY_NAME,
    -- 不合格标本标志
    CASE
        WHEN COALESCE(LIS.UNQUALIFIEDFLAG, 0) = 1 THEN '98175'
        ELSE '98176'
    END                                                     AS UNQUAL_SPC_FLAG,
    -- 以下不合格细分标志与血培养标志：输血标本场景不适用，按原 ETL 口径固定为否
    '98176'                                                 AS SPECI_TYPE_ERROR_FLAG,
    '98176'                                                 AS CONTAINER_ERROR_FLAG,
    '98176'                                                 AS VOLUMN_ERROR_FLAG,
    '98176'                                                 AS ANTICOAGULANT_FLAG,
    '98176'                                                 AS ANTICOAGULANT_FAIL_FLAG,
    '98176'                                                 AS HEMOCULTURE_FLAG,
    '98176'                                                 AS HEMOCULTURE_FAIL_FLAG,
    -- 输血科标志：本 ETL 仅抽取输血相关标本，固定为是
    '98175'                                                 AS BLD_DEPT_FLAG,
    -- 发布时间 / 备注
    LIS.PUBDATETIME                                         AS PUBLISH_AT,
    LIS.REMARK                                              AS MEMO,
    -- 当前记录状态：1启用
    '1'                                                     AS CURRENT_STATUS,
    -- 院区标识 / 院区编码
    LIS.HOSPITALCODE                                        AS HOSPITAL_AREA_ID,
    bop.CODE                                                AS HOSPITAL_AREA_NO,
    -- 机构/院区/系统 SOID
    bop.ID                                                  AS HOSP_SCOPE_SOID,
    bop.ID                                                  AS HOSPITAL_SOID,
    'WN_LIS'                                                AS SYS_SOID,
    -- 逻辑删除与时间戳
    0::SMALLINT                                             AS IS_DEL,
    now()                                                   AS CREATED_AT,
    now()                                                   AS MODIFIED_AT,
    now()                                                   AS LOCAL_TABLE_CREATED_AT
FROM ods_wn_lis.LIS_LIST LIS
LEFT  JOIN ods_wn_lis.SYS_DEPT DEPT
        ON LIS.EXECDEPTCODE = DEPT.DEPTCODE
       AND LIS.HOSPITALCODE = DEPT.HOSPITALCODE
INNER JOIN public.basedata_organization bop
        ON LIS.HOSPITALCODE = bop.CODE
WHERE NOT EXISTS (
          SELECT 1
          FROM public.BLD_QCTAG_SAMPLE E
          WHERE E.BLD_QCTAG_SAMPLE_ID = LIS.APPLYNO::VARCHAR
            AND E.HOSP_SCOPE_SOID     = bop.ID
            AND E.SYS_SOID            = 'WN_LIS'
      )
  -- 输血相关标本范围：血型鉴定 + 交叉配血（本次为支撑 CM_SAMPLE_FLAG 放开范围）
  AND (
          LIS.INSTNAME IN ('血型鉴定', '血型检查')
       OR COALESCE(LIS.INSTNAME, '') LIKE '%血型%'
       OR COALESCE(LIS.INSTNAME, '') LIKE '%交叉配血%'
       OR COALESCE(LIS.INSTNAME, '') LIKE '%配血%'
      );


-- -----------------------------------------------------------------------------
-- 第二步：更新已存在记录
-- -----------------------------------------------------------------------------
UPDATE public.BLD_QCTAG_SAMPLE TGT
SET
    BARCODE = COALESCE(LIS.TECHNO::VARCHAR, ''),
    SPECIMEN_ID = LIS.SAMPLECODE,
    SPECIMEN_NO = LIS.SAMPLECODE,
    SPECIMEN_NAME = LIS.SAMPLENAME,
    BLD_DISPENSE_ID = COALESCE(LIS.APPLYNO::VARCHAR, '-1'),
    PERSON_ID = COALESCE(LIS.PATIENTID, '0'),
    RECIPIENT_FLAG = CASE
        WHEN COALESCE(LIS.SAMPLENAME, '')    LIKE '%血袋%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%供血者%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%献血%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%血袋%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%供血者%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%献血%'
        THEN '98176'
        ELSE '98175'
    END,
    -- 【新增】供血者标志
    BLD_DONOR_FLAG = CASE
        WHEN COALESCE(LIS.SAMPLENAME, '')    LIKE '%血袋%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%供血者%'
          OR COALESCE(LIS.SAMPLENAME, '')    LIKE '%献血%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%血袋%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%供血者%'
          OR COALESCE(LIS.COLLECTSOURCE, '') LIKE '%献血%'
        THEN '98175'
        ELSE '98176'
    END,
    ENCOUNTER_ID = COALESCE(LIS.CURENO, ''),
    ENCOUNTER_TYPE_CODE = CASE
        WHEN LIS.WARDORREG = '0' THEN '138138'
        WHEN LIS.WARDORREG = '1' THEN '145235'
        WHEN LIS.WARDORREG = '2' THEN '138139'
        ELSE '138141'
    END,
    ENCOUNTER_TYPE_NO = CASE
        WHEN LIS.WARDORREG = '0' THEN '1'
        WHEN LIS.WARDORREG = '1' THEN '4'
        WHEN LIS.WARDORREG = '2' THEN '2'
        ELSE '10'
    END,
    ENCOUNTER_TYPE_NAME = CASE
        WHEN LIS.WARDORREG = '0' THEN '门诊'
        WHEN LIS.WARDORREG = '1' THEN '住院'
        WHEN LIS.WARDORREG = '2' THEN '急诊'
        ELSE '其他'
    END,
    SAMPLED_POSITION_CODE = LIS.COLLECTPARTCODE,
    SAMPLED_POSITION_NAME = LIS.COLLECTPARTNAME,
    COLLECT_SOURCE = LIS.COLLECTSOURCE,
    COLLECT_TYPE = '',
    SAMPLED_AT = LIS.SAMPLETIME,
    -- 【新增】交叉配血标本标志
    CM_SAMPLE_FLAG = CASE
        WHEN COALESCE(LIS.INSTNAME, '') LIKE '%交叉配血%'
          OR COALESCE(LIS.INSTNAME, '') LIKE '%配血%'
        THEN '98175'
        ELSE '98176'
    END,
    -- 【新增】标本外送标志
    OUTSRC_SAMPLE_FLAG = CASE
        WHEN COALESCE(TRIM(LIS.TARGETLAB), '') <> ''
         AND COALESCE(TRIM(LIS.TARGETLAB), '') <> COALESCE(TRIM(LIS.SRCLAB), '')
        THEN '98175'
        ELSE '98176'
    END,
    SIGN_AT = LIS.RECEIVETIME,
    EXEC_AT = LIS.VERIFYDATE,
    EXEC_DEPT_ID = DEPT.DEPTID::VARCHAR,
    EXEC_DEPT_NO = DEPT.DEPTCODE,
    EXEC_DEPT_NAME = DEPT.DEPTNAME,
    RECHECK_FLAG = CASE
        WHEN LIS.REDO = 0 THEN '98176'
        ELSE '98175'
    END,
    RECHECK_DOC_BY = COALESCE(LIS.VERIFIERCODE, ''),
    RECHECK_DOC_BY_NO = COALESCE(LIS.VERIFIERCODE, ''),
    RECHECK_DOC_BY_NAME = COALESCE(LIS.VERIFIERNAME, ''),
    UNQUAL_SPC_FLAG = CASE
        WHEN COALESCE(LIS.UNQUALIFIEDFLAG, 0) = 1 THEN '98175'
        ELSE '98176'
    END,
    PUBLISH_AT = LIS.PUBDATETIME,
    MEMO = LIS.REMARK,
    CURRENT_STATUS = '1',
    IS_DEL = 0::SMALLINT,
    MODIFIED_AT = now(),
    LOCAL_TABLE_CREATED_AT = now()
FROM ods_wn_lis.LIS_LIST LIS
LEFT  JOIN ods_wn_lis.SYS_DEPT DEPT
        ON LIS.EXECDEPTCODE = DEPT.DEPTCODE
       AND LIS.HOSPITALCODE = DEPT.HOSPITALCODE
INNER JOIN public.basedata_organization bop
        ON LIS.HOSPITALCODE = bop.CODE
WHERE TGT.SYS_SOID           = 'WN_LIS'
  AND TGT.BLD_QCTAG_SAMPLE_ID = LIS.APPLYNO::VARCHAR
  AND TGT.HOSP_SCOPE_SOID    = bop.ID
  AND (
          LIS.INSTNAME IN ('血型鉴定', '血型检查')
       OR COALESCE(LIS.INSTNAME, '') LIKE '%血型%'
       OR COALESCE(LIS.INSTNAME, '') LIKE '%交叉配血%'
       OR COALESCE(LIS.INSTNAME, '') LIKE '%配血%'
      );


-- =============================================================================
-- 字段来源与口径说明
-- =============================================================================
-- 1. 主表 ods_wn_lis.LIS_LIST（LIS 检验申请/标本主表），左关联 SYS_DEPT 取执行科室，
--    内连 public.basedata_organization 按 HOSPITALCODE=CODE 取机构 SOID。
-- 2. BLD_DONOR_FLAG（本次新增）：
--    来源 LIS_LIST.SAMPLENAME（标本种类名称）/ COLLECTSOURCE（采集标本来源），
--    含“血袋/供血者/献血”判为供血者标本 98175(是)，否则 98176(否)；
--    RECIPIENT_FLAG 同步改为与之互斥（原 ETL 固定 98175，现按标本归属区分）。
--    风险提示：源库当前为空，未能核实该院是否在 LIS 登记血袋标本；若血袋侧标本
--            仅存在于输血系统 XK_BLOODINOUT（PROVIDEUSER 等供血者字段），
--            需追加 XK 侧数据源 UNION，本 SQL 保留 LIS 侧口径。
-- 3. CM_SAMPLE_FLAG（本次新增）：
--    来源 LIS_LIST.INSTNAME（检验项目组套名称），含“交叉配血”或“配血”判为是。
--    配套调整：原 ETL 过滤 INSTNAME IN ('血型鉴定','血型检查') 会把交叉配血标本
--            全部排除，导致该标志恒为否；本次放开过滤范围至血型类 + 配血类。
-- 4. OUTSRC_SAMPLE_FLAG（本次新增）：
--    来源 LIS_LIST.SRCLAB（来源实验室）/ TARGETLAB（目标实验室），
--    TARGETLAB 非空且不等于 SRCLAB 判为外送 98175(是)。
--    依据：全库范围内仅该对字段具备实验室间流转语义
--         （下游 dws_medtech_lis_speci_dlvr_d.outsourced_test_flag 同源）。
--    风险提示：若该院外送标本以 LIS_LIST.TARGETHOSPITAL 或专用外送单登记，
--            需按实际登记位置替换判定条件。
-- 5. 值域统一：所有标志类字段取术语 98175:是 / 98176:否。
-- 6. 幂等策略：INSERT 用 NOT EXISTS 防重（BLD_QCTAG_SAMPLE_ID + HOSP_SCOPE_SOID
--    + SYS_SOID），UPDATE 刷新已存在记录，可反复执行。
-- 7. 未使用 SELECT *，所有字段显式列出并逐字段换行注释。
-- =============================================================================
