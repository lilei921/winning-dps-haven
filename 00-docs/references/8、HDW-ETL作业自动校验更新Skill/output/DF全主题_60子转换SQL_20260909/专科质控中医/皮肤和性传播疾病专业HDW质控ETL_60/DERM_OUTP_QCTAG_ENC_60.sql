
-- ============================================================
-- 00_main：主临时表，增量 key 捕获
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_outp_qctag_enc_main;

CREATE TABLE tmp.tmp_derm_outp_qctag_enc_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_derm_outp_qctag_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), CAST(COALESCE(oe.hospital_area_id, 1) AS VARCHAR)) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN ods_win60.person p
    ON oe.person_id = p.person_id
LEFT JOIN ods_win60.clinical_order_item co
    ON oe.encounter_id = co.encounter_id
WHERE
    (
        oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR p.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), CAST(COALESCE(oe.hospital_area_id, 1) AS VARCHAR)) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN ods_win60.diagnosis_encounter de
    ON oe.encounter_id = de.encounter_id
LEFT JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
LEFT JOIN ods_win60.outpatient_record orc
    ON oe.encounter_id = orc.encounter_id
WHERE
    (
        oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR orc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), CAST(COALESCE(oe.hospital_area_id, 1) AS VARCHAR)) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN ods_wn_sm.th_busi_operation_info so
    ON CAST(oe.encounter_id AS VARCHAR) = so.visitid
