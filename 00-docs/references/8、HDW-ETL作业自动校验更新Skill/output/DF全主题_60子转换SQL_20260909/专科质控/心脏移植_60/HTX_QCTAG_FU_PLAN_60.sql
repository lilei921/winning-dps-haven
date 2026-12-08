-- ============================================================
-- HTX_QCTAG_FU_PLAN 抽取脚本
-- 数据源: HDW ods schema 原始业务镜像表
-- 目标表: HDW public.HTX_QCTAG_FU_PLAN
-- 说明: 参考 RAD_IMPL_QCTAG_FU_PLAN 的计划窗口和有效随访命中逻辑。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_main;

CREATE TABLE tmp.tmp_htx_qctag_fu_plan_main
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_SRC numeric,
    HOSPITAL_SOID varchar(64),
    HOSPITAL_SOID_SRC numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_changed_encounter;

CREATE TABLE tmp.tmp_htx_qctag_fu_plan_changed_encounter AS
SELECT ie.encounter_id, ie.hospital_soid
    FROM ods_win60.inpatient_encounter ie
    WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT sx.encounter_id, sx.hospital_soid
    FROM (
    SELECT
        CASE WHEN op.regoptid ~ '^\d+(\.\d+)?$' THEN op.regoptid::numeric ELSE NULL END AS clibasic_surg_enc_info_id,
        CAST(COALESCE(op.designedoptcode, op.regoptid) AS varchar) AS surgery_no,
        CAST(COALESCE(op.designedoptname, op.optbody, op.regoptid) AS varchar) AS surgery_name,
        CASE
            WHEN op.visitid ~ '^\d+(\.\d+)?$' THEN op.visitid::numeric
            WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' THEN op.inhospitalno::numeric
            ELSE NULL
        END AS encounter_id,
        CAST(op.inhospitalno AS varchar) AS mahp_no,
        CASE
            WHEN NULLIF(op.starttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.starttime, '')::timestamp
            WHEN NULLIF(op.starttime, '') ~ '^\d{14}$' THEN to_timestamp(op.starttime, 'YYYYMMDDHH24MISS')
            WHEN NULLIF(op.starttime, '') ~ '^\d{8}$' THEN to_timestamp(op.starttime, 'YYYYMMDD')
            WHEN op.opertime IS NOT NULL THEN op.opertime
            WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' THEN NULLIF(op.operadate, '')::timestamp
            ELSE NULL
        END AS surgery_start_at,
        CASE
            WHEN NULLIF(op.endtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.endtime, '')::timestamp
            WHEN NULLIF(op.endtime, '') ~ '^\d{14}$' THEN to_timestamp(op.endtime, 'YYYYMMDDHH24MISS')
            WHEN NULLIF(op.endtime, '') ~ '^\d{8}$' THEN to_timestamp(op.endtime, 'YYYYMMDD')
            ELSE NULL
        END AS surgery_end_at,
        CASE WHEN op.operatorid ~ '^\d+(\.\d+)?$' THEN op.operatorid::numeric ELSE NULL END AS surgery_chief_id,
        CAST(op.operatorid AS varchar) AS surgery_chief_no,
        CAST(op.operatorname AS varchar) AS surgery_chief_name,
        NULL::numeric AS first_assistant_doctor_id,
        NULL::varchar AS first_assistant_doctor_no,
        NULL::varchar AS first_assistant_doctor_name,
        CASE WHEN op.optlevel ~ '^\d+(\.\d+)?$' THEN op.optlevel::numeric ELSE NULL END AS surgery_level_code,
        CAST(op.optlevel AS varchar) AS surgery_level_name,
        CAST(COALESCE(op.designedoptname, op.optbody, op.regoptid) AS varchar) AS surgery_ext_name,
        0::numeric AS unplan_surgery_iatro_flag,
        0::numeric AS unplan_surgery_noniatro_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1::numeric ELSE 0::numeric END AS complication_flag,
        0::numeric AS death_flag,
        0::numeric AS low_risk_death_flag,
        CAST(op.name AS varchar) AS patient_name,
        CASE WHEN op.deptid ~ '^\d+(\.\d+)?$' THEN op.deptid::numeric ELSE NULL END AS current_dept_id,
        CAST(op.deptid AS varchar) AS current_dept_no,
        CAST(op.deptname AS varchar) AS current_dept_name,
        CASE WHEN NULLIF(op.admittime, '') ~ '^\d{4}-\d{2}-\d{2}' THEN NULLIF(op.admittime, '')::timestamp ELSE NULL END AS admmitted_at,
        CASE WHEN NULLIF(op.leavehospitaltime, '') ~ '^\d{4}-\d{2}-\d{2}' THEN NULLIF(op.leavehospitaltime, '')::timestamp ELSE NULL END AS discharged_at,
        NULL::varchar AS return_situation,
        NULL::numeric AS actual_inpat_days,
        NULL::numeric AS total_cost,
        NULL::numeric AS diagnosis_id,
        CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
        CAST(op.diagnosisname AS varchar) AS diagnosis_name,
        NULL::varchar AS diagnosis_type_no,
        NULL::varchar AS diagnosis_type_name,
        1::numeric AS event_flag,
        0::numeric AS complain_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1::numeric ELSE 0::numeric END AS surg_infect_flag,
        NULL::numeric AS surg_blood_volume,
        NULL::numeric AS encounter_type_code,
        0::numeric AS unplanned_reoperation_flag,
        NULL::numeric AS hospital_area_id,
        CASE WHEN op.beid ~ '^\d+(\.\d+)?$' THEN op.beid::numeric ELSE NULL END AS hospital_soid,
        COALESCE(op.lake_del_flag, 0)::smallint AS is_del,
        CASE
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            WHEN NULLIF(op.createtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime, '')::timestamp
            ELSE op.lake_modified_at
        END AS created_at,
        NULL::numeric AS created_by,
        op.lake_modified_at AS modified_at,
        NULL::numeric AS modified_by,
        op.lake_modified_at AS lake_modified_at,
        COALESCE(op.lake_del_flag, 0) AS lake_del_flag,
        1::numeric AS surgery_flag,
        CASE WHEN op.optlevel = '3' THEN 1::numeric ELSE 0::numeric END AS oper_l3_flag,
        CASE WHEN op.optlevel = '4' THEN 1::numeric ELSE 0::numeric END AS oper_l4_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1::numeric ELSE 0::numeric END AS oper_cmpl_flag,
        0::numeric AS oper_l3_compl_flag,
        0::numeric AS oper_l4_compl_flag,
        0::numeric AS periop_death_flag,
        0::numeric AS trans_flag,
        0::numeric AS intraop_trans_flag,
        0::numeric AS autotrans_flag,
        0::numeric AS unplan_op_flag,
        0::numeric AS unplan_reop_flag,
        0::numeric AS unplan_reop31d_flag,
        0::numeric AS unplan_reop48h_flag
    FROM ods_wn_sm.th_busi_operation_info op
) sx
    WHERE sx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT ir.encounter_id, ir.hospital_soid
    FROM ods_win60.inpatient_record ir
    WHERE ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT dx.encounter_id, dx.hospital_soid
    FROM ods_win60.inp_patient_enc_diagnosis dx
    WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT co.encounter_id, co.hospital_soid
    FROM ods_win60.inp_cli_order co
    WHERE co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT ie.encounter_id, ie.hospital_soid
    FROM ods_sf.p_visit_plan_patient pp
    INNER JOIN ods_win60.inpatient_encounter ie
        ON pp.business_id = ie.encounter_id
    WHERE pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT ie.encounter_id, ie.hospital_soid
    FROM ods_sf.p_visit_plan_patient pp
    INNER JOIN ods_win60.inpatient_encounter ie
        ON pp.origin_code = CAST(ie.encounter_id AS varchar)
    WHERE pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT ie.encounter_id, ie.hospital_soid
    FROM ods_sf.p_visit_plan_patient pp
    INNER JOIN ods_win60.inpatient_record ir
        ON pp.biz_patid = ir.person_id
    INNER JOIN ods_win60.inpatient_encounter ie
        ON ir.encounter_id = ie.encounter_id
       AND ir.hospital_soid = ie.hospital_soid
    WHERE pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT ie.encounter_id, ie.hospital_soid
    FROM ods_sf.p_specialized_plan sp
    INNER JOIN ods_sf.p_visit_plan_patient pp
        ON pp.plan_code = sp.plan_code
    INNER JOIN ods_win60.inpatient_encounter ie
        ON pp.business_id = ie.encounter_id
    WHERE sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION
    SELECT ie.encounter_id, ie.hospital_soid
    FROM ods_sf.p_visit_record vr
    INNER JOIN ods_sf.p_visit_plan_patient pp
        ON vr.biz_code = pp.plan_patient_code
    INNER JOIN ods_win60.inpatient_encounter ie
        ON pp.business_id = ie.encounter_id
    WHERE vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_htx_qctag_fu_plan_changed_encounter_key
