CREATE SCHEMA IF NOT EXISTS tmp;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_main (
    encounter_id VARCHAR(64),
    sys_soid VARCHAR(64),
    hosp_scope_soid VARCHAR(64),
    mahp_dmts_id VARCHAR(64),
    hospital_soid_src VARCHAR(64)
);

DROP INDEX IF EXISTS tmp.idx_tmp_cvd_qctag_inp_pci_main;

INSERT INTO tmp.tmp_cvd_qctag_inp_pci_main (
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

CREATE INDEX idx_tmp_cvd_qctag_inp_pci_main
    ON tmp.tmp_cvd_qctag_inp_pci_main (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

ANALYZE tmp.tmp_cvd_qctag_inp_pci_main;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    primary_diag_no VARCHAR(64),
    primary_diag_name VARCHAR(128),
    pci_flag_value VARCHAR(8),
    pci_flag_flag INT4 NOT NULL
);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    primary_diag_no,
    primary_diag_name,
    pci_flag_value,
    pci_flag_flag
)
SELECT
    K.encounter_id AS encounter_id,
    K.sys_soid AS sys_soid,
    K.hosp_scope_soid AS hosp_scope_soid,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NO AS VARCHAR) ELSE NULL END) AS primary_diag_no,
    MAX(CASE WHEN CAST(DX.DIAGNOSIS_TYPE_NO AS VARCHAR) = '1' THEN CAST(DX.DIAGNOSIS_NAME AS VARCHAR) ELSE NULL END) AS primary_diag_name,
    CASE
        WHEN MAX(CASE WHEN CAST(SURG_PCI.OPERATION_NO AS VARCHAR) LIKE '00.66%' OR CAST(SURG_PCI.OPERATION_NO AS VARCHAR) LIKE '36.06%' OR CAST(SURG_PCI.OPERATION_NO AS VARCHAR) LIKE '36.07%' THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS pci_flag_value,
    CASE
        WHEN MAX(CASE WHEN CAST(SURG_PCI.OPERATION_NO AS VARCHAR) LIKE '00.66%' OR CAST(SURG_PCI.OPERATION_NO AS VARCHAR) LIKE '36.06%' OR CAST(SURG_PCI.OPERATION_NO AS VARCHAR) LIKE '36.07%' THEN 1 ELSE 0 END) = 1 THEN 1
        ELSE 0
    END AS pci_flag_flag
FROM tmp.tmp_cvd_qctag_inp_pci_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
    AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src and A.is_del='0'
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX
    ON DX.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND DX.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG_PCI
    ON SURG_PCI.MAHP_DMTS_ID = A.MAHP_DMTS_ID
    AND SURG_PCI.HOSPITAL_SOID = A.HOSPITAL_SOID
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL
GROUP BY
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    angio_success_flag_value VARCHAR(8),
    angio_success_flag_flag INT4 NOT NULL,
    clin_success_flag_value VARCHAR(8),
    clin_success_flag_flag INT4 NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL,
    elect_pci_flag_value VARCHAR(8),
    elect_pci_flag_flag INT4 NOT NULL,
    inp_statin_flag_value VARCHAR(8),
    inp_statin_flag_flag INT4 NOT NULL,
    nste_acs_flag_value VARCHAR(8),
    nste_acs_flag_flag INT4 NOT NULL,
    nste_risk_flag_value VARCHAR(8),
    nste_risk_flag_flag INT4 NOT NULL,
    onset_12h_flag_value VARCHAR(8),
    onset_12h_flag_flag INT4 NOT NULL,
    pci_comp_flag_value VARCHAR(8),
    pci_comp_flag_flag INT4 NOT NULL,
    ppci_12h_flag_value VARCHAR(8),
    ppci_12h_flag_flag INT4 NOT NULL,
    pre_dapt_flag_value VARCHAR(8),
    pre_dapt_flag_flag INT4 NOT NULL,
    stemi_ppci_flag_value VARCHAR(8),
    stemi_ppci_flag_flag INT4 NOT NULL,
    stent_flag_value VARCHAR(8),
    stent_flag_flag INT4 NOT NULL
);

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base AS
SELECT
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid,
    A.MAHP_DMTS_ID AS mahp_dmts_id_num,
    A.HOSPITAL_SOID AS hospital_soid_num,
    A.ENCOUNTER_ID AS encounter_id_num,
    A.ADMITTED_DATE AS admitted_date,
    A.DISCHARGE_TYPE_NAME AS discharge_type_name
