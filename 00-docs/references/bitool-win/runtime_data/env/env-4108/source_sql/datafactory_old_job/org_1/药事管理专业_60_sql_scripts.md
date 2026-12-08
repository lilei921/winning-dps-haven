# 作业: 药事管理专业_60 - SQL脚本

共 7 个子作业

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

## 子作业 2 (job502851798898829314 - PHARM_QCTAG_INP_AUD_60)

目标表：PUBLIC.PHARM_QCTAG_INP_AUD


```sql
-- ============================================================
-- PHARM_QCTAG_INP_AUD 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_AUD（主键: CLI_ORDER_ITEM_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_main;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_main
(
CLI_ORDER_ITEM_ID numeric(19,
     0),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_main
(
CLI_ORDER_ITEM_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order cli
ON cli.encounter_id = ie.encounter_id
AND cli.hospital_soid = ie.hospital_soid
AND cli.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = cli.cli_order_id
AND oi.hospital_soid = cli.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND cli.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
'1' AS HOSPITAL_AREA_ID,
'1' AS HOSPITAL_AREA_NO,
'1' AS HOSP_SCOPE_SOID,
'1' AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_ys.hos_clientdrugip dip
ON dip.name = oi.cs_name
INNER JOIN ods_ys.hos_clientprescriptionip hpi
ON hpi.adminid = dip.adminid
AND hpi.presno = dip.presno
INNER JOIN ods_ys.hos_clientadmissionip hai
ON hai.id = hpi.adminid
WHERE
COALESCE(dip.deleted,
     0) = 0
AND COALESCE(hpi.deleted,
     0) = 0
AND COALESCE(hai.deleted,
     0) = 0
AND hpi.isnew = 1
AND (
dip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR hpi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR hai.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_main_key ON tmp.tmp_pharm_qctag_inp_aud_main(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_02_item;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_02_item
(
KEY_ID numeric(19,
     0),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
PRESCRIBED_AT timestamp,
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
CS_TYPE_CODE varchar(64),
INFUSION_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
ABX_PROPHY_AT timestamp,
ORDER_STATUS varchar(64),
PHARMACIST varchar(128),
AUDIT_AT timestamp,
AUDITED_FLAG varchar(8),
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_02_item
(
KEY_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
PRESCRIBED_AT,
DOCTOR_CODE,
DOCTOR_NAME,
DEPT_CODE,
DEPT_NAME,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
CS_TYPE_CODE,
INFUSION_FLAG,
AB_LEVEL_CODE,
ABX_PROPHY_AT,
ORDER_STATUS,
PHARMACIST,
AUDIT_AT,
AUDITED_FLAG,
LAKE_MODIFIED_AT
)
SELECT DISTINCT ON (m.CLI_ORDER_ITEM_ID)
m.CLI_ORDER_ITEM_ID AS KEY_ID,
CAST(oi.cli_order_id AS VARCHAR) AS CLI_ORDER_ID,
oi.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
cli.prescribed_at AS PRESCRIBED_AT,
cli.prescribing_doctor_no AS DOCTOR_CODE,
cli.prescribing_doctor_name AS DOCTOR_NAME,
CAST(cli.prescribing_dept_id AS VARCHAR) AS DEPT_CODE,
dept.org_name AS DEPT_NAME,
oi.cs_id AS DRUG_CODE,
oi.cs_no AS DRUG_NO,
oi.cs_name AS DRUG_NAME,
CAST(oi.cs_type_code AS VARCHAR) AS CS_TYPE_CODE,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)' 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) = 1
THEN '98175' 
ELSE '98176' 
END AS INFUSION_FLAG,
CAST(oi.antibactrl_level_code AS VARCHAR) AS AB_LEVEL_CODE,
oi.prevent_at AS ABX_PROPHY_AT,
CAST(cli.cli_order_status AS VARCHAR) AS ORDER_STATUS,
COALESCE(NULLIF(hpi.onlinepharmacistname,
     ''),
     hpi.pharname) AS PHARMACIST,
hpi.date AS AUDIT_AT,
CASE 
WHEN MAX(
CASE 
WHEN hai.id IS NOT NULL 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) = 1
THEN '98175' 
ELSE '98176' 
END AS AUDITED_FLAG,
GREATEST(oi.lake_modified_at,
     cli.lake_modified_at) AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_aud_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_item_id = m.CLI_ORDER_ITEM_ID
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
AND ie.is_del = 0
LEFT JOIN ods_win60.organization dept
ON dept.org_id = cli.prescribing_dept_id
AND dept.hospital_soid = oi.hospital_soid
AND dept.is_del = 0
LEFT JOIN ods_ys.hos_clientdrugip dip
ON dip.name = oi.cs_name
LEFT JOIN ods_ys.hos_clientprescriptionip hpi
ON hpi.adminid = dip.adminid
AND hpi.presno = dip.presno
LEFT JOIN ods_ys.hos_clientadmissionip hai
ON hai.id = hpi.adminid
AND hai.inhosno = ie.imrn
WHERE
oi.goods_id IS NOT NULL
AND COALESCE(dip.deleted,
     0) = 0
AND COALESCE(hpi.deleted,
     0) = 0
AND COALESCE(hai.deleted,
     0) = 0
AND hpi.isnew = 1
ORDER BY
m.CLI_ORDER_ITEM_ID,
hpi.date DESC NULLS LAST
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_02_item_key ON tmp.tmp_pharm_qctag_inp_aud_02_item(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_01_base
(
CLI_ORDER_ITEM_ID numeric(19,
     0),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
PRESCRIBED_AT timestamp,
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
CS_TYPE_CODE varchar(64),
INFUSION_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
ABX_PROPHY_AT timestamp,
ORDER_STATUS varchar(64),
PHARMACIST varchar(128),
AUDIT_AT timestamp,
AUDITED_FLAG varchar(8),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_01_base
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
PRESCRIBED_AT,
DOCTOR_CODE,
DOCTOR_NAME,
DEPT_CODE,
DEPT_NAME,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
CS_TYPE_CODE,
INFUSION_FLAG,
AB_LEVEL_CODE,
ABX_PROPHY_AT,
ORDER_STATUS,
PHARMACIST,
AUDIT_AT,
AUDITED_FLAG,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
v.CLI_ORDER_ID AS CLI_ORDER_ID,
v.ENCOUNTER_ID AS ENCOUNTER_ID,
v.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
v.PERSON_ID AS PERSON_ID,
v.FULL_NAME AS FULL_NAME,
v.BIRTH_DATE AS BIRTH_DATE,
v.GENDER_CODE AS GENDER_CODE,
v.PRESCRIBED_AT AS PRESCRIBED_AT,
v.DOCTOR_CODE AS DOCTOR_CODE,
v.DOCTOR_NAME AS DOCTOR_NAME,
v.DEPT_CODE AS DEPT_CODE,
v.DEPT_NAME AS DEPT_NAME,
v.DRUG_CODE AS DRUG_CODE,
v.DRUG_NO AS DRUG_NO,
v.DRUG_NAME AS DRUG_NAME,
v.CS_TYPE_CODE AS CS_TYPE_CODE,
v.INFUSION_FLAG AS INFUSION_FLAG,
v.AB_LEVEL_CODE AS AB_LEVEL_CODE,
v.ABX_PROPHY_AT AS ABX_PROPHY_AT,
v.ORDER_STATUS AS ORDER_STATUS,
v.PHARMACIST AS PHARMACIST,
v.AUDIT_AT AS AUDIT_AT,
v.AUDITED_FLAG AS AUDITED_FLAG,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
v.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_aud_main m
INNER JOIN tmp.tmp_pharm_qctag_inp_aud_02_item v
ON v.KEY_ID = m.CLI_ORDER_ITEM_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_01_base_key ON tmp.tmp_pharm_qctag_inp_aud_01_base(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_99_final
(
CLI_ORDER_ITEM_ID varchar(64),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
PRESCRIBED_AT timestamp,
RECIPE_DOC_BY varchar(64),
RECIPE_DOC_BY_NO varchar(64),
RECIPE_DOC_BY_NAME varchar(128),
RECIPE_DEPT_ID varchar(64),
RECIPE_DEPT_NO varchar(32),
RECIPE_DEPT_NAME varchar(64),
AUDIT_BY varchar(64),
AUDIT_BY_NO varchar(64),
AUDIT_BY_NAME varchar(128),
AUDIT_AT timestamp,
STAT_DATE timestamp,
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
MEDICINE_ID varchar(64),
MEDICINE_PRIMARY_NO varchar(64),
MEDICINE_NAME varchar(128),
PRE_CHARGE_AUDIT_FLAG varchar(8),
ABX_PROPHY_FLAG varchar(8),
ABX_PROPHY_HOURS numeric(9,
    2),
INFUSION_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_99_final
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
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
PRESCRIBED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
AUDIT_BY,
AUDIT_BY_NO,
AUDIT_BY_NAME,
AUDIT_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
PRE_CHARGE_AUDIT_FLAG,
ABX_PROPHY_FLAG,
ABX_PROPHY_HOURS,
INFUSION_FLAG,
CURRENT_STATUS,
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
CAST(b.CLI_ORDER_ITEM_ID AS VARCHAR) AS CLI_ORDER_ITEM_ID,
b.CLI_ORDER_ID AS CLI_ORDER_ID,
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
gd_vs.value_no AS GENDER_NO,
gd_vs.value_desc AS GENDER_NAME,
b.PRESCRIBED_AT AS PRESCRIBED_AT,
b.DOCTOR_CODE AS RECIPE_DOC_BY,
b.DOCTOR_CODE AS RECIPE_DOC_BY_NO,
b.DOCTOR_NAME AS RECIPE_DOC_BY_NAME,
b.DEPT_CODE AS RECIPE_DEPT_ID,
b.DEPT_CODE AS RECIPE_DEPT_NO,
b.DEPT_NAME AS RECIPE_DEPT_NAME,
b.PHARMACIST AS AUDIT_BY,
b.PHARMACIST AS AUDIT_BY_NO,
b.PHARMACIST AS AUDIT_BY_NAME,
b.AUDIT_AT AS AUDIT_AT,
b.PRESCRIBED_AT AS STAT_DATE,
b.CS_TYPE_CODE AS MED_TYPE_CODE,
b.CS_TYPE_CODE AS MED_TYPE_NO,
COALESCE(mt_vs.value_desc,
     b.CS_TYPE_CODE) AS MED_TYPE_NAME,
b.DRUG_CODE AS MEDICINE_ID,
b.DRUG_NO AS MEDICINE_PRIMARY_NO,
b.DRUG_NAME AS MEDICINE_NAME,
b.AUDITED_FLAG AS PRE_CHARGE_AUDIT_FLAG,
CASE 
WHEN b.ABX_PROPHY_AT IS NOT NULL 
AND COALESCE(b.AB_LEVEL_CODE,
     '') <> '263885' 
THEN '98175' 
ELSE '98176' 
END AS ABX_PROPHY_FLAG,
CASE 
WHEN b.ABX_PROPHY_AT IS NOT NULL 
AND b.PRESCRIBED_AT IS NOT NULL 
THEN ROUND((EXTRACT(EPOCH 
FROM (b.PRESCRIBED_AT - b.ABX_PROPHY_AT)) / 3600.0)::numeric,
     2) 
ELSE CAST(0 AS numeric(9,
     2)) 
END AS ABX_PROPHY_HOURS,
b.INFUSION_FLAG AS INFUSION_FLAG,
b.ORDER_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_aud_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set mt_vs
ON CAST(b.CS_TYPE_CODE AS VARCHAR) = mt_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_99_final_key ON tmp.tmp_pharm_qctag_inp_aud_99_final(CLI_ORDER_ITEM_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_INP_AUD t
USING tmp.tmp_pharm_qctag_inp_aud_99_final f
WHERE
t.CLI_ORDER_ITEM_ID = f.CLI_ORDER_ITEM_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_INP_AUD
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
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
PRESCRIBED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
AUDIT_BY,
AUDIT_BY_NO,
AUDIT_BY_NAME,
AUDIT_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
PRE_CHARGE_AUDIT_FLAG,
ABX_PROPHY_FLAG,
ABX_PROPHY_HOURS,
INFUSION_FLAG,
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
f.CLI_ORDER_ITEM_ID,
f.CLI_ORDER_ID,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.PRESCRIBED_AT,
f.RECIPE_DOC_BY,
f.RECIPE_DOC_BY_NO,
f.RECIPE_DOC_BY_NAME,
f.RECIPE_DEPT_ID,
f.RECIPE_DEPT_NO,
f.RECIPE_DEPT_NAME,
f.AUDIT_BY,
f.AUDIT_BY_NO,
f.AUDIT_BY_NAME,
f.AUDIT_AT,
f.STAT_DATE,
f.MED_TYPE_CODE,
f.MED_TYPE_NO,
f.MED_TYPE_NAME,
f.MEDICINE_ID,
f.MEDICINE_PRIMARY_NO,
f.MEDICINE_NAME,
f.PRE_CHARGE_AUDIT_FLAG,
f.ABX_PROPHY_FLAG,
f.ABX_PROPHY_HOURS,
f.INFUSION_FLAG,
f.CURRENT_STATUS,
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
FROM tmp.tmp_pharm_qctag_inp_aud_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_02_item;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_main;
```