WHERE
    (
        oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR so.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

CREATE INDEX idx_tmp_derm_outp_qctag_enc_main_key
ON tmp.tmp_derm_outp_qctag_enc_main
(
    ENCOUNTER_ID
);

-- ============================================================
-- 01_base：门诊就诊基础信息
-- 字段对齐 public.DERM_OUTP_QCTAG_ENC 基础业务列
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_outp_qctag_enc_01_base;

CREATE TABLE tmp.tmp_derm_outp_qctag_enc_01_base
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
    RECORD_AT TIMESTAMP,
    VISIT_AT TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(128),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    CURRENT_STATUS VARCHAR(64),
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

INSERT INTO tmp.tmp_derm_outp_qctag_enc_01_base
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
    RECORD_AT,
    VISIT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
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
    m.ENCOUNTER_ID,
    CAST(oe.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    CAST(encounter_type_vs.value_no AS VARCHAR) AS ENCOUNTER_TYPE_NO,
    CAST(encounter_type_vs.value_desc AS VARCHAR) AS ENCOUNTER_TYPE_NAME,
    CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
    CAST(p.full_name AS VARCHAR) AS FULL_NAME,
    CAST(p.birth_date AS DATE) AS BIRTH_DATE,
    CAST(p.gender_code AS VARCHAR) AS GENDER_CODE,
    CAST(gender_vs.value_no AS VARCHAR) AS GENDER_NO,
    CAST(gender_vs.value_desc AS VARCHAR) AS GENDER_NAME,
    oe.created_at AS RECORD_AT,
    oe.visited_at AS VISIT_AT,
    CAST(oe.enc_dept_id AS VARCHAR) AS DEPT_ID,
    CAST(oe.enc_dept_no AS VARCHAR) AS DEPT_NO,
    CAST(oe.enc_dept_name AS VARCHAR) AS DEPT_NAME,
    CAST(oe.visited_doctor_id AS VARCHAR) AS DOCTOR_ID,
    CAST(oe.visited_doctor_no AS VARCHAR) AS DOCTOR_NO,
    CAST(oe.visited_doctor_name AS VARCHAR) AS DOCTOR_NAME,
    CAST(oe.encounter_status_des AS VARCHAR) AS CURRENT_STATUS,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(oe.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    oe.lake_modified_at AS CREATED_AT,
    COALESCE(oe.modified_at, oe.lake_modified_at) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(oe.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_derm_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ENCOUNTER_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN ods_win60.person p
    ON oe.person_id = p.person_id
LEFT JOIN public.value_set gender_vs
    ON CAST(p.gender_code AS VARCHAR) = gender_vs.value_id
;

CREATE INDEX idx_tmp_derm_outp_qctag_enc_01_key
ON tmp.tmp_derm_outp_qctag_enc_01_base
(
    ENCOUNTER_ID
);

-- ============================================================
-- 02_diag：门诊诊断标签（主诊断 diagnosis_pri_sec_code = 98451）
-- 目标表 flag: DERM_DEPT_FLAG, DERM_LE_FLAG, DERM_SLE_FLAG, DERM_DLE_FLAG,
--   DERM_CLE_FLAG, DERM_LE_UNSPEC_FLAG, DERM_PSOR_FLAG,
--   DERM_PSOR_PLAQ_MS_FLAG, DERM_PSOR_ERYTH_FLAG, DERM_PSOR_ARTH_FLAG,
--   DERM_PSOR_PUST_FLAG, DERM_SYPH12L_FLAG, DERM_AD_FLAG,
--   DERM_AD_MILD_FLAG, DERM_AD_MS_FLAG, DERM_AD_COMORBID_FLAG
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_outp_qctag_enc_02_diag;

CREATE TABLE tmp.tmp_derm_outp_qctag_enc_02_diag
(
    ENCOUNTER_ID VARCHAR(64),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(256),
    STD_DX_FLAG INT,
    DERM_DEPT_FLAG INT,
    DERM_LE_FLAG INT,
    DERM_SLE_FLAG INT,
    DERM_DLE_FLAG INT,
    DERM_CLE_FLAG INT,
    DERM_LE_UNSPEC_FLAG INT,
    DERM_PSOR_FLAG INT,
    DERM_PSOR_PLAQ_MS_FLAG INT,
    DERM_PSOR_ERYTH_FLAG INT,
    DERM_PSOR_ARTH_FLAG INT,
    DERM_PSOR_PUST_FLAG INT,
    DERM_SYPH12L_FLAG INT,
    DERM_AD_FLAG INT,
    DERM_AD_MILD_FLAG INT,
    DERM_AD_MS_FLAG INT,
    DERM_AD_COMORBID_FLAG INT
);

INSERT INTO tmp.tmp_derm_outp_qctag_enc_02_diag
(
    ENCOUNTER_ID,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    STD_DX_FLAG,
    DERM_DEPT_FLAG,
    DERM_LE_FLAG,
    DERM_SLE_FLAG,
    DERM_DLE_FLAG,
    DERM_CLE_FLAG,
    DERM_LE_UNSPEC_FLAG,
    DERM_PSOR_FLAG,
    DERM_PSOR_PLAQ_MS_FLAG,
    DERM_PSOR_ERYTH_FLAG,
    DERM_PSOR_ARTH_FLAG,
    DERM_PSOR_PUST_FLAG,
    DERM_SYPH12L_FLAG,
    DERM_AD_FLAG,
    DERM_AD_MILD_FLAG,
    DERM_AD_MS_FLAG,
    DERM_AD_COMORBID_FLAG
)
SELECT
    b.ENCOUNTER_ID,
    MAX(CAST(dp.diagnosis_no AS VARCHAR)) AS PRIMARY_DIAG_NO,
    MAX(CAST(dp.diagnosis_desc AS VARCHAR)) AS PRIMARY_DIAG_NAME,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL AND dp.diagnosis_desc IS NOT NULL
        THEN 1 ELSE 0
    END) AS STD_DX_FLAG,
    MAX(CASE
        WHEN CAST(b.DEPT_NAME AS VARCHAR) LIKE '%皮肤%'
        THEN 1 ELSE 0
    END) AS DERM_DEPT_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L93%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'M32%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%红斑狼疮%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%狼疮%'
            )
        THEN 1 ELSE 0
    END) AS DERM_LE_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'M32%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%系统性红斑狼疮%'
            )
        THEN 1 ELSE 0
    END) AS DERM_SLE_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L93.0%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%盘状红斑狼疮%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%盘状狼疮%'
            )
        THEN 1 ELSE 0
    END) AS DERM_DLE_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L93.2%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%亚急性皮肤红斑狼疮%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%皮肤型红斑狼疮%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%SCLE%'
            )
        THEN 1 ELSE 0
    END) AS DERM_CLE_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L93%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'M32%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%红斑狼疮%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%狼疮%'
            )
            AND NOT (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'M32%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L93.0%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L93.2%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%系统性红斑狼疮%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%盘状%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%亚急性皮肤红斑狼疮%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%皮肤型红斑狼疮%'
            )
        THEN 1 ELSE 0
    END) AS DERM_LE_UNSPEC_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L40%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%银屑病%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%牛皮癣%'
            )
        THEN 1 ELSE 0
    END) AS DERM_PSOR_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L40.0%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%斑块状银屑病%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%寻常型银屑病%'
            )
        THEN 1 ELSE 0
    END) AS DERM_PSOR_PLAQ_MS_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L40.8%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%红皮病型银屑病%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%红皮病%'
            )
        THEN 1 ELSE 0
    END) AS DERM_PSOR_ERYTH_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L40.5%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%关节病型银屑病%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%银屑病关节炎%'
            )
        THEN 1 ELSE 0
    END) AS DERM_PSOR_ARTH_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L40.1%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%脓疱型银屑病%'
            )
        THEN 1 ELSE 0
    END) AS DERM_PSOR_PUST_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'A50%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'A51%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'A52%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'A53%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%梅毒%'
            )
        THEN 1 ELSE 0
    END) AS DERM_SYPH12L_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L20%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%异位性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%婴儿湿疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性湿疹%'
            )
        THEN 1 ELSE 0
    END) AS DERM_AD_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L20%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%异位性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%婴儿湿疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性湿疹%'
            )
            AND (
                CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%轻度%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%轻中度%'
            )
        THEN 1 ELSE 0
    END) AS DERM_AD_MILD_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L20%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%异位性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%婴儿湿疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性湿疹%'
            )
            AND (
                CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%中重度%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%中度%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%重度%'
            )
        THEN 1 ELSE 0
    END) AS DERM_AD_MS_FLAG,
    MAX(CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L20%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%异位性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%婴儿湿疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%特应性湿疹%'
            )
            AND (
                CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%过敏性鼻炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%哮喘%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%荨麻疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%食物过敏%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%过敏性结膜炎%'
            )
        THEN 1 ELSE 0
    END) AS DERM_AD_COMORBID_FLAG
