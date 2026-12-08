# 作业: 心血管专业_60 - SQL脚本

共 11 个子作业

## 子作业 1 (job500801508213254166 - CVD_QCTAG_INP_AF_60)

目标表：PUBLIC.CVD_QCTAG_INP_AF


```sql
-- ============================================================
-- CVD_QCTAG_INP_AF 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_AF
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu；本脚本使用 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：H56/H58/H59/H61/H67/H68
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_AF（48列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: RECORD_AT、TE_RISK_FLAG、BLEED_RISK_FLAG 无对应SQL，不进入INSERT，保持目标列默认NULL
-- ============================================================
BEGIN;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_00_key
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
FROM ods_win60.inpatient_emr_section sec
INNER JOIN ods_win60.inpatient_encounter ie
ON sec.encounter_id = ie.encounter_id
AND sec.hospital_soid = ie.hospital_soid
WHERE sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
FROM ods_win60.mahp_dmts_main mahp
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_operation op
INNER JOIN ods_win60.mahp_dmts_main mahp
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_diagnosis d
INNER JOIN ods_win60.mahp_dmts_main mahp
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_cvd_qctag_inp_af_00_key ON tmp.tmp_cvd_qctag_inp_af_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_af_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_af_main ON tmp.tmp_cvd_qctag_inp_af_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_01_org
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
FROM tmp.tmp_cvd_qctag_inp_af_main m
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
CREATE INDEX idx_cvd_qctag_inp_af_01_org ON tmp.tmp_cvd_qctag_inp_af_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_02_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_02_dx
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
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE dx.is_del = 0
AND dx.diagnosis_pri_sec_code = 98451
;
CREATE INDEX idx_cvd_qctag_inp_af_02_dx ON tmp.tmp_cvd_qctag_inp_af_02_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_03_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_03_doc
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
INSERT INTO tmp.tmp_cvd_qctag_inp_af_03_doc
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
FROM tmp.tmp_cvd_qctag_inp_af_main m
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
CREATE INDEX idx_cvd_qctag_inp_af_03_doc ON tmp.tmp_cvd_qctag_inp_af_03_doc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_04_af_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_04_af_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_04_af_dx
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dia
ON m.ENCOUNTER_ID = dia.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dia.hospital_soid
WHERE dia.is_del = 0
AND dia.diagnosis_no LIKE 'I48%'
;
CREATE INDEX idx_cvd_qctag_inp_af_04_af_dx ON tmp.tmp_cvd_qctag_inp_af_04_af_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_05_af_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_05_af_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_05_af_key
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_af_04_af_dx a
ON m.ENCOUNTER_ID = a.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = a.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON a.ENCOUNTER_ID = ie.encounter_id
AND a.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE ie.is_del = 0
AND ie.discharged_from_hospital_at >= TIMESTAMP '2026-01-01 00:00:00'
AND ie.discharged_from_hospital_at < TIMESTAMP '2027-01-01 00:00:00'
;
CREATE INDEX idx_cvd_qctag_inp_af_05_af_key ON tmp.tmp_cvd_qctag_inp_af_05_af_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_07_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_07_base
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
COHORT_MATCH smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_07_base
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
CAST(
CASE 
WHEN ak.ENCOUNTER_ID IS NOT NULL 
THEN 1 
ELSE 0 
END AS SMALLINT) AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_af_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_af_05_af_key ak
ON m.ENCOUNTER_ID = ak.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = ak.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_af_02_dx dx
ON m.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
AND dx.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_af_03_doc doc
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
;
CREATE INDEX idx_cvd_qctag_inp_af_07_base ON tmp.tmp_cvd_qctag_inp_af_07_base(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_nvaf;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_q_nvaf
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_q_nvaf
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_af_05_af_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
WHERE NOT EXISTS (
SELECT 1
FROM ods_win60.inpatient_emr_section sec
WHERE sec.encounter_id = c.ENCOUNTER_ID
AND sec.hospital_soid = c.SOURCE_HOSPITAL_SOID
AND sec.is_del = 0
AND CONCAT_WS(
' ',
sec.inp_emr_section_name,
sec.inp_emr_section_display_name,
sec.inp_emr_section_plain_text,
sec.inp_emr_section_content) ~* '(机械瓣置换|重度二尖瓣狭窄|中度二尖瓣狭窄|瓣膜性病变)')
;
CREATE INDEX idx_cvd_qctag_inp_af_q_nvaf ON tmp.tmp_cvd_qctag_inp_af_q_nvaf(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_vaf;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_q_vaf
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_q_vaf
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_af_05_af_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inpatient_emr_section sec
ON sec.encounter_id = c.ENCOUNTER_ID
AND sec.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE sec.is_del = 0
AND CONCAT_WS(
' ',
sec.inp_emr_section_name,
sec.inp_emr_section_display_name,
sec.inp_emr_section_plain_text,
sec.inp_emr_section_content) ~* '(机械瓣置换|二尖瓣狭窄|瓣膜性病变)'
;
CREATE INDEX idx_cvd_qctag_inp_af_q_vaf ON tmp.tmp_cvd_qctag_inp_af_q_vaf(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_dis_acgl;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_q_dis_acgl
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_q_dis_acgl
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_af_05_af_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order cli
ON cli.encounter_id = c.ENCOUNTER_ID
AND cli.hospital_soid = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order_item item
ON item.cli_order_id = cli.cli_order_id
AND item.hospital_soid = cli.hospital_soid
WHERE cli.cli_order_scenario_code = 399201295
AND cli.is_del = 0
AND item.is_del = 0
AND cli.cli_order_status <> 98440
AND (   item.ORDER_ITEM_CONTENT ILIKE '%华法林%'
OR item.ORDER_ITEM_CONTENT ILIKE '%阿哌沙班%'
OR item.ORDER_ITEM_CONTENT ILIKE '%利伐沙班%'
OR item.ORDER_ITEM_CONTENT ILIKE '%达比加群酯%'
OR item.ORDER_ITEM_CONTENT ILIKE '%艾多沙班%')
;
CREATE INDEX idx_cvd_qctag_inp_af_q_dis_acgl ON tmp.tmp_cvd_qctag_inp_af_q_dis_acgl(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_dis_warfarin;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_q_dis_warfarin
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_q_dis_warfarin
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_af_05_af_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inpatient_emr_section sec
ON sec.encounter_id = c.ENCOUNTER_ID
AND sec.hospital_soid = c.SOURCE_HOSPITAL_SOID
WHERE sec.is_del = 0
AND CONCAT_WS(
' ',
sec.inp_emr_section_name,
sec.inp_emr_section_display_name,
sec.inp_emr_section_plain_text,
sec.inp_emr_section_content) ~* '(机械瓣置换|二尖瓣狭窄|瓣膜性病变)'
;
CREATE INDEX idx_cvd_qctag_inp_af_q_dis_warfarin ON tmp.tmp_cvd_qctag_inp_af_q_dis_warfarin(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_laac;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_q_laac
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_q_laac
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN ods_win60.mahp_dmts_main mahp
ON m.ENCOUNTER_ID = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND (CAST(op.operation_name AS VARCHAR) LIKE '%左心耳封堵术%' 
OR CAST(op.operation_no AS VARCHAR) LIKE '%LAAC%')
AND d.is_del = 0
AND d.diagnosis_no LIKE 'I48%'
;
CREATE INDEX idx_cvd_qctag_inp_af_q_laac ON tmp.tmp_cvd_qctag_inp_af_q_laac(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_laac_comp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_q_laac_comp
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_af_q_laac_comp
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_af_main m
INNER JOIN ods_win60.mahp_dmts_main mahp
ON m.ENCOUNTER_ID = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dc
ON dc.mahp_dmts_id = mahp.mahp_dmts_id
AND dc.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND (CAST(op.operation_name AS VARCHAR) LIKE '%左心耳封堵术%' 
OR CAST(op.operation_no AS VARCHAR) LIKE '%LAAC%')
AND d.is_del = 0
AND d.diagnosis_no LIKE 'I48%'
AND dc.is_del = 0
AND dc.diagnosis_no NOT LIKE 'I48%'
AND dc.admission_condition_code = 64642
;
CREATE INDEX idx_cvd_qctag_inp_af_q_laac_comp ON tmp.tmp_cvd_qctag_inp_af_q_laac_comp(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_af_99_final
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
AF_FLAG varchar(8),
NVAF_FLAG varchar(8),
VAF_FLAG varchar(8),
DIS_ACGL_FLAG varchar(8),
DIS_WARFARIN_FLAG varchar(8),
LAAC_FLAG varchar(8),
LAAC_COMP_FLAG varchar(8),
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
INSERT INTO tmp.tmp_cvd_qctag_inp_af_99_final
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
AF_FLAG,
NVAF_FLAG,
VAF_FLAG,
DIS_ACGL_FLAG,
DIS_WARFARIN_FLAG,
LAAC_FLAG,
LAAC_COMP_FLAG,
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
END AS VARCHAR) AS AF_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_af_q_nvaf q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS NVAF_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_af_q_vaf q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS VAF_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_af_q_dis_acgl q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DIS_ACGL_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_af_q_dis_warfarin q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DIS_WARFARIN_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_af_q_laac q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS LAAC_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_af_q_laac_comp q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS LAAC_COMP_FLAG,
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
b.COHORT_MATCH AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_af_07_base b
;
CREATE INDEX idx_cvd_qctag_inp_af_99_final ON tmp.tmp_cvd_qctag_inp_af_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DELETE 
FROM public.CVD_QCTAG_INP_AF t
USING tmp.tmp_cvd_qctag_inp_af_main m,
     tmp.tmp_cvd_qctag_inp_af_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_AF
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
AF_FLAG,
NVAF_FLAG,
VAF_FLAG,
DIS_ACGL_FLAG,
DIS_WARFARIN_FLAG,
LAAC_FLAG,
LAAC_COMP_FLAG,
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
f.AF_FLAG AS AF_FLAG,
f.NVAF_FLAG AS NVAF_FLAG,
f.VAF_FLAG AS VAF_FLAG,
f.DIS_ACGL_FLAG AS DIS_ACGL_FLAG,
f.DIS_WARFARIN_FLAG AS DIS_WARFARIN_FLAG,
f.LAAC_FLAG AS LAAC_FLAG,
f.LAAC_COMP_FLAG AS LAAC_COMP_FLAG,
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_af_99_final f
WHERE f.COHORT_MATCH = 1
AND f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_02_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_03_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_04_af_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_05_af_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_07_base;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_nvaf;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_vaf;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_dis_acgl;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_dis_warfarin;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_laac;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_q_laac_comp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_99_final;
```

## 子作业 2 (job500801508213254155 - CVD_QCTAG_INP_ARA_60)

目标表：PUBLIC.CVD_QCTAG_INP_ARA


```sql
-- ============================================================
-- CVD_QCTAG_INP_ARA 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_ARA
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu；本脚本使用 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：H301/H302/H304/H307/H310/H311/H313/H314/H316/H319
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_ARA（57列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: SURGERY_AT/ID/NO/NAME、HEMATOMA_FLAG、DEEP_INF_CIED_FLAG、CIED_HMT_FLAG、CIED_PTX_FLAG、DEATH_AT
--       无对应SQL，不进入INSERT，保持目标列默认NULL
-- ============================================================
BEGIN;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_00_key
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
FROM ods_win60.mahp_dmts_main mahp
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_operation op
INNER JOIN ods_win60.mahp_dmts_main mahp
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_diagnosis d
INNER JOIN ods_win60.mahp_dmts_main mahp
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_cvd_qctag_inp_ara_00_key ON tmp.tmp_cvd_qctag_inp_ara_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_ara_main ON tmp.tmp_cvd_qctag_inp_ara_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_01_org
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
FROM tmp.tmp_cvd_qctag_inp_ara_main m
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
CREATE INDEX idx_cvd_qctag_inp_ara_01_org ON tmp.tmp_cvd_qctag_inp_ara_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_02_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_02_dx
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
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE dx.is_del = 0
AND dx.diagnosis_pri_sec_code = 98451
;
CREATE INDEX idx_cvd_qctag_inp_ara_02_dx ON tmp.tmp_cvd_qctag_inp_ara_02_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_03_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_03_doc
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
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_03_doc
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
FROM tmp.tmp_cvd_qctag_inp_ara_main m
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
CREATE INDEX idx_cvd_qctag_inp_ara_03_doc ON tmp.tmp_cvd_qctag_inp_ara_03_doc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_04_op;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_04_op
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
CA_MARK SMALLINT,
CIED_MARK SMALLINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_04_op
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
CA_MARK,
CIED_MARK
)
SELECT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID,
MAX(
CASE 
WHEN CAST(op.operation_no AS VARCHAR) LIKE '37.34%' 
THEN 1 
ELSE 0 
END) AS CA_MARK,
MAX(
CASE 
WHEN (   CAST(op.operation_name AS VARCHAR) LIKE '%起搏器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%除颤器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%CIED%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%再同步治疗装置%') 
THEN 1 
ELSE 0 
END) AS CIED_MARK
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN ods_win60.mahp_dmts_main mahp
ON m.ENCOUNTER_ID = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
GROUP BY
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_ara_04_op ON tmp.tmp_cvd_qctag_inp_ara_04_op(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_05_ara_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_05_ara_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_05_ara_key
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_04_op o
ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = o.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE (o.CA_MARK = 1 
OR o.CIED_MARK = 1)
AND ie.is_del = 0
AND ie.discharged_from_hospital_at >= TIMESTAMP '2026-01-01 00:00:00'
AND ie.discharged_from_hospital_at < TIMESTAMP '2027-01-01 00:00:00'
;
CREATE INDEX idx_cvd_qctag_inp_ara_05_ara_key ON tmp.tmp_cvd_qctag_inp_ara_05_ara_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_07_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_07_base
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
COHORT_MATCH smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_07_base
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
CAST(
CASE 
WHEN ak.ENCOUNTER_ID IS NOT NULL 
THEN 1 
ELSE 0 
END AS SMALLINT) AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key ak
ON m.ENCOUNTER_ID = ak.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = ak.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_ara_02_dx dx
ON m.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
AND dx.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_ara_03_doc doc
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
;
CREATE INDEX idx_cvd_qctag_inp_ara_07_base ON tmp.tmp_cvd_qctag_inp_ara_07_base(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_ca;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_ca
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_ca
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND CAST(op.operation_no AS VARCHAR) LIKE '37.34%'
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_ca ON tmp.tmp_cvd_qctag_inp_ara_q_ca(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_cied;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_cied
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_cied
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND (   CAST(op.operation_name AS VARCHAR) LIKE '%起搏器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%除颤器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%CIED%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%再同步治疗装置%')
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_cied ON tmp.tmp_cvd_qctag_inp_ara_q_cied(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_psvt;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_psvt
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_psvt
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND CAST(op.operation_no AS VARCHAR) LIKE '37.34%'
AND d.is_del = 0
AND CAST(d.diagnosis_no AS VARCHAR) LIKE '%I47.1%'
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_psvt ON tmp.tmp_cvd_qctag_inp_ara_q_psvt(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_ablation_success;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_ablation_success
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_ablation_success
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND CAST(op.operation_no AS VARCHAR) LIKE '37.34%'
AND d.is_del = 0
AND CAST(d.diagnosis_no AS VARCHAR) LIKE '%I47.1%'
AND mahp.discharge_type_code IN ('136920',
     '136921')
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_ablation_success ON tmp.tmp_cvd_qctag_inp_ara_q_ablation_success(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_avb;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_avb
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_avb
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND CAST(op.operation_no AS VARCHAR) LIKE '37.34%'
AND d.is_del = 0
AND (   CAST(d.diagnosis_name AS VARCHAR) LIKE '%传导阻滞%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%房室传导%')
AND d.admission_condition_code = 64642
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_avb ON tmp.tmp_cvd_qctag_inp_ara_q_avb(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_cardiac_tamp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_cardiac_tamp
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_cardiac_tamp
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND CAST(op.operation_no AS VARCHAR) LIKE '37.34%'
AND d.is_del = 0
AND (   CAST(d.diagnosis_name AS VARCHAR) LIKE '%心脏压塞%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%心脏%压塞%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%心脏%填塞%')
AND d.admission_condition_code = 64642
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_cardiac_tamp ON tmp.tmp_cvd_qctag_inp_ara_q_cardiac_tamp(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_cied_tamp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_cied_tamp
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_cied_tamp
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND (   CAST(op.operation_name AS VARCHAR) LIKE '%起搏器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%除颤器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%CIED%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%再同步治疗装置%')
AND d.is_del = 0
AND (   CAST(d.diagnosis_name AS VARCHAR) LIKE '%心脏%压塞%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%心脏%填塞%')
AND d.admission_condition_code = 64642
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_cied_tamp ON tmp.tmp_cvd_qctag_inp_ara_q_cied_tamp(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_lead_devi;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_lead_devi
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_lead_devi
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND op.is_del = 0
AND (   CAST(op.operation_name AS VARCHAR) LIKE '%起搏器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%除颤器%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%CIED%'
OR CAST(op.operation_name AS VARCHAR) LIKE '%再同步治疗装置%')
AND d.is_del = 0
AND (   CAST(d.diagnosis_name AS VARCHAR) LIKE '%电极%偏位%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%导线%脱位%'
OR CAST(d.diagnosis_name AS VARCHAR) LIKE '%导线%移位%')
AND d.admission_condition_code = 64642
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_lead_devi ON tmp.tmp_cvd_qctag_inp_ara_q_lead_devi(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_disch_death;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_q_disch_death
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_q_disch_death
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_ara_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_ara_05_ara_key c
ON m.ENCOUNTER_ID = c.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_main mahp
ON c.ENCOUNTER_ID = mahp.encounter_id
AND c.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
WHERE mahp.is_del = 0
AND mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND mahp.mahp_status = 958566
AND mahp.discharge_type_code = 136924
;
CREATE INDEX idx_cvd_qctag_inp_ara_q_disch_death ON tmp.tmp_cvd_qctag_inp_ara_q_disch_death(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_ara_99_final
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
ARA_FLAG varchar(8),
CIED_FLAG varchar(8),
CA_FLAG varchar(8),
PSVT_FLAG varchar(8),
LEAD_DEVI_FLAG varchar(8),
ABLATION_SUCCESS_FLAG varchar(8),
CARDIAC_TAMP_FLAG varchar(8),
AVB_III_FLAG varchar(8),
CIED_TAMP_FLAG varchar(8),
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
INSERT INTO tmp.tmp_cvd_qctag_inp_ara_99_final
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
ARA_FLAG,
CIED_FLAG,
CA_FLAG,
PSVT_FLAG,
LEAD_DEVI_FLAG,
ABLATION_SUCCESS_FLAG,
CARDIAC_TAMP_FLAG,
AVB_III_FLAG,
CIED_TAMP_FLAG,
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
END AS VARCHAR) AS ARA_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_cied q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CIED_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_ca q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CA_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_psvt q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PSVT_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_lead_devi q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS LEAD_DEVI_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_ablation_success q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS ABLATION_SUCCESS_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_cardiac_tamp q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CARDIAC_TAMP_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_avb q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS AVB_III_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_cied_tamp q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CIED_TAMP_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_ara_q_disch_death q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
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
b.COHORT_MATCH AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_ara_07_base b
;
CREATE INDEX idx_cvd_qctag_inp_ara_99_final ON tmp.tmp_cvd_qctag_inp_ara_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DELETE 
FROM public.CVD_QCTAG_INP_ARA t
USING tmp.tmp_cvd_qctag_inp_ara_main m,
     tmp.tmp_cvd_qctag_inp_ara_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_ARA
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
ARA_FLAG,
CIED_FLAG,
CA_FLAG,
PSVT_FLAG,
LEAD_DEVI_FLAG,
ABLATION_SUCCESS_FLAG,
CARDIAC_TAMP_FLAG,
AVB_III_FLAG,
CIED_TAMP_FLAG,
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
f.ARA_FLAG AS ARA_FLAG,
f.CIED_FLAG AS CIED_FLAG,
f.CA_FLAG AS CA_FLAG,
f.PSVT_FLAG AS PSVT_FLAG,
f.LEAD_DEVI_FLAG AS LEAD_DEVI_FLAG,
f.ABLATION_SUCCESS_FLAG AS ABLATION_SUCCESS_FLAG,
f.CARDIAC_TAMP_FLAG AS CARDIAC_TAMP_FLAG,
f.AVB_III_FLAG AS AVB_III_FLAG,
f.CIED_TAMP_FLAG AS CIED_TAMP_FLAG,
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_ara_99_final f
WHERE f.COHORT_MATCH = 1
AND f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_02_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_03_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_04_op;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_05_ara_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_07_base;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_ca;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_cied;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_psvt;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_ablation_success;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_avb;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_cardiac_tamp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_cied_tamp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_lead_devi;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_q_disch_death;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_ara_99_final;
```

