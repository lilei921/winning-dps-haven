# 作业: 造血干细胞移植_60 - SQL脚本

共 2 个子作业

## 子作业 1 (job503587120922224642 - HSCT_QCTAG_FOLLOWUP_60)

目标表：PUBLIC.HSCT_QCTAG_FOLLOWUP


```sql
-- 修订版（2026-11-10）：修复 H01——无随访记录时不再用「移植日+1年」补 FOLLOWUP_AT 并借此把
-- 满一年随访期标志置"是"；实际随访日期保留缺失，满 1 年随访期改按观察终点（运行时当天）单独判定。
-- 补丁（2026-11-11）：①01_base DEATH_AT 笔误修复（原非死亡病例也填出院时间，现仅死亡转归填写）；
-- ②02_visit_all 复发/OS/DFS 判定对齐第6项三层判据决议——文本池改四字段拼接（去 value1-3 备用字段），
-- 复发加否定排除（「未见复发」不再误判为复发），死亡排除词表对齐粒子第8项决议（「无死亡」不再误排除）。
-- ============================================================
-- HSCT_QCTAG_FOLLOWUP 抽取脚本
-- 数据源: HDW ods schema 原始业务镜像表
-- 目标表: HDW public.HSCT_QCTAG_FOLLOWUP
-- 说明: 参考 RAD_IMPL_QCTAG_FU_PLAN 与 REN_QCTAG_FU_IGA 的随访记录形态，本表不套用随访规则约束，不使用旧随访表。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_main;
CREATE TABLE tmp.tmp_hsct_qctag_followup_main
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_SRC numeric,
HOSPITAL_SOID varchar(64),
HOSPITAL_SOID_SRC numeric,
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_hsct_qctag_followup_main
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
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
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
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
NULL::numeric AS actual_inpat_days,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
NULL::numeric AS encounter_type_code,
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
op.lake_modified_at AS modified_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag
FROM ods_wn_sm.th_busi_operation_info op
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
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
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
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
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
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
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
INNER JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ir.person_id
INNER JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
WHERE sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_hsct_qctag_followup_main_key
ON tmp.tmp_hsct_qctag_followup_main (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_01_base;
CREATE TABLE tmp.tmp_hsct_qctag_followup_01_base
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
HOSPITAL_STAY_DAYS numeric(9,
    2),
DISCH_OCC_BED_DAYS numeric(9,
    2),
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
INSERT INTO tmp.tmp_hsct_qctag_followup_01_base
(
ENCOUNTER_ID,
     ENCOUNTER_ID_SRC,
     ENCOUNTER_TYPE_CODE,
     ENCOUNTER_TYPE_NO,
     ENCOUNTER_TYPE_NAME,
PERSON_ID,
     PERSON_ID_SRC,
     FULL_NAME,
     BIRTH_DATE,
     GENDER_CODE,
     GENDER_NO,
     GENDER_NAME,
TRANSPLANT_AT,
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
     SURG_EXEC_ID,
SURGERY_FLAG,
     AHSCT_SURGERY_FLAG,
     HOSPITAL_STAY_DAYS,
     DISCH_OCC_BED_DAYS,
DISCHARGE_OUTCOME_CODE,
     DISCHARGE_OUTCOME_NO,
     DISCHARGE_OUTCOME_NAME,
     DISCH_DEATH_FLAG,
     DEATH_AT,
CURRENT_STATUS,
     HOSPITAL_AREA_ID,
     HOSPITAL_AREA_NO,
     HOSP_SCOPE_SOID,
     HOSPITAL_SOID,
HOSPITAL_SOID_SRC,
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
m.ENCOUNTER_ID,
m.ENCOUNTER_ID_SRC,
CAST(ie.encounter_type_code AS varchar) AS ENCOUNTER_TYPE_CODE,
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(ir.person_id,
     ie.person_id) AS varchar) AS PERSON_ID,
COALESCE(ir.person_id,
     ie.person_id) AS PERSON_ID_SRC,
CAST(COALESCE(ir.full_name,
     ie.full_name) AS varchar) AS FULL_NAME,
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS date) AS BIRTH_DATE,
CAST(ie.gender_code AS varchar) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
sx.surgery_start_at AS TRANSPLANT_AT,
ie.first_admitted_to_ward_at AS ADMIT_AT,
CAST(COALESCE(ie.adm_dept_id,
     ie.current_dept_id) AS varchar) AS ADMIT_DEPT_ID,
COALESCE(adm_org.org_no,
     ie.current_dept_no) AS ADMIT_DEPT_NO,
COALESCE(adm_org.org_name,
     ie.current_dept_name) AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS varchar) AS DISCH_DEPT_ID,
COALESCE(cur_org.org_no,
     ie.current_dept_no) AS DISCH_DEPT_NO,
COALESCE(cur_org.org_name,
     ie.current_dept_name) AS DISCH_DEPT_NAME,
CAST(sx.surgery_chief_id AS varchar) AS ATTENDING_DOCTOR_ID,
sx.surgery_chief_no AS ATTENDING_DOCTOR_NO,
sx.surgery_chief_name AS ATTENDING_DOCTOR_NAME,
dx.diagnosis_no AS PRIMARY_DIAG_NO,
dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
sx.surgery_start_at AS SURG_START_AT,
sx.surgery_end_at AS SURG_END_AT,
sx.surgery_no AS SURG_OPRT_CODE,
sx.surgery_no AS SURG_OPRT_NO,
sx.surgery_name AS SURG_OPRT_NAME,
CAST(sx.clibasic_surg_enc_info_id AS varchar) AS SURG_EXEC_ID,
CASE 
WHEN sx.clibasic_surg_enc_info_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
CASE
WHEN COALESCE(sx.surgery_name,
     '') ILIKE '%异基因造血干细胞移植%'
OR (COALESCE(sx.surgery_name,
     '') ILIKE '%造血干细胞%' 
AND COALESCE(sx.surgery_name,
     '') ILIKE '%移植%')
OR COALESCE(sx.surgery_name,
     '') ILIKE '%骨髓移植%'
THEN '98175' 
ELSE '98176'
END AS AHSCT_SURGERY_FLAG,
CAST(COALESCE(sx.actual_inpat_days,
     DATE_PART('day',
     ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at)) AS numeric(9,
    2)) AS HOSPITAL_STAY_DAYS,
CAST(COALESCE(sx.actual_inpat_days,
     DATE_PART('day',
     ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at),
     0) AS numeric(9,
    2)) AS DISCH_OCC_BED_DAYS,
CAST(ie.discharge_outcome_code AS varchar) AS DISCHARGE_OUTCOME_CODE,
dis_out_vs.value_no AS DISCHARGE_OUTCOME_NO,
dis_out_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
CASE 
WHEN dis_out_vs.value_desc ILIKE '%死亡%' 
THEN '98175' 
ELSE '98176' 
END AS DISCH_DEATH_FLAG,
-- 笔误修复（2026-11-11）：原两分支均取 discharged_from_hospital_at，非死亡病例误填死亡时间
CASE 
WHEN dis_out_vs.value_desc ILIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
END AS DEATH_AT,
'1' AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_ID,
hos.code AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID,
m.HOSPITAL_SOID,
m.HOSPITAL_SOID_SRC,
m.SYS_SOID,
0::smallint AS IS_DEL,
COALESCE(sx.created_at,
     ie.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
CLOCK_TIMESTAMP() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
TO_CHAR(COALESCE(sx.created_at,
     ie.created_at,
     CLOCK_TIMESTAMP()),
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_hsct_qctag_followup_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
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
CASE 
WHEN op.deptid ~ '^\d+(\.\d+)?$' 
THEN op.deptid::numeric 
ELSE NULL 
END AS current_dept_id,
CAST(op.deptid AS varchar) AS current_dept_no,
CAST(op.deptname AS varchar) AS current_dept_name,
NULL::numeric AS actual_inpat_days,
CAST(op.diagnosiscode AS varchar) AS diagnosis_no,
NULL::numeric AS encounter_type_code,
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
op.lake_modified_at AS modified_at,
op.lake_modified_at AS lake_modified_at,
COALESCE(op.lake_del_flag,
     0) AS lake_del_flag,
1::numeric AS surgery_flag
FROM ods_wn_sm.th_busi_operation_info op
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
;
CREATE INDEX idx_tmp_hsct_qctag_followup_01_base_key
ON tmp.tmp_hsct_qctag_followup_01_base (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_02_visit_all;
CREATE TABLE tmp.tmp_hsct_qctag_followup_02_visit_all
(
ENCOUNTER_ID varchar(64),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
FOLLOWUP_AT timestamp,
FOLLOWUP_ID varchar(128),
FOLLOWUP_TYPE_NO varchar(64),
FOLLOWUP_TYPE_NAME varchar(128),
DISEASE_STATUS_1Y_NO varchar(64),
DISEASE_STATUS_1Y_NAME varchar(128),
RELAPSE_FLAG varchar(8),
OS_1Y_FLAG varchar(8),
DFS_1Y_FLAG varchar(8),
RN bigint
);
INSERT INTO tmp.tmp_hsct_qctag_followup_02_visit_all
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
FOLLOWUP_AT,
FOLLOWUP_ID,
FOLLOWUP_TYPE_NO,
FOLLOWUP_TYPE_NAME,
DISEASE_STATUS_1Y_NO,
DISEASE_STATUS_1Y_NAME,
RELAPSE_FLAG,
OS_1Y_FLAG,
DFS_1Y_FLAG,
RN
)
SELECT
b.ENCOUNTER_ID,
b.SYS_SOID,
b.HOSP_SCOPE_SOID,
COALESCE(CAST(vr.visit_date AS timestamp),
     pp.actual_visit_date,
     CAST(pp.visit_date AS timestamp),
     b.DISCHARGE_AT) AS FOLLOWUP_AT,
COALESCE(vr.record_code,
     pp.plan_patient_code,
     b.ENCOUNTER_ID) AS FOLLOWUP_ID,
CAST(COALESCE(vr.visit_type,
     pp.visit_type,
     1) AS varchar) AS FOLLOWUP_TYPE_NO,
CASE
WHEN COALESCE(vr.visit_type,
     pp.visit_type,
     1) = 1 
THEN '科室随访'
WHEN COALESCE(vr.visit_type,
     pp.visit_type,
     1) = 2 
THEN '抽查随访'
ELSE '其他随访'
END AS FOLLOWUP_TYPE_NAME,
-- 2026-11-11 对齐复发三层判据决议（第6项）：文本池=随访记录备注+计划备注+异常处理意见+结案原因
-- （去除 value1-3 备用字段，与粒子侧 R03 一致）；复发判定加字段级否定排除——
-- 「未见复发/无复发/没有疾病进展」不再误判为复发（原 ILIKE '%复发%' 会把「未见复发」误杀）。
CASE
WHEN x.t ~ '(未|无|没有)见?(复发|疾病进展)|未复发' 
THEN '1'
WHEN x.t ~ '复发|疾病进展' 
THEN '2'
ELSE '0'
END AS DISEASE_STATUS_1Y_NO,
CASE
WHEN x.t ~ '(未|无|没有)见?(复发|疾病进展)|未复发' 
THEN '未复发'
WHEN x.t ~ '复发|疾病进展' 
THEN '复发'
ELSE '未记录'
END AS DISEASE_STATUS_1Y_NAME,
CASE
WHEN x.t ~ '复发|疾病进展'
AND x.t !~ '(未|无|没有)见?(复发|疾病进展)' 
THEN '98175'
ELSE '98176'
END AS RELAPSE_FLAG,
-- 死亡排除词表对齐粒子第8项决议：命中死亡词且无否定表述才排除（「无死亡/未死亡」不再误排除）
CASE
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1
AND NOT (x.t ~ '(死亡|去世|病故|身亡|离世)'
AND x.t !~ '(未|无|没有)死?亡|死亡风险|死亡例')
AND x.t !~ '失访'
THEN '98175' 
ELSE '98176'
END AS OS_1Y_FLAG,
CASE
WHEN COALESCE(vr.exec_status,
     pp.exec_status,
     0) = 1
AND x.t ~ '(未|无|没有)见?(复发|疾病进展)|未复发'
AND NOT (x.t ~ '(死亡|去世|病故|身亡|离世)'
AND x.t !~ '(未|无|没有)死?亡|死亡风险|死亡例')
AND x.t !~ '失访'
THEN '98175' 
ELSE '98176'
END AS DFS_1Y_FLAG,
ROW_NUMBER() OVER (
PARTITION BY b.ENCOUNTER_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID
ORDER BY COALESCE(CAST(vr.visit_date AS timestamp),
     pp.actual_visit_date,
     CAST(pp.visit_date AS timestamp),
     b.DISCHARGE_AT) DESC,
COALESCE(vr.record_code,
     pp.plan_patient_code,
     b.ENCOUNTER_ID) DESC
) AS RN
FROM tmp.tmp_hsct_qctag_followup_main m
INNER JOIN tmp.tmp_hsct_qctag_followup_01_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
AND m.SYS_SOID = b.SYS_SOID
AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = b.PERSON_ID_SRC
LEFT JOIN ods_sf.p_visit_record vr
ON vr.biz_code = pp.plan_patient_code
LEFT JOIN ods_sf.p_specialized_plan sp
ON pp.plan_code = sp.plan_code
CROSS 
JOIN LATERAL (
-- 随访文本池（2026-11-11）：四字段拼接，替代原 COALESCE 单字段取值
SELECT COALESCE(vr.remark,
     '') || ' ' || COALESCE(pp.remark,
     '') || ' '
|| COALESCE(pp.handle_suggestion,
     '') || ' ' || COALESCE(pp.close_reason,
     '') AS t
) x
WHERE
COALESCE(pp.lake_del_flag,
     0) = 0
AND COALESCE(vr.lake_del_flag,
     0) = 0
AND COALESCE(sp.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_hsct_qctag_followup_02_visit_all_key
ON tmp.tmp_hsct_qctag_followup_02_visit_all (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
     RN);
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_03_visit;
CREATE TABLE tmp.tmp_hsct_qctag_followup_03_visit
(
ENCOUNTER_ID varchar(64),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
FOLLOWUP_AT timestamp,
FOLLOWUP_ID varchar(128),
FOLLOWUP_TYPE_NO varchar(64),
FOLLOWUP_TYPE_NAME varchar(128),
DISEASE_STATUS_1Y_NO varchar(64),
DISEASE_STATUS_1Y_NAME varchar(128),
RELAPSE_FLAG varchar(8),
OS_1Y_FLAG varchar(8),
DFS_1Y_FLAG varchar(8)
);
INSERT INTO tmp.tmp_hsct_qctag_followup_03_visit
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
FOLLOWUP_AT,
FOLLOWUP_ID,
FOLLOWUP_TYPE_NO,
FOLLOWUP_TYPE_NAME,
DISEASE_STATUS_1Y_NO,
DISEASE_STATUS_1Y_NAME,
RELAPSE_FLAG,
OS_1Y_FLAG,
DFS_1Y_FLAG
)
SELECT
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
FOLLOWUP_AT,
FOLLOWUP_ID,
FOLLOWUP_TYPE_NO,
FOLLOWUP_TYPE_NAME,
DISEASE_STATUS_1Y_NO,
DISEASE_STATUS_1Y_NAME,
RELAPSE_FLAG,
OS_1Y_FLAG,
DFS_1Y_FLAG
FROM tmp.tmp_hsct_qctag_followup_02_visit_all
WHERE RN = 1
;
CREATE INDEX idx_tmp_hsct_qctag_followup_03_visit_key
ON tmp.tmp_hsct_qctag_followup_03_visit (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_final;
CREATE TABLE tmp.tmp_hsct_qctag_followup_final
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
AHSCT_SURGERY_FLAG varchar(8),
TRANSPLANT_AT timestamp,
DISCHARGE_AT timestamp,
FOLLOWUP_AT timestamp,
FOLLOWUP_ID varchar(128),
FU_WINDOW_1Y_FLAG varchar(8),
FOLLOWUP_TYPE_NO varchar(64),
FOLLOWUP_TYPE_NAME varchar(128),
DISEASE_STATUS_1Y_NO varchar(64),
DISEASE_STATUS_1Y_NAME varchar(128),
RELAPSE_FLAG varchar(8),
OS_1Y_FLAG varchar(8),
DFS_1Y_FLAG varchar(8),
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
INSERT INTO tmp.tmp_hsct_qctag_followup_final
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
     AHSCT_SURGERY_FLAG,
     TRANSPLANT_AT,
     DISCHARGE_AT,
     FOLLOWUP_AT,
     FOLLOWUP_ID,
     FU_WINDOW_1Y_FLAG,
     FOLLOWUP_TYPE_NO,
     FOLLOWUP_TYPE_NAME,
     DISEASE_STATUS_1Y_NO,
     DISEASE_STATUS_1Y_NAME,
     RELAPSE_FLAG,
     OS_1Y_FLAG,
     DFS_1Y_FLAG,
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
b.AHSCT_SURGERY_FLAG,
b.TRANSPLANT_AT,
b.DISCHARGE_AT,
-- H01 修复：无实际随访记录时保留 NULL，不再用「移植日+1年」补出虚假随访日期
v.FOLLOWUP_AT AS FOLLOWUP_AT,
COALESCE(v.FOLLOWUP_ID,
     b.HOSP_SCOPE_SOID || '_' || b.ENCOUNTER_ID || '_' || b.PERSON_ID) AS FOLLOWUP_ID,
-- H01 修复：满 1 年随访期按观察终点（运行时当天）单独判定，
-- 不依赖补出的 FOLLOWUP_AT 证明随访发生
CASE
WHEN b.TRANSPLANT_AT IS NOT NULL
AND b.TRANSPLANT_AT + INTERVAL '1 year' <= CAST(CURRENT_DATE AS timestamp)
THEN '98175' 
ELSE '98176'
END AS FU_WINDOW_1Y_FLAG,
COALESCE(v.FOLLOWUP_TYPE_NO,
     '1') AS FOLLOWUP_TYPE_NO,
COALESCE(v.FOLLOWUP_TYPE_NAME,
     '科室随访') AS FOLLOWUP_TYPE_NAME,
COALESCE(v.DISEASE_STATUS_1Y_NO,
     '0') AS DISEASE_STATUS_1Y_NO,
COALESCE(v.DISEASE_STATUS_1Y_NAME,
     '未记录') AS DISEASE_STATUS_1Y_NAME,
COALESCE(v.RELAPSE_FLAG,
     '98176') AS RELAPSE_FLAG,
COALESCE(v.OS_1Y_FLAG,
     '98176') AS OS_1Y_FLAG,
COALESCE(v.DFS_1Y_FLAG,
     '98176') AS DFS_1Y_FLAG,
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
FROM tmp.tmp_hsct_qctag_followup_01_base b
LEFT JOIN tmp.tmp_hsct_qctag_followup_03_visit v
ON b.ENCOUNTER_ID = v.ENCOUNTER_ID
AND b.SYS_SOID = v.SYS_SOID
AND b.HOSP_SCOPE_SOID = v.HOSP_SCOPE_SOID
WHERE b.AHSCT_SURGERY_FLAG = '98175'
;
DELETE 
FROM public.HSCT_QCTAG_FOLLOWUP t
USING tmp.tmp_hsct_qctag_followup_main m
WHERE t.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND t.SYS_SOID = m.SYS_SOID 
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;
INSERT INTO public.HSCT_QCTAG_FOLLOWUP
(
ENCOUNTER_ID,
     -- 就诊标识
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 个人信息标识
FULL_NAME,
     -- 姓名
BIRTH_DATE,
     -- 出生日期
GENDER_CODE,
     -- 性别代码
GENDER_NO,
     -- 性别编码
GENDER_NAME,
     -- 性别名称
AHSCT_SURGERY_FLAG,
     -- 异基因造血干细胞移植手术标志
TRANSPLANT_AT,
     -- 移植日期
DISCHARGE_AT,
     -- 出院时间
FOLLOWUP_AT,
     -- 随访时间
FOLLOWUP_ID,
     -- 随访记录标识
FU_WINDOW_1Y_FLAG,
     -- 术后满1年随访期标志
FOLLOWUP_TYPE_NO,
     -- 随访类型编码
FOLLOWUP_TYPE_NAME,
     -- 随访类型名称
DISEASE_STATUS_1Y_NO,
     -- 1年疾病状态编码
DISEASE_STATUS_1Y_NAME,
     -- 1年疾病状态名称
RELAPSE_FLAG,
     -- 原发病复发标志
OS_1Y_FLAG,
     -- 1年随访存活标志
DFS_1Y_FLAG,
     -- 1年随访无病存活标志
CURRENT_STATUS,
     -- 当前记录状态
HOSPITAL_AREA_ID,
     -- 院区标识
HOSPITAL_AREA_NO,
     -- 院区编码
HOSP_SCOPE_SOID,
     -- 医疗机构SOID
HOSPITAL_SOID,
     -- 医院SOID
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 逻辑删除
CREATED_AT,
     -- 创建日期时间
MODIFIED_AT,
     -- 最后修改日期时间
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
LOCAL_TABLE_CREATED_AT -- 本地入库时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
     -- 异基因造血干细胞移植手术标志
f.TRANSPLANT_AT AS TRANSPLANT_AT,
     -- 移植日期
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.FOLLOWUP_AT AS FOLLOWUP_AT,
     -- 随访时间
f.FOLLOWUP_ID AS FOLLOWUP_ID,
     -- 随访记录标识
f.FU_WINDOW_1Y_FLAG AS FU_WINDOW_1Y_FLAG,
     -- 术后满1年随访期标志
f.FOLLOWUP_TYPE_NO AS FOLLOWUP_TYPE_NO,
     -- 随访类型编码
f.FOLLOWUP_TYPE_NAME AS FOLLOWUP_TYPE_NAME,
     -- 随访类型名称
f.DISEASE_STATUS_1Y_NO AS DISEASE_STATUS_1Y_NO,
     -- 1年疾病状态编码
f.DISEASE_STATUS_1Y_NAME AS DISEASE_STATUS_1Y_NAME,
     -- 1年疾病状态名称
f.RELAPSE_FLAG AS RELAPSE_FLAG,
     -- 原发病复发标志
f.OS_1Y_FLAG AS OS_1Y_FLAG,
     -- 1年随访存活标志
f.DFS_1Y_FLAG AS DFS_1Y_FLAG,
     -- 1年随访无病存活标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入库时间
FROM tmp.tmp_hsct_qctag_followup_final f
;
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_main;
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_01_base;
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_02_visit_all;
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_03_visit;
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_followup_final;
```

