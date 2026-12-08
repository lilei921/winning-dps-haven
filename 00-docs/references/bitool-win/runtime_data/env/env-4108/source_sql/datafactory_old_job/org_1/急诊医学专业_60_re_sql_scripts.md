# 作业: 急诊医学专业_60_re - SQL脚本

共 7 个子作业

## 子作业 1 (job516450013250316290 - ET_QCTAG_ENCOUNTER_60_re)


```sql

```

## 子作业 2 (job516450026135218178 - ET_QCTAG_HRC_60_re)

目标表：PUBLIC.ET_QCTAG_HRC


```sql
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_main;
CREATE TABLE tmp.tmp_et_qctag_hrc_main
(
employee_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
org_id numeric(19,
    0) NOT NULL,
org_no character varying(64),
org_name character varying(512),
employee_no character varying(64),
employee_name character varying(256),
employee_status numeric(19,
    0),
employment_type_code numeric(19,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
PRIMARY KEY (employee_id,
     hospital_soid,
     org_id)
) DISTRIBUTED BY (employee_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_hrc_main
(
employee_id,
hospital_soid,
org_id,
org_no,
org_name,
employee_no,
employee_name,
employee_status,
employment_type_code,
created_at,
modified_at,
lake_modified_at
)
SELECT DISTINCT
a.employee_id,
a.hospital_soid,
dept.org_id,
dept.org_no,
dept.org_name,
a.employee_no,
a.employee_name,
a.employee_status,
a.employment_type_code,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM ods_win60.EMPLOYEE_INFO a
INNER JOIN ods_win60.ORGANIZATION_X_EMPLOYEE oxe
ON oxe.employee_id   = a.employee_id
AND oxe.hospital_soid = a.hospital_soid
AND oxe.is_del = 0
INNER JOIN ods_win60.organization dept
ON dept.org_id        = oxe.org_id
AND dept.hospital_soid = a.hospital_soid
WHERE a.is_del=0
and a.employee_status = '98360'
and dept.org_name like '%急诊%'
and a.employment_type_code IN ('253530',
    '253531',
    '253535')
AND dept.org_type_code IN ('230267',
    '152638') 
AND dept.org_status='98360' 
AND dept.is_del=0
;
-- EM_DEPT_FLAG / ON_DUTY_FLAG / FULL_TIME_FLAG 由已验证源字段推导；继续教育源端无可用字段，按 HDW 规则固定 98175。
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_90_values;
CREATE TABLE tmp.tmp_et_qctag_hrc_90_values
(
sys_soid character varying,
hosp_scope_soid character varying,
hospital_soid character varying(255),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying,
local_table_created_at character varying,
source_hospital_soid numeric(19,
    0),
report_detail_id text,
stat_date_at text,
stat_type_no character varying,
stat_type_name character varying,
stat_source_no character varying,
stat_source_name character varying,
stat_dat_ver timestamp without time zone,
dept_id character varying,
dept_no character varying(64),
dept_name text,
employee_id character varying,
employee_no character varying(64),
employee_name text,
is_ed_doctor text,
is_ed_nurse text,
em_dept_flag character varying,
on_duty_flag character varying,
full_time_flag character varying,
continuing_edu_flag character varying
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_hrc_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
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
is_ed_doctor,
is_ed_nurse,
em_dept_flag,
on_duty_flag,
full_time_flag,
continuing_edu_flag
)
SELECT
CAST('WIN60' AS varchar) AS sys_soid,
CAST(org.id AS varchar) AS hosp_scope_soid,
CASE 
WHEN hos.id IS NOT NULL 
THEN CAST(hos.id AS varchar) 
ELSE CAST(org.id AS varchar) 
END AS hospital_soid,
CAST(0 AS smallint) AS is_del,
a.created_at AS created_at,
a.modified_at AS modified_at,
CAST('WIN60' AS varchar) AS sys_data_source,
CAST('0' AS varchar) AS is_sync,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_created_at,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_modified_at,
CAST(a.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at,
a.hospital_soid AS source_hospital_soid,
MD5(a.employee_id::varchar || '|' || a.org_id::varchar || '|' || a.hospital_soid::varchar) AS report_detail_id,
TO_CHAR(CURRENT_DATE - 1,
    'YYYYMMDD') AS stat_date_at,
CAST('01' AS varchar) AS stat_type_no,
CAST('日报' AS varchar) AS stat_type_name,
CAST('01' AS varchar) AS stat_source_no,
CAST('业务定期汇总' AS varchar) AS stat_source_name,
CAST(CURRENT_TIMESTAMP AS timestamp) AS stat_dat_ver,
CAST(a.org_id AS varchar) AS dept_id,
a.org_no AS dept_no,
LEFT(a.org_name,
    64) AS dept_name,
CAST(a.employee_id AS varchar) AS employee_id,
a.employee_no AS employee_no,
LEFT(a.employee_name,
    128) AS employee_name,
CASE 
WHEN a.employment_type_code IN (253530,
    253531) 
THEN '98175' 
ELSE '98176' 
END AS is_ed_doctor,
CASE 
WHEN a.employment_type_code = 253535 
THEN '98175' 
ELSE '98176' 
END AS is_ed_nurse,
CASE 
WHEN a.org_name LIKE '%急诊%' 
THEN '98175' 
ELSE '98176' 
END AS em_dept_flag,
CASE 
WHEN a.employee_status = 98360 
THEN '98175' 
ELSE '98176' 
END AS on_duty_flag,
CASE 
WHEN a.employment_type_code IN (253530,
    253531,
    253535) 
THEN '98175' 
ELSE '98176' 
END AS full_time_flag,
CAST('98175' AS varchar) AS continuing_edu_flag
FROM tmp.tmp_et_qctag_hrc_main a
JOIN public.basedata_organization org ON CAST(a.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos ON hos.parent_id = org.id 
AND hos.hospital_district_flag = '1' 
AND hos.is_del = '0'
;
-- 排班天数按前一日快照统计，物化为临时表，避免在最终插入中使用派生表。
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_sched;
CREATE TABLE tmp.tmp_et_qctag_hrc_sched
(
schedule_doctor_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
sched_days numeric(9,
    2),
PRIMARY KEY (schedule_doctor_id,
     hospital_soid)
) DISTRIBUTED BY (schedule_doctor_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_hrc_sched
(
schedule_doctor_id,
hospital_soid,
sched_days
)
SELECT
ods.schedule_doctor_id,
os.hospital_soid,
COUNT(DISTINCT os.scheduled_date::date) AS sched_days
FROM ods_win60.outp_doctor_schedule ods
JOIN ods_win60.outp_schedule os
ON os.outp_sched_id = ods.outp_sched_id 
AND os.hospital_soid = ods.hospital_soid
WHERE ods.is_del = 0 
AND os.is_del = 0
AND os.scheduled_date::date = CURRENT_DATE - 1
GROUP BY ods.schedule_doctor_id,
     os.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_et_qctag_hrc_99_final
(
report_detail_id character varying(64) NOT NULL,
stat_date_at character varying(8) NOT NULL,
stat_type_no character varying(64),
stat_type_name character varying(64),
stat_source_no character varying(64),
stat_source_name character varying(64),
stat_dat_ver timestamp without time zone,
dept_id character varying(64),
dept_no character varying(32),
dept_name character varying(64),
employee_id character varying(64),
employee_no character varying(64),
employee_name character varying(128),
is_ed_doctor character varying(8),
is_ed_nurse character varying(8),
on_duty_flag character varying(8),
full_time_flag character varying(8),
continuing_edu_flag character varying(8),
sched_days numeric(9,
    2),
work_days numeric(9,
    2),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
em_dept_flag character varying(8),
PRIMARY KEY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid)
) DISTRIBUTED BY (report_detail_id,
     stat_date_at,
     hosp_scope_soid,
     sys_soid);
INSERT INTO tmp.tmp_et_qctag_hrc_99_final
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
is_ed_doctor,
is_ed_nurse,
on_duty_flag,
full_time_flag,
continuing_edu_flag,
sched_days,
work_days,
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
local_table_created_at,
em_dept_flag
)
SELECT
CAST(v.report_detail_id AS character varying(64)) AS report_detail_id,
CAST(v.stat_date_at AS character varying(8)) AS stat_date_at,
CAST(v.stat_type_no AS character varying(64)) AS stat_type_no,
CAST(v.stat_type_name AS character varying(64)) AS stat_type_name,
CAST(v.stat_source_no AS character varying(64)) AS stat_source_no,
CAST(v.stat_source_name AS character varying(64)) AS stat_source_name,
CAST(v.stat_dat_ver AS timestamp without time zone) AS stat_dat_ver,
CAST(v.dept_id AS character varying(64)) AS dept_id,
CAST(v.dept_no AS character varying(32)) AS dept_no,
CAST(v.dept_name AS character varying(64)) AS dept_name,
CAST(v.employee_id AS character varying(64)) AS employee_id,
CAST(v.employee_no AS character varying(64)) AS employee_no,
CAST(v.employee_name AS character varying(128)) AS employee_name,
CAST(v.is_ed_doctor AS character varying(8)) AS is_ed_doctor,
CAST(v.is_ed_nurse AS character varying(8)) AS is_ed_nurse,
CAST(v.on_duty_flag AS character varying(8)) AS on_duty_flag,
CAST(v.full_time_flag AS character varying(8)) AS full_time_flag,
CAST(v.continuing_edu_flag AS character varying(8)) AS continuing_edu_flag,
CAST(COALESCE(sch.sched_days,
     0) AS numeric(9,
    2)) AS sched_days,
CAST(
CASE 
WHEN v.on_duty_flag = '98175' 
THEN COALESCE(sch.sched_days,
     0) 
ELSE 0 
END AS numeric(9,
    2)) AS work_days,
CAST(old.hospital_area_id AS character varying(64)) AS hospital_area_id,
CAST(old.hospital_area_no AS character varying(64)) AS hospital_area_no,
CAST(v.hosp_scope_soid AS character varying(64)) AS hosp_scope_soid,
CAST(v.hospital_soid AS character varying(64)) AS hospital_soid,
CAST(v.sys_soid AS character varying(64)) AS sys_soid,
CAST(v.is_del AS smallint) AS is_del,
CAST(v.created_at AS timestamp without time zone) AS created_at,
CAST(v.modified_at AS timestamp without time zone) AS modified_at,
CAST(v.sys_data_source AS character varying(32)) AS sys_data_source,
CAST(v.is_sync AS character varying(8)) AS is_sync,
CAST(
CASE 
WHEN old.report_detail_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at,
CAST(v.em_dept_flag AS character varying(8)) AS em_dept_flag
FROM tmp.tmp_et_qctag_hrc_90_values v
LEFT JOIN tmp.tmp_et_qctag_hrc_sched sch ON sch.schedule_doctor_id = CAST(v.employee_id AS numeric) 
AND sch.hospital_soid = v.source_hospital_soid
LEFT JOIN public.et_qctag_hrc old ON old.report_detail_id = v.report_detail_id 
AND old.stat_date_at = v.stat_date_at 
AND old.hosp_scope_soid = v.hosp_scope_soid 
AND old.sys_soid = v.sys_soid
;
DELETE 
FROM public.et_qctag_hrc t
USING tmp.tmp_et_qctag_hrc_99_final f
WHERE t.report_detail_id = f.report_detail_id 
AND t.stat_date_at = f.stat_date_at 
AND t.hosp_scope_soid = f.hosp_scope_soid 
AND t.sys_soid = f.sys_soid 
AND t.stat_date_at = TO_CHAR(CURRENT_DATE - 1,
     'YYYYMMDD')
;
INSERT INTO public.et_qctag_hrc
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
is_ed_doctor,
is_ed_nurse,
on_duty_flag,
full_time_flag,
continuing_edu_flag,
sched_days,
work_days,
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
local_table_created_at,
em_dept_flag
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
f.is_ed_doctor,
     -- 急诊医师标志
f.is_ed_nurse,
     -- 急诊护士标志
f.on_duty_flag,
     -- 在岗标志
f.full_time_flag,
     -- 全职标志
f.continuing_edu_flag,
     -- 继续教育达标标志
f.sched_days,
     -- 统计区间排班天数
f.work_days,
     -- 统计区间在岗天数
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
f.local_table_created_at,
     -- local_table_created_at
f.em_dept_flag -- 急诊科室标志
FROM tmp.tmp_et_qctag_hrc_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_99_final;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_90_values;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_sched;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_hrc_main;
```

## 子作业 3 (job516450039020120067 - ET_QCTAG_OPER_60_re)

目标表：PUBLIC.ET_QCTAG_OPER


