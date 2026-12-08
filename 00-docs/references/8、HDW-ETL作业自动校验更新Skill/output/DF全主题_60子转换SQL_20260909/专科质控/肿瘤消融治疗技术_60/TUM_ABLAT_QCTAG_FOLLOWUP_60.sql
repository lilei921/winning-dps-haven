-- TUM_ABLAT_QCTAG_FOLLOWUP HDW ODS extraction
-- source schema ods target schema public
DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_main;

CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_main
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_tum_ablat_qctag_followup_main
(
    source_encounter_id,
    source_hospital_soid,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    (
        ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(surg.surgery_name, '') LIKE '%消融%'
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    (
        pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(surg.surgery_name, '') LIKE '%消融%'
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
INNER JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    (
        vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(surg.surgery_name, '') LIKE '%消融%'
UNION
SELECT DISTINCT
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
INNER JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    (
        sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(surg.surgery_name, '') LIKE '%消融%'
;

CREATE INDEX idx_tmp_tum_ablat_qctag_followup_main_key ON tmp.tmp_tum_ablat_qctag_followup_main(ENCOUNTER_ID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_02_trt;

CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_02_trt
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    PROCEDURE_ID varchar(64),
    PROCEDURE_AT timestamp
);

INSERT INTO tmp.tmp_tum_ablat_qctag_followup_02_trt
(
    source_encounter_id,
    source_hospital_soid,
    PROCEDURE_ID,
    PROCEDURE_AT
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(CAST(surg.clibasic_surg_enc_info_id AS VARCHAR)) AS PROCEDURE_ID,
    MIN(surg.surgery_start_at) AS PROCEDURE_AT
FROM tmp.tmp_tum_ablat_qctag_followup_main m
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
) surg
    ON m.source_encounter_id = surg.encounter_id
    AND m.source_hospital_soid = surg.hospital_soid
WHERE
    COALESCE(surg.lake_del_flag, surg.is_del, 0) = 0
    AND COALESCE(surg.surgery_name, '') LIKE '%消融%'
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_tum_ablat_qctag_followup_02_trt_key ON tmp.tmp_tum_ablat_qctag_followup_02_trt(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_01_base;

CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_01_base
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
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

INSERT INTO tmp.tmp_tum_ablat_qctag_followup_01_base
(
    source_encounter_id,
    source_hospital_soid,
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
    m.ENCOUNTER_ID,
    trt.PROCEDURE_ID,
    trt.PROCEDURE_AT,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    ie.full_name AS FULL_NAME,
    ie.birth_date AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(trt.PROCEDURE_AT, ie.first_admitted_to_ward_at, ie.created_at) AS RECORD_AT,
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
    COALESCE(ie.is_del, 0) AS IS_DEL,
    ie.created_at AS CREATED_AT,
    TO_CHAR(ie.created_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_tum_ablat_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_tum_ablat_qctag_followup_02_trt trt
    ON m.source_encounter_id = trt.source_encounter_id
    AND m.source_hospital_soid = trt.source_hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
;

CREATE INDEX idx_tmp_tum_ablat_qctag_followup_01_base_key ON tmp.tmp_tum_ablat_qctag_followup_01_base(ENCOUNTER_ID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_03_followup;

CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_03_followup
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_AT timestamp,
    FU_PLAN_ID varchar(128),
    FU_PLAN_AT timestamp,
    FU_STATUS_NO varchar(64),
    FU_STATUS_NAME varchar(128),
    followup_text varchar(4000),
    is_del smallint,
    created_at timestamp
);

INSERT INTO tmp.tmp_tum_ablat_qctag_followup_03_followup
(
    source_encounter_id,
    source_hospital_soid,
    FOLLOWUP_ID,
    FOLLOWUP_AT,
    FU_PLAN_ID,
    FU_PLAN_AT,
    FU_STATUS_NO,
    FU_STATUS_NAME,
    followup_text,
    is_del,
    created_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) AS FOLLOWUP_AT,
    pp.plan_patient_code AS FU_PLAN_ID,
    pp.visit_date::TIMESTAMP AS FU_PLAN_AT,
    CAST(COALESCE(vr.exec_status, pp.exec_status, pp.visit_status, sp.plan_status) AS VARCHAR) AS FU_STATUS_NO,
    CAST(COALESCE(vr.exec_status, pp.exec_status, pp.visit_status, sp.plan_status) AS VARCHAR) AS FU_STATUS_NAME,
    COALESCE(vr.remark, '') || ' ' || COALESCE(vr.value1, '') || ' ' || COALESCE(vr.value2, '') || ' ' || COALESCE(vr.value3, '') || ' ' || COALESCE(pp.plan_name, '') || ' ' || COALESCE(pp.handle_suggestion, '') || ' ' || COALESCE(pp.close_reason, '') || ' ' || COALESCE(pp.remark, '') || ' ' || COALESCE(sp.plan_name, '') || ' ' || COALESCE(sp.remark, '') AS followup_text,
    COALESCE(vr.is_delete, pp.is_delete, sp.is_delete, 0) AS is_del,
    COALESCE(vr.create_time, pp.create_time, sp.create_time) AS created_at
FROM tmp.tmp_tum_ablat_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
;

CREATE INDEX idx_tmp_tum_ablat_qctag_followup_03_followup_key ON tmp.tmp_tum_ablat_qctag_followup_03_followup(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_04_rollup;

CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_04_rollup
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_AT timestamp,
    FOLLOWUP_WIN_NO varchar(16),
    FOLLOWUP_WIN_NAME varchar(32),
    FOLLOWUP_STATUS_NO varchar(64),
    FOLLOWUP_STATUS_NAME varchar(128),
    ENH_IMG_RES_CODE varchar(64),
    ENH_IMG_RES_NO varchar(64),
    ENH_IMG_RES_NAME varchar(128),
    ABLT_FUP_REC_FLAG varchar(8),
    ABLT_LOC_CTRL_FLAG varchar(8),
    FUP_30D_WIN_FLAG varchar(8),
    DEATH_30D_FLAG varchar(8),
    FUP_6M_WIN_FLAG varchar(8),
    SURV_6M_FLAG varchar(8),
    FUP_1Y_WIN_FLAG varchar(8),
    SURV_1Y_FLAG varchar(8),
    FUP_2Y_WIN_FLAG varchar(8),
    SURV_2Y_FLAG varchar(8),
    FUP_3Y_WIN_FLAG varchar(8),
    SURV_3Y_FLAG varchar(8),
    FUP_5Y_WIN_FLAG varchar(8),
    SURV_5Y_FLAG varchar(8),
    EFFECT_FOLLOW_FLAG varchar(8),
    LOST_FOLLOW_FLAG varchar(8),
    DEATH_AT timestamp,
    UPLOAD_FLAG varchar(8),
    UPLOAD_RECV_ORG varchar(128),
    UPLOAD_AT timestamp,
    UPLOAD_RPT_ID varchar(64)
);

INSERT INTO tmp.tmp_tum_ablat_qctag_followup_04_rollup
(
    source_encounter_id,
    source_hospital_soid,
    FOLLOWUP_ID,
    FOLLOWUP_AT,
    FOLLOWUP_WIN_NO,
    FOLLOWUP_WIN_NAME,
    FOLLOWUP_STATUS_NO,
    FOLLOWUP_STATUS_NAME,
    ENH_IMG_RES_CODE,
    ENH_IMG_RES_NO,
    ENH_IMG_RES_NAME,
    ABLT_FUP_REC_FLAG,
    ABLT_LOC_CTRL_FLAG,
    FUP_30D_WIN_FLAG,
    DEATH_30D_FLAG,
    FUP_6M_WIN_FLAG,
    SURV_6M_FLAG,
    FUP_1Y_WIN_FLAG,
    SURV_1Y_FLAG,
    FUP_2Y_WIN_FLAG,
    SURV_2Y_FLAG,
    FUP_3Y_WIN_FLAG,
    SURV_3Y_FLAG,
    FUP_5Y_WIN_FLAG,
    SURV_5Y_FLAG,
    EFFECT_FOLLOW_FLAG,
    LOST_FOLLOW_FLAG,
    DEATH_AT,
    UPLOAD_FLAG,
    UPLOAD_RECV_ORG,
    UPLOAD_AT,
    UPLOAD_RPT_ID
)
SELECT
    base.source_encounter_id,
    base.source_hospital_soid,
    MIN(fu.FOLLOWUP_ID) AS FOLLOWUP_ID,
    MIN(fu.FOLLOWUP_AT) AS FOLLOWUP_AT,
    MIN(CASE
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '30 days' THEN '30D'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '180 days' THEN '6M'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '1 year' THEN '1Y'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '2 years' THEN '2Y'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '3 years' THEN '3Y'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '5 years' THEN '5Y'
    END) AS FOLLOWUP_WIN_NO,
    MIN(CASE
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '30 days' THEN '30天'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '180 days' THEN '6个月'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '1 year' THEN '1年'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '2 years' THEN '2年'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '3 years' THEN '3年'
        WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '5 years' THEN '5年'
    END) AS FOLLOWUP_WIN_NAME,
    MIN(fu.FU_STATUS_NO) AS FOLLOWUP_STATUS_NO,
    MIN(fu.FU_STATUS_NAME) AS FOLLOWUP_STATUS_NAME,
    CASE WHEN MAX(CASE WHEN fu.followup_text ~ '(完全消融|局部控制|无强化)' THEN 1 ELSE 0 END) = 1 THEN 'COMPLETE_ABLATION' ELSE NULL::VARCHAR(64) END AS ENH_IMG_RES_CODE,
    CASE WHEN MAX(CASE WHEN fu.followup_text ~ '(完全消融|局部控制|无强化)' THEN 1 ELSE 0 END) = 1 THEN 'COMPLETE_ABLATION' ELSE NULL::VARCHAR(64) END AS ENH_IMG_RES_NO,
    CASE WHEN MAX(CASE WHEN fu.followup_text ~ '(完全消融|局部控制|无强化)' THEN 1 ELSE 0 END) = 1 THEN '完全消融' ELSE NULL::VARCHAR(128) END AS ENH_IMG_RES_NAME,
    CASE WHEN COUNT(fu.FOLLOWUP_ID) > 0 THEN '98175' ELSE '98176' END AS ABLT_FUP_REC_FLAG,
    CASE WHEN MAX(CASE WHEN fu.followup_text ~ '(完全消融|局部控制|无强化)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABLT_LOC_CTRL_FLAG,
    CASE WHEN MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '30 days' THEN '98175' ELSE '98176' END AS FUP_30D_WIN_FLAG,
    CASE WHEN MAX(CASE WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '30 days' AND fu.followup_text ~ '(死亡|自动出院|失访)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DEATH_30D_FLAG,
    CASE WHEN MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '180 days' THEN '98175' ELSE '98176' END AS FUP_6M_WIN_FLAG,
    CASE WHEN MAX(CASE WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '180 days' AND fu.followup_text ~ '(死亡|失访)' THEN 1 ELSE 0 END) = 0 AND MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '180 days' THEN '98175' ELSE '98176' END AS SURV_6M_FLAG,
    CASE WHEN MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '1 year' THEN '98175' ELSE '98176' END AS FUP_1Y_WIN_FLAG,
    CASE WHEN MAX(CASE WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '1 year' AND fu.followup_text ~ '(死亡|失访)' THEN 1 ELSE 0 END) = 0 AND MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '1 year' THEN '98175' ELSE '98176' END AS SURV_1Y_FLAG,
    CASE WHEN MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '2 years' THEN '98175' ELSE '98176' END AS FUP_2Y_WIN_FLAG,
    CASE WHEN MAX(CASE WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '2 years' AND fu.followup_text ~ '(死亡|失访)' THEN 1 ELSE 0 END) = 0 AND MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '2 years' THEN '98175' ELSE '98176' END AS SURV_2Y_FLAG,
    CASE WHEN MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '3 years' THEN '98175' ELSE '98176' END AS FUP_3Y_WIN_FLAG,
    CASE WHEN MAX(CASE WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '3 years' AND fu.followup_text ~ '(死亡|失访)' THEN 1 ELSE 0 END) = 0 AND MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '3 years' THEN '98175' ELSE '98176' END AS SURV_3Y_FLAG,
    CASE WHEN MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '5 years' THEN '98175' ELSE '98176' END AS FUP_5Y_WIN_FLAG,
    CASE WHEN MAX(CASE WHEN fu.FOLLOWUP_AT <= trt.PROCEDURE_AT + INTERVAL '5 years' AND fu.followup_text ~ '(死亡|失访)' THEN 1 ELSE 0 END) = 0 AND MIN(fu.FOLLOWUP_AT) <= trt.PROCEDURE_AT + INTERVAL '5 years' THEN '98175' ELSE '98176' END AS SURV_5Y_FLAG,
    CASE WHEN COUNT(fu.FOLLOWUP_ID) > 0 AND MAX(CASE WHEN fu.followup_text ~ '(失访)' THEN 1 ELSE 0 END) = 0 THEN '98175' ELSE '98176' END AS EFFECT_FOLLOW_FLAG,
    CASE WHEN MAX(CASE WHEN fu.followup_text ~ '(失访)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS LOST_FOLLOW_FLAG,
    MIN(CASE WHEN fu.followup_text ~ '(死亡|自动出院)' THEN fu.FOLLOWUP_AT END) AS DEATH_AT,
    CASE WHEN MAX(CASE WHEN fu.followup_text ~ '(上传|上报)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS UPLOAD_FLAG,
    MIN(CASE WHEN fu.followup_text ~ '(上传|上报)' THEN fu.followup_text END) AS UPLOAD_RECV_ORG,
    MIN(CASE WHEN fu.followup_text ~ '(上传|上报)' THEN fu.FOLLOWUP_AT END) AS UPLOAD_AT,
    MIN(CASE WHEN fu.followup_text ~ '(上传|上报)' THEN fu.FOLLOWUP_ID END) AS UPLOAD_RPT_ID
FROM tmp.tmp_tum_ablat_qctag_followup_01_base base
INNER JOIN tmp.tmp_tum_ablat_qctag_followup_02_trt trt
    ON base.source_encounter_id = trt.source_encounter_id
    AND base.source_hospital_soid = trt.source_hospital_soid
LEFT JOIN tmp.tmp_tum_ablat_qctag_followup_03_followup fu
    ON base.source_encounter_id = fu.source_encounter_id
    AND base.source_hospital_soid = fu.source_hospital_soid
GROUP BY
    base.source_encounter_id,
    base.source_hospital_soid,
    trt.PROCEDURE_AT
;

CREATE INDEX idx_tmp_tum_ablat_qctag_followup_04_rollup_key ON tmp.tmp_tum_ablat_qctag_followup_04_rollup(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_tum_ablat_qctag_followup_99_final;

CREATE TABLE tmp.tmp_tum_ablat_qctag_followup_99_final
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
    PROCEDURE_ID varchar(64),
    PROCEDURE_AT timestamp,
    FOLLOWUP_AT timestamp,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_SOURCE varchar(64),
    FOLLOWUP_WIN_NO varchar(16),
    FOLLOWUP_WIN_NAME varchar(32),
    FOLLOWUP_STATUS_NO varchar(64),
    FOLLOWUP_STATUS_NAME varchar(128),
    ENH_IMG_RES_CODE varchar(64),
    ENH_IMG_RES_NO varchar(64),
    ENH_IMG_RES_NAME varchar(128),
    ABLT_FUP_REC_FLAG varchar(8),
    ABLT_LOC_CTRL_FLAG varchar(8),
    FUP_30D_WIN_FLAG varchar(8),
    DEATH_30D_FLAG varchar(8),
    FUP_6M_WIN_FLAG varchar(8),
    SURV_6M_FLAG varchar(8),
    FUP_1Y_WIN_FLAG varchar(8),
    SURV_1Y_FLAG varchar(8),
    FUP_2Y_WIN_FLAG varchar(8),
    SURV_2Y_FLAG varchar(8),
    FUP_3Y_WIN_FLAG varchar(8),
    SURV_3Y_FLAG varchar(8),
    FUP_5Y_WIN_FLAG varchar(8),
    SURV_5Y_FLAG varchar(8),
    EFFECT_FOLLOW_FLAG varchar(8),
    LOST_FOLLOW_FLAG varchar(8),
    DEATH_AT timestamp,
    UPLOAD_FLAG varchar(8),
    UPLOAD_RECV_ORG varchar(128),
    UPLOAD_AT timestamp,
    UPLOAD_RPT_ID varchar(64),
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

INSERT INTO tmp.tmp_tum_ablat_qctag_followup_99_final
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
    PROCEDURE_ID, -- 治疗/手术记录ID
    PROCEDURE_AT, -- 治疗/手术时间
    FOLLOWUP_AT, -- 随访时间
    FOLLOWUP_ID, -- 随访ID
    FOLLOWUP_SOURCE, -- 随访来源
    FOLLOWUP_WIN_NO, -- 随访窗口编号
    FOLLOWUP_WIN_NAME, -- 随访窗口名称
    FOLLOWUP_STATUS_NO, -- 随访状态编号
    FOLLOWUP_STATUS_NAME, -- 随访状态名称
    ENH_IMG_RES_CODE, -- 增强影像结果代码
    ENH_IMG_RES_NO, -- 增强影像结果编号
    ENH_IMG_RES_NAME, -- 增强影像结果名称
    ABLT_FUP_REC_FLAG, -- 消融随访记录标志
    ABLT_LOC_CTRL_FLAG, -- 消融后局部有效控制标志
    FUP_30D_WIN_FLAG, -- 30天随访窗口标志
    DEATH_30D_FLAG, -- 30天内死亡标志
    FUP_6M_WIN_FLAG, -- 6个月随访窗口标志
    SURV_6M_FLAG, -- 6个月生存标志
    FUP_1Y_WIN_FLAG, -- 1年随访窗口标志
    SURV_1Y_FLAG, -- 1年生存标志
    FUP_2Y_WIN_FLAG, -- 2年随访窗口标志
    SURV_2Y_FLAG, -- 2年生存标志
    FUP_3Y_WIN_FLAG, -- 3年随访窗口标志
    SURV_3Y_FLAG, -- 3年生存标志
    FUP_5Y_WIN_FLAG, -- 5年随访窗口标志
    SURV_5Y_FLAG, -- 5年生存标志
    EFFECT_FOLLOW_FLAG, -- 有效随访标志
    LOST_FOLLOW_FLAG, -- 失访标志
    DEATH_AT, -- 死亡时间
    UPLOAD_FLAG, -- 上传标志
    UPLOAD_RECV_ORG, -- 上传接收机构
    UPLOAD_AT, -- 上传时间
    UPLOAD_RPT_ID, -- 上传报告ID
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
    base.PROCEDURE_ID, -- 治疗/手术记录ID
    base.PROCEDURE_AT, -- 治疗/手术时间
    roll.FOLLOWUP_AT, -- 随访时间
    roll.FOLLOWUP_ID, -- 随访ID
    '随访管理系统' AS FOLLOWUP_SOURCE, -- 随访来源
    roll.FOLLOWUP_WIN_NO, -- 随访窗口编号
    roll.FOLLOWUP_WIN_NAME, -- 随访窗口名称
    roll.FOLLOWUP_STATUS_NO, -- 随访状态编号
    roll.FOLLOWUP_STATUS_NAME, -- 随访状态名称
    roll.ENH_IMG_RES_CODE, -- 增强影像结果代码
    roll.ENH_IMG_RES_NO, -- 增强影像结果编号
    roll.ENH_IMG_RES_NAME, -- 增强影像结果名称
    COALESCE(roll.ABLT_FUP_REC_FLAG, '98176') AS ABLT_FUP_REC_FLAG, -- 消融随访记录标志
    COALESCE(roll.ABLT_LOC_CTRL_FLAG, '98176') AS ABLT_LOC_CTRL_FLAG, -- 消融后局部有效控制标志
    COALESCE(roll.FUP_30D_WIN_FLAG, '98176') AS FUP_30D_WIN_FLAG, -- 30天随访窗口标志
    COALESCE(roll.DEATH_30D_FLAG, '98176') AS DEATH_30D_FLAG, -- 30天内死亡标志
    COALESCE(roll.FUP_6M_WIN_FLAG, '98176') AS FUP_6M_WIN_FLAG, -- 6个月随访窗口标志
    COALESCE(roll.SURV_6M_FLAG, '98176') AS SURV_6M_FLAG, -- 6个月生存标志
    COALESCE(roll.FUP_1Y_WIN_FLAG, '98176') AS FUP_1Y_WIN_FLAG, -- 1年随访窗口标志
    COALESCE(roll.SURV_1Y_FLAG, '98176') AS SURV_1Y_FLAG, -- 1年生存标志
    COALESCE(roll.FUP_2Y_WIN_FLAG, '98176') AS FUP_2Y_WIN_FLAG, -- 2年随访窗口标志
    COALESCE(roll.SURV_2Y_FLAG, '98176') AS SURV_2Y_FLAG, -- 2年生存标志
    COALESCE(roll.FUP_3Y_WIN_FLAG, '98176') AS FUP_3Y_WIN_FLAG, -- 3年随访窗口标志
    COALESCE(roll.SURV_3Y_FLAG, '98176') AS SURV_3Y_FLAG, -- 3年生存标志
    COALESCE(roll.FUP_5Y_WIN_FLAG, '98176') AS FUP_5Y_WIN_FLAG, -- 5年随访窗口标志
    COALESCE(roll.SURV_5Y_FLAG, '98176') AS SURV_5Y_FLAG, -- 5年生存标志
    COALESCE(roll.EFFECT_FOLLOW_FLAG, '98176') AS EFFECT_FOLLOW_FLAG, -- 有效随访标志
    COALESCE(roll.LOST_FOLLOW_FLAG, '98176') AS LOST_FOLLOW_FLAG, -- 失访标志
    roll.DEATH_AT, -- 死亡时间
    COALESCE(roll.UPLOAD_FLAG, '98176') AS UPLOAD_FLAG, -- 上传标志
    roll.UPLOAD_RECV_ORG, -- 上传接收机构
    roll.UPLOAD_AT, -- 上传时间
    roll.UPLOAD_RPT_ID, -- 上传报告ID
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
FROM tmp.tmp_tum_ablat_qctag_followup_01_base base
LEFT JOIN tmp.tmp_tum_ablat_qctag_followup_04_rollup roll
    ON base.source_encounter_id = roll.source_encounter_id
    AND base.source_hospital_soid = roll.source_hospital_soid
;

DELETE FROM public.TUM_ABLAT_QCTAG_FOLLOWUP t
USING tmp.tmp_tum_ablat_qctag_followup_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.TUM_ABLAT_QCTAG_FOLLOWUP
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
    PROCEDURE_ID, -- 治疗/手术记录ID
    PROCEDURE_AT, -- 治疗/手术时间
    FOLLOWUP_AT, -- 随访时间
    FOLLOWUP_ID, -- 随访ID
    FOLLOWUP_SOURCE, -- 随访来源
    FOLLOWUP_WIN_NO, -- 随访窗口编号
    FOLLOWUP_WIN_NAME, -- 随访窗口名称
    FOLLOWUP_STATUS_NO, -- 随访状态编号
    FOLLOWUP_STATUS_NAME, -- 随访状态名称
    ENH_IMG_RES_CODE, -- 增强影像结果代码
    ENH_IMG_RES_NO, -- 增强影像结果编号
    ENH_IMG_RES_NAME, -- 增强影像结果名称
    ABLT_FUP_REC_FLAG, -- 消融随访记录标志
    ABLT_LOC_CTRL_FLAG, -- 消融后局部有效控制标志
    FUP_30D_WIN_FLAG, -- 30天随访窗口标志
    DEATH_30D_FLAG, -- 30天内死亡标志
    FUP_6M_WIN_FLAG, -- 6个月随访窗口标志
    SURV_6M_FLAG, -- 6个月生存标志
    FUP_1Y_WIN_FLAG, -- 1年随访窗口标志
    SURV_1Y_FLAG, -- 1年生存标志
    FUP_2Y_WIN_FLAG, -- 2年随访窗口标志
    SURV_2Y_FLAG, -- 2年生存标志
    FUP_3Y_WIN_FLAG, -- 3年随访窗口标志
    SURV_3Y_FLAG, -- 3年生存标志
    FUP_5Y_WIN_FLAG, -- 5年随访窗口标志
    SURV_5Y_FLAG, -- 5年生存标志
    EFFECT_FOLLOW_FLAG, -- 有效随访标志
    LOST_FOLLOW_FLAG, -- 失访标志
    DEATH_AT, -- 死亡时间
    UPLOAD_FLAG, -- 上传标志
    UPLOAD_RECV_ORG, -- 上传接收机构
    UPLOAD_AT, -- 上传时间
    UPLOAD_RPT_ID, -- 上传报告ID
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
    f.PROCEDURE_ID, -- 治疗/手术记录ID
    f.PROCEDURE_AT, -- 治疗/手术时间
    f.FOLLOWUP_AT, -- 随访时间
    f.FOLLOWUP_ID, -- 随访ID
    f.FOLLOWUP_SOURCE, -- 随访来源
    f.FOLLOWUP_WIN_NO, -- 随访窗口编号
    f.FOLLOWUP_WIN_NAME, -- 随访窗口名称
    f.FOLLOWUP_STATUS_NO, -- 随访状态编号
    f.FOLLOWUP_STATUS_NAME, -- 随访状态名称
    f.ENH_IMG_RES_CODE, -- 增强影像结果代码
    f.ENH_IMG_RES_NO, -- 增强影像结果编号
    f.ENH_IMG_RES_NAME, -- 增强影像结果名称
    f.ABLT_FUP_REC_FLAG, -- 消融随访记录标志
    f.ABLT_LOC_CTRL_FLAG, -- 消融后局部有效控制标志
    f.FUP_30D_WIN_FLAG, -- 30天随访窗口标志
    f.DEATH_30D_FLAG, -- 30天内死亡标志
    f.FUP_6M_WIN_FLAG, -- 6个月随访窗口标志
    f.SURV_6M_FLAG, -- 6个月生存标志
    f.FUP_1Y_WIN_FLAG, -- 1年随访窗口标志
    f.SURV_1Y_FLAG, -- 1年生存标志
    f.FUP_2Y_WIN_FLAG, -- 2年随访窗口标志
    f.SURV_2Y_FLAG, -- 2年生存标志
    f.FUP_3Y_WIN_FLAG, -- 3年随访窗口标志
    f.SURV_3Y_FLAG, -- 3年生存标志
    f.FUP_5Y_WIN_FLAG, -- 5年随访窗口标志
    f.SURV_5Y_FLAG, -- 5年生存标志
    f.EFFECT_FOLLOW_FLAG, -- 有效随访标志
    f.LOST_FOLLOW_FLAG, -- 失访标志
    f.DEATH_AT, -- 死亡时间
    f.UPLOAD_FLAG, -- 上传标志
    f.UPLOAD_RECV_ORG, -- 上传接收机构
    f.UPLOAD_AT, -- 上传时间
    f.UPLOAD_RPT_ID, -- 上传报告ID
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
FROM tmp.tmp_tum_ablat_qctag_followup_99_final f
;