## 子作业 2 (job503587455929673731 - HSCT_QCTAG_SURG_RPT_60)

目标表：PUBLIC.HSCT_QCTAG_SURG_RPT


```sql
-- group: QC-异基因造血干细胞移植技术
-- job_id: 503587455929673731
-- job_name: HSCT_QCTAG_SURG_RPT_60
-- job_update_time: 2026-06-29 10:22:22
-- exported_at: 2026-07-07T10:28:04
-- ============================================================
-- HSCT_QCTAG_SURG_RPT 抽取脚本
-- 数据源: HDW ods schema 原始业务镜像表
-- 目标表: HDW public.HSCT_QCTAG_SURG_RPT
-- 说明: 使用 INPATIENT_ENCOUNTER / INPATIENT_RECORD / INP_PATIENT_ENC_DIAGNOSIS / CLIBASIC_SURG_ENC_INFO，
--       以及病案首页表 INP_EMR_MAHP_DIAG（诊断）/ INP_EMR_MAHP_SURGERY（手术、手术并发症）；
--       并发症类指标（GVHD）取病案，移植手术结束时间（100 天窗口锚点）取病案首页手术记录的 SURGERY_END_AT。
--       住院天数、住院总费用、住院药品费用（指标8/9/10）统一取病案首页 MAHP_DMTS_MAIN + MAHP_DMTS_COST。
--       HDW 结果表列结构维持原版 74 列不变（不允许在 HDW 层加字段）：DISCH_PAT_FLAG 与
--       OS_FOLLOWUP_1Y_FLAG / OS_1Y_SURVIVE_FLAG / DFS_1Y_SURVIVE_FLAG 仅在 tmp 中间层计算承载，
--       不写入 public 结果表；指标6/7 结果由 public.HSCT_QCTAG_FOLLOWUP 的 OS_1Y_FLAG / DFS_1Y_FLAG 承载。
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
UNION
-- 病案首页手术变更触发：MAHP_DMTS_ICD_OPERATION 手术新增/修改（如补录 41.05/41.08 编码）时重算该就诊。
-- 备注：病案首页表在镜像层无 lake_modified_at，按 MODIFIED_AT 做增量触发。
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_OPERATION op0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(op0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(op0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE op0.MODIFIED_AT >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(CAST(op0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
-- 病案首页诊断变更触发：GVHD 诊断按 MAHP_DMTS_ICD_DIAGNOSIS 取数，诊断新增/修改时重算该就诊。
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx0
INNER JOIN ods_win60.MAHP_DMTS_MAIN a0
ON CAST(dx0.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(dx0.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE dx0.MODIFIED_AT >= ${QCTAG_INCREMENT_TIME}
AND COALESCE(CAST(dx0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
UNION
-- 到期回扫（闹钟，2026-11-11 口径确认）：移植出院满 1 年落在近 7 天内的病案就诊，
-- 即使无任何源数据变更也重新纳入计算，刷新 OS_FOLLOWUP_1Y_FLAG / OS_1Y_SURVIVE_FLAG /
-- DFS_1Y_SURVIVE_FLAG 等随观察终点（CURRENT_DATE）变化的标志，避免"满 1 年后无人重算、标志沉底"。
-- 覆盖性说明：移植锚点 TX_ANCHOR ∈ [入院,
     出院]，成熟点 = 锚点 + 365 天 ≤ 出院日 + 365 天，
-- 故按病案首页出院日期满 1 年滚动扫描（每日滑窗，每行至少在到期当周被扫到一次）可覆盖全部到期病例；
-- 锚点早于出院日的病例到期更早，正常按日跑数时已在更早的窗口被本分支扫到（重算幂等，无副作用）。
SELECT DISTINCT
CAST(ie.encounter_id AS varchar) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_SRC,
hos.id AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
org.id AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.MAHP_DMTS_MAIN a0
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION opo
ON CAST(opo.MAHP_DMTS_ID AS varchar) = CAST(a0.MAHP_DMTS_ID AS varchar)
AND CAST(opo.HOSPITAL_SOID AS varchar) = CAST(a0.HOSPITAL_SOID AS varchar)
AND UPPER(REPLACE(CAST(opo.OPERATION_NO AS varchar),
     '.',
     '')) SIMILAR TO '410[23568]%'
INNER JOIN ods_win60.inpatient_encounter ie
ON a0.ENCOUNTER_ID = ie.encounter_id
AND a0.HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS varchar) = hos.code
AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS varchar) = org.code
AND org.is_del='0'
WHERE COALESCE(CAST(a0.IS_DEL AS varchar),
     '0') = '0'
AND COALESCE(CAST(opo.IS_DEL AS varchar),
     '0') = '0'
AND a0.DISCHARGED_DATE IS NOT NULL
AND CAST(a0.DISCHARGED_DATE AS date) BETWEEN CAST(CURRENT_DATE - 372 AS date) 
AND CAST(CURRENT_DATE - 365 AS date)
;
CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_main_key
ON tmp.tmp_hsct_qctag_surg_rpt_main (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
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
DIAG_TOTAL_CNT integer,
INDICATION_MATCH_FLAG varchar(8),
INDICATION_TYPE_NAME varchar(128),
INDICATION_DIAG_NO varchar(64),
INDICATION_DIAG_NAME varchar(256),
SURG_START_AT timestamp,
SURG_END_AT timestamp,
SURG_OPRT_CODE varchar(64),
SURG_OPRT_NO varchar(128),
SURG_OPRT_NAME varchar(256),
SURG_EXEC_ID varchar(64),
SURGERY_FLAG varchar(8),
AHSCT_SURGERY_FLAG varchar(8),
MIXED_TRANSPLANT_FLAG varchar(8),
DISCH_PAT_FLAG varchar(8),
HOSPITAL_STAY_DAYS numeric(9,
    2),
DISCH_OCC_BED_DAYS numeric(9,
    2),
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
ENCOUNTER_ID,
     ENCOUNTER_ID_SRC,
     ENCOUNTER_TYPE_CODE,
     ENCOUNTER_TYPE_NO,
     ENCOUNTER_TYPE_NAME,
PERSON_ID,
     PERSON_ID_SRC,
     FULL_NAME,
     BIRTH_DATE,
     GENDER_CODE,
     GENDER_NO,
     GENDER_NAME,
TRANSPLANT_AT,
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
DIAG_TOTAL_CNT,
     INDICATION_MATCH_FLAG,
     INDICATION_TYPE_NAME,
     INDICATION_DIAG_NO,
     INDICATION_DIAG_NAME,
SURG_START_AT,
     SURG_END_AT,
SURG_OPRT_CODE,
     SURG_OPRT_NO,
     SURG_OPRT_NAME,
     SURG_EXEC_ID,
SURGERY_FLAG,
     AHSCT_SURGERY_FLAG,
     MIXED_TRANSPLANT_FLAG,
     DISCH_PAT_FLAG,
     HOSPITAL_STAY_DAYS,
     DISCH_OCC_BED_DAYS,
DISCHARGE_OUTCOME_CODE,
     DISCHARGE_OUTCOME_NO,
     DISCHARGE_OUTCOME_NAME,
     DISCH_DEATH_FLAG,
     DEATH_AT,
CURRENT_STATUS,
     HOSPITAL_AREA_ID,
     HOSPITAL_AREA_NO,
     HOSP_SCOPE_SOID,
     HOSPITAL_SOID,
HOSPITAL_SOID_SRC,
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
m.ENCOUNTER_ID,
m.ENCOUNTER_ID_SRC,
CAST(ie.encounter_type_code AS varchar) AS ENCOUNTER_TYPE_CODE,
enc_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(ir.person_id,
     ie.person_id) AS varchar) AS PERSON_ID,
COALESCE(ir.person_id,
     ie.person_id) AS PERSON_ID_SRC,
CAST(COALESCE(ir.full_name,
     ie.full_name) AS varchar) AS FULL_NAME,
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS date) AS BIRTH_DATE,
CAST(ie.gender_code AS varchar) AS GENDER_CODE,
gender_vs.value_no AS GENDER_NO,
gender_vs.value_desc AS GENDER_NAME,
COALESCE(ms.mahp_surg_start_at,
     sx.surgery_start_at) AS TRANSPLANT_AT,
ie.first_admitted_to_ward_at AS ADMIT_AT,
CAST(COALESCE(ie.adm_dept_id,
     ie.current_dept_id) AS varchar) AS ADMIT_DEPT_ID,
COALESCE(adm_org.org_no,
     ie.current_dept_no) AS ADMIT_DEPT_NO,
COALESCE(adm_org.org_name,
     ie.current_dept_name) AS ADMIT_DEPT_NAME,
ie.discharged_from_hospital_at AS DISCHARGE_AT,
CAST(ie.current_dept_id AS varchar) AS DISCH_DEPT_ID,
COALESCE(cur_org.org_no,
     ie.current_dept_no) AS DISCH_DEPT_NO,
COALESCE(cur_org.org_name,
     ie.current_dept_name) AS DISCH_DEPT_NAME,
CAST(sx.surgery_chief_id AS varchar) AS ATTENDING_DOCTOR_ID,
sx.surgery_chief_no AS ATTENDING_DOCTOR_NO,
sx.surgery_chief_name AS ATTENDING_DOCTOR_NAME,
dx.diagnosis_no AS PRIMARY_DIAG_NO,
dx.diagnosis_desc AS PRIMARY_DIAG_NAME,
CAST(COALESCE(dg.diag_cnt,
     0) AS integer) AS DIAG_TOTAL_CNT,
CASE 
WHEN COALESCE(dg.diag_cnt,
     0) = 0 
THEN '98176' 
ELSE dg.indic_match_flag 
END AS INDICATION_MATCH_FLAG,
dg.indic_type AS INDICATION_TYPE_NAME,
dg.indic_diag_no AS INDICATION_DIAG_NO,
dg.indic_diag_name AS INDICATION_DIAG_NAME,
COALESCE(ms.mahp_surg_start_at,
     sx.surgery_start_at) AS SURG_START_AT,
COALESCE(ms.mahp_surg_end_at,
     sx.surgery_end_at) AS SURG_END_AT,
CAST(LEFT(sx.surgery_no::text,
     64) AS varchar) AS SURG_OPRT_CODE,
sx.surgery_no AS SURG_OPRT_NO,
sx.surgery_name AS SURG_OPRT_NAME,
CAST(sx.clibasic_surg_enc_info_id AS varchar) AS SURG_EXEC_ID,
CASE 
WHEN sx.clibasic_surg_enc_info_id IS NOT NULL 
OR ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
-- 异基因造血干细胞移植判定（决定全部指标的分母人群）：只按病案首页手术编码判定，不判断手术名称。
-- 病案首页 MAHP_DMTS_ICD_OPERATION.OPERATION_NO 存 ICD-9-CM-3 编码，去点转大写后：
--   41.02 异体骨髓移植术 / 41.03 异体骨髓移植伴净化术 /
--   41.05 异体造血干细胞移植术 / 41.06 脐血干细胞移植术 /
--   41.08 异体外周血干细胞移植术 —— 命中任一即为异基因移植（98175）；
--   自体类 41.01/41.04/41.07/41.09 与供者取材 41.91/41.92、未特指 41.00 一律不计入。
CASE 
WHEN ms.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS AHSCT_SURGERY_FLAG,
-- 混合移植留痕（2026-11-11 决议B）：同次住院病案首页手术编码同时出现异基因族（41.02/03/05/06/08）
-- 与自体族（41.01/04/07/09）时置 98175，仅落 tmp 供病案室核查（编码错误或真实序贯/混合移植待人工判），
-- 不改变 AHSCT_SURGERY_FLAG 分母口径。
COALESCE(mix.MIXED_TRANSPLANT_FLAG,
     '98176') AS MIXED_TRANSPLANT_FLAG,
-- 指标8/9/10 分母「同期出院人数」：本次为异基因移植且已办理出院（DISCHARGE_AT 非空）= 98175。
-- 只打标记、不筛行，避免把在院患者从指标1-7的分母里剔掉。
CASE 
WHEN ms.encounter_id IS NOT NULL 
AND ie.discharged_from_hospital_at IS NOT NULL
THEN '98175' 
ELSE '98176' 
END AS DISCH_PAT_FLAG,
-- 指标8 出院时占用总床日数：取病案首页「实际住院天数」ACTUAL_INPAT_DAYS；
-- 病案首页未填时用 出院日期 - 入院日期 兜底（按日期相减，不再用 DATE_PART('day') 把小时截断）。
-- 不再优先取手术麻醉系统的 actual_inpat_days（与病案首页口径不一致）。
-- 在院患者未出院、无病案首页，两个来源都取不到，结果保持 NULL（不补 0）：
-- 报表端按 SUM(字段)/COUNT(字段) 计算平均值时，COUNT 自动跳过 NULL，等价于只统计已出院患者。
CAST(COALESCE(mh.mahp_actual_inpat_days,
     mh.mahp_discharged_date - mh.mahp_admitted_date) AS numeric(9,
    2)) AS HOSPITAL_STAY_DAYS,
CAST(COALESCE(mh.mahp_actual_inpat_days,
     mh.mahp_discharged_date - mh.mahp_admitted_date) AS numeric(9,
    2)) AS DISCH_OCC_BED_DAYS,
CAST(ie.discharge_outcome_code AS varchar) AS DISCHARGE_OUTCOME_CODE,
dis_out_vs.value_no AS DISCHARGE_OUTCOME_NO,
dis_out_vs.value_desc AS DISCHARGE_OUTCOME_NAME,
CASE 
WHEN COALESCE(dis_out_vs.value_desc,
     '') ILIKE '%死亡%' 
THEN '98175' 
ELSE '98176' 
END AS DISCH_DEATH_FLAG,
CASE 
WHEN COALESCE(dis_out_vs.value_desc,
     '') ILIKE '%死亡%' 
THEN ie.discharged_from_hospital_at 
END AS DEATH_AT,
'1' AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_ID,
hos.code AS HOSPITAL_AREA_NO,
m.HOSP_SCOPE_SOID,
m.HOSPITAL_SOID,
m.HOSPITAL_SOID_SRC,
m.SYS_SOID,
0::smallint AS IS_DEL,
COALESCE(sx.created_at,
     ie.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
CLOCK_TIMESTAMP() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
TO_CHAR(sx.lake_modified_at,
     'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN (
-- 院内手术按就诊汇总：一次住院可能有多台手术（移植回输 + 深静脉置管 + 清创等），
-- 手术明细是一台手术一行，若直接关联会让 01_base 及其下游结果表按手术台数膨胀成多行，
-- 造成同一就诊在 public.HSCT_QCTAG_SURG_RPT 里重复出现。
-- 这里按 就诊 + 院区 汇总为 1 行，保证「做过即计 1 例」。
SELECT
s.encounter_id,
s.hospital_soid,
MIN(s.clibasic_surg_enc_info_id) AS clibasic_surg_enc_info_id,
MIN(s.surg_exec_id) AS surg_exec_id,
MIN(s.surgery_no) AS surgery_no,
MIN(s.surgery_name) AS surgery_name,
MIN(s.surgery_chief_id) AS surgery_chief_id,
MIN(s.surgery_chief_no) AS surgery_chief_no,
MIN(s.surgery_chief_name) AS surgery_chief_name,
MIN(s.surgery_start_at) AS surgery_start_at,
MAX(s.surgery_end_at) AS surgery_end_at,
MIN(s.actual_inpat_days) AS actual_inpat_days,
MIN(s.created_at) AS created_at,
MAX(s.lake_modified_at) AS lake_modified_at,
MAX(s.lake_del_flag) AS lake_del_flag
FROM (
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
WHEN op.beid ~ '^\d+(\.\d+)?$' 
THEN op.beid::numeric 
ELSE NULL 
END AS hospital_soid,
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
     op.designedoptname) AS surg_oprt_name,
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
NULL::numeric AS actual_inpat_days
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
) s
GROUP BY s.encounter_id,
     s.hospital_soid
) sx
ON ie.encounter_id = sx.encounter_id
AND ie.hospital_soid = sx.hospital_soid
-- 病案首页手术记录（移植相关行）：用于判定异基因移植分母、提供病案口径的移植手术起止时间。
-- 关联链：tmp 主表(ENCOUNTER_ID_SRC + HOSPITAL_SOID_SRC) -> MAHP_DMTS_MAIN(病案首页)
--         -> MAHP_DMTS_ICD_OPERATION(病案首页手术)，字段与病案版脚本保持一致。
-- 命中规则：只按手术编码判定，不判断手术名称，也不做自体排除逻辑。
--   严格只认这 5 个异基因编码族：41.02 异体骨髓移植、41.03 异体骨髓移植伴净化、
--   41.05 异体造血干细胞移植、41.06 脐血干细胞移植、41.08 异体外周血干细胞移植。
--   OPERATION_NO 为 ICD-9-CM-3 编码，去点转大写后用 SIMILAR TO '410[23568]%' 命中（含各下级细目）。
--   自体类 41.01/41.04/41.07/41.09、供者取材 41.91/41.92、未特指 41.00 不计。
-- 起止时间：开始取 MIN(OPERATION_START_AT)，结束取 MAX(OPERATION_END_AT)（病案首页有明确的手术起止时间）。
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
MIN(CAST(op.OPERATION_START_AT AS timestamp)) AS mahp_surg_start_at,
MAX(CAST(op.OPERATION_END_AT AS timestamp)) AS mahp_surg_end_at
FROM tmp.tmp_hsct_qctag_surg_rpt_main m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
) ms
ON ie.encounter_id = ms.encounter_id
AND ie.hospital_soid = ms.hospital_soid
-- 混合移植留痕（2026-11-11）：扫描该就诊病案首页全部 41.0x 移植编码，
-- 同时命中异基因族（410[23568]%）与自体族（410[10479]%）的就诊单列输出，不改分母。
LEFT JOIN (
SELECT
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
'98175' AS MIXED_TRANSPLANT_FLAG
FROM tmp.tmp_hsct_qctag_surg_rpt_main m1
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m1.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m1.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION op
ON CAST(op.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(op.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND COALESCE(CAST(op.IS_DEL AS varchar),
     '0') = '0'
AND UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410%'
GROUP BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID
HAVING bool_or(UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[23568]%')
AND bool_or(UPPER(REPLACE(COALESCE(CAST(op.OPERATION_NO AS varchar),
     ''),
     '.',
     '')) SIMILAR TO '410[10479]%')
) mix
ON ie.encounter_id = mix.encounter_id
AND ie.hospital_soid = mix.hospital_soid
-- 病案首页住院主信息 + 费用信息：供指标8/9/10（平均住院日、平均住院费用、平均住院药品费用）取数。
-- 口径全部改为病案首页，不再使用手术麻醉系统的实际住院天数和实时费用明细表 inpatient_bill_detail。
--   住院天数：MAHP_DMTS_MAIN.ACTUAL_INPAT_DAYS（病案首页「实际住院天数」），
--             为空时退化为 出院日期 - 入院日期（按日期相减，不按小时截断）；
--   总费用  ：MAHP_DMTS_COST.TOTAL_COST（病案首页「总费用」）；
--   药品费  ：病案首页费用分类口径 = 西药费 + 中成药费 + 中草药费 + 中医治疗费（抗菌药物费不重复累加）。
-- 同一就诊存在多份病案首页时，按出院日期倒序取最新一份（与后续病案桥接规则一致）。
LEFT JOIN (
SELECT DISTINCT ON (a.ENCOUNTER_ID,
     a.HOSPITAL_SOID)
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
CAST(a.ADMITTED_DATE AS date) AS mahp_admitted_date,
CAST(a.DISCHARGED_DATE AS date) AS mahp_discharged_date,
-- ACTUAL_INPAT_DAYS 填 0 视为未填（当日出入院兜底后同样为 0），统一转 NULL 走日期相减兜底
CAST(NULLIF(a.ACTUAL_INPAT_DAYS,
     0) AS numeric) AS mahp_actual_inpat_days,
CAST(c.TOTAL_COST AS numeric) AS mahp_total_cost,
CAST(COALESCE(c.WESTERN_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_PATENT_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_HERBAL_COST,
     0)
+ COALESCE(c.TCM_TREATMENT_COST,
     0) AS numeric) AS mahp_drug_cost
FROM ods_win60.MAHP_DMTS_MAIN a
INNER JOIN tmp.tmp_hsct_qctag_surg_rpt_main m2
ON m2.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m2.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_COST c
ON CAST(c.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(c.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
AND COALESCE(CAST(c.IS_DEL AS varchar),
     '0') = '0'
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND a.DISCHARGED_DATE IS NOT NULL
ORDER BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID,
CAST(a.DISCHARGED_DATE AS date) DESC NULLS LAST,
a.MAHP_DMTS_ID DESC
) mh
ON ie.encounter_id = mh.encounter_id
AND ie.hospital_soid = mh.hospital_soid
-- 主要诊断：同一就诊若因病案补录/作废残留出现多条主诊断，会按条数膨胀，
-- 这里按 就诊 + 院区 汇总为 1 行，保证一次住院只出 1 条。
LEFT JOIN (
SELECT
d0.encounter_id,
d0.hospital_soid,
MIN(d0.diagnosis_no) AS diagnosis_no,
MIN(d0.diagnosis_desc) AS diagnosis_desc
FROM ods_win60.inp_patient_enc_diagnosis d0
WHERE d0.diagnosis_pri_sec_code = 98451
GROUP BY d0.encounter_id,
     d0.hospital_soid
) dx
ON ie.encounter_id = dx.encounter_id
AND ie.hospital_soid = dx.hospital_soid
-- 移植适应证判定：取本次住院全部诊断（主诊断+次诊断，不限 diagnosis_pri_sec_code），
-- 按 ICD-10 编码前缀命中适应证病种，用于指标1「适应证符合率」的分子判定。
-- 编码先做归一化（去点、去空格、转大写）再按前缀匹配；不区分诊断类型、不设优先级。
LEFT JOIN (
SELECT
dd.encounter_id,
dd.hospital_soid,
COUNT(*) AS diag_cnt,
CASE 
WHEN COUNT(dd.indic_type) > 0 
THEN '98175' 
ELSE '98176' 
END AS indic_match_flag,
LEFT(STRING_AGG(DISTINCT dd.indic_type,
     '、'),
     128) AS indic_type,
MIN(
CASE 
WHEN dd.indic_type IS NOT NULL 
THEN CAST(dd.diagnosis_no AS varchar) 
END) AS indic_diag_no,
MIN(
CASE 
WHEN dd.indic_type IS NOT NULL 
THEN dd.diagnosis_desc 
END) AS indic_diag_name
FROM (
SELECT
d0.encounter_id,
d0.hospital_soid,
d0.diagnosis_no,
d0.diagnosis_desc,
m.indic_type
FROM ods_win60.inp_patient_enc_diagnosis d0
LEFT JOIN (
VALUES
-- 指南病种：急性白血病
('C910',
     '急性白血病'),
('C920',
     '急性白血病'),
('C924',
     '急性白血病'),
('C925',
     '急性白血病'),
('C930',
     '急性白血病'),
('C940',
     '急性白血病'),
('C942',
     '急性白血病'),
('C950',
     '急性白血病'),
-- 指南病种：慢性白血病
('C911',
     '慢性白血病'),
('C921',
     '慢性白血病'),
('C914',
     '慢性白血病'),
-- 指南病种：骨髓增生异常综合征
('D46',
     '骨髓增生异常综合征'),
-- 指南病种：多发性骨髓瘤
('C900',
     '多发性骨髓瘤'),
('C903',
     '多发性骨髓瘤'),
-- 指南病种：淋巴瘤
('C81',
     '淋巴瘤'),
('C82',
     '淋巴瘤'),
('C83',
     '淋巴瘤'),
('C84',
     '淋巴瘤'),
('C85',
     '淋巴瘤'),
('C86',
     '淋巴瘤'),
('C88',
     '淋巴瘤'),
('C96',
     '淋巴瘤'),
-- 指南病种：再生障碍性贫血
('D61',
     '再生障碍性贫血'),
-- 指南病种：阵发性睡眠性血红蛋白病
('D595',
     '阵发性睡眠性血红蛋白病'),
-- 指南病种：重度骨髓型放射病
('T66',
     '重度骨髓型放射病'),
-- 指南病种：重型地中海贫血
('D56',
     '重型地中海贫血'),
-- 指南病种：噬血细胞综合征
('D761',
     '噬血细胞综合征'),
-- 补充病种：以下按「其他恶性肿瘤」判定
('C901',
     '其他恶性肿瘤'),
      -- 浆细胞白血病
('C902',
     '其他恶性肿瘤'),
      -- 髓外浆细胞瘤（恶性）
('C943',
     '其他恶性肿瘤'),
      -- 肥大细胞白血病
('C944',
     '其他恶性肿瘤'),
      -- 急性骨髓纤维化
('C962',
     '其他恶性肿瘤'),
      -- 侵袭性系统性肥大细胞增多症
('C968',
     '其他恶性肿瘤'),
      -- 淋巴造血组织其他特指恶性肿瘤
('C922',
     '其他恶性肿瘤'),
      -- 髓系肉瘤/粒细胞肉瘤（孤立性）
('C923',
     '其他恶性肿瘤'),
      -- 髓系肉瘤（ICD-10 标准位）
('D45',
      '其他恶性肿瘤'),
      -- 真性红细胞增多症（高危/进展期）
('D471',
     '其他恶性肿瘤'),
      -- 原发性骨髓纤维化
('D473',
     '其他恶性肿瘤'),
      -- 原发性血小板增多症（高危/进展期）
('D474',
     '其他恶性肿瘤'),
      -- 慢性嗜酸粒细胞白血病/高嗜酸粒细胞综合征
('D478',
     '其他恶性肿瘤')   -- 淋巴造血组织其他恶性肿瘤
) AS m(diag_prefix,
     indic_type)
ON LEFT(UPPER(REGEXP_REPLACE(COALESCE(CAST(d0.diagnosis_no AS varchar),
     ''),
     '[^A-Za-z0-9]',
     '',
     'g')),
     LENGTH(m.diag_prefix)) = m.diag_prefix
-- 仅聚合本次待处理就诊的诊断，避免增量时全表扫描
WHERE EXISTS (
SELECT 1
FROM tmp.tmp_hsct_qctag_surg_rpt_main m0
WHERE m0.ENCOUNTER_ID_SRC = d0.encounter_id
AND m0.HOSPITAL_SOID_SRC = d0.hospital_soid
)
) dd
GROUP BY dd.encounter_id,
     dd.hospital_soid
) dg
ON ie.encounter_id = dg.encounter_id
AND ie.hospital_soid = dg.hospital_soid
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
ON tmp.tmp_hsct_qctag_surg_rpt_01_base (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_02_fee;
CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_02_fee
(
ENCOUNTER_ID varchar(64),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
INP_TOTAL_FEE_AMT numeric(19,
    4),
INP_DRUG_FEE_AMT numeric(19,
    4)
);
INSERT INTO tmp.tmp_hsct_qctag_surg_rpt_02_fee
(
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
INP_TOTAL_FEE_AMT,
INP_DRUG_FEE_AMT
)
-- 指标9/10 费用口径改为病案首页：MAHP_DMTS_MAIN（就诊 -> 病案首页）+ MAHP_DMTS_COST（病案首页费用信息）。
-- 不再使用 inpatient_bill_detail 实时费用明细：
--   1) 实时明细没有「收费类别」字段，药品费只能按名称模糊匹配，原判定串还是乱码，导致药品费恒为 0；
--   2) 病案首页费用按国家首页费用分类上报，整单汇总，口径稳定、可与上报数据对账。
-- 总费用 = MAHP_DMTS_COST.TOTAL_COST；
-- 药品费 = 西医类西药费 + 中药类中成药费 + 中药类中草药费 + 中医类中医治疗费
--        （病案首页费用界面 5.中医类 / 6.西药类 / 7.中药类 三组全部计入）；
--        抗菌药物费 ANTIBIOTICS_COST 是西药费的内部拆分，不重复累加。
-- 同一就诊存在多份病案首页时，按出院日期倒序取最新一份。
SELECT
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID,
-- 在院患者无病案首页，费用保持 NULL（不补 0），报表端 SUM/COUNT(字段) 自动排除。
CAST(mh.mahp_total_cost AS numeric(19,
    4)) AS INP_TOTAL_FEE_AMT,
CAST(mh.mahp_drug_cost AS numeric(19,
    4)) AS INP_DRUG_FEE_AMT
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
LEFT JOIN (
SELECT DISTINCT ON (a.ENCOUNTER_ID,
     a.HOSPITAL_SOID)
a.ENCOUNTER_ID AS encounter_id,
a.HOSPITAL_SOID AS hospital_soid,
CAST(c.TOTAL_COST AS numeric) AS mahp_total_cost,
CASE 
WHEN c.MAHP_DMTS_ID IS NULL 
THEN NULL
ELSE CAST(COALESCE(c.WESTERN_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_PATENT_MEDICINE_COST,
     0)
+ COALESCE(c.TCM_HERBAL_COST,
     0)
+ COALESCE(c.TCM_TREATMENT_COST,
     0) AS numeric)
END AS mahp_drug_cost
FROM ods_win60.MAHP_DMTS_MAIN a
INNER JOIN tmp.tmp_hsct_qctag_surg_rpt_main m3
ON m3.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m3.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
LEFT JOIN ods_win60.MAHP_DMTS_COST c
ON CAST(c.MAHP_DMTS_ID AS varchar) = CAST(a.MAHP_DMTS_ID AS varchar)
AND CAST(c.HOSPITAL_SOID AS varchar) = CAST(a.HOSPITAL_SOID AS varchar)
AND COALESCE(CAST(c.IS_DEL AS varchar),
     '0') = '0'
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
AND a.DISCHARGED_DATE IS NOT NULL
ORDER BY a.ENCOUNTER_ID,
     a.HOSPITAL_SOID,
CAST(a.DISCHARGED_DATE AS date) DESC NULLS LAST,
a.MAHP_DMTS_ID DESC
) mh
ON m.ENCOUNTER_ID_SRC = mh.encounter_id
AND m.HOSPITAL_SOID_SRC = mh.hospital_soid
;
CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_02_fee_key
ON tmp.tmp_hsct_qctag_surg_rpt_02_fee (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_03_lis;
CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_03_lis
(
ENCOUNTER_ID varchar(64),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
RESULT_AT timestamp,
ANC_COUNT_VAL numeric(9,
    2),
PLT_COUNT_VAL numeric(9,
    2)
);
-- 指标2「异基因造血干细胞移植植入率」检验取数：
-- 取数范围：以移植患者为锚点，取该患者【全部住院 + 门诊就诊】下的 LIS 结果，
--           多次住院、复诊、出院后回院复查均计入；不取随访管理系统数据（随访记录不产生检验结果）。
-- 时间范围：仅保留移植日期起 100 天内（含）的检验，供 04_engraft 做"连续 3 天"精确判定。
-- 关联键：lis_list.cureno 为就诊号，按患者归集后的"就诊号集合"匹配，不再局限于本次住院就诊号。
-- 项目：中性粒细胞(ANC)、血小板(PLT)按中英文多关键词模糊匹配，并排除血小板压积/体积/分布等干扰项；
--       每次检验一行，原始值统一提取为数值。
WITH tx_patient AS (
SELECT DISTINCT
b.ENCOUNTER_ID,
b.SYS_SOID,
b.HOSP_SCOPE_SOID,
b.PERSON_ID_SRC,
CAST(b.TRANSPLANT_AT AS date) AS TX_DATE
FROM tmp.tmp_hsct_qctag_surg_rpt_01_base b
WHERE b.TRANSPLANT_AT IS NOT NULL
AND b.AHSCT_SURGERY_FLAG = '98175'
AND b.PERSON_ID_SRC IS NOT NULL
),
enc_universe AS (
SELECT
t.ENCOUNTER_ID,
t.SYS_SOID,
t.HOSP_SCOPE_SOID,
t.TX_DATE,
CAST(ie.encounter_id AS varchar) AS CURENO_V
FROM tx_patient t
INNER JOIN ods_win60.inpatient_encounter ie
ON ie.person_id = t.PERSON_ID_SRC
UNION
SELECT
t.ENCOUNTER_ID,
t.SYS_SOID,
t.HOSP_SCOPE_SOID,
t.TX_DATE,
CAST(oe.encounter_id AS varchar) AS CURENO_V
FROM tx_patient t
INNER JOIN ods_win60.outpatient_encounter oe
ON oe.person_id = t.PERSON_ID_SRC
)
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
u.ENCOUNTER_ID,
u.SYS_SOID,
u.HOSP_SCOPE_SOID,
COALESCE(lr.created_at,
     ll.REPORT_AT,
     ll.PUBLISH_AT,
     ll.INSPECTION_AT) AS RESULT_AT,
CAST(MAX(
CASE
WHEN (
COALESCE(lr.labtest_index_name,
     '') ILIKE '%中性粒细胞绝对值%'
OR COALESCE(lr.labtest_index_name,
     '') ILIKE '%中性粒细胞计数%'
OR COALESCE(lr.labtest_index_name,
     '') ILIKE '%中性粒细胞绝对数%'
OR COALESCE(lr.labtest_index_name,
     '') ILIKE '%ANC%'
)
THEN 
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END
ELSE NULL
END) AS numeric(9,
    2)) AS ANC_COUNT_VAL,
CAST(MAX(
CASE
WHEN (
COALESCE(lr.labtest_index_name,
     '') ILIKE '%PLT%'
OR (
COALESCE(lr.labtest_index_name,
     '') ILIKE '%血小板%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%压积%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%体积%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%分布%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%宽度%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%比率%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%相关%'
)
)
THEN 
CASE
WHEN REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(REGEXP_REPLACE(COALESCE(lr.labtest_result::text,
     ''),
     '[^0-9\.]',
     '',
     'g') AS numeric)
ELSE NULL
END
ELSE NULL
END) AS numeric(9,
    2)) AS PLT_COUNT_VAL
FROM enc_universe u
INNER JOIN public.medtech_lis_report ll
ON ll.encounter_id = u.CURENO_V
INNER JOIN public.medtech_lis_report_result lr
ON ll.medtech_rpt_id = lr.medtech_rpt_id
WHERE
COALESCE(ll.is_del,
     0) = 0
AND COALESCE(lr.is_del,
     0) = 0
AND COALESCE(lr.created_at,
     ll.REPORT_AT,
     ll.PUBLISH_AT,
     ll.INSPECTION_AT) IS NOT NULL
AND CAST(COALESCE(lr.created_at,
     ll.REPORT_AT,
     ll.PUBLISH_AT,
     ll.INSPECTION_AT) AS date)
BETWEEN u.TX_DATE 
AND u.TX_DATE + 100
AND (
COALESCE(lr.labtest_index_name,
     '') ILIKE '%中性粒细胞绝对值%'
OR COALESCE(lr.labtest_index_name,
     '') ILIKE '%中性粒细胞计数%'
OR COALESCE(lr.labtest_index_name,
     '') ILIKE '%中性粒细胞绝对数%'
OR COALESCE(lr.labtest_index_name,
     '') ILIKE '%ANC%'
OR COALESCE(lr.labtest_index_name,
     '') ILIKE '%PLT%'
OR (
COALESCE(lr.labtest_index_name,
     '') ILIKE '%血小板%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%压积%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%体积%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%分布%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%宽度%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%比率%'
AND COALESCE(lr.labtest_index_name,
     '') NOT ILIKE '%相关%'
)
)
GROUP BY u.ENCOUNTER_ID,
     u.SYS_SOID,
     u.HOSP_SCOPE_SOID,
     COALESCE(lr.created_at,
     ll.REPORT_AT,
     ll.PUBLISH_AT,
     ll.INSPECTION_AT)
;
CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_03_lis_key
ON tmp.tmp_hsct_qctag_surg_rpt_03_lis (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_hsct_qctag_surg_rpt_04_engraft;
CREATE TABLE tmp.tmp_hsct_qctag_surg_rpt_04_engraft
(
ENCOUNTER_ID varchar(64),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
ENGRAFTMENT_AT timestamp,
ANC_COUNT_VAL numeric(9,
    2),
PLT_COUNT_VAL numeric(9,
    2),
BLOOD_STB_DAY numeric(9,
    2),
ENGRAFT_100D_FLAG varchar(8)
);
-- 指标2「异基因造血干细胞移植植入率」造血重建判定：
-- ① 按自然日聚合当日 ANC/PLT（同日多次检测取最大值，允许 ANC 与 PLT 来自不同申请单）；
-- ② 达标日 = 当日 ANC>0.5×10^9/L 且 PLT>20×10^9/L（同一天双指标同时满足）；
-- ③ 连续 3 个自然日均达标视为实现造血重建，中断即重新计数，缺检日视为不达标；
-- ④ 仅统计移植日起 100 天内、且连续 3 天完整落在 100 天窗口内的区间。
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
WITH lis_day AS (
SELECT
l.ENCOUNTER_ID,
l.SYS_SOID,
l.HOSP_SCOPE_SOID,
CAST(l.RESULT_AT AS date) AS RESULT_DATE,
MAX(l.ANC_COUNT_VAL) AS ANC_VAL,
MAX(l.PLT_COUNT_VAL) AS PLT_VAL
FROM tmp.tmp_hsct_qctag_surg_rpt_03_lis l
WHERE l.RESULT_AT IS NOT NULL
GROUP BY l.ENCOUNTER_ID,
     l.SYS_SOID,
     l.HOSP_SCOPE_SOID,
     CAST(l.RESULT_AT AS date)
),
qual_day AS (
SELECT
d.ENCOUNTER_ID,
d.SYS_SOID,
d.HOSP_SCOPE_SOID,
d.RESULT_DATE,
d.ANC_VAL,
d.PLT_VAL
FROM lis_day d
WHERE d.ANC_VAL > 0.5
AND d.PLT_VAL > 20
),
grp AS (
SELECT
q.ENCOUNTER_ID,
q.SYS_SOID,
q.HOSP_SCOPE_SOID,
q.RESULT_DATE,
q.RESULT_DATE - (ROW_NUMBER() OVER (
PARTITION BY q.ENCOUNTER_ID,
     q.SYS_SOID,
     q.HOSP_SCOPE_SOID
ORDER BY q.RESULT_DATE
))::integer AS GRP_KEY
FROM qual_day q
),
stb_run AS (
SELECT
g.ENCOUNTER_ID,
g.SYS_SOID,
g.HOSP_SCOPE_SOID,
g.GRP_KEY,
MIN(g.RESULT_DATE) AS RUN_START,
MAX(g.RESULT_DATE) AS RUN_END,
COUNT(*) AS RUN_DAYS
FROM grp g
GROUP BY g.ENCOUNTER_ID,
     g.SYS_SOID,
     g.HOSP_SCOPE_SOID,
     g.GRP_KEY
),
stb_run_win AS (
SELECT
r.ENCOUNTER_ID,
r.SYS_SOID,
r.HOSP_SCOPE_SOID,
r.RUN_START,
r.RUN_END,
r.RUN_DAYS,
CAST(b.TRANSPLANT_AT AS date) AS TX_DATE
FROM stb_run r
INNER JOIN tmp.tmp_hsct_qctag_surg_rpt_01_base b
ON b.ENCOUNTER_ID = r.ENCOUNTER_ID
AND b.SYS_SOID = r.SYS_SOID
AND b.HOSP_SCOPE_SOID = r.HOSP_SCOPE_SOID
WHERE b.TRANSPLANT_AT IS NOT NULL
AND b.AHSCT_SURGERY_FLAG = '98175'
AND r.RUN_START >= CAST(b.TRANSPLANT_AT AS date)
AND r.RUN_START <= CAST(b.TRANSPLANT_AT AS date) + 100
),
stb_patient AS (
SELECT
w.ENCOUNTER_ID,
w.SYS_SOID,
w.HOSP_SCOPE_SOID,
MIN(
CASE
WHEN w.RUN_DAYS >= 3
AND w.RUN_START + 2 <= w.TX_DATE + 100
THEN w.RUN_START
END) AS ENGRAFT_DATE,
MAX(
CASE
WHEN w.RUN_DAYS >= 3
THEN LEAST(w.RUN_END,
     w.TX_DATE + 100) - w.RUN_START + 1
END) AS STB_DAYS
FROM stb_run_win w
GROUP BY w.ENCOUNTER_ID,
     w.SYS_SOID,
     w.HOSP_SCOPE_SOID
)
SELECT
b.ENCOUNTER_ID,
b.SYS_SOID,
b.HOSP_SCOPE_SOID,
CAST(p.ENGRAFT_DATE AS timestamp) AS ENGRAFTMENT_AT,
CAST(d.ANC_VAL AS numeric(9,
    2)) AS ANC_COUNT_VAL,
CAST(d.PLT_VAL AS numeric(9,
    2)) AS PLT_COUNT_VAL,
CAST(COALESCE(p.STB_DAYS,
     0) AS numeric(9,
    2)) AS BLOOD_STB_DAY,
CASE 
WHEN p.ENGRAFT_DATE IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS ENGRAFT_100D_FLAG
FROM tmp.tmp_hsct_qctag_surg_rpt_01_base b
LEFT JOIN stb_patient p
ON b.ENCOUNTER_ID = p.ENCOUNTER_ID
AND b.SYS_SOID = p.SYS_SOID
AND b.HOSP_SCOPE_SOID = p.HOSP_SCOPE_SOID
LEFT JOIN lis_day d
ON d.ENCOUNTER_ID = b.ENCOUNTER_ID
AND d.SYS_SOID = b.SYS_SOID
AND d.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
AND d.RESULT_DATE = p.ENGRAFT_DATE
;
CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_04_engraft_key
ON tmp.tmp_hsct_qctag_surg_rpt_04_engraft (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
-- ============================================================
-- 指标3「异基因造血干细胞移植术后重度急性移植物抗宿主病发生率」取数口径：
-- 1) GVHD 严格按【病案首页诊断】判定（MAHP_DMTS_ICD_DIAGNOSIS + MAHP_DMTS_MAIN），
--    结构与 RAD_IMPL_QCTAG_SURG_RPT_60_病案版.sql（放射性粒子病案版）的 01_cx 保持一致：
--    - 路A（移植当次住院病案）：就诊桥接到病案首页主表取该次病案诊断，
--      诊断须满足「入院病情=无 且 诊断类型=其他诊断」；
--    - 路B（移植后再次住院病案）：按病案 PERSON_ID 关联该患者其他住院病案，
--      入院日期 >= 移植手术当日，不限诊断类型/入院病情。
--    - 发生时间口径与病案版一致：路A 取该次病案出院日期，路B 取再入院入院日期。
-- 2) 100 天窗口锚点：病案首页手术记录的 OPERATION_END_AT（手术结束日期时间），
--    缺失时依次回退 OPERATION_START_AT / TRANSPLANT_AT / ADMIT_AT。
-- 3) 重度（Ⅲ~Ⅳ度）分级判定（2026-11-12 用户拍板）：病案诊断名称判级废弃，
--    分级仅由 EMR 病历文书文本判级（gvhd_emr_grade 段：GVHD 与分度词同句 ≤60 字符共现）；
--    指标3 分子 = 病案编码判急性GVHD（100 天内）或 EMR 文书判级 ≥Ⅲ（
OR，任一命中即计）；
--    AGVHD_GRADE_* 展示级同理仅取 EMR 侧。
--    病案系统若上线结构化「GVHD分度」字段，可再接入收紧（业务系统改造需求已另提）。
-- 4) 指标4「慢性移植物抗宿主病发生率」取数口径：
--    - 取数范围：与指标3 同源同期，走同一套路A/路B 结构；
--    - 时间窗口：移植锚点（TX_ANCHOR）之后第 100 天起，不设上限；
--    - 急/慢性区分：用国家版 ICD-10 诊断编码精确区分（去点转大写后）——
--      T86.000x003 急性移植物抗宿主病 记急性；T86.000x004 慢性移植物抗宿主病 记慢性；
--    - 计数单位：按移植例次计 1 次（同一患者多次移植分别计数，同一次移植多次确诊只计 1 次）。
-- 乱码修复（2026-11-11）：初版 main 段多处字符串经多次转码损坏（不可逆），按字段语义重建——
--   手术等级名称=一级~四级手术；切口等级=Ⅰ~Ⅳ类切口；
--   既往手术史匹配词表：再通/搭桥/旁路/血管成形；射频消融/电生理/起搏器；DBS/脑深部电刺激；肾穿刺活检/肾穿刺。
--   注：上述字段仅 tmp 层留痕（01_base），final/public 不引用，不影响任何指标结果。
-- ============================================================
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
DEATH_CAUSE_CLS_NAME varchar(128),
OS_FOLLOWUP_1Y_FLAG varchar(8),
OS_1Y_SURVIVE_FLAG varchar(8),
DFS_1Y_SURVIVE_FLAG varchar(8)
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
DEATH_CAUSE_CLS_NAME,
OS_FOLLOWUP_1Y_FLAG,
OS_1Y_SURVIVE_FLAG,
DFS_1Y_SURVIVE_FLAG
)
WITH base_p AS (
SELECT
b.ENCOUNTER_ID,
b.SYS_SOID,
b.HOSP_SCOPE_SOID,
b.ENCOUNTER_ID_SRC,
b.HOSPITAL_SOID_SRC,
b.PERSON_ID_SRC,
b.ADMIT_AT,
b.DISCH_DEATH_FLAG,
b.DEATH_AT,
b.DIAG_TOTAL_CNT,
b.INDICATION_MATCH_FLAG,
b.INDICATION_TYPE_NAME,
b.INDICATION_DIAG_NAME,
-- 100 天窗口起算点：优先取病案首页手术结束时间（SURGERY_END_AT），
-- 缺失时依次回退手术开始时间、移植时间、首次入区时间
COALESCE(b.SURG_END_AT,
     b.SURG_START_AT,
     b.TRANSPLANT_AT,
     b.ADMIT_AT) AS TX_ANCHOR
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
INNER JOIN tmp.tmp_hsct_qctag_surg_rpt_01_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
AND m.SYS_SOID = b.SYS_SOID
AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
),
-- 病案首页桥接：就诊 -> 病案首页主表(MAHP_DMTS_MAIN)，
-- 同一就诊存在多份病案时按出院日期倒序取最新一份（与病案版脚本 01_mahp 一致）
mahp_bridge AS (
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID,
m.SYS_SOID,
m.HOSP_SCOPE_SOID,
m.ENCOUNTER_ID_SRC,
m.HOSPITAL_SOID_SRC,
CAST(a.MAHP_DMTS_ID AS varchar) AS MAHP_DMTS_ID,
CAST(a.HOSPITAL_SOID AS varchar) AS MAHP_HOSPITAL_SOID,
CAST(a.PERSON_ID AS varchar) AS MAHP_PERSON_ID,
CAST(a.DISCHARGED_DATE AS timestamp) AS MAHP_DISCHARGED_DATE
FROM tmp.tmp_hsct_qctag_surg_rpt_main m
INNER JOIN ods_win60.MAHP_DMTS_MAIN a
ON m.ENCOUNTER_ID_SRC = a.ENCOUNTER_ID
AND m.HOSPITAL_SOID_SRC = a.HOSPITAL_SOID
WHERE COALESCE(CAST(a.IS_DEL AS varchar),
     '0') = '0'
AND a.MAHP_DMTS_ID IS NOT NULL
ORDER BY m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID,
CAST(a.DISCHARGED_DATE AS timestamp) DESC NULLS LAST
),
-- GVHD 病案诊断明细（路A + 路B，结构与病案版脚本 01_cx 一致）：
--   路A 移植当次住院病案（2026-11-11 放宽，对齐粒子病案版组合口径；2026-11-12 删院内感染直判）：
--     诊断类型=并发症(1/138533) 直判，或「其他诊断(6/138538) 且 入院病情='4'/无」；
--     发生时间取该次病案出院日期；
--   路B 移植后再次住院病案：按病案 PERSON_ID 关联，入院日期 >= 移植手术当日，
--       不限诊断类型/入院病情，发生时间取再入院入院日期。
gvhd_dx_raw AS (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
p.TX_ANCHOR,
CASE 
WHEN CAST(mdx.MAHP_DMTS_ID AS varchar) IS DISTINCT 
FROM mb.MAHP_DMTS_ID
THEN CAST(mdx.ADMITTED_DATE AS timestamp)
ELSE CAST(mdx.DISCHARGED_DATE AS timestamp) 
END AS DIAG_AT,
UPPER(REPLACE(COALESCE(CAST(dx.DIAGNOSIS_NO AS varchar),
     ''),
     '.',
     '')) AS DX_NO_NORM,
COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') AS DX_NAME
FROM base_p p
INNER JOIN mahp_bridge mb
ON p.ENCOUNTER_ID = mb.ENCOUNTER_ID
AND p.SYS_SOID = mb.SYS_SOID
AND p.HOSP_SCOPE_SOID = mb.HOSP_SCOPE_SOID
LEFT JOIN ods_win60.MAHP_DMTS_MAIN mdx
ON COALESCE(CAST(mdx.IS_DEL AS varchar),
     '0') = '0'
AND (
CAST(mdx.MAHP_DMTS_ID AS varchar) = mb.MAHP_DMTS_ID
OR (
mb.MAHP_PERSON_ID IS NOT NULL
AND CAST(mdx.PERSON_ID AS varchar) = mb.MAHP_PERSON_ID
AND CAST(mdx.MAHP_DMTS_ID AS varchar) IS DISTINCT 
FROM mb.MAHP_DMTS_ID
AND p.TX_ANCHOR IS NOT NULL
AND CAST(mdx.ADMITTED_DATE AS date) >= CAST(p.TX_ANCHOR AS date)
)
)
LEFT JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx
ON CAST(dx.MAHP_DMTS_ID AS varchar) = CAST(mdx.MAHP_DMTS_ID AS varchar)
AND CAST(dx.HOSPITAL_SOID AS varchar) = CAST(mdx.HOSPITAL_SOID AS varchar)
AND (
-- 路B：移植后再次住院病案，不限诊断类型/入院病情
CAST(mdx.MAHP_DMTS_ID AS varchar) IS DISTINCT 
FROM mb.MAHP_DMTS_ID
-- 路A：移植当次住院病案（2026-11-11 放宽，对齐粒子病案版 01_cx 组合口径；2026-11-12 删院内感染直判）：
-- 诊断类型=并发症(1/138533) → 编码员已判定的并发症，直判；
-- 或 诊断类型=其他诊断(6/138538) 且 入院病情='4'/'无'（住院期间新发）。
OR (
COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS varchar),
     '') IN ('1',
     '138533')
OR (
COALESCE(CAST(dx.DIAGNOSIS_TYPE_NO AS varchar),
     '') IN ('6',
     '138538')
AND (
COALESCE(CAST(dx.ADMISSION_CONDITION_NO AS varchar),
     '') = '4'
OR COALESCE(CAST(dx.ADMISSION_CONDITION_NAME AS varchar),
     '') = '无'
)
)
)
)
),
gvhd_dx_f AS (
SELECT
r.ENCOUNTER_ID,
r.SYS_SOID,
r.HOSP_SCOPE_SOID,
r.DIAG_AT,
-- 急/慢性按国家版 ICD-10 诊断编码精确区分（去点转大写后）
CASE 
WHEN r.DX_NO_NORM = 'T86000X003' 
THEN 1 
ELSE 0 
END AS ACUTE_FLAG,
CASE 
WHEN r.DX_NO_NORM = 'T86000X004' 
THEN 1 
ELSE 0 
END AS CHRONIC_FLAG,
-- 分级判读（2026-11-12 用户拍板）：诊断名称判级废弃，分级只认 EMR 文书文本判级（见 gvhd_emr_grade 段）。
-- 复发排除标志：关键词命中且排除否定表述（未见/未/无/没有 + 复发或疾病进展），与 tx_diag_relapse 口径一致
CASE 
WHEN (COALESCE(r.DX_NAME,
     '') ILIKE '%复发%'
AND COALESCE(r.DX_NAME,
     '') !~* '(未|无|没有)见?复发')
OR (COALESCE(r.DX_NAME,
     '') ILIKE '%疾病进展%'
AND COALESCE(r.DX_NAME,
     '') !~* '(未|无|没有)见?疾病进展')
THEN 1 
ELSE 0 
END AS RELAPSE_FLAG,
-- 急性GVHD 时间窗：移植锚点起 100 天内；诊断时间缺失时不予排除
CASE 
WHEN r.DIAG_AT IS NULL
OR (r.DIAG_AT >= r.TX_ANCHOR 
AND r.DIAG_AT <= r.TX_ANCHOR + INTERVAL '100 days')
THEN 1 
ELSE 0 
END AS IN_100D,
-- 慢性GVHD 时间窗：移植锚点后第 100 天起，不设上限；诊断时间缺失时不予排除
CASE 
WHEN r.DIAG_AT IS NULL
OR r.DIAG_AT >= r.TX_ANCHOR + INTERVAL '100 days'
THEN 1 
ELSE 0 
END AS AFTER_100D
FROM gvhd_dx_raw r
),
gvhd_dx_p AS (
SELECT
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
MAX(
CASE 
WHEN ACUTE_FLAG = 1 
AND IN_100D = 1 
THEN 1 
ELSE 0 
END) AS ACUTE_100D_FLAG,
MIN(
CASE 
WHEN ACUTE_FLAG = 1 
AND IN_100D = 1 
THEN DIAG_AT 
END) AS ACUTE_AT,
-- 重度（≥Ⅲ度）急性GVHD：编码判急性 + 100天窗 + 名称判级≥3
-- 重度判定（2026-11-12 用户拍板）：病案诊断名称判级废弃，重度只由 EMR 文书路（gvhd_emr_grade）判定
MAX(0) AS SEV_ACUTE_100D_FLAG,
NULL::timestamp AS SEV_ACUTE_AT,
-- 整段急性期最高判级（供分级字段展示；名称判级废弃后恒空，分级仅取 EMR 文书）
NULL::int AS ACUTE_MAX_GRADE,
MAX(
CASE 
WHEN CHRONIC_FLAG = 1 
AND AFTER_100D = 1 
THEN 1 
ELSE 0 
END) AS CHRONIC_FLAG,
MIN(
CASE 
WHEN CHRONIC_FLAG = 1 
AND AFTER_100D = 1 
THEN DIAG_AT 
END) AS CHRONIC_AT,
MAX(
CASE 
WHEN RELAPSE_FLAG = 1 
AND IN_100D = 1 
THEN 1 
ELSE 0 
END) AS RELAPSE_100D_FLAG
FROM gvhd_dx_f
GROUP BY ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID
),
-- 指标5 死亡认定（跨住院＋院外随访兜底，2026-11-12 决议）：移植后 100 天内患者往往已离开移植当次住院。
-- 路1 院内：按患者 PERSON_ID 在「移植锚点 ~ 锚点+100 天」内查任意一次住院离院方式=死亡，取最早。
-- 路2 院外：住院离院无死亡记录时，从三方随访结案/备注文本取死亡证据（结案原因/异常处理意见/
--           计划备注/随访记录备注命中死亡词；死亡时间用结案时间/随访时间近似）。
-- 两路取最早死亡时间。
death_hosp_100d AS (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
MIN(CAST(ie2.discharged_from_hospital_at AS timestamp)) AS DEATH_AT_100D
FROM base_p p
INNER JOIN ods_win60.inpatient_encounter ie2
ON CAST(ie2.person_id AS varchar) = CAST(p.PERSON_ID_SRC AS varchar)
LEFT JOIN public.value_set dov
ON CAST(ie2.discharge_outcome_code AS varchar) = dov.value_id
WHERE p.PERSON_ID_SRC IS NOT NULL
AND p.TX_ANCHOR IS NOT NULL
AND COALESCE(dov.value_desc,
     '') ILIKE '%死亡%'
AND ie2.discharged_from_hospital_at IS NOT NULL
AND CAST(ie2.discharged_from_hospital_at AS timestamp) >= p.TX_ANCHOR
AND CAST(ie2.discharged_from_hospital_at AS timestamp) <= p.TX_ANCHOR + INTERVAL '100 days'
GROUP BY p.ENCOUNTER_ID,
     p.SYS_SOID,
     p.HOSP_SCOPE_SOID
),
fu_death_txt_100d AS (
-- 院外死亡兜底（2026-11-12）：三方随访文本死亡证据，口径同粒子随访脚本 fu_death_txt。
-- 不限执行状态——死亡结案的记录 exec_status=3 已结案，沿用已执行过滤会漏掉。
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
MIN(COALESCE(pp.close_time::TIMESTAMP,
     vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP)) AS FU_DEATH_AT
FROM base_p p
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid IN (
SELECT ie3.biz_role_id
FROM ods_win60.inpatient_encounter ie3
WHERE CAST(ie3.person_id AS varchar) = CAST(p.PERSON_ID_SRC AS varchar))
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
CROSS 
JOIN LATERAL (
SELECT LOWER(COALESCE(pp.close_reason,
     '') || ' ' || COALESCE(pp.handle_suggestion,
     '') || ' '
|| COALESCE(pp.remark,
     '') || ' ' || COALESCE(vr.remark,
     '')) AS t
) x
WHERE p.PERSON_ID_SRC IS NOT NULL
AND p.TX_ANCHOR IS NOT NULL
AND COALESCE(pp.lake_del_flag,
     0) = 0 
AND COALESCE(pp.is_delete,
     0) = 0
AND COALESCE(pp.is_temporary_save,
     0) = 0
AND (vr.id IS NULL 
OR (COALESCE(vr.lake_del_flag,
     0) = 0 
AND COALESCE(vr.is_delete,
     0) = 0))
AND x.t ~ '(死亡|去世|病故|身亡|离世)'
AND x.t !~ '(未|无|没有)死?亡|死亡风险|死亡例'
AND COALESCE(pp.close_time::TIMESTAMP,
     vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP) >= p.TX_ANCHOR
AND COALESCE(pp.close_time::TIMESTAMP,
     vr.visit_date::TIMESTAMP,
     pp.actual_visit_date::TIMESTAMP) <= p.TX_ANCHOR + INTERVAL '100 days'
GROUP BY p.ENCOUNTER_ID,
     p.SYS_SOID,
     p.HOSP_SCOPE_SOID
),
death_100d AS (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
LEAST(d.DEATH_AT_100D,
     f.FU_DEATH_AT) AS DEATH_AT_100D
FROM base_p p
LEFT JOIN death_hosp_100d d
ON p.ENCOUNTER_ID = d.ENCOUNTER_ID
AND p.SYS_SOID = d.SYS_SOID
AND p.HOSP_SCOPE_SOID = d.HOSP_SCOPE_SOID
LEFT JOIN fu_death_txt_100d f
ON p.ENCOUNTER_ID = f.ENCOUNTER_ID
AND p.SYS_SOID = f.SYS_SOID
AND p.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
WHERE LEAST(d.DEATH_AT_100D,
     f.FU_DEATH_AT) IS NOT NULL
),
-- 指标6 术后满1年随访期 / 1年存活认定（指标7 复用满1年标志）
-- 观察终点：运行时当天 CURRENT_DATE。移植锚点 + 365 天 <= 当天，视为已满 1 年随访期。
-- 1年存活：移植锚点 + 365 天之后，患者仍有住院、门诊就诊或随访记录（有接触即在世）；
--          无任何接触视为失访，按未存活统计，与指南「失访者按未存活统计」一致。
-- 不做死亡认定：死亡患者不会在满 1 年后产生就诊/随访记录，天然被排除。
-- 住院证据：该次住院的入区时间或出院时间落在锚点 + 365 天之后；
-- 门诊证据：门诊就诊时间落在锚点 + 365 天之后；
-- 随访证据：ods_sf 随访计划有已执行的计划随访记录（记录表 exec_status=1、biz_type=1，
--          计划非暂存），实际随访日期（记录表 visit_date 优先，计划 actual_visit_date 兜底）
--          落在锚点 + 365 天之后；号码错误（visit_status=2）不再单独当作死亡/终止口径。
visit_after_1y AS (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
1 AS VISIT_FLAG
FROM base_p p
INNER JOIN ods_win60.inpatient_encounter ie3
ON CAST(ie3.person_id AS varchar) = CAST(p.PERSON_ID_SRC AS varchar)
WHERE p.PERSON_ID_SRC IS NOT NULL
AND p.TX_ANCHOR IS NOT NULL
AND (
CAST(ie3.first_admitted_to_ward_at AS timestamp) >= p.TX_ANCHOR + INTERVAL '365 days'
OR CAST(ie3.discharged_from_hospital_at AS timestamp) >= p.TX_ANCHOR + INTERVAL '365 days'
)
UNION
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
1 AS VISIT_FLAG
FROM base_p p
INNER JOIN ods_win60.outpatient_encounter oe3
ON CAST(oe3.person_id AS varchar) = CAST(p.PERSON_ID_SRC AS varchar)
WHERE p.PERSON_ID_SRC IS NOT NULL
AND p.TX_ANCHOR IS NOT NULL
AND COALESCE(CAST(oe3.visited_at AS timestamp),
     CAST(oe3.first_visited_at AS timestamp))
>= p.TX_ANCHOR + INTERVAL '365 days'
UNION
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
1 AS VISIT_FLAG
FROM base_p p
INNER JOIN ods_win60.inpatient_encounter ie4
ON ie4.encounter_id = p.ENCOUNTER_ID_SRC
INNER JOIN ods_sf.p_visit_plan_patient pp
ON pp.biz_patid = ie4.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
ON pp.plan_patient_code = vr.biz_code
AND COALESCE(vr.lake_del_flag,
     0) = 0 
AND COALESCE(vr.is_delete,
     0) = 0
WHERE p.PERSON_ID_SRC IS NOT NULL
AND p.TX_ANCHOR IS NOT NULL
AND COALESCE(pp.lake_del_flag,
     0) = 0 
AND COALESCE(pp.is_delete,
     0) = 0
AND vr.exec_status = 1 -- 已执行（实库注释：0-未执行，1-已执行，2-已过期，3-已结案）
AND vr.biz_type = 1 -- 计划随访（实库注释：1-计划随访，2-健康宣教，3-满意度调查）
AND COALESCE(pp.is_temporary_save,
     0) = 0 -- 非暂存
AND COALESCE(CAST(vr.visit_date AS timestamp),
     CAST(pp.actual_visit_date AS timestamp))
>= p.TX_ANCHOR + INTERVAL '365 days'
),
visit_1y_p AS (
SELECT
ENCOUNTER_ID,
SYS_SOID,
HOSP_SCOPE_SOID,
MAX(VISIT_FLAG) AS VISIT_AFTER_1Y_FLAG
FROM visit_after_1y
GROUP BY ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID
),
-- 指标5「非复发死亡」的复发排除：移植后 100 天内「任何一次住院病案」出现复发/疾病进展证据，
-- 即判定该例死亡为复发死亡（NRM_100D_FLAG 置 0）。
-- 与 GVHD 路A/路B 的差异：复发可能落在主诊断、并发症等任意诊断类型，
-- 因此路A 不再限定「入院病情=无 且 诊断类型=其他诊断」，只要病案内出现即算。
-- 证据字段：诊断名称 / 医生诊断描述 / 病理诊断描述——ICD-10 国家版没有「复发」专属编码，
-- 无法只按编码判定，只能按三个文本字段匹配关键词。
-- 时间定位：优先用诊断确诊时间 DIAGNOSED_AT，缺失时再入院取入院日期、当次住院取出院日期；
-- 时间缺失的不予排除（与 GVHD 判定口径一致）。
tx_diag_relapse AS (
SELECT
r.ENCOUNTER_ID,
r.SYS_SOID,
r.HOSP_SCOPE_SOID,
MAX(1) AS RELAPSE_FLAG
FROM (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
p.TX_ANCHOR,
COALESCE(
CAST(dx.DIAGNOSED_AT AS timestamp),
CASE 
WHEN CAST(mdx.MAHP_DMTS_ID AS varchar) IS DISTINCT 
FROM mb.MAHP_DMTS_ID
THEN CAST(mdx.ADMITTED_DATE AS timestamp)
ELSE CAST(mdx.DISCHARGED_DATE AS timestamp) 
END
) AS REL_AT
FROM base_p p
INNER JOIN mahp_bridge mb
ON p.ENCOUNTER_ID = mb.ENCOUNTER_ID
AND p.SYS_SOID = mb.SYS_SOID
AND p.HOSP_SCOPE_SOID = mb.HOSP_SCOPE_SOID
INNER JOIN ods_win60.MAHP_DMTS_MAIN mdx
ON COALESCE(CAST(mdx.IS_DEL AS varchar),
     '0') = '0'
AND (
CAST(mdx.MAHP_DMTS_ID AS varchar) = mb.MAHP_DMTS_ID
OR (
mb.MAHP_PERSON_ID IS NOT NULL
AND CAST(mdx.PERSON_ID AS varchar) = mb.MAHP_PERSON_ID
AND CAST(mdx.MAHP_DMTS_ID AS varchar) IS DISTINCT 
FROM mb.MAHP_DMTS_ID
AND p.TX_ANCHOR IS NOT NULL
AND CAST(mdx.ADMITTED_DATE AS date) >= CAST(p.TX_ANCHOR AS date)
)
)
INNER JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx
ON CAST(dx.MAHP_DMTS_ID AS varchar) = CAST(mdx.MAHP_DMTS_ID AS varchar)
AND CAST(dx.HOSPITAL_SOID AS varchar) = CAST(mdx.HOSPITAL_SOID AS varchar)
AND COALESCE(CAST(dx.IS_DEL AS varchar),
     '0') = '0'
-- 复发判定（2026-11-11 口径确认，三层判据）：
-- 强证据层：医保版疾病字典复发条目编码（399121899 恶性肿瘤复发 / 399122282 急性白血病髓外复发 /
--   399122289 急性白血病髓外复发伴缓解 / 399153014 复发性急性早幼粒细胞性白血病）命中即判复发；
-- 兜底层：名称/医生描述/病理描述字段级命中关键词（复发/疾病进展/relapse），
--   且本字段排除否定表述（未见/未/无/没有 + 复发或疾病进展；英文 no evidence of relapse 等），
--   字段独立判定，避免 A 字段命中、B 字段写否定语时整行被误杀。
WHERE dx.DIAGNOSIS_CODE IN (399121899,
     399122282,
     399122289,
     399153014)
OR (COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') ILIKE '%复发%'
AND COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') !~* '(未|无|没有)见?复发')
OR (COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%复发%'
AND COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?复发|no\s+(evidence of\s+)?relapse|without\s+relapse')
OR (COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%复发%'
AND COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?复发|no\s+(evidence of\s+)?relapse|without\s+relapse|negative\s+for\s+relapse')
OR (COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') ILIKE '%疾病进展%'
AND COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') !~* '(未|无|没有)见?疾病进展')
OR (COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%疾病进展%'
AND COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?疾病进展')
OR (COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%疾病进展%'
AND COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?疾病进展')
OR (COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') ILIKE '%relapse%'
AND COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') !~* 'no\s+(evidence of\s+)?relapse|without\s+relapse')
OR (COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%relapse%'
AND COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') !~* 'no\s+(evidence of\s+)?relapse|without\s+relapse')
OR (COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%relapse%'
AND COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') !~* 'no\s+(evidence of\s+)?relapse|without\s+relapse|negative\s+for\s+relapse')
) r
WHERE r.REL_AT IS NULL
OR (r.REL_AT >= r.TX_ANCHOR 
AND r.REL_AT <= r.TX_ANCHOR + INTERVAL '100 days')
GROUP BY r.ENCOUNTER_ID,
     r.SYS_SOID,
     r.HOSP_SCOPE_SOID
),
-- 指标7「无病生存率」的复发排除：移植后 1 年内（锚点 ~ 锚点+365 天）病案出现复发/疾病进展证据，
-- 即不满足"无病存活"（DFS_1Y_SURVIVE_FLAG 置 0）。
-- 证据字段与定位方式与指标5 的 tx_diag_relapse 一致（诊断名称/医生诊断描述/病理诊断描述）；
-- 差异仅在时间窗放宽到 1 年；复发证据时间缺失的不予排除（与指标5 口径一致）。
tx_diag_relapse_1y AS (
SELECT
r.ENCOUNTER_ID,
r.SYS_SOID,
r.HOSP_SCOPE_SOID,
MAX(1) AS RELAPSE_1Y_FLAG
FROM (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
p.TX_ANCHOR,
COALESCE(
CAST(dx.DIAGNOSED_AT AS timestamp),
CASE 
WHEN CAST(mdx.MAHP_DMTS_ID AS varchar) IS DISTINCT 
FROM mb.MAHP_DMTS_ID
THEN CAST(mdx.ADMITTED_DATE AS timestamp)
ELSE CAST(mdx.DISCHARGED_DATE AS timestamp) 
END
) AS REL_AT
FROM base_p p
INNER JOIN mahp_bridge mb
ON p.ENCOUNTER_ID = mb.ENCOUNTER_ID
AND p.SYS_SOID = mb.SYS_SOID
AND p.HOSP_SCOPE_SOID = mb.HOSP_SCOPE_SOID
INNER JOIN ods_win60.MAHP_DMTS_MAIN mdx
ON COALESCE(CAST(mdx.IS_DEL AS varchar),
     '0') = '0'
AND (
CAST(mdx.MAHP_DMTS_ID AS varchar) = mb.MAHP_DMTS_ID
OR (
mb.MAHP_PERSON_ID IS NOT NULL
AND CAST(mdx.PERSON_ID AS varchar) = mb.MAHP_PERSON_ID
AND CAST(mdx.MAHP_DMTS_ID AS varchar) IS DISTINCT 
FROM mb.MAHP_DMTS_ID
AND p.TX_ANCHOR IS NOT NULL
AND CAST(mdx.ADMITTED_DATE AS date) >= CAST(p.TX_ANCHOR AS date)
)
)
INNER JOIN ods_win60.MAHP_DMTS_ICD_DIAGNOSIS dx
ON CAST(dx.MAHP_DMTS_ID AS varchar) = CAST(mdx.MAHP_DMTS_ID AS varchar)
AND CAST(dx.HOSPITAL_SOID AS varchar) = CAST(mdx.HOSPITAL_SOID AS varchar)
AND COALESCE(CAST(dx.IS_DEL AS varchar),
     '0') = '0'
-- 复发判定（2026-11-11 口径确认，三层判据）：
-- 强证据层：医保版疾病字典复发条目编码（399121899 恶性肿瘤复发 / 399122282 急性白血病髓外复发 /
--   399122289 急性白血病髓外复发伴缓解 / 399153014 复发性急性早幼粒细胞性白血病）命中即判复发；
-- 兜底层：名称/医生描述/病理描述字段级命中关键词（复发/疾病进展/relapse），
--   且本字段排除否定表述（未见/未/无/没有 + 复发或疾病进展；英文 no evidence of relapse 等），
--   字段独立判定，避免 A 字段命中、B 字段写否定语时整行被误杀。
WHERE dx.DIAGNOSIS_CODE IN (399121899,
     399122282,
     399122289,
     399153014)
OR (COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') ILIKE '%复发%'
AND COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') !~* '(未|无|没有)见?复发')
OR (COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%复发%'
AND COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?复发|no\s+(evidence of\s+)?relapse|without\s+relapse')
OR (COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%复发%'
AND COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?复发|no\s+(evidence of\s+)?relapse|without\s+relapse|negative\s+for\s+relapse')
OR (COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') ILIKE '%疾病进展%'
AND COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') !~* '(未|无|没有)见?疾病进展')
OR (COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%疾病进展%'
AND COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?疾病进展')
OR (COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%疾病进展%'
AND COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') !~* '(未|无|没有)见?疾病进展')
OR (COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') ILIKE '%relapse%'
AND COALESCE(CAST(dx.DIAGNOSIS_NAME AS varchar),
     '') !~* 'no\s+(evidence of\s+)?relapse|without\s+relapse')
OR (COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%relapse%'
AND COALESCE(CAST(dx.DOCTOR_DIAGNOSIS_DESC AS varchar),
     '') !~* 'no\s+(evidence of\s+)?relapse|without\s+relapse')
OR (COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') ILIKE '%relapse%'
AND COALESCE(CAST(dx.PATHOLOGY_DIAGNOSIS_DESC AS varchar),
     '') !~* 'no\s+(evidence of\s+)?relapse|without\s+relapse|negative\s+for\s+relapse')
) r
WHERE r.REL_AT IS NULL
OR (r.REL_AT >= r.TX_ANCHOR 
AND r.REL_AT <= r.TX_ANCHOR + INTERVAL '365 days')
GROUP BY r.ENCOUNTER_ID,
     r.SYS_SOID,
     r.HOSP_SCOPE_SOID
),
-- GVHD 结果归集：路A/路B 病案诊断按移植例次合并为 1 行，并合并指标5 的复发排除标志
gvhd_p AS (
SELECT
k.ENCOUNTER_ID,
k.SYS_SOID,
k.HOSP_SCOPE_SOID,
MAX(k.ACUTE_100D_FLAG) AS ACUTE_ANY_FLAG,
MIN(k.ACUTE_AT) AS ACUTE_AT,
MAX(k.SEV_ACUTE_100D_FLAG) AS SEV_ACUTE_ANY_FLAG,
MIN(k.SEV_ACUTE_AT) AS SEV_ACUTE_AT,
MAX(k.ACUTE_MAX_GRADE) AS ACUTE_MAX_GRADE,
MAX(k.CHRONIC_FLAG) AS CHRONIC_ANY_FLAG,
MIN(k.CHRONIC_AT) AS CHRONIC_AT,
MAX(k.RELAPSE_100D_FLAG) AS RELAPSE_100D_FLAG
FROM (
SELECT
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
ACUTE_100D_FLAG,
     ACUTE_AT,
     SEV_ACUTE_100D_FLAG,
     SEV_ACUTE_AT,
     ACUTE_MAX_GRADE,
     CHRONIC_FLAG,
     CHRONIC_AT,
     RELAPSE_100D_FLAG
FROM gvhd_dx_p
UNION ALL
SELECT
ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID,
0,
     NULL::timestamp,
     0,
     NULL::timestamp,
     NULL,
     0,
     NULL::timestamp,
     RELAPSE_FLAG
FROM tx_diag_relapse
) k
GROUP BY k.ENCOUNTER_ID,
     k.SYS_SOID,
     k.HOSP_SCOPE_SOID
),
-- 指标3 分级证据补充（2026-11-11 用户拍板）：诊断名称判级之外，补病历文书（EMR）文本判级，任一命中即计。
-- 范围：该患者移植锚点 ~ 锚点+100 天内的住院病历文书（当次住院+再住院，按 PERSON_ID 关联）；
-- 判定：文书正文/标题中 GVHD（gvhd/移植物抗宿主）与分度词「近距离共现」（同句内 ≤60 字符）才计级——
--   Ⅳ度/grade4/重度/广泛型=4 → Ⅲ=3 → Ⅱ=2 → Ⅰ/轻度=1（
CASE 顺序重度优先，防罗马数字子串误匹配）；
-- 去重：同一例次多篇文书重复命中按最高级 MAX 聚合，与全表按移植例次统计口径一致。
-- 局限：文书分度多为器官分度（皮肤Ⅲ度等），同句任一≥Ⅲ度即计重度，可能高于整体总分级；
--       文书创建时间缺失的无法纳入。
gvhd_emr_grade AS (
SELECT
g.ENCOUNTER_ID,
g.SYS_SOID,
g.HOSP_SCOPE_SOID,
MAX(
CASE 
WHEN g.EMR_GRADE >= 3 
THEN 1 
ELSE 0 
END) AS SEV_100D_FLAG,
MAX(g.EMR_GRADE) AS MAX_GRADE,
MIN(g.EMR_AT) AS FIRST_EVID_AT
FROM (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
COALESCE(CAST(es.inp_emr_set_created_at AS timestamp),
     CAST(es.created_at AS timestamp)) AS EMR_AT,
COALESCE(CAST(ec.inp_emr_content_plain_text AS varchar),
     '') || ' ' || COALESCE(CAST(es.inp_emr_set_title AS varchar),
     '') AS TXT,
CASE
WHEN COALESCE(CAST(ec.inp_emr_content_plain_text AS varchar),
     '') || ' ' || COALESCE(CAST(es.inp_emr_set_title AS varchar),
     '')
~* '(gvhd|移植物抗宿主)[^。]{0,
    60}((Ⅳ|IV|ⅳ|4)\s*[度级]|grade\s*[4４]|重度|广泛型)|((Ⅳ|IV|ⅳ|4)\s*[度级]|grade\s*[4４]|重度|广泛型)[^。]{0,
    60}(gvhd|移植物抗宿主)' 
THEN 4
WHEN COALESCE(CAST(ec.inp_emr_content_plain_text AS varchar),
     '') || ' ' || COALESCE(CAST(es.inp_emr_set_title AS varchar),
     '')
~* '(gvhd|移植物抗宿主)[^。]{0,
    60}((Ⅲ|III|ⅲ|3)\s*[度级]|grade\s*[3３])|((Ⅲ|III|ⅲ|3)\s*[度级]|grade\s*[3３])[^。]{0,
    60}(gvhd|移植物抗宿主)' 
THEN 3
WHEN COALESCE(CAST(ec.inp_emr_content_plain_text AS varchar),
     '') || ' ' || COALESCE(CAST(es.inp_emr_set_title AS varchar),
     '')
~* '(gvhd|移植物抗宿主)[^。]{0,
    60}((Ⅱ|II|ⅱ|2)\s*[度级]|grade\s*[2２])|((Ⅱ|II|ⅱ|2)\s*[度级]|grade\s*[2２])[^。]{0,
    60}(gvhd|移植物抗宿主)' 
THEN 2
WHEN COALESCE(CAST(ec.inp_emr_content_plain_text AS varchar),
     '') || ' ' || COALESCE(CAST(es.inp_emr_set_title AS varchar),
     '')
~* '(gvhd|移植物抗宿主)[^。]{0,
    60}((Ⅰ|I|ⅰ|1)\s*[度级]|grade\s*[1１]|轻度|局限型)|((Ⅰ|I|ⅰ|1)\s*[度级]|grade\s*[1１]|轻度|局限型)[^。]{0,
    60}(gvhd|移植物抗宿主)' 
THEN 1
ELSE NULL
END AS EMR_GRADE
FROM base_p p
INNER JOIN ods_win60.inpatient_encounter ie2
ON CAST(ie2.person_id AS varchar) = CAST(p.PERSON_ID_SRC AS varchar)
INNER JOIN ods_win60.inpatient_emr_set es
ON ie2.encounter_id = es.encounter_id 
AND ie2.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
WHERE p.PERSON_ID_SRC IS NOT NULL
AND p.TX_ANCHOR IS NOT NULL
AND COALESCE(es.lake_del_flag,
     0) = 0
AND (ec.inp_emr_set_id IS NULL 
OR COALESCE(ec.lake_del_flag,
     0) = 0)
AND COALESCE(CAST(es.inp_emr_set_created_at AS timestamp),
     CAST(es.created_at AS timestamp))
BETWEEN p.TX_ANCHOR 
AND p.TX_ANCHOR + INTERVAL '100 days'
) g
GROUP BY g.ENCOUNTER_ID,
     g.SYS_SOID,
     g.HOSP_SCOPE_SOID
),
-- 指标5/7 复发证据扩展（2026-11-11 用户拍板·方案A）：病案诊断三层之外，补病历文书（EMR）文本复发判定——
-- 范围：移植锚点 ~ 锚点+365 天内该患者全部住院文书（当次+再住院，按 PERSON_ID 关联），文书时间为空不入；
-- 判定（整篇文书级）：先剔除「预测语境」（预防/抗复发、复发风险/可能/率/倾向）与「否定表述」
--   （未见/无/没有复发或疾病进展、no evidence of / without / negative for relapse），剔除后仍命中
--   「复发/疾病进展/relapse」才算——同篇文书既有肯定又有否定时以肯定为准（对齐字段级独立判定原则，防整篇误杀）；
-- 聚合：按移植例次去重，100 天窗（指标5 NRM 归因）与 365 天窗（指标7 DFS）分别输出标志。
-- 局限：病程「既往有复发史」类表述仍可能误命中（与病案层同样的已知局限）。
relapse_emr AS (
SELECT
g.ENCOUNTER_ID,
g.SYS_SOID,
g.HOSP_SCOPE_SOID,
MAX(
CASE 
WHEN g.EMR_AT <= g.TX_ANCHOR + INTERVAL '100 days' 
THEN 1 
ELSE 0 
END) AS RELAPSE_100D_EMR_FLAG,
MAX(
CASE 
WHEN g.EMR_AT <= g.TX_ANCHOR + INTERVAL '365 days' 
THEN 1 
ELSE 0 
END) AS RELAPSE_1Y_EMR_FLAG
FROM (
SELECT
p.ENCOUNTER_ID,
p.SYS_SOID,
p.HOSP_SCOPE_SOID,
p.TX_ANCHOR,
COALESCE(CAST(es.inp_emr_set_created_at AS timestamp),
     CAST(es.created_at AS timestamp)) AS EMR_AT,
CASE 
WHEN regexp_replace(
regexp_replace(
regexp_replace(
COALESCE(CAST(ec.inp_emr_content_plain_text AS varchar),
     '') || ' ' || COALESCE(CAST(es.inp_emr_set_title AS varchar),
     ''),
'(预防|抗)[^。，；]{0,
    4}复发|(复发|疾病进展)(风险|可能|率|倾向)',
     '',
     'g'),
'(未|无|没有|暂未见)[^。，；\s]{0,
    8}(复发|疾病进展)|(no\s+evidence\s+of|without|negative\s+for)\s+[^。，；.]{0,
    20}(relapse|progression)',
     '',
     'g'),
'复发|疾病进展|relapse|disease\s+progression|progressive\s+disease',
     '',
     'g')
<> regexp_replace(
regexp_replace(
COALESCE(CAST(ec.inp_emr_content_plain_text AS varchar),
     '') || ' ' || COALESCE(CAST(es.inp_emr_set_title AS varchar),
     ''),
'(预防|抗)[^。，；]{0,
    4}复发|(复发|疾病进展)(风险|可能|率|倾向)',
     '',
     'g'),
'(未|无|没有|暂未见)[^。，；\s]{0,
    8}(复发|疾病进展)|(no\s+evidence\s+of|without|negative\s+for)\s+[^。，；.]{0,
    20}(relapse|progression)',
     '',
     'g')
THEN 1 
ELSE 0 
END AS EMR_RELAPSE_HIT
FROM base_p p
INNER JOIN ods_win60.inpatient_encounter ie2
ON CAST(ie2.person_id AS varchar) = CAST(p.PERSON_ID_SRC AS varchar)
INNER JOIN ods_win60.inpatient_emr_set es
ON ie2.encounter_id = es.encounter_id 
AND ie2.hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id 
AND es.hospital_soid = ec.hospital_soid
WHERE p.PERSON_ID_SRC IS NOT NULL
AND p.TX_ANCHOR IS NOT NULL
AND COALESCE(es.lake_del_flag,
     0) = 0
AND (ec.inp_emr_set_id IS NULL 
OR COALESCE(ec.lake_del_flag,
     0) = 0)
AND COALESCE(CAST(es.inp_emr_set_created_at AS timestamp),
     CAST(es.created_at AS timestamp))
BETWEEN p.TX_ANCHOR 
AND p.TX_ANCHOR + INTERVAL '365 days'
) g
WHERE g.EMR_RELAPSE_HIT = 1
GROUP BY g.ENCOUNTER_ID,
     g.SYS_SOID,
     g.HOSP_SCOPE_SOID
)
SELECT
b.ENCOUNTER_ID,
b.SYS_SOID,
b.HOSP_SCOPE_SOID,
-- 指标1 适应证符合率：是否取得本次住院的诊断数据（有诊断=98175）
CASE 
WHEN COALESCE(b.DIAG_TOTAL_CNT,
     0) > 0 
THEN '98175' 
ELSE '98176' 
END AS INDIC_EVAL_FLAG,
-- 适应证评估时间：取本次住院首次入区时间（移植前）
b.ADMIT_AT AS INDIC_EVAL_AT,
-- 指标1：1=符合适应证；2=不符合适应证
CASE
WHEN b.INDICATION_MATCH_FLAG = '98175' 
THEN '1'
ELSE '2'
END AS INDIC_EVAL_NO,
-- 指标1：符合时记录命中的病种与诊断，不符合时记录原因
CASE
WHEN COALESCE(b.DIAG_TOTAL_CNT,
     0) = 0 
THEN '无诊断记录'
WHEN b.INDICATION_MATCH_FLAG = '98175' 
THEN
LEFT(CONCAT('符合适应证:',
     COALESCE(b.INDICATION_TYPE_NAME,
     ''),
     '[',
     COALESCE(b.INDICATION_DIAG_NAME,
     ''),
     ']'),
     128)
ELSE '诊断中无适应证病种'
END AS INDIC_UNFIT_REASON,
-- 指标3：急性GVHD 分级（2026-11-12 用户拍板）：诊断名称判级废弃，判级仅取 EMR 文书文本（病案侧 ACUTE_MAX_GRADE 恒空）——
-- 判到级别（Ⅰ~Ⅳ）记对应级别，发生但文书未分级记 '9'，未发生记 '0'
CASE
WHEN GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) >= 1
THEN CAST(GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) AS varchar)
WHEN COALESCE(gv.ACUTE_ANY_FLAG,
     0) = 1 
THEN '9'
ELSE '0'
END AS AGVHD_GRADE_CODE,
CASE
WHEN GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) >= 1
THEN CAST(GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) AS varchar)
WHEN COALESCE(gv.ACUTE_ANY_FLAG,
     0) = 1 
THEN '9'
ELSE '0'
END AS AGVHD_GRADE_NO,
CASE
WHEN GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) = 4 
THEN '急性GVHD（Ⅳ度）'
WHEN GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) = 3 
THEN '急性GVHD（Ⅲ度）'
WHEN GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) = 2 
THEN '急性GVHD（Ⅱ度）'
WHEN GREATEST(COALESCE(gv.ACUTE_MAX_GRADE,
     0),
     COALESCE(emr.MAX_GRADE,
     0)) = 1 
THEN '急性GVHD（Ⅰ度）'
WHEN COALESCE(gv.ACUTE_ANY_FLAG,
     0) = 1 
THEN '急性GVHD（未分级）'
ELSE '无'
END AS AGVHD_GRADE_NAME,
-- 急性GVHD 首次出现时间：优先病案首页诊断口径（同次住院=出院日期、再入院=入院日期），无结构化诊断时取 EMR 文本首次命中分度时间
COALESCE(gv.ACUTE_AT,
     emr.FIRST_EVID_AT) AS AGVHD_ONSET_AT,
-- 慢性GVHD 首次确诊时间（指标4 用）：移植后第 100 天起（不设上限）病案首页诊断中最早一次，未命中即为 NULL
gv.CHRONIC_AT AS CGVHD_DIAGNOSIS_AT,
-- 指标1 分子标志：全部诊断中命中适应证病种=98175，否则98176
CASE 
WHEN b.INDICATION_MATCH_FLAG = '98175' 
THEN '98175' 
ELSE '98176' 
END AS INDICATION_OK_FLAG,
-- 指标3 分子（2026-11-12 用户拍板）：病案侧 ∪ 病历侧，任一命中即计（
OR）——
-- 病案编码 T86000X003 判急性GVHD 且移植后 100 天内（gv.ACUTE_ANY_FLAG），
-- 或 EMR 病历文书文本判级 ≥Ⅲ 度（emr.SEV_100D_FLAG）；诊断名称不作分级依据。
CASE
WHEN COALESCE(gv.ACUTE_ANY_FLAG,
     0) = 1 
OR COALESCE(emr.SEV_100D_FLAG,
     0) = 1 
THEN '98175' 
ELSE '98176'
END AS SEV_AGVHD_100D_FLAG,
-- 指标4 分子：移植后第 100 天起（不设上限）发生慢性GVHD，按移植例次计 1 次
CASE
WHEN COALESCE(gv.CHRONIC_ANY_FLAG,
     0) = 1 
THEN '98175' 
ELSE '98176'
END AS CGVHD_FLAG,
-- 指标5 分子：移植日起 100 天内死亡（跨住院认定）且病案未见复发/疾病进展。
-- 时间窗（含下界 >= 移植锚点、上界 <= 锚点+100 天）在 death_100d 中完成。
CASE
WHEN dd.DEATH_AT_100D IS NOT NULL
AND COALESCE(gv.RELAPSE_100D_FLAG,
     0) = 0
AND COALESCE(rle.RELAPSE_100D_EMR_FLAG,
     0) = 0
THEN '98175' 
ELSE '98176'
END AS NRM_100D_FLAG,
-- 死因分类（暂缓项补口径，2026-11-11）：改三分类，与 NRM_100D_FLAG 同源（100天跨住院死亡认定 + 复发排除）——
-- 复发证据=病案诊断（编码/名称/医生诊断/病理描述）∪ 病历文书文本（2026-11-11 方案A 扩展）；
-- 100天内死亡且两级证据均未见复发 = 非复发死亡（NRM/1）；100天内死亡且任一级见复发证据 = 复发死亡（RELAPSE/2）；
-- 100天内无死亡认定 = 存活（ALIVE/0）。修复原「只按本次住院死亡两分、跨住院死亡显示存活」的缺陷。
CASE
WHEN dd.DEATH_AT_100D IS NOT NULL
AND COALESCE(gv.RELAPSE_100D_FLAG,
     0) = 0
AND COALESCE(rle.RELAPSE_100D_EMR_FLAG,
     0) = 0 
THEN 'NRM'
WHEN dd.DEATH_AT_100D IS NOT NULL 
THEN 'RELAPSE'
ELSE 'ALIVE'
END AS DEATH_CAUSE_CLS_CODE,
CASE
WHEN dd.DEATH_AT_100D IS NOT NULL
AND COALESCE(gv.RELAPSE_100D_FLAG,
     0) = 0
AND COALESCE(rle.RELAPSE_100D_EMR_FLAG,
     0) = 0 
THEN '1'
WHEN dd.DEATH_AT_100D IS NOT NULL 
THEN '2'
ELSE '0'
END AS DEATH_CAUSE_CLS_NO,
CASE
WHEN dd.DEATH_AT_100D IS NOT NULL
AND COALESCE(gv.RELAPSE_100D_FLAG,
     0) = 0
AND COALESCE(rle.RELAPSE_100D_EMR_FLAG,
     0) = 0 
THEN '非复发死亡'
WHEN dd.DEATH_AT_100D IS NOT NULL 
THEN '复发死亡'
ELSE '存活'
END AS DEATH_CAUSE_CLS_NAME,
-- 指标6 分母标志：术后满 1 年随访期（移植锚点 + 365 天 <= 观察终点 CURRENT_DATE）
CASE
WHEN b.TX_ANCHOR IS NOT NULL
AND b.TX_ANCHOR + INTERVAL '365 days' <= CAST(CURRENT_DATE AS timestamp)
THEN '98175' 
ELSE '98176'
END AS OS_FOLLOWUP_1Y_FLAG,
-- 指标6 分子标志：满 1 年随访期且满 1 年后仍有住院/门诊就诊记录；
-- 无就诊记录视为失访，按未存活统计（指南要求）
CASE
WHEN b.TX_ANCHOR IS NOT NULL
AND b.TX_ANCHOR + INTERVAL '365 days' <= CAST(CURRENT_DATE AS timestamp)
AND COALESCE(v1.VISIT_AFTER_1Y_FLAG,
     0) = 1
THEN '98175' 
ELSE '98176'
END AS OS_1Y_SURVIVE_FLAG,
-- 指标7 分子标志：满 1 年随访期且 1 年内存活（有接触）且病案+病历文书均未见复发/疾病进展证据（无病存活）。
-- 复发证据（2026-11-11 方案A 扩展）=病案诊断三层 ∪ EMR 文书文本（relapse_emr.RELAPSE_1Y_EMR_FLAG）。
-- 复发证据时间缺失的不予排除（与指标5 口径一致）；「血液学恢复/完全供体嵌合」由
-- 指标2 造血重建标志（ENGRAFT_100D_FLAG）承载，此处不重复判定。
CASE
WHEN b.TX_ANCHOR IS NOT NULL
AND b.TX_ANCHOR + INTERVAL '365 days' <= CAST(CURRENT_DATE AS timestamp)
AND COALESCE(v1.VISIT_AFTER_1Y_FLAG,
     0) = 1
AND COALESCE(rel1y.RELAPSE_1Y_FLAG,
     0) = 0
AND COALESCE(rle.RELAPSE_1Y_EMR_FLAG,
     0) = 0
THEN '98175' 
ELSE '98176'
END AS DFS_1Y_SURVIVE_FLAG
FROM base_p b
LEFT JOIN gvhd_p gv
ON b.ENCOUNTER_ID = gv.ENCOUNTER_ID
AND b.SYS_SOID = gv.SYS_SOID
AND b.HOSP_SCOPE_SOID = gv.HOSP_SCOPE_SOID
LEFT JOIN gvhd_emr_grade emr
ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
AND b.SYS_SOID = emr.SYS_SOID
AND b.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID
LEFT JOIN relapse_emr rle
ON b.ENCOUNTER_ID = rle.ENCOUNTER_ID
AND b.SYS_SOID = rle.SYS_SOID
AND b.HOSP_SCOPE_SOID = rle.HOSP_SCOPE_SOID
LEFT JOIN death_100d dd
ON b.ENCOUNTER_ID = dd.ENCOUNTER_ID
AND b.SYS_SOID = dd.SYS_SOID
AND b.HOSP_SCOPE_SOID = dd.HOSP_SCOPE_SOID
LEFT JOIN visit_1y_p v1
ON b.ENCOUNTER_ID = v1.ENCOUNTER_ID
AND b.SYS_SOID = v1.SYS_SOID
AND b.HOSP_SCOPE_SOID = v1.HOSP_SCOPE_SOID
LEFT JOIN tx_diag_relapse_1y rel1y
ON b.ENCOUNTER_ID = rel1y.ENCOUNTER_ID
AND b.SYS_SOID = rel1y.SYS_SOID
AND b.HOSP_SCOPE_SOID = rel1y.HOSP_SCOPE_SOID
;
CREATE INDEX idx_tmp_hsct_qctag_surg_rpt_05_emr_key
ON tmp.tmp_hsct_qctag_surg_rpt_05_emr (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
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
DISCH_PAT_FLAG varchar(8),
HOSPITAL_STAY_DAYS numeric(9,
    2),
DISCH_OCC_BED_DAYS numeric(9,
    2),
INP_TOTAL_FEE_AMT numeric(19,
    4),
INP_DRUG_FEE_AMT numeric(19,
    4),
INDIC_EVAL_FLAG varchar(8),
INDIC_EVAL_AT timestamp,
INDIC_EVAL_NO varchar(64),
INDIC_UNFIT_REASON varchar(128),
ENGRAFTMENT_AT timestamp,
ANC_COUNT_VAL numeric(9,
    2),
PLT_COUNT_VAL numeric(9,
    2),
BLOOD_STB_DAY numeric(9,
    2),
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
OS_FOLLOWUP_1Y_FLAG varchar(8),
OS_1Y_SURVIVE_FLAG varchar(8),
DFS_1Y_SURVIVE_FLAG varchar(8),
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
     TRANSPLANT_AT,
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
     SURG_EXEC_ID,
     SURGERY_FLAG,
     AHSCT_SURGERY_FLAG,
     DISCH_PAT_FLAG,
     HOSPITAL_STAY_DAYS,
     DISCH_OCC_BED_DAYS,
     INP_TOTAL_FEE_AMT,
     INP_DRUG_FEE_AMT,
     INDIC_EVAL_FLAG,
     INDIC_EVAL_AT,
     INDIC_EVAL_NO,
     INDIC_UNFIT_REASON,
     ENGRAFTMENT_AT,
     ANC_COUNT_VAL,
     PLT_COUNT_VAL,
     BLOOD_STB_DAY,
     AGVHD_GRADE_CODE,
     AGVHD_GRADE_NO,
     AGVHD_GRADE_NAME,
     AGVHD_ONSET_AT,
     CGVHD_DIAGNOSIS_AT,
     INDICATION_OK_FLAG,
     ENGRAFT_100D_FLAG,
     SEV_AGVHD_100D_FLAG,
     CGVHD_FLAG,
     DISCH_DEATH_FLAG,
     NRM_100D_FLAG,
     DEATH_AT,
     DEATH_CAUSE_CLS_CODE,
     DEATH_CAUSE_CLS_NO,
     DEATH_CAUSE_CLS_NAME,
     OS_FOLLOWUP_1Y_FLAG,
     OS_1Y_SURVIVE_FLAG,
     DFS_1Y_SURVIVE_FLAG,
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
b.DISCH_PAT_FLAG,
b.HOSPITAL_STAY_DAYS,
b.DISCH_OCC_BED_DAYS,
fee.INP_TOTAL_FEE_AMT AS INP_TOTAL_FEE_AMT,
fee.INP_DRUG_FEE_AMT AS INP_DRUG_FEE_AMT,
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
emr.OS_FOLLOWUP_1Y_FLAG,
emr.OS_1Y_SURVIVE_FLAG,
emr.DFS_1Y_SURVIVE_FLAG,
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
DELETE 
FROM public.HSCT_QCTAG_SURG_RPT t
USING tmp.tmp_hsct_qctag_surg_rpt_main m
WHERE t.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND t.SYS_SOID = m.SYS_SOID 
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;
INSERT INTO public.HSCT_QCTAG_SURG_RPT
(
ENCOUNTER_ID,
     -- 就诊标识
ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
PERSON_ID,
     -- 个人信息标识
FULL_NAME,
     -- 姓名
BIRTH_DATE,
     -- 出生日期
GENDER_CODE,
     -- 性别代码
GENDER_NO,
     -- 性别编码
GENDER_NAME,
     -- 性别名称
TRANSPLANT_AT,
     -- 移植日期
ADMIT_AT,
     -- 入院时间
ADMIT_DEPT_ID,
     -- 入院科室标识
ADMIT_DEPT_NO,
     -- 入院科室编码
ADMIT_DEPT_NAME,
     -- 入院科室名称
DISCHARGE_AT,
     -- 出院时间
DISCH_DEPT_ID,
     -- 出院科室标识
DISCH_DEPT_NO,
     -- 出院科室编码
DISCH_DEPT_NAME,
     -- 出院科室名称
ATTENDING_DOCTOR_ID,
     -- 主治医生标识
ATTENDING_DOCTOR_NO,
     -- 主治医生工号
ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
PRIMARY_DIAG_NO,
     -- 主诊断编码
PRIMARY_DIAG_NAME,
     -- 主诊断名称
SURG_START_AT,
     -- 手术开始时间
SURG_END_AT,
     -- 手术结束时间
SURG_OPRT_CODE,
     -- 主手术操作代码
SURG_OPRT_NO,
     -- 主手术操作编码
SURG_OPRT_NAME,
     -- 主手术操作名称
SURG_EXEC_ID,
     -- 手术执行记录标识
SURGERY_FLAG,
     -- 手术标志
AHSCT_SURGERY_FLAG,
     -- 异基因造血干细胞移植手术标志
HOSPITAL_STAY_DAYS,
     -- 实际在院住院天数
DISCH_OCC_BED_DAYS,
     -- 出院占床日数
INP_TOTAL_FEE_AMT,
     -- 住院总费用金额
INP_DRUG_FEE_AMT,
     -- 住院药品费用金额
INDIC_EVAL_FLAG,
     -- 适应证评估标志
INDIC_EVAL_AT,
     -- 适应证评估日期
INDIC_EVAL_NO,
     -- 适应证评估结果
INDIC_UNFIT_REASON,
     -- 适应证不符合原因
ENGRAFTMENT_AT,
     -- 造血重建达标时间
ANC_COUNT_VAL,
     -- 外周血中性粒细胞值
PLT_COUNT_VAL,
     -- 血小板计数值
BLOOD_STB_DAY,
     -- 血象连续稳定天数
AGVHD_GRADE_CODE,
     -- 急性GVHD分级代码
AGVHD_GRADE_NO,
     -- 急性GVHD分级编码
AGVHD_GRADE_NAME,
     -- 急性GVHD分级名称
AGVHD_ONSET_AT,
     -- 急性GVHD发生时间
CGVHD_DIAGNOSIS_AT,
     -- 慢性GVHD诊断时间
INDICATION_OK_FLAG,
     -- 适应证正确标志
ENGRAFT_100D_FLAG,
     -- 术后100天内造血重建标志
SEV_AGVHD_100D_FLAG,
     -- 重度急性GVHD标志
CGVHD_FLAG,
     -- 慢性GVHD标志
DISCH_DEATH_FLAG,
     -- 出院方式为死亡标志
NRM_100D_FLAG,
     -- 术后100天内非复发死亡标志
DEATH_AT,
     -- 死亡时间
DEATH_CAUSE_CLS_CODE,
     -- 死因分类代码
DEATH_CAUSE_CLS_NO,
     -- 死因分类编码
DEATH_CAUSE_CLS_NAME,
     -- 死因分类名称
CURRENT_STATUS,
     -- 当前记录状态
HOSPITAL_AREA_ID,
     -- 院区标识
HOSPITAL_AREA_NO,
     -- 院区编码
HOSP_SCOPE_SOID,
     -- 医疗机构SOID
HOSPITAL_SOID,
     -- 医院SOID
SYS_SOID,
     -- 系统SOID
IS_DEL,
     -- 逻辑删除
CREATED_AT,
     -- 创建日期时间
MODIFIED_AT,
     -- 最后修改日期时间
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
LOCAL_TABLE_CREATED_AT -- 本地入库时间
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.TRANSPLANT_AT AS TRANSPLANT_AT,
     -- 移植日期
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
     -- 入院科室标识
f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
     -- 入院科室编码
f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
     -- 入院科室名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室标识
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编码
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
     -- 主治医生标识
f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
     -- 主治医生工号
f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
     -- 主诊断编码
f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
     -- 主诊断名称
f.SURG_START_AT AS SURG_START_AT,
     -- 手术开始时间
f.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
f.SURG_OPRT_CODE AS SURG_OPRT_CODE,
     -- 主手术操作代码
f.SURG_OPRT_NO AS SURG_OPRT_NO,
     -- 主手术操作编码
f.SURG_OPRT_NAME AS SURG_OPRT_NAME,
     -- 主手术操作名称
f.SURG_EXEC_ID AS SURG_EXEC_ID,
     -- 手术执行记录标识
f.SURGERY_FLAG AS SURGERY_FLAG,
     -- 手术标志
f.AHSCT_SURGERY_FLAG AS AHSCT_SURGERY_FLAG,
     -- 异基因造血干细胞移植手术标志
f.HOSPITAL_STAY_DAYS AS HOSPITAL_STAY_DAYS,
     -- 实际在院住院天数
f.DISCH_OCC_BED_DAYS AS DISCH_OCC_BED_DAYS,
     -- 出院占床日数
f.INP_TOTAL_FEE_AMT AS INP_TOTAL_FEE_AMT,
     -- 住院总费用金额
f.INP_DRUG_FEE_AMT AS INP_DRUG_FEE_AMT,
     -- 住院药品费用金额
f.INDIC_EVAL_FLAG AS INDIC_EVAL_FLAG,
     -- 适应证评估标志
f.INDIC_EVAL_AT AS INDIC_EVAL_AT,
     -- 适应证评估日期
f.INDIC_EVAL_NO AS INDIC_EVAL_NO,
     -- 适应证评估结果
f.INDIC_UNFIT_REASON AS INDIC_UNFIT_REASON,
     -- 适应证不符合原因
f.ENGRAFTMENT_AT AS ENGRAFTMENT_AT,
     -- 造血重建达标时间
f.ANC_COUNT_VAL AS ANC_COUNT_VAL,
     -- 外周血中性粒细胞值
f.PLT_COUNT_VAL AS PLT_COUNT_VAL,
     -- 血小板计数值
f.BLOOD_STB_DAY AS BLOOD_STB_DAY,
     -- 血象连续稳定天数
f.AGVHD_GRADE_CODE AS AGVHD_GRADE_CODE,
     -- 急性GVHD分级代码
f.AGVHD_GRADE_NO AS AGVHD_GRADE_NO,
     -- 急性GVHD分级编码
f.AGVHD_GRADE_NAME AS AGVHD_GRADE_NAME,
     -- 急性GVHD分级名称
f.AGVHD_ONSET_AT AS AGVHD_ONSET_AT,
     -- 急性GVHD发生时间
f.CGVHD_DIAGNOSIS_AT AS CGVHD_DIAGNOSIS_AT,
     -- 慢性GVHD诊断时间
f.INDICATION_OK_FLAG AS INDICATION_OK_FLAG,
     -- 适应证正确标志
f.ENGRAFT_100D_FLAG AS ENGRAFT_100D_FLAG,
     -- 术后100天内造血重建标志
f.SEV_AGVHD_100D_FLAG AS SEV_AGVHD_100D_FLAG,
     -- 重度急性GVHD标志
f.CGVHD_FLAG AS CGVHD_FLAG,
     -- 慢性GVHD标志
f.DISCH_DEATH_FLAG AS DISCH_DEATH_FLAG,
     -- 出院方式为死亡标志
f.NRM_100D_FLAG AS NRM_100D_FLAG,
     -- 术后100天内非复发死亡标志
f.DEATH_AT AS DEATH_AT,
     -- 死亡时间
f.DEATH_CAUSE_CLS_CODE AS DEATH_CAUSE_CLS_CODE,
     -- 死因分类代码
f.DEATH_CAUSE_CLS_NO AS DEATH_CAUSE_CLS_NO,
     -- 死因分类编码
f.DEATH_CAUSE_CLS_NAME AS DEATH_CAUSE_CLS_NAME,
     -- 死因分类名称
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
```

