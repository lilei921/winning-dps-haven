-- group: QC-医疗服务能力与医院质量安全
-- job_id: 503592431649286147
-- job_name: INP_QCTAG_DX_60
-- job_update_time: 2026-07-03 14:18:38
-- exported_at: 2026-07-07T10:28:13
-- ============================================================
-- INP_QCTAG_DX 抽取脚本
-- 服务能力与质量安全
-- 源库 HDW ods schema
-- 目标库 HDW public schema
-- 口径 不使用病案表，住院诊断来自 ods_win60.inp_patient_enc_diagnosis
-- ============================================================
DROP TABLE IF EXISTS tmp_inp_qctag_dx_99_final;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_03_flags;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_03_flag_text;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_02_surg;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_01_base;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_main;

CREATE TEMP TABLE tmp_inp_qctag_dx_main
(
    DIAGNOSIS_ID varchar(64),
    DIAGNOSIS_ID_NUM numeric,
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_NUM numeric,
    SOURCE_HOSPITAL_SOID numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp_inp_qctag_dx_main
(
    DIAGNOSIS_ID,
    DIAGNOSIS_ID_NUM,
    ENCOUNTER_ID,
    ENCOUNTER_ID_NUM,
    SOURCE_HOSPITAL_SOID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(dx.patient_encounter_diagnosis_id AS VARCHAR) AS DIAGNOSIS_ID,
    dx.patient_encounter_diagnosis_id AS DIAGNOSIS_ID_NUM,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
(
    SELECT
        dx.patient_encounter_diagnosis_id
    FROM ods_win60.inp_patient_enc_diagnosis dx
    WHERE
        dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION ALL
    SELECT
        dx.patient_encounter_diagnosis_id
    FROM ods_win60.inpatient_encounter ie
    INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
        ON dx.encounter_id = ie.encounter_id
        AND dx.hospital_soid = ie.hospital_soid
    WHERE
        ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION ALL
    SELECT
        dx.patient_encounter_diagnosis_id
    FROM ods_win60.inpatient_record ir
    INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
        ON dx.encounter_id = ir.encounter_id
        AND dx.hospital_soid = ir.hospital_soid
    WHERE
        ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    UNION ALL
    SELECT
        dx.patient_encounter_diagnosis_id
    FROM (
    SELECT
        CASE WHEN op.regoptid ~ '^\d+(\.\d+)?$' THEN op.regoptid::numeric ELSE NULL END AS clibasic_surg_enc_info_id,
        op.regoptid AS surg_exec_id,
        CASE WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' THEN op.inhospitalno::numeric ELSE NULL END AS encounter_id,
        CASE WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' THEN op.inhospitalno::numeric ELSE NULL END AS source_encounter_id,
        CASE WHEN op.beid ~ '^\d+(\.\d+)?$' THEN op.beid::numeric ELSE NULL END AS hospital_soid,
        CASE WHEN op.beid ~ '^\d+(\.\d+)?$' THEN op.beid::numeric ELSE NULL END AS source_hospital_soid,
        COALESCE(opt.operdefid, op.designedoptcode, op.regoptid) AS surgery_no,
        COALESCE(opt.operdefid, op.designedoptcode, op.regoptid) AS surg_oprt_code,
        COALESCE(opt.operdefid, op.designedoptcode, op.regoptid) AS surg_oprt_no,
        COALESCE(opt.editname, opt.name, op.designedoptname) AS surgery_name,
        COALESCE(opt.editname, opt.name, op.designedoptname) AS surgery_ext_name,
        COALESCE(opt.editname, opt.name, op.designedoptname) AS surg_oprt_name,
        CASE WHEN op.optlevel ~ '^\d+(\.\d+)?$' THEN op.optlevel::numeric ELSE NULL END AS surgery_level_code,
        CASE op.optlevel
            WHEN '1' THEN '一级手术'
            WHEN '2' THEN '二级手术'
            WHEN '3' THEN '三级手术'
            WHEN '4' THEN '四级手术'
            ELSE op.optlevel
        END AS surgery_level_name,
        op.cutlevel AS surg_type_code,
        op.cutlevel AS surg_type_no,
        CASE op.cutlevel
            WHEN '1' THEN 'I类切口'
            WHEN '2' THEN 'II类切口'
            WHEN '3' THEN 'III类切口'
            WHEN '4' THEN 'IV类切口'
            ELSE op.cutlevel
        END AS surg_type_name,
        CASE WHEN op.deptid ~ '^\d+(\.\d+)?$' THEN op.deptid::numeric ELSE NULL END AS current_dept_id,
        op.deptid AS current_dept_no,
        op.deptname AS current_dept_name,
        op.operatorid AS surgery_chief_id,
        op.operatorid AS surgery_chief_no,
        op.operatorname AS surgery_chief_name,
        CASE
            WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
            WHEN op.opertime IS NOT NULL THEN op.opertime
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            ELSE NULL
        END AS surgery_start_at,
        CASE
            WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
            WHEN op.opertime IS NOT NULL THEN op.opertime
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            ELSE NULL
        END AS surg_start_at,
        CASE
            WHEN NULLIF(ana.operendtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operendtime, '')::timestamp
            ELSE NULL
        END AS surgery_end_at,
        CASE
            WHEN NULLIF(ana.operendtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operendtime, '')::timestamp
            ELSE NULL
        END AS surg_end_at,
        CASE
            WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
            ELSE NULL
        END AS first_puncture_at,
        CASE
            WHEN NULLIF(ana.operendtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operendtime, '')::timestamp
            ELSE NULL
        END AS first_reperfusion_at,
        CASE
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            WHEN NULLIF(op.createtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime, '')::timestamp
            ELSE op.lake_modified_at
        END AS created_at,
        GREATEST(COALESCE(op.lake_modified_at, TIMESTAMP '1900-01-01'), COALESCE(ana.lake_modified_at, TIMESTAMP '1900-01-01')) AS lake_modified_at,
        COALESCE(op.lake_del_flag, 0) AS lake_del_flag,
        COALESCE(op.lake_del_flag, 0) AS is_del,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS complication_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS has_complication,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS surg_infect_flag,
        0 AS death_flag,
        NULL::numeric AS actual_inpat_days,
        1 AS has_surgery,
        CASE WHEN op.optlevel = '4' THEN 1 ELSE 0 END AS has_l4,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%取栓%', '%再通%', '%再灌注%', '%血管内治疗%']) THEN 1 ELSE 0 END AS has_recanalization,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%癫痫%手术%', '%病灶切除%', '%致痫灶%']) THEN 1 ELSE 0 END AS has_ep_surgery,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%DBS%', '%脑深部电刺激%']) THEN 1 ELSE 0 END AS has_dbs,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%肾%穿刺%', '%肾活检%']) THEN 1 ELSE 0 END AS ren_biopsy_flag,
        CASE
            WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%肾%穿刺%', '%肾活检%']) THEN
                CASE
                    WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
                    ELSE op.opertime
                END
            ELSE NULL
        END AS ren_biopsy_at,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS iga_biopsy_sev_compl_flag
    FROM ods_wn_sm.th_busi_operation_info op
    LEFT JOIN (
        SELECT
            regoptid,
            MIN(NULLIF(operstarttime, '')) AS operstarttime,
            MAX(NULLIF(operendtime, '')) AS operendtime,
            MAX(lake_modified_at) AS lake_modified_at,
            MIN(anarecordid) AS anarecordid
        FROM ods_wn_sm.th_busi_doc_anaes_rec
        GROUP BY regoptid
    ) ana ON op.regoptid = ana.regoptid
    LEFT JOIN (
        SELECT
            docid,
            MAX(operdefid) AS operdefid,
            MAX(name) AS name,
            MAX(editname) AS editname
        FROM ods_wn_sm.th_busi_evt_opt_opername
        GROUP BY docid
    ) opt ON opt.docid = ana.anarecordid
) sg
    INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
        ON dx.encounter_id = sg.encounter_id
        AND dx.hospital_soid = sg.hospital_soid
    WHERE
        sg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
) k
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON dx.patient_encounter_diagnosis_id = k.patient_encounter_diagnosis_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON dx.encounter_id = ie.encounter_id
    AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0';

