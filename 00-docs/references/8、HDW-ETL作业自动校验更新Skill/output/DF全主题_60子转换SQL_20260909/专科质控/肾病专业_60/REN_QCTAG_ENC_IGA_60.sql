-- group: QC-肾病专业
-- job_id: 500765067563231234
-- job_name: REN_QCTAG_ENC_IGA_60
-- job_update_time: 2026-06-25 21:42:22
-- exported_at: 2026-07-07T10:28:08
-- REN_QCTAG_ENC_IGA HDW ODS extraction
-- source schema ods target schema public
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_main;

CREATE TABLE tmp.tmp_ren_qctag_enc_iga_main
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    source_person_id numeric,
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_ren_qctag_enc_iga_main
(
    source_encounter_id,
    source_hospital_soid,
    source_person_id,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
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
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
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
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
INNER JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON ie.encounter_id = bill.encounter_id
    AND ie.hospital_soid = bill.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_emr_section_data_element de
    ON ie.encounter_id = de.encounter_id
    AND ie.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.chart_item_value civ
    ON ie.encounter_id = civ.encounter_id
    AND ie.hospital_soid = civ.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.exam_task et
    ON ie.encounter_id = et.exam_encounter_id
    AND ie.hospital_soid = et.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    et.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.exam_task et
    ON ie.encounter_id = et.exam_encounter_id
    AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er
    ON et.exam_task_id = er.exam_task_id
    AND et.hospital_soid = er.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    er.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_main_key ON tmp.tmp_ren_qctag_enc_iga_main(source_encounter_id, source_hospital_soid);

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
    m.source_person_id,
    m.ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    ie.full_name AS FULL_NAME,
    ie.birth_date AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(ie.first_admitted_to_ward_at, ie.admitted_at, ie.created_at) AS RECORD_AT,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    ie.current_dept_no AS DEPT_NO,
    ie.current_dept_name AS DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    COALESCE(ie.is_del, 0) AS IS_DEL,
    ie.created_at AS CREATED_AT,
    TO_CHAR(ie.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_01_key ON tmp.tmp_ren_qctag_enc_iga_01_base(source_encounter_id, source_hospital_soid);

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
    CASE WHEN MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 AND (CAST(dx.diagnosis_code AS VARCHAR) LIKE 'N02.2%' OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'N02.2%' OR dx.diagnosis_desc LIKE '%IgA%' OR dx.diagnosis_desc LIKE '%免疫球蛋白A%') THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_MAIN_DX_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.source_encounter_id = dx.encounter_id
    AND m.source_hospital_soid = dx.hospital_soid
WHERE
    COALESCE(dx.lake_del_flag, dx.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_02_key ON tmp.tmp_ren_qctag_enc_iga_02_dx(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_03_surg;

CREATE TABLE tmp.tmp_ren_qctag_enc_iga_03_surg
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    REN_BIOPSY_AT timestamp,
    REN_BIOPSY_FLAG varchar(8),
    IGA_BIOPSY_SEV_COMPL_FLAG varchar(8)
);

INSERT INTO tmp.tmp_ren_qctag_enc_iga_03_surg
(
    source_encounter_id,
    source_hospital_soid,
    REN_BIOPSY_AT,
    REN_BIOPSY_FLAG,
    IGA_BIOPSY_SEV_COMPL_FLAG
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(CASE WHEN op.designedoptcode LIKE '55.23%' OR op.designedoptname LIKE '%肾%活检%' OR op.designedoptname LIKE '%肾穿刺%' OR ar.realopername LIKE '%肾%活检%' OR ar.realopername LIKE '%肾穿刺%' THEN CAST(NULLIF(ar.operstarttime, '') AS TIMESTAMP) END) AS REN_BIOPSY_AT,
    CASE WHEN MAX(CASE WHEN op.designedoptcode LIKE '55.23%' OR op.designedoptname LIKE '%肾%活检%' OR op.designedoptname LIKE '%肾穿刺%' OR ar.realopername LIKE '%肾%活检%' OR ar.realopername LIKE '%肾穿刺%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS REN_BIOPSY_FLAG,
    CASE WHEN MAX(CASE WHEN ar.summarycontent LIKE '%严重并发症%' OR ar.summarycontent LIKE '%大出血%' OR ar.summarycontent LIKE '%血肿%' OR ar.summarycontent LIKE '%感染%' OR ar.summarycontent LIKE '%休克%' OR ar.summarycontent LIKE '%死亡%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_BIOPSY_SEV_COMPL_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
WHERE
    COALESCE(op.lake_del_flag, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_03_key ON tmp.tmp_ren_qctag_enc_iga_03_surg(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_04_emr_source;

CREATE TABLE tmp.tmp_ren_qctag_enc_iga_04_emr_source
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    rpt_id varchar(64),
    rpt_no varchar(64),
    record_at timestamp,
    item_name varchar(256),
    item_num numeric(18,4),
    emr_text text
);

INSERT INTO tmp.tmp_ren_qctag_enc_iga_04_emr_source
(
    source_encounter_id,
    source_hospital_soid,
    rpt_id,
    rpt_no,
    record_at,
    item_name,
    item_num,
    emr_text
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    CAST(ec.inp_emr_content_id AS VARCHAR) AS rpt_id,
    CAST(ec.inp_emr_content_id AS VARCHAR) AS rpt_no,
    COALESCE(ec.created_at, ec.modified_at) AS record_at,
    CASE WHEN 1 = 0 THEN '无结构化元素' END AS item_name,
    CASE WHEN 1 = 0 THEN 0::numeric(18,4) END AS item_num,
    ec.inp_emr_content_plain_text AS emr_text
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.source_encounter_id = ec.encounter_id
    AND m.source_hospital_soid = ec.hospital_soid
WHERE
    COALESCE(ec.lake_del_flag, ec.is_del, 0) = 0
UNION ALL
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    CAST(de.inp_emr_data_element_id AS VARCHAR) AS rpt_id,
    CAST(de.inp_emr_data_element_id AS VARCHAR) AS rpt_no,
    COALESCE(de.created_at, de.modified_at) AS record_at,
    de.inp_emr_data_element_name AS item_name,
    de.data_element_value_num AS item_num,
    CASE WHEN 1 = 0 THEN '无病历正文' END AS emr_text
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inp_emr_section_data_element de
    ON m.source_encounter_id = de.encounter_id
    AND m.source_hospital_soid = de.hospital_soid
WHERE
    COALESCE(de.lake_del_flag, de.is_del, 0) = 0
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_04_emr_source_key ON tmp.tmp_ren_qctag_enc_iga_04_emr_source(source_encounter_id, source_hospital_soid);

CREATE INDEX idx_tmp_ren_qctag_enc_iga_04_emr_source_item ON tmp.tmp_ren_qctag_enc_iga_04_emr_source(source_encounter_id, source_hospital_soid, item_name);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_04_emr;

CREATE TABLE tmp.tmp_ren_qctag_enc_iga_04_emr
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    REN_PIS_RPT_AT timestamp,
    MEDTECH_RPT_ID varchar(64),
    MEDTECH_RPT_NO varchar(64),
    LEE_GRADE varchar(64),
    HAAS_TYPE varchar(64),
    OXFORD_TYPE varchar(64),
    BSL_24H_URP_G numeric(9,2),
    BSL_CREA_UMOL numeric(9,2),
    IGA_PREOP_CHK_FLAG varchar(8),
    IGA_PATH_STAIN_FLAG varchar(8),
    IGA_PATH_STAIN_NORM_FLAG varchar(8),
    IGA_PATH_DIAG_FLAG varchar(8),
    IGA_PATH_TYPE_FLAG varchar(8)
);

INSERT INTO tmp.tmp_ren_qctag_enc_iga_04_emr
(
    source_encounter_id,
    source_hospital_soid,
    REN_PIS_RPT_AT,
    MEDTECH_RPT_ID,
    MEDTECH_RPT_NO,
    LEE_GRADE,
    HAAS_TYPE,
    OXFORD_TYPE,
    BSL_24H_URP_G,
    BSL_CREA_UMOL,
    IGA_PREOP_CHK_FLAG,
    IGA_PATH_STAIN_FLAG,
    IGA_PATH_STAIN_NORM_FLAG,
    IGA_PATH_DIAG_FLAG,
    IGA_PATH_TYPE_FLAG
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(CASE WHEN emr.emr_text ~ '(肾活检|肾脏病理|IgA|免疫荧光|Lee|Haas|Oxford)' THEN emr.record_at END) AS REN_PIS_RPT_AT,
    MIN(CASE WHEN emr.emr_text ~ '(肾活检|肾脏病理|IgA|免疫荧光|Lee|Haas|Oxford)' THEN emr.rpt_id END) AS MEDTECH_RPT_ID,
    MIN(CASE WHEN emr.emr_text ~ '(肾活检|肾脏病理|IgA|免疫荧光|Lee|Haas|Oxford)' THEN emr.rpt_no END) AS MEDTECH_RPT_NO,
    MAX(CASE WHEN emr.emr_text ~* 'lee' THEN SUBSTRING(emr.emr_text FROM '(?i)Lee[^，。；\s]{0,20}') END) AS LEE_GRADE,
    MAX(CASE WHEN emr.emr_text ~* 'haas' THEN SUBSTRING(emr.emr_text FROM '(?i)Haas[^，。；\s]{0,20}') END) AS HAAS_TYPE,
    MAX(CASE WHEN emr.emr_text ~* 'oxford' THEN SUBSTRING(emr.emr_text FROM '(?i)Oxford[^，。；\s]{0,20}') END) AS OXFORD_TYPE,
    MAX(CASE WHEN emr.item_name ~ '(24小时尿蛋白|24h尿蛋白|尿蛋白定量)' THEN emr.item_num END) AS BSL_24H_URP_G,
    MAX(CASE WHEN emr.item_name ~ '(肌酐|CREA|Cr)' THEN emr.item_num END) AS BSL_CREA_UMOL,
    CASE WHEN MAX(CASE WHEN emr.emr_text ~ '(血常规|尿常规|肝功能|肾功能|凝血|乙肝|丙肝|梅毒|艾滋|超声|24小时尿蛋白)' OR emr.item_name ~ '(血常规|尿常规|肝功能|肾功能|凝血|乙肝|丙肝|梅毒|艾滋|24小时尿蛋白)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_PREOP_CHK_FLAG,
    CASE WHEN MAX(CASE WHEN emr.emr_text ~ '(免疫荧光|PASM|Masson|PAS|染色)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_PATH_STAIN_FLAG,
    CASE WHEN MAX(CASE WHEN emr.emr_text ~ '(免疫荧光|PASM|Masson|PAS|染色)' AND emr.emr_text !~ '(不规范|缺失|未做|未见)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_PATH_STAIN_NORM_FLAG,
    CASE WHEN MAX(CASE WHEN emr.emr_text ~ '(IgA肾病|免疫球蛋白A肾病|系膜区IgA)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_PATH_DIAG_FLAG,
    CASE WHEN MAX(CASE WHEN emr.emr_text ~ '(Lee|Haas|Oxford|MEST|分级|分型)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_PATH_TYPE_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN tmp.tmp_ren_qctag_enc_iga_04_emr_source emr
    ON m.source_encounter_id = emr.source_encounter_id
    AND m.source_hospital_soid = emr.source_hospital_soid
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_04_key ON tmp.tmp_ren_qctag_enc_iga_04_emr(source_encounter_id, source_hospital_soid);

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
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN COALESCE(et.exam_category_name, er.exam_findings_plain_text, er.exam_conclusion_plain_text) ~ '(超声|B超)' THEN 1 ELSE 0 END) AS preop_ultrasound_flag
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.exam_task et
    ON m.source_encounter_id = et.exam_encounter_id
    AND m.source_hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
    ON et.exam_task_id = er.exam_task_id
    AND et.hospital_soid = er.hospital_soid
WHERE
    COALESCE(et.lake_del_flag, et.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_05_key ON tmp.tmp_ren_qctag_enc_iga_05_exam(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_06_drug_source;

CREATE TABLE tmp.tmp_ren_qctag_enc_iga_06_drug_source
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    med_at timestamp,
    drug_text varchar(4000)
);

INSERT INTO tmp.tmp_ren_qctag_enc_iga_06_drug_source
(
    source_encounter_id,
    source_hospital_soid,
    med_at,
    drug_text
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    oi.created_at AS med_at,
    oi.order_item_content AS drug_text
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
WHERE
    COALESCE(oi.lake_del_flag, oi.is_del, 0) = 0
UNION ALL
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    COALESCE(bill.billed_at, bill.prescribed_at, bill.created_at) AS med_at,
    COALESCE(bill.billing_resource_name, bill.national_catalog_product_name, bill.local_product_name) AS drug_text
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON m.source_encounter_id = bill.encounter_id
    AND m.source_hospital_soid = bill.hospital_soid
WHERE
    COALESCE(bill.lake_del_flag, bill.is_del, 0) = 0
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_06_drug_source_key ON tmp.tmp_ren_qctag_enc_iga_06_drug_source(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_enc_iga_06_drug;

CREATE TABLE tmp.tmp_ren_qctag_enc_iga_06_drug
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    MED_START_AT timestamp,
    IGA_RAS_USED_FLAG varchar(8),
    IGA_IMMSUP_USED_FLAG varchar(8),
    IGA_IMMSUP_SEV_COMPL_FLAG varchar(8)
);

INSERT INTO tmp.tmp_ren_qctag_enc_iga_06_drug
(
    source_encounter_id,
    source_hospital_soid,
    MED_START_AT,
    IGA_RAS_USED_FLAG,
    IGA_IMMSUP_USED_FLAG,
    IGA_IMMSUP_SEV_COMPL_FLAG
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(drug.med_at) AS MED_START_AT,
    CASE WHEN MAX(CASE WHEN drug.drug_text ~ '(普利|沙坦|ACEI|ARB|贝那普利|培哚普利|福辛普利|氯沙坦|厄贝沙坦|缬沙坦|替米沙坦)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_RAS_USED_FLAG,
    CASE WHEN MAX(CASE WHEN drug.drug_text ~ '(激素|泼尼松|甲泼尼龙|环磷酰胺|他克莫司|环孢素|吗替麦考酚|硫唑嘌呤|免疫抑制)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_IMMSUP_USED_FLAG,
    CASE WHEN MAX(CASE WHEN drug.drug_text ~ '(严重感染|骨髓抑制|肝损伤|白细胞减少|血小板减少|严重并发症)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_IMMSUP_SEV_COMPL_FLAG
FROM tmp.tmp_ren_qctag_enc_iga_main m
INNER JOIN tmp.tmp_ren_qctag_enc_iga_06_drug_source drug
    ON m.source_encounter_id = drug.source_encounter_id
    AND m.source_hospital_soid = drug.source_hospital_soid
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_enc_iga_06_key ON tmp.tmp_ren_qctag_enc_iga_06_drug(source_encounter_id, source_hospital_soid);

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
    BSL_24H_URP_G numeric(9,2),
    BSL_CREA_UMOL numeric(9,2),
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
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ren_qctag_enc_iga_99_final
(
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    RECORD_AT, -- 记录时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    REN_BIOPSY_AT, -- 肾活检时间
    REN_PIS_RPT_AT, -- 肾脏病理报告时间
    MED_START_AT, -- 药物治疗开始时间
    MEDTECH_RPT_ID, -- 医技报告ID
    MEDTECH_RPT_NO, -- 医技报告编号
    IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    LEE_GRADE, -- Lee分级
    HAAS_TYPE, -- Haas分型
    OXFORD_TYPE, -- Oxford分型
    BSL_24H_URP_G, -- 基线24小时尿蛋白
    BSL_CREA_UMOL, -- 基线肌酐
    REN_BIOPSY_FLAG, -- 肾活检标志
    IGA_PREOP_CHK_FLAG, -- IgA肾病术前检查完成标志
    IGA_PATH_STAIN_FLAG, -- IgA肾病病理染色标志
    IGA_PATH_STAIN_NORM_FLAG, -- IgA肾病病理染色规范标志
    IGA_PATH_DIAG_FLAG, -- IgA肾病病理诊断标志
    IGA_PATH_TYPE_FLAG, -- IgA肾病病理分型标志
    IGA_RAS_IND_FLAG, -- IgA肾病RAS阻断剂适应证标志
    IGA_RAS_USED_FLAG, -- IgA肾病RAS阻断剂使用标志
    IGA_BIOPSY_SEV_COMPL_FLAG, -- IgA肾病肾活检严重并发症标志
    IGA_IMMSUP_USED_FLAG, -- IgA肾病免疫抑制剂使用标志
    IGA_IMMSUP_SEV_COMPL_FLAG, -- IgA肾病免疫抑制治疗严重并发症标志
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 院区SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    base.ENCOUNTER_ID, -- 就诊ID
    base.ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    base.ENCOUNTER_TYPE_NO, -- 就诊类型编号
    base.ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    base.PERSON_ID, -- 患者ID
    base.FULL_NAME, -- 患者姓名
    base.BIRTH_DATE, -- 出生日期
    base.GENDER_CODE, -- 性别代码
    base.GENDER_NO, -- 性别编号
    base.GENDER_NAME, -- 性别名称
    base.RECORD_AT, -- 记录时间
    base.DEPT_ID, -- 科室ID
    base.DEPT_NO, -- 科室编号
    base.DEPT_NAME, -- 科室名称
    base.ADMIT_AT, -- 入院时间
    base.DISCHARGE_AT, -- 出院时间
    surg.REN_BIOPSY_AT, -- 肾活检时间
    emr.REN_PIS_RPT_AT, -- 肾脏病理报告时间
    drug.MED_START_AT, -- 药物治疗开始时间
    emr.MEDTECH_RPT_ID, -- 医技报告ID
    emr.MEDTECH_RPT_NO, -- 医技报告编号
    COALESCE(dx.IGA_MAIN_DX_FLAG, '98176') AS IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    emr.LEE_GRADE, -- Lee分级
    emr.HAAS_TYPE, -- Haas分型
    emr.OXFORD_TYPE, -- Oxford分型
    emr.BSL_24H_URP_G, -- 基线24小时尿蛋白
    emr.BSL_CREA_UMOL, -- 基线肌酐
    COALESCE(surg.REN_BIOPSY_FLAG, '98176') AS REN_BIOPSY_FLAG, -- 肾活检标志
    CASE WHEN emr.IGA_PREOP_CHK_FLAG = '98175' OR exam.preop_ultrasound_flag = 1 THEN '98175' ELSE '98176' END AS IGA_PREOP_CHK_FLAG, -- IgA肾病术前检查完成标志
    COALESCE(emr.IGA_PATH_STAIN_FLAG, '98176') AS IGA_PATH_STAIN_FLAG, -- IgA肾病病理染色标志
    COALESCE(emr.IGA_PATH_STAIN_NORM_FLAG, '98176') AS IGA_PATH_STAIN_NORM_FLAG, -- IgA肾病病理染色规范标志
    COALESCE(emr.IGA_PATH_DIAG_FLAG, '98176') AS IGA_PATH_DIAG_FLAG, -- IgA肾病病理诊断标志
    COALESCE(emr.IGA_PATH_TYPE_FLAG, '98176') AS IGA_PATH_TYPE_FLAG, -- IgA肾病病理分型标志
    CASE WHEN emr.BSL_24H_URP_G >= 1 THEN '98175' ELSE '98176' END AS IGA_RAS_IND_FLAG, -- IgA肾病RAS阻断剂适应证标志
    COALESCE(drug.IGA_RAS_USED_FLAG, '98176') AS IGA_RAS_USED_FLAG, -- IgA肾病RAS阻断剂使用标志
    COALESCE(surg.IGA_BIOPSY_SEV_COMPL_FLAG, '98176') AS IGA_BIOPSY_SEV_COMPL_FLAG, -- IgA肾病肾活检严重并发症标志
    COALESCE(drug.IGA_IMMSUP_USED_FLAG, '98176') AS IGA_IMMSUP_USED_FLAG, -- IgA肾病免疫抑制剂使用标志
    COALESCE(drug.IGA_IMMSUP_SEV_COMPL_FLAG, '98176') AS IGA_IMMSUP_SEV_COMPL_FLAG, -- IgA肾病免疫抑制治疗严重并发症标志
    base.CURRENT_STATUS, -- 当前状态
    base.HOSPITAL_AREA_ID, -- 院区ID
    base.HOSPITAL_AREA_NO, -- 院区编号
    base.HOSP_SCOPE_SOID, -- 医疗机构SOID
    base.HOSPITAL_SOID, -- 院区SOID
    base.SYS_SOID, -- 系统SOID
    base.IS_DEL, -- 删除标志
    base.CREATED_AT, -- 创建时间
    CLOCK_TIMESTAMP() AS MODIFIED_AT, -- 修改时间
    'WIN60' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT, -- 本地创建时间
    CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    base.SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    TO_CHAR(CLOCK_TIMESTAMP(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ren_qctag_enc_iga_01_base base
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_02_dx dx
    ON base.source_encounter_id = dx.source_encounter_id
    AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_03_surg surg
    ON base.source_encounter_id = surg.source_encounter_id
    AND base.source_hospital_soid = surg.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_04_emr emr
    ON base.source_encounter_id = emr.source_encounter_id
    AND base.source_hospital_soid = emr.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_05_exam exam
    ON base.source_encounter_id = exam.source_encounter_id
    AND base.source_hospital_soid = exam.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_enc_iga_06_drug drug
    ON base.source_encounter_id = drug.source_encounter_id
    AND base.source_hospital_soid = drug.source_hospital_soid
WHERE
    COALESCE(dx.IGA_MAIN_DX_FLAG, '98176') = '98175'
;

DELETE FROM public.REN_QCTAG_ENC_IGA t
USING tmp.tmp_ren_qctag_enc_iga_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.REN_QCTAG_ENC_IGA
(
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    RECORD_AT, -- 记录时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    REN_BIOPSY_AT, -- 肾活检时间
    REN_PIS_RPT_AT, -- 肾脏病理报告时间
    MED_START_AT, -- 药物治疗开始时间
    MEDTECH_RPT_ID, -- 医技报告ID
    MEDTECH_RPT_NO, -- 医技报告编号
    IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    LEE_GRADE, -- Lee分级
    HAAS_TYPE, -- Haas分型
    OXFORD_TYPE, -- Oxford分型
    BSL_24H_URP_G, -- 基线24小时尿蛋白
    BSL_CREA_UMOL, -- 基线肌酐
    REN_BIOPSY_FLAG, -- 肾活检标志
    IGA_PREOP_CHK_FLAG, -- IgA肾病术前检查完成标志
    IGA_PATH_STAIN_FLAG, -- IgA肾病病理染色标志
    IGA_PATH_STAIN_NORM_FLAG, -- IgA肾病病理染色规范标志
    IGA_PATH_DIAG_FLAG, -- IgA肾病病理诊断标志
    IGA_PATH_TYPE_FLAG, -- IgA肾病病理分型标志
    IGA_RAS_IND_FLAG, -- IgA肾病RAS阻断剂适应证标志
    IGA_RAS_USED_FLAG, -- IgA肾病RAS阻断剂使用标志
    IGA_BIOPSY_SEV_COMPL_FLAG, -- IgA肾病肾活检严重并发症标志
    IGA_IMMSUP_USED_FLAG, -- IgA肾病免疫抑制剂使用标志
    IGA_IMMSUP_SEV_COMPL_FLAG, -- IgA肾病免疫抑制治疗严重并发症标志
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 院区SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID, -- 患者ID
    f.FULL_NAME, -- 患者姓名
    f.BIRTH_DATE, -- 出生日期
    f.GENDER_CODE, -- 性别代码
    f.GENDER_NO, -- 性别编号
    f.GENDER_NAME, -- 性别名称
    f.RECORD_AT, -- 记录时间
    f.DEPT_ID, -- 科室ID
    f.DEPT_NO, -- 科室编号
    f.DEPT_NAME, -- 科室名称
    f.ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT, -- 出院时间
    f.REN_BIOPSY_AT, -- 肾活检时间
    f.REN_PIS_RPT_AT, -- 肾脏病理报告时间
    f.MED_START_AT, -- 药物治疗开始时间
    f.MEDTECH_RPT_ID, -- 医技报告ID
    f.MEDTECH_RPT_NO, -- 医技报告编号
    f.IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    f.LEE_GRADE, -- Lee分级
    f.HAAS_TYPE, -- Haas分型
    f.OXFORD_TYPE, -- Oxford分型
    f.BSL_24H_URP_G, -- 基线24小时尿蛋白
    f.BSL_CREA_UMOL, -- 基线肌酐
    f.REN_BIOPSY_FLAG, -- 肾活检标志
    f.IGA_PREOP_CHK_FLAG, -- IgA肾病术前检查完成标志
    f.IGA_PATH_STAIN_FLAG, -- IgA肾病病理染色标志
    f.IGA_PATH_STAIN_NORM_FLAG, -- IgA肾病病理染色规范标志
    f.IGA_PATH_DIAG_FLAG, -- IgA肾病病理诊断标志
    f.IGA_PATH_TYPE_FLAG, -- IgA肾病病理分型标志
    f.IGA_RAS_IND_FLAG, -- IgA肾病RAS阻断剂适应证标志
    f.IGA_RAS_USED_FLAG, -- IgA肾病RAS阻断剂使用标志
    f.IGA_BIOPSY_SEV_COMPL_FLAG, -- IgA肾病肾活检严重并发症标志
    f.IGA_IMMSUP_USED_FLAG, -- IgA肾病免疫抑制剂使用标志
    f.IGA_IMMSUP_SEV_COMPL_FLAG, -- IgA肾病免疫抑制治疗严重并发症标志
    f.CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID, -- 医疗机构SOID
    f.HOSPITAL_SOID, -- 院区SOID
    f.SYS_SOID, -- 系统SOID
    f.IS_DEL, -- 删除标志
    f.CREATED_AT, -- 创建时间
    f.MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ren_qctag_enc_iga_99_final f
;

