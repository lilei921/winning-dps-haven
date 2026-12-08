
-- ============================================================
-- 00_main：主临时表，捕获增量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_inp_qctag_enc_main;
CREATE TABLE tmp.tmp_endocr_inp_qctag_enc_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_endocr_inp_qctag_enc_main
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
LEFT JOIN ods_win60.inpatient_participant ip
    ON ie.encounter_id = ip.encounter_id
LEFT JOIN ods_win60.employee_info emp
    ON ip.employee_id = emp.employee_id
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_endocr_inp_qctag_enc_main_key
ON tmp.tmp_endocr_inp_qctag_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

-- ============================================================
-- 01_base：患者基础信息（与目标表列一致）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_inp_qctag_enc_01_base;
CREATE TABLE tmp.tmp_endocr_inp_qctag_enc_01_base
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

INSERT INTO tmp.tmp_endocr_inp_qctag_enc_01_base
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
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CASE WHEN CAST(ie.discharge_outcome_code AS VARCHAR) IN ('5', '死亡') THEN 1 ELSE 0 END AS DEATH_FLAG,
    CASE WHEN CAST(ie.discharge_outcome_code AS VARCHAR) IN ('5', '死亡')
        THEN ie.discharged_from_hospital_at END AS DEATH_AT,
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
FROM tmp.tmp_endocr_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
;

CREATE INDEX idx_tmp_endocr_inp_qctag_enc_01_key
ON tmp.tmp_endocr_inp_qctag_enc_01_base
(
    ENCOUNTER_ID
);

-- ============================================================
-- 02_diag：诊断相关标签（9个病种标签 + 主诊断信息）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_inp_qctag_enc_02_diag;
CREATE TABLE tmp.tmp_endocr_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID VARCHAR(64),
    MAIN_DX_CODE VARCHAR(64),
    MAIN_DX_NO VARCHAR(64),
    MAIN_DX_NAME VARCHAR(256),
    ENDO_DEPT_FLAG INT,
    ENDO_T2DM_FLAG INT,
    ENDO_GD_FLAG INT,
    ENDO_TAO_FLAG INT,
    ENDO_THCA_FLAG INT,
    ENDO_RH_FLAG INT,
    ENDO_ACRO_FLAG INT,
    ENDO_CS_FLAG INT,
    ENDO_OP_FLAG INT
);

