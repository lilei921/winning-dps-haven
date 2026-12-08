CREATE SCHEMA IF NOT EXISTS tmp;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_main (
    encounter_id VARCHAR(64),
    sys_soid VARCHAR(64),
    hosp_scope_soid VARCHAR(64),
    mahp_dmts_id VARCHAR(64),
    hospital_soid_src VARCHAR(64)
);

DROP INDEX IF EXISTS tmp.idx_tmp_cvd_qctag_inp_chd_main;

CREATE INDEX idx_tmp_cvd_qctag_inp_chd_main
    ON tmp.tmp_cvd_qctag_inp_chd_main (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_cvd_qctag_inp_chd_main (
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
;

INSERT INTO tmp.tmp_cvd_qctag_inp_chd_main (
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
   AND (COALESCE(CAST(SM_INC.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM_INC.designedoptcode AS VARCHAR), '') ILIKE '%35.5%' OR COALESCE(CAST(SM_INC.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM_INC.designedoptcode AS VARCHAR), '') ILIKE '%35.96%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%先天性心脏病%介入%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%房间隔缺损%封堵%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%室间隔缺损%封堵%' OR CAST(SM_INC.designedoptname AS VARCHAR) ILIKE '%动脉导管未闭%封堵%')
WHERE COALESCE(A.is_del, 0) = 0
  AND SM_INC.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME};

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    primary_diag_no VARCHAR(64),
    primary_diag_name VARCHAR(128),
    chd_flag_value VARCHAR(8),
    chd_flag_flag INT4 NOT NULL
);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    primary_diag_no,
    primary_diag_name,
    chd_flag_value,
    chd_flag_flag
)
SELECT
    K.encounter_id AS encounter_id,
    K.sys_soid AS sys_soid,
    K.hosp_scope_soid AS hosp_scope_soid,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NO AS VARCHAR) ELSE NULL END) AS primary_diag_no,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NAME AS VARCHAR) ELSE NULL END) AS primary_diag_name,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%冠心病%' OR CAST(DX.DIAGNOSIS_NO AS VARCHAR) LIKE 'I25%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS chd_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX.DIAGNOSIS_NAME AS VARCHAR) LIKE '%冠心病%' OR CAST(DX.DIAGNOSIS_NO AS VARCHAR) LIKE 'I25%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS chd_flag_flag
