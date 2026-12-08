-- ============================================================
-- MEDTECH_QCTAG_RPT_NM 核医学专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_QCTAG_RPT_NM
-- 源库: HDW source schema 按最新 ODS 域路由
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是、98176=否 输出，不使用病案表和旧增量参数
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_main;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_main
(
    exam_report_id numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_main
(
    exam_report_id,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    r.exam_report_id,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID
FROM ods_win60.exam_report r
INNER JOIN ods_win60.exam_task t
    ON r.exam_task_id = t.exam_task_id
LEFT JOIN ods_win60.exam_encounter e
    ON t.exam_encounter_id = e.exam_encounter_id
LEFT JOIN ods_win60.exam_critical_values cv
    ON t.exam_task_id = cv.exam_task_id
LEFT JOIN public.basedata_organization org
    ON CAST(t.hospital_soid AS VARCHAR) = org.code
WHERE
    (
        r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR cv.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND r.lake_del_flag = 0
    AND (t.lake_del_flag = 0 OR t.exam_task_id IS NULL)
    AND (e.lake_del_flag = 0 OR e.exam_encounter_id IS NULL)
    AND (cv.lake_del_flag = 0 OR cv.exam_critical_values_id IS NULL)
    AND LOWER(
        COALESCE(r.exam_findings_plain_text, '') || ' ' ||
        COALESCE(r.exam_conclusion_plain_text, '') || ' ' ||
        COALESCE(r.observation_text, '') || ' ' ||
        COALESCE(t.exam_category_name, '') || ' ' ||
        COALESCE(t.clinic_diag_desc, '')
    ) ~ '(核医学|pet|spect|骨显像|放射性|fdg|碘|131i)'
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_01_base;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_01_base
(
    exam_report_id numeric,
    report_no varchar(64),
    exam_task_id numeric,
    exam_text text,
    neg_pos_code varchar(64),
    report_at timestamp,
    public_at timestamp,
    review_at timestamp,
    write_at timestamp,
    report_created_at timestamp,
    report_modified_at timestamp,
    report_is_del smallint,
    report_lake_modified_at timestamp,
    encounter_id varchar(64),
    encounter_type_no varchar(64),
    patient_no varchar(64),
    full_name varchar(128),
    birth_date date,
    gender_code numeric,
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    exam_category_no varchar(64),
    exam_category_name varchar(128),
    exam_main_category_no varchar(64),
    apply_at timestamp,
    register_at timestamp,
    exam_completion_at timestamp,
    image_created_at timestamp,
    urgent_flag numeric,
    exam_task_status varchar(64),
    hospital_soid numeric,
    hospital_org_id varchar(64),
    critical_at timestamp,
    circulate_at timestamp
);

INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_01_base
(
    exam_report_id,
    report_no,
    exam_task_id,
    exam_text,
    neg_pos_code,
    report_at,
    public_at,
    review_at,
    write_at,
    report_created_at,
    report_modified_at,
    report_is_del,
    report_lake_modified_at,
    encounter_id,
    encounter_type_no,
    patient_no,
    full_name,
    birth_date,
    gender_code,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    exam_category_no,
    exam_category_name,
    exam_main_category_no,
    apply_at,
    register_at,
    exam_completion_at,
    image_created_at,
    urgent_flag,
    exam_task_status,
    hospital_soid,
    hospital_org_id,
    critical_at,
    circulate_at
)
SELECT
    r.exam_report_id,
    r.system_source_no AS report_no,
    r.exam_task_id,
    LOWER(
        COALESCE(r.exam_findings_plain_text, '') || ' ' ||
        COALESCE(r.exam_conclusion_plain_text, '') || ' ' ||
        COALESCE(r.observation_text, '') || ' ' ||
        COALESCE(t.exam_category_name, '') || ' ' ||
        COALESCE(t.clinic_diag_desc, '')
    ) AS exam_text,
    r.neg_pos_code,
    r.report_at,
    r.public_at,
    r.review_at,
    r.write_at,
    r.created_at AS report_created_at,
    r.modified_at AS report_modified_at,
    CAST(COALESCE(r.is_del, 0) AS smallint) AS report_is_del,
    r.lake_modified_at AS report_lake_modified_at,
    CAST(COALESCE(e.encounter_no, e.enc_reg_seq_no, t.patient_no) AS varchar) AS encounter_id,
    t.encounter_type_no,
    t.patient_no,
    t.full_name,
    t.birth_date,
    t.gender_code,
    t.ward_id,
    t.ward_no,
    t.ward_name,
    t.apply_dept_id AS dept_id,
    t.apply_dept_no AS dept_no,
    t.apply_dept_name AS dept_name,
    t.exam_category_no,
    t.exam_category_name,
    t.exam_main_category_no,
    t.apply_at,
    t.register_at,
    t.exam_completion_at,
    t.image_created_at,
    t.urgent_flag,
    CAST(t.exam_task_status AS varchar) AS exam_task_status,
    t.hospital_soid,
    org.id AS hospital_org_id,
    MIN(COALESCE(cv.called_at, cv.publish_at, cv.apply_at, cv.review_at, cv.created_at)) AS critical_at,
    MIN(COALESCE(cv.comformed_at, cv.notified_procedure_at, cv.processed_at, cv.dept_confirm_at)) AS circulate_at
FROM tmp.tmp_medtech_qctag_rpt_nm_main m
INNER JOIN ods_win60.exam_report r
    ON r.exam_report_id = m.exam_report_id
INNER JOIN ods_win60.exam_task t
    ON r.exam_task_id = t.exam_task_id
LEFT JOIN ods_win60.exam_encounter e
    ON t.exam_encounter_id = e.exam_encounter_id
LEFT JOIN ods_win60.exam_critical_values cv
    ON t.exam_task_id = cv.exam_task_id
LEFT JOIN public.basedata_organization org
    ON CAST(t.hospital_soid AS VARCHAR) = org.code
WHERE
    r.lake_del_flag = 0
    AND (t.lake_del_flag = 0 OR t.exam_task_id IS NULL)
    AND (e.lake_del_flag = 0 OR e.exam_encounter_id IS NULL)
    AND (cv.lake_del_flag = 0 OR cv.exam_critical_values_id IS NULL)
GROUP BY
    r.exam_report_id,
    r.system_source_no,
    r.exam_task_id,
    r.exam_findings_plain_text,
    r.exam_conclusion_plain_text,
    r.observation_text,
    r.neg_pos_code,
    r.report_at,
    r.public_at,
    r.review_at,
    r.write_at,
    r.created_at,
    r.modified_at,
    r.is_del,
    r.lake_modified_at,
    e.encounter_no,
    e.enc_reg_seq_no,
    t.patient_no,
    t.encounter_type_no,
    t.full_name,
    t.birth_date,
    t.gender_code,
    t.ward_id,
    t.ward_no,
    t.ward_name,
    t.apply_dept_id,
    t.apply_dept_no,
    t.apply_dept_name,
    t.exam_category_no,
    t.exam_category_name,
    t.exam_main_category_no,
    t.clinic_diag_desc,
    t.apply_at,
    t.register_at,
    t.exam_completion_at,
    t.image_created_at,
    t.urgent_flag,
    t.exam_task_status,
    t.hospital_soid,
    org.id
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_first_exam;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_02_first_exam
(
    exam_task_id numeric,
    first_exam_flag varchar(8)
);

INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_02_first_exam
(
    exam_task_id,
    first_exam_flag
)
SELECT
    b.exam_task_id,
    CASE WHEN COUNT(prev.exam_task_id) = 0 THEN '98175' ELSE '98176' END AS first_exam_flag
FROM tmp.tmp_medtech_qctag_rpt_nm_main m
INNER JOIN tmp.tmp_medtech_qctag_rpt_nm_01_base b
    ON b.exam_report_id = m.exam_report_id
LEFT JOIN ods_win60.exam_task prev
    ON prev.patient_no = b.patient_no
    AND prev.exam_category_no = b.exam_category_no
WHERE
    (prev.lake_del_flag = 0 OR prev.exam_task_id IS NULL)
    AND (
        prev.exam_task_id IS NULL
        OR COALESCE(prev.exam_completion_at, prev.register_at, prev.apply_at) < COALESCE(b.exam_completion_at, b.register_at, b.apply_at)
    )
GROUP BY
    b.exam_task_id
;

DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_99_final;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_99_final
(
    MEDTECH_RPT_ID varchar(64),
    MEDTECH_RPT_NO varchar(64),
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
    WARD_ID varchar(64),
    WARD_NO varchar(32),
    WARD_NAME varchar(64),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    EXAM_NAME varchar(128),
    EXAM_CATEGORY_NO varchar(64),
    EXAM_CATEGORY_NAME varchar(128),
    NM_EXAM_FLAG varchar(8),
    NM_FDG_PETCT_FLAG varchar(8),
    NM_PETCT_EXAM_FLAG varchar(8),
    NM_SPECT_EXAM_FLAG varchar(8),
    NM_BONE_SCINT_FLAG varchar(8),
    EXAM_START_AT timestamp,
    EXAM_END_AT timestamp,
    ABNORMAL_FLAG varchar(8),
    CRITICAL_FLAG varchar(8),
    CRITICAL_AT timestamp,
    CRITICAL_CIRCULATE_FLAG varchar(8),
    CRITICAL_CIRCULATE_AT timestamp,
    CRITICAL_CIRCULATE_IN10M_FLAG varchar(8),
    POSITIVE_FLAG varchar(8),
    EMG_ORDER_FLAG varchar(8),
    EMG_2H_COMPLETE_FLAG varchar(8),
    REPORT_AT timestamp,
    RPT_WRITE_STD_FLAG varchar(8),
    NM_HOSP_FIRST_EXAM_FLAG varchar(8),
    NM_DEAUVILLE_SCORE_FLAG varchar(8),
    NM_SPECT_IMG_QC_FLAG varchar(8),
    NM_PETCT_IMG_QC_FLAG varchar(8),
    NM_PETCT_RPT_ELEM_COMP_FLAG varchar(8),
    NM_PATH_EXIST_FLAG varchar(8),
    NM_RPT_PATH_CONCORD_FLAG varchar(8),
    NM_LYMPHOMA_DX_FLAG varchar(8),
    NM_RAD_PHARM_EXTRAV_FLAG varchar(8),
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

INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_99_final
SELECT
    CAST(b.exam_report_id AS varchar) AS MEDTECH_RPT_ID,
    CAST(COALESCE(b.report_no, CAST(b.exam_report_id AS varchar)) AS varchar) AS MEDTECH_RPT_NO,
    b.encounter_id AS ENCOUNTER_ID,
    enc_type_vs.value_id AS ENCOUNTER_TYPE_CODE,
    COALESCE(enc_type_vs.value_no, b.encounter_type_no) AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(b.patient_no AS varchar) AS PERSON_ID,
    CAST(b.full_name AS varchar) AS FULL_NAME,
    CAST(b.birth_date AS date) AS BIRTH_DATE,
    CAST(b.gender_code AS varchar) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    CAST(b.ward_id AS varchar) AS WARD_ID,
    CAST(b.ward_no AS varchar) AS WARD_NO,
    CAST(b.ward_name AS varchar) AS WARD_NAME,
    CAST(b.dept_id AS varchar) AS DEPT_ID,
    CAST(b.dept_no AS varchar) AS DEPT_NO,
    CAST(b.dept_name AS varchar) AS DEPT_NAME,
    CAST(COALESCE(b.exam_category_name, b.exam_main_category_no, '核医学检查') AS varchar) AS EXAM_NAME,
    CAST(b.exam_category_no AS varchar) AS EXAM_CATEGORY_NO,
    CAST(b.exam_category_name AS varchar) AS EXAM_CATEGORY_NAME,
    CASE WHEN b.exam_text ~ '(核医学|pet|spect|骨显像|放射性|fdg|碘|131i)' THEN '98175' ELSE '98176' END AS NM_EXAM_FLAG,
    CASE WHEN b.exam_text ~ '(pet/ct|pet-ct|petct|正电子)' AND b.exam_text ~ '(fdg|18f)' THEN '98175' ELSE '98176' END AS NM_FDG_PETCT_FLAG,
    CASE WHEN b.exam_text ~ '(pet/ct|pet-ct|petct|正电子)' THEN '98175' ELSE '98176' END AS NM_PETCT_EXAM_FLAG,
    CASE WHEN b.exam_text ~ '(spect|单光子)' THEN '98175' ELSE '98176' END AS NM_SPECT_EXAM_FLAG,
    CASE WHEN b.exam_text ~ '(全身骨显像|骨显像)' THEN '98175' ELSE '98176' END AS NM_BONE_SCINT_FLAG,
    COALESCE(b.image_created_at, b.register_at, b.apply_at) AS EXAM_START_AT,
    COALESCE(b.exam_completion_at, b.report_at, b.public_at, b.review_at) AS EXAM_END_AT,
    CASE WHEN COALESCE(b.neg_pos_code, '') IN ('1', '阳性', 'POSITIVE', 'positive') OR (b.exam_text ~ '(阳性|异常|占位|病变)' AND b.exam_text !~ '(未见异常|阴性|未见明显|未发现)') THEN '98175' ELSE '98176' END AS ABNORMAL_FLAG,
    CASE WHEN b.critical_at IS NOT NULL THEN '98175' ELSE '98176' END AS CRITICAL_FLAG,
    b.critical_at AS CRITICAL_AT,
    CASE WHEN b.circulate_at IS NOT NULL THEN '98175' ELSE '98176' END AS CRITICAL_CIRCULATE_FLAG,
    b.circulate_at AS CRITICAL_CIRCULATE_AT,
    CASE WHEN b.critical_at IS NOT NULL AND b.circulate_at IS NOT NULL AND b.circulate_at <= b.critical_at + INTERVAL '10 minutes' THEN '98175' ELSE '98176' END AS CRITICAL_CIRCULATE_IN10M_FLAG,
    CASE WHEN COALESCE(b.neg_pos_code, '') IN ('1', '阳性', 'POSITIVE', 'positive') OR (b.exam_text ~ '(阳性|异常|占位|病变)' AND b.exam_text !~ '(未见异常|阴性|未见明显|未发现)') THEN '98175' ELSE '98176' END AS POSITIVE_FLAG,
    CASE WHEN COALESCE(b.urgent_flag, 0) = 1 THEN '98175' ELSE '98176' END AS EMG_ORDER_FLAG,
    CASE WHEN COALESCE(b.urgent_flag, 0) = 1 AND COALESCE(b.exam_completion_at, b.report_at, b.public_at) <= COALESCE(b.apply_at, b.register_at) + INTERVAL '2 hours' THEN '98175' ELSE '98176' END AS EMG_2H_COMPLETE_FLAG,
    COALESCE(b.report_at, b.public_at, b.review_at, b.write_at, b.exam_completion_at, b.image_created_at, b.register_at, b.apply_at) AS REPORT_AT,
    CASE WHEN NULLIF(BTRIM(COALESCE(b.exam_text, '')), '') IS NOT NULL THEN '98175' ELSE '98176' END AS RPT_WRITE_STD_FLAG,
    COALESCE(first_exam.first_exam_flag, '98176') AS NM_HOSP_FIRST_EXAM_FLAG,
    CASE WHEN b.exam_text ~ '(deauville|多维尔)' THEN '98175' ELSE '98176' END AS NM_DEAUVILLE_SCORE_FLAG,
    CASE WHEN b.exam_text ~ '(spect|单光子)' AND b.exam_text ~ '(图像质量合格|图像质量满意|显像范围.*正确|无伪影|灰度适中)' AND b.exam_text !~ '(不合格|伪影明显|质量差)' THEN '98175' ELSE '98176' END AS NM_SPECT_IMG_QC_FLAG,
    CASE WHEN b.exam_text ~ '(pet/ct|pet-ct|petct|正电子)' AND b.exam_text ~ '(图像质量合格|图像质量满意|显像范围.*正确|无伪影|灰度适中)' AND b.exam_text !~ '(不合格|伪影明显|质量差)' THEN '98175' ELSE '98176' END AS NM_PETCT_IMG_QC_FLAG,
    CASE WHEN b.exam_text ~ '(pet/ct|pet-ct|petct|正电子)' AND NULLIF(BTRIM(COALESCE(b.exam_text, '')), '') IS NOT NULL THEN '98175' ELSE '98176' END AS NM_PETCT_RPT_ELEM_COMP_FLAG,
    CASE WHEN b.exam_text ~ '(病理|病理结果|病理诊断)' THEN '98175' ELSE '98176' END AS NM_PATH_EXIST_FLAG,
    CASE WHEN b.exam_text ~ '(病理|病理结果|病理诊断)' AND b.exam_text ~ '(符合|一致|相符)' THEN '98175' ELSE '98176' END AS NM_RPT_PATH_CONCORD_FLAG,
    CASE WHEN b.exam_text ~ '(淋巴瘤|lymphoma|c81|c82|c83|c84|c85|c86)' THEN '98175' ELSE '98176' END AS NM_LYMPHOMA_DX_FLAG,
    CASE WHEN b.exam_text ~ '(全身骨显像|骨显像)' AND b.exam_text ~ '(外渗|药物外渗|局部滞留)' THEN '98175' ELSE '98176' END AS NM_RAD_PHARM_EXTRAV_FLAG,
    CAST(COALESCE(b.exam_task_status, '0') AS varchar) AS CURRENT_STATUS,
    CAST(COALESCE(b.hospital_org_id, '1') AS varchar) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(b.hospital_org_id, '1') AS varchar) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(b.report_is_del, 0) AS smallint) AS IS_DEL,
    b.report_created_at AS CREATED_AT,
    COALESCE(b.report_modified_at, clock_timestamp()) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(b.report_lake_modified_at AS varchar) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS varchar) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_medtech_qctag_rpt_nm_01_base b
LEFT JOIN public.value_set gender_vs
    ON CAST(b.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.value_set enc_type_vs
    ON b.encounter_type_no = enc_type_vs.value_no
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_first_exam first_exam
    ON b.exam_task_id = first_exam.exam_task_id
;

DELETE FROM public.MEDTECH_QCTAG_RPT_NM a
USING tmp.tmp_medtech_qctag_rpt_nm_99_final b
WHERE
    a.MEDTECH_RPT_ID = b.MEDTECH_RPT_ID
    AND a.SYS_SOID = b.SYS_SOID
    AND a.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
;

INSERT INTO public.MEDTECH_QCTAG_RPT_NM (
    MEDTECH_RPT_ID,
    MEDTECH_RPT_NO,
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
    WARD_ID,
    WARD_NO,
    WARD_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    EXAM_NAME,
    EXAM_CATEGORY_NO,
    EXAM_CATEGORY_NAME,
    NM_EXAM_FLAG,
    NM_FDG_PETCT_FLAG,
    NM_PETCT_EXAM_FLAG,
    NM_SPECT_EXAM_FLAG,
    NM_BONE_SCINT_FLAG,
    EXAM_START_AT,
    EXAM_END_AT,
    ABNORMAL_FLAG,
    CRITICAL_FLAG,
    CRITICAL_AT,
    CRITICAL_CIRCULATE_FLAG,
    CRITICAL_CIRCULATE_AT,
    CRITICAL_CIRCULATE_IN10M_FLAG,
    POSITIVE_FLAG,
    EMG_ORDER_FLAG,
    EMG_2H_COMPLETE_FLAG,
    REPORT_AT,
    RPT_WRITE_STD_FLAG,
    NM_HOSP_FIRST_EXAM_FLAG,
    NM_DEAUVILLE_SCORE_FLAG,
    NM_SPECT_IMG_QC_FLAG,
    NM_PETCT_IMG_QC_FLAG,
    NM_PETCT_RPT_ELEM_COMP_FLAG,
    NM_PATH_EXIST_FLAG,
    NM_RPT_PATH_CONCORD_FLAG,
    NM_LYMPHOMA_DX_FLAG,
    NM_RAD_PHARM_EXTRAV_FLAG,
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
    a.MEDTECH_RPT_ID,
    a.MEDTECH_RPT_NO,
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
    a.WARD_ID,
    a.WARD_NO,
    a.WARD_NAME,
    a.DEPT_ID,
    a.DEPT_NO,
    a.DEPT_NAME,
    a.EXAM_NAME,
    a.EXAM_CATEGORY_NO,
    a.EXAM_CATEGORY_NAME,
    a.NM_EXAM_FLAG,
    a.NM_FDG_PETCT_FLAG,
    a.NM_PETCT_EXAM_FLAG,
    a.NM_SPECT_EXAM_FLAG,
    a.NM_BONE_SCINT_FLAG,
    a.EXAM_START_AT,
    a.EXAM_END_AT,
    a.ABNORMAL_FLAG,
    a.CRITICAL_FLAG,
    a.CRITICAL_AT,
    a.CRITICAL_CIRCULATE_FLAG,
    a.CRITICAL_CIRCULATE_AT,
    a.CRITICAL_CIRCULATE_IN10M_FLAG,
    a.POSITIVE_FLAG,
    a.EMG_ORDER_FLAG,
    a.EMG_2H_COMPLETE_FLAG,
    a.REPORT_AT,
    a.RPT_WRITE_STD_FLAG,
    a.NM_HOSP_FIRST_EXAM_FLAG,
    a.NM_DEAUVILLE_SCORE_FLAG,
    a.NM_SPECT_IMG_QC_FLAG,
    a.NM_PETCT_IMG_QC_FLAG,
    a.NM_PETCT_RPT_ELEM_COMP_FLAG,
    a.NM_PATH_EXIST_FLAG,
    a.NM_RPT_PATH_CONCORD_FLAG,
    a.NM_LYMPHOMA_DX_FLAG,
    a.NM_RAD_PHARM_EXTRAV_FLAG,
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
FROM tmp.tmp_medtech_qctag_rpt_nm_99_final a
;