## 子作业 3 (job500801508213254146 - CVD_QCTAG_INP_AVS_60)

目标表：PUBLIC.CVD_QCTAG_INP_AVS


```sql
-- 医技来源调整：参照 DataFactory 历史版本 v7（2026-11-17 18:32:23）的 public 报告表及字段映射
-- 保留本地其他业务条件、统计窗口、标签和目标落地逻辑，报告明细按 medtech_rpt_id + sys_soid + hospital_soid 关联
-- public 报告与明细分别捕获 local_table_created_at 增量，不对增量捕获过滤逻辑删除
-- ============================================================
-- CVD_QCTAG_INP_AVS 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_AVS
-- 源库: ods_win60 + public.medtech_ris_report / medtech_ris_report_result
-- 目标库: public
-- 规则: 主临时表捕获 ODS lake_modified_at 及 public 医技报告 local_table_created_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：H181/H182/H184/H187/H190/H193/H196/H199/H202/H205
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_AVS（53列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: SURGERY_AT/ID/NO/NAME、DEATH_AT 无对应SQL，不进入INSERT，保持目标列默认NULL
-- 说明: 每个标签条件逐字取自工作簿 ODS_SQL；public 医技报告直接使用 encounter_type_no（住院为 4）。
-- ============================================================
BEGIN;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_00_key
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
FROM ods_win60.mahp_dmts_main mahp
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_operation op
INNER JOIN ods_win60.mahp_dmts_main mahp
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_diagnosis d
INNER JOIN ods_win60.mahp_dmts_main mahp
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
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
FROM public.medtech_ris_report report
INNER JOIN ods_win60.inpatient_encounter ie
ON report.encounter_id = CAST(ie.encounter_id AS VARCHAR)
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON report.encounter_id = CAST(ie.encounter_id AS VARCHAR)
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME};
CREATE INDEX idx_cvd_qctag_inp_avs_00_key ON tmp.tmp_cvd_qctag_inp_avs_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_avs_main ON tmp.tmp_cvd_qctag_inp_avs_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_01_org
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
FROM tmp.tmp_cvd_qctag_inp_avs_main m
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
CREATE INDEX idx_cvd_qctag_inp_avs_01_org ON tmp.tmp_cvd_qctag_inp_avs_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_02_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_02_dx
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
FROM tmp.tmp_cvd_qctag_inp_avs_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE dx.is_del = 0
AND dx.diagnosis_pri_sec_code = 98451
;
CREATE INDEX idx_cvd_qctag_inp_avs_02_dx ON tmp.tmp_cvd_qctag_inp_avs_02_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_03_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_03_doc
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
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_03_doc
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
FROM tmp.tmp_cvd_qctag_inp_avs_main m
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
CREATE INDEX idx_cvd_qctag_inp_avs_03_doc ON tmp.tmp_cvd_qctag_inp_avs_03_doc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_avs;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_avs
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_avs
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 二尖瓣手术
cast(ss.OPERATION_NO as varchar) LIKE '35.05%'
OR cast(ss.OPERATION_NO as varchar) LIKE '35.06%'
OR cast(ss.OPERATION_NO as varchar) LIKE '35.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '35.22%'
OR cast(ss.OPERATION_NAME as varchar) LIKE '%主动脉瓣成形%'
OR cast(ss.OPERATION_NAME as varchar) LIKE '%主动脉瓣置换%'
OR cast(ss.OPERATION_NAME as varchar) LIKE '%主动脉瓣手术%'
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_avs ON tmp.tmp_cvd_qctag_inp_avs_q_avs(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_dth;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_dth
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_dth
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 二尖瓣手术
cast(ss.OPERATION_NO as varchar) LIKE '35.05%'
OR cast(ss.OPERATION_NO as varchar) LIKE '35.06%'
OR cast(ss.OPERATION_NO as varchar) LIKE '35.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '35.22%'
OR cast(ss.OPERATION_NAME as varchar) LIKE '%主动脉瓣成形%'
OR cast(ss.OPERATION_NAME as varchar) LIKE '%主动脉瓣置换%'
OR cast(ss.OPERATION_NAME as varchar) LIKE '%主动脉瓣手术%'
)
)
AND m.DISCHARGE_TYPE_CODE = 136924 --离院方式 = 死亡
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_dth ON tmp.tmp_cvd_qctag_inp_avs_q_dth(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_mv24h;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_mv24h
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_mv24h
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 二尖瓣手术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.06%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.22%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣成形%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣手术%'
)
-- 术后连续机械通气≥24小时标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order_item yzmx
INNER JOIN ods_win60.inp_cli_order yz ON yz.cli_order_id = yzmx.cli_order_id
WHERE
yzmx.ENCOUNTER_ID = M.ENCOUNTER_ID
AND yzmx.is_del = 0
AND ORDER_ITEM_CONTENT ~ '气管插管|机械通气'
AND yz.is_Del = 0 -- 过滤无效医嘱状态
AND COALESCE ( yz.cli_order_status,
     0 ) != 98440 --医嘱生命周期 != 已作废
AND yz.TERMINATED_AT - ss.OPERATION_END_AT >= INTERVAL '24 hours'
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_mv24h ON tmp.tmp_cvd_qctag_inp_avs_q_mv24h(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_dsi;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_dsi
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_dsi
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 二尖瓣手术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.06%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.22%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣成形%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣手术%'
)
--胸骨深部感染标志
AND EXISTS (
SELECT 1
FROM  ods_win60.MAHP_DMTS_ICD_DIAGNOSIS d
WHERE d.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND d.IS_DEL = 0
AND
(d.diagnosis_name like '%胸骨深部%'
or d.diagnosis_name like '%纵隔炎%'
or d.diagnosis_name like '%胸骨后深部感染%'
or d.diagnosis_name like '%深部手术切口感染%'
)
AND d.ADMISSION_CONDITION_CODE = 64642 --入院病情 = 无
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_dsi ON tmp.tmp_cvd_qctag_inp_avs_q_dsi(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_stroke;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_stroke
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_stroke
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 二尖瓣手术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.06%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.22%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣成形%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣手术%'
)
--脑卒中标志
AND EXISTS (
SELECT 1
FROM  ods_win60.MAHP_DMTS_ICD_DIAGNOSIS d
WHERE d.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND d.IS_DEL = 0
AND
( cast(d.diagnosis_no as varchar) like 'I60%'
or cast(d.diagnosis_no as varchar) like 'I61%'
or cast(d.diagnosis_no as varchar) like 'I62%'
or cast(d.diagnosis_no as varchar) like 'I63%'
or cast(d.diagnosis_no as varchar) like 'I64%'
)
AND d.ADMISSION_CONDITION_CODE = 64642 --入院病情 = 无
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_stroke ON tmp.tmp_cvd_qctag_inp_avs_q_stroke(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_reop;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_reop
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_reop
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--主动脉瓣手术标志
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 主动脉瓣手术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.06%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.22%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣成形%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣手术%'
)
--非计划二次手术标志
AND EXISTS (
SELECT 1
FROM ods_win60.MAHP_DMTS_ICD_OPERATION t1
JOIN ods_win60.MAHP_DMTS_ICD_OPERATION t2
ON t1.MAHP_DMTS_ID = ss.MAHP_DMTS_ID
AND t1.MAHP_DMTS_ID = t2.MAHP_DMTS_ID
AND t1.operation_no = t2.operation_no
AND t2.operation_start_at > t1.operation_start_at -- 避免重复成对、自己连自己
AND t2.UNEXPECTED_REOPERATION_FLAG='957711' --非预期二次手术标志
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_reop ON tmp.tmp_cvd_qctag_inp_avs_q_reop(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_aki;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_aki
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_aki
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 二尖瓣手术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.06%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.22%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣成形%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣手术%'
)
--急性肾衰竭标志
AND EXISTS (
SELECT 1
FROM  ods_win60.MAHP_DMTS_ICD_DIAGNOSIS d
WHERE d.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND d.IS_DEL = 0
AND
( cast(d.diagnosis_no as varchar) like 'N17%'
or cast(d.diagnosis_no as varchar) like 'N99.0%'
)
AND d.ADMISSION_CONDITION_CODE = 64642 --入院病情 = 无
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_aki ON tmp.tmp_cvd_qctag_inp_avs_q_aki(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_acag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_acag
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_acag
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 二尖瓣手术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.06%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.22%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣成形%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣手术%'
)
)
--出院时他汀类药物使用标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order cli
inner join  ods_win60.inp_cli_order_item  item  on cli.cli_order_id=item.cli_order_id and cli.HOSPITAL_SOID=item.HOSPITAL_SOID
and cli.is_del=0 and item.is_del=0
and  cli.cli_order_scenario_code = 399201295 --医嘱场景代码：出院带药
AND  cli.cli_order_status != 98440   -- 过滤无效医嘱状态 != 已作废
WHERE
CAST ( item.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND (
--抗凝药物
item.ORDER_ITEM_CONTENT ILIKE'%华法林%'
OR item.ORDER_ITEM_CONTENT ILIKE'%利伐沙班%'
OR item.ORDER_ITEM_CONTENT ILIKE'%阿哌沙班%'
OR item.ORDER_ITEM_CONTENT ILIKE'%艾多沙班%'
OR item.ORDER_ITEM_CONTENT ILIKE'%达比加群酯%'
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_acag ON tmp.tmp_cvd_qctag_inp_avs_q_acag(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_tee;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_tee
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_tee
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--二尖瓣手术标志
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 二尖瓣手术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.06%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.22%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣成形%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣手术%'
)
--手术期间使用经食道超声心动图
AND EXISTS (
SELECT
1
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE
CAST ( report.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND report.encounter_type_no IN ('4')
AND (
RESULT.exam_item_name ILIKE'%经食道超声心动图%'
)
AND report.report_at between ss.OPERATION_START_AT and ss.OPERATION_END_AT  --手术期间使用经食道超声心动图
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_tee ON tmp.tmp_cvd_qctag_inp_avs_q_tee(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_eoai;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_q_eoai
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_q_eoai
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_avs_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE M.IS_DEL = 0
AND M.DISCHARGED_DATE >= DATE'2026-01-01' -- 统计区间：出院时间，左闭右开
AND M.DISCHARGED_DATE < DATE'2027-01-01'
AND M.MAHP_STATUS = 958566 --病案室已提交
--主动脉瓣置换术
AND EXISTS (
SELECT
1
FROM
ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE
ss.MAHP_DMTS_ID = M.MAHP_DMTS_ID
AND ss.is_del = 0
AND (-- 主动脉瓣置换术
CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.05%'
OR CAST ( ss.OPERATION_NO AS VARCHAR ) LIKE'35.21%'
OR CAST ( ss.OPERATION_NAME AS VARCHAR ) LIKE'%主动脉瓣置换%'
)
)
--有效瓣膜面积指数大于0.85cm2/m2
AND EXISTS (
SELECT
1
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE
CAST ( report.encounter_id AS VARCHAR ) = CAST ( M.encounter_id AS VARCHAR )
AND report.encounter_type_no IN ('1',
     '2')
AND (
( result.exam_findings ILIKE'%EOAI%' 
AND ( result.exam_findings ILIKE'%>0.85%' 
OR result.exam_findings ILIKE'%≥0.85%' 
OR result.exam_findings ILIKE'%大于0.85%' ) )
OR ( result.exam_findings ILIKE'%有效瓣口面积指数%' 
AND ( result.exam_findings ILIKE'%>0.85%' 
OR result.exam_findings ILIKE'%≥0.85%' 
OR result.exam_findings ILIKE'%大于0.85%' ) )
)
)
;
CREATE INDEX idx_cvd_qctag_inp_avs_q_eoai ON tmp.tmp_cvd_qctag_inp_avs_q_eoai(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_07_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_07_base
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
COHORT_MATCH smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_07_base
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
CAST(
CASE 
WHEN ck.ENCOUNTER_ID IS NOT NULL 
THEN 1 
ELSE 0 
END AS SMALLINT) AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_avs_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_avs_q_avs ck
ON m.ENCOUNTER_ID = ck.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = ck.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_avs_02_dx dx
ON m.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
AND dx.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_avs_03_doc doc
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
;
CREATE INDEX idx_cvd_qctag_inp_avs_07_base ON tmp.tmp_cvd_qctag_inp_avs_07_base(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_99_final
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
AVS_FLAG varchar(8),
UNPLAN_SURG_FLAG varchar(8),
TEE_FLAG varchar(8),
EOAI_FLAG varchar(8),
MV_24H_FLAG varchar(8),
DEEP_INF_FLAG varchar(8),
STROKE_FLAG varchar(8),
AKI_FLAG varchar(8),
DIS_ACGL_FLAG varchar(8),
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
INSERT INTO tmp.tmp_cvd_qctag_inp_avs_99_final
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
AVS_FLAG,
UNPLAN_SURG_FLAG,
TEE_FLAG,
EOAI_FLAG,
MV_24H_FLAG,
DEEP_INF_FLAG,
STROKE_FLAG,
AKI_FLAG,
DIS_ACGL_FLAG,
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
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_avs q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS AVS_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_reop q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS UNPLAN_SURG_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_tee q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS TEE_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_eoai q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS EOAI_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_mv24h q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS MV_24H_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_dsi q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DEEP_INF_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_stroke q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STROKE_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_aki q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS AKI_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_acag q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DIS_ACGL_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_avs_q_dth q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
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
b.COHORT_MATCH AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_avs_07_base b
;
CREATE INDEX idx_cvd_qctag_inp_avs_99_final ON tmp.tmp_cvd_qctag_inp_avs_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DELETE 
FROM public.CVD_QCTAG_INP_AVS t
USING tmp.tmp_cvd_qctag_inp_avs_main m,
     tmp.tmp_cvd_qctag_inp_avs_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_AVS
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
AVS_FLAG,
UNPLAN_SURG_FLAG,
TEE_FLAG,
EOAI_FLAG,
MV_24H_FLAG,
DEEP_INF_FLAG,
STROKE_FLAG,
AKI_FLAG,
DIS_ACGL_FLAG,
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
f.AVS_FLAG AS AVS_FLAG,
f.UNPLAN_SURG_FLAG AS UNPLAN_SURG_FLAG,
f.TEE_FLAG AS TEE_FLAG,
f.EOAI_FLAG AS EOAI_FLAG,
f.MV_24H_FLAG AS MV_24H_FLAG,
f.DEEP_INF_FLAG AS DEEP_INF_FLAG,
f.STROKE_FLAG AS STROKE_FLAG,
f.AKI_FLAG AS AKI_FLAG,
f.DIS_ACGL_FLAG AS DIS_ACGL_FLAG,
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_avs_99_final f
WHERE f.COHORT_MATCH = 1
AND f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_02_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_03_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_07_base;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_avs;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_dth;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_mv24h;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_dsi;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_stroke;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_reop;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_aki;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_acag;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_tee;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_q_eoai;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_99_final;
```

## 子作业 4 (job500801508213254149 - CVD_QCTAG_INP_CABG_60)

目标表：PUBLIC.CVD_QCTAG_INP_CABG


