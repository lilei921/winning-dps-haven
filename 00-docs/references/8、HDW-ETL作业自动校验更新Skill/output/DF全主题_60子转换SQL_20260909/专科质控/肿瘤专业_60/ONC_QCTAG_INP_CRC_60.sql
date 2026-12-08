-- group: QC-肿瘤专业
-- job_id: 503029855358019585
-- job_name: ONC_QCTAG_INP_CRC_60
-- job_update_time: 2026-07-02 15:13:02
-- exported_at: 2026-07-07T10:28:03
-- ============================================================
-- ONC_QCTAG_INP_CRC 肿瘤专业 HDW 抽取脚本
-- 目标表: public.ONC_QCTAG_INP_CRC
-- 源库: HDW source schema，命中路由清单按 ods_win60 或 ods_wn_sm
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是、98176=否 输出，不使用通配字段和公共表表达式。
-- 业务范围: 结直肠癌住院病例，主诊断来自 ods_win60.inp_patient_enc_diagnosis。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_main;

CREATE TABLE tmp.tmp_onc_qctag_inp_crc_main
(
    ENCOUNTER_ID varchar(64),
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    encounter_reg_no varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO
    tmp.tmp_onc_qctag_inp_crc_main
(
    ENCOUNTER_ID,
    source_encounter_id,
    source_hospital_soid,
    encounter_reg_no,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) AS encounter_reg_no,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
    ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) AS encounter_reg_no,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
    ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) AS encounter_reg_no,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
    ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) AS encounter_reg_no,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
    ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) AS encounter_reg_no,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
    ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) AS encounter_reg_no,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
    ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
INNER JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_onc_qctag_inp_crc_main_key
ON tmp.tmp_onc_qctag_inp_crc_main
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_01_base;

CREATE TABLE tmp.tmp_onc_qctag_inp_crc_01_base
(
    ENCOUNTER_ID varchar(64),
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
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
    DEPT_ID varchar(64),
    DEPT_NO varchar(64),
    DEPT_NAME varchar(128),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    CURRENT_STATUS varchar(64),
    DISCHARGE_OUTCOME_CODE varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp,
    SYS_DATA_SOURCE varchar(64),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO
    tmp.tmp_onc_qctag_inp_crc_01_base
(
    ENCOUNTER_ID,
    source_encounter_id,
    source_hospital_soid,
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    CURRENT_STATUS,
    DISCHARGE_OUTCOME_CODE,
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
    m.source_encounter_id,
    m.source_hospital_soid,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    COALESCE(ie.full_name, ir.full_name) AS FULL_NAME,
    COALESCE(ir.birth_date, ie.birth_date) AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(ie.modified_at, ie.created_at, ie.discharged_from_hospital_at, ie.first_admitted_to_ward_at) AS RECORD_AT,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    CAST(ie.current_dept_no AS VARCHAR) AS DEPT_NO,
    CAST(ie.current_dept_name AS VARCHAR) AS DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.discharge_outcome_code AS VARCHAR) AS DISCHARGE_OUTCOME_CODE,
    m.HOSPITAL_AREA_ID,
    m.HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(ie.is_del, 0) AS smallint) AS IS_DEL,
    COALESCE(ie.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(ie.modified_at, clock_timestamp()) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_onc_qctag_inp_crc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON m.source_encounter_id = ir.encounter_id
    AND m.source_hospital_soid = ir.hospital_soid
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
    COALESCE(ie.is_del, 0) = 0
;

CREATE INDEX idx_tmp_onc_qctag_inp_crc_01_base_key
ON tmp.tmp_onc_qctag_inp_crc_01_base
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_02_dx;

CREATE TABLE tmp.tmp_onc_qctag_inp_crc_02_dx
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    clin_tnm_text varchar(128),
    path_tnm_text varchar(128),
    has_lc integer,
    has_hcc integer,
    has_cc integer,
    has_tc integer,
    has_crc integer,
    has_pc integer,
    has_bc integer,
    has_rc integer,
    has_ec integer,
    has_gc integer
);

INSERT INTO
    tmp.tmp_onc_qctag_inp_crc_02_dx
