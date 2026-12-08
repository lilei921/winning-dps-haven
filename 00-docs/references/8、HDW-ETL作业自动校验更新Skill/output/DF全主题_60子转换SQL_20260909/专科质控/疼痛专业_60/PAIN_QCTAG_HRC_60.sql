-- group: QC-疼痛专业 
-- job_id: 500792070022621189 
-- job_name: PAIN_QCTAG_HRC_60 
-- job_update_time: 2026-06-24 20:41:36 
-- exported_at: 2026-07-07T10:28:12 
-- HDW ODS-to-HDW ETL 
-- Target      : public.pain_qctag_hrc 
-- Version     : 60 
-- Source mode : ordinary ODS 
-- Increment   : lake_modified_at 
-- Source note : 60 staffing source follows user-confirmed EMPLOYEE_INFO/ORGANIZATION rule. 
DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_hrc_main; 

CREATE TABLE 
  tmp.tmp_pain_qctag_hrc_main AS 
SELECT 
  DISTINCT CAST( 
    CAST(A.EMPLOYEE_ID AS VARCHAR) || '_' || CAST(DEPT.ORG_ID AS VARCHAR) AS VARCHAR 
  ) AS report_detail_id, 
  TO_CHAR(current_date -1, 'YYYYMMDD') AS stat_date_at, 
  CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid, 
  'WIN60' AS sys_soid, 
  CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src, 
  CAST(A.EMPLOYEE_ID AS VARCHAR) AS employee_source_id, 
  CAST(DEPT.ORG_ID AS VARCHAR) AS dept_source_id 
FROM 
  ods_win60.EMPLOYEE_INFO A 
  INNER JOIN ods_win60.ORGANIZATION_X_EMPLOYEE OXE ON OXE.EMPLOYEE_ID = A.EMPLOYEE_ID 
  AND OXE.HOSPITAL_SOID = A.HOSPITAL_SOID 
  AND COALESCE(OXE.IS_DEL, 0) = 0 
  INNER JOIN ods_win60.ORGANIZATION DEPT ON DEPT.ORG_ID = OXE.ORG_ID 
  AND DEPT.HOSPITAL_SOID = A.HOSPITAL_SOID 
  AND CAST(DEPT.ORG_TYPE_CODE AS VARCHAR) IN ('230267', '152638') 
  AND CAST(DEPT.ORG_STATUS AS VARCHAR) = '98360' 
  AND COALESCE(DEPT.IS_DEL, 0) = 0 
WHERE 
  ( 
    A.lake_modified_at:: TIMESTAMP >= ${QCTAG_INCREMENT_TIME} 
    OR OXE.lake_modified_at:: TIMESTAMP >= ${QCTAG_INCREMENT_TIME} 
    OR DEPT.lake_modified_at:: TIMESTAMP >= ${QCTAG_INCREMENT_TIME} 
  ); 

CREATE INDEX idx_tmp_pain_qctag_hrc_main ON tmp.tmp_pain_qctag_hrc_main ( 
  report_detail_id, 
  stat_date_at, 
  sys_soid, 
  hosp_scope_soid 
); 

DROP TABLE 
  IF EXISTS TMP.TEMP_HDW_pain_qctag_hrc_60; 

CREATE TABLE 
  TMP.TEMP_HDW_pain_qctag_hrc_60 AS 
