-- ============================================================
-- REHAB_QCTAG_HRC 康复医学专业 HDW 抽取脚本
-- 目标表 public.REHAB_QCTAG_HRC
-- 源库 HDW source schema 按 ods_win60 路由
-- 目标库 public
-- 规则 _HRC 按快照重建，STAT_DATE_AT 取当前日期前一天，flag 字段按 98175=是 98176=否 输出，不使用通配字段和公共表表达式
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_main;

CREATE TABLE tmp.tmp_rehab_qctag_hrc_main
(
    employee_id numeric,
    org_id numeric,
    hospital_soid numeric,
    hosp_scope_soid varchar(64),
    hospital_area_id varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_rehab_qctag_hrc_main
(
    employee_id,
    org_id,
    hospital_soid,
    hosp_scope_soid,
    hospital_area_id,
    sys_soid
)
SELECT DISTINCT
    A.employee_id,
    DEPT.org_id,
    A.hospital_soid,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(org.id AS VARCHAR) AS hospital_area_id,
    'WIN60' AS sys_soid
FROM ods_win60.employee_info A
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
    ON CAST(A.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    COALESCE(A.is_del, 0) = 0
    AND DEPT.org_name LIKE '%康复%'
;

CREATE INDEX idx_tmp_rehab_qctag_hrc_main_key
ON tmp.tmp_rehab_qctag_hrc_main(employee_id, org_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_99_final;

CREATE TABLE tmp.tmp_rehab_qctag_hrc_99_final
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    STAT_TYPE_NO varchar(64),
    STAT_TYPE_NAME varchar(64),
    STAT_SOURCE_NO varchar(64),
    STAT_SOURCE_NAME varchar(64),
    STAT_DAT_VER timestamp,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    EMPLOYEE_ID varchar(64),
    EMPLOYEE_NO varchar(64),
    EMPLOYEE_NAME varchar(128),
    EMPL_TYPE_CODE varchar(64),
    EMPL_TYPE_NO varchar(64),
    EMPL_TYPE_NAME varchar(128),
    IS_REHAB_DOCTOR varchar(8),
    IS_REHAB_NURSE varchar(8),
    IS_REHAB_THERAPIST varchar(8),
    ON_DUTY_FLAG varchar(8),
    FULL_TIME_FLAG varchar(8),
    REHAB_DEPT_FLAG varchar(8),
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

INSERT INTO tmp.tmp_rehab_qctag_hrc_99_final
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
    IS_REHAB_DOCTOR,
    IS_REHAB_NURSE,
    IS_REHAB_THERAPIST,
    ON_DUTY_FLAG,
    FULL_TIME_FLAG,
    REHAB_DEPT_FLAG,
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
    MD5(CAST(m.employee_id AS VARCHAR) || '|' || CAST(m.org_id AS VARCHAR) || '|' || TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') || '|WIN60') AS REPORT_DETAIL_ID, -- 统计明细ID
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS STAT_DATE_AT, -- 统计日期
    '01' AS STAT_TYPE_NO, -- 统计类型编号
    '日报' AS STAT_TYPE_NAME, -- 统计类型名称
    '01' AS STAT_SOURCE_NO, -- 统计来源编号
    '业务系统快照' AS STAT_SOURCE_NAME, -- 统计来源名称
    clock_timestamp() AS STAT_DAT_VER, -- 统计数据版本时间
    CAST(DEPT.org_id AS VARCHAR) AS DEPT_ID, -- 科室ID
    DEPT.org_no AS DEPT_NO, -- 科室编号
    DEPT.org_name AS DEPT_NAME, -- 科室名称
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID, -- 员工ID
    A.employee_no AS EMPLOYEE_NO, -- 员工编号
    A.employee_name AS EMPLOYEE_NAME, -- 员工姓名
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_CODE, -- 人员类型代码
    empl_type_vs.value_no AS EMPL_TYPE_NO, -- 人员类型编号
    empl_type_vs.value_desc AS EMPL_TYPE_NAME, -- 人员类型名称
    CASE WHEN A.employment_type_code IN (253530, 253531) OR A.expertise_code IN (101739, 101740, 101741, 101742, 101743) THEN '98175' ELSE '98176' END AS IS_REHAB_DOCTOR, -- 康复医师标志
    CASE WHEN A.employment_type_code = 253535 OR A.expertise_code IN (101751, 101752, 101753, 101754, 101755) THEN '98175' ELSE '98176' END AS IS_REHAB_NURSE, -- 康复护士标志
    CASE WHEN A.employment_type_code = 399695525 OR A.expertise_code IN (101758, 101759, 101760, 101761) THEN '98175' ELSE '98176' END AS IS_REHAB_THERAPIST, -- 康复治疗师标志
    CASE WHEN A.employee_status = 98360 AND A.employment_status = 152437 THEN '98175' ELSE '98176' END AS ON_DUTY_FLAG, -- 在岗标志
    CASE WHEN A.employment_status = 152437 THEN '98175' ELSE '98176' END AS FULL_TIME_FLAG, -- 全职标志
    '98175' AS REHAB_DEPT_FLAG, -- 康复科室标志
    m.hospital_area_id AS HOSPITAL_AREA_ID, -- 院区ID
    org.code AS HOSPITAL_AREA_NO, -- 院区编号
    m.hosp_scope_soid AS HOSP_SCOPE_SOID, -- 医疗机构范围SOID
    m.hospital_area_id AS HOSPITAL_SOID, -- 院区SOID
    m.sys_soid AS SYS_SOID, -- 系统SOID
    0 AS IS_DEL, -- 删除标志
    COALESCE(A.created_at, A.lake_modified_at) AS CREATED_AT, -- 创建时间
    clock_timestamp() AS MODIFIED_AT, -- 修改时间
    'HDW' AS SYS_DATA_SOURCE, -- 数据来源
    '0' AS IS_SYNC, -- 同步标志
    COALESCE(A.created_at, A.lake_modified_at) AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    TO_CHAR(A.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入库时间
FROM tmp.tmp_rehab_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
    ON m.employee_id = A.employee_id 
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
LEFT JOIN public.value_set empl_type_vs
    ON CAST(A.employment_type_code AS VARCHAR) = empl_type_vs.value_id
LEFT JOIN public.basedata_organization org
    ON CAST(A.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    m.org_id = DEPT.org_id
    AND COALESCE(A.is_del, 0) = 0
    AND DEPT.org_name LIKE '%康复%'and OXE.organization_x_employee_type is null
;

DELETE FROM public.REHAB_QCTAG_HRC t
USING tmp.tmp_rehab_qctag_hrc_99_final f
WHERE
    t.REPORT_DETAIL_ID = f.REPORT_DETAIL_ID
    AND t.STAT_DATE_AT = f.STAT_DATE_AT
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
    AND t.SYS_SOID = f.SYS_SOID
;

INSERT INTO public.REHAB_QCTAG_HRC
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
    IS_REHAB_DOCTOR,
    IS_REHAB_NURSE,
    IS_REHAB_THERAPIST,
    ON_DUTY_FLAG,
    FULL_TIME_FLAG,
    REHAB_DEPT_FLAG,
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
    f.EMPL_TYPE_CODE AS EMPL_TYPE_CODE, -- 人员类型代码
    f.EMPL_TYPE_NO AS EMPL_TYPE_NO, -- 人员类型编号
    f.EMPL_TYPE_NAME AS EMPL_TYPE_NAME, -- 人员类型名称
    f.IS_REHAB_DOCTOR AS IS_REHAB_DOCTOR, -- 康复医师标志
    f.IS_REHAB_NURSE AS IS_REHAB_NURSE, -- 康复护士标志
    f.IS_REHAB_THERAPIST AS IS_REHAB_THERAPIST, -- 康复治疗师标志
    f.ON_DUTY_FLAG AS ON_DUTY_FLAG, -- 在岗标志
    f.FULL_TIME_FLAG AS FULL_TIME_FLAG, -- 全职标志
    f.REHAB_DEPT_FLAG AS REHAB_DEPT_FLAG, -- 康复科室标志
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 院区SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入库时间
FROM tmp.tmp_rehab_qctag_hrc_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_99_final;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_main;