## 子作业 3 (job533527383355392 - PHARM_QCTAG_INP_DRUG_60)

目标表：PUBLIC.PHARM_QCTAG_INP_DRUG


```sql
-- ============================================================
-- PHARM_QCTAG_INP_DRUG 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_DRUG（主键: CLI_ORDER_ITEM_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_main;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_main
(
CLI_ORDER_ITEM_ID numeric(19,
     0),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_main
(
CLI_ORDER_ITEM_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order cli
ON cli.encounter_id = ie.encounter_id
AND cli.hospital_soid = ie.hospital_soid
AND cli.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = cli.cli_order_id
AND oi.hospital_soid = cli.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND cli.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_main_key ON tmp.tmp_pharm_qctag_inp_drug_main(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_item;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_02_item
(
KEY_ID numeric(19,
     0),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
DISPENSED_AT timestamp,
CS_TYPE_CODE varchar(64),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
DRUG_SPEC varchar(128),
DOSAGE_ROUTE_CODE varchar(64),
DOSE numeric(16,
     4),
DOSE_UNIT_CODE varchar(64),
QTY numeric(16,
     4),
DDD_VALUE numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
ROUTE_TYPE_CODE varchar(64),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
AB_LEVEL_CODE_MD varchar(64),
KEY_DRUG_FLAG varchar(8),
ORDER_STATUS varchar(64),
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_02_item
(
KEY_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
DISPENSED_AT,
CS_TYPE_CODE,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
DRUG_SPEC,
DOSAGE_ROUTE_CODE,
DOSE,
DOSE_UNIT_CODE,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
ROUTE_TYPE_CODE,
IVF_FLAG,
IVPUMP_FLAG,
AB_LEVEL_CODE,
AB_LEVEL_CODE_MD,
KEY_DRUG_FLAG,
ORDER_STATUS,
LAKE_MODIFIED_AT
)
SELECT DISTINCT ON (m.CLI_ORDER_ITEM_ID)
m.CLI_ORDER_ITEM_ID AS KEY_ID,
CAST(oi.cli_order_id AS VARCHAR) AS CLI_ORDER_ID,
oi.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
cli.start_at AS DISPENSED_AT,
CAST(oi.cs_type_code AS VARCHAR) AS CS_TYPE_CODE,
oi.cs_id AS DRUG_CODE,
oi.cs_no AS DRUG_NO,
oi.cs_name AS DRUG_NAME,
oi.goods_spec AS DRUG_SPEC,
CAST(oi.dosage_route_code AS VARCHAR) AS DOSAGE_ROUTE_CODE,
oi.dose AS DOSE,
CAST(oi.dose_unit_code AS VARCHAR) AS DOSE_UNIT_CODE,
oi.prescribed_qty AS QTY,
md.ddd_value AS DDD_VALUE,
CAST(md.ddd_unit_code AS VARCHAR) AS DDD_UNIT_CODE,
CAST(route.dosage_route_type_code AS VARCHAR) AS ROUTE_TYPE_CODE,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(CAST(route.dosage_route_type_code AS VARCHAR),
     '') IN ('253637',
     '253638')
OR COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)'
THEN 1 
ELSE 0 
END) OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) > 0
THEN '98175' 
ELSE '98176' 
END AS IVF_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(cli.drip_rate,
     0) > 0 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) > 0
THEN '98175' 
ELSE '98176' 
END AS IVPUMP_FLAG,
CAST(oi.antibactrl_level_code AS VARCHAR) AS AB_LEVEL_CODE,
CAST(md.antibactrl_level_code AS VARCHAR) AS AB_LEVEL_CODE_MD,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%' 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_FLAG,
CAST(cli.cli_order_status AS VARCHAR) AS ORDER_STATUS,
GREATEST(oi.lake_modified_at,
     cli.lake_modified_at) AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_drug_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_item_id = m.CLI_ORDER_ITEM_ID
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
AND ie.is_del = 0
LEFT JOIN ods_win60.medicine med
ON med.cs_id = oi.cs_id
AND med.hospital_soid = oi.hospital_soid
AND med.is_del = 0
LEFT JOIN ods_win60.medicine_detail md
ON md.medicine_id = med.medicine_id
AND md.hospital_soid = oi.hospital_soid
AND md.is_del = 0
LEFT JOIN ods_win60.medication_dosage_route route
ON route.medication_dosage_route_id = oi.dosage_route_code
AND route.hospital_soid = oi.hospital_soid
AND route.is_del = 0
LEFT JOIN ods_ys.hos_rndrugattr ra
ON ra.drugname = oi.cs_name
LEFT JOIN ods_ys.hos_drugattrmain dm
ON dm.id = ra.drugattrid
WHERE
oi.goods_id IS NOT NULL
AND COALESCE(CAST(oi.dosage_route_code AS VARCHAR),
     '') <> '98440'
ORDER BY
m.CLI_ORDER_ITEM_ID,
(md.ddd_value IS NULL),
md.ddd_value DESC
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_02_item_key ON tmp.tmp_pharm_qctag_inp_drug_02_item(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_iv;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_02_iv
(
KEY_ID numeric(19,
     0),
IV_BY_DICT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_02_iv
(
KEY_ID,
IV_BY_DICT_FLAG
)
SELECT DISTINCT ON (m.CLI_ORDER_ITEM_ID)
m.CLI_ORDER_ITEM_ID AS KEY_ID,
CASE 
WHEN EXISTS (
SELECT 1
FROM public.value_set iv
WHERE CAST(oi.dosage_route_code AS VARCHAR) = iv.value_id
AND iv.code_system_id = '97829'
AND iv.value_desc LIKE '%静脉%'
) 
THEN '98175' 
ELSE '98176' 
END AS IV_BY_DICT_FLAG
FROM tmp.tmp_pharm_qctag_inp_drug_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_item_id = m.CLI_ORDER_ITEM_ID
AND oi.is_del = 0
ORDER BY
m.CLI_ORDER_ITEM_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_02_iv_key ON tmp.tmp_pharm_qctag_inp_drug_02_iv(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_01_base
(
CLI_ORDER_ITEM_ID numeric(19,
     0),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
DISPENSED_AT timestamp,
CS_TYPE_CODE varchar(64),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
DRUG_SPEC varchar(128),
DOSAGE_ROUTE_CODE varchar(64),
DOSE numeric(16,
     4),
DOSE_UNIT_CODE varchar(64),
QTY numeric(16,
     4),
DDD_VALUE numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
ROUTE_TYPE_CODE varchar(64),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
AB_LEVEL_CODE_MD varchar(64),
KEY_DRUG_FLAG varchar(8),
ORDER_STATUS varchar(64),
IV_BY_DICT_FLAG varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_01_base
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
DISPENSED_AT,
CS_TYPE_CODE,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
DRUG_SPEC,
DOSAGE_ROUTE_CODE,
DOSE,
DOSE_UNIT_CODE,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
ROUTE_TYPE_CODE,
IVF_FLAG,
IVPUMP_FLAG,
AB_LEVEL_CODE,
AB_LEVEL_CODE_MD,
KEY_DRUG_FLAG,
ORDER_STATUS,
IV_BY_DICT_FLAG,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
v.CLI_ORDER_ID AS CLI_ORDER_ID,
v.ENCOUNTER_ID AS ENCOUNTER_ID,
v.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
v.PERSON_ID AS PERSON_ID,
v.FULL_NAME AS FULL_NAME,
v.BIRTH_DATE AS BIRTH_DATE,
v.GENDER_CODE AS GENDER_CODE,
v.DISPENSED_AT AS DISPENSED_AT,
v.CS_TYPE_CODE AS CS_TYPE_CODE,
v.DRUG_CODE AS DRUG_CODE,
v.DRUG_NO AS DRUG_NO,
v.DRUG_NAME AS DRUG_NAME,
v.DRUG_SPEC AS DRUG_SPEC,
v.DOSAGE_ROUTE_CODE AS DOSAGE_ROUTE_CODE,
v.DOSE AS DOSE,
v.DOSE_UNIT_CODE AS DOSE_UNIT_CODE,
v.QTY AS QTY,
v.DDD_VALUE AS DDD_VALUE,
v.DDD_UNIT_CODE AS DDD_UNIT_CODE,
v.ROUTE_TYPE_CODE AS ROUTE_TYPE_CODE,
v.IVF_FLAG AS IVF_FLAG,
v.IVPUMP_FLAG AS IVPUMP_FLAG,
v.AB_LEVEL_CODE AS AB_LEVEL_CODE,
v.AB_LEVEL_CODE_MD AS AB_LEVEL_CODE_MD,
v.KEY_DRUG_FLAG AS KEY_DRUG_FLAG,
v.ORDER_STATUS AS ORDER_STATUS,
i.IV_BY_DICT_FLAG AS IV_BY_DICT_FLAG,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
v.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_drug_main m
INNER JOIN tmp.tmp_pharm_qctag_inp_drug_02_item v
ON v.KEY_ID = m.CLI_ORDER_ITEM_ID
LEFT JOIN tmp.tmp_pharm_qctag_inp_drug_02_iv i
ON i.KEY_ID = m.CLI_ORDER_ITEM_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_01_base_key ON tmp.tmp_pharm_qctag_inp_drug_01_base(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_99_final
(
CLI_ORDER_ITEM_ID varchar(64),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
MED_DISPENSED_AT timestamp,
STAT_DATE timestamp,
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
MEDICINE_ID varchar(64),
MEDICINE_PRIMARY_NO varchar(64),
MEDICINE_NAME varchar(128),
MEDICINE_SPEC varchar(128),
DOSAGE_ROUTE_ID varchar(64),
DOSAGE_ROUTE_NO varchar(64),
DOSAGE_ROUTE_NAME varchar(128),
DOSE numeric(16,
    4),
DOSE_UNIT_ID varchar(64),
DOSE_UNIT_NO varchar(64),
DOSE_UNIT_NAME varchar(128),
VOLUME_ML numeric(9,
    2),
QTY numeric(9,
    2),
DDD_VALUE numeric(16,
    4),
DDD_UNIT_CODE varchar(64),
DDD_UNIT_NO varchar(64),
DDD_UNIT_DESC varchar(128),
DDD_COUNT numeric(16,
    4),
IVF_FLAG varchar(8),
IV_ROUTE_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8),
AB_SPECIAL_FLAG varchar(8),
KEY_DRUG_MON_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_99_final
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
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
MED_DISPENSED_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
MEDICINE_SPEC,
DOSAGE_ROUTE_ID,
DOSAGE_ROUTE_NO,
DOSAGE_ROUTE_NAME,
DOSE,
DOSE_UNIT_ID,
DOSE_UNIT_NO,
DOSE_UNIT_NAME,
VOLUME_ML,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
IVF_FLAG,
IV_ROUTE_FLAG,
IVPUMP_FLAG,
AB_FLAG,
AB_SPECIAL_FLAG,
KEY_DRUG_MON_FLAG,
CURRENT_STATUS,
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
CAST(b.CLI_ORDER_ITEM_ID AS VARCHAR) AS CLI_ORDER_ITEM_ID,
b.CLI_ORDER_ID AS CLI_ORDER_ID,
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
gd_vs.value_no AS GENDER_NO,
gd_vs.value_desc AS GENDER_NAME,
b.DISPENSED_AT AS MED_DISPENSED_AT,
CAST(b.DISPENSED_AT AS date) AS STAT_DATE,
b.CS_TYPE_CODE AS MED_TYPE_CODE,
b.CS_TYPE_CODE AS MED_TYPE_NO,
COALESCE(mt_vs.value_desc,
     b.CS_TYPE_CODE) AS MED_TYPE_NAME,
b.DRUG_CODE AS MEDICINE_ID,
b.DRUG_NO AS MEDICINE_PRIMARY_NO,
b.DRUG_NAME AS MEDICINE_NAME,
b.DRUG_SPEC AS MEDICINE_SPEC,
b.DOSAGE_ROUTE_CODE AS DOSAGE_ROUTE_ID,
b.DOSAGE_ROUTE_CODE AS DOSAGE_ROUTE_NO,
COALESCE(rt_vs.value_desc,
     b.DOSAGE_ROUTE_CODE) AS DOSAGE_ROUTE_NAME,
b.DOSE AS DOSE,
b.DOSE_UNIT_CODE AS DOSE_UNIT_ID,
b.DOSE_UNIT_CODE AS DOSE_UNIT_NO,
COALESCE(du_vs.value_desc,
     b.DOSE_UNIT_CODE) AS DOSE_UNIT_NAME,
CAST(0 AS numeric(9,
     2)) AS VOLUME_ML,
b.QTY AS QTY,
b.DDD_VALUE AS DDD_VALUE,
b.DDD_UNIT_CODE AS DDD_UNIT_CODE,
b.DDD_UNIT_CODE AS DDD_UNIT_NO,
COALESCE(dd_vs.value_desc,
     b.DDD_UNIT_CODE) AS DDD_UNIT_DESC,
CASE 
WHEN COALESCE(b.DDD_VALUE,
     0) > 0 
THEN ROUND(b.DOSE * b.QTY / b.DDD_VALUE,
     4) 
ELSE CAST(0 AS numeric(16,
     4)) 
END AS DDD_COUNT,
b.IVF_FLAG AS IVF_FLAG,
COALESCE(b.IV_BY_DICT_FLAG,
     '98176') AS IV_ROUTE_FLAG,
b.IVPUMP_FLAG AS IVPUMP_FLAG,
CASE 
WHEN COALESCE(b.AB_LEVEL_CODE,
     b.AB_LEVEL_CODE_MD) <> '263885' 
THEN '98175' 
ELSE '98176' 
END AS AB_FLAG,
CASE 
WHEN COALESCE(NULLIF(b.AB_LEVEL_CODE,
     ''),
     NULLIF(b.AB_LEVEL_CODE_MD,
     ''),
     '') IN ('399632529',
     '399632530',
     '138401') 
THEN '98175' 
ELSE '98176' 
END AS AB_SPECIAL_FLAG,
b.KEY_DRUG_FLAG AS KEY_DRUG_MON_FLAG,
b.ORDER_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_drug_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set mt_vs
ON CAST(b.CS_TYPE_CODE AS VARCHAR) = mt_vs.value_id
LEFT JOIN public.value_set rt_vs
ON CAST(b.DOSAGE_ROUTE_CODE AS VARCHAR) = rt_vs.value_id
LEFT JOIN public.value_set du_vs
ON CAST(b.DOSE_UNIT_CODE AS VARCHAR) = du_vs.value_id
LEFT JOIN public.value_set dd_vs
ON CAST(b.DDD_UNIT_CODE AS VARCHAR) = dd_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_99_final_key ON tmp.tmp_pharm_qctag_inp_drug_99_final(CLI_ORDER_ITEM_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_INP_DRUG t
USING tmp.tmp_pharm_qctag_inp_drug_99_final f
WHERE
t.CLI_ORDER_ITEM_ID = f.CLI_ORDER_ITEM_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_INP_DRUG
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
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
MED_DISPENSED_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
MEDICINE_SPEC,
DOSAGE_ROUTE_ID,
DOSAGE_ROUTE_NO,
DOSAGE_ROUTE_NAME,
DOSE,
DOSE_UNIT_ID,
DOSE_UNIT_NO,
DOSE_UNIT_NAME,
VOLUME_ML,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
IVF_FLAG,
IV_ROUTE_FLAG,
IVPUMP_FLAG,
AB_FLAG,
AB_SPECIAL_FLAG,
KEY_DRUG_MON_FLAG,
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
f.CLI_ORDER_ITEM_ID,
f.CLI_ORDER_ID,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.MED_DISPENSED_AT,
f.STAT_DATE,
f.MED_TYPE_CODE,
f.MED_TYPE_NO,
f.MED_TYPE_NAME,
f.MEDICINE_ID,
f.MEDICINE_PRIMARY_NO,
f.MEDICINE_NAME,
f.MEDICINE_SPEC,
f.DOSAGE_ROUTE_ID,
f.DOSAGE_ROUTE_NO,
f.DOSAGE_ROUTE_NAME,
f.DOSE,
f.DOSE_UNIT_ID,
f.DOSE_UNIT_NO,
f.DOSE_UNIT_NAME,
f.VOLUME_ML,
f.QTY,
f.DDD_VALUE,
f.DDD_UNIT_CODE,
f.DDD_UNIT_NO,
f.DDD_UNIT_DESC,
f.DDD_COUNT,
f.IVF_FLAG,
f.IV_ROUTE_FLAG,
f.IVPUMP_FLAG,
f.AB_FLAG,
f.AB_SPECIAL_FLAG,
f.KEY_DRUG_MON_FLAG,
f.CURRENT_STATUS,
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
FROM tmp.tmp_pharm_qctag_inp_drug_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_item;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_iv;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_main;
```

