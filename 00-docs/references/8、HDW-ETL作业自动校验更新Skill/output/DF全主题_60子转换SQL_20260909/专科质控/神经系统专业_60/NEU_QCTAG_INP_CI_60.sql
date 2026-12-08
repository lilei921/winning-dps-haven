-- group: QC-神经系统专业
-- job_id: 501349548187707394
-- job_name: NEU_QCTAG_INP_CI_60
-- job_update_time: 2026-06-28 15:17:16
-- exported_at: 2026-07-07T10:28:09
-- NEU_QCTAG_INP_CI
-- 神经系统专项_脑梗死
-- 源库：HOSPITAL_HDW_GA2601.ods
-- 目标库：HOSPITAL_HDW_GA2601.public
-- 规则：不使用旧病案源表；主临时表只捕获参与 ODS 表的 lake_modified_at 增量。
-- flag 字段值域：98175=是，98176=否
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_main
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    source_person_id NUMERIC(19, 0),
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_main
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
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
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
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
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
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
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
LEFT JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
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
LEFT JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
INNER JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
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
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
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
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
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
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON ie.encounter_id = bill.encounter_id
    AND ie.hospital_soid = bill.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_main_key
ON tmp.tmp_neu_qctag_inp_ci_main
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_01_base
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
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
    DISCHARGE_OUTCOME_CODE varchar(64),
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

INSERT INTO tmp.tmp_neu_qctag_inp_ci_01_base
(
    source_encounter_id,
    source_hospital_soid,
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
    DISCHARGE_OUTCOME_CODE,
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
    m.source_encounter_id,
    m.source_hospital_soid,
    m.ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id, m.source_person_id) AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(ir.full_name, ie.full_name, m.ENCOUNTER_ID) AS VARCHAR) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS DATE) AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(ie.modified_at, ie.created_at, ie.discharged_from_hospital_at, ie.first_admitted_to_ward_at) AS RECORD_AT,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    CAST(ie.current_dept_no AS VARCHAR) AS DEPT_NO,
    CAST(ie.current_dept_name AS VARCHAR) AS DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.discharge_outcome_code AS VARCHAR) AS DISCHARGE_OUTCOME_CODE,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(ie.is_del, 0) AS smallint) AS IS_DEL,
    COALESCE(ie.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(ie.modified_at, clock_timestamp()) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON m.source_encounter_id = ir.encounter_id
    AND m.source_hospital_soid = ir.hospital_soid
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
    COALESCE(ie.is_del, 0) = 0
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_01_base_key
ON tmp.tmp_neu_qctag_inp_ci_01_base
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_02_dx;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_02_dx
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    diagnosis_no varchar(128),
    diagnosis_name varchar(256),
    diagnosed_at timestamp,
    onset_at timestamp,
    has_ci integer,
    has_ep integer,
    has_cse integer,
    has_pd integer,
    has_af integer,
    has_htn integer,
    has_dm integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_02_dx
(
    source_encounter_id,
    source_hospital_soid,
    diagnosis_no,
    diagnosis_name,
    diagnosed_at,
    onset_at,
    has_ci,
    has_ep,
    has_cse,
    has_pd,
    has_af,
    has_htn,
    has_dm
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    (ARRAY_AGG(dx.diagnosis_no ORDER BY dx.seq_no, dx.input_at, dx.patient_encounter_diagnosis_id))[1] AS diagnosis_no,
    (ARRAY_AGG(dx.diagnosis_desc ORDER BY dx.seq_no, dx.input_at, dx.patient_encounter_diagnosis_id))[1] AS diagnosis_name,
    MIN(COALESCE(dx.diagnosis_date, dx.input_at, dx.created_at)) AS diagnosed_at,
    MIN(dx.onset_date) AS onset_at,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'I63%' OR dx.diagnosis_no LIKE 'I65%' OR dx.diagnosis_no LIKE 'I66%' OR dx.diagnosis_desc LIKE '%脑梗%' OR dx.diagnosis_desc LIKE '%缺血性脑卒中%' THEN 1 ELSE 0 END) AS has_ci,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'G40%' OR dx.diagnosis_desc LIKE '%癫痫%' THEN 1 ELSE 0 END) AS has_ep,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'G41%' OR dx.diagnosis_desc LIKE '%癫痫持续状态%' THEN 1 ELSE 0 END) AS has_cse,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'G20%' OR dx.diagnosis_no LIKE 'G21%' OR dx.diagnosis_desc LIKE '%帕金森%' THEN 1 ELSE 0 END) AS has_pd,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'I48%' OR dx.diagnosis_desc LIKE '%房颤%' OR dx.diagnosis_desc LIKE '%心房颤动%' THEN 1 ELSE 0 END) AS has_af,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'I10%' OR dx.diagnosis_no LIKE 'I11%' OR dx.diagnosis_no LIKE 'I12%' OR dx.diagnosis_no LIKE 'I13%' OR dx.diagnosis_no LIKE 'I15%' OR dx.diagnosis_desc LIKE '%高血压%' THEN 1 ELSE 0 END) AS has_htn,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'E10%' OR dx.diagnosis_no LIKE 'E11%' OR dx.diagnosis_no LIKE 'E12%' OR dx.diagnosis_no LIKE 'E13%' OR dx.diagnosis_no LIKE 'E14%' OR dx.diagnosis_desc LIKE '%糖尿病%' THEN 1 ELSE 0 END) AS has_dm
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.source_encounter_id = dx.encounter_id
    AND m.source_hospital_soid = dx.hospital_soid
WHERE
    COALESCE(dx.is_del, 0) = 0
    AND dx.diagnosis_pri_sec_code = 98451
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_02_dx_key
ON tmp.tmp_neu_qctag_inp_ci_02_dx
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_03_surg;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_03_surg
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURG_TYPE_CODE varchar(64),
    SURG_TYPE_NO varchar(64),
    SURG_TYPE_NAME varchar(128),
    PUNCTURE_SITE varchar(128),
    ANGIO_PHASE_DESC varchar(512),
    has_dsa integer,
    has_cas integer,
    has_recanalization integer,
    has_ep_surgery integer,
    has_dbs integer,
    has_complication integer,
    first_puncture_at timestamp,
    first_reperfusion_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_03_surg
