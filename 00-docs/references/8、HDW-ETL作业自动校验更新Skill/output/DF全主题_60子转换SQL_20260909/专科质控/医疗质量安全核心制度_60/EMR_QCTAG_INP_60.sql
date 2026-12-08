-- ============================================================
-- EMR_QCTAG_INP 抽取脚本
-- 专业: 医疗质量安全核心制度
-- 目标表: public.EMR_QCTAG_INP (住院病历文书事实表)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- inp_emr_set 粒度, clibasic_surg_enc_info 手术标志, EMR 文本 title+content
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_main;

CREATE TABLE tmp.tmp_emr_qctag_inp_main
(
    MR_MANAGE_ID varchar(64),
    source_inp_emr_set_id numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_emr_qctag_inp_main
(
    MR_MANAGE_ID,
    source_inp_emr_set_id,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
    es.inp_emr_set_id AS source_inp_emr_set_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(es.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
    es.inp_emr_set_id AS source_inp_emr_set_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(es.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
    es.inp_emr_set_id AS source_inp_emr_set_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
    ON es.inp_emr_set_id = ec.inp_emr_set_id
    AND es.hospital_soid = ec.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(es.lake_del_flag, 0) = 0 AND COALESCE(ec.lake_del_flag, 0) = 0
    AND org.id IS NOT NULL AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
    es.inp_emr_set_id AS source_inp_emr_set_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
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
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(es.lake_del_flag, 0) = 0 AND COALESCE(surg.lake_del_flag, 0) = 0
    AND org.id IS NOT NULL AND surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
    es.inp_emr_set_id AS source_inp_emr_set_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.inpatient_emr_set es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(es.lake_del_flag, 0) = 0 AND COALESCE(oi.lake_del_flag, 0) = 0
    AND org.id IS NOT NULL AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_emr_qctag_inp_main_key
ON tmp.tmp_emr_qctag_inp_main
(
    MR_MANAGE_ID,
    source_inp_emr_set_id,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_01_surg;

CREATE TABLE tmp.tmp_emr_qctag_inp_01_surg
(
    source_encounter_id numeric,
    ENCOUNTER_ID varchar(64),
    SURG_EXEC_ID varchar(64),
    SURG_END_AT timestamp,
    HAS_SURGERY integer,
    HAS_L4 integer
);

INSERT INTO tmp.tmp_emr_qctag_inp_01_surg
SELECT
    ie.encounter_id AS source_encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(MIN(surg.clibasic_surg_enc_info_id) AS VARCHAR),
    MAX(surg.surgery_end_at),
    MAX(CASE WHEN surg.clibasic_surg_enc_info_id IS NOT NULL THEN 1 ELSE 0 END),
    MAX(CASE WHEN CAST(surg.surgery_level_code AS VARCHAR) IN ('4', '四级') OR surg.surgery_level_name LIKE '%四%' THEN 1 ELSE 0 END)
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_inp_emr_set_id = es.inp_emr_set_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON es.encounter_id = ie.encounter_id
    AND es.hospital_soid = ie.hospital_soid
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
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(surg.lake_del_flag, 0) = 0 OR surg.clibasic_surg_enc_info_id IS NULL
GROUP BY ie.encounter_id
;

DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_99_final;

CREATE TABLE tmp.tmp_emr_qctag_inp_99_final
(
    MR_MANAGE_ID varchar(64),
    REQUEST_AT TIMESTAMP,
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    MR_SUBMIT_AT TIMESTAMP,
    HANDOVER_AT TIMESTAMP,
    MR_TYPE_NO varchar(64),
    MR_TYPE_NAME varchar(128),
    MR_NAME varchar(256),
    SURG_EXEC_ID varchar(64),
    SURG_END_AT TIMESTAMP,
    BLD_TRANFUSION_ID varchar(8),
    ADM_REC_FLAG varchar(8),
    DISCH_SUM_FLAG varchar(8),
    BLOOD_EVAL_FLAG varchar(8),
    BLOOD_EVAL_NORM_FLAG varchar(8),
    OP_PAT_FLAG varchar(8),
    OP_DAY_HAND_FLAG varchar(8),
    PREOP_DISC_FLAG varchar(8),
    SURG_IN_DISC_FLAG varchar(8),
    PLAN_OP_MATCH_FLAG varchar(8),
    SURG_MATCH_FLAG varchar(8),
    SURG_OVERLAP_FLAG varchar(8),
    ANES_OVERLAP_FLAG varchar(8),
    PREOP_MDT_DISC_FLAG varchar(8),
    PREOP_L4_MDT_DISC_FLAG varchar(8),
    SURG_L4_MDT_COMP_FLAG varchar(8),
    KEY_REC_COMP_FLAG varchar(8),
    KEY_ACT_COMP_FLAG varchar(8),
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

INSERT INTO tmp.tmp_emr_qctag_inp_99_final
(
    MR_MANAGE_ID,
    REQUEST_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    MR_SUBMIT_AT,
    HANDOVER_AT,
    MR_TYPE_NO,
    MR_TYPE_NAME,
    MR_NAME,
    SURG_EXEC_ID,
    SURG_END_AT,
    BLD_TRANFUSION_ID,
    ADM_REC_FLAG,
    DISCH_SUM_FLAG,
    BLOOD_EVAL_FLAG,
    BLOOD_EVAL_NORM_FLAG,
    OP_PAT_FLAG,
    OP_DAY_HAND_FLAG,
    PREOP_DISC_FLAG,
    SURG_IN_DISC_FLAG,
    PLAN_OP_MATCH_FLAG,
    SURG_MATCH_FLAG,
    SURG_OVERLAP_FLAG,
    ANES_OVERLAP_FLAG,
    PREOP_MDT_DISC_FLAG,
    PREOP_L4_MDT_DISC_FLAG,
    SURG_L4_MDT_COMP_FLAG,
    KEY_REC_COMP_FLAG,
    KEY_ACT_COMP_FLAG,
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
SELECT DISTINCT ON (MR_MANAGE_ID, SYS_SOID, HOSP_SCOPE_SOID)
    m.MR_MANAGE_ID AS MR_MANAGE_ID, -- 病历文书管理ID
    es.inp_emr_set_created_at AS REQUEST_AT, -- 会诊申请时间
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, -- 就诊ID
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID, -- 患者ID
    CAST(ie.full_name AS VARCHAR) AS FULL_NAME, -- 患者姓名
    COALESCE(es.emr_set_submit_at, es.first_emr_set_submit_at) AS MR_SUBMIT_AT, -- 病历提交时间
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%交接班%' THEN COALESCE(es.emr_set_submit_at, es.inp_emr_set_created_at) END AS HANDOVER_AT, -- 交接班时间
    CAST(es.mrt_type_code AS VARCHAR) AS MR_TYPE_NO, -- 病历类型编号
    es.inp_emr_set_title AS MR_TYPE_NAME, -- 病历类型名称
    es.inp_emr_set_title AS MR_NAME, -- 病历名称
    sg.SURG_EXEC_ID AS SURG_EXEC_ID, -- 手术执行ID
    sg.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    CASE WHEN LOWER(COALESCE(oi.order_item_content, '')) ~ '(输血|红细胞|血浆|血小板|自体血|术中输血)' THEN '98175' ELSE '98176' END AS BLD_TRANFUSION_ID, -- 输血标志，98175=是，98176=否；存在输血类医嘱
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%入院记录%' THEN '98175' ELSE '98176' END AS ADM_REC_FLAG, -- 入院记录标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%出院小结%' OR LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%出院记录%' THEN '98175' ELSE '98176' END AS DISCH_SUM_FLAG, -- 出院小结标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%输血评估%' OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(输血|红细胞|血浆|血小板|自体血|术中输血)' THEN '98175' ELSE '98176' END AS BLOOD_EVAL_FLAG, -- 输血评估标志
    CASE WHEN (LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%输血评估%' AND LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%签名%') OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(输血|红细胞|血浆|血小板|自体血|术中输血)' THEN '98175' ELSE '98176' END AS BLOOD_EVAL_NORM_FLAG, -- 输血评估规范标志
    CASE WHEN COALESCE(sg.HAS_SURGERY, 0) = 1 THEN '98175' ELSE '98176' END AS OP_PAT_FLAG, -- 手术患者标志
    CASE WHEN COALESCE(sg.HAS_SURGERY, 0) = 1 AND LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%交接班%' THEN '98175' ELSE '98176' END AS OP_DAY_HAND_FLAG, -- 手术当日交接班标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%术前讨论%' THEN '98175' ELSE '98176' END AS PREOP_DISC_FLAG, -- 术前讨论完成标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%术前讨论%' AND (LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%术者%' OR LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%主刀%') THEN '98175' ELSE '98176' END AS SURG_IN_DISC_FLAG, -- 术者参加术前讨论标志
    CASE WHEN COALESCE(sg.HAS_SURGERY, 0) = 1 AND LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%一致%' THEN '98175' ELSE '98176' END AS PLAN_OP_MATCH_FLAG, -- 计划手术与实际手术一致标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%术者%' AND LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%一致%' THEN '98175' ELSE '98176' END AS SURG_MATCH_FLAG, -- 计划术者与实际术者一致标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%手术重叠%' THEN '98175' ELSE '98176' END AS SURG_OVERLAP_FLAG, -- 手术重叠标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%麻醉重叠%' THEN '98175' ELSE '98176' END AS ANES_OVERLAP_FLAG, -- 麻醉重叠标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%术前mdt%' OR LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%mdt讨论%' THEN '98175' ELSE '98176' END AS PREOP_MDT_DISC_FLAG, -- 术前MDT讨论标志
    CASE WHEN COALESCE(sg.HAS_L4, 0) = 1 AND (LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%四级%mdt%' OR LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%术前mdt%') THEN '98175' ELSE '98176' END AS PREOP_L4_MDT_DISC_FLAG, -- 四级术前MDT讨论标志
    CASE WHEN COALESCE(sg.HAS_L4, 0) = 1 AND LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%mdt%' THEN '98175' ELSE '98176' END AS SURG_L4_MDT_COMP_FLAG, -- 四级手术MDT完成标志
    CASE WHEN LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%入院记录%' AND (LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%出院%' OR LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%病程%') THEN '98175' ELSE '98176' END AS KEY_REC_COMP_FLAG, -- 关键记录完整标志
    CASE WHEN (LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%术前讨论%' OR LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%查房%') AND LOWER(COALESCE(es.inp_emr_set_title, '') || ' ' || COALESCE(ec.inp_emr_content_plain_text, '')) LIKE '%签名%' THEN '98175' ELSE '98176' END AS KEY_ACT_COMP_FLAG, -- 关键行为完整标志
    CAST(COALESCE(es.inp_emr_display_status_code, 0) AS VARCHAR) AS CURRENT_STATUS, -- 当前状态
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, -- 医院SOID
    m.SYS_SOID AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(es.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(es.created_at, es.lake_modified_at) AS CREATED_AT, -- 创建时间
    COALESCE(es.modified_at, es.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'ODS' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(es.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_inp_emr_set_id = es.inp_emr_set_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON es.encounter_id = ie.encounter_id
    AND es.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON es.inp_emr_set_id = ec.inp_emr_set_id
    AND es.hospital_soid = ec.hospital_soid
LEFT JOIN tmp.tmp_emr_qctag_inp_01_surg sg
    ON ie.encounter_id = sg.source_encounter_id
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
    m.HOSP_SCOPE_SOID = CAST(org.id AS VARCHAR)
    AND COALESCE(es.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND (ec.inp_emr_set_id IS NULL OR COALESCE(ec.lake_del_flag, 0) = 0)
    AND (oi.cli_order_item_id IS NULL OR COALESCE(oi.lake_del_flag, 0) = 0)
    AND (oi.cli_order_item_id IS NULL OR LOWER(COALESCE(oi.order_item_content, '')) ~ '(输血|红细胞|血浆|血小板|自体血|术中输血)')
ORDER BY
    MR_MANAGE_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.EMR_QCTAG_INP t
USING tmp.tmp_emr_qctag_inp_99_final f
WHERE
    t.MR_MANAGE_ID = f.MR_MANAGE_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.EMR_QCTAG_INP
(
    MR_MANAGE_ID, -- 病历文书管理ID
    REQUEST_AT, -- 会诊申请时间
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    MR_SUBMIT_AT, -- 病历提交时间
    HANDOVER_AT, -- 交接班时间
    MR_TYPE_NO, -- 病历类型编号
    MR_TYPE_NAME, -- 病历类型名称
    MR_NAME, -- 病历名称
    SURG_EXEC_ID, -- 手术执行ID
    SURG_END_AT, -- 手术结束时间
    BLD_TRANFUSION_ID, -- 输血标志，98175=是，98176=否；存在输血类医嘱
    ADM_REC_FLAG, -- 入院记录标志
    DISCH_SUM_FLAG, -- 出院小结标志
    BLOOD_EVAL_FLAG, -- 输血评估标志
    BLOOD_EVAL_NORM_FLAG, -- 输血评估规范标志
    OP_PAT_FLAG, -- 手术患者标志
    OP_DAY_HAND_FLAG, -- 手术当日交接班标志
    PREOP_DISC_FLAG, -- 术前讨论完成标志
    SURG_IN_DISC_FLAG, -- 术者参加术前讨论标志
    PLAN_OP_MATCH_FLAG, -- 计划手术与实际手术一致标志
    SURG_MATCH_FLAG, -- 计划术者与实际术者一致标志
    SURG_OVERLAP_FLAG, -- 手术重叠标志
    ANES_OVERLAP_FLAG, -- 麻醉重叠标志
    PREOP_MDT_DISC_FLAG, -- 术前MDT讨论标志
    PREOP_L4_MDT_DISC_FLAG, -- 四级术前MDT讨论标志
    SURG_L4_MDT_COMP_FLAG, -- 四级手术MDT完成标志
    KEY_REC_COMP_FLAG, -- 关键记录完整标志
    KEY_ACT_COMP_FLAG, -- 关键行为完整标志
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
    f.MR_MANAGE_ID AS MR_MANAGE_ID, -- 病历文书管理ID
    f.REQUEST_AT AS REQUEST_AT, -- 会诊申请时间
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.MR_SUBMIT_AT AS MR_SUBMIT_AT, -- 病历提交时间
    f.HANDOVER_AT AS HANDOVER_AT, -- 交接班时间
    f.MR_TYPE_NO AS MR_TYPE_NO, -- 病历类型编号
    f.MR_TYPE_NAME AS MR_TYPE_NAME, -- 病历类型名称
    f.MR_NAME AS MR_NAME, -- 病历名称
    f.SURG_EXEC_ID AS SURG_EXEC_ID, -- 手术执行ID
    f.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    f.BLD_TRANFUSION_ID AS BLD_TRANFUSION_ID, -- 输血标志，98175=是，98176=否；存在输血类医嘱
    f.ADM_REC_FLAG AS ADM_REC_FLAG, -- 入院记录标志
    f.DISCH_SUM_FLAG AS DISCH_SUM_FLAG, -- 出院小结标志
    f.BLOOD_EVAL_FLAG AS BLOOD_EVAL_FLAG, -- 输血评估标志
    f.BLOOD_EVAL_NORM_FLAG AS BLOOD_EVAL_NORM_FLAG, -- 输血评估规范标志
    f.OP_PAT_FLAG AS OP_PAT_FLAG, -- 手术患者标志
    f.OP_DAY_HAND_FLAG AS OP_DAY_HAND_FLAG, -- 手术当日交接班标志
    f.PREOP_DISC_FLAG AS PREOP_DISC_FLAG, -- 术前讨论完成标志
    f.SURG_IN_DISC_FLAG AS SURG_IN_DISC_FLAG, -- 术者参加术前讨论标志
    f.PLAN_OP_MATCH_FLAG AS PLAN_OP_MATCH_FLAG, -- 计划手术与实际手术一致标志
    f.SURG_MATCH_FLAG AS SURG_MATCH_FLAG, -- 计划术者与实际术者一致标志
    f.SURG_OVERLAP_FLAG AS SURG_OVERLAP_FLAG, -- 手术重叠标志
    f.ANES_OVERLAP_FLAG AS ANES_OVERLAP_FLAG, -- 麻醉重叠标志
    f.PREOP_MDT_DISC_FLAG AS PREOP_MDT_DISC_FLAG, -- 术前MDT讨论标志
    f.PREOP_L4_MDT_DISC_FLAG AS PREOP_L4_MDT_DISC_FLAG, -- 四级术前MDT讨论标志
    f.SURG_L4_MDT_COMP_FLAG AS SURG_L4_MDT_COMP_FLAG, -- 四级手术MDT完成标志
    f.KEY_REC_COMP_FLAG AS KEY_REC_COMP_FLAG, -- 关键记录完整标志
    f.KEY_ACT_COMP_FLAG AS KEY_ACT_COMP_FLAG, -- 关键行为完整标志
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
FROM tmp.tmp_emr_qctag_inp_99_final f
;