FROM tmp.tmp_derm_outp_qctag_enc_01_base b
LEFT JOIN ods_win60.diagnosis_encounter de
    ON b.ENCOUNTER_ID = CAST(de.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
    AND dp.diagnosis_pri_sec_code = 98451
GROUP BY
    b.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_outp_qctag_enc_02_key
ON tmp.tmp_derm_outp_qctag_enc_02_diag
(
    ENCOUNTER_ID
);

-- ============================================================
-- 03_order：门诊医嘱标签（检查类 + 药物类）
-- 目标表 flag: DERM_OPER_FLAG, DERM_SCOPY_FLAG, DERM_RCM_FLAG,
--   DERM_HISTOPATH_FLAG, DERM_LE_GCS_FLAG, DERM_LE_ISA2_FLAG,
--   DERM_LE_BIO_FLAG, DERM_LE_HCQ_FLAG, DERM_LE_THAL_FLAG,
--   DERM_PSOR_BIO_FLAG, DERM_PSOR_TRAD_FLAG, DERM_PSOR_UV_FLAG,
--   DERM_SYPH12L_BPG_FLAG, DERM_SYPH12L_CTRX_FLAG, DERM_SYPH12L_DOXY_FLAG,
--   DERM_AD_ISA_JAK_LAB_FLAG, DERM_AD_MS_LAB_FLAG, DERM_AD_MS_BIO_FLAG,
--   DERM_AD_MS_ISA_FLAG, DERM_AD_MS_GCS_FLAG, DERM_AD_MS_JAK_FLAG
-- ISA2 中间列: 免疫抑制剂逐药 MAX 标志(ISA_TAC/CSA/MMF/MTX/AZA/LEF/TWH/THAL/CTX)
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_outp_qctag_enc_03_order;

CREATE TABLE tmp.tmp_derm_outp_qctag_enc_03_order
(
    ENCOUNTER_ID VARCHAR(64),
    OUTP_MED_FLAG INT,
    DERM_OPER_FLAG INT,
    DERM_SCOPY_FLAG INT,
    DERM_RCM_FLAG INT,
    DERM_HISTOPATH_FLAG INT,
    DERM_LE_GCS_FLAG INT,
    DERM_LE_ISA2_FLAG INT,
    DERM_LE_BIO_FLAG INT,
    DERM_LE_HCQ_FLAG INT,
    DERM_LE_THAL_FLAG INT,
    DERM_PSOR_BIO_FLAG INT,
    DERM_PSOR_TRAD_FLAG INT,
    DERM_PSOR_UV_FLAG INT,
    DERM_SYPH12L_BPG_FLAG INT,
    DERM_SYPH12L_CTRX_FLAG INT,
    DERM_SYPH12L_DOXY_FLAG INT,
    DERM_AD_ISA_JAK_LAB_FLAG INT,
    DERM_AD_MS_LAB_FLAG INT,
    DERM_AD_MS_BIO_FLAG INT,
    DERM_AD_MS_ISA_FLAG INT,
    DERM_AD_MS_GCS_FLAG INT,
    DERM_AD_MS_JAK_FLAG INT,
    ISA_TAC INT,
    ISA_CSA INT,
    ISA_MMF INT,
    ISA_MTX INT,
    ISA_AZA INT,
    ISA_LEF INT,
    ISA_TWH INT,
    ISA_THAL INT,
    ISA_CTX INT
);

INSERT INTO tmp.tmp_derm_outp_qctag_enc_03_order
(
    ENCOUNTER_ID,
    OUTP_MED_FLAG,
    DERM_OPER_FLAG,
    DERM_SCOPY_FLAG,
    DERM_RCM_FLAG,
    DERM_HISTOPATH_FLAG,
    DERM_LE_GCS_FLAG,
    DERM_LE_ISA2_FLAG,
    DERM_LE_BIO_FLAG,
    DERM_LE_HCQ_FLAG,
    DERM_LE_THAL_FLAG,
    DERM_PSOR_BIO_FLAG,
    DERM_PSOR_TRAD_FLAG,
    DERM_PSOR_UV_FLAG,
    DERM_SYPH12L_BPG_FLAG,
    DERM_SYPH12L_CTRX_FLAG,
    DERM_SYPH12L_DOXY_FLAG,
    DERM_AD_ISA_JAK_LAB_FLAG,
    DERM_AD_MS_LAB_FLAG,
    DERM_AD_MS_BIO_FLAG,
    DERM_AD_MS_ISA_FLAG,
    DERM_AD_MS_GCS_FLAG,
    DERM_AD_MS_JAK_FLAG,
    ISA_TAC,
    ISA_CSA,
    ISA_MMF,
    ISA_MTX,
    ISA_AZA,
    ISA_LEF,
    ISA_TWH,
    ISA_THAL,
    ISA_CTX
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN co.cli_order_item_content IS NOT NULL
            AND TRIM(co.cli_order_item_content) <> ''
        THEN 1 ELSE 0
    END) AS OUTP_MED_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%手术%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%切除%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%手术%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%切除%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%皮肤镜%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%激光%'
        ) THEN 1 ELSE 0
    END) AS DERM_OPER_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%皮肤镜%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%皮镜%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%dermoscopy%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%皮肤镜%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%皮镜%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%dermoscopy%'
        ) THEN 1 ELSE 0
    END) AS DERM_SCOPY_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%共聚焦%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%反射式共聚焦%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%皮肤CT%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%RCM%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%共聚焦%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%反射式共聚焦%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%皮肤CT%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%RCM%'
        ) THEN 1 ELSE 0
    END) AS DERM_RCM_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%病理%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%组织病理%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%活检%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%病理%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%组织病理%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%活检%'
        ) THEN 1 ELSE 0
    END) AS DERM_HISTOPATH_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%泼尼松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%泼尼松龙%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%甲泼尼龙%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%地塞米松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%氢化可的松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%倍他米松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%曲安奈德%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%可的松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%泼尼松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%泼尼松龙%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%甲泼尼龙%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%地塞米松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%氢化可的松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%倍他米松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%曲安奈德%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%可的松%'
        ) THEN 1 ELSE 0
    END) AS DERM_LE_GCS_FLAG,
    -- DERM_LE_ISA2_FLAG 由 99_final 基于 ISA_* 中间列求和判定(>=2 种免疫抑制剂)
    0 AS DERM_LE_ISA2_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%贝利尤单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%泰它西普%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%阿尼鲁单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%利妥昔单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%贝利尤单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%泰它西普%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%阿尼鲁单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%利妥昔单抗%'
        ) THEN 1 ELSE 0
    END) AS DERM_LE_BIO_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%羟氯喹%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%羟氯喹%'
        ) THEN 1 ELSE 0
    END) AS DERM_LE_HCQ_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%沙利度胺%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%沙利度胺%'
        ) THEN 1 ELSE 0
    END) AS DERM_LE_THAL_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%阿达木单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%依那西普%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%英夫利西单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%乌司奴单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%司库奇尤单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%依奇珠单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%古塞奇尤单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%瑞莎珠单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%培塞利珠单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%比美吉珠单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%依瑞奈单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%阿达木单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%依那西普%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%英夫利西单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%乌司奴单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%司库奇尤单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%依奇珠单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%古塞奇尤单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%瑞莎珠单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%培塞利珠单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%比美吉珠单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%依瑞奈单抗%'
        ) THEN 1 ELSE 0
    END) AS DERM_PSOR_BIO_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%甲氨蝶呤%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%环孢素%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%阿维A%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%阿维a%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%阿普米司特%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%柳氮磺吡啶%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%甲氨蝶呤%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%环孢素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%阿维A%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%阿维a%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%阿普米司特%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%柳氮磺吡啶%'
        ) THEN 1 ELSE 0
    END) AS DERM_PSOR_TRAD_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%光疗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%NB-UVB%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%窄谱%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%中波紫外线%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%准分子%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%PUVA%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%紫外线%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%光疗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%NB-UVB%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%窄谱%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%中波紫外线%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%准分子%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%PUVA%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%紫外线%'
        ) THEN 1 ELSE 0
    END) AS DERM_PSOR_UV_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%苄星青霉素%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%长效青霉素%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%普鲁卡因青霉素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%苄星青霉素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%长效青霉素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%普鲁卡因青霉素%'
        ) THEN 1 ELSE 0
    END) AS DERM_SYPH12L_BPG_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%头孢曲松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%头孢曲松%'
        ) THEN 1 ELSE 0
    END) AS DERM_SYPH12L_CTRX_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%多西环素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%多西环素%'
        ) THEN 1 ELSE 0
    END) AS DERM_SYPH12L_DOXY_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%乌帕替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%巴瑞替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%阿布昔替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%利特昔替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%环孢素%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%甲氨蝶呤%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%硫唑嘌呤%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%吗替麦考酚酯%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%他克莫司%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%总IgE%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%特异性IgE%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%TARC%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%白细胞介素4%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%白细胞介素13%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%嗜酸性粒细胞%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%乌帕替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%巴瑞替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%阿布昔替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%利特昔替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%环孢素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%甲氨蝶呤%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%硫唑嘌呤%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%吗替麦考酚酯%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%他克莫司%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%总IgE%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%特异性IgE%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%TARC%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%白细胞介素4%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%白细胞介素13%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%嗜酸性粒细胞%'
        ) THEN 1 ELSE 0
    END) AS DERM_AD_ISA_JAK_LAB_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%总IgE%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%特异性IgE%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%TARC%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%LDH%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%嗜酸性粒细胞%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%总IgE%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%特异性IgE%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%TARC%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%LDH%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%嗜酸性粒细胞%'
        ) THEN 1 ELSE 0
    END) AS DERM_AD_MS_LAB_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%度普利尤单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%曲罗芦单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%奈莫利珠单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%来瑞组单抗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%lebrikizumab%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%度普利尤单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%曲罗芦单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%奈莫利珠单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%来瑞组单抗%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%lebrikizumab%'
        ) THEN 1 ELSE 0
    END) AS DERM_AD_MS_BIO_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%环孢素%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%甲氨蝶呤%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%硫唑嘌呤%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%吗替麦考酚酯%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%他克莫司%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%环孢素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%甲氨蝶呤%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%硫唑嘌呤%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%吗替麦考酚酯%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%他克莫司%'
        ) THEN 1 ELSE 0
    END) AS DERM_AD_MS_ISA_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%泼尼松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%泼尼松龙%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%甲泼尼龙%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%地塞米松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%氢化可的松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%倍他米松%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%曲安奈德%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%可的松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%泼尼松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%泼尼松龙%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%甲泼尼龙%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%地塞米松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%氢化可的松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%倍他米松%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%曲安奈德%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%可的松%'
        ) THEN 1 ELSE 0
    END) AS DERM_AD_MS_GCS_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%乌帕替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%巴瑞替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%阿布昔替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%利特昔替尼%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%迪高替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%乌帕替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%巴瑞替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%阿布昔替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%利特昔替尼%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%迪高替尼%'
        ) THEN 1 ELSE 0
    END) AS DERM_AD_MS_JAK_FLAG,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%他克莫司%' THEN 1 ELSE 0 END) AS ISA_TAC,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%环孢素%' THEN 1 ELSE 0 END) AS ISA_CSA,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%吗替麦考酚酯%' OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%霉酚酸酯%' THEN 1 ELSE 0 END) AS ISA_MMF,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%甲氨蝶呤%' THEN 1 ELSE 0 END) AS ISA_MTX,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%硫唑嘌呤%' THEN 1 ELSE 0 END) AS ISA_AZA,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%来氟米特%' THEN 1 ELSE 0 END) AS ISA_LEF,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%雷公藤%' THEN 1 ELSE 0 END) AS ISA_TWH,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%沙利度胺%' THEN 1 ELSE 0 END) AS ISA_THAL,
    MAX(CASE WHEN CAST(co.cli_order_item_content AS VARCHAR) LIKE '%环磷酰胺%' THEN 1 ELSE 0 END) AS ISA_CTX
