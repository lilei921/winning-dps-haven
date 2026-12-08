# 作业: 医疗服务质量安全_60 - SQL脚本

共 4 个子作业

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

## 子作业 2 (job503594143193753603 - INP_QCTAG_DX_TYPE_REC_60)

目标表：PUBLIC.INP_QCTAG_DX_TYPE_REC


```sql
-- ============================================================
-- INP_QCTAG_DX_TYPE_REC 医疗服务质量安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_DX_TYPE_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径依据: 01 质量指标核查协作医疗服务与年度改进目标ODS_SQL补全.xlsx
--           医疗服务能力与医院质量安全指标 第6行 收治病种数量（ICD-10四位亚目数量）
--           指标编码 MR_MRA_RCD_DRG_DCNT_ICD10_4DIGIT，产品编码 HSI03034660
-- 事实粒度: 一行一份最新有效病案首页的一条主要诊断记录
--           主键 INP_DX_TYPE_REC_ID = ods_win60.mahp_dmts_icd_diagnosis.mahp_dmts_icd_diagnosis_id
-- 说明: 病案首页按医院＋就诊ID取 MODIFIED_AT 倒序、MAHP_DMTS_ID 倒序的第一份有效首页（IS_DEL=0），
--       再取其 IS_DEL=0 且 DIAGNOSIS_TYPE_CODE=957005 的主要诊断记录；
--       病种编号按 ODS_SQL 口径规范化：UPPER(TRIM(DIAGNOSIS_NO)) 去点号，合法字母加三位数字起始取前四位为亚目。
--       病案来源由原患者住院诊断（inp_patient_enc_diagnosis）改为本行 ODS_SQL 指定的病案首页诊断。
--       受影响键按就诊范围回集全部病案首页，保证首页被新版本替代后旧首页的病种行仍可被清理。
-- 重生成: 2026-11-23 按《通用ETL抽取模板规则.md》重生成；
--         实际收治标志沿用本表既有口径（首次入病房时间非空为是），当前记录状态按元数据值域输出启用。
-- 校验: 静态结构校验通过；HOSPITAL_HDW_GA2604 事务内执行（未来水位空批、全量批、合成样例、
--       首页替换与诊断删除清理、幂等重跑）全部通过后回滚。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_changed;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_00_changed
(
encounter_id numeric,
hospital_soid numeric
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_00_changed
(
encounter_id,
hospital_soid
)
SELECT DISTINCT
ie.encounter_id AS encounter_id,
ie.hospital_soid AS hospital_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = m.mahp_dmts_id
AND d.hospital_soid = m.hospital_soid
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_00_key
ON tmp.tmp_inp_qctag_dx_type_rec_00_changed (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_key;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_00_key
(
INP_DX_TYPE_REC_ID varchar(64),
source_diagnosis_id numeric,
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
source_hospital_area_id numeric,
source_first_admitted_to_ward_at timestamp,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_00_key
(
INP_DX_TYPE_REC_ID,
source_diagnosis_id,
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
source_hospital_area_id,
source_first_admitted_to_ward_at,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(d.mahp_dmts_icd_diagnosis_id AS VARCHAR) AS INP_DX_TYPE_REC_ID,
d.mahp_dmts_icd_diagnosis_id AS source_diagnosis_id,
m.mahp_dmts_id AS source_mahp_dmts_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
ie.source_hospital_area_id AS source_hospital_area_id,
ie.first_admitted_to_ward_at AS source_first_admitted_to_ward_at,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_inp_qctag_dx_type_rec_00_changed c
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = c.encounter_id
AND ie.hospital_soid = c.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = ie.encounter_id
AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_id = m.mahp_dmts_id
AND d.hospital_soid = m.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_00k_key
ON tmp.tmp_inp_qctag_dx_type_rec_00_key (INP_DX_TYPE_REC_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_00k_enc
ON tmp.tmp_inp_qctag_dx_type_rec_00_key (source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_main;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_main
(
INP_DX_TYPE_REC_ID varchar(64),
source_diagnosis_id numeric,
source_mahp_dmts_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
source_hospital_area_id numeric,
source_first_admitted_to_ward_at timestamp,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_main
(
INP_DX_TYPE_REC_ID,
source_diagnosis_id,
source_mahp_dmts_id,
source_encounter_id,
source_hospital_soid,
source_hospital_area_id,
source_first_admitted_to_ward_at,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
k.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
k.source_diagnosis_id AS source_diagnosis_id,
k.source_mahp_dmts_id AS source_mahp_dmts_id,
k.source_encounter_id AS source_encounter_id,
k.source_hospital_soid AS source_hospital_soid,
k.source_hospital_area_id AS source_hospital_area_id,
k.source_first_admitted_to_ward_at AS source_first_admitted_to_ward_at,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_inp_qctag_dx_type_rec_00_key k
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_main_key
ON tmp.tmp_inp_qctag_dx_type_rec_main (INP_DX_TYPE_REC_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_main_enc
ON tmp.tmp_inp_qctag_dx_type_rec_main (source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate
(
mahp_dmts_id numeric,
encounter_id numeric,
hospital_soid numeric,
rec_date timestamp,
home_modified_at timestamp
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate
(
mahp_dmts_id,
encounter_id,
hospital_soid,
rec_date,
home_modified_at
)
SELECT DISTINCT
m.mahp_dmts_id AS mahp_dmts_id,
m.encounter_id AS encounter_id,
m.hospital_soid AS hospital_soid,
COALESCE(m.discharged_at,
     m.discharged_date) AS rec_date,
m.modified_at AS home_modified_at
FROM tmp.tmp_inp_qctag_dx_type_rec_main k
INNER JOIN ods_win60.mahp_dmts_main m
ON m.encounter_id = k.source_encounter_id
AND m.hospital_soid = k.source_hospital_soid
WHERE
m.is_del = 0
AND m.hospital_soid IS NOT NULL
AND m.encounter_id IS NOT NULL
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_01_key
ON tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_02_home_rank;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_02_home_rank
(
mahp_dmts_id numeric,
encounter_id numeric,
hospital_soid numeric,
rec_date timestamp,
home_rn bigint
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_02_home_rank
(
mahp_dmts_id,
encounter_id,
hospital_soid,
rec_date,
home_rn
)
SELECT
h.mahp_dmts_id AS mahp_dmts_id,
h.encounter_id AS encounter_id,
h.hospital_soid AS hospital_soid,
h.rec_date AS rec_date,
ROW_NUMBER() OVER (
PARTITION BY h.hospital_soid,
     h.encounter_id
ORDER BY h.home_modified_at DESC NULLS LAST,
     h.mahp_dmts_id DESC
) AS home_rn
FROM tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate h
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_03_home;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_03_home
(
mahp_dmts_id numeric,
encounter_id numeric,
hospital_soid numeric,
rec_date timestamp
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_03_home
(
mahp_dmts_id,
encounter_id,
hospital_soid,
rec_date
)
SELECT
r.mahp_dmts_id AS mahp_dmts_id,
r.encounter_id AS encounter_id,
r.hospital_soid AS hospital_soid,
r.rec_date AS rec_date
FROM tmp.tmp_inp_qctag_dx_type_rec_02_home_rank r
WHERE
r.home_rn = 1
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_03_key
ON tmp.tmp_inp_qctag_dx_type_rec_03_home (mahp_dmts_id,
     encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_04_dx;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_04_dx
(
INP_DX_TYPE_REC_ID varchar(64),
REC_DATE timestamp,
DX_TYPE_CODE varchar(64),
DX_TYPE_NO varchar(64),
DX_TYPE_NAME varchar(128),
DX_4DIGIT_NO varchar(64),
REAL_ADMIT_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_04_dx
(
INP_DX_TYPE_REC_ID,
REC_DATE,
DX_TYPE_CODE,
DX_TYPE_NO,
DX_TYPE_NAME,
DX_4DIGIT_NO,
REAL_ADMIT_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SOURCE_TABLE_CREATED_AT
)
SELECT
k.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
h.rec_date AS REC_DATE,
UPPER(TRIM(d.diagnosis_no)) AS DX_TYPE_CODE,
REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g') AS DX_TYPE_NO,
d.diagnosis_name AS DX_TYPE_NAME,
CASE
WHEN REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g') ~ '^[A-Z][0-9]{3}'
THEN LEFT(REGEXP_REPLACE(UPPER(TRIM(d.diagnosis_no)),
     '[.]',
     '',
     'g'),
     4)
ELSE NULL
END AS DX_4DIGIT_NO,
CASE
WHEN k.source_first_admitted_to_ward_at IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS REAL_ADMIT_FLAG,
'1' AS CURRENT_STATUS,
CAST(k.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(k.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.SYS_SOID AS SYS_SOID,
CAST(d.is_del AS SMALLINT) AS IS_DEL,
COALESCE(d.created_at,
     d.lake_modified_at) AS CREATED_AT,
COALESCE(d.modified_at,
     d.lake_modified_at) AS MODIFIED_AT,
CAST(d.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_dx_type_rec_main k
INNER JOIN tmp.tmp_inp_qctag_dx_type_rec_03_home h
ON h.mahp_dmts_id = k.source_mahp_dmts_id
AND h.encounter_id = k.source_encounter_id
AND h.hospital_soid = k.source_hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis d
ON d.mahp_dmts_icd_diagnosis_id = k.source_diagnosis_id
AND d.mahp_dmts_id = k.source_mahp_dmts_id
AND d.hospital_soid = k.source_hospital_soid
WHERE
d.is_del = 0
AND CAST(d.diagnosis_type_code AS VARCHAR) = '957005'
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_99_final;
CREATE TABLE tmp.tmp_inp_qctag_dx_type_rec_99_final
(
INP_DX_TYPE_REC_ID varchar(64),
REC_DATE timestamp,
DX_TYPE_CODE varchar(64),
DX_TYPE_NO varchar(64),
DX_TYPE_NAME varchar(128),
DX_4DIGIT_NO varchar(64),
REAL_ADMIT_FLAG varchar(8),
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
INSERT INTO tmp.tmp_inp_qctag_dx_type_rec_99_final
(
INP_DX_TYPE_REC_ID,
REC_DATE,
DX_TYPE_CODE,
DX_TYPE_NO,
DX_TYPE_NAME,
DX_4DIGIT_NO,
REAL_ADMIT_FLAG,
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
x.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
x.REC_DATE AS REC_DATE,
x.DX_TYPE_CODE AS DX_TYPE_CODE,
x.DX_TYPE_NO AS DX_TYPE_NO,
x.DX_TYPE_NAME AS DX_TYPE_NAME,
x.DX_4DIGIT_NO AS DX_4DIGIT_NO,
x.REAL_ADMIT_FLAG AS REAL_ADMIT_FLAG,
x.CURRENT_STATUS AS CURRENT_STATUS,
x.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
x.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
x.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
x.HOSPITAL_SOID AS HOSPITAL_SOID,
x.SYS_SOID AS SYS_SOID,
x.IS_DEL AS IS_DEL,
x.CREATED_AT AS CREATED_AT,
x.MODIFIED_AT AS MODIFIED_AT,
'ODS' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
x.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_dx_type_rec_04_dx x
;
CREATE INDEX idx_tmp_inp_qctag_dx_type_rec_99_key
ON tmp.tmp_inp_qctag_dx_type_rec_99_final (INP_DX_TYPE_REC_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.INP_QCTAG_DX_TYPE_REC t
USING tmp.tmp_inp_qctag_dx_type_rec_main m
WHERE
t.INP_DX_TYPE_REC_ID = m.INP_DX_TYPE_REC_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.INP_QCTAG_DX_TYPE_REC
(
INP_DX_TYPE_REC_ID,
REC_DATE,
DX_TYPE_CODE,
DX_TYPE_NO,
DX_TYPE_NAME,
DX_4DIGIT_NO,
REAL_ADMIT_FLAG,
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
f.INP_DX_TYPE_REC_ID AS INP_DX_TYPE_REC_ID,
     -- 住院病种快照记录ID
f.REC_DATE AS REC_DATE,
     -- 登记日期
f.DX_TYPE_CODE AS DX_TYPE_CODE,
     -- 病种代码
f.DX_TYPE_NO AS DX_TYPE_NO,
     -- 病种编号
f.DX_TYPE_NAME AS DX_TYPE_NAME,
     -- 病种名称
f.DX_4DIGIT_NO AS DX_4DIGIT_NO,
     -- ICD10四位亚目编码
f.REAL_ADMIT_FLAG AS REAL_ADMIT_FLAG,
     -- 实际收治标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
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
     -- 源表时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_dx_type_rec_99_final f
;
COMMIT;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_04_dx;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_03_home;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_02_home_rank;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_01_home_candidate;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_main;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_key;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_dx_type_rec_00_changed;
```

