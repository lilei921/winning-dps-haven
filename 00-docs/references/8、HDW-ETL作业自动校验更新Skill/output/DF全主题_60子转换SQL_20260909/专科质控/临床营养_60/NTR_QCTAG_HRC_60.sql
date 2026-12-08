-- group: QC-临床营养专业
-- job_id: 500821778311407621
-- job_name: NTR_QCTAG_HRC_60
-- job_update_time: 2026-07-03 14:19:25
-- exported_at: 2026-07-07T10:28:14
-- ============================================================
-- NTR_QCTAG_HRC 抽取脚本
-- 专业: 临床营养专业
-- 目标表: public.NTR_QCTAG_HRC (营养学专项_人员配置统计)
-- 数据源: HDW ods schema
-- 规则: 主临时表仅捕获增量重建 key；住院类目标表从 ods_win60.inpatient_encounter 取 key 和 org.id。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_hrc_main;

CREATE TABLE tmp.tmp_ntr_qctag_hrc_main
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_ntr_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    e.employee_id_text AS REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS STAT_DATE_AT,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        CAST(employee_id AS VARCHAR) AS employee_id_text,
        CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
        lake_modified_at
    FROM ods_win60.employee_info
) e
LEFT JOIN public.basedata_organization org
    ON e.hospital_soid_text = org.code
    AND org.is_del='0'
WHERE
    e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_ntr_qctag_hrc_main_key
ON tmp.tmp_ntr_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_hrc_01_detail;

CREATE TABLE tmp.tmp_ntr_qctag_hrc_01_detail
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    STAT_TYPE_NO varchar(64),
    STAT_TYPE_NAME varchar(64),
    STAT_SOURCE_NO varchar(64),
    STAT_SOURCE_NAME varchar(64),
    STAT_DAT_VER TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    EMPLOYEE_ID varchar(64),
    EMPLOYEE_NO varchar(64),
    EMPLOYEE_NAME varchar(128),
    EMPL_TYPE_CODE varchar(64),
    EMPL_TYPE_NO varchar(64),
    EMPL_TYPE_NAME varchar(128),
    IS_NTR_DOCTOR varchar(8),
    IS_NTR_NURSE varchar(8),
    IS_NTR_TECH varchar(8),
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