FROM tmp.tmp_cvd_qctag_inp_pci_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
   AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src
   AND COALESCE(A.IS_DEL, 0) = 0
WHERE A.MAHP_DMTS_ID IS NOT NULL
  AND A.ENCOUNTER_ID IS NOT NULL;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_ext_base
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base (encounter_id, sys_soid, hosp_scope_soid);

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_ext_base_num
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base (encounter_id_num, hospital_soid_num, mahp_dmts_id_num);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_order_flags;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_order_flags AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%他汀%' THEN 1 ELSE 0 END) AS has_statin,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%GRACE%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%CRUSADE%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%危险分层%' THEN 1 ELSE 0 END) AS has_nste_risk,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%阿司匹林%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%替格瑞洛%' OR COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%氯吡格雷%' THEN 1 ELSE 0 END) AS has_pre_dapt,
    MAX(CASE WHEN COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR)) LIKE '%支架%' THEN 1 ELSE 0 END) AS has_stent_order
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.ENCOUNTER_ID = B.encounter_id_num
   AND OI.HOSPITAL_SOID = B.hospital_soid_num
   AND COALESCE(OI.IS_DEL, 0) = 0
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_order_flags
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_order_flags (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_order_flags;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_surg_flags;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_surg_flags AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CASE WHEN CAST(SURG.OPERATION_NAME AS VARCHAR) LIKE '%经皮冠状动脉%' OR CAST(SURG.OPERATION_NAME AS VARCHAR) LIKE '%冠状动脉造影%' THEN 1 ELSE 0 END) AS has_angio,
    MAX(CASE WHEN CAST(SURG.OPERATION_SCHEDULED_FLAG AS VARCHAR) = '98175' THEN 1 ELSE 0 END) AS has_elect_pci,
    MAX(CASE WHEN (CAST(SURG.OPERATION_NAME AS VARCHAR) LIKE '%经皮冠状动脉%' OR CAST(SURG.OPERATION_NAME AS VARCHAR) LIKE '%PPCI%' OR CAST(SURG.OPERATION_NAME AS VARCHAR) LIKE '%冠状动脉造影%') AND CAST(SURG.OPERATION_START_AT AS TIMESTAMP) <= CAST(B.admitted_date AS TIMESTAMP) + INTERVAL '12 hours' THEN 1 ELSE 0 END) AS has_ppci_12h,
    MAX(CASE WHEN CAST(SURG.OPERATION_NAME AS VARCHAR) LIKE '%经皮冠状动脉%' OR CAST(SURG.OPERATION_NAME AS VARCHAR) LIKE '%PPCI%' THEN 1 ELSE 0 END) AS has_stemi_ppci
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG
    ON SURG.MAHP_DMTS_ID = B.mahp_dmts_id_num
   AND SURG.HOSPITAL_SOID = B.hospital_soid_num
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_surg_flags
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_surg_flags (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_surg_flags;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_dx_flags;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_dx_flags AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CASE WHEN CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I21.4%' OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I25%' THEN 1 ELSE 0 END) AS has_nste_acs,
    MAX(CASE WHEN CAST(DX2.DIAGNOSIS_TYPE_NO AS VARCHAR) = '2' AND CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I25.103%' AND (CAST(DX2.ADMISSION_CONDITION_NAME AS VARCHAR) = '无' OR CAST(DX2.ADMISSION_CONDITION_NO AS VARCHAR) = '4') THEN 1 ELSE 0 END) AS has_pci_comp
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX2
    ON DX2.MAHP_DMTS_ID = B.mahp_dmts_id_num
   AND DX2.HOSPITAL_SOID = B.hospital_soid_num
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_dx_flags
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_dx_flags (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_dx_flags;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_emr_flags;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_emr_flags AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CASE WHEN NULLIF(REGEXP_REPLACE(SUBSTRING(CAST(EMS.inp_emr_section_plain_text AS TEXT) FROM '[0-9]+'), '[^0-9]', '', 'g'), '')::INTEGER IS NOT NULL AND NULLIF(REGEXP_REPLACE(SUBSTRING(CAST(EMS.inp_emr_section_plain_text AS TEXT) FROM '[0-9]+'), '[^0-9]', '', 'g'), '')::INTEGER <= 12 THEN 1 ELSE 0 END) AS has_onset_12h
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.inpatient_emr_set EMR_SET
    ON EMR_SET.encounter_id = B.encounter_id_num
   AND EMR_SET.hospital_soid = B.hospital_soid_num
INNER JOIN ods_win60.inpatient_emr_section EMS
    ON EMS.inp_emr_set_id = EMR_SET.inp_emr_set_id
   AND EMS.hospital_soid = EMR_SET.hospital_soid
   AND COALESCE(EMS.is_del, 0) = 0
   AND CAST(EMS.inp_emr_section_name AS VARCHAR) LIKE '%主诉%'
   AND CAST(EMS.inp_emr_section_plain_text AS TEXT) ~ '加[重剧].*小时'
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_emr_flags
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_emr_flags (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_emr_flags;

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    angio_success_flag_value,
    angio_success_flag_flag,
    clin_success_flag_value,
    clin_success_flag_flag,
    disch_death_flag_value,
    disch_death_flag_flag,
    elect_pci_flag_value,
    elect_pci_flag_flag,
    inp_statin_flag_value,
    inp_statin_flag_flag,
    nste_acs_flag_value,
    nste_acs_flag_flag,
    nste_risk_flag_value,
    nste_risk_flag_flag,
    onset_12h_flag_value,
    onset_12h_flag_flag,
    pci_comp_flag_value,
    pci_comp_flag_flag,
    ppci_12h_flag_value,
    ppci_12h_flag_flag,
    pre_dapt_flag_value,
    pre_dapt_flag_flag,
    stemi_ppci_flag_value,
    stemi_ppci_flag_flag,
    stent_flag_value,
    stent_flag_flag
)
SELECT
    B.encounter_id AS encounter_id,
    B.sys_soid AS sys_soid,
    B.hosp_scope_soid AS hosp_scope_soid,
    CASE WHEN COALESCE(SF.has_angio, 0) = 1 THEN '98175' ELSE '98176' END AS angio_success_flag_value,
    CASE WHEN COALESCE(SF.has_angio, 0) = 1 THEN 1 ELSE 0 END AS angio_success_flag_flag,
    CASE WHEN NOT (CAST(B.discharge_type_name AS VARCHAR) LIKE '%死亡%') THEN '98175' ELSE '98176' END AS clin_success_flag_value,
    CASE WHEN NOT (CAST(B.discharge_type_name AS VARCHAR) LIKE '%死亡%') THEN 1 ELSE 0 END AS clin_success_flag_flag,
    CASE WHEN CAST(B.discharge_type_name AS VARCHAR) LIKE '%死亡%' THEN '98175' ELSE '98176' END AS disch_death_flag_value,
    CASE WHEN CAST(B.discharge_type_name AS VARCHAR) LIKE '%死亡%' THEN 1 ELSE 0 END AS disch_death_flag_flag,
    CASE WHEN COALESCE(SF.has_elect_pci, 0) = 1 THEN '98175' ELSE '98176' END AS elect_pci_flag_value,
    CASE WHEN COALESCE(SF.has_elect_pci, 0) = 1 THEN 1 ELSE 0 END AS elect_pci_flag_flag,
    CASE WHEN COALESCE(ORD.has_statin, 0) = 1 THEN '98175' ELSE '98176' END AS inp_statin_flag_value,
    CASE WHEN COALESCE(ORD.has_statin, 0) = 1 THEN 1 ELSE 0 END AS inp_statin_flag_flag,
    CASE WHEN COALESCE(DF.has_nste_acs, 0) = 1 THEN '98175' ELSE '98176' END AS nste_acs_flag_value,
    CASE WHEN COALESCE(DF.has_nste_acs, 0) = 1 THEN 1 ELSE 0 END AS nste_acs_flag_flag,
    CASE WHEN COALESCE(ORD.has_nste_risk, 0) = 1 THEN '98175' ELSE '98176' END AS nste_risk_flag_value,
    CASE WHEN COALESCE(ORD.has_nste_risk, 0) = 1 THEN 1 ELSE 0 END AS nste_risk_flag_flag,
    CASE WHEN COALESCE(EF.has_onset_12h, 0) = 1 THEN '98175' ELSE '98176' END AS onset_12h_flag_value,
    CASE WHEN COALESCE(EF.has_onset_12h, 0) = 1 THEN 1 ELSE 0 END AS onset_12h_flag_flag,
    CASE WHEN COALESCE(DF.has_pci_comp, 0) = 1 THEN '98175' ELSE '98176' END AS pci_comp_flag_value,
    CASE WHEN COALESCE(DF.has_pci_comp, 0) = 1 THEN 1 ELSE 0 END AS pci_comp_flag_flag,
    CASE WHEN COALESCE(SF.has_ppci_12h, 0) = 1 THEN '98175' ELSE '98176' END AS ppci_12h_flag_value,
    CASE WHEN COALESCE(SF.has_ppci_12h, 0) = 1 THEN 1 ELSE 0 END AS ppci_12h_flag_flag,
    CASE WHEN COALESCE(ORD.has_pre_dapt, 0) = 1 THEN '98175' ELSE '98176' END AS pre_dapt_flag_value,
    CASE WHEN COALESCE(ORD.has_pre_dapt, 0) = 1 THEN 1 ELSE 0 END AS pre_dapt_flag_flag,
    CASE WHEN COALESCE(SF.has_stemi_ppci, 0) = 1 THEN '98175' ELSE '98176' END AS stemi_ppci_flag_value,
    CASE WHEN COALESCE(SF.has_stemi_ppci, 0) = 1 THEN 1 ELSE 0 END AS stemi_ppci_flag_flag,
    CASE WHEN COALESCE(ORD.has_stent_order, 0) = 1 THEN '98175' ELSE '98176' END AS stent_flag_value,
    CASE WHEN COALESCE(ORD.has_stent_order, 0) = 1 THEN 1 ELSE 0 END AS stent_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_order_flags ORD
    ON ORD.encounter_id = B.encounter_id AND ORD.sys_soid = B.sys_soid AND ORD.hosp_scope_soid = B.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_surg_flags SF
    ON SF.encounter_id = B.encounter_id AND SF.sys_soid = B.sys_soid AND SF.hosp_scope_soid = B.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_dx_flags DF
    ON DF.encounter_id = B.encounter_id AND DF.sys_soid = B.sys_soid AND DF.hosp_scope_soid = B.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_emr_flags EF
    ON EF.encounter_id = B.encounter_id AND EF.sys_soid = B.sys_soid AND EF.hosp_scope_soid = B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01 (
    encounter_id VARCHAR(64) NOT NULL,
    sys_soid VARCHAR(64) NOT NULL,
    hosp_scope_soid VARCHAR(64) NOT NULL,
    onset_at TIMESTAMP,
    device_at TIMESTAMP,
    stent_implant_cnt NUMERIC(9,2)
);

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_diag;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_diag AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CAST(DP_ONSET.onset_date AS TIMESTAMP)) AS onset_at
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.diagnosis_principal DP_ONSET
    ON CAST(DP_ONSET.diagnosis_encounter_id AS VARCHAR) = B.encounter_id
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_onset_diag
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_diag (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_diag;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_emr;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_emr AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MAX(CASE
        WHEN NULLIF(REGEXP_REPLACE(SUBSTRING(CAST(EMS_PCI.inp_emr_section_plain_text AS TEXT) FROM '[0-9]+'), '[^0-9]', '', 'g'), '')::INTEGER IS NOT NULL
        THEN CAST(B.admitted_date AS TIMESTAMP) - (NULLIF(REGEXP_REPLACE(SUBSTRING(CAST(EMS_PCI.inp_emr_section_plain_text AS TEXT) FROM '[0-9]+'), '[^0-9]', '', 'g'), '')::INTEGER || ' hours')::INTERVAL
        ELSE CAST(NULL AS TIMESTAMP)
    END) AS onset_at
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.inpatient_emr_set EMR_SET_PCI
    ON EMR_SET_PCI.encounter_id = B.encounter_id_num
   AND EMR_SET_PCI.hospital_soid = B.hospital_soid_num
INNER JOIN ods_win60.inpatient_emr_section EMS_PCI
    ON EMS_PCI.inp_emr_set_id = EMR_SET_PCI.inp_emr_set_id
   AND EMS_PCI.hospital_soid = EMR_SET_PCI.hospital_soid
   AND COALESCE(EMS_PCI.is_del, 0) = 0
   AND CAST(EMS_PCI.inp_emr_section_name AS VARCHAR) LIKE '%主诉%'
   AND CAST(EMS_PCI.inp_emr_section_plain_text AS TEXT) ~ '加[重剧].*小时'
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_onset_emr
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_emr (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_emr;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_device;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_device AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    MIN(CAST(COALESCE(PCI_OP.operation_start_at, PCI_OP.operation_performed_at) AS TIMESTAMP)) AS device_at
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.mahp_dmts_icd_operation PCI_OP
    ON PCI_OP.mahp_dmts_id = B.mahp_dmts_id_num
   AND PCI_OP.hospital_soid = B.hospital_soid_num
   AND (CAST(PCI_OP.operation_no AS VARCHAR) LIKE '00.66%' OR CAST(PCI_OP.operation_no AS VARCHAR) LIKE '36.06%' OR CAST(PCI_OP.operation_no AS VARCHAR) LIKE '36.07%' OR CAST(PCI_OP.operation_name AS VARCHAR) LIKE '%经皮冠状动脉%' OR CAST(PCI_OP.operation_name AS VARCHAR) LIKE '%PCI%')
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_device
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_device (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_device;

INSERT INTO tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01 (
    encounter_id,
    sys_soid,
    hosp_scope_soid,
    onset_at,
    device_at,
    stent_implant_cnt
)
SELECT
    B.encounter_id AS encounter_id,
    B.sys_soid AS sys_soid,
    B.hosp_scope_soid AS hosp_scope_soid,
    COALESCE(OD.onset_at, OE.onset_at) AS onset_at,
    DEV.device_at AS device_at,
    CAST(0 AS NUMERIC) AS stent_implant_cnt
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_diag OD
    ON OD.encounter_id = B.encounter_id AND OD.sys_soid = B.sys_soid AND OD.hosp_scope_soid = B.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_onset_emr OE
    ON OE.encounter_id = B.encounter_id AND OE.sys_soid = B.sys_soid AND OE.hosp_scope_soid = B.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_device DEV
    ON DEV.encounter_id = B.encounter_id AND DEV.sys_soid = B.sys_soid AND DEV.hosp_scope_soid = B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_operation_evidence;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_operation_evidence AS
SELECT
    K.encounter_id,
    K.sys_soid,
    K.hosp_scope_soid,
    MAX(CASE WHEN CAST(SURG.operation_no AS VARCHAR) LIKE '00.66%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '36.06%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '36.07%' THEN 1 ELSE 0 END) AS has_pci,
    MAX(CASE WHEN ((CAST(SURG.operation_no AS VARCHAR) LIKE '00.66%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '36.06%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '36.07%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%经皮冠状动脉介入%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%经皮冠状动脉%支架%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%冠状动脉支架%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%冠状动脉球囊%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%PCI%')) AND (
        CAST(SURG.operation_scheduled_flag AS VARCHAR) = '957571'
        OR CAST(SURG.operation_scheduled_no AS VARCHAR) = '1'
        OR CAST(SURG.operation_scheduled_name AS VARCHAR) = '是'
    ) THEN 1 ELSE 0 END) AS has_elect_pci,
    MAX(CASE WHEN ((CAST(SURG.operation_no AS VARCHAR) LIKE '36.06%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '36.07%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%支架%')) THEN 1 ELSE 0 END) AS has_stent_op,
    MAX(CASE WHEN (CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I21.4%'
                OR CAST(DX2.DIAGNOSIS_NO AS VARCHAR) LIKE 'I20.0%'
                OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) ILIKE '%非ST段抬高%'
                OR CAST(DX2.DIAGNOSIS_NAME AS VARCHAR) ILIKE '%不稳定型心绞痛%') THEN 1 ELSE 0 END) AS has_nste_acs
FROM tmp.tmp_cvd_qctag_inp_pci_main K
INNER JOIN ods_win60.MAHP_DMTS_MAIN A
    ON CAST(A.MAHP_DMTS_ID AS VARCHAR) = K.mahp_dmts_id
   AND CAST(A.HOSPITAL_SOID AS VARCHAR) = K.hospital_soid_src
   AND COALESCE(A.IS_DEL, 0) = 0
LEFT JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG
    ON SURG.MAHP_DMTS_ID = A.MAHP_DMTS_ID
   AND SURG.HOSPITAL_SOID = A.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS DX2
    ON DX2.MAHP_DMTS_ID = A.MAHP_DMTS_ID
   AND DX2.HOSPITAL_SOID = A.HOSPITAL_SOID
GROUP BY K.encounter_id, K.sys_soid, K.hosp_scope_soid;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_stent_count_evidence;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_stent_count_evidence AS
SELECT
    B.encounter_id,
    B.sys_soid,
    B.hosp_scope_soid,
    SUM(COALESCE(NULLIF(OI.prescribed_qty, 0), 1))::numeric AS stent_implant_cnt
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_ext_base B
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.ENCOUNTER_ID = B.encounter_id_num
   AND OI.HOSPITAL_SOID = B.hospital_soid_num
   AND COALESCE(OI.IS_DEL, 0) = 0
   AND COALESCE(CAST(OI.CS_NAME AS VARCHAR), CAST(OI.GOODS_NAME AS VARCHAR), '') ILIKE '%支架%'
GROUP BY B.encounter_id, B.sys_soid, B.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_stent_count_evidence
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_stent_count_evidence (encounter_id, sys_soid, hosp_scope_soid);

ANALYZE tmp.tmp_hdw_cvd_qctag_inp_pci_60_stent_count_evidence;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01_old;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01_old AS
SELECT * FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01 AS
SELECT
    O.encounter_id,
    O.sys_soid,
    O.hosp_scope_soid,
    O.primary_diag_no,
    O.primary_diag_name,
    CASE WHEN COALESCE(E.has_pci, 0) = 1 THEN '98175' ELSE '98176' END AS pci_flag_value,
    CASE WHEN COALESCE(E.has_pci, 0) = 1 THEN 1 ELSE 0 END AS pci_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01_old O
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_operation_evidence E
    ON E.encounter_id = O.encounter_id AND E.sys_soid = O.sys_soid AND E.hosp_scope_soid = O.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01_rec
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01 (encounter_id, sys_soid, hosp_scope_soid);

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01_old;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01_old AS
SELECT * FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01 AS
SELECT
    O.encounter_id,
    O.sys_soid,
    O.hosp_scope_soid,
    O.angio_success_flag_value,
    O.angio_success_flag_flag,
    O.clin_success_flag_value,
    O.clin_success_flag_flag,
    O.disch_death_flag_value,
    O.disch_death_flag_flag,
    CASE WHEN COALESCE(E.has_elect_pci, 0) = 1 THEN '98175' ELSE '98176' END AS elect_pci_flag_value,
    CASE WHEN COALESCE(E.has_elect_pci, 0) = 1 THEN 1 ELSE 0 END AS elect_pci_flag_flag,
    O.inp_statin_flag_value,
    O.inp_statin_flag_flag,
    CASE WHEN COALESCE(E.has_pci, 0) = 1 AND COALESCE(E.has_nste_acs, 0) = 1 THEN '98175' ELSE '98176' END AS nste_acs_flag_value,
    CASE WHEN COALESCE(E.has_pci, 0) = 1 AND COALESCE(E.has_nste_acs, 0) = 1 THEN 1 ELSE 0 END AS nste_acs_flag_flag,
    O.nste_risk_flag_value,
    O.nste_risk_flag_flag,
    O.onset_12h_flag_value,
    O.onset_12h_flag_flag,
    O.pci_comp_flag_value,
    O.pci_comp_flag_flag,
    O.ppci_12h_flag_value,
    O.ppci_12h_flag_flag,
    O.pre_dapt_flag_value,
    O.pre_dapt_flag_flag,
    O.stemi_ppci_flag_value,
    O.stemi_ppci_flag_flag,
    CASE WHEN COALESCE(SC.stent_implant_cnt, 0) > 0 OR COALESCE(E.has_stent_op, 0) = 1 THEN '98175' ELSE '98176' END AS stent_flag_value,
    CASE WHEN COALESCE(SC.stent_implant_cnt, 0) > 0 OR COALESCE(E.has_stent_op, 0) = 1 THEN 1 ELSE 0 END AS stent_flag_flag
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01_old O
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_operation_evidence E
    ON E.encounter_id = O.encounter_id AND E.sys_soid = O.sys_soid AND E.hosp_scope_soid = O.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_stent_count_evidence SC
    ON SC.encounter_id = O.encounter_id AND SC.sys_soid = O.sys_soid AND SC.hosp_scope_soid = O.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01_rec
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01 (encounter_id, sys_soid, hosp_scope_soid);

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01_old;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01_old AS
SELECT * FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01;

DROP TABLE IF EXISTS tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01;

CREATE TABLE tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01 AS
SELECT
    O.encounter_id,
    O.sys_soid,
    O.hosp_scope_soid,
    O.onset_at,
    O.device_at,
    COALESCE(SC.stent_implant_cnt, 0)::numeric AS stent_implant_cnt
FROM tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01_old O
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_stent_count_evidence SC
    ON SC.encounter_id = O.encounter_id AND SC.sys_soid = O.sys_soid AND SC.hosp_scope_soid = O.hosp_scope_soid;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01_rec
    ON tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01 (encounter_id, sys_soid, hosp_scope_soid);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_01;

CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_01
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
    CAST(F_PCI.onset_at AS TIMESTAMP) AS onset_at,
    CAST(F_PCI.device_at AS TIMESTAMP) AS device_at,
    COALESCE(F_DX.pci_flag_value, '98176') AS pci_flag,
    COALESCE(F_EXT.stemi_ppci_flag_value, '98176') AS stemi_ppci_flag,
    CASE
        WHEN CAST(F_PCI.device_at AS TIMESTAMP) IS NOT NULL AND CAST(A.ADMITTED_DATE AS TIMESTAMP) IS NOT NULL
        THEN CAST(EXTRACT(EPOCH FROM (CAST(F_PCI.device_at AS TIMESTAMP) - CAST(A.ADMITTED_DATE AS TIMESTAMP))) / 60.0 AS NUMERIC)
        ELSE CAST(NULL AS NUMERIC)
    END AS pci_dtd_min,
    COALESCE(F_EXT.nste_acs_flag_value, '98176') AS nste_acs_flag,
    COALESCE(F_EXT.angio_success_flag_value, '98176') AS angio_success_flag,
    COALESCE(F_EXT.clin_success_flag_value, '98176') AS clin_success_flag,
    COALESCE(F_EXT.pci_comp_flag_value, '98176') AS pci_comp_flag,
    COALESCE(F_EXT.pre_dapt_flag_value, '98176') AS pre_dapt_flag,
    COALESCE(F_EXT.inp_statin_flag_value, '98176') AS inp_statin_flag,
    COALESCE(F_EXT.elect_pci_flag_value, '98176') AS elect_pci_flag,
    COALESCE(F_EXT.onset_12h_flag_value, '98176') AS onset_12h_flag,
    COALESCE(F_EXT.ppci_12h_flag_value, '98176') AS ppci_12h_flag,
    COALESCE(F_EXT.nste_risk_flag_value, '98176') AS nste_risk_flag,
    COALESCE(F_EXT.stent_flag_value, '98176') AS stent_flag,
    CAST(COALESCE(F_PCI.stent_implant_cnt, 0) AS NUMERIC) AS stent_implant_cnt,
    COALESCE(F_EXT.disch_death_flag_value, '98176') AS disch_death_flag,
    CASE WHEN CAST(A.DISCHARGE_TYPE_NAME AS VARCHAR) LIKE '%死亡%' THEN CAST(COALESCE(A.discharged_at, A.discharged_date) AS TIMESTAMP) ELSE CAST(NULL AS TIMESTAMP) END AS death_at,
    '1' AS current_status,
    CAST(ORG.id AS VARCHAR) AS hospital_area_id,
    CAST(ORG.code AS VARCHAR) AS hospital_area_no,
    CAST(ORG.id AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(ORG.hospital_district_id, ORG.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid,
    CAST(COALESCE(A.IS_DEL, 0) AS SMALLINT) AS is_del,
    COALESCE(CAST(A.CREATED_AT AS TIMESTAMP), NOW()) AS created_at,
    COALESCE(CAST(A.MODIFIED_AT AS TIMESTAMP), NOW()) AS modified_at,
    CAST(A.LAKE_MODIFIED_AT AS TIMESTAMP) AS lake_modified_at,
    NOW() AS local_table_created_at
FROM tmp.tmp_cvd_qctag_inp_pci_main K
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
    ON SURG_P.mahp_dmts_id = A.MAHP_DMTS_ID
    AND SURG_P.hospital_soid = A.HOSPITAL_SOID
    AND CAST(SURG_P.primary_operation_flag AS VARCHAR) = '98175'
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_diagnosis_caliber_01 F_DX
    ON F_DX.encounter_id = K.encounter_id
    AND F_DX.sys_soid = K.sys_soid
    AND F_DX.hosp_scope_soid = K.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_extension_flags_caliber_01 F_EXT
    ON F_EXT.encounter_id = K.encounter_id
    AND F_EXT.sys_soid = K.sys_soid
    AND F_EXT.hosp_scope_soid = K.hosp_scope_soid
LEFT JOIN tmp.tmp_hdw_cvd_qctag_inp_pci_60_pci_metrics_caliber_01 F_PCI
    ON F_PCI.encounter_id = K.encounter_id
    AND F_PCI.sys_soid = K.sys_soid
    AND F_PCI.hosp_scope_soid = K.hosp_scope_soid
WHERE A.MAHP_DMTS_ID IS NOT NULL AND A.ENCOUNTER_ID IS NOT NULL;

CREATE INDEX idx_cvd_qctag_inp_pci_01
    ON tmp.tmp_cvd_qctag_inp_pci_01 (
        encounter_id,
        sys_soid,
        hosp_scope_soid
    );

DELETE FROM public.cvd_qctag_inp_pci T
USING tmp.tmp_cvd_qctag_inp_pci_01 D
WHERE T.encounter_id = D.encounter_id
    AND T.sys_soid = D.sys_soid
    AND T.hosp_scope_soid = D.hosp_scope_soid;

INSERT INTO public.cvd_qctag_inp_pci (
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
    onset_at,
    device_at,
    pci_flag,
    stemi_ppci_flag,
    pci_dtd_min,
    nste_acs_flag,
    angio_success_flag,
    clin_success_flag,
    pci_comp_flag,
    pre_dapt_flag,
    inp_statin_flag,
    elect_pci_flag,
    onset_12h_flag,
    ppci_12h_flag,
    nste_risk_flag,
    stent_flag,
    stent_implant_cnt,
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
    D.onset_at AS onset_at,
    D.device_at AS device_at,
    D.pci_flag AS pci_flag,
    D.stemi_ppci_flag AS stemi_ppci_flag,
    D.pci_dtd_min AS pci_dtd_min,
    D.nste_acs_flag AS nste_acs_flag,
    D.angio_success_flag AS angio_success_flag,
    D.clin_success_flag AS clin_success_flag,
    D.pci_comp_flag AS pci_comp_flag,
    D.pre_dapt_flag AS pre_dapt_flag,
    D.inp_statin_flag AS inp_statin_flag,
    D.elect_pci_flag AS elect_pci_flag,
    D.onset_12h_flag AS onset_12h_flag,
    D.ppci_12h_flag AS ppci_12h_flag,
    D.nste_risk_flag AS nste_risk_flag,
    D.stent_flag AS stent_flag,
    D.stent_implant_cnt AS stent_implant_cnt,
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
FROM tmp.tmp_cvd_qctag_inp_pci_01 D;