```sql
-- ============================================================
-- CVD_QCTAG_INP_CABG 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_CABG
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu；本脚本使用 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：H115/H116/H118/H121/H124/H127/H130/H133/H136/H139/H142/H145/H148/H151
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_CABG（57列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: SURGERY_AT/ID/NO/NAME、DEATH_AT 无对应SQL，不进入INSERT，保持目标列默认NULL
-- 说明: 每个标签的条件表达式均逐字取自工作簿 ODS_SQL，未改写其来源、关联、时间窗与文本匹配。
-- ============================================================
BEGIN;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_00_key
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
FROM ods_win60.mahp_dmts_main mahp
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_operation op
INNER JOIN ods_win60.mahp_dmts_main mahp
ON op.mahp_dmts_id = mahp.mahp_dmts_id
AND op.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_diagnosis d
INNER JOIN ods_win60.mahp_dmts_main mahp
ON d.mahp_dmts_id = mahp.mahp_dmts_id
AND d.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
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
;
CREATE INDEX idx_cvd_qctag_inp_cabg_00_key ON tmp.tmp_cvd_qctag_inp_cabg_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_cabg_main ON tmp.tmp_cvd_qctag_inp_cabg_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_01_org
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
FROM tmp.tmp_cvd_qctag_inp_cabg_main m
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
CREATE INDEX idx_cvd_qctag_inp_cabg_01_org ON tmp.tmp_cvd_qctag_inp_cabg_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_02_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_02_dx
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
FROM tmp.tmp_cvd_qctag_inp_cabg_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE dx.is_del = 0
AND dx.diagnosis_pri_sec_code = 98451
;
CREATE INDEX idx_cvd_qctag_inp_cabg_02_dx ON tmp.tmp_cvd_qctag_inp_cabg_02_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_03_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_03_doc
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
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_03_doc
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
FROM tmp.tmp_cvd_qctag_inp_cabg_main m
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
CREATE INDEX idx_cvd_qctag_inp_cabg_03_doc ON tmp.tmp_cvd_qctag_inp_cabg_03_doc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_cabg;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_cabg
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_cabg
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_cabg ON tmp.tmp_cvd_qctag_inp_cabg_q_cabg(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_dth;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_dth
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_dth
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
)
AND m.DISCHARGE_TYPE_CODE = 136924 --离院方式 = 死亡
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_dth ON tmp.tmp_cvd_qctag_inp_cabg_q_dth(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_mv24h;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_mv24h
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_mv24h
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
-- 术后连续机械通气≥24小时标志
AND exists(
SELECT 1
FROM ods_win60.inp_cli_order_item yzmx
INNER JOIN ods_win60.inp_cli_order yz ON yz.cli_order_id = yzmx.cli_order_id
WHERE yzmx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzmx.is_del = 0
AND  ORDER_ITEM_CONTENT ~ '气管插管|机械通气'
AND yz.is_Del = 0
-- 过滤无效医嘱状态
AND COALESCE(yz.cli_order_status,
     0) != 98440       --医嘱生命周期 != 已作废
and yz.TERMINATED_AT - ss.OPERATION_END_AT >= interval '24 hours'
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_mv24h ON tmp.tmp_cvd_qctag_inp_cabg_q_mv24h(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_dswi;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_dswi
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_dswi
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--胸骨深部感染标志
AND EXISTS (
SELECT 1
FROM  ods_win60.MAHP_DMTS_ICD_DIAGNOSIS d
WHERE d.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND d.IS_DEL = 0
AND
(d.diagnosis_name like '%胸骨深部%'
or d.diagnosis_name like '%纵隔炎%'
or d.diagnosis_name like '%胸骨后深部感染%'
or d.diagnosis_name like '%深部手术切口感染%'
)
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_dswi ON tmp.tmp_cvd_qctag_inp_cabg_q_dswi(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_stroke;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_stroke
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_stroke
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--脑卒中标志
AND EXISTS (
SELECT 1
FROM  ods_win60.MAHP_DMTS_ICD_DIAGNOSIS d
WHERE d.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND d.IS_DEL = 0
AND
( cast(d.diagnosis_no as varchar) like 'I60%'
or cast(d.diagnosis_no as varchar) like 'I61%'
or cast(d.diagnosis_no as varchar) like 'I62%'
or cast(d.diagnosis_no as varchar) like 'I63%'
or cast(d.diagnosis_no as varchar) like 'I64%'
)
AND d.ADMISSION_CONDITION_CODE = 64642 --入院病情 = 无
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_stroke ON tmp.tmp_cvd_qctag_inp_cabg_q_stroke(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_reop;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_reop
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_reop
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--非计划48小时以内重返手术室
AND EXISTS (
SELECT DISTINCT
t1.MAHP_DMTS_ID,
t1.operation_no,
t1.operation_start_at AS op_time1,
t2.operation_start_at AS op_time2,
t2.operation_start_at - t1.operation_start_at AS diff_time
FROM ods_win60.MAHP_DMTS_ICD_OPERATION t1
JOIN ods_win60.MAHP_DMTS_ICD_OPERATION t2
ON t1.MAHP_DMTS_ID = ss.MAHP_DMTS_ID
AND t1.MAHP_DMTS_ID = t2.MAHP_DMTS_ID
AND t1.operation_no = t2.operation_no
AND t2.operation_start_at > t1.operation_start_at -- 避免重复成对、自己连自己
AND t2.operation_start_at - t1.operation_start_at < interval '48 hours'
ORDER BY t1.MAHP_DMTS_ID,
     t1.operation_no
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_reop ON tmp.tmp_cvd_qctag_inp_cabg_q_reop(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_aki;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_aki
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_aki
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--急性肾衰竭标志
AND EXISTS (
SELECT 1
FROM  ods_win60.MAHP_DMTS_ICD_DIAGNOSIS d
WHERE d.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND d.IS_DEL = 0
AND
( cast(d.diagnosis_no as varchar) like 'N17%'
or cast(d.diagnosis_no as varchar) like 'N99.0%'
)
AND d.ADMISSION_CONDITION_CODE = 64642 --入院病情 = 无
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_aki ON tmp.tmp_cvd_qctag_inp_cabg_q_aki(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_pre_bb;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_pre_bb
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_pre_bb
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--术前24小时β受体阻滞剂使用标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order cli
inner join  ods_win60.inp_cli_order_item  item  on cli.cli_order_id=item.cli_order_id and cli.HOSPITAL_SOID=item.HOSPITAL_SOID
and cli.is_del=0 and item.is_del=0
AND  cli.cli_order_status != 98440   -- 过滤无效医嘱状态 != 已作废
WHERE
CAST ( item.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND
(
item.ORDER_ITEM_CONTENT ILIKE'%美托洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%比索洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%阿替洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%奈必洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%醋丁洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%倍他洛尔%'
)
and   ss.operation_start_at -cli.start_at >= interval '24 hours'  --术前24小时使用药物
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_pre_bb ON tmp.tmp_cvd_qctag_inp_cabg_q_pre_bb(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_transf;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_transf
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_transf
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--术中以及术后输血标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order cli
inner join  ods_win60.inp_cli_order_item  item  on cli.cli_order_id=item.cli_order_id and cli.HOSPITAL_SOID=item.HOSPITAL_SOID
and cli.is_del=0 and item.is_del=0
AND  cli.cli_order_status != 98440   -- 过滤无效医嘱状态 != 已作废
WHERE
CAST ( item.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND
(
item.ORDER_ITEM_CONTENT ILIKE'%输血%'
)
and  cli.start_at  >  ss.operation_start_at  --术中以及术后输血
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_transf ON tmp.tmp_cvd_qctag_inp_cabg_q_transf(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_ima;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_ima
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_ima
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--乳内动脉血管桥标志
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 单纯冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.16%'
)
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_ima ON tmp.tmp_cvd_qctag_inp_cabg_q_ima(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_post_asa;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_post_asa
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_post_asa
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--术后24小时内阿司匹林使用标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order cli
inner join  ods_win60.inp_cli_order_item  item  on cli.cli_order_id=item.cli_order_id and cli.HOSPITAL_SOID=item.HOSPITAL_SOID
and cli.is_del=0 and item.is_del=0
AND  cli.cli_order_status != 98440   -- 过滤无效医嘱状态 != 已作废
WHERE
CAST ( item.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND  item.ORDER_ITEM_CONTENT ILIKE'%阿司匹林%'
and cli.start_at - ss.operation_end_at < INTERVAL '24 hours'
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_post_asa ON tmp.tmp_cvd_qctag_inp_cabg_q_post_asa(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_statin_dc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_statin_dc
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_statin_dc
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--出院时他汀类药物使用标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order cli
inner join  ods_win60.inp_cli_order_item  item  on cli.cli_order_id=item.cli_order_id and cli.HOSPITAL_SOID=item.HOSPITAL_SOID
and cli.is_del=0 and item.is_del=0
and  cli.cli_order_scenario_code = 399201295 --医嘱场景代码：出院带药
AND  cli.cli_order_status != 98440   -- 过滤无效医嘱状态 != 已作废
WHERE
CAST ( item.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND (
--他汀类药物
item.ORDER_ITEM_CONTENT ILIKE'%阿托伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE'%氟伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE'%洛伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE'%匹伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE'%普伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE'%瑞舒伐他汀%'
OR item.ORDER_ITEM_CONTENT ILIKE'%辛伐他汀%'
)
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_statin_dc ON tmp.tmp_cvd_qctag_inp_cabg_q_statin_dc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_asa_dc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_asa_dc
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_asa_dc
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--出院时阿司匹林使用标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order cli
inner join  ods_win60.inp_cli_order_item  item  on cli.cli_order_id=item.cli_order_id and cli.HOSPITAL_SOID=item.HOSPITAL_SOID
and cli.is_del=0 and item.is_del=0
and  cli.cli_order_scenario_code = 399201295 --医嘱场景代码：出院带药
AND  cli.cli_order_status != 98440   -- 过滤无效医嘱状态 != 已作废
WHERE
CAST ( item.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND (
--阿司匹林
item.ORDER_ITEM_CONTENT ILIKE'%阿司匹林%'
)
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_asa_dc ON tmp.tmp_cvd_qctag_inp_cabg_q_asa_dc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_bb_dc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_q_bb_dc
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_q_bb_dc
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_cabg_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON k.ENCOUNTER_ID = m.encounter_id
AND k.SOURCE_HOSPITAL_SOID = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.DISCHARGED_DATE >= DATE '2026-01-01'           -- 统计区间：出院时间，左闭右开
AND m.DISCHARGED_DATE <  DATE '2027-01-01'
AND m.MAHP_STATUS = 958566 --病案室已提交
--单纯冠状动脉旁路移植术标志
AND exists(
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
-- 冠状动脉旁路移植
cast(ss.OPERATION_NO as varchar) LIKE '36.1%'
)
)
--排查其它心脏类手术
and not exists (
SELECT 1 
FROM ods_win60.MAHP_DMTS_ICD_OPERATION ss
WHERE ss.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ss.is_del = 0
AND (
/* ---- 瓣膜与间隔（35 整章建议全排） ---- */
cast(ss.OPERATION_NO as varchar) LIKE '35.%'
/* ---- 非 CABG 的心脏血管重建 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '36.2%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.9%'
OR cast(ss.OPERATION_NO as varchar) LIKE '36.0%'          -- 同次 PCI/支架；若医院允许 CABG+PCI 可删此行
/* ---- 心脏切开 / 病损切除 / 室壁瘤 / 移植 / VAD ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '37.1%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.3%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.4%'
OR cast(ss.OPERATION_NO as varchar) LIKE '37.5%'
OR (cast(ss.OPERATION_NO as varchar) LIKE '37.6%' 
AND cast(ss.OPERATION_NO as varchar) NOT LIKE '37.61%')  -- 保留 IABP 37.61，不排除
/* ---- 主动脉相关切开/剥脱/切除置换 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '38.04%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.14%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.15%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.34%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.35%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.44%'
OR cast(ss.OPERATION_NO as varchar) LIKE '38.45%'
/* ---- 大血管旁路 / 胸腹主动脉腔内修复 ---- */
OR cast(ss.OPERATION_NO as varchar) LIKE '39.21%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.22%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.23%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.24%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.25%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.28%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.71%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.73%'
OR cast(ss.OPERATION_NO as varchar) LIKE '39.78%'
)
--出院时β受体阻滞剂使用标志
AND EXISTS (
SELECT
1
FROM
ods_win60.inp_cli_order cli
inner join  ods_win60.inp_cli_order_item  item  on cli.cli_order_id=item.cli_order_id and cli.HOSPITAL_SOID=item.HOSPITAL_SOID
and cli.is_del=0 and item.is_del=0
and  cli.cli_order_scenario_code = 399201295 --医嘱场景代码：出院带药
AND  cli.cli_order_status != 98440   -- 过滤无效医嘱状态 != 已作废
WHERE
CAST ( item.encounter_id AS VARCHAR ) = CAST ( m.encounter_id AS VARCHAR )
AND (
--β受体阻滞剂
item.ORDER_ITEM_CONTENT ILIKE'%美托洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%比索洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%阿替洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%奈必洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%醋丁洛尔%'
OR item.ORDER_ITEM_CONTENT ILIKE'%倍他洛尔%'
)
)
)
;
CREATE INDEX idx_cvd_qctag_inp_cabg_q_bb_dc ON tmp.tmp_cvd_qctag_inp_cabg_q_bb_dc(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_07_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_07_base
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
COHORT_MATCH smallint
);
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_07_base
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
CAST(
CASE 
WHEN ck.ENCOUNTER_ID IS NOT NULL 
THEN 1 
ELSE 0 
END AS SMALLINT) AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_cabg_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_cabg_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_cabg_q_cabg ck
ON m.ENCOUNTER_ID = ck.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = ck.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_cabg_02_dx dx
ON m.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
AND dx.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_cabg_03_doc doc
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
;
CREATE INDEX idx_cvd_qctag_inp_cabg_07_base ON tmp.tmp_cvd_qctag_inp_cabg_07_base(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_99_final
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
CABG_FLAG varchar(8),
UNPLAN_SURG_FLAG varchar(8),
PRE_BB_24H_FLAG varchar(8),
PERI_BLD_FLAG varchar(8),
IMA_FLAG varchar(8),
POST_ASA_24H_FLAG varchar(8),
MV_24H_FLAG varchar(8),
DEEP_INF_FLAG varchar(8),
STROKE_FLAG varchar(8),
AKI_FLAG varchar(8),
DIS_STATIN_CABG_FLAG varchar(8),
DIS_ASA_CABG_FLAG varchar(8),
DIS_BB_CABG_FLAG varchar(8),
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
INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_99_final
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
CABG_FLAG,
UNPLAN_SURG_FLAG,
PRE_BB_24H_FLAG,
PERI_BLD_FLAG,
IMA_FLAG,
POST_ASA_24H_FLAG,
MV_24H_FLAG,
DEEP_INF_FLAG,
STROKE_FLAG,
AKI_FLAG,
DIS_STATIN_CABG_FLAG,
DIS_ASA_CABG_FLAG,
DIS_BB_CABG_FLAG,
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
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_cabg q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CABG_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_reop q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS UNPLAN_SURG_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_pre_bb q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PRE_BB_24H_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_transf q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PERI_BLD_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_ima q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS IMA_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_post_asa q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS POST_ASA_24H_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_mv24h q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS MV_24H_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_dswi q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DEEP_INF_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_stroke q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STROKE_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_aki q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS AKI_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_statin_dc q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DIS_STATIN_CABG_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_asa_dc q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DIS_ASA_CABG_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_bb_dc q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DIS_BB_CABG_FLAG,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_cvd_qctag_inp_cabg_q_dth q 
WHERE q.ENCOUNTER_ID = b.ENCOUNTER_ID_NATIVE 
AND q.SOURCE_HOSPITAL_SOID = b.SOURCE_HOSPITAL_SOID) 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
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
b.COHORT_MATCH AS COHORT_MATCH
FROM tmp.tmp_cvd_qctag_inp_cabg_07_base b
;
CREATE INDEX idx_cvd_qctag_inp_cabg_99_final ON tmp.tmp_cvd_qctag_inp_cabg_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
DELETE 
FROM public.CVD_QCTAG_INP_CABG t
USING tmp.tmp_cvd_qctag_inp_cabg_main m,
     tmp.tmp_cvd_qctag_inp_cabg_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_CABG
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
CABG_FLAG,
UNPLAN_SURG_FLAG,
PRE_BB_24H_FLAG,
PERI_BLD_FLAG,
IMA_FLAG,
POST_ASA_24H_FLAG,
MV_24H_FLAG,
DEEP_INF_FLAG,
STROKE_FLAG,
AKI_FLAG,
DIS_STATIN_CABG_FLAG,
DIS_ASA_CABG_FLAG,
DIS_BB_CABG_FLAG,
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
f.CABG_FLAG AS CABG_FLAG,
f.UNPLAN_SURG_FLAG AS UNPLAN_SURG_FLAG,
f.PRE_BB_24H_FLAG AS PRE_BB_24H_FLAG,
f.PERI_BLD_FLAG AS PERI_BLD_FLAG,
f.IMA_FLAG AS IMA_FLAG,
f.POST_ASA_24H_FLAG AS POST_ASA_24H_FLAG,
f.MV_24H_FLAG AS MV_24H_FLAG,
f.DEEP_INF_FLAG AS DEEP_INF_FLAG,
f.STROKE_FLAG AS STROKE_FLAG,
f.AKI_FLAG AS AKI_FLAG,
f.DIS_STATIN_CABG_FLAG AS DIS_STATIN_CABG_FLAG,
f.DIS_ASA_CABG_FLAG AS DIS_ASA_CABG_FLAG,
f.DIS_BB_CABG_FLAG AS DIS_BB_CABG_FLAG,
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_cabg_99_final f
WHERE f.COHORT_MATCH = 1
AND f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_02_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_03_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_07_base;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_cabg;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_dth;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_mv24h;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_dswi;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_stroke;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_reop;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_aki;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_pre_bb;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_transf;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_ima;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_post_asa;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_statin_dc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_asa_dc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_q_bb_dc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_99_final;
```

## 子作业 5 (job500801508213254150 - CVD_QCTAG_INP_CHD_60)

目标表：PUBLIC.CVD_QCTAG_INP_CHD


