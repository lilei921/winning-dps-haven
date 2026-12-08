-- group: QC-急诊医学专业
-- job_id: 503268672719546368
-- job_name: ET_QCTAG_SEPSIS_60
-- job_update_time: 2026-06-25 21:41:21
-- exported_at: 2026-07-07T10:28:07
-- ============================================================
-- ET_QCTAG_SEPSIS 抽取脚本
-- 专业: 急诊医学专业
-- 目标表: public.ET_QCTAG_SEPSIS (急诊急救专项_脓毒性休克记录)
-- 数据源: HDW ods schema
-- 规则: 主临时表仅捕获增量重建 key；所有参与 ODS 表使用 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量。
-- EM ODS source profile (auto-detected at generation time)
-- profile_source: 172.16.7.163:5436/HOSPITAL_HDW_GA2601
--   ods_win60.cis_outpatient_encounter: no
--   ods_win60.emergency_outcome: no
--   ods_win60.cycle_emergency_rescue_status: yes
--   ods_win60.emg_emr_data_element: yes
--   ods_win60.emg_emr_set: yes
-- RESUS mapping mode: formal
-- ENCOUNTER visit_way: proxy, return_to: proxy
-- RESUS EMG flags: formal (join: emg_emr_data_element -> emg_emr_set -> encounter_id)
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_main;

