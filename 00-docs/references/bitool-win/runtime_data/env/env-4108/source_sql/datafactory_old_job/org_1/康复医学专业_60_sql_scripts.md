# 作业: 康复医学专业_60 - SQL脚本

共 2 个子作业

## 子作业 1 (job498765960002922498 - REHAB_QCTAG_HRC_60)

目标表：PUBLIC.REHAB_QCTAG_HRC


```sql
-- ============================================================
-- REHAB_QCTAG_HRC 康复医学专业 HDW 抽取脚本
-- 目标表: public.REHAB_QCTAG_HRC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: _HRC 人员配置统计按快照重建且 STAT_DATE_AT 取 CURRENT_DATE-1；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 按工作簿 康复医学专业 ODS_SQL 列（R10 医师 / R13 护士 / R16 治疗师，人事系统 employee_info + organization_x_employee + organization）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_main;
CREATE TABLE tmp.tmp_rehab_qctag_hrc_main
(
EMPLOYEE_ID numeric(19,
     0),
DEPT_ID numeric(19,
     0),
DEPT_NO varchar(64),
DEPT_NAME varchar(128),
HOSPITAL_SOID_TEXT varchar(64),
HOSP_SCOPE_SOID varchar(64),
EMPL_TYPE_CODE varchar(64),
EMPLOYEE_STATUS varchar(64),
EMPLOYMENT_STATUS varchar(64),
LAKE_MODIFIED_AT timestamp,
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rehab_qctag_hrc_main
(
EMPLOYEE_ID,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
HOSPITAL_SOID_TEXT,
HOSP_SCOPE_SOID,
EMPL_TYPE_CODE,
EMPLOYEE_STATUS,
EMPLOYMENT_STATUS,
LAKE_MODIFIED_AT,
SYS_SOID
)
SELECT DISTINCT
emp.employee_id AS EMPLOYEE_ID,
dept.org_id AS DEPT_ID,
dept.org_no AS DEPT_NO,
dept.org_name AS DEPT_NAME,
CAST(emp.hospital_soid AS VARCHAR) AS HOSPITAL_SOID_TEXT,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(emp.employment_type_code AS VARCHAR) AS EMPL_TYPE_CODE,
CAST(emp.employee_status AS VARCHAR) AS EMPLOYEE_STATUS,
CAST(emp.employment_status AS VARCHAR) AS EMPLOYMENT_STATUS,
emp.lake_modified_at AS LAKE_MODIFIED_AT,
'WIN60' AS SYS_SOID
FROM ods_win60.employee_info emp
INNER JOIN ods_win60.organization_x_employee oxe
ON oxe.employee_id = emp.employee_id
AND oxe.hospital_soid = emp.hospital_soid
INNER JOIN ods_win60.organization dept
ON dept.org_id = oxe.org_id
AND dept.hospital_soid = emp.hospital_soid
LEFT JOIN public.basedata_organization org
ON CAST(emp.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(oxe.is_del,
     0) = 0
AND COALESCE(emp.is_del,
     0) = 0
AND CAST(dept.org_type_code AS VARCHAR) IN ('230267',
     '152638')
AND CAST(dept.org_status AS VARCHAR) = '98360'
AND COALESCE(dept.is_del,
     0) = 0
AND dept.org_name LIKE '%康复医学科%'
AND CAST(emp.employee_status AS VARCHAR) = '98360'
AND CAST(emp.employment_status AS VARCHAR) = '152437'
;
CREATE INDEX idx_tmp_rehab_qctag_hrc_main_key ON tmp.tmp_rehab_qctag_hrc_main(EMPLOYEE_ID,
     DEPT_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
-- 人员类别标志：按 ODS_SQL R10/R13/R16 的 EMPLOYMENT_TYPE_CODE 集合判定
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_01_role;
CREATE TABLE tmp.tmp_rehab_qctag_hrc_01_role
(
EMPLOYEE_ID numeric(19,
     0),
DEPT_ID numeric(19,
     0),
IS_REHAB_DOCTOR varchar(8),
IS_REHAB_NURSE varchar(8),
IS_REHAB_THERAPIST varchar(8)
);
INSERT INTO tmp.tmp_rehab_qctag_hrc_01_role
(
EMPLOYEE_ID,
DEPT_ID,
IS_REHAB_DOCTOR,
IS_REHAB_NURSE,
IS_REHAB_THERAPIST
)
SELECT
m.EMPLOYEE_ID AS EMPLOYEE_ID,
m.DEPT_ID AS DEPT_ID,
CASE 
WHEN m.EMPL_TYPE_CODE IN ('253530',
     '253531',
     '253532',
     '253533',
'253534',
     '253545',
     '399786181')
THEN '98175' 
ELSE '98176' 
END AS IS_REHAB_DOCTOR,
CASE 
WHEN m.EMPL_TYPE_CODE IN ('253535',
     '399767227')
THEN '98175' 
ELSE '98176' 
END AS IS_REHAB_NURSE,
CASE 
WHEN m.EMPL_TYPE_CODE = '399695525'
THEN '98175' 
ELSE '98176' 
END AS IS_REHAB_THERAPIST
FROM tmp.tmp_rehab_qctag_hrc_main m
;
CREATE INDEX idx_tmp_rehab_qctag_hrc_01_key ON tmp.tmp_rehab_qctag_hrc_01_role(EMPLOYEE_ID,
     DEPT_ID);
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
MD5(CAST(m.EMPLOYEE_ID AS VARCHAR) || '|' || CAST(m.DEPT_ID AS VARCHAR) || '|'
|| TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') || '|' || COALESCE(m.HOSP_SCOPE_SOID,
     '') || '|WIN60') AS REPORT_DETAIL_ID,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS STAT_DATE_AT,
'1' AS STAT_TYPE_NO,
'日报' AS STAT_TYPE_NAME,
'1' AS STAT_SOURCE_NO,
'WIN60医院信息系统' AS STAT_SOURCE_NAME,
clock_timestamp() AS STAT_DAT_VER,
CAST(m.DEPT_ID AS VARCHAR) AS DEPT_ID,
CAST(m.DEPT_NO AS VARCHAR) AS DEPT_NO,
m.DEPT_NAME AS DEPT_NAME,
CAST(m.EMPLOYEE_ID AS VARCHAR) AS EMPLOYEE_ID,
emp.employee_no AS EMPLOYEE_NO,
emp.employee_name AS EMPLOYEE_NAME,
m.EMPL_TYPE_CODE AS EMPL_TYPE_CODE,
et_vs.value_no AS EMPL_TYPE_NO,
et_vs.value_desc AS EMPL_TYPE_NAME,
COALESCE(r1.IS_REHAB_DOCTOR,
     '98176') AS IS_REHAB_DOCTOR,
COALESCE(r1.IS_REHAB_NURSE,
     '98176') AS IS_REHAB_NURSE,
COALESCE(r1.IS_REHAB_THERAPIST,
     '98176') AS IS_REHAB_THERAPIST,
CASE 
WHEN m.EMPLOYEE_STATUS = '98360' 
THEN '98175' 
ELSE '98176' 
END AS ON_DUTY_FLAG,
CASE 
WHEN m.EMPLOYMENT_STATUS = '152437' 
THEN '98175' 
ELSE '98176' 
END AS FULL_TIME_FLAG,
CASE 
WHEN m.DEPT_NAME LIKE '%康复医学科%' 
THEN '98175' 
ELSE '98176' 
END AS REHAB_DEPT_FLAG,
m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_ID,
m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID_TEXT AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(m.LAKE_MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_rehab_qctag_hrc_main m
INNER JOIN ods_win60.employee_info emp
ON m.EMPLOYEE_ID = emp.employee_id
LEFT JOIN tmp.tmp_rehab_qctag_hrc_01_role r1
ON m.EMPLOYEE_ID = r1.EMPLOYEE_ID
AND m.DEPT_ID = r1.DEPT_ID
LEFT JOIN public.value_set et_vs
ON CAST(m.EMPL_TYPE_CODE AS VARCHAR) = et_vs.value_id
;
CREATE INDEX idx_tmp_rehab_qctag_hrc_99_key ON tmp.tmp_rehab_qctag_hrc_99_final(REPORT_DETAIL_ID,
     STAT_DATE_AT,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.REHAB_QCTAG_HRC t
USING tmp.tmp_rehab_qctag_hrc_99_final f
WHERE
t.REPORT_DETAIL_ID = f.REPORT_DETAIL_ID
AND t.STAT_DATE_AT = f.STAT_DATE_AT
AND t.STAT_DATE_AT = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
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
f.REPORT_DETAIL_ID AS REPORT_DETAIL_ID,
     -- 报告明细标识
f.STAT_DATE_AT AS STAT_DATE_AT,
     -- 报告统计日期
f.STAT_TYPE_NO AS STAT_TYPE_NO,
     -- 统计类型代码
f.STAT_TYPE_NAME AS STAT_TYPE_NAME,
     -- 统计类型名称
f.STAT_SOURCE_NO AS STAT_SOURCE_NO,
     -- 统计来源代码
f.STAT_SOURCE_NAME AS STAT_SOURCE_NAME,
     -- 统计来源名称
f.STAT_DAT_VER AS STAT_DAT_VER,
     -- 统计版本时间
f.DEPT_ID AS DEPT_ID,
     -- 科室代码
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.EMPLOYEE_ID AS EMPLOYEE_ID,
     -- 员工标识
f.EMPLOYEE_NO AS EMPLOYEE_NO,
     -- 员工编码
f.EMPLOYEE_NAME AS EMPLOYEE_NAME,
     -- 员工姓名
f.EMPL_TYPE_CODE AS EMPL_TYPE_CODE,
     -- 员工类型代码
f.EMPL_TYPE_NO AS EMPL_TYPE_NO,
     -- 员工类型编码
f.EMPL_TYPE_NAME AS EMPL_TYPE_NAME,
     -- 员工类型名称
f.IS_REHAB_DOCTOR AS IS_REHAB_DOCTOR,
     -- 是否康复医学科医师
f.IS_REHAB_NURSE AS IS_REHAB_NURSE,
     -- 是否康复医学科护士
f.IS_REHAB_THERAPIST AS IS_REHAB_THERAPIST,
     -- 是否康复医学科治疗师
f.ON_DUTY_FLAG AS ON_DUTY_FLAG,
     -- 是否在岗
f.FULL_TIME_FLAG AS FULL_TIME_FLAG,
     -- 是否全职
f.REHAB_DEPT_FLAG AS REHAB_DEPT_FLAG,
     -- 是否康复医学科
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建日期时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改日期时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建日期时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建日期时间
FROM tmp.tmp_rehab_qctag_hrc_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_99_final;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_01_role;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_hrc_main;
```

