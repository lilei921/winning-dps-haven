# 作业: 肾脏移植_60 - SQL脚本

共 3 个子作业

## 子作业 1 (job503625217282140162 - RTX_QCTAG_FOLLOWUP_60)

目标表：PUBLIC.RTX_QCTAG_FOLLOWUP


```sql
-- ============================================================
-- RTX_QCTAG_FOLLOWUP 抽取脚本
-- 专业: 肾脏移植技术
-- 目标表: public.RTX_QCTAG_FOLLOWUP (肾脏移植技术_术后随访报告)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 
UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- FIELD_GAPS: graft survival text proxy；FU_QUAL_SCORE/UPLOAD_* no CSRKT ODS
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_followup_main;
CREATE TABLE tmp.tmp_rtx_qctag_followup_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rtx_qctag_followup_main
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0 
AND COALESCE(vr.lake_del_flag,
     vr.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0 
AND COALESCE(sp.lake_del_flag,
     sp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND isp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND et.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND er.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_rtx_qctag_followup_main_key
ON tmp.tmp_rtx_qctag_followup_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_followup_01_surg;
CREATE TABLE tmp.tmp_rtx_qctag_followup_01_surg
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
RTX_SURGERY_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rtx_qctag_followup_01_surg
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
SURG_EXEC_ID,
     SURG_START_AT,
     SURG_END_AT,
SURG_OPRT_CODE,
     SURG_OPRT_NO,
     SURG_OPRT_NAME,
SURGERY_FLAG,
     RTX_SURGERY_FLAG
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(isp.cli_order_item_id,
     surg.clibasic_surg_enc_info_id,
     oi.cli_order_item_id) AS VARCHAR) AS SURG_EXEC_ID,
COALESCE(isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_START_AT,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
CAST(COALESCE(isp.surgery_level_code,
     surg.surgery_level_code) AS VARCHAR) AS SURG_OPRT_CODE,
COALESCE(oi.cs_no,
     surg.surgery_no) AS SURG_OPRT_NO,
COALESCE(oi.order_item_content,
     surg.surgery_name) AS SURG_OPRT_NAME,
CASE 
WHEN isp.cli_order_item_id IS NOT NULL 
OR surg.clibasic_surg_enc_info_id IS NOT NULL 
OR oi.cli_order_item_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM tmp.tmp_rtx_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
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
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_followup_01_fu;
CREATE TABLE tmp.tmp_rtx_qctag_followup_01_fu
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
FOLLOWUP_AT timestamp,
     FOLLOWUP_ID varchar(128),
GRAFT_FUNC_STATUS_NO varchar(64),
     GRAFT_FUNC_STATUS_NAME varchar(128),
SURVIVAL_1Y_FLAG varchar(8),
     SURVIVAL_3Y_FLAG varchar(8),
     SURVIVAL_5Y_FLAG varchar(8),
FU_WINDOW_1Y_FLAG varchar(8),
     FU_WINDOW_3Y_FLAG varchar(8),
     FU_WINDOW_5Y_FLAG varchar(8),
EFFECT_FOLLOW_FLAG varchar(8),
     LOST_FOLLOW_FLAG varchar(8),
     DEATH_AT timestamp
);
INSERT INTO tmp.tmp_rtx_qctag_followup_01_fu
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
FOLLOWUP_AT,
     FOLLOWUP_ID,
GRAFT_FUNC_STATUS_NO,
     GRAFT_FUNC_STATUS_NAME,
SURVIVAL_1Y_FLAG,
     SURVIVAL_3Y_FLAG,
     SURVIVAL_5Y_FLAG,
FU_WINDOW_1Y_FLAG,
     FU_WINDOW_3Y_FLAG,
     FU_WINDOW_5Y_FLAG,
EFFECT_FOLLOW_FLAG,
     LOST_FOLLOW_FLAG,
     DEATH_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
MAX(COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP)) AS FOLLOWUP_AT,
MAX(COALESCE(vr.record_code,
     pp.plan_patient_code)) AS FOLLOWUP_ID,
MAX(
CASE 
WHEN LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN 'NORMAL' 
WHEN LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(失功|功能丧失|graft.*fail)' 
THEN 'FAIL' 
END) AS GRAFT_FUNC_STATUS_NO,
MAX(
CASE 
WHEN LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN '移植肾功能正常' 
WHEN LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(失功|功能丧失|graft.*fail)' 
THEN '移植肾失功' 
END) AS GRAFT_FUNC_STATUS_NAME,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '335 days' 
AND s.SURG_END_AT + INTERVAL '395 days' 
AND LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_1Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1065 days' 
AND s.SURG_END_AT + INTERVAL '1185 days' 
AND LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_3Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1785 days' 
AND s.SURG_END_AT + INTERVAL '1905 days' 
AND LOWER(COALESCE(vr.remark,
     '') || ' ' || COALESCE(vr.value1,
     '') || ' ' || COALESCE(vr.value2,
     '') || ' ' || COALESCE(vr.value3,
     '') || ' ' || COALESCE(pp.plan_name,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' ' || COALESCE(sp.plan_name,
     '') || ' ' || COALESCE(sp.remark,
     '')) ~ '(功能正常|移植肾存活|graft.*surviv|肌酐.*正常)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SURVIVAL_5Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_1Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_3Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1825 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WINDOW_5Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) IS NOT NULL 
AND COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS EFFECT_FOLLOW_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(pp.visit_status,
     0) = 2 
OR COALESCE(pp.close_reason,
     '') <> '' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LOST_FOLLOW_FLAG,
MAX(
CASE 
WHEN ie.discharge_outcome_code IN (136571,
     64594) 
THEN ie.discharged_from_hospital_at 
END) AS DEATH_AT
FROM tmp.tmp_rtx_qctag_followup_main m
INNER JOIN tmp.tmp_rtx_qctag_followup_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0
AND (vr.id IS NULL 
OR COALESCE(vr.lake_del_flag,
     vr.is_delete,
     0) = 0)
AND (sp.id IS NULL 
OR COALESCE(sp.lake_del_flag,
     sp.is_delete,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_followup_99_final;
CREATE TABLE tmp.tmp_rtx_qctag_followup_99_final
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
FOLLOWUP_AT TIMESTAMP,
FOLLOWUP_ID varchar(128),
RTX_SURGERY_FLAG varchar(8),
GRAFT_FUNC_STATUS_NO varchar(64),
GRAFT_FUNC_STATUS_NAME varchar(128),
SURVIVAL_1Y_FLAG varchar(8),
SURVIVAL_3Y_FLAG varchar(8),
SURVIVAL_5Y_FLAG varchar(8),
FU_WINDOW_1Y_FLAG varchar(8),
FU_WINDOW_3Y_FLAG varchar(8),
FU_WINDOW_5Y_FLAG varchar(8),
EFFECT_FOLLOW_FLAG varchar(8),
LOST_FOLLOW_FLAG varchar(8),
UPLOAD_FLAG varchar(8),
UPLOAD_RECV_ORG varchar(128),
UPLOAD_AT TIMESTAMP,
UPLOAD_RPT_ID varchar(64),
FU_QUAL_SCORE numeric(9,
    2),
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
INSERT INTO tmp.tmp_rtx_qctag_followup_99_final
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
FOLLOWUP_AT,
FOLLOWUP_ID,
RTX_SURGERY_FLAG,
GRAFT_FUNC_STATUS_NO,
GRAFT_FUNC_STATUS_NAME,
SURVIVAL_1Y_FLAG,
SURVIVAL_3Y_FLAG,
SURVIVAL_5Y_FLAG,
FU_WINDOW_1Y_FLAG,
FU_WINDOW_3Y_FLAG,
FU_WINDOW_5Y_FLAG,
EFFECT_FOLLOW_FLAG,
LOST_FOLLOW_FLAG,
UPLOAD_FLAG,
UPLOAD_RECV_ORG,
UPLOAD_AT,
UPLOAD_RPT_ID,
FU_QUAL_SCORE,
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
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
     -- 患者ID
ie.full_name AS FULL_NAME,
     -- 患者姓名
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
     -- 出生日期
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
     -- 性别代码
gender_vs.value_no AS GENDER_NO,
     -- 性别编号
gender_vs.value_desc AS GENDER_NAME,
     -- 性别名称
s.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
fu.FOLLOWUP_AT AS FOLLOWUP_AT,
     -- 随访时间
fu.FOLLOWUP_ID AS FOLLOWUP_ID,
     -- 随访ID
s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
fu.GRAFT_FUNC_STATUS_NO AS GRAFT_FUNC_STATUS_NO,
     -- 移植肾功能状态编号
fu.GRAFT_FUNC_STATUS_NAME AS GRAFT_FUNC_STATUS_NAME,
     -- 移植肾功能状态名称
fu.SURVIVAL_1Y_FLAG AS SURVIVAL_1Y_FLAG,
     -- 术后1年移植肾存活标志
fu.SURVIVAL_3Y_FLAG AS SURVIVAL_3Y_FLAG,
     -- 术后3年移植肾存活标志
fu.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
     -- 术后5年移植肾存活标志
fu.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
     -- 术后满1年随访期标志
fu.FU_WINDOW_3Y_FLAG AS FU_WINDOW_3Y_FLAG,
     -- 术后满3年随访期标志
fu.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
     -- 术后满5年随访期标志
fu.EFFECT_FOLLOW_FLAG AS EFFECT_FOLLOW_FLAG,
     -- 有效随访标志
fu.LOST_FOLLOW_FLAG AS LOST_FOLLOW_FLAG,
     -- 失访标志
'98176' AS UPLOAD_FLAG,
     -- 上报标志
CAST('CSRKT' AS VARCHAR) AS UPLOAD_RECV_ORG,
     -- 上报接收机构
COALESCE(fu.FOLLOWUP_AT,
     ie.discharged_from_hospital_at) AS UPLOAD_AT,
     -- 上报时间
fu.FOLLOWUP_ID AS UPLOAD_RPT_ID,
     -- 上报报告ID
CAST(0 AS NUMERIC) AS FU_QUAL_SCORE,
     -- 随访质量得分
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
     -- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
m.SYS_SOID AS SYS_SOID,
     -- 系统SOID
CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
COALESCE(ie.created_at,
     ie.lake_modified_at) AS CREATED_AT,
     -- 创建时间
COALESCE(fu.FOLLOWUP_AT,
     ie.modified_at,
     ie.lake_modified_at,
     clock_timestamp()) AS MODIFIED_AT,
     -- 修改时间
'ODS' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rtx_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rtx_qctag_followup_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN tmp.tmp_rtx_qctag_followup_01_fu fu
ON m.ENCOUNTER_ID = fu.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = fu.HOSP_SCOPE_SOID 
AND m.SYS_SOID = fu.SYS_SOID
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
;
DELETE 
FROM public.RTX_QCTAG_FOLLOWUP t
USING tmp.tmp_rtx_qctag_followup_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.RTX_QCTAG_FOLLOWUP
(
ENCOUNTER_ID,
     -- 就诊ID
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 患者ID
FULL_NAME,
     -- 患者姓名
BIRTH_DATE,
     -- 出生日期
GENDER_CODE,
     -- 性别代码
GENDER_NO,
     -- 性别编号
GENDER_NAME,
     -- 性别名称
SURG_END_AT,
     -- 手术结束时间
FOLLOWUP_AT,
     -- 随访时间
FOLLOWUP_ID,
     -- 随访ID
RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
GRAFT_FUNC_STATUS_NO,
     -- 移植肾功能状态编号
GRAFT_FUNC_STATUS_NAME,
     -- 移植肾功能状态名称
SURVIVAL_1Y_FLAG,
     -- 术后1年移植肾存活标志
SURVIVAL_3Y_FLAG,
     -- 术后3年移植肾存活标志
SURVIVAL_5Y_FLAG,
     -- 术后5年移植肾存活标志
FU_WINDOW_1Y_FLAG,
     -- 术后满1年随访期标志
FU_WINDOW_3Y_FLAG,
     -- 术后满3年随访期标志
FU_WINDOW_5Y_FLAG,
     -- 术后满5年随访期标志
EFFECT_FOLLOW_FLAG,
     -- 有效随访标志
LOST_FOLLOW_FLAG,
     -- 失访标志
UPLOAD_FLAG,
     -- 上报标志
UPLOAD_RECV_ORG,
     -- 上报接收机构
UPLOAD_AT,
     -- 上报时间
UPLOAD_RPT_ID,
     -- 上报报告ID
FU_QUAL_SCORE,
     -- 随访质量得分
CURRENT_STATUS,
     -- 当前状态
HOSPITAL_AREA_ID,
     -- 院区ID
HOSPITAL_AREA_NO,
     -- 院区编号
HOSP_SCOPE_SOID,
     -- 医院范围SOID
HOSPITAL_SOID,
     -- 医院SOID
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 删除标志
CREATED_AT,
     -- 创建时间
MODIFIED_AT,
     -- 修改时间
SYS_DATA_SOURCE,
     -- 系统数据来源
IS_SYNC,
     -- 同步标志
LOCAL_CREATED_AT,
     -- 本地创建时间
LOCAL_MODIFIED_AT,
     -- 本地修改时间
SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
f.FOLLOWUP_AT AS FOLLOWUP_AT,
     -- 随访时间
f.FOLLOWUP_ID AS FOLLOWUP_ID,
     -- 随访ID
f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
f.GRAFT_FUNC_STATUS_NO AS GRAFT_FUNC_STATUS_NO,
     -- 移植肾功能状态编号
f.GRAFT_FUNC_STATUS_NAME AS GRAFT_FUNC_STATUS_NAME,
     -- 移植肾功能状态名称
f.SURVIVAL_1Y_FLAG AS SURVIVAL_1Y_FLAG,
     -- 术后1年移植肾存活标志
f.SURVIVAL_3Y_FLAG AS SURVIVAL_3Y_FLAG,
     -- 术后3年移植肾存活标志
f.SURVIVAL_5Y_FLAG AS SURVIVAL_5Y_FLAG,
     -- 术后5年移植肾存活标志
f.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
     -- 术后满1年随访期标志
f.FU_WINDOW_3Y_FLAG AS FU_WINDOW_3Y_FLAG,
     -- 术后满3年随访期标志
f.FU_WINDOW_5Y_FLAG AS FU_WINDOW_5Y_FLAG,
     -- 术后满5年随访期标志
f.EFFECT_FOLLOW_FLAG AS EFFECT_FOLLOW_FLAG,
     -- 有效随访标志
f.LOST_FOLLOW_FLAG AS LOST_FOLLOW_FLAG,
     -- 失访标志
f.UPLOAD_FLAG AS UPLOAD_FLAG,
     -- 上报标志
f.UPLOAD_RECV_ORG AS UPLOAD_RECV_ORG,
     -- 上报接收机构
f.UPLOAD_AT AS UPLOAD_AT,
     -- 上报时间
f.UPLOAD_RPT_ID AS UPLOAD_RPT_ID,
     -- 上报报告ID
f.FU_QUAL_SCORE AS FU_QUAL_SCORE,
     -- 随访质量得分
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rtx_qctag_followup_99_final f
;
```