FROM tmp.tmp_derm_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ENCOUNTER_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.clinical_order_item co
    ON oe.encounter_id = co.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_outp_qctag_enc_03_key
ON tmp.tmp_derm_outp_qctag_enc_03_order
(
    ENCOUNTER_ID
);

-- ============================================================
-- 04_emr：门诊病历标签（EMR_RECORD_FLAG）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_outp_qctag_enc_04_emr;

CREATE TABLE tmp.tmp_derm_outp_qctag_enc_04_emr
(
    ENCOUNTER_ID VARCHAR(64),
    EMR_RECORD_FLAG INT
);

INSERT INTO tmp.tmp_derm_outp_qctag_enc_04_emr
(
    ENCOUNTER_ID,
    EMR_RECORD_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN orc.encounter_id IS NOT NULL
        THEN 1 ELSE 0
    END) AS EMR_RECORD_FLAG
FROM tmp.tmp_derm_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ENCOUNTER_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.outpatient_record orc
    ON oe.encounter_id = orc.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_outp_qctag_enc_04_emr_key
ON tmp.tmp_derm_outp_qctag_enc_04_emr
(
    ENCOUNTER_ID
);

-- ============================================================
-- 05_surg：门诊手术标签（DERM_OPER_FLAG 补充来源）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_outp_qctag_enc_05_surg;