```sql
-- ============================================================
-- CVD_QCTAG_INP_CHD 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_CHD
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60；本脚本使用 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：第 244、245、247、248、250、251、253、254、256、257、259、260、262、263、265、266 行
--       共 16 个单元格（10 个标签），重复 CHD_FLAG 单元格分别登记，只取数一次
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_CHD（54 列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: VASC_COMP_CHD_FLAG、DEATH_AT 无工作簿 SQL 且无现场可验证来源，不进入 INSERT，目标列保持 NULL
-- ============================================================
BEGIN;
-- ------------------------------------------------------------
-- 00 受影响就诊键：先按实际源表收集变更键（每段不超过 4 张表）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_00_key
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
FROM ods_win60.mahp_dmts_main mahp
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_operation op
INNER JOIN ods_win60.mahp_dmts_main mahp
ON op.mahp_dmts_id = mahp.mahp_dmts_id
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_diagnosis dx
INNER JOIN ods_win60.mahp_dmts_main mahp
ON dx.mahp_dmts_id = mahp.mahp_dmts_id
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_cli_order cli
INNER JOIN ods_win60.inpatient_encounter ie
ON cli.encounter_id = ie.encounter_id
AND cli.hospital_soid = ie.hospital_soid
WHERE cli.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_cli_order_item item
INNER JOIN ods_win60.inpatient_encounter ie
ON item.encounter_id = ie.encounter_id
AND item.hospital_soid = ie.hospital_soid
WHERE item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
FROM ods_win60.inpatient_participant ip
INNER JOIN ods_win60.inpatient_encounter ie
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
WHERE ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.employee_info emp
INNER JOIN ods_win60.inpatient_participant ip
ON emp.employee_id = ip.employee_id
AND emp.hospital_soid = ip.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
WHERE emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_cvd_qctag_inp_chd_00_key ON tmp.tmp_cvd_qctag_inp_chd_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- main 主临时表：只保存目标就诊键与系统标识
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_chd_main ON tmp.tmp_cvd_qctag_inp_chd_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 01 机构与院区映射：院区取 hos.id，机构取 org.id（缺机构回落 1）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_01_org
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
FROM tmp.tmp_cvd_qctag_inp_chd_main m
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
CREATE INDEX idx_cvd_qctag_inp_chd_01_org ON tmp.tmp_cvd_qctag_inp_chd_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 02 就诊基础字段：患者、性别、科室、入出院时间、就诊类型与审计字段
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_02_enc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_02_enc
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
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_02_enc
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
LOCAL_TABLE_CREATED_AT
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
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN ods_win60.organization ad
ON ie.adm_dept_id = ad.org_id
AND ie.hospital_soid = ad.hospital_soid
AND ad.is_del = 0
LEFT JOIN public.value_set et
ON CAST(ie.encounter_type_code AS VARCHAR) = et.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
;
CREATE INDEX idx_cvd_qctag_inp_chd_02_enc ON tmp.tmp_cvd_qctag_inp_chd_02_enc(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 03 病案首页记录：同就诊的病案行及其出院类型与审计时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_03_mahp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_03_mahp
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
DISCHARGED_DATE timestamp,
MAHP_STATUS NUMERIC(19,
    0),
DISCHARGE_TYPE_CODE NUMERIC(19,
    0),
SOURCE_TABLE_CREATED_AT varchar(64),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_03_mahp
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DISCHARGED_DATE,
MAHP_STATUS,
DISCHARGE_TYPE_CODE,
SOURCE_TABLE_CREATED_AT,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mahp.mahp_dmts_id AS MAHP_DMTS_ID,
mahp.discharged_date AS DISCHARGED_DATE,
mahp.mahp_status AS MAHP_STATUS,
mahp.discharge_type_code AS DISCHARGE_TYPE_CODE,
CAST(mahp.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY mahp.lake_modified_at DESC NULLS LAST,
     mahp.mahp_dmts_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN ods_win60.mahp_dmts_main mahp
ON m.ENCOUNTER_ID = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
WHERE mahp.is_del = 0
;
CREATE INDEX idx_cvd_qctag_inp_chd_03_mahp ON tmp.tmp_cvd_qctag_inp_chd_03_mahp(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_chd_03_mahp_id ON tmp.tmp_cvd_qctag_inp_chd_03_mahp(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 04 先心病介入手术：工作簿手术编码 35.5% / 35.4200x003% / 36.9900x012%
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_04_chd_op;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_04_chd_op
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
OP_ID NUMERIC(19,
    0),
OP_NO varchar(64),
OP_NAME varchar(256),
OP_START_AT timestamp,
OP_END_AT timestamp,
OP_SEQ_NO NUMERIC(19,
    0),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_04_chd_op
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
OP_ID,
OP_NO,
OP_NAME,
OP_START_AT,
OP_END_AT,
OP_SEQ_NO,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
op.mahp_dmts_icd_operation_id AS OP_ID,
op.operation_no AS OP_NO,
op.operation_name AS OP_NAME,
op.operation_start_at AS OP_START_AT,
op.operation_end_at AS OP_END_AT,
op.seq_no AS OP_SEQ_NO,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY op.operation_start_at NULLS LAST,
     op.seq_no NULLS LAST,
op.mahp_dmts_icd_operation_id) AS RN
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mh.MAHP_DMTS_ID
WHERE op.is_del = 0
AND (   CAST(op.operation_no AS VARCHAR) LIKE '35.5%'
OR CAST(op.operation_no AS VARCHAR) LIKE '35.4200x003%'
OR CAST(op.operation_no AS VARCHAR) LIKE '36.9900x012%')
;
CREATE INDEX idx_cvd_qctag_inp_chd_04_chd_op ON tmp.tmp_cvd_qctag_inp_chd_04_chd_op(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_chd_04_chd_op_id ON tmp.tmp_cvd_qctag_inp_chd_04_chd_op(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 05 病案诊断明细：先心病、ASD/VSD、严重房室传导阻滞及介入并发症分类
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_05_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_05_dx
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
DIAG_ID NUMERIC(19,
    0),
DIAG_NO varchar(64),
DIAG_NAME varchar(256),
DIAG_SEQ_NO NUMERIC(19,
    0),
ADMISSION_CONDITION_CODE NUMERIC(19,
    0),
IS_CHD_DX smallint,
IS_ASD_VSD_DX smallint,
IS_SEVERE_AVB_DX smallint,
IS_DEVI_DX smallint,
IS_HEMOLYSIS_DX smallint,
IS_CARDIAC_TAMP_DX smallint,
IS_PRIMARY_DX smallint,
PRIMARY_RANK BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_05_dx
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DIAG_ID,
DIAG_NO,
DIAG_NAME,
DIAG_SEQ_NO,
ADMISSION_CONDITION_CODE,
IS_CHD_DX,
IS_ASD_VSD_DX,
IS_SEVERE_AVB_DX,
IS_DEVI_DX,
IS_HEMOLYSIS_DX,
IS_CARDIAC_TAMP_DX,
IS_PRIMARY_DX,
PRIMARY_RANK
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
dx.mahp_dmts_icd_diagnosis_id AS DIAG_ID,
CAST(dx.diagnosis_no AS VARCHAR) AS DIAG_NO,
dx.diagnosis_name AS DIAG_NAME,
dx.seq_no AS DIAG_SEQ_NO,
dx.admission_condition_code AS ADMISSION_CONDITION_CODE,
CAST(
CASE 
WHEN    CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.0%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.1%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.2%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q22.1%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q25.0%'
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_CHD_DX,
CAST(
CASE 
WHEN    CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.0%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.1%'
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_ASD_VSD_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_name AS VARCHAR) LIKE '%传导阻滞%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%房室传导%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_SEVERE_AVB_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_name AS VARCHAR) LIKE '%封堵器%移位%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%封堵器%脱落%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_DEVI_DX,
CAST(
CASE 
WHEN CAST(dx.diagnosis_name AS VARCHAR) LIKE '%溶血%'
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_HEMOLYSIS_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_name AS VARCHAR) LIKE '%心脏%压塞%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%心脏%填塞%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_CARDIAC_TAMP_DX,
CAST(
CASE 
WHEN dx.diag_primary_flag_code = 98451 
OR dx.seq_no = 1
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_PRIMARY_DX,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY 
CASE 
WHEN dx.diag_primary_flag_code = 98451 
THEN 0 
ELSE 1 
END,
dx.seq_no NULLS LAST,
     dx.mahp_dmts_icd_diagnosis_id) AS PRIMARY_RANK
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dx
ON dx.mahp_dmts_id = mh.MAHP_DMTS_ID
WHERE dx.is_del = 0
;
CREATE INDEX idx_cvd_qctag_inp_chd_05_dx ON tmp.tmp_cvd_qctag_inp_chd_05_dx(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_chd_05_dx_id ON tmp.tmp_cvd_qctag_inp_chd_05_dx(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 06 住院医嘱输血明细：医嘱内容含输血且医嘱未作废，保留医嘱开立时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_06_order;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_06_order
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
CLI_ORDER_ID NUMERIC(19,
    0),
ORDER_START_AT timestamp,
ORDER_ITEM_CONTENT varchar(512)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_06_order
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
CLI_ORDER_ID,
ORDER_START_AT,
ORDER_ITEM_CONTENT
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
cli.cli_order_id AS CLI_ORDER_ID,
cli.start_at AS ORDER_START_AT,
item.order_item_content AS ORDER_ITEM_CONTENT
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = m.ENCOUNTER_ID
AND item.hospital_soid = m.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = item.cli_order_id
AND cli.hospital_soid = item.hospital_soid
WHERE item.is_del = 0
AND cli.is_del = 0
AND cli.cli_order_status != 98440
AND item.order_item_content ILIKE '%输血%'
;
CREATE INDEX idx_cvd_qctag_inp_chd_06_order ON tmp.tmp_cvd_qctag_inp_chd_06_order(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 07 先心病介入病案口径：2026 年出院、病案室已提交、命中介入手术与先心病诊断
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
DISCHARGE_TYPE_CODE NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DISCHARGE_TYPE_CODE
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
mh.DISCHARGE_TYPE_CODE
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_04_chd_op op
ON op.MAHP_DMTS_ID = mh.MAHP_DMTS_ID
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_05_dx dx
ON dx.MAHP_DMTS_ID = mh.MAHP_DMTS_ID
WHERE mh.MAHP_STATUS = 958566
AND mh.DISCHARGED_DATE >= DATE '2026-01-01'
AND mh.DISCHARGED_DATE < DATE '2027-01-01'
AND dx.IS_CHD_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_07_mahp_cohort ON tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 08 先心病介入治疗队列：CHD_FLAG 的成员集合
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_08_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_08_cohort
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_08_cohort
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort c
;
CREATE INDEX idx_cvd_qctag_inp_chd_08_cohort ON tmp.tmp_cvd_qctag_inp_chd_08_cohort(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 09 治疗成功：离院方式为医嘱离院或医嘱转院
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_09_chd_success;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_09_chd_success
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_09_chd_success
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort c
WHERE c.DISCHARGE_TYPE_CODE IN (136920,
     136921)
;
CREATE INDEX idx_cvd_qctag_inp_chd_09_chd_success ON tmp.tmp_cvd_qctag_inp_chd_09_chd_success(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 10 住院死亡：离院方式为死亡
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_10_disch_death;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_10_disch_death
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_10_disch_death
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort c
WHERE c.DISCHARGE_TYPE_CODE = 136924
;
CREATE INDEX idx_cvd_qctag_inp_chd_10_disch_death ON tmp.tmp_cvd_qctag_inp_chd_10_disch_death(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 11 ASD/VSD 介入：诊断编码 Q21.0 或 Q21.1
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_ASD_VSD_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_11_asd_vsd ON tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 12 严重房室传导阻滞：诊断名称命中且入院病情为无
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_12_avb;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_12_avb
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_12_avb
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_SEVERE_AVB_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_12_avb ON tmp.tmp_cvd_qctag_inp_chd_12_avb(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 13 封堵器移位或脱落
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_13_devi;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_13_devi
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_13_devi
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_DEVI_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_13_devi ON tmp.tmp_cvd_qctag_inp_chd_13_devi(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 14 溶血
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_14_hemolysis;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_14_hemolysis
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_14_hemolysis
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_HEMOLYSIS_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_14_hemolysis ON tmp.tmp_cvd_qctag_inp_chd_14_hemolysis(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 15 心脏压塞或填塞
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_CARDIAC_TAMP_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_15_cardiac_tamp ON tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 16 术后输血：输血医嘱开立时间晚于先心病介入手术结束时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_16_transfusion;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_16_transfusion
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_16_transfusion
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
op.ENCOUNTER_ID_NATIVE,
op.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_04_chd_op op
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_06_order od
ON od.ENCOUNTER_ID_NATIVE = op.ENCOUNTER_ID_NATIVE
AND od.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
WHERE od.ORDER_START_AT > op.OP_END_AT
;
CREATE INDEX idx_cvd_qctag_inp_chd_16_transfusion ON tmp.tmp_cvd_qctag_inp_chd_16_transfusion(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 17 非计划二次手术：同一病案同一手术编码存在更晚的手术开始时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_operation t1
ON t1.mahp_dmts_id = mh.MAHP_DMTS_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation t2
ON t2.mahp_dmts_id = t1.mahp_dmts_id
AND t2.operation_no = t1.operation_no
AND t2.operation_start_at > t1.operation_start_at
;
CREATE INDEX idx_cvd_qctag_inp_chd_17_unplan_surg ON tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 18 主要诊断：病案主要诊断，按主要诊断标志优先、诊断序号兜底
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_18_diag_primary;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_18_diag_primary
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_18_diag_primary
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID,
dx.DIAG_NO AS PRIMARY_DIAG_NO,
dx.DIAG_NAME AS PRIMARY_DIAG_NAME
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_PRIMARY_DX = 1
AND dx.PRIMARY_RANK = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_18_diag_primary ON tmp.tmp_cvd_qctag_inp_chd_18_diag_primary(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 19 主治医师：住院参与人主治类型 1000096 关联人员主档
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_19_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_19_doc
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_19_doc
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
emp.employee_no AS ATTENDING_DOCTOR_NO,
emp.employee_name AS ATTENDING_DOCTOR_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY ip.participant_at DESC NULLS LAST,
     ip.inpat_participant_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_chd_main m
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
CREATE INDEX idx_cvd_qctag_inp_chd_19_doc ON tmp.tmp_cvd_qctag_inp_chd_19_doc(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 99 最终结果：队列驱动，组合基础字段、手术字段与各标签
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_99_final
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
SURGERY_AT timestamp,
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
SURGERY_ID varchar(64),
SURGERY_NO varchar(64),
SURGERY_NAME varchar(128),
UNPLAN_SURG_FLAG varchar(8),
CHD_FLAG varchar(8),
CHD_SUCCESS_FLAG varchar(8),
ASD_VSD_INTERV_FLAG varchar(8),
PERI_BLD_FLAG varchar(8),
CARDIAC_TAMP_FLAG varchar(8),
AVB_FLAG varchar(8),
DEVI_FLAG varchar(8),
HEMOLYSIS_FLAG varchar(8),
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
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_99_final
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
SURGERY_AT,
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
SURGERY_ID,
SURGERY_NO,
SURGERY_NAME,
UNPLAN_SURG_FLAG,
CHD_FLAG,
CHD_SUCCESS_FLAG,
ASD_VSD_INTERV_FLAG,
PERI_BLD_FLAG,
CARDIAC_TAMP_FLAG,
AVB_FLAG,
DEVI_FLAG,
HEMOLYSIS_FLAG,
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
SOURCE_HOSPITAL_SOID
)
SELECT
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
CAST(op.OP_START_AT AS timestamp) AS SURGERY_AT,
b.ADMIT_AT AS ADMIT_AT,
b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
doc.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
doc.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
doc.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
CAST(dp.PRIMARY_DIAG_NO AS varchar(64)) AS PRIMARY_DIAG_NO,
CAST(dp.PRIMARY_DIAG_NAME AS varchar(128)) AS PRIMARY_DIAG_NAME,
CAST(op.OP_ID AS varchar(64)) AS SURGERY_ID,
CAST(op.OP_NO AS varchar(64)) AS SURGERY_NO,
CAST(op.OP_NAME AS varchar(128)) AS SURGERY_NAME,
CAST(
CASE 
WHEN up.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS UNPLAN_SURG_FLAG,
CAST(
CASE 
WHEN c.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CHD_FLAG,
CAST(
CASE 
WHEN sc.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CHD_SUCCESS_FLAG,
CAST(
CASE 
WHEN av.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS ASD_VSD_INTERV_FLAG,
CAST(
CASE 
WHEN pb.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PERI_BLD_FLAG,
CAST(
CASE 
WHEN ct.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CARDIAC_TAMP_FLAG,
CAST(
CASE 
WHEN ab.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS AVB_FLAG,
CAST(
CASE 
WHEN dv.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DEVI_FLAG,
CAST(
CASE 
WHEN hm.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS HEMOLYSIS_FLAG,
CAST(
CASE 
WHEN dd.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
'1' AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
b.IS_SYNC AS IS_SYNC,
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
CAST(mh.SOURCE_TABLE_CREATED_AT AS varchar(64)) AS SOURCE_TABLE_CREATED_AT,
CAST(b.LOCAL_TABLE_CREATED_AT AS varchar(64)) AS LOCAL_TABLE_CREATED_AT,
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_02_enc b
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_08_cohort c
ON b.ENCOUNTER_ID_NATIVE = c.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON b.ENCOUNTER_ID_NATIVE = mh.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
AND mh.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_04_chd_op op
ON b.ENCOUNTER_ID_NATIVE = op.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
AND op.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_18_diag_primary dp
ON b.ENCOUNTER_ID_NATIVE = dp.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dp.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_19_doc doc
ON b.ENCOUNTER_ID_NATIVE = doc.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = doc.SOURCE_HOSPITAL_SOID
AND doc.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_09_chd_success sc
ON b.ENCOUNTER_ID_NATIVE = sc.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = sc.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_10_disch_death dd
ON b.ENCOUNTER_ID_NATIVE = dd.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dd.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd av
ON b.ENCOUNTER_ID_NATIVE = av.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = av.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_12_avb ab
ON b.ENCOUNTER_ID_NATIVE = ab.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ab.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_13_devi dv
ON b.ENCOUNTER_ID_NATIVE = dv.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dv.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_14_hemolysis hm
ON b.ENCOUNTER_ID_NATIVE = hm.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = hm.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp ct
ON b.ENCOUNTER_ID_NATIVE = ct.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ct.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_16_transfusion pb
ON b.ENCOUNTER_ID_NATIVE = pb.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = pb.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg up
ON b.ENCOUNTER_ID_NATIVE = up.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = up.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_chd_99_final ON tmp.tmp_cvd_qctag_inp_chd_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 删除与插入：同一事务内先按主键清理本批历史行，再从结果临时表插入
-- ------------------------------------------------------------
DELETE 
FROM public.CVD_QCTAG_INP_CHD t
USING tmp.tmp_cvd_qctag_inp_chd_main m,
     tmp.tmp_cvd_qctag_inp_chd_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_CHD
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
SURGERY_AT,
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
SURGERY_ID,
SURGERY_NO,
SURGERY_NAME,
UNPLAN_SURG_FLAG,
CHD_FLAG,
CHD_SUCCESS_FLAG,
ASD_VSD_INTERV_FLAG,
PERI_BLD_FLAG,
CARDIAC_TAMP_FLAG,
AVB_FLAG,
DEVI_FLAG,
HEMOLYSIS_FLAG,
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
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者标识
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
f.SURGERY_AT AS SURGERY_AT,
     -- 手术时间
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室标识
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编号
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室标识
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医师标识
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医师编号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医师姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主要诊断编码
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主要诊断名称
f.SURGERY_ID AS SURGERY_ID,
     -- 手术标识
f.SURGERY_NO AS SURGERY_NO,
     -- 手术编码
f.SURGERY_NAME AS SURGERY_NAME,
     -- 手术名称
f.UNPLAN_SURG_FLAG AS UNPLAN_SURG_FLAG,
     -- 非计划二次手术标志
f.CHD_FLAG AS CHD_FLAG,
     -- 先心病介入治疗标志
f.CHD_SUCCESS_FLAG AS CHD_SUCCESS_FLAG,
     -- 先心病介入治疗成功标志
f.ASD_VSD_INTERV_FLAG AS ASD_VSD_INTERV_FLAG,
     -- ASD/VSD 介入标志
f.PERI_BLD_FLAG AS PERI_BLD_FLAG,
     -- 术后输血标志
f.CARDIAC_TAMP_FLAG AS CARDIAC_TAMP_FLAG,
     -- 心脏压塞标志
f.AVB_FLAG AS AVB_FLAG,
     -- 严重房室传导阻滞标志
f.DEVI_FLAG AS DEVI_FLAG,
     -- 封堵器移位或脱落标志
f.HEMOLYSIS_FLAG AS HEMOLYSIS_FLAG,
     -- 溶血标志
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
     -- 住院死亡标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构标识
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区映射标识
f.SYS_SOID AS SYS_SOID,
     -- 系统标识
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 数据来源系统
f.IS_SYNC AS IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表更新时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表更新时间
FROM tmp.tmp_cvd_qctag_inp_chd_99_final f
WHERE f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_02_enc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_03_mahp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_04_chd_op;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_05_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_06_order;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_08_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_09_chd_success;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_10_disch_death;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_12_avb;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_13_devi;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_14_hemolysis;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_16_transfusion;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_18_diag_primary;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_19_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_99_final;
```

## 子作业 6 (job500801508213254153 - CVD_QCTAG_INP_EVAR_60)

目标表：PUBLIC.CVD_QCTAG_INP_EVAR


