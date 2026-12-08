CREATE SCHEMA IF NOT EXISTS tmp;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_main (
    encounter_id VARCHAR(64),
    sys_soid VARCHAR(64),
    hosp_scope_soid VARCHAR(64),
    mahp_dmts_id VARCHAR(64),
    hospital_soid_src VARCHAR(64)
);

DROP INDEX IF EXISTS tmp.idx_tmp_cvd_qctag_inp_evar_main;

CREATE INDEX idx_tmp_cvd_qctag_inp_evar_main
    ON tmp.tmp_cvd_qctag_inp_evar_main (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_cvd_qctag_inp_evar_main (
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
  AND A.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
INNER JOIN ods_win60.INPATIENT_ENCOUNTER IE
    ON IE.ENCOUNTER_ID = A.ENCOUNTER_ID
   AND IE.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND IE.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
INNER JOIN ods_win60.MAHP_DMTS_PATIENT P
    ON P.MAHP_DMTS_ID = A.MAHP_DMTS_ID
   AND P.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND P.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
INNER JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX
    ON DX.MAHP_DMTS_ID = A.MAHP_DMTS_ID
   AND DX.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND DX.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
INNER JOIN ods_win60.MAHP_DMTS_EXTENSION TE
    ON TE.MAHP_DMTS_ID = A.MAHP_DMTS_ID
   AND TE.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND TE.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI_INC
    ON CAST(OI_INC.ENCOUNTER_ID AS VARCHAR) = CAST(A.ENCOUNTER_ID AS VARCHAR)
   AND OI_INC.HOSPITAL_SOID = A.HOSPITAL_SOID
   AND COALESCE(OI_INC.IS_DEL, 0) = 0
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND OI_INC.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG_INC
    ON SURG_INC.MAHP_DMTS_ID = A.MAHP_DMTS_ID
   AND SURG_INC.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND SURG_INC.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(A.ENCOUNTER_ID AS VARCHAR) AS encounter_id,
    'WIN60' AS sys_soid,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hosp_scope_soid,
    CAST(A.MAHP_DMTS_ID AS VARCHAR) AS mahp_dmts_id,
    CAST(A.HOSPITAL_SOID AS VARCHAR) AS hospital_soid_src
FROM ods_win60.MAHP_DMTS_MAIN A
INNER JOIN public.FU_QCTAG_FOLLOWUP FU_INC
    ON CAST(FU_INC.encounter_id AS VARCHAR) = CAST(A.ENCOUNTER_ID AS VARCHAR)
   AND CAST(FU_INC.hospital_soid AS VARCHAR) = CAST(A.HOSPITAL_SOID AS VARCHAR)
   AND COALESCE(FU_INC.is_del, 0) = 0
WHERE COALESCE(CAST(A.IS_DEL AS VARCHAR), '0') = '0'
  AND NULLIF(FU_INC.local_table_created_at, '')::timestamp >= ${QCTAG_INCREMENT_TIME}
;

INSERT INTO tmp.tmp_cvd_qctag_inp_evar_main (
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
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO SM_INC
    ON CAST(SM_INC.INHOSPITALNO AS VARCHAR) = CAST(A.ENCOUNTER_ID AS VARCHAR)
   AND COALESCE(SM_INC.lake_del_flag, 0) = 0 AND COALESCE(SM_INC.archstate, '0') <> '9' AND COALESCE(SM_INC.state, '') NOT IN ('9', '99') AND COALESCE(SM_INC.cancletime, '') = ''
   AND (COALESCE(CAST(SM_INC.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM_INC.designedoptcode AS VARCHAR), '') ILIKE '%39.71%' OR COALESCE(CAST(SM_INC.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM_INC.designedoptcode AS VARCHAR), '') ILIKE '%39.73%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%主动脉%腔内%修复%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%主动脉覆膜支架%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%主动脉支架%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%EVAR%')
WHERE COALESCE(A.is_del, 0) = 0
  AND SM_INC.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME};

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    primary_diag_no VARCHAR(64),
    primary_diag_name VARCHAR(128),
    evar_flag_value VARCHAR(8),
    evar_flag_flag INT4 NOT NULL
);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    primary_diag_no,
    primary_diag_name,
    evar_flag_value,
    evar_flag_flag
)
SELECT
    K.encounter_id AS encounter_id,
    K.sys_soid AS sys_soid,
    K.hosp_scope_soid AS hosp_scope_soid,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NO AS VARCHAR) ELSE NULL END) AS primary_diag_no,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NAME AS VARCHAR) ELSE NULL END) AS primary_diag_name,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%主动脉瘤%' OR CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%EVAR%' OR CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%腔内修复%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS evar_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%主动脉瘤%' OR CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%EVAR%' OR CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%腔内修复%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS evar_flag_flag