## 子作业 3 (job503594942057670659 - INP_QCTAG_ONC_60)

目标表：PUBLIC.INP_QCTAG_ONC


```sql
-- ============================================================
-- INP_QCTAG_ONC 医疗服务能力与医院质量安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_ONC（住院肿瘤专科事实记录表）
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 01 质量指标核查协作医疗服务与年度改进目标ODS_SQL补全.xlsx【年度改进目标】sheet
--           R9  HSI03034761 肿瘤治疗前临床TNM分期评估率（复合指标）
--           R10 HSI03034671 住院肿瘤患者治疗前完成临床TNM分期评估例数（分子）
--           R11 HSI03034672 住院肿瘤患者人次（分母）
-- 业务分层: 影响键→公共基础字段→恶性肿瘤出院诊断→病案首页与分期→抗肿瘤治疗执行→治疗前分期标志→统一落地
--
-- 【ODS 来源与关联键（均已按现场元数据核验，四表已部署）】
--   ods_win60.mahp_tumour                主键 mahp_id（病案首页ID），无 mahp_dmts_id、无 encounter_id
--                                        关联：t.hospital_soid = h.hospital_soid 
AND t.mahp_id = h.mahp_dmts_id
--                                        等价于指定SQL 的 t.mahp_dmts_id = h.mahp_dmts_id（源表 MAHP_TUMOUR.MAHP_ID → MAHP_MAIN.MAHP_ID）
--   ods_win60.exec_order                 关联：eo.exec_order_id = i.exec_order_id 
AND eo.encounter_id = 就诊ID
--   ods_win60.exec_order_item            关联：i.cli_order_item_id = 医嘱项ID 
AND i.exec_order_id = eo.exec_order_id
--   ods_win60.medicine_hospital_settings 关联：hs.medicine_id = md.medicine_id，抗肿瘤管理级别 399553621/399553622/399575182
--
-- 【现场数据覆盖提示（不影响语法与结构，影响阳性结果量）】
--   当前环境 inpatient_encounter、medicine、nis_mobile_exe 为空表；mahp_tumour 的 42 条记录与已加载的
--   病案首页互不相交；exec_order_item.cli_order_item_id 与已加载医嘱项亦无交集。因此本脚本可执行但暂无可
--   观测的阳性结果，需待现场全量数据到位后复核分布。
--
-- 【字段级口径说明】
--   TUMOR_FLAG          指定SQL R11：同次住院任一有效出院诊断（DIAGNOSIS_TYPE_CODE=256917）ICD-10 去标点大写后命中 C00 至 C97 即 98175。
--   PRE_TNM_FIN_FLAG   指定SQL R9 第05至12步：最新有效首页同条 TNM 三列命中字典 957282/957288/957293 且推定评估时间不晚于出院，
--                       并严格早于本次住院最早规则通过的抗肿瘤执行时间，才记 98175。
--   CLIN_TNM_CODE/NO   取上述完整可用分期记录的 T/N/M 编号组合（源字典 value_no 已含类别字母，如 T2N1M0）。
--                       目标枚举 3900300xx 与源字典 957282/957288/957293 无已验证对照关系，故代码与编号同时承载可读分期值，待字典对照确认后调整。
--   PATH_TNM_CODE/NO   指定SQL 未提供术后病理 TNM 来源，按“0=口径待补”占位，不等于否值 98176，须在补齐病理来源后替换。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_09_tnm;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_08_staging_rank;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_07_exec;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_06_order;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_05b_staging_check;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_05_staging;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_04_homepage;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_03_tumor;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_02_diag;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_00_tnm_dict;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_main;
-- ------------------------------------------------------------
-- 第00步：主临时表，按实际参与源表分段捕获增量键并回连住院主表映射机构与院区
--         实际参与 ODS 业务表 10 张：inpatient_encounter、inp_patient_enc_diagnosis、
--         mahp_dmts_main、mahp_tumour、inp_cli_order_item、exec_order_item、exec_order、
--         medicine、medicine_hospital_settings、nis_mobile_exe
--         按每段不超过 4 张源表拆为 7 段 
UNION，每段均以 inpatient_encounter 为主表取 key 与机构
--         注：ods_win60.mahp_tumour 现场主键为 mahp_id（病案首页ID），既无 mahp_dmts_id 也无 encounter_id，
--             其增量必须经 mahp_dmts_main 以 t.mahp_id = h.mahp_dmts_id 回连就诊键
--             （等价于指定SQL 的 t.mahp_dmts_id = h.mahp_dmts_id，即源表 MAHP_TUMOUR.MAHP_ID）
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_main
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_onc_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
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
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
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
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main h
ON ie.encounter_id = h.encounter_id
AND ie.hospital_soid = h.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
h.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main h
ON ie.encounter_id = h.encounter_id
AND ie.hospital_soid = h.hospital_soid
INNER JOIN ods_win60.mahp_tumour t
ON t.hospital_soid = h.hospital_soid
AND t.mahp_id = h.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
h.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid
INNER JOIN ods_win60.exec_order_item i
ON i.hospital_soid = o.hospital_soid
AND i.cli_order_item_id = o.cli_order_item_id
INNER JOIN ods_win60.exec_order eo
ON eo.hospital_soid = i.hospital_soid
AND eo.exec_order_id = i.exec_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR eo.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid
INNER JOIN ods_win60.medicine md
ON md.hospital_soid = o.hospital_soid
AND md.medicine_id = o.goods_id
AND md.cs_id = o.cs_id
INNER JOIN ods_win60.medicine_hospital_settings hs
ON hs.hospital_soid = o.hospital_soid
AND hs.medicine_id = md.medicine_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR hs.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
hos.id AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.nis_mobile_exe x
ON ie.encounter_id = x.encounter_id
AND ie.hospital_soid = x.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
x.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
CREATE INDEX idx_tmp_inp_qctag_onc_main_key
ON tmp.tmp_inp_qctag_onc_main (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第01步：TNM 内容字典，物化为字符字段后供分期核对复用，避免字典关联中使用函数转换
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_00_tnm_dict
(
CODE_SYSTEM_ID varchar(64),
MATCH_TYPE varchar(8),
MATCH_KEY varchar(256),
VALUE_ID varchar(64),
VALUE_NO varchar(256)
);
INSERT INTO tmp.tmp_inp_qctag_onc_00_tnm_dict
(
CODE_SYSTEM_ID,
MATCH_TYPE,
MATCH_KEY,
VALUE_ID,
VALUE_NO
)
SELECT DISTINCT
v.code_system_id AS CODE_SYSTEM_ID,
'CODE' AS MATCH_TYPE,
v.value_id AS MATCH_KEY,
v.value_id AS VALUE_ID,
NULLIF(UPPER(TRIM(CAST(v.value_no AS VARCHAR))),
     '') AS VALUE_NO
FROM public.value_set v
WHERE
v.is_del = 0
AND v.code_system_id IN (
'957282',
'957288',
'957293'
)
UNION
SELECT DISTINCT
v.code_system_id AS CODE_SYSTEM_ID,
'NO' AS MATCH_TYPE,
NULLIF(UPPER(TRIM(CAST(v.value_no AS VARCHAR))),
     '') AS MATCH_KEY,
v.value_id AS VALUE_ID,
NULLIF(UPPER(TRIM(CAST(v.value_no AS VARCHAR))),
     '') AS VALUE_NO
FROM public.value_set v
WHERE
v.is_del = 0
AND v.code_system_id IN (
'957282',
'957288',
'957293'
)
AND NULLIF(UPPER(TRIM(CAST(v.value_no AS VARCHAR))),
     '') IS NOT NULL;
-- ------------------------------------------------------------
-- 第02步：公共基础字段，从增量键回连住院就诊主表
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_01_base
(
ENCOUNTER_ID varchar(64),
SOURCE_HOSPITAL_SOID numeric,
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
SRC_ADMIT_AT timestamp,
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
INSERT INTO tmp.tmp_inp_qctag_onc_01_base
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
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
SRC_ADMIT_AT,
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
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
COALESCE(ie.modified_at,
     ie.created_at) AS RECORD_AT,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
ie.first_admitted_to_ward_at AS ADMIT_AT,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
ie.admitted_at AS SRC_ADMIT_AT,
'1' AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
ie.created_at AS CREATED_AT,
ie.modified_at AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
Clock_Timestamp() AS LOCAL_CREATED_AT,
Clock_Timestamp() AS LOCAL_MODIFIED_AT,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.value_set encounter_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
ie.is_del = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0;
-- ------------------------------------------------------------
-- 第03步：有效出院诊断明细，ICD-10 去标点并统一大写（256917=出院诊断）
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_02_diag
(
ENCOUNTER_ID varchar(64),
SOURCE_HOSPITAL_SOID numeric,
PATIENT_ENCOUNTER_DIAGNOSIS_ID numeric,
ICD_CODE varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_onc_02_diag
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PATIENT_ENCOUNTER_DIAGNOSIS_ID,
ICD_CODE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
d.patient_encounter_diagnosis_id AS PATIENT_ENCOUNTER_DIAGNOSIS_ID,
NULLIF(REGEXP_REPLACE(UPPER(TRIM(CAST(d.diagnosis_no AS VARCHAR))),
     '[^A-Z0-9]',
     '',
     'g'),
     '') AS ICD_CODE
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis d
ON m.ENCOUNTER_ID_NUM = d.encounter_id
AND m.SOURCE_HOSPITAL_SOID = d.hospital_soid
WHERE
d.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND d.diagnosis_type_code = 256917;
CREATE INDEX idx_tmp_inp_qctag_onc_02_key
ON tmp.tmp_inp_qctag_onc_02_diag (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第04步：恶性肿瘤出院标志，任一 C00 至 C97 及扩展出院诊断命中即 98175
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_03_tumor
(
ENCOUNTER_ID varchar(64),
TUMOR_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_onc_03_tumor
(
ENCOUNTER_ID,
TUMOR_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE
WHEN MAX(
CASE
WHEN d.ICD_CODE ~ '^C[0-9]{2}'
AND SUBSTR(d.ICD_CODE,
     2,
     2) <= '97' 
THEN 1
ELSE 0
END) = 1 
THEN '98175'
ELSE '98176'
END AS TUMOR_FLAG
FROM tmp.tmp_inp_qctag_onc_main m
LEFT JOIN tmp.tmp_inp_qctag_onc_02_diag d
ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_onc_03_key
ON tmp.tmp_inp_qctag_onc_03_tumor (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第05步：同院同住院选择最新有效病案首页（按最后修改时间、首页ID倒序）
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_04_homepage
(
ENCOUNTER_ID varchar(64),
SOURCE_HOSPITAL_SOID numeric,
MAHP_DMTS_ID numeric,
MODIFIED_AT timestamp,
RN numeric
);
INSERT INTO tmp.tmp_inp_qctag_onc_04_homepage
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
MODIFIED_AT,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
h.mahp_dmts_id AS MAHP_DMTS_ID,
h.modified_at AS MODIFIED_AT,
ROW_NUMBER() OVER (
PARTITION BY m.ENCOUNTER_ID
ORDER BY h.modified_at DESC NULLS LAST,
     h.mahp_dmts_id DESC
) AS RN
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN ods_win60.mahp_dmts_main h
ON m.ENCOUNTER_ID_NUM = h.encounter_id
AND m.SOURCE_HOSPITAL_SOID = h.hospital_soid
WHERE
h.is_del = 0
AND COALESCE(h.lake_del_flag,
     0) = 0;
CREATE INDEX idx_tmp_inp_qctag_onc_04_key
ON tmp.tmp_inp_qctag_onc_04_homepage (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第06步：所选首页同条肿瘤分期记录规范化，并为 T/N/M 各自择一匹配键（有代码用代码，无代码用编号）
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_05_staging
(
ENCOUNTER_ID varchar(64),
MAHP_DMTS_ID numeric,
TNM_T_CODE varchar(64),
TNM_T_NO varchar(64),
TNM_N_CODE varchar(64),
TNM_N_NO varchar(64),
TNM_M_CODE varchar(64),
TNM_M_NO varchar(64),
TNM_T_MATCH_TYPE varchar(8),
TNM_T_MATCH_KEY varchar(256),
TNM_N_MATCH_TYPE varchar(8),
TNM_N_MATCH_KEY varchar(256),
TNM_M_MATCH_TYPE varchar(8),
TNM_M_MATCH_KEY varchar(256),
INFERRED_ASSESSMENT_AT timestamp,
DISCHARGE_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_onc_05_staging
(
ENCOUNTER_ID,
MAHP_DMTS_ID,
TNM_T_CODE,
TNM_T_NO,
TNM_N_CODE,
TNM_N_NO,
TNM_M_CODE,
TNM_M_NO,
TNM_T_MATCH_TYPE,
TNM_T_MATCH_KEY,
TNM_N_MATCH_TYPE,
TNM_N_MATCH_KEY,
TNM_M_MATCH_TYPE,
TNM_M_MATCH_KEY,
INFERRED_ASSESSMENT_AT,
DISCHARGE_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
t.mahp_id AS MAHP_DMTS_ID,
CAST(t.tnm_t_code AS VARCHAR) AS TNM_T_CODE,
NULLIF(UPPER(TRIM(CAST(t.tnm_t_no AS VARCHAR))),
     '') AS TNM_T_NO,
CAST(t.tnm_n_code AS VARCHAR) AS TNM_N_CODE,
NULLIF(UPPER(TRIM(CAST(t.tnm_n_no AS VARCHAR))),
     '') AS TNM_N_NO,
CAST(t.tnm_m_code AS VARCHAR) AS TNM_M_CODE,
NULLIF(UPPER(TRIM(CAST(t.tnm_m_no AS VARCHAR))),
     '') AS TNM_M_NO,
CASE 
WHEN t.tnm_t_code IS NOT NULL 
THEN 'CODE' 
ELSE 'NO' 
END AS TNM_T_MATCH_TYPE,
CASE
WHEN t.tnm_t_code IS NOT NULL 
THEN CAST(t.tnm_t_code AS VARCHAR)
ELSE NULLIF(UPPER(TRIM(CAST(t.tnm_t_no AS VARCHAR))),
     '')
END AS TNM_T_MATCH_KEY,
CASE 
WHEN t.tnm_n_code IS NOT NULL 
THEN 'CODE' 
ELSE 'NO' 
END AS TNM_N_MATCH_TYPE,
CASE
WHEN t.tnm_n_code IS NOT NULL 
THEN CAST(t.tnm_n_code AS VARCHAR)
ELSE NULLIF(UPPER(TRIM(CAST(t.tnm_n_no AS VARCHAR))),
     '')
END AS TNM_N_MATCH_KEY,
CASE 
WHEN t.tnm_m_code IS NOT NULL 
THEN 'CODE' 
ELSE 'NO' 
END AS TNM_M_MATCH_TYPE,
CASE
WHEN t.tnm_m_code IS NOT NULL 
THEN CAST(t.tnm_m_code AS VARCHAR)
ELSE NULLIF(UPPER(TRIM(CAST(t.tnm_m_no AS VARCHAR))),
     '')
END AS TNM_M_MATCH_KEY,
CAST(t.created_at AS TIMESTAMP) AS INFERRED_ASSESSMENT_AT,
b.DISCHARGE_AT AS DISCHARGE_AT
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN tmp.tmp_inp_qctag_onc_04_homepage h
ON m.ENCOUNTER_ID = h.ENCOUNTER_ID
AND h.RN = 1
INNER JOIN ods_win60.mahp_tumour t
ON t.hospital_soid = h.SOURCE_HOSPITAL_SOID
AND t.mahp_id = h.MAHP_DMTS_ID
INNER JOIN tmp.tmp_inp_qctag_onc_01_base b
ON b.ENCOUNTER_ID = m.ENCOUNTER_ID
WHERE
t.is_del = 0;
CREATE INDEX idx_tmp_inp_qctag_onc_05_key
ON tmp.tmp_inp_qctag_onc_05_staging (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第06b步：同条 T/N/M 分别核对内容字典（957282/957288/957293），并判定同条完整可用
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_05b_staging_check
(
ENCOUNTER_ID varchar(64),
MAHP_DMTS_ID numeric,
TNM_T_CODE varchar(64),
TNM_T_NO varchar(64),
TNM_N_CODE varchar(64),
TNM_N_NO varchar(64),
TNM_M_CODE varchar(64),
TNM_M_NO varchar(64),
INFERRED_ASSESSMENT_AT timestamp,
COMPLETE_RECORD_FLAG numeric
);
INSERT INTO tmp.tmp_inp_qctag_onc_05b_staging_check
(
ENCOUNTER_ID,
MAHP_DMTS_ID,
TNM_T_CODE,
TNM_T_NO,
TNM_N_CODE,
TNM_N_NO,
TNM_M_CODE,
TNM_M_NO,
INFERRED_ASSESSMENT_AT,
COMPLETE_RECORD_FLAG
)
SELECT
s.ENCOUNTER_ID AS ENCOUNTER_ID,
s.MAHP_DMTS_ID AS MAHP_DMTS_ID,
s.TNM_T_CODE AS TNM_T_CODE,
s.TNM_T_NO AS TNM_T_NO,
s.TNM_N_CODE AS TNM_N_CODE,
s.TNM_N_NO AS TNM_N_NO,
s.TNM_M_CODE AS TNM_M_CODE,
s.TNM_M_NO AS TNM_M_NO,
s.INFERRED_ASSESSMENT_AT AS INFERRED_ASSESSMENT_AT,
CASE
WHEN tv.VALUE_ID IS NOT NULL
AND nv.VALUE_ID IS NOT NULL
AND mv.VALUE_ID IS NOT NULL
AND (s.TNM_T_NO IS NULL 
OR s.TNM_T_NO = tv.VALUE_NO)
AND (s.TNM_N_NO IS NULL 
OR s.TNM_N_NO = nv.VALUE_NO)
AND (s.TNM_M_NO IS NULL 
OR s.TNM_M_NO = mv.VALUE_NO)
AND s.INFERRED_ASSESSMENT_AT IS NOT NULL
AND s.INFERRED_ASSESSMENT_AT <= s.DISCHARGE_AT 
THEN 1
ELSE 0
END AS COMPLETE_RECORD_FLAG
FROM tmp.tmp_inp_qctag_onc_05_staging s
LEFT JOIN tmp.tmp_inp_qctag_onc_00_tnm_dict tv
ON tv.CODE_SYSTEM_ID = '957282'
AND tv.MATCH_TYPE = s.TNM_T_MATCH_TYPE
AND tv.MATCH_KEY = s.TNM_T_MATCH_KEY
LEFT JOIN tmp.tmp_inp_qctag_onc_00_tnm_dict nv
ON nv.CODE_SYSTEM_ID = '957288'
AND nv.MATCH_TYPE = s.TNM_N_MATCH_TYPE
AND nv.MATCH_KEY = s.TNM_N_MATCH_KEY
LEFT JOIN tmp.tmp_inp_qctag_onc_00_tnm_dict mv
ON mv.CODE_SYSTEM_ID = '957293'
AND mv.MATCH_TYPE = s.TNM_M_MATCH_TYPE
AND mv.MATCH_KEY = s.TNM_M_MATCH_KEY;
CREATE INDEX idx_tmp_inp_qctag_onc_05b_key
ON tmp.tmp_inp_qctag_onc_05b_staging_check (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第07步：抗肿瘤医嘱项，按医院商品配置的抗肿瘤管理级别判定
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_06_order
(
ENCOUNTER_ID varchar(64),
CLI_ORDER_ID numeric,
CLI_ORDER_ITEM_ID numeric
);
INSERT INTO tmp.tmp_inp_qctag_onc_06_order
(
ENCOUNTER_ID,
CLI_ORDER_ID,
CLI_ORDER_ITEM_ID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
o.cli_order_id AS CLI_ORDER_ID,
o.cli_order_item_id AS CLI_ORDER_ITEM_ID
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN ods_win60.inp_cli_order_item o
ON m.ENCOUNTER_ID_NUM = o.encounter_id
AND m.SOURCE_HOSPITAL_SOID = o.hospital_soid
INNER JOIN ods_win60.medicine md
ON md.hospital_soid = o.hospital_soid
AND md.medicine_id = o.goods_id
AND md.cs_id = o.cs_id
AND md.is_del = 0
INNER JOIN ods_win60.medicine_hospital_settings hs
ON hs.hospital_soid = o.hospital_soid
AND hs.medicine_id = md.medicine_id
WHERE
o.is_del = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND hs.is_del = 0
AND hs.antitumor_hosp_mgt_level_code IN (
399553621,
399553622,
399575182
);
CREATE INDEX idx_tmp_inp_qctag_onc_06_key
ON tmp.tmp_inp_qctag_onc_06_order (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第08步：抗肿瘤治疗最早规则通过执行时间
--         医嘱项经同院执行单项目映射执行单，执行单ID对应 NIS 执行记录医嘱ID
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_07_exec
(
ENCOUNTER_ID varchar(64),
FIRST_EXECUTION_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_onc_07_exec
(
ENCOUNTER_ID,
FIRST_EXECUTION_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(CAST(x.nis_mobile_exe_at AS TIMESTAMP)) AS FIRST_EXECUTION_AT
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN tmp.tmp_inp_qctag_onc_06_order o
ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
INNER JOIN tmp.tmp_inp_qctag_onc_01_base b
ON b.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN ods_win60.exec_order_item i
ON i.hospital_soid = m.SOURCE_HOSPITAL_SOID
AND i.cli_order_item_id = o.CLI_ORDER_ITEM_ID
AND i.is_del = 0
INNER JOIN ods_win60.exec_order eo
ON eo.hospital_soid = m.SOURCE_HOSPITAL_SOID
AND eo.exec_order_id = i.exec_order_id
AND eo.encounter_id = m.ENCOUNTER_ID_NUM
AND eo.is_del = 0
INNER JOIN ods_win60.nis_mobile_exe x
ON x.hospital_soid = m.SOURCE_HOSPITAL_SOID
AND x.encounter_id = m.ENCOUNTER_ID_NUM
AND x.cli_order_id = eo.exec_order_id
WHERE
x.is_del = 0
AND COALESCE(x.lake_del_flag,
     0) = 0
AND x.nis_mobile_flow_code IN (
399563140,
399563141
)
AND x.nis_mobile_exe_status IN (
399563148,
399563149,
399563151
)
AND (x.exclu_stat_flag IS NULL 
OR x.exclu_stat_flag <> 98175)
AND CAST(x.nis_mobile_exe_at AS TIMESTAMP) >= b.SRC_ADMIT_AT
AND CAST(x.nis_mobile_exe_at AS TIMESTAMP) <= b.DISCHARGE_AT
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_onc_07_key
ON tmp.tmp_inp_qctag_onc_07_exec (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第09步：分期记录排序，完整可用且推定评估时间最早的同条记录排第一位
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_08_staging_rank
(
ENCOUNTER_ID varchar(64),
MAHP_DMTS_ID numeric,
TNM_T_CODE varchar(64),
TNM_T_NO varchar(64),
TNM_N_CODE varchar(64),
TNM_N_NO varchar(64),
TNM_M_CODE varchar(64),
TNM_M_NO varchar(64),
INFERRED_ASSESSMENT_AT timestamp,
COMPLETE_RECORD_FLAG numeric,
FIRST_EXECUTION_AT timestamp,
RN numeric
);
INSERT INTO tmp.tmp_inp_qctag_onc_08_staging_rank
(
ENCOUNTER_ID,
MAHP_DMTS_ID,
TNM_T_CODE,
TNM_T_NO,
TNM_N_CODE,
TNM_N_NO,
TNM_M_CODE,
TNM_M_NO,
INFERRED_ASSESSMENT_AT,
COMPLETE_RECORD_FLAG,
FIRST_EXECUTION_AT,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
s.MAHP_DMTS_ID AS MAHP_DMTS_ID,
s.TNM_T_CODE AS TNM_T_CODE,
s.TNM_T_NO AS TNM_T_NO,
s.TNM_N_CODE AS TNM_N_CODE,
s.TNM_N_NO AS TNM_N_NO,
s.TNM_M_CODE AS TNM_M_CODE,
s.TNM_M_NO AS TNM_M_NO,
s.INFERRED_ASSESSMENT_AT AS INFERRED_ASSESSMENT_AT,
s.COMPLETE_RECORD_FLAG AS COMPLETE_RECORD_FLAG,
x.FIRST_EXECUTION_AT AS FIRST_EXECUTION_AT,
ROW_NUMBER() OVER (
PARTITION BY m.ENCOUNTER_ID
ORDER BY
CASE 
WHEN s.COMPLETE_RECORD_FLAG = 1 
THEN 0 
ELSE 1 
END,
s.INFERRED_ASSESSMENT_AT ASC NULLS LAST,
s.MAHP_DMTS_ID DESC
) AS RN
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN tmp.tmp_inp_qctag_onc_05b_staging_check s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_onc_07_exec x
ON m.ENCOUNTER_ID = x.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_onc_08_key
ON tmp.tmp_inp_qctag_onc_08_staging_rank (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第10步：按住院归并治疗前 TNM 完成标志与可读临床分期值
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_09_tnm
(
ENCOUNTER_ID varchar(64),
CLIN_TNM_CODE varchar(64),
CLIN_TNM_NO varchar(64),
PRE_TNM_FIN_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_onc_09_tnm
(
ENCOUNTER_ID,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PRE_TNM_FIN_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
SUBSTRING(MAX(
CASE
WHEN r.RN = 1
AND r.COMPLETE_RECORD_FLAG = 1
THEN CONCAT_WS('',
     r.TNM_T_NO,
     r.TNM_N_NO,
     r.TNM_M_NO)
END),
     1,
     64) AS CLIN_TNM_CODE,
SUBSTRING(MAX(
CASE
WHEN r.RN = 1
AND r.COMPLETE_RECORD_FLAG = 1
THEN CONCAT_WS('',
     r.TNM_T_NO,
     r.TNM_N_NO,
     r.TNM_M_NO)
END),
     1,
     64) AS CLIN_TNM_NO,
CASE
WHEN MAX(
CASE
WHEN r.COMPLETE_RECORD_FLAG = 1
AND r.INFERRED_ASSESSMENT_AT IS NOT NULL
AND r.FIRST_EXECUTION_AT IS NOT NULL
AND r.INFERRED_ASSESSMENT_AT < r.FIRST_EXECUTION_AT 
THEN 1
ELSE 0
END) = 1 
THEN '98175'
ELSE '98176'
END AS PRE_TNM_FIN_FLAG
FROM tmp.tmp_inp_qctag_onc_main m
LEFT JOIN tmp.tmp_inp_qctag_onc_08_staging_rank r
ON m.ENCOUNTER_ID = r.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_onc_09_key
ON tmp.tmp_inp_qctag_onc_09_tnm (ENCOUNTER_ID);
-- ------------------------------------------------------------
-- 第11步：业务结果临时表，肿瘤专科事实统一落地（出院肿瘤患者一个就诊一行）
-- ------------------------------------------------------------
CREATE TABLE tmp.tmp_inp_qctag_onc_99_final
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
CLIN_TNM_CODE varchar(64),
CLIN_TNM_NO varchar(64),
PATH_TNM_CODE varchar(64),
PATH_TNM_NO varchar(64),
TUMOR_FLAG varchar(8),
PRE_TNM_FIN_FLAG varchar(8),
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
INSERT INTO tmp.tmp_inp_qctag_onc_99_final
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
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
TUMOR_FLAG,
PRE_TNM_FIN_FLAG,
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
COALESCE(n.CLIN_TNM_CODE,
     '0') AS CLIN_TNM_CODE,
COALESCE(n.CLIN_TNM_NO,
     '0') AS CLIN_TNM_NO,
'0' AS PATH_TNM_CODE,
'0' AS PATH_TNM_NO,
f.TUMOR_FLAG AS TUMOR_FLAG,
COALESCE(n.PRE_TNM_FIN_FLAG,
     '98176') AS PRE_TNM_FIN_FLAG,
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
FROM tmp.tmp_inp_qctag_onc_01_base b
INNER JOIN tmp.tmp_inp_qctag_onc_03_tumor f
ON b.ENCOUNTER_ID = f.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_onc_09_tnm n
ON b.ENCOUNTER_ID = n.ENCOUNTER_ID
WHERE
f.TUMOR_FLAG = '98175'
AND b.DISCHARGE_AT IS NOT NULL;
DELETE 
FROM public.INP_QCTAG_ONC t
USING tmp.tmp_inp_qctag_onc_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;
INSERT INTO public.INP_QCTAG_ONC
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
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
TUMOR_FLAG,
PRE_TNM_FIN_FLAG,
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
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码（治疗前或治疗时临床TNM分期）
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编号
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编号
f.TUMOR_FLAG AS TUMOR_FLAG,
     -- 肿瘤患者标志
f.PRE_TNM_FIN_FLAG AS PRE_TNM_FIN_FLAG,
     -- 治疗前完成临床TNM分期评估标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态（1启用 2停用）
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
     -- 源表时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_onc_99_final f;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_09_tnm;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_08_staging_rank;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_07_exec;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_06_order;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_05b_staging_check;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_05_staging;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_04_homepage;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_03_tumor;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_02_diag;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_00_tnm_dict;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_main;
```

