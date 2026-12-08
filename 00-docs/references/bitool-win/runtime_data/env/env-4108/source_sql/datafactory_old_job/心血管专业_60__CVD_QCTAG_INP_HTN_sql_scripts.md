# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254158 - CVD_QCTAG_INP_HTN_60)

目标表：PUBLIC.CVD_QCTAG_INP_HTN


```sql
-- 医技来源调整：参照 DataFactory 历史版本 v4（2026-11-17 18:05:18）的 public 报告表及字段映射
-- 保留本地其他业务条件、统计窗口、标签和目标落地逻辑，报告明细按 medtech_rpt_id + sys_soid + hospital_soid 关联
-- public 报告与明细分别捕获 local_table_created_at 增量，不对增量捕获过滤逻辑删除
-- ============================================================
-- CVD_QCTAG_INP_HTN 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_HTN
-- 源库: ods_win60 + public.medtech_ris_report / medtech_ris_report_result + public.medtech_lis_report / medtech_lis_report_result
-- 目标库: public
-- 规则: 主临时表捕获 ODS lake_modified_at 及 public 医技报告 local_table_created_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列 Q104/Q107=HTN_FLAG，Q103=ABPM_FLAG，Q106=CV_RISK_FLAG，Q109=RENIN_ALD_FLAG，Q110/Q113=PA_FLAG，Q112=CONFIRM_TEST_FLAG
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_HTN（45 列，主键 ENCOUNTER_ID + SYS_SOID + HOSP_SCOPE_SOID）
-- 差异登记: 见 CVD_QCTAG_INP_HTN_60_覆盖与验证报告.md 第 6 节
-- ============================================================
BEGIN;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_00_person;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_00_person
(
PERSON_ID_TEXT varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_00_person
(
PERSON_ID_TEXT
)
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_TEXT
FROM public.medtech_lis_report report
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id IS NOT NULL
UNION
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_TEXT
FROM public.medtech_lis_report report
INNER JOIN public.medtech_lis_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id IS NOT NULL
UNION
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_TEXT
FROM public.medtech_ris_report report
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id IS NOT NULL
UNION
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_TEXT
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id IS NOT NULL;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_00_person
ON tmp.tmp_cvd_qctag_inp_htn_00_person (PERSON_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_00_key
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_patient_enc_diagnosis dx
INNER JOIN ods_win60.inpatient_encounter ie
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_cli_order o
INNER JOIN ods_win60.inp_cli_order_item oi
ON o.cli_order_id = oi.cli_order_id
AND o.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
WHERE
(
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inpatient_participant ip
INNER JOIN ods_win60.employee_info emp
ON emp.employee_id = ip.employee_id
AND emp.hospital_soid = ip.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
WHERE
(
ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.organization od
ON ie.adm_dept_id = od.org_id
AND ie.hospital_soid = od.hospital_soid
WHERE od.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie
WHERE EXISTS
(
SELECT 1
FROM tmp.tmp_cvd_qctag_inp_htn_00_person pchg
WHERE CAST(ie.person_id AS VARCHAR) = pchg.PERSON_ID_TEXT
)
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_00_key
ON tmp.tmp_cvd_qctag_inp_htn_00_key (ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_htn_00_key k
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_main
ON tmp.tmp_cvd_qctag_inp_htn_main (ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_01_org
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_01_org
ON tmp.tmp_cvd_qctag_inp_htn_01_org (ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_02_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
DIAGNOSIS_NO varchar(512),
DIAGNOSIS_NAME varchar(512),
PRIMARY_DIAG_RN integer,
HTN_HIT smallint,
PA_HIT smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_02_dx
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
DIAGNOSIS_NO,
DIAGNOSIS_NAME,
PRIMARY_DIAG_RN,
HTN_HIT,
PA_HIT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(dx.diagnosis_no AS VARCHAR(512)) AS DIAGNOSIS_NO,
CAST(dx.diagnosis_desc AS VARCHAR(512)) AS DIAGNOSIS_NAME,
ROW_NUMBER() OVER (
PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY
CASE 
WHEN dx.diagnosis_pri_sec_code = 98451 
THEN 0 
ELSE 1 
END,
dx.seq_no,
dx.diagnosis_no
) AS PRIMARY_DIAG_RN,
CAST(
CASE
WHEN (
dx.diagnosis_no LIKE 'I10%'
OR dx.diagnosis_no LIKE 'I11%'
OR dx.diagnosis_no LIKE 'I12%'
OR dx.diagnosis_no LIKE 'I13%'
OR dx.diagnosis_no LIKE 'I15%'
OR dx.diagnosis_desc LIKE '%高血压%'
) 
THEN 1
ELSE 0
END AS SMALLINT
) AS HTN_HIT,
CAST(
CASE
WHEN (
dx.diagnosis_no LIKE 'E26%'
OR dx.diagnosis_desc LIKE '原发性醛固酮增多症%'
) 
THEN 1
ELSE 0
END AS SMALLINT
) AS PA_HIT
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
WHERE dx.is_del = 0
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_02_dx
ON tmp.tmp_cvd_qctag_inp_htn_02_dx (ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_02b_primary_diag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_02b_primary_diag
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_02b_primary_diag
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT
d.ENCOUNTER_ID AS ENCOUNTER_ID,
d.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(d.DIAGNOSIS_NO AS VARCHAR(64)) AS PRIMARY_DIAG_NO,
CAST(d.DIAGNOSIS_NAME AS VARCHAR(128)) AS PRIMARY_DIAG_NAME
FROM tmp.tmp_cvd_qctag_inp_htn_02_dx d
WHERE d.PRIMARY_DIAG_RN = 1
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_02b_primary_diag
ON tmp.tmp_cvd_qctag_inp_htn_02b_primary_diag (ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_02c_dx_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_02c_dx_flag
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HAS_HTN smallint,
HAS_PA smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_02c_dx_flag
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
HAS_HTN,
HAS_PA
)
SELECT
d.ENCOUNTER_ID AS ENCOUNTER_ID,
d.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(MAX(d.HTN_HIT) AS SMALLINT) AS HAS_HTN,
CAST(MAX(d.PA_HIT) AS SMALLINT) AS HAS_PA
FROM tmp.tmp_cvd_qctag_inp_htn_02_dx d
GROUP BY
d.ENCOUNTER_ID,
d.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_02c_dx_flag
ON tmp.tmp_cvd_qctag_inp_htn_02c_dx_flag (ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_03_attending;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_03_attending
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
ATTENDING_RN integer
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_03_attending
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
ATTENDING_RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
CAST(emp.employee_no AS VARCHAR) AS ATTENDING_DOCTOR_NO,
CAST(emp.employee_name AS VARCHAR) AS ATTENDING_DOCTOR_NAME,
ROW_NUMBER() OVER (
PARTITION BY ip.encounter_id,
     ip.hospital_soid
ORDER BY ip.inpat_participant_id DESC
) AS ATTENDING_RN
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN ods_win60.inpatient_participant ip
ON m.ENCOUNTER_ID = ip.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ip.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
AND ip.hospital_soid = emp.hospital_soid
WHERE ip.is_del = 0
AND ip.inpat_participant_type_code = 1000096
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_03_attending
ON tmp.tmp_cvd_qctag_inp_htn_03_attending (ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_04_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_04_base
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PERSON_ID_TEXT varchar(64),
ADMITTED_AT_SRC timestamp,
DISCHARGED_AT_SRC timestamp,
STAT_WINDOW_MATCH smallint,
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
RECORD_AT timestamp,
ADMIT_AT timestamp,
ADMIT_DEPT_ID varchar(64),
ADMIT_DEPT_NO varchar(32),
ADMIT_DEPT_NAME varchar(64),
DISCHARGE_AT timestamp,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
CURRENT_STATUS varchar(64),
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
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_04_base
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
PERSON_ID_TEXT,
ADMITTED_AT_SRC,
DISCHARGED_AT_SRC,
STAT_WINDOW_MATCH,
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
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID_TEXT,
ie.admitted_at AS ADMITTED_AT_SRC,
ie.discharged_at AS DISCHARGED_AT_SRC,
CAST(
CASE
WHEN ie.discharged_from_hospital_at >= TIMESTAMP '2026-01-01 00:00:00'
AND ie.discharged_from_hospital_at < TIMESTAMP '2027-01-01 00:00:00' 
THEN 1
ELSE 0
END AS SMALLINT
) AS STAT_WINDOW_MATCH,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(et.value_no AS VARCHAR) AS ENCOUNTER_TYPE_NO,
CAST(et.value_desc AS VARCHAR) AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
CAST(ie.full_name AS VARCHAR) AS FULL_NAME,
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
CAST(gender_vs.value_no AS VARCHAR) AS GENDER_NO,
CAST(gender_vs.value_desc AS VARCHAR) AS GENDER_NAME,
ie.first_admitted_to_ward_at AS RECORD_AT,
ie.first_admitted_to_ward_at AS ADMIT_AT,
CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
CAST(ad.org_no AS VARCHAR(32)) AS ADMIT_DEPT_NO,
CAST(ad.org_name AS VARCHAR(64)) AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
CAST(ie.current_dept_no AS VARCHAR(32)) AS DISCH_DEPT_NO,
CAST(ie.current_dept_name AS VARCHAR(64)) AS DISCH_DEPT_NAME,
att.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
att.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
att.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
pd.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
pd.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
'1' AS CURRENT_STATUS,
og.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
og.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
og.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
og.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(
CASE
WHEN COALESCE(ie.is_del,
     0) <> 0 
OR COALESCE(ie.lake_del_flag,
     0) <> 0 
THEN 1
ELSE 0
END AS SMALLINT
) AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_02b_primary_diag pd
ON m.ENCOUNTER_ID = pd.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = pd.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_03_attending att
ON m.ENCOUNTER_ID = att.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = att.SOURCE_HOSPITAL_SOID
AND att.ATTENDING_RN = 1
LEFT JOIN ods_win60.organization ad
ON ie.adm_dept_id = ad.org_id
AND ie.hospital_soid = ad.hospital_soid
AND ad.is_del = 0
LEFT JOIN public.value_set et
ON CAST(ie.encounter_type_code AS VARCHAR) = et.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_04_base
ON tmp.tmp_cvd_qctag_inp_htn_04_base (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_05_ris_rows;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_05_ris_rows
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
EXAM_AT timestamp,
EXAM_ITEM_NAME varchar(256)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_05_ris_rows
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
EXAM_AT,
EXAM_ITEM_NAME
)
SELECT DISTINCT
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
report.inspection_at AS EXAM_AT,
CAST(result.exam_item_name AS VARCHAR(256)) AS EXAM_ITEM_NAME
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_04_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID
INNER JOIN public.medtech_ris_report report
ON report.person_id = b.PERSON_ID_TEXT
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE report.person_id IS NOT NULL
AND report.inspection_at > b.ADMITTED_AT_SRC
AND (
report.inspection_at < b.DISCHARGED_AT_SRC
OR b.DISCHARGED_AT_SRC IS NULL
)
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_05_ris_rows
ON tmp.tmp_cvd_qctag_inp_htn_05_ris_rows (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_05b_abpm;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_05b_abpm
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HAS_ABPM smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_05b_abpm
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
HAS_ABPM
)
SELECT
rr.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
rr.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(
MAX(
CASE 
WHEN rr.EXAM_ITEM_NAME ILIKE '%动态血压监测%' 
THEN 1 
ELSE 0 
END) AS SMALLINT
) AS HAS_ABPM
FROM tmp.tmp_cvd_qctag_inp_htn_05_ris_rows rr
GROUP BY
rr.ENCOUNTER_ID_NATIVE,
rr.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_05b_abpm
ON tmp.tmp_cvd_qctag_inp_htn_05b_abpm (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_05c_cv_risk;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_05c_cv_risk
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
CV_RISK_ITEM_CNT integer
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_05c_cv_risk
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
CV_RISK_ITEM_CNT
)
SELECT
rr.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
rr.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(
COALESCE(SUM(
CASE 
WHEN rr.EXAM_ITEM_NAME LIKE '%心脏%' 
THEN 1 
ELSE 0 
END),
     0)
+ COALESCE(SUM(
CASE 
WHEN rr.EXAM_ITEM_NAME LIKE '%肾脏%' 
THEN 1 
ELSE 0 
END),
     0)
+ COALESCE(SUM(
CASE 
WHEN rr.EXAM_ITEM_NAME LIKE '%血管%' 
THEN 1 
ELSE 0 
END),
     0)
+ COALESCE(SUM(
CASE 
WHEN rr.EXAM_ITEM_NAME LIKE '%眼底%' 
THEN 1 
ELSE 0 
END),
     0)
AS INTEGER
) AS CV_RISK_ITEM_CNT
FROM tmp.tmp_cvd_qctag_inp_htn_05_ris_rows rr
GROUP BY
rr.ENCOUNTER_ID_NATIVE,
rr.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_05c_cv_risk
ON tmp.tmp_cvd_qctag_inp_htn_05c_cv_risk (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_06_lis_ra;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_06_lis_ra
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
LIS_EVENT_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_06_lis_ra
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
LIS_EVENT_AT
)
SELECT DISTINCT
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
report.inspection_at AS LIS_EVENT_AT
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_04_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID
INNER JOIN public.medtech_lis_report report
ON report.person_id = b.PERSON_ID_TEXT
INNER JOIN public.medtech_lis_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE report.is_del = 0
AND result.is_del = 0
AND (
result.labtest_index_name LIKE '%肾素%'
OR result.labtest_index_name LIKE '%醛固酮%'
)
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_06_lis_ra
ON tmp.tmp_cvd_qctag_inp_htn_06_lis_ra (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_07_washout;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_07_washout
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
DRUG_INTERVAL_DAYS integer,
TERMINATED_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_07_washout
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
DRUG_INTERVAL_DAYS,
TERMINATED_AT
)
SELECT DISTINCT
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
14 AS DRUG_INTERVAL_DAYS,
o.terminated_at AS TERMINATED_AT
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_04_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = b.ENCOUNTER_ID_NATIVE
AND oi.hospital_soid = b.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = oi.cli_order_id
AND o.hospital_soid = oi.hospital_soid
WHERE o.is_del = 0
AND oi.is_del = 0
AND o.cli_order_status != 98440
AND (
oi.order_item_content ILIKE '%贝那普利%'
OR oi.order_item_content ILIKE '%卡托普利%'
OR oi.order_item_content ILIKE '%依那普利%'
OR oi.order_item_content ILIKE '%福辛普利%'
OR oi.order_item_content ILIKE '%赖诺普利%'
OR oi.order_item_content ILIKE '%莫昔普利%'
OR oi.order_item_content ILIKE '%培哚普利%'
OR oi.order_item_content ILIKE '%喹那普利%'
OR oi.order_item_content ILIKE '%雷米普利%'
OR oi.order_item_content ILIKE '%群多普利%'
OR oi.order_item_content ILIKE '%氯沙坦%'
OR oi.order_item_content ILIKE '%缬沙坦%'
OR oi.order_item_content ILIKE '%厄贝沙坦%'
OR oi.order_item_content ILIKE '%坎地沙坦%'
OR oi.order_item_content ILIKE '%替米沙坦%'
OR oi.order_item_content ILIKE '%奥美沙坦%'
OR oi.order_item_content ILIKE '%阿齐沙坦%'
OR oi.order_item_content ILIKE '%依普沙坦%'
)
UNION
SELECT DISTINCT
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
28 AS DRUG_INTERVAL_DAYS,
o.terminated_at AS TERMINATED_AT
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_04_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = b.ENCOUNTER_ID_NATIVE
AND oi.hospital_soid = b.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = oi.cli_order_id
AND o.hospital_soid = oi.hospital_soid
WHERE o.is_del = 0
AND oi.is_del = 0
AND o.cli_order_status != 98440
AND (
oi.order_item_content ILIKE '%呋塞米%'
OR oi.order_item_content ILIKE '%托拉塞米%'
OR oi.order_item_content ILIKE '%布美他尼%'
OR oi.order_item_content ILIKE '%氢氯噻嗪%'
OR oi.order_item_content ILIKE '%苄氟噻嗪%'
OR oi.order_item_content ILIKE '%氯噻酮%'
OR oi.order_item_content ILIKE '%吲达帕胺%'
OR oi.order_item_content ILIKE '%美托拉宗%'
OR oi.order_item_content ILIKE '%复方甘草酸苷%'
OR oi.order_item_content ILIKE '%复方甘草片%'
)
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_07_washout
ON tmp.tmp_cvd_qctag_inp_htn_07_washout (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_07b_washout_hit;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_07b_washout_hit
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
LIS_EVENT_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_07b_washout_hit
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
LIS_EVENT_AT
)
SELECT DISTINCT
ra.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
ra.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
ra.LIS_EVENT_AT AS LIS_EVENT_AT
FROM tmp.tmp_cvd_qctag_inp_htn_06_lis_ra ra
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_07_washout w
ON ra.ENCOUNTER_ID_NATIVE = w.ENCOUNTER_ID_NATIVE
AND ra.SOURCE_HOSPITAL_SOID = w.SOURCE_HOSPITAL_SOID
WHERE
(
w.DRUG_INTERVAL_DAYS = 14
AND ra.LIS_EVENT_AT - w.TERMINATED_AT <= INTERVAL '14 days'
)
OR
(
w.DRUG_INTERVAL_DAYS = 28
AND ra.LIS_EVENT_AT - w.TERMINATED_AT <= INTERVAL '28 days'
)
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_07b_washout_hit
ON tmp.tmp_cvd_qctag_inp_htn_07b_washout_hit (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID,
     LIS_EVENT_AT);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_08_renin_ald;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_08_renin_ald
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HAS_RENIN_ALD smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_08_renin_ald
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
HAS_RENIN_ALD
)
SELECT
ra.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
ra.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(
MAX(
CASE 
WHEN h.ENCOUNTER_ID_NATIVE IS NULL 
THEN 1 
ELSE 0 
END) AS SMALLINT
) AS HAS_RENIN_ALD
FROM tmp.tmp_cvd_qctag_inp_htn_06_lis_ra ra
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_07b_washout_hit h
ON ra.ENCOUNTER_ID_NATIVE = h.ENCOUNTER_ID_NATIVE
AND ra.SOURCE_HOSPITAL_SOID = h.SOURCE_HOSPITAL_SOID
AND ra.LIS_EVENT_AT = h.LIS_EVENT_AT
GROUP BY
ra.ENCOUNTER_ID_NATIVE,
ra.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_08_renin_ald
ON tmp.tmp_cvd_qctag_inp_htn_08_renin_ald (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_09_confirm_test;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_09_confirm_test
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HAS_CONFIRM_TEST smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_09_confirm_test
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
HAS_CONFIRM_TEST
)
SELECT
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(
MAX(
CASE
WHEN (
oi.order_item_content ILIKE '%卡托普利%试验%'
OR oi.order_item_content ILIKE '%卡托普利激发%'
OR oi.order_item_content ILIKE '%生理盐水%试验%'
OR oi.order_item_content ILIKE '%生理盐水%输注%'
OR oi.order_item_content ILIKE '%盐水%负荷%'
OR oi.order_item_content ILIKE '%口服高钠饮食%'
OR oi.order_item_content ILIKE '%高钠饮食%试验%'
OR oi.order_item_content ILIKE '%氟氢可的松%试验%'
) 
THEN 1
ELSE 0
END
) AS SMALLINT
) AS HAS_CONFIRM_TEST
FROM tmp.tmp_cvd_qctag_inp_htn_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_04_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = b.ENCOUNTER_ID_NATIVE
AND oi.hospital_soid = b.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order o
ON o.cli_order_id = oi.cli_order_id
AND o.hospital_soid = oi.hospital_soid
WHERE o.is_del = 0
AND oi.is_del = 0
AND o.cli_order_status != 98440
GROUP BY
b.ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_09_confirm_test
ON tmp.tmp_cvd_qctag_inp_htn_09_confirm_test (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_10_flags;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_10_flags
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HTN_FLAG varchar(8),
PA_FLAG varchar(8),
ABPM_FLAG varchar(8),
CV_RISK_FLAG varchar(8),
RENIN_ALD_FLAG varchar(8),
CONFIRM_TEST_FLAG varchar(8),
COHORT_MATCH smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_10_flags
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
HTN_FLAG,
PA_FLAG,
ABPM_FLAG,
CV_RISK_FLAG,
RENIN_ALD_FLAG,
CONFIRM_TEST_FLAG,
COHORT_MATCH
)
SELECT
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CASE
WHEN b.STAT_WINDOW_MATCH = 1 
AND COALESCE(dx.HAS_HTN,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS HTN_FLAG,
CASE
WHEN b.STAT_WINDOW_MATCH = 1 
AND COALESCE(dx.HAS_PA,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS PA_FLAG,
CASE
WHEN b.STAT_WINDOW_MATCH = 1 
AND COALESCE(dx.HAS_HTN,
     0) = 1 
AND COALESCE(ab.HAS_ABPM,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS ABPM_FLAG,
CASE
WHEN b.STAT_WINDOW_MATCH = 1 
AND COALESCE(dx.HAS_HTN,
     0) = 1 
AND COALESCE(cr.CV_RISK_ITEM_CNT,
     0) >= 2 
THEN '98175'
ELSE '98176'
END AS CV_RISK_FLAG,
CASE
WHEN b.STAT_WINDOW_MATCH = 1 
AND COALESCE(dx.HAS_PA,
     0) = 1 
AND COALESCE(ra.HAS_RENIN_ALD,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS RENIN_ALD_FLAG,
CASE
WHEN b.STAT_WINDOW_MATCH = 1 
AND COALESCE(dx.HAS_PA,
     0) = 1 
AND COALESCE(ct.HAS_CONFIRM_TEST,
     0) = 1 
THEN '98175'
ELSE '98176'
END AS CONFIRM_TEST_FLAG,
CAST(
CASE
WHEN b.STAT_WINDOW_MATCH = 1
AND (COALESCE(dx.HAS_HTN,
     0) = 1 
OR COALESCE(dx.HAS_PA,
     0) = 1) 
THEN 1
ELSE 0
END AS SMALLINT
) AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_htn_04_base b
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_02c_dx_flag dx
ON b.ENCOUNTER_ID_NATIVE = dx.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_05b_abpm ab
ON b.ENCOUNTER_ID_NATIVE = ab.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ab.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_05c_cv_risk cr
ON b.ENCOUNTER_ID_NATIVE = cr.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = cr.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_08_renin_ald ra
ON b.ENCOUNTER_ID_NATIVE = ra.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ra.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_htn_09_confirm_test ct
ON b.ENCOUNTER_ID_NATIVE = ct.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ct.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_10_flags
ON tmp.tmp_cvd_qctag_inp_htn_10_flags (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_htn_99_final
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
RECORD_AT timestamp,
ADMIT_AT timestamp,
ADMIT_DEPT_ID varchar(64),
ADMIT_DEPT_NO varchar(32),
ADMIT_DEPT_NAME varchar(64),
DISCHARGE_AT timestamp,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
HTN_FLAG varchar(8),
PA_FLAG varchar(8),
ABPM_FLAG varchar(8),
CV_RISK_FLAG varchar(8),
RENIN_ALD_FLAG varchar(8),
CONFIRM_TEST_FLAG varchar(8),
CURRENT_STATUS varchar(64),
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
LOCAL_TABLE_CREATED_AT varchar(64),
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
COHORT_MATCH smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_htn_99_final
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
HTN_FLAG,
PA_FLAG,
ABPM_FLAG,
CV_RISK_FLAG,
RENIN_ALD_FLAG,
CONFIRM_TEST_FLAG,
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
LOCAL_TABLE_CREATED_AT,
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
COHORT_MATCH
)
SELECT
CAST(b.ENCOUNTER_ID AS varchar(64)) AS ENCOUNTER_ID,
CAST(b.ENCOUNTER_TYPE_CODE AS varchar(64)) AS ENCOUNTER_TYPE_CODE,
CAST(b.ENCOUNTER_TYPE_NO AS varchar(64)) AS ENCOUNTER_TYPE_NO,
CAST(b.ENCOUNTER_TYPE_NAME AS varchar(128)) AS ENCOUNTER_TYPE_NAME,
CAST(b.PERSON_ID AS varchar(64)) AS PERSON_ID,
CAST(b.FULL_NAME AS varchar(128)) AS FULL_NAME,
CAST(b.BIRTH_DATE AS DATE) AS BIRTH_DATE,
CAST(b.GENDER_CODE AS varchar(64)) AS GENDER_CODE,
CAST(b.GENDER_NO AS varchar(64)) AS GENDER_NO,
CAST(b.GENDER_NAME AS varchar(128)) AS GENDER_NAME,
CAST(b.RECORD_AT AS timestamp) AS RECORD_AT,
CAST(b.ADMIT_AT AS timestamp) AS ADMIT_AT,
CAST(b.ADMIT_DEPT_ID AS varchar(64)) AS ADMIT_DEPT_ID,
CAST(b.ADMIT_DEPT_NO AS varchar(32)) AS ADMIT_DEPT_NO,
CAST(b.ADMIT_DEPT_NAME AS varchar(64)) AS ADMIT_DEPT_NAME,
CAST(b.DISCHARGE_AT AS timestamp) AS DISCHARGE_AT,
CAST(b.DISCH_DEPT_ID AS varchar(64)) AS DISCH_DEPT_ID,
CAST(b.DISCH_DEPT_NO AS varchar(32)) AS DISCH_DEPT_NO,
CAST(b.DISCH_DEPT_NAME AS varchar(64)) AS DISCH_DEPT_NAME,
CAST(b.ATTENDING_DOCTOR_ID AS varchar(64)) AS ATTENDING_DOCTOR_ID,
CAST(b.ATTENDING_DOCTOR_NO AS varchar(64)) AS ATTENDING_DOCTOR_NO,
CAST(b.ATTENDING_DOCTOR_NAME AS varchar(128)) AS ATTENDING_DOCTOR_NAME,
CAST(b.PRIMARY_DIAG_NO AS varchar(64)) AS PRIMARY_DIAG_NO,
CAST(b.PRIMARY_DIAG_NAME AS varchar(128)) AS PRIMARY_DIAG_NAME,
fl.HTN_FLAG AS HTN_FLAG,
fl.PA_FLAG AS PA_FLAG,
fl.ABPM_FLAG AS ABPM_FLAG,
fl.CV_RISK_FLAG AS CV_RISK_FLAG,
fl.RENIN_ALD_FLAG AS RENIN_ALD_FLAG,
fl.CONFIRM_TEST_FLAG AS CONFIRM_TEST_FLAG,
CAST(b.CURRENT_STATUS AS varchar(64)) AS CURRENT_STATUS,
CAST(b.HOSPITAL_AREA_ID AS varchar(64)) AS HOSPITAL_AREA_ID,
CAST(b.HOSPITAL_AREA_NO AS varchar(64)) AS HOSPITAL_AREA_NO,
CAST(b.HOSP_SCOPE_SOID AS varchar(64)) AS HOSP_SCOPE_SOID,
CAST(b.HOSPITAL_SOID AS varchar(64)) AS HOSPITAL_SOID,
CAST(b.SYS_SOID AS varchar(64)) AS SYS_SOID,
CAST(b.IS_DEL AS smallint) AS IS_DEL,
CAST(b.CREATED_AT AS timestamp) AS CREATED_AT,
CAST(b.MODIFIED_AT AS timestamp) AS MODIFIED_AT,
CAST(b.SYS_DATA_SOURCE AS varchar(32)) AS SYS_DATA_SOURCE,
CAST(b.IS_SYNC AS varchar(8)) AS IS_SYNC,
CAST(b.LOCAL_CREATED_AT AS timestamp) AS LOCAL_CREATED_AT,
CAST(b.LOCAL_MODIFIED_AT AS timestamp) AS LOCAL_MODIFIED_AT,
CAST(b.SOURCE_TABLE_CREATED_AT AS varchar(64)) AS SOURCE_TABLE_CREATED_AT,
CAST(b.LOCAL_TABLE_CREATED_AT AS varchar(64)) AS LOCAL_TABLE_CREATED_AT,
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
fl.COHORT_MATCH AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_htn_04_base b
INNER JOIN tmp.tmp_cvd_qctag_inp_htn_10_flags fl
ON b.ENCOUNTER_ID_NATIVE = fl.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = fl.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_tmp_cvd_qctag_inp_htn_99_final
ON tmp.tmp_cvd_qctag_inp_htn_99_final (ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DELETE 
FROM public.CVD_QCTAG_INP_HTN t
USING tmp.tmp_cvd_qctag_inp_htn_main m,
     tmp.tmp_cvd_qctag_inp_htn_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_HTN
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
HTN_FLAG,
PA_FLAG,
ABPM_FLAG,
CV_RISK_FLAG,
RENIN_ALD_FLAG,
CONFIRM_TEST_FLAG,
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
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码，术语 97746
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码，取公共值域 value_no
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称，取公共值域 value_desc
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码，术语 12535
f.GENDER_NO AS GENDER_NO,
     -- 性别编码，取公共值域 value_no
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称，取公共值域 value_desc
f.RECORD_AT AS RECORD_AT,
     -- 记录时间，沿用原脚本取入院时间
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间，取首次入病区时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室标识
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编码
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间，取出院离院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室标识，取当前科室
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编码，取当前科室
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称，取当前科室
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医生标识
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医生工号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主诊断编码，优先主要诊断标记 98451
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主诊断名称
f.HTN_FLAG AS HTN_FLAG,
     -- 高血压标志，98175 是 98176 否
f.PA_FLAG AS PA_FLAG,
     -- 原发性醛固酮增多症标志，98175 是 98176 否
f.ABPM_FLAG AS ABPM_FLAG,
     -- 住院期间动态血压监测完成标志，98175 是 98176 否
f.CV_RISK_FLAG AS CV_RISK_FLAG,
     -- 心血管风险评估完成标志，98175 是 98176 否
f.RENIN_ALD_FLAG AS RENIN_ALD_FLAG,
     -- 规范检测肾素醛固酮标志，98175 是 98176 否
f.CONFIRM_TEST_FLAG AS CONFIRM_TEST_FLAG,
     -- 确诊试验完成标志，98175 是 98176 否
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态，1 启用
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构 SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院 SOID 院区
f.SYS_SOID AS SYS_SOID,
     -- 系统 SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 数据来源系统
f.IS_SYNC AS IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表修改时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_cvd_qctag_inp_htn_99_final f
WHERE f.COHORT_MATCH = 1
AND f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_00_person;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_02_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_02b_primary_diag;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_02c_dx_flag;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_03_attending;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_04_base;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_05_ris_rows;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_05b_abpm;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_05c_cv_risk;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_06_lis_ra;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_07_washout;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_07b_washout_hit;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_08_renin_ald;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_09_confirm_test;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_10_flags;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_htn_99_final;
```

