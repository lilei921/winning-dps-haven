-- group: QC-肿瘤消融治疗技术
-- job_id: 501355784480221186
-- job_name: TUM_ABLAT_QCTAG_TRT_RPT_60
-- job_update_time: 2026-06-24 20:41:36
-- exported_at: 2026-07-07T10:28:10
-- TUM_ABLAT_QCTAG_TRT_RPT HDW ODS extraction
-- source schema ods target schema public
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_main;

CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_main
(
    source_procedure_id varchar(128),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    PROCEDURE_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_main
(
    source_procedure_id,
    source_encounter_id,
    source_hospital_soid,
    PROCEDURE_ID,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS source_procedure_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS PROCEDURE_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON ie.encounter_id::VARCHAR = surg.inhospitalno
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    (
        ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(surg.designedoptname, '') LIKE '%消融%'
UNION
SELECT DISTINCT
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS source_procedure_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS PROCEDURE_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON ie.encounter_id::VARCHAR = surg.inhospitalno
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    (
        dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(surg.designedoptname, '') LIKE '%消融%'
UNION
SELECT DISTINCT
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS source_procedure_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, ''))) AS PROCEDURE_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON ie.encounter_id::VARCHAR = surg.inhospitalno
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    (
        ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(surg.designedoptname, '') LIKE '%消融%'
;

CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_main_key ON tmp.tmp_tum_ablat_qctag_trt_rpt_main(ENCOUNTER_ID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_01_base;

CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_01_base
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    source_procedure_id varchar(128),
    ENCOUNTER_ID varchar(64),
    PROCEDURE_ID varchar(64),
    PROCEDURE_AT timestamp,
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
    TRT_DEPT_ID varchar(64),
    TRT_DEPT_NO varchar(32),
    TRT_DEPT_NAME varchar(64),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    HOSPITAL_STAY_DAYS numeric(9,2),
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

INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_01_base
(
    source_encounter_id,
    source_hospital_soid,
    source_procedure_id,
    ENCOUNTER_ID,
    PROCEDURE_ID,
    PROCEDURE_AT,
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
    TRT_DEPT_ID,
    TRT_DEPT_NO,
    TRT_DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    HOSPITAL_STAY_DAYS,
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
    m.source_procedure_id,
    m.ENCOUNTER_ID,
    m.PROCEDURE_ID,
    CASE
        WHEN NULLIF(surg.operadate, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN surg.operadate::timestamp
        WHEN NULLIF(surg.operadate, '') ~ '^[0-9]{14}$' THEN to_timestamp(surg.operadate, 'YYYYMMDDHH24MISS')
        WHEN NULLIF(surg.operadate, '') ~ '^[0-9]{8}$' THEN to_timestamp(surg.operadate, 'YYYYMMDD')
        ELSE NULL::timestamp
    END AS PROCEDURE_AT,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    ie.full_name AS FULL_NAME,
    ie.birth_date AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(CASE
        WHEN NULLIF(surg.starttime, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN surg.starttime::timestamp
        WHEN NULLIF(surg.starttime, '') ~ '^[0-9]{14}$' THEN to_timestamp(surg.starttime, 'YYYYMMDDHH24MISS')
        WHEN NULLIF(surg.starttime, '') ~ '^[0-9]{8}$' THEN to_timestamp(surg.starttime, 'YYYYMMDD')
        ELSE NULL::timestamp
    END, ie.first_admitted_to_ward_at, ie.created_at) AS RECORD_AT,
    CAST(ie.current_dept_id AS VARCHAR) AS TRT_DEPT_ID,
    ie.current_dept_no AS TRT_DEPT_NO,
    ie.current_dept_name AS TRT_DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    ROUND(CAST(EXTRACT(EPOCH FROM ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at) / 86400.0 AS NUMERIC), 2) AS HOSPITAL_STAY_DAYS,
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    COALESCE(ie.is_del, surg.lake_del_flag, 0) AS IS_DEL,
    COALESCE(surg.lake_modified_at, ie.created_at) AS CREATED_AT,
--    TO_CHAR(COALESCE(surg.lake_modified_at, ie.created_at), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
    TO_CHAR(surg.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON m.source_procedure_id = COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, '')))
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
    COALESCE(surg.designedoptname, '') LIKE '%消融%'
;

CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_01_base_key ON tmp.tmp_tum_ablat_qctag_trt_rpt_01_base(ENCOUNTER_ID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_02_diag;

CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_02_diag
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    THY_BENI_TUM_FLAG varchar(8),
    THY_MALI_TUM_FLAG varchar(8)
);

INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_02_diag
(
    source_encounter_id,
    source_hospital_soid,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    THY_BENI_TUM_FLAG,
    THY_MALI_TUM_FLAG
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN COALESCE(CAST(dx.diagnosis_no AS VARCHAR), CAST(dx.diagnosis_code AS VARCHAR)) END) AS PRIMARY_DIAG_NO,
    MIN(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_desc END) AS PRIMARY_DIAG_NAME,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 AND (CAST(dx.diagnosis_code AS VARCHAR) LIKE 'D34%' OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'D34%' OR dx.diagnosis_desc LIKE '%甲状腺%良性%') THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS THY_BENI_TUM_FLAG,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 AND (CAST(dx.diagnosis_code AS VARCHAR) LIKE 'C73%' OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'C73%' OR dx.diagnosis_desc LIKE '%甲状腺%恶性%') THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS THY_MALI_TUM_FLAG
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.source_encounter_id = dx.encounter_id
    AND m.source_hospital_soid = dx.hospital_soid
WHERE
    COALESCE(dx.lake_del_flag, dx.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_02_diag_key ON tmp.tmp_tum_ablat_qctag_trt_rpt_02_diag(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_03_proc;

CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_03_proc
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    source_procedure_id varchar(128),
    ABLT_PROC_CNT numeric(9,2),
    FIRST_ABLT_PROC_FLAG varchar(8),
    LAST_ABLT_PROC_FLAG varchar(8),
    ABLT_ENC_ANCHOR_FLAG varchar(8)
);

INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_03_proc
(
    source_encounter_id,
    source_hospital_soid,
    source_procedure_id,
    ABLT_PROC_CNT,
    FIRST_ABLT_PROC_FLAG,
    LAST_ABLT_PROC_FLAG,
    ABLT_ENC_ANCHOR_FLAG
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    m.source_procedure_id,
    COUNT(COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, '')))) AS ABLT_PROC_CNT,
    CASE WHEN m.source_procedure_id = MIN(COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, '')))) THEN '98175' ELSE '98176' END AS FIRST_ABLT_PROC_FLAG,
    CASE WHEN m.source_procedure_id = MAX(COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, '')))) THEN '98175' ELSE '98176' END AS LAST_ABLT_PROC_FLAG,
    CASE WHEN m.source_procedure_id = MIN(COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, '')))) THEN '98175' ELSE '98176' END AS ABLT_ENC_ANCHOR_FLAG
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON m.source_encounter_id::VARCHAR = surg.inhospitalno
WHERE
    COALESCE(surg.lake_del_flag, surg.lake_del_flag, 0) = 0
    AND COALESCE(surg.designedoptname, '') LIKE '%消融%'
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid,
    m.source_procedure_id
