-- 从输血系统表查询数据，插入到BLD_QCTAG_DISPENSE表
INSERT INTO public.BLD_QCTAG_DISPENSE (
    BLD_DISPENSE_ID,
    PERSON_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    RECHECK_FLAG,
    RECHECK_PASS_FLAG,
    RECHECK_AT,
    BLD_CROSSMATCHING_TEST_FLAG,
    BLD_CROSSMATCHING_TEST_AT,
    BLD_DISP_AT,
    COMPONENT_CODE,
    COMPONENT_NO,
    COMPONENT_NAME,
    BLD_DISPENSE_UNIT_QTY,
    BLD_DISPENSE_ML_VOL,
    BLD_RECEIVE_AT,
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
   --XK.serialno::VARCHAR AS BLD_DISPENSE_ID,
	prod.serialno::VARCHAR AS BLD_DISPENSE_ID,
    XK.PATIENTID AS PERSON_ID,
    XK.CURENO AS ENCOUNTER_ID,
    CASE
        WHEN XK.WARDORREG = '0' THEN '138138'
        WHEN XK.WARDORREG = '1' THEN '145235'
        WHEN XK.WARDORREG = '2' THEN '138139'
        ELSE '138141'
        END AS ENCOUNTER_TYPE_CODE,
    CASE
        WHEN XK.WARDORREG = '0' THEN '1'
        WHEN XK.WARDORREG = '1' THEN '4'
        WHEN XK.WARDORREG = '2' THEN '2'
        ELSE '10'
        END AS ENCOUNTER_TYPE_NO,
    CASE
        WHEN XK.WARDORREG = '0' THEN '门诊'
        WHEN XK.WARDORREG = '1' THEN '住院'
        WHEN XK.WARDORREG = '2' THEN '急诊'
        ELSE '其他'
        END AS ENCOUNTER_TYPE_NAME,
    case when XK.REVERIFYCODE is null  then '98176'else '98175'end AS RECHECK_FLAG,
    '98175' AS RECHECK_PASS_FLAG,
    null AS RECHECK_AT,
    case when XK.LISTTYPE ='1'  then '98176' else '98175'end  AS BLD_CROSSMATCHING_TEST_FLAG,
    prod.CROSSCONFIGTIME AS BLD_CROSSMATCHING_TEST_AT,
    prod.SENDBLOODTIME AS BLD_DISP_AT,
    prod.componentcode AS COMPONENT_CODE,
    prod.componentcode AS COMPONENT_NO,
    COALESCE(BLOODDIC.bloodbreedname, '') AS COMPONENT_NAME,
    inout.amount AS BLD_DISPENSE_UNIT_QTY,
    inout.mlamount AS BLD_DISPENSE_ML_VOL,
    prod.takebloodftime AS BLD_RECEIVE_AT,
    '1' AS CURRENT_STATUS,
    bop.id AS HOSP_SCOPE_SOID,
    bop.id AS HOSPITAL_SOID,
    'WN_LIS' AS SYS_SOID,
    0 AS IS_DEL,
    now() AS CREATED_AT,
    now() AS MODIFIED_AT,
    now() AS LOCAL_TABLE_CREATED_AT
FROM ods_wn_lis.XK_LIST XK
         INNER JOIN ods_wn_lis.xk_provideblood prod ON XK.applyno = prod.applyno
         INNER JOIN ods_wn_lis.xk_bloodinout inout ON inout.bloodinoutid = prod.bloodinoutid
         LEFT JOIN ods_wn_lis.XK_BLOODBREEDDIC BLOODDIC ON inout.bloodbreedid = BLOODDIC.bloodbreedid
         INNER JOIN public.basedata_organization bop ON XK.hospitalcode = bop.CODE
WHERE NOT EXISTS (
    SELECT 1 FROM public.BLD_QCTAG_DISPENSE E
    --WHERE E.BLD_DISPENSE_ID = XK.serialno::VARCHAR
    where E.BLD_DISPENSE_ID = prod.serialno::VARCHAR
      AND E.HOSP_SCOPE_SOID = bop.id
      --AND E.HOSPITAL_SOID = bop.CODE
      AND E.SYS_SOID = 'WN_LIS'
);



-- 更新已存在的记录
-- 更新已存在的记录
UPDATE public.BLD_QCTAG_DISPENSE TGT
SET
    PERSON_ID = XK.PATIENTID,
    ENCOUNTER_ID = XK.CURENO,
    ENCOUNTER_TYPE_CODE = CASE
                              WHEN XK.WARDORREG = '0' THEN '138138'
                              WHEN XK.WARDORREG = '1' THEN '145235'
                              WHEN XK.WARDORREG = '2' THEN '138139'
ELSE '138141'
END,
    ENCOUNTER_TYPE_NO = CASE
                            WHEN XK.WARDORREG = '0' THEN '1'
                            WHEN XK.WARDORREG = '1' THEN '4'
                            WHEN XK.WARDORREG = '2' THEN '2'
ELSE '10'
END,
    ENCOUNTER_TYPE_NAME = CASE
                              WHEN XK.WARDORREG = '0' THEN '门诊'
                              WHEN XK.WARDORREG = '1' THEN '住院'
                              WHEN XK.WARDORREG = '2' THEN '急诊'
ELSE '其他'
END,
    RECHECK_FLAG = CASE WHEN XK.REVERIFYCODE IS NULL THEN '98176' ELSE '98175' END,
    RECHECK_PASS_FLAG = '98175',
    RECHECK_AT = NULL,
    BLD_CROSSMATCHING_TEST_FLAG = CASE WHEN XK.LISTTYPE = '1' THEN '98176' ELSE '98175' END,
    BLD_CROSSMATCHING_TEST_AT = prod.CROSSCONFIGTIME,
    BLD_DISP_AT = prod.SENDBLOODTIME,
    COMPONENT_CODE = prod.componentcode,
    COMPONENT_NO = prod.componentcode,
    COMPONENT_NAME = COALESCE(BLOODDIC.bloodbreedname, ''),
    BLD_DISPENSE_UNIT_QTY = inout.amount,
    BLD_DISPENSE_ML_VOL = inout.mlamount,
    BLD_RECEIVE_AT = prod.takebloodftime,
    CURRENT_STATUS = '1',
    IS_DEL = 0,
    MODIFIED_AT = now(),
    LOCAL_TABLE_CREATED_AT=now()
FROM ods_wn_lis.XK_LIST XK
         INNER JOIN ods_wn_lis.xk_provideblood prod ON XK.applyno = prod.applyno
         INNER JOIN ods_wn_lis.xk_bloodinout inout ON prod.bloodinoutid = inout.bloodinoutid
         LEFT JOIN ods_wn_lis.XK_BLOODBREEDDIC BLOODDIC ON inout.bloodbreedid = BLOODDIC.bloodbreedid
         INNER JOIN public.basedata_organization bop ON XK.hospitalcode = bop.CODE --AND bop.PARENT_ID IS NOT NULL
WHERE TGT.SYS_SOID = 'WN_LIS'
  --AND TGT.BLD_DISPENSE_ID = XK.serialno::VARCHAR
  and  TGT.BLD_DISPENSE_ID =prod.serialno::VARCHAR
  AND TGT.HOSP_SCOPE_SOID = bop.id
  --AND TGT.HOSPITAL_SOID = bop.CODE
  ;