(
    source_encounter_id,
    source_hospital_soid,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURG_TYPE_CODE,
    SURG_TYPE_NO,
    SURG_TYPE_NAME,
    PUNCTURE_SITE,
    ANGIO_PHASE_DESC,
    has_dsa,
    has_cas,
    has_recanalization,
    has_ep_surgery,
    has_dbs,
    has_complication,
    first_puncture_at,
    first_reperfusion_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime)) AS SURG_START_AT,
    MIN(COALESCE(NULLIF(ar.operendtime, '')::TIMESTAMP, NULLIF(ar.anaesendtime, '')::TIMESTAMP, NULLIF(ar.outoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.endtime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.endtime, ''))::TIMESTAMP END, COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime))) AS SURG_END_AT,
    (ARRAY_AGG(op.regoptid ORDER BY COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime), op.regoptid))[1] AS SURG_OPRT_CODE,
    (ARRAY_AGG(COALESCE(op.designedoptcode, op.regoptid) ORDER BY COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime), op.regoptid))[1] AS SURG_OPRT_NO,
    (ARRAY_AGG(COALESCE(op.designedoptname, ar.realopername, op.optbody) ORDER BY COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime), op.regoptid))[1] AS SURG_OPRT_NAME,
    (ARRAY_AGG(COALESCE(op.optlevel, ar.optlevel) ORDER BY COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime), op.regoptid))[1] AS SURG_TYPE_CODE,
    (ARRAY_AGG(COALESCE(op.optlevel, ar.optlevel) ORDER BY COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime), op.regoptid))[1] AS SURG_TYPE_NO,
    (ARRAY_AGG(COALESCE(op.cutlevel, ar.optlevel, op.optlevel) ORDER BY COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime), op.regoptid))[1] AS SURG_TYPE_NAME,
    MAX(SUBSTRING(COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') FROM '(桡动脉|股动脉|肱动脉|颈动脉)')) AS PUNCTURE_SITE,
    MAX(COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '')) AS ANGIO_PHASE_DESC,
    MAX(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%DSA%', '%脑血管造影%', '%血管造影%']) THEN 1 ELSE 0 END) AS has_dsa,
    MAX(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE '%CAS%' OR (COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE '%颈动脉%' AND COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%支架%', '%置入%'])) THEN 1 ELSE 0 END) AS has_cas,
    MAX(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%取栓%', '%再通%', '%再灌注%', '%血管内治疗%']) THEN 1 ELSE 0 END) AS has_recanalization,
    MAX(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%癫痫%手术%', '%病灶切除%', '%致痫灶%']) THEN 1 ELSE 0 END) AS has_ep_surgery,
    MAX(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%DBS%', '%脑深部电刺激%']) THEN 1 ELSE 0 END) AS has_dbs,
    MAX(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%并发症%', '%血肿%', '%感染%', '%出血%']) OR COALESCE(ar.postoperstate, 0) <> 0 THEN 1 ELSE 0 END) AS has_complication,
    MIN(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%穿刺%', '%取栓%', '%血管内治疗%']) THEN COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime) END) AS first_puncture_at,
    MIN(CASE WHEN COALESCE(op.designedoptname, ar.realopername, op.optbody, ar.optbody, ar.summarycontent, '') ILIKE ANY (ARRAY['%再通%', '%再灌注%', '%取栓%']) THEN COALESCE(NULLIF(ar.operendtime, '')::TIMESTAMP, NULLIF(ar.anaesendtime, '')::TIMESTAMP, NULLIF(ar.outoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.endtime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.endtime, ''))::TIMESTAMP END, COALESCE(NULLIF(ar.operstarttime, '')::TIMESTAMP, NULLIF(ar.anaesstarttime, '')::TIMESTAMP, NULLIF(ar.inoperroomtime, '')::TIMESTAMP, CASE WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' AND NULLIF(op.starttime, '') ~ '^\d{1,2}:\d{2}' THEN (NULLIF(op.operadate, '') || ' ' || NULLIF(op.starttime, ''))::TIMESTAMP END, op.scheduledtime)) END) AS first_reperfusion_at
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
WHERE
    COALESCE(op.lake_del_flag, 0) = 0
    AND COALESCE(ar.lake_del_flag, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_03_surg_key
ON tmp.tmp_neu_qctag_inp_ci_03_surg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_04_order;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_04_order
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    first_thrombolysis_at timestamp,
    first_ct_at timestamp,
    first_lab_at timestamp,
    has_thrombolysis integer,
    has_antiplatelet integer,
    has_dapt integer,
    has_statin integer,
    has_antihypertensive integer,
    has_diabetes_drug integer,
    has_anticoagulant integer,
    has_antiepileptic integer,
    has_anesthetic integer,
    has_levodopa integer,
    has_eeg integer,
    has_csf integer,
    has_intubation_or_mv integer,
    has_rehab integer,
    has_dvt_prevention integer,
    has_contrast integer,
    has_nonionic_contrast integer,
    has_neuro_image integer,
    has_lab integer,
    has_pathology integer,
    has_elective_surgery integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_04_order
(
    source_encounter_id,
    source_hospital_soid,
    first_thrombolysis_at,
    first_ct_at,
    first_lab_at,
    has_thrombolysis,
    has_antiplatelet,
    has_dapt,
    has_statin,
    has_antihypertensive,
    has_diabetes_drug,
    has_anticoagulant,
    has_antiepileptic,
    has_anesthetic,
    has_levodopa,
    has_eeg,
    has_csf,
    has_intubation_or_mv,
    has_rehab,
    has_dvt_prevention,
    has_contrast,
    has_nonionic_contrast,
    has_neuro_image,
    has_lab,
    has_pathology,
    has_elective_surgery
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%阿替普酶%', '%尿激酶%', '%溶栓%']) THEN oi.created_at END) AS first_thrombolysis_at,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%头颅CT%', '%颅脑CT%', '%脑CT%']) THEN oi.created_at END) AS first_ct_at,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%检验%', '%血常规%', '%凝血%', '%生化%']) THEN oi.created_at END) AS first_lab_at,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%阿替普酶%', '%尿激酶%', '%溶栓%']) THEN 1 ELSE 0 END) AS has_thrombolysis,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%阿司匹林%', '%氯吡格雷%', '%替格瑞洛%', '%抗血小板%']) THEN 1 ELSE 0 END) AS has_antiplatelet,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%阿司匹林%', '%氯吡格雷%', '%替格瑞洛%']) THEN 1 ELSE 0 END) AS has_dapt,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE '%他汀%' THEN 1 ELSE 0 END) AS has_statin,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%降压%', '%硝苯地平%', '%氨氯地平%', '%缬沙坦%', '%厄贝沙坦%']) THEN 1 ELSE 0 END) AS has_antihypertensive,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%胰岛素%', '%二甲双胍%', '%降糖%']) THEN 1 ELSE 0 END) AS has_diabetes_drug,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%华法林%', '%利伐沙班%', '%达比加群%', '%阿哌沙班%', '%抗凝%']) THEN 1 ELSE 0 END) AS has_anticoagulant,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%抗癫痫%', '%卡马西平%', '%丙戊酸%', '%左乙拉西坦%', '%拉莫三嗪%']) THEN 1 ELSE 0 END) AS has_antiepileptic,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%丙泊酚%', '%咪达唑仑%']) THEN 1 ELSE 0 END) AS has_anesthetic,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%左旋多巴%', '%多巴丝肼%', '%普拉克索%', '%吡贝地尔%']) THEN 1 ELSE 0 END) AS has_levodopa,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%脑电图%', '%EEG%']) THEN 1 ELSE 0 END) AS has_eeg,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%脑脊液%', '%腰穿%']) THEN 1 ELSE 0 END) AS has_csf,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%气管插管%', '%机械通气%', '%呼吸机%']) THEN 1 ELSE 0 END) AS has_intubation_or_mv,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%康复%', '%吞咽%', '%步行训练%']) THEN 1 ELSE 0 END) AS has_rehab,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%DVT%', '%深静脉血栓%', '%气压治疗%']) THEN 1 ELSE 0 END) AS has_dvt_prevention,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE '%造影剂%' THEN 1 ELSE 0 END) AS has_contrast,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%非离子%', '%碘海醇%', '%碘普罗胺%', '%碘克沙醇%']) THEN 1 ELSE 0 END) AS has_nonionic_contrast,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%CT%', '%MRI%', '%磁共振%', '%影像%']) THEN 1 ELSE 0 END) AS has_neuro_image,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE ANY (ARRAY['%检验%', '%血常规%', '%凝血%', '%生化%']) THEN 1 ELSE 0 END) AS has_lab,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ILIKE '%病理%' THEN 1 ELSE 0 END) AS has_pathology,
    MAX(CASE WHEN oi.planned_surgery_date IS NOT NULL OR COALESCE(oi.order_item_content, '') ILIKE '%择期%' THEN 1 ELSE 0 END) AS has_elective_surgery
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_04_order_key
ON tmp.tmp_neu_qctag_inp_ci_04_order
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_05_emr;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_05_emr
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_seizure_frequency integer,
    has_adverse_reaction integer,
    has_psych_screen integer,
    has_pregnancy_education integer,
    has_rehab integer,
    has_eeg integer,
    has_refractory integer,
    has_intubation_or_mv integer,
    has_complication integer,
    has_asymptomatic integer,
    has_symptomatic integer,
    has_surgical_indication integer,
    has_quality_record integer,
    onset_at timestamp,
    em_visit_at timestamp,
    seizure_onset_at timestamp,
    seizure_control_at timestamp,
    ep_diag_confirm_at timestamp,
    nihss_score numeric(9, 2),
    mrs_pre_score numeric(9, 2),
    mrs_90d_score numeric(9, 2),
    stenosis_rate numeric(9, 2),
    mtici_grade varchar(32),
    hoehn_yahr_stage varchar(64),
    updrs_score numeric(9, 2),
    mmse_score numeric(9, 2),
    moca_score numeric(9, 2)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_05_emr
