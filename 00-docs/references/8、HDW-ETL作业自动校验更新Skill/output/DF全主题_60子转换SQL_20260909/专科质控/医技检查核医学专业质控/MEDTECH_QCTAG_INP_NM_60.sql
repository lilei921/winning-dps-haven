-- ============================================================
-- MEDTECH_QCTAG_INP_NM 核医学专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_QCTAG_INP_NM
-- 源库: HDW source schema 按最新 ODS 域路由
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是、98176=否 输出，不使用病案表和旧增量参数
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_key;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_key
(
    encounter_id numeric,
    encounter_id_text varchar(64),
    person_id_text varchar(64)
);

INSERT INTO tmp.tmp_medtech_qctag_inp_nm_key
(
    encounter_id,
    encounter_id_text,
    person_id_text
)
SELECT
    ie.encounter_id,
    CAST(ie.encounter_id AS varchar) AS encounter_id_text,
    CAST(ie.person_id AS varchar) AS person_id_text
FROM ods_win60.inpatient_encounter ie
WHERE
    ie.lake_del_flag = 0
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_main;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_main
(
    encounter_id numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_medtech_qctag_inp_nm_main
(
    encounter_id,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    ie.encounter_id,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND ie.lake_del_flag = 0
UNION
SELECT DISTINCT
    ie.encounter_id,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND ie.lake_del_flag = 0
    AND dx.lake_del_flag = 0
UNION
SELECT DISTINCT
    ie.encounter_id,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
    ON ie.encounter_id = o.encounter_id
INNER JOIN ods_win60.inp_cli_order_item oi
    ON o.cli_order_id = oi.cli_order_id
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    (
        o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND ie.lake_del_flag = 0
    AND o.lake_del_flag = 0
    AND oi.lake_del_flag = 0
UNION
SELECT DISTINCT
    ie.encounter_id,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND ie.lake_del_flag = 0
    AND ec.lake_del_flag = 0
UNION
SELECT DISTINCT
    ek.encounter_id,
    'WIN60' AS SYS_SOID,
    '1' AS HOSP_SCOPE_SOID
FROM tmp.tmp_medtech_qctag_inp_nm_key ek
INNER JOIN ods_wn_lis.lis_list ll
    ON ll.cureno = ek.encounter_id_text
INNER JOIN ods_wn_lis.lis_result lr
    ON ll.hospitalcode = lr.hospitalcode
    AND ll.applyno = lr.applyno
WHERE
    (
        ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND ll.lake_del_flag = 0
    AND lr.lake_del_flag = 0
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_01_primary_diag;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_01_primary_diag
(
    encounter_id numeric,
    diagnosis_no varchar(64),
    diagnosis_name varchar(128)
);

INSERT INTO tmp.tmp_medtech_qctag_inp_nm_01_primary_diag
(
    encounter_id,
    diagnosis_no,
    diagnosis_name
)
SELECT DISTINCT ON (m.encounter_id)
    m.encounter_id,
    dx.diagnosis_no,
    dx.diagnosis_desc AS diagnosis_name
FROM tmp.tmp_medtech_qctag_inp_nm_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON dx.encounter_id = m.encounter_id
WHERE
    dx.lake_del_flag = 0
    AND dx.diagnosis_pri_sec_code = 98451
ORDER BY
    m.encounter_id,
    dx.seq_no,
    dx.diagnosis_date
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_02_i131_order;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_02_i131_order
(
    encounter_id numeric,
    i131_at timestamp
);

INSERT INTO tmp.tmp_medtech_qctag_inp_nm_02_i131_order
(
    encounter_id,
    i131_at
)
SELECT
    m.encounter_id,
    MIN(COALESCE(o.start_at, o.prescribed_at, oi.created_at, o.created_at)) AS i131_at
FROM tmp.tmp_medtech_qctag_inp_nm_main m
INNER JOIN ods_win60.inp_cli_order o
    ON o.encounter_id = m.encounter_id
INNER JOIN ods_win60.inp_cli_order_item oi
    ON o.cli_order_id = oi.cli_order_id
WHERE
    o.lake_del_flag = 0
    AND oi.lake_del_flag = 0
    AND LOWER(COALESCE(oi.order_item_content, '')) ~ '(131i|i-131|碘131|131碘|放射性碘)'
GROUP BY
    m.encounter_id
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_03_emr;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_03_emr
(
    encounter_id numeric,
    emr_text text
);

INSERT INTO tmp.tmp_medtech_qctag_inp_nm_03_emr
(
    encounter_id,
    emr_text
)
SELECT
    m.encounter_id,
    LOWER(STRING_AGG(COALESCE(ec.inp_emr_content_plain_text, ''), ' ')) AS emr_text
FROM tmp.tmp_medtech_qctag_inp_nm_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ec.encounter_id = m.encounter_id
WHERE
    ec.lake_del_flag = 0
    AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '(甲状腺|乳头状癌|滤泡状癌|分化型|131I|碘131|TSH|促甲状腺激素)'
GROUP BY
    m.encounter_id
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_04_tsh;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_04_tsh
(
    encounter_id numeric,
    tsh_qualified integer
);

INSERT INTO tmp.tmp_medtech_qctag_inp_nm_04_tsh
(
    encounter_id,
    tsh_qualified
)
SELECT
    m.encounter_id,
    MAX(CASE WHEN lr.resultvalue > 30 THEN 1 ELSE 0 END) AS tsh_qualified
FROM tmp.tmp_medtech_qctag_inp_nm_main m
INNER JOIN tmp.tmp_medtech_qctag_inp_nm_key ek
    ON ek.encounter_id = m.encounter_id
INNER JOIN tmp.tmp_medtech_qctag_inp_nm_02_i131_order i131
    ON i131.encounter_id = m.encounter_id
INNER JOIN ods_wn_lis.lis_list ll
    ON ll.cureno = ek.encounter_id_text
INNER JOIN ods_wn_lis.lis_result lr
    ON ll.hospitalcode = lr.hospitalcode
    AND ll.applyno = lr.applyno
WHERE
    ll.lake_del_flag = 0
    AND lr.lake_del_flag = 0
    AND LOWER(COALESCE(lr.itemname, '') || ' ' || COALESCE(lr.itemcode, '') || ' ' || COALESCE(ll.examname, '')) ~ '(tsh|促甲状腺激素)'
    AND COALESCE(lr.resulttime, ll.reporttime, ll.pubdatetime, ll.exectime) <= i131.i131_at
GROUP BY
    m.encounter_id
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_99_final;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    RECORD_AT timestamp,
    DISCHARGE_AT timestamp,
    DISCH_DEPT_ID varchar(64),
    DISCH_DEPT_NO varchar(32),
    DISCH_DEPT_NAME varchar(64),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    NM_THY_MALIGN_PRIM_DX_FLAG varchar(8),
    NM_THY_DTC_CA_FLAG varchar(8),
    NM_I131_TREAT_FLAG varchar(8),
    NM_I131_PRE_TSH_QUAL_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_medtech_qctag_inp_nm_99_final
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS varchar) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS varchar) AS PERSON_ID,
    CAST(ie.full_name AS varchar) AS FULL_NAME,
    CAST(ie.birth_date AS date) AS BIRTH_DATE,
    CAST(ie.gender_code AS varchar) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(ie.discharged_from_hospital_at, ie.modified_at, ie.created_at) AS RECORD_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.current_dept_id AS varchar) AS DISCH_DEPT_ID,
    CAST(ie.current_dept_no AS varchar) AS DISCH_DEPT_NO,
    CAST(ie.current_dept_name AS varchar) AS DISCH_DEPT_NAME,
    CAST(dx.diagnosis_no AS varchar) AS PRIMARY_DIAG_NO,
    CAST(dx.diagnosis_name AS varchar) AS PRIMARY_DIAG_NAME,
    CASE WHEN COALESCE(dx.diagnosis_no, '') LIKE 'C73%' OR COALESCE(dx.diagnosis_name, '') LIKE '%甲状腺恶性肿瘤%' THEN '98175' ELSE '98176' END AS NM_THY_MALIGN_PRIM_DX_FLAG,
    CASE WHEN (COALESCE(dx.diagnosis_no, '') LIKE 'C73%' OR COALESCE(dx.diagnosis_name, '') LIKE '%甲状腺恶性肿瘤%') AND LOWER(COALESCE(dx.diagnosis_name, '') || ' ' || COALESCE(emr.emr_text, '')) ~ '(分化型|乳头状癌|滤泡状癌)' AND LOWER(COALESCE(dx.diagnosis_name, '') || ' ' || COALESCE(emr.emr_text, '')) !~ '(未分化|间变|髓样)' THEN '98175' ELSE '98176' END AS NM_THY_DTC_CA_FLAG,
    CASE WHEN i131.encounter_id IS NOT NULL THEN '98175' ELSE '98176' END AS NM_I131_TREAT_FLAG,
    CASE WHEN COALESCE(tsh.tsh_qualified, 0) = 1 THEN '98175' ELSE '98176' END AS NM_I131_PRE_TSH_QUAL_FLAG,
    CAST(COALESCE(ie.is_del, 0) AS varchar) AS CURRENT_STATUS,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id, '1') AS varchar) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(ie.is_del, 0) AS smallint) AS IS_DEL,
    ie.created_at AS CREATED_AT,
    COALESCE(ie.modified_at, clock_timestamp()) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS varchar) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS varchar) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_medtech_qctag_inp_nm_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON ie.encounter_id = m.encounter_id
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
LEFT JOIN tmp.tmp_medtech_qctag_inp_nm_01_primary_diag dx
    ON dx.encounter_id = m.encounter_id
