# 作业: 疼痛专业_60 - SQL脚本

共 3 个子作业

## 子作业 1 (job500792070022621187 - PAIN_QCTAG_FOLLOWUP_60)

目标表：PUBLIC.PAIN_QCTAG_FOLLOWUP


```sql
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_main;
CREATE TABLE tmp.tmp_pain_qctag_followup_main (
encounter_id numeric(19,
    0) NOT NULL,
PRIMARY KEY (encounter_id)
) DISTRIBUTED BY (encounter_id);
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_00_sf_patient_key;
CREATE TABLE tmp.tmp_pain_qctag_followup_00_sf_patient_key (
pat_id bigint NOT NULL,
encounter_id numeric,
lake_modified_at timestamp,
PRIMARY KEY (pat_id)
) DISTRIBUTED BY (pat_id);
CREATE INDEX idx_pain_qctag_followup_00_sf_patient_key_enc ON tmp.tmp_pain_qctag_followup_00_sf_patient_key (encounter_id);
-- 随访首页序号规范化后再等值关联住院就诊
INSERT INTO tmp.tmp_pain_qctag_followup_00_sf_patient_key
(
pat_id,
encounter_id,
lake_modified_at
)
SELECT pat.id,
CASE 
WHEN BTRIM(pat.zy_syxh) ~ '^[+-]?([0-9]+([.][0-9]*)?|[.][0-9]+)([Ee][+-]?[0-9]{1,
    4})?$' 
THEN CAST(BTRIM(pat.zy_syxh) AS NUMERIC) 
END,
     pat.lake_modified_at
FROM ods_sf.p_biz_patient pat
WHERE pat.zy_syxh IS NOT NULL;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_00_sf_changes;
CREATE TABLE tmp.tmp_pain_qctag_followup_00_sf_changes (
encounter_id numeric
) DISTRIBUTED BY (encounter_id);
CREATE INDEX idx_pain_qctag_followup_00_sf_changes_enc ON tmp.tmp_pain_qctag_followup_00_sf_changes (encounter_id);
INSERT INTO tmp.tmp_pain_qctag_followup_00_sf_changes
(
encounter_id
)
SELECT DISTINCT pat.encounter_id
FROM tmp.tmp_pain_qctag_followup_00_sf_patient_key pat
LEFT JOIN ods_sf.p_visit_record rec ON rec.biz_patid = pat.pat_id
LEFT JOIN ods_sf.p_visit_plan_patient pp ON pp.plan_patient_code = rec.biz_code 
AND pp.biz_patid = rec.biz_patid
WHERE pat.encounter_id IS NOT NULL
AND (pat.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR rec.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME});
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_00_due;
CREATE TABLE tmp.tmp_pain_qctag_followup_00_due (
encounter_id numeric
) DISTRIBUTED BY (encounter_id);
CREATE INDEX idx_pain_qctag_followup_00_due_enc ON tmp.tmp_pain_qctag_followup_00_due (encounter_id);
-- 观察窗到期可触发重算，无须等待 ODS 行再次变更
INSERT INTO tmp.tmp_pain_qctag_followup_00_due
(
encounter_id
)
SELECT
CASE 
WHEN t.ENCOUNTER_ID ~ '^[0-9]+$' 
THEN CAST(t.ENCOUNTER_ID AS NUMERIC) 
END
FROM public.PAIN_QCTAG_FOLLOWUP t
WHERE t.SYS_SOID = 'WIN60' 
AND t.FOLLOWUP_7D_FLAG IS NULL
AND t.DISCHARGE_AT + INTERVAL '7 days' >= ${QCTAG_INCREMENT_TIME}
AND t.DISCHARGE_AT + INTERVAL '7 days' <= CURRENT_TIMESTAMP;
INSERT INTO tmp.tmp_pain_qctag_followup_main
(
encounter_id
)
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inpatient_record ir ON ir.encounter_id = ie.encounter_id
WHERE ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inpatient_participant part ON part.encounter_id = ie.encounter_id
WHERE part.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = ie.encounter_id
WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.chart_main cm ON cm.encounter_id = ie.encounter_id
WHERE cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inpatient_participant part ON part.encounter_id = ie.encounter_id
JOIN ods_win60.employee_info emp ON emp.employee_id = part.employee_id
WHERE emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.organization dept ON dept.org_id = ie.current_dept_id
WHERE dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.chart_main cm ON cm.encounter_id = ie.encounter_id
JOIN ods_win60.chart_item_value civ ON civ.chart_main_id = cm.chart_main_id
WHERE civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN tmp.tmp_pain_qctag_followup_00_sf_changes sk ON sk.encounter_id = ie.encounter_id
UNION
SELECT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
JOIN tmp.tmp_pain_qctag_followup_00_due exp ON exp.encounter_id = ie.encounter_id;
ANALYZE tmp.tmp_pain_qctag_followup_main;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_01_doctor;
CREATE TABLE tmp.tmp_pain_qctag_followup_01_doctor (
encounter_id numeric(19,
    0) NOT NULL,
employee_id numeric(19,
    0),
employee_no varchar(64),
employee_name varchar(256),
PRIMARY KEY (encounter_id)
) DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_pain_qctag_followup_01_doctor
(
encounter_id,
employee_id,
employee_no,
employee_name
)
SELECT DISTINCT ON (k.encounter_id)
k.encounter_id,
     part.employee_id,
     emp.employee_no,
     emp.employee_name
FROM tmp.tmp_pain_qctag_followup_main k
JOIN ods_win60.inpatient_participant part ON part.encounter_id = k.encounter_id
LEFT JOIN ods_win60.employee_info emp ON emp.employee_id = part.employee_id
WHERE part.is_del = 0 
AND part.inpat_participant_type_code = 1000096
ORDER BY k.encounter_id,
     part.participant_at DESC NULLS LAST,
     part.inpat_participant_id DESC;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_02_cohort;
CREATE TABLE tmp.tmp_pain_qctag_followup_02_cohort (
encounter_id numeric(19,
    0) NOT NULL,
PRIMARY KEY (encounter_id)
) DISTRIBUTED BY (encounter_id);
-- 工作簿第 37 行 IP_WDO_DIS_PAT_CNT_CANPAIN_MODSEV 中重度癌症疼痛出院人次
INSERT INTO tmp.tmp_pain_qctag_followup_02_cohort
(
encounter_id
)
SELECT m.encounter_id
FROM tmp.tmp_pain_qctag_followup_main k
JOIN ods_win60.inpatient_encounter m ON m.encounter_id = k.encounter_id
WHERE m.IS_DEL = 0
AND m.INPATIENT_STATUS IN ('980163',
     '959658')
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (a1.DIAGNOSIS_NO like 'R52.1%' 
OR a1.DIAGNOSIS_NO  like 'R52.2%' 
OR a1.DIAGNOSIS_NO  like 'R52.9%')
)
AND  EXISTS (
SELECT 1
FROM ods_win60.chart_item_value civ
INNER JOIN ods_win60.chart_main cm
ON cm.CHART_MAIN_ID = civ.CHART_MAIN_ID
AND cm.HOSPITAL_SOID = civ.HOSPITAL_SOID
AND cm.IS_DEL = 0
WHERE   cm.ENCOUNTER_ID = m.ENCOUNTER_ID
AND civ.IS_DEL = 0
AND civ.CHART_ITEM_NAME ~ 'VAS|NRS'
AND civ.CHART_ASSESS_ITEM_OPTION_SCORE::text ~ '^[0-9]+(\.[0-9]+)?$'
AND CAST(civ.CHART_ASSESS_ITEM_OPTION_SCORE AS NUMERIC) >= 4
);
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_04_record;
CREATE TABLE tmp.tmp_pain_qctag_followup_04_record (
encounter_id numeric(19,
    0) NOT NULL,
id bigint NOT NULL,
record_code varchar(100),
visit_date date,
completed_at timestamp,
exec_status smallint,
within_window boolean,
created_at timestamp,
modified_at timestamp,
lake_modified_at timestamp,
PRIMARY KEY (encounter_id,
     id)
) DISTRIBUTED BY (encounter_id);
-- 工作簿第 36 行 IP_IFW_VST_PAT_CNT_CANPAIN_MODSEV_7D 出院7天内完成随访的中重度癌症疼痛人次
INSERT INTO tmp.tmp_pain_qctag_followup_04_record
(
encounter_id,
id,
record_code,
visit_date,
completed_at,
exec_status,
within_window,
created_at,
modified_at,
lake_modified_at
)
SELECT
k.encounter_id,
rec.id,
rec.record_code,
rec.visit_date,
pp.actual_visit_date,
rec.exec_status,
pp.actual_visit_date >= ie.discharged_from_hospital_at
AND pp.actual_visit_date <= ie.discharged_from_hospital_at + INTERVAL '7 days',
rec.create_time,
rec.update_time,
rec.lake_modified_at
FROM tmp.tmp_pain_qctag_followup_main k
JOIN tmp.tmp_pain_qctag_followup_02_cohort pop ON pop.encounter_id = k.encounter_id
JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = k.encounter_id
JOIN tmp.tmp_pain_qctag_followup_00_sf_patient_key pat ON pat.encounter_id = k.encounter_id
JOIN ods_sf.p_visit_record rec ON rec.biz_patid = pat.pat_id
LEFT JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = rec.biz_patid
AND pp.plan_patient_code = rec.biz_code
AND pp.business_id = k.encounter_id
AND pp.is_delete = 0 
AND rec.biz_type = 1 
AND rec.exec_status = 1
WHERE rec.is_delete = 0;
ANALYZE tmp.tmp_pain_qctag_followup_04_record;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_05_record_pick;
CREATE TABLE tmp.tmp_pain_qctag_followup_05_record_pick (
encounter_id numeric(19,
    0) NOT NULL,
id bigint,
record_code varchar(100),
visit_date date,
completed_at timestamp,
exec_status smallint,
within_window boolean,
created_at timestamp,
modified_at timestamp,
lake_modified_at timestamp,
PRIMARY KEY (encounter_id)
) DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_pain_qctag_followup_05_record_pick
(
encounter_id,
id,
record_code,
visit_date,
completed_at,
exec_status,
within_window,
created_at,
modified_at,
lake_modified_at
)
SELECT DISTINCT ON (r.encounter_id)
r.encounter_id,
     r.id,
     r.record_code,
     r.visit_date,
     r.completed_at,
     r.exec_status,
     r.within_window,
     r.created_at,
     r.modified_at,
     r.lake_modified_at
FROM tmp.tmp_pain_qctag_followup_04_record r
ORDER BY r.encounter_id,
     r.within_window DESC NULLS LAST,
CASE 
WHEN r.exec_status = 1 
THEN 0 
ELSE 1 
END,
r.completed_at ASC NULLS LAST,
     r.visit_date ASC NULLS LAST,
     r.id;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_06_unconfirmed;
CREATE TABLE tmp.tmp_pain_qctag_followup_06_unconfirmed (
encounter_id numeric(19,
    0) NOT NULL,
PRIMARY KEY (encounter_id)
) DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_pain_qctag_followup_06_unconfirmed
(
encounter_id
)
SELECT DISTINCT k.encounter_id
FROM tmp.tmp_pain_qctag_followup_main k
JOIN tmp.tmp_pain_qctag_followup_04_record r ON r.encounter_id = k.encounter_id
WHERE r.exec_status = 1 
AND r.completed_at IS NULL;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_07_visit;
CREATE TABLE tmp.tmp_pain_qctag_followup_07_visit (
encounter_id varchar(64) NOT NULL,
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
followup_rec_id varchar(64),
followup_rec_no varchar(64),
followup_at timestamp,
discharge_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
attending_doctor_id varchar(64),
attending_doctor_no varchar(64),
attending_doctor_name varchar(128),
followup_type_code varchar(64),
followup_type_no varchar(64),
followup_type_name varchar(128),
followup_doctor_id varchar(128),
followup_doctor_no varchar(64),
followup_doctor_name varchar(128),
followup_days numeric(9,
    2),
followup_7d_flag varchar(8),
modsev_flag varchar(8),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (encounter_id)
) DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_pain_qctag_followup_07_visit
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
discharge_at,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
current_status,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
followup_rec_id,
followup_rec_no,
followup_at,
dept_id,
dept_no,
dept_name,
followup_days,
followup_7d_flag,
modsev_flag,
followup_type_code,
followup_type_no,
followup_type_name,
followup_doctor_id,
followup_doctor_no,
followup_doctor_name
)
SELECT
CAST(k.encounter_id AS VARCHAR) AS encounter_id,
CAST(ie.encounter_type_code AS VARCHAR) AS encounter_type_code,
ev.value_no AS encounter_type_no,
ev.value_desc AS encounter_type_name,
CAST(COALESCE(ir.person_id,
     ie.person_id) AS VARCHAR) AS person_id,
LEFT(COALESCE(ir.full_name,
     ie.full_name),
     128) AS full_name,
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS birth_date,
CAST(ie.gender_code AS VARCHAR) AS gender_code,
gv.value_no AS gender_no,
gv.value_desc AS gender_name,
ie.discharged_from_hospital_at AS discharge_at,
CAST(d.employee_id AS VARCHAR) AS attending_doctor_id,
d.employee_no AS attending_doctor_no,
LEFT(d.employee_name,
     128) AS attending_doctor_name,
CAST(hos.id AS VARCHAR) AS hospital_area_id,
LEFT(hos.code,
     64) AS hospital_area_no,
COALESCE(CAST(org.id AS VARCHAR),
     CAST(ie.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
CAST(org.id AS VARCHAR) AS hospital_soid,
'1' AS current_status,
'WIN60' AS sys_soid,
0 AS is_del,
COALESCE(r.created_at,
     ie.created_at) AS created_at,
COALESCE(r.modified_at,
     ie.modified_at) AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(ie.lake_modified_at AS VARCHAR) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR) AS local_table_created_at,
CAST(r.id AS VARCHAR) AS followup_rec_id,
LEFT(r.record_code,
     64) AS followup_rec_no,
r.completed_at AS followup_at,
CAST(ie.current_dept_id AS VARCHAR) AS dept_id,
LEFT(COALESCE(dc.org_no,
     ie.current_dept_no),
     32) AS dept_no,
LEFT(COALESCE(dc.org_name,
     ie.current_dept_name),
     64) AS dept_name,
EXTRACT(EPOCH 
FROM (r.completed_at - ie.discharged_from_hospital_at)) / 86400.0 AS followup_days,
CASE 
WHEN r.within_window 
THEN '98175'
WHEN u.encounter_id IS NOT NULL 
OR CURRENT_TIMESTAMP < ie.discharged_from_hospital_at + INTERVAL '7 days' 
THEN NULL
ELSE '98176' 
END AS followup_7d_flag,
'98175' AS modsev_flag,
NULL::VARCHAR AS followup_type_code,
NULL::VARCHAR AS followup_type_no,
NULL::VARCHAR AS followup_type_name,
NULL::VARCHAR AS followup_doctor_id,
NULL::VARCHAR AS followup_doctor_no,
NULL::VARCHAR AS followup_doctor_name
FROM tmp.tmp_pain_qctag_followup_main k
JOIN tmp.tmp_pain_qctag_followup_02_cohort pop ON pop.encounter_id = k.encounter_id
JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = k.encounter_id
LEFT JOIN ods_win60.inpatient_record ir ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid 
AND ir.is_del = 0
LEFT JOIN ods_win60.organization dc ON dc.org_id = ie.current_dept_id
AND dc.hospital_soid = ie.hospital_soid 
AND dc.is_del = 0
LEFT JOIN tmp.tmp_pain_qctag_followup_01_doctor d ON d.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
LEFT JOIN public.value_set ev ON CAST(ie.encounter_type_code AS VARCHAR) = ev.value_id
LEFT JOIN public.value_set gv ON CAST(ie.gender_code AS VARCHAR) = gv.value_id
LEFT JOIN tmp.tmp_pain_qctag_followup_05_record_pick r ON r.encounter_id = k.encounter_id
LEFT JOIN tmp.tmp_pain_qctag_followup_06_unconfirmed u ON u.encounter_id = k.encounter_id;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_99_final;
CREATE TABLE tmp.tmp_pain_qctag_followup_99_final (
encounter_id varchar(64) NOT NULL,
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
followup_rec_id varchar(64),
followup_rec_no varchar(64),
followup_at timestamp,
discharge_at timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
attending_doctor_id varchar(64),
attending_doctor_no varchar(64),
attending_doctor_name varchar(128),
followup_type_code varchar(64),
followup_type_no varchar(64),
followup_type_name varchar(128),
followup_doctor_id varchar(128),
followup_doctor_no varchar(64),
followup_doctor_name varchar(128),
followup_days numeric(9,
    2),
followup_7d_flag varchar(8),
modsev_flag varchar(8),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64) NOT NULL,
hospital_soid varchar(64),
sys_soid varchar(64) NOT NULL,
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (encounter_id,
     sys_soid,
     hosp_scope_soid)
) DISTRIBUTED BY (encounter_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_pain_qctag_followup_99_final
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
followup_rec_id,
followup_rec_no,
followup_at,
discharge_at,
dept_id,
dept_no,
dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
followup_type_code,
followup_type_no,
followup_type_name,
followup_doctor_id,
followup_doctor_no,
followup_doctor_name,
followup_days,
followup_7d_flag,
modsev_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
v.encounter_id AS ENCOUNTER_ID,
     -- 就诊标识
v.encounter_type_code AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
v.person_id AS PERSON_ID,
     -- 个人信息标识
v.full_name AS FULL_NAME,
     -- 姓名
v.birth_date AS BIRTH_DATE,
     -- 出生日期
v.gender_code AS GENDER_CODE,
     -- 性别代码
v.gender_no AS GENDER_NO,
     -- 性别编码
v.gender_name AS GENDER_NAME,
     -- 性别名称
v.followup_rec_id AS FOLLOWUP_REC_ID,
     -- 随访记录标识
v.followup_rec_no AS FOLLOWUP_REC_NO,
     -- 随访记录编码
v.followup_at AS FOLLOWUP_AT,
     -- 随访日期
v.discharge_at AS DISCHARGE_AT,
     -- 出院时间
v.dept_id AS DEPT_ID,
     -- 科室标识
v.dept_no AS DEPT_NO,
     -- 科室编码
v.dept_name AS DEPT_NAME,
     -- 科室名称
v.attending_doctor_id AS ATTENDING_DOCTOR_ID,
     -- 主治医生标识
v.attending_doctor_no AS ATTENDING_DOCTOR_NO,
     -- 主治医生工号
v.attending_doctor_name AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
CASE 
WHEN old.followup_rec_id = v.followup_rec_id 
THEN COALESCE(v.followup_type_code,
     old.followup_type_code) 
ELSE v.followup_type_code 
END AS FOLLOWUP_TYPE_CODE,
     -- 随访类型代码
CASE 
WHEN old.followup_rec_id = v.followup_rec_id 
THEN COALESCE(v.followup_type_no,
     old.followup_type_no) 
ELSE v.followup_type_no 
END AS FOLLOWUP_TYPE_NO,
     -- 随访类型编码
CASE 
WHEN old.followup_rec_id = v.followup_rec_id 
THEN COALESCE(v.followup_type_name,
     old.followup_type_name) 
ELSE v.followup_type_name 
END AS FOLLOWUP_TYPE_NAME,
     -- 随访类型名称
CASE 
WHEN old.followup_rec_id = v.followup_rec_id 
THEN COALESCE(v.followup_doctor_id,
     old.followup_doctor_id) 
ELSE v.followup_doctor_id 
END AS FOLLOWUP_DOCTOR_ID,
     -- 随访医生标识
CASE 
WHEN old.followup_rec_id = v.followup_rec_id 
THEN COALESCE(v.followup_doctor_no,
     old.followup_doctor_no) 
ELSE v.followup_doctor_no 
END AS FOLLOWUP_DOCTOR_NO,
     -- 随访医生编码
CASE 
WHEN old.followup_rec_id = v.followup_rec_id 
THEN COALESCE(v.followup_doctor_name,
     old.followup_doctor_name) 
ELSE v.followup_doctor_name 
END AS FOLLOWUP_DOCTOR_NAME,
     -- 随访医生名称
v.followup_days AS FOLLOWUP_DAYS,
     -- 随访距出院天数
v.followup_7d_flag AS FOLLOWUP_7D_FLAG,
     -- 出院7天随访标志
v.modsev_flag AS MODSEV_FLAG,
     -- 中重度疼痛标志
v.current_status AS CURRENT_STATUS,
     -- 当前记录状态
v.hospital_area_id AS HOSPITAL_AREA_ID,
     -- 院区标识
v.hospital_area_no AS HOSPITAL_AREA_NO,
     -- 院区编码
v.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
v.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID
v.sys_soid AS SYS_SOID,
     -- 系统SOID
v.is_del AS IS_DEL,
     -- 逻辑删除
v.created_at AS CREATED_AT,
     -- 创建日期时间
v.modified_at AS MODIFIED_AT,
     -- 最后修改日期时间
v.sys_data_source AS SYS_DATA_SOURCE,
     -- sys_data_source
v.is_sync AS IS_SYNC,
     -- is_sync
CASE 
WHEN old.encounter_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS LOCAL_CREATED_AT,
     -- local_created_at
v.local_modified_at AS LOCAL_MODIFIED_AT,
     -- local_modified_at
v.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
     -- source_table_created_at
v.local_table_created_at AS LOCAL_TABLE_CREATED_AT -- local_table_created_at
FROM tmp.tmp_pain_qctag_followup_07_visit v
LEFT JOIN public.PAIN_QCTAG_FOLLOWUP old ON old.encounter_id = v.encounter_id 
AND old.sys_soid = v.sys_soid 
AND old.hosp_scope_soid = v.hosp_scope_soid;
DELETE 
FROM public.PAIN_QCTAG_FOLLOWUP t
USING tmp.tmp_pain_qctag_followup_99_final f
WHERE t.encounter_id = f.encounter_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid;
INSERT INTO public.PAIN_QCTAG_FOLLOWUP
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
followup_rec_id,
followup_rec_no,
followup_at,
discharge_at,
dept_id,
dept_no,
dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
followup_type_code,
followup_type_no,
followup_type_name,
followup_doctor_id,
followup_doctor_no,
followup_doctor_name,
followup_days,
followup_7d_flag,
modsev_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.encounter_id,
     -- 就诊标识
f.encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no,
     -- 就诊类型编码
f.encounter_type_name,
     -- 就诊类型名称
f.person_id,
     -- 个人信息标识
f.full_name,
     -- 姓名
f.birth_date,
     -- 出生日期
f.gender_code,
     -- 性别代码
f.gender_no,
     -- 性别编码
f.gender_name,
     -- 性别名称
f.followup_rec_id,
     -- 随访记录标识
f.followup_rec_no,
     -- 随访记录编码
f.followup_at,
     -- 随访日期
f.discharge_at,
     -- 出院时间
f.dept_id,
     -- 科室标识
f.dept_no,
     -- 科室编码
f.dept_name,
     -- 科室名称
f.attending_doctor_id,
     -- 主治医生标识
f.attending_doctor_no,
     -- 主治医生工号
f.attending_doctor_name,
     -- 主治医生姓名
f.followup_type_code,
     -- 随访类型代码
f.followup_type_no,
     -- 随访类型编码
f.followup_type_name,
     -- 随访类型名称
f.followup_doctor_id,
     -- 随访医生标识
f.followup_doctor_no,
     -- 随访医生编码
f.followup_doctor_name,
     -- 随访医生名称
f.followup_days,
     -- 随访距出院天数
f.followup_7d_flag,
     -- 出院7天随访标志
f.modsev_flag,
     -- 中重度疼痛标志
f.current_status,
     -- 当前记录状态
f.hospital_area_id,
     -- 院区标识
f.hospital_area_no,
     -- 院区编码
f.hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid,
     -- 医院SOID
f.sys_soid,
     -- 系统SOID
f.is_del,
     -- 逻辑删除
f.created_at,
     -- 创建日期时间
f.modified_at,
     -- 最后修改日期时间
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_pain_qctag_followup_99_final f;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_99_final;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_07_visit;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_06_unconfirmed;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_05_record_pick;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_04_record;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_02_cohort;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_01_doctor;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_00_due;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_00_sf_changes;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_00_sf_patient_key;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_followup_main;
```