CREATE TABLE tmp.tmp_derm_outp_qctag_enc_05_surg
(
    ENCOUNTER_ID VARCHAR(64),
    DERM_OPER_FLAG INT
);

INSERT INTO tmp.tmp_derm_outp_qctag_enc_05_surg
(
    ENCOUNTER_ID,
    DERM_OPER_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN so.regoptid IS NOT NULL
            AND (
                CAST(so.designedoptname AS VARCHAR) LIKE '%皮肤%'
                OR CAST(so.designedoptname AS VARCHAR) LIKE '%皮损%'
                OR CAST(so.designedoptname AS VARCHAR) LIKE '%切除%'
                OR CAST(so.designedoptname AS VARCHAR) LIKE '%激光%'
                OR CAST(so.designedoptname AS VARCHAR) LIKE '%冷冻%'
                OR CAST(so.designedoptname AS VARCHAR) LIKE '%电灼%'
                OR CAST(so.designedoptname AS VARCHAR) LIKE '%刮除%'
                OR CAST(so.designedoptname AS VARCHAR) LIKE '%活检%'
            )
        THEN 1 ELSE 0
    END) AS DERM_OPER_FLAG
FROM tmp.tmp_derm_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ENCOUNTER_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN ods_wn_sm.th_busi_operation_info so
    ON CAST(oe.encounter_id AS VARCHAR) = so.visitid
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_outp_qctag_enc_05_key
ON tmp.tmp_derm_outp_qctag_enc_05_surg
(
    ENCOUNTER_ID
);

-- ============================================================
-- 99_final：最终汇总，字段严格对齐 public.DERM_OUTP_QCTAG_ENC
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_derm_outp_qctag_enc_99_final;

