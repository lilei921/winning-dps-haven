# 作业: 门诊专项_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job513701696958464 - outp_qctag_enc)

目标表：PUBLIC.OUTP_QCTAG_ENC


```sql
-- OUTP_QCTAG_ENC 门诊专项 HDW 就诊登记抽取脚本
-- 目标表: public.OUTP_QCTAG_ENC
-- 主源表: ods_win60.outpatient_encounter，粒度 encounter_id，核心字段直接取自主表
-- register / outpatient_record 仅作 
LEFT JOIN 从表
-- 非核心派生字段(主诊断/用药/电子病历/预约)先落独立小临时表，再 
LEFT JOIN:
--   tmp_x_enc_dx(主诊断)、tmp_x_enc_med(用药)、tmp_x_enc_eqc(电子病历)、tmp_x_enc_app(预约)
-- 增量字段: outpatient_encounter.lake_modified_at；register/appointment/diagnosis/clinical_order/emr_qc_bill 变更捕获同一就诊键
-- 值域: flag 98175=是,
    98176=否；当前状态 1=启用,
    2=停用
DROP TABLE
IF EXISTS tmp.tmp_outp_qctag_enc_main;
CREATE TABLE
tmp.tmp_outp_qctag_enc_main (
ENCOUNTER_ID_SRC NUMERIC,
HOSPITAL_SOID_SRC NUMERIC
);
INSERT INTO
tmp.tmp_outp_qctag_enc_main (
ENCOUNTER_ID_SRC,
HOSPITAL_SOID_SRC
)
SELECT
oe.encounter_id AS ENCOUNTER_ID_SRC,
oe.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.outpatient_encounter oe
WHERE
oe.encounter_id IS NOT NULL
AND oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
r.encounter_id AS ENCOUNTER_ID_SRC,
r.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.register r
WHERE
r.encounter_id IS NOT NULL
AND r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
a.encounter_id AS ENCOUNTER_ID_SRC,
a.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.appointment a
WHERE
a.encounter_id IS NOT NULL
AND a.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
de.encounter_id AS ENCOUNTER_ID_SRC,
de.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.diagnosis_principal dp
INNER JOIN
ods_win60.diagnosis_encounter de
ON
dp.diagnosis_encounter_id = de.diagnosis_encounter_id
WHERE
de.encounter_id IS NOT NULL
AND dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
co.encounter_id AS ENCOUNTER_ID_SRC,
co.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.clinical_order co
WHERE
co.encounter_id IS NOT NULL
AND co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT
eq.encounter_id AS ENCOUNTER_ID_SRC,
eq.hospital_soid AS HOSPITAL_SOID_SRC
FROM
ods_win60.emr_qc_bill eq
WHERE
eq.encounter_id IS NOT NULL
AND eq.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
CREATE INDEX
idx_tmp_outp_qctag_enc_main
ON
tmp.tmp_outp_qctag_enc_main (
ENCOUNTER_ID_SRC,
HOSPITAL_SOID_SRC
);
DROP TABLE
IF EXISTS tmp.tmp_x_enc_app;
CREATE TABLE
tmp.tmp_x_enc_app (
ENCOUNTER_ID NUMERIC,
HOSPITAL_SOID NUMERIC,
APPOINTMENT_ID NUMERIC
);
INSERT INTO
tmp.tmp_x_enc_app (
ENCOUNTER_ID,
HOSPITAL_SOID,
APPOINTMENT_ID
)
SELECT
encounter_id AS ENCOUNTER_ID,
hospital_soid AS HOSPITAL_SOID,
MAX(appointment_id) AS APPOINTMENT_ID
FROM
ods_win60.appointment
WHERE
COALESCE(lake_del_flag,
     0) = 0
AND COALESCE(is_del,
     0) = 0
AND canceled_at IS NULL
GROUP BY
encounter_id,
hospital_soid;
CREATE INDEX
idx_tmp_x_enc_app
ON
tmp.tmp_x_enc_app (
ENCOUNTER_ID,
HOSPITAL_SOID
);
DROP TABLE
IF EXISTS tmp.tmp_x_enc_dx;
CREATE TABLE
tmp.tmp_x_enc_dx (
ENCOUNTER_ID NUMERIC,
HOSPITAL_SOID NUMERIC,
DIAGNOSIS_NO VARCHAR(64),
DIAGNOSIS_DESC VARCHAR(128),
DIAGNOSIS_CODE_SYSTEM_ID NUMERIC
);
INSERT INTO
tmp.tmp_x_enc_dx (
ENCOUNTER_ID,
HOSPITAL_SOID,
DIAGNOSIS_NO,
DIAGNOSIS_DESC,
DIAGNOSIS_CODE_SYSTEM_ID
)
SELECT
encounter_id AS ENCOUNTER_ID,
hospital_soid AS HOSPITAL_SOID,
CAST(diagnosis_no AS VARCHAR(64)) AS DIAGNOSIS_NO,
CAST(diagnosis_desc AS VARCHAR(128)) AS DIAGNOSIS_DESC,
diagnosis_code_system_id AS DIAGNOSIS_CODE_SYSTEM_ID
FROM
(
SELECT
de.encounter_id AS encounter_id,
de.hospital_soid AS hospital_soid,
dp.diagnosis_no AS diagnosis_no,
dp.diagnosis_desc AS diagnosis_desc,
dp.diagnosis_code_system_id AS diagnosis_code_system_id,
ROW_NUMBER() OVER (
PARTITION BY
de.encounter_id,
de.hospital_soid
ORDER BY
COALESCE(dp.seq_no,
     999999),
dp.diagnosis_date DESC,
dp.diagnosis_principal_id
) AS rn
FROM
ods_win60.diagnosis_encounter de
INNER JOIN
ods_win60.diagnosis_principal dp
ON
de.diagnosis_encounter_id = dp.diagnosis_encounter_id
WHERE
COALESCE(de.lake_del_flag,
     0) = 0
AND COALESCE(dp.lake_del_flag,
     0) = 0
AND dp.diagnosis_pri_sec_code = 432176
) dxr
WHERE
dxr.rn = 1;
CREATE INDEX
idx_tmp_x_enc_dx
ON
tmp.tmp_x_enc_dx (
ENCOUNTER_ID,
HOSPITAL_SOID
);
DROP TABLE
IF EXISTS tmp.tmp_x_enc_med;
CREATE TABLE
tmp.tmp_x_enc_med (
ENCOUNTER_ID NUMERIC,
HOSPITAL_SOID NUMERIC
);
INSERT INTO
tmp.tmp_x_enc_med (
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT DISTINCT
encounter_id AS ENCOUNTER_ID,
hospital_soid AS HOSPITAL_SOID
FROM
ods_win60.clinical_order
WHERE
COALESCE(lake_del_flag,
     0) = 0
AND cli_order_type_code IN (256194,
     256195,
     256196);
CREATE INDEX
idx_tmp_x_enc_med
ON
tmp.tmp_x_enc_med (
ENCOUNTER_ID,
HOSPITAL_SOID
);
DROP TABLE
IF EXISTS tmp.tmp_x_enc_eqc;
CREATE TABLE
tmp.tmp_x_enc_eqc (
ENCOUNTER_ID NUMERIC,
HOSPITAL_SOID NUMERIC
);
INSERT INTO
tmp.tmp_x_enc_eqc (
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT DISTINCT
encounter_id AS ENCOUNTER_ID,
hospital_soid AS HOSPITAL_SOID
FROM
ods_win60.emr_qc_bill
WHERE
COALESCE(lake_del_flag,
     0) = 0
AND COALESCE(canceled_flag,
     98176) = 98176;
CREATE INDEX
idx_tmp_x_enc_eqc
ON
tmp.tmp_x_enc_eqc (
ENCOUNTER_ID,
HOSPITAL_SOID
);
DROP TABLE
IF EXISTS tmp.tmp_outp_qctag_enc_01_base;
CREATE TABLE
tmp.tmp_outp_qctag_enc_01_base (
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
person_id VARCHAR(64),
full_name VARCHAR(128),
birth_date DATE,
gender_code VARCHAR(64),
gender_no VARCHAR(64),
gender_name VARCHAR(128),
record_at TIMESTAMP,
visit_at TIMESTAMP,
dept_id VARCHAR(64),
dept_no VARCHAR(32),
dept_name VARCHAR(64),
doctor_id VARCHAR(64),
doctor_no VARCHAR(64),
doctor_name VARCHAR(128),
emr_record_flag VARCHAR(8),
std_dx_flag VARCHAR(8),
primary_diag_no VARCHAR(64),
primary_diag_name VARCHAR(128),
outp_med_flag VARCHAR(8),
ntr_dept_flag VARCHAR(8),
ntr_op_complaint_flag VARCHAR(8),
current_status VARCHAR(64),
hosp_scope_soid VARCHAR(64),
hospital_soid VARCHAR(64),
sys_soid VARCHAR(64),
is_del SMALLINT,
created_at TIMESTAMP,
modified_at TIMESTAMP,
sys_data_source VARCHAR(32),
is_sync VARCHAR(8),
local_created_at TIMESTAMP,
local_modified_at TIMESTAMP,
source_table_created_at VARCHAR(64),
local_table_created_at VARCHAR(64),
ped_dept_flag VARCHAR(8),
ntr_emm_flag VARCHAR(8),
ntr_bca_flag VARCHAR(8),
chief_doc_flag VARCHAR(8),
deputy_chief_doc_flag VARCHAR(8),
attending_doc_flag VARCHAR(8),
outp_doc_flag VARCHAR(8),
outp_senior_doc_flag VARCHAR(8),
init_visit_flag VARCHAR(8),
revisit_flag VARCHAR(8),
emer_flag VARCHAR(8),
triage_flag VARCHAR(8),
triage_lv4_flag VARCHAR(8),
reg_person_ceshi_qty SMALLINT,
wait_duration_min NUMERIC(9,
    2),
scheduled_appointed_flag VARCHAR(8),
additional_number_flag VARCHAR(8),
endo_dept_flag VARCHAR(8)
);
INSERT INTO
tmp.tmp_outp_qctag_enc_01_base (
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
visit_at,
dept_id,
dept_no,
dept_name,
doctor_id,
doctor_no,
doctor_name,
emr_record_flag,
std_dx_flag,
primary_diag_no,
primary_diag_name,
outp_med_flag,
ntr_dept_flag,
ntr_op_complaint_flag,
current_status,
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
ped_dept_flag,
ntr_emm_flag,
ntr_bca_flag,
chief_doc_flag,
deputy_chief_doc_flag,
attending_doc_flag,
outp_doc_flag,
outp_senior_doc_flag,
init_visit_flag,
revisit_flag,
emer_flag,
triage_flag,
triage_lv4_flag,
reg_person_ceshi_qty,
wait_duration_min,
scheduled_appointed_flag,
additional_number_flag,
endo_dept_flag
)
SELECT
-- 就诊标识
CAST(oe.encounter_id AS VARCHAR(64)) AS encounter_id,
-- 就诊类型代码 97746：138138=门诊,
    138139=急诊,
    138140=体检,
    145235=住院,
    145236=家床,
    138141=其他
CAST(COALESCE(oe.encounter_type_code,
     138138) AS VARCHAR(64)) AS encounter_type_code,
-- 就诊类型编码：1=门诊,
    2=急诊,
    3=体检,
    4=住院,
    10=临床试验
CAST(COALESCE(NULLIF(enc_type.value_no,
     ''),
CASE CAST(oe.encounter_type_code AS VARCHAR) 
WHEN '138139' 
THEN '2' 
WHEN '138140' 
THEN '3' 
WHEN '145235' 
THEN '4' 
ELSE '1' 
END) AS VARCHAR(64)) AS encounter_type_no,
-- 就诊类型名称
CAST(COALESCE(NULLIF(enc_type.value_desc,
     ''),
     NULLIF(oe.encounter_type_des,
     ''),
CASE CAST(oe.encounter_type_code AS VARCHAR) 
WHEN '138139' 
THEN '急诊' 
WHEN '138140' 
THEN '体检' 
WHEN '145235' 
THEN '住院' 
WHEN '145236' 
THEN '家床' 
WHEN '138141' 
THEN '其他' 
ELSE '门诊' 
END) AS VARCHAR(128)) AS encounter_type_name,
-- 个人信息标识，关联PERSON表
CAST(oe.person_id AS VARCHAR(64)) AS person_id,
-- 姓名
CAST(COALESCE(NULLIF(oe.patient_name,
     ''),
     NULLIF(rec.full_name,
     '')) AS VARCHAR(128)) AS full_name,
-- 出生日期
rec.birth_date AS birth_date,
-- 性别代码 12535：50601=未知,
    50602=男,
    50603=女,
    50604=未说明
CAST(rec.gender_code AS VARCHAR(64)) AS gender_code,
-- 性别编码：0=未知,
    1=男,
    2=女,
    9=未说明
CASE CAST(rec.gender_code AS VARCHAR) 
WHEN '50602' 
THEN '1' 
WHEN '50603' 
THEN '2' 
WHEN '50601' 
THEN '0' 
WHEN '50604' 
THEN '9' 
END AS gender_no,
-- 性别名称
CAST(COALESCE(NULLIF(rec.gender_des,
     ''),
CASE CAST(rec.gender_code AS VARCHAR) 
WHEN '50602' 
THEN '男' 
WHEN '50603' 
THEN '女' 
WHEN '50601' 
THEN '未知的性别' 
WHEN '50604' 
THEN '未说明的性别' 
END) AS VARCHAR(128)) AS gender_name,
-- 记录时间
COALESCE(oe.created_at,
     oe.modified_at,
     oe.lake_modified_at) AS record_at,
-- 就诊时间
COALESCE(oe.visited_at,
     oe.first_visited_at,
     oe.scheduled_at) AS visit_at,
-- 科室标识，关联DICT_DEPT
CAST(COALESCE(oe.visited_dept_id,
     oe.enc_dept_id,
     oe.first_visited_dept_id) AS VARCHAR(64)) AS dept_id,
-- 科室编码，关联DICT_DEPT
CAST(COALESCE(NULLIF(oe.visited_dept_no,
     ''),
     NULLIF(oe.enc_dept_no,
     ''),
     NULLIF(oe.first_visited_dept_no,
     '')) AS VARCHAR(32)) AS dept_no,
-- 科室名称
CAST(COALESCE(NULLIF(oe.visited_dept_name,
     ''),
     NULLIF(oe.enc_dept_name,
     ''),
     NULLIF(oe.first_visited_dept_name,
     '')) AS VARCHAR(64)) AS dept_name,
-- 医生标识，关联DICT_EMPLOYEE
CAST(COALESCE(oe.visited_doctor_id,
     oe.first_visited_doctor_id,
     oe.scheduled_doctor_id) AS VARCHAR(64)) AS doctor_id,
-- 医生工号，关联DICT_EMPLOYEE
CAST(COALESCE(NULLIF(oe.visited_doctor_no,
     ''),
     NULLIF(oe.first_visited_doctor_no,
     ''),
     NULLIF(oe.scheduled_doctor_no,
     '')) AS VARCHAR(64)) AS doctor_no,
-- 医生姓名
CAST(COALESCE(NULLIF(oe.visited_doctor_name,
     ''),
     NULLIF(oe.first_visited_doctor_name,
     ''),
     NULLIF(oe.scheduled_doctor_name,
     '')) AS VARCHAR(128)) AS doctor_name,
-- 电子病历使用标志 98175=是,
    98176=否；门诊就诊使用电子病历系统书写病历
CASE 
WHEN eqc.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS emr_record_flag,
-- 标准诊断使用标志 98175=是,
    98176=否；诊断使用《疾病分类与代码国家临床版》标准编码
CASE 
WHEN dx.diagnosis_code_system_id = 494849 
THEN '98175' 
ELSE '98176' 
END AS std_dx_flag,
-- 主诊断编码，ICD-10编码
CAST(dx.diagnosis_no AS VARCHAR(64)) AS primary_diag_no,
-- 主诊断名称，ICD-10诊断名称
CAST(dx.diagnosis_desc AS VARCHAR(128)) AS primary_diag_name,
-- 门诊用药标志 98175=是,
    98176=否
CASE 
WHEN med.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS outp_med_flag,
-- 营养科门诊就诊活动标志(营养学专项) 98175=是,
    98176=否；源数据无营养科就诊记录
CAST('98176' AS VARCHAR(8)) AS ntr_dept_flag,
-- 营养科门诊就诊投诉标志(营养学专项) 98175=是,
    98176=否；源数据无投诉记录
CAST('98176' AS VARCHAR(8)) AS ntr_op_complaint_flag,
-- 当前记录状态：1=启用,
    2=停用
CASE 
WHEN COALESCE(oe.lake_del_flag,
     0) = 0 
AND COALESCE(oe.is_del,
     0) = 0 
THEN '1' 
ELSE '2' 
END AS current_status,
-- 医疗机构SOID，业务数据所属医疗机构
CAST(COALESCE(org.id,
     CAST(oe.hospital_soid AS VARCHAR),
     '1') AS VARCHAR(64)) AS hosp_scope_soid,
-- 医院SOID，业务数据所属院区或医疗机构
CAST(COALESCE(hos.id,
     org.id,
     CAST(oe.hospital_soid AS VARCHAR)) AS VARCHAR(64)) AS hospital_soid,
-- 系统SOID
CAST('WIN60' AS VARCHAR(64)) AS sys_soid,
-- 逻辑删除
CAST(COALESCE(oe.lake_del_flag,
     oe.is_del,
     0) AS SMALLINT) AS is_del,
-- 创建日期时间
oe.created_at AS created_at,
-- 最后修改日期时间
COALESCE(oe.modified_at,
     Clock_Timestamp()) AS modified_at,
-- 系统数据来源
CAST('WIN60' AS VARCHAR(32)) AS sys_data_source,
-- 同步标志
CAST('0' AS VARCHAR(8)) AS is_sync,
-- 本地创建时间
oe.created_at AS local_created_at,
-- 本地修改时间
oe.modified_at AS local_modified_at,
-- 主源表lake_modified_at
CAST(oe.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
-- 主源表created_at
CAST(oe.created_at AS VARCHAR(64)) AS local_table_created_at,
-- 儿科标志 98175=是,
    98176=否
CASE 
WHEN COALESCE(NULLIF(oe.visited_dept_name,
     ''),
     NULLIF(oe.enc_dept_name,
     ''),
     NULLIF(oe.first_visited_dept_name,
     '')) LIKE '%儿科%' 
OR COALESCE(NULLIF(oe.visited_dept_name,
     ''),
     NULLIF(oe.enc_dept_name,
     ''),
     NULLIF(oe.first_visited_dept_name,
     '')) LIKE '%小儿%' 
OR COALESCE(NULLIF(oe.visited_dept_name,
     ''),
     NULLIF(oe.enc_dept_name,
     ''),
     NULLIF(oe.first_visited_dept_name,
     '')) LIKE '%儿童%' 
THEN '98175' 
ELSE '98176' 
END AS ped_dept_flag,
-- 营养科门诊完成能量代谢测定标志 98175=是,
    98176=否；源数据无营养科业务记录
CAST('98176' AS VARCHAR(8)) AS ntr_emm_flag,
-- 营养科门诊完成人体成分分析标志 98175=是,
    98176=否；源数据无营养科业务记录
CAST('98176' AS VARCHAR(8)) AS ntr_bca_flag,
-- 主任医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
CAST('98176' AS VARCHAR(8)) AS chief_doc_flag,
-- 副主任医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
CAST('98176' AS VARCHAR(8)) AS deputy_chief_doc_flag,
-- 主治医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
CAST('98176' AS VARCHAR(8)) AS attending_doc_flag,
-- 门诊医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
CAST('98176' AS VARCHAR(8)) AS outp_doc_flag,
-- 门诊副高及以上医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
CAST('98176' AS VARCHAR(8)) AS outp_senior_doc_flag,
-- 初诊标志 98175=是,
    98176=否
CASE 
WHEN oe.init_visit_flag = 138126 
THEN '98175' 
ELSE '98176' 
END AS init_visit_flag,
-- 复诊标志 98175=是,
    98176=否
CASE 
WHEN oe.init_visit_flag = 138127 
THEN '98175' 
ELSE '98176' 
END AS revisit_flag,
-- 急诊标志 98175=是,
    98176=否
CASE 
WHEN oe.encounter_type_code = 138139 
THEN '98175' 
ELSE '98176' 
END AS emer_flag,
-- 分诊分级标志 98175=是,
    98176=否；triage表无数据，统一输出否
CAST('98176' AS VARCHAR(8)) AS triage_flag,
-- 急诊Ⅳ级患者标志 98175=是,
    98176=否；triage表无数据，统一输出否
CAST('98176' AS VARCHAR(8)) AS triage_lv4_flag,
-- 门急诊人次含退号
CAST(1 AS SMALLINT) AS reg_person_ceshi_qty,
-- 就诊等待时长(分钟)
CASE 
WHEN COALESCE(oe.visited_at,
     oe.first_visited_at) IS NOT NULL 
AND COALESCE(reg.registered_at,
     oe.created_at) IS NOT NULL 
THEN CAST(GREATEST(0,
     EXTRACT(EPOCH 
FROM (COALESCE(oe.visited_at,
     oe.first_visited_at) - COALESCE(reg.registered_at,
     oe.created_at))) / 60) AS NUMERIC(9,
    2)) 
END AS wait_duration_min,
-- 预约就诊标志 98175=是,
    98176=否
CASE 
WHEN app.encounter_id IS NOT NULL 
OR COALESCE(oe.scheduled_appointed_flag,
     0) NOT IN (0,
     98176) 
THEN '98175' 
ELSE '98176' 
END AS scheduled_appointed_flag,
-- 加号就诊标志 98175=是,
    98176=否
CASE 
WHEN COALESCE(oe.additional_number_flag,
     0) NOT IN (0,
     98176) 
THEN '98175' 
ELSE '98176' 
END AS additional_number_flag,
-- 内分泌科标志 98175=是,
    98176=否
CASE 
WHEN COALESCE(NULLIF(oe.visited_dept_name,
     ''),
     NULLIF(oe.enc_dept_name,
     ''),
     NULLIF(oe.first_visited_dept_name,
     '')) LIKE '%内分泌%' 
THEN '98175' 
ELSE '98176' 
END AS endo_dept_flag
FROM
tmp.tmp_outp_qctag_enc_main m
INNER JOIN
ods_win60.outpatient_encounter oe
ON
m.ENCOUNTER_ID_SRC = oe.encounter_id
AND m.HOSPITAL_SOID_SRC = oe.hospital_soid
LEFT JOIN
ods_win60.register reg
ON
oe.encounter_id = reg.encounter_id
AND oe.hospital_soid = reg.hospital_soid
LEFT JOIN
ods_win60.outpatient_record rec
ON
oe.encounter_id = rec.encounter_id
AND oe.hospital_soid = rec.hospital_soid
LEFT JOIN
tmp.tmp_x_enc_app app
ON
oe.encounter_id = app.ENCOUNTER_ID
AND oe.hospital_soid = app.HOSPITAL_SOID
LEFT JOIN
tmp.tmp_x_enc_dx dx
ON
oe.encounter_id = dx.ENCOUNTER_ID
AND oe.hospital_soid = dx.HOSPITAL_SOID
LEFT JOIN
tmp.tmp_x_enc_med med
ON
oe.encounter_id = med.ENCOUNTER_ID
AND oe.hospital_soid = med.HOSPITAL_SOID
LEFT JOIN
tmp.tmp_x_enc_eqc eqc
ON
oe.encounter_id = eqc.ENCOUNTER_ID
AND oe.hospital_soid = eqc.HOSPITAL_SOID
LEFT JOIN
public.value_set enc_type
ON
CAST(oe.encounter_type_code AS VARCHAR) = enc_type.value_id
AND COALESCE(enc_type.is_del,
     0) = 0
LEFT JOIN
public.basedata_organization org
ON
CAST(oe.hospital_soid AS VARCHAR) = org.code
AND COALESCE(org.is_del,
     '0') = '0'
LEFT JOIN
public.basedata_organization hos
ON
CAST(oe.hospital_area_id AS VARCHAR) = hos.code
AND COALESCE(hos.is_del,
     '0') = '0'
;
CREATE INDEX
idx_tmp_outp_qctag_enc_01_base
ON
tmp.tmp_outp_qctag_enc_01_base (
encounter_id,
hosp_scope_soid,
sys_soid
);
DROP TABLE
IF EXISTS tmp.tmp_outp_qctag_enc_99_final;
CREATE TABLE
tmp.tmp_outp_qctag_enc_99_final (
encounter_id VARCHAR(64),
encounter_type_code VARCHAR(64),
encounter_type_no VARCHAR(64),
encounter_type_name VARCHAR(128),
person_id VARCHAR(64),
full_name VARCHAR(128),
birth_date DATE,
gender_code VARCHAR(64),
gender_no VARCHAR(64),
gender_name VARCHAR(128),
record_at TIMESTAMP,
visit_at TIMESTAMP,
dept_id VARCHAR(64),
dept_no VARCHAR(32),
dept_name VARCHAR(64),
doctor_id VARCHAR(64),
doctor_no VARCHAR(64),
doctor_name VARCHAR(128),
emr_record_flag VARCHAR(8),
std_dx_flag VARCHAR(8),
primary_diag_no VARCHAR(64),
primary_diag_name VARCHAR(128),
outp_med_flag VARCHAR(8),
ntr_dept_flag VARCHAR(8),
ntr_op_complaint_flag VARCHAR(8),
current_status VARCHAR(64),
hosp_scope_soid VARCHAR(64),
hospital_soid VARCHAR(64),
sys_soid VARCHAR(64),
is_del SMALLINT,
created_at TIMESTAMP,
modified_at TIMESTAMP,
sys_data_source VARCHAR(32),
is_sync VARCHAR(8),
local_created_at TIMESTAMP,
local_modified_at TIMESTAMP,
source_table_created_at VARCHAR(64),
local_table_created_at VARCHAR(64),
ped_dept_flag VARCHAR(8),
ntr_emm_flag VARCHAR(8),
ntr_bca_flag VARCHAR(8),
chief_doc_flag VARCHAR(8),
deputy_chief_doc_flag VARCHAR(8),
attending_doc_flag VARCHAR(8),
outp_doc_flag VARCHAR(8),
outp_senior_doc_flag VARCHAR(8),
init_visit_flag VARCHAR(8),
revisit_flag VARCHAR(8),
emer_flag VARCHAR(8),
triage_flag VARCHAR(8),
triage_lv4_flag VARCHAR(8),
reg_person_ceshi_qty SMALLINT,
wait_duration_min NUMERIC(9,
    2),
scheduled_appointed_flag VARCHAR(8),
additional_number_flag VARCHAR(8),
endo_dept_flag VARCHAR(8)
);
INSERT INTO
tmp.tmp_outp_qctag_enc_99_final (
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
visit_at,
dept_id,
dept_no,
dept_name,
doctor_id,
doctor_no,
doctor_name,
emr_record_flag,
std_dx_flag,
primary_diag_no,
primary_diag_name,
outp_med_flag,
ntr_dept_flag,
ntr_op_complaint_flag,
current_status,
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
ped_dept_flag,
ntr_emm_flag,
ntr_bca_flag,
chief_doc_flag,
deputy_chief_doc_flag,
attending_doc_flag,
outp_doc_flag,
outp_senior_doc_flag,
init_visit_flag,
revisit_flag,
emer_flag,
triage_flag,
triage_lv4_flag,
reg_person_ceshi_qty,
wait_duration_min,
scheduled_appointed_flag,
additional_number_flag,
endo_dept_flag
)
SELECT
-- 就诊标识
b.encounter_id AS encounter_id,
-- 就诊类型代码 97746：138138=门诊,
    138139=急诊,
    138140=体检,
    145235=住院,
    145236=家床,
    138141=其他
b.encounter_type_code AS encounter_type_code,
-- 就诊类型编码：1=门诊,
    2=急诊,
    3=体检,
    4=住院,
    10=临床试验
b.encounter_type_no AS encounter_type_no,
-- 就诊类型名称
b.encounter_type_name AS encounter_type_name,
-- 个人信息标识，关联PERSON表
b.person_id AS person_id,
-- 姓名
b.full_name AS full_name,
-- 出生日期
b.birth_date AS birth_date,
-- 性别代码 12535：50601=未知,
    50602=男,
    50603=女,
    50604=未说明
b.gender_code AS gender_code,
-- 性别编码：0=未知,
    1=男,
    2=女,
    9=未说明
b.gender_no AS gender_no,
-- 性别名称
b.gender_name AS gender_name,
-- 记录时间
b.record_at AS record_at,
-- 就诊时间
b.visit_at AS visit_at,
-- 科室标识，关联DICT_DEPT
b.dept_id AS dept_id,
-- 科室编码，关联DICT_DEPT
b.dept_no AS dept_no,
-- 科室名称
b.dept_name AS dept_name,
-- 医生标识，关联DICT_EMPLOYEE
b.doctor_id AS doctor_id,
-- 医生工号，关联DICT_EMPLOYEE
b.doctor_no AS doctor_no,
-- 医生姓名
b.doctor_name AS doctor_name,
-- 电子病历使用标志 98175=是,
    98176=否；门诊就诊使用电子病历系统书写病历
b.emr_record_flag AS emr_record_flag,
-- 标准诊断使用标志 98175=是,
    98176=否；诊断使用《疾病分类与代码国家临床版》标准编码
b.std_dx_flag AS std_dx_flag,
-- 主诊断编码，ICD-10编码
b.primary_diag_no AS primary_diag_no,
-- 主诊断名称，ICD-10诊断名称
b.primary_diag_name AS primary_diag_name,
-- 门诊用药标志 98175=是,
    98176=否
b.outp_med_flag AS outp_med_flag,
-- 营养科门诊就诊活动标志(营养学专项) 98175=是,
    98176=否；源数据无营养科就诊记录
b.ntr_dept_flag AS ntr_dept_flag,
-- 营养科门诊就诊投诉标志(营养学专项) 98175=是,
    98176=否；源数据无投诉记录
b.ntr_op_complaint_flag AS ntr_op_complaint_flag,
-- 当前记录状态：1=启用,
    2=停用
b.current_status AS current_status,
-- 医疗机构SOID，业务数据所属医疗机构
b.hosp_scope_soid AS hosp_scope_soid,
-- 医院SOID，业务数据所属院区或医疗机构
b.hospital_soid AS hospital_soid,
-- 系统SOID
b.sys_soid AS sys_soid,
-- 逻辑删除
b.is_del AS is_del,
-- 创建日期时间
b.created_at AS created_at,
-- 最后修改日期时间
b.modified_at AS modified_at,
-- 系统数据来源
b.sys_data_source AS sys_data_source,
-- 同步标志
b.is_sync AS is_sync,
-- 本地创建时间
b.local_created_at AS local_created_at,
-- 本地修改时间
b.local_modified_at AS local_modified_at,
-- 主源表lake_modified_at
b.source_table_created_at AS source_table_created_at,
-- 主源表created_at
b.local_table_created_at AS local_table_created_at,
-- 儿科标志 98175=是,
    98176=否
b.ped_dept_flag AS ped_dept_flag,
-- 营养科门诊完成能量代谢测定标志 98175=是,
    98176=否；源数据无营养科业务记录
b.ntr_emm_flag AS ntr_emm_flag,
-- 营养科门诊完成人体成分分析标志 98175=是,
    98176=否；源数据无营养科业务记录
b.ntr_bca_flag AS ntr_bca_flag,
-- 主任医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
b.chief_doc_flag AS chief_doc_flag,
-- 副主任医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
b.deputy_chief_doc_flag AS deputy_chief_doc_flag,
-- 主治医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
b.attending_doc_flag AS attending_doc_flag,
-- 门诊医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
b.outp_doc_flag AS outp_doc_flag,
-- 门诊副高及以上医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
b.outp_senior_doc_flag AS outp_senior_doc_flag,
-- 初诊标志 98175=是,
    98176=否
b.init_visit_flag AS init_visit_flag,
-- 复诊标志 98175=是,
    98176=否
b.revisit_flag AS revisit_flag,
-- 急诊标志 98175=是,
    98176=否
b.emer_flag AS emer_flag,
-- 分诊分级标志 98175=是,
    98176=否；triage表无数据，统一输出否
b.triage_flag AS triage_flag,
-- 急诊Ⅳ级患者标志 98175=是,
    98176=否；triage表无数据，统一输出否
b.triage_lv4_flag AS triage_lv4_flag,
-- 门急诊人次含退号
b.reg_person_ceshi_qty AS reg_person_ceshi_qty,
-- 就诊等待时长(分钟)
b.wait_duration_min AS wait_duration_min,
-- 预约就诊标志 98175=是,
    98176=否
b.scheduled_appointed_flag AS scheduled_appointed_flag,
-- 加号就诊标志 98175=是,
    98176=否
b.additional_number_flag AS additional_number_flag,
-- 内分泌科标志 98175=是,
    98176=否
b.endo_dept_flag AS endo_dept_flag
FROM
tmp.tmp_outp_qctag_enc_01_base b;
CREATE INDEX
idx_tmp_outp_qctag_enc_99_final
ON
tmp.tmp_outp_qctag_enc_99_final (
encounter_id,
hosp_scope_soid,
sys_soid
);
DELETE 
FROM
public.OUTP_QCTAG_ENC t
USING
tmp.tmp_outp_qctag_enc_99_final f
WHERE
t.encounter_id = f.encounter_id
AND t.hosp_scope_soid = f.hosp_scope_soid
AND t.sys_soid = f.sys_soid;
INSERT INTO
public.OUTP_QCTAG_ENC (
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
visit_at,
dept_id,
dept_no,
dept_name,
doctor_id,
doctor_no,
doctor_name,
emr_record_flag,
std_dx_flag,
primary_diag_no,
primary_diag_name,
outp_med_flag,
ntr_dept_flag,
ntr_op_complaint_flag,
current_status,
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
ped_dept_flag,
ntr_emm_flag,
ntr_bca_flag,
chief_doc_flag,
deputy_chief_doc_flag,
attending_doc_flag,
outp_doc_flag,
outp_senior_doc_flag,
init_visit_flag,
revisit_flag,
emer_flag,
triage_flag,
triage_lv4_flag,
reg_person_ceshi_qty,
wait_duration_min,
scheduled_appointed_flag,
additional_number_flag,
endo_dept_flag
)
SELECT
-- 就诊标识
f.encounter_id AS encounter_id,
-- 就诊类型代码 97746：138138=门诊,
    138139=急诊,
    138140=体检,
    145235=住院,
    145236=家床,
    138141=其他
f.encounter_type_code AS encounter_type_code,
-- 就诊类型编码：1=门诊,
    2=急诊,
    3=体检,
    4=住院,
    10=临床试验
f.encounter_type_no AS encounter_type_no,
-- 就诊类型名称
f.encounter_type_name AS encounter_type_name,
-- 个人信息标识，关联PERSON表
f.person_id AS person_id,
-- 姓名
f.full_name AS full_name,
-- 出生日期
f.birth_date AS birth_date,
-- 性别代码 12535：50601=未知,
    50602=男,
    50603=女,
    50604=未说明
f.gender_code AS gender_code,
-- 性别编码：0=未知,
    1=男,
    2=女,
    9=未说明
f.gender_no AS gender_no,
-- 性别名称
f.gender_name AS gender_name,
-- 记录时间
f.record_at AS record_at,
-- 就诊时间
f.visit_at AS visit_at,
-- 科室标识，关联DICT_DEPT
f.dept_id AS dept_id,
-- 科室编码，关联DICT_DEPT
f.dept_no AS dept_no,
-- 科室名称
f.dept_name AS dept_name,
-- 医生标识，关联DICT_EMPLOYEE
f.doctor_id AS doctor_id,
-- 医生工号，关联DICT_EMPLOYEE
f.doctor_no AS doctor_no,
-- 医生姓名
f.doctor_name AS doctor_name,
-- 电子病历使用标志 98175=是,
    98176=否；门诊就诊使用电子病历系统书写病历
f.emr_record_flag AS emr_record_flag,
-- 标准诊断使用标志 98175=是,
    98176=否；诊断使用《疾病分类与代码国家临床版》标准编码
f.std_dx_flag AS std_dx_flag,
-- 主诊断编码，ICD-10编码
f.primary_diag_no AS primary_diag_no,
-- 主诊断名称，ICD-10诊断名称
f.primary_diag_name AS primary_diag_name,
-- 门诊用药标志 98175=是,
    98176=否
f.outp_med_flag AS outp_med_flag,
-- 营养科门诊就诊活动标志(营养学专项) 98175=是,
    98176=否；源数据无营养科就诊记录
f.ntr_dept_flag AS ntr_dept_flag,
-- 营养科门诊就诊投诉标志(营养学专项) 98175=是,
    98176=否；源数据无投诉记录
f.ntr_op_complaint_flag AS ntr_op_complaint_flag,
-- 当前记录状态：1=启用,
    2=停用
f.current_status AS current_status,
-- 医疗机构SOID，业务数据所属医疗机构
f.hosp_scope_soid AS hosp_scope_soid,
-- 医院SOID，业务数据所属院区或医疗机构
f.hospital_soid AS hospital_soid,
-- 系统SOID
f.sys_soid AS sys_soid,
-- 逻辑删除
f.is_del AS is_del,
-- 创建日期时间
f.created_at AS created_at,
-- 最后修改日期时间
f.modified_at AS modified_at,
-- 系统数据来源
f.sys_data_source AS sys_data_source,
-- 同步标志
f.is_sync AS is_sync,
-- 本地创建时间
f.local_created_at AS local_created_at,
-- 本地修改时间
f.local_modified_at AS local_modified_at,
-- 主源表lake_modified_at
f.source_table_created_at AS source_table_created_at,
-- 主源表created_at
f.local_table_created_at AS local_table_created_at,
-- 儿科标志 98175=是,
    98176=否
f.ped_dept_flag AS ped_dept_flag,
-- 营养科门诊完成能量代谢测定标志 98175=是,
    98176=否；源数据无营养科业务记录
f.ntr_emm_flag AS ntr_emm_flag,
-- 营养科门诊完成人体成分分析标志 98175=是,
    98176=否；源数据无营养科业务记录
f.ntr_bca_flag AS ntr_bca_flag,
-- 主任医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
f.chief_doc_flag AS chief_doc_flag,
-- 副主任医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
f.deputy_chief_doc_flag AS deputy_chief_doc_flag,
-- 主治医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
f.attending_doc_flag AS attending_doc_flag,
-- 门诊医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
f.outp_doc_flag AS outp_doc_flag,
-- 门诊副高及以上医师标志 98175=是,
    98176=否；源系统无可用职称明细，统一输出否
f.outp_senior_doc_flag AS outp_senior_doc_flag,
-- 初诊标志 98175=是,
    98176=否
f.init_visit_flag AS init_visit_flag,
-- 复诊标志 98175=是,
    98176=否
f.revisit_flag AS revisit_flag,
-- 急诊标志 98175=是,
    98176=否
f.emer_flag AS emer_flag,
-- 分诊分级标志 98175=是,
    98176=否；triage表无数据，统一输出否
f.triage_flag AS triage_flag,
-- 急诊Ⅳ级患者标志 98175=是,
    98176=否；triage表无数据，统一输出否
f.triage_lv4_flag AS triage_lv4_flag,
-- 门急诊人次含退号
f.reg_person_ceshi_qty AS reg_person_ceshi_qty,
-- 就诊等待时长(分钟)
f.wait_duration_min AS wait_duration_min,
-- 预约就诊标志 98175=是,
    98176=否
f.scheduled_appointed_flag AS scheduled_appointed_flag,
-- 加号就诊标志 98175=是,
    98176=否
f.additional_number_flag AS additional_number_flag,
-- 内分泌科标志 98175=是,
    98176=否
f.endo_dept_flag AS endo_dept_flag
FROM
tmp.tmp_outp_qctag_enc_99_final f;
```

