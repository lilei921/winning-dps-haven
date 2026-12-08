-- ============================================================
-- BURN_INP_QCTAG_ENC 烧伤整形和医学美容专业 HDW 抽取脚本
-- 目标表: public.BURN_INP_QCTAG_ENC
-- 源库: HDW source schema（ods_win60 / ods_wn_sm，命中路由清单）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 人群: 住院就诊中入院科室或出院科室名称包含“烧伤”的烧伤科住院就诊。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_burn_inp_qctag_enc_main;

CREATE TABLE tmp.tmp_burn_inp_qctag_enc_main (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC NUMERIC,
    HOSPITAL_SOID VARCHAR(64),
    HOSPITAL_SOID_SRC NUMERIC,
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_burn_inp_qctag_enc_main (
    ENCOUNTER_ID, ENCOUNTER_ID_SRC, HOSPITAL_SOID, HOSPITAL_SOID_SRC, HOSP_SCOPE_SOID, SYS_SOID)
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
  (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  )
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.organization AS org_cur
    ON ie.current_dept_id = org_cur.org_id
  LEFT JOIN ods_win60.organization AS org_adm
    ON ie.adm_dept_id = org_adm.org_id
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
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.inp_patient_enc_diagnosis AS dx
    ON ie.encounter_id = dx.encounter_id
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
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.inp_cli_order_item AS oi
    ON ie.encounter_id = oi.encounter_id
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
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.inpat_transfer AS tr
    ON ie.encounter_id = tr.encounter_id
    AND ie.hospital_soid = tr.hospital_soid
WHERE
  (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR tr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  )
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.inpat_discharge AS dis
    ON ie.encounter_id = dis.encounter_id
    AND ie.hospital_soid = dis.hospital_soid
WHERE
  (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR dis.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  )
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.inpatient_bill AS bill
    ON ie.encounter_id = bill.encounter_id
    AND ie.hospital_soid = bill.hospital_soid
WHERE
  (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  )
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.mahp_dmts_main AS mahp
    ON ie.encounter_id = mahp.encounter_id
    AND ie.hospital_soid = mahp.hospital_soid
WHERE
  (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  )
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.mahp_dmts_main AS mahp2
    ON ie.encounter_id = mahp2.encounter_id
    AND ie.hospital_soid = mahp2.hospital_soid
  LEFT JOIN ods_win60.mahp_dmts_encounter AS mahpe
    ON mahp2.mahp_dmts_id = mahpe.mahp_dmts_id
WHERE
  (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR mahpe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  )
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.inp_surgical_plan AS sp
    ON ie.encounter_id = sp.encounter_id
    AND ie.hospital_soid = sp.hospital_soid
  LEFT JOIN ods_win60.inp_surgical_anesthesia_plan AS sap
    ON sp.cli_order_item_id = sap.cli_order_item_id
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
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_wn_sm.th_busi_operation_info AS op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
  LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec AS ar
    ON op.regoptid = ar.regoptid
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
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.inpatient_emr_content AS ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
WHERE
  (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  )
;

CREATE INDEX idx_tmp_burn_inp_qctag_enc_main_key ON tmp.tmp_burn_inp_qctag_enc_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_burn_inp_qctag_enc_01_base;

CREATE TABLE tmp.tmp_burn_inp_qctag_enc_01_base (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC NUMERIC,
    ENCOUNTER_TYPE_CODE VARCHAR(64),
    ENCOUNTER_TYPE_NO VARCHAR(64),
    ENCOUNTER_TYPE_NAME VARCHAR(128),
    PERSON_ID VARCHAR(64),
    FULL_NAME VARCHAR(128),
    BIRTH_DATE DATE,
    GENDER_CODE VARCHAR(64),
    GENDER_NO VARCHAR(64),
    GENDER_NAME VARCHAR(128),
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    TOTAL_COST NUMERIC(19,4),
    INP_DAY_COUNT NUMERIC(9,2),
    DEATH_FLAG VARCHAR(8),
    DEATH_AT TIMESTAMP,
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE VARCHAR(32),
    IS_SYNC VARCHAR(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT VARCHAR(64),
    LOCAL_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_burn_inp_qctag_enc_01_base (
    ENCOUNTER_ID, ENCOUNTER_ID_SRC, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME,
    PERSON_ID, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME,
    DEPT_ID, DEPT_NO, DEPT_NAME, ADMIT_AT, DISCHARGE_AT, TOTAL_COST, INP_DAY_COUNT,
    DEATH_FLAG, DEATH_AT, CURRENT_STATUS, HOSPITAL_AREA_ID, HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID, HOSPITAL_SOID, SYS_SOID, IS_DEL, CREATED_AT, MODIFIED_AT,
    SYS_DATA_SOURCE, IS_SYNC, LOCAL_CREATED_AT, LOCAL_MODIFIED_AT,
    SOURCE_TABLE_CREATED_AT, LOCAL_TABLE_CREATED_AT)
SELECT
  m.ENCOUNTER_ID,
  m.ENCOUNTER_ID_SRC,
  CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
  CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
  CAST(ie.full_name AS VARCHAR) AS FULL_NAME,
  CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
  CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
  gender_vs.value_no AS GENDER_NO,
  gender_vs.value_desc AS GENDER_NAME,
  CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
  org_cur.org_no AS DEPT_NO,
  org_cur.org_name AS DEPT_NAME,
  ie.first_admitted_to_ward_at AS ADMIT_AT,
  ie.discharged_from_hospital_at AS DISCHARGE_AT,
  bill.aggregate_amount AS TOTAL_COST,
  CAST(mahp.actual_inpat_days AS NUMERIC(9,2)) AS INP_DAY_COUNT,
  CASE
    WHEN CAST(COALESCE(ie.discharge_outcome_code, 0) AS VARCHAR) = '136571'
      OR CAST(COALESCE(dis.discharge_outcome_code, 0) AS VARCHAR) = '136571'
    THEN '98175' ELSE '98176'
  END AS DEATH_FLAG,
  mahpe.deceased_at AS DEATH_AT,
  CASE WHEN COALESCE(ie.lake_del_flag, 0) = 0 THEN '1' ELSE '2' END AS CURRENT_STATUS,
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
  tmp.tmp_burn_inp_qctag_enc_main AS m
  INNER JOIN ods_win60.inpatient_encounter AS ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
  LEFT JOIN ods_win60.organization AS org_cur
    ON ie.current_dept_id = org_cur.org_id
  LEFT JOIN ods_win60.inpat_discharge AS dis
    ON ie.encounter_id = dis.encounter_id
    AND ie.hospital_soid = dis.hospital_soid
  LEFT JOIN ods_win60.inpatient_bill AS bill
    ON ie.encounter_id = bill.encounter_id
    AND ie.hospital_soid = bill.hospital_soid
  LEFT JOIN ods_win60.mahp_dmts_main AS mahp
    ON ie.encounter_id = mahp.encounter_id
    AND ie.hospital_soid = mahp.hospital_soid
  LEFT JOIN ods_win60.mahp_dmts_encounter AS mahpe
    ON mahp.mahp_dmts_id = mahpe.mahp_dmts_id
  LEFT JOIN public.value_set AS enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
  LEFT JOIN public.value_set AS gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
  COALESCE(ie.lake_del_flag, 0) = 0
  AND (
    org_cur.org_name LIKE '%烧伤%'
    OR EXISTS (
      SELECT 1 FROM ods_win60.organization org_adm
      WHERE org_adm.org_id = ie.adm_dept_id
        AND org_adm.org_name LIKE '%烧伤%'
    )
  );

CREATE INDEX idx_tmp_burn_inp_qctag_enc_01_base_key ON tmp.tmp_burn_inp_qctag_enc_01_base (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_burn_inp_qctag_enc_02_order;

CREATE TABLE tmp.tmp_burn_inp_qctag_enc_02_order (
    ENCOUNTER_ID VARCHAR(64),
    FIRST_EXAM_THER_AT TIMESTAMP,
    INP_8H_ORD_FLAG VARCHAR(8)
);

INSERT INTO tmp.tmp_burn_inp_qctag_enc_02_order (ENCOUNTER_ID, FIRST_EXAM_THER_AT, INP_8H_ORD_FLAG)
SELECT
  m.ENCOUNTER_ID,
  MIN(CASE
    WHEN COALESCE(oi.cs_type_code, 0) IN (1, 2, 3, 4)
      OR COALESCE(oi.order_item_content, '') <> ''
    THEN oi.created_at
  END) AS FIRST_EXAM_THER_AT,
  CASE
    WHEN MIN(CASE
      WHEN oi.created_at IS NOT NULL THEN oi.created_at
    END) <= MIN(b.ADMIT_AT) + INTERVAL '8 hours'
    THEN '98175' ELSE '98176'
  END AS INP_8H_ORD_FLAG
FROM
  tmp.tmp_burn_inp_qctag_enc_main AS m
  INNER JOIN tmp.tmp_burn_inp_qctag_enc_01_base AS b ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
  INNER JOIN ods_win60.inp_cli_order_item AS oi
    ON m.ENCOUNTER_ID_SRC = oi.encounter_id
    AND m.HOSPITAL_SOID_SRC = oi.hospital_soid
WHERE
  COALESCE(oi.lake_del_flag, 0) = 0
  AND COALESCE(oi.is_del, 0) = 0
GROUP BY m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_burn_inp_qctag_enc_02_order_key ON tmp.tmp_burn_inp_qctag_enc_02_order (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_burn_inp_qctag_enc_03_transfer;

CREATE TABLE tmp.tmp_burn_inp_qctag_enc_03_transfer (
    ENCOUNTER_ID VARCHAR(64),
    FIRST_TRANS_AT TIMESTAMP,
    INP_48H_TRANS_FLAG VARCHAR(8)
);

INSERT INTO tmp.tmp_burn_inp_qctag_enc_03_transfer (ENCOUNTER_ID, FIRST_TRANS_AT, INP_48H_TRANS_FLAG)
SELECT
  m.ENCOUNTER_ID,
  MIN(tr.inpat_transfer_at) AS FIRST_TRANS_AT,
  CASE
    WHEN MIN(tr.inpat_transfer_at) <= MIN(b.ADMIT_AT) + INTERVAL '48 hours'
    THEN '98175' ELSE '98176'
  END AS INP_48H_TRANS_FLAG
FROM
  tmp.tmp_burn_inp_qctag_enc_main AS m
  INNER JOIN tmp.tmp_burn_inp_qctag_enc_01_base AS b ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
  INNER JOIN ods_win60.inpat_transfer AS tr
    ON m.ENCOUNTER_ID_SRC = tr.encounter_id
    AND m.HOSPITAL_SOID_SRC = tr.hospital_soid
WHERE
  COALESCE(tr.lake_del_flag, 0) = 0
  AND COALESCE(tr.is_del, 0) = 0
GROUP BY m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_burn_inp_qctag_enc_03_transfer_key ON tmp.tmp_burn_inp_qctag_enc_03_transfer (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_burn_inp_qctag_enc_04_burn_flags;

CREATE TABLE tmp.tmp_burn_inp_qctag_enc_04_burn_flags (
    ENCOUNTER_ID VARCHAR(64),
    BURN_TRACH_FLAG VARCHAR(8),
    BURN_MV_THER_FLAG VARCHAR(8),
    BURN_DELAY_RESUSC_FLAG VARCHAR(8)
);

INSERT INTO tmp.tmp_burn_inp_qctag_enc_04_burn_flags (
    ENCOUNTER_ID, BURN_TRACH_FLAG, BURN_MV_THER_FLAG, BURN_DELAY_RESUSC_FLAG)
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN MAX(CASE
      WHEN COALESCE(oi.order_item_content, '') LIKE '%气管切开%'
        OR COALESCE(oi.cs_name, '') LIKE '%气管切开%'
        OR COALESCE(sap.surgery_name, '') LIKE '%气管切开%'
        OR UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '31.1%'
        OR UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '31.2%'
        OR UPPER(COALESCE(sap.icd9_cm3_code, '')) LIKE '31.29%'
        OR COALESCE(op.designedoptname, '') LIKE '%气管切开%'
      THEN 1 ELSE 0 END) = 1 THEN '98175'
    ELSE '98176'
  END AS BURN_TRACH_FLAG,
  CASE
    WHEN MAX(CASE
      WHEN COALESCE(oi.order_item_content, '') LIKE '%呼吸机%'
        OR COALESCE(oi.order_item_content, '') LIKE '%机械通气%'
        OR COALESCE(oi.cs_name, '') LIKE '%呼吸机%'
        OR COALESCE(oi.cs_name, '') LIKE '%机械通气%'
        OR COALESCE(ar.summarycontent, '') LIKE '%呼吸机%'
        OR COALESCE(ar.summarycontent, '') LIKE '%机械通气%'
      THEN 1 ELSE 0 END) = 1 THEN '98175'
    ELSE '98176'
  END AS BURN_MV_THER_FLAG,
  CASE
    WHEN MAX(CASE
      WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%延迟复苏%'
      THEN 1 ELSE 0 END) = 1 THEN '98175'
    ELSE '98176'
  END AS BURN_DELAY_RESUSC_FLAG
FROM
  tmp.tmp_burn_inp_qctag_enc_main AS m
  LEFT JOIN ods_win60.inp_cli_order_item AS oi
    ON m.ENCOUNTER_ID_SRC = oi.encounter_id
    AND m.HOSPITAL_SOID_SRC = oi.hospital_soid
    AND COALESCE(oi.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.inp_surgical_plan AS sp
    ON m.ENCOUNTER_ID_SRC = sp.encounter_id
    AND m.HOSPITAL_SOID_SRC = sp.hospital_soid
    AND COALESCE(sp.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.inp_surgical_anesthesia_plan AS sap
    ON sp.cli_order_item_id = sap.cli_order_item_id
    AND sp.hospital_soid = sap.hospital_soid
    AND COALESCE(sap.lake_del_flag, 0) = 0
  INNER JOIN ods_win60.inpatient_encounter AS ie2
    ON m.ENCOUNTER_ID_SRC = ie2.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie2.hospital_soid
    AND COALESCE(ie2.lake_del_flag, 0) = 0
  LEFT JOIN ods_wn_sm.th_busi_operation_info AS op
    ON ie2.inpat_enc_reg_seq_no = op.inhospitalno
    AND COALESCE(op.lake_del_flag, 0) = 0
  LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec AS ar
    ON op.regoptid = ar.regoptid
    AND COALESCE(ar.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.inpatient_emr_content AS ec
    ON m.ENCOUNTER_ID_SRC = ec.encounter_id
    AND m.HOSPITAL_SOID_SRC = ec.hospital_soid
    AND COALESCE(ec.lake_del_flag, 0) = 0
GROUP BY m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_burn_inp_qctag_enc_04_burn_flags_key ON tmp.tmp_burn_inp_qctag_enc_04_burn_flags (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_burn_inp_qctag_enc_05_mahp;

CREATE TABLE tmp.tmp_burn_inp_qctag_enc_05_mahp (
    ENCOUNTER_ID VARCHAR(64),
    MAHP_UPLOAD_AT TIMESTAMP
);

INSERT INTO tmp.tmp_burn_inp_qctag_enc_05_mahp (ENCOUNTER_ID, MAHP_UPLOAD_AT)
SELECT
  m.ENCOUNTER_ID,
  MIN(COALESCE(mahp.first_successful_at, mahp.last_upload_at)) AS MAHP_UPLOAD_AT
FROM
  tmp.tmp_burn_inp_qctag_enc_main AS m
  INNER JOIN ods_win60.mahp_dmts_main AS mahp
    ON m.ENCOUNTER_ID_SRC = mahp.encounter_id
    AND m.HOSPITAL_SOID_SRC = mahp.hospital_soid
WHERE
  COALESCE(mahp.lake_del_flag, 0) = 0
  AND COALESCE(mahp.is_del, 0) = 0
GROUP BY m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_burn_inp_qctag_enc_05_mahp_key ON tmp.tmp_burn_inp_qctag_enc_05_mahp (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_burn_inp_qctag_enc_99_final;

CREATE TABLE tmp.tmp_burn_inp_qctag_enc_99_final (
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
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    FIRST_EXAM_THER_AT TIMESTAMP,
    FIRST_TRANS_AT TIMESTAMP,
    MAHP_UPLOAD_AT TIMESTAMP,
    TOTAL_COST NUMERIC(19,4),
    INP_48H_TRANS_FLAG VARCHAR(8),
    INP_8H_ORD_FLAG VARCHAR(8),
    HIGH_ABN_COST_PAT_FLAG VARCHAR(8),
    DEATH_FLAG VARCHAR(8),
    DEATH_AT TIMESTAMP,
    IRREV_DISCH_FLAG VARCHAR(8),
    MED_DISPUTE_FLAG VARCHAR(8),
    INP_DAY_COUNT NUMERIC(9,2),
    BURN_DEPT_FLAG VARCHAR(8),
    BURN_DELAY_RESUSC_FLAG VARCHAR(8),
    BURN_TRACH_FLAG VARCHAR(8),
    BURN_MV_THER_FLAG VARCHAR(8),
    BURN_DEATH_FLAG VARCHAR(8),
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE VARCHAR(32),
    IS_SYNC VARCHAR(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT VARCHAR(64),
    LOCAL_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_burn_inp_qctag_enc_99_final (
    ENCOUNTER_ID, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME,
    PERSON_ID, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME,
    DEPT_ID, DEPT_NO, DEPT_NAME, ADMIT_AT, DISCHARGE_AT,
    FIRST_EXAM_THER_AT, FIRST_TRANS_AT, MAHP_UPLOAD_AT, TOTAL_COST,
    INP_48H_TRANS_FLAG, INP_8H_ORD_FLAG, HIGH_ABN_COST_PAT_FLAG,
    DEATH_FLAG, DEATH_AT, IRREV_DISCH_FLAG, MED_DISPUTE_FLAG, INP_DAY_COUNT,
    BURN_DEPT_FLAG, BURN_DELAY_RESUSC_FLAG, BURN_TRACH_FLAG, BURN_MV_THER_FLAG, BURN_DEATH_FLAG,
    CURRENT_STATUS, HOSPITAL_AREA_ID, HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID, HOSPITAL_SOID, SYS_SOID, IS_DEL, CREATED_AT, MODIFIED_AT,
    SYS_DATA_SOURCE, IS_SYNC, LOCAL_CREATED_AT, LOCAL_MODIFIED_AT,
    SOURCE_TABLE_CREATED_AT, LOCAL_TABLE_CREATED_AT)
SELECT
  b.ENCOUNTER_ID,
  b.ENCOUNTER_TYPE_CODE,
  b.ENCOUNTER_TYPE_NO,
  b.ENCOUNTER_TYPE_NAME,
  b.PERSON_ID,
  b.FULL_NAME,
  b.BIRTH_DATE,
  b.GENDER_CODE,
  b.GENDER_NO,
  b.GENDER_NAME,
  b.DEPT_ID,
  b.DEPT_NO,
  b.DEPT_NAME,
  b.ADMIT_AT,
  b.DISCHARGE_AT,
  o.FIRST_EXAM_THER_AT,
  tr.FIRST_TRANS_AT,
  mh.MAHP_UPLOAD_AT,
  b.TOTAL_COST,
  COALESCE(tr.INP_48H_TRANS_FLAG, '98176') AS INP_48H_TRANS_FLAG,
  COALESCE(o.INP_8H_ORD_FLAG, '98176') AS INP_8H_ORD_FLAG,
  '98176' AS HIGH_ABN_COST_PAT_FLAG,
  b.DEATH_FLAG,
  b.DEATH_AT,
  '98176' AS IRREV_DISCH_FLAG,
  '98176' AS MED_DISPUTE_FLAG,
  b.INP_DAY_COUNT,
  '98175' AS BURN_DEPT_FLAG,
  COALESCE(bf.BURN_DELAY_RESUSC_FLAG, '98176') AS BURN_DELAY_RESUSC_FLAG,
  COALESCE(bf.BURN_TRACH_FLAG, '98176') AS BURN_TRACH_FLAG,
  COALESCE(bf.BURN_MV_THER_FLAG, '98176') AS BURN_MV_THER_FLAG,
  CASE WHEN b.DEATH_FLAG = '98175' THEN '98175' ELSE '98176' END AS BURN_DEATH_FLAG,
  b.CURRENT_STATUS,
  b.HOSPITAL_AREA_ID,
  b.HOSPITAL_AREA_NO,
  b.HOSP_SCOPE_SOID,
  b.HOSPITAL_SOID,
  b.SYS_SOID,
  b.IS_DEL,
  b.CREATED_AT,
  b.MODIFIED_AT,
  b.SYS_DATA_SOURCE,
  b.IS_SYNC,
  b.LOCAL_CREATED_AT,
  b.LOCAL_MODIFIED_AT,
  b.SOURCE_TABLE_CREATED_AT,
  b.LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_burn_inp_qctag_enc_01_base AS b
  LEFT JOIN tmp.tmp_burn_inp_qctag_enc_02_order AS o ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_burn_inp_qctag_enc_03_transfer AS tr ON b.ENCOUNTER_ID = tr.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_burn_inp_qctag_enc_04_burn_flags AS bf ON b.ENCOUNTER_ID = bf.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_burn_inp_qctag_enc_05_mahp AS mh ON b.ENCOUNTER_ID = mh.ENCOUNTER_ID;

CREATE INDEX idx_tmp_burn_inp_qctag_enc_99_final_key ON tmp.tmp_burn_inp_qctag_enc_99_final (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DELETE FROM public.BURN_INP_QCTAG_ENC AS t
USING tmp.tmp_burn_inp_qctag_enc_99_final AS f
WHERE
  t.ENCOUNTER_ID = f.ENCOUNTER_ID
  AND t.SYS_SOID = f.SYS_SOID
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

INSERT INTO
  public.BURN_INP_QCTAG_ENC (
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    FIRST_EXAM_THER_AT,
    FIRST_TRANS_AT,
    MAHP_UPLOAD_AT,
    TOTAL_COST,
    INP_48H_TRANS_FLAG,
    INP_8H_ORD_FLAG,
    HIGH_ABN_COST_PAT_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    IRREV_DISCH_FLAG,
    MED_DISPUTE_FLAG,
    INP_DAY_COUNT,
    BURN_DEPT_FLAG,
    BURN_DELAY_RESUSC_FLAG,
    BURN_TRACH_FLAG,
    BURN_MV_THER_FLAG,
    BURN_DEATH_FLAG,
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
    LOCAL_TABLE_CREATED_AT)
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
  f.DEPT_ID,
  f.DEPT_NO,
  f.DEPT_NAME,
  f.ADMIT_AT,
  f.DISCHARGE_AT,
  f.FIRST_EXAM_THER_AT,
  f.FIRST_TRANS_AT,
  f.MAHP_UPLOAD_AT,
  f.TOTAL_COST,
  f.INP_48H_TRANS_FLAG,
  f.INP_8H_ORD_FLAG,
  f.HIGH_ABN_COST_PAT_FLAG,
  f.DEATH_FLAG,
  f.DEATH_AT,
  f.IRREV_DISCH_FLAG,
  f.MED_DISPUTE_FLAG,
  f.INP_DAY_COUNT,
  f.BURN_DEPT_FLAG,
  f.BURN_DELAY_RESUSC_FLAG,
  f.BURN_TRACH_FLAG,
  f.BURN_MV_THER_FLAG,
  f.BURN_DEATH_FLAG,
  f.CURRENT_STATUS,
  f.HOSPITAL_AREA_ID,
  f.HOSPITAL_AREA_NO,
  f.HOSP_SCOPE_SOID,
  f.HOSPITAL_SOID,
  f.SYS_SOID,
  f.IS_DEL,
  f.CREATED_AT,
  f.MODIFIED_AT,
  f.SYS_DATA_SOURCE,
  f.IS_SYNC,
  f.LOCAL_CREATED_AT,
  f.LOCAL_MODIFIED_AT,
  f.SOURCE_TABLE_CREATED_AT,
  f.LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_burn_inp_qctag_enc_99_final AS f;