CREATE TABLE tmp.tmp_derm_outp_qctag_enc_99_final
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
    RECORD_AT TIMESTAMP,
    VISIT_AT TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(128),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    EMR_RECORD_FLAG VARCHAR(8),
    STD_DX_FLAG VARCHAR(8),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(256),
    OUTP_MED_FLAG VARCHAR(8),
    DERM_DEPT_FLAG VARCHAR(8),
    DERM_OPER_FLAG VARCHAR(8),
    DERM_SCOPY_FLAG VARCHAR(8),
    DERM_RCM_FLAG VARCHAR(8),
    DERM_HISTOPATH_FLAG VARCHAR(8),
    DERM_LE_FLAG VARCHAR(8),
    DERM_SLE_FLAG VARCHAR(8),
    DERM_DLE_FLAG VARCHAR(8),
    DERM_CLE_FLAG VARCHAR(8),
    DERM_LE_UNSPEC_FLAG VARCHAR(8),
    DERM_LE_GCS_FLAG VARCHAR(8),
    DERM_LE_ISA2_FLAG VARCHAR(8),
    DERM_LE_BIO_FLAG VARCHAR(8),
    DERM_LE_HCQ_FLAG VARCHAR(8),
    DERM_LE_THAL_FLAG VARCHAR(8),
    DERM_PSOR_FLAG VARCHAR(8),
    DERM_PSOR_PLAQ_MS_FLAG VARCHAR(8),
    DERM_PSOR_ERYTH_FLAG VARCHAR(8),
    DERM_PSOR_ARTH_FLAG VARCHAR(8),
    DERM_PSOR_PUST_FLAG VARCHAR(8),
    DERM_PSOR_BIO_FLAG VARCHAR(8),
    DERM_PSOR_TRAD_FLAG VARCHAR(8),
    DERM_PSOR_UV_FLAG VARCHAR(8),
    DERM_SYPH12L_FLAG VARCHAR(8),
    DERM_SYPH12L_BPG_FLAG VARCHAR(8),
    DERM_SYPH12L_CTRX_FLAG VARCHAR(8),
    DERM_SYPH12L_DOXY_FLAG VARCHAR(8),
    DERM_AD_FLAG VARCHAR(8),
    DERM_AD_MILD_FLAG VARCHAR(8),
    DERM_AD_MS_FLAG VARCHAR(8),
    DERM_AD_COMORBID_FLAG VARCHAR(8),
    DERM_AD_ISA_JAK_LAB_FLAG VARCHAR(8),
    DERM_AD_MS_LAB_FLAG VARCHAR(8),
    DERM_AD_MS_BIO_FLAG VARCHAR(8),
    DERM_AD_MS_ISA_FLAG VARCHAR(8),
    DERM_AD_MS_GCS_FLAG VARCHAR(8),
    DERM_AD_MS_JAK_FLAG VARCHAR(8),
    CURRENT_STATUS VARCHAR(64),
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

