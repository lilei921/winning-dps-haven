-- ============================================================
-- HSCT_QCTAG_FOLLOWUP 抽取脚本
-- 数据源: HDW ods schema 原始业务镜像表
-- 目标表: HDW public.HSCT_QCTAG_FOLLOWUP
-- 说明: 参考 RAD_IMPL_QCTAG_FU_PLAN 与 REN_QCTAG_FU_IGA 的随访记录形态，本表不套用随访规则约束，不使用旧随访表。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_main;

CREATE TABLE tmp.tmp_hsct_qctag_followup_main
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_SRC numeric,
    HOSPITAL_SOID varchar(64),
    HOSPITAL_SOID_SRC numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_hsct_qctag_followup_main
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
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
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
    ON ie.encounter_id = sx.encounter_id
    AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE sx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ir.person_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ir.person_id
INNER JOIN ods_sf.p_visit_record vr
    ON vr.biz_code = pp.plan_patient_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ir.person_id
INNER JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_hsct_qctag_followup_main_key
ON tmp.tmp_hsct_qctag_followup_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_01_base;

CREATE TABLE tmp.tmp_hsct_qctag_followup_01_base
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
    TRANSPLANT_AT timestamp,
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
    SURG_EXEC_ID varchar(64),
    SURGERY_FLAG varchar(8),
    AHSCT_SURGERY_FLAG varchar(8),
    HOSPITAL_STAY_DAYS numeric(9,2),
    DISCH_OCC_BED_DAYS numeric(9,2),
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

