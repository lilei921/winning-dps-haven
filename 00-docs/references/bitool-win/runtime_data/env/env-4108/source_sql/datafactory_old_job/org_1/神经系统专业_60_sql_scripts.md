# 作业: 神经系统专业_60 - SQL脚本

共 5 个子作业

## 子作业 1 (job501349159493167107 - NEU_QCTAG_INP_CAG_60)

目标表：PUBLIC.NEU_QCTAG_INP_CAG


```sql
-- ============================================================
-- NEU_QCTAG_INP_CAG 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_CAG
-- 源库: HDW source schema（使用 ods_win60）
-- 目标库: public
-- 规则: 按指定 Excel 的 ODS_SQL 对齐造影相关标签；ODS 变更按 lake_modified_at 增量捕获；flag 值域 98175=是、98176=否。
-- DSA_SCOMPL_FLAG 口径：脑血管造影术后发生严重并发症，取病案首页新发其他诊断（入院病情=无 64642）与术后病程、出院记录文本双源命中
--   严重并发症关键词集合：脑梗死、脑出血、蛛网膜下腔出血、颅内出血、颅内血肿、脑栓塞、脑血管痉挛、脑水肿、脑疝、
--   假性动脉瘤、动静脉瘘、腹膜后血肿、穿刺部位血肿、对比剂肾病、造影剂脑病、急性肾损伤、过敏性休克、心肌梗死、心搏骤停、肺栓塞、深静脉血栓
-- ============================================================
-- ============================================================
-- ODS→HDW 替换（2026-12）：
--   ods_win60.medtech_report           → public.medtech_ris_report        （检查报告，HDW 口径表）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、release_at→public_at、
--            lake_modified_at→local_table_created_at::timestamp；报告-结果关联补 sys_soid。
--   报告状态过滤（长码）：只统计已发布（medtech_rpt_status = '436610'）；不再使用短码状态条件。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_main;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_main
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
source_person_id NUMERIC(19,
     0),
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_main
(
source_encounter_id,
source_hospital_soid,
source_person_id,
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
u.source_encounter_id,
u.source_hospital_soid,
u.source_person_id,
u.ENCOUNTER_ID,
u.HOSPITAL_SOID,
u.HOSP_SCOPE_SOID,
u.SYS_SOID
FROM (
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
h.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.mahp_dmts_icd_operation ss
ON h.mahp_dmts_id = ss.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ss.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_encounter ie
ON h.encounter_id = ie.encounter_id
AND h.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_record ir
ON h.encounter_id = ir.encounter_id
AND h.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inp_cli_order_item oi
ON h.encounter_id = oi.encounter_id
AND h.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inp_cli_order yz
ON h.encounter_id = yz.encounter_id
AND h.hospital_soid = yz.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
yz.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report rpt
ON CAST(h.encounter_id AS VARCHAR) = rpt.encounter_id
AND rpt.hospital_soid = CAST(org.id AS VARCHAR)
WHERE
rpt.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report rpt
ON CAST(h.encounter_id AS VARCHAR) = rpt.encounter_id
AND rpt.hospital_soid = CAST(org.id AS VARCHAR)
INNER JOIN public.medtech_ris_report_result rr
ON rpt.medtech_rpt_id = rr.medtech_rpt_id
AND rpt.hospital_soid = rr.hospital_soid
WHERE
rr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_bill_detail bill
ON h.encounter_id = bill.encounter_id
AND h.hospital_soid = bill.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_emr_set emr_set
ON h.encounter_id = emr_set.encounter_id
AND h.hospital_soid = emr_set.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
emr_set.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
h.encounter_id AS source_encounter_id,
h.hospital_soid AS source_hospital_soid,
h.person_id AS source_person_id,
CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_emr_content emr_content
ON h.encounter_id = emr_content.encounter_id
AND h.hospital_soid = emr_content.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(h.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
emr_content.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) u;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_main_key
ON tmp.tmp_neu_qctag_inp_cag_main
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_01_base;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_01_base
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
DISCHARGE_TYPE_CODE varchar(64),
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
INSERT INTO tmp.tmp_neu_qctag_inp_cag_01_base
(
source_encounter_id,
source_hospital_soid,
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
DISCHARGE_TYPE_CODE,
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
m.source_encounter_id,
m.source_hospital_soid,
m.ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(h.person_id,
     ir.person_id,
     ie.person_id,
     m.source_person_id) AS VARCHAR) AS PERSON_ID,
CAST(COALESCE(h.full_name,
     ir.full_name,
     ie.full_name,
     m.ENCOUNTER_ID) AS VARCHAR) AS FULL_NAME,
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
COALESCE(h.modified_at,
     h.created_at,
     h.discharged_date,
     h.admitted_date,
     h.lake_modified_at) AS RECORD_AT,
CAST(h.discharged_dept_id AS VARCHAR) AS DEPT_ID,
CAST(h.discharged_dept_no AS VARCHAR) AS DEPT_NO,
CAST(h.discharged_dept_name AS VARCHAR) AS DEPT_NAME,
h.admitted_date AS ADMIT_AT,
h.discharged_date AS DISCHARGE_AT,
CAST(h.discharge_type_code AS VARCHAR) AS DISCHARGE_TYPE_CODE,
CAST(h.patient_inpat_status AS VARCHAR) AS CURRENT_STATUS,
CAST(h.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(h.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID,
m.HOSPITAL_SOID,
m.SYS_SOID,
CAST(COALESCE(h.is_del,
     0) AS smallint) AS IS_DEL,
COALESCE(h.created_at,
     clock_timestamp()) AS CREATED_AT,
COALESCE(h.modified_at,
     clock_timestamp()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(h.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
ON m.source_encounter_id = h.encounter_id
AND m.source_hospital_soid = h.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
AND m.source_hospital_soid = ir.hospital_soid
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
COALESCE(h.is_del,
     0) = 0
AND h.mahp_status = 958566
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_01_base_key
ON tmp.tmp_neu_qctag_inp_cag_01_base
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_02_surg;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_02_surg
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
SURG_START_AT timestamp,
SURG_END_AT timestamp,
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURG_TYPE_CODE varchar(64),
SURG_TYPE_NO varchar(64),
SURG_TYPE_NAME varchar(128),
PUNCTURE_SITE varchar(128),
has_dsa integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_02_surg
(
source_encounter_id,
source_hospital_soid,
SURG_START_AT,
SURG_END_AT,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURG_TYPE_CODE,
SURG_TYPE_NO,
SURG_TYPE_NAME,
PUNCTURE_SITE,
has_dsa
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MIN(ss.operation_start_at) AS SURG_START_AT,
MIN(ss.operation_end_at) AS SURG_END_AT,
(ARRAY_AGG(CAST(ss.operation_code AS VARCHAR) 
ORDER BY ss.operation_start_at NULLS LAST,
     ss.seq_no))[1] AS SURG_OPRT_CODE,
(ARRAY_AGG(ss.operation_no 
ORDER BY ss.operation_start_at NULLS LAST,
     ss.seq_no))[1] AS SURG_OPRT_NO,
(ARRAY_AGG(ss.operation_name 
ORDER BY ss.operation_start_at NULLS LAST,
     ss.seq_no))[1] AS SURG_OPRT_NAME,
(ARRAY_AGG(CAST(ss.operation_grade_code AS VARCHAR) 
ORDER BY ss.operation_start_at NULLS LAST,
     ss.seq_no))[1] AS SURG_TYPE_CODE,
(ARRAY_AGG(ss.operation_grade_no 
ORDER BY ss.operation_start_at NULLS LAST,
     ss.seq_no))[1] AS SURG_TYPE_NO,
(ARRAY_AGG(ss.operation_grade_name 
ORDER BY ss.operation_start_at NULLS LAST,
     ss.seq_no))[1] AS SURG_TYPE_NAME,
MAX(SUBSTRING(COALESCE(ss.operation_name,
     ss.doctor_operation_desc,
     '') 
FROM '(桡动脉|股动脉|肱动脉|颈动脉)')) AS PUNCTURE_SITE,
1 AS has_dsa
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
ON m.source_encounter_id = h.encounter_id
AND m.source_hospital_soid = h.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation ss
ON h.mahp_dmts_id = ss.mahp_dmts_id
WHERE
COALESCE(h.is_del,
     0) = 0
AND h.mahp_status = 958566
AND COALESCE(ss.is_del,
     0) = 0
AND ss.operation_no LIKE '88.41%'
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_02_surg_key
ON tmp.tmp_neu_qctag_inp_cag_02_surg
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_03_preimg;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_03_preimg
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
has_preimg integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_03_preimg
(
source_encounter_id,
source_hospital_soid,
has_preimg
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN EXISTS
(
SELECT 1
FROM ods_win60.inp_cli_order_item yzx
INNER JOIN ods_win60.inp_cli_order yz
ON yz.cli_order_id = yzx.cli_order_id
AND yz.hospital_soid = yzx.hospital_soid
INNER JOIN public.medtech_ris_report rpt
ON rpt.cli_order_requisition_no = yz.cli_order_requisition_no
AND rpt.encounter_id = m.ENCOUNTER_ID
AND rpt.hospital_soid = m.HOSP_SCOPE_SOID
WHERE
yzx.encounter_id = m.source_encounter_id
AND yzx.hospital_soid = m.source_hospital_soid
AND yzx.is_del = 0
AND yzx.order_item_content ~ '(颈.*(血管|动脉).*(超声|彩超|多普勒)|(颈|头|颅|脑).*(CTA|CTV|CT.*血管)|(颈|头|颅|脑).*(MRA|MRV|CE.*MRA|磁共振.*血管|核磁.*血管)|TCD|经颅多普勒|脑血流图)'
AND yz.is_del = 0
AND COALESCE(yz.cli_order_status,
     0) <> 98440
AND rpt.medtech_rpt_status = '436610'
AND rpt.is_del = 0
AND rpt.public_at <= ss.operation_start_at
)
THEN 1
ELSE 0
END
) AS has_preimg
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
ON m.source_encounter_id = h.encounter_id
AND m.source_hospital_soid = h.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation ss
ON h.mahp_dmts_id = ss.mahp_dmts_id
WHERE
ss.operation_no LIKE '88.41%'
AND COALESCE(h.is_del,
     0) = 0
AND h.mahp_status = 958566
AND COALESCE(ss.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_03_preimg_key
ON tmp.tmp_neu_qctag_inp_cag_03_preimg
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_04_contrast;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_04_contrast
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
has_niocm integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_04_contrast
(
source_encounter_id,
source_hospital_soid,
has_niocm
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN COALESCE(bill.billing_resource_name,
     '') ~ '(碘普罗胺|碘海醇|碘帕醇|碘佛醇|碘比醇|碘美普尔|碘克沙醇)'
THEN 1
ELSE 0
END
) AS has_niocm
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
ON m.source_encounter_id = bill.encounter_id
AND m.source_hospital_soid = bill.hospital_soid
WHERE
COALESCE(bill.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_04_contrast_key
ON tmp.tmp_neu_qctag_inp_cag_04_contrast
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_05_report;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_05_report
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
ANGIO_PHASE_DESC varchar(512),
has_phase integer,
has_positive integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_05_report
(
source_encounter_id,
source_hospital_soid,
ANGIO_PHASE_DESC,
has_phase,
has_positive
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
CAST(LEFT(MAX(rr.exam_findings),
     512) AS VARCHAR(512)) AS ANGIO_PHASE_DESC,
MAX(
CASE
WHEN COALESCE(rr.exam_findings,
     '') ~ '动脉期、毛细血管期、静脉期(及|、)静脉窦期(依次|均)显影'
THEN 1
ELSE 0
END
) AS has_phase,
MAX(
CASE
WHEN COALESCE(rr.exam_findings,
     '') ~ '(动脉瘤|狭窄|闭塞|畸形|瘘|烟雾|痉挛|扩张|突起|增粗|迂曲|毛糙|串珠样|异常血管|血管团|血管网|血栓|栓塞|提前显影|早显|显影中断|未显影|显影减少|异常染色|肿瘤染色|充盈缺损|外溢|侧支循环|盗血)'
THEN 1
ELSE 0
END
) AS has_positive
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN public.medtech_ris_report rpt
ON m.ENCOUNTER_ID = rpt.encounter_id
AND rpt.hospital_soid = m.HOSP_SCOPE_SOID
INNER JOIN public.medtech_ris_report_result rr
ON rpt.medtech_rpt_id = rr.medtech_rpt_id
AND rpt.hospital_soid = rr.hospital_soid
WHERE
rpt.medtech_rpt_status = '436610'
AND rpt.is_del = 0
AND rr.is_del = 0
AND EXISTS
(
SELECT 1
FROM ods_win60.inp_cli_order_item yzx
INNER JOIN ods_win60.inp_cli_order yz
ON yz.cli_order_id = yzx.cli_order_id
AND yz.hospital_soid = yzx.hospital_soid
WHERE
yz.cli_order_requisition_no = rpt.cli_order_requisition_no
AND yzx.encounter_id = m.source_encounter_id
AND yzx.hospital_soid = m.source_hospital_soid
AND yzx.is_del = 0
AND yzx.order_item_content ~ '(血管|静脉|动脉)'
AND yzx.order_item_content ~ '(血管成像|血管造影|CTA|MRA|DSA)'
AND yz.is_del = 0
AND COALESCE(yz.cli_order_status,
     0) <> 98440
)
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_05_report_key
ON tmp.tmp_neu_qctag_inp_cag_05_report
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_06_pcompl;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_06_pcompl
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
has_pcompl integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_06_pcompl
(
source_encounter_id,
source_hospital_soid,
has_pcompl
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN COALESCE(emr_content.inp_emr_content_plain_text,
     '') ~ '(穿刺部位血肿|假性动脉瘤|穿刺动脉的夹层|痉挛|狭窄或闭塞|动静脉瘘|腹膜后血肿|血管迷走神经反射)'
THEN 1
ELSE 0
END
) AS has_pcompl
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.inpatient_emr_set emr_set
ON m.source_encounter_id = emr_set.encounter_id
AND m.source_hospital_soid = emr_set.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content emr_content
ON emr_set.inp_emr_set_id = emr_content.inp_emr_set_id
AND emr_set.hospital_soid = emr_content.hospital_soid
WHERE
emr_set.inp_emr_set_title ~ '(术后.*病程|出院记录)'
AND COALESCE(emr_set.is_del,
     0) = 0
AND COALESCE(emr_content.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_06_pcompl_key
ON tmp.tmp_neu_qctag_inp_cag_06_pcompl
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_07_scompl_dx;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_07_scompl_dx
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
has_scompl_dx integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_07_scompl_dx
(
source_encounter_id,
source_hospital_soid,
has_scompl_dx
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN COALESCE(idg.admission_condition_code,
     0) = 64642
AND (
COALESCE(idg.diagnosis_name,
     '') ~ '(脑梗死|脑出血|蛛网膜下腔出血|颅内出血|颅内血肿|硬膜下血肿|硬膜外血肿|脑栓塞|脑血管痉挛|脑水肿|脑疝|假性动脉瘤|动静脉瘘|腹膜后血肿|穿刺部位血肿|对比剂肾病|造影剂脑病|急性肾损伤|过敏性休克|心肌梗死|心搏骤停|肺栓塞|深静脉血栓)'
OR COALESCE(idg.diagnosis_no,
     '') ~ '^(I63|I61|I60|I62|I21|I26|I80|G93|G91|N17|S06)'
)
THEN 1
ELSE 0
END
) AS has_scompl_dx
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
ON m.source_encounter_id = h.encounter_id
AND m.source_hospital_soid = h.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
ON h.mahp_dmts_id = idg.mahp_dmts_id
AND h.hospital_soid = idg.hospital_soid
WHERE
COALESCE(h.is_del,
     0) = 0
AND h.mahp_status = 958566
AND COALESCE(idg.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_07_scompl_dx_key
ON tmp.tmp_neu_qctag_inp_cag_07_scompl_dx
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_08_scompl_emr;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_08_scompl_emr
(
source_encounter_id NUMERIC(19,
     0),
source_hospital_soid NUMERIC(19,
     0),
has_scompl_emr integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cag_08_scompl_emr
(
source_encounter_id,
source_hospital_soid,
has_scompl_emr
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN COALESCE(emr_content.inp_emr_content_plain_text,
     '') ~ '(脑梗死|脑出血|蛛网膜下腔出血|颅内出血|颅内血肿|硬膜下血肿|硬膜外血肿|脑栓塞|脑血管痉挛|脑水肿|脑疝|假性动脉瘤|动静脉瘘|腹膜后血肿|穿刺部位血肿|对比剂肾病|造影剂脑病|急性肾损伤|过敏性休克|心肌梗死|心搏骤停|肺栓塞|深静脉血栓)'
AND (
COALESCE(emr_content.inp_emr_content_plain_text,
     '') ~ '(术后|造影后|DSA后|介入后|操作后)'
OR COALESCE(emr_content.inp_emr_content_plain_text,
     '') ~ '并发症'
)
AND COALESCE(emr_content.inp_emr_content_plain_text,
     '') !~ '(否认|未出现|未发生|无|待排|可能)([^。；]{0,
    20})(脑梗死|脑出血|颅内出血|脑栓塞|心肌梗死|肺栓塞|深静脉血栓)'
THEN 1
ELSE 0
END
) AS has_scompl_emr
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.inpatient_emr_set emr_set
ON m.source_encounter_id = emr_set.encounter_id
AND m.source_hospital_soid = emr_set.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content emr_content
ON emr_set.inp_emr_set_id = emr_content.inp_emr_set_id
AND emr_set.hospital_soid = emr_content.hospital_soid
WHERE
emr_set.inp_emr_set_title ~ '(术后.*病程|出院记录)'
AND COALESCE(emr_set.is_del,
     0) = 0
AND COALESCE(emr_content.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_cag_08_scompl_emr_key
ON tmp.tmp_neu_qctag_inp_cag_08_scompl_emr
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_99_final;
CREATE TABLE tmp.tmp_neu_qctag_inp_cag_99_final
(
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
SURG_START_AT timestamp,
SURG_END_AT timestamp,
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURG_TYPE_CODE varchar(64),
SURG_TYPE_NO varchar(64),
SURG_TYPE_NAME varchar(128),
DSA_FLAG varchar(8),
DSA_PREIMG_FLAG varchar(8),
CONTRAST_AGENT_TYPE_NO varchar(64),
CONTRAST_AGENT_TYPE_NAME varchar(128),
PUNCTURE_SITE varchar(128),
ANGIO_PHASE_DESC varchar(512),
DSA_NIOCM_FLAG varchar(8),
DSA_PHASE_FLAG varchar(8),
DSA_POS_FLAG varchar(8),
DSA_SCOMPL_FLAG varchar(8),
DSA_PCOMPL_FLAG varchar(8),
DSA_DTH_FLAG varchar(8),
DEATH_AT timestamp,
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
INSERT INTO tmp.tmp_neu_qctag_inp_cag_99_final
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
SURG_START_AT,
SURG_END_AT,
SURG_OPRT_CODE,
SURG_OPRT_NO,
SURG_OPRT_NAME,
SURG_TYPE_CODE,
SURG_TYPE_NO,
SURG_TYPE_NAME,
DSA_FLAG,
DSA_PREIMG_FLAG,
CONTRAST_AGENT_TYPE_NO,
CONTRAST_AGENT_TYPE_NAME,
PUNCTURE_SITE,
ANGIO_PHASE_DESC,
DSA_NIOCM_FLAG,
DSA_PHASE_FLAG,
DSA_POS_FLAG,
DSA_SCOMPL_FLAG,
DSA_PCOMPL_FLAG,
DSA_DTH_FLAG,
DEATH_AT,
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
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.ADMIT_AT AS ADMIT_AT,
b.DISCHARGE_AT AS DISCHARGE_AT,
surg.SURG_START_AT AS SURG_START_AT,
surg.SURG_END_AT AS SURG_END_AT,
surg.SURG_OPRT_CODE AS SURG_OPRT_CODE,
surg.SURG_OPRT_NO AS SURG_OPRT_NO,
surg.SURG_OPRT_NAME AS SURG_OPRT_NAME,
surg.SURG_TYPE_CODE AS SURG_TYPE_CODE,
surg.SURG_TYPE_NO AS SURG_TYPE_NO,
surg.SURG_TYPE_NAME AS SURG_TYPE_NAME,
CASE 
WHEN COALESCE(surg.has_dsa,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS DSA_FLAG,
CASE 
WHEN COALESCE(pre.has_preimg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS DSA_PREIMG_FLAG,
CASE 
WHEN COALESCE(contrast.has_niocm,
     0) = 1 
THEN 'NIOCM' 
END AS CONTRAST_AGENT_TYPE_NO,
CASE 
WHEN COALESCE(contrast.has_niocm,
     0) = 1 
THEN '非离子型碘造影剂' 
END AS CONTRAST_AGENT_TYPE_NAME,
surg.PUNCTURE_SITE AS PUNCTURE_SITE,
rpt.ANGIO_PHASE_DESC AS ANGIO_PHASE_DESC,
CASE 
WHEN COALESCE(contrast.has_niocm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS DSA_NIOCM_FLAG,
CASE 
WHEN COALESCE(rpt.has_phase,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS DSA_PHASE_FLAG,
CASE 
WHEN COALESCE(rpt.has_positive,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS DSA_POS_FLAG,
CASE 
WHEN COALESCE(sdx.has_scompl_dx,
     0) = 1 
OR COALESCE(semr.has_scompl_emr,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS DSA_SCOMPL_FLAG,
CASE 
WHEN COALESCE(pcompl.has_pcompl,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS DSA_PCOMPL_FLAG,
CASE 
WHEN b.DISCHARGE_TYPE_CODE = '136924' 
THEN '98175' 
ELSE '98176' 
END AS DSA_DTH_FLAG,
CASE 
WHEN b.DISCHARGE_TYPE_CODE = '136924' 
THEN b.DISCHARGE_AT 
END AS DEATH_AT,
b.CURRENT_STATUS AS CURRENT_STATUS,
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
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_cag_01_base b
INNER JOIN tmp.tmp_neu_qctag_inp_cag_02_surg surg
ON b.source_encounter_id = surg.source_encounter_id
AND b.source_hospital_soid = surg.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_03_preimg pre
ON b.source_encounter_id = pre.source_encounter_id
AND b.source_hospital_soid = pre.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_04_contrast contrast
ON b.source_encounter_id = contrast.source_encounter_id
AND b.source_hospital_soid = contrast.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_05_report rpt
ON b.source_encounter_id = rpt.source_encounter_id
AND b.source_hospital_soid = rpt.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_06_pcompl pcompl
ON b.source_encounter_id = pcompl.source_encounter_id
AND b.source_hospital_soid = pcompl.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_07_scompl_dx sdx
ON b.source_encounter_id = sdx.source_encounter_id
AND b.source_hospital_soid = sdx.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_08_scompl_emr semr
ON b.source_encounter_id = semr.source_encounter_id
AND b.source_hospital_soid = semr.source_hospital_soid
WHERE
COALESCE(surg.has_dsa,
     0) = 1
;
DELETE 
FROM public.NEU_QCTAG_INP_CAG t
USING tmp.tmp_neu_qctag_inp_cag_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.NEU_QCTAG_INP_CAG
(
-- 就诊ID
ENCOUNTER_ID,
-- 就诊类型代码
ENCOUNTER_TYPE_CODE,
-- 就诊类型编号
ENCOUNTER_TYPE_NO,
-- 就诊类型名称
ENCOUNTER_TYPE_NAME,
-- 患者ID
PERSON_ID,
-- 患者姓名
FULL_NAME,
-- 出生日期
BIRTH_DATE,
-- 性别代码
GENDER_CODE,
-- 性别编号
GENDER_NO,
-- 性别名称
GENDER_NAME,
-- 记录时间
RECORD_AT,
-- 科室ID
DEPT_ID,
-- 科室编号
DEPT_NO,
-- 科室名称
DEPT_NAME,
-- 入院时间
ADMIT_AT,
-- 出院时间
DISCHARGE_AT,
-- 手术开始时间
SURG_START_AT,
-- 手术结束时间
SURG_END_AT,
-- 手术操作代码
SURG_OPRT_CODE,
-- 手术操作编号
SURG_OPRT_NO,
-- 手术操作名称
SURG_OPRT_NAME,
-- 手术类型代码
SURG_TYPE_CODE,
-- 手术类型编号
SURG_TYPE_NO,
-- 手术类型名称
SURG_TYPE_NAME,
-- 脑血管造影术标志，术语值域：是=98175，否=98176
DSA_FLAG,
-- 脑血管造影术+术前无创影像评估标志，术语值域：是=98175，否=98176
DSA_PREIMG_FLAG,
-- 造影剂类型编号
CONTRAST_AGENT_TYPE_NO,
-- 造影剂类型名称
CONTRAST_AGENT_TYPE_NAME,
-- 穿刺部位
PUNCTURE_SITE,
-- 造影期相描述
ANGIO_PHASE_DESC,
-- 脑血管造影术+非离子型对比剂标志，术语值域：是=98175，否=98176
DSA_NIOCM_FLAG,
-- 脑血管造影术+造影时相完整标志，术语值域：是=98175，否=98176
DSA_PHASE_FLAG,
-- 脑血管造影术+造影阳性标志，术语值域：是=98175，否=98176
DSA_POS_FLAG,
-- 严重并发症标志，按用户要求因 ODS_SQL 缺失暂置 NULL
DSA_SCOMPL_FLAG,
-- 脑血管造影术+穿刺点并发症标志，术语值域：是=98175，否=98176
DSA_PCOMPL_FLAG,
-- 脑血管造影术后住院期间死亡标志，术语值域：是=98175，否=98176
DSA_DTH_FLAG,
-- 死亡时间
DEATH_AT,
-- 当前状态
CURRENT_STATUS,
-- 院区ID
HOSPITAL_AREA_ID,
-- 院区编号
HOSPITAL_AREA_NO,
-- 医院范围SOID
HOSP_SCOPE_SOID,
-- 医院SOID
HOSPITAL_SOID,
-- 系统SOID
SYS_SOID,
-- 删除标志
IS_DEL,
-- 创建时间
CREATED_AT,
-- 修改时间
MODIFIED_AT,
-- 系统数据来源
SYS_DATA_SOURCE,
-- 同步标志
IS_SYNC,
-- 本地创建时间
LOCAL_CREATED_AT,
-- 本地修改时间
LOCAL_MODIFIED_AT,
-- 源表修改时间
SOURCE_TABLE_CREATED_AT,
-- 本地表创建时间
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
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室ID
f.DEPT_NO AS DEPT_NO,
     -- 科室编号
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.SURG_START_AT AS SURG_START_AT,
     -- 手术开始时间
f.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
f.SURG_OPRT_CODE AS SURG_OPRT_CODE,
     -- 手术操作代码
f.SURG_OPRT_NO AS SURG_OPRT_NO,
     -- 手术操作编号
f.SURG_OPRT_NAME AS SURG_OPRT_NAME,
     -- 手术操作名称
f.SURG_TYPE_CODE AS SURG_TYPE_CODE,
     -- 手术类型代码
f.SURG_TYPE_NO AS SURG_TYPE_NO,
     -- 手术类型编号
f.SURG_TYPE_NAME AS SURG_TYPE_NAME,
     -- 手术类型名称
f.DSA_FLAG AS DSA_FLAG,
     -- 脑血管造影术标志，术语值域：是=98175，否=98176
f.DSA_PREIMG_FLAG AS DSA_PREIMG_FLAG,
     -- 脑血管造影术+术前无创影像评估标志，术语值域：是=98175，否=98176
f.CONTRAST_AGENT_TYPE_NO AS CONTRAST_AGENT_TYPE_NO,
     -- 造影剂类型编号
f.CONTRAST_AGENT_TYPE_NAME AS CONTRAST_AGENT_TYPE_NAME,
     -- 造影剂类型名称
f.PUNCTURE_SITE AS PUNCTURE_SITE,
     -- 穿刺部位
f.ANGIO_PHASE_DESC AS ANGIO_PHASE_DESC,
     -- 造影期相描述
f.DSA_NIOCM_FLAG AS DSA_NIOCM_FLAG,
     -- 脑血管造影术+非离子型对比剂标志，术语值域：是=98175，否=98176
f.DSA_PHASE_FLAG AS DSA_PHASE_FLAG,
     -- 脑血管造影术+造影时相完整标志，术语值域：是=98175，否=98176
f.DSA_POS_FLAG AS DSA_POS_FLAG,
     -- 脑血管造影术+造影阳性标志，术语值域：是=98175，否=98176
f.DSA_SCOMPL_FLAG AS DSA_SCOMPL_FLAG,
     -- 脑血管造影术严重并发症标志，取新发其他诊断与术后病程文本双源命中，98175=是，98176=否
f.DSA_PCOMPL_FLAG AS DSA_PCOMPL_FLAG,
     -- 脑血管造影术+穿刺点并发症标志，术语值域：是=98175，否=98176
f.DSA_DTH_FLAG AS DSA_DTH_FLAG,
     -- 脑血管造影术后住院期间死亡标志，术语值域：是=98175，否=98176
f.DEATH_AT AS DEATH_AT,
     -- 死亡时间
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
     -- 源表修改时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM (
SELECT
t.ENCOUNTER_ID,
t.ENCOUNTER_TYPE_CODE,
t.ENCOUNTER_TYPE_NO,
t.ENCOUNTER_TYPE_NAME,
t.PERSON_ID,
t.FULL_NAME,
t.BIRTH_DATE,
t.GENDER_CODE,
t.GENDER_NO,
t.GENDER_NAME,
t.RECORD_AT,
t.DEPT_ID,
t.DEPT_NO,
t.DEPT_NAME,
t.ADMIT_AT,
t.DISCHARGE_AT,
t.SURG_START_AT,
t.SURG_END_AT,
t.SURG_OPRT_CODE,
t.SURG_OPRT_NO,
t.SURG_OPRT_NAME,
t.SURG_TYPE_CODE,
t.SURG_TYPE_NO,
t.SURG_TYPE_NAME,
t.DSA_FLAG,
t.DSA_PREIMG_FLAG,
t.CONTRAST_AGENT_TYPE_NO,
t.CONTRAST_AGENT_TYPE_NAME,
t.PUNCTURE_SITE,
t.ANGIO_PHASE_DESC,
t.DSA_NIOCM_FLAG,
t.DSA_PHASE_FLAG,
t.DSA_POS_FLAG,
t.DSA_SCOMPL_FLAG,
t.DSA_PCOMPL_FLAG,
t.DSA_DTH_FLAG,
t.DEATH_AT,
t.CURRENT_STATUS,
t.HOSPITAL_AREA_ID,
t.HOSPITAL_AREA_NO,
t.HOSP_SCOPE_SOID,
t.HOSPITAL_SOID,
t.SYS_SOID,
t.IS_DEL,
t.CREATED_AT,
t.MODIFIED_AT,
t.SYS_DATA_SOURCE,
t.IS_SYNC,
t.LOCAL_CREATED_AT,
t.LOCAL_MODIFIED_AT,
t.SOURCE_TABLE_CREATED_AT,
t.LOCAL_TABLE_CREATED_AT,
ROW_NUMBER() OVER (
PARTITION BY t.encounter_id,
     t.sys_soid,
     t.hosp_scope_soid
ORDER BY t.created_at DESC NULLS LAST,
     t.modified_at DESC NULLS LAST
) AS rn
FROM tmp.tmp_neu_qctag_inp_cag_99_final t
) f
WHERE f.rn = 1
;
```

