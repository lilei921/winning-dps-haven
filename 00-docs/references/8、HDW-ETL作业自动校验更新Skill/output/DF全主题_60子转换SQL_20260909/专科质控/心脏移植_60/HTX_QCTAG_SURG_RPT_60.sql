-- group: QC-心脏移植技术
-- job_id: 503418586405529603
-- job_name: HTX_QCTAG_SURG_RPT_60
-- job_update_time: 2026-06-29 09:21:22
-- exported_at: 2026-07-07T10:28:05
-- ============================================================
-- HTX_QCTAG_SURG_RPT 抽取脚本
-- 数据源: HDW ods schema 原始业务镜像表
-- 目标表: HDW public.HTX_QCTAG_SURG_RPT
-- 说明: 使用 INPATIENT_ENCOUNTER / INPATIENT_RECORD / INP_PATIENT_ENC_DIAGNOSIS / CLIBASIC_SURG_ENC_INFO，不使用病案表。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_main;

CREATE TABLE tmp.tmp_htx_qctag_surg_rpt_main
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_SRC numeric,
    HOSPITAL_SOID varchar(64),
    HOSPITAL_SOID_SRC numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_htx_qctag_surg_rpt_main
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
INNER JOIN (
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
) sx
    ON ie.encounter_id = sx.encounter_id
    AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR sx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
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
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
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
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
WHERE oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order co
    ON ie.encounter_id = co.encounter_id
    AND ie.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
WHERE co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
    ON ie.encounter_id = bd.encounter_id
    AND ie.hospital_soid = bd.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
WHERE bd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_SRC,
    hos.id AS HOSPITAL_SOID,
    ie.hospital_soid AS HOSPITAL_SOID_SRC,
    org.id AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_section es
    ON ie.encounter_id = es.encounter_id
    AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
WHERE es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_htx_qctag_surg_rpt_main_key
ON tmp.tmp_htx_qctag_surg_rpt_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_01_base;

CREATE TABLE tmp.tmp_htx_qctag_surg_rpt_01_base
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

INSERT INTO tmp.tmp_htx_qctag_surg_rpt_01_base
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
    CAST(sx.lake_modified_at AS varchar) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS varchar) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_htx_qctag_surg_rpt_main m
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
        created_at,
        lake_modified_at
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
            sx.lake_modified_at,
            ROW_NUMBER() OVER (
                PARTITION BY sx.encounter_id, sx.hospital_soid
                ORDER BY sx.surgery_start_at NULLS LAST, sx.clibasic_surg_enc_info_id NULLS LAST
            ) AS rn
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

