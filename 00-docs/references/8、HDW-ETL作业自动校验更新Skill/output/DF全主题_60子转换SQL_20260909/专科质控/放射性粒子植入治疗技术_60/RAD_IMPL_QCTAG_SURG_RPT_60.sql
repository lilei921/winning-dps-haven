-- ============================================================
-- RAD_IMPL_QCTAG_SURG_RPT 抽取脚本
-- 专业: 放射性粒子植入技术
-- 目标表: public.RAD_IMPL_QCTAG_SURG_RPT (放射性粒子技术_植入手术报告)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- FIELD_GAPS: TPS numeric fields, INDIC_CORR 9-item proxy, lesion metrics EMR regex
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_main;

CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_main
(
    ENCOUNTER_ID varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_main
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

CREATE INDEX idx_tmp_rad_impl_qctag_surg_rpt_main_key
ON tmp.tmp_rad_impl_qctag_surg_rpt_main
(
    ENCOUNTER_ID,
    source_encounter_id,
    source_hospital_soid,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_proc;

CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_proc
(
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    PROCEDURE_ID varchar(64),
    PROCEDURE_AT timestamp,
    BSEED_TREAT_FLAG varchar(8),
    TREAT_MODE_ID varchar(64),
    TREAT_MODE_NO varchar(128),
    TREAT_MODE_NAME varchar(256)
);

INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_proc
(
    ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID,
    PROCEDURE_ID, PROCEDURE_AT, BSEED_TREAT_FLAG,
    TREAT_MODE_ID, TREAT_MODE_NO, TREAT_MODE_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID)
    m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    CAST(COALESCE(surg.clibasic_surg_enc_info_id, oi.cli_order_item_id) AS VARCHAR),
    COALESCE(surg.surgery_start_at, o.start_at),
    CASE WHEN (LOWER(COALESCE(surg.surgery_name, '') || ' ' || COALESCE(surg.surgery_no, '')) ~ '(粒子|brachy|92[.]?27)' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(粒子|brachy|近距离|放射性|植入)' OR REPLACE(COALESCE(surg.surgery_no, ''), '.', '') ~ '^9227' OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no, ''), '.', '') ~ '^9227') THEN '98175' ELSE '98176' END,
    CAST(cs.cs_id AS VARCHAR), cs.cs_no, cs.cs_name
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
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
) surg
    ON ie.encounter_id = surg.encounter_id AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
    ON oi.cli_order_id = o.cli_order_id AND oi.hospital_soid = o.hospital_soid
LEFT JOIN ods_win60.clinical_service cs
    ON oi.cs_id = cs.cs_id AND oi.hospital_soid = cs.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND (surg.clibasic_surg_enc_info_id IS NULL OR COALESCE(surg.lake_del_flag, 0) = 0)
    AND (oi.cli_order_item_id IS NULL OR COALESCE(oi.lake_del_flag, 0) = 0)
    AND (o.cli_order_id IS NULL OR COALESCE(o.lake_del_flag, 0) = 0)
    AND (cs.cs_id IS NULL OR COALESCE(cs.lake_del_flag, cs.is_del, 0) = 0)
    AND (LOWER(COALESCE(surg.surgery_name, '') || ' ' || COALESCE(surg.surgery_no, '')) ~ '(粒子|brachy|92[.]?27)' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(粒子|brachy|近距离|放射性|植入)' OR REPLACE(COALESCE(surg.surgery_no, ''), '.', '') ~ '^9227' OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no, ''), '.', '') ~ '^9227')
ORDER BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    COALESCE(surg.surgery_start_at, o.start_at) DESC NULLS LAST
;

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx;

CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx
(
    ENCOUNTER_ID varchar(64), HOSP_SCOPE_SOID varchar(64), SYS_SOID varchar(64),
    PRIMARY_DIAG_NO varchar(64), PRIMARY_DIAG_NAME varchar(128),
    LUNG_SOLI_TUM_FLAG varchar(8), SUPERF_TUM_FLAG varchar(8), BONE_ADJ_TUM_FLAG varchar(8),
    PELV_SOLI_TUM_FLAG varchar(8), ABD_ORG_TUM_FLAG varchar(8), INTRA_CRA_TUM_FLAG varchar(8)
);

INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx
SELECT m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    MAX(dx.diagnosis_no), MAX(dx.diagnosis_desc),
    CASE WHEN MAX(CASE WHEN UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C34%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C4[34]%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'D04%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C4[01]%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C5[1-8]%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C6[1-3]%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C1[5-9]%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C2[0-6]%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'C7[0-2]%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'D3[23]%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND (dx.patient_encounter_diagnosis_id IS NULL OR COALESCE(dx.lake_del_flag, 0) = 0)
    AND (dx.patient_encounter_diagnosis_id IS NULL OR dx.diagnosis_pri_sec_code = 98451)
GROUP BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_emr;

CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_emr
(
    ENCOUNTER_ID varchar(64), HOSP_SCOPE_SOID varchar(64), SYS_SOID varchar(64),
    PRE_TPS_FIN_FLAG varchar(8), POST_DOSI_VERI_FIN_FLAG varchar(8),
    TPS_PLAN_NO varchar(64), TPS_PLAN_AT timestamp,
    POST_DOSIM_VERIFY_NO varchar(64), POST_DOSIM_VERIFY_AT timestamp,
    KPS_SCORE numeric(9,2), EXP_SURV_MON numeric(9,2),
    TUM_MAX_DIA_CM numeric(9,2), META_LES_CNT numeric(9,2), MAX_META_DIA_CM numeric(9,2),
    TARGET_VOLUME_CM3 numeric(9,2), PRESCRIPTION_DOSE_GY numeric(9,2), SEED_ACTIVITY_MBQ numeric(9,2),
    INDIC_CORR_FLAG varchar(8), INTERV_OPER_FLAG varchar(8)
);

INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_emr
SELECT m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(tps|治疗计划|靶区|处方剂量)' AND COALESCE(es.inp_emr_set_created_at, es.created_at) < p.PROCEDURE_AT THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(剂量验证|术后剂量|dosimetry)' AND COALESCE(es.inp_emr_set_created_at, es.created_at) >= p.PROCEDURE_AT THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(tps|治疗计划)' THEN LEFT(es.inp_emr_set_title, 64) END),
    MIN(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(tps|治疗计划)' THEN COALESCE(es.inp_emr_set_created_at, es.created_at) END),
    MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '剂量验证' THEN LEFT(es.inp_emr_set_title, 64) END),
    MIN(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '剂量验证' THEN COALESCE(es.inp_emr_set_created_at, es.created_at) END),
    MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ 'kps' THEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from 'kps[^0-9]{0,8}([0-9]{2,3})') AS NUMERIC) END),
    MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '生存' THEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from '生存[^0-9]{0,8}([0-9]{1,2})') AS NUMERIC) END),
    MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from '([0-9]{1,2}\.?[0-9]{0,2})\s*cm') AS NUMERIC)),
    MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from '转移灶[^0-9]{0,8}([0-9]{1,2})') AS NUMERIC)),
    MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from '直径[^0-9]{0,8}([0-9]{1,2}\.?[0-9]{0,2})') AS NUMERIC)),
    MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from '靶区[^0-9]{0,8}([0-9]{1,3}\.?[0-9]{0,2})') AS NUMERIC)),
    MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from '处方[^0-9]{0,8}([0-9]{1,3}\.?[0-9]{0,2})\s*gy') AS NUMERIC)),
    MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text, '') from '活度[^0-9]{0,8}([0-9]{1,4}\.?[0-9]{0,2})') AS NUMERIC)),
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ 'kps[^0-9]{0,8}([7-9][0-9]|100)' AND LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(局部晚期|复发|转移|生存|穿刺|梗阻|肿瘤)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) ~ '(经皮|穿刺|介入)' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(经皮|穿刺|介入)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_proc p
    ON m.ENCOUNTER_ID = p.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON es.inp_emr_set_id = ec.inp_emr_set_id AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND (es.inp_emr_set_id IS NULL OR COALESCE(es.lake_del_flag, 0) = 0)
    AND (ec.inp_emr_set_id IS NULL OR COALESCE(ec.lake_del_flag, 0) = 0)
    AND (oi.cli_order_item_id IS NULL OR COALESCE(oi.lake_del_flag, 0) = 0)