## 子作业 4 (job502861071733221379 - PHARM_QCTAG_INP_REVW_60)

目标表：PUBLIC.PHARM_QCTAG_INP_REVW


```sql
-- ============================================================
-- PHARM_QCTAG_INP_REVW 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_REVW（主键: ENCOUNTER_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_main;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_main
(
ENCOUNTER_ID numeric(19,
     0),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_main
(
ENCOUNTER_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_ys.hos_dpcontentdetail_ip d
ON CAST(d.admno AS VARCHAR) = CAST(ie.ENCOUNTER_ID AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_ys.hos_dpstat st
ON CAST(st.admno AS VARCHAR)  = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND COALESCE(st.lake_del_flag,
     0) = 0
AND st.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND (
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR cli.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set emr
ON emr.encounter_id = ie.encounter_id
AND emr.hospital_soid = ie.hospital_soid
AND emr.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND emr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_main_key ON tmp.tmp_pharm_qctag_inp_revw_main(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_rev;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_02_rev
(
KEY_ID numeric(19,
     0),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
KEY_DRUG_FLAG varchar(8),
KEY_DRUG_REVIEWED_FLAG varchar(8),
KEY_DRUG_RSBL_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_02_rev
(
KEY_ID,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_FLAG,
KEY_DRUG_REVIEWED_FLAG,
KEY_DRUG_RSBL_FLAG
)
SELECT
m.ENCOUNTER_ID AS KEY_ID,
CASE 
WHEN SUM(
CASE 
WHEN st.blresult IS NOT NULL 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS REVIEWED_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN CAST(st.blresult AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS REASONABLE_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%' 
AND st.blresult IS NOT NULL 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_REVIEWED_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%'
AND CAST(st.blresult AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_RSBL_FLAG
FROM tmp.tmp_pharm_qctag_inp_revw_main m
LEFT JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID
AND ie.is_del = 0
LEFT JOIN ods_ys.hos_dpcontentdetail_ip d
ON d.admno = ie.imrn
LEFT JOIN ods_ys.hos_dpstat st
ON st.admno = d.admno
AND st.drugcode = d.drugcode
LEFT JOIN ods_ys.hos_rndrugattr ra
ON ra.drugcode = d.drugcode
LEFT JOIN ods_ys.hos_drugattrmain dm
ON dm.id = ra.drugattrid
WHERE
COALESCE(d.lake_del_flag,
     0) = 0
AND COALESCE(st.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_02_rev_key ON tmp.tmp_pharm_qctag_inp_revw_02_rev(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_drg;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_02_drg
(
KEY_ID numeric(19,
     0),
DRUG_USE_FLAG varchar(8),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_02_drg
(
KEY_ID,
DRUG_USE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG
)
SELECT
m.ENCOUNTER_ID AS KEY_ID,
CASE 
WHEN SUM(
CASE 
WHEN oi.cli_order_item_id IS NOT NULL 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS DRUG_USE_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(CAST(route.dosage_route_type_code AS VARCHAR),
     '') IN ('253637',
     '253638')
OR COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)'
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS IVF_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(cli.drip_rate,
     0) > 0 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS IVPUMP_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(CAST(oi.antibactrl_level_code AS VARCHAR),
     '') <> '263885'
AND COALESCE(CAST(oi.antibactrl_level_code AS VARCHAR),
     '') <> ''
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS AB_FLAG
FROM tmp.tmp_pharm_qctag_inp_revw_main m
LEFT JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = m.ENCOUNTER_ID
AND oi.is_del = 0
AND oi.goods_id IS NOT NULL
LEFT JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
LEFT JOIN ods_win60.medication_dosage_route route
ON route.medication_dosage_route_id = oi.dosage_route_code
AND route.hospital_soid = oi.hospital_soid
AND route.is_del = 0
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_02_drg_key ON tmp.tmp_pharm_qctag_inp_revw_02_drg(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_care;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_02_care
(
KEY_ID numeric(19,
     0),
PHARM_CARE_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_02_care
(
KEY_ID,
PHARM_CARE_FLAG
)
SELECT
m.ENCOUNTER_ID AS KEY_ID,
CASE 
WHEN SUM(
CASE 
WHEN emr.inp_emr_set_title ~ '药学' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS PHARM_CARE_FLAG
FROM tmp.tmp_pharm_qctag_inp_revw_main m
LEFT JOIN ods_win60.inpatient_emr_set emr
ON emr.encounter_id = m.ENCOUNTER_ID
AND emr.is_del = 0
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_02_care_key ON tmp.tmp_pharm_qctag_inp_revw_02_care(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_01_base
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
DISCHARGE_AT timestamp,
MRN varchar(24),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
KEY_DRUG_FLAG varchar(8),
KEY_DRUG_REVIEWED_FLAG varchar(8),
KEY_DRUG_RSBL_FLAG varchar(8),
DRUG_USE_FLAG varchar(8),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8),
PHARM_CARE_FLAG varchar(8),
ORDER_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_01_base
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
DEPT_CODE,
DEPT_NAME,
DOCTOR_CODE,
DOCTOR_NAME,
DISCHARGE_AT,
MRN,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_FLAG,
KEY_DRUG_REVIEWED_FLAG,
KEY_DRUG_RSBL_FLAG,
DRUG_USE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG,
PHARM_CARE_FLAG,
ORDER_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_CODE,
dept.org_name AS DEPT_NAME,
CAST(ie.discharged_from_hosp_by AS VARCHAR) AS DOCTOR_CODE,
doc.employee_name AS DOCTOR_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
ie.imrn AS MRN,
r.REVIEWED_FLAG AS REVIEWED_FLAG,
r.REASONABLE_FLAG AS REASONABLE_FLAG,
r.KEY_DRUG_FLAG AS KEY_DRUG_FLAG,
r.KEY_DRUG_REVIEWED_FLAG AS KEY_DRUG_REVIEWED_FLAG,
r.KEY_DRUG_RSBL_FLAG AS KEY_DRUG_RSBL_FLAG,
g.DRUG_USE_FLAG AS DRUG_USE_FLAG,
g.IVF_FLAG AS IVF_FLAG,
g.IVPUMP_FLAG AS IVPUMP_FLAG,
g.AB_FLAG AS AB_FLAG,
c.PHARM_CARE_FLAG AS PHARM_CARE_FLAG,
CAST(ie.inpatient_status AS VARCHAR) AS ORDER_STATUS,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
ie.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_revw_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID
AND ie.is_del = 0
LEFT JOIN ods_win60.organization dept
ON dept.org_id = ie.current_dept_id
AND dept.hospital_soid = ie.hospital_soid
AND dept.is_del = 0
LEFT JOIN ods_win60.employee_info doc
ON doc.employee_id = ie.discharged_from_hosp_by
AND doc.hospital_soid = ie.hospital_soid
AND doc.is_del = 0
LEFT JOIN tmp.tmp_pharm_qctag_inp_revw_02_rev r
ON r.KEY_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_pharm_qctag_inp_revw_02_drg g
ON g.KEY_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_pharm_qctag_inp_revw_02_care c
ON c.KEY_ID = m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_01_base_key ON tmp.tmp_pharm_qctag_inp_revw_01_base(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(128),
DISCHARGE_AT timestamp,
STAT_DATE timestamp,
MRN varchar(24),
DRUG_USE_FLAG varchar(8),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
KEY_DRUG_MON_FLAG varchar(8),
KEY_DRUG_REVW_FLAG varchar(8),
KEY_DRUG_RSBL_FLAG varchar(8),
PHARM_CARE_FLAG varchar(8),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_99_final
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
DOCTOR_ID,
DOCTOR_NO,
DOCTOR_NAME,
DISCHARGE_AT,
STAT_DATE,
MRN,
DRUG_USE_FLAG,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_MON_FLAG,
KEY_DRUG_REVW_FLAG,
KEY_DRUG_RSBL_FLAG,
PHARM_CARE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG,
CURRENT_STATUS,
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
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
gd_vs.value_no AS GENDER_NO,
gd_vs.value_desc AS GENDER_NAME,
b.DEPT_CODE AS DEPT_ID,
b.DEPT_CODE AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.DOCTOR_CODE AS DOCTOR_ID,
b.DOCTOR_CODE AS DOCTOR_NO,
b.DOCTOR_NAME AS DOCTOR_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
CAST(b.DISCHARGE_AT AS date) AS STAT_DATE,
b.MRN AS MRN,
b.DRUG_USE_FLAG AS DRUG_USE_FLAG,
b.REVIEWED_FLAG AS REVIEWED_FLAG,
b.REASONABLE_FLAG AS REASONABLE_FLAG,
b.KEY_DRUG_FLAG AS KEY_DRUG_MON_FLAG,
b.KEY_DRUG_REVIEWED_FLAG AS KEY_DRUG_REVW_FLAG,
b.KEY_DRUG_RSBL_FLAG AS KEY_DRUG_RSBL_FLAG,
b.PHARM_CARE_FLAG AS PHARM_CARE_FLAG,
b.IVF_FLAG AS IVF_FLAG,
b.IVPUMP_FLAG AS IVPUMP_FLAG,
b.AB_FLAG AS AB_FLAG,
b.ORDER_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_revw_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_99_final_key ON tmp.tmp_pharm_qctag_inp_revw_99_final(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_INP_REVW t
USING tmp.tmp_pharm_qctag_inp_revw_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_INP_REVW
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
DOCTOR_ID,
DOCTOR_NO,
DOCTOR_NAME,
DISCHARGE_AT,
STAT_DATE,
MRN,
DRUG_USE_FLAG,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_MON_FLAG,
KEY_DRUG_REVW_FLAG,
KEY_DRUG_RSBL_FLAG,
PHARM_CARE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG,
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
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.DEPT_ID,
f.DEPT_NO,
f.DEPT_NAME,
f.DOCTOR_ID,
f.DOCTOR_NO,
f.DOCTOR_NAME,
f.DISCHARGE_AT,
f.STAT_DATE,
f.MRN,
f.DRUG_USE_FLAG,
f.REVIEWED_FLAG,
f.REASONABLE_FLAG,
f.KEY_DRUG_MON_FLAG,
f.KEY_DRUG_REVW_FLAG,
f.KEY_DRUG_RSBL_FLAG,
f.PHARM_CARE_FLAG,
f.IVF_FLAG,
f.IVPUMP_FLAG,
f.AB_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT ,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
clock_timestamp() AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_pharm_qctag_inp_revw_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_rev;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_drg;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_care;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_main;
```

