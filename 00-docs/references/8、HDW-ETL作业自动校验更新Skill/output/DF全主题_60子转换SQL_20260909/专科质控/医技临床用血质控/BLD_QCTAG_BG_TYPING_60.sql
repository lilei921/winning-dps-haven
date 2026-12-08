-- =============================================================================
-- 目标表：public.BLD_QCTAG_BG_TYPING（输血专项_血型鉴定业务事实表）
-- 数据来源：ods_wn_lis（LIS 检验主表 LIS_LIST + 检验结果 LIS_RESULT + 科室字典 SYS_DEPT）
-- 变更依据：PL_60805_V24_20240102 需求号 238798（本表为新增表）
-- 生成方式：沿用 2-输血 现有 QCTAG 系列 ETL 的 INSERT/UPDATE 风格
-- 数据库    ：Greenplum 6.x / PostgreSQL 9.4 语法
-- 粒度      ：一次血型鉴定检验申请（LIS_LIST.APPLYNO）一行
-- =============================================================================


-- -----------------------------------------------------------------------------
-- 第一步：插入新增记录
-- -----------------------------------------------------------------------------
INSERT INTO public.BLD_QCTAG_BG_TYPING (
    BLD_QCTAG_BG_TYPING_ID,
    BARCODE,
    SPECIMEN_ID,
    SPECIMEN_NO,
    SPECIMEN_NAME,
    PERSON_ID,
    RECIPIENT_FLAG,
    BLD_DONOR_FLAG,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    AGE_MONTH,
    GE4M_FLAG,
    BG_TYPING_AT,
    BG_TYPING_DEPT_ID,
    BG_TYPING_DEPT_NO,
    BG_TYPING_DEPT_NAME,
    BTY_RECHECK_FLAG,
    ABO_FR_TEST_FLAG,
    ABO_BLD_TYPE_CODE,
    ABO_BLD_TYPE_NO,
    ABO_BLD_TYPE_NAME,
    RHD_BLD_TYPE_CODE,
    RHD_BLD_TYPE_NO,
    RHD_BLD_TYPE_NAME,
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
    -- 血型鉴定记录ID：取 LIS 检验申请号
    LIS.APPLYNO::VARCHAR                                    AS BLD_QCTAG_BG_TYPING_ID,
    -- 标本条形码
    COALESCE(LIS.TECHNO::VARCHAR, '')                       AS BARCODE,
    -- 标本种类标识 / 编码 / 名称
    LIS.SAMPLECODE                                          AS SPECIMEN_ID,
    LIS.SAMPLECODE                                          AS SPECIMEN_NO,
    LIS.SAMPLENAME                                          AS SPECIMEN_NAME,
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
    -- 供血者标志：血袋/供血者标本判定，口径与 BLD_QCTAG_SAMPLE 保持一致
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
        WHEN LIS.WARDORREG = '3' THEN '138140'
        ELSE '138141'
    END                                                     AS ENCOUNTER_TYPE_CODE,
    -- 就诊类型编码
    CASE
        WHEN LIS.WARDORREG = '0' THEN '1'
        WHEN LIS.WARDORREG = '1' THEN '4'
        WHEN LIS.WARDORREG = '2' THEN '2'
        WHEN LIS.WARDORREG = '3' THEN '3'
        ELSE '10'
    END                                                     AS ENCOUNTER_TYPE_NO,
    -- 就诊类型名称
    CASE
        WHEN LIS.WARDORREG = '0' THEN '门诊'
        WHEN LIS.WARDORREG = '1' THEN '住院'
        WHEN LIS.WARDORREG = '2' THEN '急诊'
        WHEN LIS.WARDORREG = '3' THEN '体检'
        ELSE '其他'
    END                                                     AS ENCOUNTER_TYPE_NAME,
    -- 采集时月龄：优先按出生日期与采样时间计算整月数；
    -- 出生日期缺失时按 LIS 登记年龄换算（ageunit 岁→*12，月→原值，天/周→0）
    CASE
        WHEN LIS.BIRTHDAY IS NOT NULL
         AND COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME) IS NOT NULL
        THEN (
                 (
                     EXTRACT(YEAR  FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(YEAR  FROM LIS.BIRTHDAY)
                 ) * 12
               + (
                     EXTRACT(MONTH FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(MONTH FROM LIS.BIRTHDAY)
                 )
               - CASE
                     WHEN EXTRACT(DAY FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                        < EXTRACT(DAY FROM LIS.BIRTHDAY)
                     THEN 1
                     ELSE 0
                 END
             )::SMALLINT
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%岁%'
        THEN (COALESCE(LIS.AGE, 0) * 12)::SMALLINT
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%月%'
        THEN COALESCE(LIS.AGE, 0)::SMALLINT
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%天%'
          OR COALESCE(LIS.AGEUNIT, '') LIKE '%日%'
          OR COALESCE(LIS.AGEUNIT, '') LIKE '%周%'
        THEN 0::SMALLINT
        ELSE NULL::SMALLINT
    END                                                     AS AGE_MONTH,
    -- 月龄大于等于4月标志：月龄 >= 4 为是；月龄不可得时按“否”兜底（不虚报满4月）
    CASE
        WHEN LIS.BIRTHDAY IS NOT NULL
         AND COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME) IS NOT NULL
         AND (
                 (
                     EXTRACT(YEAR  FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(YEAR  FROM LIS.BIRTHDAY)
                 ) * 12
               + (
                     EXTRACT(MONTH FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(MONTH FROM LIS.BIRTHDAY)
                 )
               - CASE
                     WHEN EXTRACT(DAY FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                        < EXTRACT(DAY FROM LIS.BIRTHDAY)
                     THEN 1
                     ELSE 0
                 END
             ) >= 4
        THEN '98175'
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%岁%'
         AND COALESCE(LIS.AGE, 0) >= 1
        THEN '98175'
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%月%'
         AND COALESCE(LIS.AGE, 0) >= 4
        THEN '98175'
        ELSE '98176'
    END                                                     AS GE4M_FLAG,
    -- 鉴定时间：取检验审核（出结果）时间，缺失时依次回退首次结果时间、采样时间
    COALESCE(LIS.VERIFYDATE, LIS.FIRSTRESULTTIME, LIS.SAMPLETIME) AS BG_TYPING_AT,
    -- 鉴定科室标识 / 编码 / 名称：取检验执行科室
    DEPT.DEPTID::VARCHAR                                    AS BG_TYPING_DEPT_ID,
    DEPT.DEPTCODE                                           AS BG_TYPING_DEPT_NO,
    DEPT.DEPTNAME                                           AS BG_TYPING_DEPT_NAME,
    -- 血型复查标志：LIS 重做标志 REDO 非 0，或存在复查结果记录（LIS_RESULT.REDO 非 0）
    CASE
        WHEN COALESCE(LIS.REDO, 0) <> 0
          OR COALESCE(RES.REDO_CNT, 0) > 0
        THEN '98175'
        ELSE '98176'
    END                                                     AS BTY_RECHECK_FLAG,
    -- ABO 正反定型联合检测标志：同一申请下同时存在正定型与反定型结果项目
    CASE
        WHEN COALESCE(RES.FORWARD_CNT, 0) > 0
         AND COALESCE(RES.REVERSE_CNT, 0) > 0
        THEN '98175'
        ELSE '98176'
    END                                                     AS ABO_FR_TEST_FLAG,
    -- ABO 血型代码：术语 12635（57605A型/57606B型/57607O型/57608AB型/57609不详/399467538未查）
    CASE
        WHEN RES.ABO_RESULT IS NULL                       THEN '399467538'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('AB', 'AB型') THEN '57608'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('A',  'A型')  THEN '57605'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('B',  'B型')  THEN '57606'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('O',  'O型')  THEN '57607'
        ELSE '57609'
    END                                                     AS ABO_BLD_TYPE_CODE,
    -- ABO 血型编码-冗
    CASE
        WHEN RES.ABO_RESULT IS NULL                       THEN '399467538'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('AB', 'AB型') THEN '57608'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('A',  'A型')  THEN '57605'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('B',  'B型')  THEN '57606'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('O',  'O型')  THEN '57607'
        ELSE '57609'
    END                                                     AS ABO_BLD_TYPE_NO,
    -- ABO 血型名称-冗
    CASE
        WHEN RES.ABO_RESULT IS NULL                       THEN '未查'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('AB', 'AB型') THEN 'AB型'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('A',  'A型')  THEN 'A型'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('B',  'B型')  THEN 'B型'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('O',  'O型')  THEN 'O型'
        ELSE '不详'
    END                                                     AS ABO_BLD_TYPE_NAME,
    -- RH(D) 血型代码：术语 12668（64243阴性/136233阳性/136234不详/136235未查）
    CASE
        WHEN RES.RHD_RESULT IS NULL THEN '136235'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阳%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('+', 'POS', 'POSITIVE', 'D+') THEN '136233'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阴%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('-', 'NEG', 'NEGATIVE', 'D-') THEN '64243'
        ELSE '136234'
    END                                                     AS RHD_BLD_TYPE_CODE,
    -- RH(D) 血型编码-冗
    CASE
        WHEN RES.RHD_RESULT IS NULL THEN '136235'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阳%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('+', 'POS', 'POSITIVE', 'D+') THEN '136233'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阴%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('-', 'NEG', 'NEGATIVE', 'D-') THEN '64243'
        ELSE '136234'
    END                                                     AS RHD_BLD_TYPE_NO,
    -- RH(D) 血型名称-冗
    CASE
        WHEN RES.RHD_RESULT IS NULL THEN '未查'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阳%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('+', 'POS', 'POSITIVE', 'D+') THEN '阳性'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阴%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('-', 'NEG', 'NEGATIVE', 'D-') THEN '阴性'
        ELSE '不详'
    END                                                     AS RHD_BLD_TYPE_NAME,
    -- 当前记录状态：1启用
    '1'                                                     AS CURRENT_STATUS,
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
LEFT JOIN (
        -- 按申请号汇总血型鉴定结果：ABO 结果、RhD 结果、正反定型项目计数、复查计数
        SELECT
            R.HOSPITALCODE                                  AS HOSPITALCODE,
            R.APPLYNO                                       AS APPLYNO,
            MAX(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%ABO%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%ABO血型%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%血型鉴定%'
                    THEN COALESCE(R.RESULT, R.RESULTCHAR)
                    ELSE NULL
                END
            )                                               AS ABO_RESULT,
            MAX(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%RH%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%Rh%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%RhD%'
                    THEN COALESCE(R.RESULT, R.RESULTCHAR)
                    ELSE NULL
                END
            )                                               AS RHD_RESULT,
            SUM(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%正定型%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%正定%'
                    THEN 1
                    ELSE 0
                END
            )                                               AS FORWARD_CNT,
            SUM(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%反定型%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%反定%'
                    THEN 1
                    ELSE 0
                END
            )                                               AS REVERSE_CNT,
            SUM(
                CASE
                    WHEN COALESCE(R.REDO, 0) <> 0 THEN 1
                    ELSE 0
                END
            )                                               AS REDO_CNT
        FROM ods_wn_lis.LIS_RESULT R
        WHERE COALESCE(R.LAKE_DEL_FLAG, 0) = 0
        GROUP BY
            R.HOSPITALCODE,
            R.APPLYNO
     ) RES
       ON LIS.HOSPITALCODE = RES.HOSPITALCODE
      AND LIS.APPLYNO      = RES.APPLYNO
LEFT JOIN ods_wn_lis.SYS_DEPT DEPT
       ON LIS.EXECDEPTCODE = DEPT.DEPTCODE
      AND LIS.HOSPITALCODE = DEPT.HOSPITALCODE
INNER JOIN public.basedata_organization bop
       ON LIS.HOSPITALCODE = bop.CODE
WHERE COALESCE(LIS.LAKE_DEL_FLAG, 0) = 0
  -- 仅取血型鉴定类检验申请
  AND (
          LIS.INSTNAME IN ('血型鉴定', '血型检查')
       OR COALESCE(LIS.INSTNAME, '') LIKE '%血型%'
      )
  AND NOT EXISTS (
          SELECT 1
          FROM public.BLD_QCTAG_BG_TYPING E
          WHERE E.BLD_QCTAG_BG_TYPING_ID = LIS.APPLYNO::VARCHAR
            AND E.HOSP_SCOPE_SOID        = bop.ID
            AND E.SYS_SOID               = 'WN_LIS'
      );


-- -----------------------------------------------------------------------------
-- 第二步：更新已存在记录
-- -----------------------------------------------------------------------------
UPDATE public.BLD_QCTAG_BG_TYPING TGT
SET
    BARCODE = COALESCE(LIS.TECHNO::VARCHAR, ''),
    SPECIMEN_ID = LIS.SAMPLECODE,
    SPECIMEN_NO = LIS.SAMPLECODE,
    SPECIMEN_NAME = LIS.SAMPLENAME,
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
        WHEN LIS.WARDORREG = '3' THEN '138140'
        ELSE '138141'
    END,
    ENCOUNTER_TYPE_NO = CASE
        WHEN LIS.WARDORREG = '0' THEN '1'
        WHEN LIS.WARDORREG = '1' THEN '4'
        WHEN LIS.WARDORREG = '2' THEN '2'
        WHEN LIS.WARDORREG = '3' THEN '3'
        ELSE '10'
    END,
    ENCOUNTER_TYPE_NAME = CASE
        WHEN LIS.WARDORREG = '0' THEN '门诊'
        WHEN LIS.WARDORREG = '1' THEN '住院'
        WHEN LIS.WARDORREG = '2' THEN '急诊'
        WHEN LIS.WARDORREG = '3' THEN '体检'
        ELSE '其他'
    END,
    AGE_MONTH = CASE
        WHEN LIS.BIRTHDAY IS NOT NULL
         AND COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME) IS NOT NULL
        THEN (
                 (
                     EXTRACT(YEAR  FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(YEAR  FROM LIS.BIRTHDAY)
                 ) * 12
               + (
                     EXTRACT(MONTH FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(MONTH FROM LIS.BIRTHDAY)
                 )
               - CASE
                     WHEN EXTRACT(DAY FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                        < EXTRACT(DAY FROM LIS.BIRTHDAY)
                     THEN 1
                     ELSE 0
                 END
             )::SMALLINT
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%岁%'
        THEN (COALESCE(LIS.AGE, 0) * 12)::SMALLINT
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%月%'
        THEN COALESCE(LIS.AGE, 0)::SMALLINT
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%天%'
          OR COALESCE(LIS.AGEUNIT, '') LIKE '%日%'
          OR COALESCE(LIS.AGEUNIT, '') LIKE '%周%'
        THEN 0::SMALLINT
        ELSE NULL::SMALLINT
    END,
    GE4M_FLAG = CASE
        WHEN LIS.BIRTHDAY IS NOT NULL
         AND COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME) IS NOT NULL
         AND (
                 (
                     EXTRACT(YEAR  FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(YEAR  FROM LIS.BIRTHDAY)
                 ) * 12
               + (
                     EXTRACT(MONTH FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                   - EXTRACT(MONTH FROM LIS.BIRTHDAY)
                 )
               - CASE
                     WHEN EXTRACT(DAY FROM COALESCE(LIS.SAMPLETIME, LIS.APPLYTIME))
                        < EXTRACT(DAY FROM LIS.BIRTHDAY)
                     THEN 1
                     ELSE 0
                 END
             ) >= 4
        THEN '98175'
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%岁%'
         AND COALESCE(LIS.AGE, 0) >= 1
        THEN '98175'
        WHEN COALESCE(LIS.AGEUNIT, '') LIKE '%月%'
         AND COALESCE(LIS.AGE, 0) >= 4
        THEN '98175'
        ELSE '98176'
    END,
    BG_TYPING_AT = COALESCE(LIS.VERIFYDATE, LIS.FIRSTRESULTTIME, LIS.SAMPLETIME),
    BG_TYPING_DEPT_ID = DEPT.DEPTID::VARCHAR,
    BG_TYPING_DEPT_NO = DEPT.DEPTCODE,
    BG_TYPING_DEPT_NAME = DEPT.DEPTNAME,
    BTY_RECHECK_FLAG = CASE
        WHEN COALESCE(LIS.REDO, 0) <> 0
          OR COALESCE(RES.REDO_CNT, 0) > 0
        THEN '98175'
        ELSE '98176'
    END,
    ABO_FR_TEST_FLAG = CASE
        WHEN COALESCE(RES.FORWARD_CNT, 0) > 0
         AND COALESCE(RES.REVERSE_CNT, 0) > 0
        THEN '98175'
        ELSE '98176'
    END,
    ABO_BLD_TYPE_CODE = CASE
        WHEN RES.ABO_RESULT IS NULL                       THEN '399467538'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('AB', 'AB型') THEN '57608'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('A',  'A型')  THEN '57605'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('B',  'B型')  THEN '57606'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('O',  'O型')  THEN '57607'
        ELSE '57609'
    END,
    ABO_BLD_TYPE_NO = CASE
        WHEN RES.ABO_RESULT IS NULL                       THEN '399467538'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('AB', 'AB型') THEN '57608'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('A',  'A型')  THEN '57605'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('B',  'B型')  THEN '57606'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('O',  'O型')  THEN '57607'
        ELSE '57609'
    END,
    ABO_BLD_TYPE_NAME = CASE
        WHEN RES.ABO_RESULT IS NULL                       THEN '未查'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('AB', 'AB型') THEN 'AB型'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('A',  'A型')  THEN 'A型'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('B',  'B型')  THEN 'B型'
        WHEN UPPER(TRIM(RES.ABO_RESULT)) IN ('O',  'O型')  THEN 'O型'
        ELSE '不详'
    END,
    RHD_BLD_TYPE_CODE = CASE
        WHEN RES.RHD_RESULT IS NULL THEN '136235'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阳%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('+', 'POS', 'POSITIVE', 'D+') THEN '136233'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阴%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('-', 'NEG', 'NEGATIVE', 'D-') THEN '64243'
        ELSE '136234'
    END,
    RHD_BLD_TYPE_NO = CASE
        WHEN RES.RHD_RESULT IS NULL THEN '136235'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阳%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('+', 'POS', 'POSITIVE', 'D+') THEN '136233'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阴%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('-', 'NEG', 'NEGATIVE', 'D-') THEN '64243'
        ELSE '136234'
    END,
    RHD_BLD_TYPE_NAME = CASE
        WHEN RES.RHD_RESULT IS NULL THEN '未查'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阳%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('+', 'POS', 'POSITIVE', 'D+') THEN '阳性'
        WHEN TRIM(RES.RHD_RESULT) LIKE '%阴%'
          OR UPPER(TRIM(RES.RHD_RESULT)) IN ('-', 'NEG', 'NEGATIVE', 'D-') THEN '阴性'
        ELSE '不详'
    END,
    CURRENT_STATUS = '1',
    IS_DEL = 0::SMALLINT,
    MODIFIED_AT = now(),
    LOCAL_TABLE_CREATED_AT = now()
FROM ods_wn_lis.LIS_LIST LIS
LEFT JOIN (
        SELECT
            R.HOSPITALCODE                                  AS HOSPITALCODE,
            R.APPLYNO                                       AS APPLYNO,
            MAX(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%ABO%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%ABO血型%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%血型鉴定%'
                    THEN COALESCE(R.RESULT, R.RESULTCHAR)
                    ELSE NULL
                END
            )                                               AS ABO_RESULT,
            MAX(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%RH%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%Rh%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%RhD%'
                    THEN COALESCE(R.RESULT, R.RESULTCHAR)
                    ELSE NULL
                END
            )                                               AS RHD_RESULT,
            SUM(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%正定型%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%正定%'
                    THEN 1
                    ELSE 0
                END
            )                                               AS FORWARD_CNT,
            SUM(
                CASE
                    WHEN COALESCE(R.ITEMNAME, '') LIKE '%反定型%'
                      OR COALESCE(R.ITEMNAME, '') LIKE '%反定%'
                    THEN 1
                    ELSE 0
                END
            )                                               AS REVERSE_CNT,
            SUM(
                CASE
                    WHEN COALESCE(R.REDO, 0) <> 0 THEN 1
                    ELSE 0
                END
            )                                               AS REDO_CNT
        FROM ods_wn_lis.LIS_RESULT R
        WHERE COALESCE(R.LAKE_DEL_FLAG, 0) = 0
        GROUP BY
            R.HOSPITALCODE,
            R.APPLYNO
     ) RES
       ON LIS.HOSPITALCODE = RES.HOSPITALCODE
      AND LIS.APPLYNO      = RES.APPLYNO
LEFT JOIN ods_wn_lis.SYS_DEPT DEPT
       ON LIS.EXECDEPTCODE = DEPT.DEPTCODE
      AND LIS.HOSPITALCODE = DEPT.HOSPITALCODE
INNER JOIN public.basedata_organization bop
       ON LIS.HOSPITALCODE = bop.CODE
WHERE TGT.SYS_SOID              = 'WN_LIS'
  AND TGT.BLD_QCTAG_BG_TYPING_ID = LIS.APPLYNO::VARCHAR
  AND TGT.HOSP_SCOPE_SOID       = bop.ID
  AND COALESCE(LIS.LAKE_DEL_FLAG, 0) = 0
  AND (
          LIS.INSTNAME IN ('血型鉴定', '血型检查')
       OR COALESCE(LIS.INSTNAME, '') LIKE '%血型%'
      );


-- =============================================================================
-- 字段来源与口径说明
-- =============================================================================
-- 1. 本表为 PL_60805_V24_20240102 新增表，粒度为一次血型鉴定检验申请。
--    主表 ods_wn_lis.LIS_LIST，过滤 INSTNAME 含“血型”（含 '血型鉴定'/'血型检查'）。
-- 2. 结果类字段来源 ods_wn_lis.LIS_RESULT，按 HOSPITALCODE + APPLYNO 汇总：
--    - ABO_RESULT：项目名含 ABO / 血型鉴定 的结果值（RESULT 优先，回退 RESULTCHAR）
--    - RHD_RESULT：项目名含 RH / RhD 的结果值
--    - FORWARD_CNT / REVERSE_CNT：项目名含“正定型”“反定型”的项目计数
--    - REDO_CNT：结果行 REDO 非 0 的计数
-- 3. ABO_BLD_TYPE_*：按术语 12635 映射
--    57605:A型, 57606:B型, 57607:O型, 57608:AB型, 57609:不详, 399467538:未查；
--    无结果记录 → 未查；有结果但无法归入 A/B/O/AB → 不详。
-- 4. RHD_BLD_TYPE_*：按术语 12668 映射
--    64243:阴性, 136233:阳性, 136234:不详, 136235:未查；
--    结果含“阳”或 +/POS 判阳性，含“阴”或 -/NEG 判阴性。
-- 5. ABO_FR_TEST_FLAG（ABO 正反定型联合检测标志）：
--    同一申请下同时存在“正定型”与“反定型”结果项目判为 98175(是)，否则 98176(否)。
--    风险提示：源库当前为空，未能核实该院 LIS_RESULT.ITEMNAME 是否使用
--            “正定型/反定型”中文命名；若使用 ITEMCODE 编码，需替换为编码白名单。
-- 6. BTY_RECHECK_FLAG（血型复查标志）：
--    LIS_LIST.REDO 非 0（申请级重做）或 LIS_RESULT.REDO 非 0（结果级复查）判为是。
-- 7. AGE_MONTH / GE4M_FLAG（采集时月龄及满 4 月标志）：
--    优先用 BIRTHDAY 与 SAMPLETIME（回退 APPLYTIME）计算整月差（未满整月不进位）；
--    出生日期缺失时用 LIS 登记 AGE + AGEUNIT 换算；均不可得时 AGE_MONTH 为空、
--    GE4M_FLAG 取 98176(否) 以避免虚报满 4 月。
--    业务含义：满 4 月龄患者才需做 ABO 反定型，供下游 dws_bld_bty_caliber_d 使用。
-- 8. BLD_DONOR_FLAG / RECIPIENT_FLAG：与 BLD_QCTAG_SAMPLE 同口径，
--    依据 SAMPLENAME / COLLECTSOURCE 是否含“血袋/供血者/献血”判定，两者互斥。
-- 9. BG_TYPING_AT 取 VERIFYDATE（审核出结果时间），回退 FIRSTRESULTTIME、SAMPLETIME。
--    BG_TYPING_DEPT_* 取 LIS 执行科室（SYS_DEPT 按 DEPTCODE + HOSPITALCODE 关联）。
-- 10. 幂等策略：INSERT 用 NOT EXISTS 防重（BLD_QCTAG_BG_TYPING_ID + HOSP_SCOPE_SOID
--     + SYS_SOID），UPDATE 刷新已存在记录，可反复执行。
-- 11. 未使用 SELECT *，所有字段显式列出并逐字段换行注释。
-- =============================================================================
