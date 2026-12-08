
-- ============================================================
-- 主临时表：增量 key 捕获
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_outp_qctag_enc_main;

CREATE TABLE tmp.tmp_immun_outp_qctag_enc_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_immun_outp_qctag_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), CAST(oe.hospital_area_id AS VARCHAR)) AS HOSPITAL_SOID,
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
    COALESCE(CAST(hos.id AS VARCHAR), CAST(oe.hospital_area_id AS VARCHAR)) AS HOSPITAL_SOID,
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
;

CREATE INDEX idx_tmp_immun_outp_qctag_enc_main_key
ON tmp.tmp_immun_outp_qctag_enc_main
(
    ENCOUNTER_ID
);

-- ============================================================
-- 01_base：门诊就诊基础信息
-- 字段完全对齐 public.IMMUN_OUTP_QCTAG_ENC 业务列
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_outp_qctag_enc_01_base;

CREATE TABLE tmp.tmp_immun_outp_qctag_enc_01_base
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

INSERT INTO tmp.tmp_immun_outp_qctag_enc_01_base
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
    p.FULL_NAME AS FULL_NAME,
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
FROM tmp.tmp_immun_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ENCOUNTER_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN ods_win60.person p
    ON oe.person_id = p.person_id
LEFT JOIN public.value_set gender_vs
    ON CAST(p.gender_code AS VARCHAR) = gender_vs.value_id
;

CREATE INDEX idx_tmp_immun_outp_qctag_enc_01_key
ON tmp.tmp_immun_outp_qctag_enc_01_base
(
    ENCOUNTER_ID
);

-- ============================================================
-- 02_diag：门诊诊断标签
-- 目标表 flag 字段: ALLERGY_FLAG, ANAPH_FLAG,
--   ALLG_AIT_FLAG, ALLG_SCIT_FLAG, ALLG_SADR_FLAG,
--   ALLG_SIGE_FLAG, ANAPH_EPI_FLAG
-- 另有 STD_DX_FLAG, IMMUN_DEPT_FLAG, PRIMARY_DIAG_NO/NAME
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_outp_qctag_enc_02_diag;

CREATE TABLE tmp.tmp_immun_outp_qctag_enc_02_diag
(
    ENCOUNTER_ID VARCHAR(64),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(256),
    STD_DX_FLAG INT,
    IMMUN_DEPT_FLAG INT,
    ALLERGY_FLAG INT,
    ANAPH_FLAG INT,
    ALLG_AIT_FLAG INT,
    ALLG_SCIT_FLAG INT,
    ALLG_SADR_FLAG INT,
    ALLG_SIGE_FLAG INT,
    ANAPH_EPI_FLAG INT
);

INSERT INTO tmp.tmp_immun_outp_qctag_enc_02_diag
(
    ENCOUNTER_ID,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    STD_DX_FLAG,
    IMMUN_DEPT_FLAG,
    ALLERGY_FLAG,
    ANAPH_FLAG,
    ALLG_AIT_FLAG,
    ALLG_SCIT_FLAG,
    ALLG_SADR_FLAG,
    ALLG_SIGE_FLAG,
    ANAPH_EPI_FLAG
)
SELECT
    b.ENCOUNTER_ID,
    CAST(dp.diagnosis_no AS VARCHAR) AS PRIMARY_DIAG_NO,
    CAST(dp.diagnosis_desc AS VARCHAR) AS PRIMARY_DIAG_NAME,
    CASE
        WHEN dp.diagnosis_no IS NOT NULL AND dp.diagnosis_desc IS NOT NULL
        THEN 1 ELSE 0
    END AS STD_DX_FLAG,
    CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(b.DEPT_NAME AS VARCHAR) LIKE '%免疫%'
                OR CAST(b.DEPT_NAME AS VARCHAR) LIKE '%风湿%'
                OR CAST(b.DEPT_NAME AS VARCHAR) LIKE '%变态反应%'
            )
        THEN 1 ELSE 0
    END AS IMMUN_DEPT_FLAG,
    CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T78.0%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T78.1%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T78.2%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T78.3%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T78.4%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T88.6%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T88.7%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L27.0%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L50%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%过敏%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%荨麻疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%药疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%血管性水肿%'
            )
        THEN 1 ELSE 0
    END AS ALLERGY_FLAG,
    CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T88.6%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T80.5%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T78.0%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T78.2%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%过敏性休克%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%严重过敏反应%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%过敏反应性休克%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%严重过敏%'
            )
        THEN 1 ELSE 0
    END AS ANAPH_FLAG,
    CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'Z51.6%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%脱敏治疗%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%过敏性脱敏%'
            )
        THEN 1 ELSE 0
    END AS ALLG_AIT_FLAG,
    CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'Z51.6%'
                AND (
                    CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%皮下%'
                    OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%注射%'
                )
            )
        THEN 1 ELSE 0
    END AS ALLG_SCIT_FLAG,
    CASE
        WHEN dp.diagnosis_no IS NOT NULL
            AND (
                CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T88.6%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'T88.7%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L27.0%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L27.1%'
                OR CAST(dp.diagnosis_no AS VARCHAR) LIKE 'L51.1%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%药物不良反应%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%药物过敏%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%药疹%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%药物性皮炎%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%Stevens-Johnson%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%中毒性表皮坏死%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%DRESS%'
                OR CAST(dp.diagnosis_desc AS VARCHAR) LIKE '%剥脱性皮炎%'
            )
        THEN 1 ELSE 0
    END AS ALLG_SADR_FLAG,
    0 AS ALLG_SIGE_FLAG,
    0 AS ANAPH_EPI_FLAG