INSERT INTO tmp.tmp_derm_outp_qctag_enc_99_final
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
    RECORD_AT,
    VISIT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    EMR_RECORD_FLAG,
    STD_DX_FLAG,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    OUTP_MED_FLAG,
    DERM_DEPT_FLAG,
    DERM_OPER_FLAG,
    DERM_SCOPY_FLAG,
    DERM_RCM_FLAG,
    DERM_HISTOPATH_FLAG,
    DERM_LE_FLAG,
    DERM_SLE_FLAG,
    DERM_DLE_FLAG,
    DERM_CLE_FLAG,
    DERM_LE_UNSPEC_FLAG,
    DERM_LE_GCS_FLAG,
    DERM_LE_ISA2_FLAG,
    DERM_LE_BIO_FLAG,
    DERM_LE_HCQ_FLAG,
    DERM_LE_THAL_FLAG,
    DERM_PSOR_FLAG,
    DERM_PSOR_PLAQ_MS_FLAG,
    DERM_PSOR_ERYTH_FLAG,
    DERM_PSOR_ARTH_FLAG,
    DERM_PSOR_PUST_FLAG,
    DERM_PSOR_BIO_FLAG,
    DERM_PSOR_TRAD_FLAG,
    DERM_PSOR_UV_FLAG,
    DERM_SYPH12L_FLAG,
    DERM_SYPH12L_BPG_FLAG,
    DERM_SYPH12L_CTRX_FLAG,
    DERM_SYPH12L_DOXY_FLAG,
    DERM_AD_FLAG,
    DERM_AD_MILD_FLAG,
    DERM_AD_MS_FLAG,
    DERM_AD_COMORBID_FLAG,
    DERM_AD_ISA_JAK_LAB_FLAG,
    DERM_AD_MS_LAB_FLAG,
    DERM_AD_MS_BIO_FLAG,
    DERM_AD_MS_ISA_FLAG,
    DERM_AD_MS_GCS_FLAG,
    DERM_AD_MS_JAK_FLAG,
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
    b.RECORD_AT,
    b.VISIT_AT,
    b.DEPT_ID,
    b.DEPT_NO,
    b.DEPT_NAME,
    b.DOCTOR_ID,
    b.DOCTOR_NO,
    b.DOCTOR_NAME,
    CASE WHEN COALESCE(e.EMR_RECORD_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS EMR_RECORD_FLAG,
    CASE WHEN COALESCE(d.STD_DX_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS STD_DX_FLAG,
    d.PRIMARY_DIAG_NO,
    d.PRIMARY_DIAG_NAME,
    CASE WHEN COALESCE(o.OUTP_MED_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS OUTP_MED_FLAG,
    CASE WHEN COALESCE(d.DERM_DEPT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_DEPT_FLAG,
    CASE WHEN (COALESCE(o.DERM_OPER_FLAG, 0) = 1 OR COALESCE(s.DERM_OPER_FLAG, 0) = 1) THEN '98175' ELSE '98176' END AS DERM_OPER_FLAG,
    CASE WHEN COALESCE(o.DERM_SCOPY_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SCOPY_FLAG,
    CASE WHEN COALESCE(o.DERM_RCM_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_RCM_FLAG,
    CASE WHEN COALESCE(o.DERM_HISTOPATH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_HISTOPATH_FLAG,
    CASE WHEN COALESCE(d.DERM_LE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_LE_FLAG,
    CASE WHEN COALESCE(d.DERM_SLE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SLE_FLAG,
    CASE WHEN COALESCE(d.DERM_DLE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_DLE_FLAG,
    CASE WHEN COALESCE(d.DERM_CLE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_CLE_FLAG,
    CASE WHEN COALESCE(d.DERM_LE_UNSPEC_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_LE_UNSPEC_FLAG,
    CASE WHEN COALESCE(o.DERM_LE_GCS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_LE_GCS_FLAG,
    CASE WHEN COALESCE(o.ISA_TAC, 0) + COALESCE(o.ISA_CSA, 0) + COALESCE(o.ISA_MMF, 0) + COALESCE(o.ISA_MTX, 0) + COALESCE(o.ISA_AZA, 0) + COALESCE(o.ISA_LEF, 0) + COALESCE(o.ISA_TWH, 0) + COALESCE(o.ISA_THAL, 0) + COALESCE(o.ISA_CTX, 0) >= 2 THEN '98175' ELSE '98176' END AS DERM_LE_ISA2_FLAG,
    CASE WHEN COALESCE(o.DERM_LE_BIO_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_LE_BIO_FLAG,
    CASE WHEN COALESCE(o.DERM_LE_HCQ_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_LE_HCQ_FLAG,
    CASE WHEN COALESCE(o.DERM_LE_THAL_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_LE_THAL_FLAG,
    CASE WHEN COALESCE(d.DERM_PSOR_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_FLAG,
    CASE WHEN COALESCE(d.DERM_PSOR_PLAQ_MS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_PLAQ_MS_FLAG,
    CASE WHEN COALESCE(d.DERM_PSOR_ERYTH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_ERYTH_FLAG,
    CASE WHEN COALESCE(d.DERM_PSOR_ARTH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_ARTH_FLAG,
    CASE WHEN COALESCE(d.DERM_PSOR_PUST_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_PUST_FLAG,
    CASE WHEN COALESCE(o.DERM_PSOR_BIO_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_BIO_FLAG,
    CASE WHEN COALESCE(o.DERM_PSOR_TRAD_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_TRAD_FLAG,
    CASE WHEN COALESCE(o.DERM_PSOR_UV_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_PSOR_UV_FLAG,
    CASE WHEN COALESCE(d.DERM_SYPH12L_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SYPH12L_FLAG,
    CASE WHEN COALESCE(o.DERM_SYPH12L_BPG_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SYPH12L_BPG_FLAG,
    CASE WHEN COALESCE(o.DERM_SYPH12L_CTRX_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SYPH12L_CTRX_FLAG,
    CASE WHEN COALESCE(o.DERM_SYPH12L_DOXY_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_SYPH12L_DOXY_FLAG,
    CASE WHEN COALESCE(d.DERM_AD_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_FLAG,
    CASE WHEN COALESCE(d.DERM_AD_MILD_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_MILD_FLAG,
    CASE WHEN COALESCE(d.DERM_AD_MS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_MS_FLAG,
    CASE WHEN COALESCE(d.DERM_AD_COMORBID_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_COMORBID_FLAG,
    CASE WHEN COALESCE(o.DERM_AD_ISA_JAK_LAB_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_ISA_JAK_LAB_FLAG,
    CASE WHEN COALESCE(o.DERM_AD_MS_LAB_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_MS_LAB_FLAG,
    CASE WHEN COALESCE(o.DERM_AD_MS_BIO_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_MS_BIO_FLAG,
    CASE WHEN COALESCE(o.DERM_AD_MS_ISA_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_MS_ISA_FLAG,
    CASE WHEN COALESCE(o.DERM_AD_MS_GCS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_MS_GCS_FLAG,
    CASE WHEN COALESCE(o.DERM_AD_MS_JAK_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DERM_AD_MS_JAK_FLAG,
    b.CURRENT_STATUS,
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
FROM tmp.tmp_derm_outp_qctag_enc_main m
INNER JOIN tmp.tmp_derm_outp_qctag_enc_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_outp_qctag_enc_02_diag d
    ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_outp_qctag_enc_03_order o
    ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_outp_qctag_enc_04_emr e
    ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
LEFT JOIN tmp.tmp_derm_outp_qctag_enc_05_surg s
    ON m.ENCOUNTER_ID = s.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_derm_outp_qctag_enc_99_key
ON tmp.tmp_derm_outp_qctag_enc_99_final
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

-- ============================================================
-- UPSERT：先删除再插入
-- ============================================================
DELETE FROM public.DERM_OUTP_QCTAG_ENC t
USING tmp.tmp_derm_outp_qctag_enc_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
    AND t.SYS_SOID = m.SYS_SOID
;

INSERT INTO public.DERM_OUTP_QCTAG_ENC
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
    RECORD_AT,
    VISIT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    EMR_RECORD_FLAG,
    STD_DX_FLAG,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    OUTP_MED_FLAG,
    DERM_DEPT_FLAG,
    DERM_OPER_FLAG,
    DERM_SCOPY_FLAG,
    DERM_RCM_FLAG,
    DERM_HISTOPATH_FLAG,
    DERM_LE_FLAG,
    DERM_SLE_FLAG,
    DERM_DLE_FLAG,
    DERM_CLE_FLAG,
    DERM_LE_UNSPEC_FLAG,
    DERM_LE_GCS_FLAG,
    DERM_LE_ISA2_FLAG,
    DERM_LE_BIO_FLAG,
    DERM_LE_HCQ_FLAG,
    DERM_LE_THAL_FLAG,
    DERM_PSOR_FLAG,
    DERM_PSOR_PLAQ_MS_FLAG,
    DERM_PSOR_ERYTH_FLAG,
    DERM_PSOR_ARTH_FLAG,
    DERM_PSOR_PUST_FLAG,
    DERM_PSOR_BIO_FLAG,
    DERM_PSOR_TRAD_FLAG,
    DERM_PSOR_UV_FLAG,
    DERM_SYPH12L_FLAG,
    DERM_SYPH12L_BPG_FLAG,
    DERM_SYPH12L_CTRX_FLAG,
    DERM_SYPH12L_DOXY_FLAG,
    DERM_AD_FLAG,
    DERM_AD_MILD_FLAG,
    DERM_AD_MS_FLAG,
    DERM_AD_COMORBID_FLAG,
    DERM_AD_ISA_JAK_LAB_FLAG,
    DERM_AD_MS_LAB_FLAG,
    DERM_AD_MS_BIO_FLAG,
    DERM_AD_MS_ISA_FLAG,
    DERM_AD_MS_GCS_FLAG,
    DERM_AD_MS_JAK_FLAG,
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
    f.RECORD_AT,
    f.VISIT_AT,
    f.DEPT_ID,
    f.DEPT_NO,
    f.DEPT_NAME,
    f.DOCTOR_ID,
    f.DOCTOR_NO,
    f.DOCTOR_NAME,
    f.EMR_RECORD_FLAG,
    f.STD_DX_FLAG,
    f.PRIMARY_DIAG_NO,
    f.PRIMARY_DIAG_NAME,
    f.OUTP_MED_FLAG,
    f.DERM_DEPT_FLAG,
    f.DERM_OPER_FLAG,
    f.DERM_SCOPY_FLAG,
    f.DERM_RCM_FLAG,
    f.DERM_HISTOPATH_FLAG,
    f.DERM_LE_FLAG,
    f.DERM_SLE_FLAG,
    f.DERM_DLE_FLAG,
    f.DERM_CLE_FLAG,
    f.DERM_LE_UNSPEC_FLAG,
    f.DERM_LE_GCS_FLAG,
    f.DERM_LE_ISA2_FLAG,
    f.DERM_LE_BIO_FLAG,
    f.DERM_LE_HCQ_FLAG,
    f.DERM_LE_THAL_FLAG,
    f.DERM_PSOR_FLAG,
    f.DERM_PSOR_PLAQ_MS_FLAG,
    f.DERM_PSOR_ERYTH_FLAG,
    f.DERM_PSOR_ARTH_FLAG,
    f.DERM_PSOR_PUST_FLAG,
    f.DERM_PSOR_BIO_FLAG,
    f.DERM_PSOR_TRAD_FLAG,
    f.DERM_PSOR_UV_FLAG,
    f.DERM_SYPH12L_FLAG,
    f.DERM_SYPH12L_BPG_FLAG,
    f.DERM_SYPH12L_CTRX_FLAG,
    f.DERM_SYPH12L_DOXY_FLAG,
    f.DERM_AD_FLAG,
    f.DERM_AD_MILD_FLAG,
    f.DERM_AD_MS_FLAG,
    f.DERM_AD_COMORBID_FLAG,
    f.DERM_AD_ISA_JAK_LAB_FLAG,
    f.DERM_AD_MS_LAB_FLAG,
    f.DERM_AD_MS_BIO_FLAG,
    f.DERM_AD_MS_ISA_FLAG,
    f.DERM_AD_MS_GCS_FLAG,
    f.DERM_AD_MS_JAK_FLAG,
    f.CURRENT_STATUS,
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
FROM tmp.tmp_derm_outp_qctag_enc_99_final f
;
