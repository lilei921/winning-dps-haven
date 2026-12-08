# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254162 - CVD_QCTAG_INP_PCI_60)

目标表：PUBLIC.CVD_QCTAG_INP_PCI


```sql
-- ============================================================
-- CVD_QCTAG_INP_PCI 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_PCI
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu；本脚本使用 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列: H268 H269 H271 H272 H274 H275 H277 H278 H280 H281 H283 H284 H287 H298 H299
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_PCI（61列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 未映射字段: 按 references/cvd-60-11131000-approved-exceptions.json 原授权保持目标默认NULL，不进入INSERT
--       SURGERY_AT / SURGERY_ID / SURGERY_NO / SURGERY_NAME / ONSET_AT / DEVICE_AT / STEMI_PPCI_FLAG
--       PCI_DTD_MIN / NSTE_ACS_FLAG / ONSET_12H_FLAG / PPCI_12H_FLAG / NSTE_RISK_FLAG / DEATH_AT
-- 口径提示1: H268/H271 原SQL的 ss1 内层子查询沿用外层 ss 的删除状态与操作码，本脚本按原样复现，未改为造影报告或残余狭窄口径
-- 口径提示2: H298 按原SQL使用 CS_NAME 优先、GOODS_NAME 兜底的名称匹配与处方数量求和，不代表真实植入耗材数量
-- 事务: 全部语句在同一事务内执行，任一步失败回滚
-- ============================================================
BEGIN;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_00_key
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main mm
INNER JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
WHERE mm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_operation op
INNER JOIN ods_win60.mahp_dmts_main mm
ON op.mahp_dmts_id = mm.mahp_dmts_id
INNER JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_diagnosis d
INNER JOIN ods_win60.mahp_dmts_main mm
ON d.mahp_dmts_id = mm.mahp_dmts_id
INNER JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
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
FROM ods_win60.inp_patient_enc_diagnosis dx
INNER JOIN ods_win60.inpatient_encounter ie
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
FROM ods_win60.inpatient_encounter ie
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_cvd_qctag_inp_pci_00_key ON tmp.tmp_cvd_qctag_inp_pci_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_pci_main ON tmp.tmp_cvd_qctag_inp_pci_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_01_org
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_main m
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
CREATE INDEX idx_cvd_qctag_inp_pci_01_org ON tmp.tmp_cvd_qctag_inp_pci_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_02_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_02_dx
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(dx.diagnosis_no AS VARCHAR(64)) AS PRIMARY_DIAG_NO,
CAST(dx.diagnosis_desc AS VARCHAR(128)) AS PRIMARY_DIAG_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY dx.seq_no NULLS LAST,
     dx.lake_modified_at DESC NULLS LAST,
dx.patient_encounter_diagnosis_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE dx.is_del = 0
AND dx.diagnosis_pri_sec_code = 98451
;
CREATE INDEX idx_cvd_qctag_inp_pci_02_dx ON tmp.tmp_cvd_qctag_inp_pci_02_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_03_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_03_doc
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
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_03_doc
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
CAST(emp.employee_no AS VARCHAR(64)) AS ATTENDING_DOCTOR_NO,
CAST(emp.employee_name AS VARCHAR(128)) AS ATTENDING_DOCTOR_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY ip.participant_at DESC NULLS LAST,
     ip.inpat_participant_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_pci_main m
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
CREATE INDEX idx_cvd_qctag_inp_pci_03_doc ON tmp.tmp_cvd_qctag_inp_pci_03_doc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_04_pci_op;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_04_pci_op
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
OPERATION_ID NUMERIC(19,
    0),
OPERATION_NO varchar(32),
OPERATION_START_AT timestamp,
OPERATION_END_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_04_pci_op
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
OPERATION_ID,
OPERATION_NO,
OPERATION_START_AT,
OPERATION_END_AT
)
SELECT DISTINCT
mm.mahp_dmts_id AS MAHP_DMTS_ID,
mm.encounter_id AS ENCOUNTER_ID,
mm.hospital_soid AS SOURCE_HOSPITAL_SOID,
op.mahp_dmts_icd_operation_id AS OPERATION_ID,
op.operation_no AS OPERATION_NO,
op.operation_start_at AS OPERATION_START_AT,
op.operation_end_at AS OPERATION_END_AT
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.ENCOUNTER_ID = mm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mm.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON mm.mahp_dmts_id = op.mahp_dmts_id
WHERE op.is_del = 0
AND (   CAST(op.operation_no AS VARCHAR) LIKE '00.66%'
OR CAST(op.operation_no AS VARCHAR) LIKE '36.06%'
OR CAST(op.operation_no AS VARCHAR) LIKE '36.07%')
;
CREATE INDEX idx_cvd_qctag_inp_pci_04_pci_op ON tmp.tmp_cvd_qctag_inp_pci_04_pci_op(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_pci_04_pci_op_mahp ON tmp.tmp_cvd_qctag_inp_pci_04_pci_op(MAHP_DMTS_ID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_05_pci_mahp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_05_pci_mahp
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_05_pci_mahp
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
op.MAHP_DMTS_ID AS MAHP_DMTS_ID,
op.ENCOUNTER_ID AS ENCOUNTER_ID,
op.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_04_pci_op op
;
CREATE INDEX idx_cvd_qctag_inp_pci_05_pci_mahp ON tmp.tmp_cvd_qctag_inp_pci_05_pci_mahp(MAHP_DMTS_ID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ADMITTED_PATH_CODE NUMERIC(19,
    0),
DISCHARGE_TYPE_CODE NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ADMITTED_PATH_CODE,
DISCHARGE_TYPE_CODE
)
SELECT DISTINCT
mm.mahp_dmts_id AS MAHP_DMTS_ID,
mm.encounter_id AS ENCOUNTER_ID,
mm.hospital_soid AS SOURCE_HOSPITAL_SOID,
mm.admitted_path_code AS ADMITTED_PATH_CODE,
mm.discharge_type_code AS DISCHARGE_TYPE_CODE
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.ENCOUNTER_ID = mm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mm.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_05_pci_mahp p
ON p.MAHP_DMTS_ID = mm.mahp_dmts_id
WHERE mm.is_del = 0
AND mm.discharged_date >= DATE '2026-01-01'
AND mm.discharged_date < DATE '2027-01-01'
AND mm.mahp_status = 958566
;
CREATE INDEX idx_cvd_qctag_inp_pci_06_cohort_mahp ON tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp(MAHP_DMTS_ID);
CREATE INDEX idx_cvd_qctag_inp_pci_06_cohort_enc ON tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_07_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_07_cohort
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_07_cohort
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID AS ENCOUNTER_ID,
c.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp c
;
CREATE INDEX idx_cvd_qctag_inp_pci_07_cohort ON tmp.tmp_cvd_qctag_inp_pci_07_cohort(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_08_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_08_base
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
LOCAL_TABLE_CREATED_AT varchar(64),
COHORT_MATCH SMALLINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_08_base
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
COHORT_MATCH
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ie.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR(64)) AS ENCOUNTER_TYPE_CODE,
CAST(et.value_no AS VARCHAR(64)) AS ENCOUNTER_TYPE_NO,
CAST(et.value_desc AS VARCHAR(128)) AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR(64)) AS PERSON_ID,
CAST(ie.full_name AS VARCHAR(128)) AS FULL_NAME,
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR(64)) AS GENDER_CODE,
CAST(gender_vs.value_no AS VARCHAR(64)) AS GENDER_NO,
CAST(gender_vs.value_desc AS VARCHAR(128)) AS GENDER_NAME,
ie.first_admitted_to_ward_at AS ADMIT_AT,
CAST(ie.adm_dept_id AS VARCHAR(64)) AS ADMIT_DEPT_ID,
CAST(ad.org_no AS VARCHAR(32)) AS ADMIT_DEPT_NO,
CAST(ad.org_name AS VARCHAR(64)) AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS VARCHAR(64)) AS DISCH_DEPT_ID,
CAST(ie.current_dept_no AS VARCHAR(32)) AS DISCH_DEPT_NO,
CAST(ie.current_dept_name AS VARCHAR(64)) AS DISCH_DEPT_NAME,
doc.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
doc.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
doc.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
dx.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
dx.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
'1' AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_NO,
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
END AS SMALLINT) AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
CAST(
CASE 
WHEN coh.ENCOUNTER_ID IS NOT NULL 
THEN 1 
ELSE 0 
END AS SMALLINT) AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_pci_02_dx dx
ON m.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
AND dx.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_pci_03_doc doc
ON m.ENCOUNTER_ID = doc.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = doc.SOURCE_HOSPITAL_SOID
AND doc.RN = 1
LEFT JOIN ods_win60.organization ad
ON ie.adm_dept_id = ad.org_id
AND ie.hospital_soid = ad.hospital_soid
AND ad.is_del = 0
LEFT JOIN public.value_set et
ON CAST(ie.encounter_type_code AS VARCHAR) = et.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN tmp.tmp_cvd_qctag_inp_pci_07_cohort coh
ON m.ENCOUNTER_ID = coh.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = coh.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_pci_08_base ON tmp.tmp_cvd_qctag_inp_pci_08_base(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_09_angio_op;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_09_angio_op
(
OPERATION_ID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
OPERATION_END_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_09_angio_op
(
OPERATION_ID,
MAHP_DMTS_ID,
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
OPERATION_END_AT
)
SELECT DISTINCT
op.OPERATION_ID AS OPERATION_ID,
op.MAHP_DMTS_ID AS MAHP_DMTS_ID,
op.ENCOUNTER_ID AS ENCOUNTER_ID,
op.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
op.OPERATION_END_AT AS OPERATION_END_AT
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_04_pci_op op
ON m.ENCOUNTER_ID = op.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_operation ang
ON ang.mahp_dmts_id = op.MAHP_DMTS_ID
WHERE (   CAST(op.OPERATION_NO AS VARCHAR) LIKE '%冠状动脉造影%'
OR CAST(op.OPERATION_NO AS VARCHAR) LIKE '%PPCI%')
AND ang.operation_start_at - op.OPERATION_END_AT <= INTERVAL '1 hour'
;
CREATE INDEX idx_cvd_qctag_inp_pci_09_angio_op ON tmp.tmp_cvd_qctag_inp_pci_09_angio_op(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_10_death_order;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_10_death_order
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ORDER_RECORDED_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_10_death_order
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ORDER_RECORDED_AT
)
SELECT DISTINCT
item.encounter_id AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
ord.order_recorded_at AS ORDER_RECORDED_AT
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.inp_cli_order_item item
ON m.ENCOUNTER_ID = item.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON item.cli_order_id = ord.cli_order_id
WHERE item.is_del = 0
AND ord.is_del = 0
AND COALESCE(ord.cli_order_status,
     0) != 98440
AND item.order_item_content ILIKE '%死亡%'
;
CREATE INDEX idx_cvd_qctag_inp_pci_10_death_order ON tmp.tmp_cvd_qctag_inp_pci_10_death_order(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_11_clin_op;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_11_clin_op
(
OPERATION_ID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_11_clin_op
(
OPERATION_ID,
MAHP_DMTS_ID,
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
a.OPERATION_ID AS OPERATION_ID,
a.MAHP_DMTS_ID AS MAHP_DMTS_ID,
a.ENCOUNTER_ID AS ENCOUNTER_ID,
a.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_09_angio_op a
ON m.ENCOUNTER_ID = a.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = a.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_pci_10_death_order d
ON d.ENCOUNTER_ID = a.ENCOUNTER_ID
AND d.SOURCE_HOSPITAL_SOID = a.SOURCE_HOSPITAL_SOID
AND d.ORDER_RECORDED_AT - a.OPERATION_END_AT < INTERVAL '24 hours'
WHERE d.ENCOUNTER_ID IS NULL
;
CREATE INDEX idx_cvd_qctag_inp_pci_11_clin_op ON tmp.tmp_cvd_qctag_inp_pci_11_clin_op(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_12_comp_event;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_12_comp_event
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_12_comp_event
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
c.ENCOUNTER_ID AS ENCOUNTER_ID,
c.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = c.MAHP_DMTS_ID
WHERE d.is_del = 0
AND (   CAST(d.diagnosis_name AS VARCHAR) LIKE '%急性心肌梗死%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%亚急性支架内血栓%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%心脏%压塞%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%心律%失常%')
;
CREATE INDEX idx_cvd_qctag_inp_pci_12_comp_event ON tmp.tmp_cvd_qctag_inp_pci_12_comp_event(MAHP_DMTS_ID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_13_comp_cond;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_13_comp_cond
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_13_comp_cond
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.MAHP_DMTS_ID AS MAHP_DMTS_ID,
c.ENCOUNTER_ID AS ENCOUNTER_ID,
c.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = c.MAHP_DMTS_ID
WHERE d.is_del = 0
AND d.diagnosis_type_code IN (957005,
     957006)
AND d.admission_condition_code = 64642
;
CREATE INDEX idx_cvd_qctag_inp_pci_13_comp_cond ON tmp.tmp_cvd_qctag_inp_pci_13_comp_cond(MAHP_DMTS_ID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_14_comp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_14_comp
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_14_comp
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
e.ENCOUNTER_ID AS ENCOUNTER_ID,
e.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_12_comp_event e
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_13_comp_cond c
ON e.MAHP_DMTS_ID = c.MAHP_DMTS_ID
AND e.ENCOUNTER_ID = c.ENCOUNTER_ID
AND e.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_pci_14_comp ON tmp.tmp_cvd_qctag_inp_pci_14_comp(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_15_dapt_order;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_15_dapt_order
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
START_AT timestamp
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_15_dapt_order
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
START_AT
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
cli.start_at AS START_AT
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.inp_cli_order cli
ON m.ENCOUNTER_ID = cli.encounter_id
INNER JOIN ods_win60.inp_cli_order_item item
ON cli.cli_order_id = item.cli_order_id
AND cli.hospital_soid = item.hospital_soid
WHERE cli.is_del = 0
AND item.is_del = 0
AND cli.cli_order_status != 98440
AND (   item.order_item_content ILIKE '%阿司匹林%'
OR item.order_item_content ILIKE '%替格瑞洛%'
OR item.order_item_content ILIKE '%氯吡格雷%'
OR item.order_item_content ILIKE '%普拉格雷%')
;
CREATE INDEX idx_cvd_qctag_inp_pci_15_dapt_order ON tmp.tmp_cvd_qctag_inp_pci_15_dapt_order(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_16_pre_dapt;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_16_pre_dapt
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_16_pre_dapt
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
op.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_04_pci_op op
ON m.ENCOUNTER_ID = op.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_15_dapt_order o
ON o.ENCOUNTER_ID = op.ENCOUNTER_ID
AND o.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
WHERE op.OPERATION_START_AT > o.START_AT
;
CREATE INDEX idx_cvd_qctag_inp_pci_16_pre_dapt ON tmp.tmp_cvd_qctag_inp_pci_16_pre_dapt(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_17_statin_order;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_17_statin_order
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_17_statin_order
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.inp_cli_order cli
ON m.ENCOUNTER_ID = cli.encounter_id
INNER JOIN ods_win60.inp_cli_order_item item
ON cli.cli_order_id = item.cli_order_id
AND cli.hospital_soid = item.hospital_soid
WHERE cli.is_del = 0
AND item.is_del = 0
AND cli.cli_order_status != 98440
AND (   item.order_item_content ILIKE '%阿托伐他汀%'
OR item.order_item_content ILIKE '%氟伐他汀%'
OR item.order_item_content ILIKE '%洛伐他汀%'
OR item.order_item_content ILIKE '%匹伐他汀%'
OR item.order_item_content ILIKE '%普伐他汀%'
OR item.order_item_content ILIKE '%瑞舒伐他汀%'
OR item.order_item_content ILIKE '%辛伐他汀%')
;
CREATE INDEX idx_cvd_qctag_inp_pci_17_statin_order ON tmp.tmp_cvd_qctag_inp_pci_17_statin_order(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_18_inp_statin;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_18_inp_statin
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_18_inp_statin
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
s.ENCOUNTER_ID AS ENCOUNTER_ID,
s.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_17_statin_order s
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_04_pci_op op
ON s.ENCOUNTER_ID = op.ENCOUNTER_ID
AND s.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_pci_18_inp_statin ON tmp.tmp_cvd_qctag_inp_pci_18_inp_statin(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_19_stent;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_19_stent
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
STENT_QTY NUMERIC(16,
    4)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_19_stent
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
STENT_QTY
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
SUM(COALESCE(NULLIF(item.prescribed_qty,
     0),
     1)) AS STENT_QTY
FROM tmp.tmp_cvd_qctag_inp_pci_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.ENCOUNTER_ID = mm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mm.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp c
ON c.MAHP_DMTS_ID = mm.mahp_dmts_id
INNER JOIN ods_win60.inp_cli_order cli
ON cli.encounter_id = mm.encounter_id
INNER JOIN ods_win60.inp_cli_order_item item
ON item.cli_order_id = cli.cli_order_id
WHERE mm.is_del = 0
AND mm.discharged_date >= DATE '2026-01-01'
AND mm.discharged_date < DATE '2027-01-01'
AND mm.mahp_status = 958566
AND cli.is_del = 0
AND item.is_del = 0
AND COALESCE(cli.cli_order_status,
     0) != 98440
AND COALESCE(CAST(item.cs_name AS VARCHAR),
     CAST(item.goods_name AS VARCHAR),
     '') ILIKE '%支架%'
GROUP BY
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_pci_19_stent ON tmp.tmp_cvd_qctag_inp_pci_19_stent(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_20_elect;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_20_elect
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_20_elect
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID AS ENCOUNTER_ID,
c.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp c
WHERE COALESCE(c.ADMITTED_PATH_CODE,
     0) != 399582246
;
CREATE INDEX idx_cvd_qctag_inp_pci_20_elect ON tmp.tmp_cvd_qctag_inp_pci_20_elect(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_21_death;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_21_death
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_21_death
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID AS ENCOUNTER_ID,
c.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp c
WHERE c.DISCHARGE_TYPE_CODE = 136924
;
CREATE INDEX idx_cvd_qctag_inp_pci_21_death ON tmp.tmp_cvd_qctag_inp_pci_21_death(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_pci_99_final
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
PCI_FLAG varchar(8),
ANGIO_SUCCESS_FLAG varchar(8),
CLIN_SUCCESS_FLAG varchar(8),
PCI_COMP_FLAG varchar(8),
PRE_DAPT_FLAG varchar(8),
INP_STATIN_FLAG varchar(8),
ELECT_PCI_FLAG varchar(8),
STENT_FLAG varchar(8),
STENT_IMPLANT_CNT NUMERIC(9,
    2),
DISCH_DEATH_FLAG varchar(8),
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
COHORT_MATCH SMALLINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_pci_99_final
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
PCI_FLAG,
ANGIO_SUCCESS_FLAG,
CLIN_SUCCESS_FLAG,
PCI_COMP_FLAG,
PRE_DAPT_FLAG,
INP_STATIN_FLAG,
ELECT_PCI_FLAG,
STENT_FLAG,
STENT_IMPLANT_CNT,
DISCH_DEATH_FLAG,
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
     -- 就诊ID
CAST(b.ENCOUNTER_TYPE_CODE AS varchar(64)) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
CAST(b.ENCOUNTER_TYPE_NO AS varchar(64)) AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
CAST(b.ENCOUNTER_TYPE_NAME AS varchar(128)) AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(b.PERSON_ID AS varchar(64)) AS PERSON_ID,
     -- 患者ID
CAST(b.FULL_NAME AS varchar(128)) AS FULL_NAME,
     -- 患者姓名
CAST(b.BIRTH_DATE AS DATE) AS BIRTH_DATE,
     -- 出生日期
CAST(b.GENDER_CODE AS varchar(64)) AS GENDER_CODE,
     -- 性别代码
CAST(b.GENDER_NO AS varchar(64)) AS GENDER_NO,
     -- 性别编号
CAST(b.GENDER_NAME AS varchar(128)) AS GENDER_NAME,
     -- 性别名称
CAST(b.ADMIT_AT AS timestamp) AS ADMIT_AT,
     -- 入院时间
CAST(b.ADMIT_DEPT_ID AS varchar(64)) AS ADMIT_DEPT_ID,
     -- 入院科室ID
CAST(b.ADMIT_DEPT_NO AS varchar(32)) AS ADMIT_DEPT_NO,
     -- 入院科室编号
CAST(b.ADMIT_DEPT_NAME AS varchar(64)) AS ADMIT_DEPT_NAME,
     -- 入院科室名称
CAST(b.DISCHARGE_AT AS timestamp) AS DISCHARGE_AT,
     -- 出院时间
CAST(b.DISCH_DEPT_ID AS varchar(64)) AS DISCH_DEPT_ID,
     -- 出院科室ID
CAST(b.DISCH_DEPT_NO AS varchar(32)) AS DISCH_DEPT_NO,
     -- 出院科室编号
CAST(b.DISCH_DEPT_NAME AS varchar(64)) AS DISCH_DEPT_NAME,
     -- 出院科室名称
CAST(b.ATTENDING_DOCTOR_ID AS varchar(64)) AS ATTENDING_DOCTOR_ID,
     -- 主治医生ID
CAST(b.ATTENDING_DOCTOR_NO AS varchar(64)) AS ATTENDING_DOCTOR_NO,
     -- 主治医生编号
CAST(b.ATTENDING_DOCTOR_NAME AS varchar(128)) AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
CAST(b.PRIMARY_DIAG_NO AS varchar(64)) AS PRIMARY_DIAG_NO,
     -- 主诊断编号
CAST(b.PRIMARY_DIAG_NAME AS varchar(128)) AS PRIMARY_DIAG_NAME,
     -- 主诊断名称
CAST(
CASE 
WHEN b.COHORT_MATCH = 1 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PCI_FLAG,
     -- 冠脉介入治疗标志
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_pci_09_angio_op q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS ANGIO_SUCCESS_FLAG,
     -- 术后即刻冠状动脉造影成功标志
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_pci_11_clin_op q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CLIN_SUCCESS_FLAG,
     -- 冠脉介入治疗临床成功标志
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_pci_14_comp q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PCI_COMP_FLAG,
     -- 冠脉介入严重并发症标志
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_pci_16_pre_dapt q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PRE_DAPT_FLAG,
     -- 术前双重抗血小板药物使用标志
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_pci_18_inp_statin q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS INP_STATIN_FLAG,
     -- 住院期间他汀类药物使用标志
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_pci_20_elect q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS ELECT_PCI_FLAG,
     -- 择期冠脉介入治疗标志
CAST(
CASE 
WHEN COALESCE(st.STENT_QTY,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STENT_FLAG,
     -- 冠脉支架植入标志
CAST(st.STENT_QTY AS NUMERIC(9,
    2)) AS STENT_IMPLANT_CNT,
     -- 冠脉植入支架数量
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_pci_21_death q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
     -- 住院死亡标志
CAST(b.CURRENT_STATUS AS varchar(64)) AS CURRENT_STATUS,
     -- 当前状态
CAST(b.HOSPITAL_AREA_ID AS varchar(64)) AS HOSPITAL_AREA_ID,
     -- 院区ID
CAST(b.HOSPITAL_AREA_NO AS varchar(64)) AS HOSPITAL_AREA_NO,
     -- 院区编号
CAST(b.HOSP_SCOPE_SOID AS varchar(64)) AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
CAST(b.HOSPITAL_SOID AS varchar(64)) AS HOSPITAL_SOID,
     -- 医院SOID
CAST(b.SYS_SOID AS varchar(64)) AS SYS_SOID,
     -- 系统SOID
CAST(b.IS_DEL AS smallint) AS IS_DEL,
     -- 删除标志
CAST(b.CREATED_AT AS timestamp) AS CREATED_AT,
     -- 创建时间
CAST(b.MODIFIED_AT AS timestamp) AS MODIFIED_AT,
     -- 修改时间
CAST(b.SYS_DATA_SOURCE AS varchar(32)) AS SYS_DATA_SOURCE,
     -- 系统数据来源
CAST(b.IS_SYNC AS varchar(8)) AS IS_SYNC,
     -- 同步标志
CAST(b.LOCAL_CREATED_AT AS timestamp) AS LOCAL_CREATED_AT,
     -- 本地创建时间
CAST(b.LOCAL_MODIFIED_AT AS timestamp) AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(b.SOURCE_TABLE_CREATED_AT AS varchar(64)) AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
CAST(b.LOCAL_TABLE_CREATED_AT AS varchar(64)) AS LOCAL_TABLE_CREATED_AT,
     -- 本地表创建时间
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
     -- 源住院就诊ID
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
     -- 源机构标识
b.COHORT_MATCH AS COHORT_MATCH -- 冠脉介入队列命中标志
FROM tmp.tmp_cvd_qctag_inp_pci_08_base b
LEFT JOIN tmp.tmp_cvd_qctag_inp_pci_19_stent st
ON b.ENCOUNTER_ID_NATIVE = st.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = st.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_pci_99_final ON tmp.tmp_cvd_qctag_inp_pci_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DELETE 
FROM public.CVD_QCTAG_INP_PCI t
USING tmp.tmp_cvd_qctag_inp_pci_main m,
     tmp.tmp_cvd_qctag_inp_pci_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_PCI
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
PCI_FLAG,
ANGIO_SUCCESS_FLAG,
CLIN_SUCCESS_FLAG,
PCI_COMP_FLAG,
PRE_DAPT_FLAG,
INP_STATIN_FLAG,
ELECT_PCI_FLAG,
STENT_FLAG,
STENT_IMPLANT_CNT,
DISCH_DEATH_FLAG,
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
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室ID
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编号
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医生ID
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医生编号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主诊断编号
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主诊断名称
f.PCI_FLAG AS PCI_FLAG,
     -- 冠脉介入治疗标志
f.ANGIO_SUCCESS_FLAG AS ANGIO_SUCCESS_FLAG,
     -- 术后即刻冠状动脉造影成功标志
f.CLIN_SUCCESS_FLAG AS CLIN_SUCCESS_FLAG,
     -- 冠脉介入治疗临床成功标志
f.PCI_COMP_FLAG AS PCI_COMP_FLAG,
     -- 冠脉介入严重并发症标志
f.PRE_DAPT_FLAG AS PRE_DAPT_FLAG,
     -- 术前双重抗血小板药物使用标志
f.INP_STATIN_FLAG AS INP_STATIN_FLAG,
     -- 住院期间他汀类药物使用标志
f.ELECT_PCI_FLAG AS ELECT_PCI_FLAG,
     -- 择期冠脉介入治疗标志
f.STENT_FLAG AS STENT_FLAG,
     -- 冠脉支架植入标志
f.STENT_IMPLANT_CNT AS STENT_IMPLANT_CNT,
     -- 冠脉植入支架数量
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
     -- 住院死亡标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_cvd_qctag_inp_pci_99_final f
WHERE f.COHORT_MATCH = 1
AND f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_99_final;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_21_death;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_20_elect;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_19_stent;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_18_inp_statin;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_17_statin_order;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_16_pre_dapt;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_15_dapt_order;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_14_comp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_13_comp_cond;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_12_comp_event;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_11_clin_op;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_10_death_order;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_09_angio_op;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_08_base;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_07_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_06_cohort_mahp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_05_pci_mahp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_04_pci_op;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_03_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_02_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_pci_00_key;
```