## 子作业 2 (job501349314111989762 - NEU_QCTAG_INP_CAS_60)

目标表：PUBLIC.NEU_QCTAG_INP_CAS


```sql
-- ============================================================
-- NEU_QCTAG_INP_CAS 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_CAS
-- 源库: HDW source schema（ods_win60 / ods_sf，按 references/ods-schema-routing.json 路由）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_CAS，第192-248行）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_cas，现场 70 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 行粒度: 一行一次病案首页已提交的住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表严格沿用 ODS_SQL 列指定的表（逐条对应，不做“标准源替换”）:
--   病案首页主表      ods_win60.mahp_dmts_main m
--   病案首页手术表    ods_win60.mahp_dmts_icd_operation io   （CAS_FLAG: operation_no LIKE '00.63%'）
--   病案首页诊断表    ods_win60.mahp_dmts_icd_diagnosis idg  （合并高血压/糖尿病、术后卒中）
--   病案患者表        ods_win60.mahp_dmts_patient pt          （性别、出生日期；ODS_SQL 未涉及人口学字段，用于目标字段落地）
--   病历表单          ods_win60.inpatient_emr_set es          （mRS/Rankin、NCDR、入院记录、手术记录标题）
--   病历段落          ods_win60.inpatient_emr_section sec     （O2 段落名“现病史/既往史”+ 段落文本，用于症状性/无症状性判定）
--   病历内容          ods_win60.inpatient_emr_content ec      （O5 手术记录全文，用于技术成功）
--   护理评估          ods_win60.chart_main cm + ods_win60.nis_chart_base_template tpl（O1 mRS 评估模板）
--   住院医嘱          ods_win60.inp_cli_order co + ods_win60.inp_cli_order_item oi
--   检查报告          public.medtech_ris_report mr + public.medtech_ris_report_result rres
--                     （替换 ods_win60.medtech_report / ods_win60.medtech_ris_report_result，HDW 口径表）
--   费用明细          ods_win60.inpatient_bill_detail bill    （O2 保护装置）
--   随访三表          ods_sf.p_visit_plan_patient pp + ods_sf.p_visit_record vr
--     （随访类 ODS_SQL 为 `/`，按指标清单“标签需求”与模板随访三表规则落地）
--   住院就诊主表      ods_win60.inpatient_encounter ie        （仅用于补齐目标 ENCOUNTER_TYPE_* 与随访回连键 biz_role_id，
--                                                            病案首页表无就诊类型字段，不参与任何标签口径）
-- ============================================================
-- ODS→HDW 替换（2026-12）：
--   ods_win60.medtech_report           → public.medtech_ris_report        （检查报告，HDW 口径表）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、release_at→public_at、
--            exam_position→rres.exam_position（HDW 报告部位落在结果表）、
--            lake_modified_at→local_table_created_at::timestamp；报告-结果关联补 sys_soid。
--   报告状态过滤（长码）：只统计已发布（medtech_rpt_status = '436610'）；不再使用短码状态条件。
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   CAS_FLAG            颈动脉支架置入术标志：病案首页手术 operation_no LIKE '00.63%'
--   CAS_PREMRS_FLAG     术前 mRS 评估完成：术前存在 mRS/Rankin 病历表单，或术前护理评估模板含 mRS/Rankin
--   CAS_PREIMG_FLAG     术前颈动脉无创影像完成：颈动脉超声/CTA/MRA 医嘱对应影像报告在手术开始前发布
--   CAS_SYM_FLAG        症状性颈动脉狭窄：入院记录“现病史/既往史”段落文本含“近半年/6个月内短暂性脑缺血/一过性黑矇/脑梗死”
--   CAS_ASYM_FLAG       无症状性颈动脉狭窄：入院记录“现病史/既往史”段落文本不含上述症状表述
--   CAS_SYM_SURIND_FLAG 症状性手术指征符合：影像狭窄度≥70%（超声/TCD/MRA）或 CTA 狭窄＞50%，且术前完成 NCDR 评估
--   CAS_ASYM_SURIND_FLAG 无症状性手术指征符合：影像狭窄度≥70%（超声/TCD/MRA）或 CTA 狭窄＞60%，且术前完成 NCDR 评估
--   CAS_SURIND_FLAG     手术指征符合：上述症状性/无症状性任一成立
--   CAS_PREDRG_FLAG     术前规范化药物治疗：术前双重抗血小板达标且术前他汀用药
--   CAS_PREDAPT_FLAG    术前双重抗血小板：阿司匹林与氯吡格雷术前联合≥4天，或氯吡格雷单次 300/600mg 且术前有阿司匹林
--   CAS_PRESTAT_FLAG    术前他汀类药物治疗：术前存在他汀类医嘱
--   CAS_PROTDEV_FLAG    保护装置使用：费用明细含栓塞保护/滤伞/脑保护/血流逆转等脑保护装置
--   CAS_TECHSUC_FLAG    技术成功：手术记录同时含残余狭窄≤30%与血流分级/mTICI 3级
--   CAS_COMPL_FLAG      术后并发症：术后新发诊断（入院病情=无）命中颈动脉支架并发症关键词
--   CAS_DISDAPT_FLAG    出院双重抗血小板：出院带药同时含阿司匹林与氯吡格雷
--   CAS_DISSTAT_FLAG    出院他汀类药物治疗：出院带药含他汀类
--   CAS_HTN_FLAG        合并高血压：其他诊断（诊断类型 957006）含 I10-I15
--   CAS_HTN_AHTN_FLAG   合并高血压出院降压药：合并高血压且出院带药含降压药
--   CAS_DM_FLAG         合并糖尿病：其他诊断（诊断类型 957006）含 E10-E14
--   CAS_DM_ADM_FLAG     合并糖尿病出院降糖药：合并糖尿病且出院带药含降糖药
--   CAS_STRDTH_FLAG     术后住院期间卒中和死亡：出院诊断 I60-I64 且入院病情=无（64642），或离院方式=死亡（136924）
--   CAS_FU30_FLAG / CAS_FU1Y_FLAG                 随访三表在术后 30 天 / 365 天内完成随访
--   CAS_FU30_STRDTH_FLAG / CAS_FU1Y_IPSSTK_FLAG   随访记录文本命中卒中/死亡或同侧缺血性卒中表述
-- ============================================================
-- 口径说明:
-- 1. 统计期: 指标统计时间为出院时间，ODS_SQL 用 2026-01-01 至 2027-01-01 固定区间。本抽取为增量取数，
--    不在抽取阶段裁剪统计期，出院时间已落入 DISCHARGE_AT，由 BI 按分析期汇总。
-- 2. 病案口径保留: 主口径限定 mahp_status = 958566（病案室已提交）与 is_del = 0，与 ODS_SQL 一致。
-- 3. 其他诊断取 mahp_dmts_icd_diagnosis.diagnosis_type_code = 957006；出院诊断取 957005/957006。
-- 4. 入院病情=无取 admission_condition_code = 64642，离院方式=死亡取 mahp_dmts_main.discharge_type_code = 136924。
-- 5. 手术类型: 目标值域 97776，病案 days_urgery_flag = 1 记 399623259（日间手术），
--    emergency_operation_flag = 1 记 138380（急诊手术），其余记 138378（择期手术）。
-- 6. 术前窗口一律以本次 CAS 病案手术最早 operation_start_at（为空时取 operation_performed_at）为基准。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_main;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_main
(
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_main
(
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
encounter_id,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
u.source_mahp_dmts_id,
u.source_encounter_id,
u.source_hospital_soid,
u.encounter_id,
u.hospital_soid,
u.hosp_scope_soid,
u.sys_soid
FROM (
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
ON m.mahp_dmts_id = io.mahp_dmts_id
AND m.hospital_soid = io.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
io.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
ON m.mahp_dmts_id = idg.mahp_dmts_id
AND m.hospital_soid = idg.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
idg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
ON m.mahp_dmts_id = pt.mahp_dmts_id
AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
pt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.encounter_id = es.encounter_id
AND m.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_section sec
ON m.encounter_id = sec.encounter_id
AND m.hospital_soid = sec.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_content ec
ON m.encounter_id = ec.encounter_id
AND m.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.chart_main cm
ON m.encounter_id = cm.encounter_id
AND m.hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR tpl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)
INNER JOIN public.medtech_ris_report_result rres
ON mr.medtech_rpt_id = rres.medtech_rpt_id
AND mr.hospital_soid = rres.hospital_soid
WHERE
(
mr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
OR rres.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
ON m.encounter_id = bill.encounter_id
AND m.hospital_soid = bill.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON ie.biz_role_id = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
) u;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_main_key
ON tmp.tmp_neu_qctag_inp_cas_main
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_01_base;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_01_base
(
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
admit_at timestamp,
discharge_at timestamp,
discharge_type_code varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
lake_modified_at timestamp,
created_at timestamp,
modified_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_01_base
(
source_encounter_id,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
discharge_type_code,
hospital_area_id,
hospital_area_no,
hospital_soid,
hosp_scope_soid,
sys_soid,
lake_modified_at,
created_at,
modified_at
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
m.encounter_id,
CAST(ie.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
CAST(mm.person_id AS VARCHAR(64)) AS person_id,
mm.full_name AS full_name,
CAST(pt.birth_date AS DATE) AS birth_date,
CAST(pt.gender_code AS VARCHAR(64)) AS gender_code,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
mm.discharged_date AS record_at,
CAST(mm.discharged_dept_id AS VARCHAR(64)) AS dept_id,
mm.discharged_dept_no AS dept_no,
mm.discharged_dept_name AS dept_name,
COALESCE(mm.admitted_at,
     mm.admitted_date) AS admit_at,
mm.discharged_date AS discharge_at,
CAST(mm.discharge_type_code AS VARCHAR(64)) AS discharge_type_code,
CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_id,
CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_no,
m.hospital_soid AS hospital_soid,
m.hosp_scope_soid AS hosp_scope_soid,
m.sys_soid AS sys_soid,
mm.lake_modified_at AS lake_modified_at,
COALESCE(mm.created_at,
     mm.lake_modified_at) AS created_at,
COALESCE(mm.modified_at,
     mm.lake_modified_at) AS modified_at
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
ON mm.mahp_dmts_id = pt.mahp_dmts_id
AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
COALESCE(mm.is_del,
     0) = 0
AND mm.mahp_status = 958566
AND mm.discharged_date IS NOT NULL
AND COALESCE(pt.is_del,
     0) = 0
AND COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_01_base_key
ON tmp.tmp_neu_qctag_inp_cas_01_base
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_02_diag;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_02_diag
(
source_encounter_id numeric,
source_hospital_soid numeric,
diag_htn integer,
diag_dm integer,
diag_postop_stroke integer,
diag_compl integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_02_diag
(
source_encounter_id,
source_hospital_soid,
diag_htn,
diag_dm,
diag_postop_stroke,
diag_compl
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN idg.diagnosis_type_code = 957006 
AND idg.diagnosis_no ~ '^(I10|I11|I12|I13|I15)' 
THEN 1 
ELSE 0 
END) AS diag_htn,
MAX(
CASE 
WHEN idg.diagnosis_type_code = 957006 
AND idg.diagnosis_no ~ '^(E10|E11|E12|E13|E14)' 
THEN 1 
ELSE 0 
END) AS diag_dm,
MAX(
CASE 
WHEN idg.diagnosis_type_code IN (957005,
     957006) 
AND idg.diagnosis_no ~ '^(I60|I61|I62|I63|I64)' 
AND idg.admission_condition_code = 64642 
THEN 1 
ELSE 0 
END) AS diag_postop_stroke,
MAX(
CASE 
WHEN idg.diagnosis_type_code IN (957005,
     957006) 
AND idg.admission_condition_code = 64642 
AND idg.diagnosis_name ~ '穿刺点|穿刺部位|血肿|假性动脉瘤|动静脉瘘|夹层|支架内血栓|支架血栓|血管痉挛|过度灌注|造影剂肾病|对比剂肾病|脑出血|颅内出血|缺血性卒中|脑梗死|心肌梗死|心律失常|迷走反射' 
THEN 1 
ELSE 0 
END) AS diag_compl
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
ON m.source_mahp_dmts_id = idg.mahp_dmts_id
AND m.source_hospital_soid = idg.hospital_soid
WHERE
COALESCE(idg.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_02_diag_key
ON tmp.tmp_neu_qctag_inp_cas_02_diag
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_03_surg;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_03_surg
(
source_encounter_id numeric,
source_hospital_soid numeric,
mahp_dmts_icd_operation_id numeric,
surg_start_at timestamp,
surg_end_at timestamp,
surg_oprt_code varchar(64),
surg_oprt_no varchar(128),
surg_oprt_name varchar(256),
day_surgery_flag numeric,
emergency_flag numeric,
is_cas integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_03_surg
(
source_encounter_id,
source_hospital_soid,
mahp_dmts_icd_operation_id,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
day_surgery_flag,
emergency_flag,
is_cas
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
io.mahp_dmts_icd_operation_id,
COALESCE(io.operation_start_at,
     io.operation_performed_at) AS surg_start_at,
io.operation_end_at AS surg_end_at,
CAST(io.mahp_dmts_icd_operation_id AS VARCHAR(64)) AS surg_oprt_code,
io.operation_no AS surg_oprt_no,
io.operation_name AS surg_oprt_name,
io.days_urgery_flag AS day_surgery_flag,
io.emergency_operation_flag AS emergency_flag,
CASE 
WHEN COALESCE(io.operation_no,
     '') LIKE '00.63%' 
THEN 1 
ELSE 0 
END AS is_cas
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
ON m.source_mahp_dmts_id = io.mahp_dmts_id
AND m.source_hospital_soid = io.hospital_soid
WHERE
COALESCE(io.is_del,
     0) = 0;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_03_surg_key
ON tmp.tmp_neu_qctag_inp_cas_03_surg
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_04_surg_cas;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_04_surg_cas
(
source_encounter_id numeric,
source_hospital_soid numeric,
surg_start_at timestamp,
surg_end_at timestamp,
surg_oprt_code varchar(64),
surg_oprt_no varchar(128),
surg_oprt_name varchar(256),
surg_type_code varchar(64),
cas_surg_cnt integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_04_surg_cas
(
source_encounter_id,
source_hospital_soid,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code,
cas_surg_cnt
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MIN(s.surg_start_at) AS surg_start_at,
MAX(s.surg_end_at) AS surg_end_at,
(ARRAY_AGG(s.surg_oprt_code 
ORDER BY s.surg_start_at,
     s.mahp_dmts_icd_operation_id))[1] AS surg_oprt_code,
(ARRAY_AGG(s.surg_oprt_no 
ORDER BY s.surg_start_at,
     s.mahp_dmts_icd_operation_id))[1] AS surg_oprt_no,
(ARRAY_AGG(s.surg_oprt_name 
ORDER BY s.surg_start_at,
     s.mahp_dmts_icd_operation_id))[1] AS surg_oprt_name,
CASE
WHEN MAX(
CASE 
WHEN s.day_surgery_flag = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '399623259'
WHEN MAX(
CASE 
WHEN s.emergency_flag = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '138380'
ELSE '138378'
END AS surg_type_code,
COUNT(*) AS cas_surg_cnt
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN tmp.tmp_neu_qctag_inp_cas_03_surg s
ON m.source_encounter_id = s.source_encounter_id
AND m.source_hospital_soid = s.source_hospital_soid
WHERE
s.is_cas = 1
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_04_surg_cas_key
ON tmp.tmp_neu_qctag_inp_cas_04_surg_cas
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_05_order;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_05_order
(
source_encounter_id numeric,
source_hospital_soid numeric,
ord_aspr_4d integer,
ord_clop_4d integer,
ord_clop_ld integer,
ord_aspr_any integer,
ord_prestat integer,
ord_dis_aspr integer,
ord_dis_clop integer,
ord_dis_statin integer,
ord_dis_ahtn integer,
ord_dis_adm integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_05_order
(
source_encounter_id,
source_hospital_soid,
ord_aspr_4d,
ord_clop_4d,
ord_clop_ld,
ord_aspr_any,
ord_prestat,
ord_dis_aspr,
ord_dis_clop,
ord_dis_statin,
ord_dis_ahtn,
ord_dis_adm
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN COALESCE(oi.order_item_content,
     '') ~ '阿司匹林'
AND co.start_at <= sc.surg_start_at - INTERVAL '4 day'
AND co.terminated_at IS NOT NULL
AND DATE_TRUNC('day',
     co.terminated_at) - DATE_TRUNC('day',
     co.start_at) >= INTERVAL '4 day'
THEN 1 
ELSE 0 
END) AS ord_aspr_4d,
MAX(
CASE
WHEN COALESCE(oi.order_item_content,
     '') ~ '氯吡格雷'
AND co.start_at <= sc.surg_start_at - INTERVAL '4 day'
AND co.terminated_at IS NOT NULL
AND DATE_TRUNC('day',
     co.terminated_at) - DATE_TRUNC('day',
     co.start_at) >= INTERVAL '4 day'
THEN 1 
ELSE 0 
END) AS ord_clop_4d,
MAX(
CASE
WHEN COALESCE(oi.order_item_content,
     '') ~ '氯吡格雷'
AND (
CASE 
WHEN dose_vs.value_desc = 'mg' 
THEN oi.dose 
WHEN dose_vs.value_desc = 'g' 
THEN oi.dose * 1000 
END) IN (300,
     600)
AND co.start_at < sc.surg_start_at
THEN 1 
ELSE 0 
END) AS ord_clop_ld,
MAX(
CASE
WHEN COALESCE(oi.order_item_content,
     '') ~ '阿司匹林'
AND co.start_at < sc.surg_start_at
THEN 1 
ELSE 0 
END) AS ord_aspr_any,
MAX(
CASE
WHEN COALESCE(oi.order_item_content,
     '') ~ '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
AND co.start_at <= sc.surg_start_at
THEN 1 
ELSE 0 
END) AS ord_prestat,
MAX(
CASE
WHEN co.cli_order_scenario_code = 399201295
AND COALESCE(oi.order_item_content,
     '') ~ '阿司匹林'
THEN 1 
ELSE 0 
END) AS ord_dis_aspr,
MAX(
CASE
WHEN co.cli_order_scenario_code = 399201295
AND COALESCE(oi.order_item_content,
     '') ~ '氯吡格雷'
THEN 1 
ELSE 0 
END) AS ord_dis_clop,
MAX(
CASE
WHEN co.cli_order_scenario_code = 399201295
AND COALESCE(oi.order_item_content,
     '') ~ '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
THEN 1 
ELSE 0 
END) AS ord_dis_statin,
MAX(
CASE
WHEN co.cli_order_scenario_code = 399201295
AND COALESCE(oi.order_item_content,
     '') ~ '氨氯地平|左旋氨氯地平|硝苯地平|非洛地平|尼群地平|拉西地平|尼卡地平|依那普利|贝那普利|培哚普利|福辛普利|雷米普利|卡托普利|缬沙坦|氯沙坦|厄贝沙坦|替米沙坦|奥美沙坦|氢氯噻嗪|吲达帕胺|呋塞米|螺内酯|美托洛尔|比索洛尔|阿替洛尔|卡维地洛|拉贝洛尔|特拉唑嗪|多沙唑嗪|可乐定|乌拉地尔|硝酸甘油|缬沙坦氨氯地平|厄贝沙坦氢氯噻嗪|氯沙坦钾氢氯噻嗪|培哚普利氨氯地平|氨氯地平贝那普利|缬沙坦氢氯噻嗪|替米沙坦氢氯噻嗪'
THEN 1 
ELSE 0 
END) AS ord_dis_ahtn,
MAX(
CASE
WHEN co.cli_order_scenario_code = 399201295
AND COALESCE(oi.order_item_content,
     '') ~ '二甲双胍|格华止|美迪康|迪化糖锭|格列美脲|格列齐特|格列吡嗪|格列喹酮|格列本脲|瑞格列奈|那格列奈|米格列奈|阿卡波糖|伏格列波糖|米格列醇|拜唐苹|卡博平|吡格列酮|罗格列酮|西格列汀|沙格列汀|维格列汀|利格列汀|阿格列汀|达格列净|恩格列净|卡格列净|艾托格列净|司美格鲁肽|利拉鲁肽|度拉糖肽|艾塞那肽|贝那鲁肽|洛塞那肽|胰岛素|诺和锐|诺和灵|诺和达|优泌乐|优泌林|来得时|长秀霖|诺和平'
THEN 1 
ELSE 0 
END) AS ord_dis_adm
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
ON m.source_encounter_id = sc.source_encounter_id
AND m.source_hospital_soid = sc.source_hospital_soid
LEFT JOIN public.value_set dose_vs
ON CAST(oi.dose_unit_code AS VARCHAR) = dose_vs.value_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(co.cli_order_status,
     0) <> 98440
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_05_order_key
ON tmp.tmp_neu_qctag_inp_cas_05_order
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_06_img;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_06_img
(
source_encounter_id numeric,
source_hospital_soid numeric,
img_preimg integer,
img_a_sten70 integer,
img_b_sten50 integer,
img_b_sten60 integer,
stenosis_rate numeric
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_06_img
(
source_encounter_id,
source_hospital_soid,
img_preimg,
img_a_sten70,
img_b_sten50,
img_b_sten60,
stenosis_rate
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN (COALESCE(oi.order_item_content,
     '') ~ '颈.*(血管|动脉).*(超声|彩超|多普勒)|颈.*(CTA|CT.*血管成像|CT.*显像)|颈.*(MRA|磁共振.*血管|核磁.*血管)') 
AND mr.public_at <= sc.surg_start_at 
THEN 1 
ELSE 0 
END) AS img_preimg,
MAX(
CASE 
WHEN (COALESCE(rres.exam_position,
     '') ~ '多普勒|多普勒超声|TCD|磁共振血管造影|MRA' 
OR COALESCE(oi.order_item_content,
     '') ~ '多普勒|多普勒超声|TCD|磁共振血管造影|MRA') 
AND (COALESCE(rres.exam_result,
     '') ~ '颈动脉狭窄度[^0-9]{0,
    5}(≥|＞=|大于等于|＞|大于)[^0-9]{0,
    5}70' 
OR COALESCE(rres.exam_result,
     '') ~ '颈动脉狭窄度[^0-9]{0,
    5}([7-9][0-9]|100)') 
AND mr.public_at <= sc.surg_start_at 
THEN 1 
ELSE 0 
END) AS img_a_sten70,
MAX(
CASE 
WHEN (COALESCE(rres.exam_position,
     '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)' 
OR COALESCE(oi.order_item_content,
     '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)') 
AND (COALESCE(rres.exam_result,
     '') ~ '狭窄程度[^0-9]{0,
    5}(＞|大于)[^0-9]{0,
    5}50' 
OR COALESCE(rres.exam_result,
     '') ~ '狭窄程度[^0-9]{0,
    5}([5-9][0-9]|100)') 
AND mr.public_at <= sc.surg_start_at 
THEN 1 
ELSE 0 
END) AS img_b_sten50,
MAX(
CASE 
WHEN (COALESCE(rres.exam_position,
     '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)' 
OR COALESCE(oi.order_item_content,
     '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)') 
AND (COALESCE(rres.exam_result,
     '') ~ '狭窄程度[^0-9]{0,
    5}(＞|大于)[^0-9]{0,
    5}60' 
OR COALESCE(rres.exam_result,
     '') ~ '狭窄程度[^0-9]{0,
    5}([6-9][0-9]|100)') 
AND mr.public_at <= sc.surg_start_at 
THEN 1 
ELSE 0 
END) AS img_b_sten60,
MAX(
CASE 
WHEN mr.public_at <= sc.surg_start_at 
THEN CAST(SUBSTRING(COALESCE(rres.exam_result,
     '') 
FROM '狭窄[^0-9]{0,
    10}([0-9]{1,
    3})[ ]*%') AS NUMERIC) 
END) AS stenosis_rate
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
INNER JOIN public.medtech_ris_report mr
ON co.cli_order_requisition_no = mr.cli_order_requisition_no
AND m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
INNER JOIN public.medtech_ris_report_result rres
ON mr.medtech_rpt_id = rres.medtech_rpt_id
AND mr.hospital_soid = rres.hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
ON m.source_encounter_id = sc.source_encounter_id
AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND COALESCE(mr.is_del,
     0) = 0
AND COALESCE(rres.is_del,
     0) = 0
AND mr.medtech_rpt_status = '436610'
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_06_img_key
ON tmp.tmp_neu_qctag_inp_cas_06_img
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_07_emrset;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_07_emrset
(
source_encounter_id numeric,
source_hospital_soid numeric,
emr_mrs_eval integer,
emr_ncdr integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_07_emrset
(
source_encounter_id,
source_hospital_soid,
emr_mrs_eval,
emr_ncdr
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN es.inp_emr_set_title ~ 'mRS评分|改良Rankin评分量表|Rankin'
AND es.first_emr_set_submit_at < sc.surg_start_at
THEN 1 
ELSE 0 
END) AS emr_mrs_eval,
MAX(
CASE
WHEN es.inp_emr_set_title ~ 'NCDR'
AND es.first_emr_set_submit_at <= sc.surg_start_at
THEN 1 
ELSE 0 
END) AS emr_ncdr
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
ON m.source_encounter_id = sc.source_encounter_id
AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
COALESCE(es.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_07_emrset_key
ON tmp.tmp_neu_qctag_inp_cas_07_emrset
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_08_section;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_08_section
(
source_encounter_id numeric,
source_hospital_soid numeric,
emr_section_cnt integer,
emr_sym_cnt integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_08_section
(
source_encounter_id,
source_hospital_soid,
emr_section_cnt,
emr_sym_cnt
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
COUNT(
CASE
WHEN es.inp_emr_set_title LIKE '%入院记录%'
AND sec.inp_emr_section_name ~ '现病史|既往史'
THEN 1 
END) AS emr_section_cnt,
COUNT(
CASE
WHEN es.inp_emr_set_title LIKE '%入院记录%'
AND sec.inp_emr_section_name ~ '现病史|既往史'
AND COALESCE(sec.inp_emr_section_plain_text,
     '') ~ '(近半年|6个月内).*(短暂性脑缺血|一过性黑矇|脑梗死)'
THEN 1 
END) AS emr_sym_cnt
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_section sec
ON es.inp_emr_set_id = sec.inp_emr_set_id
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(sec.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_08_section_key
ON tmp.tmp_neu_qctag_inp_cas_08_section
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_09_content;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_09_content
(
source_encounter_id numeric,
source_hospital_soid numeric,
mrs_score numeric,
emr_techsuc integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_09_content
(
source_encounter_id,
source_hospital_soid,
mrs_score,
emr_techsuc
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN es.inp_emr_set_title ~ 'mRS评分|改良Rankin评分量表|Rankin'
AND es.first_emr_set_submit_at < sc.surg_start_at
THEN COALESCE(
CAST(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text,
     '') 
FROM 'mRS[^0-9]{0,
    12}([0-6])[ ]*分') AS NUMERIC),
CAST(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text,
     '') 
FROM 'Rankin[^0-9]{0,
    12}([0-6])[ ]*分') AS NUMERIC)
)
END) AS mrs_score,
MAX(
CASE
WHEN es.inp_emr_set_title ~ '手术记录'
AND (
COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '残余狭窄[^0-9]{0,
    5}(≤|＜＝|小于等于)[^0-9]{0,
    5}30'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '残余狭窄[^0-9]{0,
    5}([0-9]|[12][0-9]|30)([^0-9]|$)'
)
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '(血流分级|mTICI)[^0-9]{0,
    5}(3|Ⅲ|III)'
THEN 1 
ELSE 0 
END) AS emr_techsuc
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
ON m.source_encounter_id = sc.source_encounter_id
AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(ec.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_09_content_key
ON tmp.tmp_neu_qctag_inp_cas_09_content
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_10_chart;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_10_chart
(
source_encounter_id numeric,
source_hospital_soid numeric,
chart_mrs_eval integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_10_chart
(
source_encounter_id,
source_hospital_soid,
chart_mrs_eval
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN tpl.chart_template_name ~ 'mRS评分|改良Rankin评分量表|Rankin'
AND cm.chart_main_at < sc.surg_start_at
THEN 1 
ELSE 0 
END) AS chart_mrs_eval
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.chart_main cm
ON m.source_encounter_id = cm.encounter_id
AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
ON m.source_encounter_id = sc.source_encounter_id
AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
COALESCE(cm.is_del,
     0) = 0
AND COALESCE(tpl.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_10_chart_key
ON tmp.tmp_neu_qctag_inp_cas_10_chart
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_11_bill;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_11_bill
(
source_encounter_id numeric,
source_hospital_soid numeric,
bill_protdev integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_11_bill
(
source_encounter_id,
source_hospital_soid,
bill_protdev
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE
WHEN COALESCE(bill.billing_resource_name,
     '') ~ '栓塞.*保护|血栓.*保护|脑.*保护|保护伞|滤伞|栓子.*保护|球囊.*导引导管|血流.*逆转|逆转流'
THEN 1 
ELSE 0 
END) AS bill_protdev
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
ON m.source_encounter_id = bill.encounter_id
AND m.source_hospital_soid = bill.hospital_soid
WHERE
COALESCE(bill.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_11_bill_key
ON tmp.tmp_neu_qctag_inp_cas_11_bill
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_12_fu;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_12_fu
(
source_encounter_id numeric,
source_hospital_soid numeric,
fu30_at timestamp,
fu1y_at timestamp,
fu30_event integer,
fu30_ipsstk integer,
fu1y_ipsstk integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_12_fu
(
source_encounter_id,
source_hospital_soid,
fu30_at,
fu1y_at,
fu30_event,
fu30_ipsstk,
fu1y_ipsstk
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MIN(
CASE 
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '30 day' 
THEN COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) 
END) AS fu30_at,
MIN(
CASE 
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '365 day' 
THEN COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) 
END) AS fu1y_at,
MAX(
CASE 
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '30 day' 
AND (COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.remark,
     '')) ~ '卒中|脑梗|死亡' 
THEN 1 
ELSE 0 
END) AS fu30_event,
MAX(
CASE 
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '30 day' 
AND (COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.remark,
     '')) ~ '(同侧|靶血管)[^，。；]{0,
    12}(缺血性?卒中|脑梗死|脑梗)|缺血性卒中' 
THEN 1 
ELSE 0 
END) AS fu30_ipsstk,
MAX(
CASE 
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at 
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '365 day' 
AND (COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.remark,
     '')) ~ '(同侧|靶血管)[^，。；]{0,
    12}(缺血性?卒中|脑梗死|脑梗)|缺血性卒中' 
THEN 1 
ELSE 0 
END) AS fu1y_ipsstk
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON ie.biz_role_id = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
ON m.source_encounter_id = sc.source_encounter_id
AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(vr.is_delete,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_12_fu_key
ON tmp.tmp_neu_qctag_inp_cas_12_fu
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_99_final;
CREATE TABLE tmp.tmp_neu_qctag_inp_cas_99_final
(
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
admit_at timestamp,
discharge_at timestamp,
surg_start_at timestamp,
surg_end_at timestamp,
surg_oprt_code varchar(64),
surg_oprt_no varchar(128),
surg_oprt_name varchar(256),
surg_type_code varchar(64),
surg_type_no varchar(64),
surg_type_name varchar(128),
mrs_pre_score numeric,
stenosis_rate numeric,
cas_flag varchar(8),
cas_premrs_flag varchar(8),
cas_preimg_flag varchar(8),
cas_surind_flag varchar(8),
cas_asym_surind_flag varchar(8),
cas_asym_flag varchar(8),
cas_sym_surind_flag varchar(8),
cas_sym_flag varchar(8),
cas_predrg_flag varchar(8),
cas_predapt_flag varchar(8),
cas_prestat_flag varchar(8),
cas_protdev_flag varchar(8),
cas_techsuc_flag varchar(8),
cas_compl_flag varchar(8),
cas_disdapt_flag varchar(8),
cas_disstat_flag varchar(8),
cas_htn_ahtn_flag varchar(8),
cas_htn_flag varchar(8),
cas_dm_adm_flag varchar(8),
cas_dm_flag varchar(8),
cas_strdth_flag varchar(8),
death_at timestamp,
followup_30d_at timestamp,
cas_fu30_flag varchar(8),
cas_fu30_strdth_flag varchar(8),
cas_fu30_ipsstk_flag varchar(8),
followup_1y_at timestamp,
cas_fu1y_flag varchar(8),
cas_fu1y_ipsstk_flag varchar(8),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_cas_99_final
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code,
surg_type_no,
surg_type_name,
mrs_pre_score,
stenosis_rate,
cas_flag,
cas_premrs_flag,
cas_preimg_flag,
cas_surind_flag,
cas_asym_surind_flag,
cas_asym_flag,
cas_sym_surind_flag,
cas_sym_flag,
cas_predrg_flag,
cas_predapt_flag,
cas_prestat_flag,
cas_protdev_flag,
cas_techsuc_flag,
cas_compl_flag,
cas_disdapt_flag,
cas_disstat_flag,
cas_htn_ahtn_flag,
cas_htn_flag,
cas_dm_adm_flag,
cas_dm_flag,
cas_strdth_flag,
death_at,
followup_30d_at,
cas_fu30_flag,
cas_fu30_strdth_flag,
cas_fu30_ipsstk_flag,
followup_1y_at,
cas_fu1y_flag,
cas_fu1y_ipsstk_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
b.encounter_type_no AS encounter_type_no,
b.encounter_type_name AS encounter_type_name,
b.person_id AS person_id,
b.full_name AS full_name,
b.birth_date AS birth_date,
b.gender_code AS gender_code,
b.gender_no AS gender_no,
b.gender_name AS gender_name,
b.record_at AS record_at,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
b.admit_at AS admit_at,
b.discharge_at AS discharge_at,
sc.surg_start_at AS surg_start_at,
sc.surg_end_at AS surg_end_at,
sc.surg_oprt_code AS surg_oprt_code,
sc.surg_oprt_no AS surg_oprt_no,
sc.surg_oprt_name AS surg_oprt_name,
sc.surg_type_code AS surg_type_code,
surg_type_vs.value_no AS surg_type_no,
surg_type_vs.value_desc AS surg_type_name,
ec.mrs_score AS mrs_pre_score,
im.stenosis_rate AS stenosis_rate,
CASE 
WHEN COALESCE(sc.cas_surg_cnt,
     0) >= 1 
THEN '98175' 
ELSE '98176' 
END AS cas_flag,
CASE 
WHEN COALESCE(es.emr_mrs_eval,
     0) = 1 
OR COALESCE(ch.chart_mrs_eval,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_premrs_flag,
CASE 
WHEN COALESCE(im.img_preimg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_preimg_flag,
CASE 
WHEN (
COALESCE(sec.emr_sym_cnt,
     0) >= 1
AND COALESCE(es.emr_ncdr,
     0) = 1
AND (COALESCE(im.img_a_sten70,
     0) = 1 
OR COALESCE(im.img_b_sten50,
     0) = 1)
)
OR (
(COALESCE(sec.emr_section_cnt,
     0) >= 1 
AND COALESCE(sec.emr_sym_cnt,
     0) = 0)
AND COALESCE(es.emr_ncdr,
     0) = 1
AND (COALESCE(im.img_a_sten70,
     0) = 1 
OR COALESCE(im.img_b_sten60,
     0) = 1)
)
THEN '98175' 
ELSE '98176' 
END AS cas_surind_flag,
CASE 
WHEN (COALESCE(sec.emr_section_cnt,
     0) >= 1 
AND COALESCE(sec.emr_sym_cnt,
     0) = 0)
AND COALESCE(es.emr_ncdr,
     0) = 1
AND (COALESCE(im.img_a_sten70,
     0) = 1 
OR COALESCE(im.img_b_sten60,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS cas_asym_surind_flag,
CASE 
WHEN (COALESCE(sec.emr_section_cnt,
     0) >= 1 
AND COALESCE(sec.emr_sym_cnt,
     0) = 0) 
THEN '98175' 
ELSE '98176' 
END AS cas_asym_flag,
CASE 
WHEN COALESCE(sec.emr_sym_cnt,
     0) >= 1
AND COALESCE(es.emr_ncdr,
     0) = 1
AND (COALESCE(im.img_a_sten70,
     0) = 1 
OR COALESCE(im.img_b_sten50,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS cas_sym_surind_flag,
CASE 
WHEN COALESCE(sec.emr_sym_cnt,
     0) >= 1 
THEN '98175' 
ELSE '98176' 
END AS cas_sym_flag,
CASE 
WHEN (
(COALESCE(od.ord_aspr_4d,
     0) = 1 
AND COALESCE(od.ord_clop_4d,
     0) = 1)
OR (COALESCE(od.ord_clop_ld,
     0) = 1 
AND COALESCE(od.ord_aspr_any,
     0) = 1)
) 
AND COALESCE(od.ord_prestat,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS cas_predrg_flag,
CASE 
WHEN (
COALESCE(od.ord_aspr_4d,
     0) = 1 
AND COALESCE(od.ord_clop_4d,
     0) = 1
) 
OR (
COALESCE(od.ord_clop_ld,
     0) = 1 
AND COALESCE(od.ord_aspr_any,
     0) = 1
)
THEN '98175' 
ELSE '98176' 
END AS cas_predapt_flag,
CASE 
WHEN COALESCE(od.ord_prestat,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_prestat_flag,
CASE 
WHEN COALESCE(bl.bill_protdev,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_protdev_flag,
CASE 
WHEN COALESCE(ec.emr_techsuc,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_techsuc_flag,
CASE 
WHEN COALESCE(d.diag_compl,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_compl_flag,
CASE 
WHEN COALESCE(od.ord_dis_aspr,
     0) = 1 
AND COALESCE(od.ord_dis_clop,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_disdapt_flag,
CASE 
WHEN COALESCE(od.ord_dis_statin,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_disstat_flag,
CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
AND COALESCE(od.ord_dis_ahtn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_htn_ahtn_flag,
CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_htn_flag,
CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
AND COALESCE(od.ord_dis_adm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_dm_adm_flag,
CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_dm_flag,
CASE 
WHEN COALESCE(d.diag_postop_stroke,
     0) = 1
OR b.discharge_type_code = '136924'
THEN '98175' 
ELSE '98176' 
END AS cas_strdth_flag,
CASE 
WHEN b.discharge_type_code = '136924' 
THEN b.discharge_at 
END AS death_at,
fu.fu30_at AS followup_30d_at,
CASE 
WHEN fu.fu30_at IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS cas_fu30_flag,
CASE 
WHEN fu.fu30_at IS NOT NULL 
AND COALESCE(fu.fu30_event,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_fu30_strdth_flag,
CASE 
WHEN fu.fu30_at IS NOT NULL 
AND COALESCE(fu.fu30_ipsstk,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_fu30_ipsstk_flag,
fu.fu1y_at AS followup_1y_at,
CASE 
WHEN fu.fu1y_at IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS cas_fu1y_flag,
CASE 
WHEN fu.fu1y_at IS NOT NULL 
AND COALESCE(fu.fu1y_ipsstk,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cas_fu1y_ipsstk_flag,
'1' AS current_status,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
0 AS is_del,
b.created_at AS created_at,
COALESCE(b.modified_at,
     b.created_at) AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(b.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_neu_qctag_inp_cas_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_02_diag d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
ON b.source_encounter_id = sc.source_encounter_id
AND b.source_hospital_soid = sc.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_05_order od
ON b.source_encounter_id = od.source_encounter_id
AND b.source_hospital_soid = od.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_06_img im
ON b.source_encounter_id = im.source_encounter_id
AND b.source_hospital_soid = im.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_07_emrset es
ON b.source_encounter_id = es.source_encounter_id
AND b.source_hospital_soid = es.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_08_section sec
ON b.source_encounter_id = sec.source_encounter_id
AND b.source_hospital_soid = sec.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_09_content ec
ON b.source_encounter_id = ec.source_encounter_id
AND b.source_hospital_soid = ec.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_10_chart ch
ON b.source_encounter_id = ch.source_encounter_id
AND b.source_hospital_soid = ch.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_11_bill bl
ON b.source_encounter_id = bl.source_encounter_id
AND b.source_hospital_soid = bl.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_12_fu fu
ON b.source_encounter_id = fu.source_encounter_id
AND b.source_hospital_soid = fu.source_hospital_soid
LEFT JOIN public.value_set surg_type_vs
ON CAST(sc.surg_type_code AS VARCHAR) = surg_type_vs.value_id;
CREATE INDEX idx_tmp_neu_qctag_inp_cas_99_final_key
ON tmp.tmp_neu_qctag_inp_cas_99_final
(
encounter_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.NEU_QCTAG_INP_CAS t
USING tmp.tmp_neu_qctag_inp_cas_main m
WHERE
t.encounter_id = m.encounter_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.NEU_QCTAG_INP_CAS
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code,
surg_type_no,
surg_type_name,
mrs_pre_score,
stenosis_rate,
cas_flag,
cas_premrs_flag,
cas_preimg_flag,
cas_surind_flag,
cas_asym_surind_flag,
cas_asym_flag,
cas_sym_surind_flag,
cas_sym_flag,
cas_predrg_flag,
cas_predapt_flag,
cas_prestat_flag,
cas_protdev_flag,
cas_techsuc_flag,
cas_compl_flag,
cas_disdapt_flag,
cas_disstat_flag,
cas_htn_ahtn_flag,
cas_htn_flag,
cas_dm_adm_flag,
cas_dm_flag,
cas_strdth_flag,
death_at,
followup_30d_at,
cas_fu30_flag,
cas_fu30_strdth_flag,
cas_fu30_ipsstk_flag,
followup_1y_at,
cas_fu1y_flag,
cas_fu1y_ipsstk_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.encounter_id AS encounter_id,
     -- 就诊标识,
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码，值域 97746,
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编码，取公共值域 value_no,
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称，取公共值域 value_desc,
f.person_id AS person_id,
     -- 个人信息标识，取病案首页,
f.full_name AS full_name,
     -- 姓名，取病案首页,
f.birth_date AS birth_date,
     -- 出生日期，取病案患者表,
f.gender_code AS gender_code,
     -- 性别代码，值域 12535，取病案患者表,
f.gender_no AS gender_no,
     -- 性别编码，取公共值域 value_no,
f.gender_name AS gender_name,
     -- 性别名称，取公共值域 value_desc,
f.record_at AS record_at,
     -- 记录时间，取病案出院日期,
f.dept_id AS dept_id,
     -- 科室标识，取病案出院科室,
f.dept_no AS dept_no,
     -- 科室编码，取病案出院科室,
f.dept_name AS dept_name,
     -- 科室名称，取病案出院科室,
f.admit_at AS admit_at,
     -- 入院时间，取病案入院时间,
f.discharge_at AS discharge_at,
     -- 出院时间，取病案出院日期,
f.surg_start_at AS surg_start_at,
     -- 手术开始时间，取病案手术开始时间,
f.surg_end_at AS surg_end_at,
     -- 手术结束时间，取病案手术结束时间,
f.surg_oprt_code AS surg_oprt_code,
     -- 手术操作代码，取病案手术记录主键,
f.surg_oprt_no AS surg_oprt_no,
     -- 手术操作编码，取病案手术操作编码,
f.surg_oprt_name AS surg_oprt_name,
     -- 手术操作名称，取病案手术操作名称,
f.surg_type_code AS surg_type_code,
     -- 手术类型编码，值域 97776,
f.surg_type_no AS surg_type_no,
     -- 手术类型编码，取公共值域 value_no,
f.surg_type_name AS surg_type_name,
     -- 手术类型名称，取公共值域 value_desc,
f.mrs_pre_score AS mrs_pre_score,
     -- 术前mRS评分，从术前mRS评估病历抽取分值,
f.stenosis_rate AS stenosis_rate,
     -- 颈动脉狭窄率，从术前影像报告结论抽取,
f.cas_flag AS cas_flag,
     -- 颈动脉支架置入术标志，98175=是，98176=否,
f.cas_premrs_flag AS cas_premrs_flag,
     -- 术前mRS评估完成标志，98175=是，98176=否,
f.cas_preimg_flag AS cas_preimg_flag,
     -- 术前颈动脉无创影像评估完成标志，98175=是，98176=否,
f.cas_surind_flag AS cas_surind_flag,
     -- 手术指征符合标志，98175=是，98176=否,
f.cas_asym_surind_flag AS cas_asym_surind_flag,
     -- 手术指征符合无症状颈动脉狭窄行标志，98175=是，98176=否,
f.cas_asym_flag AS cas_asym_flag,
     -- 无症状颈动脉狭窄行标志，98175=是，98176=否,
f.cas_sym_surind_flag AS cas_sym_surind_flag,
     -- 手术指征符合症状性颈动脉狭窄行标志，98175=是，98176=否,
f.cas_sym_flag AS cas_sym_flag,
     -- 症状性颈动脉狭窄行标志，98175=是，98176=否,
f.cas_predrg_flag AS cas_predrg_flag,
     -- 术前规范化药物治疗标志，98175=是，98176=否,
f.cas_predapt_flag AS cas_predapt_flag,
     -- 术前双重抗血小板药物治疗标志，98175=是，98176=否,
f.cas_prestat_flag AS cas_prestat_flag,
     -- 术前他汀类药物治疗标志，98175=是，98176=否,
f.cas_protdev_flag AS cas_protdev_flag,
     -- 保护装置使用标志，98175=是，98176=否,
f.cas_techsuc_flag AS cas_techsuc_flag,
     -- 技术成功标志，98175=是，98176=否,
f.cas_compl_flag AS cas_compl_flag,
     -- 术后并发症发生标志，98175=是，98176=否,
f.cas_disdapt_flag AS cas_disdapt_flag,
     -- 出院双重抗血小板药物治疗标志，98175=是，98176=否,
f.cas_disstat_flag AS cas_disstat_flag,
     -- 出院他汀类药物治疗标志，98175=是，98176=否,
f.cas_htn_ahtn_flag AS cas_htn_ahtn_flag,
     -- 出院降压药物治疗合并高血压标志，98175=是，98176=否,
f.cas_htn_flag AS cas_htn_flag,
     -- 合并高血压标志，98175=是，98176=否,
f.cas_dm_adm_flag AS cas_dm_adm_flag,
     -- 出院降糖药物治疗合并糖尿病标志，98175=是，98176=否,
f.cas_dm_flag AS cas_dm_flag,
     -- 合并糖尿病标志，98175=是，98176=否,
f.cas_strdth_flag AS cas_strdth_flag,
     -- 术后住院期间卒中和死亡标志，98175=是，98176=否,
f.death_at AS death_at,
     -- 死亡时间，离院方式为死亡时取出院日期,
f.followup_30d_at AS followup_30d_at,
     -- 术后30天随访时间,
f.cas_fu30_flag AS cas_fu30_flag,
     -- 术后30天随访完成标志，98175=是，98176=否,
f.cas_fu30_strdth_flag AS cas_fu30_strdth_flag,
     -- 术后30天内卒中和死亡标志，98175=是，98176=否,
f.cas_fu30_ipsstk_flag AS cas_fu30_ipsstk_flag,
     -- 术后30天内同侧缺血性卒中标志，98175=是，98176=否,
f.followup_1y_at AS followup_1y_at,
     -- 术后1年随访时间,
f.cas_fu1y_flag AS cas_fu1y_flag,
     -- 术后1年随访完成标志，98175=是，98176=否,
f.cas_fu1y_ipsstk_flag AS cas_fu1y_ipsstk_flag,
     -- 术后1年内同侧缺血性卒中标志，98175=是，98176=否,
f.current_status AS current_status,
     -- 当前记录状态，1=启用,
f.hospital_area_id AS hospital_area_id,
     -- 院区标识，取病案院区,
f.hospital_area_no AS hospital_area_no,
     -- 院区编码，取病案院区,
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID，取公共机构字典 org.id,
f.hospital_soid AS hospital_soid,
     -- 医院SOID，取院区字典 hos.id,
f.sys_soid AS sys_soid,
     -- 系统SOID,
f.is_del AS is_del,
     -- 逻辑删除，0=有效,
f.created_at AS created_at,
     -- 创建日期时间,
f.modified_at AS modified_at,
     -- 最后修改日期时间,
f.sys_data_source AS sys_data_source,
     -- 系统数据来源,
f.is_sync AS is_sync,
     -- 是否同步,
f.local_created_at AS local_created_at,
     -- 本地创建时间,
f.local_modified_at AS local_modified_at,
     -- 本地修改时间,
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间，取病案首页源表湖更新时间,
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM (
SELECT
t.encounter_id,
t.encounter_type_code,
t.encounter_type_no,
t.encounter_type_name,
t.person_id,
t.full_name,
t.birth_date,
t.gender_code,
t.gender_no,
t.gender_name,
t.record_at,
t.dept_id,
t.dept_no,
t.dept_name,
t.admit_at,
t.discharge_at,
t.surg_start_at,
t.surg_end_at,
t.surg_oprt_code,
t.surg_oprt_no,
t.surg_oprt_name,
t.surg_type_code,
t.surg_type_no,
t.surg_type_name,
t.mrs_pre_score,
t.stenosis_rate,
t.cas_flag,
t.cas_premrs_flag,
t.cas_preimg_flag,
t.cas_surind_flag,
t.cas_asym_surind_flag,
t.cas_asym_flag,
t.cas_sym_surind_flag,
t.cas_sym_flag,
t.cas_predrg_flag,
t.cas_predapt_flag,
t.cas_prestat_flag,
t.cas_protdev_flag,
t.cas_techsuc_flag,
t.cas_compl_flag,
t.cas_disdapt_flag,
t.cas_disstat_flag,
t.cas_htn_ahtn_flag,
t.cas_htn_flag,
t.cas_dm_adm_flag,
t.cas_dm_flag,
t.cas_strdth_flag,
t.death_at,
t.followup_30d_at,
t.cas_fu30_flag,
t.cas_fu30_strdth_flag,
t.cas_fu30_ipsstk_flag,
t.followup_1y_at,
t.cas_fu1y_flag,
t.cas_fu1y_ipsstk_flag,
t.current_status,
t.hospital_area_id,
t.hospital_area_no,
t.hosp_scope_soid,
t.hospital_soid,
t.sys_soid,
t.is_del,
t.created_at,
t.modified_at,
t.sys_data_source,
t.is_sync,
t.local_created_at,
t.local_modified_at,
t.source_table_created_at,
t.local_table_created_at,
ROW_NUMBER() OVER (
PARTITION BY t.encounter_id,
     t.sys_soid,
     t.hosp_scope_soid
ORDER BY t.created_at DESC NULLS LAST,
     t.modified_at DESC NULLS LAST
) AS rn
FROM tmp.tmp_neu_qctag_inp_cas_99_final t
) f
WHERE f.rn = 1
;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_99_final;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_12_fu;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_11_bill;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_10_chart;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_09_content;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_08_section;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_07_emrset;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_06_img;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_05_order;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_04_surg_cas;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_03_surg;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_02_diag;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_01_base;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_main;
```

