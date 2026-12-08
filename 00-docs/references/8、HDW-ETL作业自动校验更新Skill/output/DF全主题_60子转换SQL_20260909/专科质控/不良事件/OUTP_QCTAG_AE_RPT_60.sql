-- group: QC-不良事件 
-- job_id: 501217737788876803 
-- job_name: OUTP_QCTAG_AE_RPT 
-- job_update_time: 2026-06-24 20:40:37 
-- exported_at: 2026-07-07T10:28:05 
-- ============================================================================  
-- OUTP_QCTAG_AE_RPT 不良事件报告(非护理专业) 数据抽取SQL  
-- 数据库：PostgreSQL | 创建：2026-05-25 | 修复：2026-06-13 
-- 说明：  
--   - 源表：AERS_EVENT + AERS_EVENTITEM + AERS_EVENT_LITIGANT  
--   - 逻辑主键：OUTP_AE_RPT_ID（E.ID）  
--   - FLAG 字段：VARCHAR(8) 枚举 98175=是 / 98176=否  
--   - 仅门诊数据：E.BRJZXS = '0'  
--   - 修复：E.SJEJLX 是 numeric 类型，直接处理 NULL 
-- ============================================================================  
SET 
  search_path TO ods, 
  tmp, 
  public; 
 
-- ============================================================================ 
-- Step 1: 创建临时主表，抽取源数据 
-- ============================================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_outp_qctag_ae_rpt_main; 
 
CREATE TABLE 
  tmp.tmp_outp_qctag_ae_rpt_main AS 
SELECT 
  DISTINCT E.ID AS OUTP_AE_RPT_ID 
FROM 
  ods_blsj.AERS_EVENT E 
  LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX 
WHERE 
  E.BRJZXS:: text = '0' 
  AND ( 
    E.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME} 
    OR EI.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME} 
  ); 
 
-- ============================================================================ 
-- Step 2: 创建数据临时表 
-- ============================================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_outp_qctag_ae_rpt; 
 
CREATE TABLE 
  IF NOT EXISTS tmp.tmp_outp_qctag_ae_rpt ( 
    OUTP_AE_RPT_ID varchar(64) NOT NULL, 
    ENCOUNTER_ID varchar(64) NULL, 
    ENCOUNTER_TYPE_CODE varchar(64) NULL, 
    ENCOUNTER_TYPE_NO varchar(64) NULL, 
    ENCOUNTER_TYPE_NAME varchar(128) NULL, 
    PERSON_ID varchar(64) NULL, 
    FULL_NAME varchar(128) NULL, 
    GENDER_CODE varchar(64) NULL, 
    GENDER_NO varchar(64) NULL, 
    GENDER_NAME varchar(128) NULL, 
    AE_MAIN_ID varchar(64) NULL, 
    EVENT_DEPT_ID varchar(64) NULL, 
    EVENT_DEPT_NO varchar(32) NULL, 
    EVENT_DEPT_NAME varchar(64) NULL, 
    EVENT_WARD_ID varchar(64) NULL, 
    EVENT_WARD_NO varchar(32) NULL, 
    EVENT_WARD_NAME varchar(64) NULL, 
    EVENT_AT TIMESTAMP NULL, 
    EVENT_PLACE varchar(128) NULL, 
    EVENT_SUBJECT varchar(256) NULL, 
    AE_TYPE_NO varchar(64) NULL, 
    AE_TYPE_NAME varchar(128) NULL, 
    EVENT_LEVEL_NO varchar(64) NULL, 
    EVENT_LEVEL_NAME varchar(128) NULL, 
    EVENT_SEVERITY_NO varchar(64) NULL, 
    EVENT_SEVERITY_NAME varchar(128) NULL, 
    RPT_BY_NO varchar(16) NULL, 
    RPT_BY_NAME varchar(64) NULL, 
    RPT_BY_DEPT_NO varchar(16) NULL, 
    RPT_BY_DEPT_NAME varchar(64) NULL, 
    PARTY_BY_FLAG varchar(8) NULL, 
    ANON_RPT_FLAG varchar(8) NULL, 
    PROACT_RPT_FLAG varchar(8) NULL, 
    PARTY_BY_NO varchar(64) NULL, 
    PARTY_BY_NAME varchar(64) NULL, 
    PARTY_BY_TITLE_NO varchar(16) NULL, 
    PARTY_BY_TITLE_NAME varchar(32) NULL, 
    PARTY_BY_DEPT_NO varchar(16) NULL, 
    PARTY_BY_DEPT_NAME varchar(32) NULL, 
    OUTP_FLAG varchar(8) NULL, 
    EMER_FLAG varchar(8) NULL, 
    IV_ADR_FLAG varchar(8) NULL, 
    AE_NTR_CATEGORY_FLAG varchar(8) NULL, 
    PN_AE_SOURCE_FLAG varchar(8) NULL, 
    EN_AE_SOURCE_FLAG varchar(8) NULL, 
    DN_AE_SOURCE_FLAG varchar(8) NULL, 
    MAE_FLAG varchar(8) NULL, 
    MED_ERROR_FLAG varchar(8) NULL, 
    MED_NCC_MERP_CODE varchar(64) NULL, 
    MED_NCC_MERP_NO varchar(64) NULL, 
    MED_NCC_MERP_NAME varchar(128) NULL, 
    MED_ERROR_CI_FLAG varchar(8) NULL, 
    MAE_SER_ADR_FLAG varchar(8) NULL,
	IOL_AE_FLAG VARCHAR(8),	
    CURRENT_STATUS varchar(64) NULL, 
    HOSP_SCOPE_SOID varchar(64) NOT NULL, 
    HOSPITAL_SOID varchar(64) NULL, 
    SYS_SOID varchar(64) NOT NULL, 
    IS_DEL SMALLINT NULL, 
    CREATED_AT TIMESTAMP NULL, 
    MODIFIED_AT TIMESTAMP NULL, 
    LAKE_MODIFIED_AT TIMESTAMP NULL 
  ); 
 
