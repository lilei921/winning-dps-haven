# 作业: 临床营养_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500821778311407621 - NTR_QCTAG_HRC_60)

目标表：PUBLIC.NTR_QCTAG_HRC


```sql
-- ============================================================
-- NTR_QCTAG_HRC 临床营养专业 60 HDW 抽取脚本
-- 目标表: public.NTR_QCTAG_HRC （营养学专项_人员配置统计）
-- 指标基线: 临床营养.xlsx（Sheet1 SQL/ODS_SQL 列）
-- 源库: ods_win60.employee_info,
     organization_x_employee,
     organization
-- 目标库: public
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- FLAG 口径: IS_NTR_DOCTOR / IS_NTR_NURSE / IS_NTR_TECH 按临床营养.xlsx 人员类型代码判定
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段、公共表表达式和派生子查询。
-- 本表为人员配置日快照: STAT_DATE_AT = CURRENT_DATE - 1，写入前先删除同一天快照，不走增量。
-- 人员范围: 营养科室(org_name LIKE '%营养%')、在职(employment_status = 152437)。
-- 医师类型代码: 399786181,
     253530,
     253531,
     253532,
     253533,
     253534,
     253536,
     253545。
-- 护士类型代码: 253535,
     399767227；技师类型代码: 399695525。
-- 本表无院区来源字段，HOSPITAL_SOID 与 HOSP_SCOPE_SOID 同取 basedata_organization.id。
-- 数据前置条件: 需先完成 organization_x_employee 人员科室关联同步。该表为空时本表无输出，即便 organization 中已存在营养科记录也无法关联出人员。
-- ============================================================
-- ------------------------------------------------------------
-- 00 主临时表: 营养科在职人员快照 key，一人一行取最小科室
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_hrc_main;
CREATE TABLE tmp.tmp_ntr_qctag_hrc_main
(
REPORT_DETAIL_ID varchar(64),
EMPLOYEE_ID_NUM numeric(19,
     0),
DEPT_ID varchar(64),
DEPT_ID_NUM numeric(19,
     0),
STAT_DATE_AT varchar(8),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_ntr_qctag_hrc_main
(
REPORT_DETAIL_ID,
EMPLOYEE_ID_NUM,
DEPT_ID,
DEPT_ID_NUM,
STAT_DATE_AT,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT ON (A.employee_id)
CAST(A.employee_id AS VARCHAR) AS REPORT_DETAIL_ID,
A.employee_id AS EMPLOYEE_ID_NUM,
CAST(DEPT.org_id AS VARCHAR) AS DEPT_ID,
DEPT.org_id AS DEPT_ID_NUM,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS STAT_DATE_AT,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
AND COALESCE(OXE.is_del,
     0) = 0
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267',
     '152638')
AND CAST(DEPT.org_status AS VARCHAR) = '98360'
AND COALESCE(DEPT.is_del,
     0) = 0
LEFT JOIN public.basedata_organization org
ON CAST(A.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND CAST(A.employment_status AS VARCHAR) = '152437'
AND DEPT.org_name LIKE '%营养%'
ORDER BY
A.employee_id,
DEPT.org_id
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_hrc_main;
CREATE INDEX idx_tmp_ntr_qctag_hrc_main ON tmp.tmp_ntr_qctag_hrc_main
(
REPORT_DETAIL_ID,
STAT_DATE_AT,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 01 业务结果表: 营养科人员配置日快照
-- ------------------------------------------------------------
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
IS_DEL smallint,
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
m.REPORT_DETAIL_ID AS REPORT_DETAIL_ID,
-- 统计明细ID
m.STAT_DATE_AT AS STAT_DATE_AT,
-- 统计日期
'MONTH' AS STAT_TYPE_NO,
-- 统计类型编号
'月度' AS STAT_TYPE_NAME,
-- 统计类型名称
'EMPLOYEE_INFO' AS STAT_SOURCE_NO,
-- 统计来源编号
'员工基础信息' AS STAT_SOURCE_NAME,
-- 统计来源名称
A.lake_modified_at AS STAT_DAT_VER,
-- 统计数据版本时间
CAST(DEPT.org_id AS VARCHAR) AS DEPT_ID,
-- 科室ID
DEPT.org_no AS DEPT_NO,
-- 科室编号
CAST(DEPT.org_name AS VARCHAR) AS DEPT_NAME,
-- 科室名称
CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
-- 员工ID
A.employee_no AS EMPLOYEE_NO,
-- 员工编号
A.employee_name AS EMPLOYEE_NAME,
-- 员工姓名
CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_CODE,
-- 员工类型代码
emp_type_vs.value_no AS EMPL_TYPE_NO,
-- 员工类型编号
emp_type_vs.value_desc AS EMPL_TYPE_NAME,
-- 员工类型名称
CASE
WHEN CAST(A.employment_type_code AS VARCHAR) IN ('399786181',
     '253530',
     '253531',
     '253532',
     '253533',
     '253534',
     '253536',
     '253545') 
THEN '98175'
ELSE '98176'
END AS IS_NTR_DOCTOR,
-- 营养科医师标志，98175=是，98176=否
CASE
WHEN CAST(A.employment_type_code AS VARCHAR) IN ('253535',
     '399767227') 
THEN '98175'
ELSE '98176'
END AS IS_NTR_NURSE,
-- 营养科护士标志，98175=是，98176=否
CASE
WHEN CAST(A.employment_type_code AS VARCHAR) = '399695525' 
THEN '98175'
ELSE '98176'
END AS IS_NTR_TECH,
-- 营养科技师标志，98175=是，98176=否
CAST(A.hospital_soid AS VARCHAR) AS HOSPITAL_AREA_ID,
-- 院区ID
CAST(A.hospital_soid AS VARCHAR) AS HOSPITAL_AREA_NO,
-- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 医疗机构SOID
m.HOSP_SCOPE_SOID AS HOSPITAL_SOID,
-- 医院SOID
m.SYS_SOID AS SYS_SOID,
-- 系统SOID
0 AS IS_DEL,
-- 删除标志
A.lake_modified_at AS CREATED_AT,
-- 创建时间
clock_timestamp() AS MODIFIED_AT,
-- 修改时间
'EMPLOYEE_INFO' AS SYS_DATA_SOURCE,
-- 系统数据来源
'0' AS IS_SYNC,
-- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
-- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
-- 本地修改时间
CAST(A.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
FROM tmp.tmp_ntr_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
ON m.EMPLOYEE_ID_NUM = A.employee_id
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = m.DEPT_ID_NUM
LEFT JOIN public.value_set emp_type_vs
ON CAST(A.employment_type_code AS VARCHAR) = emp_type_vs.value_id
LEFT JOIN public.basedata_organization org
ON CAST(A.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_hrc_01_detail;
CREATE INDEX idx_tmp_ntr_qctag_hrc_01_detail ON tmp.tmp_ntr_qctag_hrc_01_detail
(
REPORT_DETAIL_ID,
STAT_DATE_AT,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- 快照写入: 先删除前一日快照，再整批插入
DELETE 
FROM public.NTR_QCTAG_HRC
WHERE
STAT_DATE_AT = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
;
INSERT INTO public.NTR_QCTAG_HRC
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
f.REPORT_DETAIL_ID,
f.STAT_DATE_AT,
f.STAT_TYPE_NO,
f.STAT_TYPE_NAME,
f.STAT_SOURCE_NO,
f.STAT_SOURCE_NAME,
f.STAT_DAT_VER,
f.DEPT_ID,
f.DEPT_NO,
f.DEPT_NAME,
f.EMPLOYEE_ID,
f.EMPLOYEE_NO,
f.EMPLOYEE_NAME,
f.EMPL_TYPE_CODE,
f.EMPL_TYPE_NO,
f.EMPL_TYPE_NAME,
f.IS_NTR_DOCTOR,
f.IS_NTR_NURSE,
f.IS_NTR_TECH,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
f.SYS_DATA_SOURCE,
f.IS_SYNC,
f.LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ntr_qctag_hrc_01_detail f
;
```