INSERT INTO tmp.tmp_endocr_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID,
    MAIN_DX_CODE,
    MAIN_DX_NO,
    MAIN_DX_NAME,
    ENDO_DEPT_FLAG,
    ENDO_T2DM_FLAG,
    ENDO_GD_FLAG,
    ENDO_TAO_FLAG,
    ENDO_THCA_FLAG,
    ENDO_RH_FLAG,
    ENDO_ACRO_FLAG,
    ENDO_CS_FLAG,
    ENDO_OP_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MIN(CAST(dx.diagnosis_code AS VARCHAR)) FILTER (WHERE dx.diagnosis_pri_sec_code = 98451) AS MAIN_DX_CODE,
    MIN(CAST(dx.diagnosis_no AS VARCHAR)) FILTER (WHERE dx.diagnosis_pri_sec_code = 98451) AS MAIN_DX_NO,
    MIN(CAST(dx.diagnosis_desc AS VARCHAR)) FILTER (WHERE dx.diagnosis_pri_sec_code = 98451) AS MAIN_DX_NAME,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND CAST(ie.current_dept_name AS VARCHAR) LIKE '%内分泌%'
        THEN 1 ELSE 0
    END) AS ENDO_DEPT_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'E11%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%2型糖尿病%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%Ⅱ型糖尿病%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'E05%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%甲亢%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%Graves%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%甲状腺功能亢进%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_GD_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'H06.2%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%甲状腺功能障碍性突眼%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%浸润性突眼%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%Graves眼病%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%内分泌性突眼%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_TAO_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'C73%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%甲状腺癌%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%甲状腺恶性肿瘤%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_THCA_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I10%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I11%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I12%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I13%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I15%'
            )
            AND (
                CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%难治性高血压%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%顽固性高血压%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%耐药性高血压%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_RH_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'E22.0%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%肢端肥大%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_ACRO_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'E24%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%库欣%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_CS_FLAG,
    MAX(CASE
        WHEN dx.diagnosis_pri_sec_code = 98451
            AND (
                CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M80%'
                OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'M81%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%骨质疏松%'
                OR CAST(dx.diagnosis_desc AS VARCHAR) LIKE '%骨质疏松症%'
            )
        THEN 1 ELSE 0
    END) AS ENDO_OP_FLAG
FROM tmp.tmp_endocr_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_endocr_inp_qctag_enc_02_key
ON tmp.tmp_endocr_inp_qctag_enc_02_diag
(
    ENCOUNTER_ID
);

-- ============================================================
-- 03_order：医嘱/检查完成标签（14个评估/检查标签）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_inp_qctag_enc_03_order;
CREATE TABLE tmp.tmp_endocr_inp_qctag_enc_03_order
(
    ENCOUNTER_ID VARCHAR(64),
    ENDO_T2DM_CV_SCRN_FLAG INT,
    ENDO_T2DM_DR_SCRN_FLAG INT,
    ENDO_T2DM_DKD_EVAL_FLAG INT,
    ENDO_T2DM_DPN_EVAL_FLAG INT,
    ENDO_T2DM_AS_EVAL_FLAG INT,
    ENDO_T2DM_DF_EVAL_FLAG INT,
    ENDO_T2DM_SEVCOMP_MDT_FLAG INT,
    ENDO_GD_TRAB_TEST_FLAG INT,
    ENDO_TAO_IMG_COLL_FLAG INT,
    ENDO_THCA_CYTO_TEST_FLAG INT,
    ENDO_RH_ARR_TEST_FLAG INT,
    ENDO_ACRO_IGF1_TEST_FLAG INT,
    ENDO_CS_DEX_TEST_FLAG INT,
    ENDO_OP_FRAX_EVAL_FLAG INT
);

INSERT INTO tmp.tmp_endocr_inp_qctag_enc_03_order
(
    ENCOUNTER_ID,
    ENDO_T2DM_CV_SCRN_FLAG,
    ENDO_T2DM_DR_SCRN_FLAG,
    ENDO_T2DM_DKD_EVAL_FLAG,
    ENDO_T2DM_DPN_EVAL_FLAG,
    ENDO_T2DM_AS_EVAL_FLAG,
    ENDO_T2DM_DF_EVAL_FLAG,
    ENDO_T2DM_SEVCOMP_MDT_FLAG,
    ENDO_GD_TRAB_TEST_FLAG,
    ENDO_TAO_IMG_COLL_FLAG,
    ENDO_THCA_CYTO_TEST_FLAG,
    ENDO_RH_ARR_TEST_FLAG,
    ENDO_ACRO_IGF1_TEST_FLAG,
    ENDO_CS_DEX_TEST_FLAG,
    ENDO_OP_FRAX_EVAL_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    CASE WHEN (
        MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%血糖%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%血压%' THEN 1 ELSE 0 END)
        + MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%血脂%' THEN 1 ELSE 0 END)
    ) >= 3 THEN 1 ELSE 0 END
    AS ENDO_T2DM_CV_SCRN_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%眼底%'
            OR COALESCE(oi.order_item_content, '') LIKE '%视网膜%'
            OR COALESCE(oi.order_item_content, '') LIKE '%视力%'
            OR COALESCE(oi.order_item_content, '') LIKE '%眼压%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_DR_SCRN_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%尿微量%'
            OR COALESCE(oi.order_item_content, '') LIKE '%肌酐%'
            OR COALESCE(oi.order_item_content, '') LIKE '%肾小球滤过率%'
            OR COALESCE(oi.order_item_content, '') LIKE '%GFR%'
            OR COALESCE(oi.order_item_content, '') LIKE '%尿蛋白%'
            OR COALESCE(oi.order_item_content, '') LIKE '%UACR%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_DKD_EVAL_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%神经传导%'
            OR COALESCE(oi.order_item_content, '') LIKE '%肌电图%'
            OR COALESCE(oi.order_item_content, '') LIKE '%振动觉%'
            OR COALESCE(oi.order_item_content, '') LIKE '%温度觉%'
            OR COALESCE(oi.order_item_content, '') LIKE '%针刺觉%'
            OR COALESCE(oi.order_item_content, '') LIKE '%腱反射%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_DPN_EVAL_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%血管超声%'
            OR COALESCE(oi.order_item_content, '') LIKE '%颈动脉%'
            OR COALESCE(oi.order_item_content, '') LIKE '%下肢血管%'
            OR COALESCE(oi.order_item_content, '') LIKE '%ABI%'
            OR COALESCE(oi.order_item_content, '') LIKE '%踝臂指数%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_AS_EVAL_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%足部检查%'
            OR COALESCE(oi.order_item_content, '') LIKE '%糖尿病足%'
            OR COALESCE(oi.order_item_content, '') LIKE '%足病筛%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_DF_EVAL_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%MDT%'
            OR COALESCE(oi.order_item_content, '') LIKE '%多学科%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_SEVCOMP_MDT_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%TRAb%'
            OR COALESCE(oi.order_item_content, '') LIKE '%TSI%'
            OR COALESCE(oi.order_item_content, '') LIKE '%TSHR%'
            OR COALESCE(oi.order_item_content, '') LIKE '%促甲状腺激素受体%'
            OR COALESCE(oi.order_item_content, '') LIKE '%甲状腺刺激%'
        THEN 1 ELSE 0
    END) AS ENDO_GD_TRAB_TEST_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%眼眶CT%'
            OR COALESCE(oi.order_item_content, '') LIKE '%眼眶MRI%'
            OR COALESCE(oi.order_item_content, '') LIKE '%眼部超声%'
            OR COALESCE(oi.order_item_content, '') LIKE '%眼底照相%'
            OR COALESCE(oi.order_item_content, '') LIKE '%眼眶%影像%'
        THEN 1 ELSE 0
    END) AS ENDO_TAO_IMG_COLL_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%穿刺%'
            OR COALESCE(oi.order_item_content, '') LIKE '%细胞学检查%'
            OR COALESCE(oi.order_item_content, '') LIKE '%BRAF%'
            OR COALESCE(oi.order_item_content, '') LIKE '%基因检测%'
            OR COALESCE(oi.order_item_content, '') LIKE '%分子病理%'
            OR COALESCE(oi.order_item_content, '') LIKE '%TERT%'
            OR COALESCE(oi.order_item_content, '') LIKE '%RET%'
        THEN 1 ELSE 0
    END) AS ENDO_THCA_CYTO_TEST_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%肾素%'
            OR COALESCE(oi.order_item_content, '') LIKE '%醛固酮%'
            OR COALESCE(oi.order_item_content, '') LIKE '%ARR%'
        THEN 1 ELSE 0
    END) AS ENDO_RH_ARR_TEST_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%IGF-1%'
            OR COALESCE(oi.order_item_content, '') LIKE '%胰岛素样生长因子%'
        THEN 1 ELSE 0
    END) AS ENDO_ACRO_IGF1_TEST_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%地塞米松%'
            OR COALESCE(oi.order_item_content, '') LIKE '%皮质醇%'
            OR COALESCE(oi.order_item_content, '') LIKE '%ACTH%'
        THEN 1 ELSE 0
    END) AS ENDO_CS_DEX_TEST_FLAG,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') LIKE '%骨密度%'
            OR COALESCE(oi.order_item_content, '') LIKE '%FRAX%'
            OR COALESCE(oi.order_item_content, '') LIKE '%DXA%'
            OR COALESCE(oi.order_item_content, '') LIKE '%双能X线%'
            OR COALESCE(oi.order_item_content, '') LIKE '%骨质密度%'
        THEN 1 ELSE 0
    END) AS ENDO_OP_FRAX_EVAL_FLAG
