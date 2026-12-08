# 作业: 呼吸内科专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500794264750909443 - RESP_QCTAG_INP_ENC_60)

目标表：PUBLIC.RESP_QCTAG_INP_ENC


```sql
-- ============================================================
-- RESP_QCTAG_INP_ENC 呼吸内科专业 60 HDW 抽取脚本
-- 目标表: public.RESP_QCTAG_INP_ENC
-- 源库: ods_win60；public 检查检验报告及公共字典
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 01 质量指标核查协作11131000.xlsx / 呼吸内科 / J列SQL（用户确认）
-- public业务源使用local_table_created_at增量，报告头与明细同时覆盖。
-- 通用模板优先: 主诊断仅98451，医嘱仅order_item_content，病历仅inpatient_emr_content。
-- 注意: J40/J58保留prescribed_at < sampled_at，与治疗前送检定义相反，详见覆盖报告。
-- 注意: 本脚本为已确认J列SQL口径实现，文本/医嘱证据不等同临床执行验收。
-- 无年度硬编码，STAT_DATE按出院日期归期，由指标查询层限定统计期。
-- 由调度器在同一事务中运行整份脚本，失败应回滚。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_00_key;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_00_key
(
ENCOUNTER_ID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT varchar(64),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
BIRTH_DATE DATE,
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_00_key
(
ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
SOURCE_HOSPITAL_SOID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
BIRTH_DATE,
SYS_SOID
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
ie.birth_date as BIRTH_DATE,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
where ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
CREATE INDEX idx_resp60_00_key_key ON tmp.tmp_resp_qctag_inp_enc_00_key(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_main;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_main
(
ENCOUNTER_ID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT varchar(64),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
BIRTH_DATE DATE,
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
SOURCE_HOSPITAL_SOID,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
BIRTH_DATE,
SYS_SOID
)
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN ods_win60.inpatient_encounter ie
ON k.ENCOUNTER_ID = ie.encounter_id
AND k.SOURCE_HOSPITAL_SOID = ie.hospital_soid
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON k.ENCOUNTER_ID = dx.encounter_id
AND k.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN ods_win60.inp_cli_order_item oi
ON k.ENCOUNTER_ID = oi.encounter_id
AND k.SOURCE_HOSPITAL_SOID = oi.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN ods_win60.inpatient_emr_content ec
ON k.ENCOUNTER_ID = ec.encounter_id
AND k.SOURCE_HOSPITAL_SOID = ec.hospital_soid
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN ods_win60.inpatient_participant ip
ON k.ENCOUNTER_ID = ip.encounter_id
AND k.SOURCE_HOSPITAL_SOID = ip.hospital_soid
WHERE
ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN ods_win60.inp_cli_order_item oi
ON k.ENCOUNTER_ID = oi.encounter_id
AND k.SOURCE_HOSPITAL_SOID = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
AND oi.encounter_id = ord.encounter_id
AND oi.hospital_soid = ord.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN ods_win60.inpatient_participant ip
ON k.ENCOUNTER_ID = ip.encounter_id
AND k.SOURCE_HOSPITAL_SOID = ip.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
AND ip.hospital_soid = emp.hospital_soid
WHERE
ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN public.medtech_ris_report r
ON k.ENCOUNTER_ID_TEXT = r.encounter_id
AND k.HOSP_SCOPE_SOID = r.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN public.medtech_ris_report r
ON k.ENCOUNTER_ID_TEXT = r.encounter_id
AND k.HOSP_SCOPE_SOID = r.hospital_soid
INNER JOIN public.medtech_ris_report_result rr
ON r.medtech_rpt_id = rr.medtech_rpt_id
AND r.sys_soid = rr.sys_soid
AND r.hospital_soid = rr.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
OR rr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN public.medtech_lis_report r
ON k.ENCOUNTER_ID_TEXT = r.encounter_id
AND k.HOSP_SCOPE_SOID = r.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
k.ENCOUNTER_ID AS ENCOUNTER_ID,
k.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
k.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
k.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
k.HOSPITAL_SOID AS HOSPITAL_SOID,
k.birth_date as BIRTH_DATE,
k.SYS_SOID AS SYS_SOID
FROM tmp.tmp_resp_qctag_inp_enc_00_key k
INNER JOIN public.medtech_lis_report r
ON k.ENCOUNTER_ID_TEXT = r.encounter_id
AND k.HOSP_SCOPE_SOID = r.hospital_soid
INNER JOIN public.medtech_lis_report_result rr
ON r.medtech_rpt_id = rr.medtech_rpt_id
AND r.sys_soid = rr.sys_soid
AND r.hospital_soid = rr.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
OR rr.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME};
CREATE UNIQUE INDEX idx_resp60_main_key ON tmp.tmp_resp_qctag_inp_enc_main(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_01a_dx_rank;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_01a_dx_rank
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
MAIN_DX_CODE varchar(64),
MAIN_DX_NO varchar(64),
MAIN_DX_NAME varchar(256),
RN BIGINT
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_01a_dx_rank
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(dx.diagnosis_code AS VARCHAR) AS MAIN_DX_CODE,
dx.diagnosis_no AS MAIN_DX_NO,
dx.diagnosis_desc AS MAIN_DX_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID 
ORDER BY dx.seq_no NULLS LAST,
     dx.lake_modified_at DESC NULLS LAST,
     dx.patient_encounter_diagnosis_id DESC) AS RN
FROM tmp.tmp_resp_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
AND dx.diagnosis_pri_sec_code = 98451;
CREATE INDEX idx_resp60_01a_dx_rank_key ON tmp.tmp_resp_qctag_inp_enc_01a_dx_rank(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_01b_att_rank;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_01b_att_rank
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ATND_DOC_ID varchar(64),
ATND_DOC_NO varchar(64),
ATND_DOC_NAME varchar(128),
RN BIGINT
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_01b_att_rank
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ATND_DOC_ID,
ATND_DOC_NO,
ATND_DOC_NAME,
RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ip.employee_id AS VARCHAR) AS ATND_DOC_ID,
emp.employee_no AS ATND_DOC_NO,
emp.employee_name AS ATND_DOC_NAME,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID 
ORDER BY ip.participant_at DESC NULLS LAST,
     ip.inpat_participant_id DESC) AS RN
FROM tmp.tmp_resp_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_participant ip
ON m.ENCOUNTER_ID = ip.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ip.hospital_soid
INNER JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
AND ip.hospital_soid = emp.hospital_soid
WHERE COALESCE(ip.lake_del_flag,
     ip.is_del,
     0) = 0
AND COALESCE(emp.lake_del_flag,
     emp.is_del,
     0) = 0
AND ip.inpat_participant_type_code = 1000096;
CREATE INDEX idx_resp60_01b_att_rank_key ON tmp.tmp_resp_qctag_inp_enc_01b_att_rank(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_01_base;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_01_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
ADMITTED_AT TIMESTAMP,
DISCHARGED_AT TIMESTAMP,
STAT_DATE DATE,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ATND_DOC_ID varchar(64),
ATND_DOC_NO varchar(64),
ATND_DOC_NAME varchar(128),
MAIN_DX_CODE varchar(64),
MAIN_DX_NO varchar(64),
MAIN_DX_NAME varchar(256),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
SOURCE_TABLE_CREATED_AT varchar(64),
DISCHARGE_OUTCOME_CODE varchar(64)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_01_base
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMITTED_AT,
DISCHARGED_AT,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATND_DOC_ID,
ATND_DOC_NO,
ATND_DOC_NAME,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
SOURCE_TABLE_CREATED_AT,
DISCHARGE_OUTCOME_CODE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
et.value_no AS ENCOUNTER_TYPE_NO,
et.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
ie.first_admitted_to_ward_at AS ADMITTED_AT,
ie.discharged_from_hospital_at AS DISCHARGED_AT,
CAST(ie.discharged_from_hospital_at AS DATE) AS STAT_DATE,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
att.ATND_DOC_ID AS ATND_DOC_ID,
att.ATND_DOC_NO AS ATND_DOC_NO,
att.ATND_DOC_NAME AS ATND_DOC_NAME,
pd.MAIN_DX_CODE AS MAIN_DX_CODE,
pd.MAIN_DX_NO AS MAIN_DX_NO,
pd.MAIN_DX_NAME AS MAIN_DX_NAME,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(ie.lake_del_flag,
     ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
CAST(ie.discharge_outcome_code AS VARCHAR) AS DISCHARGE_OUTCOME_CODE
FROM tmp.tmp_resp_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_01a_dx_rank pd
ON m.ENCOUNTER_ID = pd.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = pd.SOURCE_HOSPITAL_SOID
AND pd.RN = 1
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_01b_att_rank att
ON m.ENCOUNTER_ID = att.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = att.SOURCE_HOSPITAL_SOID
AND att.RN = 1
LEFT JOIN public.value_set et
ON CAST(ie.encounter_type_code AS VARCHAR) = et.value_id;
CREATE INDEX idx_resp60_01_base_key ON tmp.tmp_resp_qctag_inp_enc_01_base(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_02_dx;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_02_dx
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PTE_FLAG varchar(8),
COPD_FLAG varchar(8),
AECOPD_FLAG varchar(8),
CAP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_02_dx
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PTE_FLAG,
COPD_FLAG,
AECOPD_FLAG,
CAP_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_no IN ('I26.900x010',
    'I26.900x011',
    'I26.900x012',
    'I26.900x013',
    'I26.900x014',
    'I26.900x015') 
OR CAST(dx.diagnosis_code AS VARCHAR) IN ('I26.900x010',
    'I26.900x011',
    'I26.900x012',
    'I26.900x013',
    'I26.900x014',
    'I26.900x015') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PTE_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (dx.diagnosis_no LIKE 'J44%' 
OR CAST(dx.diagnosis_code AS VARCHAR) LIKE 'J44%' 
OR dx.diagnosis_desc ~* '(慢性阻塞|慢阻肺|COPD)') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS COPD_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (dx.diagnosis_no LIKE 'J44%' 
OR CAST(dx.diagnosis_code AS VARCHAR) LIKE 'J44%' 
OR dx.diagnosis_desc ~* '(慢性阻塞|慢阻肺|COPD)') 
AND dx.diagnosis_desc ~* '(急性加重|AECOPD)'   
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS AECOPD_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (
substr(dx.diagnosis_no,
     1,
     3) IN ('J13',
    'J14',
    'J15',
    'J16',
    'J18')
OR substr(CAST(dx.diagnosis_code AS VARCHAR),
     1,
     3) IN ('J13',
    'J14',
    'J15',
    'J16',
    'J18')
) 
AND AGE(dx.diagnosis_date::date,
     m.birth_date::date) > INTERVAL '18 years'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS CAP_FLAG
FROM tmp.tmp_resp_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
AND dx.diagnosis_pri_sec_code = 98451
GROUP BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID;
CREATE INDEX idx_resp60_02_dx_key ON tmp.tmp_resp_qctag_inp_enc_02_dx(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_03_order;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_03_order
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ORDER_TEXT TEXT,
PRESCRIBED_AT TIMESTAMP
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_03_order
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ORDER_TEXT,
PRESCRIBED_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
oi.order_item_content AS ORDER_TEXT,
ord.prescribed_at AS PRESCRIBED_AT
FROM tmp.tmp_resp_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
AND m.SOURCE_HOSPITAL_SOID = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
AND oi.encounter_id = ord.encounter_id
AND oi.hospital_soid = ord.hospital_soid
WHERE COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(ord.lake_del_flag,
     ord.is_del,
     0) = 0;
CREATE INDEX idx_resp60_03_order_key ON tmp.tmp_resp_qctag_inp_enc_03_order(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_03b_order_flag;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_03b_order_flag
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
THROMBOLYSIS_FLAG varchar(8),
ANTI_COAG_FLAG varchar(8),
NEB_BRONCHDIL_FLAG varchar(8),
IMV_THERAPY_FLAG varchar(8),
MV_THERAPY_FLAG varchar(8)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_03b_order_flag
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
THROMBOLYSIS_FLAG,
ANTI_COAG_FLAG,
NEB_BRONCHDIL_FLAG,
IMV_THERAPY_FLAG,
MV_THERAPY_FLAG
)
SELECT
o.ENCOUNTER_ID AS ENCOUNTER_ID,
o.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_TEXT ~* '(阿替普酶|瑞替普酶|尿激酶|链激酶|替奈普酶)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS THROMBOLYSIS_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_TEXT ~* '(肝素|低分子肝素|华法林|利伐沙班|达比加群|依度沙班|艾多沙班|阿哌沙班|抗凝)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ANTI_COAG_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_TEXT ~* '(支气管扩张|沙丁胺醇|特布他林|异丙托溴铵|噻托溴铵|福莫特罗|沙美特罗)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS NEB_BRONCHDIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_TEXT ~* '(有创机械通气|气管插管机械通气|经气管切开机械通气|气管插管|气管切开)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS IMV_THERAPY_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.ORDER_TEXT ~* '(机械通气|无创通气|无创呼吸机|有创通气|呼吸机|气管插管|气管切开)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MV_THERAPY_FLAG
FROM tmp.tmp_resp_qctag_inp_enc_03_order o
GROUP BY o.ENCOUNTER_ID,
     o.SOURCE_HOSPITAL_SOID;
CREATE INDEX idx_resp60_03b_order_flag_key ON tmp.tmp_resp_qctag_inp_enc_03b_order_flag(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_04_ris;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_04_ris
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
DVT_EXAM_FLAG varchar(8),
PTE_DIAG_CHK_FLAG varchar(8),
ECHO_EXAM_FLAG varchar(8),
CHEST_IMG_EXAM_FLAG varchar(8),
ECG_EXAM_FLAG varchar(8)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_04_ris
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
DVT_EXAM_FLAG,
PTE_DIAG_CHK_FLAG,
ECHO_EXAM_FLAG,
CHEST_IMG_EXAM_FLAG,
ECG_EXAM_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     r.medtech_rpt_title,
     r.medtech_rpt_desc,
     r.medtech_rpt_type_name,
     rr.exam_item_name) ~* '(静脉超声|CT静脉造影|放射性核素静脉显像|磁共振静脉造影|静脉造影)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DVT_EXAM_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     r.medtech_rpt_title,
     r.medtech_rpt_desc,
     r.medtech_rpt_type_name,
     rr.exam_item_name) ~* '(CT肺动脉造影|肺动脉CTA|肺动脉造影|通气灌注|核素肺通气|磁共振肺动脉|MR肺动脉|CTPA)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PTE_DIAG_CHK_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     r.medtech_rpt_title,
     r.medtech_rpt_desc,
     r.medtech_rpt_type_name,
     rr.exam_item_name) ~* '(超声心动|心脏彩超|心脏超声|心脏多普勒|UCG)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ECHO_EXAM_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     r.medtech_rpt_title,
     r.medtech_rpt_desc,
     r.medtech_rpt_type_name,
     rr.exam_item_name) ~* '(胸部CT|胸部X线|胸片|胸部平片|肺部CT|肺CT|胸部影像|胸部DR|胸部正侧位|CT胸部|DR胸部|CT肺部)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CHEST_IMG_EXAM_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     r.medtech_rpt_title,
     r.medtech_rpt_desc,
     r.medtech_rpt_type_name,
     rr.exam_item_name) ~* '(心电图|十二导联心电|动态心电|Holter)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ECG_EXAM_FLAG
FROM tmp.tmp_resp_qctag_inp_enc_main m
INNER JOIN public.medtech_ris_report r
ON m.ENCOUNTER_ID_TEXT = r.encounter_id
AND m.HOSP_SCOPE_SOID = r.hospital_soid
INNER JOIN public.medtech_ris_report_result rr
ON r.medtech_rpt_id = rr.medtech_rpt_id
AND r.sys_soid = rr.sys_soid
AND r.hospital_soid = rr.hospital_soid
WHERE COALESCE(r.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
GROUP BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID;
CREATE INDEX idx_resp60_04_ris_key ON tmp.tmp_resp_qctag_inp_enc_04_ris(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_05_lis;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_05_lis
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
ABG_EXAM_FLAG varchar(8),
BNP_TROP_FLAG varchar(8),
PRE_SAMP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_05_lis
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
ABG_EXAM_FLAG,
BNP_TROP_FLAG,
PRE_SAMP_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     r.medtech_rpt_title,
     r.medtech_rpt_desc,
     r.medtech_rpt_type_name,
     rr.labtest_index_name) ~* '(动脉血气|血气分析|ABG)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ABG_EXAM_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     r.medtech_rpt_title,
     r.medtech_rpt_desc,
     r.medtech_rpt_type_name,
     rr.labtest_index_name) ~* '(BNP|NT-proBNP|NT proBNP|肌钙蛋白|TnI|TnT|Troponin)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BNP_TROP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN concat_ws(' ',
     mis.medtech_rpt_title,
     mis.medtech_rpt_desc,
     mis.medtech_rpt_type_name,
     misr.mis_test_method_name) ~* '(痰涂片|痰培养|肺泡灌洗|胸腔积液|鼻咽拭子|咽拭子|病毒检测|非典型病原体|血培养|病原学)' 
AND o.ORDER_TEXT ~* '(头孢|青霉素|美罗培南|亚胺培南|左氧氟沙星|莫西沙星|阿奇霉素|万古霉素|抗感染|抗菌|抗生素)' 
AND r.sampled_at <o.PRESCRIBED_AT  
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRE_SAMP_FLAG
FROM tmp.tmp_resp_qctag_inp_enc_main m
left 
JOIN public.medtech_lis_report r
ON m.ENCOUNTER_ID_TEXT = r.encounter_id
AND m.HOSP_SCOPE_SOID = r.hospital_soid
left 
JOIN public.medtech_lis_report_result rr
ON r.medtech_rpt_id = rr.medtech_rpt_id
AND r.sys_soid = rr.sys_soid
AND r.hospital_soid = rr.hospital_soid
left 
JOIN public.medtech_mis_report mis
ON m.ENCOUNTER_ID_TEXT = mis.encounter_id
AND m.HOSP_SCOPE_SOID = mis.hospital_soid
left 
JOIN public.medtech_mis_report_result misr
ON mis.medtech_rpt_id = misr.medtech_rpt_id
AND mis.sys_soid = misr.sys_soid
AND mis.hospital_soid = misr.hospital_soid
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_03_order o
ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
AND m.SOURCE_HOSPITAL_SOID = o.SOURCE_HOSPITAL_SOID
WHERE COALESCE(r.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
GROUP BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID;
CREATE INDEX idx_resp60_05_lis_key ON tmp.tmp_resp_qctag_inp_enc_05_lis(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_06_emr;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_06_emr
(
ENCOUNTER_ID NUMERIC(19,
    0),
SOURCE_HOSPITAL_SOID NUMERIC(19,
    0),
PTE_HIGH_RISK_FLAG varchar(8),
PTE_MAJOR_BLEED_FLAG varchar(8),
CAP_SEV_EVAL_FLAG varchar(8),
CAP_LOW_RISK_FLAG varchar(8)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_06_emr
(
ENCOUNTER_ID,
SOURCE_HOSPITAL_SOID,
PTE_HIGH_RISK_FLAG,
PTE_MAJOR_BLEED_FLAG,
CAP_SEV_EVAL_FLAG,
CAP_LOW_RISK_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(高危.*(PTE|肺栓塞|肺血栓栓塞)|休克|持续性低血压|收缩压.?<.?90)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PTE_HIGH_RISK_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(大出血|严重出血|major bleed|major bleeding)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PTE_MAJOR_BLEED_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(CURB-?65|\yCRB\y|\yPSI\y|CAP严重程度|肺炎严重程度|社区获得性肺炎.*评分)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CAP_SEV_EVAL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text ~* '(低危.*CAP|低危.*社区获得性肺炎|CURB-?65[^0-9]*(0|1)分|\yCRB\y[^0-9]*0分|\yPSI\y[^0-9]*([0-8]?[0-9]|90)分)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CAP_LOW_RISK_FLAG
FROM tmp.tmp_resp_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_emr_content ec
ON m.ENCOUNTER_ID = ec.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ec.hospital_soid
WHERE COALESCE(ec.lake_del_flag,
     ec.is_del,
     0) = 0
GROUP BY m.ENCOUNTER_ID,
     m.SOURCE_HOSPITAL_SOID;
CREATE INDEX idx_resp60_06_emr_key ON tmp.tmp_resp_qctag_inp_enc_06_emr(ENCOUNTER_ID,
     SOURCE_HOSPITAL_SOID);
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_99_final;
CREATE TABLE tmp.tmp_resp_qctag_inp_enc_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE DATE,
ADMITTED_AT TIMESTAMP,
DISCHARGED_AT TIMESTAMP,
STAT_DATE DATE,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ATND_DOC_ID varchar(64),
ATND_DOC_NO varchar(64),
ATND_DOC_NAME varchar(128),
MAIN_DX_CODE varchar(64),
MAIN_DX_NO varchar(64),
MAIN_DX_NAME varchar(256),
PTE_FLAG varchar(8),
COPD_FLAG varchar(8),
AECOPD_FLAG varchar(8),
CAP_FLAG varchar(8),
DVT_EXAM_FLAG varchar(8),
PTE_DIAG_CHK_FLAG varchar(8),
PTE_RISK_STRAT_FLAG varchar(8),
PTE_HIGH_RISK_FLAG varchar(8),
PTE_MAJOR_BLEED_FLAG varchar(8),
ABG_EXAM_FLAG varchar(8),
CHEST_IMG_EXAM_FLAG varchar(8),
ECG_EXAM_FLAG varchar(8),
ECHO_EXAM_FLAG varchar(8),
ANTI_INF_PRE_SAMP_FLAG varchar(8),
THROMBOLYSIS_FLAG varchar(8),
ANTI_COAG_FLAG varchar(8),
NEB_BRONCHDIL_FLAG varchar(8),
MV_THERAPY_FLAG varchar(8),
IMV_THERAPY_FLAG varchar(8),
CAP_SEV_EVAL_FLAG varchar(8),
CAP_LOW_RISK_FLAG varchar(8),
INP_DEATH_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_resp_qctag_inp_enc_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMITTED_AT,
DISCHARGED_AT,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATND_DOC_ID,
ATND_DOC_NO,
ATND_DOC_NAME,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
PTE_FLAG,
COPD_FLAG,
AECOPD_FLAG,
CAP_FLAG,
DVT_EXAM_FLAG,
PTE_DIAG_CHK_FLAG,
PTE_RISK_STRAT_FLAG,
PTE_HIGH_RISK_FLAG,
PTE_MAJOR_BLEED_FLAG,
ABG_EXAM_FLAG,
CHEST_IMG_EXAM_FLAG,
ECG_EXAM_FLAG,
ECHO_EXAM_FLAG,
ANTI_INF_PRE_SAMP_FLAG,
THROMBOLYSIS_FLAG,
ANTI_COAG_FLAG,
NEB_BRONCHDIL_FLAG,
MV_THERAPY_FLAG,
IMV_THERAPY_FLAG,
CAP_SEV_EVAL_FLAG,
CAP_LOW_RISK_FLAG,
INP_DEATH_FLAG,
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
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.ADMITTED_AT AS ADMITTED_AT,
b.DISCHARGED_AT AS DISCHARGED_AT,
b.STAT_DATE AS STAT_DATE,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.ATND_DOC_ID AS ATND_DOC_ID,
b.ATND_DOC_NO AS ATND_DOC_NO,
b.ATND_DOC_NAME AS ATND_DOC_NAME,
b.MAIN_DX_CODE AS MAIN_DX_CODE,
b.MAIN_DX_NO AS MAIN_DX_NO,
b.MAIN_DX_NAME AS MAIN_DX_NAME,
COALESCE(dx.PTE_FLAG,
     '98176') AS PTE_FLAG,
COALESCE(dx.COPD_FLAG,
     '98176') AS COPD_FLAG,
COALESCE(dx.AECOPD_FLAG,
     '98176') AS AECOPD_FLAG,
COALESCE(dx.CAP_FLAG,
     '98176') AS CAP_FLAG,
COALESCE(rs.DVT_EXAM_FLAG,
     '98176') AS DVT_EXAM_FLAG,
COALESCE(rs.PTE_DIAG_CHK_FLAG,
     '98176') AS PTE_DIAG_CHK_FLAG,
CASE 
WHEN COALESCE(rs.ECHO_EXAM_FLAG,
     '98176') = '98175' 
AND COALESCE(ls.BNP_TROP_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS PTE_RISK_STRAT_FLAG,
COALESCE(em.PTE_HIGH_RISK_FLAG,
     '98176') AS PTE_HIGH_RISK_FLAG,
COALESCE(em.PTE_MAJOR_BLEED_FLAG,
     '98176') AS PTE_MAJOR_BLEED_FLAG,
COALESCE(ls.ABG_EXAM_FLAG,
     '98176') AS ABG_EXAM_FLAG,
COALESCE(rs.CHEST_IMG_EXAM_FLAG,
     '98176') AS CHEST_IMG_EXAM_FLAG,
COALESCE(rs.ECG_EXAM_FLAG,
     '98176') AS ECG_EXAM_FLAG,
COALESCE(rs.ECHO_EXAM_FLAG,
     '98176') AS ECHO_EXAM_FLAG,
COALESCE(ls.PRE_SAMP_FLAG,
     '98176') AS ANTI_INF_PRE_SAMP_FLAG,
COALESCE(o.THROMBOLYSIS_FLAG,
     '98176') AS THROMBOLYSIS_FLAG,
COALESCE(o.ANTI_COAG_FLAG,
     '98176') AS ANTI_COAG_FLAG,
COALESCE(o.NEB_BRONCHDIL_FLAG,
     '98176') AS NEB_BRONCHDIL_FLAG,
COALESCE(o.MV_THERAPY_FLAG,
     '98176') AS MV_THERAPY_FLAG,
COALESCE(o.IMV_THERAPY_FLAG,
     '98176') AS IMV_THERAPY_FLAG,
COALESCE(em.CAP_SEV_EVAL_FLAG,
     '98176') AS CAP_SEV_EVAL_FLAG,
COALESCE(em.CAP_LOW_RISK_FLAG,
     '98176') AS CAP_LOW_RISK_FLAG,
CASE 
WHEN b.DISCHARGE_OUTCOME_CODE = '136571' 
THEN '98175' 
ELSE '98176' 
END AS INP_DEATH_FLAG,
'1' AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_resp_qctag_inp_enc_01_base b
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_02_dx dx
ON b.ENCOUNTER_ID = dx.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = dx.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_03b_order_flag o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = o.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_04_ris rs
ON b.ENCOUNTER_ID = rs.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = rs.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_05_lis ls
ON b.ENCOUNTER_ID = ls.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = ls.SOURCE_HOSPITAL_SOID
LEFT JOIN tmp.tmp_resp_qctag_inp_enc_06_emr em
ON b.ENCOUNTER_ID = em.ENCOUNTER_ID
AND b.SOURCE_HOSPITAL_SOID = em.SOURCE_HOSPITAL_SOID;
CREATE INDEX idx_resp60_99_final_key ON tmp.tmp_resp_qctag_inp_enc_99_final(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.RESP_QCTAG_INP_ENC t
USING tmp.tmp_resp_qctag_inp_enc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;
INSERT INTO public.RESP_QCTAG_INP_ENC
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
ADMITTED_AT,
DISCHARGED_AT,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATND_DOC_ID,
ATND_DOC_NO,
ATND_DOC_NAME,
MAIN_DX_CODE,
MAIN_DX_NO,
MAIN_DX_NAME,
PTE_FLAG,
COPD_FLAG,
AECOPD_FLAG,
CAP_FLAG,
DVT_EXAM_FLAG,
PTE_DIAG_CHK_FLAG,
PTE_RISK_STRAT_FLAG,
PTE_HIGH_RISK_FLAG,
PTE_MAJOR_BLEED_FLAG,
ABG_EXAM_FLAG,
CHEST_IMG_EXAM_FLAG,
ECG_EXAM_FLAG,
ECHO_EXAM_FLAG,
ANTI_INF_PRE_SAMP_FLAG,
THROMBOLYSIS_FLAG,
ANTI_COAG_FLAG,
NEB_BRONCHDIL_FLAG,
MV_THERAPY_FLAG,
IMV_THERAPY_FLAG,
CAP_SEV_EVAL_FLAG,
CAP_LOW_RISK_FLAG,
INP_DEATH_FLAG,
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
f.ADMITTED_AT AS ADMITTED_AT,
f.DISCHARGED_AT AS DISCHARGED_AT,
f.STAT_DATE AS STAT_DATE,
f.DEPT_ID AS DEPT_ID,
f.DEPT_NO AS DEPT_NO,
f.DEPT_NAME AS DEPT_NAME,
f.ATND_DOC_ID AS ATND_DOC_ID,
f.ATND_DOC_NO AS ATND_DOC_NO,
f.ATND_DOC_NAME AS ATND_DOC_NAME,
f.MAIN_DX_CODE AS MAIN_DX_CODE,
f.MAIN_DX_NO AS MAIN_DX_NO,
f.MAIN_DX_NAME AS MAIN_DX_NAME,
f.PTE_FLAG AS PTE_FLAG,
f.COPD_FLAG AS COPD_FLAG,
f.AECOPD_FLAG AS AECOPD_FLAG,
f.CAP_FLAG AS CAP_FLAG,
f.DVT_EXAM_FLAG AS DVT_EXAM_FLAG,
f.PTE_DIAG_CHK_FLAG AS PTE_DIAG_CHK_FLAG,
f.PTE_RISK_STRAT_FLAG AS PTE_RISK_STRAT_FLAG,
f.PTE_HIGH_RISK_FLAG AS PTE_HIGH_RISK_FLAG,
f.PTE_MAJOR_BLEED_FLAG AS PTE_MAJOR_BLEED_FLAG,
f.ABG_EXAM_FLAG AS ABG_EXAM_FLAG,
f.CHEST_IMG_EXAM_FLAG AS CHEST_IMG_EXAM_FLAG,
f.ECG_EXAM_FLAG AS ECG_EXAM_FLAG,
f.ECHO_EXAM_FLAG AS ECHO_EXAM_FLAG,
f.ANTI_INF_PRE_SAMP_FLAG AS ANTI_INF_PRE_SAMP_FLAG,
f.THROMBOLYSIS_FLAG AS THROMBOLYSIS_FLAG,
f.ANTI_COAG_FLAG AS ANTI_COAG_FLAG,
f.NEB_BRONCHDIL_FLAG AS NEB_BRONCHDIL_FLAG,
f.MV_THERAPY_FLAG AS MV_THERAPY_FLAG,
f.IMV_THERAPY_FLAG AS IMV_THERAPY_FLAG,
f.CAP_SEV_EVAL_FLAG AS CAP_SEV_EVAL_FLAG,
f.CAP_LOW_RISK_FLAG AS CAP_LOW_RISK_FLAG,
f.INP_DEATH_FLAG AS INP_DEATH_FLAG,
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
FROM tmp.tmp_resp_qctag_inp_enc_99_final f;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_99_final;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_06_emr;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_05_lis;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_04_ris;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_03b_order_flag;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_03_order;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_02_dx;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_01_base;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_01b_att_rank;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_01a_dx_rank;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_main;
DROP TABLE IF EXISTS tmp.tmp_resp_qctag_inp_enc_00_key;
```