```sql
-- 医技来源调整：参照 DataFactory 历史版本 v5（2026-11-17 18:18:36）的 public 报告表及字段映射
-- 保留本地其他业务条件、统计窗口、标签和目标落地逻辑，报告明细按 medtech_rpt_id + sys_soid + hospital_soid 关联
-- public 报告与明细分别捕获 local_table_created_at 增量，不对增量捕获过滤逻辑删除
-- ============================================================
-- CVD_QCTAG_INP_EVAR 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_EVAR
-- 源库: ods_win60 + public.medtech_ris_report / medtech_ris_report_result
-- 目标库: public
-- 规则: 主临时表捕获 ODS lake_modified_at 及 public 医技报告 local_table_created_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 取数依据: 01 质量指标核查协作_心血管ODS_SQL补全.xlsx [心血管专业] 第208-242行 ODS_SQL
-- ============================================================
-- 原口径保留说明
--   1. 入口为病案主表 MAHP_DMTS_MAIN：IS_DEL = 0、MAHP_STATUS = 958566、2026 出院窗口，按 ODS_SQL 原样保留
--   2. 腔内修复术条件为 operation_no LIKE 39.71%/39.73% 及主动脉腔内修复/覆膜支架/主动脉支架/EVAR 文本
--   3. 术后机械通气、非计划二次手术、内漏/卒中/肾衰/脊髓损伤/心梗、30天CTA、术前β与他汀均按原嵌套 EXISTS 条件拆为等价明细表
--   4. 无 ODS 来源的 DEATH_AT、FU_30D_EVAR_FLAG 按已授权可空字段保留 NULL，未知不记为否
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_00_ris_person_changed;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_00_ris_person_changed (
PERSON_ID_KEY varchar(64),
PERSON_ID_NUM numeric(19,
     0)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_00_ris_person_changed
(
PERSON_ID_KEY,
PERSON_ID_NUM
)
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_KEY,
CAST(report.person_id AS NUMERIC(19,
     0)) AS PERSON_ID_NUM
FROM public.medtech_ris_report report
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id ~ '^[0-9]+$'
UNION
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_KEY,
CAST(report.person_id AS NUMERIC(19,
     0)) AS PERSON_ID_NUM
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id ~ '^[0-9]+$';
-- ============================================================
-- 00 主临时表：按实际源收集变更键后回连住院就诊主表确定目标键与机构
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_main (
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
     0),
PERSON_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
PERSON_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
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
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mahp
ON mahp.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mahp
ON mahp.encounter_id = ie.encounter_id
INNER JOIN ods_win60.mahp_dmts_icd_operation mahp_op
ON mahp_op.mahp_dmts_id = mahp.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mahp_op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mahp
ON mahp.encounter_id = ie.encounter_id
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis mahp_diag
ON mahp_diag.mahp_dmts_id = mahp.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mahp_diag.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item ord_item
ON ord_item.encounter_id = ie.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON ord.cli_order_id = ord_item.cli_order_id
AND ord.hospital_soid = ord_item.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ord_item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_participant participant
ON ie.encounter_id = participant.encounter_id
AND participant.is_del = 0
AND participant.inpat_participant_type_code = 1000096
LEFT JOIN ods_win60.employee_info emp
ON participant.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
participant.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis diag
ON diag.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
diag.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN tmp.tmp_cvd_qctag_inp_evar_00_ris_person_changed pc
ON ie.person_id = pc.PERSON_ID_NUM
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.person_id IS NOT NULL;
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_main_key
ON tmp.tmp_cvd_qctag_inp_evar_main (ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_main_num
ON tmp.tmp_cvd_qctag_inp_evar_main (ENCOUNTER_ID_NUM);
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_main_person
ON tmp.tmp_cvd_qctag_inp_evar_main (PERSON_ID);
-- ============================================================
-- 01 住院就诊基础明细：出院窗口与删除状态按 ODS_SQL 保留
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_01_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_01_base (
ENCOUNTER_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
FULL_NAME varchar(128),
BIRTH_DATE date,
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
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
LAKE_MODIFIED_AT timestamp
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_01_base
(
ENCOUNTER_ID,
PERSON_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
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
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(ie.encounter_type_code AS varchar(64)) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.full_name AS varchar(128)) AS FULL_NAME,
CAST(ie.birth_date AS date) AS BIRTH_DATE,
CAST(ie.gender_code AS varchar(64)) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
ie.admitted_at AS ADMIT_AT,
CAST(ie.adm_dept_id AS varchar(64)) AS ADMIT_DEPT_ID,
CAST(ie.current_dept_no AS varchar(32)) AS ADMIT_DEPT_NO,
CAST(ie.current_dept_name AS varchar(64)) AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS varchar(64)) AS DISCH_DEPT_ID,
CAST(ie.current_dept_no AS varchar(32)) AS DISCH_DEPT_NO,
CAST(ie.current_dept_name AS varchar(64)) AS DISCH_DEPT_NAME,
CAST(ie.source_hospital_area_id AS varchar(64)) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS varchar(64)) AS HOSPITAL_AREA_NO,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
CAST(ie.is_del AS smallint) AS IS_DEL,
ie.created_at AS CREATED_AT,
ie.modified_at AS MODIFIED_AT,
ie.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS varchar) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.discharged_from_hospital_at >= TIMESTAMP '2026-01-01 00:00:00'
AND ie.discharged_from_hospital_at < TIMESTAMP '2027-01-01 00:00:00';
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_01_key
ON tmp.tmp_cvd_qctag_inp_evar_01_base (ENCOUNTER_ID);
-- ============================================================
-- 02 主诊断：主诊断标识 98451 与排序兜底沿用原实现
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_02_primary_diag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_02_primary_diag (
ENCOUNTER_ID varchar(64),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_02_primary_diag
(
ENCOUNTER_ID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(diag.diagnosis_no AS varchar(64)) AS PRIMARY_DIAG_NO,
CAST(diag.diagnosis_desc AS varchar(128)) AS PRIMARY_DIAG_NAME
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis diag
ON diag.encounter_id = m.ENCOUNTER_ID_NUM
WHERE
diag.diagnosis_pri_sec_code = 98451
AND COALESCE(diag.is_del,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
diag.seq_no NULLS LAST,
diag.current_diagnosis_seq_no NULLS LAST,
diag.diagnosis_date DESC NULLS LAST,
diag.patient_encounter_diagnosis_id DESC NULLS LAST;
-- ============================================================
-- 03 主治医生：inpatient_participant 主治类型 1000096 关联 employee_info
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_03_provider;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_03_provider (
ENCOUNTER_ID varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_03_provider
(
ENCOUNTER_ID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(participant.employee_id AS varchar(64)) AS ATTENDING_DOCTOR_ID,
CAST(emp.employee_no AS varchar(64)) AS ATTENDING_DOCTOR_NO,
CAST(emp.employee_name AS varchar(128)) AS ATTENDING_DOCTOR_NAME
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN ods_win60.inpatient_participant participant
ON ie.encounter_id = participant.encounter_id
AND participant.is_del = 0
AND participant.inpat_participant_type_code = 1000096
LEFT JOIN ods_win60.employee_info emp
ON participant.employee_id = emp.employee_id
ORDER BY
m.ENCOUNTER_ID,
participant.order_num ASC NULLS LAST,
participant.participant_at DESC NULLS LAST,
participant.created_at DESC NULLS LAST;
-- ============================================================
-- 04 腔内修复术明细：病案主表入口 + EVAR 术式条件，供各标签复用
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_04_evar_operation;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_04_evar_operation (
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
     0),
PERSON_ID varchar(64),
MAHP_DMTS_ID numeric(19,
     0),
OPERATION_ID numeric(19,
     0),
OPERATION_NO varchar(64),
OPERATION_NAME varchar(128),
OPERATION_START_AT timestamp,
OPERATION_END_AT timestamp,
OPERATION_PERFORMED_AT timestamp,
PRIMARY_OPERATION_FLAG numeric,
DISCHARGE_TYPE_CODE numeric
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_04_evar_operation
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
PERSON_ID,
MAHP_DMTS_ID,
OPERATION_ID,
OPERATION_NO,
OPERATION_NAME,
OPERATION_START_AT,
OPERATION_END_AT,
OPERATION_PERFORMED_AT,
PRIMARY_OPERATION_FLAG,
DISCHARGE_TYPE_CODE
)
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(mahp.person_id AS varchar(64)) AS PERSON_ID,
mahp.mahp_dmts_id AS MAHP_DMTS_ID,
mahp_op.mahp_dmts_icd_operation_id AS OPERATION_ID,
CAST(mahp_op.operation_no AS varchar(64)) AS OPERATION_NO,
CAST(mahp_op.operation_name AS varchar(128)) AS OPERATION_NAME,
mahp_op.operation_start_at AS OPERATION_START_AT,
mahp_op.operation_end_at AS OPERATION_END_AT,
mahp_op.operation_performed_at AS OPERATION_PERFORMED_AT,
mahp_op.primary_operation_flag AS PRIMARY_OPERATION_FLAG,
mahp.discharge_type_code AS DISCHARGE_TYPE_CODE
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN ods_win60.mahp_dmts_main mahp
ON mahp.encounter_id = ie.encounter_id
AND mahp.is_del = 0
AND mahp.mahp_status = 958566
INNER JOIN ods_win60.mahp_dmts_icd_operation mahp_op
ON mahp_op.mahp_dmts_id = mahp.mahp_dmts_id
AND mahp_op.is_del = 0
WHERE
mahp.discharged_date >= DATE '2026-01-01'
AND mahp.discharged_date < DATE '2027-01-01'
AND (
CAST(mahp_op.operation_no AS varchar) LIKE '39.71%'
OR CAST(mahp_op.operation_no AS varchar) LIKE '39.73%'
OR CAST(mahp_op.operation_name AS varchar) LIKE '%主动脉%腔内%修复%'
OR CAST(mahp_op.operation_name AS varchar) LIKE '%主动脉覆膜支架%'
OR CAST(mahp_op.operation_name AS varchar) LIKE '%主动脉支架%'
OR CAST(mahp_op.operation_name AS varchar) LIKE '%EVAR%'
);
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_04_key
ON tmp.tmp_cvd_qctag_inp_evar_04_evar_operation (ENCOUNTER_ID);
-- ============================================================
-- 05 手术字段：优先主手术标识，其次最早手术时间，每次就诊取一条
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_05_primary_surgery;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_05_primary_surgery (
ENCOUNTER_ID varchar(64),
SURGERY_ID varchar(64),
SURGERY_NO varchar(64),
SURGERY_NAME varchar(128),
SURGERY_AT timestamp
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_05_primary_surgery
(
ENCOUNTER_ID,
SURGERY_ID,
SURGERY_NO,
SURGERY_NAME,
SURGERY_AT
)
SELECT DISTINCT ON (op.ENCOUNTER_ID)
op.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(op.OPERATION_ID AS varchar(64)) AS SURGERY_ID,
op.OPERATION_NO AS SURGERY_NO,
op.OPERATION_NAME AS SURGERY_NAME,
COALESCE(op.OPERATION_START_AT,
     op.OPERATION_PERFORMED_AT) AS SURGERY_AT
FROM tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op
ORDER BY
op.ENCOUNTER_ID,
CASE 
WHEN op.PRIMARY_OPERATION_FLAG = 98175 
THEN 0 
ELSE 1 
END ASC,
COALESCE(op.OPERATION_START_AT,
     op.OPERATION_PERFORMED_AT) ASC NULLS LAST,
op.OPERATION_ID ASC NULLS LAST;
-- ============================================================
-- 06 EVAR 手术标志：命中腔内修复术入口
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_06_evar_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_06_evar_flag (
ENCOUNTER_ID varchar(64),
EVAR_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_06_evar_flag
(
ENCOUNTER_ID,
EVAR_FLAG
)
SELECT DISTINCT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS EVAR_FLAG
FROM tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op;
-- ============================================================
-- 07 院内死亡标志：离院方式编码 136924
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_07_disch_death_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_07_disch_death_flag (
ENCOUNTER_ID varchar(64),
DISCH_DEATH_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_07_disch_death_flag
(
ENCOUNTER_ID,
DISCH_DEATH_FLAG
)
SELECT DISTINCT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS DISCH_DEATH_FLAG
FROM tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op
WHERE
op.DISCHARGE_TYPE_CODE = 136924;
-- ============================================================
-- 08 术后连续机械通气 >= 24 小时标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_08_mv_24h_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_08_mv_24h_flag (
ENCOUNTER_ID varchar(64),
MV_24H_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_08_mv_24h_flag
(
ENCOUNTER_ID,
MV_24H_FLAG
)
SELECT DISTINCT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS MV_24H_FLAG
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op
ON op.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order_item ord_item
ON ord_item.encounter_id = op.ENCOUNTER_ID_NUM
AND ord_item.is_del = 0
INNER JOIN ods_win60.inp_cli_order ord
ON ord.cli_order_id = ord_item.cli_order_id
AND ord.hospital_soid = ord_item.hospital_soid
AND ord.is_del = 0
WHERE
COALESCE(ord.cli_order_status,
     0) != 98440
AND ord_item.order_item_content ~ '气管插管|机械通气'
AND ord.terminated_at - op.OPERATION_END_AT >= INTERVAL '24 hours';
-- ============================================================
-- 09 非计划二次手术标志：同病案同术式 48 小时内再次手术
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_09_unplan_surg_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_09_unplan_surg_flag (
ENCOUNTER_ID varchar(64),
UNPLAN_SURG_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_09_unplan_surg_flag
(
ENCOUNTER_ID,
UNPLAN_SURG_FLAG
)
SELECT DISTINCT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS UNPLAN_SURG_FLAG
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op
ON op.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation t1
ON t1.mahp_dmts_id = op.MAHP_DMTS_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation t2
ON t2.mahp_dmts_id = t1.mahp_dmts_id
AND t2.operation_no = t1.operation_no
AND t2.operation_start_at > t1.operation_start_at
AND t2.operation_start_at - t1.operation_start_at < INTERVAL '48 hours';
-- ============================================================
-- 10 术后并发症组合标签：内漏 / 脊髓损伤 / 脑卒中 / 急性肾衰竭 / 心肌梗死
--     同一病案诊断条件一次取数后组合五个标签
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_10_complication_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_10_complication_flag (
ENCOUNTER_ID varchar(64),
ENDOLEAK_FLAG varchar(8),
SCI_FLAG varchar(8),
STROKE_FLAG varchar(8),
AKI_FLAG varchar(8),
MI_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_10_complication_flag
(
ENCOUNTER_ID,
ENDOLEAK_FLAG,
SCI_FLAG,
STROKE_FLAG,
AKI_FLAG,
MI_FLAG
)
SELECT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN CAST(diag.diagnosis_name AS varchar) LIKE '%内漏%'
OR CAST(diag.diagnosis_name AS varchar) LIKE '%血管移植物%漏%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS ENDOLEAK_FLAG,
CASE
WHEN MAX(
CASE
WHEN CAST(diag.diagnosis_no AS varchar) LIKE '%G95.1%'
OR CAST(diag.diagnosis_no AS varchar) LIKE '%G95.8%'
OR CAST(diag.diagnosis_no AS varchar) LIKE '%G82%'
OR CAST(diag.diagnosis_name AS varchar) LIKE '%脊髓损伤%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS SCI_FLAG,
CASE
WHEN MAX(
CASE
WHEN CAST(diag.diagnosis_no AS varchar) LIKE 'I60%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I61%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I62%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I63%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I64%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS STROKE_FLAG,
CASE
WHEN MAX(
CASE
WHEN CAST(diag.diagnosis_no AS varchar) LIKE 'N17%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'N99.0%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS AKI_FLAG,
CASE
WHEN MAX(
CASE
WHEN CAST(diag.diagnosis_no AS varchar) LIKE 'I21.0%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I21.1%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I21.2%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I21.3%'
OR CAST(diag.diagnosis_no AS varchar) LIKE 'I21.9%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS MI_FLAG
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op
ON op.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis diag
ON diag.mahp_dmts_id = op.MAHP_DMTS_ID
AND diag.is_del = 0
AND diag.admission_condition_code = 64642
GROUP BY
op.ENCOUNTER_ID;
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_10_key
ON tmp.tmp_cvd_qctag_inp_evar_10_complication_flag (ENCOUNTER_ID);
-- ============================================================
-- 11 术后30天内主动脉CTA复查标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_11_cta_30d_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_11_cta_30d_flag (
ENCOUNTER_ID varchar(64),
CTA_30D_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_11_cta_30d_flag
(
ENCOUNTER_ID,
CTA_30D_FLAG
)
SELECT DISTINCT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS CTA_30D_FLAG
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op
ON op.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN public.medtech_ris_report report
ON report.person_id = op.PERSON_ID
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE
result.exam_item_name ILIKE '%主动脉%CTA%'
AND report.inspection_at - op.OPERATION_END_AT <= INTERVAL '30 days'
AND report.inspection_at > op.OPERATION_END_AT;
-- ============================================================
-- 12 术前用药标志：β受体阻滞剂 / 他汀类，同一次医嘱取数组合两标签
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_12_pre_drug_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_12_pre_drug_flag (
ENCOUNTER_ID varchar(64),
PRE_BB_EVAR_FLAG varchar(8),
PRE_STATIN_EVAR_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_12_pre_drug_flag
(
ENCOUNTER_ID,
PRE_BB_EVAR_FLAG,
PRE_STATIN_EVAR_FLAG
)
SELECT
op.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN ord_item.order_item_content ILIKE '%美托洛尔%'
OR ord_item.order_item_content ILIKE '%比索洛尔%'
OR ord_item.order_item_content ILIKE '%阿替洛尔%'
OR ord_item.order_item_content ILIKE '%奈必洛尔%'
OR ord_item.order_item_content ILIKE '%醋丁洛尔%'
OR ord_item.order_item_content ILIKE '%倍他洛尔%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS PRE_BB_EVAR_FLAG,
CASE
WHEN MAX(
CASE
WHEN ord_item.order_item_content ILIKE '%阿托伐他汀%'
OR ord_item.order_item_content ILIKE '%氟伐他汀%'
OR ord_item.order_item_content ILIKE '%洛伐他汀%'
OR ord_item.order_item_content ILIKE '%匹伐他汀%'
OR ord_item.order_item_content ILIKE '%普伐他汀%'
OR ord_item.order_item_content ILIKE '%瑞舒伐他汀%'
OR ord_item.order_item_content ILIKE '%辛伐他汀%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS PRE_STATIN_EVAR_FLAG
FROM tmp.tmp_cvd_qctag_inp_evar_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_evar_04_evar_operation op
ON op.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order ord
ON ord.encounter_id = op.ENCOUNTER_ID_NUM
AND ord.is_del = 0
AND ord.cli_order_status != 98440
INNER JOIN ods_win60.inp_cli_order_item ord_item
ON ord_item.cli_order_id = ord.cli_order_id
AND ord_item.hospital_soid = ord.hospital_soid
AND ord_item.is_del = 0
WHERE
op.OPERATION_START_AT > ord.start_at
GROUP BY
op.ENCOUNTER_ID;
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_12_key
ON tmp.tmp_cvd_qctag_inp_evar_12_pre_drug_flag (ENCOUNTER_ID);
-- ============================================================
-- 99 业务结果：仅输出 EVAR 人群并按 DDL 字段顺序组装 56 字段
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_evar_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_evar_99_final (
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
SURGERY_AT timestamp,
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
SURGERY_ID varchar(64),
SURGERY_NO varchar(64),
SURGERY_NAME varchar(128),
EVAR_FLAG varchar(64),
UNPLAN_SURG_FLAG varchar(64),
PRE_BB_EVAR_FLAG varchar(64),
PRE_STATIN_EVAR_FLAG varchar(64),
ENDOLEAK_FLAG varchar(64),
SCI_FLAG varchar(64),
MV_24H_FLAG varchar(64),
STROKE_FLAG varchar(64),
AKI_FLAG varchar(64),
MI_FLAG varchar(64),
DISCH_DEATH_FLAG varchar(64),
DEATH_AT timestamp,
FU_30D_EVAR_FLAG varchar(64),
CTA_30D_FLAG varchar(64),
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
INSERT INTO
tmp.tmp_cvd_qctag_inp_evar_99_final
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
SURGERY_AT,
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
SURGERY_ID,
SURGERY_NO,
SURGERY_NAME,
EVAR_FLAG,
UNPLAN_SURG_FLAG,
PRE_BB_EVAR_FLAG,
PRE_STATIN_EVAR_FLAG,
ENDOLEAK_FLAG,
SCI_FLAG,
MV_24H_FLAG,
STROKE_FLAG,
AKI_FLAG,
MI_FLAG,
DISCH_DEATH_FLAG,
DEATH_AT,
FU_30D_EVAR_FLAG,
CTA_30D_FLAG,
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
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
surgery.SURGERY_AT AS SURGERY_AT,
b.ADMIT_AT AS ADMIT_AT,
b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
provider.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
provider.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
provider.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
primary_diag.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
primary_diag.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
surgery.SURGERY_ID AS SURGERY_ID,
surgery.SURGERY_NO AS SURGERY_NO,
surgery.SURGERY_NAME AS SURGERY_NAME,
COALESCE(evar.EVAR_FLAG,
     '98176') AS EVAR_FLAG,
COALESCE(unplan.UNPLAN_SURG_FLAG,
     '98176') AS UNPLAN_SURG_FLAG,
COALESCE(pre_drug.PRE_BB_EVAR_FLAG,
     '98176') AS PRE_BB_EVAR_FLAG,
COALESCE(pre_drug.PRE_STATIN_EVAR_FLAG,
     '98176') AS PRE_STATIN_EVAR_FLAG,
COALESCE(comp.ENDOLEAK_FLAG,
     '98176') AS ENDOLEAK_FLAG,
COALESCE(comp.SCI_FLAG,
     '98176') AS SCI_FLAG,
COALESCE(mv24.MV_24H_FLAG,
     '98176') AS MV_24H_FLAG,
COALESCE(comp.STROKE_FLAG,
     '98176') AS STROKE_FLAG,
COALESCE(comp.AKI_FLAG,
     '98176') AS AKI_FLAG,
COALESCE(comp.MI_FLAG,
     '98176') AS MI_FLAG,
COALESCE(dth.DISCH_DEATH_FLAG,
     '98176') AS DISCH_DEATH_FLAG,
NULL::TIMESTAMP AS DEATH_AT,
NULL::VARCHAR(8) AS FU_30D_EVAR_FLAG,
COALESCE(cta.CTA_30D_FLAG,
     '98176') AS CTA_30D_FLAG,
'1' AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
NOW() AS LOCAL_CREATED_AT,
NOW() AS LOCAL_MODIFIED_AT,
CAST(b.LAKE_MODIFIED_AT AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(NOW(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_evar_01_base b
INNER JOIN tmp.tmp_cvd_qctag_inp_evar_06_evar_flag evar
ON evar.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_05_primary_surgery surgery
ON surgery.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_02_primary_diag primary_diag
ON primary_diag.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_03_provider provider
ON provider.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_07_disch_death_flag dth
ON dth.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_08_mv_24h_flag mv24
ON mv24.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_09_unplan_surg_flag unplan
ON unplan.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_10_complication_flag comp
ON comp.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_11_cta_30d_flag cta
ON cta.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_evar_12_pre_drug_flag pre_drug
ON pre_drug.ENCOUNTER_ID = b.ENCOUNTER_ID;
CREATE INDEX idx_tmp_cvd_qctag_inp_evar_99_key
ON tmp.tmp_cvd_qctag_inp_evar_99_final (ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM
public.cvd_qctag_inp_evar t
USING tmp.tmp_cvd_qctag_inp_evar_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND t.SYS_SOID = m.SYS_SOID;
INSERT INTO
public.cvd_qctag_inp_evar
(
ENCOUNTER_ID,
-- 就诊标识
ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
ENCOUNTER_TYPE_NO,
-- 就诊类型编码
ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
PERSON_ID,
-- 个人信息标识
FULL_NAME,
-- 姓名
BIRTH_DATE,
-- 出生日期
GENDER_CODE,
-- 性别代码
GENDER_NO,
-- 性别编码
GENDER_NAME,
-- 性别名称
SURGERY_AT,
-- EVAR手术时间
ADMIT_AT,
-- 入院时间
ADMIT_DEPT_ID,
-- 入院科室标识
ADMIT_DEPT_NO,
-- 入院科室编码
ADMIT_DEPT_NAME,
-- 入院科室名称
DISCHARGE_AT,
-- 出院时间
DISCH_DEPT_ID,
-- 出院科室标识
DISCH_DEPT_NO,
-- 出院科室编码
DISCH_DEPT_NAME,
-- 出院科室名称
ATTENDING_DOCTOR_ID,
-- 主治医生标识
ATTENDING_DOCTOR_NO,
-- 主治医生工号
ATTENDING_DOCTOR_NAME,
-- 主治医生姓名
PRIMARY_DIAG_NO,
-- 主诊断编码
PRIMARY_DIAG_NAME,
-- 主诊断名称
SURGERY_ID,
-- 手术标识
SURGERY_NO,
-- 手术编码
SURGERY_NAME,
-- 手术名称
EVAR_FLAG,
-- EVAR手术标志，98175=是，98176=否
UNPLAN_SURG_FLAG,
-- 非计划二次手术标志，98175=是，98176=否
PRE_BB_EVAR_FLAG,
-- 术前β受体阻滞剂使用标志，98175=是，98176=否
PRE_STATIN_EVAR_FLAG,
-- 术前他汀类药物使用标志，98175=是，98176=否
ENDOLEAK_FLAG,
-- 术后内漏标志，98175=是，98176=否
SCI_FLAG,
-- 术后脊髓损伤标志，98175=是，98176=否
MV_24H_FLAG,
-- 术后连续机械通气≥24小时标志，98175=是，98176=否
STROKE_FLAG,
-- 术后脑卒中标志，98175=是，98176=否
AKI_FLAG,
-- 术后急性肾衰竭标志，98175=是，98176=否
MI_FLAG,
-- 术后心肌梗死标志，98175=是，98176=否
DISCH_DEATH_FLAG,
-- 出院方式为死亡标志，98175=是，98176=否
DEATH_AT,
-- 死亡时间，无ODS来源保留授权NULL
FU_30D_EVAR_FLAG,
-- 术后30天随访完成标志，无ODS来源保留授权NULL
CTA_30D_FLAG,
-- 术后30天内主动脉CTA复查标志，98175=是，98176=否
CURRENT_STATUS,
-- 当前记录状态，1=启用
HOSPITAL_AREA_ID,
-- 院区标识
HOSPITAL_AREA_NO,
-- 院区编码
HOSP_SCOPE_SOID,
-- 医疗机构SOID
HOSPITAL_SOID,
-- 医院SOID
SYS_SOID,
-- 系统SOID
IS_DEL,
-- 逻辑删除
CREATED_AT,
-- 创建日期时间
MODIFIED_AT,
-- 最后修改日期时间
SYS_DATA_SOURCE,
-- 系统数据来源
IS_SYNC,
-- 同步标志
LOCAL_CREATED_AT,
-- 本地创建时间
LOCAL_MODIFIED_AT,
-- 本地修改时间
SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
-- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
-- 个人信息标识
f.FULL_NAME AS FULL_NAME,
-- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
-- 出生日期
f.GENDER_CODE AS GENDER_CODE,
-- 性别代码
f.GENDER_NO AS GENDER_NO,
-- 性别编码
f.GENDER_NAME AS GENDER_NAME,
-- 性别名称
f.SURGERY_AT AS SURGERY_AT,
-- EVAR手术时间
f.ADMIT_AT AS ADMIT_AT,
-- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
-- 入院科室标识
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
-- 入院科室编码
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
-- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
-- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
-- 出院科室标识
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
-- 出院科室编码
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
-- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
-- 主治医生标识
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
-- 主治医生工号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
-- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
-- 主诊断编码
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
-- 主诊断名称
f.SURGERY_ID AS SURGERY_ID,
-- 手术标识
f.SURGERY_NO AS SURGERY_NO,
-- 手术编码
f.SURGERY_NAME AS SURGERY_NAME,
-- 手术名称
f.EVAR_FLAG AS EVAR_FLAG,
-- EVAR手术标志，98175=是，98176=否
f.UNPLAN_SURG_FLAG AS UNPLAN_SURG_FLAG,
-- 非计划二次手术标志，98175=是，98176=否
f.PRE_BB_EVAR_FLAG AS PRE_BB_EVAR_FLAG,
-- 术前β受体阻滞剂使用标志，98175=是，98176=否
f.PRE_STATIN_EVAR_FLAG AS PRE_STATIN_EVAR_FLAG,
-- 术前他汀类药物使用标志，98175=是，98176=否
f.ENDOLEAK_FLAG AS ENDOLEAK_FLAG,
-- 术后内漏标志，98175=是，98176=否
f.SCI_FLAG AS SCI_FLAG,
-- 术后脊髓损伤标志，98175=是，98176=否
f.MV_24H_FLAG AS MV_24H_FLAG,
-- 术后连续机械通气≥24小时标志，98175=是，98176=否
f.STROKE_FLAG AS STROKE_FLAG,
-- 术后脑卒中标志，98175=是，98176=否
f.AKI_FLAG AS AKI_FLAG,
-- 术后急性肾衰竭标志，98175=是，98176=否
f.MI_FLAG AS MI_FLAG,
-- 术后心肌梗死标志，98175=是，98176=否
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
-- 出院方式为死亡标志，98175=是，98176=否
f.DEATH_AT AS DEATH_AT,
-- 死亡时间，无ODS来源保留授权NULL
f.FU_30D_EVAR_FLAG AS FU_30D_EVAR_FLAG,
-- 术后30天随访完成标志，无ODS来源保留授权NULL
f.CTA_30D_FLAG AS CTA_30D_FLAG,
-- 术后30天内主动脉CTA复查标志，98175=是，98176=否
f.CURRENT_STATUS AS CURRENT_STATUS,
-- 当前记录状态，1=启用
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
-- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
-- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
-- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
FROM tmp.tmp_cvd_qctag_inp_evar_99_final f;
```