ON tmp.tmp_htx_qctag_fu_plan_changed_encounter (encounter_id, hospital_soid);

INSERT INTO tmp.tmp_htx_qctag_fu_plan_main
(
    ENCOUNTER_ID,
    ENCOUNTER_ID_SRC,
    HOSPITAL_SOID,
    HOSPITAL_SOID_SRC,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM tmp.tmp_htx_qctag_fu_plan_changed_encounter ce
INNER JOIN ods_win60.inpatient_encounter ie
    ON ce.encounter_id = ie.encounter_id
   AND ce.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
;

CREATE INDEX idx_tmp_htx_qctag_fu_plan_main_key
ON tmp.tmp_htx_qctag_fu_plan_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_01_base;

CREATE TABLE tmp.tmp_htx_qctag_fu_plan_01_base
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_SRC numeric,
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    PERSON_ID_SRC numeric,
    FULL_NAME varchar(128),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    RECORD_AT timestamp,
    ADMIT_AT timestamp,
    ADMIT_DEPT_ID varchar(64),
    ADMIT_DEPT_NO varchar(32),
    ADMIT_DEPT_NAME varchar(64),
    DISCHARGE_AT timestamp,
    DISCH_DEPT_ID varchar(64),
    DISCH_DEPT_NO varchar(32),
    DISCH_DEPT_NAME varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURGERY_FLAG varchar(8),
    HTX_SURGERY_FLAG varchar(8),
    DISCHARGE_OUTCOME_CODE varchar(64),
    DISCHARGE_OUTCOME_NO varchar(64),
    DISCHARGE_OUTCOME_NAME varchar(128),
    DISCH_DEATH_FLAG varchar(8),
    DEATH_AT timestamp,
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSPITAL_SOID_SRC numeric,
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

INSERT INTO tmp.tmp_htx_qctag_fu_plan_01_base
(
    ENCOUNTER_ID, ENCOUNTER_ID_SRC, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME,
    PERSON_ID, PERSON_ID_SRC, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME,
    RECORD_AT, ADMIT_AT, ADMIT_DEPT_ID, ADMIT_DEPT_NO, ADMIT_DEPT_NAME,
    DISCHARGE_AT, DISCH_DEPT_ID, DISCH_DEPT_NO, DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID, ATTENDING_DOCTOR_NO, ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO, PRIMARY_DIAG_NAME, SURG_START_AT, SURG_END_AT,
    SURG_OPRT_CODE, SURG_OPRT_NO, SURG_OPRT_NAME, SURGERY_FLAG, HTX_SURGERY_FLAG,
    DISCHARGE_OUTCOME_CODE, DISCHARGE_OUTCOME_NO, DISCHARGE_OUTCOME_NAME,
    DISCH_DEATH_FLAG, DEATH_AT, CURRENT_STATUS, HOSPITAL_AREA_ID, HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID, HOSPITAL_SOID, HOSPITAL_SOID_SRC, SYS_SOID, IS_DEL, CREATED_AT, MODIFIED_AT,
    SYS_DATA_SOURCE, IS_SYNC, LOCAL_CREATED_AT, LOCAL_MODIFIED_AT, SOURCE_TABLE_CREATED_AT,
    LOCAL_TABLE_CREATED_AT
)
SELECT
    m.ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC,
    '145235' AS ENCOUNTER_TYPE_CODE,
    '4' AS ENCOUNTER_TYPE_NO,
    '住院' AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id) AS varchar) AS PERSON_ID,
    COALESCE(ir.person_id, ie.person_id) AS PERSON_ID_SRC,
    CAST(COALESCE(ir.full_name, ie.full_name) AS varchar) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS date) AS BIRTH_DATE,
    CAST(COALESCE(ir.gender_code, ie.gender_code) AS varchar) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(sx.created_at, ie.created_at) AS RECORD_AT,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    CAST(ie.adm_dept_id AS varchar) AS ADMIT_DEPT_ID,
    adm.org_no AS ADMIT_DEPT_NO,
    adm.org_name AS ADMIT_DEPT_NAME,
    COALESCE(ie.discharged_from_hospital_at, ie.discharged_at, ie.discharged_from_ward_at) AS DISCHARGE_AT,
    CAST(ie.current_dept_id AS varchar) AS DISCH_DEPT_ID,
    dis.org_no AS DISCH_DEPT_NO,
    COALESCE(dis.org_name, ie.current_dept_name) AS DISCH_DEPT_NAME,
    CAST(doc.attending_doctor_id AS varchar) AS ATTENDING_DOCTOR_ID,
    doc.attending_doctor_no AS ATTENDING_DOCTOR_NO,
    doc.attending_doctor_name AS ATTENDING_DOCTOR_NAME,
    dx.diagnosis_no AS PRIMARY_DIAG_NO,
    dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
    sx.surgery_start_at AS SURG_START_AT,
    sx.surgery_end_at AS SURG_END_AT,
    CAST(sx.clibasic_surg_enc_info_id AS varchar) AS SURG_OPRT_CODE,
    sx.surgery_no AS SURG_OPRT_NO,
    sx.surgery_name AS SURG_OPRT_NAME,
    '98175' AS SURGERY_FLAG,
    '98175' AS HTX_SURGERY_FLAG,
    CAST(ie.discharge_outcome_code AS varchar) AS DISCHARGE_OUTCOME_CODE,
    out_vs.value_no AS DISCHARGE_OUTCOME_NO,
    out_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
    CASE
        WHEN COALESCE(sx.death_flag, 0) IN (1, 98175)
             OR COALESCE(out_vs.value_desc, '') LIKE '%死亡%'
        THEN '98175' ELSE '98176'
    END AS DISCH_DEATH_FLAG,
    CASE
        WHEN COALESCE(sx.death_flag, 0) IN (1, 98175)
             OR COALESCE(out_vs.value_desc, '') LIKE '%死亡%'
        THEN COALESCE(ie.discharged_from_hospital_at, ie.discharged_at, sx.surgery_end_at)
    END AS DEATH_AT,
    '1' AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.HOSPITAL_SOID_SRC,
    m.SYS_SOID,
    0 AS IS_DEL,
    clock_timestamp() AS CREATED_AT,
    clock_timestamp() AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(COALESCE(sx.created_at, ie.created_at) AS varchar) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS varchar) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_htx_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
    AND (ir.lake_del_flag = 0 OR ir.lake_del_flag IS NULL)