```sql
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_main;
CREATE TABLE tmp.tmp_et_qctag_oper_main
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id_text character varying,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_oper_main
(
encounter_id,
hospital_soid,
encounter_id_text
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
WHERE m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set es ON es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
JOIN ods_win60.emg_emr_data_element s ON s.emg_emr_set_id = es.emg_emr_set_id 
AND s.hospital_soid = es.hospital_soid
WHERE (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.nis_catheter catheter
ON catheter.encounter_id = m.encounter_id 
AND catheter.hospital_soid = m.hospital_soid
WHERE catheter.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_01_s1;
CREATE TABLE tmp.tmp_et_qctag_oper_01_s1
(
emg_emr_data_element_id numeric(19,
    0),
emg_emr_set_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
data_element_plain_text text,
data_element_value_num numeric(19,
    2),
data_element_value_date timestamp without time zone,
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_oper_01_s1
(
emg_emr_data_element_id,
emg_emr_set_id,
hospital_soid,
data_element_plain_text,
data_element_value_num,
data_element_value_date,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_data_element_id,
a.emg_emr_set_id,
a.hospital_soid,
a.data_element_plain_text,
a.data_element_value_num,
a.data_element_value_date,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_oper_main k
JOIN ods_win60.emg_emr_set es ON es.encounter_id = k.encounter_id 
AND es.hospital_soid = k.hospital_soid
JOIN ods_win60.emg_emr_data_element a ON a.emg_emr_set_id = es.emg_emr_set_id 
AND a.hospital_soid = es.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_01_s2;
CREATE TABLE tmp.tmp_et_qctag_oper_01_s2
(
emg_emr_set_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
emr_created_at timestamp without time zone,
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_oper_01_s2
(
emg_emr_set_id,
encounter_id,
hospital_soid,
emr_created_at,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_set_id,
a.encounter_id,
a.hospital_soid,
a.emr_created_at,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_oper_main k
JOIN ods_win60.emg_emr_set a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_01_s3;
CREATE TABLE tmp.tmp_et_qctag_oper_01_s3
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
patient_name character varying(128),
first_visited_at timestamp without time zone,
first_finish_at timestamp without time zone,
last_finish_at timestamp without time zone,
enc_dept_id numeric(19,
    0),
enc_dept_no character varying(64),
enc_dept_name character varying(256),
first_visited_doctor_id numeric(19,
    0),
first_visited_doctor_no character varying(64),
first_visited_doctor_name character varying(128),
encounter_type_code numeric(19,
    0),
encounter_status numeric(19,
    0),
is_del numeric(6,
    0),
hospital_area_id numeric(19,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
encounter_id_text character varying
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_oper_01_s3
(
encounter_id,
hospital_soid,
person_id,
patient_name,
first_visited_at,
first_finish_at,
last_finish_at,
enc_dept_id,
enc_dept_no,
enc_dept_name,
first_visited_doctor_id,
first_visited_doctor_no,
first_visited_doctor_name,
encounter_type_code,
encounter_status,
is_del,
hospital_area_id,
created_at,
modified_at,
lake_modified_at,
encounter_id_text
)
SELECT
a.encounter_id,
a.hospital_soid,
a.person_id,
a.patient_name,
a.first_visited_at,
a.first_finish_at,
a.last_finish_at,
a.enc_dept_id,
a.enc_dept_no,
a.enc_dept_name,
a.first_visited_doctor_id,
a.first_visited_doctor_no,
a.first_visited_doctor_name,
a.encounter_type_code,
a.encounter_status,
a.is_del,
a.hospital_area_id,
a.created_at,
a.modified_at,
a.lake_modified_at,
k.encounter_id_text
FROM tmp.tmp_et_qctag_oper_main k
JOIN ods_win60.outpatient_encounter a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_20_hits;
CREATE TABLE tmp.tmp_et_qctag_oper_20_hits
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
workbook_row integer NOT NULL,
PRIMARY KEY (encounter_id,
     hospital_soid,
     workbook_row)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_oper_20_hits
(
encounter_id,
hospital_soid,
workbook_row
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     45 AS workbook_row
FROM tmp.tmp_et_qctag_oper_01_s3 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT 1
FROM tmp.tmp_et_qctag_oper_01_s1 cath
JOIN tmp.tmp_et_qctag_oper_01_s2 cath_es
ON cath_es.emg_emr_set_id = cath.emg_emr_set_id 
AND cath_es.hospital_soid = cath.hospital_soid
CROSS 
JOIN tmp.tmp_et_qctag_oper_01_s1 comp
JOIN tmp.tmp_et_qctag_oper_01_s2 comp_es
ON comp_es.emg_emr_set_id = comp.emg_emr_set_id 
AND comp_es.hospital_soid = comp.hospital_soid
WHERE cath_es.encounter_id = m.encounter_id 
AND cath_es.hospital_soid = m.hospital_soid
AND comp_es.encounter_id = m.encounter_id 
AND comp_es.hospital_soid = m.hospital_soid
AND cath.is_del = 0 
AND comp.is_del = 0 
AND cath_es.is_del = 0 
AND comp_es.is_del = 0
AND cath.data_element_plain_text ~ '静脉置管'
AND comp.data_element_plain_text ~ '脉损伤|严重出血|局部血肿|胸腔积血|腹膜后血肿'
AND COALESCE(comp.data_element_value_date,
     comp_es.emr_created_at) >= COALESCE(cath.data_element_value_date,
     cath_es.emr_created_at)
AND COALESCE(comp.data_element_value_date,
     comp_es.emr_created_at) <= COALESCE(cath.data_element_value_date,
     cath_es.emr_created_at) + INTERVAL '24 hours'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     46 AS workbook_row
FROM tmp.tmp_et_qctag_oper_01_s3 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_oper_01_s1 de
JOIN tmp.tmp_et_qctag_oper_01_s2 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text  ~ '静脉置管'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     catheter_type.hit
FROM tmp.tmp_et_qctag_oper_main k
JOIN tmp.tmp_et_qctag_oper_01_s3 m ON m.encounter_id = k.encounter_id 
AND m.hospital_soid = k.hospital_soid
JOIN ods_win60.nis_catheter catheter
ON catheter.encounter_id = m.encounter_id 
AND catheter.hospital_soid = m.hospital_soid
CROSS 
JOIN (
VALUES (101,
     '外周(静脉)?留置针|(^|[^a-z0-9])(pivc|pvc)([^a-z0-9]|$)'),
(102,
     '经外周静脉置入中心静脉导管|(^|[^a-z0-9])picc([^a-z0-9]|$)'),
(103,
     '输液港|(^|[^a-z0-9])port([^a-z0-9]|$)'),
(104,
     '动脉(置管|导管|留置针)'),
(100,
     '[^[:space:]]')
) AS catheter_type(hit,
     name_pattern)
WHERE m.is_del = 0 
AND m.encounter_type_code = 138139
AND m.encounter_status IN (152680,
     152681,
     152682,
     399643192,
     399661014)
AND catheter.is_del = 0 
AND COALESCE(catheter.lake_del_flag,
     0) = 0
AND catheter.intubated_at >= m.first_visited_at
AND (catheter.nis_catheter_name ~* catheter_type.name_pattern
OR catheter.catheter_type_desc ~* catheter_type.name_pattern)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_21_flags;
CREATE TABLE tmp.tmp_et_qctag_oper_21_flags
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
h45 integer,
h46 integer,
catheter_evidence integer,
pvc_flag integer,
picc_flag integer,
port_flag integer,
artery_cath_flag integer,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_oper_21_flags
(
encounter_id,
hospital_soid,
h45,
h46,
catheter_evidence,
pvc_flag,
picc_flag,
port_flag,
artery_cath_flag
)
SELECT
k.encounter_id,
k.hospital_soid,
MAX(
CASE 
WHEN h.workbook_row = 45 
THEN 1 
ELSE 0 
END) AS h45,
MAX(
CASE 
WHEN h.workbook_row = 46 
THEN 1 
ELSE 0 
END) AS h46,
MAX(
CASE 
WHEN h.workbook_row = 100 
THEN 1 
ELSE 0 
END) AS catheter_evidence,
MAX(
CASE 
WHEN h.workbook_row = 101 
THEN 1 
ELSE 0 
END) AS pvc_flag,
MAX(
CASE 
WHEN h.workbook_row = 102 
THEN 1 
ELSE 0 
END) AS picc_flag,
MAX(
CASE 
WHEN h.workbook_row = 103 
THEN 1 
ELSE 0 
END) AS port_flag,
MAX(
CASE 
WHEN h.workbook_row = 104 
THEN 1 
ELSE 0 
END) AS artery_cath_flag
FROM tmp.tmp_et_qctag_oper_main k
LEFT JOIN tmp.tmp_et_qctag_oper_20_hits h ON h.encounter_id = k.encounter_id 
AND h.hospital_soid = k.hospital_soid
GROUP BY k.encounter_id,
     k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_90_values;
CREATE TABLE tmp.tmp_et_qctag_oper_90_values
(
sys_soid character varying,
hosp_scope_soid character varying,
hospital_soid character varying(255),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying,
local_table_created_at character varying,
source_hospital_soid numeric(19,
    0),
encounter_id character varying,
encounter_type_code character varying,
encounter_type_no character varying(256),
encounter_type_name character varying(512),
person_id character varying,
department_id character varying,
department_no character varying(64),
department_name text,
hospital_area_id character varying(255),
hospital_area_no character varying,
et_oper_id text,
oper_flag character varying,
cvc_flag text,
cath_comp_flag text,
pvc_flag text,
picc_flag text,
port_flag text,
artery_cath_flag text
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_oper_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
hospital_area_id,
hospital_area_no,
et_oper_id,
oper_flag,
cvc_flag,
cath_comp_flag,
pvc_flag,
picc_flag,
port_flag,
artery_cath_flag
)
SELECT
CAST('WIN60' AS varchar) AS sys_soid,
CAST(org.id AS varchar) AS hosp_scope_soid,
CAST(hos.id AS varchar) AS hospital_soid,
CAST(0 AS smallint) AS is_del,
m.created_at AS created_at,
m.modified_at AS modified_at,
CAST('WIN60' AS varchar) AS sys_data_source,
CAST('0' AS varchar) AS is_sync,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_created_at,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_modified_at,
CAST(m.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS varchar) AS encounter_id,
CAST(m.encounter_type_code AS varchar) AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
CAST(m.person_id AS varchar) AS person_id,
CAST(m.enc_dept_id AS varchar) AS department_id,
m.enc_dept_no AS department_no,
LEFT(m.enc_dept_name,
    64) AS department_name,
CAST(hos.id AS varchar) AS hospital_area_id,
CAST(m.hospital_area_id AS varchar) AS hospital_area_no,
MD5('cvc-evidence|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar)) AS et_oper_id,
CAST('98175' AS varchar) AS oper_flag,
CASE 
WHEN f.h46 = 1 
THEN '98175' 
ELSE '98176' 
END AS cvc_flag,
CASE 
WHEN f.h45 = 1 
THEN '98175' 
ELSE '98176' 
END AS cath_comp_flag,
CASE 
WHEN f.pvc_flag = 1 
THEN '98175' 
WHEN f.catheter_evidence = 1 
THEN '98176' 
END AS pvc_flag,
CASE 
WHEN f.picc_flag = 1 
THEN '98175' 
WHEN f.catheter_evidence = 1 
THEN '98176' 
END AS picc_flag,
CASE 
WHEN f.port_flag = 1 
THEN '98175' 
WHEN f.catheter_evidence = 1 
THEN '98176' 
END AS port_flag,
CASE 
WHEN f.artery_cath_flag = 1 
THEN '98175' 
WHEN f.catheter_evidence = 1 
THEN '98176' 
END AS artery_cath_flag
FROM tmp.tmp_et_qctag_oper_21_flags f
JOIN tmp.tmp_et_qctag_oper_01_s3 m ON m.encounter_id = f.encounter_id 
AND m.hospital_soid = f.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
WHERE f.h46 = 1 
OR f.pvc_flag = 1 
OR f.picc_flag = 1 
OR f.port_flag = 1 
OR f.artery_cath_flag = 1
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_99_final;
CREATE TABLE tmp.tmp_et_qctag_oper_99_final
(
et_oper_id character varying(64) NOT NULL,
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
oper_flag character varying(8),
oper_at timestamp without time zone,
oper_type_no character varying(32),
oper_type_name character varying(64),
pvc_flag character varying(8),
cvc_flag character varying(8),
picc_flag character varying(8),
port_flag character varying(8),
artery_cath_flag character varying(8),
cath_comp_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (et_oper_id,
     sys_soid,
     hosp_scope_soid)
) DISTRIBUTED BY (et_oper_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_et_qctag_oper_99_final
(
et_oper_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
oper_flag,
oper_at,
oper_type_no,
oper_type_name,
pvc_flag,
cvc_flag,
picc_flag,
port_flag,
artery_cath_flag,
cath_comp_flag,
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
CAST(v.et_oper_id AS character varying(64)) AS et_oper_id,
CAST(v.encounter_id AS character varying(64)) AS encounter_id,
CAST(v.encounter_type_code AS character varying(64)) AS encounter_type_code,
CAST(v.encounter_type_no AS character varying(64)) AS encounter_type_no,
CAST(v.encounter_type_name AS character varying(128)) AS encounter_type_name,
CAST(v.person_id AS character varying(64)) AS person_id,
CAST(v.department_id AS character varying(64)) AS department_id,
CAST(v.department_no AS character varying(32)) AS department_no,
CAST(v.department_name AS character varying(64)) AS department_name,
CAST(v.oper_flag AS character varying(8)) AS oper_flag,
CAST(old.oper_at AS timestamp without time zone) AS oper_at,
CAST(old.oper_type_no AS character varying(32)) AS oper_type_no,
CAST(old.oper_type_name AS character varying(64)) AS oper_type_name,
CAST(v.pvc_flag AS character varying(8)) AS pvc_flag,
CAST(v.cvc_flag AS character varying(8)) AS cvc_flag,
CAST(v.picc_flag AS character varying(8)) AS picc_flag,
CAST(v.port_flag AS character varying(8)) AS port_flag,
CAST(v.artery_cath_flag AS character varying(8)) AS artery_cath_flag,
CAST(v.cath_comp_flag AS character varying(8)) AS cath_comp_flag,
CAST(old.current_status AS character varying(64)) AS current_status,
CAST(v.hospital_area_id AS character varying(64)) AS hospital_area_id,
CAST(v.hospital_area_no AS character varying(64)) AS hospital_area_no,
CAST(v.hosp_scope_soid AS character varying(64)) AS hosp_scope_soid,
CAST(v.hospital_soid AS character varying(64)) AS hospital_soid,
CAST(v.sys_soid AS character varying(64)) AS sys_soid,
CAST(v.is_del AS smallint) AS is_del,
CAST(v.created_at AS timestamp without time zone) AS created_at,
CAST(v.modified_at AS timestamp without time zone) AS modified_at,
CAST(v.sys_data_source AS character varying(32)) AS sys_data_source,
CAST(v.is_sync AS character varying(8)) AS is_sync,
CAST(
CASE 
WHEN old.et_oper_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at
FROM tmp.tmp_et_qctag_oper_90_values v
LEFT JOIN public.et_qctag_oper old ON old.et_oper_id = v.et_oper_id 
AND old.sys_soid = v.sys_soid 
AND old.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.et_qctag_oper t
USING tmp.tmp_et_qctag_oper_99_final f
WHERE t.et_oper_id = f.et_oper_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.et_qctag_oper
(
et_oper_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
oper_flag,
oper_at,
oper_type_no,
oper_type_name,
pvc_flag,
cvc_flag,
picc_flag,
port_flag,
artery_cath_flag,
cath_comp_flag,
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
f.et_oper_id,
     -- 急诊操作记录标识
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
f.department_id,
     -- 在科科室标识
f.department_no,
     -- 在科科室编码
f.department_name,
     -- 在科科室名称
f.oper_flag,
     -- 操作标志（每条=1）
f.oper_at,
     -- 操作时间
f.oper_type_no,
     -- 操作类型编码
f.oper_type_name,
     -- 操作类型名称
f.pvc_flag,
     -- 外周留置针置管标志
f.cvc_flag,
     -- 中心静脉置管标志
f.picc_flag,
     -- PICC置管标志
f.port_flag,
     -- 输液港置入标志
f.artery_cath_flag,
     -- 动脉置管标志
f.cath_comp_flag,
     -- 静脉置管并发症标志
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
FROM tmp.tmp_et_qctag_oper_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_99_final;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_90_values;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_21_flags;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_20_hits;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_01_s3;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_01_s2;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_01_s1;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_main;
```

## 子作业 4 (job516450051905021954 - ET_QCTAG_RESUS_60_re)

目标表：PUBLIC.ET_QCTAG_RESUS


