-- group: QC-医疗质量安全核心制度
-- job_id: 503468047248910345
-- job_name: INP_QCTAG_ENCOUNTER_60
-- job_update_time: 2026-07-01 21:02:09
-- exported_at: 2026-07-07T10:28:10
-- ============================================================
-- INP_QCTAG_ENCOUNTER 医疗安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_ENCOUNTER
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_99_final;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_09_readmit;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_08_newborn;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_07_emr;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_06_surg;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_05_diag;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_04_cost;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_03_order;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_02_transfer;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_01_base;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_main;

CREATE TABLE tmp.tmp_inp_qctag_encounter_main
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_NUM numeric,
    SOURCE_HOSPITAL_SOID numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_main
(
    ENCOUNTER_ID,
    ENCOUNTER_ID_NUM,
    SOURCE_HOSPITAL_SOID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_transfer tr
    ON ie.encounter_id = tr.encounter_id
    AND ie.hospital_soid = tr.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    tr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
    ON ie.encounter_id = o.encounter_id
    AND ie.hospital_soid = o.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
    ON ie.encounter_id = bd.encounter_id
    AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    bd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
LEFT JOIN ods_wn_sm.th_busi_anaes_quality_control aqc
    ON op.regoptid = aqc.regoptid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR aqc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content sec
    ON ie.encounter_id = sec.encounter_id
    AND ie.hospital_soid = sec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_encounter_newborn nb
    ON ie.encounter_id = nb.mother_encounter_id
    AND ie.hospital_soid = nb.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    nb.lake_modified_at >= ${QCTAG_INCREMENT_TIME};

CREATE INDEX idx_tmp_inp_qctag_encounter_main_key
    ON tmp.tmp_inp_qctag_encounter_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

CREATE TABLE tmp.tmp_inp_qctag_encounter_01_base
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_NUM numeric,
    SOURCE_HOSPITAL_SOID numeric,
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    DEATH_AT TIMESTAMP,
    MAHP_UPLOAD_AT TIMESTAMP,
    HQMS_FEED_AT TIMESTAMP,
    CASE_NO varchar(32),
    HQMS_UPLOAD_FLAG varchar(8),
    DEATH_FLAG varchar(8),
    IRREV_DISCH_FLAG varchar(8),
    INP_DAY_COUNT numeric(9,2),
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

INSERT INTO tmp.tmp_inp_qctag_encounter_01_base
(
    ENCOUNTER_ID,
    ENCOUNTER_ID_NUM,
    SOURCE_HOSPITAL_SOID,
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
    DEATH_AT,
    MAHP_UPLOAD_AT,
    HQMS_FEED_AT,
    CASE_NO,
    HQMS_UPLOAD_FLAG,
    DEATH_FLAG,
    IRREV_DISCH_FLAG,
    INP_DAY_COUNT,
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
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_NUM AS ENCOUNTER_ID_NUM,
    m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id) AS VARCHAR) AS PERSON_ID,
    COALESCE(ir.full_name, ie.full_name) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS DATE) AS BIRTH_DATE,
    CAST(COALESCE(ir.gender_code, ie.gender_code) AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    ie.current_dept_no AS DEPT_NO,
    ie.current_dept_name AS DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    COALESCE(ie.discharged_from_hospital_at, ie.discharged_at) AS DISCHARGE_AT,
    CASE
        WHEN discharge_vs.value_desc LIKE '%死亡%' THEN COALESCE(ie.discharged_from_hospital_at, ie.discharged_at)
        ELSE ie.discharged_at
    END AS DEATH_AT,
    ie.identity_review_at AS MAHP_UPLOAD_AT,
    ie.medical_record_archived_at AS HQMS_FEED_AT,
    COALESCE(ir.case_no, ie.case_no, ie.imrn) AS CASE_NO,
    CASE WHEN ie.identity_review_at IS NOT NULL OR ie.medical_record_archived_at IS NOT NULL OR COALESCE(ie.medical_record_archived_flag, 0) <> 0 OR ie.mahp_audit_status IS NOT NULL THEN '98175' ELSE '98176' END AS HQMS_UPLOAD_FLAG,
    CASE WHEN discharge_vs.value_desc LIKE '%死亡%' THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    CASE WHEN discharge_vs.value_desc LIKE '%非医嘱%' OR discharge_vs.value_desc LIKE '%自动出院%' OR discharge_vs.value_desc LIKE '%死亡%' THEN '98175' ELSE '98176' END AS IRREV_DISCH_FLAG,
    CASE
        WHEN COALESCE(ie.discharged_from_hospital_at, ie.discharged_at) IS NOT NULL
             AND ie.first_admitted_to_ward_at IS NOT NULL
        THEN EXTRACT(EPOCH FROM (COALESCE(ie.discharged_from_hospital_at, ie.discharged_at) - ie.first_admitted_to_ward_at)) / 86400.0
        ELSE 0
    END AS INP_DAY_COUNT,
    status_vs.value_desc AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.lake_del_flag, ie.is_del, 0) AS SMALLINT) AS IS_DEL,
    ie.created_at AS CREATED_AT,
    ie.modified_at AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    Clock_Timestamp() AS LOCAL_CREATED_AT,
    Clock_Timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_NUM = ie.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
    AND ir.is_del = 0
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set discharge_vs
    ON CAST(ie.discharge_outcome_code AS VARCHAR) = discharge_vs.value_id
LEFT JOIN public.value_set status_vs
    ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
    COALESCE(ie.is_del, 0) = 0;

