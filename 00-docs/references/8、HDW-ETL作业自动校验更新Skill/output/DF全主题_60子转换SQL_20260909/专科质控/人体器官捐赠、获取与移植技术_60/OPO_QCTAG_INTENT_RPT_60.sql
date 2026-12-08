-- group: QC-人体器官捐赠、获取与移植技术
-- job_id: 503586770882390019
-- job_name: OPO_QCTAG_INTENT_RPT_60
-- job_update_time: 2026-06-24 20:41:37
-- exported_at: 2026-07-07T10:28:03
-- ============================================================
-- OPO_QCTAG_INTENT_RPT 人体器官捐赠、获取与移植技术 HDW 抽取脚本
-- 目标表: public.OPO_QCTAG_INTENT_RPT
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_opo_qctag_intent_rpt_main;

CREATE TABLE tmp.tmp_opo_qctag_intent_rpt_main
(
    SOURCE_SURGERY_ID varchar(128),
    SOURCE_ENCOUNTER_ID numeric,
    SOURCE_HOSPITAL_SOID numeric,
    OPO_INTENT_RPT_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_opo_qctag_intent_rpt_main
(
    SOURCE_SURGERY_ID,
    SOURCE_ENCOUNTER_ID,
    SOURCE_HOSPITAL_SOID,
    OPO_INTENT_RPT_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS SOURCE_SURGERY_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS OPO_INTENT_RPT_ID,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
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
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS SOURCE_SURGERY_ID,
    ie.encounter_id AS SOURCE_ENCOUNTER_ID,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS OPO_INTENT_RPT_ID,
    COALESCE(CAST(org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(hos.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON CAST(ie.inpat_enc_reg_seq_no AS VARCHAR) = CAST(surg.inhospitalno AS VARCHAR)
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_opo_qctag_intent_rpt_main_key
    ON tmp.tmp_opo_qctag_intent_rpt_main (OPO_INTENT_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_opo_qctag_intent_rpt_01_base;

CREATE TABLE tmp.tmp_opo_qctag_intent_rpt_01_base
(
    OPO_INTENT_RPT_ID varchar(64),
    OPO_INTENT_RPT_AT timestamp,
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    DEPT_CODE varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    REPORT_SOURCE_NO varchar(64),
    REPORT_SOURCE_NAME varchar(64),
    REPORT_STATUS_CODE varchar(64),
    REPORT_STATUS_NO varchar(64),
    REPORT_STATUS_NAME varchar(128),
    OPO_ORG_CODE varchar(64),
    OPO_ORG_NAME varchar(128),
    OPO_REF_PAT_FLAG varchar(8),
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

INSERT INTO tmp.tmp_opo_qctag_intent_rpt_01_base
(
    OPO_INTENT_RPT_ID,
    OPO_INTENT_RPT_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    DEPT_CODE,
    DEPT_NO,
    DEPT_NAME,
    REPORT_SOURCE_NO,
    REPORT_SOURCE_NAME,
    REPORT_STATUS_CODE,
    REPORT_STATUS_NO,
    REPORT_STATUS_NAME,
    OPO_ORG_CODE,
    OPO_ORG_NAME,
    OPO_REF_PAT_FLAG,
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
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS OPO_INTENT_RPT_ID, -- 人体器官捐献意向报告标识
    CASE
        WHEN NULLIF(surg.starttime, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN surg.starttime::timestamp
        WHEN NULLIF(surg.starttime, '') ~ '^[0-9]{14}$' THEN to_timestamp(surg.starttime, 'YYYYMMDDHH24MISS')
        WHEN NULLIF(surg.starttime, '') ~ '^[0-9]{8}$' THEN to_timestamp(surg.starttime, 'YYYYMMDD')
        ELSE NULL::timestamp
    END AS OPO_INTENT_RPT_AT, -- 人体器官捐献意向报告时间
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, -- 就诊标识
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID, -- 患者标识
    ie.full_name AS FULL_NAME, -- 患者姓名
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_CODE, -- dept_code
    ie.current_dept_no AS DEPT_NO, -- dept_no
    ie.current_dept_name AS DEPT_NAME, -- dept_name
    LEFT(CAST(COALESCE(surg.designedoptcode, surg.regoptid) AS VARCHAR), 64) AS REPORT_SOURCE_NO, -- report_source_no
    LEFT(surg.designedoptname, 64) AS REPORT_SOURCE_NAME, -- report_source_name
    CAST(NULLIF('', '') AS VARCHAR(64)) AS REPORT_STATUS_CODE, -- report_status_code
    CAST(NULLIF('', '') AS VARCHAR(64)) AS REPORT_STATUS_NO, -- report_status_no
    CAST(NULLIF('', '') AS VARCHAR(128)) AS REPORT_STATUS_NAME, -- report_status_name
    CAST(NULLIF('', '') AS VARCHAR(64)) AS OPO_ORG_CODE, -- opo_org_code
    CAST(NULLIF('', '') AS VARCHAR(128)) AS OPO_ORG_NAME, -- opo_org_name
    '98176' AS OPO_REF_PAT_FLAG, -- opo_ref_pat_flag
    CAST(COALESCE(surg.lake_del_flag, 0) AS VARCHAR) AS CURRENT_STATUS, -- current_status
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- hospital_area_id
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- hospital_area_no
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构主数据标识
    m.HOSPITAL_SOID AS HOSPITAL_SOID, -- 院区主数据标识
    m.SYS_SOID AS SYS_SOID, -- 系统标识
    CAST(COALESCE(surg.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    surg.lake_modified_at AS CREATED_AT, -- 源表创建时间
    surg.lake_modified_at AS MODIFIED_AT, -- 源表修改时间
    'ODS' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 是否同步
    NOW() AS LOCAL_CREATED_AT, -- 本地创建时间
    NOW() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    TO_CHAR(surg.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间字符
    TO_CHAR(NOW(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_intent_rpt_main m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON m.SOURCE_SURGERY_ID = COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, '')))
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.SOURCE_ENCOUNTER_ID = ie.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.value_set enc_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
WHERE
    (
        COALESCE(surg.designedoptname, '') LIKE '%移植%'
        OR COALESCE(surg.designedoptname, '') LIKE '%器官%'
        OR COALESCE(surg.designedoptname, '') LIKE '%获取%'
        OR COALESCE(surg.designedoptname, '') LIKE '%摘取%'
        OR COALESCE(surg.designedoptcode, '') LIKE '%移植%'
        OR COALESCE(surg.designedoptcode, '') LIKE '%器官%'
        OR COALESCE(surg.designedoptcode, '') LIKE '%获取%'
        OR COALESCE(surg.designedoptcode, '') LIKE '%摘取%'
    )
;

CREATE INDEX idx_opo_qctag_intent_rpt_01_key
    ON tmp.tmp_opo_qctag_intent_rpt_01_base (OPO_INTENT_RPT_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_opo_qctag_intent_rpt_99_final;

CREATE TABLE tmp.tmp_opo_qctag_intent_rpt_99_final
(
    OPO_INTENT_RPT_ID varchar(64),
    OPO_INTENT_RPT_AT timestamp,
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    DEPT_CODE varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    REPORT_SOURCE_NO varchar(64),
    REPORT_SOURCE_NAME varchar(64),
    REPORT_STATUS_CODE varchar(64),
    REPORT_STATUS_NO varchar(64),
    REPORT_STATUS_NAME varchar(128),
    OPO_ORG_CODE varchar(64),
    OPO_ORG_NAME varchar(128),
    OPO_REF_PAT_FLAG varchar(8),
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

INSERT INTO tmp.tmp_opo_qctag_intent_rpt_99_final
(
    OPO_INTENT_RPT_ID,
    OPO_INTENT_RPT_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    DEPT_CODE,
    DEPT_NO,
    DEPT_NAME,
    REPORT_SOURCE_NO,
    REPORT_SOURCE_NAME,
    REPORT_STATUS_CODE,
    REPORT_STATUS_NO,
    REPORT_STATUS_NAME,
    OPO_ORG_CODE,
    OPO_ORG_NAME,
    OPO_REF_PAT_FLAG,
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
    f.OPO_INTENT_RPT_ID, -- 人体器官捐献意向报告标识
    f.OPO_INTENT_RPT_AT, -- 人体器官捐献意向报告时间
    f.ENCOUNTER_ID, -- 就诊标识
    f.ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID, -- 患者标识
    f.FULL_NAME, -- 患者姓名
    f.DEPT_CODE, -- dept_code
    f.DEPT_NO, -- dept_no
    f.DEPT_NAME, -- dept_name
    f.REPORT_SOURCE_NO, -- report_source_no
    f.REPORT_SOURCE_NAME, -- report_source_name
    f.REPORT_STATUS_CODE, -- report_status_code
    f.REPORT_STATUS_NO, -- report_status_no
    f.REPORT_STATUS_NAME, -- report_status_name
    f.OPO_ORG_CODE, -- opo_org_code
    f.OPO_ORG_NAME, -- opo_org_name
    f.OPO_REF_PAT_FLAG, -- opo_ref_pat_flag
    f.CURRENT_STATUS, -- current_status
    f.HOSPITAL_AREA_ID, -- hospital_area_id
    f.HOSPITAL_AREA_NO, -- hospital_area_no
    f.HOSP_SCOPE_SOID, -- 医疗机构主数据标识
    f.HOSPITAL_SOID, -- 院区主数据标识
    f.SYS_SOID, -- 系统标识
    f.IS_DEL, -- 删除标志
    f.CREATED_AT, -- 源表创建时间
    f.MODIFIED_AT, -- 源表修改时间
    f.SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC, -- 是否同步
    f.LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT, -- 源表创建时间字符
    f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_intent_rpt_01_base f
;

DELETE FROM public.OPO_QCTAG_INTENT_RPT t
USING tmp.tmp_opo_qctag_intent_rpt_main m
WHERE
    t.OPO_INTENT_RPT_ID = m.OPO_INTENT_RPT_ID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
    AND t.SYS_SOID = m.SYS_SOID
;

INSERT INTO public.OPO_QCTAG_INTENT_RPT
(
    OPO_INTENT_RPT_ID,
    OPO_INTENT_RPT_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    DEPT_CODE,
    DEPT_NO,
    DEPT_NAME,
    REPORT_SOURCE_NO,
    REPORT_SOURCE_NAME,
    REPORT_STATUS_CODE,
    REPORT_STATUS_NO,
    REPORT_STATUS_NAME,
    OPO_ORG_CODE,
    OPO_ORG_NAME,
    OPO_REF_PAT_FLAG,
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
    f.OPO_INTENT_RPT_ID, -- 人体器官捐献意向报告标识
    f.OPO_INTENT_RPT_AT, -- 人体器官捐献意向报告时间
    f.ENCOUNTER_ID, -- 就诊标识
    f.ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID, -- 患者标识
    f.FULL_NAME, -- 患者姓名
    f.DEPT_CODE, -- dept_code
    f.DEPT_NO, -- dept_no
    f.DEPT_NAME, -- dept_name
    f.REPORT_SOURCE_NO, -- report_source_no
    f.REPORT_SOURCE_NAME, -- report_source_name
    f.REPORT_STATUS_CODE, -- report_status_code
    f.REPORT_STATUS_NO, -- report_status_no
    f.REPORT_STATUS_NAME, -- report_status_name
    f.OPO_ORG_CODE, -- opo_org_code
    f.OPO_ORG_NAME, -- opo_org_name
    f.OPO_REF_PAT_FLAG, -- opo_ref_pat_flag
    f.CURRENT_STATUS, -- current_status
    f.HOSPITAL_AREA_ID, -- hospital_area_id
    f.HOSPITAL_AREA_NO, -- hospital_area_no
    f.HOSP_SCOPE_SOID, -- 医疗机构主数据标识
    f.HOSPITAL_SOID, -- 院区主数据标识
    f.SYS_SOID, -- 系统标识
    f.IS_DEL, -- 删除标志
    f.CREATED_AT, -- 源表创建时间
    f.MODIFIED_AT, -- 源表修改时间
    f.SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC, -- 是否同步
    f.LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT, -- 源表创建时间字符
    f.LOCAL_TABLE_CREATED_AT -- 本地入库时间字符
FROM tmp.tmp_opo_qctag_intent_rpt_99_final f
;

