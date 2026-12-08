-- ============================================================
-- INP_QCTAG_VTE_PREV 服务能力与质量安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_VTE_PREV
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_main;

CREATE TABLE tmp.tmp_inp_qctag_vte_prev_main
(
    VTE_ASSESS_ID varchar(64),
    source_report_id numeric,
    source_jzlsh varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_inp_qctag_vte_prev_main
(
    VTE_ASSESS_ID,
    source_report_id,
    source_jzlsh,
    source_encounter_id,
    source_hospital_soid,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(sr.id AS VARCHAR) AS VTE_ASSESS_ID,
    sr.id AS source_report_id,
    sr.jzlsh AS source_jzlsh,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_vte.scale_report sr
INNER JOIN ods_win60.inpatient_encounter ie
    ON sr.jzlsh = ie.inpat_enc_reg_seq_no
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    sr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(sr.id AS VARCHAR) AS VTE_ASSESS_ID,
    sr.id AS source_report_id,
    sr.jzlsh AS source_jzlsh,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_vte.scale_report sr
INNER JOIN ods_win60.inpatient_encounter ie
    ON sr.jzlsh = ie.inpat_enc_reg_seq_no
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_inp_qctag_vte_prev_main_key ON tmp.tmp_inp_qctag_vte_prev_main(VTE_ASSESS_ID, HOSP_SCOPE_SOID, SYS_SOID);

CREATE INDEX idx_tmp_inp_qctag_vte_prev_main_report ON tmp.tmp_inp_qctag_vte_prev_main(source_report_id);

CREATE INDEX idx_tmp_inp_qctag_vte_prev_main_jzlsh ON tmp.tmp_inp_qctag_vte_prev_main(source_jzlsh);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_01_base;

CREATE TABLE tmp.tmp_inp_qctag_vte_prev_01_base
(
    VTE_ASSESS_ID varchar(64),
    source_report_id numeric,
    source_jzlsh varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    VTE_ASSESS_AT timestamp,
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    VTE_RISK_LVL_NO varchar(64),
    VTE_RISK_LVL_NAME varchar(128),
    ASSESS_DONE_FLAG varchar(8),
    HIGH_RISK_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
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

INSERT INTO tmp.tmp_inp_qctag_vte_prev_01_base
(
    VTE_ASSESS_ID,
    source_report_id,
    source_jzlsh,
    source_encounter_id,
    source_hospital_soid,
    VTE_ASSESS_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    VTE_RISK_LVL_NO,
    VTE_RISK_LVL_NAME,
    ASSESS_DONE_FLAG,
    HIGH_RISK_FLAG,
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
    m.VTE_ASSESS_ID,
    m.source_report_id,
    m.source_jzlsh,
    m.source_encounter_id,
    m.source_hospital_soid,
    sr.eval_date AS VTE_ASSESS_AT,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    ie.full_name AS FULL_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(sr.risk_level AS VARCHAR) AS VTE_RISK_LVL_NO,
    sr.risk_name AS VTE_RISK_LVL_NAME,
    CASE WHEN sr.id IS NOT NULL THEN '98175' ELSE '98176' END AS ASSESS_DONE_FLAG,
    CASE WHEN sr.risk_level >= 3 OR sr.risk_name LIKE '%中%' OR sr.risk_name LIKE '%高%' THEN '98175' ELSE '98176' END AS HIGH_RISK_FLAG,
    CAST(sr.status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    hos.code AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CASE WHEN COALESCE(sr.lake_del_flag, 0) = 1 OR COALESCE(sr.is_deleted, false) THEN 1 ELSE 0 END AS IS_DEL,
    sr.create_time AS CREATED_AT,
    COALESCE(sr.modify_time, sr.lake_modified_at, sr.create_time) AS MODIFIED_AT,
    'ODS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    NOW() AS LOCAL_CREATED_AT,
    NOW() AS LOCAL_MODIFIED_AT,
    CAST(sr.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(NOW() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_vte_prev_main m
INNER JOIN ods_vte.scale_report sr
    ON m.source_report_id = sr.id
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
    (
        COALESCE(sr.scale_type, '') IN ('01vte', '03yflb')
        OR COALESCE(sr.scale_name, '') LIKE '%VTE%'
        OR COALESCE(sr.scale_name, '') LIKE '%Padua%'
        OR COALESCE(sr.scale_name, '') LIKE '%Caprini%'
        OR COALESCE(sr.scale_name, '') LIKE '%血栓%'
        OR COALESCE(sr.scale_name, '') LIKE '%预防%'
    )
;

CREATE INDEX idx_tmp_inp_qctag_vte_prev_01_base_key ON tmp.tmp_inp_qctag_vte_prev_01_base(VTE_ASSESS_ID, HOSP_SCOPE_SOID, SYS_SOID);

CREATE INDEX idx_tmp_inp_qctag_vte_prev_01_base_jzlsh ON tmp.tmp_inp_qctag_vte_prev_01_base(source_jzlsh);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_02_prev;

CREATE TABLE tmp.tmp_inp_qctag_vte_prev_02_prev
(
    source_jzlsh varchar(64),
    PREV_ENT_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_vte_prev_02_prev
(
    source_jzlsh,
    PREV_ENT_FLAG
)
SELECT
    m.source_jzlsh,
    CASE WHEN MAX(CASE WHEN COALESCE(prev.scale_type, '') = '03yflb' OR COALESCE(prev.scale_name, '') LIKE '%预防%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS PREV_ENT_FLAG
FROM tmp.tmp_inp_qctag_vte_prev_main m
INNER JOIN ods_vte.scale_report prev
    ON m.source_jzlsh = prev.jzlsh
GROUP BY
    m.source_jzlsh
;

CREATE INDEX idx_tmp_inp_qctag_vte_prev_02_prev_key ON tmp.tmp_inp_qctag_vte_prev_02_prev(source_jzlsh);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_99_final;

CREATE TABLE tmp.tmp_inp_qctag_vte_prev_99_final
(
    VTE_ASSESS_ID varchar(64),
    VTE_ASSESS_AT timestamp,
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    VTE_RISK_LVL_NO varchar(64),
    VTE_RISK_LVL_NAME varchar(128),
    ASSESS_DONE_FLAG varchar(8),
    HIGH_RISK_FLAG varchar(8),
    PREV_ENT_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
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

INSERT INTO tmp.tmp_inp_qctag_vte_prev_99_final
(
    VTE_ASSESS_ID,
    VTE_ASSESS_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    VTE_RISK_LVL_NO,
    VTE_RISK_LVL_NAME,
    ASSESS_DONE_FLAG,
    HIGH_RISK_FLAG,
    PREV_ENT_FLAG,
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
    b.VTE_ASSESS_ID,
    b.VTE_ASSESS_AT,
    b.ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME,
    b.PERSON_ID,
    b.FULL_NAME,
    b.ADMIT_AT,
    b.DISCHARGE_AT,
    b.VTE_RISK_LVL_NO,
    b.VTE_RISK_LVL_NAME,
    b.ASSESS_DONE_FLAG,
    b.HIGH_RISK_FLAG,
    COALESCE(p.PREV_ENT_FLAG, '98176') AS PREV_ENT_FLAG,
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
FROM tmp.tmp_inp_qctag_vte_prev_01_base b
LEFT JOIN tmp.tmp_inp_qctag_vte_prev_02_prev p
    ON b.source_jzlsh = p.source_jzlsh
;

DELETE FROM public.INP_QCTAG_VTE_PREV t
USING tmp.tmp_inp_qctag_vte_prev_main m
WHERE
    t.VTE_ASSESS_ID = m.VTE_ASSESS_ID
    AND     t.SYS_SOID = m.SYS_SOID
    AND     t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;

INSERT INTO public.INP_QCTAG_VTE_PREV
(
    VTE_ASSESS_ID,
    VTE_ASSESS_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    VTE_RISK_LVL_NO,
    VTE_RISK_LVL_NAME,
    ASSESS_DONE_FLAG,
    HIGH_RISK_FLAG,
    PREV_ENT_FLAG,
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
    f.VTE_ASSESS_ID AS VTE_ASSESS_ID, -- VTE_ASSESS_ID,
    f.VTE_ASSESS_AT AS VTE_ASSESS_AT, -- VTE_ASSESS_AT,
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- ENCOUNTER_ID,
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- ENCOUNTER_TYPE_CODE,
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- ENCOUNTER_TYPE_NO,
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- ENCOUNTER_TYPE_NAME,
    f.PERSON_ID AS PERSON_ID, -- PERSON_ID,
    f.FULL_NAME AS FULL_NAME, -- FULL_NAME,
    f.ADMIT_AT AS ADMIT_AT, -- ADMIT_AT,
    f.DISCHARGE_AT AS DISCHARGE_AT, -- DISCHARGE_AT,
    f.VTE_RISK_LVL_NO AS VTE_RISK_LVL_NO, -- VTE_RISK_LVL_NO,
    f.VTE_RISK_LVL_NAME AS VTE_RISK_LVL_NAME, -- VTE_RISK_LVL_NAME,
    f.ASSESS_DONE_FLAG AS ASSESS_DONE_FLAG, -- ASSESS_DONE_FLAG,
    f.HIGH_RISK_FLAG AS HIGH_RISK_FLAG, -- HIGH_RISK_FLAG,
    f.PREV_ENT_FLAG AS PREV_ENT_FLAG, -- PREV_ENT_FLAG,
    f.CURRENT_STATUS AS CURRENT_STATUS, -- CURRENT_STATUS,
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- HOSPITAL_AREA_ID,
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- HOSPITAL_AREA_NO,
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- HOSP_SCOPE_SOID,
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- HOSPITAL_SOID,
    f.SYS_SOID AS SYS_SOID, -- SYS_SOID,
    f.IS_DEL AS IS_DEL, -- IS_DEL,
    f.CREATED_AT AS CREATED_AT, -- CREATED_AT,
    f.MODIFIED_AT AS MODIFIED_AT, -- MODIFIED_AT,
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- SYS_DATA_SOURCE,
    f.IS_SYNC AS IS_SYNC, -- IS_SYNC,
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- LOCAL_CREATED_AT,
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- LOCAL_MODIFIED_AT,
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- SOURCE_TABLE_CREATED_AT,
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_vte_prev_99_final f
;