FROM tmp.tmp_endocr_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_endocr_inp_qctag_enc_03_key
ON tmp.tmp_endocr_inp_qctag_enc_03_order
(
    ENCOUNTER_ID
);

-- ============================================================
-- 04_emr：病历文本内容标签
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_inp_qctag_enc_04_emr;
CREATE TABLE tmp.tmp_endocr_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID VARCHAR(64),
    ENDO_T2DM_SEVCOMP_MDT_FLAG_EMR INT,
    ENDO_T2DM_DF_EVAL_FLAG_EMR INT,
    ENDO_T2DM_DKD_EVAL_FLAG_EMR INT
);

INSERT INTO tmp.tmp_endocr_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID,
    ENDO_T2DM_SEVCOMP_MDT_FLAG_EMR,
    ENDO_T2DM_DF_EVAL_FLAG_EMR,
    ENDO_T2DM_DKD_EVAL_FLAG_EMR
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%MDT%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%多学科%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%会诊%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_SEVCOMP_MDT_FLAG_EMR,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%糖尿病足%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%足部溃疡%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%足部感染%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%坏疽%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_DF_EVAL_FLAG_EMR,
    MAX(CASE
        WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%微量白蛋白%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%蛋白尿%'
            OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%eGFR%'
        THEN 1 ELSE 0
    END) AS ENDO_T2DM_DKD_EVAL_FLAG_EMR
