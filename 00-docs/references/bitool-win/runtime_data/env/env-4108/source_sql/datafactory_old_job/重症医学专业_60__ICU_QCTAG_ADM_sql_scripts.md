# 作业: 重症医学专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498762682942875650 - ICU_QCTAG_ADM_60)

目标表：PUBLIC.ICU_QCTAG_ADM


```sql
-- ============================================================
-- ICU_QCTAG_ADM 重症医学专业 HDW 抽取脚本
-- 目标表: public.ICU_QCTAG_ADM
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 严格按桌面《01 质量指标核查协作.xlsx》重症医学 ODS_SQL 列实现
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_00_enc;
CREATE TABLE tmp.tmp_icu_qctag_adm_00_enc
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_adm_00_enc
(
ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
HOSPITAL_SOID,
HOSP_SCOPE_SOID
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_icu_qctag_adm_00_enc_key ON tmp.tmp_icu_qctag_adm_00_enc(ENCOUNTER_ID_TEXT);
-- ICU 病区就诊范围：ODS_SQL 统一口径 (ORG.ORG_NAME like '%重症%' 
OR ORG.ORG_NAME like '%ICU%')
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_00_icu;
CREATE TABLE tmp.tmp_icu_qctag_adm_00_icu
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
WARD_TOTAL_HOURS numeric(12,
     2),
ORG_NAME varchar(128)
);
-- 同一就诊可能存在多条 ICU 床日志，本表按就诊汇总为一行（保证与主表 1:1，避免主键冲突）：
--   WARD_TOTAL_HOURS 按每条床日志分别计算时长后直接累加（重叠段不合并、不去重）
--   注：不再输出 WARD_START_AT / WARD_END_AT —— 聚合后的首末时间已失真，
--       凡「入区时间」一律用 icis_busi_icu_info.icu_area_time（入区记录粒度，准确）；
--       凡「ICU 时长 / 超 48h」一律用 WARD_TOTAL_HOURS。
INSERT INTO tmp.tmp_icu_qctag_adm_00_icu
(
ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
WARD_TOTAL_HOURS,
ORG_NAME
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
ROUND((SUM(
CASE 
WHEN bt.start_at IS NOT NULL
THEN EXTRACT(EPOCH 
FROM (COALESCE(bt.end_at,
     clock_timestamp()) - bt.start_at)) / 3600.0
ELSE 0 
END))::numeric,
     2) AS WARD_TOTAL_HOURS,
MAX(org.org_name) AS ORG_NAME
FROM ods_win60.inpatient_encounter ie
LEFT JOIN ods_win60.inpat_bed_trace bt
ON bt.encounter_id = ie.encounter_id
AND bt.is_del = 0
LEFT JOIN ods_win60.organization org
ON bt.dept_id = org.org_id
AND org.is_del = 0
WHERE
ie.is_del = 0
AND (org.org_name LIKE '%重症%' 
OR org.org_name LIKE '%ICU%')
GROUP BY
ie.encounter_id
;
CREATE INDEX idx_tmp_icu_qctag_adm_00_icu_key ON tmp.tmp_icu_qctag_adm_00_icu(ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_main;
CREATE TABLE tmp.tmp_icu_qctag_adm_main
(
ICU_PATIENT_ID varchar(64),
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_adm_main
(
ICU_PATIENT_ID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_icu.icis_busi_inpatient inpat
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
inpat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_icu.icis_busi_icu_info info
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
info.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_icu.icis_busi_patient pat
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON pat.patient_id = inpat.patient_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
pat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_icu.icis_busi_patient_diag diag
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON diag.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
diag.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_icu.icis_busi_catheter_record cath
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON cath.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
cath.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_icu.icis_assess_form_data_total assess
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON assess.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
assess.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_emr_content ec
INNER JOIN ods_win60.inpatient_emr_set es
ON ec.inp_emr_set_id = es.inp_emr_set_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID = es.encounter_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM public.medtech_lis_report r
INNER JOIN public.medtech_lis_report_result rr
ON rr.medtech_rpt_id = r.medtech_rpt_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON inpat.his_inpatient_id = r.encounter_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND (
r.local_table_created_at ::timestamp >= ${QCTAG_INCREMENT_TIME}
OR rr.local_table_created_at ::timestamp >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM public.medtech_ris_report r
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON inpat.his_inpatient_id = r.encounter_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_yg.report_fill_main_info fm
INNER JOIN ods_yg.report_infect_base_info ib
ON fm.id = ib.fill_main_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON fm.visit_no = inpat.his_inpatient_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
fm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ib.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_yg.inpat_record_pipe rp
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON rp.visit_no = inpat.his_inpatient_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
rp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_wn_sm.th_busi_operation_info op
INNER JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON op.inhospitalno = inpat.his_inpatient_id
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = inpat.his_inpatient_id
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
info.icu_record_id AS ICU_PATIENT_ID,
inpat.his_inpatient_id AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
COALESCE(e.HOSP_SCOPE_SOID,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_bed_trace bt
INNER JOIN ods_win60.inpatient_encounter ie
ON bt.encounter_id = ie.encounter_id
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID = bt.encounter_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON inpat.his_inpatient_id = e.ENCOUNTER_ID_TEXT
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
WHERE
bt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_icu_qctag_adm_main_key ON tmp.tmp_icu_qctag_adm_main(ICU_PATIENT_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_01_base;
CREATE TABLE tmp.tmp_icu_qctag_adm_01_base
(
ICU_PATIENT_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_ID_TEXT varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ICU_RECORD_ID varchar(64),
ICU_ADMITTED_AT timestamp,
ICU_DISCHARGED_AT timestamp,
ICU_LOS_HOURS numeric(9,
     2),
DEPT_ID varchar(64),
DEPT_NAME varchar(128),
ADM_SRC_NO varchar(128),
ADM_TYPE_NO varchar(128),
VALID_FLAG varchar(8),
FATALITY_RATE numeric(9,
     4),
PAT_BIRTHDAY timestamp,
WARD_TOTAL_HOURS numeric(12,
     2),
WARD_NAME varchar(128)
);
INSERT INTO tmp.tmp_icu_qctag_adm_01_base
(
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
ICU_RECORD_ID,
ICU_ADMITTED_AT,
ICU_DISCHARGED_AT,
ICU_LOS_HOURS,
DEPT_ID,
DEPT_NAME,
ADM_SRC_NO,
ADM_TYPE_NO,
VALID_FLAG,
FATALITY_RATE,
PAT_BIRTHDAY,
WARD_TOTAL_HOURS,
WARD_NAME
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
inpat.patient_id AS PERSON_ID,
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
e.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
info.icu_record_id AS ICU_RECORD_ID,
info.icu_area_time AS ICU_ADMITTED_AT,
info.icu_leave_time AS ICU_DISCHARGED_AT,
CASE 
WHEN info.icu_area_time IS NOT NULL
THEN ROUND((EXTRACT(EPOCH 
FROM (COALESCE(info.icu_leave_time,
     clock_timestamp()) - info.icu_area_time)) / 3600.0)::numeric,
     2)
ELSE CAST(0 AS numeric(9,
     2)) 
END AS ICU_LOS_HOURS,
info.current_dept_code AS DEPT_ID,
info.current_dept_name AS DEPT_NAME,
LEFT(COALESCE(NULLIF(SUBSTRING(info.icu_source_dict 
FROM '"defaultValue":"([^"]*)"'),
     ''),
NULLIF(info.icu_source_dict,
     '')),
     32) AS ADM_SRC_NO,
info.un_plan_trans_in_dict AS ADM_TYPE_NO,
CASE 
WHEN COALESCE(info.icu_status_dict,
     '') IN ('1',
     '0') 
THEN '98175' 
ELSE '98176' 
END AS VALID_FLAG,
CAST(info.fatality_rate AS numeric(9,
     4)) AS FATALITY_RATE,
pat.birthday AS PAT_BIRTHDAY,
icu.WARD_TOTAL_HOURS AS WARD_TOTAL_HOURS,
icu.ORG_NAME AS WARD_NAME
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON m.ICU_PATIENT_ID = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_busi_patient pat
ON inpat.patient_id = pat.patient_id
LEFT JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_icu_qctag_adm_00_icu icu
ON icu.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_icu_qctag_adm_01_key ON tmp.tmp_icu_qctag_adm_01_base(ICU_PATIENT_ID,
     ICU_RECORD_ID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_02_sepsis;
CREATE TABLE tmp.tmp_icu_qctag_adm_02_sepsis
(
ICU_PATIENT_ID varchar(64),
SEPSIS_FLAG varchar(8),
IS_ADULT varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_02_sepsis
(
ICU_PATIENT_ID,
SEPSIS_FLAG,
IS_ADULT
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
-- 269271 修复：诊断兜底 =（编码 R57.200/A40/A41/R65 或 名称关键字）且（主要诊断 或 入院诊断）
CASE 
WHEN MAX(
CASE 
WHEN (diag.diag_code LIKE '%R57.200%'
OR COALESCE(diag.diag_name,
     '') ~ '(脓毒|感染性休克|败血|菌血)'
OR COALESCE(diag.diag_code,
     '') ~* '^(A40|A41|R65)')
AND (diag.diag_level_name = '主要诊断' 
OR diag.diag_type_name = '入院诊断')
THEN 1 
ELSE 0 
END) = 1
AND EXTRACT(YEAR 
FROM age(INPAT.INPATIENT_DATE,
     pat.birthday)) >= 18
THEN '98175' 
ELSE '98176' 
END AS SEPSIS_FLAG,
CASE 
WHEN EXTRACT(YEAR 
FROM age(INPAT.INPATIENT_DATE,
     pat.birthday)) >= 18 
THEN '98175' 
ELSE '98176' 
END AS IS_ADULT
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON m.ICU_PATIENT_ID = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_busi_patient pat
ON inpat.patient_id = pat.patient_id
LEFT JOIN ods_wn_icu.icis_busi_patient_diag diag
ON pat.patient_id = diag.patient_id
AND diag.del = '0'
GROUP BY
m.ICU_PATIENT_ID,
pat.birthday,
INPAT.INPATIENT_DATE
;
CREATE INDEX idx_tmp_icu_qctag_adm_02_key ON tmp.tmp_icu_qctag_adm_02_sepsis(ICU_PATIENT_ID);
-- R19 感染性休克集束化治疗 bundle：乳酸 + 血培养 + 晶体液 + 血管活性药 + 抗菌药物 五项齐备
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_03_bundle;
CREATE TABLE tmp.tmp_icu_qctag_adm_03_bundle
(
ICU_PATIENT_ID varchar(64),
IS_LACTATE smallint,
IS_BLOOD_CULTURE smallint,
IS_CRYSTALLOID smallint,
IS_VASOPRESSOR smallint,
IS_ANTIBIOTIC smallint
);
INSERT INTO tmp.tmp_icu_qctag_adm_03_bundle
(
ICU_PATIENT_ID,
IS_LACTATE,
IS_BLOOD_CULTURE,
IS_CRYSTALLOID,
IS_VASOPRESSOR,
IS_ANTIBIOTIC
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
MAX(
CASE 
WHEN oi.order_item_content LIKE '%乳酸%' 
AND oi.order_item_content NOT LIKE '%乳酸菌%' 
THEN 1 
ELSE 0 
END) AS IS_LACTATE,
MAX(
CASE 
WHEN oi.order_item_content LIKE '%血培养%' 
THEN 1 
ELSE 0 
END) AS IS_BLOOD_CULTURE,
MAX(
CASE 
WHEN oi.order_item_content LIKE '%氯化钠%'
OR oi.order_item_content LIKE '%林格%'
OR oi.order_item_content LIKE '%醋酸钠%' 
THEN 1 
ELSE 0 
END) AS IS_CRYSTALLOID,
MAX(
CASE 
WHEN oi.order_item_content LIKE '%去甲肾上腺素%'
OR oi.order_item_content LIKE '%去氧肾上腺素%'
OR oi.order_item_content LIKE '%多巴胺%'
OR oi.order_item_content LIKE '%血管加压素%' 
THEN 1 
ELSE 0 
END) AS IS_VASOPRESSOR,
MAX(
CASE 
WHEN oi.cs_type_code IN (98094,
     98095)
AND COALESCE(oi.antibactrl_level_code,
     0) <> 263885 
THEN 1 
ELSE 0 
END) AS IS_ANTIBIOTIC
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = e.ENCOUNTER_ID
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND o.is_del = 0
WHERE
CAST(o.cli_order_status AS VARCHAR) <> '98440'
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_03_key ON tmp.tmp_icu_qctag_adm_03_bundle(ICU_PATIENT_ID);
-- R23 抗菌药治疗 / R39 死亡 / R63 48h内肠内营养 / R48 手术+非计划转入
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_04_order;
CREATE TABLE tmp.tmp_icu_qctag_adm_04_order
(
ICU_PATIENT_ID varchar(64),
ANTIBACT_TREAT_FLAG varchar(8),
DEAD_FLAG varchar(8),
EN_IN48H_FLAG varchar(8),
IS_SURGERY_FLAG varchar(8),
UNPLAN_ICU_FLAG varchar(8),
PRONE_ORDER_FLAG varchar(8),
ARDS_VENT_ORDER_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_04_order
(
ICU_PATIENT_ID,
ANTIBACT_TREAT_FLAG,
DEAD_FLAG,
EN_IN48H_FLAG,
IS_SURGERY_FLAG,
UNPLAN_ICU_FLAG,
PRONE_ORDER_FLAG,
ARDS_VENT_ORDER_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN oi.cs_type_code IN (98094,
     98095)
AND COALESCE(oi.antibactrl_level_code,
     0) <> 263885
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ANTIBACT_TREAT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%死亡%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DEAD_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%肠内营养%'
AND o.prescribed_at >= info.icu_area_time
AND ROUND((EXTRACT(EPOCH 
FROM (o.prescribed_at - info.icu_area_time)) / 3600.0)::numeric,
     2) <= 48
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS EN_IN48H_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN 1 = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176' 
ELSE '98176' 
END AS IS_SURGERY_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(info.un_plan_trans_in_dict,
     '0') = '1' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS UNPLAN_ICU_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%俯卧位通气%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRONE_ORDER_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%呼吸机辅助呼吸%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ARDS_VENT_ORDER_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = e.ENCOUNTER_ID
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND o.is_del = 0
LEFT JOIN ods_wn_icu.icis_busi_icu_info info
ON m.ICU_PATIENT_ID = info.icu_record_id
LEFT JOIN ods_wn_icu.icis_busi_inpatient inpat
ON info.inpatient_id = inpat.inpatient_id
WHERE
CAST(o.cli_order_status AS VARCHAR) <> '98440'
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_04_key ON tmp.tmp_icu_qctag_adm_04_order(ICU_PATIENT_ID);
-- 手术患者：th_busi_operation_info + th_busi_doc_anaes_rec，STATE IN ('05',
    '06')
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_05_surgery;
CREATE TABLE tmp.tmp_icu_qctag_adm_05_surgery
(
ENCOUNTER_ID_TEXT varchar(64),
SURGERY_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_05_surgery
(
ENCOUNTER_ID_TEXT,
SURGERY_FLAG
)
SELECT DISTINCT
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
'98175' AS SURGERY_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON op.inhospitalno = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON op.regoptid = ar.regoptid
WHERE
op.state IN ('05',
     '06')
;
CREATE INDEX idx_tmp_icu_qctag_adm_05_key ON tmp.tmp_icu_qctag_adm_05_surgery(ENCOUNTER_ID_TEXT);
-- R33 镇痛评估 / R36 镇静评估（病历文书口径）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_06_emr;
CREATE TABLE tmp.tmp_icu_qctag_adm_06_emr
(
ICU_PATIENT_ID varchar(64),
ANALGESIA_ASSESS_FLAG varchar(8),
SEDATIVE_ASSESS_FLAG varchar(8),
ARDS_EMR_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_06_emr
(
ICU_PATIENT_ID,
ANALGESIA_ASSESS_FLAG,
SEDATIVE_ASSESS_FLAG,
ARDS_EMR_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%疼痛评估%'
OR es.inp_emr_set_title LIKE '%疼痛评分%'
OR ec.inp_emr_content_plain_text LIKE '%NRS评分%'
OR ec.inp_emr_content_plain_text LIKE '%CPOT评分%'
OR ec.inp_emr_content_plain_text LIKE '%BPS评分%')
AND es.inp_emr_display_status_code = 399297355
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ANALGESIA_ASSESS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%镇静评估%'
OR es.inp_emr_set_title LIKE '%镇静评分%'
OR ec.inp_emr_content_plain_text LIKE '%RASS评分%'
OR ec.inp_emr_content_plain_text LIKE '%SAS评分%')
AND es.inp_emr_display_status_code = 399297355
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SEDATIVE_ASSESS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN cls.emr_class_name LIKE '%病程记录%'
AND ec.inp_emr_content_plain_text LIKE '%急性呼吸窘迫综合征%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ARDS_EMR_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_win60.inpatient_emr_set es
ON es.encounter_id = e.ENCOUNTER_ID
AND es.is_del = 0
LEFT JOIN ods_win60.emr_class cls
ON es.inp_emr_class_id = cls.emr_class_id
AND cls.is_del = 0
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND ec.is_del = 0
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_06_key ON tmp.tmp_icu_qctag_adm_06_emr(ICU_PATIENT_ID);
-- R60/R61 急性脑损伤：诊断号集合 + 颅脑影像异常
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_07_abi;
CREATE TABLE tmp.tmp_icu_qctag_adm_07_abi
(
ICU_PATIENT_ID varchar(64),
ABI_DX_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_07_abi
(
ICU_PATIENT_ID,
ABI_DX_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_no LIKE 'S06%'
OR dx.diagnosis_no LIKE 'I63%'
OR dx.diagnosis_no LIKE 'I60%'
OR dx.diagnosis_no LIKE 'I61%'
OR dx.diagnosis_no LIKE 'G0%'
OR dx.diagnosis_no LIKE 'G40%'
OR dx.diagnosis_no LIKE 'I46%'
OR dx.diagnosis_no LIKE 'G93.1%'
OR dx.diagnosis_no LIKE 'T67.0%'
OR dx.diagnosis_no LIKE 'C70%'
OR dx.diagnosis_no LIKE 'C71%'
OR dx.diagnosis_no LIKE 'C72%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ABI_DX_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = e.ENCOUNTER_ID
AND dx.is_del = 0
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_07_key ON tmp.tmp_icu_qctag_adm_07_abi(ICU_PATIENT_ID);
-- R60/R61 颅脑影像异常（od_wn_ris 检查报告）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_08_ris;
CREATE TABLE tmp.tmp_icu_qctag_adm_08_ris
(
ICU_PATIENT_ID varchar(64),
ABI_RIS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_08_ris
(
ICU_PATIENT_ID,
ABI_RIS_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN rr.exam_findings NOT LIKE '%未见明显异常%'
AND rr.exam_findings NOT LIKE '%未见异常%'
AND (rr.exam_findings LIKE '%脑出血%'
OR rr.exam_findings LIKE '%蛛网膜下腔出血%'
OR rr.exam_findings LIKE '%硬膜下出血%'
OR rr.exam_findings LIKE '%硬膜外出血%'
OR rr.exam_findings LIKE '%脑挫裂伤%'
OR rr.exam_findings LIKE '%脑梗死%'
OR rr.exam_findings LIKE '%脑梗塞%'
OR rr.exam_findings LIKE '%脑缺血%'
OR rr.exam_findings LIKE '%颅内占位%'
OR rr.exam_findings LIKE '%脑肿瘤%'
OR rr.exam_findings LIKE '%脑水肿%'
OR rr.exam_findings LIKE '%脑疝%'
OR rr.exam_findings LIKE '%颅内感染%'
OR rr.exam_findings LIKE '%脑脓肿%'
OR rr.exam_findings LIKE '%脑膜炎%'
OR rr.exam_findings LIKE '%颅骨骨折%'
OR rr.exam_findings LIKE '%脑积水%'
OR rr.exam_findings LIKE '%弥漫性轴索损伤%')
AND rr.exam_item_name LIKE '%颅脑%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ABI_RIS_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN public.medtech_ris_report r
ON r.encounter_id = m.ENCOUNTER_ID_TEXT
LEFT JOIN public.medtech_ris_report_result rr
ON rr.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND r.exec_dept_id IS NOT NULL
AND COALESCE(rr.is_del,
     0) = 0
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_08_key ON tmp.tmp_icu_qctag_adm_08_ris(ICU_PATIENT_ID);
-- R16 APACHE II 首次评分：按 SCORE_TIME 排序取 RN=1
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_09b_apache;
CREATE TABLE tmp.tmp_icu_qctag_adm_09b_apache
(
ICU_RECORD_ID varchar(64),
SCORE numeric(9,
     2),
RN numeric(19,
     0)
);
INSERT INTO tmp.tmp_icu_qctag_adm_09b_apache
(
ICU_RECORD_ID,
SCORE,
RN
)
SELECT
assess.icu_record_id AS ICU_RECORD_ID,
CAST(assess.total_score AS numeric) AS SCORE,
ROW_NUMBER() OVER (PARTITION BY assess.icu_record_id 
ORDER BY assess.score_time) AS RN
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON m.ICU_PATIENT_ID = info.icu_record_id
INNER JOIN ods_wn_icu.icis_assess_form_data_total assess
ON assess.icu_record_id = info.icu_record_id
AND assess.is_del = '0'
INNER JOIN ods_wn_icu.icis_assess_form_config conf
ON conf.id = assess.form_id
AND conf.form_code = 'WN_ICIS_ASS_APACHEII'
WHERE
NULLIF(assess.total_score,
     '') IS NOT NULL
;
CREATE INDEX idx_tmp_icu_qctag_adm_09b_key ON tmp.tmp_icu_qctag_adm_09b_apache(ICU_RECORD_ID,
     RN);
-- ICU 评估表：GCS / APACHE II（首次）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_09_assess;
CREATE TABLE tmp.tmp_icu_qctag_adm_09_assess
(
ICU_PATIENT_ID varchar(64),
APACHE_II_SCORE numeric(9,
     2),
GCS_SCORE numeric(9,
     2),
CONSC_ASSESS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_09_assess
(
ICU_PATIENT_ID,
APACHE_II_SCORE,
GCS_SCORE,
CONSC_ASSESS_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
MAX(
CASE 
WHEN a_first.RN = 1 
THEN a_first.SCORE 
END) AS APACHE_II_SCORE,
MAX(
CASE 
WHEN conf.form_code = 'WN_ICIS_ASS_GCS'
AND NULLIF(assess.total_score,
     '') IS NOT NULL
THEN CAST(assess.total_score AS numeric) 
END) AS GCS_SCORE,
CASE 
WHEN MAX(
CASE 
WHEN conf.form_code = 'WN_ICIS_ASS_GCS'
AND NULLIF(assess.total_score,
     '') IS NOT NULL
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CONSC_ASSESS_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info
ON m.ICU_PATIENT_ID = info.icu_record_id
LEFT JOIN ods_wn_icu.icis_assess_form_data_total assess
ON assess.icu_record_id = info.icu_record_id
AND assess.is_del = '0'
LEFT JOIN ods_wn_icu.icis_assess_form_config conf
ON conf.id = assess.form_id
LEFT JOIN tmp.tmp_icu_qctag_adm_09b_apache a_first
ON a_first.ICU_RECORD_ID = info.icu_record_id
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_09_key ON tmp.tmp_icu_qctag_adm_09_assess(ICU_PATIENT_ID);
-- R58 血管导管 / R55 有创呼吸机 / R54 VAP / R57 CRBSI
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_10_device;
CREATE TABLE tmp.tmp_icu_qctag_adm_10_device
(
ICU_PATIENT_ID varchar(64),
VESSEL_CATH_FLAG varchar(8),
VENT_FLAG varchar(8),
VAP_FLAG varchar(8),
CRBSI_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_10_device
(
ICU_PATIENT_ID,
VESSEL_CATH_FLAG,
VENT_FLAG,
VAP_FLAG,
CRBSI_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN cath.catheter_name LIKE '%中心静脉导管%'
OR cath.catheter_name LIKE '%输液港%'
OR cath.catheter_name LIKE '%脐静脉%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VESSEL_CATH_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN rp.record_type = '0002-009'
AND (fm.dept_name LIKE '%重症%' 
OR fm.dept_name LIKE '%ICU%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VENT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ib.pat_infect_part_code = '001002' 
AND rp.record_type = '0002-009' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VAP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ib.pat_infect_part_code = '003002'
AND (ib.pat_rsk_factor_name LIKE '%PICC%'
OR ib.pat_rsk_factor_name LIKE '%CVC%'
OR ib.pat_rsk_factor_name LIKE '%输液港%'
OR ib.pat_rsk_factor_name LIKE '%脐静脉%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CRBSI_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat
ON inpat.his_inpatient_id = m.ENCOUNTER_ID_TEXT
LEFT JOIN ods_wn_icu.icis_busi_icu_info info
ON m.ICU_PATIENT_ID = info.icu_record_id
LEFT JOIN ods_wn_icu.icis_busi_catheter_record cath
ON cath.icu_record_id = info.icu_record_id
AND cath.is_del = '0'
LEFT JOIN ods_wn_icu.icis_base_catheter base
ON cath.catheter_code = base.catheter_code
LEFT JOIN ods_wn_icu.icis_sys_dict_item item
ON item.dict_code = base.catheter_type_dict
AND item.dict_group_code = 'ICIS_DICT_CATHETER_TYPE'
LEFT JOIN ods_yg.inpat_record_pipe rp
ON rp.visit_no = inpat.his_inpatient_id
LEFT JOIN ods_yg.report_fill_main_info fm
ON fm.visit_no = inpat.his_inpatient_id
AND fm.card_code = 'YG001'
AND fm.card_status = 2
AND fm.has_delete = 0
LEFT JOIN ods_yg.report_infect_base_info ib
ON fm.id = ib.fill_main_id
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_10_key ON tmp.tmp_icu_qctag_adm_10_device(ICU_PATIENT_ID);
-- R22 抗菌药前病原学送检：标本采集时间 <= 首次抗菌药给药时间
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_11_abx_first;
CREATE TABLE tmp.tmp_icu_qctag_adm_11_abx_first
(
ICU_PATIENT_ID varchar(64),
FIRST_ABX_AT timestamp
);
INSERT INTO tmp.tmp_icu_qctag_adm_11_abx_first
(
ICU_PATIENT_ID,
FIRST_ABX_AT
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
MIN(o.start_at) AS FIRST_ABX_AT
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e
ON e.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = e.ENCOUNTER_ID
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND o.is_del = 0
WHERE
oi.cs_type_code IN (98094,
     98095)
AND COALESCE(oi.antibactrl_level_code,
     0) <> 263885
AND oi.drug_use_intention_code = 383941
AND CAST(o.cli_order_status AS VARCHAR) <> '98440'
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_11_key ON tmp.tmp_icu_qctag_adm_11_abx_first(ICU_PATIENT_ID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_12_lis;
CREATE TABLE tmp.tmp_icu_qctag_adm_12_lis
(
ICU_PATIENT_ID varchar(64),
SPECIMEN_AT timestamp
);
INSERT INTO tmp.tmp_icu_qctag_adm_12_lis
(
ICU_PATIENT_ID,
SPECIMEN_AT
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
MIN(r.receive_at) AS SPECIMEN_AT
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN public.medtech_lis_report r
ON r.encounter_id = m.ENCOUNTER_ID_TEXT
INNER JOIN public.medtech_lis_report_result rr
ON rr.medtech_rpt_id = r.medtech_rpt_id
WHERE
COALESCE(r.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND TRIM(rr.labtest_index_code) IN (
'02031003',
     '02041016',
     '02081019',
     '04031004',
     '04031006',
     '04031012',
'04031014',
     '04031016',
     '04031018',
     '04031022',
     '04031032',
     '04031047',
'04031079',
     '04031080',
     '04031081',
     '04031082',
     '04031083',
     '04031084',
'04031085',
     '04031086',
     '04031087',
     '04031088',
     '04031089',
     '04031090',
'04031091',
     '04031092',
     '04031093',
     '04031094',
     '04031095',
     '04031096',
'04031097',
     '04031101',
     '04031106',
     '04031107',
     '04031109',
     '04031110',
'04031114',
     '04031115',
     '04031125',
     '04031126',
     '04031131',
     '04031132',
'04031134',
     '04031142',
     '04031146',
     '04031151',
     '04031263',
     '04031271',
'04031272',
     '04061012',
     '04061014',
     '04061016',
     '04061038',
     '04061050',
'04061105',
     '04061132',
     '06011021',
     '06011022',
     '06011025',
     '06011027',
'06011028',
     '06011029',
     '06011035',
     '06011036',
     '06011037',
     '06011041',
'06011044',
     '06011045',
     '06011048',
     '06011062',
     '06011063',
     '06011064',
'06011065',
     '06011072',
     '07011012',
     '25015200',
     '25017200',
     '25019200',
'25174200',
     'TRUST'
)
AND r.encounter_id > '0'
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_12_key ON tmp.tmp_icu_qctag_adm_12_lis(ICU_PATIENT_ID);
-- R64 入住 ICU 超 48h；R51 转出后 48h 内重返
--   LOS_48H：用 _00_icu 的逐段累加时长（聚合后的时长是准确的）
--   BACK_48H：用「入区记录」粒度判断——上一次出区时间(icu_leave_time) 与本次入区时间(icu_area_time) 间隔 < 48h，
--             不能再用聚合后的首末时间
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_19_cath;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_18_skin;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_17_moni;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_16_qc;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_13_prev;
CREATE TABLE tmp.tmp_icu_qctag_adm_13_prev
(
ICU_RECORD_ID varchar(64),
ICU_AREA_TIME timestamp,
PREV_LEAVE_AT timestamp
);
INSERT INTO tmp.tmp_icu_qctag_adm_13_prev
(
ICU_RECORD_ID,
ICU_AREA_TIME,
PREV_LEAVE_AT
)
SELECT
info.icu_record_id AS ICU_RECORD_ID,
info.icu_area_time AS ICU_AREA_TIME,
LAG(info.icu_leave_time) OVER (
PARTITION BY info.inpatient_id
ORDER BY info.icu_area_time,
     info.icu_record_id
) AS PREV_LEAVE_AT
FROM ods_wn_icu.icis_busi_icu_info info
WHERE
info.inpatient_id IN (
SELECT cur_info.inpatient_id
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info cur_info
ON cur_info.icu_record_id = m.ICU_PATIENT_ID
)
;
CREATE INDEX idx_tmp_icu_qctag_adm_13_prev_key ON tmp.tmp_icu_qctag_adm_13_prev(ICU_RECORD_ID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_13_bed;
CREATE TABLE tmp.tmp_icu_qctag_adm_13_bed
(
ICU_PATIENT_ID varchar(64),
LOS_48H_FLAG varchar(8),
BACK_48H_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_13_bed
(
ICU_PATIENT_ID,
LOS_48H_FLAG,
BACK_48H_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN COALESCE(icu.WARD_TOTAL_HOURS,
     0) > 48
THEN '98175' 
ELSE '98176' 
END AS LOS_48H_FLAG,
CASE 
WHEN pv.PREV_LEAVE_AT IS NOT NULL
AND pv.ICU_AREA_TIME IS NOT NULL
AND pv.ICU_AREA_TIME > pv.PREV_LEAVE_AT
AND ROUND((EXTRACT(EPOCH 
FROM (pv.ICU_AREA_TIME - pv.PREV_LEAVE_AT)) / 3600.0)::numeric,
     2) <= 48
THEN '98175' 
ELSE '98176' 
END AS BACK_48H_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
LEFT JOIN tmp.tmp_icu_qctag_adm_00_icu icu
ON icu.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_icu_qctag_adm_13_prev pv
ON pv.ICU_RECORD_ID = m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_13_key ON tmp.tmp_icu_qctag_adm_13_bed(ICU_PATIENT_ID);
-- R25 ICU 深静脉血栓预防（VTE 量表 VTE预防策略及疗程）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_15_los;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_14_vte;
CREATE TABLE tmp.tmp_icu_qctag_adm_14_vte
(
ICU_PATIENT_ID varchar(64),
DVT_PREV_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_14_vte
(
ICU_PATIENT_ID,
DVT_PREV_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN sr.scale_name = 'VTE预防策略及疗程' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS DVT_PREV_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_vte.scale_report sr
ON sr.jzlsh = m.ENCOUNTER_ID_TEXT
AND sr.is_deleted = false
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_14_key ON tmp.tmp_icu_qctag_adm_14_vte(ICU_PATIENT_ID);
-- R7 ICU 实际占用床日：单条 bed_trace (
END-START)/86400 < 1 记 1 天，否则 ROUND；ICU_LOS_HOURS = 床日 × 24
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_15_los;
CREATE TABLE tmp.tmp_icu_qctag_adm_15_los
(
ICU_PATIENT_ID varchar(64),
LOS_DAYS numeric(9,
     2)
);
INSERT INTO tmp.tmp_icu_qctag_adm_15_los
(
ICU_PATIENT_ID,
LOS_DAYS
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
SUM(
CASE
WHEN EXTRACT(EPOCH 
FROM (bt.end_at - bt.start_at)) / 86400.0 < 1 
THEN CAST(1 AS numeric(9,
     2))
ELSE ROUND((EXTRACT(EPOCH 
FROM (bt.end_at - bt.start_at)) / 86400.0)::numeric,
     2)
END
) AS LOS_DAYS
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN tmp.tmp_icu_qctag_adm_00_enc e_los
ON e_los.ENCOUNTER_ID_TEXT = m.ENCOUNTER_ID_TEXT
INNER JOIN ods_win60.inpat_bed_trace bt
ON bt.encounter_id = e_los.ENCOUNTER_ID
WHERE
bt.is_del = 0
AND bt.end_at IS NOT NULL
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_15_key ON tmp.tmp_icu_qctag_adm_15_los(ICU_PATIENT_ID);
-- S16: 重症质控表标签（感染性休克 / 集束化 1h-3h-6h）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_16_qc;
CREATE TABLE tmp.tmp_icu_qctag_adm_16_qc
(
ICU_PATIENT_ID varchar(64),
SHOCK_FLAG varchar(8),
BUNDLE_1H_FLAG varchar(8),
BUNDLE_3H_FLAG varchar(8),
BUNDLE_6H_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_16_qc
(
ICU_PATIENT_ID,
SHOCK_FLAG,
BUNDLE_1H_FLAG,
BUNDLE_3H_FLAG,
BUNDLE_6H_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN CAST(qc.infectious_shock AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS SHOCK_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN CAST(qc.tramylation_treatment_1h AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS BUNDLE_1H_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN CAST(qc.tramylation_treatment_3h AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS BUNDLE_3H_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN CAST(qc.tramylation_treatment_6h AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS BUNDLE_6H_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
INNER JOIN ods_wn_icu.icis_busi_quality_control qc
ON qc.icu_record_id = m.ICU_PATIENT_ID
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_16_key ON tmp.tmp_icu_qctag_adm_16_qc(ICU_PATIENT_ID);
-- S17: 监测项目记录（有创血流动力学监测 / 约束记录，沿用参考脚本口径）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_17_moni;
CREATE TABLE tmp.tmp_icu_qctag_adm_17_moni
(
ICU_PATIENT_ID varchar(64),
HM_FLAG varchar(8),
RESTRAINT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_17_moni
(
ICU_PATIENT_ID,
HM_FLAG,
RESTRAINT_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN COUNT(rec.icu_record_id) > 0 
THEN '98175' 
ELSE '98176' 
END AS HM_FLAG,
CASE 
WHEN COUNT(rec.icu_record_id) > 0 
THEN '98175' 
ELSE '98176' 
END AS RESTRAINT_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
LEFT JOIN ods_wn_icu.icis_busi_moniitem_record rec
ON rec.icu_record_id = m.ICU_PATIENT_ID
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_17_key ON tmp.tmp_icu_qctag_adm_17_moni(ICU_PATIENT_ID);
-- S18: 皮肤记录（压力性损伤）
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_18_skin;
CREATE TABLE tmp.tmp_icu_qctag_adm_18_skin
(
ICU_PATIENT_ID varchar(64),
PI_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_18_skin
(
ICU_PATIENT_ID,
PI_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN COUNT(sk.icu_record_id) > 0 
THEN '98175' 
ELSE '98176' 
END AS PI_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
LEFT JOIN ods_wn_icu.icis_busi_skin_record sk
ON sk.icu_record_id = m.ICU_PATIENT_ID
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_18_key ON tmp.tmp_icu_qctag_adm_18_skin(ICU_PATIENT_ID);
-- S19: 导尿管置管记录
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_19_cath;
CREATE TABLE tmp.tmp_icu_qctag_adm_19_cath
(
ICU_PATIENT_ID varchar(64),
CATHETER_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_adm_19_cath
(
ICU_PATIENT_ID,
CATHETER_FLAG
)
SELECT
m.ICU_PATIENT_ID AS ICU_PATIENT_ID,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(ucat.catheter_name,
     ubase.catheter_name,
ucat.cath_posi_dict_name,
     ubase.catheter_desc,
ubase.catheter_attrnames,
     '') ~ '(导尿|尿管|Foley|FOLEY)'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS CATHETER_FLAG
FROM tmp.tmp_icu_qctag_adm_main m
LEFT JOIN ods_wn_icu.icis_busi_catheter_record ucat
ON ucat.icu_record_id = m.ICU_PATIENT_ID
AND ucat.is_del = '0'
LEFT JOIN ods_wn_icu.icis_base_catheter ubase
ON ubase.catheter_code = ucat.catheter_code
GROUP BY
m.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_19_key ON tmp.tmp_icu_qctag_adm_19_cath(ICU_PATIENT_ID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_99_final;
CREATE TABLE tmp.tmp_icu_qctag_adm_99_final
(
ICU_PATIENT_ID varchar(64),
ICU_ADMITTED_AT timestamp,
ICU_DISCHARGED_AT timestamp,
ICU_LOS_HOURS numeric(9,
     2),
PERSON_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADM_SRC_NO varchar(128),
ADM_TYPE_NO varchar(128),
IS_SURGERY_ADM_FLAG varchar(8),
ET_SURGERY_FLAG varchar(8),
APACHE_DIAG_SCORE numeric(9,
     2),
GCS_SCORE numeric(9,
     2),
SOFA_SCORE numeric(9,
     2),
VALID_FLAG varchar(8),
APACHE_II_SCORE numeric(9,
     2),
APACHE_II_SCORE_GT15_FLAG varchar(8),
ICU_UNPLAN_FLAG varchar(8),
ICU_ENTRY_OUT48H_FLAG varchar(8),
ICU_BACK_24H_OR_48H_FLAG varchar(8),
SHOCK_PATIENT_FLAG varchar(8),
SEPSIS_FLAG varchar(8),
BUNDLE_SS_FLAG varchar(8),
BUNDLE_1H_SS_FLAG varchar(8),
BUNDLE_3H_SS_FLAG varchar(8),
BUNDLE_6H_SS_FLAG varchar(8),
DEAD_FLAG varchar(8),
BRAIN_DEATH_FLAG varchar(8),
FATAL_INDEX numeric(6,
     4),
ANALGESIA_ASSESS_FLAG varchar(8),
SEDATIVE_ASSESS_FLAG varchar(8),
CONSC_ASSESS_FLAG varchar(8),
ICU_EN_IN48H_FLAG varchar(8),
SP_INITIATED_HM_FLAG varchar(8),
VENT_FLAG varchar(8),
VAP_PT_FLAG varchar(8),
ANTIBACT_TREAT_FLAG varchar(8),
PRE_ANTIBACT_SPECI_TEST_FLAG varchar(8),
MS_ARDS_PT_FLAG varchar(8),
ARDS_PRONE_FLAG varchar(8),
ARDS_PRONE_ACC_FLAG varchar(8),
ABI_FLAG varchar(8),
ABI_ASSESS_FLAG varchar(8),
PPV_INITIATED_SBI_FLAG varchar(8),
PPV_INITIATED_FLAG varchar(8),
RESTRAINT_FLAG varchar(8),
PI_FLAG varchar(8),
ICU_DVT_PT_FLAG varchar(8),
VESSEL_CATH_FLAG varchar(8),
CATHETER_FLAG varchar(8),
CURRENT_STATUS varchar(64),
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
INSERT INTO tmp.tmp_icu_qctag_adm_99_final
(
ICU_PATIENT_ID,
ICU_ADMITTED_AT,
ICU_DISCHARGED_AT,
ICU_LOS_HOURS,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADM_SRC_NO,
ADM_TYPE_NO,
IS_SURGERY_ADM_FLAG,
ET_SURGERY_FLAG,
APACHE_DIAG_SCORE,
GCS_SCORE,
SOFA_SCORE,
VALID_FLAG,
APACHE_II_SCORE,
APACHE_II_SCORE_GT15_FLAG,
ICU_UNPLAN_FLAG,
ICU_ENTRY_OUT48H_FLAG,
ICU_BACK_24H_OR_48H_FLAG,
SHOCK_PATIENT_FLAG,
SEPSIS_FLAG,
BUNDLE_SS_FLAG,
BUNDLE_1H_SS_FLAG,
BUNDLE_3H_SS_FLAG,
BUNDLE_6H_SS_FLAG,
DEAD_FLAG,
BRAIN_DEATH_FLAG,
FATAL_INDEX,
ANALGESIA_ASSESS_FLAG,
SEDATIVE_ASSESS_FLAG,
CONSC_ASSESS_FLAG,
ICU_EN_IN48H_FLAG,
SP_INITIATED_HM_FLAG,
VENT_FLAG,
VAP_PT_FLAG,
ANTIBACT_TREAT_FLAG,
PRE_ANTIBACT_SPECI_TEST_FLAG,
MS_ARDS_PT_FLAG,
ARDS_PRONE_FLAG,
ARDS_PRONE_ACC_FLAG,
ABI_FLAG,
ABI_ASSESS_FLAG,
PPV_INITIATED_SBI_FLAG,
PPV_INITIATED_FLAG,
RESTRAINT_FLAG,
PI_FLAG,
ICU_DVT_PT_FLAG,
VESSEL_CATH_FLAG,
CATHETER_FLAG,
CURRENT_STATUS,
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
b.ICU_PATIENT_ID AS ICU_PATIENT_ID,
b.ICU_ADMITTED_AT AS ICU_ADMITTED_AT,
b.ICU_DISCHARGED_AT AS ICU_DISCHARGED_AT,
ROUND(COALESCE(l15.LOS_DAYS,
     0) * 24.0,
     2) AS ICU_LOS_HOURS,
b.PERSON_ID AS PERSON_ID,
b.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_ID AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.ADM_SRC_NO AS ADM_SRC_NO,
CASE 
WHEN COALESCE(o4.UNPLAN_ICU_FLAG,
     '98176') = '98175' 
THEN '2' 
ELSE '1' 
END AS ADM_TYPE_NO,
COALESCE(sg.SURGERY_FLAG,
     '98176') AS IS_SURGERY_ADM_FLAG,
CASE 
WHEN CAST(info.surgical_patients AS VARCHAR) = '1' 
THEN '98175' 
ELSE '98176' 
END AS ET_SURGERY_FLAG,
CAST(0 AS numeric(9,
     2)) AS APACHE_DIAG_SCORE,
a9.GCS_SCORE AS GCS_SCORE,
CAST(0 AS numeric(9,
     2)) AS SOFA_SCORE,
b.VALID_FLAG AS VALID_FLAG,
a9.APACHE_II_SCORE AS APACHE_II_SCORE,
CASE 
WHEN COALESCE(a9.APACHE_II_SCORE,
     0) >= 15 
THEN '98175' 
ELSE '98176' 
END AS APACHE_II_SCORE_GT15_FLAG,
CASE 
WHEN COALESCE(o4.UNPLAN_ICU_FLAG,
     '98176') = '98175'
AND COALESCE(sg.SURGERY_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS ICU_UNPLAN_FLAG,
COALESCE(b13.LOS_48H_FLAG,
     '98176') AS ICU_ENTRY_OUT48H_FLAG,
COALESCE(b13.BACK_48H_FLAG,
     '98176') AS ICU_BACK_24H_OR_48H_FLAG,
COALESCE(q16.SHOCK_FLAG,
     '98176') AS SHOCK_PATIENT_FLAG,
-- 269271 修复：分母与分子同源，质控表 infectious_shock/bundle 任一命中即计入，保证分子 <= 分母
CASE 
WHEN COALESCE(s2.SEPSIS_FLAG,
     '98176') = '98175'
OR COALESCE(q16.SHOCK_FLAG,
     '98176') = '98175'
OR COALESCE(q16.BUNDLE_1H_FLAG,
     '98176') = '98175'
OR COALESCE(q16.BUNDLE_3H_FLAG,
     '98176') = '98175'
OR COALESCE(q16.BUNDLE_6H_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS SEPSIS_FLAG,
CASE 
WHEN COALESCE(s2.SEPSIS_FLAG,
     '98176') = '98175'
AND COALESCE(bd.IS_LACTATE,
     0) = 1
AND COALESCE(bd.IS_BLOOD_CULTURE,
     0) = 1
AND COALESCE(bd.IS_CRYSTALLOID,
     0) = 1
AND COALESCE(bd.IS_VASOPRESSOR,
     0) = 1
AND COALESCE(bd.IS_ANTIBIOTIC,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS BUNDLE_SS_FLAG,
COALESCE(q16.BUNDLE_1H_FLAG,
     '98176') AS BUNDLE_1H_SS_FLAG,
COALESCE(q16.BUNDLE_3H_FLAG,
     '98176') AS BUNDLE_3H_SS_FLAG,
COALESCE(q16.BUNDLE_6H_FLAG,
     '98176') AS BUNDLE_6H_SS_FLAG,
COALESCE(o4.DEAD_FLAG,
     '98176') AS DEAD_FLAG,
CASE 
WHEN CAST(info.patient_type_dict_code AS VARCHAR) = '03' 
THEN '98175' 
ELSE '98176' 
END AS BRAIN_DEATH_FLAG,
b.FATALITY_RATE AS FATAL_INDEX,
COALESCE(e6.ANALGESIA_ASSESS_FLAG,
     '98176') AS ANALGESIA_ASSESS_FLAG,
COALESCE(e6.SEDATIVE_ASSESS_FLAG,
     '98176') AS SEDATIVE_ASSESS_FLAG,
COALESCE(a9.CONSC_ASSESS_FLAG,
     '98176') AS CONSC_ASSESS_FLAG,
COALESCE(o4.EN_IN48H_FLAG,
     '98176') AS ICU_EN_IN48H_FLAG,
COALESCE(m17.HM_FLAG,
     '98176') AS SP_INITIATED_HM_FLAG,
COALESCE(d10.VENT_FLAG,
     '98176') AS VENT_FLAG,
COALESCE(d10.VAP_FLAG,
     '98176') AS VAP_PT_FLAG,
COALESCE(o4.ANTIBACT_TREAT_FLAG,
     '98176') AS ANTIBACT_TREAT_FLAG,
CASE 
WHEN COALESCE(o4.ANTIBACT_TREAT_FLAG,
     '98176') = '98175'
AND COALESCE(ls12.SPECIMEN_AT,
     '2099-01-01'::timestamp) <= COALESCE(ab11.FIRST_ABX_AT,
     '1900-01-01'::timestamp)
THEN '98175' 
ELSE '98176' 
END AS PRE_ANTIBACT_SPECI_TEST_FLAG,
CASE 
WHEN COALESCE(e6.ARDS_EMR_FLAG,
     '98176') = '98175'
AND COALESCE(o4.ARDS_VENT_ORDER_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS MS_ARDS_PT_FLAG,
CASE 
WHEN COALESCE(e6.ARDS_EMR_FLAG,
     '98176') = '98175'
AND COALESCE(o4.PRONE_ORDER_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS ARDS_PRONE_FLAG,
CASE 
WHEN COALESCE(e6.ARDS_EMR_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS ARDS_PRONE_ACC_FLAG,
CASE 
WHEN COALESCE(a7.ABI_DX_FLAG,
     '98176') = '98175'
OR COALESCE(r8.ABI_RIS_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS ABI_FLAG,
CASE 
WHEN (COALESCE(a7.ABI_DX_FLAG,
     '98176') = '98175' 
OR COALESCE(r8.ABI_RIS_FLAG,
     '98176') = '98175')
AND COALESCE(a9.CONSC_ASSESS_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS ABI_ASSESS_FLAG,
CASE 
WHEN COALESCE(e6.ARDS_EMR_FLAG,
     '98176') = '98175'
AND COALESCE(o4.PRONE_ORDER_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS PPV_INITIATED_SBI_FLAG,
CASE 
WHEN COALESCE(o4.PRONE_ORDER_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS PPV_INITIATED_FLAG,
COALESCE(m17.RESTRAINT_FLAG,
     '98176') AS RESTRAINT_FLAG,
COALESCE(s18.PI_FLAG,
     '98176') AS PI_FLAG,
COALESCE(v14.DVT_PREV_FLAG,
     '98176') AS ICU_DVT_PT_FLAG,
COALESCE(d10.VESSEL_CATH_FLAG,
     '98176') AS VESSEL_CATH_FLAG,
COALESCE(c19.CATHETER_FLAG,
     '98176') AS CATHETER_FLAG,
CASE 
WHEN b.ICU_DISCHARGED_AT IS NULL 
THEN '1' 
ELSE '2' 
END AS CURRENT_STATUS,
coalesce(m.HOSP_SCOPE_SOID,
    '1') AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
b.ICU_ADMITTED_AT AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
b.ICU_ADMITTED_AT AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(info.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_icu_qctag_adm_01_base b
INNER JOIN tmp.tmp_icu_qctag_adm_main m
ON b.ICU_PATIENT_ID = m.ICU_PATIENT_ID
LEFT JOIN ods_wn_icu.icis_busi_icu_info info
ON info.icu_record_id = b.ICU_PATIENT_ID
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN tmp.tmp_icu_qctag_adm_02_sepsis s2
ON b.ICU_PATIENT_ID = s2.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_03_bundle bd
ON b.ICU_PATIENT_ID = bd.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_04_order o4
ON b.ICU_PATIENT_ID = o4.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_05_surgery sg
ON b.ENCOUNTER_ID_TEXT = sg.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_icu_qctag_adm_06_emr e6
ON b.ICU_PATIENT_ID = e6.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_07_abi a7
ON b.ICU_PATIENT_ID = a7.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_08_ris r8
ON b.ICU_PATIENT_ID = r8.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_09_assess a9
ON b.ICU_PATIENT_ID = a9.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_10_device d10
ON b.ICU_PATIENT_ID = d10.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_11_abx_first ab11
ON b.ICU_PATIENT_ID = ab11.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_12_lis ls12
ON b.ICU_PATIENT_ID = ls12.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_13_bed b13
ON b.ICU_PATIENT_ID = b13.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_14_vte v14
ON b.ICU_PATIENT_ID = v14.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_15_los l15
ON b.ICU_PATIENT_ID = l15.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_16_qc q16
ON b.ICU_PATIENT_ID = q16.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_17_moni m17
ON b.ICU_PATIENT_ID = m17.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_18_skin s18
ON b.ICU_PATIENT_ID = s18.ICU_PATIENT_ID
LEFT JOIN tmp.tmp_icu_qctag_adm_19_cath c19
ON b.ICU_PATIENT_ID = c19.ICU_PATIENT_ID
;
CREATE INDEX idx_tmp_icu_qctag_adm_99_key ON tmp.tmp_icu_qctag_adm_99_final(ICU_PATIENT_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.ICU_QCTAG_ADM t
USING tmp.tmp_icu_qctag_adm_99_final f
WHERE
t.ICU_PATIENT_ID = f.ICU_PATIENT_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.ICU_QCTAG_ADM
(
ICU_PATIENT_ID,
ICU_ADMITTED_AT,
ICU_DISCHARGED_AT,
ICU_LOS_HOURS,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADM_SRC_NO,
ADM_TYPE_NO,
IS_SURGERY_ADM_FLAG,
ET_SURGERY_FLAG,
APACHE_DIAG_SCORE,
GCS_SCORE,
SOFA_SCORE,
VALID_FLAG,
APACHE_II_SCORE,
APACHE_II_SCORE_GT15_FLAG,
ICU_UNPLAN_FLAG,
ICU_ENTRY_OUT48H_FLAG,
ICU_BACK_24H_OR_48H_FLAG,
SHOCK_PATIENT_FLAG,
SEPSIS_FLAG,
BUNDLE_SS_FLAG,
BUNDLE_1H_SS_FLAG,
BUNDLE_3H_SS_FLAG,
BUNDLE_6H_SS_FLAG,
DEAD_FLAG,
BRAIN_DEATH_FLAG,
FATAL_INDEX,
ANALGESIA_ASSESS_FLAG,
SEDATIVE_ASSESS_FLAG,
CONSC_ASSESS_FLAG,
ICU_EN_IN48H_FLAG,
SP_INITIATED_HM_FLAG,
VENT_FLAG,
VAP_PT_FLAG,
ANTIBACT_TREAT_FLAG,
PRE_ANTIBACT_SPECI_TEST_FLAG,
MS_ARDS_PT_FLAG,
ARDS_PRONE_FLAG,
ARDS_PRONE_ACC_FLAG,
ABI_FLAG,
ABI_ASSESS_FLAG,
PPV_INITIATED_SBI_FLAG,
PPV_INITIATED_FLAG,
RESTRAINT_FLAG,
PI_FLAG,
ICU_DVT_PT_FLAG,
VESSEL_CATH_FLAG,
CATHETER_FLAG,
CURRENT_STATUS,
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
f.ICU_PATIENT_ID AS ICU_PATIENT_ID,
     -- ICU病人入区登记ID
f.ICU_ADMITTED_AT AS ICU_ADMITTED_AT,
     -- 进入ICU日期时间
f.ICU_DISCHARGED_AT AS ICU_DISCHARGED_AT,
     -- 转出ICU日期时间
f.ICU_LOS_HOURS AS ICU_LOS_HOURS,
     -- ICU住院时长（小时）
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.DEPT_ID AS DEPT_ID,
     -- 科室代码
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADM_SRC_NO AS ADM_SRC_NO,
     -- 入区患者来源编码
f.ADM_TYPE_NO AS ADM_TYPE_NO,
     -- 入区方式
f.IS_SURGERY_ADM_FLAG AS IS_SURGERY_ADM_FLAG,
     -- 手术转入标志
f.ET_SURGERY_FLAG AS ET_SURGERY_FLAG,
     -- 急诊手术标志
f.APACHE_DIAG_SCORE AS APACHE_DIAG_SCORE,
     -- 入ICU主要疾病得分
f.GCS_SCORE AS GCS_SCORE,
     -- GCS评分
f.SOFA_SCORE AS SOFA_SCORE,
     -- SOFA评分
f.VALID_FLAG AS VALID_FLAG,
     -- 有效入区标志
f.APACHE_II_SCORE AS APACHE_II_SCORE,
     -- 首次APACHE II评分
f.APACHE_II_SCORE_GT15_FLAG AS APACHE_II_SCORE_GT15_FLAG,
     -- APACHE II 大于等于15分标志
f.ICU_UNPLAN_FLAG AS ICU_UNPLAN_FLAG,
     -- 非计划转入ICU标志
f.ICU_ENTRY_OUT48H_FLAG AS ICU_ENTRY_OUT48H_FLAG,
     -- 是否入住ICU超过48h
f.ICU_BACK_24H_OR_48H_FLAG AS ICU_BACK_24H_OR_48H_FLAG,
     -- 是否24或48小时重返
f.SHOCK_PATIENT_FLAG AS SHOCK_PATIENT_FLAG,
     -- 休克患者标志
f.SEPSIS_FLAG AS SEPSIS_FLAG,
     -- 感染性休克标志
f.BUNDLE_SS_FLAG AS BUNDLE_SS_FLAG,
     -- 感染性休克集束化治疗完成标志
f.BUNDLE_1H_SS_FLAG AS BUNDLE_1H_SS_FLAG,
     -- 感染性休克1小时集束化治疗完成标志
f.BUNDLE_3H_SS_FLAG AS BUNDLE_3H_SS_FLAG,
     -- 感染性休克3小时集束化治疗完成标志
f.BUNDLE_6H_SS_FLAG AS BUNDLE_6H_SS_FLAG,
     -- 感染性休克6小时集束化治疗完成标志
f.DEAD_FLAG AS DEAD_FLAG,
     -- 是否死亡
f.BRAIN_DEATH_FLAG AS BRAIN_DEATH_FLAG,
     -- 入院时脑死亡标志
f.FATAL_INDEX AS FATAL_INDEX,
     -- 死亡危险性
f.ANALGESIA_ASSESS_FLAG AS ANALGESIA_ASSESS_FLAG,
     -- 镇痛评估标志
f.SEDATIVE_ASSESS_FLAG AS SEDATIVE_ASSESS_FLAG,
     -- 镇静评估标志
f.CONSC_ASSESS_FLAG AS CONSC_ASSESS_FLAG,
     -- 意识评估标志
f.ICU_EN_IN48H_FLAG AS ICU_EN_IN48H_FLAG,
     -- 48小时内启动肠内营养
f.SP_INITIATED_HM_FLAG AS SP_INITIATED_HM_FLAG,
     -- 血流动力学指标监测标志
f.VENT_FLAG AS VENT_FLAG,
     -- 使用呼吸机标志
f.VAP_PT_FLAG AS VAP_PT_FLAG,
     -- 呼吸机相关性肺炎的预防
f.ANTIBACT_TREAT_FLAG AS ANTIBACT_TREAT_FLAG,
     -- 使用抗菌药物治疗标志
f.PRE_ANTIBACT_SPECI_TEST_FLAG AS PRE_ANTIBACT_SPECI_TEST_FLAG,
     -- 使用抗菌药物前病原学检验标本送检标志
f.MS_ARDS_PT_FLAG AS MS_ARDS_PT_FLAG,
     -- 中重度ARDS患者标志
f.ARDS_PRONE_FLAG AS ARDS_PRONE_FLAG,
     -- 中重度ARDS患者中实施俯卧位通气治疗
f.ARDS_PRONE_ACC_FLAG AS ARDS_PRONE_ACC_FLAG,
     -- 应实施俯卧位通气治疗的中重度ARDS患者
f.ABI_FLAG AS ABI_FLAG,
     -- 急性脑损伤患者
f.ABI_ASSESS_FLAG AS ABI_ASSESS_FLAG,
     -- 急性脑损伤患者ICU内完成意识评估
f.PPV_INITIATED_SBI_FLAG AS PPV_INITIATED_SBI_FLAG,
     -- 应该实施俯卧位通气治疗的患者标志
f.PPV_INITIATED_FLAG AS PPV_INITIATED_FLAG,
     -- 实施俯卧位通气治疗的患者标志
f.RESTRAINT_FLAG AS RESTRAINT_FLAG,
     -- 对患者采取约束措施标志
f.PI_FLAG AS PI_FLAG,
     -- 是否压疮标志
f.ICU_DVT_PT_FLAG AS ICU_DVT_PT_FLAG,
     -- ICU深静脉血栓预防标志
f.VESSEL_CATH_FLAG AS VESSEL_CATH_FLAG,
     -- 血管导管使用标志
f.CATHETER_FLAG AS CATHETER_FLAG,
     -- 导尿管置管标识
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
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
     -- 是否同步
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建日期时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改日期时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建日期时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建日期时间
FROM tmp.tmp_icu_qctag_adm_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_99_final;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_14_vte;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_13_prev;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_13_bed;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_12_lis;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_11_abx_first;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_10_device;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_09_assess;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_08_ris;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_07_abi;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_06_emr;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_05_surgery;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_04_order;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_03_bundle;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_02_sepsis;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_01_base;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_main;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_00_icu;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_adm_00_enc;
```