CREATE TABLE tmp.tmp_et_qctag_sepsis_main
(
    ET_SEPSIS_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_et_qctag_sepsis_main
(
    ET_SEPSIS_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_SEPSIS_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_SEPSIS_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
INNER JOIN ods_win60.outpatient_record opr
    ON oe.encounter_id = opr.encounter_id
    AND oe.hospital_soid = opr.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    opr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_SEPSIS_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.diagnosis_encounter de
INNER JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
    AND de.hospital_soid = dp.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON de.encounter_id = oe.encounter_id
    AND de.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_SEPSIS_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.diagnosis_encounter de
INNER JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
    AND de.hospital_soid = dp.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON de.encounter_id = oe.encounter_id
    AND de.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_SEPSIS_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.clinical_order_item oi
INNER JOIN ods_win60.clinical_order co
    ON oi.cli_order_id = co.cli_order_id
    AND oi.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON co.encounter_id = oe.encounter_id
    AND co.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_SEPSIS_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.clinical_order_item oi
INNER JOIN ods_win60.clinical_order co
    ON oi.cli_order_id = co.cli_order_id
    AND oi.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON co.encounter_id = oe.encounter_id
    AND co.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_et_qctag_sepsis_main_key
ON tmp.tmp_et_qctag_sepsis_main
(
    ET_SEPSIS_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_02_order;

CREATE TABLE tmp.tmp_et_qctag_sepsis_02_order
(
    ET_SEPSIS_ID varchar(64),
    ANTIBIOTIC_USED_FLAG varchar(8),
    ANTIBIOTIC_AT timestamp,
    ANTIBIOTIC_1H_FLAG varchar(8)
);

INSERT INTO tmp.tmp_et_qctag_sepsis_02_order
(
    ET_SEPSIS_ID,
    ANTIBIOTIC_USED_FLAG,
    ANTIBIOTIC_AT,
    ANTIBIOTIC_1H_FLAG
)
SELECT
    m.ET_SEPSIS_ID,
    CASE WHEN MIN(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(抗菌|抗生素)' THEN COALESCE(co.prescribed_at, co.begin_at, oi.created_at) END) IS NOT NULL THEN '98175' ELSE '98176' END AS ANTIBIOTIC_USED_FLAG,
    MIN(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(抗菌|抗生素)' THEN COALESCE(co.prescribed_at, co.begin_at, oi.created_at) END) AS ANTIBIOTIC_AT,
    CASE WHEN MIN(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(抗菌|抗生素)' THEN COALESCE(co.prescribed_at, co.begin_at, oi.created_at) END) <= MIN(dx.SEPSIS_DIAG_AT) + INTERVAL '1 hour' THEN '98175' ELSE '98176' END AS ANTIBIOTIC_1H_FLAG
FROM tmp.tmp_et_qctag_sepsis_main m
LEFT JOIN (
    SELECT
        m2.ET_SEPSIS_ID,
        MIN(COALESCE(dp.diagnosis_date, dp.created_at, dp.modified_at)) AS SEPSIS_DIAG_AT
    FROM tmp.tmp_et_qctag_sepsis_main m2
    INNER JOIN (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
        hospital_area_id,
        CAST(hospital_area_id AS VARCHAR) AS hospital_area_id_text,
        person_id,
        patient_name,
        encounter_type_code,
        encounter_type_des,
        enc_dept_id,
        first_visited_dept_id,
        visited_dept_id,
        enc_dept_no,
        first_visited_dept_no,
        visited_dept_no,
        enc_dept_name,
        first_visited_dept_name,
        visited_dept_name,
        first_visited_at,
        last_finish_at,
        first_finish_at,
        first_visited_doctor_id,
        first_visited_doctor_no,
        first_visited_doctor_name,
        encounter_status,
        encounter_status_des,
        visited_at,
        scheduled_at,
        init_visit_flag,
        lake_del_flag,
        is_del,
        created_at,
        modified_at,
        lake_modified_at
    FROM ods_win60.outpatient_encounter
) oe2
        ON m2.ET_SEPSIS_ID = oe2.encounter_id_text
    INNER JOIN ods_win60.diagnosis_encounter de
        ON oe2.encounter_id = de.encounter_id
        AND oe2.hospital_soid = de.hospital_soid
    INNER JOIN ods_win60.diagnosis_principal dp
        ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
        AND de.hospital_soid = dp.hospital_soid
    WHERE
        oe2.encounter_type_code = 138139
    AND COALESCE(oe2.lake_del_flag, 0) = 0
    AND COALESCE(oe2.is_del, 0) = 0
        AND COALESCE(de.lake_del_flag, 0) = 0
        AND COALESCE(dp.lake_del_flag, 0) = 0
        AND dp.diagnosis_pri_sec_code = 432176
        AND (
    COALESCE(dp.diagnosis_no, '') LIKE 'A40%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'A41%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'R57%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'B37.7%'
)
    GROUP BY
        m2.ET_SEPSIS_ID
) dx
    ON m.ET_SEPSIS_ID = dx.ET_SEPSIS_ID
LEFT JOIN (
    SELECT
        cli_order_id,
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        prescribed_at,
        begin_at,
        lake_del_flag
    FROM ods_win60.clinical_order
) co
    ON m.ET_SEPSIS_ID = co.encounter_id_text
LEFT JOIN ods_win60.clinical_order_item oi
    ON co.cli_order_id = oi.cli_order_id
    AND co.hospital_soid = oi.hospital_soid
WHERE
    (co.cli_order_id IS NULL OR COALESCE(co.lake_del_flag, 0) = 0)
    AND (oi.cli_order_item_id IS NULL OR COALESCE(oi.lake_del_flag, 0) = 0)
GROUP BY
    m.ET_SEPSIS_ID
;

CREATE INDEX idx_tmp_et_qctag_sepsis_02_key
ON tmp.tmp_et_qctag_sepsis_02_order
(
    ET_SEPSIS_ID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_base;

CREATE TABLE tmp.tmp_et_qctag_sepsis_01_base
(
    ET_SEPSIS_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    SEPSIS_FLAG varchar(8),
    SEPSIS_DIAG_NO varchar(64),
    SEPSIS_DIAG_NAME varchar(128),
    SEPSIS_DIAG_AT TIMESTAMP,
    ANTIBIOTIC_USED_FLAG varchar(8),
    ANTIBIOTIC_AT TIMESTAMP,
    ANTIBIOTIC_1H_FLAG varchar(8),
    EICU_ADM_FLAG varchar(8),
    EICU_ADM_AT TIMESTAMP,
    DEATH_FLAG varchar(8),
    DEATH_AT TIMESTAMP,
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

INSERT INTO tmp.tmp_et_qctag_sepsis_01_base
(
    ET_SEPSIS_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    SEPSIS_FLAG,
    SEPSIS_DIAG_NO,
    SEPSIS_DIAG_NAME,
    SEPSIS_DIAG_AT,
    ANTIBIOTIC_USED_FLAG,
    ANTIBIOTIC_AT,
    ANTIBIOTIC_1H_FLAG,
    EICU_ADM_FLAG,
    EICU_ADM_AT,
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
    m.ET_SEPSIS_ID,
    m.ET_SEPSIS_ID AS ENCOUNTER_ID,
    '138139' AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(oe.enc_dept_id, oe.first_visited_dept_id, oe.visited_dept_id) AS VARCHAR) AS DEPARTMENT_ID,
    CAST(COALESCE(oe.enc_dept_no, oe.first_visited_dept_no, oe.visited_dept_no) AS VARCHAR) AS DEPARTMENT_NO,
    CAST(COALESCE(oe.enc_dept_name, oe.first_visited_dept_name, oe.visited_dept_name) AS VARCHAR) AS DEPARTMENT_NAME,
    CASE WHEN dp.diagnosis_no IS NOT NULL AND (
    COALESCE(dp.diagnosis_no, '') LIKE 'A40%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'A41%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'R57%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'B37.7%'
) THEN '98175' ELSE '98176' END AS SEPSIS_FLAG,
    CAST(dp.diagnosis_no AS VARCHAR) AS SEPSIS_DIAG_NO,
    CAST(COALESCE(dp.diagnosis_desc, dp.diagnosis_prefix_name, dp.diagnosis_suffix_name, dp.diagnosis_no) AS VARCHAR) AS SEPSIS_DIAG_NAME,
    COALESCE(dp.diagnosis_date, dp.created_at, dp.modified_at) AS SEPSIS_DIAG_AT,
    COALESCE(ord.ANTIBIOTIC_USED_FLAG, '98176') AS ANTIBIOTIC_USED_FLAG,
    ord.ANTIBIOTIC_AT,
    COALESCE(ord.ANTIBIOTIC_1H_FLAG, '98176') AS ANTIBIOTIC_1H_FLAG,
    '98176' AS EICU_ADM_FLAG,
    COALESCE(oe.first_visited_at, clock_timestamp()) AS EICU_ADM_AT,
    CASE WHEN LOWER(COALESCE(opr.outpatient_ret_des, '')) ~ '(死亡|死亡出|死亡转)' THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    CASE
        WHEN LOWER(COALESCE(opr.outpatient_ret_des, '')) ~ '(死亡|死亡出|死亡转)' THEN COALESCE(oe.last_finish_at, clock_timestamp())
        ELSE COALESCE(oe.last_finish_at, oe.first_finish_at, clock_timestamp())
    END AS DEATH_AT,
    CAST(COALESCE(oe.encounter_status_des, CAST(oe.encounter_status AS VARCHAR)) AS VARCHAR) AS CURRENT_STATUS,
    oe.hospital_area_id_text AS HOSPITAL_AREA_ID,
    oe.hospital_area_id_text AS HOSPITAL_AREA_NO,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(oe.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    COALESCE(oe.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(oe.modified_at, oe.lake_modified_at, clock_timestamp()) AS MODIFIED_AT,
    'ODS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(oe.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_et_qctag_sepsis_main m
INNER JOIN (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
        hospital_area_id,
        CAST(hospital_area_id AS VARCHAR) AS hospital_area_id_text,
        person_id,
        patient_name,
        encounter_type_code,
        encounter_type_des,
        enc_dept_id,
        first_visited_dept_id,
        visited_dept_id,
        enc_dept_no,
        first_visited_dept_no,
        visited_dept_no,
        enc_dept_name,
        first_visited_dept_name,
        visited_dept_name,
        first_visited_at,
        last_finish_at,
        first_finish_at,
        first_visited_doctor_id,
        first_visited_doctor_no,
        first_visited_doctor_name,
        encounter_status,
        encounter_status_des,
        visited_at,
        scheduled_at,
        init_visit_flag,
        lake_del_flag,
        is_del,
        created_at,
        modified_at,
        lake_modified_at
    FROM ods_win60.outpatient_encounter
) oe
    ON m.ET_SEPSIS_ID = oe.encounter_id_text
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.diagnosis_encounter de
    ON oe.encounter_id = de.encounter_id
    AND oe.hospital_soid = de.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
    AND de.hospital_soid = dp.hospital_soid
LEFT JOIN ods_win60.outpatient_record opr
    ON oe.encounter_id = opr.encounter_id
    AND oe.hospital_soid = opr.hospital_soid
LEFT JOIN tmp.tmp_et_qctag_sepsis_02_order ord
    ON m.ET_SEPSIS_ID = ord.ET_SEPSIS_ID
LEFT JOIN public.value_set enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
    oe.encounter_type_code = 138139
    AND COALESCE(oe.lake_del_flag, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND COALESCE(de.lake_del_flag, 0) = 0
    AND COALESCE(dp.lake_del_flag, 0) = 0
    AND dp.diagnosis_pri_sec_code = 432176
    AND (
    COALESCE(dp.diagnosis_no, '') LIKE 'A40%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'A41%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'R57%'
    OR COALESCE(dp.diagnosis_no, '') LIKE 'B37.7%'
)
    AND (opr.encounter_id IS NULL OR COALESCE(opr.lake_del_flag, 0) = 0)
;

CREATE INDEX idx_tmp_et_qctag_sepsis_01_key
ON tmp.tmp_et_qctag_sepsis_01_base
(
    ET_SEPSIS_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_99_final;

CREATE TABLE tmp.tmp_et_qctag_sepsis_99_final
(
    ET_SEPSIS_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    SEPSIS_FLAG varchar(8),
    SEPSIS_DIAG_NO varchar(64),
    SEPSIS_DIAG_NAME varchar(128),
    SEPSIS_DIAG_AT TIMESTAMP,
    ANTIBIOTIC_USED_FLAG varchar(8),
    ANTIBIOTIC_AT TIMESTAMP,
    ANTIBIOTIC_1H_FLAG varchar(8),
    EICU_ADM_FLAG varchar(8),
    EICU_ADM_AT TIMESTAMP,
    DEATH_FLAG varchar(8),
    DEATH_AT TIMESTAMP,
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

INSERT INTO tmp.tmp_et_qctag_sepsis_99_final
(
    ET_SEPSIS_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    SEPSIS_FLAG,
    SEPSIS_DIAG_NO,
    SEPSIS_DIAG_NAME,
    SEPSIS_DIAG_AT,
    ANTIBIOTIC_USED_FLAG,
    ANTIBIOTIC_AT,
    ANTIBIOTIC_1H_FLAG,
    EICU_ADM_FLAG,
    EICU_ADM_AT,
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
    b.ET_SEPSIS_ID AS ET_SEPSIS_ID, -- 脓毒性休克记录ID
    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.PERSON_ID AS PERSON_ID, -- 患者ID
    b.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    b.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    b.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    b.SEPSIS_FLAG AS SEPSIS_FLAG, -- 脓毒性休克标志，98175=是，98176=否
    b.SEPSIS_DIAG_NO AS SEPSIS_DIAG_NO, -- 脓毒性休克诊断编码
    b.SEPSIS_DIAG_NAME AS SEPSIS_DIAG_NAME, -- 脓毒性休克诊断名称
    b.SEPSIS_DIAG_AT AS SEPSIS_DIAG_AT, -- 脓毒性休克诊断时间
    b.ANTIBIOTIC_USED_FLAG AS ANTIBIOTIC_USED_FLAG, -- 抗菌药物使用标志，98175=是，98176=否
    b.ANTIBIOTIC_AT AS ANTIBIOTIC_AT, -- 抗菌药物使用时间
    b.ANTIBIOTIC_1H_FLAG AS ANTIBIOTIC_1H_FLAG, -- 1小时内使用抗菌药物标志，98175=是，98176=否
    b.EICU_ADM_FLAG AS EICU_ADM_FLAG, -- EICU收治标志，98175=是，98176=否
    b.EICU_ADM_AT AS EICU_ADM_AT, -- EICU收治时间
    b.DEATH_FLAG AS DEATH_FLAG, -- 死亡标志，98175=是，98176=否
    b.DEATH_AT AS DEATH_AT, -- 死亡时间
    b.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    b.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    b.SYS_SOID AS SYS_SOID, -- 系统SOID
    b.IS_DEL AS IS_DEL, -- 删除标志
    b.CREATED_AT AS CREATED_AT, -- 创建时间
    b.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    b.IS_SYNC AS IS_SYNC, -- 同步标志
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_et_qctag_sepsis_01_base b
;

DELETE FROM public.ET_QCTAG_SEPSIS t
USING tmp.tmp_et_qctag_sepsis_99_final f
WHERE
    t.ET_SEPSIS_ID = f.ET_SEPSIS_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.ET_QCTAG_SEPSIS
(
    ET_SEPSIS_ID, -- 脓毒性休克记录ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    DEPARTMENT_ID, -- 急诊科室ID
    DEPARTMENT_NO, -- 急诊科室编号
    DEPARTMENT_NAME, -- 急诊科室名称
    SEPSIS_FLAG, -- 脓毒性休克标志，98175=是，98176=否
    SEPSIS_DIAG_NO, -- 脓毒性休克诊断编码
    SEPSIS_DIAG_NAME, -- 脓毒性休克诊断名称
    SEPSIS_DIAG_AT, -- 脓毒性休克诊断时间
    ANTIBIOTIC_USED_FLAG, -- 抗菌药物使用标志，98175=是，98176=否
    ANTIBIOTIC_AT, -- 抗菌药物使用时间
    ANTIBIOTIC_1H_FLAG, -- 1小时内使用抗菌药物标志，98175=是，98176=否
    EICU_ADM_FLAG, -- EICU收治标志，98175=是，98176=否
    EICU_ADM_AT, -- EICU收治时间
    DEATH_FLAG, -- 死亡标志，98175=是，98176=否
    DEATH_AT, -- 死亡时间
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医院范围SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.ET_SEPSIS_ID AS ET_SEPSIS_ID, -- 脓毒性休克记录ID
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    f.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    f.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    f.SEPSIS_FLAG AS SEPSIS_FLAG, -- 脓毒性休克标志，98175=是，98176=否
    f.SEPSIS_DIAG_NO AS SEPSIS_DIAG_NO, -- 脓毒性休克诊断编码
    f.SEPSIS_DIAG_NAME AS SEPSIS_DIAG_NAME, -- 脓毒性休克诊断名称
    f.SEPSIS_DIAG_AT AS SEPSIS_DIAG_AT, -- 脓毒性休克诊断时间
    f.ANTIBIOTIC_USED_FLAG AS ANTIBIOTIC_USED_FLAG, -- 抗菌药物使用标志，98175=是，98176=否
    f.ANTIBIOTIC_AT AS ANTIBIOTIC_AT, -- 抗菌药物使用时间
    f.ANTIBIOTIC_1H_FLAG AS ANTIBIOTIC_1H_FLAG, -- 1小时内使用抗菌药物标志，98175=是，98176=否
    f.EICU_ADM_FLAG AS EICU_ADM_FLAG, -- EICU收治标志，98175=是，98176=否
    f.EICU_ADM_AT AS EICU_ADM_AT, -- EICU收治时间
    f.DEATH_FLAG AS DEATH_FLAG, -- 死亡标志，98175=是，98176=否
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_et_qctag_sepsis_99_final f
;

