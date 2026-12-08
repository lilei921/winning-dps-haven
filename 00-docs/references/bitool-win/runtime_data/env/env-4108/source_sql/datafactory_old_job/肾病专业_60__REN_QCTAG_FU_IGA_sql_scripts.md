# 作业: 肾病专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500775210128500739 - REN_QCTAG_FU_IGA_60)

目标表：PUBLIC.REN_QCTAG_FU_IGA


```sql
-- group: QC-肾病专业
-- target: public.REN_QCTAG_FU_IGA（肾病专业_IgA肾病随访记录）
-- pk: FOLLOWUP_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID
-- source: ods_win60.inpatient_encounter / inp_cli_order / inp_cli_order_item / inp_patient_enc_diagnosis
--         ods_sf.p_visit_plan_patient / p_visit_record / p_specialized_plan
--         ods_wn_lis.lis_list / lis_result
--         public.value_set / public.basedata_organization（字典与组织映射）
-- generated: 2026-11-13
-- based-on: 01 质量指标核查协作_肾病专业ODS_SQL补全.xlsx [肾病专业] ODS_SQL
-- increment: <源表>.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
-- note: Greenplum 6 不支持 ON CONFLICT，使用 DELETE + INSERT 保持目标表幂等
-- note: 标签值域 98175=是，98176=否
-- gap: ODS 随访系统无血压字段，IGA_BP_CTRL_FLAG 固定 98176（不达标）并在报告中登记缺口
-- ============================================================
-- 00 增量驱动：随访键 + 就诊
--    FOLLOWUP_ID = COALESCE(p_visit_record.record_code,
     p_visit_plan_patient.plan_patient_code)
--    随访计划患者 pp.biz_patid = inpatient_encounter.biz_role_id
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_main;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_main
(
source_followup_id varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
source_plan_code varchar(64),
source_plan_patient_code varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_main
(
source_followup_id,
source_encounter_id,
source_hospital_soid,
source_plan_code,
source_plan_patient_code
)
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx60_ren_fu_iga_main_key ON tmp.tmp_ren_qctag_fu_iga_main(source_followup_id,
     source_hospital_soid);
-- ============================================================
-- 01 随访主档：随访键去重（同一随访键只保留一个就诊，优先 business_id 命中的就诊）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_01_base;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_01_base
(
source_followup_id varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
source_plan_patient_code varchar(64),
FOLLOWUP_ID varchar(64),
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
FOLLOWUP_AT timestamp,
FU_MANAGEMENT_START_AT timestamp,
FU_MANAGEMENT_END_AT timestamp,
FU_MANAGEMENT_EXIT_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64),
row_rank integer
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_01_base
(
source_followup_id,
source_encounter_id,
source_hospital_soid,
source_plan_patient_code,
FOLLOWUP_ID,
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
FOLLOWUP_AT,
FU_MANAGEMENT_START_AT,
FU_MANAGEMENT_END_AT,
FU_MANAGEMENT_EXIT_FLAG,
CURRENT_STATUS,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
SOURCE_TABLE_CREATED_AT,
row_rank
)
SELECT
src.source_followup_id,
src.source_encounter_id,
src.source_hospital_soid,
src.source_plan_patient_code,
src.source_followup_id AS FOLLOWUP_ID,
CAST(ie.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR(64)) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR(64)) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR(64)) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
CAST(ie.current_dept_id AS VARCHAR(64)) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_NO,
COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
COALESCE(CAST(pp.visit_base_date AS TIMESTAMP),
     pp.create_time) AS FU_MANAGEMENT_START_AT,
pp.close_time AS FU_MANAGEMENT_END_AT,
CASE 
WHEN COALESCE(pp.is_stop,
     0) = 1 
OR pp.close_time IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS FU_MANAGEMENT_EXIT_FLAG,
CAST(ie.inpatient_status AS VARCHAR(64)) AS CURRENT_STATUS,
CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR(64)) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
COALESCE(ie.is_del,
     0) AS IS_DEL,
ie.created_at AS CREATED_AT,
TO_CHAR(ie.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS row_rank
FROM tmp.tmp_ren_qctag_fu_iga_main src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR(64)) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR(64)) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR(64)) = gender_vs.value_id
;
CREATE INDEX idx60_ren_fu_iga_01_key ON tmp.tmp_ren_qctag_fu_iga_01_base(source_followup_id,
     source_hospital_soid);
-- ============================================================
-- 02 IgA 主诊断标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_02_dx;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_02_dx
(
source_encounter_id numeric,
source_hospital_soid numeric,
IGA_MAIN_DX_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_02_dx
(
source_encounter_id,
source_hospital_soid,
IGA_MAIN_DX_FLAG
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_fu_iga_02_key ON tmp.tmp_ren_qctag_fu_iga_02_dx(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 03 肾活检时间（作为治疗起点兜底）与随访完成标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_03_biopsy;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_03_biopsy
(
source_encounter_id numeric,
source_hospital_soid numeric,
REN_BIOPSY_AT timestamp
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_03_biopsy
(
source_encounter_id,
source_hospital_soid,
REN_BIOPSY_AT
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
MIN(o.start_at) AS REN_BIOPSY_AT
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_fu_iga_03_key ON tmp.tmp_ren_qctag_fu_iga_03_biopsy(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_03_visit;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_03_visit
(
source_followup_id varchar(64),
source_encounter_id numeric,
IGA_FU_DONE_FLAG varchar(8),
FOLLOWUP_AT timestamp
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_03_visit
(
source_followup_id,
source_encounter_id,
IGA_FU_DONE_FLAG,
FOLLOWUP_AT
)
SELECT
b.source_followup_id,
b.source_encounter_id,
CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
;
CREATE INDEX idx60_ren_fu_iga_03_visit_key ON tmp.tmp_ren_qctag_fu_iga_03_visit(source_followup_id,
     source_encounter_id);
-- ============================================================
-- 04 治疗起点：免疫抑制剂 / RAS 阻断剂最早开始时间
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_04_drug;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_04_drug
(
source_encounter_id numeric,
source_hospital_soid numeric,
THPY_STRT_AT timestamp
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_04_drug
(
source_encounter_id,
source_hospital_soid,
THPY_STRT_AT
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
MIN(o.start_at) AS THPY_STRT_AT
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND (
COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
)
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_fu_iga_04_key ON tmp.tmp_ren_qctag_fu_iga_04_drug(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 05 检验：基线肌酐、随访肌酐、随访24小时尿蛋白
--    窗口：治疗开始（无则肾活检时间）+5~+7 个月
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_05_lab_source;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_05_lab_source
(
source_encounter_id numeric,
source_hospital_soid numeric,
report_at timestamp,
item_code varchar(64),
item_name varchar(256),
result_value numeric
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_05_lab_source
(
source_encounter_id,
source_hospital_soid,
report_at,
item_code,
item_name,
result_value
)
SELECT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
COALESCE(l.report_at,
     l.PUBLISH_AT,
     lr.created_at) AS report_at,
CAST(lr.labtest_index_code AS VARCHAR(64)) AS item_code,
CAST(lr.labtest_index_name AS VARCHAR(256)) AS item_name,
cast(
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END AS numeric(9,
    2)) AS result_value
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
;
CREATE INDEX idx60_ren_fu_iga_05_lab_source_key ON tmp.tmp_ren_qctag_fu_iga_05_lab_source(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_05_lab;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_05_lab
(
source_followup_id varchar(64),
source_encounter_id numeric,
BSL_CREA_UMOL numeric(9,
    2),
FU_CREA_UMOL numeric(9,
    2),
FU_24H_URP_G numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_05_lab
(
source_followup_id,
source_encounter_id,
BSL_CREA_UMOL,
FU_CREA_UMOL,
FU_24H_URP_G
)
SELECT
b.source_followup_id,
b.source_encounter_id,
MAX(
CASE
WHEN (l.item_code = '03081004' 
OR l.item_name ~ '肌酐')
AND l.report_at <= COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT)
THEN l.result_value 
END) AS BSL_CREA_UMOL,
MAX(
CASE
WHEN (l.item_code = '03081004' 
OR l.item_name ~ '肌酐')
AND l.report_at BETWEEN COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '5 month'
AND COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '7 month'
THEN l.result_value 
END) AS FU_CREA_UMOL,
MAX(
CASE
WHEN l.item_code = '03011062'
AND l.report_at BETWEEN COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '5 month'
AND COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '7 month'
THEN l.result_value 
END) AS FU_24H_URP_G
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_03_biopsy bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_04_drug d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_05_lab_source l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
WHERE
b.row_rank = 1
GROUP BY
b.source_followup_id,
b.source_encounter_id
;
CREATE INDEX idx60_ren_fu_iga_05_lab_key ON tmp.tmp_ren_qctag_fu_iga_05_lab(source_followup_id,
     source_encounter_id);
-- ============================================================
-- 99 汇总入最终结构
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_99_final;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_99_final
(
FOLLOWUP_ID varchar(64),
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
IGA_MAIN_DX_FLAG varchar(8),
FOLLOWUP_AT timestamp,
THPY_STRT_AT timestamp,
SBP numeric(3),
DBP numeric(3),
BSL_CREA_UMOL numeric(9,
    2),
FU_CREA_UMOL numeric(9,
    2),
FU_24H_URP_G numeric(9,
    2),
IGA_FU_DONE_FLAG varchar(8),
IGA_BP_CTRL_FLAG varchar(8),
IGA_REN_WORSEN_FLAG varchar(8),
IGA_PROT_LT1G_FLAG varchar(8),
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
FU_MANAGEMENT_START_AT timestamp,
FU_MANAGEMENT_END_AT timestamp,
FU_MANAGEMENT_EXIT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_99_final
(
FOLLOWUP_ID,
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
IGA_MAIN_DX_FLAG,
FOLLOWUP_AT,
THPY_STRT_AT,
SBP,
DBP,
BSL_CREA_UMOL,
FU_CREA_UMOL,
FU_24H_URP_G,
IGA_FU_DONE_FLAG,
IGA_BP_CTRL_FLAG,
IGA_REN_WORSEN_FLAG,
IGA_PROT_LT1G_FLAG,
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
FU_MANAGEMENT_START_AT,
FU_MANAGEMENT_END_AT,
FU_MANAGEMENT_EXIT_FLAG
)
SELECT
b.FOLLOWUP_ID,
b.ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME,
b.PERSON_ID,
b.FULL_NAME,
b.BIRTH_DATE,
b.GENDER_CODE,
b.GENDER_NO,
b.GENDER_NAME,
b.DEPT_ID,
b.DEPT_NO,
b.DEPT_NAME,
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) AS THPY_STRT_AT,
CAST(NULL AS numeric(3)) AS SBP,
CAST(NULL AS numeric(3)) AS DBP,
lab.BSL_CREA_UMOL,
lab.FU_CREA_UMOL,
lab.FU_24H_URP_G,
COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
'98176' AS IGA_BP_CTRL_FLAG,
CASE 
WHEN lab.FU_CREA_UMOL IS NOT NULL
AND lab.BSL_CREA_UMOL IS NOT NULL
AND lab.FU_CREA_UMOL >= 2 * lab.BSL_CREA_UMOL
THEN '98175' 
ELSE '98176' 
END AS IGA_REN_WORSEN_FLAG,
CASE 
WHEN lab.FU_24H_URP_G IS NOT NULL
AND lab.FU_24H_URP_G < 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PROT_LT1G_FLAG,
b.CURRENT_STATUS,
b.HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID,
b.HOSPITAL_SOID,
b.SYS_SOID,
b.IS_DEL,
b.CREATED_AT,
CLOCK_TIMESTAMP() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
b.FU_MANAGEMENT_START_AT,
b.FU_MANAGEMENT_END_AT,
b.FU_MANAGEMENT_EXIT_FLAG
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_02_dx dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_03_biopsy bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_03_visit v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_04_drug d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_05_lab lab
ON b.source_followup_id = lab.source_followup_id
AND b.source_encounter_id = lab.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
;
-- ============================================================
-- 落目标表：先删后插（按主键幂等）
-- ============================================================
DELETE 
FROM public.REN_QCTAG_FU_IGA t
USING tmp.tmp_ren_qctag_fu_iga_99_final f
WHERE
t.FOLLOWUP_ID = f.FOLLOWUP_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.REN_QCTAG_FU_IGA
(
FOLLOWUP_ID,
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
IGA_MAIN_DX_FLAG,
FOLLOWUP_AT,
THPY_STRT_AT,
SBP,
DBP,
BSL_CREA_UMOL,
FU_CREA_UMOL,
FU_24H_URP_G,
IGA_FU_DONE_FLAG,
IGA_BP_CTRL_FLAG,
IGA_REN_WORSEN_FLAG,
IGA_PROT_LT1G_FLAG,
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
-- ,
    FU_MANAGEMENT_START_AT,
    FU_MANAGEMENT_END_AT,
    FU_MANAGEMENT_EXIT_FLAG
)
SELECT
f.FOLLOWUP_ID,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.DEPT_ID,
f.DEPT_NO,
f.DEPT_NAME,
f.IGA_MAIN_DX_FLAG,
f.FOLLOWUP_AT,
f.THPY_STRT_AT,
f.SBP,
f.DBP,
f.BSL_CREA_UMOL,
f.FU_CREA_UMOL,
f.FU_24H_URP_G,
f.IGA_FU_DONE_FLAG,
f.IGA_BP_CTRL_FLAG,
f.IGA_REN_WORSEN_FLAG,
f.IGA_PROT_LT1G_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
f.SYS_DATA_SOURCE,
f.IS_SYNC,
f.LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT,
    f.LOCAL_TABLE_CREATED_AT
-- ,
    f.FU_MANAGEMENT_START_AT,
-- f.FU_MANAGEMENT_END_AT,
-- f.FU_MANAGEMENT_EXIT_FLAG
FROM tmp.tmp_ren_qctag_fu_iga_99_final f
;
```

