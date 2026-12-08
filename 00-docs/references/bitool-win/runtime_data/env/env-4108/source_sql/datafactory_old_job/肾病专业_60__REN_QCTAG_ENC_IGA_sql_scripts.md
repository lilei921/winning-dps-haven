# 作业: 肾病专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500765067563231234 - REN_QCTAG_ENC_IGA_60)

目标表：PUBLIC.REN_QCTAG_ENC_IGA


```sql
-- group: QC-肾病专业
-- target: public.REN_QCTAG_ENC_IGA（肾病专业_IgA肾病就诊记录）
-- pk: ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID
-- source: ods_win60.inpatient_encounter / inp_cli_order / inp_cli_order_item / inp_patient_enc_diagnosis
--         public.medtech_lis_req / lis_result
--         ods_wn_ris.exam_encounter / exam_task / exam_report
--         ods_wn_ris.pis_registration / pis_exam_task / pis_section / pis_exam_report
--         public.pis_registration / pis_section（PIS 染色方法镜像，ODS 未部署 pis_reagent）
--         public.value_set / public.basedata_organization（字典与组织映射）
-- generated: 2026-11-13
-- based-on: 01 质量指标核查协作_肾病专业ODS_SQL补全.xlsx [肾病专业] ODS_SQL
-- increment: <源表>.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
-- note: Greenplum 6 不支持 ON CONFLICT，使用 DELETE + INSERT 保持目标表幂等
-- note: 标签值域 98175=是，98176=否
-- fix: 2026-11-30 住院诊断 ICD 编码改取 dx.diagnosis_no（diagnosis_code 为内部字典编码，非 ICD）
-- ============================================================
-- 00 增量驱动：主键（就诊ID + 医院SOID）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_main;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_main
(
source_encounter_id numeric,
source_hospital_soid numeric,
source_encounter_text varchar(64),
source_hospital_text varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_main
(
source_encounter_id,
source_hospital_soid,
source_encounter_text,
source_hospital_text
)
SELECT DISTINCT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)) AS source_encounter_text,
CAST(ie.hospital_soid AS VARCHAR(64)) AS source_hospital_text
FROM ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
ON ie.encounter_id = o.encounter_id
AND ie.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_req l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4' -- 住院
WHERE
l.local_table_created_at >= cast(${QCTAG_INCREMENT_TIME} as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
and l.encounter_type_no='4' -- 住院
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
lr.local_table_created_at >= cast(${QCTAG_INCREMENT_TIME} as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid
WHERE
ee.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
/*
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid */
INNER JOIN public.medtech_ris_req et
ON CAST(ie.encounter_id AS VARCHAR(64)) = et.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = et.hospital_soid
WHERE
et.local_table_created_at >= cast(${QCTAG_INCREMENT_TIME} as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
/* 
INNER JOIN ods_wn_ris.exam_encounter ee
ON CAST(ie.person_id AS VARCHAR(64)) = ee.patient_no
AND ie.hospital_soid = ee.hospital_soid
INNER JOIN ods_wn_ris.exam_task et
ON ee.exam_encounter_id = et.exam_encounter_id
AND ee.hospital_soid = et.hospital_soid */
INNER JOIN public.medtech_ris_report_result er
ON CAST(ie.encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = er.hospital_soid
WHERE
er.local_table_created_at >= cast(${QCTAG_INCREMENT_TIME} as varchar(64))
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
WHERE
pr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
WHERE
pt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid
WHERE
sc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
ie.encounter_id,
ie.hospital_soid,
CAST(ie.encounter_id AS VARCHAR(64)),
CAST(ie.hospital_soid AS VARCHAR(64))
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_ris.pis_registration pr
ON CAST(ie.encounter_id AS VARCHAR(64)) = pr.encounter_no
AND ie.hospital_soid = pr.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
INNER JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid
WHERE
er.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx60_ren_enc_iga_main_key ON tmp.tmp_ren_qctag_enc_iga_main(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 01 就诊主档、患者、院区机构映射
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_01_base;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_01_base
(
source_encounter_id numeric,
source_hospital_soid numeric,
source_person_id numeric,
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_01_base
(
source_encounter_id,
source_hospital_soid,
source_person_id,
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
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
SOURCE_TABLE_CREATED_AT
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
ie.person_id AS source_person_id,
CAST(ie.encounter_id AS VARCHAR(64)) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR(64)) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR(64)) AS PERSON_ID,
ie.full_name AS FULL_NAME,
ie.birth_date AS BIRTH_DATE,
CAST(ie.gender_code AS VARCHAR(64)) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
COALESCE(ie.first_admitted_to_ward_at,
     ie.admitted_at,
     ie.created_at) AS RECORD_AT,
CAST(ie.current_dept_id AS VARCHAR(64)) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
ie.first_admitted_to_ward_at AS ADMIT_AT,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.inpatient_status AS VARCHAR(64)) AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_NO,
CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR(64)) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
COALESCE(ie.is_del,
     0) AS IS_DEL,
ie.created_at AS CREATED_AT,
TO_CHAR(ie.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR(64)) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR(64)) = org.code
AND org.is_del = '0'
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR(64)) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR(64)) = gender_vs.value_id
;
CREATE INDEX idx60_ren_enc_iga_01_key ON tmp.tmp_ren_qctag_enc_iga_01_base(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 02 IgA肾病主诊断标志 IGA_MAIN_DX_FLAG
--    主诊断（diagnosis_pri_sec_code = 98451）且诊断名称含 IgA 肾病
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_02_dx;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_02_dx
(
source_encounter_id numeric,
source_hospital_soid numeric,
IGA_MAIN_DX_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_02_dx
(
source_encounter_id,
source_hospital_soid,
IGA_MAIN_DX_FLAG
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
CASE 
WHEN MAX(
CASE
WHEN dx.diagnosis_pri_sec_code = 98451
AND dx.diagnosis_desc ILIKE '%IgA肾病%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_MAIN_DX_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_02_key ON tmp.tmp_ren_qctag_enc_iga_02_dx(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 03 肾活检：有效医嘱（项目说明含“肾…活检”，医嘱周期 138129，医嘱状态 399303726）
--    REN_BIOPSY_AT 取最早开立时间，REN_BIOPSY_FLAG 命中即 98175
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_03_biopsy;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_03_biopsy
(
source_encounter_id numeric,
source_hospital_soid numeric,
REN_BIOPSY_AT timestamp,
REN_BIOPSY_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_03_biopsy
(
source_encounter_id,
source_hospital_soid,
REN_BIOPSY_AT,
REN_BIOPSY_FLAG
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
MIN(o.start_at) AS REN_BIOPSY_AT,
'98175' AS REN_BIOPSY_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
AND o.encounter_id = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
m.source_encounter_id,
m.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_03_biopsy_key ON tmp.tmp_ren_qctag_enc_iga_03_biopsy(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 03b 肾活检严重并发症 IGA_BIOPSY_SEV_COMPL_FLAG
--     活检后存在介入止血/栓塞/肾切除类医嘱或对应 ICD9 手术码
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_03_complication;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_03_complication
(
source_encounter_id numeric,
source_hospital_soid numeric,
IGA_BIOPSY_SEV_COMPL_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_03_complication
(
source_encounter_id,
source_hospital_soid,
IGA_BIOPSY_SEV_COMPL_FLAG
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
CASE 
WHEN MAX(
CASE
WHEN o.start_at > b.REN_BIOPSY_AT
AND (
COALESCE(oi.order_item_content,
     '') ~ '(肾动脉)?栓塞|介入止血|动脉栓塞|肾切除|肾脏切除'
OR COALESCE(oi.surgery_icd9_cm3_no,
     '') ~ '^(38\.86|39\.79|99\.74|55\.[45])'
)
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_BIOPSY_SEV_COMPL_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_03_biopsy b
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_03_complication_key ON tmp.tmp_ren_qctag_enc_iga_03_complication(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 04 病理：登记-任务-切片-报告
--    IGA_PATH_STAIN_FLAG          存在切片且染色时间非空
--    IGA_PATH_STAIN_NORM_FLAG     活检后14天内十项染色项全部命中
--    IGA_PATH_DIAG_FLAG           病理报告诊断内容非空
--    IGA_PATH_TYPE_FLAG           活检后14天内报告给出 Lee/Haas/Oxford/MEST 任一
--    REN_PIS_RPT_AT/MEDTECH_RPT_ID/NO、LEE_GRADE/HAAS_TYPE/OXFORD_TYPE
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_04_pis;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_04_pis
(
source_encounter_id numeric,
source_hospital_soid numeric,
REN_PIS_RPT_AT timestamp,
MEDTECH_RPT_ID varchar(64),
MEDTECH_RPT_NO varchar(64),
LEE_GRADE varchar(64),
HAAS_TYPE varchar(64),
OXFORD_TYPE varchar(64),
IGA_PATH_STAIN_FLAG varchar(8),
IGA_PATH_STAIN_NORM_FLAG varchar(8),
IGA_PATH_DIAG_FLAG varchar(8),
IGA_PATH_TYPE_FLAG varchar(8),
IGA_CONFIRMED_SCOPE_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_04_pis
(
source_encounter_id,
source_hospital_soid,
REN_PIS_RPT_AT,
MEDTECH_RPT_ID,
MEDTECH_RPT_NO,
LEE_GRADE,
HAAS_TYPE,
OXFORD_TYPE,
IGA_PATH_STAIN_FLAG,
IGA_PATH_STAIN_NORM_FLAG,
IGA_PATH_DIAG_FLAG,
IGA_PATH_TYPE_FLAG,
IGA_CONFIRMED_SCOPE_FLAG
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
MIN(
CASE 
WHEN COALESCE(er.diag_content,
     '') <> '' 
THEN er.publish_at 
END) AS REN_PIS_RPT_AT,
MIN(
CASE 
WHEN COALESCE(er.diag_content,
     '') <> '' 
THEN CAST(er.pis_exam_report_id AS VARCHAR(64)) 
END) AS MEDTECH_RPT_ID,
MIN(
CASE 
WHEN COALESCE(er.diag_content,
     '') <> '' 
THEN CAST(er.pis_exam_report_id AS VARCHAR(64)) 
END) AS MEDTECH_RPT_NO,
MAX(SUBSTRING(er.diag_content 
FROM '(?i)Lee[^，。\s]{0,
    20}')) AS LEE_GRADE,
MAX(SUBSTRING(er.diag_content 
FROM '(?i)Haas[^，。\s]{0,
    20}')) AS HAAS_TYPE,
MAX(SUBSTRING(er.diag_content 
FROM '(?i)Oxford[^，。\s]{0,
    20}')) AS OXFORD_TYPE,
CASE 
WHEN MAX(
CASE 
WHEN sc.stained_at IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_STAIN_FLAG,
CAST(NULL AS varchar(8)) AS IGA_PATH_STAIN_NORM_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(er.diag_content,
     '') <> '' 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_DIAG_FLAG,
CASE 
WHEN MAX(
CASE
WHEN COALESCE(er.publish_at,
     er.first_diag_at) BETWEEN bio.REN_BIOPSY_AT 
AND bio.REN_BIOPSY_AT + INTERVAL '14 day'
AND COALESCE(er.diag_content,
     '') <> ''
AND (
er.diag_content ~* 'Lee|李氏分级'
OR er.diag_content ~* 'Haas'
OR er.diag_content ~* 'Oxford|牛津'
OR er.diag_content ~ 'M[01].{0,
    2}E[01].{0,
    2}S[01].{0,
    2}T[0-2]'
)
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_TYPE_FLAG,
CASE 
WHEN MAX(
CASE
WHEN COALESCE(er.diag_content,
     '') ~ '(IgA肾病|系膜区.*IgA|IgA.*沉积)'
AND COALESCE(er.diag_content,
     '') !~ '(狼疮|紫癜|乙型肝炎相关性|丙型肝炎相关性|糖尿病肾病|强直性脊柱炎|银屑病)'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_CONFIRMED_SCOPE_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_01_base b
LEFT JOIN ods_wn_ris.pis_registration pr
ON b.ENCOUNTER_ID = pr.encounter_no
AND b.source_hospital_soid = pr.hospital_soid
AND COALESCE(pr.lake_del_flag,
     pr.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_task pt
ON pr.pis_registration_id = pt.pis_registration_id
AND pr.hospital_soid = pt.hospital_soid
AND COALESCE(pt.lake_del_flag,
     pt.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_section sc
ON pt.pis_exam_task_id = sc.pis_exam_task_id
AND pt.hospital_soid = sc.hospital_soid
AND COALESCE(sc.lake_del_flag,
     sc.is_del,
     0) = 0
LEFT JOIN ods_wn_ris.pis_exam_report er
ON pt.pis_exam_task_id = er.pis_exam_task_id
AND pt.hospital_soid = er.hospital_soid
AND COALESCE(er.lake_del_flag,
     er.is_del,
     0) = 0
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_03_biopsy bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_04_key ON tmp.tmp_ren_qctag_enc_iga_04_pis(source_encounter_id,
     source_hospital_soid);
-- 病理染色规范：（ODS 未部署 pis_special_order / pis_reagent）按 PIS 镜像切片染色方法归类十项
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_04_stain;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_04_stain
(
source_encounter_id numeric,
source_hospital_soid numeric,
IGA_PATH_STAIN_NORM_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_04_stain
(
source_encounter_id,
source_hospital_soid,
IGA_PATH_STAIN_NORM_FLAG
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
CASE 
WHEN COUNT(DISTINCT 
CASE
WHEN sm.stain_method_name ~* '(^|[^A-Za-z])HE([^A-Za-z]|$)|苏木精' 
THEN 1
WHEN sm.stain_method_name ~* 'PAS' 
AND sm.stain_method_name !~* 'PASM' 
THEN 2
WHEN sm.stain_method_name ~* 'Masson|马松' 
THEN 3
WHEN sm.stain_method_name ~* 'PASM|六胺银' 
THEN 4
WHEN sm.stain_method_name ~* 'IgG' 
THEN 5
WHEN sm.stain_method_name ~* 'IgA' 
THEN 6
WHEN sm.stain_method_name ~* 'IgM' 
THEN 7
WHEN sm.stain_method_name ~* '(^|[^A-Za-z0-9])C3([^0-9]|$)' 
THEN 8
WHEN sm.stain_method_name ~* '(^|[^A-Za-z0-9])C4([^0-9]|$)|C1q' 
THEN 9
WHEN sm.stain_method_name ~* 'Fib|纤维蛋白原' 
THEN 10
END) = 10
THEN '98175' 
ELSE '98176' 
END AS IGA_PATH_STAIN_NORM_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_01_base b
INNER JOIN tmp.tmp_ren_qctag_enc_iga_03_biopsy bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
INNER JOIN public.pis_registration pr
ON b.ENCOUNTER_ID = pr.encounter_id
AND CAST(b.source_hospital_soid AS VARCHAR(64)) = pr.hospital_soid
AND COALESCE(pr.is_del,
     0) = 0
INNER JOIN public.pis_section sm
ON pr.pis_registration_id = sm.pis_registration_id
AND pr.hospital_soid = sm.hospital_soid
AND COALESCE(sm.is_del,
     0) = 0
AND sm.stained_at BETWEEN bio.REN_BIOPSY_AT 
AND bio.REN_BIOPSY_AT + INTERVAL '14 day'
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_04_stain_key ON tmp.tmp_ren_qctag_enc_iga_04_stain(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 05 术前检查：13 组检验 + 泌尿系统超声（活检前14天内，含活检日）
--    IGA_PREOP_CHK_FLAG，另产出基线 24h 尿蛋白与基线肌酐、RAS 适应证依据
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_05_lab_source;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_05_lab_source
(
source_encounter_id numeric,
source_hospital_soid numeric,
report_at timestamp,
item_code varchar(64),
item_name varchar(256),
result_value numeric,
result_text varchar(4000)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_05_lab_source
(
source_encounter_id,
source_hospital_soid,
report_at,
item_code,
item_name,
result_value,
result_text
)
SELECT
m.source_encounter_id,
m.source_hospital_soid,
COALESCE(l.report_at,
     l.PUBLISH_AT,
     lr.created_at) AS report_at,
CAST(lr.labtest_index_code AS VARCHAR(64)) AS item_code,
CAST(lr.labtest_index_name AS VARCHAR(256)) AS item_name,
cast(
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END AS numeric(9,
    2)) AS result_value,
lr.labtest_result AS result_text
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN public.medtech_lis_report l
ON m.source_encounter_text = l.encounter_id
AND m.source_hospital_text = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
;
CREATE INDEX idx60_ren_enc_iga_05_lab_source_key ON tmp.tmp_ren_qctag_enc_iga_05_lab_source(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_05_lab;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_05_lab
(
source_encounter_id numeric,
source_hospital_soid numeric,
preop_lab_complete_flag smallint,
IGA_RAS_IND_FLAG varchar(8),
BSL_24H_URP_G numeric(9,
    2),
BSL_CREA_UMOL numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_05_lab
(
source_encounter_id,
source_hospital_soid,
preop_lab_complete_flag,
IGA_RAS_IND_FLAG,
BSL_24H_URP_G,
BSL_CREA_UMOL
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
CASE 
WHEN
MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('01011001',
     '01011030',
     '01011039',
     '01011051') 
THEN 1 
ELSE 0 
END) = 1 -- 血常规
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('02011001',
     '02011005',
     '02011007',
     '02011009',
     '02011010',
     '02011033',
     '02011034') 
THEN 1 
ELSE 0 
END) = 1 -- 尿常规
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('03011002',
     '03061002',
     '03061005',
     '03061006',
     '03061009',
     '03061012') 
THEN 1 
ELSE 0 
END) = 1 -- 肝功能
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('03081003',
     '03081004') 
THEN 1 
ELSE 0 
END) = 1 -- 肾功能
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code IN ('01021001',
     '01021006',
     '01021008') 
THEN 1 
ELSE 0 
END) = 1 -- 凝血功能
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04031012' 
THEN 1 
ELSE 0 
END) = 1 -- 乙肝
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04031032' 
THEN 1 
ELSE 0 
END) = 1 -- 丙肝
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND (l.item_code LIKE '%RPR%' 
OR l.item_code LIKE '%TPPA%' 
OR l.item_code LIKE '%TRUST%') 
THEN 1 
ELSE 0 
END) = 1 -- 梅毒
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04031101' 
THEN 1 
ELSE 0 
END) = 1 -- HIV
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04011005' 
THEN 1 
ELSE 0 
END) = 1 -- 补体C3
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '04011061' 
THEN 1 
ELSE 0 
END) = 1 -- 免疫球蛋白IgA
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '01061001' 
THEN 1 
ELSE 0 
END) = 1 -- ABO血型
AND MAX(
CASE 
WHEN l.report_at BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT 
AND l.result_text IS NOT NULL 
AND l.item_code = '03011062' 
THEN 1 
ELSE 0 
END) = 1 -- 24h尿蛋白定量
THEN 1 
ELSE 0 
END AS preop_lab_complete_flag,
CASE 
WHEN MAX(
CASE 
WHEN l.item_code = '03011062' 
AND l.result_value > 1 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_RAS_IND_FLAG,
MAX(
CASE 
WHEN l.item_code = '03011062' 
AND l.report_at <= b.REN_BIOPSY_AT 
THEN l.result_value 
END) AS BSL_24H_URP_G,
MAX(
CASE 
WHEN (l.item_code = '03081004' 
OR l.item_name ~ '肌酐') 
AND l.report_at <= b.REN_BIOPSY_AT 
THEN l.result_value 
END) AS BSL_CREA_UMOL
FROM tmp.tmp_ren_qctag_enc_iga_03_biopsy b
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_05_lab_source l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_05_lab_key ON tmp.tmp_ren_qctag_enc_iga_05_lab(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_05_exam;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_05_exam
(
source_encounter_id numeric,
source_hospital_soid numeric,
preop_ultrasound_flag smallint
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_05_exam
(
source_encounter_id,
source_hospital_soid,
preop_ultrasound_flag
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
MAX(
CASE
WHEN er.COMPLETED_AT BETWEEN b.REN_BIOPSY_AT - INTERVAL '14 day' 
AND b.REN_BIOPSY_AT
-- 
AND et.exec_dept_id IS NOT NULL
AND er.exam_type_name LIKE '%超声%'
AND er.exam_findings ~ '肾.*输尿管.*膀胱'
THEN 1 
ELSE 0 
END) AS preop_ultrasound_flag
FROM tmp.tmp_ren_qctag_enc_iga_03_biopsy b
INNER JOIN tmp.tmp_ren_qctag_enc_iga_01_base base
ON b.source_encounter_id = base.source_encounter_id
AND b.source_hospital_soid = base.source_hospital_soid
/* 
INNER JOIN ods_wn_ris.exam_encounter ee
ON base.PERSON_ID = ee.patient_no
AND base.source_hospital_soid = ee.hospital_soid
AND COALESCE(ee.lake_del_flag,
     ee.is_del,
     0) = 0
INNER JOIN ods_wn_ris.exam_task et
ON ee.exam_encounter_id = et.exam_encounter_id
AND ee.hospital_soid = et.hospital_soid
AND COALESCE(et.lake_del_flag,
     et.is_del,
     0) = 0 */
INNER JOIN public.medtech_ris_report_result er
ON CAST(b.source_encounter_id AS VARCHAR(64)) = er.encounter_id
AND CAST(b.source_hospital_soid AS VARCHAR(64)) = er.hospital_soid
AND COALESCE(er.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_05_exam_key ON tmp.tmp_ren_qctag_enc_iga_05_exam(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 06 用药：RAS 阻断剂（ACEI/ARB）与激素免疫抑制剂
--    IGA_RAS_USED_FLAG、IGA_IMMSUP_USED_FLAG、MED_START_AT（免疫抑制治疗开始）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_06_drug;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_06_drug
(
source_encounter_id numeric,
source_hospital_soid numeric,
IGA_RAS_USED_FLAG varchar(8),
IGA_IMMSUP_USED_FLAG varchar(8),
MED_START_AT timestamp
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_06_drug
(
source_encounter_id,
source_hospital_soid,
IGA_RAS_USED_FLAG,
IGA_IMMSUP_USED_FLAG,
MED_START_AT
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
CASE 
WHEN MAX(
CASE
WHEN COALESCE(oi.goods_name,
     '') ~ '(贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|咪达普利|西拉普利|地拉普利|群多普利|喹那普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
OR COALESCE(oi.order_item_content,
     '') ~ '(贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|咪达普利|西拉普利|地拉普利|群多普利|喹那普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_RAS_USED_FLAG,
CASE 
WHEN MAX(
CASE
WHEN COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_IMMSUP_USED_FLAG,
MIN(
CASE
WHEN COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗)'
THEN o.start_at 
END) AS MED_START_AT
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN tmp.tmp_ren_qctag_enc_iga_01_base b
ON m.source_encounter_id = b.source_encounter_id
AND m.source_hospital_soid = b.source_hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON b.source_encounter_id = oi.encounter_id
AND b.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     o.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_06_drug_key ON tmp.tmp_ren_qctag_enc_iga_06_drug(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 06b 激素免疫抑制剂治疗严重并发症 IGA_IMMSUP_SEV_COMPL_FLAG
--     免疫抑制治疗开始后6个月内出现股骨头坏死/消化道出血/M87类疾病，
--     或肺炎并发呼吸衰竭
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_06_immsup_compl;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_06_immsup_compl
(
source_encounter_id numeric,
source_hospital_soid numeric,
IGA_IMMSUP_SEV_COMPL_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_06_immsup_compl
(
source_encounter_id,
source_hospital_soid,
IGA_IMMSUP_SEV_COMPL_FLAG
)
SELECT
d.source_encounter_id,
d.source_hospital_soid,
CASE 
WHEN
MAX(
CASE
WHEN dx.diagnosis_date BETWEEN d.MED_START_AT 
AND d.MED_START_AT + INTERVAL '6 month'
AND (
COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^M87'
OR COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^K92\.[012]'
OR COALESCE(dx.diagnosis_desc,
     '') ~ '消化道出血|股骨头坏死'
)
THEN 1 
ELSE 0 
END) = 1
OR (
MAX(
CASE
WHEN dx.diagnosis_date BETWEEN d.MED_START_AT 
AND d.MED_START_AT + INTERVAL '6 month'
AND (
COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^J1[2-8]'
OR COALESCE(dx.diagnosis_desc,
     '') ~ '肺部感染|肺炎'
)
THEN 1 
ELSE 0 
END) = 1
AND MAX(
CASE
WHEN dx.diagnosis_date BETWEEN d.MED_START_AT 
AND d.MED_START_AT + INTERVAL '6 month'
AND (
COALESCE(btrim(dx.diagnosis_no),
     '') ~ '^J96'
OR COALESCE(dx.diagnosis_desc,
     '') ~ '呼吸衰竭'
)
THEN 1 
ELSE 0 
END) = 1
)
THEN '98175' 
ELSE '98176' 
END AS IGA_IMMSUP_SEV_COMPL_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_06_drug d
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON d.source_encounter_id = dx.encounter_id
AND d.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
AND d.MED_START_AT IS NOT NULL
GROUP BY
d.source_encounter_id,
d.source_hospital_soid
;
CREATE INDEX idx60_ren_enc_iga_06_immsup_compl_key ON tmp.tmp_ren_qctag_enc_iga_06_immsup_compl(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 99 汇总入最终结构
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_99_final;
CREATE TABLE tmp.tmp_ren_qctag_enc_iga_99_final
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
RECORD_AT timestamp,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
REN_BIOPSY_AT timestamp,
REN_PIS_RPT_AT timestamp,
MED_START_AT timestamp,
MEDTECH_RPT_ID varchar(64),
MEDTECH_RPT_NO varchar(64),
IGA_MAIN_DX_FLAG varchar(8),
LEE_GRADE varchar(64),
HAAS_TYPE varchar(64),
OXFORD_TYPE varchar(64),
BSL_24H_URP_G numeric(9,
    2),
BSL_CREA_UMOL numeric(9,
    2),
REN_BIOPSY_FLAG varchar(8),
IGA_PREOP_CHK_FLAG varchar(8),
IGA_PATH_STAIN_FLAG varchar(8),
IGA_PATH_STAIN_NORM_FLAG varchar(8),
IGA_PATH_DIAG_FLAG varchar(8),
IGA_PATH_TYPE_FLAG varchar(8),
IGA_RAS_IND_FLAG varchar(8),
IGA_RAS_USED_FLAG varchar(8),
IGA_BIOPSY_SEV_COMPL_FLAG varchar(8),
IGA_IMMSUP_USED_FLAG varchar(8),
IGA_IMMSUP_SEV_COMPL_FLAG varchar(8),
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
IGA_CONFIRMED_SCOPE_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_enc_iga_99_final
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
REN_BIOPSY_AT,
REN_PIS_RPT_AT,
MED_START_AT,
MEDTECH_RPT_ID,
MEDTECH_RPT_NO,
IGA_MAIN_DX_FLAG,
LEE_GRADE,
HAAS_TYPE,
OXFORD_TYPE,
BSL_24H_URP_G,
BSL_CREA_UMOL,
REN_BIOPSY_FLAG,
IGA_PREOP_CHK_FLAG,
IGA_PATH_STAIN_FLAG,
IGA_PATH_STAIN_NORM_FLAG,
IGA_PATH_DIAG_FLAG,
IGA_PATH_TYPE_FLAG,
IGA_RAS_IND_FLAG,
IGA_RAS_USED_FLAG,
IGA_BIOPSY_SEV_COMPL_FLAG,
IGA_IMMSUP_USED_FLAG,
IGA_IMMSUP_SEV_COMPL_FLAG,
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
IGA_CONFIRMED_SCOPE_FLAG
)
SELECT
base.ENCOUNTER_ID,
base.ENCOUNTER_TYPE_CODE,
base.ENCOUNTER_TYPE_NO,
base.ENCOUNTER_TYPE_NAME,
base.PERSON_ID,
base.FULL_NAME,
base.BIRTH_DATE,
base.GENDER_CODE,
base.GENDER_NO,
base.GENDER_NAME,
base.RECORD_AT,
base.DEPT_ID,
base.DEPT_NO,
base.DEPT_NAME,
base.ADMIT_AT,
base.DISCHARGE_AT,
biopsy.REN_BIOPSY_AT,
pis.REN_PIS_RPT_AT,
drug.MED_START_AT,
pis.MEDTECH_RPT_ID,
pis.MEDTECH_RPT_NO,
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
pis.LEE_GRADE,
pis.HAAS_TYPE,
pis.OXFORD_TYPE,
lab.BSL_24H_URP_G,
lab.BSL_CREA_UMOL,
COALESCE(biopsy.REN_BIOPSY_FLAG,
     '98176') AS REN_BIOPSY_FLAG,
CASE 
WHEN COALESCE(lab.preop_lab_complete_flag,
     0) = 1 
AND COALESCE(exam.preop_ultrasound_flag,
     0) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PREOP_CHK_FLAG,
COALESCE(pis.IGA_PATH_STAIN_FLAG,
     '98176') AS IGA_PATH_STAIN_FLAG,
COALESCE(stain.IGA_PATH_STAIN_NORM_FLAG,
     COALESCE(pis.IGA_PATH_STAIN_NORM_FLAG,
     '98176')) AS IGA_PATH_STAIN_NORM_FLAG,
COALESCE(pis.IGA_PATH_DIAG_FLAG,
     '98176') AS IGA_PATH_DIAG_FLAG,
COALESCE(pis.IGA_PATH_TYPE_FLAG,
     '98176') AS IGA_PATH_TYPE_FLAG,
COALESCE(lab.IGA_RAS_IND_FLAG,
     '98176') AS IGA_RAS_IND_FLAG,
COALESCE(drug.IGA_RAS_USED_FLAG,
     '98176') AS IGA_RAS_USED_FLAG,
COALESCE(comp.IGA_BIOPSY_SEV_COMPL_FLAG,
     '98176') AS IGA_BIOPSY_SEV_COMPL_FLAG,
COALESCE(drug.IGA_IMMSUP_USED_FLAG,
     '98176') AS IGA_IMMSUP_USED_FLAG,
COALESCE(immsup.IGA_IMMSUP_SEV_COMPL_FLAG,
     '98176') AS IGA_IMMSUP_SEV_COMPL_FLAG,
base.CURRENT_STATUS,
base.HOSPITAL_AREA_ID,
base.HOSPITAL_AREA_NO,
base.HOSP_SCOPE_SOID,
base.HOSPITAL_SOID,
base.SYS_SOID,
base.IS_DEL,
base.CREATED_AT,
CLOCK_TIMESTAMP() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
base.SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
COALESCE(pis.IGA_CONFIRMED_SCOPE_FLAG,
     '98176') AS IGA_CONFIRMED_SCOPE_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_01_base base
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_02_dx dx
ON base.source_encounter_id = dx.source_encounter_id
AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_03_biopsy biopsy
ON base.source_encounter_id = biopsy.source_encounter_id
AND base.source_hospital_soid = biopsy.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_03_complication comp
ON base.source_encounter_id = comp.source_encounter_id
AND base.source_hospital_soid = comp.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_04_pis pis
ON base.source_encounter_id = pis.source_encounter_id
AND base.source_hospital_soid = pis.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_04_stain stain
ON base.source_encounter_id = stain.source_encounter_id
AND base.source_hospital_soid = stain.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_05_lab lab
ON base.source_encounter_id = lab.source_encounter_id
AND base.source_hospital_soid = lab.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_05_exam exam
ON base.source_encounter_id = exam.source_encounter_id
AND base.source_hospital_soid = exam.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_06_drug drug
ON base.source_encounter_id = drug.source_encounter_id
AND base.source_hospital_soid = drug.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_06_immsup_compl immsup
ON base.source_encounter_id = immsup.source_encounter_id
AND base.source_hospital_soid = immsup.source_hospital_soid
WHERE
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND base.HOSP_SCOPE_SOID IS NOT NULL
AND base.SYS_SOID IS NOT NULL
;
-- ============================================================
-- 落目标表：先删后插（按主键幂等）
-- ============================================================
DELETE 
FROM public.REN_QCTAG_ENC_IGA t
USING tmp.tmp_ren_qctag_enc_iga_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.REN_QCTAG_ENC_IGA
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
REN_BIOPSY_AT,
REN_PIS_RPT_AT,
MED_START_AT,
MEDTECH_RPT_ID,
MEDTECH_RPT_NO,
IGA_MAIN_DX_FLAG,
LEE_GRADE,
HAAS_TYPE,
OXFORD_TYPE,
BSL_24H_URP_G,
BSL_CREA_UMOL,
REN_BIOPSY_FLAG,
IGA_PREOP_CHK_FLAG,
IGA_PATH_STAIN_FLAG,
IGA_PATH_STAIN_NORM_FLAG,
IGA_PATH_DIAG_FLAG,
IGA_PATH_TYPE_FLAG,
IGA_RAS_IND_FLAG,
IGA_RAS_USED_FLAG,
IGA_BIOPSY_SEV_COMPL_FLAG,
IGA_IMMSUP_USED_FLAG,
IGA_IMMSUP_SEV_COMPL_FLAG,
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
-- ,
    IGA_CONFIRMED_SCOPE_FLAG -- 20261130 经测试沟通 先去掉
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
f.RECORD_AT,
f.DEPT_ID,
f.DEPT_NO,
f.DEPT_NAME,
f.ADMIT_AT,
f.DISCHARGE_AT,
f.REN_BIOPSY_AT,
f.REN_PIS_RPT_AT,
f.MED_START_AT,
f.MEDTECH_RPT_ID,
f.MEDTECH_RPT_NO,
f.IGA_MAIN_DX_FLAG,
f.LEE_GRADE,
f.HAAS_TYPE,
f.OXFORD_TYPE,
f.BSL_24H_URP_G,
f.BSL_CREA_UMOL,
f.REN_BIOPSY_FLAG,
f.IGA_PREOP_CHK_FLAG,
f.IGA_PATH_STAIN_FLAG,
f.IGA_PATH_STAIN_NORM_FLAG,
f.IGA_PATH_DIAG_FLAG,
f.IGA_PATH_TYPE_FLAG,
f.IGA_RAS_IND_FLAG,
f.IGA_RAS_USED_FLAG,
f.IGA_BIOPSY_SEV_COMPL_FLAG,
f.IGA_IMMSUP_USED_FLAG,
f.IGA_IMMSUP_SEV_COMPL_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
f.SYS_DATA_SOURCE,
f.IS_SYNC,
f.LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT
-- ,
    f.IGA_CONFIRMED_SCOPE_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_99_final f
;
```