GROUP BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_01_cx;

CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_01_cx
(
    ENCOUNTER_ID varchar(64), HOSP_SCOPE_SOID varchar(64), SYS_SOID varchar(64),
    CMPL_FLAG varchar(8), PUNC_MAIN_COMP_FLAG varchar(8), PUNC_INFECT_FLAG varchar(8),
    PUNC_BLEED_FLAG varchar(8), PUNC_PNEU_FLAG varchar(8), PUNC_NERVE_INJ_FLAG varchar(8),
    RAD_MAIN_COMP_FLAG varchar(8), RAD_SKIN_ULC_FLAG varchar(8), RAD_PNEU_FLAG varchar(8),
    RAD_MYEL_FLAG varchar(8), RAD_CYST_FLAG varchar(8), RAD_ENTER_FLAG varchar(8),
    RAD_BRAIN_NEC_FLAG varchar(8), COMPLICATION_NO varchar(64), COMPL_OCCUR_TIME timestamp,
    CMPL_TYPE_NO varchar(64), CMPL_TYPE_NAME varchar(128)
);

INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_01_cx
SELECT m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    CASE WHEN MAX(CASE WHEN dx.patient_encounter_diagnosis_id IS NOT NULL AND (UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%感染%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%出血%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%气胸%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%神经%损伤%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%脑坏死%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%皮肤%溃疡%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'T81%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'J93%') THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN dx.patient_encounter_diagnosis_id IS NOT NULL AND (UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%感染%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%出血%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%气胸%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%神经%损伤%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'T810%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'T814%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'J93%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'G5[6-8]%') THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%感染%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'T814%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%出血%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'T810%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%气胸%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'J93%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%神经%损伤%' OR UPPER(REPLACE(COALESCE(dx.diagnosis_no, ''), '.', '')) SIMILAR TO 'G5[6-8]%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN dx.patient_encounter_diagnosis_id IS NOT NULL AND (UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%脑坏死%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%皮肤%溃疡%') THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%皮肤%溃疡%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%皮肤%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%肺炎%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%脊髓%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%膀胱%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%肠%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    CASE WHEN MAX(CASE WHEN UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%脑坏死%' OR UPPER(COALESCE(dx.diagnosis_no, '') || ' ' || COALESCE(dx.diagnosis_desc, '')) LIKE '%放射性%脑%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END,
    MAX(dx.diagnosis_no), MIN(dx.diagnosis_date), MAX(dx.diagnosis_no), MAX(dx.diagnosis_desc)
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_proc p
    ON m.ENCOUNTER_ID = p.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID AND m.SYS_SOID = p.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND (dx.patient_encounter_diagnosis_id IS NULL OR COALESCE(dx.lake_del_flag, 0) = 0)
    AND (dx.patient_encounter_diagnosis_id IS NULL OR dx.diagnosis_date >= p.PROCEDURE_AT)
    AND (dx.patient_encounter_diagnosis_id IS NULL OR dx.diagnosis_date <= p.PROCEDURE_AT + INTERVAL '30 days')
GROUP BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_rad_impl_qctag_surg_rpt_99_final;

CREATE TABLE tmp.tmp_rad_impl_qctag_surg_rpt_99_final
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
    RECORD_AT TIMESTAMP,
    ADMIT_AT TIMESTAMP,
    ADMIT_DEPT_ID varchar(64),
    ADMIT_DEPT_NO varchar(32),
    ADMIT_DEPT_NAME varchar(64),
    DISCHARGE_AT TIMESTAMP,
    DISCH_DEPT_ID varchar(64),
    DISCH_DEPT_NO varchar(32),
    DISCH_DEPT_NAME varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    PROCEDURE_ID varchar(64),
    PROCEDURE_AT TIMESTAMP,
    TREAT_MODE_ID varchar(64),
    TREAT_MODE_NO varchar(128),
    TREAT_MODE_NAME varchar(256),
    BSEED_TREAT_FLAG varchar(8),
    TPS_PLAN_NO varchar(64),
    TPS_PLAN_AT TIMESTAMP,
    TARGET_VOLUME_CM3 numeric(9,2),
    PRESCRIPTION_DOSE_GY numeric(9,2),
    SEED_ACTIVITY_MBQ numeric(9,2),
    POST_DOSIM_VERIFY_NO varchar(64),
    POST_DOSIM_VERIFY_AT TIMESTAMP,
    TUM_MAX_DIA_CM numeric(9,2),
    META_LES_CNT numeric(9,2),
    MAX_META_DIA_CM numeric(9,2),
    KPS_SCORE numeric(9,2),
    EXP_SURV_MON numeric(9,2),
    COMPLICATION_NO varchar(64),
    COMPL_OCCUR_TIME TIMESTAMP,
    CMPL_TYPE_NO varchar(64),
    CMPL_TYPE_NAME varchar(128),
    CMPL_FLAG varchar(8),
    LUNG_SOLI_TUM_FLAG varchar(8),
    SUPERF_TUM_FLAG varchar(8),
    BONE_ADJ_TUM_FLAG varchar(8),
    PELV_SOLI_TUM_FLAG varchar(8),
    ABD_ORG_TUM_FLAG varchar(8),
    INTRA_CRA_TUM_FLAG varchar(8),
    INTERV_OPER_FLAG varchar(8),
    INDIC_CORR_FLAG varchar(8),
    PRE_TPS_FIN_FLAG varchar(8),
    POST_DOSI_VERI_FIN_FLAG varchar(8),
    PUNC_MAIN_COMP_FLAG varchar(8),
    PUNC_INFECT_FLAG varchar(8),
    PUNC_BLEED_FLAG varchar(8),
    PUNC_PNEU_FLAG varchar(8),
    PUNC_NERVE_INJ_FLAG varchar(8),
    RAD_MAIN_COMP_FLAG varchar(8),
    RAD_SKIN_ULC_FLAG varchar(8),
    RAD_PNEU_FLAG varchar(8),
    RAD_MYEL_FLAG varchar(8),
    RAD_CYST_FLAG varchar(8),
    RAD_ENTER_FLAG varchar(8),
    RAD_BRAIN_NEC_FLAG varchar(8),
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

INSERT INTO tmp.tmp_rad_impl_qctag_surg_rpt_99_final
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
    PROCEDURE_ID,
    PROCEDURE_AT,
    TREAT_MODE_ID,
    TREAT_MODE_NO,
    TREAT_MODE_NAME,
    BSEED_TREAT_FLAG,
    TPS_PLAN_NO,
    TPS_PLAN_AT,
    TARGET_VOLUME_CM3,
    PRESCRIPTION_DOSE_GY,
    SEED_ACTIVITY_MBQ,
    POST_DOSIM_VERIFY_NO,
    POST_DOSIM_VERIFY_AT,
    TUM_MAX_DIA_CM,
    META_LES_CNT,
    MAX_META_DIA_CM,
    KPS_SCORE,
    EXP_SURV_MON,
    COMPLICATION_NO,
    COMPL_OCCUR_TIME,
    CMPL_TYPE_NO,
    CMPL_TYPE_NAME,
    CMPL_FLAG,
    LUNG_SOLI_TUM_FLAG,
    SUPERF_TUM_FLAG,
    BONE_ADJ_TUM_FLAG,
    PELV_SOLI_TUM_FLAG,
    ABD_ORG_TUM_FLAG,
    INTRA_CRA_TUM_FLAG,
    INTERV_OPER_FLAG,
    INDIC_CORR_FLAG,
    PRE_TPS_FIN_FLAG,
    POST_DOSI_VERI_FIN_FLAG,
    PUNC_MAIN_COMP_FLAG,
    PUNC_INFECT_FLAG,
    PUNC_BLEED_FLAG,
    PUNC_PNEU_FLAG,
    PUNC_NERVE_INJ_FLAG,
    RAD_MAIN_COMP_FLAG,
    RAD_SKIN_ULC_FLAG,
    RAD_PNEU_FLAG,
    RAD_MYEL_FLAG,
    RAD_CYST_FLAG,
    RAD_ENTER_FLAG,
    RAD_BRAIN_NEC_FLAG,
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
    COALESCE(p.PROCEDURE_AT, ie.first_admitted_to_ward_at) AS RECORD_AT, -- 记录时间
    ie.first_admitted_to_ward_at AS ADMIT_AT, -- 入院时间
    CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID, -- 入院科室ID
    adm_org.org_no AS ADMIT_DEPT_NO, -- 入院科室编号
    adm_org.org_name AS ADMIT_DEPT_NAME, -- 入院科室名称
    ie.discharged_from_hospital_at AS DISCHARGE_AT, -- 出院时间
    CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID, -- 出院科室ID
    cur_org.org_no AS DISCH_DEPT_NO, -- 出院科室编号
    cur_org.org_name AS DISCH_DEPT_NAME, -- 出院科室名称
    CAST(ie.discharged_from_hosp_by AS VARCHAR) AS ATTENDING_DOCTOR_ID, -- 主治医生ID
    att.employee_no AS ATTENDING_DOCTOR_NO, -- 主治医生编号
    att.employee_name AS ATTENDING_DOCTOR_NAME, -- 主治医生姓名
    pdx.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, -- 主要诊断编号
    pdx.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, -- 主要诊断名称
    p.PROCEDURE_ID AS PROCEDURE_ID, -- 治疗操作ID
    p.PROCEDURE_AT AS PROCEDURE_AT, -- 治疗执行时间
    p.TREAT_MODE_ID AS TREAT_MODE_ID, -- 治疗方式ID
    p.TREAT_MODE_NO AS TREAT_MODE_NO, -- 治疗方式编号
    p.TREAT_MODE_NAME AS TREAT_MODE_NAME, -- 治疗方式名称
    p.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG, -- 放射性粒子植入治疗标志
    emr.TPS_PLAN_NO AS TPS_PLAN_NO, -- TPS_PLAN_NO
    emr.TPS_PLAN_AT AS TPS_PLAN_AT, -- TPS_PLAN_AT
    emr.TARGET_VOLUME_CM3 AS TARGET_VOLUME_CM3, -- TARGET_VOLUME_CM3
    emr.PRESCRIPTION_DOSE_GY AS PRESCRIPTION_DOSE_GY, -- PRESCRIPTION_DOSE_GY
    emr.SEED_ACTIVITY_MBQ AS SEED_ACTIVITY_MBQ, -- SEED_ACTIVITY_MBQ
    emr.POST_DOSIM_VERIFY_NO AS POST_DOSIM_VERIFY_NO, -- POST_DOSIM_VERIFY_NO
    emr.POST_DOSIM_VERIFY_AT AS POST_DOSIM_VERIFY_AT, -- POST_DOSIM_VERIFY_AT
    emr.TUM_MAX_DIA_CM AS TUM_MAX_DIA_CM, -- TUM_MAX_DIA_CM
    emr.META_LES_CNT AS META_LES_CNT, -- META_LES_CNT
    emr.MAX_META_DIA_CM AS MAX_META_DIA_CM, -- MAX_META_DIA_CM
    emr.KPS_SCORE AS KPS_SCORE, -- KPS_SCORE
    emr.EXP_SURV_MON AS EXP_SURV_MON, -- EXP_SURV_MON
    cx.COMPLICATION_NO AS COMPLICATION_NO, -- COMPLICATION_NO
    cx.COMPL_OCCUR_TIME AS COMPL_OCCUR_TIME, -- COMPL_OCCUR_TIME
    cx.CMPL_TYPE_NO AS CMPL_TYPE_NO, -- CMPL_TYPE_NO
    cx.CMPL_TYPE_NAME AS CMPL_TYPE_NAME, -- CMPL_TYPE_NAME
    cx.CMPL_FLAG AS CMPL_FLAG, -- CMPL_FLAG
    pdx.LUNG_SOLI_TUM_FLAG AS LUNG_SOLI_TUM_FLAG, -- LUNG_SOLI_TUM_FLAG
    pdx.SUPERF_TUM_FLAG AS SUPERF_TUM_FLAG, -- SUPERF_TUM_FLAG
    pdx.BONE_ADJ_TUM_FLAG AS BONE_ADJ_TUM_FLAG, -- BONE_ADJ_TUM_FLAG
    pdx.PELV_SOLI_TUM_FLAG AS PELV_SOLI_TUM_FLAG, -- PELV_SOLI_TUM_FLAG
    pdx.ABD_ORG_TUM_FLAG AS ABD_ORG_TUM_FLAG, -- ABD_ORG_TUM_FLAG
    pdx.INTRA_CRA_TUM_FLAG AS INTRA_CRA_TUM_FLAG, -- INTRA_CRA_TUM_FLAG
    emr.INTERV_OPER_FLAG AS INTERV_OPER_FLAG, -- INTERV_OPER_FLAG
    emr.INDIC_CORR_FLAG AS INDIC_CORR_FLAG, -- INDIC_CORR_FLAG
    emr.PRE_TPS_FIN_FLAG AS PRE_TPS_FIN_FLAG, -- PRE_TPS_FIN_FLAG
    emr.POST_DOSI_VERI_FIN_FLAG AS POST_DOSI_VERI_FIN_FLAG, -- POST_DOSI_VERI_FIN_FLAG
    cx.PUNC_MAIN_COMP_FLAG AS PUNC_MAIN_COMP_FLAG, -- PUNC_MAIN_COMP_FLAG
    cx.PUNC_INFECT_FLAG AS PUNC_INFECT_FLAG, -- PUNC_INFECT_FLAG
    cx.PUNC_BLEED_FLAG AS PUNC_BLEED_FLAG, -- PUNC_BLEED_FLAG
    cx.PUNC_PNEU_FLAG AS PUNC_PNEU_FLAG, -- PUNC_PNEU_FLAG
    cx.PUNC_NERVE_INJ_FLAG AS PUNC_NERVE_INJ_FLAG, -- PUNC_NERVE_INJ_FLAG
    cx.RAD_MAIN_COMP_FLAG AS RAD_MAIN_COMP_FLAG, -- RAD_MAIN_COMP_FLAG
    cx.RAD_SKIN_ULC_FLAG AS RAD_SKIN_ULC_FLAG, -- RAD_SKIN_ULC_FLAG
    cx.RAD_PNEU_FLAG AS RAD_PNEU_FLAG, -- RAD_PNEU_FLAG
    cx.RAD_MYEL_FLAG AS RAD_MYEL_FLAG, -- RAD_MYEL_FLAG
    cx.RAD_CYST_FLAG AS RAD_CYST_FLAG, -- RAD_CYST_FLAG
    cx.RAD_ENTER_FLAG AS RAD_ENTER_FLAG, -- RAD_ENTER_FLAG
    cx.RAD_BRAIN_NEC_FLAG AS RAD_BRAIN_NEC_FLAG, -- RAD_BRAIN_NEC_FLAG
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS, -- 当前状态
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    m.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    m.SYS_SOID AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(ie.created_at, ie.lake_modified_at) AS CREATED_AT, -- 创建时间
    COALESCE(ie.modified_at, ie.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'ODS' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rad_impl_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_proc p
    ON m.ENCOUNTER_ID = p.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID AND m.SYS_SOID = p.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_pdx pdx
    ON m.ENCOUNTER_ID = pdx.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = pdx.HOSP_SCOPE_SOID AND m.SYS_SOID = pdx.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_emr emr
    ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID AND m.SYS_SOID = emr.SYS_SOID
LEFT JOIN tmp.tmp_rad_impl_qctag_surg_rpt_01_cx cx
    ON m.ENCOUNTER_ID = cx.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = cx.HOSP_SCOPE_SOID AND m.SYS_SOID = cx.SYS_SOID
LEFT JOIN ods_win60.organization adm_org ON ie.adm_dept_id = adm_org.org_id
LEFT JOIN ods_win60.organization cur_org ON ie.current_dept_id = cur_org.org_id
LEFT JOIN ods_win60.employee_info att ON ie.discharged_from_hosp_by = att.employee_id AND ie.hospital_soid = att.hospital_soid
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND m.HOSP_SCOPE_SOID IS NOT NULL
ORDER BY
    ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.RAD_IMPL_QCTAG_SURG_RPT t
USING tmp.tmp_rad_impl_qctag_surg_rpt_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.RAD_IMPL_QCTAG_SURG_RPT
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
    ADMIT_AT, -- 入院时间
    ADMIT_DEPT_ID, -- 入院科室ID
    ADMIT_DEPT_NO, -- 入院科室编号
    ADMIT_DEPT_NAME, -- 入院科室名称
    DISCHARGE_AT, -- 出院时间
    DISCH_DEPT_ID, -- 出院科室ID
    DISCH_DEPT_NO, -- 出院科室编号
    DISCH_DEPT_NAME, -- 出院科室名称
    ATTENDING_DOCTOR_ID, -- 主治医生ID
    ATTENDING_DOCTOR_NO, -- 主治医生编号
    ATTENDING_DOCTOR_NAME, -- 主治医生姓名
    PRIMARY_DIAG_NO, -- 主要诊断编号
    PRIMARY_DIAG_NAME, -- 主要诊断名称
    PROCEDURE_ID, -- 治疗操作ID
    PROCEDURE_AT, -- 治疗执行时间
    TREAT_MODE_ID, -- 治疗方式ID
    TREAT_MODE_NO, -- 治疗方式编号
    TREAT_MODE_NAME, -- 治疗方式名称
    BSEED_TREAT_FLAG, -- 放射性粒子植入治疗标志
    TPS_PLAN_NO, -- TPS_PLAN_NO
    TPS_PLAN_AT, -- TPS_PLAN_AT
    TARGET_VOLUME_CM3, -- TARGET_VOLUME_CM3
    PRESCRIPTION_DOSE_GY, -- PRESCRIPTION_DOSE_GY
    SEED_ACTIVITY_MBQ, -- SEED_ACTIVITY_MBQ
    POST_DOSIM_VERIFY_NO, -- POST_DOSIM_VERIFY_NO
    POST_DOSIM_VERIFY_AT, -- POST_DOSIM_VERIFY_AT
    TUM_MAX_DIA_CM, -- TUM_MAX_DIA_CM
    META_LES_CNT, -- META_LES_CNT
    MAX_META_DIA_CM, -- MAX_META_DIA_CM
    KPS_SCORE, -- KPS_SCORE
    EXP_SURV_MON, -- EXP_SURV_MON
    COMPLICATION_NO, -- COMPLICATION_NO
    COMPL_OCCUR_TIME, -- COMPL_OCCUR_TIME
    CMPL_TYPE_NO, -- CMPL_TYPE_NO
    CMPL_TYPE_NAME, -- CMPL_TYPE_NAME
    CMPL_FLAG, -- CMPL_FLAG
    LUNG_SOLI_TUM_FLAG, -- LUNG_SOLI_TUM_FLAG
    SUPERF_TUM_FLAG, -- SUPERF_TUM_FLAG
    BONE_ADJ_TUM_FLAG, -- BONE_ADJ_TUM_FLAG
    PELV_SOLI_TUM_FLAG, -- PELV_SOLI_TUM_FLAG
    ABD_ORG_TUM_FLAG, -- ABD_ORG_TUM_FLAG
    INTRA_CRA_TUM_FLAG, -- INTRA_CRA_TUM_FLAG
    INTERV_OPER_FLAG, -- INTERV_OPER_FLAG
    INDIC_CORR_FLAG, -- INDIC_CORR_FLAG
    PRE_TPS_FIN_FLAG, -- PRE_TPS_FIN_FLAG
    POST_DOSI_VERI_FIN_FLAG, -- POST_DOSI_VERI_FIN_FLAG
    PUNC_MAIN_COMP_FLAG, -- PUNC_MAIN_COMP_FLAG
    PUNC_INFECT_FLAG, -- PUNC_INFECT_FLAG
    PUNC_BLEED_FLAG, -- PUNC_BLEED_FLAG
    PUNC_PNEU_FLAG, -- PUNC_PNEU_FLAG
    PUNC_NERVE_INJ_FLAG, -- PUNC_NERVE_INJ_FLAG
    RAD_MAIN_COMP_FLAG, -- RAD_MAIN_COMP_FLAG
    RAD_SKIN_ULC_FLAG, -- RAD_SKIN_ULC_FLAG
    RAD_PNEU_FLAG, -- RAD_PNEU_FLAG
    RAD_MYEL_FLAG, -- RAD_MYEL_FLAG
    RAD_CYST_FLAG, -- RAD_CYST_FLAG
    RAD_ENTER_FLAG, -- RAD_ENTER_FLAG
    RAD_BRAIN_NEC_FLAG, -- RAD_BRAIN_NEC_FLAG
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
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID, -- 入院科室ID
    f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO, -- 入院科室编号
    f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME, -- 入院科室名称
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.DISCH_DEPT_ID AS DISCH_DEPT_ID, -- 出院科室ID
    f.DISCH_DEPT_NO AS DISCH_DEPT_NO, -- 出院科室编号
    f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME, -- 出院科室名称
    f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, -- 主治医生ID
    f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, -- 主治医生编号
    f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, -- 主治医生姓名
    f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, -- 主要诊断编号
    f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, -- 主要诊断名称
    f.PROCEDURE_ID AS PROCEDURE_ID, -- 治疗操作ID
    f.PROCEDURE_AT AS PROCEDURE_AT, -- 治疗执行时间
    f.TREAT_MODE_ID AS TREAT_MODE_ID, -- 治疗方式ID
    f.TREAT_MODE_NO AS TREAT_MODE_NO, -- 治疗方式编号
    f.TREAT_MODE_NAME AS TREAT_MODE_NAME, -- 治疗方式名称
    f.BSEED_TREAT_FLAG AS BSEED_TREAT_FLAG, -- 放射性粒子植入治疗标志
    f.TPS_PLAN_NO AS TPS_PLAN_NO, -- TPS_PLAN_NO
    f.TPS_PLAN_AT AS TPS_PLAN_AT, -- TPS_PLAN_AT
    f.TARGET_VOLUME_CM3 AS TARGET_VOLUME_CM3, -- TARGET_VOLUME_CM3
    f.PRESCRIPTION_DOSE_GY AS PRESCRIPTION_DOSE_GY, -- PRESCRIPTION_DOSE_GY
    f.SEED_ACTIVITY_MBQ AS SEED_ACTIVITY_MBQ, -- SEED_ACTIVITY_MBQ
    f.POST_DOSIM_VERIFY_NO AS POST_DOSIM_VERIFY_NO, -- POST_DOSIM_VERIFY_NO
    f.POST_DOSIM_VERIFY_AT AS POST_DOSIM_VERIFY_AT, -- POST_DOSIM_VERIFY_AT
    f.TUM_MAX_DIA_CM AS TUM_MAX_DIA_CM, -- TUM_MAX_DIA_CM
    f.META_LES_CNT AS META_LES_CNT, -- META_LES_CNT
    f.MAX_META_DIA_CM AS MAX_META_DIA_CM, -- MAX_META_DIA_CM
    f.KPS_SCORE AS KPS_SCORE, -- KPS_SCORE
    f.EXP_SURV_MON AS EXP_SURV_MON, -- EXP_SURV_MON
    f.COMPLICATION_NO AS COMPLICATION_NO, -- COMPLICATION_NO
    f.COMPL_OCCUR_TIME AS COMPL_OCCUR_TIME, -- COMPL_OCCUR_TIME
    f.CMPL_TYPE_NO AS CMPL_TYPE_NO, -- CMPL_TYPE_NO
    f.CMPL_TYPE_NAME AS CMPL_TYPE_NAME, -- CMPL_TYPE_NAME
    f.CMPL_FLAG AS CMPL_FLAG, -- CMPL_FLAG
    f.LUNG_SOLI_TUM_FLAG AS LUNG_SOLI_TUM_FLAG, -- LUNG_SOLI_TUM_FLAG
    f.SUPERF_TUM_FLAG AS SUPERF_TUM_FLAG, -- SUPERF_TUM_FLAG
    f.BONE_ADJ_TUM_FLAG AS BONE_ADJ_TUM_FLAG, -- BONE_ADJ_TUM_FLAG
    f.PELV_SOLI_TUM_FLAG AS PELV_SOLI_TUM_FLAG, -- PELV_SOLI_TUM_FLAG
    f.ABD_ORG_TUM_FLAG AS ABD_ORG_TUM_FLAG, -- ABD_ORG_TUM_FLAG
    f.INTRA_CRA_TUM_FLAG AS INTRA_CRA_TUM_FLAG, -- INTRA_CRA_TUM_FLAG
    f.INTERV_OPER_FLAG AS INTERV_OPER_FLAG, -- INTERV_OPER_FLAG
    f.INDIC_CORR_FLAG AS INDIC_CORR_FLAG, -- INDIC_CORR_FLAG
    f.PRE_TPS_FIN_FLAG AS PRE_TPS_FIN_FLAG, -- PRE_TPS_FIN_FLAG
    f.POST_DOSI_VERI_FIN_FLAG AS POST_DOSI_VERI_FIN_FLAG, -- POST_DOSI_VERI_FIN_FLAG
    f.PUNC_MAIN_COMP_FLAG AS PUNC_MAIN_COMP_FLAG, -- PUNC_MAIN_COMP_FLAG
    f.PUNC_INFECT_FLAG AS PUNC_INFECT_FLAG, -- PUNC_INFECT_FLAG
    f.PUNC_BLEED_FLAG AS PUNC_BLEED_FLAG, -- PUNC_BLEED_FLAG
    f.PUNC_PNEU_FLAG AS PUNC_PNEU_FLAG, -- PUNC_PNEU_FLAG
    f.PUNC_NERVE_INJ_FLAG AS PUNC_NERVE_INJ_FLAG, -- PUNC_NERVE_INJ_FLAG
    f.RAD_MAIN_COMP_FLAG AS RAD_MAIN_COMP_FLAG, -- RAD_MAIN_COMP_FLAG
    f.RAD_SKIN_ULC_FLAG AS RAD_SKIN_ULC_FLAG, -- RAD_SKIN_ULC_FLAG
    f.RAD_PNEU_FLAG AS RAD_PNEU_FLAG, -- RAD_PNEU_FLAG
    f.RAD_MYEL_FLAG AS RAD_MYEL_FLAG, -- RAD_MYEL_FLAG
    f.RAD_CYST_FLAG AS RAD_CYST_FLAG, -- RAD_CYST_FLAG
    f.RAD_ENTER_FLAG AS RAD_ENTER_FLAG, -- RAD_ENTER_FLAG
    f.RAD_BRAIN_NEC_FLAG AS RAD_BRAIN_NEC_FLAG, -- RAD_BRAIN_NEC_FLAG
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
FROM tmp.tmp_rad_impl_qctag_surg_rpt_99_final f
;

