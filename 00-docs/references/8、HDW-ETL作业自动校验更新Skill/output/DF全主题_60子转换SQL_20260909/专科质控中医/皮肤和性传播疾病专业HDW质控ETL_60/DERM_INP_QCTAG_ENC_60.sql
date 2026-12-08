
-- ============================================================
-- 00_main：主临时表，捕获增量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_main;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_derm_inp_qctag_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), CAST(ie.source_hospital_area_id AS VARCHAR)) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
LEFT JOIN ods_win60.inpatient_bill ib
    ON ie.encounter_id = ib.encounter_id
LEFT JOIN ods_win60.inpat_transfer tr
    ON ie.encounter_id = tr.encounter_id
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ib.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR tr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_main_key
ON tmp.tmp_derm_inp_qctag_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

-- ============================================================
-- 01_base：患者基础信息 + 通用出院指标
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_01_base;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_01_base
(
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
    DEPT_NO VARCHAR(64),
    DEPT_NAME VARCHAR(128),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    DEATH_FLAG INT,
    DEATH_AT TIMESTAMP,
    IRREV_DISCH_FLAG INT,
    INP_DAY_COUNT NUMERIC,
    CURRENT_STATUS VARCHAR(64),
    MAHP_UPLOAD_AT TIMESTAMP,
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

INSERT INTO tmp.tmp_derm_inp_qctag_enc_01_base
(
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
    DEATH_FLAG,
    DEATH_AT,
    IRREV_DISCH_FLAG,
    INP_DAY_COUNT,
    CURRENT_STATUS,
    MAHP_UPLOAD_AT,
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
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    CAST(encounter_type_vs.value_no AS VARCHAR) AS ENCOUNTER_TYPE_NO,
    CAST(encounter_type_vs.value_desc AS VARCHAR) AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    CAST(ie.full_name AS VARCHAR) AS FULL_NAME,
    ie.birth_date AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    CAST(gender_vs.value_no AS VARCHAR) AS GENDER_NO,
    CAST(gender_vs.value_desc AS VARCHAR) AS GENDER_NAME,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    CAST(ie.current_dept_no AS VARCHAR) AS DEPT_NO,
    CAST(ie.current_dept_name AS VARCHAR) AS DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE WHEN ie.discharge_outcome_code = 5 THEN 1 ELSE 0 END AS DEATH_FLAG,
    CASE WHEN ie.discharge_outcome_code = 5 THEN ie.discharged_at END AS DEATH_AT,
    CASE WHEN ie.discharge_outcome_code = 4 THEN 1 ELSE 0 END AS IRREV_DISCH_FLAG,
    CASE
        WHEN ie.first_admitted_to_ward_at IS NOT NULL
            AND ie.discharged_from_hospital_at IS NOT NULL
        THEN CAST(ie.discharged_from_hospital_at::date - ie.first_admitted_to_ward_at::date + 1 AS NUMERIC)
        ELSE NULL
    END AS INP_DAY_COUNT,
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
    ie.medical_record_archived_at AS MAHP_UPLOAD_AT,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    ie.lake_modified_at AS CREATED_AT,
    COALESCE(ie.modified_at, ie.lake_modified_at) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_derm_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_01_key
ON tmp.tmp_derm_inp_qctag_enc_01_base
(
    ENCOUNTER_ID
);

-- ============================================================
-- 02_diag：病种诊断标签（狼疮/银屑病/梅毒）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_02_diag;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID VARCHAR(64),
    DERM_LE_FLAG INT,
    DERM_SLE_FLAG INT,
    DERM_DLE_FLAG INT,
    DERM_PSOR_FLAG INT,
    DERM_SYPH_L_FLAG INT
);

INSERT INTO tmp.tmp_derm_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID,
    DERM_LE_FLAG,
    DERM_SLE_FLAG,
    DERM_DLE_FLAG,
    DERM_PSOR_FLAG,
    DERM_SYPH_L_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN CAST(dx.diagnosis_no AS VARCHAR) LIKE 'L93%'
            OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M32%'
            OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%红斑狼疮%'
            OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%狼疮%'
        THEN 1 ELSE 0
    END) AS DERM_LE_FLAG,
    MAX(CASE
        WHEN CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M32%'
            OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%系统性红斑狼疮%'
        THEN 1 ELSE 0
    END) AS DERM_SLE_FLAG,
    MAX(CASE
        WHEN CAST(dx.diagnosis_no AS VARCHAR) LIKE 'L93.0%'
            OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%盘状红斑狼疮%'
        THEN 1 ELSE 0
    END) AS DERM_DLE_FLAG,
    MAX(CASE
        WHEN CAST(dx.diagnosis_no AS VARCHAR) LIKE 'L40%'
            OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%银屑病%'
            OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%牛皮癣%'
        THEN 1 ELSE 0
    END) AS DERM_PSOR_FLAG,
    MAX(CASE
        WHEN CAST(dx.diagnosis_no AS VARCHAR) LIKE 'A50%'
            OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'A51%'
            OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'A52%'
            OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'A53%'
            OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%梅毒%'
        THEN 1 ELSE 0
    END) AS DERM_SYPH_L_FLAG
