-- ============================================================
-- RAD_IMPL_QCTAG_FOLLOWUP 抽取脚本
-- 专业: 放射性粒子植入技术
-- 目标表: public.RAD_IMPL_QCTAG_FOLLOWUP (放射性粒子技术_植入随访报告)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- FIELD_GAPS: RECIST text proxy, UPLOAD_* no ODS, lost/death per indicator note
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_main;

CREATE TABLE tmp.tmp_rad_impl_qctag_followup_main
(
    ENCOUNTER_ID varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_rad_impl_qctag_followup_main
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
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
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
) surg ON ie.encounter_id = surg.encounter_id AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(surg.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(oi.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(es.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec ON es.inp_emr_set_id = ec.inp_emr_set_id AND es.hospital_soid = ec.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(es.lake_del_flag, 0) = 0 AND COALESCE(ec.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(dx.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(pp.lake_del_flag, pp.is_delete, 0) = 0 AND org.id IS NOT NULL AND pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
INNER JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(pp.lake_del_flag, pp.is_delete, 0) = 0 AND COALESCE(vr.lake_del_flag, vr.is_delete, 0) = 0 AND org.id IS NOT NULL AND vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
INNER JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(pp.lake_del_flag, pp.is_delete, 0) = 0 AND COALESCE(sp.lake_del_flag, sp.is_delete, 0) = 0 AND org.id IS NOT NULL AND sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_rad_impl_qctag_followup_main_key
ON tmp.tmp_rad_impl_qctag_followup_main
(
    ENCOUNTER_ID,
    source_encounter_id,
    source_hospital_soid,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_01_proc;

CREATE TABLE tmp.tmp_rad_impl_qctag_followup_01_proc
(
    ENCOUNTER_ID varchar(64), HOSP_SCOPE_SOID varchar(64), SYS_SOID varchar(64),
    PROCEDURE_ID varchar(64), PROCEDURE_AT timestamp, BSEED_TREAT_FLAG varchar(8)
);

INSERT INTO tmp.tmp_rad_impl_qctag_followup_01_proc
SELECT DISTINCT ON (m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID)
    m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    CAST(COALESCE(surg.clibasic_surg_enc_info_id, oi.cli_order_item_id) AS VARCHAR),
    COALESCE(surg.surgery_start_at, o.start_at), CASE WHEN (LOWER(COALESCE(surg.surgery_name, '') || ' ' || COALESCE(surg.surgery_no, '')) ~ '(粒子|brachy|92[.]?27)' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(粒子|brachy|近距离|放射性|植入)' OR REPLACE(COALESCE(surg.surgery_no, ''), '.', '') ~ '^9227' OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no, ''), '.', '') ~ '^9227') THEN '98175' ELSE '98176' END
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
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
) surg ON ie.encounter_id = surg.encounter_id AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o ON oi.cli_order_id = o.cli_order_id AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND (surg.clibasic_surg_enc_info_id IS NULL OR COALESCE(surg.lake_del_flag, 0) = 0)
    AND (oi.cli_order_item_id IS NULL OR COALESCE(oi.lake_del_flag, 0) = 0)
    AND (o.cli_order_id IS NULL OR COALESCE(o.lake_del_flag, 0) = 0)
    AND (LOWER(COALESCE(surg.surgery_name, '') || ' ' || COALESCE(surg.surgery_no, '')) ~ '(粒子|brachy|92[.]?27)' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(粒子|brachy|近距离|放射性|植入)' OR REPLACE(COALESCE(surg.surgery_no, ''), '.', '') ~ '^9227' OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no, ''), '.', '') ~ '^9227')
ORDER BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID, COALESCE(surg.surgery_start_at, o.start_at) DESC NULLS LAST
;

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_01_fu;

CREATE TABLE tmp.tmp_rad_impl_qctag_followup_01_fu
(
    ENCOUNTER_ID varchar(64), HOSP_SCOPE_SOID varchar(64), SYS_SOID varchar(64),
    FOLLOWUP_AT timestamp, FOLLOWUP_ID varchar(128), FOLLOWUP_STATUS_NO varchar(64),
    FOLLOWUP_STATUS_NAME varchar(128), RECIST_RESULT_NO varchar(64),
    FUP_30D_WIN_FLAG varchar(8), DEATH_30D_FLAG varchar(8), FUP_DONE_FLAG varchar(8),
    FUP_2M_WIN_FLAG varchar(8), SURV_2M_FLAG varchar(8), FUP_6M_WIN_FLAG varchar(8),
    SURV_6M_FLAG varchar(8), FUP_1Y_WIN_FLAG varchar(8), SURV_1Y_FLAG varchar(8),
    BSEED_EFF_FLAG varchar(8), LOST_FOLLOW_FLAG varchar(8), DEATH_AT timestamp
);

INSERT INTO tmp.tmp_rad_impl_qctag_followup_01_fu
SELECT m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    MAX(COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP)),
    MAX(COALESCE(vr.record_code, pp.plan_patient_code)),
    MAX(CAST(COALESCE(vr.exec_status, pp.exec_status, pp.visit_status) AS VARCHAR)),
    MAX(COALESCE(vr.exec_status, pp.exec_status, pp.visit_status)::VARCHAR),
    MAX(CASE WHEN LOWER(COALESCE(vr.remark, '') || ' ' || COALESCE(vr.value1, '') || ' ' || COALESCE(vr.value2, '') || ' ' || COALESCE(vr.value3, '') || ' ' || COALESCE(pp.plan_name, '') || ' ' || COALESCE(pp.handle_suggestion, '') || ' ' || COALESCE(pp.remark, '') || ' ' || COALESCE(sp.plan_name, '') || ' ' || COALESCE(sp.remark, '')) ~ '(完全缓解|cr)' THEN 'CR' WHEN LOWER(COALESCE(vr.remark, '') || ' ' || COALESCE(vr.value1, '') || ' ' || COALESCE(vr.value2, '') || ' ' || COALESCE(vr.value3, '') || ' ' || COALESCE(pp.plan_name, '') || ' ' || COALESCE(pp.handle_suggestion, '') || ' ' || COALESCE(pp.remark, '') || ' ' || COALESCE(sp.plan_name, '') || ' ' || COALESCE(sp.remark, '')) ~ '(部分缓解|pr)' THEN 'PR' WHEN LOWER(COALESCE(vr.remark, '') || ' ' || COALESCE(vr.value1, '') || ' ' || COALESCE(vr.value2, '') || ' ' || COALESCE(vr.value3, '') || ' ' || COALESCE(pp.plan_name, '') || ' ' || COALESCE(pp.handle_suggestion, '') || ' ' || COALESCE(pp.remark, '') || ' ' || COALESCE(sp.plan_name, '') || ' ' || COALESCE(sp.remark, '')) ~ '(稳定|sd)' THEN 'SD' WHEN LOWER(COALESCE(vr.remark, '') || ' ' || COALESCE(vr.value1, '') || ' ' || COALESCE(vr.value2, '') || ' ' || COALESCE(vr.value3, '') || ' ' || COALESCE(pp.plan_name, '') || ' ' || COALESCE(pp.handle_suggestion, '') || ' ' || COALESCE(pp.remark, '') || ' ' || COALESCE(sp.plan_name, '') || ' ' || COALESCE(sp.remark, '')) ~ '(进展|pd)' THEN 'PD' END),
    CASE WHEN MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) >= p.PROCEDURE_AT AND COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '30 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN ie.discharge_outcome_code IN (136571, 64594) AND ie.discharged_from_hospital_at <= p.PROCEDURE_AT + INTERVAL '30 days' THEN 1 WHEN COALESCE(pp.visit_status, 0) = 2 AND COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) <= p.PROCEDURE_AT + INTERVAL '30 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) IS NOT NULL AND COALESCE(vr.exec_status, pp.exec_status, 0) = 1 THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '60 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '60 days' AND (ie.discharge_outcome_code NOT IN (136571, 64594) OR ie.discharged_from_hospital_at > p.PROCEDURE_AT + INTERVAL '60 days') AND COALESCE(pp.visit_status, 0) <> 2 AND COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN p.PROCEDURE_AT + INTERVAL '45 days' AND p.PROCEDURE_AT + INTERVAL '75 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '180 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '180 days' AND (ie.discharge_outcome_code NOT IN (136571, 64594) OR ie.discharged_from_hospital_at > p.PROCEDURE_AT + INTERVAL '180 days') AND COALESCE(pp.visit_status, 0) <> 2 AND COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN p.PROCEDURE_AT + INTERVAL '150 days' AND p.PROCEDURE_AT + INTERVAL '210 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '365 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= p.PROCEDURE_AT + INTERVAL '365 days' AND (ie.discharge_outcome_code NOT IN (136571, 64594) OR ie.discharged_from_hospital_at > p.PROCEDURE_AT + INTERVAL '365 days') AND COALESCE(pp.visit_status, 0) <> 2 AND COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN p.PROCEDURE_AT + INTERVAL '335 days' AND p.PROCEDURE_AT + INTERVAL '395 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(vr.remark, '') || ' ' || COALESCE(vr.value1, '') || ' ' || COALESCE(vr.value2, '') || ' ' || COALESCE(vr.value3, '') || ' ' || COALESCE(pp.plan_name, '') || ' ' || COALESCE(pp.handle_suggestion, '') || ' ' || COALESCE(pp.remark, '') || ' ' || COALESCE(sp.plan_name, '') || ' ' || COALESCE(sp.remark, '')) ~ '(完全缓解|cr|部分缓解|pr|稳定|sd)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN COALESCE(pp.visit_status, 0) = 2 OR COALESCE(pp.close_reason, '') <> '' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    MAX(CASE WHEN ie.discharge_outcome_code IN (136571, 64594) THEN ie.discharged_from_hospital_at END)
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p ON m.ENCOUNTER_ID = p.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND COALESCE(pp.lake_del_flag, pp.is_delete, 0) = 0
    AND (vr.id IS NULL OR COALESCE(vr.lake_del_flag, vr.is_delete, 0) = 0)
    AND (sp.id IS NULL OR COALESCE(sp.lake_del_flag, sp.is_delete, 0) = 0)
GROUP BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_followup_99_final;

CREATE TABLE tmp.tmp_rad_impl_qctag_followup_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    PROCEDURE_ID varchar(64),
    PROCEDURE_AT TIMESTAMP,
    FOLLOWUP_AT TIMESTAMP,
    FOLLOWUP_ID varchar(128),
    FOLLOWUP_SOURCE varchar(64),
    FOLLOWUP_STATUS_NO varchar(64),
    FOLLOWUP_STATUS_NAME varchar(128),
    RECIST_RESULT_NO varchar(64),
    BSEED_TREAT_FLAG varchar(8),
    BSEED_FUP_WIN_FLAG varchar(8),
    BSEED_EFF_FLAG varchar(8),
    FUP_30D_WIN_FLAG varchar(8),
    DEATH_30D_FLAG varchar(8),
    FUP_DONE_FLAG varchar(8),
    FUP_2M_WIN_FLAG varchar(8),
    SURV_2M_FLAG varchar(8),
    FUP_6M_WIN_FLAG varchar(8),
    SURV_6M_FLAG varchar(8),
    FUP_1Y_WIN_FLAG varchar(8),
    SURV_1Y_FLAG varchar(8),
    EFFECT_FOLLOW_FLAG varchar(8),
    LOST_FOLLOW_FLAG varchar(8),
    DEATH_AT TIMESTAMP,
    UPLOAD_FLAG varchar(8),
    UPLOAD_RECV_ORG varchar(128),
    UPLOAD_AT TIMESTAMP,
    UPLOAD_RPT_ID varchar(64),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_rad_impl_qctag_followup_99_final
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
    PROCEDURE_ID,
    PROCEDURE_AT,
    FOLLOWUP_AT,
    FOLLOWUP_ID,
    FOLLOWUP_SOURCE,
    FOLLOWUP_STATUS_NO,
    FOLLOWUP_STATUS_NAME,
    RECIST_RESULT_NO,
    BSEED_TREAT_FLAG,
    BSEED_FUP_WIN_FLAG,
    BSEED_EFF_FLAG,
    FUP_30D_WIN_FLAG,
    DEATH_30D_FLAG,
    FUP_DONE_FLAG,
    FUP_2M_WIN_FLAG,
    SURV_2M_FLAG,
    FUP_6M_WIN_FLAG,
    SURV_6M_FLAG,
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
SELECT DISTINCT ON (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID, -- 患者ID
    ie.full_name AS FULL_NAME, -- 患者姓名
    CAST(ie.birth_date AS DATE) AS BIRTH_DATE, -- 出生日期
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE, -- 性别代码
    gender_vs.value_no AS GENDER_NO, -- 性别编号
    gender_vs.value_desc AS GENDER_NAME, -- 性别名称
    p.PROCEDURE_ID AS PROCEDURE_ID, -- 治疗操作ID
    p.PROCEDURE_AT AS PROCEDURE_AT, -- 治疗执行时间
    fu.FOLLOWUP_AT AS FOLLOWUP_AT, -- FOLLOWUP_AT
    fu.FOLLOWUP_ID AS FOLLOWUP_ID, -- FOLLOWUP_ID
    'FOLLOWUP_MGMT' AS FOLLOWUP_SOURCE, -- FOLLOWUP_SOURCE
    fu.FOLLOWUP_STATUS_NO AS FOLLOWUP_STATUS_NO, -- FOLLOWUP_STATUS_NO
    fu.FOLLOWUP_STATUS_NAME AS FOLLOWUP_STATUS_NAME, -- FOLLOWUP_STATUS_NAME
    fu.RECIST_RESULT_NO AS RECIST_RESULT_NO, -- RECIST_RESULT_NO
    p.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG, -- 放射性粒子植入治疗标志
    fu.FUP_DONE_FLAG AS BSEED_FUP_WIN_FLAG, -- BSEED_FUP_WIN_FLAG
    fu.BSEED_EFF_FLAG AS BSEED_EFF_FLAG, -- BSEED_EFF_FLAG
    fu.FUP_30D_WIN_FLAG AS FUP_30D_WIN_FLAG, -- FUP_30D_WIN_FLAG
    fu.DEATH_30D_FLAG AS DEATH_30D_FLAG, -- DEATH_30D_FLAG
    fu.FUP_DONE_FLAG AS FUP_DONE_FLAG, -- FUP_DONE_FLAG
    fu.FUP_2M_WIN_FLAG AS FUP_2M_WIN_FLAG, -- FUP_2M_WIN_FLAG
    fu.SURV_2M_FLAG AS SURV_2M_FLAG, -- SURV_2M_FLAG
    fu.FUP_6M_WIN_FLAG AS FUP_6M_WIN_FLAG, -- FUP_6M_WIN_FLAG
    fu.SURV_6M_FLAG AS SURV_6M_FLAG, -- SURV_6M_FLAG
    fu.FUP_1Y_WIN_FLAG AS FUP_1Y_WIN_FLAG, -- FUP_1Y_WIN_FLAG
    fu.SURV_1Y_FLAG AS SURV_1Y_FLAG, -- SURV_1Y_FLAG
    fu.BSEED_EFF_FLAG AS EFFECT_FOLLOW_FLAG, -- EFFECT_FOLLOW_FLAG
    fu.LOST_FOLLOW_FLAG AS LOST_FOLLOW_FLAG, -- LOST_FOLLOW_FLAG
    fu.DEATH_AT AS DEATH_AT, -- DEATH_AT
    '98176' AS UPLOAD_FLAG, -- UPLOAD_FLAG
    CAST('未上报' AS VARCHAR) AS UPLOAD_RECV_ORG, -- UPLOAD_RECV_ORG
    ie.discharged_from_hospital_at AS UPLOAD_AT, -- UPLOAD_AT
    fu.FOLLOWUP_ID AS UPLOAD_RPT_ID, -- UPLOAD_RPT_ID
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS, -- 当前状态
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    m.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    m.SYS_SOID AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(ie.created_at, ie.lake_modified_at) AS CREATED_AT, -- 创建时间
    COALESCE(fu.FOLLOWUP_AT, ie.modified_at, ie.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'ODS' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rad_impl_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rad_impl_qctag_followup_01_proc p ON m.ENCOUNTER_ID = p.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID AND m.SYS_SOID = p.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_followup_01_fu fu ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID AND m.SYS_SOID = fu.SYS_SOID
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE COALESCE(ie.lake_del_flag, 0) = 0
ORDER BY
    ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.RAD_IMPL_QCTAG_FOLLOWUP t
USING tmp.tmp_rad_impl_qctag_followup_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.RAD_IMPL_QCTAG_FOLLOWUP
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
    PROCEDURE_ID, -- 治疗操作ID
    PROCEDURE_AT, -- 治疗执行时间
    FOLLOWUP_AT, -- FOLLOWUP_AT
    FOLLOWUP_ID, -- FOLLOWUP_ID
    FOLLOWUP_SOURCE, -- FOLLOWUP_SOURCE
    FOLLOWUP_STATUS_NO, -- FOLLOWUP_STATUS_NO
    FOLLOWUP_STATUS_NAME, -- FOLLOWUP_STATUS_NAME
    RECIST_RESULT_NO, -- RECIST_RESULT_NO
    BSEED_TREAT_FLAG, -- 放射性粒子植入治疗标志
    BSEED_FUP_WIN_FLAG, -- BSEED_FUP_WIN_FLAG
    BSEED_EFF_FLAG, -- BSEED_EFF_FLAG
    FUP_30D_WIN_FLAG, -- FUP_30D_WIN_FLAG
    DEATH_30D_FLAG, -- DEATH_30D_FLAG
    FUP_DONE_FLAG, -- FUP_DONE_FLAG
    FUP_2M_WIN_FLAG, -- FUP_2M_WIN_FLAG
    SURV_2M_FLAG, -- SURV_2M_FLAG
    FUP_6M_WIN_FLAG, -- FUP_6M_WIN_FLAG
    SURV_6M_FLAG, -- SURV_6M_FLAG
    FUP_1Y_WIN_FLAG, -- FUP_1Y_WIN_FLAG
    SURV_1Y_FLAG, -- SURV_1Y_FLAG
    EFFECT_FOLLOW_FLAG, -- EFFECT_FOLLOW_FLAG
    LOST_FOLLOW_FLAG, -- LOST_FOLLOW_FLAG
    DEATH_AT, -- DEATH_AT
    UPLOAD_FLAG, -- UPLOAD_FLAG
    UPLOAD_RECV_ORG, -- UPLOAD_RECV_ORG
    UPLOAD_AT, -- UPLOAD_AT
    UPLOAD_RPT_ID, -- UPLOAD_RPT_ID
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
    f.PROCEDURE_ID AS PROCEDURE_ID, -- 治疗操作ID
    f.PROCEDURE_AT AS PROCEDURE_AT, -- 治疗执行时间
    f.FOLLOWUP_AT AS FOLLOWUP_AT, -- FOLLOWUP_AT
    f.FOLLOWUP_ID AS FOLLOWUP_ID, -- FOLLOWUP_ID
    f.FOLLOWUP_SOURCE AS FOLLOWUP_SOURCE, -- FOLLOWUP_SOURCE
    f.FOLLOWUP_STATUS_NO AS FOLLOWUP_STATUS_NO, -- FOLLOWUP_STATUS_NO
    f.FOLLOWUP_STATUS_NAME AS FOLLOWUP_STATUS_NAME, -- FOLLOWUP_STATUS_NAME
    f.RECIST_RESULT_NO AS RECIST_RESULT_NO, -- RECIST_RESULT_NO
    f.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG, -- 放射性粒子植入治疗标志
    f.BSEED_FUP_WIN_FLAG AS BSEED_FUP_WIN_FLAG, -- BSEED_FUP_WIN_FLAG
    f.BSEED_EFF_FLAG AS BSEED_EFF_FLAG, -- BSEED_EFF_FLAG
    f.FUP_30D_WIN_FLAG AS FUP_30D_WIN_FLAG, -- FUP_30D_WIN_FLAG
    f.DEATH_30D_FLAG AS DEATH_30D_FLAG, -- DEATH_30D_FLAG
    f.FUP_DONE_FLAG AS FUP_DONE_FLAG, -- FUP_DONE_FLAG
    f.FUP_2M_WIN_FLAG AS FUP_2M_WIN_FLAG, -- FUP_2M_WIN_FLAG
    f.SURV_2M_FLAG AS SURV_2M_FLAG, -- SURV_2M_FLAG
    f.FUP_6M_WIN_FLAG AS FUP_6M_WIN_FLAG, -- FUP_6M_WIN_FLAG
    f.SURV_6M_FLAG AS SURV_6M_FLAG, -- SURV_6M_FLAG
    f.FUP_1Y_WIN_FLAG AS FUP_1Y_WIN_FLAG, -- FUP_1Y_WIN_FLAG
    f.SURV_1Y_FLAG AS SURV_1Y_FLAG, -- SURV_1Y_FLAG
    f.EFFECT_FOLLOW_FLAG AS EFFECT_FOLLOW_FLAG, -- EFFECT_FOLLOW_FLAG
    f.LOST_FOLLOW_FLAG AS LOST_FOLLOW_FLAG, -- LOST_FOLLOW_FLAG
    f.DEATH_AT AS DEATH_AT, -- DEATH_AT
    f.UPLOAD_FLAG AS UPLOAD_FLAG, -- UPLOAD_FLAG
    f.UPLOAD_RECV_ORG AS UPLOAD_RECV_ORG, -- UPLOAD_RECV_ORG
    f.UPLOAD_AT AS UPLOAD_AT, -- UPLOAD_AT
    f.UPLOAD_RPT_ID AS UPLOAD_RPT_ID, -- UPLOAD_RPT_ID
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
FROM tmp.tmp_rad_impl_qctag_followup_99_final f
;

