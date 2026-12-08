-- group: QC-神经系统专业
-- job_id: 501349743608719362
-- job_name: NEU_QCTAG_INP_EP_CSE_60
-- job_update_time: 2026-06-28 14:41:41
-- exported_at: 2026-07-07T10:28:09
-- NEU_QCTAG_INP_EP_CSE
-- 神经系统专项_惊厥性癫痫持续状态
-- 源库：HOSPITAL_HDW_GA2601.ods
-- 目标库：HOSPITAL_HDW_GA2601.public
-- 规则：不使用旧病案源表；主临时表只捕获参与 ODS 表的 lake_modified_at 增量。
-- flag 字段值域：98175=是，98176=否
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_main
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    source_person_id NUMERIC(19, 0),
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_main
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

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_main_key
ON tmp.tmp_neu_qctag_inp_ep_cse_main
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_01_base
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_01_base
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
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

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_01_base_key
ON tmp.tmp_neu_qctag_inp_ep_cse_01_base
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_02_dx;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_02_dx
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_02_dx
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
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

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_02_dx_key
ON tmp.tmp_neu_qctag_inp_ep_cse_02_dx
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_03_surg;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_03_surg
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_03_surg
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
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

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_03_surg_key
ON tmp.tmp_neu_qctag_inp_ep_cse_03_surg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_04_order;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_04_order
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_04_order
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_04_order_key
ON tmp.tmp_neu_qctag_inp_ep_cse_04_order
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_05_emr;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_05_emr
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_05_emr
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.source_encounter_id = ec.encounter_id
    AND m.source_hospital_soid = ec.hospital_soid