## 子作业 4 (job501362310683027456 - INP_QCTAG_VTE_PREV_60)

目标表：PUBLIC.INP_QCTAG_VTE_PREV


```sql
-- ============================================================
-- INP_QCTAG_VTE_PREV 医疗服务质量安全 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_VTE_PREV
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_vte 等）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- 口径来源: 01 质量指标核查协作医疗服务与年度改进目标ODS_SQL补全.xlsx
--   年度改进目标!R12 VTE风险评估率（VTE风险评估完成标志）
--   年度改进目标!R13 接受VTE风险评估的出院患者人次（分子）
--   年度改进目标!R16 采取VTE恰当预防措施的出院患者人次（VTE预防措施记录标志）
--   年度改进目标!R17 同期VTE风险评估为高危和或中危出院患者人次（VTE中高危标志）
-- 事实粒度: 一行一条 VTE 风险评估记录，VTE_ASSESS_ID = ods_vte.scale_report.id
-- 风险量表: scale_type='01vte'，scale_code 限 lb01 lb02 lb08 lb11 lb12 lb21 lb27
-- 完成口径: status 取 2 已审核或 3 已完成，且 eval_date 落在本次入院到实际出院之间
-- 中高危口径: 在完成口径基础上 risk_level 取 3 中、4 高、5 极高
-- 预防口径: 同医院同住院存在有效 lb10 VTE预防策略及疗程，且当前条目已勾选并有措施描述
-- 已知缺口: ods_vte.scale_report_assess 未部署，预防措施按 scale_report_item.report_id 与
--   scale_report.id 的原生关联取数（VTE原抽取任务 SCALE_REPORT_ITEM join SCALE_REPORT on report_id），
--   评估级当前版本链（ASSESS.lsnid）无法过滤，已在覆盖报告登记
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_03_prevention;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_02_assess;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_main;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_00_map;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_00_key;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_00_item_changed;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_00_report_changed;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_vte_prev_00_enc_changed;
-- 第00步-A：从住院主表收集本期变更的住院键，同时物化 VTE 侧关联所需的文本键
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_00_enc_changed
(
ENCOUNTER_ID numeric,
SOURCE_HOSPITAL_SOID numeric,
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID_TEXT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_00_enc_changed
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID_TEXT
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CAST(ie.hospital_soid AS VARCHAR) AS HOSPITAL_SOID_TEXT
FROM ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_00_enc_changed_key ON tmp.tmp_inp_qctag_vte_prev_00_enc_changed(ENCOUNTER_ID_TEXT,
     HOSPITAL_SOID_TEXT);
-- 第00步-B：从VTE评估报告收集本期变更的报告键，并规范化住院文本键
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_00_report_changed
(
REPORT_ID numeric,
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID_TEXT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_00_report_changed
(
REPORT_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID_TEXT
)
SELECT DISTINCT
r.id AS REPORT_ID,
CASE 
WHEN r.jzlsh ~ '^[0-9]{1,
    18}$' 
THEN CAST(r.jzlsh AS NUMERIC) 
END AS ENCOUNTER_ID_NUM,
CASE 
WHEN r.yljgdm ~ '^[0-9]{1,
    18}$' 
THEN CAST(r.yljgdm AS NUMERIC) 
END AS SOURCE_HOSPITAL_SOID,
r.jzlsh AS ENCOUNTER_ID_TEXT,
r.yljgdm AS HOSPITAL_SOID_TEXT
FROM ods_vte.scale_report r
WHERE
r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_00_report_changed_key ON tmp.tmp_inp_qctag_vte_prev_00_report_changed(REPORT_ID);
-- 第00步-C：从预防措施明细收集本期变更记录对应的报告键，覆盖仅明细变化的场景
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_00_item_changed
(
REPORT_ID numeric
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_00_item_changed
(
REPORT_ID
)
SELECT DISTINCT
i.report_id AS REPORT_ID
FROM ods_vte.scale_report_item i
WHERE
i.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_00_item_changed_key ON tmp.tmp_inp_qctag_vte_prev_00_item_changed(REPORT_ID);
-- 第00步-D：汇总受影响评估键，三类变更分别登记后再统一去重
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_00_key
(
VTE_ASSESS_ID varchar(64),
REPORT_ID numeric,
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID_TEXT varchar(64)
);
-- 变更来源一：住院主表变更后，同医院同住院的 VTE 报告全部纳入受影响键
INSERT INTO tmp.tmp_inp_qctag_vte_prev_00_key
(
VTE_ASSESS_ID,
REPORT_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID_TEXT
)
SELECT DISTINCT
CAST(r.id AS VARCHAR) AS VTE_ASSESS_ID,
r.id AS REPORT_ID,
ce.ENCOUNTER_ID AS ENCOUNTER_ID_NUM,
ce.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
ce.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
ce.HOSPITAL_SOID_TEXT AS HOSPITAL_SOID_TEXT
FROM tmp.tmp_inp_qctag_vte_prev_00_enc_changed ce
INNER JOIN ods_vte.scale_report r
ON r.jzlsh = ce.ENCOUNTER_ID_TEXT
AND r.yljgdm = ce.HOSPITAL_SOID_TEXT
;
-- 变更来源二：VTE 评估报告自身变更
INSERT INTO tmp.tmp_inp_qctag_vte_prev_00_key
(
VTE_ASSESS_ID,
REPORT_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID_TEXT
)
SELECT DISTINCT
CAST(rc.REPORT_ID AS VARCHAR) AS VTE_ASSESS_ID,
rc.REPORT_ID AS REPORT_ID,
rc.ENCOUNTER_ID_NUM AS ENCOUNTER_ID_NUM,
rc.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
rc.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
rc.HOSPITAL_SOID_TEXT AS HOSPITAL_SOID_TEXT
FROM tmp.tmp_inp_qctag_vte_prev_00_report_changed rc
;
-- 变更来源三：预防措施明细单独变更，沿报告主键回连
INSERT INTO tmp.tmp_inp_qctag_vte_prev_00_key
(
VTE_ASSESS_ID,
REPORT_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID_TEXT
)
SELECT DISTINCT
CAST(ri.id AS VARCHAR) AS VTE_ASSESS_ID,
ri.id AS REPORT_ID,
CASE 
WHEN ri.jzlsh ~ '^[0-9]{1,
    18}$' 
THEN CAST(ri.jzlsh AS NUMERIC) 
END AS ENCOUNTER_ID_NUM,
CASE 
WHEN ri.yljgdm ~ '^[0-9]{1,
    18}$' 
THEN CAST(ri.yljgdm AS NUMERIC) 
END AS SOURCE_HOSPITAL_SOID,
ri.jzlsh AS ENCOUNTER_ID_TEXT,
ri.yljgdm AS HOSPITAL_SOID_TEXT
FROM tmp.tmp_inp_qctag_vte_prev_00_item_changed ic
INNER JOIN ods_vte.scale_report ri
ON ri.id = ic.REPORT_ID
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_00_key_key ON tmp.tmp_inp_qctag_vte_prev_00_key(REPORT_ID);
-- 第00步-E：回连住院主表核验就诊键、院区和机构，未核验的明细键不进入目标范围
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_00_map
(
VTE_ASSESS_ID varchar(64),
REPORT_ID numeric,
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID_TEXT varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_00_map
(
VTE_ASSESS_ID,
REPORT_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.VTE_ASSESS_ID AS VTE_ASSESS_ID,
k.REPORT_ID AS REPORT_ID,
k.ENCOUNTER_ID_NUM AS ENCOUNTER_ID_NUM,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.HOSPITAL_SOID_TEXT AS HOSPITAL_SOID_TEXT,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
hos.id AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_inp_qctag_vte_prev_00_key k
INNER JOIN ods_win60.inpatient_encounter ie
ON k.ENCOUNTER_ID_NUM = ie.encounter_id
AND k.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
-- 第00步-F：主临时表只承载经住院主表核验的目标键与机构范围，供最终 DELETE 与下游重建驱动
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_main
(
VTE_ASSESS_ID varchar(64),
REPORT_ID numeric,
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID_TEXT varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_main
(
VTE_ASSESS_ID,
REPORT_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
m.VTE_ASSESS_ID AS VTE_ASSESS_ID,
m.REPORT_ID AS REPORT_ID,
m.ENCOUNTER_ID_NUM AS ENCOUNTER_ID_NUM,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
m.HOSPITAL_SOID_TEXT AS HOSPITAL_SOID_TEXT,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID
FROM tmp.tmp_inp_qctag_vte_prev_00_map m
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_main_key ON tmp.tmp_inp_qctag_vte_prev_main(VTE_ASSESS_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
CREATE INDEX idx_tmp_inp_qctag_vte_prev_main_report ON tmp.tmp_inp_qctag_vte_prev_main(REPORT_ID);
-- 第01步：住院与患者基础字段，业务有效性在业务取数层过滤
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_01_base
(
VTE_ASSESS_ID varchar(64),
REPORT_ID numeric,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_01_base
(
VTE_ASSESS_ID,
REPORT_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ADMIT_AT,
DISCHARGE_AT,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT
m.VTE_ASSESS_ID AS VTE_ASSESS_ID,
m.REPORT_ID AS REPORT_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.first_admitted_to_ward_at AS ADMIT_AT,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
hos.code AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID
FROM tmp.tmp_inp_qctag_vte_prev_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
COALESCE(ie.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_01_base_key ON tmp.tmp_inp_qctag_vte_prev_01_base(VTE_ASSESS_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
-- 第02步：VTE风险评估明细，按 ODS_SQL 的完成口径与中高危口径生成两个标签
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_02_assess
(
VTE_ASSESS_ID varchar(64),
REPORT_ID numeric,
VTE_ASSESS_AT timestamp,
VTE_RISK_LVL_NO varchar(64),
VTE_RISK_LVL_NAME varchar(128),
ASSESS_DONE_FLAG varchar(8),
HIGH_RISK_FLAG varchar(8),
CURRENT_STATUS varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_02_assess
(
VTE_ASSESS_ID,
REPORT_ID,
VTE_ASSESS_AT,
VTE_RISK_LVL_NO,
VTE_RISK_LVL_NAME,
ASSESS_DONE_FLAG,
HIGH_RISK_FLAG,
CURRENT_STATUS,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SOURCE_TABLE_CREATED_AT
)
SELECT
m.VTE_ASSESS_ID AS VTE_ASSESS_ID,
m.REPORT_ID AS REPORT_ID,
r.eval_date AS VTE_ASSESS_AT,
CAST(r.risk_level AS VARCHAR) AS VTE_RISK_LVL_NO,
r.risk_name AS VTE_RISK_LVL_NAME,
CASE
WHEN COALESCE(r.is_deleted,
     FALSE) = FALSE
AND r.status IN (2,
     3)
AND r.eval_date >= COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at)
AND r.eval_date <= ie.discharged_from_hospital_at
THEN '98175'
ELSE '98176'
END AS ASSESS_DONE_FLAG,
CASE
WHEN COALESCE(r.is_deleted,
     FALSE) = FALSE
AND r.status IN (2,
     3)
AND r.eval_date >= COALESCE(ie.admitted_at,
     ie.first_admitted_to_ward_at)
AND r.eval_date <= ie.discharged_from_hospital_at
AND r.risk_level IN (3,
     4,
     5)
THEN '98175'
ELSE '98176'
END AS HIGH_RISK_FLAG,
CAST(r.status AS VARCHAR) AS CURRENT_STATUS,
CASE 
WHEN r.is_deleted 
THEN 1 
ELSE 0 
END AS IS_DEL,
r.create_time AS CREATED_AT,
COALESCE(r.modify_time,
     r.lake_modified_at) AS MODIFIED_AT,
CAST(r.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_vte_prev_main m
INNER JOIN ods_vte.scale_report r
ON m.REPORT_ID = r.id
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
COALESCE(r.lake_del_flag,
     0) = 0
AND r.scale_type = '01vte'
AND r.scale_code IN (
'lb01',
'lb02',
'lb08',
'lb11',
'lb12',
'lb21',
'lb27'
)
AND COALESCE(ie.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_02_assess_key ON tmp.tmp_inp_qctag_vte_prev_02_assess(VTE_ASSESS_ID,
     REPORT_ID);
-- 第03步：同医院同住院的有效 lb10 预防策略及疗程，已勾选且有措施描述时登记预防标志
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_03_prevention
(
VTE_ASSESS_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
PREV_ENT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_vte_prev_03_prevention
(
VTE_ASSESS_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
PREV_ENT_FLAG
)
SELECT DISTINCT
m.VTE_ASSESS_ID AS VTE_ASSESS_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
'98175' AS PREV_ENT_FLAG
FROM tmp.tmp_inp_qctag_vte_prev_main m
INNER JOIN ods_vte.scale_report p
ON p.jzlsh = m.ENCOUNTER_ID_TEXT
AND p.yljgdm = m.HOSPITAL_SOID_TEXT
INNER JOIN ods_vte.scale_report_item i
ON i.report_id = p.id
WHERE
COALESCE(p.lake_del_flag,
     0) = 0
AND COALESCE(p.is_deleted,
     FALSE) = FALSE
AND p.scale_type = '03yflb'
AND p.scale_code = 'lb10'
AND COALESCE(i.lake_del_flag,
     0) = 0
AND i.is_deleted = FALSE
AND i.selected IS TRUE
AND i.item_code IN (
'0101',
'0102',
'0103',
'0104',
'0105',
'tm000341',
'tm000353',
'0201',
'0202',
'0203',
'0301',
'0302',
'0303',
'0304',
'0305',
'0306',
'0307',
'0308',
'0309',
'0310',
'0311',
'0312'
)
AND COALESCE(NULLIF(BTRIM(i.entry_name),
     ''),
     NULLIF(BTRIM(i.item_name),
     '')) IS NOT NULL
;
CREATE INDEX idx_tmp_inp_qctag_vte_prev_03_prevention_key ON tmp.tmp_inp_qctag_vte_prev_03_prevention(VTE_ASSESS_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
-- 第99步：按目标表粒度组装全部目标字段
CREATE TABLE tmp.tmp_inp_qctag_vte_prev_99_final
(
VTE_ASSESS_ID varchar(64),
VTE_ASSESS_AT timestamp,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
VTE_RISK_LVL_NO varchar(64),
VTE_RISK_LVL_NAME varchar(128),
ASSESS_DONE_FLAG varchar(8),
HIGH_RISK_FLAG varchar(8),
PREV_ENT_FLAG varchar(8),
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
INSERT INTO tmp.tmp_inp_qctag_vte_prev_99_final
(
VTE_ASSESS_ID,
VTE_ASSESS_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ADMIT_AT,
DISCHARGE_AT,
VTE_RISK_LVL_NO,
VTE_RISK_LVL_NAME,
ASSESS_DONE_FLAG,
HIGH_RISK_FLAG,
PREV_ENT_FLAG,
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
a.VTE_ASSESS_ID AS VTE_ASSESS_ID,
a.VTE_ASSESS_AT AS VTE_ASSESS_AT,
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.ADMIT_AT AS ADMIT_AT,
b.DISCHARGE_AT AS DISCHARGE_AT,
a.VTE_RISK_LVL_NO AS VTE_RISK_LVL_NO,
a.VTE_RISK_LVL_NAME AS VTE_RISK_LVL_NAME,
a.ASSESS_DONE_FLAG AS ASSESS_DONE_FLAG,
a.HIGH_RISK_FLAG AS HIGH_RISK_FLAG,
COALESCE(p.PREV_ENT_FLAG,
     '98176') AS PREV_ENT_FLAG,
a.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
a.IS_DEL AS IS_DEL,
a.CREATED_AT AS CREATED_AT,
a.MODIFIED_AT AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
Clock_Timestamp() AS LOCAL_CREATED_AT,
Clock_Timestamp() AS LOCAL_MODIFIED_AT,
a.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_vte_prev_02_assess a
INNER JOIN tmp.tmp_inp_qctag_vte_prev_01_base b
ON a.VTE_ASSESS_ID = b.VTE_ASSESS_ID
AND a.REPORT_ID = b.REPORT_ID
LEFT JOIN tmp.tmp_inp_qctag_vte_prev_03_prevention p
ON b.VTE_ASSESS_ID = p.VTE_ASSESS_ID
AND b.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
AND b.SYS_SOID = p.SYS_SOID
;
DELETE 
FROM public.INP_QCTAG_VTE_PREV t
USING tmp.tmp_inp_qctag_vte_prev_main m
WHERE
t.VTE_ASSESS_ID = m.VTE_ASSESS_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.INP_QCTAG_VTE_PREV
(
VTE_ASSESS_ID,
VTE_ASSESS_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ADMIT_AT,
DISCHARGE_AT,
VTE_RISK_LVL_NO,
VTE_RISK_LVL_NAME,
ASSESS_DONE_FLAG,
HIGH_RISK_FLAG,
PREV_ENT_FLAG,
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
f.VTE_ASSESS_ID AS VTE_ASSESS_ID,
     -- VTE评估记录标识
f.VTE_ASSESS_AT AS VTE_ASSESS_AT,
     -- VTE评估时间
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.VTE_RISK_LVL_NO AS VTE_RISK_LVL_NO,
     -- VTE风险等级编号
f.VTE_RISK_LVL_NAME AS VTE_RISK_LVL_NAME,
     -- VTE风险等级名称
f.ASSESS_DONE_FLAG AS ASSESS_DONE_FLAG,
     -- VTE风险评估完成标志
f.HIGH_RISK_FLAG AS HIGH_RISK_FLAG,
     -- VTE中高危标志
f.PREV_ENT_FLAG AS PREV_ENT_FLAG,
     -- VTE恰当预防标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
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
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_vte_prev_99_final f
;
```

