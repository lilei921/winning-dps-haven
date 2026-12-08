-- group: QC-感染性疾病专业
-- job_id: 500791176669423618
-- job_name: INFECT_QCTAG_HRC_60
-- job_update_time: 2026-06-30 19:04:40
-- exported_at: 2026-07-07T10:28:04
-- ============================================================
-- INFECT_QCTAG_HRC 抽取脚本
-- 专业: 感染性疾病专业
-- 目标表: public.INFECT_QCTAG_HRC (感染性疾病_人员配置统计)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表仅捕获增量 key；参与 ODS 表使用 lake_modified_at >= ${QCTAG_INCREMENT_TIME}。
-- ODS profile: GA2601 已验证 inpatient/outpatient/lis/employee/aers 等表。
-- flag 值域：98175=是，98176=否
-- HRC 人员配置；感染相关科室员工 + aers_event 血源性职业暴露。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_employee;

CREATE TABLE tmp.tmp_infect_qctag_hrc_employee
(
    employee_id numeric,
    employee_id_text varchar(64),
    employee_no varchar(64),
    employee_name varchar(128),
    employee_specialty varchar(128),
    employment_type_code varchar(64),
    employment_type_code_text varchar(64),
    hospital_soid numeric,
    hospital_soid_text varchar(64),
    is_del numeric,
    lake_del_flag numeric,
    created_at timestamp,
    modified_at timestamp,
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_infect_qctag_hrc_employee
(
    employee_id,
    employee_id_text,
    employee_no,
    employee_name,
    employee_specialty,
    employment_type_code,
    employment_type_code_text,
    hospital_soid,
    hospital_soid_text,
    is_del,
    lake_del_flag,
    created_at,
    modified_at,
    lake_modified_at
)
SELECT
    employee_id,
    CAST(employee_id AS VARCHAR) AS employee_id_text,
    employee_no,
    employee_name,
    employee_specialty,
    CAST(employment_type_code AS VARCHAR) AS employment_type_code,
    CAST(employment_type_code AS VARCHAR) AS employment_type_code_text,
    hospital_soid,
    CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
    is_del,
    lake_del_flag,
    created_at,
    modified_at,
    lake_modified_at
FROM
    ods_win60.employee_info
;

CREATE INDEX idx_tmp_infect_qctag_hrc_employee_key
ON tmp.tmp_infect_qctag_hrc_employee
(
    employee_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_main;

CREATE TABLE tmp.tmp_infect_qctag_hrc_main
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    EMPLOYEE_ID numeric,
    ORG_ID numeric,
    HOSPITAL_SOID_NUM numeric,
    HOSPITAL_SOID_TEXT varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_infect_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    EMPLOYEE_ID,
    ORG_ID,
    HOSPITAL_SOID_NUM,
    HOSPITAL_SOID_TEXT,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    A.employee_id_text || '|' || CAST(OXE.org_id AS VARCHAR) || '|' || A.hospital_soid_text || '|' || TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') || '|WIN60' AS REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS STAT_DATE_AT,
    A.employee_id AS EMPLOYEE_ID,
    OXE.org_id AS ORG_ID,
    A.hospital_soid AS HOSPITAL_SOID_NUM,
    A.hospital_soid_text AS HOSPITAL_SOID_TEXT,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM tmp.tmp_infect_qctag_hrc_employee A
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
LEFT JOIN public.basedata_organization org
    ON A.hospital_soid_text = org.code
    AND org.is_del='0'
WHERE
    COALESCE(A.is_del, 0) = 0
    AND (DEPT.org_name LIKE '%感染%' OR DEPT.org_name LIKE '%传染%' OR DEPT.org_name LIKE '%肝病%')
    AND org.id IS NOT NULL
;

CREATE INDEX idx_tmp_infect_qctag_hrc_main_key
ON tmp.tmp_infect_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_01_detail;

CREATE TABLE tmp.tmp_infect_qctag_hrc_01_detail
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
    BBE_FLAG varchar(8),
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

INSERT INTO tmp.tmp_infect_qctag_hrc_01_detail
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
    BBE_FLAG,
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
SELECT DISTINCT ON (m.REPORT_DETAIL_ID, m.STAT_DATE_AT, m.HOSP_SCOPE_SOID, m.SYS_SOID)
    m.REPORT_DETAIL_ID,
    m.STAT_DATE_AT,
    '02' AS STAT_TYPE_NO,
    '月报' AS STAT_TYPE_NAME,
    '01' AS STAT_SOURCE_NO,
    '护理人力资源/不良事件上报' AS STAT_SOURCE_NAME,
    COALESCE(GREATEST(A.modified_at, OXE.modified_at, DEPT.modified_at), GREATEST(A.created_at, OXE.created_at, DEPT.created_at), GREATEST(A.lake_modified_at, OXE.lake_modified_at, DEPT.lake_modified_at), clock_timestamp()) AS STAT_DAT_VER,
    CAST(DEPT.org_id AS VARCHAR) AS DEPT_ID,
    CAST(DEPT.org_no AS VARCHAR) AS DEPT_NO,
    CAST(DEPT.org_name AS VARCHAR) AS DEPT_NAME,
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    CAST(A.employee_no AS VARCHAR) AS EMPLOYEE_NO,
    CAST(A.employee_name AS VARCHAR) AS EMPLOYEE_NAME,
    CASE WHEN LOWER(COALESCE(emp_type_vs.value_desc, '')) ~ '(护士|护理|nurse)' AND EXISTS (SELECT 1 FROM ods_blsj.aers_event ae WHERE COALESCE(ae.lake_del_flag, 0) = 0 AND (ae.sbrid = A.employee_no OR ae.fxrid = A.employee_no OR ae.sbrxm = A.employee_name OR ae.fxrxm = A.employee_name) AND (COALESCE(ae.sjlx::varchar, '') || ' ' || COALESCE(ae.sjejlx::varchar, '') || ' ' || COALESCE(ae.sjzt, '') || ' ' || COALESCE(ae.sjzybx, '') || ' ' || COALESCE(ae.fsdd, '') || ' ' || COALESCE(ae.sjfsyy, '')) ~ '(血源|职业暴露|针刺|锐器|体液|黏膜|血液)') THEN '98175' ELSE '98176' END AS BBE_FLAG,
    m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_ID,
    m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    coalesce(m.HOSPITAL_SOID_TEXT,m.HOSP_SCOPE_SOID) AS HOSPITAL_SOID,
    m.SYS_SOID,
    --CAST(COALESCE(A.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
	CAST(COALESCE(NULLIF(A.lake_del_flag::varchar, ''), '0') AS SMALLINT) AS IS_DEL,
    COALESCE(A.created_at, OXE.created_at, DEPT.created_at, A.lake_modified_at) AS CREATED_AT,
    COALESCE(GREATEST(A.modified_at, OXE.modified_at, DEPT.modified_at), GREATEST(A.created_at, OXE.created_at, DEPT.created_at), GREATEST(A.lake_modified_at, OXE.lake_modified_at, DEPT.lake_modified_at), clock_timestamp()) AS MODIFIED_AT,
    'ODS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(A.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_infect_qctag_hrc_main m
INNER JOIN tmp.tmp_infect_qctag_hrc_employee A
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
LEFT JOIN public.value_set emp_type_vs
    ON A.employment_type_code_text = emp_type_vs.value_id
WHERE
    COALESCE(A.lake_del_flag, 0) = 0
    AND (DEPT.org_name LIKE '%感染%' OR DEPT.org_name LIKE '%传染%' OR DEPT.org_name LIKE '%肝病%')
    AND m.HOSP_SCOPE_SOID IS NOT NULL
ORDER BY
    m.REPORT_DETAIL_ID,
    m.STAT_DATE_AT,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    COALESCE(GREATEST(A.modified_at, OXE.modified_at, DEPT.modified_at), clock_timestamp()) DESC
;

CREATE INDEX idx_tmp_infect_qctag_hrc_01_key
ON tmp.tmp_infect_qctag_hrc_01_detail
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_hrc_99_final;

CREATE TABLE tmp.tmp_infect_qctag_hrc_99_final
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
    BBE_FLAG varchar(8),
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

INSERT INTO tmp.tmp_infect_qctag_hrc_99_final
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
    BBE_FLAG,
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
    d.REPORT_DETAIL_ID AS REPORT_DETAIL_ID, -- 报告明细标识
    d.STAT_DATE_AT AS STAT_DATE_AT, -- 报告统计日期
    d.STAT_TYPE_NO AS STAT_TYPE_NO, -- 统计报告类型编号
    d.STAT_TYPE_NAME AS STAT_TYPE_NAME, -- 统计报告类型名称
    d.STAT_SOURCE_NO AS STAT_SOURCE_NO, -- 统计数据来源编号
    d.STAT_SOURCE_NAME AS STAT_SOURCE_NAME, -- 统计数据来源名称
    d.STAT_DAT_VER AS STAT_DAT_VER, -- 数据刷新时间戳
    d.DEPT_ID AS DEPT_ID, -- 科室标识
    d.DEPT_NO AS DEPT_NO, -- 科室编号
    d.DEPT_NAME AS DEPT_NAME, -- 科室名称
    d.EMPLOYEE_ID AS EMPLOYEE_ID, -- 员工标识
    d.EMPLOYEE_NO AS EMPLOYEE_NO, -- 员工编号
    d.EMPLOYEE_NAME AS EMPLOYEE_NAME, -- 员工姓名
    d.BBE_FLAG AS BBE_FLAG, -- 血源性职业暴露标志
    d.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
    d.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
    coalesce(d.HOSPITAL_SOID,d.HOSP_SCOPE_SOID) AS HOSPITAL_SOID, -- 医院SOID
    d.SYS_SOID AS SYS_SOID, -- 系统SOID
    d.IS_DEL AS IS_DEL, -- 逻辑删除
    d.CREATED_AT AS CREATED_AT, -- 创建时间
    d.MODIFIED_AT AS MODIFIED_AT, -- 最后修改时间
    d.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    d.IS_SYNC AS IS_SYNC, -- 同步标志
    d.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    d.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    d.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    d.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_infect_qctag_hrc_main m
INNER JOIN tmp.tmp_infect_qctag_hrc_01_detail d
    ON m.REPORT_DETAIL_ID = d.REPORT_DETAIL_ID
    AND m.STAT_DATE_AT = d.STAT_DATE_AT
    AND m.HOSP_SCOPE_SOID = d.HOSP_SCOPE_SOID
    AND m.SYS_SOID = d.SYS_SOID
;

DELETE FROM public.INFECT_QCTAG_HRC t
USING tmp.tmp_infect_qctag_hrc_99_final f
WHERE
    t.REPORT_DETAIL_ID = f.REPORT_DETAIL_ID
    AND t.STAT_DATE_AT = f.STAT_DATE_AT
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
    AND t.SYS_SOID = f.SYS_SOID
;

INSERT INTO public.INFECT_QCTAG_HRC
(
    REPORT_DETAIL_ID, -- 报告明细标识
    STAT_DATE_AT, -- 报告统计日期
    STAT_TYPE_NO, -- 统计报告类型编号
    STAT_TYPE_NAME, -- 统计报告类型名称
    STAT_SOURCE_NO, -- 统计数据来源编号
    STAT_SOURCE_NAME, -- 统计数据来源名称
    STAT_DAT_VER, -- 数据刷新时间戳
    DEPT_ID, -- 科室标识
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    EMPLOYEE_ID, -- 员工标识
    EMPLOYEE_NO, -- 员工编号
    EMPLOYEE_NAME, -- 员工姓名
    BBE_FLAG, -- 血源性职业暴露标志
    HOSPITAL_AREA_ID, -- 院区标识
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 最后修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.REPORT_DETAIL_ID AS REPORT_DETAIL_ID, -- 报告明细标识
    f.STAT_DATE_AT AS STAT_DATE_AT, -- 报告统计日期
    f.STAT_TYPE_NO AS STAT_TYPE_NO, -- 统计报告类型编号
    f.STAT_TYPE_NAME AS STAT_TYPE_NAME, -- 统计报告类型名称
    f.STAT_SOURCE_NO AS STAT_SOURCE_NO, -- 统计数据来源编号
    f.STAT_SOURCE_NAME AS STAT_SOURCE_NAME, -- 统计数据来源名称
    f.STAT_DAT_VER AS STAT_DAT_VER, -- 数据刷新时间戳
    f.DEPT_ID AS DEPT_ID, -- 科室标识
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.EMPLOYEE_ID AS EMPLOYEE_ID, -- 员工标识
    f.EMPLOYEE_NO AS EMPLOYEE_NO, -- 员工编号
    f.EMPLOYEE_NAME AS EMPLOYEE_NAME, -- 员工姓名
    f.BBE_FLAG AS BBE_FLAG, -- 血源性职业暴露标志
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
    coalesce(f.HOSPITAL_SOID,f.HOSP_SCOPE_SOID) AS  HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 逻辑删除
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 最后修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_infect_qctag_hrc_99_final f
;

