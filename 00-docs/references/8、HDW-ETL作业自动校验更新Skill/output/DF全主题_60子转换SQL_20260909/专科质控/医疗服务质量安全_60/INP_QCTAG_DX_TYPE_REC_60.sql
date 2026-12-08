-- group: QC-医疗服务能力与医院质量安全
-- job_id: 503594143193753603
-- job_name: INP_QCTAG_DX_TYPE_REC_60
-- job_update_time: 2026-07-03 14:18:38
-- exported_at: 2026-07-07T10:28:13
-- ============================================================
-- INP_QCTAG_DX_TYPE_REC 抽取脚本
-- 服务能力与质量安全
-- 源库 HDW ods schema
-- 目标库 HDW public schema
-- 口径 不使用病案表，病种快照由住院主诊断四位码生成
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_99_final;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_01_detail;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_main;

CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_main
(
    INP_DX_TYPE_REC_ID varchar(64),
    DIAGNOSIS_ID_NUM numeric,
    ENCOUNTER_ID_NUM numeric,
    SOURCE_HOSPITAL_SOID numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_main
(
    INP_DX_TYPE_REC_ID,
    DIAGNOSIS_ID_NUM,
    ENCOUNTER_ID_NUM,
    SOURCE_HOSPITAL_SOID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS INP_DX_TYPE_REC_ID,
    dx.patient_encounter_diagnosis_id AS DIAGNOSIS_ID_NUM,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inp_patient_enc_diagnosis dx
INNER JOIN ods_win60.inpatient_encounter ie
    ON dx.encounter_id = ie.encounter_id
    AND dx.hospital_soid = ie.hospital_soid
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
    CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS INP_DX_TYPE_REC_ID,
    dx.patient_encounter_diagnosis_id AS DIAGNOSIS_ID_NUM,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON dx.encounter_id = ie.encounter_id
    AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME};

CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_main_key
    ON tmp.tmp_inp_qctag_dx_type_rec_main (INP_DX_TYPE_REC_ID, SYS_SOID, HOSP_SCOPE_SOID);

CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_01_detail
(
    INP_DX_TYPE_REC_ID varchar(64),
    REC_DATE TIMESTAMP,
    DX_TYPE_CODE varchar(64),
    DX_TYPE_NO varchar(64),
    DX_TYPE_NAME varchar(128),
    DX_4DIGIT_NO varchar(64),
    REAL_ADMIT_FLAG varchar(8),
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

INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_01_detail
(
    INP_DX_TYPE_REC_ID,
    REC_DATE,
    DX_TYPE_CODE,
    DX_TYPE_NO,
    DX_TYPE_NAME,
    DX_4DIGIT_NO,
    REAL_ADMIT_FLAG,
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
    m.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
    COALESCE(dx.diagnosis_date, ie.discharged_from_hospital_at, ie.first_admitted_to_ward_at, dx.modified_at, dx.created_at) AS REC_DATE,
    CAST(dx.diagnosis_type_code AS VARCHAR) AS DX_TYPE_CODE,
    COALESCE(dx_type_vs.value_no, CAST(dx.diagnosis_type_code AS VARCHAR), 'NA') AS DX_TYPE_NO,
    COALESCE(dx_type_vs.value_desc, dx.diagnosis_desc, 'NA') AS DX_TYPE_NAME,
    COALESCE(SUBSTRING(COALESCE(dx.diagnosis_no, CAST(dx.diagnosis_code AS VARCHAR), 'NA') FROM '^[A-Z][0-9][0-9](?:\.[0-9])?'), COALESCE(dx.diagnosis_no, CAST(dx.diagnosis_code AS VARCHAR), 'NA')) AS DX_4DIGIT_NO,
    CASE WHEN ie.first_admitted_to_ward_at IS NOT NULL THEN '98175' ELSE '98176' END AS REAL_ADMIT_FLAG,
    status_vs.value_desc AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(dx.lake_del_flag, dx.is_del, ie.lake_del_flag, ie.is_del, 0) AS SMALLINT) AS IS_DEL,
    dx.created_at AS CREATED_AT,
    dx.modified_at AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    Clock_Timestamp() AS LOCAL_CREATED_AT,
    Clock_Timestamp() AS LOCAL_MODIFIED_AT,
    CAST(dx.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_dx_type_rec_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.DIAGNOSIS_ID_NUM = dx.patient_encounter_diagnosis_id
    AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
    ON dx.encounter_id = ie.encounter_id
    AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set dx_type_vs
    ON CAST(dx.diagnosis_type_code AS VARCHAR) = dx_type_vs.value_id
LEFT JOIN public.value_set status_vs
    ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
    COALESCE(dx.is_del, 0) = 0
    AND COALESCE(ie.is_del, 0) = 0
    AND dx.diagnosis_pri_sec_code = 98451;

CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_99_final
(
    INP_DX_TYPE_REC_ID varchar(64),
    REC_DATE TIMESTAMP,
    DX_TYPE_CODE varchar(64),
    DX_TYPE_NO varchar(64),
    DX_TYPE_NAME varchar(128),
    DX_4DIGIT_NO varchar(64),
    REAL_ADMIT_FLAG varchar(8),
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

INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_99_final
(
    INP_DX_TYPE_REC_ID,
    REC_DATE,
    DX_TYPE_CODE,
    DX_TYPE_NO,
    DX_TYPE_NAME,
    DX_4DIGIT_NO,
    REAL_ADMIT_FLAG,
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
    d.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
    d.REC_DATE AS REC_DATE,
    d.DX_TYPE_CODE AS DX_TYPE_CODE,
    d.DX_TYPE_NO AS DX_TYPE_NO,
    d.DX_TYPE_NAME AS DX_TYPE_NAME,
    d.DX_4DIGIT_NO AS DX_4DIGIT_NO,
    d.REAL_ADMIT_FLAG AS REAL_ADMIT_FLAG,
    d.CURRENT_STATUS AS CURRENT_STATUS,
    d.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    d.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    d.HOSPITAL_SOID AS HOSPITAL_SOID,
    d.SYS_SOID AS SYS_SOID,
    d.IS_DEL AS IS_DEL,
    d.CREATED_AT AS CREATED_AT,
    d.MODIFIED_AT AS MODIFIED_AT,
    d.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    d.IS_SYNC AS IS_SYNC,
    d.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    d.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    d.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    d.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_dx_type_rec_01_detail d;

DELETE FROM public.INP_QCTAG_DX_TYPE_REC t
USING tmp.tmp_inp_qctag_dx_type_rec_99_final f
WHERE
    t.INP_DX_TYPE_REC_ID = f.INP_DX_TYPE_REC_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

INSERT INTO public.INP_QCTAG_DX_TYPE_REC
(
    INP_DX_TYPE_REC_ID, -- 住院病种快照记录ID
    REC_DATE, -- 记录日期
    DX_TYPE_CODE, -- 诊断类型代码
    DX_TYPE_NO, -- 诊断类型编号
    DX_TYPE_NAME, -- 诊断类型名称
    DX_4DIGIT_NO, -- 诊断四位码
    REAL_ADMIT_FLAG, -- 实际入院标志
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
    f.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID, -- 住院病种快照记录ID
    f.REC_DATE AS REC_DATE, -- 记录日期
    f.DX_TYPE_CODE AS DX_TYPE_CODE, -- 诊断类型代码
    f.DX_TYPE_NO AS DX_TYPE_NO, -- 诊断类型编号
    f.DX_TYPE_NAME AS DX_TYPE_NAME, -- 诊断类型名称
    f.DX_4DIGIT_NO AS DX_4DIGIT_NO, -- 诊断四位码
    f.REAL_ADMIT_FLAG AS REAL_ADMIT_FLAG, -- 实际入院标志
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
FROM tmp.tmp_inp_qctag_dx_type_rec_99_final f;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_99_final;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_01_detail;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_main;

