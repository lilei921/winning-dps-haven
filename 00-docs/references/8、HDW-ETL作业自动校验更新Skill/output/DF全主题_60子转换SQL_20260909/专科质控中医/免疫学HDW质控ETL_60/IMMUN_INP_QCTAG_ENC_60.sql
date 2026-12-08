
-- ============================================================
-- 主临时表：增量 key 捕获（分两段 UNION，每段 ≤4 张表）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_inp_qctag_enc_main;

CREATE TABLE tmp.tmp_immun_inp_qctag_enc_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_immun_inp_qctag_enc_main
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
WHERE
    (
        ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
UNION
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
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
LEFT JOIN ods_win60.inpatient_participant ip
    ON ie.encounter_id = ip.encounter_id
LEFT JOIN ods_win60.employee_info emp
    ON ip.employee_id = emp.employee_id
WHERE
    (
        ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

CREATE INDEX idx_tmp_immun_inp_qctag_enc_main_key
ON tmp.tmp_immun_inp_qctag_enc_main
(
    ENCOUNTER_ID
);

-- ============================================================
-- 01_base：住院就诊基础信息
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_inp_qctag_enc_01_base;

CREATE TABLE tmp.tmp_immun_inp_qctag_enc_01_base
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
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(128),
    ADMIT_AT TIMESTAMP,
    ADMIT_DEPT_ID VARCHAR(64),
    ADMIT_DEPT_NO VARCHAR(32),
    ADMIT_DEPT_NAME VARCHAR(128),
    DISCHARGE_AT TIMESTAMP,
    DISCH_DEPT_ID VARCHAR(64),
    DISCH_DEPT_NO VARCHAR(32),
    DISCH_DEPT_NAME VARCHAR(128),
    ATTENDING_DOCTOR_ID VARCHAR(64),
    ATTENDING_DOCTOR_NO VARCHAR(64),
    ATTENDING_DOCTOR_NAME VARCHAR(128),
    DISCHARGE_OUTCOME_CODE VARCHAR(64),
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

INSERT INTO tmp.tmp_immun_inp_qctag_enc_01_base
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
    DISCHARGE_OUTCOME_CODE,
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
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    CAST(encounter_type_vs.value_no AS VARCHAR) AS ENCOUNTER_TYPE_NO,
    CAST(encounter_type_vs.value_desc AS VARCHAR) AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(ie.full_name, m.ENCOUNTER_ID) AS VARCHAR) AS FULL_NAME,
    CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    CAST(gender_vs.value_no AS VARCHAR) AS GENDER_NO,
    CAST(gender_vs.value_desc AS VARCHAR) AS GENDER_NAME,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    CAST(ie.current_dept_no AS VARCHAR) AS DEPT_NO,
    CAST(ie.current_dept_name AS VARCHAR) AS DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
    CAST(org_adm.org_no AS VARCHAR) AS ADMIT_DEPT_NO,
    CAST(org_adm.org_name AS VARCHAR) AS ADMIT_DEPT_NAME,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
    CAST(ie.current_dept_no AS VARCHAR) AS DISCH_DEPT_NO,
    CAST(ie.current_dept_name AS VARCHAR) AS DISCH_DEPT_NAME,
    CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
    COALESCE(emp.employee_no, ip.employee_no) AS ATTENDING_DOCTOR_NO,
    COALESCE(emp.employee_name, ip.employee_name) AS ATTENDING_DOCTOR_NAME,
    CAST(ie.discharge_outcome_code AS VARCHAR) AS DISCHARGE_OUTCOME_CODE,
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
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
FROM tmp.tmp_immun_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN ods_win60.inpatient_participant ip
    ON ie.encounter_id = ip.encounter_id
    AND ip.inpat_participant_type_code = 1000096
    AND COALESCE(ip.is_del, 0) = 0
LEFT JOIN ods_win60.employee_info emp
    ON ip.employee_id = emp.employee_id
LEFT JOIN ods_win60.organization org_adm
    ON ie.adm_dept_id = org_adm.org_id
;

CREATE INDEX idx_tmp_immun_inp_qctag_enc_01_key
ON tmp.tmp_immun_inp_qctag_enc_01_base
(
    ENCOUNTER_ID
);

-- ============================================================
-- 02_diag：诊断相关标签
--   - 5个病种出院标签：allergy_flag, anaph_flag, sle_disch_flag, ra_disch_flag, ctdild_disch_flag
--   - 2个诊断衍生标签：immun_dept_flag, sle_ln_flag
--   - 1个死亡标签：anaph_death_flag（严重过敏+死亡）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_inp_qctag_enc_02_diag;

CREATE TABLE tmp.tmp_immun_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID VARCHAR(64),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(256),
    IMMUN_DEPT_FLAG INT,
    ALLERGY_FLAG INT,
    ANAPH_FLAG INT,
    SLE_DISCH_FLAG INT,
    RA_DISCH_FLAG INT,
    CTDILD_DISCH_FLAG INT,
    SLE_LN_FLAG INT,
    ANAPH_DEATH_FLAG INT
);