(
    source_encounter_id,
    source_hospital_soid,
    clin_tnm_text,
    path_tnm_text,
    has_lc,
    has_hcc,
    has_cc,
    has_tc,
    has_crc,
    has_pc,
    has_bc,
    has_rc,
    has_ec,
    has_gc
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN dx.diagnosis_desc LIKE '%TNM%' OR dx.diagnosis_desc LIKE '%分期%' THEN dx.diagnosis_desc END) AS clin_tnm_text,
    MAX(CASE WHEN dx.diagnosis_desc LIKE '%pTNM%' OR dx.diagnosis_desc LIKE '%病理分期%' THEN dx.diagnosis_desc END) AS path_tnm_text,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C34%' OR dx.diagnosis_desc LIKE '%肺癌%' OR dx.diagnosis_desc LIKE '%肺恶性肿瘤%' THEN 1 ELSE 0 END) AS has_lc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C22%' OR dx.diagnosis_desc LIKE '%肝癌%' OR dx.diagnosis_desc LIKE '%肝细胞癌%' THEN 1 ELSE 0 END) AS has_hcc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C53%' OR dx.diagnosis_desc LIKE '%宫颈癌%' OR dx.diagnosis_desc LIKE '%宫颈恶性肿瘤%' THEN 1 ELSE 0 END) AS has_cc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C73%' OR dx.diagnosis_desc LIKE '%甲状腺癌%' THEN 1 ELSE 0 END) AS has_tc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C18%' OR dx.diagnosis_no LIKE 'C19%' OR dx.diagnosis_no LIKE 'C20%' OR dx.diagnosis_desc LIKE '%结直肠癌%' OR dx.diagnosis_desc LIKE '%结肠癌%' OR dx.diagnosis_desc LIKE '%直肠癌%' THEN 1 ELSE 0 END) AS has_crc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C61%' OR dx.diagnosis_desc LIKE '%前列腺癌%' THEN 1 ELSE 0 END) AS has_pc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C50%' OR dx.diagnosis_desc LIKE '%乳腺癌%' THEN 1 ELSE 0 END) AS has_bc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C64%' OR dx.diagnosis_desc LIKE '%肾癌%' OR dx.diagnosis_desc LIKE '%肾细胞癌%' THEN 1 ELSE 0 END) AS has_rc,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C15%' OR dx.diagnosis_desc LIKE '%食管癌%' THEN 1 ELSE 0 END) AS has_ec,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'C16%' OR dx.diagnosis_desc LIKE '%胃癌%' THEN 1 ELSE 0 END) AS has_gc
FROM
    tmp.tmp_onc_qctag_inp_crc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.source_encounter_id = dx.encounter_id
    AND m.source_hospital_soid = dx.hospital_soid
WHERE
    COALESCE(dx.is_del, 0) = 0
    AND dx.diagnosis_pri_sec_code = 98451
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_onc_qctag_inp_crc_02_dx_key
ON tmp.tmp_onc_qctag_inp_crc_02_dx
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_03_order;

CREATE TABLE tmp.tmp_onc_qctag_inp_crc_03_order
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_tumor_drug integer,
    has_radiotherapy integer,
    has_precise_radiotherapy integer,
    has_interventional integer,
    has_her2_targeted integer,
    has_endocrine integer,
    has_onc_qc_016 integer,
    first_tumor_drug_at timestamp,
    first_nonsurg_treat_at timestamp,
    first_radiotherapy_at timestamp
);

INSERT INTO
    tmp.tmp_onc_qctag_inp_crc_03_order
(
    source_encounter_id,
    source_hospital_soid,
    has_tumor_drug,
    has_radiotherapy,
    has_precise_radiotherapy,
    has_interventional,
    has_her2_targeted,
    has_endocrine,
    has_onc_qc_016,
    first_tumor_drug_at,
    first_nonsurg_treat_at,
    first_radiotherapy_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN oi.order_item_content LIKE '%化疗%' OR oi.order_item_content LIKE '%抗肿瘤%' OR oi.order_item_content LIKE '%靶向%' OR oi.order_item_content LIKE '%免疫治疗%' OR oi.order_item_content LIKE '%内分泌治疗%' THEN 1 ELSE 0 END) AS has_tumor_drug,
    MAX(CASE WHEN oi.order_item_content LIKE '%放疗%' OR oi.order_item_content LIKE '%IMRT%' OR oi.order_item_content LIKE '%IGRT%' OR oi.order_item_content LIKE '%SBRT%' OR oi.order_item_content LIKE '%VMAT%' OR oi.order_item_content LIKE '%质子%' OR oi.order_item_content LIKE '%重离子%' OR oi.order_item_content LIKE '%TOMO%' THEN 1 ELSE 0 END) AS has_radiotherapy,
    MAX(CASE WHEN oi.order_item_content LIKE '%IMRT%' OR oi.order_item_content LIKE '%IGRT%' OR oi.order_item_content LIKE '%3DCRT%' OR oi.order_item_content LIKE '%SBRT%' OR oi.order_item_content LIKE '%VMAT%' OR oi.order_item_content LIKE '%TOMO%' THEN 1 ELSE 0 END) AS has_precise_radiotherapy,
    MAX(CASE WHEN oi.order_item_content LIKE '%介入%' OR oi.order_item_content LIKE '%TACE%' OR oi.order_item_content LIKE '%消融%' OR oi.order_item_content LIKE '%射频%' OR oi.order_item_content LIKE '%微波%' THEN 1 ELSE 0 END) AS has_interventional,
    MAX(CASE WHEN oi.order_item_content LIKE '%曲妥珠单抗%' OR oi.order_item_content LIKE '%帕妥珠单抗%' OR oi.order_item_content LIKE '%HER%' THEN 1 ELSE 0 END) AS has_her2_targeted,
    MAX(CASE WHEN oi.order_item_content LIKE '%内分泌%' OR oi.order_item_content LIKE '%他莫昔芬%' OR oi.order_item_content LIKE '%来曲唑%' OR oi.order_item_content LIKE '%阿那曲唑%' THEN 1 ELSE 0 END) AS has_endocrine,
    MAX(CASE WHEN oi.order_item_content LIKE '%术中死亡%' THEN 1 ELSE 0 END) AS has_onc_qc_016,
    MIN(CASE WHEN oi.order_item_content LIKE '%化疗%' OR oi.order_item_content LIKE '%抗肿瘤%' OR oi.order_item_content LIKE '%靶向%' OR oi.order_item_content LIKE '%免疫治疗%' OR oi.order_item_content LIKE '%内分泌治疗%' THEN oi.created_at END) AS first_tumor_drug_at,
    MIN(CASE WHEN oi.order_item_content LIKE '%化疗%' OR oi.order_item_content LIKE '%靶向%' OR oi.order_item_content LIKE '%免疫治疗%' OR oi.order_item_content LIKE '%内分泌治疗%' OR oi.order_item_content LIKE '%放疗%' OR oi.order_item_content LIKE '%介入%' OR oi.order_item_content LIKE '%消融%' THEN oi.created_at END) AS first_nonsurg_treat_at,
    MIN(CASE WHEN oi.order_item_content LIKE '%放疗%' THEN oi.created_at END) AS first_radiotherapy_at