FROM tmp.tmp_endocr_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_endocr_inp_qctag_enc_04_key
ON tmp.tmp_endocr_inp_qctag_enc_04_emr
(
    ENCOUNTER_ID
);

-- ============================================================
-- 99_final：最终汇总，组装所有标签（列序与DB实际DDL严格对齐）
-- 目标表68列，新增列暂填NULL
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_inp_qctag_enc_99_final;
CREATE TABLE tmp.tmp_endocr_inp_qctag_enc_99_final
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
    MAIN_DX_CODE VARCHAR(64),
    MAIN_DX_NO VARCHAR(64),
    MAIN_DX_NAME VARCHAR(256),
    ENDO_DEPT_FLAG VARCHAR(8),
    ENDO_T2DM_FLAG VARCHAR(8),
    ENDO_GD_FLAG VARCHAR(8),
    ENDO_TAO_FLAG VARCHAR(8),
    ENDO_THCA_FLAG VARCHAR(8),
    ENDO_RH_FLAG VARCHAR(8),
    ENDO_ACRO_FLAG VARCHAR(8),
    ENDO_CS_FLAG VARCHAR(8),
    ENDO_OP_FLAG VARCHAR(8),
    ENDO_T2DM_CV_SCRN_FLAG VARCHAR(8),
    ENDO_T2DM_DR_SCRN_FLAG VARCHAR(8),
    ENDO_T2DM_DKD_EVAL_FLAG VARCHAR(8),
    ENDO_T2DM_DPN_EVAL_FLAG VARCHAR(8),
    ENDO_T2DM_AS_EVAL_FLAG VARCHAR(8),
    ENDO_T2DM_DF_EVAL_FLAG VARCHAR(8),
    ENDO_T2DM_SEVCOMP_MDT_FLAG VARCHAR(8),
    ENDO_GD_TRAB_TEST_FLAG VARCHAR(8),
    ENDO_TAO_IMG_COLL_FLAG VARCHAR(8),
    ENDO_THCA_CYTO_TEST_FLAG VARCHAR(8),
    ENDO_RH_ARR_TEST_FLAG VARCHAR(8),
    ENDO_ACRO_IGF1_TEST_FLAG VARCHAR(8),
    ENDO_CS_DEX_TEST_FLAG VARCHAR(8),
    ENDO_OP_FRAX_EVAL_FLAG VARCHAR(8),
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

