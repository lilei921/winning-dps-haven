# 作业: 重症医学专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job498763080227350531 - ICU_QCTAG_TRANS_60)

目标表：PUBLIC.ICU_QCTAG_TRANS


```sql
-- ============================================================
-- ICU_QCTAG_TRANS 重症医学专业 HDW 抽取脚本
-- 目标表: public.ICU_QCTAG_TRANS
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 严格按桌面《01 质量指标核查协作.xlsx》重症医学 ODS_SQL 列实现（R52 出区、R51 48h重返、R48 非计划转入）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_00_enc;
CREATE TABLE tmp.tmp_icu_qctag_trans_00_enc
(
ENCOUNTER_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_trans_00_enc
(
ENCOUNTER_ID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
HOSPITAL_SOID,
HOSP_SCOPE_SOID
)
SELECT
ie.encounter_id AS ENCOUNTER_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID_TEXT,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_icu_qctag_trans_00_enc_key ON tmp.tmp_icu_qctag_trans_00_enc(ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_main;
CREATE TABLE tmp.tmp_icu_qctag_trans_main
(
ICU_TRANS_ID varchar(64),
BED_TRACE_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_icu_qctag_trans_main
(
ICU_TRANS_ID,
BED_TRACE_ID,
ENCOUNTER_ID_TEXT,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(bt.inpat_bed_trace_id AS VARCHAR) AS ICU_TRANS_ID,
bt.inpat_bed_trace_id AS BED_TRACE_ID,
e.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
e.HOSPITAL_SOID AS HOSPITAL_SOID,
e.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpat_bed_trace bt
INNER JOIN ods_win60.inpatient_encounter ie
ON bt.encounter_id = ie.encounter_id
INNER JOIN ods_win60.organization org
ON bt.dept_id = org.org_id
AND org.is_del = 0
INNER JOIN tmp.tmp_icu_qctag_trans_00_enc e
ON e.ENCOUNTER_ID = ie.encounter_id
WHERE
(
bt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR org.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
AND ie.is_del = 0
AND (org.org_name LIKE '%重症%' 
OR org.org_name LIKE '%ICU%')
AND bt.end_at IS NOT NULL
;
CREATE INDEX idx_tmp_icu_qctag_trans_main_key ON tmp.tmp_icu_qctag_trans_main(ICU_TRANS_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_01_rank;
CREATE TABLE tmp.tmp_icu_qctag_trans_01_rank
(
ICU_TRANS_ID varchar(64),
BED_TRACE_ID numeric(19,
     0),
ENCOUNTER_ID_TEXT varchar(64),
WARD_ID varchar(64),
WARD_NAME varchar(128),
START_AT timestamp,
END_AT timestamp,
RN numeric(19,
     0)
);
INSERT INTO tmp.tmp_icu_qctag_trans_01_rank
(
ICU_TRANS_ID,
BED_TRACE_ID,
ENCOUNTER_ID_TEXT,
WARD_ID,
WARD_NAME,
START_AT,
END_AT,
RN
)
SELECT
CAST(bt.inpat_bed_trace_id AS VARCHAR) AS ICU_TRANS_ID,
bt.inpat_bed_trace_id AS BED_TRACE_ID,
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
CAST(bt.ward_id AS VARCHAR) AS WARD_ID,
org.org_name AS WARD_NAME,
bt.start_at AS START_AT,
bt.end_at AS END_AT,
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID_TEXT 
ORDER BY bt.start_at) AS RN
FROM tmp.tmp_icu_qctag_trans_main m
INNER JOIN ods_win60.inpat_bed_trace bt
ON bt.inpat_bed_trace_id = m.BED_TRACE_ID
INNER JOIN ods_win60.organization org
ON bt.dept_id = org.org_id
AND org.is_del = 0
;
CREATE INDEX idx_tmp_icu_qctag_trans_01_key ON tmp.tmp_icu_qctag_trans_01_rank(ICU_TRANS_ID,
     ENCOUNTER_ID_TEXT,
     RN);
-- R48 非计划转入 ICU：按工作簿最新 ODS_SQL 双路径判定
--   路径1：重症系统标识 un_plan_trans_in_dict = '1'（依赖临床录入）
--   路径2：实际离室去向去 ICU（anaes_rec.leaveto = '3'）且术前拟离室去向不是 ICU
--          （op.design_leave_to 不含 ICU）=> 术中/术后才决定转入 ICU
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_02_unplan;
CREATE TABLE tmp.tmp_icu_qctag_trans_02_unplan
(
ENCOUNTER_ID_TEXT varchar(64),
UNPLAN_ICU_FLAG varchar(8),
IS_SURGERY_FLAG varchar(8)
);
INSERT INTO tmp.tmp_icu_qctag_trans_02_unplan
(
ENCOUNTER_ID_TEXT,
UNPLAN_ICU_FLAG,
IS_SURGERY_FLAG
)
SELECT
m.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID_TEXT,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(info.un_plan_trans_in_dict,
     '0') = '1' 
THEN 1 
ELSE 0 
END) = 1
OR MAX(
CASE 
WHEN op.state IN ('05',
     '06')
AND ar.leaveto = '3'
AND COALESCE(op.design_leave_to,
     '') NOT LIKE '%ICU%'
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS UNPLAN_ICU_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN op.state IN ('05',
     '06') 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176' 
END AS IS_SURGERY_FLAG
FROM tmp.tmp_icu_qctag_trans_main m
LEFT JOIN ods_wn_icu.icis_busi_inpatient inpat
ON inpat.his_inpatient_id = m.ENCOUNTER_ID_TEXT
LEFT JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN ods_wn_sm.th_busi_operation_info op
ON op.inhospitalno = m.ENCOUNTER_ID_TEXT
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
ON ar.regoptid = op.regoptid
WHERE
op.state IN ('05',
     '06')
OR op.state IS NULL
GROUP BY
m.ENCOUNTER_ID_TEXT
;
CREATE INDEX idx_tmp_icu_qctag_trans_02_key ON tmp.tmp_icu_qctag_trans_02_unplan(ENCOUNTER_ID_TEXT);
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_99_final;
CREATE TABLE tmp.tmp_icu_qctag_trans_99_final
(
ICU_TRANS_ID varchar(64),
ICU_PATIENT_ID varchar(64),
PERSON_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
ICU_TRANSFER_AT timestamp,
TRANS_TYPE_NO varchar(64),
ORIGIN_DEPT_ID varchar(64),
ORIGIN_DEPT_NO varchar(32),
ORIGIN_DEPT_NAME varchar(64),
ORIGIN_WARD_ID varchar(64),
ORIGIN_WARD_NO varchar(32),
ORIGIN_WARD_NAME varchar(64),
DESTINATION_DEPT_ID varchar(64),
DESTINATION_DEPT_NO varchar(32),
DESTINATION_DEPT_NAME varchar(64),
DESTINATION_WARD_ID varchar(64),
DESTINATION_WARD_NO varchar(32),
DESTINATION_WARD_NAME varchar(64),
DUTY_DOCTOR_BY varchar(64),
DUTY_DOCTOR_BY_NO varchar(64),
DUTY_DOCTOR_BY_NAME varchar(128),
TRANS_FLAG varchar(8),
IS_SURGERY_TRANS varchar(8),
UNPLANNED_ICU_FLAG varchar(8),
RETURN_48H_FLAG varchar(8),
CURRENT_STATUS varchar(64),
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
INSERT INTO tmp.tmp_icu_qctag_trans_99_final
(
ICU_TRANS_ID,
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
ICU_TRANSFER_AT,
TRANS_TYPE_NO,
ORIGIN_DEPT_ID,
ORIGIN_DEPT_NO,
ORIGIN_DEPT_NAME,
ORIGIN_WARD_ID,
ORIGIN_WARD_NO,
ORIGIN_WARD_NAME,
DESTINATION_DEPT_ID,
DESTINATION_DEPT_NO,
DESTINATION_DEPT_NAME,
DESTINATION_WARD_ID,
DESTINATION_WARD_NO,
DESTINATION_WARD_NAME,
DUTY_DOCTOR_BY,
DUTY_DOCTOR_BY_NO,
DUTY_DOCTOR_BY_NAME,
TRANS_FLAG,
IS_SURGERY_TRANS,
UNPLANNED_ICU_FLAG,
RETURN_48H_FLAG,
CURRENT_STATUS,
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
r.ICU_TRANS_ID AS ICU_TRANS_ID,
inpat.inpatient_id AS ICU_PATIENT_ID,
inpat.patient_id AS PERSON_ID,
r.ENCOUNTER_ID_TEXT AS ENCOUNTER_ID,
e.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
et_vs.value_no AS ENCOUNTER_TYPE_NO,
et_vs.value_desc AS ENCOUNTER_TYPE_NAME,
r.END_AT AS ICU_TRANSFER_AT,
CAST(info.icu_leave_to_dict AS VARCHAR) AS TRANS_TYPE_NO,
CAST(info.current_dept_code AS VARCHAR) AS ORIGIN_DEPT_ID,
CAST(info.current_dept_code AS VARCHAR) AS ORIGIN_DEPT_NO,
info.current_dept_name AS ORIGIN_DEPT_NAME,
r.WARD_ID AS ORIGIN_WARD_ID,
r.WARD_ID AS ORIGIN_WARD_NO,
r.WARD_NAME AS ORIGIN_WARD_NAME,
COALESCE(next_rank.WARD_ID,
     '') AS DESTINATION_DEPT_ID,
COALESCE(next_rank.WARD_ID,
     '') AS DESTINATION_DEPT_NO,
COALESCE(next_rank.WARD_NAME,
     '') AS DESTINATION_DEPT_NAME,
COALESCE(next_rank.WARD_ID,
     '') AS DESTINATION_WARD_ID,
COALESCE(next_rank.WARD_ID,
     '') AS DESTINATION_WARD_NO,
COALESCE(next_rank.WARD_NAME,
     '') AS DESTINATION_WARD_NAME,
CAST(info.icu_attending_doc_code AS VARCHAR) AS DUTY_DOCTOR_BY,
CAST(info.icu_attending_doc_code AS VARCHAR) AS DUTY_DOCTOR_BY_NO,
info.icu_attending_doc_name AS DUTY_DOCTOR_BY_NAME,
'98175' AS TRANS_FLAG,
CASE 
WHEN COALESCE(u2.IS_SURGERY_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS IS_SURGERY_TRANS,
COALESCE(u2.UNPLAN_ICU_FLAG,
     '98176') AS UNPLANNED_ICU_FLAG,
CASE 
WHEN next_rank.START_AT IS NOT NULL
AND ROUND((EXTRACT(EPOCH 
FROM (next_rank.START_AT - r.END_AT)) / 3600.0)::numeric,
     2) <= 48
THEN '98175' 
ELSE '98176' 
END AS RETURN_48H_FLAG,
'2' AS CURRENT_STATUS,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
0 AS IS_DEL,
r.START_AT AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
r.START_AT AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(bt.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(clock_timestamp(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_icu_qctag_trans_01_rank r
INNER JOIN tmp.tmp_icu_qctag_trans_main m
ON r.ICU_TRANS_ID = m.ICU_TRANS_ID
LEFT JOIN tmp.tmp_icu_qctag_trans_01_rank next_rank
ON r.ENCOUNTER_ID_TEXT = next_rank.ENCOUNTER_ID_TEXT
AND r.RN = next_rank.RN - 1
LEFT JOIN tmp.tmp_icu_qctag_trans_02_unplan u2
ON r.ENCOUNTER_ID_TEXT = u2.ENCOUNTER_ID_TEXT
LEFT JOIN tmp.tmp_icu_qctag_trans_00_enc e
ON e.ENCOUNTER_ID_TEXT = r.ENCOUNTER_ID_TEXT
LEFT JOIN ods_wn_icu.icis_busi_inpatient inpat
ON inpat.his_inpatient_id = r.ENCOUNTER_ID_TEXT
LEFT JOIN ods_wn_icu.icis_busi_icu_info info
ON info.inpatient_id = inpat.inpatient_id
LEFT JOIN ods_win60.inpat_bed_trace bt
ON bt.inpat_bed_trace_id = r.BED_TRACE_ID
LEFT JOIN public.value_set et_vs
ON CAST(e.ENCOUNTER_TYPE_CODE AS VARCHAR) = et_vs.value_id
;
CREATE INDEX idx_tmp_icu_qctag_trans_99_key ON tmp.tmp_icu_qctag_trans_99_final(ICU_TRANS_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.ICU_QCTAG_TRANS t
USING tmp.tmp_icu_qctag_trans_99_final f
WHERE
t.ICU_TRANS_ID = f.ICU_TRANS_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.ICU_QCTAG_TRANS
(
ICU_TRANS_ID,
ICU_PATIENT_ID,
PERSON_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
ICU_TRANSFER_AT,
TRANS_TYPE_NO,
ORIGIN_DEPT_ID,
ORIGIN_DEPT_NO,
ORIGIN_DEPT_NAME,
ORIGIN_WARD_ID,
ORIGIN_WARD_NO,
ORIGIN_WARD_NAME,
DESTINATION_DEPT_ID,
DESTINATION_DEPT_NO,
DESTINATION_DEPT_NAME,
DESTINATION_WARD_ID,
DESTINATION_WARD_NO,
DESTINATION_WARD_NAME,
DUTY_DOCTOR_BY,
DUTY_DOCTOR_BY_NO,
DUTY_DOCTOR_BY_NAME,
TRANS_FLAG,
IS_SURGERY_TRANS,
UNPLANNED_ICU_FLAG,
RETURN_48H_FLAG,
CURRENT_STATUS,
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
f.ICU_TRANS_ID AS ICU_TRANS_ID,
     -- ICU病人转区登记ID
f.ICU_PATIENT_ID AS ICU_PATIENT_ID,
     -- ICU病人入区登记ID
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.ICU_TRANSFER_AT AS ICU_TRANSFER_AT,
     -- 转区时间
f.TRANS_TYPE_NO AS TRANS_TYPE_NO,
     -- 转区类型
f.ORIGIN_DEPT_ID AS ORIGIN_DEPT_ID,
     -- 原科室代码
f.ORIGIN_DEPT_NO AS ORIGIN_DEPT_NO,
     -- 原科室编码
f.ORIGIN_DEPT_NAME AS ORIGIN_DEPT_NAME,
     -- 原科室名称
f.ORIGIN_WARD_ID AS ORIGIN_WARD_ID,
     -- 原病区代码
f.ORIGIN_WARD_NO AS ORIGIN_WARD_NO,
     -- 原病区编码
f.ORIGIN_WARD_NAME AS ORIGIN_WARD_NAME,
     -- 原病区名称
f.DESTINATION_DEPT_ID AS DESTINATION_DEPT_ID,
     -- 目标科室代码
f.DESTINATION_DEPT_NO AS DESTINATION_DEPT_NO,
     -- 目标科室编码
f.DESTINATION_DEPT_NAME AS DESTINATION_DEPT_NAME,
     -- 目标科室名称
f.DESTINATION_WARD_ID AS DESTINATION_WARD_ID,
     -- 目标病区代码
f.DESTINATION_WARD_NO AS DESTINATION_WARD_NO,
     -- 目标病区编码
f.DESTINATION_WARD_NAME AS DESTINATION_WARD_NAME,
     -- 目标病区名称
f.DUTY_DOCTOR_BY AS DUTY_DOCTOR_BY,
     -- 值班医师标识
f.DUTY_DOCTOR_BY_NO AS DUTY_DOCTOR_BY_NO,
     -- 值班医师编码
f.DUTY_DOCTOR_BY_NAME AS DUTY_DOCTOR_BY_NAME,
     -- 值班医师姓名
f.TRANS_FLAG AS TRANS_FLAG,
     -- 转区标志
f.IS_SURGERY_TRANS AS IS_SURGERY_TRANS,
     -- 是否手术转区
f.UNPLANNED_ICU_FLAG AS UNPLANNED_ICU_FLAG,
     -- 非计划转入ICU标志
f.RETURN_48H_FLAG AS RETURN_48H_FLAG,
     -- 转出后48小时内重返标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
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
     -- 是否同步
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建日期时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改日期时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建日期时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建日期时间
FROM tmp.tmp_icu_qctag_trans_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_99_final;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_02_unplan;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_01_rank;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_main;
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_00_enc;
```

