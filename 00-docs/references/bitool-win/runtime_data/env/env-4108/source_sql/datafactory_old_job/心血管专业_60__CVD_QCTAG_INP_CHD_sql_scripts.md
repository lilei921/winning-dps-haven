# 作业: 心血管专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500801508213254150 - CVD_QCTAG_INP_CHD_60)

目标表：PUBLIC.CVD_QCTAG_INP_CHD


```sql
-- ============================================================
-- CVD_QCTAG_INP_CHD 心血管专业 HDW 抽取脚本
-- 目标表: public.CVD_QCTAG_INP_CHD
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60；本脚本使用 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 依据: E:\2026\2026日常工作\df下载\output\心血管专业\01 质量指标核查协作_心血管ODS_SQL补全.xlsx
--       sheet 心血管专业 [ODS_SQL] 列：第 244、245、247、248、250、251、253、254、256、257、259、260、262、263、265、266 行
--       共 16 个单元格（10 个标签），重复 CHD_FLAG 单元格分别登记，只取数一次
-- 目标契约: HOSPITAL_HDW_GA2604 public.CVD_QCTAG_INP_CHD（54 列，主键 ENCOUNTER_ID+SYS_SOID+HOSP_SCOPE_SOID）
-- 缺口: VASC_COMP_CHD_FLAG、DEATH_AT 无工作簿 SQL 且无现场可验证来源，不进入 INSERT，目标列保持 NULL
-- ============================================================
BEGIN;
-- ------------------------------------------------------------
-- 00 受影响就诊键：先按实际源表收集变更键（每段不超过 4 张表）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_00_key;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_00_key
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
WHERE emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_cvd_qctag_inp_chd_00_key ON tmp.tmp_cvd_qctag_inp_chd_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- main 主临时表：只保存目标就诊键与系统标识
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_main;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_main
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID,
k.SOURCE_HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_00_key k
;
CREATE INDEX idx_cvd_qctag_inp_chd_main ON tmp.tmp_cvd_qctag_inp_chd_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 01 机构与院区映射：院区取 hos.id，机构取 org.id（缺机构回落 1）
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_01_org;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_01_org
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_01_org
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
FROM tmp.tmp_cvd_qctag_inp_chd_main m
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
CREATE INDEX idx_cvd_qctag_inp_chd_01_org ON tmp.tmp_cvd_qctag_inp_chd_01_org(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 02 就诊基础字段：患者、性别、科室、入出院时间、就诊类型与审计字段
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_02_enc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_02_enc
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
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_02_enc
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
LOCAL_TABLE_CREATED_AT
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
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_01_org og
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
CREATE INDEX idx_cvd_qctag_inp_chd_02_enc ON tmp.tmp_cvd_qctag_inp_chd_02_enc(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 03 病案首页记录：同就诊的病案行及其出院类型与审计时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_03_mahp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_03_mahp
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
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_03_mahp
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DISCHARGED_DATE,
MAHP_STATUS,
DISCHARGE_TYPE_CODE,
SOURCE_TABLE_CREATED_AT,
RN
)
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
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN ods_win60.mahp_dmts_main mahp
ON m.ENCOUNTER_ID = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
WHERE mahp.is_del = 0
;
CREATE INDEX idx_cvd_qctag_inp_chd_03_mahp ON tmp.tmp_cvd_qctag_inp_chd_03_mahp(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_chd_03_mahp_id ON tmp.tmp_cvd_qctag_inp_chd_03_mahp(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 04 先心病介入手术：工作簿手术编码 35.5% / 35.4200x003% / 36.9900x012%
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_04_chd_op;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_04_chd_op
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
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_04_chd_op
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
RN
)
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
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = mh.MAHP_DMTS_ID
WHERE op.is_del = 0
AND (   CAST(op.operation_no AS VARCHAR) LIKE '35.5%'
OR CAST(op.operation_no AS VARCHAR) LIKE '35.4200x003%'
OR CAST(op.operation_no AS VARCHAR) LIKE '36.9900x012%')
;
CREATE INDEX idx_cvd_qctag_inp_chd_04_chd_op ON tmp.tmp_cvd_qctag_inp_chd_04_chd_op(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_chd_04_chd_op_id ON tmp.tmp_cvd_qctag_inp_chd_04_chd_op(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 05 病案诊断明细：先心病、ASD/VSD、严重房室传导阻滞及介入并发症分类
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_05_dx;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_05_dx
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
ADMISSION_CONDITION_CODE NUMERIC(19,
    0),
IS_CHD_DX smallint,
IS_ASD_VSD_DX smallint,
IS_SEVERE_AVB_DX smallint,
IS_DEVI_DX smallint,
IS_HEMOLYSIS_DX smallint,
IS_CARDIAC_TAMP_DX smallint,
IS_PRIMARY_DX smallint,
PRIMARY_RANK BIGINT
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_05_dx
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DIAG_ID,
DIAG_NO,
DIAG_NAME,
DIAG_SEQ_NO,
ADMISSION_CONDITION_CODE,
IS_CHD_DX,
IS_ASD_VSD_DX,
IS_SEVERE_AVB_DX,
IS_DEVI_DX,
IS_HEMOLYSIS_DX,
IS_CARDIAC_TAMP_DX,
IS_PRIMARY_DX,
PRIMARY_RANK
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
dx.mahp_dmts_icd_diagnosis_id AS DIAG_ID,
CAST(dx.diagnosis_no AS VARCHAR) AS DIAG_NO,
dx.diagnosis_name AS DIAG_NAME,
dx.seq_no AS DIAG_SEQ_NO,
dx.admission_condition_code AS ADMISSION_CONDITION_CODE,
CAST(
CASE 
WHEN    CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.0%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.1%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.2%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q22.1%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q25.0%'
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_CHD_DX,
CAST(
CASE 
WHEN    CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.0%'
OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'Q21.1%'
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_ASD_VSD_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_name AS VARCHAR) LIKE '%传导阻滞%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%房室传导%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_SEVERE_AVB_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_name AS VARCHAR) LIKE '%封堵器%移位%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%封堵器%脱落%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_DEVI_DX,
CAST(
CASE 
WHEN CAST(dx.diagnosis_name AS VARCHAR) LIKE '%溶血%'
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_HEMOLYSIS_DX,
CAST(
CASE 
WHEN (   CAST(dx.diagnosis_name AS VARCHAR) LIKE '%心脏%压塞%'
OR CAST(dx.diagnosis_name AS VARCHAR) LIKE '%心脏%填塞%')
AND dx.admission_condition_code = 64642
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_CARDIAC_TAMP_DX,
CAST(
CASE 
WHEN dx.diag_primary_flag_code = 98451 
OR dx.seq_no = 1
THEN 1 
ELSE 0 
END AS SMALLINT) AS IS_PRIMARY_DX,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID
ORDER BY 
CASE 
WHEN dx.diag_primary_flag_code = 98451 
THEN 0 
ELSE 1 
END,
dx.seq_no NULLS LAST,
     dx.mahp_dmts_icd_diagnosis_id) AS PRIMARY_RANK
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dx
ON dx.mahp_dmts_id = mh.MAHP_DMTS_ID
WHERE dx.is_del = 0
;
CREATE INDEX idx_cvd_qctag_inp_chd_05_dx ON tmp.tmp_cvd_qctag_inp_chd_05_dx(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
CREATE INDEX idx_cvd_qctag_inp_chd_05_dx_id ON tmp.tmp_cvd_qctag_inp_chd_05_dx(MAHP_DMTS_ID);
-- ------------------------------------------------------------
-- 06 住院医嘱输血明细：医嘱内容含输血且医嘱未作废，保留医嘱开立时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_06_order;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_06_order
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
CLI_ORDER_ID NUMERIC(19,
    0),
ORDER_START_AT timestamp,
ORDER_ITEM_CONTENT varchar(512)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_06_order
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
CLI_ORDER_ID,
ORDER_START_AT,
ORDER_ITEM_CONTENT
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
cli.cli_order_id AS CLI_ORDER_ID,
cli.start_at AS ORDER_START_AT,
item.order_item_content AS ORDER_ITEM_CONTENT
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN ods_win60.inp_cli_order_item item
ON item.encounter_id = m.ENCOUNTER_ID
AND item.hospital_soid = m.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = item.cli_order_id
AND cli.hospital_soid = item.hospital_soid
WHERE item.is_del = 0
AND cli.is_del = 0
AND cli.cli_order_status != 98440
AND item.order_item_content ILIKE '%输血%'
;
CREATE INDEX idx_cvd_qctag_inp_chd_06_order ON tmp.tmp_cvd_qctag_inp_chd_06_order(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 07 先心病介入病案口径：2026 年出院、病案室已提交、命中介入手术与先心病诊断
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort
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
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
MAHP_DMTS_ID,
DISCHARGE_TYPE_CODE
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID,
mh.MAHP_DMTS_ID,
mh.DISCHARGE_TYPE_CODE
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_04_chd_op op
ON op.MAHP_DMTS_ID = mh.MAHP_DMTS_ID
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_05_dx dx
ON dx.MAHP_DMTS_ID = mh.MAHP_DMTS_ID
WHERE mh.MAHP_STATUS = 958566
AND mh.DISCHARGED_DATE >= DATE '2026-01-01'
AND mh.DISCHARGED_DATE < DATE '2027-01-01'
AND dx.IS_CHD_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_07_mahp_cohort ON tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 08 先心病介入治疗队列：CHD_FLAG 的成员集合
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_08_cohort;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_08_cohort
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_08_cohort
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort c
;
CREATE INDEX idx_cvd_qctag_inp_chd_08_cohort ON tmp.tmp_cvd_qctag_inp_chd_08_cohort(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 09 治疗成功：离院方式为医嘱离院或医嘱转院
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_09_chd_success;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_09_chd_success
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_09_chd_success
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort c
WHERE c.DISCHARGE_TYPE_CODE IN (136920,
     136921)
;
CREATE INDEX idx_cvd_qctag_inp_chd_09_chd_success ON tmp.tmp_cvd_qctag_inp_chd_09_chd_success(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 10 住院死亡：离院方式为死亡
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_10_disch_death;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_10_disch_death
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_10_disch_death
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
c.ENCOUNTER_ID_NATIVE,
c.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort c
WHERE c.DISCHARGE_TYPE_CODE = 136924
;
CREATE INDEX idx_cvd_qctag_inp_chd_10_disch_death ON tmp.tmp_cvd_qctag_inp_chd_10_disch_death(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 11 ASD/VSD 介入：诊断编码 Q21.0 或 Q21.1
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_ASD_VSD_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_11_asd_vsd ON tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 12 严重房室传导阻滞：诊断名称命中且入院病情为无
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_12_avb;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_12_avb
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_12_avb
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_SEVERE_AVB_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_12_avb ON tmp.tmp_cvd_qctag_inp_chd_12_avb(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 13 封堵器移位或脱落
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_13_devi;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_13_devi
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_13_devi
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_DEVI_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_13_devi ON tmp.tmp_cvd_qctag_inp_chd_13_devi(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 14 溶血
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_14_hemolysis;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_14_hemolysis
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_14_hemolysis
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_HEMOLYSIS_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_14_hemolysis ON tmp.tmp_cvd_qctag_inp_chd_14_hemolysis(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 15 心脏压塞或填塞
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_CARDIAC_TAMP_DX = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_15_cardiac_tamp ON tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 16 术后输血：输血医嘱开立时间晚于先心病介入手术结束时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_16_transfusion;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_16_transfusion
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_16_transfusion
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
op.ENCOUNTER_ID_NATIVE,
op.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_04_chd_op op
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_06_order od
ON od.ENCOUNTER_ID_NATIVE = op.ENCOUNTER_ID_NATIVE
AND od.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
WHERE od.ORDER_START_AT > op.OP_END_AT
;
CREATE INDEX idx_cvd_qctag_inp_chd_16_transfusion ON tmp.tmp_cvd_qctag_inp_chd_16_transfusion(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 17 非计划二次手术：同一病案同一手术编码存在更晚的手术开始时间
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID_NATIVE,
m.SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_main m
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON m.ENCOUNTER_ID = mh.ENCOUNTER_ID_NATIVE
AND m.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
INNER JOIN ods_win60.mahp_dmts_icd_operation t1
ON t1.mahp_dmts_id = mh.MAHP_DMTS_ID
INNER JOIN ods_win60.mahp_dmts_icd_operation t2
ON t2.mahp_dmts_id = t1.mahp_dmts_id
AND t2.operation_no = t1.operation_no
AND t2.operation_start_at > t1.operation_start_at
;
CREATE INDEX idx_cvd_qctag_inp_chd_17_unplan_surg ON tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 18 主要诊断：病案主要诊断，按主要诊断标志优先、诊断序号兜底
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_18_diag_primary;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_18_diag_primary
(
ENCOUNTER_ID_NATIVE NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(256)
);
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_18_diag_primary
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT
dx.ENCOUNTER_ID_NATIVE,
dx.SOURCE_HOSPITAL_SOID,
dx.DIAG_NO AS PRIMARY_DIAG_NO,
dx.DIAG_NAME AS PRIMARY_DIAG_NAME
FROM tmp.tmp_cvd_qctag_inp_chd_05_dx dx
WHERE dx.IS_PRIMARY_DX = 1
AND dx.PRIMARY_RANK = 1
;
CREATE INDEX idx_cvd_qctag_inp_chd_18_diag_primary ON tmp.tmp_cvd_qctag_inp_chd_18_diag_primary(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 19 主治医师：住院参与人主治类型 1000096 关联人员主档
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_19_doc;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_19_doc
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
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_19_doc
(
ENCOUNTER_ID_NATIVE,
SOURCE_HOSPITAL_SOID,
ATTENDING_DOCTOR_ID,
ATTENDING_DOCTOR_NO,
ATTENDING_DOCTOR_NAME,
RN
)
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
FROM tmp.tmp_cvd_qctag_inp_chd_main m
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
CREATE INDEX idx_cvd_qctag_inp_chd_19_doc ON tmp.tmp_cvd_qctag_inp_chd_19_doc(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 99 最终结果：队列驱动，组合基础字段、手术字段与各标签
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_99_final;
CREATE TABLE tmp.tmp_cvd_qctag_inp_chd_99_final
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
UNPLAN_SURG_FLAG varchar(8),
CHD_FLAG varchar(8),
CHD_SUCCESS_FLAG varchar(8),
ASD_VSD_INTERV_FLAG varchar(8),
PERI_BLD_FLAG varchar(8),
CARDIAC_TAMP_FLAG varchar(8),
AVB_FLAG varchar(8),
DEVI_FLAG varchar(8),
HEMOLYSIS_FLAG varchar(8),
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
INSERT INTO tmp.tmp_cvd_qctag_inp_chd_99_final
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
UNPLAN_SURG_FLAG,
CHD_FLAG,
CHD_SUCCESS_FLAG,
ASD_VSD_INTERV_FLAG,
PERI_BLD_FLAG,
CARDIAC_TAMP_FLAG,
AVB_FLAG,
DEVI_FLAG,
HEMOLYSIS_FLAG,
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
SOURCE_HOSPITAL_SOID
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
CAST(op.OP_START_AT AS timestamp) AS SURGERY_AT,
b.ADMIT_AT AS ADMIT_AT,
b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
doc.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
doc.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
doc.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
CAST(dp.PRIMARY_DIAG_NO AS varchar(64)) AS PRIMARY_DIAG_NO,
CAST(dp.PRIMARY_DIAG_NAME AS varchar(128)) AS PRIMARY_DIAG_NAME,
CAST(op.OP_ID AS varchar(64)) AS SURGERY_ID,
CAST(op.OP_NO AS varchar(64)) AS SURGERY_NO,
CAST(op.OP_NAME AS varchar(128)) AS SURGERY_NAME,
CAST(
CASE 
WHEN up.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS UNPLAN_SURG_FLAG,
CAST(
CASE 
WHEN c.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CHD_FLAG,
CAST(
CASE 
WHEN sc.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CHD_SUCCESS_FLAG,
CAST(
CASE 
WHEN av.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS ASD_VSD_INTERV_FLAG,
CAST(
CASE 
WHEN pb.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS PERI_BLD_FLAG,
CAST(
CASE 
WHEN ct.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS CARDIAC_TAMP_FLAG,
CAST(
CASE 
WHEN ab.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS AVB_FLAG,
CAST(
CASE 
WHEN dv.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DEVI_FLAG,
CAST(
CASE 
WHEN hm.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS HEMOLYSIS_FLAG,
CAST(
CASE 
WHEN dd.ENCOUNTER_ID_NATIVE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR) AS DISCH_DEATH_FLAG,
'1' AS CURRENT_STATUS,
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
CAST(mh.SOURCE_TABLE_CREATED_AT AS varchar(64)) AS SOURCE_TABLE_CREATED_AT,
CAST(b.LOCAL_TABLE_CREATED_AT AS varchar(64)) AS LOCAL_TABLE_CREATED_AT,
b.ENCOUNTER_ID_NATIVE AS ENCOUNTER_ID_NATIVE,
b.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID
FROM tmp.tmp_cvd_qctag_inp_chd_02_enc b
INNER JOIN tmp.tmp_cvd_qctag_inp_chd_08_cohort c
ON b.ENCOUNTER_ID_NATIVE = c.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = c.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_03_mahp mh
ON b.ENCOUNTER_ID_NATIVE = mh.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = mh.SOURCE_HOSPITAL_SOID
AND mh.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_04_chd_op op
ON b.ENCOUNTER_ID_NATIVE = op.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = op.SOURCE_HOSPITAL_SOID
AND op.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_18_diag_primary dp
ON b.ENCOUNTER_ID_NATIVE = dp.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dp.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_19_doc doc
ON b.ENCOUNTER_ID_NATIVE = doc.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = doc.SOURCE_HOSPITAL_SOID
AND doc.RN = 1
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_09_chd_success sc
ON b.ENCOUNTER_ID_NATIVE = sc.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = sc.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_10_disch_death dd
ON b.ENCOUNTER_ID_NATIVE = dd.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dd.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd av
ON b.ENCOUNTER_ID_NATIVE = av.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = av.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_12_avb ab
ON b.ENCOUNTER_ID_NATIVE = ab.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ab.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_13_devi dv
ON b.ENCOUNTER_ID_NATIVE = dv.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = dv.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_14_hemolysis hm
ON b.ENCOUNTER_ID_NATIVE = hm.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = hm.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp ct
ON b.ENCOUNTER_ID_NATIVE = ct.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = ct.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_16_transfusion pb
ON b.ENCOUNTER_ID_NATIVE = pb.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = pb.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg up
ON b.ENCOUNTER_ID_NATIVE = up.ENCOUNTER_ID_NATIVE
AND b.SOURCE_HOSPITAL_SOID = up.SOURCE_HOSPITAL_SOID
;
CREATE INDEX idx_cvd_qctag_inp_chd_99_final ON tmp.tmp_cvd_qctag_inp_chd_99_final(ENCOUNTER_ID_NATIVE,
     SOURCE_HOSPITAL_SOID);
-- ------------------------------------------------------------
-- 删除与插入：同一事务内先按主键清理本批历史行，再从结果临时表插入
-- ------------------------------------------------------------
DELETE 
FROM public.CVD_QCTAG_INP_CHD t
USING tmp.tmp_cvd_qctag_inp_chd_main m,
     tmp.tmp_cvd_qctag_inp_chd_01_org og
WHERE t.ENCOUNTER_ID = CAST(m.ENCOUNTER_ID AS VARCHAR)
AND t.SYS_SOID = m.SYS_SOID
AND m.ENCOUNTER_ID = og.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = og.SOURCE_HOSPITAL_SOID
AND t.HOSP_SCOPE_SOID = og.HOSP_SCOPE_SOID
;
INSERT INTO public.CVD_QCTAG_INP_CHD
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
UNPLAN_SURG_FLAG,
CHD_FLAG,
CHD_SUCCESS_FLAG,
ASD_VSD_INTERV_FLAG,
PERI_BLD_FLAG,
CARDIAC_TAMP_FLAG,
AVB_FLAG,
DEVI_FLAG,
HEMOLYSIS_FLAG,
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
f.UNPLAN_SURG_FLAG AS UNPLAN_SURG_FLAG,
     -- 非计划二次手术标志
f.CHD_FLAG AS CHD_FLAG,
     -- 先心病介入治疗标志
f.CHD_SUCCESS_FLAG AS CHD_SUCCESS_FLAG,
     -- 先心病介入治疗成功标志
f.ASD_VSD_INTERV_FLAG AS ASD_VSD_INTERV_FLAG,
     -- ASD/VSD 介入标志
f.PERI_BLD_FLAG AS PERI_BLD_FLAG,
     -- 术后输血标志
f.CARDIAC_TAMP_FLAG AS CARDIAC_TAMP_FLAG,
     -- 心脏压塞标志
f.AVB_FLAG AS AVB_FLAG,
     -- 严重房室传导阻滞标志
f.DEVI_FLAG AS DEVI_FLAG,
     -- 封堵器移位或脱落标志
f.HEMOLYSIS_FLAG AS HEMOLYSIS_FLAG,
     -- 溶血标志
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
FROM tmp.tmp_cvd_qctag_inp_chd_99_final f
WHERE f.IS_DEL = 0
;
COMMIT;
-- ============================================================
-- 临时表清理
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_00_key;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_main;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_01_org;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_02_enc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_03_mahp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_04_chd_op;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_05_dx;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_06_order;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_07_mahp_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_08_cohort;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_09_chd_success;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_10_disch_death;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_11_asd_vsd;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_12_avb;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_13_devi;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_14_hemolysis;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_15_cardiac_tamp;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_16_transfusion;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_17_unplan_surg;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_18_diag_primary;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_19_doc;
DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_chd_99_final;
```

