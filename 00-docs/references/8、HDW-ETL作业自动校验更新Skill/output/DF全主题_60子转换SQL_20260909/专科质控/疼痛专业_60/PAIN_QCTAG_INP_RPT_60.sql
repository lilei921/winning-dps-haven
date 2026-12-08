-- group: QC-疼痛专业 
-- job_id: 500792070022621190 
-- job_name: PAIN_QCTAG_INP_RPT_60 
-- job_update_time: 2026-06-24 20:41:36 
-- exported_at: 2026-07-07T10:28:12 
-- ============================================================ 
-- PAIN_QCTAG_INP_RPT 疼痛专业 HDW 抽取脚本 
-- 目标表: public.PAIN_QCTAG_INP_RPT 
-- 源库: ods 
-- 目标库: public 
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_main; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_main ( 
    ENCOUNTER_ID VARCHAR(64), 
    ENCOUNTER_ID_SRC NUMERIC, 
    HOSPITAL_SOID VARCHAR(64), 
    HOSPITAL_SOID_SRC NUMERIC, 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_main ( 
    ENCOUNTER_ID, 
    ENCOUNTER_ID_SRC, 
    HOSPITAL_SOID, 
    HOSPITAL_SOID_SRC, 
    HOSP_SCOPE_SOID, 
    SYS_SOID 
  ) 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
  AND ie.hospital_soid = dx.hospital_soid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.inp_surgical_plan sp ON ie.encounter_id = sp.encounter_id 
  AND ie.hospital_soid = sp.hospital_soid 
  LEFT JOIN ods_win60.inp_surgical_anesthesia_plan sap ON sp.cli_order_item_id = sap.cli_order_item_id 
  AND sp.hospital_soid = sap.hospital_soid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR sap.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno 
  LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar ON op.regoptid = ar.regoptid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR op.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
  AND ie.hospital_soid = oi.hospital_soid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.inpatient_emr_content ec ON ie.encounter_id = ec.encounter_id 
  AND ie.hospital_soid = ec.hospital_soid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.chart_main cm ON ie.encounter_id = cm.encounter_id 
  AND ie.hospital_soid = cm.hospital_soid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.chart_main cm ON ie.encounter_id = cm.encounter_id 
  AND ie.hospital_soid = cm.hospital_soid 
  LEFT JOIN ods_win60.chart_item_value civ ON cm.chart_main_id = civ.chart_main_id 
  AND cm.hospital_soid = civ.hospital_soid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.chart_main cm ON ie.encounter_id = cm.encounter_id 
  AND ie.hospital_soid = cm.hospital_soid 
  LEFT JOIN ods_win60.nis_chart_base_template nbt ON cm.chart_template_id = nbt.chart_template_id 
  AND cm.hospital_soid = nbt.hospital_soid 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR nbt.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.organization org_cur ON ie.current_dept_id = org_cur.org_id 
  LEFT JOIN ods_win60.organization org_adm ON ie.adm_dept_id = org_adm.org_id 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR org_cur.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR org_adm.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  ie.encounter_id AS ENCOUNTER_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization AS hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization AS org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN ods_win60.inpatient_participant ip ON ie.encounter_id = ip.encounter_id 
  LEFT JOIN ods_win60.employee_info emp ON ip.employee_id = emp.employee_id 
WHERE 
  ( 
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_main_key ON tmp.tmp_pain_qctag_inp_rpt_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_00_attending; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_00_attending ( 
    ENCOUNTER_ID varchar(64), 
    ATTENDING_DOCTOR_ID varchar(64), 
    ATTENDING_DOCTOR_NO varchar(64), 
    ATTENDING_DOCTOR_NAME varchar(128) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_00_attending ( 
    ENCOUNTER_ID, 
    ATTENDING_DOCTOR_ID, 
    ATTENDING_DOCTOR_NO, 
    ATTENDING_DOCTOR_NAME 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  CAST(MAX(ip.employee_id) AS VARCHAR) AS ATTENDING_DOCTOR_ID, 
  MAX(COALESCE(emp.employee_no, ip.employee_no)) AS ATTENDING_DOCTOR_NO, 
  MAX(COALESCE(emp.employee_name, ip.employee_name)) AS ATTENDING_DOCTOR_NAME 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN ods_win60.inpatient_participant AS ip ON m.ENCOUNTER_ID_SRC = ip.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ip.hospital_soid 
  LEFT JOIN ods_win60.employee_info AS emp ON ip.employee_id = emp.employee_id 
WHERE 
  COALESCE(ip.lake_del_flag, 0) = 0 
  AND ip.inpat_participant_type_code = 1000096 
GROUP BY 
  m.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_00_attending_key ON tmp.tmp_pain_qctag_inp_rpt_00_attending (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_01_base; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_01_base ( 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_ID_SRC NUMERIC, 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    PERSON_ID varchar(64), 
    PERSON_ID_SRC NUMERIC, 
    FULL_NAME varchar(128), 
    BIRTH_DATE DATE, 
    GENDER_CODE varchar(64), 
    GENDER_NO varchar(64), 
    GENDER_NAME varchar(128), 
    RECORD_AT TIMESTAMP, 
    ADMIT_AT TIMESTAMP, 
    ADMIT_DEPT_ID varchar(64), 
    ADMIT_DEPT_NO varchar(32), 
    ADMIT_DEPT_NAME varchar(64), 
    DISCHARGE_AT TIMESTAMP, 
    DISCH_DEPT_ID varchar(64), 
    DISCH_DEPT_NO varchar(32), 
    DISCH_DEPT_NAME varchar(64), 
    ATTENDING_DOCTOR_ID varchar(64), 
    ATTENDING_DOCTOR_NO varchar(64), 
    ATTENDING_DOCTOR_NAME varchar(128), 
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
  tmp.tmp_pain_qctag_inp_rpt_01_base ( 
    ENCOUNTER_ID, 
    ENCOUNTER_ID_SRC, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    PERSON_ID_SRC, 
    FULL_NAME, 
    BIRTH_DATE, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    RECORD_AT, 
    ADMIT_AT, 
    ADMIT_DEPT_ID, 
    ADMIT_DEPT_NO, 
    ADMIT_DEPT_NAME, 
    DISCHARGE_AT, 
    DISCH_DEPT_ID, 
    DISCH_DEPT_NO, 
    DISCH_DEPT_NAME, 
    ATTENDING_DOCTOR_ID, 
    ATTENDING_DOCTOR_NO, 
    ATTENDING_DOCTOR_NAME, 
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
  m.ENCOUNTER_ID, 
  m.ENCOUNTER_ID_SRC, 
  CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, 
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, 
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, 
  CAST(ie.person_id AS VARCHAR) AS PERSON_ID, 
  ie.person_id AS PERSON_ID_SRC, 
  CAST(ie.full_name AS VARCHAR) AS FULL_NAME, 
  CAST(ie.birth_date AS DATE) AS BIRTH_DATE, 
  CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE, 
  gender_vs.value_no AS GENDER_NO, 
  gender_vs.value_desc AS GENDER_NAME, 
  ie.discharged_from_hospital_at AS RECORD_AT, 
  ie.first_admitted_to_ward_at AS ADMIT_AT, 
  CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID, 
  org_adm.org_no AS ADMIT_DEPT_NO, 
  org_adm.org_name AS ADMIT_DEPT_NAME, 
  ie.discharged_from_hospital_at AS DISCHARGE_AT, 
  CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID, 
  org_cur.org_no AS DISCH_DEPT_NO, 
  org_cur.org_name AS DISCH_DEPT_NAME, 
  att.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, 
  att.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, 
  att.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, 
  CASE 
    WHEN COALESCE(ie.lake_del_flag, 0) = 0 THEN '1' 
    ELSE '2' 
  END AS CURRENT_STATUS, 
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, 
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, 
  m.HOSP_SCOPE_SOID, 
  m.HOSPITAL_SOID, 
  m.SYS_SOID, 
  CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, 
  ie.created_at AS CREATED_AT, 
  ie.modified_at AS MODIFIED_AT, 
  'WIN60' AS SYS_DATA_SOURCE, 
  '0' AS IS_SYNC, 
  clock_timestamp() AS LOCAL_CREATED_AT, 
  clock_timestamp() AS LOCAL_MODIFIED_AT, 
  CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, 
  CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN ods_win60.inpatient_encounter AS ie ON m.ENCOUNTER_ID_SRC = ie.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ie.hospital_soid 
  LEFT JOIN ods_win60.organization AS org_cur ON ie.current_dept_id = org_cur.org_id 
  LEFT JOIN ods_win60.organization AS org_adm ON ie.adm_dept_id = org_adm.org_id 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_00_attending AS att ON m.ENCOUNTER_ID = att.ENCOUNTER_ID 
  LEFT JOIN public.value_set AS enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id 
  LEFT JOIN public.value_set AS gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id 
WHERE 
  COALESCE(ie.lake_del_flag, 0) = 0; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_01_base_key ON tmp.tmp_pain_qctag_inp_rpt_01_base (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_02_diag; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_02_diag ( 
    ENCOUNTER_ID varchar(64), 
    PRIMARY_DIAG_NO varchar(64), 
    PRIMARY_DIAG_NAME varchar(128), 
    DIAG_CODE_SET varchar(4000), 
    PHN_DIAG_FLAG varchar(8), 
    PHN_FIRST_DIAG_FLAG varchar(8), 
    CANPAIN_DIAG_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_02_diag ( 
    ENCOUNTER_ID, 
    PRIMARY_DIAG_NO, 
    PRIMARY_DIAG_NAME, 
    DIAG_CODE_SET, 
    PHN_DIAG_FLAG, 
    PHN_FIRST_DIAG_FLAG, 
    CANPAIN_DIAG_FLAG 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  MAX( 
    CASE 
      WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_no 
    END 
  ) AS PRIMARY_DIAG_NO, 
  MAX( 
    CASE 
      WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_desc 
    END 
  ) AS PRIMARY_DIAG_NAME, 
  STRING_AGG(DISTINCT dx.diagnosis_no, ',') AS DIAG_CODE_SET, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN dx.diagnosis_no LIKE 'B02.2%' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PHN_DIAG_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN dx.diagnosis_no LIKE 'B02.2%' 
        AND NOT EXISTS ( 
          SELECT 
            1 
          FROM 
            ods_win60.inpatient_encounter AS hist_ie 
            INNER JOIN ods_win60.inp_patient_enc_diagnosis AS hist_dx ON hist_ie.encounter_id = hist_dx.encounter_id 
            AND hist_ie.hospital_soid = hist_dx.hospital_soid 
          WHERE 
            hist_ie.person_id = ie.person_id 
            AND hist_ie.hospital_soid = ie.hospital_soid 
            AND hist_ie.encounter_id <> ie.encounter_id 
            AND hist_dx.diagnosis_no LIKE 'B02.2%' 
            AND COALESCE(hist_ie.lake_del_flag, 0) = 0 
            AND COALESCE(hist_dx.lake_del_flag, 0) = 0 
            AND COALESCE( 
              hist_dx.diagnosis_date, 
              hist_dx.input_at, 
              hist_dx.created_at 
            ) < COALESCE(dx.diagnosis_date, dx.input_at, dx.created_at) 
        ) THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PHN_FIRST_DIAG_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN ( 
          dx.diagnosis_no LIKE 'R52.1%' 
          OR dx.diagnosis_no LIKE 'R52.2%' 
          OR dx.diagnosis_no LIKE 'R52.9%' 
        ) THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CANPAIN_DIAG_FLAG 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN ods_win60.inpatient_encounter AS ie ON m.ENCOUNTER_ID_SRC = ie.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ie.hospital_soid 
  INNER JOIN ods_win60.inp_patient_enc_diagnosis AS dx ON ie.encounter_id = dx.encounter_id 
  AND ie.hospital_soid = dx.hospital_soid 
WHERE 
  COALESCE(dx.lake_del_flag, 0) = 0 
GROUP BY 
  m.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_02_diag_key ON tmp.tmp_pain_qctag_inp_rpt_02_diag (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_surg_evidence; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_03_surg_evidence ( 
    ENCOUNTER_ID varchar(64), 
    SURG_HIT integer, 
    SURG_COMP_HIT integer, 
    SURG_DEATH_HIT integer 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_03_surg_evidence ( 
    ENCOUNTER_ID, 
    SURG_HIT, 
    SURG_COMP_HIT, 
    SURG_DEATH_HIT 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  CASE 
    WHEN UPPER(COALESCE(op.designedoptcode, '')) LIKE '04.2%' 
    OR UPPER(COALESCE(op.designedoptcode, '')) LIKE '04.81%' 
    OR UPPER(COALESCE(op.designedoptcode, '')) LIKE '86.96%' 
    OR UPPER(COALESCE(op.designedoptcode, '')) IN ( 
      '03.9300', 
      '04.9200', 
      '86.0600', 
      '86.0601', 
      '03.9000', 
      '03.9202' 
    ) 
    OR COALESCE(op.designedoptname, '') LIKE '%神经阻滞%' 
    OR COALESCE(op.designedoptname, '') LIKE '%射频%' 
    OR COALESCE(op.designedoptname, '') LIKE '%神经刺激器%' 
    OR COALESCE(op.designedoptname, '') LIKE '%脊髓电刺激%' 
    OR COALESCE(op.designedoptname, '') LIKE '%鞘内%' 
    OR COALESCE(op.designedoptname, '') LIKE '%镇痛泵%' 
    OR COALESCE(ar.realopername, '') LIKE '%神经阻滞%' 
    OR COALESCE(ar.realopername, '') LIKE '%射频%' 
    OR COALESCE(ar.realopername, '') LIKE '%神经刺激器%' 
    OR COALESCE(ar.realopername, '') LIKE '%脊髓电刺激%' 
    OR COALESCE(ar.realopername, '') LIKE '%鞘内%' 
    OR COALESCE(ar.realopername, '') LIKE '%镇痛泵%' THEN 1 
    ELSE 0 
  END AS SURG_HIT, 
  CASE 
    WHEN ( 
      UPPER(COALESCE(op.designedoptcode, '')) LIKE '04.2%' 
      OR UPPER(COALESCE(op.designedoptcode, '')) LIKE '04.81%' 
      OR UPPER(COALESCE(op.designedoptcode, '')) LIKE '86.96%' 
      OR UPPER(COALESCE(op.designedoptcode, '')) IN ( 
        '03.9300', 
        '04.9200', 
        '86.0600', 
        '86.0601', 
        '03.9000', 
        '03.9202' 
      ) 
      OR COALESCE(op.designedoptname, '') LIKE '%神经阻滞%' 
      OR COALESCE(op.designedoptname, '') LIKE '%射频%' 
      OR COALESCE(op.designedoptname, '') LIKE '%神经刺激器%' 
      OR COALESCE(op.designedoptname, '') LIKE '%脊髓电刺激%' 
      OR COALESCE(op.designedoptname, '') LIKE '%鞘内%' 
      OR COALESCE(op.designedoptname, '') LIKE '%镇痛泵%' 
      OR COALESCE(ar.realopername, '') LIKE '%神经阻滞%' 
      OR COALESCE(ar.realopername, '') LIKE '%射频%' 
      OR COALESCE(ar.realopername, '') LIKE '%神经刺激器%' 
      OR COALESCE(ar.realopername, '') LIKE '%脊髓电刺激%' 
      OR COALESCE(ar.realopername, '') LIKE '%鞘内%' 
      OR COALESCE(ar.realopername, '') LIKE '%镇痛泵%' 
    ) 
    AND ( 
      COALESCE(ar.summarycontent, '') LIKE '%并发%' 
      OR COALESCE(ar.summarycontent, '') LIKE '%不良事件%' 
      OR COALESCE(ar.summarycontent, '') LIKE '%感染%' 
      OR COALESCE(ar.summarycontent, '') LIKE '%出血%' 
      OR COALESCE(ar.summarycontent, '') LIKE '%气胸%' 
      OR COALESCE(ar.summarycontent, '') LIKE '%神经功能障碍%' 
      OR COALESCE(ar.summarycontent, '') LIKE '%器官损伤%' 
      OR COALESCE(ar.summarycontent, '') LIKE '%全脊髓麻醉%' 
    ) 
    AND COALESCE(ar.summarycontent, '') NOT LIKE '%无并发%' 
    AND COALESCE(ar.summarycontent, '') NOT LIKE '%未见并发%' 
    AND COALESCE(ar.summarycontent, '') NOT LIKE '%否认并发%' 
    AND COALESCE(ar.summarycontent, '') NOT LIKE '%无不良事件%' THEN 1 
    ELSE 0 
  END AS SURG_COMP_HIT, 
  CASE 
    WHEN CAST(COALESCE(ie.discharge_outcome_code, 0) AS VARCHAR) = '136571' THEN 1 
    ELSE 0 
  END AS SURG_DEATH_HIT 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN ods_win60.inpatient_encounter AS ie ON m.ENCOUNTER_ID_SRC = ie.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ie.hospital_soid 
  INNER JOIN ods_wn_sm.th_busi_operation_info AS op ON ie.inpat_enc_reg_seq_no = op.inhospitalno 
  LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec AS ar ON op.regoptid = ar.regoptid 
WHERE 
  COALESCE(op.lake_del_flag, 0) = 0 
UNION ALL 
SELECT 
  m.ENCOUNTER_ID, 
  CASE 
    WHEN UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '04.2%' 
    OR UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '04.81%' 
    OR UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '86.96%' 
    OR UPPER(COALESCE(sap.icd9_cm3_code, '')) IN ( 
      '03.9300', 
      '04.9200', 
      '86.0600', 
      '86.0601', 
      '03.9000', 
      '03.9202' 
    ) 
    OR COALESCE(sap.surgery_name, '') LIKE '%神经阻滞%' 
    OR COALESCE(sap.surgery_name, '') LIKE '%射频%' 
    OR COALESCE(sap.surgery_name, '') LIKE '%神经刺激器%' 
    OR COALESCE(sap.surgery_name, '') LIKE '%脊髓电刺激%' 
    OR COALESCE(sap.surgery_name, '') LIKE '%鞘内%' 
    OR COALESCE(sap.surgery_name, '') LIKE '%镇痛泵%' THEN 1 
    ELSE 0 
  END AS SURG_HIT, 
  CASE 
    WHEN ( 
      UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '04.2%' 
      OR UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '04.81%' 
      OR UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '86.96%' 
      OR UPPER(COALESCE(sap.icd9_cm3_code, '')) IN ( 
        '03.9300', 
        '04.9200', 
        '86.0600', 
        '86.0601', 
        '03.9000', 
        '03.9202' 
      ) 
      OR COALESCE(sap.surgery_name, '') LIKE '%神经阻滞%' 
      OR COALESCE(sap.surgery_name, '') LIKE '%射频%' 
      OR COALESCE(sap.surgery_name, '') LIKE '%神经刺激器%' 
      OR COALESCE(sap.surgery_name, '') LIKE '%脊髓电刺激%' 
      OR COALESCE(sap.surgery_name, '') LIKE '%鞘内%' 
      OR COALESCE(sap.surgery_name, '') LIKE '%镇痛泵%' 
    ) 
    AND ( 
      CAST(COALESCE(sp.infected_flag, 0) AS VARCHAR) = '98175' 
      OR CAST( 
        COALESCE(sp.unplanned_reoperation_flag, 0) AS VARCHAR 
      ) = '98175' 
      OR CAST(COALESCE(sp.unplanned_2nd_surg_flag, 0) AS VARCHAR) = '98175' 
    ) THEN 1 
    ELSE 0 
  END AS SURG_COMP_HIT, 
  CASE 
    WHEN CAST(COALESCE(ie.discharge_outcome_code, 0) AS VARCHAR) = '136571' THEN 1 
    ELSE 0 
  END AS SURG_DEATH_HIT 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN ods_win60.inpatient_encounter AS ie ON m.ENCOUNTER_ID_SRC = ie.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ie.hospital_soid 
  INNER JOIN ods_win60.inp_surgical_plan AS sp ON ie.encounter_id = sp.encounter_id 
  AND ie.hospital_soid = sp.hospital_soid 
  INNER JOIN ods_win60.inp_surgical_anesthesia_plan AS sap ON sp.cli_order_item_id = sap.cli_order_item_id 
  AND sp.hospital_soid = sap.hospital_soid 
WHERE 
  COALESCE(sp.lake_del_flag, 0) = 0 
  AND COALESCE(sap.lake_del_flag, 0) = 0; 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_surg; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_03_surg ( 
    ENCOUNTER_ID varchar(64), 
    SURG_FLAG varchar(8), 
    SURG_COMP_FLAG varchar(8), 
    SURG_DEATH_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_03_surg 
SELECT 
  ENCOUNTER_ID, 
  CASE 
    WHEN MAX(SURG_HIT) = 1 THEN '98175' 
    ELSE '98176' 
  END AS SURG_FLAG, 
  CASE 
    WHEN MAX(SURG_HIT) = 1 
    AND MAX(SURG_COMP_HIT) = 1 THEN '98175' 
    ELSE '98176' 
  END AS SURG_COMP_FLAG, 
  CASE 
    WHEN MAX(SURG_HIT) = 1 
    AND MAX(SURG_DEATH_HIT) = 1 THEN '98175' 
    ELSE '98176' 
  END AS SURG_DEATH_FLAG 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_03_surg_evidence 
GROUP BY 
  ENCOUNTER_ID; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_03_surg_key ON tmp.tmp_pain_qctag_inp_rpt_03_surg (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_04_order; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_04_order ( 
    ENCOUNTER_ID varchar(64), 
    TRT_FLAG varchar(8), 
    PHN_1LDRUG_FLAG varchar(8), 
    OPIOID_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_04_order ( 
    ENCOUNTER_ID, 
    TRT_FLAG, 
    PHN_1LDRUG_FLAG, 
    OPIOID_FLAG 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN oi.cli_order_item_id IS NOT NULL THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS TRT_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN ( 
          COALESCE(oi.order_item_content, '') LIKE '%普瑞巴林%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%加巴喷丁%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%阿米替林%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%多塞平%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%卡马西平%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%奥卡西平%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%利多卡因%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%文拉法辛%' 
        ) THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PHN_1LDRUG_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN ( 
          COALESCE(oi.order_item_content, '') LIKE '%芬太尼%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%舒芬太尼%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%瑞芬太尼%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%吗啡%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%哌替啶%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%氢吗啡酮%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%曲马多%' 
          OR COALESCE(oi.order_item_content, '') LIKE '%羟考酮%' 
        ) THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS OPIOID_FLAG 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN ods_win60.inp_cli_order_item AS oi ON m.ENCOUNTER_ID_SRC = oi.encounter_id 
  AND m.HOSPITAL_SOID_SRC = oi.hospital_soid 
WHERE 
  COALESCE(oi.lake_del_flag, 0) = 0 
GROUP BY 
  m.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_04_order_key ON tmp.tmp_pain_qctag_inp_rpt_04_order (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_05_score; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_05_score ( 
    ENCOUNTER_ID varchar(64), 
    SCORE_AT TIMESTAMP, 
    SCORE_VALUE NUMERIC, 
    INTENSITY_SCORE_FLAG VARCHAR(8), 
    PAINEVAL_8H_HIT VARCHAR(8), 
    FULLEVAL_24H_HIT VARCHAR(8), 
    MENTALEVAL_HIT VARCHAR(8) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_05_score ( 
    ENCOUNTER_ID, 
    SCORE_AT, 
    SCORE_VALUE, 
    INTENSITY_SCORE_FLAG, 
    PAINEVAL_8H_HIT, 
    FULLEVAL_24H_HIT, 
    MENTALEVAL_HIT 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  cm.chart_main_at AS SCORE_AT, 
  COALESCE( 
    civ.number_value, 
    CASE 
      WHEN civ.string_value ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(civ.string_value AS NUMERIC) 
    END, 
    CASE 
      WHEN civ.chart_item_value_content ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(civ.chart_item_value_content AS NUMERIC) 
    END, 
    CASE 
      WHEN civ.chart_item_value_content_desc ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(civ.chart_item_value_content_desc AS NUMERIC) 
    END, 
    civ.chart_assess_item_option_score 
  ) AS SCORE_VALUE, 
  CASE 
    WHEN COALESCE(civ.chart_item_name, '') = '疼痛评分' 
    OR UPPER( 
      COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(civ.chart_item_value_content_desc, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
    ) LIKE '%VAS%' 
    OR UPPER( 
      COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(civ.chart_item_value_content_desc, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
    ) LIKE '%NRS%' 
    OR UPPER( 
      COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(civ.chart_item_value_content_desc, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
    ) LIKE '%VRS%' 
    OR UPPER( 
      COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(civ.chart_item_value_content_desc, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
    ) LIKE '%FPS%' THEN '98175' 
    ELSE '98176' 
  END AS INTENSITY_SCORE_FLAG, 
  CASE 
    WHEN ( 
      COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.string_value, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
    ) ~ * '(疼痛|VAS|NRS|VRS|FPS)' 
    AND cm.chart_main_at BETWEEN b.ADMIT_AT 
    AND b.ADMIT_AT + INTERVAL '8 hours' THEN '98175' 
    ELSE '98176' 
  END AS PAINEVAL_8H_HIT, 
  CASE 
    WHEN ( 
      COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.string_value, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
    ) ~ * '(BPI|简明疼痛评估|全面评估|疼痛综合评定)' 
    AND cm.chart_main_at BETWEEN b.ADMIT_AT 
    AND b.ADMIT_AT + INTERVAL '24 hours' THEN '98175' 
    ELSE '98176' 
  END AS FULLEVAL_24H_HIT, 
  CASE 
    WHEN ( 
      COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
    ) ~ * '(GAD-7|PHQ-9|焦虑|抑郁|精神心理)' THEN '98175' 
    ELSE '98176' 
  END AS MENTALEVAL_HIT 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN tmp.tmp_pain_qctag_inp_rpt_01_base AS b ON m.ENCOUNTER_ID = b.ENCOUNTER_ID 
  INNER JOIN ods_win60.chart_main AS cm ON m.ENCOUNTER_ID_SRC = cm.encounter_id 
  AND m.HOSPITAL_SOID_SRC = cm.hospital_soid 
  INNER JOIN ods_win60.chart_item_value AS civ ON cm.chart_main_id = civ.chart_main_id 
  AND cm.hospital_soid = civ.hospital_soid 
  LEFT JOIN ods_win60.nis_chart_base_template AS nbt ON cm.chart_template_id = nbt.chart_template_id 
  AND cm.hospital_soid = nbt.hospital_soid 
WHERE 
  COALESCE(cm.lake_del_flag, 0) = 0 
  AND COALESCE(civ.lake_del_flag, 0) = 0 
  AND ( 
    COALESCE(civ.chart_item_name, '') || ' ' || COALESCE(civ.string_value, '') || ' ' || COALESCE(civ.chart_item_value_content, '') || ' ' || COALESCE(civ.chart_item_value_content_desc, '') || ' ' || COALESCE(nbt.chart_template_name, '') 
  ) ~ * '(疼痛|VAS|NRS|VRS|FPS|BPI|GAD-7|PHQ-9|焦虑|抑郁|精神心理)'; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_05_score_key ON tmp.tmp_pain_qctag_inp_rpt_05_score (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_06_score_first; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_06_score_first ( 
    ENCOUNTER_ID varchar(64), 
    FIRST_SCORE_AT TIMESTAMP, 
    FIRST_SCORE NUMERIC 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_06_score_first (ENCOUNTER_ID, FIRST_SCORE_AT, FIRST_SCORE) 
SELECT 
  DISTINCT ON (s.ENCOUNTER_ID) s.ENCOUNTER_ID, 
  s.SCORE_AT AS FIRST_SCORE_AT, 
  s.SCORE_VALUE AS FIRST_SCORE 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN tmp.tmp_pain_qctag_inp_rpt_01_base AS b ON m.ENCOUNTER_ID = b.ENCOUNTER_ID 
  INNER JOIN tmp.tmp_pain_qctag_inp_rpt_05_score AS s ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
WHERE 
  s.SCORE_VALUE IS NOT NULL 
  AND s.SCORE_VALUE BETWEEN 0 AND 10 
  AND s.INTENSITY_SCORE_FLAG = '98175' 
  AND s.SCORE_AT BETWEEN b.ADMIT_AT 
  AND b.ADMIT_AT + INTERVAL '24 hours' 
ORDER BY 
  s.ENCOUNTER_ID, 
  s.SCORE_AT ASC; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_06_score_first_key ON tmp.tmp_pain_qctag_inp_rpt_06_score_first (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_07_score_last; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_07_score_last ( 
    ENCOUNTER_ID varchar(64), 
    LAST_SCORE_AT TIMESTAMP, 
    LAST_SCORE NUMERIC 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_07_score_last (ENCOUNTER_ID, LAST_SCORE_AT, LAST_SCORE) 
SELECT 
  DISTINCT ON (s.ENCOUNTER_ID) s.ENCOUNTER_ID, 
  s.SCORE_AT AS LAST_SCORE_AT, 
  s.SCORE_VALUE AS LAST_SCORE 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN tmp.tmp_pain_qctag_inp_rpt_06_score_first AS sf ON m.ENCOUNTER_ID = sf.ENCOUNTER_ID 
  INNER JOIN tmp.tmp_pain_qctag_inp_rpt_05_score AS s ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
WHERE 
  s.SCORE_VALUE IS NOT NULL 
  AND s.SCORE_VALUE BETWEEN 0 AND 10 
  AND s.INTENSITY_SCORE_FLAG = '98175' 
  AND s.SCORE_AT >= sf.FIRST_SCORE_AT + INTERVAL '6 days' 
  AND s.SCORE_AT <= sf.FIRST_SCORE_AT + INTERVAL '10 days' 
ORDER BY 
  s.ENCOUNTER_ID, 
  ABS( 
    EXTRACT( 
      EPOCH 
      FROM 
        (s.SCORE_AT - (sf.FIRST_SCORE_AT + INTERVAL '7 days')) 
    ) 
  ), 
  s.SCORE_AT; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_07_score_last_key ON tmp.tmp_pain_qctag_inp_rpt_07_score_last (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_08_emr; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_08_emr ( 
    ENCOUNTER_ID varchar(64), 
    PAINEVAL_8H_EMR_FLAG VARCHAR(8), 
    FULLEVAL_24H_EMR_FLAG VARCHAR(8), 
    MENTALEVAL_FLAG varchar(8), 
    MODSEV_EMR_FLAG VARCHAR(8), 
    CANPAIN_EFF_TEXT_FLAG VARCHAR(8) 
  ); 

INSERT INTO 
  tmp.tmp_pain_qctag_inp_rpt_08_emr ( 
    ENCOUNTER_ID, 
    PAINEVAL_8H_EMR_FLAG, 
    FULLEVAL_24H_EMR_FLAG, 
    MENTALEVAL_FLAG, 
    MODSEV_EMR_FLAG, 
    CANPAIN_EFF_TEXT_FLAG 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN ( 
          COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%疼痛评估%' 
          OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%VAS%' 
          OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%NRS%' 
          OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%VRS%' 
          OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%FPS%' 
        ) 
        AND COALESCE(ec.created_at, ec.modified_at) BETWEEN b.ADMIT_AT 
        AND b.ADMIT_AT + INTERVAL '8 hours' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PAINEVAL_8H_EMR_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN ( 
          COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%BPI%' 
          OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%简明疼痛评估%' 
          OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%全面评估%' 
          OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%疼痛综合评定%' 
        ) 
        AND COALESCE(ec.created_at, ec.modified_at) BETWEEN b.ADMIT_AT 
        AND b.ADMIT_AT + INTERVAL '24 hours' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS FULLEVAL_24H_EMR_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%GAD-7%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%PHQ-9%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%焦虑%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%抑郁%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%精神心理%' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS MENTALEVAL_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%中度疼痛%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%重度疼痛%' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS MODSEV_EMR_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%爆发痛%少于3次%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%爆发痛减少%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%功能改善%' 
        OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%剂量减少%' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CANPAIN_EFF_TEXT_FLAG 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_main AS m 
  INNER JOIN tmp.tmp_pain_qctag_inp_rpt_01_base AS b ON m.ENCOUNTER_ID = b.ENCOUNTER_ID 
  INNER JOIN ods_win60.inpatient_emr_content AS ec ON m.ENCOUNTER_ID_SRC = ec.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ec.hospital_soid 
WHERE 
  COALESCE(ec.is_del, 0) = 0 
GROUP BY 
  m.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_pain_qctag_inp_rpt_08_emr_key ON tmp.tmp_pain_qctag_inp_rpt_08_emr (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_pain_qctag_inp_rpt_99_final; 

CREATE TABLE 
  tmp.tmp_pain_qctag_inp_rpt_99_final ( 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    PERSON_ID varchar(64), 
    FULL_NAME varchar(128), 
    BIRTH_DATE DATE, 
    GENDER_CODE varchar(64), 
    GENDER_NO varchar(64), 
    GENDER_NAME varchar(128), 
    RECORD_AT TIMESTAMP, 
    ADMIT_AT TIMESTAMP, 
    ADMIT_DEPT_ID varchar(64), 
    ADMIT_DEPT_NO varchar(32), 
    ADMIT_DEPT_NAME varchar(64), 
    DISCHARGE_AT TIMESTAMP, 
    DISCH_DEPT_ID varchar(64), 
    DISCH_DEPT_NO varchar(32), 
    DISCH_DEPT_NAME varchar(64), 
    ATTENDING_DOCTOR_ID varchar(64), 
    ATTENDING_DOCTOR_NO varchar(64), 
    ATTENDING_DOCTOR_NAME varchar(128), 
    PRIMARY_DIAG_NO varchar(64), 
    PRIMARY_DIAG_NAME varchar(128), 
    DIAG_CODE_SET varchar(4000), 
    PHN_DIAG_FLAG varchar(8), 
    PHN_FIRST_DIAG_FLAG varchar(8), 
    CANPAIN_DIAG_FLAG varchar(8), 
    PAINEVAL_8H_FLAG varchar(8), 
    FULLEVAL_24H_FLAG varchar(8), 
    MENTALEVAL_FLAG varchar(8), 
    MODSEV_FLAG varchar(8), 
    TRT_FLAG varchar(8), 
    PHN_1LDRUG_FLAG varchar(8), 
    OPIOID_FLAG varchar(8), 
    SURG_FLAG varchar(8), 
    SURG_COMP_FLAG varchar(8), 
    SURG_DEATH_FLAG varchar(8), 
    PHN_TRT_EFF_FLAG varchar(8), 
    CANPAIN_TRT_EFF_FLAG varchar(8), 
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
  tmp.tmp_pain_qctag_inp_rpt_99_final ( 
    ENCOUNTER_ID, 
    -- 就诊标识 注释与示例：关联INP_ENCOUNTER表 
    ENCOUNTER_TYPE_CODE, 
    -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 
    ENCOUNTER_TYPE_NO, 
    -- 就诊类型编码 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验 
    ENCOUNTER_TYPE_NAME, 
    -- 就诊类型名称 
    PERSON_ID, 
    -- 个人信息标识 注释与示例：关联PERSON表 
    FULL_NAME, 
    -- 姓名 
    BIRTH_DATE, 
    -- 出生日期 
    GENDER_CODE, 
    -- 性别代码 术语或枚举：12535 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别 
    GENDER_NO, 
    -- 性别编码 
    GENDER_NAME, 
    -- 性别名称 
    RECORD_AT, 
    -- 记录时间 
    ADMIT_AT, 
    -- 入院时间 
    ADMIT_DEPT_ID, 
    -- 入院科室标识 注释与示例：关联字典表科室DICT_DEPT 
    ADMIT_DEPT_NO, 
    -- 入院科室编码 注释与示例：关联字典表科室DICT_DEPT 
    ADMIT_DEPT_NAME, 
    -- 入院科室名称 
    DISCHARGE_AT, 
    -- 出院时间 
    DISCH_DEPT_ID, 
    -- 出院科室标识 注释与示例：关联字典表科室DICT_DEPT 
    DISCH_DEPT_NO, 
    -- 出院科室编码 注释与示例：关联字典表科室DICT_DEPT 
    DISCH_DEPT_NAME, 
    -- 出院科室名称 
    ATTENDING_DOCTOR_ID, 
    -- 主治医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
    ATTENDING_DOCTOR_NO, 
    -- 主治医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
    ATTENDING_DOCTOR_NAME, 
    -- 主治医生姓名 
    PRIMARY_DIAG_NO, 
    -- 主诊断编码 注释与示例：ICD-10编码 
    PRIMARY_DIAG_NAME, 
    -- 主诊断名称 注释与示例：ICD-10诊断名称 
    DIAG_CODE_SET, 
    -- 诊断代码集 注释与示例：ICD-10编码,JSON格式所有出院诊断编码，用于诊断标签判定 
    PHN_DIAG_FLAG, 
    -- PHN诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含带状疱疹后神经痛(B02.2) 
    PHN_FIRST_DIAG_FLAG, 
    -- PHN初诊标志 术语或枚举：98175:是,98176:否 注释与示例：在本院首次诊断为带状疱疹后神经痛 
    CANPAIN_DIAG_FLAG, 
    -- 癌症疼痛诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含癌症疼痛(R52.1/R52.2/R52.9) 
    PAINEVAL_8H_FLAG, 
    -- 入院8h内疼痛评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院8h内使用VAS/NRS/VRS/FPS-R完成疼痛程度评估 
    FULLEVAL_24H_FLAG, 
    -- 入院24h内疼痛全面评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院24h内使用BPI等方法完成疼痛程度/性质/部位全面评估 
    MENTALEVAL_FLAG, 
    -- 精神心理评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：使用GAD-7/PHQ-9或其他量表完成精神心理评估 
    MODSEV_FLAG, 
    -- 中重度疼痛标志 术语或枚举：98175:是,98176:否 注释与示例：VAS或NRS疼痛评分≥4分 
    TRT_FLAG, 
    -- 治疗标志 术语或枚举：98175:是,98176:否 
    PHN_1LDRUG_FLAG, 
    -- PHN一线药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用PHN一线药物(钙离子通道调节剂/钠离子通道阻断剂/抗抑郁药) 
    OPIOID_FLAG, 
    -- 阿片类药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用阿片类药物治疗 
    SURG_FLAG, 
    -- 疼痛手术治疗标志 术语或枚举：98175:是,98176:否 注释与示例：行疼痛相关手术(颅和周围神经破坏术04.2x/神经刺激器导线置入03.9300+04.9200/输注泵置入86.0600+86.0601) 
    SURG_COMP_FLAG, 
    -- 疼痛手术并发症标志 术语或枚举：98175:是,98176:否 注释与示例：术后发生并发症(感染/出血/气胸/神经功能障碍/器官组织损伤/全脊髓麻醉) 
    SURG_DEATH_FLAG, 
    -- 疼痛手术术后院内死亡标志 术语或枚举：98175:是,98176:否 注释与示例：出院方式为死亡(术后院内死亡) 
    PHN_TRT_EFF_FLAG, 
    -- PHN治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：住院治疗1周后VAS/NRS疼痛评分较基线降低≥30% 
    CANPAIN_TRT_EFF_FLAG, 
    -- 癌症疼痛治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：满足(VAS/NRS评分＜3分,评分较基线下降＞50%,止痛药物剂量较基线减量＞50%,每日爆发痛＜3次,躯体功能状态改善)任一条 
    CURRENT_STATUS, 
    -- 当前记录状态 术语或枚举：1:启用；2:停用 
    HOSPITAL_AREA_ID, 
    -- 院区标识 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供) 
    HOSPITAL_AREA_NO, 
    -- 院区编码 注释与示例：填写业务活动发生院区编码 
    HOSP_SCOPE_SOID, 
    -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供) 
    HOSPITAL_SOID, 
    -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 
    SYS_SOID, 
    -- 系统SOID 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符) 
    IS_DEL, 
    -- 逻辑删除 
    CREATED_AT, 
    -- 创建日期时间 
    MODIFIED_AT, 
    -- 最后修改日期时间 
    SYS_DATA_SOURCE, 
    -- SYS_DATA_SOURCE 
    IS_SYNC, 
    -- IS_SYNC 
    LOCAL_CREATED_AT, 
    -- LOCAL_CREATED_AT 
    LOCAL_MODIFIED_AT, 
    -- LOCAL_MODIFIED_AT 
    SOURCE_TABLE_CREATED_AT, 
    -- SOURCE_TABLE_CREATED_AT 
    LOCAL_TABLE_CREATED_AT -- LOCAL_TABLE_CREATED_AT 
  ) 
SELECT 
  b.ENCOUNTER_ID AS ENCOUNTER_ID, 
  -- 就诊标识 注释与示例：关联INP_ENCOUNTER表 
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 
  b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编码 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验 
  b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  b.PERSON_ID AS PERSON_ID, 
  -- 个人信息标识 注释与示例：关联PERSON表 
  b.FULL_NAME AS FULL_NAME, 
  -- 姓名 
  b.BIRTH_DATE AS BIRTH_DATE, 
  -- 出生日期 
  b.GENDER_CODE AS GENDER_CODE, 
  -- 性别代码 术语或枚举：12535 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别 
  b.GENDER_NO AS GENDER_NO, 
  -- 性别编码 
  b.GENDER_NAME AS GENDER_NAME, 
  -- 性别名称 
  b.RECORD_AT AS RECORD_AT, 
  -- 记录时间 
  b.ADMIT_AT AS ADMIT_AT, 
  -- 入院时间 
  b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID, 
  -- 入院科室标识 注释与示例：关联字典表科室DICT_DEPT 
  b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO, 
  -- 入院科室编码 注释与示例：关联字典表科室DICT_DEPT 
  b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME, 
  -- 入院科室名称 
  b.DISCHARGE_AT AS DISCHARGE_AT, 
  -- 出院时间 
  b.DISCH_DEPT_ID AS DISCH_DEPT_ID, 
  -- 出院科室标识 注释与示例：关联字典表科室DICT_DEPT 
  b.DISCH_DEPT_NO AS DISCH_DEPT_NO, 
  -- 出院科室编码 注释与示例：关联字典表科室DICT_DEPT 
  b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME, 
  -- 出院科室名称 
  b.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, 
  -- 主治医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
  b.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, 
  -- 主治医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
  b.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, 
  -- 主治医生姓名 
  d.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, 
  -- 主诊断编码 注释与示例：ICD-10编码 
  d.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, 
  -- 主诊断名称 注释与示例：ICD-10诊断名称 
  d.DIAG_CODE_SET AS DIAG_CODE_SET, 
  -- 诊断代码集 注释与示例：ICD-10编码,JSON格式所有出院诊断编码，用于诊断标签判定 
  COALESCE(d.PHN_DIAG_FLAG, '98176') AS PHN_DIAG_FLAG, 
  -- PHN诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含带状疱疹后神经痛(B02.2) 
  COALESCE(d.PHN_FIRST_DIAG_FLAG, '98176') AS PHN_FIRST_DIAG_FLAG, 
  -- PHN初诊标志 术语或枚举：98175:是,98176:否 注释与示例：在本院首次诊断为带状疱疹后神经痛 
  COALESCE(d.CANPAIN_DIAG_FLAG, '98176') AS CANPAIN_DIAG_FLAG, 
  -- 癌症疼痛诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含癌症疼痛(R52.1/R52.2/R52.9) 
  CASE 
    WHEN COALESCE(e.PAINEVAL_8H_EMR_FLAG, '98176') = '98175' 
    OR MAX( 
      CASE 
        WHEN sc.PAINEVAL_8H_HIT = '98175' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PAINEVAL_8H_FLAG, 
  -- 入院8h内疼痛评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院8h内使用VAS/NRS/VRS/FPS-R完成疼痛程度评估 
  CASE 
    WHEN COALESCE(e.FULLEVAL_24H_EMR_FLAG, '98176') = '98175' 
    OR MAX( 
      CASE 
        WHEN sc.FULLEVAL_24H_HIT = '98175' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS FULLEVAL_24H_FLAG, 
  -- 入院24h内疼痛全面评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院24h内使用BPI等方法完成疼痛程度/性质/部位全面评估 
  CASE 
    WHEN COALESCE(d.PHN_DIAG_FLAG, '98176') = '98175' 
    AND ( 
      COALESCE(e.MENTALEVAL_FLAG, '98176') = '98175' 
      OR MAX( 
        CASE 
          WHEN sc.MENTALEVAL_HIT = '98175' THEN 1 
          ELSE 0 
        END 
      ) = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS MENTALEVAL_FLAG, 
  -- 精神心理评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：使用GAD-7/PHQ-9或其他量表完成精神心理评估 
  CASE 
    WHEN COALESCE(e.MODSEV_EMR_FLAG, '98176') = '98175' 
    OR MAX( 
      CASE 
        WHEN sc.INTENSITY_SCORE_FLAG = '98175' 
        AND sc.SCORE_VALUE >= 4 THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS MODSEV_FLAG, 
  -- 中重度疼痛标志 术语或枚举：98175:是,98176:否 注释与示例：VAS或NRS疼痛评分≥4分 
  CASE 
    WHEN COALESCE(o.TRT_FLAG, '98176') = '98175' 
    OR COALESCE(s.SURG_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS TRT_FLAG, 
  -- 治疗标志 术语或枚举：98175:是,98176:否 
  CASE 
    WHEN COALESCE(d.PHN_FIRST_DIAG_FLAG, '98176') = '98175' 
    AND COALESCE(o.PHN_1LDRUG_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS PHN_1LDRUG_FLAG, 
  -- PHN一线药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用PHN一线药物(钙离子通道调节剂/钠离子通道阻断剂/抗抑郁药) 
  CASE 
    WHEN COALESCE(d.CANPAIN_DIAG_FLAG, '98176') = '98175' 
    AND ( 
      COALESCE(e.MODSEV_EMR_FLAG, '98176') = '98175' 
      OR MAX( 
        CASE 
          WHEN sc.INTENSITY_SCORE_FLAG = '98175' 
          AND sc.SCORE_VALUE >= 4 THEN 1 
          ELSE 0 
        END 
      ) = 1 
    ) 
    AND COALESCE(o.OPIOID_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS OPIOID_FLAG, 
  -- 阿片类药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用阿片类药物治疗 
  COALESCE(s.SURG_FLAG, '98176') AS SURG_FLAG, 
  -- 疼痛手术治疗标志 术语或枚举：98175:是,98176:否 注释与示例：行疼痛相关手术(颅和周围神经破坏术04.2x/神经刺激器导线置入03.9300+04.9200/输注泵置入86.0600+86.0601) 
  COALESCE(s.SURG_COMP_FLAG, '98176') AS SURG_COMP_FLAG, 
  -- 疼痛手术并发症标志 术语或枚举：98175:是,98176:否 注释与示例：术后发生并发症(感染/出血/气胸/神经功能障碍/器官组织损伤/全脊髓麻醉) 
  COALESCE(s.SURG_DEATH_FLAG, '98176') AS SURG_DEATH_FLAG, 
  -- 疼痛手术术后院内死亡标志 术语或枚举：98175:是,98176:否 注释与示例：出院方式为死亡(术后院内死亡) 
  CASE 
    WHEN COALESCE(d.PHN_DIAG_FLAG, '98176') = '98175' 
    AND sf.FIRST_SCORE > 0 
    AND sl.LAST_SCORE IS NOT NULL 
    AND sf.FIRST_SCORE_AT IS NOT NULL 
    AND sl.LAST_SCORE_AT >= sf.FIRST_SCORE_AT + INTERVAL '6 days' 
    AND sl.LAST_SCORE_AT <= sf.FIRST_SCORE_AT + INTERVAL '10 days' 
    AND (sf.FIRST_SCORE - sl.LAST_SCORE) / sf.FIRST_SCORE >= 0.3 THEN '98175' 
    ELSE '98176' 
  END AS PHN_TRT_EFF_FLAG, 
  -- PHN治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：住院治疗1周后VAS/NRS疼痛评分较基线降低≥30% 
  CASE 
    WHEN COALESCE(d.CANPAIN_DIAG_FLAG, '98176') = '98175' 
    AND ( 
      COALESCE(e.CANPAIN_EFF_TEXT_FLAG, '98176') = '98175' 
      OR sl.LAST_SCORE < 3 
      OR ( 
        sf.FIRST_SCORE > 0 
        AND sl.LAST_SCORE IS NOT NULL 
        AND (sf.FIRST_SCORE - sl.LAST_SCORE) / sf.FIRST_SCORE >= 0.5 
      ) 
    ) THEN '98175' 
    ELSE '98176' 
  END AS CANPAIN_TRT_EFF_FLAG, 
  -- 癌症疼痛治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：满足(VAS/NRS评分＜3分,评分较基线下降＞50%,止痛药物剂量较基线减量＞50%,每日爆发痛＜3次,躯体功能状态改善)任一条 
  b.CURRENT_STATUS AS CURRENT_STATUS, 
  -- 当前记录状态 术语或枚举：1:启用；2:停用 
  b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, 
  -- 院区标识 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供) 
  b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, 
  -- 院区编码 注释与示例：填写业务活动发生院区编码 
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供) 
  b.HOSPITAL_SOID AS HOSPITAL_SOID, 
  -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 
  b.SYS_SOID AS SYS_SOID, 
  -- 系统SOID 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符) 
  b.IS_DEL AS IS_DEL, 
  -- 逻辑删除 
  b.CREATED_AT AS CREATED_AT, 
  -- 创建日期时间 
  b.MODIFIED_AT AS MODIFIED_AT, 
  -- 最后修改日期时间 
  b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, 
  -- SYS_DATA_SOURCE 
  b.IS_SYNC AS IS_SYNC, 
  -- IS_SYNC 
  b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, 
  -- LOCAL_CREATED_AT 
  b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, 
  -- LOCAL_MODIFIED_AT 
  b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, 
  -- SOURCE_TABLE_CREATED_AT 
  b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- LOCAL_TABLE_CREATED_AT 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_01_base AS b 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_02_diag AS d ON b.ENCOUNTER_ID = d.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_03_surg AS s ON b.ENCOUNTER_ID = s.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_04_order AS o ON b.ENCOUNTER_ID = o.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_05_score AS sc ON b.ENCOUNTER_ID = sc.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_06_score_first AS sf ON b.ENCOUNTER_ID = sf.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_07_score_last AS sl ON b.ENCOUNTER_ID = sl.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_08_emr AS e ON b.ENCOUNTER_ID = e.ENCOUNTER_ID 
GROUP BY 
  b.ENCOUNTER_ID, 
  b.HOSP_SCOPE_SOID, 
  b.HOSPITAL_SOID, 
  b.SYS_SOID, 
  b.ENCOUNTER_TYPE_CODE, 
  b.ENCOUNTER_TYPE_NO, 
  b.ENCOUNTER_TYPE_NAME, 
  b.PERSON_ID, 
  b.FULL_NAME, 
  b.BIRTH_DATE, 
  b.GENDER_CODE, 
  b.GENDER_NO, 
  b.GENDER_NAME, 
  b.RECORD_AT, 
  b.ADMIT_AT, 
  b.ADMIT_DEPT_ID, 
  b.ADMIT_DEPT_NO, 
  b.ADMIT_DEPT_NAME, 
  b.DISCHARGE_AT, 
  b.DISCH_DEPT_ID, 
  b.DISCH_DEPT_NO, 
  b.DISCH_DEPT_NAME, 
  b.ATTENDING_DOCTOR_ID, 
  b.ATTENDING_DOCTOR_NO, 
  b.ATTENDING_DOCTOR_NAME, 
  b.CURRENT_STATUS, 
  b.HOSPITAL_AREA_ID, 
  b.HOSPITAL_AREA_NO, 
  b.IS_DEL, 
  b.CREATED_AT, 
  b.MODIFIED_AT, 
  b.SYS_DATA_SOURCE, 
  b.IS_SYNC, 
  b.LOCAL_CREATED_AT, 
  b.LOCAL_MODIFIED_AT, 
  b.SOURCE_TABLE_CREATED_AT, 
  b.LOCAL_TABLE_CREATED_AT, 
  d.PRIMARY_DIAG_NO, 
  d.PRIMARY_DIAG_NAME, 
  d.DIAG_CODE_SET, 
  d.PHN_DIAG_FLAG, 
  d.PHN_FIRST_DIAG_FLAG, 
  d.CANPAIN_DIAG_FLAG, 
  s.SURG_FLAG, 
  s.SURG_COMP_FLAG, 
  s.SURG_DEATH_FLAG, 
  o.TRT_FLAG, 
  o.PHN_1LDRUG_FLAG, 
  o.OPIOID_FLAG, 
  sf.FIRST_SCORE_AT, 
  sf.FIRST_SCORE, 
  sl.LAST_SCORE_AT, 
  sl.LAST_SCORE, 
  e.PAINEVAL_8H_EMR_FLAG, 
  e.FULLEVAL_24H_EMR_FLAG, 
  e.MENTALEVAL_FLAG, 
  e.MODSEV_EMR_FLAG, 
  e.CANPAIN_EFF_TEXT_FLAG; 

-- 增量删除目标表 
DELETE FROM 
  public.PAIN_QCTAG_INP_RPT AS t USING tmp.tmp_pain_qctag_inp_rpt_99_final AS f 
WHERE 
  t.ENCOUNTER_ID = f.ENCOUNTER_ID 
  AND t.SYS_SOID = f.SYS_SOID 
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID; 

INSERT INTO 
  public.PAIN_QCTAG_INP_RPT ( 
    ENCOUNTER_ID, 
    -- 就诊标识 注释与示例：关联INP_ENCOUNTER表 
    ENCOUNTER_TYPE_CODE, 
    -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 
    ENCOUNTER_TYPE_NO, 
    -- 就诊类型编码 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验 
    ENCOUNTER_TYPE_NAME, 
    -- 就诊类型名称 
    PERSON_ID, 
    -- 个人信息标识 注释与示例：关联PERSON表 
    FULL_NAME, 
    -- 姓名 
    BIRTH_DATE, 
    -- 出生日期 
    GENDER_CODE, 
    -- 性别代码 术语或枚举：12535 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别 
    GENDER_NO, 
    -- 性别编码 
    GENDER_NAME, 
    -- 性别名称 
    RECORD_AT, 
    -- 记录时间 
    ADMIT_AT, 
    -- 入院时间 
    ADMIT_DEPT_ID, 
    -- 入院科室标识 注释与示例：关联字典表科室DICT_DEPT 
    ADMIT_DEPT_NO, 
    -- 入院科室编码 注释与示例：关联字典表科室DICT_DEPT 
    ADMIT_DEPT_NAME, 
    -- 入院科室名称 
    DISCHARGE_AT, 
    -- 出院时间 
    DISCH_DEPT_ID, 
    -- 出院科室标识 注释与示例：关联字典表科室DICT_DEPT 
    DISCH_DEPT_NO, 
    -- 出院科室编码 注释与示例：关联字典表科室DICT_DEPT 
    DISCH_DEPT_NAME, 
    -- 出院科室名称 
    ATTENDING_DOCTOR_ID, 
    -- 主治医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
    ATTENDING_DOCTOR_NO, 
    -- 主治医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
    ATTENDING_DOCTOR_NAME, 
    -- 主治医生姓名 
    PRIMARY_DIAG_NO, 
    -- 主诊断编码 注释与示例：ICD-10编码 
    PRIMARY_DIAG_NAME, 
    -- 主诊断名称 注释与示例：ICD-10诊断名称 
    DIAG_CODE_SET, 
    -- 诊断代码集 注释与示例：ICD-10编码,JSON格式所有出院诊断编码，用于诊断标签判定 
    PHN_DIAG_FLAG, 
    -- PHN诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含带状疱疹后神经痛(B02.2) 
    PHN_FIRST_DIAG_FLAG, 
    -- PHN初诊标志 术语或枚举：98175:是,98176:否 注释与示例：在本院首次诊断为带状疱疹后神经痛 
    CANPAIN_DIAG_FLAG, 
    -- 癌症疼痛诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含癌症疼痛(R52.1/R52.2/R52.9) 
    PAINEVAL_8H_FLAG, 
    -- 入院8h内疼痛评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院8h内使用VAS/NRS/VRS/FPS-R完成疼痛程度评估 
    FULLEVAL_24H_FLAG, 
    -- 入院24h内疼痛全面评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院24h内使用BPI等方法完成疼痛程度/性质/部位全面评估 
    MENTALEVAL_FLAG, 
    -- 精神心理评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：使用GAD-7/PHQ-9或其他量表完成精神心理评估 
    MODSEV_FLAG, 
    -- 中重度疼痛标志 术语或枚举：98175:是,98176:否 注释与示例：VAS或NRS疼痛评分≥4分 
    TRT_FLAG, 
    -- 治疗标志 术语或枚举：98175:是,98176:否 
    PHN_1LDRUG_FLAG, 
    -- PHN一线药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用PHN一线药物(钙离子通道调节剂/钠离子通道阻断剂/抗抑郁药) 
    OPIOID_FLAG, 
    -- 阿片类药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用阿片类药物治疗 
    SURG_FLAG, 
    -- 疼痛手术治疗标志 术语或枚举：98175:是,98176:否 注释与示例：行疼痛相关手术(颅和周围神经破坏术04.2x/神经刺激器导线置入03.9300+04.9200/输注泵置入86.0600+86.0601) 
    SURG_COMP_FLAG, 
    -- 疼痛手术并发症标志 术语或枚举：98175:是,98176:否 注释与示例：术后发生并发症(感染/出血/气胸/神经功能障碍/器官组织损伤/全脊髓麻醉) 
    SURG_DEATH_FLAG, 
    -- 疼痛手术术后院内死亡标志 术语或枚举：98175:是,98176:否 注释与示例：出院方式为死亡(术后院内死亡) 
    PHN_TRT_EFF_FLAG, 
    -- PHN治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：住院治疗1周后VAS/NRS疼痛评分较基线降低≥30% 
    CANPAIN_TRT_EFF_FLAG, 
    -- 癌症疼痛治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：满足(VAS/NRS评分＜3分,评分较基线下降＞50%,止痛药物剂量较基线减量＞50%,每日爆发痛＜3次,躯体功能状态改善)任一条 
    CURRENT_STATUS, 
    -- 当前记录状态 术语或枚举：1:启用；2:停用 
    HOSPITAL_AREA_ID, 
    -- 院区标识 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供) 
    HOSPITAL_AREA_NO, 
    -- 院区编码 注释与示例：填写业务活动发生院区编码 
    HOSP_SCOPE_SOID, 
    -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供) 
    HOSPITAL_SOID, 
    -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 
    SYS_SOID, 
    -- 系统SOID 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符) 
    IS_DEL, 
    -- 逻辑删除 
    CREATED_AT, 
    -- 创建日期时间 
    MODIFIED_AT, 
    -- 最后修改日期时间 
    SYS_DATA_SOURCE, 
    -- SYS_DATA_SOURCE 
    IS_SYNC, 
    -- IS_SYNC 
    LOCAL_CREATED_AT, 
    -- LOCAL_CREATED_AT 
    LOCAL_MODIFIED_AT, 
    -- LOCAL_MODIFIED_AT 
    SOURCE_TABLE_CREATED_AT, 
    -- SOURCE_TABLE_CREATED_AT 
    LOCAL_TABLE_CREATED_AT -- LOCAL_TABLE_CREATED_AT 
  ) 
SELECT 
  f.ENCOUNTER_ID, 
  -- 就诊标识 注释与示例：关联INP_ENCOUNTER表 
  f.ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 
  f.ENCOUNTER_TYPE_NO, 
  -- 就诊类型编码 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验 
  f.ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  f.PERSON_ID, 
  -- 个人信息标识 注释与示例：关联PERSON表 
  f.FULL_NAME, 
  -- 姓名 
  f.BIRTH_DATE, 
  -- 出生日期 
  f.GENDER_CODE, 
  -- 性别代码 术语或枚举：12535 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别 
  f.GENDER_NO, 
  -- 性别编码 
  f.GENDER_NAME, 
  -- 性别名称 
  f.RECORD_AT, 
  -- 记录时间 
  f.ADMIT_AT, 
  -- 入院时间 
  f.ADMIT_DEPT_ID, 
  -- 入院科室标识 注释与示例：关联字典表科室DICT_DEPT 
  f.ADMIT_DEPT_NO, 
  -- 入院科室编码 注释与示例：关联字典表科室DICT_DEPT 
  f.ADMIT_DEPT_NAME, 
  -- 入院科室名称 
  f.DISCHARGE_AT, 
  -- 出院时间 
  f.DISCH_DEPT_ID, 
  -- 出院科室标识 注释与示例：关联字典表科室DICT_DEPT 
  f.DISCH_DEPT_NO, 
  -- 出院科室编码 注释与示例：关联字典表科室DICT_DEPT 
  f.DISCH_DEPT_NAME, 
  -- 出院科室名称 
  f.ATTENDING_DOCTOR_ID, 
  -- 主治医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
  f.ATTENDING_DOCTOR_NO, 
  -- 主治医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码 
  f.ATTENDING_DOCTOR_NAME, 
  -- 主治医生姓名 
  f.PRIMARY_DIAG_NO, 
  -- 主诊断编码 注释与示例：ICD-10编码 
  f.PRIMARY_DIAG_NAME, 
  -- 主诊断名称 注释与示例：ICD-10诊断名称 
  f.DIAG_CODE_SET, 
  -- 诊断代码集 注释与示例：ICD-10编码,JSON格式所有出院诊断编码，用于诊断标签判定 
  f.PHN_DIAG_FLAG, 
  -- PHN诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含带状疱疹后神经痛(B02.2) 
  f.PHN_FIRST_DIAG_FLAG, 
  -- PHN初诊标志 术语或枚举：98175:是,98176:否 注释与示例：在本院首次诊断为带状疱疹后神经痛 
  f.CANPAIN_DIAG_FLAG, 
  -- 癌症疼痛诊断标志 术语或枚举：98175:是,98176:否 注释与示例：诊断包含癌症疼痛(R52.1/R52.2/R52.9) 
  f.PAINEVAL_8H_FLAG, 
  -- 入院8h内疼痛评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院8h内使用VAS/NRS/VRS/FPS-R完成疼痛程度评估 
  f.FULLEVAL_24H_FLAG, 
  -- 入院24h内疼痛全面评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：入院24h内使用BPI等方法完成疼痛程度/性质/部位全面评估 
  f.MENTALEVAL_FLAG, 
  -- 精神心理评估完成标志 术语或枚举：98175:是,98176:否 注释与示例：使用GAD-7/PHQ-9或其他量表完成精神心理评估 
  f.MODSEV_FLAG, 
  -- 中重度疼痛标志 术语或枚举：98175:是,98176:否 注释与示例：VAS或NRS疼痛评分≥4分 
  f.TRT_FLAG, 
  -- 治疗标志 术语或枚举：98175:是,98176:否 
  f.PHN_1LDRUG_FLAG, 
  -- PHN一线药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用PHN一线药物(钙离子通道调节剂/钠离子通道阻断剂/抗抑郁药) 
  f.OPIOID_FLAG, 
  -- 阿片类药物使用标志 术语或枚举：98175:是,98176:否 注释与示例：使用阿片类药物治疗 
  f.SURG_FLAG, 
  -- 疼痛手术治疗标志 术语或枚举：98175:是,98176:否 注释与示例：行疼痛相关手术(颅和周围神经破坏术04.2x/神经刺激器导线置入03.9300+04.9200/输注泵置入86.0600+86.0601) 
  f.SURG_COMP_FLAG, 
  -- 疼痛手术并发症标志 术语或枚举：98175:是,98176:否 注释与示例：术后发生并发症(感染/出血/气胸/神经功能障碍/器官组织损伤/全脊髓麻醉) 
  f.SURG_DEATH_FLAG, 
  -- 疼痛手术术后院内死亡标志 术语或枚举：98175:是,98176:否 注释与示例：出院方式为死亡(术后院内死亡) 
  f.PHN_TRT_EFF_FLAG, 
  -- PHN治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：住院治疗1周后VAS/NRS疼痛评分较基线降低≥30% 
  f.CANPAIN_TRT_EFF_FLAG, 
  -- 癌症疼痛治疗后有效缓解标志 术语或枚举：98175:是,98176:否 注释与示例：满足(VAS/NRS评分＜3分,评分较基线下降＞50%,止痛药物剂量较基线减量＞50%,每日爆发痛＜3次,躯体功能状态改善)任一条 
  f.CURRENT_STATUS, 
  -- 当前记录状态 术语或枚举：1:启用；2:停用 
  f.HOSPITAL_AREA_ID, 
  -- 院区标识 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供) 
  f.HOSPITAL_AREA_NO, 
  -- 院区编码 注释与示例：填写业务活动发生院区编码 
  f.HOSP_SCOPE_SOID, 
  -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供) 
  f.HOSPITAL_SOID, 
  -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 
  f.SYS_SOID, 
  -- 系统SOID 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符) 
  f.IS_DEL, 
  -- 逻辑删除 
  f.CREATED_AT, 
  -- 创建日期时间 
  f.MODIFIED_AT, 
  -- 最后修改日期时间 
  f.SYS_DATA_SOURCE, 
  -- SYS_DATA_SOURCE 
  f.IS_SYNC, 
  -- IS_SYNC 
  f.LOCAL_CREATED_AT, 
  -- LOCAL_CREATED_AT 
  f.LOCAL_MODIFIED_AT, 
  -- LOCAL_MODIFIED_AT 
  f.SOURCE_TABLE_CREATED_AT, 
  -- SOURCE_TABLE_CREATED_AT 
  f.LOCAL_TABLE_CREATED_AT -- LOCAL_TABLE_CREATED_AT 
FROM 
  tmp.tmp_pain_qctag_inp_rpt_99_final AS f;