FROM tmp.tmp_derm_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_02_key
ON tmp.tmp_derm_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID
);

-- ============================================================
-- 03_order：药物/治疗标签 + 首次医嘱时间 + 8小时医嘱判定
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_03_order;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_03_order
(
    ENCOUNTER_ID VARCHAR(64),
    LE_ISA_COUNT INT,
    LE_BIO_FLAG INT,
    LE_GCS_FLAG INT,
    PSOR_BIO_FLAG INT,
    PSOR_TRAD_FLAG INT,
    PSOR_UV_FLAG INT,
    SYPH_BPG_FLAG INT,
    ORDER_FIRST_AT TIMESTAMP,
    ORDER_8H_FLAG INT
);

INSERT INTO tmp.tmp_derm_inp_qctag_enc_03_order
(
    ENCOUNTER_ID,
    LE_ISA_COUNT,
    LE_BIO_FLAG,
    LE_GCS_FLAG,
    PSOR_BIO_FLAG,
    PSOR_TRAD_FLAG,
    PSOR_UV_FLAG,
    SYPH_BPG_FLAG,
    ORDER_FIRST_AT,
    ORDER_8H_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    (
        MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%他克莫司%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%环孢素%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%吗替麦考酚酯%'
            OR COALESCE(oi.order_item_content, '') LIKE '%霉酚酸酯%'
            OR COALESCE(oi.order_item_content, '') LIKE '%霉酚酸钠%'
            THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%甲氨蝶呤%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%硫唑嘌呤%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%来氟米特%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%雷公藤%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%沙利度胺%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%环磷酰胺%' THEN 1 ELSE 0 END)
    ) AS LE_ISA_COUNT,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%贝利尤单抗%'
            OR COALESCE(oi.order_item_content, '') LIKE '%泰它西普%'
            OR COALESCE(oi.order_item_content, '') LIKE '%阿尼鲁单抗%'
            OR COALESCE(oi.order_item_content, '') LIKE '%利妥昔单抗%'
        THEN 1 ELSE 0
    END) AS LE_BIO_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%泼尼松%'
            OR COALESCE(oi.order_item_content, '') LIKE '%甲泼尼龙%'
            OR COALESCE(oi.order_item_content, '') LIKE '%地塞米松%'
            OR COALESCE(oi.order_item_content, '') LIKE '%倍他米松%'
            OR COALESCE(oi.order_item_content, '') LIKE '%氢化可的松%'
            OR COALESCE(oi.order_item_content, '') LIKE '%泼尼松龙%'
        THEN 1 ELSE 0
    END) AS LE_GCS_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%司库奇尤%'
            OR COALESCE(oi.order_item_content, '') LIKE '%依奇珠%'
            OR COALESCE(oi.order_item_content, '') LIKE '%阿达木%'
            OR COALESCE(oi.order_item_content, '') LIKE '%英夫利西%'
            OR COALESCE(oi.order_item_content, '') LIKE '%乌司奴%'
            OR COALESCE(oi.order_item_content, '') LIKE '%古塞奇尤%'
            OR COALESCE(oi.order_item_content, '') LIKE '%培塞利珠%'
            OR COALESCE(oi.order_item_content, '') LIKE '%替瑞奇珠%'
            OR COALESCE(oi.order_item_content, '') LIKE '%依那西普%'
            OR COALESCE(oi.order_item_content, '') LIKE '%戈利木%'
        THEN 1 ELSE 0
    END) AS PSOR_BIO_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%甲氨蝶呤%'
            OR COALESCE(oi.order_item_content, '') LIKE '%环孢素%'
            OR COALESCE(oi.order_item_content, '') LIKE '%阿维A%'
            OR COALESCE(oi.order_item_content, '') LIKE '%阿维a%'
            OR COALESCE(oi.order_item_content, '') LIKE '%阿普米司特%'
            OR COALESCE(oi.order_item_content, '') LIKE '%柳氮磺吡啶%'
        THEN 1 ELSE 0
    END) AS PSOR_TRAD_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%光疗%'
            OR COALESCE(oi.order_item_content, '') LIKE '%NB-UVB%'
            OR COALESCE(oi.order_item_content, '') LIKE '%窄谱%'
            OR COALESCE(oi.order_item_content, '') LIKE '%中波紫外线%'
            OR COALESCE(oi.order_item_content, '') LIKE '%准分子%'
            OR COALESCE(oi.order_item_content, '') LIKE '%PUVA%'
            OR COALESCE(oi.order_item_content, '') LIKE '%紫外线%'
        THEN 1 ELSE 0
    END) AS PSOR_UV_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%苄星青霉素%'
            OR COALESCE(oi.order_item_content, '') LIKE '%长效青霉素%'
            OR COALESCE(oi.order_item_content, '') LIKE '%普鲁卡因青霉素%'
        THEN 1 ELSE 0
    END) AS SYPH_BPG_FLAG,
    MIN(oi.created_at) AS ORDER_FIRST_AT,
    MAX(CASE
        WHEN oi.created_at IS NOT NULL
            AND ie.first_admitted_to_ward_at IS NOT NULL
            AND oi.created_at <= ie.first_admitted_to_ward_at + INTERVAL '8 hours'
        THEN 1 ELSE 0
    END) AS ORDER_8H_FLAG