LEFT JOIN tmp.tmp_medtech_qctag_inp_nm_02_i131_order i131
    ON i131.encounter_id = m.encounter_id
LEFT JOIN tmp.tmp_medtech_qctag_inp_nm_03_emr emr
    ON emr.encounter_id = m.encounter_id
LEFT JOIN tmp.tmp_medtech_qctag_inp_nm_04_tsh tsh
    ON tsh.encounter_id = m.encounter_id
WHERE
    COALESCE(dx.diagnosis_no, '') LIKE 'C73%'
    OR COALESCE(dx.diagnosis_name, '') LIKE '%甲状腺恶性肿瘤%'
    OR i131.encounter_id IS NOT NULL
;

DELETE FROM public.MEDTECH_QCTAG_INP_NM a
USING tmp.tmp_medtech_qctag_inp_nm_99_final b
WHERE
    a.ENCOUNTER_ID = b.ENCOUNTER_ID
    AND a.SYS_SOID = b.SYS_SOID
    AND a.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
;

INSERT INTO public.MEDTECH_QCTAG_INP_NM (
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
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    NM_THY_MALIGN_PRIM_DX_FLAG,
    NM_THY_DTC_CA_FLAG,
    NM_I131_TREAT_FLAG,
    NM_I131_PRE_TSH_QUAL_FLAG,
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
    a.ENCOUNTER_ID,
    a.ENCOUNTER_TYPE_CODE,
    a.ENCOUNTER_TYPE_NO,
    a.ENCOUNTER_TYPE_NAME,
    a.PERSON_ID,
    a.FULL_NAME,
    a.BIRTH_DATE,
    a.GENDER_CODE,
    a.GENDER_NO,
    a.GENDER_NAME,
    a.RECORD_AT,
    a.DISCHARGE_AT,
    a.DISCH_DEPT_ID,
    a.DISCH_DEPT_NO,
    a.DISCH_DEPT_NAME,
    a.PRIMARY_DIAG_NO,
    a.PRIMARY_DIAG_NAME,
    a.NM_THY_MALIGN_PRIM_DX_FLAG,
    a.NM_THY_DTC_CA_FLAG,
    a.NM_I131_TREAT_FLAG,
    a.NM_I131_PRE_TSH_QUAL_FLAG,
    a.CURRENT_STATUS,
    a.HOSP_SCOPE_SOID,
    a.HOSPITAL_SOID,
    a.SYS_SOID,
    a.IS_DEL,
    a.CREATED_AT,
    a.MODIFIED_AT,
    a.SYS_DATA_SOURCE,
    a.IS_SYNC,
    a.LOCAL_CREATED_AT,
    a.LOCAL_MODIFIED_AT,
    a.SOURCE_TABLE_CREATED_AT,
    a.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_medtech_qctag_inp_nm_99_final a
;