```sql
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_main;
CREATE TABLE tmp.tmp_et_qctag_resus_main
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id_text character varying,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_main
(
encounter_id,
hospital_soid,
encounter_id_text
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
WHERE m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emergency_outcome s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set es ON es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
JOIN ods_win60.emg_emr_data_element s ON s.emg_emr_set_id = es.emg_emr_set_id 
AND s.hospital_soid = es.hospital_soid
WHERE (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.organization s ON s.org_id = m.enc_dept_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emergency_outcome eo ON eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid
JOIN ods_win60.organization s ON s.org_id = eo.current_area_id 
AND s.hospital_soid = eo.hospital_soid
WHERE (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR eo.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s1;
CREATE TABLE tmp.tmp_et_qctag_resus_01_s1
(
emergency_outcome_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
current_area_id numeric(19,
    0),
area_start_at timestamp without time zone,
area_end_at timestamp without time zone,
outcome_destn_code numeric(19,
    0),
outcome_condition_code numeric(19,
    0),
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_01_s1
(
emergency_outcome_id,
encounter_id,
hospital_soid,
person_id,
current_area_id,
area_start_at,
area_end_at,
outcome_destn_code,
outcome_condition_code,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emergency_outcome_id,
a.encounter_id,
a.hospital_soid,
a.person_id,
a.current_area_id,
a.area_start_at,
a.area_end_at,
a.outcome_destn_code,
a.outcome_condition_code,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_resus_main k
JOIN ods_win60.emergency_outcome a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s2;
CREATE TABLE tmp.tmp_et_qctag_resus_01_s2
(
emg_emr_data_element_id numeric(19,
    0),
emg_emr_set_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
data_element_plain_text text,
data_element_value_num numeric(19,
    2),
data_element_value_date timestamp without time zone,
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_01_s2
(
emg_emr_data_element_id,
emg_emr_set_id,
hospital_soid,
data_element_plain_text,
data_element_value_num,
data_element_value_date,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_data_element_id,
a.emg_emr_set_id,
a.hospital_soid,
a.data_element_plain_text,
a.data_element_value_num,
a.data_element_value_date,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_resus_main k
JOIN ods_win60.emg_emr_set es ON es.encounter_id = k.encounter_id 
AND es.hospital_soid = k.hospital_soid
JOIN ods_win60.emg_emr_data_element a ON a.emg_emr_set_id = es.emg_emr_set_id 
AND a.hospital_soid = es.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s3;
CREATE TABLE tmp.tmp_et_qctag_resus_01_s3
(
emg_emr_set_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
emr_created_at timestamp without time zone,
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_01_s3
(
emg_emr_set_id,
encounter_id,
hospital_soid,
emr_created_at,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_set_id,
a.encounter_id,
a.hospital_soid,
a.emr_created_at,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_resus_main k
JOIN ods_win60.emg_emr_set a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s4;
CREATE TABLE tmp.tmp_et_qctag_resus_01_s4
(
org_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
org_no character varying(64),
org_name character varying(512),
is_del numeric(6,
    0),
org_type_code numeric(19,
    0),
org_status numeric(19,
    0),
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_01_s4
(
org_id,
hospital_soid,
org_no,
org_name,
is_del,
org_type_code,
org_status,
lake_modified_at
)
SELECT DISTINCT
a.org_id,
a.hospital_soid,
a.org_no,
a.org_name,
a.is_del,
a.org_type_code,
a.org_status,
a.lake_modified_at
FROM tmp.tmp_et_qctag_resus_main k
JOIN ods_win60.organization a ON a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s5;
CREATE TABLE tmp.tmp_et_qctag_resus_01_s5
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
patient_name character varying(128),
first_visited_at timestamp without time zone,
first_finish_at timestamp without time zone,
last_finish_at timestamp without time zone,
enc_dept_id numeric(19,
    0),
enc_dept_no character varying(64),
enc_dept_name character varying(256),
first_visited_doctor_id numeric(19,
    0),
first_visited_doctor_no character varying(64),
first_visited_doctor_name character varying(128),
encounter_type_code numeric(19,
    0),
encounter_status numeric(19,
    0),
is_del numeric(6,
    0),
hospital_area_id numeric(19,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
encounter_id_text character varying
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_01_s5
(
encounter_id,
hospital_soid,
person_id,
patient_name,
first_visited_at,
first_finish_at,
last_finish_at,
enc_dept_id,
enc_dept_no,
enc_dept_name,
first_visited_doctor_id,
first_visited_doctor_no,
first_visited_doctor_name,
encounter_type_code,
encounter_status,
is_del,
hospital_area_id,
created_at,
modified_at,
lake_modified_at,
encounter_id_text
)
SELECT
a.encounter_id,
a.hospital_soid,
a.person_id,
a.patient_name,
a.first_visited_at,
a.first_finish_at,
a.last_finish_at,
a.enc_dept_id,
a.enc_dept_no,
a.enc_dept_name,
a.first_visited_doctor_id,
a.first_visited_doctor_no,
a.first_visited_doctor_name,
a.encounter_type_code,
a.encounter_status,
a.is_del,
a.hospital_area_id,
a.created_at,
a.modified_at,
a.lake_modified_at,
k.encounter_id_text
FROM tmp.tmp_et_qctag_resus_main k
JOIN ods_win60.outpatient_encounter a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_20_hits;
CREATE TABLE tmp.tmp_et_qctag_resus_20_hits
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
workbook_row integer NOT NULL,
PRIMARY KEY (encounter_id,
     hospital_soid,
     workbook_row)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_20_hits
(
encounter_id,
hospital_soid,
workbook_row
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     14 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(心肺复苏|CPR|胸外按压)'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(按压深度|按压频率|ETCO2|呼气末二氧化碳)'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     15 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(心肺复苏|CPR|胸外按压)'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     17 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院前.*心脏骤停'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(心肺复苏|CPR|胸外按压)'
)
AND NOT   EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(家属拒绝)'
)
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     18 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院前.*心脏骤停'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(心肺复苏|CPR|胸外按压)'
)
AND NOT   EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(家属拒绝)'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     20 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院内.*心脏骤停'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(心肺复苏|CPR|胸外按压)'
)
AND NOT   EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(家属拒绝)'
)
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     21 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院内.*心脏骤停'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(心肺复苏|CPR|胸外按压)'
)
AND NOT   EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(家属拒绝)'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     23 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '昏迷'
)
AND NOT   EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '体温'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     24 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '昏迷'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     26 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院前.*心脏骤停'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s1 eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid 
AND eo.is_del = 0
and (eo.OUTCOME_DESTN_CODE = '399660977' or eo.OUTCOME_CONDITION_CODE = '136571')
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     27 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院前.*心脏骤停'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     29 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院内.*心脏骤停'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s1 eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid 
AND eo.is_del = 0
and (eo.OUTCOME_DESTN_CODE = '399660977' or eo.OUTCOME_CONDITION_CODE = '136571')
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     30 AS workbook_row
FROM tmp.tmp_et_qctag_resus_01_s5 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_resus_01_s2 de
JOIN tmp.tmp_et_qctag_resus_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '院内.*心脏骤停'
)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_21_flags;
CREATE TABLE tmp.tmp_et_qctag_resus_21_flags
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
h14 integer,
h15 integer,
h17 integer,
h18 integer,
h20 integer,
h21 integer,
h23 integer,
h24 integer,
h26 integer,
h27 integer,
h29 integer,
h30 integer,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_21_flags
(
encounter_id,
hospital_soid,
h14,
h15,
h17,
h18,
h20,
h21,
h23,
h24,
h26,
h27,
h29,
h30
)
SELECT
k.encounter_id,
k.hospital_soid,
MAX(
CASE 
WHEN h.workbook_row = 14 
THEN 1 
ELSE 0 
END) AS h14,
MAX(
CASE 
WHEN h.workbook_row = 15 
THEN 1 
ELSE 0 
END) AS h15,
MAX(
CASE 
WHEN h.workbook_row = 17 
THEN 1 
ELSE 0 
END) AS h17,
MAX(
CASE 
WHEN h.workbook_row = 18 
THEN 1 
ELSE 0 
END) AS h18,
MAX(
CASE 
WHEN h.workbook_row = 20 
THEN 1 
ELSE 0 
END) AS h20,
MAX(
CASE 
WHEN h.workbook_row = 21 
THEN 1 
ELSE 0 
END) AS h21,
MAX(
CASE 
WHEN h.workbook_row = 23 
THEN 1 
ELSE 0 
END) AS h23,
MAX(
CASE 
WHEN h.workbook_row = 24 
THEN 1 
ELSE 0 
END) AS h24,
MAX(
CASE 
WHEN h.workbook_row = 26 
THEN 1 
ELSE 0 
END) AS h26,
MAX(
CASE 
WHEN h.workbook_row = 27 
THEN 1 
ELSE 0 
END) AS h27,
MAX(
CASE 
WHEN h.workbook_row = 29 
THEN 1 
ELSE 0 
END) AS h29,
MAX(
CASE 
WHEN h.workbook_row = 30 
THEN 1 
ELSE 0 
END) AS h30
FROM tmp.tmp_et_qctag_resus_main k
LEFT JOIN tmp.tmp_et_qctag_resus_20_hits h ON h.encounter_id = k.encounter_id 
AND h.hospital_soid = k.hospital_soid
GROUP BY k.encounter_id,
     k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_22_location;
CREATE TABLE tmp.tmp_et_qctag_resus_22_location
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
location_key character varying NOT NULL,
PRIMARY KEY (encounter_id,
     hospital_soid,
     location_key)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_22_location
(
encounter_id,
hospital_soid,
location_key
)
SELECT m.encounter_id,
    m.hospital_soid,
    CAST('pre' AS varchar) AS location_key
FROM tmp.tmp_et_qctag_resus_21_flags f
JOIN tmp.tmp_et_qctag_resus_01_s5 m ON m.encounter_id = f.encounter_id 
AND m.hospital_soid = f.hospital_soid
WHERE (EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '院前.*心脏骤停')) 
AND (f.h15=1 
OR f.h27=1 
OR f.h30=1 
OR EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
AND (de.data_element_value_num >= 20 
OR de.data_element_plain_text ~ '(20分钟以上|20min以上|≥20分钟)')) 
OR EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '昏迷'))
UNION
SELECT m.encounter_id,
    m.hospital_soid,
    CAST('in' AS varchar) AS location_key
FROM tmp.tmp_et_qctag_resus_21_flags f
JOIN tmp.tmp_et_qctag_resus_01_s5 m ON m.encounter_id = f.encounter_id 
AND m.hospital_soid = f.hospital_soid
WHERE (EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '院内.*心脏骤停')) 
AND (f.h15=1 
OR f.h27=1 
OR f.h30=1 
OR EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
AND (de.data_element_value_num >= 20 
OR de.data_element_plain_text ~ '(20分钟以上|20min以上|≥20分钟)')) 
OR EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '昏迷'))
UNION
SELECT m.encounter_id,
    m.hospital_soid,
    CAST('other' AS varchar) AS location_key
FROM tmp.tmp_et_qctag_resus_21_flags f
JOIN tmp.tmp_et_qctag_resus_01_s5 m ON m.encounter_id = f.encounter_id 
AND m.hospital_soid = f.hospital_soid
WHERE (NOT (EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '院前.*心脏骤停')) 
AND NOT (EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '院内.*心脏骤停'))) 
AND (f.h15=1 
OR f.h27=1 
OR f.h30=1 
OR EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
AND (de.data_element_value_num >= 20 
OR de.data_element_plain_text ~ '(20分钟以上|20min以上|≥20分钟)')) 
OR EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '昏迷'))
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_23_room;
CREATE TABLE tmp.tmp_et_qctag_resus_23_room
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
emergency_outcome_id numeric(19,
    0),
area_start_at timestamp without time zone,
area_end_at timestamp without time zone,
duration_min double precision
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_23_room
(
encounter_id,
hospital_soid,
emergency_outcome_id,
area_start_at,
area_end_at,
duration_min
)
SELECT
m.encounter_id,
m.hospital_soid,
outcome.emergency_outcome_id,
outcome.area_start_at,
outcome.area_end_at,
EXTRACT(EPOCH 
FROM (outcome.area_end_at-outcome.area_start_at))/60.0 AS duration_min
FROM tmp.tmp_et_qctag_resus_01_s1 outcome
INNER JOIN tmp.tmp_et_qctag_resus_01_s5 m
ON m.encounter_id = outcome.encounter_id
AND m.hospital_soid = outcome.hospital_soid
LEFT JOIN tmp.tmp_et_qctag_resus_01_s4 org
ON org.org_id = outcome.current_area_id
AND org.hospital_soid = outcome.hospital_soid
WHERE outcome.is_del = 0
AND m.is_del = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
    '152681',
    '152682',
    '399643192',
    '399661014')
AND org.org_name LIKE '%抢救%'
AND outcome.area_end_at >= outcome.area_start_at
AND NOT EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_resus_01_s1 eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid
AND eo.is_del = 0
AND (eo.OUTCOME_DESTN_CODE = '399660977' 
OR eo.OUTCOME_CONDITION_CODE = '136571')
)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_24_ecpr;
CREATE TABLE tmp.tmp_et_qctag_resus_24_ecpr
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
emg_emr_set_id numeric(19,
    0),
emg_emr_data_element_id numeric(19,
    0),
duration_min double precision
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_24_ecpr
(
encounter_id,
hospital_soid,
emg_emr_set_id,
emg_emr_data_element_id,
duration_min
)
SELECT
m.encounter_id,
m.hospital_soid,
es.emg_emr_set_id,
de.emg_emr_data_element_id,
EXTRACT(EPOCH 
FROM (de.data_element_value_date-m.first_visited_at))/60.0 AS duration_min
FROM tmp.tmp_et_qctag_resus_01_s5 m
INNER JOIN tmp.tmp_et_qctag_resus_01_s3 es
ON es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
INNER JOIN tmp.tmp_et_qctag_resus_01_s2 de
ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE de.is_del = 0
AND es.is_del = 0
AND de.data_element_plain_text ~ 'ECPR|体外膜肺氧合'
AND m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
    '152681',
    '152682',
    '399643192',
    '399661014')
AND de.data_element_value_date >= m.first_visited_at
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_89_records;
CREATE TABLE tmp.tmp_et_qctag_resus_89_records
(
sys_soid character varying(64),
hosp_scope_soid character varying(64),
hospital_soid character varying(64),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
source_hospital_soid numeric(19,
    0),
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
et_resus_id character varying(64),
cpr_flag character varying(8),
cpr_exec_flag character varying(8),
cpr_monitor_flag character varying(8),
ca_flag character varying(8),
prehosp_ca_flag character varying(8),
fam_non_cpr_flag character varying(8),
resus_succ_flag character varying(8),
resus_coma_flag character varying(8),
ttm_flag character varying(8),
survive_flag character varying(8),
ca_resus_succ_flag character varying(8),
resus_adm_at timestamp without time zone,
resus_leave_at timestamp without time zone,
survive_next_resus_flag varchar(8),
resus_stay_minutes numeric(9,
    2),
resus_adm_flag character varying(8),
resus_leave_flag character varying(8),
ecpr_flag character varying(8),
ecpr_dur_min numeric(9,
    2)
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_89_records
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
hospital_area_id,
hospital_area_no,
et_resus_id,
cpr_flag,
cpr_exec_flag,
cpr_monitor_flag,
ca_flag,
prehosp_ca_flag,
fam_non_cpr_flag,
resus_succ_flag,
resus_coma_flag,
ttm_flag,
survive_flag,
ca_resus_succ_flag,
resus_adm_at,
resus_leave_at,
survive_next_resus_flag,
resus_stay_minutes,
resus_adm_flag,
resus_leave_flag,
ecpr_flag,
ecpr_dur_min
)
SELECT
CAST(CAST('WIN60' AS varchar) AS character varying(64)) AS sys_soid,
CAST(CAST(org.id AS varchar) AS character varying(64)) AS hosp_scope_soid,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_soid,
CAST(CAST(0 AS smallint) AS smallint) AS is_del,
CAST(m.created_at AS timestamp without time zone) AS created_at,
CAST(m.modified_at AS timestamp without time zone) AS modified_at,
CAST(CAST('WIN60' AS varchar) AS character varying(32)) AS sys_data_source,
CAST(CAST('0' AS varchar) AS character varying(8)) AS is_sync,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_modified_at,
CAST(CAST(m.lake_modified_at AS varchar) AS character varying(64)) AS source_table_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS varchar) AS character varying(64)) AS local_table_created_at,
CAST(m.hospital_soid AS numeric(19,
    0)) AS source_hospital_soid,
CAST(CAST(m.encounter_id AS varchar) AS character varying(64)) AS encounter_id,
CAST(CAST(m.encounter_type_code AS varchar) AS character varying(64)) AS encounter_type_code,
CAST(enc_type_vs.value_no AS character varying(64)) AS encounter_type_no,
CAST(enc_type_vs.value_desc AS character varying(128)) AS encounter_type_name,
CAST(CAST(m.person_id AS varchar) AS character varying(64)) AS person_id,
CAST(CAST(m.enc_dept_id AS varchar) AS character varying(64)) AS department_id,
CAST(m.enc_dept_no AS character varying(32)) AS department_no,
CAST(LEFT(m.enc_dept_name,
    64) AS character varying(64)) AS department_name,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_area_id,
CAST(CAST(m.hospital_area_id AS varchar) AS character varying(64)) AS hospital_area_no,
CAST(MD5('resus-evidence|' || l.location_key || '|' || m.encounter_id::varchar || '|' || m.hospital_soid::varchar) AS character varying(64)) AS et_resus_id,
CAST(
CASE 
WHEN f.h15 = 1 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS cpr_flag,
CAST(
CASE 
WHEN f.h15 = 1 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS cpr_exec_flag,
CAST(
CASE 
WHEN f.h14 = 1 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS cpr_monitor_flag,
CAST(
CASE 
WHEN l.location_key IN ('pre',
    'in') 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS ca_flag,
CAST(
CASE 
WHEN l.location_key='pre' 
THEN '98175' 
WHEN l.location_key IN ('in',
    'other') 
THEN '98176' 
END AS character varying(8)) AS prehosp_ca_flag,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '(家属拒绝)') 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS fam_non_cpr_flag,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '(自主循环恢复|恢复自主循环|ROSC)'
AND (de.data_element_value_num >= 20 
OR de.data_element_plain_text ~ '(20分钟以上|20min以上|≥20分钟)')) 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS resus_succ_flag,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '昏迷') 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS resus_coma_flag,
CAST(
CASE 
WHEN EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_resus_01_s2 de 
JOIN tmp.tmp_et_qctag_resus_01_s3 es ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid 
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND es.is_del = 0 
AND de.is_del = 0 
AND de.data_element_plain_text ~ '(目标体温管理|体温控制|低温治疗)'
AND (de.data_element_value_num BETWEEN 32 
AND 36 
OR de.data_element_plain_text ~ '(32℃|36℃)')) 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS ttm_flag,
CAST(
CASE 
WHEN l.location_key IN ('pre',
    'in') 
AND NOT ((l.location_key='pre' 
AND f.h26=1) 
OR (l.location_key='in' 
AND f.h29=1)) 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS survive_flag,
CAST(
CASE 
WHEN (l.location_key='pre' 
AND f.h17=1) 
OR (l.location_key='in' 
AND f.h20=1) 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS ca_resus_succ_flag,
NULL::timestamp without time zone AS resus_adm_at,
NULL::timestamp without time zone AS resus_leave_at,
CAST(NULL AS varchar(8)) AS survive_next_resus_flag,
NULL::numeric(9,
    2) AS resus_stay_minutes,
CAST('98176' AS character varying(8)) AS resus_adm_flag,
CAST('98176' AS character varying(8)) AS resus_leave_flag,
CAST('98176' AS character varying(8)) AS ecpr_flag,
NULL::numeric(9,
    2) AS ecpr_dur_min
FROM tmp.tmp_et_qctag_resus_22_location l
JOIN tmp.tmp_et_qctag_resus_01_s5 m ON m.encounter_id = l.encounter_id 
AND m.hospital_soid = l.hospital_soid
JOIN tmp.tmp_et_qctag_resus_21_flags f ON f.encounter_id = m.encounter_id 
AND f.hospital_soid = m.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
WHERE 1=1
UNION ALL
SELECT
CAST(CAST('WIN60' AS varchar) AS character varying(64)) AS sys_soid,
CAST(CAST(org.id AS varchar) AS character varying(64)) AS hosp_scope_soid,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_soid,
CAST(CAST(0 AS smallint) AS smallint) AS is_del,
CAST(m.created_at AS timestamp without time zone) AS created_at,
CAST(m.modified_at AS timestamp without time zone) AS modified_at,
CAST(CAST('WIN60' AS varchar) AS character varying(32)) AS sys_data_source,
CAST(CAST('0' AS varchar) AS character varying(8)) AS is_sync,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_modified_at,
CAST(CAST(m.lake_modified_at AS varchar) AS character varying(64)) AS source_table_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS varchar) AS character varying(64)) AS local_table_created_at,
CAST(m.hospital_soid AS numeric(19,
    0)) AS source_hospital_soid,
CAST(CAST(m.encounter_id AS varchar) AS character varying(64)) AS encounter_id,
CAST(CAST(m.encounter_type_code AS varchar) AS character varying(64)) AS encounter_type_code,
CAST(enc_type_vs.value_no AS character varying(64)) AS encounter_type_no,
CAST(enc_type_vs.value_desc AS character varying(128)) AS encounter_type_name,
CAST(CAST(m.person_id AS varchar) AS character varying(64)) AS person_id,
CAST(CAST(m.enc_dept_id AS varchar) AS character varying(64)) AS department_id,
CAST(m.enc_dept_no AS character varying(32)) AS department_no,
CAST(LEFT(m.enc_dept_name,
    64) AS character varying(64)) AS department_name,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_area_id,
CAST(CAST(m.hospital_area_id AS varchar) AS character varying(64)) AS hospital_area_no,
CAST(MD5('resus-room|' || CAST(ev.emergency_outcome_id AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar)) AS character varying(64)) AS et_resus_id,
CAST('98176' AS character varying(8)) AS cpr_flag,
CAST('98176' AS character varying(8)) AS cpr_exec_flag,
CAST('98176' AS character varying(8)) AS cpr_monitor_flag,
CAST('98176' AS character varying(8)) AS ca_flag,
CAST('98176' AS character varying(8)) AS prehosp_ca_flag,
CAST('98176' AS character varying(8)) AS fam_non_cpr_flag,
CAST('98176' AS character varying(8)) AS resus_succ_flag,
CAST('98176' AS character varying(8)) AS resus_coma_flag,
CAST('98176' AS character varying(8)) AS ttm_flag,
CAST('98176' AS character varying(8)) AS survive_flag,
CAST('98176' AS character varying(8)) AS ca_resus_succ_flag,
CAST(ev.area_start_at AS timestamp without time zone) AS resus_adm_at,
CAST(ev.area_end_at AS timestamp without time zone) AS resus_leave_at,
CASE
WHEN EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_resus_01_s1 next_resus
JOIN tmp.tmp_et_qctag_resus_01_s4 dept
ON dept.org_id = next_resus.current_area_id 
AND dept.hospital_soid = next_resus.hospital_soid
WHERE next_resus.encounter_id = ev.encounter_id 
AND next_resus.hospital_soid = ev.hospital_soid
AND next_resus.is_del = 0 
AND dept.is_del = 0 
AND dept.org_name LIKE '%抢救%'
AND next_resus.emergency_outcome_id <> ev.emergency_outcome_id
AND next_resus.area_start_at >= ev.area_end_at
) 
THEN '98175'
END AS survive_next_resus_flag,
CAST(ev.duration_min AS numeric(9,
    2)) AS resus_stay_minutes,
CAST(CAST('98175' AS varchar) AS character varying(8)) AS resus_adm_flag,
CAST(CAST('98175' AS varchar) AS character varying(8)) AS resus_leave_flag,
CAST('98176' AS character varying(8)) AS ecpr_flag,
NULL::numeric(9,
    2) AS ecpr_dur_min
FROM tmp.tmp_et_qctag_resus_23_room ev
JOIN tmp.tmp_et_qctag_resus_01_s5 m ON m.encounter_id = ev.encounter_id 
AND m.hospital_soid = ev.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
WHERE 1=1
UNION ALL
SELECT
CAST(CAST('WIN60' AS varchar) AS character varying(64)) AS sys_soid,
CAST(CAST(org.id AS varchar) AS character varying(64)) AS hosp_scope_soid,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_soid,
CAST(CAST(0 AS smallint) AS smallint) AS is_del,
CAST(m.created_at AS timestamp without time zone) AS created_at,
CAST(m.modified_at AS timestamp without time zone) AS modified_at,
CAST(CAST('WIN60' AS varchar) AS character varying(32)) AS sys_data_source,
CAST(CAST('0' AS varchar) AS character varying(8)) AS is_sync,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_modified_at,
CAST(CAST(m.lake_modified_at AS varchar) AS character varying(64)) AS source_table_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS varchar) AS character varying(64)) AS local_table_created_at,
CAST(m.hospital_soid AS numeric(19,
    0)) AS source_hospital_soid,
CAST(CAST(m.encounter_id AS varchar) AS character varying(64)) AS encounter_id,
CAST(CAST(m.encounter_type_code AS varchar) AS character varying(64)) AS encounter_type_code,
CAST(enc_type_vs.value_no AS character varying(64)) AS encounter_type_no,
CAST(enc_type_vs.value_desc AS character varying(128)) AS encounter_type_name,
CAST(CAST(m.person_id AS varchar) AS character varying(64)) AS person_id,
CAST(CAST(m.enc_dept_id AS varchar) AS character varying(64)) AS department_id,
CAST(m.enc_dept_no AS character varying(32)) AS department_no,
CAST(LEFT(m.enc_dept_name,
    64) AS character varying(64)) AS department_name,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_area_id,
CAST(CAST(m.hospital_area_id AS varchar) AS character varying(64)) AS hospital_area_no,
CAST(MD5('ecpr-element|' || CAST(ev.emg_emr_data_element_id AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar)) AS character varying(64)) AS et_resus_id,
CAST('98176' AS character varying(8)) AS cpr_flag,
CAST('98176' AS character varying(8)) AS cpr_exec_flag,
CAST('98176' AS character varying(8)) AS cpr_monitor_flag,
CAST('98176' AS character varying(8)) AS ca_flag,
CAST('98176' AS character varying(8)) AS prehosp_ca_flag,
CAST('98176' AS character varying(8)) AS fam_non_cpr_flag,
CAST('98176' AS character varying(8)) AS resus_succ_flag,
CAST('98176' AS character varying(8)) AS resus_coma_flag,
CAST('98176' AS character varying(8)) AS ttm_flag,
CAST('98176' AS character varying(8)) AS survive_flag,
CAST('98176' AS character varying(8)) AS ca_resus_succ_flag,
NULL::timestamp without time zone AS resus_adm_at,
NULL::timestamp without time zone AS resus_leave_at,
CAST(NULL AS varchar(8)) AS survive_next_resus_flag,
NULL::numeric(9,
    2) AS resus_stay_minutes,
CAST('98176' AS character varying(8)) AS resus_adm_flag,
CAST('98176' AS character varying(8)) AS resus_leave_flag,
CAST(CAST('98175' AS varchar) AS character varying(8)) AS ecpr_flag,
CAST(ev.duration_min AS numeric(9,
    2)) AS ecpr_dur_min
FROM tmp.tmp_et_qctag_resus_24_ecpr ev
JOIN tmp.tmp_et_qctag_resus_01_s5 m ON m.encounter_id = ev.encounter_id 
AND m.hospital_soid = ev.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
WHERE 1=1
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_90_values;
CREATE TABLE tmp.tmp_et_qctag_resus_90_values
(
sys_soid character varying(64),
hosp_scope_soid character varying(64),
hospital_soid character varying(64),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
source_hospital_soid numeric(19,
    0),
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
et_resus_id character varying(64),
cpr_flag character varying(8),
cpr_exec_flag character varying(8),
cpr_monitor_flag character varying(8),
ca_flag character varying(8),
prehosp_ca_flag character varying(8),
fam_non_cpr_flag character varying(8),
resus_succ_flag character varying(8),
resus_coma_flag character varying(8),
ttm_flag character varying(8),
survive_flag character varying(8),
ca_resus_succ_flag character varying(8),
resus_adm_at timestamp without time zone,
resus_leave_at timestamp without time zone,
survive_next_resus_flag varchar(8),
resus_stay_minutes numeric(9,
    2),
resus_adm_flag character varying(8),
resus_leave_flag character varying(8),
ecpr_flag character varying(8),
ecpr_dur_min numeric(9,
    2)
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_resus_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
hospital_area_id,
hospital_area_no,
et_resus_id,
cpr_flag,
cpr_exec_flag,
cpr_monitor_flag,
ca_flag,
prehosp_ca_flag,
fam_non_cpr_flag,
resus_succ_flag,
resus_coma_flag,
ttm_flag,
survive_flag,
ca_resus_succ_flag,
resus_adm_at,
resus_leave_at,
survive_next_resus_flag,
resus_stay_minutes,
resus_adm_flag,
resus_leave_flag,
ecpr_flag,
ecpr_dur_min
)
SELECT
r.sys_soid AS sys_soid,
r.hosp_scope_soid AS hosp_scope_soid,
r.hospital_soid AS hospital_soid,
r.is_del AS is_del,
r.created_at AS created_at,
r.modified_at AS modified_at,
r.sys_data_source AS sys_data_source,
r.is_sync AS is_sync,
r.local_created_at AS local_created_at,
r.local_modified_at AS local_modified_at,
r.source_table_created_at AS source_table_created_at,
r.local_table_created_at AS local_table_created_at,
r.source_hospital_soid AS source_hospital_soid,
r.encounter_id AS encounter_id,
r.encounter_type_code AS encounter_type_code,
r.encounter_type_no AS encounter_type_no,
r.encounter_type_name AS encounter_type_name,
r.person_id AS person_id,
r.department_id AS department_id,
r.department_no AS department_no,
r.department_name AS department_name,
r.hospital_area_id AS hospital_area_id,
r.hospital_area_no AS hospital_area_no,
r.et_resus_id AS et_resus_id,
r.cpr_flag AS cpr_flag,
r.cpr_exec_flag AS cpr_exec_flag,
r.cpr_monitor_flag AS cpr_monitor_flag,
r.ca_flag AS ca_flag,
r.prehosp_ca_flag AS prehosp_ca_flag,
r.fam_non_cpr_flag AS fam_non_cpr_flag,
r.resus_succ_flag AS resus_succ_flag,
r.resus_coma_flag AS resus_coma_flag,
r.ttm_flag AS ttm_flag,
r.survive_flag AS survive_flag,
r.ca_resus_succ_flag AS ca_resus_succ_flag,
r.resus_adm_at AS resus_adm_at,
r.resus_leave_at AS resus_leave_at,
r.survive_next_resus_flag AS survive_next_resus_flag,
r.resus_stay_minutes AS resus_stay_minutes,
r.resus_adm_flag AS resus_adm_flag,
r.resus_leave_flag AS resus_leave_flag,
r.ecpr_flag AS ecpr_flag,
r.ecpr_dur_min AS ecpr_dur_min
FROM tmp.tmp_et_qctag_resus_89_records r
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_99_final;
CREATE TABLE tmp.tmp_et_qctag_resus_99_final
(
et_resus_id character varying(64) NOT NULL,
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
resus_adm_at timestamp without time zone,
resus_leave_at timestamp without time zone,
resus_stay_minutes numeric(9,
    2),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
cpr_flag character varying(8),
cpr_monitor_flag character varying(8),
ca_flag character varying(8),
prehosp_ca_flag character varying(8),
resus_succ_flag character varying(8),
resus_coma_flag character varying(8),
ttm_flag character varying(8),
survive_flag character varying(8),
ecpr_flag character varying(8),
ecpr_dur_min numeric(9,
    2),
resus_adm_flag character varying(8),
resus_leave_flag character varying(8),
cpr_exec_flag character varying(8),
ca_resus_succ_flag character varying(8),
survive_hour numeric(9,
    2),
survive_next_resus_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
ecpr_implement_at timestamp without time zone,
fam_non_cpr_flag character varying(8),
PRIMARY KEY (et_resus_id,
     sys_soid,
     hosp_scope_soid)
) DISTRIBUTED BY (et_resus_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_et_qctag_resus_99_final
(
et_resus_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
resus_adm_at,
resus_leave_at,
resus_stay_minutes,
department_id,
department_no,
department_name,
cpr_flag,
cpr_monitor_flag,
ca_flag,
prehosp_ca_flag,
resus_succ_flag,
resus_coma_flag,
ttm_flag,
survive_flag,
ecpr_flag,
ecpr_dur_min,
resus_adm_flag,
resus_leave_flag,
cpr_exec_flag,
ca_resus_succ_flag,
survive_hour,
survive_next_resus_flag,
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
local_table_created_at,
ecpr_implement_at,
fam_non_cpr_flag
)
SELECT
CAST(v.et_resus_id AS character varying(64)) AS et_resus_id,
CAST(v.encounter_id AS character varying(64)) AS encounter_id,
CAST(v.encounter_type_code AS character varying(64)) AS encounter_type_code,
CAST(v.encounter_type_no AS character varying(64)) AS encounter_type_no,
CAST(v.encounter_type_name AS character varying(128)) AS encounter_type_name,
CAST(v.person_id AS character varying(64)) AS person_id,
CAST(v.resus_adm_at AS timestamp without time zone) AS resus_adm_at,
CAST(v.resus_leave_at AS timestamp without time zone) AS resus_leave_at,
CAST(v.resus_stay_minutes AS numeric(9,
    2)) AS resus_stay_minutes,
CAST(v.department_id AS character varying(64)) AS department_id,
CAST(v.department_no AS character varying(32)) AS department_no,
CAST(v.department_name AS character varying(64)) AS department_name,
CAST(v.cpr_flag AS character varying(8)) AS cpr_flag,
CAST(v.cpr_monitor_flag AS character varying(8)) AS cpr_monitor_flag,
CAST(v.ca_flag AS character varying(8)) AS ca_flag,
CAST(v.prehosp_ca_flag AS character varying(8)) AS prehosp_ca_flag,
CAST(v.resus_succ_flag AS character varying(8)) AS resus_succ_flag,
CAST(v.resus_coma_flag AS character varying(8)) AS resus_coma_flag,
CAST(v.ttm_flag AS character varying(8)) AS ttm_flag,
CAST(v.survive_flag AS character varying(8)) AS survive_flag,
CAST(v.ecpr_flag AS character varying(8)) AS ecpr_flag,
CAST(v.ecpr_dur_min AS numeric(9,
    2)) AS ecpr_dur_min,
CAST(v.resus_adm_flag AS character varying(8)) AS resus_adm_flag,
CAST(v.resus_leave_flag AS character varying(8)) AS resus_leave_flag,
CAST(v.cpr_exec_flag AS character varying(8)) AS cpr_exec_flag,
CAST(v.ca_resus_succ_flag AS character varying(8)) AS ca_resus_succ_flag,
CAST(old.survive_hour AS numeric(9,
    2)) AS survive_hour,
CAST(v.survive_next_resus_flag AS character varying(8)) AS survive_next_resus_flag,
CAST(old.current_status AS character varying(64)) AS current_status,
CAST(v.hospital_area_id AS character varying(64)) AS hospital_area_id,
CAST(v.hospital_area_no AS character varying(64)) AS hospital_area_no,
CAST(v.hosp_scope_soid AS character varying(64)) AS hosp_scope_soid,
CAST(v.hospital_soid AS character varying(64)) AS hospital_soid,
CAST(v.sys_soid AS character varying(64)) AS sys_soid,
CAST(v.is_del AS smallint) AS is_del,
CAST(v.created_at AS timestamp without time zone) AS created_at,
CAST(v.modified_at AS timestamp without time zone) AS modified_at,
CAST(v.sys_data_source AS character varying(32)) AS sys_data_source,
CAST(v.is_sync AS character varying(8)) AS is_sync,
CAST(
CASE 
WHEN old.et_resus_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at,
CAST(old.ecpr_implement_at AS timestamp without time zone) AS ecpr_implement_at,
CAST(v.fam_non_cpr_flag AS character varying(8)) AS fam_non_cpr_flag
FROM tmp.tmp_et_qctag_resus_90_values v
LEFT JOIN public.et_qctag_resus old ON old.et_resus_id = v.et_resus_id 
AND old.sys_soid = v.sys_soid 
AND old.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.et_qctag_resus t
USING tmp.tmp_et_qctag_resus_99_final f
WHERE t.et_resus_id = f.et_resus_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.et_qctag_resus
(
et_resus_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
resus_adm_at,
resus_leave_at,
resus_stay_minutes,
department_id,
department_no,
department_name,
cpr_flag,
cpr_monitor_flag,
ca_flag,
prehosp_ca_flag,
resus_succ_flag,
resus_coma_flag,
ttm_flag,
survive_flag,
ecpr_flag,
ecpr_dur_min,
resus_adm_flag,
resus_leave_flag,
cpr_exec_flag,
ca_resus_succ_flag,
survive_hour,
survive_next_resus_flag,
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
local_table_created_at,
ecpr_implement_at,
fam_non_cpr_flag
)
SELECT
f.et_resus_id,
     -- 急诊抢救记录标识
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
f.resus_adm_at,
     -- 入抢救室时间
f.resus_leave_at,
     -- 离抢救室时间
f.resus_stay_minutes,
     -- 抢救室滞留时长(分钟)
f.department_id,
     -- 在科科室标识
f.department_no,
     -- 在科科室编码
f.department_name,
     -- 在科科室名称
f.cpr_flag,
     -- 心肺复苏标志
f.cpr_monitor_flag,
     -- CPR质量监测标志
f.ca_flag,
     -- 心脏骤停标志
f.prehosp_ca_flag,
     -- 院前心脏骤停标志
f.resus_succ_flag,
     -- 复苏成功标志
f.resus_coma_flag,
     -- 复苏后昏迷标志
f.ttm_flag,
     -- 目标体温管理标志
f.survive_flag,
     -- 出院存活标志
f.ecpr_flag,
     -- ECPR实施标志
f.ecpr_dur_min,
     -- ECPR实施时长(分钟)
f.resus_adm_flag,
     -- 抢救室收治标志
f.resus_leave_flag,
     -- 离抢救室标志
f.cpr_exec_flag,
     -- 实施CPR标志
f.ca_resus_succ_flag,
     -- 心脏骤停复苏成功标志
f.survive_hour,
     -- 抢救后存活小时数
f.survive_next_resus_flag,
     -- 存活至下一次抢救标识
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
f.local_table_created_at,
     -- local_table_created_at
f.ecpr_implement_at,
     -- ECPR实施时间（上机转机）
f.fam_non_cpr_flag -- 家属拒绝心肺复苏标志
FROM tmp.tmp_et_qctag_resus_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_99_final;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_90_values;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_89_records;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_24_ecpr;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_23_room;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_22_location;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_21_flags;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_20_hits;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s5;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s4;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s3;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s2;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_s1;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_main;
```