-- ============================================================================ 
-- Step 3: 插入数据到临时表 
-- ============================================================================ 
INSERT INTO 
  tmp.tmp_outp_qctag_ae_rpt ( 
    OUTP_AE_RPT_ID, 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    AE_MAIN_ID, 
    EVENT_DEPT_ID, 
    EVENT_DEPT_NO, 
    EVENT_DEPT_NAME, 
    EVENT_WARD_ID, 
    EVENT_WARD_NO, 
    EVENT_WARD_NAME, 
    EVENT_AT, 
    EVENT_PLACE, 
    EVENT_SUBJECT, 
    AE_TYPE_NO, 
    AE_TYPE_NAME, 
    EVENT_LEVEL_NO, 
    EVENT_LEVEL_NAME, 
    EVENT_SEVERITY_NO, 
    EVENT_SEVERITY_NAME, 
    RPT_BY_NO, 
    RPT_BY_NAME, 
    RPT_BY_DEPT_NO, 
    RPT_BY_DEPT_NAME, 
    PARTY_BY_FLAG, 
    ANON_RPT_FLAG, 
    PROACT_RPT_FLAG, 
    PARTY_BY_NO, 
    PARTY_BY_NAME, 
    PARTY_BY_TITLE_NO, 
    PARTY_BY_TITLE_NAME, 
    PARTY_BY_DEPT_NO, 
    PARTY_BY_DEPT_NAME, 
    OUTP_FLAG, 
    EMER_FLAG, 
    IV_ADR_FLAG, 
    AE_NTR_CATEGORY_FLAG, 
    PN_AE_SOURCE_FLAG, 
    EN_AE_SOURCE_FLAG, 
    DN_AE_SOURCE_FLAG, 
    MAE_FLAG, 
    MED_ERROR_FLAG, 
    MED_NCC_MERP_CODE, 
    MED_NCC_MERP_NO, 
    MED_NCC_MERP_NAME, 
    MED_ERROR_CI_FLAG, 
    MAE_SER_ADR_FLAG,
	IOL_AE_FLAG,
    CURRENT_STATUS, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    LAKE_MODIFIED_AT 
  ) 