INSERT INTO tmp.tmp_immun_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    IMMUN_DEPT_FLAG,
    ALLERGY_FLAG,
    ANAPH_FLAG,
    SLE_DISCH_FLAG,
    RA_DISCH_FLAG,
    CTDILD_DISCH_FLAG,
    SLE_LN_FLAG,
    ANAPH_DEATH_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MIN(CAST(dx.diagnosis_no AS VARCHAR)) FILTER (WHERE dx.diagnosis_pri_sec_code = 98451) AS PRIMARY_DIAG_NO,
    MIN(CAST(dx.diagnosis_desc AS VARCHAR)) FILTER (WHERE dx.diagnosis_pri_sec_code = 98451) AS PRIMARY_DIAG_NAME,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(ie.current_dept_name AS VARCHAR) LIKE '%免疫%'
                OR CAST(org_adm.org_name AS VARCHAR) LIKE '%免疫%'
                OR CAST(ie.current_dept_name AS VARCHAR) LIKE '%风湿%'
                OR CAST(org_adm.org_name AS VARCHAR) LIKE '%风湿%'
                OR CAST(ie.current_dept_name AS VARCHAR) LIKE '%变态反应%'
                OR CAST(org_adm.org_name AS VARCHAR) LIKE '%变态反应%'
            )
        THEN 1 ELSE 0
    END) AS IMMUN_DEPT_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.0%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.1%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.2%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.3%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.4%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T88.6%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T88.7%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'L27.0%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'L50%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%过敏%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%荨麻疹%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%药疹%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%血管性水肿%'
            )
        THEN 1 ELSE 0
    END) AS ALLERGY_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T88.6%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T80.5%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.0%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.2%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%过敏性休克%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%严重过敏反应%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%过敏反应性休克%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%严重过敏%'
            )
        THEN 1 ELSE 0
    END) AS ANAPH_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M32%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'L93%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%系统性红斑狼疮%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%SLE%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%狼疮%'
            )
        THEN 1 ELSE 0
    END) AS SLE_DISCH_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M05%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M06%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%类风湿关节炎%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%类风湿性关节炎%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%RA%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%类风湿%'
            )
        THEN 1 ELSE 0
    END) AS RA_DISCH_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M33%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M34%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'J84.1%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%结缔组织病相关间质性肺病%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%CTD-ILD%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%皮肌炎%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%硬皮病%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%系统性硬化症%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%干燥综合征%'
            )
        THEN 1 ELSE 0
    END) AS CTDILD_DISCH_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M32.1%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'N08.5%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%狼疮性肾炎%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%狼疮肾炎%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%LN%狼疮%'
            )
        THEN 1 ELSE 0
    END) AS SLE_LN_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T88.6%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T80.5%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.0%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'T78.2%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%过敏性休克%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%严重过敏反应%'
            )
            AND CAST(ie.discharge_outcome_code AS VARCHAR) IN ('5', '死亡')
        THEN 1 ELSE 0
    END) AS ANAPH_DEATH_FLAG
FROM tmp.tmp_immun_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
LEFT JOIN ods_win60.organization org_adm
    ON ie.adm_dept_id = org_adm.org_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_immun_inp_qctag_enc_02_key
ON tmp.tmp_immun_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID
);

-- ============================================================
-- 03_order：医嘱/检查标签（12个标签）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_inp_qctag_enc_03_order;