## 子作业 7 (job500801508213254156 - CVD_QCTAG_INP_HF_60)

目标表：PUBLIC.CVD_QCTAG_INP_HF


```sql
-- 医技来源调整：参照 DataFactory 历史版本 v7（2026-11-17 18:10:10）的 public 报告表及字段映射
-- 保留本地其他业务条件、统计窗口、标签和目标落地逻辑，报告明细按 medtech_rpt_id + sys_soid + hospital_soid 关联
-- public 报告与明细分别捕获 local_table_created_at 增量，不对增量捕获过滤逻辑删除
-- ============================================================
-- CVD_QCTAG_INP_HF 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_HF
-- 源库: ods_win60 + public.medtech_ris_report / medtech_ris_report_result + public.medtech_lis_report / medtech_lis_report_result
-- 目标库: public
-- 规则: 主临时表捕获 ODS lake_modified_at 及 public 医技报告 local_table_created_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 取数依据: 01 质量指标核查协作_心血管ODS_SQL补全.xlsx [心血管专业] 第70-98行 ODS_SQL
-- ============================================================
-- 原口径保留说明
--   1. 2026-01-01 至 2027-01-01 出院窗口、IS_DEL = 0 与 I50 诊断入口按 ODS_SQL 原样保留
--   2. 入院24小时利钠肽、入院48小时超声心动图沿用 ABS(时差) + 大于入院时间的原表达式
--   3. 出院带药按 cli_order_scenario_code = 399201295、无效状态 98440 排除及原药名清单
--   4. 30天再入院按 MAHP_STATUS = 958566 已提交病案及上次出院距本次入院 30 天原条件
--   5. 未取得 ODS 来源的标签按已授权的可空字段保留 NULL，未知不记为否
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_00_person_changed;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_00_person_changed (
PERSON_ID_KEY varchar(64),
PERSON_ID_NUM numeric(19,
     0)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_00_person_changed
(
PERSON_ID_KEY,
PERSON_ID_NUM
)
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_KEY,
CAST(report.person_id AS NUMERIC(19,
     0)) AS PERSON_ID_NUM
FROM public.medtech_lis_report report
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id ~ '^[0-9]+$'
UNION
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_KEY,
CAST(report.person_id AS NUMERIC(19,
     0)) AS PERSON_ID_NUM
FROM public.medtech_lis_report report
INNER JOIN public.medtech_lis_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id ~ '^[0-9]+$'
UNION
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_KEY,
CAST(report.person_id AS NUMERIC(19,
     0)) AS PERSON_ID_NUM
FROM public.medtech_ris_report report
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id ~ '^[0-9]+$'
UNION
SELECT DISTINCT
CAST(report.person_id AS VARCHAR(64)) AS PERSON_ID_KEY,
CAST(report.person_id AS NUMERIC(19,
     0)) AS PERSON_ID_NUM
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND report.person_id ~ '^[0-9]+$';
-- ============================================================
-- 00 主临时表：先按实际源收集变更键，再回连住院就诊主表确定目标键与机构
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_main (
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
     0),
PERSON_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
PERSON_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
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
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis diag
ON ie.encounter_id = diag.encounter_id
AND ie.hospital_soid = diag.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
diag.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN tmp.tmp_cvd_qctag_inp_hf_00_person_changed pc
ON ie.person_id = pc.PERSON_ID_NUM
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.person_id IS NOT NULL
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item ord_item
ON ie.encounter_id = ord_item.encounter_id
AND ie.hospital_soid = ord_item.hospital_soid
INNER JOIN ods_win60.inp_cli_order ord
ON ord.cli_order_id = ord_item.cli_order_id
AND ord.hospital_soid = ord_item.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ord_item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mahp
ON ie.person_id = mahp.person_id
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis mahp_diag
ON mahp.mahp_dmts_id = mahp_diag.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mahp_diag.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_participant participant
ON ie.encounter_id = participant.encounter_id
AND participant.is_del = 0
AND participant.inpat_participant_type_code = 1000096
LEFT JOIN ods_win60.employee_info emp
ON participant.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
participant.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
);
CREATE INDEX idx_tmp_cvd_qctag_inp_hf_main_key
ON tmp.tmp_cvd_qctag_inp_hf_main (ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
CREATE INDEX idx_tmp_cvd_qctag_inp_hf_main_num
ON tmp.tmp_cvd_qctag_inp_hf_main (ENCOUNTER_ID_NUM);
CREATE INDEX idx_tmp_cvd_qctag_inp_hf_main_person
ON tmp.tmp_cvd_qctag_inp_hf_main (PERSON_ID);
-- ============================================================
-- 01 住院就诊基础明细：出院窗口与删除状态按 ODS_SQL 保留
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_01_base;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_01_base (
ENCOUNTER_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
FULL_NAME varchar(128),
BIRTH_DATE date,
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
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
LAKE_MODIFIED_AT timestamp
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_01_base
(
ENCOUNTER_ID,
PERSON_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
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
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
CAST(ie.encounter_id AS varchar(64)) AS ENCOUNTER_ID,
CAST(ie.person_id AS varchar(64)) AS PERSON_ID,
CAST(ie.encounter_type_code AS varchar(64)) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.full_name AS varchar(128)) AS FULL_NAME,
CAST(ie.birth_date AS date) AS BIRTH_DATE,
CAST(ie.gender_code AS varchar(64)) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
COALESCE(
ie.modified_at,
ie.created_at,
ie.discharged_from_hospital_at,
ie.admitted_at
) AS RECORD_AT,
ie.admitted_at AS ADMIT_AT,
CAST(ie.adm_dept_id AS varchar(64)) AS ADMIT_DEPT_ID,
CAST(ie.current_dept_no AS varchar(32)) AS ADMIT_DEPT_NO,
CAST(ie.current_dept_name AS varchar(64)) AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS varchar(64)) AS DISCH_DEPT_ID,
CAST(ie.current_dept_no AS varchar(32)) AS DISCH_DEPT_NO,
CAST(ie.current_dept_name AS varchar(64)) AS DISCH_DEPT_NAME,
CAST(ie.source_hospital_area_id AS varchar(64)) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS varchar(64)) AS HOSPITAL_AREA_NO,
CAST(hos.id AS varchar(64)) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS varchar(64)) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID,
CAST(ie.is_del AS smallint) AS IS_DEL,
ie.created_at AS CREATED_AT,
ie.modified_at AS MODIFIED_AT,
ie.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS varchar) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.discharged_from_hospital_at >= TIMESTAMP '2026-01-01 00:00:00'
AND ie.discharged_from_hospital_at < TIMESTAMP '2027-01-01 00:00:00';
CREATE INDEX idx_tmp_cvd_qctag_inp_hf_01_key
ON tmp.tmp_cvd_qctag_inp_hf_01_base (ENCOUNTER_ID);
-- ============================================================
-- 02 主诊断：主诊断标识 98451 与排序兜底沿用原实现
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_02_primary_diag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_02_primary_diag (
ENCOUNTER_ID varchar(64),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_02_primary_diag
(
ENCOUNTER_ID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(diag.diagnosis_no AS varchar(64)) AS PRIMARY_DIAG_NO,
CAST(diag.diagnosis_desc AS varchar(128)) AS PRIMARY_DIAG_NAME
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis diag
ON diag.encounter_id = m.ENCOUNTER_ID_NUM
WHERE
diag.diagnosis_pri_sec_code = 98451
AND COALESCE(diag.is_del,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
diag.seq_no NULLS LAST,
diag.current_diagnosis_seq_no NULLS LAST,
diag.diagnosis_date DESC NULLS LAST,
diag.patient_encounter_diagnosis_id DESC NULLS LAST;
-- ============================================================
-- 03 主治医生：inpatient_participant 主治类型 1000096 关联 employee_info
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_03_provider;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_03_provider (
ENCOUNTER_ID varchar(64),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_03_provider
(
ENCOUNTER_ID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(participant.employee_id AS varchar(64)) AS ATTENDING_DOCTOR_ID,
CAST(emp.employee_no AS varchar(64)) AS ATTENDING_DOCTOR_NO,
CAST(emp.employee_name AS varchar(128)) AS ATTENDING_DOCTOR_NAME
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN ods_win60.inpatient_participant participant
ON ie.encounter_id = participant.encounter_id
AND participant.is_del = 0
AND participant.inpat_participant_type_code = 1000096
LEFT JOIN ods_win60.employee_info emp
ON participant.employee_id = emp.employee_id
ORDER BY
m.ENCOUNTER_ID,
participant.order_num ASC NULLS LAST,
participant.participant_at DESC NULLS LAST,
participant.created_at DESC NULLS LAST;
-- ============================================================
-- 04 心力衰竭入口标志：任一有效诊断 ICD-10 I50
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_04_hf_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_04_hf_flag (
ENCOUNTER_ID varchar(64),
HF_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_04_hf_flag
(
ENCOUNTER_ID,
HF_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE 
WHEN diag.diagnosis_no LIKE 'I50%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
ELSE '98176'
END AS HF_FLAG
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN ods_win60.inp_patient_enc_diagnosis diag
ON diag.encounter_id = ie.encounter_id
AND diag.hospital_soid = ie.hospital_soid
WHERE
diag.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_cvd_qctag_inp_hf_04_key
ON tmp.tmp_cvd_qctag_inp_hf_04_hf_flag (ENCOUNTER_ID);
-- ============================================================
-- 05 入院24小时内利钠肽检测标志：LIS 按患者关联，保留 ABS 时差与原项目名
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_05_np24_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_05_np24_flag (
ENCOUNTER_ID varchar(64),
NP_24H_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_05_np24_flag
(
ENCOUNTER_ID,
NP_24H_FLAG
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS NP_24H_FLAG
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN public.medtech_lis_report report
ON report.person_id = m.PERSON_ID
INNER JOIN public.medtech_lis_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE
report.is_del = 0
AND result.is_del = 0
AND (result.labtest_index_name = 'BNP' 
OR result.labtest_index_name = 'NT-proBNP')
AND ABS(EXTRACT(EPOCH 
FROM (report.inspection_at - ie.admitted_at))) <= 24 * 3600
AND report.inspection_at > ie.admitted_at;
-- ============================================================
-- 06 入院48小时内超声心动图检查标志：RIS 报告按患者关联
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_06_ucg48_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_06_ucg48_flag (
ENCOUNTER_ID varchar(64),
UCG_48H_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_06_ucg48_flag
(
ENCOUNTER_ID,
UCG_48H_FLAG
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS UCG_48H_FLAG
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN public.medtech_ris_report report
ON report.person_id = m.PERSON_ID
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE
report.is_del = 0
AND report.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND result.exam_item_name ILIKE '%超声心动图%'
AND ABS(EXTRACT(EPOCH 
FROM (report.inspection_at - ie.admitted_at))) <= 48 * 3600
AND report.inspection_at > ie.admitted_at;
-- ============================================================
-- 07 出院带药标志：ACEI / ARB / β受体阻滞剂 / 醛固酮受体拮抗剂
--    同一医嘱来源、同一过滤条件复用一次取数后组合四类标签
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_07_discharge_drug_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_07_discharge_drug_flag (
ENCOUNTER_ID varchar(64),
DIS_ACEI_FLAG varchar(8),
DIS_ARB_FLAG varchar(8),
DIS_BB_HF_FLAG varchar(8),
DIS_MRA_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_07_discharge_drug_flag
(
ENCOUNTER_ID,
DIS_ACEI_FLAG,
DIS_ARB_FLAG,
DIS_BB_HF_FLAG,
DIS_MRA_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN ord_item.order_item_content ILIKE '%贝那普利%'
OR ord_item.order_item_content ILIKE '%卡托普利%'
OR ord_item.order_item_content ILIKE '%依那普利%'
OR ord_item.order_item_content ILIKE '%福辛普利%'
OR ord_item.order_item_content ILIKE '%赖诺普利%'
OR ord_item.order_item_content ILIKE '%莫昔普利%'
OR ord_item.order_item_content ILIKE '%培哚普利%'
OR ord_item.order_item_content ILIKE '%喹那普利%'
OR ord_item.order_item_content ILIKE '%雷米普利%'
OR ord_item.order_item_content ILIKE '%群多普利%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DIS_ACEI_FLAG,
CASE
WHEN MAX(
CASE
WHEN ord_item.order_item_content ILIKE '%氯沙坦%'
OR ord_item.order_item_content ILIKE '%缬沙坦%'
OR ord_item.order_item_content ILIKE '%厄贝沙坦%'
OR ord_item.order_item_content ILIKE '%坎地沙坦%'
OR ord_item.order_item_content ILIKE '%替米沙坦%'
OR ord_item.order_item_content ILIKE '%奥美沙坦%'
OR ord_item.order_item_content ILIKE '%阿齐沙坦%'
OR ord_item.order_item_content ILIKE '%依普沙坦%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DIS_ARB_FLAG,
CASE
WHEN MAX(
CASE
WHEN ord_item.order_item_content ILIKE '%美托洛尔%'
OR ord_item.order_item_content ILIKE '%比索洛尔%'
OR ord_item.order_item_content ILIKE '%阿替洛尔%'
OR ord_item.order_item_content ILIKE '%奈必洛尔%'
OR ord_item.order_item_content ILIKE '%醋丁洛尔%'
OR ord_item.order_item_content ILIKE '%倍他洛尔%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DIS_BB_HF_FLAG,
CASE
WHEN MAX(
CASE
WHEN ord_item.order_item_content ILIKE '%螺内酯%'
OR ord_item.order_item_content ILIKE '%依普利酮%'
OR ord_item.order_item_content ILIKE '%非奈利酮%'
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DIS_MRA_FLAG
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inp_cli_order_item ord_item
ON ord_item.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN ods_win60.inp_cli_order ord
ON ord.cli_order_id = ord_item.cli_order_id
AND ord.hospital_soid = ord_item.hospital_soid
WHERE
ord.cli_order_scenario_code = 399201295
AND ord.is_del = 0
AND ord_item.is_del = 0
AND ord.cli_order_status != 98440
GROUP BY
m.ENCOUNTER_ID;
-- ============================================================
-- 08 院内死亡标志：医嘱项内容命中死亡，沿用原匹配口径
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_08_disch_death_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_08_disch_death_flag (
ENCOUNTER_ID varchar(64),
DISCH_DEATH_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_08_disch_death_flag
(
ENCOUNTER_ID,
DISCH_DEATH_FLAG
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS DISCH_DEATH_FLAG
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inp_cli_order_item ord_item
ON ord_item.encounter_id = m.ENCOUNTER_ID_NUM
WHERE
ord_item.is_del = 0
AND ord_item.order_item_content ILIKE '%死亡%';
-- ============================================================
-- 09 出院30天内因心力衰竭再入院标志：已提交病案 + I50 上次诊断
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_09_readmit_30d_flag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_09_readmit_30d_flag (
ENCOUNTER_ID varchar(64),
HF_READMIT_30D_FLAG varchar(8)
);
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_09_readmit_30d_flag
(
ENCOUNTER_ID,
HF_READMIT_30D_FLAG
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
'98175' AS HF_READMIT_30D_FLAG
FROM tmp.tmp_cvd_qctag_inp_hf_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID_NUM
INNER JOIN ods_win60.mahp_dmts_main mahp
ON mahp.person_id = ie.person_id
AND mahp.is_del = 0
AND mahp.mahp_status = 958566
INNER JOIN ods_win60.mahp_dmts_clinical_diagnosis mahp_diag
ON mahp_diag.mahp_dmts_id = mahp.mahp_dmts_id
AND mahp_diag.is_del = 0
WHERE
ie.admitted_at - mahp.discharged_date::timestamp(6) <= INTERVAL '30 days'
AND ie.admitted_at > mahp.discharged_date::timestamp(6)
AND CAST(mahp_diag.diagnosis_no AS varchar) ILIKE 'I50%';
-- ============================================================
-- 99 业务结果：仅输出本次口径的心力衰竭人群并按 DDL 字段顺序组装
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_99_final (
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
HF_FLAG varchar(8),
NP_24H_FLAG varchar(8),
UCG_48H_FLAG varchar(8),
VOL_OVERLOAD_FLAG varchar(8),
DIURETIC_FLAG varchar(8),
INP_CRT_FLAG varchar(8),
DIS_ARNI_FLAG varchar(8),
DIS_ACEI_FLAG varchar(8),
DIS_ARB_FLAG varchar(8),
DIS_BB_HF_FLAG varchar(8),
DIS_MRA_FLAG varchar(8),
DISCH_DEATH_FLAG varchar(8),
DEATH_FLAG varchar(8),
DEATH_AT timestamp,
FU_30D_FLAG varchar(8),
HF_READMIT_30D_FLAG varchar(8),
DTH_30D_DIS_HF_FLAG varchar(8),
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
INSERT INTO
tmp.tmp_cvd_qctag_inp_hf_99_final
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
HF_FLAG,
NP_24H_FLAG,
UCG_48H_FLAG,
VOL_OVERLOAD_FLAG,
DIURETIC_FLAG,
INP_CRT_FLAG,
DIS_ARNI_FLAG,
DIS_ACEI_FLAG,
DIS_ARB_FLAG,
DIS_BB_HF_FLAG,
DIS_MRA_FLAG,
DISCH_DEATH_FLAG,
DEATH_FLAG,
DEATH_AT,
FU_30D_FLAG,
HF_READMIT_30D_FLAG,
DTH_30D_DIS_HF_FLAG,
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
b.ENCOUNTER_ID AS ENCOUNTER_ID,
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
provider.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
provider.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
provider.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
primary_diag.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
primary_diag.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
hf.HF_FLAG AS HF_FLAG,
COALESCE(np24.NP_24H_FLAG,
     '98176') AS NP_24H_FLAG,
COALESCE(ucg48.UCG_48H_FLAG,
     '98176') AS UCG_48H_FLAG,
NULL::VARCHAR(8) AS VOL_OVERLOAD_FLAG,
NULL::VARCHAR(8) AS DIURETIC_FLAG,
NULL::VARCHAR(8) AS INP_CRT_FLAG,
NULL::VARCHAR(8) AS DIS_ARNI_FLAG,
COALESCE(dis_drug.DIS_ACEI_FLAG,
     '98176') AS DIS_ACEI_FLAG,
COALESCE(dis_drug.DIS_ARB_FLAG,
     '98176') AS DIS_ARB_FLAG,
COALESCE(dis_drug.DIS_BB_HF_FLAG,
     '98176') AS DIS_BB_HF_FLAG,
COALESCE(dis_drug.DIS_MRA_FLAG,
     '98176') AS DIS_MRA_FLAG,
COALESCE(disch_death.DISCH_DEATH_FLAG,
     '98176') AS DISCH_DEATH_FLAG,
NULL::VARCHAR(8) AS DEATH_FLAG,
NULL::TIMESTAMP AS DEATH_AT,
NULL::VARCHAR(8) AS FU_30D_FLAG,
COALESCE(readmit.HF_READMIT_30D_FLAG,
     '98176') AS HF_READMIT_30D_FLAG,
NULL::VARCHAR(8) AS DTH_30D_DIS_HF_FLAG,
'1' AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
NOW() AS LOCAL_CREATED_AT,
NOW() AS LOCAL_MODIFIED_AT,
CAST(b.LAKE_MODIFIED_AT AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(NOW(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_hf_01_base b
INNER JOIN tmp.tmp_cvd_qctag_inp_hf_04_hf_flag hf
ON hf.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_02_primary_diag primary_diag
ON primary_diag.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_03_provider provider
ON provider.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_05_np24_flag np24
ON np24.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_06_ucg48_flag ucg48
ON ucg48.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_07_discharge_drug_flag dis_drug
ON dis_drug.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_08_disch_death_flag disch_death
ON disch_death.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_09_readmit_30d_flag readmit
ON readmit.ENCOUNTER_ID = b.ENCOUNTER_ID
WHERE
hf.HF_FLAG = '98175';
CREATE INDEX idx_tmp_cvd_qctag_inp_hf_99_key
ON tmp.tmp_cvd_qctag_inp_hf_99_final (ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM
public.cvd_qctag_inp_hf t
USING tmp.tmp_cvd_qctag_inp_hf_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
AND t.SYS_SOID = m.SYS_SOID;
INSERT INTO
public.cvd_qctag_inp_hf
(
ENCOUNTER_ID,
-- 就诊标识
ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
ENCOUNTER_TYPE_NO,
-- 就诊类型编码
ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
PERSON_ID,
-- 个人信息标识
FULL_NAME,
-- 姓名
BIRTH_DATE,
-- 出生日期
GENDER_CODE,
-- 性别代码
GENDER_NO,
-- 性别编码
GENDER_NAME,
-- 性别名称
RECORD_AT,
-- 记录时间
ADMIT_AT,
-- 入院时间
ADMIT_DEPT_ID,
-- 入院科室标识
ADMIT_DEPT_NO,
-- 入院科室编码
ADMIT_DEPT_NAME,
-- 入院科室名称
DISCHARGE_AT,
-- 出院时间
DISCH_DEPT_ID,
-- 出院科室标识
DISCH_DEPT_NO,
-- 出院科室编码
DISCH_DEPT_NAME,
-- 出院科室名称
ATTENDING_DOCTOR_ID,
-- 主治医生标识
ATTENDING_DOCTOR_NO,
-- 主治医生工号
ATTENDING_DOCTOR_NAME,
-- 主治医生姓名
PRIMARY_DIAG_NO,
-- 主诊断编码
PRIMARY_DIAG_NAME,
-- 主诊断名称
HF_FLAG,
-- 心力衰竭标志，98175=是，98176=否
NP_24H_FLAG,
-- 入院24小时内利钠肽检测完成标志，98175=是，98176=否
UCG_48H_FLAG,
-- 入院48小时内超声心动图检查完成标志，98175=是，98176=否
VOL_OVERLOAD_FLAG,
-- 容量超负荷标志，无ODS来源保留授权NULL
DIURETIC_FLAG,
-- 住院期间利尿剂治疗标志，无ODS来源保留授权NULL
INP_CRT_FLAG,
-- 住院期间CRT标志，无ODS来源保留授权NULL
DIS_ARNI_FLAG,
-- 出院ARNI药物使用标志，无ODS来源保留授权NULL
DIS_ACEI_FLAG,
-- 出院普利类药物使用标志，98175=是，98176=否
DIS_ARB_FLAG,
-- 出院沙坦类药物使用标志，98175=是，98176=否
DIS_BB_HF_FLAG,
-- 出院β受体阻滞剂使用标志，98175=是，98176=否
DIS_MRA_FLAG,
-- 出院醛固酮受体拮抗剂使用标志，98175=是，98176=否
DISCH_DEATH_FLAG,
-- 出院方式为死亡标志，98175=是，98176=否
DEATH_FLAG,
-- 出院后死亡标志，无ODS来源保留授权NULL
DEATH_AT,
-- 死亡时间，无ODS来源保留授权NULL
FU_30D_FLAG,
-- 出院30天随访完成标志，无ODS来源保留授权NULL
HF_READMIT_30D_FLAG,
-- 出院30天内因心力衰竭再入院标志，98175=是，98176=否
DTH_30D_DIS_HF_FLAG,
-- 出院后30天内死亡标志，无ODS来源保留授权NULL
CURRENT_STATUS,
-- 当前记录状态，1=启用
HOSPITAL_AREA_ID,
-- 院区标识
HOSPITAL_AREA_NO,
-- 院区编码
HOSP_SCOPE_SOID,
-- 医疗机构SOID
HOSPITAL_SOID,
-- 医院SOID
SYS_SOID,
-- 系统SOID
IS_DEL,
-- 逻辑删除
CREATED_AT,
-- 创建日期时间
MODIFIED_AT,
-- 最后修改日期时间
SYS_DATA_SOURCE,
-- 系统数据来源
IS_SYNC,
-- 同步标志
LOCAL_CREATED_AT,
-- 本地创建时间
LOCAL_MODIFIED_AT,
-- 本地修改时间
SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室标识
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编码
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室标识
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编码
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医生标识
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医生工号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主诊断编码
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主诊断名称
f.HF_FLAG AS HF_FLAG,
     -- 心力衰竭标志，98175=是，98176=否
f.NP_24H_FLAG AS NP_24H_FLAG,
     -- 入院24小时内利钠肽检测完成标志，98175=是，98176=否
f.UCG_48H_FLAG AS UCG_48H_FLAG,
     -- 入院48小时内超声心动图检查完成标志，98175=是，98176=否
f.VOL_OVERLOAD_FLAG AS VOL_OVERLOAD_FLAG,
     -- 容量超负荷标志，无ODS来源保留授权NULL
f.DIURETIC_FLAG AS DIURETIC_FLAG,
     -- 住院期间利尿剂治疗标志，无ODS来源保留授权NULL
f.INP_CRT_FLAG AS INP_CRT_FLAG,
     -- 住院期间CRT标志，无ODS来源保留授权NULL
f.DIS_ARNI_FLAG AS DIS_ARNI_FLAG,
     -- 出院ARNI药物使用标志，无ODS来源保留授权NULL
f.DIS_ACEI_FLAG AS DIS_ACEI_FLAG,
     -- 出院普利类药物使用标志，98175=是，98176=否
f.DIS_ARB_FLAG AS DIS_ARB_FLAG,
     -- 出院沙坦类药物使用标志，98175=是，98176=否
f.DIS_BB_HF_FLAG AS DIS_BB_HF_FLAG,
     -- 出院β受体阻滞剂使用标志，98175=是，98176=否
f.DIS_MRA_FLAG AS DIS_MRA_FLAG,
     -- 出院醛固酮受体拮抗剂使用标志，98175=是，98176=否
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
     -- 出院方式为死亡标志，98175=是，98176=否
f.DEATH_FLAG AS DEATH_FLAG,
     -- 出院后死亡标志，无ODS来源保留授权NULL
f.DEATH_AT AS DEATH_AT,
     -- 死亡时间，无ODS来源保留授权NULL
f.FU_30D_FLAG AS FU_30D_FLAG,
     -- 出院30天随访完成标志，无ODS来源保留授权NULL
f.HF_READMIT_30D_FLAG AS HF_READMIT_30D_FLAG,
     -- 出院30天内因心力衰竭再入院标志，98175=是，98176=否
f.DTH_30D_DIS_HF_FLAG AS DTH_30D_DIS_HF_FLAG,
     -- 出院后30天内死亡标志，无ODS来源保留授权NULL
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态，1=启用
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
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_cvd_qctag_inp_hf_99_final f;
```