FROM tmp.tmp_cvd_qctag_inp_evar_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
    AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src and  A.is_del='0'
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX
    ON DX.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND DX.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL
GROUP BY
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_evar_60_extension_flags_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_evar_60_extension_flags_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    aki_flag_value VARCHAR(8),
    aki_flag_flag INT4 NOT NULL,
    cta_30d_flag_value VARCHAR(8),
    cta_30d_flag_flag INT4 NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL,
    endoleak_flag_value VARCHAR(8),
    endoleak_flag_flag INT4 NOT NULL,
    fu_30d_evar_flag_value VARCHAR(8),
    fu_30d_evar_flag_flag INT4 NOT NULL,
    mi_flag_value VARCHAR(8),
    mi_flag_flag INT4 NOT NULL,
    mv_24h_flag_value VARCHAR(8),
    mv_24h_flag_flag INT4 NOT NULL,
    pre_bb_evar_flag_value VARCHAR(8),
    pre_bb_evar_flag_flag INT4 NOT NULL,
    pre_statin_evar_flag_value VARCHAR(8),
    pre_statin_evar_flag_flag INT4 NOT NULL,
    sci_flag_value VARCHAR(8),
    sci_flag_flag INT4 NOT NULL,
    stroke_flag_value VARCHAR(8),
    stroke_flag_flag INT4 NOT NULL,
    unplan_surg_flag_value VARCHAR(8),
    unplan_surg_flag_flag INT4 NOT NULL
);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_evar_60_extension_flags_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_evar_60_extension_flags_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_evar_60_extension_flags_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    aki_flag_value,
    aki_flag_flag,
    cta_30d_flag_value,
    cta_30d_flag_flag,
    disch_death_flag_value,
    disch_death_flag_flag,
    endoleak_flag_value,
    endoleak_flag_flag,
    fu_30d_evar_flag_value,
    fu_30d_evar_flag_flag,
    mi_flag_value,
    mi_flag_flag,
    mv_24h_flag_value,
    mv_24h_flag_flag,
    pre_bb_evar_flag_value,
    pre_bb_evar_flag_flag,
    pre_statin_evar_flag_value,
    pre_statin_evar_flag_flag,
    sci_flag_value,
    sci_flag_flag,
    stroke_flag_value,
    stroke_flag_flag,
    unplan_surg_flag_value,
    unplan_surg_flag_flag
)
SELECT
    K.encounter_id AS encounter_id,
    K.sys_soid AS sys_soid,
    K.hosp_scope_soid AS hosp_scope_soid,
    CASE
        WHEN MAX(CASE WHEN ((CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'N17%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE 'N17%') OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%急性肾%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%肾衰竭%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%急性肾损伤%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS aki_flag_value,
    CASE
        WHEN MAX(CASE WHEN ((CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'N17%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE 'N17%') OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%急性肾%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%肾衰竭%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%急性肾损伤%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS aki_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%CTA%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%主动脉%CT%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%血管%CT%') AND CAST(OI.CREATED_AT AS TIMESTAMP) <= CAST(A.ADMITTED_DATE AS TIMESTAMP) + INTERVAL '720 hours' THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS cta_30d_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%CTA%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%主动脉%CT%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%血管%CT%') AND CAST(OI.CREATED_AT AS TIMESTAMP) <= CAST(A.ADMITTED_DATE AS TIMESTAMP) + INTERVAL '720 hours' THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS cta_30d_flag_flag,
    CASE
        WHEN MAX(CASE WHEN CAST(A.DISCHARGE_TYPE_NAME AS VARCHAR) LIKE '%死亡%' THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS disch_death_flag_value,
    CASE
        WHEN MAX(CASE WHEN CAST(A.DISCHARGE_TYPE_NAME AS VARCHAR) LIKE '%死亡%' THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS disch_death_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%内漏%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%Endoleak%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS endoleak_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%内漏%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%Endoleak%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS endoleak_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(A.DISCHARGED_DATE AS TIMESTAMP) IS NOT NULL AND CAST(FU.followup_at AS TIMESTAMP) IS NOT NULL AND CAST(FU.followup_at AS TIMESTAMP) >= CAST(A.DISCHARGED_DATE AS TIMESTAMP) AND CAST(FU.followup_at AS TIMESTAMP) < CAST(A.DISCHARGED_DATE AS TIMESTAMP) + INTERVAL '30 days') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS fu_30d_evar_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(A.DISCHARGED_DATE AS TIMESTAMP) IS NOT NULL AND CAST(FU.followup_at AS TIMESTAMP) IS NOT NULL AND CAST(FU.followup_at AS TIMESTAMP) >= CAST(A.DISCHARGED_DATE AS TIMESTAMP) AND CAST(FU.followup_at AS TIMESTAMP) < CAST(A.DISCHARGED_DATE AS TIMESTAMP) + INTERVAL '30 days') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS fu_30d_evar_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I21%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I22%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心肌梗死%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS mi_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I21%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I22%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心肌梗死%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS mi_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%机械通气%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%呼吸机%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%气管插管%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS mv_24h_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%机械通气%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%呼吸机%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%气管插管%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS mv_24h_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%洛尔%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%卡维地洛%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS pre_bb_evar_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%洛尔%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%卡维地洛%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS pre_bb_evar_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%他汀%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%血脂康%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS pre_statin_evar_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%他汀%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%血脂康%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS pre_statin_evar_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%脊髓%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%SCI%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS sci_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%脊髓%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%SCI%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS sci_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I60%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I61%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I62%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I63%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I64%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%脑卒中%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%脑梗%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS stroke_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I60%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I61%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I62%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I63%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I64%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%脑卒中%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%脑梗%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS stroke_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(SURG.unexpected_reoperation_flag AS VARCHAR) = '98175' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非计划%' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非预期%' OR CAST(SURG.unexpected_reoperation_no AS VARCHAR) IN ('98175', '1')) THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS unplan_surg_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(SURG.unexpected_reoperation_flag AS VARCHAR) = '98175' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非计划%' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非预期%' OR CAST(SURG.unexpected_reoperation_no AS VARCHAR) IN ('98175', '1')) THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS unplan_surg_flag_flag
FROM tmp.tmp_cvd_qctag_inp_evar_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
    AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src  and  A.is_del='0'
LEFT JOIN ods_win60.INPATIENT_ENCOUNTER IE_ORD
    ON IE_ORD.ENCOUNTER_ID = A.ENCOUNTER_ID
    AND IE_ORD.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.ENCOUNTER_ID = IE_ORD.ENCOUNTER_ID
    AND OI.HOSPITAL_SOID = A.HOSPITAL_SOID
    AND COALESCE(OI.IS_DEL, 0) = 0
LEFT JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG
    ON SURG.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND SURG.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX2
    ON DX2.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND DX2.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN public.FU_QCTAG_FOLLOWUP FU
    ON CAST(FU.encounter_id AS VARCHAR) = CAST(A.ENCOUNTER_ID AS VARCHAR)
    AND CAST(FU.hospital_soid AS VARCHAR) = CAST(A.HOSPITAL_SOID AS VARCHAR)
    AND COALESCE(FU.is_del, 0) = 0
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL
GROUP BY
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01_old;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01_old AS
SELECT * FROM tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01 AS
SELECT
    O.encounter_id,
    O.sys_soid,
    O.hosp_scope_soid,
    O.primary_diag_no,
    O.primary_diag_name,
    CASE WHEN EXISTS (
        SELECT 1
        FROM tmp.tmp_cvd_qctag_inp_evar_main K
        INNER JOIN ods_win60.MAHP_DMTS_MAIN A
            ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
           AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src
           AND COALESCE(A.IS_DEL, 0) = 0
        INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG
            ON SURG.MAHP_DMTS_ID = A.MAHP_DMTS_ID
           AND SURG.HOSPITAL_SOID = A.HOSPITAL_SOID
        WHERE K.encounter_id = O.encounter_id
          AND K.sys_soid = O.sys_soid
          AND K.hosp_scope_soid = O.hosp_scope_soid
          AND (CAST(SURG.operation_no AS VARCHAR) LIKE '39.71%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '39.73%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉%腔内%修复%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉覆膜支架%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉支架%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%EVAR%')
    ) OR EXISTS (
        SELECT 1
        FROM ods_wn_sm.TH_BUSI_OPERATION_INFO SM
        WHERE CAST(SM.INHOSPITALNO AS VARCHAR) = O.encounter_id
          AND COALESCE(SM.lake_del_flag, 0) = 0 AND COALESCE(SM.archstate, '0') <> '9' AND COALESCE(SM.state, '') NOT IN ('9', '99') AND COALESCE(SM.cancletime, '') = ''
          AND (COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%39.71%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%39.73%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉%腔内%修复%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉覆膜支架%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉支架%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%EVAR%')
    ) THEN '98175' ELSE '98176' END AS evar_flag_value,
    CASE WHEN EXISTS (
        SELECT 1
        FROM tmp.tmp_cvd_qctag_inp_evar_main K
        INNER JOIN ods_win60.MAHP_DMTS_MAIN A
            ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
           AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src
           AND COALESCE(A.IS_DEL, 0) = 0
        INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG
            ON SURG.MAHP_DMTS_ID = A.MAHP_DMTS_ID
           AND SURG.HOSPITAL_SOID = A.HOSPITAL_SOID
        WHERE K.encounter_id = O.encounter_id
          AND K.sys_soid = O.sys_soid
          AND K.hosp_scope_soid = O.hosp_scope_soid
          AND (CAST(SURG.operation_no AS VARCHAR) LIKE '39.71%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '39.73%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉%腔内%修复%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉覆膜支架%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉支架%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%EVAR%')
    ) OR EXISTS (
        SELECT 1
        FROM ods_wn_sm.TH_BUSI_OPERATION_INFO SM
        WHERE CAST(SM.INHOSPITALNO AS VARCHAR) = O.encounter_id
          AND COALESCE(SM.lake_del_flag, 0) = 0 AND COALESCE(SM.archstate, '0') <> '9' AND COALESCE(SM.state, '') NOT IN ('9', '99') AND COALESCE(SM.cancletime, '') = ''
          AND (COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%39.71%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%39.73%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉%腔内%修复%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉覆膜支架%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉支架%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%EVAR%')
    ) THEN 1 ELSE 0 END AS evar_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01_old O;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01_rec
    ON tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01 (encounter_id, sys_soid, hosp_scope_soid);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_01;

CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_01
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
    CAST(COALESCE(SURG_P.operation_start_at, SURG_P.operation_performed_at) AS TIMESTAMP) AS surgery_at,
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
    CAST(SURG_P.mahp_dmts_icd_operation_id AS VARCHAR) AS surgery_id,
    CAST(SURG_P.operation_no AS VARCHAR) AS surgery_no,
    CAST(SURG_P.operation_name AS VARCHAR) AS surgery_name,
    COALESCE(F_DX.evar_flag_value, '98176') AS evar_flag,
    COALESCE(F_EXT.unplan_surg_flag_value, '98176') AS unplan_surg_flag,
    COALESCE(F_EXT.pre_bb_evar_flag_value, '98176') AS pre_bb_evar_flag,
    COALESCE(F_EXT.pre_statin_evar_flag_value, '98176') AS pre_statin_evar_flag,
    COALESCE(F_EXT.endoleak_flag_value, '98176') AS endoleak_flag,
    COALESCE(F_EXT.sci_flag_value, '98176') AS sci_flag,
    COALESCE(F_EXT.mv_24h_flag_value, '98176') AS mv_24h_flag,
    COALESCE(F_EXT.stroke_flag_value, '98176') AS stroke_flag,
    COALESCE(F_EXT.aki_flag_value, '98176') AS aki_flag,
    COALESCE(F_EXT.mi_flag_value, '98176') AS mi_flag,
    COALESCE(F_EXT.disch_death_flag_value, '98176') AS disch_death_flag,
    CASE WHEN CAST(A.DISCHARGE_TYPE_NAME AS VARCHAR) LIKE '%死亡%' THEN CAST(COALESCE(A.discharged_at, A.discharged_date) AS TIMESTAMP) ELSE CAST(NULL AS TIMESTAMP) END AS death_at,
    COALESCE(F_EXT.fu_30d_evar_flag_value, '98176') AS fu_30d_evar_flag,
    COALESCE(F_EXT.cta_30d_flag_value, '98176') AS cta_30d_flag,
    '1' AS current_status,
    CAST(ORG.id AS VARCHAR) AS hospital_area_id,
    CAST(ORG.code AS VARCHAR) AS hospital_area_no,
    CAST(ORG.id AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(org.hospital_district_id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid,
    CAST(COALESCE(A.IS_DEL, 0) AS SMALLINT) AS is_del,
    COALESCE(CAST(A.CREATED_AT AS TIMESTAMP), NOW()) AS created_at,
    COALESCE(CAST(A.MODIFIED_AT AS TIMESTAMP), NOW()) AS modified_at,
    CAST(A.LAKE_MODIFIED_AT AS TIMESTAMP) AS lake_modified_at,
    NOW() AS local_table_created_at
FROM tmp.tmp_cvd_qctag_inp_evar_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
    AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src  and  A.is_del='0'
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
LEFT JOIN ods_win60.mahp_dmts_icd_operation SURG_P
    ON CAST(SURG_P.mahp_dmts_id AS VARCHAR) = CAST(A.MAHP_DMTS_ID AS VARCHAR)
    AND CAST(SURG_P.hospital_soid AS VARCHAR) = CAST(A.HOSPITAL_SOID AS VARCHAR)
    AND CAST(SURG_P.primary_operation_flag AS VARCHAR) = '98175'
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_evar_60_diagnosis_caliber_01 F_DX
    ON F_DX.encounter_id = K.encounter_id
    AND F_DX.sys_soid = K.sys_soid
    AND F_DX.hosp_scope_soid = K.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_evar_60_extension_flags_caliber_01 F_EXT
    ON F_EXT.encounter_id = K.encounter_id
    AND F_EXT.sys_soid = K.sys_soid
    AND F_EXT.hosp_scope_soid = K.hosp_scope_soid
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL;

CREATE INDEX idx_cvd_qctag_inp_evar_01
    ON tmp.tmp_cvd_qctag_inp_evar_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

DELETE FROM public.cvd_qctag_inp_evar T
USING tmp.tmp_cvd_qctag_inp_evar_01 D
WHERE T.encounter_id = D.encounter_id
    AND T.sys_soid = D.sys_soid
    AND T.hosp_scope_soid = D.hosp_scope_soid;

INSERT INTO public.cvd_qctag_inp_evar (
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
    surgery_at,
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
    surgery_id,
    surgery_no,
    surgery_name,
    evar_flag,
    unplan_surg_flag,
    pre_bb_evar_flag,
    pre_statin_evar_flag,
    endoleak_flag,
    sci_flag,
    mv_24h_flag,
    stroke_flag,
    aki_flag,
    mi_flag,
    disch_death_flag,
    death_at,
    fu_30d_evar_flag,
    cta_30d_flag,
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
    D.surgery_at AS surgery_at,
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
    D.surgery_id AS surgery_id,
    D.surgery_no AS surgery_no,
    D.surgery_name AS surgery_name,
    D.evar_flag AS evar_flag,
    D.unplan_surg_flag AS unplan_surg_flag,
    D.pre_bb_evar_flag AS pre_bb_evar_flag,
    D.pre_statin_evar_flag AS pre_statin_evar_flag,
    D.endoleak_flag AS endoleak_flag,
    D.sci_flag AS sci_flag,
    D.mv_24h_flag AS mv_24h_flag,
    D.stroke_flag AS stroke_flag,
    D.aki_flag AS aki_flag,
    D.mi_flag AS mi_flag,
    D.disch_death_flag AS disch_death_flag,
    D.death_at AS death_at,
    D.fu_30d_evar_flag AS fu_30d_evar_flag,
    D.cta_30d_flag AS cta_30d_flag,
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
FROM tmp.tmp_cvd_qctag_inp_evar_01 D;

