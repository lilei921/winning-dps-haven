# 作业: 体外膜肺氧合技术_60 - SQL脚本

共 4 个子作业

## 子作业 1 (job501331008961374210 - ECMO_QCTAG_DEV_REC_60)

目标表：PUBLIC.ECMO_QCTAG_DEV_REC


```sql
-- group: QC-体外膜肺氧合（ECMO）技术
-- job_id: 501331008961374210
-- job_name: ECMO_QCTAG_DEV_REC_60
-- job_update_time: 2026-06-25 16:52:06
-- exported_at: 2026-07-07T10:28:02
-- ============================================================
-- ECMO_QCTAG_DEV_REC 体外膜肺氧合（ECMO）技术 HDW 抽取脚本
-- 目标表: public.ECMO_QCTAG_DEV_REC
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- ECMO_QCTAG_DEV_REC HDW ODS extraction
-- source schema ods target schema public
-- Component instances are derived from ECMO-related inpatient order items.
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_dev_rec_main;
CREATE TABLE tmp.tmp_ecmo_qctag_dev_rec_main
(
ECMO_RUN_ID varchar(64),
COMPONENT_ID varchar(64),
source_surgery_id numeric,
source_component_id numeric,
source_encounter_id numeric,
source_hospital_soid numeric,
ENCOUNTER_ID varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_ecmo_qctag_dev_rec_main
(
ECMO_RUN_ID,
COMPONENT_ID,
source_surgery_id,
source_component_id,
source_encounter_id,
source_hospital_soid,
ENCOUNTER_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
CAST(oi.cli_order_item_id AS VARCHAR) AS COMPONENT_ID,
surg.clibasic_surg_enc_info_id AS source_surgery_id,
oi.cli_order_item_id AS source_component_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
(ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
AND (oi.order_item_content LIKE '%氧合器%' 
OR oi.order_item_content LIKE '%泵头%' 
OR oi.order_item_content LIKE '%管路%' 
OR oi.order_item_content LIKE '%ECMO%' 
OR oi.order_item_content LIKE '%体外膜肺氧合%')
UNION
SELECT DISTINCT
CAST(surg.clibasic_surg_enc_info_id AS VARCHAR) AS ECMO_RUN_ID,
CAST(oi.cli_order_item_id AS VARCHAR) AS COMPONENT_ID,
surg.clibasic_surg_enc_info_id AS source_surgery_id,
oi.cli_order_item_id AS source_component_id,
ie.encounter_id AS source_encounter_id,
ie.hospital_soid AS source_hospital_soid,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
AND (oi.order_item_content LIKE '%氧合器%' 
OR oi.order_item_content LIKE '%泵头%' 
OR oi.order_item_content LIKE '%管路%' 
OR oi.order_item_content LIKE '%ECMO%' 
OR oi.order_item_content LIKE '%体外膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_dev_rec_main_key ON tmp.tmp_ecmo_qctag_dev_rec_main(ECMO_RUN_ID,
     COMPONENT_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
CREATE INDEX idx_tmp_ecmo_qctag_dev_rec_main_enc ON tmp.tmp_ecmo_qctag_dev_rec_main(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_dev_rec_01_base;
CREATE TABLE tmp.tmp_ecmo_qctag_dev_rec_01_base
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
INSERT INTO tmp.tmp_ecmo_qctag_dev_rec_01_base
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
COALESCE(surg.surgery_start_at,
     ie.first_admitted_to_ward_at,
     ie.created_at) AS RECORD_AT,
CAST(COALESCE(surg.current_dept_id,
     ie.current_dept_id) AS VARCHAR) AS ECMO_DEPT_ID,
COALESCE(surg.current_dept_no,
     ie.current_dept_no) AS ECMO_DEPT_NO,
COALESCE(surg.current_dept_name,
     ie.current_dept_name) AS ECMO_DEPT_NAME,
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
COALESCE(ie.is_del,
     surg.is_del,
     0) AS IS_DEL,
COALESCE(surg.created_at,
     ie.created_at) AS CREATED_AT,
-- TO_CHAR(COALESCE(surg.created_at,
     ie.created_at),
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
TO_CHAR(surg.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_dev_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
(COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_dev_rec_01_base_key ON tmp.tmp_ecmo_qctag_dev_rec_01_base(ECMO_RUN_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_dev_rec_05_ae;
CREATE TABLE tmp.tmp_ecmo_qctag_dev_rec_05_ae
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
INSERT INTO tmp.tmp_ecmo_qctag_dev_rec_05_ae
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
MIN(
CASE 
WHEN ae.sjzt LIKE '%停泵%' 
OR ae.sjcbqk LIKE '%停泵%' 
OR ae.kssbyy LIKE '%停泵%' 
THEN ae.lake_modified_at 
END) AS PUMP_STOP_AT,
MIN(
CASE 
WHEN ae.sjzt LIKE '%置管%' 
OR ae.sjcbqk LIKE '%置管%' 
OR ae.kssbyy LIKE '%置管%' 
THEN ae.lake_modified_at 
END) AS CANN_ACC_AT,
MIN(
CASE 
WHEN ae.sjzt LIKE '%并发%' 
OR ae.sjcbqk LIKE '%并发%' 
OR ae.kssbyy LIKE '%并发%' 
THEN ae.lake_modified_at 
END) AS COMPL_AT,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%循环管路%' 
OR ae.sjcbqk LIKE '%循环管路%' 
OR ae.kssbyy LIKE '%循环管路%' 
OR ae.sjzt LIKE '%管路进气%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CIR_AIR_ENT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%停泵故障%' 
OR ae.sjcbqk LIKE '%停泵故障%' 
OR ae.kssbyy LIKE '%停泵故障%' 
OR ae.sjzt LIKE '%停泵%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUMP_STOP_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%置管意外%' 
OR ae.sjcbqk LIKE '%置管意外%' 
OR ae.kssbyy LIKE '%置管意外%' 
OR ae.sjzt LIKE '%置管%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CANN_ACC_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%氧合器故障%' 
OR ae.sjcbqk LIKE '%氧合器故障%' 
OR ae.kssbyy LIKE '%氧合器故障%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS OXYG_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%泵头故障%' 
OR ae.sjcbqk LIKE '%泵头故障%' 
OR ae.kssbyy LIKE '%泵头故障%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUMP_HD_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%管路脱落%' 
OR ae.sjcbqk LIKE '%管路脱落%' 
OR ae.kssbyy LIKE '%管路脱落%' 
OR ae.sjzt LIKE '%脱管%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CIR_DISLOD_FLAG
FROM tmp.tmp_ecmo_qctag_dev_rec_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_blsj.aers_event ae
ON ie.imrn = ae.zyh
WHERE
COALESCE(ae.lake_del_flag,
     0) = 0
GROUP BY
m.ECMO_RUN_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_dev_rec_99_final;
CREATE TABLE tmp.tmp_ecmo_qctag_dev_rec_99_final
(
ECMO_RUN_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
COMPONENT_ID varchar(64),
COMP_START_AT timestamp,
COMP_END_AT timestamp,
COMP_TYPE_NO varchar(64),
COMP_TYPE_NAME varchar(128),
COMP_LOT_NO varchar(64),
COMP_STATUS_NO varchar(64),
COMP_STATUS_NAME varchar(128),
DEV_EVENT_ID varchar(64),
DEV_EVENT_AT timestamp,
ECMO_COMP_USE_FLAG varchar(8),
OXYG_COMP_FLAG varchar(8),
PUMP_HD_COMP_FLAG varchar(8),
CIR_COMP_FLAG varchar(8),
OXYG_FAIL_FLAG varchar(8),
PUMP_HD_FAIL_FLAG varchar(8),
CIR_DISLOD_FLAG varchar(8),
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
INSERT INTO tmp.tmp_ecmo_qctag_dev_rec_99_final
(
ECMO_RUN_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
COMPONENT_ID,
COMP_START_AT,
COMP_END_AT,
COMP_TYPE_NO,
COMP_TYPE_NAME,
COMP_LOT_NO,
COMP_STATUS_NO,
COMP_STATUS_NAME,
DEV_EVENT_ID,
DEV_EVENT_AT,
ECMO_COMP_USE_FLAG,
OXYG_COMP_FLAG,
PUMP_HD_COMP_FLAG,
CIR_COMP_FLAG,
OXYG_FAIL_FLAG,
PUMP_HD_FAIL_FLAG,
CIR_DISLOD_FLAG,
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
m.ECMO_RUN_ID,
m.ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME,
b.PERSON_ID,
b.FULL_NAME,
m.COMPONENT_ID,
COALESCE(oi.continuous_admin_at,
     oi.prevent_at,
     oi.created_at,
     b.RECORD_AT) AS COMP_START_AT,
COALESCE(oi.discharged_at,
     oi.modified_at,
     b.DISCHARGE_AT,
     b.RECORD_AT) AS COMP_END_AT,
CASE
WHEN oi.order_item_content LIKE '%氧合器%' 
THEN '02'
WHEN oi.order_item_content LIKE '%泵头%' 
THEN '01'
WHEN oi.order_item_content LIKE '%管路%' 
THEN '05'
ELSE '09'
END AS COMP_TYPE_NO,
CASE
WHEN oi.order_item_content LIKE '%氧合器%' 
THEN '氧合器'
WHEN oi.order_item_content LIKE '%泵头%' 
THEN '泵头'
WHEN oi.order_item_content LIKE '%管路%' 
THEN '管路'
ELSE '其他组件'
END AS COMP_TYPE_NAME,
COALESCE(oi.goods_no,
     oi.cs_no,
     m.COMPONENT_ID) AS COMP_LOT_NO,
CAST(COALESCE(oi.is_del,
     0) AS VARCHAR) AS COMP_STATUS_NO,
CASE 
WHEN COALESCE(oi.is_del,
     0) = 0 
THEN '启用' 
ELSE '停用' 
END AS COMP_STATUS_NAME,
COALESCE(ae.ECMO_RUN_ID,
     m.ECMO_RUN_ID) AS DEV_EVENT_ID,
COALESCE(ae.PUMP_STOP_AT,
     ae.CANN_ACC_AT,
     ae.COMPL_AT,
     b.RECORD_AT) AS DEV_EVENT_AT,
'98175' AS ECMO_COMP_USE_FLAG,
CASE 
WHEN oi.order_item_content LIKE '%氧合器%' 
THEN '98175' 
ELSE '98176' 
END AS OXYG_COMP_FLAG,
CASE 
WHEN oi.order_item_content LIKE '%泵头%' 
THEN '98175' 
ELSE '98176' 
END AS PUMP_HD_COMP_FLAG,
CASE 
WHEN oi.order_item_content LIKE '%管路%' 
THEN '98175' 
ELSE '98176' 
END AS CIR_COMP_FLAG,
COALESCE(ae.OXYG_FAIL_FLAG,
     '98176') AS OXYG_FAIL_FLAG,
COALESCE(ae.PUMP_HD_FAIL_FLAG,
     '98176') AS PUMP_HD_FAIL_FLAG,
COALESCE(ae.CIR_DISLOD_FLAG,
     '98176') AS CIR_DISLOD_FLAG,
b.CURRENT_STATUS,
b.HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID,
b.HOSPITAL_SOID,
b.SYS_SOID,
COALESCE(oi.is_del,
     b.IS_DEL) AS IS_DEL,
COALESCE(oi.created_at,
     b.CREATED_AT) AS CREATED_AT,
CLOCK_TIMESTAMP() AS MODIFIED_AT,
b.SYS_SOID AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
TO_CHAR(oi.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_dev_rec_main m
INNER JOIN tmp.tmp_ecmo_qctag_dev_rec_01_base b
ON m.ECMO_RUN_ID = b.ECMO_RUN_ID
AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
AND m.SYS_SOID = b.SYS_SOID
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_component_id = oi.cli_order_item_id
AND m.source_hospital_soid = oi.hospital_soid
LEFT JOIN tmp.tmp_ecmo_qctag_dev_rec_05_ae ae
ON m.ECMO_RUN_ID = ae.ECMO_RUN_ID
AND m.HOSP_SCOPE_SOID = ae.HOSP_SCOPE_SOID
AND m.SYS_SOID = ae.SYS_SOID
;
DELETE 
FROM public.ECMO_QCTAG_DEV_REC t
USING tmp.tmp_ecmo_qctag_dev_rec_main m
WHERE
t.ECMO_RUN_ID = m.ECMO_RUN_ID
AND     t.COMPONENT_ID = m.COMPONENT_ID
AND     t.SYS_SOID = m.SYS_SOID
AND     t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.ECMO_QCTAG_DEV_REC
(
ECMO_RUN_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
COMPONENT_ID,
COMP_START_AT,
COMP_END_AT,
COMP_TYPE_NO,
COMP_TYPE_NAME,
COMP_LOT_NO,
COMP_STATUS_NO,
COMP_STATUS_NAME,
DEV_EVENT_ID,
DEV_EVENT_AT,
ECMO_COMP_USE_FLAG,
OXYG_COMP_FLAG,
PUMP_HD_COMP_FLAG,
CIR_COMP_FLAG,
OXYG_FAIL_FLAG,
PUMP_HD_FAIL_FLAG,
CIR_DISLOD_FLAG,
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
f.ECMO_RUN_ID,
     -- ECMO治疗记录标识,
f.ENCOUNTER_ID,
     -- 就诊标识,
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码,
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编码,
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称,
f.PERSON_ID,
     -- 个人信息标识,
f.FULL_NAME,
     -- 姓名,
f.COMPONENT_ID,
     -- 设备组件实例标识,
f.COMP_START_AT,
     -- 设备组件启用时间,
f.COMP_END_AT,
     -- 设备组件终止时间,
f.COMP_TYPE_NO,
     -- 设备组件类型编码,
f.COMP_TYPE_NAME,
     -- 设备组件类型名称,
f.COMP_LOT_NO,
     -- 设备组件批号,
f.COMP_STATUS_NO,
     -- 设备组件状态编码,
f.COMP_STATUS_NAME,
     -- 设备组件状态名称,
f.DEV_EVENT_ID,
     -- 设备事件标识,
f.DEV_EVENT_AT,
     -- 设备事件发生时间,
f.ECMO_COMP_USE_FLAG,
     -- ECMO设备组件使用标志,
f.OXYG_COMP_FLAG,
     -- 氧合器组件标志,
f.PUMP_HD_COMP_FLAG,
     -- 泵头组件标志,
f.CIR_COMP_FLAG,
     -- 管路组件标志,
f.OXYG_FAIL_FLAG,
     -- 氧合器故障标志,
f.PUMP_HD_FAIL_FLAG,
     -- 泵头故障标志,
f.CIR_DISLOD_FLAG,
     -- 管路意外脱管标志,
f.CURRENT_STATUS,
     -- 当前记录状态,
f.HOSPITAL_AREA_ID,
     -- 院区标识,
f.HOSPITAL_AREA_NO,
     -- 院区编码,
f.HOSP_SCOPE_SOID,
     -- 医疗机构SOID,
f.HOSPITAL_SOID,
     -- 医院SOID,
f.SYS_SOID,
     -- 系统SOID,
f.IS_DEL,
     -- 逻辑删除,
f.CREATED_AT,
     -- 创建日期时间,
f.MODIFIED_AT,
     -- 最后修改日期时间,
f.SYS_DATA_SOURCE,
     -- 系统数据来源,
f.IS_SYNC,
     -- 是否同步,
f.LOCAL_CREATED_AT,
     -- 本地创建时间,
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间,
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间,
f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ecmo_qctag_dev_rec_99_final f
;
```