FROM tmp.tmp_cvd_qctag_inp_chd_main K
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

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    asd_vsd_interv_flag_value VARCHAR(8),
    asd_vsd_interv_flag_flag INT4 NOT NULL,
    avb_flag_value VARCHAR(8),
    avb_flag_flag INT4 NOT NULL,
    cardiac_tamp_flag_value VARCHAR(8),
    cardiac_tamp_flag_flag INT4 NOT NULL,
    chd_success_flag_value VARCHAR(8),
    chd_success_flag_flag INT4 NOT NULL,
    devi_flag_value VARCHAR(8),
    devi_flag_flag INT4 NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL,
    hemolysis_flag_value VARCHAR(8),
    hemolysis_flag_flag INT4 NOT NULL,
    peri_bld_flag_value VARCHAR(8),
    peri_bld_flag_flag INT4 NOT NULL,
    unplan_surg_flag_value VARCHAR(8),
    unplan_surg_flag_flag INT4 NOT NULL,
    vasc_comp_chd_flag_value VARCHAR(8),
    vasc_comp_chd_flag_flag INT4 NOT NULL
);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    asd_vsd_interv_flag_value,
    asd_vsd_interv_flag_flag,
    avb_flag_value,
    avb_flag_flag,
    cardiac_tamp_flag_value,
    cardiac_tamp_flag_flag,
    chd_success_flag_value,
    chd_success_flag_flag,
    devi_flag_value,
    devi_flag_flag,
    disch_death_flag_value,
    disch_death_flag_flag,
    hemolysis_flag_value,
    hemolysis_flag_flag,
    peri_bld_flag_value,
    peri_bld_flag_flag,
    unplan_surg_flag_value,
    unplan_surg_flag_flag,
    vasc_comp_chd_flag_value,
    vasc_comp_chd_flag_flag
)
SELECT
    K.encounter_id AS encounter_id,
    K.sys_soid AS sys_soid,
    K.hosp_scope_soid AS hosp_scope_soid,
    CASE
        WHEN MAX(CASE WHEN (CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%房间隔%' OR CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%室间隔%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS asd_vsd_interv_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%房间隔%' OR CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%室间隔%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS asd_vsd_interv_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%传导阻滞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%房室传导%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS avb_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%传导阻滞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%房室传导%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS avb_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心包%填塞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心包%压塞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心脏压塞%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS cardiac_tamp_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心包%填塞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心包%压塞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%心脏压塞%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS cardiac_tamp_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%封堵%' OR CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%肺动脉瓣球囊扩张%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS chd_success_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%封堵%' OR CAST(CAST(SURG.OPERATION_NAME AS VARCHAR) AS VARCHAR) LIKE '%肺动脉瓣球囊扩张%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS chd_success_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%封堵器%移位%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%封堵器%脱落%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%封堵器%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS devi_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%封堵器%移位%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%封堵器%脱落%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%封堵器%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS devi_flag_flag,
    CASE
        WHEN MAX(CASE WHEN CAST(A.DISCHARGE_TYPE_NAME AS VARCHAR) LIKE '%死亡%' THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS disch_death_flag_value,
    CASE
        WHEN MAX(CASE WHEN CAST(A.DISCHARGE_TYPE_NAME AS VARCHAR) LIKE '%死亡%' THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS disch_death_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%溶血%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS hemolysis_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%溶血%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS hemolysis_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%输血%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%红细胞%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%血浆%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS peri_bld_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%输血%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%红细胞%' OR CAST(COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) AS VARCHAR) LIKE '%血浆%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS peri_bld_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(SURG.unexpected_reoperation_flag AS VARCHAR) = '98175' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非计划%' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非预期%' OR CAST(SURG.unexpected_reoperation_no AS VARCHAR) IN ('98175', '1')) THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS unplan_surg_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(SURG.unexpected_reoperation_flag AS VARCHAR) = '98175' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非计划%' OR CAST(SURG.unexpected_reoperation_name AS VARCHAR) LIKE '%非预期%' OR CAST(SURG.unexpected_reoperation_no AS VARCHAR) IN ('98175', '1')) THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS unplan_surg_flag_flag,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%血管%并发症%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%栓塞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%血栓%') THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS vasc_comp_chd_flag_value,
    CASE
        WHEN MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%血管%并发症%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%栓塞%' OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) LIKE '%血栓%') THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS vasc_comp_chd_flag_flag
FROM tmp.tmp_cvd_qctag_inp_chd_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
    AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src and A.is_del='0'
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
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL
GROUP BY
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_operation_evidence;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_operation_evidence AS
SELECT
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid,
    MAX(CASE WHEN ((CAST(SURG.operation_no AS VARCHAR) LIKE '35.5%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '35.96%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%先天性心脏病%介入%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%房间隔缺损%封堵%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%室间隔缺损%封堵%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%动脉导管未闭%封堵%')) THEN 1 ELSE 0 END) AS has_chd_op,
    MAX(CASE WHEN (((CAST(SURG.operation_name AS VARCHAR) ILIKE '%房间隔缺损%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%室间隔缺损%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '35.52%') AND (CAST(SURG.operation_name AS VARCHAR) ILIKE '%封堵%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%介入%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '35.52%') AND CAST(SURG.operation_name AS VARCHAR) NOT ILIKE '%创面%')) THEN 1 ELSE 0 END) AS has_asd_vsd_op
FROM tmp.tmp_cvd_qctag_inp_chd_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
   AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src
   AND COALESCE(A.IS_DEL, 0) = 0
LEFT JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG
    ON SURG.MAHP_DMTS_ID = A.MAHP_DMTS_ID
   AND SURG.HOSPITAL_SOID = A.HOSPITAL_SOID
GROUP BY K.encounter_id, K.sys_soid, K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_sm_operation_evidence;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_sm_operation_evidence AS
SELECT
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid,
    MAX(CASE WHEN ((COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.5%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.96%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%先天性心脏病%介入%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%房间隔缺损%封堵%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%室间隔缺损%封堵%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%动脉导管未闭%封堵%')) THEN 1 ELSE 0 END) AS has_chd_op,
    MAX(CASE WHEN (((CAST(SM.designedoptname AS VARCHAR) ILIKE '%房间隔缺损%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%室间隔缺损%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.52%') AND (CAST(SM.designedoptname AS VARCHAR) ILIKE '%封堵%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%介入%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.52%') AND CAST(SM.designedoptname AS VARCHAR) NOT ILIKE '%创面%')) THEN 1 ELSE 0 END) AS has_asd_vsd_op
FROM tmp.tmp_cvd_qctag_inp_chd_main K
LEFT JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO SM
    ON CAST(SM.INHOSPITALNO AS VARCHAR) = K.encounter_id
   AND COALESCE(SM.lake_del_flag, 0) = 0 AND COALESCE(SM.archstate, '0') <> '9' AND COALESCE(SM.state, '') NOT IN ('9', '99') AND COALESCE(SM.cancletime, '') = ''
GROUP BY K.encounter_id, K.sys_soid, K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01_old;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01_old AS
SELECT * FROM tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01 AS
SELECT
    O.encounter_id,
    O.sys_soid,
    O.hosp_scope_soid,
    O.primary_diag_no,
    O.primary_diag_name,
    CASE WHEN COALESCE(E.has_chd_op, 0) = 1 OR COALESCE(SM.has_chd_op, 0) = 1 THEN '98175' ELSE '98176' END AS chd_flag_value,
    CASE WHEN COALESCE(E.has_chd_op, 0) = 1 OR COALESCE(SM.has_chd_op, 0) = 1 THEN 1 ELSE 0 END AS chd_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01_old O
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_chd_60_operation_evidence E
    ON E.encounter_id = O.encounter_id AND E.sys_soid = O.sys_soid AND E.hosp_scope_soid = O.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_chd_60_sm_operation_evidence SM
    ON SM.encounter_id = O.encounter_id AND SM.sys_soid = O.sys_soid AND SM.hosp_scope_soid = O.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01_rec
    ON tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01 (encounter_id, sys_soid, hosp_scope_soid);

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01_old;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01_old AS
SELECT * FROM tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01 AS
SELECT
    O.encounter_id,
    O.sys_soid,
    O.hosp_scope_soid,
    CASE WHEN COALESCE(E.has_asd_vsd_op, 0) = 1 OR COALESCE(SM.has_asd_vsd_op, 0) = 1 THEN '98175' ELSE '98176' END AS asd_vsd_interv_flag_value,
    CASE WHEN COALESCE(E.has_asd_vsd_op, 0) = 1 OR COALESCE(SM.has_asd_vsd_op, 0) = 1 THEN 1 ELSE 0 END AS asd_vsd_interv_flag_flag,
    O.avb_flag_value,
    O.avb_flag_flag,
    O.cardiac_tamp_flag_value,
    O.cardiac_tamp_flag_flag,
    O.chd_success_flag_value,
    O.chd_success_flag_flag,
    O.devi_flag_value,
    O.devi_flag_flag,
    O.disch_death_flag_value,
    O.disch_death_flag_flag,
    O.hemolysis_flag_value,
    O.hemolysis_flag_flag,
    O.peri_bld_flag_value,
    O.peri_bld_flag_flag,
    O.unplan_surg_flag_value,
    O.unplan_surg_flag_flag,
    O.vasc_comp_chd_flag_value,
    O.vasc_comp_chd_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01_old O
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_chd_60_operation_evidence E
    ON E.encounter_id = O.encounter_id AND E.sys_soid = O.sys_soid AND E.hosp_scope_soid = O.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_chd_60_sm_operation_evidence SM
    ON SM.encounter_id = O.encounter_id AND SM.sys_soid = O.sys_soid AND SM.hosp_scope_soid = O.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01_rec
    ON tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01 (encounter_id, sys_soid, hosp_scope_soid);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_01;

CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_01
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
    COALESCE(F_EXT.unplan_surg_flag_value, '98176') AS unplan_surg_flag,
    COALESCE(F_DX.chd_flag_value, '98176') AS chd_flag,
    COALESCE(F_EXT.chd_success_flag_value, '98176') AS chd_success_flag,
    COALESCE(F_EXT.asd_vsd_interv_flag_value, '98176') AS asd_vsd_interv_flag,
    COALESCE(F_EXT.peri_bld_flag_value, '98176') AS peri_bld_flag,
    COALESCE(F_EXT.cardiac_tamp_flag_value, '98176') AS cardiac_tamp_flag,
    COALESCE(F_EXT.avb_flag_value, '98176') AS avb_flag,
    COALESCE(F_EXT.devi_flag_value, '98176') AS devi_flag,
    COALESCE(F_EXT.hemolysis_flag_value, '98176') AS hemolysis_flag,
    COALESCE(F_EXT.vasc_comp_chd_flag_value, '98176') AS vasc_comp_chd_flag,
    COALESCE(F_EXT.disch_death_flag_value, '98176') AS disch_death_flag,
    CASE WHEN CAST(A.DISCHARGE_TYPE_NAME AS VARCHAR) LIKE '%死亡%' THEN CAST(COALESCE(A.discharged_at, A.discharged_date) AS TIMESTAMP) ELSE CAST(NULL AS TIMESTAMP) END AS death_at,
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
FROM tmp.tmp_cvd_qctag_inp_chd_main K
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
LEFT JOIN ods_win60.mahp_dmts_icd_operation SURG_P
    ON CAST(SURG_P.mahp_dmts_id AS VARCHAR) = CAST(A.MAHP_DMTS_ID AS VARCHAR)
    AND CAST(SURG_P.hospital_soid AS VARCHAR) = CAST(A.HOSPITAL_SOID AS VARCHAR)
    AND CAST(SURG_P.primary_operation_flag AS VARCHAR) = '98175'
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_chd_60_diagnosis_caliber_01 F_DX
    ON F_DX.encounter_id = K.encounter_id
    AND F_DX.sys_soid = K.sys_soid
    AND F_DX.hosp_scope_soid = K.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_chd_60_extension_flags_caliber_01 F_EXT
    ON F_EXT.encounter_id = K.encounter_id
    AND F_EXT.sys_soid = K.sys_soid
    AND F_EXT.hosp_scope_soid = K.hosp_scope_soid
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL;

CREATE INDEX idx_cvd_qctag_inp_chd_01
    ON tmp.tmp_cvd_qctag_inp_chd_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

DELETE FROM public.cvd_qctag_inp_chd T
USING tmp.tmp_cvd_qctag_inp_chd_01 D
WHERE T.encounter_id = D.encounter_id
    AND T.sys_soid = D.sys_soid
    AND T.hosp_scope_soid = D.hosp_scope_soid;

INSERT INTO public.cvd_qctag_inp_chd (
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
    unplan_surg_flag,
    chd_flag,
    chd_success_flag,
    asd_vsd_interv_flag,
    peri_bld_flag,
    cardiac_tamp_flag,
    avb_flag,
    devi_flag,
    hemolysis_flag,
    vasc_comp_chd_flag,
    disch_death_flag,
    death_at,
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
    D.unplan_surg_flag AS unplan_surg_flag,
    D.chd_flag AS chd_flag,
    D.chd_success_flag AS chd_success_flag,
    D.asd_vsd_interv_flag AS asd_vsd_interv_flag,
    D.peri_bld_flag AS peri_bld_flag,
    D.cardiac_tamp_flag AS cardiac_tamp_flag,
    D.avb_flag AS avb_flag,
    D.devi_flag AS devi_flag,
    D.hemolysis_flag AS hemolysis_flag,
    D.vasc_comp_chd_flag AS vasc_comp_chd_flag,
    D.disch_death_flag AS disch_death_flag,
    D.death_at AS death_at,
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
FROM tmp.tmp_cvd_qctag_inp_chd_01 D;

