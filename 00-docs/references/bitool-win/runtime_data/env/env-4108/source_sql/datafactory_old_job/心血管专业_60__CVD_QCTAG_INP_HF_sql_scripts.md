# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254156 - CVD_QCTAG_INP_HF_60)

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

