# 作业: 肾病专业_60 - SQL脚本

共 4 个子作业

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

## 子作业 2 (job500775210128500739 - REN_QCTAG_FU_IGA_60)

目标表：PUBLIC.REN_QCTAG_FU_IGA


```sql
-- group: QC-肾病专业
-- target: public.REN_QCTAG_FU_IGA（肾病专业_IgA肾病随访记录）
-- pk: FOLLOWUP_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID
-- source: ods_win60.inpatient_encounter / inp_cli_order / inp_cli_order_item / inp_patient_enc_diagnosis
--         ods_sf.p_visit_plan_patient / p_visit_record / p_specialized_plan
--         ods_wn_lis.lis_list / lis_result
--         public.value_set / public.basedata_organization（字典与组织映射）
-- generated: 2026-11-13
-- based-on: 01 质量指标核查协作_肾病专业ODS_SQL补全.xlsx [肾病专业] ODS_SQL
-- increment: <源表>.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
-- note: Greenplum 6 不支持 ON CONFLICT，使用 DELETE + INSERT 保持目标表幂等
-- note: 标签值域 98175=是，98176=否
-- gap: ODS 随访系统无血压字段，IGA_BP_CTRL_FLAG 固定 98176（不达标）并在报告中登记缺口
-- ============================================================
-- 00 增量驱动：随访键 + 就诊
--    FOLLOWUP_ID = COALESCE(p_visit_record.record_code,
     p_visit_plan_patient.plan_patient_code)
--    随访计划患者 pp.biz_patid = inpatient_encounter.biz_role_id
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_main;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_main
(
source_followup_id varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
source_plan_code varchar(64),
source_plan_patient_code varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_main
(
source_followup_id,
source_encounter_id,
source_hospital_soid,
source_plan_code,
source_plan_patient_code
)
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code) AS source_followup_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
pp.plan_code AS source_plan_code,
pp.plan_patient_code AS source_plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
COALESCE(vr.record_code,
     pp.plan_patient_code),
ie.encounter_id,
ie.hospital_soid,
pp.plan_code,
pp.plan_patient_code
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
AND COALESCE(sp.is_delete,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
WHERE
sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx60_ren_fu_iga_main_key ON tmp.tmp_ren_qctag_fu_iga_main(source_followup_id,
     source_hospital_soid);
-- ============================================================
-- 01 随访主档：随访键去重（同一随访键只保留一个就诊，优先 business_id 命中的就诊）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_01_base;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_01_base
(
source_followup_id varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
source_plan_patient_code varchar(64),
FOLLOWUP_ID varchar(64),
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
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
FOLLOWUP_AT timestamp,
FU_MANAGEMENT_START_AT timestamp,
FU_MANAGEMENT_END_AT timestamp,
FU_MANAGEMENT_EXIT_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT timestamp,
SOURCE_TABLE_CREATED_AT varchar(64),
row_rank integer
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_01_base
(
source_followup_id,
source_encounter_id,
source_hospital_soid,
source_plan_patient_code,
FOLLOWUP_ID,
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
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
FOLLOWUP_AT,
FU_MANAGEMENT_START_AT,
FU_MANAGEMENT_END_AT,
FU_MANAGEMENT_EXIT_FLAG,
CURRENT_STATUS,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
SOURCE_TABLE_CREATED_AT,
row_rank
)
SELECT
src.source_followup_id,
src.source_encounter_id,
src.source_hospital_soid,
src.source_plan_patient_code,
src.source_followup_id AS FOLLOWUP_ID,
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
CAST(ie.current_dept_id AS VARCHAR(64)) AS DEPT_ID,
ie.current_dept_no AS DEPT_NO,
ie.current_dept_name AS DEPT_NAME,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR(64)) AS HOSPITAL_AREA_NO,
COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date) AS FOLLOWUP_AT,
COALESCE(CAST(pp.visit_base_date AS TIMESTAMP),
     pp.create_time) AS FU_MANAGEMENT_START_AT,
pp.close_time AS FU_MANAGEMENT_END_AT,
CASE 
WHEN COALESCE(pp.is_stop,
     0) = 1 
OR pp.close_time IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS FU_MANAGEMENT_EXIT_FLAG,
CAST(ie.inpatient_status AS VARCHAR(64)) AS CURRENT_STATUS,
CAST(org.id AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
CAST(hos.id AS VARCHAR(64)) AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
COALESCE(ie.is_del,
     0) AS IS_DEL,
ie.created_at AS CREATED_AT,
TO_CHAR(ie.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
ROW_NUMBER() OVER (
PARTITION BY src.source_followup_id,
     'WIN60',
     CAST(org.id AS VARCHAR(64))
ORDER BY
CASE 
WHEN pp.business_id = ie.encounter_id 
THEN 0 
ELSE 1 
END,
ie.encounter_id DESC
) AS row_rank
FROM tmp.tmp_ren_qctag_fu_iga_main src
INNER JOIN ods_win60.inpatient_encounter ie
ON src.source_encounter_id = ie.encounter_id
AND src.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = src.source_plan_patient_code
AND pp.plan_code = src.source_plan_code
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = src.source_followup_id
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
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
CREATE INDEX idx60_ren_fu_iga_01_key ON tmp.tmp_ren_qctag_fu_iga_01_base(source_followup_id,
     source_hospital_soid);
-- ============================================================
-- 02 IgA 主诊断标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_02_dx;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_02_dx
(
source_encounter_id numeric,
source_hospital_soid numeric,
IGA_MAIN_DX_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_02_dx
(
source_encounter_id,
source_hospital_soid,
IGA_MAIN_DX_FLAG
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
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
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON b.source_encounter_id = dx.encounter_id
AND b.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.lake_del_flag,
     dx.is_del,
     0) = 0
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_fu_iga_02_key ON tmp.tmp_ren_qctag_fu_iga_02_dx(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 03 肾活检时间（作为治疗起点兜底）与随访完成标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_03_biopsy;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_03_biopsy
(
source_encounter_id numeric,
source_hospital_soid numeric,
REN_BIOPSY_AT timestamp
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_03_biopsy
(
source_encounter_id,
source_hospital_soid,
REN_BIOPSY_AT
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
MIN(o.start_at) AS REN_BIOPSY_AT
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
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
AND oi.order_item_content LIKE '%肾%活检%'
AND o.order_period_code = 138129
AND o.cli_order_status = 399303726
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_fu_iga_03_key ON tmp.tmp_ren_qctag_fu_iga_03_biopsy(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_03_visit;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_03_visit
(
source_followup_id varchar(64),
source_encounter_id numeric,
IGA_FU_DONE_FLAG varchar(8),
FOLLOWUP_AT timestamp
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_03_visit
(
source_followup_id,
source_encounter_id,
IGA_FU_DONE_FLAG,
FOLLOWUP_AT
)
SELECT
b.source_followup_id,
b.source_encounter_id,
CASE 
WHEN MAX(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1
OR COALESCE(vr.exec_status,
     0) = 1
OR COALESCE(vr.is_patient_finished,
     0) = 1
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IGA_FU_DONE_FLAG,
MIN(
CASE
WHEN COALESCE(pp.exec_status,
     0) = 1 
OR COALESCE(vr.exec_status,
     0) = 1
THEN COALESCE(vr.visit_date,
     pp.actual_visit_date,
     pp.visit_date)
END) AS FOLLOWUP_AT
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.plan_patient_code = b.source_plan_patient_code
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.record_code,
     pp.plan_patient_code) = b.FOLLOWUP_ID
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
GROUP BY
b.source_followup_id,
b.source_encounter_id
;
CREATE INDEX idx60_ren_fu_iga_03_visit_key ON tmp.tmp_ren_qctag_fu_iga_03_visit(source_followup_id,
     source_encounter_id);
-- ============================================================
-- 04 治疗起点：免疫抑制剂 / RAS 阻断剂最早开始时间
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_04_drug;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_04_drug
(
source_encounter_id numeric,
source_hospital_soid numeric,
THPY_STRT_AT timestamp
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_04_drug
(
source_encounter_id,
source_hospital_soid,
THPY_STRT_AT
)
SELECT
b.source_encounter_id,
b.source_hospital_soid,
MIN(o.start_at) AS THPY_STRT_AT
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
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
AND (
COALESCE(oi.goods_name,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
OR COALESCE(oi.order_item_content,
     '') ~ '(泼尼松|强的松|甲泼尼龙|甲基强的松|地塞米松|氢化可的松|环磷酰胺|他克莫司|环孢素|吗替麦考酚酯|霉酚酸|硫唑嘌呤|来氟米特|雷公藤|利妥昔单抗|贝那普利|福辛普利|培哚普利|依那普利|卡托普利|雷米普利|赖诺普利|氯沙坦|厄贝沙坦|替米沙坦|缬沙坦|坎地沙坦|奥美沙坦|阿利沙坦)'
)
GROUP BY
b.source_encounter_id,
b.source_hospital_soid
;
CREATE INDEX idx60_ren_fu_iga_04_key ON tmp.tmp_ren_qctag_fu_iga_04_drug(source_encounter_id,
     source_hospital_soid);
-- ============================================================
-- 05 检验：基线肌酐、随访肌酐、随访24小时尿蛋白
--    窗口：治疗开始（无则肾活检时间）+5~+7 个月
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_05_lab_source;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_05_lab_source
(
source_encounter_id numeric,
source_hospital_soid numeric,
report_at timestamp,
item_code varchar(64),
item_name varchar(256),
result_value numeric
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_05_lab_source
(
source_encounter_id,
source_hospital_soid,
report_at,
item_code,
item_name,
result_value
)
SELECT
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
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
    2)) AS result_value
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     0) = 0
INNER JOIN public.medtech_lis_report l
ON CAST(ie.encounter_id AS VARCHAR(64)) = l.encounter_id
AND CAST(ie.hospital_soid AS VARCHAR(64)) = l.hospital_soid
INNER JOIN public.medtech_lis_report_result lr
ON l.hospital_soid = lr.hospital_soid
AND l.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(l.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
;
CREATE INDEX idx60_ren_fu_iga_05_lab_source_key ON tmp.tmp_ren_qctag_fu_iga_05_lab_source(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_05_lab;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_05_lab
(
source_followup_id varchar(64),
source_encounter_id numeric,
BSL_CREA_UMOL numeric(9,
    2),
FU_CREA_UMOL numeric(9,
    2),
FU_24H_URP_G numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_05_lab
(
source_followup_id,
source_encounter_id,
BSL_CREA_UMOL,
FU_CREA_UMOL,
FU_24H_URP_G
)
SELECT
b.source_followup_id,
b.source_encounter_id,
MAX(
CASE
WHEN (l.item_code = '03081004' 
OR l.item_name ~ '肌酐')
AND l.report_at <= COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT)
THEN l.result_value 
END) AS BSL_CREA_UMOL,
MAX(
CASE
WHEN (l.item_code = '03081004' 
OR l.item_name ~ '肌酐')
AND l.report_at BETWEEN COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '5 month'
AND COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '7 month'
THEN l.result_value 
END) AS FU_CREA_UMOL,
MAX(
CASE
WHEN l.item_code = '03011062'
AND l.report_at BETWEEN COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '5 month'
AND COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) + INTERVAL '7 month'
THEN l.result_value 
END) AS FU_24H_URP_G
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_03_biopsy bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_04_drug d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_05_lab_source l
ON b.source_encounter_id = l.source_encounter_id
AND b.source_hospital_soid = l.source_hospital_soid
WHERE
b.row_rank = 1
GROUP BY
b.source_followup_id,
b.source_encounter_id
;
CREATE INDEX idx60_ren_fu_iga_05_lab_key ON tmp.tmp_ren_qctag_fu_iga_05_lab(source_followup_id,
     source_encounter_id);
-- ============================================================
-- 99 汇总入最终结构
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_99_final;
CREATE TABLE tmp.tmp_ren_qctag_fu_iga_99_final
(
FOLLOWUP_ID varchar(64),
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
IGA_MAIN_DX_FLAG varchar(8),
FOLLOWUP_AT timestamp,
THPY_STRT_AT timestamp,
SBP numeric(3),
DBP numeric(3),
BSL_CREA_UMOL numeric(9,
    2),
FU_CREA_UMOL numeric(9,
    2),
FU_24H_URP_G numeric(9,
    2),
IGA_FU_DONE_FLAG varchar(8),
IGA_BP_CTRL_FLAG varchar(8),
IGA_REN_WORSEN_FLAG varchar(8),
IGA_PROT_LT1G_FLAG varchar(8),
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
FU_MANAGEMENT_START_AT timestamp,
FU_MANAGEMENT_END_AT timestamp,
FU_MANAGEMENT_EXIT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_fu_iga_99_final
(
FOLLOWUP_ID,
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
IGA_MAIN_DX_FLAG,
FOLLOWUP_AT,
THPY_STRT_AT,
SBP,
DBP,
BSL_CREA_UMOL,
FU_CREA_UMOL,
FU_24H_URP_G,
IGA_FU_DONE_FLAG,
IGA_BP_CTRL_FLAG,
IGA_REN_WORSEN_FLAG,
IGA_PROT_LT1G_FLAG,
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
FU_MANAGEMENT_START_AT,
FU_MANAGEMENT_END_AT,
FU_MANAGEMENT_EXIT_FLAG
)
SELECT
b.FOLLOWUP_ID,
b.ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME,
b.PERSON_ID,
b.FULL_NAME,
b.BIRTH_DATE,
b.GENDER_CODE,
b.GENDER_NO,
b.GENDER_NAME,
b.DEPT_ID,
b.DEPT_NO,
b.DEPT_NAME,
COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') AS IGA_MAIN_DX_FLAG,
COALESCE(v.FOLLOWUP_AT,
     b.FOLLOWUP_AT) AS FOLLOWUP_AT,
COALESCE(d.THPY_STRT_AT,
     bio.REN_BIOPSY_AT) AS THPY_STRT_AT,
CAST(NULL AS numeric(3)) AS SBP,
CAST(NULL AS numeric(3)) AS DBP,
lab.BSL_CREA_UMOL,
lab.FU_CREA_UMOL,
lab.FU_24H_URP_G,
COALESCE(v.IGA_FU_DONE_FLAG,
     '98176') AS IGA_FU_DONE_FLAG,
'98176' AS IGA_BP_CTRL_FLAG,
CASE 
WHEN lab.FU_CREA_UMOL IS NOT NULL
AND lab.BSL_CREA_UMOL IS NOT NULL
AND lab.FU_CREA_UMOL >= 2 * lab.BSL_CREA_UMOL
THEN '98175' 
ELSE '98176' 
END AS IGA_REN_WORSEN_FLAG,
CASE 
WHEN lab.FU_24H_URP_G IS NOT NULL
AND lab.FU_24H_URP_G < 1
THEN '98175' 
ELSE '98176' 
END AS IGA_PROT_LT1G_FLAG,
b.CURRENT_STATUS,
b.HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID,
b.HOSPITAL_SOID,
b.SYS_SOID,
b.IS_DEL,
b.CREATED_AT,
CLOCK_TIMESTAMP() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
b.FU_MANAGEMENT_START_AT,
b.FU_MANAGEMENT_END_AT,
b.FU_MANAGEMENT_EXIT_FLAG
FROM tmp.tmp_ren_qctag_fu_iga_01_base b
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_02_dx dx
ON b.source_encounter_id = dx.source_encounter_id
AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_03_biopsy bio
ON b.source_encounter_id = bio.source_encounter_id
AND b.source_hospital_soid = bio.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_03_visit v
ON b.source_followup_id = v.source_followup_id
AND b.source_encounter_id = v.source_encounter_id
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_04_drug d
ON b.source_encounter_id = d.source_encounter_id
AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_05_lab lab
ON b.source_followup_id = lab.source_followup_id
AND b.source_encounter_id = lab.source_encounter_id
WHERE
b.row_rank = 1
AND COALESCE(dx.IGA_MAIN_DX_FLAG,
     '98176') = '98175'
AND b.HOSP_SCOPE_SOID IS NOT NULL
AND b.SYS_SOID IS NOT NULL
AND b.FOLLOWUP_ID IS NOT NULL
;
-- ============================================================
-- 落目标表：先删后插（按主键幂等）
-- ============================================================
DELETE 
FROM public.REN_QCTAG_FU_IGA t
USING tmp.tmp_ren_qctag_fu_iga_99_final f
WHERE
t.FOLLOWUP_ID = f.FOLLOWUP_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.REN_QCTAG_FU_IGA
(
FOLLOWUP_ID,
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
IGA_MAIN_DX_FLAG,
FOLLOWUP_AT,
THPY_STRT_AT,
SBP,
DBP,
BSL_CREA_UMOL,
FU_CREA_UMOL,
FU_24H_URP_G,
IGA_FU_DONE_FLAG,
IGA_BP_CTRL_FLAG,
IGA_REN_WORSEN_FLAG,
IGA_PROT_LT1G_FLAG,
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
    FU_MANAGEMENT_START_AT,
    FU_MANAGEMENT_END_AT,
    FU_MANAGEMENT_EXIT_FLAG
)
SELECT
f.FOLLOWUP_ID,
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
f.IGA_MAIN_DX_FLAG,
f.FOLLOWUP_AT,
f.THPY_STRT_AT,
f.SBP,
f.DBP,
f.BSL_CREA_UMOL,
f.FU_CREA_UMOL,
f.FU_24H_URP_G,
f.IGA_FU_DONE_FLAG,
f.IGA_BP_CTRL_FLAG,
f.IGA_REN_WORSEN_FLAG,
f.IGA_PROT_LT1G_FLAG,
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
    f.FU_MANAGEMENT_START_AT,
-- f.FU_MANAGEMENT_END_AT,
-- f.FU_MANAGEMENT_EXIT_FLAG
FROM tmp.tmp_ren_qctag_fu_iga_99_final f
;
```