## 子作业 5 (job516450094854694915 - ET_QCTAG_SEPSIS_60_re)

目标表：PUBLIC.ET_QCTAG_SEPSIS


```sql
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_main;
CREATE TABLE tmp.tmp_et_qctag_sepsis_main
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id_text character varying,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_main
(
encounter_id,
hospital_soid,
encounter_id_text
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
WHERE m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emergency_outcome s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set es ON es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
JOIN ods_win60.emg_emr_data_element s ON s.emg_emr_set_id = es.emg_emr_set_id 
AND s.hospital_soid = es.hospital_soid
WHERE (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.diagnosis_encounter dx ON dx.encounter_id = m.encounter_id 
AND dx.hospital_soid = m.hospital_soid
JOIN ods_win60.diagnosis_principal s
ON s.diagnosis_encounter_id = dx.diagnosis_encounter_id 
AND s.hospital_soid = dx.hospital_soid
WHERE (dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR s.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.organization s ON s.org_id = m.enc_dept_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emergency_outcome eo ON eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid
JOIN ods_win60.organization s ON s.org_id = eo.current_area_id 
AND s.hospital_soid = eo.hospital_soid
WHERE (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR eo.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s1;
CREATE TABLE tmp.tmp_et_qctag_sepsis_01_s1
(
emergency_outcome_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
current_area_id numeric(19,
    0),
area_start_at timestamp without time zone,
area_end_at timestamp without time zone,
outcome_destn_code numeric(19,
    0),
outcome_condition_code numeric(19,
    0),
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_01_s1
(
emergency_outcome_id,
encounter_id,
hospital_soid,
person_id,
current_area_id,
area_start_at,
area_end_at,
outcome_destn_code,
outcome_condition_code,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emergency_outcome_id,
a.encounter_id,
a.hospital_soid,
a.person_id,
a.current_area_id,
a.area_start_at,
a.area_end_at,
a.outcome_destn_code,
a.outcome_condition_code,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_sepsis_main k
JOIN ods_win60.emergency_outcome a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s2;
CREATE TABLE tmp.tmp_et_qctag_sepsis_01_s2
(
emg_emr_data_element_id numeric(19,
    0),
emg_emr_set_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
data_element_plain_text text,
data_element_value_num numeric(19,
    2),
data_element_value_date timestamp without time zone,
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_01_s2
(
emg_emr_data_element_id,
emg_emr_set_id,
hospital_soid,
data_element_plain_text,
data_element_value_num,
data_element_value_date,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_data_element_id,
a.emg_emr_set_id,
a.hospital_soid,
a.data_element_plain_text,
a.data_element_value_num,
a.data_element_value_date,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_sepsis_main k
JOIN ods_win60.emg_emr_set es ON es.encounter_id = k.encounter_id 
AND es.hospital_soid = k.hospital_soid
JOIN ods_win60.emg_emr_data_element a ON a.emg_emr_set_id = es.emg_emr_set_id 
AND a.hospital_soid = es.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s3;
CREATE TABLE tmp.tmp_et_qctag_sepsis_01_s3
(
emg_emr_set_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
emr_created_at timestamp without time zone,
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_01_s3
(
emg_emr_set_id,
encounter_id,
hospital_soid,
emr_created_at,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_set_id,
a.encounter_id,
a.hospital_soid,
a.emr_created_at,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_sepsis_main k
JOIN ods_win60.emg_emr_set a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s4;
CREATE TABLE tmp.tmp_et_qctag_sepsis_01_s4
(
patient_encounter_diagnosis_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
diagnosis_no character varying(512),
diagnosis_desc character varying(2048),
diagnosis_date timestamp without time zone,
diagnosis_pri_sec_code numeric(19,
    0),
is_del numeric(6,
    0),
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_01_s4
(
patient_encounter_diagnosis_id,
encounter_id,
hospital_soid,
diagnosis_no,
diagnosis_desc,
diagnosis_date,
diagnosis_pri_sec_code,
is_del,
lake_modified_at
)
SELECT
a.diagnosis_principal_id,
dx.encounter_id,
dx.hospital_soid,
a.diagnosis_no,
a.diagnosis_desc,
a.diagnosis_date,
a.diagnosis_pri_sec_code,
a.is_del,
a.lake_modified_at
FROM tmp.tmp_et_qctag_sepsis_main k
JOIN ods_win60.diagnosis_encounter dx ON dx.encounter_id = k.encounter_id 
AND dx.hospital_soid = k.hospital_soid
JOIN ods_win60.diagnosis_principal a
ON a.diagnosis_encounter_id = dx.diagnosis_encounter_id 
AND a.hospital_soid = dx.hospital_soid
WHERE dx.is_del = 0 
AND a.is_del = 0
AND COALESCE(dx.lake_del_flag,
     0) = 0 
AND COALESCE(a.lake_del_flag,
     0) = 0
AND a.diagnosis_pri_sec_code = 432176
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s5;
CREATE TABLE tmp.tmp_et_qctag_sepsis_01_s5
(
org_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
org_no character varying(64),
org_name character varying(512),
is_del numeric(6,
    0),
org_type_code numeric(19,
    0),
org_status numeric(19,
    0),
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_01_s5
(
org_id,
hospital_soid,
org_no,
org_name,
is_del,
org_type_code,
org_status,
lake_modified_at
)
SELECT DISTINCT
a.org_id,
a.hospital_soid,
a.org_no,
a.org_name,
a.is_del,
a.org_type_code,
a.org_status,
a.lake_modified_at
FROM tmp.tmp_et_qctag_sepsis_main k
JOIN ods_win60.organization a ON a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s6;
CREATE TABLE tmp.tmp_et_qctag_sepsis_01_s6
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
patient_name character varying(128),
first_visited_at timestamp without time zone,
first_finish_at timestamp without time zone,
last_finish_at timestamp without time zone,
enc_dept_id numeric(19,
    0),
enc_dept_no character varying(64),
enc_dept_name character varying(256),
first_visited_doctor_id numeric(19,
    0),
first_visited_doctor_no character varying(64),
first_visited_doctor_name character varying(128),
encounter_type_code numeric(19,
    0),
encounter_status numeric(19,
    0),
is_del numeric(6,
    0),
hospital_area_id numeric(19,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
encounter_id_text character varying
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_01_s6
(
encounter_id,
hospital_soid,
person_id,
patient_name,
first_visited_at,
first_finish_at,
last_finish_at,
enc_dept_id,
enc_dept_no,
enc_dept_name,
first_visited_doctor_id,
first_visited_doctor_no,
first_visited_doctor_name,
encounter_type_code,
encounter_status,
is_del,
hospital_area_id,
created_at,
modified_at,
lake_modified_at,
encounter_id_text
)
SELECT
a.encounter_id,
a.hospital_soid,
a.person_id,
a.patient_name,
a.first_visited_at,
a.first_finish_at,
a.last_finish_at,
a.enc_dept_id,
a.enc_dept_no,
a.enc_dept_name,
a.first_visited_doctor_id,
a.first_visited_doctor_no,
a.first_visited_doctor_name,
a.encounter_type_code,
a.encounter_status,
a.is_del,
a.hospital_area_id,
a.created_at,
a.modified_at,
a.lake_modified_at,
k.encounter_id_text
FROM tmp.tmp_et_qctag_sepsis_main k
JOIN ods_win60.outpatient_encounter a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_20_hits;
CREATE TABLE tmp.tmp_et_qctag_sepsis_20_hits
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
workbook_row integer NOT NULL,
PRIMARY KEY (encounter_id,
     hospital_soid,
     workbook_row)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_20_hits
(
encounter_id,
hospital_soid,
workbook_row
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     32 AS workbook_row
FROM tmp.tmp_et_qctag_sepsis_01_s6 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT 1
FROM tmp.tmp_et_qctag_sepsis_01_s4 zyzd
WHERE zyzd.encounter_id = m.encounter_id 
AND zyzd.hospital_soid = m.hospital_soid
AND zyzd.is_del = 0
AND (zyzd.diagnosis_no LIKE 'R57.2%' 
OR zyzd.diagnosis_desc ~ '脓毒性休克|感染性休克')
)
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_sepsis_01_s2 de
JOIN tmp.tmp_et_qctag_sepsis_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '抗菌药物'
and de.data_element_value_date >= m.first_visited_at
and de.data_element_value_date <= m.first_visited_at + INTERVAL '60 minutes'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     33 AS workbook_row
FROM tmp.tmp_et_qctag_sepsis_01_s6 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT 1
FROM tmp.tmp_et_qctag_sepsis_01_s4 zyzd
WHERE zyzd.encounter_id = m.encounter_id 
AND zyzd.hospital_soid = m.hospital_soid
AND zyzd.is_del = 0
AND (zyzd.diagnosis_no LIKE 'R57.2%' 
OR zyzd.diagnosis_desc ~ '脓毒性休克|感染性休克')
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     35 AS workbook_row
FROM tmp.tmp_et_qctag_sepsis_01_s6 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_sepsis_01_s6 oe
JOIN tmp.tmp_et_qctag_sepsis_01_s5 o  ON oe.enc_dept_id = o.org_id 
AND oe.hospital_soid = o.hospital_soid
WHERE oe.encounter_id = m.encounter_id 
AND oe.hospital_soid = m.hospital_soid
and o.org_name ~ 'EICU' and o.is_del = 0 and o.org_status = 98360
)
AND EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_sepsis_01_s4 zyzd
WHERE zyzd.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND zyzd.hospital_soid = m.hospital_soid
AND zyzd.IS_DEL = 0
AND (zyzd.DIAGNOSIS_NO LIKE 'R57.2%' 
OR zyzd.DIAGNOSIS_DESC ~ '脓毒性休克|感染性休克')
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_sepsis_01_s1 eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid 
AND eo.is_del = 0
and (eo.OUTCOME_DESTN_CODE = '399660977' or eo.OUTCOME_CONDITION_CODE = '136571')
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     36 AS workbook_row
FROM tmp.tmp_et_qctag_sepsis_01_s6 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND    EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_sepsis_01_s6 oe
JOIN tmp.tmp_et_qctag_sepsis_01_s5 o  ON oe.enc_dept_id = o.org_id 
AND oe.hospital_soid = o.hospital_soid
WHERE oe.encounter_id = m.encounter_id 
AND oe.hospital_soid = m.hospital_soid
and o.org_name ~ 'EICU' and o.is_del = 0 and o.org_status = 98360
)
AND EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_sepsis_01_s4 zyzd
WHERE zyzd.ENCOUNTER_ID = m.ENCOUNTER_ID 
AND zyzd.hospital_soid = m.hospital_soid
AND zyzd.IS_DEL = 0
AND (zyzd.DIAGNOSIS_NO LIKE 'R57.2%' 
OR zyzd.DIAGNOSIS_DESC ~ '脓毒性休克|感染性休克')
)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_21_flags;
CREATE TABLE tmp.tmp_et_qctag_sepsis_21_flags
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
h32 integer,
h33 integer,
h35 integer,
h36 integer,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_21_flags
(
encounter_id,
hospital_soid,
h32,
h33,
h35,
h36
)
SELECT
k.encounter_id,
k.hospital_soid,
MAX(
CASE 
WHEN h.workbook_row = 32 
THEN 1 
ELSE 0 
END) AS h32,
MAX(
CASE 
WHEN h.workbook_row = 33 
THEN 1 
ELSE 0 
END) AS h33,
MAX(
CASE 
WHEN h.workbook_row = 35 
THEN 1 
ELSE 0 
END) AS h35,
MAX(
CASE 
WHEN h.workbook_row = 36 
THEN 1 
ELSE 0 
END) AS h36
FROM tmp.tmp_et_qctag_sepsis_main k
LEFT JOIN tmp.tmp_et_qctag_sepsis_20_hits h ON h.encounter_id = k.encounter_id 
AND h.hospital_soid = k.hospital_soid
GROUP BY k.encounter_id,
     k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_90_values;
CREATE TABLE tmp.tmp_et_qctag_sepsis_90_values
(
sys_soid character varying,
hosp_scope_soid character varying,
hospital_soid character varying(255),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying,
local_table_created_at character varying,
source_hospital_soid numeric(19,
    0),
encounter_id character varying,
encounter_type_code character varying,
encounter_type_no character varying(256),
encounter_type_name character varying(512),
person_id character varying,
department_id character varying,
department_no character varying(64),
department_name text,
hospital_area_id character varying(255),
hospital_area_no character varying,
et_sepsis_id text,
sepsis_flag text,
antibiotic_used_flag text,
antibiotic_1h_flag text,
eicu_adm_flag text,
death_flag text
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
hospital_area_id,
hospital_area_no,
et_sepsis_id,
sepsis_flag,
antibiotic_used_flag,
antibiotic_1h_flag,
eicu_adm_flag,
death_flag
)
SELECT
CAST('WIN60' AS varchar) AS sys_soid,
CAST(org.id AS varchar) AS hosp_scope_soid,
CAST(hos.id AS varchar) AS hospital_soid,
CAST(0 AS smallint) AS is_del,
m.created_at AS created_at,
m.modified_at AS modified_at,
CAST('WIN60' AS varchar) AS sys_data_source,
CAST('0' AS varchar) AS is_sync,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_created_at,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_modified_at,
CAST(m.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS varchar) AS encounter_id,
CAST(m.encounter_type_code AS varchar) AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
CAST(m.person_id AS varchar) AS person_id,
CAST(m.enc_dept_id AS varchar) AS department_id,
m.enc_dept_no AS department_no,
LEFT(m.enc_dept_name,
    64) AS department_name,
CAST(hos.id AS varchar) AS hospital_area_id,
CAST(m.hospital_area_id AS varchar) AS hospital_area_no,
MD5('sepsis|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar)) AS et_sepsis_id,
CASE 
WHEN f.h33 = 1 
THEN '98175' 
ELSE '98176' 
END AS sepsis_flag,
CASE 
WHEN EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_sepsis_01_s2 de
JOIN tmp.tmp_et_qctag_sepsis_01_s3 es
ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
AND de.is_del = 0 
AND es.is_del = 0
AND de.data_element_plain_text ~ '抗菌药物'
AND de.data_element_value_date >= m.first_visited_at
) 
THEN '98175' 
ELSE '98176' 
END AS antibiotic_used_flag,
CASE 
WHEN f.h32 = 1 
THEN '98175' 
ELSE '98176' 
END AS antibiotic_1h_flag,
CASE 
WHEN f.h36 = 1 
THEN '98175' 
ELSE '98176' 
END AS eicu_adm_flag,
CASE 
WHEN f.h35 = 1 
THEN '98175' 
ELSE '98176' 
END AS death_flag
FROM tmp.tmp_et_qctag_sepsis_21_flags f
JOIN tmp.tmp_et_qctag_sepsis_01_s6 m ON m.encounter_id = f.encounter_id 
AND m.hospital_soid = f.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
WHERE f.h33 = 1 
OR f.h36 = 1
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_99_final;
CREATE TABLE tmp.tmp_et_qctag_sepsis_99_final
(
et_sepsis_id character varying(64) NOT NULL,
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
sepsis_flag character varying(8),
sepsis_diag_no character varying(64),
sepsis_diag_name character varying(128),
sepsis_diag_at timestamp without time zone,
antibiotic_used_flag character varying(8),
antibiotic_at timestamp without time zone,
antibiotic_1h_flag character varying(8),
eicu_adm_flag character varying(8),
eicu_adm_at timestamp without time zone,
death_flag character varying(8),
death_at timestamp without time zone,
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (et_sepsis_id,
     sys_soid,
     hosp_scope_soid)
) DISTRIBUTED BY (et_sepsis_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_et_qctag_sepsis_99_final
(
et_sepsis_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
sepsis_flag,
sepsis_diag_no,
sepsis_diag_name,
sepsis_diag_at,
antibiotic_used_flag,
antibiotic_at,
antibiotic_1h_flag,
eicu_adm_flag,
eicu_adm_at,
death_flag,
death_at,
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
CAST(v.et_sepsis_id AS character varying(64)) AS et_sepsis_id,
CAST(v.encounter_id AS character varying(64)) AS encounter_id,
CAST(v.encounter_type_code AS character varying(64)) AS encounter_type_code,
CAST(v.encounter_type_no AS character varying(64)) AS encounter_type_no,
CAST(v.encounter_type_name AS character varying(128)) AS encounter_type_name,
CAST(v.person_id AS character varying(64)) AS person_id,
CAST(v.department_id AS character varying(64)) AS department_id,
CAST(v.department_no AS character varying(32)) AS department_no,
CAST(v.department_name AS character varying(64)) AS department_name,
CAST(v.sepsis_flag AS character varying(8)) AS sepsis_flag,
CAST(old.sepsis_diag_no AS character varying(64)) AS sepsis_diag_no,
CAST(old.sepsis_diag_name AS character varying(128)) AS sepsis_diag_name,
CAST(old.sepsis_diag_at AS timestamp without time zone) AS sepsis_diag_at,
CAST(v.antibiotic_used_flag AS character varying(8)) AS antibiotic_used_flag,
CAST(old.antibiotic_at AS timestamp without time zone) AS antibiotic_at,
CAST(v.antibiotic_1h_flag AS character varying(8)) AS antibiotic_1h_flag,
CAST(v.eicu_adm_flag AS character varying(8)) AS eicu_adm_flag,
CAST(old.eicu_adm_at AS timestamp without time zone) AS eicu_adm_at,
CAST(v.death_flag AS character varying(8)) AS death_flag,
CAST(old.death_at AS timestamp without time zone) AS death_at,
CAST(old.current_status AS character varying(64)) AS current_status,
CAST(v.hospital_area_id AS character varying(64)) AS hospital_area_id,
CAST(v.hospital_area_no AS character varying(64)) AS hospital_area_no,
CAST(v.hosp_scope_soid AS character varying(64)) AS hosp_scope_soid,
CAST(v.hospital_soid AS character varying(64)) AS hospital_soid,
CAST(v.sys_soid AS character varying(64)) AS sys_soid,
CAST(v.is_del AS smallint) AS is_del,
CAST(v.created_at AS timestamp without time zone) AS created_at,
CAST(v.modified_at AS timestamp without time zone) AS modified_at,
CAST(v.sys_data_source AS character varying(32)) AS sys_data_source,
CAST(v.is_sync AS character varying(8)) AS is_sync,
CAST(
CASE 
WHEN old.et_sepsis_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at
FROM tmp.tmp_et_qctag_sepsis_90_values v
LEFT JOIN public.et_qctag_sepsis old ON old.et_sepsis_id = v.et_sepsis_id 
AND old.sys_soid = v.sys_soid 
AND old.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.et_qctag_sepsis t
USING tmp.tmp_et_qctag_sepsis_99_final f
WHERE t.et_sepsis_id = f.et_sepsis_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.et_qctag_sepsis
(
et_sepsis_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
sepsis_flag,
sepsis_diag_no,
sepsis_diag_name,
sepsis_diag_at,
antibiotic_used_flag,
antibiotic_at,
antibiotic_1h_flag,
eicu_adm_flag,
eicu_adm_at,
death_flag,
death_at,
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
f.et_sepsis_id,
     -- 急诊脓毒性休克记录标识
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
f.department_id,
     -- 在科科室标识
f.department_no,
     -- 在科科室编码
f.department_name,
     -- 在科科室名称
f.sepsis_flag,
     -- 脓毒性休克病例标志（每条=1）
f.sepsis_diag_no,
     -- 脓毒性休克诊断编码
f.sepsis_diag_name,
     -- 脓毒性休克诊断编码
f.sepsis_diag_at,
     -- 脓毒性休克诊断时间
f.antibiotic_used_flag,
     -- 使用抗菌药物标志
f.antibiotic_at,
     -- 抗菌药物使用时间
f.antibiotic_1h_flag,
     -- 1h内抗菌药物使用标志
f.eicu_adm_flag,
     -- EICU收治标志
f.eicu_adm_at,
     -- EICU入科时间
f.death_flag,
     -- 死亡标志
f.death_at,
     -- 死亡时间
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
FROM tmp.tmp_et_qctag_sepsis_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_99_final;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_90_values;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_21_flags;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_20_hits;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s6;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s5;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s4;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s3;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s2;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_01_s1;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_sepsis_main;
```