CREATE TABLE tmp.tmp_immun_inp_qctag_enc_03_order
(
    ENCOUNTER_ID VARCHAR(64),
    ALLG_SIGE_FLAG INT,
    ANAPH_EPI_FLAG INT,
    SLE_UPRO_ASSESS_FLAG INT,
    SLE_SLEDAI_ASSESS_FLAG INT,
    SLE_LN_BIOPSY_FLAG INT,
    RA_MTX_FLAG INT,
    RA_GCS_FLAG INT,
    RA_DAS28_ASSESS_FLAG INT,
    CTDILD_PFT_FLAG INT,
    CTDILD_HRCT_FLAG INT,
    CTDILD_AUTOAB_FLAG INT,
    INP_8H_ORD_FLAG INT,
    FIRST_ORD_AT TIMESTAMP
);

INSERT INTO tmp.tmp_immun_inp_qctag_enc_03_order
(
    ENCOUNTER_ID,
    ALLG_SIGE_FLAG,
    ANAPH_EPI_FLAG,
    SLE_UPRO_ASSESS_FLAG,
    SLE_SLEDAI_ASSESS_FLAG,
    SLE_LN_BIOPSY_FLAG,
    RA_MTX_FLAG,
    RA_GCS_FLAG,
    RA_DAS28_ASSESS_FLAG,
    CTDILD_PFT_FLAG,
    CTDILD_HRCT_FLAG,
    CTDILD_AUTOAB_FLAG,
    INP_8H_ORD_FLAG,
    FIRST_ORD_AT
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%特异性IgE%'
            OR COALESCE(oi.order_item_content, '') LIKE '%sIgE%'
            OR COALESCE(oi.order_item_content, '') LIKE '%过敏原检测%'
        THEN 1 ELSE 0
    END) AS ALLG_SIGE_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%肾上腺素%'
            OR COALESCE(oi.order_item_content, '') LIKE '%epinephrine%'
            OR COALESCE(oi.order_item_content, '') LIKE '%adrenaline%'
        THEN 1 ELSE 0
    END) AS ANAPH_EPI_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%24小时尿蛋白%'
            OR COALESCE(oi.order_item_content, '') LIKE '%尿蛋白定量%'
            OR COALESCE(oi.order_item_content, '') LIKE '%尿蛋白%'
            OR COALESCE(oi.order_item_content, '') LIKE '%UPCR%'
        THEN 1 ELSE 0
    END) AS SLE_UPRO_ASSESS_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%SLEDAI%'
            OR COALESCE(oi.order_item_content, '') LIKE '%狼疮活动%'
            OR COALESCE(oi.order_item_content, '') LIKE '%SLE活动度%'
        THEN 1 ELSE 0
    END) AS SLE_SLEDAI_ASSESS_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%肾活检%'
            OR COALESCE(oi.order_item_content, '') LIKE '%肾穿刺%'
            OR COALESCE(oi.order_item_content, '') LIKE '%肾病理%'
        THEN 1 ELSE 0
    END) AS SLE_LN_BIOPSY_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%甲氨蝶呤%'
            OR COALESCE(oi.order_item_content, '') LIKE '%MTX%'
            OR COALESCE(oi.order_item_content, '') LIKE '%methotrexate%'
        THEN 1 ELSE 0
    END) AS RA_MTX_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%糖皮质激素%'
            OR COALESCE(oi.order_item_content, '') LIKE '%泼尼松%'
            OR COALESCE(oi.order_item_content, '') LIKE '%甲泼尼龙%'
            OR COALESCE(oi.order_item_content, '') LIKE '%地塞米松%'
            OR COALESCE(oi.order_item_content, '') LIKE '%氢化可的松%'
        THEN 1 ELSE 0
    END) AS RA_GCS_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%DAS28%'
            OR COALESCE(oi.order_item_content, '') LIKE '%关节压痛%'
            OR COALESCE(oi.order_item_content, '') LIKE '%关节肿胀%'
            OR COALESCE(oi.order_item_content, '') LIKE '%ESR%'
            OR COALESCE(oi.order_item_content, '') LIKE '%CRP%'
        THEN 1 ELSE 0
    END) AS RA_DAS28_ASSESS_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%肺功能%'
            OR COALESCE(oi.order_item_content, '') LIKE '%弥散功能%'
            OR COALESCE(oi.order_item_content, '') LIKE '%FVC%'
            OR COALESCE(oi.order_item_content, '') LIKE '%DLCO%'
            OR COALESCE(oi.order_item_content, '') LIKE '%FEV1%'
        THEN 1 ELSE 0
    END) AS CTDILD_PFT_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%HRCT%'
            OR COALESCE(oi.order_item_content, '') LIKE '%高分辨率CT%'
            OR COALESCE(oi.order_item_content, '') LIKE '%胸部CT%'
            OR COALESCE(oi.order_item_content, '') LIKE '%肺部CT%'
        THEN 1 ELSE 0
    END) AS CTDILD_HRCT_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%自身抗体%'
            OR COALESCE(oi.order_item_content, '') LIKE '%ANA%'
            OR COALESCE(oi.order_item_content, '') LIKE '%dsDNA%'
            OR COALESCE(oi.order_item_content, '') LIKE '%抗核抗体%'
            OR COALESCE(oi.order_item_content, '') LIKE '%抗SSA%'
            OR COALESCE(oi.order_item_content, '') LIKE '%抗SSB%'
            OR COALESCE(oi.order_item_content, '') LIKE '%抗Jo-1%'
            OR COALESCE(oi.order_item_content, '') LIKE '%ANCA%'
        THEN 1 ELSE 0
    END) AS CTDILD_AUTOAB_FLAG,
    MAX(CASE
        WHEN oi.created_at IS NOT NULL
            AND oi.created_at <= ie.first_admitted_to_ward_at + INTERVAL '8 hours'
        THEN 1 ELSE 0
    END) AS INP_8H_ORD_FLAG,
    MIN(oi.created_at) AS FIRST_ORD_AT