FROM tmp.tmp_immun_outp_qctag_enc_01_base b
LEFT JOIN ods_win60.diagnosis_encounter de
    ON b.ENCOUNTER_ID = CAST(de.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
    AND dp.diagnosis_pri_sec_code = 98451
;

CREATE INDEX idx_tmp_immun_outp_qctag_enc_02_key
ON tmp.tmp_immun_outp_qctag_enc_02_diag
(
    ENCOUNTER_ID
);

-- ============================================================
-- 03_order：门诊医嘱标签（OUTP_MED_FLAG）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_outp_qctag_enc_03_order;

CREATE TABLE tmp.tmp_immun_outp_qctag_enc_03_order
(
    ENCOUNTER_ID VARCHAR(64),
    OUTP_MED_FLAG INT,
    ALLG_AIT_FLAG INT,
    ALLG_SCIT_FLAG INT,
    ALLG_SIGE_FLAG INT,
    ANAPH_EPI_FLAG INT
);

INSERT INTO tmp.tmp_immun_outp_qctag_enc_03_order
(
    ENCOUNTER_ID,
    OUTP_MED_FLAG,
    ALLG_AIT_FLAG,
    ALLG_SCIT_FLAG,
    ALLG_SIGE_FLAG,
    ANAPH_EPI_FLAG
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
            CAST(co.cs_name AS VARCHAR) LIKE '%脱敏%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%过敏原免疫%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%特异性免疫治疗%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%AIT%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%脱敏%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%过敏原免疫%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%特异性免疫治疗%'
            OR CAST(co.cs_no AS VARCHAR) LIKE '%脱敏%'
        ) THEN 1 ELSE 0
    END) AS ALLG_AIT_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            (
                CAST(co.cs_name AS VARCHAR) LIKE '%皮下%'
                OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%皮下%'
                OR CAST(co.cs_name AS VARCHAR) LIKE '%SCIT%'
            ) AND (
                CAST(co.cs_name AS VARCHAR) LIKE '%脱敏%'
                OR CAST(co.cs_name AS VARCHAR) LIKE '%免疫治疗%'
                OR CAST(co.cs_name AS VARCHAR) LIKE '%过敏原%'
                OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%脱敏%'
                OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%免疫治疗%'
                OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%过敏原%'
            )
        ) THEN 1 ELSE 0
    END) AS ALLG_SCIT_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%IgE%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%免疫球蛋白E%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%过敏原检测%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%特异性Ig%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%sIgE%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%过敏原筛查%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%IgE%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%免疫球蛋白E%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%过敏原检测%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%特异性Ig%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%过敏原筛查%'
        ) THEN 1 ELSE 0
    END) AS ALLG_SIGE_FLAG,
    MAX(CASE
        WHEN co.cs_name IS NOT NULL AND (
            CAST(co.cs_name AS VARCHAR) LIKE '%肾上腺素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%肾上腺素%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%epinephrine%'
            OR CAST(co.cs_name AS VARCHAR) LIKE '%副肾素%'
            OR CAST(co.cli_order_item_content AS VARCHAR) LIKE '%副肾素%'
        ) THEN 1 ELSE 0
    END) AS ANAPH_EPI_FLAG
FROM tmp.tmp_immun_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ENCOUNTER_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.clinical_order_item co
    ON oe.encounter_id = co.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_immun_outp_qctag_enc_03_key
ON tmp.tmp_immun_outp_qctag_enc_03_order
(
    ENCOUNTER_ID
);