## 子作业 2 (job501331964591597570 - ECMO_QCTAG_FOLLOWUP_60)

目标表：PUBLIC.ECMO_QCTAG_FOLLOWUP


```sql
-- ============================================================
-- ECMO_QCTAG_FOLLOWUP 体外膜肺氧合（ECMO）技术 HDW 抽取脚本
-- 目标表: public.ECMO_QCTAG_FOLLOWUP
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- ECMO_QCTAG_FOLLOWUP HDW ODS extraction
-- source schema ods target schema public
-- Follow-up data uses p_visit_plan_patient,
     p_visit_record and p_specialized_plan.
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_followup_main_key ON tmp.tmp_ecmo_qctag_followup_main(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
CREATE INDEX idx_tmp_ecmo_qctag_followup_main_enc ON tmp.tmp_ecmo_qctag_followup_main(source_encounter_id,
     source_hospital_soid);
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
COALESCE(surg.surgery_start_at,
     ie.first_admitted_to_ward_at,
     ie.created_at) AS RECORD_AT,
CAST(COALESCE(surg.current_dept_id,
     ie.current_dept_id) AS VARCHAR) AS ECMO_DEPT_ID,
COALESCE(surg.current_dept_no,
     ie.current_dept_no) AS ECMO_DEPT_NO,
COALESCE(surg.current_dept_name,
     ie.current_dept_name) AS ECMO_DEPT_NAME,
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
COALESCE(ie.is_del,
     surg.is_del,
     0) AS IS_DEL,
COALESCE(surg.created_at,
     ie.created_at) AS CREATED_AT,
TO_CHAR(COALESCE(surg.created_at,
     ie.created_at),
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
(COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_followup_01_base_key ON tmp.tmp_ecmo_qctag_followup_01_base(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
(COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
GROUP BY
m.ENCOUNTER_ID,
m.source_encounter_id,
m.source_hospital_soid,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
;
CREATE INDEX idx_tmp_ecmo_qctag_followup_02_run_key ON tmp.tmp_ecmo_qctag_followup_02_run(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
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
MIN(
CASE 
WHEN ae.sjzt LIKE '%停泵%' 
OR ae.sjcbqk LIKE '%停泵%' 
OR ae.kssbyy LIKE '%停泵%' 
THEN ae.lake_modified_at 
END) AS PUMP_STOP_AT,
MIN(
CASE 
WHEN ae.sjzt LIKE '%置管%' 
OR ae.sjcbqk LIKE '%置管%' 
OR ae.kssbyy LIKE '%置管%' 
THEN ae.lake_modified_at 
END) AS CANN_ACC_AT,
MIN(
CASE 
WHEN ae.sjzt LIKE '%并发%' 
OR ae.sjcbqk LIKE '%并发%' 
OR ae.kssbyy LIKE '%并发%' 
THEN ae.lake_modified_at 
END) AS COMPL_AT,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%循环管路%' 
OR ae.sjcbqk LIKE '%循环管路%' 
OR ae.kssbyy LIKE '%循环管路%' 
OR ae.sjzt LIKE '%管路进气%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CIR_AIR_ENT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%停泵故障%' 
OR ae.sjcbqk LIKE '%停泵故障%' 
OR ae.kssbyy LIKE '%停泵故障%' 
OR ae.sjzt LIKE '%停泵%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUMP_STOP_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%置管意外%' 
OR ae.sjcbqk LIKE '%置管意外%' 
OR ae.kssbyy LIKE '%置管意外%' 
OR ae.sjzt LIKE '%置管%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CANN_ACC_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%氧合器故障%' 
OR ae.sjcbqk LIKE '%氧合器故障%' 
OR ae.kssbyy LIKE '%氧合器故障%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS OXYG_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%泵头故障%' 
OR ae.sjcbqk LIKE '%泵头故障%' 
OR ae.kssbyy LIKE '%泵头故障%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUMP_HD_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%管路脱落%' 
OR ae.sjcbqk LIKE '%管路脱落%' 
OR ae.kssbyy LIKE '%管路脱落%' 
OR ae.sjzt LIKE '%脱管%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CIR_DISLOD_FLAG
FROM tmp.tmp_ecmo_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_blsj.aers_event ae
ON ie.imrn = ae.zyh
WHERE
COALESCE(ae.lake_del_flag,
     0) = 0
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
MIN(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.visit_date::timestamp)) AS FOLLOWUP_AT,
MIN(COALESCE(vr.record_code,
     pp.plan_patient_code)) AS FOLLOWUP_ID,
'随访管理系统' AS FOLLOWUP_SOURCE,
CASE
WHEN MIN(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '365 days' 
THEN '1Y'
WHEN MIN(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '30 days' 
THEN '30D'
ELSE 'OTHER'
END AS FOLLOWUP_WIN_NO,
CASE
WHEN MIN(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '365 days' 
THEN '1年'
WHEN MIN(COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.visit_date::timestamp)) >= r.ECMO_START_AT + INTERVAL '30 days' 
THEN '30天'
ELSE '其他'
END AS FOLLOWUP_WIN_NAME,
CAST(COALESCE(MAX(vr.exec_status),
     MAX(pp.exec_status),
     0) AS VARCHAR) AS FOLLOWUP_STATUS_NO,
CASE
WHEN MAX(
CASE 
WHEN COALESCE(vr.remark,
     pp.remark,
     pp.close_reason,
     pp.handle_suggestion,
     '') LIKE '%死亡%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '死亡'
WHEN MAX(
CASE 
WHEN COALESCE(vr.remark,
     pp.remark,
     pp.close_reason,
     pp.handle_suggestion,
     '') LIKE '%失访%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '失访'
WHEN COALESCE(MAX(vr.exec_status),
     MAX(pp.exec_status),
     0) = 1 
THEN '已随访'
ELSE '未随访'
END AS FOLLOWUP_STATUS_NAME,
MIN(
CASE 
WHEN COALESCE(vr.remark,
     pp.remark,
     pp.close_reason,
     pp.handle_suggestion,
     '') LIKE '%死亡%' 
THEN COALESCE(vr.visit_date::timestamp,
     pp.actual_visit_date,
     pp.visit_date::timestamp) 
END) AS DEATH_AT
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
COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(vr.is_delete,
     0) = 0
AND COALESCE(sp.is_delete,
     0) = 0
AND (COALESCE(pp.plan_name,
     '') LIKE '%ECMO%' 
OR COALESCE(pp.plan_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(sp.plan_name,
     '') LIKE '%ECMO%' 
OR COALESCE(sp.plan_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(vr.remark,
     '') LIKE '%ECMO%')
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
COALESCE(fu.FOLLOWUP_AT,
     r.ECMO_START_AT) AS FOLLOWUP_AT,
COALESCE(fu.FOLLOWUP_ID,
     b.ENCOUNTER_ID || '_NO_FOLLOWUP') AS FOLLOWUP_ID,
COALESCE(fu.FOLLOWUP_SOURCE,
     '随访管理系统') AS FOLLOWUP_SOURCE,
COALESCE(fu.FOLLOWUP_WIN_NO,
     'OTHER') AS FOLLOWUP_WIN_NO,
COALESCE(fu.FOLLOWUP_WIN_NAME,
     '其他') AS FOLLOWUP_WIN_NAME,
COALESCE(fu.FOLLOWUP_STATUS_NO,
     '0') AS FOLLOWUP_STATUS_NO,
COALESCE(fu.FOLLOWUP_STATUS_NAME,
     '未随访') AS FOLLOWUP_STATUS_NAME,
CASE 
WHEN fu.FOLLOWUP_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS ECMO_FUP_REC_FLAG,
CASE 
WHEN COALESCE(fu.FOLLOWUP_AT,
     CURRENT_DATE::timestamp) >= r.ECMO_START_AT + INTERVAL '30 days' 
THEN '98175' 
ELSE '98176' 
END AS FUP_30D_WIN_FLAG,
CASE 
WHEN ae.PUMP_STOP_FAIL_FLAG = '98175' 
AND COALESCE(fu.FOLLOWUP_AT,
     CURRENT_DATE::timestamp) <= r.ECMO_START_AT + INTERVAL '30 days' 
THEN '98175' 
ELSE '98176' 
END AS DEATH_30D_FLAG,
CASE 
WHEN COALESCE(fu.FOLLOWUP_AT,
     CURRENT_DATE::timestamp) >= r.ECMO_START_AT + INTERVAL '365 days' 
THEN '98175' 
ELSE '98176' 
END AS FUP_1Y_WIN_FLAG,
CASE 
WHEN fu.FOLLOWUP_ID IS NOT NULL 
AND COALESCE(fu.FOLLOWUP_STATUS_NAME,
     '') NOT LIKE '%死亡%' 
AND COALESCE(fu.FOLLOWUP_STATUS_NAME,
     '') NOT LIKE '%失访%' 
THEN '98175' 
ELSE '98176' 
END AS SURV_1Y_FLAG,
CASE 
WHEN fu.FOLLOWUP_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS EFFECT_FOLLOW_FLAG,
CASE 
WHEN fu.FOLLOWUP_ID IS NULL 
OR COALESCE(fu.FOLLOWUP_STATUS_NAME,
     '') LIKE '%失访%' 
THEN '98175' 
ELSE '98176' 
END AS LOST_FOLLOW_FLAG,
fu.DEATH_AT,
'98176' AS UPLOAD_FLAG,
'未上报' AS UPLOAD_RECV_ORG,
COALESCE(fu.FOLLOWUP_AT,
     r.ECMO_START_AT) AS UPLOAD_AT,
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
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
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
DELETE 
FROM public.ECMO_QCTAG_FOLLOWUP t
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
f.ENCOUNTER_ID,
     -- 就诊标识,
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码,
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编码,
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称,
f.PERSON_ID,
     -- 个人信息标识,
f.FULL_NAME,
     -- 姓名,
f.BIRTH_DATE,
     -- 出生日期,
f.GENDER_CODE,
     -- 性别代码,
f.GENDER_NO,
     -- 性别编码,
f.GENDER_NAME,
     -- 性别名称,
f.ECMO_RUN_ID,
     -- ECMO治疗记录标识,
f.ECMO_START_AT,
     -- ECMO治疗开始时间,
f.FOLLOWUP_AT,
     -- 随访时间,
f.FOLLOWUP_ID,
     -- 随访记录标识,
f.FOLLOWUP_SOURCE,
     -- 随访数据来源,
f.FOLLOWUP_WIN_NO,
     -- 随访窗口期编码,
f.FOLLOWUP_WIN_NAME,
     -- 随访窗口期名称,
f.FOLLOWUP_STATUS_NO,
     -- 随访状态编码,
f.FOLLOWUP_STATUS_NAME,
     -- 随访状态名称,
f.ECMO_FUP_REC_FLAG,
     -- ECMO随访记录标志,
f.FUP_30D_WIN_FLAG,
     -- ECMO术后满30天随访期标志,
f.DEATH_30D_FLAG,
     -- ECMO术后30天内死亡标志,
f.FUP_1Y_WIN_FLAG,
     -- ECMO术后满1年随访期标志,
f.SURV_1Y_FLAG,
     -- ECMO术后1年存活标志,
f.EFFECT_FOLLOW_FLAG,
     -- 有效随访标志,
f.LOST_FOLLOW_FLAG,
     -- 受者失访标志,
f.DEATH_AT,
     -- 死亡时间,
f.UPLOAD_FLAG,
     -- 数据上报标志,
f.UPLOAD_RECV_ORG,
     -- 上报接收单位,
f.UPLOAD_AT,
     -- 上报时间,
f.UPLOAD_RPT_ID,
     -- 上报记录标识,
f.CURRENT_STATUS,
     -- 当前记录状态,
f.HOSPITAL_AREA_ID,
     -- 院区标识,
f.HOSPITAL_AREA_NO,
     -- 院区编码,
f.HOSP_SCOPE_SOID,
     -- 医疗机构SOID,
f.HOSPITAL_SOID,
     -- 医院SOID,
f.SYS_SOID,
     -- 系统SOID,
f.IS_DEL,
     -- 逻辑删除,
f.CREATED_AT,
     -- 创建日期时间,
f.MODIFIED_AT,
     -- 最后修改日期时间,
f.SYS_DATA_SOURCE,
     -- 系统数据来源,
f.IS_SYNC,
     -- 是否同步,
f.LOCAL_CREATED_AT,
     -- 本地创建时间,
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间,
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间,
f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ecmo_qctag_followup_99_final f
;
```

