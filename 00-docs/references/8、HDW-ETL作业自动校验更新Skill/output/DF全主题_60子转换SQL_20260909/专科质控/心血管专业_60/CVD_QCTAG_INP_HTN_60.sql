CREATE SCHEMA IF NOT EXISTS tmp;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_main (
    encounter_id VARCHAR(64),
    sys_soid VARCHAR(64),
    hosp_scope_soid VARCHAR(64),
    mahp_dmts_id VARCHAR(64),
    hospital_soid_src VARCHAR(64)
);

DROP INDEX IF EXISTS tmp.idx_tmp_cvd_qctag_inp_htn_main;

INSERT INTO tmp.tmp_cvd_qctag_inp_htn_main (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    mahp_dmts_id,
    hospital_soid_src
)
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND A.MAHP_DMTS_ID IS NOT NULL
  AND A.ENCOUNTER_ID IS NOT NULL;

CREATE INDEX idx_tmp_cvd_qctag_inp_htn_main
    ON tmp.tmp_cvd_qctag_inp_htn_main (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

ANALYZE tmp.tmp_cvd_qctag_inp_htn_main;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_diagnosis_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_diagnosis_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    primary_diag_no VARCHAR(64),
    primary_diag_name VARCHAR(128),
    htn_flag_value VARCHAR(8),
    htn_flag_flag INT4 NOT NULL
);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_diagnosis_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_diagnosis_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_htn_60_diagnosis_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    primary_diag_no,
    primary_diag_name,
    htn_flag_value,
    htn_flag_flag
)
SELECT
    K.encounter_id AS encounter_id,
    K.sys_soid AS sys_soid,
    K.hosp_scope_soid AS hosp_scope_soid,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NO AS VARCHAR) ELSE NULL END) AS primary_diag_no,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NAME AS VARCHAR) ELSE NULL END) AS primary_diag_name,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%高血压%' OR CAST(DX.DIAGNOSIS_NO AS VARCHAR) LIKE 'I10%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS htn_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%高血压%' OR CAST(DX.DIAGNOSIS_NO AS VARCHAR) LIKE 'I10%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS htn_flag_flag
FROM tmp.tmp_cvd_qctag_inp_htn_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
    AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src and A.is_del='0'
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX
    ON DX.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND DX.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL
GROUP BY
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    abpm_flag_value VARCHAR(8),
    abpm_flag_flag INT4 NOT NULL,
    confirm_test_flag_value VARCHAR(8),
    confirm_test_flag_flag INT4 NOT NULL,
    cv_risk_flag_value VARCHAR(8),
    cv_risk_flag_flag INT4 NOT NULL,
    pa_flag_value VARCHAR(8),
    pa_flag_flag INT4 NOT NULL,
    renin_ald_flag_value VARCHAR(8),
    renin_ald_flag_flag INT4 NOT NULL
);

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base AS
SELECT
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid,
    A.MAHP_DMTS_ID AS mahp_dmts_id_num,
    A.HOSPITAL_SOID AS hospital_soid_num,
    A.ENCOUNTER_ID AS encounter_id_num
FROM tmp.tmp_cvd_qctag_inp_htn_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
   AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src
   AND COALESCE(A.IS_DEL, 0) = 0