FROM tmp.tmp_immun_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_immun_inp_qctag_enc_03_key
ON tmp.tmp_immun_inp_qctag_enc_03_order
(
    ENCOUNTER_ID
);

-- ============================================================
-- 04_emr：病历文本内容标签（3个标签：医疗纠纷、院感、猝死/潜在纠纷）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_inp_qctag_enc_04_emr;

CREATE TABLE tmp.tmp_immun_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID VARCHAR(64),
    MED_DISPUTE_FLAG INT,
    HIGH_ABN_COST_PAT_FLAG INT,
    INP_48H_TRANS_FLAG INT,
    SLE_SLEDAI_ASSESS_FLAG_EMR INT,
    CTDILD_PFT_FLAG_EMR INT
);

INSERT INTO tmp.tmp_immun_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID,
    MED_DISPUTE_FLAG,
    HIGH_ABN_COST_PAT_FLAG,
    INP_48H_TRANS_FLAG,
    SLE_SLEDAI_ASSESS_FLAG_EMR,
    CTDILD_PFT_FLAG_EMR
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%纠纷%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%投诉%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%医患%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%医疗安全%'
        THEN 1 ELSE 0
    END) AS MED_DISPUTE_FLAG,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%ICU%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%重症监护%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%呼吸机%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%血液净化%'
        THEN 1 ELSE 0
    END) AS HIGH_ABN_COST_PAT_FLAG,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%转入ICU%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%转入重症%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%转诊%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%转院%'
        THEN 1 ELSE 0
    END) AS INP_48H_TRANS_FLAG,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%SLEDAI%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%狼疮活动%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%SLE活动度%'
        THEN 1 ELSE 0
    END) AS SLE_SLEDAI_ASSESS_FLAG_EMR,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%肺功能%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%弥散功能%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%DLCO%'
        THEN 1 ELSE 0
    END) AS CTDILD_PFT_FLAG_EMR
FROM tmp.tmp_immun_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_immun_inp_qctag_enc_04_key
ON tmp.tmp_immun_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID
);

-- ============================================================
-- 99_final：最终汇总，组装所有标签
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_inp_qctag_enc_99_final;