## 子作业 2 (job500792070022621189 - PAIN_QCTAG_HRC_60)

目标表：PUBLIC.PAIN_QCTAG_HRC


```sql
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_main;
CREATE TABLE tmp.tmp_pain_qctag_hrc_main (
report_detail_id varchar(64) NOT NULL,
stat_date_at varchar(8) NOT NULL,
stat_type_no varchar(64),
stat_type_name varchar(64),
stat_source_no varchar(64),
stat_source_name varchar(64),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
employee_id varchar(64),
employee_no varchar(64),
employee_name varchar(128),
is_pain_doctor varchar(8),
is_pain_nurse varchar(8),
on_duty_flag varchar(8),
full_time_flag varchar(8),
pain_dept_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64) NOT NULL,
hospital_soid varchar(64),
sys_soid varchar(64) NOT NULL,
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid)
) DISTRIBUTED BY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
INSERT INTO tmp.tmp_pain_qctag_hrc_main
(
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
is_pain_doctor,
is_pain_nurse,
on_duty_flag,
full_time_flag,
pain_dept_flag,
hosp_scope_soid,
hospital_soid,
hospital_area_id,
hospital_area_no
)
SELECT DISTINCT ON (a.employee_id,
     a.hospital_soid,
     BTRIM(dept.org_name))
'WIN60' AS sys_soid,
0 AS is_del,
a.created_at AS created_at,
a.modified_at AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(a.lake_modified_at AS VARCHAR) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR) AS local_table_created_at,
MD5(a.employee_id::VARCHAR || '|' || dept.org_id::VARCHAR || '|' || a.hospital_soid::VARCHAR) AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD') AS stat_date_at,
'01' AS stat_type_no,
'日报' AS stat_type_name,
'01' AS stat_source_no,
'业务定期汇总' AS stat_source_name,
CURRENT_TIMESTAMP AS stat_dat_ver,
CAST(dept.org_id AS VARCHAR) AS dept_id,
LEFT(dept.org_no,
     32) AS dept_no,
LEFT(dept.org_name,
     64) AS dept_name,
CAST(a.employee_id AS VARCHAR) AS employee_id,
a.employee_no AS employee_no,
LEFT(a.employee_name,
     128) AS employee_name,
CASE 
WHEN a.EMPLOYMENT_TYPE_CODE IN ('253530',
    '253531') 
THEN '98175' 
ELSE '98176' 
END AS is_pain_doctor,
CASE 
WHEN a.EMPLOYMENT_TYPE_CODE IN ('253535') 
THEN '98175' 
ELSE '98176' 
END AS is_pain_nurse,
CASE 
WHEN a.employee_status = '98360' 
THEN '98175' 
ELSE '98176' 
END AS on_duty_flag,
'98175' AS full_time_flag,
     -- 指标口径默认：队列已限定在岗执业医师/护士视为全职，源表无独立全职字段
CASE 
WHEN dept.org_name LIKE '%疼痛科%' 
THEN '98175' 
ELSE '98176' 
END AS pain_dept_flag,
COALESCE(CAST(org.id AS VARCHAR),
     CAST(a.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
CAST(org.id AS VARCHAR) AS hospital_soid,
NULL::VARCHAR AS hospital_area_id,
NULL::VARCHAR AS hospital_area_no
FROM ods_win60.employee_info a
INNER JOIN ods_win60.organization_x_employee oxe
ON oxe.employee_id   = a.employee_id
AND oxe.hospital_soid = a.hospital_soid
INNER JOIN ods_win60.organization dept
ON dept.org_id        = oxe.org_id
AND dept.hospital_soid = a.hospital_soid
LEFT JOIN public.basedata_organization org ON CAST(a.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
WHERE a.is_del=0
and a.employee_status = '98360'
and dept.org_name like '%疼痛科%'
and a.EMPLOYMENT_TYPE_CODE IN ('253530',
    '253531',
    '253535')
AND oxe.is_del = 0
AND dept.is_del = 0
AND dept.org_type_code IN ('230267',
     '152638')
AND dept.org_status    = '98360'
ORDER BY a.employee_id,
     a.hospital_soid,
     BTRIM(dept.org_name),
     dept.org_id,
oxe.organization_x_employee_id;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_pain_qctag_hrc_99_final (
report_detail_id varchar(64) NOT NULL,
stat_date_at varchar(8) NOT NULL,
stat_type_no varchar(64),
stat_type_name varchar(64),
stat_source_no varchar(64),
stat_source_name varchar(64),
stat_dat_ver timestamp,
dept_id varchar(64),
dept_no varchar(32),
dept_name varchar(64),
employee_id varchar(64),
employee_no varchar(64),
employee_name varchar(128),
is_pain_doctor varchar(8),
is_pain_nurse varchar(8),
on_duty_flag varchar(8),
full_time_flag varchar(8),
pain_dept_flag varchar(8),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64) NOT NULL,
hospital_soid varchar(64),
sys_soid varchar(64) NOT NULL,
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid)
) DISTRIBUTED BY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
INSERT INTO tmp.tmp_pain_qctag_hrc_99_final
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
is_pain_doctor,
is_pain_nurse,
on_duty_flag,
full_time_flag,
pain_dept_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
m.report_detail_id AS REPORT_DETAIL_ID,
     -- 报告明细标识
m.stat_date_at AS STAT_DATE_AT,
     -- 报告统计日期
m.stat_type_no AS STAT_TYPE_NO,
     -- 统计报告类型编码
m.stat_type_name AS STAT_TYPE_NAME,
     -- 统计报告类型名称
m.stat_source_no AS STAT_SOURCE_NO,
     -- 统计数据来源编码
m.stat_source_name AS STAT_SOURCE_NAME,
     -- 统计数据来源名称
m.stat_dat_ver AS STAT_DAT_VER,
     -- 报告刷新时间戳
m.dept_id AS DEPT_ID,
     -- 科室标识
m.dept_no AS DEPT_NO,
     -- 科室编码
m.dept_name AS DEPT_NAME,
     -- 科室名称
m.employee_id AS EMPLOYEE_ID,
     -- 员工标识
m.employee_no AS EMPLOYEE_NO,
     -- 员工编码
m.employee_name AS EMPLOYEE_NAME,
     -- 员工名称
m.is_pain_doctor AS IS_PAIN_DOCTOR,
     -- 疼痛科医师标志
m.is_pain_nurse AS IS_PAIN_NURSE,
     -- 疼痛科护士标志
m.on_duty_flag AS ON_DUTY_FLAG,
     -- 在岗标志
m.full_time_flag AS FULL_TIME_FLAG,
     -- 全职标志
m.pain_dept_flag AS PAIN_DEPT_FLAG,
     -- 疼痛科科室标志
m.hospital_area_id AS HOSPITAL_AREA_ID,
     -- 院区标识
m.hospital_area_no AS HOSPITAL_AREA_NO,
     -- 院区编码
m.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
m.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID
m.sys_soid AS SYS_SOID,
     -- 系统SOID
m.is_del AS IS_DEL,
     -- 逻辑删除
m.created_at AS CREATED_AT,
     -- 创建日期时间
m.modified_at AS MODIFIED_AT,
     -- 最后修改日期时间
m.sys_data_source AS SYS_DATA_SOURCE,
     -- sys_data_source
m.is_sync AS IS_SYNC,
     -- is_sync
CASE 
WHEN old.report_detail_id IS NOT NULL 
THEN old.local_created_at 
ELSE m.local_created_at 
END AS LOCAL_CREATED_AT,
     -- local_created_at
m.local_modified_at AS LOCAL_MODIFIED_AT,
     -- local_modified_at
m.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
     -- source_table_created_at
m.local_table_created_at AS LOCAL_TABLE_CREATED_AT -- local_table_created_at
FROM tmp.tmp_pain_qctag_hrc_main m
LEFT JOIN public.PAIN_QCTAG_HRC old ON old.report_detail_id = m.report_detail_id 
AND old.stat_date_at = m.stat_date_at 
AND old.hosp_scope_soid = m.hosp_scope_soid 
AND old.sys_soid = m.sys_soid;
DELETE 
FROM public.PAIN_QCTAG_HRC t
USING tmp.tmp_pain_qctag_hrc_99_final f
WHERE t.report_detail_id = f.report_detail_id 
AND t.stat_date_at = f.stat_date_at 
AND t.hosp_scope_soid = f.hosp_scope_soid 
AND t.sys_soid = f.sys_soid;
INSERT INTO public.PAIN_QCTAG_HRC
(
report_detail_id,
stat_date_at,
stat_type_no,
stat_type_name,
stat_source_no,
stat_source_name,
stat_dat_ver,
dept_id,
dept_no,
dept_name,
employee_id,
employee_no,
employee_name,
is_pain_doctor,
is_pain_nurse,
on_duty_flag,
full_time_flag,
pain_dept_flag,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.report_detail_id,
     -- 报告明细标识
f.stat_date_at,
     -- 报告统计日期
f.stat_type_no,
     -- 统计报告类型编码
f.stat_type_name,
     -- 统计报告类型名称
f.stat_source_no,
     -- 统计数据来源编码
f.stat_source_name,
     -- 统计数据来源名称
f.stat_dat_ver,
     -- 报告刷新时间戳
f.dept_id,
     -- 科室标识
f.dept_no,
     -- 科室编码
f.dept_name,
     -- 科室名称
f.employee_id,
     -- 员工标识
f.employee_no,
     -- 员工编码
f.employee_name,
     -- 员工名称
f.is_pain_doctor,
     -- 疼痛科医师标志
f.is_pain_nurse,
     -- 疼痛科护士标志
f.on_duty_flag,
     -- 在岗标志
f.full_time_flag,
     -- 全职标志
f.pain_dept_flag,
     -- 疼痛科科室标志
f.hospital_area_id,
     -- 院区标识
f.hospital_area_no,
     -- 院区编码
f.hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid,
     -- 医院SOID
f.sys_soid,
     -- 系统SOID
f.is_del,
     -- 逻辑删除
f.created_at,
     -- 创建日期时间
f.modified_at,
     -- 最后修改日期时间
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_pain_qctag_hrc_99_final f;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_99_final;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_hrc_main;
```