## 子作业 5 (job502857541270104066 - PHARM_QCTAG_OUTP_AUD_60)

目标表：PUBLIC.PHARM_QCTAG_OUTP_AUD


```sql
-- ============================================================
-- PHARM_QCTAG_OUTP_AUD 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_OUTP_AUD（主键: PHARM_OUTP_AUD_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_main;
CREATE TABLE tmp.tmp_pharm_qctag_outp_aud_main
(
KEY_ID varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_outp_aud_main
(
KEY_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
p.presno AS KEY_ID,
'1' AS HOSPITAL_AREA_ID,
'1' AS HOSPITAL_AREA_NO,
'1' AS HOSP_SCOPE_SOID,
'1' AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_ys.hos_clientprescriptionop p
INNER JOIN ods_ys.hos_clientadmissionop a
ON a.id = p.adminid
WHERE
COALESCE(p.deleted,
     0) = 0
AND p.isnew = 1
AND p.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
p.presno AS KEY_ID,
'1' AS HOSPITAL_AREA_ID,
'1' AS HOSPITAL_AREA_NO,
'1' AS HOSP_SCOPE_SOID,
'1' AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_ys.hos_clientprescriptionop p
INNER JOIN ods_ys.hos_clientadmissionop a
ON a.id = p.adminid
WHERE
COALESCE(p.deleted,
     0) = 0
AND p.isnew = 1
AND a.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_outp_aud_main_key ON tmp.tmp_pharm_qctag_outp_aud_main(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_02_rx;
CREATE TABLE tmp.tmp_pharm_qctag_outp_aud_02_rx
(
KEY_ID varchar(64),
ADMNO varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
RECIPE_DATE timestamp,
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
PAT_NAME varchar(128),
GENDER_CODE varchar(64),
BIRTH_DATE timestamp,
PAT_ID varchar(64),
RECIPE_TYPE varchar(64),
MED_TYPE varchar(64),
PHARM_CODE varchar(64),
PHARM_NAME varchar(128),
AUDIT_PHARMACIST varchar(128),
AUDIT_STATUS varchar(64),
AUDIT_TIMES integer,
PRE_CHARGE_AUDIT_FLAG varchar(8),
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_outp_aud_02_rx
(
KEY_ID,
ADMNO,
ENCOUNTER_TYPE_CODE,
RECIPE_DATE,
DEPT_CODE,
DEPT_NAME,
DOCTOR_CODE,
DOCTOR_NAME,
PAT_NAME,
GENDER_CODE,
BIRTH_DATE,
PAT_ID,
RECIPE_TYPE,
MED_TYPE,
PHARM_CODE,
PHARM_NAME,
AUDIT_PHARMACIST,
AUDIT_STATUS,
AUDIT_TIMES,
PRE_CHARGE_AUDIT_FLAG,
LAKE_MODIFIED_AT
)
SELECT DISTINCT ON (m.KEY_ID)
m.KEY_ID AS KEY_ID,
p.admno AS ADMNO,
CAST(a.admintype AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
p.date AS RECIPE_DATE,
a.deptcode AS DEPT_CODE,
a.deptname AS DEPT_NAME,
a.doctorcode AS DOCTOR_CODE,
a.doctorname AS DOCTOR_NAME,
a.name AS PAT_NAME,
CAST(a.gender AS VARCHAR) AS GENDER_CODE,
a.birthdate AS BIRTH_DATE,
a.patid AS PAT_ID,
CAST(p.type AS VARCHAR) AS RECIPE_TYPE,
substr(CAST(p.leveldrug AS VARCHAR),
    1,
    64) AS MED_TYPE,
p.pharcode AS PHARM_CODE,
p.pharname AS PHARM_NAME,
COALESCE(NULLIF(p.onlinepharmacistname,
     ''),
     p.pharname) AS AUDIT_PHARMACIST,
CAST(p.auditstatus AS VARCHAR) AS AUDIT_STATUS,
p.audittimes AS AUDIT_TIMES,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(p.audittimes,
     0) > 0 
OR COALESCE(CAST(p.auditstatus AS VARCHAR),
     '') <> '' 
OR COALESCE(p.onlinepharmacistname,
     '') <> '' 
THEN 1 
ELSE 0 
END) OVER (PARTITION BY m.KEY_ID) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRE_CHARGE_AUDIT_FLAG,
p.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_outp_aud_main m
INNER JOIN ods_ys.hos_clientprescriptionop p
ON p.presno = m.KEY_ID
INNER JOIN ods_ys.hos_clientadmissionop a
ON a.id = p.adminid
WHERE
COALESCE(p.deleted,
     0) = 0
AND p.isnew = 1
ORDER BY
m.KEY_ID,
p.date DESC NULLS LAST
;
CREATE INDEX idx_tmp_pharm_qctag_outp_aud_02_rx_key ON tmp.tmp_pharm_qctag_outp_aud_02_rx(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_outp_aud_01_base
(
PRESNO varchar(64),
ADMNO varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
RECIPE_DATE timestamp,
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
PAT_NAME varchar(128),
GENDER_CODE varchar(64),
BIRTH_DATE timestamp,
PAT_ID varchar(64),
RECIPE_TYPE varchar(64),
MED_TYPE varchar(64),
PHARM_CODE varchar(64),
PHARM_NAME varchar(128),
AUDIT_PHARMACIST varchar(128),
AUDIT_STATUS varchar(64),
AUDIT_TIMES integer,
PRE_CHARGE_AUDIT_FLAG varchar(8),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_outp_aud_01_base
(
PRESNO,
ADMNO,
ENCOUNTER_TYPE_CODE,
RECIPE_DATE,
DEPT_CODE,
DEPT_NAME,
DOCTOR_CODE,
DOCTOR_NAME,
PAT_NAME,
GENDER_CODE,
BIRTH_DATE,
PAT_ID,
RECIPE_TYPE,
MED_TYPE,
PHARM_CODE,
PHARM_NAME,
AUDIT_PHARMACIST,
AUDIT_STATUS,
AUDIT_TIMES,
PRE_CHARGE_AUDIT_FLAG,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
r.KEY_ID AS PRESNO,
r.ADMNO AS ADMNO,
r.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
r.RECIPE_DATE AS RECIPE_DATE,
r.DEPT_CODE AS DEPT_CODE,
r.DEPT_NAME AS DEPT_NAME,
r.DOCTOR_CODE AS DOCTOR_CODE,
r.DOCTOR_NAME AS DOCTOR_NAME,
r.PAT_NAME AS PAT_NAME,
r.GENDER_CODE AS GENDER_CODE,
r.BIRTH_DATE AS BIRTH_DATE,
r.PAT_ID AS PAT_ID,
r.RECIPE_TYPE AS RECIPE_TYPE,
r.MED_TYPE AS MED_TYPE,
r.PHARM_CODE AS PHARM_CODE,
r.PHARM_NAME AS PHARM_NAME,
r.AUDIT_PHARMACIST AS AUDIT_PHARMACIST,
r.AUDIT_STATUS AS AUDIT_STATUS,
r.AUDIT_TIMES AS AUDIT_TIMES,
r.PRE_CHARGE_AUDIT_FLAG AS PRE_CHARGE_AUDIT_FLAG,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
r.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_outp_aud_main m
INNER JOIN tmp.tmp_pharm_qctag_outp_aud_02_rx r
ON r.KEY_ID = m.KEY_ID
;
CREATE INDEX idx_tmp_pharm_qctag_outp_aud_01_base_key ON tmp.tmp_pharm_qctag_outp_aud_01_base(PRESNO);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_outp_aud_99_final
(
PHARM_OUTP_AUD_ID varchar(64),
RECIPE_NO varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
SCHEDULED_AT timestamp,
RECIPE_DOC_BY varchar(64),
RECIPE_DOC_BY_NO varchar(64),
RECIPE_DOC_BY_NAME varchar(128),
RECIPE_DEPT_ID varchar(64),
RECIPE_DEPT_NO varchar(32),
RECIPE_DEPT_NAME varchar(64),
RECIPE_TYPE_CODE varchar(64),
RECIPE_TYPE_NO varchar(32),
RECIPE_TYPE_NAME varchar(64),
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
PHARMACY_ID varchar(64),
PHARMACY_NO varchar(64),
PHARMACY_NAME varchar(128),
AUDIT_BY varchar(64),
AUDIT_BY_NO varchar(64),
AUDIT_BY_NAME varchar(128),
AUDIT_AT timestamp,
STAT_DATE timestamp,
OP_RX_FLAG varchar(8),
EMG_RX_FLAG varchar(8),
PRE_CHARGE_AUDIT_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_outp_aud_99_final
(
PHARM_OUTP_AUD_ID,
RECIPE_NO,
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
SCHEDULED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
RECIPE_TYPE_CODE,
RECIPE_TYPE_NO,
RECIPE_TYPE_NAME,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
PHARMACY_ID,
PHARMACY_NO,
PHARMACY_NAME,
AUDIT_BY,
AUDIT_BY_NO,
AUDIT_BY_NAME,
AUDIT_AT,
STAT_DATE,
OP_RX_FLAG,
EMG_RX_FLAG,
PRE_CHARGE_AUDIT_FLAG,
CURRENT_STATUS,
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
b.PRESNO AS PHARM_OUTP_AUD_ID,
b.PRESNO AS RECIPE_NO,
b.ADMNO AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.PAT_ID AS PERSON_ID,
b.PAT_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
gd_vs.value_no AS GENDER_NO,
gd_vs.value_desc AS GENDER_NAME,
b.RECIPE_DATE AS SCHEDULED_AT,
b.DOCTOR_CODE AS RECIPE_DOC_BY,
b.DOCTOR_CODE AS RECIPE_DOC_BY_NO,
b.DOCTOR_NAME AS RECIPE_DOC_BY_NAME,
b.DEPT_CODE AS RECIPE_DEPT_ID,
b.DEPT_CODE AS RECIPE_DEPT_NO,
b.DEPT_NAME AS RECIPE_DEPT_NAME,
b.RECIPE_TYPE AS RECIPE_TYPE_CODE,
b.RECIPE_TYPE AS RECIPE_TYPE_NO,
COALESCE(rt_vs.value_desc,
     b.RECIPE_TYPE) AS RECIPE_TYPE_NAME,
b.MED_TYPE AS MED_TYPE_CODE,
b.MED_TYPE AS MED_TYPE_NO,
COALESCE(mt_vs.value_desc,
     b.MED_TYPE) AS MED_TYPE_NAME,
b.PHARM_CODE AS PHARMACY_ID,
b.PHARM_CODE AS PHARMACY_NO,
b.PHARM_NAME AS PHARMACY_NAME,
b.PHARM_CODE AS AUDIT_BY,
b.PHARM_CODE AS AUDIT_BY_NO,
b.AUDIT_PHARMACIST AS AUDIT_BY_NAME,
b.RECIPE_DATE AS AUDIT_AT,
CAST(b.RECIPE_DATE AS date) AS STAT_DATE,
CASE 
WHEN COALESCE(b.ENCOUNTER_TYPE_CODE,
     '') <> '200' 
THEN '98175' 
ELSE '98176' 
END AS OP_RX_FLAG,
CASE 
WHEN COALESCE(b.ENCOUNTER_TYPE_CODE,
     '') = '200' 
THEN '98175' 
ELSE '98176' 
END AS EMG_RX_FLAG,
b.PRE_CHARGE_AUDIT_FLAG AS PRE_CHARGE_AUDIT_FLAG,
b.AUDIT_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_outp_aud_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set rt_vs
ON CAST(b.RECIPE_TYPE AS VARCHAR) = rt_vs.value_id
LEFT JOIN public.value_set mt_vs
ON CAST(b.MED_TYPE AS VARCHAR) = mt_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_outp_aud_99_final_key ON tmp.tmp_pharm_qctag_outp_aud_99_final(PHARM_OUTP_AUD_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_OUTP_AUD t
USING tmp.tmp_pharm_qctag_outp_aud_99_final f
WHERE
t.PHARM_OUTP_AUD_ID = f.PHARM_OUTP_AUD_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_OUTP_AUD
(
PHARM_OUTP_AUD_ID,
RECIPE_NO,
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
SCHEDULED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
RECIPE_TYPE_CODE,
RECIPE_TYPE_NO,
RECIPE_TYPE_NAME,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
PHARMACY_ID,
PHARMACY_NO,
PHARMACY_NAME,
AUDIT_BY,
AUDIT_BY_NO,
AUDIT_BY_NAME,
AUDIT_AT,
STAT_DATE,
OP_RX_FLAG,
EMG_RX_FLAG,
PRE_CHARGE_AUDIT_FLAG,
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
f.PHARM_OUTP_AUD_ID,
f.RECIPE_NO,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.SCHEDULED_AT,
f.RECIPE_DOC_BY,
f.RECIPE_DOC_BY_NO,
f.RECIPE_DOC_BY_NAME,
f.RECIPE_DEPT_ID,
f.RECIPE_DEPT_NO,
f.RECIPE_DEPT_NAME,
f.RECIPE_TYPE_CODE,
f.RECIPE_TYPE_NO,
f.RECIPE_TYPE_NAME,
f.MED_TYPE_CODE,
f.MED_TYPE_NO,
f.MED_TYPE_NAME,
f.PHARMACY_ID,
f.PHARMACY_NO,
f.PHARMACY_NAME,
f.AUDIT_BY,
f.AUDIT_BY_NO,
f.AUDIT_BY_NAME,
f.AUDIT_AT,
f.STAT_DATE,
f.OP_RX_FLAG,
f.EMG_RX_FLAG,
f.PRE_CHARGE_AUDIT_FLAG,
f.CURRENT_STATUS,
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
FROM tmp.tmp_pharm_qctag_outp_aud_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_02_rx;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_aud_main;
```

