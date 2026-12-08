-- group: QC-异基因造血干细胞移植技术
-- job_id: 503587455929673731
-- job_name: HSCT_QCTAG_SURG_RPT_60
-- job_update_time: 2026-06-29 10:22:22
-- exported_at: 2026-07-07T10:28:04
-- ============================================================
-- HSCT_QCTAG_SURG_RPT 抽取脚本
-- 数据源: HDW ods schema 原始业务镜像表
-- 目标表: HDW public.HSCT_QCTAG_SURG_RPT
-- 说明: 使用 INPATIENT_ENCOUNTER / INPATIENT_RECORD / INP_PATIENT_ENC_DIAGNOSIS / CLIBASIC_SURG_ENC_INFO / INPATIENT_BILL_DETAIL，不使用病案表。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_main;

CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_main
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_SRC numeric,
    HOSPITAL_SOID varchar(64),
    HOSPITAL_SOID_SRC numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_main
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
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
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
            WHEN '1' THEN '婵炴垶鎸撮崑鎾剁磼閻欐瑥瀚·渚€鏌?'
            WHEN '2' THEN '婵炲瓨绮岄惉鍏碱殽閸ヮ剙绠ラ悗锝庡亝闁?'
            WHEN '3' THEN '婵炴垶鎸搁ˇ杈殽閸ヮ剙绠ラ悗锝庡亝闁?'
            WHEN '4' THEN '闂佹悶鍎茬粙鎾搭殽閸ヮ剙绠ラ悗锝庡亝闁?'
            ELSE op.optlevel
        END AS surgery_level_name,
        op.cutlevel AS surg_type_code,
        op.cutlevel AS surg_type_no,
        CASE op.cutlevel
            WHEN '1' THEN 'I缂備緡鍋夐褔宕硅箛娑樼煑?'
            WHEN '2' THEN 'II缂備緡鍋夐褔宕硅箛娑樼煑?'
            WHEN '3' THEN 'III缂備緡鍋夐褔宕硅箛娑樼煑?'
            WHEN '4' THEN 'IV缂備緡鍋夐褔宕硅箛娑樼煑?'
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
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂佸憡鐟﹂悧妤呮偉?', '%闂佸憡鍔曠粔褰掑焵?', '%闂佸憡鍔曠粔鑸电閺夋垟鏋?', '%闁荤偞绋堥崑鎾剁磼閻橆偀鍋撻崘鍙夋殽濠电偛鐭佸畷鐢稿几?']) THEN 1 ELSE 0 END AS has_recanalization,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂佽皫灞戒簽婵?闂佸綊娼ч鍡楋耿?', '%闂佹眹鍎遍幊鎰閹捐绀嗛柛銉墯閻?', '%闂佺厧鍢查顓炍涢弻銉﹀€?']) THEN 1 ELSE 0 END AS has_ep_surgery,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%DBS%', '%闂佺厧鐡ㄩ崹鍓佹崲娓氣偓閺屽牓濡歌閺嗏晠鏌涢幒鏂垮妺缂?']) THEN 1 ELSE 0 END AS has_dbs,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂?缂備礁鑻悘婵嬪春?', '%闂佽壈灏欓崑鎾愁渻閸啣娑㈠焵?']) THEN 1 ELSE 0 END AS ren_biopsy_flag,
        CASE
            WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂?缂備礁鑻悘婵嬪春?', '%闂佽壈灏欓崑鎾愁渻閸啣娑㈠焵?']) THEN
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
WHERE sx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS varchar) = org.code
    AND org.is_del='0'
WHERE ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_main_key
ON tmp.tmp_hsct_qctag_surg_rpt_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_01_base;

CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_01_base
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
    TRANSPLANT_AT timestamp,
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
    SURG_EXEC_ID varchar(64),
    SURGERY_FLAG varchar(8),
    AHSCT_SURGERY_FLAG varchar(8),
    HOSPITAL_STAY_DAYS numeric(9,2),
    DISCH_OCC_BED_DAYS numeric(9,2),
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

INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_01_base
(
    ENCOUNTER_ID, ENCOUNTER_ID_SRC, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME,
    PERSON_ID, PERSON_ID_SRC, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME,
    TRANSPLANT_AT, ADMIT_AT, ADMIT_DEPT_ID, ADMIT_DEPT_NO, ADMIT_DEPT_NAME,
    DISCHARGE_AT, DISCH_DEPT_ID, DISCH_DEPT_NO, DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID, ATTENDING_DOCTOR_NO, ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO, PRIMARY_DIAG_NAME, SURG_START_AT, SURG_END_AT,
    SURG_OPRT_CODE, SURG_OPRT_NO, SURG_OPRT_NAME, SURG_EXEC_ID,
    SURGERY_FLAG, AHSCT_SURGERY_FLAG, HOSPITAL_STAY_DAYS, DISCH_OCC_BED_DAYS,
    DISCHARGE_OUTCOME_CODE, DISCHARGE_OUTCOME_NO, DISCHARGE_OUTCOME_NAME, DISCH_DEATH_FLAG, DEATH_AT,
    CURRENT_STATUS, HOSPITAL_AREA_ID, HOSPITAL_AREA_NO, HOSP_SCOPE_SOID, HOSPITAL_SOID,
    HOSPITAL_SOID_SRC, SYS_SOID, IS_DEL, CREATED_AT, MODIFIED_AT, SYS_DATA_SOURCE, IS_SYNC,
    LOCAL_CREATED_AT, LOCAL_MODIFIED_AT, SOURCE_TABLE_CREATED_AT, LOCAL_TABLE_CREATED_AT
)
SELECT
    m.ENCOUNTER_ID,
    m.ENCOUNTER_ID_SRC,
    CAST(ie.encounter_type_code AS varchar) AS ENCOUNTER_TYPE_CODE,
    enc_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id) AS varchar) AS PERSON_ID,
    COALESCE(ir.person_id, ie.person_id) AS PERSON_ID_SRC,
    CAST(COALESCE(ir.full_name, ie.full_name) AS varchar) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS date) AS BIRTH_DATE,
    CAST(ie.gender_code AS varchar) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    sx.surgery_start_at AS TRANSPLANT_AT,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    CAST(COALESCE(ie.adm_dept_id, ie.current_dept_id) AS varchar) AS ADMIT_DEPT_ID,
    COALESCE(adm_org.org_no, ie.current_dept_no) AS ADMIT_DEPT_NO,
    COALESCE(adm_org.org_name, ie.current_dept_name) AS ADMIT_DEPT_NAME,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    CAST(ie.current_dept_id AS varchar) AS DISCH_DEPT_ID,
    COALESCE(cur_org.org_no, ie.current_dept_no) AS DISCH_DEPT_NO,
    COALESCE(cur_org.org_name, ie.current_dept_name) AS DISCH_DEPT_NAME,
    CAST(sx.surgery_chief_id AS varchar) AS ATTENDING_DOCTOR_ID,
    sx.surgery_chief_no AS ATTENDING_DOCTOR_NO,
    sx.surgery_chief_name AS ATTENDING_DOCTOR_NAME,
    dx.diagnosis_no AS PRIMARY_DIAG_NO,
    dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
    sx.surgery_start_at AS SURG_START_AT,
    sx.surgery_end_at AS SURG_END_AT,
    CAST(LEFT(sx.surgery_no::text, 64) AS varchar) AS SURG_OPRT_CODE,
    sx.surgery_no AS SURG_OPRT_NO,
    sx.surgery_name AS SURG_OPRT_NAME,
    CAST(sx.clibasic_surg_enc_info_id AS varchar) AS SURG_EXEC_ID,
    CASE WHEN sx.clibasic_surg_enc_info_id IS NOT NULL THEN '98175' ELSE '98176' END AS SURGERY_FLAG,
    CASE
        WHEN COALESCE(sx.surgery_name, '') ILIKE '%閻庢鍠栭崐鎼佹偄閳ь剟鏌涢妷褍鈻堥柍褜鍓涙慨楣冦€侀崨瀵稿祦闁肩⒈鍓涢惌搴ㄦ煠瀹曞洤浠ф禍娑欎繆?'
          OR (COALESCE(sx.surgery_name, '') ILIKE '%闂備緡鍋嗘慨楣冦€侀崨瀵稿祦闁肩⒈鍓涢惌搴ㄦ煠?' AND COALESCE(sx.surgery_name, '') ILIKE '%缂備礁顦辩划顖炈?')
          OR COALESCE(sx.surgery_name, '') ILIKE '%婵°倗濮伴崝鎴︽偟閿斿墽鐭撶紓浣癸供濡?'
        THEN '98175' ELSE '98176'
    END AS AHSCT_SURGERY_FLAG,
    CAST(COALESCE(sx.actual_inpat_days, DATE_PART('day', ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at)) AS numeric(9,2)) AS HOSPITAL_STAY_DAYS,
    CAST(COALESCE(sx.actual_inpat_days, DATE_PART('day', ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at), 0) AS numeric(9,2)) AS DISCH_OCC_BED_DAYS,
    CAST(ie.discharge_outcome_code AS varchar) AS DISCHARGE_OUTCOME_CODE,
    dis_out_vs.value_no AS DISCHARGE_OUTCOME_NO,
    dis_out_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
    CASE WHEN dis_out_vs.value_desc ILIKE '%濠殿喗绻嗛濠冾殽?' THEN '98175' ELSE '98176' END AS DISCH_DEATH_FLAG,
    CASE WHEN dis_out_vs.value_desc ILIKE '%濠殿喗绻嗛濠冾殽?' THEN ie.discharged_from_hospital_at ELSE ie.discharged_from_hospital_at END AS DEATH_AT,
    '1' AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_ID,
    hos.code AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.HOSPITAL_SOID_SRC,
    m.SYS_SOID,
    0::smallint AS IS_DEL,
    COALESCE(sx.created_at, ie.created_at, CLOCK_TIMESTAMP()) AS CREATED_AT,
    CLOCK_TIMESTAMP() AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
    CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
    TO_CHAR(sx.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
    TO_CHAR(CLOCK_TIMESTAMP(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_SRC = ie.encounter_id
    AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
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
            WHEN '1' THEN '婵炴垶鎸撮崑鎾剁磼閻欐瑥瀚·渚€鏌?'
            WHEN '2' THEN '婵炲瓨绮岄惉鍏碱殽閸ヮ剙绠ラ悗锝庡亝闁?'
            WHEN '3' THEN '婵炴垶鎸搁ˇ杈殽閸ヮ剙绠ラ悗锝庡亝闁?'
            WHEN '4' THEN '闂佹悶鍎茬粙鎾搭殽閸ヮ剙绠ラ悗锝庡亝闁?'
            ELSE op.optlevel
        END AS surgery_level_name,
        op.cutlevel AS surg_type_code,
        op.cutlevel AS surg_type_no,
        CASE op.cutlevel
            WHEN '1' THEN 'I缂備緡鍋夐褔宕硅箛娑樼煑?'
            WHEN '2' THEN 'II缂備緡鍋夐褔宕硅箛娑樼煑?'
            WHEN '3' THEN 'III缂備緡鍋夐褔宕硅箛娑樼煑?'
            WHEN '4' THEN 'IV缂備緡鍋夐褔宕硅箛娑樼煑?'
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
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂佸憡鐟﹂悧妤呮偉?', '%闂佸憡鍔曠粔褰掑焵?', '%闂佸憡鍔曠粔鑸电閺夋垟鏋?', '%闁荤偞绋堥崑鎾剁磼閻橆偀鍋撻崘鍙夋殽濠电偛鐭佸畷鐢稿几?']) THEN 1 ELSE 0 END AS has_recanalization,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂佽皫灞戒簽婵?闂佸綊娼ч鍡楋耿?', '%闂佹眹鍎遍幊鎰閹捐绀嗛柛銉墯閻?', '%闂佺厧鍢查顓炍涢弻銉﹀€?']) THEN 1 ELSE 0 END AS has_ep_surgery,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%DBS%', '%闂佺厧鐡ㄩ崹鍓佹崲娓氣偓閺屽牓濡歌閺嗏晠鏌涢幒鏂垮妺缂?']) THEN 1 ELSE 0 END AS has_dbs,
        CASE WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂?缂備礁鑻悘婵嬪春?', '%闂佽壈灏欓崑鎾愁渻閸啣娑㈠焵?']) THEN 1 ELSE 0 END AS ren_biopsy_flag,
        CASE
            WHEN COALESCE(opt.editname, opt.name, op.designedoptname, '') ILIKE ANY (ARRAY['%闂?缂備礁鑻悘婵嬪春?', '%闂佽壈灏欓崑鎾愁渻閸啣娑㈠焵?']) THEN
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
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
    AND dx.diagnosis_pri_sec_code = 98451
LEFT JOIN public.value_set enc_vs
    ON CAST(ie.encounter_type_code AS varchar) = enc_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.value_set dis_out_vs
    ON CAST(ie.discharge_outcome_code AS varchar) = dis_out_vs.value_id
LEFT JOIN ods_win60.organization adm_org
    ON ie.adm_dept_id = adm_org.org_id
    AND ie.hospital_soid = adm_org.hospital_soid
LEFT JOIN ods_win60.organization cur_org
    ON ie.current_dept_id = cur_org.org_id
    AND ie.hospital_soid = cur_org.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
    AND hos.is_del='0'
;

CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_01_base_key
ON tmp.tmp_hsct_qctag_surg_rpt_01_base (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_02_fee;

CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_02_fee
(
    ENCOUNTER_ID varchar(64),
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    INP_TOTAL_FEE_AMT numeric(19,4),
    INP_DRUG_FEE_AMT numeric(19,4)
);

INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_02_fee
(
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    INP_TOTAL_FEE_AMT,
    INP_DRUG_FEE_AMT
)
SELECT
    m.ENCOUNTER_ID,
    m.SYS_SOID,
    m.HOSP_SCOPE_SOID,
    CAST(COALESCE(SUM(COALESCE(bd.retail_amount, bd.standard_amount, 0)), 0) AS numeric(19,4)) AS INP_TOTAL_FEE_AMT,
    CAST(COALESCE(SUM(CASE
        WHEN COALESCE(bd.billing_resource_name, '') ILIKE '%闂?'
          OR COALESCE(bd.national_catalog_product_name, '') ILIKE '%闂?'
          OR COALESCE(bd.local_product_name, '') ILIKE '%闂?'
        THEN COALESCE(bd.retail_amount, bd.standard_amount, 0)
        ELSE 0
    END), 0) AS numeric(19,4)) AS INP_DRUG_FEE_AMT
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_bill_detail bd
    ON m.ENCOUNTER_ID_SRC = bd.encounter_id
    AND m.HOSPITAL_SOID_SRC = bd.hospital_soid
WHERE COALESCE(bd.lake_del_flag, 0) = 0
GROUP BY m.ENCOUNTER_ID, m.SYS_SOID, m.HOSP_SCOPE_SOID
;

CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_02_fee_key
ON tmp.tmp_hsct_qctag_surg_rpt_02_fee (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_03_lis;

CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_03_lis
(
    ENCOUNTER_ID varchar(64),
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    RESULT_AT timestamp,
    ANC_COUNT_VAL numeric(9,2),
    PLT_COUNT_VAL numeric(9,2)
);

INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_03_lis
(
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    RESULT_AT,
    ANC_COUNT_VAL,
    PLT_COUNT_VAL
)
SELECT
    m.ENCOUNTER_ID,
    m.SYS_SOID,
    m.HOSP_SCOPE_SOID,
    COALESCE(lr.resulttime, ll.reporttime, ll.pubdatetime, ll.exectime) AS RESULT_AT,
    CAST(MAX(CASE
        WHEN COALESCE(lr.itemname, '') ILIKE '%婵炴垶鎼╅崢浠嬪焵椤戭剙鎳愰悡?'
          OR COALESCE(lr.itemname, '') ILIKE '%ANC%'
        THEN CASE
            WHEN REGEXP_REPLACE(COALESCE(lr.resultvalue::text, lr.result, lr.resultchar, ''), '[^0-9\.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$'
            THEN CAST(REGEXP_REPLACE(COALESCE(lr.resultvalue::text, lr.result, lr.resultchar, ''), '[^0-9\.]', '', 'g') AS numeric)
            ELSE 0
        END
        ELSE 0
    END) AS numeric(9,2)) AS ANC_COUNT_VAL,
    CAST(MAX(CASE
        WHEN COALESCE(lr.itemname, '') ILIKE '%闁荤偞绋堥崑鎾绘倶韫囨挾绠叉繝?'
          OR COALESCE(lr.itemname, '') ILIKE '%PLT%'
        THEN CASE
            WHEN REGEXP_REPLACE(COALESCE(lr.resultvalue::text, lr.result, lr.resultchar, ''), '[^0-9\.]', '', 'g') ~ '^[0-9]+(\.[0-9]+)?$'
            THEN CAST(REGEXP_REPLACE(COALESCE(lr.resultvalue::text, lr.result, lr.resultchar, ''), '[^0-9\.]', '', 'g') AS numeric)
            ELSE 0
        END
        ELSE 0
    END) AS numeric(9,2)) AS PLT_COUNT_VAL
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
INNER JOIN ods_wn_lis.lis_list ll
    ON ll.cureno = m.ENCOUNTER_ID
INNER JOIN ods_wn_lis.lis_result lr
    ON ll.applyno = lr.applyno
WHERE
    COALESCE(ll.lake_del_flag, 0) = 0
    AND COALESCE(lr.lake_del_flag, 0) = 0
    AND (
        COALESCE(lr.itemname, '') ILIKE '%婵炴垶鎼╅崢浠嬪焵椤戭剙鎳愰悡?'
        OR COALESCE(lr.itemname, '') ILIKE '%ANC%'
        OR COALESCE(lr.itemname, '') ILIKE '%闁荤偞绋堥崑鎾绘倶韫囨挾绠叉繝?'
        OR COALESCE(lr.itemname, '') ILIKE '%PLT%'
    )
GROUP BY m.ENCOUNTER_ID, m.SYS_SOID, m.HOSP_SCOPE_SOID, COALESCE(lr.resulttime, ll.reporttime, ll.pubdatetime, ll.exectime)
;

CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_03_lis_key
ON tmp.tmp_hsct_qctag_surg_rpt_03_lis (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_04_engraft;

CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_04_engraft
(
    ENCOUNTER_ID varchar(64),
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    ENGRAFTMENT_AT timestamp,
    ANC_COUNT_VAL numeric(9,2),
    PLT_COUNT_VAL numeric(9,2),
    BLOOD_STB_DAY numeric(9,2),
    ENGRAFT_100D_FLAG varchar(8)
);

INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_04_engraft
(
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    ENGRAFTMENT_AT,
    ANC_COUNT_VAL,
    PLT_COUNT_VAL,
    BLOOD_STB_DAY,
    ENGRAFT_100D_FLAG
)
SELECT
    b.ENCOUNTER_ID,
    b.SYS_SOID,
    b.HOSP_SCOPE_SOID,
    MIN(CASE
        WHEN l.ANC_COUNT_VAL > 0.5 AND l.PLT_COUNT_VAL > 20
        THEN l.RESULT_AT
        ELSE b.TRANSPLANT_AT
    END) AS ENGRAFTMENT_AT,
    CAST(MAX(COALESCE(l.ANC_COUNT_VAL, 0)) AS numeric(9,2)) AS ANC_COUNT_VAL,
    CAST(MAX(COALESCE(l.PLT_COUNT_VAL, 0)) AS numeric(9,2)) AS PLT_COUNT_VAL,
    CAST(SUM(CASE WHEN l.ANC_COUNT_VAL > 0.5 AND l.PLT_COUNT_VAL > 20 THEN 1 ELSE 0 END) AS numeric(9,2)) AS BLOOD_STB_DAY,
    CASE
        WHEN SUM(CASE
            WHEN l.ANC_COUNT_VAL > 0.5
             AND l.PLT_COUNT_VAL > 20
             AND l.RESULT_AT <= b.TRANSPLANT_AT + INTERVAL '100 days'
            THEN 1 ELSE 0
        END) >= 3 THEN '98175'
        ELSE '98176'
    END AS ENGRAFT_100D_FLAG
FROM tmp.tmp_hsct_qctag_surg_rpt_01_base b
LEFT JOIN tmp.tmp_hsct_qctag_surg_rpt_03_lis l
    ON b.ENCOUNTER_ID = l.ENCOUNTER_ID
    AND b.SYS_SOID = l.SYS_SOID
    AND b.HOSP_SCOPE_SOID = l.HOSP_SCOPE_SOID
GROUP BY b.ENCOUNTER_ID, b.SYS_SOID, b.HOSP_SCOPE_SOID, b.TRANSPLANT_AT
;

CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_04_engraft_key
ON tmp.tmp_hsct_qctag_surg_rpt_04_engraft (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_05_emr;

CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_05_emr
(
    ENCOUNTER_ID varchar(64),
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    INDIC_EVAL_FLAG varchar(8),
    INDIC_EVAL_AT timestamp,
    INDIC_EVAL_NO varchar(64),
    INDIC_UNFIT_REASON varchar(128),
    AGVHD_GRADE_CODE varchar(64),
    AGVHD_GRADE_NO varchar(64),
    AGVHD_GRADE_NAME varchar(128),
    AGVHD_ONSET_AT timestamp,
    CGVHD_DIAGNOSIS_AT timestamp,
    INDICATION_OK_FLAG varchar(8),
    SEV_AGVHD_100D_FLAG varchar(8),
    CGVHD_FLAG varchar(8),
    NRM_100D_FLAG varchar(8),
    DEATH_CAUSE_CLS_CODE varchar(64),
    DEATH_CAUSE_CLS_NO varchar(64),
    DEATH_CAUSE_CLS_NAME varchar(128)
);

INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_05_emr
(
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    INDIC_EVAL_FLAG,
    INDIC_EVAL_AT,
    INDIC_EVAL_NO,
    INDIC_UNFIT_REASON,
    AGVHD_GRADE_CODE,
    AGVHD_GRADE_NO,
    AGVHD_GRADE_NAME,
    AGVHD_ONSET_AT,
    CGVHD_DIAGNOSIS_AT,
    INDICATION_OK_FLAG,
    SEV_AGVHD_100D_FLAG,
    CGVHD_FLAG,
    NRM_100D_FLAG,
    DEATH_CAUSE_CLS_CODE,
    DEATH_CAUSE_CLS_NO,
    DEATH_CAUSE_CLS_NAME
)
SELECT
    b.ENCOUNTER_ID,
    b.SYS_SOID,
    b.HOSP_SCOPE_SOID,
    CASE WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂備緡鍋勯崐鍝ヨ姳閼碱剚瀚?' THEN 1 ELSE 0 END) > 0 THEN '98175' ELSE '98176' END AS INDIC_EVAL_FLAG,
    MIN(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂備緡鍋勯崐鍝ヨ姳閼碱剚瀚?' THEN COALESCE(ec.modified_at, ec.created_at) ELSE b.CREATED_AT END) AS INDIC_EVAL_AT,
    CASE
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%婵炴垶鎸哥粔鍫曨敄娓氣偓瀹曘儵宕奸妷銏犱壕闁稿本姘ㄧ€瑰鎮?' THEN 1 ELSE 0 END) > 0 THEN '2'
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂備緡鍋勯崐鍝ヨ姳閼碱剚瀚?' THEN 1 ELSE 0 END) > 0 THEN '1'
        ELSE '3'
    END AS INDIC_EVAL_NO,
    CASE
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%婵炴垶鎸哥粔鍫曨敄娓氣偓瀹曘儵宕奸妷銏犱壕闁稿本姘ㄧ€瑰鎮?' THEN 1 ELSE 0 END) > 0 THEN '闂佹眹鍎遍幊搴☆啅閼姐倖濯奸柡澶庢硶缁夊潡鏌涢弽褎鍣归柟顖氱墛缁嬪顓奸崶璺哄墾闂佸憡鑹鹃悧鎾诲焵椤掆偓閸婂摜鑺遍懠顒佸珰?'
        ELSE '闂佸搫鐗滄禍锝夘敊閸ヮ亗浜归柡鍥ㄦ皑閻熸繄绱掑Δ瀣暠闁诡喖閰ｉ弻鍛村磼濮樺崬鐣ㄩ柣鐘叉矗缁€浣烘暜椤愶箑鐐?'
    END AS INDIC_UNFIT_REASON,
    CASE
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂?' OR ec.inp_emr_content_plain_text ILIKE '%IV%' THEN 1 ELSE 0 END) > 0 THEN '4'
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂?' OR ec.inp_emr_content_plain_text ILIKE '%III%' THEN 1 ELSE 0 END) > 0 THEN '3'
        ELSE '0'
    END AS AGVHD_GRADE_CODE,
    CASE
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂?' OR ec.inp_emr_content_plain_text ILIKE '%IV%' THEN 1 ELSE 0 END) > 0 THEN '4'
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂?' OR ec.inp_emr_content_plain_text ILIKE '%III%' THEN 1 ELSE 0 END) > 0 THEN '3'
        ELSE '0'
    END AS AGVHD_GRADE_NO,
    CASE
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂?' OR ec.inp_emr_content_plain_text ILIKE '%IV%' THEN 1 ELSE 0 END) > 0 THEN '闂佹剚浜风徊鎸庮殽?'
        WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%闂?' OR ec.inp_emr_content_plain_text ILIKE '%III%' THEN 1 ELSE 0 END) > 0 THEN '闂佹剚浜楅崹缁橆殽?'
        ELSE '闂佸搫鍟版慨鐢稿焵椤戞儳鍔滈柍褜鍓﹀﹢鍢℉D'
    END AS AGVHD_GRADE_NAME,
    MIN(CASE
        WHEN ec.inp_emr_content_plain_text ILIKE '%闂佽鍏欓崕鏌ュ焵椤掑绠沄HD%'
          OR ec.inp_emr_content_plain_text ILIKE '%闂佽鍏欓崕鏌ュ焵椤戭剙鎲涢埡渚囨富鐎广儱娲ら埛鏍煙閼告娈旀い鏃€鐗楃粙?'
        THEN COALESCE(ec.modified_at, ec.created_at)
        ELSE b.CREATED_AT
    END) AS AGVHD_ONSET_AT,
    MIN(CASE
        WHEN ec.inp_emr_content_plain_text ILIKE '%闂侀€涚┒閸ㄦ椽鍩€椤掑绠沄HD%'
          OR ec.inp_emr_content_plain_text ILIKE '%闂侀€涚┒閸ㄦ椽鍩€椤戭剙鎲涢埡渚囨富鐎广儱娲ら埛鏍煙閼告娈旀い鏃€鐗楃粙?'
        THEN COALESCE(ec.modified_at, ec.created_at)
        ELSE b.CREATED_AT
    END) AS CGVHD_DIAGNOSIS_AT,
    CASE WHEN SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%婵炴垶鎸哥粔鍫曨敄娓氣偓瀹曘儵宕奸妷銏犱壕闁稿本姘ㄧ€瑰鎮?' THEN 1 ELSE 0 END) > 0 THEN '98176' ELSE '98175' END AS INDICATION_OK_FLAG,
    CASE
        WHEN SUM(CASE
            WHEN (
                ec.inp_emr_content_plain_text ILIKE '%闂佽鍏欓崕鏌ュ焵椤掑绠沄HD%'
                OR ec.inp_emr_content_plain_text ILIKE '%闂佽鍏欓崕鏌ュ焵椤戭剙鎲涢埡渚囨富鐎广儱娲ら埛鏍煙閼告娈旀い鏃€鐗楃粙?'
            )
            AND (
                ec.inp_emr_content_plain_text ILIKE '%闂?'
                OR ec.inp_emr_content_plain_text ILIKE '%III%'
                OR ec.inp_emr_content_plain_text ILIKE '%闂?'
                OR ec.inp_emr_content_plain_text ILIKE '%IV%'
                OR ec.inp_emr_content_plain_text ILIKE '%闂備焦褰冪粔瀵糕偓?'
            )
            THEN 1 ELSE 0
        END) > 0 THEN '98175' ELSE '98176'
    END AS SEV_AGVHD_100D_FLAG,
    CASE
        WHEN SUM(CASE
            WHEN ec.inp_emr_content_plain_text ILIKE '%闂侀€涚┒閸ㄦ椽鍩€椤掑绠沄HD%'
              OR ec.inp_emr_content_plain_text ILIKE '%闂侀€涚┒閸ㄦ椽鍩€椤戭剙鎲涢埡渚囨富鐎广儱娲ら埛鏍煙閼告娈旀い鏃€鐗楃粙?'
            THEN 1 ELSE 0
        END) > 0 THEN '98175' ELSE '98176'
    END AS CGVHD_FLAG,
    CASE
        WHEN b.DISCH_DEATH_FLAG = '98175'
         AND b.DEATH_AT <= b.TRANSPLANT_AT + INTERVAL '100 days'
         AND SUM(CASE WHEN ec.inp_emr_content_plain_text ILIKE '%婵犮垼娉涚粔纾嬨亹閸屾凹娼伴悹浣瑰▕椤?' OR ec.inp_emr_content_plain_text ILIKE '%闂佸憡顭囬崰搴ゃ亹閸岀偞鍎夐柛娑卞弾濡插鏌?' THEN 1 ELSE 0 END) = 0
        THEN '98175' ELSE '98176'
    END AS NRM_100D_FLAG,
    CASE
        WHEN b.DISCH_DEATH_FLAG = '98175' THEN 'NRM'
        ELSE 'ALIVE'
    END AS DEATH_CAUSE_CLS_CODE,
    CASE
        WHEN b.DISCH_DEATH_FLAG = '98175' THEN '1'
        ELSE '0'
    END AS DEATH_CAUSE_CLS_NO,
    CASE
        WHEN b.DISCH_DEATH_FLAG = '98175' THEN '闂傚倸鐗忛崑娑⑺囬弻銉ョ煑闁瑰鍎愰崝銉ッ瑰┃鎯у⒉闁搞劊鍔戝浠嬪閻樺弶鏆ュ┑顔界箚椤斿﹥顨?'
        ELSE '闂佸搫鐗滄禍婵嬵敆鐎涙顩?'
    END AS DEATH_CAUSE_CLS_NAME
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_hsct_qctag_surg_rpt_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
    AND m.SYS_SOID = b.SYS_SOID
    AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON b.ENCOUNTER_ID_SRC = ec.encounter_id
    AND b.HOSPITAL_SOID_SRC = ec.hospital_soid
WHERE COALESCE(ec.lake_del_flag, 0) = 0
   OR ec.inp_emr_content_id IS NULL
GROUP BY b.ENCOUNTER_ID, b.SYS_SOID, b.HOSP_SCOPE_SOID, b.DISCH_DEATH_FLAG, b.DEATH_AT, b.TRANSPLANT_AT
;

CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_05_emr_key
ON tmp.tmp_hsct_qctag_surg_rpt_05_emr (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_final;

CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_final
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
    TRANSPLANT_AT timestamp,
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
    SURG_EXEC_ID varchar(64),
    SURGERY_FLAG varchar(8),
    AHSCT_SURGERY_FLAG varchar(8),
    HOSPITAL_STAY_DAYS numeric(9,2),
    DISCH_OCC_BED_DAYS numeric(9,2),
    INP_TOTAL_FEE_AMT numeric(19,4),
    INP_DRUG_FEE_AMT numeric(19,4),
    INDIC_EVAL_FLAG varchar(8),
    INDIC_EVAL_AT timestamp,
    INDIC_EVAL_NO varchar(64),
    INDIC_UNFIT_REASON varchar(128),
    ENGRAFTMENT_AT timestamp,
    ANC_COUNT_VAL numeric(9,2),
    PLT_COUNT_VAL numeric(9,2),
    BLOOD_STB_DAY numeric(9,2),
    AGVHD_GRADE_CODE varchar(64),
    AGVHD_GRADE_NO varchar(64),
    AGVHD_GRADE_NAME varchar(128),
    AGVHD_ONSET_AT timestamp,
    CGVHD_DIAGNOSIS_AT timestamp,
    INDICATION_OK_FLAG varchar(8),
    ENGRAFT_100D_FLAG varchar(8),
    SEV_AGVHD_100D_FLAG varchar(8),
    CGVHD_FLAG varchar(8),
    DISCH_DEATH_FLAG varchar(8),
    NRM_100D_FLAG varchar(8),
    DEATH_AT timestamp,
    DEATH_CAUSE_CLS_CODE varchar(64),
    DEATH_CAUSE_CLS_NO varchar(64),
    DEATH_CAUSE_CLS_NAME varchar(128),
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

INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_final
(
    ENCOUNTER_ID, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME, PERSON_ID, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME, TRANSPLANT_AT, ADMIT_AT, ADMIT_DEPT_ID, ADMIT_DEPT_NO, ADMIT_DEPT_NAME, DISCHARGE_AT, DISCH_DEPT_ID, DISCH_DEPT_NO, DISCH_DEPT_NAME, ATTENDING_DOCTOR_ID, ATTENDING_DOCTOR_NO, ATTENDING_DOCTOR_NAME, PRIMARY_DIAG_NO, PRIMARY_DIAG_NAME, SURG_START_AT, SURG_END_AT, SURG_OPRT_CODE, SURG_OPRT_NO, SURG_OPRT_NAME, SURG_EXEC_ID, SURGERY_FLAG, AHSCT_SURGERY_FLAG, HOSPITAL_STAY_DAYS, DISCH_OCC_BED_DAYS, INP_TOTAL_FEE_AMT, INP_DRUG_FEE_AMT, INDIC_EVAL_FLAG, INDIC_EVAL_AT, INDIC_EVAL_NO, INDIC_UNFIT_REASON, ENGRAFTMENT_AT, ANC_COUNT_VAL, PLT_COUNT_VAL, BLOOD_STB_DAY, AGVHD_GRADE_CODE, AGVHD_GRADE_NO, AGVHD_GRADE_NAME, AGVHD_ONSET_AT, CGVHD_DIAGNOSIS_AT, INDICATION_OK_FLAG, ENGRAFT_100D_FLAG, SEV_AGVHD_100D_FLAG, CGVHD_FLAG, DISCH_DEATH_FLAG, NRM_100D_FLAG, DEATH_AT, DEATH_CAUSE_CLS_CODE, DEATH_CAUSE_CLS_NO, DEATH_CAUSE_CLS_NAME, CURRENT_STATUS, HOSPITAL_AREA_ID, HOSPITAL_AREA_NO, HOSP_SCOPE_SOID, HOSPITAL_SOID, SYS_SOID, IS_DEL, CREATED_AT, MODIFIED_AT, SYS_DATA_SOURCE, IS_SYNC, LOCAL_CREATED_AT, LOCAL_MODIFIED_AT, SOURCE_TABLE_CREATED_AT, LOCAL_TABLE_CREATED_AT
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
    b.TRANSPLANT_AT,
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
    b.SURG_EXEC_ID,
    b.SURGERY_FLAG,
    b.AHSCT_SURGERY_FLAG,
    b.HOSPITAL_STAY_DAYS,
    b.DISCH_OCC_BED_DAYS,
    COALESCE(fee.INP_TOTAL_FEE_AMT, 0) AS INP_TOTAL_FEE_AMT,
    COALESCE(fee.INP_DRUG_FEE_AMT, 0) AS INP_DRUG_FEE_AMT,
    emr.INDIC_EVAL_FLAG,
    emr.INDIC_EVAL_AT,
    emr.INDIC_EVAL_NO,
    emr.INDIC_UNFIT_REASON,
    eng.ENGRAFTMENT_AT,
    eng.ANC_COUNT_VAL,
    eng.PLT_COUNT_VAL,
    eng.BLOOD_STB_DAY,
    emr.AGVHD_GRADE_CODE,
    emr.AGVHD_GRADE_NO,
    emr.AGVHD_GRADE_NAME,
    emr.AGVHD_ONSET_AT,
    emr.CGVHD_DIAGNOSIS_AT,
    emr.INDICATION_OK_FLAG,
    eng.ENGRAFT_100D_FLAG,
    emr.SEV_AGVHD_100D_FLAG,
    emr.CGVHD_FLAG,
    b.DISCH_DEATH_FLAG,
    emr.NRM_100D_FLAG,
    b.DEATH_AT,
    emr.DEATH_CAUSE_CLS_CODE,
    emr.DEATH_CAUSE_CLS_NO,
    emr.DEATH_CAUSE_CLS_NAME,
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
FROM tmp.tmp_hsct_qctag_surg_rpt_01_base b
LEFT JOIN tmp.tmp_hsct_qctag_surg_rpt_02_fee fee
    ON b.ENCOUNTER_ID = fee.ENCOUNTER_ID
    AND b.SYS_SOID = fee.SYS_SOID
    AND b.HOSP_SCOPE_SOID = fee.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_hsct_qctag_surg_rpt_04_engraft eng
    ON b.ENCOUNTER_ID = eng.ENCOUNTER_ID
    AND b.SYS_SOID = eng.SYS_SOID
    AND b.HOSP_SCOPE_SOID = eng.HOSP_SCOPE_SOID
LEFT JOIN tmp.tmp_hsct_qctag_surg_rpt_05_emr emr
    ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
    AND b.SYS_SOID = emr.SYS_SOID
    AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
;

DELETE FROM public.HSCT_QCTAG_SURG_RPT t
USING tmp.tmp_hsct_qctag_surg_rpt_main m
WHERE t.ENCOUNTER_ID = m.ENCOUNTER_ID AND t.SYS_SOID = m.SYS_SOID AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;

INSERT INTO public.HSCT_QCTAG_SURG_RPT
(
    ENCOUNTER_ID, -- 就诊标识
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编码
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编码
    GENDER_NAME, -- 性别名称
    TRANSPLANT_AT, -- 移植日期
    ADMIT_AT, -- 入院时间
    ADMIT_DEPT_ID, -- 入院科室标识
    ADMIT_DEPT_NO, -- 入院科室编码
    ADMIT_DEPT_NAME, -- 入院科室名称
    DISCHARGE_AT, -- 出院时间
    DISCH_DEPT_ID, -- 出院科室标识
    DISCH_DEPT_NO, -- 出院科室编码
    DISCH_DEPT_NAME, -- 出院科室名称
    ATTENDING_DOCTOR_ID, -- 主治医生标识
    ATTENDING_DOCTOR_NO, -- 主治医生工号
    ATTENDING_DOCTOR_NAME, -- 主治医生姓名
    PRIMARY_DIAG_NO, -- 主诊断编码
    PRIMARY_DIAG_NAME, -- 主诊断名称
    SURG_START_AT, -- 手术开始时间
    SURG_END_AT, -- 手术结束时间
    SURG_OPRT_CODE, -- 主手术操作代码
    SURG_OPRT_NO, -- 主手术操作编码
    SURG_OPRT_NAME, -- 主手术操作名称
    SURG_EXEC_ID, -- 手术执行记录标识
    SURGERY_FLAG, -- 手术标志
    AHSCT_SURGERY_FLAG, -- 异基因造血干细胞移植手术标志
    HOSPITAL_STAY_DAYS, -- 实际在院住院天数
    DISCH_OCC_BED_DAYS, -- 出院占床日数
    INP_TOTAL_FEE_AMT, -- 住院总费用金额
    INP_DRUG_FEE_AMT, -- 住院药品费用金额
    INDIC_EVAL_FLAG, -- 适应证评估标志
    INDIC_EVAL_AT, -- 适应证评估日期
    INDIC_EVAL_NO, -- 适应证评估结果
    INDIC_UNFIT_REASON, -- 适应证不符合原因
    ENGRAFTMENT_AT, -- 造血重建达标时间
    ANC_COUNT_VAL, -- 外周血中性粒细胞值
    PLT_COUNT_VAL, -- 血小板计数值
    BLOOD_STB_DAY, -- 血象连续稳定天数
    AGVHD_GRADE_CODE, -- 急性GVHD分级代码
    AGVHD_GRADE_NO, -- 急性GVHD分级编码
    AGVHD_GRADE_NAME, -- 急性GVHD分级名称
    AGVHD_ONSET_AT, -- 急性GVHD发生时间
    CGVHD_DIAGNOSIS_AT, -- 慢性GVHD诊断时间
    INDICATION_OK_FLAG, -- 适应证正确标志
    ENGRAFT_100D_FLAG, -- 术后100天内造血重建标志
    SEV_AGVHD_100D_FLAG, -- 重度急性GVHD标志
    CGVHD_FLAG, -- 慢性GVHD标志
    DISCH_DEATH_FLAG, -- 出院方式为死亡标志
    NRM_100D_FLAG, -- 术后100天内非复发死亡标志
    DEATH_AT, -- 死亡时间
    DEATH_CAUSE_CLS_CODE, -- 死因分类代码
    DEATH_CAUSE_CLS_NO, -- 死因分类编码
    DEATH_CAUSE_CLS_NAME, -- 死因分类名称
    CURRENT_STATUS, -- 当前记录状态
    HOSPITAL_AREA_ID, -- 院区标识
    HOSPITAL_AREA_NO, -- 院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT, -- 最后修改日期时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地入库时间
)
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编码
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 个人信息标识
    f.FULL_NAME AS FULL_NAME, -- 姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编码
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.TRANSPLANT_AT AS TRANSPLANT_AT, -- 移植日期
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID, -- 入院科室标识
    f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO, -- 入院科室编码
    f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME, -- 入院科室名称
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.DISCH_DEPT_ID AS DISCH_DEPT_ID, -- 出院科室标识
    f.DISCH_DEPT_NO AS DISCH_DEPT_NO, -- 出院科室编码
    f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME, -- 出院科室名称
    f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, -- 主治医生标识
    f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, -- 主治医生工号
    f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, -- 主治医生姓名
    f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, -- 主诊断编码
    f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, -- 主诊断名称
    f.SURG_START_AT AS SURG_START_AT, -- 手术开始时间
    f.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    f.SURG_OPRT_CODE AS SURG_OPRT_CODE, -- 主手术操作代码
    f.SURG_OPRT_NO AS SURG_OPRT_NO, -- 主手术操作编码
    f.SURG_OPRT_NAME AS SURG_OPRT_NAME, -- 主手术操作名称
    f.SURG_EXEC_ID AS SURG_EXEC_ID, -- 手术执行记录标识
    f.SURGERY_FLAG AS SURGERY_FLAG, -- 手术标志
    f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG, -- 异基因造血干细胞移植手术标志
    f.HOSPITAL_STAY_DAYS AS HOSPITAL_STAY_DAYS, -- 实际在院住院天数
    f.DISCH_OCC_BED_DAYS AS DISCH_OCC_BED_DAYS, -- 出院占床日数
    f.INP_TOTAL_FEE_AMT AS INP_TOTAL_FEE_AMT, -- 住院总费用金额
    f.INP_DRUG_FEE_AMT AS INP_DRUG_FEE_AMT, -- 住院药品费用金额
    f.INDIC_EVAL_FLAG AS INDIC_EVAL_FLAG, -- 适应证评估标志
    f.INDIC_EVAL_AT AS INDIC_EVAL_AT, -- 适应证评估日期
    f.INDIC_EVAL_NO AS INDIC_EVAL_NO, -- 适应证评估结果
    f.INDIC_UNFIT_REASON AS INDIC_UNFIT_REASON, -- 适应证不符合原因
    f.ENGRAFTMENT_AT AS ENGRAFTMENT_AT, -- 造血重建达标时间
    f.ANC_COUNT_VAL AS ANC_COUNT_VAL, -- 外周血中性粒细胞值
    f.PLT_COUNT_VAL AS PLT_COUNT_VAL, -- 血小板计数值
    f.BLOOD_STB_DAY AS BLOOD_STB_DAY, -- 血象连续稳定天数
    f.AGVHD_GRADE_CODE AS AGVHD_GRADE_CODE, -- 急性GVHD分级代码
    f.AGVHD_GRADE_NO AS AGVHD_GRADE_NO, -- 急性GVHD分级编码
    f.AGVHD_GRADE_NAME AS AGVHD_GRADE_NAME, -- 急性GVHD分级名称
    f.AGVHD_ONSET_AT AS AGVHD_ONSET_AT, -- 急性GVHD发生时间
    f.CGVHD_DIAGNOSIS_AT AS CGVHD_DIAGNOSIS_AT, -- 慢性GVHD诊断时间
    f.INDICATION_OK_FLAG AS INDICATION_OK_FLAG, -- 适应证正确标志
    f.ENGRAFT_100D_FLAG AS ENGRAFT_100D_FLAG, -- 术后100天内造血重建标志
    f.SEV_AGVHD_100D_FLAG AS SEV_AGVHD_100D_FLAG, -- 重度急性GVHD标志
    f.CGVHD_FLAG AS CGVHD_FLAG, -- 慢性GVHD标志
    f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG, -- 出院方式为死亡标志
    f.NRM_100D_FLAG AS NRM_100D_FLAG, -- 术后100天内非复发死亡标志
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.DEATH_CAUSE_CLS_CODE AS DEATH_CAUSE_CLS_CODE, -- 死因分类代码
    f.DEATH_CAUSE_CLS_NO AS DEATH_CAUSE_CLS_NO, -- 死因分类编码
    f.DEATH_CAUSE_CLS_NAME AS DEATH_CAUSE_CLS_NAME, -- 死因分类名称
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编码
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 逻辑删除
    f.CREATED_AT AS CREATED_AT, -- 创建日期时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 最后修改日期时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入库时间
FROM tmp.tmp_hsct_qctag_surg_rpt_final f
;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_main;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_01_base;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_02_fee;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_03_lis;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_04_engraft;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_05_emr;

DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_final;

