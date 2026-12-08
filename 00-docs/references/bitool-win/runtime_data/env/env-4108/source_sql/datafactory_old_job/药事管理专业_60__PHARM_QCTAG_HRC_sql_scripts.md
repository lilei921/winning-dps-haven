# 作业: 药事管理专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job536361036734464 - PHARM_QCTAG_HRC_60)

目标表：PUBLIC.PHARM_QCTAG_HRC


```sql
-- ============================================================
-- PHARM_QCTAG_HRC 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_HRC（主键: REPORT_DETAIL_ID,
     STAT_DATE_AT,
     HOSP_SCOPE_SOID,
     SYS_SOID）
-- 源库: HDW source schema（ods_ys 药事系统 / ods_win60 HIS）；目标库: public
-- 结构: ① 第一步 = main 主临时表，直接捕获全部业务表增量（
UNION 分段，段内 
OR）
--       ② _02_* 明细拆分表：一对多来源按主键收敛成一行（DISTINCT ON + 窗口聚合，flag 任一满足）
--       ③ _01_base 从 main 驱动做 1:1 关联（不做 MAX 压明细）
--       ④ _99_final 组装目标全字段
-- 口径: 桌面《01 质量指标核查协作.xlsx》→「药事管理」sheet 第 11 列 ODS_SQL
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_main;
CREATE TABLE tmp.tmp_pharm_qctag_hrc_main
(
KEY_ID numeric(19,
     0),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_hrc_main
(
KEY_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
e.employee_id AS KEY_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.employee_info e
LEFT JOIN public.basedata_organization org
ON CAST(e.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
e.is_del = 0
AND e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
e.employee_id AS KEY_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.employee_info e
INNER JOIN ods_win60.organization_x_employee xemp
ON xemp.employee_id = e.employee_id
AND xemp.hospital_soid = e.hospital_soid
AND xemp.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(e.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
e.is_del = 0
AND xemp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_hrc_main_key ON tmp.tmp_pharm_qctag_hrc_main(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_02_org;
CREATE TABLE tmp.tmp_pharm_qctag_hrc_02_org
(
KEY_ID numeric(19,
     0),
ORG_ID numeric(19,
     0),
ORG_NAME varchar(128),
ORG_TYPE_CODE varchar(64)
);
INSERT INTO tmp.tmp_pharm_qctag_hrc_02_org
(
KEY_ID,
ORG_ID,
ORG_NAME,
ORG_TYPE_CODE
)
SELECT DISTINCT ON (m.KEY_ID)
m.KEY_ID AS KEY_ID,
o.org_id AS ORG_ID,
o.org_name AS ORG_NAME,
CAST(o.org_type_code AS VARCHAR) AS ORG_TYPE_CODE
FROM tmp.tmp_pharm_qctag_hrc_main m
INNER JOIN ods_win60.organization_x_employee xemp
ON xemp.employee_id = m.KEY_ID
AND xemp.is_del = 0
INNER JOIN ods_win60.organization o
ON o.org_id = xemp.org_id
AND o.is_del = 0
ORDER BY
m.KEY_ID,
o.org_id
;
CREATE INDEX idx_tmp_pharm_qctag_hrc_02_org_key ON tmp.tmp_pharm_qctag_hrc_02_org(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_hrc_01_base
(
EMPLOYEE_ID numeric(19,
     0),
EMPLOYEE_NO varchar(64),
EMPLOYEE_NAME varchar(128),
EMPLOYMENT_TYPE_CODE varchar(64),
EMPLOYEE_STATUS varchar(64),
EMPLOYMENT_STATUS varchar(64),
GENDER_CODE varchar(64),
BIRTH_DATE date,
ORG_ID numeric(19,
     0),
ORG_NAME varchar(128),
ORG_TYPE_CODE varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_hrc_01_base
(
EMPLOYEE_ID,
EMPLOYEE_NO,
EMPLOYEE_NAME,
EMPLOYMENT_TYPE_CODE,
EMPLOYEE_STATUS,
EMPLOYMENT_STATUS,
GENDER_CODE,
BIRTH_DATE,
ORG_ID,
ORG_NAME,
ORG_TYPE_CODE,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
e.employee_id AS EMPLOYEE_ID,
e.employee_no AS EMPLOYEE_NO,
e.employee_name AS EMPLOYEE_NAME,
CAST(e.employment_type_code AS VARCHAR) AS EMPLOYMENT_TYPE_CODE,
CAST(e.employee_status AS VARCHAR) AS EMPLOYEE_STATUS,
CAST(e.employment_status AS VARCHAR) AS EMPLOYMENT_STATUS,
CAST(e.gender_code AS VARCHAR) AS GENDER_CODE,
e.birth_date AS BIRTH_DATE,
o.ORG_ID AS ORG_ID,
o.ORG_NAME AS ORG_NAME,
o.ORG_TYPE_CODE AS ORG_TYPE_CODE,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
e.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_hrc_main m
INNER JOIN ods_win60.employee_info e
ON e.employee_id = m.KEY_ID
AND e.is_del = 0
LEFT JOIN tmp.tmp_pharm_qctag_hrc_02_org o
ON o.KEY_ID = m.KEY_ID
;
CREATE INDEX idx_tmp_pharm_qctag_hrc_01_base_key ON tmp.tmp_pharm_qctag_hrc_01_base(EMPLOYEE_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_hrc_99_final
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
REG_DOC_FLAG varchar(8),
PHARM_FLAG varchar(8),
CLI_PHARM_FLAG varchar(8),
ON_DUTY_FLAG varchar(8),
PRI_PRAC_FLAG varchar(8),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_hrc_99_final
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
REG_DOC_FLAG,
PHARM_FLAG,
CLI_PHARM_FLAG,
ON_DUTY_FLAG,
PRI_PRAC_FLAG,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT
)
SELECT
CAST(b.EMPLOYEE_ID AS VARCHAR) AS REPORT_DETAIL_ID,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS STAT_DATE_AT,
'1' AS STAT_TYPE_NO,
'人员配置' AS STAT_TYPE_NAME,
'HR' AS STAT_SOURCE_NO,
'人力资源' AS STAT_SOURCE_NAME,
CAST(CURRENT_DATE - 1 AS timestamp) AS STAT_DAT_VER,
CAST(b.ORG_ID AS VARCHAR) AS DEPT_ID,
CAST(b.ORG_ID AS VARCHAR) AS DEPT_NO,
b.ORG_NAME AS DEPT_NAME,
CAST(b.EMPLOYEE_ID AS VARCHAR) AS EMPLOYEE_ID,
b.EMPLOYEE_NO AS EMPLOYEE_NO,
b.EMPLOYEE_NAME AS EMPLOYEE_NAME,
b.EMPLOYMENT_TYPE_CODE AS EMPL_TYPE_CODE,
b.EMPLOYMENT_TYPE_CODE AS EMPL_TYPE_NO,
COALESCE(et_vs.value_desc,
     b.EMPLOYMENT_TYPE_CODE) AS EMPL_TYPE_NAME,
CASE 
WHEN b.EMPLOYMENT_TYPE_CODE IN ('253530',
     '253531',
     '253532',
     '253533',
     '253534',
     '253545',
     '399786181') 
THEN '98175' 
ELSE '98176' 
END AS REG_DOC_FLAG,
CASE 
WHEN b.EMPLOYMENT_TYPE_CODE = '399695524' 
THEN '98175' 
ELSE '98176' 
END AS PHARM_FLAG,
CASE 
WHEN b.EMPLOYMENT_TYPE_CODE = '399695524' 
AND b.ORG_TYPE_CODE = '230267' 
THEN '98175' 
ELSE '98176' 
END AS CLI_PHARM_FLAG,
CASE 
WHEN b.EMPLOYEE_STATUS = '98360' 
AND b.EMPLOYMENT_STATUS = '152437' 
THEN '98175' 
ELSE '98176' 
END AS ON_DUTY_FLAG,
'98175' AS PRI_PRAC_FLAG,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_hrc_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.EMPLOYMENT_TYPE_CODE AS VARCHAR) = et_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_hrc_99_final_key ON tmp.tmp_pharm_qctag_hrc_99_final(REPORT_DETAIL_ID,
     STAT_DATE_AT,
     HOSP_SCOPE_SOID,
     SYS_SOID);
-- 日快照表：先清除上一自然日快照，再整体写入，保证重复执行幂等
DELETE 
FROM public.PHARM_QCTAG_HRC t
WHERE
t.STAT_DATE_AT = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
;
DELETE 
FROM public.PHARM_QCTAG_HRC t
USING tmp.tmp_pharm_qctag_hrc_99_final f
WHERE
t.REPORT_DETAIL_ID = f.REPORT_DETAIL_ID
AND t.STAT_DATE_AT = f.STAT_DATE_AT
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_HRC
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
REG_DOC_FLAG,
PHARM_FLAG,
CLI_PHARM_FLAG,
ON_DUTY_FLAG,
PRI_PRAC_FLAG,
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
f.REG_DOC_FLAG,
f.PHARM_FLAG,
f.CLI_PHARM_FLAG,
f.ON_DUTY_FLAG,
f.PRI_PRAC_FLAG,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
clock_timestamp() AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_pharm_qctag_hrc_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_02_org;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_hrc_main;
```

