-- group: QC-医疗服务能力与医院质量安全
-- job_id: 501362310683027456
-- job_name: INP_QCTAG_VTE_PREV_60
-- job_update_time: 2026-07-03 14:18:38
-- exported_at: 2026-07-07T10:28:13
-- ============================================================
-- INP_QCTAG_VTE_PREV 服务能力与质量安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_VTE_PREV
-- 源库: ods / ods_win60
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_main;

CREATE TABLE tmp.tmp_inp_qctag_vte_prev_main
(
    VTE_ASSESS_ID varchar(64),
    source_chart_main_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_inp_qctag_vte_prev_main
(
    VTE_ASSESS_ID,
    source_chart_main_id,
    source_encounter_id,
    source_hospital_soid,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(cm.chart_main_id AS VARCHAR) AS VTE_ASSESS_ID,
    cm.chart_main_id AS source_chart_main_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.chart_main cm
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON cm.encounter_id = ie.encounter_id
    AND cm.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (
        COALESCE(tpl.chart_template_name, '') ILIKE '%VTE%'
        OR COALESCE(tpl.chart_template_name, '') LIKE '%血栓%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Padua%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Caprini%'
    )
UNION
SELECT DISTINCT
    CAST(cm.chart_main_id AS VARCHAR) AS VTE_ASSESS_ID,
    cm.chart_main_id AS source_chart_main_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.chart_main cm
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON cm.encounter_id = ie.encounter_id
    AND cm.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (
        COALESCE(tpl.chart_template_name, '') ILIKE '%VTE%'
        OR COALESCE(tpl.chart_template_name, '') LIKE '%血栓%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Padua%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Caprini%'
    )
UNION
SELECT DISTINCT
    CAST(cm.chart_main_id AS VARCHAR) AS VTE_ASSESS_ID,
    cm.chart_main_id AS source_chart_main_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.chart_main cm
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON cm.encounter_id = ie.encounter_id
    AND cm.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    tpl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (
        COALESCE(tpl.chart_template_name, '') ILIKE '%VTE%'
        OR COALESCE(tpl.chart_template_name, '') LIKE '%血栓%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Padua%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Caprini%'
    )
;

CREATE INDEX idx_tmp_inp_qctag_vte_prev_main_key ON tmp.tmp_inp_qctag_vte_prev_main(VTE_ASSESS_ID, HOSP_SCOPE_SOID, SYS_SOID);

CREATE INDEX idx_tmp_inp_qctag_vte_prev_main_chart ON tmp.tmp_inp_qctag_vte_prev_main(source_chart_main_id);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_01_base;

CREATE TABLE tmp.tmp_inp_qctag_vte_prev_01_base
(
    VTE_ASSESS_ID varchar(64),
    source_chart_main_id numeric,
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
    source_chart_main_id,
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
    m.source_chart_main_id,
    m.source_encounter_id,
    m.source_hospital_soid,
    cm.chart_main_at AS VTE_ASSESS_AT,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    ie.full_name AS FULL_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(cm.chart_assess_risk_level_code AS VARCHAR) AS VTE_RISK_LVL_NO,
    cm.chart_assess_risk_name AS VTE_RISK_LVL_NAME,
    CASE WHEN cm.chart_main_id IS NOT NULL THEN '98175' ELSE '98176' END AS ASSESS_DONE_FLAG,
    CASE
        WHEN cm.chart_assess_risk_level_code >= 3
            OR COALESCE(cm.chart_assess_risk_name, '') LIKE '%中%'
            OR COALESCE(cm.chart_assess_risk_name, '') LIKE '%高%' THEN '98175'
        ELSE '98176'
    END AS HIGH_RISK_FLAG,
    CAST(cm.chart_main_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    hos.code AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(cm.lake_del_flag, cm.is_del, 0) AS SMALLINT) AS IS_DEL,
    cm.created_at AS CREATED_AT,
    COALESCE(cm.modified_at, cm.lake_modified_at, cm.created_at) AS MODIFIED_AT,
    'ODS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    NOW() AS LOCAL_CREATED_AT,
    NOW() AS LOCAL_MODIFIED_AT,
    CAST(cm.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(NOW() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_vte_prev_main m
INNER JOIN ods_win60.chart_main cm
    ON m.source_chart_main_id = cm.chart_main_id
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
    (
        COALESCE(tpl.chart_template_name, '') ILIKE '%VTE%'
        OR COALESCE(tpl.chart_template_name, '') LIKE '%血栓%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Padua%'
        OR COALESCE(tpl.chart_template_name, '') ILIKE '%Caprini%'
    )
    AND COALESCE(cm.lake_del_flag, 0) = 0
    AND COALESCE(tpl.is_del, 0) = 0
;

CREATE INDEX idx_tmp_inp_qctag_vte_prev_01_base_key ON tmp.tmp_inp_qctag_vte_prev_01_base(VTE_ASSESS_ID, HOSP_SCOPE_SOID, SYS_SOID);

CREATE INDEX idx_tmp_inp_qctag_vte_prev_01_base_chart ON tmp.tmp_inp_qctag_vte_prev_01_base(source_chart_main_id);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_02_prev;

CREATE TABLE tmp.tmp_inp_qctag_vte_prev_02_prev
(
    source_chart_main_id numeric,
    PREV_ENT_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_vte_prev_02_prev
(
    source_chart_main_id,
    PREV_ENT_FLAG
)
SELECT
    m.source_chart_main_id,
    '98176' AS PREV_ENT_FLAG
FROM tmp.tmp_inp_qctag_vte_prev_main m
GROUP BY
    m.source_chart_main_id
;

CREATE INDEX idx_tmp_inp_qctag_vte_prev_02_prev_key ON tmp.tmp_inp_qctag_vte_prev_02_prev(source_chart_main_id);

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
    ON b.source_chart_main_id = p.source_chart_main_id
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
    f.VTE_ASSESS_ID, -- VTE评估记录标识,
    f.VTE_ASSESS_AT, -- VTE评估时间,
    f.ENCOUNTER_ID, -- 就诊标识,
    f.ENCOUNTER_TYPE_CODE, -- 就诊类型代码,
    f.ENCOUNTER_TYPE_NO, -- 就诊类型编号,
    f.ENCOUNTER_TYPE_NAME, -- 就诊类型名称,
    f.PERSON_ID, -- 个人信息标识,
    f.FULL_NAME, -- 姓名,
    f.ADMIT_AT, -- 入院时间,
    f.DISCHARGE_AT, -- 出院时间,
    f.VTE_RISK_LVL_NO, -- VTE风险等级编号,
    f.VTE_RISK_LVL_NAME, -- VTE风险等级名称,
    f.ASSESS_DONE_FLAG, -- VTE风险评估完成标志,
    f.HIGH_RISK_FLAG, -- VTE中高危标志,
    f.PREV_ENT_FLAG, -- VTE恰当预防标志,
    f.CURRENT_STATUS, -- 当前记录状态,
    f.HOSPITAL_AREA_ID, -- 院区标识,
    f.HOSPITAL_AREA_NO, -- 院区编号,
    f.HOSP_SCOPE_SOID, -- 医疗机构SOID,
    f.HOSPITAL_SOID, -- 医院SOID,
    f.SYS_SOID, -- 系统SOID,
    f.IS_DEL, -- 逻辑删除,
    f.CREATED_AT, -- 创建日期时间,
    f.MODIFIED_AT, -- 最后修改日期时间,
    f.SYS_DATA_SOURCE, -- 系统数据来源,
    f.IS_SYNC, -- 是否同步,
    f.LOCAL_CREATED_AT, -- 本地创建时间,
    f.LOCAL_MODIFIED_AT, -- 本地修改时间,
    f.SOURCE_TABLE_CREATED_AT, -- 源表创建时间,
    f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_vte_prev_99_final f
;