## 子作业 3 (job500792070022621190 - PAIN_QCTAG_INP_RPT_60)

目标表：PUBLIC.PAIN_QCTAG_INP_RPT


```sql
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_main;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_main (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_00_out_history;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_00_out_history (
hospital_soid numeric(19,
    0) NOT NULL,
person_id numeric(19,
    0) NOT NULL,
PRIMARY KEY (person_id,
     hospital_soid)
) DISTRIBUTED BY (person_id,
     hospital_soid);
-- 门诊既往诊断变更按患者键回连其住院病案
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_00_out_history
(
person_id,
hospital_soid
)
SELECT DISTINCT oe.person_id,
oe.hospital_soid
FROM ods_win60.outpatient_encounter oe
LEFT JOIN ods_win60.diagnosis_encounter de ON de.encounter_id = oe.encounter_id 
AND de.hospital_soid = oe.hospital_soid
LEFT JOIN ods_win60.diagnosis_principal dp ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id 
AND dp.hospital_soid = de.hospital_soid
WHERE oe.person_id IS NOT NULL 
AND (
oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR de.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_main
(
encounter_id,
hospital_soid
)
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inpatient_record ir ON ir.encounter_id = ie.encounter_id 
AND ir.hospital_soid = ie.hospital_soid
WHERE ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inpatient_participant part ON part.encounter_id = ie.encounter_id 
AND part.hospital_soid = ie.hospital_soid
WHERE part.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = ie.encounter_id 
AND dx.hospital_soid = ie.hospital_soid
WHERE dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.chart_main cm ON cm.encounter_id = ie.encounter_id 
AND cm.hospital_soid = ie.hospital_soid
WHERE cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inpatient_participant part ON part.encounter_id = ie.encounter_id 
AND part.hospital_soid = ie.hospital_soid
JOIN ods_win60.employee_info emp ON emp.employee_id = part.employee_id 
AND emp.hospital_soid = part.hospital_soid
WHERE emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.organization dept ON dept.org_id = ie.current_dept_id 
AND dept.hospital_soid = ie.hospital_soid
WHERE dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.organization dept ON dept.org_id = ie.adm_dept_id 
AND dept.hospital_soid = ie.hospital_soid
WHERE dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.chart_main cm ON cm.encounter_id = ie.encounter_id 
AND cm.hospital_soid = ie.hospital_soid
JOIN ods_win60.chart_item_value civ ON civ.chart_main_id = cm.chart_main_id 
AND civ.hospital_soid = cm.hospital_soid
WHERE civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.chart_main cm ON cm.encounter_id = ie.encounter_id 
AND cm.hospital_soid = ie.hospital_soid
JOIN ods_win60.nis_chart_base_template nt ON nt.chart_template_id = cm.chart_template_id 
AND nt.hospital_soid = cm.hospital_soid
WHERE nt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.chart_main cm ON cm.encounter_id = ie.encounter_id 
AND cm.hospital_soid = ie.hospital_soid
JOIN ods_win60.chart_item_value civ ON civ.chart_main_id = cm.chart_main_id 
AND civ.hospital_soid = cm.hospital_soid
JOIN ods_win60.nis_chart_item ni ON ni.chart_item_id = civ.chart_item_id 
AND ni.hospital_soid = civ.hospital_soid
WHERE ni.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.mahp_dmts_main ma ON ma.encounter_id = ie.encounter_id 
AND ma.hospital_soid = ie.hospital_soid
WHERE ma.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.mahp_dmts_main ma ON ma.encounter_id = ie.encounter_id 
AND ma.hospital_soid = ie.hospital_soid
JOIN ods_win60.mahp_dmts_icd_diagnosis md ON md.mahp_dmts_id = ma.mahp_dmts_id 
AND md.hospital_soid = ma.hospital_soid
WHERE md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.mahp_dmts_main ma ON ma.encounter_id = ie.encounter_id 
AND ma.hospital_soid = ie.hospital_soid
JOIN ods_win60.mahp_dmts_icd_operation op ON op.mahp_dmts_id = ma.mahp_dmts_id 
AND op.hospital_soid = ma.hospital_soid
WHERE op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inp_cli_order_item oi ON oi.encounter_id = ie.encounter_id 
AND oi.hospital_soid = ie.hospital_soid
JOIN ods_win60.inp_cli_order oo ON oo.cli_order_id = oi.cli_order_id 
AND oo.hospital_soid = oi.hospital_soid
WHERE oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oo.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.inp_cli_order oo ON oo.encounter_id = ie.encounter_id 
AND oo.hospital_soid = ie.hospital_soid
JOIN ods_win60.inp_cli_order_item oi ON oi.cli_order_id = oo.cli_order_id 
AND oi.hospital_soid = oo.hospital_soid
WHERE oo.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ce.encounter_id,
ce.hospital_soid
FROM ods_win60.cycle_inp_exec_plan_status ce
WHERE ce.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ce.encounter_id IS NOT NULL
AND ce.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.mahp_dmts_main ma ON ma.encounter_id = ie.encounter_id 
AND ma.hospital_soid = ie.hospital_soid
JOIN ods_win60.inpatient_encounter hist ON hist.person_id = ma.person_id 
AND hist.hospital_soid = ma.hospital_soid
JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = hist.encounter_id 
AND dx.hospital_soid = hist.hospital_soid
WHERE hist.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT ie.encounter_id,
ie.hospital_soid
FROM ods_win60.inpatient_encounter ie
JOIN ods_win60.mahp_dmts_main ma ON ma.encounter_id = ie.encounter_id 
AND ma.hospital_soid = ie.hospital_soid
JOIN tmp.tmp_pain_qctag_inp_rpt_00_out_history oh ON oh.person_id = ma.person_id 
AND oh.hospital_soid = ma.hospital_soid;
ANALYZE tmp.tmp_pain_qctag_inp_rpt_main;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_01_doctor;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_01_doctor (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
employee_id numeric(19,
    0),
employee_no varchar(64),
employee_name varchar(256),
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_01_doctor
(
encounter_id,
employee_id,
employee_no,
employee_name,
hospital_soid
)
SELECT DISTINCT ON (k.hospital_soid,
     k.encounter_id)
k.encounter_id,
     part.employee_id,
     emp.employee_no,
     emp.employee_name,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.inpatient_participant part ON part.encounter_id = k.encounter_id 
AND part.hospital_soid = k.hospital_soid
LEFT JOIN ods_win60.employee_info emp ON emp.employee_id = part.employee_id 
AND emp.hospital_soid = part.hospital_soid
WHERE part.is_del = 0 
AND part.inpat_participant_type_code = 1000096
ORDER BY k.hospital_soid,
     k.encounter_id,
     part.participant_at DESC NULLS LAST,
     part.inpat_participant_id DESC;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_02_primary_dx;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_02_primary_dx (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
diagnosis_no varchar(512),
diagnosis_desc varchar(2048),
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_02_primary_dx
(
encounter_id,
diagnosis_no,
diagnosis_desc,
hospital_soid
)
SELECT DISTINCT ON (k.hospital_soid,
     k.encounter_id) k.encounter_id,
     dx.diagnosis_no,
     dx.diagnosis_desc,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = k.encounter_id 
AND dx.hospital_soid = k.hospital_soid
WHERE dx.is_del = 0 
AND dx.diagnosis_pri_sec_code = '98451'
ORDER BY k.hospital_soid,
     k.encounter_id,
     dx.diagnosis_date DESC NULLS LAST,
     dx.patient_encounter_diagnosis_id DESC;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_score_first;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_03_score_first (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
case_id numeric(19,
    0),
score numeric,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_03_score_first
(
encounter_id,
case_id,
score,
hospital_soid
)
SELECT DISTINCT ON (k.hospital_soid,
     k.encounter_id)
k.encounter_id,
     k.encounter_id,
     CAST(civ.CHART_ASSESS_ITEM_OPTION_SCORE AS NUMERIC),
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.chart_main cm ON cm.encounter_id = k.encounter_id 
AND cm.hospital_soid = k.hospital_soid
JOIN ods_win60.chart_item_value civ ON civ.CHART_MAIN_ID = cm.CHART_MAIN_ID 
AND civ.hospital_soid = cm.hospital_soid
JOIN ods_win60.nis_chart_base_template ncbt ON cm.CHART_TEMPLATE_ID = ncbt.CHART_TEMPLATE_ID 
AND cm.hospital_soid = ncbt.hospital_soid
WHERE civ.IS_DEL = 0 
AND cm.IS_DEL = 0 
AND ncbt.CHART_TEMPLATE_NAME LIKE '%疼痛%评估单%'
AND civ.CHART_ASSESS_ITEM_OPTION_SCORE::text ~ '^[0-9]+(\.[0-9]+)?$'
ORDER BY k.hospital_soid,
     k.encounter_id,
     cm.CHART_MAIN_AT ASC,
     civ.CHART_ITEM_VALUE_ID;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_score_last;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_03_score_last (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
case_id numeric(19,
    0),
score numeric,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_03_score_last
(
encounter_id,
case_id,
score,
hospital_soid
)
SELECT DISTINCT ON (k.hospital_soid,
     k.encounter_id)
k.encounter_id,
     k.encounter_id,
     CAST(civ.CHART_ASSESS_ITEM_OPTION_SCORE AS NUMERIC),
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.chart_main cm ON cm.encounter_id = k.encounter_id 
AND cm.hospital_soid = k.hospital_soid
JOIN ods_win60.chart_item_value civ ON civ.CHART_MAIN_ID = cm.CHART_MAIN_ID 
AND civ.hospital_soid = cm.hospital_soid
JOIN ods_win60.nis_chart_base_template ncbt ON cm.CHART_TEMPLATE_ID = ncbt.CHART_TEMPLATE_ID 
AND cm.hospital_soid = ncbt.hospital_soid
WHERE civ.IS_DEL = 0 
AND cm.IS_DEL = 0 
AND ncbt.CHART_TEMPLATE_NAME LIKE '%疼痛%评估单%'
AND civ.CHART_ASSESS_ITEM_OPTION_SCORE::text ~ '^[0-9]+(\.[0-9]+)?$'
ORDER BY k.hospital_soid,
     k.encounter_id,
     cm.CHART_MAIN_AT DESC,
     civ.CHART_ITEM_VALUE_ID;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_score_after7;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_03_score_after7 (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0),
case_id numeric(19,
    0) NOT NULL,
score numeric,
PRIMARY KEY (case_id,
     hospital_soid)
) DISTRIBUTED BY (case_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_03_score_after7
(
encounter_id,
case_id,
score,
hospital_soid
)
SELECT DISTINCT ON (k.hospital_soid,
     ma.mahp_dmts_id)
k.encounter_id,
     ma.mahp_dmts_id,
     CAST(civ.CHART_ASSESS_ITEM_OPTION_SCORE AS NUMERIC),
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main ma ON ma.encounter_id = k.encounter_id 
AND ma.hospital_soid = k.hospital_soid
JOIN ods_win60.chart_main cm ON cm.encounter_id = k.encounter_id 
AND cm.hospital_soid = k.hospital_soid
JOIN ods_win60.chart_item_value civ ON civ.CHART_MAIN_ID = cm.CHART_MAIN_ID 
AND civ.hospital_soid = cm.hospital_soid
JOIN ods_win60.nis_chart_base_template ncbt ON cm.CHART_TEMPLATE_ID = ncbt.CHART_TEMPLATE_ID 
AND cm.hospital_soid = ncbt.hospital_soid
WHERE civ.IS_DEL = 0 
AND cm.IS_DEL = 0 
AND ncbt.CHART_TEMPLATE_NAME LIKE '%疼痛%评估单%'
AND civ.CHART_ASSESS_ITEM_OPTION_SCORE::text ~ '^[0-9]+(\.[0-9]+)?$'
AND cm.CHART_MAIN_AT >= ma.ADMITTED_DATE + INTERVAL '7 days'
ORDER BY k.hospital_soid,
     ma.mahp_dmts_id,
     cm.CHART_MAIN_AT DESC,
     civ.CHART_ITEM_VALUE_ID;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_dose_rank;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_03_dose_rank (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0),
cs_id numeric(19,
    0),
dose numeric,
rn_asc bigint,
rn_desc bigint
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_03_dose_rank
(
encounter_id,
cs_id,
dose,
rn_asc,
rn_desc,
hospital_soid
)
SELECT
k.encounter_id,
     it.cs_id,
     it.dose,
ROW_NUMBER() OVER (PARTITION BY k.hospital_soid,
     k.encounter_id,
     it.cs_id 
ORDER BY it.created_at ASC,
     it.cli_order_item_id ASC),
ROW_NUMBER() OVER (PARTITION BY k.hospital_soid,
     k.encounter_id,
     it.cs_id 
ORDER BY it.created_at DESC,
     it.cli_order_item_id DESC),
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.inp_cli_order_item it ON it.encounter_id = k.encounter_id 
AND it.hospital_soid = k.hospital_soid
JOIN ods_win60.inp_cli_order o ON o.cli_order_id = it.cli_order_id 
AND o.hospital_soid = it.hospital_soid
WHERE it.is_del=0 
AND o.is_del=0
AND it.cs_name ~ '吗啡|芬太尼|可待因|羟考酮|羟可酮|氢吗啡酮|美沙酮|曲马多|哌替啶|舒芬太尼|瑞芬太尼|丁丙诺啡'
AND CAST(it.dose AS text) ~ '^[0-9]+([.][0-9]+)?$';
CREATE INDEX idx_pain_relief_dose_rank_enc ON tmp.tmp_pain_qctag_inp_rpt_03_dose_rank (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_dose_summary;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_03_dose_summary (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0),
cs_id numeric(19,
    0),
first_dose numeric,
last_dose numeric
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_03_dose_summary
(
encounter_id,
cs_id,
first_dose,
last_dose,
hospital_soid
)
SELECT
r.encounter_id,
     r.cs_id,
MAX(
CASE 
WHEN r.rn_asc=1 
THEN r.dose 
END),
MAX(
CASE 
WHEN r.rn_desc=1 
THEN r.dose 
END),
r.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_03_dose_rank r
GROUP BY r.hospital_soid,
     r.encounter_id,
     r.cs_id;
CREATE INDEX idx_pain_relief_dose_summary_enc ON tmp.tmp_pain_qctag_inp_rpt_03_dose_summary (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_flare_count;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_03_flare_count (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
event_count bigint,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_03_flare_count
(
encounter_id,
event_count,
hospital_soid
)
SELECT
k.encounter_id,
     COUNT(*),
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.chart_main cm ON cm.encounter_id = k.encounter_id 
AND cm.hospital_soid = k.hospital_soid
JOIN ods_win60.chart_item_value civ ON civ.chart_main_id = cm.chart_main_id 
AND civ.hospital_soid = cm.hospital_soid
WHERE civ.is_del=0 
AND cm.is_del=0 
AND civ.chart_item_name ~ '爆发痛|暴发痛'
GROUP BY k.hospital_soid,
     k.encounter_id;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_04_diagnosis_codes;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_04_diagnosis_codes (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
diag_code_set text,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_04_diagnosis_codes
(
encounter_id,
diag_code_set,
hospital_soid
)
SELECT k.encounter_id,
     STRING_AGG(DISTINCT dx.diagnosis_no,
     ',
    ' 
ORDER BY dx.diagnosis_no),
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.inp_patient_enc_diagnosis dx ON dx.encounter_id = k.encounter_id 
AND dx.hospital_soid = k.hospital_soid
WHERE dx.is_del = 0 
AND dx.diagnosis_no IS NOT NULL
GROUP BY k.hospital_soid,
     k.encounter_id;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_05_hits;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_05_hits (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
workbook_row smallint NOT NULL,
PRIMARY KEY (encounter_id,
     workbook_row,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
-- 工作簿第 9 行 IP_WDO_DIS_PAT_CNT_PAINEVAL_8H 入院8h内完成疼痛评估出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     9,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.inpatient_encounter m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.INPATIENT_STATUS IN ('980163',
     '959658')
AND  EXISTS (
SELECT 1
FROM ods_win60.chart_item_value civ
INNER JOIN ods_win60.chart_main cm ON cm.CHART_MAIN_ID = civ.CHART_MAIN_ID 
AND cm.hospital_soid = civ.hospital_soid
inner join ods_win60.nis_chart_base_template ncbt on cm.CHART_TEMPLATE_ID  = ncbt.CHART_TEMPLATE_ID 
AND cm.hospital_soid = ncbt.hospital_soid
inner join ods_win60.nis_chart_item nci on civ.CHART_ITEM_ID  = nci.CHART_ITEM_ID 
AND civ.hospital_soid = nci.hospital_soid
WHERE   cm.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND cm.hospital_soid = m.hospital_soid
AND civ.IS_DEL = 0 
AND cm.IS_DEL = 0
AND ncbt.CHART_TEMPLATE_NAME like  '%疼痛%评估单%'
AND nci.CHART_ITEM_NAME ~ 'VAS|NRS|VRS|FPS'
AND cm.CHART_MAIN_AT <= m.ADMITTED_AT + INTERVAL '8 hours'
);
-- 工作簿第 10 行 IP_WDO_DIS_PAT_CNT 出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT a.encounter_id,
     10,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.inpatient_encounter a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
WHERE a.IS_DEL = 0
AND a.INPATIENT_STATUS IN ('980163',
     '959658');
-- 工作簿第 12 行 IP_WDO_DIS_PAT_CNT_PHN_FIRST_1LDRUG 使用一线药物的PHN初诊出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     12,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
a1.DIAGNOSIS_NO LIKE 'B02.2%'
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND NOT EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis iped
JOIN ods_win60.inpatient_encounter ie on iped.ENCOUNTER_ID = ie.ENCOUNTER_ID 
AND iped.hospital_soid = ie.hospital_soid
WHERE ie.PERSON_ID = m.PERSON_ID 
AND ie.hospital_soid = m.hospital_soid
AND iped.IS_DEL = 0
AND iped.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
iped.DIAGNOSIS_NO LIKE 'B02.2%'
OR iped.DIAGNOSIS_NO LIKE 'B94.801%')
AND  iped.DIAGNOSIS_DATE <m.ADMITTED_DATE
)
AND NOT EXISTS (
SELECT 1
FROM ods_win60.diagnosis_principal dp
JOIN ods_win60.diagnosis_encounter de on de.DIAGNOSIS_ENCOUNTER_ID = dp.DIAGNOSIS_ENCOUNTER_ID 
AND de.hospital_soid = dp.hospital_soid
JOIN ods_win60.outpatient_encounter oe on de.ENCOUNTER_ID = oe.ENCOUNTER_ID 
AND de.hospital_soid = oe.hospital_soid
WHERE oe.PERSON_ID = m.PERSON_ID 
AND oe.hospital_soid = m.hospital_soid
AND dp.IS_DEL = 0
AND dp.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
dp.DIAGNOSIS_NO LIKE 'B02.2%'
OR dp.DIAGNOSIS_NO LIKE 'B94.801%')
AND  dp.DIAGNOSIS_DATE <m.ADMITTED_DATE
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_cli_order_item yzx
INNER JOIN ods_win60.inp_cli_order yz ON yz.cli_order_id = yzx.cli_order_id 
AND yz.hospital_soid = yzx.hospital_soid
WHERE yzx.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND yzx.hospital_soid = m.hospital_soid
AND yzx.IS_DEL = 0
AND  (yzx.CS_NAME LIKE '%加巴喷丁%'
OR yzx.CS_NAME like '%普瑞巴林%'
OR yzx.CS_NAME like '%阿米替林%'
OR yzx.CS_NAME like '%度洛西汀%'
OR yzx.CS_NAME like '%文拉法辛%'
OR yzx.CS_NAME like '%利多卡因%'
)
AND yz.IS_DEL = 0
AND COALESCE(yz.CLI_ORDER_STATUS,
     0) != 98440
);
-- 工作簿第 13 行 IP_WDO_DIS_PAT_CNT_PHN_FIRST PHN初诊出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     13,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis iped
WHERE iped.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND iped.hospital_soid = m.hospital_soid
AND iped.IS_DEL = 0
AND iped.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
iped.DIAGNOSIS_NO LIKE 'B02.2%'
OR iped.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND NOT EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis iped
JOIN ods_win60.inpatient_encounter ie on iped.ENCOUNTER_ID = ie.ENCOUNTER_ID 
AND iped.hospital_soid = ie.hospital_soid
WHERE ie.PERSON_ID = m.PERSON_ID 
AND ie.hospital_soid = m.hospital_soid
AND iped.IS_DEL = 0
AND iped.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
iped.DIAGNOSIS_NO LIKE 'B02.2%'
OR iped.DIAGNOSIS_NO LIKE 'B94.801%')
AND  iped.DIAGNOSIS_DATE <m.ADMITTED_DATE
)
AND NOT EXISTS (
SELECT 1
FROM ods_win60.diagnosis_principal dp
JOIN ods_win60.diagnosis_encounter de on de.DIAGNOSIS_ENCOUNTER_ID = dp.DIAGNOSIS_ENCOUNTER_ID 
AND de.hospital_soid = dp.hospital_soid
JOIN ods_win60.outpatient_encounter oe on de.ENCOUNTER_ID = oe.ENCOUNTER_ID 
AND de.hospital_soid = oe.hospital_soid
WHERE oe.PERSON_ID = m.PERSON_ID 
AND oe.hospital_soid = m.hospital_soid
AND dp.IS_DEL = 0
AND dp.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
dp.DIAGNOSIS_NO LIKE 'B02.2%'
OR dp.DIAGNOSIS_NO LIKE 'B94.801%')
AND  dp.DIAGNOSIS_DATE <m.ADMITTED_DATE
);
-- 工作簿第 15 行 IP_WDO_DIS_PAT_CNT_PHN_TRT_EFF 治疗后有效缓解的PHN出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     15,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (a1.DIAGNOSIS_NO LIKE 'B02.2%' 
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND EXISTS (
SELECT 1 
FROM tmp.tmp_pain_qctag_inp_rpt_03_score_first b
JOIN tmp.tmp_pain_qctag_inp_rpt_03_score_after7 p ON p.encounter_id = b.encounter_id 
AND p.hospital_soid = b.hospital_soid
WHERE b.encounter_id = m.encounter_id 
AND b.hospital_soid = m.hospital_soid 
AND p.case_id = m.mahp_dmts_id 
AND p.hospital_soid = m.hospital_soid
AND b.score > 0 
AND (b.score - p.score) / NULLIF(b.score,
     0) >= 0.30
);
-- 工作簿第 18 行 IP_WDO_DIS_PAT_CNT_PHN_SURG_COMP PHN手术后发生并发症出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     18,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
a1.DIAGNOSIS_NO LIKE 'B02.2%'
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND  EXISTS (
select  1
from  ods_win60.mahp_dmts_icd_operation a2
where a2.MAHP_DMTS_ID = m.MAHP_DMTS_ID 
AND a2.hospital_soid = m.hospital_soid
AND  (      a2.OPERATION_NO LIKE '04.2x05%'
OR a2.OPERATION_NO LIKE '04.2x07%'
OR a2.OPERATION_NO LIKE '04.2x08%'
OR a2.OPERATION_NO LIKE '04.2x11%'
OR a2.OPERATION_NO LIKE '04.2x%'
OR a2.OPERATION_NO LIKE '03.9300%'
OR a2.OPERATION_NO LIKE '04.9200%'
OR a2.OPERATION_NO LIKE '86.0600%'
OR a2.OPERATION_NO LIKE '86.0601%')
)
AND  EXISTS (
select  1
from  ods_win60.mahp_dmts_icd_diagnosis a3
where a3.MAHP_DMTS_ID = m.MAHP_DMTS_ID 
AND a3.hospital_soid = m.hospital_soid
AND  (
a3.DIAGNOSIS_NO LIKE 'T81.0%'
OR a3.DIAGNOSIS_NO LIKE 'T81.4%'
OR a3.DIAGNOSIS_NO LIKE 'J93.8%'
OR a3.DIAGNOSIS_NO LIKE 'J93.9%'
OR a3.DIAGNOSIS_NO LIKE 'J95.804%'
OR a3.DIAGNOSIS_NO LIKE 'T81.218%'
OR (a3.DIAGNOSIS_NO >= 'T88.2' 
AND a3.DIAGNOSIS_NO <= 'T88.5999')
OR a3.DIAGNOSIS_NO LIKE 'R41.8%'
OR (a3.DIAGNOSIS_NO >= 'G50' 
AND a3.DIAGNOSIS_NO <= 'G59.9999')
OR (a3.DIAGNOSIS_NO >= 'K91.0' 
AND a3.DIAGNOSIS_NO <= 'K91.9999')
OR a3.DIAGNOSIS_NO LIKE 'G97.0%'
OR a3.DIAGNOSIS_NO LIKE 'G97.1%'
OR a3.DIAGNOSIS_NO LIKE 'G97.2%'
OR a3.DIAGNOSIS_NO LIKE 'G97.8%'
OR a3.DIAGNOSIS_NO LIKE 'G97.9%'
OR (a3.DIAGNOSIS_NO >= 'I60' 
AND a3.DIAGNOSIS_NO <= 'I64.9999')
OR a3.DIAGNOSIS_NO LIKE 'I97.0%'
OR a3.DIAGNOSIS_NO LIKE 'I97.1%'
OR a3.DIAGNOSIS_NO LIKE 'I97.8%'
OR a3.DIAGNOSIS_NO LIKE 'I97.9%'
OR a3.DIAGNOSIS_NO LIKE 'H59.0%'
OR a3.DIAGNOSIS_NO LIKE 'H59.8%'
OR a3.DIAGNOSIS_NO LIKE 'H59.9%'
OR a3.DIAGNOSIS_NO LIKE 'H95.0%'
OR a3.DIAGNOSIS_NO LIKE 'H95.1%'
OR a3.DIAGNOSIS_NO LIKE 'H95.8%'
OR a3.DIAGNOSIS_NO LIKE 'H95.9%'
OR (a3.DIAGNOSIS_NO >= 'M96.0' 
AND a3.DIAGNOSIS_NO <= 'M96.9999')
OR (a3.DIAGNOSIS_NO >= 'N98.0' 
AND a3.DIAGNOSIS_NO <= 'N99.9999')
OR a3.DIAGNOSIS_NO LIKE 'K11.4%'
OR a3.DIAGNOSIS_NO LIKE 'T81.2%'
)
);
-- 工作簿第 19 行 IP_WDO_DIS_PAT_CNT_PHN_SURG PHN手术治疗出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     19,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
a1.DIAGNOSIS_NO LIKE 'B02.2%'
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND  EXISTS (
select  1
from  ods_win60.mahp_dmts_icd_operation a2
where a2.MAHP_DMTS_ID = m.MAHP_DMTS_ID 
AND a2.hospital_soid = m.hospital_soid
AND a2.is_del = 0
AND  (      a2.OPERATION_NO LIKE '04.2x%'
OR a2.OPERATION_NO LIKE '03.9300%'
OR a2.OPERATION_NO LIKE '04.9200%'
OR a2.OPERATION_NO LIKE '86.0600%'
OR a2.OPERATION_NO LIKE '86.0601%')
);
-- 封版核查第 20 行 PHN 非手术治疗组，使用同次就诊的肯定执行记录
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     20,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (a1.DIAGNOSIS_NO LIKE 'B02.2%' 
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND NOT EXISTS (
SELECT 1
FROM tmp.tmp_pain_qctag_inp_rpt_05_hits h
WHERE h.encounter_id = m.encounter_id
AND h.hospital_soid = m.hospital_soid
AND h.workbook_row IN (19)
)
AND EXISTS (
SELECT 1
FROM ods_win60.cycle_inp_exec_plan_status ce
JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_item_id = ce.cli_order_item_id
AND oi.cli_order_id = ce.cli_order_id
AND oi.encounter_id = ce.encounter_id
AND oi.hospital_soid = ce.hospital_soid
JOIN ods_win60.inp_cli_order oo
ON oo.cli_order_id = oi.cli_order_id
AND oo.encounter_id = oi.encounter_id
AND oo.hospital_soid = oi.hospital_soid
WHERE ce.encounter_id = m.encounter_id
AND ce.hospital_soid = m.hospital_soid
AND ce.is_del = 0
AND COALESCE(ce.lake_del_flag,
     0) = 0
AND oi.is_del = 0
AND oo.is_del = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND ce.node_type_code = 399672850
AND ce.operate_time IS NOT NULL
AND COALESCE(oo.cli_order_status,
     0) NOT IN (98440,
     98441,
     399670151,
     399679731)
AND (
oi.order_item_content LIKE ANY (ARRAY[
'%加巴喷丁%',
     '%普瑞巴林%',
     '%阿米替林%',
     '%度洛西汀%',
     '%文拉法辛%',
     '%利多卡因%'
])
OR (
oi.order_item_content ~* 'PHN|带状疱疹后神经痛'
AND oi.order_item_content ~ '镇痛|神经阻滞|疼痛治疗|物理治疗'
)
)
);
-- 工作簿第 16 行 IP_WDO_DIS_PAT_CNT_PHN_TRT 治疗的PHN出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     16,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (a1.DIAGNOSIS_NO LIKE 'B02.2%' 
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND EXISTS (
SELECT 1
FROM tmp.tmp_pain_qctag_inp_rpt_05_hits h
WHERE h.encounter_id = m.encounter_id
AND h.hospital_soid = m.hospital_soid
AND h.workbook_row IN (19,
     20)
);
-- 工作簿第 21 行 IP_WDO_DIS_PAT_CNT_PHN_MENTALEVAL 进行精神心理评估的PHN出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     21,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
a1.DIAGNOSIS_NO LIKE 'B02.2%'
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
)
AND EXISTS (
SELECT 1
FROM ods_win60.chart_item_value civ
JOIN ods_win60.chart_main cm
ON cm.chart_main_id = civ.chart_main_id
AND cm.hospital_soid = civ.hospital_soid
LEFT JOIN ods_win60.nis_chart_base_template nt
ON nt.chart_template_id = cm.chart_template_id
AND nt.hospital_soid = cm.hospital_soid
AND nt.is_del = 0
WHERE cm.encounter_id = m.encounter_id
AND cm.hospital_soid = m.hospital_soid
AND cm.is_del = 0
AND civ.is_del = 0
AND (
civ.chart_assess_item_option_score IS NOT NULL
OR civ.number_value IS NOT NULL
OR civ.long_value IS NOT NULL
OR NULLIF(BTRIM(civ.string_value),
     '') IS NOT NULL
OR NULLIF(BTRIM(civ.chart_item_value_content),
     '') IS NOT NULL
)
GROUP BY cm.chart_main_id,
     cm.hospital_soid
HAVING BOOL_OR(civ.chart_item_name ~* 'GAD[- ]?7|PHQ[- ]?9')
OR (
BOOL_OR(nt.chart_template_name = '住院患者心理健康初筛工具')
AND (
(BOOL_OR(civ.chart_item_name LIKE '%感觉紧张%')
AND BOOL_OR(civ.chart_item_name LIKE '%停止或控制担忧%'))
OR
(BOOL_OR(civ.chart_item_name LIKE '%做事时提不起劲%')
AND BOOL_OR(civ.chart_item_name LIKE '%感到心情低落%'))
)
)
);
-- 工作簿第 22 行 IP_WDO_DIS_PAT_CNT_PHN PHN出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     22,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
a1.DIAGNOSIS_NO LIKE 'B02.2%'
OR a1.DIAGNOSIS_NO LIKE 'B94.801%')
);
-- 工作簿第 24 行 IP_WDO_DIS_PAT_CNT_CANPAIN_FULLEVAL_24H 入院24h内完成全面评估的癌症疼痛出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     24,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis a1
WHERE a1.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND a1.hospital_soid = m.hospital_soid
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = '98451'
AND (
a1.DIAGNOSIS_NO LIKE 'R52.1%'
OR a1.DIAGNOSIS_NO LIKE 'R52.2%'
OR a1.DIAGNOSIS_NO LIKE 'R52.9%')
)
AND EXISTS (
SELECT 1
FROM ods_win60.chart_item_value civ
INNER JOIN ods_win60.chart_main cm ON cm.CHART_MAIN_ID = civ.CHART_MAIN_ID 
AND cm.hospital_soid = civ.hospital_soid
inner join ods_win60.nis_chart_base_template ncbt on cm.CHART_TEMPLATE_ID  = ncbt.CHART_TEMPLATE_ID 
AND cm.hospital_soid = ncbt.hospital_soid
WHERE   cm.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND cm.hospital_soid = m.hospital_soid
AND civ.IS_DEL = 0 
AND cm.IS_DEL = 0
AND ncbt.CHART_TEMPLATE_NAME like  '%疼痛%评估单%'
AND cm.CHART_MAIN_AT <= m.ADMITTED_DATE + INTERVAL '1 day'
);
-- 工作簿第 25 行 IP_WDO_DIS_PAT_CNT_CANPAIN 癌症疼痛出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     25,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis tumor
WHERE tumor.encounter_id = m.encounter_id
AND tumor.hospital_soid = m.hospital_soid
AND tumor.is_del = 0
AND tumor.diagnosis_no ~* '^C([0-8][0-9]|9[0-7])([.]|[0-9]|$)'
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis pain
WHERE pain.encounter_id = m.encounter_id
AND pain.hospital_soid = m.hospital_soid
AND pain.is_del = 0
AND pain.diagnosis_no LIKE ANY (ARRAY['R52.1%',
     'R52.2%',
     'R52.9%'])
);
-- 工作簿第 27 行 IP_WDO_DIS_PAT_CNT_CANPAIN_MODSEV_OPIOID 使用阿片类药物的中重度癌症疼痛出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     27,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis tumor
WHERE tumor.encounter_id = m.encounter_id
AND tumor.hospital_soid = m.hospital_soid
AND tumor.is_del = 0
AND tumor.diagnosis_no ~* '^C([0-8][0-9]|9[0-7])([.]|[0-9]|$)'
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis pain
WHERE pain.encounter_id = m.encounter_id
AND pain.hospital_soid = m.hospital_soid
AND pain.is_del = 0
AND pain.diagnosis_no LIKE ANY (ARRAY['R52.1%',
     'R52.2%',
     'R52.9%'])
)
AND EXISTS (
SELECT
1
FROM ods_win60.chart_item_value civ
INNER JOIN ods_win60.chart_main cm ON cm.CHART_MAIN_ID = civ.CHART_MAIN_ID 
AND cm.hospital_soid = civ.hospital_soid
WHERE   cm.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND cm.hospital_soid = m.hospital_soid
AND civ.IS_DEL = 0 
AND cm.IS_DEL = 0
AND civ.CHART_ITEM_NAME ~ 'VAS|NRS'
AND civ.CHART_ASSESS_ITEM_OPTION_SCORE::text ~ '^[0-9]+(\.[0-9]+)?$'
AND CAST(civ.CHART_ASSESS_ITEM_OPTION_SCORE AS NUMERIC) >= 4
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_cli_order_item yzx
INNER JOIN ods_win60.inp_cli_order yz ON yz.cli_order_id = yzx.cli_order_id 
AND yz.hospital_soid = yzx.hospital_soid
WHERE yz.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND yz.hospital_soid = m.hospital_soid
AND yzx.IS_DEL = 0
AND  (
yzx.CS_NAME LIKE '%可待因%'
OR yzx.CS_NAME LIKE '%双氢可待因%'
OR yzx.CS_NAME LIKE '%吗啡%'
OR yzx.CS_NAME LIKE '%芬太尼%'
OR yzx.CS_NAME LIKE '%哌替啶%'
OR yzx.CS_NAME LIKE '%舒芬太尼%'
OR yzx.CS_NAME LIKE '%瑞芬太尼%'
)
AND yz.IS_DEL = 0
AND COALESCE(yz.CLI_ORDER_STATUS,
     0) != 98440
);
-- 工作簿第 28 行 IP_WDO_DIS_PAT_CNT_CANPAIN_MODSEV 中重度癌症疼痛出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     28,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis tumor
WHERE tumor.encounter_id = m.encounter_id
AND tumor.hospital_soid = m.hospital_soid
AND tumor.is_del = 0
AND tumor.diagnosis_no ~* '^C([0-8][0-9]|9[0-7])([.]|[0-9]|$)'
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis pain
WHERE pain.encounter_id = m.encounter_id
AND pain.hospital_soid = m.hospital_soid
AND pain.is_del = 0
AND pain.diagnosis_no LIKE ANY (ARRAY['R52.1%',
     'R52.2%',
     'R52.9%'])
)
AND EXISTS (
SELECT
1
FROM ods_win60.chart_item_value civ
INNER JOIN ods_win60.chart_main cm ON cm.CHART_MAIN_ID = civ.CHART_MAIN_ID 
AND cm.hospital_soid = civ.hospital_soid
WHERE   cm.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND cm.hospital_soid = m.hospital_soid
AND civ.IS_DEL = 0 
AND cm.IS_DEL = 0
AND civ.CHART_ITEM_NAME ~ 'VAS|NRS'
AND civ.CHART_ASSESS_ITEM_OPTION_SCORE::text ~ '^[0-9]+(\.[0-9]+)?$'
AND CAST(civ.CHART_ASSESS_ITEM_OPTION_SCORE AS NUMERIC) >= 4
);
-- 工作簿第 30 行 IP_WDO_DIS_PAT_CNT_CANPAIN_TRT_EFF 治疗后有效缓解的癌症疼痛出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     30,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis tumor
WHERE tumor.encounter_id = m.encounter_id
AND tumor.hospital_soid = m.hospital_soid
AND tumor.is_del = 0
AND tumor.diagnosis_no ~* '^C([0-8][0-9]|9[0-7])([.]|[0-9]|$)'
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis pain
WHERE pain.encounter_id = m.encounter_id
AND pain.hospital_soid = m.hospital_soid
AND pain.is_del = 0
AND pain.diagnosis_no LIKE ANY (ARRAY['R52.1%',
     'R52.2%',
     'R52.9%'])
)
AND (
EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_icd_operation ot
WHERE ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID 
AND ot.hospital_soid = m.hospital_soid
AND (
ot.OPERATION_NO LIKE '04.2x05%'
OR ot.OPERATION_NO LIKE '04.2x07%'
OR ot.OPERATION_NO LIKE '04.2x08%'
OR ot.OPERATION_NO LIKE '04.2x11%'
OR ot.OPERATION_NO LIKE '04.2x%'
OR ot.OPERATION_NO LIKE '03.9300%'
OR ot.OPERATION_NO LIKE '04.9200%'
OR ot.OPERATION_NO LIKE '86.0600%'
OR ot.OPERATION_NO LIKE '86.0601%'
)
)
OR
(
EXISTS (
SELECT 1 
FROM tmp.tmp_pain_qctag_inp_rpt_03_score_last t 
WHERE t.encounter_id = m.encounter_id 
AND t.hospital_soid = m.hospital_soid 
AND t.score < 3)
OR
EXISTS (
SELECT 1 
FROM tmp.tmp_pain_qctag_inp_rpt_03_score_first b
JOIN tmp.tmp_pain_qctag_inp_rpt_03_score_last p ON p.encounter_id = b.encounter_id 
AND p.hospital_soid = b.hospital_soid
WHERE b.encounter_id = m.encounter_id 
AND b.hospital_soid = m.hospital_soid 
AND p.encounter_id = m.encounter_id 
AND p.hospital_soid = m.hospital_soid
AND b.score > 0 
AND (b.score - p.score) / NULLIF(b.score,
     0) >= 0.50
)
OR
EXISTS (
SELECT 1 
FROM tmp.tmp_pain_qctag_inp_rpt_03_dose_summary d 
WHERE d.encounter_id = m.encounter_id 
AND d.hospital_soid = m.hospital_soid 
AND d.first_dose > 0 
AND d.last_dose <= d.first_dose * 0.5)
OR
(
EXISTS (
SELECT 1 
FROM tmp.tmp_pain_qctag_inp_rpt_03_flare_count flare 
WHERE flare.encounter_id = m.encounter_id 
AND flare.hospital_soid = m.hospital_soid 
AND flare.event_count::numeric / GREATEST(COALESCE(EXTRACT(EPOCH 
FROM (m.DISCHARGED_DATE - m.ADMITTED_DATE)) / 86400.0,
     1),
     1) BETWEEN 0.0001 
AND 2.9999)
)
OR
EXISTS (
SELECT 1
FROM ods_win60.chart_item_value civ
INNER JOIN ods_win60.chart_main cm ON cm.CHART_MAIN_ID = civ.CHART_MAIN_ID 
AND cm.hospital_soid = civ.hospital_soid
WHERE cm.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND cm.hospital_soid = m.hospital_soid
AND civ.IS_DEL = 0 
AND cm.IS_DEL = 0
AND civ.CHART_ITEM_NAME ~ '运动功能|消化功能|功能状态|功能改善'
AND civ.CHART_ITEM_VALUE_CONTENT ~ '改善|好转|恢复|提高'
)
));
-- 工作簿第 33 行 IP_WDO_DIS_PAT_CNT_CANPAIN_SURG_DTH 术后院内死亡的癌症疼痛手术出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     33,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis tumor
WHERE tumor.encounter_id = m.encounter_id
AND tumor.hospital_soid = m.hospital_soid
AND tumor.is_del = 0
AND tumor.diagnosis_no ~* '^C([0-8][0-9]|9[0-7])([.]|[0-9]|$)'
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis pain
WHERE pain.encounter_id = m.encounter_id
AND pain.hospital_soid = m.hospital_soid
AND pain.is_del = 0
AND pain.diagnosis_no LIKE ANY (ARRAY['R52.1%',
     'R52.2%',
     'R52.9%'])
)
AND  EXISTS (
select  1
from  ods_win60.mahp_dmts_icd_operation a5
where a5.MAHP_DMTS_ID = m.MAHP_DMTS_ID 
AND a5.hospital_soid = m.hospital_soid
AND  ( a5.OPERATION_NO LIKE '04.2x%'
OR a5.OPERATION_NO LIKE '03.9300%'
OR a5.OPERATION_NO LIKE '04.9200%'
OR a5.OPERATION_NO LIKE '86.0600%'
OR a5.OPERATION_NO LIKE '86.0601%'
))
AND  EXISTS (
select  1
from  ods_win60.mahp_dmts_main a3
where a3.MAHP_DMTS_ID = m.MAHP_DMTS_ID 
AND a3.hospital_soid = m.hospital_soid
AND a3.DISCHARGE_TYPE_NO ='5'
);
-- 工作簿第 34 行 IP_WDO_DIS_PAT_CNT_CANPAIN_SURG 癌症疼痛手术治疗出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     34,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis tumor
WHERE tumor.encounter_id = m.encounter_id
AND tumor.hospital_soid = m.hospital_soid
AND tumor.is_del = 0
AND tumor.diagnosis_no ~* '^C([0-8][0-9]|9[0-7])([.]|[0-9]|$)'
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis pain
WHERE pain.encounter_id = m.encounter_id
AND pain.hospital_soid = m.hospital_soid
AND pain.is_del = 0
AND pain.diagnosis_no LIKE ANY (ARRAY['R52.1%',
     'R52.2%',
     'R52.9%'])
)
AND  EXISTS (
select  1
from  ods_win60.mahp_dmts_icd_operation a5
where a5.MAHP_DMTS_ID = m.MAHP_DMTS_ID 
AND a5.hospital_soid = m.hospital_soid
AND a5.is_del = 0
AND  ( a5.OPERATION_NO LIKE '04.2x%'
OR a5.OPERATION_NO LIKE '03.9300%'
OR a5.OPERATION_NO LIKE '04.9200%'
OR a5.OPERATION_NO LIKE '86.0600%'
OR a5.OPERATION_NO LIKE '86.0601%'
));
-- 工作簿第 31 行 IP_WDO_DIS_PAT_CNT_CANPAIN_TRT 治疗的癌症疼痛出院人次
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_05_hits
(
encounter_id,
workbook_row,
hospital_soid
)
SELECT DISTINCT m.encounter_id,
     31,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN ods_win60.mahp_dmts_main m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
WHERE m.IS_DEL = 0
AND m.MAHP_STATUS = '958566'
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis tumor
WHERE tumor.encounter_id = m.encounter_id
AND tumor.hospital_soid = m.hospital_soid
AND tumor.is_del = 0
AND tumor.diagnosis_no ~* '^C([0-8][0-9]|9[0-7])([.]|[0-9]|$)'
)
AND EXISTS (
SELECT 1
FROM ods_win60.inp_patient_enc_diagnosis pain
WHERE pain.encounter_id = m.encounter_id
AND pain.hospital_soid = m.hospital_soid
AND pain.is_del = 0
AND pain.diagnosis_no LIKE ANY (ARRAY['R52.1%',
     'R52.2%',
     'R52.9%'])
)
AND (
EXISTS (
SELECT 1
FROM tmp.tmp_pain_qctag_inp_rpt_05_hits h
WHERE h.encounter_id = m.encounter_id
AND h.hospital_soid = m.hospital_soid
AND h.workbook_row IN (34)
)
OR EXISTS (
SELECT 1
FROM ods_win60.cycle_inp_exec_plan_status ce
JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_item_id = ce.cli_order_item_id
AND oi.cli_order_id = ce.cli_order_id
AND oi.encounter_id = ce.encounter_id
AND oi.hospital_soid = ce.hospital_soid
JOIN ods_win60.inp_cli_order oo
ON oo.cli_order_id = oi.cli_order_id
AND oo.encounter_id = oi.encounter_id
AND oo.hospital_soid = oi.hospital_soid
WHERE ce.encounter_id = m.encounter_id
AND ce.hospital_soid = m.hospital_soid
AND ce.is_del = 0
AND COALESCE(ce.lake_del_flag,
     0) = 0
AND oi.is_del = 0
AND oo.is_del = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(oo.lake_del_flag,
     0) = 0
AND ce.node_type_code = 399672850
AND ce.operate_time IS NOT NULL
AND COALESCE(oo.cli_order_status,
     0) NOT IN (98440,
     98441,
     399670151,
     399679731)
AND (
oi.order_item_content LIKE ANY (ARRAY[
'%可待因%',
     '%双氢可待因%',
     '%吗啡%',
     '%芬太尼%',
     '%哌替啶%',
     '%舒芬太尼%',
     '%瑞芬太尼%'
])
OR (
oi.order_item_content ~* '癌症疼痛|癌症痛|癌痛'
AND oi.order_item_content ~ '镇痛|神经阻滞|疼痛治疗|物理治疗'
)
)
)
);
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_06_flags;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_06_flags (
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id numeric(19,
    0) NOT NULL,
encounter_id_text varchar(64),
ods_row_009 boolean,
ods_row_010 boolean,
ods_row_012 boolean,
ods_row_013 boolean,
ods_row_015 boolean,
ods_row_016 boolean,
ods_row_018 boolean,
ods_row_019 boolean,
ods_row_021 boolean,
ods_row_022 boolean,
ods_row_024 boolean,
ods_row_025 boolean,
ods_row_027 boolean,
ods_row_028 boolean,
ods_row_030 boolean,
ods_row_031 boolean,
ods_row_033 boolean,
ods_row_034 boolean,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_06_flags
(
encounter_id,
encounter_id_text,
ods_row_009,
ods_row_010,
ods_row_012,
ods_row_013,
ods_row_015,
ods_row_016,
ods_row_018,
ods_row_019,
ods_row_021,
ods_row_022,
ods_row_024,
ods_row_025,
ods_row_027,
ods_row_028,
ods_row_030,
ods_row_031,
ods_row_033,
ods_row_034,
hospital_soid
)
SELECT
k.encounter_id,
CAST(k.encounter_id AS VARCHAR),
BOOL_OR(h.workbook_row = 9) AS ods_row_009,
BOOL_OR(h.workbook_row = 10) AS ods_row_010,
BOOL_OR(h.workbook_row = 12) AS ods_row_012,
BOOL_OR(h.workbook_row = 13) AS ods_row_013,
BOOL_OR(h.workbook_row = 15) AS ods_row_015,
BOOL_OR(h.workbook_row = 16) AS ods_row_016,
BOOL_OR(h.workbook_row = 18) AS ods_row_018,
BOOL_OR(h.workbook_row = 19) AS ods_row_019,
BOOL_OR(h.workbook_row = 21) AS ods_row_021,
BOOL_OR(h.workbook_row = 22) AS ods_row_022,
BOOL_OR(h.workbook_row = 24) AS ods_row_024,
BOOL_OR(h.workbook_row = 25) AS ods_row_025,
BOOL_OR(h.workbook_row = 27) AS ods_row_027,
BOOL_OR(h.workbook_row = 28) AS ods_row_028,
BOOL_OR(h.workbook_row = 30) AS ods_row_030,
BOOL_OR(h.workbook_row = 31) AS ods_row_031,
BOOL_OR(h.workbook_row = 33) AS ods_row_033,
BOOL_OR(h.workbook_row = 34) AS ods_row_034,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN tmp.tmp_pain_qctag_inp_rpt_05_hits h ON h.encounter_id = k.encounter_id 
AND h.hospital_soid = k.hospital_soid
GROUP BY k.hospital_soid,
     k.encounter_id;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_07_visit;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_07_visit (
source_hospital_soid numeric(19,
    0) NOT NULL,
encounter_id varchar(64) NOT NULL,
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
admit_at timestamp,
admit_dept_id varchar(64),
admit_dept_no varchar(32),
admit_dept_name varchar(64),
discharge_at timestamp,
disch_dept_id varchar(64),
disch_dept_no varchar(32),
disch_dept_name varchar(64),
attending_doctor_id varchar(64),
attending_doctor_no varchar(64),
attending_doctor_name varchar(128),
primary_diag_no varchar(64),
primary_diag_name varchar(128),
diag_code_set varchar(4000),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64),
hospital_soid varchar(64),
sys_soid varchar(64),
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (encounter_id,
     source_hospital_soid)
) DISTRIBUTED BY (encounter_id,
     source_hospital_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_07_visit
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
discharge_at,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
current_status,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
record_at,
admit_at,
admit_dept_id,
admit_dept_no,
admit_dept_name,
disch_dept_id,
disch_dept_no,
disch_dept_name,
primary_diag_no,
primary_diag_name,
diag_code_set,
source_hospital_soid
)
SELECT
CAST(k.encounter_id AS VARCHAR) AS encounter_id,
CAST(ie.encounter_type_code AS VARCHAR) AS encounter_type_code,
ev.value_no AS encounter_type_no,
ev.value_desc AS encounter_type_name,
CAST(COALESCE(ir.person_id,
     ie.person_id) AS VARCHAR) AS person_id,
LEFT(COALESCE(ir.full_name,
     ie.full_name),
     128) AS full_name,
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS birth_date,
CAST(ie.gender_code AS VARCHAR) AS gender_code,
gv.value_no AS gender_no,
gv.value_desc AS gender_name,
ie.discharged_from_hospital_at AS discharge_at,
CAST(d.employee_id AS VARCHAR) AS attending_doctor_id,
d.employee_no AS attending_doctor_no,
LEFT(d.employee_name,
     128) AS attending_doctor_name,
CAST(hos.id AS VARCHAR) AS hospital_area_id,
LEFT(hos.code,
     64) AS hospital_area_no,
COALESCE(CAST(org.id AS VARCHAR),
     CAST(ie.hospital_soid AS VARCHAR)) AS hosp_scope_soid,
CAST(org.id AS VARCHAR) AS hospital_soid,
'1' AS current_status,
'WIN60' AS sys_soid,
0 AS is_del,
ie.created_at AS created_at,
ie.modified_at AS modified_at,
'WIN60' AS sys_data_source,
'0' AS is_sync,
CURRENT_TIMESTAMP AS local_created_at,
CURRENT_TIMESTAMP AS local_modified_at,
CAST(ie.lake_modified_at AS VARCHAR) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS VARCHAR) AS local_table_created_at,
ie.discharged_from_hospital_at AS record_at,
ie.first_admitted_to_ward_at AS admit_at,
CAST(ie.adm_dept_id AS VARCHAR) AS admit_dept_id,
LEFT(da.org_no,
     32) AS admit_dept_no,
LEFT(da.org_name,
     64) AS admit_dept_name,
CAST(ie.current_dept_id AS VARCHAR) AS disch_dept_id,
LEFT(COALESCE(dc.org_no,
     ie.current_dept_no),
     32) AS disch_dept_no,
LEFT(COALESCE(dc.org_name,
     ie.current_dept_name),
     64) AS disch_dept_name,
LEFT(x.diagnosis_no,
     64) AS primary_diag_no,
LEFT(x.diagnosis_desc,
     128) AS primary_diag_name,
LEFT(z.diag_code_set,
     4000) AS diag_code_set,
k.hospital_soid
FROM tmp.tmp_pain_qctag_inp_rpt_main k
JOIN tmp.tmp_pain_qctag_inp_rpt_06_flags flags ON flags.encounter_id = k.encounter_id 
AND flags.hospital_soid = k.hospital_soid
JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = k.encounter_id 
AND ie.hospital_soid = k.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid 
AND ir.is_del = 0
LEFT JOIN ods_win60.organization dc ON dc.org_id = ie.current_dept_id
AND dc.hospital_soid = ie.hospital_soid 
AND dc.is_del = 0
LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_01_doctor d ON d.encounter_id = ie.encounter_id 
AND d.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code 
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code 
AND org.is_del = '0'
LEFT JOIN public.value_set ev ON CAST(ie.encounter_type_code AS VARCHAR) = ev.value_id
LEFT JOIN public.value_set gv ON CAST(ie.gender_code AS VARCHAR) = gv.value_id
LEFT JOIN ods_win60.organization da ON da.org_id = ie.adm_dept_id
AND da.hospital_soid = ie.hospital_soid 
AND da.is_del = 0
LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_02_primary_dx x ON x.encounter_id = k.encounter_id 
AND x.hospital_soid = k.hospital_soid
LEFT JOIN tmp.tmp_pain_qctag_inp_rpt_04_diagnosis_codes z ON z.encounter_id = k.encounter_id 
AND z.hospital_soid = k.hospital_soid;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_99_final;
CREATE TABLE tmp.tmp_pain_qctag_inp_rpt_99_final (
encounter_id varchar(64) NOT NULL,
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name varchar(128),
birth_date date,
gender_code varchar(64),
gender_no varchar(64),
gender_name varchar(128),
record_at timestamp,
admit_at timestamp,
admit_dept_id varchar(64),
admit_dept_no varchar(32),
admit_dept_name varchar(64),
discharge_at timestamp,
disch_dept_id varchar(64),
disch_dept_no varchar(32),
disch_dept_name varchar(64),
attending_doctor_id varchar(64),
attending_doctor_no varchar(64),
attending_doctor_name varchar(128),
primary_diag_no varchar(64),
primary_diag_name varchar(128),
diag_code_set varchar(4000),
phn_diag_flag varchar(8),
phn_first_diag_flag varchar(8),
canpain_diag_flag varchar(8),
paineval_8h_flag varchar(8),
fulleval_24h_flag varchar(8),
mentaleval_flag varchar(8),
modsev_flag varchar(8),
trt_flag varchar(8),
phn_1ldrug_flag varchar(8),
opioid_flag varchar(8),
surg_flag varchar(8),
surg_comp_flag varchar(8),
surg_death_flag varchar(8),
phn_trt_eff_flag varchar(8),
canpain_trt_eff_flag varchar(8),
current_status varchar(64),
hospital_area_id varchar(64),
hospital_area_no varchar(64),
hosp_scope_soid varchar(64) NOT NULL,
hospital_soid varchar(64),
sys_soid varchar(64) NOT NULL,
is_del smallint,
created_at timestamp,
modified_at timestamp,
sys_data_source varchar(32),
is_sync varchar(8),
local_created_at timestamp,
local_modified_at timestamp,
source_table_created_at varchar(64),
local_table_created_at varchar(64),
PRIMARY KEY (encounter_id,
     sys_soid,
     hosp_scope_soid)
) DISTRIBUTED BY (encounter_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_pain_qctag_inp_rpt_99_final
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
admit_at,
admit_dept_id,
admit_dept_no,
admit_dept_name,
discharge_at,
disch_dept_id,
disch_dept_no,
disch_dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
primary_diag_no,
primary_diag_name,
diag_code_set,
phn_diag_flag,
phn_first_diag_flag,
canpain_diag_flag,
paineval_8h_flag,
fulleval_24h_flag,
mentaleval_flag,
modsev_flag,
trt_flag,
phn_1ldrug_flag,
opioid_flag,
surg_flag,
surg_comp_flag,
surg_death_flag,
phn_trt_eff_flag,
canpain_trt_eff_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
v.encounter_id AS ENCOUNTER_ID,
     -- 就诊标识
v.encounter_type_code AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
v.person_id AS PERSON_ID,
     -- 个人信息标识
v.full_name AS FULL_NAME,
     -- 姓名
v.birth_date AS BIRTH_DATE,
     -- 出生日期
v.gender_code AS GENDER_CODE,
     -- 性别代码
v.gender_no AS GENDER_NO,
     -- 性别编码
v.gender_name AS GENDER_NAME,
     -- 性别名称
v.record_at AS RECORD_AT,
     -- 记录时间
v.admit_at AS ADMIT_AT,
     -- 入院时间
v.admit_dept_id AS ADMIT_DEPT_ID,
     -- 入院科室标识
v.admit_dept_no AS ADMIT_DEPT_NO,
     -- 入院科室编码
v.admit_dept_name AS ADMIT_DEPT_NAME,
     -- 入院科室名称
v.discharge_at AS DISCHARGE_AT,
     -- 出院时间
v.disch_dept_id AS DISCH_DEPT_ID,
     -- 出院科室标识
v.disch_dept_no AS DISCH_DEPT_NO,
     -- 出院科室编码
v.disch_dept_name AS DISCH_DEPT_NAME,
     -- 出院科室名称
v.attending_doctor_id AS ATTENDING_DOCTOR_ID,
     -- 主治医生标识
v.attending_doctor_no AS ATTENDING_DOCTOR_NO,
     -- 主治医生工号
v.attending_doctor_name AS ATTENDING_DOCTOR_NAME,
     -- 主治医生姓名
v.primary_diag_no AS PRIMARY_DIAG_NO,
     -- 主诊断编码
v.primary_diag_name AS PRIMARY_DIAG_NAME,
     -- 主诊断名称
v.diag_code_set AS DIAG_CODE_SET,
     -- 诊断代码集
CASE 
WHEN f.ods_row_022 
THEN '98175' 
ELSE '98176' 
END AS PHN_DIAG_FLAG,
     -- PHN诊断标志
CASE 
WHEN f.ods_row_013 
THEN '98175' 
ELSE '98176' 
END AS PHN_FIRST_DIAG_FLAG,
     -- PHN初诊标志
CASE 
WHEN f.ods_row_025 
OR f.ods_row_031 
THEN '98175' 
ELSE '98176' 
END AS CANPAIN_DIAG_FLAG,
     -- 癌症疼痛诊断标志
CASE 
WHEN f.ods_row_009 
THEN '98175' 
ELSE '98176' 
END AS PAINEVAL_8H_FLAG,
     -- 入院8h内疼痛评估完成标志
CASE 
WHEN f.ods_row_024 
THEN '98175' 
ELSE '98176' 
END AS FULLEVAL_24H_FLAG,
     -- 入院24h内疼痛全面评估完成标志
CASE 
WHEN f.ods_row_021 
THEN '98175' 
ELSE '98176' 
END AS MENTALEVAL_FLAG,
     -- 精神心理评估完成标志
CASE 
WHEN f.ods_row_028 
THEN '98175' 
ELSE '98176' 
END AS MODSEV_FLAG,
     -- 中重度疼痛标志
CASE 
WHEN f.ods_row_016 
OR f.ods_row_031 
THEN '98175' 
ELSE '98176' 
END AS TRT_FLAG,
     -- 治疗标志
CASE 
WHEN f.ods_row_012 
THEN '98175' 
ELSE '98176' 
END AS PHN_1LDRUG_FLAG,
     -- PHN一线药物使用标志
CASE 
WHEN f.ods_row_027 
THEN '98175' 
ELSE '98176' 
END AS OPIOID_FLAG,
     -- 阿片类药物使用标志
CASE 
WHEN f.ods_row_019 
OR f.ods_row_034 
THEN '98175' 
ELSE '98176' 
END AS SURG_FLAG,
     -- 疼痛手术治疗标志
CASE 
WHEN f.ods_row_018 
THEN '98175' 
ELSE '98176' 
END AS SURG_COMP_FLAG,
     -- 疼痛手术并发症标志
CASE 
WHEN f.ods_row_033 
THEN '98175' 
ELSE '98176' 
END AS SURG_DEATH_FLAG,
     -- 疼痛手术术后院内死亡标志
CASE 
WHEN f.ods_row_015 
THEN '98175' 
ELSE '98176' 
END AS PHN_TRT_EFF_FLAG,
     -- PHN治疗后有效缓解标志
CASE 
WHEN f.ods_row_030 
THEN '98175' 
ELSE '98176' 
END AS CANPAIN_TRT_EFF_FLAG,
     -- 癌症疼痛治疗后有效缓解标志
v.current_status AS CURRENT_STATUS,
     -- 当前记录状态
v.hospital_area_id AS HOSPITAL_AREA_ID,
     -- 院区标识
v.hospital_area_no AS HOSPITAL_AREA_NO,
     -- 院区编码
v.hosp_scope_soid AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
v.hospital_soid AS HOSPITAL_SOID,
     -- 医院SOID
v.sys_soid AS SYS_SOID,
     -- 系统SOID
v.is_del AS IS_DEL,
     -- 逻辑删除
v.created_at AS CREATED_AT,
     -- 创建日期时间
v.modified_at AS MODIFIED_AT,
     -- 最后修改日期时间
v.sys_data_source AS SYS_DATA_SOURCE,
     -- sys_data_source
v.is_sync AS IS_SYNC,
     -- is_sync
CASE 
WHEN old.encounter_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS LOCAL_CREATED_AT,
     -- local_created_at
v.local_modified_at AS LOCAL_MODIFIED_AT,
     -- local_modified_at
v.source_table_created_at AS SOURCE_TABLE_CREATED_AT,
     -- source_table_created_at
v.local_table_created_at AS LOCAL_TABLE_CREATED_AT -- local_table_created_at
FROM tmp.tmp_pain_qctag_inp_rpt_07_visit v
JOIN tmp.tmp_pain_qctag_inp_rpt_06_flags f ON v.encounter_id = f.encounter_id_text 
AND v.source_hospital_soid = f.hospital_soid
LEFT JOIN public.PAIN_QCTAG_INP_RPT old ON old.encounter_id = v.encounter_id 
AND old.sys_soid = v.sys_soid 
AND old.hosp_scope_soid = v.hosp_scope_soid;
DELETE 
FROM public.PAIN_QCTAG_INP_RPT t
USING tmp.tmp_pain_qctag_inp_rpt_99_final f
WHERE t.encounter_id = f.encounter_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid;
INSERT INTO public.PAIN_QCTAG_INP_RPT
(
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
full_name,
birth_date,
gender_code,
gender_no,
gender_name,
record_at,
admit_at,
admit_dept_id,
admit_dept_no,
admit_dept_name,
discharge_at,
disch_dept_id,
disch_dept_no,
disch_dept_name,
attending_doctor_id,
attending_doctor_no,
attending_doctor_name,
primary_diag_no,
primary_diag_name,
diag_code_set,
phn_diag_flag,
phn_first_diag_flag,
canpain_diag_flag,
paineval_8h_flag,
fulleval_24h_flag,
mentaleval_flag,
modsev_flag,
trt_flag,
phn_1ldrug_flag,
opioid_flag,
surg_flag,
surg_comp_flag,
surg_death_flag,
phn_trt_eff_flag,
canpain_trt_eff_flag,
current_status,
hospital_area_id,
hospital_area_no,
hosp_scope_soid,
hospital_soid,
sys_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at
)
SELECT
f.encounter_id,
     -- 就诊标识
f.encounter_type_code,
     -- 就诊类型代码
f.encounter_type_no,
     -- 就诊类型编码
f.encounter_type_name,
     -- 就诊类型名称
f.person_id,
     -- 个人信息标识
f.full_name,
     -- 姓名
f.birth_date,
     -- 出生日期
f.gender_code,
     -- 性别代码
f.gender_no,
     -- 性别编码
f.gender_name,
     -- 性别名称
f.record_at,
     -- 记录时间
f.admit_at,
     -- 入院时间
f.admit_dept_id,
     -- 入院科室标识
f.admit_dept_no,
     -- 入院科室编码
f.admit_dept_name,
     -- 入院科室名称
f.discharge_at,
     -- 出院时间
f.disch_dept_id,
     -- 出院科室标识
f.disch_dept_no,
     -- 出院科室编码
f.disch_dept_name,
     -- 出院科室名称
f.attending_doctor_id,
     -- 主治医生标识
f.attending_doctor_no,
     -- 主治医生工号
f.attending_doctor_name,
     -- 主治医生姓名
f.primary_diag_no,
     -- 主诊断编码
f.primary_diag_name,
     -- 主诊断名称
f.diag_code_set,
     -- 诊断代码集
f.phn_diag_flag,
     -- PHN诊断标志
f.phn_first_diag_flag,
     -- PHN初诊标志
f.canpain_diag_flag,
     -- 癌症疼痛诊断标志
f.paineval_8h_flag,
     -- 入院8h内疼痛评估完成标志
f.fulleval_24h_flag,
     -- 入院24h内疼痛全面评估完成标志
f.mentaleval_flag,
     -- 精神心理评估完成标志
f.modsev_flag,
     -- 中重度疼痛标志
f.trt_flag,
     -- 治疗标志
f.phn_1ldrug_flag,
     -- PHN一线药物使用标志
f.opioid_flag,
     -- 阿片类药物使用标志
f.surg_flag,
     -- 疼痛手术治疗标志
f.surg_comp_flag,
     -- 疼痛手术并发症标志
f.surg_death_flag,
     -- 疼痛手术术后院内死亡标志
f.phn_trt_eff_flag,
     -- PHN治疗后有效缓解标志
f.canpain_trt_eff_flag,
     -- 癌症疼痛治疗后有效缓解标志
f.current_status,
     -- 当前记录状态
f.hospital_area_id,
     -- 院区标识
f.hospital_area_no,
     -- 院区编码
f.hosp_scope_soid,
     -- 医疗机构SOID
f.hospital_soid,
     -- 医院SOID
f.sys_soid,
     -- 系统SOID
f.is_del,
     -- 逻辑删除
f.created_at,
     -- 创建日期时间
f.modified_at,
     -- 最后修改日期时间
f.sys_data_source,
     -- sys_data_source
f.is_sync,
     -- is_sync
f.local_created_at,
     -- local_created_at
f.local_modified_at,
     -- local_modified_at
f.source_table_created_at,
     -- source_table_created_at
f.local_table_created_at -- local_table_created_at
FROM tmp.tmp_pain_qctag_inp_rpt_99_final f;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_99_final;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_07_visit;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_06_flags;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_05_hits;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_04_diagnosis_codes;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_flare_count;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_dose_summary;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_dose_rank;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_score_after7;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_score_last;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_03_score_first;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_02_primary_dx;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_01_doctor;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_00_out_history;
DROP TABLE IF EXISTS tmp.tmp_pain_qctag_inp_rpt_main;
```

