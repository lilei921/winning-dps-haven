# 作业: 医疗服务质量安全_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503592431649286147 - INP_QCTAG_DX_60)

目标表：PUBLIC.INP_QCTAG_DX


```sql
-- ============================================================
-- INP_QCTAG_DX 医疗服务质量安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_DX
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径依据: 01 质量指标核查协作医疗服务与年度改进目标ODS_SQL补全.xlsx
--           [医疗服务能力与医院质量安全指标] ODS_SQL 列 R39-R183 共 62 个单元格
--           覆盖 49 个并发症/不良事件 flag
-- 事实粒度: 一行一条住院诊断，主键 DIAGNOSIS_ID = ods_win60.inp_patient_enc_diagnosis.patient_encounter_diagnosis_id
-- 说明: 1) flag 按 ODS_SQL 分子侧口径回落到诊断粒度：目标编码/文本 + 入院病情不为「有」(64639；64640/64641/64642 均计入，NULL 不计入)
--           + 排除入院已有与主要入院诊断 + 发病时间晚于入院且不晚于出院；
--       2) 手术域两类：elective=已完成择期计划且术式类别属介入/手术/治疗性操作（R39-R73）；
--          any=ods_wn_sm.th_busi_operation_info 存在有效手术记录（R75-R183）；
--       3) ODS_SQL 的统计期（2026-01、2025-10 等）属指标取数期，不属于 ETL 逻辑，未写入脚本；
--       4) NO_COMP_FLAG 由其余 49 个并发症 flag 组合派生，OP_PAT_FLAG 取 any 手术范围。
-- 重生成: 2026-11-23 按《通用ETL抽取模板规则.md》重生成。
-- 变更: 2026-11-27 修复医院获得性口径：所有并发症/不良事件 flag 的入院病情条件由
--       「= 无('64642')」统一改为「NOT IN ('64639')」即不为「有」；
--       64640「临床未确定」、64641「情况不明」不再漏计，NULL 仍按排除处理。
-- 校验: 静态结构校验通过；HOSPITAL_HDW_GA2604 事务内执行后回滚。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_00_surg_class;
CREATE TABLE tmp.tmp_inp_qctag_dx_00_surg_class
(
PROC_NO varchar(64),
PROC_TYPE_CODE numeric,
PROC_TYPE_NAME varchar(128)
);
INSERT INTO tmp.tmp_inp_qctag_dx_00_surg_class
(
PROC_NO,
PROC_TYPE_CODE,
PROC_TYPE_NAME
)
SELECT DISTINCT ON (NULLIF(REGEXP_REPLACE(UPPER(TRIM(c.surgery_class_op_no)),
     '[^A-Z0-9]',
     '',
     'g'),
     ''))
NULLIF(REGEXP_REPLACE(UPPER(TRIM(c.surgery_class_op_no)),
     '[^A-Z0-9]',
     '',
     'g'),
     '') AS PROC_NO,
c.surgery_class_op_type_code AS PROC_TYPE_CODE,
c.surgery_class_op_type_name AS PROC_TYPE_NAME
FROM ods_win60.surgery_classity_operate c
WHERE
COALESCE(c.is_del,
     0) = 0
AND c.surgery_class_op_no IS NOT NULL
AND REGEXP_REPLACE(UPPER(TRIM(c.surgery_class_op_no)),
     '[^A-Z0-9]',
     '',
     'g') <> ''
ORDER BY
NULLIF(REGEXP_REPLACE(UPPER(TRIM(c.surgery_class_op_no)),
     '[^A-Z0-9]',
     '',
     'g'),
     ''),
(c.surgery_class_op_type_code IS NULL),
c.surgery_class_op_type_code
;
CREATE INDEX idx_tmp_inp_qctag_dx_00_class
ON tmp.tmp_inp_qctag_dx_00_surg_class
(
PROC_NO
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_00_op_visit;
CREATE TABLE tmp.tmp_inp_qctag_dx_00_op_visit
(
REGOPTID varchar(64),
VISIT_NO varchar(64),
OR_HOSPITAL_NO varchar(64),
ROOM_AT timestamp,
OPER_AT timestamp,
OPER_STATE varchar(16),
DESIGNED_OPT_CODE varchar(64),
DESIGNED_OPT_NAME varchar(512),
REAL_OPT_NAME varchar(512)
);
INSERT INTO tmp.tmp_inp_qctag_dx_00_op_visit
(
REGOPTID,
VISIT_NO,
OR_HOSPITAL_NO,
ROOM_AT,
OPER_AT,
OPER_STATE,
DESIGNED_OPT_CODE,
DESIGNED_OPT_NAME,
REAL_OPT_NAME
)
SELECT
NULLIF(TRIM(op.regoptid),
     '') AS REGOPTID,
NULLIF(TRIM(op.inhospitalno),
     '') AS VISIT_NO,
NULLIF(TRIM(op.beid),
     '') AS OR_HOSPITAL_NO,
CASE
WHEN TRIM(an.inoperroomtime) ~ '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])'
THEN CAST(SUBSTR(TRIM(an.inoperroomtime),
     1,
     19) AS timestamp)
END AS ROOM_AT,
CASE
WHEN TRIM(op.operadate) ~ '^[1-9][0-9]{3}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])'
THEN CAST(SUBSTR(TRIM(op.operadate),
     1,
     19) AS timestamp)
END AS OPER_AT,
NULLIF(TRIM(op.state),
     '') AS OPER_STATE,
NULLIF(TRIM(op.designedoptcode),
     '') AS DESIGNED_OPT_CODE,
NULLIF(TRIM(op.designedoptname),
     '') AS DESIGNED_OPT_NAME,
NULLIF(TRIM(an.realopername),
     '') AS REAL_OPT_NAME
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec an
ON an.regoptid = op.regoptid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR an.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_dx_00_opv
ON tmp.tmp_inp_qctag_dx_00_op_visit
(
VISIT_NO
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_00_enc_visit;
CREATE TABLE tmp.tmp_inp_qctag_dx_00_enc_visit
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
VISIT_NO varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_00_enc_visit
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
VISIT_NO
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_KEY,
ie.hospital_soid AS HOSPITAL_KEY,
NULLIF(TRIM(ie.inpat_enc_reg_seq_no),
     '') AS VISIT_NO
FROM ods_win60.inpatient_encounter ie
WHERE
ie.inpat_enc_reg_seq_no IS NOT NULL
AND COALESCE(ie.lake_del_flag,
     0) = 0
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_main;
CREATE TABLE tmp.tmp_inp_qctag_dx_main
(
DIAGNOSIS_ID varchar(64),
source_diag_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_main
(
DIAGNOSIS_ID,
source_diag_id,
source_encounter_id,
source_hospital_soid,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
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
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
EXISTS (
SELECT 1
FROM ods_win60.inp_surgical_plan sp0
WHERE sp0.encounter_id = ie.encounter_id
AND sp0.hospital_soid = ie.hospital_soid
AND sp0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
EXISTS (
SELECT 1
FROM ods_win60.inp_surgical_plan sp1
INNER JOIN ods_win60.inp_surgical_anesthesia_plan sap1
ON sap1.cli_order_item_id = sp1.cli_order_item_id
AND sap1.hospital_soid = sp1.hospital_soid
WHERE sp1.encounter_id = ie.encounter_id
AND sp1.hospital_soid = ie.hospital_soid
AND (sp1.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR sap1.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
) 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
EXISTS (
SELECT 1
FROM ods_win60.inp_cli_order co0
INNER JOIN ods_win60.inp_cli_order_item coi0
ON coi0.cli_order_id = co0.cli_order_id
WHERE co0.encounter_id = ie.encounter_id
AND co0.hospital_soid = ie.hospital_soid
AND (co0.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR coi0.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
) 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
EXISTS (
SELECT 1
FROM ods_win60.inpat_transfer tr0
WHERE tr0.encounter_id = ie.encounter_id
AND tr0.hospital_soid = ie.hospital_soid
AND tr0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
EXISTS (
SELECT 1
FROM ods_win60.nst_encounter nst0
WHERE nst0.encounter_id = ie.encounter_id
AND nst0.hospital_soid = ie.hospital_soid
AND nst0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
EXISTS (
SELECT 1
FROM ods_win60.inpat_encounter_maternity mat0
WHERE mat0.encounter_id = ie.encounter_id
AND mat0.hospital_soid = ie.hospital_soid
AND mat0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_inp_qctag_dx_00_op_visit ov
INNER JOIN tmp.tmp_inp_qctag_dx_00_enc_visit ev
ON ev.VISIT_NO = ov.VISIT_NO
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = ev.ENCOUNTER_KEY
AND ie.hospital_soid = ev.HOSPITAL_KEY
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ov.VISIT_NO IS NOT NULL 
UNION
SELECT DISTINCT
CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
dx.patient_encounter_diagnosis_id AS source_diag_id,
dx.encounter_id AS source_encounter_id,
dx.hospital_soid AS source_hospital_soid,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inpatient_participant ip
ON ip.encounter_id = ie.encounter_id
AND ip.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
CREATE INDEX idx_tmp_inp_qctag_dx_main_key
ON tmp.tmp_inp_qctag_dx_main
(
DIAGNOSIS_ID,
SYS_SOID,
HOSP_SCOPE_SOID
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_01b_primary_rn;
CREATE TABLE tmp.tmp_inp_qctag_dx_01b_primary_rn
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
DIAG_NO varchar(64),
DIAG_DESC varchar(1024),
RN integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_01b_primary_rn
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
DIAG_NO,
DIAG_DESC,
RN
)
SELECT
dx.encounter_id AS ENCOUNTER_KEY,
dx.hospital_soid AS HOSPITAL_KEY,
NULLIF(TRIM(dx.diagnosis_no),
     '') AS DIAG_NO,
dx.diagnosis_desc AS DIAG_DESC,
ROW_NUMBER() OVER (
PARTITION BY dx.encounter_id,
     dx.hospital_soid
ORDER BY dx.seq_no NULLS LAST,
     dx.patient_encounter_diagnosis_id
) AS RN
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_diag_id = dx.patient_encounter_diagnosis_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
dx.diagnosis_pri_sec_code = 98451
AND COALESCE(dx.is_del,
     0) = 0
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_01b_primary;
CREATE TABLE tmp.tmp_inp_qctag_dx_01b_primary
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(1024)
);
INSERT INTO tmp.tmp_inp_qctag_dx_01b_primary
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT
r.ENCOUNTER_KEY AS ENCOUNTER_KEY,
r.HOSPITAL_KEY AS HOSPITAL_KEY,
r.DIAG_NO AS PRIMARY_DIAG_NO,
r.DIAG_DESC AS PRIMARY_DIAG_NAME
FROM tmp.tmp_inp_qctag_dx_01b_primary_rn r
WHERE
r.RN = 1
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_01c_attending;
CREATE TABLE tmp.tmp_inp_qctag_dx_01c_attending
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
EMPLOYEE_ID numeric
);
INSERT INTO tmp.tmp_inp_qctag_dx_01c_attending
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
EMPLOYEE_ID
)
SELECT
ip.encounter_id AS ENCOUNTER_KEY,
ip.hospital_soid AS HOSPITAL_KEY,
MIN(ip.employee_id) AS EMPLOYEE_ID
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inpatient_participant ip
ON ip.encounter_id = m.source_encounter_id
AND ip.hospital_soid = m.source_hospital_soid
WHERE
ip.is_del = 0
AND ip.inpat_participant_type_code = 1000096
GROUP BY
ip.encounter_id,
ip.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_01_base;
CREATE TABLE tmp.tmp_inp_qctag_dx_01_base
(
DIAGNOSIS_ID varchar(64),
source_diag_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
DIAGNOSIS_AT timestamp,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(256),
BIRTH_DATE date,
GENDER_CODE varchar(64),
GENDER_NO varchar(64),
GENDER_NAME varchar(128),
RECORD_AT timestamp,
ADMIT_AT timestamp,
ADM_DEPT_ID numeric,
ADM_DEPT_NO varchar(32),
ADM_DEPT_NAME varchar(128),
DISCHARGE_AT timestamp,
DISCH_DEPT_ID numeric,
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(128),
VISIT_NO varchar(64),
DIAG_DOCTOR_ID numeric,
ATND_DOCTOR_ID numeric,
ATND_DOCTOR_NO varchar(64),
ATND_DOCTOR_NAME varchar(128),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(1024),
DIAGNOSIS_NO varchar(64),
DIAG_NO_UP varchar(64),
ICD_CODE varchar(64),
ICD_PREFIX4 varchar(8),
DIAGNOSIS_DESC varchar(1024),
DIAG_TEXT text,
DIAGNOSIS_TYPE_CODE numeric,
DIAGNOSIS_PRI_SEC_CODE numeric,
ADMISSION_CONDITION_CODE numeric,
ONSET_DATE timestamp,
SEQ_NO numeric,
INPATIENT_STATUS numeric,
INPATIENT_STATUS_NAME varchar(128),
NEWBORN_FLAG integer,
SOURCE_LAKE_MODIFIED_AT timestamp,
SOURCE_HOSPITAL_AREA_ID varchar(64),
DIAG_DELETE_FLAG integer,
ENCOUNTER_DELETE_FLAG integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_01_base
(
DIAGNOSIS_ID,
source_diag_id,
source_encounter_id,
source_hospital_soid,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
DIAGNOSIS_AT,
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
ADM_DEPT_ID,
ADM_DEPT_NO,
ADM_DEPT_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
VISIT_NO,
DIAG_DOCTOR_ID,
ATND_DOCTOR_ID,
ATND_DOCTOR_NO,
ATND_DOCTOR_NAME,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME,
DIAGNOSIS_NO,
DIAG_NO_UP,
ICD_CODE,
ICD_PREFIX4,
DIAGNOSIS_DESC,
DIAG_TEXT,
DIAGNOSIS_TYPE_CODE,
DIAGNOSIS_PRI_SEC_CODE,
ADMISSION_CONDITION_CODE,
ONSET_DATE,
SEQ_NO,
INPATIENT_STATUS,
INPATIENT_STATUS_NAME,
NEWBORN_FLAG,
SOURCE_LAKE_MODIFIED_AT,
SOURCE_HOSPITAL_AREA_ID,
DIAG_DELETE_FLAG,
ENCOUNTER_DELETE_FLAG
)
SELECT DISTINCT
m.DIAGNOSIS_ID AS DIAGNOSIS_ID,
m.source_diag_id AS source_diag_id,
m.source_encounter_id AS source_encounter_id,
m.source_hospital_soid AS source_hospital_soid,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
dx.diagnosis_date AS DIAGNOSIS_AT,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
COALESCE(dx.input_at,
     dx.diagnosis_date,
     dx.created_at) AS RECORD_AT,
ie.first_admitted_to_ward_at AS ADMIT_AT,
ie.adm_dept_id AS ADM_DEPT_ID,
adm_dept.org_no AS ADM_DEPT_NO,
adm_dept.org_name AS ADM_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
ie.current_dept_id AS DISCH_DEPT_ID,
disch_dept.org_no AS DISCH_DEPT_NO,
disch_dept.org_name AS DISCH_DEPT_NAME,
NULLIF(TRIM(ie.inpat_enc_reg_seq_no),
     '') AS VISIT_NO,
dx.diagnosis_doctor_id AS DIAG_DOCTOR_ID,
atd.EMPLOYEE_ID AS ATND_DOCTOR_ID,
NULLIF(TRIM(emp.employee_no),
     '') AS ATND_DOCTOR_NO,
emp.employee_name AS ATND_DOCTOR_NAME,
NULLIF(TRIM(dp.PRIMARY_DIAG_NO),
     '') AS PRIMARY_DIAG_NO,
dp.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
NULLIF(TRIM(dx.diagnosis_no),
     '') AS DIAGNOSIS_NO,
UPPER(NULLIF(TRIM(dx.diagnosis_no),
     '')) AS DIAG_NO_UP,
NULLIF(REGEXP_REPLACE(UPPER(TRIM(dx.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g'),
     '') AS ICD_CODE,
SUBSTR(NULLIF(REGEXP_REPLACE(UPPER(TRIM(dx.diagnosis_no)),
     '[^A-Z0-9]',
     '',
     'g'),
     ''),
     1,
     4) AS ICD_PREFIX4,
dx.diagnosis_desc AS DIAGNOSIS_DESC,
CONCAT_WS(' ',
     dx.diagnosis_no,
     CAST(dx.diagnosis_code AS VARCHAR),
     dx.diagnosis_desc,
dx.diagnosis_prefix_name,
     dx.diagnosis_suffix_name) AS DIAG_TEXT,
dx.diagnosis_type_code AS DIAGNOSIS_TYPE_CODE,
dx.diagnosis_pri_sec_code AS DIAGNOSIS_PRI_SEC_CODE,
dx.admission_condition_code AS ADMISSION_CONDITION_CODE,
dx.onset_date AS ONSET_DATE,
dx.seq_no AS SEQ_NO,
ie.inpatient_status AS INPATIENT_STATUS,
status_vs.value_desc AS INPATIENT_STATUS_NAME,
CASE
WHEN ie.mother_encounter_id IS NOT NULL 
OR ie.origin_baby_encounter_id IS NOT NULL 
THEN 1
ELSE 0
END AS NEWBORN_FLAG,
dx.lake_modified_at AS SOURCE_LAKE_MODIFIED_AT,
CAST(ie.source_hospital_area_id AS VARCHAR) AS SOURCE_HOSPITAL_AREA_ID,
COALESCE(dx.lake_del_flag,
     CAST(dx.is_del AS INTEGER),
     0) AS DIAG_DELETE_FLAG,
COALESCE(ie.lake_del_flag,
     CAST(ie.is_del AS INTEGER),
     0) AS ENCOUNTER_DELETE_FLAG
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_diag_id = dx.patient_encounter_diagnosis_id
AND m.source_hospital_soid = dx.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON dx.encounter_id = ie.encounter_id
AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN tmp.tmp_inp_qctag_dx_01b_primary dp
ON m.source_encounter_id = dp.ENCOUNTER_KEY
AND m.source_hospital_soid = dp.HOSPITAL_KEY
LEFT JOIN public.value_set enc_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set status_vs
ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
LEFT JOIN ods_win60.organization adm_dept
ON ie.adm_dept_id = adm_dept.org_id
LEFT JOIN ods_win60.organization disch_dept
ON ie.current_dept_id = disch_dept.org_id
LEFT JOIN tmp.tmp_inp_qctag_dx_01c_attending atd
ON atd.ENCOUNTER_KEY = ie.encounter_id
AND atd.HOSPITAL_KEY = ie.hospital_soid
LEFT JOIN ods_win60.employee_info emp
ON atd.EMPLOYEE_ID = emp.employee_id
;
CREATE INDEX idx_tmp_inp_qctag_dx_01_key
ON tmp.tmp_inp_qctag_dx_01_base
(
DIAGNOSIS_ID
);
CREATE INDEX idx_tmp_inp_qctag_dx_01_enc
ON tmp.tmp_inp_qctag_dx_01_base
(
source_encounter_id,
source_hospital_soid
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_02_proc;
CREATE TABLE tmp.tmp_inp_qctag_dx_02_proc
(
DIAGNOSIS_ID varchar(64),
PLAN_ITEM_ID numeric,
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
PROCEDURE_NO varchar(64),
SURGERY_STATUS numeric,
SURGERY_CLASS_CODE numeric,
SURGERY_START_AT timestamp,
SURGERY_END_AT timestamp,
PLAN_PERSON_MATCH integer,
PLAN_COMPLETED integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_02_proc
(
DIAGNOSIS_ID,
PLAN_ITEM_ID,
ENCOUNTER_KEY,
HOSPITAL_KEY,
PROCEDURE_NO,
SURGERY_STATUS,
SURGERY_CLASS_CODE,
SURGERY_START_AT,
SURGERY_END_AT,
PLAN_PERSON_MATCH,
PLAN_COMPLETED
)
SELECT DISTINCT
m.DIAGNOSIS_ID AS DIAGNOSIS_ID,
sp.cli_order_item_id AS PLAN_ITEM_ID,
m.source_encounter_id AS ENCOUNTER_KEY,
m.source_hospital_soid AS HOSPITAL_KEY,
NULLIF(REGEXP_REPLACE(UPPER(TRIM(sap.icd9_cm3_code)),
     '[^A-Z0-9]',
     '',
     'g'),
     '') AS PROCEDURE_NO,
sp.surgery_status AS SURGERY_STATUS,
sp.surgery_class_code AS SURGERY_CLASS_CODE,
sp.surgery_start_at AS SURGERY_START_AT,
sp.surgery_end_at AS SURGERY_END_AT,
CASE
WHEN sp.encounter_id = ie.encounter_id 
THEN 1
WHEN sp.encounter_id IS NULL 
OR ie.encounter_id IS NULL 
THEN 0
ELSE -1
END AS PLAN_PERSON_MATCH,
CASE
WHEN sp.surgery_status IN (399554710,
     399554711,
     399554712,
     399554713,
399554714,
     399554715,
     399554716) 
THEN 1
ELSE 0
END AS PLAN_COMPLETED
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inp_surgical_plan sp
ON sp.encounter_id = ie.encounter_id
AND sp.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_anesthesia_plan sap
ON sap.cli_order_item_id = sp.cli_order_item_id
AND sap.hospital_soid = sp.hospital_soid
WHERE
COALESCE(sp.is_del,
     0) = 0
;
CREATE INDEX idx_tmp_inp_qctag_dx_02_plan
ON tmp.tmp_inp_qctag_dx_02_proc
(
DIAGNOSIS_ID,
PLAN_ITEM_ID
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_03a_proc_cat;
CREATE TABLE tmp.tmp_inp_qctag_dx_03a_proc_cat
(
DIAGNOSIS_ID varchar(64),
PLAN_ITEM_ID numeric,
PROCEDURE_NO varchar(64),
CATEGORY_CODE numeric
);
INSERT INTO tmp.tmp_inp_qctag_dx_03a_proc_cat
(
DIAGNOSIS_ID,
PLAN_ITEM_ID,
PROCEDURE_NO,
CATEGORY_CODE
)
SELECT
p.DIAGNOSIS_ID AS DIAGNOSIS_ID,
p.PLAN_ITEM_ID AS PLAN_ITEM_ID,
p.PROCEDURE_NO AS PROCEDURE_NO,
CASE
WHEN c.PROC_TYPE_CODE IS NOT NULL 
THEN c.PROC_TYPE_CODE
WHEN c.PROC_TYPE_NAME LIKE '%非手术%' 
THEN NULL
WHEN c.PROC_TYPE_NAME LIKE '%诊断%操作%' 
THEN 957349
WHEN c.PROC_TYPE_NAME LIKE '%治疗%操作%' 
THEN 957350
WHEN c.PROC_TYPE_NAME LIKE '%介入%' 
THEN 957347
WHEN c.PROC_TYPE_NAME LIKE '%手术%' 
THEN 957348
END AS CATEGORY_CODE
FROM tmp.tmp_inp_qctag_dx_02_proc p
LEFT JOIN tmp.tmp_inp_qctag_dx_00_surg_class c
ON c.PROC_NO = p.PROCEDURE_NO
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_03b_proc_agg;
CREATE TABLE tmp.tmp_inp_qctag_dx_03b_proc_agg
(
DIAGNOSIS_ID varchar(64),
PLAN_ITEM_ID numeric,
CATEGORY_COUNT integer,
CATEGORY_CODE numeric
);
INSERT INTO tmp.tmp_inp_qctag_dx_03b_proc_agg
(
DIAGNOSIS_ID,
PLAN_ITEM_ID,
CATEGORY_COUNT,
CATEGORY_CODE
)
SELECT
a.DIAGNOSIS_ID AS DIAGNOSIS_ID,
a.PLAN_ITEM_ID AS PLAN_ITEM_ID,
COUNT(DISTINCT a.CATEGORY_CODE) AS CATEGORY_COUNT,
MIN(a.CATEGORY_CODE) AS CATEGORY_CODE
FROM tmp.tmp_inp_qctag_dx_03a_proc_cat a
GROUP BY
a.DIAGNOSIS_ID,
a.PLAN_ITEM_ID
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_03c_scope;
CREATE TABLE tmp.tmp_inp_qctag_dx_03c_scope
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
ELECTIVE_SURG_FLAG integer,
FIRST_SURG_START timestamp,
FIRST_SURG_END timestamp,
PLAN_ITEM_CNT integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_03c_scope
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
ELECTIVE_SURG_FLAG,
FIRST_SURG_START,
FIRST_SURG_END,
PLAN_ITEM_CNT
)
SELECT
p.ENCOUNTER_KEY AS ENCOUNTER_KEY,
p.HOSPITAL_KEY AS HOSPITAL_KEY,
MAX(
CASE
WHEN p.PLAN_COMPLETED = 1
AND p.SURGERY_CLASS_CODE = 138378
AND p.PLAN_PERSON_MATCH >= 0
AND b.CATEGORY_COUNT = 1
AND b.CATEGORY_CODE IN (957347,
     957348,
     957350)
THEN 1
ELSE 0
END
) AS ELECTIVE_SURG_FLAG,
MIN(
CASE
WHEN p.PLAN_COMPLETED = 1
AND p.SURGERY_CLASS_CODE = 138378
AND p.PLAN_PERSON_MATCH >= 0
AND b.CATEGORY_COUNT = 1
AND b.CATEGORY_CODE IN (957347,
     957348,
     957350)
THEN p.SURGERY_START_AT
END
) AS FIRST_SURG_START,
MIN(
CASE
WHEN p.PLAN_COMPLETED = 1
AND p.SURGERY_CLASS_CODE = 138378
AND p.PLAN_PERSON_MATCH >= 0
AND b.CATEGORY_COUNT = 1
AND b.CATEGORY_CODE IN (957347,
     957348,
     957350)
THEN p.SURGERY_END_AT
END
) AS FIRST_SURG_END,
COUNT(DISTINCT p.PLAN_ITEM_ID) AS PLAN_ITEM_CNT
FROM tmp.tmp_inp_qctag_dx_02_proc p
LEFT JOIN tmp.tmp_inp_qctag_dx_03b_proc_agg b
ON b.DIAGNOSIS_ID = p.DIAGNOSIS_ID
AND b.PLAN_ITEM_ID = p.PLAN_ITEM_ID
GROUP BY
p.ENCOUNTER_KEY,
p.HOSPITAL_KEY
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_04_room;
CREATE TABLE tmp.tmp_inp_qctag_dx_04_room
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
FIRST_ROOM_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_dx_04_room
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
FIRST_ROOM_AT
)
SELECT
b.source_encounter_id AS ENCOUNTER_KEY,
b.source_hospital_soid AS HOSPITAL_KEY,
MIN(o.ROOM_AT) AS FIRST_ROOM_AT
FROM tmp.tmp_inp_qctag_dx_01_base b
INNER JOIN tmp.tmp_inp_qctag_dx_00_op_visit o
ON o.VISIT_NO = b.VISIT_NO
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_05_any_surg;
CREATE TABLE tmp.tmp_inp_qctag_dx_05_any_surg
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
OP_CNT integer,
FIRST_OP_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_dx_05_any_surg
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
OP_CNT,
FIRST_OP_AT
)
SELECT
b.source_encounter_id AS ENCOUNTER_KEY,
b.source_hospital_soid AS HOSPITAL_KEY,
COUNT(DISTINCT o.REGOPTID) AS OP_CNT,
MIN(o.OPER_AT) AS FIRST_OP_AT
FROM tmp.tmp_inp_qctag_dx_01_base b
INNER JOIN tmp.tmp_inp_qctag_dx_00_op_visit o
ON o.VISIT_NO = b.VISIT_NO
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_05b_enc_list;
CREATE TABLE tmp.tmp_inp_qctag_dx_05b_enc_list
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric
);
INSERT INTO tmp.tmp_inp_qctag_dx_05b_enc_list
(
ENCOUNTER_KEY,
HOSPITAL_KEY
)
SELECT DISTINCT
e.source_encounter_id AS ENCOUNTER_KEY,
e.source_hospital_soid AS HOSPITAL_KEY
FROM tmp.tmp_inp_qctag_dx_01_base e
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06a_icu;
CREATE TABLE tmp.tmp_inp_qctag_dx_06a_icu
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
ICU_FLAG integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_06a_icu
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
ICU_FLAG
)
SELECT
m.source_encounter_id AS ENCOUNTER_KEY,
m.source_hospital_soid AS HOSPITAL_KEY,
MAX(
CASE
WHEN COALESCE(ie.current_dept_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%重症%'
OR COALESCE(tr.transfer_remark,
     '') LIKE '%ICU%'
OR COALESCE(tr.transfer_remark,
     '') LIKE '%重症%'
THEN 1
ELSE 0
END
) AS ICU_FLAG
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpat_transfer tr
ON tr.encounter_id = ie.encounter_id
AND tr.hospital_soid = ie.hospital_soid
AND tr.is_del = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06b_order_evid;
CREATE TABLE tmp.tmp_inp_qctag_dx_06b_order_evid
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
INFUSION_FLAG integer,
TRANSFUSION_FLAG integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_06b_order_evid
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
INFUSION_FLAG,
TRANSFUSION_FLAG
)
SELECT
m.source_encounter_id AS ENCOUNTER_KEY,
m.source_hospital_soid AS HOSPITAL_KEY,
MAX(
CASE
WHEN COALESCE(coi.order_item_content,
     '') ~ '(注射液|输液|注射用|静滴|静脉滴注)'
OR COALESCE(coi.goods_name,
     '') ~ '(注射液|输液|注射用)'
THEN 1
ELSE 0
END
) AS INFUSION_FLAG,
MAX(
CASE
WHEN    COALESCE(coi.order_item_content,
     '') ~ '(红细胞|血浆|血小板|冷沉淀|全血|去白)'
OR COALESCE(coi.goods_name,
     '') ~ '(红细胞|血浆|血小板|冷沉淀|全血|去白)'
OR COALESCE(coi.cs_name,
     '') ~ '(红细胞|血浆|血小板|冷沉淀|全血|去白)'
THEN 1
ELSE 0
END
) AS TRANSFUSION_FLAG
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON co.encounter_id = ie.encounter_id
AND co.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item coi
ON coi.cli_order_id = co.cli_order_id
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06c_deliv;
CREATE TABLE tmp.tmp_inp_qctag_dx_06c_deliv
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
MATERNITY_FLAG integer,
CS_DELIV_FLAG integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_06c_deliv
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
MATERNITY_FLAG,
CS_DELIV_FLAG
)
SELECT
m.source_encounter_id AS ENCOUNTER_KEY,
m.source_hospital_soid AS HOSPITAL_KEY,
1 AS MATERNITY_FLAG,
MAX(
CASE
WHEN COALESCE(dd.surgery_name_desc,
     '') LIKE '%剖%'
OR COALESCE(dd.surgery_name_other,
     '') LIKE '%剖%'
THEN 1
ELSE 0
END
) AS CS_DELIV_FLAG
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inpat_encounter_maternity mat
ON mat.encounter_id = ie.encounter_id
AND mat.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpat_obs_delivery od
ON od.encounter_id = ie.encounter_id
AND od.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpat_obs_dlvr_detail dd
ON dd.inpat_obs_delivery_id = od.inpat_obs_delivery_id
AND dd.hospital_soid = od.hospital_soid
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06d_death;
CREATE TABLE tmp.tmp_inp_qctag_dx_06d_death
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
DEATH_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_dx_06d_death
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
DEATH_AT
)
SELECT
m.source_encounter_id AS ENCOUNTER_KEY,
m.source_hospital_soid AS HOSPITAL_KEY,
MIN(nst.death_at) AS DEATH_AT
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.nst_encounter nst
ON nst.encounter_id = ie.encounter_id
AND nst.hospital_soid = ie.hospital_soid
WHERE
ie.discharge_outcome_code IN (136571,
     399631283)
AND nst.death_at IS NOT NULL
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06e_sepsis;
CREATE TABLE tmp.tmp_inp_qctag_dx_06e_sepsis
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
SEPSIS_FLAG integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_06e_sepsis
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
SEPSIS_FLAG
)
SELECT
m.source_encounter_id AS ENCOUNTER_KEY,
m.source_hospital_soid AS HOSPITAL_KEY,
MAX(
CASE
WHEN dx.diagnosis_no ~* '^(A40|A41)\.'
OR dx.diagnosis_no ~* '^R65\.2'
OR COALESCE(dx.diagnosis_desc,
     '') ~ '(脓毒症|脓毒血症|败血症)'
THEN 1
ELSE 0
END
) AS SEPSIS_FLAG
FROM tmp.tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_diag_id = dx.patient_encounter_diagnosis_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06f_ctx;
CREATE TABLE tmp.tmp_inp_qctag_dx_06f_ctx
(
ENCOUNTER_KEY numeric,
HOSPITAL_KEY numeric,
ICU_FLAG integer,
INFUSION_FLAG integer,
TRANSFUSION_FLAG integer,
VAG_DELIV_FLAG integer,
CS_DELIV_FLAG integer,
NO_SEPSIS_FLAG integer,
DEATH_IN_SURG_FLAG integer
);
INSERT INTO tmp.tmp_inp_qctag_dx_06f_ctx
(
ENCOUNTER_KEY,
HOSPITAL_KEY,
ICU_FLAG,
INFUSION_FLAG,
TRANSFUSION_FLAG,
VAG_DELIV_FLAG,
CS_DELIV_FLAG,
NO_SEPSIS_FLAG,
DEATH_IN_SURG_FLAG
)
SELECT
b.ENCOUNTER_KEY AS ENCOUNTER_KEY,
b.HOSPITAL_KEY AS HOSPITAL_KEY,
COALESCE(c.ICU_FLAG,
     0) AS ICU_FLAG,
COALESCE(o.INFUSION_FLAG,
     0) AS INFUSION_FLAG,
COALESCE(o.TRANSFUSION_FLAG,
     0) AS TRANSFUSION_FLAG,
CASE
WHEN COALESCE(d.MATERNITY_FLAG,
     0) = 1 
AND COALESCE(d.CS_DELIV_FLAG,
     0) = 0 
THEN 1
ELSE 0
END AS VAG_DELIV_FLAG,
COALESCE(d.CS_DELIV_FLAG,
     0) AS CS_DELIV_FLAG,
CASE
WHEN COALESCE(s.SEPSIS_FLAG,
     0) = 1 
THEN 0
ELSE 1
END AS NO_SEPSIS_FLAG,
CASE
WHEN t.DEATH_AT IS NOT NULL
AND p.FIRST_SURG_START IS NOT NULL
AND p.FIRST_SURG_END IS NOT NULL
AND t.DEATH_AT BETWEEN p.FIRST_SURG_START 
AND p.FIRST_SURG_END
THEN 1
ELSE 0
END AS DEATH_IN_SURG_FLAG
FROM tmp.tmp_inp_qctag_dx_05b_enc_list b
LEFT JOIN tmp.tmp_inp_qctag_dx_06a_icu c
ON c.ENCOUNTER_KEY = b.ENCOUNTER_KEY
AND c.HOSPITAL_KEY = b.HOSPITAL_KEY
LEFT JOIN tmp.tmp_inp_qctag_dx_06b_order_evid o
ON o.ENCOUNTER_KEY = b.ENCOUNTER_KEY
AND o.HOSPITAL_KEY = b.HOSPITAL_KEY
LEFT JOIN tmp.tmp_inp_qctag_dx_06c_deliv d
ON d.ENCOUNTER_KEY = b.ENCOUNTER_KEY
AND d.HOSPITAL_KEY = b.HOSPITAL_KEY
LEFT JOIN tmp.tmp_inp_qctag_dx_06d_death t
ON t.ENCOUNTER_KEY = b.ENCOUNTER_KEY
AND t.HOSPITAL_KEY = b.HOSPITAL_KEY
LEFT JOIN tmp.tmp_inp_qctag_dx_06e_sepsis s
ON s.ENCOUNTER_KEY = b.ENCOUNTER_KEY
AND s.HOSPITAL_KEY = b.HOSPITAL_KEY
LEFT JOIN tmp.tmp_inp_qctag_dx_03c_scope p
ON p.ENCOUNTER_KEY = b.ENCOUNTER_KEY
AND p.HOSPITAL_KEY = b.HOSPITAL_KEY
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_09_flags;
CREATE TABLE tmp.tmp_inp_qctag_dx_09_flags
(
DIAGNOSIS_ID varchar(64),
OP_PAT_FLAG varchar(8),
POST_PE_FLAG varchar(8),
POST_DVT_FLAG varchar(8),
POST_SEPSIS_FLAG varchar(8),
POST_HEMOR_FLAG varchar(8),
POST_DEHISC_FLAG varchar(8),
POST_SUDDEN_FLAG varchar(8),
POST_RESP_FAIL_FLAG varchar(8),
POST_METAB_DIS_FLAG varchar(8),
OP_REL_INFECT_FLAG varchar(8),
OP_FOREIGN_FLAG varchar(8),
ANES_COMP_FLAG varchar(8),
POST_PULM_DIS_FLAG varchar(8),
OP_PUNCT_INJ_FLAG varchar(8),
POST_AKI_FLAG varchar(8),
POST_DIGEST_COMP_FLAG varchar(8),
POST_CIRC_COMP_FLAG varchar(8),
POST_NEURO_COMP_FLAG varchar(8),
POST_EYE_COMP_FLAG varchar(8),
POST_EAR_COMP_FLAG varchar(8),
POST_MUSC_COMP_FLAG varchar(8),
POST_URO_COMP_FLAG varchar(8),
POST_ORAL_COMP_FLAG varchar(8),
IMPL_COMP_FLAG varchar(8),
CV_IMPL_COMP_FLAG varchar(8),
GU_IMPL_COMP_FLAG varchar(8),
ORT_IMPL_COMP_FLAG varchar(8),
OTH_IMPL_COMP_FLAG varchar(8),
TRANS_COMP_FLAG varchar(8),
REPLAMP_COMP_FLAG varchar(8),
OTH_OP_COMP_FLAG varchar(8),
NEONAT_TRAUMA_FLAG varchar(8),
VAG_DELIV_COMP_FLAG varchar(8),
CS_DELIV_COMP_FLAG varchar(8),
PRESS_INJ_FLAG varchar(8),
INFUS_RX_FLAG varchar(8),
TRFUS_RX_FLAG varchar(8),
IATRO_PTX_FLAG varchar(8),
FALL_HIP_FRACT_FLAG varchar(8),
ICU_VAP_FLAG varchar(8),
ICU_CLABSI_FLAG varchar(8),
ICU_CAUTI_FLAG varchar(8),
DRUG_AE_FLAG varchar(8),
ABX_AE_FLAG varchar(8),
ANTIDIAB_AE_FLAG varchar(8),
CHEMO_AE_FLAG varchar(8),
ANTICOAG_AE_FLAG varchar(8),
ANALG_AE_FLAG varchar(8),
CARDIOVAS_AE_FLAG varchar(8),
CONTRAST_AE_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_dx_09_flags
(
DIAGNOSIS_ID,
OP_PAT_FLAG,
POST_PE_FLAG,
POST_DVT_FLAG,
POST_SEPSIS_FLAG,
POST_HEMOR_FLAG,
POST_DEHISC_FLAG,
POST_SUDDEN_FLAG,
POST_RESP_FAIL_FLAG,
POST_METAB_DIS_FLAG,
OP_REL_INFECT_FLAG,
OP_FOREIGN_FLAG,
ANES_COMP_FLAG,
POST_PULM_DIS_FLAG,
OP_PUNCT_INJ_FLAG,
POST_AKI_FLAG,
POST_DIGEST_COMP_FLAG,
POST_CIRC_COMP_FLAG,
POST_NEURO_COMP_FLAG,
POST_EYE_COMP_FLAG,
POST_EAR_COMP_FLAG,
POST_MUSC_COMP_FLAG,
POST_URO_COMP_FLAG,
POST_ORAL_COMP_FLAG,
IMPL_COMP_FLAG,
CV_IMPL_COMP_FLAG,
GU_IMPL_COMP_FLAG,
ORT_IMPL_COMP_FLAG,
OTH_IMPL_COMP_FLAG,
TRANS_COMP_FLAG,
REPLAMP_COMP_FLAG,
OTH_OP_COMP_FLAG,
NEONAT_TRAUMA_FLAG,
VAG_DELIV_COMP_FLAG,
CS_DELIV_COMP_FLAG,
PRESS_INJ_FLAG,
INFUS_RX_FLAG,
TRFUS_RX_FLAG,
IATRO_PTX_FLAG,
FALL_HIP_FRACT_FLAG,
ICU_VAP_FLAG,
ICU_CLABSI_FLAG,
ICU_CAUTI_FLAG,
DRUG_AE_FLAG,
ABX_AE_FLAG,
ANTIDIAB_AE_FLAG,
CHEMO_AE_FLAG,
ANTICOAG_AE_FLAG,
ANALG_AE_FLAG,
CARDIOVAS_AE_FLAG,
CONTRAST_AE_FLAG
)
SELECT
d.DIAGNOSIS_ID AS DIAGNOSIS_ID,
CASE
WHEN COALESCE(a.OP_CNT,
     0) > 0 
THEN '98175'
ELSE '98176'
END AS OP_PAT_FLAG,
CASE
WHEN
(d.ICD_CODE LIKE 'I26%')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND r.FIRST_ROOM_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS POST_PE_FLAG,
CASE
WHEN
(d.ICD_CODE LIKE 'I802%' 
OR d.ICD_CODE LIKE 'I828%')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND r.FIRST_ROOM_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS POST_DVT_FLAG,
CASE
WHEN
(d.ICD_CODE ~ '^A4[01][0-9]' 
OR d.ICD_CODE LIKE 'T81411%' 
OR d.ICD_CODE LIKE 'B37700%' 
OR d.ICD_CODE = 'B49X00X019')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND r.FIRST_ROOM_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS POST_SEPSIS_FLAG,
CASE
WHEN
(d.ICD_CODE LIKE 'T810%')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND r.FIRST_ROOM_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS POST_HEMOR_FLAG,
CASE
WHEN
(d.ICD_CODE LIKE 'T813%')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
THEN '98175'
ELSE '98176'
END AS POST_DEHISC_FLAG,
CASE
WHEN
(d.ICD_PREFIX4 IN ('R960',
     'R961',
     'I461'))
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND COALESCE(c.DEATH_IN_SURG_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS POST_SUDDEN_FLAG,
CASE
WHEN
(d.ICD_CODE = 'J95800X004' 
OR d.ICD_PREFIX4 IN ('J960',
     'J961',
     'J969'))
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND r.FIRST_ROOM_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS POST_RESP_FAIL_FLAG,
CASE
WHEN
(d.ICD_CODE ~ '^E89[0-9]')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND r.FIRST_ROOM_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS POST_METAB_DIS_FLAG,
CASE
WHEN
(d.ICD_CODE LIKE 'T814%')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
AND r.FIRST_ROOM_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS OP_REL_INFECT_FLAG,
CASE
WHEN
(d.ICD_PREFIX4 IN ('T815',
     'T816'))
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS OP_FOREIGN_FLAG,
CASE
WHEN
(d.ICD_PREFIX4 IN ('T882',
     'T883',
     'T884',
     'T885'))
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
THEN '98175'
ELSE '98176'
END AS ANES_COMP_FLAG,
CASE
WHEN
(d.ICD_CODE ~ '^(J95[1-489]|J984|J15|J16|J18)')
AND COALESCE(s.ELECTIVE_SURG_FLAG,
     0) = 1
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND NOT (d.DIAGNOSIS_TYPE_CODE = 256916 
AND d.DIAGNOSIS_PRI_SEC_CODE = 98451)
AND d.DIAGNOSIS_TYPE_CODE IN (256916,
     256917,
     991326,
     991327,
     991328,
     991329,
     991330,
     991331)
AND (d.DIAGNOSIS_TYPE_CODE <> 256916
OR d.DIAGNOSIS_PRI_SEC_CODE IN (98451,
     98452,
     399467781,
     399467782,
     399467783,
     399631368))
THEN '98175'
ELSE '98176'
END AS POST_PULM_DIS_FLAG,
CASE
WHEN
(d.DIAG_TEXT ~* '(T81\.2|手术.*穿刺|手术.*撕裂|操作.*穿刺|操作.*撕裂)')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS OP_PUNCT_INJ_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^N17(\.|$)' 
OR d.DIAG_NO_UP ~* '^N99\.0')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_AKI_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^K91(\.|$)')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_DIGEST_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^I97\.(0|1|8|9)')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_CIRC_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^G97\.(0|1|2|8|9)' 
OR d.DIAG_NO_UP ~* '^I6[0-4]')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_NEURO_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^H59\.(0|8|9)')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_EYE_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^H95\.(0|1|8|9)')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_EAR_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^M96(\.[0-9])?')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_MUSC_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^N9[89]')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_URO_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^K11\.4')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS POST_ORAL_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T8[2-5]\.')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.NO_SEPSIS_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS IMPL_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T82\.')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.NO_SEPSIS_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS CV_IMPL_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T83\.')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.NO_SEPSIS_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS GU_IMPL_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T84\.')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.NO_SEPSIS_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS ORT_IMPL_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T85\.')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.NO_SEPSIS_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS OTH_IMPL_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T86\.')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS TRANS_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T87\.[0-6]')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS REPLAMP_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T81\.(1|7|8|9)')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS OTH_OP_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^P1[0-5]\.')
AND d.NEWBORN_FLAG = 1
THEN '98175'
ELSE '98176'
END AS NEONAT_TRAUMA_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^O70\.(2|3|9)' 
OR d.DIAG_NO_UP ~* '^O71\.' 
OR d.DIAG_NO_UP ~* '^O72\.[0-3]' 
OR d.DIAG_NO_UP ~* '^O74\.' 
OR d.DIAG_NO_UP ~* '^O75\.(0|1|2|3|4|5|6|8|9)' 
OR d.DIAG_NO_UP ~* '^O85\.' 
OR d.DIAG_NO_UP ~* '^O86\.[0-8]' 
OR d.DIAG_NO_UP ~* '^O87\.(0|1|[3-9])' 
OR d.DIAG_NO_UP ~* '^O88\.[0-8]' 
OR d.DIAG_NO_UP ~* '^O89\.' 
OR d.DIAG_NO_UP ~* '^O90\.[1-9]' 
OR d.DIAG_NO_UP ~* '^O95' 
OR d.DIAG_NO_UP ~* '^A34')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.VAG_DELIV_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS VAG_DELIV_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^O71\.' 
OR d.DIAG_NO_UP ~* '^O72\.[0-3]' 
OR d.DIAG_NO_UP ~* '^O74\.' 
OR d.DIAG_NO_UP ~* '^O75\.(0|1|2|3|4|5|6|8|9)' 
OR d.DIAG_NO_UP ~* '^O85\.' 
OR d.DIAG_NO_UP ~* '^O86\.[0-8]' 
OR d.DIAG_NO_UP ~* '^O87\.(0|1|[3-9])' 
OR d.DIAG_NO_UP ~* '^O88\.[0-8]' 
OR d.DIAG_NO_UP ~* '^O89\.' 
OR d.DIAG_NO_UP ~* '^O90\.0' 
OR d.DIAG_NO_UP ~* '^O90\.[2-9]' 
OR d.DIAG_NO_UP ~* '^O95' 
OR d.DIAG_NO_UP ~* '^A34')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.CS_DELIV_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS CS_DELIV_COMP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^L89\.(1|2|3|9)')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS PRESS_INJ_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T80\.(0|1|2|8|9)')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.INFUSION_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS INFUS_RX_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^T80\.[0-9]' 
OR d.DIAG_NO_UP = 'T80')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.TRANSFUSION_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS TRFUS_RX_FLAG,
CASE
WHEN
(d.DIAG_NO_UP LIKE 'J93.8%' 
OR d.DIAG_NO_UP LIKE 'J93.9%')
AND COALESCE(a.OP_CNT,
     0) > 0
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS IATRO_PTX_FLAG,
CASE
WHEN
(d.DIAG_NO_UP ~* '^S72\.[0-9]' 
OR d.DIAG_NO_UP ~* '^S32\.[1-578]' 
OR d.DIAG_NO_UP ~* '^S71\.8')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS FALL_HIP_FRACT_FLAG,
CASE
WHEN
(d.DIAG_NO_UP = 'J95.802' 
OR d.DIAG_TEXT ~* '(呼吸机相关性肺炎|呼吸机相关肺炎|VAP)' 
OR (d.DIAG_TEXT ~* '(机械通气|呼吸机|气管插管|气管切开|插管)' 
AND d.DIAG_TEXT ~ '(肺炎|肺部感染)'))
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.ICU_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS ICU_VAP_FLAG,
CASE
WHEN
(d.DIAG_NO_UP LIKE 'T82.700%' 
OR d.DIAG_TEXT ~* '(血管导管.*感染|导管相关血流感染|CRBSI|CLABSI)' 
OR (d.DIAG_TEXT ~* '(中心静脉导管|CVC|PICC|PORT)' 
AND d.DIAG_TEXT ~ '(感染|血流感染)'))
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.ICU_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS ICU_CLABSI_FLAG,
CASE
WHEN
(d.DIAG_NO_UP = 'T83.500X003' 
OR d.DIAG_TEXT ~* '(导尿管相关性尿路感染|尿管相关性尿路感染|导尿管相关性感染|CAUTI)' 
OR (d.DIAG_TEXT ~* '(导尿|留置尿管)' 
AND d.DIAG_TEXT ~ '(尿路感染|泌尿系感染|泌尿道感染)'))
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
AND COALESCE(c.ICU_FLAG,
     0) = 1
THEN '98175'
ELSE '98176'
END AS ICU_CAUTI_FLAG,
CASE
WHEN
(d.DIAG_NO_UP LIKE 'Y40.%' 
OR d.DIAG_NO_UP = 'Y42.3' 
OR d.DIAG_NO_UP IN ('Y43.1',
     'Y43.3') 
OR d.DIAG_NO_UP IN ('Y44.2',
     'Y44.3',
     'Y44.4',
     'Y44.5') 
OR d.DIAG_NO_UP LIKE 'Y45.%' 
OR d.DIAG_NO_UP LIKE 'Y52.%' 
OR d.DIAG_NO_UP IN ('Y57.5',
     'Y57.6'))
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS DRUG_AE_FLAG,
CASE
WHEN
(d.DIAG_NO_UP LIKE 'Y40.%')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS ABX_AE_FLAG,
CASE
WHEN
(d.DIAG_NO_UP = 'Y42.3')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS ANTIDIAB_AE_FLAG,
CASE
WHEN
(d.DIAG_NO_UP IN ('Y43.1',
     'Y43.3'))
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS CHEMO_AE_FLAG,
CASE
WHEN
(d.DIAG_NO_UP IN ('Y44.2',
     'Y44.3',
     'Y44.4',
     'Y44.5'))
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS ANTICOAG_AE_FLAG,
CASE
WHEN
(d.DIAG_NO_UP LIKE 'Y45.%')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS ANALG_AE_FLAG,
CASE
WHEN
(d.DIAG_NO_UP LIKE 'Y52.%')
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS CARDIOVAS_AE_FLAG,
CASE
WHEN
(d.DIAG_NO_UP IN ('Y57.5',
     'Y57.6'))
AND d.ADMISSION_CONDITION_CODE NOT IN ('64639') --入院病情 不为「有」，NULL 排除
THEN '98175'
ELSE '98176'
END AS CONTRAST_AE_FLAG
FROM tmp.tmp_inp_qctag_dx_01_base d
LEFT JOIN tmp.tmp_inp_qctag_dx_03c_scope s
ON s.ENCOUNTER_KEY = d.source_encounter_id
AND s.HOSPITAL_KEY = d.source_hospital_soid
LEFT JOIN tmp.tmp_inp_qctag_dx_04_room r
ON r.ENCOUNTER_KEY = d.source_encounter_id
AND r.HOSPITAL_KEY = d.source_hospital_soid
LEFT JOIN tmp.tmp_inp_qctag_dx_05_any_surg a
ON a.ENCOUNTER_KEY = d.source_encounter_id
AND a.HOSPITAL_KEY = d.source_hospital_soid
LEFT JOIN tmp.tmp_inp_qctag_dx_06f_ctx c
ON c.ENCOUNTER_KEY = d.source_encounter_id
AND c.HOSPITAL_KEY = d.source_hospital_soid
;
CREATE INDEX idx_tmp_inp_qctag_dx_09_key
ON tmp.tmp_inp_qctag_dx_09_flags
(
DIAGNOSIS_ID
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_99_final;
CREATE TABLE tmp.tmp_inp_qctag_dx_99_final
(
DIAGNOSIS_ID varchar(64),
DIAGNOSIS_AT timestamp,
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
ADMISSION_CONDITION_NO varchar(64),
NO_COMP_FLAG varchar(8),
OP_PAT_FLAG varchar(8),
POST_PE_FLAG varchar(8),
POST_DVT_FLAG varchar(8),
POST_SEPSIS_FLAG varchar(8),
POST_HEMOR_FLAG varchar(8),
POST_DEHISC_FLAG varchar(8),
POST_SUDDEN_FLAG varchar(8),
POST_RESP_FAIL_FLAG varchar(8),
POST_METAB_DIS_FLAG varchar(8),
OP_REL_INFECT_FLAG varchar(8),
OP_FOREIGN_FLAG varchar(8),
ANES_COMP_FLAG varchar(8),
POST_PULM_DIS_FLAG varchar(8),
OP_PUNCT_INJ_FLAG varchar(8),
POST_AKI_FLAG varchar(8),
POST_DIGEST_COMP_FLAG varchar(8),
POST_CIRC_COMP_FLAG varchar(8),
POST_NEURO_COMP_FLAG varchar(8),
POST_EYE_COMP_FLAG varchar(8),
POST_EAR_COMP_FLAG varchar(8),
POST_MUSC_COMP_FLAG varchar(8),
POST_URO_COMP_FLAG varchar(8),
POST_ORAL_COMP_FLAG varchar(8),
IMPL_COMP_FLAG varchar(8),
CV_IMPL_COMP_FLAG varchar(8),
GU_IMPL_COMP_FLAG varchar(8),
ORT_IMPL_COMP_FLAG varchar(8),
OTH_IMPL_COMP_FLAG varchar(8),
TRANS_COMP_FLAG varchar(8),
REPLAMP_COMP_FLAG varchar(8),
OTH_OP_COMP_FLAG varchar(8),
NEONAT_TRAUMA_FLAG varchar(8),
VAG_DELIV_COMP_FLAG varchar(8),
CS_DELIV_COMP_FLAG varchar(8),
PRESS_INJ_FLAG varchar(8),
INFUS_RX_FLAG varchar(8),
TRFUS_RX_FLAG varchar(8),
IATRO_PTX_FLAG varchar(8),
FALL_HIP_FRACT_FLAG varchar(8),
ICU_VAP_FLAG varchar(8),
ICU_CLABSI_FLAG varchar(8),
ICU_CAUTI_FLAG varchar(8),
DRUG_AE_FLAG varchar(8),
ABX_AE_FLAG varchar(8),
ANTIDIAB_AE_FLAG varchar(8),
CHEMO_AE_FLAG varchar(8),
ANTICOAG_AE_FLAG varchar(8),
ANALG_AE_FLAG varchar(8),
CARDIOVAS_AE_FLAG varchar(8),
CONTRAST_AE_FLAG varchar(8),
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
INSERT INTO tmp.tmp_inp_qctag_dx_99_final
(
DIAGNOSIS_ID,
DIAGNOSIS_AT,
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
ADMISSION_CONDITION_NO,
NO_COMP_FLAG,
OP_PAT_FLAG,
POST_PE_FLAG,
POST_DVT_FLAG,
POST_SEPSIS_FLAG,
POST_HEMOR_FLAG,
POST_DEHISC_FLAG,
POST_SUDDEN_FLAG,
POST_RESP_FAIL_FLAG,
POST_METAB_DIS_FLAG,
OP_REL_INFECT_FLAG,
OP_FOREIGN_FLAG,
ANES_COMP_FLAG,
POST_PULM_DIS_FLAG,
OP_PUNCT_INJ_FLAG,
POST_AKI_FLAG,
POST_DIGEST_COMP_FLAG,
POST_CIRC_COMP_FLAG,
POST_NEURO_COMP_FLAG,
POST_EYE_COMP_FLAG,
POST_EAR_COMP_FLAG,
POST_MUSC_COMP_FLAG,
POST_URO_COMP_FLAG,
POST_ORAL_COMP_FLAG,
IMPL_COMP_FLAG,
CV_IMPL_COMP_FLAG,
GU_IMPL_COMP_FLAG,
ORT_IMPL_COMP_FLAG,
OTH_IMPL_COMP_FLAG,
TRANS_COMP_FLAG,
REPLAMP_COMP_FLAG,
OTH_OP_COMP_FLAG,
NEONAT_TRAUMA_FLAG,
VAG_DELIV_COMP_FLAG,
CS_DELIV_COMP_FLAG,
PRESS_INJ_FLAG,
INFUS_RX_FLAG,
TRFUS_RX_FLAG,
IATRO_PTX_FLAG,
FALL_HIP_FRACT_FLAG,
ICU_VAP_FLAG,
ICU_CLABSI_FLAG,
ICU_CAUTI_FLAG,
DRUG_AE_FLAG,
ABX_AE_FLAG,
ANTIDIAB_AE_FLAG,
CHEMO_AE_FLAG,
ANTICOAG_AE_FLAG,
ANALG_AE_FLAG,
CARDIOVAS_AE_FLAG,
CONTRAST_AE_FLAG,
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
b.DIAGNOSIS_ID AS DIAGNOSIS_ID,
b.DIAGNOSIS_AT AS DIAGNOSIS_AT,
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
CAST(b.FULL_NAME AS VARCHAR(128)) AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
b.GENDER_NO AS GENDER_NO,
b.GENDER_NAME AS GENDER_NAME,
b.RECORD_AT AS RECORD_AT,
b.ADMIT_AT AS ADMIT_AT,
CAST(b.ADM_DEPT_ID AS VARCHAR) AS ADMIT_DEPT_ID,
CAST(b.ADM_DEPT_NO AS VARCHAR(32)) AS ADMIT_DEPT_NO,
CAST(b.ADM_DEPT_NAME AS VARCHAR(64)) AS ADMIT_DEPT_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
CAST(b.DISCH_DEPT_ID AS VARCHAR) AS DISCH_DEPT_ID,
CAST(b.DISCH_DEPT_NO AS VARCHAR(32)) AS DISCH_DEPT_NO,
CAST(b.DISCH_DEPT_NAME AS VARCHAR(64)) AS DISCH_DEPT_NAME,
CAST(b.ATND_DOCTOR_ID AS VARCHAR) AS ATTENDING_DOCTOR_ID,
CAST(b.ATND_DOCTOR_NO AS VARCHAR) AS ATTENDING_DOCTOR_NO,
CAST(b.ATND_DOCTOR_NAME AS VARCHAR(128)) AS ATTENDING_DOCTOR_NAME,
CAST(b.PRIMARY_DIAG_NO AS VARCHAR) AS PRIMARY_DIAG_NO,
CAST(COALESCE(b.PRIMARY_DIAG_NAME,
     b.DIAGNOSIS_DESC) AS VARCHAR(128)) AS PRIMARY_DIAG_NAME,
CAST(b.ADMISSION_CONDITION_CODE AS VARCHAR) AS ADMISSION_CONDITION_NO,
CASE
WHEN
f.POST_PE_FLAG = '98176'
AND f.POST_DVT_FLAG = '98176'
AND f.POST_SEPSIS_FLAG = '98176'
AND f.POST_HEMOR_FLAG = '98176'
AND f.POST_DEHISC_FLAG = '98176'
AND f.POST_SUDDEN_FLAG = '98176'
AND f.POST_RESP_FAIL_FLAG = '98176'
AND f.POST_METAB_DIS_FLAG = '98176'
AND f.OP_REL_INFECT_FLAG = '98176'
AND f.OP_FOREIGN_FLAG = '98176'
AND f.ANES_COMP_FLAG = '98176'
AND f.POST_PULM_DIS_FLAG = '98176'
AND f.OP_PUNCT_INJ_FLAG = '98176'
AND f.POST_AKI_FLAG = '98176'
AND f.POST_DIGEST_COMP_FLAG = '98176'
AND f.POST_CIRC_COMP_FLAG = '98176'
AND f.POST_NEURO_COMP_FLAG = '98176'
AND f.POST_EYE_COMP_FLAG = '98176'
AND f.POST_EAR_COMP_FLAG = '98176'
AND f.POST_MUSC_COMP_FLAG = '98176'
AND f.POST_URO_COMP_FLAG = '98176'
AND f.POST_ORAL_COMP_FLAG = '98176'
AND f.IMPL_COMP_FLAG = '98176'
AND f.CV_IMPL_COMP_FLAG = '98176'
AND f.GU_IMPL_COMP_FLAG = '98176'
AND f.ORT_IMPL_COMP_FLAG = '98176'
AND f.OTH_IMPL_COMP_FLAG = '98176'
AND f.TRANS_COMP_FLAG = '98176'
AND f.REPLAMP_COMP_FLAG = '98176'
AND f.OTH_OP_COMP_FLAG = '98176'
AND f.NEONAT_TRAUMA_FLAG = '98176'
AND f.VAG_DELIV_COMP_FLAG = '98176'
AND f.CS_DELIV_COMP_FLAG = '98176'
AND f.PRESS_INJ_FLAG = '98176'
AND f.INFUS_RX_FLAG = '98176'
AND f.TRFUS_RX_FLAG = '98176'
AND f.IATRO_PTX_FLAG = '98176'
AND f.FALL_HIP_FRACT_FLAG = '98176'
AND f.ICU_VAP_FLAG = '98176'
AND f.ICU_CLABSI_FLAG = '98176'
AND f.ICU_CAUTI_FLAG = '98176'
AND f.DRUG_AE_FLAG = '98176'
AND f.ABX_AE_FLAG = '98176'
AND f.ANTIDIAB_AE_FLAG = '98176'
AND f.CHEMO_AE_FLAG = '98176'
AND f.ANTICOAG_AE_FLAG = '98176'
AND f.ANALG_AE_FLAG = '98176'
AND f.CARDIOVAS_AE_FLAG = '98176'
AND f.CONTRAST_AE_FLAG = '98176'
THEN '98175'
ELSE '98176'
END AS NO_COMP_FLAG,
f.OP_PAT_FLAG AS OP_PAT_FLAG,
f.POST_PE_FLAG AS POST_PE_FLAG,
f.POST_DVT_FLAG AS POST_DVT_FLAG,
f.POST_SEPSIS_FLAG AS POST_SEPSIS_FLAG,
f.POST_HEMOR_FLAG AS POST_HEMOR_FLAG,
f.POST_DEHISC_FLAG AS POST_DEHISC_FLAG,
f.POST_SUDDEN_FLAG AS POST_SUDDEN_FLAG,
f.POST_RESP_FAIL_FLAG AS POST_RESP_FAIL_FLAG,
f.POST_METAB_DIS_FLAG AS POST_METAB_DIS_FLAG,
f.OP_REL_INFECT_FLAG AS OP_REL_INFECT_FLAG,
f.OP_FOREIGN_FLAG AS OP_FOREIGN_FLAG,
f.ANES_COMP_FLAG AS ANES_COMP_FLAG,
f.POST_PULM_DIS_FLAG AS POST_PULM_DIS_FLAG,
f.OP_PUNCT_INJ_FLAG AS OP_PUNCT_INJ_FLAG,
f.POST_AKI_FLAG AS POST_AKI_FLAG,
f.POST_DIGEST_COMP_FLAG AS POST_DIGEST_COMP_FLAG,
f.POST_CIRC_COMP_FLAG AS POST_CIRC_COMP_FLAG,
f.POST_NEURO_COMP_FLAG AS POST_NEURO_COMP_FLAG,
f.POST_EYE_COMP_FLAG AS POST_EYE_COMP_FLAG,
f.POST_EAR_COMP_FLAG AS POST_EAR_COMP_FLAG,
f.POST_MUSC_COMP_FLAG AS POST_MUSC_COMP_FLAG,
f.POST_URO_COMP_FLAG AS POST_URO_COMP_FLAG,
f.POST_ORAL_COMP_FLAG AS POST_ORAL_COMP_FLAG,
f.IMPL_COMP_FLAG AS IMPL_COMP_FLAG,
f.CV_IMPL_COMP_FLAG AS CV_IMPL_COMP_FLAG,
f.GU_IMPL_COMP_FLAG AS GU_IMPL_COMP_FLAG,
f.ORT_IMPL_COMP_FLAG AS ORT_IMPL_COMP_FLAG,
f.OTH_IMPL_COMP_FLAG AS OTH_IMPL_COMP_FLAG,
f.TRANS_COMP_FLAG AS TRANS_COMP_FLAG,
f.REPLAMP_COMP_FLAG AS REPLAMP_COMP_FLAG,
f.OTH_OP_COMP_FLAG AS OTH_OP_COMP_FLAG,
f.NEONAT_TRAUMA_FLAG AS NEONAT_TRAUMA_FLAG,
f.VAG_DELIV_COMP_FLAG AS VAG_DELIV_COMP_FLAG,
f.CS_DELIV_COMP_FLAG AS CS_DELIV_COMP_FLAG,
f.PRESS_INJ_FLAG AS PRESS_INJ_FLAG,
f.INFUS_RX_FLAG AS INFUS_RX_FLAG,
f.TRFUS_RX_FLAG AS TRFUS_RX_FLAG,
f.IATRO_PTX_FLAG AS IATRO_PTX_FLAG,
f.FALL_HIP_FRACT_FLAG AS FALL_HIP_FRACT_FLAG,
f.ICU_VAP_FLAG AS ICU_VAP_FLAG,
f.ICU_CLABSI_FLAG AS ICU_CLABSI_FLAG,
f.ICU_CAUTI_FLAG AS ICU_CAUTI_FLAG,
f.DRUG_AE_FLAG AS DRUG_AE_FLAG,
f.ABX_AE_FLAG AS ABX_AE_FLAG,
f.ANTIDIAB_AE_FLAG AS ANTIDIAB_AE_FLAG,
f.CHEMO_AE_FLAG AS CHEMO_AE_FLAG,
f.ANTICOAG_AE_FLAG AS ANTICOAG_AE_FLAG,
f.ANALG_AE_FLAG AS ANALG_AE_FLAG,
f.CARDIOVAS_AE_FLAG AS CARDIOVAS_AE_FLAG,
f.CONTRAST_AE_FLAG AS CONTRAST_AE_FLAG,
CAST(b.INPATIENT_STATUS_NAME AS VARCHAR(64)) AS CURRENT_STATUS,
b.SOURCE_HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.SOURCE_HOSPITAL_AREA_ID AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
CAST(b.DIAG_DELETE_FLAG AS SMALLINT) AS IS_DEL,
COALESCE(b.RECORD_AT,
     b.SOURCE_LAKE_MODIFIED_AT) AS CREATED_AT,
COALESCE(b.RECORD_AT,
     b.SOURCE_LAKE_MODIFIED_AT,
     clock_timestamp()) AS MODIFIED_AT,
'ODS' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(b.SOURCE_LAKE_MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_dx_01_base b
INNER JOIN tmp.tmp_inp_qctag_dx_09_flags f
ON f.DIAGNOSIS_ID = b.DIAGNOSIS_ID
WHERE
b.DIAG_DELETE_FLAG = 0
AND b.ENCOUNTER_DELETE_FLAG = 0
;
CREATE INDEX idx_tmp_inp_qctag_dx_99_key
ON tmp.tmp_inp_qctag_dx_99_final
(
DIAGNOSIS_ID,
SYS_SOID,
HOSP_SCOPE_SOID
);
DELETE 
FROM public.INP_QCTAG_DX t
USING tmp.tmp_inp_qctag_dx_main m
WHERE
t.DIAGNOSIS_ID = m.DIAGNOSIS_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.INP_QCTAG_DX
(
DIAGNOSIS_ID,
DIAGNOSIS_AT,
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
ADMISSION_CONDITION_NO,
NO_COMP_FLAG,
OP_PAT_FLAG,
POST_PE_FLAG,
POST_DVT_FLAG,
POST_SEPSIS_FLAG,
POST_HEMOR_FLAG,
POST_DEHISC_FLAG,
POST_SUDDEN_FLAG,
POST_RESP_FAIL_FLAG,
POST_METAB_DIS_FLAG,
OP_REL_INFECT_FLAG,
OP_FOREIGN_FLAG,
ANES_COMP_FLAG,
POST_PULM_DIS_FLAG,
OP_PUNCT_INJ_FLAG,
POST_AKI_FLAG,
POST_DIGEST_COMP_FLAG,
POST_CIRC_COMP_FLAG,
POST_NEURO_COMP_FLAG,
POST_EYE_COMP_FLAG,
POST_EAR_COMP_FLAG,
POST_MUSC_COMP_FLAG,
POST_URO_COMP_FLAG,
POST_ORAL_COMP_FLAG,
IMPL_COMP_FLAG,
CV_IMPL_COMP_FLAG,
GU_IMPL_COMP_FLAG,
ORT_IMPL_COMP_FLAG,
OTH_IMPL_COMP_FLAG,
TRANS_COMP_FLAG,
REPLAMP_COMP_FLAG,
OTH_OP_COMP_FLAG,
NEONAT_TRAUMA_FLAG,
VAG_DELIV_COMP_FLAG,
CS_DELIV_COMP_FLAG,
PRESS_INJ_FLAG,
INFUS_RX_FLAG,
TRFUS_RX_FLAG,
IATRO_PTX_FLAG,
FALL_HIP_FRACT_FLAG,
ICU_VAP_FLAG,
ICU_CLABSI_FLAG,
ICU_CAUTI_FLAG,
DRUG_AE_FLAG,
ABX_AE_FLAG,
ANTIDIAB_AE_FLAG,
CHEMO_AE_FLAG,
ANTICOAG_AE_FLAG,
ANALG_AE_FLAG,
CARDIOVAS_AE_FLAG,
CONTRAST_AE_FLAG,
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
f.DIAGNOSIS_ID AS DIAGNOSIS_ID,
     -- 诊断ID,
f.DIAGNOSIS_AT AS DIAGNOSIS_AT,
     -- 诊断时间,
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID,
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码,
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号,
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称,
f.PERSON_ID AS PERSON_ID,
     -- 患者ID,
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名,
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期,
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码,
f.GENDER_NO AS GENDER_NO,
     -- 性别编号,
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称,
f.RECORD_AT AS RECORD_AT,
     -- 记录时间,
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间,
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室ID,
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编号,
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称,
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间,
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID,
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号,
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称,
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 诊断医生ID,
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 诊断医生编号,
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 诊断医生名称,
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主诊断编号,
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主诊断名称,
f.ADMISSION_CONDITION_NO AS ADMISSION_CONDITION_NO,
     -- 入院病情编号,
f.NO_COMP_FLAG AS NO_COMP_FLAG,
     -- 无并发症标志,
f.OP_PAT_FLAG AS OP_PAT_FLAG,
     -- 手术患者标志,
f.POST_PE_FLAG AS POST_PE_FLAG,
     -- 术后肺栓塞标志,
f.POST_DVT_FLAG AS POST_DVT_FLAG,
     -- 术后深静脉血栓标志,
f.POST_SEPSIS_FLAG AS POST_SEPSIS_FLAG,
     -- 术后脓毒症标志,
f.POST_HEMOR_FLAG AS POST_HEMOR_FLAG,
     -- 术后出血或血肿标志,
f.POST_DEHISC_FLAG AS POST_DEHISC_FLAG,
     -- 术后伤口裂开标志,
f.POST_SUDDEN_FLAG AS POST_SUDDEN_FLAG,
     -- 术后猝死标志,
f.POST_RESP_FAIL_FLAG AS POST_RESP_FAIL_FLAG,
     -- 术后呼吸衰竭标志,
f.POST_METAB_DIS_FLAG AS POST_METAB_DIS_FLAG,
     -- 术后代谢紊乱标志,
f.OP_REL_INFECT_FLAG AS OP_REL_INFECT_FLAG,
     -- 手术相关感染标志,
f.OP_FOREIGN_FLAG AS OP_FOREIGN_FLAG,
     -- 手术异物遗留标志,
f.ANES_COMP_FLAG AS ANES_COMP_FLAG,
     -- 麻醉并发症标志,
f.POST_PULM_DIS_FLAG AS POST_PULM_DIS_FLAG,
     -- 术后肺部疾病标志,
f.OP_PUNCT_INJ_FLAG AS OP_PUNCT_INJ_FLAG,
     -- 手术穿刺或撕裂伤标志,
f.POST_AKI_FLAG AS POST_AKI_FLAG,
     -- 术后急性肾损伤标志,
f.POST_DIGEST_COMP_FLAG AS POST_DIGEST_COMP_FLAG,
     -- 术后消化系统并发症标志,
f.POST_CIRC_COMP_FLAG AS POST_CIRC_COMP_FLAG,
     -- 术后循环系统并发症标志,
f.POST_NEURO_COMP_FLAG AS POST_NEURO_COMP_FLAG,
     -- 术后神经系统并发症标志,
f.POST_EYE_COMP_FLAG AS POST_EYE_COMP_FLAG,
     -- 术后眼部并发症标志,
f.POST_EAR_COMP_FLAG AS POST_EAR_COMP_FLAG,
     -- 术后耳部并发症标志,
f.POST_MUSC_COMP_FLAG AS POST_MUSC_COMP_FLAG,
     -- 术后肌肉骨骼并发症标志,
f.POST_URO_COMP_FLAG AS POST_URO_COMP_FLAG,
     -- 术后泌尿系统并发症标志,
f.POST_ORAL_COMP_FLAG AS POST_ORAL_COMP_FLAG,
     -- 术后口腔并发症标志,
f.IMPL_COMP_FLAG AS IMPL_COMP_FLAG,
     -- 植入物并发症标志,
f.CV_IMPL_COMP_FLAG AS CV_IMPL_COMP_FLAG,
     -- 心血管植入物并发症标志,
f.GU_IMPL_COMP_FLAG AS GU_IMPL_COMP_FLAG,
     -- 泌尿生殖植入物并发症标志,
f.ORT_IMPL_COMP_FLAG AS ORT_IMPL_COMP_FLAG,
     -- 骨科植入物并发症标志,
f.OTH_IMPL_COMP_FLAG AS OTH_IMPL_COMP_FLAG,
     -- 其他植入物并发症标志,
f.TRANS_COMP_FLAG AS TRANS_COMP_FLAG,
     -- 移植并发症标志,
f.REPLAMP_COMP_FLAG AS REPLAMP_COMP_FLAG,
     -- 再植或移植物并发症标志,
f.OTH_OP_COMP_FLAG AS OTH_OP_COMP_FLAG,
     -- 其他手术并发症标志,
f.NEONAT_TRAUMA_FLAG AS NEONAT_TRAUMA_FLAG,
     -- 新生儿产伤标志,
f.VAG_DELIV_COMP_FLAG AS VAG_DELIV_COMP_FLAG,
     -- 阴道分娩并发症标志,
f.CS_DELIV_COMP_FLAG AS CS_DELIV_COMP_FLAG,
     -- 剖宫产并发症标志,
f.PRESS_INJ_FLAG AS PRESS_INJ_FLAG,
     -- 压力性损伤标志,
f.INFUS_RX_FLAG AS INFUS_RX_FLAG,
     -- 输液反应标志,
f.TRFUS_RX_FLAG AS TRFUS_RX_FLAG,
     -- 输血反应标志,
f.IATRO_PTX_FLAG AS IATRO_PTX_FLAG,
     -- 医源性气胸标志,
f.FALL_HIP_FRACT_FLAG AS FALL_HIP_FRACT_FLAG,
     -- 跌倒髋部骨折标志,
f.ICU_VAP_FLAG AS ICU_VAP_FLAG,
     -- ICU呼吸机相关肺炎标志,
f.ICU_CLABSI_FLAG AS ICU_CLABSI_FLAG,
     -- ICU中心静脉导管相关血流感染标志,
f.ICU_CAUTI_FLAG AS ICU_CAUTI_FLAG,
     -- ICU导尿管相关尿路感染标志,
f.DRUG_AE_FLAG AS DRUG_AE_FLAG,
     -- 药物不良事件标志,
f.ABX_AE_FLAG AS ABX_AE_FLAG,
     -- 抗菌药物不良事件标志,
f.ANTIDIAB_AE_FLAG AS ANTIDIAB_AE_FLAG,
     -- 降糖药不良事件标志,
f.CHEMO_AE_FLAG AS CHEMO_AE_FLAG,
     -- 化疗药不良事件标志,
f.ANTICOAG_AE_FLAG AS ANTICOAG_AE_FLAG,
     -- 抗凝药不良事件标志,
f.ANALG_AE_FLAG AS ANALG_AE_FLAG,
     -- 镇痛药不良事件标志,
f.CARDIOVAS_AE_FLAG AS CARDIOVAS_AE_FLAG,
     -- 心血管药物不良事件标志,
f.CONTRAST_AE_FLAG AS CONTRAST_AE_FLAG,
     -- 造影剂不良事件标志,
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态,
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 源院区ID,
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 源院区编号,
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构SOID,
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID,
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID,
f.IS_DEL AS IS_DEL,
     -- 删除标志,
f.CREATED_AT AS CREATED_AT,
     -- 创建时间,
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间,
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源,
f.IS_SYNC AS IS_SYNC,
     -- 同步标志,
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间,
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间,
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表时间,
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_dx_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_09_flags;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06f_ctx;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06e_sepsis;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06d_death;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06c_deliv;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06b_order_evid;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_06a_icu;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_05b_enc_list;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_05_any_surg;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_04_room;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_03c_scope;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_03b_proc_agg;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_03a_proc_cat;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_02_proc;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_01b_primary;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_01b_primary_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_00_enc_visit;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_00_op_visit;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_00_surg_class;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_main;
```