## 子作业 3 (job501331384771012611 - ECMO_QCTAG_FU_PLAN_60)

目标表：PUBLIC.ECMO_QCTAG_FU_PLAN


```sql
-- ============================================================
-- ECMO_QCTAG_FU_PLAN 体外膜肺氧合（ECMO）技术 HDW 抽取脚本
-- 目标表: public.ECMO_QCTAG_FU_PLAN
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- ECMO_QCTAG_FU_PLAN HDW ODS extraction
-- source schema ods target schema public
-- Follow-up plans use p_visit_plan_patient and p_specialized_plan.
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_fu_plan_main;
CREATE TABLE tmp.tmp_ecmo_qctag_fu_plan_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_ecmo_qctag_fu_plan_main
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_fu_plan_main_key ON tmp.tmp_ecmo_qctag_fu_plan_main(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
CREATE INDEX idx_tmp_ecmo_qctag_fu_plan_main_enc ON tmp.tmp_ecmo_qctag_fu_plan_main(source_encounter_id,
     source_hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_fu_plan_01_base;
CREATE TABLE tmp.tmp_ecmo_qctag_fu_plan_01_base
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
INSERT INTO tmp.tmp_ecmo_qctag_fu_plan_01_base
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
COALESCE(surg.surgery_start_at,
     ie.first_admitted_to_ward_at,
     ie.created_at) AS RECORD_AT,
CAST(COALESCE(surg.current_dept_id,
     ie.current_dept_id) AS VARCHAR) AS ECMO_DEPT_ID,
COALESCE(surg.current_dept_no,
     ie.current_dept_no) AS ECMO_DEPT_NO,
COALESCE(surg.current_dept_name,
     ie.current_dept_name) AS ECMO_DEPT_NAME,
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
COALESCE(ie.is_del,
     surg.is_del,
     0) AS IS_DEL,
COALESCE(surg.created_at,
     ie.created_at) AS CREATED_AT,
TO_CHAR(COALESCE(surg.created_at,
     ie.created_at),
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
(COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_fu_plan_01_base_key ON tmp.tmp_ecmo_qctag_fu_plan_01_base(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_fu_plan_02_run;
CREATE TABLE tmp.tmp_ecmo_qctag_fu_plan_02_run
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
ECMO_RUN_ID varchar(64),
ECMO_START_AT timestamp
);
INSERT INTO tmp.tmp_ecmo_qctag_fu_plan_02_run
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
FROM tmp.tmp_ecmo_qctag_fu_plan_main m
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
CAST(COALESCE(op.designedoptcode,
     op.regoptid) AS varchar) AS surgery_no,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_name,
CASE
WHEN op.visitid ~ '^\d+(\.\d+)?$' 
THEN op.visitid::numeric
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric
ELSE NULL
END AS encounter_id,
CAST(op.inhospitalno AS varchar) AS mahp_no,
CASE
WHEN NULLIF(op.starttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.starttime,
     '')::timestamp
WHEN NULLIF(op.starttime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.starttime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.starttime,
     'YYYYMMDD')
WHEN op.opertime IS NOT NULL 
THEN op.opertime
WHEN NULLIF(op.operadate,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.operadate,
     '')::timestamp
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(op.endtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.endtime,
     '')::timestamp
WHEN NULLIF(op.endtime,
     '') ~ '^\d{14}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDDHH24MISS')
WHEN NULLIF(op.endtime,
     '') ~ '^\d{8}$' 
THEN to_timestamp(op.endtime,
     'YYYYMMDD')
ELSE NULL
END AS surgery_end_at,
CASE 
WHEN op.operatorid ~ '^\d+(\.\d+)?$' 
THEN op.operatorid::numeric 
ELSE NULL 
END AS surgery_chief_id,
CAST(op.operatorid AS varchar) AS surgery_chief_no,
CAST(op.operatorname AS varchar) AS surgery_chief_name,
NULL::numeric AS first_assistant_doctor_id,
NULL::varchar AS first_assistant_doctor_no,
NULL::varchar AS first_assistant_doctor_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CAST(op.optlevel AS varchar) AS surgery_level_name,
CAST(COALESCE(op.designedoptname,
     op.optbody,
     op.regoptid) AS varchar) AS surgery_ext_name,
0::numeric AS unplan_surgery_iatro_flag,
0::numeric AS unplan_surgery_noniatro_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS complication_flag,
0::numeric AS death_flag,
0::numeric AS low_risk_death_flag,
CAST(op.name AS varchar) AS patient_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
CASE 
WHEN NULLIF(op.admittime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.admittime,
     '')::timestamp 
ELSE NULL 
END AS admmitted_at,
CASE 
WHEN NULLIF(op.leavehospitaltime,
     '') ~ '^\d{4}-\d{2}-\d{2}' 
THEN NULLIF(op.leavehospitaltime,
     '')::timestamp 
ELSE NULL 
END AS discharged_at,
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
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS surg_infect_flag,
NULL::numeric AS surg_blood_volume,
NULL::numeric AS encounter_type_code,
0::numeric AS unplanned_reoperation_flag,
NULL::numeric AS hospital_area_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
COALESCE(op.lake_del_flag,
     0)::smallint AS is_del,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
NULL::numeric AS created_by,
op.lake_modified_at AS modified_at,
NULL::numeric AS modified_by,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag,
CASE 
WHEN op.optlevel = '3' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l3_flag,
CASE 
WHEN op.optlevel = '4' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_l4_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1::numeric 
ELSE 0::numeric 
END AS oper_cmpl_flag,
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
(COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
GROUP BY
m.ENCOUNTER_ID,
m.source_encounter_id,
m.source_hospital_soid,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
;
CREATE INDEX idx_tmp_ecmo_qctag_fu_plan_02_run_key ON tmp.tmp_ecmo_qctag_fu_plan_02_run(ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_fu_plan_03_plan;
CREATE TABLE tmp.tmp_ecmo_qctag_fu_plan_03_plan
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
FU_PLAN_AT timestamp,
FU_PLAN_ID varchar(128),
FU_PLAN_STATUS_NO varchar(64),
FU_PLAN_STATUS_NAME varchar(128),
FU_ENC_30D_ID varchar(64),
FOLLOWUP_30D_AT timestamp,
FU_ENC_1Y_ID varchar(64),
FOLLOWUP_1Y_AT timestamp
);
INSERT INTO tmp.tmp_ecmo_qctag_fu_plan_03_plan
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID,
FU_PLAN_AT,
FU_PLAN_ID,
FU_PLAN_STATUS_NO,
FU_PLAN_STATUS_NAME,
FU_ENC_30D_ID,
FOLLOWUP_30D_AT,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT
)
SELECT
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
MIN(COALESCE(pp.actual_visit_date,
     pp.visit_date::timestamp,
     pp.create_time)) AS FU_PLAN_AT,
MIN(pp.plan_patient_code) AS FU_PLAN_ID,
CAST(COALESCE(MAX(pp.exec_status),
     MAX(pp.visit_status),
     MAX(sp.plan_status),
     0) AS VARCHAR) AS FU_PLAN_STATUS_NO,
CASE
WHEN COALESCE(MAX(pp.exec_status),
     0) = 1 
THEN '执行'
WHEN COALESCE(MAX(pp.is_stop),
     0) = 1 
THEN '终止'
ELSE '计划'
END AS FU_PLAN_STATUS_NAME,
m.ENCOUNTER_ID AS FU_ENC_30D_ID,
MIN(
CASE 
WHEN COALESCE(pp.actual_visit_date,
     pp.visit_date::timestamp,
     pp.create_time) >= r.ECMO_START_AT + INTERVAL '30 days' 
THEN COALESCE(pp.actual_visit_date,
     pp.visit_date::timestamp,
     pp.create_time) 
END) AS FOLLOWUP_30D_AT,
m.ENCOUNTER_ID AS FU_ENC_1Y_ID,
MIN(
CASE 
WHEN COALESCE(pp.actual_visit_date,
     pp.visit_date::timestamp,
     pp.create_time) >= r.ECMO_START_AT + INTERVAL '365 days' 
THEN COALESCE(pp.actual_visit_date,
     pp.visit_date::timestamp,
     pp.create_time) 
END) AS FOLLOWUP_1Y_AT
FROM tmp.tmp_ecmo_qctag_fu_plan_main m
INNER JOIN tmp.tmp_ecmo_qctag_fu_plan_02_run r
ON m.ENCOUNTER_ID = r.ENCOUNTER_ID
AND m.HOSP_SCOPE_SOID = r.HOSP_SCOPE_SOID
AND m.SYS_SOID = r.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
WHERE
COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(sp.is_delete,
     0) = 0
AND (COALESCE(pp.plan_name,
     '') LIKE '%ECMO%' 
OR COALESCE(pp.plan_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(sp.plan_name,
     '') LIKE '%ECMO%' 
OR COALESCE(sp.plan_name,
     '') LIKE '%体外膜肺氧合%')
GROUP BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_ecmo_qctag_fu_plan_99_final;
CREATE TABLE tmp.tmp_ecmo_qctag_fu_plan_99_final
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
FU_PLAN_AT timestamp,
FU_PLAN_ID varchar(128),
FU_PLAN_STATUS_NO varchar(64),
FU_PLAN_STATUS_NAME varchar(128),
ECMO_RUN_ID varchar(64),
ECMO_START_AT timestamp,
ECMO_FUP_PLAN_FLAG varchar(8),
FU_WIN_30D_FLAG varchar(8),
FU_ENC_30D_ID varchar(64),
FOLLOWUP_30D_AT timestamp,
FU_WIN_1Y_FLAG varchar(8),
FU_ENC_1Y_ID varchar(64),
FOLLOWUP_1Y_AT timestamp,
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
INSERT INTO tmp.tmp_ecmo_qctag_fu_plan_99_final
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
FU_PLAN_AT,
FU_PLAN_ID,
FU_PLAN_STATUS_NO,
FU_PLAN_STATUS_NAME,
ECMO_RUN_ID,
ECMO_START_AT,
ECMO_FUP_PLAN_FLAG,
FU_WIN_30D_FLAG,
FU_ENC_30D_ID,
FOLLOWUP_30D_AT,
FU_WIN_1Y_FLAG,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT,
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
COALESCE(fp.FU_PLAN_AT,
     r.ECMO_START_AT) AS FU_PLAN_AT,
COALESCE(fp.FU_PLAN_ID,
     b.ENCOUNTER_ID || '_NO_FU_PLAN') AS FU_PLAN_ID,
COALESCE(fp.FU_PLAN_STATUS_NO,
     '0') AS FU_PLAN_STATUS_NO,
COALESCE(fp.FU_PLAN_STATUS_NAME,
     '未计划') AS FU_PLAN_STATUS_NAME,
r.ECMO_RUN_ID,
r.ECMO_START_AT,
CASE 
WHEN fp.FU_PLAN_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS ECMO_FUP_PLAN_FLAG,
CASE 
WHEN COALESCE(fp.FOLLOWUP_30D_AT,
     CURRENT_DATE::timestamp) >= r.ECMO_START_AT + INTERVAL '30 days' 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_30D_FLAG,
COALESCE(fp.FU_ENC_30D_ID,
     b.ENCOUNTER_ID) AS FU_ENC_30D_ID,
COALESCE(fp.FOLLOWUP_30D_AT,
     r.ECMO_START_AT + INTERVAL '30 days') AS FOLLOWUP_30D_AT,
CASE 
WHEN COALESCE(fp.FOLLOWUP_1Y_AT,
     CURRENT_DATE::timestamp) >= r.ECMO_START_AT + INTERVAL '365 days' 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_1Y_FLAG,
COALESCE(fp.FU_ENC_1Y_ID,
     b.ENCOUNTER_ID) AS FU_ENC_1Y_ID,
COALESCE(fp.FOLLOWUP_1Y_AT,
     r.ECMO_START_AT + INTERVAL '365 days') AS FOLLOWUP_1Y_AT,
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
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_fu_plan_01_base b
INNER JOIN tmp.tmp_ecmo_qctag_fu_plan_02_run r
ON b.ENCOUNTER_ID = r.ENCOUNTER_ID
AND b.HOSP_SCOPE_SOID = r.HOSP_SCOPE_SOID
AND b.SYS_SOID = r.SYS_SOID
LEFT JOIN tmp.tmp_ecmo_qctag_fu_plan_03_plan fp
ON b.ENCOUNTER_ID = fp.ENCOUNTER_ID
AND b.HOSP_SCOPE_SOID = fp.HOSP_SCOPE_SOID
AND b.SYS_SOID = fp.SYS_SOID
;
DELETE 
FROM public.ECMO_QCTAG_FU_PLAN t
USING tmp.tmp_ecmo_qctag_fu_plan_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND     t.SYS_SOID = m.SYS_SOID
AND     t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.ECMO_QCTAG_FU_PLAN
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
FU_PLAN_AT,
FU_PLAN_ID,
FU_PLAN_STATUS_NO,
FU_PLAN_STATUS_NAME,
ECMO_RUN_ID,
ECMO_START_AT,
ECMO_FUP_PLAN_FLAG,
FU_WIN_30D_FLAG,
FU_ENC_30D_ID,
FOLLOWUP_30D_AT,
FU_WIN_1Y_FLAG,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT,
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
     -- 就诊标识,
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码,
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编码,
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称,
f.PERSON_ID,
     -- 个人信息标识,
f.FULL_NAME,
     -- 姓名,
f.BIRTH_DATE,
     -- 出生日期,
f.GENDER_CODE,
     -- 性别代码,
f.GENDER_NO,
     -- 性别编码,
f.GENDER_NAME,
     -- 性别名称,
f.FU_PLAN_AT,
     -- 计划开始时间,
f.FU_PLAN_ID,
     -- 随访计划标识,
f.FU_PLAN_STATUS_NO,
     -- 随访计划状态编码,
f.FU_PLAN_STATUS_NAME,
     -- 随访计划状态名称,
f.ECMO_RUN_ID,
     -- ECMO治疗记录标识,
f.ECMO_START_AT,
     -- ECMO治疗开始时间,
f.ECMO_FUP_PLAN_FLAG,
     -- ECMO随访计划标志,
f.FU_WIN_30D_FLAG,
     -- 满30天随访完成标志,
f.FU_ENC_30D_ID,
     -- 满30天随访就诊标识,
f.FOLLOWUP_30D_AT,
     -- 满30天计划随访日期,
f.FU_WIN_1Y_FLAG,
     -- 满1年随访完成标志,
f.FU_ENC_1Y_ID,
     -- 满1年随访就诊标识,
f.FOLLOWUP_1Y_AT,
     -- 满1年计划随访日期,
f.CURRENT_STATUS,
     -- 当前记录状态,
f.HOSPITAL_AREA_ID,
     -- 院区标识,
f.HOSPITAL_AREA_NO,
     -- 院区编码,
f.HOSP_SCOPE_SOID,
     -- 医疗机构SOID,
f.HOSPITAL_SOID,
     -- 医院SOID,
f.SYS_SOID,
     -- 系统SOID,
f.IS_DEL,
     -- 逻辑删除,
f.CREATED_AT,
     -- 创建日期时间,
f.MODIFIED_AT,
     -- 最后修改日期时间,
f.SYS_DATA_SOURCE,
     -- 系统数据来源,
f.IS_SYNC,
     -- 是否同步,
f.LOCAL_CREATED_AT,
     -- 本地创建时间,
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间,
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间,
f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ecmo_qctag_fu_plan_99_final f
;
```