## 子作业 2 (job498766215553476611 - REHAB_QCTAG_INP_RPT_60)

目标表：PUBLIC.REHAB_QCTAG_INP_RPT


```sql
-- ============================================================
-- REHAB_QCTAG_INP_RPT 康复医学专业 HDW 抽取脚本
-- 目标表: public.REHAB_QCTAG_INP_RPT
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 桌面 01 质量指标核查协作.xlsx 康复医学专业 ODS_SQL 列
-- 说明: 医嘱名称按 ODS_SQL 取自 inp_cli_order_item.cs_name，先物化到临时表再匹配；删除使用 _99_final 关联且不含 CAST
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_00_sr_enc;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_00_sr_enc
(
ENCOUNTER_ID NUMERIC(19,
     0)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_00_sr_enc
(
ENCOUNTER_ID
)
SELECT DISTINCT
CAST(sr.jzlsh AS NUMERIC(19,
     0)) AS ENCOUNTER_ID
FROM ods_vte.scale_report sr
WHERE
sr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND sr.jzlsh ~ '^[0-9]+$';
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_00_key ON tmp.tmp_rehab_qctag_inp_rpt_00_sr_enc(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_main;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_main
(
ENCOUNTER_ID NUMERIC(19,
     0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_main
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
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
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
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
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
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
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi2
ON ie.encounter_id = oi2.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi2.cli_order_id = ord.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.chart_main cm
ON ie.encounter_id = cm.encounter_id
INNER JOIN ods_win60.chart_assess_section cas
ON cm.chart_main_id = cas.chart_main_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR cas.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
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
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.organization dep
ON ie.current_dept_id = dep.org_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
dep.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_participant ip
ON ie.encounter_id = ip.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_participant ip2
ON ie.encounter_id = ip2.encounter_id
INNER JOIN ods_win60.employee_info emp
ON ip2.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ip2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN tmp.tmp_rehab_qctag_inp_rpt_00_sr_enc se
ON ie.encounter_id = se.ENCOUNTER_ID
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_main_key ON tmp.tmp_rehab_qctag_inp_rpt_main(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01a_primary_dx;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_01a_primary_dx
(
ENCOUNTER_ID NUMERIC(19,
     0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_01a_primary_dx
(
ENCOUNTER_ID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MAX(dx.diagnosis_no) AS PRIMARY_DIAG_NO,
MAX(dx.diagnosis_desc) AS PRIMARY_DIAG_NAME
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
WHERE
COALESCE(dx.is_del,
     0) = 0
AND dx.diagnosis_pri_sec_code = 98451
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_01a_key ON tmp.tmp_rehab_qctag_inp_rpt_01a_primary_dx(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01b_attending;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_01b_attending
(
ENCOUNTER_ID NUMERIC(19,
     0),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_01b_attending
(
ENCOUNTER_ID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MAX(CAST(ip.employee_id AS VARCHAR)) AS ATTENDING_DOCTOR_ID,
MAX(emp.employee_no) AS ATTENDING_DOCTOR_NO,
MAX(emp.employee_name) AS ATTENDING_DOCTOR_NAME
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inpatient_participant ip
ON m.ENCOUNTER_ID = ip.encounter_id
INNER JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
WHERE
COALESCE(ip.is_del,
     0) = 0
AND ip.inpat_participant_type_code = 1000096
AND COALESCE(emp.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_01b_key ON tmp.tmp_rehab_qctag_inp_rpt_01b_attending(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01_base;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_01_base
(
ENCOUNTER_ID NUMERIC(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT TIMESTAMP,
ADMIT_AT TIMESTAMP,
ADMIT_DEPT_ID varchar(64),
ADMIT_DEPT_NO varchar(32),
ADMIT_DEPT_NAME varchar(64),
DISCHARGE_AT TIMESTAMP,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
DISCHARGE_OUTCOME_CODE varchar(64),
DISCHARGE_OUTCOME_NO varchar(64),
DISCHARGE_OUTCOME_NAME varchar(128),
DEPT_ORG_NAME varchar(128),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_01_base
(
ENCOUNTER_ID,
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
ADMIT_AT,
ADMIT_DEPT_ID,
ADMIT_DEPT_NO,
ADMIT_DEPT_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NO,
DISCHARGE_OUTCOME_NAME,
DEPT_ORG_NAME,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
SOURCE_TABLE_CREATED_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
ie.created_at AS RECORD_AT,
ie.first_admitted_to_ward_at AS ADMIT_AT,
CAST(ie.current_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
ie.current_dept_no AS ADMIT_DEPT_NO,
ie.current_dept_name AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
ie.current_dept_no AS DISCH_DEPT_NO,
ie.current_dept_name AS DISCH_DEPT_NAME,
COALESCE(att.ATTENDING_DOCTOR_ID,
     '0') AS ATTENDING_DOCTOR_ID,
COALESCE(att.ATTENDING_DOCTOR_NO,
     '0') AS ATTENDING_DOCTOR_NO,
COALESCE(att.ATTENDING_DOCTOR_NAME,
     '0') AS ATTENDING_DOCTOR_NAME,
pd.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
pd.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
CAST(ie.discharge_outcome_code AS VARCHAR) AS DISCHARGE_OUTCOME_CODE,
oc_vs.value_no AS DISCHARGE_OUTCOME_NO,
oc_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
dep.org_name AS DEPT_ORG_NAME,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_01a_primary_dx pd
ON m.ENCOUNTER_ID = pd.ENCOUNTER_ID
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_01b_attending att
ON m.ENCOUNTER_ID = att.ENCOUNTER_ID
LEFT JOIN ods_win60.organization dep
ON ie.current_dept_id = dep.org_id
LEFT JOIN public.value_set et_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set oc_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = oc_vs.value_id;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_01_key ON tmp.tmp_rehab_qctag_inp_rpt_01_base(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_02_dx;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_02_dx
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
STROKE_DX_FLAG varchar(8),
SCI_DX_FLAG varchar(8),
TKA_OP_FLAG varchar(8),
SHOULDER_PAIN_FLAG varchar(8),
SHOULDER_PREV_DX_FLAG varchar(8),
UTI_DX_FLAG varchar(8),
BLADDER_DX_FLAG varchar(8),
VTE_DX_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_02_dx
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
STROKE_DX_FLAG,
SCI_DX_FLAG,
TKA_OP_FLAG,
SHOULDER_PAIN_FLAG,
SHOULDER_PREV_DX_FLAG,
UTI_DX_FLAG,
BLADDER_DX_FLAG,
VTE_DX_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_no ~ '^I6[0-9]'  
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS STROKE_DX_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN   dx.diagnosis_no LIKE '%S14%' 
OR dx.diagnosis_no LIKE '%S24%'
OR dx.diagnosis_no LIKE '%S34%'
OR dx.diagnosis_no LIKE '%T09.3%' 
OR dx.diagnosis_no LIKE '%T91.3%'
OR dx.diagnosis_no LIKE '%T91.3%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SCI_DX_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN  ope.OPERATION_NO ~ '^81\\.5[1-4]' and dx.DIAGNOSIS_NO ~ '^(Z96\\.601|Z96\\.602|Z98\\.800x607|Z98\\.800x608)'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS TKA_OP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (dx.diagnosis_no LIKE '%M89.001%' 
OR dx.diagnosis_no LIKE '%S46.800x006%'
OR dx.diagnosis_no LIKE '%M79.600x011%' 
OR dx.diagnosis_no LIKE '%M25.501%'
OR dx.diagnosis_desc LIKE '%肩%痛%')
AND (dx.admission_condition_code IS NULL 
OR dx.admission_condition_code IN (64641,
     64642))
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SHOULDER_PAIN_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (dx.diagnosis_no LIKE '%M89.001%' 
OR dx.diagnosis_no LIKE '%S46.800x006%'
OR dx.diagnosis_no LIKE '%M79.600x011%' 
OR dx.diagnosis_no LIKE '%M25.501%'
OR dx.diagnosis_desc LIKE '%肩%痛%')
AND (dx.admission_condition_code IS NULL 
OR dx.admission_condition_code IN (64640,
     64641,
     64642))
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SHOULDER_PREV_DX_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (dx.diagnosis_no LIKE '%N39.000%' 
OR dx.diagnosis_no LIKE '%N39.000x003%'
OR dx.diagnosis_no LIKE '%N39.001%')
AND (dx.admission_condition_code IS NULL 
OR dx.admission_condition_code IN (64641,
     64642))
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS UTI_DX_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_no LIKE '%N31.901%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLADDER_DX_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (dx.diagnosis_desc LIKE '%静脉血栓%'
OR dx.diagnosis_no LIKE '%I82.900x004%' 
OR dx.diagnosis_no LIKE '%I80.303%'
OR dx.diagnosis_no LIKE '%I26.9%' 
OR dx.diagnosis_no LIKE '%I80.2%')
AND (dx.admission_condition_code IS NULL 
OR dx.admission_condition_code IN (64641,
     64642))
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VTE_DX_FLAG
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
LEFT JOIN ods_win60.MAHP_DMTS_MAIN mahp
ON m.ENCOUNTER_ID = mahp.encounter_id and mahp.IS_DEL = 0
LEFT JOIN ods_win60.mahp_dmts_icd_operation ope
on  mahp.MAHP_DMTS_ID = ope.MAHP_DMTS_ID and ope.IS_DEL= 0
WHERE
COALESCE(dx.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_02_key ON tmp.tmp_rehab_qctag_inp_rpt_02_dx(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_03_order;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_03_order
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
ORDER_NAME varchar(2000),
ROUTE_DESC varchar(512)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_03_order
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
ORDER_NAME,
ROUTE_DESC
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(oi.cs_name AS VARCHAR) AS ORDER_NAME,
vs.value_desc AS ROUTE_DESC
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
LEFT JOIN public.value_set vs
ON CAST(oi.dosage_route_code AS VARCHAR) = vs.value_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(ord.is_del,
     0) = 0
AND COALESCE(ord.cli_order_status,
     0) <> 98440
AND COALESCE(vs.is_del,
     0) = 0
AND vs.code_system_id = '97829';
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_03_key ON tmp.tmp_rehab_qctag_inp_rpt_03_order(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_03b_order_flag;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_03b_order_flag
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
REHAB_TREAT_ORDER_FLAG varchar(8),
IV_INFUSION_FLAG varchar(8),
INTERMITTENT_CATH_FLAG varchar(8),
SHOULDER_PREV_ORDER_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_03b_order_flag
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
REHAB_TREAT_ORDER_FLAG,
IV_INFUSION_FLAG,
INTERMITTENT_CATH_FLAG,
SHOULDER_PREV_ORDER_FLAG
)
SELECT
o.ENCOUNTER_ID AS ENCOUNTER_ID,
o.SYS_SOID AS SYS_SOID,
o.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_NAME LIKE '%针刺疗法%' 
OR o.ORDER_NAME LIKE '%气压治疗%'
OR o.ORDER_NAME LIKE '%关节松动%' 
OR o.ORDER_NAME LIKE '%低频脉冲治疗%'
OR o.ORDER_NAME LIKE '%中频脉冲治疗%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS REHAB_TREAT_ORDER_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.ROUTE_DESC LIKE '%静滴%' 
OR o.ROUTE_DESC LIKE '%续静滴%'
OR o.ROUTE_DESC LIKE '%静脉滴注%' 
OR o.ROUTE_DESC LIKE '%泵入%'
OR o.ROUTE_DESC LIKE '%恒速泵%' 
OR o.ROUTE_DESC LIKE '%静脉给养%'
OR o.ROUTE_DESC LIKE '%中央静脉输注%' 
OR o.ROUTE_DESC LIKE '%TPN%'
OR o.ROUTE_DESC LIKE '%TCI%' 
OR o.ROUTE_DESC LIKE '%静注%'
OR o.ROUTE_DESC LIKE '%静推%' 
OR o.ROUTE_DESC LIKE '%静脉注射%'
OR o.ROUTE_DESC LIKE '%静脉冲入%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS IV_INFUSION_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_NAME LIKE '%间歇导尿%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS INTERMITTENT_CATH_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_NAME LIKE '%良肢位摆放%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SHOULDER_PREV_ORDER_FLAG
FROM tmp.tmp_rehab_qctag_inp_rpt_03_order o
GROUP BY
o.ENCOUNTER_ID,
o.SYS_SOID,
o.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_03b_key ON tmp.tmp_rehab_qctag_inp_rpt_03b_order_flag(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_04_emr;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_04_emr
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
MOTOR_ASSESS_FLAG varchar(8),
SPEECH_ASSESS_FLAG varchar(8),
SWALLOW_ASSESS_FLAG varchar(8),
NEURO_ASSESS_FLAG varchar(8),
TKA_FUNC_ASSESS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_04_emr
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
MOTOR_ASSESS_FLAG,
SPEECH_ASSESS_FLAG,
SWALLOW_ASSESS_FLAG,
NEURO_ASSESS_FLAG,
TKA_FUNC_ASSESS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN (es.inp_emr_set_title = '康复评定表' 
OR es.inp_emr_set_title LIKE '%运动功能评估%' 
OR es.inp_emr_set_title LIKE '%MAS%')
AND es.inp_emr_display_status_code = 399297355
AND (ec.inp_emr_content_plain_text LIKE '%Brunnstrom分期%'
OR ec.inp_emr_content_plain_text LIKE '%Fugl-Meyer运动功能%'
OR ec.inp_emr_content_plain_text LIKE '%上田敏偏瘫功能%'
OR ec.inp_emr_content_plain_text LIKE '%Rivermmead运动指数%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MOTOR_ASSESS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (es.inp_emr_set_title = '语言室失语症评定表(ABC法)' 
OR es.inp_emr_set_title LIKE '%BDAE%' 
OR es.inp_emr_set_title LIKE '%失语症%')
AND es.inp_emr_display_status_code = 399297355
AND (ec.inp_emr_content_plain_text LIKE '%失语症筛查表%'
OR ec.inp_emr_content_plain_text LIKE '%BDAE%'
OR ec.inp_emr_content_plain_text LIKE '%WAB%'
OR ec.inp_emr_content_plain_text LIKE '%Frenchay%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SPEECH_ASSESS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN es.inp_emr_set_title LIKE '%吞咽%'
AND es.inp_emr_display_status_code = 399297355
AND (ec.inp_emr_content_plain_text LIKE '%洼田饮水试验%'
OR ec.inp_emr_content_plain_text LIKE '%吞咽功能评定%'
OR ec.inp_emr_content_plain_text LIKE '%VFSS%'
OR ec.inp_emr_content_plain_text LIKE '%反复唾液吞咽试验%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SWALLOW_ASSESS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN es.inp_emr_set_title LIKE '%康复评定报告%'
AND es.inp_emr_display_status_code = 399297355
AND (ec.inp_emr_content_plain_text LIKE '%神经损伤平面%'
OR ec.inp_emr_content_plain_text LIKE '%ASIA%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS NEURO_ASSESS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN es.inp_emr_set_title LIKE '%康复评定%'
AND es.inp_emr_display_status_code = 399297355
AND (ec.inp_emr_content_plain_text LIKE '%HSS%'
OR ec.inp_emr_content_plain_text LIKE '%Harris%'
OR ec.inp_emr_content_plain_text LIKE '%膝关节功能%'
OR ec.inp_emr_content_plain_text LIKE '%髋关节功能%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS TKA_FUNC_ASSESS_FLAG
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.ENCOUNTER_ID = es.encounter_id
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(ec.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_04_key ON tmp.tmp_rehab_qctag_inp_rpt_04_emr(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_05a_adl_rows;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_05a_adl_rows
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
FIRST_SCORE NUMERIC(9,
     2),
LAST_SCORE NUMERIC(9,
     2)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_05a_adl_rows
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
FIRST_SCORE,
LAST_SCORE
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(FIRST_VALUE(cas.chart_section_total_point) OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SYS_SOID,
     m.HOSP_SCOPE_SOID 
ORDER BY cm.chart_main_at,
     cm.chart_main_id) AS NUMERIC(9,
     2)) AS FIRST_SCORE,
CAST(FIRST_VALUE(cas.chart_section_total_point) OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SYS_SOID,
     m.HOSP_SCOPE_SOID 
ORDER BY cm.chart_main_at DESC,
     cm.chart_main_id DESC) AS NUMERIC(9,
     2)) AS LAST_SCORE
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.chart_main cm
ON m.ENCOUNTER_ID = cm.encounter_id
INNER JOIN ods_win60.chart_assess_section cas
ON cm.chart_main_id = cas.chart_main_id
WHERE
COALESCE(cm.is_del,
     0) = 0
AND COALESCE(cas.is_del,
     0) = 0
AND cm.chart_template_type_code = 399282939;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_05a_key ON tmp.tmp_rehab_qctag_inp_rpt_05a_adl_rows(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_05_adl;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_05_adl
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
FIRST_SCORE NUMERIC(9,
     2),
LAST_SCORE NUMERIC(9,
     2),
ADL_IMPROVE_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_05_adl
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
FIRST_SCORE,
LAST_SCORE,
ADL_IMPROVE_FLAG
)
SELECT
r.ENCOUNTER_ID AS ENCOUNTER_ID,
r.SYS_SOID AS SYS_SOID,
r.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
MAX(r.FIRST_SCORE) AS FIRST_SCORE,
MAX(r.LAST_SCORE) AS LAST_SCORE,
CASE 
WHEN MAX(r.LAST_SCORE) > MAX(r.FIRST_SCORE) 
THEN '98175' 
ELSE '98176' 
END AS ADL_IMPROVE_FLAG
FROM tmp.tmp_rehab_qctag_inp_rpt_05a_adl_rows r
GROUP BY
r.ENCOUNTER_ID,
r.SYS_SOID,
r.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_05_key ON tmp.tmp_rehab_qctag_inp_rpt_05_adl(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_06a_sr_flat;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_06a_sr_flat
(
ENCOUNTER_ID NUMERIC(19,
     0),
SCALE_NAME varchar(256)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_06a_sr_flat
(
ENCOUNTER_ID,
SCALE_NAME
)
SELECT DISTINCT
CAST(sr.jzlsh AS NUMERIC(19,
     0)) AS ENCOUNTER_ID,
sr.scale_name AS SCALE_NAME
FROM ods_vte.scale_report sr
WHERE
COALESCE(sr.is_deleted,
     false) = false
AND sr.jzlsh ~ '^[0-9]+$';
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_06a_key ON tmp.tmp_rehab_qctag_inp_rpt_06a_sr_flat(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_06_vte;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_06_vte
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
VTE_PROPH_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_06_vte
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
VTE_PROPH_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN sfl.SCALE_NAME = 'VTE预防策略及疗程' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VTE_PROPH_FLAG
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN tmp.tmp_rehab_qctag_inp_rpt_06a_sr_flat sfl
ON m.ENCOUNTER_ID = sfl.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_06_key ON tmp.tmp_rehab_qctag_inp_rpt_06_vte(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_99_final;
CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT TIMESTAMP,
ADMIT_AT TIMESTAMP,
ADMIT_DEPT_ID varchar(64),
ADMIT_DEPT_NO varchar(32),
ADMIT_DEPT_NAME varchar(64),
DISCHARGE_AT TIMESTAMP,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
PRIMARY_OPER_NO varchar(64),
PRIMARY_OPER_NAME varchar(128),
DISCHARGE_OUTCOME_CODE varchar(64),
DISCHARGE_OUTCOME_NO varchar(64),
DISCHARGE_OUTCOME_NAME varchar(128),
REHAB_DISCH_DEPT_FLAG varchar(8),
IV_INFUSION_TREAT_FLAG varchar(8),
VTE_PROPH_STD_FLAG varchar(8),
VTE_OCCUR_FLAG varchar(8),
STROKE_DX_FLAG varchar(8),
ERH_STROKE_REHAB_FLAG varchar(8),
STROKE_SHOULDER_PREV_FLAG varchar(8),
STROKE_SHOULDER_PAIN_FLAG varchar(8),
TKA_HIP_JOINT_OP_FLAG varchar(8),
TKA_POSTOP_FUNC_ASSESS_FLAG varchar(8),
ERH_TKA_REHAB_FLAG varchar(8),
SCI_DX_FLAG varchar(8),
SCI_NEURO_FUNC_ASSESS_FLAG varchar(8),
ERH_SCI_REHAB_FLAG varchar(8),
SCI_UTI_INFECT_FLAG varchar(8),
NEURO_BLADDER_DX_FLAG varchar(8),
INTERMITTENT_CATH_IMPL_FLAG varchar(8),
MOTOR_FUNC_ASSESS_FLAG varchar(8),
SPEECH_FUNC_ASSESS_FLAG varchar(8),
SWALLOW_FUNC_ASSESS_FLAG varchar(8),
ADL_IMPROVE_FLAG varchar(8),
CURRENT_STATUS varchar(64),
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
INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_99_final
(
ENCOUNTER_ID,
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
ADMIT_AT,
ADMIT_DEPT_ID,
ADMIT_DEPT_NO,
ADMIT_DEPT_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
PRIMARY_OPER_NO,
PRIMARY_OPER_NAME,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NO,
DISCHARGE_OUTCOME_NAME,
REHAB_DISCH_DEPT_FLAG,
IV_INFUSION_TREAT_FLAG,
VTE_PROPH_STD_FLAG,
VTE_OCCUR_FLAG,
STROKE_DX_FLAG,
ERH_STROKE_REHAB_FLAG,
STROKE_SHOULDER_PREV_FLAG,
STROKE_SHOULDER_PAIN_FLAG,
TKA_HIP_JOINT_OP_FLAG,
TKA_POSTOP_FUNC_ASSESS_FLAG,
ERH_TKA_REHAB_FLAG,
SCI_DX_FLAG,
SCI_NEURO_FUNC_ASSESS_FLAG,
ERH_SCI_REHAB_FLAG,
SCI_UTI_INFECT_FLAG,
NEURO_BLADDER_DX_FLAG,
INTERMITTENT_CATH_IMPL_FLAG,
MOTOR_FUNC_ASSESS_FLAG,
SPEECH_FUNC_ASSESS_FLAG,
SWALLOW_FUNC_ASSESS_FLAG,
ADL_IMPROVE_FLAG,
CURRENT_STATUS,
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
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
b.RECORD_AT AS RECORD_AT,
b.ADMIT_AT AS ADMIT_AT,
b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
b.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
b.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
b.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
b.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
b.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
'0' AS PRIMARY_OPER_NO,
'0' AS PRIMARY_OPER_NAME,
b.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE,
b.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO,
b.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME,
CASE 
WHEN b.DISCH_DEPT_NAME LIKE '%康复医学科%' 
THEN '98175' 
ELSE '98176' 
END AS REHAB_DISCH_DEPT_FLAG,
COALESCE(o.IV_INFUSION_FLAG,
     '98176') AS IV_INFUSION_TREAT_FLAG,
COALESCE(vs.VTE_PROPH_FLAG,
     '98176') AS VTE_PROPH_STD_FLAG,
COALESCE(dx.VTE_DX_FLAG,
     '98176') AS VTE_OCCUR_FLAG,
CASE 
WHEN COALESCE(dx.STROKE_DX_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS STROKE_DX_FLAG,
CASE 
WHEN COALESCE(dx.STROKE_DX_FLAG,
     '98176') = '98175'
AND COALESCE(o.REHAB_TREAT_ORDER_FLAG,
     '98176') = '98175'
AND b.DEPT_ORG_NAME IS NOT NULL
AND b.DEPT_ORG_NAME NOT LIKE '%康复医学科%'
THEN '98175' 
ELSE '98176' 
END AS ERH_STROKE_REHAB_FLAG,
CASE 
WHEN COALESCE(dx.SHOULDER_PREV_DX_FLAG,
     '98176') = '98175'
AND COALESCE(o.SHOULDER_PREV_ORDER_FLAG,
     '98176') = '98175'
AND b.DISCH_DEPT_NAME LIKE '%康复医学科%'
THEN '98175' 
ELSE '98176' 
END AS STROKE_SHOULDER_PREV_FLAG,
CASE 
WHEN COALESCE(dx.SHOULDER_PAIN_FLAG,
     '98176') = '98175'
AND COALESCE(dx.STROKE_DX_FLAG,
     '98176') = '98175'
AND b.DISCH_DEPT_NAME LIKE '%康复医学科%'
THEN '98175' 
ELSE '98176' 
END AS STROKE_SHOULDER_PAIN_FLAG,
CASE 
WHEN COALESCE(dx.TKA_OP_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS TKA_HIP_JOINT_OP_FLAG,
CASE 
WHEN COALESCE(e.TKA_FUNC_ASSESS_FLAG,
     '98176') = '98175' 
AND b.DISCH_DEPT_NAME LIKE '%康复医学科%' 
THEN '98175' 
ELSE '98176' 
END AS TKA_POSTOP_FUNC_ASSESS_FLAG,
CASE 
WHEN COALESCE(dx.TKA_OP_FLAG,
     '98176') = '98175'
AND COALESCE(o.REHAB_TREAT_ORDER_FLAG,
     '98176') = '98175'
AND b.DEPT_ORG_NAME IS NOT NULL
AND b.DEPT_ORG_NAME NOT LIKE '%康复医学科%'
THEN '98175' 
ELSE '98176' 
END AS ERH_TKA_REHAB_FLAG,
CASE 
WHEN COALESCE(dx.SCI_DX_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS SCI_DX_FLAG,
CASE 
WHEN COALESCE(e.NEURO_ASSESS_FLAG,
     '98176') = '98175' 
AND b.DISCH_DEPT_NAME LIKE '%康复医学科%' 
THEN '98175' 
ELSE '98176' 
END AS SCI_NEURO_FUNC_ASSESS_FLAG,
CASE 
WHEN COALESCE(dx.SCI_DX_FLAG,
     '98176') = '98175'
AND COALESCE(o.REHAB_TREAT_ORDER_FLAG,
     '98176') = '98175'
AND b.DEPT_ORG_NAME IS NOT NULL
AND b.DEPT_ORG_NAME NOT LIKE '%康复医学科%'
THEN '98175' 
ELSE '98176' 
END AS ERH_SCI_REHAB_FLAG,
CASE 
WHEN COALESCE(dx.UTI_DX_FLAG,
     '98176') = '98175'
AND COALESCE(dx.SCI_DX_FLAG,
     '98176') = '98175'
AND b.DISCH_DEPT_NAME LIKE '%康复医学科%'
THEN '98175' 
ELSE '98176' 
END AS SCI_UTI_INFECT_FLAG,
CASE 
WHEN COALESCE(dx.BLADDER_DX_FLAG,
     '98176') = '98175'
AND COALESCE(dx.SCI_DX_FLAG,
     '98176') = '98175'
AND b.DISCH_DEPT_NAME LIKE '%康复医学科%'
THEN '98175' 
ELSE '98176' 
END AS NEURO_BLADDER_DX_FLAG,
CASE 
WHEN COALESCE(o.INTERMITTENT_CATH_FLAG,
     '98176') = '98175'
AND COALESCE(dx.BLADDER_DX_FLAG,
     '98176') = '98175'
AND COALESCE(dx.SCI_DX_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS INTERMITTENT_CATH_IMPL_FLAG,
CASE 
WHEN COALESCE(e.MOTOR_ASSESS_FLAG,
     '98176') = '98175' 
AND COALESCE(dx.STROKE_DX_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MOTOR_FUNC_ASSESS_FLAG,
CASE 
WHEN COALESCE(e.SPEECH_ASSESS_FLAG,
     '98176') = '98175' 
AND COALESCE(dx.STROKE_DX_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS SPEECH_FUNC_ASSESS_FLAG,
CASE 
WHEN COALESCE(e.SWALLOW_ASSESS_FLAG,
     '98176') = '98175' 
AND COALESCE(dx.STROKE_DX_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS SWALLOW_FUNC_ASSESS_FLAG,
COALESCE(adl.ADL_IMPROVE_FLAG,
     '98176') AS ADL_IMPROVE_FLAG,
'1' AS CURRENT_STATUS,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_rehab_qctag_inp_rpt_01_base b
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_02_dx dx
ON b.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND b.SYS_SOID = dx.SYS_SOID
AND b.HOSP_SCOPE_SOID = dx.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_03b_order_flag o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SYS_SOID = o.SYS_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_04_emr e
ON b.ENCOUNTER_ID = e.ENCOUNTER_ID
AND b.SYS_SOID = e.SYS_SOID
AND b.HOSP_SCOPE_SOID = e.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_05_adl adl
ON b.ENCOUNTER_ID = adl.ENCOUNTER_ID
AND b.SYS_SOID = adl.SYS_SOID
AND b.HOSP_SCOPE_SOID = adl.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_06_vte vs
ON b.ENCOUNTER_ID = vs.ENCOUNTER_ID
AND b.SYS_SOID = vs.SYS_SOID
AND b.HOSP_SCOPE_SOID = vs.HOSP_SCOPE_SOID;
DELETE 
FROM public.REHAB_QCTAG_INP_RPT t
USING tmp.tmp_rehab_qctag_inp_rpt_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;
INSERT INTO public.REHAB_QCTAG_INP_RPT
(
ENCOUNTER_ID,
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
ADMIT_AT,
ADMIT_DEPT_ID,
ADMIT_DEPT_NO,
ADMIT_DEPT_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
PRIMARY_OPER_NO,
PRIMARY_OPER_NAME,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NO,
DISCHARGE_OUTCOME_NAME,
REHAB_DISCH_DEPT_FLAG,
IV_INFUSION_TREAT_FLAG,
VTE_PROPH_STD_FLAG,
VTE_OCCUR_FLAG,
STROKE_DX_FLAG,
ERH_STROKE_REHAB_FLAG,
STROKE_SHOULDER_PREV_FLAG,
STROKE_SHOULDER_PAIN_FLAG,
TKA_HIP_JOINT_OP_FLAG,
TKA_POSTOP_FUNC_ASSESS_FLAG,
ERH_TKA_REHAB_FLAG,
SCI_DX_FLAG,
SCI_NEURO_FUNC_ASSESS_FLAG,
ERH_SCI_REHAB_FLAG,
SCI_UTI_INFECT_FLAG,
NEURO_BLADDER_DX_FLAG,
INTERMITTENT_CATH_IMPL_FLAG,
MOTOR_FUNC_ASSESS_FLAG,
SPEECH_FUNC_ASSESS_FLAG,
SWALLOW_FUNC_ASSESS_FLAG,
ADL_IMPROVE_FLAG,
CURRENT_STATUS,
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
f.ENCOUNTER_ID AS ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
f.PERSON_ID AS PERSON_ID,
f.FULL_NAME AS FULL_NAME,
f.BIRTH_DATE AS BIRTH_DATE,
f.GENDER_CODE AS GENDER_CODE,
f.GENDER_NO AS GENDER_NO,
f.GENDER_NAME AS GENDER_NAME,
f.RECORD_AT AS RECORD_AT,
f.ADMIT_AT AS ADMIT_AT,
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
f.DISCHARGE_AT AS DISCHARGE_AT,
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
f.PRIMARY_OPER_NO AS PRIMARY_OPER_NO,
f.PRIMARY_OPER_NAME AS PRIMARY_OPER_NAME,
f.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE,
f.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO,
f.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME,
f.REHAB_DISCH_DEPT_FLAG AS REHAB_DISCH_DEPT_FLAG,
f.IV_INFUSION_TREAT_FLAG AS IV_INFUSION_TREAT_FLAG,
f.VTE_PROPH_STD_FLAG AS VTE_PROPH_STD_FLAG,
f.VTE_OCCUR_FLAG AS VTE_OCCUR_FLAG,
f.STROKE_DX_FLAG AS STROKE_DX_FLAG,
f.ERH_STROKE_REHAB_FLAG AS ERH_STROKE_REHAB_FLAG,
f.STROKE_SHOULDER_PREV_FLAG AS STROKE_SHOULDER_PREV_FLAG,
f.STROKE_SHOULDER_PAIN_FLAG AS STROKE_SHOULDER_PAIN_FLAG,
f.TKA_HIP_JOINT_OP_FLAG AS TKA_HIP_JOINT_OP_FLAG,
f.TKA_POSTOP_FUNC_ASSESS_FLAG AS TKA_POSTOP_FUNC_ASSESS_FLAG,
f.ERH_TKA_REHAB_FLAG AS ERH_TKA_REHAB_FLAG,
f.SCI_DX_FLAG AS SCI_DX_FLAG,
f.SCI_NEURO_FUNC_ASSESS_FLAG AS SCI_NEURO_FUNC_ASSESS_FLAG,
f.ERH_SCI_REHAB_FLAG AS ERH_SCI_REHAB_FLAG,
f.SCI_UTI_INFECT_FLAG AS SCI_UTI_INFECT_FLAG,
f.NEURO_BLADDER_DX_FLAG AS NEURO_BLADDER_DX_FLAG,
f.INTERMITTENT_CATH_IMPL_FLAG AS INTERMITTENT_CATH_IMPL_FLAG,
f.MOTOR_FUNC_ASSESS_FLAG AS MOTOR_FUNC_ASSESS_FLAG,
f.SPEECH_FUNC_ASSESS_FLAG AS SPEECH_FUNC_ASSESS_FLAG,
f.SWALLOW_FUNC_ASSESS_FLAG AS SWALLOW_FUNC_ASSESS_FLAG,
f.ADL_IMPROVE_FLAG AS ADL_IMPROVE_FLAG,
f.CURRENT_STATUS AS CURRENT_STATUS,
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
f.HOSPITAL_SOID AS HOSPITAL_SOID,
f.SYS_SOID AS SYS_SOID,
f.IS_DEL AS IS_DEL,
f.CREATED_AT AS CREATED_AT,
f.MODIFIED_AT AS MODIFIED_AT,
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
f.IS_SYNC AS IS_SYNC,
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_rehab_qctag_inp_rpt_99_final f;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_99_final;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_06_vte;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_06a_sr_flat;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_05_adl;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_05a_adl_rows;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_04_emr;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_03b_order_flag;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_03_order;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_02_dx;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01_base;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01b_attending;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01a_primary_dx;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_00_sr_enc;
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_main;
```