INNER JOIN (
    SELECT
        clibasic_surg_enc_info_id,
        encounter_id,
        hospital_soid,
        surgery_start_at,
        surgery_end_at,
        surgery_no,
        surgery_name,
        death_flag,
        created_at
    FROM (
        SELECT
            sx.clibasic_surg_enc_info_id,
            sx.encounter_id,
            sx.hospital_soid,
            sx.surgery_start_at,
            sx.surgery_end_at,
            sx.surgery_no,
            sx.surgery_name,
            sx.death_flag,
            sx.created_at,
            ROW_NUMBER() OVER (
                PARTITION BY sx.encounter_id, sx.hospital_soid
                ORDER BY sx.surgery_start_at NULLS LAST, sx.clibasic_surg_enc_info_id NULLS LAST
            ) AS rn
        FROM (
    SELECT
        CASE WHEN op.regoptid ~ '^\d+(\.\d+)?$' THEN op.regoptid::numeric ELSE NULL END AS clibasic_surg_enc_info_id,
        CAST(COALESCE(op.designedoptcode, op.regoptid) AS varchar) AS surgery_no,
        CAST(COALESCE(op.designedoptname, op.optbody, op.regoptid) AS varchar) AS surgery_name,
        CASE
            WHEN op.visitid ~ '^\d+(\.\d+)?$' THEN op.visitid::numeric
            WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' THEN op.inhospitalno::numeric
            ELSE NULL
        END AS encounter_id,
        CAST(op.inhospitalno AS varchar) AS mahp_no,
        CASE
            WHEN NULLIF(op.starttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.starttime, '')::timestamp
            WHEN NULLIF(op.starttime, '') ~ '^\d{14}$' THEN to_timestamp(op.starttime, 'YYYYMMDDHH24MISS')
            WHEN NULLIF(op.starttime, '') ~ '^\d{8}$' THEN to_timestamp(op.starttime, 'YYYYMMDD')
            WHEN op.opertime IS NOT NULL THEN op.opertime
            WHEN NULLIF(op.operadate, '') ~ '^\d{4}-\d{2}-\d{2}' THEN NULLIF(op.operadate, '')::timestamp
            ELSE NULL
        END AS surgery_start_at,
        CASE
            WHEN NULLIF(op.endtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.endtime, '')::timestamp
            WHEN NULLIF(op.endtime, '') ~ '^\d{14}$' THEN to_timestamp(op.endtime, 'YYYYMMDDHH24MISS')
            WHEN NULLIF(op.endtime, '') ~ '^\d{8}$' THEN to_timestamp(op.endtime, 'YYYYMMDD')
            ELSE NULL
        END AS surgery_end_at,
        CASE WHEN op.operatorid ~ '^\d+(\.\d+)?$' THEN op.operatorid::numeric ELSE NULL END AS surgery_chief_id,
        CAST(op.operatorid AS varchar) AS surgery_chief_no,
        CAST(op.operatorname AS varchar) AS surgery_chief_name,
        NULL::numeric AS first_assistant_doctor_id,
        NULL::varchar AS first_assistant_doctor_no,
        NULL::varchar AS first_assistant_doctor_name,
        CASE WHEN op.optlevel ~ '^\d+(\.\d+)?$' THEN op.optlevel::numeric ELSE NULL END AS surgery_level_code,
        CAST(op.optlevel AS varchar) AS surgery_level_name,
        CAST(COALESCE(op.designedoptname, op.optbody, op.regoptid) AS varchar) AS surgery_ext_name,
        0::numeric AS unplan_surgery_iatro_flag,
        0::numeric AS unplan_surgery_noniatro_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1::numeric ELSE 0::numeric END AS complication_flag,
        0::numeric AS death_flag,
        0::numeric AS low_risk_death_flag,
        CAST(op.name AS varchar) AS patient_name,
        CASE WHEN op.deptid ~ '^\d+(\.\d+)?$' THEN op.deptid::numeric ELSE NULL END AS current_dept_id,
        CAST(op.deptid AS varchar) AS current_dept_no,
        CAST(op.deptname AS varchar) AS current_dept_name,
        CASE WHEN NULLIF(op.admittime, '') ~ '^\d{4}-\d{2}-\d{2}' THEN NULLIF(op.admittime, '')::timestamp ELSE NULL END AS admmitted_at,
        CASE WHEN NULLIF(op.leavehospitaltime, '') ~ '^\d{4}-\d{2}-\d{2}' THEN NULLIF(op.leavehospitaltime, '')::timestamp ELSE NULL END AS discharged_at,
        NULL::varchar AS return_situation,
        NULL::numeric AS actual_inpat_days,
        NULL::numeric AS total_cost,
        NULL::numeric AS diagnosis_id,
        CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
        CAST(op.diagnosisname AS varchar) AS diagnosis_name,
        NULL::varchar AS diagnosis_type_no,
        NULL::varchar AS diagnosis_type_name,
        1::numeric AS event_flag,
        0::numeric AS complain_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1::numeric ELSE 0::numeric END AS surg_infect_flag,
        NULL::numeric AS surg_blood_volume,
        NULL::numeric AS encounter_type_code,
        0::numeric AS unplanned_reoperation_flag,
        NULL::numeric AS hospital_area_id,
        CASE WHEN op.beid ~ '^\d+(\.\d+)?$' THEN op.beid::numeric ELSE NULL END AS hospital_soid,
        COALESCE(op.lake_del_flag, 0)::smallint AS is_del,
        CASE
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            WHEN NULLIF(op.createtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime, '')::timestamp
            ELSE op.lake_modified_at
        END AS created_at,
        NULL::numeric AS created_by,
        op.lake_modified_at AS modified_at,
        NULL::numeric AS modified_by,
        op.lake_modified_at AS lake_modified_at,
        COALESCE(op.lake_del_flag, 0) AS lake_del_flag,
        1::numeric AS surgery_flag,
        CASE WHEN op.optlevel = '3' THEN 1::numeric ELSE 0::numeric END AS oper_l3_flag,
        CASE WHEN op.optlevel = '4' THEN 1::numeric ELSE 0::numeric END AS oper_l4_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1::numeric ELSE 0::numeric END AS oper_cmpl_flag,
        0::numeric AS oper_l3_compl_flag,
        0::numeric AS oper_l4_compl_flag,
        0::numeric AS periop_death_flag,
        0::numeric AS trans_flag,
        0::numeric AS intraop_trans_flag,
        0::numeric AS autotrans_flag,
        0::numeric AS unplan_op_flag,
        0::numeric AS unplan_reop_flag,
        0::numeric AS unplan_reop31d_flag,
        0::numeric AS unplan_reop48h_flag
    FROM ods_wn_sm.th_busi_operation_info op
) sx
        WHERE COALESCE(sx.lake_del_flag, 0) = 0
          AND (
              sx.surgery_no LIKE '37.51%'
              OR sx.surgery_name LIKE '%心脏移植%'
          )
    ) x
    WHERE rn = 1
) sx
    ON ie.encounter_id = sx.encounter_id
    AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN (
    SELECT
        patient_encounter_diagnosis_id,
        encounter_id,
        hospital_soid,
        diagnosis_no,
        diagnosis_desc
    FROM (
        SELECT
            dx.patient_encounter_diagnosis_id,
            dx.encounter_id,
            dx.hospital_soid,
            dx.diagnosis_no,
            dx.diagnosis_desc,
            ROW_NUMBER() OVER (
                PARTITION BY dx.encounter_id, dx.hospital_soid
                ORDER BY dx.input_at NULLS LAST, dx.seq_no NULLS LAST, dx.patient_encounter_diagnosis_id NULLS LAST
            ) AS rn
        FROM ods_win60.inp_patient_enc_diagnosis dx
        WHERE COALESCE(dx.lake_del_flag, 0) = 0
          AND dx.diagnosis_pri_sec_code = 98451
    ) x
    WHERE rn = 1
) dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN (
    SELECT
        encounter_id,
        hospital_soid,
        attending_doctor_id,
        attending_doctor_no,
        attending_doctor_name
    FROM (
        SELECT
            co.encounter_id,
            co.hospital_soid,
            co.attending_doctor_id,
            co.prescribing_doctor_no AS attending_doctor_no,
            co.prescribing_doctor_name AS attending_doctor_name,
            ROW_NUMBER() OVER (
                PARTITION BY co.encounter_id, co.hospital_soid
                ORDER BY co.prescribed_at NULLS LAST, co.cli_order_id NULLS LAST
            ) AS rn
        FROM ods_win60.inp_cli_order co
        WHERE COALESCE(co.lake_del_flag, 0) = 0
          AND co.attending_doctor_id IS NOT NULL
    ) x
    WHERE rn = 1
) doc
    ON ie.encounter_id = doc.encounter_id
    AND ie.hospital_soid = doc.hospital_soid