## 子作业 6 (job502860979391424515 - PHARM_QCTAG_OUTP_REVW_60)

目标表：PUBLIC.PHARM_QCTAG_OUTP_REVW


```sql
-- ============================================================
-- PHARM_QCTAG_OUTP_REVW 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_OUTP_REVW（主键: PHARM_OUTP_REVW_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_main;
CREATE TABLE tmp.tmp_pharm_qctag_outp_revw_main
(
KEY_ID varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_outp_revw_main
(
KEY_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
d.presno AS KEY_ID,
'1' AS HOSPITAL_AREA_ID,
'1' AS HOSPITAL_AREA_NO,
'1' AS HOSP_SCOPE_SOID,
'1' AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_ys.hos_dpcontentdetail_op d
INNER JOIN ods_ys.hos_dpresultdetail r
ON r.presno = d.presno
AND r.admno = d.admno
WHERE
COALESCE(d.lake_del_flag,
     0) = 0
AND d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
d.presno AS KEY_ID,
'1' AS HOSPITAL_AREA_ID,
'1' AS HOSPITAL_AREA_NO,
'1' AS HOSP_SCOPE_SOID,
'1' AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_ys.hos_dpcontentdetail_op d
INNER JOIN ods_ys.hos_dpresultdetail r
ON r.presno = d.presno
AND r.admno = d.admno
WHERE
COALESCE(d.lake_del_flag,
     0) = 0
AND r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_outp_revw_main_key ON tmp.tmp_pharm_qctag_outp_revw_main(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_02_rev;
CREATE TABLE tmp.tmp_pharm_qctag_outp_revw_02_rev
(
KEY_ID varchar(64),
ADMNO varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ADMIN_TIME timestamp,
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
PAT_NAME varchar(128),
GENDER_CODE varchar(64),
BIRTH_DATE timestamp,
PAT_ID varchar(64),
RECIPE_TYPE varchar(64),
MED_TYPE varchar(64),
MANUAL_RESULT varchar(64),
AUTO_RESULT varchar(256),
REVIEW_AT timestamp,
REVIEWER_NAME varchar(128),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_outp_revw_02_rev
(
KEY_ID,
ADMNO,
ENCOUNTER_TYPE_CODE,
ADMIN_TIME,
DEPT_CODE,
DEPT_NAME,
DOCTOR_CODE,
DOCTOR_NAME,
PAT_NAME,
GENDER_CODE,
BIRTH_DATE,
PAT_ID,
RECIPE_TYPE,
MED_TYPE,
MANUAL_RESULT,
AUTO_RESULT,
REVIEW_AT,
REVIEWER_NAME,
REVIEWED_FLAG,
REASONABLE_FLAG,
LAKE_MODIFIED_AT
)
SELECT DISTINCT ON (m.KEY_ID)
m.KEY_ID AS KEY_ID,
d.admno AS ADMNO,
CAST(d.jzflag AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
d.admintime AS ADMIN_TIME,
d.deptcode AS DEPT_CODE,
d.deptname AS DEPT_NAME,
d.doctcode AS DOCTOR_CODE,
d.doctname AS DOCTOR_NAME,
d.patname AS PAT_NAME,
CAST(d.gender AS VARCHAR) AS GENDER_CODE,
CAST(d.dob AS timestamp) AS BIRTH_DATE,
d.patid AS PAT_ID,
CAST(d.prestype AS VARCHAR) AS RECIPE_TYPE,
CAST(d.drugtype AS VARCHAR) AS MED_TYPE,
r.manualdpresult AS MANUAL_RESULT,
r.autodpresult AS AUTO_RESULT,
r.dplasttime AS REVIEW_AT,
r.dpusername AS REVIEWER_NAME,
CASE 
WHEN MAX(
CASE 
WHEN r.presno IS NOT NULL 
THEN 1 
ELSE 0 
END) OVER (PARTITION BY m.KEY_ID) = 1
THEN '98175' 
ELSE '98176' 
END AS REVIEWED_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(NULLIF(r.manualdpresult,
     ''),
     r.autodpresult) = '合理' 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.KEY_ID) = 1
THEN '98175' 
ELSE '98176' 
END AS REASONABLE_FLAG,
GREATEST(d.lake_modified_at,
     r.lake_modified_at) AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_outp_revw_main m
INNER JOIN ods_ys.hos_dpcontentdetail_op d
ON d.presno = m.KEY_ID
INNER JOIN ods_ys.hos_dpresultdetail r
ON r.presno = d.presno
AND r.admno = d.admno
WHERE
COALESCE(d.lake_del_flag,
     0) = 0
ORDER BY
m.KEY_ID,
r.dplasttime DESC NULLS LAST
;
CREATE INDEX idx_tmp_pharm_qctag_outp_revw_02_rev_key ON tmp.tmp_pharm_qctag_outp_revw_02_rev(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_outp_revw_01_base
(
PRESNO varchar(64),
ADMNO varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ADMIN_TIME timestamp,
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
PAT_NAME varchar(128),
GENDER_CODE varchar(64),
BIRTH_DATE timestamp,
PAT_ID varchar(64),
RECIPE_TYPE varchar(64),
MED_TYPE varchar(64),
MANUAL_RESULT varchar(64),
AUTO_RESULT varchar(256),
REVIEW_AT timestamp,
REVIEWER_NAME varchar(128),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_outp_revw_01_base
(
PRESNO,
ADMNO,
ENCOUNTER_TYPE_CODE,
ADMIN_TIME,
DEPT_CODE,
DEPT_NAME,
DOCTOR_CODE,
DOCTOR_NAME,
PAT_NAME,
GENDER_CODE,
BIRTH_DATE,
PAT_ID,
RECIPE_TYPE,
MED_TYPE,
MANUAL_RESULT,
AUTO_RESULT,
REVIEW_AT,
REVIEWER_NAME,
REVIEWED_FLAG,
REASONABLE_FLAG,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
m.KEY_ID AS PRESNO,
v.ADMNO AS ADMNO,
v.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
v.ADMIN_TIME AS ADMIN_TIME,
v.DEPT_CODE AS DEPT_CODE,
v.DEPT_NAME AS DEPT_NAME,
v.DOCTOR_CODE AS DOCTOR_CODE,
v.DOCTOR_NAME AS DOCTOR_NAME,
v.PAT_NAME AS PAT_NAME,
v.GENDER_CODE AS GENDER_CODE,
v.BIRTH_DATE AS BIRTH_DATE,
v.PAT_ID AS PAT_ID,
v.RECIPE_TYPE AS RECIPE_TYPE,
v.MED_TYPE AS MED_TYPE,
v.MANUAL_RESULT AS MANUAL_RESULT,
v.AUTO_RESULT AS AUTO_RESULT,
v.REVIEW_AT AS REVIEW_AT,
v.REVIEWER_NAME AS REVIEWER_NAME,
v.REVIEWED_FLAG AS REVIEWED_FLAG,
v.REASONABLE_FLAG AS REASONABLE_FLAG,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
v.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_outp_revw_main m
INNER JOIN tmp.tmp_pharm_qctag_outp_revw_02_rev v
ON v.KEY_ID = m.KEY_ID
;
CREATE INDEX idx_tmp_pharm_qctag_outp_revw_01_base_key ON tmp.tmp_pharm_qctag_outp_revw_01_base(PRESNO);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_outp_revw_99_final
(
PHARM_OUTP_REVW_ID varchar(64),
RECIPE_NO varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
SCHEDULED_AT timestamp,
RECIPE_DOC_BY varchar(64),
RECIPE_DOC_BY_NO varchar(64),
RECIPE_DOC_BY_NAME varchar(128),
RECIPE_DEPT_ID varchar(64),
RECIPE_DEPT_NO varchar(32),
RECIPE_DEPT_NAME varchar(64),
RECIPE_TYPE_CODE varchar(64),
RECIPE_TYPE_NO varchar(32),
RECIPE_TYPE_NAME varchar(64),
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
PHARMACY_ID varchar(64),
PHARMACY_NO varchar(64),
PHARMACY_NAME varchar(128),
REVIEWER_DOCTOR_ID varchar(64),
REVIEWER_DOCTOR_NO varchar(64),
REVIEWER_DOCTOR_NAME varchar(128),
REVIEW_AT timestamp,
STAT_DATE timestamp,
OP_RX_FLAG varchar(8),
EMG_RX_FLAG varchar(8),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_outp_revw_99_final
(
PHARM_OUTP_REVW_ID,
RECIPE_NO,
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
SCHEDULED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
RECIPE_TYPE_CODE,
RECIPE_TYPE_NO,
RECIPE_TYPE_NAME,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
PHARMACY_ID,
PHARMACY_NO,
PHARMACY_NAME,
REVIEWER_DOCTOR_ID,
REVIEWER_DOCTOR_NO,
REVIEWER_DOCTOR_NAME,
REVIEW_AT,
STAT_DATE,
OP_RX_FLAG,
EMG_RX_FLAG,
REVIEWED_FLAG,
REASONABLE_FLAG,
CURRENT_STATUS,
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
b.PRESNO AS PHARM_OUTP_REVW_ID,
b.PRESNO AS RECIPE_NO,
b.ADMNO AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.PAT_ID AS PERSON_ID,
b.PAT_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
gd_vs.value_no AS GENDER_NO,
gd_vs.value_desc AS GENDER_NAME,
b.ADMIN_TIME AS SCHEDULED_AT,
b.DOCTOR_CODE AS RECIPE_DOC_BY,
b.DOCTOR_CODE AS RECIPE_DOC_BY_NO,
b.DOCTOR_NAME AS RECIPE_DOC_BY_NAME,
b.DEPT_CODE AS RECIPE_DEPT_ID,
b.DEPT_CODE AS RECIPE_DEPT_NO,
b.DEPT_NAME AS RECIPE_DEPT_NAME,
b.RECIPE_TYPE AS RECIPE_TYPE_CODE,
b.RECIPE_TYPE AS RECIPE_TYPE_NO,
COALESCE(rt_vs.value_desc,
     b.RECIPE_TYPE) AS RECIPE_TYPE_NAME,
b.MED_TYPE AS MED_TYPE_CODE,
b.MED_TYPE AS MED_TYPE_NO,
COALESCE(mt_vs.value_desc,
     b.MED_TYPE) AS MED_TYPE_NAME,
b.DEPT_CODE AS PHARMACY_ID,
b.DEPT_CODE AS PHARMACY_NO,
b.DEPT_NAME AS PHARMACY_NAME,
b.REVIEWER_NAME AS REVIEWER_DOCTOR_ID,
b.REVIEWER_NAME AS REVIEWER_DOCTOR_NO,
b.REVIEWER_NAME AS REVIEWER_DOCTOR_NAME,
b.REVIEW_AT AS REVIEW_AT,
CAST(b.ADMIN_TIME AS date) AS STAT_DATE,
CASE 
WHEN COALESCE(b.ENCOUNTER_TYPE_CODE,
     '0') <> '1' 
THEN '98175' 
ELSE '98176' 
END AS OP_RX_FLAG,
CASE 
WHEN COALESCE(b.ENCOUNTER_TYPE_CODE,
     '0') = '1' 
THEN '98175' 
ELSE '98176' 
END AS EMG_RX_FLAG,
b.REVIEWED_FLAG AS REVIEWED_FLAG,
b.REASONABLE_FLAG AS REASONABLE_FLAG,
COALESCE(NULLIF(b.MANUAL_RESULT,
     ''),
     b.AUTO_RESULT) AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_outp_revw_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set rt_vs
ON CAST(b.RECIPE_TYPE AS VARCHAR) = rt_vs.value_id
LEFT JOIN public.value_set mt_vs
ON CAST(b.MED_TYPE AS VARCHAR) = mt_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_outp_revw_99_final_key ON tmp.tmp_pharm_qctag_outp_revw_99_final(PHARM_OUTP_REVW_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_OUTP_REVW t
USING tmp.tmp_pharm_qctag_outp_revw_99_final f
WHERE
t.PHARM_OUTP_REVW_ID = f.PHARM_OUTP_REVW_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_OUTP_REVW
(
PHARM_OUTP_REVW_ID,
RECIPE_NO,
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
SCHEDULED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
RECIPE_TYPE_CODE,
RECIPE_TYPE_NO,
RECIPE_TYPE_NAME,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
PHARMACY_ID,
PHARMACY_NO,
PHARMACY_NAME,
REVIEWER_DOCTOR_ID,
REVIEWER_DOCTOR_NO,
REVIEWER_DOCTOR_NAME,
REVIEW_AT,
STAT_DATE,
OP_RX_FLAG,
EMG_RX_FLAG,
REVIEWED_FLAG,
REASONABLE_FLAG,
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
f.PHARM_OUTP_REVW_ID,
f.RECIPE_NO,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.SCHEDULED_AT,
f.RECIPE_DOC_BY,
f.RECIPE_DOC_BY_NO,
f.RECIPE_DOC_BY_NAME,
f.RECIPE_DEPT_ID,
f.RECIPE_DEPT_NO,
f.RECIPE_DEPT_NAME,
f.RECIPE_TYPE_CODE,
f.RECIPE_TYPE_NO,
f.RECIPE_TYPE_NAME,
f.MED_TYPE_CODE,
f.MED_TYPE_NO,
f.MED_TYPE_NAME,
f.PHARMACY_ID,
f.PHARMACY_NO,
f.PHARMACY_NAME,
f.REVIEWER_DOCTOR_ID,
f.REVIEWER_DOCTOR_NO,
f.REVIEWER_DOCTOR_NAME,
f.REVIEW_AT,
f.STAT_DATE,
f.OP_RX_FLAG,
f.EMG_RX_FLAG,
f.REVIEWED_FLAG,
f.REASONABLE_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT ,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
clock_timestamp() AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_pharm_qctag_outp_revw_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_02_rev;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_outp_revw_main;
```