FROM
    tmp.tmp_onc_qctag_inp_crc_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_onc_qctag_inp_crc_03_order_key
ON tmp.tmp_onc_qctag_inp_crc_03_order
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_04_surg;

CREATE TABLE tmp.tmp_onc_qctag_inp_crc_04_surg
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_surgery integer,
    has_minimally_invasive integer,
    has_lymph_node integer,
    has_onc_qc_016 integer,
    first_surg_at timestamp
);

INSERT INTO
    tmp.tmp_onc_qctag_inp_crc_04_surg
(
    source_encounter_id,
    source_hospital_soid,
    has_surgery,
    has_minimally_invasive,
    has_lymph_node,
    has_onc_qc_016,
    first_surg_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN op.designedoptname LIKE '%切除%' OR op.designedoptname LIKE '%根治%' OR op.designedoptname LIKE '%手术%' OR op.designedoptname LIKE '%淋巴结清扫%' OR ar.realopername LIKE '%切除%' OR ar.realopername LIKE '%根治%' OR ar.realopername LIKE '%手术%' THEN 1 ELSE 0 END) AS has_surgery,
    MAX(CASE WHEN op.designedoptname LIKE '%腔镜%' OR op.designedoptname LIKE '%机器人%' OR op.designedoptname LIKE '%微创%' OR ar.realopername LIKE '%腔镜%' OR ar.realopername LIKE '%机器人%' OR ar.realopername LIKE '%微创%' THEN 1 ELSE 0 END) AS has_minimally_invasive,
    MAX(CASE WHEN op.designedoptname LIKE '%淋巴结%' OR op.designedoptname LIKE '%前哨%' OR ar.realopername LIKE '%淋巴结%' OR ar.realopername LIKE '%前哨%' THEN 1 ELSE 0 END) AS has_lymph_node,
    MAX(CASE WHEN op.designedoptname LIKE '%术中死亡%' OR ar.realopername LIKE '%术中死亡%' THEN 1 ELSE 0 END) AS has_onc_qc_016,
    MIN(CAST(NULLIF(ar.operstarttime, '') AS TIMESTAMP)) AS first_surg_at
FROM
    tmp.tmp_onc_qctag_inp_crc_main m
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON m.encounter_reg_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
WHERE
    COALESCE(op.lake_del_flag, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_onc_qctag_inp_crc_04_surg_key
ON tmp.tmp_onc_qctag_inp_crc_04_surg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_05_emr;

CREATE TABLE tmp.tmp_onc_qctag_inp_crc_05_emr
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_tnm integer,
    has_line1_plan integer,
    has_efficacy_eval integer,
    has_gene_positive integer,
    has_r0 integer,
    has_quality_record integer,
    has_infection integer,
    has_onc_qc_016 integer,
    has_pathology integer,
    has_her2_positive integer,
    has_hr_positive integer,
    has_staging_exam integer,
    has_early_bc integer,
    has_labc integer,
    has_adv_meta_bc integer,
    has_neoadj integer,
    clin_tnm_text varchar(128),
    path_tnm_text varchar(128),
    path_report_at timestamp
);

INSERT INTO
    tmp.tmp_onc_qctag_inp_crc_05_emr