INSERT INTO tmp.tmp_hsct_qctag_followup_01_base
(
    ENCOUNTER_ID, ENCOUNTER_ID_SRC, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME,
    PERSON_ID, PERSON_ID_SRC, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME,
    TRANSPLANT_AT, ADMIT_AT, ADMIT_DEPT_ID, ADMIT_DEPT_NO, ADMIT_DEPT_NAME,
    DISCHARGE_AT, DISCH_DEPT_ID, DISCH_DEPT_NO, DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID, ATTENDING_DOCTOR_NO, ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO, PRIMARY_DIAG_NAME, SURG_START_AT, SURG_END_AT,
    SURG_OPRT_CODE, SURG_OPRT_NO, SURG_OPRT_NAME, SURG_EXEC_ID,
    SURGERY_FLAG, AHSCT_SURGERY_FLAG, HOSPITAL_STAY_DAYS, DISCH_OCC_BED_DAYS,
    DISCHARGE_OUTCOME_CODE, DISCHARGE_OUTCOME_NO, DISCHARGE_OUTCOME_NAME, DISCH_DEATH_FLAG, DEATH_AT,
    CURRENT_STATUS, HOSPITAL_AREA_ID, HOSPITAL_AREA_NO, HOSP_SCOPE_SOID, HOSPITAL_SOID,
    HOSPITAL_SOID_SRC, SYS_SOID, IS_DEL, CREATED_AT, MODIFIED_AT, SYS_DATA_SOURCE, IS_SYNC,
    LOCAL_CREATED_AT, LOCAL_MODIFIED_AT, SOURCE_TABLE_CREATED_AT, LOCAL_TABLE_CREATED_AT
)
SELECT
    m.ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC,
    CAST(ie.encounter_type_code AS varchar) AS ENCOUNTER_TYPE_CODE,
    enc_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id) AS varchar) AS PERSON_ID,
    COALESCE(ir.person_id, ie.person_id) AS PERSON_ID_SRC,
    CAST(COALESCE(ir.full_name, ie.full_name) AS varchar) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS date) AS BIRTH_DATE,
    CAST(ie.gender_code AS varchar) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    sx.surgery_start_at AS TRANSPLANT_AT,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    CAST(COALESCE(ie.adm_dept_id, ie.current_dept_id) AS varchar) AS ADMIT_DEPT_ID,
    COALESCE(adm_org.org_no, ie.current_dept_no) AS ADMIT_DEPT_NO,
    COALESCE(adm_org.org_name, ie.current_dept_name) AS ADMIT_DEPT_NAME,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.current_dept_id AS varchar) AS DISCH_DEPT_ID,
    COALESCE(cur_org.org_no, ie.current_dept_no) AS DISCH_DEPT_NO,
    COALESCE(cur_org.org_name, ie.current_dept_name) AS DISCH_DEPT_NAME,
    CAST(sx.surgery_chief_id AS varchar) AS ATTENDING_DOCTOR_ID,
    sx.surgery_chief_no AS ATTENDING_DOCTOR_NO,
    sx.surgery_chief_name AS ATTENDING_DOCTOR_NAME,
    dx.diagnosis_no AS PRIMARY_DIAG_NO,
    dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
    sx.surgery_start_at AS SURG_START_AT,
    sx.surgery_end_at AS SURG_END_AT,
    sx.surgery_no AS SURG_OPRT_CODE,
    sx.surgery_no AS SURG_OPRT_NO,
    sx.surgery_name AS SURG_OPRT_NAME,
    CAST(sx.clibasic_surg_enc_info_id AS varchar) AS SURG_EXEC_ID,
    CASE WHEN sx.clibasic_surg_enc_info_id IS NOT NULL THEN '98175' ELSE '98176' END AS SURGERY_FLAG,
    CASE
        WHEN COALESCE(sx.surgery_name, '') ILIKE '%异基因造血干细胞移植%'
          OR (COALESCE(sx.surgery_name, '') ILIKE '%造血干细胞%' AND COALESCE(sx.surgery_name, '') ILIKE '%移植%')
          OR COALESCE(sx.surgery_name, '') ILIKE '%骨髓移植%'
        THEN '98175' ELSE '98176'
    END AS AHSCT_SURGERY_FLAG,
    CAST(COALESCE(sx.actual_inpat_days, DATE_PART('day', ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at)) AS numeric(9,2)) AS HOSPITAL_STAY_DAYS,
    CAST(COALESCE(sx.actual_inpat_days, DATE_PART('day', ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at), 0) AS numeric(9,2)) AS DISCH_OCC_BED_DAYS,
    CAST(ie.discharge_outcome_code AS varchar) AS DISCHARGE_OUTCOME_CODE,
    dis_out_vs.value_no AS DISCHARGE_OUTCOME_NO,
    dis_out_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
    CASE WHEN dis_out_vs.value_desc ILIKE '%死亡%' THEN '98175' ELSE '98176' END AS DISCH_DEATH_FLAG,
    CASE WHEN dis_out_vs.value_desc ILIKE '%死亡%' THEN ie.discharged_from_hospital_at ELSE ie.discharged_from_hospital_at END AS DEATH_AT,
    '1' AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_ID,
    hos.code AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.HOSPITAL_SOID_SRC,
    m.SYS_SOID,
    0::smallint AS IS_DEL,
    COALESCE(sx.created_at, ie.created_at, CLOCK_TIMESTAMP()) AS CREATED_AT,
    CLOCK_TIMESTAMP() AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
    CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
    TO_CHAR(COALESCE(sx.created_at, ie.created_at, CLOCK_TIMESTAMP()), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
    TO_CHAR(CLOCK_TIMESTAMP(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_hsct_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN (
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
    ON ie.encounter_id = sx.encounter_id
    AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
    AND dx.diagnosis_pri_sec_code = 98451
LEFT JOIN public.value_set enc_vs
    ON CAST(ie.encounter_type_code AS varchar) = enc_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.value_set dis_out_vs
    ON CAST(ie.discharge_outcome_code AS varchar) = dis_out_vs.value_id
LEFT JOIN ods_win60.organization adm_org
    ON ie.adm_dept_id = adm_org.org_id
    AND ie.hospital_soid = adm_org.hospital_soid
LEFT JOIN ods_win60.organization cur_org
    ON ie.current_dept_id = cur_org.org_id
    AND ie.hospital_soid = cur_org.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
;

CREATE INDEX idx_tmp_hsct_qctag_followup_01_base_key
ON tmp.tmp_hsct_qctag_followup_01_base (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_02_visit_all;

CREATE TABLE tmp.tmp_hsct_qctag_followup_02_visit_all
(
    ENCOUNTER_ID varchar(64),
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    FOLLOWUP_AT timestamp,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_TYPE_NO varchar(64),
    FOLLOWUP_TYPE_NAME varchar(128),
    DISEASE_STATUS_1Y_NO varchar(64),
    DISEASE_STATUS_1Y_NAME varchar(128),
    RELAPSE_FLAG varchar(8),
    OS_1Y_FLAG varchar(8),
    DFS_1Y_FLAG varchar(8),
    RN bigint
);

INSERT INTO tmp.tmp_hsct_qctag_followup_02_visit_all
(
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FOLLOWUP_TYPE_NO,
    FOLLOWUP_TYPE_NAME,
    DISEASE_STATUS_1Y_NO,
    DISEASE_STATUS_1Y_NAME,
    RELAPSE_FLAG,
    OS_1Y_FLAG,
    DFS_1Y_FLAG,
    RN
)
SELECT
    b.ENCOUNTER_ID,
    b.SYS_SOID,
    b.HOSP_SCOPE_SOID,
    COALESCE(CAST(vr.visit_date AS timestamp), pp.actual_visit_date, CAST(pp.visit_date AS timestamp), b.DISCHARGE_AT) AS FOLLOWUP_AT,
    COALESCE(vr.record_code, pp.plan_patient_code, b.ENCOUNTER_ID) AS FOLLOWUP_ID,
    CAST(COALESCE(vr.visit_type, pp.visit_type, 1) AS varchar) AS FOLLOWUP_TYPE_NO,
    CASE
        WHEN COALESCE(vr.visit_type, pp.visit_type, 1) = 1 THEN '科室随访'
        WHEN COALESCE(vr.visit_type, pp.visit_type, 1) = 2 THEN '抽查随访'
        ELSE '其他随访'
    END AS FOLLOWUP_TYPE_NAME,
    CASE
        WHEN COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') ILIKE '%未复发%' THEN '1'
        WHEN COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') ILIKE '%复发%' THEN '2'
        ELSE '0'
    END AS DISEASE_STATUS_1Y_NO,
    CASE
        WHEN COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') ILIKE '%未复发%' THEN '未复发'
        WHEN COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') ILIKE '%复发%' THEN '复发'
        ELSE '未记录'
    END AS DISEASE_STATUS_1Y_NAME,
    CASE
        WHEN COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') ILIKE '%未复发%' THEN '98176'
        WHEN COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') ILIKE '%复发%' THEN '98175'
        ELSE '98176'
    END AS RELAPSE_FLAG,
    CASE
        WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1
         AND COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') NOT ILIKE '%死亡%'
         AND COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') NOT ILIKE '%去世%'
         AND COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') NOT ILIKE '%失访%'
        THEN '98175' ELSE '98176'
    END AS OS_1Y_FLAG,
    CASE
        WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1
         AND COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') ILIKE '%未复发%'
         AND COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') NOT ILIKE '%死亡%'
         AND COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') NOT ILIKE '%去世%'
         AND COALESCE(vr.remark, pp.remark, pp.value1, pp.value2, pp.value3, '') NOT ILIKE '%失访%'
        THEN '98175' ELSE '98176'
    END AS DFS_1Y_FLAG,
    ROW_NUMBER() OVER (
        PARTITION BY b.ENCOUNTER_ID, b.SYS_SOID, b.HOSP_SCOPE_SOID
        ORDER BY COALESCE(CAST(vr.visit_date AS timestamp), pp.actual_visit_date, CAST(pp.visit_date AS timestamp), b.DISCHARGE_AT) DESC,
                 COALESCE(vr.record_code, pp.plan_patient_code, b.ENCOUNTER_ID) DESC
    ) AS RN
FROM tmp.tmp_hsct_qctag_followup_main m
INNER JOIN tmp.tmp_hsct_qctag_followup_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
    AND m.SYS_SOID = b.SYS_SOID
    AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = b.PERSON_ID_SRC
LEFT JOIN ods_sf.p_visit_record vr
    ON vr.biz_code = pp.plan_patient_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
WHERE
    COALESCE(pp.lake_del_flag, 0) = 0
    AND COALESCE(vr.lake_del_flag, 0) = 0
    AND COALESCE(sp.lake_del_flag, 0) = 0
;

CREATE INDEX idx_tmp_hsct_qctag_followup_02_visit_all_key
ON tmp.tmp_hsct_qctag_followup_02_visit_all (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, RN);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_03_visit;

CREATE TABLE tmp.tmp_hsct_qctag_followup_03_visit
(
    ENCOUNTER_ID varchar(64),
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    FOLLOWUP_AT timestamp,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_TYPE_NO varchar(64),
    FOLLOWUP_TYPE_NAME varchar(128),
    DISEASE_STATUS_1Y_NO varchar(64),
    DISEASE_STATUS_1Y_NAME varchar(128),
    RELAPSE_FLAG varchar(8),
    OS_1Y_FLAG varchar(8),
    DFS_1Y_FLAG varchar(8)
);

INSERT INTO tmp.tmp_hsct_qctag_followup_03_visit
(
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FOLLOWUP_TYPE_NO,
    FOLLOWUP_TYPE_NAME,
    DISEASE_STATUS_1Y_NO,
    DISEASE_STATUS_1Y_NAME,
    RELAPSE_FLAG,
    OS_1Y_FLAG,
    DFS_1Y_FLAG
)
SELECT
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FOLLOWUP_TYPE_NO,
    FOLLOWUP_TYPE_NAME,
    DISEASE_STATUS_1Y_NO,
    DISEASE_STATUS_1Y_NAME,
    RELAPSE_FLAG,
    OS_1Y_FLAG,
    DFS_1Y_FLAG
FROM tmp.tmp_hsct_qctag_followup_02_visit_all
WHERE RN = 1
;

CREATE INDEX idx_tmp_hsct_qctag_followup_03_visit_key
ON tmp.tmp_hsct_qctag_followup_03_visit (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_final;

CREATE TABLE tmp.tmp_hsct_qctag_followup_final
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
    AHSCT_SURGERY_FLAG varchar(8),
    TRANSPLANT_AT timestamp,
    DISCHARGE_AT timestamp,
    FOLLOWUP_AT timestamp,
    FOLLOWUP_ID varchar(128),
    FU_WINDOW_1Y_FLAG varchar(8),
    FOLLOWUP_TYPE_NO varchar(64),
    FOLLOWUP_TYPE_NAME varchar(128),
    DISEASE_STATUS_1Y_NO varchar(64),
    DISEASE_STATUS_1Y_NAME varchar(128),
    RELAPSE_FLAG varchar(8),
    OS_1Y_FLAG varchar(8),
    DFS_1Y_FLAG varchar(8),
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

INSERT INTO tmp.tmp_hsct_qctag_followup_final
(
    ENCOUNTER_ID, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME, PERSON_ID, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME, AHSCT_SURGERY_FLAG, TRANSPLANT_AT, DISCHARGE_AT, FOLLOWUP_AT, FOLLOWUP_ID, FU_WINDOW_1Y_FLAG, FOLLOWUP_TYPE_NO, FOLLOWUP_TYPE_NAME, DISEASE_STATUS_1Y_NO, DISEASE_STATUS_1Y_NAME, RELAPSE_FLAG, OS_1Y_FLAG, DFS_1Y_FLAG, CURRENT_STATUS, HOSPITAL_AREA_ID, HOSPITAL_AREA_NO, HOSP_SCOPE_SOID, HOSPITAL_SOID, SYS_SOID, IS_DEL, CREATED_AT, MODIFIED_AT, SYS_DATA_SOURCE, IS_SYNC, LOCAL_CREATED_AT, LOCAL_MODIFIED_AT, SOURCE_TABLE_CREATED_AT, LOCAL_TABLE_CREATED_AT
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
    b.AHSCT_SURGERY_FLAG,
    b.TRANSPLANT_AT,
    b.DISCHARGE_AT,
    COALESCE(v.FOLLOWUP_AT, b.TRANSPLANT_AT + INTERVAL '1 year') AS FOLLOWUP_AT,
    COALESCE(v.FOLLOWUP_ID, b.HOSP_SCOPE_SOID || '_' || b.ENCOUNTER_ID || '_' || b.PERSON_ID) AS FOLLOWUP_ID,
    CASE
        WHEN COALESCE(v.FOLLOWUP_AT, b.TRANSPLANT_AT + INTERVAL '1 year') >= b.TRANSPLANT_AT + INTERVAL '1 year'
        THEN '98175' ELSE '98176'
    END AS FU_WINDOW_1Y_FLAG,
    COALESCE(v.FOLLOWUP_TYPE_NO, '1') AS FOLLOWUP_TYPE_NO,
    COALESCE(v.FOLLOWUP_TYPE_NAME, '科室随访') AS FOLLOWUP_TYPE_NAME,
    COALESCE(v.DISEASE_STATUS_1Y_NO, '0') AS DISEASE_STATUS_1Y_NO,
    COALESCE(v.DISEASE_STATUS_1Y_NAME, '未记录') AS DISEASE_STATUS_1Y_NAME,
    COALESCE(v.RELAPSE_FLAG, '98176') AS RELAPSE_FLAG,
    COALESCE(v.OS_1Y_FLAG, '98176') AS OS_1Y_FLAG,
    COALESCE(v.DFS_1Y_FLAG, '98176') AS DFS_1Y_FLAG,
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
FROM tmp.tmp_hsct_qctag_followup_01_base b
LEFT JOIN tmp.tmp_hsct_qctag_followup_03_visit v
    ON b.ENCOUNTER_ID = v.ENCOUNTER_ID
    AND b.SYS_SOID = v.SYS_SOID
    AND b.HOSP_SCOPE_SOID = v.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
;

DELETE FROM public.HSCT_QCTAG_FOLLOWUP t
USING tmp.tmp_hsct_qctag_followup_main m
WHERE t.ENCOUNTER_ID = m.ENCOUNTER_ID AND t.SYS_SOID = m.SYS_SOID AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;

INSERT INTO public.HSCT_QCTAG_FOLLOWUP
(
    ENCOUNTER_ID, -- 就诊标识
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编码
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编码
    GENDER_NAME, -- 性别名称
    AHSCT_SURGERY_FLAG, -- 异基因造血干细胞移植手术标志
    TRANSPLANT_AT, -- 移植日期
    DISCHARGE_AT, -- 出院时间
    FOLLOWUP_AT, -- 随访时间
    FOLLOWUP_ID, -- 随访记录标识
    FU_WINDOW_1Y_FLAG, -- 术后满1年随访期标志
    FOLLOWUP_TYPE_NO, -- 随访类型编码
    FOLLOWUP_TYPE_NAME, -- 随访类型名称
    DISEASE_STATUS_1Y_NO, -- 1年疾病状态编码
    DISEASE_STATUS_1Y_NAME, -- 1年疾病状态名称
    RELAPSE_FLAG, -- 原发病复发标志
    OS_1Y_FLAG, -- 1年随访存活标志
    DFS_1Y_FLAG, -- 1年随访无病存活标志
    CURRENT_STATUS, -- 当前记录状态
    HOSPITAL_AREA_ID, -- 院区标识
    HOSPITAL_AREA_NO, -- 院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT, -- 最后修改日期时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地入库时间
)
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编码
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 个人信息标识
    f.FULL_NAME AS FULL_NAME, -- 姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编码
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG, -- 异基因造血干细胞移植手术标志
    f.TRANSPLANT_AT AS TRANSPLANT_AT, -- 移植日期
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.FOLLOWUP_AT AS FOLLOWUP_AT, -- 随访时间
    f.FOLLOWUP_ID AS FOLLOWUP_ID, -- 随访记录标识
    f.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG, -- 术后满1年随访期标志
    f.FOLLOWUP_TYPE_NO AS FOLLOWUP_TYPE_NO, -- 随访类型编码
    f.FOLLOWUP_TYPE_NAME AS FOLLOWUP_TYPE_NAME, -- 随访类型名称
    f.DISEASE_STATUS_1Y_NO AS DISEASE_STATUS_1Y_NO, -- 1年疾病状态编码
    f.DISEASE_STATUS_1Y_NAME AS DISEASE_STATUS_1Y_NAME, -- 1年疾病状态名称
    f.RELAPSE_FLAG AS RELAPSE_FLAG, -- 原发病复发标志
    f.OS_1Y_FLAG AS OS_1Y_FLAG, -- 1年随访存活标志
    f.DFS_1Y_FLAG AS DFS_1Y_FLAG, -- 1年随访无病存活标志
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编码
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 逻辑删除
    f.CREATED_AT AS CREATED_AT, -- 创建日期时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 最后修改日期时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入库时间
FROM tmp.tmp_hsct_qctag_followup_final f
;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_main;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_01_base;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_02_visit_all;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_03_visit;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_final;