SELECT 
  E.ID AS OUTP_AE_RPT_ID, 
  E.ZYH AS ENCOUNTER_ID, 
  CASE 
    E.BRJZXS 
    WHEN '0' THEN '138138' 
    WHEN '3' THEN '138139' 
    WHEN '1' THEN '145235' 
    ELSE '138141' 
  END AS ENCOUNTER_TYPE_CODE, 
  CASE 
    E.BRJZXS 
    WHEN '0' THEN '1' 
    WHEN '3' THEN '2' 
    WHEN '1' THEN '4' 
    ELSE '' 
  END AS ENCOUNTER_TYPE_NO, 
  CASE 
    E.BRJZXS 
    WHEN '0' THEN '门诊' 
    WHEN '1' THEN '住院' 
    WHEN '3' THEN '急诊' 
    ELSE '其他' 
  END AS ENCOUNTER_TYPE_NAME, 
  E.PATID AS PERSON_ID, 
  E.BRXM AS FULL_NAME, 
  '' AS GENDER_CODE, 
  CASE 
    E.BRXB 
    WHEN '1' THEN '1' 
    WHEN '2' THEN '2' 
    ELSE '3' 
  END AS GENDER_NO, 
  CASE 
    E.BRXB 
    WHEN '1' THEN '男' 
    WHEN '2' THEN '女' 
    ELSE '未知' 
  END AS GENDER_NAME, 
  E.ID AS AE_MAIN_ID, 
  '' AS EVENT_DEPT_ID, 
  COALESCE(E.SJFSKSDM, E.SBRKSDM) AS EVENT_DEPT_NO, 
  COALESCE(E.SJFSKS, E.SBRKS) AS EVENT_DEPT_NAME, 
  '' AS EVENT_WARD_ID, 
  COALESCE(E.SJFSBQDM, E.SBRBQDM) AS EVENT_WARD_NO, 
  COALESCE(E.SJFSBQ, E.SBRBQ) AS EVENT_WARD_NAME, 
  NULLIF(E.FSRQ, ''):: timestamp AS EVENT_AT, 
  '' AS EVENT_PLACE, 
  EI.THEME AS EVENT_SUBJECT, 
  EI.ID AS AE_TYPE_NO, 
  EI.NAME AS AE_TYPE_NAME, 
  '0' || E.HSZSJDJ AS EVENT_LEVEL_NO, 
  CASE 
    E.HSZSJDJ 
    WHEN '1' THEN 'Ⅰ类事件(警告事件)' 
    WHEN '2' THEN 'Ⅱ类事件(有后果事件)' 
    WHEN '3' THEN 'Ⅲ类事件(无后果事件)' 
    WHEN '4' THEN 'Ⅳ类事件(隐患事件)' 
    ELSE '' 
  END AS EVENT_LEVEL_NAME, 
  CASE 
    E.SJYZCD 
    WHEN '9' THEN '1' 
    WHEN '8' THEN '2' 
    WHEN '7' THEN '3' 
    WHEN '6' THEN '4' 
    WHEN '5' THEN '5' 
    WHEN '4' THEN '6' 
    WHEN '3' THEN '6' 
    WHEN '2' THEN '6' 
    WHEN '1' THEN '7' 
    ELSE '' 
  END AS EVENT_SEVERITY_NO, 
  CASE 
    E.SJYZCD 
    WHEN '1' THEN 'A级：客观环境或条件可能引发不良事件（不良事件隐患）' 
    WHEN '2' THEN 'B级：不良事件发生但未累及患者' 
    WHEN '3' THEN 'C级：不良事件累及到患者但没有造成伤害' 
    WHEN '4' THEN 'D级：不良事件累及到患者需要进行监测以确保患者不被伤害，或需通过干预阻止伤害发生' 
    WHEN '5' THEN 'E级：不良事件造成患者暂时性伤害并需要进行治疗或干预' 
    WHEN '6' THEN 'F级：不良事件造成患者暂时性伤害并需要住院或延长住院时间' 
    WHEN '7' THEN 'G级：不良事件造成患者永久性伤害' 
    WHEN '8' THEN 'H级：不良事件发生并导致患者需要治疗挽救生命' 
    WHEN '9' THEN 'I级：不良事件发生导致患者死亡' 
    ELSE '' 
  END AS EVENT_SEVERITY_NAME, 
  E.SBRID AS RPT_BY_NO, 
  E.SBRXM AS RPT_BY_NAME, 
  E.SBRKS AS RPT_BY_DEPT_NO, 
  '' AS RPT_BY_DEPT_NAME, 
  CASE 
    WHEN E.SFWDSR = '1' THEN '98175' 
    ELSE '98176' 
  END AS PARTY_BY_FLAG, 
  CASE 
    WHEN E.NMSBBZ = '1' THEN '98175' 
    ELSE '98176' 
  END AS ANON_RPT_FLAG, 
  CASE 
    WHEN E.SFZDSB = '1' THEN '98175' 
    ELSE '98176' 
  END AS PROACT_RPT_FLAG, 
  LITIGANT.DSRID AS PARTY_BY_NO, 
  LITIGANT.DSRXM AS PARTY_BY_NAME, 
  LITIGANT.DSRZCDM AS PARTY_BY_TITLE_NO, 
  LITIGANT.DSRZC AS PARTY_BY_TITLE_NAME, 
  LITIGANT.DSRKSDM AS PARTY_BY_DEPT_NO, 
  LITIGANT.DSRKS AS PARTY_BY_DEPT_NAME, 
  CASE 
    WHEN EI.NAME LIKE '%门诊%' THEN '98175' 
    ELSE '98176' 
  END AS OUTP_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%急诊%' THEN '98175' 
    ELSE '98176' 
  END AS EMER_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%静脉%' 
    OR EI.NAME LIKE '%输液%' 
    OR EI.NAME LIKE '%给药%' THEN '98175' 
    ELSE '98176' 
  END AS IV_ADR_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%营养%' THEN '98175' 
    ELSE '98176' 
  END AS AE_NTR_CATEGORY_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%肠外营养%' THEN '98175' 
    ELSE '98176' 
  END AS PN_AE_SOURCE_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%肠内营养%' THEN '98175' 
    ELSE '98176' 
  END AS EN_AE_SOURCE_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%膳食%' THEN '98175' 
    ELSE '98176' 
  END AS DN_AE_SOURCE_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%药品不良反应%' THEN '98175' 
    ELSE '98176' 
  END AS MAE_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%用药错误%' THEN '98175' 
    ELSE '98176' 
  END AS MED_ERROR_FLAG, 
  '' AS MED_NCC_MERP_CODE, 
  '' AS MED_NCC_MERP_NO, 
  '' AS MED_NCC_MERP_NAME, 
  CASE 
    WHEN EI.NAME LIKE '%用药错误%' 
    AND ( 
      EI.NAME LIKE '%C级%' 
      OR EI.NAME LIKE '%D级%' 
    ) THEN '98175' 
    ELSE '98176' 
  END AS MED_ERROR_CI_FLAG, 
  CASE 
    WHEN EI.NAME LIKE '%严重%ADR%' 
    OR EI.NAME LIKE '%新的%ADR%' THEN '98175' 
    ELSE '98176' 
  END AS MAE_SER_ADR_FLAG,