CREATE TABLE tmp.tmp_immun_inp_qctag_enc_99_final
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
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(128),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    FIRST_EXAM_THER_AT TIMESTAMP,
    FIRST_TRANS_AT TIMESTAMP,
    MAHP_UPLOAD_AT TIMESTAMP,
    TOTAL_COST NUMERIC(18, 2),
    INP_48H_TRANS_FLAG VARCHAR(8),
    INP_8H_ORD_FLAG VARCHAR(8),
    HIGH_ABN_COST_PAT_FLAG VARCHAR(8),
    DEATH_FLAG VARCHAR(8),
    DEATH_AT TIMESTAMP,
    IRREV_DISCH_FLAG VARCHAR(8),
    MED_DISPUTE_FLAG VARCHAR(8),
    INP_DAY_COUNT INT,
    IMMUN_DEPT_FLAG VARCHAR(8),
    ALLERGY_FLAG VARCHAR(8),
    ANAPH_FLAG VARCHAR(8),
    SLE_DISCH_FLAG VARCHAR(8),
    RA_DISCH_FLAG VARCHAR(8),
    CTDILD_DISCH_FLAG VARCHAR(8),
    ALLG_SIGE_FLAG VARCHAR(8),
    ANAPH_EPI_FLAG VARCHAR(8),
    ANAPH_DEATH_FLAG VARCHAR(8),
    SLE_LN_FLAG VARCHAR(8),
    SLE_UPRO_ASSESS_FLAG VARCHAR(8),
    SLE_SLEDAI_ASSESS_FLAG VARCHAR(8),
    SLE_LN_BIOPSY_FLAG VARCHAR(8),
    RA_MTX_FLAG VARCHAR(8),
    RA_GCS_FLAG VARCHAR(8),
    RA_DAS28_ASSESS_FLAG VARCHAR(8),
    CTDILD_PFT_FLAG VARCHAR(8),
    CTDILD_HRCT_FLAG VARCHAR(8),
    CTDILD_AUTOAB_FLAG VARCHAR(8),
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

