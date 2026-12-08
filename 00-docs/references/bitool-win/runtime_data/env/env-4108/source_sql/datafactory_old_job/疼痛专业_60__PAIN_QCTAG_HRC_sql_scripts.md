# 作业: 疼痛专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500792070022621189 - PAIN_QCTAG_HRC_60)

目标表：PUBLIC.PAIN_QCTAG_HRC


```sql
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_main;
CREATE TABLE tmp.tmp_pain_qctag_hrc_main (
report_detail_id varchar(64) NOT NULL,
stat_date_at varchar(8) NOT NULL,
stat_type_no varchar(64),
stat_type_name varchar(64),
stat_source_no varchar(64),
stat_source_name varchar(64),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
employee_id varchar(64),
employee_no varchar(64),
employee_name varchar(128),
is_pain_doctor varchar(8),
is_pain_nurse varchar(8),
on_duty_flag varchar(8),
full_time_flag varchar(8),
pain_dept_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64) NOT NULL,
hospital_soid varchar(64),
sys_soid varchar(64) NOT NULL,
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid)
) DISTRIBUTED BY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
INSERT INTO tmp.tmp_pain_qctag_hrc_main
(
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
is_pain_doctor,
is_pain_nurse,
on_duty_flag,
full_time_flag,
pain_dept_flag,
hosp_scope_soid,
hospital_soid,
hospital_area_id,
hospital_area_no
)
SELECT DISTINCT ON (a.employee_id,
     a.hospital_soid,
     BTRIM(dept.org_name))
'WIN60' AS sys_soid,
0 AS is_del,
a.created_at AS created_at,
a.modified_at AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(a.lake_modified_at AS VARCHAR) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR) AS local_table_created_at,
MD5(a.employee_id::VARCHAR || '|' || dept.org_id::VARCHAR || '|' || a.hospital_soid::VARCHAR) AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
'01' AS stat_type_no,
'日报' AS stat_type_name,
'01' AS stat_source_no,
'业务定期汇总' AS stat_source_name,
CURRENT_TIMESTAMP AS stat_dat_ver,
CAST(dept.org_id AS VARCHAR) AS dept_id,
LEFT(dept.org_no,
     32) AS dept_no,
LEFT(dept.org_name,
     64) AS dept_name,
CAST(a.employee_id AS VARCHAR) AS employee_id,
a.employee_no AS employee_no,
LEFT(a.employee_name,
     128) AS employee_name,
CASE 
WHEN a.EMPLOYMENT_TYPE_CODE IN ('253530',
    '253531') 
THEN '98175' 
ELSE '98176' 
END AS is_pain_doctor,
CASE 
WHEN a.EMPLOYMENT_TYPE_CODE IN ('253535') 
THEN '98175' 
ELSE '98176' 
END AS is_pain_nurse,
CASE 
WHEN a.employee_status = '98360' 
THEN '98175' 
ELSE '98176' 
END AS on_duty_flag,
'98175' AS full_time_flag,
     -- 指标口径默认：队列已限定在岗执业医师/护士视为全职，源表无独立全职字段
CASE 
WHEN dept.org_name LIKE '%疼痛科%' 
THEN '98175' 
ELSE '98176' 
END AS pain_dept_flag,
COALESCE(CAST(org.id AS VARCHAR),
     CAST(a.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
CAST(org.id AS VARCHAR) AS hospital_soid,
NULL::VARCHAR AS hospital_area_id,
NULL::VARCHAR AS hospital_area_no
FROM ods_win60.employee_info a
INNER JOIN ods_win60.organization_x_employee oxe
ON oxe.employee_id   = a.employee_id
AND oxe.hospital_soid = a.hospital_soid
INNER JOIN ods_win60.organization dept
ON dept.org_id        = oxe.org_id
AND dept.hospital_soid = a.hospital_soid
LEFT JOIN public.basedata_organization org ON CAST(a.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE a.is_del=0
and a.employee_status = '98360'
and dept.org_name like '%疼痛科%'
and a.EMPLOYMENT_TYPE_CODE IN ('253530',
    '253531',
    '253535')
AND oxe.is_del = 0
AND dept.is_del = 0
AND dept.org_type_code IN ('230267',
     '152638')
AND dept.org_status    = '98360'
ORDER BY a.employee_id,
     a.hospital_soid,
     BTRIM(dept.org_name),
     dept.org_id,
oxe.organization_x_employee_id;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_pain_qctag_hrc_99_final (
report_detail_id varchar(64) NOT NULL,
stat_date_at varchar(8) NOT NULL,
stat_type_no varchar(64),
stat_type_name varchar(64),
stat_source_no varchar(64),
stat_source_name varchar(64),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
employee_id varchar(64),
employee_no varchar(64),
employee_name varchar(128),
is_pain_doctor varchar(8),
is_pain_nurse varchar(8),
on_duty_flag varchar(8),
full_time_flag varchar(8),
pain_dept_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64) NOT NULL,
hospital_soid varchar(64),
sys_soid varchar(64) NOT NULL,
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid)
) DISTRIBUTED BY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
INSERT INTO tmp.tmp_pain_qctag_hrc_99_final
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
is_pain_doctor,
is_pain_nurse,
on_duty_flag,
full_time_flag,
pain_dept_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
m.report_detail_id AS REPORT_DETAIL_ID,
     -- 报告明细标识
m.stat_date_at AS STAT_DATE_AT,
     -- 报告统计日期
m.stat_type_no AS STAT_TYPE_NO,
     -- 统计报告类型编码
m.stat_type_name AS STAT_TYPE_NAME,
     -- 统计报告类型名称
m.stat_source_no AS STAT_SOURCE_NO,
     -- 统计数据来源编码
m.stat_source_name AS STAT_SOURCE_NAME,
     -- 统计数据来源名称
m.stat_dat_ver AS STAT_DAT_VER,
     -- 报告刷新时间戳
m.dept_id AS DEPT_ID,
     -- 科室标识
m.dept_no AS DEPT_NO,
     -- 科室编码
m.dept_name AS DEPT_NAME,
     -- 科室名称
m.employee_id AS EMPLOYEE_ID,
     -- 员工标识
m.employee_no AS EMPLOYEE_NO,
     -- 员工编码
m.employee_name AS EMPLOYEE_NAME,
     -- 员工名称
m.is_pain_doctor AS IS_PAIN_DOCTOR,
     -- 疼痛科医师标志
m.is_pain_nurse AS IS_PAIN_NURSE,
     -- 疼痛科护士标志
m.on_duty_flag AS ON_DUTY_FLAG,
     -- 在岗标志
m.full_time_flag AS FULL_TIME_FLAG,
     -- 全职标志
m.pain_dept_flag AS PAIN_DEPT_FLAG,
     -- 疼痛科科室标志
m.hospital_area_id AS HOSPITAL_AREA_ID,
     -- 院区标识
m.hospital_area_no AS HOSPITAL_AREA_NO,
     -- 院区编码
m.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
m.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID
m.sys_soid AS SYS_SOID,
     -- 系统SOID
m.is_del AS IS_DEL,
     -- 逻辑删除
m.created_at AS CREATED_AT,
     -- 创建日期时间
m.modified_at AS MODIFIED_AT,
     -- 最后修改日期时间
m.sys_data_source AS SYS_DATA_SOURCE,
     -- sys_data_source
m.is_sync AS IS_SYNC,
     -- is_sync
CASE 
WHEN old.report_detail_id IS NOT NULL 
THEN old.local_created_at 
ELSE m.local_created_at 
END AS LOCAL_CREATED_AT,
     -- local_created_at
m.local_modified_at AS LOCAL_MODIFIED_AT,
     -- local_modified_at
m.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
     -- source_table_created_at
m.local_table_created_at AS LOCAL_TABLE_CREATED_AT -- local_table_created_at
FROM tmp.tmp_pain_qctag_hrc_main m
LEFT JOIN public.PAIN_QCTAG_HRC old ON old.report_detail_id = m.report_detail_id 
AND old.stat_date_at = m.stat_date_at 
AND old.hosp_scope_soid = m.hosp_scope_soid 
AND old.sys_soid = m.sys_soid;
DELETE 
FROM public.PAIN_QCTAG_HRC t
USING tmp.tmp_pain_qctag_hrc_99_final f
WHERE t.report_detail_id = f.report_detail_id 
AND t.stat_date_at = f.stat_date_at 
AND t.hosp_scope_soid = f.hosp_scope_soid 
AND t.sys_soid = f.sys_soid;
INSERT INTO public.PAIN_QCTAG_HRC
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
is_pain_doctor,
is_pain_nurse,
on_duty_flag,
full_time_flag,
pain_dept_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.report_detail_id,
     -- 报告明细标识
f.stat_date_at,
     -- 报告统计日期
f.stat_type_no,
     -- 统计报告类型编码
f.stat_type_name,
     -- 统计报告类型名称
f.stat_source_no,
     -- 统计数据来源编码
f.stat_source_name,
     -- 统计数据来源名称
f.stat_dat_ver,
     -- 报告刷新时间戳
f.dept_id,
     -- 科室标识
f.dept_no,
     -- 科室编码
f.dept_name,
     -- 科室名称
f.employee_id,
     -- 员工标识
f.employee_no,
     -- 员工编码
f.employee_name,
     -- 员工名称
f.is_pain_doctor,
     -- 疼痛科医师标志
f.is_pain_nurse,
     -- 疼痛科护士标志
f.on_duty_flag,
     -- 在岗标志
f.full_time_flag,
     -- 全职标志
f.pain_dept_flag,
     -- 疼痛科科室标志
f.hospital_area_id,
     -- 院区标识
f.hospital_area_no,
     -- 院区编码
f.hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid,
     -- 医院SOID
f.sys_soid,
     -- 系统SOID
f.is_del,
     -- 逻辑删除
f.created_at,
     -- 创建日期时间
f.modified_at,
     -- 最后修改日期时间
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_pain_qctag_hrc_99_final f;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_99_final;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_main;
```

