-- BDI_QCTAG_INP_ENC
-- 脑损伤专项住院就诊记录质量标签抽取
-- 源库：HOSPITAL_HDW_GA2601.ods
-- 目标库：HOSPITAL_HDW_GA2601.public
-- 增量字段：所有参与 ODS 表 lake_modified_at
-- 主临时表：仅捕获后续业务逻辑实际使用的 ODS 表，多表关联已拆分 UNION
-- flag 字段值域：98175=是，98176=否
DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_main;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_main
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    target_encounter_id VARCHAR(64),
    target_person_id VARCHAR(64),
    target_hospital_soid VARCHAR(64),
    target_hosp_scope_soid VARCHAR(64),
    target_sys_soid VARCHAR(64)
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_main
(
    encounter_id,
    person_id,
    hospital_soid,
    target_encounter_id,
    target_person_id,
    target_hospital_soid,
    target_hosp_scope_soid,
    target_sys_soid
)
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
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
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_section_data_element de
    ON es.inp_emr_set_id = de.inp_emr_set_id
    AND es.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_health_condition vs
    ON ie.encounter_id = vs.encounter_id
    AND ie.hospital_soid = vs.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    vs.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    (
        pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
UNION
SELECT DISTINCT
    ie.encounter_id,
    ie.person_id,
    ie.hospital_soid,
    ie.encounter_id::VARCHAR AS target_encounter_id,
    ie.person_id::VARCHAR AS target_person_id,
    CAST(hos.id AS VARCHAR) AS target_hospital_soid,
    CAST(org.id AS VARCHAR) AS target_hosp_scope_soid,
    'WIN60' AS target_sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.employee_info emp
    ON ie.discharged_from_hosp_by = emp.employee_id
    AND ie.hospital_soid = emp.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_main_key
ON tmp.tmp_bdi_qctag_inp_enc_main
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_01_base;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_01_base
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    target_encounter_id VARCHAR(64),
    target_person_id VARCHAR(64),
    target_hospital_soid VARCHAR(64),
    target_hosp_scope_soid VARCHAR(64),
    target_sys_soid VARCHAR(64),
    encounter_type_code VARCHAR(64),
    encounter_type_no VARCHAR(64),
    encounter_type_name VARCHAR(128),
    full_name VARCHAR(128),
    birth_date DATE,
    admitted_at TIMESTAMP,
    discharged_at TIMESTAMP,
    stat_date DATE,
    dept_id VARCHAR(64),
    dept_no VARCHAR(32),
    dept_name VARCHAR(64),
    atnd_doc_id VARCHAR(64),
    atnd_doc_no VARCHAR(64),
    atnd_doc_name VARCHAR(128),
    discharge_outcome_code VARCHAR(64),
    discharge_outcome_no VARCHAR(64),
    discharge_outcome_name VARCHAR(128),
    hospital_area_id VARCHAR(64),
    hospital_area_no VARCHAR(64),
    hospital_soid_text VARCHAR(64),
    is_del SMALLINT,
    source_table_created_at VARCHAR(64)
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_01_base
(
    encounter_id,
    person_id,
    hospital_soid,
    target_encounter_id,
    target_person_id,
    target_hospital_soid,
    target_hosp_scope_soid,
    target_sys_soid,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    full_name,
    birth_date,
    admitted_at,
    discharged_at,
    stat_date,
    dept_id,
    dept_no,
    dept_name,
    atnd_doc_id,
    atnd_doc_no,
    atnd_doc_name,
    discharge_outcome_code,
    discharge_outcome_no,
    discharge_outcome_name,
    hospital_area_id,
    hospital_area_no,
    hospital_soid_text,
    is_del,
    source_table_created_at
)
SELECT
    x.encounter_id,
    x.person_id,
    x.hospital_soid,
    x.target_encounter_id,
    x.target_person_id,
    x.target_hospital_soid,
    x.target_hosp_scope_soid,
    x.target_sys_soid,
    x.encounter_type_code,
    x.encounter_type_no,
    x.encounter_type_name,
    x.full_name,
    x.birth_date,
    x.admitted_at,
    x.discharged_at,
    x.stat_date,
    x.dept_id,
    x.dept_no,
    x.dept_name,
    x.atnd_doc_id,
    x.atnd_doc_no,
    x.atnd_doc_name,
    x.discharge_outcome_code,
    x.discharge_outcome_no,
    x.discharge_outcome_name,
    x.hospital_area_id,
    x.hospital_area_no,
    x.hospital_soid_text,
    x.is_del,
    x.source_table_created_at
FROM
(
    SELECT
        ie.encounter_id,
        ie.person_id,
        ie.hospital_soid,
        m.target_encounter_id,
        m.target_person_id,
        m.target_hospital_soid,
        m.target_hosp_scope_soid,
        m.target_sys_soid,
        ie.encounter_type_code::VARCHAR(64) AS encounter_type_code,
        enc_type_vs.value_no::VARCHAR(64) AS encounter_type_no,
        enc_type_vs.value_desc::VARCHAR(128) AS encounter_type_name,
        ie.full_name::VARCHAR(128) AS full_name,
        ie.birth_date::DATE AS birth_date,
        ie.first_admitted_to_ward_at AS admitted_at,
        ie.discharged_from_hospital_at AS discharged_at,
        ie.discharged_from_hospital_at::DATE AS stat_date,
        ie.current_dept_id::VARCHAR(64) AS dept_id,
        ie.current_dept_no::VARCHAR(32) AS dept_no,
        ie.current_dept_name::VARCHAR(64) AS dept_name,
        ie.discharged_from_hosp_by::VARCHAR(64) AS atnd_doc_id,
        emp.employee_no::VARCHAR(64) AS atnd_doc_no,
        emp.employee_name::VARCHAR(128) AS atnd_doc_name,
        ie.discharge_outcome_code::VARCHAR(64) AS discharge_outcome_code,
        CASE ie.discharge_outcome_code
            WHEN 64592 THEN '1'
            WHEN 64593 THEN '2'
            WHEN 64594 THEN '3'
            WHEN 136570 THEN '4'
            WHEN 136571 THEN '5'
            WHEN 136572 THEN '9'
            ELSE ie.discharge_outcome_code::VARCHAR
        END AS discharge_outcome_no,
        CASE ie.discharge_outcome_code
            WHEN 64592 THEN '治愈'
            WHEN 64593 THEN '好转'
            WHEN 64594 THEN '稳定'
            WHEN 136570 THEN '恶化'
            WHEN 136571 THEN '死亡'
            WHEN 136572 THEN '其他'
            ELSE ie.discharge_outcome_code::VARCHAR
        END AS discharge_outcome_name,
        COALESCE(ie.source_hospital_area_id, ie.hospital_soid)::VARCHAR(64) AS hospital_area_id,
        COALESCE(ie.source_hospital_area_id, ie.hospital_soid)::VARCHAR(64) AS hospital_area_no,
        ie.hospital_soid::VARCHAR(64) AS hospital_soid_text,
        COALESCE(ie.is_del, ie.lake_del_flag, 0)::SMALLINT AS is_del,
        TO_CHAR(ie.created_at, 'YYYY-MM-DD HH24:MI:SS') AS source_table_created_at,
        ROW_NUMBER() OVER (
            PARTITION BY ie.encounter_id, ie.hospital_soid
            ORDER BY ie.lake_modified_at DESC NULLS LAST,
                     ie.modified_at DESC NULLS LAST,
                     ie.created_at DESC NULLS LAST
        ) AS rn
    FROM tmp.tmp_bdi_qctag_inp_enc_main m
    INNER JOIN ods_win60.inpatient_encounter ie
        ON m.encounter_id = ie.encounter_id
        AND m.hospital_soid = ie.hospital_soid
    LEFT JOIN ods_win60.employee_info emp
        ON ie.discharged_from_hosp_by = emp.employee_id
        AND ie.hospital_soid = emp.hospital_soid
    LEFT JOIN public.value_set enc_type_vs
        ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
    WHERE
        COALESCE(ie.is_del, 0) = 0
) x
WHERE
    x.rn = 1
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_01_key
ON tmp.tmp_bdi_qctag_inp_enc_01_base
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_02_dx;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_02_dx
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    main_dx_code VARCHAR(64),
    main_dx_no VARCHAR(64),
    main_dx_name VARCHAR(256),
    sich_flag SMALLINT,
    tbi_flag SMALLINT,
    ci_flag SMALLINT,
    aci_first_diag_flag SMALLINT
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_02_dx
(
    encounter_id,
    person_id,
    hospital_soid,
    main_dx_code,
    main_dx_no,
    main_dx_name,
    sich_flag,
    tbi_flag,
    ci_flag,
    aci_first_diag_flag
)
SELECT
    x.encounter_id,
    x.person_id,
    x.hospital_soid,
    x.main_dx_code,
    x.main_dx_no,
    x.main_dx_name,
    CASE
        WHEN UPPER(COALESCE(x.main_dx_no, '')) LIKE 'I61%' THEN 1
        ELSE 0
    END AS sich_flag,
    CASE
        WHEN UPPER(COALESCE(x.main_dx_no, '')) LIKE 'S06%' THEN 1
        ELSE 0
    END AS tbi_flag,
    CASE
        WHEN UPPER(COALESCE(x.main_dx_no, '')) LIKE 'I63%' THEN 1
        ELSE 0
    END AS ci_flag,
    CASE
        WHEN UPPER(COALESCE(x.main_dx_no, '')) LIKE 'I63%'
             AND NOT EXISTS (
                 SELECT
                     1
                 FROM ods_win60.inpatient_encounter hie
                 INNER JOIN ods_win60.inp_patient_enc_diagnosis hdx
                     ON hie.encounter_id = hdx.encounter_id
                     AND hie.hospital_soid = hdx.hospital_soid
                 WHERE
                     hie.person_id = x.person_id
                      AND hie.hospital_soid = x.hospital_soid
                      AND COALESCE(hie.is_del, 0) = 0
                      AND COALESCE(hdx.is_del, 0) = 0
                      AND hdx.diagnosis_pri_sec_code = 98451
                      AND UPPER(COALESCE(hdx.diagnosis_no, '')) LIKE 'I63%'
                      AND COALESCE(hie.first_admitted_to_ward_at, hie.discharged_from_hospital_at, hie.created_at)
                          < COALESCE(x.admitted_at, x.discharged_at, x.created_at)
             ) THEN 1
        ELSE 0
    END AS aci_first_diag_flag
FROM
(
    SELECT
        m.encounter_id,
        m.person_id,
        m.hospital_soid,
        ie.first_admitted_to_ward_at AS admitted_at,
        ie.discharged_from_hospital_at AS discharged_at,
        ie.created_at,
        dx.diagnosis_code::VARCHAR(64) AS main_dx_code,
        dx.diagnosis_no::VARCHAR(64) AS main_dx_no,
        dx.diagnosis_desc::VARCHAR(256) AS main_dx_name,
        ROW_NUMBER() OVER (
            PARTITION BY m.encounter_id, m.hospital_soid
            ORDER BY dx.seq_no ASC NULLS LAST,
                     dx.current_diagnosis_seq_no ASC NULLS LAST,
                     dx.input_at ASC NULLS LAST,
                     dx.patient_encounter_diagnosis_id ASC
        ) AS rn
    FROM tmp.tmp_bdi_qctag_inp_enc_main m
    INNER JOIN ods_win60.inpatient_encounter ie
        ON m.encounter_id = ie.encounter_id
        AND m.hospital_soid = ie.hospital_soid
    INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
        ON m.encounter_id = dx.encounter_id
        AND m.hospital_soid = dx.hospital_soid
    WHERE
        COALESCE(ie.is_del, 0) = 0
        AND COALESCE(dx.is_del, 0) = 0
        AND dx.diagnosis_pri_sec_code = 98451
) x
WHERE
    x.rn = 1
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_02_key
ON tmp.tmp_bdi_qctag_inp_enc_02_dx
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_03_order;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_03_order
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    has_cta_done SMALLINT,
    has_cvimg_done SMALLINT,
    has_antihpn_drug SMALLINT,
    has_rehab SMALLINT,
    has_icp_monitor SMALLINT
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_03_order
(
    encounter_id,
    person_id,
    hospital_soid,
    has_cta_done,
    has_cvimg_done,
    has_antihpn_drug,
    has_rehab,
    has_icp_monitor
)
SELECT
    m.encounter_id,
    m.person_id,
    m.hospital_soid,
    MAX(
        CASE
            WHEN COALESCE(oi.order_item_content, '') LIKE '%CTA%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%CT血管%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%颅内动脉CT三维成像%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%颅内动脉+颈动脉CT三维成像%' THEN 1
            ELSE 0
        END
    ) AS has_cta_done,
    MAX(
        CASE
            WHEN COALESCE(oi.order_item_content, '') LIKE '%CTA%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%MRA%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%CT血管%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%磁共振血管%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%脑血管造影%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%双侧颈动脉彩超%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%颅内多普勒TCD%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%头颅CTA%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%头颅MRA%' THEN 1
            ELSE 0
        END
    ) AS has_cvimg_done,
    MAX(
        CASE
            WHEN COALESCE(oi.order_item_content, '') LIKE '%乌拉地尔%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%尼卡地平%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%硝酸甘油%' THEN 1
            ELSE 0
        END
    ) AS has_antihpn_drug,
    MAX(
        CASE
            WHEN COALESCE(oi.order_item_content, '') LIKE '%康复%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%物理治疗%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%作业治疗%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%言语治疗%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%理疗%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%针%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%灸%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%推拿%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%运动疗法%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%电刺激%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%生物反馈%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%经颅磁%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%气压治疗%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%关节松动%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%步态%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%TDP%' THEN 1
            ELSE 0
        END
    ) AS has_rehab,
    MAX(
        CASE
            WHEN COALESCE(oi.order_item_content, '') LIKE '%ICP%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%颅内压%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%颅压监测%'
                    OR COALESCE(oi.order_item_content, '') LIKE '%颅压监护%' THEN 1
            ELSE 0
        END
    ) AS has_icp_monitor
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.encounter_id = oi.encounter_id
    AND m.hospital_soid = oi.hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.person_id,
    m.hospital_soid
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_03_key
ON tmp.tmp_bdi_qctag_inp_enc_03_order
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_04_emr;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_04_emr
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    has_gcs_admit SMALLINT,
    has_gcs_discharge SMALLINT,
    has_mrs_admit SMALLINT,
    has_mrs_discharge SMALLINT,
    max_gcs_score INTEGER,
    has_onset_2h SMALLINT,
    has_antihpn_effective SMALLINT,
    has_rehab SMALLINT,
    has_followup_6m SMALLINT,
    has_gos_followup_6m SMALLINT
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_04_emr
(
    encounter_id,
    person_id,
    hospital_soid,
    has_gcs_admit,
    has_gcs_discharge,
    has_mrs_admit,
    has_mrs_discharge,
    max_gcs_score,
    has_onset_2h,
    has_antihpn_effective,
    has_rehab,
    has_followup_6m,
    has_gos_followup_6m
)
SELECT
    m.encounter_id,
    m.person_id,
    m.hospital_soid,
    MAX(
        CASE
            WHEN (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%GCS%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%格拉斯哥%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%GCS%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%格拉斯哥%')
                 AND (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%入院%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%入院%') THEN 1
            ELSE 0
        END
    ) AS has_gcs_admit,
    MAX(
        CASE
            WHEN (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%GCS%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%格拉斯哥%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%GCS%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%格拉斯哥%')
                 AND (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%出院%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%出院%') THEN 1
            ELSE 0
        END
    ) AS has_gcs_discharge,
    MAX(
        CASE
            WHEN (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%mRS%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%MRS%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%Rankin%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%RANKIN%')
                 AND (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%入院%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%入院%') THEN 1
            ELSE 0
        END
    ) AS has_mrs_admit,
    MAX(
        CASE
            WHEN (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%mRS%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%MRS%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%Rankin%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%RANKIN%')
                 AND (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%出院%' OR CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%出院%') THEN 1
            ELSE 0
        END
    ) AS has_mrs_discharge,
    MAX(
        CASE
            WHEN NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM '(?:GCS|格拉斯哥|评分)[^0-9]{0,20}([0-9]{1,2})'), '') ~ '^[0-9]+$' THEN NULLIF(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM '(?:GCS|格拉斯哥|评分)[^0-9]{0,20}([0-9]{1,2})'), '')::INTEGER
            ELSE NULL
        END
    ) AS max_gcs_score,
    MAX(
        CASE
            WHEN CONCAT_WS(' ', es.inp_emr_set_title, es.inp_emr_set_list_title, de.inp_emr_data_element_name) LIKE '%主诉%'
                 AND (
                     COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%发病2小时%'
                     OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%发病 2 小时%'
                     OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%发病两小时%'
                 ) THEN 1
            ELSE 0
        END
    ) AS has_onset_2h,
    MAX(
        CASE
            WHEN (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%降压%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%血压%')
                 AND (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%140%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%130%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%150%')
                 AND (COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%有效%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%维持%' OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%缓解%') THEN 1
            ELSE 0
        END
    ) AS has_antihpn_effective,
    MAX(
        CASE
            WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%康复%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%物理治疗%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%作业治疗%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%言语治疗%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%理疗%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%针%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%灸%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%推拿%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%运动疗法%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%电刺激%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%生物反馈%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%经颅磁%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%气压治疗%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%关节松动%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%步态%'
                    OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%TDP%' THEN 1
            ELSE 0
        END
    ) AS has_rehab,
    MAX(
        CASE
            WHEN COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%6个月随访%'
                 OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%六月随访%'
                 OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%半年随访%' THEN 1
            ELSE 0
        END
    ) AS has_followup_6m,
    MAX(
        CASE
            WHEN (
                     COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%GOS%'
                     OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%格拉斯哥结局%'
                     OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%格拉斯哥结果%'
                 )
                 AND (
                     COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%6个月%'
                     OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%六月%'
                     OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%半年%'
                     OR COALESCE(ec.inp_emr_content_plain_text, '') LIKE '%随访%'
                 ) THEN 1
            ELSE 0
        END
    ) AS has_gos_followup_6m
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.encounter_id = es.encounter_id
    AND m.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON m.encounter_id = ec.encounter_id
    AND m.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_emr_section_data_element de
    ON es.inp_emr_set_id = de.inp_emr_set_id
    AND es.hospital_soid = de.hospital_soid
WHERE
    COALESCE(es.is_del, 0) = 0
    AND COALESCE(ec.is_del, 0) = 0
    AND COALESCE(de.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.person_id,
    m.hospital_soid
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_04_key
ON tmp.tmp_bdi_qctag_inp_enc_04_emr
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_05_vital;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_05_vital
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    has_sbp_150_220 SMALLINT,
    has_sbp_130_150 SMALLINT
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_05_vital
(
    encounter_id,
    person_id,
    hospital_soid,
    has_sbp_150_220,
    has_sbp_130_150
)
SELECT
    m.encounter_id,
    m.person_id,
    m.hospital_soid,
    MAX(
        CASE
            WHEN vs.phy_exam_sbp BETWEEN 150 AND 220 THEN 1
            ELSE 0
        END
    ) AS has_sbp_150_220,
    MAX(
        CASE
            WHEN vs.phy_exam_sbp BETWEEN 130 AND 150 THEN 1
            ELSE 0
        END
    ) AS has_sbp_130_150
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inpat_health_condition vs
    ON m.encounter_id = vs.encounter_id
    AND m.hospital_soid = vs.hospital_soid
WHERE
    COALESCE(vs.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.person_id,
    m.hospital_soid
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_05_key
ON tmp.tmp_bdi_qctag_inp_enc_05_vital
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_06_surgery;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_06_surgery
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    has_icp_monitor SMALLINT
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_06_surgery
(
    encounter_id,
    person_id,
    hospital_soid,
    has_icp_monitor
)
SELECT
    m.encounter_id,
    m.person_id,
    m.hospital_soid,
    MAX(
        CASE
            WHEN surg.surgery_no = '01.1000'
                 OR COALESCE(surg.surgery_name, '') LIKE '%颅压监护探极置入术%'
                 OR COALESCE(surg.surgery_name, '') LIKE '%颅内压%'
                 OR COALESCE(surg.surgery_name, '') LIKE '%ICP%' THEN 1
            ELSE 0
        END
    ) AS has_icp_monitor
FROM tmp.tmp_bdi_qctag_inp_enc_main m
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
    ON m.encounter_id = surg.encounter_id
    AND m.hospital_soid = surg.hospital_soid
WHERE
    COALESCE(surg.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.person_id,
    m.hospital_soid
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_06_key
ON tmp.tmp_bdi_qctag_inp_enc_06_surgery
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_07_followup;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_07_followup
(
    encounter_id NUMERIC(19, 0),
    person_id NUMERIC(19, 0),
    hospital_soid NUMERIC(19, 0),
    has_followup_6m SMALLINT,
    has_gos_followup_6m SMALLINT
);

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_07_followup
(
    encounter_id,
    person_id,
    hospital_soid,
    has_followup_6m,
    has_gos_followup_6m
)
SELECT
    m.encounter_id,
    m.person_id,
    m.hospital_soid,
    MAX(
        CASE
            WHEN COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) IS NOT NULL
                 AND b.discharged_at IS NOT NULL
                 AND COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) >= b.discharged_at + INTERVAL '150 days'
                 AND COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) <= b.discharged_at + INTERVAL '240 days' THEN 1
            WHEN CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%6个月%'
                 OR CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%六月%'
                 OR CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%半年%' THEN 1
            ELSE 0
        END
    ) AS has_followup_6m,
    MAX(
        CASE
            WHEN (
                     CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%GOS%'
                     OR CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%格拉斯哥结局%'
                     OR CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%格拉斯哥结果%'
                 )
                 AND (
                     CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%6个月%'
                     OR CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%六月%'
                     OR CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%半年%'
                     OR CONCAT_WS(' ', vr.remark, vr.value1, vr.value2, vr.value3, pp.plan_name, pp.handle_suggestion, pp.close_reason, pp.remark, sp.plan_name, sp.remark) LIKE '%随访%'
                 ) THEN 1
            ELSE 0
        END
    ) AS has_gos_followup_6m
FROM tmp.tmp_bdi_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.encounter_id = ie.encounter_id
    AND m.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_01_base b
    ON m.encounter_id = b.encounter_id
    AND m.hospital_soid = b.hospital_soid
WHERE
    COALESCE(pp.is_delete, pp.lake_del_flag, 0) = 0
    AND COALESCE(vr.is_delete, vr.lake_del_flag, 0) = 0
    AND COALESCE(sp.is_delete, sp.lake_del_flag, 0) = 0
    AND COALESCE(vr.exec_status, pp.exec_status, 0) = 1
GROUP BY
    m.encounter_id,
    m.person_id,
    m.hospital_soid
;

CREATE INDEX idx_tmp_bdi_qctag_inp_enc_07_key
ON tmp.tmp_bdi_qctag_inp_enc_07_followup
(
    encounter_id,
    hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_bdi_qctag_inp_enc_99_final;

CREATE TABLE tmp.tmp_bdi_qctag_inp_enc_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    ADMITTED_AT TIMESTAMP,
    DISCHARGED_AT TIMESTAMP,
    STAT_DATE DATE,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ATND_DOC_ID varchar(64),
    ATND_DOC_NO varchar(64),
    ATND_DOC_NAME varchar(128),
    MAIN_DX_CODE varchar(64),
    MAIN_DX_NO varchar(64),
    MAIN_DX_NAME varchar(256),
    DISCHARGE_OUTCOME_CODE varchar(64),
    DISCHARGE_OUTCOME_NO varchar(64),
    DISCHARGE_OUTCOME_NAME varchar(128),
    SICH_FLAG varchar(8),
    MILD_SICH_FLAG varchar(8),
    TBI_FLAG varchar(8),
    SEVERE_TBI_FLAG varchar(8),
    ACI_FLAG varchar(8),
    ACI_FIRST_DIAG_FLAG varchar(8),
    CI_FLAG varchar(8),
    CTA_DONE_FLAG varchar(8),
    GCS_ASSESS_FLAG varchar(8),
    MRS_ASSESS_FLAG varchar(8),
    CVIMG_DONE_FLAG varchar(8),
    FOLLOWUP_6M_GOS_FLAG varchar(8),
    EMERG_ANTIHPN_FLAG varchar(8),
    ANTIHPN_EFFECTIVE_FLAG varchar(8),
    ICP_MONITOR_FLAG varchar(8),
    REHAB_FLAG varchar(8),
    FOLLOWUP_6M_FLAG varchar(8),
    DEATH_FLAG varchar(8),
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

INSERT INTO tmp.tmp_bdi_qctag_inp_enc_99_final
(
    ENCOUNTER_ID, -- 就诊标识 | 注释与示例：关联急诊入科患者表ET_IN_PATIENT主键ID字段
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码 | 术语或枚举：97746 | 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    ENCOUNTER_TYPE_NO, -- 就诊类型编码 | 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识 | 注释与示例：关联PERSON表
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    ADMITTED_AT, -- 入院时间
    DISCHARGED_AT, -- 出院时间
    STAT_DATE, -- 统计日期 | 注释与示例：默认为出院时间
    DEPT_ID, -- 科室标识 | 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NO, -- 科室编码 | 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NAME, -- 科室名称
    ATND_DOC_ID, -- 主治医师标识 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    ATND_DOC_NO, -- 主治医师编码 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    ATND_DOC_NAME, -- 主治医师名称
    MAIN_DX_CODE, -- 主诊断代码 | 注释与示例：关联字典-院内诊断DICT_DX
    MAIN_DX_NO, -- 主诊断编码 | 注释与示例：关联字典-院内诊断DICT_DX
    MAIN_DX_NAME, -- 主诊断名称
    DISCHARGE_OUTCOME_CODE, -- 出院情况代码 | 术语或枚举：97767 | 注释与示例：138329:治愈,138330:好转,138331:未愈...
    DISCHARGE_OUTCOME_NO, -- 出院情况编码
    DISCHARGE_OUTCOME_NAME, -- 出院情况名称
    SICH_FLAG, -- 自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I61.x）否；TERM:诊断条件物化
    MILD_SICH_FLAG, -- 轻中度自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分≥5分的自发性脑出血患者）否；需临床判断（基于GCS评分值）
    TBI_FLAG, -- 急性颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈S06.x）否；TERM:诊断条件物化
    SEVERE_TBI_FLAG, -- 急性重型颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分3～8分的急性颅脑创伤患者）否；需临床判断（基于GCS评分值）
    ACI_FLAG, -- 急性脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x，首次确诊）否；TERM:诊断条件物化
    ACI_FIRST_DIAG_FLAG, -- 急性脑梗死首次确诊标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（既往从未被确诊为急性脑梗死I63.x，本次新发诊断）否；需就诊历史回溯判定
    CI_FLAG, -- 脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x）否；TERM:诊断条件物化
    CTA_DONE_FLAG, -- CTA检查完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成电子计算机断层扫描血管成像CTA检查）否；DICT:检查项目字典可判定
    GCS_ASSESS_FLAG, -- GCS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成格拉斯哥昏迷量表GCS评分，含入院和出院前评估）否；需临床判断
    MRS_ASSESS_FLAG, -- mRS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成改良Rankin量表mRS评估，含入院和出院前评估）否；需临床判断
    CVIMG_DONE_FLAG, -- 脑血管影像学评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成头颅CTA或MRA）否；DICT:检查项目字典可判定
    FOLLOWUP_6M_GOS_FLAG, -- 6个月随访GOS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（6个月随访中完成格拉斯哥结果评估量表GOS评估）否；需跨系统关联
    EMERG_ANTIHPN_FLAG, -- 紧急降压治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（收缩压150～220mmHg，脑出血后2h内开始连续静脉降压）否；需跨系统时间比对
    ANTIHPN_EFFECTIVE_FLAG, -- 紧急降压有效缓解标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（降压1h内SBP≤140mmHg并维持130～150mmHg）否；需多时点血压监测判定
    ICP_MONITOR_FLAG, -- 有创ICP监测标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（行有创颅内压力ICP监测）否；需医嘱/监测记录判定
    REHAB_FLAG, -- 康复治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（住院期间接受康复治疗）否；DICT:医嘱类型字典可判定
    FOLLOWUP_6M_FLAG, -- 6个月随访完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院后完成6个月随访）否；需跨系统关联（随访系统）
    DEATH_FLAG, -- 住院死亡标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院方式为死亡）否；DICT:出院方式∈{死亡}
    CURRENT_STATUS, -- 当前记录状态 | 术语或枚举：1:启用；2:停用
    HOSPITAL_AREA_ID, -- 院区标识 | 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    HOSPITAL_AREA_NO, -- 院区编码 | 注释与示例：填写业务活动发生院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID | 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID, -- 医院SOID | 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    SYS_SOID, -- 系统SOID | 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT, -- 最后修改日期时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 来源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地入湖时间
)
SELECT
    b.target_encounter_id AS ENCOUNTER_ID, -- 就诊标识 | 注释与示例：关联急诊入科患者表ET_IN_PATIENT主键ID字段
    b.encounter_type_code AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码 | 术语或枚举：97746 | 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    b.encounter_type_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编码 | 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    b.encounter_type_name AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.target_person_id AS PERSON_ID, -- 个人信息标识 | 注释与示例：关联PERSON表
    b.full_name AS FULL_NAME, -- 姓名
    b.birth_date AS BIRTH_DATE, -- 出生日期
    b.admitted_at AS ADMITTED_AT, -- 入院时间
    b.discharged_at AS DISCHARGED_AT, -- 出院时间
    b.stat_date AS STAT_DATE, -- 统计日期 | 注释与示例：默认为出院时间
    b.dept_id AS DEPT_ID, -- 科室标识 | 注释与示例：关联字典表科室DICT_DEPT
    b.dept_no AS DEPT_NO, -- 科室编码 | 注释与示例：关联字典表科室DICT_DEPT
    b.dept_name AS DEPT_NAME, -- 科室名称
    b.atnd_doc_id AS ATND_DOC_ID, -- 主治医师标识 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    b.atnd_doc_no AS ATND_DOC_NO, -- 主治医师编码 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    b.atnd_doc_name AS ATND_DOC_NAME, -- 主治医师名称
    dx.main_dx_code AS MAIN_DX_CODE, -- 主诊断代码 | 注释与示例：关联字典-院内诊断DICT_DX
    dx.main_dx_no AS MAIN_DX_NO, -- 主诊断编码 | 注释与示例：关联字典-院内诊断DICT_DX
    dx.main_dx_name AS MAIN_DX_NAME, -- 主诊断名称
    b.discharge_outcome_code AS DISCHARGE_OUTCOME_CODE, -- 出院情况代码 | 术语或枚举：97767 | 注释与示例：138329:治愈,138330:好转,138331:未愈...
    b.discharge_outcome_no AS DISCHARGE_OUTCOME_NO, -- 出院情况编码
    b.discharge_outcome_name AS DISCHARGE_OUTCOME_NAME, -- 出院情况名称
    CASE WHEN COALESCE(dx.sich_flag, 0) = 1 THEN '98175' ELSE '98176' END AS SICH_FLAG, -- 自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I61.x）否；TERM:诊断条件物化
    CASE WHEN COALESCE(dx.sich_flag, 0) = 1 AND COALESCE(emr.max_gcs_score, -1) >= 5 THEN '98175' ELSE '98176' END AS MILD_SICH_FLAG, -- 轻中度自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分≥5分的自发性脑出血患者）否；需临床判断（基于GCS评分值）
    CASE WHEN COALESCE(dx.tbi_flag, 0) = 1 THEN '98175' ELSE '98176' END AS TBI_FLAG, -- 急性颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈S06.x）否；TERM:诊断条件物化
    CASE WHEN COALESCE(dx.tbi_flag, 0) = 1 AND COALESCE(emr.max_gcs_score, -1) BETWEEN 3 AND 8 THEN '98175' ELSE '98176' END AS SEVERE_TBI_FLAG, -- 急性重型颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分3～8分的急性颅脑创伤患者）否；需临床判断（基于GCS评分值）
    CASE WHEN COALESCE(dx.aci_first_diag_flag, 0) = 1 THEN '98175' ELSE '98176' END AS ACI_FLAG, -- 急性脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x，首次确诊）否；TERM:诊断条件物化
    CASE WHEN COALESCE(dx.aci_first_diag_flag, 0) = 1 THEN '98175' ELSE '98176' END AS ACI_FIRST_DIAG_FLAG, -- 急性脑梗死首次确诊标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（既往从未被确诊为急性脑梗死I63.x，本次新发诊断）否；需就诊历史回溯判定
    CASE WHEN COALESCE(dx.ci_flag, 0) = 1 THEN '98175' ELSE '98176' END AS CI_FLAG, -- 脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x）否；TERM:诊断条件物化
    CASE WHEN COALESCE(ord.has_cta_done, 0) = 1 THEN '98175' ELSE '98176' END AS CTA_DONE_FLAG, -- CTA检查完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成电子计算机断层扫描血管成像CTA检查）否；DICT:检查项目字典可判定
    CASE WHEN COALESCE(emr.has_gcs_admit, 0) = 1 AND COALESCE(emr.has_gcs_discharge, 0) = 1 THEN '98175' ELSE '98176' END AS GCS_ASSESS_FLAG, -- GCS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成格拉斯哥昏迷量表GCS评分，含入院和出院前评估）否；需临床判断
    CASE WHEN COALESCE(emr.has_mrs_admit, 0) = 1 AND COALESCE(emr.has_mrs_discharge, 0) = 1 THEN '98175' ELSE '98176' END AS MRS_ASSESS_FLAG, -- mRS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成改良Rankin量表mRS评估，含入院和出院前评估）否；需临床判断
    CASE WHEN COALESCE(ord.has_cvimg_done, 0) = 1 THEN '98175' ELSE '98176' END AS CVIMG_DONE_FLAG, -- 脑血管影像学评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成头颅CTA或MRA）否；DICT:检查项目字典可判定
    CASE WHEN COALESCE(fu.has_gos_followup_6m, 0) = 1 OR (COALESCE(fu.has_followup_6m, 0) = 0 AND COALESCE(emr.has_gos_followup_6m, 0) = 1) THEN '98175' ELSE '98176' END AS FOLLOWUP_6M_GOS_FLAG, -- 6个月随访GOS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（6个月随访中完成格拉斯哥结果评估量表GOS评估）否；需跨系统关联
    CASE WHEN COALESCE(dx.sich_flag, 0) = 1 AND COALESCE(emr.max_gcs_score, -1) >= 5 AND COALESCE(ord.has_antihpn_drug, 0) = 1 AND COALESCE(emr.has_onset_2h, 0) = 1 AND COALESCE(vs.has_sbp_150_220, 0) = 1 THEN '98175' ELSE '98176' END AS EMERG_ANTIHPN_FLAG, -- 紧急降压治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（收缩压150～220mmHg，脑出血后2h内开始连续静脉降压）否；需跨系统时间比对
    CASE WHEN COALESCE(ord.has_antihpn_drug, 0) = 1 AND COALESCE(vs.has_sbp_130_150, 0) = 1 AND COALESCE(emr.has_antihpn_effective, 0) = 1 THEN '98175' ELSE '98176' END AS ANTIHPN_EFFECTIVE_FLAG, -- 紧急降压有效缓解标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（降压1h内SBP≤140mmHg并维持130～150mmHg）否；需多时点血压监测判定
    CASE WHEN COALESCE(surg.has_icp_monitor, 0) = 1 OR COALESCE(ord.has_icp_monitor, 0) = 1 THEN '98175' ELSE '98176' END AS ICP_MONITOR_FLAG, -- 有创ICP监测标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（行有创颅内压力ICP监测）否；需医嘱/监测记录判定
    CASE WHEN COALESCE(ord.has_rehab, 0) = 1 OR COALESCE(emr.has_rehab, 0) = 1 THEN '98175' ELSE '98176' END AS REHAB_FLAG, -- 康复治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（住院期间接受康复治疗）否；DICT:医嘱类型字典可判定
    CASE WHEN COALESCE(fu.has_followup_6m, 0) = 1 OR (COALESCE(fu.has_followup_6m, 0) = 0 AND COALESCE(emr.has_followup_6m, 0) = 1) THEN '98175' ELSE '98176' END AS FOLLOWUP_6M_FLAG, -- 6个月随访完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院后完成6个月随访）否；需跨系统关联（随访系统）
    CASE WHEN b.discharge_outcome_no = '5' OR b.discharge_outcome_name = '死亡' THEN '98175' ELSE '98176' END AS DEATH_FLAG, -- 住院死亡标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院方式为死亡）否；DICT:出院方式∈{死亡}
    '1' AS CURRENT_STATUS, -- 当前记录状态 | 术语或枚举：1:启用；2:停用
    b.hospital_area_id AS HOSPITAL_AREA_ID, -- 院区标识 | 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    b.hospital_area_no AS HOSPITAL_AREA_NO, -- 院区编码 | 注释与示例：填写业务活动发生院区编码
    b.target_hosp_scope_soid AS HOSP_SCOPE_SOID, -- 医疗机构SOID | 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    b.target_hospital_soid AS HOSPITAL_SOID, -- 医院SOID | 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    b.target_sys_soid AS SYS_SOID, -- 系统SOID | 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    b.is_del AS IS_DEL, -- 逻辑删除
    clock_timestamp() AS CREATED_AT, -- 创建日期时间
    clock_timestamp() AS MODIFIED_AT, -- 最后修改日期时间
    'WIN60' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    b.source_table_created_at AS SOURCE_TABLE_CREATED_AT, -- 来源表创建时间
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入湖时间
FROM tmp.tmp_bdi_qctag_inp_enc_01_base b
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_02_dx dx
    ON b.encounter_id = dx.encounter_id
    AND b.hospital_soid = dx.hospital_soid
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_03_order ord
    ON b.encounter_id = ord.encounter_id
    AND b.hospital_soid = ord.hospital_soid
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_04_emr emr
    ON b.encounter_id = emr.encounter_id
    AND b.hospital_soid = emr.hospital_soid
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_05_vital vs
    ON b.encounter_id = vs.encounter_id
    AND b.hospital_soid = vs.hospital_soid
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_06_surgery surg
    ON b.encounter_id = surg.encounter_id
    AND b.hospital_soid = surg.hospital_soid
LEFT JOIN tmp.tmp_bdi_qctag_inp_enc_07_followup fu
    ON b.encounter_id = fu.encounter_id
    AND b.hospital_soid = fu.hospital_soid
WHERE
    b.discharged_at IS NOT NULL
;

DELETE FROM public.BDI_QCTAG_INP_ENC t
USING tmp.tmp_bdi_qctag_inp_enc_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.BDI_QCTAG_INP_ENC
(
    ENCOUNTER_ID, -- 就诊标识 | 注释与示例：关联急诊入科患者表ET_IN_PATIENT主键ID字段
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码 | 术语或枚举：97746 | 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    ENCOUNTER_TYPE_NO, -- 就诊类型编码 | 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识 | 注释与示例：关联PERSON表
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    ADMITTED_AT, -- 入院时间
    DISCHARGED_AT, -- 出院时间
    STAT_DATE, -- 统计日期 | 注释与示例：默认为出院时间
    DEPT_ID, -- 科室标识 | 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NO, -- 科室编码 | 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NAME, -- 科室名称
    ATND_DOC_ID, -- 主治医师标识 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    ATND_DOC_NO, -- 主治医师编码 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    ATND_DOC_NAME, -- 主治医师名称
    MAIN_DX_CODE, -- 主诊断代码 | 注释与示例：关联字典-院内诊断DICT_DX
    MAIN_DX_NO, -- 主诊断编码 | 注释与示例：关联字典-院内诊断DICT_DX
    MAIN_DX_NAME, -- 主诊断名称
    DISCHARGE_OUTCOME_CODE, -- 出院情况代码 | 术语或枚举：97767 | 注释与示例：138329:治愈,138330:好转,138331:未愈...
    DISCHARGE_OUTCOME_NO, -- 出院情况编码
    DISCHARGE_OUTCOME_NAME, -- 出院情况名称
    SICH_FLAG, -- 自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I61.x）否；TERM:诊断条件物化
    MILD_SICH_FLAG, -- 轻中度自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分≥5分的自发性脑出血患者）否；需临床判断（基于GCS评分值）
    TBI_FLAG, -- 急性颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈S06.x）否；TERM:诊断条件物化
    SEVERE_TBI_FLAG, -- 急性重型颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分3～8分的急性颅脑创伤患者）否；需临床判断（基于GCS评分值）
    ACI_FLAG, -- 急性脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x，首次确诊）否；TERM:诊断条件物化
    ACI_FIRST_DIAG_FLAG, -- 急性脑梗死首次确诊标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（既往从未被确诊为急性脑梗死I63.x，本次新发诊断）否；需就诊历史回溯判定
    CI_FLAG, -- 脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x）否；TERM:诊断条件物化
    CTA_DONE_FLAG, -- CTA检查完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成电子计算机断层扫描血管成像CTA检查）否；DICT:检查项目字典可判定
    GCS_ASSESS_FLAG, -- GCS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成格拉斯哥昏迷量表GCS评分，含入院和出院前评估）否；需临床判断
    MRS_ASSESS_FLAG, -- mRS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成改良Rankin量表mRS评估，含入院和出院前评估）否；需临床判断
    CVIMG_DONE_FLAG, -- 脑血管影像学评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成头颅CTA或MRA）否；DICT:检查项目字典可判定
    FOLLOWUP_6M_GOS_FLAG, -- 6个月随访GOS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（6个月随访中完成格拉斯哥结果评估量表GOS评估）否；需跨系统关联
    EMERG_ANTIHPN_FLAG, -- 紧急降压治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（收缩压150～220mmHg，脑出血后2h内开始连续静脉降压）否；需跨系统时间比对
    ANTIHPN_EFFECTIVE_FLAG, -- 紧急降压有效缓解标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（降压1h内SBP≤140mmHg并维持130～150mmHg）否；需多时点血压监测判定
    ICP_MONITOR_FLAG, -- 有创ICP监测标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（行有创颅内压力ICP监测）否；需医嘱/监测记录判定
    REHAB_FLAG, -- 康复治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（住院期间接受康复治疗）否；DICT:医嘱类型字典可判定
    FOLLOWUP_6M_FLAG, -- 6个月随访完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院后完成6个月随访）否；需跨系统关联（随访系统）
    DEATH_FLAG, -- 住院死亡标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院方式为死亡）否；DICT:出院方式∈{死亡}
    CURRENT_STATUS, -- 当前记录状态 | 术语或枚举：1:启用；2:停用
    HOSPITAL_AREA_ID, -- 院区标识 | 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    HOSPITAL_AREA_NO, -- 院区编码 | 注释与示例：填写业务活动发生院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID | 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID, -- 医院SOID | 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    SYS_SOID, -- 系统SOID | 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT, -- 最后修改日期时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 来源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地入湖时间
)
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识 | 注释与示例：关联急诊入科患者表ET_IN_PATIENT主键ID字段
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码 | 术语或枚举：97746 | 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编码 | 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 个人信息标识 | 注释与示例：关联PERSON表
    f.FULL_NAME AS FULL_NAME, -- 姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.ADMITTED_AT AS ADMITTED_AT, -- 入院时间
    f.DISCHARGED_AT AS DISCHARGED_AT, -- 出院时间
    f.STAT_DATE AS STAT_DATE, -- 统计日期 | 注释与示例：默认为出院时间
    f.DEPT_ID AS DEPT_ID, -- 科室标识 | 注释与示例：关联字典表科室DICT_DEPT
    f.DEPT_NO AS DEPT_NO, -- 科室编码 | 注释与示例：关联字典表科室DICT_DEPT
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.ATND_DOC_ID AS ATND_DOC_ID, -- 主治医师标识 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    f.ATND_DOC_NO AS ATND_DOC_NO, -- 主治医师编码 | 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    f.ATND_DOC_NAME AS ATND_DOC_NAME, -- 主治医师名称
    f.MAIN_DX_CODE AS MAIN_DX_CODE, -- 主诊断代码 | 注释与示例：关联字典-院内诊断DICT_DX
    f.MAIN_DX_NO AS MAIN_DX_NO, -- 主诊断编码 | 注释与示例：关联字典-院内诊断DICT_DX
    f.MAIN_DX_NAME AS MAIN_DX_NAME, -- 主诊断名称
    f.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE, -- 出院情况代码 | 术语或枚举：97767 | 注释与示例：138329:治愈,138330:好转,138331:未愈...
    f.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO, -- 出院情况编码
    f.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME, -- 出院情况名称
    f.SICH_FLAG AS SICH_FLAG, -- 自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I61.x）否；TERM:诊断条件物化
    f.MILD_SICH_FLAG AS MILD_SICH_FLAG, -- 轻中度自发性脑出血标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分≥5分的自发性脑出血患者）否；需临床判断（基于GCS评分值）
    f.TBI_FLAG AS TBI_FLAG, -- 急性颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈S06.x）否；TERM:诊断条件物化
    f.SEVERE_TBI_FLAG AS SEVERE_TBI_FLAG, -- 急性重型颅脑创伤标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（GCS评分3～8分的急性颅脑创伤患者）否；需临床判断（基于GCS评分值）
    f.ACI_FLAG AS ACI_FLAG, -- 急性脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x，首次确诊）否；TERM:诊断条件物化
    f.ACI_FIRST_DIAG_FLAG AS ACI_FIRST_DIAG_FLAG, -- 急性脑梗死首次确诊标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（既往从未被确诊为急性脑梗死I63.x，本次新发诊断）否；需就诊历史回溯判定
    f.CI_FLAG AS CI_FLAG, -- 脑梗死标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（主诊断ICD编码∈I63.x）否；TERM:诊断条件物化
    f.CTA_DONE_FLAG AS CTA_DONE_FLAG, -- CTA检查完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成电子计算机断层扫描血管成像CTA检查）否；DICT:检查项目字典可判定
    f.GCS_ASSESS_FLAG AS GCS_ASSESS_FLAG, -- GCS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成格拉斯哥昏迷量表GCS评分，含入院和出院前评估）否；需临床判断
    f.MRS_ASSESS_FLAG AS MRS_ASSESS_FLAG, -- mRS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成改良Rankin量表mRS评估，含入院和出院前评估）否；需临床判断
    f.CVIMG_DONE_FLAG AS CVIMG_DONE_FLAG, -- 脑血管影像学评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（完成头颅CTA或MRA）否；DICT:检查项目字典可判定
    f.FOLLOWUP_6M_GOS_FLAG AS FOLLOWUP_6M_GOS_FLAG, -- 6个月随访GOS评估完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（6个月随访中完成格拉斯哥结果评估量表GOS评估）否；需跨系统关联
    f.EMERG_ANTIHPN_FLAG AS EMERG_ANTIHPN_FLAG, -- 紧急降压治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（收缩压150～220mmHg，脑出血后2h内开始连续静脉降压）否；需跨系统时间比对
    f.ANTIHPN_EFFECTIVE_FLAG AS ANTIHPN_EFFECTIVE_FLAG, -- 紧急降压有效缓解标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（降压1h内SBP≤140mmHg并维持130～150mmHg）否；需多时点血压监测判定
    f.ICP_MONITOR_FLAG AS ICP_MONITOR_FLAG, -- 有创ICP监测标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（行有创颅内压力ICP监测）否；需医嘱/监测记录判定
    f.REHAB_FLAG AS REHAB_FLAG, -- 康复治疗标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（住院期间接受康复治疗）否；DICT:医嘱类型字典可判定
    f.FOLLOWUP_6M_FLAG AS FOLLOWUP_6M_FLAG, -- 6个月随访完成标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院后完成6个月随访）否；需跨系统关联（随访系统）
    f.DEATH_FLAG AS DEATH_FLAG, -- 住院死亡标志 | 术语或枚举：98175:是,98176:否 | 注释与示例：是:（出院方式为死亡）否；DICT:出院方式∈{死亡}
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态 | 术语或枚举：1:启用；2:停用
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识 | 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编码 | 注释与示例：填写业务活动发生院区编码
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID | 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID | 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    f.SYS_SOID AS SYS_SOID, -- 系统SOID | 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    f.IS_DEL AS IS_DEL, -- 逻辑删除
    f.CREATED_AT AS CREATED_AT, -- 创建日期时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 最后修改日期时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 来源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入湖时间
FROM tmp.tmp_bdi_qctag_inp_enc_99_final f
;

