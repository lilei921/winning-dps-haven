# 作业: 药事管理专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503634627555485698 - PHARM_QCTAG_PAT_REC_60)

目标表：PUBLIC.PHARM_QCTAG_PAT_REC


```sql
-- ============================================================
-- PHARM_QCTAG_PAT_REC 药事管理专业 60 版 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_PAT_REC（主键: PHARM_PAT_REC_ID,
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
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_main;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_main
(
KEY_ID numeric(19,
     0),
CENSUS_DATE date,
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64)
);
-- 主临时表增量捕获分段（每段一个业务表为主，段内 
OR；维度表不参与增量）
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_main
(
KEY_ID,
CENSUS_DATE,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID
)
SELECT DISTINCT
ie.encounter_id AS KEY_ID,
CAST(gs.census_date AS DATE) AS CENSUS_DATE,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
CROSS 
JOIN LATERAL generate_series(
CAST(COALESCE(ie.admitted_to_ward_at,
     ie.admitted_at) AS DATE),
CAST(COALESCE(ie.discharged_from_hospital_at,
     CURRENT_TIMESTAMP) AS DATE),
INTERVAL '1 day'
) gs(census_date)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS KEY_ID,
CAST(gs.census_date AS DATE) AS CENSUS_DATE,
CAST(org.id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(org.code AS VARCHAR) AS HOSPITAL_AREA_NO,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_bed_trace bt
ON bt.encounter_id = ie.encounter_id
AND bt.hospital_soid = ie.hospital_soid
AND bt.is_del = 0
CROSS 
JOIN LATERAL generate_series(
CAST(bt.start_at AS DATE),
CAST(COALESCE(bt.end_at,
     ie.discharged_from_hospital_at,
     CURRENT_TIMESTAMP) AS DATE),
INTERVAL '1 day'
) gs(census_date)
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.is_del = 0
AND bt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id AS KEY_ID,
CAST(oi.created_at AS DATE) AS CENSUS_DATE,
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
AND oi.goods_id IS NOT NULL
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_main_key ON tmp.tmp_pharm_qctag_pat_rec_main(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_bt;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_02_bt
(
KEY_ID numeric(19,
     0),
CENSUS_DATE date,
WARD_ID varchar(64),
WARD_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NAME varchar(128),
BED_ID varchar(64)
);
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_02_bt
(
KEY_ID,
CENSUS_DATE,
WARD_ID,
WARD_NAME,
DEPT_ID,
DEPT_NAME,
BED_ID
)
SELECT DISTINCT ON (m.KEY_ID,
     m.CENSUS_DATE)
m.KEY_ID AS KEY_ID,
m.CENSUS_DATE AS CENSUS_DATE,
CAST(bt.ward_id AS VARCHAR) AS WARD_ID,
wd.org_name AS WARD_NAME,
CAST(bt.dept_id AS VARCHAR) AS DEPT_ID,
dp.org_name AS DEPT_NAME,
CAST(bt.bed_service_id AS VARCHAR) AS BED_ID
FROM tmp.tmp_pharm_qctag_pat_rec_main m
INNER JOIN ods_win60.inpat_bed_trace bt
ON bt.encounter_id = m.KEY_ID
AND bt.is_del = 0
LEFT JOIN ods_win60.organization wd
ON wd.org_id = bt.ward_id
AND wd.is_del = 0
LEFT JOIN ods_win60.organization dp
ON dp.org_id = bt.dept_id
AND dp.is_del = 0
WHERE
COALESCE(bt.lake_del_flag,
     0) = 0
AND CAST(bt.start_at AS DATE) <= m.CENSUS_DATE
AND m.CENSUS_DATE <= CAST(COALESCE(bt.end_at,
     CURRENT_TIMESTAMP) AS DATE)
ORDER BY
m.KEY_ID,
m.CENSUS_DATE,
bt.start_at DESC
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_02_bt_key ON tmp.tmp_pharm_qctag_pat_rec_02_bt(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_drug;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_02_drug
(
KEY_ID numeric(19,
     0),
CENSUS_DATE date,
DDD_COUNT numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
IVF_FLAG varchar(8)
);
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_02_drug
(
KEY_ID,
CENSUS_DATE,
DDD_COUNT,
DDD_UNIT_CODE,
IVF_FLAG
)
SELECT
m.KEY_ID AS KEY_ID,
m.CENSUS_DATE AS CENSUS_DATE,
ROUND(SUM(
CASE 
WHEN COALESCE(md.ddd_value,
     0) > 0
THEN oi.dose * oi.prescribed_qty / md.ddd_value
ELSE 0 
END),
     4) AS DDD_COUNT,
MAX(CAST(md.ddd_unit_code AS VARCHAR)) AS DDD_UNIT_CODE,
CASE 
WHEN SUM(
CASE 
WHEN COALESCE(oi.order_item_content,
     '') ~ '(输液|静脉)' 
THEN 1 
ELSE 0 
END) > 0
THEN '98175' 
ELSE '98176' 
END AS IVF_FLAG
FROM tmp.tmp_pharm_qctag_pat_rec_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = m.KEY_ID
AND oi.is_del = 0
AND oi.goods_id IS NOT NULL
AND oi.created_at >= m.CENSUS_DATE
AND oi.created_at < m.CENSUS_DATE + INTERVAL '1 day'
LEFT JOIN ods_win60.medicine med
ON med.cs_id = oi.cs_id
AND med.hospital_soid = oi.hospital_soid
AND med.is_del = 0
LEFT JOIN ods_win60.medicine_detail md
ON md.medicine_id = med.medicine_id
AND md.hospital_soid = oi.hospital_soid
AND md.is_del = 0
GROUP BY
m.KEY_ID,
m.CENSUS_DATE
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_02_drug_key ON tmp.tmp_pharm_qctag_pat_rec_02_drug(KEY_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_01_base;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_01_base
(
PHARM_PAT_REC_ID varchar(64),
ENCOUNTER_ID numeric(19,
     0),
PERSON_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
FULL_NAME varchar(128),
BIRTH_DATE date,
GENDER_CODE varchar(64),
CENSUS_DATE date,
WARD_ID varchar(64),
WARD_NAME varchar(128),
DEPT_ID varchar(64),
DEPT_NAME varchar(128),
BED_ID varchar(64),
BED_NO varchar(64),
ATTENDING_DOC_ID varchar(64),
ATTENDING_DOC_NAME varchar(128),
NEWBORN_FLAG varchar(8),
ADMITTED_FLAG varchar(8),
ADMITTED_TO_WARD_FLAG varchar(8),
DISCHARGE_FLAG varchar(8),
IVF_FLAG varchar(8),
DDD_COUNT numeric(16,
     4),
DDD_UNIT_CODE varchar(64),
INPATIENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
LAKE_MODIFIED_AT timestamp
);
-- 1:1 组装（明细已在 _02_* 收敛，此处不压明细）
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_01_base
(
PHARM_PAT_REC_ID,
ENCOUNTER_ID,
PERSON_ID,
ENCOUNTER_TYPE_CODE,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CENSUS_DATE,
WARD_ID,
WARD_NAME,
DEPT_ID,
DEPT_NAME,
BED_ID,
BED_NO,
ATTENDING_DOC_ID,
ATTENDING_DOC_NAME,
NEWBORN_FLAG,
ADMITTED_FLAG,
ADMITTED_TO_WARD_FLAG,
DISCHARGE_FLAG,
IVF_FLAG,
DDD_COUNT,
DDD_UNIT_CODE,
INPATIENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
LAKE_MODIFIED_AT
)
SELECT
CAST(CAST(m.KEY_ID AS VARCHAR) || '_' || TO_CHAR(m.CENSUS_DATE,
     'YYYYMMDD') AS VARCHAR(64)) AS PHARM_PAT_REC_ID,
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
m.CENSUS_DATE AS CENSUS_DATE,
b.WARD_ID AS WARD_ID,
b.WARD_NAME AS WARD_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_NAME AS DEPT_NAME,
b.BED_ID AS BED_ID,
CAST(ie.bed_no AS VARCHAR) AS BED_NO,
CAST(c.employee_id AS VARCHAR) AS ATTENDING_DOC_ID,
doc.employee_name AS ATTENDING_DOC_NAME,
CASE 
WHEN ie.mother_encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS NEWBORN_FLAG,
CASE 
WHEN m.CENSUS_DATE = CAST(ie.admitted_at AS DATE) 
THEN '98175' 
ELSE '98176' 
END AS ADMITTED_FLAG,
CASE 
WHEN m.CENSUS_DATE = CAST(ie.admitted_to_ward_at AS DATE) 
THEN '98175' 
ELSE '98176' 
END AS ADMITTED_TO_WARD_FLAG,
CASE 
WHEN m.CENSUS_DATE = CAST(ie.discharged_from_hospital_at AS DATE) 
THEN '98175' 
ELSE '98176' 
END AS DISCHARGE_FLAG,
COALESCE(g.IVF_FLAG,
     '98176') AS IVF_FLAG,
COALESCE(g.DDD_COUNT,
     CAST(0 AS numeric(16,
     4))) AS DDD_COUNT,
g.DDD_UNIT_CODE AS DDD_UNIT_CODE,
CAST(ie.inpatient_status AS VARCHAR) AS INPATIENT_STATUS,
m.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
m.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
ie.lake_modified_at AS LAKE_MODIFIED_AT
FROM tmp.tmp_pharm_qctag_pat_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.encounter_id = m.KEY_ID
AND ie.is_del = 0
LEFT JOIN tmp.tmp_pharm_qctag_pat_rec_02_bt b
ON b.KEY_ID = m.KEY_ID
AND b.CENSUS_DATE = m.CENSUS_DATE
LEFT JOIN tmp.tmp_pharm_qctag_pat_rec_02_drug g
ON g.KEY_ID = m.KEY_ID
AND g.CENSUS_DATE = m.CENSUS_DATE
LEFT JOIN ods_win60.INPATIENT_PARTICIPANT c
ON ie.encounter_id=c.encounter_id
AND ie.hospital_soid = c.hospital_soid
and c.inpat_participant_type_code='1000096' --主治医师
LEFT JOIN ods_win60.employee_info doc
ON doc.employee_id = c.employee_id
AND doc.hospital_soid = c.hospital_soid
AND doc.is_del = 0
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_01_base_key ON tmp.tmp_pharm_qctag_pat_rec_01_base(PHARM_PAT_REC_ID);
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_99_final;
CREATE TABLE tmp.tmp_pharm_qctag_pat_rec_99_final
(
PHARM_PAT_REC_ID varchar(64),
REC_DATE timestamp,
PERSON_ID varchar(64),
NEWBORN_FLAG varchar(8),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
CENSUS_DATE timestamp,
ADMITTED_FLAG varchar(8),
ADMITTED_TO_WARD_FLAG varchar(8),
DISCHARGE_FLAG varchar(8),
WARD_ID varchar(64),
WARD_NO varchar(32),
WARD_NAME varchar(64),
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ATTENDING_DOC_BY_ID varchar(64),
ATTENDING_DOC_BY_NO varchar(64),
ATTENDING_DOC_BY_NAME varchar(128),
BED_ID varchar(64),
BED_NO varchar(32),
IVF_FLAG varchar(8),
IVF_VOLUME_ML numeric(9,
    2),
DDD_VALUE numeric(16,
    4),
DDD_UNIT_CODE varchar(64),
DDD_UNIT_NO varchar(64),
DDD_UNIT_DESC varchar(128),
DDD_COUNT numeric(16,
    4),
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
INSERT INTO tmp.tmp_pharm_qctag_pat_rec_99_final
(
PHARM_PAT_REC_ID,
REC_DATE,
PERSON_ID,
NEWBORN_FLAG,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
CENSUS_DATE,
ADMITTED_FLAG,
ADMITTED_TO_WARD_FLAG,
DISCHARGE_FLAG,
WARD_ID,
WARD_NO,
WARD_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATTENDING_DOC_BY_ID,
ATTENDING_DOC_BY_NO,
ATTENDING_DOC_BY_NAME,
BED_ID,
BED_NO,
IVF_FLAG,
IVF_VOLUME_ML,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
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
b.PHARM_PAT_REC_ID AS PHARM_PAT_REC_ID,
CAST(b.CENSUS_DATE AS timestamp) AS REC_DATE,
b.PERSON_ID AS PERSON_ID,
b.NEWBORN_FLAG AS NEWBORN_FLAG,
CAST(b.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(b.CENSUS_DATE AS timestamp) AS CENSUS_DATE,
b.ADMITTED_FLAG AS ADMITTED_FLAG,
b.ADMITTED_TO_WARD_FLAG AS ADMITTED_TO_WARD_FLAG,
b.DISCHARGE_FLAG AS DISCHARGE_FLAG,
b.WARD_ID AS WARD_ID,
b.WARD_ID AS WARD_NO,
b.WARD_NAME AS WARD_NAME,
b.DEPT_ID AS DEPT_ID,
b.DEPT_ID AS DEPT_NO,
b.DEPT_NAME AS DEPT_NAME,
b.ATTENDING_DOC_ID AS ATTENDING_DOC_BY_ID,
b.ATTENDING_DOC_ID AS ATTENDING_DOC_BY_NO,
b.ATTENDING_DOC_NAME AS ATTENDING_DOC_BY_NAME,
b.BED_ID AS BED_ID,
b.BED_NO AS BED_NO,
b.IVF_FLAG AS IVF_FLAG,
CAST(0 AS numeric(9,
     2)) AS IVF_VOLUME_ML,
CAST(0 AS numeric(16,
     4)) AS DDD_VALUE,
b.DDD_UNIT_CODE AS DDD_UNIT_CODE,
b.DDD_UNIT_CODE AS DDD_UNIT_NO,
COALESCE(dd_vs.value_desc,
     b.DDD_UNIT_CODE) AS DDD_UNIT_DESC,
b.DDD_COUNT AS DDD_COUNT,
b.INPATIENT_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT
FROM tmp.tmp_pharm_qctag_pat_rec_01_base b
LEFT JOIN public.value_set et_vs
ON CAST(b.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
LEFT JOIN public.value_set gd_vs
ON CAST(b.GENDER_CODE AS VARCHAR) = gd_vs.value_id
LEFT JOIN public.value_set dd_vs
ON CAST(b.DDD_UNIT_CODE AS VARCHAR) = dd_vs.value_id
;
CREATE INDEX idx_tmp_pharm_qctag_pat_rec_99_final_key ON tmp.tmp_pharm_qctag_pat_rec_99_final(PHARM_PAT_REC_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DELETE 
FROM public.PHARM_QCTAG_PAT_REC t
USING tmp.tmp_pharm_qctag_pat_rec_99_final f
WHERE
t.PHARM_PAT_REC_ID = f.PHARM_PAT_REC_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
DELETE 
FROM public.PHARM_QCTAG_PAT_REC t
USING tmp.tmp_pharm_qctag_pat_rec_99_final f
WHERE
t.PHARM_PAT_REC_ID = f.PHARM_PAT_REC_ID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
AND t.SYS_SOID = f.SYS_SOID
;
INSERT INTO public.PHARM_QCTAG_PAT_REC
(
PHARM_PAT_REC_ID,
REC_DATE,
PERSON_ID,
NEWBORN_FLAG,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
CENSUS_DATE,
ADMITTED_FLAG,
ADMITTED_TO_WARD_FLAG,
DISCHARGE_FLAG,
WARD_ID,
WARD_NO,
WARD_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ATTENDING_DOC_BY_ID,
ATTENDING_DOC_BY_NO,
ATTENDING_DOC_BY_NAME,
BED_ID,
BED_NO,
IVF_FLAG,
IVF_VOLUME_ML,
DDD_VALUE,
DDD_UNIT_CODE,
DDD_UNIT_NO,
DDD_UNIT_DESC,
DDD_COUNT,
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
f.PHARM_PAT_REC_ID,
f.REC_DATE,
f.PERSON_ID,
f.NEWBORN_FLAG,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.CENSUS_DATE,
f.ADMITTED_FLAG,
f.ADMITTED_TO_WARD_FLAG,
f.DISCHARGE_FLAG,
f.WARD_ID,
f.WARD_NO,
f.WARD_NAME,
f.DEPT_ID,
f.DEPT_NO,
f.DEPT_NAME,
f.ATTENDING_DOC_BY_ID,
f.ATTENDING_DOC_BY_NO,
f.ATTENDING_DOC_BY_NAME,
f.BED_ID,
f.BED_NO,
f.IVF_FLAG,
f.IVF_VOLUME_ML,
f.DDD_VALUE,
f.DDD_UNIT_CODE,
f.DDD_UNIT_NO,
f.DDD_UNIT_DESC,
f.DDD_COUNT,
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
FROM tmp.tmp_pharm_qctag_pat_rec_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_99_final;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_01_base;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_bt;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_02_drug;
DROP TABLE IF EXISTS tmp.tmp_pharm_qctag_pat_rec_main;
```