CASE WHEN COALESCE(EI.NAME, '') LIKE '%互联网%' OR COALESCE(EI.THEME, '') LIKE '%互联网%' OR COALESCE(E.SJZT, '') LIKE '%互联网%' OR COALESCE(E.SJZYBX, '') LIKE '%互联网%' OR COALESCE(E.SJFSYY, '') LIKE '%互联网%' OR COALESCE(E.JGMS, '') LIKE '%互联网%' THEN '98175' ELSE '98176' END AS IOL_AE_FLAG, -- 互联网诊疗不良事件标志 / 
  '1' AS CURRENT_STATUS, 
  COALESCE(BO.id, COALESCE(YY.SOID, '1')) AS HOSP_SCOPE_SOID, 
  COALESCE(BO.id, COALESCE(YY.SOID, '1')) AS HOSPITAL_SOID, 
  'AERS' AS SYS_SOID, 
  0 AS IS_DEL, 
  now() AS CREATED_AT, 
  now() AS MODIFIED_AT, 
  E.lake_modified_at:: TIMESTAMP AS LAKE_MODIFIED_AT 
FROM 
  tmp.tmp_outp_qctag_ae_rpt_main main 
  INNER JOIN ods_blsj.AERS_EVENT E ON main.OUTP_AE_RPT_ID = E.ID 
  LEFT JOIN ods_blsj.AERS_EVENTITEM EI ON EI.ID = E.SJEJLX 
  LEFT JOIN ods_blsj.AERS_YYDMK YY ON E.YYDM = YY.YYDM 
  LEFT JOIN ( 
    SELECT 
      DISTINCT ON (EVENTID) * 
    FROM 
      ods_blsj.AERS_EVENT_LITIGANT 
    ORDER BY 
      EVENTID, 
      ID 
  ) LITIGANT ON E.ID = LITIGANT.EVENTID 
  LEFT JOIN public.basedata_organization BO ON COALESCE(YY.SOID, '1') = BO.code 
  AND BO.is_del = '0' 
WHERE 
  E.BRJZXS:: text = '0'; 
 
-- ============================================================================ 
-- Step 4: 删除目标表中已存在的记录 
-- ============================================================================ 
DELETE FROM 
  public.OUTP_QCTAG_AE_RPT T USING tmp.tmp_outp_qctag_ae_rpt D 
WHERE 
  T.OUTP_AE_RPT_ID = D.OUTP_AE_RPT_ID 
  AND T.SYS_SOID = D.SYS_SOID 
  AND T.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID; 
 
