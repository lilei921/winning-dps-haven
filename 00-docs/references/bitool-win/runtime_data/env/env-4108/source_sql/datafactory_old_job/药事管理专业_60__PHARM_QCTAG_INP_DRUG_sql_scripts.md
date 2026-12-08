# 作业: 药事管理专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job533527383355392 - PHARM_QCTAG_INP_DRUG_60)

目标表：PUBLIC.PHARM_QCTAG_INP_DRUG


```sql
-- ============================================================
-- PHARM_QCTAG_INP_DRUG 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_DRUG（主键: CLI_ORDER_ITEM_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_main;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_main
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
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_main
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
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_main_key ON tmp.tmp_pharm_qctag_inp_drug_main(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_item;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_02_item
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
DISPENSED_AT timestamp,
CS_TYPE_CODE varchar(64),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
DRUG_SPEC varchar(128),
DOSAGE_ROUTE_CODE varchar(64),
DOSE numeric(16,
     4),
DOSE_UNIT_CODE varchar(64),
QTY numeric(16,
     4),
DDD_VALUE numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
ROUTE_TYPE_CODE varchar(64),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
AB_LEVEL_CODE_MD varchar(64),
KEY_DRUG_FLAG varchar(8),
ORDER_STATUS varchar(64),
LAKE_MODIFIED_AT timestamp
);
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_02_item
(
KEY_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
DISPENSED_AT,
CS_TYPE_CODE,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
DRUG_SPEC,
DOSAGE_ROUTE_CODE,
DOSE,
DOSE_UNIT_CODE,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
ROUTE_TYPE_CODE,
IVF_FLAG,
IVPUMP_FLAG,
AB_LEVEL_CODE,
AB_LEVEL_CODE_MD,
KEY_DRUG_FLAG,
ORDER_STATUS,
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
cli.start_at AS DISPENSED_AT,
CAST(oi.cs_type_code AS VARCHAR) AS CS_TYPE_CODE,
oi.cs_id AS DRUG_CODE,
oi.cs_no AS DRUG_NO,
oi.cs_name AS DRUG_NAME,
oi.goods_spec AS DRUG_SPEC,
CAST(oi.dosage_route_code AS VARCHAR) AS DOSAGE_ROUTE_CODE,
oi.dose AS DOSE,
CAST(oi.dose_unit_code AS VARCHAR) AS DOSE_UNIT_CODE,
oi.prescribed_qty AS QTY,
md.ddd_value AS DDD_VALUE,
CAST(md.ddd_unit_code AS VARCHAR) AS DDD_UNIT_CODE,
CAST(route.dosage_route_type_code AS VARCHAR) AS ROUTE_TYPE_CODE,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(CAST(route.dosage_route_type_code AS VARCHAR),
     '') IN ('253637',
     '253638')
OR COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)'
THEN 1 
ELSE 0 
END) OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) > 0
THEN '98175' 
ELSE '98176' 
END AS IVF_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(cli.drip_rate,
     0) > 0 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) > 0
THEN '98175' 
ELSE '98176' 
END AS IVPUMP_FLAG,
CAST(oi.antibactrl_level_code AS VARCHAR) AS AB_LEVEL_CODE,
CAST(md.antibactrl_level_code AS VARCHAR) AS AB_LEVEL_CODE_MD,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%' 
THEN 1 
ELSE 0 
END)
OVER (PARTITION BY m.CLI_ORDER_ITEM_ID) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_FLAG,
CAST(cli.cli_order_status AS VARCHAR) AS ORDER_STATUS,
GREATEST(oi.lake_modified_at,
     cli.lake_modified_at) AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_drug_main m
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
LEFT JOIN ods_win60.medicine med
ON med.cs_id = oi.cs_id
AND med.hospital_soid = oi.hospital_soid
AND med.is_del = 0
LEFT JOIN ods_win60.medicine_detail md
ON md.medicine_id = med.medicine_id
AND md.hospital_soid = oi.hospital_soid
AND md.is_del = 0
LEFT JOIN ods_win60.medication_dosage_route route
ON route.medication_dosage_route_id = oi.dosage_route_code
AND route.hospital_soid = oi.hospital_soid
AND route.is_del = 0
LEFT JOIN ods_ys.hos_rndrugattr ra
ON ra.drugname = oi.cs_name
LEFT JOIN ods_ys.hos_drugattrmain dm
ON dm.id = ra.drugattrid
WHERE
oi.goods_id IS NOT NULL
AND COALESCE(CAST(oi.dosage_route_code AS VARCHAR),
     '') <> '98440'
ORDER BY
m.CLI_ORDER_ITEM_ID,
(md.ddd_value IS NULL),
md.ddd_value DESC
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_02_item_key ON tmp.tmp_pharm_qctag_inp_drug_02_item(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_iv;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_02_iv
(
KEY_ID numeric(19,
     0),
IV_BY_DICT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_02_iv
(
KEY_ID,
IV_BY_DICT_FLAG
)
SELECT DISTINCT ON (m.CLI_ORDER_ITEM_ID)
m.CLI_ORDER_ITEM_ID AS KEY_ID,
CASE 
WHEN EXISTS (
SELECT 1
FROM public.value_set iv
WHERE CAST(oi.dosage_route_code AS VARCHAR) = iv.value_id
AND iv.code_system_id = '97829'
AND iv.value_desc LIKE '%静脉%'
) 
THEN '98175' 
ELSE '98176' 
END AS IV_BY_DICT_FLAG
FROM tmp.tmp_pharm_qctag_inp_drug_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_item_id = m.CLI_ORDER_ITEM_ID
AND oi.is_del = 0
ORDER BY
m.CLI_ORDER_ITEM_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_02_iv_key ON tmp.tmp_pharm_qctag_inp_drug_02_iv(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_01_base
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
DISPENSED_AT timestamp,
CS_TYPE_CODE varchar(64),
DRUG_CODE varchar(64),
DRUG_NO varchar(64),
DRUG_NAME varchar(128),
DRUG_SPEC varchar(128),
DOSAGE_ROUTE_CODE varchar(64),
DOSE numeric(16,
     4),
DOSE_UNIT_CODE varchar(64),
QTY numeric(16,
     4),
DDD_VALUE numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
ROUTE_TYPE_CODE varchar(64),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_LEVEL_CODE varchar(64),
AB_LEVEL_CODE_MD varchar(64),
KEY_DRUG_FLAG varchar(8),
ORDER_STATUS varchar(64),
IV_BY_DICT_FLAG varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_01_base
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
DISPENSED_AT,
CS_TYPE_CODE,
DRUG_CODE,
DRUG_NO,
DRUG_NAME,
DRUG_SPEC,
DOSAGE_ROUTE_CODE,
DOSE,
DOSE_UNIT_CODE,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
ROUTE_TYPE_CODE,
IVF_FLAG,
IVPUMP_FLAG,
AB_LEVEL_CODE,
AB_LEVEL_CODE_MD,
KEY_DRUG_FLAG,
ORDER_STATUS,
IV_BY_DICT_FLAG,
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
v.DISPENSED_AT AS DISPENSED_AT,
v.CS_TYPE_CODE AS CS_TYPE_CODE,
v.DRUG_CODE AS DRUG_CODE,
v.DRUG_NO AS DRUG_NO,
v.DRUG_NAME AS DRUG_NAME,
v.DRUG_SPEC AS DRUG_SPEC,
v.DOSAGE_ROUTE_CODE AS DOSAGE_ROUTE_CODE,
v.DOSE AS DOSE,
v.DOSE_UNIT_CODE AS DOSE_UNIT_CODE,
v.QTY AS QTY,
v.DDD_VALUE AS DDD_VALUE,
v.DDD_UNIT_CODE AS DDD_UNIT_CODE,
v.ROUTE_TYPE_CODE AS ROUTE_TYPE_CODE,
v.IVF_FLAG AS IVF_FLAG,
v.IVPUMP_FLAG AS IVPUMP_FLAG,
v.AB_LEVEL_CODE AS AB_LEVEL_CODE,
v.AB_LEVEL_CODE_MD AS AB_LEVEL_CODE_MD,
v.KEY_DRUG_FLAG AS KEY_DRUG_FLAG,
v.ORDER_STATUS AS ORDER_STATUS,
i.IV_BY_DICT_FLAG AS IV_BY_DICT_FLAG,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
v.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_drug_main m
INNER JOIN tmp.tmp_pharm_qctag_inp_drug_02_item v
ON v.KEY_ID = m.CLI_ORDER_ITEM_ID
LEFT JOIN tmp.tmp_pharm_qctag_inp_drug_02_iv i
ON i.KEY_ID = m.CLI_ORDER_ITEM_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_01_base_key ON tmp.tmp_pharm_qctag_inp_drug_01_base(CLI_ORDER_ITEM_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_inp_drug_99_final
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
MED_DISPENSED_AT timestamp,
STAT_DATE timestamp,
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
MEDICINE_ID varchar(64),
MEDICINE_PRIMARY_NO varchar(64),
MEDICINE_NAME varchar(128),
MEDICINE_SPEC varchar(128),
DOSAGE_ROUTE_ID varchar(64),
DOSAGE_ROUTE_NO varchar(64),
DOSAGE_ROUTE_NAME varchar(128),
DOSE numeric(16,
    4),
DOSE_UNIT_ID varchar(64),
DOSE_UNIT_NO varchar(64),
DOSE_UNIT_NAME varchar(128),
VOLUME_ML numeric(9,
    2),
QTY numeric(9,
    2),
DDD_VALUE numeric(16,
    4),
DDD_UNIT_CODE varchar(64),
DDD_UNIT_NO varchar(64),
DDD_UNIT_DESC varchar(128),
DDD_COUNT numeric(16,
    4),
IVF_FLAG varchar(8),
IV_ROUTE_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8),
AB_SPECIAL_FLAG varchar(8),
KEY_DRUG_MON_FLAG varchar(8),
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
INSERT INTO tmp.tmp_pharm_qctag_inp_drug_99_final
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
MED_DISPENSED_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
MEDICINE_SPEC,
DOSAGE_ROUTE_ID,
DOSAGE_ROUTE_NO,
DOSAGE_ROUTE_NAME,
DOSE,
DOSE_UNIT_ID,
DOSE_UNIT_NO,
DOSE_UNIT_NAME,
VOLUME_ML,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
IVF_FLAG,
IV_ROUTE_FLAG,
IVPUMP_FLAG,
AB_FLAG,
AB_SPECIAL_FLAG,
KEY_DRUG_MON_FLAG,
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
b.DISPENSED_AT AS MED_DISPENSED_AT,
CAST(b.DISPENSED_AT AS date) AS STAT_DATE,
b.CS_TYPE_CODE AS MED_TYPE_CODE,
b.CS_TYPE_CODE AS MED_TYPE_NO,
COALESCE(mt_vs.value_desc,
     b.CS_TYPE_CODE) AS MED_TYPE_NAME,
b.DRUG_CODE AS MEDICINE_ID,
b.DRUG_NO AS MEDICINE_PRIMARY_NO,
b.DRUG_NAME AS MEDICINE_NAME,
b.DRUG_SPEC AS MEDICINE_SPEC,
b.DOSAGE_ROUTE_CODE AS DOSAGE_ROUTE_ID,
b.DOSAGE_ROUTE_CODE AS DOSAGE_ROUTE_NO,
COALESCE(rt_vs.value_desc,
     b.DOSAGE_ROUTE_CODE) AS DOSAGE_ROUTE_NAME,
b.DOSE AS DOSE,
b.DOSE_UNIT_CODE AS DOSE_UNIT_ID,
b.DOSE_UNIT_CODE AS DOSE_UNIT_NO,
COALESCE(du_vs.value_desc,
     b.DOSE_UNIT_CODE) AS DOSE_UNIT_NAME,
CAST(0 AS numeric(9,
     2)) AS VOLUME_ML,
b.QTY AS QTY,
b.DDD_VALUE AS DDD_VALUE,
b.DDD_UNIT_CODE AS DDD_UNIT_CODE,
b.DDD_UNIT_CODE AS DDD_UNIT_NO,
COALESCE(dd_vs.value_desc,
     b.DDD_UNIT_CODE) AS DDD_UNIT_DESC,
CASE 
WHEN COALESCE(b.DDD_VALUE,
     0) > 0 
THEN ROUND(b.DOSE * b.QTY / b.DDD_VALUE,
     4) 
ELSE CAST(0 AS numeric(16,
     4)) 
END AS DDD_COUNT,
b.IVF_FLAG AS IVF_FLAG,
COALESCE(b.IV_BY_DICT_FLAG,
     '98176') AS IV_ROUTE_FLAG,
b.IVPUMP_FLAG AS IVPUMP_FLAG,
CASE 
WHEN COALESCE(b.AB_LEVEL_CODE,
     b.AB_LEVEL_CODE_MD) <> '263885' 
THEN '98175' 
ELSE '98176' 
END AS AB_FLAG,
CASE 
WHEN COALESCE(NULLIF(b.AB_LEVEL_CODE,
     ''),
     NULLIF(b.AB_LEVEL_CODE_MD,
     ''),
     '') IN ('399632529',
     '399632530',
     '138401') 
THEN '98175' 
ELSE '98176' 
END AS AB_SPECIAL_FLAG,
b.KEY_DRUG_FLAG AS KEY_DRUG_MON_FLAG,
b.ORDER_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_drug_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set mt_vs
ON CAST(b.CS_TYPE_CODE AS VARCHAR) = mt_vs.value_id
LEFT JOIN public.value_set rt_vs
ON CAST(b.DOSAGE_ROUTE_CODE AS VARCHAR) = rt_vs.value_id
LEFT JOIN public.value_set du_vs
ON CAST(b.DOSE_UNIT_CODE AS VARCHAR) = du_vs.value_id
LEFT JOIN public.value_set dd_vs
ON CAST(b.DDD_UNIT_CODE AS VARCHAR) = dd_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_inp_drug_99_final_key ON tmp.tmp_pharm_qctag_inp_drug_99_final(CLI_ORDER_ITEM_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_INP_DRUG t
USING tmp.tmp_pharm_qctag_inp_drug_99_final f
WHERE
t.CLI_ORDER_ITEM_ID = f.CLI_ORDER_ITEM_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_INP_DRUG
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
MED_DISPENSED_AT,
STAT_DATE,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
MEDICINE_SPEC,
DOSAGE_ROUTE_ID,
DOSAGE_ROUTE_NO,
DOSAGE_ROUTE_NAME,
DOSE,
DOSE_UNIT_ID,
DOSE_UNIT_NO,
DOSE_UNIT_NAME,
VOLUME_ML,
QTY,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
IVF_FLAG,
IV_ROUTE_FLAG,
IVPUMP_FLAG,
AB_FLAG,
AB_SPECIAL_FLAG,
KEY_DRUG_MON_FLAG,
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
f.MED_DISPENSED_AT,
f.STAT_DATE,
f.MED_TYPE_CODE,
f.MED_TYPE_NO,
f.MED_TYPE_NAME,
f.MEDICINE_ID,
f.MEDICINE_PRIMARY_NO,
f.MEDICINE_NAME,
f.MEDICINE_SPEC,
f.DOSAGE_ROUTE_ID,
f.DOSAGE_ROUTE_NO,
f.DOSAGE_ROUTE_NAME,
f.DOSE,
f.DOSE_UNIT_ID,
f.DOSE_UNIT_NO,
f.DOSE_UNIT_NAME,
f.VOLUME_ML,
f.QTY,
f.DDD_VALUE,
f.DDD_UNIT_CODE,
f.DDD_UNIT_NO,
f.DDD_UNIT_DESC,
f.DDD_COUNT,
f.IVF_FLAG,
f.IV_ROUTE_FLAG,
f.IVPUMP_FLAG,
f.AB_FLAG,
f.AB_SPECIAL_FLAG,
f.KEY_DRUG_MON_FLAG,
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
FROM tmp.tmp_pharm_qctag_inp_drug_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_item;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_iv;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_drug_main;
```

