-- ============================================================
-- MED_BEAU_INP_QCTAG_ENC 烧伤医美_医美住院就诊事实表 HDW 抽取脚本
-- 目标表: public.MED_BEAU_INP_QCTAG_ENC
-- 源库: ods_win60 / ods_wn_sm / ods_blsj
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；
--       不使用通配字段和公共表表达式；整形美容相关标签按手术名称/医嘱内容/EMR文本综合判定。
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_main;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_main (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC NUMERIC,
    HOSPITAL_SOID VARCHAR(64),
    HOSPITAL_SOID_SRC NUMERIC,
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
  );

INSERT INTO
  tmp.tmp_med_beau_inp_qctag_enc_main (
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
  LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
  LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
  LEFT JOIN ods_win60.inp_surgical_plan sp
    ON ie.encounter_id = sp.encounter_id
    AND ie.hospital_soid = sp.hospital_soid
  LEFT JOIN ods_win60.inp_surgical_anesthesia_plan sap
    ON sp.cli_order_item_id = sap.cli_order_item_id
    AND sp.hospital_soid = sap.hospital_soid
  LEFT JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
  LEFT JOIN ods_win60.inpat_transfer it
    ON ie.encounter_id = it.encounter_id
    AND ie.hospital_soid = it.hospital_soid
  LEFT JOIN ods_win60.inpatient_bill ib
    ON ie.encounter_id = ib.encounter_id
    AND ie.hospital_soid = ib.hospital_soid
  LEFT JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
WHERE
  COALESCE(ie.lake_del_flag, 0) = 0
  AND (
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR sap.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR it.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ib.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  );

CREATE INDEX idx_tmp_med_beau_inp_qctag_enc_main_key
  ON tmp.tmp_med_beau_inp_qctag_enc_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

-- ============================================================
-- 01_base: 就诊基础信息
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_01_base;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_01_base (
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_SRC NUMERIC,
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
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
  tmp.tmp_med_beau_inp_qctag_enc_01_base (
    ENCOUNTER_ID,
    ENCOUNTER_ID_SRC,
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
  tmp.tmp_med_beau_inp_qctag_enc_main AS m
  INNER JOIN ods_win60.inpatient_encounter AS ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
  LEFT JOIN ods_win60.organization AS org_cur
    ON ie.current_dept_id = org_cur.org_id
  LEFT JOIN public.value_set AS enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
  LEFT JOIN public.value_set AS gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
  COALESCE(ie.lake_del_flag, 0) = 0;

CREATE INDEX idx_tmp_med_beau_inp_qctag_enc_01_base_key
  ON tmp.tmp_med_beau_inp_qctag_enc_01_base (ENCOUNTER_ID);

-- ============================================================
-- 02_visit: 首次检查/治疗医嘱时间、入院8h内医嘱、首次转科、病案上传、住院日数
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_02_visit;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_02_visit (
    ENCOUNTER_ID varchar(64),
    FIRST_EXAM_THER_AT TIMESTAMP,
    FIRST_TRANS_AT TIMESTAMP,
    MAHP_UPLOAD_AT TIMESTAMP,
    INP_48H_TRANS_FLAG varchar(8),
    INP_8H_ORD_FLAG varchar(8),
    INP_DAY_COUNT numeric(9,2)
  );

INSERT INTO
  tmp.tmp_med_beau_inp_qctag_enc_02_visit (
    ENCOUNTER_ID,
    FIRST_EXAM_THER_AT,
    FIRST_TRANS_AT,
    MAHP_UPLOAD_AT,
    INP_48H_TRANS_FLAG,
    INP_8H_ORD_FLAG,
    INP_DAY_COUNT
  )
SELECT
  m.ENCOUNTER_ID,
  MIN(oi.created_at) AS FIRST_EXAM_THER_AT,
  MIN(it.inpat_transfer_at) AS FIRST_TRANS_AT,
  MAX(ie.medical_record_archived_at) AS MAHP_UPLOAD_AT,
  CASE
    WHEN MIN(
      CASE
        WHEN it.inpat_transfer_at IS NOT NULL
        AND b.ADMIT_AT IS NOT NULL
        AND it.inpat_transfer_at <= b.ADMIT_AT + INTERVAL '48 hours'
        THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS INP_48H_TRANS_FLAG,
  CASE
    WHEN MIN(
      CASE
        WHEN oi.created_at IS NOT NULL
        AND b.ADMIT_AT IS NOT NULL
        AND oi.created_at <= b.ADMIT_AT + INTERVAL '8 hours'
        THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS INP_8H_ORD_FLAG,
  CASE
    WHEN b.ADMIT_AT IS NOT NULL
    AND b.DISCHARGE_AT IS NOT NULL
    THEN CAST(
      EXTRACT(EPOCH FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS numeric(9,2)
    )
    ELSE 0
  END AS INP_DAY_COUNT
FROM
  tmp.tmp_med_beau_inp_qctag_enc_main AS m
  INNER JOIN tmp.tmp_med_beau_inp_qctag_enc_01_base AS b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
  LEFT JOIN ods_win60.inp_cli_order_item AS oi
    ON m.ENCOUNTER_ID_SRC = oi.encounter_id
    AND m.HOSPITAL_SOID_SRC = oi.hospital_soid
    AND COALESCE(oi.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.inpat_transfer AS it
    ON m.ENCOUNTER_ID_SRC = it.encounter_id
    AND m.HOSPITAL_SOID_SRC = it.hospital_soid
    AND COALESCE(it.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.inpatient_encounter AS ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
GROUP BY
  m.ENCOUNTER_ID,
  b.ADMIT_AT,
  b.DISCHARGE_AT;

CREATE INDEX idx_tmp_med_beau_inp_qctag_enc_02_visit_key
  ON tmp.tmp_med_beau_inp_qctag_enc_02_visit (ENCOUNTER_ID);

-- ============================================================
-- 03_cost: 住院总费用、高额异常费用患者标志
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_03_cost;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_03_cost (
    ENCOUNTER_ID varchar(64),
    TOTAL_COST numeric(19,4),
    HIGH_ABN_COST_PAT_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_med_beau_inp_qctag_enc_03_cost (
    ENCOUNTER_ID,
    TOTAL_COST,
    HIGH_ABN_COST_PAT_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  COALESCE(
    SUM(
      CASE
        WHEN COALESCE(ibd.calculate_direction_code, 1) = 1
        THEN COALESCE(ibd.retail_amount, 0)
        ELSE -COALESCE(ibd.retail_amount, 0)
      END
    ),
    0
  ) AS TOTAL_COST,
  CASE
    WHEN COALESCE(
      SUM(
        CASE
          WHEN COALESCE(ibd.calculate_direction_code, 1) = 1
          THEN COALESCE(ibd.retail_amount, 0)
          ELSE -COALESCE(ibd.retail_amount, 0)
        END
      ),
      0
    ) > 100000 THEN '98175'
    ELSE '98176'
  END AS HIGH_ABN_COST_PAT_FLAG
FROM
  tmp.tmp_med_beau_inp_qctag_enc_main AS m
  LEFT JOIN ods_win60.inpatient_bill AS ib
    ON m.ENCOUNTER_ID_SRC = ib.encounter_id
    AND m.HOSPITAL_SOID_SRC = ib.hospital_soid
    AND COALESCE(ib.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.inpatient_bill_detail AS ibd
    ON ib.inpatient_bill_id = ibd.inpatient_bill_id
    AND COALESCE(ibd.lake_del_flag, 0) = 0
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_med_beau_inp_qctag_enc_03_cost_key
  ON tmp.tmp_med_beau_inp_qctag_enc_03_cost (ENCOUNTER_ID);

-- ============================================================
-- 04_outcome: 死亡标志/死亡时间/不可逆疾病出院标志
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_04_outcome;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_04_outcome (
    ENCOUNTER_ID varchar(64),
    DEATH_FLAG varchar(8),
    DEATH_AT TIMESTAMP,
    IRREV_DISCH_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_med_beau_inp_qctag_enc_04_outcome (
    ENCOUNTER_ID,
    DEATH_FLAG,
    DEATH_AT,
    IRREV_DISCH_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN CAST(COALESCE(ie.discharge_outcome_code, 0) AS VARCHAR) = '136571'
    THEN '98175'
    WHEN MAX(
      CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%死亡%'
        AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '(死亡时间|死亡日期|宣告死亡|临床死亡)'
        THEN 1 ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS DEATH_FLAG,
  CASE
    WHEN CAST(COALESCE(ie.discharge_outcome_code, 0) AS VARCHAR) = '136571'
    THEN MAX(ie.discharged_from_hospital_at)
    ELSE NULL
  END AS DEATH_AT,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(dx.diagnosis_no, '') LIKE ANY (
          ARRAY['C%', 'I6%', 'J4%', 'J8%', 'K7%', 'N1%', 'N2%']
        )
        AND CAST(COALESCE(ie.discharge_outcome_code, 0) AS VARCHAR) = '136571'
        THEN 1 ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS IRREV_DISCH_FLAG
FROM
  tmp.tmp_med_beau_inp_qctag_enc_main AS m
  INNER JOIN ods_win60.inpatient_encounter AS ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
  LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
    AND COALESCE(dx.lake_del_flag, 0) = 0
    AND dx.diagnosis_pri_sec_code = 98451
  LEFT JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
    AND COALESCE(ec.is_del, 0) = 0
GROUP BY
  m.ENCOUNTER_ID,
  ie.discharge_outcome_code;

CREATE INDEX idx_tmp_med_beau_inp_qctag_enc_04_outcome_key
  ON tmp.tmp_med_beau_inp_qctag_enc_04_outcome (ENCOUNTER_ID);

-- ============================================================
-- 05_dispute: 医疗纠纷标志
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_05_dispute;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_05_dispute (
    ENCOUNTER_ID varchar(64),
    MED_DISPUTE_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_med_beau_inp_qctag_enc_05_dispute (
    ENCOUNTER_ID,
    MED_DISPUTE_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN EXISTS (
      SELECT 1
      FROM ods_blsj.aers_event ae2
      WHERE CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = ae2.zyh
    ) THEN '98175'
    ELSE '98176'
  END AS MED_DISPUTE_FLAG
FROM
  tmp.tmp_med_beau_inp_qctag_enc_main AS m
  INNER JOIN ods_win60.inpatient_encounter AS ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid;

CREATE INDEX idx_tmp_med_beau_inp_qctag_enc_05_dispute_key
  ON tmp.tmp_med_beau_inp_qctag_enc_05_dispute (ENCOUNTER_ID);

-- ============================================================
-- 06_aesth: 医美相关标签
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_06_aesth;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_06_aesth (
    ENCOUNTER_ID varchar(64),
    AESTH_DEPT_FLAG varchar(8),
    AESTH_SURG_FLAG varchar(8),
    AESTH_INJ_FLAG varchar(8),
    AESTH_PHOTO_THER_FLAG varchar(8),
    AESTH_THER_FLAG varchar(8),
    AESTH_INJ_BTX_FLAG varchar(8),
    AESTH_INJ_HA_FLAG varchar(8),
    AESTH_INJ_COMPL_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_med_beau_inp_qctag_enc_06_aesth (
    ENCOUNTER_ID,
    AESTH_DEPT_FLAG,
    AESTH_SURG_FLAG,
    AESTH_INJ_FLAG,
    AESTH_PHOTO_THER_FLAG,
    AESTH_THER_FLAG,
    AESTH_INJ_BTX_FLAG,
    AESTH_INJ_HA_FLAG,
    AESTH_INJ_COMPL_FLAG
  )
SELECT
  sub.ENCOUNTER_ID,
  CASE
    WHEN MAX(sub.aesth_dept_hit) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_DEPT_FLAG,
  CASE
    WHEN MAX(sub.aesth_surg_hit) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_SURG_FLAG,
  CASE
    WHEN MAX(sub.aesth_inj_hit) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_FLAG,
  CASE
    WHEN MAX(sub.aesth_photo_hit) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_PHOTO_THER_FLAG,
  CASE
    WHEN (
      MAX(sub.aesth_surg_hit) = 1
      OR MAX(sub.aesth_inj_hit) = 1
      OR MAX(sub.aesth_photo_hit) = 1
    ) THEN '98175'
    ELSE '98176'
  END AS AESTH_THER_FLAG,
  CASE
    WHEN MAX(sub.aesth_inj_btx_hit) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_BTX_FLAG,
  CASE
    WHEN MAX(sub.aesth_inj_ha_hit) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_HA_FLAG,
  CASE
    WHEN MAX(sub.aesth_inj_compl_hit) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_COMPL_FLAG
FROM (
  SELECT
    m.ENCOUNTER_ID,
    CASE
      WHEN COALESCE(org_cur.org_name, '') LIKE '%医疗美容%'
        OR COALESCE(org_cur.org_name, '') LIKE '%整形美容%'
        OR COALESCE(org_cur.org_name, '') LIKE '%烧伤整形%'
        OR COALESCE(org_adm.org_name, '') LIKE '%医疗美容%'
        OR COALESCE(org_adm.org_name, '') LIKE '%整形美容%'
        OR COALESCE(org_adm.org_name, '') LIKE '%烧伤整形%'
      THEN 1 ELSE 0
    END AS aesth_dept_hit,
    CASE
      WHEN COALESCE(sap.surgery_name, '') ~ '(重睑|睑袋|脂肪抽吸|吸脂|面部提拉|隆乳|乳房再造|瘢痕修整|毛发移植|隆鼻|隆颏|假体|美容|整形)'
        OR COALESCE(op.designedoptname, '') ~ '(重睑|睑袋|脂肪抽吸|吸脂|面部提拉|隆乳|乳房再造|瘢痕修整|毛发移植|隆鼻|隆颏|假体|美容|整形)'
      THEN 1 ELSE 0
    END AS aesth_surg_hit,
    CASE
      WHEN COALESCE(oi.order_item_content, '') ~ '(注射|肉毒|玻尿酸|透明质酸|填充)'
        OR COALESCE(ec.inp_emr_content_plain_text, '') ~ '(注射美容|肉毒毒素|玻尿酸|透明质酸注射|填充注射)'
      THEN 1 ELSE 0
    END AS aesth_inj_hit,
    CASE
      WHEN COALESCE(oi.order_item_content, '') ~ '(激光|光子|射频|光电|强脉冲|热玛吉|超声刀|皮秒|脱毛|祛斑|嫩肤|果酸换肤|微针|水光)'
        OR COALESCE(ec.inp_emr_content_plain_text, '') ~ '(激光治疗|光子嫩肤|射频治疗|光电治疗|强脉冲光)'
      THEN 1 ELSE 0
    END AS aesth_photo_hit,
    0 AS aesth_inj_btx_hit,
    0 AS aesth_inj_ha_hit,
    0 AS aesth_inj_compl_hit
  FROM
    tmp.tmp_med_beau_inp_qctag_enc_main m
    INNER JOIN ods_win60.inpatient_encounter ie
      ON m.ENCOUNTER_ID_SRC = ie.encounter_id
      AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
    LEFT JOIN ods_win60.organization org_cur
      ON ie.current_dept_id = org_cur.org_id
    LEFT JOIN ods_win60.organization org_adm
      ON ie.adm_dept_id = org_adm.org_id
    LEFT JOIN ods_win60.inp_surgical_plan sp
      ON ie.encounter_id = sp.encounter_id
      AND ie.hospital_soid = sp.hospital_soid
      AND COALESCE(sp.lake_del_flag, 0) = 0
    LEFT JOIN ods_win60.inp_surgical_anesthesia_plan sap
      ON sp.cli_order_item_id = sap.cli_order_item_id
      AND sp.hospital_soid = sap.hospital_soid
      AND COALESCE(sap.lake_del_flag, 0) = 0
    LEFT JOIN ods_wn_sm.th_busi_operation_info op
      ON ie.inpat_enc_reg_seq_no = op.inhospitalno
      AND COALESCE(op.lake_del_flag, 0) = 0
    LEFT JOIN ods_win60.inp_cli_order_item oi
      ON ie.encounter_id = oi.encounter_id
      AND ie.hospital_soid = oi.hospital_soid
      AND COALESCE(oi.lake_del_flag, 0) = 0
    LEFT JOIN ods_win60.inpatient_emr_content ec
      ON ie.encounter_id = ec.encounter_id
      AND ie.hospital_soid = ec.hospital_soid
      AND COALESCE(ec.is_del, 0) = 0
  UNION ALL
  SELECT
    m.ENCOUNTER_ID,
    0,
    0,
    0,
    0,
    CASE
      WHEN COALESCE(oi.order_item_content, '') ~ '(肉毒|BTX|保妥适|衡力|A型肉毒)'
      THEN 1 ELSE 0
    END AS aesth_inj_btx_hit,
    CASE
      WHEN COALESCE(oi.order_item_content, '') ~ '(玻尿酸|透明质酸|HA|瑞蓝|乔雅登|海薇|润百颜)'
      THEN 1 ELSE 0
    END AS aesth_inj_ha_hit,
    CASE
      WHEN (
        COALESCE(oi.order_item_content, '') ~ '(注射|肉毒|玻尿酸|透明质酸|填充)'
        AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '(并发症|不良反应|过敏|感染|坏死|栓塞|硬结|红肿)'
      )
      OR COALESCE(ar.summarycontent, '') ~ '(并发症|不良反应|过敏|感染|坏死|栓塞)'
      THEN 1 ELSE 0
    END AS aesth_inj_compl_hit
  FROM
    tmp.tmp_med_beau_inp_qctag_enc_main m
    INNER JOIN ods_win60.inpatient_encounter ie
      ON m.ENCOUNTER_ID_SRC = ie.encounter_id
      AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
    LEFT JOIN ods_win60.inp_cli_order_item oi
      ON ie.encounter_id = oi.encounter_id
      AND ie.hospital_soid = oi.hospital_soid
      AND COALESCE(oi.lake_del_flag, 0) = 0
    LEFT JOIN ods_win60.inpatient_emr_content ec
      ON ie.encounter_id = ec.encounter_id
      AND ie.hospital_soid = ec.hospital_soid
      AND COALESCE(ec.is_del, 0) = 0
    LEFT JOIN ods_wn_sm.th_busi_operation_info op
      ON ie.inpat_enc_reg_seq_no = op.inhospitalno
      AND COALESCE(op.lake_del_flag, 0) = 0
    LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
      ON op.regoptid = ar.regoptid
      AND COALESCE(ar.lake_del_flag, 0) = 0
) sub
GROUP BY
  sub.ENCOUNTER_ID;

CREATE INDEX idx_tmp_med_beau_inp_qctag_enc_06_aesth_key
  ON tmp.tmp_med_beau_inp_qctag_enc_06_aesth (ENCOUNTER_ID);

-- ============================================================
-- 99_final: 汇总最终结果
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_inp_qctag_enc_99_final;

CREATE TABLE
  tmp.tmp_med_beau_inp_qctag_enc_99_final (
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
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    FIRST_EXAM_THER_AT TIMESTAMP,
    FIRST_TRANS_AT TIMESTAMP,
    MAHP_UPLOAD_AT TIMESTAMP,
    TOTAL_COST numeric(19,4),
    INP_48H_TRANS_FLAG varchar(8),
    INP_8H_ORD_FLAG varchar(8),
    HIGH_ABN_COST_PAT_FLAG varchar(8),
    DEATH_FLAG varchar(8),
    DEATH_AT TIMESTAMP,
    IRREV_DISCH_FLAG varchar(8),
    MED_DISPUTE_FLAG varchar(8),
    INP_DAY_COUNT numeric(9,2),
    AESTH_DEPT_FLAG varchar(8),
    AESTH_SURG_FLAG varchar(8),
    AESTH_INJ_FLAG varchar(8),
    AESTH_PHOTO_THER_FLAG varchar(8),
    AESTH_THER_FLAG varchar(8),
    AESTH_INJ_BTX_FLAG varchar(8),
    AESTH_INJ_HA_FLAG varchar(8),
    AESTH_INJ_COMPL_FLAG varchar(8),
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
  tmp.tmp_med_beau_inp_qctag_enc_99_final (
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
    AESTH_DEPT_FLAG,
    AESTH_SURG_FLAG,
    AESTH_INJ_FLAG,
    AESTH_PHOTO_THER_FLAG,
    AESTH_THER_FLAG,
    AESTH_INJ_BTX_FLAG,
    AESTH_INJ_HA_FLAG,
    AESTH_INJ_COMPL_FLAG,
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
  -- 就诊标识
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
  b.DEPT_ID AS DEPT_ID,
  -- 住院科室标识 注释与示例：关联科室字典表DICT_DEPT
  b.DEPT_NO AS DEPT_NO,
  -- 住院科室编码 注释与示例：关联科室字典表DICT_DEPT
  b.DEPT_NAME AS DEPT_NAME,
  -- 住院科室名称
  b.ADMIT_AT AS ADMIT_AT,
  -- 入院时间
  b.DISCHARGE_AT AS DISCHARGE_AT,
  -- 出院时间
  v.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
  -- 首次检查/治疗医嘱时间
  v.FIRST_TRANS_AT AS FIRST_TRANS_AT,
  -- 首次转科时间
  v.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
  -- 病案上传时间
  c.TOTAL_COST AS TOTAL_COST,
  -- 住院总费用
  COALESCE(v.INP_48H_TRANS_FLAG, '98176') AS INP_48H_TRANS_FLAG,
  -- 入院48小时内转科标志 术语或枚举：98175:是,98176:否
  COALESCE(v.INP_8H_ORD_FLAG, '98176') AS INP_8H_ORD_FLAG,
  -- 入院8小时内开具医嘱标志 术语或枚举：98175:是,98176:否
  COALESCE(c.HIGH_ABN_COST_PAT_FLAG, '98176') AS HIGH_ABN_COST_PAT_FLAG,
  -- 高额异常费用患者标志 术语或枚举：98175:是,98176:否
  COALESCE(o.DEATH_FLAG, '98176') AS DEATH_FLAG,
  -- 死亡标志 术语或枚举：98175:是,98176:否 注释与示例：出院结局死亡或院内死亡
  o.DEATH_AT AS DEATH_AT,
  -- 死亡时间
  COALESCE(o.IRREV_DISCH_FLAG, '98176') AS IRREV_DISCH_FLAG,
  -- 不可逆疾病出院标志 术语或枚举：98175:是,98176:否
  COALESCE(d.MED_DISPUTE_FLAG, '98176') AS MED_DISPUTE_FLAG,
  -- 发生医疗纠纷标志 术语或枚举：98175:是,98176:否
  COALESCE(v.INP_DAY_COUNT, 0) AS INP_DAY_COUNT,
  -- 住院日数/出院占床日
  COALESCE(a.AESTH_DEPT_FLAG, '98176') AS AESTH_DEPT_FLAG,
  -- 医疗美容就诊标志 术语或枚举：98175:是,98176:否
  COALESCE(a.AESTH_SURG_FLAG, '98176') AS AESTH_SURG_FLAG,
  -- 整形美容手术项目标志 术语或枚举：98175:是,98176:否
  COALESCE(a.AESTH_INJ_FLAG, '98176') AS AESTH_INJ_FLAG,
  -- 注射美容项目标志 术语或枚举：98175:是,98176:否
  COALESCE(a.AESTH_PHOTO_THER_FLAG, '98176') AS AESTH_PHOTO_THER_FLAG,
  -- 光电治疗项目标志 术语或枚举：98175:是,98176:否
  COALESCE(a.AESTH_THER_FLAG, '98176') AS AESTH_THER_FLAG,
  -- 整形美容治疗标志 术语或枚举：98175:是,98176:否
  COALESCE(a.AESTH_INJ_BTX_FLAG, '98176') AS AESTH_INJ_BTX_FLAG,
  -- A型肉毒毒素注射标志 术语或枚举：98175:是,98176:否
  COALESCE(a.AESTH_INJ_HA_FLAG, '98176') AS AESTH_INJ_HA_FLAG,
  -- 玻尿酸注射标志 术语或枚举：98175:是,98176:否
  COALESCE(a.AESTH_INJ_COMPL_FLAG, '98176') AS AESTH_INJ_COMPL_FLAG,
  -- 注射美容并发症标志 术语或枚举：98175:是,98176:否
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
  b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
  -- LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_med_beau_inp_qctag_enc_01_base AS b
  LEFT JOIN tmp.tmp_med_beau_inp_qctag_enc_02_visit AS v
    ON b.ENCOUNTER_ID = v.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_inp_qctag_enc_03_cost AS c
    ON b.ENCOUNTER_ID = c.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_inp_qctag_enc_04_outcome AS o
    ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_inp_qctag_enc_05_dispute AS d
    ON b.ENCOUNTER_ID = d.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_inp_qctag_enc_06_aesth AS a
    ON b.ENCOUNTER_ID = a.ENCOUNTER_ID;

-- ============================================================
-- 增量删除目标表
-- ============================================================
DELETE FROM
  public.MED_BEAU_INP_QCTAG_ENC AS t
  USING tmp.tmp_med_beau_inp_qctag_enc_99_final AS f
WHERE
  t.ENCOUNTER_ID = f.ENCOUNTER_ID
  AND t.SYS_SOID = f.SYS_SOID
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

-- ============================================================
-- 最终插入目标表
-- ============================================================
INSERT INTO
  public.MED_BEAU_INP_QCTAG_ENC (
    ENCOUNTER_ID,
    -- 就诊标识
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
    DEPT_ID,
    -- 住院科室标识 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NO,
    -- 住院科室编码 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NAME,
    -- 住院科室名称
    ADMIT_AT,
    -- 入院时间
    DISCHARGE_AT,
    -- 出院时间
    FIRST_EXAM_THER_AT,
    -- 首次检查/治疗医嘱时间
    FIRST_TRANS_AT,
    -- 首次转科时间
    MAHP_UPLOAD_AT,
    -- 病案上传时间
    TOTAL_COST,
    -- 住院总费用
    INP_48H_TRANS_FLAG,
    -- 入院48小时内转科标志 术语或枚举：98175:是,98176:否
    INP_8H_ORD_FLAG,
    -- 入院8小时内开具医嘱标志 术语或枚举：98175:是,98176:否
    HIGH_ABN_COST_PAT_FLAG,
    -- 高额异常费用患者标志 术语或枚举：98175:是,98176:否
    DEATH_FLAG,
    -- 死亡标志 术语或枚举：98175:是,98176:否 注释与示例：出院结局死亡或院内死亡
    DEATH_AT,
    -- 死亡时间
    IRREV_DISCH_FLAG,
    -- 不可逆疾病出院标志 术语或枚举：98175:是,98176:否
    MED_DISPUTE_FLAG,
    -- 发生医疗纠纷标志 术语或枚举：98175:是,98176:否
    INP_DAY_COUNT,
    -- 住院日数/出院占床日
    AESTH_DEPT_FLAG,
    -- 医疗美容就诊标志 术语或枚举：98175:是,98176:否
    AESTH_SURG_FLAG,
    -- 整形美容手术项目标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_FLAG,
    -- 注射美容项目标志 术语或枚举：98175:是,98176:否
    AESTH_PHOTO_THER_FLAG,
    -- 光电治疗项目标志 术语或枚举：98175:是,98176:否
    AESTH_THER_FLAG,
    -- 整形美容治疗标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_BTX_FLAG,
    -- A型肉毒毒素注射标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_HA_FLAG,
    -- 玻尿酸注射标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_COMPL_FLAG,
    -- 注射美容并发症标志 术语或枚举：98175:是,98176:否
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
    LOCAL_TABLE_CREATED_AT
    -- LOCAL_TABLE_CREATED_AT
  )
SELECT
  f.ENCOUNTER_ID,
  -- 就诊标识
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
  f.DEPT_ID,
  -- 住院科室标识 注释与示例：关联科室字典表DICT_DEPT
  f.DEPT_NO,
  -- 住院科室编码 注释与示例：关联科室字典表DICT_DEPT
  f.DEPT_NAME,
  -- 住院科室名称
  f.ADMIT_AT,
  -- 入院时间
  f.DISCHARGE_AT,
  -- 出院时间
  f.FIRST_EXAM_THER_AT,
  -- 首次检查/治疗医嘱时间
  f.FIRST_TRANS_AT,
  -- 首次转科时间
  f.MAHP_UPLOAD_AT,
  -- 病案上传时间
  f.TOTAL_COST,
  -- 住院总费用
  f.INP_48H_TRANS_FLAG,
  -- 入院48小时内转科标志 术语或枚举：98175:是,98176:否
  f.INP_8H_ORD_FLAG,
  -- 入院8小时内开具医嘱标志 术语或枚举：98175:是,98176:否
  f.HIGH_ABN_COST_PAT_FLAG,
  -- 高额异常费用患者标志 术语或枚举：98175:是,98176:否
  f.DEATH_FLAG,
  -- 死亡标志 术语或枚举：98175:是,98176:否 注释与示例：出院结局死亡或院内死亡
  f.DEATH_AT,
  -- 死亡时间
  f.IRREV_DISCH_FLAG,
  -- 不可逆疾病出院标志 术语或枚举：98175:是,98176:否
  f.MED_DISPUTE_FLAG,
  -- 发生医疗纠纷标志 术语或枚举：98175:是,98176:否
  f.INP_DAY_COUNT,
  -- 住院日数/出院占床日
  f.AESTH_DEPT_FLAG,
  -- 医疗美容就诊标志 术语或枚举：98175:是,98176:否
  f.AESTH_SURG_FLAG,
  -- 整形美容手术项目标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_FLAG,
  -- 注射美容项目标志 术语或枚举：98175:是,98176:否
  f.AESTH_PHOTO_THER_FLAG,
  -- 光电治疗项目标志 术语或枚举：98175:是,98176:否
  f.AESTH_THER_FLAG,
  -- 整形美容治疗标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_BTX_FLAG,
  -- A型肉毒毒素注射标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_HA_FLAG,
  -- 玻尿酸注射标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_COMPL_FLAG,
  -- 注射美容并发症标志 术语或枚举：98175:是,98176:否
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
  f.LOCAL_TABLE_CREATED_AT
  -- LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_med_beau_inp_qctag_enc_99_final AS f;