(
    source_encounter_id,
    source_hospital_soid,
    has_tnm,
    has_line1_plan,
    has_efficacy_eval,
    has_gene_positive,
    has_r0,
    has_quality_record,
    has_infection,
    has_onc_qc_016,
    has_pathology,
    has_her2_positive,
    has_hr_positive,
    has_staging_exam,
    has_early_bc,
    has_labc,
    has_adv_meta_bc,
    has_neoadj,
    clin_tnm_text,
    path_tnm_text,
    path_report_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%TNM%' OR ec.inp_emr_content_plain_text LIKE '%CNLC%' OR ec.inp_emr_content_plain_text LIKE '%分期%' THEN 1 ELSE 0 END) AS has_tnm,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%一线推荐%' OR ec.inp_emr_content_plain_text LIKE '%一线方案%' THEN 1 ELSE 0 END) AS has_line1_plan,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%疗效评价%' OR ec.inp_emr_content_plain_text LIKE '%RECIST%' THEN 1 ELSE 0 END) AS has_efficacy_eval,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%基因%阳性%' OR ec.inp_emr_content_plain_text LIKE '%突变阳性%' OR ec.inp_emr_content_plain_text LIKE '%MSI%' THEN 1 ELSE 0 END) AS has_gene_positive,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%R0%' OR ec.inp_emr_content_plain_text LIKE '%完整切除%' OR ec.inp_emr_content_plain_text LIKE '%切缘阴性%' THEN 1 ELSE 0 END) AS has_r0,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%质控%' OR ec.inp_emr_content_plain_text LIKE '%规范%' OR ec.inp_emr_content_plain_text LIKE '%评估%' OR ec.inp_emr_content_plain_text LIKE '%记录%' THEN 1 ELSE 0 END) AS has_quality_record,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%感染%' OR ec.inp_emr_content_plain_text LIKE '%切口感染%' THEN 1 ELSE 0 END) AS has_infection,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%术中死亡%' THEN 1 ELSE 0 END) AS has_onc_qc_016,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%病理%' OR ec.inp_emr_content_plain_text LIKE '%活检%' OR ec.inp_emr_content_plain_text LIKE '%免疫组化%' THEN 1 ELSE 0 END) AS has_pathology,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%HER-2阳性%' OR ec.inp_emr_content_plain_text LIKE '%HER2阳性%' OR ec.inp_emr_content_plain_text LIKE '%FISH%阳性%' THEN 1 ELSE 0 END) AS has_her2_positive,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%ER阳性%' OR ec.inp_emr_content_plain_text LIKE '%PR阳性%' OR ec.inp_emr_content_plain_text LIKE '%激素受体阳性%' THEN 1 ELSE 0 END) AS has_hr_positive,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%CT%' OR ec.inp_emr_content_plain_text LIKE '%MRI%' OR ec.inp_emr_content_plain_text LIKE '%磁共振%' OR ec.inp_emr_content_plain_text LIKE '%PET%' OR ec.inp_emr_content_plain_text LIKE '%超声%' OR ec.inp_emr_content_plain_text LIKE '%内镜%' THEN 1 ELSE 0 END) AS has_staging_exam,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%早期乳腺癌%' THEN 1 ELSE 0 END) AS has_early_bc,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%局部晚期乳腺癌%' THEN 1 ELSE 0 END) AS has_labc,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%晚期转移性乳腺癌%' OR ec.inp_emr_content_plain_text LIKE '%转移性乳腺癌%' THEN 1 ELSE 0 END) AS has_adv_meta_bc,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%新辅助%' THEN 1 ELSE 0 END) AS has_neoadj,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%TNM%' OR ec.inp_emr_content_plain_text LIKE '%CNLC%' OR ec.inp_emr_content_plain_text LIKE '%FIGO%' THEN LEFT(ec.inp_emr_content_plain_text, 128) END) AS clin_tnm_text,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%' OR ec.inp_emr_content_plain_text LIKE '%病理分期%' THEN LEFT(ec.inp_emr_content_plain_text, 128) END) AS path_tnm_text,
    MIN(CASE WHEN ec.inp_emr_content_plain_text LIKE '%病理%' OR ec.inp_emr_content_plain_text LIKE '%活检%' THEN ec.created_at END) AS path_report_at
FROM
    tmp.tmp_onc_qctag_inp_crc_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.source_encounter_id = ec.encounter_id
    AND m.source_hospital_soid = ec.hospital_soid
