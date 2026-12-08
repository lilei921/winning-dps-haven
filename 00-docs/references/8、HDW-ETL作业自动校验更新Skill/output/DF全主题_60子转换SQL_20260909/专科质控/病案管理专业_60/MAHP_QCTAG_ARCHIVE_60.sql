-- ============================================================ 
-- MAHP_QCTAG_ARCHIVE 抽取脚本 
-- 专业: 病案管理 
-- 目标表: public.MAHP_QCTAG_ARCHIVE (病案管理_首页归档汇总) 
-- 数据源: HDW ods schema 
-- 规则: 主临时表仅捕获增量重建 key；所有参与 ODS 表使用 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量。 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_main; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_main ( 
    MAHP_ID varchar(64), 
    MAHP_ID_SRC numeric, 
    HOSPITAL_SOID varchar(64), 
    HOSPITAL_SOID_SRC numeric, 
    HOSP_SCOPE_SOID varchar(64), 
    SYS_SOID varchar(64) 
  ); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_main_src; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_main_src ( 
    encounter_id_text varchar(64), 
    encounter_id numeric, 
    hospital_soid numeric 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_main_src (encounter_id_text, encounter_id, hospital_soid) 
SELECT 
  CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text, 
  ie.encounter_id, 
  ie.hospital_soid 
FROM 
  ods_win60.inpatient_encounter ie 
WHERE 
  ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(dx.encounter_id AS VARCHAR) AS encounter_id_text, 
  dx.encounter_id, 
  dx.hospital_soid 
FROM 
  ods_win60.inp_patient_enc_diagnosis dx 
WHERE 
  dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  op.inhospitalno AS encounter_id_text, 
  CAST(op.inhospitalno AS NUMERIC) AS encounter_id, 
  NULLIF(0, 0) AS hospital_soid 
FROM 
  ods_wn_sm.th_busi_operation_info op 
WHERE 
  op.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  AND op.inhospitalno ~ '^[0-9]+$' 
UNION 
SELECT 
  op.inhospitalno AS encounter_id_text, 
  CAST(op.inhospitalno AS NUMERIC) AS encounter_id, 
  NULLIF(0, 0) AS hospital_soid 
FROM 
  ods_wn_sm.th_busi_operation_info op 
  INNER JOIN ods_wn_sm.th_busi_doc_anaes_rec ar ON op.regoptid = ar.regoptid 
WHERE 
  ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  AND op.inhospitalno ~ '^[0-9]+$' 
UNION 
SELECT 
  CAST(oi.encounter_id AS VARCHAR) AS encounter_id_text, 
  oi.encounter_id, 
  oi.hospital_soid 
FROM 
  ods_win60.inp_cli_order_item oi 
WHERE 
  oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(es.encounter_id AS VARCHAR) AS encounter_id_text, 
  es.encounter_id, 
  es.hospital_soid 
FROM 
  ods_win60.inpatient_emr_set es 
WHERE 
  es.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(ec.encounter_id AS VARCHAR) AS encounter_id_text, 
  ec.encounter_id, 
  ec.hospital_soid 
FROM 
  ods_win60.inpatient_emr_content ec 
WHERE 
  ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(rhb.encounter_id AS VARCHAR) AS encounter_id_text, 
  rhb.encounter_id, 
  rhb.hospital_soid 
FROM 
  ods_win60.inpatient_rhb_record rhb 
WHERE 
  rhb.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(ibd.encounter_id AS VARCHAR) AS encounter_id_text, 
  ibd.encounter_id, 
  ibd.hospital_soid 
FROM 
  ods_win60.inpatient_bill_detail ibd 
WHERE 
  ibd.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(qc.encounter_id AS VARCHAR) AS encounter_id_text, 
  qc.encounter_id, 
  qc.hospital_soid 
FROM 
  ods_win60.emr_qc_bill qc 
WHERE 
  qc.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(rdx.encounter_id AS VARCHAR) AS encounter_id_text, 
  rdx.encounter_id, 
  rdx.hospital_soid 
FROM 
  ods_win60.inpatient_rhb_diagnosis rdx 
WHERE 
  rdx.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(oe.encounter_id AS VARCHAR) AS encounter_id_text, 
  oe.encounter_id, 
  oe.hospital_soid 
FROM 
  ods_win60.outpatient_encounter oe 
WHERE 
  oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(ibd.encounter_id AS VARCHAR) AS encounter_id_text, 
  ibd.encounter_id, 
  ibd.hospital_soid 
FROM 
  ods_win60.inpatient_bill_detail ibd 
  INNER JOIN ods_win60.medicine_detail md ON md.medicine_id = ibd.billing_resource_id 
WHERE 
  md.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text, 
  ie.encounter_id, 
  ie.hospital_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpatient_participant ip ON ie.encounter_id = ip.encounter_id 
  AND ip.is_del = 0 
  AND ip.inpat_participant_type_code = 1000096 
  LEFT JOIN ods_win60.employee_info emp ON ip.employee_id = emp.employee_id 
WHERE 
  ( 
    ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

CREATE INDEX idx_tmp_mahp_qctag_archive_main_src_key ON tmp.tmp_mahp_qctag_archive_main_src (encounter_id, hospital_soid); 

CREATE INDEX idx_tmp_mahp_qctag_archive_main_src_encounter ON tmp.tmp_mahp_qctag_archive_main_src (encounter_id); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_main ( 
    MAHP_ID, 
    MAHP_ID_SRC, 
    HOSPITAL_SOID, 
    HOSPITAL_SOID_SRC, 
    HOSP_SCOPE_SOID, 
    SYS_SOID 
  ) 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS MAHP_ID, 
  ie.encounter_id AS MAHP_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  tmp.tmp_mahp_qctag_archive_main_src src 
  INNER JOIN ods_win60.inpatient_encounter ie ON src.encounter_id = ie.encounter_id 
  AND src.hospital_soid = ie.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  src.encounter_id IS NOT NULL 
  AND src.hospital_soid IS NOT NULL 
UNION 
SELECT 
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS MAHP_ID, 
  ie.encounter_id AS MAHP_ID_SRC, 
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, 
  ie.hospital_soid AS HOSPITAL_SOID_SRC, 
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  tmp.tmp_mahp_qctag_archive_main_src src 
  INNER JOIN ods_win60.inpatient_encounter ie ON src.encounter_id = ie.encounter_id 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  src.encounter_id IS NOT NULL 
  AND src.hospital_soid IS NULL; 

CREATE INDEX idx_tmp_mahp_qctag_archive_main_key ON tmp.tmp_mahp_qctag_archive_main (MAHP_ID, HOSPITAL_SOID, HOSP_SCOPE_SOID, SYS_SOID); 

CREATE INDEX idx_tmp_mahp_qctag_archive_main_ods_key ON tmp.tmp_mahp_qctag_archive_main (MAHP_ID_SRC, HOSPITAL_SOID_SRC); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_outp_enc_type; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_outp_enc_type ( 
    encounter_id numeric, 
    hospital_soid numeric, 
    encounter_type_code varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_outp_enc_type (encounter_id, hospital_soid, encounter_type_code) 
SELECT 
  A.encounter_id, 
  A.hospital_soid, 
  CAST(A.encounter_type_code AS VARCHAR) AS encounter_type_code 
FROM 
  ods_win60.outpatient_encounter A 
WHERE 
  COALESCE(A.is_del, 0) = 0; 

CREATE INDEX idx_tmp_mahp_qctag_archive_outp_enc_type_key ON tmp.tmp_mahp_qctag_archive_outp_enc_type (encounter_id, hospital_soid); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_01_base; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_01_base ( 
    MAHP_ID varchar(64), 
    INPATIENT_COUNT integer, 
    MAHP_NO varchar(32), 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    INPAT_SEQ_NO varchar(64), 
    MAHP_ARCHIVED_NO varchar(32), 
    PERSON_ID varchar(64), 
    FULL_NAME varchar(128), 
    BIRTH_DATE date, 
    GENDER_CODE varchar(64), 
    GENDER_NO varchar(64), 
    GENDER_NAME varchar(128), 
    MAHP_ARCHIVE_AT timestamp, 
    ADMIT_AT timestamp, 
    ADMIT_DEPT_ID varchar(64), 
    ADMIT_DEPT_NO varchar(32), 
    ADMIT_DEPT_NAME varchar(64), 
    DISCHARGE_AT timestamp, 
    DISCH_DEPT_ID varchar(64), 
    DISCH_DEPT_NO varchar(32), 
    DISCH_DEPT_NAME varchar(64), 
    ATTENDING_DOCTOR_ID varchar(64), 
    ATTENDING_DOCTOR_NO varchar(64), 
    ATTENDING_DOCTOR_NAME varchar(128), 
    CURRENT_STATUS varchar(64), 
    HOSPITAL_SOID varchar(64), 
    HOSP_SCOPE_SOID varchar(64), 
    SYS_SOID varchar(64), 
    IS_DEL smallint, 
    CREATED_AT timestamp, 
    MODIFIED_AT timestamp, 
    SYS_DATA_SOURCE varchar(32), 
    IS_SYNC varchar(8), 
    LOCAL_CREATED_AT timestamp, 
    LOCAL_MODIFIED_AT timestamp, 
    SOURCE_TABLE_CREATED_AT varchar(64), 
    LOCAL_TABLE_CREATED_AT varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_01_base ( 
    MAHP_ID, 
    INPATIENT_COUNT, 
    MAHP_NO, 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    INPAT_SEQ_NO, 
    MAHP_ARCHIVED_NO, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    MAHP_ARCHIVE_AT, 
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
    HOSPITAL_SOID, 
    HOSP_SCOPE_SOID, 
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
  m.MAHP_ID, 
  CAST(COALESCE(ie.hospitalization_times, 1) AS INTEGER) AS INPATIENT_COUNT, 
  CAST( 
    COALESCE( 
      ie.case_no, 
      ie.imrn, 
      ie.inpat_enc_reg_seq_no, 
      CAST(ie.encounter_id AS VARCHAR) 
    ) AS VARCHAR 
  ) AS MAHP_NO, 
  CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, 
  CAST(A.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, 
  D.value_no AS ENCOUNTER_TYPE_NO, 
  D.value_desc AS ENCOUNTER_TYPE_NAME, 
  CAST( 
    COALESCE( 
      ie.inpat_enc_reg_seq_no, 
      CAST(ie.encounter_id AS VARCHAR) 
    ) AS VARCHAR 
  ) AS INPAT_SEQ_NO, 
  CAST( 
    COALESCE( 
      ie.case_no, 
      ie.imrn, 
      CAST(ie.encounter_id AS VARCHAR) 
    ) AS VARCHAR 
  ) AS MAHP_ARCHIVED_NO, 
  CAST(ie.person_id AS VARCHAR) AS PERSON_ID, 
  CAST( 
    COALESCE( 
      ie.full_name, 
      rhb.patient_name, 
      CAST(ie.encounter_id AS VARCHAR) 
    ) AS VARCHAR 
  ) AS FULL_NAME, 
  CAST(COALESCE(ie.birth_date, rhb.birth_date) AS DATE) AS BIRTH_DATE, 
  CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE, 
  gender_vs.value_no AS GENDER_NO, 
  gender_vs.value_desc AS GENDER_NAME, 
  COALESCE( 
    ie.medical_record_archived_at, 
    rhb.sealed_at, 
    rhb.modified_at, 
    ie.modified_at 
  ) AS MAHP_ARCHIVE_AT, 
  ie.first_admitted_to_ward_at AS ADMIT_AT, 
  CAST( 
    COALESCE( 
      ie.adm_dept_id, 
      rhb.admitted_to_dept_id, 
      rhb.current_dept_id 
    ) AS VARCHAR 
  ) AS ADMIT_DEPT_ID, 
  CAST( 
    COALESCE( 
      ie.current_dept_no, 
      CAST(rhb.admitted_to_dept_id AS VARCHAR), 
      CAST(rhb.current_dept_id AS VARCHAR) 
    ) AS VARCHAR 
  ) AS ADMIT_DEPT_NO, 
  CAST( 
    COALESCE( 
      rhb.admitted_to_dept_name, 
      ie.current_dept_name, 
      rhb.current_dept_name 
    ) AS VARCHAR 
  ) AS ADMIT_DEPT_NAME, 
  ie.discharged_from_hospital_at AS DISCHARGE_AT, 
  CAST( 
    COALESCE(ie.current_dept_id, rhb.current_dept_id) AS VARCHAR 
  ) AS DISCH_DEPT_ID, 
  CAST( 
    COALESCE( 
      ie.current_dept_no, 
      CAST(rhb.current_dept_id AS VARCHAR) 
    ) AS VARCHAR 
  ) AS DISCH_DEPT_NO, 
  CAST( 
    COALESCE(ie.current_dept_name, rhb.current_dept_name) AS VARCHAR 
  ) AS DISCH_DEPT_NAME, 
  CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID, 
  emp.employee_no AS ATTENDING_DOCTOR_NO, 
  emp.employee_name AS ATTENDING_DOCTOR_NAME, 
  CAST( 
    COALESCE(ie.inpatient_status, rhb.inp_rhb_record_status) AS VARCHAR 
  ) AS CURRENT_STATUS, 
  m.HOSPITAL_SOID AS HOSPITAL_SOID, 
  m.HOSP_SCOPE_SOID, 
  m.SYS_SOID, 
  CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, 
  COALESCE(ie.created_at, rhb.created_at) AS CREATED_AT, 
  COALESCE( 
    ie.modified_at, 
    rhb.modified_at, 
    ie.lake_modified_at 
  ) AS MODIFIED_AT, 
  'WIN60' AS SYS_DATA_SOURCE, 
  '0' AS IS_SYNC, 
  clock_timestamp() AS LOCAL_CREATED_AT, 
  clock_timestamp() AS LOCAL_MODIFIED_AT, 
  CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, 
  CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN ods_win60.inpatient_encounter ie ON m.MAHP_ID_SRC = ie.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ie.hospital_soid 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_outp_enc_type A ON A.encounter_id = ie.encounter_id 
  AND A.hospital_soid = ie.hospital_soid 
  LEFT JOIN public.value_set D ON CAST(A.encounter_type_code AS VARCHAR) = D.value_id 
  LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id 
  LEFT JOIN ods_win60.inpatient_rhb_record rhb ON m.MAHP_ID_SRC = rhb.encounter_id 
  AND m.HOSPITAL_SOID_SRC = rhb.hospital_soid 
  LEFT JOIN ods_win60.inpatient_participant ip ON ie.encounter_id = ip.encounter_id 
  AND ip.is_del = 0 
  AND ip.inpat_participant_type_code = 1000096 
  LEFT JOIN ods_win60.employee_info emp ON ip.employee_id = emp.employee_id 
WHERE 
  COALESCE(ie.lake_del_flag, 0) = 0 
  AND COALESCE(rhb.lake_del_flag, 0) = 0; 

CREATE INDEX idx_tmp_mahp_qctag_archive_01_key ON tmp.tmp_mahp_qctag_archive_01_base (MAHP_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_02_diag; 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_02_diag_candidate; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_02_diag_candidate ( 
    MAHP_ID varchar(64), 
    PRIMARY_DIAG_NO varchar(64), 
    PRIMARY_DIAG_NAME varchar(2048), 
    primary_order_no integer, 
    seq_no integer 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_02_diag_candidate ( 
    MAHP_ID, 
    PRIMARY_DIAG_NO, 
    PRIMARY_DIAG_NAME, 
    primary_order_no, 
    seq_no 
  ) 
SELECT 
  m.MAHP_ID, 
  CAST(dx.diagnosis_no AS VARCHAR) AS PRIMARY_DIAG_NO, 
  CAST( 
    COALESCE( 
      dx.diagnosis_desc, 
      dx.diagnosis_prefix_name, 
      dx.diagnosis_suffix_name, 
      dx.diagnosis_no 
    ) AS VARCHAR 
  ) AS PRIMARY_DIAG_NAME, 
  CASE 
    WHEN dx.diagnosis_pri_sec_code = 98451 THEN 0 
    ELSE 1 
  END AS primary_order_no, 
  COALESCE(dx.seq_no, 999999) AS seq_no 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON m.MAHP_ID_SRC = dx.encounter_id 
  AND m.HOSPITAL_SOID_SRC = dx.hospital_soid 
WHERE 
  COALESCE(dx.lake_del_flag, 0) = 0 
UNION 
SELECT 
  m.MAHP_ID, 
  CAST(rdx.diagnosis_no AS VARCHAR) AS PRIMARY_DIAG_NO, 
  CAST( 
    COALESCE( 
      rdx.diagnosis_desc, 
      rdx.diagnosis_prefix_name, 
      rdx.diagnosis_suffix_name, 
      rdx.diagnosis_no 
    ) AS VARCHAR 
  ) AS PRIMARY_DIAG_NAME, 
  CASE 
    WHEN rdx.diagnosis_pri_sec_code = 98451 THEN 0 
    ELSE 1 
  END AS primary_order_no, 
  999999 AS seq_no 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN ods_win60.inpatient_rhb_diagnosis rdx ON m.MAHP_ID_SRC = rdx.encounter_id 
  AND m.HOSPITAL_SOID_SRC = rdx.hospital_soid 
WHERE 
  COALESCE(rdx.lake_del_flag, 0) = 0; 

CREATE INDEX idx_tmp_mahp_qctag_archive_02_diag_candidate_key ON tmp.tmp_mahp_qctag_archive_02_diag_candidate (MAHP_ID); 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_02_diag ( 
    MAHP_ID varchar(64), 
    PRIMARY_DIAG_NO varchar(64), 
    PRIMARY_DIAG_NAME varchar(2048), 
    DX_CORR_FLAG varchar(8), 
    DX_CD_CORR_FLAG varchar(8), 
    MALIG_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_02_diag ( 
    MAHP_ID, 
    PRIMARY_DIAG_NO, 
    PRIMARY_DIAG_NAME, 
    DX_CORR_FLAG, 
    DX_CD_CORR_FLAG, 
    MALIG_FLAG 
  ) 
SELECT 
  DISTINCT ON (c.MAHP_ID) c.MAHP_ID, 
  c.PRIMARY_DIAG_NO, 
  c.PRIMARY_DIAG_NAME, 
  CASE 
    WHEN c.PRIMARY_DIAG_NAME IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS DX_CORR_FLAG, 
  CASE 
    WHEN c.PRIMARY_DIAG_NO IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS DX_CD_CORR_FLAG, 
  CASE 
    WHEN c.PRIMARY_DIAG_NO LIKE 'C%' 
    OR c.PRIMARY_DIAG_NAME LIKE '%恶性肿瘤%' THEN '98175' 
    ELSE '98176' 
  END AS MALIG_FLAG 
FROM 
  tmp.tmp_mahp_qctag_archive_02_diag_candidate c 
ORDER BY 
  c.MAHP_ID, 
  c.primary_order_no, 
  c.seq_no; 

CREATE INDEX idx_tmp_mahp_qctag_archive_02_key ON tmp.tmp_mahp_qctag_archive_02_diag (MAHP_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_03_surg; 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_03_surg_candidate; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_03_surg_candidate ( 
    MAHP_ID varchar(64), 
    SURGEON_ID varchar(64), 
    SURGEON_NO varchar(64), 
    SURGEON_NAME varchar(128), 
    SURGERY_NO varchar(500), 
    surgery_start_at timestamp, 
    operation_id varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_03_surg_candidate ( 
    MAHP_ID, 
    SURGEON_ID, 
    SURGEON_NO, 
    SURGEON_NAME, 
    SURGERY_NO, 
    surgery_start_at, 
    operation_id 
  ) 
SELECT 
  m.MAHP_ID, 
  op.operatorid AS SURGEON_ID, 
  op.operatorid AS SURGEON_NO, 
  op.operatorname AS SURGEON_NAME, 
  op.designedoptcode AS SURGERY_NO, 
  COALESCE(op.opertime, ar.summaryrecordtime) AS surgery_start_at, 
  op.regoptid AS operation_id 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN ods_wn_sm.th_busi_operation_info op ON m.MAHP_ID = op.inhospitalno 
  LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar ON op.regoptid = ar.regoptid 
WHERE 
  COALESCE(op.lake_del_flag, 0) = 0 
  AND COALESCE(ar.lake_del_flag, 0) = 0; 

CREATE INDEX idx_tmp_mahp_qctag_archive_03_surg_candidate_key ON tmp.tmp_mahp_qctag_archive_03_surg_candidate (MAHP_ID); 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_03_surg ( 
    MAHP_ID varchar(64), 
    SURGEON_ID varchar(64), 
    SURGEON_NO varchar(64), 
    SURGEON_NAME varchar(128), 
    SURG_FLAG varchar(8), 
    SURG_CORR_FLAG varchar(8), 
    SURG_CD_CORR_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_03_surg ( 
    MAHP_ID, 
    SURGEON_ID, 
    SURGEON_NO, 
    SURGEON_NAME, 
    SURG_FLAG, 
    SURG_CORR_FLAG, 
    SURG_CD_CORR_FLAG 
  ) 
SELECT 
  DISTINCT ON (sc.MAHP_ID) sc.MAHP_ID, 
  sc.SURGEON_ID, 
  sc.SURGEON_NO, 
  sc.SURGEON_NAME, 
  '98175' AS SURG_FLAG, 
  CASE 
    WHEN sc.SURGEON_ID IS NOT NULL 
    OR sc.SURGEON_NAME IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS SURG_CORR_FLAG, 
  CASE 
    WHEN sc.SURGERY_NO IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS SURG_CD_CORR_FLAG 
FROM 
  tmp.tmp_mahp_qctag_archive_03_surg_candidate sc 
ORDER BY 
  sc.MAHP_ID, 
  sc.surgery_start_at NULLS LAST, 
  sc.operation_id; 

CREATE INDEX idx_tmp_mahp_qctag_archive_03_key ON tmp.tmp_mahp_qctag_archive_03_surg (MAHP_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_04_service; 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_04_service_text; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_04_service ( 
    MAHP_ID varchar(64), 
    CTMRI_EXAM_FLAG varchar(8), 
    PATH_EXAM_FLAG varchar(8), 
    BAC_CULTURE_FLAG varchar(8), 
    ATB_DRUG_FLAG varchar(8), 
    CHEMO_TREAT_FLAG varchar(8), 
    RADIO_TREAT_FLAG varchar(8), 
    IMPLANT_MAT_FLAG varchar(8), 
    BLOOD_USE_FLAG varchar(8) 
  ); 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_04_service_text (MAHP_ID varchar(64), service_text text); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_04_service_text (MAHP_ID, service_text) 
SELECT 
  m.MAHP_ID, 
  LOWER(COALESCE(oi.order_item_content, '')) AS service_text 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN ods_win60.inp_cli_order_item oi ON m.MAHP_ID_SRC = oi.encounter_id 
  AND m.HOSPITAL_SOID_SRC = oi.hospital_soid 
WHERE 
  COALESCE(oi.lake_del_flag, 0) = 0 
UNION ALL 
SELECT 
  m.MAHP_ID, 
  LOWER( 
    COALESCE(bm.billing_resource_name, '') || ' ' || COALESCE(bm.national_catalog_product_name, '') || ' ' || COALESCE(bm.local_product_name, '') 
  ) AS service_text 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN ods_win60.inpatient_bill_detail bm ON m.MAHP_ID_SRC = bm.encounter_id 
  AND m.HOSPITAL_SOID_SRC = bm.hospital_soid 
WHERE 
  COALESCE(bm.lake_del_flag, 0) = 0; 

CREATE INDEX idx_tmp_mahp_qctag_archive_04_service_text_key ON tmp.tmp_mahp_qctag_archive_04_service_text (MAHP_ID); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_04_service ( 
    MAHP_ID, 
    CTMRI_EXAM_FLAG, 
    PATH_EXAM_FLAG, 
    BAC_CULTURE_FLAG, 
    ATB_DRUG_FLAG, 
    CHEMO_TREAT_FLAG, 
    RADIO_TREAT_FLAG, 
    IMPLANT_MAT_FLAG, 
    BLOOD_USE_FLAG 
  ) 
SELECT 
  m.MAHP_ID, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(ct|mri|核磁|磁共振|断层)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CTMRI_EXAM_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(病理)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PATH_EXAM_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(培养|细菌|微生物)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS BAC_CULTURE_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(抗菌|抗生素)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ATB_DRUG_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(化疗|chemotherapy)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CHEMO_TREAT_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(放疗|放射治疗|radiotherapy)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS RADIO_TREAT_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(植入|支架|假体|内固定)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS IMPLANT_MAT_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN st.service_text ~ '(输血|红细胞|血浆|血小板)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS BLOOD_USE_FLAG 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_04_service_text st ON m.MAHP_ID = st.MAHP_ID 
GROUP BY 
  m.MAHP_ID; 

CREATE INDEX idx_tmp_mahp_qctag_archive_04_key ON tmp.tmp_mahp_qctag_archive_04_service (MAHP_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_05_emr; 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_05_emr_content; 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_05_emr_set; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_05_emr ( 
    MAHP_ID varchar(64), 
    CTMRI_COMP_FLAG varchar(8), 
    PATH_COMP_FLAG varchar(8), 
    BAC_COMP_FLAG varchar(8), 
    ATB_COMP_FLAG varchar(8), 
    CHEMO_COMP_FLAG varchar(8), 
    RADIO_COMP_FLAG varchar(8), 
    IMPLANT_COMP_FLAG varchar(8), 
    BLOOD_COMP_FLAG varchar(8), 
    RESCUE_TREAT_FLAG varchar(8), 
    RESCUE_COMP_FLAG varchar(8), 
    IC_SIGN_EXISTS_FLAG varchar(8), 
    IC_SIGN_COMP_FLAG varchar(8), 
    SURG_COMP_FLAG varchar(8), 
    WR_COMP_FLAG varchar(8), 
    CPY_ERR_FLAG varchar(8), 
    ADM24H_FLAG varchar(8), 
    SURG_OPR24H_FLAG varchar(8), 
    DIS24H_FLAG varchar(8), 
    FP24H_FLAG varchar(8) 
  ); 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_05_emr_content ( 
    MAHP_ID varchar(64), 
    CTMRI_COMP_FLAG varchar(8), 
    PATH_COMP_FLAG varchar(8), 
    BAC_COMP_FLAG varchar(8), 
    ATB_COMP_FLAG varchar(8), 
    CHEMO_COMP_FLAG varchar(8), 
    RADIO_COMP_FLAG varchar(8), 
    IMPLANT_COMP_FLAG varchar(8), 
    BLOOD_COMP_FLAG varchar(8), 
    RESCUE_TREAT_FLAG varchar(8), 
    RESCUE_COMP_FLAG varchar(8), 
    IC_SIGN_EXISTS_FLAG varchar(8), 
    SURG_COMP_FLAG varchar(8), 
    WR_COMP_FLAG varchar(8), 
    CPY_ERR_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_05_emr_content ( 
    MAHP_ID, 
    CTMRI_COMP_FLAG, 
    PATH_COMP_FLAG, 
    BAC_COMP_FLAG, 
    ATB_COMP_FLAG, 
    CHEMO_COMP_FLAG, 
    RADIO_COMP_FLAG, 
    IMPLANT_COMP_FLAG, 
    BLOOD_COMP_FLAG, 
    RESCUE_TREAT_FLAG, 
    RESCUE_COMP_FLAG, 
    IC_SIGN_EXISTS_FLAG, 
    SURG_COMP_FLAG, 
    WR_COMP_FLAG, 
    CPY_ERR_FLAG 
  ) 
SELECT 
  m.MAHP_ID, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(ct|mri|核磁|磁共振|断层)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CTMRI_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(病理)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PATH_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(培养|细菌|微生物)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS BAC_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(抗菌|抗生素)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ATB_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(化疗|chemotherapy)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CHEMO_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(放疗|放射治疗|radiotherapy)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS RADIO_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(植入|支架|假体|内固定)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS IMPLANT_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(输血|红细胞|血浆|血小板)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS BLOOD_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(抢救)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS RESCUE_TREAT_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(抢救记录|抢救病程)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS RESCUE_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(知情同意)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS IC_SIGN_EXISTS_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(手术记录|有创操作)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS SURG_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(查房)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS WR_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN LOWER(COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(不合理复制|复制病历)' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CPY_ERR_FLAG 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  LEFT JOIN ods_win60.inpatient_emr_content ec ON m.MAHP_ID_SRC = ec.encounter_id 
  AND m.HOSPITAL_SOID_SRC = ec.hospital_soid 
WHERE 
  COALESCE(ec.is_del, 0) = 0 
GROUP BY 
  m.MAHP_ID; 

CREATE INDEX idx_tmp_mahp_qctag_archive_05_emr_content_key ON tmp.tmp_mahp_qctag_archive_05_emr_content (MAHP_ID); 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_05_emr_set ( 
    MAHP_ID varchar(64), 
    IC_SIGN_SIGNED_FLAG varchar(8), 
    ADM24H_FLAG varchar(8), 
    SURG_OPR24H_FLAG varchar(8), 
    DIS24H_FLAG varchar(8), 
    FP24H_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_05_emr_set ( 
    MAHP_ID, 
    IC_SIGN_SIGNED_FLAG, 
    ADM24H_FLAG, 
    SURG_OPR24H_FLAG, 
    DIS24H_FLAG, 
    FP24H_FLAG 
  ) 
SELECT 
  m.MAHP_ID, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN COALESCE(es.patient_signed_flag, 0) <> 0 THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS IC_SIGN_SIGNED_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN ( 
          es.inp_mrt_monitor_id = 125044678493294618 
          OR es.inp_emr_set_title LIKE '%入院记录%' 
        ) 
        AND COALESCE( 
          es.first_emr_set_submit_at, 
          es.emr_set_submit_at, 
          es.created_at 
        ) <= b.ADMIT_AT + INTERVAL '24 hours' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ADM24H_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN es.inp_emr_set_title LIKE '%手术记录%' 
        AND COALESCE( 
          es.first_emr_set_submit_at, 
          es.emr_set_submit_at, 
          es.created_at 
        ) <= COALESCE(b.DISCHARGE_AT, es.created_at) + INTERVAL '24 hours' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS SURG_OPR24H_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN es.inp_emr_set_title LIKE '%出院记录%' 
        AND COALESCE( 
          es.first_emr_set_submit_at, 
          es.emr_set_submit_at, 
          es.created_at 
        ) <= b.DISCHARGE_AT + INTERVAL '24 hours' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS DIS24H_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN es.inp_emr_set_title LIKE '%病案首页%' 
        AND COALESCE( 
          es.first_emr_set_submit_at, 
          es.emr_set_submit_at, 
          es.created_at 
        ) <= b.DISCHARGE_AT + INTERVAL '24 hours' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS FP24H_FLAG 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN tmp.tmp_mahp_qctag_archive_01_base b ON m.MAHP_ID = b.MAHP_ID 
  LEFT JOIN ods_win60.inpatient_emr_set es ON m.MAHP_ID_SRC = es.encounter_id 
  AND m.HOSPITAL_SOID_SRC = es.hospital_soid 
WHERE 
  COALESCE(es.lake_del_flag, 0) = 0 
GROUP BY 
  m.MAHP_ID; 

CREATE INDEX idx_tmp_mahp_qctag_archive_05_emr_set_key ON tmp.tmp_mahp_qctag_archive_05_emr_set (MAHP_ID); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_05_emr ( 
    MAHP_ID, 
    CTMRI_COMP_FLAG, 
    PATH_COMP_FLAG, 
    BAC_COMP_FLAG, 
    ATB_COMP_FLAG, 
    CHEMO_COMP_FLAG, 
    RADIO_COMP_FLAG, 
    IMPLANT_COMP_FLAG, 
    BLOOD_COMP_FLAG, 
    RESCUE_TREAT_FLAG, 
    RESCUE_COMP_FLAG, 
    IC_SIGN_EXISTS_FLAG, 
    IC_SIGN_COMP_FLAG, 
    SURG_COMP_FLAG, 
    WR_COMP_FLAG, 
    CPY_ERR_FLAG, 
    ADM24H_FLAG, 
    SURG_OPR24H_FLAG, 
    DIS24H_FLAG, 
    FP24H_FLAG 
  ) 
SELECT 
  m.MAHP_ID, 
  COALESCE(c.CTMRI_COMP_FLAG, '98176') AS CTMRI_COMP_FLAG, 
  COALESCE(c.PATH_COMP_FLAG, '98176') AS PATH_COMP_FLAG, 
  COALESCE(c.BAC_COMP_FLAG, '98176') AS BAC_COMP_FLAG, 
  COALESCE(c.ATB_COMP_FLAG, '98176') AS ATB_COMP_FLAG, 
  COALESCE(c.CHEMO_COMP_FLAG, '98176') AS CHEMO_COMP_FLAG, 
  COALESCE(c.RADIO_COMP_FLAG, '98176') AS RADIO_COMP_FLAG, 
  COALESCE(c.IMPLANT_COMP_FLAG, '98176') AS IMPLANT_COMP_FLAG, 
  COALESCE(c.BLOOD_COMP_FLAG, '98176') AS BLOOD_COMP_FLAG, 
  COALESCE(c.RESCUE_TREAT_FLAG, '98176') AS RESCUE_TREAT_FLAG, 
  COALESCE(c.RESCUE_COMP_FLAG, '98176') AS RESCUE_COMP_FLAG, 
  COALESCE(c.IC_SIGN_EXISTS_FLAG, '98176') AS IC_SIGN_EXISTS_FLAG, 
  CASE 
    WHEN COALESCE(c.IC_SIGN_EXISTS_FLAG, '98176') = '98175' 
    AND COALESCE(s.IC_SIGN_SIGNED_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS IC_SIGN_COMP_FLAG, 
  COALESCE(c.SURG_COMP_FLAG, '98176') AS SURG_COMP_FLAG, 
  COALESCE(c.WR_COMP_FLAG, '98176') AS WR_COMP_FLAG, 
  COALESCE(c.CPY_ERR_FLAG, '98176') AS CPY_ERR_FLAG, 
  COALESCE(s.ADM24H_FLAG, '98176') AS ADM24H_FLAG, 
  COALESCE(s.SURG_OPR24H_FLAG, '98176') AS SURG_OPR24H_FLAG, 
  COALESCE(s.DIS24H_FLAG, '98176') AS DIS24H_FLAG, 
  COALESCE(s.FP24H_FLAG, '98176') AS FP24H_FLAG 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_05_emr_content c ON m.MAHP_ID = c.MAHP_ID 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_05_emr_set s ON m.MAHP_ID = s.MAHP_ID; 

CREATE INDEX idx_tmp_mahp_qctag_archive_05_key ON tmp.tmp_mahp_qctag_archive_05_emr (MAHP_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_06_qc; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_06_qc ( 
    MAHP_ID varchar(64), 
    ARCHIVE_FLAG varchar(8), 
    ARCHIVE_COMP_FLAG varchar(8), 
    GRADE_A_FLAG varchar(8), 
    ARCH2D_FLAG varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_mahp_qctag_archive_06_qc ( 
    MAHP_ID, 
    ARCHIVE_FLAG, 
    ARCHIVE_COMP_FLAG, 
    GRADE_A_FLAG, 
    ARCH2D_FLAG 
  ) 
SELECT 
  m.MAHP_ID, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN b.MAHP_ARCHIVE_AT IS NOT NULL 
        OR qc.recall_at IS NOT NULL THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ARCHIVE_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN ( 
          b.MAHP_ARCHIVE_AT IS NOT NULL 
          OR qc.recall_at IS NOT NULL 
        ) 
        AND COALESCE(qc.defect_count, 0) = 0 THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ARCHIVE_COMP_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN qc.score_level = '甲级' 
        OR qc.score >= 90 THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS GRADE_A_FLAG, 
  CASE 
    WHEN MAX( 
      CASE 
        WHEN b.MAHP_ARCHIVE_AT IS NOT NULL 
        AND b.DISCHARGE_AT IS NOT NULL 
        AND b.MAHP_ARCHIVE_AT <= b.DISCHARGE_AT + INTERVAL '2 days' THEN 1 
        ELSE 0 
      END 
    ) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ARCH2D_FLAG 
FROM 
  tmp.tmp_mahp_qctag_archive_main m 
  INNER JOIN tmp.tmp_mahp_qctag_archive_01_base b ON m.MAHP_ID = b.MAHP_ID 
  LEFT JOIN ods_win60.emr_qc_bill qc ON m.MAHP_ID_SRC = qc.encounter_id 
  AND m.HOSPITAL_SOID_SRC = qc.hospital_soid 
WHERE 
  COALESCE(qc.lake_del_flag, 0) = 0 
GROUP BY 
  m.MAHP_ID; 

CREATE INDEX idx_tmp_mahp_qctag_archive_06_key ON tmp.tmp_mahp_qctag_archive_06_qc (MAHP_ID); 

DROP TABLE
  IF EXISTS tmp.tmp_mahp_qctag_archive_07_newfp;

CREATE TABLE
  tmp.tmp_mahp_qctag_archive_07_newfp (
    MAHP_ID varchar(64),
    FP_REQUIRED_TOTAL_CNT integer,
    FP_REQUIRED_FILLED_CNT integer,
    FP_REQUIRED_FULL_FLAG varchar(8),
    FP_QUAL_EXCELLENT_FLAG varchar(8),
    FP_COST_ACCURATE_FLAG varchar(8),
    FP_UPLOAD_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_mahp_qctag_archive_07_newfp (
    MAHP_ID,
    FP_REQUIRED_TOTAL_CNT,
    FP_REQUIRED_FILLED_CNT,
    FP_REQUIRED_FULL_FLAG,
    FP_QUAL_EXCELLENT_FLAG,
    FP_COST_ACCURATE_FLAG,
    FP_UPLOAD_FLAG
  )
SELECT
  m.MAHP_ID,
  MAX(
    CASE
      WHEN es.inp_emr_set_title LIKE '%病案首页%' THEN 1
      ELSE 0
    END
  ) AS FP_REQUIRED_TOTAL_CNT,
  -- 首页必填项目数量（计数），单位：项
  MAX(
    CASE
      WHEN es.inp_emr_set_title LIKE '%病案首页%'
      AND COALESCE(es.first_emr_set_submit_at, es.emr_set_submit_at, es.created_at) IS NOT NULL THEN 1
      ELSE 0
    END
  ) AS FP_REQUIRED_FILLED_CNT,
  -- 首页必填项目已填数量（计数），单位：项
  CASE
    WHEN MAX(
      CASE
        WHEN es.inp_emr_set_title LIKE '%病案首页%' THEN 1
        ELSE 0
      END
    ) > 0
    AND MAX(
      CASE
        WHEN es.inp_emr_set_title LIKE '%病案首页%'
        AND COALESCE(es.first_emr_set_submit_at, es.emr_set_submit_at, es.created_at) IS NOT NULL THEN 1
        ELSE 0
      END
    ) >= MAX(
      CASE
        WHEN es.inp_emr_set_title LIKE '%病案首页%' THEN 1
        ELSE 0
      END
    ) THEN '98175'
    ELSE '98176'
  END AS FP_REQUIRED_FULL_FLAG,
  -- 首页必填项目完整填报标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN qc.score_level = '甲级'
        OR qc.score >= 90 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS FP_QUAL_EXCELLENT_FLAG,
  -- 首页数据质量优秀标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN ie.charge_checked_status IS NOT NULL
        OR ibd.fee_verified_status IS NOT NULL THEN 1
        ELSE 0
      END
    ) = 1
    AND MAX(
      CASE
        WHEN COALESCE(ibd.non_upload_insur_flag, 0) <> 0
        OR COALESCE(ibd.fee_verified_status_des, '') ~ '(未|不|否|错误|异常)' THEN 1
        ELSE 0
      END
    ) = 0 THEN '98175'
    ELSE '98176'
  END AS FP_COST_ACCURATE_FLAG,
  -- 医疗费用信息准确标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN es.inp_emr_set_title LIKE '%病案首页%'
        AND COALESCE(es.reported_status, 0) <> 0 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS FP_UPLOAD_FLAG
  -- 数据已上传完成标志，98175=是，98176=否
FROM
  tmp.tmp_mahp_qctag_archive_main m
  INNER JOIN tmp.tmp_mahp_qctag_archive_01_base b ON m.MAHP_ID = b.MAHP_ID
  INNER JOIN ods_win60.inpatient_encounter ie ON m.MAHP_ID_SRC = ie.encounter_id
  AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
  LEFT JOIN ods_win60.emr_qc_bill qc ON m.MAHP_ID_SRC = qc.encounter_id
  AND m.HOSPITAL_SOID_SRC = qc.hospital_soid
  LEFT JOIN ods_win60.inpatient_emr_set es ON m.MAHP_ID_SRC = es.encounter_id
  AND m.HOSPITAL_SOID_SRC = es.hospital_soid
  AND COALESCE(es.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.inpatient_bill_detail ibd ON m.MAHP_ID_SRC = ibd.encounter_id
  AND m.HOSPITAL_SOID_SRC = ibd.hospital_soid
  AND COALESCE(ibd.lake_del_flag, 0) = 0
WHERE
  COALESCE(qc.lake_del_flag, 0) = 0
GROUP BY
  m.MAHP_ID;

CREATE INDEX idx_tmp_mahp_qctag_archive_07_key ON tmp.tmp_mahp_qctag_archive_07_newfp (MAHP_ID);

DROP TABLE 
  IF EXISTS tmp.tmp_mahp_qctag_archive_99_final; 

CREATE TABLE 
  tmp.tmp_mahp_qctag_archive_99_final ( 
    MAHP_ID varchar(64), 
    INPATIENT_COUNT integer, 
    MAHP_NO varchar(32), 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    INPAT_SEQ_NO varchar(64), 
    MAHP_ARCHIVED_NO varchar(32), 
    PERSON_ID varchar(64), 
    FULL_NAME varchar(128), 
    BIRTH_DATE DATE, 
    GENDER_CODE varchar(64), 
    GENDER_NO varchar(64), 
    GENDER_NAME varchar(128), 
    MAHP_ARCHIVE_AT TIMESTAMP, 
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
    PRIMARY_DIAG_NAME varchar(2048), 
    SURGEON_ID varchar(64), 
    SURGEON_NO varchar(64), 
    SURGEON_NAME varchar(128), 
    CTMRI_EXAM_FLAG varchar(8), 
    CTMRI_COMP_FLAG varchar(8), 
    PATH_EXAM_FLAG varchar(8), 
    PATH_COMP_FLAG varchar(8), 
    BAC_CULTURE_FLAG varchar(8), 
    BAC_COMP_FLAG varchar(8), 
    ATB_DRUG_FLAG varchar(8), 
    ATB_COMP_FLAG varchar(8), 
    CHEMO_TREAT_FLAG varchar(8), 
    CHEMO_COMP_FLAG varchar(8), 
    RADIO_TREAT_FLAG varchar(8), 
    RADIO_COMP_FLAG varchar(8), 
    IMPLANT_MAT_FLAG varchar(8), 
    IMPLANT_COMP_FLAG varchar(8), 
    BLOOD_USE_FLAG varchar(8), 
    BLOOD_COMP_FLAG varchar(8), 
    RESCUE_TREAT_FLAG varchar(8), 
    RESCUE_COMP_FLAG varchar(8), 
    IC_SIGN_EXISTS_FLAG varchar(8), 
    IC_SIGN_COMP_FLAG varchar(8), 
    SURG_FLAG varchar(8), 
    SURG_COMP_FLAG varchar(8), 
    ARCHIVE_FLAG varchar(8), 
    ARCHIVE_COMP_FLAG varchar(8), 
    DX_CORR_FLAG varchar(8), 
    DX_CD_CORR_FLAG varchar(8), 
    SURG_CORR_FLAG varchar(8), 
    SURG_CD_CORR_FLAG varchar(8), 
    MALIG_FLAG varchar(8), 
    WR_COMP_FLAG varchar(8), 
    CPY_ERR_FLAG varchar(8), 
    GRADE_A_FLAG varchar(8), 
    ADM24H_FLAG varchar(8), 
    SURG_OPR24H_FLAG varchar(8), 
    DIS24H_FLAG varchar(8), 
    FP24H_FLAG varchar(8), 
    ARCH2D_FLAG varchar(8), 
    FP_REQUIRED_TOTAL_CNT integer,
    FP_REQUIRED_FILLED_CNT integer,
    FP_REQUIRED_FULL_FLAG varchar(8),
    FP_QUAL_EXCELLENT_FLAG varchar(8),
    FP_COST_ACCURATE_FLAG varchar(8),
    FP_UPLOAD_FLAG varchar(8),
    CURRENT_STATUS varchar(64), 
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
  tmp.tmp_mahp_qctag_archive_99_final ( 
    MAHP_ID, 
    INPATIENT_COUNT, 
    MAHP_NO, 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    INPAT_SEQ_NO, 
    MAHP_ARCHIVED_NO, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    MAHP_ARCHIVE_AT, 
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
    PRIMARY_DIAG_NO, 
    PRIMARY_DIAG_NAME, 
    SURGEON_ID, 
    SURGEON_NO, 
    SURGEON_NAME, 
    CTMRI_EXAM_FLAG, 
    CTMRI_COMP_FLAG, 
    PATH_EXAM_FLAG, 
    PATH_COMP_FLAG, 
    BAC_CULTURE_FLAG, 
    BAC_COMP_FLAG, 
    ATB_DRUG_FLAG, 
    ATB_COMP_FLAG, 
    CHEMO_TREAT_FLAG, 
    CHEMO_COMP_FLAG, 
    RADIO_TREAT_FLAG, 
    RADIO_COMP_FLAG, 
    IMPLANT_MAT_FLAG, 
    IMPLANT_COMP_FLAG, 
    BLOOD_USE_FLAG, 
    BLOOD_COMP_FLAG, 
    RESCUE_TREAT_FLAG, 
    RESCUE_COMP_FLAG, 
    IC_SIGN_EXISTS_FLAG, 
    IC_SIGN_COMP_FLAG, 
    SURG_FLAG, 
    SURG_COMP_FLAG, 
    ARCHIVE_FLAG, 
    ARCHIVE_COMP_FLAG, 
    DX_CORR_FLAG, 
    DX_CD_CORR_FLAG, 
    SURG_CORR_FLAG, 
    SURG_CD_CORR_FLAG, 
    MALIG_FLAG, 
    WR_COMP_FLAG, 
    CPY_ERR_FLAG, 
    GRADE_A_FLAG, 
    ADM24H_FLAG, 
    SURG_OPR24H_FLAG, 
    DIS24H_FLAG, 
    FP24H_FLAG, 
    ARCH2D_FLAG, 
    FP_REQUIRED_TOTAL_CNT,
    FP_REQUIRED_FILLED_CNT,
    FP_REQUIRED_FULL_FLAG,
    FP_QUAL_EXCELLENT_FLAG,
    FP_COST_ACCURATE_FLAG,
    FP_UPLOAD_FLAG,
    CURRENT_STATUS, 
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
  b.MAHP_ID AS MAHP_ID, 
  -- 病案首页ID 
  b.INPATIENT_COUNT AS INPATIENT_COUNT, 
  -- 住院次数 
  b.MAHP_NO AS MAHP_NO, 
  -- 病案号 
  b.ENCOUNTER_ID AS ENCOUNTER_ID, 
  -- 就诊ID 
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编号 
  b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  b.INPAT_SEQ_NO AS INPAT_SEQ_NO, 
  -- 住院就诊流水号 
  b.MAHP_ARCHIVED_NO AS MAHP_ARCHIVED_NO, 
  -- 病案归档号 
  b.PERSON_ID AS PERSON_ID, 
  -- 患者ID 
  b.FULL_NAME AS FULL_NAME, 
  -- 患者姓名 
  b.BIRTH_DATE AS BIRTH_DATE, 
  -- 出生日期 
  b.GENDER_CODE AS GENDER_CODE, 
  -- 性别代码 
  b.GENDER_NO AS GENDER_NO, 
  -- 性别编号 
  b.GENDER_NAME AS GENDER_NAME, 
  -- 性别名称 
  b.MAHP_ARCHIVE_AT AS MAHP_ARCHIVE_AT, 
  -- 病案归档时间 
  b.ADMIT_AT AS ADMIT_AT, 
  -- 入院时间 
  b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID, 
  -- 入院科室ID 
  b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO, 
  -- 入院科室编号 
  b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME, 
  -- 入院科室名称 
  b.DISCHARGE_AT AS DISCHARGE_AT, 
  -- 出院时间 
  b.DISCH_DEPT_ID AS DISCH_DEPT_ID, 
  -- 出院科室ID 
  b.DISCH_DEPT_NO AS DISCH_DEPT_NO, 
  -- 出院科室编号 
  b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME, 
  -- 出院科室名称 
  b.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, 
  -- 主治医生ID 
  b.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, 
  -- 主治医生编号 
  b.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, 
  -- 主治医生姓名 
  d.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, 
  -- 主要诊断编号 
  d.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, 
  -- 主要诊断名称 
  s.SURGEON_ID AS SURGEON_ID, 
  -- 主刀医生ID 
  s.SURGEON_NO AS SURGEON_NO, 
  -- 主刀医生编号 
  s.SURGEON_NAME AS SURGEON_NAME, 
  -- 主刀医生姓名 
  COALESCE(svc.CTMRI_EXAM_FLAG, '98176') AS CTMRI_EXAM_FLAG, 
  -- CT/MRI检查标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.CTMRI_EXAM_FLAG, '98176') = '98175' 
    AND COALESCE(e.CTMRI_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS CTMRI_COMP_FLAG, 
  -- CT/MRI检查记录符合标志，98175=是，98176=否 
  COALESCE(svc.PATH_EXAM_FLAG, '98176') AS PATH_EXAM_FLAG, 
  -- 病理检查标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.PATH_EXAM_FLAG, '98176') = '98175' 
    AND COALESCE(e.PATH_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS PATH_COMP_FLAG, 
  -- 病理检查记录符合标志，98175=是，98176=否 
  COALESCE(svc.BAC_CULTURE_FLAG, '98176') AS BAC_CULTURE_FLAG, 
  -- 细菌培养检查标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.BAC_CULTURE_FLAG, '98176') = '98175' 
    AND COALESCE(e.BAC_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS BAC_COMP_FLAG, 
  -- 细菌培养检查记录符合标志，98175=是，98176=否 
  COALESCE(svc.ATB_DRUG_FLAG, '98176') AS ATB_DRUG_FLAG, 
  -- 抗菌药物使用标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.ATB_DRUG_FLAG, '98176') = '98175' 
    AND COALESCE(e.ATB_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS ATB_COMP_FLAG, 
  -- 抗菌药物使用记录符合标志，98175=是，98176=否 
  COALESCE(svc.CHEMO_TREAT_FLAG, '98176') AS CHEMO_TREAT_FLAG, 
  -- 恶性肿瘤化学治疗标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.CHEMO_TREAT_FLAG, '98176') = '98175' 
    AND COALESCE(e.CHEMO_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS CHEMO_COMP_FLAG, 
  -- 化学治疗记录符合标志，98175=是，98176=否 
  COALESCE(svc.RADIO_TREAT_FLAG, '98176') AS RADIO_TREAT_FLAG, 
  -- 恶性肿瘤放射治疗标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.RADIO_TREAT_FLAG, '98176') = '98175' 
    AND COALESCE(e.RADIO_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS RADIO_COMP_FLAG, 
  -- 放射治疗记录符合标志，98175=是，98176=否 
  COALESCE(svc.IMPLANT_MAT_FLAG, '98176') AS IMPLANT_MAT_FLAG, 
  -- 植入物使用标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.IMPLANT_MAT_FLAG, '98176') = '98175' 
    AND COALESCE(e.IMPLANT_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS IMPLANT_COMP_FLAG, 
  -- 植入物相关记录符合标志，98175=是，98176=否 
  COALESCE(svc.BLOOD_USE_FLAG, '98176') AS BLOOD_USE_FLAG, 
  -- 临床用血标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(svc.BLOOD_USE_FLAG, '98176') = '98175' 
    AND COALESCE(e.BLOOD_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS BLOOD_COMP_FLAG, 
  -- 临床用血相关记录符合标志，98175=是，98176=否 
  COALESCE(e.RESCUE_TREAT_FLAG, '98176') AS RESCUE_TREAT_FLAG, 
  -- 抢救治疗标志，98175=是，98176=否 
  COALESCE(e.RESCUE_COMP_FLAG, '98176') AS RESCUE_COMP_FLAG, 
  -- 抢救记录及时完成标志，98175=是，98176=否 
  COALESCE(e.IC_SIGN_EXISTS_FLAG, '98176') AS IC_SIGN_EXISTS_FLAG, 
  -- 知情同意书签署存在标志，98175=是，98176=否 
  COALESCE(e.IC_SIGN_COMP_FLAG, '98176') AS IC_SIGN_COMP_FLAG, 
  -- 知情同意书规范签署标志，98175=是，98176=否 
  COALESCE(s.SURG_FLAG, '98176') AS SURG_FLAG, 
  -- 手术标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(s.SURG_FLAG, '98176') = '98175' 
    AND COALESCE(e.SURG_COMP_FLAG, '98176') = '98175' THEN '98175' 
    ELSE '98176' 
  END AS SURG_COMP_FLAG, 
  -- 手术相关记录完整标志，98175=是，98176=否 
  COALESCE(q.ARCHIVE_FLAG, '98176') AS ARCHIVE_FLAG, 
  -- 归档标志，98175=是，98176=否 
  COALESCE(q.ARCHIVE_COMP_FLAG, '98176') AS ARCHIVE_COMP_FLAG, 
  -- 归档内容完整标志，98175=是，98176=否 
  COALESCE(d.DX_CORR_FLAG, '98176') AS DX_CORR_FLAG, 
  -- 主要诊断填写正确标志，98175=是，98176=否 
  COALESCE(d.DX_CD_CORR_FLAG, '98176') AS DX_CD_CORR_FLAG, 
  -- 主要诊断编码正确标志，98175=是，98176=否 
  COALESCE(s.SURG_CORR_FLAG, '98176') AS SURG_CORR_FLAG, 
  -- 主要手术填写正确标志，98175=是，98176=否 
  COALESCE(s.SURG_CD_CORR_FLAG, '98176') AS SURG_CD_CORR_FLAG, 
  -- 主要手术编码正确标志，98175=是，98176=否 
  COALESCE(d.MALIG_FLAG, '98176') AS MALIG_FLAG, 
  -- 恶性肿瘤标志，98175=是，98176=否 
  COALESCE(e.WR_COMP_FLAG, '98176') AS WR_COMP_FLAG, 
  -- 医师查房记录完整标志，98175=是，98176=否 
  COALESCE(e.CPY_ERR_FLAG, '98176') AS CPY_ERR_FLAG, 
  -- 不合理复制病历发生标志，98175=是，98176=否 
  COALESCE(q.GRADE_A_FLAG, '98176') AS GRADE_A_FLAG, 
  -- 甲级病历标志，98175=是，98176=否 
  COALESCE(e.ADM24H_FLAG, '98176') AS ADM24H_FLAG, 
  -- 入院记录24小时内完成标志，98175=是，98176=否 
  COALESCE(e.SURG_OPR24H_FLAG, '98176') AS SURG_OPR24H_FLAG, 
  -- 手术记录24小时内完成标志，98175=是，98176=否 
  COALESCE(e.DIS24H_FLAG, '98176') AS DIS24H_FLAG, 
  -- 出院记录24小时内完成标志，98175=是，98176=否 
  COALESCE(e.FP24H_FLAG, '98176') AS FP24H_FLAG, 
  -- 病案首页24小时内完成标志，98175=是，98176=否 
  COALESCE(q.ARCH2D_FLAG, '98176') AS ARCH2D_FLAG, 
  COALESCE(nfp.FP_REQUIRED_TOTAL_CNT, 0) AS FP_REQUIRED_TOTAL_CNT,
  -- 首页必填项目数量（计数）
  COALESCE(nfp.FP_REQUIRED_FILLED_CNT, 0) AS FP_REQUIRED_FILLED_CNT,
  -- 首页必填项目已填数量（计数）
  COALESCE(nfp.FP_REQUIRED_FULL_FLAG, '98176') AS FP_REQUIRED_FULL_FLAG,
  -- 首页必填项目完整填报标志，98175=是，98176=否
  COALESCE(nfp.FP_QUAL_EXCELLENT_FLAG, '98176') AS FP_QUAL_EXCELLENT_FLAG,
  -- 首页数据质量优秀标志，98175=是，98176=否
  COALESCE(nfp.FP_COST_ACCURATE_FLAG, '98176') AS FP_COST_ACCURATE_FLAG,
  -- 医疗费用信息准确标志，98175=是，98176=否
  COALESCE(nfp.FP_UPLOAD_FLAG, '98176') AS FP_UPLOAD_FLAG,
  -- 数据已上传完成标志，98175=是，98176=否
  -- 出院患者病历2日归档标志，98175=是，98176=否 
  b.CURRENT_STATUS AS CURRENT_STATUS, 
  -- 当前状态 
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  -- 医院范围SOID 
  b.HOSPITAL_SOID AS HOSPITAL_SOID, 
  -- 医院SOID 
  b.SYS_SOID AS SYS_SOID, 
  -- 系统SOID 
  b.IS_DEL AS IS_DEL, 
  -- 删除标志 
  b.CREATED_AT AS CREATED_AT, 
  -- 创建时间 
  b.MODIFIED_AT AS MODIFIED_AT, 
  -- 修改时间 
  b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, 
  -- 系统数据来源 
  b.IS_SYNC AS IS_SYNC, 
  -- 同步标志 
  b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, 
  -- 本地创建时间 
  b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, 
  -- 本地修改时间 
  b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, 
  -- 源表创建时间 
  b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
FROM 
  tmp.tmp_mahp_qctag_archive_01_base b 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_02_diag d ON b.MAHP_ID = d.MAHP_ID 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_03_surg s ON b.MAHP_ID = s.MAHP_ID 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_04_service svc ON b.MAHP_ID = svc.MAHP_ID 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_05_emr e ON b.MAHP_ID = e.MAHP_ID 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_06_qc q ON b.MAHP_ID = q.MAHP_ID 
  LEFT JOIN tmp.tmp_mahp_qctag_archive_07_newfp nfp ON b.MAHP_ID = nfp.MAHP_ID;

DELETE FROM 
  public.MAHP_QCTAG_ARCHIVE t USING tmp.tmp_mahp_qctag_archive_99_final f 
WHERE 
  t.MAHP_ID = f.MAHP_ID 
  AND t.SYS_SOID = f.SYS_SOID 
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID; 

INSERT INTO 
  public.MAHP_QCTAG_ARCHIVE ( 
    MAHP_ID, 
    -- 病案首页ID 
    INPATIENT_COUNT, 
    -- 住院次数 
    MAHP_NO, 
    -- 病案号 
    ENCOUNTER_ID, 
    -- 就诊ID 
    ENCOUNTER_TYPE_CODE, 
    -- 就诊类型代码 
    ENCOUNTER_TYPE_NO, 
    -- 就诊类型编号 
    ENCOUNTER_TYPE_NAME, 
    -- 就诊类型名称 
    INPAT_SEQ_NO, 
    -- 住院就诊流水号 
    MAHP_ARCHIVED_NO, 
    -- 病案归档号 
    PERSON_ID, 
    -- 患者ID 
    FULL_NAME, 
    -- 患者姓名 
    BIRTH_DATE, 
    -- 出生日期 
    GENDER_CODE, 
    -- 性别代码 
    GENDER_NO, 
    -- 性别编号 
    GENDER_NAME, 
    -- 性别名称 
    MAHP_ARCHIVE_AT, 
    -- 病案归档时间 
    ADMIT_AT, 
    -- 入院时间 
    ADMIT_DEPT_ID, 
    -- 入院科室ID 
    ADMIT_DEPT_NO, 
    -- 入院科室编号 
    ADMIT_DEPT_NAME, 
    -- 入院科室名称 
    DISCHARGE_AT, 
    -- 出院时间 
    DISCH_DEPT_ID, 
    -- 出院科室ID 
    DISCH_DEPT_NO, 
    -- 出院科室编号 
    DISCH_DEPT_NAME, 
    -- 出院科室名称 
    ATTENDING_DOCTOR_ID, 
    -- 主治医生ID 
    ATTENDING_DOCTOR_NO, 
    -- 主治医生编号 
    ATTENDING_DOCTOR_NAME, 
    -- 主治医生姓名 
    PRIMARY_DIAG_NO, 
    -- 主要诊断编号 
    PRIMARY_DIAG_NAME, 
    -- 主要诊断名称 
    SURGEON_ID, 
    -- 主刀医生ID 
    SURGEON_NO, 
    -- 主刀医生编号 
    SURGEON_NAME, 
    -- 主刀医生姓名 
    CTMRI_EXAM_FLAG, 
    -- CT/MRI检查标志，98175=是，98176=否 
    CTMRI_COMP_FLAG, 
    -- CT/MRI检查记录符合标志，98175=是，98176=否 
    PATH_EXAM_FLAG, 
    -- 病理检查标志，98175=是，98176=否 
    PATH_COMP_FLAG, 
    -- 病理检查记录符合标志，98175=是，98176=否 
    BAC_CULTURE_FLAG, 
    -- 细菌培养检查标志，98175=是，98176=否 
    BAC_COMP_FLAG, 
    -- 细菌培养检查记录符合标志，98175=是，98176=否 
    ATB_DRUG_FLAG, 
    -- 抗菌药物使用标志，98175=是，98176=否 
    ATB_COMP_FLAG, 
    -- 抗菌药物使用记录符合标志，98175=是，98176=否 
    CHEMO_TREAT_FLAG, 
    -- 恶性肿瘤化学治疗标志，98175=是，98176=否 
    CHEMO_COMP_FLAG, 
    -- 化学治疗记录符合标志，98175=是，98176=否 
    RADIO_TREAT_FLAG, 
    -- 恶性肿瘤放射治疗标志，98175=是，98176=否 
    RADIO_COMP_FLAG, 
    -- 放射治疗记录符合标志，98175=是，98176=否 
    IMPLANT_MAT_FLAG, 
    -- 植入物使用标志，98175=是，98176=否 
    IMPLANT_COMP_FLAG, 
    -- 植入物相关记录符合标志，98175=是，98176=否 
    BLOOD_USE_FLAG, 
    -- 临床用血标志，98175=是，98176=否 
    BLOOD_COMP_FLAG, 
    -- 临床用血相关记录符合标志，98175=是，98176=否 
    RESCUE_TREAT_FLAG, 
    -- 抢救治疗标志，98175=是，98176=否 
    RESCUE_COMP_FLAG, 
    -- 抢救记录及时完成标志，98175=是，98176=否 
    IC_SIGN_EXISTS_FLAG, 
    -- 知情同意书签署存在标志，98175=是，98176=否 
    IC_SIGN_COMP_FLAG, 
    -- 知情同意书规范签署标志，98175=是，98176=否 
    SURG_FLAG, 
    -- 手术标志，98175=是，98176=否 
    SURG_COMP_FLAG, 
    -- 手术相关记录完整标志，98175=是，98176=否 
    ARCHIVE_FLAG, 
    -- 归档标志，98175=是，98176=否 
    ARCHIVE_COMP_FLAG, 
    -- 归档内容完整标志，98175=是，98176=否 
    DX_CORR_FLAG, 
    -- 主要诊断填写正确标志，98175=是，98176=否 
    DX_CD_CORR_FLAG, 
    -- 主要诊断编码正确标志，98175=是，98176=否 
    SURG_CORR_FLAG, 
    -- 主要手术填写正确标志，98175=是，98176=否 
    SURG_CD_CORR_FLAG, 
    -- 主要手术编码正确标志，98175=是，98176=否 
    MALIG_FLAG, 
    -- 恶性肿瘤标志，98175=是，98176=否 
    WR_COMP_FLAG, 
    -- 医师查房记录完整标志，98175=是，98176=否 
    CPY_ERR_FLAG, 
    -- 不合理复制病历发生标志，98175=是，98176=否 
    GRADE_A_FLAG, 
    -- 甲级病历标志，98175=是，98176=否 
    ADM24H_FLAG, 
    -- 入院记录24小时内完成标志，98175=是，98176=否 
    SURG_OPR24H_FLAG, 
    -- 手术记录24小时内完成标志，98175=是，98176=否 
    DIS24H_FLAG, 
    -- 出院记录24小时内完成标志，98175=是，98176=否 
    FP24H_FLAG, 
    -- 病案首页24小时内完成标志，98175=是，98176=否 
    ARCH2D_FLAG, 
    FP_REQUIRED_TOTAL_CNT,
    -- 首页必填项目数量（计数），单位：项
    FP_REQUIRED_FILLED_CNT,
    -- 首页必填项目已填数量（计数），单位：项
    FP_REQUIRED_FULL_FLAG,
    -- 首页必填项目完整填报标志，98175=是，98176=否
    FP_QUAL_EXCELLENT_FLAG,
    -- 首页数据质量优秀标志，98175=是，98176=否
    FP_COST_ACCURATE_FLAG,
    -- 医疗费用信息准确标志，98175=是，98176=否
    FP_UPLOAD_FLAG,
    -- 数据已上传完成标志，98175=是，98176=否
    -- 出院患者病历2日归档标志，98175=是，98176=否 
    CURRENT_STATUS, 
    -- 当前状态 
    HOSP_SCOPE_SOID, 
    -- 医院范围SOID 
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
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
  ) 
SELECT 
  f.MAHP_ID AS MAHP_ID, 
  -- 病案首页ID 
  f.INPATIENT_COUNT AS INPATIENT_COUNT, 
  -- 住院次数 
  f.MAHP_NO AS MAHP_NO, 
  -- 病案号 
  f.ENCOUNTER_ID AS ENCOUNTER_ID, 
  -- 就诊ID 
  f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编号 
  f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  f.INPAT_SEQ_NO AS INPAT_SEQ_NO, 
  -- 住院就诊流水号 
  f.MAHP_ARCHIVED_NO AS MAHP_ARCHIVED_NO, 
  -- 病案归档号 
  f.PERSON_ID AS PERSON_ID, 
  -- 患者ID 
  f.FULL_NAME AS FULL_NAME, 
  -- 患者姓名 
  f.BIRTH_DATE AS BIRTH_DATE, 
  -- 出生日期 
  f.GENDER_CODE AS GENDER_CODE, 
  -- 性别代码 
  f.GENDER_NO AS GENDER_NO, 
  -- 性别编号 
  f.GENDER_NAME AS GENDER_NAME, 
  -- 性别名称 
  f.MAHP_ARCHIVE_AT AS MAHP_ARCHIVE_AT, 
  -- 病案归档时间 
  f.ADMIT_AT AS ADMIT_AT, 
  -- 入院时间 
  f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID, 
  -- 入院科室ID 
  f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO, 
  -- 入院科室编号 
  f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME, 
  -- 入院科室名称 
  f.DISCHARGE_AT AS DISCHARGE_AT, 
  -- 出院时间 
  f.DISCH_DEPT_ID AS DISCH_DEPT_ID, 
  -- 出院科室ID 
  f.DISCH_DEPT_NO AS DISCH_DEPT_NO, 
  -- 出院科室编号 
  f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME, 
  -- 出院科室名称 
  f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, 
  -- 主治医生ID 
  f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, 
  -- 主治医生编号 
  f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, 
  -- 主治医生姓名 
  f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, 
  -- 主要诊断编号 
  f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, 
  -- 主要诊断名称 
  f.SURGEON_ID AS SURGEON_ID, 
  -- 主刀医生ID 
  f.SURGEON_NO AS SURGEON_NO, 
  -- 主刀医生编号 
  f.SURGEON_NAME AS SURGEON_NAME, 
  -- 主刀医生姓名 
  f.CTMRI_EXAM_FLAG AS CTMRI_EXAM_FLAG, 
  -- CT/MRI检查标志，98175=是，98176=否 
  f.CTMRI_COMP_FLAG AS CTMRI_COMP_FLAG, 
  -- CT/MRI检查记录符合标志，98175=是，98176=否 
  f.PATH_EXAM_FLAG AS PATH_EXAM_FLAG, 
  -- 病理检查标志，98175=是，98176=否 
  f.PATH_COMP_FLAG AS PATH_COMP_FLAG, 
  -- 病理检查记录符合标志，98175=是，98176=否 
  f.BAC_CULTURE_FLAG AS BAC_CULTURE_FLAG, 
  -- 细菌培养检查标志，98175=是，98176=否 
  f.BAC_COMP_FLAG AS BAC_COMP_FLAG, 
  -- 细菌培养检查记录符合标志，98175=是，98176=否 
  f.ATB_DRUG_FLAG AS ATB_DRUG_FLAG, 
  -- 抗菌药物使用标志，98175=是，98176=否 
  f.ATB_COMP_FLAG AS ATB_COMP_FLAG, 
  -- 抗菌药物使用记录符合标志，98175=是，98176=否 
  f.CHEMO_TREAT_FLAG AS CHEMO_TREAT_FLAG, 
  -- 恶性肿瘤化学治疗标志，98175=是，98176=否 
  f.CHEMO_COMP_FLAG AS CHEMO_COMP_FLAG, 
  -- 化学治疗记录符合标志，98175=是，98176=否 
  f.RADIO_TREAT_FLAG AS RADIO_TREAT_FLAG, 
  -- 恶性肿瘤放射治疗标志，98175=是，98176=否 
  f.RADIO_COMP_FLAG AS RADIO_COMP_FLAG, 
  -- 放射治疗记录符合标志，98175=是，98176=否 
  f.IMPLANT_MAT_FLAG AS IMPLANT_MAT_FLAG, 
  -- 植入物使用标志，98175=是，98176=否 
  f.IMPLANT_COMP_FLAG AS IMPLANT_COMP_FLAG, 
  -- 植入物相关记录符合标志，98175=是，98176=否 
  f.BLOOD_USE_FLAG AS BLOOD_USE_FLAG, 
  -- 临床用血标志，98175=是，98176=否 
  f.BLOOD_COMP_FLAG AS BLOOD_COMP_FLAG, 
  -- 临床用血相关记录符合标志，98175=是，98176=否 
  f.RESCUE_TREAT_FLAG AS RESCUE_TREAT_FLAG, 
  -- 抢救治疗标志，98175=是，98176=否 
  f.RESCUE_COMP_FLAG AS RESCUE_COMP_FLAG, 
  -- 抢救记录及时完成标志，98175=是，98176=否 
  f.IC_SIGN_EXISTS_FLAG AS IC_SIGN_EXISTS_FLAG, 
  -- 知情同意书签署存在标志，98175=是，98176=否 
  f.IC_SIGN_COMP_FLAG AS IC_SIGN_COMP_FLAG, 
  -- 知情同意书规范签署标志，98175=是，98176=否 
  f.SURG_FLAG AS SURG_FLAG, 
  -- 手术标志，98175=是，98176=否 
  f.SURG_COMP_FLAG AS SURG_COMP_FLAG, 
  -- 手术相关记录完整标志，98175=是，98176=否 
  f.ARCHIVE_FLAG AS ARCHIVE_FLAG, 
  -- 归档标志，98175=是，98176=否 
  f.ARCHIVE_COMP_FLAG AS ARCHIVE_COMP_FLAG, 
  -- 归档内容完整标志，98175=是，98176=否 
  f.DX_CORR_FLAG AS DX_CORR_FLAG, 
  -- 主要诊断填写正确标志，98175=是，98176=否 
  f.DX_CD_CORR_FLAG AS DX_CD_CORR_FLAG, 
  -- 主要诊断编码正确标志，98175=是，98176=否 
  f.SURG_CORR_FLAG AS SURG_CORR_FLAG, 
  -- 主要手术填写正确标志，98175=是，98176=否 
  f.SURG_CD_CORR_FLAG AS SURG_CD_CORR_FLAG, 
  -- 主要手术编码正确标志，98175=是，98176=否 
  f.MALIG_FLAG AS MALIG_FLAG, 
  -- 恶性肿瘤标志，98175=是，98176=否 
  f.WR_COMP_FLAG AS WR_COMP_FLAG, 
  -- 医师查房记录完整标志，98175=是，98176=否 
  f.CPY_ERR_FLAG AS CPY_ERR_FLAG, 
  -- 不合理复制病历发生标志，98175=是，98176=否 
  f.GRADE_A_FLAG AS GRADE_A_FLAG, 
  -- 甲级病历标志，98175=是，98176=否 
  f.ADM24H_FLAG AS ADM24H_FLAG, 
  -- 入院记录24小时内完成标志，98175=是，98176=否 
  f.SURG_OPR24H_FLAG AS SURG_OPR24H_FLAG, 
  -- 手术记录24小时内完成标志，98175=是，98176=否 
  f.DIS24H_FLAG AS DIS24H_FLAG, 
  -- 出院记录24小时内完成标志，98175=是，98176=否 
  f.FP24H_FLAG AS FP24H_FLAG, 
  -- 病案首页24小时内完成标志，98175=是，98176=否 
  f.ARCH2D_FLAG AS ARCH2D_FLAG, 
  f.FP_REQUIRED_TOTAL_CNT AS FP_REQUIRED_TOTAL_CNT,
  -- 首页必填项目数量（计数），单位：项
  f.FP_REQUIRED_FILLED_CNT AS FP_REQUIRED_FILLED_CNT,
  -- 首页必填项目已填数量（计数），单位：项
  f.FP_REQUIRED_FULL_FLAG AS FP_REQUIRED_FULL_FLAG,
  -- 首页必填项目完整填报标志，98175=是，98176=否
  f.FP_QUAL_EXCELLENT_FLAG AS FP_QUAL_EXCELLENT_FLAG,
  -- 首页数据质量优秀标志，98175=是，98176=否
  f.FP_COST_ACCURATE_FLAG AS FP_COST_ACCURATE_FLAG,
  -- 医疗费用信息准确标志，98175=是，98176=否
  f.FP_UPLOAD_FLAG AS FP_UPLOAD_FLAG,
  -- 数据已上传完成标志，98175=是，98176=否
  -- 出院患者病历2日归档标志，98175=是，98176=否 
  f.CURRENT_STATUS AS CURRENT_STATUS, 
  -- 当前状态 
  f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  -- 医院范围SOID 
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
  f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
FROM 
  tmp.tmp_mahp_qctag_archive_99_final f;