## 子作业 8 (job500801508213254158 - CVD_QCTAG_INP_HTN_60)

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

## 子作业 9 (job500801508213254160 - CVD_QCTAG_INP_MVS_60)

目标表：PUBLIC.CVD_QCTAG_INP_MVS


```sql
-- 医技来源调整：参照 DataFactory 历史版本 v4（2026-11-17 18:00:17）的 public 报告表及字段映射
-- 保留本地其他业务条件、统计窗口、标签和目标落地逻辑，报告明细按 medtech_rpt_id + sys_soid + hospital_soid 关联
-- public 报告与明细分别捕获 local_table_created_at 增量，不对增量捕获过滤逻辑删除
-- ============================================================
-- CVD_QCTAG_INP_MVS 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_MVS
-- 源库: ods_win60 + public.medtech_ris_report / medtech_ris_report_result
-- 目标库: public
-- 规则: 主临时表捕获 ODS lake_modified_at 及 public 医技报告 local_table_created_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：第 154、155、157、160、161、163、164、166、167、169、172、173、175、176、178 行
--       共 15 个单元格（11 个标签），重复 MVS_FLAG 单元格分别登记，只取数一次
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_MVS（55 列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: NO_PREV_CARD_SURG_FLAG、DEATH_AT 无工作簿 SQL 且无现场可验证来源，不进入 INSERT，目标列保持 NULL
-- ============================================================
BEGIN;
-- ------------------------------------------------------------
-- 00 受影响就诊键：先按实际源表收集变更键（每段不超过 4 张表）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_00_key
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inpatient_encounter ie
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_main mahp
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_operation op
INNER JOIN ods_win60.mahp_dmts_main mahp
ON op.mahp_dmts_id = mahp.mahp_dmts_id
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.mahp_dmts_icd_diagnosis dx
INNER JOIN ods_win60.mahp_dmts_main mahp
ON dx.mahp_dmts_id = mahp.mahp_dmts_id
INNER JOIN ods_win60.inpatient_encounter ie
ON mahp.encounter_id = ie.encounter_id
AND mahp.hospital_soid = ie.hospital_soid
WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_cli_order cli
INNER JOIN ods_win60.inpatient_encounter ie
ON cli.encounter_id = ie.encounter_id
AND cli.hospital_soid = ie.hospital_soid
WHERE cli.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.inp_cli_order_item item
INNER JOIN ods_win60.inpatient_encounter ie
ON item.encounter_id = ie.encounter_id
AND item.hospital_soid = ie.hospital_soid
WHERE item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM public.medtech_ris_report report
INNER JOIN ods_win60.inpatient_encounter ie
ON report.encounter_id = CAST(ie.encounter_id AS VARCHAR)
WHERE report.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM public.medtech_ris_report report
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON report.encounter_id = CAST(ie.encounter_id AS VARCHAR)
WHERE result.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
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
FROM ods_win60.inpatient_participant ip
INNER JOIN ods_win60.inpatient_encounter ie
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
WHERE ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID
FROM ods_win60.employee_info emp
INNER JOIN ods_win60.inpatient_participant ip
ON emp.employee_id = ip.employee_id
AND emp.hospital_soid = ip.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
WHERE emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
CREATE INDEX idx_cvd_qctag_inp_mvs_00_key ON tmp.tmp_cvd_qctag_inp_mvs_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- main 主临时表：只保存目标就诊键与系统标识
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_mvs_main ON tmp.tmp_cvd_qctag_inp_mvs_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 01 机构与院区映射：院区取 hos.id，机构取 org.id（缺机构回落 1）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_01_org
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID)
SELECT DISTINCT
m.ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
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
CREATE INDEX idx_cvd_qctag_inp_mvs_01_org ON tmp.tmp_cvd_qctag_inp_mvs_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 02 就诊基础字段：患者、性别、科室、入出院时间、就诊类型与审计字段
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_02_enc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_02_enc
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
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_02_enc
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
LOCAL_TABLE_CREATED_AT)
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
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_01_org og
ON m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
LEFT JOIN ods_win60.organization ad
ON ie.adm_dept_id = ad.org_id
AND ie.hospital_soid = ad.hospital_soid
AND ad.is_del = 0
LEFT JOIN public.value_set et
ON CAST(ie.encounter_type_code AS VARCHAR) = et.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
;
CREATE INDEX idx_cvd_qctag_inp_mvs_02_enc ON tmp.tmp_cvd_qctag_inp_mvs_02_enc(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 03 病案首页记录：同就诊的病案行及其出院类型与审计时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_03_mahp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_03_mahp
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
DISCHARGED_DATE timestamp,
MAHP_STATUS NUMERIC(19,
    0),
DISCHARGE_TYPE_CODE NUMERIC(19,
    0),
SOURCE_TABLE_CREATED_AT varchar(64),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_03_mahp
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DISCHARGED_DATE,
MAHP_STATUS,
DISCHARGE_TYPE_CODE,
SOURCE_TABLE_CREATED_AT,
RN)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mahp.mahp_dmts_id AS MAHP_DMTS_ID,
mahp.discharged_date AS DISCHARGED_DATE,
mahp.mahp_status AS MAHP_STATUS,
mahp.discharge_type_code AS DISCHARGE_TYPE_CODE,
CAST(mahp.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY mahp.lake_modified_at DESC NULLS LAST,
     mahp.mahp_dmts_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN ods_win60.mahp_dmts_main mahp
ON m.ENCOUNTER_ID = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
WHERE mahp.is_del = 0
;
CREATE INDEX idx_cvd_qctag_inp_mvs_03_mahp ON tmp.tmp_cvd_qctag_inp_mvs_03_mahp(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_mvs_03_mahp_id ON tmp.tmp_cvd_qctag_inp_mvs_03_mahp(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 04 二尖瓣手术：工作簿手术编码 35.1% / 35.2% 或手术名称含二尖瓣成形/置换
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_04_mv_op;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_04_mv_op
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
OP_ID NUMERIC(19,
    0),
OP_NO varchar(64),
OP_NAME varchar(256),
OP_START_AT timestamp,
OP_END_AT timestamp,
OP_SEQ_NO NUMERIC(19,
    0),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_04_mv_op
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
OP_ID,
OP_NO,
OP_NAME,
OP_START_AT,
OP_END_AT,
OP_SEQ_NO,
RN)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
op.mahp_dmts_icd_operation_id AS OP_ID,
op.operation_no AS OP_NO,
op.operation_name AS OP_NAME,
op.operation_start_at AS OP_START_AT,
op.operation_end_at AS OP_END_AT,
op.seq_no AS OP_SEQ_NO,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY op.operation_start_at NULLS LAST,
     op.seq_no NULLS LAST,
op.mahp_dmts_icd_operation_id) AS RN
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mh.MAHP_DMTS_ID
WHERE op.is_del = 0
AND (   CAST(op.operation_no AS VARCHAR) LIKE '35.1%'
OR CAST(op.operation_no AS VARCHAR) LIKE '35.2%'
OR op.operation_name LIKE '%二尖瓣%成形%'
OR op.operation_name LIKE '%二尖瓣%置换%')
;
CREATE INDEX idx_cvd_qctag_inp_mvs_04_mv_op ON tmp.tmp_cvd_qctag_inp_mvs_04_mv_op(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_mvs_04_mv_op_id ON tmp.tmp_cvd_qctag_inp_mvs_04_mv_op(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 05 病案诊断明细：退行性二尖瓣关闭不全、脑卒中、急性肾衰竭、胸骨深部感染
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_05_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_05_dx
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
DIAG_ID NUMERIC(19,
    0),
DIAG_NO varchar(64),
DIAG_NAME varchar(256),
DIAG_SEQ_NO NUMERIC(19,
    0),
DIAGNOSIS_TYPE_CODE NUMERIC(19,
    0),
ADMISSION_CONDITION_CODE NUMERIC(19,
    0),
IS_DEGEN_MV_DX smallint,
IS_STROKE_DX smallint,
IS_AKI_DX smallint,
IS_DEEP_INF_DX smallint,
IS_PRIMARY_DX smallint,
PRIMARY_RANK BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_05_dx
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DIAG_ID,
DIAG_NO,
DIAG_NAME,
DIAG_SEQ_NO,
DIAGNOSIS_TYPE_CODE,
ADMISSION_CONDITION_CODE,
IS_DEGEN_MV_DX,
IS_STROKE_DX,
IS_AKI_DX,
IS_DEEP_INF_DX,
IS_PRIMARY_DX,
PRIMARY_RANK)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
dx.mahp_dmts_icd_diagnosis_id AS DIAG_ID,
CAST(dx.diagnosis_no AS VARCHAR) AS DIAG_NO,
dx.diagnosis_name AS DIAG_NAME,
dx.seq_no AS DIAG_SEQ_NO,
dx.diagnosis_type_code AS DIAGNOSIS_TYPE_CODE,
dx.admission_condition_code AS ADMISSION_CONDITION_CODE,
CAST(
CASE 
WHEN dx.diagnosis_type_code = 957005
AND TRIM(dx.diagnosis_no) LIKE 'I34%'
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_DEGEN_MV_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I60%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I61%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I62%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I63%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'I64%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_STROKE_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_no AS VARCHAR) LIKE 'N17%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'N99.0%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_AKI_DX,
CAST(
CASE 
WHEN    CAST(dx.diagnosis_name AS VARCHAR) LIKE '%胸骨深部%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%纵隔炎%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%胸骨后深部感染%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%深部手术切口感染%'
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_DEEP_INF_DX,
CAST(
CASE 
WHEN dx.diagnosis_type_code = 957005 
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_PRIMARY_DX,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY 
CASE 
WHEN dx.diagnosis_type_code = 957005 
THEN 0 
ELSE 1 
END,
dx.seq_no NULLS LAST,
     dx.mahp_dmts_icd_diagnosis_id) AS PRIMARY_RANK
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dx
ON dx.mahp_dmts_id = mh.MAHP_DMTS_ID
WHERE dx.is_del = 0
;
CREATE INDEX idx_cvd_qctag_inp_mvs_05_dx ON tmp.tmp_cvd_qctag_inp_mvs_05_dx(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_mvs_05_dx_id ON tmp.tmp_cvd_qctag_inp_mvs_05_dx(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 06 机械通气医嘱项：医嘱项内容匹配气管插管或机械通气，保留医嘱结束时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_06_vent;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_06_vent
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
CLI_ORDER_ID NUMERIC(19,
    0),
ORDER_TERMINATED_AT timestamp,
ORDER_ITEM_CONTENT varchar(512)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_06_vent
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
CLI_ORDER_ID,
ORDER_TERMINATED_AT,
ORDER_ITEM_CONTENT)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
yz.cli_order_id AS CLI_ORDER_ID,
yz.terminated_at AS ORDER_TERMINATED_AT,
yzmx.order_item_content AS ORDER_ITEM_CONTENT
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN ods_win60.inp_cli_order_item yzmx
ON yzmx.encounter_id = m.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order yz
ON yz.cli_order_id = yzmx.cli_order_id
WHERE yzmx.is_del = 0
AND yzmx.order_item_content ~ '气管插管|机械通气'
AND yz.is_del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
;
CREATE INDEX idx_cvd_qctag_inp_mvs_06_vent ON tmp.tmp_cvd_qctag_inp_mvs_06_vent(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 07 出院带药抗凝医嘱：场景 399201295 且医嘱项含华法林或新型口服抗凝药
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_07_anticoag;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_07_anticoag
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
CLI_ORDER_ID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_07_anticoag
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
CLI_ORDER_ID)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
cli.cli_order_id AS CLI_ORDER_ID
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = m.ENCOUNTER_ID
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = item.cli_order_id
AND cli.hospital_soid = item.hospital_soid
WHERE cli.is_del = 0
AND item.is_del = 0
AND cli.cli_order_scenario_code = 399201295
AND cli.cli_order_status != 98440
AND (   item.order_item_content ILIKE '%华法林%'
OR item.order_item_content ILIKE '%利伐沙班%'
OR item.order_item_content ILIKE '%阿哌沙班%'
OR item.order_item_content ILIKE '%艾多沙班%'
OR item.order_item_content ILIKE '%达比加群酯%')
;
CREATE INDEX idx_cvd_qctag_inp_mvs_07_anticoag ON tmp.tmp_cvd_qctag_inp_mvs_07_anticoag(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 08 经食道超声检查：住院 RIS 检查申请、报告与检查项目
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_08_tee_exam;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_08_tee_exam
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MEDTECH_RPT_ID VARCHAR(64),
REPORT_AT timestamp,
EXAM_ITEM_NAME varchar(256)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_08_tee_exam
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MEDTECH_RPT_ID,
REPORT_AT,
EXAM_ITEM_NAME)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
report.medtech_rpt_id AS MEDTECH_RPT_ID,
report.report_at AS REPORT_AT,
result.exam_item_name AS EXAM_ITEM_NAME
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN public.medtech_ris_report report
ON report.encounter_id = CAST(m.ENCOUNTER_ID AS VARCHAR)
INNER JOIN public.medtech_ris_report_result result
ON report.medtech_rpt_id = result.medtech_rpt_id
AND report.sys_soid = result.sys_soid
AND report.hospital_soid = result.hospital_soid
AND report.is_del = 0
AND result.is_del = 0
WHERE report.encounter_type_no IN ('4')
AND report.is_del = 0
AND report.is_del = 0
AND result.is_del = 0
AND result.is_del = 0
AND result.exam_item_name ILIKE '%经食道超声心动图%'
;
CREATE INDEX idx_cvd_qctag_inp_mvs_08_tee_exam ON tmp.tmp_cvd_qctag_inp_mvs_08_tee_exam(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 09 二尖瓣手术病案口径：2026 年出院、病案室已提交、命中二尖瓣手术
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_09_mahp_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_09_mahp_cohort
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAHP_DMTS_ID NUMERIC(19,
    0),
DISCHARGE_TYPE_CODE NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_09_mahp_cohort
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DISCHARGE_TYPE_CODE)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
mh.DISCHARGE_TYPE_CODE
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_04_mv_op op
ON op.MAHP_DMTS_ID = mh.MAHP_DMTS_ID
WHERE mh.MAHP_STATUS = 958566
AND mh.DISCHARGED_DATE >= DATE '2026-01-01'
AND mh.DISCHARGED_DATE < DATE '2027-01-01'
;
CREATE INDEX idx_cvd_qctag_inp_mvs_09_mahp_cohort ON tmp.tmp_cvd_qctag_inp_mvs_09_mahp_cohort(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 10 二尖瓣手术队列：MVS_FLAG 的成员集合
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_10_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_10_cohort
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_10_cohort
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_09_mahp_cohort c
;
CREATE INDEX idx_cvd_qctag_inp_mvs_10_cohort ON tmp.tmp_cvd_qctag_inp_mvs_10_cohort(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 11 住院死亡：离院方式为死亡
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_11_disch_death;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_11_disch_death
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_11_disch_death
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_09_mahp_cohort c
WHERE c.DISCHARGE_TYPE_CODE = 136924
;
CREATE INDEX idx_cvd_qctag_inp_mvs_11_disch_death ON tmp.tmp_cvd_qctag_inp_mvs_11_disch_death(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 12 术后机械通气至少 24 小时：医嘱结束时间与手术结束时间间隔不小于 24 小时
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_12_mv_24h;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_12_mv_24h
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_12_mv_24h
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
op.ENCOUNTER_ID_NATIVE,
op.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_04_mv_op op
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_06_vent vo
ON vo.ENCOUNTER_ID_NATIVE = op.ENCOUNTER_ID_NATIVE
AND vo.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
WHERE vo.ORDER_TERMINATED_AT - op.OP_END_AT >= INTERVAL '24 hours'
;
CREATE INDEX idx_cvd_qctag_inp_mvs_12_mv_24h ON tmp.tmp_cvd_qctag_inp_mvs_12_mv_24h(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 13 胸骨深部感染
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_13_deep_inf;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_13_deep_inf
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_13_deep_inf
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_05_dx dx
WHERE dx.IS_DEEP_INF_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_mvs_13_deep_inf ON tmp.tmp_cvd_qctag_inp_mvs_13_deep_inf(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 14 脑卒中：诊断编码 I60 至 I64 且入院病情为无
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_14_stroke;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_14_stroke
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_14_stroke
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_05_dx dx
WHERE dx.IS_STROKE_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_mvs_14_stroke ON tmp.tmp_cvd_qctag_inp_mvs_14_stroke(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 15 急性肾衰竭：诊断编码 N17 或 N99.0 且入院病情为无
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_15_aki;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_15_aki
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_15_aki
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_05_dx dx
WHERE dx.IS_AKI_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_mvs_15_aki ON tmp.tmp_cvd_qctag_inp_mvs_15_aki(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 16 退行性二尖瓣关闭不全手术：主要诊断 I34 系列
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_16_degen_surg;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_16_degen_surg
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_16_degen_surg
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_05_dx dx
WHERE dx.IS_DEGEN_MV_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_mvs_16_degen_surg ON tmp.tmp_cvd_qctag_inp_mvs_16_degen_surg(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 17 退行性二尖瓣关闭不全行修复术：诊断 I34 系列且手术编码 35.12004 或 35.33001
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_17_degen_repair;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_17_degen_repair
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_17_degen_repair
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_05_dx dx
ON dx.MAHP_DMTS_ID = mh.MAHP_DMTS_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mh.MAHP_DMTS_ID
WHERE dx.IS_DEGEN_MV_DX = 1
AND op.is_del = 0
AND (   CAST(op.operation_no AS VARCHAR) = '35.12004'
OR CAST(op.operation_no AS VARCHAR) = '35.33001')
;
CREATE INDEX idx_cvd_qctag_inp_mvs_17_degen_repair ON tmp.tmp_cvd_qctag_inp_mvs_17_degen_repair(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 18 非计划 48 小时内重返手术室：同一病案同一手术编码存在更晚且间隔小于 48 小时的手术
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_18_unplan_surg;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_18_unplan_surg
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_18_unplan_surg
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_operation t1
ON t1.mahp_dmts_id = mh.MAHP_DMTS_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation t2
ON t2.mahp_dmts_id = t1.mahp_dmts_id
AND t2.operation_no = t1.operation_no
AND t2.operation_start_at > t1.operation_start_at
AND t2.operation_start_at - t1.operation_start_at < INTERVAL '48 hours'
;
CREATE INDEX idx_cvd_qctag_inp_mvs_18_unplan_surg ON tmp.tmp_cvd_qctag_inp_mvs_18_unplan_surg(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 19 出院抗凝药物：出院带药场景且医嘱项命中抗凝药
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_19_dis_acgl;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_19_dis_acgl
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_19_dis_acgl
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
ac.ENCOUNTER_ID_NATIVE,
ac.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_07_anticoag ac
;
CREATE INDEX idx_cvd_qctag_inp_mvs_19_dis_acgl ON tmp.tmp_cvd_qctag_inp_mvs_19_dis_acgl(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 20 术中经食道超声：报告时间落在二尖瓣手术开始与结束之间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_20_tee;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_20_tee
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_20_tee
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID)
SELECT DISTINCT
op.ENCOUNTER_ID_NATIVE,
op.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_04_mv_op op
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_08_tee_exam te
ON te.ENCOUNTER_ID_NATIVE = op.ENCOUNTER_ID_NATIVE
AND te.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
WHERE te.REPORT_AT >= op.OP_START_AT
AND te.REPORT_AT <= op.OP_END_AT
;
CREATE INDEX idx_cvd_qctag_inp_mvs_20_tee ON tmp.tmp_cvd_qctag_inp_mvs_20_tee(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 21 主要诊断：病案主诊断类型 957005，按诊断序号取一条
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_21_diag_primary;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_21_diag_primary
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_21_diag_primary
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME)
SELECT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID,
dx.DIAG_NO AS PRIMARY_DIAG_NO,
dx.DIAG_NAME AS PRIMARY_DIAG_NAME
FROM tmp.tmp_cvd_qctag_inp_mvs_05_dx dx
WHERE dx.IS_PRIMARY_DX = 1
AND dx.PRIMARY_RANK = 1
;
CREATE INDEX idx_cvd_qctag_inp_mvs_21_diag_primary ON tmp.tmp_cvd_qctag_inp_mvs_21_diag_primary(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 22 主治医师：住院参与人主治类型 1000096 关联人员主档
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_22_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_22_doc
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ATTENDING_DOCTOR_ID varchar(64),
ATTENDING_DOCTOR_NO varchar(64),
ATTENDING_DOCTOR_NAME varchar(128),
RN BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_22_doc
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
RN)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
emp.employee_no AS ATTENDING_DOCTOR_NO,
emp.employee_name AS ATTENDING_DOCTOR_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY ip.participant_at DESC NULLS LAST,
     ip.inpat_participant_id DESC) AS RN
FROM tmp.tmp_cvd_qctag_inp_mvs_main m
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
CREATE INDEX idx_cvd_qctag_inp_mvs_22_doc ON tmp.tmp_cvd_qctag_inp_mvs_22_doc(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 99 最终结果：队列驱动，组合基础字段、手术字段与各标签
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_mvs_99_final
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
SURGERY_AT timestamp,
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
SURGERY_ID varchar(64),
SURGERY_NO varchar(64),
SURGERY_NAME varchar(128),
MVS_FLAG varchar(8),
DEGEN_MV_SURG_FLAG varchar(8),
DEGEN_MV_REPAIR_FLAG varchar(8),
UNPLAN_SURG_FLAG varchar(8),
TEE_FLAG varchar(8),
MV_24H_FLAG varchar(8),
DEEP_INF_FLAG varchar(8),
STROKE_FLAG varchar(8),
AKI_FLAG varchar(8),
DIS_ACGL_FLAG varchar(8),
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
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_mvs_99_final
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
SURGERY_AT,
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
SURGERY_ID,
SURGERY_NO,
SURGERY_NAME,
MVS_FLAG,
DEGEN_MV_SURG_FLAG,
DEGEN_MV_REPAIR_FLAG,
UNPLAN_SURG_FLAG,
TEE_FLAG,
MV_24H_FLAG,
DEEP_INF_FLAG,
STROKE_FLAG,
AKI_FLAG,
DIS_ACGL_FLAG,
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
SOURCE_HOSPITAL_SOID)
SELECT
b.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
b.PERSON_ID AS PERSON_ID,
     -- 患者标识
b.FULL_NAME AS FULL_NAME,
     -- 患者姓名
b.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
b.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
b.GENDER_NO AS GENDER_NO,
     -- 性别编号
b.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
CAST(op.OP_START_AT AS timestamp) AS SURGERY_AT,
     -- 手术时间
b.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室标识
b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编号
b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
b.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室标识
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
doc.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医师标识
doc.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医师编号
doc.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医师姓名
CAST(dp.PRIMARY_DIAG_NO AS varchar(64)) AS PRIMARY_DIAG_NO,
     -- 主要诊断编码
CAST(dp.PRIMARY_DIAG_NAME AS varchar(128)) AS PRIMARY_DIAG_NAME,
     -- 主要诊断名称
CAST(op.OP_ID AS varchar(64)) AS SURGERY_ID,
     -- 手术标识
CAST(op.OP_NO AS varchar(64)) AS SURGERY_NO,
     -- 手术编码
CAST(op.OP_NAME AS varchar(128)) AS SURGERY_NAME,
     -- 手术名称
CAST(
CASE 
WHEN c.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS MVS_FLAG,
     -- 二尖瓣手术标志
CAST(
CASE 
WHEN ds.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DEGEN_MV_SURG_FLAG,
     -- 退行性二尖瓣关闭不全手术标志
CAST(
CASE 
WHEN dr.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DEGEN_MV_REPAIR_FLAG,
     -- 退行性二尖瓣关闭不全修复术标志
CAST(
CASE 
WHEN up.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS UNPLAN_SURG_FLAG,
     -- 非计划二次手术标志
CAST(
CASE 
WHEN te.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS TEE_FLAG,
     -- 术中经食道超声标志
CAST(
CASE 
WHEN v24.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS MV_24H_FLAG,
     -- 术后机械通气至少24小时标志
CAST(
CASE 
WHEN di.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DEEP_INF_FLAG,
     -- 术后胸骨深部感染标志
CAST(
CASE 
WHEN st.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS STROKE_FLAG,
     -- 术后脑卒中标志
CAST(
CASE 
WHEN ak.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS AKI_FLAG,
     -- 术后急性肾衰竭标志
CAST(
CASE 
WHEN ac.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DIS_ACGL_FLAG,
     -- 出院抗凝药物使用标志
CAST(
CASE 
WHEN dd.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
     -- 住院死亡标志
'1' AS CURRENT_STATUS,
     -- 当前状态
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构标识
b.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区映射标识
b.SYS_SOID AS SYS_SOID,
     -- 系统标识
b.IS_DEL AS IS_DEL,
     -- 删除标志
b.CREATED_AT AS CREATED_AT,
     -- 创建时间
b.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 数据来源系统
b.IS_SYNC AS IS_SYNC,
     -- 是否同步
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(mh.SOURCE_TABLE_CREATED_AT AS varchar(64)) AS SOURCE_TABLE_CREATED_AT,
     -- 源表更新时间
CAST(b.LOCAL_TABLE_CREATED_AT AS varchar(64)) AS LOCAL_TABLE_CREATED_AT,
     -- 本地表更新时间
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_mvs_02_enc b
INNER JOIN tmp.tmp_cvd_qctag_inp_mvs_10_cohort c
ON b.ENCOUNTER_ID_NATIVE = c.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_03_mahp mh
ON b.ENCOUNTER_ID_NATIVE = mh.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
AND mh.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_04_mv_op op
ON b.ENCOUNTER_ID_NATIVE = op.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
AND op.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_21_diag_primary dp
ON b.ENCOUNTER_ID_NATIVE = dp.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dp.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_22_doc doc
ON b.ENCOUNTER_ID_NATIVE = doc.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = doc.SOURCE_HOSPITAL_SOID
AND doc.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_11_disch_death dd
ON b.ENCOUNTER_ID_NATIVE = dd.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dd.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_12_mv_24h v24
ON b.ENCOUNTER_ID_NATIVE = v24.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = v24.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_13_deep_inf di
ON b.ENCOUNTER_ID_NATIVE = di.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = di.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_14_stroke st
ON b.ENCOUNTER_ID_NATIVE = st.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = st.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_15_aki ak
ON b.ENCOUNTER_ID_NATIVE = ak.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ak.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_16_degen_surg ds
ON b.ENCOUNTER_ID_NATIVE = ds.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ds.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_17_degen_repair dr
ON b.ENCOUNTER_ID_NATIVE = dr.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dr.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_18_unplan_surg up
ON b.ENCOUNTER_ID_NATIVE = up.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = up.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_19_dis_acgl ac
ON b.ENCOUNTER_ID_NATIVE = ac.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ac.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_mvs_20_tee te
ON b.ENCOUNTER_ID_NATIVE = te.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = te.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_mvs_99_final ON tmp.tmp_cvd_qctag_inp_mvs_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 删除与插入：同一事务内先按主键清理本批历史行，再从结果临时表插入
-- ------------------------------------------------------------
DELETE 
FROM public.CVD_QCTAG_INP_MVS t
USING tmp.tmp_cvd_qctag_inp_mvs_main m,
     tmp.tmp_cvd_qctag_inp_mvs_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_MVS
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
SURGERY_AT,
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
SURGERY_ID,
SURGERY_NO,
SURGERY_NAME,
MVS_FLAG,
DEGEN_MV_SURG_FLAG,
DEGEN_MV_REPAIR_FLAG,
UNPLAN_SURG_FLAG,
TEE_FLAG,
MV_24H_FLAG,
DEEP_INF_FLAG,
STROKE_FLAG,
AKI_FLAG,
DIS_ACGL_FLAG,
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
LOCAL_TABLE_CREATED_AT)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者标识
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
f.SURGERY_AT AS SURGERY_AT,
     -- 手术时间
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室标识
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编号
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室标识
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医师标识
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医师编号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医师姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主要诊断编码
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主要诊断名称
f.SURGERY_ID AS SURGERY_ID,
     -- 手术标识
f.SURGERY_NO AS SURGERY_NO,
     -- 手术编码
f.SURGERY_NAME AS SURGERY_NAME,
     -- 手术名称
f.MVS_FLAG AS MVS_FLAG,
     -- 二尖瓣手术标志
f.DEGEN_MV_SURG_FLAG AS DEGEN_MV_SURG_FLAG,
     -- 退行性二尖瓣关闭不全手术标志
f.DEGEN_MV_REPAIR_FLAG AS DEGEN_MV_REPAIR_FLAG,
     -- 退行性二尖瓣关闭不全修复术标志
f.UNPLAN_SURG_FLAG AS UNPLAN_SURG_FLAG,
     -- 非计划二次手术标志
f.TEE_FLAG AS TEE_FLAG,
     -- 术中经食道超声标志
f.MV_24H_FLAG AS MV_24H_FLAG,
     -- 术后机械通气至少24小时标志
f.DEEP_INF_FLAG AS DEEP_INF_FLAG,
     -- 术后胸骨深部感染标志
f.STROKE_FLAG AS STROKE_FLAG,
     -- 术后脑卒中标志
f.AKI_FLAG AS AKI_FLAG,
     -- 术后急性肾衰竭标志
f.DIS_ACGL_FLAG AS DIS_ACGL_FLAG,
     -- 出院抗凝药物使用标志
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
     -- 住院死亡标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构标识
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区映射标识
f.SYS_SOID AS SYS_SOID,
     -- 系统标识
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 数据来源系统
f.IS_SYNC AS IS_SYNC,
     -- 是否同步
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表更新时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表更新时间
FROM tmp.tmp_cvd_qctag_inp_mvs_99_final f
WHERE f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_02_enc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_03_mahp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_04_mv_op;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_05_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_06_vent;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_07_anticoag;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_08_tee_exam;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_09_mahp_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_10_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_11_disch_death;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_12_mv_24h;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_13_deep_inf;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_14_stroke;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_15_aki;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_16_degen_surg;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_17_degen_repair;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_18_unplan_surg;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_19_dis_acgl;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_20_tee;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_21_diag_primary;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_22_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_mvs_99_final;
```

## 子作业 10 (job500801508213254162 - CVD_QCTAG_INP_PCI_60)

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

## 子作业 11 (job500801508213254165 - CVD_QCTAG_INP_STEMI_60)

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

