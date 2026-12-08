-- group: QC-产科专业 
-- job_id: 500795463046785027 
-- job_name: OBS_QCTAG_MATERNAL_REC_60 
-- job_update_time: 2026-07-03 00:22:21 
-- exported_at: 2026-07-07T10:28:04 
-- OBS_QCTAG_MATERNAL_REC 
-- 产科分娩_产妇记录表抽取脚本 
-- 源库：HOSPITAL_HDW_GA2601.ods 
-- 目标库：HOSPITAL_HDW_GA2601.public 
-- 病案表替换：MAHP_MAIN->INPATIENT_ENCOUNTER，MAHP_PATIENT->INPATIENT_RECORD，MAHP_ICD_DX->INP_PATIENT_ENC_DIAGNOSIS，MAHP_ICD_SURG->TH_BUSI_OPERATION_INFO+TH_BUSI_DOC_ANAES_REC+MAHP_DMTS_CLINICAL_OPERATION 
-- flag字段值域：98175=是，98176=否 
DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_main; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_main ( 
    encounter_id NUMERIC(19, 0), 
    person_id NUMERIC(19, 0), 
    hospital_soid NUMERIC(19, 0), 
    inpat_enc_reg_seq_no VARCHAR(64), 
    target_encounter_id VARCHAR(64), 
    target_hospital_soid VARCHAR(64), 
    target_hosp_scope_soid VARCHAR(64), 
    target_sys_soid VARCHAR(64) 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_main ( 
    encounter_id, 
    person_id, 
    hospital_soid, 
    inpat_enc_reg_seq_no, 
    target_encounter_id, 
    target_hospital_soid, 
    target_hosp_scope_soid, 
    target_sys_soid 
  ) 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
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
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpatient_record ir ON ie.encounter_id = ir.encounter_id 
  AND ie.hospital_soid = ir.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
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
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpat_obs_delivery od ON ie.encounter_id = od.encounter_id 
  AND ie.hospital_soid = od.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  od.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpat_obs_delivery od ON ie.encounter_id = od.encounter_id 
  AND ie.hospital_soid = od.hospital_soid 
  INNER JOIN ods_win60.inpat_obs_dlvr_detail dd ON od.inpat_obs_delivery_id = dd.inpat_obs_delivery_id 
  AND od.hospital_soid = dd.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  od.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR dd.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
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
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.top_delivery td ON ie.encounter_id = td.encounter_id 
  AND ie.hospital_soid = td.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  td.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
  AND ie.hospital_soid = dx.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_wn_sm.th_busi_operation_info op ON ie.inpat_enc_reg_seq_no = op.inhospitalno 
  LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar ON op.regoptid = ar.regoptid 
  LEFT JOIN ods_wn_sm.th_busi_anaes_quality_control qc ON op.regoptid = qc.regoptid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  op.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR qc.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.mahp_dmts_main mm_chg ON ie.encounter_id = mm_chg.encounter_id 
  AND ie.hospital_soid = mm_chg.hospital_soid 
  INNER JOIN ods_win60.mahp_dmts_clinical_operation op_chg ON mm_chg.mahp_dmts_id = op_chg.mahp_dmts_id 
  AND mm_chg.hospital_soid = op_chg.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  mm_chg.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  OR op_chg.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
  AND ie.hospital_soid = oi.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpatient_bill_detail bill ON ie.encounter_id = bill.encounter_id 
  AND ie.hospital_soid = bill.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id, 
  ie.person_id, 
  ie.hospital_soid, 
  ie.inpat_enc_reg_seq_no, 
  ie.encounter_id:: VARCHAR AS target_encounter_id, 
  CAST(hos.id AS VARCHAR) AS target_hospital_soid, 
  CAST(org.id AS VARCHAR) AS target_hosp_scope_soid, 
  'WIN60' AS target_sys_soid 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.maternal_death_record md ON ie.encounter_id = md.encounter_id 
  AND ie.hospital_soid = md.hospital_soid 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
  AND hos.is_del = '0' 
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
  AND org.is_del = '0' 
WHERE 
  md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_main_key ON tmp.tmp_obs_qctag_maternal_rec_main( 
  encounter_id, 
  target_sys_soid, 
  target_hosp_scope_soid 
); 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_main_inpat_reg ON tmp.tmp_obs_qctag_maternal_rec_main(inpat_enc_reg_seq_no); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_00_fetus; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_00_fetus ( 
    inpat_obs_delivery_id NUMERIC(19, 0), 
    hospital_soid NUMERIC(19, 0), 
    delivery_at TIMESTAMP, 
    macrosomia_count INTEGER 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_00_fetus ( 
    inpat_obs_delivery_id, 
    hospital_soid, 
    delivery_at, 
    macrosomia_count 
  ) 
SELECT 
  od.inpat_obs_delivery_id AS inpat_obs_delivery_id, 
  od.hospital_soid AS hospital_soid, 
  MIN(ft.fetus_delivery_at) AS delivery_at, 
  SUM( 
    CASE 
      WHEN ft.birth_weight >= 4000 THEN 1 
      ELSE 0 
    END 
  ) AS macrosomia_count 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN ods_win60.inpat_obs_delivery od ON m.encounter_id = od.encounter_id 
  AND m.hospital_soid = od.hospital_soid 
  INNER JOIN ods_win60.inpat_obs_dlvr_fetus ft ON od.inpat_obs_delivery_id = ft.inpat_obs_delivery_id 
  AND od.hospital_soid = ft.hospital_soid 
WHERE 
  COALESCE(ft.is_del, 0) = 0 
GROUP BY 
  od.inpat_obs_delivery_id, 
  od.hospital_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_00_key ON tmp.tmp_obs_qctag_maternal_rec_00_fetus(inpat_obs_delivery_id, hospital_soid); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_01_base; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_01_base ( 
    ENCOUNTER_ID VARCHAR(64), 
    ENCOUNTER_TYPE_CODE VARCHAR(64), 
    ENCOUNTER_TYPE_NO VARCHAR(64), 
    ENCOUNTER_TYPE_NAME VARCHAR(128), 
    PERSON_ID VARCHAR(64), 
    FULL_NAME VARCHAR(128), 
    BIRTH_DATE DATE, 
    ADMITTED_AT TIMESTAMP, 
    DISCHARGED_AT TIMESTAMP, 
    STAT_DATE DATE, 
    DEPT_ID VARCHAR(64), 
    DEPT_NO VARCHAR(32), 
    DEPT_NAME VARCHAR(64), 
    GRAVIDITY SMALLINT, 
    PARITY SMALLINT, 
    GESTATIONAL_WEEK SMALLINT, 
    DELIVERY_AT TIMESTAMP, 
    DELIV_MODE_CODE VARCHAR(64), 
    DELIV_MODE_NO VARCHAR(32), 
    DELIV_MODE_NAME VARCHAR(64), 
    ANES_METHOD_ID VARCHAR(64), 
    ANES_MODE_NO VARCHAR(32), 
    ANES_MODE_NAME VARCHAR(64), 
    SPINAL_ANES_SRC_FLAG SMALLINT, 
    BLOOD_LOSS_24H_ML NUMERIC(9, 2), 
    DELIVERY_RECORD_FLAG SMALLINT, 
    MACROSOMIA_SRC_FLAG SMALLINT, 
    HOSPITAL_AREA_ID VARCHAR(64), 
    HOSPITAL_AREA_NO VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    HOSPITAL_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    IS_DEL SMALLINT, 
    SOURCE_TABLE_CREATED_AT VARCHAR(64) 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_01_base ( 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    ADMITTED_AT, 
    DISCHARGED_AT, 
    STAT_DATE, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    GRAVIDITY, 
    PARITY, 
    GESTATIONAL_WEEK, 
    DELIVERY_AT, 
    DELIV_MODE_CODE, 
    DELIV_MODE_NO, 
    DELIV_MODE_NAME, 
    ANES_METHOD_ID, 
    ANES_MODE_NO, 
    ANES_MODE_NAME, 
    SPINAL_ANES_SRC_FLAG, 
    BLOOD_LOSS_24H_ML, 
    DELIVERY_RECORD_FLAG, 
    MACROSOMIA_SRC_FLAG, 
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
  COALESCE(ir.full_name, ie.full_name) AS FULL_NAME, 
  COALESCE(ir.birth_date, ie.birth_date):: DATE AS BIRTH_DATE, 
  ie.first_admitted_to_ward_at AS ADMITTED_AT, 
  ie.discharged_from_hospital_at AS DISCHARGED_AT, 
  ie.discharged_from_hospital_at:: DATE AS STAT_DATE, 
  ie.current_dept_id:: VARCHAR AS DEPT_ID, 
  org_dept.org_no AS DEPT_NO, 
  COALESCE(org_dept.org_name, ie.current_dept_name) AS DEPT_NAME, 
  CASE 
    WHEN COALESCE(od.delivery_gravidity, td.gravidity, mat.gravidity) BETWEEN 0 AND 30 THEN ( 
      COALESCE(od.delivery_gravidity, td.gravidity, mat.gravidity) 
    ):: SMALLINT 
    ELSE NULL:: SMALLINT 
  END AS GRAVIDITY, 
  CASE 
    WHEN COALESCE(od.delivery_parity, td.parity, mat.parity) BETWEEN 0 AND 30 THEN ( 
      COALESCE(od.delivery_parity, td.parity, mat.parity) 
    ):: SMALLINT 
    ELSE NULL:: SMALLINT 
  END AS PARITY, 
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
  END AS GESTATIONAL_WEEK, 
  COALESCE( 
    ft.delivery_at, 
    td.operation_at, 
    od.labor_date, 
    od.record_at 
  ) AS DELIVERY_AT, 
  dd.delivery_mode_code:: VARCHAR AS DELIV_MODE_CODE, 
  dd.delivery_mode_code:: VARCHAR AS DELIV_MODE_NO, 
  COALESCE( 
    dd.surgery_name_desc, 
    dd.surgery_name_other, 
    dd.delivery_mode_code:: VARCHAR 
  ) AS DELIV_MODE_NAME, 
  od.analgesia_codes AS ANES_METHOD_ID, 
  od.analgesia_codes AS ANES_MODE_NO, 
  od.analgesia_codes AS ANES_MODE_NAME, 
  CASE 
    WHEN COALESCE(od.drug_analgesia_flag, 0) = 1 
    OR od.analgesia_codes IS NOT NULL THEN 1 
    ELSE 0 
  END AS SPINAL_ANES_SRC_FLAG, 
  td.blood_loss_vol:: NUMERIC(9, 2) AS BLOOD_LOSS_24H_ML, 
  CASE 
    WHEN od.inpat_obs_delivery_id IS NOT NULL THEN 1 
    ELSE 0 
  END AS DELIVERY_RECORD_FLAG, 
  CASE 
    WHEN COALESCE(ft.macrosomia_count, 0) > 0 THEN 1 
    ELSE 0 
  END AS MACROSOMIA_SRC_FLAG, 
  ie.source_hospital_area_id:: VARCHAR AS HOSPITAL_AREA_ID, 
  ie.source_hospital_area_id:: VARCHAR AS HOSPITAL_AREA_NO, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_hospital_soid AS HOSPITAL_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  COALESCE(ie.is_del, 0):: SMALLINT AS IS_DEL, 
  ie.lake_modified_at:: VARCHAR AS SOURCE_TABLE_CREATED_AT 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN ods_win60.inpatient_encounter ie ON m.encounter_id = ie.encounter_id 
  AND m.hospital_soid = ie.hospital_soid 
  LEFT JOIN ods_win60.inpatient_record ir ON ie.encounter_id = ir.encounter_id 
  AND ie.hospital_soid = ir.hospital_soid 
  LEFT JOIN ods_win60.inpat_encounter_maternity mat ON ie.encounter_id = mat.encounter_id 
  AND ie.hospital_soid = mat.hospital_soid 
  LEFT JOIN ods_win60.inpat_obs_delivery od ON ie.encounter_id = od.encounter_id 
  AND ie.hospital_soid = od.hospital_soid 
  LEFT JOIN ods_win60.inpat_obs_dlvr_detail dd ON od.inpat_obs_delivery_id = dd.inpat_obs_delivery_id 
  AND od.hospital_soid = dd.hospital_soid 
  LEFT JOIN ods_win60.top_delivery td ON ie.encounter_id = td.encounter_id 
  AND ie.hospital_soid = td.hospital_soid 
  LEFT JOIN ods_win60.organization org_dept ON ie.current_dept_id = org_dept.org_id 
  AND ie.hospital_soid = org_dept.hospital_soid 
  LEFT JOIN public.value_set et_vs ON CAST(ie.encounter_type_code AS VARCHAR) = et_vs.value_id 
  LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_00_fetus ft ON od.inpat_obs_delivery_id = ft.inpat_obs_delivery_id 
  AND od.hospital_soid = ft.hospital_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_01_key ON tmp.tmp_obs_qctag_maternal_rec_01_base(ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02_surg; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_02_surg ( 
    ENCOUNTER_ID VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    CESAREAN_SRC_FLAG SMALLINT, 
    PREG_HYSTERECTOMY_SRC_FLAG SMALLINT, 
    UNPLAN_REOP_SRC_FLAG SMALLINT, 
    SURG_BLOOD_VOLUME NUMERIC(9, 2) 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_02_surg ( 
    ENCOUNTER_ID, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    CESAREAN_SRC_FLAG, 
    PREG_HYSTERECTOMY_SRC_FLAG, 
    UNPLAN_REOP_SRC_FLAG, 
    SURG_BLOOD_VOLUME 
  ) 
SELECT 
  m.target_encounter_id AS ENCOUNTER_ID, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  MAX( 
    CASE 
      WHEN op.designedoptcode LIKE '74.%' 
      OR op.designedoptname LIKE '%剖宫产%' 
      OR op.designedoptname LIKE '%剖腹产%' 
      OR ( 
        COALESCE(ar.lake_del_flag, 0) = 0 
        AND ( 
          ar.realopername LIKE '%剖宫产%' 
          OR ar.realopername LIKE '%剖腹产%' 
        ) 
      ) THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS CESAREAN_SRC_FLAG, 
  MAX( 
    CASE 
      WHEN op.designedoptname LIKE '%子宫切除%' 
      OR ( 
        COALESCE(ar.lake_del_flag, 0) = 0 
        AND ( 
          ar.realopername LIKE '%子宫切除%' 
          OR ar.summarycontent LIKE '%子宫切除%' 
        ) 
      ) THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS PREG_HYSTERECTOMY_SRC_FLAG, 
  MAX( 
    CASE 
      WHEN COALESCE(qc.lake_del_flag, 0) = 0 
      AND COALESCE(qc.sec_surgery_unplnd, 0) = 1 THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS UNPLAN_REOP_SRC_FLAG, 
  MAX( 
    CASE 
      WHEN COALESCE(ar.lake_del_flag, 0) = 0 
      AND ar.bloodloss ~ '^[0-9]+(\\.[0-9]+)?$' THEN ar.bloodloss:: NUMERIC(9, 2) 
    END 
  ) AS SURG_BLOOD_VOLUME 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN ods_wn_sm.th_busi_operation_info op ON m.inpat_enc_reg_seq_no = op.inhospitalno 
  LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar ON op.regoptid = ar.regoptid 
  LEFT JOIN ods_wn_sm.th_busi_anaes_quality_control qc ON op.regoptid = qc.regoptid 
WHERE 
  COALESCE(op.lake_del_flag, 0) = 0 
GROUP BY 
  m.target_encounter_id, 
  m.target_hosp_scope_soid, 
  m.target_sys_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02_key ON tmp.tmp_obs_qctag_maternal_rec_02_surg(ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02a_mahp_csec; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_02a_mahp_csec ( 
    ENCOUNTER_ID VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    MAHP_CESAREAN_SRC_FLAG SMALLINT 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_02a_mahp_csec ( 
    ENCOUNTER_ID, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    MAHP_CESAREAN_SRC_FLAG 
  ) 
SELECT 
  m.target_encounter_id AS ENCOUNTER_ID, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  1:: SMALLINT AS MAHP_CESAREAN_SRC_FLAG 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN tmp.tmp_obs_qctag_maternal_rec_01_base b ON b.ENCOUNTER_ID = m.target_encounter_id 
  AND b.HOSP_SCOPE_SOID = m.target_hosp_scope_soid 
  AND b.SYS_SOID = m.target_sys_soid 
  INNER JOIN ods_win60.mahp_dmts_main mm ON m.encounter_id = mm.encounter_id 
  AND m.hospital_soid = mm.hospital_soid 
  INNER JOIN ods_win60.mahp_dmts_clinical_operation op ON mm.mahp_dmts_id = op.mahp_dmts_id 
  AND mm.hospital_soid = op.hospital_soid 
WHERE 
  COALESCE(mm.is_del, 0) = 0 
  AND COALESCE(mm.lake_del_flag, 0) = 0 
  AND COALESCE(op.is_del, 0) = 0 
  AND COALESCE(op.lake_del_flag, 0) = 0 
  AND ( 
    op.operation_no IN ('74.1x01', '74.1x02', '74.2x00', '74.9900') 
    OR op.operation_no LIKE '74.1%' 
    OR op.operation_no LIKE '74.2%' 
    OR op.operation_no LIKE '74.99%' 
    OR op.operation_name LIKE '%剖宫产%' 
    OR op.operation_name LIKE '%剖腹产%' 
    OR op.operation_name LIKE '%子宫下段剖宫产%' 
  ) 
  AND ( 
    COALESCE(op.operation_start_at, op.operation_performed_at) IS NULL 
    OR b.ADMITTED_AT IS NULL 
    OR COALESCE(op.operation_start_at, op.operation_performed_at) >= b.ADMITTED_AT - INTERVAL '1 day' 
  ) 
  AND ( 
    COALESCE(op.operation_start_at, op.operation_performed_at) IS NULL 
    OR COALESCE( 
      b.DISCHARGED_AT, 
      b.DELIVERY_AT, 
      b.ADMITTED_AT + INTERVAL '30 days' 
    ) IS NULL 
    OR COALESCE(op.operation_start_at, op.operation_performed_at) <= COALESCE( 
      b.DISCHARGED_AT, 
      b.DELIVERY_AT, 
      b.ADMITTED_AT + INTERVAL '30 days' 
    ) + INTERVAL '1 day' 
  ) 
GROUP BY 
  m.target_encounter_id, 
  m.target_hosp_scope_soid, 
  m.target_sys_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02a_key ON tmp.tmp_obs_qctag_maternal_rec_02a_mahp_csec(ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_03_dx; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_03_dx ( 
    ENCOUNTER_ID VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    MATERNAL_DEATH_DX_FLAG SMALLINT, 
    PLC_ABRUPT_SRC_FLAG SMALLINT, 
    PUERP_INFECT_SRC_FLAG SMALLINT, 
    PUERP_GRAV_INFECT_SRC_FLAG SMALLINT, 
    VAGINAL_DELIV_DX_FLAG SMALLINT 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_03_dx ( 
    ENCOUNTER_ID, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    MATERNAL_DEATH_DX_FLAG, 
    PLC_ABRUPT_SRC_FLAG, 
    PUERP_INFECT_SRC_FLAG, 
    PUERP_GRAV_INFECT_SRC_FLAG, 
    VAGINAL_DELIV_DX_FLAG 
  ) 
SELECT 
  m.target_encounter_id AS ENCOUNTER_ID, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  MAX( 
    CASE 
      WHEN dx.diagnosis_desc LIKE '%产妇死亡%' 
      OR dx.diagnosis_desc LIKE '%孕产妇死亡%' THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS MATERNAL_DEATH_DX_FLAG, 
  MAX( 
    CASE 
      WHEN dx.diagnosis_desc LIKE '%胎盘早剥%' THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS PLC_ABRUPT_SRC_FLAG, 
  MAX( 
    CASE 
      WHEN dx.diagnosis_desc LIKE '%产褥感染%' THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS PUERP_INFECT_SRC_FLAG, 
  MAX( 
    CASE 
      WHEN dx.diagnosis_desc LIKE '%产褥感染%' 
      AND ( 
        dx.diagnosis_desc LIKE '%重%' 
        OR dx.diagnosis_desc LIKE '%严重%' 
      ) THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS PUERP_GRAV_INFECT_SRC_FLAG, 
  MAX( 
    CASE 
      WHEN COALESCE(dx.diagnosis_no, dx.diagnosis_code:: VARCHAR) LIKE 'O80%' 
      OR COALESCE(dx.diagnosis_no, dx.diagnosis_code:: VARCHAR) LIKE 'O81%' 
      OR COALESCE(dx.diagnosis_no, dx.diagnosis_code:: VARCHAR) LIKE 'O83%' 
      OR COALESCE(dx.diagnosis_no, dx.diagnosis_code:: VARCHAR) LIKE 'O84.0%' THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS VAGINAL_DELIV_DX_FLAG 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON m.encounter_id = dx.encounter_id 
  AND m.hospital_soid = dx.hospital_soid 
WHERE 
  COALESCE(dx.is_del, 0) = 0 
GROUP BY 
  m.target_encounter_id, 
  m.target_hosp_scope_soid, 
  m.target_sys_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_03_key ON tmp.tmp_obs_qctag_maternal_rec_03_dx(ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04_order; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_04_order ( 
    ENCOUNTER_ID VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    BLOOD_TRANS_SRC_FLAG SMALLINT 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_04_order ( 
    ENCOUNTER_ID, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    BLOOD_TRANS_SRC_FLAG 
  ) 
SELECT 
  m.target_encounter_id AS ENCOUNTER_ID, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  MAX( 
    CASE 
      WHEN oi.order_item_content LIKE '%输血%' 
      OR oi.order_item_content LIKE '%红细胞%' THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS BLOOD_TRANS_SRC_FLAG 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN ods_win60.inp_cli_order_item oi ON m.encounter_id = oi.encounter_id 
  AND m.hospital_soid = oi.hospital_soid 
WHERE 
  COALESCE(oi.is_del, 0) = 0 
GROUP BY 
  m.target_encounter_id, 
  m.target_hosp_scope_soid, 
  m.target_sys_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_04_key ON tmp.tmp_obs_qctag_maternal_rec_04_order(ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04a_bill; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_04a_bill ( 
    ENCOUNTER_ID VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    SPINAL_ANES_BILL_FLAG SMALLINT 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_04a_bill ( 
    ENCOUNTER_ID, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    SPINAL_ANES_BILL_FLAG 
  ) 
SELECT 
  m.target_encounter_id AS ENCOUNTER_ID, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  MAX( 
    CASE 
      WHEN bill.billing_resource_name LIKE '%椎管内麻醉%' THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS SPINAL_ANES_BILL_FLAG 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN ods_win60.inpatient_bill_detail bill ON m.encounter_id = bill.encounter_id 
  AND m.hospital_soid = bill.hospital_soid 
WHERE 
  COALESCE(bill.is_del, 0) = 0 
GROUP BY 
  m.target_encounter_id, 
  m.target_hosp_scope_soid, 
  m.target_sys_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_04a_key ON tmp.tmp_obs_qctag_maternal_rec_04a_bill(ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_05_death; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_05_death ( 
    ENCOUNTER_ID VARCHAR(64), 
    HOSP_SCOPE_SOID VARCHAR(64), 
    SYS_SOID VARCHAR(64), 
    MATERNAL_DEATH_RECORD_FLAG SMALLINT 
  ); 

INSERT INTO 
  tmp.tmp_obs_qctag_maternal_rec_05_death ( 
    ENCOUNTER_ID, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    MATERNAL_DEATH_RECORD_FLAG 
  ) 
SELECT 
  m.target_encounter_id AS ENCOUNTER_ID, 
  m.target_hosp_scope_soid AS HOSP_SCOPE_SOID, 
  m.target_sys_soid AS SYS_SOID, 
  MAX( 
    CASE 
      WHEN md.maternal_death_record_id IS NOT NULL THEN 1 
      ELSE 0 
    END 
  ):: SMALLINT AS MATERNAL_DEATH_RECORD_FLAG 
FROM 
  tmp.tmp_obs_qctag_maternal_rec_main m 
  INNER JOIN ods_win60.maternal_death_record md ON m.encounter_id = md.encounter_id 
  AND m.hospital_soid = md.hospital_soid 
WHERE 
  COALESCE(md.is_del, 0) = 0 
GROUP BY 
  m.target_encounter_id, 
  m.target_hosp_scope_soid, 
  m.target_sys_soid; 

CREATE INDEX idx_tmp_obs_qctag_maternal_rec_05_key ON tmp.tmp_obs_qctag_maternal_rec_05_death(ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_99_final; 

CREATE TABLE 
  tmp.tmp_obs_qctag_maternal_rec_99_final ( 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    PERSON_ID varchar(64), 
    FULL_NAME varchar(128), 
    BIRTH_DATE DATE, 
    ADMITTED_AT TIMESTAMP, 
    DISCHARGED_AT TIMESTAMP, 
    STAT_DATE DATE, 
    DEPT_ID varchar(64), 
    DEPT_NO varchar(32), 
    DEPT_NAME varchar(64), 
    GRAVIDITY SMALLINT, 
    PARITY SMALLINT, 
    GESTATIONAL_WEEK SMALLINT, 
    GEST_WK_GE28_FLAG varchar(8), 
    PRIMIPARA_FLAG varchar(8), 
    PRETERM_FLAG varchar(8), 
    EARLY_PRETERM_FLAG varchar(8), 
    DELIVERY_AT TIMESTAMP, 
    DELIV_MODE_CODE varchar(64), 
    DELIV_MODE_NO varchar(32), 
    DELIV_MODE_NAME varchar(64), 
    CESAREAN_FLAG varchar(8), 
    VAGINAL_DELIV_FLAG varchar(8), 
    CONV_CSEC_FLAG varchar(8), 
    ANES_METHOD_ID varchar(64), 
    ANES_MODE_NO varchar(32), 
    ANES_MODE_NAME varchar(64), 
    SPINAL_ANES_FLAG varchar(8), 
    BLOOD_LOSS_24H_ML numeric(9, 2), 
    SEVERE_PPH_FLAG varchar(8), 
    BLOOD_TRANS_FLAG varchar(8), 
    PREG_HYSTERECTOMY_FLAG varchar(8), 
    UNPLAN_REOP_FLAG varchar(8), 
    MATERNAL_DEATH_FLAG varchar(8), 
    PLC_ABRUPT_FLAG varchar(8), 
    MACROSOMIA_FLAG varchar(8), 
    PUERP_INFECT_FLAG varchar(8), 
    PUERP_GRAV_INFECT_FLAG varchar(8), 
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
  tmp.tmp_obs_qctag_maternal_rec_99_final ( 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    ADMITTED_AT, 
    DISCHARGED_AT, 
    STAT_DATE, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    GRAVIDITY, 
    PARITY, 
    GESTATIONAL_WEEK, 
    GEST_WK_GE28_FLAG, 
    PRIMIPARA_FLAG, 
    PRETERM_FLAG, 
    EARLY_PRETERM_FLAG, 
    DELIVERY_AT, 
    DELIV_MODE_CODE, 
    DELIV_MODE_NO, 
    DELIV_MODE_NAME, 
    CESAREAN_FLAG, 
    VAGINAL_DELIV_FLAG, 
    CONV_CSEC_FLAG, 
    ANES_METHOD_ID, 
    ANES_MODE_NO, 
    ANES_MODE_NAME, 
    SPINAL_ANES_FLAG, 
    BLOOD_LOSS_24H_ML, 
    SEVERE_PPH_FLAG, 
    BLOOD_TRANS_FLAG, 
    PREG_HYSTERECTOMY_FLAG, 
    UNPLAN_REOP_FLAG, 
    MATERNAL_DEATH_FLAG, 
    PLC_ABRUPT_FLAG, 
    MACROSOMIA_FLAG, 
    PUERP_INFECT_FLAG, 
    PUERP_GRAV_INFECT_FLAG, 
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
  DISTINCT ON (b.ENCOUNTER_ID, b.SYS_SOID, b.HOSP_SCOPE_SOID) b.ENCOUNTER_ID AS ENCOUNTER_ID, 
  -- 住院就诊ID 
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编码 
  b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  b.PERSON_ID AS PERSON_ID, 
  -- 患者ID 
  b.FULL_NAME AS FULL_NAME, 
  -- 姓名 
  b.BIRTH_DATE AS BIRTH_DATE, 
  -- 出生日期 
  b.ADMITTED_AT AS ADMITTED_AT, 
  -- 入院时间 
  b.DISCHARGED_AT AS DISCHARGED_AT, 
  -- 出院时间 
  b.STAT_DATE AS STAT_DATE, 
  -- 统计日期 
  b.DEPT_ID AS DEPT_ID, 
  -- 当前科室ID 
  b.DEPT_NO AS DEPT_NO, 
  -- 当前科室编码 
  b.DEPT_NAME AS DEPT_NAME, 
  -- 当前科室名称 
  b.GRAVIDITY AS GRAVIDITY, 
  -- 孕次 
  b.PARITY AS PARITY, 
  -- 产次 
  b.GESTATIONAL_WEEK AS GESTATIONAL_WEEK, 
  -- 分娩孕周 
  CASE 
    WHEN b.GESTATIONAL_WEEK >= 28 THEN '98175' 
    ELSE '98176' 
  END AS GEST_WK_GE28_FLAG, 
  -- 分娩孕周大于等于28周标志 
  CASE 
    WHEN b.GESTATIONAL_WEEK >= 28 
    AND COALESCE(b.PARITY, 0) <= 1 THEN '98175' 
    ELSE '98176' 
  END AS PRIMIPARA_FLAG, 
  -- 初产妇标志 
  CASE 
    WHEN b.GESTATIONAL_WEEK >= 28 
    AND b.GESTATIONAL_WEEK < 37 THEN '98175' 
    ELSE '98176' 
  END AS PRETERM_FLAG, 
  -- 早产标志 
  CASE 
    WHEN b.GESTATIONAL_WEEK >= 28 
    AND b.GESTATIONAL_WEEK < 34 THEN '98175' 
    ELSE '98176' 
  END AS EARLY_PRETERM_FLAG, 
  -- 早期早产标志 
  b.DELIVERY_AT AS DELIVERY_AT, 
  -- 分娩时间 
  b.DELIV_MODE_CODE AS DELIV_MODE_CODE, 
  -- 分娩方式代码 
  b.DELIV_MODE_NO AS DELIV_MODE_NO, 
  -- 分娩方式编码 
  b.DELIV_MODE_NAME AS DELIV_MODE_NAME, 
  -- 分娩方式名称 
  CASE 
    WHEN COALESCE(s.CESAREAN_SRC_FLAG, 0) = 1 
    OR COALESCE(cs.MAHP_CESAREAN_SRC_FLAG, 0) = 1 
    OR b.DELIV_MODE_NAME LIKE '%剖%' THEN '98175' 
    ELSE '98176' 
  END AS CESAREAN_FLAG, 
  -- 剖宫产标志 
  CASE 
    WHEN COALESCE(dx.VAGINAL_DELIV_DX_FLAG, 0) = 1 
    AND COALESCE(s.CESAREAN_SRC_FLAG, 0) = 0 
    AND COALESCE(cs.MAHP_CESAREAN_SRC_FLAG, 0) = 0 THEN '98175' 
    ELSE '98176' 
  END AS VAGINAL_DELIV_FLAG, 
  -- 阴道分娩标志；诊断 O80/O81/O83/O84.0 且未做剖宫产手术 
  CASE 
    WHEN b.DELIV_MODE_NAME LIKE '%中转%' THEN '98175' 
    ELSE '98176' 
  END AS CONV_CSEC_FLAG, 
  -- 中转剖宫产标志 
  b.ANES_METHOD_ID AS ANES_METHOD_ID, 
  -- 麻醉方式ID 
  b.ANES_MODE_NO AS ANES_MODE_NO, 
  -- 麻醉方式编码 
  b.ANES_MODE_NAME AS ANES_MODE_NAME, 
  -- 麻醉方式名称 
  CASE 
    WHEN -- COALESCE(b.SPINAL_ANES_SRC_FLAG, 0) = 1 OR 
    COALESCE(bill.SPINAL_ANES_BILL_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS SPINAL_ANES_FLAG, 
  -- 椎管内麻醉标志；原口径：分娩记录 drug_analgesia_flag=1 或 analgesia_codes 非空；新增口径：住院账单费用 billing_resource_name 包含“椎管内麻醉” 
  COALESCE(b.BLOOD_LOSS_24H_ML, s.SURG_BLOOD_VOLUME) AS BLOOD_LOSS_24H_ML, 
  -- 分娩24小时内出血量 
  CASE 
    WHEN COALESCE(b.BLOOD_LOSS_24H_ML, s.SURG_BLOOD_VOLUME, 0) >= 1000 THEN '98175' 
    ELSE '98176' 
  END AS SEVERE_PPH_FLAG, 
  -- 严重产后出血标志 
  CASE 
    WHEN COALESCE(o.BLOOD_TRANS_SRC_FLAG, 0) = 1 
    OR COALESCE(s.SURG_BLOOD_VOLUME, 0) > 0 THEN '98175' 
    ELSE '98176' 
  END AS BLOOD_TRANS_FLAG, 
  -- 输血标志 
  CASE 
    WHEN COALESCE(s.PREG_HYSTERECTOMY_SRC_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PREG_HYSTERECTOMY_FLAG, 
  -- 妊娠期子宫切除标志 
  CASE 
    WHEN COALESCE(s.UNPLAN_REOP_SRC_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS UNPLAN_REOP_FLAG, 
  -- 非计划再次手术标志 
  CASE 
    WHEN COALESCE(dx.MATERNAL_DEATH_DX_FLAG, 0) = 1 
    OR COALESCE(md.MATERNAL_DEATH_RECORD_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS MATERNAL_DEATH_FLAG, 
  -- 产妇死亡标志 
  CASE 
    WHEN COALESCE(dx.PLC_ABRUPT_SRC_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PLC_ABRUPT_FLAG, 
  -- 胎盘早剥标志 
  CASE 
    WHEN COALESCE(b.MACROSOMIA_SRC_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS MACROSOMIA_FLAG, 
  -- 巨大儿标志 
  CASE 
    WHEN COALESCE(dx.PUERP_INFECT_SRC_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PUERP_INFECT_FLAG, 
  -- 产褥感染标志 
  CASE 
    WHEN COALESCE(dx.PUERP_GRAV_INFECT_SRC_FLAG, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PUERP_GRAV_INFECT_FLAG, 
  -- 产褥重症感染标志 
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
  tmp.tmp_obs_qctag_maternal_rec_01_base b 
  LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02_surg s ON b.ENCOUNTER_ID = s.ENCOUNTER_ID 
  AND b.SYS_SOID = s.SYS_SOID 
  AND b.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
  LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02a_mahp_csec cs ON b.ENCOUNTER_ID = cs.ENCOUNTER_ID 
  AND b.SYS_SOID = cs.SYS_SOID 
  AND b.HOSP_SCOPE_SOID = cs.HOSP_SCOPE_SOID 
  LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_03_dx dx ON b.ENCOUNTER_ID = dx.ENCOUNTER_ID 
  AND b.SYS_SOID = dx.SYS_SOID 
  AND b.HOSP_SCOPE_SOID = dx.HOSP_SCOPE_SOID 
  LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_04_order o ON b.ENCOUNTER_ID = o.ENCOUNTER_ID 
  AND b.SYS_SOID = o.SYS_SOID 
  AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID 
  LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_04a_bill bill ON b.ENCOUNTER_ID = bill.ENCOUNTER_ID 
  AND b.SYS_SOID = bill.SYS_SOID 
  AND b.HOSP_SCOPE_SOID = bill.HOSP_SCOPE_SOID 
  LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_05_death md ON b.ENCOUNTER_ID = md.ENCOUNTER_ID 
  AND b.SYS_SOID = md.SYS_SOID 
  AND b.HOSP_SCOPE_SOID = md.HOSP_SCOPE_SOID 
ORDER BY 
  b.ENCOUNTER_ID, 
  b.SYS_SOID, 
  b.HOSP_SCOPE_SOID, 
  b.DELIVERY_AT DESC NULLS LAST; 

DELETE FROM 
  public.OBS_QCTAG_MATERNAL_REC AS t USING tmp.tmp_obs_qctag_maternal_rec_99_final AS f 
WHERE 
  t.ENCOUNTER_ID = f.ENCOUNTER_ID 
  AND t.SYS_SOID = f.SYS_SOID 
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID; 

INSERT INTO 
  public.OBS_QCTAG_MATERNAL_REC ( 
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
    FULL_NAME, 
    -- 姓名 
    BIRTH_DATE, 
    -- 出生日期 
    ADMITTED_AT, 
    -- 入院时间 
    DISCHARGED_AT, 
    -- 出院时间 
    STAT_DATE, 
    -- 统计日期 
    DEPT_ID, 
    -- 当前科室ID 
    DEPT_NO, 
    -- 当前科室编码 
    DEPT_NAME, 
    -- 当前科室名称 
    GRAVIDITY, 
    -- 孕次 
    PARITY, 
    -- 产次 
    GESTATIONAL_WEEK, 
    -- 分娩孕周 
    GEST_WK_GE28_FLAG, 
    -- 分娩孕周大于等于28周标志 
    PRIMIPARA_FLAG, 
    -- 初产妇标志 
    PRETERM_FLAG, 
    -- 早产标志 
    EARLY_PRETERM_FLAG, 
    -- 早期早产标志 
    DELIVERY_AT, 
    -- 分娩时间 
    DELIV_MODE_CODE, 
    -- 分娩方式代码 
    DELIV_MODE_NO, 
    -- 分娩方式编码 
    DELIV_MODE_NAME, 
    -- 分娩方式名称 
    CESAREAN_FLAG, 
    -- 剖宫产标志 
    VAGINAL_DELIV_FLAG, 
    -- 阴道分娩标志 
    CONV_CSEC_FLAG, 
    -- 中转剖宫产标志 
    ANES_METHOD_ID, 
    -- 麻醉方式ID 
    ANES_MODE_NO, 
    -- 麻醉方式编码 
    ANES_MODE_NAME, 
    -- 麻醉方式名称 
    SPINAL_ANES_FLAG, 
    -- 椎管内麻醉标志 
    BLOOD_LOSS_24H_ML, 
    -- 分娩24小时内出血量 
    SEVERE_PPH_FLAG, 
    -- 严重产后出血标志 
    BLOOD_TRANS_FLAG, 
    -- 输血标志 
    PREG_HYSTERECTOMY_FLAG, 
    -- 妊娠期子宫切除标志 
    UNPLAN_REOP_FLAG, 
    -- 非计划再次手术标志 
    MATERNAL_DEATH_FLAG, 
    -- 产妇死亡标志 
    PLC_ABRUPT_FLAG, 
    -- 胎盘早剥标志 
    MACROSOMIA_FLAG, 
    -- 巨大儿标志 
    PUERP_INFECT_FLAG, 
    -- 产褥感染标志 
    PUERP_GRAV_INFECT_FLAG, 
    -- 产褥重症感染标志 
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
  f.FULL_NAME AS FULL_NAME, 
  -- 姓名 
  f.BIRTH_DATE AS BIRTH_DATE, 
  -- 出生日期 
  f.ADMITTED_AT AS ADMITTED_AT, 
  -- 入院时间 
  f.DISCHARGED_AT AS DISCHARGED_AT, 
  -- 出院时间 
  f.STAT_DATE AS STAT_DATE, 
  -- 统计日期 
  f.DEPT_ID AS DEPT_ID, 
  -- 当前科室ID 
  f.DEPT_NO AS DEPT_NO, 
  -- 当前科室编码 
  f.DEPT_NAME AS DEPT_NAME, 
  -- 当前科室名称 
  f.GRAVIDITY AS GRAVIDITY, 
  -- 孕次 
  f.PARITY AS PARITY, 
  -- 产次 
  f.GESTATIONAL_WEEK AS GESTATIONAL_WEEK, 
  -- 分娩孕周 
  f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG, 
  -- 分娩孕周大于等于28周标志 
  f.PRIMIPARA_FLAG AS PRIMIPARA_FLAG, 
  -- 初产妇标志 
  f.PRETERM_FLAG AS PRETERM_FLAG, 
  -- 早产标志 
  f.EARLY_PRETERM_FLAG AS EARLY_PRETERM_FLAG, 
  -- 早期早产标志 
  f.DELIVERY_AT AS DELIVERY_AT, 
  -- 分娩时间 
  f.DELIV_MODE_CODE AS DELIV_MODE_CODE, 
  -- 分娩方式代码 
  f.DELIV_MODE_NO AS DELIV_MODE_NO, 
  -- 分娩方式编码 
  f.DELIV_MODE_NAME AS DELIV_MODE_NAME, 
  -- 分娩方式名称 
  f.CESAREAN_FLAG AS CESAREAN_FLAG, 
  -- 剖宫产标志 
  f.VAGINAL_DELIV_FLAG AS VAGINAL_DELIV_FLAG, 
  -- 阴道分娩标志 
  f.CONV_CSEC_FLAG AS CONV_CSEC_FLAG, 
  -- 中转剖宫产标志 
  f.ANES_METHOD_ID AS ANES_METHOD_ID, 
  -- 麻醉方式ID 
  f.ANES_MODE_NO AS ANES_MODE_NO, 
  -- 麻醉方式编码 
  f.ANES_MODE_NAME AS ANES_MODE_NAME, 
  -- 麻醉方式名称 
  f.SPINAL_ANES_FLAG AS SPINAL_ANES_FLAG, 
  -- 椎管内麻醉标志 
  f.BLOOD_LOSS_24H_ML AS BLOOD_LOSS_24H_ML, 
  -- 分娩24小时内出血量 
  f.SEVERE_PPH_FLAG AS SEVERE_PPH_FLAG, 
  -- 严重产后出血标志 
  f.BLOOD_TRANS_FLAG AS BLOOD_TRANS_FLAG, 
  -- 输血标志 
  f.PREG_HYSTERECTOMY_FLAG AS PREG_HYSTERECTOMY_FLAG, 
  -- 妊娠期子宫切除标志 
  f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG, 
  -- 非计划再次手术标志 
  f.MATERNAL_DEATH_FLAG AS MATERNAL_DEATH_FLAG, 
  -- 产妇死亡标志 
  f.PLC_ABRUPT_FLAG AS PLC_ABRUPT_FLAG, 
  -- 胎盘早剥标志 
  f.MACROSOMIA_FLAG AS MACROSOMIA_FLAG, 
  -- 巨大儿标志 
  f.PUERP_INFECT_FLAG AS PUERP_INFECT_FLAG, 
  -- 产褥感染标志 
  f.PUERP_GRAV_INFECT_FLAG AS PUERP_GRAV_INFECT_FLAG, 
  -- 产褥重症感染标志 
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
  tmp.tmp_obs_qctag_maternal_rec_99_final f; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_main; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_00_fetus; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_01_base; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02_surg; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02a_mahp_csec; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_03_dx; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04_order; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04a_bill; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_05_death; 

DROP TABLE 
  IF EXISTS tmp.tmp_obs_qctag_maternal_rec_99_final;

