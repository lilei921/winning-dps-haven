-- ============================================================
-- LUTX_QCTAG_FU_PLAN 抽取脚本
-- 专业: 肺脏移植技术
-- 目标表: public.LUTX_QCTAG_FU_PLAN (肺脏移植技术_术后随访计划)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- FIELD_GAPS: FU_ENC_* uses followup record_code proxy
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_fu_plan_main;

CREATE TABLE tmp.tmp_lutx_qctag_fu_plan_main
(
    ENCOUNTER_ID varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_lutx_qctag_fu_plan_main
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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(isp.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND isp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(et.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND et.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(et.lake_del_flag, 0) = 0 AND COALESCE(er.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND er.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(ll.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(ll.lake_del_flag, 0) = 0 AND COALESCE(lr.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_lutx_qctag_fu_plan_main_key
ON tmp.tmp_lutx_qctag_fu_plan_main
(
    ENCOUNTER_ID,
    source_encounter_id,
    source_hospital_soid,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_fu_plan_01_surg;

CREATE TABLE tmp.tmp_lutx_qctag_fu_plan_01_surg
(
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    SURG_EXEC_ID varchar(64),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURGERY_FLAG varchar(8),
    LUTX_SURGERY_FLAG varchar(8)
);

INSERT INTO tmp.tmp_lutx_qctag_fu_plan_01_surg
(
    ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID,
    SURG_EXEC_ID, SURG_START_AT, SURG_END_AT,
    SURG_OPRT_CODE, SURG_OPRT_NO, SURG_OPRT_NAME,
    SURGERY_FLAG, LUTX_SURGERY_FLAG
)
SELECT DISTINCT ON (m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID)
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(isp.cli_order_item_id, surg.clibasic_surg_enc_info_id, oi.cli_order_item_id) AS VARCHAR) AS SURG_EXEC_ID,
    COALESCE(isp.surgery_start_at, surg.surgery_start_at, o.start_at) AS SURG_START_AT,
    COALESCE(isp.surgery_end_at, surg.surgery_end_at, isp.surgery_start_at, surg.surgery_start_at, o.start_at) AS SURG_END_AT,
    CAST(COALESCE(isp.surgery_level_code, surg.surgery_level_code) AS VARCHAR) AS SURG_OPRT_CODE,
    COALESCE(oi.cs_no, surg.surgery_no) AS SURG_OPRT_NO,
    COALESCE(oi.order_item_content, surg.surgery_name) AS SURG_OPRT_NAME,
    CASE WHEN isp.cli_order_item_id IS NOT NULL OR surg.clibasic_surg_enc_info_id IS NOT NULL OR oi.cli_order_item_id IS NOT NULL THEN '98175' ELSE '98176' END AS SURGERY_FLAG,
    CASE WHEN (REPLACE(COALESCE(surg.surgery_no, ''), '.', '') IN ('3350', '3351', '3352') OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no, oi.cs_no, ''), '.', '') IN ('3350', '3351', '3352') OR (LOWER(COALESCE(surg.surgery_name, '') || ' ' || COALESCE(surg.surgery_no, '')) ~ '(肺移植|肺脏移植|单侧肺|双侧肺)' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(肺移植|肺脏移植|单侧肺|双侧肺)')) THEN '98175' ELSE '98176' END AS LUTX_SURGERY_FLAG
FROM tmp.tmp_lutx_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
    ON ie.encounter_id = isp.encounter_id AND ie.hospital_soid = isp.hospital_soid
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
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND (isp.cli_order_item_id IS NULL OR COALESCE(isp.lake_del_flag, 0) = 0)
    AND (surg.clibasic_surg_enc_info_id IS NULL OR COALESCE(surg.lake_del_flag, 0) = 0)
    AND (oi.cli_order_item_id IS NULL OR COALESCE(oi.lake_del_flag, 0) = 0)
    AND (o.cli_order_id IS NULL OR COALESCE(o.lake_del_flag, 0) = 0)
    AND (REPLACE(COALESCE(surg.surgery_no, ''), '.', '') IN ('3350', '3351', '3352') OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no, oi.cs_no, ''), '.', '') IN ('3350', '3351', '3352') OR (LOWER(COALESCE(surg.surgery_name, '') || ' ' || COALESCE(surg.surgery_no, '')) ~ '(肺移植|肺脏移植|单侧肺|双侧肺)' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(肺移植|肺脏移植|单侧肺|双侧肺)'))
ORDER BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID,
    COALESCE(isp.surgery_end_at, surg.surgery_end_at, isp.surgery_start_at, surg.surgery_start_at, o.start_at) DESC NULLS LAST
;

DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_fu_plan_01_plan;

CREATE TABLE tmp.tmp_lutx_qctag_fu_plan_01_plan
(
    ENCOUNTER_ID varchar(64), HOSP_SCOPE_SOID varchar(64), SYS_SOID varchar(64),
    FU_PLAN_AT timestamp, FU_PLAN_ID varchar(128),
    FU_PLAN_STATUS_NO varchar(64), FU_PLAN_STATUS_NAME varchar(128),
    DEATH_FLAG varchar(8), DEATH_AT timestamp,
    FU_WIN_6M_FLAG varchar(8), FU_ENC_6M_ID varchar(64), FOLLOWUP_6M_AT timestamp,
    FU_WIN_1Y_FLAG varchar(8), FU_ENC_1Y_ID varchar(64), FOLLOWUP_1Y_AT timestamp,
    FU_WIN_3Y_FLAG varchar(8), FU_ENC_3Y_ID varchar(64), FOLLOWUP_3Y_AT timestamp,
    FU_WIN_5Y_FLAG varchar(8), FU_ENC_5Y_ID varchar(64), FOLLOWUP_5Y_AT timestamp,
    FU_WIN_10Y_FLAG varchar(8), FU_ENC_10Y_ID varchar(64), FOLLOWUP_10Y_AT timestamp
);

INSERT INTO tmp.tmp_lutx_qctag_fu_plan_01_plan
(
    ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID, FU_PLAN_AT, FU_PLAN_ID,
    FU_PLAN_STATUS_NO, FU_PLAN_STATUS_NAME, DEATH_FLAG, DEATH_AT,
    FU_WIN_6M_FLAG, FU_ENC_6M_ID, FOLLOWUP_6M_AT,
    FU_WIN_1Y_FLAG, FU_ENC_1Y_ID, FOLLOWUP_1Y_AT,
    FU_WIN_3Y_FLAG, FU_ENC_3Y_ID, FOLLOWUP_3Y_AT,
    FU_WIN_5Y_FLAG, FU_ENC_5Y_ID, FOLLOWUP_5Y_AT,
    FU_WIN_10Y_FLAG, FU_ENC_10Y_ID, FOLLOWUP_10Y_AT
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.SYS_SOID AS SYS_SOID,
    MIN(COALESCE(pp.visit_date::TIMESTAMP, pp.create_time)) AS FU_PLAN_AT,
    MAX(pp.plan_patient_code) AS FU_PLAN_ID,
    MAX(CAST(COALESCE(pp.exec_status, pp.visit_status) AS VARCHAR)) AS FU_PLAN_STATUS_NO,
    MAX(COALESCE(pp.plan_name, sp.plan_name)) AS FU_PLAN_STATUS_NAME,
    CASE WHEN MAX(CASE WHEN ie.discharge_outcome_code IN (136571, 64594) THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DEATH_FLAG,
    MAX(CASE WHEN ie.discharge_outcome_code IN (136571, 64594) THEN ie.discharged_from_hospital_at END) AS DEATH_AT,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '180 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS FU_WIN_6M_FLAG,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '165 days' AND s.SURG_END_AT + INTERVAL '195 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_6M_ID,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '165 days' AND s.SURG_END_AT + INTERVAL '195 days' THEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) END) AS FOLLOWUP_6M_AT,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '365 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS FU_WIN_1Y_FLAG,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '335 days' AND s.SURG_END_AT + INTERVAL '395 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_1Y_ID,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '335 days' AND s.SURG_END_AT + INTERVAL '395 days' THEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) END) AS FOLLOWUP_1Y_AT,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1095 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS FU_WIN_3Y_FLAG,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1065 days' AND s.SURG_END_AT + INTERVAL '1185 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_3Y_ID,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1065 days' AND s.SURG_END_AT + INTERVAL '1185 days' THEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) END) AS FOLLOWUP_3Y_AT,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1825 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS FU_WIN_5Y_FLAG,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1785 days' AND s.SURG_END_AT + INTERVAL '1905 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_5Y_ID,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1785 days' AND s.SURG_END_AT + INTERVAL '1905 days' THEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) END) AS FOLLOWUP_5Y_AT,
    CASE WHEN MAX(CASE WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '3650 days' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS FU_WIN_10Y_FLAG,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '3585 days' AND s.SURG_END_AT + INTERVAL '3905 days' THEN COALESCE(vr.record_code, pp.plan_patient_code) END) AS FU_ENC_10Y_ID,
    MAX(CASE WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '3585 days' AND s.SURG_END_AT + INTERVAL '3905 days' THEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) END) AS FOLLOWUP_10Y_AT
FROM tmp.tmp_lutx_qctag_fu_plan_main m
INNER JOIN tmp.tmp_lutx_qctag_fu_plan_01_surg s
    ON m.ENCOUNTER_ID = s.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND COALESCE(pp.lake_del_flag, pp.is_delete, 0) = 0
    AND (vr.id IS NULL OR COALESCE(vr.lake_del_flag, vr.is_delete, 0) = 0)
    AND (sp.id IS NULL OR COALESCE(sp.lake_del_flag, sp.is_delete, 0) = 0)
GROUP BY m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_fu_plan_99_final;

CREATE TABLE tmp.tmp_lutx_qctag_fu_plan_99_final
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
    SURG_END_AT TIMESTAMP,
    FU_PLAN_AT TIMESTAMP,
    FU_PLAN_ID varchar(128),
    FU_PLAN_STATUS_NO varchar(64),
    FU_PLAN_STATUS_NAME varchar(128),
    LUTX_SURGERY_FLAG varchar(8),
    DEATH_FLAG varchar(8),
    DEATH_AT TIMESTAMP,
    FU_WIN_6M_FLAG varchar(8),
    FU_ENC_6M_ID varchar(64),
    FOLLOWUP_6M_AT TIMESTAMP,
    FU_WIN_1Y_FLAG varchar(8),
    FU_ENC_1Y_ID varchar(64),
    FOLLOWUP_1Y_AT TIMESTAMP,
    FU_WIN_3Y_FLAG varchar(8),
    FU_ENC_3Y_ID varchar(64),
    FOLLOWUP_3Y_AT TIMESTAMP,
    FU_WIN_5Y_FLAG varchar(8),
    FU_ENC_5Y_ID varchar(64),
    FOLLOWUP_5Y_AT TIMESTAMP,
    FU_WIN_10Y_FLAG varchar(8),
    FU_ENC_10Y_ID varchar(64),
    FOLLOWUP_10Y_AT TIMESTAMP,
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

INSERT INTO tmp.tmp_lutx_qctag_fu_plan_99_final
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
    LUTX_SURGERY_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    FU_WIN_6M_FLAG,
    FU_ENC_6M_ID,
    FOLLOWUP_6M_AT,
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
    s.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    pl.FU_PLAN_AT AS FU_PLAN_AT, -- 随访计划时间
    pl.FU_PLAN_ID AS FU_PLAN_ID, -- 随访计划ID
    pl.FU_PLAN_STATUS_NO AS FU_PLAN_STATUS_NO, -- 随访计划状态编号
    pl.FU_PLAN_STATUS_NAME AS FU_PLAN_STATUS_NAME, -- 随访计划状态名称
    s.LUTX_SURGERY_FLAG AS LUTX_SURGERY_FLAG, -- 肺脏移植手术标志
    pl.DEATH_FLAG AS DEATH_FLAG, -- 死亡标志
    pl.DEATH_AT AS DEATH_AT, -- 死亡时间
    pl.FU_WIN_6M_FLAG AS FU_WIN_6M_FLAG, -- 术后6月随访窗口标志
    pl.FU_ENC_6M_ID AS FU_ENC_6M_ID, -- 术后6月随访就诊ID
    pl.FOLLOWUP_6M_AT AS FOLLOWUP_6M_AT, -- 术后6月随访时间
    pl.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG, -- 术后1年随访窗口标志
    pl.FU_ENC_1Y_ID AS FU_ENC_1Y_ID, -- 术后1年随访就诊ID
    pl.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT, -- 术后1年随访时间
    pl.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG, -- 术后3年随访窗口标志
    pl.FU_ENC_3Y_ID AS FU_ENC_3Y_ID, -- 术后3年随访就诊ID
    pl.FOLLOWUP_3Y_AT AS FOLLOWUP_3Y_AT, -- 术后3年随访时间
    pl.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG, -- 术后5年随访窗口标志
    pl.FU_ENC_5Y_ID AS FU_ENC_5Y_ID, -- 术后5年随访就诊ID
    pl.FOLLOWUP_5Y_AT AS FOLLOWUP_5Y_AT, -- 术后5年随访时间
    pl.FU_WIN_10Y_FLAG AS FU_WIN_10Y_FLAG, -- 术后10年随访窗口标志
    pl.FU_ENC_10Y_ID AS FU_ENC_10Y_ID, -- 术后10年随访就诊ID
    pl.FOLLOWUP_10Y_AT AS FOLLOWUP_10Y_AT, -- 术后10年随访时间
    CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS, -- 当前状态
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    m.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    m.SYS_SOID AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(ie.created_at, ie.lake_modified_at) AS CREATED_AT, -- 创建时间
    COALESCE(pl.FOLLOWUP_1Y_AT, pl.FU_PLAN_AT, ie.modified_at, ie.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'ODS' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_lutx_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_lutx_qctag_fu_plan_01_surg s
    ON m.ENCOUNTER_ID = s.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN tmp.tmp_lutx_qctag_fu_plan_01_plan pl
    ON m.ENCOUNTER_ID = pl.ENCOUNTER_ID AND m.HOSP_SCOPE_SOID = pl.HOSP_SCOPE_SOID AND m.SYS_SOID = pl.SYS_SOID
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND s.LUTX_SURGERY_FLAG = '98175'
ORDER BY
    ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.LUTX_QCTAG_FU_PLAN t
USING tmp.tmp_lutx_qctag_fu_plan_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.LUTX_QCTAG_FU_PLAN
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
    SURG_END_AT, -- 手术结束时间
    FU_PLAN_AT, -- 随访计划时间
    FU_PLAN_ID, -- 随访计划ID
    FU_PLAN_STATUS_NO, -- 随访计划状态编号
    FU_PLAN_STATUS_NAME, -- 随访计划状态名称
    LUTX_SURGERY_FLAG, -- 肺脏移植手术标志
    DEATH_FLAG, -- 死亡标志
    DEATH_AT, -- 死亡时间
    FU_WIN_6M_FLAG, -- 术后6月随访窗口标志
    FU_ENC_6M_ID, -- 术后6月随访就诊ID
    FOLLOWUP_6M_AT, -- 术后6月随访时间
    FU_WIN_1Y_FLAG, -- 术后1年随访窗口标志
    FU_ENC_1Y_ID, -- 术后1年随访就诊ID
    FOLLOWUP_1Y_AT, -- 术后1年随访时间
    FU_WIN_3Y_FLAG, -- 术后3年随访窗口标志
    FU_ENC_3Y_ID, -- 术后3年随访就诊ID
    FOLLOWUP_3Y_AT, -- 术后3年随访时间
    FU_WIN_5Y_FLAG, -- 术后5年随访窗口标志
    FU_ENC_5Y_ID, -- 术后5年随访就诊ID
    FOLLOWUP_5Y_AT, -- 术后5年随访时间
    FU_WIN_10Y_FLAG, -- 术后10年随访窗口标志
    FU_ENC_10Y_ID, -- 术后10年随访就诊ID
    FOLLOWUP_10Y_AT, -- 术后10年随访时间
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
    f.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    f.FU_PLAN_AT AS FU_PLAN_AT, -- 随访计划时间
    f.FU_PLAN_ID AS FU_PLAN_ID, -- 随访计划ID
    f.FU_PLAN_STATUS_NO AS FU_PLAN_STATUS_NO, -- 随访计划状态编号
    f.FU_PLAN_STATUS_NAME AS FU_PLAN_STATUS_NAME, -- 随访计划状态名称
    f.LUTX_SURGERY_FLAG AS LUTX_SURGERY_FLAG, -- 肺脏移植手术标志
    f.DEATH_FLAG AS DEATH_FLAG, -- 死亡标志
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.FU_WIN_6M_FLAG AS FU_WIN_6M_FLAG, -- 术后6月随访窗口标志
    f.FU_ENC_6M_ID AS FU_ENC_6M_ID, -- 术后6月随访就诊ID
    f.FOLLOWUP_6M_AT AS FOLLOWUP_6M_AT, -- 术后6月随访时间
    f.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG, -- 术后1年随访窗口标志
    f.FU_ENC_1Y_ID AS FU_ENC_1Y_ID, -- 术后1年随访就诊ID
    f.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT, -- 术后1年随访时间
    f.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG, -- 术后3年随访窗口标志
    f.FU_ENC_3Y_ID AS FU_ENC_3Y_ID, -- 术后3年随访就诊ID
    f.FOLLOWUP_3Y_AT AS FOLLOWUP_3Y_AT, -- 术后3年随访时间
    f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG, -- 术后5年随访窗口标志
    f.FU_ENC_5Y_ID AS FU_ENC_5Y_ID, -- 术后5年随访就诊ID
    f.FOLLOWUP_5Y_AT AS FOLLOWUP_5Y_AT, -- 术后5年随访时间
    f.FU_WIN_10Y_FLAG AS FU_WIN_10Y_FLAG, -- 术后10年随访窗口标志
    f.FU_ENC_10Y_ID AS FU_ENC_10Y_ID, -- 术后10年随访就诊ID
    f.FOLLOWUP_10Y_AT AS FOLLOWUP_10Y_AT, -- 术后10年随访时间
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
FROM tmp.tmp_lutx_qctag_fu_plan_99_final f
;