CREATE INDEX idx_tmp_inp_qctag_dx_main_key
    ON tmp_inp_qctag_dx_main (DIAGNOSIS_ID, SYS_SOID, HOSP_SCOPE_SOID);

CREATE INDEX idx_tmp_inp_qctag_dx_main_diag_src
    ON tmp_inp_qctag_dx_main (DIAGNOSIS_ID_NUM, SOURCE_HOSPITAL_SOID);

CREATE INDEX idx_tmp_inp_qctag_dx_main_enc_src
    ON tmp_inp_qctag_dx_main (ENCOUNTER_ID_NUM, SOURCE_HOSPITAL_SOID);

ANALYZE tmp_inp_qctag_dx_main;

CREATE TEMP TABLE tmp_inp_qctag_dx_01_base
(
    DIAGNOSIS_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_NUM numeric,
    SOURCE_HOSPITAL_SOID numeric,
    DIAGNOSIS_AT TIMESTAMP,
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
    ADMISSION_CONDITION_NO varchar(64),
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
    LOCAL_TABLE_CREATED_AT varchar(64),
    DX_TEXT text
);

INSERT INTO tmp_inp_qctag_dx_01_base
(
    DIAGNOSIS_ID,
    ENCOUNTER_ID,
    ENCOUNTER_ID_NUM,
    SOURCE_HOSPITAL_SOID,
    DIAGNOSIS_AT,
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
    ADMISSION_CONDITION_NO,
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
    LOCAL_TABLE_CREATED_AT,
    DX_TEXT
)
SELECT
    m.DIAGNOSIS_ID AS DIAGNOSIS_ID,
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_NUM AS ENCOUNTER_ID_NUM,
    m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
    dx.diagnosis_date AS DIAGNOSIS_AT,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id) AS VARCHAR) AS PERSON_ID,
    COALESCE(ir.full_name, ie.full_name) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS DATE) AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(dx.input_at, dx.diagnosis_date, dx.modified_at, dx.created_at) AS RECORD_AT,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
    ie.current_dept_no AS ADMIT_DEPT_NO,
    ie.current_dept_name AS ADMIT_DEPT_NAME,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
    ie.current_dept_no AS DISCH_DEPT_NO,
    ie.current_dept_name AS DISCH_DEPT_NAME,
    CAST(dx.diagnosis_doctor_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
    CAST(dx.diagnosis_doctor_id AS VARCHAR) AS ATTENDING_DOCTOR_NO,
    COALESCE(CAST(dx.diagnosis_doctor_id AS VARCHAR), 'NA') AS ATTENDING_DOCTOR_NAME,
    COALESCE(dx.diagnosis_no, CAST(dx.diagnosis_code AS VARCHAR)) AS PRIMARY_DIAG_NO,
    dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
    CAST(dx.admission_condition_code AS VARCHAR) AS ADMISSION_CONDITION_NO,
    status_vs.value_desc AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(dx.lake_del_flag, dx.is_del, ie.lake_del_flag, ie.is_del, 0) AS SMALLINT) AS IS_DEL,
    dx.created_at AS CREATED_AT,
    dx.modified_at AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    Clock_Timestamp() AS LOCAL_CREATED_AT,
    Clock_Timestamp() AS LOCAL_MODIFIED_AT,
    CAST(dx.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT,
    CONCAT_WS(' ', dx.diagnosis_no, dx.diagnosis_code, dx.diagnosis_desc, dx.diagnosis_prefix_name, dx.diagnosis_suffix_name) AS DX_TEXT
FROM tmp_inp_qctag_dx_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.DIAGNOSIS_ID_NUM = dx.patient_encounter_diagnosis_id
    AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
    ON dx.encounter_id = ie.encounter_id
    AND dx.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set status_vs
    ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
    COALESCE(dx.is_del, 0) = 0
    AND COALESCE(ie.is_del, 0) = 0
    AND (ir.encounter_id IS NULL OR COALESCE(ir.is_del, 0) = 0);

CREATE INDEX idx_tmp_inp_qctag_dx_01_key
    ON tmp_inp_qctag_dx_01_base (DIAGNOSIS_ID, SYS_SOID, HOSP_SCOPE_SOID);

CREATE INDEX idx_tmp_inp_qctag_dx_01_enc
    ON tmp_inp_qctag_dx_01_base (ENCOUNTER_ID);

ANALYZE tmp_inp_qctag_dx_01_base;

CREATE TEMP TABLE tmp_inp_qctag_dx_02_surg
(
    ENCOUNTER_ID varchar(64),
    OP_PAT_FLAG varchar(8)
);

INSERT INTO tmp_inp_qctag_dx_02_surg
(
    ENCOUNTER_ID,
    OP_PAT_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE WHEN COUNT(CASE WHEN COALESCE(sg.is_del, 0) = 0 THEN sg.clibasic_surg_enc_info_id END) > 0 THEN '98175' ELSE '98176' END AS OP_PAT_FLAG
FROM tmp_inp_qctag_dx_main m
LEFT JOIN (
    SELECT
        CASE WHEN op.regoptid ~ '^\d+(\.\d+)?$' THEN op.regoptid::numeric ELSE NULL END AS clibasic_surg_enc_info_id,
        op.regoptid AS surg_exec_id,
        CASE WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' THEN op.inhospitalno::numeric ELSE NULL END AS encounter_id,
        CASE WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' THEN op.inhospitalno::numeric ELSE NULL END AS source_encounter_id,
        CASE WHEN op.beid ~ '^\d+(\.\d+)?$' THEN op.beid::numeric ELSE NULL END AS hospital_soid,
        CASE WHEN op.beid ~ '^\d+(\.\d+)?$' THEN op.beid::numeric ELSE NULL END AS source_hospital_soid,
        COALESCE(opt.operdefid, op.designedoptcode, op.regoptid) AS surgery_no,
        COALESCE(opt.operdefid, op.designedoptcode, op.regoptid) AS surg_oprt_code,
        COALESCE(opt.operdefid, op.designedoptcode, op.regoptid) AS surg_oprt_no,
        COALESCE(opt.editname, opt.name, op.designedoptname) AS surgery_name,
        COALESCE(opt.editname, opt.name, op.designedoptname) AS surgery_ext_name,
        COALESCE(opt.editname, opt.name, op.designedoptname) AS surg_oprt_name,
        CASE WHEN op.optlevel ~ '^\d+(\.\d+)?$' THEN op.optlevel::numeric ELSE NULL END AS surgery_level_code,
        CASE op.optlevel
            WHEN '1' THEN '一级手术'
            WHEN '2' THEN '二级手术'
            WHEN '3' THEN '三级手术'
            WHEN '4' THEN '四级手术'
            ELSE op.optlevel
        END AS surgery_level_name,
        op.cutlevel AS surg_type_code,
        op.cutlevel AS surg_type_no,
        CASE op.cutlevel
            WHEN '1' THEN 'I类切口'
            WHEN '2' THEN 'II类切口'
            WHEN '3' THEN 'III类切口'
            WHEN '4' THEN 'IV类切口'
            ELSE op.cutlevel
        END AS surg_type_name,
        CASE WHEN op.deptid ~ '^\d+(\.\d+)?$' THEN op.deptid::numeric ELSE NULL END AS current_dept_id,
        op.deptid AS current_dept_no,
        op.deptname AS current_dept_name,
        op.operatorid AS surgery_chief_id,
        op.operatorid AS surgery_chief_no,
        op.operatorname AS surgery_chief_name,
        CASE
            WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
            WHEN op.opertime IS NOT NULL THEN op.opertime
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            ELSE NULL
        END AS surgery_start_at,
        CASE
            WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
            WHEN op.opertime IS NOT NULL THEN op.opertime
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            ELSE NULL
        END AS surg_start_at,
        CASE
            WHEN NULLIF(ana.operendtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operendtime, '')::timestamp
            ELSE NULL
        END AS surgery_end_at,
        CASE
            WHEN NULLIF(ana.operendtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operendtime, '')::timestamp
            ELSE NULL
        END AS surg_end_at,
        CASE
            WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
            ELSE NULL
        END AS first_puncture_at,
        CASE
            WHEN NULLIF(ana.operendtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operendtime, '')::timestamp
            ELSE NULL
        END AS first_reperfusion_at,
        CASE
            WHEN NULLIF(op.createtime2, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime2, '')::timestamp
            WHEN NULLIF(op.createtime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(op.createtime, '')::timestamp
            ELSE op.lake_modified_at
        END AS created_at,
        GREATEST(COALESCE(op.lake_modified_at, TIMESTAMP '1900-01-01'), COALESCE(ana.lake_modified_at, TIMESTAMP '1900-01-01')) AS lake_modified_at,
        COALESCE(op.lake_del_flag, 0) AS lake_del_flag,
        COALESCE(op.lake_del_flag, 0) AS is_del,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS complication_flag,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS has_complication,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS surg_infect_flag,
        0 AS death_flag,
        NULL::numeric AS actual_inpat_days,
        1 AS has_surgery,
        CASE WHEN op.optlevel = '4' THEN 1 ELSE 0 END AS has_l4,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%取栓%', '%再通%', '%再灌注%', '%血管内治疗%']) THEN 1 ELSE 0 END AS has_recanalization,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%癫痫%手术%', '%病灶切除%', '%致痫灶%']) THEN 1 ELSE 0 END AS has_ep_surgery,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%DBS%', '%脑深部电刺激%']) THEN 1 ELSE 0 END AS has_dbs,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%肾%穿刺%', '%肾活检%']) THEN 1 ELSE 0 END AS ren_biopsy_flag,
        CASE
            WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%肾%穿刺%', '%肾活检%']) THEN
                CASE
                    WHEN NULLIF(ana.operstarttime, '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' THEN NULLIF(ana.operstarttime, '')::timestamp
                    ELSE op.opertime
                END
            ELSE NULL
        END AS ren_biopsy_at,
        CASE WHEN COALESCE(NULLIF(op.infectdiagnose, ''), '') <> '' THEN 1 ELSE 0 END AS iga_biopsy_sev_compl_flag
    FROM ods_wn_sm.th_busi_operation_info op
    LEFT JOIN (
        SELECT
            regoptid,
            MIN(NULLIF(operstarttime, '')) AS operstarttime,
            MAX(NULLIF(operendtime, '')) AS operendtime,
            MAX(lake_modified_at) AS lake_modified_at,
            MIN(anarecordid) AS anarecordid
        FROM ods_wn_sm.th_busi_doc_anaes_rec
        GROUP BY regoptid
    ) ana ON op.regoptid = ana.regoptid
    LEFT JOIN (
        SELECT
            docid,
            MAX(operdefid) AS operdefid,
            MAX(name) AS name,
            MAX(editname) AS editname
        FROM ods_wn_sm.th_busi_evt_opt_opername
        GROUP BY docid
    ) opt ON opt.docid = ana.anarecordid
) sg
    ON m.ENCOUNTER_ID_NUM = sg.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = sg.hospital_soid