-- ============================================================================ 
-- Step 5: 全量插入新记录 
-- ============================================================================ 
INSERT INTO 
  public.OUTP_QCTAG_AE_RPT ( 
    OUTP_AE_RPT_ID, 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    AE_MAIN_ID, 
    EVENT_DEPT_ID, 
    EVENT_DEPT_NO, 
    EVENT_DEPT_NAME, 
    EVENT_WARD_ID, 
    EVENT_WARD_NO, 
    EVENT_WARD_NAME, 
    EVENT_AT, 
    EVENT_PLACE, 
    EVENT_SUBJECT, 
    AE_TYPE_NO, 
    AE_TYPE_NAME, 
    EVENT_LEVEL_NO, 
    EVENT_LEVEL_NAME, 
    EVENT_SEVERITY_NO, 
    EVENT_SEVERITY_NAME, 
    RPT_BY_NO, 
    RPT_BY_NAME, 
    RPT_BY_DEPT_NO, 
    RPT_BY_DEPT_NAME, 
    PARTY_BY_FLAG, 
    ANON_RPT_FLAG, 
    PROACT_RPT_FLAG, 
    PARTY_BY_NO, 
    PARTY_BY_NAME, 
    PARTY_BY_TITLE_NO, 
    PARTY_BY_TITLE_NAME, 
    PARTY_BY_DEPT_NO, 
    PARTY_BY_DEPT_NAME, 
    OUTP_FLAG, 
    EMER_FLAG, 
    IV_ADR_FLAG, 
    AE_NTR_CATEGORY_FLAG, 
    PN_AE_SOURCE_FLAG, 
    EN_AE_SOURCE_FLAG, 
    DN_AE_SOURCE_FLAG, 
    MAE_FLAG, 
    MED_ERROR_FLAG, 
    MED_NCC_MERP_CODE, 
    MED_NCC_MERP_NO, 
    MED_NCC_MERP_NAME, 
    MED_ERROR_CI_FLAG, 
    MAE_SER_ADR_FLAG,
	IOL_AE_FLAG,
    CURRENT_STATUS, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    LOCAL_TABLE_CREATED_AT, 
    SOURCE_TABLE_CREATED_AT 
  ) 
SELECT 
  OUTP_AE_RPT_ID, 
  ENCOUNTER_ID, 
  ENCOUNTER_TYPE_CODE, 
  ENCOUNTER_TYPE_NO, 
  ENCOUNTER_TYPE_NAME, 
  PERSON_ID, 
  FULL_NAME, 
  GENDER_CODE, 
  GENDER_NO, 
  GENDER_NAME, 
  AE_MAIN_ID, 
  EVENT_DEPT_ID, 
  EVENT_DEPT_NO, 
  EVENT_DEPT_NAME, 
  EVENT_WARD_ID, 
  EVENT_WARD_NO, 
  EVENT_WARD_NAME, 
  EVENT_AT, 
  EVENT_PLACE, 
  EVENT_SUBJECT, 
  AE_TYPE_NO, 
  AE_TYPE_NAME, 
  EVENT_LEVEL_NO, 
  EVENT_LEVEL_NAME, 
  EVENT_SEVERITY_NO, 
  EVENT_SEVERITY_NAME, 
  RPT_BY_NO, 
  RPT_BY_NAME, 
  RPT_BY_DEPT_NO, 
  RPT_BY_DEPT_NAME, 
  PARTY_BY_FLAG, 
  ANON_RPT_FLAG, 
  PROACT_RPT_FLAG, 
  PARTY_BY_NO, 
  PARTY_BY_NAME, 
  PARTY_BY_TITLE_NO, 
  PARTY_BY_TITLE_NAME, 
  PARTY_BY_DEPT_NO, 
  PARTY_BY_DEPT_NAME, 
  OUTP_FLAG, 
  EMER_FLAG, 
  IV_ADR_FLAG, 
  AE_NTR_CATEGORY_FLAG, 
  PN_AE_SOURCE_FLAG, 
  EN_AE_SOURCE_FLAG, 
  DN_AE_SOURCE_FLAG, 
  MAE_FLAG, 
  MED_ERROR_FLAG, 
  MED_NCC_MERP_CODE, 
  MED_NCC_MERP_NO, 
  MED_NCC_MERP_NAME, 
  MED_ERROR_CI_FLAG, 
  MAE_SER_ADR_FLAG,
  IOL_AE_FLAG,
  CURRENT_STATUS, 
  HOSP_SCOPE_SOID, 
  HOSPITAL_SOID, 
  SYS_SOID, 
  IS_DEL, 
  NOW() AS CREATED_AT, 
  NOW() AS MODIFIED_AT, 
  CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT, 
  D.LAKE_MODIFIED_AT AS SOURCE_TABLE_CREATED_AT 
FROM 
  tmp.tmp_outp_qctag_ae_rpt D; 
 
-- ============================================================================ 
-- Step 6: 清理临时表 
-- ============================================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_outp_qctag_ae_rpt; 
 
DROP TABLE 
  IF EXISTS tmp.tmp_outp_qctag_ae_rpt_main;