SELECT 
  DISTINCT K.report_detail_id AS report_detail_id, 
  K.stat_date_at AS stat_date_at, 
  '01' AS stat_type_no, 
  'daily' AS stat_type_name, 
  '01' AS stat_source_no, 
  'business_regular_snapshot' AS stat_source_name, 
  NOW() AS stat_dat_ver, 
  CAST(DEPT.ORG_ID AS VARCHAR) AS dept_id, 
  CAST(DEPT.ORG_ID AS VARCHAR) AS dept_no, 
  CAST(DEPT.ORG_NAME AS VARCHAR) AS dept_name, 
  CAST(A.EMPLOYEE_ID AS VARCHAR) AS employee_id, 
  CAST(A.EMPLOYEE_NO AS VARCHAR) AS employee_no, 
  CAST(A.EMPLOYEE_NAME AS VARCHAR) AS employee_name, 
  CASE 
    WHEN CAST(DEPT.ORG_TYPE_CODE AS VARCHAR) = '230267' THEN '98175' 
    ELSE '98176' 
  END AS is_pain_doctor, 
  CASE 
    WHEN CAST(DEPT.ORG_TYPE_CODE AS VARCHAR) = '152638' THEN '98175' 
    ELSE '98176' 
  END AS is_pain_nurse, 
  CASE 
    WHEN COALESCE(A.LAKE_DEL_FLAG, A.IS_DEL, 0) = 0 
    AND CAST(A.EMPLOYMENT_STATUS AS VARCHAR) = '152437' THEN '98175' 
    ELSE '98176' 
  END AS on_duty_flag, 
  CASE 
    WHEN COALESCE(A.LAKE_DEL_FLAG, A.IS_DEL, 0) = 0 
    AND CAST(A.EMPLOYMENT_STATUS AS VARCHAR) = '152437' 
    AND ( 
      A.PERSONAL_WORK_END_DATE IS NULL 
      OR A.PERSONAL_WORK_END_DATE >= CURRENT_DATE 
    ) THEN '98175' 
    ELSE '98176' 
  END AS full_time_flag, 
  CASE 
    WHEN DEPT.ORG_NAME LIKE '%疼痛%' THEN '98175' 
    ELSE '98176' 
  END AS pain_dept_flag, 
  K.hospital_soid_src AS hospital_area_id, 
  K.hospital_soid_src AS hospital_area_no, 
  K.hosp_scope_soid AS hosp_scope_soid, 
  K.hospital_soid_src AS hospital_soid, 
  K.sys_soid AS sys_soid, 
  CAST(COALESCE(A.IS_DEL, 0) AS SMALLINT) AS is_del, 
  CAST(A.CREATED_AT AS TIMESTAMP) AS created_at, 
  CAST(COALESCE(A.MODIFIED_AT, A.CREATED_AT) AS TIMESTAMP) AS modified_at, 
  NOW() AS local_table_created_at, 
  A.lake_modified_at:: TIMESTAMP AS lake_modified_at 
FROM 
  tmp.tmp_pain_qctag_hrc_main K 
  INNER JOIN ods_win60.EMPLOYEE_INFO A ON CAST(A.EMPLOYEE_ID AS VARCHAR) = K.employee_source_id 
  AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src 
  INNER JOIN ods_win60.ORGANIZATION_X_EMPLOYEE OXE ON OXE.EMPLOYEE_ID = A.EMPLOYEE_ID 
  AND OXE.HOSPITAL_SOID = A.HOSPITAL_SOID 
  AND COALESCE(OXE.IS_DEL, 0) = 0 
  INNER JOIN ods_win60.ORGANIZATION DEPT ON CAST(DEPT.ORG_ID AS VARCHAR) = K.dept_source_id 
  AND DEPT.ORG_ID = OXE.ORG_ID 
  AND DEPT.HOSPITAL_SOID = A.HOSPITAL_SOID 
  AND CAST(DEPT.ORG_TYPE_CODE AS VARCHAR) IN ('230267', '152638') 
  AND CAST(DEPT.ORG_STATUS AS VARCHAR) = '98360' 
  AND COALESCE(DEPT.IS_DEL, 0) = 0 
WHERE 
  DEPT.ORG_NAME LIKE '%疼痛%'; 

DELETE FROM 
  public.pain_qctag_hrc T USING TMP.TEMP_HDW_pain_qctag_hrc_60 D 
WHERE 
  T.report_detail_id = D.report_detail_id 
  AND T.stat_date_at = D.stat_date_at 
  AND T.hosp_scope_soid = D.hosp_scope_soid 
  AND T.sys_soid = D.sys_soid; 

INSERT INTO 
  public.pain_qctag_hrc ( 
    report_detail_id, 
    stat_date_at, 
    stat_type_no, 
    stat_type_name, 
    stat_source_no, 
    stat_source_name, 
    stat_dat_ver, 
    dept_id, 
    dept_no, 
    dept_name, 
    employee_id, 
    employee_no, 
    employee_name, 
    is_pain_doctor, 
    is_pain_nurse, 
    on_duty_flag, 
    full_time_flag, 
    pain_dept_flag, 
    hospital_area_id, 
    hospital_area_no, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    local_table_created_at, 
    source_table_created_at 
  ) 
SELECT 
  D.report_detail_id, 
  D.stat_date_at, 
  D.stat_type_no, 
  D.stat_type_name, 
  D.stat_source_no, 
  D.stat_source_name, 
  D.stat_dat_ver, 
  D.dept_id, 
  D.dept_no, 
  D.dept_name, 
  D.employee_id, 
  D.employee_no, 
  D.employee_name, 
  D.is_pain_doctor, 
  D.is_pain_nurse, 
  D.on_duty_flag, 
  D.full_time_flag, 
  D.pain_dept_flag, 
  D.hospital_area_id, 
  D.hospital_area_no, 
  D.hosp_scope_soid, 
  D.hospital_soid, 
  D.sys_soid, 
  D.is_del, 
  D.created_at, 
  D.modified_at, 
  NOW(), 
  D.lake_modified_at AS source_table_created_at 
FROM 
  TMP.TEMP_HDW_pain_qctag_hrc_60 D;