GROUP BY
    m.ENCOUNTER_ID;

CREATE TEMP TABLE tmp_inp_qctag_dx_03_flags
(
    DIAGNOSIS_ID varchar(64),
    POST_PE_FLAG varchar(8),
    POST_DVT_FLAG varchar(8),
    POST_SEPSIS_FLAG varchar(8),
    POST_HEMOR_FLAG varchar(8),
    POST_DEHISC_FLAG varchar(8),
    POST_SUDDEN_FLAG varchar(8),
    POST_RESP_FAIL_FLAG varchar(8),
    POST_METAB_DIS_FLAG varchar(8),
    OP_REL_INFECT_FLAG varchar(8),
    OP_FOREIGN_FLAG varchar(8),
    ANES_COMP_FLAG varchar(8),
    POST_PULM_DIS_FLAG varchar(8),
    OP_PUNCT_INJ_FLAG varchar(8),
    POST_AKI_FLAG varchar(8),
    POST_DIGEST_COMP_FLAG varchar(8),
    POST_CIRC_COMP_FLAG varchar(8),
    POST_NEURO_COMP_FLAG varchar(8),
    POST_EYE_COMP_FLAG varchar(8),
    POST_EAR_COMP_FLAG varchar(8),
    POST_MUSC_COMP_FLAG varchar(8),
    POST_URO_COMP_FLAG varchar(8),
    POST_ORAL_COMP_FLAG varchar(8),
    IMPL_COMP_FLAG varchar(8),
    CV_IMPL_COMP_FLAG varchar(8),
    GU_IMPL_COMP_FLAG varchar(8),
    ORT_IMPL_COMP_FLAG varchar(8),
    OTH_IMPL_COMP_FLAG varchar(8),
    TRANS_COMP_FLAG varchar(8),
    REPLAMP_COMP_FLAG varchar(8),
    OTH_OP_COMP_FLAG varchar(8),
    NEONAT_TRAUMA_FLAG varchar(8),
    VAG_DELIV_COMP_FLAG varchar(8),
    CS_DELIV_COMP_FLAG varchar(8),
    PRESS_INJ_FLAG varchar(8),
    INFUS_RX_FLAG varchar(8),
    TRFUS_RX_FLAG varchar(8),
    IATRO_PTX_FLAG varchar(8),
    FALL_HIP_FRACT_FLAG varchar(8),
    ICU_VAP_FLAG varchar(8),
    ICU_CLABSI_FLAG varchar(8),
    ICU_CAUTI_FLAG varchar(8),
    DRUG_AE_FLAG varchar(8),
    ABX_AE_FLAG varchar(8),
    ANTIDIAB_AE_FLAG varchar(8),
    CHEMO_AE_FLAG varchar(8),
    ANTICOAG_AE_FLAG varchar(8),
    ANALG_AE_FLAG varchar(8),
    CARDIOVAS_AE_FLAG varchar(8),
    CONTRAST_AE_FLAG varchar(8)
);

CREATE TEMP TABLE tmp_inp_qctag_dx_03_flag_text AS
SELECT
    DIAGNOSIS_ID,
    COALESCE(DX_TEXT, '') AS DX_TEXT
FROM tmp_inp_qctag_dx_01_base;

ANALYZE tmp_inp_qctag_dx_03_flag_text;

