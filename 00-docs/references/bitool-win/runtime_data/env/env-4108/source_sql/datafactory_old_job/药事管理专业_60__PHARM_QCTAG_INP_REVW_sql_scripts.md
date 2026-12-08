# 作业: 药事管理专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job502861071733221379 - PHARM_QCTAG_INP_REVW_60)

目标表：PUBLIC.PHARM_QCTAG_INP_REVW


```sql
-- ============================================================
-- PHARM_QCTAG_INP_REVW 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_REVW（主键: ENCOUNTER_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_main;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_main
(
ENCOUNTER_ID numeric(19,
     0),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_main
(
ENCOUNTER_ID,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_ys.hos_dpcontentdetail_ip d
ON CAST(d.admno AS VARCHAR) = CAST(ie.ENCOUNTER_ID AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND COALESCE(d.lake_del_flag,
     0) = 0
AND d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_ys.hos_dpstat st
ON CAST(st.admno AS VARCHAR)  = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND COALESCE(st.lake_del_flag,
     0) = 0
AND st.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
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
INNER JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND (
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR cli.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
ie.encounter_id AS ENCOUNTER_ID,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set emr
ON emr.encounter_id = ie.encounter_id
AND emr.hospital_soid = ie.hospital_soid
AND emr.is_del = 0
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND emr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_main_key ON tmp.tmp_pharm_qctag_inp_revw_main(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_rev;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_02_rev
(
KEY_ID numeric(19,
     0),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
KEY_DRUG_FLAG varchar(8),
KEY_DRUG_REVIEWED_FLAG varchar(8),
KEY_DRUG_RSBL_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_02_rev
(
KEY_ID,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_FLAG,
KEY_DRUG_REVIEWED_FLAG,
KEY_DRUG_RSBL_FLAG
)
SELECT
m.ENCOUNTER_ID AS KEY_ID,
CASE 
WHEN SUM(
CASE 
WHEN st.blresult IS NOT NULL 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS REVIEWED_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN CAST(st.blresult AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS REASONABLE_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%' 
AND st.blresult IS NOT NULL 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_REVIEWED_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN dm.name LIKE '%重点监控药品%'
AND CAST(st.blresult AS VARCHAR) = '1' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS KEY_DRUG_RSBL_FLAG
FROM tmp.tmp_pharm_qctag_inp_revw_main m
LEFT JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID
AND ie.is_del = 0
LEFT JOIN ods_ys.hos_dpcontentdetail_ip d
ON d.admno = ie.imrn
LEFT JOIN ods_ys.hos_dpstat st
ON st.admno = d.admno
AND st.drugcode = d.drugcode
LEFT JOIN ods_ys.hos_rndrugattr ra
ON ra.drugcode = d.drugcode
LEFT JOIN ods_ys.hos_drugattrmain dm
ON dm.id = ra.drugattrid
WHERE
COALESCE(d.lake_del_flag,
     0) = 0
AND COALESCE(st.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_02_rev_key ON tmp.tmp_pharm_qctag_inp_revw_02_rev(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_drg;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_02_drg
(
KEY_ID numeric(19,
     0),
DRUG_USE_FLAG varchar(8),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_02_drg
(
KEY_ID,
DRUG_USE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG
)
SELECT
m.ENCOUNTER_ID AS KEY_ID,
CASE 
WHEN SUM(
CASE 
WHEN oi.cli_order_item_id IS NOT NULL 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS DRUG_USE_FLAG,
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
END) > 0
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
END) > 0
THEN '98175' 
ELSE '98176' 
END AS IVPUMP_FLAG,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(CAST(oi.antibactrl_level_code AS VARCHAR),
     '') <> '263885'
AND COALESCE(CAST(oi.antibactrl_level_code AS VARCHAR),
     '') <> ''
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS AB_FLAG
FROM tmp.tmp_pharm_qctag_inp_revw_main m
LEFT JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = m.ENCOUNTER_ID
AND oi.is_del = 0
AND oi.goods_id IS NOT NULL
LEFT JOIN ods_win60.inp_cli_order cli
ON cli.cli_order_id = oi.cli_order_id
AND cli.hospital_soid = oi.hospital_soid
AND cli.is_del = 0
LEFT JOIN ods_win60.medication_dosage_route route
ON route.medication_dosage_route_id = oi.dosage_route_code
AND route.hospital_soid = oi.hospital_soid
AND route.is_del = 0
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_02_drg_key ON tmp.tmp_pharm_qctag_inp_revw_02_drg(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_care;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_02_care
(
KEY_ID numeric(19,
     0),
PHARM_CARE_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_02_care
(
KEY_ID,
PHARM_CARE_FLAG
)
SELECT
m.ENCOUNTER_ID AS KEY_ID,
CASE 
WHEN SUM(
CASE 
WHEN emr.inp_emr_set_title ~ '药学' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS PHARM_CARE_FLAG
FROM tmp.tmp_pharm_qctag_inp_revw_main m
LEFT JOIN ods_win60.inpatient_emr_set emr
ON emr.encounter_id = m.ENCOUNTER_ID
AND emr.is_del = 0
GROUP BY
m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_02_care_key ON tmp.tmp_pharm_qctag_inp_revw_02_care(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_01_base
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_TYPE_CODE varchar(64),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
DEPT_CODE varchar(64),
DEPT_NAME varchar(128),
DOCTOR_CODE varchar(64),
DOCTOR_NAME varchar(128),
DISCHARGE_AT timestamp,
MRN varchar(24),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
KEY_DRUG_FLAG varchar(8),
KEY_DRUG_REVIEWED_FLAG varchar(8),
KEY_DRUG_RSBL_FLAG varchar(8),
DRUG_USE_FLAG varchar(8),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8),
PHARM_CARE_FLAG varchar(8),
ORDER_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_01_base
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
DEPT_CODE,
DEPT_NAME,
DOCTOR_CODE,
DOCTOR_NAME,
DISCHARGE_AT,
MRN,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_FLAG,
KEY_DRUG_REVIEWED_FLAG,
KEY_DRUG_RSBL_FLAG,
DRUG_USE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG,
PHARM_CARE_FLAG,
ORDER_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_CODE,
dept.org_name AS DEPT_NAME,
CAST(ie.discharged_from_hosp_by AS VARCHAR) AS DOCTOR_CODE,
doc.employee_name AS DOCTOR_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
ie.imrn AS MRN,
r.REVIEWED_FLAG AS REVIEWED_FLAG,
r.REASONABLE_FLAG AS REASONABLE_FLAG,
r.KEY_DRUG_FLAG AS KEY_DRUG_FLAG,
r.KEY_DRUG_REVIEWED_FLAG AS KEY_DRUG_REVIEWED_FLAG,
r.KEY_DRUG_RSBL_FLAG AS KEY_DRUG_RSBL_FLAG,
g.DRUG_USE_FLAG AS DRUG_USE_FLAG,
g.IVF_FLAG AS IVF_FLAG,
g.IVPUMP_FLAG AS IVPUMP_FLAG,
g.AB_FLAG AS AB_FLAG,
c.PHARM_CARE_FLAG AS PHARM_CARE_FLAG,
CAST(ie.inpatient_status AS VARCHAR) AS ORDER_STATUS,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
ie.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_revw_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.ENCOUNTER_ID
AND ie.is_del = 0
LEFT JOIN ods_win60.organization dept
ON dept.org_id = ie.current_dept_id
AND dept.hospital_soid = ie.hospital_soid
AND dept.is_del = 0
LEFT JOIN ods_win60.employee_info doc
ON doc.employee_id = ie.discharged_from_hosp_by
AND doc.hospital_soid = ie.hospital_soid
AND doc.is_del = 0
LEFT JOIN tmp.tmp_pharm_qctag_inp_revw_02_rev r
ON r.KEY_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_pharm_qctag_inp_revw_02_drg g
ON g.KEY_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_pharm_qctag_inp_revw_02_care c
ON c.KEY_ID = m.ENCOUNTER_ID
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_01_base_key ON tmp.tmp_pharm_qctag_inp_revw_01_base(ENCOUNTER_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_inp_revw_99_final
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
DOCTOR_ID varchar(64),
DOCTOR_NO varchar(64),
DOCTOR_NAME varchar(128),
DISCHARGE_AT timestamp,
STAT_DATE timestamp,
MRN varchar(24),
DRUG_USE_FLAG varchar(8),
REVIEWED_FLAG varchar(8),
REASONABLE_FLAG varchar(8),
KEY_DRUG_MON_FLAG varchar(8),
KEY_DRUG_REVW_FLAG varchar(8),
KEY_DRUG_RSBL_FLAG varchar(8),
PHARM_CARE_FLAG varchar(8),
IVF_FLAG varchar(8),
IVPUMP_FLAG varchar(8),
AB_FLAG varchar(8),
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
INSERT INTO tmp.tmp_pharm_qctag_inp_revw_99_final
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
DOCTOR_ID,
DOCTOR_NO,
DOCTOR_NAME,
DISCHARGE_AT,
STAT_DATE,
MRN,
DRUG_USE_FLAG,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_MON_FLAG,
KEY_DRUG_REVW_FLAG,
KEY_DRUG_RSBL_FLAG,
PHARM_CARE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG,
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
b.DEPT_CODE AS DEPT_ID,
b.DEPT_CODE AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.DOCTOR_CODE AS DOCTOR_ID,
b.DOCTOR_CODE AS DOCTOR_NO,
b.DOCTOR_NAME AS DOCTOR_NAME,
b.DISCHARGE_AT AS DISCHARGE_AT,
CAST(b.DISCHARGE_AT AS date) AS STAT_DATE,
b.MRN AS MRN,
b.DRUG_USE_FLAG AS DRUG_USE_FLAG,
b.REVIEWED_FLAG AS REVIEWED_FLAG,
b.REASONABLE_FLAG AS REASONABLE_FLAG,
b.KEY_DRUG_FLAG AS KEY_DRUG_MON_FLAG,
b.KEY_DRUG_REVIEWED_FLAG AS KEY_DRUG_REVW_FLAG,
b.KEY_DRUG_RSBL_FLAG AS KEY_DRUG_RSBL_FLAG,
b.PHARM_CARE_FLAG AS PHARM_CARE_FLAG,
b.IVF_FLAG AS IVF_FLAG,
b.IVPUMP_FLAG AS IVPUMP_FLAG,
b.AB_FLAG AS AB_FLAG,
b.ORDER_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_inp_revw_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_inp_revw_99_final_key ON tmp.tmp_pharm_qctag_inp_revw_99_final(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_INP_REVW t
USING tmp.tmp_pharm_qctag_inp_revw_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_INP_REVW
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
DOCTOR_ID,
DOCTOR_NO,
DOCTOR_NAME,
DISCHARGE_AT,
STAT_DATE,
MRN,
DRUG_USE_FLAG,
REVIEWED_FLAG,
REASONABLE_FLAG,
KEY_DRUG_MON_FLAG,
KEY_DRUG_REVW_FLAG,
KEY_DRUG_RSBL_FLAG,
PHARM_CARE_FLAG,
IVF_FLAG,
IVPUMP_FLAG,
AB_FLAG,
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
f.DOCTOR_ID,
f.DOCTOR_NO,
f.DOCTOR_NAME,
f.DISCHARGE_AT,
f.STAT_DATE,
f.MRN,
f.DRUG_USE_FLAG,
f.REVIEWED_FLAG,
f.REASONABLE_FLAG,
f.KEY_DRUG_MON_FLAG,
f.KEY_DRUG_REVW_FLAG,
f.KEY_DRUG_RSBL_FLAG,
f.PHARM_CARE_FLAG,
f.IVF_FLAG,
f.IVPUMP_FLAG,
f.AB_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT ,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
clock_timestamp() AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_pharm_qctag_inp_revw_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_rev;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_drg;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_care;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_inp_revw_main;
```