CREATE INDEX idx_tmp_inp_qctag_encounter_01_key
    ON tmp.tmp_inp_qctag_encounter_01_base (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

CREATE TABLE tmp.tmp_inp_qctag_encounter_02_transfer
(
    ENCOUNTER_ID varchar(64),
    FIRST_TRANS_AT TIMESTAMP,
    INP_48H_TRANS_FLAG varchar(8),
    ICU_TRANS_FLAG varchar(8),
    ICU_FLAG varchar(8),
    PED_DEPT_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_02_transfer
(
    ENCOUNTER_ID,
    FIRST_TRANS_AT,
    INP_48H_TRANS_FLAG,
    ICU_TRANS_FLAG,
    ICU_FLAG,
	PED_DEPT_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(tr.inpat_transfer_at) AS FIRST_TRANS_AT,
    CASE WHEN MIN(tr.inpat_transfer_at) IS NOT NULL AND MIN(tr.inpat_transfer_at) <= MIN(ie.first_admitted_to_ward_at) + INTERVAL '48 hours' THEN '98175' ELSE '98176' END AS INP_48H_TRANS_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(tr.transfer_remark, '') LIKE '%ICU%' OR COALESCE(tr.transfer_remark, '') LIKE '%重症%' THEN 1 ELSE 0 END) = 1 OR COALESCE(MAX(CASE WHEN COALESCE(ie.current_dept_name, '') LIKE '%ICU%' OR COALESCE(ie.current_dept_name, '') LIKE '%重症%' THEN 1 ELSE 0 END), 0) = 1 THEN '98175' ELSE '98176' END AS ICU_TRANS_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(tr.transfer_remark, '') LIKE '%ICU%' OR COALESCE(tr.transfer_remark, '') LIKE '%重症%' THEN 1 ELSE 0 END) = 1 OR COALESCE(MAX(CASE WHEN COALESCE(ie.current_dept_name, '') LIKE '%ICU%' OR COALESCE(ie.current_dept_name, '') LIKE '%重症%' THEN 1 ELSE 0 END), 0) = 1 THEN '98175' ELSE '98176' END AS ICU_FLAG,
	CASE WHEN MAX(CASE WHEN COALESCE(ie.current_dept_name, '') LIKE '%儿科%'  THEN 1 ELSE 0 END)= 1 THEN '98175' ELSE '98176' END AS PED_DEPT_FLAG
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_NUM = ie.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_transfer tr
    ON ie.encounter_id = tr.encounter_id
    AND ie.hospital_soid = tr.hospital_soid
    AND tr.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_encounter_03_order
(
    ENCOUNTER_ID varchar(64),
    FIRST_EXAM_THER_AT TIMESTAMP,
    INP_8H_ORD_FLAG varchar(8),
    NURSING_GRADE_CODE varchar(64),
    NURSING_GRADE_NO varchar(32),
    NURSING_GRADE_NAME varchar(64),
    DISCH_NUR_LV1_SPEC_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_03_order
(
    ENCOUNTER_ID,
    FIRST_EXAM_THER_AT,
    INP_8H_ORD_FLAG,
    NURSING_GRADE_CODE,
    NURSING_GRADE_NO,
    NURSING_GRADE_NAME,
    DISCH_NUR_LV1_SPEC_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MIN(CASE
        WHEN COALESCE(oi.order_item_content, '') ~ '(检查|检验|治疗|处置|手术)'
        THEN o.prescribed_at
    END) AS FIRST_EXAM_THER_AT,
    CASE WHEN MIN(CASE WHEN COALESCE(oi.order_item_content, '') ~ '(检查|检验|治疗|处置|手术)' THEN o.prescribed_at END) IS NOT NULL AND MIN(CASE WHEN COALESCE(oi.order_item_content, '') ~ '(检查|检验|治疗|处置|手术)' THEN o.prescribed_at END) <= MIN(ie.first_admitted_to_ward_at) + INTERVAL '8 hours' THEN '98175' ELSE '98176' END AS INP_8H_ORD_FLAG,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%护理%' THEN CAST(oi.cs_id AS VARCHAR) END) AS NURSING_GRADE_CODE,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%护理%' THEN oi.cs_no END) AS NURSING_GRADE_NO,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%护理%' THEN substring(oi.order_item_content,1,64) END) AS NURSING_GRADE_NAME,
    CASE WHEN MAX(CASE WHEN COALESCE(oi.order_item_content, '') LIKE '%特级护理%' OR COALESCE(oi.order_item_content, '') LIKE '%一级护理%' OR COALESCE(oi.order_item_content, '') LIKE '%Ⅰ级护理%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DISCH_NUR_LV1_SPEC_FLAG
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_NUM = ie.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
    ON ie.encounter_id = o.encounter_id
    AND ie.hospital_soid = o.hospital_soid
    AND o.is_del = 0
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON o.cli_order_id = oi.cli_order_id
    AND o.hospital_soid = oi.hospital_soid
    AND oi.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_encounter_04_cost
(
    ENCOUNTER_ID varchar(64),
    TOTAL_COST numeric(19,4),
    HIGH_ABN_COST_PAT_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_04_cost
(
    ENCOUNTER_ID,
    TOTAL_COST,
    HIGH_ABN_COST_PAT_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    SUM(CASE WHEN COALESCE(bd.calculate_direction_code, 1) >= 0 THEN COALESCE(bd.retail_amount, 0) ELSE -COALESCE(bd.retail_amount, 0) END) AS TOTAL_COST,
    CASE WHEN SUM(CASE WHEN COALESCE(bd.calculate_direction_code, 1) >= 0 THEN COALESCE(bd.retail_amount, 0) ELSE -COALESCE(bd.retail_amount, 0) END) >= 100000 THEN '98175' ELSE '98176' END AS HIGH_ABN_COST_PAT_FLAG
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inpatient_bill_detail bd
    ON m.ENCOUNTER_ID_NUM = bd.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = bd.hospital_soid
    AND bd.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_encounter_05_diag
(
    ENCOUNTER_ID varchar(64),
    HAS_OPER_CMPL_DIAG numeric(1,0)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_05_diag
(
    ENCOUNTER_ID,
    HAS_OPER_CMPL_DIAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    MAX(CASE
        WHEN (
            COALESCE(CAST(d.admission_condition_code AS VARCHAR), '') IN ('64642')
            OR d.admission_condition_code IS NULL
        )
        AND (
            UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'I26%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'I80.1%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'I80.2%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'I82.8%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'A40.%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'A41.%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) = 'T81.411'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) = 'B37.700'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) = 'B49.X00X019'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.0%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.3%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'R96.0%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'R96.1%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'I46.1%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) = 'J95.800X004'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J96.0%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J96.1%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J96.9%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'E89.%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.4%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.5%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.6%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T88.2%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T88.3%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T88.4%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T88.5%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J95.1%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J95.2%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J95.3%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J95.4%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J95.8%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J95.9%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J98.4%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J15%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J16%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'J18%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.2%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'N17.%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'N99.0%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.1%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.7%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.8%'
            OR UPPER(COALESCE(CAST(d.diagnosis_no AS VARCHAR), '')) LIKE 'T81.9%'
        )
        THEN 1 ELSE 0
    END) AS HAS_OPER_CMPL_DIAG
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
    ON m.ENCOUNTER_ID_NUM = d.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = d.hospital_soid
WHERE
    COALESCE(d.is_del, 0) = 0
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_encounter_06_surg
(
    ENCOUNTER_ID varchar(64),
    SURGERY_FLAG varchar(8),
    OPER_L3_FLAG varchar(8),
    OPER_L4_FLAG varchar(8),
    OPER_CMPL_FLAG varchar(8),
    OPER_L3_COMPL_FLAG varchar(8),
    OPER_L4_COMPL_FLAG varchar(8),
    UNPLAN_OP_FLAG varchar(8),
    UNPLAN_REOP_FLAG varchar(8),
    UNPLAN_REOP48H_FLAG varchar(8),
    UNPLAN_REOP31D_FLAG varchar(8),
    TRANS_FLAG varchar(8),
    INTRAOP_TRANS_FLAG varchar(8),
    AUTOTRANS_FLAG varchar(8),
    PERIOP_DEATH_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_06_surg
(
    ENCOUNTER_ID,
    SURGERY_FLAG,
    OPER_L3_FLAG,
    OPER_L4_FLAG,
    OPER_CMPL_FLAG,
    OPER_L3_COMPL_FLAG,
    OPER_L4_COMPL_FLAG,
    UNPLAN_OP_FLAG,
    UNPLAN_REOP_FLAG,
    UNPLAN_REOP48H_FLAG,
    UNPLAN_REOP31D_FLAG,
    TRANS_FLAG,
    INTRAOP_TRANS_FLAG,
    AUTOTRANS_FLAG,
    PERIOP_DEATH_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE WHEN COUNT(op.regoptid) > 0 THEN '98175' ELSE '98176' END AS SURGERY_FLAG,
    CASE WHEN MAX(CASE WHEN CAST(op.optlevel AS VARCHAR) IN ('3', '03', '136618') OR CAST(op.optlevel AS VARCHAR) LIKE '%三%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS OPER_L3_FLAG,
    CASE WHEN MAX(CASE WHEN CAST(op.optlevel AS VARCHAR) IN ('4', '04', '136619') OR CAST(op.optlevel AS VARCHAR) LIKE '%四%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS OPER_L4_FLAG,
    CASE WHEN COUNT(op.regoptid) > 0 AND COALESCE(MAX(dx.has_oper_cmpl_diag), 0) = 1 THEN '98175' ELSE '98176' END AS OPER_CMPL_FLAG,
    CASE WHEN MAX(CASE WHEN CAST(op.optlevel AS VARCHAR) IN ('3', '03', '136618') OR CAST(op.optlevel AS VARCHAR) LIKE '%三%' THEN 1 ELSE 0 END) = 1 AND COALESCE(MAX(dx.has_oper_cmpl_diag), 0) = 1 THEN '98175' ELSE '98176' END AS OPER_L3_COMPL_FLAG,
    CASE WHEN MAX(CASE WHEN CAST(op.optlevel AS VARCHAR) IN ('4', '04', '136619') OR CAST(op.optlevel AS VARCHAR) LIKE '%四%' THEN 1 ELSE 0 END) = 1 AND COALESCE(MAX(dx.has_oper_cmpl_diag), 0) = 1 THEN '98175' ELSE '98176' END AS OPER_L4_COMPL_FLAG,
    CASE WHEN MAX(CASE WHEN 0 <> 0 THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS UNPLAN_OP_FLAG,
    CASE WHEN MAX(CASE WHEN op.preregoptid IS NOT NULL OR COALESCE(ar.returnsurgery, 0) <> 0 OR COALESCE(aqc.sec_surgery_unplnd, 0) <> 0 THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS UNPLAN_REOP_FLAG,
    CASE WHEN MAX(CASE WHEN (op.preregoptid IS NOT NULL OR COALESCE(ar.returnsurgery, 0) <> 0 OR COALESCE(aqc.sec_surgery_unplnd, 0) <> 0) AND COALESCE(CASE WHEN NULLIF(ar.operstarttime, '') ~ '^[0-9]{4}[-/][0-9]{1,2}[-/][0-9]{1,2}' THEN CAST(NULLIF(ar.operstarttime, '') AS TIMESTAMP) END, CASE WHEN NULLIF(op.starttime, '') ~ '^[0-9]{4}[-/][0-9]{1,2}[-/][0-9]{1,2}' THEN CAST(NULLIF(op.starttime, '') AS TIMESTAMP) END, op.opertime, CASE WHEN NULLIF(op.operadate, '') ~ '^[0-9]{4}[-/][0-9]{1,2}[-/][0-9]{1,2}' THEN CAST(NULLIF(op.operadate, '') AS TIMESTAMP) END, ie.lake_modified_at) <= ie.first_admitted_to_ward_at + INTERVAL '48 hours' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS UNPLAN_REOP48H_FLAG,
    CASE WHEN MAX(CASE WHEN (op.preregoptid IS NOT NULL OR COALESCE(ar.returnsurgery, 0) <> 0 OR COALESCE(aqc.sec_surgery_unplnd, 0) <> 0) AND COALESCE(CASE WHEN NULLIF(ar.operstarttime, '') ~ '^[0-9]{4}[-/][0-9]{1,2}[-/][0-9]{1,2}' THEN CAST(NULLIF(ar.operstarttime, '') AS TIMESTAMP) END, CASE WHEN NULLIF(op.starttime, '') ~ '^[0-9]{4}[-/][0-9]{1,2}[-/][0-9]{1,2}' THEN CAST(NULLIF(op.starttime, '') AS TIMESTAMP) END, op.opertime, CASE WHEN NULLIF(op.operadate, '') ~ '^[0-9]{4}[-/][0-9]{1,2}[-/][0-9]{1,2}' THEN CAST(NULLIF(op.operadate, '') AS TIMESTAMP) END, ie.lake_modified_at) <= ie.first_admitted_to_ward_at + INTERVAL '31 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS UNPLAN_REOP31D_FLAG,
    CASE WHEN MAX(CASE WHEN GREATEST(CASE WHEN COALESCE(ar.bloodin, '') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(ar.bloodin AS NUMERIC) ELSE 0 END, COALESCE(aqc.allogneic_blood_transfusion_ml, 0), CASE WHEN COALESCE(aqc.allogneic_blood_transfusion, 0) <> 0 OR COALESCE(aqc.blood_transfusion_400, 0) <> 0 THEN 1 ELSE 0 END, CASE WHEN COALESCE(aqc.autolog_blood_transfusn, 0) <> 0 OR COALESCE(aqc.autologous_blood_400, 0) <> 0 THEN 1 ELSE 0 END) > 0 OR COALESCE(ar.realopername, op.designedoptname, op.optbody, '') LIKE '%输血%' OR (COALESCE(ar.summarycontent, '') || ' ' || COALESCE(ar.blood, '') || ' ' || COALESCE(ar.bloodin, '') || ' ' || COALESCE(ar.autoblood, '')) LIKE '%输血%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS TRANS_FLAG,
    CASE WHEN MAX(CASE WHEN GREATEST(CASE WHEN COALESCE(ar.bloodin, '') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(ar.bloodin AS NUMERIC) ELSE 0 END, COALESCE(aqc.allogneic_blood_transfusion_ml, 0), CASE WHEN COALESCE(aqc.allogneic_blood_transfusion, 0) <> 0 OR COALESCE(aqc.blood_transfusion_400, 0) <> 0 THEN 1 ELSE 0 END, CASE WHEN COALESCE(aqc.autolog_blood_transfusn, 0) <> 0 OR COALESCE(aqc.autologous_blood_400, 0) <> 0 THEN 1 ELSE 0 END) > 0 THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS INTRAOP_TRANS_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(ar.realopername, op.designedoptname, op.optbody, '') LIKE '%自体%' OR (COALESCE(ar.summarycontent, '') || ' ' || COALESCE(ar.blood, '') || ' ' || COALESCE(ar.bloodin, '') || ' ' || COALESCE(ar.autoblood, '') || ' ' || CASE WHEN COALESCE(aqc.autolog_blood_transfusn, 0) <> 0 OR COALESCE(aqc.autologous_blood_400, 0) <> 0 THEN '自体血' ELSE '' END) LIKE '%自体%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS AUTOTRANS_FLAG,
    '98176' AS PERIOP_DEATH_FLAG
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_NUM = ie.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN tmp.tmp_inp_qctag_encounter_05_diag dx
    ON m.ENCOUNTER_ID = dx.ENCOUNTER_ID
LEFT JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
LEFT JOIN ods_wn_sm.th_busi_anaes_quality_control aqc
    ON op.regoptid = aqc.regoptid
WHERE
    COALESCE(op.lake_del_flag, 0) = 0
    AND COALESCE(aqc.lake_del_flag, 0) = 0
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_encounter_07_emr
(
    ENCOUNTER_ID varchar(64),
    SUP_DOC_ROUND_STD_FLAG varchar(8),
    DIFF_CASE_DISC_FLAG varchar(8),
    DISC_CONC_REC_FLAG varchar(8),
    DEATH_CASE_5D_DISC_FLAG varchar(8),
    MED_ORG_DEATH_DISC_FLAG varchar(8),
    MED_DISPUTE_FLAG varchar(8),
    DIR_HOST_DEATH_DISC_FLAG varchar(8),
    AIRT_SURG_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_07_emr
(
    ENCOUNTER_ID,
    SUP_DOC_ROUND_STD_FLAG,
    DIFF_CASE_DISC_FLAG,
    DISC_CONC_REC_FLAG,
    DEATH_CASE_5D_DISC_FLAG,
    MED_ORG_DEATH_DISC_FLAG,
    MED_DISPUTE_FLAG,
    DIR_HOST_DEATH_DISC_FLAG,
    AIRT_SURG_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') ~ '(上级医师查房|主任医师查房|主治医师查房)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS SUP_DOC_ROUND_STD_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') LIKE '%疑难病例讨论%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DIFF_CASE_DISC_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') ~ '(讨论结论|讨论意见|结论)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DISC_CONC_REC_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') ~ '(死亡病例讨论|死亡讨论)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DEATH_CASE_5D_DISC_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') ~ '(医务科|医疗机构|院级).*死亡.*讨论' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS MED_ORG_DEATH_DISC_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') LIKE '%医疗纠纷%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS MED_DISPUTE_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') ~ '(科主任|主任).*主持.*死亡.*讨论' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DIR_HOST_DEATH_DISC_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(sec.inp_emr_content_plain_text, '') ~ '(人工气道|气管插管|气管切开)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS AIRT_SURG_FLAG
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inpatient_emr_content sec
    ON m.ENCOUNTER_ID_NUM = sec.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = sec.hospital_soid
    AND sec.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_encounter_08_newborn
(
    ENCOUNTER_ID varchar(64),
    NEWBORN_COUNT numeric(9,2)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_08_newborn
(
    ENCOUNTER_ID,
    NEWBORN_COUNT
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COUNT(nb.mat_dlv_newborn_id)::numeric(9,2) AS NEWBORN_COUNT
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
    ON m.ENCOUNTER_ID_NUM = nb.mother_encounter_id
    AND m.SOURCE_HOSPITAL_SOID = nb.hospital_soid
    AND nb.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_encounter_09_readmit
(
    ENCOUNTER_ID varchar(64),
    UNPLAN_READMIT_FLAG varchar(8),
    UNPLAN_READMIT31D_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_encounter_09_readmit
(
    ENCOUNTER_ID,
    UNPLAN_READMIT_FLAG,
    UNPLAN_READMIT31D_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE WHEN COUNT(prev.encounter_id) > 0 AND COALESCE(MAX(ie.revisit_appointment_flag), 0) = 0 THEN '98175' ELSE '98176' END AS UNPLAN_READMIT_FLAG,
    CASE WHEN COUNT(prev.encounter_id) > 0 AND COALESCE(MAX(ie.revisit_appointment_flag), 0) = 0 THEN '98175' ELSE '98176' END AS UNPLAN_READMIT31D_FLAG
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_NUM = ie.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter prev
    ON prev.person_id = ie.person_id
    AND prev.hospital_soid = ie.hospital_soid
    AND prev.encounter_id <> ie.encounter_id
    AND prev.discharged_at < ie.first_admitted_to_ward_at
    AND prev.discharged_at >= ie.first_admitted_to_ward_at - INTERVAL '31 days'
    AND prev.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_99_final;

CREATE TABLE tmp.tmp_inp_qctag_encounter_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    FIRST_EXAM_THER_AT TIMESTAMP,
    FIRST_TRANS_AT TIMESTAMP,
    DEATH_AT TIMESTAMP,
    MAHP_UPLOAD_AT TIMESTAMP,
    HQMS_FEED_AT TIMESTAMP,
    TOTAL_COST numeric(19,4),
    NURSING_GRADE_CODE varchar(64),
    NURSING_GRADE_NO varchar(32),
    NURSING_GRADE_NAME varchar(64),
    CASE_NO varchar(32),
    HQMS_UPLOAD_FLAG varchar(8),
    OPER_L3_COMPL_FLAG varchar(8),
    OPER_L3_FLAG varchar(8),
    OPER_L4_COMPL_FLAG varchar(8),
    OPER_L4_FLAG varchar(8),
    INP_48H_TRANS_FLAG varchar(8),
    ICU_TRANS_FLAG varchar(8),
    ICU_FLAG varchar(8),
    INP_8H_ORD_FLAG varchar(8),
    SUP_DOC_ROUND_STD_FLAG varchar(8),
    SURGERY_FLAG varchar(8),
    UNPLAN_OP_FLAG varchar(8),
    UNPLAN_REOP_FLAG varchar(8),
    UNPLAN_REOP48H_FLAG varchar(8),
    UNPLAN_REOP31D_FLAG varchar(8),
    UNPLAN_READMIT_FLAG varchar(8),
    UNPLAN_READMIT31D_FLAG varchar(8),
    DISCH_NUR_LV1_SPEC_FLAG varchar(8),
    DIFF_CASE_DISC_FLAG varchar(8),
    DISC_CONC_REC_FLAG varchar(8),
    HIGH_ABN_COST_PAT_FLAG varchar(8),
    DEATH_CASE_5D_DISC_FLAG varchar(8),
    MED_ORG_DEATH_DISC_FLAG varchar(8),
    MED_DISPUTE_FLAG varchar(8),
    DIR_HOST_DEATH_DISC_FLAG varchar(8),
    HQMS_DEATH_UPLOAD_FLAG varchar(8),
    DEATH_UPLOAD_FLAG varchar(8),
    OPER_CMPL_FLAG varchar(8),
    TRANS_FLAG varchar(8),
    INTRAOP_TRANS_FLAG varchar(8),
    AUTOTRANS_FLAG varchar(8),
    AIRT_SURG_FLAG varchar(8),
    IRREV_DISCH_FLAG varchar(8),
    DEATH_FLAG varchar(8),
    PERIOP_DEATH_FLAG varchar(8),
	PED_DEPT_FLAG varchar(8),
    NEWBORN_COUNT numeric(9,2),
    INP_DAY_COUNT numeric(9,2),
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

INSERT INTO tmp.tmp_inp_qctag_encounter_99_final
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
    DEATH_AT,
    MAHP_UPLOAD_AT,
    HQMS_FEED_AT,
    TOTAL_COST,
    NURSING_GRADE_CODE,
    NURSING_GRADE_NO,
    NURSING_GRADE_NAME,
    CASE_NO,
    HQMS_UPLOAD_FLAG,
    OPER_L3_COMPL_FLAG,
    OPER_L3_FLAG,
    OPER_L4_COMPL_FLAG,
    OPER_L4_FLAG,
    INP_48H_TRANS_FLAG,
    ICU_TRANS_FLAG,
    ICU_FLAG,
    INP_8H_ORD_FLAG,
    SUP_DOC_ROUND_STD_FLAG,
    SURGERY_FLAG,
    UNPLAN_OP_FLAG,
    UNPLAN_REOP_FLAG,
    UNPLAN_REOP48H_FLAG,
    UNPLAN_REOP31D_FLAG,
    UNPLAN_READMIT_FLAG,
    UNPLAN_READMIT31D_FLAG,
    DISCH_NUR_LV1_SPEC_FLAG,
    DIFF_CASE_DISC_FLAG,
    DISC_CONC_REC_FLAG,
    HIGH_ABN_COST_PAT_FLAG,
    DEATH_CASE_5D_DISC_FLAG,
    MED_ORG_DEATH_DISC_FLAG,
    MED_DISPUTE_FLAG,
    DIR_HOST_DEATH_DISC_FLAG,
    HQMS_DEATH_UPLOAD_FLAG,
    DEATH_UPLOAD_FLAG,
    OPER_CMPL_FLAG,
    TRANS_FLAG,
    INTRAOP_TRANS_FLAG,
    AUTOTRANS_FLAG,
    AIRT_SURG_FLAG,
    IRREV_DISCH_FLAG,
    DEATH_FLAG,
    PERIOP_DEATH_FLAG,
	PED_DEPT_FLAG,
    NEWBORN_COUNT,
    INP_DAY_COUNT,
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
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    b.PERSON_ID AS PERSON_ID,
    b.FULL_NAME AS FULL_NAME,
    b.BIRTH_DATE AS BIRTH_DATE,
    b.GENDER_CODE AS GENDER_CODE,
    b.GENDER_NO AS GENDER_NO,
    b.GENDER_NAME AS GENDER_NAME,
    b.DEPT_ID AS DEPT_ID,
    b.DEPT_NO AS DEPT_NO,
    b.DEPT_NAME AS DEPT_NAME,
    b.ADMIT_AT AS ADMIT_AT,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    od.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
    tr.FIRST_TRANS_AT AS FIRST_TRANS_AT,
    b.DEATH_AT AS DEATH_AT,
    b.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
    b.HQMS_FEED_AT AS HQMS_FEED_AT,
    COALESCE(cost.TOTAL_COST, 0) AS TOTAL_COST,
    od.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
    od.NURSING_GRADE_NO AS NURSING_GRADE_NO,
    od.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
    b.CASE_NO AS CASE_NO,
    b.HQMS_UPLOAD_FLAG AS HQMS_UPLOAD_FLAG,
    sg.OPER_L3_COMPL_FLAG AS OPER_L3_COMPL_FLAG,
    sg.OPER_L3_FLAG AS OPER_L3_FLAG,
    sg.OPER_L4_COMPL_FLAG AS OPER_L4_COMPL_FLAG,
    sg.OPER_L4_FLAG AS OPER_L4_FLAG,
    tr.INP_48H_TRANS_FLAG AS INP_48H_TRANS_FLAG,
    tr.ICU_TRANS_FLAG AS ICU_TRANS_FLAG,
    tr.ICU_FLAG AS ICU_FLAG,
    od.INP_8H_ORD_FLAG AS INP_8H_ORD_FLAG,
    emr.SUP_DOC_ROUND_STD_FLAG AS SUP_DOC_ROUND_STD_FLAG,
    sg.SURGERY_FLAG AS SURGERY_FLAG,
    sg.UNPLAN_OP_FLAG AS UNPLAN_OP_FLAG,
    sg.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG,
    sg.UNPLAN_REOP48H_FLAG AS UNPLAN_REOP48H_FLAG,
    sg.UNPLAN_REOP31D_FLAG AS UNPLAN_REOP31D_FLAG,
    rd.UNPLAN_READMIT_FLAG AS UNPLAN_READMIT_FLAG,
    rd.UNPLAN_READMIT31D_FLAG AS UNPLAN_READMIT31D_FLAG,
    od.DISCH_NUR_LV1_SPEC_FLAG AS DISCH_NUR_LV1_SPEC_FLAG,
    emr.DIFF_CASE_DISC_FLAG AS DIFF_CASE_DISC_FLAG,
    emr.DISC_CONC_REC_FLAG AS DISC_CONC_REC_FLAG,
    cost.HIGH_ABN_COST_PAT_FLAG AS HIGH_ABN_COST_PAT_FLAG,
    emr.DEATH_CASE_5D_DISC_FLAG AS DEATH_CASE_5D_DISC_FLAG,
    emr.MED_ORG_DEATH_DISC_FLAG AS MED_ORG_DEATH_DISC_FLAG,
    emr.MED_DISPUTE_FLAG AS MED_DISPUTE_FLAG,
    emr.DIR_HOST_DEATH_DISC_FLAG AS DIR_HOST_DEATH_DISC_FLAG,
    CASE WHEN b.DEATH_FLAG = '98175' AND b.HQMS_UPLOAD_FLAG = '98175' THEN '98175' ELSE '98176' END AS HQMS_DEATH_UPLOAD_FLAG,
    CASE WHEN b.DEATH_FLAG = '98175' AND b.HQMS_UPLOAD_FLAG = '98175' THEN '98175' ELSE '98176' END AS DEATH_UPLOAD_FLAG,
    sg.OPER_CMPL_FLAG AS OPER_CMPL_FLAG,
    sg.TRANS_FLAG AS TRANS_FLAG,
    sg.INTRAOP_TRANS_FLAG AS INTRAOP_TRANS_FLAG,
    sg.AUTOTRANS_FLAG AS AUTOTRANS_FLAG,
    emr.AIRT_SURG_FLAG AS AIRT_SURG_FLAG,
    b.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG,
    CASE WHEN b.DEATH_FLAG = '98175' OR sg.PERIOP_DEATH_FLAG = '98175' THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    sg.PERIOP_DEATH_FLAG AS PERIOP_DEATH_FLAG,
	tr.PED_DEPT_FLAG AS PED_DEPT_FLAG,
    COALESCE(nb.NEWBORN_COUNT, 0) AS NEWBORN_COUNT,
    b.INP_DAY_COUNT AS INP_DAY_COUNT,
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
FROM tmp.tmp_inp_qctag_encounter_01_base b
LEFT JOIN tmp.tmp_inp_qctag_encounter_02_transfer tr
    ON b.ENCOUNTER_ID = tr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_03_order od
    ON b.ENCOUNTER_ID = od.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_04_cost cost
    ON b.ENCOUNTER_ID = cost.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_06_surg sg
    ON b.ENCOUNTER_ID = sg.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_07_emr emr
    ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_08_newborn nb
    ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_09_readmit rd
    ON b.ENCOUNTER_ID = rd.ENCOUNTER_ID;

DELETE FROM public.INP_QCTAG_ENCOUNTER t
USING tmp.tmp_inp_qctag_encounter_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND t.SYS_SOID = m.SYS_SOID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;

INSERT INTO public.INP_QCTAG_ENCOUNTER
(
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    FIRST_EXAM_THER_AT, -- 首次检查或治疗医嘱时间
    FIRST_TRANS_AT, -- 首次转科时间
    DEATH_AT, -- 死亡时间
    MAHP_UPLOAD_AT, -- 病案审核时间，替代病案首页上传时间
    HQMS_FEED_AT, -- 病案归档时间，替代HQMS反馈时间
    TOTAL_COST, -- 住院账单费用合计
    NURSING_GRADE_CODE, -- 护理级别代码
    NURSING_GRADE_NO, -- 护理级别编号
    NURSING_GRADE_NAME, -- 护理级别名称
    CASE_NO, -- 病案号
    HQMS_UPLOAD_FLAG, -- 病案审核或归档标志
    OPER_L3_COMPL_FLAG, -- 三级手术并发症标志
    OPER_L3_FLAG, -- 三级手术标志
    OPER_L4_COMPL_FLAG, -- 四级手术并发症标志
    OPER_L4_FLAG, -- 四级手术标志
    INP_48H_TRANS_FLAG, -- 入院48小时内转科标志
    ICU_TRANS_FLAG, -- ICU转科标志
    ICU_FLAG, -- ICU入住标志
    INP_8H_ORD_FLAG, -- 入院8小时内检查或治疗医嘱标志
    SUP_DOC_ROUND_STD_FLAG, -- 上级医师查房记录标志
    SURGERY_FLAG, -- 手术患者标志
    UNPLAN_OP_FLAG, -- 非计划手术标志
    UNPLAN_REOP_FLAG, -- 非计划再次手术标志
    UNPLAN_REOP48H_FLAG, -- 48小时内非计划再次手术标志
    UNPLAN_REOP31D_FLAG, -- 31天内非计划再次手术标志
    UNPLAN_READMIT_FLAG, -- 非计划再次住院标志
    UNPLAN_READMIT31D_FLAG, -- 31天内非计划再次住院标志
    DISCH_NUR_LV1_SPEC_FLAG, -- 出院时特级或一级护理标志
    DIFF_CASE_DISC_FLAG, -- 疑难病例讨论标志
    DISC_CONC_REC_FLAG, -- 讨论结论记入病历标志
    HIGH_ABN_COST_PAT_FLAG, -- 高额异常费用患者标志
    DEATH_CASE_5D_DISC_FLAG, -- 死亡病例5日内讨论标志
    MED_ORG_DEATH_DISC_FLAG, -- 医疗机构死亡讨论标志
    MED_DISPUTE_FLAG, -- 医疗纠纷标志
    DIR_HOST_DEATH_DISC_FLAG, -- 科主任主持死亡讨论标志
    HQMS_DEATH_UPLOAD_FLAG, -- HQMS死亡病例上传标志
    DEATH_UPLOAD_FLAG, -- 死亡病例上传标志
    OPER_CMPL_FLAG, -- 手术并发症标志
    TRANS_FLAG, -- 输血或用血标志
    INTRAOP_TRANS_FLAG, -- 术中输血标志
    AUTOTRANS_FLAG, -- 自体输血标志
    AIRT_SURG_FLAG, -- 人工气道相关手术标志
    IRREV_DISCH_FLAG, -- 非医嘱离院或不可逆转归标志
    DEATH_FLAG, -- 死亡标志
    PERIOP_DEATH_FLAG, -- 围手术期死亡标志
	PED_DEPT_FLAG, -- 儿科标志
    NEWBORN_COUNT, -- 新生儿数量
    INP_DAY_COUNT, -- 住院天数
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 源院区ID
    HOSPITAL_AREA_NO, -- 源院区编号
    HOSP_SCOPE_SOID, -- 机构SOID
    HOSPITAL_SOID, -- 院区SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编号
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT, -- 首次检查或治疗医嘱时间
    f.FIRST_TRANS_AT AS FIRST_TRANS_AT, -- 首次转科时间
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT, -- 病案审核时间，替代病案首页上传时间
    f.HQMS_FEED_AT AS HQMS_FEED_AT, -- 病案归档时间，替代HQMS反馈时间
    f.TOTAL_COST AS TOTAL_COST, -- 住院账单费用合计
    f.NURSING_GRADE_CODE AS NURSING_GRADE_CODE, -- 护理级别代码
    f.NURSING_GRADE_NO AS NURSING_GRADE_NO, -- 护理级别编号
    f.NURSING_GRADE_NAME AS NURSING_GRADE_NAME, -- 护理级别名称
    f.CASE_NO AS CASE_NO, -- 病案号
    f.HQMS_UPLOAD_FLAG AS HQMS_UPLOAD_FLAG, -- 病案审核或归档标志
    f.OPER_L3_COMPL_FLAG AS OPER_L3_COMPL_FLAG, -- 三级手术并发症标志
    f.OPER_L3_FLAG AS OPER_L3_FLAG, -- 三级手术标志
    f.OPER_L4_COMPL_FLAG AS OPER_L4_COMPL_FLAG, -- 四级手术并发症标志
    f.OPER_L4_FLAG AS OPER_L4_FLAG, -- 四级手术标志
    f.INP_48H_TRANS_FLAG AS INP_48H_TRANS_FLAG, -- 入院48小时内转科标志
    f.ICU_TRANS_FLAG AS ICU_TRANS_FLAG, -- ICU转科标志
    f.ICU_FLAG AS ICU_FLAG, -- ICU入住标志
    f.INP_8H_ORD_FLAG AS INP_8H_ORD_FLAG, -- 入院8小时内检查或治疗医嘱标志
    f.SUP_DOC_ROUND_STD_FLAG AS SUP_DOC_ROUND_STD_FLAG, -- 上级医师查房记录标志
    f.SURGERY_FLAG AS SURGERY_FLAG, -- 手术患者标志
    f.UNPLAN_OP_FLAG AS UNPLAN_OP_FLAG, -- 非计划手术标志
    f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG, -- 非计划再次手术标志
    f.UNPLAN_REOP48H_FLAG AS UNPLAN_REOP48H_FLAG, -- 48小时内非计划再次手术标志
    f.UNPLAN_REOP31D_FLAG AS UNPLAN_REOP31D_FLAG, -- 31天内非计划再次手术标志
    f.UNPLAN_READMIT_FLAG AS UNPLAN_READMIT_FLAG, -- 非计划再次住院标志
    f.UNPLAN_READMIT31D_FLAG AS UNPLAN_READMIT31D_FLAG, -- 31天内非计划再次住院标志
    f.DISCH_NUR_LV1_SPEC_FLAG AS DISCH_NUR_LV1_SPEC_FLAG, -- 出院时特级或一级护理标志
    f.DIFF_CASE_DISC_FLAG AS DIFF_CASE_DISC_FLAG, -- 疑难病例讨论标志
    f.DISC_CONC_REC_FLAG AS DISC_CONC_REC_FLAG, -- 讨论结论记入病历标志
    f.HIGH_ABN_COST_PAT_FLAG AS HIGH_ABN_COST_PAT_FLAG, -- 高额异常费用患者标志
    f.DEATH_CASE_5D_DISC_FLAG AS DEATH_CASE_5D_DISC_FLAG, -- 死亡病例5日内讨论标志
    f.MED_ORG_DEATH_DISC_FLAG AS MED_ORG_DEATH_DISC_FLAG, -- 医疗机构死亡讨论标志
    f.MED_DISPUTE_FLAG AS MED_DISPUTE_FLAG, -- 医疗纠纷标志
    f.DIR_HOST_DEATH_DISC_FLAG AS DIR_HOST_DEATH_DISC_FLAG, -- 科主任主持死亡讨论标志
    f.HQMS_DEATH_UPLOAD_FLAG AS HQMS_DEATH_UPLOAD_FLAG, -- HQMS死亡病例上传标志
    f.DEATH_UPLOAD_FLAG AS DEATH_UPLOAD_FLAG, -- 死亡病例上传标志
    f.OPER_CMPL_FLAG AS OPER_CMPL_FLAG, -- 手术并发症标志
    f.TRANS_FLAG AS TRANS_FLAG, -- 输血或用血标志
    f.INTRAOP_TRANS_FLAG AS INTRAOP_TRANS_FLAG, -- 术中输血标志
    f.AUTOTRANS_FLAG AS AUTOTRANS_FLAG, -- 自体输血标志
    f.AIRT_SURG_FLAG AS AIRT_SURG_FLAG, -- 人工气道相关手术标志
    f.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG, -- 非医嘱离院或不可逆转归标志
    f.DEATH_FLAG AS DEATH_FLAG, -- 死亡标志
    f.PERIOP_DEATH_FLAG AS PERIOP_DEATH_FLAG, -- 围手术期死亡标志
	f.PED_DEPT_FLAG AS PED_DEPT_FLAG, -- 儿科标志
    f.NEWBORN_COUNT AS NEWBORN_COUNT, -- 新生儿数量
    f.INP_DAY_COUNT AS INP_DAY_COUNT, -- 住院天数
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 源院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 源院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 机构SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 院区SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_encounter_99_final f;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_99_final;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_09_readmit;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_08_newborn;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_07_emr;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_06_surg;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_05_diag;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_04_cost;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_03_order;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_02_transfer;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_01_base;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_main;