INSERT INTO tmp_inp_qctag_dx_03_flags
(
    DIAGNOSIS_ID,
    POST_PE_FLAG,
    POST_DVT_FLAG,
    POST_SEPSIS_FLAG,
    POST_HEMOR_FLAG,
    POST_DEHISC_FLAG,
    POST_SUDDEN_FLAG,
    POST_RESP_FAIL_FLAG,
    POST_METAB_DIS_FLAG,
    OP_REL_INFECT_FLAG,
    OP_FOREIGN_FLAG,
    ANES_COMP_FLAG,
    POST_PULM_DIS_FLAG,
    OP_PUNCT_INJ_FLAG,
    POST_AKI_FLAG,
    POST_DIGEST_COMP_FLAG,
    POST_CIRC_COMP_FLAG,
    POST_NEURO_COMP_FLAG,
    POST_EYE_COMP_FLAG,
    POST_EAR_COMP_FLAG,
    POST_MUSC_COMP_FLAG,
    POST_URO_COMP_FLAG,
    POST_ORAL_COMP_FLAG,
    IMPL_COMP_FLAG,
    CV_IMPL_COMP_FLAG,
    GU_IMPL_COMP_FLAG,
    ORT_IMPL_COMP_FLAG,
    OTH_IMPL_COMP_FLAG,
    TRANS_COMP_FLAG,
    REPLAMP_COMP_FLAG,
    OTH_OP_COMP_FLAG,
    NEONAT_TRAUMA_FLAG,
    VAG_DELIV_COMP_FLAG,
    CS_DELIV_COMP_FLAG,
    PRESS_INJ_FLAG,
    INFUS_RX_FLAG,
    TRFUS_RX_FLAG,
    IATRO_PTX_FLAG,
    FALL_HIP_FRACT_FLAG,
    ICU_VAP_FLAG,
    ICU_CLABSI_FLAG,
    ICU_CAUTI_FLAG,
    DRUG_AE_FLAG,
    ABX_AE_FLAG,
    ANTIDIAB_AE_FLAG,
    CHEMO_AE_FLAG,
    ANTICOAG_AE_FLAG,
    ANALG_AE_FLAG,
    CARDIOVAS_AE_FLAG,
    CONTRAST_AE_FLAG
)
SELECT
    dx.DIAGNOSIS_ID AS DIAGNOSIS_ID,
    CASE WHEN dx.DX_TEXT ~* '(肺栓塞|pulmonary embol|I26)' THEN '98175' ELSE '98176' END AS POST_PE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(深静脉血栓|DVT|I80\.2|I82)' THEN '98175' ELSE '98176' END AS POST_DVT_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(脓毒|败血|sepsis|A40|A41)' THEN '98175' ELSE '98176' END AS POST_SEPSIS_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(出血|血肿|hemorr|T81\.0)' THEN '98175' ELSE '98176' END AS POST_HEMOR_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(裂开|切口裂|T81\.3)' THEN '98175' ELSE '98176' END AS POST_DEHISC_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(猝死|突然死亡)' THEN '98175' ELSE '98176' END AS POST_SUDDEN_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(呼吸衰竭|J96)' THEN '98175' ELSE '98176' END AS POST_RESP_FAIL_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(代谢紊乱|电解质紊乱|E87)' THEN '98175' ELSE '98176' END AS POST_METAB_DIS_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(术后感染|手术.*感染|操作.*感染|T81\.4)' THEN '98175' ELSE '98176' END AS OP_REL_INFECT_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(异物遗留|T81\.5)' THEN '98175' ELSE '98176' END AS OP_FOREIGN_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(麻醉.*并发|麻醉意外|T88\.2|T88\.5)' THEN '98175' ELSE '98176' END AS ANES_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(肺部感染|肺炎|肺不张|肺功能不全|J18|J98)' THEN '98175' ELSE '98176' END AS POST_PULM_DIS_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(穿刺伤|撕裂伤|T81\.2)' THEN '98175' ELSE '98176' END AS OP_PUNCT_INJ_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(急性肾|肾衰|肾损伤|N17)' THEN '98175' ELSE '98176' END AS POST_AKI_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(消化|肠梗阻|胃肠|K91)' THEN '98175' ELSE '98176' END AS POST_DIGEST_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(循环|心衰|心肌梗死|休克|I21|I50|R57)' THEN '98175' ELSE '98176' END AS POST_CIRC_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(神经|脑卒中|脑梗|脑出血|G97|I63|I61)' THEN '98175' ELSE '98176' END AS POST_NEURO_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(眼|H59)' THEN '98175' ELSE '98176' END AS POST_EYE_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(耳|H95)' THEN '98175' ELSE '98176' END AS POST_EAR_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(肌肉|骨骼|M96)' THEN '98175' ELSE '98176' END AS POST_MUSC_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(泌尿|尿路|N99)' THEN '98175' ELSE '98176' END AS POST_URO_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(口腔|牙|K08)' THEN '98175' ELSE '98176' END AS POST_ORAL_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(植入物|置入物|T82|T83|T84|T85)' THEN '98175' ELSE '98176' END AS IMPL_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(心血管.*植入|T82)' THEN '98175' ELSE '98176' END AS CV_IMPL_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(泌尿.*植入|生殖.*植入|T83)' THEN '98175' ELSE '98176' END AS GU_IMPL_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(骨科.*植入|关节.*假体|T84)' THEN '98175' ELSE '98176' END AS ORT_IMPL_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(其他.*植入|T85)' THEN '98175' ELSE '98176' END AS OTH_IMPL_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(移植.*并发|T86)' THEN '98175' ELSE '98176' END AS TRANS_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(再植|移植物)' THEN '98175' ELSE '98176' END AS REPLAMP_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(手术并发|术后并发|操作并发|T81)' THEN '98175' ELSE '98176' END AS OTH_OP_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(新生儿.*产伤|P10|P11|P12|P13|P14|P15)' THEN '98175' ELSE '98176' END AS NEONAT_TRAUMA_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(阴道分娩.*并发|O70|O71)' THEN '98175' ELSE '98176' END AS VAG_DELIV_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(剖宫产.*并发|O82|O75)' THEN '98175' ELSE '98176' END AS CS_DELIV_COMP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(压力性损伤|压疮|L89)' THEN '98175' ELSE '98176' END AS PRESS_INJ_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(输液反应|T80\.8)' THEN '98175' ELSE '98176' END AS INFUS_RX_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(输血反应|T80)' THEN '98175' ELSE '98176' END AS TRFUS_RX_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(医源性气胸|J95\.8|J95)' THEN '98175' ELSE '98176' END AS IATRO_PTX_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(跌倒.*髋|髋部骨折|S72)' THEN '98175' ELSE '98176' END AS FALL_HIP_FRACT_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(呼吸机相关肺炎|VAP)' THEN '98175' ELSE '98176' END AS ICU_VAP_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(中心静脉导管.*感染|CLABSI)' THEN '98175' ELSE '98176' END AS ICU_CLABSI_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(导尿管.*尿路感染|CAUTI)' THEN '98175' ELSE '98176' END AS ICU_CAUTI_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(药物不良|药品不良|药物反应|T88\.7)' THEN '98175' ELSE '98176' END AS DRUG_AE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(抗菌药|抗生素).*不良' THEN '98175' ELSE '98176' END AS ABX_AE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(降糖药|胰岛素).*不良' THEN '98175' ELSE '98176' END AS ANTIDIAB_AE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(化疗|抗肿瘤药).*不良' THEN '98175' ELSE '98176' END AS CHEMO_AE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(抗凝|华法林|肝素).*不良' THEN '98175' ELSE '98176' END AS ANTICOAG_AE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(镇痛|止痛|阿片).*不良' THEN '98175' ELSE '98176' END AS ANALG_AE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(心血管药|降压药|强心药).*不良' THEN '98175' ELSE '98176' END AS CARDIOVAS_AE_FLAG,
    CASE WHEN dx.DX_TEXT ~* '(造影剂|对比剂).*不良' THEN '98175' ELSE '98176' END AS CONTRAST_AE_FLAG
