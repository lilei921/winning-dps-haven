-- ============================================================
-- ECMO_QCTAG_FOLLOWUP 体外膜肺氧合（ECMO）技术 HDW 抽取脚本
-- 目标表: public.ECMO_QCTAG_FOLLOWUP
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- ECMO_QCTAG_FOLLOWUP HDW ODS extraction
-- source schema ods target schema public
-- Follow-up data uses p_visit_plan_patient, p_visit_record and p_specialized_plan.
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_followup_main;

CREATE TABLE tmp.tmp_ecmo_qctag_followup_main
(
    ENCOUNTER_ID varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_ecmo_qctag_followup_main
(
    ENCOUNTER_ID,
    source_encounter_id,
    source_hospital_soid,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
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
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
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
    surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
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
    pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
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
    vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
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
    sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
;

CREATE INDEX idx_tmp_ecmo_qctag_followup_main_key ON tmp.tmp_ecmo_qctag_followup_main(ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

CREATE INDEX idx_tmp_ecmo_qctag_followup_main_enc ON tmp.tmp_ecmo_qctag_followup_main(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_followup_01_base;

CREATE TABLE tmp.tmp_ecmo_qctag_followup_01_base
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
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
    ECMO_DEPT_ID varchar(64),
    ECMO_DEPT_NO varchar(32),
    ECMO_DEPT_NAME varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128),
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

INSERT INTO tmp.tmp_ecmo_qctag_followup_01_base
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
    ECMO_DEPT_ID,
    ECMO_DEPT_NO,
    ECMO_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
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
    m.ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    ie.full_name AS FULL_NAME,
    CAST(ie.birth_date AS date) AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(surg.surgery_start_at, ie.first_admitted_to_ward_at, ie.created_at) AS RECORD_AT,
    CAST(COALESCE(surg.current_dept_id, ie.current_dept_id) AS VARCHAR) AS ECMO_DEPT_ID,
    COALESCE(surg.current_dept_no, ie.current_dept_no) AS ECMO_DEPT_NO,
    COALESCE(surg.current_dept_name, ie.current_dept_name) AS ECMO_DEPT_NAME,
    CAST(surg.surgery_chief_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
    surg.surgery_chief_no AS ATTENDING_DOCTOR_NO,
    surg.surgery_chief_name AS ATTENDING_DOCTOR_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    COALESCE(ie.is_del, surg.is_del, 0) AS IS_DEL,
    COALESCE(surg.created_at, ie.created_at) AS CREATED_AT,
    TO_CHAR(COALESCE(surg.created_at, ie.created_at), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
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
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
    (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
;

CREATE INDEX idx_tmp_ecmo_qctag_followup_01_base_key ON tmp.tmp_ecmo_qctag_followup_01_base(ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_followup_02_run;

CREATE TABLE tmp.tmp_ecmo_qctag_followup_02_run
(
    ENCOUNTER_ID varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    ECMO_RUN_ID varchar(64),
    ECMO_START_AT timestamp
);

INSERT INTO tmp.tmp_ecmo_qctag_followup_02_run
(
    ENCOUNTER_ID,
    source_encounter_id,
    source_hospital_soid,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    ECMO_RUN_ID,
    ECMO_START_AT
)
SELECT
    m.ENCOUNTER_ID,
    m.source_encounter_id,
    m.source_hospital_soid,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    MIN(CAST(surg.clibasic_surg_enc_info_id AS VARCHAR)) AS ECMO_RUN_ID,
    MIN(surg.surgery_start_at) AS ECMO_START_AT
FROM tmp.tmp_ecmo_qctag_followup_main m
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
    (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
GROUP BY
    m.ENCOUNTER_ID,
    m.source_encounter_id,
    m.source_hospital_soid,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID
;

CREATE INDEX idx_tmp_ecmo_qctag_followup_02_run_key ON tmp.tmp_ecmo_qctag_followup_02_run(ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_followup_05_ae;

CREATE TABLE tmp.tmp_ecmo_qctag_followup_05_ae
(
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    PUMP_STOP_AT timestamp,
    CANN_ACC_AT timestamp,
    COMPL_AT timestamp,
    CIR_AIR_ENT_FLAG varchar(8),
    PUMP_STOP_FAIL_FLAG varchar(8),
    CANN_ACC_FLAG varchar(8),
    OXYG_FAIL_FLAG varchar(8),
    PUMP_HD_FAIL_FLAG varchar(8),
    CIR_DISLOD_FLAG varchar(8)
);

INSERT INTO tmp.tmp_ecmo_qctag_followup_05_ae
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    PUMP_STOP_AT,
    CANN_ACC_AT,
    COMPL_AT,
    CIR_AIR_ENT_FLAG,
    PUMP_STOP_FAIL_FLAG,
    CANN_ACC_FLAG,
    OXYG_FAIL_FLAG,
    PUMP_HD_FAIL_FLAG,
    CIR_DISLOD_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    MIN(CASE WHEN ae.sjzt LIKE '%停泵%' OR ae.sjcbqk LIKE '%停泵%' OR ae.kssbyy LIKE '%停泵%' THEN ae.lake_modified_at END) AS PUMP_STOP_AT,
    MIN(CASE WHEN ae.sjzt LIKE '%置管%' OR ae.sjcbqk LIKE '%置管%' OR ae.kssbyy LIKE '%置管%' THEN ae.lake_modified_at END) AS CANN_ACC_AT,
    MIN(CASE WHEN ae.sjzt LIKE '%并发%' OR ae.sjcbqk LIKE '%并发%' OR ae.kssbyy LIKE '%并发%' THEN ae.lake_modified_at END) AS COMPL_AT,
    CASE WHEN MAX(CASE WHEN ae.sjzt LIKE '%循环管路%' OR ae.sjcbqk LIKE '%循环管路%' OR ae.kssbyy LIKE '%循环管路%' OR ae.sjzt LIKE '%管路进气%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CIR_AIR_ENT_FLAG,
    CASE WHEN MAX(CASE WHEN ae.sjzt LIKE '%停泵故障%' OR ae.sjcbqk LIKE '%停泵故障%' OR ae.kssbyy LIKE '%停泵故障%' OR ae.sjzt LIKE '%停泵%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS PUMP_STOP_FAIL_FLAG,
    CASE WHEN MAX(CASE WHEN ae.sjzt LIKE '%置管意外%' OR ae.sjcbqk LIKE '%置管意外%' OR ae.kssbyy LIKE '%置管意外%' OR ae.sjzt LIKE '%置管%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CANN_ACC_FLAG,
    CASE WHEN MAX(CASE WHEN ae.sjzt LIKE '%氧合器故障%' OR ae.sjcbqk LIKE '%氧合器故障%' OR ae.kssbyy LIKE '%氧合器故障%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS OXYG_FAIL_FLAG,
    CASE WHEN MAX(CASE WHEN ae.sjzt LIKE '%泵头故障%' OR ae.sjcbqk LIKE '%泵头故障%' OR ae.kssbyy LIKE '%泵头故障%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS PUMP_HD_FAIL_FLAG,
    CASE WHEN MAX(CASE WHEN ae.sjzt LIKE '%管路脱落%' OR ae.sjcbqk LIKE '%管路脱落%' OR ae.kssbyy LIKE '%管路脱落%' OR ae.sjzt LIKE '%脱管%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CIR_DISLOD_FLAG
FROM tmp.tmp_ecmo_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_blsj.aers_event ae
    ON ie.imrn = ae.zyh
WHERE
    COALESCE(ae.lake_del_flag, 0) = 0
GROUP BY
    m.ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_followup_03_followup;

CREATE TABLE tmp.tmp_ecmo_qctag_followup_03_followup
(
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    FOLLOWUP_AT timestamp,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_SOURCE varchar(64),
    FOLLOWUP_WIN_NO varchar(16),
    FOLLOWUP_WIN_NAME varchar(32),
    FOLLOWUP_STATUS_NO varchar(64),
    FOLLOWUP_STATUS_NAME varchar(128),
    DEATH_AT timestamp
);

INSERT INTO tmp.tmp_ecmo_qctag_followup_03_followup
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FOLLOWUP_SOURCE,
    FOLLOWUP_WIN_NO,
    FOLLOWUP_WIN_NAME,
    FOLLOWUP_STATUS_NO,
    FOLLOWUP_STATUS_NAME,
    DEATH_AT
)
SELECT
    m.ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    MIN(COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp)) AS FOLLOWUP_AT,
    MIN(COALESCE(vr.record_code, pp.plan_patient_code)) AS FOLLOWUP_ID,
    '随访管理系统' AS FOLLOWUP_SOURCE,
    CASE
        WHEN MIN(COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '365 days' THEN '1Y'
        WHEN MIN(COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '30 days' THEN '30D'
        ELSE 'OTHER'
    END AS FOLLOWUP_WIN_NO,
    CASE
        WHEN MIN(COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '365 days' THEN '1年'
        WHEN MIN(COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '30 days' THEN '30天'
        ELSE '其他'
    END AS FOLLOWUP_WIN_NAME,
    CAST(COALESCE(MAX(vr.exec_status), MAX(pp.exec_status), 0) AS VARCHAR) AS FOLLOWUP_STATUS_NO,
    CASE
        WHEN MAX(CASE WHEN COALESCE(vr.remark, pp.remark, pp.close_reason, pp.handle_suggestion, '') LIKE '%死亡%' THEN 1 ELSE 0 END) = 1 THEN '死亡'
        WHEN MAX(CASE WHEN COALESCE(vr.remark, pp.remark, pp.close_reason, pp.handle_suggestion, '') LIKE '%失访%' THEN 1 ELSE 0 END) = 1 THEN '失访'
        WHEN COALESCE(MAX(vr.exec_status), MAX(pp.exec_status), 0) = 1 THEN '已随访'
        ELSE '未随访'
    END AS FOLLOWUP_STATUS_NAME,
    MIN(CASE WHEN COALESCE(vr.remark, pp.remark, pp.close_reason, pp.handle_suggestion, '') LIKE '%死亡%' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp) END) AS DEATH_AT
FROM tmp.tmp_ecmo_qctag_followup_main m
INNER JOIN tmp.tmp_ecmo_qctag_followup_02_run r
    ON m.ENCOUNTER_ID = r.ENCOUNTER_ID
    AND m.HOSP_SCOPE_SOID = r.HOSP_SCOPE_SOID
    AND m.SYS_SOID = r.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
WHERE
    COALESCE(pp.is_delete, 0) = 0
    AND COALESCE(vr.is_delete, 0) = 0
    AND COALESCE(sp.is_delete, 0) = 0
    AND (COALESCE(pp.plan_name, '') LIKE '%ECMO%' OR COALESCE(pp.plan_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(sp.plan_name, '') LIKE '%ECMO%' OR COALESCE(sp.plan_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(vr.remark, '') LIKE '%ECMO%')
GROUP BY
    m.ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    r.ECMO_START_AT
;

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_followup_99_final;

CREATE TABLE tmp.tmp_ecmo_qctag_followup_99_final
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
    ECMO_RUN_ID varchar(64),
    ECMO_START_AT timestamp,
    FOLLOWUP_AT timestamp,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_SOURCE varchar(64),
    FOLLOWUP_WIN_NO varchar(16),
    FOLLOWUP_WIN_NAME varchar(32),
    FOLLOWUP_STATUS_NO varchar(64),
    FOLLOWUP_STATUS_NAME varchar(128),
    ECMO_FUP_REC_FLAG varchar(8),
    FUP_30D_WIN_FLAG varchar(8),
    DEATH_30D_FLAG varchar(8),
    FUP_1Y_WIN_FLAG varchar(8),
    SURV_1Y_FLAG varchar(8),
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
    IS_SYNC varchar(8) default '0',
    LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ecmo_qctag_followup_99_final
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
    ECMO_RUN_ID,
    ECMO_START_AT,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FOLLOWUP_SOURCE,
    FOLLOWUP_WIN_NO,
    FOLLOWUP_WIN_NAME,
    FOLLOWUP_STATUS_NO,
    FOLLOWUP_STATUS_NAME,
    ECMO_FUP_REC_FLAG,
    FUP_30D_WIN_FLAG,
    DEATH_30D_FLAG,
    FUP_1Y_WIN_FLAG,
    SURV_1Y_FLAG,
    EFFECT_FOLLOW_FLAG,
    LOST_FOLLOW_FLAG,
    DEATH_AT,
    UPLOAD_FLAG,
    UPLOAD_RECV_ORG,
    UPLOAD_AT,
    UPLOAD_RPT_ID,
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
    r.ECMO_RUN_ID,
    r.ECMO_START_AT,
    COALESCE(fu.FOLLOWUP_AT, r.ECMO_START_AT) AS FOLLOWUP_AT,
    COALESCE(fu.FOLLOWUP_ID, b.ENCOUNTER_ID || '_NO_FOLLOWUP') AS FOLLOWUP_ID,
    COALESCE(fu.FOLLOWUP_SOURCE, '随访管理系统') AS FOLLOWUP_SOURCE,
    COALESCE(fu.FOLLOWUP_WIN_NO, 'OTHER') AS FOLLOWUP_WIN_NO,
    COALESCE(fu.FOLLOWUP_WIN_NAME, '其他') AS FOLLOWUP_WIN_NAME,
    COALESCE(fu.FOLLOWUP_STATUS_NO, '0') AS FOLLOWUP_STATUS_NO,
    COALESCE(fu.FOLLOWUP_STATUS_NAME, '未随访') AS FOLLOWUP_STATUS_NAME,
    CASE WHEN fu.FOLLOWUP_ID IS NOT NULL THEN '98175' ELSE '98176' END AS ECMO_FUP_REC_FLAG,
    CASE WHEN COALESCE(fu.FOLLOWUP_AT, CURRENT_DATE::timestamp) >= r.ECMO_START_AT + INTERVAL '30 days' THEN '98175' ELSE '98176' END AS FUP_30D_WIN_FLAG,
    CASE WHEN ae.PUMP_STOP_FAIL_FLAG = '98175' AND COALESCE(fu.FOLLOWUP_AT, CURRENT_DATE::timestamp) <= r.ECMO_START_AT + INTERVAL '30 days' THEN '98175' ELSE '98176' END AS DEATH_30D_FLAG,
    CASE WHEN COALESCE(fu.FOLLOWUP_AT, CURRENT_DATE::timestamp) >= r.ECMO_START_AT + INTERVAL '365 days' THEN '98175' ELSE '98176' END AS FUP_1Y_WIN_FLAG,
    CASE WHEN fu.FOLLOWUP_ID IS NOT NULL AND COALESCE(fu.FOLLOWUP_STATUS_NAME, '') NOT LIKE '%死亡%' AND COALESCE(fu.FOLLOWUP_STATUS_NAME, '') NOT LIKE '%失访%' THEN '98175' ELSE '98176' END AS SURV_1Y_FLAG,
    CASE WHEN fu.FOLLOWUP_ID IS NOT NULL THEN '98175' ELSE '98176' END AS EFFECT_FOLLOW_FLAG,
    CASE WHEN fu.FOLLOWUP_ID IS NULL OR COALESCE(fu.FOLLOWUP_STATUS_NAME, '') LIKE '%失访%' THEN '98175' ELSE '98176' END AS LOST_FOLLOW_FLAG,
    fu.DEATH_AT,
    '98176' AS UPLOAD_FLAG,
    '未上报' AS UPLOAD_RECV_ORG,
    COALESCE(fu.FOLLOWUP_AT, r.ECMO_START_AT) AS UPLOAD_AT,
    b.ENCOUNTER_ID || '_NO_UPLOAD' AS UPLOAD_RPT_ID,
    b.CURRENT_STATUS,
    b.HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID,
    b.SYS_SOID,
    b.IS_DEL,
    b.CREATED_AT,
    CLOCK_TIMESTAMP() AS MODIFIED_AT,
    b.SYS_SOID AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
    CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT,
    TO_CHAR(CLOCK_TIMESTAMP(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_followup_01_base b
INNER JOIN tmp.tmp_ecmo_qctag_followup_02_run r
    ON b.ENCOUNTER_ID = r.ENCOUNTER_ID
    AND b.HOSP_SCOPE_SOID = r.HOSP_SCOPE_SOID
    AND b.SYS_SOID = r.SYS_SOID
LEFT JOIN tmp.tmp_ecmo_qctag_followup_03_followup fu
    ON b.ENCOUNTER_ID = fu.ENCOUNTER_ID
    AND b.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID
    AND b.SYS_SOID = fu.SYS_SOID
LEFT JOIN tmp.tmp_ecmo_qctag_followup_05_ae ae
    ON b.ENCOUNTER_ID = ae.ENCOUNTER_ID
    AND b.HOSP_SCOPE_SOID = ae.HOSP_SCOPE_SOID
    AND b.SYS_SOID = ae.SYS_SOID
;

DELETE FROM public.ECMO_QCTAG_FOLLOWUP t
USING tmp.tmp_ecmo_qctag_followup_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND     t.SYS_SOID = m.SYS_SOID
    AND     t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;

INSERT INTO public.ECMO_QCTAG_FOLLOWUP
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
    ECMO_RUN_ID,
    ECMO_START_AT,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FOLLOWUP_SOURCE,
    FOLLOWUP_WIN_NO,
    FOLLOWUP_WIN_NAME,
    FOLLOWUP_STATUS_NO,
    FOLLOWUP_STATUS_NAME,
    ECMO_FUP_REC_FLAG,
    FUP_30D_WIN_FLAG,
    DEATH_30D_FLAG,
    FUP_1Y_WIN_FLAG,
    SURV_1Y_FLAG,
    EFFECT_FOLLOW_FLAG,
    LOST_FOLLOW_FLAG,
    DEATH_AT,
    UPLOAD_FLAG,
    UPLOAD_RECV_ORG,
    UPLOAD_AT,
    UPLOAD_RPT_ID,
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
    f.ENCOUNTER_ID, -- 就诊标识,
    f.ENCOUNTER_TYPE_CODE, -- 就诊类型代码,
    f.ENCOUNTER_TYPE_NO, -- 就诊类型编码,
    f.ENCOUNTER_TYPE_NAME, -- 就诊类型名称,
    f.PERSON_ID, -- 个人信息标识,
    f.FULL_NAME, -- 姓名,
    f.BIRTH_DATE, -- 出生日期,
    f.GENDER_CODE, -- 性别代码,
    f.GENDER_NO, -- 性别编码,
    f.GENDER_NAME, -- 性别名称,
    f.ECMO_RUN_ID, -- ECMO治疗记录标识,
    f.ECMO_START_AT, -- ECMO治疗开始时间,
    f.FOLLOWUP_AT, -- 随访时间,
    f.FOLLOWUP_ID, -- 随访记录标识,
    f.FOLLOWUP_SOURCE, -- 随访数据来源,
    f.FOLLOWUP_WIN_NO, -- 随访窗口期编码,
    f.FOLLOWUP_WIN_NAME, -- 随访窗口期名称,
    f.FOLLOWUP_STATUS_NO, -- 随访状态编码,
    f.FOLLOWUP_STATUS_NAME, -- 随访状态名称,
    f.ECMO_FUP_REC_FLAG, -- ECMO随访记录标志,
    f.FUP_30D_WIN_FLAG, -- ECMO术后满30天随访期标志,
    f.DEATH_30D_FLAG, -- ECMO术后30天内死亡标志,
    f.FUP_1Y_WIN_FLAG, -- ECMO术后满1年随访期标志,
    f.SURV_1Y_FLAG, -- ECMO术后1年存活标志,
    f.EFFECT_FOLLOW_FLAG, -- 有效随访标志,
    f.LOST_FOLLOW_FLAG, -- 受者失访标志,
    f.DEATH_AT, -- 死亡时间,
    f.UPLOAD_FLAG, -- 数据上报标志,
    f.UPLOAD_RECV_ORG, -- 上报接收单位,
    f.UPLOAD_AT, -- 上报时间,
    f.UPLOAD_RPT_ID, -- 上报记录标识,
    f.CURRENT_STATUS, -- 当前记录状态,
    f.HOSPITAL_AREA_ID, -- 院区标识,
    f.HOSPITAL_AREA_NO, -- 院区编码,
    f.HOSP_SCOPE_SOID, -- 医疗机构SOID,
    f.HOSPITAL_SOID, -- 医院SOID,
    f.SYS_SOID, -- 系统SOID,
    f.IS_DEL, -- 逻辑删除,
    f.CREATED_AT, -- 创建日期时间,
    f.MODIFIED_AT, -- 最后修改日期时间,
    f.SYS_DATA_SOURCE, -- 系统数据来源,
    f.IS_SYNC, -- 是否同步,
    f.LOCAL_CREATED_AT, -- 本地创建时间,
    f.LOCAL_MODIFIED_AT, -- 本地修改时间,
    f.SOURCE_TABLE_CREATED_AT, -- 源表创建时间,
    f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ecmo_qctag_followup_99_final f
;