## 子作业 3 (job501349548187707394 - NEU_QCTAG_INP_CI_60)

目标表：PUBLIC.NEU_QCTAG_INP_CI


```sql
-- ============================================================
-- NEU_QCTAG_INP_CI 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_CI
-- 源库: HDW source schema（ods_win60，按 references/ods-schema-routing.json 路由）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_CI，第66-158行）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_ci，现场 106 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 生成约束（通用 ETL 抽取模板规则）:
-- 1. 源表严格沿用 ODS_SQL 列指定的表，病案首页族表一律使用 ods_win60.mahp_dmts_*，不替换为 inpatient_encounter 主链。
-- 2. 主临时表按参与表分段 
UNION，每段 ODS 源表不超过 3 张，每段只捕获本段关联表的 lake_modified_at 增量。
-- 3. 所有下游业务临时表先从主临时表驱动回源取数，再在业务结果临时表按目标粒度组装，未使用派生表子查询。
-- 4. 所有 tmp 临时表先 CREATE TABLE 明确字段类型再 INSERT INTO，未使用 CTAS。
-- 5. 最终 DELETE 用主临时表按目标主键删除，最终 INSERT 从 _99_final 业务结果临时表读取。
-- ============================================================
-- 行粒度: 一行一次病案首页已提交（mahp_status = 958566）的有效住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表（逐条对应 ODS_SQL 列）:
--   病案首页主表        ods_win60.mahp_dmts_main m             （主实体、入院/出院时间、离院方式、院区、主治医师）
--   病案首页诊断表      ods_win60.mahp_dmts_icd_diagnosis d    （主要诊断 I63、其他诊断 I48/I10-I15/E10-E14、主要诊断字段）
--   病案患者表          ods_win60.mahp_dmts_patient pt         （性别、出生日期）
--   住院就诊表          ods_win60.inpatient_encounter ie       （仅补齐目标 ENCOUNTER_TYPE_*，不参与任何标签口径）
--   病历表单            ods_win60.inpatient_emr_set es         （入院记录/首次病程标题、吞咽与康复评估标题）
--   病历数据元          ods_win60.inp_emr_section_data_element de （NIHSS 评分、下肢肌力分级）
--   住院医嘱项目        ods_win60.inp_cli_order_item oi        （溶栓、抗血小板、他汀、抗凝、降压、降糖、DVT 预防、血管评价医嘱）
--   住院医嘱            ods_win60.inp_cli_order co             （医嘱状态、医嘱场景、开始时间、首次执行时间、申请单号）
--   护理记录            ods_win60.chart_main cm + ods_win60.nis_chart_base_template tpl （吞咽/康复护理评估模板）
--   检查报告            public.medtech_ris_report mr            （颈部/颅内血管评价报告、头颅 CT 报告；HDW 口径表，替换 ods_win60.medtech_report）
--   检验报告            public.medtech_lis_report mr            （检验报告主表；HDW 口径表，替换 ods_win60.medtech_report 的检验用途）
--   检验结果            public.medtech_lis_report_result lr      （替换 ods_win60.medtech_lis_report_result）
--   住院参加人员        ods_win60.inpatient_participant par    （住院主治医师，participant_type_code = 1000096）
--   员工字典            ods_win60.employee_info emp            （主治医师工号与姓名）
--   机构/院区字典       public.basedata_organization hos/org   （HOSPITAL_SOID / HOSP_SCOPE_SOID）
--   性别/就诊类型字典   public.value_set                        （GENDER_NO/GENDER_NAME、ENCOUNTER_TYPE_NO/ENCOUNTER_TYPE_NAME）
-- ============================================================
-- ODS→HDW 替换（2026-12）：
--   ods_win60.medtech_report            → public.medtech_ris_report（检查用途）/
--                                          public.medtech_lis_report（检验用途）
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no（检查）/clin_req_no（检验）、
--            release_at→public_at（检查）/publish_at（检验）、
--            medtech_rpt_name→concat_ws(' ',
    medtech_rpt_title,
    medtech_rpt_desc,
    medtech_rpt_type_name)、
--            conclusion→medtech_ris_report_result.exam_result、interpretation→medtech_ris_report_result.exam_findings、
--            lake_modified_at→local_table_created_at::timestamp；报告-结果关联补 sys_soid。
--   报告状态过滤（长码）：只统计已发布（medtech_rpt_status = '436610'）；不再使用短码状态条件。
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   CI_FLAG              脑梗死：病案首页主要诊断（diagnosis_type_code = 957005）diagnosis_no LIKE 'I63%'
--   CI_NIHSS_FLAG        入院时 NIHSS 评估完成：入院记录/首次病程表单内 NIHSS 数据元存在有效数值
--   CI_NDIS_FLAG         非致残性脑梗死：NIHSS 数据元数值 0-3
--   CI_IVT_FLAG          静脉溶栓：有效住院医嘱项目内容命中替奈普酶/阿替普酶/瑞替普酶/rhPro-UK
--   CI_APT48_FLAG        入院 48 小时内抗血小板：抗血小板医嘱最早开始时间 <= 病案入院时间 + 48 小时
--   CI_NWLK_FLAG         不能自行行走：入院记录内下肢肌力数据元为 0-3 级
--   CI_NWLK_DVT48_FLAG   不能自行行走且住院期间 DVT 预防：命中低分子肝素类或气压治疗/抗血栓袜/弹力袜医嘱
--   CI_STATIN_FLAG       住院期间他汀类药物治疗：医嘱项目内容命中他汀类药品包
--   CI_AF_FLAG           合并房颤：其他诊断（957006）diagnosis_no LIKE 'I48%'
--   CI_AF_ACG_FLAG       住院期间抗凝：合并房颤且医嘱命中华法林/达比加群酯/利伐沙班/阿哌沙班/依度沙班
--   CI_VASC7_FLAG        住院 7 天内血管评价：颈部评价组与颅内评价组各有已发布/已审核报告，且报告发布时间 <= 入院时间 + 7 天
--   CI_SWLW_FLAG         吞咽功能筛查完成：病历表单标题或护理文书模板名称命中洼田/饮水试验/吞咽等关键词
--   CI_REHAB_FLAG        康复评估完成：病历表单标题或护理文书模板名称命中 mRS/Rankin/康复评定/ADL 等关键词
--   CI_DISAT_FLAG        出院时抗栓治疗：出院带药（cli_order_scenario_code = 399201295）含抗血小板或抗凝药物
--   CI_DISSTAT_FLAG      出院时他汀类治疗：出院带药含他汀类
--   CI_HTN_FLAG          合并高血压：其他诊断（957006）diagnosis_no 命中 I10/I11/I12/I13/I15
--   CI_HTN_AHTN_FLAG     出院时降压治疗：合并高血压且出院带药含降压药物
--   CI_DM_FLAG           合并糖尿病：其他诊断（957006）diagnosis_no 命中 E10-E14
--   CI_DM_ADM_FLAG       出院时降糖治疗：合并糖尿病且出院带药含降糖药物
--   CI_AF_DISACG_FLAG    出院时抗凝治疗：合并房颤且出院带药含抗凝药物
--   DEATH_FLAG           在院死亡：病案首页离院方式 discharge_type_code = 136924
-- ============================================================
-- 统计期说明: ODS_SQL 原文使用出院时间固定区间（2026-01-01 至 2027-01-01，部分行为 2026-10-01 起）。
-- 本抽取为增量取数，不在抽取阶段裁剪统计期，出院时间已落入 discharge_at，由 BI 按分析期汇总。
-- ============================================================
-- ============================================================
-- 时间锚点口径（本轮补齐，全部为现场已部署的 ODS 结构化字段）：
--   onset_at        发病时间    ods_win60.inp_patient_enc_diagnosis.onset_date（I63 诊断记录的最早发病时间）
--   arrival_at      到院时间    ods_win60.inpatient_encounter.inpat_registered_at，缺失依次回退 admitted_at、病案首页 admitted_at
--   ct_report_at    头颅 CT     public.medtech_ris_report.public_at（已发布或已审核头颅 CT 报告最早发布时间，替换 ods_win60.medtech_report.release_at）
--   lab_report_at   检验报告    public.medtech_lis_report.publish_at（带 LIS 结果明细的检验报告最早发布时间，替换 ods_win60.medtech_report.release_at）
--   punct_at        动脉穿刺    ods_win60.inp_surgical_plan.surgery_start_at（血管内治疗手术记录，作为穿刺时点）
--   reperf_at       再灌注      ods_win60.inp_surgical_plan.surgery_end_at（血管内治疗手术记录，作为再灌注完成时点）
--   mRS 90 天随访、90 天死亡   ods_sf.p_visit_record.remark（经 inpatient_encounter.biz_role_id 关联随访记录，出院后 180 天内）
-- 判定总则：发病时间缺失时，凡依赖发病时间窗口的 flag 一律输出否值 98176，不默认进入分子。
-- ============================================================
-- 本轮补齐口径的 flag（原为字符 0 占位，现按下述口径判定）：
--   ACI_FLAG             急性脑梗死：脑梗死主诊断且到院时间落在发病 24 小时内
--   ACI_EFFI_FLAG        急性脑梗死有效救治：急性脑梗死且完成静脉溶栓，或完成血管内治疗并造影提示再通
--   CI_24HED_CT30M_FLAG  发病 24 小时内到院且头颅 CT 报告发布时间不晚于到院后 30 分钟
--   CI_24HED_HCCT_FLAG   发病 24 小时内到院且住院期间存在已发布头颅 CT 报告
--   CI_24HED_LAB45M_FLAG 发病 24 小时内到院且检验报告发布时间不晚于到院后 45 分钟
--   CI_24HED_HLAB_FLAG   发病 24 小时内到院且住院期间存在已发布检验报告
--   CI_45H_FLAG          到院时间落在发病 4.5 小时内
--   CI_45H_IVT_FLAG      发病 4.5 小时内到院且住院期间完成静脉溶栓
--   CI_6H_FLAG           到院时间落在发病 6 小时内
--   CI_6H_REPERF_FLAG    发病 6 小时内到院且完成再灌注治疗（静脉溶栓或血管内治疗）
--   ACI_6H_FLAG          急性脑梗死且到院时间落在发病 6 小时内
--   ACI_6H_REPERF_FLAG   急性脑梗死发病 6 小时内到院且完成再灌注治疗
--   CI_IVT_DNT60_FLAG    静脉溶栓且首次给药执行时间不晚于到院后 60 分钟
--   CI_6H_ALVO_FLAG      发病 6 小时内到院且影像报告结论提示前循环大血管闭塞
--   CI_6H_ALVO_EVT_FLAG  上述人群且完成血管内治疗
--   CI_NDIS_DAPT_FLAG    非致残性脑梗死且阿司匹林与氯吡格雷或替格瑞洛两类抗血小板起始时间均在发病 24 小时内
--   CI_24HADM_FLAG       到院时间落在发病 24 小时内
--   CI_24HEVT_FLAG       发病 24 小时内到院且完成血管内治疗
--   CI_24HEVT_PIMG_FLAG  上述人群且术前完成头颅 CT 或颅内血管影像评估
--   CI_24HEVT_DPT90_FLAG 完成血管内治疗且手术记录开始时间不晚于到院后 90 分钟
--   CI_24HEVT_PRT60_FLAG 完成血管内治疗且手术结束时间不晚于开始时间后 60 分钟
--   CI_24HEVT_RECAN_FLAG 完成血管内治疗且脑血管造影报告结论提示 mTICI 2b 至 3 级或再通
--   CI_24HEVT_NEOEM_FLAG 完成血管内治疗且造影或病程文本提示新发部位栓塞
--   CI_24HEVT_SICH_FLAG  完成血管内治疗且术后影像结论提示颅内出血或出血转化
--   CI_24HEVT_DTH_FLAG   完成血管内治疗且离院方式为死亡
--   CI_24HEVT_MRS90_FLAG 完成血管内治疗且出院后随访存在 mRS 评分
--   CI_24HEVT_MRS02_FLAG 完成血管内治疗且随访 mRS 评分不高于 2 分
--   CI_24HEVT_DTH90_FLAG 完成血管内治疗且在院死亡或随访提示死亡
-- 口径限制：到院时间取住院登记时间或入院时间，未区分急诊分诊节点；
-- 血管内治疗的动脉穿刺与再灌注时间取介入手术记录的开始与结束时间，现场无独立穿刺与再灌注节点字段。
-- ============================================================
-- UNMAPPED_FIELDS：下列目标列本轮不写入（目标列允许为空），缺口与原因见同目录覆盖说明：
--   ONSET_AT、ARRIVAL_AT、LAB_REPORT_AT、ARTERY_PUNCT_AT、REPERFUSION_AT
--     已在脚本内作为 flag 判定锚点取数（见时间锚点口径），但目标列本轮不落，需业务确认是否补写
--   EM_VISIT_AT
--     需急诊分诊或急诊就诊节点，现场未纳入取数
--   REPERF_TYPE_NAME
--     需再灌注方式结构化字段，现场无对应来源
--   MTICI_GRADE
--     需手麻系统介入手术记录脑血管造影 mTICI 分级，ODS_SQL 未指定该来源
--   SURG_START_AT、SURG_END_AT、SURG_OPRT_CODE、SURG_OPRT_NO、SURG_OPRT_NAME、SURG_TYPE_CODE、SURG_TYPE_NO、SURG_TYPE_NAME
--     ODS_SQL 明确血管内治疗取住院有效执行医嘱而非病案手术表，手术字段本轮不落
--   MRS_90D_SCORE
--     已从随访记录文本解析 mRS 分值用于 flag 判定，目标列本轮不落，需业务确认是否补写
-- ============================================================
-- SOURCE_GAP / PENDING_CONFIRMATION：
-- 1. 抗凝药物 ODS_SQL 原文写“阿账沙班”，按药品通用名“阿哌沙班”落地；抗血小板 ODS_SQL 原文写“双嘧哒莫”，按“双嘧达莫”落地，
--    两处均为上游笔误，按正确药名生成以免漏检，需业务确认。
-- 2. CI_NWLK_FLAG 现场肌力数据元取值域为罗马数字分级（如“Ⅴ级”），ODS_SQL 原正则仅匹配 ASCII 0-3，
--    本脚本改为数值 0-3 或罗马数字 Ⅰ/Ⅱ/Ⅲ 的等价分级匹配，避免全部漏检。
-- 3. CI_NWLK_DVT48_FLAG 的 DVT 预防医嘱，ODS_SQL 未限定 48 小时窗口，本脚本沿用不限定窗口，按指标名称口径收紧需业务确认。
-- 4. 病案首页族表无就诊类型字段，ENCOUNTER_TYPE_* 按专业规则以 encounter_id 回连 ods_win60.inpatient_encounter 补齐，仅作描述字段。
-- 5. 住院主治医师按模板附录规则取 inpatient_participant（1000096）+ employee_info，未直接取病案首页 attending_doct 字段。
-- 6. 发病时间、检验报告时间、介入手术节点与 90 天随访为 ODS_SQL 未指定来源的补充取数，按现场已部署结构落地：
--    发病时间取 ods_win60.inp_patient_enc_diagnosis.onset_date，检验报告取 public.medtech_lis_report 并限定存在 LIS 结果明细，
--    介入手术节点取 ods_win60.inp_surgical_plan 的 surgery_start_at 与 surgery_end_at，90 天随访取 ods_sf.p_visit_record.remark 文本，
--    上述来源需业务确认后固化。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_main;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_main
(
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_main
(
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
encounter_id,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
u.source_mahp_dmts_id,
u.source_encounter_id,
u.source_hospital_soid,
u.encounter_id,
u.hospital_soid,
u.hosp_scope_soid,
u.sys_soid
FROM (
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON m.mahp_dmts_id = d.mahp_dmts_id
AND m.hospital_soid = d.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.encounter_id = es.encounter_id
AND m.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.chart_main cm
ON m.encounter_id = cm.encounter_id
AND m.hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR tpl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)
WHERE
mr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_lis_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)
WHERE
mr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
ON m.mahp_dmts_id = pt.mahp_dmts_id
AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
pt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_participant par
ON m.encounter_id = par.encounter_id
AND m.hospital_soid = par.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON par.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
par.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
ON ie.biz_role_id = vr.biz_patid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis ipd
ON m.encounter_id = ipd.encounter_id
AND m.hospital_soid = ipd.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ipd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_surgical_plan ip
ON m.encounter_id = ip.encounter_id
AND m.hospital_soid = ip.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) u;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_main_key
ON tmp.tmp_neu_qctag_inp_ci_main
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_01_base;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_01_base
(
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
admit_at timestamp,
arrival_at timestamp,
discharge_at timestamp,
discharge_type_code varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
lake_modified_at timestamp,
created_at timestamp,
modified_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_01_base
(
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
arrival_at,
discharge_at,
discharge_type_code,
hospital_area_id,
hospital_area_no,
hospital_soid,
hosp_scope_soid,
sys_soid,
lake_modified_at,
created_at,
modified_at
)
SELECT
m.source_mahp_dmts_id,
m.source_encounter_id,
m.source_hospital_soid,
m.encounter_id,
CAST(ie.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
CAST(mm.person_id AS VARCHAR(64)) AS person_id,
mm.full_name AS full_name,
CAST(pt.birth_date AS DATE) AS birth_date,
CAST(pt.gender_code AS VARCHAR(64)) AS gender_code,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
mm.discharged_at AS record_at,
CAST(mm.discharged_dept_id AS VARCHAR(64)) AS dept_id,
mm.discharged_dept_no AS dept_no,
mm.discharged_dept_name AS dept_name,
mm.admitted_at AS admit_at,
COALESCE(ie.inpat_registered_at,
     ie.admitted_at,
     mm.admitted_at) AS arrival_at,
mm.discharged_at AS discharge_at,
CAST(mm.discharge_type_code AS VARCHAR(64)) AS discharge_type_code,
CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_id,
CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_no,
m.hospital_soid AS hospital_soid,
m.hosp_scope_soid AS hosp_scope_soid,
m.sys_soid AS sys_soid,
mm.lake_modified_at AS lake_modified_at,
COALESCE(mm.created_at,
     mm.lake_modified_at) AS created_at,
COALESCE(mm.modified_at,
     mm.lake_modified_at) AS modified_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
ON mm.mahp_dmts_id = pt.mahp_dmts_id
AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
COALESCE(mm.is_del,
     0) = 0
AND mm.mahp_status = 958566
AND mm.discharged_at IS NOT NULL
AND COALESCE(pt.is_del,
     0) = 0
AND COALESCE(ie.is_del,
     0) = 0
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_01_base_key
ON tmp.tmp_neu_qctag_inp_ci_01_base
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_02_diag;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_02_diag
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
diag_ci integer,
diag_af integer,
diag_htn integer,
diag_dm integer,
primary_diag_no varchar(64),
primary_diag_name varchar(128)
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_02_diag
(
source_mahp_dmts_id,
source_hospital_soid,
diag_ci,
diag_af,
diag_htn,
diag_dm,
primary_diag_no,
primary_diag_name
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
AND d.diagnosis_no LIKE 'I63%' 
THEN 1 
ELSE 0 
END) AS diag_ci,
MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no LIKE 'I48%' 
THEN 1 
ELSE 0 
END) AS diag_af,
MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no ~ '^(I10|I11|I12|I13|I15)' 
THEN 1 
ELSE 0 
END) AS diag_htn,
MAX(
CASE 
WHEN d.diagnosis_type_code = 957006 
AND d.diagnosis_no ~ '^(E10|E11|E12|E13|E14)' 
THEN 1 
ELSE 0 
END) AS diag_dm,
CAST(MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
THEN d.diagnosis_no 
END) AS VARCHAR(64)) AS primary_diag_no,
CAST(MAX(
CASE 
WHEN d.diagnosis_type_code = 957005 
THEN d.diagnosis_name 
END) AS VARCHAR(128)) AS primary_diag_name
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON m.source_mahp_dmts_id = d.mahp_dmts_id
AND m.source_hospital_soid = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_02_diag_key
ON tmp.tmp_neu_qctag_inp_ci_02_diag
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_03_order;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_03_order
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
ord_ivt integer,
ivt_drug_at timestamp,
ord_apt integer,
apt_min_start_at timestamp,
ord_statin integer,
ord_disat integer,
ord_disstat integer,
ord_htn_ahtn integer,
ord_dm_adm integer,
ord_af_acg integer,
ord_af_disacg integer,
ord_dvt48 integer,
asa_min_start_at timestamp,
p2y12_min_start_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_03_order
(
source_mahp_dmts_id,
source_hospital_soid,
ord_ivt,
ivt_drug_at,
ord_apt,
apt_min_start_at,
ord_statin,
ord_disat,
ord_disstat,
ord_htn_ahtn,
ord_dm_adm,
ord_af_acg,
ord_af_disacg,
ord_dvt48,
asa_min_start_at,
p2y12_min_start_at
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN 1 
ELSE 0 
END) AS ord_ivt,
MIN(
CASE 
WHEN oi.order_item_content ~* '替奈普酶|阿替普酶|瑞替普酶|rhPro-UK' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN co.first_exec_time 
END) AS ivt_drug_at,
MAX(
CASE 
WHEN oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN 1 
ELSE 0 
END) AS ord_apt,
MIN(
CASE 
WHEN oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN co.start_at 
END) AS apt_min_start_at,
MAX(
CASE 
WHEN oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀' 
AND COALESCE(co.cli_order_status,
     0) <> 98440 
THEN 1 
ELSE 0 
END) AS ord_statin,
MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND (oi.order_item_content ~* '阿司匹林|氯吡格雷|替格瑞洛|西洛他唑|吲哚布芬|双嘧达莫|阿昔单抗|替罗非班|依替非巴肽'
OR oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班')
THEN 1 
ELSE 0 
END) AS ord_disat,
MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
THEN 1 
ELSE 0 
END) AS ord_disstat,
MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '氨氯地平|左旋氨氯地平|硝苯地平|非洛地平|尼群地平|拉西地平|尼卡地平|依那普利|贝那普利|培哚普利|福辛普利|雷米普利|卡托普利|缬沙坦|氯沙坦|厄贝沙坦|替米沙坦|奥美沙坦|氢氯噻嗪|吲达帕胺|呋塞米|螺内酯|美托洛尔|比索洛尔|阿替洛尔|卡维地洛|拉贝洛尔|特拉唑嗪|多沙唑嗪|可乐定|乌拉地尔|硝酸甘油|缬沙坦氨氯地平|厄贝沙坦氢氯噻嗪|氯沙坦钾氢氯噻嗪|培哚普利氨氯地平|氨氯地平贝那普利|缬沙坦氢氯噻嗪|替米沙坦氢氯噻嗪'
THEN 1 
ELSE 0 
END) AS ord_htn_ahtn,
MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '二甲双胍|格华止|美迪康|迪化糖锭|格列美脲|格列齐特|格列吡嗪|格列喹酮|格列本脲|瑞格列奈|那格列奈|米格列奈|阿卡波糖|伏格列波糖|米格列醇|拜唐苹|卡博平|吡格列酮|罗格列酮|西格列汀|沙格列汀|维格列汀|利格列汀|阿格列汀|达格列净|恩格列净|卡格列净|艾托格列净|司美格鲁肽|利拉鲁肽|度拉糖肽|艾塞那肽|贝那鲁肽|洛塞那肽|胰岛素|诺和锐|诺和灵|诺和达|优泌乐|优泌林|来得时|长秀霖|诺和平'
THEN 1 
ELSE 0 
END) AS ord_dm_adm,
MAX(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
THEN 1 
ELSE 0 
END) AS ord_af_acg,
MAX(
CASE 
WHEN co.cli_order_scenario_code = 399201295 
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '华法林|达比加群酯|利伐沙班|阿哌沙班|依度沙班'
THEN 1 
ELSE 0 
END) AS ord_af_disacg,
MAX(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND (oi.order_item_content ~* '低分子量?肝素|依诺肝素|那屈肝素|达肝素|贝米肝素|肝素钙|肝素钠'
OR oi.order_item_content ~* '气压治疗|抗血栓袜|弹力袜')
THEN 1 
ELSE 0 
END) AS ord_dvt48,
MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '阿司匹林'
THEN co.start_at 
END) AS asa_min_start_at,
MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~* '氯吡格雷|替格瑞洛'
THEN co.start_at 
END) AS p2y12_min_start_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_03_order_key
ON tmp.tmp_neu_qctag_inp_ci_03_order
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_04_vasc;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_04_vasc
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
neck_report_at timestamp,
intra_report_at timestamp,
has_alvo integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_04_vasc
(
source_mahp_dmts_id,
source_hospital_soid,
neck_report_at,
intra_report_at,
has_alvo
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND mr.medtech_rpt_status = '436610'
AND (oi.order_item_content ~* '颈.*(血管|动脉).*(超声|彩超|多普勒)'
OR oi.order_item_content ~* '颈.*(CTA|CT.*血管成像|CT.*显像)'
OR oi.order_item_content ~* '颈.*(CE.*MRA|增强.*(MRA|磁共振.*血管)|磁共振.*血管.*增强)'
OR oi.order_item_content ~* '颈.*(DSA|减影|造影)')
THEN mr.public_at 
END) AS neck_report_at,
MIN(
CASE 
WHEN COALESCE(co.cli_order_status,
     0) <> 98440
AND mr.medtech_rpt_status = '436610'
AND (oi.order_item_content ~* 'TCD|经颅多普勒|脑血流图'
OR oi.order_item_content ~* '(颅|脑|头).*(CTA|CT.*血管成像|CT.*显像)'
OR oi.order_item_content ~* '(颅|脑|头).*(MRA|磁共振.*血管)'
OR oi.order_item_content ~* '(颅|脑|头).*(DSA|减影|造影)')
THEN mr.public_at 
END) AS intra_report_at,
MAX(
CASE 
WHEN mr.medtech_rpt_status = '436610'
AND COALESCE(mrr.exam_result,
     '') ~ '(颈内动脉|大脑中动脉|大脑前动脉|前循环|ICA|MCA|M1段|M2段)'
AND COALESCE(mrr.exam_result,
     '') ~ '(闭塞|狭窄|血栓形成|充盈缺损|未显影|显影中断)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除|不考虑)[^。；]{0,
    12}(闭塞|狭窄|血栓形成|充盈缺损)'
THEN 1 
ELSE 0 
END) AS has_alvo
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.medtech_ris_report mr
ON mr.cli_order_requisition_no = co.cli_order_requisition_no
AND mr.encounter_id = m.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
LEFT JOIN public.medtech_ris_report_result mrr
ON mr.medtech_rpt_id = mrr.medtech_rpt_id
AND mr.hospital_soid = mrr.hospital_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(mr.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_04_vasc_key
ON tmp.tmp_neu_qctag_inp_ci_04_vasc
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_05_emr;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_05_emr
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
emr_nihss integer,
nihss_score numeric(19,
     2),
emr_ndis integer,
emr_nwlk integer,
emr_swlw integer,
emr_rehab integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_05_emr
(
source_mahp_dmts_id,
source_hospital_soid,
emr_nihss,
nihss_score,
emr_ndis,
emr_nwlk,
emr_swlw,
emr_rehab
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
AND de.data_element_value_num IS NOT NULL
THEN 1 
ELSE 0 
END) AS emr_nihss,
MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
THEN de.data_element_value_num 
END) AS nihss_score,
MAX(
CASE 
WHEN (es.inp_emr_set_title LIKE '%入院记录%' 
OR es.inp_emr_set_title LIKE '%首次病程%')
AND de.inp_emr_data_element_name LIKE '%NIHSS%'
AND de.data_element_value_num >= 0
AND de.data_element_value_num <= 3
THEN 1 
ELSE 0 
END) AS emr_ndis,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '入院记录'
AND de.inp_emr_data_element_name LIKE '%下肢%肌力%'
AND (de.data_element_value_num >= 0 
AND de.data_element_value_num <= 3
OR de.data_element_value_desc ~ '^\s*(0|1|2|3|Ⅰ|Ⅱ|Ⅲ)\s*级?\s*$')
THEN 1 
ELSE 0 
END) AS emr_nwlk,
MAX(
CASE 
WHEN es.inp_emr_set_title ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
THEN 1 
ELSE 0 
END) AS emr_swlw,
MAX(
CASE 
WHEN UPPER(es.inp_emr_set_title) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
THEN 1 
ELSE 0 
END) AS emr_rehab
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(de.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_05_emr_key
ON tmp.tmp_neu_qctag_inp_ci_05_emr
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_06_chart;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_06_chart
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
chart_swlw integer,
chart_rehab integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_06_chart
(
source_mahp_dmts_id,
source_hospital_soid,
chart_swlw,
chart_rehab
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN tpl.chart_template_name ~* '洼田|饮水实[验试]|吞咽|Gugging|GUSS|CUSS|VFSS|FEES'
THEN 1 
ELSE 0 
END) AS chart_swlw,
MAX(
CASE 
WHEN UPPER(tpl.chart_template_name) ~* 'MRS|RANKIN|康复评定|康复评估|康复科专科评估|ADL'
THEN 1 
ELSE 0 
END) AS chart_rehab
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.chart_main cm
ON m.source_encounter_id = cm.encounter_id
AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
WHERE
COALESCE(cm.is_del,
     0) = 0
AND COALESCE(tpl.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_06_chart_key
ON tmp.tmp_neu_qctag_inp_ci_06_chart
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_07_ct;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_07_ct
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
ct_report_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_07_ct
(
source_mahp_dmts_id,
source_hospital_soid,
ct_report_at
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MIN(
CASE 
WHEN mr.medtech_rpt_status = '436610'
AND concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~* '头颅|颅脑'
AND concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~* 'CT'
THEN mr.public_at 
END) AS ct_report_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN public.medtech_ris_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_07_ct_key
ON tmp.tmp_neu_qctag_inp_ci_07_ct
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_08_doctor;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_08_doctor
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
attending_doctor_id varchar(64),
attending_doctor_no varchar(64),
attending_doctor_name varchar(128)
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_08_doctor
(
source_mahp_dmts_id,
source_hospital_soid,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
CAST(MAX(par.employee_id) AS VARCHAR(64)) AS attending_doctor_id,
CAST(MAX(emp.employee_no) AS VARCHAR(64)) AS attending_doctor_no,
CAST(MAX(emp.employee_name) AS VARCHAR(128)) AS attending_doctor_name
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_participant par
ON m.source_encounter_id = par.encounter_id
AND m.source_hospital_soid = par.hospital_soid
LEFT JOIN ods_win60.employee_info emp
ON par.employee_id = emp.employee_id
WHERE
COALESCE(par.is_del,
     0) = 0
AND par.inpat_participant_type_code = 1000096
AND COALESCE(emp.is_del,
     0) = 0
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_08_doctor_key
ON tmp.tmp_neu_qctag_inp_ci_08_doctor
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_09_onset;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_09_onset
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
onset_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_09_onset
(
source_mahp_dmts_id,
source_hospital_soid,
onset_at
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MIN(d.onset_date) AS onset_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ci_01_base b
ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON b.source_encounter_id = d.encounter_id
AND b.source_hospital_soid = d.hospital_soid
WHERE
COALESCE(d.is_del,
     0) = 0
AND d.onset_date IS NOT NULL
AND d.diagnosis_no LIKE 'I63%'
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_09_onset_key
ON tmp.tmp_neu_qctag_inp_ci_09_onset
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_10_lab;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_10_lab
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
lab_report_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_10_lab
(
source_mahp_dmts_id,
source_hospital_soid,
lab_report_at
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MIN(mr.publish_at) AS lab_report_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN public.medtech_lis_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
AND mr.medtech_rpt_status = '436610'
AND mr.publish_at IS NOT NULL
AND EXISTS
(
SELECT 1
FROM public.medtech_lis_report_result lr
WHERE
lr.medtech_rpt_id = mr.medtech_rpt_id
AND mr.hospital_soid = lr.hospital_soid
AND COALESCE(lr.is_del,
     0) = 0
)
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_10_lab_key
ON tmp.tmp_neu_qctag_inp_ci_10_lab
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_11_evt;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_11_evt
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
punct_at timestamp,
reperf_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_11_evt
(
source_mahp_dmts_id,
source_hospital_soid,
punct_at,
reperf_at
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MIN(ip.surgery_start_at) AS punct_at,
MIN(ip.surgery_end_at) AS reperf_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
INNER JOIN ods_win60.inp_surgical_plan ip
ON oi.cli_order_item_id = ip.cli_order_item_id
AND oi.hospital_soid = ip.hospital_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(ip.is_del,
     0) = 0
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND oi.order_item_content ~ '(取栓|血管内治疗|机械取栓|支架取栓|导管抽吸|血栓抽吸|导管碎栓|动脉溶栓|动脉内溶栓)'
AND COALESCE(ip.surgery_start_at,
     ip.planned_surgery_at) IS NOT NULL
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_11_evt_key
ON tmp.tmp_neu_qctag_inp_ci_11_evt
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_12_evt_rpt;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_12_evt_rpt
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
has_recan integer,
has_neoem integer,
has_neoem_desc integer,
has_sich integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_12_evt_rpt
(
source_mahp_dmts_id,
source_hospital_soid,
has_recan,
has_neoem,
has_neoem_desc,
has_sich
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN (COALESCE(mrr.exam_result,
     '') ~* 'mTICI[^0-9]{0,
    6}(2b|2c|3)|TICI[^0-9]{0,
    6}(2b|2c|3)'
OR COALESCE(mrr.exam_result,
     '') ~ '(血管再通|血流恢复|再灌注成功|完全再通|部分再通)')
AND COALESCE(mrr.exam_result,
     '') !~ '(未见再通|未再通|再通失败|血管未通|血流未恢复|无再通)'
THEN 1 
ELSE 0 
END) AS has_recan,
MAX(
CASE 
WHEN COALESCE(mrr.exam_result,
     '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞|栓子逃逸)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,
    12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
THEN 1 
ELSE 0 
END) AS has_neoem,
MAX(
CASE 
WHEN COALESCE(mrr.exam_findings,
     '') ~ '(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
AND COALESCE(mrr.exam_findings,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,
    12}(新发部位栓塞|新发栓塞|异位栓塞|远端栓塞|继发栓塞)'
THEN 1 
ELSE 0 
END) AS has_neoem_desc,
MAX(
CASE 
WHEN concat_ws(' ',
     mr.medtech_rpt_title,
     mr.medtech_rpt_desc,
     mr.medtech_rpt_type_name) ~ '(CT|MRI|磁共振|头颅|颅脑)'
AND COALESCE(mrr.exam_result,
     '') ~ '(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
AND COALESCE(mrr.exam_result,
     '') !~ '(未见|无|未|否认|排除)[^。；]{0,
    12}(颅内出血|脑出血|出血转化|蛛网膜下腔出血|颅内血肿|硬膜下血肿|硬膜外血肿)'
AND (evt.punct_at IS NULL 
OR mr.public_at >= evt.punct_at)
THEN 1 
ELSE 0 
END) AS has_sich
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN public.medtech_ris_report mr
ON m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
LEFT JOIN public.medtech_ris_report_result mrr
ON mr.medtech_rpt_id = mrr.medtech_rpt_id
AND mr.hospital_soid = mrr.hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_11_evt evt
ON m.source_mahp_dmts_id = evt.source_mahp_dmts_id
AND m.source_hospital_soid = evt.source_hospital_soid
WHERE
COALESCE(mr.is_del,
     0) = 0
AND mr.medtech_rpt_status = '436610'
AND mr.public_at IS NOT NULL
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_12_evt_rpt_key
ON tmp.tmp_neu_qctag_inp_ci_12_evt_rpt
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_13_fu;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_13_fu
(
source_mahp_dmts_id numeric,
source_hospital_soid numeric,
mrs_90d_score numeric,
fu_death integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_13_fu
(
source_mahp_dmts_id,
source_hospital_soid,
mrs_90d_score,
fu_death
)
SELECT
m.source_mahp_dmts_id,
m.source_hospital_soid,
MAX(CAST(NULLIF(SUBSTRING(COALESCE(vr.remark,
     '') 
FROM 'mRS[^0-9]{0,
    12}([0-6])'),
     '') AS numeric)) AS mrs_90d_score,
MAX(
CASE 
WHEN COALESCE(vr.remark,
     '') ~ '(死亡|病故|去世|已故)'
AND COALESCE(vr.remark,
     '') !~ '(否认|未|无)(死亡|病故|去世)'
THEN 1 
ELSE 0 
END) AS fu_death
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ci_01_base b
ON m.source_mahp_dmts_id = b.source_mahp_dmts_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON b.source_encounter_id = ie.encounter_id
AND b.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_record vr
ON ie.biz_role_id = vr.biz_patid
WHERE
COALESCE(ie.is_del,
     0) = 0
AND COALESCE(vr.is_delete,
     0) = 0
AND vr.visit_date IS NOT NULL
AND b.discharge_at IS NOT NULL
AND vr.visit_date >= b.discharge_at
AND vr.visit_date <= b.discharge_at + INTERVAL '180 day'
GROUP BY
m.source_mahp_dmts_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_13_fu_key
ON tmp.tmp_neu_qctag_inp_ci_13_fu
(
source_mahp_dmts_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_99_final;
CREATE TABLE tmp.tmp_neu_qctag_inp_ci_99_final
(
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
attending_doctor_id varchar(64),
attending_doctor_no varchar(64),
attending_doctor_name varchar(128),
primary_diag_no varchar(64),
primary_diag_name varchar(128),
ci_flag varchar(8),
aci_flag varchar(8),
aci_effi_flag varchar(8),
admit_at timestamp,
discharge_at timestamp,
ct_report_at timestamp,
ivt_drug_at timestamp,
nihss_score numeric,
ci_nihss_flag varchar(8),
ci_24hed_ct30m_flag varchar(8),
ci_24hed_hcct_flag varchar(8),
ci_24hed_lab45m_flag varchar(8),
ci_24hed_hlab_flag varchar(8),
ci_45h_ivt_flag varchar(8),
ci_45h_flag varchar(8),
ci_6h_flag varchar(8),
ci_6h_reperf_flag varchar(8),
aci_6h_flag varchar(8),
aci_6h_reperf_flag varchar(8),
ci_ivt_dnt60_flag varchar(8),
ci_ivt_flag varchar(8),
ci_6h_alvo_evt_flag varchar(8),
ci_6h_alvo_flag varchar(8),
ci_ndis_flag varchar(8),
ci_ndis_dapt_flag varchar(8),
ci_apt48_flag varchar(8),
ci_nwlk_dvt48_flag varchar(8),
ci_nwlk_flag varchar(8),
ci_statin_flag varchar(8),
ci_af_acg_flag varchar(8),
ci_af_flag varchar(8),
ci_vasc7_flag varchar(8),
ci_swlw_flag varchar(8),
ci_rehab_flag varchar(8),
ci_24hadm_flag varchar(8),
ci_24hevt_flag varchar(8),
ci_24hevt_pimg_flag varchar(8),
ci_24hevt_dpt90_flag varchar(8),
ci_24hevt_prt60_flag varchar(8),
ci_24hevt_recan_flag varchar(8),
ci_24hevt_neoem_flag varchar(8),
ci_24hevt_sich_flag varchar(8),
ci_24hevt_dth_flag varchar(8),
death_flag varchar(8),
death_at timestamp,
ci_htn_flag varchar(8),
ci_dm_flag varchar(8),
ci_disat_flag varchar(8),
ci_disstat_flag varchar(8),
ci_htn_ahtn_flag varchar(8),
ci_dm_adm_flag varchar(8),
ci_af_disacg_flag varchar(8),
ci_24hevt_mrs90_flag varchar(8),
ci_24hevt_mrs02_flag varchar(8),
ci_24hevt_dth90_flag varchar(8),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_ci_99_final
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
primary_diag_no,
primary_diag_name,
ci_flag,
aci_flag,
aci_effi_flag,
admit_at,
discharge_at,
ct_report_at,
ivt_drug_at,
nihss_score,
ci_nihss_flag,
ci_24hed_ct30m_flag,
ci_24hed_hcct_flag,
ci_24hed_lab45m_flag,
ci_24hed_hlab_flag,
ci_45h_ivt_flag,
ci_45h_flag,
ci_6h_flag,
ci_6h_reperf_flag,
aci_6h_flag,
aci_6h_reperf_flag,
ci_ivt_dnt60_flag,
ci_ivt_flag,
ci_6h_alvo_evt_flag,
ci_6h_alvo_flag,
ci_ndis_flag,
ci_ndis_dapt_flag,
ci_apt48_flag,
ci_nwlk_dvt48_flag,
ci_nwlk_flag,
ci_statin_flag,
ci_af_acg_flag,
ci_af_flag,
ci_vasc7_flag,
ci_swlw_flag,
ci_rehab_flag,
ci_24hadm_flag,
ci_24hevt_flag,
ci_24hevt_pimg_flag,
ci_24hevt_dpt90_flag,
ci_24hevt_prt60_flag,
ci_24hevt_recan_flag,
ci_24hevt_neoem_flag,
ci_24hevt_sich_flag,
ci_24hevt_dth_flag,
death_flag,
death_at,
ci_htn_flag,
ci_dm_flag,
ci_disat_flag,
ci_disstat_flag,
ci_htn_ahtn_flag,
ci_dm_adm_flag,
ci_af_disacg_flag,
ci_24hevt_mrs90_flag,
ci_24hevt_mrs02_flag,
ci_24hevt_dth90_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
b.encounter_type_no AS encounter_type_no,
b.encounter_type_name AS encounter_type_name,
b.person_id AS person_id,
b.full_name AS full_name,
b.birth_date AS birth_date,
b.gender_code AS gender_code,
b.gender_no AS gender_no,
b.gender_name AS gender_name,
b.record_at AS record_at,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
dr.attending_doctor_id AS attending_doctor_id,
dr.attending_doctor_no AS attending_doctor_no,
dr.attending_doctor_name AS attending_doctor_name,
d.primary_diag_no AS primary_diag_no,
d.primary_diag_name AS primary_diag_name,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS aci_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1
OR (evt.punct_at IS NOT NULL 
AND COALESCE(rpt.has_recan,
     0) = 1))
THEN '98175' 
ELSE '98176' 
END AS aci_effi_flag,
b.admit_at AS admit_at,
b.discharge_at AS discharge_at,
ct.ct_report_at AS ct_report_at,
od.ivt_drug_at AS ivt_drug_at,
e.nihss_score AS nihss_score,
CASE 
WHEN COALESCE(e.emr_nihss,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_nihss_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND ct.ct_report_at IS NOT NULL
AND ct.ct_report_at >= b.arrival_at
AND ct.ct_report_at <= b.arrival_at + INTERVAL '30 minutes'
THEN '98175' 
ELSE '98176' 
END AS ci_24hed_ct30m_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND ct.ct_report_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS ci_24hed_hcct_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND lab.lab_report_at IS NOT NULL
AND lab.lab_report_at >= b.arrival_at
AND lab.lab_report_at <= b.arrival_at + INTERVAL '45 minutes'
THEN '98175' 
ELSE '98176' 
END AS ci_24hed_lab45m_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND lab.lab_report_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS ci_24hed_hlab_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
AND COALESCE(od.ord_ivt,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS ci_45h_ivt_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '4.5 hours'
THEN '98175' 
ELSE '98176' 
END AS ci_45h_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
THEN '98175' 
ELSE '98176' 
END AS ci_6h_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1 
OR evt.punct_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS ci_6h_reperf_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
THEN '98175' 
ELSE '98176' 
END AS aci_6h_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND (COALESCE(od.ord_ivt,
     0) = 1 
OR evt.punct_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS aci_6h_reperf_flag,
CASE 
WHEN COALESCE(od.ord_ivt,
     0) = 1
AND od.ivt_drug_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND od.ivt_drug_at >= b.arrival_at
AND od.ivt_drug_at <= b.arrival_at + INTERVAL '60 minutes'
THEN '98175' 
ELSE '98176' 
END AS ci_ivt_dnt60_flag,
CASE 
WHEN COALESCE(od.ord_ivt,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_ivt_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND COALESCE(vs.has_alvo,
     0) = 1
AND evt.punct_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS ci_6h_alvo_evt_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '6 hour'
AND COALESCE(vs.has_alvo,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS ci_6h_alvo_flag,
CASE 
WHEN COALESCE(e.emr_ndis,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_ndis_flag,
CASE 
WHEN COALESCE(e.emr_ndis,
     0) = 1
AND ons.onset_at IS NOT NULL
AND od.asa_min_start_at IS NOT NULL
AND od.p2y12_min_start_at IS NOT NULL
AND GREATEST(od.asa_min_start_at,
     od.p2y12_min_start_at) >= ons.onset_at
AND GREATEST(od.asa_min_start_at,
     od.p2y12_min_start_at) <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS ci_ndis_dapt_flag,
CASE 
WHEN b.admit_at IS NOT NULL 
AND od.apt_min_start_at IS NOT NULL 
AND od.apt_min_start_at <= b.admit_at + INTERVAL '48 hour' 
THEN '98175' 
ELSE '98176' 
END AS ci_apt48_flag,
CASE 
WHEN COALESCE(e.emr_nwlk,
     0) = 1 
AND COALESCE(od.ord_dvt48,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_nwlk_dvt48_flag,
CASE 
WHEN COALESCE(e.emr_nwlk,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_nwlk_flag,
CASE 
WHEN COALESCE(od.ord_statin,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_statin_flag,
CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
AND COALESCE(od.ord_af_acg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_af_acg_flag,
CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_af_flag,
CASE 
WHEN b.admit_at IS NOT NULL 
AND vs.neck_report_at IS NOT NULL 
AND vs.intra_report_at IS NOT NULL 
AND vs.neck_report_at <= b.admit_at + INTERVAL '7 day' 
AND vs.intra_report_at <= b.admit_at + INTERVAL '7 day' 
THEN '98175' 
ELSE '98176' 
END AS ci_vasc7_flag,
CASE 
WHEN COALESCE(e.emr_swlw,
     0) = 1 
OR COALESCE(c.chart_swlw,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_swlw_flag,
CASE 
WHEN COALESCE(e.emr_rehab,
     0) = 1 
OR COALESCE(c.chart_rehab,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_rehab_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
THEN '98175' 
ELSE '98176' 
END AS ci_24hadm_flag,
CASE 
WHEN COALESCE(d.diag_ci,
     0) = 1
AND ons.onset_at IS NOT NULL
AND b.arrival_at >= ons.onset_at
AND b.arrival_at <= ons.onset_at + INTERVAL '24 hour'
AND evt.punct_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND (ct.ct_report_at IS NOT NULL
OR vs.intra_report_at IS NOT NULL
OR vs.neck_report_at IS NOT NULL)
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_pimg_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND b.arrival_at IS NOT NULL
AND evt.punct_at >= b.arrival_at
AND evt.punct_at <= b.arrival_at + INTERVAL '90 minutes'
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_dpt90_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND evt.reperf_at IS NOT NULL
AND evt.reperf_at >= evt.punct_at
AND evt.reperf_at <= evt.punct_at + INTERVAL '60 minutes'
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_prt60_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND COALESCE(rpt.has_recan,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_recan_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND (COALESCE(rpt.has_neoem,
     0) = 1 
OR COALESCE(rpt.has_neoem_desc,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_neoem_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND COALESCE(rpt.has_sich,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_sich_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND b.discharge_type_code = '136924'
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_dth_flag,
CASE 
WHEN b.discharge_type_code = '136924' 
THEN '98175' 
ELSE '98176' 
END AS death_flag,
CASE 
WHEN b.discharge_type_code = '136924' 
THEN b.discharge_at 
END AS death_at,
CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_htn_flag,
CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_dm_flag,
CASE 
WHEN COALESCE(od.ord_disat,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_disat_flag,
CASE 
WHEN COALESCE(od.ord_disstat,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_disstat_flag,
CASE 
WHEN COALESCE(d.diag_htn,
     0) = 1 
AND COALESCE(od.ord_htn_ahtn,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_htn_ahtn_flag,
CASE 
WHEN COALESCE(d.diag_dm,
     0) = 1 
AND COALESCE(od.ord_dm_adm,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_dm_adm_flag,
CASE 
WHEN COALESCE(d.diag_af,
     0) = 1 
AND COALESCE(od.ord_af_disacg,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ci_af_disacg_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND f90.mrs_90d_score IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_mrs90_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND f90.mrs_90d_score IS NOT NULL
AND f90.mrs_90d_score <= 2
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_mrs02_flag,
CASE 
WHEN evt.punct_at IS NOT NULL
AND (b.discharge_type_code = '136924' 
OR COALESCE(f90.fu_death,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS ci_24hevt_dth90_flag,
'1' AS current_status,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
0 AS is_del,
b.created_at AS created_at,
COALESCE(b.modified_at,
     b.created_at) AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(b.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_neu_qctag_inp_ci_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_02_diag d
ON b.source_mahp_dmts_id = d.source_mahp_dmts_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_03_order od
ON b.source_mahp_dmts_id = od.source_mahp_dmts_id
AND b.source_hospital_soid = od.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_04_vasc vs
ON b.source_mahp_dmts_id = vs.source_mahp_dmts_id
AND b.source_hospital_soid = vs.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_05_emr e
ON b.source_mahp_dmts_id = e.source_mahp_dmts_id
AND b.source_hospital_soid = e.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_06_chart c
ON b.source_mahp_dmts_id = c.source_mahp_dmts_id
AND b.source_hospital_soid = c.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_07_ct ct
ON b.source_mahp_dmts_id = ct.source_mahp_dmts_id
AND b.source_hospital_soid = ct.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_08_doctor dr
ON b.source_mahp_dmts_id = dr.source_mahp_dmts_id
AND b.source_hospital_soid = dr.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_09_onset ons
ON b.source_mahp_dmts_id = ons.source_mahp_dmts_id
AND b.source_hospital_soid = ons.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_10_lab lab
ON b.source_mahp_dmts_id = lab.source_mahp_dmts_id
AND b.source_hospital_soid = lab.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_11_evt evt
ON b.source_mahp_dmts_id = evt.source_mahp_dmts_id
AND b.source_hospital_soid = evt.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_12_evt_rpt rpt
ON b.source_mahp_dmts_id = rpt.source_mahp_dmts_id
AND b.source_hospital_soid = rpt.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_13_fu f90
ON b.source_mahp_dmts_id = f90.source_mahp_dmts_id
AND b.source_hospital_soid = f90.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_ci_99_final_key
ON tmp.tmp_neu_qctag_inp_ci_99_final
(
encounter_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.NEU_QCTAG_INP_CI t
USING tmp.tmp_neu_qctag_inp_ci_main m
WHERE
t.encounter_id = m.encounter_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.NEU_QCTAG_INP_CI
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
primary_diag_no,
primary_diag_name,
ci_flag,
aci_flag,
aci_effi_flag,
admit_at,
discharge_at,
ct_report_at,
ivt_drug_at,
nihss_score,
ci_nihss_flag,
ci_24hed_ct30m_flag,
ci_24hed_hcct_flag,
ci_24hed_lab45m_flag,
ci_24hed_hlab_flag,
ci_45h_ivt_flag,
ci_45h_flag,
ci_6h_flag,
ci_6h_reperf_flag,
aci_6h_flag,
aci_6h_reperf_flag,
ci_ivt_dnt60_flag,
ci_ivt_flag,
ci_6h_alvo_evt_flag,
ci_6h_alvo_flag,
ci_ndis_flag,
ci_ndis_dapt_flag,
ci_apt48_flag,
ci_nwlk_dvt48_flag,
ci_nwlk_flag,
ci_statin_flag,
ci_af_acg_flag,
ci_af_flag,
ci_vasc7_flag,
ci_swlw_flag,
ci_rehab_flag,
ci_24hadm_flag,
ci_24hevt_flag,
ci_24hevt_pimg_flag,
ci_24hevt_dpt90_flag,
ci_24hevt_prt60_flag,
ci_24hevt_recan_flag,
ci_24hevt_neoem_flag,
ci_24hevt_sich_flag,
ci_24hevt_dth_flag,
death_flag,
death_at,
ci_htn_flag,
ci_dm_flag,
ci_disat_flag,
ci_disstat_flag,
ci_htn_ahtn_flag,
ci_dm_adm_flag,
ci_af_disacg_flag,
ci_24hevt_mrs90_flag,
ci_24hevt_mrs02_flag,
ci_24hevt_dth90_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.encounter_id AS encounter_id,
     -- 就诊标识，取病案首页住院就诊标识
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码，值域 97746，取住院就诊表
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编码，取公共值域 value_no
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称，取公共值域 value_desc
f.person_id AS person_id,
     -- 个人信息标识，取病案首页
f.full_name AS full_name,
     -- 姓名，取病案首页
f.birth_date AS birth_date,
     -- 出生日期，取病案患者表
f.gender_code AS gender_code,
     -- 性别代码，值域 12535，取病案患者表
f.gender_no AS gender_no,
     -- 性别编码，取公共值域 value_no
f.gender_name AS gender_name,
     -- 性别名称，取公共值域 value_desc
f.record_at AS record_at,
     -- 记录时间，取病案出院时间
f.dept_id AS dept_id,
     -- 科室标识，取病案出院科室
f.dept_no AS dept_no,
     -- 科室编码，取病案出院科室
f.dept_name AS dept_name,
     -- 科室名称，取病案出院科室
f.attending_doctor_id AS attending_doctor_id,
     -- 住院主治医师标识，取住院参加人员 employee_id（类型 1000096）
f.attending_doctor_no AS attending_doctor_no,
     -- 住院主治医师工号，取员工字典 employee_no
f.attending_doctor_name AS attending_doctor_name,
     -- 住院主治医师姓名，取员工字典 employee_name
f.primary_diag_no AS primary_diag_no,
     -- 主要诊断编码，取病案首页主要诊断（诊断类型 957005）
f.primary_diag_name AS primary_diag_name,
     -- 主要诊断名称，取病案首页主要诊断（诊断类型 957005）
f.ci_flag AS ci_flag,
     -- 脑梗死标志，主要诊断 I63，98175=是，98176=否
f.aci_flag AS aci_flag,
     -- 急性脑梗死标志，发病 24 小时内到院，98175=是，98176=否
f.aci_effi_flag AS aci_effi_flag,
     -- 急性脑梗死有效救治标志，完成溶栓或血管内治疗并造影提示再通，98175=是，98176=否
f.admit_at AS admit_at,
     -- 入院时间，取病案首页入院时间
f.discharge_at AS discharge_at,
     -- 出院时间，取病案首页出院时间
f.ct_report_at AS ct_report_at,
     -- 头颅 CT 报告发布时间，取已发布或已审核头颅 CT 检查报告最早发布时间
f.ivt_drug_at AS ivt_drug_at,
     -- 静脉溶栓给药时间，取溶栓医嘱首次执行时间
f.nihss_score AS nihss_score,
     -- NIHSS 评分，取入院记录或首次病程 NIHSS 数据元数值
f.ci_nihss_flag AS ci_nihss_flag,
     -- 入院时 NIHSS 评估完成标志，98175=是，98176=否
f.ci_24hed_ct30m_flag AS ci_24hed_ct30m_flag,
     -- 发病 24 小时内到院且到院后 30 分钟内头颅 CT 报告发布标志，98175=是，98176=否
f.ci_24hed_hcct_flag AS ci_24hed_hcct_flag,
     -- 发病 24 小时内到院且行头颅 CT 检查标志，98175=是，98176=否
f.ci_24hed_lab45m_flag AS ci_24hed_lab45m_flag,
     -- 发病 24 小时内到院且到院后 45 分钟内检验报告发布标志，98175=是，98176=否
f.ci_24hed_hlab_flag AS ci_24hed_hlab_flag,
     -- 发病 24 小时内到院且行实验室检查标志，98175=是，98176=否
f.ci_45h_ivt_flag AS ci_45h_ivt_flag,
     -- 发病 4.5 小时内到院且完成静脉溶栓标志，98175=是，98176=否
f.ci_45h_flag AS ci_45h_flag,
     -- 发病 4.5 小时内到院标志，98175=是，98176=否
f.ci_6h_flag AS ci_6h_flag,
     -- 发病 6 小时内到院标志，98175=是，98176=否
f.ci_6h_reperf_flag AS ci_6h_reperf_flag,
     -- 发病 6 小时内到院且完成再灌注治疗标志，98175=是，98176=否
f.aci_6h_flag AS aci_6h_flag,
     -- 急性脑梗死发病 6 小时内到院标志，98175=是，98176=否
f.aci_6h_reperf_flag AS aci_6h_reperf_flag,
     -- 急性脑梗死发病 6 小时内到院且完成再灌注标志，98175=是，98176=否
f.ci_ivt_dnt60_flag AS ci_ivt_dnt60_flag,
     -- 静脉溶栓到院到给药时间小于 60 分钟标志，98175=是，98176=否
f.ci_ivt_flag AS ci_ivt_flag,
     -- 静脉溶栓治疗标志，医嘱命中溶栓药品包，98175=是，98176=否
f.ci_6h_alvo_evt_flag AS ci_6h_alvo_evt_flag,
     -- 发病 6 小时内前循环大血管闭塞行血管内治疗标志，98175=是，98176=否
f.ci_6h_alvo_flag AS ci_6h_alvo_flag,
     -- 发病 6 小时内到院且影像提示前循环大血管闭塞标志，98175=是，98176=否
f.ci_ndis_flag AS ci_ndis_flag,
     -- 非致残性脑梗死标志，NIHSS 0至3分，98175=是，98176=否
f.ci_ndis_dapt_flag AS ci_ndis_dapt_flag,
     -- 非致残性脑梗死发病 24 小时内双重强化抗血小板治疗标志，98175=是，98176=否
f.ci_apt48_flag AS ci_apt48_flag,
     -- 入院48小时内抗血小板药物治疗标志，98175=是，98176=否
f.ci_nwlk_dvt48_flag AS ci_nwlk_dvt48_flag,
     -- 不能自行行走且入院48小时内 DVT 预防标志，98175=是，98176=否
f.ci_nwlk_flag AS ci_nwlk_flag,
     -- 不能自行行走标志，下肢肌力0至3级，98175=是，98176=否
f.ci_statin_flag AS ci_statin_flag,
     -- 住院期间他汀类药物治疗标志，98175=是，98176=否
f.ci_af_acg_flag AS ci_af_acg_flag,
     -- 住院期间合并房颤抗凝治疗标志，98175=是，98176=否
f.ci_af_flag AS ci_af_flag,
     -- 合并房颤标志，其他诊断 I48，98175=是，98176=否
f.ci_vasc7_flag AS ci_vasc7_flag,
     -- 住院7天内血管评价完成标志，颈部和颅内评价报告均在入院7天内发布，98175=是，98176=否
f.ci_swlw_flag AS ci_swlw_flag,
     -- 进食水前吞咽功能筛查完成标志，98175=是，98176=否
f.ci_rehab_flag AS ci_rehab_flag,
     -- 康复评估完成标志，98175=是，98176=否
f.ci_24hadm_flag AS ci_24hadm_flag,
     -- 发病 24 小时内到院标志，98175=是，98176=否
f.ci_24hevt_flag AS ci_24hevt_flag,
     -- 发病 24 小时内到院且完成血管内治疗标志，98175=是，98176=否
f.ci_24hevt_pimg_flag AS ci_24hevt_pimg_flag,
     -- 血管内治疗术前影像学评估完成标志，98175=是，98176=否
f.ci_24hevt_dpt90_flag AS ci_24hevt_dpt90_flag,
     -- 到院到动脉穿刺 90 分钟内完成标志，98175=是，98176=否
f.ci_24hevt_prt60_flag AS ci_24hevt_prt60_flag,
     -- 动脉穿刺到再灌注 60 分钟内完成标志，98175=是，98176=否
f.ci_24hevt_recan_flag AS ci_24hevt_recan_flag,
     -- 术后即刻靶血管再通标志，98175=是，98176=否
f.ci_24hevt_neoem_flag AS ci_24hevt_neoem_flag,
     -- 术中新发部位栓塞标志，98175=是，98176=否
f.ci_24hevt_sich_flag AS ci_24hevt_sich_flag,
     -- 术后症状性颅内出血标志，98175=是，98176=否
f.ci_24hevt_dth_flag AS ci_24hevt_dth_flag,
     -- 术后住院期间死亡标志，98175=是，98176=否
f.death_flag AS death_flag,
     -- 在院死亡标志，离院方式为死亡，98175=是，98176=否
f.death_at AS death_at,
     -- 死亡时间，离院方式为死亡时取出院时间
f.ci_htn_flag AS ci_htn_flag,
     -- 合并高血压标志，其他诊断 I10至I15，98175=是，98176=否
f.ci_dm_flag AS ci_dm_flag,
     -- 合并糖尿病标志，其他诊断 E10至E14，98175=是，98176=否
f.ci_disat_flag AS ci_disat_flag,
     -- 出院时抗栓药物治疗标志，出院带药含抗血小板或抗凝药物，98175=是，98176=否
f.ci_disstat_flag AS ci_disstat_flag,
     -- 出院时他汀类药物治疗标志，出院带药含他汀类，98175=是，98176=否
f.ci_htn_ahtn_flag AS ci_htn_ahtn_flag,
     -- 出院时降压药物治疗合并高血压标志，98175=是，98176=否
f.ci_dm_adm_flag AS ci_dm_adm_flag,
     -- 出院时降糖药物治疗合并糖尿病标志，98175=是，98176=否
f.ci_af_disacg_flag AS ci_af_disacg_flag,
     -- 出院时抗凝药物治疗合并房颤标志，98175=是，98176=否
f.ci_24hevt_mrs90_flag AS ci_24hevt_mrs90_flag,
     -- 术后 90 天 mRS 评估完成标志，98175=是，98176=否
f.ci_24hevt_mrs02_flag AS ci_24hevt_mrs02_flag,
     -- 术后 90 天良好神经功能预后标志，98175=是，98176=否
f.ci_24hevt_dth90_flag AS ci_24hevt_dth90_flag,
     -- 术后 90 天死亡标志，98175=是，98176=否
f.current_status AS current_status,
     -- 当前记录状态，1=启用
f.hospital_area_id AS hospital_area_id,
     -- 院区标识，取病案首页院区
f.hospital_area_no AS hospital_area_no,
     -- 院区编码，取病案首页院区
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构 SOID，取公共机构字典 org.id
f.hospital_soid AS hospital_soid,
     -- 医院 SOID，取院区字典 hos.id
f.sys_soid AS sys_soid,
     -- 系统 SOID
f.is_del AS is_del,
     -- 逻辑删除，0=有效
f.created_at AS created_at,
     -- 创建日期时间，取病案首页创建时间
f.modified_at AS modified_at,
     -- 最后修改日期时间，取病案首页修改时间
f.sys_data_source AS sys_data_source,
     -- 系统数据来源
f.is_sync AS is_sync,
     -- 是否同步
f.local_created_at AS local_created_at,
     -- 本地创建时间
f.local_modified_at AS local_modified_at,
     -- 本地修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表更新时间，取病案首页源表湖更新时间
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM (
SELECT
t.encounter_id,
t.encounter_type_code,
t.encounter_type_no,
t.encounter_type_name,
t.person_id,
t.full_name,
t.birth_date,
t.gender_code,
t.gender_no,
t.gender_name,
t.record_at,
t.dept_id,
t.dept_no,
t.dept_name,
t.attending_doctor_id,
t.attending_doctor_no,
t.attending_doctor_name,
t.primary_diag_no,
t.primary_diag_name,
t.ci_flag,
t.aci_flag,
t.aci_effi_flag,
t.admit_at,
t.discharge_at,
t.ct_report_at,
t.ivt_drug_at,
t.nihss_score,
t.ci_nihss_flag,
t.ci_24hed_ct30m_flag,
t.ci_24hed_hcct_flag,
t.ci_24hed_lab45m_flag,
t.ci_24hed_hlab_flag,
t.ci_45h_ivt_flag,
t.ci_45h_flag,
t.ci_6h_flag,
t.ci_6h_reperf_flag,
t.aci_6h_flag,
t.aci_6h_reperf_flag,
t.ci_ivt_dnt60_flag,
t.ci_ivt_flag,
t.ci_6h_alvo_evt_flag,
t.ci_6h_alvo_flag,
t.ci_ndis_flag,
t.ci_ndis_dapt_flag,
t.ci_apt48_flag,
t.ci_nwlk_dvt48_flag,
t.ci_nwlk_flag,
t.ci_statin_flag,
t.ci_af_acg_flag,
t.ci_af_flag,
t.ci_vasc7_flag,
t.ci_swlw_flag,
t.ci_rehab_flag,
t.ci_24hadm_flag,
t.ci_24hevt_flag,
t.ci_24hevt_pimg_flag,
t.ci_24hevt_dpt90_flag,
t.ci_24hevt_prt60_flag,
t.ci_24hevt_recan_flag,
t.ci_24hevt_neoem_flag,
t.ci_24hevt_sich_flag,
t.ci_24hevt_dth_flag,
t.death_flag,
t.death_at,
t.ci_htn_flag,
t.ci_dm_flag,
t.ci_disat_flag,
t.ci_disstat_flag,
t.ci_htn_ahtn_flag,
t.ci_dm_adm_flag,
t.ci_af_disacg_flag,
t.ci_24hevt_mrs90_flag,
t.ci_24hevt_mrs02_flag,
t.ci_24hevt_dth90_flag,
t.current_status,
t.hospital_area_id,
t.hospital_area_no,
t.hosp_scope_soid,
t.hospital_soid,
t.sys_soid,
t.is_del,
t.created_at,
t.modified_at,
t.sys_data_source,
t.is_sync,
t.local_created_at,
t.local_modified_at,
t.source_table_created_at,
t.local_table_created_at,
ROW_NUMBER() OVER (
PARTITION BY t.encounter_id,
     t.sys_soid,
     t.hosp_scope_soid
ORDER BY t.created_at DESC NULLS LAST,
     t.modified_at DESC NULLS LAST
) AS rn
FROM tmp.tmp_neu_qctag_inp_ci_99_final t
) f
WHERE f.rn = 1
;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_99_final;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_13_fu;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_12_evt_rpt;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_11_evt;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_10_lab;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_09_onset;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_08_doctor;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_07_ct;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_06_chart;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_05_emr;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_04_vasc;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_03_order;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_02_diag;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_01_base;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_main;
```