CREATE INDEX idx_tmp_htx_qctag_surg_rpt_01_base_key
ON tmp.tmp_htx_qctag_surg_rpt_01_base (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_02_flags;

CREATE TABLE tmp.tmp_htx_qctag_surg_rpt_02_flags
(
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID_SRC numeric,
    ETHICS_APRV_FLAG varchar(8),
    PREOP_INV_PAP_MON_FLAG varchar(8),
    PREOP_CPET_EXAM_FLAG varchar(8),
    DON_ISCHEMIA_MIN numeric(9,2),
    DON_ISCH_LE_6H_FLAG varchar(8),
    ECMO_USE_FLAG varchar(8),
    IABP_USE_FLAG varchar(8),
    CRRT_USE_FLAG varchar(8),
    POST_MV_HOURS numeric(9,2),
    POST_MV_LE_48H_FLAG varchar(8),
    POST_COMPL_FLAG varchar(8),
    UPLOAD_FLAG varchar(8),
    UPLOAD_RECV_ORG varchar(128),
    UPLOAD_AT timestamp,
    UPLOAD_RPT_ID varchar(64),
    DATA_COMPL_SCORE numeric(9,2),
    RPT_WITHIN_72H_FLAG varchar(8)
);

INSERT INTO tmp.tmp_htx_qctag_surg_rpt_02_flags
(
    ENCOUNTER_ID, HOSPITAL_SOID_SRC, ETHICS_APRV_FLAG, PREOP_INV_PAP_MON_FLAG,
    PREOP_CPET_EXAM_FLAG, DON_ISCHEMIA_MIN, DON_ISCH_LE_6H_FLAG, ECMO_USE_FLAG,
    IABP_USE_FLAG, CRRT_USE_FLAG, POST_MV_HOURS, POST_MV_LE_48H_FLAG,
    POST_COMPL_FLAG, UPLOAD_FLAG, UPLOAD_RECV_ORG, UPLOAD_AT, UPLOAD_RPT_ID,
    DATA_COMPL_SCORE, RPT_WITHIN_72H_FLAG
)
SELECT
    b.ENCOUNTER_ID,
    b.HOSPITAL_SOID_SRC,
    CASE WHEN MAX(CASE WHEN src.txt ~* '(伦理|伦理委员会|审批通过|讨论通过)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ETHICS_APRV_FLAG,
    CASE WHEN MAX(CASE WHEN src.txt ~* '(有创肺动脉压|肺动脉压监测|Swan|漂浮导管|PAP)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS PREOP_INV_PAP_MON_FLAG,
    CASE WHEN MAX(CASE WHEN src.txt ~* '(CPET|心肺运动|心肺功能运动)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS PREOP_CPET_EXAM_FLAG,
    NULL::numeric(9,2) AS DON_ISCHEMIA_MIN,
    NULL::varchar AS DON_ISCH_LE_6H_FLAG,
    CASE WHEN MAX(CASE WHEN src.txt ~* '(ECMO|体外膜肺氧合)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ECMO_USE_FLAG,
    CASE WHEN MAX(CASE WHEN src.txt ~* '(IABP|主动脉内球囊|球囊反搏)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IABP_USE_FLAG,
    CASE WHEN MAX(CASE WHEN src.txt ~* '(CRRT|连续性肾脏替代|连续肾脏替代)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CRRT_USE_FLAG,
    NULL::numeric(9,2) AS POST_MV_HOURS,
    CASE WHEN MAX(CASE WHEN src.txt ~* '(机械通气.*48|呼吸机.*48)' AND src.txt !~* '(大于48|超过48|>48)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE NULL END AS POST_MV_LE_48H_FLAG,
    CASE
        WHEN MAX(CASE WHEN COALESCE(b.DISCH_DEATH_FLAG, '98176') = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175'
        WHEN MAX(CASE WHEN src.txt ~* '(并发症|排斥反应|感染|肾衰|脑卒中)' THEN 1 ELSE 0 END) = 1 THEN '98175'
        ELSE '98176'
    END AS POST_COMPL_FLAG,
    NULL::varchar AS UPLOAD_FLAG,
    NULL::varchar AS UPLOAD_RECV_ORG,
    NULL::timestamp AS UPLOAD_AT,
    NULL::varchar AS UPLOAD_RPT_ID,
    NULL::numeric(9,2) AS DATA_COMPL_SCORE,
    NULL::varchar AS RPT_WITHIN_72H_FLAG
FROM tmp.tmp_htx_qctag_surg_rpt_01_base b
LEFT JOIN (
    SELECT
        b.ENCOUNTER_ID,
        b.HOSPITAL_SOID_SRC,
        CONCAT_WS(' ', oi.cs_name, oi.goods_name, oi.order_item_content, oi.order_search_content, co.clinical_summary, co.notes) AS txt
    FROM tmp.tmp_htx_qctag_surg_rpt_01_base b
    INNER JOIN ods_win60.inp_cli_order_item oi
        ON b.ENCOUNTER_ID_SRC = oi.encounter_id
        AND b.HOSPITAL_SOID_SRC = oi.hospital_soid
        AND (oi.lake_del_flag = 0 OR oi.lake_del_flag IS NULL)
    LEFT JOIN ods_win60.inp_cli_order co
        ON oi.cli_order_id = co.cli_order_id
        AND oi.hospital_soid = co.hospital_soid
        AND (co.lake_del_flag = 0 OR co.lake_del_flag IS NULL)
    UNION ALL
    SELECT
        b.ENCOUNTER_ID,
        b.HOSPITAL_SOID_SRC,
        CONCAT_WS(' ', bd.billing_resource_name, bd.billing_resource_no, bd.local_product_name, bd.national_catalog_product_name) AS txt
    FROM tmp.tmp_htx_qctag_surg_rpt_01_base b
    INNER JOIN ods_win60.inpatient_bill_detail bd
        ON b.ENCOUNTER_ID_SRC = bd.encounter_id
        AND b.HOSPITAL_SOID_SRC = bd.hospital_soid
        AND (bd.lake_del_flag = 0 OR bd.lake_del_flag IS NULL)
    UNION ALL
    SELECT
        b.ENCOUNTER_ID,
        b.HOSPITAL_SOID_SRC,
        CONCAT_WS(' ', es.inp_emr_section_display_name, es.inp_emr_section_name, es.inp_emr_section_plain_text, es.inp_emr_section_content) AS txt
    FROM tmp.tmp_htx_qctag_surg_rpt_01_base b
    INNER JOIN ods_win60.inpatient_emr_section es
        ON b.ENCOUNTER_ID_SRC = es.encounter_id
        AND b.HOSPITAL_SOID_SRC = es.hospital_soid
        AND (es.lake_del_flag = 0 OR es.lake_del_flag IS NULL)
) src
    ON b.ENCOUNTER_ID = src.ENCOUNTER_ID
    AND b.HOSPITAL_SOID_SRC = src.HOSPITAL_SOID_SRC
GROUP BY b.ENCOUNTER_ID, b.HOSPITAL_SOID_SRC
;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_99_final;

CREATE TABLE tmp.tmp_htx_qctag_surg_rpt_99_final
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
    ETHICS_APRV_FLAG varchar(8),
    PREOP_INV_PAP_MON_FLAG varchar(8),
    PREOP_CPET_EXAM_FLAG varchar(8),
    DON_ISCHEMIA_MIN numeric(9,2),
    DON_ISCH_LE_6H_FLAG varchar(8),
    ECMO_USE_FLAG varchar(8),
    IABP_USE_FLAG varchar(8),
    CRRT_USE_FLAG varchar(8),
    POST_MV_HOURS numeric(9,2),
    POST_MV_LE_48H_FLAG varchar(8),
    POST_COMPL_FLAG varchar(8),
    DISCHARGE_OUTCOME_CODE varchar(64),
    DISCHARGE_OUTCOME_NO varchar(64),
    DISCHARGE_OUTCOME_NAME varchar(128),
    DISCH_DEATH_FLAG varchar(8),
    DEATH_AT timestamp,
    UPLOAD_FLAG varchar(8),
    UPLOAD_RECV_ORG varchar(128),
    UPLOAD_AT timestamp,
    UPLOAD_RPT_ID varchar(64),
    DATA_COMPL_SCORE numeric(9,2),
    RPT_WITHIN_72H_FLAG varchar(8),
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

INSERT INTO tmp.tmp_htx_qctag_surg_rpt_99_final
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
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURGERY_FLAG,
    HTX_SURGERY_FLAG,
    ETHICS_APRV_FLAG,
    PREOP_INV_PAP_MON_FLAG,
    PREOP_CPET_EXAM_FLAG,
    DON_ISCHEMIA_MIN,
    DON_ISCH_LE_6H_FLAG,
    ECMO_USE_FLAG,
    IABP_USE_FLAG,
    CRRT_USE_FLAG,
    POST_MV_HOURS,
    POST_MV_LE_48H_FLAG,
    POST_COMPL_FLAG,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    DISCH_DEATH_FLAG,
    DEATH_AT,
    UPLOAD_FLAG,
    UPLOAD_RECV_ORG,
    UPLOAD_AT,
    UPLOAD_RPT_ID,
    DATA_COMPL_SCORE,
    RPT_WITHIN_72H_FLAG,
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
    b.RECORD_AT,
    b.ADMIT_AT,
    b.ADMIT_DEPT_ID,
    b.ADMIT_DEPT_NO,
    b.ADMIT_DEPT_NAME,
    b.DISCHARGE_AT,
    b.DISCH_DEPT_ID,
    b.DISCH_DEPT_NO,
    b.DISCH_DEPT_NAME,
    b.ATTENDING_DOCTOR_ID,
    b.ATTENDING_DOCTOR_NO,
    b.ATTENDING_DOCTOR_NAME,
    b.PRIMARY_DIAG_NO,
    b.PRIMARY_DIAG_NAME,
    b.SURG_START_AT,
    b.SURG_END_AT,
    b.SURG_OPRT_CODE,
    b.SURG_OPRT_NO,
    b.SURG_OPRT_NAME,
    b.SURGERY_FLAG,
    b.HTX_SURGERY_FLAG,
    flg.ETHICS_APRV_FLAG,
    flg.PREOP_INV_PAP_MON_FLAG,
    flg.PREOP_CPET_EXAM_FLAG,
    flg.DON_ISCHEMIA_MIN,
    flg.DON_ISCH_LE_6H_FLAG,
    flg.ECMO_USE_FLAG,
    flg.IABP_USE_FLAG,
    flg.CRRT_USE_FLAG,
    flg.POST_MV_HOURS,
    flg.POST_MV_LE_48H_FLAG,
    flg.POST_COMPL_FLAG,
    b.DISCHARGE_OUTCOME_CODE,
    b.DISCHARGE_OUTCOME_NO,
    b.DISCHARGE_OUTCOME_NAME,
    b.DISCH_DEATH_FLAG,
    b.DEATH_AT,
    flg.UPLOAD_FLAG,
    flg.UPLOAD_RECV_ORG,
    flg.UPLOAD_AT,
    flg.UPLOAD_RPT_ID,
    flg.DATA_COMPL_SCORE,
    flg.RPT_WITHIN_72H_FLAG,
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
FROM tmp.tmp_htx_qctag_surg_rpt_01_base b
LEFT JOIN tmp.tmp_htx_qctag_surg_rpt_02_flags flg
    ON b.ENCOUNTER_ID = flg.ENCOUNTER_ID
    AND b.HOSPITAL_SOID_SRC = flg.HOSPITAL_SOID_SRC
;

DELETE FROM public.HTX_QCTAG_SURG_RPT tgt
USING tmp.tmp_htx_qctag_surg_rpt_main src
WHERE tgt.ENCOUNTER_ID = src.ENCOUNTER_ID
  AND tgt.SYS_SOID = src.SYS_SOID
  AND tgt.HOSP_SCOPE_SOID = src.HOSP_SCOPE_SOID;

INSERT INTO public.HTX_QCTAG_SURG_RPT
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
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURGERY_FLAG,
    HTX_SURGERY_FLAG,
    ETHICS_APRV_FLAG,
    PREOP_INV_PAP_MON_FLAG,
    PREOP_CPET_EXAM_FLAG,
    DON_ISCHEMIA_MIN,
    DON_ISCH_LE_6H_FLAG,
    ECMO_USE_FLAG,
    IABP_USE_FLAG,
    CRRT_USE_FLAG,
    POST_MV_HOURS,
    POST_MV_LE_48H_FLAG,
    POST_COMPL_FLAG,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    DISCH_DEATH_FLAG,
    DEATH_AT,
    UPLOAD_FLAG,
    UPLOAD_RECV_ORG,
    UPLOAD_AT,
    UPLOAD_RPT_ID,
    DATA_COMPL_SCORE,
    RPT_WITHIN_72H_FLAG,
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
    f.RECORD_AT,
    f.ADMIT_AT,
    f.ADMIT_DEPT_ID,
    f.ADMIT_DEPT_NO,
    f.ADMIT_DEPT_NAME,
    f.DISCHARGE_AT,
    f.DISCH_DEPT_ID,
    f.DISCH_DEPT_NO,
    f.DISCH_DEPT_NAME,
    f.ATTENDING_DOCTOR_ID,
    f.ATTENDING_DOCTOR_NO,
    f.ATTENDING_DOCTOR_NAME,
    f.PRIMARY_DIAG_NO,
    f.PRIMARY_DIAG_NAME,
    f.SURG_START_AT,
    f.SURG_END_AT,
    f.SURG_OPRT_CODE,
    f.SURG_OPRT_NO,
    f.SURG_OPRT_NAME,
    f.SURGERY_FLAG,
    f.HTX_SURGERY_FLAG,
    f.ETHICS_APRV_FLAG,
    f.PREOP_INV_PAP_MON_FLAG,
    f.PREOP_CPET_EXAM_FLAG,
    f.DON_ISCHEMIA_MIN,
    f.DON_ISCH_LE_6H_FLAG,
    f.ECMO_USE_FLAG,
    f.IABP_USE_FLAG,
    f.CRRT_USE_FLAG,
    f.POST_MV_HOURS,
    f.POST_MV_LE_48H_FLAG,
    f.POST_COMPL_FLAG,
    f.DISCHARGE_OUTCOME_CODE,
    f.DISCHARGE_OUTCOME_NO,
    f.DISCHARGE_OUTCOME_NAME,
    f.DISCH_DEATH_FLAG,
    f.DEATH_AT,
    f.UPLOAD_FLAG,
    f.UPLOAD_RECV_ORG,
    f.UPLOAD_AT,
    f.UPLOAD_RPT_ID,
    f.DATA_COMPL_SCORE,
    f.RPT_WITHIN_72H_FLAG,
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
FROM tmp.tmp_htx_qctag_surg_rpt_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_99_final;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_02_flags;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_01_base;

DROP TABLE IF EXISTS tmp.tmp_htx_qctag_surg_rpt_main;

