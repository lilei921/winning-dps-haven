# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254149 - CVD_QCTAG_INP_CABG_60)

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