## 子作业 2 (job503625322508838914 - RTX_QCTAG_FU_PLAN_60)

目标表：PUBLIC.RTX_QCTAG_FU_PLAN


```sql
-- ============================================================
-- RTX_QCTAG_FU_PLAN 抽取脚本
-- 专业: 肾脏移植技术
-- 目标表: public.RTX_QCTAG_FU_PLAN (肾脏移植技术_术后随访计划)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 
UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- FIELD_GAPS: FU_ENC_* uses followup record_code proxy,
     not separate encounter
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_fu_plan_main;
CREATE TABLE tmp.tmp_rtx_qctag_fu_plan_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rtx_qctag_fu_plan_main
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0 
AND COALESCE(vr.lake_del_flag,
     vr.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0 
AND COALESCE(sp.lake_del_flag,
     sp.is_delete,
     0) = 0 
AND org.id IS NOT NULL 
AND sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND isp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND et.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND er.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_rtx_qctag_fu_plan_main_key
ON tmp.tmp_rtx_qctag_fu_plan_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_fu_plan_01_surg;
CREATE TABLE tmp.tmp_rtx_qctag_fu_plan_01_surg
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
RTX_SURGERY_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rtx_qctag_fu_plan_01_surg
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
SURG_EXEC_ID,
     SURG_START_AT,
     SURG_END_AT,
SURG_OPRT_CODE,
     SURG_OPRT_NO,
     SURG_OPRT_NAME,
SURGERY_FLAG,
     RTX_SURGERY_FLAG
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(isp.cli_order_item_id,
     surg.clibasic_surg_enc_info_id,
     oi.cli_order_item_id) AS VARCHAR) AS SURG_EXEC_ID,
COALESCE(isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_START_AT,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
CAST(COALESCE(isp.surgery_level_code,
     surg.surgery_level_code) AS VARCHAR) AS SURG_OPRT_CODE,
COALESCE(oi.cs_no,
     surg.surgery_no) AS SURG_OPRT_NO,
COALESCE(oi.order_item_content,
     surg.surgery_name) AS SURG_OPRT_NAME,
CASE 
WHEN isp.cli_order_item_id IS NOT NULL 
OR surg.clibasic_surg_enc_info_id IS NOT NULL 
OR oi.cli_order_item_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM tmp.tmp_rtx_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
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
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.clibasic_surg_enc_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_fu_plan_01_plan;
CREATE TABLE tmp.tmp_rtx_qctag_fu_plan_01_plan
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
FU_PLAN_AT timestamp,
     FU_PLAN_ID varchar(128),
FU_PLAN_STATUS_NO varchar(64),
     FU_PLAN_STATUS_NAME varchar(128),
DEATH_FLAG varchar(8),
     DEATH_AT timestamp,
FU_WIN_1Y_FLAG varchar(8),
     FU_ENC_1Y_ID varchar(64),
     FOLLOWUP_1Y_AT timestamp,
FU_WIN_3Y_FLAG varchar(8),
     FU_ENC_3Y_ID varchar(64),
     FOLLOWUP_3Y_AT timestamp,
FU_WIN_5Y_FLAG varchar(8),
     FU_ENC_5Y_ID varchar(64),
     FOLLOWUP_5Y_AT timestamp
);
INSERT INTO tmp.tmp_rtx_qctag_fu_plan_01_plan
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
FU_PLAN_AT,
     FU_PLAN_ID,
FU_PLAN_STATUS_NO,
     FU_PLAN_STATUS_NAME,
DEATH_FLAG,
     DEATH_AT,
FU_WIN_1Y_FLAG,
     FU_ENC_1Y_ID,
     FOLLOWUP_1Y_AT,
FU_WIN_3Y_FLAG,
     FU_ENC_3Y_ID,
     FOLLOWUP_3Y_AT,
FU_WIN_5Y_FLAG,
     FU_ENC_5Y_ID,
     FOLLOWUP_5Y_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
MIN(COALESCE(pp.visit_date::TIMESTAMP,
     pp.create_time)) AS FU_PLAN_AT,
MAX(pp.plan_patient_code) AS FU_PLAN_ID,
MAX(CAST(COALESCE(pp.exec_status,
     pp.visit_status) AS VARCHAR)) AS FU_PLAN_STATUS_NO,
MAX(COALESCE(pp.plan_name,
     sp.plan_name)) AS FU_PLAN_STATUS_NAME,
CASE 
WHEN MAX(
CASE 
WHEN ie.discharge_outcome_code IN (136571,
     64594) 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DEATH_FLAG,
MAX(
CASE 
WHEN ie.discharge_outcome_code IN (136571,
     64594) 
THEN ie.discharged_from_hospital_at 
END) AS DEATH_AT,
CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_1Y_FLAG,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '335 days' 
AND s.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) AS FU_ENC_1Y_ID,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '335 days' 
AND s.SURG_END_AT + INTERVAL '395 days' 
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) 
END) AS FOLLOWUP_1Y_AT,
CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1095 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_3Y_FLAG,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1065 days' 
AND s.SURG_END_AT + INTERVAL '1185 days' 
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) AS FU_ENC_3Y_ID,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1065 days' 
AND s.SURG_END_AT + INTERVAL '1185 days' 
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) 
END) AS FOLLOWUP_3Y_AT,
CASE 
WHEN MAX(
CASE 
WHEN clock_timestamp() >= s.SURG_END_AT + INTERVAL '1825 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FU_WIN_5Y_FLAG,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1785 days' 
AND s.SURG_END_AT + INTERVAL '1905 days' 
THEN COALESCE(vr.record_code,
     pp.plan_patient_code) 
END) AS FU_ENC_5Y_ID,
MAX(
CASE 
WHEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) BETWEEN s.SURG_END_AT + INTERVAL '1785 days' 
AND s.SURG_END_AT + INTERVAL '1905 days' 
THEN COALESCE(vr.visit_date::TIMESTAMP,
     pp.actual_visit_date,
     pp.visit_date::TIMESTAMP) 
END) AS FOLLOWUP_5Y_AT
FROM tmp.tmp_rtx_qctag_fu_plan_main m
INNER JOIN tmp.tmp_rtx_qctag_fu_plan_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND COALESCE(pp.lake_del_flag,
     pp.is_delete,
     0) = 0
AND (vr.id IS NULL 
OR COALESCE(vr.lake_del_flag,
     vr.is_delete,
     0) = 0)
AND (sp.id IS NULL 
OR COALESCE(sp.lake_del_flag,
     sp.is_delete,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_fu_plan_99_final;
CREATE TABLE tmp.tmp_rtx_qctag_fu_plan_99_final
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
RTX_SURGERY_FLAG varchar(8),
DEATH_FLAG varchar(8),
DEATH_AT TIMESTAMP,
FU_WIN_1Y_FLAG varchar(8),
FU_ENC_1Y_ID varchar(64),
FOLLOWUP_1Y_AT TIMESTAMP,
FU_WIN_3Y_FLAG varchar(8),
FU_ENC_3Y_ID varchar(64),
FOLLOWUP_3Y_AT TIMESTAMP,
FU_WIN_5Y_FLAG varchar(8),
FU_ENC_5Y_ID varchar(64),
FOLLOWUP_5Y_AT TIMESTAMP,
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
INSERT INTO tmp.tmp_rtx_qctag_fu_plan_99_final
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
RTX_SURGERY_FLAG,
DEATH_FLAG,
DEATH_AT,
FU_WIN_1Y_FLAG,
FU_ENC_1Y_ID,
FOLLOWUP_1Y_AT,
FU_WIN_3Y_FLAG,
FU_ENC_3Y_ID,
FOLLOWUP_3Y_AT,
FU_WIN_5Y_FLAG,
FU_ENC_5Y_ID,
FOLLOWUP_5Y_AT,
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
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
     -- 患者ID
ie.full_name AS FULL_NAME,
     -- 患者姓名
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
     -- 出生日期
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
     -- 性别代码
gender_vs.value_no AS GENDER_NO,
     -- 性别编号
gender_vs.value_desc AS GENDER_NAME,
     -- 性别名称
s.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
pl.FU_PLAN_AT AS FU_PLAN_AT,
     -- 随访计划时间
pl.FU_PLAN_ID AS FU_PLAN_ID,
     -- 随访计划ID
pl.FU_PLAN_STATUS_NO AS FU_PLAN_STATUS_NO,
     -- 随访计划状态编号
pl.FU_PLAN_STATUS_NAME AS FU_PLAN_STATUS_NAME,
     -- 随访计划状态名称
s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
pl.DEATH_FLAG AS DEATH_FLAG,
     -- 死亡标志
pl.DEATH_AT AS DEATH_AT,
     -- 死亡时间
pl.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
     -- 术后1年随访窗口标志
pl.FU_ENC_1Y_ID AS FU_ENC_1Y_ID,
     -- 术后1年随访就诊ID
pl.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT,
     -- 术后1年随访时间
pl.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
     -- 术后3年随访窗口标志
pl.FU_ENC_3Y_ID AS FU_ENC_3Y_ID,
     -- 术后3年随访就诊ID
pl.FOLLOWUP_3Y_AT AS FOLLOWUP_3Y_AT,
     -- 术后3年随访时间
pl.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
     -- 术后5年随访窗口标志
pl.FU_ENC_5Y_ID AS FU_ENC_5Y_ID,
     -- 术后5年随访就诊ID
pl.FOLLOWUP_5Y_AT AS FOLLOWUP_5Y_AT,
     -- 术后5年随访时间
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
     -- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
m.SYS_SOID AS SYS_SOID,
     -- 系统SOID
CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
COALESCE(ie.created_at,
     ie.lake_modified_at) AS CREATED_AT,
     -- 创建时间
COALESCE(pl.FOLLOWUP_1Y_AT,
     pl.FU_PLAN_AT,
     ie.modified_at,
     ie.lake_modified_at,
     clock_timestamp()) AS MODIFIED_AT,
     -- 修改时间
'ODS' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rtx_qctag_fu_plan_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rtx_qctag_fu_plan_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN tmp.tmp_rtx_qctag_fu_plan_01_plan pl
ON m.ENCOUNTER_ID = pl.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pl.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pl.SYS_SOID
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
;
DELETE 
FROM public.RTX_QCTAG_FU_PLAN t
USING tmp.tmp_rtx_qctag_fu_plan_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.RTX_QCTAG_FU_PLAN
(
ENCOUNTER_ID,
     -- 就诊ID
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 患者ID
FULL_NAME,
     -- 患者姓名
BIRTH_DATE,
     -- 出生日期
GENDER_CODE,
     -- 性别代码
GENDER_NO,
     -- 性别编号
GENDER_NAME,
     -- 性别名称
SURG_END_AT,
     -- 手术结束时间
FU_PLAN_AT,
     -- 随访计划时间
FU_PLAN_ID,
     -- 随访计划ID
FU_PLAN_STATUS_NO,
     -- 随访计划状态编号
FU_PLAN_STATUS_NAME,
     -- 随访计划状态名称
RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
DEATH_FLAG,
     -- 死亡标志
DEATH_AT,
     -- 死亡时间
FU_WIN_1Y_FLAG,
     -- 术后1年随访窗口标志
FU_ENC_1Y_ID,
     -- 术后1年随访就诊ID
FOLLOWUP_1Y_AT,
     -- 术后1年随访时间
FU_WIN_3Y_FLAG,
     -- 术后3年随访窗口标志
FU_ENC_3Y_ID,
     -- 术后3年随访就诊ID
FOLLOWUP_3Y_AT,
     -- 术后3年随访时间
FU_WIN_5Y_FLAG,
     -- 术后5年随访窗口标志
FU_ENC_5Y_ID,
     -- 术后5年随访就诊ID
FOLLOWUP_5Y_AT,
     -- 术后5年随访时间
CURRENT_STATUS,
     -- 当前状态
HOSPITAL_AREA_ID,
     -- 院区ID
HOSPITAL_AREA_NO,
     -- 院区编号
HOSP_SCOPE_SOID,
     -- 医院范围SOID
HOSPITAL_SOID,
     -- 医院SOID
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 删除标志
CREATED_AT,
     -- 创建时间
MODIFIED_AT,
     -- 修改时间
SYS_DATA_SOURCE,
     -- 系统数据来源
IS_SYNC,
     -- 同步标志
LOCAL_CREATED_AT,
     -- 本地创建时间
LOCAL_MODIFIED_AT,
     -- 本地修改时间
SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
f.FU_PLAN_AT AS FU_PLAN_AT,
     -- 随访计划时间
f.FU_PLAN_ID AS FU_PLAN_ID,
     -- 随访计划ID
f.FU_PLAN_STATUS_NO AS FU_PLAN_STATUS_NO,
     -- 随访计划状态编号
f.FU_PLAN_STATUS_NAME AS FU_PLAN_STATUS_NAME,
     -- 随访计划状态名称
f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
f.DEATH_FLAG AS DEATH_FLAG,
     -- 死亡标志
f.DEATH_AT AS DEATH_AT,
     -- 死亡时间
f.FU_WIN_1Y_FLAG AS FU_WIN_1Y_FLAG,
     -- 术后1年随访窗口标志
f.FU_ENC_1Y_ID AS FU_ENC_1Y_ID,
     -- 术后1年随访就诊ID
f.FOLLOWUP_1Y_AT AS FOLLOWUP_1Y_AT,
     -- 术后1年随访时间
f.FU_WIN_3Y_FLAG AS FU_WIN_3Y_FLAG,
     -- 术后3年随访窗口标志
f.FU_ENC_3Y_ID AS FU_ENC_3Y_ID,
     -- 术后3年随访就诊ID
f.FOLLOWUP_3Y_AT AS FOLLOWUP_3Y_AT,
     -- 术后3年随访时间
f.FU_WIN_5Y_FLAG AS FU_WIN_5Y_FLAG,
     -- 术后5年随访窗口标志
f.FU_ENC_5Y_ID AS FU_ENC_5Y_ID,
     -- 术后5年随访就诊ID
f.FOLLOWUP_5Y_AT AS FOLLOWUP_5Y_AT,
     -- 术后5年随访时间
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rtx_qctag_fu_plan_99_final f
;
```

