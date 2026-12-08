-- group: QC-急诊医学专业
-- job_id: 503269254687614976
-- job_name: ET_QCTAG_TRAUMA_60
-- job_update_time: 2026-06-26 15:42:24
-- exported_at: 2026-07-07T10:28:06
-- ============================================================
-- ET_QCTAG_TRAUMA 抽取脚本
-- 专业: 急诊医学专业
-- 目标表: public.ET_QCTAG_TRAUMA (急诊急救专项_急诊创伤记录)
-- 数据源: HDW ods_win60 schema
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是、98176=否 输出。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_main;

CREATE TABLE tmp.tmp_et_qctag_trauma_main
(
    ET_TRAUMA_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_et_qctag_trauma_main
(
    ET_TRAUMA_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_TRAUMA_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_TRAUMA_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_record opr
INNER JOIN ods_win60.outpatient_encounter oe
    ON opr.encounter_id = oe.encounter_id
    AND opr.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE opr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_TRAUMA_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.diagnosis_encounter de
INNER JOIN ods_win60.outpatient_encounter oe
    ON de.encounter_id = oe.encounter_id
    AND de.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_TRAUMA_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.diagnosis_principal dp
INNER JOIN ods_win60.diagnosis_encounter de
    ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
    AND dp.hospital_soid = de.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON de.encounter_id = oe.encounter_id
    AND de.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_TRAUMA_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.clinical_order co
INNER JOIN ods_win60.outpatient_encounter oe
    ON co.encounter_id = oe.encounter_id
    AND co.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_TRAUMA_ID,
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
    AND org.is_del = '0'
WHERE oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ET_TRAUMA_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outp_emr_section sec
INNER JOIN ods_win60.emr_set es
    ON sec.emr_id = es.emr_id
    AND sec.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON es.encounter_id = oe.encounter_id
    AND es.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_et_qctag_trauma_main_key
ON tmp.tmp_et_qctag_trauma_main
(
    ET_TRAUMA_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_02_diag;

CREATE TABLE tmp.tmp_et_qctag_trauma_02_diag
(
    ET_TRAUMA_ID varchar(64),
    TRAUMA_FLAG varchar(8),
    DIAGNOSIS_NO varchar(64),
    DIAGNOSIS_DESC varchar(256)
);

INSERT INTO tmp.tmp_et_qctag_trauma_02_diag
(
    ET_TRAUMA_ID,
    TRAUMA_FLAG,
    DIAGNOSIS_NO,
    DIAGNOSIS_DESC
)
SELECT
    m.ET_TRAUMA_ID,
    CASE
        WHEN MAX(CASE WHEN COALESCE(dp.diagnosis_no, '') LIKE 'S%' OR COALESCE(dp.diagnosis_no, '') LIKE 'T%' THEN 1 ELSE 0 END) = 1
        THEN '98175'
        ELSE '98176'
    END AS TRAUMA_FLAG,
    MAX(dp.diagnosis_no) AS DIAGNOSIS_NO,
    MAX(dp.diagnosis_desc) AS DIAGNOSIS_DESC
FROM tmp.tmp_et_qctag_trauma_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ET_TRAUMA_ID = CAST(oe.encounter_id AS VARCHAR)
INNER JOIN ods_win60.diagnosis_encounter de
    ON oe.encounter_id = de.encounter_id
    AND oe.hospital_soid = de.hospital_soid
INNER JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
    AND de.hospital_soid = dp.hospital_soid
WHERE
    COALESCE(de.lake_del_flag, 0) = 0
    AND COALESCE(dp.lake_del_flag, 0) = 0
    AND dp.diagnosis_pri_sec_code = 432176
GROUP BY
    m.ET_TRAUMA_ID
;

CREATE INDEX idx_tmp_et_qctag_trauma_02_diag_key
ON tmp.tmp_et_qctag_trauma_02_diag
(
    ET_TRAUMA_ID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_03_eval;

CREATE TABLE tmp.tmp_et_qctag_trauma_03_eval
(
    ET_TRAUMA_ID varchar(64),
    TRAUMA_EVAL_FLAG varchar(8),
    TRAUMA_EVAL_SCORE numeric(9,2),
    SEV_TRAUMA_TEXT_FLAG varchar(8)
);

INSERT INTO tmp.tmp_et_qctag_trauma_03_eval
(
    ET_TRAUMA_ID,
    TRAUMA_EVAL_FLAG,
    TRAUMA_EVAL_SCORE,
    SEV_TRAUMA_TEXT_FLAG
)
SELECT
    m.ET_TRAUMA_ID,
    CASE
        WHEN MAX(CASE WHEN LOWER(COALESCE(sec.emr_section_plain_text, '') || ' ' || COALESCE(sec.emr_section_display_name, '') || ' ' || COALESCE(sec.emr_section_name, '')) ~ '(rts|ais|iss)' THEN 1 ELSE 0 END) = 1
        THEN '98175'
        ELSE '98176'
    END AS TRAUMA_EVAL_FLAG,
    CAST(MAX(
        CASE
            WHEN LOWER(COALESCE(sec.emr_section_plain_text, '') || ' ' || COALESCE(sec.emr_section_display_name, '') || ' ' || COALESCE(sec.emr_section_name, '')) ~ 'iss[^0-9]*([0-9]+(\.[0-9]+)?)'
            THEN CAST(NULLIF(SUBSTRING(LOWER(COALESCE(sec.emr_section_plain_text, '') || ' ' || COALESCE(sec.emr_section_display_name, '') || ' ' || COALESCE(sec.emr_section_name, '')) FROM 'iss[^0-9]*([0-9]+(\.[0-9]+)?)'), '') AS NUMERIC(9,2))
        END
    ) AS NUMERIC(9,2)) AS TRAUMA_EVAL_SCORE,
    CASE
        WHEN MAX(CASE WHEN COALESCE(sec.emr_section_plain_text, '') || ' ' || COALESCE(sec.emr_section_display_name, '') || ' ' || COALESCE(sec.emr_section_name, '') ~ '(严重创伤|严重损伤)' THEN 1 ELSE 0 END) = 1
        THEN '98175'
        ELSE '98176'
    END AS SEV_TRAUMA_TEXT_FLAG
FROM tmp.tmp_et_qctag_trauma_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ET_TRAUMA_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.emr_set es
    ON es.encounter_id = oe.encounter_id
    AND es.hospital_soid = oe.hospital_soid
    AND COALESCE(es.lake_del_flag, 0) = 0
LEFT JOIN ods_win60.outp_emr_section sec
    ON sec.emr_id = es.emr_id
    AND sec.hospital_soid = es.hospital_soid
    AND COALESCE(sec.lake_del_flag, 0) = 0
WHERE
    oe.encounter_type_code = 138139
    AND COALESCE(oe.lake_del_flag, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
GROUP BY
    m.ET_TRAUMA_ID
;

CREATE INDEX idx_tmp_et_qctag_trauma_03_eval_key
ON tmp.tmp_et_qctag_trauma_03_eval
(
    ET_TRAUMA_ID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_04_surg;

CREATE TABLE tmp.tmp_et_qctag_trauma_04_surg
(
    ET_TRAUMA_ID varchar(64),
    SURG_FLAG varchar(8),
    SURGERY_AT TIMESTAMP
);

INSERT INTO tmp.tmp_et_qctag_trauma_04_surg
(
    ET_TRAUMA_ID,
    SURG_FLAG,
    SURGERY_AT
)
SELECT
    m.ET_TRAUMA_ID,
    CASE WHEN COUNT(1) > 0 THEN '98175' ELSE '98176' END AS SURG_FLAG,
    MIN(COALESCE(co.prescribed_at, co.begin_at, oi.created_at)) AS SURGERY_AT
FROM tmp.tmp_et_qctag_trauma_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ET_TRAUMA_ID = CAST(oe.encounter_id AS VARCHAR)
INNER JOIN ods_win60.clinical_order co
    ON co.encounter_id = oe.encounter_id
    AND co.hospital_soid = oe.hospital_soid
INNER JOIN ods_win60.clinical_order_item oi
    ON oi.cli_order_id = co.cli_order_id
    AND oi.hospital_soid = co.hospital_soid
WHERE
    COALESCE(co.lake_del_flag, 0) = 0
    AND COALESCE(oi.lake_del_flag, 0) = 0
    AND COALESCE(oi.cli_order_item_content, '') ~ '(清创|缝合|切开|引流|手术)'
GROUP BY
    m.ET_TRAUMA_ID
;

CREATE INDEX idx_tmp_et_qctag_trauma_04_surg_key
ON tmp.tmp_et_qctag_trauma_04_surg
(
    ET_TRAUMA_ID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_base;

CREATE TABLE tmp.tmp_et_qctag_trauma_01_base
(
    ET_TRAUMA_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    TRAUMA_FLAG varchar(8),
    TRAUMA_ADM_AT TIMESTAMP,
    TRAUMA_EVAL_FLAG varchar(8),
    TRAUMA_EVAL_SCORE numeric(9,2),
    SEV_TRAUMA_FLAG varchar(8),
    SURG_FLAG varchar(8),
    SEV_TRAUMA_SURG_FLAG varchar(8),
    SURGERY_AT TIMESTAMP,
    TRAUMA_ADM_TO_SURG_MIN numeric(9,2),
    SURVIVE_24H_FLAG varchar(8),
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

INSERT INTO tmp.tmp_et_qctag_trauma_01_base
(
    ET_TRAUMA_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    TRAUMA_FLAG,
    TRAUMA_ADM_AT,
    TRAUMA_EVAL_FLAG,
    TRAUMA_EVAL_SCORE,
    SEV_TRAUMA_FLAG,
    SURG_FLAG,
    SEV_TRAUMA_SURG_FLAG,
    SURGERY_AT,
    TRAUMA_ADM_TO_SURG_MIN,
    SURVIVE_24H_FLAG,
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
    m.ET_TRAUMA_ID AS ET_TRAUMA_ID,
    m.ET_TRAUMA_ID AS ENCOUNTER_ID,
    CAST(oe.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(oe.enc_dept_id, oe.first_visited_dept_id, oe.visited_dept_id) AS VARCHAR) AS DEPARTMENT_ID,
    CAST(COALESCE(oe.enc_dept_no, oe.first_visited_dept_no, oe.visited_dept_no) AS VARCHAR) AS DEPARTMENT_NO,
    CAST(COALESCE(oe.enc_dept_name, oe.first_visited_dept_name, oe.visited_dept_name) AS VARCHAR) AS DEPARTMENT_NAME,
    COALESCE(diag.TRAUMA_FLAG, '98176') AS TRAUMA_FLAG,
    COALESCE(oe.first_visited_at, oe.visited_at, oe.scheduled_at) AS TRAUMA_ADM_AT,
    COALESCE(ev.TRAUMA_EVAL_FLAG, '98176') AS TRAUMA_EVAL_FLAG,
    COALESCE(ev.TRAUMA_EVAL_SCORE, CAST(0 AS NUMERIC(9,2))) AS TRAUMA_EVAL_SCORE,
    CASE
        WHEN COALESCE(diag.TRAUMA_FLAG, '98176') = '98175'
            AND (COALESCE(ev.TRAUMA_EVAL_SCORE, 0) >= 16 OR COALESCE(ev.SEV_TRAUMA_TEXT_FLAG, '98176') = '98175')
        THEN '98175'
        ELSE '98176'
    END AS SEV_TRAUMA_FLAG,
    COALESCE(surg.SURG_FLAG, '98176') AS SURG_FLAG,
    CASE
        WHEN COALESCE(diag.TRAUMA_FLAG, '98176') = '98175'
            AND COALESCE(surg.SURG_FLAG, '98176') = '98175'
        THEN '98175'
        ELSE '98176'
    END AS SEV_TRAUMA_SURG_FLAG,
    surg.SURGERY_AT AS SURGERY_AT,
    CAST(
        CASE
            WHEN surg.SURGERY_AT IS NOT NULL
                AND COALESCE(oe.first_visited_at, oe.visited_at, oe.scheduled_at) IS NOT NULL
            THEN EXTRACT(EPOCH FROM (surg.SURGERY_AT - COALESCE(oe.first_visited_at, oe.visited_at, oe.scheduled_at))) / 60.0
            ELSE 0
        END AS NUMERIC(9,2)
    ) AS TRAUMA_ADM_TO_SURG_MIN,
    CASE
        WHEN COALESCE(oe.last_finish_at, oe.first_finish_at) >= COALESCE(oe.first_visited_at, oe.visited_at, oe.scheduled_at) + INTERVAL '24 hours'
        THEN '98175'
        ELSE '98176'
    END AS SURVIVE_24H_FLAG,
    CAST(COALESCE(oe.encounter_status_des, CAST(oe.encounter_status AS VARCHAR)) AS VARCHAR) AS CURRENT_STATUS,
    CAST(oe.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(oe.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(oe.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    COALESCE(oe.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(oe.modified_at, oe.lake_modified_at, clock_timestamp()) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(oe.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_et_qctag_trauma_main m
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.ET_TRAUMA_ID = CAST(oe.encounter_id AS VARCHAR)
LEFT JOIN tmp.tmp_et_qctag_trauma_02_diag diag
    ON m.ET_TRAUMA_ID = diag.ET_TRAUMA_ID
LEFT JOIN tmp.tmp_et_qctag_trauma_03_eval ev
    ON m.ET_TRAUMA_ID = ev.ET_TRAUMA_ID
LEFT JOIN tmp.tmp_et_qctag_trauma_04_surg surg
    ON m.ET_TRAUMA_ID = surg.ET_TRAUMA_ID
LEFT JOIN public.value_set enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
    AND enc_type_vs.is_del = '0'
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    oe.encounter_type_code = 138139
    AND COALESCE(oe.lake_del_flag, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND COALESCE(diag.TRAUMA_FLAG, '98176') = '98175'
;

CREATE INDEX idx_tmp_et_qctag_trauma_01_key
ON tmp.tmp_et_qctag_trauma_01_base
(
    ET_TRAUMA_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_99_final;

CREATE TABLE tmp.tmp_et_qctag_trauma_99_final
(
    ET_TRAUMA_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    TRAUMA_FLAG varchar(8),
    TRAUMA_ADM_AT TIMESTAMP,
    TRAUMA_EVAL_FLAG varchar(8),
    TRAUMA_EVAL_SCORE numeric(9,2),
    SEV_TRAUMA_FLAG varchar(8),
    SURG_FLAG varchar(8),
    SEV_TRAUMA_SURG_FLAG varchar(8),
    SURGERY_AT TIMESTAMP,
    TRAUMA_ADM_TO_SURG_MIN numeric(9,2),
    SURVIVE_24H_FLAG varchar(8),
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

INSERT INTO tmp.tmp_et_qctag_trauma_99_final
(
    ET_TRAUMA_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    TRAUMA_FLAG,
    TRAUMA_ADM_AT,
    TRAUMA_EVAL_FLAG,
    TRAUMA_EVAL_SCORE,
    SEV_TRAUMA_FLAG,
    SURG_FLAG,
    SEV_TRAUMA_SURG_FLAG,
    SURGERY_AT,
    TRAUMA_ADM_TO_SURG_MIN,
    SURVIVE_24H_FLAG,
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
    b.ET_TRAUMA_ID AS ET_TRAUMA_ID,
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    b.PERSON_ID AS PERSON_ID,
    b.DEPARTMENT_ID AS DEPARTMENT_ID,
    b.DEPARTMENT_NO AS DEPARTMENT_NO,
    b.DEPARTMENT_NAME AS DEPARTMENT_NAME,
    b.TRAUMA_FLAG AS TRAUMA_FLAG,
    b.TRAUMA_ADM_AT AS TRAUMA_ADM_AT,
    b.TRAUMA_EVAL_FLAG AS TRAUMA_EVAL_FLAG,
    b.TRAUMA_EVAL_SCORE AS TRAUMA_EVAL_SCORE,
    b.SEV_TRAUMA_FLAG AS SEV_TRAUMA_FLAG,
    b.SURG_FLAG AS SURG_FLAG,
    b.SEV_TRAUMA_SURG_FLAG AS SEV_TRAUMA_SURG_FLAG,
    b.SURGERY_AT AS SURGERY_AT,
    b.TRAUMA_ADM_TO_SURG_MIN AS TRAUMA_ADM_TO_SURG_MIN,
    b.SURVIVE_24H_FLAG AS SURVIVE_24H_FLAG,
    b.CURRENT_STATUS AS CURRENT_STATUS,
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID AS HOSPITAL_SOID,
    b.SYS_SOID AS SYS_SOID,
    b.IS_DEL AS IS_DEL,
    b.CREATED_AT AS CREATED_AT,
    b.MODIFIED_AT AS MODIFIED_AT,
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    b.IS_SYNC AS IS_SYNC,
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_et_qctag_trauma_01_base b
;

DELETE FROM public.ET_QCTAG_TRAUMA t
USING tmp.tmp_et_qctag_trauma_99_final f
WHERE
    t.ET_TRAUMA_ID = f.ET_TRAUMA_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.ET_QCTAG_TRAUMA
(
    ET_TRAUMA_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    TRAUMA_FLAG,
    TRAUMA_ADM_AT,
    TRAUMA_EVAL_FLAG,
    TRAUMA_EVAL_SCORE,
    SEV_TRAUMA_FLAG,
    SURG_FLAG,
    SEV_TRAUMA_SURG_FLAG,
    SURGERY_AT,
    TRAUMA_ADM_TO_SURG_MIN,
    SURVIVE_24H_FLAG,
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
    f.ET_TRAUMA_ID AS ET_TRAUMA_ID,
    f.ENCOUNTER_ID AS ENCOUNTER_ID,
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    f.PERSON_ID AS PERSON_ID,
    f.DEPARTMENT_ID AS DEPARTMENT_ID,
    f.DEPARTMENT_NO AS DEPARTMENT_NO,
    f.DEPARTMENT_NAME AS DEPARTMENT_NAME,
    f.TRAUMA_FLAG AS TRAUMA_FLAG,
    f.TRAUMA_ADM_AT AS TRAUMA_ADM_AT,
    f.TRAUMA_EVAL_FLAG AS TRAUMA_EVAL_FLAG,
    f.TRAUMA_EVAL_SCORE AS TRAUMA_EVAL_SCORE,
    f.SEV_TRAUMA_FLAG AS SEV_TRAUMA_FLAG,
    f.SURG_FLAG AS SURG_FLAG,
    f.SEV_TRAUMA_SURG_FLAG AS SEV_TRAUMA_SURG_FLAG,
    f.SURGERY_AT AS SURGERY_AT,
    f.TRAUMA_ADM_TO_SURG_MIN AS TRAUMA_ADM_TO_SURG_MIN,
    f.SURVIVE_24H_FLAG AS SURVIVE_24H_FLAG,
    f.CURRENT_STATUS AS CURRENT_STATUS,
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    f.HOSPITAL_SOID AS HOSPITAL_SOID,
    f.SYS_SOID AS SYS_SOID,
    f.IS_DEL AS IS_DEL,
    f.CREATED_AT AS CREATED_AT,
    f.MODIFIED_AT AS MODIFIED_AT,
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    f.IS_SYNC AS IS_SYNC,
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_et_qctag_trauma_99_final f
;

