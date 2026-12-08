-- ============================================================
-- MAHP_QCTAG_HRC 抽取脚本
-- 专业: 病案管理
-- 目标表: public.MAHP_QCTAG_HRC (病案管理_人员配置统计)
-- 数据源: HDW ods schema
-- 规则: HRC 人员配置统计快照；STAT_DATE_AT 取 CURRENT_DATE - 1；使用 EMPLOYEE_INFO、ORGANIZATION_X_EMPLOYEE、ORGANIZATION 当前有效关系，不使用时间戳增量捕获。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_main;

CREATE TABLE tmp.tmp_mahp_qctag_hrc_main
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    EMPLOYEE_ID numeric,
    ORG_ID numeric,
    HOSPITAL_SOID_NUM numeric,
    HOSPITAL_SOID_TEXT varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_mahp_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    EMPLOYEE_ID,
    ORG_ID,
    HOSPITAL_SOID_NUM,
    HOSPITAL_SOID_TEXT,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    MD5(A.employee_id_text || '|' || CAST(OXE.org_id AS VARCHAR) || '|' || A.hospital_soid_text || '|' || TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') || '|WIN60') AS REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS STAT_DATE_AT,
    A.employee_id AS EMPLOYEE_ID,
    OXE.org_id AS ORG_ID,
    A.hospital_soid AS HOSPITAL_SOID_NUM,
    A.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        employee_id,
        CAST(employee_id AS VARCHAR) AS employee_id_text,
        hospital_soid,
        CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
        is_del
    FROM ods_win60.employee_info
) A
INNER JOIN ods_win60.organization_x_employee OXE
    ON OXE.employee_id = A.employee_id
    AND OXE.hospital_soid = A.hospital_soid
    AND COALESCE(OXE.is_del, 0) = 0
INNER JOIN ods_win60.organization DEPT
    ON DEPT.org_id = OXE.org_id
    AND DEPT.hospital_soid = A.hospital_soid
    AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267', '152638')
    AND CAST(DEPT.org_status AS VARCHAR) = '98360'
    AND COALESCE(DEPT.is_del, 0) = 0
LEFT JOIN public.basedata_organization hos
    ON A.hospital_soid_text = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON A.hospital_soid_text = org.code
    AND org.is_del='0'
WHERE
    COALESCE(A.is_del, 0) = 0
    AND DEPT.org_name LIKE '%病案%'
    AND hos.id IS NOT NULL
    AND org.id IS NOT NULL
;

CREATE INDEX idx_tmp_mahp_qctag_hrc_main_key
ON tmp.tmp_mahp_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    EMPLOYEE_ID,
    ORG_ID,
    HOSPITAL_SOID_NUM
);

DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_01_detail;

CREATE TABLE tmp.tmp_mahp_qctag_hrc_01_detail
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
    ACTUAL_WORK_DURATION numeric(9,2),
    IP_ADMIN_FLAG varchar(8),
    OP_ADMIN_FLAG varchar(8),
    CODER_FLAG varchar(8),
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
    LOCAL_TABLE_CREATED_AT varchar(64),
    RN BIGINT
);

