# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254160 - CVD_QCTAG_INP_MVS_60)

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

