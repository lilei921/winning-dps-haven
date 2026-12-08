# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254153 - CVD_QCTAG_INP_EVAR_60)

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

