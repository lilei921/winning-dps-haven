-- group: QC-体外膜肺氧合（ECMO）技术
-- job_id: 501331734810847235
-- job_name: ECMO_QCTAG_TRT_RPT_60
-- job_update_time: 2026-06-25 16:52:06
-- exported_at: 2026-07-07T10:28:02
-- ============================================================
-- ECMO_QCTAG_TRT_RPT 体外膜肺氧合（ECMO）技术 HDW 抽取脚本
-- 目标表: public.ECMO_QCTAG_TRT_RPT
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- ECMO_QCTAG_TRT_RPT HDW ODS extraction
-- source schema ods target schema public
-- ECMO runs are identified by clibasic_surg_enc_info surgery_no 39.6500/39.6500X001 or ECMO surgery name.
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_trt_rpt_main;

CREATE TABLE tmp.tmp_ecmo_qctag_trt_rpt_main
(
    ECMO_RUN_ID varchar(64),
    source_surgery_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_ecmo_qctag_trt_rpt_main
(
    ECMO_RUN_ID,
    source_surgery_id,
    source_encounter_id,
    source_hospital_soid,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
    surg.clibasic_surg_enc_info_id AS source_surgery_id,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
    surg.clibasic_surg_enc_info_id AS source_surgery_id,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
    surg.clibasic_surg_enc_info_id AS source_surgery_id,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
    surg.clibasic_surg_enc_info_id AS source_surgery_id,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
    surg.clibasic_surg_enc_info_id AS source_surgery_id,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
UNION
SELECT DISTINCT
    CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
    surg.clibasic_surg_enc_info_id AS source_surgery_id,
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
) surg
    ON ie.encounter_id = surg.encounter_id
    AND ie.hospital_soid = surg.hospital_soid
INNER JOIN ods_blsj.aers_event ae
    ON ie.imrn = ae.zyh
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ae.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
;

CREATE INDEX idx_tmp_ecmo_qctag_trt_rpt_main_key ON tmp.tmp_ecmo_qctag_trt_rpt_main(ECMO_RUN_ID, HOSP_SCOPE_SOID, SYS_SOID);

CREATE INDEX idx_tmp_ecmo_qctag_trt_rpt_main_enc ON tmp.tmp_ecmo_qctag_trt_rpt_main(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_trt_rpt_01_base;

CREATE TABLE tmp.tmp_ecmo_qctag_trt_rpt_01_base
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    source_surgery_id numeric,
    ECMO_RUN_ID varchar(64),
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

INSERT INTO tmp.tmp_ecmo_qctag_trt_rpt_01_base
(
    source_encounter_id,
    source_hospital_soid,
    source_surgery_id,
    ECMO_RUN_ID,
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
    m.source_surgery_id,
    m.ECMO_RUN_ID,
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
 --   TO_CHAR(COALESCE(surg.created_at, ie.created_at), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
    TO_CHAR(surg.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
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
) surg
    ON m.source_encounter_id = surg.encounter_id
    AND m.source_hospital_soid = surg.hospital_soid
    AND m.source_surgery_id = surg.clibasic_surg_enc_info_id
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
    (COALESCE(surg.surgery_no, '') IN ('39.6500', '39.6500X001') OR COALESCE(surg.surgery_name, '') LIKE '%ECMO%' OR COALESCE(surg.surgery_name, '') LIKE '%体外膜肺氧合%' OR COALESCE(surg.surgery_name, '') LIKE '%膜肺氧合%')
;

CREATE INDEX idx_tmp_ecmo_qctag_trt_rpt_01_base_key ON tmp.tmp_ecmo_qctag_trt_rpt_01_base(ECMO_RUN_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_trt_rpt_02_diag;

CREATE TABLE tmp.tmp_ecmo_qctag_trt_rpt_02_diag
(
    ECMO_RUN_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    BLEED_COMP_FLAG varchar(8),
    HEMO_COMP_FLAG varchar(8),
    THROMB_COMP_FLAG varchar(8),
    LIMB_ISC_NEC_FLAG varchar(8),
    NEURO_COMP_FLAG varchar(8),
    BLD_STR_INF_FLAG varchar(8)
);

INSERT INTO tmp.tmp_ecmo_qctag_trt_rpt_02_diag
(
    ECMO_RUN_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    BLEED_COMP_FLAG,
    HEMO_COMP_FLAG,
    THROMB_COMP_FLAG,
    LIMB_ISC_NEC_FLAG,
    NEURO_COMP_FLAG,
    BLD_STR_INF_FLAG
)
SELECT
    m.ECMO_RUN_ID AS ECMO_RUN_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    MIN(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN COALESCE(CAST(dx.diagnosis_no AS VARCHAR), CAST(dx.diagnosis_code AS VARCHAR)) END) AS PRIMARY_DIAG_NO,
    MIN(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_desc END) AS PRIMARY_DIAG_NAME,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_desc LIKE '%出血%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS BLEED_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_desc LIKE '%溶血%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS HEMO_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_desc LIKE '%血栓%' OR dx.diagnosis_desc LIKE '%栓塞%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS THROMB_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_desc LIKE '%下肢缺血%' OR dx.diagnosis_desc LIKE '%坏死%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS LIMB_ISC_NEC_FLAG,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_desc LIKE '%脑卒中%' OR dx.diagnosis_desc LIKE '%神经%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS NEURO_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_desc LIKE '%血流感染%' OR dx.diagnosis_desc LIKE '%血源性感染%' OR dx.diagnosis_desc LIKE '%败血症%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS BLD_STR_INF_FLAG
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.source_encounter_id = dx.encounter_id
    AND m.source_hospital_soid = dx.hospital_soid
WHERE
    COALESCE(dx.is_del, 0) = 0
GROUP BY
    m.ECMO_RUN_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_trt_rpt_03_order;

CREATE TABLE tmp.tmp_ecmo_qctag_trt_rpt_03_order
(
    ECMO_RUN_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    ECMO_START_AT timestamp,
    ECMO_END_AT timestamp,
    VA_ECMO_FLAG varchar(8),
    VV_ECMO_FLAG varchar(8),
    ECPR_MODE_FLAG varchar(8),
    ECMO_MODE_NO varchar(64),
    ECMO_MODE_NAME varchar(128),
    ECMO_IND_NO varchar(64),
    ECMO_IND_NAME varchar(128)
);

INSERT INTO tmp.tmp_ecmo_qctag_trt_rpt_03_order
(
    ECMO_RUN_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    ECMO_START_AT,
    ECMO_END_AT,
    VA_ECMO_FLAG,
    VV_ECMO_FLAG,
    ECPR_MODE_FLAG,
    ECMO_MODE_NO,
    ECMO_MODE_NAME,
    ECMO_IND_NO,
    ECMO_IND_NAME
)
SELECT
    m.ECMO_RUN_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    MIN(COALESCE(oi.continuous_admin_at, oi.prevent_at, oi.created_at)) AS ECMO_START_AT,
    MAX(COALESCE(oi.discharged_at, oi.modified_at, oi.created_at)) AS ECMO_END_AT,
    CASE WHEN MAX(CASE WHEN oi.order_item_content LIKE '%VA-ECMO%' OR oi.order_item_content LIKE '%V-A%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS VA_ECMO_FLAG,
    CASE WHEN MAX(CASE WHEN oi.order_item_content LIKE '%VV-ECMO%' OR oi.order_item_content LIKE '%V-V%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS VV_ECMO_FLAG,
    CASE WHEN MAX(CASE WHEN oi.order_item_content LIKE '%ECPR%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ECPR_MODE_FLAG,
    CASE
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%VA-ECMO%' OR oi.order_item_content LIKE '%V-A%' THEN 1 ELSE 0 END) = 1 THEN '2'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%VV-ECMO%' OR oi.order_item_content LIKE '%V-V%' THEN 1 ELSE 0 END) = 1 THEN '1'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%ECPR%' THEN 1 ELSE 0 END) = 1 THEN '9'
        ELSE '9'
    END AS ECMO_MODE_NO,
    CASE
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%VA-ECMO%' OR oi.order_item_content LIKE '%V-A%' THEN 1 ELSE 0 END) = 1 THEN 'VA-ECMO'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%VV-ECMO%' OR oi.order_item_content LIKE '%V-V%' THEN 1 ELSE 0 END) = 1 THEN 'VV-ECMO'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%ECPR%' THEN 1 ELSE 0 END) = 1 THEN 'ECPR'
        ELSE 'OTHER'
    END AS ECMO_MODE_NAME,
    CASE
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%心源性休克%' THEN 1 ELSE 0 END) = 1 THEN 'CARD_SHOCK'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%ARDS%' OR oi.order_item_content LIKE '%呼吸窘迫%' THEN 1 ELSE 0 END) = 1 THEN 'ARDS'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%气道梗阻%' THEN 1 ELSE 0 END) = 1 THEN 'AIRWAY_OBS'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%ECPR%' THEN 1 ELSE 0 END) = 1 THEN 'ECPR'
        ELSE 'OTHER'
    END AS ECMO_IND_NO,
    CASE
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%心源性休克%' THEN 1 ELSE 0 END) = 1 THEN '心源性休克'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%ARDS%' OR oi.order_item_content LIKE '%呼吸窘迫%' THEN 1 ELSE 0 END) = 1 THEN 'ARDS'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%气道梗阻%' THEN 1 ELSE 0 END) = 1 THEN '气道梗阻'
        WHEN MAX(CASE WHEN oi.order_item_content LIKE '%ECPR%' THEN 1 ELSE 0 END) = 1 THEN 'ECPR'
        ELSE 'OTHER'
    END AS ECMO_IND_NAME
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
WHERE
    COALESCE(oi.lake_del_flag, 0) = 0
    AND (oi.order_item_content LIKE '%ECMO%' OR oi.order_item_content LIKE '%体外膜肺氧合%' OR oi.order_item_content LIKE '%膜肺氧合%')
GROUP BY
    m.ECMO_RUN_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_trt_rpt_04_emr;

CREATE TABLE tmp.tmp_ecmo_qctag_trt_rpt_04_emr
(
    ECMO_RUN_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    VA_ECMO_FLAG varchar(8),
    VV_ECMO_FLAG varchar(8),
    ECPR_MODE_FLAG varchar(8),
    BLEED_COMP_FLAG varchar(8),
    HEMO_COMP_FLAG varchar(8),
    THROMB_COMP_FLAG varchar(8),
    LIMB_ISC_NEC_FLAG varchar(8),
    NEURO_COMP_FLAG varchar(8),
    BLD_STR_INF_FLAG varchar(8),
    DEATH_AT timestamp
);

INSERT INTO tmp.tmp_ecmo_qctag_trt_rpt_04_emr
(
    ECMO_RUN_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    VA_ECMO_FLAG,
    VV_ECMO_FLAG,
    ECPR_MODE_FLAG,
    BLEED_COMP_FLAG,
    HEMO_COMP_FLAG,
    THROMB_COMP_FLAG,
    LIMB_ISC_NEC_FLAG,
    NEURO_COMP_FLAG,
    BLD_STR_INF_FLAG,
    DEATH_AT
)
SELECT
    m.ECMO_RUN_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%VA-ECMO%' OR ec.inp_emr_content_plain_text LIKE '%V-A%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS VA_ECMO_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%VV-ECMO%' OR ec.inp_emr_content_plain_text LIKE '%V-V%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS VV_ECMO_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%ECPR%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ECPR_MODE_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%出血%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS BLEED_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%溶血%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS HEMO_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%血栓%' OR ec.inp_emr_content_plain_text LIKE '%栓塞%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS THROMB_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%下肢缺血%' OR ec.inp_emr_content_plain_text LIKE '%坏死%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS LIMB_ISC_NEC_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%脑卒中%' OR ec.inp_emr_content_plain_text LIKE '%神经系统并发症%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS NEURO_COMP_FLAG,
    CASE WHEN MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%血源性感染%' OR ec.inp_emr_content_plain_text LIKE '%血流感染%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS BLD_STR_INF_FLAG,
    MIN(CASE WHEN ec.inp_emr_content_plain_text LIKE '%死亡%' THEN ec.created_at END) AS DEATH_AT
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.source_encounter_id = ec.encounter_id
    AND m.source_hospital_soid = ec.hospital_soid
WHERE
    COALESCE(ec.lake_del_flag, 0) = 0
GROUP BY
    m.ECMO_RUN_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_trt_rpt_05_ae;

CREATE TABLE tmp.tmp_ecmo_qctag_trt_rpt_05_ae
(
    ECMO_RUN_ID varchar(64),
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

INSERT INTO tmp.tmp_ecmo_qctag_trt_rpt_05_ae
(
    ECMO_RUN_ID,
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
    m.ECMO_RUN_ID AS ECMO_RUN_ID,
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
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_blsj.aers_event ae
    ON ie.imrn = ae.zyh
WHERE
    COALESCE(ae.lake_del_flag, 0) = 0
GROUP BY
    m.ECMO_RUN_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_trt_rpt_99_final;

CREATE TABLE tmp.tmp_ecmo_qctag_trt_rpt_99_final
(
    ECMO_RUN_ID varchar(64),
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
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    ECMO_TRT_FLAG varchar(8),
    ECMO_START_AT timestamp,
    ECMO_END_AT timestamp,
    ECMO_DUR_HR numeric(9,2),
    ECMO_WEAN_AT timestamp,
    ECMO_MODE_NO varchar(64),
    ECMO_MODE_NAME varchar(128),
    VA_ECMO_FLAG varchar(8),
    VV_ECMO_FLAG varchar(8),
    ECPR_MODE_FLAG varchar(8),
    ECMO_IND_NO varchar(64),
    ECMO_IND_NAME varchar(128),
    WEAN_SURV_48H_FLAG varchar(8),
    PUMP_STOP_AT timestamp,
    CANN_ACC_AT timestamp,
    COMPL_AT timestamp,
    ECMO_WEAN_SUCC_FLAG varchar(8),
    CIR_AIR_ENT_FLAG varchar(8),
    PUMP_STOP_FAIL_FLAG varchar(8),
    CANN_ACC_FLAG varchar(8),
    BLEED_COMP_FLAG varchar(8),
    HEMO_COMP_FLAG varchar(8),
    THROMB_COMP_FLAG varchar(8),
    LIMB_ISC_NEC_FLAG varchar(8),
    NEURO_COMP_FLAG varchar(8),
    BLD_STR_INF_FLAG varchar(8),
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

INSERT INTO tmp.tmp_ecmo_qctag_trt_rpt_99_final
(
    ECMO_RUN_ID,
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
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    ECMO_TRT_FLAG,
    ECMO_START_AT,
    ECMO_END_AT,
    ECMO_DUR_HR,
    ECMO_WEAN_AT,
    ECMO_MODE_NO,
    ECMO_MODE_NAME,
    VA_ECMO_FLAG,
    VV_ECMO_FLAG,
    ECPR_MODE_FLAG,
    ECMO_IND_NO,
    ECMO_IND_NAME,
    WEAN_SURV_48H_FLAG,
    PUMP_STOP_AT,
    CANN_ACC_AT,
    COMPL_AT,
    ECMO_WEAN_SUCC_FLAG,
    CIR_AIR_ENT_FLAG,
    PUMP_STOP_FAIL_FLAG,
    CANN_ACC_FLAG,
    BLEED_COMP_FLAG,
    HEMO_COMP_FLAG,
    THROMB_COMP_FLAG,
    LIMB_ISC_NEC_FLAG,
    NEURO_COMP_FLAG,
    BLD_STR_INF_FLAG,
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
    b.ECMO_RUN_ID,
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
    b.ECMO_DEPT_ID,
    b.ECMO_DEPT_NO,
    b.ECMO_DEPT_NAME,
    b.ATTENDING_DOCTOR_ID,
    b.ATTENDING_DOCTOR_NO,
    b.ATTENDING_DOCTOR_NAME,
    COALESCE(dx.PRIMARY_DIAG_NO, 'UNKNOWN') AS PRIMARY_DIAG_NO,
    COALESCE(dx.PRIMARY_DIAG_NAME, '未匹配主诊断') AS PRIMARY_DIAG_NAME,
    b.ADMIT_AT,
    b.DISCHARGE_AT,
    '98175' AS ECMO_TRT_FLAG,
    COALESCE(ord.ECMO_START_AT, b.RECORD_AT) AS ECMO_START_AT,
    COALESCE(ord.ECMO_END_AT, b.DISCHARGE_AT, b.RECORD_AT) AS ECMO_END_AT,
    ROUND(CAST(EXTRACT(EPOCH FROM COALESCE(ord.ECMO_END_AT, b.DISCHARGE_AT, b.RECORD_AT) - COALESCE(ord.ECMO_START_AT, b.RECORD_AT)) / 3600.0 AS NUMERIC), 2) AS ECMO_DUR_HR,
    COALESCE(ord.ECMO_END_AT, b.DISCHARGE_AT) AS ECMO_WEAN_AT,
    COALESCE(ord.ECMO_MODE_NO, '9') AS ECMO_MODE_NO,
    COALESCE(ord.ECMO_MODE_NAME, 'OTHER') AS ECMO_MODE_NAME,
    CASE WHEN ord.VA_ECMO_FLAG = '98175' OR emr.VA_ECMO_FLAG = '98175' THEN '98175' ELSE '98176' END AS VA_ECMO_FLAG,
    CASE WHEN ord.VV_ECMO_FLAG = '98175' OR emr.VV_ECMO_FLAG = '98175' THEN '98175' ELSE '98176' END AS VV_ECMO_FLAG,
    CASE WHEN ord.ECPR_MODE_FLAG = '98175' OR emr.ECPR_MODE_FLAG = '98175' THEN '98175' ELSE '98176' END AS ECPR_MODE_FLAG,
    COALESCE(ord.ECMO_IND_NO, 'OTHER') AS ECMO_IND_NO,
    COALESCE(ord.ECMO_IND_NAME, 'OTHER') AS ECMO_IND_NAME,
    CASE WHEN COALESCE(ord.ECMO_END_AT, b.DISCHARGE_AT) IS NOT NULL AND COALESCE(b.DISCHARGE_AT, COALESCE(ord.ECMO_END_AT, b.RECORD_AT) + INTERVAL '48 hours') >= COALESCE(ord.ECMO_END_AT, b.DISCHARGE_AT) THEN '98175' ELSE '98176' END AS WEAN_SURV_48H_FLAG,
    COALESCE(ae.PUMP_STOP_AT, b.RECORD_AT) AS PUMP_STOP_AT,
    COALESCE(ae.CANN_ACC_AT, b.RECORD_AT) AS CANN_ACC_AT,
    COALESCE(ae.COMPL_AT, b.RECORD_AT) AS COMPL_AT,
    CASE WHEN COALESCE(ord.ECMO_END_AT, b.DISCHARGE_AT) IS NOT NULL AND COALESCE(b.DISCHARGE_AT, COALESCE(ord.ECMO_END_AT, b.RECORD_AT) + INTERVAL '48 hours') >= COALESCE(ord.ECMO_END_AT, b.DISCHARGE_AT) THEN '98175' ELSE '98176' END AS ECMO_WEAN_SUCC_FLAG,
    COALESCE(ae.CIR_AIR_ENT_FLAG, '98176') AS CIR_AIR_ENT_FLAG,
    COALESCE(ae.PUMP_STOP_FAIL_FLAG, '98176') AS PUMP_STOP_FAIL_FLAG,
    COALESCE(ae.CANN_ACC_FLAG, '98176') AS CANN_ACC_FLAG,
    CASE WHEN dx.BLEED_COMP_FLAG = '98175' OR emr.BLEED_COMP_FLAG = '98175' THEN '98175' ELSE '98176' END AS BLEED_COMP_FLAG,
    CASE WHEN dx.HEMO_COMP_FLAG = '98175' OR emr.HEMO_COMP_FLAG = '98175' THEN '98175' ELSE '98176' END AS HEMO_COMP_FLAG,
    CASE WHEN dx.THROMB_COMP_FLAG = '98175' OR emr.THROMB_COMP_FLAG = '98175' THEN '98175' ELSE '98176' END AS THROMB_COMP_FLAG,
    CASE WHEN dx.LIMB_ISC_NEC_FLAG = '98175' OR emr.LIMB_ISC_NEC_FLAG = '98175' THEN '98175' ELSE '98176' END AS LIMB_ISC_NEC_FLAG,
    CASE WHEN dx.NEURO_COMP_FLAG = '98175' OR emr.NEURO_COMP_FLAG = '98175' THEN '98175' ELSE '98176' END AS NEURO_COMP_FLAG,
    CASE WHEN dx.BLD_STR_INF_FLAG = '98175' OR emr.BLD_STR_INF_FLAG = '98175' THEN '98175' ELSE '98176' END AS BLD_STR_INF_FLAG,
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
FROM tmp.tmp_ecmo_qctag_trt_rpt_01_base b
LEFT JOIN tmp.tmp_ecmo_qctag_trt_rpt_02_diag dx
    ON b.ECMO_RUN_ID = dx.ECMO_RUN_ID
    AND b.HOSP_SCOPE_SOID = dx.HOSP_SCOPE_SOID
    AND b.SYS_SOID = dx.SYS_SOID
LEFT JOIN tmp.tmp_ecmo_qctag_trt_rpt_03_order ord
    ON b.ECMO_RUN_ID = ord.ECMO_RUN_ID
    AND b.HOSP_SCOPE_SOID = ord.HOSP_SCOPE_SOID
    AND b.SYS_SOID = ord.SYS_SOID
LEFT JOIN tmp.tmp_ecmo_qctag_trt_rpt_04_emr emr
    ON b.ECMO_RUN_ID = emr.ECMO_RUN_ID
    AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
    AND b.SYS_SOID = emr.SYS_SOID
LEFT JOIN tmp.tmp_ecmo_qctag_trt_rpt_05_ae ae
    ON b.ECMO_RUN_ID = ae.ECMO_RUN_ID
    AND b.HOSP_SCOPE_SOID = ae.HOSP_SCOPE_SOID
    AND b.SYS_SOID = ae.SYS_SOID
;

DELETE FROM public.ECMO_QCTAG_TRT_RPT t
USING tmp.tmp_ecmo_qctag_trt_rpt_main m
WHERE
    t.ECMO_RUN_ID = m.ECMO_RUN_ID
    AND     t.SYS_SOID = m.SYS_SOID
    AND     t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;

INSERT INTO public.ECMO_QCTAG_TRT_RPT
(
    ECMO_RUN_ID,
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
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    ECMO_TRT_FLAG,
    ECMO_START_AT,
    ECMO_END_AT,
    ECMO_DUR_HR,
    ECMO_WEAN_AT,
    ECMO_MODE_NO,
    ECMO_MODE_NAME,
    VA_ECMO_FLAG,
    VV_ECMO_FLAG,
    ECPR_MODE_FLAG,
    ECMO_IND_NO,
    ECMO_IND_NAME,
    WEAN_SURV_48H_FLAG,
    PUMP_STOP_AT,
    CANN_ACC_AT,
    COMPL_AT,
    ECMO_WEAN_SUCC_FLAG,
    CIR_AIR_ENT_FLAG,
    PUMP_STOP_FAIL_FLAG,
    CANN_ACC_FLAG,
    BLEED_COMP_FLAG,
    HEMO_COMP_FLAG,
    THROMB_COMP_FLAG,
    LIMB_ISC_NEC_FLAG,
    NEURO_COMP_FLAG,
    BLD_STR_INF_FLAG,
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
    f.ECMO_RUN_ID, -- ECMO治疗记录标识,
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
    f.RECORD_AT, -- 记录时间,
    f.ECMO_DEPT_ID, -- ECMO实施科室标识,
    f.ECMO_DEPT_NO, -- ECMO实施科室编码,
    f.ECMO_DEPT_NAME, -- ECMO实施科室名称,
    f.ATTENDING_DOCTOR_ID, -- 主治医生标识,
    f.ATTENDING_DOCTOR_NO, -- 主治医生工号,
    f.ATTENDING_DOCTOR_NAME, -- 主治医生姓名,
    f.PRIMARY_DIAG_NO, -- 主诊断编码,
    f.PRIMARY_DIAG_NAME, -- 主诊断名称,
    f.ADMIT_AT, -- 入院时间,
    f.DISCHARGE_AT, -- 出院时间,
    f.ECMO_TRT_FLAG, -- ECMO治疗标志,
    f.ECMO_START_AT, -- ECMO治疗开始时间,
    f.ECMO_END_AT, -- ECMO治疗结束时间,
    f.ECMO_DUR_HR, -- ECMO治疗时长小时,
    f.ECMO_WEAN_AT, -- ECMO撤除时间,
    f.ECMO_MODE_NO, -- ECMO模式编码,
    f.ECMO_MODE_NAME, -- ECMO模式名称,
    f.VA_ECMO_FLAG, -- VA ECMO模式标志,
    f.VV_ECMO_FLAG, -- VV ECMO模式标志,
    f.ECPR_MODE_FLAG, -- ECPR模式标志,
    f.ECMO_IND_NO, -- ECMO适应证编码,
    f.ECMO_IND_NAME, -- ECMO适应证名称,
    f.WEAN_SURV_48H_FLAG, -- 撤除后48小时存活标志,
    f.PUMP_STOP_AT, -- 停泵故障发生时间,
    f.CANN_ACC_AT, -- 置管意外发生时间,
    f.COMPL_AT, -- 主要并发症发生时间,
    f.ECMO_WEAN_SUCC_FLAG, -- ECMO有效撤除标志,
    f.CIR_AIR_ENT_FLAG, -- 循环管路进气标志,
    f.PUMP_STOP_FAIL_FLAG, -- 停泵故障标志,
    f.CANN_ACC_FLAG, -- 置管意外标志,
    f.BLEED_COMP_FLAG, -- 出血并发症标志,
    f.HEMO_COMP_FLAG, -- 溶血并发症标志,
    f.THROMB_COMP_FLAG, -- 血栓栓塞并发症标志,
    f.LIMB_ISC_NEC_FLAG, -- 下肢缺血坏死标志,
    f.NEURO_COMP_FLAG, -- 神经系统并发症标志,
    f.BLD_STR_INF_FLAG, -- 血源性感染标志,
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
FROM tmp.tmp_ecmo_qctag_trt_rpt_99_final f
;