(
    source_encounter_id,
    source_hospital_soid,
    has_seizure_frequency,
    has_adverse_reaction,
    has_psych_screen,
    has_pregnancy_education,
    has_rehab,
    has_eeg,
    has_refractory,
    has_intubation_or_mv,
    has_complication,
    has_asymptomatic,
    has_symptomatic,
    has_surgical_indication,
    has_quality_record,
    onset_at,
    em_visit_at,
    seizure_onset_at,
    seizure_control_at,
    ep_diag_confirm_at,
    nihss_score,
    mrs_pre_score,
    mrs_90d_score,
    stenosis_rate,
    mtici_grade,
    hoehn_yahr_stage,
    updrs_score,
    mmse_score,
    moca_score
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE '%发作频率%' THEN 1 ELSE 0 END) AS has_seizure_frequency,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%不良反应%', '%药物不良%']) THEN 1 ELSE 0 END) AS has_adverse_reaction,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%精神%筛查%', '%抑郁%筛查%', '%焦虑%筛查%']) THEN 1 ELSE 0 END) AS has_psych_screen,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%妊娠宣教%', '%避孕%咨询%', '%生育%咨询%']) THEN 1 ELSE 0 END) AS has_pregnancy_education,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%康复%', '%吞咽%', '%步行%']) THEN 1 ELSE 0 END) AS has_rehab,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%脑电图%', '%EEG%']) THEN 1 ELSE 0 END) AS has_eeg,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%难治性%', '%一线%二线%无效%']) THEN 1 ELSE 0 END) AS has_refractory,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%气管插管%', '%机械通气%', '%呼吸机%']) THEN 1 ELSE 0 END) AS has_intubation_or_mv,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%并发症%', '%脑出血%', '%感染%', '%血肿%']) THEN 1 ELSE 0 END) AS has_complication,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE '%无症状%' THEN 1 ELSE 0 END) AS has_asymptomatic,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%症状性%', '%一过性脑缺血%', '%卒中%']) THEN 1 ELSE 0 END) AS has_symptomatic,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%手术指征%', '%狭窄%']) THEN 1 ELSE 0 END) AS has_surgical_indication,
    MAX(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%质控%', '%评估%', '%记录%']) THEN 1 ELSE 0 END) AS has_quality_record,
    MIN(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE '%发病%' THEN ec.created_at END) AS onset_at,
    MIN(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE '%急诊%' THEN ec.created_at END) AS em_visit_at,
    MIN(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE '%癫痫%发作%' THEN ec.created_at END) AS seizure_onset_at,
    MIN(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE ANY (ARRAY['%发作控制%', '%发作终止%']) THEN ec.created_at END) AS seizure_control_at,
    MIN(CASE WHEN COALESCE(ec.inp_emr_content_plain_text, '') ILIKE '%癫痫%确诊%' THEN ec.created_at END) AS ep_diag_confirm_at,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM 'NIHSS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '') AS numeric)) AS nihss_score,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM 'mRS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '') AS numeric)) AS mrs_pre_score,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM '90[^0-9]{0,20}mRS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '') AS numeric)) AS mrs_90d_score,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM '狭窄[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)%'), '') AS numeric)) AS stenosis_rate,
    MAX(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM '(mTICI\s*[0-3][a-c]?)')) AS mtici_grade,
    MAX(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM '(Hoehn[^，,\s]*)')) AS hoehn_yahr_stage,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM 'UPDRS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '') AS numeric)) AS updrs_score,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM 'MMSE[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '') AS numeric)) AS mmse_score,
    MAX(CAST(NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM 'MoCA[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '') AS numeric)) AS moca_score
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.source_encounter_id = ec.encounter_id
    AND m.source_hospital_soid = ec.hospital_soid
WHERE
    COALESCE(ec.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_05_emr_key
ON tmp.tmp_neu_qctag_inp_ci_05_emr
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_06_bill;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_06_bill
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_contrast integer,
    has_nonionic_contrast integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_06_bill
(
    source_encounter_id,
    source_hospital_soid,
    has_contrast,
    has_nonionic_contrast
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN COALESCE(bill.billing_resource_name, '') ILIKE '%造影剂%' THEN 1 ELSE 0 END) AS has_contrast,
    MAX(CASE WHEN COALESCE(bill.billing_resource_name, '') ILIKE ANY (ARRAY['%非离子%', '%碘海醇%', '%碘普罗胺%', '%碘克沙醇%']) THEN 1 ELSE 0 END) AS has_nonionic_contrast
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON m.source_encounter_id = bill.encounter_id
    AND m.source_hospital_soid = bill.hospital_soid
WHERE
    COALESCE(bill.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_06_bill_key
ON tmp.tmp_neu_qctag_inp_ci_06_bill
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_07_followup;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_07_followup
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    followup_30d_at timestamp,
    followup_1y_at timestamp,
    has_followup_death integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ci_07_followup
(
    source_encounter_id,
    source_hospital_soid,
    followup_30d_at,
    followup_1y_at,
    has_followup_death
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    CAST(NULLIF('', '') AS timestamp) AS followup_30d_at,
    CAST(NULLIF('', '') AS timestamp) AS followup_1y_at,
    0 AS has_followup_death
FROM tmp.tmp_neu_qctag_inp_ci_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ci_01_base b
    ON m.source_encounter_id = b.source_encounter_id
    AND m.source_hospital_soid = b.source_hospital_soid
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ci_07_followup_key
ON tmp.tmp_neu_qctag_inp_ci_07_followup
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ci_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_ci_99_final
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
    CI_FLAG varchar(8),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    ONSET_AT timestamp,
    ARRIVAL_AT timestamp,
    EM_VISIT_AT timestamp,
    CT_REPORT_AT timestamp,
    LAB_REPORT_AT timestamp,
    IVT_DRUG_AT timestamp,
    ARTERY_PUNCT_AT timestamp,
    REPERFUSION_AT timestamp,
    NIHSS_SCORE numeric(9,2),
    MTICI_GRADE varchar(32),
    CI_NIHSS_FLAG varchar(8),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURG_TYPE_CODE varchar(64),
    SURG_TYPE_NO varchar(64),
    SURG_TYPE_NAME varchar(128),
    CI_24HED_CT30M_FLAG varchar(8),
    CI_24HED_HCCT_FLAG varchar(8),
    CI_24HED_LAB45M_FLAG varchar(8),
    CI_24HED_HLAB_FLAG varchar(8),
    CI_45H_IVT_FLAG varchar(8),
    CI_45H_FLAG varchar(8),
    CI_IVT_DNT60_FLAG varchar(8),
    CI_IVT_FLAG varchar(8),
    CI_6H_ALVO_EVT_FLAG varchar(8),
    CI_6H_ALVO_FLAG varchar(8),
    CI_NDIS_FLAG varchar(8),
    CI_NDIS_DAPT_FLAG varchar(8),
    CI_APT48_FLAG varchar(8),
    CI_NWLK_DVT48_FLAG varchar(8),
    CI_NWLK_FLAG varchar(8),
    CI_STATIN_FLAG varchar(8),
    CI_AF_ACG_FLAG varchar(8),
    CI_AF_FLAG varchar(8),
    CI_VASC7_FLAG varchar(8),
    CI_SWLW_FLAG varchar(8),
    CI_REHAB_FLAG varchar(8),
    CI_24HADM_FLAG varchar(8),
    CI_24HEVT_FLAG varchar(8),
    CI_24HEVT_PIMG_FLAG varchar(8),
    CI_24HEVT_DPT90_FLAG varchar(8),
    CI_24HEVT_PRT60_FLAG varchar(8),
    CI_24HEVT_RECAN_FLAG varchar(8),
    CI_24HEVT_NEOEM_FLAG varchar(8),
    CI_24HEVT_SICH_FLAG varchar(8),
    CI_24HEVT_DTH_FLAG varchar(8),
    DEATH_FLAG varchar(8),
    DEATH_AT timestamp,
    CI_HTN_FLAG varchar(8),
    CI_DM_FLAG varchar(8),
    CI_DISAT_FLAG varchar(8),
    CI_DISSTAT_FLAG varchar(8),
    CI_HTN_AHTN_FLAG varchar(8),
    CI_DM_ADM_FLAG varchar(8),
    CI_AF_DISACG_FLAG varchar(8),
    MRS_90D_SCORE numeric(9,2),
    CI_24HEVT_MRS90_FLAG varchar(8),
    CI_24HEVT_MRS02_FLAG varchar(8),
    CI_24HEVT_DTH90_FLAG varchar(8),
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

INSERT INTO tmp.tmp_neu_qctag_inp_ci_99_final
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
    CI_FLAG,
    ADMIT_AT,
    DISCHARGE_AT,
    ONSET_AT,
    ARRIVAL_AT,
    EM_VISIT_AT,
    CT_REPORT_AT,
    LAB_REPORT_AT,
    IVT_DRUG_AT,
    ARTERY_PUNCT_AT,
    REPERFUSION_AT,
    NIHSS_SCORE,
    MTICI_GRADE,
    CI_NIHSS_FLAG,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURG_TYPE_CODE,
    SURG_TYPE_NO,
    SURG_TYPE_NAME,
    CI_24HED_CT30M_FLAG,
    CI_24HED_HCCT_FLAG,
    CI_24HED_LAB45M_FLAG,
    CI_24HED_HLAB_FLAG,
    CI_45H_IVT_FLAG,
    CI_45H_FLAG,
    CI_IVT_DNT60_FLAG,
    CI_IVT_FLAG,
    CI_6H_ALVO_EVT_FLAG,
    CI_6H_ALVO_FLAG,
    CI_NDIS_FLAG,
    CI_NDIS_DAPT_FLAG,
    CI_APT48_FLAG,
    CI_NWLK_DVT48_FLAG,
    CI_NWLK_FLAG,
    CI_STATIN_FLAG,
    CI_AF_ACG_FLAG,
    CI_AF_FLAG,
    CI_VASC7_FLAG,
    CI_SWLW_FLAG,
    CI_REHAB_FLAG,
    CI_24HADM_FLAG,
    CI_24HEVT_FLAG,
    CI_24HEVT_PIMG_FLAG,
    CI_24HEVT_DPT90_FLAG,
    CI_24HEVT_PRT60_FLAG,
    CI_24HEVT_RECAN_FLAG,
    CI_24HEVT_NEOEM_FLAG,
    CI_24HEVT_SICH_FLAG,
    CI_24HEVT_DTH_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    CI_HTN_FLAG,
    CI_DM_FLAG,
    CI_DISAT_FLAG,
    CI_DISSTAT_FLAG,
    CI_HTN_AHTN_FLAG,
    CI_DM_ADM_FLAG,
    CI_AF_DISACG_FLAG,
    MRS_90D_SCORE,
    CI_24HEVT_MRS90_FLAG,
    CI_24HEVT_MRS02_FLAG,
    CI_24HEVT_DTH90_FLAG,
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
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    b.PERSON_ID AS PERSON_ID,
    b.FULL_NAME AS FULL_NAME,
    b.BIRTH_DATE AS BIRTH_DATE,
    b.GENDER_CODE AS GENDER_CODE,
    b.GENDER_NO AS GENDER_NO,
    b.GENDER_NAME AS GENDER_NAME,
    b.RECORD_AT AS RECORD_AT,
    b.DEPT_ID AS DEPT_ID,
    b.DEPT_NO AS DEPT_NO,
    b.DEPT_NAME AS DEPT_NAME,
    CASE WHEN COALESCE(dx.has_ci, 0) = 1 THEN '98175' ELSE '98176' END AS CI_FLAG,
    b.ADMIT_AT AS ADMIT_AT,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(dx.onset_at, emr.onset_at) AS ONSET_AT,
    b.ADMIT_AT AS ARRIVAL_AT,
    COALESCE(emr.em_visit_at, b.ADMIT_AT) AS EM_VISIT_AT,
    ord.first_ct_at AS CT_REPORT_AT,
    ord.first_lab_at AS LAB_REPORT_AT,
    ord.first_thrombolysis_at AS IVT_DRUG_AT,
    surg.first_puncture_at AS ARTERY_PUNCT_AT,
    surg.first_reperfusion_at AS REPERFUSION_AT,
    emr.nihss_score AS NIHSS_SCORE,
    emr.mtici_grade AS MTICI_GRADE,
    CASE WHEN emr.nihss_score IS NOT NULL THEN '98175' ELSE '98176' END AS CI_NIHSS_FLAG,
    surg.SURG_START_AT AS SURG_START_AT,
    surg.SURG_END_AT AS SURG_END_AT,
    surg.SURG_OPRT_CODE AS SURG_OPRT_CODE,
    surg.SURG_OPRT_NO AS SURG_OPRT_NO,
    surg.SURG_OPRT_NAME AS SURG_OPRT_NAME,
    surg.SURG_TYPE_CODE AS SURG_TYPE_CODE,
    surg.SURG_TYPE_NO AS SURG_TYPE_NO,
    surg.SURG_TYPE_NAME AS SURG_TYPE_NAME,
    CASE WHEN ord.first_ct_at <= b.ADMIT_AT + INTERVAL '30 minutes' THEN '98175' ELSE '98176' END AS CI_24HED_CT30M_FLAG,
    CASE WHEN COALESCE(ord.has_neuro_image, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HED_HCCT_FLAG,
    CASE WHEN ord.first_lab_at <= b.ADMIT_AT + INTERVAL '45 minutes' THEN '98175' ELSE '98176' END AS CI_24HED_LAB45M_FLAG,
    CASE WHEN COALESCE(ord.has_lab, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HED_HLAB_FLAG,
    CASE WHEN COALESCE(ord.has_thrombolysis, 0) = 1 THEN '98175' ELSE '98176' END AS CI_45H_IVT_FLAG,
    CASE WHEN COALESCE(dx.onset_at, emr.onset_at) IS NOT NULL AND b.ADMIT_AT <= COALESCE(dx.onset_at, emr.onset_at) + INTERVAL '4.5 hours' THEN '98175' ELSE '98176' END AS CI_45H_FLAG,
    CASE WHEN ord.first_thrombolysis_at <= b.ADMIT_AT + INTERVAL '60 minutes' THEN '98175' ELSE '98176' END AS CI_IVT_DNT60_FLAG,
    CASE WHEN COALESCE(ord.has_thrombolysis, 0) = 1 THEN '98175' ELSE '98176' END AS CI_IVT_FLAG,
    CASE WHEN COALESCE(surg.has_recanalization, 0) = 1 THEN '98175' ELSE '98176' END AS CI_6H_ALVO_EVT_FLAG,
    CASE WHEN COALESCE(surg.has_recanalization, 0) = 1 THEN '98175' ELSE '98176' END AS CI_6H_ALVO_FLAG,
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS CI_NDIS_FLAG,
    CASE WHEN COALESCE(ord.has_dapt, 0) = 1 THEN '98175' ELSE '98176' END AS CI_NDIS_DAPT_FLAG,
    CASE WHEN COALESCE(ord.has_antiplatelet, 0) = 1 THEN '98175' ELSE '98176' END AS CI_APT48_FLAG,
    CASE WHEN COALESCE(ord.has_dvt_prevention, 0) = 1 THEN '98175' ELSE '98176' END AS CI_NWLK_DVT48_FLAG,
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS CI_NWLK_FLAG,
    CASE WHEN COALESCE(ord.has_statin, 0) = 1 THEN '98175' ELSE '98176' END AS CI_STATIN_FLAG,
    CASE WHEN COALESCE(ord.has_anticoagulant, 0) = 1 THEN '98175' ELSE '98176' END AS CI_AF_ACG_FLAG,
    CASE WHEN COALESCE(dx.has_af, 0) = 1 THEN '98175' ELSE '98176' END AS CI_AF_FLAG,
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS CI_VASC7_FLAG,
    CASE WHEN COALESCE(ord.has_rehab, 0) = 1 OR COALESCE(emr.has_rehab, 0) = 1 THEN '98175' ELSE '98176' END AS CI_SWLW_FLAG,
    CASE WHEN COALESCE(ord.has_rehab, 0) = 1 OR COALESCE(emr.has_rehab, 0) = 1 THEN '98175' ELSE '98176' END AS CI_REHAB_FLAG,
    CASE WHEN COALESCE(dx.onset_at, emr.onset_at) IS NOT NULL AND b.ADMIT_AT <= COALESCE(dx.onset_at, emr.onset_at) + INTERVAL '24 hours' THEN '98175' ELSE '98176' END AS CI_24HADM_FLAG,
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HEVT_FLAG,
    CASE WHEN COALESCE(ord.has_neuro_image, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HEVT_PIMG_FLAG,
    CASE WHEN surg.first_puncture_at <= b.ADMIT_AT + INTERVAL '90 minutes' THEN '98175' ELSE '98176' END AS CI_24HEVT_DPT90_FLAG,
    CASE WHEN surg.first_reperfusion_at <= surg.first_puncture_at + INTERVAL '60 minutes' THEN '98175' ELSE '98176' END AS CI_24HEVT_PRT60_FLAG,
    CASE WHEN COALESCE(surg.has_recanalization, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HEVT_RECAN_FLAG,
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HEVT_NEOEM_FLAG,
    CASE WHEN COALESCE(emr.has_quality_record, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HEVT_SICH_FLAG,
    CASE WHEN b.DISCHARGE_OUTCOME_CODE = '136571' OR COALESCE(fu.has_followup_death, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HEVT_DTH_FLAG,
    CASE WHEN b.DISCHARGE_OUTCOME_CODE = '136571' OR COALESCE(fu.has_followup_death, 0) = 1 THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    CASE WHEN b.DISCHARGE_OUTCOME_CODE = '136571' OR COALESCE(fu.has_followup_death, 0) = 1 THEN b.DISCHARGE_AT END AS DEATH_AT,
    CASE WHEN COALESCE(dx.has_htn, 0) = 1 THEN '98175' ELSE '98176' END AS CI_HTN_FLAG,
    CASE WHEN COALESCE(dx.has_dm, 0) = 1 THEN '98175' ELSE '98176' END AS CI_DM_FLAG,
    CASE WHEN COALESCE(ord.has_antiplatelet, 0) = 1 OR COALESCE(ord.has_anticoagulant, 0) = 1 THEN '98175' ELSE '98176' END AS CI_DISAT_FLAG,
    CASE WHEN COALESCE(ord.has_statin, 0) = 1 THEN '98175' ELSE '98176' END AS CI_DISSTAT_FLAG,
    CASE WHEN COALESCE(ord.has_antihypertensive, 0) = 1 THEN '98175' ELSE '98176' END AS CI_HTN_AHTN_FLAG,
    CASE WHEN COALESCE(ord.has_diabetes_drug, 0) = 1 THEN '98175' ELSE '98176' END AS CI_DM_ADM_FLAG,
    CASE WHEN COALESCE(ord.has_anticoagulant, 0) = 1 THEN '98175' ELSE '98176' END AS CI_AF_DISACG_FLAG,
    emr.mrs_90d_score AS MRS_90D_SCORE,
    CASE WHEN emr.mrs_90d_score IS NOT NULL THEN '98175' ELSE '98176' END AS CI_24HEVT_MRS90_FLAG,
    CASE WHEN emr.mrs_90d_score BETWEEN 0 AND 2 THEN '98175' ELSE '98176' END AS CI_24HEVT_MRS02_FLAG,
    CASE WHEN COALESCE(fu.has_followup_death, 0) = 1 THEN '98175' ELSE '98176' END AS CI_24HEVT_DTH90_FLAG,
    b.CURRENT_STATUS AS CURRENT_STATUS,
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID AS HOSPITAL_SOID,
    b.SYS_SOID AS SYS_SOID,
    b.IS_DEL AS IS_DEL,
    b.CREATED_AT AS CREATED_AT,
    b.MODIFIED_AT AS MODIFIED_AT,
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    b.IS_SYNC AS IS_SYNC,
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_ci_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_02_dx dx
    ON b.source_encounter_id = dx.source_encounter_id
    AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_03_surg surg
    ON b.source_encounter_id = surg.source_encounter_id
    AND b.source_hospital_soid = surg.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_04_order ord
    ON b.source_encounter_id = ord.source_encounter_id
    AND b.source_hospital_soid = ord.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_05_emr emr
    ON b.source_encounter_id = emr.source_encounter_id
    AND b.source_hospital_soid = emr.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_06_bill bill
    ON b.source_encounter_id = bill.source_encounter_id
    AND b.source_hospital_soid = bill.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ci_07_followup fu
    ON b.source_encounter_id = fu.source_encounter_id
    AND b.source_hospital_soid = fu.source_hospital_soid
WHERE
    COALESCE(dx.has_ci, 0) = 1
;

DELETE FROM public.NEU_QCTAG_INP_CI t
USING tmp.tmp_neu_qctag_inp_ci_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.NEU_QCTAG_INP_CI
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
    CI_FLAG, -- 脑梗死病例标志，术语值域：是=98175，否=98176
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    ONSET_AT, -- 发病时间
    ARRIVAL_AT, -- 到院时间
    EM_VISIT_AT, -- 急诊就诊时间
    CT_REPORT_AT, -- CT报告时间
    LAB_REPORT_AT, -- 检验报告时间
    IVT_DRUG_AT, -- 静脉溶栓给药时间
    ARTERY_PUNCT_AT, -- 动脉穿刺时间
    REPERFUSION_AT, -- 再灌注时间
    NIHSS_SCORE, -- NIHSS评分
    MTICI_GRADE, -- mTICI分级
    CI_NIHSS_FLAG, -- 脑梗死+入院时NIHSS评估标志，术语值域：是=98175，否=98176
    SURG_START_AT, -- 手术开始时间
    SURG_END_AT, -- 手术结束时间
    SURG_OPRT_CODE, -- 手术操作代码
    SURG_OPRT_NO, -- 手术操作编号
    SURG_OPRT_NAME, -- 手术操作名称
    SURG_TYPE_CODE, -- 手术类型代码
    SURG_TYPE_NO, -- 手术类型编号
    SURG_TYPE_NAME, -- 手术类型名称
    CI_24HED_CT30M_FLAG, -- 脑梗死+发病24小时内急诊就诊+30分钟内头颅CT完成标志，术语值域：是=98175，否=98176
    CI_24HED_HCCT_FLAG, -- 脑梗死+发病24小时内急诊就诊+头颅CT检查标志，术语值域：是=98175，否=98176
    CI_24HED_LAB45M_FLAG, -- 脑梗死+发病24小时内急诊就诊+45分钟内实验室检查完成标志，术语值域：是=98175，否=98176
    CI_24HED_HLAB_FLAG, -- 脑梗死+发病24小时内急诊就诊+实验室检查标志，术语值域：是=98175，否=98176
    CI_45H_IVT_FLAG, -- 脑梗死+发病4.5小时内到院+静脉溶栓标志，术语值域：是=98175，否=98176
    CI_45H_FLAG, -- 脑梗死+发病4.5小时内到院标志，术语值域：是=98175，否=98176
    CI_IVT_DNT60_FLAG, -- 脑梗死+静脉溶栓+DNT<60分钟标志，术语值域：是=98175，否=98176
    CI_IVT_FLAG, -- 脑梗死+静脉溶栓标志，术语值域：是=98175，否=98176
    CI_6H_ALVO_EVT_FLAG, -- 脑梗死+发病6小时内到院+前循环大血管闭塞+血管内治疗标志，术语值域：是=98175，否=98176
    CI_6H_ALVO_FLAG, -- 脑梗死+发病6小时内到院+前循环大血管闭塞标志，术语值域：是=98175，否=98176
    CI_NDIS_FLAG, -- 脑梗死+非致残性标志，术语值域：是=98175，否=98176
    CI_NDIS_DAPT_FLAG, -- 脑梗死+非致残性+发病24小时内双重强化抗血小板标志，术语值域：是=98175，否=98176
    CI_APT48_FLAG, -- 脑梗死+入院48小时内抗血小板标志，术语值域：是=98175，否=98176
    CI_NWLK_DVT48_FLAG, -- 脑梗死+不能自行行走+入院48小时内DVT预防标志，术语值域：是=98175，否=98176
    CI_NWLK_FLAG, -- 脑梗死+不能自行行走标志，术语值域：是=98175，否=98176
    CI_STATIN_FLAG, -- 脑梗死+住院期间他汀标志，术语值域：是=98175，否=98176
    CI_AF_ACG_FLAG, -- 脑梗死+合并房颤+住院期间抗凝标志，术语值域：是=98175，否=98176
    CI_AF_FLAG, -- 脑梗死+合并房颤标志，术语值域：是=98175，否=98176
    CI_VASC7_FLAG, -- 脑梗死+住院7天内血管评价标志，术语值域：是=98175，否=98176
    CI_SWLW_FLAG, -- 脑梗死+吞咽功能筛查标志，术语值域：是=98175，否=98176
    CI_REHAB_FLAG, -- 脑梗死+康复评估标志，术语值域：是=98175，否=98176
    CI_24HADM_FLAG, -- CI_24HADM_FLAG，术语值域：是=98175，否=98176
    CI_24HEVT_FLAG, -- 脑梗死+发病24小时内血管内治疗标志，术语值域：是=98175，否=98176
    CI_24HEVT_PIMG_FLAG, -- 脑梗死+发病24小时内血管内治疗+术前影像评估标志，术语值域：是=98175，否=98176
    CI_24HEVT_DPT90_FLAG, -- 脑梗死+发病24小时内血管内治疗+90分钟内动脉穿刺标志，术语值域：是=98175，否=98176
    CI_24HEVT_PRT60_FLAG, -- 脑梗死+发病24小时内血管内治疗+60分钟内再灌注标志，术语值域：是=98175，否=98176
    CI_24HEVT_RECAN_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后即刻再通标志，术语值域：是=98175，否=98176
    CI_24HEVT_NEOEM_FLAG, -- 脑梗死+发病24小时内血管内治疗+术中新发栓塞标志，术语值域：是=98175，否=98176
    CI_24HEVT_SICH_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后症状性颅内出血标志，术语值域：是=98175，否=98176
    CI_24HEVT_DTH_FLAG, -- CI_24HEVT_DTH_FLAG，术语值域：是=98175，否=98176
    DEATH_FLAG, -- 死亡标志，术语值域：是=98175，否=98176
    DEATH_AT, -- 死亡时间
    CI_HTN_FLAG, -- 脑梗死+合并高血压标志，术语值域：是=98175，否=98176
    CI_DM_FLAG, -- 脑梗死+合并糖尿病标志，术语值域：是=98175，否=98176
    CI_DISAT_FLAG, -- 脑梗死+出院时抗栓标志，术语值域：是=98175，否=98176
    CI_DISSTAT_FLAG, -- 脑梗死+出院时他汀标志，术语值域：是=98175，否=98176
    CI_HTN_AHTN_FLAG, -- 脑梗死+合并高血压+出院时降压标志，术语值域：是=98175，否=98176
    CI_DM_ADM_FLAG, -- 脑梗死+合并糖尿病+出院时降糖标志，术语值域：是=98175，否=98176
    CI_AF_DISACG_FLAG, -- 脑梗死+合并房颤+出院时抗凝标志，术语值域：是=98175，否=98176
    MRS_90D_SCORE, -- 90天mRS评分
    CI_24HEVT_MRS90_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后90天mRS评估标志，术语值域：是=98175，否=98176
    CI_24HEVT_MRS02_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后90天mRS 0-2标志，术语值域：是=98175，否=98176
    CI_24HEVT_DTH90_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后90天死亡标志，术语值域：是=98175，否=98176
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医院范围SOID
    HOSPITAL_SOID, -- 医院SOID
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
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编号
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.RECORD_AT AS RECORD_AT, -- 记录时间
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.CI_FLAG AS CI_FLAG, -- 脑梗死病例标志，术语值域：是=98175，否=98176
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.ONSET_AT AS ONSET_AT, -- 发病时间
    f.ARRIVAL_AT AS ARRIVAL_AT, -- 到院时间
    f.EM_VISIT_AT AS EM_VISIT_AT, -- 急诊就诊时间
    f.CT_REPORT_AT AS CT_REPORT_AT, -- CT报告时间
    f.LAB_REPORT_AT AS LAB_REPORT_AT, -- 检验报告时间
    f.IVT_DRUG_AT AS IVT_DRUG_AT, -- 静脉溶栓给药时间
    f.ARTERY_PUNCT_AT AS ARTERY_PUNCT_AT, -- 动脉穿刺时间
    f.REPERFUSION_AT AS REPERFUSION_AT, -- 再灌注时间
    f.NIHSS_SCORE AS NIHSS_SCORE, -- NIHSS评分
    f.MTICI_GRADE AS MTICI_GRADE, -- mTICI分级
    f.CI_NIHSS_FLAG AS CI_NIHSS_FLAG, -- 脑梗死+入院时NIHSS评估标志，术语值域：是=98175，否=98176
    f.SURG_START_AT AS SURG_START_AT, -- 手术开始时间
    f.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    f.SURG_OPRT_CODE AS SURG_OPRT_CODE, -- 手术操作代码
    f.SURG_OPRT_NO AS SURG_OPRT_NO, -- 手术操作编号
    f.SURG_OPRT_NAME AS SURG_OPRT_NAME, -- 手术操作名称
    f.SURG_TYPE_CODE AS SURG_TYPE_CODE, -- 手术类型代码
    f.SURG_TYPE_NO AS SURG_TYPE_NO, -- 手术类型编号
    f.SURG_TYPE_NAME AS SURG_TYPE_NAME, -- 手术类型名称
    f.CI_24HED_CT30M_FLAG AS CI_24HED_CT30M_FLAG, -- 脑梗死+发病24小时内急诊就诊+30分钟内头颅CT完成标志，术语值域：是=98175，否=98176
    f.CI_24HED_HCCT_FLAG AS CI_24HED_HCCT_FLAG, -- 脑梗死+发病24小时内急诊就诊+头颅CT检查标志，术语值域：是=98175，否=98176
    f.CI_24HED_LAB45M_FLAG AS CI_24HED_LAB45M_FLAG, -- 脑梗死+发病24小时内急诊就诊+45分钟内实验室检查完成标志，术语值域：是=98175，否=98176
    f.CI_24HED_HLAB_FLAG AS CI_24HED_HLAB_FLAG, -- 脑梗死+发病24小时内急诊就诊+实验室检查标志，术语值域：是=98175，否=98176
    f.CI_45H_IVT_FLAG AS CI_45H_IVT_FLAG, -- 脑梗死+发病4.5小时内到院+静脉溶栓标志，术语值域：是=98175，否=98176
    f.CI_45H_FLAG AS CI_45H_FLAG, -- 脑梗死+发病4.5小时内到院标志，术语值域：是=98175，否=98176
    f.CI_IVT_DNT60_FLAG AS CI_IVT_DNT60_FLAG, -- 脑梗死+静脉溶栓+DNT<60分钟标志，术语值域：是=98175，否=98176
    f.CI_IVT_FLAG AS CI_IVT_FLAG, -- 脑梗死+静脉溶栓标志，术语值域：是=98175，否=98176
    f.CI_6H_ALVO_EVT_FLAG AS CI_6H_ALVO_EVT_FLAG, -- 脑梗死+发病6小时内到院+前循环大血管闭塞+血管内治疗标志，术语值域：是=98175，否=98176
    f.CI_6H_ALVO_FLAG AS CI_6H_ALVO_FLAG, -- 脑梗死+发病6小时内到院+前循环大血管闭塞标志，术语值域：是=98175，否=98176
    f.CI_NDIS_FLAG AS CI_NDIS_FLAG, -- 脑梗死+非致残性标志，术语值域：是=98175，否=98176
    f.CI_NDIS_DAPT_FLAG AS CI_NDIS_DAPT_FLAG, -- 脑梗死+非致残性+发病24小时内双重强化抗血小板标志，术语值域：是=98175，否=98176
    f.CI_APT48_FLAG AS CI_APT48_FLAG, -- 脑梗死+入院48小时内抗血小板标志，术语值域：是=98175，否=98176
    f.CI_NWLK_DVT48_FLAG AS CI_NWLK_DVT48_FLAG, -- 脑梗死+不能自行行走+入院48小时内DVT预防标志，术语值域：是=98175，否=98176
    f.CI_NWLK_FLAG AS CI_NWLK_FLAG, -- 脑梗死+不能自行行走标志，术语值域：是=98175，否=98176
    f.CI_STATIN_FLAG AS CI_STATIN_FLAG, -- 脑梗死+住院期间他汀标志，术语值域：是=98175，否=98176
    f.CI_AF_ACG_FLAG AS CI_AF_ACG_FLAG, -- 脑梗死+合并房颤+住院期间抗凝标志，术语值域：是=98175，否=98176
    f.CI_AF_FLAG AS CI_AF_FLAG, -- 脑梗死+合并房颤标志，术语值域：是=98175，否=98176
    f.CI_VASC7_FLAG AS CI_VASC7_FLAG, -- 脑梗死+住院7天内血管评价标志，术语值域：是=98175，否=98176
    f.CI_SWLW_FLAG AS CI_SWLW_FLAG, -- 脑梗死+吞咽功能筛查标志，术语值域：是=98175，否=98176
    f.CI_REHAB_FLAG AS CI_REHAB_FLAG, -- 脑梗死+康复评估标志，术语值域：是=98175，否=98176
    f.CI_24HADM_FLAG AS CI_24HADM_FLAG, -- CI_24HADM_FLAG，术语值域：是=98175，否=98176
    f.CI_24HEVT_FLAG AS CI_24HEVT_FLAG, -- 脑梗死+发病24小时内血管内治疗标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_PIMG_FLAG AS CI_24HEVT_PIMG_FLAG, -- 脑梗死+发病24小时内血管内治疗+术前影像评估标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_DPT90_FLAG AS CI_24HEVT_DPT90_FLAG, -- 脑梗死+发病24小时内血管内治疗+90分钟内动脉穿刺标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_PRT60_FLAG AS CI_24HEVT_PRT60_FLAG, -- 脑梗死+发病24小时内血管内治疗+60分钟内再灌注标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_RECAN_FLAG AS CI_24HEVT_RECAN_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后即刻再通标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_NEOEM_FLAG AS CI_24HEVT_NEOEM_FLAG, -- 脑梗死+发病24小时内血管内治疗+术中新发栓塞标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_SICH_FLAG AS CI_24HEVT_SICH_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后症状性颅内出血标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_DTH_FLAG AS CI_24HEVT_DTH_FLAG, -- CI_24HEVT_DTH_FLAG，术语值域：是=98175，否=98176
    f.DEATH_FLAG AS DEATH_FLAG, -- 死亡标志，术语值域：是=98175，否=98176
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.CI_HTN_FLAG AS CI_HTN_FLAG, -- 脑梗死+合并高血压标志，术语值域：是=98175，否=98176
    f.CI_DM_FLAG AS CI_DM_FLAG, -- 脑梗死+合并糖尿病标志，术语值域：是=98175，否=98176
    f.CI_DISAT_FLAG AS CI_DISAT_FLAG, -- 脑梗死+出院时抗栓标志，术语值域：是=98175，否=98176
    f.CI_DISSTAT_FLAG AS CI_DISSTAT_FLAG, -- 脑梗死+出院时他汀标志，术语值域：是=98175，否=98176
    f.CI_HTN_AHTN_FLAG AS CI_HTN_AHTN_FLAG, -- 脑梗死+合并高血压+出院时降压标志，术语值域：是=98175，否=98176
    f.CI_DM_ADM_FLAG AS CI_DM_ADM_FLAG, -- 脑梗死+合并糖尿病+出院时降糖标志，术语值域：是=98175，否=98176
    f.CI_AF_DISACG_FLAG AS CI_AF_DISACG_FLAG, -- 脑梗死+合并房颤+出院时抗凝标志，术语值域：是=98175，否=98176
    f.MRS_90D_SCORE AS MRS_90D_SCORE, -- 90天mRS评分
    f.CI_24HEVT_MRS90_FLAG AS CI_24HEVT_MRS90_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后90天mRS评估标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_MRS02_FLAG AS CI_24HEVT_MRS02_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后90天mRS 0-2标志，术语值域：是=98175，否=98176
    f.CI_24HEVT_DTH90_FLAG AS CI_24HEVT_DTH90_FLAG, -- 脑梗死+发病24小时内血管内治疗+术后90天死亡标志，术语值域：是=98175，否=98176
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_neu_qctag_inp_ci_99_final f
;

