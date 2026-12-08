# 作业: 产科专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500795463046785027 - OBS_QCTAG_MATERNAL_REC_60)

目标表：PUBLIC.OBS_QCTAG_MATERNAL_REC


```sql
-- ============================================================
-- OBS_QCTAG_MATERNAL_REC 产科专业 HDW 抽取脚本
-- 目标表: public.OBS_QCTAG_MATERNAL_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 桌面 01 质量指标核查协作.xlsx 产科专业 ODS_SQL 列
-- 说明: 观察文书按 ODS_SQL 使用 inpat_obs_doc_section.doc_section_data_cotent JSON 解析；医嘱内容按 ODS_SQL 使用 inp_cli_order_item.cs_name
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_main;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_main
(
ENCOUNTER_ID NUMERIC(19,
     0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_main
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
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
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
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
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
ON ie.encounter_id = bd.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
bd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_encounter_newborn nb
ON ie.encounter_id = nb.mother_encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
nb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_obs_doc_section ds
ON ie.encounter_id = ds.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ds.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.maternity_delivery md
ON ie.encounter_id = md.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.maternity_delivery md
ON ie.encounter_id = md.encounter_id
INNER JOIN ods_win60.maternity_delivery_newborn mnb
ON md.maternity_delivery_id = mnb.maternity_delivery_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mnb.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_obs_delivery od
ON ie.encounter_id = od.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
od.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_main_key ON tmp.tmp_obs_qctag_maternal_rec_main(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_01_base;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_01_base
(
ENCOUNTER_ID NUMERIC(19,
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
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_01_base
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
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
ie.first_admitted_to_ward_at AS ADMITTED_AT,
ie.discharged_from_hospital_at AS DISCHARGED_AT,
CAST(ie.discharged_from_hospital_at AS DATE) AS STAT_DATE,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID = ie.encounter_id
LEFT JOIN public.value_set et_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = et_vs.value_id;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_01_key ON tmp.tmp_obs_qctag_maternal_rec_01_base(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02c_anes;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02_dlv;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_02_dlv
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
GEST_WK SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
PRIMIPARA_FLAG varchar(8),
CESAREAN_FLAG varchar(8),
VAGINAL_DELIV_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8),
LIVE_BIRTH_FLAG varchar(8),
DELIV_MODE_CODE varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_02_dlv
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
GEST_WK,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
CESAREAN_FLAG,
VAGINAL_DELIV_FLAG,
MACROSOMIA_FLAG,
LIVE_BIRTH_FLAG,
DELIV_MODE_CODE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(mnb.mat_dlv_gestation_weeks) AS SMALLINT) AS GEST_WK,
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
WHEN mnb.birth_order = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PRIMIPARA_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (956897,
     50752) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CESAREAN_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.delivery_mode_code IN (50750) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VAGINAL_DELIV_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN mnb.birth_weight >= 4 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG,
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
CAST(MAX(mnb.delivery_mode_code) AS VARCHAR) AS DELIV_MODE_CODE
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.maternity_delivery md
ON m.ENCOUNTER_ID = md.encounter_id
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
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02_key ON tmp.tmp_obs_qctag_maternal_rec_02_dlv(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
PLC_ABRUPT_FLAG varchar(8),
PUERP_INFECT_FLAG varchar(8),
PUERP_GRAV_INFECT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
PLC_ABRUPT_FLAG,
PUERP_INFECT_FLAG,
PUERP_GRAV_INFECT_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%胎盘早剥%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PLC_ABRUPT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%产褥感染%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUERP_INFECT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%产褥感染%'
AND (dx.diagnosis_desc LIKE '%重%' 
OR dx.diagnosis_desc LIKE '%严重%')
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUERP_GRAV_INFECT_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID = dx.encounter_id
WHERE
COALESCE(dx.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02b_key ON tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02c_anes;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_02c_anes
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
ANES_METHOD_ID varchar(64),
ANES_MODE_NO varchar(32),
ANES_MODE_NAME varchar(64)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_02c_anes
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
ANES_METHOD_ID,
ANES_MODE_NO,
ANES_MODE_NAME
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(od.analgesia_codes) AS VARCHAR) AS ANES_METHOD_ID,
CAST(MAX(od.analgesia_codes) AS VARCHAR) AS ANES_MODE_NO,
CAST(MAX(od.analgesia_codes) AS VARCHAR) AS ANES_MODE_NAME
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inpat_obs_delivery od
ON m.ENCOUNTER_ID = od.encounter_id
WHERE
COALESCE(od.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_02c_key ON tmp.tmp_obs_qctag_maternal_rec_02c_anes(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_03_order;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_03_order
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CS_NAME varchar(2000),
ORDER_AT TIMESTAMP
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_03_order
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
CS_NAME,
ORDER_AT
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(oi.cs_name AS VARCHAR) AS CS_NAME,
CAST(COALESCE(ord.start_at,
     ord.created_at) AS TIMESTAMP) AS ORDER_AT
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID = oi.encounter_id
INNER JOIN ods_win60.inp_cli_order ord
ON oi.cli_order_id = ord.cli_order_id
WHERE
COALESCE(oi.is_del,
     0) = 0
AND COALESCE(ord.is_del,
     0) = 0
AND COALESCE(ord.cli_order_status,
     0) <> 98440;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_03_key ON tmp.tmp_obs_qctag_maternal_rec_03_order(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04_order_flag;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_04_order_flag
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CESAREAN_FLAG varchar(8),
DELIVERY_ORDER_FLAG varchar(8),
SPINAL_ANES_FLAG varchar(8),
HYSTERECTOMY_FLAG varchar(8),
DEATH_ORDER_FLAG varchar(8),
INDUCE_AT TIMESTAMP,
CESAREAN_AT TIMESTAMP,
CERVIX_EXAM_AT TIMESTAMP
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_04_order_flag
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
CESAREAN_FLAG,
DELIVERY_ORDER_FLAG,
SPINAL_ANES_FLAG,
HYSTERECTOMY_FLAG,
DEATH_ORDER_FLAG,
INDUCE_AT,
CESAREAN_AT,
CERVIX_EXAM_AT
)
SELECT
o.ENCOUNTER_ID AS ENCOUNTER_ID,
o.SYS_SOID AS SYS_SOID,
o.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%剖宫产术%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CESAREAN_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%分娩%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DELIVERY_ORDER_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%分娩镇痛%' 
OR o.CS_NAME LIKE '%硬膜外%' 
OR o.CS_NAME LIKE '%蛛网膜%' 
OR o.CS_NAME LIKE '%腰硬联合%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SPINAL_ANES_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%子宫切除术%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HYSTERECTOMY_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN o.CS_NAME LIKE '%死亡%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DEATH_ORDER_FLAG,
MAX(
CASE 
WHEN o.CS_NAME LIKE '%引产%' 
THEN o.ORDER_AT 
END) AS INDUCE_AT,
MAX(
CASE 
WHEN o.CS_NAME LIKE '%剖宫产术%' 
THEN o.ORDER_AT 
END) AS CESAREAN_AT,
MAX(
CASE 
WHEN o.CS_NAME LIKE '%宫颈内口探查术%' 
THEN o.ORDER_AT 
END) AS CERVIX_EXAM_AT
FROM tmp.tmp_obs_qctag_maternal_rec_03_order o
GROUP BY
o.ENCOUNTER_ID,
o.SYS_SOID,
o.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_04_key ON tmp.tmp_obs_qctag_maternal_rec_04_order_flag(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_05_bill;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_05_bill
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
BLOOD_TRANS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_05_bill
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
BLOOD_TRANS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN bd.billing_resource_name LIKE '%输血%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLOOD_TRANS_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_main m
INNER JOIN ods_win60.inpatient_bill_detail bd
ON m.ENCOUNTER_ID = bd.encounter_id
WHERE
COALESCE(bd.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_05_key ON tmp.tmp_obs_qctag_maternal_rec_05_bill(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_06_newborn;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_06_newborn
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
HAS_NEWBORN_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_06_newborn
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
HAS_NEWBORN_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.SYS_SOID AS SYS_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CASE 
WHEN MAX(
CASE 
WHEN nb.mother_encounter_id IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HAS_NEWBORN_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_main m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID = nb.mother_encounter_id
WHERE
COALESCE(nb.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_06_key ON tmp.tmp_obs_qctag_maternal_rec_06_newborn(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_07_doc_json;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_07_doc_json
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
CONCEPT_ID varchar(64),
ELEMENT_VALUE varchar(4000)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_07_doc_json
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
FROM tmp.tmp_obs_qctag_maternal_rec_main m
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
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_07_key ON tmp.tmp_obs_qctag_maternal_rec_07_doc_json(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_08_blood_loss;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_08_blood_loss
(
ENCOUNTER_ID NUMERIC(19,
     0),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
BLOOD_LOSS_24H_ML NUMERIC(9,
     2),
SEVERE_PPH_FLAG varchar(8)
);
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_08_blood_loss
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
BLOOD_LOSS_24H_ML,
SEVERE_PPH_FLAG
)
SELECT
d.ENCOUNTER_ID AS ENCOUNTER_ID,
d.SYS_SOID AS SYS_SOID,
d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
CAST(MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) AS NUMERIC(9,
     2)) AS BLOOD_LOSS_24H_ML,
CASE 
WHEN MAX(CAST(TRIM(d.ELEMENT_VALUE) AS NUMERIC)) >= 1000 
THEN '98175' 
ELSE '98176' 
END AS SEVERE_PPH_FLAG
FROM tmp.tmp_obs_qctag_maternal_rec_07_doc_json d
WHERE
d.CONCEPT_ID IN ('399339889',
     '399339890')
AND TRIM(d.ELEMENT_VALUE) ~ '^[+-]?[0-9]+([.][0-9]+)?$'
GROUP BY
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID;
CREATE INDEX idx_tmp_obs_qctag_maternal_rec_08_key ON tmp.tmp_obs_qctag_maternal_rec_08_blood_loss(ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_99_final;
CREATE TABLE tmp.tmp_obs_qctag_maternal_rec_99_final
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
GRAVIDITY SMALLINT,
PARITY SMALLINT,
GESTATIONAL_WEEK SMALLINT,
GEST_WK_GE28_FLAG varchar(8),
PRIMIPARA_FLAG varchar(8),
PRETERM_FLAG varchar(8),
EARLY_PRETERM_FLAG varchar(8),
DELIV_MODE_CODE varchar(64),
DELIV_MODE_NO varchar(32),
DELIV_MODE_NAME varchar(64),
CESAREAN_FLAG varchar(8),
VAGINAL_DELIV_FLAG varchar(8),
CONV_CSEC_FLAG varchar(8),
ANES_METHOD_ID varchar(64),
ANES_MODE_NO varchar(32),
ANES_MODE_NAME varchar(64),
SPINAL_ANES_FLAG varchar(8),
BLOOD_LOSS_24H_ML NUMERIC(9,
     2),
SEVERE_PPH_FLAG varchar(8),
BLOOD_TRANS_FLAG varchar(8),
PREG_HYSTERECTOMY_FLAG varchar(8),
UNPLAN_REOP_FLAG varchar(8),
MATERNAL_DEATH_FLAG varchar(8),
PLC_ABRUPT_FLAG varchar(8),
MACROSOMIA_FLAG varchar(8),
PUERP_INFECT_FLAG varchar(8),
PUERP_GRAV_INFECT_FLAG varchar(8),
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
INSERT INTO tmp.tmp_obs_qctag_maternal_rec_99_final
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
GRAVIDITY,
PARITY,
GESTATIONAL_WEEK,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
PRETERM_FLAG,
EARLY_PRETERM_FLAG,
DELIV_MODE_CODE,
DELIV_MODE_NO,
DELIV_MODE_NAME,
CESAREAN_FLAG,
VAGINAL_DELIV_FLAG,
CONV_CSEC_FLAG,
ANES_METHOD_ID,
ANES_MODE_NO,
ANES_MODE_NAME,
SPINAL_ANES_FLAG,
BLOOD_LOSS_24H_ML,
SEVERE_PPH_FLAG,
BLOOD_TRANS_FLAG,
PREG_HYSTERECTOMY_FLAG,
UNPLAN_REOP_FLAG,
MATERNAL_DEATH_FLAG,
PLC_ABRUPT_FLAG,
MACROSOMIA_FLAG,
PUERP_INFECT_FLAG,
PUERP_GRAV_INFECT_FLAG,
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
CAST(0 AS SMALLINT) AS GRAVIDITY,
CAST(0 AS SMALLINT) AS PARITY,
COALESCE(dl.GEST_WK,
     0) AS GESTATIONAL_WEEK,
COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') AS GEST_WK_GE28_FLAG,
COALESCE(dl.PRIMIPARA_FLAG,
     '98176') AS PRIMIPARA_FLAG,
CASE 
WHEN COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK,
     0) < 37 
THEN '98175' 
ELSE '98176' 
END AS PRETERM_FLAG,
CASE 
WHEN COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK,
     0) < 34 
THEN '98175' 
ELSE '98176' 
END AS EARLY_PRETERM_FLAG,
COALESCE(dl.DELIV_MODE_CODE,
     '0') AS DELIV_MODE_CODE,
COALESCE(dm_vs.value_no,
     '0') AS DELIV_MODE_NO,
COALESCE(dm_vs.value_desc,
     '0') AS DELIV_MODE_NAME,
COALESCE(dl.CESAREAN_FLAG,
     '98176') AS CESAREAN_FLAG,
COALESCE(dl.VAGINAL_DELIV_FLAG,
     '98176') AS VAGINAL_DELIV_FLAG,
CASE 
WHEN o.INDUCE_AT IS NOT NULL 
AND o.CESAREAN_AT IS NOT NULL 
AND o.INDUCE_AT < o.CESAREAN_AT 
THEN '98175' 
ELSE '98176' 
END AS CONV_CSEC_FLAG,
COALESCE(anes.ANES_METHOD_ID,
     '0') AS ANES_METHOD_ID,
COALESCE(anes.ANES_MODE_NO,
     '0') AS ANES_MODE_NO,
COALESCE(anes.ANES_MODE_NAME,
     '0') AS ANES_MODE_NAME,
COALESCE(o.SPINAL_ANES_FLAG,
     '98176') AS SPINAL_ANES_FLAG,
COALESCE(bl.BLOOD_LOSS_24H_ML,
     0) AS BLOOD_LOSS_24H_ML,
COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') AS SEVERE_PPH_FLAG,
CASE 
WHEN COALESCE(bill.BLOOD_TRANS_FLAG,
     '98176') = '98175' 
AND COALESCE(bl.SEVERE_PPH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS BLOOD_TRANS_FLAG,
CASE 
WHEN COALESCE(o.HYSTERECTOMY_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS PREG_HYSTERECTOMY_FLAG,
CASE 
WHEN o.CESAREAN_AT IS NOT NULL 
AND o.CERVIX_EXAM_AT IS NOT NULL
AND o.CESAREAN_AT < o.CERVIX_EXAM_AT
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS UNPLAN_REOP_FLAG,
CASE 
WHEN COALESCE(o.DEATH_ORDER_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MATERNAL_DEATH_FLAG,
COALESCE(dxf.PLC_ABRUPT_FLAG,
     '98176') AS PLC_ABRUPT_FLAG,
CASE 
WHEN COALESCE(dl.MACROSOMIA_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.GEST_WK_GE28_FLAG,
     '98176') = '98175' 
AND COALESCE(dl.LIVE_BIRTH_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS MACROSOMIA_FLAG,
COALESCE(dxf.PUERP_INFECT_FLAG,
     '98176') AS PUERP_INFECT_FLAG,
COALESCE(dxf.PUERP_GRAV_INFECT_FLAG,
     '98176') AS PUERP_GRAV_INFECT_FLAG,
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
FROM tmp.tmp_obs_qctag_maternal_rec_01_base b
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02_dlv dl
ON b.ENCOUNTER_ID = dl.ENCOUNTER_ID
AND b.SYS_SOID = dl.SYS_SOID
AND b.HOSP_SCOPE_SOID = dl.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_04_order_flag o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
AND b.SYS_SOID = o.SYS_SOID
AND b.HOSP_SCOPE_SOID = o.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_05_bill bill
ON b.ENCOUNTER_ID = bill.ENCOUNTER_ID
AND b.SYS_SOID = bill.SYS_SOID
AND b.HOSP_SCOPE_SOID = bill.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_06_newborn nb
ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
AND b.SYS_SOID = nb.SYS_SOID
AND b.HOSP_SCOPE_SOID = nb.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_08_blood_loss bl
ON b.ENCOUNTER_ID = bl.ENCOUNTER_ID
AND b.SYS_SOID = bl.SYS_SOID
AND b.HOSP_SCOPE_SOID = bl.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02b_dx_flag dxf
ON b.ENCOUNTER_ID = dxf.ENCOUNTER_ID
AND b.SYS_SOID = dxf.SYS_SOID
AND b.HOSP_SCOPE_SOID = dxf.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_obs_qctag_maternal_rec_02c_anes anes
ON b.ENCOUNTER_ID = anes.ENCOUNTER_ID
AND b.SYS_SOID = anes.SYS_SOID
AND b.HOSP_SCOPE_SOID = anes.HOSP_SCOPE_SOID
LEFT JOIN public.value_set dm_vs
ON dl.DELIV_MODE_CODE = dm_vs.value_id;
DELETE 
FROM public.OBS_QCTAG_MATERNAL_REC t
USING tmp.tmp_obs_qctag_maternal_rec_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;
INSERT INTO public.OBS_QCTAG_MATERNAL_REC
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
GRAVIDITY,
PARITY,
GESTATIONAL_WEEK,
GEST_WK_GE28_FLAG,
PRIMIPARA_FLAG,
PRETERM_FLAG,
EARLY_PRETERM_FLAG,
DELIV_MODE_CODE,
DELIV_MODE_NO,
DELIV_MODE_NAME,
CESAREAN_FLAG,
VAGINAL_DELIV_FLAG,
CONV_CSEC_FLAG,
ANES_METHOD_ID,
ANES_MODE_NO,
ANES_MODE_NAME,
SPINAL_ANES_FLAG,
BLOOD_LOSS_24H_ML,
SEVERE_PPH_FLAG,
BLOOD_TRANS_FLAG,
PREG_HYSTERECTOMY_FLAG,
UNPLAN_REOP_FLAG,
MATERNAL_DEATH_FLAG,
PLC_ABRUPT_FLAG,
MACROSOMIA_FLAG,
PUERP_INFECT_FLAG,
PUERP_GRAV_INFECT_FLAG,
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
f.GRAVIDITY AS GRAVIDITY,
f.PARITY AS PARITY,
f.GESTATIONAL_WEEK AS GESTATIONAL_WEEK,
f.GEST_WK_GE28_FLAG AS GEST_WK_GE28_FLAG,
f.PRIMIPARA_FLAG AS PRIMIPARA_FLAG,
f.PRETERM_FLAG AS PRETERM_FLAG,
f.EARLY_PRETERM_FLAG AS EARLY_PRETERM_FLAG,
f.DELIV_MODE_CODE AS DELIV_MODE_CODE,
f.DELIV_MODE_NO AS DELIV_MODE_NO,
f.DELIV_MODE_NAME AS DELIV_MODE_NAME,
f.CESAREAN_FLAG AS CESAREAN_FLAG,
f.VAGINAL_DELIV_FLAG AS VAGINAL_DELIV_FLAG,
f.CONV_CSEC_FLAG AS CONV_CSEC_FLAG,
f.ANES_METHOD_ID AS ANES_METHOD_ID,
f.ANES_MODE_NO AS ANES_MODE_NO,
f.ANES_MODE_NAME AS ANES_MODE_NAME,
f.SPINAL_ANES_FLAG AS SPINAL_ANES_FLAG,
f.BLOOD_LOSS_24H_ML AS BLOOD_LOSS_24H_ML,
f.SEVERE_PPH_FLAG AS SEVERE_PPH_FLAG,
f.BLOOD_TRANS_FLAG AS BLOOD_TRANS_FLAG,
f.PREG_HYSTERECTOMY_FLAG AS PREG_HYSTERECTOMY_FLAG,
f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG,
f.MATERNAL_DEATH_FLAG AS MATERNAL_DEATH_FLAG,
f.PLC_ABRUPT_FLAG AS PLC_ABRUPT_FLAG,
f.MACROSOMIA_FLAG AS MACROSOMIA_FLAG,
f.PUERP_INFECT_FLAG AS PUERP_INFECT_FLAG,
f.PUERP_GRAV_INFECT_FLAG AS PUERP_GRAV_INFECT_FLAG,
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
FROM tmp.tmp_obs_qctag_maternal_rec_99_final f;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_08_blood_loss;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_07_doc_json;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_06_newborn;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_05_bill;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_04_order_flag;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_03_order;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_02_dlv;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_01_base;
DROP TABLE IF EXISTS tmp.tmp_obs_qctag_maternal_rec_main;
```