INSERT INTO tmp.tmp_endocr_inp_qctag_enc_99_final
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
    MAIN_DX_CODE,
    MAIN_DX_NO,
    MAIN_DX_NAME,
    ENDO_DEPT_FLAG,
    ENDO_T2DM_FLAG,
    ENDO_GD_FLAG,
    ENDO_TAO_FLAG,
    ENDO_THCA_FLAG,
    ENDO_RH_FLAG,
    ENDO_ACRO_FLAG,
    ENDO_CS_FLAG,
    ENDO_OP_FLAG,
    ENDO_T2DM_CV_SCRN_FLAG,
    ENDO_T2DM_DR_SCRN_FLAG,
    ENDO_T2DM_DKD_EVAL_FLAG,
    ENDO_T2DM_DPN_EVAL_FLAG,
    ENDO_T2DM_AS_EVAL_FLAG,
    ENDO_T2DM_DF_EVAL_FLAG,
    ENDO_T2DM_SEVCOMP_MDT_FLAG,
    ENDO_GD_TRAB_TEST_FLAG,
    ENDO_TAO_IMG_COLL_FLAG,
    ENDO_THCA_CYTO_TEST_FLAG,
    ENDO_RH_ARR_TEST_FLAG,
    ENDO_ACRO_IGF1_TEST_FLAG,
    ENDO_CS_DEX_TEST_FLAG,
    ENDO_OP_FRAX_EVAL_FLAG,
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
    NULL::TIMESTAMP AS FIRST_EXAM_THER_AT,
    NULL::TIMESTAMP AS FIRST_TRANS_AT,
    NULL::TIMESTAMP AS MAHP_UPLOAD_AT,
    NULL::NUMERIC AS TOTAL_COST,
    '98176' AS INP_48H_TRANS_FLAG,
    '98176' AS INP_8H_ORD_FLAG,
    '98176' AS HIGH_ABN_COST_PAT_FLAG,
    CASE WHEN COALESCE(b.DEATH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    b.DEATH_AT,
    '98176' AS IRREV_DISCH_FLAG,
    '98176' AS MED_DISPUTE_FLAG,
    NULL::NUMERIC AS INP_DAY_COUNT,
    d.MAIN_DX_CODE,
    d.MAIN_DX_NO,
    d.MAIN_DX_NAME,
    CASE WHEN COALESCE(d.ENDO_DEPT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_DEPT_FLAG,
    CASE WHEN COALESCE(d.ENDO_T2DM_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_T2DM_FLAG,
    CASE WHEN COALESCE(d.ENDO_GD_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_GD_FLAG,
    CASE WHEN COALESCE(d.ENDO_TAO_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_TAO_FLAG,
    CASE WHEN COALESCE(d.ENDO_THCA_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_THCA_FLAG,
    CASE WHEN COALESCE(d.ENDO_RH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_RH_FLAG,
    CASE WHEN COALESCE(d.ENDO_ACRO_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_ACRO_FLAG,
    CASE WHEN COALESCE(d.ENDO_CS_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_CS_FLAG,
    CASE WHEN COALESCE(d.ENDO_OP_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_OP_FLAG,
    CASE WHEN COALESCE(o.ENDO_T2DM_CV_SCRN_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_T2DM_CV_SCRN_FLAG,
    CASE WHEN COALESCE(o.ENDO_T2DM_DR_SCRN_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_T2DM_DR_SCRN_FLAG,
    CASE WHEN COALESCE(o.ENDO_T2DM_DKD_EVAL_FLAG, 0) = 1
        OR COALESCE(e.ENDO_T2DM_DKD_EVAL_FLAG_EMR, 0) = 1
        THEN '98175' ELSE '98176'
    END AS ENDO_T2DM_DKD_EVAL_FLAG,
    CASE WHEN COALESCE(o.ENDO_T2DM_DPN_EVAL_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_T2DM_DPN_EVAL_FLAG,
    CASE WHEN COALESCE(o.ENDO_T2DM_AS_EVAL_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_T2DM_AS_EVAL_FLAG,
    CASE WHEN COALESCE(o.ENDO_T2DM_DF_EVAL_FLAG, 0) = 1
        OR COALESCE(e.ENDO_T2DM_DF_EVAL_FLAG_EMR, 0) = 1
        THEN '98175' ELSE '98176'
    END AS ENDO_T2DM_DF_EVAL_FLAG,
    CASE WHEN COALESCE(o.ENDO_T2DM_SEVCOMP_MDT_FLAG, 0) = 1
        OR COALESCE(e.ENDO_T2DM_SEVCOMP_MDT_FLAG_EMR, 0) = 1
        THEN '98175' ELSE '98176'
    END AS ENDO_T2DM_SEVCOMP_MDT_FLAG,
    CASE WHEN COALESCE(o.ENDO_GD_TRAB_TEST_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_GD_TRAB_TEST_FLAG,
    CASE WHEN COALESCE(o.ENDO_TAO_IMG_COLL_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_TAO_IMG_COLL_FLAG,
    CASE WHEN COALESCE(o.ENDO_THCA_CYTO_TEST_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_THCA_CYTO_TEST_FLAG,
    CASE WHEN COALESCE(o.ENDO_RH_ARR_TEST_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_RH_ARR_TEST_FLAG,
    CASE WHEN COALESCE(o.ENDO_ACRO_IGF1_TEST_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_ACRO_IGF1_TEST_FLAG,
    CASE WHEN COALESCE(o.ENDO_CS_DEX_TEST_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_CS_DEX_TEST_FLAG,
    CASE WHEN COALESCE(o.ENDO_OP_FRAX_EVAL_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ENDO_OP_FRAX_EVAL_FLAG,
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
FROM tmp.tmp_endocr_inp_qctag_enc_main m
INNER JOIN tmp.tmp_endocr_inp_qctag_enc_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_endocr_inp_qctag_enc_02_diag d
    ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_endocr_inp_qctag_enc_03_order o
    ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_endocr_inp_qctag_enc_04_emr e
    ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_endocr_inp_qctag_enc_99_key
ON tmp.tmp_endocr_inp_qctag_enc_99_final
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

-- ============================================================
-- UPSERT：先删除再插入
-- ============================================================
DELETE FROM public.endocr_inp_qctag_enc t
USING tmp.tmp_endocr_inp_qctag_enc_main m
WHERE
    t.encounter_id = m.ENCOUNTER_ID
    AND t.hosp_scope_soid = m.HOSP_SCOPE_SOID
    AND t.sys_soid = m.SYS_SOID
;

INSERT INTO public.endocr_inp_qctag_enc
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
    main_dx_code,
    main_dx_no,
    main_dx_name,
    endo_dept_flag,
    endo_t2dm_flag,
    endo_gd_flag,
    endo_tao_flag,
    endo_thca_flag,
    endo_rh_flag,
    endo_acro_flag,
    endo_cs_flag,
    endo_op_flag,
    endo_t2dm_cv_scrn_flag,
    endo_t2dm_dr_scrn_flag,
    endo_t2dm_dkd_eval_flag,
    endo_t2dm_dpn_eval_flag,
    endo_t2dm_as_eval_flag,
    endo_t2dm_df_eval_flag,
    endo_t2dm_sevcomp_mdt_flag,
    endo_gd_trab_test_flag,
    endo_tao_img_coll_flag,
    endo_thca_cyto_test_flag,
    endo_rh_arr_test_flag,
    endo_acro_igf1_test_flag,
    endo_cs_dex_test_flag,
    endo_op_frax_eval_flag,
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
    f.MAIN_DX_CODE,
    f.MAIN_DX_NO,
    f.MAIN_DX_NAME,
    f.ENDO_DEPT_FLAG,
    f.ENDO_T2DM_FLAG,
    f.ENDO_GD_FLAG,
    f.ENDO_TAO_FLAG,
    f.ENDO_THCA_FLAG,
    f.ENDO_RH_FLAG,
    f.ENDO_ACRO_FLAG,
    f.ENDO_CS_FLAG,
    f.ENDO_OP_FLAG,
    f.ENDO_T2DM_CV_SCRN_FLAG,
    f.ENDO_T2DM_DR_SCRN_FLAG,
    f.ENDO_T2DM_DKD_EVAL_FLAG,
    f.ENDO_T2DM_DPN_EVAL_FLAG,
    f.ENDO_T2DM_AS_EVAL_FLAG,
    f.ENDO_T2DM_DF_EVAL_FLAG,
    f.ENDO_T2DM_SEVCOMP_MDT_FLAG,
    f.ENDO_GD_TRAB_TEST_FLAG,
    f.ENDO_TAO_IMG_COLL_FLAG,
    f.ENDO_THCA_CYTO_TEST_FLAG,
    f.ENDO_RH_ARR_TEST_FLAG,
    f.ENDO_ACRO_IGF1_TEST_FLAG,
    f.ENDO_CS_DEX_TEST_FLAG,
    f.ENDO_OP_FRAX_EVAL_FLAG,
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
FROM tmp.tmp_endocr_inp_qctag_enc_99_final f
;