FROM tmp_inp_qctag_dx_03_flag_text dx
WHERE dx.DX_TEXT ~* '(?:(肺栓塞|pulmonary embol|I26))|(?:(深静脉血栓|DVT|I80\.2|I82))|(?:(脓毒|败血|sepsis|A40|A41))|(?:(出血|血肿|hemorr|T81\.0))|(?:(裂开|切口裂|T81\.3))|(?:(猝死|突然死亡))|(?:(呼吸衰竭|J96))|(?:(代谢紊乱|电解质紊乱|E87))|(?:(术后感染|手术.*感染|操作.*感染|T81\.4))|(?:(异物遗留|T81\.5))|(?:(麻醉.*并发|麻醉意外|T88\.2|T88\.5))|(?:(肺部感染|肺炎|肺不张|肺功能不全|J18|J98))|(?:(穿刺伤|撕裂伤|T81\.2))|(?:(急性肾|肾衰|肾损伤|N17))|(?:(消化|肠梗阻|胃肠|K91))|(?:(循环|心衰|心肌梗死|休克|I21|I50|R57))|(?:(神经|脑卒中|脑梗|脑出血|G97|I63|I61))|(?:(眼|H59))|(?:(耳|H95))|(?:(肌肉|骨骼|M96))|(?:(泌尿|尿路|N99))|(?:(口腔|牙|K08))|(?:(植入物|置入物|T82|T83|T84|T85))|(?:(心血管.*植入|T82))|(?:(泌尿.*植入|生殖.*植入|T83))|(?:(骨科.*植入|关节.*假体|T84))|(?:(其他.*植入|T85))|(?:(移植.*并发|T86))|(?:(再植|移植物))|(?:(手术并发|术后并发|操作并发|T81))|(?:(新生儿.*产伤|P10|P11|P12|P13|P14|P15))|(?:(阴道分娩.*并发|O70|O71))|(?:(剖宫产.*并发|O82|O75))|(?:(压力性损伤|压疮|L89))|(?:(输液反应|T80\.8))|(?:(输血反应|T80))|(?:(医源性气胸|J95\.8|J95))|(?:(跌倒.*髋|髋部骨折|S72))|(?:(呼吸机相关肺炎|VAP))|(?:(中心静脉导管.*感染|CLABSI))|(?:(导尿管.*尿路感染|CAUTI))|(?:(药物不良|药品不良|药物反应|T88\.7))|(?:(抗菌药|抗生素).*不良)|(?:(降糖药|胰岛素).*不良)|(?:(化疗|抗肿瘤药).*不良)|(?:(抗凝|华法林|肝素).*不良)|(?:(镇痛|止痛|阿片).*不良)|(?:(心血管药|降压药|强心药).*不良)|(?:(造影剂|对比剂).*不良)';

INSERT INTO tmp_inp_qctag_dx_03_flags
SELECT
    ft.DIAGNOSIS_ID,
    '98176','98176','98176','98176','98176','98176','98176','98176','98176','98176',
    '98176','98176','98176','98176','98176','98176','98176','98176','98176','98176',
    '98176','98176','98176','98176','98176','98176','98176','98176','98176','98176',
    '98176','98176','98176','98176','98176','98176','98176','98176','98176','98176',
    '98176','98176','98176','98176','98176','98176','98176','98176','98176'
FROM tmp_inp_qctag_dx_03_flag_text ft
WHERE NOT EXISTS (
    SELECT 1
    FROM tmp_inp_qctag_dx_03_flags f
    WHERE f.DIAGNOSIS_ID = ft.DIAGNOSIS_ID
);

CREATE INDEX idx_tmp_inp_qctag_dx_03_flags_key
    ON tmp_inp_qctag_dx_03_flags (DIAGNOSIS_ID);

ANALYZE tmp_inp_qctag_dx_03_flags;