-- ============================================================
-- 04_emr：门诊病历标签（EMR_RECORD_FLAG）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_outp_qctag_enc_04_emr;

CREATE TABLE tmp.tmp_immun_outp_qctag_enc_04_emr
(
    ENCOUNTER_ID VARCHAR(64),
    EMR_RECORD_FLAG INT
);

INSERT INTO tmp.tmp_immun_outp_qctag_enc_04_emr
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
FROM tmp.tmp_immun_outp_qctag_enc_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ENCOUNTER_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.outpatient_record orc
    ON oe.encounter_id = orc.encounter_id
GROUP BY
    m.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_immun_outp_qctag_enc_04_key
ON tmp.tmp_immun_outp_qctag_enc_04_emr
(
    ENCOUNTER_ID
);

-- ============================================================
-- 99_final：最终汇总，字段严格对齐 public.IMMUN_OUTP_QCTAG_ENC
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_outp_qctag_enc_99_final;

CREATE TABLE tmp.tmp_immun_outp_qctag_enc_99_final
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
    IMMUN_DEPT_FLAG VARCHAR(8),
    ALLERGY_FLAG VARCHAR(8),
    ANAPH_FLAG VARCHAR(8),
    ALLG_AIT_FLAG VARCHAR(8),
    ALLG_SCIT_FLAG VARCHAR(8),
    ALLG_SADR_FLAG VARCHAR(8),
    ALLG_SIGE_FLAG VARCHAR(8),
    ANAPH_EPI_FLAG VARCHAR(8),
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

INSERT INTO tmp.tmp_immun_outp_qctag_enc_99_final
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
    IMMUN_DEPT_FLAG,
    ALLERGY_FLAG,
    ANAPH_FLAG,
    ALLG_AIT_FLAG,
    ALLG_SCIT_FLAG,
    ALLG_SADR_FLAG,
    ALLG_SIGE_FLAG,
    ANAPH_EPI_FLAG,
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
    CASE WHEN COALESCE(d.IMMUN_DEPT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS IMMUN_DEPT_FLAG,
    CASE WHEN COALESCE(d.ALLERGY_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ALLERGY_FLAG,
    CASE WHEN COALESCE(d.ANAPH_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ANAPH_FLAG,
    CASE WHEN COALESCE(d.ALLG_AIT_FLAG, 0) = 1 OR COALESCE(o.ALLG_AIT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ALLG_AIT_FLAG,
    CASE WHEN COALESCE(d.ALLG_SCIT_FLAG, 0) = 1 OR COALESCE(o.ALLG_SCIT_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ALLG_SCIT_FLAG,
    CASE WHEN COALESCE(d.ALLG_SADR_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ALLG_SADR_FLAG,
    CASE WHEN COALESCE(o.ALLG_SIGE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ALLG_SIGE_FLAG,
    CASE WHEN COALESCE(o.ANAPH_EPI_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS ANAPH_EPI_FLAG,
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
FROM tmp.tmp_immun_outp_qctag_enc_main m
INNER JOIN tmp.tmp_immun_outp_qctag_enc_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_immun_outp_qctag_enc_02_diag d
    ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_immun_outp_qctag_enc_03_order o
    ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_immun_outp_qctag_enc_04_emr e
    ON m.ENCOUNTER_ID = e.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_immun_outp_qctag_enc_99_key
ON tmp.tmp_immun_outp_qctag_enc_99_final
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

-- ============================================================
-- UPSERT：先删除再插入
-- ============================================================
DELETE FROM public.IMMUN_OUTP_QCTAG_ENC t
USING tmp.tmp_immun_outp_qctag_enc_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
    AND t.SYS_SOID = m.SYS_SOID
;

INSERT INTO public.IMMUN_OUTP_QCTAG_ENC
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
    IMMUN_DEPT_FLAG,
    ALLERGY_FLAG,
    ANAPH_FLAG,
    ALLG_AIT_FLAG,
    ALLG_SCIT_FLAG,
    ALLG_SADR_FLAG,
    ALLG_SIGE_FLAG,
    ANAPH_EPI_FLAG,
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
    f.IMMUN_DEPT_FLAG,
    f.ALLERGY_FLAG,
    f.ANAPH_FLAG,
    f.ALLG_AIT_FLAG,
    f.ALLG_SCIT_FLAG,
    f.ALLG_SADR_FLAG,
    f.ALLG_SIGE_FLAG,
    f.ANAPH_EPI_FLAG,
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
FROM tmp.tmp_immun_outp_qctag_enc_99_final f
;