## 子作业 3 (job536654215028736 - REN_QCTAG_HD_REC_60)

目标表：PUBLIC.REN_QCTAG_HD_REC


```sql
-- ============================================================
-- REN_QCTAG_HD_REC 肾病专业 HDW 抽取脚本
-- 目标表: public.REN_QCTAG_HD_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径来源: 肾病专业.xlsx ODS_SQL 列（G 列）
-- ============================================================
-- 口径来源：肾病专业.xlsx ODS_SQL 列 43/44/46/47/49/52/55/61/64/67/70/73/76/79/82/85/88/91 行
-- 血液透析患者识别：结算完成 + 结算明细收费项目为血液透析/血液滤过/血液透析滤过
-- 维持性判定：管理段内透析次数大于 3 次且平均间隔不超过 5 天
-- 完成率判定：管理期内实际检验期数占比不低于 70 个百分点
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_main;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_main
(
source_person_id numeric,
source_person_id_text varchar(64),
source_hospital_soid numeric,
source_hospital_soid_text varchar(64),
source_encounter_id numeric,
source_encounter_id_text varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_main
(
source_person_id,
source_person_id_text,
source_hospital_soid,
source_hospital_soid_text,
source_encounter_id,
source_encounter_id_text
)
SELECT DISTINCT
s.person_id AS source_person_id,
     -- 患者主键
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
     -- 患者主键文本键
s.hospital_soid AS source_hospital_soid,
     -- 机构主键
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
     -- 机构主键文本键
sd.encounter_id AS source_encounter_id,
     -- 就诊主键
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text -- 就诊主键文本键
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
     -- 患者主键
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
     -- 患者主键文本键
s.hospital_soid AS source_hospital_soid,
     -- 机构主键
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
     -- 机构主键文本键
sd.encounter_id AS source_encounter_id,
     -- 就诊主键
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text -- 就诊主键文本键
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
     -- 患者主键
lr.person_id AS source_person_id_text,
     -- 患者主键文本键
CASE 
WHEN lr.hospital_soid ~ '^[0-9]+$' 
THEN CAST(lr.hospital_soid AS NUMERIC) 
END AS source_hospital_soid,
     -- 机构主键
lr.hospital_soid AS source_hospital_soid_text,
     -- 机构主键文本键
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
     -- 就诊主键
lr.encounter_id AS source_encounter_id_text -- 就诊主键文本键
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
(
-- public 层 local_table_created_at 是 varchar(64)（形如 'YYYY-MM-DD HH24:MI:SS.mmm'），
-- 直接与 ${QCTAG_INCREMENT_TIME} 比较会报 operator does not exist: character varying >= date，
-- 故比较前统一转 timestamp（ods_win60 的 lake_modified_at 本身是 timestamp，无需转换）
CAST(lr.local_table_created_at AS timestamp) >= ${QCTAG_INCREMENT_TIME}
OR CAST(rr.local_table_created_at AS timestamp) >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_main_key ON tmp.tmp_ren_qctag_hd_rec_main(source_person_id_text,
     source_hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_01_visit;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_01_visit
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
record_type varchar(16),
settled_at timestamp,
commodity_name varchar(256),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
encounter_type_code varchar(64),
hospital_area_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_01_visit
(
person_id_text,
hospital_soid_text,
encounter_id_text,
record_type,
settled_at,
commodity_name,
dept_id,
dept_no,
dept_name,
full_name,
birth_date,
gender_code,
encounter_type_code,
hospital_area_id,
hosp_scope_soid,
hospital_soid,
source_table_created_at
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
     -- 就诊主键文本
CAST('门诊' AS VARCHAR(16)) AS record_type,
     -- 就诊类别
s.settled_at AS settled_at,
     -- 本次透析结算时间
sd.commodity_name_chinese AS commodity_name,
     -- 血透收费项目名称
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
     -- 执行科室ID
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
     -- 执行科室编号
sd.exec_dept_name AS dept_name,
     -- 执行科室名称
r.full_name AS full_name,
     -- 患者姓名
CAST(r.birth_date AS DATE) AS birth_date,
     -- 出生日期
CAST(r.gender_code AS VARCHAR) AS gender_code,
     -- 性别代码
CAST('138138' AS VARCHAR) AS encounter_type_code,
     -- 门诊就诊类型代码
m.source_hospital_soid_text AS hospital_area_id,
     -- 院区标识（结算表无独立院区字段，取机构标识）
COALESCE(org.id,
     '1') AS hosp_scope_soid,
     -- 医疗机构SOID
hos.id AS hospital_soid,
     -- 院区SOID
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.outpatient_record r
ON sd.encounter_id = r.encounter_id
AND sd.hospital_soid = r.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(r.lake_del_flag,
     0) = 0
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(sd.encounter_id AS VARCHAR) AS encounter_id_text,
     -- 就诊主键文本
CAST('住院' AS VARCHAR(16)) AS record_type,
     -- 就诊类别
s.settled_at AS settled_at,
     -- 本次透析结算时间
sd.commodity_name_chinese AS commodity_name,
     -- 血透收费项目名称
CAST(sd.exec_dept_id AS VARCHAR) AS dept_id,
     -- 执行科室ID
CAST(og.org_no AS VARCHAR(32)) AS dept_no,
     -- 执行科室编号
sd.exec_dept_name AS dept_name,
     -- 执行科室名称
ir.full_name AS full_name,
     -- 患者姓名
CAST(ir.birth_date AS DATE) AS birth_date,
     -- 出生日期
CAST(ir.gender_code AS VARCHAR) AS gender_code,
     -- 性别代码
CAST('145235' AS VARCHAR) AS encounter_type_code,
     -- 住院就诊类型代码
m.source_hospital_soid_text AS hospital_area_id,
     -- 院区标识（结算表无独立院区字段，取机构标识）
COALESCE(org.id,
     '1') AS hosp_scope_soid,
     -- 医疗机构SOID
hos.id AS hospital_soid,
     -- 院区SOID
CAST(s.lake_modified_at AS VARCHAR) AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
AND m.source_hospital_soid = s.hospital_soid
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
INNER JOIN ods_win60.inpatient_record ir
ON sd.encounter_id = ir.encounter_id
AND sd.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.organization og
ON sd.exec_dept_id = og.org_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.commodity_name_chinese IN ('血液透析',
     '血液滤过',
     '血液透析滤过')
OR sd.national_catalog_product_no IN ('003110000060000-311000006',
     '003110000070000-311000007',
     '003110000080000-311000008')
)
AND COALESCE(ir.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_01_key ON tmp.tmp_ren_qctag_hd_rec_01_visit(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_02_seg;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_02_seg
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
pd_start_at timestamp,
pd_dialysis_at timestamp,
session_cnt integer,
span_days integer,
dly_freq_week_avg numeric(9,
    2),
mhd_active_flag varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_02_seg
(
person_id_text,
hospital_soid_text,
pd_start_at,
pd_dialysis_at,
session_cnt,
span_days,
dly_freq_week_avg,
mhd_active_flag
)
SELECT
v.person_id_text AS person_id_text,
     -- 患者主键文本
v.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
MIN(v.settled_at) AS pd_start_at,
     -- 本管理段首次透析时间
MAX(v.settled_at) AS pd_dialysis_at,
     -- 本管理段末次透析时间
CAST(COUNT(DISTINCT CAST(v.settled_at AS DATE)) AS INTEGER) AS session_cnt,
     -- 本管理段透析次数
CAST(MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)) AS INTEGER) AS span_days,
     -- 本管理段跨度天数
CAST(ROUND(COUNT(DISTINCT CAST(v.settled_at AS DATE)) * 7.0
/ NULLIF(MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)) + 1,
     0),
     2) AS NUMERIC(9,
    2)) AS dly_freq_week_avg,
     -- 每周透析频次均值
CAST(
CASE
WHEN (MAX(CAST(v.settled_at AS DATE)) - MIN(CAST(v.settled_at AS DATE)))
<= 5 * COUNT(DISTINCT CAST(v.settled_at AS DATE))
THEN '98175'
ELSE '98176'
END AS VARCHAR(8)) AS mhd_active_flag -- 维持性血液透析标志
FROM tmp.tmp_ren_qctag_hd_rec_01_visit v
GROUP BY
v.person_id_text,
v.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_02_key ON tmp.tmp_ren_qctag_hd_rec_02_seg(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_02b_person;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_02b_person
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
record_type varchar(16),
encounter_type_code varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
hd_mode_name varchar(128),
hospital_area_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_02b_person
(
person_id_text,
hospital_soid_text,
encounter_id_text,
record_type,
encounter_type_code,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
hd_mode_name,
hospital_area_id,
hosp_scope_soid,
hospital_soid,
source_table_created_at
)
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
v.person_id_text AS person_id_text,
     -- 患者主键文本
v.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
v.encounter_id_text AS encounter_id_text,
     -- 末次透析就诊主键文本
v.record_type AS record_type,
     -- 末次透析就诊类别
v.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
v.full_name AS full_name,
     -- 患者姓名
v.birth_date AS birth_date,
     -- 出生日期
v.gender_code AS gender_code,
     -- 性别代码
gs.value_no AS gender_no,
     -- 性别编号
gs.value_desc AS gender_name,
     -- 性别名称
v.dept_id AS dept_id,
     -- 末次透析执行科室ID
v.dept_no AS dept_no,
     -- 末次透析执行科室编号
v.dept_name AS dept_name,
     -- 末次透析执行科室名称
CAST(
CASE
WHEN v.commodity_name LIKE '%血液透析滤过%' 
THEN '血液透析滤过'
WHEN v.commodity_name LIKE '%血液滤过%' 
THEN '血液滤过'
WHEN v.commodity_name LIKE '%血液透析%' 
THEN '血液透析'
END AS VARCHAR(128)) AS hd_mode_name,
     -- 末次透析模式名称
v.hospital_area_id AS hospital_area_id,
     -- 院区标识
v.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
v.hospital_soid AS hospital_soid,
     -- 院区SOID
v.source_table_created_at AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_hd_rec_01_visit v
LEFT JOIN public.value_set gs
ON CAST(v.gender_code AS VARCHAR) = gs.value_id
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.settled_at DESC
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_02b_key ON tmp.tmp_ren_qctag_hd_rec_02b_person(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_03_lis_item;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_03_lis_item
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
req_at timestamp,
is_cbc integer,
is_b2mg integer,
is_ipth integer,
is_iron integer,
is_prealb integer,
is_crp integer,
is_biochem integer
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_03_lis_item
(
person_id_text,
hospital_soid_text,
encounter_id_text,
req_at,
is_cbc,
is_b2mg,
is_ipth,
is_iron,
is_prealb,
is_crp,
is_biochem
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
lr.encounter_id AS encounter_id_text,
     -- 检验就诊主键文本
lr.req_at AS req_at,
     -- 检验申请时间
CASE 
WHEN it.item_name LIKE '%血常规%' 
OR it.item_name LIKE '%血细胞分析%' 
THEN 1 
ELSE 0 
END AS is_cbc,
     -- 血常规检验项目
CASE 
WHEN it.item_name LIKE '%β2微球蛋白%' 
OR UPPER(it.item_name) LIKE '%B2MG%' 
THEN 1 
ELSE 0 
END AS is_b2mg,
     -- β2微球蛋白检验项目
CASE 
WHEN UPPER(it.item_name) LIKE '%IPTH%' 
OR it.item_name LIKE '%甲状旁腺%' 
THEN 1 
ELSE 0 
END AS is_ipth,
     -- iPTH检验项目
CASE 
WHEN it.item_name LIKE '%铁蛋白%' 
OR UPPER(it.item_name) LIKE '%FERR%'
OR it.item_name LIKE '%转铁蛋白%' 
OR UPPER(it.item_name) LIKE '%TS%' 
THEN 1 
ELSE 0 
END AS is_iron,
     -- 铁蛋白和转铁蛋白饱和度项目
CASE 
WHEN it.item_name LIKE '%前白蛋白%' 
THEN 1 
ELSE 0 
END AS is_prealb,
     -- 前白蛋白检验项目
CASE 
WHEN UPPER(it.item_name) LIKE '%CRP%' 
OR it.item_name LIKE '%C反应蛋白%' 
THEN 1 
ELSE 0 
END AS is_crp,
     -- C反应蛋白检验项目
CASE 
WHEN it.item_name LIKE '%白蛋白%' 
OR it.item_name LIKE '%肌酐%' 
OR it.item_name LIKE '%钙%'
OR it.item_name LIKE '%磷%' 
THEN 1 
ELSE 0 
END AS is_biochem -- 血液生化检验项目
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_03_key ON tmp.tmp_ren_qctag_hd_rec_03_lis_item(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_04_lis_result;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_04_lis_result
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
req_at timestamp,
item_code varchar(16),
labtest_result numeric(9,
    2),
labtest_result_text varchar(500),
labtest_result_unit varchar(64),
is_biom4 integer,
is_hbvhcv integer
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_04_lis_result
(
person_id_text,
hospital_soid_text,
encounter_id_text,
req_at,
item_code,
labtest_result,
labtest_result_text,
labtest_result_unit,
is_biom4,
is_hbvhcv
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
rr.encounter_id AS encounter_id_text,
     -- 检验就诊主键文本
lr.req_at AS req_at,
     -- 检验申请时间
CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%IPTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS item_code,
     -- 检验项目归类编码
-- 检验结果数值：只取纯数值；定性结果（阳性/阴性）、带比较符（<0.01）、
-- 科学计数法、以及绝对值超出 numeric(9,
    2) 上限（>=10^7，如日期/条码误入）一律置 NULL，
-- 原文完整保留在 labtest_result_text，避免 numeric field overflow 中断整批抽取
CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS labtest_result,
CAST(rr.labtest_result AS VARCHAR(500)) AS labtest_result_text,
     -- 检验结果原文
REPLACE(UPPER(TRIM(rr.labtest_result_unit)),
     '／',
     '/') AS labtest_result_unit,
     -- 检验结果单位
CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎|梅毒|艾滋'
OR rr.labtest_index_name ~ 'HCV|HBV|A-TP|HIV' 
THEN 1 
ELSE 0 
END AS is_biom4,
     -- 血源性传染病标志物检验
CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎'
OR rr.labtest_index_name ~ 'HCV|HBV' 
THEN 1 
ELSE 0 
END AS is_hbvhcv -- 乙肝丙肝检验
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_04_key ON tmp.tmp_ren_qctag_hd_rec_04_lis_result(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_05_item_stat;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_05_item_stat
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
cbc_quarter_cnt integer,
biochem_quarter_cnt integer,
b2mg_half_cnt integer,
ipth_half_cnt integer,
iron_half_cnt integer,
prealb_half_cnt integer,
crp_half_cnt integer
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_05_item_stat
(
person_id_text,
hospital_soid_text,
cbc_quarter_cnt,
biochem_quarter_cnt,
b2mg_half_cnt,
ipth_half_cnt,
iron_half_cnt,
prealb_half_cnt,
crp_half_cnt
)
SELECT
i.person_id_text AS person_id_text,
     -- 患者主键文本
i.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_cbc = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS cbc_quarter_cnt,
     -- 血常规有检验的季度数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_biochem = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS biochem_quarter_cnt,
     -- 血液生化有检验的季度数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_b2mg = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS b2mg_half_cnt,
     -- β2微球蛋白有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_ipth = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS ipth_half_cnt,
     -- iPTH有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_iron = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS iron_half_cnt,
     -- 铁蛋白转铁蛋白饱和度有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_prealb = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS prealb_half_cnt,
     -- 前白蛋白有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_crp = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS crp_half_cnt -- C反应蛋白有检验的半年数
FROM tmp.tmp_ren_qctag_hd_rec_03_lis_item i
GROUP BY
i.person_id_text,
i.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_05_key ON tmp.tmp_ren_qctag_hd_rec_05_item_stat(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_06_result_stat;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_06_result_stat
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
biom_cnt integer,
biom_half_cnt integer,
hbvhcv_pos_cnt integer,
b2_mg numeric(9,
    2),
hgb numeric(9,
    2),
hgb_unit varchar(64),
serum_ca numeric(9,
    2),
serum_ca_unit varchar(64),
serum_p numeric(9,
    2),
serum_p_unit varchar(64),
intact_pth numeric(9,
    2),
intact_pth_unit varchar(64),
serum_alb numeric(9,
    2),
prealb numeric(9,
    2),
crp numeric(9,
    2),
serum_ferr numeric(9,
    2),
transf_sat numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_06_result_stat
(
person_id_text,
hospital_soid_text,
biom_cnt,
biom_half_cnt,
hbvhcv_pos_cnt,
b2_mg,
hgb,
hgb_unit,
serum_ca,
serum_ca_unit,
serum_p,
serum_p_unit,
intact_pth,
intact_pth_unit,
serum_alb,
prealb,
crp,
serum_ferr,
transf_sat
)
SELECT
r.person_id_text AS person_id_text,
     -- 患者主键文本
r.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1 
THEN r.req_at 
END) AS INTEGER) AS biom_cnt,
     -- 传染病标志物检验次数
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1
THEN TO_CHAR(r.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM r.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS biom_half_cnt,
     -- 传染病标志物有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_hbvhcv = 1
AND r.labtest_result_text ~ '阳' 
THEN r.req_at 
END) AS INTEGER) AS hbvhcv_pos_cnt,
     -- 乙肝丙肝阳性结果次数
MAX(
CASE 
WHEN r.item_code = 'B2MG' 
THEN r.labtest_result 
END) AS b2_mg,
     -- β2微球蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result 
END) AS hgb,
     -- 血红蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result_unit 
END) AS hgb_unit,
     -- 血红蛋白单位
MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result 
END) AS serum_ca,
     -- 血清钙最近值
MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result_unit 
END) AS serum_ca_unit,
     -- 血清钙单位
MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result 
END) AS serum_p,
     -- 血清磷最近值
MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result_unit 
END) AS serum_p_unit,
     -- 血清磷单位
MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result 
END) AS intact_pth,
     -- 甲状旁腺激素最近值
MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result_unit 
END) AS intact_pth_unit,
     -- 甲状旁腺激素单位
MAX(
CASE 
WHEN r.item_code = 'ALB' 
THEN r.labtest_result 
END) AS serum_alb,
     -- 血清白蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'PREALB' 
THEN r.labtest_result 
END) AS prealb,
     -- 前白蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'CRP' 
THEN r.labtest_result 
END) AS crp,
     -- C反应蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'FERR' 
THEN r.labtest_result 
END) AS serum_ferr,
     -- 血清铁蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'TSAT' 
THEN r.labtest_result 
END) AS transf_sat -- 转铁蛋白饱和度最近值
FROM tmp.tmp_ren_qctag_hd_rec_04_lis_result r
GROUP BY
r.person_id_text,
r.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_06_key ON tmp.tmp_ren_qctag_hd_rec_06_result_stat(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_07_rate;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_07_rate
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
hd_biom_flag varchar(8),
hd_biom_6m_4item_flag varchar(8),
hd_hbv_hcv_inc_flag varchar(8),
hd_b2m_6m_flag varchar(8),
hd_blood_3m_flag varchar(8),
hd_biochem_3m_13item_flag varchar(8),
hd_ipth_6m_flag varchar(8),
hd_iron_6m_flag varchar(8),
hd_prealb_6m_flag varchar(8),
hd_crp_6m_flag varchar(8),
hd_ra_pass_flag varchar(8),
hd_ckdmbd_pass_flag varchar(8),
hd_alb_pass_flag varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_07_rate
(
person_id_text,
hospital_soid_text,
hd_biom_flag,
hd_biom_6m_4item_flag,
hd_hbv_hcv_inc_flag,
hd_b2m_6m_flag,
hd_blood_3m_flag,
hd_biochem_3m_13item_flag,
hd_ipth_6m_flag,
hd_iron_6m_flag,
hd_prealb_6m_flag,
hd_crp_6m_flag,
hd_ra_pass_flag,
hd_ckdmbd_pass_flag,
hd_alb_pass_flag
)
SELECT
s.person_id_text AS person_id_text,
     -- 患者主键文本
s.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(
CASE 
WHEN COALESCE(rs.biom_cnt,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_biom_flag,
     -- 新入血透患者传染病标志物检验标志
CAST(
CASE 
WHEN COALESCE(rs.biom_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_biom_6m_4item_flag,
     -- 每6个月传染病标志物检验完成标志
CAST(
CASE 
WHEN COALESCE(rs.hbvhcv_pos_cnt,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_hbv_hcv_inc_flag,
     -- 乙肝丙肝新增阳性标志
CAST(
CASE 
WHEN COALESCE(it.b2mg_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_b2m_6m_flag,
     -- 每6个月β2微球蛋白检验完成标志
CAST(
CASE 
WHEN COALESCE(it.cbc_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_blood_3m_flag,
     -- 每3个月血常规检验完成标志
CAST(
CASE 
WHEN COALESCE(it.biochem_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_biochem_3m_13item_flag,
     -- 每3个月血液生化检验完成标志
CAST(
CASE 
WHEN COALESCE(it.ipth_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_ipth_6m_flag,
     -- 每6个月iPTH检验完成标志
CAST(
CASE 
WHEN COALESCE(it.iron_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_iron_6m_flag,
     -- 每6个月铁蛋白转铁蛋白饱和度检验完成标志
CAST(
CASE 
WHEN COALESCE(it.prealb_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_prealb_6m_flag,
     -- 每6个月血清前白蛋白检验完成标志
CAST(
CASE 
WHEN COALESCE(it.crp_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_crp_6m_flag,
     -- 每6个月C反应蛋白检验完成标志
CAST(
CASE 
WHEN rs.hgb >= 110 
AND rs.hgb_unit = 'G/L' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_ra_pass_flag,
     -- 血红蛋白达标标志
CAST(
CASE 
WHEN rs.serum_ca BETWEEN 2.10 
AND 2.50 
AND rs.serum_ca_unit = 'MMOL/L'
AND rs.serum_p BETWEEN 1.13 
AND 1.78 
AND rs.serum_p_unit = 'MMOL/L'
AND rs.intact_pth BETWEEN 2.60 
AND 83.70 
AND rs.intact_pth_unit = 'PMOL/L'
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_ckdmbd_pass_flag,
     -- CKD-MBD指标控制达标标志
CAST(
CASE 
WHEN rs.serum_alb >= 35 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS hd_alb_pass_flag -- 血清白蛋白达标标志
FROM tmp.tmp_ren_qctag_hd_rec_02_seg s
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_05_item_stat it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_06_result_stat rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_hd_rec_07_key ON tmp.tmp_ren_qctag_hd_rec_07_rate(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_07_qc;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_07_qc
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
spktv_urr_flag varchar(8),
weight_gain_flag varchar(8),
bp_flag varchar(8),
avf_long_flag varchar(8),
weight_gain_ratio numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_07_qc
(
person_id_text,
hospital_soid_text,
spktv_urr_flag,
weight_gain_flag,
bp_flag,
avf_long_flag,
weight_gain_ratio
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(MAX(q.spktv_urr_control_flag) AS VARCHAR(8)) AS spktv_urr_flag,
     -- 尿素清除指数与尿素下降率达标标志
CAST(MAX(q.weight_gain_control_flag) AS VARCHAR(8)) AS weight_gain_flag,
     -- 透析间期体重增长达标标志
CAST(MAX(q.avf_used_for_ltime_flag) AS VARCHAR(8)) AS avf_long_flag,
     -- 动静脉内瘘长期使用标志
CAST(MAX(q.bp_control_flag) AS VARCHAR(8)) AS bp_flag,
     -- 血压控制达标标志
-- 源列 public.dial_patient_qc.weight_gain_ratio 是 numeric(10,
    2)（整数最多 8 位），
-- 直接收窄到 numeric(9,
    2) 遇到 >=10^7 的脏值会 numeric field overflow，故先判范围再转换
CAST(
CASE 
WHEN MAX(q.weight_gain_ratio) BETWEEN -9999999.99 
AND 9999999.99
THEN MAX(q.weight_gain_ratio) 
END AS NUMERIC(9,
    2)) AS weight_gain_ratio -- 透析间期体重增长比例
FROM tmp.tmp_ren_qctag_hd_rec_main m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
;
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_hd_rec_99_final;
CREATE TABLE tmp.tmp_ren_qctag_hd_rec_99_final
(
pd_rec_id varchar(64),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
encounter_id varchar(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
hd_flag varchar(8),
pd_dialysis_at timestamp,
hd_mode_name varchar(128),
hd_exec_status_no varchar(32),
hd_exec_status_name varchar(64),
pd_start_at timestamp,
pd_active_flag varchar(8),
dly_freq_week_avg numeric(9,
    2),
b2_mg numeric(9,
    2),
hgb numeric(9,
    2),
serum_ca numeric(9,
    2),
serum_p numeric(9,
    2),
intact_pth numeric(9,
    2),
serum_alb numeric(9,
    2),
prealb numeric(9,
    2),
crp numeric(9,
    2),
serum_ferr numeric(9,
    2),
transf_sat numeric(9,
    2),
idwg_ratio numeric(9,
    2),
hd_biom_flag varchar(8),
mhd_active_flag varchar(8),
hd_biom_6m_4item_flag varchar(8),
hd_hbv_hcv_inc_flag varchar(8),
hd_adq_pass_flag varchar(8),
hd_b2m_6m_flag varchar(8),
hd_idwg_pass_flag varchar(8),
hd_avf_long_term_flag varchar(8),
hd_blood_3m_flag varchar(8),
hd_biochem_3m_13item_flag varchar(8),
hd_ipth_6m_flag varchar(8),
hd_iron_6m_flag varchar(8),
hd_prealb_6m_flag varchar(8),
hd_crp_6m_flag varchar(8),
hd_bp_pass_flag varchar(8),
hd_ra_pass_flag varchar(8),
hd_ckdmbd_pass_flag varchar(8),
hd_alb_pass_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_hd_rec_99_final
(
pd_rec_id,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
hd_flag,
pd_dialysis_at,
hd_mode_name,
hd_exec_status_no,
hd_exec_status_name,
pd_start_at,
pd_active_flag,
dly_freq_week_avg,
b2_mg,
hgb,
serum_ca,
serum_p,
intact_pth,
serum_alb,
prealb,
crp,
serum_ferr,
transf_sat,
idwg_ratio,
hd_biom_flag,
mhd_active_flag,
hd_biom_6m_4item_flag,
hd_hbv_hcv_inc_flag,
hd_adq_pass_flag,
hd_b2m_6m_flag,
hd_idwg_pass_flag,
hd_avf_long_term_flag,
hd_blood_3m_flag,
hd_biochem_3m_13item_flag,
hd_ipth_6m_flag,
hd_iron_6m_flag,
hd_prealb_6m_flag,
hd_crp_6m_flag,
hd_bp_pass_flag,
hd_ra_pass_flag,
hd_ckdmbd_pass_flag,
hd_alb_pass_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
CAST(p.person_id_text || '_' || TO_CHAR(s.pd_start_at,
     'YYYYMMDDHH24MISS') AS VARCHAR(64)) AS pd_rec_id,
     -- 透析记录ID
p.person_id_text AS person_id,
     -- 患者ID
p.full_name AS full_name,
     -- 患者姓名
p.birth_date AS birth_date,
     -- 出生日期
p.gender_code AS gender_code,
     -- 性别代码
p.gender_no AS gender_no,
     -- 性别编号
p.gender_name AS gender_name,
     -- 性别名称
p.dept_id AS dept_id,
     -- 科室ID
p.dept_no AS dept_no,
     -- 科室编号
p.dept_name AS dept_name,
     -- 科室名称
p.encounter_id_text AS encounter_id,
     -- 末次透析就诊ID
p.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
et.value_no AS encounter_type_no,
     -- 就诊类型编号
et.value_desc AS encounter_type_name,
     -- 就诊类型名称
CAST('98175' AS VARCHAR(8)) AS hd_flag,
     -- 血液透析标志
s.pd_dialysis_at AS pd_dialysis_at,
     -- 末次透析时间
p.hd_mode_name AS hd_mode_name,
     -- 透析模式名称
CAST('952093' AS VARCHAR(32)) AS hd_exec_status_no,
     -- 执行状态代码
CAST('结算完成' AS VARCHAR(64)) AS hd_exec_status_name,
     -- 执行状态名称
s.pd_start_at AS pd_start_at,
     -- 本次管理开始时间
s.mhd_active_flag AS pd_active_flag,
     -- 在透标志
s.dly_freq_week_avg AS dly_freq_week_avg,
     -- 每周透析频次均值
vv.b2_mg AS b2_mg,
     -- β2微球蛋白
vv.hgb AS hgb,
     -- 血红蛋白
vv.serum_ca AS serum_ca,
     -- 血清钙
vv.serum_p AS serum_p,
     -- 血清磷
vv.intact_pth AS intact_pth,
     -- 全段甲状旁腺激素
vv.serum_alb AS serum_alb,
     -- 血清白蛋白
vv.prealb AS prealb,
     -- 前白蛋白
vv.crp AS crp,
     -- C反应蛋白
vv.serum_ferr AS serum_ferr,
     -- 血清铁蛋白
vv.transf_sat AS transf_sat,
     -- 转铁蛋白饱和度
q.weight_gain_ratio AS idwg_ratio,
     -- 透析间期体重增长比例
rt.hd_biom_flag AS hd_biom_flag,
     -- 新入患者传染病标志物检验标志
s.mhd_active_flag AS mhd_active_flag,
     -- 维持性血液透析标志
rt.hd_biom_6m_4item_flag AS hd_biom_6m_4item_flag,
     -- 传染病标志物定时检验标志
rt.hd_hbv_hcv_inc_flag AS hd_hbv_hcv_inc_flag,
     -- 乙肝丙肝新增阳性标志
COALESCE(q.spktv_urr_flag,
     '98176') AS hd_adq_pass_flag,
     -- 尿素清除指数控制达标标志
rt.hd_b2m_6m_flag AS hd_b2m_6m_flag,
     -- β2微球蛋白定时检验标志
COALESCE(q.weight_gain_flag,
     '98176') AS hd_idwg_pass_flag,
     -- 体重增长控制达标标志
COALESCE(q.avf_long_flag,
     '98176') AS hd_avf_long_term_flag,
     -- 动静脉内瘘长期使用标志
rt.hd_blood_3m_flag AS hd_blood_3m_flag,
     -- 血常规定时检验标志
rt.hd_biochem_3m_13item_flag AS hd_biochem_3m_13item_flag,
     -- 血液生化定时检验标志
rt.hd_ipth_6m_flag AS hd_ipth_6m_flag,
     -- iPTH定时检验标志
rt.hd_iron_6m_flag AS hd_iron_6m_flag,
     -- 铁蛋白转铁蛋白饱和度定时检验标志
rt.hd_prealb_6m_flag AS hd_prealb_6m_flag,
     -- 前白蛋白定时检验标志
rt.hd_crp_6m_flag AS hd_crp_6m_flag,
     -- C反应蛋白定时检验标志
COALESCE(q.bp_flag,
     '98176') AS hd_bp_pass_flag,
     -- 血压控制达标标志
rt.hd_ra_pass_flag AS hd_ra_pass_flag,
     -- 肾性贫血控制达标标志
rt.hd_ckdmbd_pass_flag AS hd_ckdmbd_pass_flag,
     -- CKD-MBD控制达标标志
rt.hd_alb_pass_flag AS hd_alb_pass_flag,
     -- 血清白蛋白控制达标标志
p.hospital_area_id AS hospital_area_id,
     -- 院区ID
p.hospital_area_id AS hospital_area_no,
     -- 院区编号（源无独立院区编号，取院区标识）
p.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
p.hospital_soid AS hospital_soid,
     -- 院区SOID
CAST('WIN60' AS VARCHAR(64)) AS sys_soid,
     -- 系统SOID
CAST(0 AS SMALLINT) AS is_del,
     -- 删除标志
CLOCK_TIMESTAMP() AS created_at,
     -- 创建时间
CLOCK_TIMESTAMP() AS modified_at,
     -- 修改时间
CAST('WIN60' AS VARCHAR(32)) AS sys_data_source,
     -- 系统数据来源
CAST('0' AS VARCHAR(8)) AS is_sync,
     -- 同步标志
CLOCK_TIMESTAMP() AS local_created_at,
     -- 本地创建时间
CLOCK_TIMESTAMP() AS local_modified_at,
     -- 本地修改时间
p.source_table_created_at AS source_table_created_at,
     -- 源表创建时间
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_ren_qctag_hd_rec_02_seg s
INNER JOIN tmp.tmp_ren_qctag_hd_rec_02b_person p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_07_rate rt
ON s.person_id_text = rt.person_id_text
AND s.hospital_soid_text = rt.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_06_result_stat vv
ON s.person_id_text = vv.person_id_text
AND s.hospital_soid_text = vv.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_hd_rec_07_qc q
ON s.person_id_text = q.person_id_text
AND s.hospital_soid_text = q.hospital_soid_text
LEFT JOIN public.value_set et
ON CAST(p.encounter_type_code AS VARCHAR) = et.value_id
;
DELETE 
FROM public.ren_qctag_hd_rec t
USING tmp.tmp_ren_qctag_hd_rec_main m
WHERE
t.person_id = m.source_person_id_text
AND t.hosp_scope_soid = m.source_hospital_soid_text
;
INSERT INTO public.ren_qctag_hd_rec
(
pd_rec_id,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
hd_flag,
pd_dialysis_at,
hd_mode_name,
hd_exec_status_no,
hd_exec_status_name,
pd_start_at,
pd_active_flag,
dly_freq_week_avg,
b2_mg,
hgb,
serum_ca,
serum_p,
intact_pth,
serum_alb,
prealb,
crp,
serum_ferr,
transf_sat,
idwg_ratio,
hd_biom_flag,
mhd_active_flag,
hd_biom_6m_4item_flag,
hd_hbv_hcv_inc_flag,
hd_adq_pass_flag,
hd_b2m_6m_flag,
hd_idwg_pass_flag,
hd_avf_long_term_flag,
hd_blood_3m_flag,
hd_biochem_3m_13item_flag,
hd_ipth_6m_flag,
hd_iron_6m_flag,
hd_prealb_6m_flag,
hd_crp_6m_flag,
hd_bp_pass_flag,
hd_ra_pass_flag,
hd_ckdmbd_pass_flag,
hd_alb_pass_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.pd_rec_id,
f.person_id,
f.full_name,
f.birth_date,
f.gender_code,
f.gender_no,
f.gender_name,
f.dept_id,
f.dept_no,
f.dept_name,
f.encounter_id,
f.encounter_type_code,
f.encounter_type_no,
f.encounter_type_name,
f.hd_flag,
f.pd_dialysis_at,
f.hd_mode_name,
f.hd_exec_status_no,
f.hd_exec_status_name,
f.pd_start_at,
f.pd_active_flag,
f.dly_freq_week_avg,
f.b2_mg,
f.hgb,
f.serum_ca,
f.serum_p,
f.intact_pth,
f.serum_alb,
f.prealb,
f.crp,
f.serum_ferr,
f.transf_sat,
f.idwg_ratio,
f.hd_biom_flag,
f.mhd_active_flag,
f.hd_biom_6m_4item_flag,
f.hd_hbv_hcv_inc_flag,
f.hd_adq_pass_flag,
f.hd_b2m_6m_flag,
f.hd_idwg_pass_flag,
f.hd_avf_long_term_flag,
f.hd_blood_3m_flag,
f.hd_biochem_3m_13item_flag,
f.hd_ipth_6m_flag,
f.hd_iron_6m_flag,
f.hd_prealb_6m_flag,
f.hd_crp_6m_flag,
f.hd_bp_pass_flag,
f.hd_ra_pass_flag,
f.hd_ckdmbd_pass_flag,
f.hd_alb_pass_flag,
f.hospital_area_id,
f.hospital_area_no,
f.hosp_scope_soid,
f.hospital_soid,
f.sys_soid,
f.is_del,
f.created_at,
f.modified_at,
f.sys_data_source,
f.is_sync,
f.local_created_at,
f.local_modified_at,
f.source_table_created_at,
f.local_table_created_at
FROM tmp.tmp_ren_qctag_hd_rec_99_final f
;
```