WHERE A.MAHP_DMTS_ID IS NOT NULL
  AND A.ENCOUNTER_ID IS NOT NULL;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_ext_base
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base (encounter_id, sys_soid, hosp_scope_soid);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_ext_base_num
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base (encounter_id_num, hospital_soid_num, mahp_dmts_id_num);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_order_flags;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_order_flags AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%动态血压%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%ABPM%' THEN 1 ELSE 0 END) AS has_abpm,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%卡托普利%试验%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%卡托普利激发%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%生理盐水%试验%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%生理盐水%输注%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%盐水%负荷%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%口服高钠饮食%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%高钠饮食%试验%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%氟氢可的松%试验%' THEN 1 ELSE 0 END) AS has_confirm_test,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%心脏彩色多普勒%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%左心功能%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%室壁运动%' THEN 1 ELSE 0 END) AS has_heart_eval,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%肾动脉%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%双肾%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%肾上腺%' THEN 1 ELSE 0 END) AS has_renal_eval,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%颈部血管%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%四肢血管%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%血管彩色多普勒%' THEN 1 ELSE 0 END) AS has_vascular_eval,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%欧宝照相%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%小瞳验光%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%眼底%' THEN 1 ELSE 0 END) AS has_eye_eval,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%肾素%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%醛固酮%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%RAAS%' THEN 1 ELSE 0 END) AS has_renin_ald_order
FROM tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base B
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.ENCOUNTER_ID = B.encounter_id_num
   AND OI.HOSPITAL_SOID = B.hospital_soid_num
   AND COALESCE(OI.IS_DEL, 0) = 0
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_order_flags
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_order_flags (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_htn_60_order_flags;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_dx_flags;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_dx_flags AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CASE WHEN CAST(DX2.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' AND (CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'E26%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%原发性醛固酮增多症%') THEN 1 ELSE 0 END) AS has_pa
FROM tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base B
INNER JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX2
    ON DX2.MAHP_DMTS_ID = B.mahp_dmts_id_num
   AND DX2.HOSPITAL_SOID = B.hospital_soid_num
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_dx_flags
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_dx_flags (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_htn_60_dx_flags;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_cv_risk_level_flags;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_cv_risk_level_flags AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(COALESCE(RSK.has_htn_risk_level, 0)) AS has_htn_risk_level
FROM tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base B
LEFT JOIN (
    SELECT
        B1.encounter_id,
        B1.sys_soid,
        B1.hosp_scope_soid,
        1 AS has_htn_risk_level
    FROM tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base B1
    INNER JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX3
        ON DX3.MAHP_DMTS_ID = B1.mahp_dmts_id_num
       AND DX3.HOSPITAL_SOID = B1.hospital_soid_num
       AND COALESCE(DX3.IS_DEL, 0) = 0
    WHERE CAST(DX3.DIAGNOSIS_NAME AS VARCHAR) LIKE '%高血压%'
      AND (
          CAST(DX3.DIAGNOSIS_NAME AS VARCHAR) LIKE '%低危%'
          OR CAST(DX3.DIAGNOSIS_NAME AS VARCHAR) LIKE '%中危%'
          OR CAST(DX3.DIAGNOSIS_NAME AS VARCHAR) LIKE '%高危%'
          OR CAST(DX3.DIAGNOSIS_NAME AS VARCHAR) LIKE '%很高危%'
          OR CAST(DX3.DIAGNOSIS_NAME AS VARCHAR) LIKE '%极高危%'
      )
    GROUP BY B1.encounter_id, B1.sys_soid, B1.hosp_scope_soid
) RSK
    ON RSK.encounter_id = B.encounter_id
   AND RSK.sys_soid = B.sys_soid
   AND RSK.hosp_scope_soid = B.hosp_scope_soid
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_cv_risk_level_flags
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_cv_risk_level_flags (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_htn_60_cv_risk_level_flags;

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    abpm_flag_value,
    abpm_flag_flag,
    confirm_test_flag_value,
    confirm_test_flag_flag,
    cv_risk_flag_value,
    cv_risk_flag_flag,
    pa_flag_value,
    pa_flag_flag,
    renin_ald_flag_value,
    renin_ald_flag_flag
)
SELECT
    B.encounter_id AS encounter_id,
    B.sys_soid AS sys_soid,
    B.hosp_scope_soid AS hosp_scope_soid,
    CASE WHEN COALESCE(ORD.has_abpm, 0) = 1 THEN '98175' ELSE '98176' END AS abpm_flag_value,
    CASE WHEN COALESCE(ORD.has_abpm, 0) = 1 THEN 1 ELSE 0 END AS abpm_flag_flag,
    CASE WHEN COALESCE(ORD.has_confirm_test, 0) = 1 THEN '98175' ELSE '98176' END AS confirm_test_flag_value,
    CASE WHEN COALESCE(ORD.has_confirm_test, 0) = 1 THEN 1 ELSE 0 END AS confirm_test_flag_flag,
    CASE WHEN COALESCE(ORD.has_heart_eval, 0) + COALESCE(ORD.has_renal_eval, 0) + COALESCE(ORD.has_vascular_eval, 0) + COALESCE(ORD.has_eye_eval, 0) >= 2 OR COALESCE(CVR.has_htn_risk_level, 0) = 1 THEN '98175' ELSE '98176' END AS cv_risk_flag_value,
    CASE WHEN COALESCE(ORD.has_heart_eval, 0) + COALESCE(ORD.has_renal_eval, 0) + COALESCE(ORD.has_vascular_eval, 0) + COALESCE(ORD.has_eye_eval, 0) >= 2 OR COALESCE(CVR.has_htn_risk_level, 0) = 1 THEN 1 ELSE 0 END AS cv_risk_flag_flag,
    CASE WHEN COALESCE(DF.has_pa, 0) = 1 THEN '98175' ELSE '98176' END AS pa_flag_value,
    CASE WHEN COALESCE(DF.has_pa, 0) = 1 THEN 1 ELSE 0 END AS pa_flag_flag,
    CASE WHEN COALESCE(ORD.has_renin_ald_order, 0) = 1 THEN '98175' ELSE '98176' END AS renin_ald_flag_value,
    CASE WHEN COALESCE(ORD.has_renin_ald_order, 0) = 1 THEN 1 ELSE 0 END AS renin_ald_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_htn_60_ext_base B
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_htn_60_order_flags ORD
    ON ORD.encounter_id = B.encounter_id AND ORD.sys_soid = B.sys_soid AND ORD.hosp_scope_soid = B.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_htn_60_dx_flags DF
    ON DF.encounter_id = B.encounter_id AND DF.sys_soid = B.sys_soid AND DF.hosp_scope_soid = B.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_htn_60_cv_risk_level_flags CVR
    ON CVR.encounter_id = B.encounter_id AND CVR.sys_soid = B.sys_soid AND CVR.hosp_scope_soid = B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01_old;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01_old AS
SELECT * FROM tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_renin_ald_lis_evidence;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_renin_ald_lis_evidence AS
SELECT
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid,
    MAX(CASE WHEN (
        COALESCE(CAST(LR.itemname AS VARCHAR), '') ILIKE '%肾素%'
        OR COALESCE(CAST(LL.examname AS VARCHAR), '') ILIKE '%肾素%'
        OR COALESCE(CAST(LL.reporttitle AS VARCHAR), '') ILIKE '%肾素%'
    ) THEN 1 ELSE 0 END) AS has_renin,
    MAX(CASE WHEN (
        COALESCE(CAST(LR.itemname AS VARCHAR), '') ILIKE '%醛固酮%'
        OR COALESCE(CAST(LL.examname AS VARCHAR), '') ILIKE '%醛固酮%'
        OR COALESCE(CAST(LL.reporttitle AS VARCHAR), '') ILIKE '%醛固酮%'
        OR COALESCE(CAST(LR.itemname AS VARCHAR), '') ILIKE '%ARR%'
        OR COALESCE(CAST(LL.examname AS VARCHAR), '') ILIKE '%ARR%'
        OR COALESCE(CAST(LL.reporttitle AS VARCHAR), '') ILIKE '%ARR%'
    ) THEN 1 ELSE 0 END) AS has_aldosterone
FROM tmp.tmp_cvd_qctag_inp_htn_main K
INNER JOIN ods_wn_lis.lis_list LL
    ON CAST(LL.cureno AS VARCHAR) = K.encounter_id
   AND COALESCE(LL.lake_del_flag, 0) = 0
INNER JOIN ods_wn_lis.lis_result LR
    ON LR.applyno = LL.applyno
   AND LR.hospitalcode = LL.hospitalcode
   AND COALESCE(LR.lake_del_flag, 0) = 0
GROUP BY K.encounter_id, K.sys_soid, K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01 AS
SELECT
    O.encounter_id,
    O.sys_soid,
    O.hosp_scope_soid,
    O.abpm_flag_value,
    O.abpm_flag_flag,
    O.confirm_test_flag_value,
    O.confirm_test_flag_flag,
    O.cv_risk_flag_value,
    O.cv_risk_flag_flag,
    O.pa_flag_value,
    O.pa_flag_flag,
    CASE
        WHEN O.pa_flag_value = '98175'
         AND COALESCE(E.has_renin, 0) = 1
         AND COALESCE(E.has_aldosterone, 0) = 1 THEN '98175'
        ELSE '98176'
    END AS renin_ald_flag_value,
    CASE
        WHEN O.pa_flag_value = '98175'
         AND COALESCE(E.has_renin, 0) = 1
         AND COALESCE(E.has_aldosterone, 0) = 1 THEN 1
        ELSE 0
    END AS renin_ald_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01_old O
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_htn_60_renin_ald_lis_evidence E
    ON E.encounter_id = O.encounter_id
   AND E.sys_soid = O.sys_soid
   AND E.hosp_scope_soid = O.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01_rec
    ON tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01 (encounter_id, sys_soid, hosp_scope_soid);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_01;

CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_01
AS
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    CAST(VM_ENCOUNTER_TYPE.target_id AS VARCHAR) AS encounter_type_code,
    CAST(VS_ENCOUNTER_TYPE.value_no AS VARCHAR) AS encounter_type_no,
    CAST(VM_ENCOUNTER_TYPE.target_name AS VARCHAR) AS encounter_type_name,
    CAST(A.PERSON_ID AS VARCHAR) AS person_id,
    CAST(A.FULL_NAME AS VARCHAR) AS full_name,
    CAST(P.BIRTH_DATE AS DATE) AS birth_date,
    CAST(VM_GENDER.target_id AS VARCHAR) AS gender_code,
    CAST(VS_GENDER.value_no AS VARCHAR) AS gender_no,
    CAST(VM_GENDER.target_name AS VARCHAR) AS gender_name,
    CAST(A.ADMITTED_DATE AS TIMESTAMP) AS record_at,
    CAST(A.ADMITTED_DATE AS TIMESTAMP) AS admit_at,
    CAST(A.ADMITTED_DEPT_ID AS VARCHAR) AS admit_dept_id,
    CAST(A.ADMITTED_DEPT_NO AS VARCHAR) AS admit_dept_no,
    CAST(A.ADMITTED_DEPT_NAME AS VARCHAR) AS admit_dept_name,
    CAST(A.DISCHARGED_DATE AS TIMESTAMP) AS discharge_at,
    CAST(A.DISCHARGED_DEPT_ID AS VARCHAR) AS disch_dept_id,
    CAST(A.DISCHARGED_DEPT_NO AS VARCHAR) AS disch_dept_no,
    CAST(A.DISCHARGED_DEPT_NAME AS VARCHAR) AS disch_dept_name,
    CAST(A.ATTENDING_DOCT_ID AS VARCHAR) AS attending_doctor_id,
    CAST(A.ATTENDING_DOCT_NO AS VARCHAR) AS attending_doctor_no,
    CAST(A.ATTENDING_DOCT_NAME AS VARCHAR) AS attending_doctor_name,
    CAST(F_DX.primary_diag_no AS VARCHAR) AS primary_diag_no,
    CAST(F_DX.primary_diag_name AS VARCHAR) AS primary_diag_name,
    COALESCE(F_DX.htn_flag_value, '98176') AS htn_flag,
    COALESCE(F_EXT.pa_flag_value, '98176') AS pa_flag,
    COALESCE(F_EXT.abpm_flag_value, '98176') AS abpm_flag,
    COALESCE(F_EXT.cv_risk_flag_value, '98176') AS cv_risk_flag,
    COALESCE(F_EXT.renin_ald_flag_value, '98176') AS renin_ald_flag,
    COALESCE(F_EXT.confirm_test_flag_value, '98176') AS confirm_test_flag,
    '1' AS current_status,
    CAST(ORG.id AS VARCHAR) AS hospital_area_id,
    CAST(ORG.code AS VARCHAR) AS hospital_area_no,
    CAST(ORG.id AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(ORG.hospital_district_id, ORG.id)AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid,
    CAST(COALESCE(A.IS_DEL, 0) AS SMALLINT) AS is_del,
    COALESCE(CAST(A.CREATED_AT AS TIMESTAMP), NOW()) AS created_at,
    COALESCE(CAST(A.MODIFIED_AT AS TIMESTAMP), NOW()) AS modified_at,
    CAST(A.LAKE_MODIFIED_AT AS TIMESTAMP) AS lake_modified_at,
    NOW() AS local_table_created_at
FROM tmp.tmp_cvd_qctag_inp_htn_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
    AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src and A.is_del='0'
LEFT JOIN ods_win60.INPATIENT_ENCOUNTER IE
    ON IE.ENCOUNTER_ID = A.ENCOUNTER_ID
    AND IE.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_PATIENT P
    ON P.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND P.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX
    ON DX.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND DX.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN public.value_mapping VM_ENCOUNTER_TYPE
    ON CAST(IE.encounter_type_code AS VARCHAR) = VM_ENCOUNTER_TYPE.source_id
    AND VM_ENCOUNTER_TYPE.org_id = '1'
LEFT JOIN public.VALUE_SET VS_ENCOUNTER_TYPE
    ON CAST(IE.encounter_type_code AS VARCHAR) = VS_ENCOUNTER_TYPE.value_id
LEFT JOIN public.value_mapping VM_GENDER
    ON CAST(P.gender_code AS VARCHAR) = VM_GENDER.source_id
    AND VM_GENDER.org_id = '1'
LEFT JOIN public.VALUE_SET VS_GENDER
    ON CAST(P.gender_code AS VARCHAR) = VS_GENDER.value_id
LEFT JOIN public.basedata_organization ORG
    ON CAST(A.HOSPITAL_SOID AS VARCHAR) = ORG.code
    AND ORG.is_del='0'
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_htn_60_diagnosis_caliber_01 F_DX
    ON F_DX.encounter_id = K.encounter_id
    AND F_DX.sys_soid = K.sys_soid
    AND F_DX.hosp_scope_soid = K.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_htn_60_extension_flags_caliber_01 F_EXT
    ON F_EXT.encounter_id = K.encounter_id
    AND F_EXT.sys_soid = K.sys_soid
    AND F_EXT.hosp_scope_soid = K.hosp_scope_soid
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL;

CREATE INDEX idx_cvd_qctag_inp_htn_01
    ON tmp.tmp_cvd_qctag_inp_htn_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

DELETE FROM public.cvd_qctag_inp_htn T
USING tmp.tmp_cvd_qctag_inp_htn_01 D
WHERE T.encounter_id = D.encounter_id
    AND T.sys_soid = D.sys_soid
    AND T.hosp_scope_soid = D.hosp_scope_soid;

INSERT INTO public.cvd_qctag_inp_htn (
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    birth_date,
    gender_code,
    gender_no,
    gender_name,
    record_at,
    admit_at,
    admit_dept_id,
    admit_dept_no,
    admit_dept_name,
    discharge_at,
    disch_dept_id,
    disch_dept_no,
    disch_dept_name,
    attending_doctor_id,
    attending_doctor_no,
    attending_doctor_name,
    primary_diag_no,
    primary_diag_name,
    htn_flag,
    pa_flag,
    abpm_flag,
    cv_risk_flag,
    renin_ald_flag,
    confirm_test_flag,
    current_status,
    hospital_area_id,
    hospital_area_no,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at
,
    source_table_created_at
)
SELECT
    D.encounter_id AS encounter_id,
    D.encounter_type_code AS encounter_type_code,
    D.encounter_type_no AS encounter_type_no,
    D.encounter_type_name AS encounter_type_name,
    D.person_id AS person_id,
    D.full_name AS full_name,
    D.birth_date AS birth_date,
    D.gender_code AS gender_code,
    D.gender_no AS gender_no,
    D.gender_name AS gender_name,
    D.record_at AS record_at,
    D.admit_at AS admit_at,
    D.admit_dept_id AS admit_dept_id,
    D.admit_dept_no AS admit_dept_no,
    D.admit_dept_name AS admit_dept_name,
    D.discharge_at AS discharge_at,
    D.disch_dept_id AS disch_dept_id,
    D.disch_dept_no AS disch_dept_no,
    D.disch_dept_name AS disch_dept_name,
    D.attending_doctor_id AS attending_doctor_id,
    D.attending_doctor_no AS attending_doctor_no,
    D.attending_doctor_name AS attending_doctor_name,
    D.primary_diag_no AS primary_diag_no,
    D.primary_diag_name AS primary_diag_name,
    D.htn_flag AS htn_flag,
    D.pa_flag AS pa_flag,
    D.abpm_flag AS abpm_flag,
    D.cv_risk_flag AS cv_risk_flag,
    D.renin_ald_flag AS renin_ald_flag,
    D.confirm_test_flag AS confirm_test_flag,
    D.current_status AS current_status,
    D.hospital_area_id AS hospital_area_id,
    D.hospital_area_no AS hospital_area_no,
    D.hosp_scope_soid AS hosp_scope_soid,
    D.hospital_soid AS hospital_soid,
    D.sys_soid AS sys_soid,
    D.is_del AS is_del,
    D.created_at AS created_at,
    D.modified_at AS modified_at,
    NOW() AS local_table_created_at
,
    D.lake_modified_at AS source_table_created_at
FROM tmp.tmp_cvd_qctag_inp_htn_01 D;