## 子作业 3 (job503625429883021314 - RTX_QCTAG_SURG_RPT_60)

目标表：PUBLIC.RTX_QCTAG_SURG_RPT


```sql
-- group: QC-肾脏移植技术
-- job_id: 503625429883021314
-- job_name: RTX_QCTAG_SURG_RPT_60
-- job_update_time: 2026-06-29 10:19:26
-- exported_at: 2026-07-07T10:28:05
-- ============================================================
-- RTX_QCTAG_SURG_RPT 抽取脚本
-- 专业: 肾脏移植技术
-- 目标表: public.RTX_QCTAG_SURG_RPT (肾脏移植技术_手术执行报告)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 
UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- ODS: inp_surgical_plan(WiNEX手术麻醉) + exam_report(WiNEX检查) + lis_list/lis_result；CSRKT upload/score 仍 proxy
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_surg_rpt_main;
CREATE TABLE tmp.tmp_rtx_qctag_surg_rpt_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_rtx_qctag_surg_rpt_main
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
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
op.lake_modified_at AS lake_modified_at,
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
) surg ON ie.encounter_id = surg.encounter_id 
AND ie.hospital_soid = surg.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(surg.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND surg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inpatient_emr_set es ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(es.lake_del_flag,
     0) = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.inp_surgical_plan isp ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(isp.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND isp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND et.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_win60.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_win60.exam_report er ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(et.lake_del_flag,
     0) = 0 
AND COALESCE(er.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND er.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(ie.encounter_id AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND COALESCE(ll.lake_del_flag,
     0) = 0 
AND COALESCE(lr.lake_del_flag,
     0) = 0 
AND org.id IS NOT NULL 
AND lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_rtx_qctag_surg_rpt_main_key
ON tmp.tmp_rtx_qctag_surg_rpt_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_surg_rpt_01_surg;
CREATE TABLE tmp.tmp_rtx_qctag_surg_rpt_01_surg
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
RTX_SURGERY_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rtx_qctag_surg_rpt_01_surg
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
SURG_EXEC_ID,
     SURG_START_AT,
     SURG_END_AT,
SURG_OPRT_CODE,
     SURG_OPRT_NO,
     SURG_OPRT_NAME,
SURGERY_FLAG,
     RTX_SURGERY_FLAG
)
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(isp.cli_order_item_id,
     surg.operation_info_id,
     oi.cli_order_item_id) AS VARCHAR) AS SURG_EXEC_ID,
COALESCE(isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_START_AT,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) AS SURG_END_AT,
CAST(COALESCE(isp.surgery_level_code,
     surg.surgery_level_code) AS VARCHAR) AS SURG_OPRT_CODE,
COALESCE(oi.cs_no,
     surg.surgery_no) AS SURG_OPRT_NO,
COALESCE(oi.order_item_content,
     surg.surgery_name) AS SURG_OPRT_NAME,
CASE 
WHEN isp.cli_order_item_id IS NOT NULL 
OR surg.operation_info_id IS NOT NULL 
OR oi.cli_order_item_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
CASE 
WHEN (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)')) 
THEN '98175' 
ELSE '98176' 
END AS RTX_SURGERY_FLAG
FROM tmp.tmp_rtx_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_surgical_plan isp
ON ie.encounter_id = isp.encounter_id 
AND ie.hospital_soid = isp.hospital_soid
LEFT JOIN (
SELECT
CASE 
WHEN op.regoptid ~ '^\d+(\.\d+)?$' 
THEN op.regoptid::numeric 
ELSE NULL 
END AS operation_info_id,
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
op.lake_modified_at AS lake_modified_at,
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
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (isp.cli_order_item_id IS NULL 
OR COALESCE(isp.lake_del_flag,
     0) = 0)
AND (surg.operation_info_id IS NULL 
OR COALESCE(surg.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (o.cli_order_id IS NULL 
OR COALESCE(o.lake_del_flag,
     0) = 0)
AND (REPLACE(COALESCE(surg.surgery_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR REPLACE(COALESCE(oi.surgery_icd9_cm3_no,
     oi.cs_no,
     ''),
     '.',
     '') IN ('5561',
     '5569') 
OR (LOWER(COALESCE(surg.surgery_name,
     '') || ' ' || COALESCE(surg.surgery_no,
     '')) ~ '(肾移植|同种肾|肾脏移植)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肾移植|同种肾|肾脏移植)'))
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_surg_rpt_01_lis;
CREATE TABLE tmp.tmp_rtx_qctag_surg_rpt_01_lis
(
ENCOUNTER_ID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
POSTOP_CREA_1W_UMOL_L numeric(9,
    2)
);
INSERT INTO tmp.tmp_rtx_qctag_surg_rpt_01_lis
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
POSTOP_CREA_1W_UMOL_L
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
MAX(
CASE 
WHEN LOWER(COALESCE(lr.itemname,
     '') || ' ' || COALESCE(lr.itemcode,
     '') || ' ' || COALESCE(ll.examname,
     '') || ' ' || COALESCE(ll.reporttitle,
     '')) ~ '(肌酐|scr|creatinine|血肌酐)' 
AND COALESCE(lr.resulttime,
     ll.reporttime,
     ll.pubdatetime,
     ll.exectime) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '7 days' 
THEN CAST(NULLIF(regexp_replace(COALESCE(lr.resultvalue::text,
     lr.result,
     lr.resultchar,
     ''),
     '[^0-9\.]',
     '',
     'g'),
     '') AS NUMERIC) 
END) AS POSTOP_CREA_1W_UMOL_L
FROM tmp.tmp_rtx_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_rtx_qctag_surg_rpt_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_wn_lis.lis_list ll
ON ll.cureno = m.ENCOUNTER_ID
INNER JOIN ods_wn_lis.lis_result lr
ON ll.applyno = lr.applyno
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND COALESCE(ll.lake_del_flag,
     0) = 0
AND COALESCE(lr.lake_del_flag,
     0) = 0
AND LOWER(COALESCE(lr.itemname,
     '') || ' ' || COALESCE(lr.itemcode,
     '') || ' ' || COALESCE(ll.examname,
     '') || ' ' || COALESCE(ll.reporttitle,
     '')) ~ '(肌酐|scr|creatinine|血肌酐)'
AND COALESCE(lr.resulttime,
     ll.reporttime,
     ll.pubdatetime,
     ll.exectime) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '7 days'
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_surg_rpt_01_pdx;
CREATE TABLE tmp.tmp_rtx_qctag_surg_rpt_01_pdx
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
PRIMARY_DIAG_NO varchar(64),
     PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO tmp.tmp_rtx_qctag_surg_rpt_01_pdx
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
PRIMARY_DIAG_NO,
     PRIMARY_DIAG_NAME
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
MAX(dx.diagnosis_no) AS PRIMARY_DIAG_NO,
MAX(dx.diagnosis_desc) AS PRIMARY_DIAG_NAME
FROM tmp.tmp_rtx_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR dx.diagnosis_pri_sec_code = 98451)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_surg_rpt_01_emr;
CREATE TABLE tmp.tmp_rtx_qctag_surg_rpt_01_emr
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
WARM_ISCH_MINS numeric(9,
    2),
     COLD_ISCH_HOURS numeric(9,
    2),
DONOR_TYPE_NO varchar(64),
     DONOR_TYPE_NAME varchar(128),
DONOR_RELA_NO varchar(64),
     DONOR_RELA_NAME varchar(128),
POSTOP_CREA_1W_UMOL_L numeric(9,
    2),
WARM_ISCH_LE_10M_FLAG varchar(8),
     COLD_ISCH_LE_24H_FLAG varchar(8),
LIV_RELA_DONOR_FLAG varchar(8),
     DONOR_MAJ_COMP_30D_FLAG varchar(8),
DGF_FLAG varchar(8),
     VASC_COMP_1Y_FLAG varchar(8),
ACUTE_REJ_1Y_FLAG varchar(8),
     INF_100D_FLAG varchar(8)
);
INSERT INTO tmp.tmp_rtx_qctag_surg_rpt_01_emr
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
WARM_ISCH_MINS,
     COLD_ISCH_HOURS,
DONOR_TYPE_NO,
     DONOR_TYPE_NAME,
DONOR_RELA_NO,
     DONOR_RELA_NAME,
POSTOP_CREA_1W_UMOL_L,
WARM_ISCH_LE_10M_FLAG,
     COLD_ISCH_LE_24H_FLAG,
LIV_RELA_DONOR_FLAG,
     DONOR_MAJ_COMP_30D_FLAG,
DGF_FLAG,
     VASC_COMP_1Y_FLAG,
ACUTE_REJ_1Y_FLAG,
     INF_100D_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '热缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC)) AS WARM_ISCH_MINS,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '冷缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC)) AS COLD_ISCH_HOURS,
MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(尸体|cadaver|脑死亡)' 
THEN 'CADAVER' 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(活体|亲属|ld)' 
THEN 'LIVING' 
END) AS DONOR_TYPE_NO,
MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(尸体|cadaver|脑死亡)' 
THEN '尸体供肾' 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(活体|亲属|ld)' 
THEN '活体供肾' 
END) AS DONOR_TYPE_NAME,
MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(父|母|兄|弟|姐|妹|配偶|子|女|亲属)' 
THEN 'RELATIVE' 
END) AS DONOR_RELA_NO,
MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(父|母|兄|弟|姐|妹|配偶|子|女|亲属)' 
THEN '亲属' 
END) AS DONOR_RELA_NAME,
COALESCE(MAX(lis.POSTOP_CREA_1W_UMOL_L),
     MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '肌酐[^0-9]{0,
    8}([0-9]{2,
    4})') AS NUMERIC))) AS POSTOP_CREA_1W_UMOL_L,
CASE 
WHEN MAX(
CASE 
WHEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '热缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC) <= 10 
OR LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '热缺血[^0-9]{0,
    8}([0-9]|10)\s*(分钟|min)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS WARM_ISCH_LE_10M_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '冷缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC) <= 24 
OR LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '冷缺血[^0-9]{0,
    8}([0-9]|1[0-9]|2[0-4])\s*(小时|h)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS COLD_ISCH_LE_24H_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(亲属|活体|living.*related|ld)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS LIV_RELA_DONOR_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '捐献者' 
AND (LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(死亡|大出血|2000|并发症)' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(死亡|大出血|T81|I46)') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DONOR_MAJ_COMP_30D_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(dgf|移植肾功能延迟|延迟恢复)' 
OR LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(透析|血液透析|腹膜透析)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DGF_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(血管并发症|动静脉|血栓|动脉狭窄|动脉瘤)' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(血管|血栓|动静脉|I74|T82)' 
OR (LOWER(COALESCE(er.exam_findings_plain_text,
     '') || ' ' || COALESCE(er.exam_conclusion_plain_text,
     '') || ' ' || COALESCE(et.exam_category_name,
     '')) ~ '(血管并发症|动静脉|血栓|动脉狭窄|动脉瘤|吻合口)' 
AND COALESCE(er.modified_at,
     er.created_at,
     et.modified_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '365 days') 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VASC_COMP_1Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(急性排斥|排斥反应)' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(排斥|T86|急性)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ACUTE_REJ_1Y_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '感染' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(感染|J1[0-9]|A4[0-9]|B2[0-9])') 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '无症状.*下尿路' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS INF_100D_FLAG
FROM tmp.tmp_rtx_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_rtx_qctag_surg_rpt_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN tmp.tmp_rtx_qctag_surg_rpt_01_lis lis
ON m.ENCOUNTER_ID = lis.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = lis.HOSP_SCOPE_SOID 
AND m.SYS_SOID = lis.SYS_SOID
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id 
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_win60.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_win60.exam_report er
ON et.exam_task_id = er.exam_task_id 
AND et.hospital_soid = er.hospital_soid
WHERE COALESCE(ie.lake_del_flag,
     0) = 0
AND (es.inp_emr_set_id IS NULL 
OR COALESCE(es.lake_del_flag,
     0) = 0)
AND (ec.inp_emr_set_id IS NULL 
OR COALESCE(ec.lake_del_flag,
     0) = 0)
AND (oi.cli_order_item_id IS NULL 
OR COALESCE(oi.lake_del_flag,
     0) = 0)
AND (dx.patient_encounter_diagnosis_id IS NULL 
OR COALESCE(dx.lake_del_flag,
     0) = 0)
AND (et.exam_task_id IS NULL 
OR COALESCE(et.lake_del_flag,
     0) = 0)
AND (er.exam_report_id IS NULL 
OR COALESCE(er.lake_del_flag,
     0) = 0)
GROUP BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID
;
DROP TABLE IF EXISTS tmp.tmp_rtx_qctag_surg_rpt_99_final;
CREATE TABLE tmp.tmp_rtx_qctag_surg_rpt_99_final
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
SURG_START_AT TIMESTAMP,
SURG_END_AT TIMESTAMP,
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURGERY_FLAG varchar(8),
RTX_SURGERY_FLAG varchar(8),
WARM_ISCH_MINS numeric(9,
    2),
COLD_ISCH_HOURS numeric(9,
    2),
DONOR_TYPE_NO varchar(64),
DONOR_TYPE_NAME varchar(128),
DONOR_RELA_NO varchar(64),
DONOR_RELA_NAME varchar(128),
POSTOP_CREA_1W_UMOL_L numeric(9,
    2),
WARM_ISCH_LE_10M_FLAG varchar(8),
COLD_ISCH_LE_24H_FLAG varchar(8),
LIV_RELA_DONOR_FLAG varchar(8),
DONOR_MAJ_COMP_30D_FLAG varchar(8),
DGF_FLAG varchar(8),
VASC_COMP_1Y_FLAG varchar(8),
ACUTE_REJ_1Y_FLAG varchar(8),
INF_100D_FLAG varchar(8),
DISCHARGE_OUTCOME_CODE varchar(64),
DISCHARGE_OUTCOME_NO varchar(64),
DISCHARGE_OUTCOME_NAME varchar(128),
DISCH_DEATH_FLAG varchar(8),
DEATH_30D_FLAG varchar(8),
DEATH_AT TIMESTAMP,
UPLOAD_FLAG varchar(8),
UPLOAD_RECV_ORG varchar(128),
UPLOAD_AT TIMESTAMP,
UPLOAD_RPT_ID varchar(64),
DATA_COMPL_SCORE numeric(9,
    2),
CASE_AUTH_SCORE numeric(9,
    2),
FILLED_PARAM_CNT numeric(9,
    2),
REQUIRE_PARAM_CNT numeric(9,
    2),
RPT_WITHIN_72H_FLAG varchar(8),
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
INSERT INTO tmp.tmp_rtx_qctag_surg_rpt_99_final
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
RTX_SURGERY_FLAG,
WARM_ISCH_MINS,
COLD_ISCH_HOURS,
DONOR_TYPE_NO,
DONOR_TYPE_NAME,
DONOR_RELA_NO,
DONOR_RELA_NAME,
POSTOP_CREA_1W_UMOL_L,
WARM_ISCH_LE_10M_FLAG,
COLD_ISCH_LE_24H_FLAG,
LIV_RELA_DONOR_FLAG,
DONOR_MAJ_COMP_30D_FLAG,
DGF_FLAG,
VASC_COMP_1Y_FLAG,
ACUTE_REJ_1Y_FLAG,
INF_100D_FLAG,
DISCHARGE_OUTCOME_CODE,
DISCHARGE_OUTCOME_NO,
DISCHARGE_OUTCOME_NAME,
DISCH_DEATH_FLAG,
DEATH_30D_FLAG,
DEATH_AT,
UPLOAD_FLAG,
UPLOAD_RECV_ORG,
UPLOAD_AT,
UPLOAD_RPT_ID,
DATA_COMPL_SCORE,
CASE_AUTH_SCORE,
FILLED_PARAM_CNT,
REQUIRE_PARAM_CNT,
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
SELECT DISTINCT ON (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
     -- 患者ID
ie.full_name AS FULL_NAME,
     -- 患者姓名
CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
     -- 出生日期
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
     -- 性别代码
gender_vs.value_no AS GENDER_NO,
     -- 性别编号
gender_vs.value_desc AS GENDER_NAME,
     -- 性别名称
COALESCE(s.SURG_END_AT,
     ie.first_admitted_to_ward_at) AS RECORD_AT,
     -- 记录时间
ie.first_admitted_to_ward_at AS ADMIT_AT,
     -- 入院时间
CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
     -- 入院科室ID
adm_org.org_no AS ADMIT_DEPT_NO,
     -- 入院科室编号
adm_org.org_name AS ADMIT_DEPT_NAME,
     -- 入院科室名称
ie.discharged_from_hospital_at AS DISCHARGE_AT,
     -- 出院时间
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
     -- 出院科室ID
cur_org.org_no AS DISCH_DEPT_NO,
     -- 出院科室编号
cur_org.org_name AS DISCH_DEPT_NAME,
     -- 出院科室名称
CAST(ie.discharged_from_hosp_by AS VARCHAR) AS ATTENDING_DOCTOR_ID,
     -- 主治医生ID
att.employee_no AS ATTENDING_DOCTOR_NO,
     -- 主治医生编号
att.employee_name AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
pdx.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主要诊断编号
pdx.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主要诊断名称
s.SURG_START_AT AS SURG_START_AT,
     -- 手术开始时间
s.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
s.SURG_OPRT_CODE AS SURG_OPRT_CODE,
     -- 手术操作代码
s.SURG_OPRT_NO AS SURG_OPRT_NO,
     -- 手术操作编号
s.SURG_OPRT_NAME AS SURG_OPRT_NAME,
     -- 手术操作名称
s.SURGERY_FLAG AS SURGERY_FLAG,
     -- 手术标志
s.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
emr.WARM_ISCH_MINS AS WARM_ISCH_MINS,
     -- 热缺血时间（分钟）
emr.COLD_ISCH_HOURS AS COLD_ISCH_HOURS,
     -- 冷缺血时间（小时）
emr.DONOR_TYPE_NO AS DONOR_TYPE_NO,
     -- 供体类型编号
emr.DONOR_TYPE_NAME AS DONOR_TYPE_NAME,
     -- 供体类型名称
emr.DONOR_RELA_NO AS DONOR_RELA_NO,
     -- 供体关系编号
emr.DONOR_RELA_NAME AS DONOR_RELA_NAME,
     -- 供体关系名称
emr.POSTOP_CREA_1W_UMOL_L AS POSTOP_CREA_1W_UMOL_L,
     -- 术后1周血肌酐（μmol/L）
emr.WARM_ISCH_LE_10M_FLAG AS WARM_ISCH_LE_10M_FLAG,
     -- 热缺血≤10分钟标志
emr.COLD_ISCH_LE_24H_FLAG AS COLD_ISCH_LE_24H_FLAG,
     -- 冷缺血≤24小时标志
emr.LIV_RELA_DONOR_FLAG AS LIV_RELA_DONOR_FLAG,
     -- 亲属活体捐献标志
emr.DONOR_MAJ_COMP_30D_FLAG AS DONOR_MAJ_COMP_30D_FLAG,
     -- 捐献者术后30天重大并发症标志
emr.DGF_FLAG AS DGF_FLAG,
     -- 移植肾功能延迟恢复标志
emr.VASC_COMP_1Y_FLAG AS VASC_COMP_1Y_FLAG,
     -- 术后1年内血管并发症标志
emr.ACUTE_REJ_1Y_FLAG AS ACUTE_REJ_1Y_FLAG,
     -- 术后1年内急性排斥反应标志
emr.INF_100D_FLAG AS INF_100D_FLAG,
     -- 术后100天内感染标志
CAST(ie.discharge_outcome_code AS VARCHAR) AS DISCHARGE_OUTCOME_CODE,
     -- 出院方式代码
outc_vs.value_no AS DISCHARGE_OUTCOME_NO,
     -- 出院方式编号
outc_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
     -- 出院方式名称
CASE 
WHEN ie.discharge_outcome_code IN (136571,
     64594) 
THEN '98175' 
ELSE '98176' 
END AS DISCH_DEATH_FLAG,
     -- 出院死亡标志
CASE 
WHEN ie.discharge_outcome_code IN (136571,
     64594) 
AND ie.discharged_from_hospital_at <= s.SURG_END_AT + INTERVAL '30 days' 
THEN '98175' 
ELSE '98176' 
END AS DEATH_30D_FLAG,
     -- 术后30天内死亡标志
CASE 
WHEN ie.discharge_outcome_code IN (136571,
     64594) 
THEN ie.discharged_from_hospital_at 
END AS DEATH_AT,
     -- 死亡时间
'98176' AS UPLOAD_FLAG,
     -- 上报标志
CAST('CSRKT' AS VARCHAR) AS UPLOAD_RECV_ORG,
     -- 上报接收机构
ie.discharged_from_hospital_at AS UPLOAD_AT,
     -- 上报时间
s.SURG_EXEC_ID AS UPLOAD_RPT_ID,
     -- 上报报告ID
CAST(0 AS NUMERIC) AS DATA_COMPL_SCORE,
     -- 数据完整度得分
CAST(0 AS NUMERIC) AS CASE_AUTH_SCORE,
     -- 数据真实性得分
CAST(0 AS NUMERIC) AS FILLED_PARAM_CNT,
     -- 实际录入参数数量
CAST(0 AS NUMERIC) AS REQUIRE_PARAM_CNT,
     -- 规定录入参数总数
'98176' AS RPT_WITHIN_72H_FLAG,
     -- 72小时内及时报送标志
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
     -- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
m.SYS_SOID AS SYS_SOID,
     -- 系统SOID
CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
COALESCE(ie.created_at,
     ie.lake_modified_at) AS CREATED_AT,
     -- 创建时间
COALESCE(s.SURG_END_AT,
     ie.modified_at,
     ie.lake_modified_at,
     clock_timestamp()) AS MODIFIED_AT,
     -- 修改时间
'ODS' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rtx_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_rtx_qctag_surg_rpt_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN tmp.tmp_rtx_qctag_surg_rpt_01_pdx pdx
ON m.ENCOUNTER_ID = pdx.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pdx.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pdx.SYS_SOID
LEFT JOIN tmp.tmp_rtx_qctag_surg_rpt_01_emr emr
ON m.ENCOUNTER_ID = emr.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID 
AND m.SYS_SOID = emr.SYS_SOID
LEFT JOIN ods_win60.organization adm_org ON ie.adm_dept_id = adm_org.org_id
LEFT JOIN ods_win60.organization cur_org ON ie.current_dept_id = cur_org.org_id
LEFT JOIN ods_win60.employee_info att ON ie.discharged_from_hosp_by = att.employee_id 
AND ie.hospital_soid = att.hospital_soid
LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set outc_vs ON CAST(ie.discharge_outcome_code AS VARCHAR) = outc_vs.value_id
WHERE COALESCE(ie.lake_del_flag,
     0) = 0 
AND s.RTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
;
DELETE 
FROM public.RTX_QCTAG_SURG_RPT t
USING tmp.tmp_rtx_qctag_surg_rpt_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.RTX_QCTAG_SURG_RPT
(
ENCOUNTER_ID,
     -- 就诊ID
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 患者ID
FULL_NAME,
     -- 患者姓名
BIRTH_DATE,
     -- 出生日期
GENDER_CODE,
     -- 性别代码
GENDER_NO,
     -- 性别编号
GENDER_NAME,
     -- 性别名称
RECORD_AT,
     -- 记录时间
ADMIT_AT,
     -- 入院时间
ADMIT_DEPT_ID,
     -- 入院科室ID
ADMIT_DEPT_NO,
     -- 入院科室编号
ADMIT_DEPT_NAME,
     -- 入院科室名称
DISCHARGE_AT,
     -- 出院时间
DISCH_DEPT_ID,
     -- 出院科室ID
DISCH_DEPT_NO,
     -- 出院科室编号
DISCH_DEPT_NAME,
     -- 出院科室名称
ATTENDING_DOCTOR_ID,
     -- 主治医生ID
ATTENDING_DOCTOR_NO,
     -- 主治医生编号
ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
PRIMARY_DIAG_NO,
     -- 主要诊断编号
PRIMARY_DIAG_NAME,
     -- 主要诊断名称
SURG_START_AT,
     -- 手术开始时间
SURG_END_AT,
     -- 手术结束时间
SURG_OPRT_CODE,
     -- 手术操作代码
SURG_OPRT_NO,
     -- 手术操作编号
SURG_OPRT_NAME,
     -- 手术操作名称
SURGERY_FLAG,
     -- 手术标志
RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
WARM_ISCH_MINS,
     -- 热缺血时间（分钟）
COLD_ISCH_HOURS,
     -- 冷缺血时间（小时）
DONOR_TYPE_NO,
     -- 供体类型编号
DONOR_TYPE_NAME,
     -- 供体类型名称
DONOR_RELA_NO,
     -- 供体关系编号
DONOR_RELA_NAME,
     -- 供体关系名称
POSTOP_CREA_1W_UMOL_L,
     -- 术后1周血肌酐（μmol/L）
WARM_ISCH_LE_10M_FLAG,
     -- 热缺血≤10分钟标志
COLD_ISCH_LE_24H_FLAG,
     -- 冷缺血≤24小时标志
LIV_RELA_DONOR_FLAG,
     -- 亲属活体捐献标志
DONOR_MAJ_COMP_30D_FLAG,
     -- 捐献者术后30天重大并发症标志
DGF_FLAG,
     -- 移植肾功能延迟恢复标志
VASC_COMP_1Y_FLAG,
     -- 术后1年内血管并发症标志
ACUTE_REJ_1Y_FLAG,
     -- 术后1年内急性排斥反应标志
INF_100D_FLAG,
     -- 术后100天内感染标志
DISCHARGE_OUTCOME_CODE,
     -- 出院方式代码
DISCHARGE_OUTCOME_NO,
     -- 出院方式编号
DISCHARGE_OUTCOME_NAME,
     -- 出院方式名称
DISCH_DEATH_FLAG,
     -- 出院死亡标志
DEATH_30D_FLAG,
     -- 术后30天内死亡标志
DEATH_AT,
     -- 死亡时间
UPLOAD_FLAG,
     -- 上报标志
UPLOAD_RECV_ORG,
     -- 上报接收机构
UPLOAD_AT,
     -- 上报时间
UPLOAD_RPT_ID,
     -- 上报报告ID
DATA_COMPL_SCORE,
     -- 数据完整度得分
CASE_AUTH_SCORE,
     -- 数据真实性得分
FILLED_PARAM_CNT,
     -- 实际录入参数数量
REQUIRE_PARAM_CNT,
     -- 规定录入参数总数
RPT_WITHIN_72H_FLAG,
     -- 72小时内及时报送标志
CURRENT_STATUS,
     -- 当前状态
HOSPITAL_AREA_ID,
     -- 院区ID
HOSPITAL_AREA_NO,
     -- 院区编号
HOSP_SCOPE_SOID,
     -- 医院范围SOID
HOSPITAL_SOID,
     -- 医院SOID
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 删除标志
CREATED_AT,
     -- 创建时间
MODIFIED_AT,
     -- 修改时间
SYS_DATA_SOURCE,
     -- 系统数据来源
IS_SYNC,
     -- 同步标志
LOCAL_CREATED_AT,
     -- 本地创建时间
LOCAL_MODIFIED_AT,
     -- 本地修改时间
SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室ID
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编号
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医生ID
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医生编号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主要诊断编号
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主要诊断名称
f.SURG_START_AT AS SURG_START_AT,
     -- 手术开始时间
f.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
f.SURG_OPRT_CODE AS SURG_OPRT_CODE,
     -- 手术操作代码
f.SURG_OPRT_NO AS SURG_OPRT_NO,
     -- 手术操作编号
f.SURG_OPRT_NAME AS SURG_OPRT_NAME,
     -- 手术操作名称
f.SURGERY_FLAG AS SURGERY_FLAG,
     -- 手术标志
f.RTX_SURGERY_FLAG AS RTX_SURGERY_FLAG,
     -- 肾脏移植手术标志
f.WARM_ISCH_MINS AS WARM_ISCH_MINS,
     -- 热缺血时间（分钟）
f.COLD_ISCH_HOURS AS COLD_ISCH_HOURS,
     -- 冷缺血时间（小时）
f.DONOR_TYPE_NO AS DONOR_TYPE_NO,
     -- 供体类型编号
f.DONOR_TYPE_NAME AS DONOR_TYPE_NAME,
     -- 供体类型名称
f.DONOR_RELA_NO AS DONOR_RELA_NO,
     -- 供体关系编号
f.DONOR_RELA_NAME AS DONOR_RELA_NAME,
     -- 供体关系名称
f.POSTOP_CREA_1W_UMOL_L AS POSTOP_CREA_1W_UMOL_L,
     -- 术后1周血肌酐（μmol/L）
f.WARM_ISCH_LE_10M_FLAG AS WARM_ISCH_LE_10M_FLAG,
     -- 热缺血≤10分钟标志
f.COLD_ISCH_LE_24H_FLAG AS COLD_ISCH_LE_24H_FLAG,
     -- 冷缺血≤24小时标志
f.LIV_RELA_DONOR_FLAG AS LIV_RELA_DONOR_FLAG,
     -- 亲属活体捐献标志
f.DONOR_MAJ_COMP_30D_FLAG AS DONOR_MAJ_COMP_30D_FLAG,
     -- 捐献者术后30天重大并发症标志
f.DGF_FLAG AS DGF_FLAG,
     -- 移植肾功能延迟恢复标志
f.VASC_COMP_1Y_FLAG AS VASC_COMP_1Y_FLAG,
     -- 术后1年内血管并发症标志
f.ACUTE_REJ_1Y_FLAG AS ACUTE_REJ_1Y_FLAG,
     -- 术后1年内急性排斥反应标志
f.INF_100D_FLAG AS INF_100D_FLAG,
     -- 术后100天内感染标志
f.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE,
     -- 出院方式代码
f.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO,
     -- 出院方式编号
f.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME,
     -- 出院方式名称
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
     -- 出院死亡标志
f.DEATH_30D_FLAG AS DEATH_30D_FLAG,
     -- 术后30天内死亡标志
f.DEATH_AT AS DEATH_AT,
     -- 死亡时间
f.UPLOAD_FLAG AS UPLOAD_FLAG,
     -- 上报标志
f.UPLOAD_RECV_ORG AS UPLOAD_RECV_ORG,
     -- 上报接收机构
f.UPLOAD_AT AS UPLOAD_AT,
     -- 上报时间
f.UPLOAD_RPT_ID AS UPLOAD_RPT_ID,
     -- 上报报告ID
f.DATA_COMPL_SCORE AS DATA_COMPL_SCORE,
     -- 数据完整度得分
f.CASE_AUTH_SCORE AS CASE_AUTH_SCORE,
     -- 数据真实性得分
f.FILLED_PARAM_CNT AS FILLED_PARAM_CNT,
     -- 实际录入参数数量
f.REQUIRE_PARAM_CNT AS REQUIRE_PARAM_CNT,
     -- 规定录入参数总数
f.RPT_WITHIN_72H_FLAG AS RPT_WITHIN_72H_FLAG,
     -- 72小时内及时报送标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_rtx_qctag_surg_rpt_99_final f
;
```