WHERE
    COALESCE(ec.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_onc_qctag_inp_crc_05_emr_key
ON tmp.tmp_onc_qctag_inp_crc_05_emr
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_99_final;

CREATE TABLE tmp.tmp_onc_qctag_inp_crc_99_final
(
    ENCOUNTER_ID varchar(64), -- 就诊ID
    ENCOUNTER_TYPE_CODE varchar(64), -- 就诊类型代码
    ENCOUNTER_TYPE_NO varchar(64), -- 就诊类型编号
    ENCOUNTER_TYPE_NAME varchar(128), -- 就诊类型名称
    PERSON_ID varchar(64), -- 患者ID
    FULL_NAME varchar(128), -- 患者姓名
    BIRTH_DATE DATE, -- 出生日期
    GENDER_CODE varchar(64), -- 性别代码
    GENDER_NO varchar(64), -- 性别编号
    GENDER_NAME varchar(128), -- 性别名称
    RECORD_AT TIMESTAMP, -- 记录时间
    DEPT_ID varchar(64), -- 科室ID
    DEPT_NO varchar(32), -- 科室编号
    DEPT_NAME varchar(64), -- 科室名称
    ADMIT_AT TIMESTAMP, -- 入院时间
    DISCHARGE_AT TIMESTAMP, -- 出院时间
    CLIN_TNM_CODE varchar(64), -- 临床TNM分期代码
    CLIN_TNM_NO varchar(64), -- 临床TNM分期编号
    PATH_TNM_CODE varchar(64), -- 病理TNM分期代码
    PATH_TNM_NO varchar(64), -- 病理TNM分期编号
    CRC_FLAG varchar(8), -- 结直肠癌病例标志
    FIRST_TRT_FLAG varchar(8), -- 首次治疗标志
    FIRST_NONSURG_TRT_FLAG varchar(8), -- 首次非手术治疗标志
    FIRST_TRT_AT TIMESTAMP, -- 首次治疗时间
    FIRST_TUMOR_DRUG_FLAG varchar(8), -- 首次抗肿瘤药物治疗标志
    FIRST_TUMOR_DRUG_AT TIMESTAMP, -- 首次抗肿瘤药物治疗时间
    ONC_SURG_AT TIMESTAMP, -- 肿瘤手术时间
    PATH_REPORT_AT TIMESTAMP, -- 病理报告时间
    SURG_TRT_FLAG varchar(8), -- 手术治疗标志
    PRE_TRT_CLIN_TNM_FLAG varchar(8), -- 首次治疗前完成临床TNM分期标志
    PRE_TRT_TNM_EXAM_FLAG varchar(8), -- 首次治疗前分期检查策略符合标志
    PRE_NONSURG_PATH_DX_FLAG varchar(8), -- 首次非手术治疗前病理学诊断标志
    NEOADJ_TRT_FLAG varchar(8), -- 新辅助治疗标志
    ONC_QC_006_FLAG varchar(8), -- 首诊局部进展期直肠癌标志
    ONC_QC_009_FLAG varchar(8), -- 靶向治疗和/或免疫治疗标志
    ONC_QC_010_FLAG varchar(8), -- 治疗前基因检测和/或分子检测完成标志
    ONC_QC_011_FLAG varchar(8), -- 未接受新辅助治疗标志
    ONC_QC_012_FLAG varchar(8), -- 术中淋巴结清扫>=12枚标志
    ONC_QC_013_FLAG varchar(8), -- 首诊转移性结直肠癌标志
    ONC_QC_014_FLAG varchar(8), -- 首次化疗标志
    ONC_QC_015_FLAG varchar(8), -- 一线化疗方案标志
    ONC_QC_016_FLAG varchar(8), -- 术中死亡标志
    ONC_QC_017_FLAG varchar(8), -- 术后C级吻合口瘘标志
    ONC_QC_018_FLAG varchar(8), -- 术后完成病理TNM分期标志(结直肠癌)标志
    ONC_QC_019_FLAG varchar(8), -- 非手术治疗标志(结直肠癌)标志
    ONC_QC_020_FLAG varchar(8), -- 非手术治疗后疗效评价标志(结直肠癌)标志
    ONC_QC_021_FLAG varchar(8), -- 同次住院非计划二次手术标志
    CURRENT_STATUS varchar(64), -- 当前状态
    HOSPITAL_AREA_ID varchar(64), -- 院区ID
    HOSPITAL_AREA_NO varchar(64), -- 院区编号
    HOSP_SCOPE_SOID varchar(64), -- 医院范围SOID
    HOSPITAL_SOID varchar(64), -- 医院SOID
    SYS_SOID varchar(64), -- 系统SOID
    IS_DEL SMALLINT, -- 删除标志
    CREATED_AT TIMESTAMP, -- 创建时间
    MODIFIED_AT TIMESTAMP, -- 修改时间
    SYS_DATA_SOURCE varchar(32), -- 系统数据来源
    IS_SYNC varchar(8), -- 同步标志
    LOCAL_CREATED_AT TIMESTAMP, -- 本地创建时间
    LOCAL_MODIFIED_AT TIMESTAMP, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT varchar(64), -- 源表创建时间
    LOCAL_TABLE_CREATED_AT varchar(64) -- 本地表创建时间
);

INSERT INTO
    tmp.tmp_onc_qctag_inp_crc_99_final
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
    RECORD_AT, -- 记录时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    CLIN_TNM_CODE, -- 临床TNM分期代码
    CLIN_TNM_NO, -- 临床TNM分期编号
    PATH_TNM_CODE, -- 病理TNM分期代码
    PATH_TNM_NO, -- 病理TNM分期编号
    CRC_FLAG, -- 结直肠癌病例标志
    FIRST_TRT_FLAG, -- 首次治疗标志
    FIRST_NONSURG_TRT_FLAG, -- 首次非手术治疗标志
    FIRST_TRT_AT, -- 首次治疗时间
    FIRST_TUMOR_DRUG_FLAG, -- 首次抗肿瘤药物治疗标志
    FIRST_TUMOR_DRUG_AT, -- 首次抗肿瘤药物治疗时间
    ONC_SURG_AT, -- 肿瘤手术时间
    PATH_REPORT_AT, -- 病理报告时间
    SURG_TRT_FLAG, -- 手术治疗标志
    PRE_TRT_CLIN_TNM_FLAG, -- 首次治疗前完成临床TNM分期标志
    PRE_TRT_TNM_EXAM_FLAG, -- 首次治疗前分期检查策略符合标志
    PRE_NONSURG_PATH_DX_FLAG, -- 首次非手术治疗前病理学诊断标志
    NEOADJ_TRT_FLAG, -- 新辅助治疗标志
    ONC_QC_006_FLAG, -- 首诊局部进展期直肠癌标志
    ONC_QC_009_FLAG, -- 靶向治疗和/或免疫治疗标志
    ONC_QC_010_FLAG, -- 治疗前基因检测和/或分子检测完成标志
    ONC_QC_011_FLAG, -- 未接受新辅助治疗标志
    ONC_QC_012_FLAG, -- 术中淋巴结清扫>=12枚标志
    ONC_QC_013_FLAG, -- 首诊转移性结直肠癌标志
    ONC_QC_014_FLAG, -- 首次化疗标志
    ONC_QC_015_FLAG, -- 一线化疗方案标志
    ONC_QC_016_FLAG, -- 术中死亡标志
    ONC_QC_017_FLAG, -- 术后C级吻合口瘘标志
    ONC_QC_018_FLAG, -- 术后完成病理TNM分期标志(结直肠癌)标志
    ONC_QC_019_FLAG, -- 非手术治疗标志(结直肠癌)标志
    ONC_QC_020_FLAG, -- 非手术治疗后疗效评价标志(结直肠癌)标志
    ONC_QC_021_FLAG, -- 同次住院非计划二次手术标志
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
    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.PERSON_ID AS PERSON_ID, -- 患者ID
    b.FULL_NAME AS FULL_NAME, -- 患者姓名
    b.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    b.GENDER_CODE AS GENDER_CODE, -- 性别代码
    b.GENDER_NO AS GENDER_NO, -- 性别编号
    b.GENDER_NAME AS GENDER_NAME, -- 性别名称
    b.RECORD_AT AS RECORD_AT, -- 记录时间
    b.DEPT_ID AS DEPT_ID, -- 科室ID
    b.DEPT_NO AS DEPT_NO, -- 科室编号
    b.DEPT_NAME AS DEPT_NAME, -- 科室名称
    b.ADMIT_AT AS ADMIT_AT, -- 入院时间
    b.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    SUBSTRING(COALESCE(dx.clin_tnm_text, emr.clin_tnm_text), 1, 64) AS CLIN_TNM_CODE, -- 临床TNM分期代码
    SUBSTRING(COALESCE(dx.clin_tnm_text, emr.clin_tnm_text), 1, 64) AS CLIN_TNM_NO, -- 临床TNM分期编号
    SUBSTRING(COALESCE(emr.path_tnm_text, dx.path_tnm_text), 1, 64) AS PATH_TNM_CODE, -- 病理TNM分期代码
    SUBSTRING(COALESCE(emr.path_tnm_text, dx.path_tnm_text), 1, 64) AS PATH_TNM_NO, -- 病理TNM分期编号
    CASE WHEN COALESCE(dx.has_crc, 0) = 1 THEN '98175' ELSE '98176' END AS CRC_FLAG, -- 结直肠癌病例标志
    CASE WHEN COALESCE(surg.has_surgery, 0) = 1 OR COALESCE(ord.has_tumor_drug, 0) = 1 OR COALESCE(ord.has_radiotherapy, 0) = 1 THEN '98175' ELSE '98176' END AS FIRST_TRT_FLAG, -- 首次治疗标志
    CASE WHEN COALESCE(ord.has_tumor_drug, 0) = 1 OR COALESCE(ord.has_radiotherapy, 0) = 1 OR COALESCE(ord.has_interventional, 0) = 1 THEN '98175' ELSE '98176' END AS FIRST_NONSURG_TRT_FLAG, -- 首次非手术治疗标志
    COALESCE(surg.first_surg_at, ord.first_tumor_drug_at, ord.first_radiotherapy_at, b.ADMIT_AT) AS FIRST_TRT_AT, -- 首次治疗时间
    CASE WHEN COALESCE(ord.has_tumor_drug, 0) = 1 THEN '98175' ELSE '98176' END AS FIRST_TUMOR_DRUG_FLAG, -- 首次抗肿瘤药物治疗标志
    COALESCE(ord.first_tumor_drug_at, ord.first_nonsurg_treat_at, b.ADMIT_AT) AS FIRST_TUMOR_DRUG_AT, -- 首次抗肿瘤药物治疗时间
    surg.first_surg_at AS ONC_SURG_AT, -- 肿瘤手术时间
    emr.path_report_at AS PATH_REPORT_AT, -- 病理报告时间
    CASE WHEN COALESCE(surg.has_surgery, 0) = 1 THEN '98175' ELSE '98176' END AS SURG_TRT_FLAG, -- 手术治疗标志
    CASE WHEN COALESCE(dx.clin_tnm_text, emr.clin_tnm_text, '') <> '' THEN '98175' ELSE '98176' END AS PRE_TRT_CLIN_TNM_FLAG, -- 首次治疗前完成临床TNM分期标志
    CASE WHEN COALESCE(emr.has_staging_exam, 0) = 1 THEN '98175' ELSE '98176' END AS PRE_TRT_TNM_EXAM_FLAG, -- 首次治疗前分期检查策略符合标志
    CASE WHEN emr.path_report_at IS NOT NULL AND (ord.first_nonsurg_treat_at IS NULL OR emr.path_report_at <= ord.first_nonsurg_treat_at) THEN '98175' ELSE '98176' END AS PRE_NONSURG_PATH_DX_FLAG, -- 首次非手术治疗前病理学诊断标志
    CASE WHEN COALESCE(emr.has_neoadj, 0) = 1 OR COALESCE(ord.has_tumor_drug, 0) = 1 THEN '98175' ELSE '98176' END AS NEOADJ_TRT_FLAG, -- 新辅助治疗标志
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_006_FLAG, -- 首诊局部进展期直肠癌标志
    CASE WHEN COALESCE(ord.has_her2_targeted, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_009_FLAG, -- 靶向治疗和/或免疫治疗标志
    CASE WHEN COALESCE(emr.has_gene_positive, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_010_FLAG, -- 治疗前基因检测和/或分子检测完成标志
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_011_FLAG, -- 未接受新辅助治疗标志
    CASE WHEN COALESCE(surg.has_lymph_node, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_012_FLAG, -- 术中淋巴结清扫>=12枚标志
    CASE WHEN COALESCE(dx.clin_tnm_text, emr.clin_tnm_text, '') <> '' THEN '98175' ELSE '98176' END AS ONC_QC_013_FLAG, -- 首诊转移性结直肠癌标志
    CASE WHEN COALESCE(ord.has_tumor_drug, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_014_FLAG, -- 首次化疗标志
    CASE WHEN COALESCE(ord.has_tumor_drug, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_015_FLAG, -- 一线化疗方案标志
    CASE WHEN COALESCE(b.DISCHARGE_OUTCOME_CODE, '') = '136571' AND (COALESCE(surg.has_onc_qc_016, 0) = 1 OR COALESCE(ord.has_onc_qc_016, 0) = 1 OR COALESCE(emr.has_onc_qc_016, 0) = 1 OR COALESCE(surg.has_surgery, 0) = 1) THEN '98175' ELSE '98176' END AS ONC_QC_016_FLAG, -- 术中死亡标志
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_017_FLAG, -- 术后C级吻合口瘘标志
    CASE WHEN COALESCE(emr.has_pathology, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_018_FLAG, -- 术后完成病理TNM分期标志(结直肠癌)标志
    CASE WHEN COALESCE(ord.has_tumor_drug, 0) = 1 OR COALESCE(ord.has_radiotherapy, 0) = 1 OR COALESCE(ord.has_interventional, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_019_FLAG, -- 非手术治疗标志(结直肠癌)标志
    CASE WHEN COALESCE(ord.has_tumor_drug, 0) = 1 OR COALESCE(ord.has_radiotherapy, 0) = 1 OR COALESCE(ord.has_interventional, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_020_FLAG, -- 非手术治疗后疗效评价标志(结直肠癌)标志
    CASE WHEN COALESCE(surg.has_surgery, 0) = 1 THEN '98175' ELSE '98176' END AS ONC_QC_021_FLAG, -- 同次住院非计划二次手术标志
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
FROM
    tmp.tmp_onc_qctag_inp_crc_01_base b
INNER JOIN tmp.tmp_onc_qctag_inp_crc_02_dx dx
    ON b.source_encounter_id = dx.source_encounter_id
    AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_onc_qctag_inp_crc_03_order ord
    ON b.source_encounter_id = ord.source_encounter_id
    AND b.source_hospital_soid = ord.source_hospital_soid
LEFT JOIN tmp.tmp_onc_qctag_inp_crc_04_surg surg
    ON b.source_encounter_id = surg.source_encounter_id
    AND b.source_hospital_soid = surg.source_hospital_soid
LEFT JOIN tmp.tmp_onc_qctag_inp_crc_05_emr emr
    ON b.source_encounter_id = emr.source_encounter_id
    AND b.source_hospital_soid = emr.source_hospital_soid
WHERE
    COALESCE(dx.has_crc, 0) = 1
;

DELETE FROM public.ONC_QCTAG_INP_CRC t
USING tmp.tmp_onc_qctag_inp_crc_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND t.SYS_SOID = m.SYS_SOID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;

INSERT INTO public.ONC_QCTAG_INP_CRC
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
    RECORD_AT, -- 记录时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    CLIN_TNM_CODE, -- 临床TNM分期代码
    CLIN_TNM_NO, -- 临床TNM分期编号
    PATH_TNM_CODE, -- 病理TNM分期代码
    PATH_TNM_NO, -- 病理TNM分期编号
    CRC_FLAG, -- 结直肠癌病例标志
    FIRST_TRT_FLAG, -- 首次治疗标志
    FIRST_NONSURG_TRT_FLAG, -- 首次非手术治疗标志
    FIRST_TRT_AT, -- 首次治疗时间
    FIRST_TUMOR_DRUG_FLAG, -- 首次抗肿瘤药物治疗标志
    FIRST_TUMOR_DRUG_AT, -- 首次抗肿瘤药物治疗时间
    ONC_SURG_AT, -- 肿瘤手术时间
    PATH_REPORT_AT, -- 病理报告时间
    SURG_TRT_FLAG, -- 手术治疗标志
    PRE_TRT_CLIN_TNM_FLAG, -- 首次治疗前完成临床TNM分期标志
    PRE_TRT_TNM_EXAM_FLAG, -- 首次治疗前分期检查策略符合标志
    PRE_NONSURG_PATH_DX_FLAG, -- 首次非手术治疗前病理学诊断标志
    NEOADJ_TRT_FLAG, -- 新辅助治疗标志
    ONC_QC_006_FLAG, -- 首诊局部进展期直肠癌标志
    ONC_QC_009_FLAG, -- 靶向治疗和/或免疫治疗标志
    ONC_QC_010_FLAG, -- 治疗前基因检测和/或分子检测完成标志
    ONC_QC_011_FLAG, -- 未接受新辅助治疗标志
    ONC_QC_012_FLAG, -- 术中淋巴结清扫>=12枚标志
    ONC_QC_013_FLAG, -- 首诊转移性结直肠癌标志
    ONC_QC_014_FLAG, -- 首次化疗标志
    ONC_QC_015_FLAG, -- 一线化疗方案标志
    ONC_QC_016_FLAG, -- 术中死亡标志
    ONC_QC_017_FLAG, -- 术后C级吻合口瘘标志
    ONC_QC_018_FLAG, -- 术后完成病理TNM分期标志(结直肠癌)标志
    ONC_QC_019_FLAG, -- 非手术治疗标志(结直肠癌)标志
    ONC_QC_020_FLAG, -- 非手术治疗后疗效评价标志(结直肠癌)标志
    ONC_QC_021_FLAG, -- 同次住院非计划二次手术标志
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
    f.RECORD_AT AS RECORD_AT, -- 记录时间
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.CLIN_TNM_CODE AS CLIN_TNM_CODE, -- 临床TNM分期代码
    f.CLIN_TNM_NO AS CLIN_TNM_NO, -- 临床TNM分期编号
    f.PATH_TNM_CODE AS PATH_TNM_CODE, -- 病理TNM分期代码
    f.PATH_TNM_NO AS PATH_TNM_NO, -- 病理TNM分期编号
    f.CRC_FLAG AS CRC_FLAG, -- 结直肠癌病例标志
    f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG, -- 首次治疗标志
    f.FIRST_NONSURG_TRT_FLAG AS FIRST_NONSURG_TRT_FLAG, -- 首次非手术治疗标志
    f.FIRST_TRT_AT AS FIRST_TRT_AT, -- 首次治疗时间
    f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG, -- 首次抗肿瘤药物治疗标志
    f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT, -- 首次抗肿瘤药物治疗时间
    f.ONC_SURG_AT AS ONC_SURG_AT, -- 肿瘤手术时间
    f.PATH_REPORT_AT AS PATH_REPORT_AT, -- 病理报告时间
    f.SURG_TRT_FLAG AS SURG_TRT_FLAG, -- 手术治疗标志
    f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG, -- 首次治疗前完成临床TNM分期标志
    f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG, -- 首次治疗前分期检查策略符合标志
    f.PRE_NONSURG_PATH_DX_FLAG AS PRE_NONSURG_PATH_DX_FLAG, -- 首次非手术治疗前病理学诊断标志
    f.NEOADJ_TRT_FLAG AS NEOADJ_TRT_FLAG, -- 新辅助治疗标志
    f.ONC_QC_006_FLAG AS ONC_QC_006_FLAG, -- 首诊局部进展期直肠癌标志
    f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG, -- 靶向治疗和/或免疫治疗标志
    f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG, -- 治疗前基因检测和/或分子检测完成标志
    f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG, -- 未接受新辅助治疗标志
    f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG, -- 术中淋巴结清扫>=12枚标志
    f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG, -- 首诊转移性结直肠癌标志
    f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG, -- 首次化疗标志
    f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG, -- 一线化疗方案标志
    f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG, -- 术中死亡标志
    f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG, -- 术后C级吻合口瘘标志
    f.ONC_QC_018_FLAG AS ONC_QC_018_FLAG, -- 术后完成病理TNM分期标志(结直肠癌)标志
    f.ONC_QC_019_FLAG AS ONC_QC_019_FLAG, -- 非手术治疗标志(结直肠癌)标志
    f.ONC_QC_020_FLAG AS ONC_QC_020_FLAG, -- 非手术治疗后疗效评价标志(结直肠癌)标志
    f.ONC_QC_021_FLAG AS ONC_QC_021_FLAG, -- 同次住院非计划二次手术标志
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
FROM
    tmp.tmp_onc_qctag_inp_crc_99_final f
;

