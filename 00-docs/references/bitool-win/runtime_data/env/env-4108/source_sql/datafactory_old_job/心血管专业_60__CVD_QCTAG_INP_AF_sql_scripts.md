# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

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

