# 作业: 产科专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500795463046785029 - OBS_QCTAG_NEO_REC_60)

目标表：PUBLIC.OBS_QCTAG_NEO_REC


```sql
-- ============================================================
-- OBS_QCTAG_NEO_REC 产科专业 HDW 抽取脚本
-- 目标表: public.OBS_QCTAG_NEO_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 桌面 01 质量指标核查协作.xlsx 产科专业 ODS_SQL 列
-- 说明: Apgar 按 ODS_SQL 使用 inpat_obs_doc_section.doc_section_data_cotent JSON 解析；活产/足月/巨大儿按母亲诊断判定
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_main;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_main
(
ENCOUNTER_ID NUMERIC(19,
     0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_main
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
nb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON nb.mother_encounter_id = dx.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.inpat_obs_doc_section ds
ON nb.encounter_id = ds.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ds.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
nb.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_encounter_newborn nb
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(nb.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mnb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_main_key ON tmp.tmp_obs_qctag_neo_rec_main(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_01_base;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_01_base
(
ENCOUNTER_ID NUMERIC(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
NEWBORN_SNO SMALLINT,
FULL_NAME varchar(128),
STAT_DATE DATE,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
GENDER_CODE varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_01_base
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_SNO,
FULL_NAME,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
GENDER_CODE,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
SOURCE_TABLE_CREATED_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(ie.person_id,
     mie.person_id) AS VARCHAR) AS PERSON_ID,
CAST(1 AS SMALLINT) AS NEWBORN_SNO,
COALESCE(ie.full_name,
     mie.full_name) AS FULL_NAME,
CAST(COALESCE(ie.first_admitted_to_ward_at,
     mie.discharged_from_hospital_at) AS DATE) AS STAT_DATE,
CAST(COALESCE(ie.current_dept_id,
     mie.current_dept_id) AS VARCHAR) AS DEPT_ID,
COALESCE(ie.current_dept_no,
     mie.current_dept_no) AS DEPT_NO,
COALESCE(ie.current_dept_name,
     mie.current_dept_name) AS DEPT_NAME,
CAST(COALESCE(ie.gender_code,
     mie.gender_code) AS VARCHAR) AS GENDER_CODE,
CAST(COALESCE(ie.source_hospital_area_id,
     mie.source_hospital_area_id) AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(COALESCE(ie.source_hospital_area_id,
     mie.source_hospital_area_id) AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(nb.is_del,
     0) AS SMALLINT) AS IS_DEL,
CAST(nb.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_neo_rec_main m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
LEFT JOIN ods_win60.inpatient_encounter ie
ON nb.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_encounter mie
ON nb.mother_encounter_id = mie.encounter_id
LEFT JOIN public.value_set et_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = et_vs.value_id;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_01_key ON tmp.tmp_obs_qctag_neo_rec_01_base(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_02_dlv;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_02_dlv
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
MOTHER_GEST_WK SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
GEST_WK_GE37_FLAG varchar(8),
LIVE_BIRTH_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_02_dlv
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
MOTHER_GEST_WK,
GEST_WK_GE28_FLAG,
GEST_WK_GE37_FLAG,
LIVE_BIRTH_FLAG,
MACROSOMIA_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(mnb.mat_dlv_gestation_weeks) AS SMALLINT) AS MOTHER_GEST_WK,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE28_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 37 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS GEST_WK_GE37_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.mat_dlv_gestation_weeks >= 28 
OR mnb.birth_weight >= 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_weight >= 4 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG
FROM tmp.tmp_obs_qctag_neo_rec_main m
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.encounter_id
INNER JOIN ods_win60.maternity_delivery md
ON nb.mother_encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
WHERE
COALESCE(md.is_del,
     0) = 0
AND COALESCE(mnb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_02_key ON tmp.tmp_obs_qctag_neo_rec_02_dlv(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_03_doc_json;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_03_doc_json
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CONCEPT_ID varchar(64),
ELEMENT_VALUE varchar(4000)
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_03_doc_json
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
CONCEPT_ID,
ELEMENT_VALUE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(j.concept_id AS VARCHAR) AS CONCEPT_ID,
CAST(j.element_value AS VARCHAR) AS ELEMENT_VALUE
FROM tmp.tmp_obs_qctag_neo_rec_main m
INNER JOIN ods_win60.inpat_obs_doc_section t
ON m.ENCOUNTER_ID = t.encounter_id
CROSS 
JOIN jsonb_to_recordset(CAST(t.doc_section_data_cotent AS JSONB)) AS j(concept_id TEXT,
     element_value TEXT)
WHERE
COALESCE(t.is_del,
     0) = 0
AND t.doc_section_data_cotent IS NOT NULL
AND j.element_value IS NOT NULL;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_03_key ON tmp.tmp_obs_qctag_neo_rec_03_doc_json(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_04_apgar;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_04_apgar
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
APGAR_5MIN_SCORE SMALLINT
);
INSERT INTO tmp.tmp_obs_qctag_neo_rec_04_apgar
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
APGAR_5MIN_SCORE
)
SELECT
d.ENCOUNTER_ID AS ENCOUNTER_ID,
d.SYS_SOID AS SYS_SOID,
d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) AS SMALLINT) AS APGAR_5MIN_SCORE
FROM tmp.tmp_obs_qctag_neo_rec_03_doc_json d
WHERE
d.CONCEPT_ID = '399317282'
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_neo_rec_04_key ON tmp.tmp_obs_qctag_neo_rec_04_apgar(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_99_final;
CREATE TABLE tmp.tmp_obs_qctag_neo_rec_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
NEWBORN_SNO SMALLINT,
FULL_NAME varchar(128),
STAT_DATE DATE,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
BIRTH_AT TIMESTAMP,
BIRTH_WEIGHT NUMERIC(9,
     2),
GEST_WK_BIRTH SMALLINT,
GENDER_CODE varchar(64),
GENDER_NO varchar(32),
GENDER_NAME varchar(64),
LIVE_BIRTH_FLAG varchar(8),
TERM_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8),
APGAR_1MIN_SCORE SMALLINT,
APGAR_5MIN_SCORE SMALLINT,
APGAR_5MIN_LT7_FLAG varchar(8),
APGAR_10MIN_SCORE SMALLINT,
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
INSERT INTO tmp.tmp_obs_qctag_neo_rec_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_SNO,
FULL_NAME,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
BIRTH_AT,
BIRTH_WEIGHT,
GEST_WK_BIRTH,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
LIVE_BIRTH_FLAG,
TERM_FLAG,
MACROSOMIA_FLAG,
APGAR_1MIN_SCORE,
APGAR_5MIN_SCORE,
APGAR_5MIN_LT7_FLAG,
APGAR_10MIN_SCORE,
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
b.NEWBORN_SNO AS NEWBORN_SNO,
b.FULL_NAME AS FULL_NAME,
b.STAT_DATE AS STAT_DATE,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NO AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
CAST(b.STAT_DATE AS TIMESTAMP) AS BIRTH_AT,
0 AS BIRTH_WEIGHT,
COALESCE(dlv.MOTHER_GEST_WK,
     0) AS GEST_WK_BIRTH,
b.GENDER_CODE AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
CASE 
WHEN COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS LIVE_BIRTH_FLAG,
CASE 
WHEN COALESCE(dlv.GEST_WK_GE37_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS TERM_FLAG,
CASE 
WHEN COALESCE(dlv.MACROSOMIA_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG,
0 AS APGAR_1MIN_SCORE,
COALESCE(ap.APGAR_5MIN_SCORE,
     0) AS APGAR_5MIN_SCORE,
CASE 
WHEN COALESCE(ap.APGAR_5MIN_SCORE,
     0) > 0
AND COALESCE(ap.APGAR_5MIN_SCORE,
     0) < 7
AND COALESCE(dlv.GEST_WK_GE37_FLAG,
     '98176') = '98175'
AND COALESCE(dlv.LIVE_BIRTH_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS APGAR_5MIN_LT7_FLAG,
0 AS APGAR_10MIN_SCORE,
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
FROM tmp.tmp_obs_qctag_neo_rec_01_base b
LEFT JOIN tmp.tmp_obs_qctag_neo_rec_02_dlv dlv
ON b.ENCOUNTER_ID = dlv.ENCOUNTER_ID
AND b.SYS_SOID = dlv.SYS_SOID
AND b.HOSP_SCOPE_SOID = dlv.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_neo_rec_04_apgar ap
ON b.ENCOUNTER_ID = ap.ENCOUNTER_ID
AND b.SYS_SOID = ap.SYS_SOID
AND b.HOSP_SCOPE_SOID = ap.HOSP_SCOPE_SOID
LEFT JOIN public.value_set gender_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gender_vs.value_id;
DELETE 
FROM public.OBS_QCTAG_NEO_REC t
USING tmp.tmp_obs_qctag_neo_rec_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;
INSERT INTO public.OBS_QCTAG_NEO_REC
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_SNO,
FULL_NAME,
STAT_DATE,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
BIRTH_AT,
BIRTH_WEIGHT,
GEST_WK_BIRTH,
GENDER_CODE,
GENDER_NO,
GENDER_NAME,
LIVE_BIRTH_FLAG,
TERM_FLAG,
MACROSOMIA_FLAG,
APGAR_1MIN_SCORE,
APGAR_5MIN_SCORE,
APGAR_5MIN_LT7_FLAG,
APGAR_10MIN_SCORE,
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
f.NEWBORN_SNO AS NEWBORN_SNO,
f.FULL_NAME AS FULL_NAME,
f.STAT_DATE AS STAT_DATE,
f.DEPT_ID AS DEPT_ID,
f.DEPT_NO AS DEPT_NO,
f.DEPT_NAME AS DEPT_NAME,
f.BIRTH_AT AS BIRTH_AT,
f.BIRTH_WEIGHT AS BIRTH_WEIGHT,
f.GEST_WK_BIRTH AS GEST_WK_BIRTH,
f.GENDER_CODE AS GENDER_CODE,
f.GENDER_NO AS GENDER_NO,
f.GENDER_NAME AS GENDER_NAME,
f.LIVE_BIRTH_FLAG AS LIVE_BIRTH_FLAG,
f.TERM_FLAG AS TERM_FLAG,
f.MACROSOMIA_FLAG AS MACROSOMIA_FLAG,
f.APGAR_1MIN_SCORE AS APGAR_1MIN_SCORE,
f.APGAR_5MIN_SCORE AS APGAR_5MIN_SCORE,
f.APGAR_5MIN_LT7_FLAG AS APGAR_5MIN_LT7_FLAG,
f.APGAR_10MIN_SCORE AS APGAR_10MIN_SCORE,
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
FROM tmp.tmp_obs_qctag_neo_rec_99_final f;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_04_apgar;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_03_doc_json;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_02_dlv;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_01_base;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_neo_rec_main;
```