## 子作业 4 (job536654601797632 - REN_QCTAG_PD_REC_60)

目标表：PUBLIC.REN_QCTAG_PD_REC


```sql
-- ============================================================
-- REN_QCTAG_PD_REC 肾病专业 HDW 抽取脚本
-- 目标表: public.REN_QCTAG_PD_REC
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 增量: ods_win60 等 ODS 表用 lake_modified_at（timestamp）；public 层表的 local_table_created_at 是
--       varchar(64)（形如 'YYYY-MM-DD HH24:MI:SS.mmm'），直接与 ${QCTAG_INCREMENT_TIME} 比较会报
--       operator does not exist: character varying >= date，故比较前一律 CAST 成 timestamp。
-- 口径来源: 肾病专业.xlsx ODS_SQL 列（G 列）
-- ============================================================
-- 口径来源：肾病专业.xlsx ODS_SQL 列 100/101/103/104/109/110/112/113/115-125/130-137 行
-- 腹膜透析患者识别：腹透液标本检验已执行（门诊 138138/138139，住院 145235）
-- 腹膜平衡试验：结算完成 + 收费项目为腹膜平衡试验
-- 完成率判定：管理期内实际检验期数占比不低于 70 个百分点
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_main;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_main
(
source_person_id numeric,
source_person_id_text varchar(64),
source_hospital_soid_text varchar(64),
source_encounter_id numeric,
source_encounter_id_text varchar(64),
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_main
(
source_person_id,
source_person_id_text,
source_hospital_soid_text,
source_encounter_id,
source_encounter_id_text,
source_table_created_at
)
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
     -- 患者主键
lr.person_id AS source_person_id_text,
     -- 患者主键文本
lr.hospital_soid AS source_hospital_soid_text,
     -- 机构主键文本
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
     -- 就诊主键
lr.encounter_id AS source_encounter_id_text,
     -- 就诊主键文本
lr.local_table_created_at -- 源表更新时间
FROM public.medtech_lis_req lr
WHERE
CAST(lr.local_table_created_at AS timestamp) >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CASE 
WHEN lr.person_id ~ '^[0-9]+$' 
THEN CAST(lr.person_id AS NUMERIC) 
END AS source_person_id,
     -- 患者主键
lr.person_id AS source_person_id_text,
     -- 患者主键文本
lr.hospital_soid AS source_hospital_soid_text,
     -- 机构主键文本
CASE 
WHEN lr.encounter_id ~ '^[0-9]+$' 
THEN CAST(lr.encounter_id AS NUMERIC) 
END AS source_encounter_id,
     -- 就诊主键
lr.encounter_id AS source_encounter_id_text,
     -- 就诊主键文本
lr.local_table_created_at -- 源表更新时间
FROM public.medtech_lis_req lr
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
CAST(it.local_table_created_at AS timestamp) >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
s.person_id AS source_person_id,
     -- 患者主键
CAST(s.person_id AS VARCHAR) AS source_person_id_text,
     -- 患者主键文本
CAST(s.hospital_soid AS VARCHAR) AS source_hospital_soid_text,
     -- 机构主键文本
sd.encounter_id AS source_encounter_id,
     -- 就诊主键
CAST(sd.encounter_id AS VARCHAR) AS source_encounter_id_text,
     -- 就诊主键文本
TO_CHAR(s.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') -- 源表更新时间
FROM ods_win60.settlement s
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
WHERE
(
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CASE 
WHEN q.person_id ~ '^[0-9]+$' 
THEN CAST(q.person_id AS NUMERIC) 
END AS source_person_id,
     -- 患者主键
q.person_id AS source_person_id_text,
     -- 患者主键文本
q.hospital_soid AS source_hospital_soid_text,
     -- 机构主键文本
CASE 
WHEN q.encounter_id ~ '^[0-9]+$' 
THEN CAST(q.encounter_id AS NUMERIC) 
END AS source_encounter_id,
     -- 就诊主键
q.encounter_id AS source_encounter_id_text,
     -- 就诊主键文本
q.local_table_created_at -- 源表更新时间
FROM public.dial_patient_qc q
WHERE
CAST(q.local_table_created_at AS timestamp) >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_main_key ON tmp.tmp_ren_qctag_pd_rec_main(source_person_id_text,
     source_hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_01_visit;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_01_visit
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
visit_at timestamp,
record_type varchar(16),
encounter_type_code varchar(64),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
hospital_area_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_01_visit
(
person_id_text,
hospital_soid_text,
encounter_id_text,
visit_at,
record_type,
encounter_type_code,
dept_id,
dept_no,
dept_name,
full_name,
birth_date,
gender_code,
hospital_area_id,
hosp_scope_soid,
hospital_soid,
source_table_created_at
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
lr.encounter_id AS encounter_id_text,
     -- 就诊主键文本
lr.req_at AS visit_at,
     -- 标本申请时间
CAST(
CASE 
WHEN lr.encounter_type_code = '138139' 
THEN '急诊' 
ELSE '门诊' 
END AS VARCHAR(16)) AS record_type,
     -- 就诊类别
lr.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
lr.req_dept_code AS dept_id,
     -- 申请科室代码
lr.req_dept_no AS dept_no,
     -- 申请科室编号
lr.req_dept_name AS dept_name,
     -- 申请科室名称
lr.full_name AS full_name,
     -- 患者姓名
CAST(r.birth_date AS DATE) AS birth_date,
     -- 出生日期
CAST(r.gender_code AS VARCHAR) AS gender_code,
     -- 性别代码
m.source_hospital_soid_text AS hospital_area_id,
     -- 院区标识（检验申请表无独立院区字段，取机构标识）
COALESCE(org.id,
     '1') AS hosp_scope_soid,
     -- 医疗机构SOID
hos.id AS hospital_soid,
     -- 院区SOID
m.source_table_created_at AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_pd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.outpatient_record r
ON m.source_encounter_id = r.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('138138',
     '138139')
UNION ALL
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
lr.encounter_id AS encounter_id_text,
     -- 就诊主键文本
lr.req_at AS visit_at,
     -- 标本申请时间
CAST('住院' AS VARCHAR(16)) AS record_type,
     -- 就诊类别
lr.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
lr.req_dept_code AS dept_id,
     -- 申请科室代码
lr.req_dept_no AS dept_no,
     -- 申请科室编号
lr.req_dept_name AS dept_name,
     -- 申请科室名称
ir.full_name AS full_name,
     -- 患者姓名
CAST(ir.birth_date AS DATE) AS birth_date,
     -- 出生日期
CAST(ir.gender_code AS VARCHAR) AS gender_code,
     -- 性别代码
m.source_hospital_soid_text AS hospital_area_id,
     -- 院区标识（检验申请表无独立院区字段，取机构标识）
COALESCE(org.id,
     '1') AS hosp_scope_soid,
     -- 医疗机构SOID
hos.id AS hospital_soid,
     -- 院区SOID
m.source_table_created_at AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_pd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_encounter_id_text = lr.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON m.source_encounter_id = ir.encounter_id
LEFT JOIN public.basedata_organization hos
ON m.source_hospital_soid_text = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON m.source_hospital_soid_text = org.code
AND org.is_del = '0'
WHERE
COALESCE(lr.is_del,
     0) = 0
AND lr.specimen_name LIKE '%腹%透%液%'
AND lr.req_status_name = '已执行'
AND lr.req_at IS NOT NULL
AND lr.encounter_type_code IN ('145235')
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_01_key ON tmp.tmp_ren_qctag_pd_rec_01_visit(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_02_seg;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_02_seg
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
pd_start_at timestamp,
pd_dialysis_at timestamp,
visit_cnt integer,
pd_active_flag varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_02_seg
(
person_id_text,
hospital_soid_text,
pd_start_at,
pd_dialysis_at,
visit_cnt,
pd_active_flag
)
SELECT
v.person_id_text AS person_id_text,
     -- 患者主键文本
v.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
MIN(v.visit_at) AS pd_start_at,
     -- 本管理段首次腹透评价时间
MAX(v.visit_at) AS pd_dialysis_at,
     -- 本管理段末次腹透评价时间
CAST(COUNT(DISTINCT CAST(v.visit_at AS DATE)) AS INTEGER) AS visit_cnt,
     -- 本管理段腹透评价次数
CAST(
CASE 
WHEN COUNT(*) > 0 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_active_flag -- 在透标志
FROM tmp.tmp_ren_qctag_pd_rec_01_visit v
GROUP BY
v.person_id_text,
v.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_02_key ON tmp.tmp_ren_qctag_pd_rec_02_seg(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_02b_person;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_02b_person
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
record_type varchar(16),
encounter_type_code varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
hospital_area_id varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
source_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_02b_person
(
person_id_text,
hospital_soid_text,
encounter_id_text,
record_type,
encounter_type_code,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
hospital_area_id,
hosp_scope_soid,
hospital_soid,
source_table_created_at
)
SELECT DISTINCT ON (v.person_id_text,
     v.hospital_soid_text)
v.person_id_text AS person_id_text,
     -- 患者主键文本
v.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
v.encounter_id_text AS encounter_id_text,
     -- 末次腹透就诊主键文本
v.record_type AS record_type,
     -- 末次腹透就诊类别
v.encounter_type_code AS encounter_type_code,
     -- 就诊类型代码
v.full_name AS full_name,
     -- 患者姓名
v.birth_date AS birth_date,
     -- 出生日期
v.gender_code AS gender_code,
     -- 性别代码
gs.value_no AS gender_no,
     -- 性别编号
gs.value_desc AS gender_name,
     -- 性别名称
v.dept_id AS dept_id,
     -- 末次申请科室代码
v.dept_no AS dept_no,
     -- 末次申请科室编号
v.dept_name AS dept_name,
     -- 末次申请科室名称
v.hospital_area_id AS hospital_area_id,
     -- 院区标识
v.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
v.hospital_soid AS hospital_soid,
     -- 院区SOID
v.source_table_created_at AS source_table_created_at -- 源表更新时间
FROM tmp.tmp_ren_qctag_pd_rec_01_visit v
LEFT JOIN public.value_set gs
ON CAST(v.gender_code AS VARCHAR) = gs.value_id
ORDER BY
v.person_id_text,
v.hospital_soid_text,
v.visit_at DESC
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_02b_key ON tmp.tmp_ren_qctag_pd_rec_02b_person(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_03_lis_item;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_03_lis_item
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
req_at timestamp,
is_cbc integer,
is_b2mg integer,
is_ipth integer,
is_iron integer,
is_prealb integer,
is_crp integer,
is_biochem integer
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_03_lis_item
(
person_id_text,
hospital_soid_text,
encounter_id_text,
req_at,
is_cbc,
is_b2mg,
is_ipth,
is_iron,
is_prealb,
is_crp,
is_biochem
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
lr.encounter_id AS encounter_id_text,
     -- 检验就诊主键文本
lr.req_at AS req_at,
     -- 检验申请时间
CASE 
WHEN it.item_name LIKE '%血常规%' 
OR it.item_name LIKE '%血细胞分析%' 
THEN 1 
ELSE 0 
END AS is_cbc,
     -- 血常规检验项目
CASE 
WHEN it.item_name LIKE '%β2微球蛋白%' 
OR UPPER(it.item_name) LIKE '%B2MG%' 
THEN 1 
ELSE 0 
END AS is_b2mg,
     -- β2微球蛋白检验项目
CASE 
WHEN UPPER(it.item_name) LIKE '%IPTH%' 
OR it.item_name LIKE '%甲状旁腺%' 
THEN 1 
ELSE 0 
END AS is_ipth,
     -- iPTH检验项目
CASE 
WHEN it.item_name LIKE '%铁蛋白%' 
OR UPPER(it.item_name) LIKE '%FERR%'
OR it.item_name LIKE '%转铁蛋白%' 
OR UPPER(it.item_name) LIKE '%TS%' 
THEN 1 
ELSE 0 
END AS is_iron,
     -- 铁蛋白和转铁蛋白饱和度项目
CASE 
WHEN it.item_name LIKE '%前白蛋白%' 
THEN 1 
ELSE 0 
END AS is_prealb,
     -- 前白蛋白检验项目
CASE 
WHEN UPPER(it.item_name) LIKE '%CRP%' 
OR it.item_name LIKE '%C反应蛋白%' 
THEN 1 
ELSE 0 
END AS is_crp,
     -- C反应蛋白检验项目
CASE 
WHEN it.item_name LIKE '%白蛋白%' 
OR it.item_name LIKE '%肌酐%' 
OR it.item_name LIKE '%钙%'
OR it.item_name LIKE '%磷%' 
THEN 1 
ELSE 0 
END AS is_biochem -- 血液生化检验项目
FROM tmp.tmp_ren_qctag_pd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_req_item it
ON lr.medtech_lis_req_id = it.medtech_lis_req_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(it.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_03_key ON tmp.tmp_ren_qctag_pd_rec_03_lis_item(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_04_lis_result;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_04_lis_result
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
encounter_id_text varchar(64),
req_at timestamp,
item_code varchar(16),
labtest_result numeric(9,
    2),
labtest_result_text varchar(500),
labtest_result_unit varchar(64),
is_biom4 integer,
is_hbvhcv integer
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_04_lis_result
(
person_id_text,
hospital_soid_text,
encounter_id_text,
req_at,
item_code,
labtest_result,
labtest_result_text,
labtest_result_unit,
is_biom4,
is_hbvhcv
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
rr.encounter_id AS encounter_id_text,
     -- 检验就诊主键文本
lr.req_at AS req_at,
     -- 检验申请时间
CAST(
CASE
WHEN rr.labtest_index_name LIKE '%血红蛋白%' 
THEN 'HGB'
WHEN rr.labtest_index_name LIKE '%白蛋白%' 
OR UPPER(rr.labtest_index_name) LIKE '%ALB%' 
THEN 'ALB'
WHEN rr.labtest_index_name LIKE '%血钙%' 
OR rr.labtest_index_name LIKE '%血清钙%'
OR rr.labtest_index_name LIKE '%总钙%' 
THEN 'CA'
WHEN rr.labtest_index_name LIKE '%血磷%' 
OR rr.labtest_index_name LIKE '%无机磷%'
OR rr.labtest_index_name LIKE '%血清磷%' 
THEN 'P'
WHEN UPPER(rr.labtest_index_name) LIKE '%PTH%' 
OR rr.labtest_index_name LIKE '%甲状旁腺%' 
THEN 'IPTH'
WHEN rr.labtest_index_name LIKE '%β2微球蛋白%' 
THEN 'B2MG'
WHEN rr.labtest_index_name LIKE '%铁蛋白%' 
THEN 'FERR'
WHEN rr.labtest_index_name LIKE '%转铁蛋白饱和度%' 
THEN 'TSAT'
WHEN rr.labtest_index_name LIKE '%前白蛋白%' 
THEN 'PREALB'
WHEN UPPER(rr.labtest_index_name) LIKE '%CRP%' 
OR rr.labtest_index_name LIKE '%C反应蛋白%' 
THEN 'CRP'
END AS VARCHAR(16)) AS item_code,
     -- 检验项目归类编码
-- 检验结果数值：只取纯数值；定性结果（阳性/阴性）、带比较符（<0.01）、
-- 科学计数法、以及绝对值超出 numeric(9,
    2) 上限（>=10^7，如日期/条码误入）一律置 NULL，
-- 原文完整保留在 labtest_result_text，避免 numeric field overflow 中断整批抽取
CAST(
CASE
WHEN TRIM(rr.labtest_result) ~ '^[+-]?[0-9]+(\.[0-9]+)?$'
THEN 
CASE
WHEN ROUND(CAST(TRIM(rr.labtest_result) AS NUMERIC),
     2)
BETWEEN -9999999.99 
AND 9999999.99
THEN TRIM(rr.labtest_result)
END
END AS NUMERIC(9,
    2)) AS labtest_result,
CAST(rr.labtest_result AS VARCHAR(500)) AS labtest_result_text,
     -- 检验结果原文
REPLACE(UPPER(TRIM(rr.labtest_result_unit)),
     '／',
     '/') AS labtest_result_unit,
     -- 检验结果单位
CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎|梅毒|艾滋'
OR rr.labtest_index_name ~ 'HCV|HBV|A-TP|HIV' 
THEN 1 
ELSE 0 
END AS is_biom4,
     -- 血源性传染病标志物检验
CASE 
WHEN rr.labtest_index_name ~ '乙型肝炎|丙型肝炎'
OR rr.labtest_index_name ~ 'HCV|HBV' 
THEN 1 
ELSE 0 
END AS is_hbvhcv -- 乙肝丙肝检验
FROM tmp.tmp_ren_qctag_pd_rec_main m
INNER JOIN public.medtech_lis_req lr
ON m.source_person_id_text = lr.person_id
INNER JOIN public.medtech_lis_report_result rr
ON lr.encounter_id = rr.encounter_id
WHERE
COALESCE(lr.is_del,
     0) = 0
AND COALESCE(rr.is_del,
     0) = 0
AND lr.req_at IS NOT NULL
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_04_key ON tmp.tmp_ren_qctag_pd_rec_04_lis_result(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_05_item_stat;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_05_item_stat
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
cbc_quarter_cnt integer,
biochem_quarter_cnt integer,
b2mg_half_cnt integer,
ipth_half_cnt integer,
iron_half_cnt integer,
prealb_half_cnt integer,
crp_half_cnt integer
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_05_item_stat
(
person_id_text,
hospital_soid_text,
cbc_quarter_cnt,
biochem_quarter_cnt,
b2mg_half_cnt,
ipth_half_cnt,
iron_half_cnt,
prealb_half_cnt,
crp_half_cnt
)
SELECT
i.person_id_text AS person_id_text,
     -- 患者主键文本
i.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_cbc = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS cbc_quarter_cnt,
     -- 血常规有检验的季度数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_biochem = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || CAST(EXTRACT(QUARTER 
FROM i.req_at) AS VARCHAR) 
END) AS INTEGER) AS biochem_quarter_cnt,
     -- 血液生化有检验的季度数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_b2mg = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS b2mg_half_cnt,
     -- β2微球蛋白有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_ipth = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS ipth_half_cnt,
     -- iPTH有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_iron = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS iron_half_cnt,
     -- 铁蛋白转铁蛋白饱和度有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_prealb = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS prealb_half_cnt,
     -- 前白蛋白有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN i.is_crp = 1
THEN TO_CHAR(i.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM i.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS crp_half_cnt -- C反应蛋白有检验的半年数
FROM tmp.tmp_ren_qctag_pd_rec_03_lis_item i
GROUP BY
i.person_id_text,
i.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_05_key ON tmp.tmp_ren_qctag_pd_rec_05_item_stat(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_06_result_stat;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_06_result_stat
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
biom_cnt integer,
biom_half_cnt integer,
hbvhcv_pos_cnt integer,
b2_mg numeric(9,
    2),
hgb numeric(9,
    2),
hgb_unit varchar(64),
serum_ca numeric(9,
    2),
serum_ca_unit varchar(64),
serum_p numeric(9,
    2),
serum_p_unit varchar(64),
intact_pth numeric(9,
    2),
intact_pth_unit varchar(64),
serum_alb numeric(9,
    2),
prealb numeric(9,
    2),
crp numeric(9,
    2),
serum_ferr numeric(9,
    2),
transf_sat numeric(9,
    2)
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_06_result_stat
(
person_id_text,
hospital_soid_text,
biom_cnt,
biom_half_cnt,
hbvhcv_pos_cnt,
b2_mg,
hgb,
hgb_unit,
serum_ca,
serum_ca_unit,
serum_p,
serum_p_unit,
intact_pth,
intact_pth_unit,
serum_alb,
prealb,
crp,
serum_ferr,
transf_sat
)
SELECT
r.person_id_text AS person_id_text,
     -- 患者主键文本
r.hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1 
THEN r.req_at 
END) AS INTEGER) AS biom_cnt,
     -- 传染病标志物检验次数
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_biom4 = 1
THEN TO_CHAR(r.req_at,
     'YYYY') || 
CASE 
WHEN EXTRACT(MONTH 
FROM r.req_at) <= 6 
THEN '1' 
ELSE '2' 
END 
END) AS INTEGER) AS biom_half_cnt,
     -- 传染病标志物有检验的半年数
CAST(COUNT(DISTINCT 
CASE 
WHEN r.is_hbvhcv = 1
AND r.labtest_result_text ~ '阳' 
THEN r.req_at 
END) AS INTEGER) AS hbvhcv_pos_cnt,
     -- 乙肝丙肝阳性结果次数
MAX(
CASE 
WHEN r.item_code = 'B2MG' 
THEN r.labtest_result 
END) AS b2_mg,
     -- β2微球蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result 
END) AS hgb,
     -- 血红蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'HGB' 
THEN r.labtest_result_unit 
END) AS hgb_unit,
     -- 血红蛋白单位
MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result 
END) AS serum_ca,
     -- 血清钙最近值
MAX(
CASE 
WHEN r.item_code = 'CA' 
THEN r.labtest_result_unit 
END) AS serum_ca_unit,
     -- 血清钙单位
MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result 
END) AS serum_p,
     -- 血清磷最近值
MAX(
CASE 
WHEN r.item_code = 'P' 
THEN r.labtest_result_unit 
END) AS serum_p_unit,
     -- 血清磷单位
MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result 
END) AS intact_pth,
     -- 甲状旁腺激素最近值
MAX(
CASE 
WHEN r.item_code = 'IPTH' 
THEN r.labtest_result_unit 
END) AS intact_pth_unit,
     -- 甲状旁腺激素单位
MAX(
CASE 
WHEN r.item_code = 'ALB' 
THEN r.labtest_result 
END) AS serum_alb,
     -- 血清白蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'PREALB' 
THEN r.labtest_result 
END) AS prealb,
     -- 前白蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'CRP' 
THEN r.labtest_result 
END) AS crp,
     -- C反应蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'FERR' 
THEN r.labtest_result 
END) AS serum_ferr,
     -- 血清铁蛋白最近值
MAX(
CASE 
WHEN r.item_code = 'TSAT' 
THEN r.labtest_result 
END) AS transf_sat -- 转铁蛋白饱和度最近值
FROM tmp.tmp_ren_qctag_pd_rec_04_lis_result r
GROUP BY
r.person_id_text,
r.hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_06_key ON tmp.tmp_ren_qctag_pd_rec_06_result_stat(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_07_pet;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_07_pet
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
pet_half_cnt integer,
pet_test_at timestamp
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_07_pet
(
person_id_text,
hospital_soid_text,
pet_half_cnt,
pet_test_at
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(COUNT(DISTINCT TO_CHAR(s.settled_at,
     'YYYY')
|| 
CASE 
WHEN EXTRACT(MONTH 
FROM s.settled_at) <= 6 
THEN '1' 
ELSE '2' 
END) AS INTEGER) AS pet_half_cnt,
     -- 腹膜平衡试验有记录的半年数
MAX(s.settled_at) AS pet_test_at -- 末次腹膜平衡试验时间
FROM tmp.tmp_ren_qctag_pd_rec_main m
INNER JOIN ods_win60.settlement s
ON m.source_person_id = s.person_id
INNER JOIN ods_win60.settlement_detail sd
ON s.settlement_id = sd.settlement_id
AND s.hospital_soid = sd.hospital_soid
WHERE
s.settlement_status = 952093
AND COALESCE(s.lake_del_flag,
     0) = 0
AND COALESCE(sd.lake_del_flag,
     0) = 0
AND (
sd.national_catalog_product_no IN ('003110000050000-311000005')
OR sd.commodity_name_chinese LIKE '%腹膜平衡试验%'
)
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
;
CREATE INDEX idx_tmp_ren_qctag_pd_rec_07_key ON tmp.tmp_ren_qctag_pd_rec_07_pet(person_id_text,
     hospital_soid_text);
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_08_qc;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_08_qc
(
person_id_text varchar(64),
hospital_soid_text varchar(64),
ktv_ccr_flag varchar(8),
bp_flag varchar(8)
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_08_qc
(
person_id_text,
hospital_soid_text,
ktv_ccr_flag,
bp_flag
)
SELECT
m.source_person_id_text AS person_id_text,
     -- 患者主键文本
m.source_hospital_soid_text AS hospital_soid_text,
     -- 机构主键文本
CAST(MAX(q.ktv_ccr_control_flag) AS VARCHAR(8)) AS ktv_ccr_flag,
     -- 尿素清除指数与总内生肌酐清除率达标标志
CAST(MAX(q.bp_control_flag) AS VARCHAR(8)) AS bp_flag -- 血压控制达标标志
FROM tmp.tmp_ren_qctag_pd_rec_main m
INNER JOIN public.dial_patient_qc q
ON m.source_person_id_text = q.person_id
WHERE
COALESCE(q.is_del,
     0) = 0
GROUP BY
m.source_person_id_text,
m.source_hospital_soid_text
;
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_pd_rec_99_final;
CREATE TABLE tmp.tmp_ren_qctag_pd_rec_99_final
(
pd_rec_id varchar(64),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
pd_dialysis_at timestamp,
pd_exec_status_no varchar(32),
pd_exec_status_name varchar(64),
pd_start_at timestamp,
pd_active_flag varchar(8),
b2_microglobulin numeric(9,
    2),
hgb numeric(9,
    2),
serum_ca numeric(9,
    2),
serum_p numeric(9,
    2),
intact_pth numeric(9,
    2),
serum_alb numeric(9,
    2),
prealb numeric(9,
    2),
crp numeric(9,
    2),
serum_ferritin numeric(9,
    2),
transferrin_sat numeric(9,
    2),
pet_test_at timestamp,
pd_adq_pass_flag varchar(8),
pd_b2m_6m_flag varchar(8),
pd_pet_6m_flag varchar(8),
pd_blood_3m_flag varchar(8),
pd_biochem_3m_13_flag varchar(8),
pd_ipth_6m_flag varchar(8),
pd_iron_6m_flag varchar(8),
pd_prealb_6m_flag varchar(8),
pd_crp_6m_flag varchar(8),
pd_bp_pass_flag varchar(8),
pd_ra_pass_flag varchar(8),
pd_ckdmbd_pass_flag varchar(8),
pd_alb_pass_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_ren_qctag_pd_rec_99_final
(
pd_rec_id,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
pd_dialysis_at,
pd_exec_status_no,
pd_exec_status_name,
pd_start_at,
pd_active_flag,
b2_microglobulin,
hgb,
serum_ca,
serum_p,
intact_pth,
serum_alb,
prealb,
crp,
serum_ferritin,
transferrin_sat,
pet_test_at,
pd_adq_pass_flag,
pd_b2m_6m_flag,
pd_pet_6m_flag,
pd_blood_3m_flag,
pd_biochem_3m_13_flag,
pd_ipth_6m_flag,
pd_iron_6m_flag,
pd_prealb_6m_flag,
pd_crp_6m_flag,
pd_bp_pass_flag,
pd_ra_pass_flag,
pd_ckdmbd_pass_flag,
pd_alb_pass_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
CAST(p.person_id_text || '_' || TO_CHAR(s.pd_start_at,
     'YYYYMMDDHH24MISS') AS VARCHAR(64)) AS pd_rec_id,
     -- 腹膜透析记录ID
p.person_id_text AS person_id,
     -- 患者ID
p.full_name AS full_name,
     -- 患者姓名
p.birth_date AS birth_date,
     -- 出生日期
p.gender_code AS gender_code,
     -- 性别代码
p.gender_no AS gender_no,
     -- 性别编号
p.gender_name AS gender_name,
     -- 性别名称
p.dept_id AS dept_id,
     -- 科室ID
p.dept_no AS dept_no,
     -- 科室编号
p.dept_name AS dept_name,
     -- 科室名称
s.pd_dialysis_at AS pd_dialysis_at,
     -- 末次腹透评价时间
CAST('952093' AS VARCHAR(32)) AS pd_exec_status_no,
     -- 执行状态代码
CAST('结算完成' AS VARCHAR(64)) AS pd_exec_status_name,
     -- 执行状态名称
s.pd_start_at AS pd_start_at,
     -- 本次管理开始时间
s.pd_active_flag AS pd_active_flag,
     -- 在透标志
rs.b2_mg AS b2_microglobulin,
     -- β2微球蛋白
rs.hgb AS hgb,
     -- 血红蛋白
rs.serum_ca AS serum_ca,
     -- 血清钙
rs.serum_p AS serum_p,
     -- 血清磷
rs.intact_pth AS intact_pth,
     -- 全段甲状旁腺激素
rs.serum_alb AS serum_alb,
     -- 血清白蛋白
rs.prealb AS prealb,
     -- 前白蛋白
rs.crp AS crp,
     -- C反应蛋白
rs.serum_ferr AS serum_ferritin,
     -- 血清铁蛋白
rs.transf_sat AS transferrin_sat,
     -- 转铁蛋白饱和度
pe.pet_test_at AS pet_test_at,
     -- 末次腹膜平衡试验时间
COALESCE(qc.ktv_ccr_flag,
     '98176') AS pd_adq_pass_flag,
     -- 尿素清除指数与总内生肌酐清除率达标标志
CAST(
CASE 
WHEN COALESCE(it.b2mg_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_b2m_6m_flag,
     -- 每6个月β2微球蛋白检验完成标志
CAST(
CASE 
WHEN COALESCE(pe.pet_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_pet_6m_flag,
     -- 每6个月腹膜平衡试验完成标志
CAST(
CASE 
WHEN COALESCE(it.cbc_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_blood_3m_flag,
     -- 每3个月血常规检验完成标志
CAST(
CASE 
WHEN COALESCE(it.biochem_quarter_cnt,
     0) * 100.0 / 4 >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_biochem_3m_13_flag,
     -- 每3个月血液生化检验完成标志
CAST(
CASE 
WHEN COALESCE(it.ipth_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_ipth_6m_flag,
     -- 每6个月iPTH检验完成标志
CAST(
CASE 
WHEN COALESCE(it.iron_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_iron_6m_flag,
     -- 每6个月铁蛋白转铁蛋白饱和度检验完成标志
CAST(
CASE 
WHEN COALESCE(it.prealb_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_prealb_6m_flag,
     -- 每6个月血清前白蛋白检验完成标志
CAST(
CASE 
WHEN COALESCE(it.crp_half_cnt,
     0) * 100.0 / NULLIF(
CASE 
WHEN EXTRACT(MONTH 
FROM s.pd_dialysis_at) <= 6 
THEN 1 
ELSE 2 
END,
     0) >= 70
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_crp_6m_flag,
     -- 每6个月C反应蛋白检验完成标志
COALESCE(qc.bp_flag,
     '98176') AS pd_bp_pass_flag,
     -- 血压控制达标标志
CAST(
CASE 
WHEN rs.hgb >= 110 
AND rs.hgb_unit = 'G/L' 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_ra_pass_flag,
     -- 肾性贫血控制达标标志
CAST(
CASE 
WHEN rs.serum_ca BETWEEN 2.10 
AND 2.50 
AND rs.serum_ca_unit = 'MMOL/L'
AND rs.serum_p BETWEEN 1.13 
AND 1.78 
AND rs.serum_p_unit = 'MMOL/L'
AND rs.intact_pth BETWEEN 2.60 
AND 83.70 
AND rs.intact_pth_unit = 'PMOL/L'
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_ckdmbd_pass_flag,
     -- CKD-MBD指标控制达标标志
CAST(
CASE 
WHEN rs.serum_alb >= 35 
THEN '98175' 
ELSE '98176' 
END AS VARCHAR(8)) AS pd_alb_pass_flag,
     -- 血清白蛋白达标标志
p.hospital_area_id AS hospital_area_id,
     -- 院区ID
p.hospital_area_id AS hospital_area_no,
     -- 院区编号（源无独立院区编号，取院区标识）
p.hosp_scope_soid AS hosp_scope_soid,
     -- 医疗机构SOID
p.hospital_soid AS hospital_soid,
     -- 院区SOID
CAST('WIN60' AS VARCHAR(64)) AS sys_soid,
     -- 系统SOID
CAST(0 AS SMALLINT) AS is_del,
     -- 删除标志
CLOCK_TIMESTAMP() AS created_at,
     -- 创建时间
CLOCK_TIMESTAMP() AS modified_at,
     -- 修改时间
CAST('WIN60' AS VARCHAR(32)) AS sys_data_source,
     -- 系统数据来源
CAST('0' AS VARCHAR(8)) AS is_sync,
     -- 同步标志
CLOCK_TIMESTAMP() AS local_created_at,
     -- 本地创建时间
CLOCK_TIMESTAMP() AS local_modified_at,
     -- 本地修改时间
p.source_table_created_at AS source_table_created_at,
     -- 源表创建时间
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_ren_qctag_pd_rec_02_seg s
INNER JOIN tmp.tmp_ren_qctag_pd_rec_02b_person p
ON s.person_id_text = p.person_id_text
AND s.hospital_soid_text = p.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_pd_rec_05_item_stat it
ON s.person_id_text = it.person_id_text
AND s.hospital_soid_text = it.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_pd_rec_06_result_stat rs
ON s.person_id_text = rs.person_id_text
AND s.hospital_soid_text = rs.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_pd_rec_07_pet pe
ON s.person_id_text = pe.person_id_text
AND s.hospital_soid_text = pe.hospital_soid_text
LEFT JOIN tmp.tmp_ren_qctag_pd_rec_08_qc qc
ON s.person_id_text = qc.person_id_text
AND s.hospital_soid_text = qc.hospital_soid_text
;
DELETE 
FROM public.ren_qctag_pd_rec t
USING tmp.tmp_ren_qctag_pd_rec_main m
WHERE
t.person_id = m.source_person_id_text
AND t.hosp_scope_soid = m.source_hospital_soid_text
;
INSERT INTO public.ren_qctag_pd_rec
(
pd_rec_id,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
dept_id,
dept_no,
dept_name,
pd_dialysis_at,
pd_exec_status_no,
pd_exec_status_name,
pd_start_at,
pd_active_flag,
b2_microglobulin,
hgb,
serum_ca,
serum_p,
intact_pth,
serum_alb,
prealb,
crp,
serum_ferritin,
transferrin_sat,
pet_test_at,
pd_adq_pass_flag,
pd_b2m_6m_flag,
pd_pet_6m_flag,
pd_blood_3m_flag,
pd_biochem_3m_13_flag,
pd_ipth_6m_flag,
pd_iron_6m_flag,
pd_prealb_6m_flag,
pd_crp_6m_flag,
pd_bp_pass_flag,
pd_ra_pass_flag,
pd_ckdmbd_pass_flag,
pd_alb_pass_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.pd_rec_id,
f.person_id,
f.full_name,
f.birth_date,
f.gender_code,
f.gender_no,
f.gender_name,
f.dept_id,
f.dept_no,
f.dept_name,
f.pd_dialysis_at,
f.pd_exec_status_no,
f.pd_exec_status_name,
f.pd_start_at,
f.pd_active_flag,
f.b2_microglobulin,
f.hgb,
f.serum_ca,
f.serum_p,
f.intact_pth,
f.serum_alb,
f.prealb,
f.crp,
f.serum_ferritin,
f.transferrin_sat,
f.pet_test_at,
f.pd_adq_pass_flag,
f.pd_b2m_6m_flag,
f.pd_pet_6m_flag,
f.pd_blood_3m_flag,
f.pd_biochem_3m_13_flag,
f.pd_ipth_6m_flag,
f.pd_iron_6m_flag,
f.pd_prealb_6m_flag,
f.pd_crp_6m_flag,
f.pd_bp_pass_flag,
f.pd_ra_pass_flag,
f.pd_ckdmbd_pass_flag,
f.pd_alb_pass_flag,
f.hospital_area_id,
f.hospital_area_no,
f.hosp_scope_soid,
f.hospital_soid,
f.sys_soid,
f.is_del,
f.created_at,
f.modified_at,
f.sys_data_source,
f.is_sync,
f.local_created_at,
f.local_modified_at,
f.source_table_created_at,
f.local_table_created_at
FROM tmp.tmp_ren_qctag_pd_rec_99_final f
;
```