FROM tmp.tmp_derm_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_03_key
ON tmp.tmp_derm_inp_qctag_enc_03_order
(
    ENCOUNTER_ID
);

-- ============================================================
-- 04_emr：病历文本标签（医疗纠纷）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_04_emr;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID VARCHAR(64),
    MED_DISPUTE_FLAG INT
);

INSERT INTO tmp.tmp_derm_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID,
    MED_DISPUTE_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%医疗纠纷%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%医患纠纷%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%医疗争议%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%医疗诉讼%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%纠纷投诉%'
        THEN 1 ELSE 0
    END) AS MED_DISPUTE_FLAG
FROM tmp.tmp_derm_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_04_key
ON tmp.tmp_derm_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID
);

-- ============================================================
-- 05_cost：住院费用（总费用 + 高额费用判定）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_05_cost;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_05_cost
(
    ENCOUNTER_ID VARCHAR(64),
    TOTAL_COST NUMERIC,
    HIGH_ABN_COST_FLAG INT
);

INSERT INTO tmp.tmp_derm_inp_qctag_enc_05_cost
(
    ENCOUNTER_ID,
    TOTAL_COST,
    HIGH_ABN_COST_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    SUM(COALESCE(ib.aggregate_amount, 0)) AS TOTAL_COST,
    CASE
        WHEN SUM(COALESCE(ib.aggregate_amount, 0)) >= 100000
        THEN 1 ELSE 0
    END AS HIGH_ABN_COST_FLAG
FROM tmp.tmp_derm_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inpatient_bill ib
    ON ie.encounter_id = ib.encounter_id
    AND COALESCE(ib.is_del, 0) = 0
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_05_key
ON tmp.tmp_derm_inp_qctag_enc_05_cost
(
    ENCOUNTER_ID
);

-- ============================================================
-- 06_trans：转科（首次转科时间 + 48小时转科判定）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_06_trans;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_06_trans
(
    ENCOUNTER_ID VARCHAR(64),
    FIRST_TRANS_AT TIMESTAMP,
    TRANS_48H_FLAG INT
);

INSERT INTO tmp.tmp_derm_inp_qctag_enc_06_trans
(
    ENCOUNTER_ID,
    FIRST_TRANS_AT,
    TRANS_48H_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MIN(tr.inpat_transfer_at) AS FIRST_TRANS_AT,
    MAX(CASE
        WHEN tr.inpat_transfer_at IS NOT NULL
            AND ie.first_admitted_to_ward_at IS NOT NULL
            AND tr.inpat_transfer_at <= ie.first_admitted_to_ward_at + INTERVAL '48 hours'
        THEN 1 ELSE 0
    END) AS TRANS_48H_FLAG
FROM tmp.tmp_derm_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inpat_transfer tr
    ON ie.encounter_id = tr.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_06_key
ON tmp.tmp_derm_inp_qctag_enc_06_trans
(
    ENCOUNTER_ID
);

-- ============================================================
-- 99_final：最终汇总，组装所有标签（列序与DB实际DDL严格对齐，54列）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_inp_qctag_enc_99_final;
CREATE TABLE tmp.tmp_derm_inp_qctag_enc_99_final
(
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
    DEPT_NO VARCHAR(64),
    DEPT_NAME VARCHAR(128),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    FIRST_EXAM_THER_AT TIMESTAMP,
    FIRST_TRANS_AT TIMESTAMP,
    MAHP_UPLOAD_AT TIMESTAMP,
    TOTAL_COST NUMERIC,
    INP_48H_TRANS_FLAG VARCHAR(8),
    INP_8H_ORD_FLAG VARCHAR(8),
    HIGH_ABN_COST_PAT_FLAG VARCHAR(8),
    DEATH_FLAG VARCHAR(8),
    DEATH_AT TIMESTAMP,
    IRREV_DISCH_FLAG VARCHAR(8),
    MED_DISPUTE_FLAG VARCHAR(8),
    INP_DAY_COUNT NUMERIC,
    DERM_DEPT_FLAG VARCHAR(8),
    DERM_LE_FLAG VARCHAR(8),
    DERM_SLE_FLAG VARCHAR(8),
    DERM_DLE_FLAG VARCHAR(8),
    DERM_LE_ISA2_FLAG VARCHAR(8),
    DERM_LE_BIO_FLAG VARCHAR(8),
    DERM_PSOR_FLAG VARCHAR(8),
    DERM_PSOR_BIO_FLAG VARCHAR(8),
    DERM_PSOR_TRAD_FLAG VARCHAR(8),
    DERM_PSOR_UV_FLAG VARCHAR(8),
    DERM_SYPH_L_FLAG VARCHAR(8),
    DERM_SYPH_L_BPG_FLAG VARCHAR(8),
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

INSERT INTO tmp.tmp_derm_inp_qctag_enc_99_final
(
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
    DERM_DEPT_FLAG,
    DERM_LE_FLAG,
    DERM_SLE_FLAG,
    DERM_DLE_FLAG,
    DERM_LE_ISA2_FLAG,
    DERM_LE_BIO_FLAG,
    DERM_PSOR_FLAG,
    DERM_PSOR_BIO_FLAG,
    DERM_PSOR_TRAD_FLAG,
    DERM_PSOR_UV_FLAG,
    DERM_SYPH_L_FLAG,
    DERM_SYPH_L_BPG_FLAG,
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
    o.ORDER_FIRST_AT AS FIRST_EXAM_THER_AT,
    t.FIRST_TRANS_AT,
    b.MAHP_UPLOAD_AT,
    c.TOTAL_COST,
    CASE WHEN COALESCE(t.TRANS_48H_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS INP_48H_TRANS_FLAG,
    CASE WHEN COALESCE(o.ORDER_8H_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS INP_8H_ORD_FLAG,
    CASE WHEN COALESCE(c.HIGH_ABN_COST_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS HIGH_ABN_COST_PAT_FLAG,
    CASE WHEN COALESCE(b.DEATH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    b.DEATH_AT,
    CASE WHEN COALESCE(b.IRREV_DISCH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS IRREV_DISCH_FLAG,
    CASE WHEN COALESCE(e.MED_DISPUTE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS MED_DISPUTE_FLAG,
    b.INP_DAY_COUNT,
    CASE WHEN COALESCE(b.DEPT_NAME, '') LIKE '%皮肤%' THEN '98175' ELSE '98176' END AS DERM_DEPT_FLAG,
    CASE WHEN COALESCE(d.DERM_LE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_LE_FLAG,
    CASE WHEN COALESCE(d.DERM_SLE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SLE_FLAG,
    CASE WHEN COALESCE(d.DERM_DLE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_DLE_FLAG,
    CASE
        WHEN COALESCE(d.DERM_LE_FLAG, 0) = 1 AND COALESCE(o.LE_ISA_COUNT, 0) >= 2
        THEN '98175' ELSE '98176'
    END AS DERM_LE_ISA2_FLAG,
    CASE
        WHEN COALESCE(d.DERM_LE_FLAG, 0) = 1 AND COALESCE(o.LE_BIO_FLAG, 0) = 1
        THEN '98175' ELSE '98176'
    END AS DERM_LE_BIO_FLAG,
    CASE WHEN COALESCE(d.DERM_PSOR_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_FLAG,
    CASE
        WHEN COALESCE(d.DERM_PSOR_FLAG, 0) = 1 AND COALESCE(o.PSOR_BIO_FLAG, 0) = 1
        THEN '98175' ELSE '98176'
    END AS DERM_PSOR_BIO_FLAG,
    CASE
        WHEN COALESCE(d.DERM_PSOR_FLAG, 0) = 1 AND COALESCE(o.PSOR_TRAD_FLAG, 0) = 1
        THEN '98175' ELSE '98176'
    END AS DERM_PSOR_TRAD_FLAG,
    CASE
        WHEN COALESCE(d.DERM_PSOR_FLAG, 0) = 1 AND COALESCE(o.PSOR_UV_FLAG, 0) = 1
        THEN '98175' ELSE '98176'
    END AS DERM_PSOR_UV_FLAG,
    CASE WHEN COALESCE(d.DERM_SYPH_L_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SYPH_L_FLAG,
    CASE
        WHEN COALESCE(d.DERM_SYPH_L_FLAG, 0) = 1 AND COALESCE(o.SYPH_BPG_FLAG, 0) = 1
        THEN '98175' ELSE '98176'
    END AS DERM_SYPH_L_BPG_FLAG,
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
FROM tmp.tmp_derm_inp_qctag_enc_main m
INNER JOIN tmp.tmp_derm_inp_qctag_enc_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_inp_qctag_enc_02_diag d
    ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_inp_qctag_enc_03_order o
    ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_inp_qctag_enc_04_emr e
    ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_inp_qctag_enc_05_cost c
    ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_inp_qctag_enc_06_trans t
    ON m.ENCOUNTER_ID = t.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_inp_qctag_enc_99_key
ON tmp.tmp_derm_inp_qctag_enc_99_final
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

-- ============================================================
-- UPSERT：先删除再插入
-- ============================================================
DELETE FROM public.derm_inp_qctag_enc t
USING tmp.tmp_derm_inp_qctag_enc_main m
WHERE
    t.encounter_id = m.ENCOUNTER_ID
    AND t.hosp_scope_soid = m.HOSP_SCOPE_SOID
    AND t.sys_soid = m.SYS_SOID
;

INSERT INTO public.derm_inp_qctag_enc
(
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
    dept_id,
    dept_no,
    dept_name,
    admit_at,
    discharge_at,
    first_exam_ther_at,
    first_trans_at,
    mahp_upload_at,
    total_cost,
    inp_48h_trans_flag,
    inp_8h_ord_flag,
    high_abn_cost_pat_flag,
    death_flag,
    death_at,
    irrev_disch_flag,
    med_dispute_flag,
    inp_day_count,
    derm_dept_flag,
    derm_le_flag,
    derm_sle_flag,
    derm_dle_flag,
    derm_le_isa2_flag,
    derm_le_bio_flag,
    derm_psor_flag,
    derm_psor_bio_flag,
    derm_psor_trad_flag,
    derm_psor_uv_flag,
    derm_syph_l_flag,
    derm_syph_l_bpg_flag,
    current_status,
    hospital_area_id,
    hospital_area_no,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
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
    f.DERM_DEPT_FLAG,
    f.DERM_LE_FLAG,
    f.DERM_SLE_FLAG,
    f.DERM_DLE_FLAG,
    f.DERM_LE_ISA2_FLAG,
    f.DERM_LE_BIO_FLAG,
    f.DERM_PSOR_FLAG,
    f.DERM_PSOR_BIO_FLAG,
    f.DERM_PSOR_TRAD_FLAG,
    f.DERM_PSOR_UV_FLAG,
    f.DERM_SYPH_L_FLAG,
    f.DERM_SYPH_L_BPG_FLAG,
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
FROM tmp.tmp_derm_inp_qctag_enc_99_final f
;
