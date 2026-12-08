# 作业: 药事管理专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job502851798898829314 - PHARM_QCTAG_INP_AUD_60)

目标表：PUBLIC.PHARM_QCTAG_INP_AUD


```sql
-- ============================================================
-- PHARM_QCTAG_INP_AUD 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_AUD（主键: CLI_ORDER_ITEM_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID）
-- 源库: HDW source schema（ods_ys 药事系统 / ods_win60 HIS）；目标库: public
-- 结构: ① 第一步 = main 主临时表，直接捕获全部业务表增量（
UNION 分段，段内 
OR）
--       ② _02_* 明细拆分表：一对多来源按主键收敛成一行（DISTINCT ON + 窗口聚合，flag 任一满足）
--       ③ _01_base 从 main 驱动做 1:1 关联（不做 MAX 压明细）
--       ④ _99_final 组装目标全字段
-- 口径: 桌面《01 质量指标核查协作.xlsx》→「药事管理」sheet 第 11 列 ODS_SQL
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_main;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_main
(
CLI_ORDER_ITEM_ID numeric(19,
     0),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_main
(
CLI_ORDER_ITEM_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order cli
ON cli.encounter_id = ie.encounter_id
AND cli.hospital_soid = ie.hospital_soid
AND cli.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = cli.cli_order_id
AND oi.hospital_soid = cli.hospital_soid
AND oi.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND cli.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
oi.cli_order_item_id AS CLI_ORDER_ITEM_ID,
'1' AS HOSPITAL_AREA_ID,
'1' AS HOSPITAL_AREA_NO,
'1' AS HOSP_SCOPE_SOID,
'1' AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_ys.hos_clientdrugip dip
ON dip.name = oi.cs_name
INNER JOIN ods_ys.hos_clientprescriptionip hpi
ON hpi.adminid = dip.adminid
AND hpi.presno = dip.presno
INNER JOIN ods_ys.hos_clientadmissionip hai
ON hai.id = hpi.adminid
WHERE
COALESCE(dip.deleted,
     0) = 0
AND COALESCE(hpi.deleted,
     0) = 0
AND COALESCE(hai.deleted,
     0) = 0
AND hpi.isnew = 1
AND (
dip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR hpi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR hai.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_main_key ON tmp.tmp_pharm_qctag_inp_aud_main(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_02_item;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_02_item
(
KEY_ID numeric(19,
     0),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
PRESCRIBED_AT timestamp,
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
CS_TYPE_CODE varchar(64),
INFUSION_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
ABX_PROPHY_AT timestamp,
ORDER_STATUS varchar(64),
PHARMACIST varchar(128),
AUDIT_AT timestamp,
AUDITED_FLAG varchar(8),
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_02_item
(
KEY_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
PRESCRIBED_AT,
DOCTOR_CODE,
DOCTOR_NAME,
DEPT_CODE,
DEPT_NAME,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
CS_TYPE_CODE,
INFUSION_FLAG,
AB_LEVEL_CODE,
ABX_PROPHY_AT,
ORDER_STATUS,
PHARMACIST,
AUDIT_AT,
AUDITED_FLAG,
LAKE_MODIFIED_AT
)
SELECT DISTINCT ON (m.CLI_ORDER_ITEM_ID)
m.CLI_ORDER_ITEM_ID AS KEY_ID,
CAST(oi.cli_order_id AS VARCHAR) AS CLI_ORDER_ID,
oi.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
cli.prescribed_at AS PRESCRIBED_AT,
cli.prescribing_doctor_no AS DOCTOR_CODE,
cli.prescribing_doctor_name AS DOCTOR_NAME,
CAST(cli.prescribing_dept_id AS VARCHAR) AS DEPT_CODE,
dept.org_name AS DEPT_NAME,
oi.cs_id AS DRUG_CODE,
oi.cs_no AS DRUG_NO,
oi.cs_name AS DRUG_NAME,
CAST(oi.cs_type_code AS VARCHAR) AS CS_TYPE_CODE,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)' 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) = 1
THEN '98175' 
ELSE '98176' 
END AS INFUSION_FLAG,
CAST(oi.antibactrl_level_code AS VARCHAR) AS AB_LEVEL_CODE,
oi.prevent_at AS ABX_PROPHY_AT,
CAST(cli.cli_order_status AS VARCHAR) AS ORDER_STATUS,
COALESCE(NULLIF(hpi.onlinepharmacistname,
     ''),
     hpi.pharname) AS PHARMACIST,
hpi.date AS AUDIT_AT,
CASE 
WHEN MAX(
CASE 
WHEN hai.id IS NOT NULL 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) = 1
THEN '98175' 
ELSE '98176' 
END AS AUDITED_FLAG,
GREATEST(oi.lake_modified_at,
     cli.lake_modified_at) AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_aud_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_item_id = m.CLI_ORDER_ITEM_ID
AND oi.is_del = 0
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
AND ie.is_del = 0
LEFT JOIN ods_win60.organization dept
ON dept.org_id = cli.prescribing_dept_id
AND dept.hospital_soid = oi.hospital_soid
AND dept.is_del = 0
LEFT JOIN ods_ys.hos_clientdrugip dip
ON dip.name = oi.cs_name
LEFT JOIN ods_ys.hos_clientprescriptionip hpi
ON hpi.adminid = dip.adminid
AND hpi.presno = dip.presno
LEFT JOIN ods_ys.hos_clientadmissionip hai
ON hai.id = hpi.adminid
AND hai.inhosno = ie.imrn
WHERE
oi.goods_id IS NOT NULL
AND COALESCE(dip.deleted,
     0) = 0
AND COALESCE(hpi.deleted,
     0) = 0
AND COALESCE(hai.deleted,
     0) = 0
AND hpi.isnew = 1
ORDER BY
m.CLI_ORDER_ITEM_ID,
hpi.date DESC NULLS LAST
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_02_item_key ON tmp.tmp_pharm_qctag_inp_aud_02_item(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_01_base
(
CLI_ORDER_ITEM_ID numeric(19,
     0),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
PRESCRIBED_AT timestamp,
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
CS_TYPE_CODE varchar(64),
INFUSION_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
ABX_PROPHY_AT timestamp,
ORDER_STATUS varchar(64),
PHARMACIST varchar(128),
AUDIT_AT timestamp,
AUDITED_FLAG varchar(8),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_01_base
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
PRESCRIBED_AT,
DOCTOR_CODE,
DOCTOR_NAME,
DEPT_CODE,
DEPT_NAME,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
CS_TYPE_CODE,
INFUSION_FLAG,
AB_LEVEL_CODE,
ABX_PROPHY_AT,
ORDER_STATUS,
PHARMACIST,
AUDIT_AT,
AUDITED_FLAG,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
v.CLI_ORDER_ID AS CLI_ORDER_ID,
v.ENCOUNTER_ID AS ENCOUNTER_ID,
v.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
v.PERSON_ID AS PERSON_ID,
v.FULL_NAME AS FULL_NAME,
v.BIRTH_DATE AS BIRTH_DATE,
v.GENDER_CODE AS GENDER_CODE,
v.PRESCRIBED_AT AS PRESCRIBED_AT,
v.DOCTOR_CODE AS DOCTOR_CODE,
v.DOCTOR_NAME AS DOCTOR_NAME,
v.DEPT_CODE AS DEPT_CODE,
v.DEPT_NAME AS DEPT_NAME,
v.DRUG_CODE AS DRUG_CODE,
v.DRUG_NO AS DRUG_NO,
v.DRUG_NAME AS DRUG_NAME,
v.CS_TYPE_CODE AS CS_TYPE_CODE,
v.INFUSION_FLAG AS INFUSION_FLAG,
v.AB_LEVEL_CODE AS AB_LEVEL_CODE,
v.ABX_PROPHY_AT AS ABX_PROPHY_AT,
v.ORDER_STATUS AS ORDER_STATUS,
v.PHARMACIST AS PHARMACIST,
v.AUDIT_AT AS AUDIT_AT,
v.AUDITED_FLAG AS AUDITED_FLAG,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
v.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_aud_main m
INNER JOIN tmp.tmp_pharm_qctag_inp_aud_02_item v
ON v.KEY_ID = m.CLI_ORDER_ITEM_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_01_base_key ON tmp.tmp_pharm_qctag_inp_aud_01_base(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_inp_aud_99_final
(
CLI_ORDER_ITEM_ID varchar(64),
CLI_ORDER_ID varchar(64),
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
PRESCRIBED_AT timestamp,
RECIPE_DOC_BY varchar(64),
RECIPE_DOC_BY_NO varchar(64),
RECIPE_DOC_BY_NAME varchar(128),
RECIPE_DEPT_ID varchar(64),
RECIPE_DEPT_NO varchar(32),
RECIPE_DEPT_NAME varchar(64),
AUDIT_BY varchar(64),
AUDIT_BY_NO varchar(64),
AUDIT_BY_NAME varchar(128),
AUDIT_AT timestamp,
STAT_DATE timestamp,
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
MEDICINE_ID varchar(64),
MEDICINE_PRIMARY_NO varchar(64),
MEDICINE_NAME varchar(128),
PRE_CHARGE_AUDIT_FLAG varchar(8),
ABX_PROPHY_FLAG varchar(8),
ABX_PROPHY_HOURS numeric(9,
    2),
INFUSION_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_aud_99_final
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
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
PRESCRIBED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
AUDIT_BY,
AUDIT_BY_NO,
AUDIT_BY_NAME,
AUDIT_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
PRE_CHARGE_AUDIT_FLAG,
ABX_PROPHY_FLAG,
ABX_PROPHY_HOURS,
INFUSION_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT
)
SELECT
CAST(b.CLI_ORDER_ITEM_ID AS VARCHAR) AS CLI_ORDER_ITEM_ID,
b.CLI_ORDER_ID AS CLI_ORDER_ID,
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.BIRTH_DATE AS BIRTH_DATE,
b.GENDER_CODE AS GENDER_CODE,
gd_vs.value_no AS GENDER_NO,
gd_vs.value_desc AS GENDER_NAME,
b.PRESCRIBED_AT AS PRESCRIBED_AT,
b.DOCTOR_CODE AS RECIPE_DOC_BY,
b.DOCTOR_CODE AS RECIPE_DOC_BY_NO,
b.DOCTOR_NAME AS RECIPE_DOC_BY_NAME,
b.DEPT_CODE AS RECIPE_DEPT_ID,
b.DEPT_CODE AS RECIPE_DEPT_NO,
b.DEPT_NAME AS RECIPE_DEPT_NAME,
b.PHARMACIST AS AUDIT_BY,
b.PHARMACIST AS AUDIT_BY_NO,
b.PHARMACIST AS AUDIT_BY_NAME,
b.AUDIT_AT AS AUDIT_AT,
b.PRESCRIBED_AT AS STAT_DATE,
b.CS_TYPE_CODE AS MED_TYPE_CODE,
b.CS_TYPE_CODE AS MED_TYPE_NO,
COALESCE(mt_vs.value_desc,
     b.CS_TYPE_CODE) AS MED_TYPE_NAME,
b.DRUG_CODE AS MEDICINE_ID,
b.DRUG_NO AS MEDICINE_PRIMARY_NO,
b.DRUG_NAME AS MEDICINE_NAME,
b.AUDITED_FLAG AS PRE_CHARGE_AUDIT_FLAG,
CASE 
WHEN b.ABX_PROPHY_AT IS NOT NULL 
AND COALESCE(b.AB_LEVEL_CODE,
     '') <> '263885' 
THEN '98175' 
ELSE '98176' 
END AS ABX_PROPHY_FLAG,
CASE 
WHEN b.ABX_PROPHY_AT IS NOT NULL 
AND b.PRESCRIBED_AT IS NOT NULL 
THEN ROUND((EXTRACT(EPOCH 
FROM (b.PRESCRIBED_AT - b.ABX_PROPHY_AT)) / 3600.0)::numeric,
     2) 
ELSE CAST(0 AS numeric(9,
     2)) 
END AS ABX_PROPHY_HOURS,
b.INFUSION_FLAG AS INFUSION_FLAG,
b.ORDER_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_aud_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set mt_vs
ON CAST(b.CS_TYPE_CODE AS VARCHAR) = mt_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_inp_aud_99_final_key ON tmp.tmp_pharm_qctag_inp_aud_99_final(CLI_ORDER_ITEM_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_INP_AUD t
USING tmp.tmp_pharm_qctag_inp_aud_99_final f
WHERE
t.CLI_ORDER_ITEM_ID = f.CLI_ORDER_ITEM_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_INP_AUD
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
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
PRESCRIBED_AT,
RECIPE_DOC_BY,
RECIPE_DOC_BY_NO,
RECIPE_DOC_BY_NAME,
RECIPE_DEPT_ID,
RECIPE_DEPT_NO,
RECIPE_DEPT_NAME,
AUDIT_BY,
AUDIT_BY_NO,
AUDIT_BY_NAME,
AUDIT_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
PRE_CHARGE_AUDIT_FLAG,
ABX_PROPHY_FLAG,
ABX_PROPHY_HOURS,
INFUSION_FLAG,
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
f.CLI_ORDER_ITEM_ID,
f.CLI_ORDER_ID,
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
f.PRESCRIBED_AT,
f.RECIPE_DOC_BY,
f.RECIPE_DOC_BY_NO,
f.RECIPE_DOC_BY_NAME,
f.RECIPE_DEPT_ID,
f.RECIPE_DEPT_NO,
f.RECIPE_DEPT_NAME,
f.AUDIT_BY,
f.AUDIT_BY_NO,
f.AUDIT_BY_NAME,
f.AUDIT_AT,
f.STAT_DATE,
f.MED_TYPE_CODE,
f.MED_TYPE_NO,
f.MED_TYPE_NAME,
f.MEDICINE_ID,
f.MEDICINE_PRIMARY_NO,
f.MEDICINE_NAME,
f.PRE_CHARGE_AUDIT_FLAG,
f.ABX_PROPHY_FLAG,
f.ABX_PROPHY_HOURS,
f.INFUSION_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
clock_timestamp() AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_pharm_qctag_inp_aud_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_02_item;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_aud_main;
```