LEFT JOIN ods_win60.organization adm
    ON ie.adm_dept_id = adm.org_id
    AND ie.hospital_soid = adm.hospital_soid
LEFT JOIN ods_win60.organization dis
    ON ie.current_dept_id = dis.org_id
    AND ie.hospital_soid = dis.hospital_soid
LEFT JOIN public.value_set gender_vs
    ON CAST(COALESCE(ir.gender_code, ie.gender_code) AS varchar) = gender_vs.value_id
LEFT JOIN public.value_set out_vs
    ON CAST(ie.discharge_outcome_code AS varchar) = out_vs.value_id
;

CREATE INDEX idx_tmp_htx_qctag_fu_plan_01_base_key
ON tmp.tmp_htx_qctag_fu_plan_01_base (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_02_plan;

CREATE TABLE tmp.tmp_htx_qctag_fu_plan_02_plan
(
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID_SRC numeric,
    FU_PLAN_AT timestamp,
    FU_PLAN_ID varchar(128),
    FU_PLAN_STATUS_NO varchar(64),
    FU_PLAN_STATUS_NAME varchar(128),
    DEATH_FLAG varchar(8),
    DEATH_AT timestamp,
    FU_WIN_30D_FLAG varchar(8),
    FU_ENC_30D_ID varchar(64),
    FOLLOWUP_30D_AT timestamp,
    FU_WIN_1Y_FLAG varchar(8),
    FU_ENC_1Y_ID varchar(64),
    FOLLOWUP_1Y_AT timestamp,
    FU_WIN_3Y_FLAG varchar(8),
    FU_ENC_3Y_ID varchar(64),
    FOLLOWUP_3Y_AT timestamp,
    FU_WIN_5Y_FLAG varchar(8),
    FU_ENC_5Y_ID varchar(64),
    FOLLOWUP_5Y_AT timestamp,
    FU_WIN_10Y_FLAG varchar(8),
    FU_ENC_10Y_ID varchar(64),
    FOLLOWUP_10Y_AT timestamp
);

INSERT INTO tmp.tmp_htx_qctag_fu_plan_02_plan
(
    ENCOUNTER_ID, HOSPITAL_SOID_SRC, FU_PLAN_AT, FU_PLAN_ID, FU_PLAN_STATUS_NO,
    FU_PLAN_STATUS_NAME, DEATH_FLAG, DEATH_AT, FU_WIN_30D_FLAG, FU_ENC_30D_ID,
    FOLLOWUP_30D_AT, FU_WIN_1Y_FLAG, FU_ENC_1Y_ID, FOLLOWUP_1Y_AT,
    FU_WIN_3Y_FLAG, FU_ENC_3Y_ID, FOLLOWUP_3Y_AT, FU_WIN_5Y_FLAG,
    FU_ENC_5Y_ID, FOLLOWUP_5Y_AT, FU_WIN_10Y_FLAG, FU_ENC_10Y_ID,
    FOLLOWUP_10Y_AT
)
SELECT
    b.ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC,
    COALESCE(MIN(COALESCE(pp.visit_date::timestamp, pp.visit_base_date::timestamp, pp.next_date::timestamp)), b.SURG_END_AT + INTERVAL '30 days') AS FU_PLAN_AT,
    COALESCE((ARRAY_AGG(CAST(pp.id AS varchar) ORDER BY COALESCE(pp.visit_date::timestamp, pp.visit_base_date::timestamp, pp.next_date::timestamp) NULLS LAST, pp.id NULLS LAST))[1], CONCAT(b.ENCOUNTER_ID, '_HTX_PLAN')) AS FU_PLAN_ID,
    CAST((ARRAY_AGG(COALESCE(pp.exec_status, sp.plan_status) ORDER BY COALESCE(pp.visit_date::timestamp, pp.visit_base_date::timestamp, pp.next_date::timestamp) NULLS LAST, pp.id NULLS LAST))[1] AS varchar) AS FU_PLAN_STATUS_NO,
    CASE CAST((ARRAY_AGG(COALESCE(pp.exec_status, sp.plan_status) ORDER BY COALESCE(pp.visit_date::timestamp, pp.visit_base_date::timestamp, pp.next_date::timestamp) NULLS LAST, pp.id NULLS LAST))[1] AS varchar)
        WHEN '1' THEN '已执行'
        WHEN '2' THEN '已关闭'
        WHEN '3' THEN '已忽略'
        WHEN '0' THEN '未执行'
        ELSE NULL
    END AS FU_PLAN_STATUS_NAME,
    b.DISCH_DEATH_FLAG AS DEATH_FLAG,
    b.DEATH_AT,
    CASE WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '30 days' AS date) THEN '98175' ELSE '98176' END AS FU_WIN_30D_FLAG,
    (ARRAY_AGG(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '60 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END ORDER BY COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) NULLS LAST))[1] AS FU_ENC_30D_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '60 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_30D_AT,
    CASE WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '1 year' AS date) THEN '98175' ELSE '98176' END AS FU_WIN_1Y_FLAG,
    (ARRAY_AGG(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '330 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '395 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END ORDER BY COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) NULLS LAST))[1] AS FU_ENC_1Y_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '330 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '395 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_1Y_AT,
    CASE WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '3 years' AS date) THEN '98175' ELSE '98176' END AS FU_WIN_3Y_FLAG,
    (ARRAY_AGG(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END ORDER BY COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) NULLS LAST))[1] AS FU_ENC_3Y_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '3 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '3 years' + INTERVAL '35 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_3Y_AT,
    CASE WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '5 years' AS date) THEN '98175' ELSE '98176' END AS FU_WIN_5Y_FLAG,
    (ARRAY_AGG(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END ORDER BY COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) NULLS LAST))[1] AS FU_ENC_5Y_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '5 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '5 years' + INTERVAL '35 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_5Y_AT,
    CASE WHEN CURRENT_DATE >= CAST(b.SURG_END_AT + INTERVAL '10 years' AS date) THEN '98175' ELSE '98176' END AS FU_WIN_10Y_FLAG,
    (ARRAY_AGG(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '10 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '10 years' + INTERVAL '35 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END ORDER BY COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) NULLS LAST))[1] AS FU_ENC_10Y_ID,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) >= b.SURG_END_AT + INTERVAL '10 years' - INTERVAL '35 days' AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) <= b.SURG_END_AT + INTERVAL '10 years' + INTERVAL '35 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.handle_time) END) AS FOLLOWUP_10Y_AT