## 子作业 6 (job516450066937407491 - ET_QCTAG_TRAUMA_60_re)

目标表：PUBLIC.ET_QCTAG_TRAUMA


```sql
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_00_visit_key;
CREATE TABLE tmp.tmp_et_qctag_trauma_00_visit_key
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id_text character varying,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_00_visit_key
(
encounter_id,
hospital_soid,
encounter_id_text
)
SELECT m.encounter_id,
    m.hospital_soid,
    CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_main;
CREATE TABLE tmp.tmp_et_qctag_trauma_main
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id_text character varying,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_main
(
encounter_id,
hospital_soid,
encounter_id_text
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
WHERE m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emergency_outcome s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set es ON es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
JOIN ods_win60.emg_emr_data_element s ON s.emg_emr_set_id = es.emg_emr_set_id 
AND s.hospital_soid = es.hospital_soid
WHERE (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emg_emr_set s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN tmp.tmp_et_qctag_trauma_00_visit_key mk ON mk.encounter_id = m.encounter_id 
AND mk.hospital_soid = m.hospital_soid
JOIN ods_wn_sm.th_busi_operation_info s ON s.inhospitalno = mk.encounter_id_text
JOIN public.basedata_organization src_hos ON CAST(mk.hospital_soid AS varchar) = src_hos.code 
AND src_hos.is_del = '0' 
AND s.hospitalname IN (src_hos.name,
     src_hos.short_name)
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s1;
CREATE TABLE tmp.tmp_et_qctag_trauma_01_s1
(
emergency_outcome_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
current_area_id numeric(19,
    0),
area_start_at timestamp without time zone,
area_end_at timestamp without time zone,
outcome_destn_code numeric(19,
    0),
outcome_condition_code numeric(19,
    0),
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_01_s1
(
emergency_outcome_id,
encounter_id,
hospital_soid,
person_id,
current_area_id,
area_start_at,
area_end_at,
outcome_destn_code,
outcome_condition_code,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emergency_outcome_id,
a.encounter_id,
a.hospital_soid,
a.person_id,
a.current_area_id,
a.area_start_at,
a.area_end_at,
a.outcome_destn_code,
a.outcome_condition_code,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_trauma_main k
JOIN ods_win60.emergency_outcome a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s2;
CREATE TABLE tmp.tmp_et_qctag_trauma_01_s2
(
emg_emr_data_element_id numeric(19,
    0),
emg_emr_set_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
data_element_plain_text text,
data_element_value_num numeric(19,
    2),
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_01_s2
(
emg_emr_data_element_id,
emg_emr_set_id,
hospital_soid,
data_element_plain_text,
data_element_value_num,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_data_element_id,
a.emg_emr_set_id,
a.hospital_soid,
a.data_element_plain_text,
a.data_element_value_num,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_trauma_main k
JOIN ods_win60.emg_emr_set es ON es.encounter_id = k.encounter_id 
AND es.hospital_soid = k.hospital_soid
JOIN ods_win60.emg_emr_data_element a ON a.emg_emr_set_id = es.emg_emr_set_id 
AND a.hospital_soid = es.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s3;
CREATE TABLE tmp.tmp_et_qctag_trauma_01_s3
(
emg_emr_set_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
emr_created_at timestamp without time zone,
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_01_s3
(
emg_emr_set_id,
encounter_id,
hospital_soid,
emr_created_at,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.emg_emr_set_id,
a.encounter_id,
a.hospital_soid,
a.emr_created_at,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_trauma_main k
JOIN ods_win60.emg_emr_set a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s4;
CREATE TABLE tmp.tmp_et_qctag_trauma_01_s4
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
patient_name character varying(128),
first_visited_at timestamp without time zone,
first_finish_at timestamp without time zone,
last_finish_at timestamp without time zone,
enc_dept_id numeric(19,
    0),
enc_dept_no character varying(64),
enc_dept_name character varying(256),
first_visited_doctor_id numeric(19,
    0),
first_visited_doctor_no character varying(64),
first_visited_doctor_name character varying(128),
encounter_type_code numeric(19,
    0),
encounter_status numeric(19,
    0),
is_del numeric(6,
    0),
hospital_area_id numeric(19,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
encounter_id_text character varying
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_01_s4
(
encounter_id,
hospital_soid,
person_id,
patient_name,
first_visited_at,
first_finish_at,
last_finish_at,
enc_dept_id,
enc_dept_no,
enc_dept_name,
first_visited_doctor_id,
first_visited_doctor_no,
first_visited_doctor_name,
encounter_type_code,
encounter_status,
is_del,
hospital_area_id,
created_at,
modified_at,
lake_modified_at,
encounter_id_text
)
SELECT
a.encounter_id,
a.hospital_soid,
a.person_id,
a.patient_name,
a.first_visited_at,
a.first_finish_at,
a.last_finish_at,
a.enc_dept_id,
a.enc_dept_no,
a.enc_dept_name,
a.first_visited_doctor_id,
a.first_visited_doctor_no,
a.first_visited_doctor_name,
a.encounter_type_code,
a.encounter_status,
a.is_del,
a.hospital_area_id,
a.created_at,
a.modified_at,
a.lake_modified_at,
k.encounter_id_text
FROM tmp.tmp_et_qctag_trauma_main k
JOIN ods_win60.outpatient_encounter a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s5;
CREATE TABLE tmp.tmp_et_qctag_trauma_01_s5
(
regoptid character varying(50),
inhospitalno character varying(64),
starttime character varying(50),
state character varying(50),
lake_modified_at timestamp without time zone,
hospital_soid numeric(19,
    0)
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_01_s5
(
regoptid,
inhospitalno,
starttime,
state,
lake_modified_at,
hospital_soid
)
SELECT
a.regoptid,
a.inhospitalno,
a.starttime,
a.state,
a.lake_modified_at,
k.hospital_soid
FROM tmp.tmp_et_qctag_trauma_main k
JOIN ods_wn_sm.th_busi_operation_info a ON a.inhospitalno = k.encounter_id_text
JOIN public.basedata_organization src_hos ON CAST(k.hospital_soid AS varchar) = src_hos.code 
AND src_hos.is_del = '0' 
AND a.hospitalname IN (src_hos.name,
     src_hos.short_name)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_20_hits;
CREATE TABLE tmp.tmp_et_qctag_trauma_20_hits
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
workbook_row integer NOT NULL,
PRIMARY KEY (encounter_id,
     hospital_soid,
     workbook_row)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_20_hits
(
encounter_id,
hospital_soid,
workbook_row
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     38 AS workbook_row
FROM tmp.tmp_et_qctag_trauma_01_s4 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '创伤'
)
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ 'RTS|AIS|ISS|TRISS|ICISS|ASCOT'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     39 AS workbook_row
FROM tmp.tmp_et_qctag_trauma_01_s4 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '创伤'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     42 AS workbook_row
FROM tmp.tmp_et_qctag_trauma_01_s4 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND
(EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text  ~ 'ISS'
and de.data_element_value_num >='16'
)
OR EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text  ~ 'RTS'
and de.data_element_value_num <'11'
)
OR EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '创伤性休克|失血性休克|创伤.*休克'
)
)
AND NOT EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s1 eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid 
AND eo.is_del = 0
and (eo.OUTCOME_DESTN_CODE = '399660977' or eo.OUTCOME_CONDITION_CODE = '136571') 
AND eo.area_end_at<=m.first_visited_at + INTERVAL '24 hours'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     43 AS workbook_row
FROM tmp.tmp_et_qctag_trauma_01_s4 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND
(EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text  ~ 'ISS'
and de.data_element_value_num >='16'
)
OR EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text  ~ 'RTS'
and de.data_element_value_num <'11'
)
OR EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es  ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid 
AND de.is_del = 0 
AND es.is_del = 0
and de.data_element_plain_text ~ '创伤性休克|失血性休克|创伤.*休克'
)
)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_21_flags;
CREATE TABLE tmp.tmp_et_qctag_trauma_21_flags
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
h38 integer,
h39 integer,
h42 integer,
h43 integer,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_21_flags
(
encounter_id,
hospital_soid,
h38,
h39,
h42,
h43
)
SELECT
k.encounter_id,
k.hospital_soid,
MAX(
CASE 
WHEN h.workbook_row = 38 
THEN 1 
ELSE 0 
END) AS h38,
MAX(
CASE 
WHEN h.workbook_row = 39 
THEN 1 
ELSE 0 
END) AS h39,
MAX(
CASE 
WHEN h.workbook_row = 42 
THEN 1 
ELSE 0 
END) AS h42,
MAX(
CASE 
WHEN h.workbook_row = 43 
THEN 1 
ELSE 0 
END) AS h43
FROM tmp.tmp_et_qctag_trauma_main k
LEFT JOIN tmp.tmp_et_qctag_trauma_20_hits h ON h.encounter_id = k.encounter_id 
AND h.hospital_soid = k.hospital_soid
GROUP BY k.encounter_id,
     k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_23_surgery;
CREATE TABLE tmp.tmp_et_qctag_trauma_23_surgery
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
regoptid character varying(50),
surgery_at timestamp without time zone,
duration_min double precision,
case_rank bigint
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_23_surgery
(
encounter_id,
hospital_soid,
regoptid,
surgery_at,
duration_min,
case_rank
)
SELECT
m.encounter_id,
m.hospital_soid,
ot.regoptid,
ot.starttime::timestamp AS surgery_at,
EXTRACT(EPOCH 
FROM (ot.starttime::timestamp - m.first_visited_at))/60.0 AS duration_min,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY ot.starttime::timestamp,
     ot.regoptid
) AS case_rank
FROM tmp.tmp_et_qctag_trauma_01_s4 m
INNER JOIN tmp.tmp_et_qctag_trauma_01_s5 ot
ON ot.inhospitalno = m.encounter_id_text 
AND ot.hospital_soid = m.hospital_soid
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
    '152681',
    '152682',
    '399643192',
    '399661014')
AND ot.starttime::timestamp >= m.first_visited_at
AND (
EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es
ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
AND de.is_del = 0
AND es.is_del = 0
AND de.data_element_plain_text ~ 'ISS'
AND de.data_element_value_num >= 16
)
OR EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_trauma_01_s2 de
JOIN tmp.tmp_et_qctag_trauma_01_s3 es
ON es.emg_emr_set_id = de.emg_emr_set_id 
AND es.hospital_soid = de.hospital_soid
WHERE es.encounter_id = m.encounter_id 
AND es.hospital_soid = m.hospital_soid
AND de.is_del = 0
AND es.is_del = 0
AND de.data_element_plain_text ~ 'RTS'
AND de.data_element_value_num < 11
)
)
AND EXISTS (
SELECT 1
FROM tmp.tmp_et_qctag_trauma_01_s5 ot_sub
WHERE ot_sub.inhospitalno = m.encounter_id_text 
AND ot_sub.hospital_soid = m.hospital_soid
AND ot_sub.state IN ('05',
    '06')
AND ot_sub.starttime IS NOT NULL
)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_89_records;
CREATE TABLE tmp.tmp_et_qctag_trauma_89_records
(
sys_soid character varying(64),
hosp_scope_soid character varying(64),
hospital_soid character varying(64),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
source_hospital_soid numeric(19,
    0),
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
et_trauma_id character varying(64),
trauma_flag character varying(8),
trauma_adm_at timestamp without time zone,
trauma_eval_flag character varying(8),
sev_trauma_flag character varying(8),
survive_24h_flag character varying(8),
sev_trauma_surg_flag character varying(8),
surg_flag character varying(8),
surgery_at timestamp without time zone,
trauma_adm_to_surg_min numeric(9,
    2),
replaced_trauma_id varchar(64)
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_89_records
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
hospital_area_id,
hospital_area_no,
et_trauma_id,
trauma_flag,
trauma_adm_at,
trauma_eval_flag,
sev_trauma_flag,
survive_24h_flag,
sev_trauma_surg_flag,
surg_flag,
surgery_at,
trauma_adm_to_surg_min,
replaced_trauma_id
)
SELECT
CAST(CAST('WIN60' AS varchar) AS character varying(64)) AS sys_soid,
CAST(CAST(org.id AS varchar) AS character varying(64)) AS hosp_scope_soid,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_soid,
CAST(CAST(0 AS smallint) AS smallint) AS is_del,
CAST(m.created_at AS timestamp without time zone) AS created_at,
CAST(m.modified_at AS timestamp without time zone) AS modified_at,
CAST(CAST('WIN60' AS varchar) AS character varying(32)) AS sys_data_source,
CAST(CAST('0' AS varchar) AS character varying(8)) AS is_sync,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_modified_at,
CAST(CAST(m.lake_modified_at AS varchar) AS character varying(64)) AS source_table_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS varchar) AS character varying(64)) AS local_table_created_at,
CAST(m.hospital_soid AS numeric(19,
    0)) AS source_hospital_soid,
CAST(CAST(m.encounter_id AS varchar) AS character varying(64)) AS encounter_id,
CAST(CAST(m.encounter_type_code AS varchar) AS character varying(64)) AS encounter_type_code,
CAST(enc_type_vs.value_no AS character varying(64)) AS encounter_type_no,
CAST(enc_type_vs.value_desc AS character varying(128)) AS encounter_type_name,
CAST(CAST(m.person_id AS varchar) AS character varying(64)) AS person_id,
CAST(CAST(m.enc_dept_id AS varchar) AS character varying(64)) AS department_id,
CAST(m.enc_dept_no AS character varying(32)) AS department_no,
CAST(LEFT(m.enc_dept_name,
    64) AS character varying(64)) AS department_name,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_area_id,
CAST(CAST(m.hospital_area_id AS varchar) AS character varying(64)) AS hospital_area_no,
CAST(MD5('trauma|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar)) AS character varying(64)) AS et_trauma_id,
CAST(
CASE 
WHEN f.h39 = 1 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS trauma_flag,
CAST(m.first_visited_at AS timestamp without time zone) AS trauma_adm_at,
CAST(
CASE 
WHEN f.h38 = 1 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS trauma_eval_flag,
CAST(
CASE 
WHEN f.h43 = 1 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS sev_trauma_flag,
CAST(
CASE 
WHEN f.h42 = 1 
THEN '98175' 
ELSE '98176' 
END AS character varying(8)) AS survive_24h_flag,
CAST('98176' AS character varying(8)) AS sev_trauma_surg_flag,
CAST('98176' AS character varying(8)) AS surg_flag,
NULL::timestamp without time zone AS surgery_at,
NULL::numeric(9,
    2) AS trauma_adm_to_surg_min,
NULL::varchar(64) AS replaced_trauma_id
FROM tmp.tmp_et_qctag_trauma_21_flags f
JOIN tmp.tmp_et_qctag_trauma_01_s4 m ON m.encounter_id = f.encounter_id 
AND m.hospital_soid = f.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
WHERE (f.h39 = 1 
OR f.h43 = 1)
AND NOT EXISTS (
SELECT 1 
FROM tmp.tmp_et_qctag_trauma_23_surgery ev
WHERE ev.encounter_id = f.encounter_id 
AND ev.hospital_soid = f.hospital_soid
)
UNION ALL
SELECT
CAST(CAST('WIN60' AS varchar) AS character varying(64)) AS sys_soid,
CAST(CAST(org.id AS varchar) AS character varying(64)) AS hosp_scope_soid,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_soid,
CAST(CAST(0 AS smallint) AS smallint) AS is_del,
CAST(m.created_at AS timestamp without time zone) AS created_at,
CAST(m.modified_at AS timestamp without time zone) AS modified_at,
CAST(CAST('WIN60' AS varchar) AS character varying(32)) AS sys_data_source,
CAST(CAST('0' AS varchar) AS character varying(8)) AS is_sync,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS timestamp) AS timestamp without time zone) AS local_modified_at,
CAST(CAST(m.lake_modified_at AS varchar) AS character varying(64)) AS source_table_created_at,
CAST(CAST(CURRENT_TIMESTAMP AS varchar) AS character varying(64)) AS local_table_created_at,
CAST(m.hospital_soid AS numeric(19,
    0)) AS source_hospital_soid,
CAST(CAST(m.encounter_id AS varchar) AS character varying(64)) AS encounter_id,
CAST(CAST(m.encounter_type_code AS varchar) AS character varying(64)) AS encounter_type_code,
CAST(enc_type_vs.value_no AS character varying(64)) AS encounter_type_no,
CAST(enc_type_vs.value_desc AS character varying(128)) AS encounter_type_name,
CAST(CAST(m.person_id AS varchar) AS character varying(64)) AS person_id,
CAST(CAST(m.enc_dept_id AS varchar) AS character varying(64)) AS department_id,
CAST(m.enc_dept_no AS character varying(32)) AS department_no,
CAST(LEFT(m.enc_dept_name,
    64) AS character varying(64)) AS department_name,
CAST(CAST(hos.id AS varchar) AS character varying(64)) AS hospital_area_id,
CAST(CAST(m.hospital_area_id AS varchar) AS character varying(64)) AS hospital_area_no,
CAST(MD5('trauma-surgery|' || CAST(ev.regoptid AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar)) AS character varying(64)) AS et_trauma_id,
CASE 
WHEN ev.case_rank = 1 
AND f.h39 = 1 
THEN '98175' 
ELSE '98176' 
END AS trauma_flag,
NULL::timestamp without time zone AS trauma_adm_at,
CASE 
WHEN ev.case_rank = 1 
AND f.h38 = 1 
THEN '98175' 
ELSE '98176' 
END AS trauma_eval_flag,
CASE 
WHEN ev.case_rank = 1 
AND f.h43 = 1 
THEN '98175' 
ELSE '98176' 
END AS sev_trauma_flag,
CASE 
WHEN ev.case_rank = 1 
AND f.h42 = 1 
THEN '98175' 
ELSE '98176' 
END AS survive_24h_flag,
CAST(CAST('98175' AS varchar) AS character varying(8)) AS sev_trauma_surg_flag,
CAST(CAST('98175' AS varchar) AS character varying(8)) AS surg_flag,
CAST(ev.surgery_at AS timestamp without time zone) AS surgery_at,
CAST(ev.duration_min AS numeric(9,
    2)) AS trauma_adm_to_surg_min,
CASE 
WHEN ev.case_rank = 1 
THEN
MD5('trauma|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar))
END AS replaced_trauma_id
FROM tmp.tmp_et_qctag_trauma_23_surgery ev
JOIN tmp.tmp_et_qctag_trauma_01_s4 m ON m.encounter_id = ev.encounter_id 
AND m.hospital_soid = ev.hospital_soid
JOIN tmp.tmp_et_qctag_trauma_21_flags f ON f.encounter_id = ev.encounter_id 
AND f.hospital_soid = ev.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
WHERE 1=1
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_90_values;
CREATE TABLE tmp.tmp_et_qctag_trauma_90_values
(
sys_soid character varying(64),
hosp_scope_soid character varying(64),
hospital_soid character varying(64),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
source_hospital_soid numeric(19,
    0),
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
et_trauma_id character varying(64),
trauma_flag character varying(8),
trauma_adm_at timestamp without time zone,
trauma_eval_flag character varying(8),
sev_trauma_flag character varying(8),
survive_24h_flag character varying(8),
sev_trauma_surg_flag character varying(8),
surg_flag character varying(8),
surgery_at timestamp without time zone,
trauma_adm_to_surg_min numeric(9,
    2),
replaced_trauma_id varchar(64)
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
hospital_area_id,
hospital_area_no,
et_trauma_id,
trauma_flag,
trauma_adm_at,
trauma_eval_flag,
sev_trauma_flag,
survive_24h_flag,
sev_trauma_surg_flag,
surg_flag,
surgery_at,
trauma_adm_to_surg_min,
replaced_trauma_id
)
SELECT
r.sys_soid AS sys_soid,
r.hosp_scope_soid AS hosp_scope_soid,
r.hospital_soid AS hospital_soid,
r.is_del AS is_del,
r.created_at AS created_at,
r.modified_at AS modified_at,
r.sys_data_source AS sys_data_source,
r.is_sync AS is_sync,
r.local_created_at AS local_created_at,
r.local_modified_at AS local_modified_at,
r.source_table_created_at AS source_table_created_at,
r.local_table_created_at AS local_table_created_at,
r.source_hospital_soid AS source_hospital_soid,
r.encounter_id AS encounter_id,
r.encounter_type_code AS encounter_type_code,
r.encounter_type_no AS encounter_type_no,
r.encounter_type_name AS encounter_type_name,
r.person_id AS person_id,
r.department_id AS department_id,
r.department_no AS department_no,
r.department_name AS department_name,
r.hospital_area_id AS hospital_area_id,
r.hospital_area_no AS hospital_area_no,
r.et_trauma_id AS et_trauma_id,
r.trauma_flag AS trauma_flag,
r.trauma_adm_at AS trauma_adm_at,
r.trauma_eval_flag AS trauma_eval_flag,
r.sev_trauma_flag AS sev_trauma_flag,
r.survive_24h_flag AS survive_24h_flag,
r.sev_trauma_surg_flag AS sev_trauma_surg_flag,
r.surg_flag AS surg_flag,
r.surgery_at AS surgery_at,
r.trauma_adm_to_surg_min AS trauma_adm_to_surg_min,
r.replaced_trauma_id
FROM tmp.tmp_et_qctag_trauma_89_records r
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_99_final;
CREATE TABLE tmp.tmp_et_qctag_trauma_99_final
(
et_trauma_id character varying(64) NOT NULL,
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
trauma_flag character varying(8),
trauma_adm_at timestamp without time zone,
trauma_eval_flag character varying(8),
trauma_eval_score numeric(9,
    2),
sev_trauma_flag character varying(8),
surg_flag character varying(8),
sev_trauma_surg_flag character varying(8),
surgery_at timestamp without time zone,
trauma_adm_to_surg_min numeric(9,
    2),
replaced_trauma_id varchar(64),
survive_24h_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (et_trauma_id,
     sys_soid,
     hosp_scope_soid)
) DISTRIBUTED BY (et_trauma_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_et_qctag_trauma_99_final
(
et_trauma_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
trauma_flag,
trauma_adm_at,
trauma_eval_flag,
trauma_eval_score,
sev_trauma_flag,
surg_flag,
sev_trauma_surg_flag,
surgery_at,
trauma_adm_to_surg_min,
replaced_trauma_id,
survive_24h_flag,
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
CAST(v.et_trauma_id AS character varying(64)) AS et_trauma_id,
CAST(v.encounter_id AS character varying(64)) AS encounter_id,
CAST(v.encounter_type_code AS character varying(64)) AS encounter_type_code,
CAST(v.encounter_type_no AS character varying(64)) AS encounter_type_no,
CAST(v.encounter_type_name AS character varying(128)) AS encounter_type_name,
CAST(v.person_id AS character varying(64)) AS person_id,
CAST(v.department_id AS character varying(64)) AS department_id,
CAST(v.department_no AS character varying(32)) AS department_no,
CAST(v.department_name AS character varying(64)) AS department_name,
CAST(v.trauma_flag AS character varying(8)) AS trauma_flag,
CAST(v.trauma_adm_at AS timestamp without time zone) AS trauma_adm_at,
CAST(v.trauma_eval_flag AS character varying(8)) AS trauma_eval_flag,
CAST(old.trauma_eval_score AS numeric(9,
    2)) AS trauma_eval_score,
CAST(v.sev_trauma_flag AS character varying(8)) AS sev_trauma_flag,
CAST(v.surg_flag AS character varying(8)) AS surg_flag,
CAST(v.sev_trauma_surg_flag AS character varying(8)) AS sev_trauma_surg_flag,
CAST(v.surgery_at AS timestamp without time zone) AS surgery_at,
CAST(v.trauma_adm_to_surg_min AS numeric(9,
    2)) AS trauma_adm_to_surg_min,
v.replaced_trauma_id,
CAST(v.survive_24h_flag AS character varying(8)) AS survive_24h_flag,
CAST(old.current_status AS character varying(64)) AS current_status,
CAST(v.hospital_area_id AS character varying(64)) AS hospital_area_id,
CAST(v.hospital_area_no AS character varying(64)) AS hospital_area_no,
CAST(v.hosp_scope_soid AS character varying(64)) AS hosp_scope_soid,
CAST(v.hospital_soid AS character varying(64)) AS hospital_soid,
CAST(v.sys_soid AS character varying(64)) AS sys_soid,
CAST(v.is_del AS smallint) AS is_del,
CAST(v.created_at AS timestamp without time zone) AS created_at,
CAST(v.modified_at AS timestamp without time zone) AS modified_at,
CAST(v.sys_data_source AS character varying(32)) AS sys_data_source,
CAST(v.is_sync AS character varying(8)) AS is_sync,
CAST(
CASE 
WHEN old.et_trauma_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at
FROM tmp.tmp_et_qctag_trauma_90_values v
LEFT JOIN public.et_qctag_trauma old ON old.et_trauma_id = v.et_trauma_id 
AND old.sys_soid = v.sys_soid 
AND old.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.et_qctag_trauma t
USING tmp.tmp_et_qctag_trauma_99_final f
WHERE t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid
AND t.et_trauma_id IN (f.et_trauma_id,
     f.replaced_trauma_id)
;
INSERT INTO public.et_qctag_trauma
(
et_trauma_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
trauma_flag,
trauma_adm_at,
trauma_eval_flag,
trauma_eval_score,
sev_trauma_flag,
surg_flag,
sev_trauma_surg_flag,
surgery_at,
trauma_adm_to_surg_min,
survive_24h_flag,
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
f.et_trauma_id,
     -- 急诊创伤记录标识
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
f.department_id,
     -- 在科科室标识
f.department_no,
     -- 在科科室编码
f.department_name,
     -- 在科科室名称
f.trauma_flag,
     -- 创伤病例标志（每条=1）
f.trauma_adm_at,
     -- 创伤就诊时间
f.trauma_eval_flag,
     -- 创伤量化评估标志
f.trauma_eval_score,
     -- 创伤量化评估分值
f.sev_trauma_flag,
     -- 严重创伤标志
f.surg_flag,
     -- 手术标志
f.sev_trauma_surg_flag,
     -- 严重创伤手术标志
f.surgery_at,
     -- 开始手术时间
f.trauma_adm_to_surg_min,
     -- 就诊至手术时长(分钟)
f.survive_24h_flag,
     -- 24小时存活标志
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
FROM tmp.tmp_et_qctag_trauma_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_99_final;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_90_values;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_89_records;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_23_surgery;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_21_flags;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_20_hits;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s5;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s4;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s3;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s2;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_01_s1;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_main;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_trauma_00_visit_key;
```