WHERE
    COALESCE(ec.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_05_emr_key
ON tmp.tmp_neu_qctag_inp_ep_cse_05_emr
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_06_bill;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_06_bill
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_contrast integer,
    has_nonionic_contrast integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_06_bill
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON m.source_encounter_id = bill.encounter_id
    AND m.source_hospital_soid = bill.hospital_soid
WHERE
    COALESCE(bill.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_06_bill_key
ON tmp.tmp_neu_qctag_inp_ep_cse_06_bill
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_07_followup;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_07_followup
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    followup_30d_at timestamp,
    followup_1y_at timestamp,
    has_followup_death integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_07_followup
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ep_cse_01_base b
    ON m.source_encounter_id = b.source_encounter_id
    AND m.source_hospital_soid = b.source_hospital_soid
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_07_followup_key
ON tmp.tmp_neu_qctag_inp_ep_cse_07_followup
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_99_final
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
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURG_TYPE_CODE varchar(64),
    SURG_TYPE_NO varchar(64),
    SURG_TYPE_NAME varchar(128),
    SEIZURE_ONSET_AT timestamp,
    SEIZURE_CONTROL_AT timestamp,
    EP_DIAG_CONFIRM_AT timestamp,
    EP_FLAG varchar(8),
    EP_FREQ_FLAG varchar(8),
    EP_3M_AEDSTD_FLAG varchar(8),
    EP_3M_FLAG varchar(8),
    EP_AEDSAE_FLAG varchar(8),
    EP_ETIEX_FLAG varchar(8),
    EP_PSYSCR_FLAG varchar(8),
    EP_WCA_PREG_FLAG varchar(8),
    EP_WCA_FLAG varchar(8),
    EP_ELE_SURG_FLAG varchar(8),
    EP_ELE_SURG_DTH_FLAG varchar(8),
    EP_SURG_FLAG varchar(8),
    EP_SURG_COMP_FLAG varchar(8),
    EP_SURG_PATH_FLAG varchar(8),
    EP_SURG_AEDCONT_FLAG varchar(8),
    CSE_FLAG varchar(8),
    CSE_CTRL1H_FLAG varchar(8),
    CSE_INITRX_FLAG varchar(8),
    CSE_EEGMON_FLAG varchar(8),
    CSE_NIMG_FLAG varchar(8),
    CSE_CSF_FLAG varchar(8),
    CSE_ETIOL_FLAG varchar(8),
    CSE_DTH_FLAG varchar(8),
    RCSE_FLAG varchar(8),
    RCSE_ANESRX_FLAG varchar(8),
    RCSE_INTUB_FLAG varchar(8),
    DEATH_AT timestamp,
    CSE_DTH30D_FLAG varchar(8),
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_99_final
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
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURG_TYPE_CODE,
    SURG_TYPE_NO,
    SURG_TYPE_NAME,
    SEIZURE_ONSET_AT,
    SEIZURE_CONTROL_AT,
    EP_DIAG_CONFIRM_AT,
    EP_FLAG,
    EP_FREQ_FLAG,
    EP_3M_AEDSTD_FLAG,
    EP_3M_FLAG,
    EP_AEDSAE_FLAG,
    EP_ETIEX_FLAG,
    EP_PSYSCR_FLAG,
    EP_WCA_PREG_FLAG,
    EP_WCA_FLAG,
    EP_ELE_SURG_FLAG,
    EP_ELE_SURG_DTH_FLAG,
    EP_SURG_FLAG,
    EP_SURG_COMP_FLAG,
    EP_SURG_PATH_FLAG,
    EP_SURG_AEDCONT_FLAG,
    CSE_FLAG,
    CSE_CTRL1H_FLAG,
    CSE_INITRX_FLAG,
    CSE_EEGMON_FLAG,
    CSE_NIMG_FLAG,
    CSE_CSF_FLAG,
    CSE_ETIOL_FLAG,
    CSE_DTH_FLAG,
    RCSE_FLAG,
    RCSE_ANESRX_FLAG,
    RCSE_INTUB_FLAG,
    DEATH_AT,
    CSE_DTH30D_FLAG,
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
    b.ADMIT_AT AS ADMIT_AT,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    surg.SURG_START_AT AS SURG_START_AT,
    surg.SURG_END_AT AS SURG_END_AT,
    surg.SURG_OPRT_CODE AS SURG_OPRT_CODE,
    surg.SURG_OPRT_NO AS SURG_OPRT_NO,
    surg.SURG_OPRT_NAME AS SURG_OPRT_NAME,
    surg.SURG_TYPE_CODE AS SURG_TYPE_CODE,
    surg.SURG_TYPE_NO AS SURG_TYPE_NO,
    surg.SURG_TYPE_NAME AS SURG_TYPE_NAME,
    emr.seizure_onset_at AS SEIZURE_ONSET_AT,
    emr.seizure_control_at AS SEIZURE_CONTROL_AT,
    COALESCE(dx.diagnosed_at, emr.ep_diag_confirm_at) AS EP_DIAG_CONFIRM_AT,
    CASE WHEN COALESCE(dx.has_ep, 0) = 1 THEN '98175' ELSE '98176' END AS EP_FLAG,
    CASE WHEN COALESCE(emr.has_seizure_frequency, 0) = 1 THEN '98175' ELSE '98176' END AS EP_FREQ_FLAG,
    CASE WHEN COALESCE(dx.diagnosed_at, b.ADMIT_AT) <= COALESCE(b.DISCHARGE_AT, clock_timestamp()) - INTERVAL '90 days' THEN '98175' ELSE '98176' END AS EP_3M_AEDSTD_FLAG,
    CASE WHEN COALESCE(dx.diagnosed_at, b.ADMIT_AT) <= COALESCE(b.DISCHARGE_AT, clock_timestamp()) - INTERVAL '90 days' THEN '98175' ELSE '98176' END AS EP_3M_FLAG,
    CASE WHEN COALESCE(emr.has_adverse_reaction, 0) = 1 THEN '98175' ELSE '98176' END AS EP_AEDSAE_FLAG,
    CASE WHEN COALESCE(ord.has_neuro_image, 0) = 1 AND (COALESCE(ord.has_eeg, 0) = 1 OR COALESCE(emr.has_eeg, 0) = 1) THEN '98175' ELSE '98176' END AS EP_ETIEX_FLAG,
    CASE WHEN COALESCE(emr.has_psych_screen, 0) = 1 OR emr.mmse_score IS NOT NULL OR emr.moca_score IS NOT NULL THEN '98175' ELSE '98176' END AS EP_PSYSCR_FLAG,
    CASE WHEN b.GENDER_NAME LIKE '%女%' AND EXTRACT(YEAR FROM AGE(COALESCE(b.DISCHARGE_AT, clock_timestamp()), b.BIRTH_DATE)) BETWEEN 18 AND 44 THEN '98175' ELSE '98176' END AS EP_WCA_PREG_FLAG,
    CASE WHEN b.GENDER_NAME LIKE '%女%' AND EXTRACT(YEAR FROM AGE(COALESCE(b.DISCHARGE_AT, clock_timestamp()), b.BIRTH_DATE)) BETWEEN 18 AND 44 THEN '98175' ELSE '98176' END AS EP_WCA_FLAG,
    CASE WHEN COALESCE(surg.has_ep_surgery, 0) = 1 AND COALESCE(ord.has_elective_surgery, 0) = 1 THEN '98175' ELSE '98176' END AS EP_ELE_SURG_FLAG,
    CASE WHEN b.DISCHARGE_OUTCOME_CODE = '136571' OR COALESCE(fu.has_followup_death, 0) = 1 THEN '98175' ELSE '98176' END AS EP_ELE_SURG_DTH_FLAG,
    CASE WHEN COALESCE(surg.has_ep_surgery, 0) = 1 THEN '98175' ELSE '98176' END AS EP_SURG_FLAG,
    CASE WHEN COALESCE(surg.has_complication, 0) = 1 OR COALESCE(emr.has_complication, 0) = 1 THEN '98175' ELSE '98176' END AS EP_SURG_COMP_FLAG,
    CASE WHEN COALESCE(surg.has_ep_surgery, 0) = 1 AND COALESCE(ord.has_pathology, 0) = 1 THEN '98175' ELSE '98176' END AS EP_SURG_PATH_FLAG,
    CASE WHEN COALESCE(ord.has_antiepileptic, 0) = 1 THEN '98175' ELSE '98176' END AS EP_SURG_AEDCONT_FLAG,
    CASE WHEN COALESCE(dx.has_cse, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_FLAG,
    CASE WHEN emr.seizure_control_at <= COALESCE(b.ADMIT_AT, emr.seizure_onset_at) + INTERVAL '60 minutes' THEN '98175' ELSE '98176' END AS CSE_CTRL1H_FLAG,
    CASE WHEN COALESCE(ord.has_antiepileptic, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_INITRX_FLAG,
    CASE WHEN COALESCE(ord.has_eeg, 0) = 1 OR COALESCE(emr.has_eeg, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_EEGMON_FLAG,
    CASE WHEN COALESCE(ord.has_neuro_image, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_NIMG_FLAG,
    CASE WHEN COALESCE(ord.has_csf, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_CSF_FLAG,
    CASE WHEN COALESCE(ord.has_neuro_image, 0) = 1 AND (COALESCE(ord.has_eeg, 0) = 1 OR COALESCE(emr.has_eeg, 0) = 1) THEN '98175' ELSE '98176' END AS CSE_ETIOL_FLAG,
    CASE WHEN b.DISCHARGE_OUTCOME_CODE = '136571' OR COALESCE(fu.has_followup_death, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_DTH_FLAG,
    CASE WHEN COALESCE(dx.has_cse, 0) = 1 AND (COALESCE(emr.has_refractory, 0) = 1 OR COALESCE(ord.has_anesthetic, 0) = 1) THEN '98175' ELSE '98176' END AS RCSE_FLAG,
    CASE WHEN COALESCE(ord.has_anesthetic, 0) = 1 THEN '98175' ELSE '98176' END AS RCSE_ANESRX_FLAG,
    CASE WHEN COALESCE(ord.has_intubation_or_mv, 0) = 1 OR COALESCE(emr.has_intubation_or_mv, 0) = 1 THEN '98175' ELSE '98176' END AS RCSE_INTUB_FLAG,
    CASE WHEN b.DISCHARGE_OUTCOME_CODE = '136571' OR COALESCE(fu.has_followup_death, 0) = 1 THEN b.DISCHARGE_AT END AS DEATH_AT,
    CASE WHEN COALESCE(fu.has_followup_death, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_DTH30D_FLAG,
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_02_dx dx
    ON b.source_encounter_id = dx.source_encounter_id
    AND b.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_03_surg surg
    ON b.source_encounter_id = surg.source_encounter_id
    AND b.source_hospital_soid = surg.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_04_order ord
    ON b.source_encounter_id = ord.source_encounter_id
    AND b.source_hospital_soid = ord.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_05_emr emr
    ON b.source_encounter_id = emr.source_encounter_id
    AND b.source_hospital_soid = emr.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_06_bill bill
    ON b.source_encounter_id = bill.source_encounter_id
    AND b.source_hospital_soid = bill.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_07_followup fu
    ON b.source_encounter_id = fu.source_encounter_id
    AND b.source_hospital_soid = fu.source_hospital_soid
WHERE
    COALESCE(dx.has_ep, 0) = 1 OR COALESCE(dx.has_cse, 0) = 1
;

DELETE FROM public.NEU_QCTAG_INP_EP_CSE t
USING tmp.tmp_neu_qctag_inp_ep_cse_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.NEU_QCTAG_INP_EP_CSE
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
    SURG_START_AT, -- 手术开始时间
    SURG_END_AT, -- 手术结束时间
    SURG_OPRT_CODE, -- 手术操作代码
    SURG_OPRT_NO, -- 手术操作编号
    SURG_OPRT_NAME, -- 手术操作名称
    SURG_TYPE_CODE, -- 手术类型代码
    SURG_TYPE_NO, -- 手术类型编号
    SURG_TYPE_NAME, -- 手术类型名称
    SEIZURE_ONSET_AT, -- 癫痫发作时间
    SEIZURE_CONTROL_AT, -- 癫痫发作控制时间
    EP_DIAG_CONFIRM_AT, -- 癫痫确诊时间
    EP_FLAG, -- 癫痫病例标志，术语值域：是=98175，否=98176
    EP_FREQ_FLAG, -- 癫痫+发作频率记录标志，术语值域：是=98175，否=98176
    EP_3M_AEDSTD_FLAG, -- 癫痫+确诊3月及以上+抗癫痫药物规范标志，术语值域：是=98175，否=98176
    EP_3M_FLAG, -- 癫痫+确诊3月及以上标志，术语值域：是=98175，否=98176
    EP_AEDSAE_FLAG, -- 癫痫+抗癫痫药物严重不良反应标志，术语值域：是=98175，否=98176
    EP_ETIEX_FLAG, -- 癫痫+病因学检查完成标志，术语值域：是=98175，否=98176
    EP_PSYSCR_FLAG, -- 癫痫+精神行为共患病筛查标志，术语值域：是=98175，否=98176
    EP_WCA_PREG_FLAG, -- 癫痫+育龄期女性+妊娠宣教标志，术语值域：是=98175，否=98176
    EP_WCA_FLAG, -- 癫痫+育龄期女性标志，术语值域：是=98175，否=98176
    EP_ELE_SURG_FLAG, -- 癫痫+择期+手术标志，术语值域：是=98175，否=98176
    EP_ELE_SURG_DTH_FLAG, -- EP_ELE_SURG_DTH_FLAG，术语值域：是=98175，否=98176
    EP_SURG_FLAG, -- 癫痫+手术标志，术语值域：是=98175，否=98176
    EP_SURG_COMP_FLAG, -- 癫痫+手术+术后并发症标志，术语值域：是=98175，否=98176
    EP_SURG_PATH_FLAG, -- 癫痫+手术+术后病理明确标志，术语值域：是=98175，否=98176
    EP_SURG_AEDCONT_FLAG, -- 癫痫+手术+继续抗癫痫药物标志，术语值域：是=98175，否=98176
    CSE_FLAG, -- 惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    CSE_CTRL1H_FLAG, -- 惊厥性癫痫持续状态+1小时内发作控制标志，术语值域：是=98175，否=98176
    CSE_INITRX_FLAG, -- 惊厥性癫痫持续状态+初始治疗标准方案标志，术语值域：是=98175，否=98176
    CSE_EEGMON_FLAG, -- 惊厥性癫痫持续状态+入院24小时内脑电监测标志，术语值域：是=98175，否=98176
    CSE_NIMG_FLAG, -- 惊厥性癫痫持续状态+入院72小时内神经影像检查标志，术语值域：是=98175，否=98176
    CSE_CSF_FLAG, -- 惊厥性癫痫持续状态+入院72小时内脑脊液检查标志，术语值域：是=98175，否=98176
    CSE_ETIOL_FLAG, -- 惊厥性癫痫持续状态+病因明确标志，术语值域：是=98175，否=98176
    CSE_DTH_FLAG, -- CSE_DTH_FLAG，术语值域：是=98175，否=98176
    RCSE_FLAG, -- 难治性惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    RCSE_ANESRX_FLAG, -- 难治性惊厥性癫痫持续状态+麻醉药物应用标志，术语值域：是=98175，否=98176
    RCSE_INTUB_FLAG, -- 难治性惊厥性癫痫持续状态+气管插管/机械通气标志，术语值域：是=98175，否=98176
    DEATH_AT, -- 死亡时间
    CSE_DTH30D_FLAG, -- 惊厥性癫痫持续状态+出院30天内死亡标志，术语值域：是=98175，否=98176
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
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.SURG_START_AT AS SURG_START_AT, -- 手术开始时间
    f.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    f.SURG_OPRT_CODE AS SURG_OPRT_CODE, -- 手术操作代码
    f.SURG_OPRT_NO AS SURG_OPRT_NO, -- 手术操作编号
    f.SURG_OPRT_NAME AS SURG_OPRT_NAME, -- 手术操作名称
    f.SURG_TYPE_CODE AS SURG_TYPE_CODE, -- 手术类型代码
    f.SURG_TYPE_NO AS SURG_TYPE_NO, -- 手术类型编号
    f.SURG_TYPE_NAME AS SURG_TYPE_NAME, -- 手术类型名称
    f.SEIZURE_ONSET_AT AS SEIZURE_ONSET_AT, -- 癫痫发作时间
    f.SEIZURE_CONTROL_AT AS SEIZURE_CONTROL_AT, -- 癫痫发作控制时间
    f.EP_DIAG_CONFIRM_AT AS EP_DIAG_CONFIRM_AT, -- 癫痫确诊时间
    f.EP_FLAG AS EP_FLAG, -- 癫痫病例标志，术语值域：是=98175，否=98176
    f.EP_FREQ_FLAG AS EP_FREQ_FLAG, -- 癫痫+发作频率记录标志，术语值域：是=98175，否=98176
    f.EP_3M_AEDSTD_FLAG AS EP_3M_AEDSTD_FLAG, -- 癫痫+确诊3月及以上+抗癫痫药物规范标志，术语值域：是=98175，否=98176
    f.EP_3M_FLAG AS EP_3M_FLAG, -- 癫痫+确诊3月及以上标志，术语值域：是=98175，否=98176
    f.EP_AEDSAE_FLAG AS EP_AEDSAE_FLAG, -- 癫痫+抗癫痫药物严重不良反应标志，术语值域：是=98175，否=98176
    f.EP_ETIEX_FLAG AS EP_ETIEX_FLAG, -- 癫痫+病因学检查完成标志，术语值域：是=98175，否=98176
    f.EP_PSYSCR_FLAG AS EP_PSYSCR_FLAG, -- 癫痫+精神行为共患病筛查标志，术语值域：是=98175，否=98176
    f.EP_WCA_PREG_FLAG AS EP_WCA_PREG_FLAG, -- 癫痫+育龄期女性+妊娠宣教标志，术语值域：是=98175，否=98176
    f.EP_WCA_FLAG AS EP_WCA_FLAG, -- 癫痫+育龄期女性标志，术语值域：是=98175，否=98176
    f.EP_ELE_SURG_FLAG AS EP_ELE_SURG_FLAG, -- 癫痫+择期+手术标志，术语值域：是=98175，否=98176
    f.EP_ELE_SURG_DTH_FLAG AS EP_ELE_SURG_DTH_FLAG, -- EP_ELE_SURG_DTH_FLAG，术语值域：是=98175，否=98176
    f.EP_SURG_FLAG AS EP_SURG_FLAG, -- 癫痫+手术标志，术语值域：是=98175，否=98176
    f.EP_SURG_COMP_FLAG AS EP_SURG_COMP_FLAG, -- 癫痫+手术+术后并发症标志，术语值域：是=98175，否=98176
    f.EP_SURG_PATH_FLAG AS EP_SURG_PATH_FLAG, -- 癫痫+手术+术后病理明确标志，术语值域：是=98175，否=98176
    f.EP_SURG_AEDCONT_FLAG AS EP_SURG_AEDCONT_FLAG, -- 癫痫+手术+继续抗癫痫药物标志，术语值域：是=98175，否=98176
    f.CSE_FLAG AS CSE_FLAG, -- 惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    f.CSE_CTRL1H_FLAG AS CSE_CTRL1H_FLAG, -- 惊厥性癫痫持续状态+1小时内发作控制标志，术语值域：是=98175，否=98176
    f.CSE_INITRX_FLAG AS CSE_INITRX_FLAG, -- 惊厥性癫痫持续状态+初始治疗标准方案标志，术语值域：是=98175，否=98176
    f.CSE_EEGMON_FLAG AS CSE_EEGMON_FLAG, -- 惊厥性癫痫持续状态+入院24小时内脑电监测标志，术语值域：是=98175，否=98176
    f.CSE_NIMG_FLAG AS CSE_NIMG_FLAG, -- 惊厥性癫痫持续状态+入院72小时内神经影像检查标志，术语值域：是=98175，否=98176
    f.CSE_CSF_FLAG AS CSE_CSF_FLAG, -- 惊厥性癫痫持续状态+入院72小时内脑脊液检查标志，术语值域：是=98175，否=98176
    f.CSE_ETIOL_FLAG AS CSE_ETIOL_FLAG, -- 惊厥性癫痫持续状态+病因明确标志，术语值域：是=98175，否=98176
    f.CSE_DTH_FLAG AS CSE_DTH_FLAG, -- CSE_DTH_FLAG，术语值域：是=98175，否=98176
    f.RCSE_FLAG AS RCSE_FLAG, -- 难治性惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    f.RCSE_ANESRX_FLAG AS RCSE_ANESRX_FLAG, -- 难治性惊厥性癫痫持续状态+麻醉药物应用标志，术语值域：是=98175，否=98176
    f.RCSE_INTUB_FLAG AS RCSE_INTUB_FLAG, -- 难治性惊厥性癫痫持续状态+气管插管/机械通气标志，术语值域：是=98175，否=98176
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.CSE_DTH30D_FLAG AS CSE_DTH30D_FLAG, -- 惊厥性癫痫持续状态+出院30天内死亡标志，术语值域：是=98175，否=98176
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_99_final f
;