FROM tmp.tmp_htx_qctag_fu_plan_01_base b
LEFT JOIN ods_win60.inpatient_record ir
    ON b.ENCOUNTER_ID_SRC = ir.encounter_id
    AND b.HOSPITAL_SOID_SRC = ir.hospital_soid
    AND (ir.lake_del_flag = 0 OR ir.lake_del_flag IS NULL)
LEFT JOIN ods_sf.p_visit_plan_patient pp
    ON (
        pp.business_id = b.ENCOUNTER_ID_SRC
        OR pp.origin_code = b.ENCOUNTER_ID
        OR pp.biz_patid = ir.person_id
    )
    AND (pp.is_delete = 0 OR pp.is_delete IS NULL)
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
    AND (sp.is_delete = 0 OR sp.is_delete IS NULL)
LEFT JOIN ods_sf.p_visit_record vr
    ON vr.biz_type = 1
    AND (
        vr.biz_code = pp.plan_patient_code
        OR vr.biz_patid = pp.biz_patid
    )
    AND (vr.is_delete = 0 OR vr.is_delete IS NULL)
GROUP BY b.ENCOUNTER_ID, b.HOSPITAL_SOID_SRC, b.SURG_END_AT, b.DISCH_DEATH_FLAG, b.DEATH_AT
;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_99_final;