## 子作业 7 (job516450079822309379 - ET_QCTAG_TRIAGE_60_re)

目标表：PUBLIC.ET_QCTAG_TRIAGE


```sql
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_main;
CREATE TABLE tmp.tmp_et_qctag_triage_main
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
encounter_id_text character varying,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_main
(
encounter_id,
hospital_soid,
encounter_id_text
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
WHERE m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.clinical_order s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.clinical_order co ON co.encounter_id = m.encounter_id 
AND co.hospital_soid = m.hospital_soid
JOIN ods_win60.drug_order s ON s.cli_order_id = co.cli_order_id 
AND s.hospital_soid = co.hospital_soid
WHERE (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.cis_outpatient_encounter s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     CAST(m.encounter_id AS varchar) AS encounter_id_text
FROM ods_win60.outpatient_encounter m
JOIN ods_win60.emergency_outcome s ON s.encounter_id = m.encounter_id 
AND s.hospital_soid = m.hospital_soid
WHERE s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.is_del = 0
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s1;
CREATE TABLE tmp.tmp_et_qctag_triage_01_s1
(
cli_order_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
is_del numeric(6,
    0),
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_01_s1
(
cli_order_id,
encounter_id,
hospital_soid,
is_del,
lake_modified_at
)
SELECT
a.cli_order_id,
a.encounter_id,
a.hospital_soid,
a.is_del,
a.lake_modified_at
FROM tmp.tmp_et_qctag_triage_main k
JOIN ods_win60.clinical_order a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s2;
CREATE TABLE tmp.tmp_et_qctag_triage_01_s2
(
cli_order_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
dosage_route_code numeric(19,
    0),
is_del numeric(6,
    0),
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_01_s2
(
cli_order_id,
hospital_soid,
dosage_route_code,
is_del,
lake_modified_at
)
SELECT
a.cli_order_id,
a.hospital_soid,
a.dosage_route_code,
a.is_del,
a.lake_modified_at
FROM tmp.tmp_et_qctag_triage_main k
JOIN ods_win60.clinical_order co ON co.encounter_id = k.encounter_id 
AND co.hospital_soid = k.hospital_soid
JOIN ods_win60.drug_order a ON a.cli_order_id = co.cli_order_id 
AND a.hospital_soid = co.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s3;
CREATE TABLE tmp.tmp_et_qctag_triage_01_s3
(
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
person_id numeric(19,
    0),
patient_name character varying(128),
first_visited_at timestamp without time zone,
first_finish_at timestamp without time zone,
last_finish_at timestamp without time zone,
enc_dept_id numeric(19,
    0),
enc_dept_no character varying(64),
enc_dept_name character varying(256),
first_visited_doctor_id numeric(19,
    0),
first_visited_doctor_no character varying(64),
first_visited_doctor_name character varying(128),
encounter_type_code numeric(19,
    0),
encounter_status numeric(19,
    0),
is_del numeric(6,
    0),
hospital_area_id numeric(19,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone,
encounter_id_text character varying
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_01_s3
(
encounter_id,
hospital_soid,
person_id,
patient_name,
first_visited_at,
first_finish_at,
last_finish_at,
enc_dept_id,
enc_dept_no,
enc_dept_name,
first_visited_doctor_id,
first_visited_doctor_no,
first_visited_doctor_name,
encounter_type_code,
encounter_status,
is_del,
hospital_area_id,
created_at,
modified_at,
lake_modified_at,
encounter_id_text
)
SELECT
a.encounter_id,
a.hospital_soid,
a.person_id,
a.patient_name,
a.first_visited_at,
a.first_finish_at,
a.last_finish_at,
a.enc_dept_id,
a.enc_dept_no,
a.enc_dept_name,
a.first_visited_doctor_id,
a.first_visited_doctor_no,
a.first_visited_doctor_name,
a.encounter_type_code,
a.encounter_status,
a.is_del,
a.hospital_area_id,
a.created_at,
a.modified_at,
a.lake_modified_at,
k.encounter_id_text
FROM tmp.tmp_et_qctag_triage_main k
JOIN ods_win60.outpatient_encounter a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s4;
CREATE TABLE tmp.tmp_et_qctag_triage_01_s4
(
triage_id numeric(19,
    0),
encounter_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
first_triage_at timestamp without time zone,
emergency_triage_level_code numeric(19,
    0),
emergency_triage_destn_code numeric(19,
    0),
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
lake_modified_at timestamp without time zone
) DISTRIBUTED BY (hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_01_s4
(
triage_id,
encounter_id,
hospital_soid,
first_triage_at,
emergency_triage_level_code,
emergency_triage_destn_code,
is_del,
created_at,
modified_at,
lake_modified_at
)
SELECT
a.triage_id,
a.encounter_id,
a.hospital_soid,
COALESCE(a.first_emergency_triage_at,
     a.emergency_triage_at),
a.emergency_triage_level_code,
a.emergency_triage_destn_code,
a.is_del,
a.created_at,
a.modified_at,
a.lake_modified_at
FROM tmp.tmp_et_qctag_triage_main k
JOIN ods_win60.cis_outpatient_encounter a ON a.encounter_id = k.encounter_id 
AND a.hospital_soid = k.hospital_soid
WHERE COALESCE(a.lake_del_flag,
     0) = 0
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_20_hits;
CREATE TABLE tmp.tmp_et_qctag_triage_20_hits
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
workbook_row integer NOT NULL,
PRIMARY KEY (encounter_id,
     hospital_soid,
     workbook_row)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_20_hits
(
encounter_id,
hospital_soid,
workbook_row
)
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     9 AS workbook_row
FROM tmp.tmp_et_qctag_triage_01_s3 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_triage_01_s4 t
WHERE t.encounter_id = m.encounter_id 
AND t.hospital_soid = m.hospital_soid 
AND t.is_del = 0
AND t.emergency_triage_level_code IN ('399451578',
    '399451579',
    '399451580',
    '399451581',
    '399572317')
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     11 AS workbook_row
FROM tmp.tmp_et_qctag_triage_01_s3 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_triage_01_s4 t
WHERE t.encounter_id = m.encounter_id 
AND t.hospital_soid = m.hospital_soid 
AND t.is_del = 0 
AND t.emergency_triage_level_code in('399451581',
    '399572317')
)
AND EXISTS
(
SELECT 1
FROM tmp.tmp_et_qctag_triage_01_s1 co
JOIN tmp.tmp_et_qctag_triage_01_s2 d
ON d.cli_order_id = co.cli_order_id 
AND d.hospital_soid = co.hospital_soid
WHERE m.encounter_id=co.encounter_id 
AND m.hospital_soid = co.hospital_soid
AND  co.is_del  = 0
AND  d.is_del  = 0
AND d.dosage_route_code = '142433'
)
UNION
SELECT DISTINCT m.encounter_id,
     m.hospital_soid,
     12 AS workbook_row
FROM tmp.tmp_et_qctag_triage_01_s3 m
WHERE m.IS_DEL = 0
AND m.encounter_type_code = '138139'
AND m.encounter_status IN ('152680',
     '152681',
     '152682',
     '399643192',
     '399661014')
AND EXISTS
(
SELECT  1
FROM tmp.tmp_et_qctag_triage_01_s4 t
WHERE t.encounter_id = m.encounter_id 
AND t.hospital_soid = m.hospital_soid 
AND t.is_del = 0 
AND t.emergency_triage_level_code in('399451581',
    '399572317')
)
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_21_flags;
CREATE TABLE tmp.tmp_et_qctag_triage_21_flags
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
h9 integer,
h11 integer,
h12 integer,
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_21_flags
(
encounter_id,
hospital_soid,
h9,
h11,
h12
)
SELECT
k.encounter_id,
k.hospital_soid,
MAX(
CASE 
WHEN h.workbook_row = 9 
THEN 1 
ELSE 0 
END) AS h9,
MAX(
CASE 
WHEN h.workbook_row = 11 
THEN 1 
ELSE 0 
END) AS h11,
MAX(
CASE 
WHEN h.workbook_row = 12 
THEN 1 
ELSE 0 
END) AS h12
FROM tmp.tmp_et_qctag_triage_main k
LEFT JOIN tmp.tmp_et_qctag_triage_20_hits h ON h.encounter_id = k.encounter_id 
AND h.hospital_soid = k.hospital_soid
GROUP BY k.encounter_id,
     k.hospital_soid
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_22_triage;
CREATE TABLE tmp.tmp_et_qctag_triage_22_triage
(
encounter_id numeric(19,
    0) NOT NULL,
hospital_soid numeric(19,
    0) NOT NULL,
first_triage_at timestamp without time zone,
emergency_triage_level_code numeric(19,
    0),
PRIMARY KEY (encounter_id,
     hospital_soid)
) DISTRIBUTED BY (encounter_id,
     hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_22_triage
(
encounter_id,
hospital_soid,
first_triage_at,
emergency_triage_level_code
)
SELECT DISTINCT ON (a.encounter_id,
    a.hospital_soid) a.encounter_id,
    a.hospital_soid,
    a.first_triage_at,
    a.emergency_triage_level_code
FROM tmp.tmp_et_qctag_triage_01_s4 a
WHERE a.is_del = 0
AND a.emergency_triage_level_code IN ('399451578',
    '399451579',
    '399451580',
    '399451581',
    '399572317')
ORDER BY a.encounter_id,
    a.hospital_soid,
    a.first_triage_at DESC NULLS LAST,
    a.triage_id DESC
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_90_values;
CREATE TABLE tmp.tmp_et_qctag_triage_90_values
(
sys_soid character varying,
hosp_scope_soid character varying,
hospital_soid character varying(255),
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying,
local_table_created_at character varying,
source_hospital_soid numeric(19,
    0),
encounter_id character varying,
encounter_type_code character varying,
encounter_type_no character varying(256),
encounter_type_name character varying(512),
person_id character varying,
department_id character varying,
department_no character varying(64),
department_name text,
hospital_area_id character varying(255),
hospital_area_no character varying,
et_triage_id text,
reception_at timestamp without time zone,
triage_at timestamp without time zone,
triage_code character varying,
triage_no character varying(256),
triage_name character varying(512),
triage_exec_flag text,
triage_iv_flag text,
triage_iv_inf_flag text,
emer_adm_flag text,
emer_obs_flag text,
emer_resus_flag text,
emer_disch_flag text
) DISTRIBUTED BY (source_hospital_soid);
INSERT INTO tmp.tmp_et_qctag_triage_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
source_hospital_soid,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
department_id,
department_no,
department_name,
hospital_area_id,
hospital_area_no,
et_triage_id,
reception_at,
triage_at,
triage_code,
triage_no,
triage_name,
triage_exec_flag,
triage_iv_flag,
triage_iv_inf_flag,
emer_adm_flag,
emer_obs_flag,
emer_resus_flag,
emer_disch_flag
)
SELECT
CAST('WIN60' AS varchar) AS sys_soid,
CAST(org.id AS varchar) AS hosp_scope_soid,
CAST(hos.id AS varchar) AS hospital_soid,
CAST(0 AS smallint) AS is_del,
m.created_at AS created_at,
m.modified_at AS modified_at,
CAST('WIN60' AS varchar) AS sys_data_source,
CAST('0' AS varchar) AS is_sync,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_created_at,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_modified_at,
CAST(m.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at,
m.hospital_soid AS source_hospital_soid,
CAST(m.encounter_id AS varchar) AS encounter_id,
CAST(m.encounter_type_code AS varchar) AS encounter_type_code,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
CAST(m.person_id AS varchar) AS person_id,
CAST(m.enc_dept_id AS varchar) AS department_id,
m.enc_dept_no AS department_no,
LEFT(m.enc_dept_name,
    64) AS department_name,
CAST(hos.id AS varchar) AS hospital_area_id,
CAST(m.hospital_area_id AS varchar) AS hospital_area_no,
MD5('triage|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.encounter_id AS varchar) || '|' || CAST(m.hospital_soid AS varchar)) AS et_triage_id,
m.first_visited_at AS reception_at,
tr.first_triage_at AS triage_at,
CAST(tr.emergency_triage_level_code AS varchar) AS triage_code,
triage_vs.value_no AS triage_no,
triage_vs.value_desc AS triage_name,
CASE 
WHEN f.h9 = 1 
THEN '98175' 
ELSE '98176' 
END AS triage_exec_flag,
CASE 
WHEN f.h12 = 1 
THEN '98175' 
ELSE '98176' 
END AS triage_iv_flag,
CASE 
WHEN f.h11 = 1 
THEN '98175' 
ELSE '98176' 
END AS triage_iv_inf_flag,
CASE 
WHEN m.encounter_type_code = 138139 
THEN '98175' 
ELSE '98176' 
END AS emer_adm_flag,
CASE 
WHEN EXISTS (
SELECT 1
FROM ods_win60.emergency_outcome eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid
AND eo.is_del = 0 
AND COALESCE(eo.lake_del_flag,
     0) = 0
AND eo.outcome_destn_code IN (399660970)
) 
THEN '98175' 
ELSE '98176' 
END AS emer_obs_flag,
CASE 
WHEN EXISTS (
SELECT 1
FROM ods_win60.emergency_outcome eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid
AND eo.is_del = 0 
AND COALESCE(eo.lake_del_flag,
     0) = 0
AND eo.outcome_destn_code IN (399660969)
) 
THEN '98175' 
ELSE '98176' 
END AS emer_resus_flag,
CASE 
WHEN EXISTS (
SELECT 1
FROM ods_win60.emergency_outcome eo
WHERE eo.encounter_id = m.encounter_id 
AND eo.hospital_soid = m.hospital_soid
AND eo.is_del = 0 
AND COALESCE(eo.lake_del_flag,
     0) = 0
AND eo.outcome_destn_code IN (399660976,
     399671936,
     399744748,
     399744749)
) 
THEN '98175' 
ELSE '98176' 
END AS emer_disch_flag
FROM tmp.tmp_et_qctag_triage_main k
JOIN tmp.tmp_et_qctag_triage_21_flags f ON f.encounter_id = k.encounter_id 
AND f.hospital_soid = k.hospital_soid
JOIN tmp.tmp_et_qctag_triage_01_s3 m ON m.encounter_id = f.encounter_id 
AND m.hospital_soid = f.hospital_soid
JOIN public.basedata_organization org ON CAST(m.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
JOIN public.basedata_organization hos ON CAST(m.hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
JOIN public.value_set enc_type_vs ON CAST(m.encounter_type_code AS varchar) = enc_type_vs.value_id 
AND enc_type_vs.is_del = 0
LEFT JOIN tmp.tmp_et_qctag_triage_22_triage tr ON tr.encounter_id = m.encounter_id 
AND tr.hospital_soid = m.hospital_soid
LEFT JOIN public.value_set triage_vs ON CAST(tr.emergency_triage_level_code AS varchar) = triage_vs.value_id 
AND triage_vs.is_del = 0
WHERE f.h9 = 1 
OR f.h12 = 1
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_99_final;
CREATE TABLE tmp.tmp_et_qctag_triage_99_final
(
et_triage_id character varying(64) NOT NULL,
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
reception_at timestamp without time zone,
triage_at timestamp without time zone,
disch_at timestamp without time zone,
department_id character varying(64),
department_no character varying(32),
department_name character varying(64),
triage_exec_flag character varying(8),
triage_code character varying(64),
triage_no character varying(64),
triage_name character varying(128),
triage_iv_flag character varying(8),
triage_iv_inf_flag character varying(8),
cost_time numeric(9,
    2),
emer_adm_flag character varying(8),
emer_obs_flag character varying(8),
emer_resus_flag character varying(8),
emer_disch_flag character varying(8),
current_status character varying(64),
hospital_area_id character varying(64),
hospital_area_no character varying(64),
hosp_scope_soid character varying(64) NOT NULL,
hospital_soid character varying(64),
sys_soid character varying(64) NOT NULL,
is_del smallint,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying(32),
is_sync character varying(8),
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying(64),
local_table_created_at character varying(64),
PRIMARY KEY (et_triage_id,
     sys_soid,
     hosp_scope_soid)
) DISTRIBUTED BY (et_triage_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_et_qctag_triage_99_final
(
et_triage_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
reception_at,
triage_at,
disch_at,
department_id,
department_no,
department_name,
triage_exec_flag,
triage_code,
triage_no,
triage_name,
triage_iv_flag,
triage_iv_inf_flag,
cost_time,
emer_adm_flag,
emer_obs_flag,
emer_resus_flag,
emer_disch_flag,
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
CAST(v.et_triage_id AS character varying(64)) AS et_triage_id,
CAST(v.encounter_id AS character varying(64)) AS encounter_id,
CAST(v.encounter_type_code AS character varying(64)) AS encounter_type_code,
CAST(v.encounter_type_no AS character varying(64)) AS encounter_type_no,
CAST(v.encounter_type_name AS character varying(128)) AS encounter_type_name,
CAST(v.person_id AS character varying(64)) AS person_id,
CAST(v.reception_at AS timestamp without time zone) AS reception_at,
CAST(v.triage_at AS timestamp without time zone) AS triage_at,
CAST(old.disch_at AS timestamp without time zone) AS disch_at,
CAST(v.department_id AS character varying(64)) AS department_id,
CAST(v.department_no AS character varying(32)) AS department_no,
CAST(v.department_name AS character varying(64)) AS department_name,
CAST(v.triage_exec_flag AS character varying(8)) AS triage_exec_flag,
CAST(v.triage_code AS character varying(64)) AS triage_code,
CAST(v.triage_no AS character varying(64)) AS triage_no,
CAST(v.triage_name AS character varying(128)) AS triage_name,
CAST(v.triage_iv_flag AS character varying(8)) AS triage_iv_flag,
CAST(v.triage_iv_inf_flag AS character varying(8)) AS triage_iv_inf_flag,
CAST(old.cost_time AS numeric(9,
    2)) AS cost_time,
CAST(v.emer_adm_flag AS character varying(8)) AS emer_adm_flag,
CAST(v.emer_obs_flag AS character varying(8)) AS emer_obs_flag,
CAST(v.emer_resus_flag AS character varying(8)) AS emer_resus_flag,
CAST(v.emer_disch_flag AS character varying(8)) AS emer_disch_flag,
CAST(old.current_status AS character varying(64)) AS current_status,
CAST(v.hospital_area_id AS character varying(64)) AS hospital_area_id,
CAST(v.hospital_area_no AS character varying(64)) AS hospital_area_no,
CAST(v.hosp_scope_soid AS character varying(64)) AS hosp_scope_soid,
CAST(v.hospital_soid AS character varying(64)) AS hospital_soid,
CAST(v.sys_soid AS character varying(64)) AS sys_soid,
CAST(v.is_del AS smallint) AS is_del,
CAST(v.created_at AS timestamp without time zone) AS created_at,
CAST(v.modified_at AS timestamp without time zone) AS modified_at,
CAST(v.sys_data_source AS character varying(32)) AS sys_data_source,
CAST(v.is_sync AS character varying(8)) AS is_sync,
CAST(
CASE 
WHEN old.et_triage_id IS NOT NULL 
THEN old.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at
FROM tmp.tmp_et_qctag_triage_90_values v
LEFT JOIN public.et_qctag_triage old ON old.et_triage_id = v.et_triage_id 
AND old.sys_soid = v.sys_soid 
AND old.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.et_qctag_triage t
USING tmp.tmp_et_qctag_triage_99_final f
WHERE t.et_triage_id = f.et_triage_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.et_qctag_triage
(
et_triage_id,
encounter_id,
encounter_type_code,
encounter_type_no,
encounter_type_name,
person_id,
reception_at,
triage_at,
disch_at,
department_id,
department_no,
department_name,
triage_exec_flag,
triage_code,
triage_no,
triage_name,
triage_iv_flag,
triage_iv_inf_flag,
cost_time,
emer_adm_flag,
emer_obs_flag,
emer_resus_flag,
emer_disch_flag,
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
f.et_triage_id,
     -- 急诊预检分诊记录标识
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
f.reception_at,
     -- 接诊时间
f.triage_at,
     -- 分诊时间
f.disch_at,
     -- 离院时间
f.department_id,
     -- 在科科室标识
f.department_no,
     -- 在科科室编码
f.department_name,
     -- 在科科室名称
f.triage_exec_flag,
     -- 分级分诊执行标志
f.triage_code,
     -- 预检分诊级别代码
f.triage_no,
     -- 预检分诊级别编码
f.triage_name,
     -- 预检分诊级别名称
f.triage_iv_flag,
     -- Ⅳ级患者标志
f.triage_iv_inf_flag,
     -- Ⅳ级静脉输液标志
f.cost_time,
     -- 分诊花费时间(分)
f.emer_adm_flag,
     -- 急诊就诊标志
f.emer_obs_flag,
     -- 急诊留观标志
f.emer_resus_flag,
     -- 进抢救室标志
f.emer_disch_flag,
     -- 离院标志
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
FROM tmp.tmp_et_qctag_triage_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_99_final;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_90_values;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_22_triage;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_21_flags;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_20_hits;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s4;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s3;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s2;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_s1;
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_main;
```