INSERT INTO tmp.tmp_ntr_qctag_hrc_01_detail
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    STAT_TYPE_NO,
    STAT_TYPE_NAME,
    STAT_SOURCE_NO,
    STAT_SOURCE_NAME,
    STAT_DAT_VER,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    EMPL_TYPE_NO,
    EMPL_TYPE_NAME,
    IS_NTR_DOCTOR,
    IS_NTR_NURSE,
    IS_NTR_TECH,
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
    m.REPORT_DETAIL_ID,
    m.STAT_DATE_AT,
    'MONTH' AS STAT_TYPE_NO,
    '月度' AS STAT_TYPE_NAME,
    'EMPLOYEE_INFO' AS STAT_SOURCE_NO,
    '员工基础信息' AS STAT_SOURCE_NAME,
    COALESCE(e.modified_at, e.created_at, e.lake_modified_at) AS STAT_DAT_VER,
    CAST(e.org_id AS VARCHAR) AS DEPT_ID,
    CAST(e.org_id AS VARCHAR) AS DEPT_NO,
    CASE WHEN LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(营养)' THEN '营养科' ELSE CAST(e.org_id AS VARCHAR) END AS DEPT_NAME,
    e.employee_id_text AS EMPLOYEE_ID,
    e.employee_no AS EMPLOYEE_NO,
    e.employee_name AS EMPLOYEE_NAME,
    CAST(e.employment_type_code AS VARCHAR) AS EMPL_TYPE_CODE,
    CAST(e.employment_type_code AS VARCHAR) AS EMPL_TYPE_NO,
    CASE
        WHEN LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(护士|护理)' THEN '护士'
        WHEN LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(技师|技术)' THEN '技师'
        WHEN LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(医师|医生|临床)' THEN '医师'
        ELSE CAST(e.employment_type_code AS VARCHAR)
    END AS EMPL_TYPE_NAME,
    CASE WHEN LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(营养)' AND LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(医师|医生|临床)' THEN '98175' ELSE '98176' END AS IS_NTR_DOCTOR,
    CASE WHEN LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(营养)' AND LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(护士|护理)' THEN '98175' ELSE '98176' END AS IS_NTR_NURSE,
    CASE WHEN LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(营养)' AND LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(技师|技术)' THEN '98175' ELSE '98176' END AS IS_NTR_TECH,
    CAST(e.hospital_soid AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(e.hospital_soid AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    e.hospital_soid_text AS HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(e.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    COALESCE(e.created_at, e.modified_at, e.lake_modified_at) AS CREATED_AT,
    COALESCE(e.modified_at, e.created_at, e.lake_modified_at) AS MODIFIED_AT,
    'EMPLOYEE_INFO' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(e.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ntr_qctag_hrc_main m
INNER JOIN (
    SELECT
        CAST(employee_id AS VARCHAR) AS employee_id_text,
        CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
        employee_id,
        employee_no,
        employee_name,
        org_id,
        employment_type_code,
        employee_specialty,
        employee_intro,
        prescription_chapter,
        hospital_soid,
        lake_del_flag,
        created_at,
        modified_at,
        lake_modified_at
    FROM ods_win60.employee_info
    WHERE
        COALESCE(lake_del_flag, 0) = 0
) e
    ON m.REPORT_DETAIL_ID = e.employee_id_text
WHERE
    LOWER(COALESCE(e.employee_specialty, '') || ' ' || COALESCE(e.employee_intro, '') || ' ' || COALESCE(e.prescription_chapter, '')) ~ '(营养)'
;

CREATE INDEX idx_tmp_ntr_qctag_hrc_01_key
ON tmp.tmp_ntr_qctag_hrc_01_detail
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_hrc_99_final;

CREATE TABLE tmp.tmp_ntr_qctag_hrc_99_final
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    STAT_TYPE_NO varchar(64),
    STAT_TYPE_NAME varchar(64),
    STAT_SOURCE_NO varchar(64),
    STAT_SOURCE_NAME varchar(64),
    STAT_DAT_VER TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    EMPLOYEE_ID varchar(64),
    EMPLOYEE_NO varchar(64),
    EMPLOYEE_NAME varchar(128),
    EMPL_TYPE_CODE varchar(64),
    EMPL_TYPE_NO varchar(64),
    EMPL_TYPE_NAME varchar(128),
    IS_NTR_DOCTOR varchar(8),
    IS_NTR_NURSE varchar(8),
    IS_NTR_TECH varchar(8),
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

INSERT INTO tmp.tmp_ntr_qctag_hrc_99_final
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    STAT_TYPE_NO,
    STAT_TYPE_NAME,
    STAT_SOURCE_NO,
    STAT_SOURCE_NAME,
    STAT_DAT_VER,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    EMPL_TYPE_NO,
    EMPL_TYPE_NAME,
    IS_NTR_DOCTOR,
    IS_NTR_NURSE,
    IS_NTR_TECH,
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
    d.REPORT_DETAIL_ID AS REPORT_DETAIL_ID, -- 统计明细ID
    d.STAT_DATE_AT AS STAT_DATE_AT, -- 统计日期
    d.STAT_TYPE_NO AS STAT_TYPE_NO, -- 统计类型编号
    d.STAT_TYPE_NAME AS STAT_TYPE_NAME, -- 统计类型名称
    d.STAT_SOURCE_NO AS STAT_SOURCE_NO, -- 统计来源编号
    d.STAT_SOURCE_NAME AS STAT_SOURCE_NAME, -- 统计来源名称
    d.STAT_DAT_VER AS STAT_DAT_VER, -- 统计数据版本时间
    d.DEPT_ID AS DEPT_ID, -- 科室ID
    d.DEPT_NO AS DEPT_NO, -- 科室编号
    d.DEPT_NAME AS DEPT_NAME, -- 科室名称
    d.EMPLOYEE_ID AS EMPLOYEE_ID, -- 员工ID
    d.EMPLOYEE_NO AS EMPLOYEE_NO, -- 员工编号
    d.EMPLOYEE_NAME AS EMPLOYEE_NAME, -- 员工姓名
    d.EMPL_TYPE_CODE AS EMPL_TYPE_CODE, -- 员工类型代码
    d.EMPL_TYPE_NO AS EMPL_TYPE_NO, -- 员工类型编号
    d.EMPL_TYPE_NAME AS EMPL_TYPE_NAME, -- 员工类型名称
    d.IS_NTR_DOCTOR AS IS_NTR_DOCTOR, -- 营养科医师标志，98175=是，98176=否
    d.IS_NTR_NURSE AS IS_NTR_NURSE, -- 营养科护士标志，98175=是，98176=否
    d.IS_NTR_TECH AS IS_NTR_TECH, -- 营养科技师标志，98175=是，98176=否
    d.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    d.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    d.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    d.SYS_SOID AS SYS_SOID, -- 系统SOID
    d.IS_DEL AS IS_DEL, -- 删除标志
    d.CREATED_AT AS CREATED_AT, -- 创建时间
    d.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    d.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    d.IS_SYNC AS IS_SYNC, -- 同步标志
    d.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    d.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    d.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    d.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ntr_qctag_hrc_01_detail d
;

DELETE FROM public.NTR_QCTAG_HRC t
USING tmp.tmp_ntr_qctag_hrc_99_final f
WHERE
    t.REPORT_DETAIL_ID = f.REPORT_DETAIL_ID
    AND t.STAT_DATE_AT = f.STAT_DATE_AT
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
    AND t.SYS_SOID = f.SYS_SOID
;

INSERT INTO public.NTR_QCTAG_HRC
(
    REPORT_DETAIL_ID, -- 统计明细ID
    STAT_DATE_AT, -- 统计日期
    STAT_TYPE_NO, -- 统计类型编号
    STAT_TYPE_NAME, -- 统计类型名称
    STAT_SOURCE_NO, -- 统计来源编号
    STAT_SOURCE_NAME, -- 统计来源名称
    STAT_DAT_VER, -- 统计数据版本时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    EMPLOYEE_ID, -- 员工ID
    EMPLOYEE_NO, -- 员工编号
    EMPLOYEE_NAME, -- 员工姓名
    EMPL_TYPE_CODE, -- 员工类型代码
    EMPL_TYPE_NO, -- 员工类型编号
    EMPL_TYPE_NAME, -- 员工类型名称
    IS_NTR_DOCTOR, -- 营养科医师标志，98175=是，98176=否
    IS_NTR_NURSE, -- 营养科护士标志，98175=是，98176=否
    IS_NTR_TECH, -- 营养科技师标志，98175=是，98176=否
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
    f.REPORT_DETAIL_ID AS REPORT_DETAIL_ID, -- 统计明细ID
    f.STAT_DATE_AT AS STAT_DATE_AT, -- 统计日期
    f.STAT_TYPE_NO AS STAT_TYPE_NO, -- 统计类型编号
    f.STAT_TYPE_NAME AS STAT_TYPE_NAME, -- 统计类型名称
    f.STAT_SOURCE_NO AS STAT_SOURCE_NO, -- 统计来源编号
    f.STAT_SOURCE_NAME AS STAT_SOURCE_NAME, -- 统计来源名称
    f.STAT_DAT_VER AS STAT_DAT_VER, -- 统计数据版本时间
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.EMPLOYEE_ID AS EMPLOYEE_ID, -- 员工ID
    f.EMPLOYEE_NO AS EMPLOYEE_NO, -- 员工编号
    f.EMPLOYEE_NAME AS EMPLOYEE_NAME, -- 员工姓名
    f.EMPL_TYPE_CODE AS EMPL_TYPE_CODE, -- 员工类型代码
    f.EMPL_TYPE_NO AS EMPL_TYPE_NO, -- 员工类型编号
    f.EMPL_TYPE_NAME AS EMPL_TYPE_NAME, -- 员工类型名称
    f.IS_NTR_DOCTOR AS IS_NTR_DOCTOR, -- 营养科医师标志，98175=是，98176=否
    f.IS_NTR_NURSE AS IS_NTR_NURSE, -- 营养科护士标志，98175=是，98176=否
    f.IS_NTR_TECH AS IS_NTR_TECH, -- 营养科技师标志，98175=是，98176=否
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
FROM tmp.tmp_ntr_qctag_hrc_99_final f
;