CREATE TABLE tmp.tmp_htx_qctag_fu_plan_99_final
(
    ENCOUNTER_ID varchar(64), ENCOUNTER_TYPE_CODE varchar(64), ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128), PERSON_ID varchar(64), FULL_NAME varchar(128), BIRTH_DATE date,
    GENDER_CODE varchar(64), GENDER_NO varchar(64), GENDER_NAME varchar(128), SURG_END_AT timestamp,
    FU_PLAN_AT timestamp, FU_PLAN_ID varchar(128), FU_PLAN_STATUS_NO varchar(64),
    FU_PLAN_STATUS_NAME varchar(128), HTX_SURGERY_FLAG varchar(8), DEATH_FLAG varchar(8),
    DEATH_AT timestamp, FU_WIN_30D_FLAG varchar(8), FU_ENC_30D_ID varchar(64),
    FOLLOWUP_30D_AT timestamp, FU_WIN_1Y_FLAG varchar(8), FU_ENC_1Y_ID varchar(64),
    FOLLOWUP_1Y_AT timestamp, FU_WIN_3Y_FLAG varchar(8), FU_ENC_3Y_ID varchar(64),
    FOLLOWUP_3Y_AT timestamp, FU_WIN_5Y_FLAG varchar(8), FU_ENC_5Y_ID varchar(64),
    FOLLOWUP_5Y_AT timestamp, FU_WIN_10Y_FLAG varchar(8), FU_ENC_10Y_ID varchar(64),
    FOLLOWUP_10Y_AT timestamp, CURRENT_STATUS varchar(64), HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64), HOSP_SCOPE_SOID varchar(64), HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64), IS_DEL smallint, CREATED_AT timestamp, MODIFIED_AT timestamp,
    SYS_DATA_SOURCE varchar(32), IS_SYNC varchar(8), LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp, SOURCE_TABLE_CREATED_AT varchar(64), LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_htx_qctag_fu_plan_99_final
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
    SURG_END_AT,
    FU_PLAN_AT,
    FU_PLAN_ID,
    FU_PLAN_STATUS_NO,
    FU_PLAN_STATUS_NAME,
    HTX_SURGERY_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    FU_WIN_30D_FLAG,
    FU_ENC_30D_ID,
    FOLLOWUP_30D_AT,
    FU_WIN_1Y_FLAG,
    FU_ENC_1Y_ID,
    FOLLOWUP_1Y_AT,
    FU_WIN_3Y_FLAG,
    FU_ENC_3Y_ID,
    FOLLOWUP_3Y_AT,
    FU_WIN_5Y_FLAG,
    FU_ENC_5Y_ID,
    FOLLOWUP_5Y_AT,
    FU_WIN_10Y_FLAG,
    FU_ENC_10Y_ID,
    FOLLOWUP_10Y_AT,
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
    b.SURG_END_AT,
    p.FU_PLAN_AT,
    p.FU_PLAN_ID,
    p.FU_PLAN_STATUS_NO,
    p.FU_PLAN_STATUS_NAME,
    b.HTX_SURGERY_FLAG,
    p.DEATH_FLAG,
    p.DEATH_AT,
    p.FU_WIN_30D_FLAG,
    p.FU_ENC_30D_ID,
    p.FOLLOWUP_30D_AT,
    p.FU_WIN_1Y_FLAG,
    p.FU_ENC_1Y_ID,
    p.FOLLOWUP_1Y_AT,
    p.FU_WIN_3Y_FLAG,
    p.FU_ENC_3Y_ID,
    p.FOLLOWUP_3Y_AT,
    p.FU_WIN_5Y_FLAG,
    p.FU_ENC_5Y_ID,
    p.FOLLOWUP_5Y_AT,
    p.FU_WIN_10Y_FLAG,
    p.FU_ENC_10Y_ID,
    p.FOLLOWUP_10Y_AT,
    b.CURRENT_STATUS,
    b.HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID,
    b.SYS_SOID,
    b.IS_DEL,
    b.CREATED_AT,
    b.MODIFIED_AT,
    b.SYS_DATA_SOURCE,
    b.IS_SYNC,
    b.LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_htx_qctag_fu_plan_01_base b