INSERT INTO tmp.tmp_immun_inp_qctag_enc_99_final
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
    IMMUN_DEPT_FLAG,
    ALLERGY_FLAG,
    ANAPH_FLAG,
    SLE_DISCH_FLAG,
    RA_DISCH_FLAG,
    CTDILD_DISCH_FLAG,
    ALLG_SIGE_FLAG,
    ANAPH_EPI_FLAG,
    ANAPH_DEATH_FLAG,
    SLE_LN_FLAG,
    SLE_UPRO_ASSESS_FLAG,
    SLE_SLEDAI_ASSESS_FLAG,
    SLE_LN_BIOPSY_FLAG,
    RA_MTX_FLAG,
    RA_GCS_FLAG,
    RA_DAS28_ASSESS_FLAG,
    CTDILD_PFT_FLAG,
    CTDILD_HRCT_FLAG,
    CTDILD_AUTOAB_FLAG,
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
    o.FIRST_ORD_AT AS FIRST_EXAM_THER_AT,
    NULL::TIMESTAMP AS FIRST_TRANS_AT,
    NULL::TIMESTAMP AS MAHP_UPLOAD_AT,
    NULL::NUMERIC(18, 2) AS TOTAL_COST,
    CASE WHEN COALESCE(e.INP_48H_TRANS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS INP_48H_TRANS_FLAG,
    CASE WHEN COALESCE(o.INP_8H_ORD_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS INP_8H_ORD_FLAG,
    CASE WHEN COALESCE(e.HIGH_ABN_COST_PAT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS HIGH_ABN_COST_PAT_FLAG,
    CASE WHEN CAST(b.DISCHARGE_OUTCOME_CODE AS VARCHAR) IN ('5', '死亡') THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    CASE WHEN CAST(b.DISCHARGE_OUTCOME_CODE AS VARCHAR) IN ('5', '死亡') THEN b.DISCHARGE_AT END AS DEATH_AT,
    CASE WHEN CAST(b.DISCHARGE_OUTCOME_CODE AS VARCHAR) IN ('4', '非医嘱出院', '自动出院') THEN '98175' ELSE '98176' END AS IRREV_DISCH_FLAG,
    CASE WHEN COALESCE(e.MED_DISPUTE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS MED_DISPUTE_FLAG,
    CASE WHEN b.ADMIT_AT IS NOT NULL AND b.DISCHARGE_AT IS NOT NULL
        THEN DATE_PART('day', b.DISCHARGE_AT - b.ADMIT_AT)::INT
        ELSE 0
    END AS INP_DAY_COUNT,
    CASE WHEN COALESCE(d.IMMUN_DEPT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS IMMUN_DEPT_FLAG,
    CASE WHEN COALESCE(d.ALLERGY_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ALLERGY_FLAG,
    CASE WHEN COALESCE(d.ANAPH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ANAPH_FLAG,
    CASE WHEN COALESCE(d.SLE_DISCH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS SLE_DISCH_FLAG,
    CASE WHEN COALESCE(d.RA_DISCH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS RA_DISCH_FLAG,
    CASE WHEN COALESCE(d.CTDILD_DISCH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS CTDILD_DISCH_FLAG,
    CASE WHEN COALESCE(o.ALLG_SIGE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ALLG_SIGE_FLAG,
    CASE WHEN COALESCE(o.ANAPH_EPI_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ANAPH_EPI_FLAG,
    CASE WHEN COALESCE(d.ANAPH_DEATH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ANAPH_DEATH_FLAG,
    CASE WHEN COALESCE(d.SLE_LN_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS SLE_LN_FLAG,
    CASE WHEN COALESCE(o.SLE_UPRO_ASSESS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS SLE_UPRO_ASSESS_FLAG,
    CASE WHEN COALESCE(o.SLE_SLEDAI_ASSESS_FLAG, 0) = 1
        OR COALESCE(e.SLE_SLEDAI_ASSESS_FLAG_EMR, 0) = 1
        THEN '98175' ELSE '98176'
    END AS SLE_SLEDAI_ASSESS_FLAG,
    CASE WHEN COALESCE(o.SLE_LN_BIOPSY_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS SLE_LN_BIOPSY_FLAG,
    CASE WHEN COALESCE(o.RA_MTX_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS RA_MTX_FLAG,
    CASE WHEN COALESCE(o.RA_GCS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS RA_GCS_FLAG,
    CASE WHEN COALESCE(o.RA_DAS28_ASSESS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS RA_DAS28_ASSESS_FLAG,
    CASE WHEN COALESCE(o.CTDILD_PFT_FLAG, 0) = 1
        OR COALESCE(e.CTDILD_PFT_FLAG_EMR, 0) = 1
        THEN '98175' ELSE '98176'
    END AS CTDILD_PFT_FLAG,
    CASE WHEN COALESCE(o.CTDILD_HRCT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS CTDILD_HRCT_FLAG,
    CASE WHEN COALESCE(o.CTDILD_AUTOAB_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS CTDILD_AUTOAB_FLAG,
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
FROM tmp.tmp_immun_inp_qctag_enc_main m
INNER JOIN tmp.tmp_immun_inp_qctag_enc_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_immun_inp_qctag_enc_02_diag d
    ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_immun_inp_qctag_enc_03_order o
    ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_immun_inp_qctag_enc_04_emr e
    ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_immun_inp_qctag_enc_99_key
ON tmp.tmp_immun_inp_qctag_enc_99_final
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

-- ============================================================
-- UPSERT：先删除再插入
-- ============================================================
DELETE FROM public.IMMUN_INP_QCTAG_ENC t
USING tmp.tmp_immun_inp_qctag_enc_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
    AND t.SYS_SOID = m.SYS_SOID
;

INSERT INTO public.IMMUN_INP_QCTAG_ENC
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
    IMMUN_DEPT_FLAG,
    ALLERGY_FLAG,
    ANAPH_FLAG,
    SLE_DISCH_FLAG,
    RA_DISCH_FLAG,
    CTDILD_DISCH_FLAG,
    ALLG_SIGE_FLAG,
    ANAPH_EPI_FLAG,
    ANAPH_DEATH_FLAG,
    SLE_LN_FLAG,
    SLE_UPRO_ASSESS_FLAG,
    SLE_SLEDAI_ASSESS_FLAG,
    SLE_LN_BIOPSY_FLAG,
    RA_MTX_FLAG,
    RA_GCS_FLAG,
    RA_DAS28_ASSESS_FLAG,
    CTDILD_PFT_FLAG,
    CTDILD_HRCT_FLAG,
    CTDILD_AUTOAB_FLAG,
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
    f.IMMUN_DEPT_FLAG,
    f.ALLERGY_FLAG,
    f.ANAPH_FLAG,
    f.SLE_DISCH_FLAG,
    f.RA_DISCH_FLAG,
    f.CTDILD_DISCH_FLAG,
    f.ALLG_SIGE_FLAG,
    f.ANAPH_EPI_FLAG,
    f.ANAPH_DEATH_FLAG,
    f.SLE_LN_FLAG,
    f.SLE_UPRO_ASSESS_FLAG,
    f.SLE_SLEDAI_ASSESS_FLAG,
    f.SLE_LN_BIOPSY_FLAG,
    f.RA_MTX_FLAG,
    f.RA_GCS_FLAG,
    f.RA_DAS28_ASSESS_FLAG,
    f.CTDILD_PFT_FLAG,
    f.CTDILD_HRCT_FLAG,
    f.CTDILD_AUTOAB_FLAG,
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
FROM tmp.tmp_immun_inp_qctag_enc_99_final f
;