INSERT INTO tmp.tmp_mahp_qctag_hrc_01_detail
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
    ACTUAL_WORK_DURATION,
    IP_ADMIN_FLAG,
    OP_ADMIN_FLAG,
    CODER_FLAG,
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
    LOCAL_TABLE_CREATED_AT ,
    RN
)
SELECT
    m.REPORT_DETAIL_ID,
    m.STAT_DATE_AT,
    '01' AS STAT_TYPE_NO,
    '日报' AS STAT_TYPE_NAME,
    'EMPLOYEE_INFO' AS STAT_SOURCE_NO,
    '员工基础信息' AS STAT_SOURCE_NAME,
    COALESCE(GREATEST(A.modified_at, OXE.modified_at, DEPT.modified_at), GREATEST(A.created_at, OXE.created_at, DEPT.created_at), GREATEST(A.lake_modified_at, OXE.lake_modified_at, DEPT.lake_modified_at), clock_timestamp()) AS STAT_DAT_VER,
    CAST(DEPT.org_id AS VARCHAR) AS DEPT_ID,
    DEPT.org_no AS DEPT_NO,
    DEPT.org_name AS DEPT_NAME,
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    A.employee_no AS EMPLOYEE_NO,
    A.employee_name AS EMPLOYEE_NAME,
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_CODE,
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_NO,
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_NAME,
    CAST(1 AS NUMERIC(9, 2)) AS ACTUAL_WORK_DURATION,
    '98175' AS IP_ADMIN_FLAG,
    '98175' AS OP_ADMIN_FLAG,
    '98175' AS CODER_FLAG,
    m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_ID,
    m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(0 AS SMALLINT) AS IS_DEL,
    COALESCE(A.created_at, OXE.created_at, DEPT.created_at, A.lake_modified_at) AS CREATED_AT,
    COALESCE(GREATEST(A.modified_at, OXE.modified_at, DEPT.modified_at), GREATEST(A.created_at, OXE.created_at, DEPT.created_at), GREATEST(A.lake_modified_at, OXE.lake_modified_at, DEPT.lake_modified_at), clock_timestamp()) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(A.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT,
    ROW_NUMBER() over(partition by M.report_detail_id, M.stat_date_at, M.hosp_scope_soid, M.sys_soid) as RN
FROM tmp.tmp_mahp_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
    ON m.EMPLOYEE_ID = A.employee_id
    AND m.HOSPITAL_SOID_NUM = A.hospital_soid
INNER JOIN ods_win60.organization_x_employee OXE
    ON OXE.employee_id = A.employee_id
    AND OXE.hospital_soid = A.hospital_soid
    AND m.ORG_ID = OXE.org_id
    AND COALESCE(OXE.is_del, 0) = 0
INNER JOIN ods_win60.organization DEPT
    ON DEPT.org_id = OXE.org_id
    AND DEPT.hospital_soid = A.hospital_soid
    AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267', '152638')
    AND CAST(DEPT.org_status AS VARCHAR) = '98360'
    AND COALESCE(DEPT.is_del, 0) = 0
WHERE
    COALESCE(A.is_del, 0) = 0
    AND DEPT.org_name LIKE '%病案%'
    AND m.HOSP_SCOPE_SOID IS NOT NULL
;

CREATE INDEX idx_tmp_mahp_qctag_hrc_01_key
ON tmp.tmp_mahp_qctag_hrc_01_detail
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_99_final;

CREATE TABLE tmp.tmp_mahp_qctag_hrc_99_final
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
    ACTUAL_WORK_DURATION numeric(9,2),
    IP_ADMIN_FLAG varchar(8),
    OP_ADMIN_FLAG varchar(8),
    CODER_FLAG varchar(8),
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

INSERT INTO tmp.tmp_mahp_qctag_hrc_99_final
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
    ACTUAL_WORK_DURATION,
    IP_ADMIN_FLAG,
    OP_ADMIN_FLAG,
    CODER_FLAG,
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
    d.ACTUAL_WORK_DURATION AS ACTUAL_WORK_DURATION, -- 实际工作时长/人月
    d.IP_ADMIN_FLAG AS IP_ADMIN_FLAG, -- 住院病案管理人员标志，98175=是，98176=否
    d.OP_ADMIN_FLAG AS OP_ADMIN_FLAG, -- 门诊病案管理人员标志，98175=是，98176=否
    d.CODER_FLAG AS CODER_FLAG, -- 病案编码人员标志，98175=是，98176=否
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
FROM tmp.tmp_mahp_qctag_hrc_01_detail d WHERE RN=1;

DELETE FROM public.MAHP_QCTAG_HRC t
USING tmp.tmp_mahp_qctag_hrc_main m
WHERE
    t.REPORT_DETAIL_ID = m.REPORT_DETAIL_ID
    AND t.STAT_DATE_AT = m.STAT_DATE_AT
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
    AND t.SYS_SOID = m.SYS_SOID
;

INSERT INTO public.MAHP_QCTAG_HRC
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
    ACTUAL_WORK_DURATION, -- 实际工作时长/人月
    IP_ADMIN_FLAG, -- 住院病案管理人员标志，98175=是，98176=否
    OP_ADMIN_FLAG, -- 门诊病案管理人员标志，98175=是，98176=否
    CODER_FLAG, -- 病案编码人员标志，98175=是，98176=否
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
SELECT distinct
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
    f.ACTUAL_WORK_DURATION AS ACTUAL_WORK_DURATION, -- 实际工作时长/人月
    f.IP_ADMIN_FLAG AS IP_ADMIN_FLAG, -- 住院病案管理人员标志，98175=是，98176=否
    f.OP_ADMIN_FLAG AS OP_ADMIN_FLAG, -- 门诊病案管理人员标志，98175=是，98176=否
    f.CODER_FLAG AS CODER_FLAG, -- 病案编码人员标志，98175=是，98176=否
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
FROM tmp.tmp_mahp_qctag_hrc_99_final f
;