CREATE TEMP TABLE tmp_inp_qctag_dx_99_final
(
    DIAGNOSIS_ID varchar(64),
    DIAGNOSIS_AT TIMESTAMP,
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
    ADMISSION_CONDITION_NO varchar(64),
    NO_COMP_FLAG varchar(8),
    OP_PAT_FLAG varchar(8),
    POST_PE_FLAG varchar(8),
    POST_DVT_FLAG varchar(8),
    POST_SEPSIS_FLAG varchar(8),
    POST_HEMOR_FLAG varchar(8),
    POST_DEHISC_FLAG varchar(8),
    POST_SUDDEN_FLAG varchar(8),
    POST_RESP_FAIL_FLAG varchar(8),
    POST_METAB_DIS_FLAG varchar(8),
    OP_REL_INFECT_FLAG varchar(8),
    OP_FOREIGN_FLAG varchar(8),
    ANES_COMP_FLAG varchar(8),
    POST_PULM_DIS_FLAG varchar(8),
    OP_PUNCT_INJ_FLAG varchar(8),
    POST_AKI_FLAG varchar(8),
    POST_DIGEST_COMP_FLAG varchar(8),
    POST_CIRC_COMP_FLAG varchar(8),
    POST_NEURO_COMP_FLAG varchar(8),
    POST_EYE_COMP_FLAG varchar(8),
    POST_EAR_COMP_FLAG varchar(8),
    POST_MUSC_COMP_FLAG varchar(8),
    POST_URO_COMP_FLAG varchar(8),
    POST_ORAL_COMP_FLAG varchar(8),
    IMPL_COMP_FLAG varchar(8),
    CV_IMPL_COMP_FLAG varchar(8),
    GU_IMPL_COMP_FLAG varchar(8),
    ORT_IMPL_COMP_FLAG varchar(8),
    OTH_IMPL_COMP_FLAG varchar(8),
    TRANS_COMP_FLAG varchar(8),
    REPLAMP_COMP_FLAG varchar(8),
    OTH_OP_COMP_FLAG varchar(8),
    NEONAT_TRAUMA_FLAG varchar(8),
    VAG_DELIV_COMP_FLAG varchar(8),
    CS_DELIV_COMP_FLAG varchar(8),
    PRESS_INJ_FLAG varchar(8),
    INFUS_RX_FLAG varchar(8),
    TRFUS_RX_FLAG varchar(8),
    IATRO_PTX_FLAG varchar(8),
    FALL_HIP_FRACT_FLAG varchar(8),
    ICU_VAP_FLAG varchar(8),
    ICU_CLABSI_FLAG varchar(8),
    ICU_CAUTI_FLAG varchar(8),
    DRUG_AE_FLAG varchar(8),
    ABX_AE_FLAG varchar(8),
    ANTIDIAB_AE_FLAG varchar(8),
    CHEMO_AE_FLAG varchar(8),
    ANTICOAG_AE_FLAG varchar(8),
    ANALG_AE_FLAG varchar(8),
    CARDIOVAS_AE_FLAG varchar(8),
    CONTRAST_AE_FLAG varchar(8),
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

INSERT INTO tmp_inp_qctag_dx_99_final
(
    DIAGNOSIS_ID,
    DIAGNOSIS_AT,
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
    ADMISSION_CONDITION_NO,
    NO_COMP_FLAG,
    OP_PAT_FLAG,
    POST_PE_FLAG,
    POST_DVT_FLAG,
    POST_SEPSIS_FLAG,
    POST_HEMOR_FLAG,
    POST_DEHISC_FLAG,
    POST_SUDDEN_FLAG,
    POST_RESP_FAIL_FLAG,
    POST_METAB_DIS_FLAG,
    OP_REL_INFECT_FLAG,
    OP_FOREIGN_FLAG,
    ANES_COMP_FLAG,
    POST_PULM_DIS_FLAG,
    OP_PUNCT_INJ_FLAG,
    POST_AKI_FLAG,
    POST_DIGEST_COMP_FLAG,
    POST_CIRC_COMP_FLAG,
    POST_NEURO_COMP_FLAG,
    POST_EYE_COMP_FLAG,
    POST_EAR_COMP_FLAG,
    POST_MUSC_COMP_FLAG,
    POST_URO_COMP_FLAG,
    POST_ORAL_COMP_FLAG,
    IMPL_COMP_FLAG,
    CV_IMPL_COMP_FLAG,
    GU_IMPL_COMP_FLAG,
    ORT_IMPL_COMP_FLAG,
    OTH_IMPL_COMP_FLAG,
    TRANS_COMP_FLAG,
    REPLAMP_COMP_FLAG,
    OTH_OP_COMP_FLAG,
    NEONAT_TRAUMA_FLAG,
    VAG_DELIV_COMP_FLAG,
    CS_DELIV_COMP_FLAG,
    PRESS_INJ_FLAG,
    INFUS_RX_FLAG,
    TRFUS_RX_FLAG,
    IATRO_PTX_FLAG,
    FALL_HIP_FRACT_FLAG,
    ICU_VAP_FLAG,
    ICU_CLABSI_FLAG,
    ICU_CAUTI_FLAG,
    DRUG_AE_FLAG,
    ABX_AE_FLAG,
    ANTIDIAB_AE_FLAG,
    CHEMO_AE_FLAG,
    ANTICOAG_AE_FLAG,
    ANALG_AE_FLAG,
    CARDIOVAS_AE_FLAG,
    CONTRAST_AE_FLAG,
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
    b.DIAGNOSIS_ID AS DIAGNOSIS_ID,
    b.DIAGNOSIS_AT AS DIAGNOSIS_AT,
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    b.PERSON_ID AS PERSON_ID,
    b.FULL_NAME AS FULL_NAME,
    b.BIRTH_DATE AS BIRTH_DATE,
    b.GENDER_CODE AS GENDER_CODE,
    b.GENDER_NO AS GENDER_NO,
    b.GENDER_NAME AS GENDER_NAME,
    b.RECORD_AT AS RECORD_AT,
    b.ADMIT_AT AS ADMIT_AT,
    b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
    b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
    b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
    b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
    b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
    b.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
    b.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
    b.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
    b.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
    b.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
    b.ADMISSION_CONDITION_NO AS ADMISSION_CONDITION_NO,
    CASE WHEN d.POST_PE_FLAG = '98176' AND d.POST_DVT_FLAG = '98176' AND d.POST_SEPSIS_FLAG = '98176' AND d.POST_HEMOR_FLAG = '98176' AND d.POST_DEHISC_FLAG = '98176' AND d.POST_SUDDEN_FLAG = '98176' AND d.POST_RESP_FAIL_FLAG = '98176' AND d.POST_METAB_DIS_FLAG = '98176' AND d.OP_REL_INFECT_FLAG = '98176' AND d.OP_FOREIGN_FLAG = '98176' AND d.ANES_COMP_FLAG = '98176' AND d.POST_PULM_DIS_FLAG = '98176' AND d.OP_PUNCT_INJ_FLAG = '98176' AND d.POST_AKI_FLAG = '98176' AND d.POST_DIGEST_COMP_FLAG = '98176' AND d.POST_CIRC_COMP_FLAG = '98176' AND d.POST_NEURO_COMP_FLAG = '98176' AND d.POST_EYE_COMP_FLAG = '98176' AND d.POST_EAR_COMP_FLAG = '98176' AND d.POST_MUSC_COMP_FLAG = '98176' AND d.POST_URO_COMP_FLAG = '98176' AND d.POST_ORAL_COMP_FLAG = '98176' AND d.IMPL_COMP_FLAG = '98176' AND d.CV_IMPL_COMP_FLAG = '98176' AND d.GU_IMPL_COMP_FLAG = '98176' AND d.ORT_IMPL_COMP_FLAG = '98176' AND d.OTH_IMPL_COMP_FLAG = '98176' AND d.TRANS_COMP_FLAG = '98176' AND d.REPLAMP_COMP_FLAG = '98176' AND d.OTH_OP_COMP_FLAG = '98176' AND d.NEONAT_TRAUMA_FLAG = '98176' AND d.VAG_DELIV_COMP_FLAG = '98176' AND d.CS_DELIV_COMP_FLAG = '98176' AND d.PRESS_INJ_FLAG = '98176' AND d.INFUS_RX_FLAG = '98176' AND d.TRFUS_RX_FLAG = '98176' AND d.IATRO_PTX_FLAG = '98176' AND d.FALL_HIP_FRACT_FLAG = '98176' AND d.ICU_VAP_FLAG = '98176' AND d.ICU_CLABSI_FLAG = '98176' AND d.ICU_CAUTI_FLAG = '98176' AND d.DRUG_AE_FLAG = '98176' AND d.ABX_AE_FLAG = '98176' AND d.ANTIDIAB_AE_FLAG = '98176' AND d.CHEMO_AE_FLAG = '98176' AND d.ANTICOAG_AE_FLAG = '98176' AND d.ANALG_AE_FLAG = '98176' AND d.CARDIOVAS_AE_FLAG = '98176' AND d.CONTRAST_AE_FLAG = '98176' THEN '98175' ELSE '98176' END AS NO_COMP_FLAG,
    COALESCE(s.OP_PAT_FLAG, '98176') AS OP_PAT_FLAG,
    d.POST_PE_FLAG AS POST_PE_FLAG,
    d.POST_DVT_FLAG AS POST_DVT_FLAG,
    d.POST_SEPSIS_FLAG AS POST_SEPSIS_FLAG,
    d.POST_HEMOR_FLAG AS POST_HEMOR_FLAG,
    d.POST_DEHISC_FLAG AS POST_DEHISC_FLAG,
    d.POST_SUDDEN_FLAG AS POST_SUDDEN_FLAG,
    d.POST_RESP_FAIL_FLAG AS POST_RESP_FAIL_FLAG,
    d.POST_METAB_DIS_FLAG AS POST_METAB_DIS_FLAG,
    d.OP_REL_INFECT_FLAG AS OP_REL_INFECT_FLAG,
    d.OP_FOREIGN_FLAG AS OP_FOREIGN_FLAG,
    d.ANES_COMP_FLAG AS ANES_COMP_FLAG,
    d.POST_PULM_DIS_FLAG AS POST_PULM_DIS_FLAG,
    d.OP_PUNCT_INJ_FLAG AS OP_PUNCT_INJ_FLAG,
    d.POST_AKI_FLAG AS POST_AKI_FLAG,
    d.POST_DIGEST_COMP_FLAG AS POST_DIGEST_COMP_FLAG,
    d.POST_CIRC_COMP_FLAG AS POST_CIRC_COMP_FLAG,
    d.POST_NEURO_COMP_FLAG AS POST_NEURO_COMP_FLAG,
    d.POST_EYE_COMP_FLAG AS POST_EYE_COMP_FLAG,
    d.POST_EAR_COMP_FLAG AS POST_EAR_COMP_FLAG,
    d.POST_MUSC_COMP_FLAG AS POST_MUSC_COMP_FLAG,
    d.POST_URO_COMP_FLAG AS POST_URO_COMP_FLAG,
    d.POST_ORAL_COMP_FLAG AS POST_ORAL_COMP_FLAG,
    d.IMPL_COMP_FLAG AS IMPL_COMP_FLAG,
    d.CV_IMPL_COMP_FLAG AS CV_IMPL_COMP_FLAG,
    d.GU_IMPL_COMP_FLAG AS GU_IMPL_COMP_FLAG,
    d.ORT_IMPL_COMP_FLAG AS ORT_IMPL_COMP_FLAG,
    d.OTH_IMPL_COMP_FLAG AS OTH_IMPL_COMP_FLAG,
    d.TRANS_COMP_FLAG AS TRANS_COMP_FLAG,
    d.REPLAMP_COMP_FLAG AS REPLAMP_COMP_FLAG,
    d.OTH_OP_COMP_FLAG AS OTH_OP_COMP_FLAG,
    d.NEONAT_TRAUMA_FLAG AS NEONAT_TRAUMA_FLAG,
    d.VAG_DELIV_COMP_FLAG AS VAG_DELIV_COMP_FLAG,
    d.CS_DELIV_COMP_FLAG AS CS_DELIV_COMP_FLAG,
    d.PRESS_INJ_FLAG AS PRESS_INJ_FLAG,
    d.INFUS_RX_FLAG AS INFUS_RX_FLAG,
    d.TRFUS_RX_FLAG AS TRFUS_RX_FLAG,
    d.IATRO_PTX_FLAG AS IATRO_PTX_FLAG,
    d.FALL_HIP_FRACT_FLAG AS FALL_HIP_FRACT_FLAG,
    d.ICU_VAP_FLAG AS ICU_VAP_FLAG,
    d.ICU_CLABSI_FLAG AS ICU_CLABSI_FLAG,
    d.ICU_CAUTI_FLAG AS ICU_CAUTI_FLAG,
    d.DRUG_AE_FLAG AS DRUG_AE_FLAG,
    d.ABX_AE_FLAG AS ABX_AE_FLAG,
    d.ANTIDIAB_AE_FLAG AS ANTIDIAB_AE_FLAG,
    d.CHEMO_AE_FLAG AS CHEMO_AE_FLAG,
    d.ANTICOAG_AE_FLAG AS ANTICOAG_AE_FLAG,
    d.ANALG_AE_FLAG AS ANALG_AE_FLAG,
    d.CARDIOVAS_AE_FLAG AS CARDIOVAS_AE_FLAG,
    d.CONTRAST_AE_FLAG AS CONTRAST_AE_FLAG,
    b.CURRENT_STATUS AS CURRENT_STATUS,
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID AS HOSPITAL_SOID,
    b.SYS_SOID AS SYS_SOID,
    b.IS_DEL AS IS_DEL,
    b.CREATED_AT AS CREATED_AT,
    b.MODIFIED_AT AS MODIFIED_AT,
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    b.IS_SYNC AS IS_SYNC,
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp_inp_qctag_dx_01_base b
LEFT JOIN tmp_inp_qctag_dx_02_surg s
    ON b.ENCOUNTER_ID = s.ENCOUNTER_ID
LEFT JOIN tmp_inp_qctag_dx_03_flags d
    ON b.DIAGNOSIS_ID = d.DIAGNOSIS_ID;

DELETE FROM public.INP_QCTAG_DX t
USING tmp_inp_qctag_dx_99_final f
WHERE
    t.DIAGNOSIS_ID = f.DIAGNOSIS_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

INSERT INTO public.INP_QCTAG_DX
(
    DIAGNOSIS_ID, -- 诊断ID
    DIAGNOSIS_AT, -- 诊断时间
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
    ATTENDING_DOCTOR_ID, -- 诊断医生ID
    ATTENDING_DOCTOR_NO, -- 诊断医生编号
    ATTENDING_DOCTOR_NAME, -- 诊断医生名称
    PRIMARY_DIAG_NO, -- 主诊断编号
    PRIMARY_DIAG_NAME, -- 主诊断名称
    ADMISSION_CONDITION_NO, -- 入院病情编号
    NO_COMP_FLAG, -- 无并发症标志
    OP_PAT_FLAG, -- 手术患者标志
    POST_PE_FLAG, -- 术后肺栓塞标志
    POST_DVT_FLAG, -- 术后深静脉血栓标志
    POST_SEPSIS_FLAG, -- 术后脓毒症标志
    POST_HEMOR_FLAG, -- 术后出血或血肿标志
    POST_DEHISC_FLAG, -- 术后伤口裂开标志
    POST_SUDDEN_FLAG, -- 术后猝死标志
    POST_RESP_FAIL_FLAG, -- 术后呼吸衰竭标志
    POST_METAB_DIS_FLAG, -- 术后代谢紊乱标志
    OP_REL_INFECT_FLAG, -- 手术相关感染标志
    OP_FOREIGN_FLAG, -- 手术异物遗留标志
    ANES_COMP_FLAG, -- 麻醉并发症标志
    POST_PULM_DIS_FLAG, -- 术后肺部疾病标志
    OP_PUNCT_INJ_FLAG, -- 手术穿刺或撕裂伤标志
    POST_AKI_FLAG, -- 术后急性肾损伤标志
    POST_DIGEST_COMP_FLAG, -- 术后消化系统并发症标志
    POST_CIRC_COMP_FLAG, -- 术后循环系统并发症标志
    POST_NEURO_COMP_FLAG, -- 术后神经系统并发症标志
    POST_EYE_COMP_FLAG, -- 术后眼部并发症标志
    POST_EAR_COMP_FLAG, -- 术后耳部并发症标志
    POST_MUSC_COMP_FLAG, -- 术后肌肉骨骼并发症标志
    POST_URO_COMP_FLAG, -- 术后泌尿系统并发症标志
    POST_ORAL_COMP_FLAG, -- 术后口腔并发症标志
    IMPL_COMP_FLAG, -- 植入物并发症标志
    CV_IMPL_COMP_FLAG, -- 心血管植入物并发症标志
    GU_IMPL_COMP_FLAG, -- 泌尿生殖植入物并发症标志
    ORT_IMPL_COMP_FLAG, -- 骨科植入物并发症标志
    OTH_IMPL_COMP_FLAG, -- 其他植入物并发症标志
    TRANS_COMP_FLAG, -- 移植并发症标志
    REPLAMP_COMP_FLAG, -- 再植或移植物并发症标志
    OTH_OP_COMP_FLAG, -- 其他手术并发症标志
    NEONAT_TRAUMA_FLAG, -- 新生儿产伤标志
    VAG_DELIV_COMP_FLAG, -- 阴道分娩并发症标志
    CS_DELIV_COMP_FLAG, -- 剖宫产并发症标志
    PRESS_INJ_FLAG, -- 压力性损伤标志
    INFUS_RX_FLAG, -- 输液反应标志
    TRFUS_RX_FLAG, -- 输血反应标志
    IATRO_PTX_FLAG, -- 医源性气胸标志
    FALL_HIP_FRACT_FLAG, -- 跌倒髋部骨折标志
    ICU_VAP_FLAG, -- ICU呼吸机相关肺炎标志
    ICU_CLABSI_FLAG, -- ICU中心静脉导管相关血流感染标志
    ICU_CAUTI_FLAG, -- ICU导尿管相关尿路感染标志
    DRUG_AE_FLAG, -- 药物不良事件标志
    ABX_AE_FLAG, -- 抗菌药物不良事件标志
    ANTIDIAB_AE_FLAG, -- 降糖药不良事件标志
    CHEMO_AE_FLAG, -- 化疗药不良事件标志
    ANTICOAG_AE_FLAG, -- 抗凝药不良事件标志
    ANALG_AE_FLAG, -- 镇痛药不良事件标志
    CARDIOVAS_AE_FLAG, -- 心血管药物不良事件标志
    CONTRAST_AE_FLAG, -- 造影剂不良事件标志
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 源院区ID
    HOSPITAL_AREA_NO, -- 源院区编号
    HOSP_SCOPE_SOID, -- 机构SOID
    HOSPITAL_SOID, -- 院区SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.DIAGNOSIS_ID AS DIAGNOSIS_ID, -- 诊断ID
    f.DIAGNOSIS_AT AS DIAGNOSIS_AT, -- 诊断时间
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
    f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, -- 诊断医生ID
    f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, -- 诊断医生编号
    f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, -- 诊断医生名称
    f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, -- 主诊断编号
    f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, -- 主诊断名称
    f.ADMISSION_CONDITION_NO AS ADMISSION_CONDITION_NO, -- 入院病情编号
    f.NO_COMP_FLAG AS NO_COMP_FLAG, -- 无并发症标志
    f.OP_PAT_FLAG AS OP_PAT_FLAG, -- 手术患者标志
    f.POST_PE_FLAG AS POST_PE_FLAG, -- 术后肺栓塞标志
    f.POST_DVT_FLAG AS POST_DVT_FLAG, -- 术后深静脉血栓标志
    f.POST_SEPSIS_FLAG AS POST_SEPSIS_FLAG, -- 术后脓毒症标志
    f.POST_HEMOR_FLAG AS POST_HEMOR_FLAG, -- 术后出血或血肿标志
    f.POST_DEHISC_FLAG AS POST_DEHISC_FLAG, -- 术后伤口裂开标志
    f.POST_SUDDEN_FLAG AS POST_SUDDEN_FLAG, -- 术后猝死标志
    f.POST_RESP_FAIL_FLAG AS POST_RESP_FAIL_FLAG, -- 术后呼吸衰竭标志
    f.POST_METAB_DIS_FLAG AS POST_METAB_DIS_FLAG, -- 术后代谢紊乱标志
    f.OP_REL_INFECT_FLAG AS OP_REL_INFECT_FLAG, -- 手术相关感染标志
    f.OP_FOREIGN_FLAG AS OP_FOREIGN_FLAG, -- 手术异物遗留标志
    f.ANES_COMP_FLAG AS ANES_COMP_FLAG, -- 麻醉并发症标志
    f.POST_PULM_DIS_FLAG AS POST_PULM_DIS_FLAG, -- 术后肺部疾病标志
    f.OP_PUNCT_INJ_FLAG AS OP_PUNCT_INJ_FLAG, -- 手术穿刺或撕裂伤标志
    f.POST_AKI_FLAG AS POST_AKI_FLAG, -- 术后急性肾损伤标志
    f.POST_DIGEST_COMP_FLAG AS POST_DIGEST_COMP_FLAG, -- 术后消化系统并发症标志
    f.POST_CIRC_COMP_FLAG AS POST_CIRC_COMP_FLAG, -- 术后循环系统并发症标志
    f.POST_NEURO_COMP_FLAG AS POST_NEURO_COMP_FLAG, -- 术后神经系统并发症标志
    f.POST_EYE_COMP_FLAG AS POST_EYE_COMP_FLAG, -- 术后眼部并发症标志
    f.POST_EAR_COMP_FLAG AS POST_EAR_COMP_FLAG, -- 术后耳部并发症标志
    f.POST_MUSC_COMP_FLAG AS POST_MUSC_COMP_FLAG, -- 术后肌肉骨骼并发症标志
    f.POST_URO_COMP_FLAG AS POST_URO_COMP_FLAG, -- 术后泌尿系统并发症标志
    f.POST_ORAL_COMP_FLAG AS POST_ORAL_COMP_FLAG, -- 术后口腔并发症标志
    f.IMPL_COMP_FLAG AS IMPL_COMP_FLAG, -- 植入物并发症标志
    f.CV_IMPL_COMP_FLAG AS CV_IMPL_COMP_FLAG, -- 心血管植入物并发症标志
    f.GU_IMPL_COMP_FLAG AS GU_IMPL_COMP_FLAG, -- 泌尿生殖植入物并发症标志
    f.ORT_IMPL_COMP_FLAG AS ORT_IMPL_COMP_FLAG, -- 骨科植入物并发症标志
    f.OTH_IMPL_COMP_FLAG AS OTH_IMPL_COMP_FLAG, -- 其他植入物并发症标志
    f.TRANS_COMP_FLAG AS TRANS_COMP_FLAG, -- 移植并发症标志
    f.REPLAMP_COMP_FLAG AS REPLAMP_COMP_FLAG, -- 再植或移植物并发症标志
    f.OTH_OP_COMP_FLAG AS OTH_OP_COMP_FLAG, -- 其他手术并发症标志
    f.NEONAT_TRAUMA_FLAG AS NEONAT_TRAUMA_FLAG, -- 新生儿产伤标志
    f.VAG_DELIV_COMP_FLAG AS VAG_DELIV_COMP_FLAG, -- 阴道分娩并发症标志
    f.CS_DELIV_COMP_FLAG AS CS_DELIV_COMP_FLAG, -- 剖宫产并发症标志
    f.PRESS_INJ_FLAG AS PRESS_INJ_FLAG, -- 压力性损伤标志
    f.INFUS_RX_FLAG AS INFUS_RX_FLAG, -- 输液反应标志
    f.TRFUS_RX_FLAG AS TRFUS_RX_FLAG, -- 输血反应标志
    f.IATRO_PTX_FLAG AS IATRO_PTX_FLAG, -- 医源性气胸标志
    f.FALL_HIP_FRACT_FLAG AS FALL_HIP_FRACT_FLAG, -- 跌倒髋部骨折标志
    f.ICU_VAP_FLAG AS ICU_VAP_FLAG, -- ICU呼吸机相关肺炎标志
    f.ICU_CLABSI_FLAG AS ICU_CLABSI_FLAG, -- ICU中心静脉导管相关血流感染标志
    f.ICU_CAUTI_FLAG AS ICU_CAUTI_FLAG, -- ICU导尿管相关尿路感染标志
    f.DRUG_AE_FLAG AS DRUG_AE_FLAG, -- 药物不良事件标志
    f.ABX_AE_FLAG AS ABX_AE_FLAG, -- 抗菌药物不良事件标志
    f.ANTIDIAB_AE_FLAG AS ANTIDIAB_AE_FLAG, -- 降糖药不良事件标志
    f.CHEMO_AE_FLAG AS CHEMO_AE_FLAG, -- 化疗药不良事件标志
    f.ANTICOAG_AE_FLAG AS ANTICOAG_AE_FLAG, -- 抗凝药不良事件标志
    f.ANALG_AE_FLAG AS ANALG_AE_FLAG, -- 镇痛药不良事件标志
    f.CARDIOVAS_AE_FLAG AS CARDIOVAS_AE_FLAG, -- 心血管药物不良事件标志
    f.CONTRAST_AE_FLAG AS CONTRAST_AE_FLAG, -- 造影剂不良事件标志
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 源院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 源院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 机构SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 院区SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp_inp_qctag_dx_99_final f;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_99_final;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_03_flags;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_03_flag_text;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_02_surg;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_01_base;

DROP TABLE IF EXISTS tmp_inp_qctag_dx_main;