## 子作业 7 (job503634627555485698 - PHARM_QCTAG_PAT_REC_60)

目标表：PUBLIC.PHARM_QCTAG_PAT_REC


```sql
-- ============================================================
-- PHARM_QCTAG_PAT_REC 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_PAT_REC（主键: PHARM_PAT_REC_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_main;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_main
(
KEY_ID numeric(19,
     0),
CENSUS_DATE date,
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_main
(
KEY_ID,
CENSUS_DATE,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
ie.encounter_id AS KEY_ID,
CAST(gs.census_date AS DATE) AS CENSUS_DATE,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
CROSS 
JOIN LATERAL generate_series(
CAST(COALESCE(ie.admitted_to_ward_at,
     ie.admitted_at) AS DATE),
CAST(COALESCE(ie.discharged_from_hospital_at,
     CURRENT_TIMESTAMP) AS DATE),
INTERVAL '1 day'
) gs(census_date)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS KEY_ID,
CAST(gs.census_date AS DATE) AS CENSUS_DATE,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_bed_trace bt
ON bt.encounter_id = ie.encounter_id
AND bt.hospital_soid = ie.hospital_soid
AND bt.is_del = 0
CROSS 
JOIN LATERAL generate_series(
CAST(bt.start_at AS DATE),
CAST(COALESCE(bt.end_at,
     ie.discharged_from_hospital_at,
     CURRENT_TIMESTAMP) AS DATE),
INTERVAL '1 day'
) gs(census_date)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND bt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS KEY_ID,
CAST(oi.created_at AS DATE) AS CENSUS_DATE,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND oi.goods_id IS NOT NULL
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_main_key ON tmp.tmp_pharm_qctag_pat_rec_main(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_bt;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_02_bt
(
KEY_ID numeric(19,
     0),
CENSUS_DATE date,
WARD_ID varchar(64),
WARD_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NAME varchar(128),
BED_ID varchar(64)
);
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_02_bt
(
KEY_ID,
CENSUS_DATE,
WARD_ID,
WARD_NAME,
DEPT_ID,
DEPT_NAME,
BED_ID
)
SELECT DISTINCT ON (m.KEY_ID,
     m.CENSUS_DATE)
m.KEY_ID AS KEY_ID,
m.CENSUS_DATE AS CENSUS_DATE,
CAST(bt.ward_id AS VARCHAR) AS WARD_ID,
wd.org_name AS WARD_NAME,
CAST(bt.dept_id AS VARCHAR) AS DEPT_ID,
dp.org_name AS DEPT_NAME,
CAST(bt.bed_service_id AS VARCHAR) AS BED_ID
FROM tmp.tmp_pharm_qctag_pat_rec_main m
INNER JOIN ods_win60.inpat_bed_trace bt
ON bt.encounter_id = m.KEY_ID
AND bt.is_del = 0
LEFT JOIN ods_win60.organization wd
ON wd.org_id = bt.ward_id
AND wd.is_del = 0
LEFT JOIN ods_win60.organization dp
ON dp.org_id = bt.dept_id
AND dp.is_del = 0
WHERE
COALESCE(bt.lake_del_flag,
     0) = 0
AND CAST(bt.start_at AS DATE) <= m.CENSUS_DATE
AND m.CENSUS_DATE <= CAST(COALESCE(bt.end_at,
     CURRENT_TIMESTAMP) AS DATE)
ORDER BY
m.KEY_ID,
m.CENSUS_DATE,
bt.start_at DESC
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_02_bt_key ON tmp.tmp_pharm_qctag_pat_rec_02_bt(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_drug;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_02_drug
(
KEY_ID numeric(19,
     0),
CENSUS_DATE date,
DDD_COUNT numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
IVF_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_02_drug
(
KEY_ID,
CENSUS_DATE,
DDD_COUNT,
DDD_UNIT_CODE,
IVF_FLAG
)
SELECT
m.KEY_ID AS KEY_ID,
m.CENSUS_DATE AS CENSUS_DATE,
ROUND(SUM(
CASE 
WHEN COALESCE(md.ddd_value,
     0) > 0
THEN oi.dose * oi.prescribed_qty / md.ddd_value
ELSE 0 
END),
     4) AS DDD_COUNT,
MAX(CAST(md.ddd_unit_code AS VARCHAR)) AS DDD_UNIT_CODE,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS IVF_FLAG
FROM tmp.tmp_pharm_qctag_pat_rec_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = m.KEY_ID
AND oi.is_del = 0
AND oi.goods_id IS NOT NULL
AND oi.created_at >= m.CENSUS_DATE
AND oi.created_at < m.CENSUS_DATE + INTERVAL '1 day'
LEFT JOIN ods_win60.medicine med
ON med.cs_id = oi.cs_id
AND med.hospital_soid = oi.hospital_soid
AND med.is_del = 0
LEFT JOIN ods_win60.medicine_detail md
ON md.medicine_id = med.medicine_id
AND md.hospital_soid = oi.hospital_soid
AND md.is_del = 0
GROUP BY
m.KEY_ID,
m.CENSUS_DATE
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_02_drug_key ON tmp.tmp_pharm_qctag_pat_rec_02_drug(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_01_base
(
PHARM_PAT_REC_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
PERSON_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
CENSUS_DATE date,
WARD_ID varchar(64),
WARD_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NAME varchar(128),
BED_ID varchar(64),
BED_NO varchar(64),
ATTENDING_DOC_ID varchar(64),
ATTENDING_DOC_NAME varchar(128),
NEWBORN_FLAG varchar(8),
ADMITTED_FLAG varchar(8),
ADMITTED_TO_WARD_FLAG varchar(8),
DISCHARGE_FLAG varchar(8),
IVF_FLAG varchar(8),
DDD_COUNT numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
INPATIENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_01_base
(
PHARM_PAT_REC_ID,
ENCOUNTER_ID,
PERSON_ID,
ENCOUNTER_TYPE_CODE,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CENSUS_DATE,
WARD_ID,
WARD_NAME,
DEPT_ID,
DEPT_NAME,
BED_ID,
BED_NO,
ATTENDING_DOC_ID,
ATTENDING_DOC_NAME,
NEWBORN_FLAG,
ADMITTED_FLAG,
ADMITTED_TO_WARD_FLAG,
DISCHARGE_FLAG,
IVF_FLAG,
DDD_COUNT,
DDD_UNIT_CODE,
INPATIENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
CAST(CAST(m.KEY_ID AS VARCHAR) || '_' || TO_CHAR(m.CENSUS_DATE,
     'YYYYMMDD') AS VARCHAR(64)) AS PHARM_PAT_REC_ID,
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
m.CENSUS_DATE AS CENSUS_DATE,
b.WARD_ID AS WARD_ID,
b.WARD_NAME AS WARD_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NAME AS DEPT_NAME,
b.BED_ID AS BED_ID,
CAST(ie.bed_no AS VARCHAR) AS BED_NO,
CAST(c.employee_id AS VARCHAR) AS ATTENDING_DOC_ID,
doc.employee_name AS ATTENDING_DOC_NAME,
CASE 
WHEN ie.mother_encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS NEWBORN_FLAG,
CASE 
WHEN m.CENSUS_DATE = CAST(ie.admitted_at AS DATE) 
THEN '98175' 
ELSE '98176' 
END AS ADMITTED_FLAG,
CASE 
WHEN m.CENSUS_DATE = CAST(ie.admitted_to_ward_at AS DATE) 
THEN '98175' 
ELSE '98176' 
END AS ADMITTED_TO_WARD_FLAG,
CASE 
WHEN m.CENSUS_DATE = CAST(ie.discharged_from_hospital_at AS DATE) 
THEN '98175' 
ELSE '98176' 
END AS DISCHARGE_FLAG,
COALESCE(g.IVF_FLAG,
     '98176') AS IVF_FLAG,
COALESCE(g.DDD_COUNT,
     CAST(0 AS numeric(16,
     4))) AS DDD_COUNT,
g.DDD_UNIT_CODE AS DDD_UNIT_CODE,
CAST(ie.inpatient_status AS VARCHAR) AS INPATIENT_STATUS,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
ie.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_pat_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.KEY_ID
AND ie.is_del = 0
LEFT JOIN tmp.tmp_pharm_qctag_pat_rec_02_bt b
ON b.KEY_ID = m.KEY_ID
AND b.CENSUS_DATE = m.CENSUS_DATE
LEFT JOIN tmp.tmp_pharm_qctag_pat_rec_02_drug g
ON g.KEY_ID = m.KEY_ID
AND g.CENSUS_DATE = m.CENSUS_DATE
LEFT JOIN ods_win60.INPATIENT_PARTICIPANT c
ON ie.encounter_id=c.encounter_id
AND ie.hospital_soid = c.hospital_soid
and c.inpat_participant_type_code='1000096' --主治医师
LEFT JOIN ods_win60.employee_info doc
ON doc.employee_id = c.employee_id
AND doc.hospital_soid = c.hospital_soid
AND doc.is_del = 0
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_01_base_key ON tmp.tmp_pharm_qctag_pat_rec_01_base(PHARM_PAT_REC_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_99_final
(
PHARM_PAT_REC_ID varchar(64),
REC_DATE timestamp,
PERSON_ID varchar(64),
NEWBORN_FLAG varchar(8),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
CENSUS_DATE timestamp,
ADMITTED_FLAG varchar(8),
ADMITTED_TO_WARD_FLAG varchar(8),
DISCHARGE_FLAG varchar(8),
WARD_ID varchar(64),
WARD_NO varchar(32),
WARD_NAME varchar(64),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ATTENDING_DOC_BY_ID varchar(64),
ATTENDING_DOC_BY_NO varchar(64),
ATTENDING_DOC_BY_NAME varchar(128),
BED_ID varchar(64),
BED_NO varchar(32),
IVF_FLAG varchar(8),
IVF_VOLUME_ML numeric(9,
    2),
DDD_VALUE numeric(16,
    4),
DDD_UNIT_CODE varchar(64),
DDD_UNIT_NO varchar(64),
DDD_UNIT_DESC varchar(128),
DDD_COUNT numeric(16,
    4),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_99_final
(
PHARM_PAT_REC_ID,
REC_DATE,
PERSON_ID,
NEWBORN_FLAG,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
CENSUS_DATE,
ADMITTED_FLAG,
ADMITTED_TO_WARD_FLAG,
DISCHARGE_FLAG,
WARD_ID,
WARD_NO,
WARD_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATTENDING_DOC_BY_ID,
ATTENDING_DOC_BY_NO,
ATTENDING_DOC_BY_NAME,
BED_ID,
BED_NO,
IVF_FLAG,
IVF_VOLUME_ML,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
CURRENT_STATUS,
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
b.PHARM_PAT_REC_ID AS PHARM_PAT_REC_ID,
CAST(b.CENSUS_DATE AS timestamp) AS REC_DATE,
b.PERSON_ID AS PERSON_ID,
b.NEWBORN_FLAG AS NEWBORN_FLAG,
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(b.CENSUS_DATE AS timestamp) AS CENSUS_DATE,
b.ADMITTED_FLAG AS ADMITTED_FLAG,
b.ADMITTED_TO_WARD_FLAG AS ADMITTED_TO_WARD_FLAG,
b.DISCHARGE_FLAG AS DISCHARGE_FLAG,
b.WARD_ID AS WARD_ID,
b.WARD_ID AS WARD_NO,
b.WARD_NAME AS WARD_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_ID AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.ATTENDING_DOC_ID AS ATTENDING_DOC_BY_ID,
b.ATTENDING_DOC_ID AS ATTENDING_DOC_BY_NO,
b.ATTENDING_DOC_NAME AS ATTENDING_DOC_BY_NAME,
b.BED_ID AS BED_ID,
b.BED_NO AS BED_NO,
b.IVF_FLAG AS IVF_FLAG,
CAST(0 AS numeric(9,
     2)) AS IVF_VOLUME_ML,
CAST(0 AS numeric(16,
     4)) AS DDD_VALUE,
b.DDD_UNIT_CODE AS DDD_UNIT_CODE,
b.DDD_UNIT_CODE AS DDD_UNIT_NO,
COALESCE(dd_vs.value_desc,
     b.DDD_UNIT_CODE) AS DDD_UNIT_DESC,
b.DDD_COUNT AS DDD_COUNT,
b.INPATIENT_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_pat_rec_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set dd_vs
ON CAST(b.DDD_UNIT_CODE AS VARCHAR) = dd_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_99_final_key ON tmp.tmp_pharm_qctag_pat_rec_99_final(PHARM_PAT_REC_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_PAT_REC t
USING tmp.tmp_pharm_qctag_pat_rec_99_final f
WHERE
t.PHARM_PAT_REC_ID = f.PHARM_PAT_REC_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
DELETE 
FROM public.PHARM_QCTAG_PAT_REC t
USING tmp.tmp_pharm_qctag_pat_rec_99_final f
WHERE
t.PHARM_PAT_REC_ID = f.PHARM_PAT_REC_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_PAT_REC
(
PHARM_PAT_REC_ID,
REC_DATE,
PERSON_ID,
NEWBORN_FLAG,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
CENSUS_DATE,
ADMITTED_FLAG,
ADMITTED_TO_WARD_FLAG,
DISCHARGE_FLAG,
WARD_ID,
WARD_NO,
WARD_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATTENDING_DOC_BY_ID,
ATTENDING_DOC_BY_NO,
ATTENDING_DOC_BY_NAME,
BED_ID,
BED_NO,
IVF_FLAG,
IVF_VOLUME_ML,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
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
f.PHARM_PAT_REC_ID,
f.REC_DATE,
f.PERSON_ID,
f.NEWBORN_FLAG,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.CENSUS_DATE,
f.ADMITTED_FLAG,
f.ADMITTED_TO_WARD_FLAG,
f.DISCHARGE_FLAG,
f.WARD_ID,
f.WARD_NO,
f.WARD_NAME,
f.DEPT_ID,
f.DEPT_NO,
f.DEPT_NAME,
f.ATTENDING_DOC_BY_ID,
f.ATTENDING_DOC_BY_NO,
f.ATTENDING_DOC_BY_NAME,
f.BED_ID,
f.BED_NO,
f.IVF_FLAG,
f.IVF_VOLUME_ML,
f.DDD_VALUE,
f.DDD_UNIT_CODE,
f.DDD_UNIT_NO,
f.DDD_UNIT_DESC,
f.DDD_COUNT,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT ,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
clock_timestamp() AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_pharm_qctag_pat_rec_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_bt;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_drug;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_main;
```