LEFT JOIN tmp.tmp_htx_qctag_fu_plan_02_plan p
    ON b.ENCOUNTER_ID = p.ENCOUNTER_ID
    AND b.HOSPITAL_SOID_SRC = p.HOSPITAL_SOID_SRC
;

DELETE FROM public.HTX_QCTAG_FU_PLAN tgt
USING tmp.tmp_htx_qctag_fu_plan_main src
WHERE tgt.ENCOUNTER_ID = src.ENCOUNTER_ID
  AND tgt.SYS_SOID = src.SYS_SOID
  AND tgt.HOSP_SCOPE_SOID = src.HOSP_SCOPE_SOID;

INSERT INTO public.HTX_QCTAG_FU_PLAN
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
    SURG_END_AT,
    FU_PLAN_AT,
    FU_PLAN_ID,
    FU_PLAN_STATUS_NO,
    FU_PLAN_STATUS_NAME,
    HTX_SURGERY_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    FU_WIN_30D_FLAG,
    FU_ENC_30D_ID,
    FOLLOWUP_30D_AT,
    FU_WIN_1Y_FLAG,
    FU_ENC_1Y_ID,
    FOLLOWUP_1Y_AT,
    FU_WIN_3Y_FLAG,
    FU_ENC_3Y_ID,
    FOLLOWUP_3Y_AT,
    FU_WIN_5Y_FLAG,
    FU_ENC_5Y_ID,
    FOLLOWUP_5Y_AT,
    FU_WIN_10Y_FLAG,
    FU_ENC_10Y_ID,
    FOLLOWUP_10Y_AT,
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
    f.SURG_END_AT,
    f.FU_PLAN_AT,
    f.FU_PLAN_ID,
    f.FU_PLAN_STATUS_NO,
    f.FU_PLAN_STATUS_NAME,
    f.HTX_SURGERY_FLAG,
    f.DEATH_FLAG,
    f.DEATH_AT,
    f.FU_WIN_30D_FLAG,
    f.FU_ENC_30D_ID,
    f.FOLLOWUP_30D_AT,
    f.FU_WIN_1Y_FLAG,
    f.FU_ENC_1Y_ID,
    f.FOLLOWUP_1Y_AT,
    f.FU_WIN_3Y_FLAG,
    f.FU_ENC_3Y_ID,
    f.FOLLOWUP_3Y_AT,
    f.FU_WIN_5Y_FLAG,
    f.FU_ENC_5Y_ID,
    f.FOLLOWUP_5Y_AT,
    f.FU_WIN_10Y_FLAG,
    f.FU_ENC_10Y_ID,
    f.FOLLOWUP_10Y_AT,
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
FROM tmp.tmp_htx_qctag_fu_plan_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_99_final;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_02_plan;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_01_base;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_fu_plan_main;