## 子作业 4 (job501331734810847235 - ECMO_QCTAG_TRT_RPT_60)

目标表：PUBLIC.ECMO_QCTAG_TRT_RPT


```sql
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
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
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
AND (COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_trt_rpt_main_key ON tmp.tmp_ecmo_qctag_trt_rpt_main(ECMO_RUN_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
CREATE INDEX idx_tmp_ecmo_qctag_trt_rpt_main_enc ON tmp.tmp_ecmo_qctag_trt_rpt_main(source_encounter_id,
     source_hospital_soid);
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
COALESCE(surg.surgery_start_at,
     ie.first_admitted_to_ward_at,
     ie.created_at) AS RECORD_AT,
CAST(COALESCE(surg.current_dept_id,
     ie.current_dept_id) AS VARCHAR) AS ECMO_DEPT_ID,
COALESCE(surg.current_dept_no,
     ie.current_dept_no) AS ECMO_DEPT_NO,
COALESCE(surg.current_dept_name,
     ie.current_dept_name) AS ECMO_DEPT_NAME,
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
COALESCE(ie.is_del,
     surg.is_del,
     0) AS IS_DEL,
COALESCE(surg.created_at,
     ie.created_at) AS CREATED_AT,
--   TO_CHAR(COALESCE(surg.created_at,
     ie.created_at),
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
TO_CHAR(surg.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS clibasic_surg_enc_info_id,
op.regoptid AS surg_exec_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS encounter_id,
CASE 
WHEN op.inhospitalno ~ '^\d+(\.\d+)?$' 
THEN op.inhospitalno::numeric 
ELSE NULL 
END AS source_encounter_id,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
CASE 
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS source_hospital_soid,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surgery_no,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_code,
COALESCE(opt.operdefid,
     op.designedoptcode,
     op.regoptid) AS surg_oprt_no,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surgery_ext_name,
COALESCE(opt.editname,
     opt.name,
     op.designedoptname) AS surg_oprt_name,
CASE 
WHEN op.optlevel ~ '^\d+(\.\d+)?$' 
THEN op.optlevel::numeric 
ELSE NULL 
END AS surgery_level_code,
CASE op.optlevel
WHEN '1' 
THEN '一级手术'
WHEN '2' 
THEN '二级手术'
WHEN '3' 
THEN '三级手术'
WHEN '4' 
THEN '四级手术'
ELSE op.optlevel
END AS surgery_level_name,
op.cutlevel AS surg_type_code,
op.cutlevel AS surg_type_no,
CASE op.cutlevel
WHEN '1' 
THEN 'I类切口'
WHEN '2' 
THEN 'II类切口'
WHEN '3' 
THEN 'III类切口'
WHEN '4' 
THEN 'IV类切口'
ELSE op.cutlevel
END AS surg_type_name,
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
op.deptid AS current_dept_no,
op.deptname AS current_dept_name,
op.operatorid AS surgery_chief_id,
op.operatorid AS surgery_chief_no,
op.operatorname AS surgery_chief_name,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surgery_start_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
WHEN op.opertime IS NOT NULL 
THEN op.opertime
ELSE NULL
END AS surg_start_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surgery_end_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS surg_end_at,
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE NULL
END AS first_puncture_at,
CASE
WHEN NULLIF(ana.operendtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operendtime,
     '')::timestamp
ELSE NULL
END AS first_reperfusion_at,
CASE
WHEN NULLIF(op.createtime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(op.createtime,
     '')::timestamp
ELSE op.lake_modified_at
END AS created_at,
GREATEST(COALESCE(op.lake_modified_at,
     TIMESTAMP '1900-01-01'),
     COALESCE(ana.lake_modified_at,
     TIMESTAMP '1900-01-01')) AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
COALESCE(op.lake_del_flag,
     0) AS is_del,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS complication_flag,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS has_complication,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS surg_infect_flag,
0 AS death_flag,
NULL::numeric AS actual_inpat_days,
1 AS has_surgery,
CASE 
WHEN op.optlevel = '4' 
THEN 1 
ELSE 0 
END AS has_l4,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%取栓%',
     '%再通%',
     '%再灌注%',
     '%血管内治疗%']) 
THEN 1 
ELSE 0 
END AS has_recanalization,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%癫痫%手术%',
     '%病灶切除%',
     '%致痫灶%']) 
THEN 1 
ELSE 0 
END AS has_ep_surgery,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%DBS%',
     '%脑深部电刺激%']) 
THEN 1 
ELSE 0 
END AS has_dbs,
CASE 
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN 1 
ELSE 0 
END AS ren_biopsy_flag,
CASE
WHEN COALESCE(opt.editname,
     opt.name,
     op.designedoptname,
     '') ILIKE ANY (ARRAY['%肾%穿刺%',
     '%肾活检%']) 
THEN
CASE
WHEN NULLIF(ana.operstarttime,
     '') ~ '^\d{4}-\d{2}-\d{2}( \d{2}:\d{2}(:\d{2})?)?$' 
THEN NULLIF(ana.operstarttime,
     '')::timestamp
ELSE op.opertime
END
ELSE NULL
END AS ren_biopsy_at,
CASE 
WHEN COALESCE(NULLIF(op.infectdiagnose,
     ''),
     '') <> '' 
THEN 1 
ELSE 0 
END AS iga_biopsy_sev_compl_flag
FROM ods_wn_sm.th_busi_operation_info op
LEFT JOIN (
SELECT
regoptid,
MIN(NULLIF(operstarttime,
     '')) AS operstarttime,
MAX(NULLIF(operendtime,
     '')) AS operendtime,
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
(COALESCE(surg.surgery_no,
     '') IN ('39.6500',
     '39.6500X001') 
OR COALESCE(surg.surgery_name,
     '') LIKE '%ECMO%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%体外膜肺氧合%' 
OR COALESCE(surg.surgery_name,
     '') LIKE '%膜肺氧合%')
;
CREATE INDEX idx_tmp_ecmo_qctag_trt_rpt_01_base_key ON tmp.tmp_ecmo_qctag_trt_rpt_01_base(ECMO_RUN_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID);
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
MIN(
CASE 
WHEN dx.diagnosis_pri_sec_code = 98451 
THEN COALESCE(CAST(dx.diagnosis_no AS VARCHAR),
     CAST(dx.diagnosis_code AS VARCHAR)) 
END) AS PRIMARY_DIAG_NO,
MIN(
CASE 
WHEN dx.diagnosis_pri_sec_code = 98451 
THEN dx.diagnosis_desc 
END) AS PRIMARY_DIAG_NAME,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%出血%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLEED_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%溶血%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HEMO_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%血栓%' 
OR dx.diagnosis_desc LIKE '%栓塞%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS THROMB_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%下肢缺血%' 
OR dx.diagnosis_desc LIKE '%坏死%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIMB_ISC_NEC_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%脑卒中%' 
OR dx.diagnosis_desc LIKE '%神经%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS NEURO_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN dx.diagnosis_desc LIKE '%血流感染%' 
OR dx.diagnosis_desc LIKE '%血源性感染%' 
OR dx.diagnosis_desc LIKE '%败血症%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLD_STR_INF_FLAG
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.source_encounter_id = dx.encounter_id
AND m.source_hospital_soid = dx.hospital_soid
WHERE
COALESCE(dx.is_del,
     0) = 0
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
MIN(COALESCE(oi.continuous_admin_at,
     oi.prevent_at,
     oi.created_at)) AS ECMO_START_AT,
MAX(COALESCE(oi.discharged_at,
     oi.modified_at,
     oi.created_at)) AS ECMO_END_AT,
CASE 
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%VA-ECMO%' 
OR oi.order_item_content LIKE '%V-A%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VA_ECMO_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%VV-ECMO%' 
OR oi.order_item_content LIKE '%V-V%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VV_ECMO_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%ECPR%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ECPR_MODE_FLAG,
CASE
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%VA-ECMO%' 
OR oi.order_item_content LIKE '%V-A%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '2'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%VV-ECMO%' 
OR oi.order_item_content LIKE '%V-V%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '1'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%ECPR%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '9'
ELSE '9'
END AS ECMO_MODE_NO,
CASE
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%VA-ECMO%' 
OR oi.order_item_content LIKE '%V-A%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'VA-ECMO'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%VV-ECMO%' 
OR oi.order_item_content LIKE '%V-V%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'VV-ECMO'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%ECPR%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'ECPR'
ELSE 'OTHER'
END AS ECMO_MODE_NAME,
CASE
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%心源性休克%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'CARD_SHOCK'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%ARDS%' 
OR oi.order_item_content LIKE '%呼吸窘迫%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'ARDS'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%气道梗阻%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'AIRWAY_OBS'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%ECPR%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'ECPR'
ELSE 'OTHER'
END AS ECMO_IND_NO,
CASE
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%心源性休克%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '心源性休克'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%ARDS%' 
OR oi.order_item_content LIKE '%呼吸窘迫%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'ARDS'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%气道梗阻%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '气道梗阻'
WHEN MAX(
CASE 
WHEN oi.order_item_content LIKE '%ECPR%' 
THEN 1 
ELSE 0 
END) = 1 
THEN 'ECPR'
ELSE 'OTHER'
END AS ECMO_IND_NAME
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.source_encounter_id = oi.encounter_id
AND m.source_hospital_soid = oi.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND (oi.order_item_content LIKE '%ECMO%' 
OR oi.order_item_content LIKE '%体外膜肺氧合%' 
OR oi.order_item_content LIKE '%膜肺氧合%')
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
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%VA-ECMO%' 
OR ec.inp_emr_content_plain_text LIKE '%V-A%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VA_ECMO_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%VV-ECMO%' 
OR ec.inp_emr_content_plain_text LIKE '%V-V%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VV_ECMO_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%ECPR%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ECPR_MODE_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%出血%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLEED_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%溶血%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS HEMO_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%血栓%' 
OR ec.inp_emr_content_plain_text LIKE '%栓塞%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS THROMB_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%下肢缺血%' 
OR ec.inp_emr_content_plain_text LIKE '%坏死%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIMB_ISC_NEC_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%脑卒中%' 
OR ec.inp_emr_content_plain_text LIKE '%神经系统并发症%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS NEURO_COMP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%血源性感染%' 
OR ec.inp_emr_content_plain_text LIKE '%血流感染%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BLD_STR_INF_FLAG,
MIN(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%死亡%' 
THEN ec.created_at 
END) AS DEATH_AT
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_emr_content ec
ON m.source_encounter_id = ec.encounter_id
AND m.source_hospital_soid = ec.hospital_soid
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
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
MIN(
CASE 
WHEN ae.sjzt LIKE '%停泵%' 
OR ae.sjcbqk LIKE '%停泵%' 
OR ae.kssbyy LIKE '%停泵%' 
THEN ae.lake_modified_at 
END) AS PUMP_STOP_AT,
MIN(
CASE 
WHEN ae.sjzt LIKE '%置管%' 
OR ae.sjcbqk LIKE '%置管%' 
OR ae.kssbyy LIKE '%置管%' 
THEN ae.lake_modified_at 
END) AS CANN_ACC_AT,
MIN(
CASE 
WHEN ae.sjzt LIKE '%并发%' 
OR ae.sjcbqk LIKE '%并发%' 
OR ae.kssbyy LIKE '%并发%' 
THEN ae.lake_modified_at 
END) AS COMPL_AT,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%循环管路%' 
OR ae.sjcbqk LIKE '%循环管路%' 
OR ae.kssbyy LIKE '%循环管路%' 
OR ae.sjzt LIKE '%管路进气%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CIR_AIR_ENT_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%停泵故障%' 
OR ae.sjcbqk LIKE '%停泵故障%' 
OR ae.kssbyy LIKE '%停泵故障%' 
OR ae.sjzt LIKE '%停泵%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUMP_STOP_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%置管意外%' 
OR ae.sjcbqk LIKE '%置管意外%' 
OR ae.kssbyy LIKE '%置管意外%' 
OR ae.sjzt LIKE '%置管%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CANN_ACC_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%氧合器故障%' 
OR ae.sjcbqk LIKE '%氧合器故障%' 
OR ae.kssbyy LIKE '%氧合器故障%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS OXYG_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%泵头故障%' 
OR ae.sjcbqk LIKE '%泵头故障%' 
OR ae.kssbyy LIKE '%泵头故障%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS PUMP_HD_FAIL_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN ae.sjzt LIKE '%管路脱落%' 
OR ae.sjcbqk LIKE '%管路脱落%' 
OR ae.kssbyy LIKE '%管路脱落%' 
OR ae.sjzt LIKE '%脱管%' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS CIR_DISLOD_FLAG
FROM tmp.tmp_ecmo_qctag_trt_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_blsj.aers_event ae
ON ie.imrn = ae.zyh
WHERE
COALESCE(ae.lake_del_flag,
     0) = 0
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
ECMO_DUR_HR numeric(9,
    2),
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
COALESCE(dx.PRIMARY_DIAG_NO,
     'UNKNOWN') AS PRIMARY_DIAG_NO,
COALESCE(dx.PRIMARY_DIAG_NAME,
     '未匹配主诊断') AS PRIMARY_DIAG_NAME,
b.ADMIT_AT,
b.DISCHARGE_AT,
'98175' AS ECMO_TRT_FLAG,
COALESCE(ord.ECMO_START_AT,
     b.RECORD_AT) AS ECMO_START_AT,
COALESCE(ord.ECMO_END_AT,
     b.DISCHARGE_AT,
     b.RECORD_AT) AS ECMO_END_AT,
ROUND(CAST(EXTRACT(EPOCH 
FROM COALESCE(ord.ECMO_END_AT,
     b.DISCHARGE_AT,
     b.RECORD_AT) - COALESCE(ord.ECMO_START_AT,
     b.RECORD_AT)) / 3600.0 AS NUMERIC),
     2) AS ECMO_DUR_HR,
COALESCE(ord.ECMO_END_AT,
     b.DISCHARGE_AT) AS ECMO_WEAN_AT,
COALESCE(ord.ECMO_MODE_NO,
     '9') AS ECMO_MODE_NO,
COALESCE(ord.ECMO_MODE_NAME,
     'OTHER') AS ECMO_MODE_NAME,
CASE 
WHEN ord.VA_ECMO_FLAG = '98175' 
OR emr.VA_ECMO_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS VA_ECMO_FLAG,
CASE 
WHEN ord.VV_ECMO_FLAG = '98175' 
OR emr.VV_ECMO_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS VV_ECMO_FLAG,
CASE 
WHEN ord.ECPR_MODE_FLAG = '98175' 
OR emr.ECPR_MODE_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS ECPR_MODE_FLAG,
COALESCE(ord.ECMO_IND_NO,
     'OTHER') AS ECMO_IND_NO,
COALESCE(ord.ECMO_IND_NAME,
     'OTHER') AS ECMO_IND_NAME,
CASE 
WHEN COALESCE(ord.ECMO_END_AT,
     b.DISCHARGE_AT) IS NOT NULL 
AND COALESCE(b.DISCHARGE_AT,
     COALESCE(ord.ECMO_END_AT,
     b.RECORD_AT) + INTERVAL '48 hours') >= COALESCE(ord.ECMO_END_AT,
     b.DISCHARGE_AT) 
THEN '98175' 
ELSE '98176' 
END AS WEAN_SURV_48H_FLAG,
COALESCE(ae.PUMP_STOP_AT,
     b.RECORD_AT) AS PUMP_STOP_AT,
COALESCE(ae.CANN_ACC_AT,
     b.RECORD_AT) AS CANN_ACC_AT,
COALESCE(ae.COMPL_AT,
     b.RECORD_AT) AS COMPL_AT,
CASE 
WHEN COALESCE(ord.ECMO_END_AT,
     b.DISCHARGE_AT) IS NOT NULL 
AND COALESCE(b.DISCHARGE_AT,
     COALESCE(ord.ECMO_END_AT,
     b.RECORD_AT) + INTERVAL '48 hours') >= COALESCE(ord.ECMO_END_AT,
     b.DISCHARGE_AT) 
THEN '98175' 
ELSE '98176' 
END AS ECMO_WEAN_SUCC_FLAG,
COALESCE(ae.CIR_AIR_ENT_FLAG,
     '98176') AS CIR_AIR_ENT_FLAG,
COALESCE(ae.PUMP_STOP_FAIL_FLAG,
     '98176') AS PUMP_STOP_FAIL_FLAG,
COALESCE(ae.CANN_ACC_FLAG,
     '98176') AS CANN_ACC_FLAG,
CASE 
WHEN dx.BLEED_COMP_FLAG = '98175' 
OR emr.BLEED_COMP_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS BLEED_COMP_FLAG,
CASE 
WHEN dx.HEMO_COMP_FLAG = '98175' 
OR emr.HEMO_COMP_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS HEMO_COMP_FLAG,
CASE 
WHEN dx.THROMB_COMP_FLAG = '98175' 
OR emr.THROMB_COMP_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS THROMB_COMP_FLAG,
CASE 
WHEN dx.LIMB_ISC_NEC_FLAG = '98175' 
OR emr.LIMB_ISC_NEC_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS LIMB_ISC_NEC_FLAG,
CASE 
WHEN dx.NEURO_COMP_FLAG = '98175' 
OR emr.NEURO_COMP_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS NEURO_COMP_FLAG,
CASE 
WHEN dx.BLD_STR_INF_FLAG = '98175' 
OR emr.BLD_STR_INF_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS BLD_STR_INF_FLAG,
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
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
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
DELETE 
FROM public.ECMO_QCTAG_TRT_RPT t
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
f.ECMO_RUN_ID,
     -- ECMO治疗记录标识,
f.ENCOUNTER_ID,
     -- 就诊标识,
f.ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码,
f.ENCOUNTER_TYPE_NO,
     -- 就诊类型编码,
f.ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称,
f.PERSON_ID,
     -- 个人信息标识,
f.FULL_NAME,
     -- 姓名,
f.BIRTH_DATE,
     -- 出生日期,
f.GENDER_CODE,
     -- 性别代码,
f.GENDER_NO,
     -- 性别编码,
f.GENDER_NAME,
     -- 性别名称,
f.RECORD_AT,
     -- 记录时间,
f.ECMO_DEPT_ID,
     -- ECMO实施科室标识,
f.ECMO_DEPT_NO,
     -- ECMO实施科室编码,
f.ECMO_DEPT_NAME,
     -- ECMO实施科室名称,
f.ATTENDING_DOCTOR_ID,
     -- 主治医生标识,
f.ATTENDING_DOCTOR_NO,
     -- 主治医生工号,
f.ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名,
f.PRIMARY_DIAG_NO,
     -- 主诊断编码,
f.PRIMARY_DIAG_NAME,
     -- 主诊断名称,
f.ADMIT_AT,
     -- 入院时间,
f.DISCHARGE_AT,
     -- 出院时间,
f.ECMO_TRT_FLAG,
     -- ECMO治疗标志,
f.ECMO_START_AT,
     -- ECMO治疗开始时间,
f.ECMO_END_AT,
     -- ECMO治疗结束时间,
f.ECMO_DUR_HR,
     -- ECMO治疗时长小时,
f.ECMO_WEAN_AT,
     -- ECMO撤除时间,
f.ECMO_MODE_NO,
     -- ECMO模式编码,
f.ECMO_MODE_NAME,
     -- ECMO模式名称,
f.VA_ECMO_FLAG,
     -- VA ECMO模式标志,
f.VV_ECMO_FLAG,
     -- VV ECMO模式标志,
f.ECPR_MODE_FLAG,
     -- ECPR模式标志,
f.ECMO_IND_NO,
     -- ECMO适应证编码,
f.ECMO_IND_NAME,
     -- ECMO适应证名称,
f.WEAN_SURV_48H_FLAG,
     -- 撤除后48小时存活标志,
f.PUMP_STOP_AT,
     -- 停泵故障发生时间,
f.CANN_ACC_AT,
     -- 置管意外发生时间,
f.COMPL_AT,
     -- 主要并发症发生时间,
f.ECMO_WEAN_SUCC_FLAG,
     -- ECMO有效撤除标志,
f.CIR_AIR_ENT_FLAG,
     -- 循环管路进气标志,
f.PUMP_STOP_FAIL_FLAG,
     -- 停泵故障标志,
f.CANN_ACC_FLAG,
     -- 置管意外标志,
f.BLEED_COMP_FLAG,
     -- 出血并发症标志,
f.HEMO_COMP_FLAG,
     -- 溶血并发症标志,
f.THROMB_COMP_FLAG,
     -- 血栓栓塞并发症标志,
f.LIMB_ISC_NEC_FLAG,
     -- 下肢缺血坏死标志,
f.NEURO_COMP_FLAG,
     -- 神经系统并发症标志,
f.BLD_STR_INF_FLAG,
     -- 血源性感染标志,
f.CURRENT_STATUS,
     -- 当前记录状态,
f.HOSPITAL_AREA_ID,
     -- 院区标识,
f.HOSPITAL_AREA_NO,
     -- 院区编码,
f.HOSP_SCOPE_SOID,
     -- 医疗机构SOID,
f.HOSPITAL_SOID,
     -- 医院SOID,
f.SYS_SOID,
     -- 系统SOID,
f.IS_DEL,
     -- 逻辑删除,
f.CREATED_AT,
     -- 创建日期时间,
f.MODIFIED_AT,
     -- 最后修改日期时间,
f.SYS_DATA_SOURCE,
     -- 系统数据来源,
f.IS_SYNC,
     -- 是否同步,
f.LOCAL_CREATED_AT,
     -- 本地创建时间,
f.LOCAL_MODIFIED_AT,
     -- 本地修改时间,
f.SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间,
f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ecmo_qctag_trt_rpt_99_final f
;
```

