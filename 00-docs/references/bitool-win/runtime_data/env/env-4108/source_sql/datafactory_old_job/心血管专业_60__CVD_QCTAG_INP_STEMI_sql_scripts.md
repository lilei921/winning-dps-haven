# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254165 - CVD_QCTAG_INP_STEMI_60)

目标表：PUBLIC.CVD_QCTAG_INP_STEMI


```sql
-- 医技来源调整：参照 DataFactory 历史版本 v8（2026-11-17 17:50:11）的 public 报告表及字段映射
-- 保留本地其他业务条件、统计窗口、标签和目标落地逻辑，报告明细按 medtech_rpt_id + sys_soid + hospital_soid 关联
-- public 报告与明细分别捕获 local_table_created_at 增量，不对增量捕获过滤逻辑删除
-- ============================================================
-- CVD_QCTAG_INP_STEMI 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_STEMI
-- 源库: ods_win60 + public.medtech_ris_report / medtech_ris_report_result
-- 目标库: public
-- 规则: 主临时表捕获 ODS lake_modified_at 及 public 医技报告 local_table_created_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：H7/H8/H10/H13/H25/H28/H31/H34/H37/H40/H43/H46/H49/H52
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_STEMI（68列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: 工作簿无SQL的14个字段不进入INSERT，保持目标列默认NULL，逐项见 CVD_QCTAG_INP_STEMI_60_覆盖与验证报告.md
-- ============================================================
BEGIN;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_00_key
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
FROM ods_win60.inp_patient_enc_diagnosis d
INNER JOIN ods_win60.inpatient_encounter ie
ON d.encounter_id = ie.encounter_id
AND d.hospital_soid = ie.hospital_soid
WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_cli_order o
INNER JOIN ods_win60.inpatient_encounter ie
ON o.encounter_id = ie.encounter_id
AND o.hospital_soid = ie.hospital_soid
WHERE o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_cli_order_item i
INNER JOIN ods_win60.inpatient_encounter ie
ON i.encounter_id = ie.encounter_id
AND i.hospital_soid = ie.hospital_soid
WHERE i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.outpatient_encounter a
INNER JOIN ods_win60.inpatient_encounter ie
ON a.person_id = ie.person_id
AND a.hospital_soid = ie.hospital_soid
WHERE a.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.admitted_at >= a.first_visited_at
AND ie.admitted_at < a.first_visited_at + INTERVAL '24 hours'
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.clinical_order_item c
INNER JOIN ods_win60.outpatient_encounter a
ON c.encounter_id = a.encounter_id
AND c.hospital_soid = a.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON a.person_id = ie.person_id
AND a.hospital_soid = ie.hospital_soid
WHERE c.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.admitted_at >= a.first_visited_at
AND ie.admitted_at < a.first_visited_at + INTERVAL '24 hours'
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inpatient_participant ip
INNER JOIN ods_win60.inpatient_encounter ie
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
WHERE ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.employee_info e
INNER JOIN ods_win60.inpatient_participant ip
ON e.employee_id = ip.employee_id
AND e.hospital_soid = ip.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
WHERE e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.organization ad
INNER JOIN ods_win60.inpatient_encounter ie
ON ad.org_id = ie.adm_dept_id
AND ad.hospital_soid = ie.hospital_soid
WHERE ad.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_emr_mahp mahp
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.person_id = ie.person_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM public.medtech_ris_report report
INNER JOIN ods_win60.outpatient_encounter a
ON report.encounter_id = CAST(a.encounter_id AS VARCHAR)
INNER JOIN ods_win60.inpatient_encounter ie
ON a.person_id = ie.person_id
AND a.hospital_soid = ie.hospital_soid
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.admitted_at >= a.first_visited_at
AND ie.admitted_at < a.first_visited_at + INTERVAL '24 hours'
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
INNER JOIN ods_win60.outpatient_encounter a
ON report.encounter_id = CAST(a.encounter_id AS VARCHAR)
INNER JOIN ods_win60.inpatient_encounter ie
ON a.person_id = ie.person_id
AND a.hospital_soid = ie.hospital_soid
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.admitted_at >= a.first_visited_at
AND ie.admitted_at < a.first_visited_at + INTERVAL '24 hours';
CREATE INDEX idx_cvd_qctag_inp_stemi_00_key ON tmp.tmp_cvd_qctag_inp_stemi_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_stemi_main ON tmp.tmp_cvd_qctag_inp_stemi_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_01_org
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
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
CREATE INDEX idx_cvd_qctag_inp_stemi_01_org ON tmp.tmp_cvd_qctag_inp_stemi_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_02_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_02_dx
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
RN
)
SELECT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID,
dx.diagnosis_no AS PRIMARY_DIAG_NO,
dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY dx.seq_no NULLS LAST,
     dx.lake_modified_at DESC NULLS LAST,
dx.patient_encounter_diagnosis_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE dx.is_del = 0
AND dx.diagnosis_pri_sec_code = 98451
;
CREATE INDEX idx_cvd_qctag_inp_stemi_02_dx ON tmp.tmp_cvd_qctag_inp_stemi_02_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_03_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_03_doc
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_03_doc
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
RN
)
SELECT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID,
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
emp.employee_no AS ATTENDING_DOCTOR_NO,
emp.employee_name AS ATTENDING_DOCTOR_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY ip.participant_at DESC NULLS LAST,
     ip.inpat_participant_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN ods_win60.inpatient_participant ip
ON m.ENCOUNTER_ID = ip.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ip.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
AND ip.hospital_soid = emp.hospital_soid
WHERE ip.is_del = 0
AND emp.is_del = 0
AND ip.inpat_participant_type_code = 1000096
;
CREATE INDEX idx_cvd_qctag_inp_stemi_03_doc ON tmp.tmp_cvd_qctag_inp_stemi_03_doc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_04_stemi_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_04_stemi_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
DIAGNOSIS_DATE timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_04_stemi_dx
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
DIAGNOSIS_DATE
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID,
dia.diagnosis_date AS DIAGNOSIS_DATE
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dia
ON m.ENCOUNTER_ID = dia.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dia.hospital_soid
WHERE dia.is_del = 0
AND dia.diagnosis_pri_sec_code = 98451
AND (   dia.diagnosis_no LIKE 'I21.0%'
OR dia.diagnosis_no LIKE 'I21.1%'
OR dia.diagnosis_no LIKE 'I21.2%'
OR dia.diagnosis_no LIKE 'I21.3%'
OR dia.diagnosis_no LIKE 'I21.9%')
;
CREATE INDEX idx_cvd_qctag_inp_stemi_04_stemi_dx ON tmp.tmp_cvd_qctag_inp_stemi_04_stemi_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_00_outp_raw;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_00_outp_raw
(
INPATIENT_ENCOUNTER_ID NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
OUTPATIENT_ENCOUNTER_ID NUMERIC(19,
    0),
FIRST_VISITED_AT timestamp,
ADMITTED_AT timestamp,
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_00_outp_raw
(
INPATIENT_ENCOUNTER_ID,
PERSON_ID,
SOURCE_HOSPITAL_SOID,
OUTPATIENT_ENCOUNTER_ID,
FIRST_VISITED_AT,
ADMITTED_AT,
RN
)
SELECT
ie.encounter_id AS INPATIENT_ENCOUNTER_ID,
a.person_id AS PERSON_ID,
a.hospital_soid AS SOURCE_HOSPITAL_SOID,
a.encounter_id AS OUTPATIENT_ENCOUNTER_ID,
a.first_visited_at AS FIRST_VISITED_AT,
ie.admitted_at AS ADMITTED_AT,
ROW_NUMBER() OVER (PARTITION BY a.person_id,
     a.hospital_soid
ORDER BY a.first_visited_at DESC,
     a.encounter_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN ods_win60.inpatient_encounter mie
ON m.ENCOUNTER_ID = mie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mie.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mie.person_id = ie.person_id
AND mie.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.outpatient_encounter a
ON a.person_id = ie.person_id
AND a.hospital_soid = ie.hospital_soid
WHERE ie.is_del = 0
AND ie.discharged_from_hospital_at >= TIMESTAMP '2026-01-01 00:00:00'
AND ie.discharged_from_hospital_at < TIMESTAMP '2027-01-01 00:00:00'
AND a.is_del = 0
AND a.person_id IS NOT NULL
AND ie.admitted_at >= a.first_visited_at
AND ie.admitted_at < a.first_visited_at + INTERVAL '24 hours'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_00_outp_raw ON tmp.tmp_cvd_qctag_inp_stemi_00_outp_raw(PERSON_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_05_last_outp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_05_last_outp
(
INPATIENT_ENCOUNTER_ID NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
OUTPATIENT_ENCOUNTER_ID NUMERIC(19,
    0),
FIRST_VISITED_AT timestamp,
ADMITTED_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_05_last_outp
(
INPATIENT_ENCOUNTER_ID,
PERSON_ID,
SOURCE_HOSPITAL_SOID,
OUTPATIENT_ENCOUNTER_ID,
FIRST_VISITED_AT,
ADMITTED_AT
)
SELECT DISTINCT
lo.INPATIENT_ENCOUNTER_ID,
lo.PERSON_ID,
lo.SOURCE_HOSPITAL_SOID,
lo.OUTPATIENT_ENCOUNTER_ID,
lo.FIRST_VISITED_AT,
lo.ADMITTED_AT
FROM tmp.tmp_cvd_qctag_inp_stemi_00_outp_raw lo
WHERE lo.RN = 1
;
CREATE INDEX idx_cvd_qctag_inp_stemi_05_last_outp ON tmp.tmp_cvd_qctag_inp_stemi_05_last_outp(INPATIENT_ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_06_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_06_cohort
(
INPATIENT_ENCOUNTER_ID NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
OUTPATIENT_ENCOUNTER_ID NUMERIC(19,
    0),
FIRST_VISITED_AT timestamp,
ADMITTED_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_06_cohort
(
INPATIENT_ENCOUNTER_ID,
PERSON_ID,
SOURCE_HOSPITAL_SOID,
OUTPATIENT_ENCOUNTER_ID,
FIRST_VISITED_AT,
ADMITTED_AT
)
SELECT DISTINCT
lo.INPATIENT_ENCOUNTER_ID,
lo.PERSON_ID,
lo.SOURCE_HOSPITAL_SOID,
lo.OUTPATIENT_ENCOUNTER_ID,
lo.FIRST_VISITED_AT,
lo.ADMITTED_AT
FROM tmp.tmp_cvd_qctag_inp_stemi_05_last_outp lo
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_04_stemi_dx d
ON lo.INPATIENT_ENCOUNTER_ID = d.ENCOUNTER_ID
AND lo.SOURCE_HOSPITAL_SOID = d.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_stemi_06_cohort ON tmp.tmp_cvd_qctag_inp_stemi_06_cohort(INPATIENT_ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_07_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_07_base
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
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
PRIMARY_DIAG_NAME varchar(256),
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
ARRIVAL_AT timestamp,
COHORT_MATCH smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_07_base
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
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
LOCAL_TABLE_CREATED_AT,
ARRIVAL_AT,
COHORT_MATCH
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
et.value_no AS ENCOUNTER_TYPE_NO,
et.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
ie.first_admitted_to_ward_at AS ADMIT_AT,
CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
ad.org_no AS ADMIT_DEPT_NO,
ad.org_name AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
ie.current_dept_no AS DISCH_DEPT_NO,
ie.current_dept_name AS DISCH_DEPT_NAME,
doc.ATTENDING_DOCTOR_ID,
doc.ATTENDING_DOCTOR_NO,
doc.ATTENDING_DOCTOR_NAME,
dx.PRIMARY_DIAG_NO,
dx.PRIMARY_DIAG_NAME,
'1' AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
og.HOSP_SCOPE_SOID,
og.HOSPITAL_SOID,
m.SYS_SOID,
CAST(
CASE 
WHEN COALESCE(ie.is_del,
     0) <> 0 
OR COALESCE(ie.lake_del_flag,
     0) <> 0 
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
lo.FIRST_VISITED_AT AS ARRIVAL_AT,
CAST(
CASE 
WHEN lo.INPATIENT_ENCOUNTER_ID IS NOT NULL 
THEN 1 
ELSE 0 
END AS SMALLINT) AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_stemi_02_dx dx
ON m.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
AND dx.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_stemi_03_doc doc
ON m.ENCOUNTER_ID = doc.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = doc.SOURCE_HOSPITAL_SOID
AND doc.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort lo
ON m.ENCOUNTER_ID = lo.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = lo.SOURCE_HOSPITAL_SOID
LEFT JOIN ods_win60.organization ad
ON ie.adm_dept_id = ad.org_id
AND ie.hospital_soid = ad.hospital_soid
AND ad.is_del = 0
LEFT JOIN public.value_set et
ON CAST(ie.encounter_type_code AS VARCHAR) = et.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
;
CREATE INDEX idx_cvd_qctag_inp_stemi_07_base ON tmp.tmp_cvd_qctag_inp_stemi_07_base(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q010_asp1h;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q010_asp1h
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q010_asp1h
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = c.INPATIENT_ENCOUNTER_ID
AND item.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND item.ORDER_ITEM_CONTENT ILIKE '%阿司匹林%'
AND item.created_at - c.ADMITTED_AT < INTERVAL '60 minutes'
UNION
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.clinical_order_item item
ON item.encounter_id = c.OUTPATIENT_ENCOUNTER_ID
AND item.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND item.CLI_ORDER_ITEM_CONTENT ILIKE '%阿司匹林%'
AND item.created_at - c.ADMITTED_AT < INTERVAL '60 minutes'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q010_asp1h ON tmp.tmp_cvd_qctag_inp_stemi_q010_asp1h(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q013_p2y12_1h;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q013_p2y12_1h
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q013_p2y12_1h
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = c.INPATIENT_ENCOUNTER_ID
AND item.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND (   item.ORDER_ITEM_CONTENT ILIKE '%氯吡格雷%'
OR item.ORDER_ITEM_CONTENT ILIKE '%替格瑞洛%'
OR item.ORDER_ITEM_CONTENT ILIKE '%普拉格雷%'
OR item.ORDER_ITEM_CONTENT ILIKE '%坎格瑞洛%'
OR item.ORDER_ITEM_CONTENT ILIKE '%噻氯匹定%')
AND item.created_at - c.ADMITTED_AT < INTERVAL '60 minutes'
UNION
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.clinical_order_item item
ON item.encounter_id = c.OUTPATIENT_ENCOUNTER_ID
AND item.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND (   item.CLI_ORDER_ITEM_CONTENT ILIKE '%氯吡格雷%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%替格瑞洛%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%普拉格雷%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%坎格瑞洛%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%噻氯匹定%')
AND item.created_at - c.ADMITTED_AT < INTERVAL '60 minutes'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q013_p2y12_1h ON tmp.tmp_cvd_qctag_inp_stemi_q013_p2y12_1h(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q025_bb24h;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q025_bb24h
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q025_bb24h
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = c.INPATIENT_ENCOUNTER_ID
AND item.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND (   item.ORDER_ITEM_CONTENT ILIKE '%美托洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%比索洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%阿替洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%奈必洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%醋丁洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%倍他洛尔%')
AND item.created_at - c.ADMITTED_AT < INTERVAL '24 hours'
UNION
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.clinical_order_item item
ON item.encounter_id = c.OUTPATIENT_ENCOUNTER_ID
AND item.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND (   item.CLI_ORDER_ITEM_CONTENT ILIKE '%美托洛尔%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%比索洛尔%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%阿替洛尔%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%奈必洛尔%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%醋丁洛尔%'
OR item.CLI_ORDER_ITEM_CONTENT ILIKE '%倍他洛尔%')
AND item.created_at - c.ADMITTED_AT < INTERVAL '24 hours'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q025_bb24h ON tmp.tmp_cvd_qctag_inp_stemi_q025_bb24h(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q007_ecg10;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q007_ecg10
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q007_ecg10
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN public.medtech_ris_report report
ON report.encounter_id = CAST(c.OUTPATIENT_ENCOUNTER_ID AS VARCHAR)
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE report.is_del = 0
AND report.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND report.encounter_type_no IN ('1',
     '2')
AND (   (result.exam_item_name ILIKE '%12导%' 
AND result.exam_item_name ILIKE '%心电图%')
OR (result.exam_item_name ILIKE '%15导%' 
AND result.exam_item_name ILIKE '%心电图%')
OR (result.exam_item_name ILIKE '%18导%' 
AND result.exam_item_name ILIKE '%心电图%')
OR result.exam_item_name ILIKE '%体表窦房结心电图%'
OR result.exam_item_name ILIKE '%床旁心电图%'
OR result.exam_item_name ILIKE '%心电图运动负荷试验%'
OR result.exam_item_name ILIKE '%心电图平板运动试验%'
OR result.exam_item_name ILIKE '%动态心电图%')
AND report.report_at - c.FIRST_VISITED_AT < INTERVAL '10 minutes'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q007_ecg10 ON tmp.tmp_cvd_qctag_inp_stemi_q007_ecg10(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q028_ucg;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q028_ucg
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q028_ucg
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN public.medtech_ris_report report
ON report.encounter_id = CAST(c.OUTPATIENT_ENCOUNTER_ID AS VARCHAR)
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE report.is_del = 0
AND report.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND report.encounter_type_no IN ('1',
     '2')
AND result.exam_item_name ILIKE '%超声心动%'
AND (   result.exam_findings ILIKE '%射血分数%'
OR result.exam_findings ILIKE '%LVEF%')
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q028_ucg ON tmp.tmp_cvd_qctag_inp_stemi_q028_ucg(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q_dc_med;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q_dc_med
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ASP_DC SMALLINT,
P2Y12_DC SMALLINT,
BB_DC SMALLINT,
STATIN_DC SMALLINT,
ACEI_DC SMALLINT,
ARB_DC SMALLINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q_dc_med
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ASP_DC,
P2Y12_DC,
BB_DC,
STATIN_DC,
ACEI_DC,
ARB_DC
)
SELECT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID,
MAX(
CASE 
WHEN item.ORDER_ITEM_CONTENT ILIKE '%阿司匹林%' 
THEN 1 
ELSE 0 
END) AS ASP_DC,
MAX(
CASE 
WHEN (   item.ORDER_ITEM_CONTENT ILIKE '%氯吡格雷%'
OR item.ORDER_ITEM_CONTENT ILIKE '%替格瑞洛%'
OR item.ORDER_ITEM_CONTENT ILIKE '%普拉格雷%'
OR item.ORDER_ITEM_CONTENT ILIKE '%坎格瑞洛%'
OR item.ORDER_ITEM_CONTENT ILIKE '%噻氯匹定%') 
THEN 1 
ELSE 0 
END) AS P2Y12_DC,
MAX(
CASE 
WHEN    item.ORDER_ITEM_CONTENT ILIKE '%美托洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%比索洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%阿替洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%奈必洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%醋丁洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE '%倍他洛尔%' 
THEN 1 
ELSE 0 
END) AS BB_DC,
MAX(
CASE 
WHEN    item.ORDER_ITEM_CONTENT ILIKE '%阿托伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE '%氟伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE '%洛伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE '%匹伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE '%普伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE '%瑞舒伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE '%辛伐他汀%' 
THEN 1 
ELSE 0 
END) AS STATIN_DC,
MAX(
CASE 
WHEN    item.ORDER_ITEM_CONTENT ILIKE '%贝那普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%卡托普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%依那普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%福辛普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%赖诺普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%莫昔普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%培哚普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%喹那普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%雷米普利%'
OR item.ORDER_ITEM_CONTENT ILIKE '%群多普利%' 
THEN 1 
ELSE 0 
END) AS ACEI_DC,
MAX(
CASE 
WHEN    item.ORDER_ITEM_CONTENT ILIKE '%氯沙坦%'
OR item.ORDER_ITEM_CONTENT ILIKE '%缬沙坦%'
OR item.ORDER_ITEM_CONTENT ILIKE '%厄贝沙坦%'
OR item.ORDER_ITEM_CONTENT ILIKE '%坎地沙坦%'
OR item.ORDER_ITEM_CONTENT ILIKE '%替米沙坦%'
OR item.ORDER_ITEM_CONTENT ILIKE '%奥美沙坦%'
OR item.ORDER_ITEM_CONTENT ILIKE '%阿齐沙坦%'
OR item.ORDER_ITEM_CONTENT ILIKE '%依普沙坦%' 
THEN 1 
ELSE 0 
END) AS ARB_DC
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order cli
ON cli.encounter_id = c.INPATIENT_ENCOUNTER_ID
AND cli.hospital_soid = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item item
ON item.cli_order_id = cli.cli_order_id
AND item.hospital_soid = cli.hospital_soid
AND item.encounter_id = c.INPATIENT_ENCOUNTER_ID
WHERE cli.cli_order_scenario_code = 399201295
AND cli.is_del = 0
AND item.is_del = 0
AND cli.cli_order_status <> 98440
GROUP BY
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q_dc_med ON tmp.tmp_cvd_qctag_inp_stemi_q_dc_med(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q046_death;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q046_death
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q046_death
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = c.INPATIENT_ENCOUNTER_ID
AND item.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND item.ORDER_ITEM_CONTENT ILIKE '%死亡%'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q046_death ON tmp.tmp_cvd_qctag_inp_stemi_q046_death(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q049_readmit;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q049_readmit
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q049_readmit
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_06_cohort c
ON m.ENCOUNTER_ID = c.INPATIENT_ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_emr_mahp mahp
ON mahp.person_id = c.PERSON_ID
WHERE mahp.re_in_hosp31_flag <> 2
AND c.ADMITTED_AT - mahp.discharged_time < INTERVAL '31 days'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q049_readmit ON tmp.tmp_cvd_qctag_inp_stemi_q049_readmit(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q052_dth30;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_q052_dth30
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_q052_dth30
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_stemi_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_04_stemi_dx d
ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = d.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = d.ENCOUNTER_ID
AND item.hospital_soid = d.SOURCE_HOSPITAL_SOID
WHERE item.is_del = 0
AND item.ORDER_ITEM_CONTENT ILIKE '%死亡%'
AND d.DIAGNOSIS_DATE - item.created_at < INTERVAL '30 days'
;
CREATE INDEX idx_cvd_qctag_inp_stemi_q052_dth30 ON tmp.tmp_cvd_qctag_inp_stemi_q052_dth30(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_99_final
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
STEMI_FLAG varchar(8),
STEMI_ECG10_FLAG varchar(8),
STEMI_ASP1H_FLAG varchar(8),
STEMI_P2Y12_1H_FLAG varchar(8),
STEMI_BB24H_FLAG varchar(8),
STEMI_UCG_FLAG varchar(8),
STEMI_ASP_DC_FLAG varchar(8),
STEMI_P2Y12_DC_FLAG varchar(8),
STEMI_BB_DC_FLAG varchar(8),
STEMI_STATIN_DC_FLAG varchar(8),
STEMI_ACEI_DC_FLAG varchar(8),
STEMI_ARB_DC_FLAG varchar(8),
DISCH_DEATH_FLAG varchar(8),
STEMI_30D_DEATH_FLAG varchar(8),
STEMI_30D_READMIT_FLAG varchar(8),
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
ARRIVAL_AT timestamp,
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
COHORT_MATCH SMALLINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_99_final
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
STEMI_FLAG,
STEMI_ECG10_FLAG,
STEMI_ASP1H_FLAG,
STEMI_P2Y12_1H_FLAG,
STEMI_BB24H_FLAG,
STEMI_UCG_FLAG,
STEMI_ASP_DC_FLAG,
STEMI_P2Y12_DC_FLAG,
STEMI_BB_DC_FLAG,
STEMI_STATIN_DC_FLAG,
STEMI_ACEI_DC_FLAG,
STEMI_ARB_DC_FLAG,
DISCH_DEATH_FLAG,
STEMI_30D_DEATH_FLAG,
STEMI_30D_READMIT_FLAG,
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
ARRIVAL_AT,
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
CAST(
CASE 
WHEN b.COHORT_MATCH = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q007_ecg10 q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_ECG10_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q010_asp1h q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_ASP1H_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q013_p2y12_1h q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_P2Y12_1H_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q025_bb24h q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_BB24H_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q028_ucg q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_UCG_FLAG,
CAST(
CASE 
WHEN COALESCE(dc.ASP_DC,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_ASP_DC_FLAG,
CAST(
CASE 
WHEN COALESCE(dc.P2Y12_DC,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_P2Y12_DC_FLAG,
CAST(
CASE 
WHEN COALESCE(dc.BB_DC,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_BB_DC_FLAG,
CAST(
CASE 
WHEN COALESCE(dc.STATIN_DC,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_STATIN_DC_FLAG,
CAST(
CASE 
WHEN COALESCE(dc.ACEI_DC,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_ACEI_DC_FLAG,
CAST(
CASE 
WHEN COALESCE(dc.ARB_DC,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_ARB_DC_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q046_death q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q052_dth30 q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STEMI_30D_DEATH_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_stemi_q049_readmit q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98176' 
ELSE '98175' 
END AS VARCHAR) AS STEMI_30D_READMIT_FLAG,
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
CAST(b.ARRIVAL_AT AS timestamp) AS ARRIVAL_AT,
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
b.COHORT_MATCH AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_stemi_07_base b
LEFT JOIN tmp.tmp_cvd_qctag_inp_stemi_q_dc_med dc
ON b.ENCOUNTER_ID_NATIVE = dc.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = dc.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_stemi_99_final ON tmp.tmp_cvd_qctag_inp_stemi_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DELETE 
FROM public.CVD_QCTAG_INP_STEMI t
USING tmp.tmp_cvd_qctag_inp_stemi_main m,
     tmp.tmp_cvd_qctag_inp_stemi_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_STEMI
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
STEMI_FLAG,
STEMI_ECG10_FLAG,
STEMI_ASP1H_FLAG,
STEMI_P2Y12_1H_FLAG,
STEMI_BB24H_FLAG,
STEMI_UCG_FLAG,
STEMI_ASP_DC_FLAG,
STEMI_P2Y12_DC_FLAG,
STEMI_BB_DC_FLAG,
STEMI_STATIN_DC_FLAG,
STEMI_ACEI_DC_FLAG,
STEMI_ARB_DC_FLAG,
DISCH_DEATH_FLAG,
STEMI_30D_DEATH_FLAG,
STEMI_30D_READMIT_FLAG,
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
ARRIVAL_AT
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
f.STEMI_FLAG AS STEMI_FLAG,
f.STEMI_ECG10_FLAG AS STEMI_ECG10_FLAG,
f.STEMI_ASP1H_FLAG AS STEMI_ASP1H_FLAG,
f.STEMI_P2Y12_1H_FLAG AS STEMI_P2Y12_1H_FLAG,
f.STEMI_BB24H_FLAG AS STEMI_BB24H_FLAG,
f.STEMI_UCG_FLAG AS STEMI_UCG_FLAG,
f.STEMI_ASP_DC_FLAG AS STEMI_ASP_DC_FLAG,
f.STEMI_P2Y12_DC_FLAG AS STEMI_P2Y12_DC_FLAG,
f.STEMI_BB_DC_FLAG AS STEMI_BB_DC_FLAG,
f.STEMI_STATIN_DC_FLAG AS STEMI_STATIN_DC_FLAG,
f.STEMI_ACEI_DC_FLAG AS STEMI_ACEI_DC_FLAG,
f.STEMI_ARB_DC_FLAG AS STEMI_ARB_DC_FLAG,
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
f.STEMI_30D_DEATH_FLAG AS STEMI_30D_DEATH_FLAG,
f.STEMI_30D_READMIT_FLAG AS STEMI_30D_READMIT_FLAG,
f.CURRENT_STATUS AS CURRENT_STATUS,
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT,
f.ARRIVAL_AT AS ARRIVAL_AT
FROM tmp.tmp_cvd_qctag_inp_stemi_99_final f
WHERE f.COHORT_MATCH = 1
AND f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_00_changed_raw;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_00_outp_raw;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_02_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_03_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_04_stemi_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_05_last_outp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_06_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_07_base;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q007_ecg10;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q010_asp1h;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q013_p2y12_1h;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q025_bb24h;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q028_ucg;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q_dc_med;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q046_death;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q049_readmit;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_q052_dth30;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_99_final;
```

