# 作业: 肺脏移植_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503626269549127682 - LUTX_QCTAG_SURG_RPT_60)

目标表：PUBLIC.LUTX_QCTAG_SURG_RPT


```sql
-- ============================================================
-- LUTX_QCTAG_SURG_RPT 抽取脚本
-- 专业: 肺脏移植技术
-- 目标表: public.LUTX_QCTAG_SURG_RPT (肺脏移植技术_手术执行报告)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 
UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- ODS: inp_surgical_plan + exam_report + EMR proxy；LUTX_REG upload/score proxy
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_surg_rpt_main;
CREATE TABLE tmp.tmp_lutx_qctag_surg_rpt_main
(
ENCOUNTER_ID varchar(64),
source_encounter_id numeric,
source_hospital_soid numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_lutx_qctag_surg_rpt_main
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
INNER JOIN ods_wn_ris.exam_task et ON ie.encounter_id = et.exam_encounter_id 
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
INNER JOIN ods_wn_ris.exam_task et ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
INNER JOIN ods_wn_ris.exam_report er ON et.exam_task_id = er.exam_task_id 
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
CREATE INDEX idx_tmp_lutx_qctag_surg_rpt_main_key
ON tmp.tmp_lutx_qctag_surg_rpt_main
(
ENCOUNTER_ID,
source_encounter_id,
source_hospital_soid,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_surg_rpt_01_surg;
CREATE TABLE tmp.tmp_lutx_qctag_surg_rpt_01_surg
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
INSERT INTO tmp.tmp_lutx_qctag_surg_rpt_01_surg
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
     LUTX_SURGERY_FLAG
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
WHEN (COALESCE(surg.surgery_no,
     '') ~ '^\s*33[.．]?5[0-2]' 
OR COALESCE(oi.surgery_icd9_cm3_no,
     '') ~ '^\s*33[.．]?5[0-2]' 
OR regexp_replace(COALESCE(surg.surgery_no,
     ''),
     '[^0-9]',
     '',
     'g') ~ '^335[0-2]' 
OR regexp_replace(COALESCE(oi.surgery_icd9_cm3_no,
     ''),
     '[^0-9]',
     '',
     'g') ~ '^335[0-2]' 
OR COALESCE(surg.surgery_name,
     '') ~ '(肺移植|肺脏移植)' 
OR COALESCE(oi.order_item_content,
     '') ~ '(肺移植|肺脏移植)') 
THEN '98175' 
ELSE '98176' 
END AS LUTX_SURGERY_FLAG
FROM tmp.tmp_lutx_qctag_surg_rpt_main m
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
AND (COALESCE(surg.surgery_no,
     '') ~ '^\s*33[.．]?5[0-2]' 
OR COALESCE(oi.surgery_icd9_cm3_no,
     '') ~ '^\s*33[.．]?5[0-2]' 
OR regexp_replace(COALESCE(surg.surgery_no,
     ''),
     '[^0-9]',
     '',
     'g') ~ '^335[0-2]' 
OR regexp_replace(COALESCE(oi.surgery_icd9_cm3_no,
     ''),
     '[^0-9]',
     '',
     'g') ~ '^335[0-2]' 
OR COALESCE(surg.surgery_name,
     '') ~ '(肺移植|肺脏移植)' 
OR COALESCE(oi.order_item_content,
     '') ~ '(肺移植|肺脏移植)')
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
COALESCE(isp.surgery_end_at,
     surg.surgery_end_at,
     isp.surgery_start_at,
     surg.surgery_start_at,
     o.start_at) DESC NULLS LAST
;
DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_surg_rpt_01_pdx;
CREATE TABLE tmp.tmp_lutx_qctag_surg_rpt_01_pdx
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
PRIMARY_DIAG_NO varchar(64),
     PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO tmp.tmp_lutx_qctag_surg_rpt_01_pdx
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
FROM tmp.tmp_lutx_qctag_surg_rpt_main m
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
DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_surg_rpt_01_emr;
CREATE TABLE tmp.tmp_lutx_qctag_surg_rpt_01_emr
(
ENCOUNTER_ID varchar(64),
     HOSP_SCOPE_SOID varchar(64),
     SYS_SOID varchar(64),
ADM_DISEASE_NO varchar(64),
     ADM_DISEASE_NAME varchar(128),
PATHOL_DX_NO varchar(64),
     PATHOL_DX_NAME varchar(128),
WARM_ISCH_MINS numeric(9,
    2),
     COLD_ISCH_HOURS numeric(9,
    2),
INTRAOP_ALLO_BLOOD_ML numeric(9,
    2),
REOPEN_CHEST_AT timestamp,
     BACT_INF_AT timestamp,
     FUNG_INF_AT timestamp,
VIR_INF_AT timestamp,
     AIRWAY_ANAS_COMP_AT timestamp,
ABS_INDICATION_FLAG varchar(8),
     WARM_ISCH_LE1MIN_FLAG varchar(8),
COLD_ISCH_LE12H_FLAG varchar(8),
     ALLO_BLD_LE1L_FLAG varchar(8),
REOPEN_CHEST_1M_FLAG varchar(8),
     BACT_INF_3M_FLAG varchar(8),
FUNG_INF_3M_FLAG varchar(8),
     VIR_INF_3M_FLAG varchar(8),
AIRWAY_ANAS_COMP_6M_FLAG varchar(8),
     DIAG_MATCH_FLAG varchar(8)
);
INSERT INTO tmp.tmp_lutx_qctag_surg_rpt_01_emr
(
ENCOUNTER_ID,
     HOSP_SCOPE_SOID,
     SYS_SOID,
ADM_DISEASE_NO,
     ADM_DISEASE_NAME,
     PATHOL_DX_NO,
     PATHOL_DX_NAME,
WARM_ISCH_MINS,
     COLD_ISCH_HOURS,
     INTRAOP_ALLO_BLOOD_ML,
REOPEN_CHEST_AT,
     BACT_INF_AT,
     FUNG_INF_AT,
     VIR_INF_AT,
     AIRWAY_ANAS_COMP_AT,
ABS_INDICATION_FLAG,
     WARM_ISCH_LE1MIN_FLAG,
     COLD_ISCH_LE12H_FLAG,
ALLO_BLD_LE1L_FLAG,
     REOPEN_CHEST_1M_FLAG,
     BACT_INF_3M_FLAG,
FUNG_INF_3M_FLAG,
     VIR_INF_3M_FLAG,
     AIRWAY_ANAS_COMP_6M_FLAG,
     DIAG_MATCH_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '入院诊断[^，,
    ；]{0,
    60}?([A-Z0-9][A-Z0-9\.-]{2,
    10})') AS VARCHAR)) AS ADM_DISEASE_NO,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '入院诊断[^，,
    ；]{0,
    80}?([^，,
    ；]{2,
    40})') AS VARCHAR)) AS ADM_DISEASE_NAME,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '病理[^，,
    ；]{0,
    60}?([A-Z0-9][A-Z0-9\.-]{2,
    10})') AS VARCHAR)) AS PATHOL_DX_NO,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '病理诊断[^，,
    ；]{0,
    80}?([^，,
    ；]{2,
    40})') AS VARCHAR)) AS PATHOL_DX_NAME,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '热缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC)) AS WARM_ISCH_MINS,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '冷缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC)) AS COLD_ISCH_HOURS,
MAX(CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '(?:异体|输血)[^0-9]{0,
    12}([0-9]{2,
    5})') AS NUMERIC)) AS INTRAOP_ALLO_BLOOD_ML,
MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(二次开胸|再开胸)' 
AND COALESCE(ec.modified_at,
     es.modified_at,
     es.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '30 days' 
THEN COALESCE(ec.modified_at,
     es.modified_at,
     es.created_at) 
END) AS REOPEN_CHEST_AT,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') !~ '(首页|同意书|知情|告知|表单|评估|护理记录|申请单)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(细菌|血流感染|肺部感染|支气管感染)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(未见|未发现|未提示|未检出|排除|阴性|不支持|无明显|无)[^。；]{0,
    12}(细菌|感染|真菌|病毒)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(细菌|感染|真菌|病毒)[^。；]{0,
    10}(阴性|未见|未发现|排除)' 
AND COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '90 days' 
THEN COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) 
END) AS BACT_INF_AT,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') !~ '(首页|同意书|知情|告知|表单|评估|护理记录|申请单)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(真菌|曲霉|念珠菌)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(未见|未发现|未提示|未检出|排除|阴性|不支持|无明显|无)[^。；]{0,
    12}(细菌|感染|真菌|病毒)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(细菌|感染|真菌|病毒)[^。；]{0,
    10}(阴性|未见|未发现|排除)' 
AND COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '90 days' 
THEN COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) 
END) AS FUNG_INF_AT,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') !~ '(首页|同意书|知情|告知|表单|评估|护理记录|申请单)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(病毒|cmv|巨细胞)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(未见|未发现|未提示|未检出|排除|阴性|不支持|无明显|无)[^。；]{0,
    12}(细菌|感染|真菌|病毒)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(细菌|感染|真菌|病毒)[^。；]{0,
    10}(阴性|未见|未发现|排除)' 
AND COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '90 days' 
THEN COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) 
END) AS VIR_INF_AT,
MAX(
CASE 
WHEN (((COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(气道|支气管|气管|吻合口)[^。；]{0,
    12}(狭窄|软化|裂开|缺血|坏死)') 
OR ((COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(狭窄|软化|裂开|缺血|坏死)[^。；]{0,
    12}(气道|支气管|气管|吻合口)') 
OR ((COALESCE(er.exam_findings_plain_text,
     '') || ' ' || COALESCE(er.exam_conclusion_plain_text,
     '')) ~ '(气道|支气管|气管|吻合口)[^。；]{0,
    12}(狭窄|软化|裂开|缺血|坏死)') 
OR ((COALESCE(er.exam_findings_plain_text,
     '') || ' ' || COALESCE(er.exam_conclusion_plain_text,
     '')) ~ '(狭窄|软化|裂开|缺血|坏死)[^。；]{0,
    12}(气道|支气管|气管|吻合口)')) 
AND COALESCE(COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at),
     COALESCE(er.report_at,
     er.created_at)) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '180 days' 
THEN COALESCE(COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at),
     COALESCE(er.report_at,
     er.created_at)) 
END) AS AIRWAY_ANAS_COMP_AT,
CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(copd|慢阻肺|ild|间质性肺|cf|囊性纤维化|pah|肺动脉高压|肺气肿|绝对适应证|支气管扩张)' 
OR UPPER(COALESCE(dx.diagnosis_no,
     '') || ' ' || COALESCE(dx.diagnosis_desc,
     '')) ~ '(J44|J84|J47|I27|E88)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ABS_INDICATION_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '热缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC) <= 1 
OR LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '热缺血[^0-9]{0,
    8}1[ ]*(分钟|min)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS WARM_ISCH_LE1MIN_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '冷缺血[^0-9]{0,
    8}([0-9]{1,
    3})') AS NUMERIC) <= 12 
OR LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '冷缺血[^0-9]{0,
    8}([0-9]|1[0-2])[ ]*(小时|h)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS COLD_ISCH_LE12H_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN CAST(substring(COALESCE(ec.inp_emr_content_plain_text,
     '') from '(?:异体|输血)[^0-9]{0,
    12}([0-9]{2,
    5})') AS NUMERIC) <= 1000 
OR LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '未输血|无输血' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ALLO_BLD_LE1L_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(二次开胸|再开胸)' 
AND COALESCE(ec.modified_at,
     es.modified_at,
     es.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '30 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS REOPEN_CHEST_1M_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') !~ '(首页|同意书|知情|告知|表单|评估|护理记录|申请单)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(细菌|血流感染|肺部感染|支气管感染)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(未见|未发现|未提示|未检出|排除|阴性|不支持|无明显|无)[^。；]{0,
    12}(细菌|感染|真菌|病毒)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(细菌|感染|真菌|病毒)[^。；]{0,
    10}(阴性|未见|未发现|排除)' 
AND COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '90 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS BACT_INF_3M_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') !~ '(首页|同意书|知情|告知|表单|评估|护理记录|申请单)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(真菌|曲霉|念珠菌)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(未见|未发现|未提示|未检出|排除|阴性|不支持|无明显|无)[^。；]{0,
    12}(细菌|感染|真菌|病毒)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(细菌|感染|真菌|病毒)[^。；]{0,
    10}(阴性|未见|未发现|排除)' 
AND COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '90 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS FUNG_INF_3M_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') !~ '(首页|同意书|知情|告知|表单|评估|护理记录|申请单)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(病毒|cmv|巨细胞)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(未见|未发现|未提示|未检出|排除|阴性|不支持|无明显|无)[^。；]{0,
    12}(细菌|感染|真菌|病毒)' 
AND LOWER(COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(细菌|感染|真菌|病毒)[^。；]{0,
    10}(阴性|未见|未发现|排除)' 
AND COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '90 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS VIR_INF_3M_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN (((COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(气道|支气管|气管|吻合口)[^。；]{0,
    12}(狭窄|软化|裂开|缺血|坏死)') 
OR ((COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(狭窄|软化|裂开|缺血|坏死)[^。；]{0,
    12}(气道|支气管|气管|吻合口)') 
OR ((COALESCE(er.exam_findings_plain_text,
     '') || ' ' || COALESCE(er.exam_conclusion_plain_text,
     '')) ~ '(气道|支气管|气管|吻合口)[^。；]{0,
    12}(狭窄|软化|裂开|缺血|坏死)') 
OR ((COALESCE(er.exam_findings_plain_text,
     '') || ' ' || COALESCE(er.exam_conclusion_plain_text,
     '')) ~ '(狭窄|软化|裂开|缺血|坏死)[^。；]{0,
    12}(气道|支气管|气管|吻合口)')) 
AND COALESCE(COALESCE(es.emr_set_author_at,
     es.emr_set_submit_at,
     es.inp_emr_set_created_at,
     ec.created_at),
     COALESCE(er.report_at,
     er.created_at)) BETWEEN s.SURG_END_AT 
AND s.SURG_END_AT + INTERVAL '180 days' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS AIRWAY_ANAS_COMP_6M_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') !~ '(首页|表单|同意书|知情)' 
AND (COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) ~ '(术后诊断|病理诊断|出院诊断|临床诊断)[^。；]{0,
    20}(相符|符合|一致)' 
AND (COALESCE(es.inp_emr_set_title,
     '') || ' ' || COALESCE(ec.inp_emr_content_plain_text,
     '')) !~ '(不符合|不相符|不一致)' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS DIAG_MATCH_FLAG
FROM tmp.tmp_lutx_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_lutx_qctag_surg_rpt_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id 
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id 
AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN ods_wn_ris.exam_task et
ON ie.encounter_id = et.exam_encounter_id 
AND ie.hospital_soid = et.hospital_soid
LEFT JOIN ods_wn_ris.exam_report er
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
DROP TABLE IF EXISTS tmp.tmp_lutx_qctag_surg_rpt_99_final;
CREATE TABLE tmp.tmp_lutx_qctag_surg_rpt_99_final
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
LUTX_SURGERY_FLAG varchar(8),
ADM_DISEASE_CODE varchar(64),
ADM_DISEASE_NO varchar(64),
ADM_DISEASE_NAME varchar(128),
PATHOL_DX_CODE varchar(64),
PATHOL_DX_NO varchar(64),
PATHOL_DX_NAME varchar(128),
WARM_ISCH_MINS numeric(9,
    2),
COLD_ISCH_HOURS numeric(9,
    2),
INTRAOP_ALLO_BLOOD_ML numeric(9,
    2),
REOPEN_CHEST_AT TIMESTAMP,
BACT_INF_AT TIMESTAMP,
FUNG_INF_AT TIMESTAMP,
VIR_INF_AT TIMESTAMP,
AIRWAY_ANAS_COMP_AT TIMESTAMP,
ABS_INDICATION_FLAG varchar(8),
WARM_ISCH_LE1MIN_FLAG varchar(8),
COLD_ISCH_LE12H_FLAG varchar(8),
ALLO_BLD_LE1L_FLAG varchar(8),
REOPEN_CHEST_1M_FLAG varchar(8),
BACT_INF_3M_FLAG varchar(8),
FUNG_INF_3M_FLAG varchar(8),
VIR_INF_3M_FLAG varchar(8),
AIRWAY_ANAS_COMP_6M_FLAG varchar(8),
DIAG_MATCH_FLAG varchar(8),
DISCHARGE_OUTCOME_CODE varchar(64),
DISCHARGE_OUTCOME_NO varchar(64),
DISCHARGE_OUTCOME_NAME varchar(128),
DISCH_DEATH_FLAG varchar(8),
DEATH_AT TIMESTAMP,
UPLOAD_FLAG varchar(8),
UPLOAD_RECV_ORG varchar(128),
UPLOAD_AT TIMESTAMP,
UPLOAD_RPT_ID varchar(64),
DATA_COMPL_SCORE numeric(9,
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
INSERT INTO tmp.tmp_lutx_qctag_surg_rpt_99_final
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
LUTX_SURGERY_FLAG,
ADM_DISEASE_CODE,
ADM_DISEASE_NO,
ADM_DISEASE_NAME,
PATHOL_DX_CODE,
PATHOL_DX_NO,
PATHOL_DX_NAME,
WARM_ISCH_MINS,
COLD_ISCH_HOURS,
INTRAOP_ALLO_BLOOD_ML,
REOPEN_CHEST_AT,
BACT_INF_AT,
FUNG_INF_AT,
VIR_INF_AT,
AIRWAY_ANAS_COMP_AT,
ABS_INDICATION_FLAG,
WARM_ISCH_LE1MIN_FLAG,
COLD_ISCH_LE12H_FLAG,
ALLO_BLD_LE1L_FLAG,
REOPEN_CHEST_1M_FLAG,
BACT_INF_3M_FLAG,
FUNG_INF_3M_FLAG,
VIR_INF_3M_FLAG,
AIRWAY_ANAS_COMP_6M_FLAG,
DIAG_MATCH_FLAG,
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
s.LUTX_SURGERY_FLAG AS LUTX_SURGERY_FLAG,
     -- 肺脏移植手术标志
emr.ADM_DISEASE_NO AS ADM_DISEASE_CODE,
     -- 入院疾病代码
emr.ADM_DISEASE_NO AS ADM_DISEASE_NO,
     -- 入院疾病编号
emr.ADM_DISEASE_NAME AS ADM_DISEASE_NAME,
     -- 入院疾病名称
emr.PATHOL_DX_NO AS PATHOL_DX_CODE,
     -- 病理诊断代码
emr.PATHOL_DX_NO AS PATHOL_DX_NO,
     -- 病理诊断编号
emr.PATHOL_DX_NAME AS PATHOL_DX_NAME,
     -- 病理诊断名称
emr.WARM_ISCH_MINS AS WARM_ISCH_MINS,
     -- 热缺血时间（分钟）
emr.COLD_ISCH_HOURS AS COLD_ISCH_HOURS,
     -- 冷缺血时间（小时）
emr.INTRAOP_ALLO_BLOOD_ML AS INTRAOP_ALLO_BLOOD_ML,
     -- 术中异体输血量（ml）
emr.REOPEN_CHEST_AT AS REOPEN_CHEST_AT,
     -- 二次开胸时间
emr.BACT_INF_AT AS BACT_INF_AT,
     -- 细菌感染时间
emr.FUNG_INF_AT AS FUNG_INF_AT,
     -- 真菌感染时间
emr.VIR_INF_AT AS VIR_INF_AT,
     -- 病毒感染时间
emr.AIRWAY_ANAS_COMP_AT AS AIRWAY_ANAS_COMP_AT,
     -- 气道吻合口并发症时间
emr.ABS_INDICATION_FLAG AS ABS_INDICATION_FLAG,
     -- 绝对适应证标志
emr.WARM_ISCH_LE1MIN_FLAG AS WARM_ISCH_LE1MIN_FLAG,
     -- 热缺血≤1分钟标志
emr.COLD_ISCH_LE12H_FLAG AS COLD_ISCH_LE12H_FLAG,
     -- 冷缺血≤12小时标志
emr.ALLO_BLD_LE1L_FLAG AS ALLO_BLD_LE1L_FLAG,
     -- 术中异体输血≤1000ml标志
emr.REOPEN_CHEST_1M_FLAG AS REOPEN_CHEST_1M_FLAG,
     -- 术后1个月内二次开胸标志
emr.BACT_INF_3M_FLAG AS BACT_INF_3M_FLAG,
     -- 术后3个月内细菌感染标志
emr.FUNG_INF_3M_FLAG AS FUNG_INF_3M_FLAG,
     -- 术后3个月内真菌感染标志
emr.VIR_INF_3M_FLAG AS VIR_INF_3M_FLAG,
     -- 术后3个月内病毒感染标志
emr.AIRWAY_ANAS_COMP_6M_FLAG AS AIRWAY_ANAS_COMP_6M_FLAG,
     -- 术后6个月内气道吻合口并发症标志
emr.DIAG_MATCH_FLAG AS DIAG_MATCH_FLAG,
     -- 诊断符合标志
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
THEN ie.discharged_from_hospital_at 
END AS DEATH_AT,
     -- 死亡时间
'98176' AS UPLOAD_FLAG,
     -- 上报标志
CAST('LUTX_REG' AS VARCHAR) AS UPLOAD_RECV_ORG,
     -- 上报接收机构
ie.discharged_from_hospital_at AS UPLOAD_AT,
     -- 上报时间
s.SURG_EXEC_ID AS UPLOAD_RPT_ID,
     -- 上报报告ID
CAST(0 AS NUMERIC) AS DATA_COMPL_SCORE,
     -- 数据完整度得分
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
FROM tmp.tmp_lutx_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.source_encounter_id = ie.encounter_id 
AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN tmp.tmp_lutx_qctag_surg_rpt_01_surg s
ON m.ENCOUNTER_ID = s.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = s.HOSP_SCOPE_SOID 
AND m.SYS_SOID = s.SYS_SOID
LEFT JOIN tmp.tmp_lutx_qctag_surg_rpt_01_pdx pdx
ON m.ENCOUNTER_ID = pdx.ENCOUNTER_ID 
AND m.HOSP_SCOPE_SOID = pdx.HOSP_SCOPE_SOID 
AND m.SYS_SOID = pdx.SYS_SOID
LEFT JOIN tmp.tmp_lutx_qctag_surg_rpt_01_emr emr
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
AND s.LUTX_SURGERY_FLAG = '98175'
ORDER BY
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     MODIFIED_AT DESC NULLS LAST
;
DELETE 
FROM public.LUTX_QCTAG_SURG_RPT t
USING tmp.tmp_lutx_qctag_surg_rpt_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.LUTX_QCTAG_SURG_RPT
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
LUTX_SURGERY_FLAG,
     -- 肺脏移植手术标志
ADM_DISEASE_CODE,
     -- 入院疾病代码
ADM_DISEASE_NO,
     -- 入院疾病编号
ADM_DISEASE_NAME,
     -- 入院疾病名称
PATHOL_DX_CODE,
     -- 病理诊断代码
PATHOL_DX_NO,
     -- 病理诊断编号
PATHOL_DX_NAME,
     -- 病理诊断名称
WARM_ISCH_MINS,
     -- 热缺血时间（分钟）
COLD_ISCH_HOURS,
     -- 冷缺血时间（小时）
INTRAOP_ALLO_BLOOD_ML,
     -- 术中异体输血量（ml）
REOPEN_CHEST_AT,
     -- 二次开胸时间
BACT_INF_AT,
     -- 细菌感染时间
FUNG_INF_AT,
     -- 真菌感染时间
VIR_INF_AT,
     -- 病毒感染时间
AIRWAY_ANAS_COMP_AT,
     -- 气道吻合口并发症时间
ABS_INDICATION_FLAG,
     -- 绝对适应证标志
WARM_ISCH_LE1MIN_FLAG,
     -- 热缺血≤1分钟标志
COLD_ISCH_LE12H_FLAG,
     -- 冷缺血≤12小时标志
ALLO_BLD_LE1L_FLAG,
     -- 术中异体输血≤1000ml标志
REOPEN_CHEST_1M_FLAG,
     -- 术后1个月内二次开胸标志
BACT_INF_3M_FLAG,
     -- 术后3个月内细菌感染标志
FUNG_INF_3M_FLAG,
     -- 术后3个月内真菌感染标志
VIR_INF_3M_FLAG,
     -- 术后3个月内病毒感染标志
AIRWAY_ANAS_COMP_6M_FLAG,
     -- 术后6个月内气道吻合口并发症标志
DIAG_MATCH_FLAG,
     -- 诊断符合标志
DISCHARGE_OUTCOME_CODE,
     -- 出院方式代码
DISCHARGE_OUTCOME_NO,
     -- 出院方式编号
DISCHARGE_OUTCOME_NAME,
     -- 出院方式名称
DISCH_DEATH_FLAG,
     -- 出院死亡标志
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
f.LUTX_SURGERY_FLAG AS LUTX_SURGERY_FLAG,
     -- 肺脏移植手术标志
f.ADM_DISEASE_CODE AS ADM_DISEASE_CODE,
     -- 入院疾病代码
f.ADM_DISEASE_NO AS ADM_DISEASE_NO,
     -- 入院疾病编号
f.ADM_DISEASE_NAME AS ADM_DISEASE_NAME,
     -- 入院疾病名称
f.PATHOL_DX_CODE AS PATHOL_DX_CODE,
     -- 病理诊断代码
f.PATHOL_DX_NO AS PATHOL_DX_NO,
     -- 病理诊断编号
f.PATHOL_DX_NAME AS PATHOL_DX_NAME,
     -- 病理诊断名称
f.WARM_ISCH_MINS AS WARM_ISCH_MINS,
     -- 热缺血时间（分钟）
f.COLD_ISCH_HOURS AS COLD_ISCH_HOURS,
     -- 冷缺血时间（小时）
f.INTRAOP_ALLO_BLOOD_ML AS INTRAOP_ALLO_BLOOD_ML,
     -- 术中异体输血量（ml）
f.REOPEN_CHEST_AT AS REOPEN_CHEST_AT,
     -- 二次开胸时间
f.BACT_INF_AT AS BACT_INF_AT,
     -- 细菌感染时间
f.FUNG_INF_AT AS FUNG_INF_AT,
     -- 真菌感染时间
f.VIR_INF_AT AS VIR_INF_AT,
     -- 病毒感染时间
f.AIRWAY_ANAS_COMP_AT AS AIRWAY_ANAS_COMP_AT,
     -- 气道吻合口并发症时间
f.ABS_INDICATION_FLAG AS ABS_INDICATION_FLAG,
     -- 绝对适应证标志
f.WARM_ISCH_LE1MIN_FLAG AS WARM_ISCH_LE1MIN_FLAG,
     -- 热缺血≤1分钟标志
f.COLD_ISCH_LE12H_FLAG AS COLD_ISCH_LE12H_FLAG,
     -- 冷缺血≤12小时标志
f.ALLO_BLD_LE1L_FLAG AS ALLO_BLD_LE1L_FLAG,
     -- 术中异体输血≤1000ml标志
f.REOPEN_CHEST_1M_FLAG AS REOPEN_CHEST_1M_FLAG,
     -- 术后1个月内二次开胸标志
f.BACT_INF_3M_FLAG AS BACT_INF_3M_FLAG,
     -- 术后3个月内细菌感染标志
f.FUNG_INF_3M_FLAG AS FUNG_INF_3M_FLAG,
     -- 术后3个月内真菌感染标志
f.VIR_INF_3M_FLAG AS VIR_INF_3M_FLAG,
     -- 术后3个月内病毒感染标志
f.AIRWAY_ANAS_COMP_6M_FLAG AS AIRWAY_ANAS_COMP_6M_FLAG,
     -- 术后6个月内气道吻合口并发症标志
f.DIAG_MATCH_FLAG AS DIAG_MATCH_FLAG,
     -- 诊断符合标志
f.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE,
     -- 出院方式代码
f.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO,
     -- 出院方式编号
f.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME,
     -- 出院方式名称
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
     -- 出院死亡标志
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
FROM tmp.tmp_lutx_qctag_surg_rpt_99_final f
;
```