## 子作业 4 (job501349743608719362 - NEU_QCTAG_INP_EP_CSE_60)

目标表：PUBLIC.NEU_QCTAG_INP_EP_CSE


```sql
-- ============================================================
-- NEU_QCTAG_INP_EP_CSE 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_EP_CSE
-- 源库: HDW source schema（ods_win60 / ods_sf，按 references/ods-schema-routing.json 路由）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_EP_CSE，第6-65行）
-- 指标清单: 神经系统_08/指标清单_V1.2.csv（癫痫 G40 系列、惊厥性癫痫持续状态 G41.0 系列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_ep_cse，现场 70 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 行粒度: 一行一次病案首页已提交的住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表严格沿用 ODS_SQL 列指定的表（逐条对应，不做“标准源替换”）:
--   病案首页主表      ods_win60.mahp_dmts_main m            （主实体、出院时间/离院方式、入院途径、出院科室、病案状态门禁）
--   病案首页诊断表    ods_win60.mahp_dmts_icd_diagnosis idg  （主诊断 G40/G41.0、难治描述、术后新发诊断）
--   病案首页手术表    ods_win60.mahp_dmts_icd_operation io   （癫痫手术操作编码、手术开始/结束时间）
--   病案患者表        ods_win60.mahp_dmts_patient pt         （性别、出生日期）
--   住院医嘱          ods_win60.inp_cli_order co + ods_win60.inp_cli_order_item oi（抗癫痫药、出院带药、麻醉药、气管插管/机械通气、初始治疗方案）
--   生命体征          ods_win60.inpat_health_condition hc    （体重，用于难治性三线治疗剂量判定）
--   频次字典          ods_win60.frequency fq                 （泵注医嘱换算每小时剂量；字典表，不入增量水位）
--   检查报告          public.medtech_ris_report mr + public.medtech_ris_report_result rres（神经影像、脑电图；HDW 口径表）
--   检验报告          public.medtech_lis_report（脑脊液常规/生化/细胞学；HDW 口径表）
--   微生物报告        public.medtech_mis_report（脑脊液病原/涂片/染色/镜检/培养；HDW 口径表）
--   病理报告          public.medtech_ris_pathol_exam（手术病理结果；HDW 口径表）
--   以上替换 ods_win60.medtech_report / ods_win60.medtech_ris_report_result
--   病历表单          ods_win60.inpatient_emr_set es          （入院记录、首次病程、日常病程、出院记录）
--   病历内容          ods_win60.inpatient_emr_content ec      （病程/出院记录全文）
--   病历段落          ods_win60.inpatient_emr_section sec     （入院记录月经史段落）
--   护理文书          ods_win60.chart_main cm + ods_win60.nis_chart_base_template tpl + ods_win60.chart_item_value civ（精神行为量表、妊娠宣教）
--   急诊病历          ods_win60.emg_emr_set ems + ods_win60.emg_emr_data_element emde（发病时间、发作控制时间）
--   随访三表          ods_sf.p_visit_plan_patient pp + ods_sf.p_visit_record vr（出院30天内死亡，ODS_SQL 该行为 `/`，按指标清单标签需求落地）
--   住院就诊主表      ods_win60.inpatient_encounter ie        （仅补齐目标 ENCOUNTER_TYPE_* 与随访回连键 biz_role_id，不参与标签口径）
-- ============================================================
-- ODS→HDW 替换（2026-12）：
--   ods_win60.medtech_report            → public.medtech_ris_report（检查）/ public.medtech_lis_report（检验）/
--                                          public.medtech_mis_report（微生物）/ public.medtech_ris_pathol_exam（病理）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no（检查）/clin_req_no（检验、微生物）、
--            release_at→public_at（检查）/publish_at（检验、微生物；病理取 publish_at）、
--            medtech_rpt_name→concat_ws(' ',
    medtech_rpt_title,
    medtech_rpt_desc,
    medtech_rpt_type_name)、
--            rres.exam_result→病理 medtech_ris_pathol_exam.diag_content、
--            lake_modified_at→local_table_created_at::timestamp；报告-结果关联补 sys_soid。
--   报告状态过滤（长码）：只统计已发布（medtech_rpt_status = '436610'）；不再使用短码状态条件。
--   病理报告状态：medtech_ris_pathol_exam 无状态长码列，按 report_status_no='60'(报告发布) 或 publish_at 判定。
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   EP_FLAG             主诊断（957005）DIAGNOSIS_NO LIKE 'G40%'
--   EP_FREQ_FLAG        病程类病历文本按实际发作类型逐类识别，并要求各类型均有发作频率或发作间隔记录
--   EP_3M_FLAG          病历文本提取确诊日期，确诊日期 <= 本次入院时间 - 3 个月
--   EP_3M_AEDSTD_FLAG   确诊3月及以上 + 抗癫痫药物规范服用：确诊时间不晚于入院时间前3个月，且住院期间或出院带药存在抗癫痫药物医嘱
--   EP_AEDSAE_FLAG      抗癫痫药物医嘱存在且病程文本同时命中不良反应与减停药/延长住院/出生缺陷
--   EP_ETIEX_FLAG       头部CT/MRI 与 脑电图 均有已发布/已审核报告（
AND）
--   EP_PSYSCR_FLAG      护理已提交文书中量表模板命中 NDDI/HAMD/HAMA/GAD/PHQ 且量表内容存在
--   EP_WCA_FLAG         女性、入院时满18周岁未满45周岁、入院记录月经史段落未记录绝经
--   EP_WCA_PREG_FLAG    育龄期女性 且 护理文书或病程文本命中妊娠/避孕宣教
--   EP_SURG_FLAG        病案首页手术操作命中癫痫手术编码集合
--   EP_ELE_SURG_FLAG    癫痫手术 且 入院途径 <> 急诊（399582246）
--   EP_ELE_SURG_DTH_FLAG 癫痫择期手术 且 离院方式=死亡（136924）
--   EP_SURG_COMP_FLAG   癫痫手术 且 存在入院病情=无（64642）的新发并发症诊断
--   EP_SURG_PATH_FLAG   癫痫手术 且 已发布病理报告结果命中病理明确关键词
--   EP_SURG_AEDCONT_FLAG 癫痫手术 且 出院带药（399201295）含抗癫痫药物
--   CSE_FLAG            主诊断（957005）DIAGNOSIS_NO LIKE 'G41.0%'
--   CSE_CTRL1H_FLAG     急诊病历发病时间与发作控制时间均有记录且间隔 <= 60 分钟
--   CSE_INITRX_FLAG     单次医嘱地西泮 10mg，或肌注咪达唑仑 10mg
--   CSE_EEGMON_FLAG     脑电报告发布日期 <= 入院时间 + 24 小时
--   CSE_NIMG_FLAG       头部CT/MRI 报告发布日期 <= 入院时间 + 72 小时
--   CSE_CSF_FLAG        脑脊液常规、生化、细胞学、病原学四类报告均在入院72小时内发布（
AND）
--   CSE_ETIOL_FLAG      出院记录文本命中病因结论关键词（感染/脑血管病/肿瘤/中毒/代谢紊乱）
--   CSE_DTH_FLAG        离院方式 = 死亡（136924）
--   RCSE_FLAG           G41.0 且（主诊断描述含“难治” 或 咪达唑仑/丙泊酚三阶段剂量条件成立）
--   RCSE_ANESRX_FLAG    存在丙泊酚或咪达唑仑药品医嘱
--   RCSE_INTUB_FLAG     存在气管插管或机械通气医嘱
--   CSE_DTH30D_FLAG     出院后30天内随访记录文本命中死亡
-- ============================================================
-- 口径说明:
-- 1. 统计期: 指标统计时间为出院时间，ODS_SQL 用 2026-01-01 至 2027-01-01 固定区间。本抽取为增量取数，
--    不在抽取阶段裁剪统计期，出院时间已落入 DISCHARGE_AT，由 BI 按分析期汇总。
-- 2. 病案口径保留: 主口径限定 mahp_status = 958566（病案室已提交）与 is_del = 0，与 ODS_SQL 一致。
-- 3. 主诊断取 mahp_dmts_icd_diagnosis.diagnosis_type_code = 957005；其他诊断取 957006。
-- 4. 入院病情=无取 admission_condition_code = 64642；离院方式=死亡取 mahp_dmts_main.discharge_type_code = 136924。
-- 5. 手术类型值域 97776: 日间手术 399623259、急诊手术 138380，其余记择期手术 138378。
-- 6. 目标 surg_* 字段取本次住院命中癫痫手术编码集合中最早开始的那台手术。
-- 7. ods_win60.frequency 为医嘱频次字典，与 public.value_set 同类，不纳入主临时表增量水位。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_main;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_main
(
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_main
(
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
encounter_id,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
u.source_mahp_dmts_id,
u.source_encounter_id,
u.source_hospital_soid,
u.encounter_id,
u.hospital_soid,
u.hosp_scope_soid,
u.sys_soid
FROM (
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
ON m.mahp_dmts_id = idg.mahp_dmts_id
AND m.hospital_soid = idg.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
idg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
ON m.mahp_dmts_id = pt.mahp_dmts_id
AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
pt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
ON m.mahp_dmts_id = io.mahp_dmts_id
AND m.hospital_soid = io.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
io.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.inpat_health_condition hc
ON m.encounter_id = hc.encounter_id
AND m.hospital_soid = hc.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR hc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report mr
ON co.cli_order_requisition_no = mr.cli_order_requisition_no
AND CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)
WHERE
mr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)
INNER JOIN public.medtech_ris_report_result rres
ON mr.medtech_rpt_id = rres.medtech_rpt_id
AND mr.hospital_soid = rres.hospital_soid
WHERE
mr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
OR rres.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.chart_main cm
ON m.encounter_id = cm.encounter_id
AND m.hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
AND m.hospital_soid = tpl.hospital_soid
LEFT JOIN ods_win60.chart_item_value civ
ON cm.chart_main_id = civ.chart_main_id
AND m.hospital_soid = civ.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR tpl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.encounter_id = es.encounter_id
AND m.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND m.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_section sec
ON es.inp_emr_set_id = sec.inp_emr_set_id
AND m.hospital_soid = sec.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.emg_emr_set ems
ON m.encounter_id = ems.encounter_id
AND m.hospital_soid = ems.hospital_soid
LEFT JOIN ods_win60.emg_emr_data_element emde
ON ems.emg_emr_set_id = emde.emg_emr_set_id
AND m.hospital_soid = emde.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ems.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emde.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) u;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_main_key
ON tmp.tmp_neu_qctag_inp_ep_cse_main
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_01_base;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_01_base
(
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
admit_at timestamp,
discharge_at timestamp,
discharge_type_code varchar(64),
emergency_path integer,
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64),
lake_modified_at timestamp,
created_at timestamp,
modified_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_01_base
(
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
discharge_type_code,
emergency_path,
hospital_area_id,
hospital_area_no,
hospital_soid,
hosp_scope_soid,
sys_soid,
lake_modified_at,
created_at,
modified_at
)
SELECT
m.source_mahp_dmts_id,
m.source_encounter_id,
m.source_hospital_soid,
m.encounter_id,
CAST(ie.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
CAST(mm.person_id AS VARCHAR(64)) AS person_id,
mm.full_name AS full_name,
CAST(pt.birth_date AS DATE) AS birth_date,
CAST(pt.gender_code AS VARCHAR(64)) AS gender_code,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(mm.discharged_at,
     mm.discharged_date) AS record_at,
CAST(mm.discharged_dept_id AS VARCHAR(64)) AS dept_id,
mm.discharged_dept_no AS dept_no,
mm.discharged_dept_name AS dept_name,
COALESCE(mm.admitted_at,
     mm.admitted_date) AS admit_at,
COALESCE(mm.discharged_at,
     mm.discharged_date) AS discharge_at,
CAST(mm.discharge_type_code AS VARCHAR(64)) AS discharge_type_code,
CASE 
WHEN COALESCE(mm.admitted_path_code,
     0) = 399582246 
THEN 1 
ELSE 0 
END AS emergency_path,
CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_id,
CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_no,
m.hospital_soid AS hospital_soid,
m.hosp_scope_soid AS hosp_scope_soid,
m.sys_soid AS sys_soid,
mm.lake_modified_at AS lake_modified_at,
COALESCE(mm.created_at,
     mm.lake_modified_at) AS created_at,
COALESCE(mm.modified_at,
     mm.lake_modified_at) AS modified_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
ON mm.mahp_dmts_id = pt.mahp_dmts_id
AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
COALESCE(mm.is_del,
     0) = 0
AND mm.mahp_status = 958566
AND mm.discharged_date IS NOT NULL
AND COALESCE(pt.is_del,
     0) = 0
AND COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_01_base_key
ON tmp.tmp_neu_qctag_inp_ep_cse_01_base
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_02_dx;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_02_dx
(
source_encounter_id numeric,
source_hospital_soid numeric,
ep_dx integer,
cse_dx integer,
rcse_desc integer,
surg_comp_dx integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_02_dx
(
source_encounter_id,
source_hospital_soid,
ep_dx,
cse_dx,
rcse_desc,
surg_comp_dx
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN idg.diagnosis_type_code = 957005
AND TRIM(idg.diagnosis_no) LIKE 'G40%' 
THEN 1 
ELSE 0 
END) AS ep_dx,
MAX(
CASE 
WHEN idg.diagnosis_type_code = 957005
AND TRIM(idg.diagnosis_no) LIKE 'G41.0%' 
THEN 1 
ELSE 0 
END) AS cse_dx,
MAX(
CASE 
WHEN idg.diagnosis_type_code = 957005
AND TRIM(idg.diagnosis_no) LIKE 'G41.0%'
AND COALESCE(idg.doctor_diagnosis_desc,
     '') LIKE '%难治%' 
THEN 1 
ELSE 0 
END) AS rcse_desc,
MAX(
CASE 
WHEN idg.diagnosis_type_code IN (957005,
     957006)
AND idg.admission_condition_code = 64642
AND (
COALESCE(idg.diagnosis_name,
     '') ~ '脑脊液漏|脑积水|颅内感染|颅外感染|颅内脓肿|硬膜外脓肿|缺血性脑血管病|脑缺血|颅内血肿|硬膜外血肿|硬膜下血肿|静脉窦血栓|深静脉血栓|肺栓塞|肺部感染|代谢紊乱|语言障碍|记忆障碍|偏瘫|精神障碍|视野缺损'
OR COALESCE(idg.diagnosis_no,
     '') ~ '^(G91|G93|G94|I60|I61|I62|I63|I26|J18|E87|R47|R48)'
) 
THEN 1 
ELSE 0 
END) AS surg_comp_dx
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
ON m.source_mahp_dmts_id = idg.mahp_dmts_id
AND m.source_hospital_soid = idg.hospital_soid
WHERE
COALESCE(idg.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_02_dx_key
ON tmp.tmp_neu_qctag_inp_ep_cse_02_dx
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_03_surg;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_03_surg
(
source_encounter_id numeric,
source_hospital_soid numeric,
ep_surg_cnt integer,
surg_start_at timestamp,
surg_end_at timestamp,
surg_oprt_code varchar(64),
surg_oprt_no varchar(128),
surg_oprt_name varchar(256),
surg_type_code varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_03_surg
(
source_encounter_id,
source_hospital_soid,
ep_surg_cnt,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
COUNT(*) AS ep_surg_cnt,
MIN(COALESCE(io.operation_start_at,
     io.operation_performed_at)) AS surg_start_at,
MAX(COALESCE(io.operation_end_at,
     io.operation_start_at,
     io.operation_performed_at)) AS surg_end_at,
(ARRAY_AGG(io.operation_code 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.mahp_dmts_icd_operation_id))[1] AS surg_oprt_code,
(ARRAY_AGG(io.operation_no 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.mahp_dmts_icd_operation_id))[1] AS surg_oprt_no,
(ARRAY_AGG(io.operation_name 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.mahp_dmts_icd_operation_id))[1] AS surg_oprt_name,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(io.days_urgery_flag,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '399623259'
WHEN MAX(
CASE 
WHEN COALESCE(io.emergency_operation_flag,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '138380'
ELSE '138378' 
END AS surg_type_code
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
ON m.source_mahp_dmts_id = io.mahp_dmts_id
AND m.source_hospital_soid = io.hospital_soid
WHERE
COALESCE(io.is_del,
     0) = 0
AND (
io.operation_no LIKE '01.52%'
OR io.operation_no LIKE '01.53%'
OR io.operation_no LIKE '01.59%'
OR io.operation_no LIKE '01.3205%'
OR io.operation_no LIKE '86.9600x002%'
OR io.operation_no LIKE '02.93%'
OR io.operation_no LIKE '04.92%'
OR io.operation_no LIKE '86.94%'
OR io.operation_no LIKE '86.95%'
OR io.operation_no LIKE '86.96%'
OR io.operation_no LIKE '86.97%'
OR io.operation_no LIKE '86.98%'
OR io.operation_no LIKE '17.61%'
OR io.operation_no LIKE '92.3%'
)
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_03_surg_key
ON tmp.tmp_neu_qctag_inp_ep_cse_03_surg
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_04_order;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_04_order
(
source_encounter_id numeric,
source_hospital_soid numeric,
weight_kg numeric,
has_aed integer,
has_aed_discharge integer,
has_intub_mv integer,
has_anes_drug integer,
has_initrx integer,
mid_bolus_mg numeric,
mid_bolus_at timestamp,
mid_pump_rate numeric,
mid_pump_at timestamp,
prop_bolus_mg numeric,
prop_bolus_at timestamp,
prop_extra_mg numeric,
prop_extra_at timestamp,
prop_pump_rate numeric,
prop_pump_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_04_order
(
source_encounter_id,
source_hospital_soid,
weight_kg,
has_aed,
has_aed_discharge,
has_intub_mv,
has_anes_drug,
has_initrx,
mid_bolus_mg,
mid_bolus_at,
mid_pump_rate,
mid_pump_at,
prop_bolus_mg,
prop_bolus_at,
prop_extra_mg,
prop_extra_at,
prop_pump_rate,
prop_pump_at
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(hc.phy_exam_wt) AS weight_kg,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙戊酸|卡马西平|奥卡西平|苯妥英|苯巴比妥|扑米酮|乙琥胺|氯硝西泮|氯巴占|左乙拉西坦|拉莫三嗪|托吡酯|加巴喷丁|普瑞巴林|唑尼沙胺|氨己烯酸|拉考沙胺|吡仑帕奈|布瓦西坦|卢非酰胺|司替戊醇' 
THEN 1 
ELSE 0 
END) AS has_aed,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙戊酸|卡马西平|奥卡西平|苯妥英|苯巴比妥|扑米酮|乙琥胺|氯硝西泮|氯巴占|左乙拉西坦|拉莫三嗪|托吡酯|加巴喷丁|普瑞巴林|唑尼沙胺|氨己烯酸|拉考沙胺|吡仑帕奈|布瓦西坦|卢非酰胺|司替戊醇'
AND co.cli_order_scenario_code = 399201295 
THEN 1 
ELSE 0 
END) AS has_aed_discharge,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '气管插管|机械通气' 
THEN 1 
ELSE 0 
END) AS has_intub_mv,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚|咪达唑仑' 
THEN 1 
ELSE 0 
END) AS has_anes_drug,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '地西泮'
AND oi.dose = 10
AND unit_vs.value_desc = 'mg' 
THEN 1
WHEN COALESCE(oi.order_item_content,
     '') ~ '咪达唑仑'
AND oi.dose = 10
AND unit_vs.value_desc = 'mg'
AND route_vs.value_desc ~ '肌注|肌肉注射' 
THEN 1
ELSE 0 
END) AS has_initrx,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '咪达唑仑'
AND route_vs.value_desc ~ '静注|静推|静脉注射'
AND unit_vs.value_desc = 'mg' 
THEN oi.dose
WHEN COALESCE(oi.order_item_content,
     '') ~ '咪达唑仑'
AND route_vs.value_desc ~ '静注|静推|静脉注射'
AND unit_vs.value_desc = 'g' 
THEN oi.dose * 1000
END) AS mid_bolus_mg,
MIN(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '咪达唑仑'
AND route_vs.value_desc ~ '静注|静推|静脉注射' 
THEN co.start_at
END) AS mid_bolus_at,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '咪达唑仑'
AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
AND unit_vs.value_desc = 'mg' 
THEN oi.dose * COALESCE(fq.executed_times_per_week,
     0) / 168
WHEN COALESCE(oi.order_item_content,
     '') ~ '咪达唑仑'
AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
AND unit_vs.value_desc = 'g' 
THEN oi.dose * 1000 * COALESCE(fq.executed_times_per_week,
     0) / 168
END) AS mid_pump_rate,
MIN(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '咪达唑仑'
AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入' 
THEN co.start_at
END) AS mid_pump_at,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静注|静推|静脉注射'
AND unit_vs.value_desc = 'mg' 
THEN oi.dose
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静注|静推|静脉注射'
AND unit_vs.value_desc = 'g' 
THEN oi.dose * 1000
END) AS prop_bolus_mg,
MIN(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静注|静推|静脉注射' 
THEN co.start_at
END) AS prop_bolus_at,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静注|静推|静脉注射'
AND unit_vs.value_desc = 'mg'
AND hc.phy_exam_wt > 0
AND oi.dose >= 1 * hc.phy_exam_wt
AND oi.dose < 2 * hc.phy_exam_wt 
THEN oi.dose
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静注|静推|静脉注射'
AND unit_vs.value_desc = 'g'
AND hc.phy_exam_wt > 0
AND oi.dose * 1000 >= 1 * hc.phy_exam_wt
AND oi.dose * 1000 < 2 * hc.phy_exam_wt 
THEN oi.dose * 1000
END) AS prop_extra_mg,
MIN(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静注|静推|静脉注射'
AND hc.phy_exam_wt > 0
AND COALESCE(
CASE 
WHEN unit_vs.value_desc = 'mg' 
THEN oi.dose 
WHEN unit_vs.value_desc = 'g' 
THEN oi.dose * 1000 
END,
     0) >= 1 * hc.phy_exam_wt
AND COALESCE(
CASE 
WHEN unit_vs.value_desc = 'mg' 
THEN oi.dose 
WHEN unit_vs.value_desc = 'g' 
THEN oi.dose * 1000 
END,
     0) < 2 * hc.phy_exam_wt 
THEN co.start_at
END) AS prop_extra_at,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
AND unit_vs.value_desc = 'mg' 
THEN oi.dose * COALESCE(fq.executed_times_per_week,
     0) / 168
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
AND unit_vs.value_desc = 'g' 
THEN oi.dose * 1000 * COALESCE(fq.executed_times_per_week,
     0) / 168
END) AS prop_pump_rate,
MIN(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '丙泊酚'
AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入' 
THEN co.start_at
END) AS prop_pump_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.inpat_health_condition hc
ON m.source_encounter_id = hc.encounter_id
AND m.source_hospital_soid = hc.hospital_soid
LEFT JOIN public.value_set unit_vs
ON CAST(oi.dose_unit_code AS VARCHAR) = unit_vs.value_id
LEFT JOIN public.value_set route_vs
ON CAST(oi.dosage_route_code AS VARCHAR) = route_vs.value_id
LEFT JOIN ods_win60.frequency fq
ON co.freq_code = fq.freq_code
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND COALESCE(hc.is_del,
     0) = 0
AND COALESCE(fq.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_04_order_key
ON tmp.tmp_neu_qctag_inp_ep_cse_04_order
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_05_exam;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_05_exam
(
source_encounter_id numeric,
source_hospital_soid numeric,
img_published integer,
eeg_published integer,
eeg_24h integer,
nimg_72h integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_05_exam
(
source_encounter_id,
source_hospital_soid,
img_published,
eeg_published,
eeg_24h,
nimg_72h
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '(CT|MRI|磁共振|核磁)'
AND COALESCE(oi.order_item_content,
     '') ~ '(头|颅|脑)'
AND mr.medtech_rpt_status = '436610' 
THEN 1 
ELSE 0 
END) AS img_published,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '脑电'
AND mr.medtech_rpt_status = '436610' 
THEN 1 
ELSE 0 
END) AS eeg_published,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '脑电'
AND mr.medtech_rpt_status = '436610'
AND mr.public_at <= mm.admitted_at + INTERVAL '24 hour' 
THEN 1 
ELSE 0 
END) AS eeg_24h,
MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '(CT|MRI|磁共振|核磁)'
AND COALESCE(oi.order_item_content,
     '') ~ '(头|颅|脑)'
AND mr.medtech_rpt_status = '436610'
AND mr.public_at <= mm.admitted_at + INTERVAL '72 hour' 
THEN 1 
ELSE 0 
END) AS nimg_72h
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
INNER JOIN public.medtech_ris_report mr
ON co.cli_order_requisition_no = mr.cli_order_requisition_no
AND m.encounter_id = mr.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND COALESCE(mr.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_05_exam_key
ON tmp.tmp_neu_qctag_inp_ep_cse_05_exam
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_06_report;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_06_report
(
source_encounter_id numeric,
source_hospital_soid numeric,
csf_routine integer,
csf_bio integer,
csf_cyto integer,
csf_patho integer,
path_clear integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_06_report
(
source_encounter_id,
source_hospital_soid,
csf_routine,
csf_bio,
csf_cyto,
csf_patho,
path_clear
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN COALESCE(lr.speci_text,
     '') LIKE '%脑脊液%'
AND lr.medtech_rpt_status = '436610'
AND lr.publish_at <= mm.admitted_at + INTERVAL '72 hour'
AND COALESCE(concat_ws(' ',
     lr.medtech_rpt_title,
     lr.medtech_rpt_desc,
     lr.medtech_rpt_type_name),
     '') ~ '常规|细胞计数' 
THEN 1 
ELSE 0 
END) AS csf_routine,
MAX(
CASE 
WHEN COALESCE(lr.speci_text,
     '') LIKE '%脑脊液%'
AND lr.medtech_rpt_status = '436610'
AND lr.publish_at <= mm.admitted_at + INTERVAL '72 hour'
AND COALESCE(concat_ws(' ',
     lr.medtech_rpt_title,
     lr.medtech_rpt_desc,
     lr.medtech_rpt_type_name),
     '') ~ '生化' 
THEN 1 
ELSE 0 
END) AS csf_bio,
MAX(
CASE 
WHEN COALESCE(lr.speci_text,
     '') LIKE '%脑脊液%'
AND lr.medtech_rpt_status = '436610'
AND lr.publish_at <= mm.admitted_at + INTERVAL '72 hour'
AND COALESCE(concat_ws(' ',
     lr.medtech_rpt_title,
     lr.medtech_rpt_desc,
     lr.medtech_rpt_type_name),
     '') ~ '细胞学|细胞形态|脱落细胞|细胞分类' 
THEN 1 
ELSE 0 
END) AS csf_cyto,
MAX(
CASE 
WHEN COALESCE(ms.speci_text,
     '') LIKE '%脑脊液%'
AND ms.medtech_rpt_status = '436610'
AND ms.publish_at <= mm.admitted_at + INTERVAL '72 hour'
AND COALESCE(concat_ws(' ',
     ms.medtech_rpt_title,
     ms.medtech_rpt_desc,
     ms.medtech_rpt_type_name),
     '') ~ '病原|涂片|染色|镜检|培养' 
THEN 1 
ELSE 0 
END) AS csf_patho,
MAX(
CASE 
WHEN COALESCE(pe.diag_content,
     '') || ' ' || COALESCE(pe.general_findings,
     '') || ' ' || COALESCE(pe.microscope_findings,
     '')
~ '皮质发育畸形|局灶性皮质发育不良|结节性硬化|海马硬化|灰质异位|肿瘤|软化灶|胶质瘢痕|炎症|血管畸形|感染性病变|非特异性改变'
AND (pe.report_status_no = '60' 
OR pe.publish_at IS NOT NULL) 
THEN 1 
ELSE 0 
END) AS path_clear
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN public.medtech_lis_report lr
ON m.encounter_id = lr.encounter_id
AND lr.hospital_soid = m.hosp_scope_soid
AND COALESCE(lr.is_del,
     0) = 0
LEFT JOIN public.medtech_mis_report ms
ON m.encounter_id = ms.encounter_id
AND ms.hospital_soid = m.hosp_scope_soid
AND COALESCE(ms.is_del,
     0) = 0
LEFT JOIN public.medtech_ris_pathol_exam pe
ON m.encounter_id = pe.encounter_id
AND pe.hospital_soid = m.hosp_scope_soid
AND COALESCE(pe.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_06_report_key
ON tmp.tmp_neu_qctag_inp_ep_cse_06_report
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text
(
source_encounter_id numeric,
source_hospital_soid numeric,
course_text text,
discharge_text text
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text
(
source_encounter_id,
source_hospital_soid,
course_text,
discharge_text
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
STRING_AGG(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') ~ '入院记录|首次病程|日常病程|病程记录|查房记录|癫痫发作记录'
THEN COALESCE(ec.inp_emr_content_plain_text,
     '') 
END,
' '
) AS course_text,
STRING_AGG(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%出院记录%'
THEN COALESCE(ec.inp_emr_content_plain_text,
     '') 
END,
' '
) AS discharge_text
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND m.source_hospital_soid = ec.hospital_soid
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(ec.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_07_emr_text_key
ON tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec
(
source_encounter_id numeric,
source_hospital_soid numeric,
menses_cnt integer,
menses_menopause_cnt integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec
(
source_encounter_id,
source_hospital_soid,
menses_cnt,
menses_menopause_cnt
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
COUNT(*) AS menses_cnt,
MAX(
CASE 
WHEN REGEXP_REPLACE(COALESCE(sec.inp_emr_section_plain_text,
     ''),
     '(无|未|否认|尚未|未见)[^。；]{0,
    6}绝经',
     ' ',
     'g') ~ '绝经' 
THEN 1 
ELSE 0 
END) AS menses_menopause_cnt
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_section sec
ON es.inp_emr_set_id = sec.inp_emr_set_id
AND m.source_hospital_soid = sec.hospital_soid
WHERE
COALESCE(es.is_del,
     0) = 0
AND COALESCE(sec.is_del,
     0) = 0
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%入院记录%'
AND COALESCE(sec.inp_emr_section_name,
     '') LIKE '%月经史%'
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_08_emr_sec_key
ON tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag
(
source_encounter_id numeric,
source_hospital_soid numeric,
t_shishen integer,
t_jizhenluan integer,
t_qiangzhi integer,
t_jiandan integer,
t_fuzha integer,
t_qita integer,
freq_shishen integer,
freq_jizhenluan integer,
freq_qiangzhi integer,
freq_jiandan integer,
freq_fuzha integer,
freq_qita integer,
type_cnt integer,
ep_diag_confirm_at timestamp,
aedsae integer,
cse_etiol integer,
preg_edu_emr integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag
(
source_encounter_id,
source_hospital_soid,
t_shishen,
t_jizhenluan,
t_qiangzhi,
t_jiandan,
t_fuzha,
t_qita,
freq_shishen,
freq_jizhenluan,
freq_qiangzhi,
freq_jiandan,
freq_fuzha,
freq_qita,
type_cnt,
ep_diag_confirm_at,
aedsae,
cse_etiol,
preg_edu_emr
)
SELECT
t.source_encounter_id,
t.source_hospital_soid,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '失神' 
THEN 1 
ELSE 0 
END AS t_shishen,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '肌阵挛' 
THEN 1 
ELSE 0 
END AS t_jizhenluan,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '强直[-\s]?阵挛|全面性强直|全面性发作' 
THEN 1 
ELSE 0 
END AS t_qiangzhi,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '简单部分性|局灶性发作|局灶性癫痫|局灶性起源' 
THEN 1 
ELSE 0 
END AS t_jiandan,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '复杂部分性' 
THEN 1 
ELSE 0 
END AS t_fuzha,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '痉挛发作|失张力发作|自动症|继发全面性' 
THEN 1 
ELSE 0 
END AS t_qita,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(失神)[^。；]{0,
    60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
OR REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,
    60}(失神)' 
THEN 1 
ELSE 0 
END AS freq_shishen,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(肌阵挛)[^。；]{0,
    60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
OR REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,
    60}(肌阵挛)' 
THEN 1 
ELSE 0 
END AS freq_jizhenluan,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(强直[-\s]?阵挛|全面性强直)[^。；]{0,
    60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
OR REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,
    60}(强直[-\s]?阵挛|全面性强直)' 
THEN 1 
ELSE 0 
END AS freq_qiangzhi,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(简单部分性|局灶性发作|局灶性癫痫)[^。；]{0,
    60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
OR REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,
    60}(简单部分性|局灶性发作|局灶性癫痫)' 
THEN 1 
ELSE 0 
END AS freq_jiandan,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(复杂部分性)[^。；]{0,
    60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
OR REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,
    60}(复杂部分性)' 
THEN 1 
ELSE 0 
END AS freq_fuzha,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(痉挛发作|失张力发作|自动症|继发全面性)[^。；]{0,
    60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
OR REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,
    60}(痉挛发作|失张力发作|自动症|继发全面性)' 
THEN 1 
ELSE 0 
END AS freq_qita,
CASE 
WHEN REGEXP_REPLACE(COALESCE(t.course_text,
     ''),
     '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,
    25}(失神|肌阵挛|强直|部分性|局灶|全面性)',
     ' ',
     'g') ~ '失神|肌阵挛|强直[-\s]?阵挛|全面性强直|简单部分性|局灶性发作|局灶性癫痫|复杂部分性|痉挛发作|失张力发作|自动症|继发全面性' 
THEN 1 
ELSE 0 
END AS type_cnt,
CASE 
WHEN POSITION('确诊' IN COALESCE(t.course_text,
     '')) > 0
THEN CAST(TO_DATE(REGEXP_REPLACE(REGEXP_REPLACE(SUBSTRING(SUBSTRING(COALESCE(t.course_text,
     '') 
FROM POSITION('确诊' IN COALESCE(t.course_text,
     ''))) 
FROM '[^0-9]{0,
    15}((19|20)[0-9]{2}[-年./][0-9]{1,
    2}[-月./][0-9]{1,
    2})'),
     '[年月/.]',
     '-',
     'g'),
     '-+$',
     ''),
     'YYYY-MM-DD') AS TIMESTAMP)
END AS ep_diag_confirm_at,
CASE 
WHEN COALESCE(t.course_text,
     '') ~ '不良反应|药物不良|副作用'
AND COALESCE(t.course_text,
     '') ~ '停药|减量|减药|换药|延长住院|住院时间延长|致畸|先天畸形|出生缺陷' 
THEN 1 
ELSE 0 
END AS aedsae,
CASE 
WHEN COALESCE(t.discharge_text,
     '') ~ '感染|脑血管病|肿瘤|中毒|代谢紊乱' 
THEN 1 
ELSE 0 
END AS cse_etiol,
CASE 
WHEN COALESCE(t.course_text,
     '') ~ '避孕|妊娠|生育|致畸|叶酸|备孕' 
THEN 1 
ELSE 0 
END AS preg_edu_emr
FROM tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text t;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_09_emr_flag_key
ON tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_10_nursing;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_10_nursing
(
source_encounter_id numeric,
source_hospital_soid numeric,
psych_screen integer,
preg_edu_nursing integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_10_nursing
(
source_encounter_id,
source_hospital_soid,
psych_screen,
preg_edu_nursing
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN COALESCE(civ.chart_item_value_content,
     '') <> ''
AND (
COALESCE(tpl.chart_template_show_name,
     '') ~ 'NDDI|HAMD|HAMA|GAD|PHQ'
OR (COALESCE(tpl.chart_template_show_name,
     '') LIKE '%癫痫%' 
AND COALESCE(tpl.chart_template_show_name,
     '') LIKE '%抑郁%')
OR (COALESCE(tpl.chart_template_show_name,
     '') LIKE '%汉密尔顿%' 
AND COALESCE(tpl.chart_template_show_name,
     '') ~ '抑郁|焦虑')
) 
THEN 1 
ELSE 0 
END) AS psych_screen,
MAX(
CASE 
WHEN COALESCE(tpl.chart_template_show_name,
     '') ~ '健康教育|护理记录'
AND COALESCE(civ.chart_item_value_content,
     '') ~ '妊娠|避孕' 
THEN 1 
ELSE 0 
END) AS preg_edu_nursing
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.chart_main cm
ON m.source_encounter_id = cm.encounter_id
AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
ON cm.chart_template_id = tpl.chart_template_id
AND m.source_hospital_soid = tpl.hospital_soid
LEFT JOIN ods_win60.chart_item_value civ
ON cm.chart_main_id = civ.chart_main_id
AND m.source_hospital_soid = civ.hospital_soid
WHERE
COALESCE(cm.is_del,
     0) = 0
AND cm.chart_main_status = 399297061
AND COALESCE(tpl.is_del,
     0) = 0
AND COALESCE(civ.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_10_nursing_key
ON tmp.tmp_neu_qctag_inp_ep_cse_10_nursing
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_11_emg;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_11_emg
(
source_encounter_id numeric,
source_hospital_soid numeric,
seizure_onset_at timestamp,
seizure_control_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_11_emg
(
source_encounter_id,
source_hospital_soid,
seizure_onset_at,
seizure_control_at
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MIN(
CASE 
WHEN COALESCE(emde.data_element_name,
     '') ~ '发病时间|发作时间|抽搐开始|首次发作时间' 
THEN emde.data_element_value_date 
END) AS seizure_onset_at,
MIN(
CASE 
WHEN COALESCE(emde.data_element_name,
     '') ~ '抽搐停止|发作控制|控制时间|抽搐终止|意识恢复' 
THEN emde.data_element_value_date 
END) AS seizure_control_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.emg_emr_set ems
ON m.source_encounter_id = ems.encounter_id
AND m.source_hospital_soid = ems.hospital_soid
LEFT JOIN ods_win60.emg_emr_data_element emde
ON ems.emg_emr_set_id = emde.emg_emr_set_id
AND m.source_hospital_soid = emde.hospital_soid
WHERE
COALESCE(ems.is_del,
     0) = 0
AND COALESCE(emde.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_11_emg_key
ON tmp.tmp_neu_qctag_inp_ep_cse_11_emg
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_12_fu;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_12_fu
(
source_encounter_id numeric,
source_hospital_soid numeric,
fu30_death integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_12_fu
(
source_encounter_id,
source_hospital_soid,
fu30_death
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) >= COALESCE(mm.discharged_at,
     mm.discharged_date)
AND COALESCE(CAST(vr.visit_date AS TIMESTAMP),
     pp.actual_visit_date,
     CAST(pp.visit_date AS TIMESTAMP)) < COALESCE(mm.discharged_at,
     mm.discharged_date) + INTERVAL '30 day'
AND (COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.remark,
     '')) ~ '死亡' 
THEN 1 
ELSE 0 
END) AS fu30_death
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON ie.biz_role_id = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
WHERE
COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(vr.is_delete,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_12_fu_key
ON tmp.tmp_neu_qctag_inp_ep_cse_12_fu
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_99_final;
CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_99_final
(
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
admit_at timestamp,
discharge_at timestamp,
surg_start_at timestamp,
surg_end_at timestamp,
surg_oprt_code varchar(64),
surg_oprt_no varchar(128),
surg_oprt_name varchar(256),
surg_type_code varchar(64),
surg_type_no varchar(64),
surg_type_name varchar(128),
seizure_onset_at timestamp,
seizure_control_at timestamp,
ep_diag_confirm_at timestamp,
ep_flag varchar(8),
ep_freq_flag varchar(8),
ep_3m_aedstd_flag varchar(8),
ep_3m_flag varchar(8),
ep_aedsae_flag varchar(8),
ep_etiex_flag varchar(8),
ep_psyscr_flag varchar(8),
ep_wca_preg_flag varchar(8),
ep_wca_flag varchar(8),
ep_ele_surg_flag varchar(8),
ep_ele_surg_dth_flag varchar(8),
ep_surg_flag varchar(8),
ep_surg_comp_flag varchar(8),
ep_surg_path_flag varchar(8),
ep_surg_aedcont_flag varchar(8),
cse_flag varchar(8),
cse_ctrl1h_flag varchar(8),
cse_initrx_flag varchar(8),
cse_eegmon_flag varchar(8),
cse_nimg_flag varchar(8),
cse_csf_flag varchar(8),
cse_etiol_flag varchar(8),
cse_dth_flag varchar(8),
rcse_flag varchar(8),
rcse_anesrx_flag varchar(8),
rcse_intub_flag varchar(8),
death_at timestamp,
cse_dth30d_flag varchar(8),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_99_final
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code,
surg_type_no,
surg_type_name,
seizure_onset_at,
seizure_control_at,
ep_diag_confirm_at,
ep_flag,
ep_freq_flag,
ep_3m_aedstd_flag,
ep_3m_flag,
ep_aedsae_flag,
ep_etiex_flag,
ep_psyscr_flag,
ep_wca_preg_flag,
ep_wca_flag,
ep_ele_surg_flag,
ep_ele_surg_dth_flag,
ep_surg_flag,
ep_surg_comp_flag,
ep_surg_path_flag,
ep_surg_aedcont_flag,
cse_flag,
cse_ctrl1h_flag,
cse_initrx_flag,
cse_eegmon_flag,
cse_nimg_flag,
cse_csf_flag,
cse_etiol_flag,
cse_dth_flag,
rcse_flag,
rcse_anesrx_flag,
rcse_intub_flag,
death_at,
cse_dth30d_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
b.encounter_type_no AS encounter_type_no,
b.encounter_type_name AS encounter_type_name,
b.person_id AS person_id,
b.full_name AS full_name,
b.birth_date AS birth_date,
b.gender_code AS gender_code,
b.gender_no AS gender_no,
b.gender_name AS gender_name,
b.record_at AS record_at,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
b.admit_at AS admit_at,
b.discharge_at AS discharge_at,
s.surg_start_at AS surg_start_at,
s.surg_end_at AS surg_end_at,
s.surg_oprt_code AS surg_oprt_code,
s.surg_oprt_no AS surg_oprt_no,
s.surg_oprt_name AS surg_oprt_name,
s.surg_type_code AS surg_type_code,
surg_type_vs.value_no AS surg_type_no,
surg_type_vs.value_desc AS surg_type_name,
em.seizure_onset_at AS seizure_onset_at,
em.seizure_control_at AS seizure_control_at,
ef.ep_diag_confirm_at AS ep_diag_confirm_at,
CASE 
WHEN COALESCE(d.ep_dx,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ep_flag,
CASE 
WHEN COALESCE(ef.type_cnt,
     0) >= 1
AND (COALESCE(ef.t_shishen,
     0) = 0 
OR COALESCE(ef.freq_shishen,
     0) = 1)
AND (COALESCE(ef.t_jizhenluan,
     0) = 0 
OR COALESCE(ef.freq_jizhenluan,
     0) = 1)
AND (COALESCE(ef.t_qiangzhi,
     0) = 0 
OR COALESCE(ef.freq_qiangzhi,
     0) = 1)
AND (COALESCE(ef.t_jiandan,
     0) = 0 
OR COALESCE(ef.freq_jiandan,
     0) = 1)
AND (COALESCE(ef.t_fuzha,
     0) = 0 
OR COALESCE(ef.freq_fuzha,
     0) = 1)
AND (COALESCE(ef.t_qita,
     0) = 0 
OR COALESCE(ef.freq_qita,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS ep_freq_flag,
CASE 
WHEN ef.ep_diag_confirm_at IS NOT NULL
AND b.admit_at IS NOT NULL
AND ef.ep_diag_confirm_at <= b.admit_at - INTERVAL '3 month'
AND (COALESCE(o.has_aed,
     0) = 1 
OR COALESCE(o.has_aed_discharge,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS ep_3m_aedstd_flag,
CASE 
WHEN ef.ep_diag_confirm_at IS NOT NULL
AND b.admit_at IS NOT NULL
AND ef.ep_diag_confirm_at <= b.admit_at - INTERVAL '3 month'
THEN '98175' 
ELSE '98176' 
END AS ep_3m_flag,
CASE 
WHEN COALESCE(o.has_aed,
     0) = 1 
AND COALESCE(ef.aedsae,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ep_aedsae_flag,
CASE 
WHEN COALESCE(x.img_published,
     0) = 1 
AND COALESCE(x.eeg_published,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ep_etiex_flag,
CASE 
WHEN COALESCE(nu.psych_screen,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ep_psyscr_flag,
CASE 
WHEN COALESCE(sec.menses_cnt,
     0) >= 1
AND COALESCE(sec.menses_menopause_cnt,
     0) = 0
AND b.gender_code = '956524'
AND b.birth_date IS NOT NULL
AND b.admit_at >= CAST(b.birth_date AS TIMESTAMP) + INTERVAL '18 year'
AND b.admit_at < CAST(b.birth_date AS TIMESTAMP) + INTERVAL '45 year'
AND (COALESCE(nu.preg_edu_nursing,
     0) = 1 
OR COALESCE(ef.preg_edu_emr,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS ep_wca_preg_flag,
CASE 
WHEN COALESCE(sec.menses_cnt,
     0) >= 1
AND COALESCE(sec.menses_menopause_cnt,
     0) = 0
AND b.gender_code = '956524'
AND b.birth_date IS NOT NULL
AND b.admit_at >= CAST(b.birth_date AS TIMESTAMP) + INTERVAL '18 year'
AND b.admit_at < CAST(b.birth_date AS TIMESTAMP) + INTERVAL '45 year'
THEN '98175' 
ELSE '98176' 
END AS ep_wca_flag,
CASE 
WHEN COALESCE(s.ep_surg_cnt,
     0) >= 1 
AND COALESCE(b.emergency_path,
     0) = 0 
THEN '98175' 
ELSE '98176' 
END AS ep_ele_surg_flag,
CASE 
WHEN COALESCE(s.ep_surg_cnt,
     0) >= 1 
AND COALESCE(b.emergency_path,
     0) = 0 
AND b.discharge_type_code = '136924' 
THEN '98175' 
ELSE '98176' 
END AS ep_ele_surg_dth_flag,
CASE 
WHEN COALESCE(s.ep_surg_cnt,
     0) >= 1 
THEN '98175' 
ELSE '98176' 
END AS ep_surg_flag,
CASE 
WHEN COALESCE(s.ep_surg_cnt,
     0) >= 1 
AND COALESCE(d.surg_comp_dx,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ep_surg_comp_flag,
CASE 
WHEN COALESCE(s.ep_surg_cnt,
     0) >= 1 
AND COALESCE(rp.path_clear,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ep_surg_path_flag,
CASE 
WHEN COALESCE(s.ep_surg_cnt,
     0) >= 1 
AND COALESCE(o.has_aed_discharge,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS ep_surg_aedcont_flag,
CASE 
WHEN COALESCE(d.cse_dx,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cse_flag,
CASE 
WHEN em.seizure_onset_at IS NOT NULL
AND em.seizure_control_at IS NOT NULL
AND em.seizure_control_at >= em.seizure_onset_at
AND em.seizure_control_at <= em.seizure_onset_at + INTERVAL '60 minute'
THEN '98175' 
ELSE '98176' 
END AS cse_ctrl1h_flag,
CASE 
WHEN COALESCE(o.has_initrx,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cse_initrx_flag,
CASE 
WHEN COALESCE(x.eeg_24h,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cse_eegmon_flag,
CASE 
WHEN COALESCE(x.nimg_72h,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cse_nimg_flag,
CASE 
WHEN COALESCE(rp.csf_routine,
     0) = 1
AND COALESCE(rp.csf_bio,
     0) = 1
AND COALESCE(rp.csf_cyto,
     0) = 1
AND COALESCE(rp.csf_patho,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cse_csf_flag,
CASE 
WHEN COALESCE(ef.cse_etiol,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cse_etiol_flag,
CASE 
WHEN b.discharge_type_code = '136924' 
THEN '98175' 
ELSE '98176' 
END AS cse_dth_flag,
CASE 
WHEN COALESCE(d.cse_dx,
     0) = 1
AND (
COALESCE(d.rcse_desc,
     0) = 1
OR (
COALESCE(o.weight_kg,
     0) > 0
AND (
(
COALESCE(o.mid_bolus_mg,
     0) >= 0.2 * o.weight_kg
AND COALESCE(o.mid_pump_rate,
     0) >= 0.05 * o.weight_kg
AND o.mid_pump_at >= o.mid_bolus_at
)
OR (
COALESCE(o.prop_bolus_mg,
     0) >= 2 * o.weight_kg
AND COALESCE(o.prop_extra_mg,
     0) >= 1 * o.weight_kg
AND o.prop_extra_at >= o.prop_bolus_at
AND COALESCE(o.prop_pump_rate,
     0) >= 1 * o.weight_kg
AND o.prop_pump_at >= o.prop_extra_at
)
)
)
)
THEN '98175' 
ELSE '98176' 
END AS rcse_flag,
CASE 
WHEN COALESCE(o.has_anes_drug,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS rcse_anesrx_flag,
CASE 
WHEN COALESCE(o.has_intub_mv,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS rcse_intub_flag,
CASE 
WHEN b.discharge_type_code = '136924' 
THEN b.discharge_at 
END AS death_at,
CASE 
WHEN COALESCE(fu.fu30_death,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS cse_dth30d_flag,
'1' AS current_status,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
0 AS is_del,
b.created_at AS created_at,
COALESCE(b.modified_at,
     b.created_at) AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
NOW() AS local_created_at,
NOW() AS local_modified_at,
CAST(b.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_02_dx d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_03_surg s
ON b.source_encounter_id = s.source_encounter_id
AND b.source_hospital_soid = s.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_04_order o
ON b.source_encounter_id = o.source_encounter_id
AND b.source_hospital_soid = o.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_05_exam x
ON b.source_encounter_id = x.source_encounter_id
AND b.source_hospital_soid = x.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_06_report rp
ON b.source_encounter_id = rp.source_encounter_id
AND b.source_hospital_soid = rp.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec sec
ON b.source_encounter_id = sec.source_encounter_id
AND b.source_hospital_soid = sec.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag ef
ON b.source_encounter_id = ef.source_encounter_id
AND b.source_hospital_soid = ef.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_10_nursing nu
ON b.source_encounter_id = nu.source_encounter_id
AND b.source_hospital_soid = nu.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_11_emg em
ON b.source_encounter_id = em.source_encounter_id
AND b.source_hospital_soid = em.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_12_fu fu
ON b.source_encounter_id = fu.source_encounter_id
AND b.source_hospital_soid = fu.source_hospital_soid
LEFT JOIN public.value_set surg_type_vs
ON s.surg_type_code = surg_type_vs.value_id
WHERE
COALESCE(d.ep_dx,
     0) = 1
OR COALESCE(d.cse_dx,
     0) = 1;
CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_99_final_key
ON tmp.tmp_neu_qctag_inp_ep_cse_99_final
(
encounter_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.NEU_QCTAG_INP_EP_CSE t
USING tmp.tmp_neu_qctag_inp_ep_cse_main m
WHERE
t.encounter_id = m.encounter_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.NEU_QCTAG_INP_EP_CSE
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code,
surg_type_no,
surg_type_name,
seizure_onset_at,
seizure_control_at,
ep_diag_confirm_at,
ep_flag,
ep_freq_flag,
ep_3m_aedstd_flag,
ep_3m_flag,
ep_aedsae_flag,
ep_etiex_flag,
ep_psyscr_flag,
ep_wca_preg_flag,
ep_wca_flag,
ep_ele_surg_flag,
ep_ele_surg_dth_flag,
ep_surg_flag,
ep_surg_comp_flag,
ep_surg_path_flag,
ep_surg_aedcont_flag,
cse_flag,
cse_ctrl1h_flag,
cse_initrx_flag,
cse_eegmon_flag,
cse_nimg_flag,
cse_csf_flag,
cse_etiol_flag,
cse_dth_flag,
rcse_flag,
rcse_anesrx_flag,
rcse_intub_flag,
death_at,
cse_dth30d_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.encounter_id AS encounter_id,
     -- 就诊ID
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编号
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称
f.person_id AS person_id,
     -- 患者ID
f.full_name AS full_name,
     -- 患者姓名
f.birth_date AS birth_date,
     -- 出生日期
f.gender_code AS gender_code,
     -- 性别代码
f.gender_no AS gender_no,
     -- 性别编号
f.gender_name AS gender_name,
     -- 性别名称
f.record_at AS record_at,
     -- 记录时间
f.dept_id AS dept_id,
     -- 科室ID
f.dept_no AS dept_no,
     -- 科室编号
f.dept_name AS dept_name,
     -- 科室名称
f.admit_at AS admit_at,
     -- 入院时间
f.discharge_at AS discharge_at,
     -- 出院时间
f.surg_start_at AS surg_start_at,
     -- 手术开始时间
f.surg_end_at AS surg_end_at,
     -- 手术结束时间
f.surg_oprt_code AS surg_oprt_code,
     -- 手术操作代码
f.surg_oprt_no AS surg_oprt_no,
     -- 手术操作编号
f.surg_oprt_name AS surg_oprt_name,
     -- 手术操作名称
f.surg_type_code AS surg_type_code,
     -- 手术类型代码
f.surg_type_no AS surg_type_no,
     -- 手术类型编号
f.surg_type_name AS surg_type_name,
     -- 手术类型名称
f.seizure_onset_at AS seizure_onset_at,
     -- 癫痫发作时间
f.seizure_control_at AS seizure_control_at,
     -- 癫痫发作控制时间
f.ep_diag_confirm_at AS ep_diag_confirm_at,
     -- 癫痫确诊时间
f.ep_flag AS ep_flag,
     -- 癫痫病例标志，术语值域：是=98175，否=98176
f.ep_freq_flag AS ep_freq_flag,
     -- 癫痫+发作频率记录标志，术语值域：是=98175，否=98176
f.ep_3m_aedstd_flag AS ep_3m_aedstd_flag,
     -- 癫痫+确诊3月及以上+抗癫痫药物规范标志，术语值域：是=98175，否=98176
f.ep_3m_flag AS ep_3m_flag,
     -- 癫痫+确诊3月及以上标志，术语值域：是=98175，否=98176
f.ep_aedsae_flag AS ep_aedsae_flag,
     -- 癫痫+抗癫痫药物严重不良反应标志，术语值域：是=98175，否=98176
f.ep_etiex_flag AS ep_etiex_flag,
     -- 癫痫+病因学检查完成标志，术语值域：是=98175，否=98176
f.ep_psyscr_flag AS ep_psyscr_flag,
     -- 癫痫+精神行为共患病筛查标志，术语值域：是=98175，否=98176
f.ep_wca_preg_flag AS ep_wca_preg_flag,
     -- 癫痫+育龄期女性+妊娠宣教标志，术语值域：是=98175，否=98176
f.ep_wca_flag AS ep_wca_flag,
     -- 癫痫+育龄期女性标志，术语值域：是=98175，否=98176
f.ep_ele_surg_flag AS ep_ele_surg_flag,
     -- 癫痫+择期+手术标志，术语值域：是=98175，否=98176
f.ep_ele_surg_dth_flag AS ep_ele_surg_dth_flag,
     -- 癫痫+择期手术+在院死亡标志，术语值域：是=98175，否=98176
f.ep_surg_flag AS ep_surg_flag,
     -- 癫痫+手术标志，术语值域：是=98175，否=98176
f.ep_surg_comp_flag AS ep_surg_comp_flag,
     -- 癫痫+手术+术后并发症标志，术语值域：是=98175，否=98176
f.ep_surg_path_flag AS ep_surg_path_flag,
     -- 癫痫+手术+术后病理明确标志，术语值域：是=98175，否=98176
f.ep_surg_aedcont_flag AS ep_surg_aedcont_flag,
     -- 癫痫+手术+继续抗癫痫药物标志，术语值域：是=98175，否=98176
f.cse_flag AS cse_flag,
     -- 惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
f.cse_ctrl1h_flag AS cse_ctrl1h_flag,
     -- 惊厥性癫痫持续状态+1小时内发作控制标志，术语值域：是=98175，否=98176
f.cse_initrx_flag AS cse_initrx_flag,
     -- 惊厥性癫痫持续状态+初始治疗标准方案标志，术语值域：是=98175，否=98176
f.cse_eegmon_flag AS cse_eegmon_flag,
     -- 惊厥性癫痫持续状态+入院24小时内脑电监测标志，术语值域：是=98175，否=98176
f.cse_nimg_flag AS cse_nimg_flag,
     -- 惊厥性癫痫持续状态+入院72小时内神经影像检查标志，术语值域：是=98175，否=98176
f.cse_csf_flag AS cse_csf_flag,
     -- 惊厥性癫痫持续状态+入院72小时内脑脊液检查标志，术语值域：是=98175，否=98176
f.cse_etiol_flag AS cse_etiol_flag,
     -- 惊厥性癫痫持续状态+病因明确标志，术语值域：是=98175，否=98176
f.cse_dth_flag AS cse_dth_flag,
     -- 惊厥性癫痫持续状态+在院死亡标志，术语值域：是=98175，否=98176
f.rcse_flag AS rcse_flag,
     -- 难治性惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
f.rcse_anesrx_flag AS rcse_anesrx_flag,
     -- 难治性惊厥性癫痫持续状态+麻醉药物应用标志，术语值域：是=98175，否=98176
f.rcse_intub_flag AS rcse_intub_flag,
     -- 难治性惊厥性癫痫持续状态+气管插管/机械通气标志，术语值域：是=98175，否=98176
f.death_at AS death_at,
     -- 死亡时间
f.cse_dth30d_flag AS cse_dth30d_flag,
     -- 惊厥性癫痫持续状态+出院30天内死亡标志，术语值域：是=98175，否=98176
f.current_status AS current_status,
     -- 当前状态
f.hospital_area_id AS hospital_area_id,
     -- 院区ID
f.hospital_area_no AS hospital_area_no,
     -- 院区编号
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医院范围SOID
f.hospital_soid AS hospital_soid,
     -- 医院SOID
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 删除标志
f.created_at AS created_at,
     -- 创建时间
f.modified_at AS modified_at,
     -- 修改时间
f.sys_data_source AS sys_data_source,
     -- 系统数据来源
f.is_sync AS is_sync,
     -- 同步标志
f.local_created_at AS local_created_at,
     -- 本地创建时间
f.local_modified_at AS local_modified_at,
     -- 本地修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表创建时间
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM (
SELECT
t.encounter_id,
t.encounter_type_code,
t.encounter_type_no,
t.encounter_type_name,
t.person_id,
t.full_name,
t.birth_date,
t.gender_code,
t.gender_no,
t.gender_name,
t.record_at,
t.dept_id,
t.dept_no,
t.dept_name,
t.admit_at,
t.discharge_at,
t.surg_start_at,
t.surg_end_at,
t.surg_oprt_code,
t.surg_oprt_no,
t.surg_oprt_name,
t.surg_type_code,
t.surg_type_no,
t.surg_type_name,
t.seizure_onset_at,
t.seizure_control_at,
t.ep_diag_confirm_at,
t.ep_flag,
t.ep_freq_flag,
t.ep_3m_aedstd_flag,
t.ep_3m_flag,
t.ep_aedsae_flag,
t.ep_etiex_flag,
t.ep_psyscr_flag,
t.ep_wca_preg_flag,
t.ep_wca_flag,
t.ep_ele_surg_flag,
t.ep_ele_surg_dth_flag,
t.ep_surg_flag,
t.ep_surg_comp_flag,
t.ep_surg_path_flag,
t.ep_surg_aedcont_flag,
t.cse_flag,
t.cse_ctrl1h_flag,
t.cse_initrx_flag,
t.cse_eegmon_flag,
t.cse_nimg_flag,
t.cse_csf_flag,
t.cse_etiol_flag,
t.cse_dth_flag,
t.rcse_flag,
t.rcse_anesrx_flag,
t.rcse_intub_flag,
t.death_at,
t.cse_dth30d_flag,
t.current_status,
t.hospital_area_id,
t.hospital_area_no,
t.hosp_scope_soid,
t.hospital_soid,
t.sys_soid,
t.is_del,
t.created_at,
t.modified_at,
t.sys_data_source,
t.is_sync,
t.local_created_at,
t.local_modified_at,
t.source_table_created_at,
t.local_table_created_at,
ROW_NUMBER() OVER (
PARTITION BY t.encounter_id,
     t.sys_soid,
     t.hosp_scope_soid
ORDER BY t.created_at DESC NULLS LAST,
     t.modified_at DESC NULLS LAST
) AS rn
FROM tmp.tmp_neu_qctag_inp_ep_cse_99_final t
) f
WHERE f.rn = 1
;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_99_final;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_12_fu;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_11_emg;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_10_nursing;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_06_report;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_05_exam;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_04_order;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_03_surg;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_02_dx;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_01_base;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_main;
```

