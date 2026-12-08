-- group: QC-疼痛专业 
-- job_id: 500792070022621187 
-- job_name: PAIN_QCTAG_FOLLOWUP_60 
-- job_update_time: 2026-07-06 15:49:11 
-- exported_at: 2026-07-07T10:28:12 
DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_followup_main; 

CREATE TABLE 
  tmp.tmp_pain_qctag_followup_main ( 
    FOLLOWUP_REC_ID_SRC NUMERIC, 
    ENCOUNTER_ID_SRC NUMERIC, 
    HOSPITAL_SOID_SRC NUMERIC, 
    FOLLOWUP_REC_ID VARCHAR(64), 
    ENCOUNTER_ID VARCHAR(64), 
    HOSPITAL_SOID_TEXT VARCHAR(64) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_main ( 
    FOLLOWUP_REC_ID_SRC, 
    ENCOUNTER_ID_SRC, 
    HOSPITAL_SOID_SRC, 
    FOLLOWUP_REC_ID, 
    ENCOUNTER_ID, 
    HOSPITAL_SOID_TEXT 
  ) 
SELECT 
  DISTINCT f.followup_id AS FOLLOWUP_REC_ID_SRC, 
  f.encounter_id AS ENCOUNTER_ID_SRC, 
  f.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(f.followup_id AS VARCHAR) AS FOLLOWUP_REC_ID, 
  CAST(f.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  CAST(f.hospital_soid AS VARCHAR) AS HOSPITAL_SOID_TEXT 
FROM 
  ods_win60.followup AS f 
  LEFT JOIN ods_win60.inpatient_encounter AS ie ON f.encounter_id = ie.encounter_id 
  AND f.hospital_soid = ie.hospital_soid 
WHERE 
  f.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_main ( 
    FOLLOWUP_REC_ID_SRC, 
    ENCOUNTER_ID_SRC, 
    HOSPITAL_SOID_SRC, 
    FOLLOWUP_REC_ID, 
    ENCOUNTER_ID, 
    HOSPITAL_SOID_TEXT 
  ) 
SELECT 
  DISTINCT f.followup_id AS FOLLOWUP_REC_ID_SRC, 
  f.encounter_id AS ENCOUNTER_ID_SRC, 
  f.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(f.followup_id AS VARCHAR) AS FOLLOWUP_REC_ID, 
  CAST(f.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  CAST(f.hospital_soid AS VARCHAR) AS HOSPITAL_SOID_TEXT 
FROM 
  ods_win60.followup AS f 
  INNER JOIN ods_win60.inpatient_participant AS ip ON f.encounter_id = ip.encounter_id 
  AND f.hospital_soid = ip.hospital_soid 
  LEFT JOIN ods_win60.employee_info AS emp ON ip.employee_id = emp.employee_id 
WHERE 
  ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_main ( 
    FOLLOWUP_REC_ID_SRC, 
    ENCOUNTER_ID_SRC, 
    HOSPITAL_SOID_SRC, 
    FOLLOWUP_REC_ID, 
    ENCOUNTER_ID, 
    HOSPITAL_SOID_TEXT 
  ) 
SELECT 
  DISTINCT f.followup_id AS FOLLOWUP_REC_ID_SRC, 
  f.encounter_id AS ENCOUNTER_ID_SRC, 
  f.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(f.followup_id AS VARCHAR) AS FOLLOWUP_REC_ID, 
  CAST(f.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  CAST(f.hospital_soid AS VARCHAR) AS HOSPITAL_SOID_TEXT 
FROM 
  ods_win60.followup AS f 
  INNER JOIN ods_win60.chart_main AS cm ON f.encounter_id = cm.encounter_id 
  AND f.hospital_soid = cm.hospital_soid 
  INNER JOIN ods_win60.chart_item_value AS civ ON cm.chart_main_id = civ.chart_main_id 
  AND cm.hospital_soid = civ.hospital_soid 
WHERE 
  cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

CREATE INDEX idx_tmp_pain_qctag_followup_main_key ON tmp.tmp_pain_qctag_followup_main (FOLLOWUP_REC_ID, ENCOUNTER_ID, HOSPITAL_SOID_SRC); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_followup_00_source; 

CREATE TABLE 
  tmp.tmp_pain_qctag_followup_00_source ( 
    FOLLOWUP_REC_ID VARCHAR(64), 
    FOLLOWUP_REC_ID_SRC NUMERIC, 
    FOLLOWUP_REC_NO VARCHAR(64), 
    ENCOUNTER_ID VARCHAR(64), 
    ENCOUNTER_ID_SRC NUMERIC, 
    ENCOUNTER_TYPE_CODE VARCHAR(64), 
    PERSON_ID VARCHAR(64), 
    FULL_NAME VARCHAR(128), 
    BIRTH_DATE DATE, 
    GENDER_CODE VARCHAR(64), 
    FOLLOWUP_AT TIMESTAMP, 
    DISCHARGE_AT TIMESTAMP, 
    DEPT_ID VARCHAR(64), 
    FOLLOWUP_TYPE_CODE VARCHAR(64), 
    FOLLOWUP_TYPE_NO_SRC VARCHAR(64), 
    FOLLOWUP_DOCTOR_ID VARCHAR(128), 
    CURRENT_STATUS VARCHAR(64), 
    HOSPITAL_AREA_ID VARCHAR(64), 
    HOSPITAL_AREA_NO VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    HOSPITAL_SOID VARCHAR(64), 
    HOSPITAL_SOID_SRC NUMERIC, 
    SYS_SOID VARCHAR(64), 
    IS_DEL SMALLINT, 
    CREATED_AT TIMESTAMP, 
    MODIFIED_AT TIMESTAMP, 
    LAKE_MODIFIED_AT TIMESTAMP 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_00_source ( 
    FOLLOWUP_REC_ID, 
    FOLLOWUP_REC_ID_SRC, 
    FOLLOWUP_REC_NO, 
    ENCOUNTER_ID, 
    ENCOUNTER_ID_SRC, 
    ENCOUNTER_TYPE_CODE, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    GENDER_CODE, 
    FOLLOWUP_AT, 
    DISCHARGE_AT, 
    DEPT_ID, 
    FOLLOWUP_TYPE_CODE, 
    FOLLOWUP_TYPE_NO_SRC, 
    FOLLOWUP_DOCTOR_ID, 
    CURRENT_STATUS, 
    HOSPITAL_AREA_ID, 
    HOSPITAL_AREA_NO, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    HOSPITAL_SOID_SRC, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    LAKE_MODIFIED_AT 
  ) 
SELECT 
  DISTINCT m.FOLLOWUP_REC_ID, 
  m.FOLLOWUP_REC_ID_SRC, 
  CAST(f.followup_id AS VARCHAR) AS FOLLOWUP_REC_NO, 
  m.ENCOUNTER_ID, 
  m.ENCOUNTER_ID_SRC, 
  CAST( 
    COALESCE(f.encounter_type_code, ie.encounter_type_code) AS VARCHAR 
  ) AS ENCOUNTER_TYPE_CODE, 
  CAST(ie.person_id AS VARCHAR) AS PERSON_ID, 
  CAST(ie.full_name AS VARCHAR) AS FULL_NAME, 
  CAST(ie.birth_date AS DATE) AS BIRTH_DATE, 
  CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE, 
  f.followup_at AS FOLLOWUP_AT, 
  ie.discharged_from_hospital_at AS DISCHARGE_AT, 
  CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID, 
  CAST(f.followup_type_code AS VARCHAR) AS FOLLOWUP_TYPE_CODE, 
  CAST(f.followup_way_code AS VARCHAR) AS FOLLOWUP_TYPE_NO_SRC, 
  CAST(f.followup_by AS VARCHAR) AS FOLLOWUP_DOCTOR_ID, 
  CASE 
    WHEN COALESCE(f.lake_del_flag, f.is_del, 0) = 0 THEN '1' 
    ELSE '2' 
  END AS CURRENT_STATUS, 
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, 
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  m.HOSPITAL_SOID_SRC, 
  'WIN60' AS SYS_SOID, 
  CAST(COALESCE(f.lake_del_flag, f.is_del, 0) AS SMALLINT) AS IS_DEL, 
  f.created_at AS CREATED_AT, 
  f.modified_at AS MODIFIED_AT, 
  f.lake_modified_at AS LAKE_MODIFIED_AT 
FROM 
  tmp.tmp_pain_qctag_followup_main AS m 
  INNER JOIN ods_win60.followup AS f ON m.FOLLOWUP_REC_ID_SRC = f.followup_id 
  AND m.HOSPITAL_SOID_SRC = f.hospital_soid 
  LEFT JOIN ods_win60.inpatient_encounter AS ie ON f.encounter_id = ie.encounter_id 
  AND f.hospital_soid = ie.hospital_soid 
  LEFT JOIN public.basedata_organization AS hos ON m.HOSPITAL_SOID_TEXT = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON m.HOSPITAL_SOID_TEXT = org.code 
  AND org.is_del = '0' 
WHERE 
  COALESCE(f.lake_del_flag, f.is_del, 0) = 0; 

CREATE INDEX idx_tmp_pain_qctag_followup_00_source_key ON tmp.tmp_pain_qctag_followup_00_source (FOLLOWUP_REC_ID, ENCOUNTER_ID, HOSPITAL_SOID_SRC); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_followup_01_attending; 

CREATE TABLE 
  tmp.tmp_pain_qctag_followup_01_attending ( 
    FOLLOWUP_REC_ID VARCHAR(64), 
    ATTENDING_DOCTOR_ID VARCHAR(64), 
    ATTENDING_DOCTOR_NO VARCHAR(64), 
    ATTENDING_DOCTOR_NAME VARCHAR(128) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_01_attending ( 
    FOLLOWUP_REC_ID, 
    ATTENDING_DOCTOR_ID, 
    ATTENDING_DOCTOR_NO, 
    ATTENDING_DOCTOR_NAME 
  ) 
SELECT 
  s.FOLLOWUP_REC_ID, 
  CAST(MAX(ip.employee_id) AS VARCHAR) AS ATTENDING_DOCTOR_ID, 
  MAX(COALESCE(emp.employee_no, ip.employee_no)) AS ATTENDING_DOCTOR_NO, 
  MAX(COALESCE(emp.employee_name, ip.employee_name)) AS ATTENDING_DOCTOR_NAME 
FROM 
  tmp.tmp_pain_qctag_followup_00_source AS s 
  INNER JOIN ods_win60.inpatient_participant AS ip ON s.ENCOUNTER_ID_SRC = ip.encounter_id 
  AND s.HOSPITAL_SOID_SRC = ip.hospital_soid 
  LEFT JOIN ods_win60.employee_info AS emp ON ip.employee_id = emp.employee_id 
WHERE 
  COALESCE(ip.lake_del_flag, ip.is_del, 0) = 0 
  AND ip.inpat_participant_type_code = 1000096 
GROUP BY 
  s.FOLLOWUP_REC_ID; 

CREATE INDEX idx_tmp_pain_qctag_followup_01_attending_key ON tmp.tmp_pain_qctag_followup_01_attending (FOLLOWUP_REC_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_followup_02_followup_doctor; 

CREATE TABLE 
  tmp.tmp_pain_qctag_followup_02_followup_doctor ( 
    FOLLOWUP_REC_ID VARCHAR(64), 
    FOLLOWUP_DOCTOR_ID VARCHAR(128), 
    FOLLOWUP_DOCTOR_NO VARCHAR(64), 
    FOLLOWUP_DOCTOR_NAME VARCHAR(128) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_02_followup_doctor ( 
    FOLLOWUP_REC_ID, 
    FOLLOWUP_DOCTOR_ID, 
    FOLLOWUP_DOCTOR_NO, 
    FOLLOWUP_DOCTOR_NAME 
  ) 
SELECT 
  s.FOLLOWUP_REC_ID, 
  s.FOLLOWUP_DOCTOR_ID, 
  emp.employee_no AS FOLLOWUP_DOCTOR_NO, 
  emp.employee_name AS FOLLOWUP_DOCTOR_NAME 
FROM 
  tmp.tmp_pain_qctag_followup_00_source AS s 
  LEFT JOIN ods_win60.employee_info AS emp ON s.FOLLOWUP_DOCTOR_ID = CAST(emp.employee_id AS VARCHAR); 

CREATE INDEX idx_tmp_pain_qctag_followup_02_followup_doctor_key ON tmp.tmp_pain_qctag_followup_02_followup_doctor (FOLLOWUP_REC_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_followup_03_score; 

CREATE TABLE 
  tmp.tmp_pain_qctag_followup_03_score (FOLLOWUP_REC_ID VARCHAR(64), MAX_SCORE NUMERIC); 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_03_score (FOLLOWUP_REC_ID, MAX_SCORE) 
SELECT 
  s.FOLLOWUP_REC_ID, 
  MAX( 
    COALESCE( 
      civ.number_value, 
      CASE 
        WHEN civ.string_value ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(civ.string_value AS NUMERIC) 
      END 
    ) 
  ) AS MAX_SCORE 
FROM 
  tmp.tmp_pain_qctag_followup_00_source AS s 
  INNER JOIN ods_win60.chart_main AS cm ON s.ENCOUNTER_ID_SRC = cm.encounter_id 
  AND s.HOSPITAL_SOID_SRC = cm.hospital_soid 
  INNER JOIN ods_win60.chart_item_value AS civ ON cm.chart_main_id = civ.chart_main_id 
  AND cm.hospital_soid = civ.hospital_soid 
  LEFT JOIN ods_win60.nis_chart_base_template AS nbt ON cm.chart_template_id = nbt.chart_template_id 
  AND cm.hospital_soid = nbt.hospital_soid 
WHERE 
  COALESCE(cm.lake_del_flag, 0) = 0 
  AND COALESCE(civ.lake_del_flag, 0) = 0 
  AND COALESCE( 
    civ.number_value, 
    CASE 
      WHEN civ.string_value ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(civ.string_value AS NUMERIC) 
    END 
  ) IS NOT NULL 
  AND ( 
    COALESCE(civ.chart_item_name, '') LIKE '%VAS%' 
    OR COALESCE(civ.chart_item_name, '') LIKE '%NRS%' 
    OR COALESCE(civ.chart_item_name, '') LIKE '%VRS%' 
    OR COALESCE(civ.chart_item_name, '') LIKE '%FPS%' 
    OR COALESCE(civ.chart_item_value_content, '') LIKE '%VAS%' 
    OR COALESCE(civ.chart_item_value_content, '') LIKE '%NRS%' 
    OR COALESCE(civ.chart_item_value_content, '') LIKE '%VRS%' 
    OR COALESCE(civ.chart_item_value_content, '') LIKE '%FPS%' 
    OR COALESCE(nbt.chart_template_name, '') LIKE '%VAS%' 
    OR COALESCE(nbt.chart_template_name, '') LIKE '%NRS%' 
    OR COALESCE(nbt.chart_template_name, '') LIKE '%VRS%' 
    OR COALESCE(nbt.chart_template_name, '') LIKE '%FPS%' 
  ) 
GROUP BY 
  s.FOLLOWUP_REC_ID; 

CREATE INDEX idx_tmp_pain_qctag_followup_03_score_key ON tmp.tmp_pain_qctag_followup_03_score (FOLLOWUP_REC_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_followup_99_final; 

CREATE TABLE 
  tmp.tmp_pain_qctag_followup_99_final ( 
    ENCOUNTER_ID VARCHAR(64), 
    ENCOUNTER_TYPE_CODE VARCHAR(64), 
    ENCOUNTER_TYPE_NO VARCHAR(64), 
    ENCOUNTER_TYPE_NAME VARCHAR(128), 
    PERSON_ID VARCHAR(64), 
    FULL_NAME VARCHAR(128), 
    BIRTH_DATE DATE, 
    GENDER_CODE VARCHAR(64), 
    GENDER_NO VARCHAR(64), 
    GENDER_NAME VARCHAR(128), 
    FOLLOWUP_REC_ID VARCHAR(64), 
    FOLLOWUP_REC_NO VARCHAR(64), 
    FOLLOWUP_AT TIMESTAMP, 
    DISCHARGE_AT TIMESTAMP, 
    DEPT_ID VARCHAR(64), 
    DEPT_NO VARCHAR(32), 
    DEPT_NAME VARCHAR(64), 
    ATTENDING_DOCTOR_ID VARCHAR(64), 
    ATTENDING_DOCTOR_NO VARCHAR(64), 
    ATTENDING_DOCTOR_NAME VARCHAR(128), 
    FOLLOWUP_TYPE_CODE VARCHAR(64), 
    FOLLOWUP_TYPE_NO VARCHAR(64), 
    FOLLOWUP_TYPE_NAME VARCHAR(128), 
    FOLLOWUP_DOCTOR_ID VARCHAR(128), 
    FOLLOWUP_DOCTOR_NO VARCHAR(64), 
    FOLLOWUP_DOCTOR_NAME VARCHAR(128), 
    FOLLOWUP_DAYS NUMERIC(9, 2), 
    FOLLOWUP_7D_FLAG VARCHAR(8), 
    MODSEV_FLAG VARCHAR(8), 
    CURRENT_STATUS VARCHAR(64), 
    HOSPITAL_AREA_ID VARCHAR(64), 
    HOSPITAL_AREA_NO VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    HOSPITAL_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    IS_DEL SMALLINT, 
    CREATED_AT TIMESTAMP, 
    MODIFIED_AT TIMESTAMP, 
    LAKE_MODIFIED_AT TIMESTAMP 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_followup_99_final ( 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    FOLLOWUP_REC_ID, 
    FOLLOWUP_REC_NO, 
    FOLLOWUP_AT, 
    DISCHARGE_AT, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    ATTENDING_DOCTOR_ID, 
    ATTENDING_DOCTOR_NO, 
    ATTENDING_DOCTOR_NAME, 
    FOLLOWUP_TYPE_CODE, 
    FOLLOWUP_TYPE_NO, 
    FOLLOWUP_TYPE_NAME, 
    FOLLOWUP_DOCTOR_ID, 
    FOLLOWUP_DOCTOR_NO, 
    FOLLOWUP_DOCTOR_NAME, 
    FOLLOWUP_DAYS, 
    FOLLOWUP_7D_FLAG, 
    MODSEV_FLAG, 
    CURRENT_STATUS, 
    HOSPITAL_AREA_ID, 
    HOSPITAL_AREA_NO, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    LAKE_MODIFIED_AT 
  ) 
SELECT 
  s.ENCOUNTER_ID, 
  s.ENCOUNTER_TYPE_CODE, 
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, 
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, 
  s.PERSON_ID, 
  s.FULL_NAME, 
  s.BIRTH_DATE, 
  s.GENDER_CODE, 
  gender_vs.value_no AS GENDER_NO, 
  gender_vs.value_desc AS GENDER_NAME, 
  s.FOLLOWUP_REC_ID, 
  s.FOLLOWUP_REC_NO, 
  s.FOLLOWUP_AT, 
  s.DISCHARGE_AT, 
  s.DEPT_ID, 
  org_dept.org_no AS DEPT_NO, 
  org_dept.org_name AS DEPT_NAME, 
  att.ATTENDING_DOCTOR_ID, 
  att.ATTENDING_DOCTOR_NO, 
  att.ATTENDING_DOCTOR_NAME, 
  s.FOLLOWUP_TYPE_CODE, 
  COALESCE(follow_type_vs.value_no, s.FOLLOWUP_TYPE_NO_SRC) AS FOLLOWUP_TYPE_NO, 
  follow_type_vs.value_desc AS FOLLOWUP_TYPE_NAME, 
  fd.FOLLOWUP_DOCTOR_ID, 
  fd.FOLLOWUP_DOCTOR_NO, 
  fd.FOLLOWUP_DOCTOR_NAME, 
  CASE 
    WHEN s.FOLLOWUP_AT IS NOT NULL 
    AND s.DISCHARGE_AT IS NOT NULL THEN CAST( 
      EXTRACT( 
        EPOCH 
        FROM 
          (s.FOLLOWUP_AT - s.DISCHARGE_AT) 
      ) / 86400 AS NUMERIC(9, 2) 
    ) 
  END AS FOLLOWUP_DAYS, 
  CASE 
    WHEN s.FOLLOWUP_AT IS NOT NULL 
    AND s.DISCHARGE_AT IS NOT NULL 
    AND s.FOLLOWUP_AT >= s.DISCHARGE_AT 
    AND s.FOLLOWUP_AT < s.DISCHARGE_AT + INTERVAL '8 days' THEN '98175' 
    ELSE '98176' 
  END AS FOLLOWUP_7D_FLAG, 
  CASE 
    WHEN sc.MAX_SCORE >= 4 THEN '98175' 
    ELSE '98176' 
  END AS MODSEV_FLAG, 
  s.CURRENT_STATUS, 
  s.HOSPITAL_AREA_ID, 
  s.HOSPITAL_AREA_NO, 
  s.HOSP_SCOPE_SOID, 
  s.HOSPITAL_SOID, 
  s.SYS_SOID, 
  s.IS_DEL, 
  s.CREATED_AT, 
  s.MODIFIED_AT, 
  s.LAKE_MODIFIED_AT 
FROM 
  tmp.tmp_pain_qctag_followup_00_source AS s 
  LEFT JOIN tmp.tmp_pain_qctag_followup_01_attending AS att ON s.FOLLOWUP_REC_ID = att.FOLLOWUP_REC_ID 
  LEFT JOIN tmp.tmp_pain_qctag_followup_02_followup_doctor AS fd ON s.FOLLOWUP_REC_ID = fd.FOLLOWUP_REC_ID 
  LEFT JOIN tmp.tmp_pain_qctag_followup_03_score AS sc ON s.FOLLOWUP_REC_ID = sc.FOLLOWUP_REC_ID 
  LEFT JOIN ods_win60.organization AS org_dept ON s.DEPT_ID = CAST(org_dept.org_id AS VARCHAR) 
  LEFT JOIN public.value_set AS enc_type_vs ON s.ENCOUNTER_TYPE_CODE = enc_type_vs.value_id 
  LEFT JOIN public.value_set AS gender_vs ON s.GENDER_CODE = gender_vs.value_id 
  LEFT JOIN public.value_set AS follow_type_vs ON s.FOLLOWUP_TYPE_CODE = follow_type_vs.value_id; 

DELETE FROM 
  public.PAIN_QCTAG_FOLLOWUP AS t USING tmp.tmp_pain_qctag_followup_99_final AS f 
WHERE 
  t.FOLLOWUP_REC_ID = f.FOLLOWUP_REC_ID 
  AND t.SYS_SOID = f.SYS_SOID 
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID; 

INSERT INTO 
  public.PAIN_QCTAG_FOLLOWUP ( 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    FOLLOWUP_REC_ID, 
    FOLLOWUP_REC_NO, 
    FOLLOWUP_AT, 
    DISCHARGE_AT, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    ATTENDING_DOCTOR_ID, 
    ATTENDING_DOCTOR_NO, 
    ATTENDING_DOCTOR_NAME, 
    FOLLOWUP_TYPE_CODE, 
    FOLLOWUP_TYPE_NO, 
    FOLLOWUP_TYPE_NAME, 
    FOLLOWUP_DOCTOR_ID, 
    FOLLOWUP_DOCTOR_NO, 
    FOLLOWUP_DOCTOR_NAME, 
    FOLLOWUP_DAYS, 
    FOLLOWUP_7D_FLAG, 
    MODSEV_FLAG, 
    CURRENT_STATUS, 
    HOSPITAL_AREA_ID, 
    HOSPITAL_AREA_NO, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    SOURCE_TABLE_CREATED_AT 
  ) 
SELECT 
  f.ENCOUNTER_ID, 
  f.ENCOUNTER_TYPE_CODE, 
  f.ENCOUNTER_TYPE_NO, 
  f.ENCOUNTER_TYPE_NAME, 
  f.PERSON_ID, 
  f.FULL_NAME, 
  f.BIRTH_DATE, 
  f.GENDER_CODE, 
  f.GENDER_NO, 
  f.GENDER_NAME, 
  f.FOLLOWUP_REC_ID, 
  f.FOLLOWUP_REC_NO, 
  f.FOLLOWUP_AT, 
  f.DISCHARGE_AT, 
  f.DEPT_ID, 
  f.DEPT_NO, 
  f.DEPT_NAME, 
  f.ATTENDING_DOCTOR_ID, 
  f.ATTENDING_DOCTOR_NO, 
  f.ATTENDING_DOCTOR_NAME, 
  f.FOLLOWUP_TYPE_CODE, 
  f.FOLLOWUP_TYPE_NO, 
  f.FOLLOWUP_TYPE_NAME, 
  f.FOLLOWUP_DOCTOR_ID, 
  f.FOLLOWUP_DOCTOR_NO, 
  f.FOLLOWUP_DOCTOR_NAME, 
  f.FOLLOWUP_DAYS, 
  f.FOLLOWUP_7D_FLAG, 
  f.MODSEV_FLAG, 
  f.CURRENT_STATUS, 
  f.HOSPITAL_AREA_ID, 
  f.HOSPITAL_AREA_NO, 
  f.HOSP_SCOPE_SOID, 
  f.HOSPITAL_SOID, 
  f.SYS_SOID, 
  f.IS_DEL, 
  f.CREATED_AT, 
  f.MODIFIED_AT, 
  f.LAKE_MODIFIED_AT AS SOURCE_TABLE_CREATED_AT 
FROM 
  tmp.tmp_pain_qctag_followup_99_final AS f;

