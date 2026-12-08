-- group: QC-产科专业 
-- job_id: 500795463046785029 
-- job_name: OBS_QCTAG_NEO_REC_60 
-- job_update_time: 2026-06-24 20:41:36 
-- exported_at: 2026-07-07T10:28:04 
-- OBS_QCTAG_NEO_REC 
-- 产科分娩_新生儿记录表抽取脚本 
-- 源库：HOSPITAL_HDW_GA2601.ods 
-- 目标库：HOSPITAL_HDW_GA2601.public 
-- 新生儿来源：INPAT_OBS_DLVR_FETUS，Apgar 来源：NEWBORN_APGAR 
-- flag字段值域：98175=是，98176=否 
DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_main; 

CREATE TABLE 
  tmp.tmp_obs_qctag_neo_rec_main ( 
    encounter_id NUMERIC(19, 0), 
    person_id NUMERIC(19, 0), 
    hospital_soid NUMERIC(19, 0), 
    target_encounter_id VARCHAR(64), 
    target_hospital_soid VARCHAR(64), 
    target_hosp_scope_soid VARCHAR(64), 
    target_sys_soid VARCHAR(64) 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_neo_rec_main ( 
    encounter_id, 
    person_id, 
    hospital_soid, 
    target_encounter_id, 
    target_hospital_soid, 
    target_hosp_scope_soid, 
    target_sys_soid 
  ) 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpat_obs_delivery od ON ie.encounter_id = od.encounter_id 
  AND ie.hospital_soid = od.hospital_soid 
  LEFT JOIN ods_win60.inpat_obs_dlvr_fetus ft ON od.inpat_obs_delivery_id = ft.inpat_obs_delivery_id 
  AND od.hospital_soid = ft.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  od.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR ft.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpat_encounter_maternity mat ON ie.encounter_id = mat.encounter_id 
  AND ie.hospital_soid = mat.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  mat.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpat_obs_delivery od ON ie.encounter_id = od.encounter_id 
  AND ie.hospital_soid = od.hospital_soid 
  INNER JOIN ods_win60.inpat_obs_dlvr_fetus ft ON od.inpat_obs_delivery_id = ft.inpat_obs_delivery_id 
  AND od.hospital_soid = ft.hospital_soid 
  INNER JOIN ods_win60.newborn_apgar ap ON ft.encounter_id = ap.encounter_id 
  AND ft.hospital_soid = ap.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  od.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR ft.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR ap.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

CREATE INDEX idx_tmp_obs_qctag_neo_rec_main_key ON tmp.tmp_obs_qctag_neo_rec_main( 
  encounter_id, 
  target_sys_soid, 
  target_hosp_scope_soid 
); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_01_base; 

CREATE TABLE 
  tmp.tmp_obs_qctag_neo_rec_01_base ( 
    ENCOUNTER_ID VARCHAR(64), 
    ENCOUNTER_TYPE_CODE VARCHAR(64), 
    ENCOUNTER_TYPE_NO VARCHAR(64), 
    ENCOUNTER_TYPE_NAME VARCHAR(128), 
    PERSON_ID VARCHAR(64), 
    NEWBORN_SNO SMALLINT, 
    FULL_NAME VARCHAR(128), 
    STAT_DATE DATE, 
    DEPT_ID VARCHAR(64), 
    DEPT_NO VARCHAR(32), 
    DEPT_NAME VARCHAR(64), 
    BIRTH_AT TIMESTAMP, 
    BIRTH_WEIGHT NUMERIC(9, 2), 
    GEST_WK_BIRTH SMALLINT, 
    GENDER_CODE VARCHAR(64), 
    GENDER_NO VARCHAR(32), 
    GENDER_NAME VARCHAR(64), 
    LIVE_BIRTH_SRC_FLAG SMALLINT, 
    HOSPITAL_AREA_ID VARCHAR(64), 
    HOSPITAL_AREA_NO VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    HOSPITAL_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    IS_DEL SMALLINT, 
    SOURCE_TABLE_CREATED_AT VARCHAR(64) 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_neo_rec_01_base ( 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    NEWBORN_SNO, 
    FULL_NAME, 
    STAT_DATE, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    BIRTH_AT, 
    BIRTH_WEIGHT, 
    GEST_WK_BIRTH, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    LIVE_BIRTH_SRC_FLAG, 
    HOSPITAL_AREA_ID, 
    HOSPITAL_AREA_NO, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    SOURCE_TABLE_CREATED_AT 
  ) 
SELECT 
  m.target_encounter_id AS ENCOUNTER_ID, 
  ie.encounter_type_code:: VARCHAR AS ENCOUNTER_TYPE_CODE, 
  et_vs.value_no AS ENCOUNTER_TYPE_NO, 
  et_vs.value_desc AS ENCOUNTER_TYPE_NAME, 
  m.person_id:: VARCHAR AS PERSON_ID, 
  ROW_NUMBER() OVER ( 
    PARTITION BY 
      m.target_encounter_id, 
      m.target_sys_soid, 
      m.target_hosp_scope_soid 
    ORDER BY 
      ft.inpat_obs_dlvr_fetus_id 
  ):: SMALLINT AS NEWBORN_SNO, 
  COALESCE(ft.fetus_name, ie.full_name) AS FULL_NAME, 
  COALESCE( 
    ft.fetus_delivery_at, 
    ie.discharged_from_hospital_at 
  ):: DATE AS STAT_DATE, 
  ie.current_dept_id:: VARCHAR AS DEPT_ID, 
  org_dept.org_no AS DEPT_NO, 
  COALESCE(org_dept.org_name, ie.current_dept_name) AS DEPT_NAME, 
  ft.fetus_delivery_at AS BIRTH_AT, 
  ft.birth_weight:: NUMERIC(9, 2) AS BIRTH_WEIGHT, 
  CASE 
    WHEN COALESCE( 
      mat.gestation_week, 
      td.gestation_week, 
      mat.gestational_age 
    ) BETWEEN 20 AND 45 THEN ( 
      COALESCE( 
        mat.gestation_week, 
        td.gestation_week, 
        mat.gestational_age 
      ) 
    ):: SMALLINT 
    ELSE NULL:: SMALLINT 
  END AS GEST_WK_BIRTH, 
  ft.gender_code:: VARCHAR AS GENDER_CODE, 
  gender_vs.value_no AS GENDER_NO, 
  gender_vs.value_desc AS GENDER_NAME, 
  CASE 
    WHEN COALESCE( 
      mat.gestation_week, 
      td.gestation_week, 
      mat.gestational_age 
    ) >= 28 THEN 1 
    WHEN ft.birth_weight >= 1000 THEN 1 
    WHEN ft.birth_outcome_code IS NOT NULL THEN 1 
    ELSE 0 
  END AS LIVE_BIRTH_SRC_FLAG, 
  ie.source_hospital_area_id:: VARCHAR AS HOSPITAL_AREA_ID, 
  ie.source_hospital_area_id:: VARCHAR AS HOSPITAL_AREA_NO, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_hospital_soid AS HOSPITAL_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  COALESCE(ft.is_del, ie.is_del, 0):: SMALLINT AS IS_DEL, 
  ft.lake_modified_at:: VARCHAR AS SOURCE_TABLE_CREATED_AT 
FROM 
  tmp.tmp_obs_qctag_neo_rec_main m 
  INNER JOIN ods_win60.inpatient_encounter ie ON m.encounter_id = ie.encounter_id 
  AND m.hospital_soid = ie.hospital_soid 
  INNER JOIN ods_win60.inpat_obs_delivery od ON ie.encounter_id = od.encounter_id 
  AND ie.hospital_soid = od.hospital_soid 
  INNER JOIN ods_win60.inpat_obs_dlvr_fetus ft ON od.inpat_obs_delivery_id = ft.inpat_obs_delivery_id 
  AND od.hospital_soid = ft.hospital_soid 
  LEFT JOIN ods_win60.inpat_encounter_maternity mat ON ie.encounter_id = mat.encounter_id 
  AND ie.hospital_soid = mat.hospital_soid 
  LEFT JOIN ods_win60.top_delivery td ON ie.encounter_id = td.encounter_id 
  AND ie.hospital_soid = td.hospital_soid 
  LEFT JOIN ods_win60.organization org_dept ON ie.current_dept_id = org_dept.org_id 
  AND ie.hospital_soid = org_dept.hospital_soid 
  LEFT JOIN public.value_set et_vs ON CAST(ie.encounter_type_code AS VARCHAR) = et_vs.value_id 
  LEFT JOIN public.value_set gender_vs ON CAST(ft.gender_code AS VARCHAR) = gender_vs.value_id 
WHERE 
  COALESCE(ft.is_del, 0) = 0; 

CREATE INDEX idx_tmp_obs_qctag_neo_rec_01_key ON tmp.tmp_obs_qctag_neo_rec_01_base( 
  ENCOUNTER_ID, 
  NEWBORN_SNO, 
  SYS_SOID, 
  HOSP_SCOPE_SOID 
); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_02_apgar; 

CREATE TABLE 
  tmp.tmp_obs_qctag_neo_rec_02_apgar ( 
    ENCOUNTER_ID VARCHAR(64), 
    NEWBORN_SNO SMALLINT, 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    APGAR_1MIN_SCORE SMALLINT, 
    APGAR_5MIN_SCORE SMALLINT, 
    APGAR_10MIN_SCORE SMALLINT 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_neo_rec_02_apgar ( 
    ENCOUNTER_ID, 
    NEWBORN_SNO, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    APGAR_1MIN_SCORE, 
    APGAR_5MIN_SCORE, 
    APGAR_10MIN_SCORE 
  ) 
SELECT 
  b.ENCOUNTER_ID AS ENCOUNTER_ID, 
  b.NEWBORN_SNO AS NEWBORN_SNO, 
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  b.SYS_SOID AS SYS_SOID, 
  MAX( 
    CASE 
      WHEN ap.newborn_fraction BETWEEN 0 AND 10 THEN ap.newborn_fraction 
      ELSE 0 
    END 
  ):: SMALLINT AS APGAR_1MIN_SCORE, 
  MAX( 
    CASE 
      WHEN ap.newborn_fraction BETWEEN 0 AND 10 THEN ap.newborn_fraction 
      ELSE 0 
    END 
  ):: SMALLINT AS APGAR_5MIN_SCORE, 
  MAX( 
    CASE 
      WHEN ap.newborn_fraction BETWEEN 0 AND 10 THEN ap.newborn_fraction 
      ELSE 0 
    END 
  ):: SMALLINT AS APGAR_10MIN_SCORE 
FROM 
  tmp.tmp_obs_qctag_neo_rec_main m 
  INNER JOIN tmp.tmp_obs_qctag_neo_rec_01_base b ON m.target_encounter_id = b.ENCOUNTER_ID 
  AND m.target_sys_soid = b.SYS_SOID 
  AND m.target_hosp_scope_soid = b.HOSP_SCOPE_SOID 
  LEFT JOIN ods_win60.newborn_apgar ap ON m.encounter_id = ap.encounter_id 
  AND m.hospital_soid = ap.hospital_soid 
WHERE 
  COALESCE(ap.is_del, 0) = 0 
GROUP BY 
  b.ENCOUNTER_ID, 
  b.NEWBORN_SNO, 
  b.HOSP_SCOPE_SOID, 
  b.SYS_SOID; 

CREATE INDEX idx_tmp_obs_qctag_neo_rec_02_key ON tmp.tmp_obs_qctag_neo_rec_02_apgar( 
  ENCOUNTER_ID, 
  NEWBORN_SNO, 
  SYS_SOID, 
  HOSP_SCOPE_SOID 
); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_99_final; 

CREATE TABLE 
  tmp.tmp_obs_qctag_neo_rec_99_final ( 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    PERSON_ID varchar(64), 
    NEWBORN_SNO SMALLINT, 
    FULL_NAME varchar(128), 
    STAT_DATE DATE, 
    DEPT_ID varchar(64), 
    DEPT_NO varchar(32), 
    DEPT_NAME varchar(64), 
    BIRTH_AT TIMESTAMP, 
    BIRTH_WEIGHT numeric(9, 2), 
    GEST_WK_BIRTH SMALLINT, 
    GENDER_CODE varchar(64), 
    GENDER_NO varchar(32), 
    GENDER_NAME varchar(64), 
    LIVE_BIRTH_FLAG varchar(8), 
    TERM_FLAG varchar(8), 
    MACROSOMIA_FLAG varchar(8), 
    APGAR_1MIN_SCORE SMALLINT, 
    APGAR_5MIN_SCORE SMALLINT, 
    APGAR_5MIN_LT7_FLAG varchar(8), 
    APGAR_10MIN_SCORE SMALLINT, 
    CURRENT_STATUS varchar(64), 
    HOSPITAL_AREA_ID varchar(64), 
    HOSPITAL_AREA_NO varchar(64), 
    HOSP_SCOPE_SOID varchar(64), 
    HOSPITAL_SOID varchar(64), 
    SYS_SOID varchar(64), 
    IS_DEL SMALLINT, 
    CREATED_AT TIMESTAMP, 
    MODIFIED_AT TIMESTAMP, 
    SYS_DATA_SOURCE varchar(32), 
    IS_SYNC varchar(8), 
    LOCAL_CREATED_AT TIMESTAMP, 
    LOCAL_MODIFIED_AT TIMESTAMP, 
    SOURCE_TABLE_CREATED_AT varchar(64), 
    LOCAL_TABLE_CREATED_AT varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_neo_rec_99_final ( 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    NEWBORN_SNO, 
    FULL_NAME, 
    STAT_DATE, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    BIRTH_AT, 
    BIRTH_WEIGHT, 
    GEST_WK_BIRTH, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    LIVE_BIRTH_FLAG, 
    TERM_FLAG, 
    MACROSOMIA_FLAG, 
    APGAR_1MIN_SCORE, 
    APGAR_5MIN_SCORE, 
    APGAR_5MIN_LT7_FLAG, 
    APGAR_10MIN_SCORE, 
    CURRENT_STATUS, 
    HOSPITAL_AREA_ID, 
    HOSPITAL_AREA_NO, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    SYS_DATA_SOURCE, 
    IS_SYNC, 
    LOCAL_CREATED_AT, 
    LOCAL_MODIFIED_AT, 
    SOURCE_TABLE_CREATED_AT, 
    LOCAL_TABLE_CREATED_AT 
  ) 
SELECT 
  b.ENCOUNTER_ID AS ENCOUNTER_ID, 
  -- 住院就诊ID 
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编码 
  b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  b.PERSON_ID AS PERSON_ID, 
  -- 患者ID 
  b.NEWBORN_SNO AS NEWBORN_SNO, 
  -- 新生儿序号 
  b.FULL_NAME AS FULL_NAME, 
  -- 姓名 
  b.STAT_DATE AS STAT_DATE, 
  -- 统计日期 
  b.DEPT_ID AS DEPT_ID, 
  -- 当前科室ID 
  b.DEPT_NO AS DEPT_NO, 
  -- 当前科室编码 
  b.DEPT_NAME AS DEPT_NAME, 
  -- 当前科室名称 
  b.BIRTH_AT AS BIRTH_AT, 
  -- 出生时间 
  b.BIRTH_WEIGHT AS BIRTH_WEIGHT, 
  -- 出生体重 
  b.GEST_WK_BIRTH AS GEST_WK_BIRTH, 
  -- 出生孕周 
  b.GENDER_CODE AS GENDER_CODE, 
  -- 性别代码 
  b.GENDER_NO AS GENDER_NO, 
  -- 性别编码 
  b.GENDER_NAME AS GENDER_NAME, 
  -- 性别名称 
  CASE 
    WHEN COALESCE(b.LIVE_BIRTH_SRC_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS LIVE_BIRTH_FLAG, 
  -- 活产儿标志 
  CASE 
    WHEN b.GEST_WK_BIRTH >= 37 THEN '98175' 
    ELSE '98176' 
  END AS TERM_FLAG, 
  -- 足月儿标志 
  CASE 
    WHEN b.BIRTH_WEIGHT >= 4000 THEN '98175' 
    ELSE '98176' 
  END AS MACROSOMIA_FLAG, 
  -- 巨大儿标志 
  ap.APGAR_1MIN_SCORE AS APGAR_1MIN_SCORE, 
  -- 1分钟Apgar评分 
  ap.APGAR_5MIN_SCORE AS APGAR_5MIN_SCORE, 
  -- 5分钟Apgar评分 
  CASE 
    WHEN ap.APGAR_5MIN_SCORE < 7 THEN '98175' 
    ELSE '98176' 
  END AS APGAR_5MIN_LT7_FLAG, 
  -- 5分钟Apgar评分小于7分标志 
  ap.APGAR_10MIN_SCORE AS APGAR_10MIN_SCORE, 
  -- 10分钟Apgar评分 
  '1' AS CURRENT_STATUS, 
  -- 当前状态 
  b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, 
  -- 院区ID 
  b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, 
  -- 院区编码 
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  -- 院区范围SOID 
  b.HOSPITAL_SOID AS HOSPITAL_SOID, 
  -- 医院SOID 
  b.SYS_SOID AS SYS_SOID, 
  -- 系统SOID 
  b.IS_DEL AS IS_DEL, 
  -- 删除标志 
  clock_timestamp() AS CREATED_AT, 
  -- 创建时间 
  clock_timestamp() AS MODIFIED_AT, 
  -- 修改时间 
  'WIN60' AS SYS_DATA_SOURCE, 
  -- 系统数据来源 
  '0' AS IS_SYNC, 
  -- 同步标志 
  clock_timestamp() AS LOCAL_CREATED_AT, 
  -- 本地创建时间 
  clock_timestamp() AS LOCAL_MODIFIED_AT, 
  -- 本地修改时间 
  b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, 
  -- 源表创建时间 
  TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入库时间 
FROM 
  tmp.tmp_obs_qctag_neo_rec_01_base b 
  LEFT JOIN tmp.tmp_obs_qctag_neo_rec_02_apgar ap ON b.ENCOUNTER_ID = ap.ENCOUNTER_ID 
  AND b.NEWBORN_SNO = ap.NEWBORN_SNO 
  AND b.SYS_SOID = ap.SYS_SOID 
  AND b.HOSP_SCOPE_SOID = ap.HOSP_SCOPE_SOID; 

DELETE FROM 
  public.OBS_QCTAG_NEO_REC AS t USING tmp.tmp_obs_qctag_neo_rec_99_final AS f 
WHERE 
  t.ENCOUNTER_ID = f.ENCOUNTER_ID 
  AND t.NEWBORN_SNO = f.NEWBORN_SNO 
  AND t.SYS_SOID = f.SYS_SOID 
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID; 

INSERT INTO 
  public.OBS_QCTAG_NEO_REC ( 
    ENCOUNTER_ID, 
    -- 住院就诊ID 
    ENCOUNTER_TYPE_CODE, 
    -- 就诊类型代码 
    ENCOUNTER_TYPE_NO, 
    -- 就诊类型编码 
    ENCOUNTER_TYPE_NAME, 
    -- 就诊类型名称 
    PERSON_ID, 
    -- 患者ID 
    NEWBORN_SNO, 
    -- 新生儿序号 
    FULL_NAME, 
    -- 姓名 
    STAT_DATE, 
    -- 统计日期 
    DEPT_ID, 
    -- 当前科室ID 
    DEPT_NO, 
    -- 当前科室编码 
    DEPT_NAME, 
    -- 当前科室名称 
    BIRTH_AT, 
    -- 出生时间 
    BIRTH_WEIGHT, 
    -- 出生体重 
    GEST_WK_BIRTH, 
    -- 出生孕周 
    GENDER_CODE, 
    -- 性别代码 
    GENDER_NO, 
    -- 性别编码 
    GENDER_NAME, 
    -- 性别名称 
    LIVE_BIRTH_FLAG, 
    -- 活产儿标志 
    TERM_FLAG, 
    -- 足月儿标志 
    MACROSOMIA_FLAG, 
    -- 巨大儿标志 
    APGAR_1MIN_SCORE, 
    -- 1分钟Apgar评分 
    APGAR_5MIN_SCORE, 
    -- 5分钟Apgar评分 
    APGAR_5MIN_LT7_FLAG, 
    -- 5分钟Apgar评分小于7分标志 
    APGAR_10MIN_SCORE, 
    -- 10分钟Apgar评分 
    CURRENT_STATUS, 
    -- 当前状态 
    HOSPITAL_AREA_ID, 
    -- 院区ID 
    HOSPITAL_AREA_NO, 
    -- 院区编码 
    HOSP_SCOPE_SOID, 
    -- 院区范围SOID 
    HOSPITAL_SOID, 
    -- 医院SOID 
    SYS_SOID, 
    -- 系统SOID 
    IS_DEL, 
    -- 删除标志 
    CREATED_AT, 
    -- 创建时间 
    MODIFIED_AT, 
    -- 修改时间 
    SYS_DATA_SOURCE, 
    -- 系统数据来源 
    IS_SYNC, 
    -- 同步标志 
    LOCAL_CREATED_AT, 
    -- 本地创建时间 
    LOCAL_MODIFIED_AT, 
    -- 本地修改时间 
    SOURCE_TABLE_CREATED_AT, 
    -- 源表创建时间 
    LOCAL_TABLE_CREATED_AT -- 本地入库时间 
  ) 
SELECT 
  f.ENCOUNTER_ID AS ENCOUNTER_ID, 
  -- 住院就诊ID 
  f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编码 
  f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  f.PERSON_ID AS PERSON_ID, 
  -- 患者ID 
  f.NEWBORN_SNO AS NEWBORN_SNO, 
  -- 新生儿序号 
  f.FULL_NAME AS FULL_NAME, 
  -- 姓名 
  f.STAT_DATE AS STAT_DATE, 
  -- 统计日期 
  f.DEPT_ID AS DEPT_ID, 
  -- 当前科室ID 
  f.DEPT_NO AS DEPT_NO, 
  -- 当前科室编码 
  f.DEPT_NAME AS DEPT_NAME, 
  -- 当前科室名称 
  f.BIRTH_AT AS BIRTH_AT, 
  -- 出生时间 
  f.BIRTH_WEIGHT AS BIRTH_WEIGHT, 
  -- 出生体重 
  f.GEST_WK_BIRTH AS GEST_WK_BIRTH, 
  -- 出生孕周 
  f.GENDER_CODE AS GENDER_CODE, 
  -- 性别代码 
  f.GENDER_NO AS GENDER_NO, 
  -- 性别编码 
  f.GENDER_NAME AS GENDER_NAME, 
  -- 性别名称 
  f.LIVE_BIRTH_FLAG AS LIVE_BIRTH_FLAG, 
  -- 活产儿标志 
  f.TERM_FLAG AS TERM_FLAG, 
  -- 足月儿标志 
  f.MACROSOMIA_FLAG AS MACROSOMIA_FLAG, 
  -- 巨大儿标志 
  f.APGAR_1MIN_SCORE AS APGAR_1MIN_SCORE, 
  -- 1分钟Apgar评分 
  f.APGAR_5MIN_SCORE AS APGAR_5MIN_SCORE, 
  -- 5分钟Apgar评分 
  f.APGAR_5MIN_LT7_FLAG AS APGAR_5MIN_LT7_FLAG, 
  -- 5分钟Apgar评分小于7分标志 
  f.APGAR_10MIN_SCORE AS APGAR_10MIN_SCORE, 
  -- 10分钟Apgar评分 
  f.CURRENT_STATUS AS CURRENT_STATUS, 
  -- 当前状态 
  f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, 
  -- 院区ID 
  f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, 
  -- 院区编码 
  f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  -- 院区范围SOID 
  f.HOSPITAL_SOID AS HOSPITAL_SOID, 
  -- 医院SOID 
  f.SYS_SOID AS SYS_SOID, 
  -- 系统SOID 
  f.IS_DEL AS IS_DEL, 
  -- 删除标志 
  f.CREATED_AT AS CREATED_AT, 
  -- 创建时间 
  f.MODIFIED_AT AS MODIFIED_AT, 
  -- 修改时间 
  f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, 
  -- 系统数据来源 
  f.IS_SYNC AS IS_SYNC, 
  -- 同步标志 
  f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, 
  -- 本地创建时间 
  f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, 
  -- 本地修改时间 
  f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, 
  -- 源表创建时间 
  f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入库时间 
FROM 
  tmp.tmp_obs_qctag_neo_rec_99_final f; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_main; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_01_base; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_02_apgar; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_neo_rec_99_final;