;

CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_03_proc_key ON tmp.tmp_tum_ablat_qctag_trt_rpt_03_proc(source_procedure_id, source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_04_emr;

CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_04_emr
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    PLAN_LESION_QTY numeric(9,2),
    COMPL_LES_QTY numeric(9,2),
    TUM_MAX_DIA_CM numeric(9,2),
    PTA_VALUE numeric(9,2),
    ORG_DYSF_FLAG varchar(8),
    CHILD_PUGH_GRADE varchar(16),
    ECOG_SCORE numeric(9,2),
    ASA_GRADE varchar(16),
    ABLT_IND_OK_FLAG varchar(8),
    ABLT_COMPL_FLAG varchar(8),
    ABLT_BLEED_FLAG varchar(8),
    ABLT_PNEU_FLAG varchar(8),
    ABLT_ORG_INJ_FLAG varchar(8),
    ABLT_SEV_INF_FLAG varchar(8),
    TUM_LT_2CM_FLAG varchar(8)
);

INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_04_emr
(
    source_encounter_id,
    source_hospital_soid,
    PLAN_LESION_QTY,
    COMPL_LES_QTY,
    TUM_MAX_DIA_CM,
    PTA_VALUE,
    ORG_DYSF_FLAG,
    CHILD_PUGH_GRADE,
    ECOG_SCORE,
    ASA_GRADE,
    ABLT_IND_OK_FLAG,
    ABLT_COMPL_FLAG,
    ABLT_BLEED_FLAG,
    ABLT_PNEU_FLAG,
    ABLT_ORG_INJ_FLAG,
    ABLT_SEV_INF_FLAG,
    TUM_LT_2CM_FLAG
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    COALESCE(MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(计划|拟).*病灶' THEN CASE WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(计划|拟)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(计划|拟)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') AS NUMERIC) END END), 1) AS PLAN_LESION_QTY,
    COALESCE(MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(完成|完全).*病灶' THEN CASE WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(完成|完全)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(完成|完全)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') AS NUMERIC) END END), 1) AS COMPL_LES_QTY,
    MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(最大径|直径|大小)' THEN CASE WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(最大径|直径|大小)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(最大径|直径|大小)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') AS NUMERIC) END END) AS TUM_MAX_DIA_CM,
    MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(PTA|凝血酶原活动度)' THEN CASE WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(PTA|凝血酶原活动度)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(PTA|凝血酶原活动度)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') AS NUMERIC) END END) AS PTA_VALUE,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(器官功能障碍|脏器功能障碍)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ORG_DYSF_FLAG,
    MAX(SUBSTRING(ec.inp_emr_content_plain_text FROM '(?i)Child[^，。；\s](0, 20)')) AS CHILD_PUGH_GRADE,
    MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(ECOG|体能状态)' THEN CASE WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(ECOG|体能状态)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(ECOG|体能状态)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') AS NUMERIC) END END) AS ECOG_SCORE,
    MAX(SUBSTRING(ec.inp_emr_content_plain_text FROM '(ASA|麻醉评估|病情分级)[^，。；\s](0, 20)')) AS ASA_GRADE,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(凝血酶原活动度|PTA).*50|Child|ECOG|麻醉评估|ASA|适应证|指征' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABLT_IND_OK_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(并发症|低热|消化不良|局部疼痛|出血|气胸|感染|脏器损伤)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABLT_COMPL_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(大量出血|严重出血|活动性出血)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABLT_BLEED_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(严重气胸|气胸)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABLT_PNEU_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(邻近脏器损伤|重要脏器损伤|器官损伤)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABLT_ORG_INJ_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(严重感染|脓毒症|感染性休克)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABLT_SEV_INF_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(小于|<)\s*2\s*cm|2cm以下' THEN 1 ELSE 0 END) = 1 OR MAX(CASE WHEN ec.inp_emr_content_plain_text ~ '(最大径|直径|大小)' THEN CASE WHEN REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(最大径|直径|大小)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$' THEN CAST(REGEXP_REPLACE(SUBSTRING(ec.inp_emr_content_plain_text FROM '(最大径|直径|大小)[^0-9]{0,20}[0-9]+(\\.[0-9]+)?'), '[^0-9.]', '', 'g') AS NUMERIC) END END) < 2 THEN '98175' ELSE '98176' END AS TUM_LT_2CM_FLAG
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.source_encounter_id = ec.encounter_id
    AND m.source_hospital_soid = ec.hospital_soid
WHERE
    COALESCE(ec.lake_del_flag, ec.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_tum_ablat_qctag_trt_rpt_04_emr_key ON tmp.tmp_tum_ablat_qctag_trt_rpt_04_emr(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_trt_rpt_99_final;

CREATE TABLE tmp.tmp_tum_ablat_qctag_trt_rpt_99_final
(
    PROCEDURE_ID varchar(64),
    PROCEDURE_AT timestamp,
    TREAT_MODE_ID varchar(64),
    TREAT_MODE_NO varchar(128),
    TREAT_MODE_NAME varchar(256),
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
    TRT_DEPT_ID varchar(64),
    TRT_DEPT_NO varchar(32),
    TRT_DEPT_NAME varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    ABLAT_TREAT_FLAG varchar(8),
    FIRST_ABLT_PROC_FLAG varchar(8),
    LAST_ABLT_PROC_FLAG varchar(8),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    HOSPITAL_STAY_DAYS numeric(9,2),
    ABLT_PROC_CNT numeric(9,2),
    ABLT_ENC_ANCHOR_FLAG varchar(8),
    ABLT_METHOD_CODE varchar(64),
    ABLT_METHOD_NO varchar(64),
    ABLT_METHOD_NAME varchar(128),
    ABLT_SITE_CODE varchar(64),
    ABLT_SITE_NO varchar(64),
    ABLT_SITE_NAME varchar(128),
    PLAN_LESION_QTY numeric(9,2),
    COMPL_LES_QTY numeric(9,2),
    TUM_MAX_DIA_CM numeric(9,2),
    PTA_VALUE numeric(9,2),
    ORG_DYSF_FLAG varchar(8),
    CHILD_PUGH_GRADE varchar(16),
    ECOG_SCORE numeric(9,2),
    ASA_GRADE varchar(16),
    THY_BENI_TUM_FLAG varchar(8),
    THY_MALI_TUM_FLAG varchar(8),
    ABLT_IND_OK_FLAG varchar(8),
    ABLT_COMPL_FLAG varchar(8),
    ABLT_BLEED_FLAG varchar(8),
    ABLT_PNEU_FLAG varchar(8),
    ABLT_ORG_INJ_FLAG varchar(8),
    ABLT_SEV_INF_FLAG varchar(8),
    TUM_LT_2CM_FLAG varchar(8),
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

INSERT INTO tmp.tmp_tum_ablat_qctag_trt_rpt_99_final
(
    PROCEDURE_ID, -- 治疗/手术记录ID
    PROCEDURE_AT, -- 治疗/手术时间
    TREAT_MODE_ID, -- 治疗方式ID
    TREAT_MODE_NO, -- 治疗方式编号
    TREAT_MODE_NAME, -- 治疗方式名称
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
    TRT_DEPT_ID, -- 治疗科室ID
    TRT_DEPT_NO, -- 治疗科室编号
    TRT_DEPT_NAME, -- 治疗科室名称
    ATTENDING_DOCTOR_ID, -- 主诊/术者医生ID
    ATTENDING_DOCTOR_NO, -- 主诊/术者医生编号
    ATTENDING_DOCTOR_NAME, -- 主诊/术者医生姓名
    PRIMARY_DIAG_NO, -- 主要诊断编号
    PRIMARY_DIAG_NAME, -- 主要诊断名称
    ABLAT_TREAT_FLAG, -- 肿瘤消融治疗标志
    FIRST_ABLT_PROC_FLAG, -- 首次肿瘤消融治疗标志
    LAST_ABLT_PROC_FLAG, -- 末次肿瘤消融治疗标志
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    HOSPITAL_STAY_DAYS, -- 住院天数
    ABLT_PROC_CNT, -- 消融治疗次数
    ABLT_ENC_ANCHOR_FLAG, -- 消融就诊锚点标志
    ABLT_METHOD_CODE, -- 消融方法代码
    ABLT_METHOD_NO, -- 消融方法编号
    ABLT_METHOD_NAME, -- 消融方法名称
    ABLT_SITE_CODE, -- 消融部位代码
    ABLT_SITE_NO, -- 消融部位编号
    ABLT_SITE_NAME, -- 消融部位名称
    PLAN_LESION_QTY, -- 计划消融病灶数
    COMPL_LES_QTY, -- 完成消融病灶数
    TUM_MAX_DIA_CM, -- 肿瘤最大径厘米
    PTA_VALUE, -- 凝血酶原活动度
    ORG_DYSF_FLAG, -- 器官功能障碍标志
    CHILD_PUGH_GRADE, -- Child-Pugh分级
    ECOG_SCORE, -- ECOG评分
    ASA_GRADE, -- ASA分级
    THY_BENI_TUM_FLAG, -- 甲状腺良性肿瘤标志
    THY_MALI_TUM_FLAG, -- 甲状腺恶性肿瘤标志
    ABLT_IND_OK_FLAG, -- 消融治疗指征正确标志
    ABLT_COMPL_FLAG, -- 消融术后并发症标志
    ABLT_BLEED_FLAG, -- 消融术后大量出血标志
    ABLT_PNEU_FLAG, -- 消融术后严重气胸标志
    ABLT_ORG_INJ_FLAG, -- 消融术后邻近脏器损伤标志
    ABLT_SEV_INF_FLAG, -- 消融术后严重感染标志
    TUM_LT_2CM_FLAG, -- 肿瘤最大径小于2厘米标志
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
    base.PROCEDURE_ID, -- 治疗/手术记录ID
    base.PROCEDURE_AT, -- 治疗/手术时间
    CAST(base.PROCEDURE_ID AS VARCHAR) AS TREAT_MODE_ID, -- 治疗方式ID
    CAST(CAST(COALESCE(surg.designedoptcode, surg.regoptid) AS VARCHAR) AS VARCHAR) AS TREAT_MODE_NO, -- 治疗方式编号
    surg.designedoptname AS TREAT_MODE_NAME, -- 治疗方式名称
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
    base.TRT_DEPT_ID, -- 治疗科室ID
    base.TRT_DEPT_NO, -- 治疗科室编号
    base.TRT_DEPT_NAME, -- 治疗科室名称
    CAST(surg.operatorid AS VARCHAR) AS ATTENDING_DOCTOR_ID, -- 主诊/术者医生ID
    CAST(surg.operatorid AS VARCHAR) AS ATTENDING_DOCTOR_NO, -- 主诊/术者医生编号
    surg.operatorname AS ATTENDING_DOCTOR_NAME, -- 主诊/术者医生姓名
    diag.PRIMARY_DIAG_NO, -- 主要诊断编号
    diag.PRIMARY_DIAG_NAME, -- 主要诊断名称
    CASE WHEN COALESCE(surg.designedoptname, '') LIKE '%消融%' THEN '98175' ELSE '98176' END AS ABLAT_TREAT_FLAG, -- 肿瘤消融治疗标志
    COALESCE(proc.FIRST_ABLT_PROC_FLAG, '98176') AS FIRST_ABLT_PROC_FLAG, -- 首次肿瘤消融治疗标志
    COALESCE(proc.LAST_ABLT_PROC_FLAG, '98176') AS LAST_ABLT_PROC_FLAG, -- 末次肿瘤消融治疗标志
    base.ADMIT_AT, -- 入院时间
    base.DISCHARGE_AT, -- 出院时间
    base.HOSPITAL_STAY_DAYS, -- 住院天数
    proc.ABLT_PROC_CNT, -- 消融治疗次数
    COALESCE(proc.ABLT_ENC_ANCHOR_FLAG, '98176') AS ABLT_ENC_ANCHOR_FLAG, -- 消融就诊锚点标志
    CAST(CAST(COALESCE(surg.designedoptcode, surg.regoptid) AS VARCHAR) AS VARCHAR) AS ABLT_METHOD_CODE, -- 消融方法代码
    CAST(CAST(COALESCE(surg.designedoptcode, surg.regoptid) AS VARCHAR) AS VARCHAR) AS ABLT_METHOD_NO, -- 消融方法编号
    surg.designedoptname AS ABLT_METHOD_NAME, -- 消融方法名称
    CAST(CAST(COALESCE(surg.designedoptcode, surg.regoptid) AS VARCHAR) AS VARCHAR) AS ABLT_SITE_CODE, -- 消融部位代码
    CAST(CAST(COALESCE(surg.designedoptcode, surg.regoptid) AS VARCHAR) AS VARCHAR) AS ABLT_SITE_NO, -- 消融部位编号
    surg.designedoptname AS ABLT_SITE_NAME, -- 消融部位名称
    emr.PLAN_LESION_QTY, -- 计划消融病灶数
    emr.COMPL_LES_QTY, -- 完成消融病灶数
    emr.TUM_MAX_DIA_CM, -- 肿瘤最大径厘米
    emr.PTA_VALUE, -- 凝血酶原活动度
    COALESCE(emr.ORG_DYSF_FLAG, '98176') AS ORG_DYSF_FLAG, -- 器官功能障碍标志
    emr.CHILD_PUGH_GRADE, -- Child-Pugh分级
    emr.ECOG_SCORE, -- ECOG评分
    emr.ASA_GRADE, -- ASA分级
    COALESCE(diag.THY_BENI_TUM_FLAG, '98176') AS THY_BENI_TUM_FLAG, -- 甲状腺良性肿瘤标志
    COALESCE(diag.THY_MALI_TUM_FLAG, '98176') AS THY_MALI_TUM_FLAG, -- 甲状腺恶性肿瘤标志
    COALESCE(emr.ABLT_IND_OK_FLAG, '98176') AS ABLT_IND_OK_FLAG, -- 消融治疗指征正确标志
    COALESCE(emr.ABLT_COMPL_FLAG, '98176') AS ABLT_COMPL_FLAG, -- 消融术后并发症标志
    COALESCE(emr.ABLT_BLEED_FLAG, '98176') AS ABLT_BLEED_FLAG, -- 消融术后大量出血标志
    COALESCE(emr.ABLT_PNEU_FLAG, '98176') AS ABLT_PNEU_FLAG, -- 消融术后严重气胸标志
    COALESCE(emr.ABLT_ORG_INJ_FLAG, '98176') AS ABLT_ORG_INJ_FLAG, -- 消融术后邻近脏器损伤标志
    COALESCE(emr.ABLT_SEV_INF_FLAG, '98176') AS ABLT_SEV_INF_FLAG, -- 消融术后严重感染标志
    COALESCE(emr.TUM_LT_2CM_FLAG, '98176') AS TUM_LT_2CM_FLAG, -- 肿瘤最大径小于2厘米标志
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
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_01_base base
INNER JOIN ods_wn_sm.th_busi_operation_info surg
    ON base.source_procedure_id = COALESCE(CAST(surg.regoptid AS VARCHAR), md5(surg.visitid || '|' || COALESCE(surg.designedoptcode, '') || '|' || COALESCE(surg.starttime, '')))
LEFT JOIN tmp.tmp_tum_ablat_qctag_trt_rpt_02_diag diag
    ON base.source_encounter_id = diag.source_encounter_id
    AND base.source_hospital_soid = diag.source_hospital_soid
LEFT JOIN tmp.tmp_tum_ablat_qctag_trt_rpt_03_proc proc
    ON base.source_procedure_id = proc.source_procedure_id
    AND base.source_encounter_id = proc.source_encounter_id
    AND base.source_hospital_soid = proc.source_hospital_soid
LEFT JOIN tmp.tmp_tum_ablat_qctag_trt_rpt_04_emr emr
    ON base.source_encounter_id = emr.source_encounter_id
    AND base.source_hospital_soid = emr.source_hospital_soid
;

DELETE FROM public.TUM_ABLAT_QCTAG_TRT_RPT t
USING tmp.tmp_tum_ablat_qctag_trt_rpt_99_final f
WHERE
    t.PROCEDURE_ID = f.PROCEDURE_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.TUM_ABLAT_QCTAG_TRT_RPT
(
    PROCEDURE_ID, -- 治疗/手术记录ID
    PROCEDURE_AT, -- 治疗/手术时间
    TREAT_MODE_ID, -- 治疗方式ID
    TREAT_MODE_NO, -- 治疗方式编号
    TREAT_MODE_NAME, -- 治疗方式名称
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
    TRT_DEPT_ID, -- 治疗科室ID
    TRT_DEPT_NO, -- 治疗科室编号
    TRT_DEPT_NAME, -- 治疗科室名称
    ATTENDING_DOCTOR_ID, -- 主诊/术者医生ID
    ATTENDING_DOCTOR_NO, -- 主诊/术者医生编号
    ATTENDING_DOCTOR_NAME, -- 主诊/术者医生姓名
    PRIMARY_DIAG_NO, -- 主要诊断编号
    PRIMARY_DIAG_NAME, -- 主要诊断名称
    ABLAT_TREAT_FLAG, -- 肿瘤消融治疗标志
    FIRST_ABLT_PROC_FLAG, -- 首次肿瘤消融治疗标志
    LAST_ABLT_PROC_FLAG, -- 末次肿瘤消融治疗标志
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    HOSPITAL_STAY_DAYS, -- 住院天数
    ABLT_PROC_CNT, -- 消融治疗次数
    ABLT_ENC_ANCHOR_FLAG, -- 消融就诊锚点标志
    ABLT_METHOD_CODE, -- 消融方法代码
    ABLT_METHOD_NO, -- 消融方法编号
    ABLT_METHOD_NAME, -- 消融方法名称
    ABLT_SITE_CODE, -- 消融部位代码
    ABLT_SITE_NO, -- 消融部位编号
    ABLT_SITE_NAME, -- 消融部位名称
    PLAN_LESION_QTY, -- 计划消融病灶数
    COMPL_LES_QTY, -- 完成消融病灶数
    TUM_MAX_DIA_CM, -- 肿瘤最大径厘米
    PTA_VALUE, -- 凝血酶原活动度
    ORG_DYSF_FLAG, -- 器官功能障碍标志
    CHILD_PUGH_GRADE, -- Child-Pugh分级
    ECOG_SCORE, -- ECOG评分
    ASA_GRADE, -- ASA分级
    THY_BENI_TUM_FLAG, -- 甲状腺良性肿瘤标志
    THY_MALI_TUM_FLAG, -- 甲状腺恶性肿瘤标志
    ABLT_IND_OK_FLAG, -- 消融治疗指征正确标志
    ABLT_COMPL_FLAG, -- 消融术后并发症标志
    ABLT_BLEED_FLAG, -- 消融术后大量出血标志
    ABLT_PNEU_FLAG, -- 消融术后严重气胸标志
    ABLT_ORG_INJ_FLAG, -- 消融术后邻近脏器损伤标志
    ABLT_SEV_INF_FLAG, -- 消融术后严重感染标志
    TUM_LT_2CM_FLAG, -- 肿瘤最大径小于2厘米标志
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
    f.PROCEDURE_ID, -- 治疗/手术记录ID
    f.PROCEDURE_AT, -- 治疗/手术时间
    f.TREAT_MODE_ID, -- 治疗方式ID
    f.TREAT_MODE_NO, -- 治疗方式编号
    f.TREAT_MODE_NAME, -- 治疗方式名称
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
    f.TRT_DEPT_ID, -- 治疗科室ID
    f.TRT_DEPT_NO, -- 治疗科室编号
    f.TRT_DEPT_NAME, -- 治疗科室名称
    f.ATTENDING_DOCTOR_ID, -- 主诊/术者医生ID
    f.ATTENDING_DOCTOR_NO, -- 主诊/术者医生编号
    f.ATTENDING_DOCTOR_NAME, -- 主诊/术者医生姓名
    f.PRIMARY_DIAG_NO, -- 主要诊断编号
    f.PRIMARY_DIAG_NAME, -- 主要诊断名称
    f.ABLAT_TREAT_FLAG, -- 肿瘤消融治疗标志
    f.FIRST_ABLT_PROC_FLAG, -- 首次肿瘤消融治疗标志
    f.LAST_ABLT_PROC_FLAG, -- 末次肿瘤消融治疗标志
    f.ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT, -- 出院时间
    f.HOSPITAL_STAY_DAYS, -- 住院天数
    f.ABLT_PROC_CNT, -- 消融治疗次数
    f.ABLT_ENC_ANCHOR_FLAG, -- 消融就诊锚点标志
    f.ABLT_METHOD_CODE, -- 消融方法代码
    f.ABLT_METHOD_NO, -- 消融方法编号
    f.ABLT_METHOD_NAME, -- 消融方法名称
    f.ABLT_SITE_CODE, -- 消融部位代码
    f.ABLT_SITE_NO, -- 消融部位编号
    f.ABLT_SITE_NAME, -- 消融部位名称
    f.PLAN_LESION_QTY, -- 计划消融病灶数
    f.COMPL_LES_QTY, -- 完成消融病灶数
    f.TUM_MAX_DIA_CM, -- 肿瘤最大径厘米
    f.PTA_VALUE, -- 凝血酶原活动度
    f.ORG_DYSF_FLAG, -- 器官功能障碍标志
    f.CHILD_PUGH_GRADE, -- Child-Pugh分级
    f.ECOG_SCORE, -- ECOG评分
    f.ASA_GRADE, -- ASA分级
    f.THY_BENI_TUM_FLAG, -- 甲状腺良性肿瘤标志
    f.THY_MALI_TUM_FLAG, -- 甲状腺恶性肿瘤标志
    f.ABLT_IND_OK_FLAG, -- 消融治疗指征正确标志
    f.ABLT_COMPL_FLAG, -- 消融术后并发症标志
    f.ABLT_BLEED_FLAG, -- 消融术后大量出血标志
    f.ABLT_PNEU_FLAG, -- 消融术后严重气胸标志
    f.ABLT_ORG_INJ_FLAG, -- 消融术后邻近脏器损伤标志
    f.ABLT_SEV_INF_FLAG, -- 消融术后严重感染标志
    f.TUM_LT_2CM_FLAG, -- 肿瘤最大径小于2厘米标志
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
FROM tmp.tmp_tum_ablat_qctag_trt_rpt_99_final f
;