## 子作业 5 (job501349900375025667 - NEU_QCTAG_INP_PD_60)

目标表：PUBLIC.NEU_QCTAG_INP_PD


```sql
-- ============================================================
-- NEU_QCTAG_INP_PD 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_PD
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_PD，第159-191行）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_pd，现场 58 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 行粒度: 一行一次病案首页已提交的住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表严格沿用 ODS_SQL 列指定的表（逐条对应，不做“标准源替换”）:
--   病案首页主表      ods_win60.mahp_dmts_main m            （主实体、出院日期、出院科室、离院方式、病案状态门禁）
--   病案首页诊断表    ods_win60.mahp_dmts_icd_diagnosis dg   （主要诊断 957005，G20 帕金森病）
--   病案患者表        ods_win60.mahp_dmts_patient pt         （性别、出生日期，ODS_SQL 只做计数，人口学字段由本表落地）
--   病案首页手术表    ods_win60.mahp_dmts_icd_operation io    （目标手术字段落地，PD 指标不依赖手术口径）
--   病历表单          ods_win60.inpatient_emr_set es         （入院记录/出院记录/病程记录标题与量表标题）
--   病历内容          ods_win60.inpatient_emr_content ec      （核心证据、支持证据、左旋多巴试验、运动并发症文本）
--   住院医嘱          ods_win60.inp_cli_order co + ods_win60.inp_cli_order_item oi
--   科室字典          ods_win60.organization od               （康复评定执行科室名称）
--   检查报告          public.medtech_ris_report mr             （头颅 MRI/CT 报告状态；HDW 口径表，替换 ods_win60.medtech_report）
--   住院就诊主表      ods_win60.inpatient_encounter ie        （仅补齐目标 ENCOUNTER_TYPE_*，病案首页表无就诊类型字段）
-- ============================================================
-- ============================================================
-- ODS→HDW 替换（2026-12）：
--   ods_win60.medtech_report → public.medtech_ris_report（检查报告，HDW 口径表）
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、release_at→public_at、
--            lake_modified_at→local_table_created_at::timestamp。
--   报告状态过滤（长码）：只统计已发布（medtech_rpt_status = '436610'）；不再使用短码状态条件。
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   PD_FLAG          帕金森病病例标志：主要诊断 diagnosis_type_code = 957005 且 diagnosis_no LIKE 'G20%'
--   PD_STDDX_FLAG    规范诊断标准使用标志：入院记录/出院记录同时命中核心必备证据与支持证据（标签需求口径）
--   PD_MRICT_FLAG    头颅 MRI/CT 完成：医嘱项目含头颅 MRI/CT，且对应检查报告状态为已发布/已审核
--   PD_LDOPA_FLAG    急性左旋多巴试验完成：出院记录/出院小结/病程记录文本含“急性左旋多巴试验”
--   PD_HYST_FLAG     Hoehn-Yahr 分期完成：病程记录文本含“Hoehn”
--   PD_UPDRS_FLAG    全面神经功能缺损评估完成：病历表单标题含 UPDRS
--   PD_MCSCR_FLAG    运动并发症筛查完成：病历表单标题命中 UPDRS/AIMS/RDRS/Obeso/CDRS/PDYS/UDysRS 等量表
--   PD_COGSCR_FLAG   认知功能障碍筛查完成：病历表单标题命中 MMSE 或 MoCA 系列量表
--   PD_OHSCR_FLAG    体位性低血压筛查完成：病历文本存在卧立位血压记录（体温单结构化来源未部署，按标签需求文本落地）
--   PD_MC_FLAG       运动并发症标志：入院记录/出院记录/病程记录/查房记录/会诊记录文本命中症状波动或异动症
--   PD_MC_DBS_FLAG   运动并发症且完成 DBS 适应症筛选评估：运动并发症标志成立且病历表单含帕金森病评定量表/UPDRS
--   PD_REHAB_FLAG    康复评估完成：康复评定医嘱且执行科室名称含“康复”
--   PD_ADSCR_FLAG    焦虑抑郁症状筛查完成：病历表单标题同时命中焦虑量表与抑郁量表
-- ============================================================
-- 口径说明:
-- 1. 统计期: 指标统计时间为出院时间，ODS_SQL 用 2026-01-01 至 2027-01-01 固定区间。本抽取为增量取数，
--    不在抽取阶段裁剪统计期，出院时间已落入 DISCHARGE_AT，由 BI 按分析期汇总。
-- 2. 病案口径保留: 主口径限定 mahp_status = 958566（病案室已提交）与 is_del = 0，与 ODS_SQL 一致。
-- 3. 主诊断取 mahp_dmts_icd_diagnosis.diagnosis_type_code = 957005（主要诊断），不使用旧值 1。
-- 4. 院区/机构: m.hospital_area_id 经 public.basedata_organization.code 映射为 hos.id，记 HOSPITAL_SOID；
--    m.hospital_soid 经 public.basedata_organization.code 映射为 org.id，记 HOSP_SCOPE_SOID，取不到时记 '1'。
-- 5. 手术字段取本次住院最早一台病案手术；手术类型值域 97776，日间手术记 399623259、急诊手术记 138380、其余记 138378。
-- 6. Hoehn-Yahr 分期与 UPDRS/MMSE/MoCA 分值从病历文本抽取，未取到时为空值（目标字段可空）。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_main;
CREATE TABLE tmp.tmp_neu_qctag_inp_pd_main
(
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
hospital_soid varchar(64),
hosp_scope_soid varchar(64),
sys_soid varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_pd_main
(
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
encounter_id,
hospital_soid,
hosp_scope_soid,
sys_soid
)
SELECT DISTINCT
u.source_mahp_dmts_id,
u.source_encounter_id,
u.source_hospital_soid,
u.encounter_id,
u.hospital_soid,
u.hosp_scope_soid,
u.sys_soid
FROM (
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
ON m.mahp_dmts_id = pt.mahp_dmts_id
AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
pt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dg
ON m.mahp_dmts_id = dg.mahp_dmts_id
AND m.hospital_soid = dg.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
dg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
ON m.mahp_dmts_id = io.mahp_dmts_id
AND m.hospital_soid = io.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
io.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.encounter_id = es.encounter_id
AND m.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_content ec
ON m.encounter_id = ec.encounter_id
AND m.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.encounter_id = oi.encounter_id
AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.organization od
ON co.exec_dept_id = od.org_id
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR od.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION ALL
SELECT
m.mahp_dmts_id AS source_mahp_dmts_id,
m.encounter_id AS source_encounter_id,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(m.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
INNER JOIN public.medtech_ris_report mr
ON CAST(m.encounter_id AS VARCHAR) = mr.encounter_id
AND mr.hospital_soid = CAST(org.id AS VARCHAR)
WHERE
mr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
) u;
CREATE INDEX idx_tmp_neu_qctag_inp_pd_main_key
ON tmp.tmp_neu_qctag_inp_pd_main
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_01_base;
CREATE TABLE tmp.tmp_neu_qctag_inp_pd_01_base
(
source_encounter_id numeric,
source_hospital_soid numeric,
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
admit_at timestamp,
discharge_at timestamp,
discharge_type_code varchar(64),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
source_table_created_at varchar(64),
local_created_at timestamp,
local_modified_at timestamp
);
INSERT INTO tmp.tmp_neu_qctag_inp_pd_01_base
(
source_encounter_id,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
discharge_type_code,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
source_table_created_at,
local_created_at,
local_modified_at
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
m.encounter_id,
CAST(MAX(ie.encounter_type_code) AS VARCHAR(64)) AS encounter_type_code,
MAX(enc_type_vs.value_no) AS encounter_type_no,
MAX(enc_type_vs.value_desc) AS encounter_type_name,
CAST(MAX(mm.person_id) AS VARCHAR(64)) AS person_id,
MAX(mm.full_name) AS full_name,
CAST(MAX(pt.birth_date) AS DATE) AS birth_date,
CAST(MAX(pt.gender_code) AS VARCHAR(64)) AS gender_code,
MAX(gender_vs.value_no) AS gender_no,
MAX(gender_vs.value_desc) AS gender_name,
MAX(COALESCE(mm.modified_at,
     mm.created_at,
     mm.discharged_date)) AS record_at,
CAST(MAX(mm.discharged_dept_id) AS VARCHAR(64)) AS dept_id,
MAX(mm.discharged_dept_no) AS dept_no,
MAX(mm.discharged_dept_name) AS dept_name,
MAX(COALESCE(mm.admitted_at,
     mm.admitted_date)) AS admit_at,
MAX(mm.discharged_date) AS discharge_at,
CAST(MAX(mm.discharge_type_code) AS VARCHAR(64)) AS discharge_type_code,
MAX(mm.patient_inpat_status_name) AS current_status,
CAST(MAX(mm.hospital_area_id) AS VARCHAR(64)) AS hospital_area_id,
CAST(MAX(mm.hospital_area_id) AS VARCHAR(64)) AS hospital_area_no,
MAX(m.hosp_scope_soid) AS hosp_scope_soid,
MAX(m.hospital_soid) AS hospital_soid,
MAX(m.sys_soid) AS sys_soid,
CAST(MAX(COALESCE(mm.is_del,
     0)) AS SMALLINT) AS is_del,
MAX(COALESCE(mm.created_at,
     mm.lake_modified_at)) AS created_at,
MAX(COALESCE(mm.modified_at,
     mm.lake_modified_at)) AS modified_at,
CAST(MAX(mm.lake_modified_at) AS VARCHAR(64)) AS source_table_created_at,
clock_timestamp() AS local_created_at,
clock_timestamp() AS local_modified_at
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.mahp_dmts_main mm
ON m.source_mahp_dmts_id = mm.mahp_dmts_id
AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
ON mm.mahp_dmts_id = pt.mahp_dmts_id
AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
ON mm.encounter_id = ie.encounter_id
AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
COALESCE(mm.is_del,
     0) = 0
AND mm.mahp_status = 958566
AND mm.discharged_date IS NOT NULL
AND COALESCE(pt.is_del,
     0) = 0
AND COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid,
m.encounter_id
;
CREATE INDEX idx_tmp_neu_qctag_inp_pd_01_base_key
ON tmp.tmp_neu_qctag_inp_pd_01_base
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_02_diag;
CREATE TABLE tmp.tmp_neu_qctag_inp_pd_02_diag
(
source_encounter_id numeric,
source_hospital_soid numeric,
has_pd integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_pd_02_diag
(
source_encounter_id,
source_hospital_soid,
has_pd
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN dg.diagnosis_type_code = 957005 
AND dg.diagnosis_no LIKE 'G20%' 
THEN 1 
ELSE 0 
END) AS has_pd
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dg
ON m.source_mahp_dmts_id = dg.mahp_dmts_id
AND m.source_hospital_soid = dg.hospital_soid
WHERE
COALESCE(dg.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_pd_02_diag_key
ON tmp.tmp_neu_qctag_inp_pd_02_diag
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_03_surg;
CREATE TABLE tmp.tmp_neu_qctag_inp_pd_03_surg
(
source_encounter_id numeric,
source_hospital_soid numeric,
surg_start_at timestamp,
surg_end_at timestamp,
surg_oprt_code varchar(64),
surg_oprt_no varchar(128),
surg_oprt_name varchar(256),
surg_type_code varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_pd_03_surg
(
source_encounter_id,
source_hospital_soid,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
(ARRAY_AGG(COALESCE(io.operation_start_at,
     io.operation_performed_at) 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.seq_no))[1] AS surg_start_at,
(ARRAY_AGG(io.operation_end_at 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.seq_no))[1] AS surg_end_at,
CAST((ARRAY_AGG(io.operation_code 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.seq_no))[1] AS VARCHAR(64)) AS surg_oprt_code,
(ARRAY_AGG(io.operation_no 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.seq_no))[1] AS surg_oprt_no,
(ARRAY_AGG(io.operation_name 
ORDER BY COALESCE(io.operation_start_at,
     io.operation_performed_at),
     io.seq_no))[1] AS surg_oprt_name,
CASE
WHEN MAX(
CASE 
WHEN COALESCE(io.days_urgery_flag,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '399623259'
WHEN MAX(
CASE 
WHEN COALESCE(io.emergency_operation_flag,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '138380'
ELSE '138378'
END AS surg_type_code
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
ON m.source_mahp_dmts_id = io.mahp_dmts_id
AND m.source_hospital_soid = io.hospital_soid
WHERE
COALESCE(io.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_pd_03_surg_key
ON tmp.tmp_neu_qctag_inp_pd_03_surg
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_04_emr;
CREATE TABLE tmp.tmp_neu_qctag_inp_pd_04_emr
(
source_encounter_id numeric,
source_hospital_soid numeric,
has_pd_core_evidence integer,
has_pd_support_evidence integer,
has_ldopa integer,
has_hyst integer,
has_updrs_form integer,
has_mcscr integer,
has_mmse integer,
has_moca integer,
has_anxiety integer,
has_depression integer,
has_mc integer,
has_mc_dbs_form integer,
has_ohscr integer,
hoehn_yahr_stage varchar(64),
updrs_score numeric(9,
     2),
mmse_score numeric(9,
     2),
moca_score numeric(9,
     2)
);
INSERT INTO tmp.tmp_neu_qctag_inp_pd_04_emr
(
source_encounter_id,
source_hospital_soid,
has_pd_core_evidence,
has_pd_support_evidence,
has_ldopa,
has_hyst,
has_updrs_form,
has_mcscr,
has_mmse,
has_moca,
has_anxiety,
has_depression,
has_mc,
has_mc_dbs_form,
has_ohscr,
hoehn_yahr_stage,
updrs_score,
mmse_score,
moca_score
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|出院小结)'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '(静止性震颤|运动迟缓|肌强直|肌肉僵硬|姿势不稳|平衡障碍)'
THEN 1 
ELSE 0 
END) AS has_pd_core_evidence,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|出院小结)'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~* '(UPDRS|多巴胺能药物有效|左旋多巴治疗有效|改善[[:space:]]*30%|左旋多巴诱发异动|剂峰异动|双相异动|异动症|剂末现象|开[[:space:]]*[-－]?[[:space:]]*关现象|开关现象|单侧起病|不对称起病|症状不对称|进行性加重|缓慢进展|逐渐加重)'
THEN 1 
ELSE 0 
END) AS has_pd_support_evidence,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(出院记录|出院小结|病程记录)'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '急性左旋多巴试验'
THEN 1 
ELSE 0 
END) AS has_ldopa,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '病程'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~ 'Hoehn'
THEN 1 
ELSE 0 
END) AS has_hyst,
MAX(
CASE 
WHEN es.inp_emr_set_title ~* 'UPDRS'
THEN 1 
ELSE 0 
END) AS has_updrs_form,
MAX(
CASE 
WHEN es.inp_emr_set_title ~* '(UPDRS|MDS[[:space:]]*[-－]?[[:space:]]*UPDRS|AIMS|异常不自主运动|RDRS|Rush|Obeso|CDRS|临床异动症|Lang[[:space:]]*[-－]?[[:space:]]*Fahn|PDYS|帕金森病异动症量表|UDysRS|统一异动症量表)'
THEN 1 
ELSE 0 
END) AS has_mcscr,
MAX(
CASE 
WHEN es.inp_emr_set_title ~* '(MMSE|简易智能?精神状态|简易精神状态量表|简易精神状态)'
THEN 1 
ELSE 0 
END) AS has_mmse,
MAX(
CASE 
WHEN es.inp_emr_set_title ~* '(MOCA|蒙特利尔认知)'
THEN 1 
ELSE 0 
END) AS has_moca,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(焦虑|贝克焦虑问卷|医院焦虑和抑郁量表|Zung自评焦虑和抑郁量表|Spielberger焦虑量表|汉密尔顿焦虑量表|HAMA)'
THEN 1 
ELSE 0 
END) AS has_anxiety,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(抑郁|汉密尔顿抑郁量表|HAMD|Beck抑郁问卷|BDI|医院焦虑抑郁量表|HADS|蒙哥马利－阿斯伯格抑郁量表|MADRS|老年抑郁量表|GDS)'
THEN 1 
ELSE 0 
END) AS has_depression,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|病程记录|查房记录|会诊记录)'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~* '(剂末现象|剂末恶化|剂末效应|开关现象|开[[:space:]]*[-－]?[[:space:]]*关现象|开期延迟|起效延迟|起效推迟|冻结现象|冻结步态|起步困难|迈步不能|夜间疗效减退|异动症|剂峰异动|剂峰舞蹈|双相异动|呼吸肌异动|关期肌张力障碍|舞蹈样动作|不自主运动|痛性痉挛|肌肉痉挛|肢体抽筋|dyskinesia)'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') !~ '(无|未见|未出现|否认|未诉|未发生|不存在|不伴)[^。；]{0,
    12}(剂末|开关|开[[:space:]]*[-－]?[[:space:]]*关|异动|冻结|肌张力障碍|抽筋|痉挛)'
THEN 1 
ELSE 0 
END) AS has_mc,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(帕金森病评定量表|UPDRS)'
THEN 1 
ELSE 0 
END) AS has_mc_dbs_form,
MAX(
CASE 
WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|病程记录|查房记录)'
AND (
COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '卧立位'
OR (
COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '(卧位|平卧)'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '(立位|站立|直立)'
AND COALESCE(ec.inp_emr_content_plain_text,
     '') ~ '血压'
)
)
THEN 1 
ELSE 0 
END) AS has_ohscr,
MAX(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text,
     '')) 
FROM 'HOEHN[^0-9]{0,
    20}([0-9]+(\.[0-9]+)?)')) AS hoehn_yahr_stage,
MAX(CAST(NULLIF(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text,
     '')) 
FROM 'UPDRS[^0-9]{0,
    20}([0-9]+(\.[0-9]+)?)'),
     '') AS NUMERIC)) AS updrs_score,
MAX(CAST(NULLIF(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text,
     '')) 
FROM 'MMSE[^0-9]{0,
    20}([0-9]+(\.[0-9]+)?)'),
     '') AS NUMERIC)) AS mmse_score,
MAX(CAST(NULLIF(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text,
     '')) 
FROM 'MOCA[^0-9]{0,
    20}([0-9]+(\.[0-9]+)?)'),
     '') AS NUMERIC)) AS moca_score
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.source_encounter_id = es.encounter_id
AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND ec.is_del = 0
WHERE
COALESCE(es.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_pd_04_emr_key
ON tmp.tmp_neu_qctag_inp_pd_04_emr
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_05_order;
CREATE TABLE tmp.tmp_neu_qctag_inp_pd_05_order
(
source_encounter_id numeric,
source_hospital_soid numeric,
has_mrict integer,
has_rehab integer
);
INSERT INTO tmp.tmp_neu_qctag_inp_pd_05_order
(
source_encounter_id,
source_hospital_soid,
has_mrict,
has_rehab
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MAX(
CASE 
WHEN oi.order_item_content ~* '(CT|MRI|磁共振|核磁)'
AND oi.order_item_content ~ '(头|颅|脑)'
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND mr.medtech_rpt_status = '436610'
THEN 1 
ELSE 0 
END) AS has_mrict,
MAX(
CASE 
WHEN oi.order_item_content ~ '康复评定'
AND COALESCE(co.cli_order_status,
     0) <> 98440
AND od.org_name LIKE '%康复%'
THEN 1 
ELSE 0 
END) AS has_rehab
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.organization od
ON co.exec_dept_id = od.org_id
AND od.is_del = 0
LEFT JOIN public.medtech_ris_report mr
ON mr.cli_order_requisition_no = co.cli_order_requisition_no
AND mr.encounter_id = m.encounter_id
AND mr.hospital_soid = m.hosp_scope_soid
AND mr.is_del = 0
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(co.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx_tmp_neu_qctag_inp_pd_05_order_key
ON tmp.tmp_neu_qctag_inp_pd_05_order
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_99_final;
CREATE TABLE tmp.tmp_neu_qctag_inp_pd_99_final
(
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
admit_at timestamp,
discharge_at timestamp,
surg_start_at timestamp,
surg_end_at timestamp,
surg_oprt_code varchar(64),
surg_oprt_no varchar(128),
surg_oprt_name varchar(256),
surg_type_code varchar(64),
surg_type_no varchar(64),
surg_type_name varchar(128),
hoehn_yahr_stage varchar(64),
updrs_score numeric(9,
     2),
mmse_score numeric(9,
     2),
moca_score numeric(9,
     2),
pd_stddx_flag varchar(8),
pd_flag varchar(8),
pd_mrict_flag varchar(8),
pd_ldopa_flag varchar(8),
pd_hyst_flag varchar(8),
pd_updrs_flag varchar(8),
pd_mcscr_flag varchar(8),
pd_cogscr_flag varchar(8),
pd_ohscr_flag varchar(8),
pd_mc_dbs_flag varchar(8),
pd_mc_flag varchar(8),
pd_rehab_flag varchar(8),
pd_adscr_flag varchar(8),
disch_death_flag varchar(8),
death_at timestamp,
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_neu_qctag_inp_pd_99_final
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code,
surg_type_no,
surg_type_name,
hoehn_yahr_stage,
updrs_score,
mmse_score,
moca_score,
pd_stddx_flag,
pd_flag,
pd_mrict_flag,
pd_ldopa_flag,
pd_hyst_flag,
pd_updrs_flag,
pd_mcscr_flag,
pd_cogscr_flag,
pd_ohscr_flag,
pd_mc_dbs_flag,
pd_mc_flag,
pd_rehab_flag,
pd_adscr_flag,
disch_death_flag,
death_at,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
b.encounter_id AS encounter_id,
b.encounter_type_code AS encounter_type_code,
b.encounter_type_no AS encounter_type_no,
b.encounter_type_name AS encounter_type_name,
b.person_id AS person_id,
b.full_name AS full_name,
b.birth_date AS birth_date,
b.gender_code AS gender_code,
b.gender_no AS gender_no,
b.gender_name AS gender_name,
b.record_at AS record_at,
b.dept_id AS dept_id,
b.dept_no AS dept_no,
b.dept_name AS dept_name,
b.admit_at AS admit_at,
b.discharge_at AS discharge_at,
s.surg_start_at AS surg_start_at,
s.surg_end_at AS surg_end_at,
s.surg_oprt_code AS surg_oprt_code,
s.surg_oprt_no AS surg_oprt_no,
s.surg_oprt_name AS surg_oprt_name,
s.surg_type_code AS surg_type_code,
st.value_no AS surg_type_no,
st.value_desc AS surg_type_name,
e.hoehn_yahr_stage AS hoehn_yahr_stage,
e.updrs_score AS updrs_score,
e.mmse_score AS mmse_score,
e.moca_score AS moca_score,
CASE 
WHEN COALESCE(e.has_pd_core_evidence,
     0) = 1 
AND COALESCE(e.has_pd_support_evidence,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_stddx_flag,
CASE 
WHEN COALESCE(d.has_pd,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_flag,
CASE 
WHEN COALESCE(o.has_mrict,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_mrict_flag,
CASE 
WHEN COALESCE(e.has_ldopa,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_ldopa_flag,
CASE 
WHEN COALESCE(e.has_hyst,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_hyst_flag,
CASE 
WHEN COALESCE(e.has_updrs_form,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_updrs_flag,
CASE 
WHEN COALESCE(e.has_mcscr,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_mcscr_flag,
CASE 
WHEN COALESCE(e.has_mmse,
     0) = 1 
OR COALESCE(e.has_moca,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_cogscr_flag,
CASE 
WHEN COALESCE(e.has_ohscr,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_ohscr_flag,
CASE 
WHEN COALESCE(e.has_mc,
     0) = 1 
AND COALESCE(e.has_mc_dbs_form,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_mc_dbs_flag,
CASE 
WHEN COALESCE(e.has_mc,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_mc_flag,
CASE 
WHEN COALESCE(o.has_rehab,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_rehab_flag,
CASE 
WHEN COALESCE(e.has_anxiety,
     0) = 1 
AND COALESCE(e.has_depression,
     0) = 1 
THEN '98175' 
ELSE '98176' 
END AS pd_adscr_flag,
CASE 
WHEN b.discharge_type_code IN ('136571',
     '136924') 
THEN '98175' 
ELSE '98176' 
END AS disch_death_flag,
CASE 
WHEN b.discharge_type_code IN ('136571',
     '136924') 
THEN b.discharge_at 
END AS death_at,
b.current_status AS current_status,
b.hospital_area_id AS hospital_area_id,
b.hospital_area_no AS hospital_area_no,
b.hosp_scope_soid AS hosp_scope_soid,
b.hospital_soid AS hospital_soid,
b.sys_soid AS sys_soid,
b.is_del AS is_del,
b.created_at AS created_at,
b.modified_at AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
b.local_created_at AS local_created_at,
b.local_modified_at AS local_modified_at,
b.source_table_created_at AS source_table_created_at,
TO_CHAR(b.local_created_at,
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at
FROM tmp.tmp_neu_qctag_inp_pd_01_base b
INNER JOIN tmp.tmp_neu_qctag_inp_pd_02_diag d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_pd_03_surg s
ON b.source_encounter_id = s.source_encounter_id
AND b.source_hospital_soid = s.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_pd_04_emr e
ON b.source_encounter_id = e.source_encounter_id
AND b.source_hospital_soid = e.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_pd_05_order o
ON b.source_encounter_id = o.source_encounter_id
AND b.source_hospital_soid = o.source_hospital_soid
LEFT JOIN public.value_set st
ON s.surg_type_code = st.value_id
WHERE
COALESCE(d.has_pd,
     0) = 1
;
CREATE INDEX idx_tmp_neu_qctag_inp_pd_99_final_key
ON tmp.tmp_neu_qctag_inp_pd_99_final
(
encounter_id,
sys_soid,
hosp_scope_soid
);
DELETE 
FROM public.neu_qctag_inp_pd t
USING tmp.tmp_neu_qctag_inp_pd_main m
WHERE
t.encounter_id = m.encounter_id
AND t.sys_soid = m.sys_soid
AND t.hosp_scope_soid = m.hosp_scope_soid
;
INSERT INTO public.neu_qctag_inp_pd
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
dept_id,
dept_no,
dept_name,
admit_at,
discharge_at,
surg_start_at,
surg_end_at,
surg_oprt_code,
surg_oprt_no,
surg_oprt_name,
surg_type_code,
surg_type_no,
surg_type_name,
hoehn_yahr_stage,
updrs_score,
mmse_score,
moca_score,
pd_stddx_flag,
pd_flag,
pd_mrict_flag,
pd_ldopa_flag,
pd_hyst_flag,
pd_updrs_flag,
pd_mcscr_flag,
pd_cogscr_flag,
pd_ohscr_flag,
pd_mc_dbs_flag,
pd_mc_flag,
pd_rehab_flag,
pd_adscr_flag,
disch_death_flag,
death_at,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.encounter_id AS encounter_id,
     -- 就诊ID
f.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no AS encounter_type_no,
     -- 就诊类型编号
f.encounter_type_name AS encounter_type_name,
     -- 就诊类型名称
f.person_id AS person_id,
     -- 患者ID
f.full_name AS full_name,
     -- 患者姓名
f.birth_date AS birth_date,
     -- 出生日期
f.gender_code AS gender_code,
     -- 性别代码
f.gender_no AS gender_no,
     -- 性别编号
f.gender_name AS gender_name,
     -- 性别名称
f.record_at AS record_at,
     -- 记录时间
f.dept_id AS dept_id,
     -- 科室ID
f.dept_no AS dept_no,
     -- 科室编号
f.dept_name AS dept_name,
     -- 科室名称
f.admit_at AS admit_at,
     -- 入院时间
f.discharge_at AS discharge_at,
     -- 出院时间
f.surg_start_at AS surg_start_at,
     -- 手术开始时间
f.surg_end_at AS surg_end_at,
     -- 手术结束时间
f.surg_oprt_code AS surg_oprt_code,
     -- 手术操作代码
f.surg_oprt_no AS surg_oprt_no,
     -- 手术操作编号
f.surg_oprt_name AS surg_oprt_name,
     -- 手术操作名称
f.surg_type_code AS surg_type_code,
     -- 手术类型代码
f.surg_type_no AS surg_type_no,
     -- 手术类型编号
f.surg_type_name AS surg_type_name,
     -- 手术类型名称
f.hoehn_yahr_stage AS hoehn_yahr_stage,
     -- Hoehn-Yahr分期
f.updrs_score AS updrs_score,
     -- UPDRS评分
f.mmse_score AS mmse_score,
     -- MMSE评分
f.moca_score AS moca_score,
     -- MoCA评分
f.pd_stddx_flag AS pd_stddx_flag,
     -- 帕金森病+规范诊断标志，术语值域：是=98175，否=98176
f.pd_flag AS pd_flag,
     -- 帕金森病病例标志，术语值域：是=98175，否=98176
f.pd_mrict_flag AS pd_mrict_flag,
     -- 帕金森病+头颅MRI/CT检查标志，术语值域：是=98175，否=98176
f.pd_ldopa_flag AS pd_ldopa_flag,
     -- 帕金森病+急性左旋多巴试验标志，术语值域：是=98175，否=98176
f.pd_hyst_flag AS pd_hyst_flag,
     -- 帕金森病+临床分期标志，术语值域：是=98175，否=98176
f.pd_updrs_flag AS pd_updrs_flag,
     -- 帕金森病+全面神经功能评估标志，术语值域：是=98175，否=98176
f.pd_mcscr_flag AS pd_mcscr_flag,
     -- 帕金森病+运动并发症筛查标志，术语值域：是=98175，否=98176
f.pd_cogscr_flag AS pd_cogscr_flag,
     -- 帕金森病+认知功能障碍筛查标志，术语值域：是=98175，否=98176
f.pd_ohscr_flag AS pd_ohscr_flag,
     -- 帕金森病+体位性低血压筛查标志，术语值域：是=98175，否=98176
f.pd_mc_dbs_flag AS pd_mc_dbs_flag,
     -- 帕金森病+运动并发症+DBS适应症评估标志，术语值域：是=98175，否=98176
f.pd_mc_flag AS pd_mc_flag,
     -- 帕金森病+运动并发症标志，术语值域：是=98175，否=98176
f.pd_rehab_flag AS pd_rehab_flag,
     -- 帕金森病+康复评估标志，术语值域：是=98175，否=98176
f.pd_adscr_flag AS pd_adscr_flag,
     -- 帕金森病+焦虑抑郁筛查标志，术语值域：是=98175，否=98176
f.disch_death_flag AS disch_death_flag,
     -- 出院死亡标志，术语值域：是=98175，否=98176
f.death_at AS death_at,
     -- 死亡时间
f.current_status AS current_status,
     -- 当前状态
f.hospital_area_id AS hospital_area_id,
     -- 院区ID
f.hospital_area_no AS hospital_area_no,
     -- 院区编号
f.hosp_scope_soid AS hosp_scope_soid,
     -- 医院范围SOID
f.hospital_soid AS hospital_soid,
     -- 医院SOID
f.sys_soid AS sys_soid,
     -- 系统SOID
f.is_del AS is_del,
     -- 删除标志
f.created_at AS created_at,
     -- 创建时间
f.modified_at AS modified_at,
     -- 修改时间
f.sys_data_source AS sys_data_source,
     -- 系统数据来源
f.is_sync AS is_sync,
     -- 同步标志
f.local_created_at AS local_created_at,
     -- 本地创建时间
f.local_modified_at AS local_modified_at,
     -- 本地修改时间
f.source_table_created_at AS source_table_created_at,
     -- 源表创建时间
f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM (
SELECT
t.encounter_id,
t.encounter_type_code,
t.encounter_type_no,
t.encounter_type_name,
t.person_id,
t.full_name,
t.birth_date,
t.gender_code,
t.gender_no,
t.gender_name,
t.record_at,
t.dept_id,
t.dept_no,
t.dept_name,
t.admit_at,
t.discharge_at,
t.surg_start_at,
t.surg_end_at,
t.surg_oprt_code,
t.surg_oprt_no,
t.surg_oprt_name,
t.surg_type_code,
t.surg_type_no,
t.surg_type_name,
t.hoehn_yahr_stage,
t.updrs_score,
t.mmse_score,
t.moca_score,
t.pd_stddx_flag,
t.pd_flag,
t.pd_mrict_flag,
t.pd_ldopa_flag,
t.pd_hyst_flag,
t.pd_updrs_flag,
t.pd_mcscr_flag,
t.pd_cogscr_flag,
t.pd_ohscr_flag,
t.pd_mc_dbs_flag,
t.pd_mc_flag,
t.pd_rehab_flag,
t.pd_adscr_flag,
t.disch_death_flag,
t.death_at,
t.current_status,
t.hospital_area_id,
t.hospital_area_no,
t.hosp_scope_soid,
t.hospital_soid,
t.sys_soid,
t.is_del,
t.created_at,
t.modified_at,
t.sys_data_source,
t.is_sync,
t.local_created_at,
t.local_modified_at,
t.source_table_created_at,
t.local_table_created_at,
ROW_NUMBER() OVER (
PARTITION BY t.encounter_id,
     t.sys_soid,
     t.hosp_scope_soid
ORDER BY t.created_at DESC NULLS LAST,
     t.modified_at DESC NULLS LAST
) AS rn
FROM tmp.tmp_neu_qctag_inp_pd_99_final t
) f
WHERE f.rn = 1
;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_05_order;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_04_emr;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_03_surg;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_02_diag;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_01_base;
```

