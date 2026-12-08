# 作业: 病案管理专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500790493769623557 - MAHP_QCTAG_HRC_60)

目标表：PUBLIC.MAHP_QCTAG_HRC


```sql
-- ============================================================
-- MAHP_QCTAG_HRC 病案管理专业 HDW 抽取脚本
-- 目标表: public.MAHP_QCTAG_HRC（病案管理_人员配置统计）
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60）
-- 目标库: public
-- 规则: _HRC 按快照重建且 STAT_DATE_AT 取 CURRENT_DATE - 1；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_病案管理ODS_SQL补全.xlsx 病案管理!U6、U8、U9、U11、U12、U14（ODS_SQL 列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.mahp_qctag_hrc，现场 34 字段，主键 report_detail_id + stat_date_at + hosp_scope_soid + sys_soid
-- ============================================================
-- 指标口径实现（ODS_SQL 列逐条对应）:
-- IP_ADMIN_FLAG 住院病案管理人员标志 U6、U8 启用且名称含病案的组织关联全员，缺入职日期时按离职黑名单兜底为 DATE '1900-01-01'
-- OP_ADMIN_FLAG 门诊病案管理人员标志 U9、U11 同上，缺入职日期时仅在职白名单 152437、399575142、399575143、399575144 兜底
-- CODER_FLAG 病案编码人员标志 U12、U14 USER_X_APP_ROLE.APP_ROLE_CODE = 399692944（ma08 病案编码录入员）且授权在快照日有效，ODS_SQL 明确不要求属病案科
-- ACTUAL_WORK_DURATION 实际工作月数 U6、U8、U9、U11 按快照日所在自然月，入离职日期与统计月取交集折算人月，入离职当天均计入，整月计 1 人月
-- ============================================================
-- SNAPSHOT_DECISION: 本表为 _HRC 快照表，按通用模板第 13 节不设 lake_modified_at 增量水位。
-- STAT_DATE_AT 统一取 TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')，最终 DELETE 先按该快照日清理本系统旧行，再整批重建。
-- ============================================================
-- SCOPE_DECISION: 行集按两段人员口径合并。
-- 第一段为启用且名称含病案的组织（ODS_SQL 已取消 ORG_TYPE_CODE 限制）关联的全员，缺入职日期时按住院离职黑名单兜底。
-- 第二段为持 ma08 病案编码角色且在快照日有效的员工，缺入职日期时按在职白名单兜底。
-- 因 ODS_SQL 明确编码人员分母不要求属病案科，非病案科室的编码人员以其所在科室单独成行，
-- 该行 IP_ADMIN_FLAG、OP_ADMIN_FLAG 输出 98176，由 CODER_FLAG 区分。
-- 目标表含科室字段，人员与科室按科室逐行展开，同一人多科室时各成一行，与目标粒度一致。
-- ============================================================
-- ORG_DECISION: 人员主表只有 hospital_soid，无独立院区字段。HOSPITAL_AREA_ID、HOSPITAL_AREA_NO 保留源机构编码文本，
-- HOSP_SCOPE_SOID 与 HOSPITAL_SOID 同源取 public.basedata_organization.id，未映射时统一回退 '1'。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_main;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_main
(
report_detail_id varchar(64),
employee_id numeric,
org_id numeric,
hospital_soid numeric,
hospital_soid_text varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_hrc_main
(
report_detail_id,
employee_id,
org_id,
hospital_soid,
hospital_soid_text
)
SELECT DISTINCT
MD5(CAST(A.employee_id AS VARCHAR) || '|' || CAST(OXE.org_id AS VARCHAR) || '|' || CAST(A.hospital_soid AS VARCHAR) || '|' || TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') || '|' || 'WIN60') AS report_detail_id,
A.employee_id AS employee_id,
OXE.org_id AS org_id,
A.hospital_soid AS hospital_soid,
CAST(A.hospital_soid AS VARCHAR) AS hospital_soid_text
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND COALESCE(OXE.is_del,
     0) = 0
AND COALESCE(OXE.lake_del_flag,
     0) = 0
AND COALESCE(DEPT.is_del,
     0) = 0
AND COALESCE(DEPT.lake_del_flag,
     0) = 0
AND DEPT.org_status = 98360
AND DEPT.org_name LIKE '%病案%'
AND (
A.personal_work_start_date IS NOT NULL
OR (
A.employee_status = 98360
AND (
A.employment_status IS NULL
OR A.employment_status NOT IN (152438,
     152439,
     399575145,
     399575146,
     399575147,
     399575148,
     399575149,
     399575150,
     399681125,
     399915412)
)
)
)
AND (
A.personal_work_start_date IS NULL
OR CAST(A.personal_work_start_date AS DATE) <= CURRENT_DATE - 1
)
AND (
A.personal_work_end_date IS NULL
OR CAST(A.personal_work_end_date AS DATE) >= CURRENT_DATE - 1
)
UNION
SELECT DISTINCT
MD5(CAST(A.employee_id AS VARCHAR) || '|' || CAST(OXE.org_id AS VARCHAR) || '|' || CAST(A.hospital_soid AS VARCHAR) || '|' || TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') || '|' || 'WIN60') AS report_detail_id,
A.employee_id AS employee_id,
OXE.org_id AS org_id,
A.hospital_soid AS hospital_soid,
CAST(A.hospital_soid AS VARCHAR) AS hospital_soid_text
FROM ods_win60.employee_info A
INNER JOIN ods_win60.user_x_app_role R
ON R.user_id = A.user_id
AND R.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(A.lake_del_flag,
     0) = 0
AND COALESCE(R.is_del,
     0) = 0
AND COALESCE(R.lake_del_flag,
     0) = 0
AND R.app_role_code = 399692944
AND (
R.activated_at IS NULL
OR R.activated_at < CURRENT_DATE
)
AND (
R.deactivated_at IS NULL
OR R.deactivated_at >= CURRENT_DATE - 1
)
AND COALESCE(OXE.is_del,
     0) = 0
AND COALESCE(OXE.lake_del_flag,
     0) = 0
AND COALESCE(DEPT.is_del,
     0) = 0
AND COALESCE(DEPT.lake_del_flag,
     0) = 0
AND DEPT.org_status = 98360
AND (
A.personal_work_start_date IS NOT NULL
OR (
A.employee_status = 98360
AND (
A.employment_status IS NULL
OR A.employment_status IN (152437,
     399575142,
     399575143,
     399575144)
)
)
)
AND (
A.personal_work_start_date IS NULL
OR CAST(A.personal_work_start_date AS DATE) <= CURRENT_DATE - 1
)
AND (
A.personal_work_end_date IS NULL
OR CAST(A.personal_work_end_date AS DATE) >= CURRENT_DATE - 1
)
;
DROP INDEX IF EXISTS tmp.idx_tmp_mahp_qctag_hrc_main_key;
CREATE INDEX idx_tmp_mahp_qctag_hrc_main_key
ON tmp.tmp_mahp_qctag_hrc_main
(
report_detail_id
);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_01_base;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_01_base
(
report_detail_id varchar(64),
stat_date_at varchar(8),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
employee_id varchar(64),
employee_no varchar(64),
employee_name varchar(128),
empl_type_code varchar(64),
empl_type_no varchar(64),
empl_type_name varchar(128),
actual_work_duration numeric(9,
    2),
dept_case_flag varchar(8),
op_ok_flag varchar(8),
active_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64)
);
-- 按 report_detail_id + 机构 聚合：employee_info / organization_x_employee / organization 任一源表同键多行时
-- 只保留一行（取值取 MAX），避免目标主键 (REPORT_DETAIL_ID,
     STAT_DATE_AT,
     HOSP_SCOPE_SOID,
     SYS_SOID) 冲突
INSERT INTO tmp.tmp_mahp_qctag_hrc_01_base
(
report_detail_id,
stat_date_at,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
empl_type_code,
empl_type_no,
empl_type_name,
actual_work_duration,
dept_case_flag,
op_ok_flag,
active_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
created_at,
modified_at,
source_table_created_at
)
SELECT
m.report_detail_id AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
MAX(GREATEST(A.lake_modified_at,
     OXE.lake_modified_at,
     DEPT.lake_modified_at)) AS stat_dat_ver,
CAST(MAX(DEPT.org_id) AS VARCHAR(64)) AS dept_id,
CAST(LEFT(MAX(DEPT.org_no),
     32) AS VARCHAR(32)) AS dept_no,
CAST(LEFT(MAX(DEPT.org_name),
     64) AS VARCHAR(64)) AS dept_name,
CAST(MAX(A.employee_id) AS VARCHAR(64)) AS employee_id,
CAST(MAX(A.employee_no) AS VARCHAR(64)) AS employee_no,
CAST(LEFT(MAX(A.employee_name),
     128) AS VARCHAR(128)) AS employee_name,
CAST(MAX(A.employment_type_code) AS VARCHAR(64)) AS empl_type_code,
CAST(MAX(emp_type_vs.value_no) AS VARCHAR(64)) AS empl_type_no,
CAST(MAX(emp_type_vs.value_desc) AS VARCHAR(128)) AS empl_type_name,
MAX(ROUND(
CAST(
(
LEAST(
COALESCE(CAST(A.personal_work_end_date AS DATE),
     CAST(CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE) + INTERVAL '1 month' AS DATE) - 1),
CAST(CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE) + INTERVAL '1 month' AS DATE) - 1
)
- GREATEST(
COALESCE(CAST(A.personal_work_start_date AS DATE),
     DATE '1900-01-01'),
CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE)
)
+ 1
) AS NUMERIC
)
/ (
CAST(CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE) + INTERVAL '1 month' AS DATE)
- CAST(DATE_TRUNC('month',
     CURRENT_DATE - 1) AS DATE)
)
,
     2)) AS actual_work_duration,
MAX(
CASE
WHEN DEPT.org_name LIKE '%病案%' 
THEN '98175'
ELSE '98176'
END) AS dept_case_flag,
MAX(
CASE
WHEN DEPT.org_name LIKE '%病案%'
AND (
A.personal_work_start_date IS NOT NULL
OR (
A.employee_status = 98360
AND (
A.employment_status IS NULL
OR A.employment_status IN (152437,
     399575142,
     399575143,
     399575144)
)
)
)
THEN '98175'
ELSE '98176'
END) AS op_ok_flag,
MAX(
CASE
WHEN COALESCE(CAST(A.personal_work_start_date AS DATE),
     DATE '1900-01-01') <= CURRENT_DATE - 1
AND (
A.personal_work_end_date IS NULL
OR CAST(A.personal_work_end_date AS DATE) >= CURRENT_DATE - 1
)
THEN '98175'
ELSE '98176'
END) AS active_flag,
MAX(m.hospital_soid_text) AS hospital_area_id,
MAX(m.hospital_soid_text) AS hospital_area_no,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hospital_soid,
'WIN60' AS sys_soid,
MAX(A.created_at) AS created_at,
MAX(A.modified_at) AS modified_at,
CAST(MAX(A.lake_modified_at) AS VARCHAR(64)) AS source_table_created_at
FROM tmp.tmp_mahp_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
ON m.employee_id = A.employee_id
AND m.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.organization_x_employee OXE
ON OXE.employee_id = A.employee_id
AND OXE.hospital_soid = A.hospital_soid
AND m.org_id = OXE.org_id
INNER JOIN ods_win60.organization DEPT
ON DEPT.org_id = OXE.org_id
AND DEPT.hospital_soid = A.hospital_soid
LEFT JOIN public.value_set emp_type_vs
ON CAST(A.employment_type_code AS VARCHAR) = emp_type_vs.value_id
LEFT JOIN public.basedata_organization org
ON m.hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(OXE.is_del,
     0) = 0
AND COALESCE(DEPT.is_del,
     0) = 0
GROUP BY
m.report_detail_id,
org.id
;
DROP INDEX IF EXISTS tmp.idx_tmp_mahp_qctag_hrc_01_base_key;
CREATE INDEX idx_tmp_mahp_qctag_hrc_01_base_key
ON tmp.tmp_mahp_qctag_hrc_01_base
(
report_detail_id
);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_02_coder;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_02_coder
(
report_detail_id varchar(64),
coder_flag varchar(8)
);
INSERT INTO tmp.tmp_mahp_qctag_hrc_02_coder
(
report_detail_id,
coder_flag
)
SELECT DISTINCT
m.report_detail_id AS report_detail_id,
'98175' AS coder_flag
FROM tmp.tmp_mahp_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
ON m.employee_id = A.employee_id
AND m.hospital_soid = A.hospital_soid
INNER JOIN ods_win60.user_x_app_role R
ON R.user_id = A.user_id
AND R.hospital_soid = A.hospital_soid
WHERE
COALESCE(A.is_del,
     0) = 0
AND COALESCE(R.is_del,
     0) = 0
AND COALESCE(R.lake_del_flag,
     0) = 0
AND R.app_role_code = 399692944
AND (
R.activated_at IS NULL
OR R.activated_at < CURRENT_DATE
)
AND (
R.deactivated_at IS NULL
OR R.deactivated_at >= CURRENT_DATE - 1
)
;
DROP INDEX IF EXISTS tmp.idx_tmp_mahp_qctag_hrc_02_coder_key;
CREATE INDEX idx_tmp_mahp_qctag_hrc_02_coder_key
ON tmp.tmp_mahp_qctag_hrc_02_coder
(
report_detail_id
);
DROP TABLE IF EXISTS tmp.tmp_mahp_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_mahp_qctag_hrc_99_final
(
report_detail_id varchar(64),
stat_date_at varchar(8),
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
empl_type_code varchar(64),
empl_type_no varchar(64),
empl_type_name varchar(128),
actual_work_duration numeric(9,
    2),
ip_admin_flag varchar(8),
op_admin_flag varchar(8),
coder_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_mahp_qctag_hrc_99_final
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
empl_type_code,
empl_type_no,
empl_type_name,
actual_work_duration,
ip_admin_flag,
op_admin_flag,
coder_flag,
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
b.report_detail_id AS report_detail_id,
b.stat_date_at AS stat_date_at,
'01' AS stat_type_no,
'日报' AS stat_type_name,
'EMPLOYEE_INFO' AS stat_source_no,
'员工基础信息' AS stat_source_name,
b.stat_dat_ver AS stat_dat_ver,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
b.employee_id AS employee_id,
b.employee_no AS employee_no,
b.employee_name AS employee_name,
b.empl_type_code AS empl_type_code,
b.empl_type_no AS empl_type_no,
b.empl_type_name AS empl_type_name,
b.actual_work_duration AS actual_work_duration,
b.dept_case_flag AS ip_admin_flag,
b.op_ok_flag AS op_admin_flag,
COALESCE(c.coder_flag,
     '98176') AS coder_flag,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
CAST(0 AS SMALLINT) AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
b.source_table_created_at AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_mahp_qctag_hrc_01_base b
LEFT JOIN tmp.tmp_mahp_qctag_hrc_02_coder c
ON b.report_detail_id = c.report_detail_id
WHERE
b.active_flag = '98175'
;
DELETE 
FROM public.MAHP_QCTAG_HRC
WHERE
STAT_DATE_AT = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
AND SYS_SOID = 'WIN60'
;
INSERT INTO public.MAHP_QCTAG_HRC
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
f.report_detail_id AS REPORT_DETAIL_ID,
     -- 统计明细ID，员工+科室+快照日+系统MD5
f.stat_date_at AS STAT_DATE_AT,
     -- 统计日期，取快照日 CURRENT_DATE - 1
f.stat_type_no AS STAT_TYPE_NO,
     -- 统计类型编号，01 为日报
f.stat_type_name AS STAT_TYPE_NAME,
     -- 统计类型名称
f.stat_source_no AS STAT_SOURCE_NO,
     -- 统计来源编号
f.stat_source_name AS STAT_SOURCE_NAME,
     -- 统计来源名称
f.stat_dat_ver AS STAT_DAT_VER,
     -- 统计数据版本时间，取参与源表 lake_modified_at 最大值
f.dept_id AS DEPT_ID,
     -- 科室ID，取组织字典 org_id
f.dept_no AS DEPT_NO,
     -- 科室编号，取组织字典 org_no
f.dept_name AS DEPT_NAME,
     -- 科室名称，取组织字典 org_name
f.employee_id AS EMPLOYEE_ID,
     -- 员工ID
f.employee_no AS EMPLOYEE_NO,
     -- 员工编号
f.employee_name AS EMPLOYEE_NAME,
     -- 员工姓名
f.empl_type_code AS EMPL_TYPE_CODE,
     -- 员工类型代码，取员工在职类别代码
f.empl_type_no AS EMPL_TYPE_NO,
     -- 员工类型编号，取公共值域 value_no
f.empl_type_name AS EMPL_TYPE_NAME,
     -- 员工类型名称，取公共值域 value_desc
f.actual_work_duration AS ACTUAL_WORK_DURATION,
     -- 实际工作时长/人月，按快照日所在自然月折算
f.ip_admin_flag AS IP_ADMIN_FLAG,
     -- 住院病案管理人员标志，98175=是，98176=否
f.op_admin_flag AS OP_ADMIN_FLAG,
     -- 门诊病案管理人员标志，98175=是，98176=否
f.coder_flag AS CODER_FLAG,
     -- 病案编码人员标志，98175=是，98176=否
f.hospital_area_id AS HOSPITAL_AREA_ID,
     -- 院区ID，人员主表无院区字段，保留源机构编码文本
f.hospital_area_no AS HOSPITAL_AREA_NO,
     -- 院区编号，保留源机构编码文本
f.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医院范围SOID，取机构字典 id 且缺失回退 1
f.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID，与医院范围SOID同源取机构字典 id
f.sys_soid AS SYS_SOID,
     -- 系统SOID
f.is_del AS IS_DEL,
     -- 删除标志
f.created_at AS CREATED_AT,
     -- 创建时间，取人员主表创建时间
f.modified_at AS MODIFIED_AT,
     -- 修改时间，取人员主表修改时间
f.sys_data_source AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.is_sync AS IS_SYNC,
     -- 同步标志
f.local_created_at AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.local_modified_at AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间，取人员主表 lake_modified_at
f.local_table_created_at AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_mahp_qctag_hrc_99_final f
;
```

