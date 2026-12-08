-- ============================================================
-- LTX_QCTAG_SURG_RPT 抽取脚本
-- 目标表 public.LTX_QCTAG_SURG_RPT
-- 来源 ods_win60 住院业务表和 ods_wn_sm 手麻手术记录
-- 规则 肝脏移植手术按 ICD-9-CM-3 50.59 或现场手术名称匹配识别
-- 说明 手术执行上报标签使用手麻手术开始和结束时间计算手术时长标签，缺少结构化来源的专科标签按否值输出
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ltx_qctag_surg_rpt_main;

CREATE TABLE tmp.tmp_ltx_qctag_surg_rpt_main
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_SRC numeric,
    HOSPITAL_SOID varchar(64),
    HOSPITAL_SOID_SRC numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ltx_qctag_surg_rpt_main
(
    ENCOUNTER_ID,
    ENCOUNTER_ID_SRC,
    HOSPITAL_SOID,
    HOSPITAL_SOID_SRC,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    SOURCE_TABLE_CREATED_AT,
    LOCAL_TABLE_CREATED_AT
)
SELECT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    CAST(COALESCE(hos.id, org.id) AS varchar) AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    MIN(CAST(NULLIF(ar.operstarttime, '') AS timestamp)) AS SURG_START_AT,
    MAX(CAST(NULLIF(ar.operendtime, '') AS timestamp)) AS SURG_END_AT,
    MIN(CAST(COALESCE(op.designedoptcode, op.regoptid) AS varchar)) AS SURG_OPRT_CODE,
    MIN(CAST(COALESCE(op.designedoptcode, op.regoptid) AS varchar)) AS SURG_OPRT_NO,
    MAX(CAST(COALESCE(ar.realopername, op.designedoptname, op.optbody, ar.summarycontent) AS varchar)) AS SURG_OPRT_NAME,
    CAST(COALESCE(MAX(op.lake_del_flag), MAX(ar.lake_del_flag), 0) AS smallint) AS IS_DEL,
    MAX(op.lake_modified_at) AS CREATED_AT,
    GREATEST(MAX(op.lake_modified_at), MAX(ar.lake_modified_at), MAX(ie.lake_modified_at)) AS MODIFIED_AT,
    TO_CHAR(MAX(op.lake_modified_at), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
    TO_CHAR(NOW(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
LEFT JOIN ods_win60.inpatient_record ir_main
    ON ie.encounter_id = ir_main.encounter_id
    AND ie.hospital_soid = ir_main.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp_main
    ON pp_main.biz_patid = ir_main.person_id
LEFT JOIN ods_sf.p_visit_record vr_main
    ON vr_main.biz_code = pp_main.plan_patient_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ir_main.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pp_main.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR vr_main.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(op.lake_del_flag, 0) = 0
    AND (
        COALESCE(op.designedoptcode, '') LIKE '50.59%'
        OR COALESCE(ar.realopername, op.designedoptname, op.optbody, ar.summarycontent, '') LIKE '%肝脏移植%'
        OR COALESCE(ar.realopername, op.designedoptname, op.optbody, ar.summarycontent, '') LIKE '%肝%移植%'
    )
GROUP BY
    ie.encounter_id,
    ie.hospital_soid,
    hos.id,
    org.id;

CREATE INDEX idx_tmp_ltx_qctag_surg_rpt_main_key
ON tmp.tmp_ltx_qctag_surg_rpt_main (ENCOUNTER_ID_SRC, HOSPITAL_SOID_SRC, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_ltx_qctag_surg_rpt_02_diag;

CREATE TABLE tmp.tmp_ltx_qctag_surg_rpt_02_diag
(
    ENCOUNTER_ID varchar(64),
    HCC_DIAG_FLAG varchar(8),
    LIV_BENIGN_DIAG_FLAG varchar(8),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(256)
);

INSERT INTO tmp.tmp_ltx_qctag_surg_rpt_02_diag
(
    ENCOUNTER_ID,
    HCC_DIAG_FLAG,
    LIV_BENIGN_DIAG_FLAG,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME
)
SELECT
    m.ENCOUNTER_ID,
    CASE
        WHEN MAX(CASE WHEN dx.diagnosis_no IN ('C22.0', 'C22.9') OR dx.diagnosis_desc ~ '(肝细胞癌|肝癌|肝恶性肿瘤)' THEN 1 ELSE 0 END) = 1
        THEN '98175' ELSE '98176'
    END AS HCC_DIAG_FLAG,
    CASE
        WHEN MAX(CASE WHEN dx.diagnosis_desc ~ '(良性|肝硬化|肝衰竭|肝豆状核变性|肝血管瘤|肝腺瘤)' AND COALESCE(dx.diagnosis_no, '') NOT LIKE 'C22%' THEN 1 ELSE 0 END) = 1
        THEN '98175' ELSE '98176'
    END AS LIV_BENIGN_DIAG_FLAG,
    MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_no END) AS PRIMARY_DIAG_NO,
    MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_desc END) AS PRIMARY_DIAG_NAME
FROM tmp.tmp_ltx_qctag_surg_rpt_main m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.ENCOUNTER_ID_SRC = dx.encounter_id
    AND m.HOSPITAL_SOID_SRC = dx.hospital_soid
WHERE
    COALESCE(dx.lake_del_flag, 0) = 0
    OR dx.encounter_id IS NULL
GROUP BY
    m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ltx_qctag_surg_rpt_02_diag_key
ON tmp.tmp_ltx_qctag_surg_rpt_02_diag (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_ltx_qctag_surg_rpt_03_attending;

CREATE TABLE tmp.tmp_ltx_qctag_surg_rpt_03_attending
(
    ENCOUNTER_ID varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128)
);

INSERT INTO tmp.tmp_ltx_qctag_surg_rpt_03_attending
(
    ENCOUNTER_ID,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME
)
SELECT
    m.ENCOUNTER_ID,
    MAX(CAST(ip.employee_id AS varchar)) AS ATTENDING_DOCTOR_ID,
    MAX(emp.employee_no) AS ATTENDING_DOCTOR_NO,
    MAX(emp.employee_name) AS ATTENDING_DOCTOR_NAME
FROM tmp.tmp_ltx_qctag_surg_rpt_main m
LEFT JOIN ods_win60.inpatient_participant ip
    ON m.ENCOUNTER_ID_SRC = ip.encounter_id
    AND m.HOSPITAL_SOID_SRC = ip.hospital_soid
LEFT JOIN ods_win60.employee_info emp
    ON ip.employee_id = emp.employee_id
WHERE
    ip.inpat_participant_type_code = 1000096
    OR ip.encounter_id IS NULL
GROUP BY
    m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ltx_qctag_surg_rpt_03_attending_key
ON tmp.tmp_ltx_qctag_surg_rpt_03_attending (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_ltx_qctag_surg_rpt_04_followup;

CREATE TABLE tmp.tmp_ltx_qctag_surg_rpt_04_followup
(
    ENCOUNTER_ID varchar(64),
    FOLLOWUP_AT timestamp,
    FOLLOWUP_ID varchar(64),
    FU_ENC_1Y_ID varchar(64),
    FOLLOWUP_1Y_AT timestamp,
    FU_ENC_3Y_ID varchar(64),
    FOLLOWUP_3Y_AT timestamp,
    FU_ENC_5Y_ID varchar(64),
    FOLLOWUP_5Y_AT timestamp
);

INSERT INTO tmp.tmp_ltx_qctag_surg_rpt_04_followup
(
    ENCOUNTER_ID,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FU_ENC_1Y_ID,
    FOLLOWUP_1Y_AT,
    FU_ENC_3Y_ID,
    FOLLOWUP_3Y_AT,
    FU_ENC_5Y_ID,
    FOLLOWUP_5Y_AT
)
SELECT
    m.ENCOUNTER_ID,
    MAX(COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time)) AS FOLLOWUP_AT,
    COALESCE(MAX(COALESCE(vr.record_code, pp.plan_patient_code)), MAX(CONCAT(m.HOSP_SCOPE_SOID, '_', m.ENCOUNTER_ID))) AS FOLLOWUP_ID,
    MAX(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_1Y_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= m.SURG_END_AT + INTERVAL '330 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= m.SURG_END_AT + INTERVAL '395 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_1Y_AT,
    MAX(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= m.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= m.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_3Y_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= m.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= m.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_3Y_AT,
    MAX(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= m.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= m.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_5Y_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= m.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= m.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_5Y_AT
FROM tmp.tmp_ltx_qctag_surg_rpt_main m
LEFT JOIN ods_win60.inpatient_record ir
    ON m.ENCOUNTER_ID_SRC = ir.encounter_id
    AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ir.person_id
LEFT JOIN ods_sf.p_visit_record vr
    ON vr.biz_code = pp.plan_patient_code
GROUP BY
    m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ltx_qctag_surg_rpt_04_followup_key
ON tmp.tmp_ltx_qctag_surg_rpt_04_followup (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_ltx_qctag_surg_rpt_99_final;

CREATE TABLE tmp.tmp_ltx_qctag_surg_rpt_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(256),
    PERSON_ID varchar(64),
    FULL_NAME varchar(256),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(256),
    RECORD_AT timestamp,
    ADMIT_AT timestamp,
    ADMIT_DEPT_ID varchar(64),
    ADMIT_DEPT_NO varchar(64),
    ADMIT_DEPT_NAME varchar(256),
    DISCHARGE_AT timestamp,
    DISCH_DEPT_ID varchar(64),
    DISCH_DEPT_NO varchar(64),
    DISCH_DEPT_NAME varchar(256),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(256),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(256),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(64),
    SURG_OPRT_NAME varchar(256),
    SURGERY_FLAG varchar(8),
    LTX_SURGERY_FLAG varchar(8),
    ADULT_PAT_FLAG varchar(8),
    HCC_DIAG_FLAG varchar(8),
    LIV_BENIGN_DIAG_FLAG varchar(8),
    TUM_SINGLE_LE_5CM_FLAG varchar(8),
    TUM_MULTI_LE3_LE3CM_FLAG varchar(8),
    COLD_ISCH_HOURS numeric(12,2),
    ANHEP_MIN numeric(12,2),
    SURG_HOURS numeric(12,2),
    INTRAOP_BLD_LOSS_ML numeric(12,2),
    COMPL_ONSET_DT timestamp,
    REJECT_ONSET_DT timestamp,
    INFECT_ONSET_DT timestamp,
    COLD_ISCH_LE6H_FLAG varchar(8),
    COLD_ISCH_6TO12H_FLAG varchar(8),
    COLD_ISCH_GT12H_FLAG varchar(8),
    ANHEP_LE60MIN_FLAG varchar(8),
    ANHEP_60TO120MIN_FLAG varchar(8),
    ANHEP_GT120MIN_FLAG varchar(8),
    SURG_TIME_LE6H_FLAG varchar(8),
    SURG_TIME_6TO10H_FLAG varchar(8),
    SURG_TIME_GT10H_FLAG varchar(8),
    INTRAOP_BLD_LOSS_GE2K_FLAG varchar(8),
    POST_EAD_FLAG varchar(8),
    UNPLAN_REOP_FLAG varchar(8),
    VASC_COMP_1W_FLAG varchar(8),
    VASC_COMP_1M_FLAG varchar(8),
    VASC_COMP_3M_FLAG varchar(8),
    REJECT_1W_FLAG varchar(8),
    REJECT_1M_FLAG varchar(8),
    REJECT_6M_FLAG varchar(8),
    REJECT_1Y_FLAG varchar(8),
    BIL_COMP_1M_FLAG varchar(8),
    BIL_COMP_6M_FLAG varchar(8),
    BIL_COMP_1Y_FLAG varchar(8),
    MDR_INFECT_1W_FLAG varchar(8),
    MDR_INFECT_1M_FLAG varchar(8),
    MDR_INFECT_6M_FLAG varchar(8),
    MDR_INFECT_1Y_FLAG varchar(8),
    DEATH_30D_FLAG varchar(8),
    DISCHARGE_OUTCOME_CODE varchar(64),
    DISCHARGE_OUTCOME_NO varchar(64),
    DISCHARGE_OUTCOME_NAME varchar(256),
    DISCH_DEATH_FLAG varchar(8),
    DEATH_AT timestamp,
    UPLOAD_FLAG varchar(8),
    UPLOAD_RECV_ORG varchar(256),
    UPLOAD_AT timestamp,
    UPLOAD_RPT_ID varchar(64),
    DATA_COMPL_SCORE numeric(12,2),
    CASE_AUTH_SCORE numeric(12,2),
    RPT_WITHIN_72H_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp,
    SYS_DATA_SOURCE varchar(64),
    IS_SYNC varchar(64),
    LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ltx_qctag_surg_rpt_99_final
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
    ADMIT_AT,
    ADMIT_DEPT_ID,
    ADMIT_DEPT_NO,
    ADMIT_DEPT_NAME,
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURGERY_FLAG,
    LTX_SURGERY_FLAG,
    ADULT_PAT_FLAG,
    HCC_DIAG_FLAG,
    LIV_BENIGN_DIAG_FLAG,
    TUM_SINGLE_LE_5CM_FLAG,
    TUM_MULTI_LE3_LE3CM_FLAG,
    COLD_ISCH_HOURS,
    ANHEP_MIN,
    SURG_HOURS,
    INTRAOP_BLD_LOSS_ML,
    COMPL_ONSET_DT,
    REJECT_ONSET_DT,
    INFECT_ONSET_DT,
    COLD_ISCH_LE6H_FLAG,
    COLD_ISCH_6TO12H_FLAG,
    COLD_ISCH_GT12H_FLAG,
    ANHEP_LE60MIN_FLAG,
    ANHEP_60TO120MIN_FLAG,
    ANHEP_GT120MIN_FLAG,
    SURG_TIME_LE6H_FLAG,
    SURG_TIME_6TO10H_FLAG,
    SURG_TIME_GT10H_FLAG,
    INTRAOP_BLD_LOSS_GE2K_FLAG,
    POST_EAD_FLAG,
    UNPLAN_REOP_FLAG,
    VASC_COMP_1W_FLAG,
    VASC_COMP_1M_FLAG,
    VASC_COMP_3M_FLAG,
    REJECT_1W_FLAG,
    REJECT_1M_FLAG,
    REJECT_6M_FLAG,
    REJECT_1Y_FLAG,
    BIL_COMP_1M_FLAG,
    BIL_COMP_6M_FLAG,
    BIL_COMP_1Y_FLAG,
    MDR_INFECT_1W_FLAG,
    MDR_INFECT_1M_FLAG,
    MDR_INFECT_6M_FLAG,
    MDR_INFECT_1Y_FLAG,
    DEATH_30D_FLAG,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    DISCH_DEATH_FLAG,
    DEATH_AT,
    UPLOAD_FLAG,
    UPLOAD_RECV_ORG,
    UPLOAD_AT,
    UPLOAD_RPT_ID,
    DATA_COMPL_SCORE,
    CASE_AUTH_SCORE,
    RPT_WITHIN_72H_FLAG,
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
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS varchar) AS ENCOUNTER_TYPE_CODE,
    enc_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id) AS varchar) AS PERSON_ID,
    COALESCE(ir.full_name, ie.full_name) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS date) AS BIRTH_DATE,
    CAST(ie.gender_code AS varchar) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    m.CREATED_AT AS RECORD_AT,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    CAST(ie.adm_dept_id AS varchar) AS ADMIT_DEPT_ID,
    adm.org_no AS ADMIT_DEPT_NO,
    adm.org_name AS ADMIT_DEPT_NAME,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.current_dept_id AS varchar) AS DISCH_DEPT_ID,
    dis.org_no AS DISCH_DEPT_NO,
    COALESCE(dis.org_name, ie.current_dept_name) AS DISCH_DEPT_NAME,
    att.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
    att.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
    att.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
    diag.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
    diag.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
    m.SURG_START_AT AS SURG_START_AT,
    m.SURG_END_AT AS SURG_END_AT,
    m.SURG_OPRT_CODE AS SURG_OPRT_CODE,
    m.SURG_OPRT_NO AS SURG_OPRT_NO,
    m.SURG_OPRT_NAME AS SURG_OPRT_NAME,
    '98175' AS SURGERY_FLAG,
    '98175' AS LTX_SURGERY_FLAG,
    CASE WHEN COALESCE(ir.birth_date, ie.birth_date) IS NOT NULL AND m.SURG_END_AT IS NOT NULL AND AGE(m.SURG_END_AT, COALESCE(ir.birth_date, ie.birth_date)) >= INTERVAL '18 years' THEN '98175' ELSE '98176' END AS ADULT_PAT_FLAG,
    COALESCE(diag.HCC_DIAG_FLAG, '98176') AS HCC_DIAG_FLAG,
    COALESCE(diag.LIV_BENIGN_DIAG_FLAG, '98176') AS LIV_BENIGN_DIAG_FLAG,
    '98176' AS TUM_SINGLE_LE_5CM_FLAG,
    '98176' AS TUM_MULTI_LE3_LE3CM_FLAG,
    CAST(NULLIF('', '') AS NUMERIC(12,2)) AS COLD_ISCH_HOURS,
    CAST(NULLIF('', '') AS NUMERIC(12,2)) AS ANHEP_MIN,
    CASE WHEN m.SURG_START_AT IS NOT NULL AND m.SURG_END_AT IS NOT NULL THEN CAST(ROUND(CAST(EXTRACT(EPOCH FROM (m.SURG_END_AT - m.SURG_START_AT)) / 3600.0 AS numeric), 2) AS numeric(12,2)) END AS SURG_HOURS,
    CAST(NULLIF('', '') AS NUMERIC(12,2)) AS INTRAOP_BLD_LOSS_ML,
    CAST(NULLIF('', '') AS TIMESTAMP) AS COMPL_ONSET_DT,
    CAST(NULLIF('', '') AS TIMESTAMP) AS REJECT_ONSET_DT,
    CAST(NULLIF('', '') AS TIMESTAMP) AS INFECT_ONSET_DT,
    '98176' AS COLD_ISCH_LE6H_FLAG,
    '98176' AS COLD_ISCH_6TO12H_FLAG,
    '98176' AS COLD_ISCH_GT12H_FLAG,
    '98176' AS ANHEP_LE60MIN_FLAG,
    '98176' AS ANHEP_60TO120MIN_FLAG,
    '98176' AS ANHEP_GT120MIN_FLAG,
    CASE WHEN m.SURG_START_AT IS NOT NULL AND m.SURG_END_AT IS NOT NULL AND m.SURG_END_AT <= m.SURG_START_AT + INTERVAL '6 hours' THEN '98175' ELSE '98176' END AS SURG_TIME_LE6H_FLAG,
    CASE WHEN m.SURG_START_AT IS NOT NULL AND m.SURG_END_AT IS NOT NULL AND m.SURG_END_AT > m.SURG_START_AT + INTERVAL '6 hours' AND m.SURG_END_AT <= m.SURG_START_AT + INTERVAL '10 hours' THEN '98175' ELSE '98176' END AS SURG_TIME_6TO10H_FLAG,
    CASE WHEN m.SURG_START_AT IS NOT NULL AND m.SURG_END_AT IS NOT NULL AND m.SURG_END_AT > m.SURG_START_AT + INTERVAL '10 hours' THEN '98175' ELSE '98176' END AS SURG_TIME_GT10H_FLAG,
    '98176' AS INTRAOP_BLD_LOSS_GE2K_FLAG,
    '98176' AS POST_EAD_FLAG,
    '98176' AS UNPLAN_REOP_FLAG,
    '98176' AS VASC_COMP_1W_FLAG,
    '98176' AS VASC_COMP_1M_FLAG,
    '98176' AS VASC_COMP_3M_FLAG,
    '98176' AS REJECT_1W_FLAG,
    '98176' AS REJECT_1M_FLAG,
    '98176' AS REJECT_6M_FLAG,
    '98176' AS REJECT_1Y_FLAG,
    '98176' AS BIL_COMP_1M_FLAG,
    '98176' AS BIL_COMP_6M_FLAG,
    '98176' AS BIL_COMP_1Y_FLAG,
    '98176' AS MDR_INFECT_1W_FLAG,
    '98176' AS MDR_INFECT_1M_FLAG,
    '98176' AS MDR_INFECT_6M_FLAG,
    '98176' AS MDR_INFECT_1Y_FLAG,
    CASE WHEN COALESCE(out_vs.value_desc, '') LIKE '%死亡%' AND ie.discharged_from_hospital_at <= m.SURG_END_AT + INTERVAL '30 days' THEN '98175' ELSE '98176' END AS DEATH_30D_FLAG,
    CAST(ie.discharge_outcome_code AS varchar) AS DISCHARGE_OUTCOME_CODE,
    out_vs.value_no AS DISCHARGE_OUTCOME_NO,
    out_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
    CASE WHEN COALESCE(out_vs.value_desc, '') LIKE '%死亡%' THEN '98175' ELSE '98176' END AS DISCH_DEATH_FLAG,
    CASE WHEN COALESCE(out_vs.value_desc, '') LIKE '%死亡%' THEN ie.discharged_from_hospital_at ELSE CAST(NULLIF('', '') AS timestamp) END AS DEATH_AT,
    '98176' AS UPLOAD_FLAG,
    CAST(NULLIF('', '') AS VARCHAR(256)) AS UPLOAD_RECV_ORG,
    CAST(NULLIF('', '') AS TIMESTAMP) AS UPLOAD_AT,
    CAST(NULLIF('', '') AS VARCHAR(64)) AS UPLOAD_RPT_ID,
    CAST(NULLIF('', '') AS NUMERIC(12,2)) AS DATA_COMPL_SCORE,
    CAST(NULLIF('', '') AS NUMERIC(12,2)) AS CASE_AUTH_SCORE,
    CASE WHEN m.MODIFIED_AT IS NOT NULL AND m.SURG_END_AT IS NOT NULL AND m.MODIFIED_AT <= m.SURG_END_AT + INTERVAL '72 hours' THEN '98175' ELSE '98176' END AS RPT_WITHIN_72H_FLAG,
    CAST(m.IS_DEL AS varchar) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID AS SYS_SOID,
    m.IS_DEL AS IS_DEL,
    m.CREATED_AT AS CREATED_AT,
    m.MODIFIED_AT AS MODIFIED_AT,
    'ODS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    NOW() AS LOCAL_CREATED_AT,
    NOW() AS LOCAL_MODIFIED_AT,
    m.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    m.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ltx_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON m.ENCOUNTER_ID_SRC = ir.encounter_id
    AND m.HOSPITAL_SOID_SRC = ir.hospital_soid
LEFT JOIN ods_win60.organization adm
    ON ie.adm_dept_id = adm.org_id
    AND ie.hospital_soid = adm.hospital_soid
LEFT JOIN ods_win60.organization dis
    ON ie.current_dept_id = dis.org_id
    AND ie.hospital_soid = dis.hospital_soid
LEFT JOIN public.value_set enc_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set out_vs
    ON CAST(ie.discharge_outcome_code AS VARCHAR) = out_vs.value_id
LEFT JOIN tmp.tmp_ltx_qctag_surg_rpt_02_diag diag
    ON m.ENCOUNTER_ID = diag.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ltx_qctag_surg_rpt_03_attending att
    ON m.ENCOUNTER_ID = att.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ltx_qctag_surg_rpt_04_followup fu
    ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_ltx_qctag_surg_rpt_99_final_key
ON tmp.tmp_ltx_qctag_surg_rpt_99_final (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DELETE FROM public.LTX_QCTAG_SURG_RPT tgt
USING tmp.tmp_ltx_qctag_surg_rpt_99_final src
WHERE tgt.ENCOUNTER_ID = src.ENCOUNTER_ID
  AND tgt.HOSP_SCOPE_SOID = src.HOSP_SCOPE_SOID
  AND tgt.SYS_SOID = src.SYS_SOID;

INSERT INTO public.LTX_QCTAG_SURG_RPT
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
    ADMIT_AT,
    ADMIT_DEPT_ID,
    ADMIT_DEPT_NO,
    ADMIT_DEPT_NAME,
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURGERY_FLAG,
    LTX_SURGERY_FLAG,
    ADULT_PAT_FLAG,
    HCC_DIAG_FLAG,
    LIV_BENIGN_DIAG_FLAG,
    TUM_SINGLE_LE_5CM_FLAG,
    TUM_MULTI_LE3_LE3CM_FLAG,
    COLD_ISCH_HOURS,
    ANHEP_MIN,
    SURG_HOURS,
    INTRAOP_BLD_LOSS_ML,
    COMPL_ONSET_DT,
    REJECT_ONSET_DT,
    INFECT_ONSET_DT,
    COLD_ISCH_LE6H_FLAG,
    COLD_ISCH_6TO12H_FLAG,
    COLD_ISCH_GT12H_FLAG,
    ANHEP_LE60MIN_FLAG,
    ANHEP_60TO120MIN_FLAG,
    ANHEP_GT120MIN_FLAG,
    SURG_TIME_LE6H_FLAG,
    SURG_TIME_6TO10H_FLAG,
    SURG_TIME_GT10H_FLAG,
    INTRAOP_BLD_LOSS_GE2K_FLAG,
    POST_EAD_FLAG,
    UNPLAN_REOP_FLAG,
    VASC_COMP_1W_FLAG,
    VASC_COMP_1M_FLAG,
    VASC_COMP_3M_FLAG,
    REJECT_1W_FLAG,
    REJECT_1M_FLAG,
    REJECT_6M_FLAG,
    REJECT_1Y_FLAG,
    BIL_COMP_1M_FLAG,
    BIL_COMP_6M_FLAG,
    BIL_COMP_1Y_FLAG,
    MDR_INFECT_1W_FLAG,
    MDR_INFECT_1M_FLAG,
    MDR_INFECT_6M_FLAG,
    MDR_INFECT_1Y_FLAG,
    DEATH_30D_FLAG,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    DISCH_DEATH_FLAG,
    DEATH_AT,
    UPLOAD_FLAG,
    UPLOAD_RECV_ORG,
    UPLOAD_AT,
    UPLOAD_RPT_ID,
    DATA_COMPL_SCORE,
    CASE_AUTH_SCORE,
    RPT_WITHIN_72H_FLAG,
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
    f.RECORD_AT,
    f.ADMIT_AT,
    f.ADMIT_DEPT_ID,
    f.ADMIT_DEPT_NO,
    f.ADMIT_DEPT_NAME,
    f.DISCHARGE_AT,
    f.DISCH_DEPT_ID,
    f.DISCH_DEPT_NO,
    f.DISCH_DEPT_NAME,
    f.ATTENDING_DOCTOR_ID,
    f.ATTENDING_DOCTOR_NO,
    f.ATTENDING_DOCTOR_NAME,
    f.PRIMARY_DIAG_NO,
    f.PRIMARY_DIAG_NAME,
    f.SURG_START_AT,
    f.SURG_END_AT,
    f.SURG_OPRT_CODE,
    f.SURG_OPRT_NO,
    f.SURG_OPRT_NAME,
    f.SURGERY_FLAG,
    f.LTX_SURGERY_FLAG,
    f.ADULT_PAT_FLAG,
    f.HCC_DIAG_FLAG,
    f.LIV_BENIGN_DIAG_FLAG,
    f.TUM_SINGLE_LE_5CM_FLAG,
    f.TUM_MULTI_LE3_LE3CM_FLAG,
    f.COLD_ISCH_HOURS,
    f.ANHEP_MIN,
    f.SURG_HOURS,
    f.INTRAOP_BLD_LOSS_ML,
    f.COMPL_ONSET_DT,
    f.REJECT_ONSET_DT,
    f.INFECT_ONSET_DT,
    f.COLD_ISCH_LE6H_FLAG,
    f.COLD_ISCH_6TO12H_FLAG,
    f.COLD_ISCH_GT12H_FLAG,
    f.ANHEP_LE60MIN_FLAG,
    f.ANHEP_60TO120MIN_FLAG,
    f.ANHEP_GT120MIN_FLAG,
    f.SURG_TIME_LE6H_FLAG,
    f.SURG_TIME_6TO10H_FLAG,
    f.SURG_TIME_GT10H_FLAG,
    f.INTRAOP_BLD_LOSS_GE2K_FLAG,
    f.POST_EAD_FLAG,
    f.UNPLAN_REOP_FLAG,
    f.VASC_COMP_1W_FLAG,
    f.VASC_COMP_1M_FLAG,
    f.VASC_COMP_3M_FLAG,
    f.REJECT_1W_FLAG,
    f.REJECT_1M_FLAG,
    f.REJECT_6M_FLAG,
    f.REJECT_1Y_FLAG,
    f.BIL_COMP_1M_FLAG,
    f.BIL_COMP_6M_FLAG,
    f.BIL_COMP_1Y_FLAG,
    f.MDR_INFECT_1W_FLAG,
    f.MDR_INFECT_1M_FLAG,
    f.MDR_INFECT_6M_FLAG,
    f.MDR_INFECT_1Y_FLAG,
    f.DEATH_30D_FLAG,
    f.DISCHARGE_OUTCOME_CODE,
    f.DISCHARGE_OUTCOME_NO,
    f.DISCHARGE_OUTCOME_NAME,
    f.DISCH_DEATH_FLAG,
    f.DEATH_AT,
    f.UPLOAD_FLAG,
    f.UPLOAD_RECV_ORG,
    f.UPLOAD_AT,
    f.UPLOAD_RPT_ID,
    f.DATA_COMPL_SCORE,
    f.CASE_AUTH_SCORE,
    f.RPT_WITHIN_72H_FLAG,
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
FROM tmp.tmp_ltx_qctag_surg_rpt_99_final f;

