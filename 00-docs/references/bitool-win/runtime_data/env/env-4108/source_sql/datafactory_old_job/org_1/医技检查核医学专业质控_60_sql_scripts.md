# 作业: 医技检查核医学专业质控_60 - SQL脚本

共 3 个子作业

## 子作业 1 (job498995972681492483 - MEDTECH_NM_DICT_ITEM_60)

目标表：PUBLIC.MEDTECH_NM_DICT_ITEM


```sql
-- ============================================================
-- MEDTECH_NM_DICT_ITEM 核医学专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_NM_DICT_ITEM
-- 源库: HDW source schema 按最新 ODS 域路由
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是、98176=否 输出，不使用病案表和旧增量参数
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_nm_dict_item_main;
CREATE TABLE tmp.tmp_medtech_nm_dict_item_main
(
hospitalcode varchar(64),
itemcode varchar(64),
SYS_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64)
);
INSERT INTO tmp.tmp_medtech_nm_dict_item_main
(
hospitalcode,
itemcode,
SYS_SOID,
HOSP_SCOPE_SOID
)
SELECT DISTINCT
li.hospitalcode,
li.itemcode,
'WIN60' AS SYS_SOID,
org.id AS HOSP_SCOPE_SOID
FROM ods_wn_lis.lis_item li
LEFT JOIN ods_wn_lis.lis_institem ii
ON li.hospitalcode = ii.hospitalcode
AND li.itemcode = ii.itemcode
LEFT JOIN ods_wn_lis.lis_result lr
ON li.hospitalcode = lr.hospitalcode
AND li.itemcode = lr.itemcode
LEFT JOIN ods_wn_lis.lis_list ll
ON lr.hospitalcode = ll.hospitalcode
AND lr.applyno = ll.applyno
INNER JOIN public.basedata_organization org
ON li.hospitalcode = org.code
AND org.is_del = '0'
WHERE
(
li.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ii.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
AND li.lake_del_flag = 0
AND (lr.lake_del_flag = 0 
OR lr.itemcode IS NULL)
AND (ll.lake_del_flag = 0 
OR ll.applyno IS NULL)
AND (
LOWER(COALESCE(li.itemname,
     '') || ' ' || COALESCE(li.examname,
     '') || ' ' || COALESCE(li.meanofclinic,
     '')) ~ '(核医学|pet|spect|骨显像|甲状腺|碘131|131i|放射性)'
OR COALESCE(ll.execdeptname,
     '') LIKE '%核医学%'
OR COALESCE(ll.applydeptname,
     '') LIKE '%核医学%'
)
;
DROP TABLE IF EXISTS tmp.tmp_medtech_nm_dict_item_01_use_dept;
CREATE TABLE tmp.tmp_medtech_nm_dict_item_01_use_dept
(
hospitalcode varchar(64),
itemcode varchar(64),
dept_ids text,
dept_nos text,
dept_names text,
has_nm_dept boolean
);
INSERT INTO tmp.tmp_medtech_nm_dict_item_01_use_dept
(
hospitalcode,
itemcode,
dept_ids,
dept_nos,
dept_names,
has_nm_dept
)
SELECT
m.hospitalcode,
m.itemcode,
CASE 
WHEN COUNT(DISTINCT 
CASE
WHEN ll.execdeptname LIKE '%核医学%' 
AND ll.execdeptcode <> '' 
THEN ll.execdeptcode
WHEN ll.applydeptname LIKE '%核医学%' 
AND ll.applydeptcode <> '' 
THEN ll.applydeptcode
END) = 1
AND COUNT(DISTINCT d.dept_id) = 1 
THEN MIN(d.dept_id) 
END AS dept_ids,
CASE 
WHEN COUNT(DISTINCT 
CASE
WHEN ll.execdeptname LIKE '%核医学%' 
AND ll.execdeptcode <> '' 
THEN ll.execdeptcode
WHEN ll.applydeptname LIKE '%核医学%' 
AND ll.applydeptcode <> '' 
THEN ll.applydeptcode
END) = 1
THEN MIN(
CASE
WHEN ll.execdeptname LIKE '%核医学%' 
AND ll.execdeptcode <> '' 
THEN ll.execdeptcode
WHEN ll.applydeptname LIKE '%核医学%' 
AND ll.applydeptcode <> '' 
THEN ll.applydeptcode
END) 
END AS dept_nos,
CASE 
WHEN COUNT(DISTINCT 
CASE
WHEN ll.execdeptname LIKE '%核医学%' 
AND ll.execdeptcode <> '' 
THEN ll.execdeptcode
WHEN ll.applydeptname LIKE '%核医学%' 
AND ll.applydeptcode <> '' 
THEN ll.applydeptcode
END) = 1
AND COUNT(DISTINCT d.dept_id) = 1 
THEN MIN(d.dept_name) 
END AS dept_names,
TRUE AS has_nm_dept
FROM tmp.tmp_medtech_nm_dict_item_main m
INNER JOIN ods_wn_lis.lis_result lr
ON m.hospitalcode = lr.hospitalcode
AND m.itemcode = lr.itemcode
INNER JOIN ods_wn_lis.lis_list ll
ON lr.hospitalcode = ll.hospitalcode
AND lr.applyno = ll.applyno
LEFT JOIN public.dict_dept d
ON d.sys_soid = m.sys_soid
AND d.hosp_scope_soid = m.hosp_scope_soid
AND d.is_del = 0
AND d.dept_no = 
CASE
WHEN ll.execdeptname LIKE '%核医学%' 
AND ll.execdeptcode <> '' 
THEN ll.execdeptcode
WHEN ll.applydeptname LIKE '%核医学%' 
AND ll.applydeptcode <> '' 
THEN ll.applydeptcode
END
WHERE
lr.lake_del_flag = 0
AND ll.lake_del_flag = 0
AND (
COALESCE(ll.execdeptname,
     '') LIKE '%核医学%'
OR COALESCE(ll.applydeptname,
     '') LIKE '%核医学%'
)
GROUP BY
m.hospitalcode,
m.itemcode
;
DROP TABLE IF EXISTS tmp.tmp_medtech_nm_dict_item_99_final;
CREATE TABLE tmp.tmp_medtech_nm_dict_item_99_final
(
INST_ID varchar(64),
INST_NO varchar(64),
INST_NAME varchar(128),
ITEM_ID varchar(64),
ITEM_NO varchar(64),
ITEM_NAME varchar(128),
NM_EXM_ITEM_FLAG varchar(8),
DEPT_ID varchar(64),
DEPT_NO varchar(64),
DEPT_NAME varchar(128),
NM_LAB_DEPT_FLAG varchar(8),
IQC_REQ_FLAG varchar(8),
IQC_DONE_FLAG varchar(8),
EQA_JOIN_FLAG varchar(8),
EQA_OFFERED_ELIGIBLE_FLAG varchar(8),
BT_COMPAT_FLAG varchar(8),
INTERLAB_FLAG varchar(8),
TARGET_VALUE varchar(128),
CV_NEED_FLAG varchar(8),
EQA_SPEC_ORG_FLAG varchar(8),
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
INSERT INTO tmp.tmp_medtech_nm_dict_item_99_final
SELECT DISTINCT ON (COALESCE(ii.instid,
     0),
     li.itemcode,
     m.sys_soid,
     m.hosp_scope_soid)
CAST(COALESCE(ii.instid,
     0) AS varchar) AS INST_ID,
CAST(COALESCE(ii.institemcode,
     CAST(ii.instid AS varchar),
     'NA') AS varchar) AS INST_NO,
CAST(COALESCE(li.examname,
     '核医学实验室') AS varchar) AS INST_NAME,
CAST(li.itemcode AS varchar) AS ITEM_ID,
CAST(li.itemcode AS varchar) AS ITEM_NO,
CAST(li.itemname AS varchar) AS ITEM_NAME,
CASE 
WHEN LOWER(COALESCE(li.itemname,
     '') || ' ' || COALESCE(li.examname,
     '') || ' ' || COALESCE(li.meanofclinic,
     '')) ~ '(核医学|pet|spect|骨显像|甲状腺|碘131|131i|放射性)' 
OR use_dept.has_nm_dept 
THEN '98175' 
ELSE '98176' 
END AS NM_EXM_ITEM_FLAG,
use_dept.dept_ids AS DEPT_ID,
use_dept.dept_nos AS DEPT_NO,
use_dept.dept_names AS DEPT_NAME,
CASE 
WHEN use_dept.has_nm_dept 
THEN '98175' 
ELSE '98176' 
END AS NM_LAB_DEPT_FLAG,
CASE 
WHEN COALESCE(CAST(ii.iqcflag AS varchar),
     '') IN ('1',
     'Y',
     'y',
     '是',
     '98175',
     'true',
     'TRUE') 
THEN '98175' 
ELSE '98176' 
END AS IQC_REQ_FLAG,
CASE 
WHEN NULLIF(BTRIM(COALESCE(ii.qcevaluation,
     '') || COALESCE(ii.qcevaluation2,
     '')),
     '') IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS IQC_DONE_FLAG,
CASE 
WHEN COALESCE(CAST(ii.eqaflag AS varchar),
     '') IN ('1',
     'Y',
     'y',
     '是',
     '98175',
     'true',
     'TRUE') 
THEN '98175' 
ELSE '98176' 
END AS EQA_JOIN_FLAG,
CASE 
WHEN NULLIF(BTRIM(COALESCE(ii.eqaflag,
     '')),
     '') IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS EQA_OFFERED_ELIGIBLE_FLAG,
CASE 
WHEN COALESCE(CAST(ii.btcompatibility AS varchar),
     '') IN ('1',
     'Y',
     'y',
     '是',
     '98175',
     'true',
     'TRUE') 
THEN '98175' 
ELSE '98176' 
END AS BT_COMPAT_FLAG,
CASE 
WHEN NULLIF(BTRIM(COALESCE(ii.qcevaluation2,
     '')),
     '') IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS INTERLAB_FLAG,
CAST(COALESCE(ii.charrefer,
     ii.printrefer,
     CONCAT(CAST(ii.lowlimit AS varchar),
     '-',
     CAST(ii.upplimit AS varchar)),
     ii.unit) AS varchar) AS TARGET_VALUE,
CASE 
WHEN ii.paniclow IS NOT NULL 
OR ii.panichigh IS NOT NULL 
OR NULLIF(BTRIM(COALESCE(ii.panicchar,
     '')),
     '') IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS CV_NEED_FLAG,
CASE 
WHEN COALESCE(CAST(ii.eqaflag AS varchar),
     '') IN ('1',
     'Y',
     'y',
     '是',
     '98175',
     'true',
     'TRUE') 
THEN '98175' 
ELSE '98176' 
END AS EQA_SPEC_ORG_FLAG,
CAST(COALESCE(li.stopflag,
     '0') AS varchar) AS CURRENT_STATUS,
m.hosp_scope_soid AS HOSP_SCOPE_SOID,
m.hosp_scope_soid AS HOSPITAL_SOID,
m.sys_soid AS SYS_SOID,
CAST(
CASE 
WHEN COALESCE(li.stopflag,
     '0') IN ('1',
     'Y',
     'y') 
THEN 1 
ELSE 0 
END AS smallint) AS IS_DEL,
clock_timestamp() AS CREATED_AT,
clock_timestamp() AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
CAST(li.lake_modified_at AS varchar) AS SOURCE_TABLE_CREATED_AT,
CAST(clock_timestamp() AS varchar) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_medtech_nm_dict_item_main m
INNER JOIN ods_wn_lis.lis_item li
ON li.hospitalcode = m.hospitalcode
AND li.itemcode = m.itemcode
LEFT JOIN ods_wn_lis.lis_institem ii
ON li.hospitalcode = ii.hospitalcode
AND li.itemcode = ii.itemcode
LEFT JOIN tmp.tmp_medtech_nm_dict_item_01_use_dept use_dept
ON li.hospitalcode = use_dept.hospitalcode
AND li.itemcode = use_dept.itemcode
WHERE
li.lake_del_flag = 0
AND (ii.lake_del_flag = 0 
OR ii.itemcode IS NULL)
ORDER BY COALESCE(ii.instid,
     0),
     li.itemcode,
     m.sys_soid,
     m.hosp_scope_soid,
ii.lake_modified_at DESC NULLS LAST,
li.lake_modified_at DESC NULLS LAST,
li.hospitalcode,
ii.institemcode,
CAST(ii AS text),
CAST(li AS text)
;
DELETE 
FROM public.MEDTECH_NM_DICT_ITEM a
USING tmp.tmp_medtech_nm_dict_item_99_final b
WHERE
a.INST_ID = b.INST_ID
AND a.ITEM_ID = b.ITEM_ID
AND a.SYS_SOID = b.SYS_SOID
AND a.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
;
INSERT INTO public.MEDTECH_NM_DICT_ITEM
(
INST_ID,
INST_NO,
INST_NAME,
ITEM_ID,
ITEM_NO,
ITEM_NAME,
NM_EXM_ITEM_FLAG,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
NM_LAB_DEPT_FLAG,
IQC_REQ_FLAG,
IQC_DONE_FLAG,
EQA_JOIN_FLAG,
EQA_OFFERED_ELIGIBLE_FLAG,
BT_COMPAT_FLAG,
INTERLAB_FLAG,
TARGET_VALUE,
CV_NEED_FLAG,
EQA_SPEC_ORG_FLAG,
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
a.INST_ID,
a.INST_NO,
a.INST_NAME,
a.ITEM_ID,
a.ITEM_NO,
a.ITEM_NAME,
a.NM_EXM_ITEM_FLAG,
a.DEPT_ID,
a.DEPT_NO,
a.DEPT_NAME,
a.NM_LAB_DEPT_FLAG,
a.IQC_REQ_FLAG,
a.IQC_DONE_FLAG,
a.EQA_JOIN_FLAG,
a.EQA_OFFERED_ELIGIBLE_FLAG,
a.BT_COMPAT_FLAG,
a.INTERLAB_FLAG,
a.TARGET_VALUE,
a.CV_NEED_FLAG,
a.EQA_SPEC_ORG_FLAG,
a.CURRENT_STATUS,
a.HOSP_SCOPE_SOID,
a.HOSPITAL_SOID,
a.SYS_SOID,
a.IS_DEL,
a.CREATED_AT,
a.MODIFIED_AT,
a.SYS_DATA_SOURCE,
a.IS_SYNC,
a.LOCAL_CREATED_AT,
a.LOCAL_MODIFIED_AT,
a.SOURCE_TABLE_CREATED_AT,
a.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_medtech_nm_dict_item_99_final a
;
```

## 子作业 2 (job498995848127440898 - MEDTECH_QCTAG_INP_NM_60)

目标表：PUBLIC.MEDTECH_QCTAG_INP_NM


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_main;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_main
(
encounter_id numeric(19,
    0)
)
DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_main
(
encounter_id
)
SELECT DISTINCT ie.encounter_id
FROM ods_win60.inpatient_encounter ie
LEFT JOIN ods_win60.inpatient_rhb_record s ON s.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inpatient_rhb_diagnosis d ON d.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.inp_cli_order_item oi ON oi.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.medtech_report mr ON mr.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.medtech_lis_report_result lr ON lr.medtech_rpt_id = mr.medtech_rpt_id
WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR mr.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_nm_inp_nm_1_key ON tmp.tmp_medtech_qctag_inp_nm_main (encounter_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_02_0_active;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_02_0_active
(
inpatient_rhb_diagnosis_id numeric(19,
    0),
inp_rhb_record_id numeric(19,
    0),
encounter_id numeric(19,
    0),
patient_encounter_diagnosis_id numeric(19,
    0),
diagnosis_type_code numeric(19,
    0),
diagnosis_pri_sec_code numeric(19,
    0),
diagnosis_code numeric(19,
    0),
diagnosis_no character varying(256),
diagnosis_code_system_id numeric(19,
    0),
diagnosis_desc character varying(256),
diagnosis_prefix_name character varying(256),
diagnosis_suffix_name character varying(256),
diagnosis_concept_id numeric(19,
    0),
diagnosis_at timestamp without time zone,
diagnosis_attibute_id numeric(19,
    0),
diagnosis_pri_disease_id numeric(19,
    0),
customize_diagnosis_flag numeric(19,
    0),
hospital_soid numeric(19,
    0),
is_del numeric(6,
    0),
created_at timestamp without time zone,
created_by numeric(19,
    0),
modified_at timestamp without time zone,
modified_by numeric(19,
    0),
lake_modified_at timestamp without time zone,
lake_del_flag integer
)
DISTRIBUTED BY (inpatient_rhb_diagnosis_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_02_0_active
(
inpatient_rhb_diagnosis_id,
inp_rhb_record_id,
encounter_id,
patient_encounter_diagnosis_id,
diagnosis_type_code,
diagnosis_pri_sec_code,
diagnosis_code,
diagnosis_no,
diagnosis_code_system_id,
diagnosis_desc,
diagnosis_prefix_name,
diagnosis_suffix_name,
diagnosis_concept_id,
diagnosis_at,
diagnosis_attibute_id,
diagnosis_pri_disease_id,
customize_diagnosis_flag,
hospital_soid,
is_del,
created_at,
created_by,
modified_at,
modified_by,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT
a.inpatient_rhb_diagnosis_id,
a.inp_rhb_record_id,
a.encounter_id,
a.patient_encounter_diagnosis_id,
a.diagnosis_type_code,
a.diagnosis_pri_sec_code,
a.diagnosis_code,
a.diagnosis_no,
a.diagnosis_code_system_id,
a.diagnosis_desc,
a.diagnosis_prefix_name,
a.diagnosis_suffix_name,
a.diagnosis_concept_id,
a.diagnosis_at,
a.diagnosis_attibute_id,
a.diagnosis_pri_disease_id,
a.customize_diagnosis_flag,
a.hospital_soid,
a.is_del,
a.created_at,
a.created_by,
a.modified_at,
a.modified_by,
a.lake_modified_at,
a.lake_del_flag
FROM tmp.tmp_medtech_qctag_inp_nm_main changed
JOIN ods_win60.inpatient_rhb_diagnosis a ON a.encounter_id = changed.encounter_id
WHERE COALESCE(a.is_del,
    0) = 0
;
CREATE INDEX idx_nm_inp_nm_2_key ON tmp.tmp_medtech_qctag_inp_nm_02_0_active (inpatient_rhb_diagnosis_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_02_0_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_02_1_active;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_02_1_active
(
cli_order_item_id numeric(19,
    0),
cli_order_id numeric(19,
    0),
encounter_id numeric(19,
    0),
linkage_order_item_id numeric(19,
    0),
seq_no numeric(38,
    0),
cs_id numeric(19,
    0),
cs_no character varying(64),
cs_name character varying(256),
pinyin character varying(64),
wubi character varying(64),
cs_set_id numeric(19,
    0),
cs_set_name character varying(256),
cs_type_code numeric(19,
    0),
order_item_content character varying(512),
order_search_content character varying(2048),
ref_price numeric(16,
    6),
ref_cost numeric(16,
    6),
prescribed_qty numeric(16,
    4),
prescribed_unit_code numeric(19,
    0),
prescribed_unit_conv_factor numeric(38,
    0),
advice character varying(512),
urgent_flag numeric(19,
    0),
linkage_flag numeric(19,
    0),
special_disease_flag numeric(19,
    0),
do_not_charge_flag numeric(19,
    0),
gcp_flag numeric(19,
    0),
day_surgery_flag numeric(19,
    0),
bed_side_flag numeric(19,
    0),
exec_rule_id numeric(19,
    0),
prescription_generated_status numeric(19,
    0),
hospital_soid numeric(19,
    0),
is_del numeric(6,
    0),
created_at timestamp without time zone,
created_by numeric(19,
    0),
modified_at timestamp without time zone,
modified_by numeric(19,
    0),
planned_surgery_date timestamp without time zone,
planned_surgery_time character varying(10),
surgery_icd9_cm3_no character varying(32),
surgery_icd9_cm3_code numeric(19,
    0),
goods_id numeric(19,
    0),
goods_no character varying(64),
goods_name character varying(256),
goods_spec character varying(256),
dose numeric(16,
    4),
dose_unit_code numeric(19,
    0),
dosage_conv_factor numeric(16,
    4),
minimal_dosage numeric(16,
    4),
minimal_dosage_unit_code numeric(19,
    0),
psychotropics_code numeric(19,
    0),
antibactrl_level_code numeric(19,
    0),
antibactrl_surgical_site_code numeric(19,
    0),
prevent_at timestamp without time zone,
storage_hospital_area_id numeric(19,
    0),
storage_id numeric(19,
    0),
self_provided_flag numeric(19,
    0),
ast_needed_flag numeric(19,
    0),
var_dosage_flag numeric(19,
    0),
self_administration_flag numeric(19,
    0),
major_psychosis_flag numeric(19,
    0),
ast_free_flag numeric(19,
    0),
desensitizat_flag numeric(19,
    0),
for_skin_test_use_flag numeric(19,
    0),
reserved_drug_flag numeric(19,
    0),
special_decoct_code numeric(19,
    0),
tcm_prescription_order_code numeric(19,
    0),
shared_medicine_flag numeric(19,
    0),
from_precom_prescription_flag numeric(19,
    0),
from_group_prescription_flag numeric(19,
    0),
nutrition_category_code numeric(19,
    0),
drug_use_intention_code numeric(19,
    0),
antibact_therapy_class_code numeric(19,
    0),
antibact_prev_class_code numeric(19,
    0),
antibact_surg_prev_class_code numeric(19,
    0),
surgery_order_id numeric(19,
    0),
surgical_incision_level_code numeric(19,
    0),
order_reason_no character varying(32),
other_order_reason character varying(512),
emerg_med_admin_flag numeric(19,
    0),
medication_order_reason character varying(256),
combination_med_code numeric(19,
    0),
consultant_or_round_doctor_ids character varying(512),
continuous_admin_code numeric(19,
    0),
continuous_admin_at timestamp without time zone,
microorganism_submission_flag numeric(19,
    0),
consultant_doctor_flag numeric(19,
    0),
temp_medi_ord_supp_pharmacy_id numeric(19,
    0),
exam_item_category_id numeric(19,
    0),
parent_examitem_category_id numeric(19,
    0),
speci_code numeric(19,
    0),
physiological_period_code numeric(19,
    0),
collection_method_code numeric(19,
    0),
collection_note character varying(512),
collection_time_req character varying(128),
treatment_method_code numeric(19,
    0),
blood_amount_cal_flag numeric(19,
    0),
blood_service_class_code numeric(19,
    0),
blood_req_type_code numeric(19,
    0),
abo_type_code numeric(19,
    0),
abo_type_concept_id numeric(19,
    0),
abo_type_name character varying(20),
rh_type_code numeric(19,
    0),
rh_type_name character varying(20),
adt_type_code numeric(19,
    0),
dest_hospital_area_id numeric(19,
    0),
dest_department_id numeric(19,
    0),
dest_ward_id numeric(19,
    0),
dest_bed_id numeric(19,
    0),
discharge_outcome_code numeric(19,
    0),
discharge_method_code numeric(19,
    0),
discharged_at timestamp without time zone,
move_out_flag numeric(19,
    0),
dest_doctor_id numeric(19,
    0),
dest_doctor_name character varying(256),
dest_medical_team_id numeric(19,
    0),
outsourced_drug_flag numeric(19,
    0),
antibactrl_over_level_use_flag numeric(19,
    0),
antibactrl_use_reson_desc character varying(256),
blind_state_no character varying(64),
statement_type_code numeric(19,
    0),
fasting_flag numeric(19,
    0),
self_payment_flag numeric(19,
    0),
not_mutually_recognized_flag numeric(19,
    0),
clinical_trial_type_code numeric(19,
    0),
treatment_duration_code numeric(19,
    0),
pharmacy_batch_no character varying(64),
treatment_duration_unit_code numeric(19,
    0),
treatment_body_site_code numeric(19,
    0),
speci_source_code numeric(19,
    0),
treatment_dose_code numeric(19,
    0),
antitumor_hosp_mgt_level_code numeric(19,
    0),
treatment_duration numeric(9,
    2),
value_class_code numeric(19,
    0),
tcm_technique_code numeric(19,
    0),
tcm_acupoint_code numeric(19,
    0),
treatment_body_site_desc character varying(128),
dosage_route_code numeric(19,
    0),
material_reception_id numeric(19,
    0),
cs_set_all_flag numeric(19,
    0),
cs_set_selected_flag numeric(19,
    0),
tcm_acupoint_codes character varying(256),
site_of_infection_desc character varying(512),
site_of_infection_codes character varying(128),
tcm_technique_codes character varying(256),
lake_modified_at timestamp without time zone,
lake_del_flag integer
)
DISTRIBUTED BY (cli_order_item_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_02_1_active
(
cli_order_item_id,
cli_order_id,
encounter_id,
linkage_order_item_id,
seq_no,
cs_id,
cs_no,
cs_name,
pinyin,
wubi,
cs_set_id,
cs_set_name,
cs_type_code,
order_item_content,
order_search_content,
ref_price,
ref_cost,
prescribed_qty,
prescribed_unit_code,
prescribed_unit_conv_factor,
advice,
urgent_flag,
linkage_flag,
special_disease_flag,
do_not_charge_flag,
gcp_flag,
day_surgery_flag,
bed_side_flag,
exec_rule_id,
prescription_generated_status,
hospital_soid,
is_del,
created_at,
created_by,
modified_at,
modified_by,
planned_surgery_date,
planned_surgery_time,
surgery_icd9_cm3_no,
surgery_icd9_cm3_code,
goods_id,
goods_no,
goods_name,
goods_spec,
dose,
dose_unit_code,
dosage_conv_factor,
minimal_dosage,
minimal_dosage_unit_code,
psychotropics_code,
antibactrl_level_code,
antibactrl_surgical_site_code,
prevent_at,
storage_hospital_area_id,
storage_id,
self_provided_flag,
ast_needed_flag,
var_dosage_flag,
self_administration_flag,
major_psychosis_flag,
ast_free_flag,
desensitizat_flag,
for_skin_test_use_flag,
reserved_drug_flag,
special_decoct_code,
tcm_prescription_order_code,
shared_medicine_flag,
from_precom_prescription_flag,
from_group_prescription_flag,
nutrition_category_code,
drug_use_intention_code,
antibact_therapy_class_code,
antibact_prev_class_code,
antibact_surg_prev_class_code,
surgery_order_id,
surgical_incision_level_code,
order_reason_no,
other_order_reason,
emerg_med_admin_flag,
medication_order_reason,
combination_med_code,
consultant_or_round_doctor_ids,
continuous_admin_code,
continuous_admin_at,
microorganism_submission_flag,
consultant_doctor_flag,
temp_medi_ord_supp_pharmacy_id,
exam_item_category_id,
parent_examitem_category_id,
speci_code,
physiological_period_code,
collection_method_code,
collection_note,
collection_time_req,
treatment_method_code,
blood_amount_cal_flag,
blood_service_class_code,
blood_req_type_code,
abo_type_code,
abo_type_concept_id,
abo_type_name,
rh_type_code,
rh_type_name,
adt_type_code,
dest_hospital_area_id,
dest_department_id,
dest_ward_id,
dest_bed_id,
discharge_outcome_code,
discharge_method_code,
discharged_at,
move_out_flag,
dest_doctor_id,
dest_doctor_name,
dest_medical_team_id,
outsourced_drug_flag,
antibactrl_over_level_use_flag,
antibactrl_use_reson_desc,
blind_state_no,
statement_type_code,
fasting_flag,
self_payment_flag,
not_mutually_recognized_flag,
clinical_trial_type_code,
treatment_duration_code,
pharmacy_batch_no,
treatment_duration_unit_code,
treatment_body_site_code,
speci_source_code,
treatment_dose_code,
antitumor_hosp_mgt_level_code,
treatment_duration,
value_class_code,
tcm_technique_code,
tcm_acupoint_code,
treatment_body_site_desc,
dosage_route_code,
material_reception_id,
cs_set_all_flag,
cs_set_selected_flag,
tcm_acupoint_codes,
site_of_infection_desc,
site_of_infection_codes,
tcm_technique_codes,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT
a.cli_order_item_id,
a.cli_order_id,
a.encounter_id,
a.linkage_order_item_id,
a.seq_no,
a.cs_id,
a.cs_no,
a.cs_name,
a.pinyin,
a.wubi,
a.cs_set_id,
a.cs_set_name,
a.cs_type_code,
a.order_item_content,
a.order_search_content,
a.ref_price,
a.ref_cost,
a.prescribed_qty,
a.prescribed_unit_code,
a.prescribed_unit_conv_factor,
a.advice,
a.urgent_flag,
a.linkage_flag,
a.special_disease_flag,
a.do_not_charge_flag,
a.gcp_flag,
a.day_surgery_flag,
a.bed_side_flag,
a.exec_rule_id,
a.prescription_generated_status,
a.hospital_soid,
a.is_del,
a.created_at,
a.created_by,
a.modified_at,
a.modified_by,
a.planned_surgery_date,
a.planned_surgery_time,
a.surgery_icd9_cm3_no,
a.surgery_icd9_cm3_code,
a.goods_id,
a.goods_no,
a.goods_name,
a.goods_spec,
a.dose,
a.dose_unit_code,
a.dosage_conv_factor,
a.minimal_dosage,
a.minimal_dosage_unit_code,
a.psychotropics_code,
a.antibactrl_level_code,
a.antibactrl_surgical_site_code,
a.prevent_at,
a.storage_hospital_area_id,
a.storage_id,
a.self_provided_flag,
a.ast_needed_flag,
a.var_dosage_flag,
a.self_administration_flag,
a.major_psychosis_flag,
a.ast_free_flag,
a.desensitizat_flag,
a.for_skin_test_use_flag,
a.reserved_drug_flag,
a.special_decoct_code,
a.tcm_prescription_order_code,
a.shared_medicine_flag,
a.from_precom_prescription_flag,
a.from_group_prescription_flag,
a.nutrition_category_code,
a.drug_use_intention_code,
a.antibact_therapy_class_code,
a.antibact_prev_class_code,
a.antibact_surg_prev_class_code,
a.surgery_order_id,
a.surgical_incision_level_code,
a.order_reason_no,
a.other_order_reason,
a.emerg_med_admin_flag,
a.medication_order_reason,
a.combination_med_code,
a.consultant_or_round_doctor_ids,
a.continuous_admin_code,
a.continuous_admin_at,
a.microorganism_submission_flag,
a.consultant_doctor_flag,
a.temp_medi_ord_supp_pharmacy_id,
a.exam_item_category_id,
a.parent_examitem_category_id,
a.speci_code,
a.physiological_period_code,
a.collection_method_code,
a.collection_note,
a.collection_time_req,
a.treatment_method_code,
a.blood_amount_cal_flag,
a.blood_service_class_code,
a.blood_req_type_code,
a.abo_type_code,
a.abo_type_concept_id,
a.abo_type_name,
a.rh_type_code,
a.rh_type_name,
a.adt_type_code,
a.dest_hospital_area_id,
a.dest_department_id,
a.dest_ward_id,
a.dest_bed_id,
a.discharge_outcome_code,
a.discharge_method_code,
a.discharged_at,
a.move_out_flag,
a.dest_doctor_id,
a.dest_doctor_name,
a.dest_medical_team_id,
a.outsourced_drug_flag,
a.antibactrl_over_level_use_flag,
a.antibactrl_use_reson_desc,
a.blind_state_no,
a.statement_type_code,
a.fasting_flag,
a.self_payment_flag,
a.not_mutually_recognized_flag,
a.clinical_trial_type_code,
a.treatment_duration_code,
a.pharmacy_batch_no,
a.treatment_duration_unit_code,
a.treatment_body_site_code,
a.speci_source_code,
a.treatment_dose_code,
a.antitumor_hosp_mgt_level_code,
a.treatment_duration,
a.value_class_code,
a.tcm_technique_code,
a.tcm_acupoint_code,
a.treatment_body_site_desc,
a.dosage_route_code,
a.material_reception_id,
a.cs_set_all_flag,
a.cs_set_selected_flag,
a.tcm_acupoint_codes,
a.site_of_infection_desc,
a.site_of_infection_codes,
a.tcm_technique_codes,
a.lake_modified_at,
a.lake_del_flag
FROM tmp.tmp_medtech_qctag_inp_nm_main changed
JOIN ods_win60.inp_cli_order_item a ON a.encounter_id = changed.encounter_id
WHERE COALESCE(a.is_del,
    0) = 0
;
CREATE INDEX idx_nm_inp_nm_3_key ON tmp.tmp_medtech_qctag_inp_nm_02_1_active (cli_order_item_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_02_1_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_02_2_active;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_02_2_active
(
medtech_rpt_id numeric(19,
    0),
medtech_rpt_type_id numeric(19,
    0),
medtech_rpt_name character varying(1024),
biz_role_id numeric(19,
    0),
encounter_id numeric(19,
    0),
encounter_type_code numeric(19,
    0),
enc_reg_seq_no character varying(64),
full_name character varying(256),
gender_code numeric(19,
    0),
gender_name character varying(48),
age character varying(32),
idcard_type_code numeric(19,
    0),
idcard_no character varying(64),
dept_id numeric(19,
    0),
dept_no character varying(128),
dept_name character varying(128),
ward_id numeric(19,
    0),
ward_no character varying(128),
ward_name character varying(128),
bed_id numeric(19,
    0),
bed_no character varying(128),
clinical_summary text,
exam_purpose character varying(2048),
speci_no character varying(128),
speci_text character varying(1024),
sample_at timestamp without time zone,
inspection_operator_id numeric(19,
    0),
inspection_operator_no character varying(64),
inspection_operator_name character varying(256),
inspection_at timestamp without time zone,
check_operator_id numeric(19,
    0),
check_operator_no character varying(64),
check_operator_name character varying(256),
check_operator_at timestamp without time zone,
evaluation_operator_id numeric(19,
    0),
evaluation_operator_no character varying(64),
evaluation_operator_name character varying(256),
evaluation_at timestamp without time zone,
evaluation_content character varying(2048),
infectious_disease_rpt_info character varying(64),
critical_code numeric(19,
    0),
critical_flag numeric(19,
    0),
medtech_rpt_status numeric(19,
    0),
pdf_url character varying(512),
memo character varying(512),
ca_info character varying(512),
ca_at timestamp without time zone,
medtech_rpt_receive_at timestamp without time zone,
image_rpt_no character varying(256),
radiology_no character varying(256),
is_print numeric(6,
    0),
interpretation character varying(4000),
conclusion character varying(4000),
exec_dept_id numeric(19,
    0),
exec_dept_no character varying(64),
exec_dept_name character varying(128),
hospital_area_id numeric(19,
    0),
person_id numeric(19,
    0),
application_issuance_ope_id numeric(19,
    0),
application_issuance_ope_no character varying(64),
application_issuance_ope_name character varying(256),
application_issuance_dept_id numeric(19,
    0),
application_issuance_dept_no character varying(64),
application_issuance_dept_name character varying(256),
application_issuance_at timestamp without time zone,
release_at timestamp without time zone,
release_operator_id numeric(19,
    0),
release_operator_no character varying(64),
release_operator_name character varying(256),
release_dept_id numeric(19,
    0),
release_dept_no character varying(64),
release_dept_name character varying(256),
patient_ext_id character varying(128),
ext_medtech_rpt_no character varying(256),
ext_medtech_rpt_name character varying(1024),
ext_medtech_rpt_assoc_no character varying(256),
ext_medtech_rpt_assoc_name character varying(512),
ext_medtech_rpt_pdf_url character varying(256),
ext_medtech_image_url character varying(256),
exam_position character varying(512),
medtech_class_code numeric(19,
    0),
pathology_no character varying(256),
pathology_diagnosis_desc character varying(4000),
hospital_soid numeric(19,
    0),
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
iscn_desc character varying(256),
error_flag numeric(19,
    0),
informal_flag numeric(19,
    0),
speci_send_at timestamp without time zone,
biopsy_site character varying(256),
refresh_log_flag numeric(19,
    0),
speci_receive_at timestamp without time zone,
first_review_doctor_no character varying(32),
ext_exam_type_no character varying(32),
report_colour character varying(32),
first_review_doctor_name character varying(64),
first_review_doctor_id numeric(19,
    0),
image_ext_id character varying(512),
first_review_doctor_at timestamp without time zone,
batch_no character varying(128),
pathology_test_flag numeric(19,
    0),
physiological_cycle character varying(128),
lake_modified_at timestamp without time zone,
lake_del_flag integer
)
DISTRIBUTED BY (medtech_rpt_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_02_2_active
(
medtech_rpt_id,
medtech_rpt_type_id,
medtech_rpt_name,
biz_role_id,
encounter_id,
encounter_type_code,
enc_reg_seq_no,
full_name,
gender_code,
gender_name,
age,
idcard_type_code,
idcard_no,
dept_id,
dept_no,
dept_name,
ward_id,
ward_no,
ward_name,
bed_id,
bed_no,
clinical_summary,
exam_purpose,
speci_no,
speci_text,
sample_at,
inspection_operator_id,
inspection_operator_no,
inspection_operator_name,
inspection_at,
check_operator_id,
check_operator_no,
check_operator_name,
check_operator_at,
evaluation_operator_id,
evaluation_operator_no,
evaluation_operator_name,
evaluation_at,
evaluation_content,
infectious_disease_rpt_info,
critical_code,
critical_flag,
medtech_rpt_status,
pdf_url,
memo,
ca_info,
ca_at,
medtech_rpt_receive_at,
image_rpt_no,
radiology_no,
is_print,
interpretation,
conclusion,
exec_dept_id,
exec_dept_no,
exec_dept_name,
hospital_area_id,
person_id,
application_issuance_ope_id,
application_issuance_ope_no,
application_issuance_ope_name,
application_issuance_dept_id,
application_issuance_dept_no,
application_issuance_dept_name,
application_issuance_at,
release_at,
release_operator_id,
release_operator_no,
release_operator_name,
release_dept_id,
release_dept_no,
release_dept_name,
patient_ext_id,
ext_medtech_rpt_no,
ext_medtech_rpt_name,
ext_medtech_rpt_assoc_no,
ext_medtech_rpt_assoc_name,
ext_medtech_rpt_pdf_url,
ext_medtech_image_url,
exam_position,
medtech_class_code,
pathology_no,
pathology_diagnosis_desc,
hospital_soid,
is_del,
created_at,
modified_at,
iscn_desc,
error_flag,
informal_flag,
speci_send_at,
biopsy_site,
refresh_log_flag,
speci_receive_at,
first_review_doctor_no,
ext_exam_type_no,
report_colour,
first_review_doctor_name,
first_review_doctor_id,
image_ext_id,
first_review_doctor_at,
batch_no,
pathology_test_flag,
physiological_cycle,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT
a.medtech_rpt_id,
a.medtech_rpt_type_id,
a.medtech_rpt_name,
a.biz_role_id,
a.encounter_id,
a.encounter_type_code,
a.enc_reg_seq_no,
a.full_name,
a.gender_code,
a.gender_name,
a.age,
a.idcard_type_code,
a.idcard_no,
a.dept_id,
a.dept_no,
a.dept_name,
a.ward_id,
a.ward_no,
a.ward_name,
a.bed_id,
a.bed_no,
a.clinical_summary,
a.exam_purpose,
a.speci_no,
a.speci_text,
a.sample_at,
a.inspection_operator_id,
a.inspection_operator_no,
a.inspection_operator_name,
a.inspection_at,
a.check_operator_id,
a.check_operator_no,
a.check_operator_name,
a.check_operator_at,
a.evaluation_operator_id,
a.evaluation_operator_no,
a.evaluation_operator_name,
a.evaluation_at,
a.evaluation_content,
a.infectious_disease_rpt_info,
a.critical_code,
a.critical_flag,
a.medtech_rpt_status,
a.pdf_url,
a.memo,
a.ca_info,
a.ca_at,
a.medtech_rpt_receive_at,
a.image_rpt_no,
a.radiology_no,
a.is_print,
a.interpretation,
a.conclusion,
a.exec_dept_id,
a.exec_dept_no,
a.exec_dept_name,
a.hospital_area_id,
a.person_id,
a.application_issuance_ope_id,
a.application_issuance_ope_no,
a.application_issuance_ope_name,
a.application_issuance_dept_id,
a.application_issuance_dept_no,
a.application_issuance_dept_name,
a.application_issuance_at,
a.release_at,
a.release_operator_id,
a.release_operator_no,
a.release_operator_name,
a.release_dept_id,
a.release_dept_no,
a.release_dept_name,
a.patient_ext_id,
a.ext_medtech_rpt_no,
a.ext_medtech_rpt_name,
a.ext_medtech_rpt_assoc_no,
a.ext_medtech_rpt_assoc_name,
a.ext_medtech_rpt_pdf_url,
a.ext_medtech_image_url,
a.exam_position,
a.medtech_class_code,
a.pathology_no,
a.pathology_diagnosis_desc,
a.hospital_soid,
a.is_del,
a.created_at,
a.modified_at,
a.iscn_desc,
a.error_flag,
a.informal_flag,
a.speci_send_at,
a.biopsy_site,
a.refresh_log_flag,
a.speci_receive_at,
a.first_review_doctor_no,
a.ext_exam_type_no,
a.report_colour,
a.first_review_doctor_name,
a.first_review_doctor_id,
a.image_ext_id,
a.first_review_doctor_at,
a.batch_no,
a.pathology_test_flag,
a.physiological_cycle,
a.lake_modified_at,
a.lake_del_flag
FROM tmp.tmp_medtech_qctag_inp_nm_main changed
JOIN ods_win60.medtech_report a ON a.encounter_id = changed.encounter_id
WHERE COALESCE(a.is_del,
    0) = 0
;
CREATE INDEX idx_nm_inp_nm_4_key ON tmp.tmp_medtech_qctag_inp_nm_02_2_active (medtech_rpt_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_02_2_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_11_metric;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_11_metric
(
encounter_id numeric(19,
    0)
)
DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_11_metric
(
encounter_id
)
SELECT DISTINCT s.encounter_id
FROM tmp.tmp_medtech_qctag_inp_nm_main changed
JOIN ods_win60.inpatient_rhb_record s ON s.encounter_id = changed.encounter_id
JOIN tmp.tmp_medtech_qctag_inp_nm_02_0_active d
ON d.encounter_id = s.encounter_id
JOIN tmp.tmp_medtech_qctag_inp_nm_02_1_active oi
ON oi.encounter_id = s.encounter_id
JOIN tmp.tmp_medtech_qctag_inp_nm_02_2_active mr ON mr.encounter_id = s.encounter_id
JOIN ods_win60.medtech_lis_report_result lr
ON lr.medtech_rpt_id = mr.medtech_rpt_id
WHERE COALESCE(s.is_del,
     0) = 0
AND lr.labtest_index_no IN ('03121127',
     '03121129',
     '03121130')
AND COALESCE(lr.is_del,
     0) = 0
AND CAST(lr.labtest_result AS NUMERIC) > 30
AND lr.created_at < oi.created_at
AND lr.created_at = (
SELECT MAX(lr2.created_at)
FROM ods_win60.medtech_lis_report_result lr2
JOIN tmp.tmp_medtech_qctag_inp_nm_02_2_active mr2 ON mr2.medtech_rpt_id = lr2.medtech_rpt_id
WHERE mr2.encounter_id = s.encounter_id
AND lr2.labtest_index_no IN ('03121127',
     '03121129',
     '03121130')
AND lr2.created_at < oi.created_at
)
AND d.diagnosis_no LIKE 'C73%'
AND oi.goods_no IN ('27792',
     '110338')
;
CREATE INDEX idx_nm_inp_nm_5_key ON tmp.tmp_medtech_qctag_inp_nm_11_metric (encounter_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_11_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_12_metric;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_12_metric
(
encounter_id numeric(19,
    0)
)
DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_12_metric
(
encounter_id
)
SELECT DISTINCT s.encounter_id
FROM tmp.tmp_medtech_qctag_inp_nm_main changed
JOIN ods_win60.inpatient_rhb_record s ON s.encounter_id = changed.encounter_id
JOIN tmp.tmp_medtech_qctag_inp_nm_02_0_active d
ON d.encounter_id = s.encounter_id
JOIN tmp.tmp_medtech_qctag_inp_nm_02_1_active oi
ON oi.encounter_id = s.encounter_id
WHERE COALESCE(s.is_del,
     0) = 0
AND d.diagnosis_no LIKE 'C73%'
AND oi.goods_no IN ('27792',
     '110338')
;
CREATE INDEX idx_nm_inp_nm_6_key ON tmp.tmp_medtech_qctag_inp_nm_12_metric (encounter_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_12_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_04_record_rank;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_04_record_rank
(
inp_rhb_record_id numeric(19,
    0),
inp_rhb_record_status numeric(19,
    0),
admission_number character varying(256),
patient_name character varying(512),
gender_code numeric(19,
    0),
duty_nurse_id numeric(19,
    0),
medical_insurance_code numeric(19,
    0),
severity_level_code numeric(19,
    0),
pathological_status numeric(19,
    0),
inp_bed_service_id numeric(19,
    0),
duty_nurse_name character varying(256),
bed_no character varying(512),
encounter_id numeric(19,
    0),
duty_doctor_id numeric(19,
    0),
duty_doctor_name character varying(256),
duty_doctor_no character varying(50),
actual_duty_doctor_id numeric(19,
    0),
actual_duty_doctor_name character varying(256),
actual_duty_doctor_no character varying(50),
ward_discharged_at timestamp without time zone,
current_admitter_id numeric(19,
    0),
current_admitter_name character varying(512),
current_admitter_no character varying(50),
current_attender_id numeric(19,
    0),
current_attender_name character varying(512),
current_attender_no character varying(50),
discharged_at timestamp without time zone,
current_hospital_area_id numeric(19,
    0),
current_hospital_area_name character varying(512),
current_dept_id numeric(19,
    0),
current_dept_name character varying(512),
current_ward_id numeric(19,
    0),
current_ward_name character varying(512),
sealed_at timestamp without time zone,
sealed_by numeric(19,
    0),
unsealed_at timestamp without time zone,
unsealed_by numeric(19,
    0),
published_by numeric(19,
    0),
current_inp_emr_archive_id numeric(19,
    0),
biz_role_id numeric(19,
    0),
leave_hospital_flag numeric(19,
    0),
patient_id numeric(19,
    0),
admitted_to_ward_at timestamp without time zone,
admitted_at timestamp without time zone,
transfer_dept_flag numeric(19,
    0),
hospital_soid numeric(19,
    0),
sealed_status numeric(19,
    0),
age character varying(32),
is_del numeric(6,
    0),
created_at timestamp without time zone,
modified_at timestamp without time zone,
created_by numeric(19,
    0),
modified_by numeric(19,
    0),
chief_doctor_id numeric(19,
    0),
chief_doctor_name character varying(512),
chief_doctor_no character varying(50),
recall_num numeric(38,
    0),
recall_modified_by numeric(19,
    0),
recall_modified_at timestamp without time zone,
emr_review_modified_at timestamp without time zone,
person_id numeric(19,
    0),
origin_dept_id numeric(19,
    0),
origin_dept_discharged_at timestamp without time zone,
current_dept_admitted_at timestamp without time zone,
medical_insurance_flag numeric(19,
    0),
medical_insurance_id numeric(19,
    0),
medical_insurance_name character varying(512),
pat_phone character varying(24),
idcard_no character varying(30),
student_doctor_id numeric(19,
    0),
refresher_doctor_id numeric(19,
    0),
intern_doctor_id numeric(19,
    0),
teacher_employee_id numeric(19,
    0),
medical_team_id numeric(19,
    0),
medical_team_name character varying(512),
primary_diagonsis_code numeric(19,
    0),
primary_diagonsis_name character varying(1024),
room_name character varying(512),
relationship_name character varying(128),
contact_name character varying(256),
contact_phone character varying(24),
home_address character varying(512),
admitted_to_hospital_area_id numeric(19,
    0),
admitted_to_hospital_area_name character varying(512),
admitted_to_ward_id numeric(19,
    0),
admitted_to_ward_name character varying(512),
admitted_to_dept_id numeric(19,
    0),
admitted_to_dept_name character varying(512),
omrn character varying(50),
latest_recall_apply_by numeric(19,
    0),
latest_recall_apply_at timestamp without time zone,
latest_recall_approved_by numeric(19,
    0),
latest_recall_approved_at timestamp without time zone,
third_party_import_flag numeric(19,
    0),
discharged_code numeric(19,
    0),
newborn_flag numeric(19,
    0),
hospitalization_times numeric(38,
    0),
occupation_code numeric(19,
    0),
birth_date timestamp without time zone,
encounter_ext_id character varying(128),
current_inp_emr_arch_recall_id numeric(19,
    0),
recall_type_code numeric(19,
    0),
plan_archive_at timestamp without time zone,
pathology_recall_times numeric(19,
    0),
ophth_code numeric(19,
    0),
patient_age numeric(4,
    1),
admission_scene_code numeric(19,
    0),
archiving_reminded_flag numeric(19,
    0),
dept_director_id numeric(19,
    0),
dept_director_no character varying(50),
dept_director_name character varying(512),
seq_no numeric(38,
    0),
case_no character varying(32),
patient_secret_level_code numeric(19,
    0),
patient_second_name character varying(256),
mahp_record_no character varying(256),
mahp_printed_flag numeric(19,
    0),
admitted_age character varying(128),
ophth_no character varying(256),
gender_name character varying(128),
channel_source_code numeric(19,
    0),
emr_revision_flag numeric(19,
    0),
emr_revision_path character varying(1024),
outpat_doct_name character varying(128),
outpat_doct_id numeric(19,
    0),
permisson_version numeric(6,
    0),
outpat_doct_no character varying(32),
qc_status numeric(19,
    0),
examined_count numeric(38,
    0),
lake_modified_at timestamp without time zone,
lake_del_flag integer,
record_rank bigint
)
DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_04_record_rank
(
inp_rhb_record_id,
inp_rhb_record_status,
admission_number,
patient_name,
gender_code,
duty_nurse_id,
medical_insurance_code,
severity_level_code,
pathological_status,
inp_bed_service_id,
duty_nurse_name,
bed_no,
encounter_id,
duty_doctor_id,
duty_doctor_name,
duty_doctor_no,
actual_duty_doctor_id,
actual_duty_doctor_name,
actual_duty_doctor_no,
ward_discharged_at,
current_admitter_id,
current_admitter_name,
current_admitter_no,
current_attender_id,
current_attender_name,
current_attender_no,
discharged_at,
current_hospital_area_id,
current_hospital_area_name,
current_dept_id,
current_dept_name,
current_ward_id,
current_ward_name,
sealed_at,
sealed_by,
unsealed_at,
unsealed_by,
published_by,
current_inp_emr_archive_id,
biz_role_id,
leave_hospital_flag,
patient_id,
admitted_to_ward_at,
admitted_at,
transfer_dept_flag,
hospital_soid,
sealed_status,
age,
is_del,
created_at,
modified_at,
created_by,
modified_by,
chief_doctor_id,
chief_doctor_name,
chief_doctor_no,
recall_num,
recall_modified_by,
recall_modified_at,
emr_review_modified_at,
person_id,
origin_dept_id,
origin_dept_discharged_at,
current_dept_admitted_at,
medical_insurance_flag,
medical_insurance_id,
medical_insurance_name,
pat_phone,
idcard_no,
student_doctor_id,
refresher_doctor_id,
intern_doctor_id,
teacher_employee_id,
medical_team_id,
medical_team_name,
primary_diagonsis_code,
primary_diagonsis_name,
room_name,
relationship_name,
contact_name,
contact_phone,
home_address,
admitted_to_hospital_area_id,
admitted_to_hospital_area_name,
admitted_to_ward_id,
admitted_to_ward_name,
admitted_to_dept_id,
admitted_to_dept_name,
omrn,
latest_recall_apply_by,
latest_recall_apply_at,
latest_recall_approved_by,
latest_recall_approved_at,
third_party_import_flag,
discharged_code,
newborn_flag,
hospitalization_times,
occupation_code,
birth_date,
encounter_ext_id,
current_inp_emr_arch_recall_id,
recall_type_code,
plan_archive_at,
pathology_recall_times,
ophth_code,
patient_age,
admission_scene_code,
archiving_reminded_flag,
dept_director_id,
dept_director_no,
dept_director_name,
seq_no,
case_no,
patient_secret_level_code,
patient_second_name,
mahp_record_no,
mahp_printed_flag,
admitted_age,
ophth_no,
gender_name,
channel_source_code,
emr_revision_flag,
emr_revision_path,
outpat_doct_name,
outpat_doct_id,
permisson_version,
outpat_doct_no,
qc_status,
examined_count,
lake_modified_at,
lake_del_flag,
record_rank
)
SELECT
s.inp_rhb_record_id,
s.inp_rhb_record_status,
s.admission_number,
s.patient_name,
s.gender_code,
s.duty_nurse_id,
s.medical_insurance_code,
s.severity_level_code,
s.pathological_status,
s.inp_bed_service_id,
s.duty_nurse_name,
s.bed_no,
s.encounter_id,
s.duty_doctor_id,
s.duty_doctor_name,
s.duty_doctor_no,
s.actual_duty_doctor_id,
s.actual_duty_doctor_name,
s.actual_duty_doctor_no,
s.ward_discharged_at,
s.current_admitter_id,
s.current_admitter_name,
s.current_admitter_no,
s.current_attender_id,
s.current_attender_name,
s.current_attender_no,
s.discharged_at,
s.current_hospital_area_id,
s.current_hospital_area_name,
s.current_dept_id,
s.current_dept_name,
s.current_ward_id,
s.current_ward_name,
s.sealed_at,
s.sealed_by,
s.unsealed_at,
s.unsealed_by,
s.published_by,
s.current_inp_emr_archive_id,
s.biz_role_id,
s.leave_hospital_flag,
s.patient_id,
s.admitted_to_ward_at,
s.admitted_at,
s.transfer_dept_flag,
s.hospital_soid,
s.sealed_status,
s.age,
s.is_del,
s.created_at,
s.modified_at,
s.created_by,
s.modified_by,
s.chief_doctor_id,
s.chief_doctor_name,
s.chief_doctor_no,
s.recall_num,
s.recall_modified_by,
s.recall_modified_at,
s.emr_review_modified_at,
s.person_id,
s.origin_dept_id,
s.origin_dept_discharged_at,
s.current_dept_admitted_at,
s.medical_insurance_flag,
s.medical_insurance_id,
s.medical_insurance_name,
s.pat_phone,
s.idcard_no,
s.student_doctor_id,
s.refresher_doctor_id,
s.intern_doctor_id,
s.teacher_employee_id,
s.medical_team_id,
s.medical_team_name,
s.primary_diagonsis_code,
s.primary_diagonsis_name,
s.room_name,
s.relationship_name,
s.contact_name,
s.contact_phone,
s.home_address,
s.admitted_to_hospital_area_id,
s.admitted_to_hospital_area_name,
s.admitted_to_ward_id,
s.admitted_to_ward_name,
s.admitted_to_dept_id,
s.admitted_to_dept_name,
s.omrn,
s.latest_recall_apply_by,
s.latest_recall_apply_at,
s.latest_recall_approved_by,
s.latest_recall_approved_at,
s.third_party_import_flag,
s.discharged_code,
s.newborn_flag,
s.hospitalization_times,
s.occupation_code,
s.birth_date,
s.encounter_ext_id,
s.current_inp_emr_arch_recall_id,
s.recall_type_code,
s.plan_archive_at,
s.pathology_recall_times,
s.ophth_code,
s.patient_age,
s.admission_scene_code,
s.archiving_reminded_flag,
s.dept_director_id,
s.dept_director_no,
s.dept_director_name,
s.seq_no,
s.case_no,
s.patient_secret_level_code,
s.patient_second_name,
s.mahp_record_no,
s.mahp_printed_flag,
s.admitted_age,
s.ophth_no,
s.gender_name,
s.channel_source_code,
s.emr_revision_flag,
s.emr_revision_path,
s.outpat_doct_name,
s.outpat_doct_id,
s.permisson_version,
s.outpat_doct_no,
s.qc_status,
s.examined_count,
s.lake_modified_at,
s.lake_del_flag,
ROW_NUMBER() OVER (PARTITION BY s.encounter_id 
ORDER BY s.lake_modified_at DESC NULLS LAST,
     s.inp_rhb_record_id DESC) AS record_rank
FROM tmp.tmp_medtech_qctag_inp_nm_main k
JOIN ods_win60.inpatient_rhb_record s ON s.encounter_id = k.encounter_id
WHERE COALESCE(s.is_del,
    0) = 0
;
CREATE INDEX idx_nm_inp_nm_7_key ON tmp.tmp_medtech_qctag_inp_nm_04_record_rank (encounter_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_04_record_rank;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_90_values;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_90_values
(
sys_soid character varying,
hosp_scope_soid character varying,
hospital_soid character varying(255),
is_del smallint,
current_status character varying,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying,
local_table_created_at character varying,
encounter_id character varying,
encounter_type_code character varying,
encounter_type_no character varying(256),
encounter_type_name character varying(512),
person_id character varying,
full_name character varying(256),
birth_date date,
gender_code character varying,
gender_no character varying(256),
gender_name character varying(512),
record_at timestamp without time zone,
discharge_at timestamp without time zone,
disch_dept_id character varying,
disch_dept_no character varying(64),
disch_dept_name character varying(512),
nm_thy_dtc_ca_flag text,
nm_i131_treat_flag text,
nm_i131_pre_tsh_qual_flag text
)
DISTRIBUTED BY (encounter_id);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
current_status,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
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
discharge_at,
disch_dept_id,
disch_dept_no,
disch_dept_name,
nm_thy_dtc_ca_flag,
nm_i131_treat_flag,
nm_i131_pre_tsh_qual_flag
)
SELECT
CAST('WIN60' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     '1') AS varchar) AS hosp_scope_soid,
CAST(hos.id AS varchar) AS hospital_soid,
CAST(0 AS smallint) AS is_del,
CAST('1' AS varchar) AS current_status,
ie.created_at AS created_at,
ie.modified_at AS modified_at,
CAST('INPATIENT_ENCOUNTER' AS varchar) AS sys_data_source,
CAST('0' AS varchar) AS is_sync,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_created_at,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_modified_at,
CAST(ie.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at,
CAST(ie.encounter_id AS varchar) AS encounter_id,
CAST(ie.encounter_type_code AS varchar) AS encounter_type_code,
et.value_no AS encounter_type_no,
et.value_desc AS encounter_type_name,
CAST(ie.person_id AS varchar) AS person_id,
ie.full_name AS full_name,
CAST(ie.birth_date AS date) AS birth_date,
CAST(ie.gender_code AS varchar) AS gender_code,
g.value_no AS gender_no,
g.value_desc AS gender_name,
s.created_at AS record_at,
ie.discharged_from_hospital_at AS discharge_at,
CAST(s.current_dept_id AS varchar) AS disch_dept_id,
ie.current_dept_no AS disch_dept_no,
s.current_dept_name AS disch_dept_name,
CASE 
WHEN m12.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_thy_dtc_ca_flag,
CASE 
WHEN m12.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_i131_treat_flag,
CASE 
WHEN m11.encounter_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_i131_pre_tsh_qual_flag
FROM tmp.tmp_medtech_qctag_inp_nm_main k
JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id = k.encounter_id
JOIN tmp.tmp_medtech_qctag_inp_nm_04_record_rank s ON s.encounter_id = ie.encounter_id 
AND s.record_rank = 1
LEFT JOIN tmp.tmp_medtech_qctag_inp_nm_11_metric m11 ON m11.encounter_id = ie.encounter_id
LEFT JOIN tmp.tmp_medtech_qctag_inp_nm_12_metric m12 ON m12.encounter_id = ie.encounter_id
LEFT JOIN public.value_set et ON CAST(ie.encounter_type_code AS varchar) = et.value_id
LEFT JOIN public.value_set g ON CAST(ie.gender_code AS varchar) = g.value_id
LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS varchar) = hos.code 
AND hos.is_del = '0'
WHERE COALESCE(ie.is_del,
    0) = 0 
AND COALESCE(s.is_del,
    0) = 0
AND m12.encounter_id IS NOT NULL
;
CREATE INDEX idx_nm_inp_nm_8_key ON tmp.tmp_medtech_qctag_inp_nm_90_values (encounter_id);
ANALYZE tmp.tmp_medtech_qctag_inp_nm_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_99_final;
CREATE TABLE tmp.tmp_medtech_qctag_inp_nm_99_final
(
encounter_id character varying(64) NOT NULL,
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
full_name character varying(128),
birth_date date,
gender_code character varying(64),
gender_no character varying(64),
gender_name character varying(128),
record_at timestamp without time zone,
discharge_at timestamp without time zone,
disch_dept_id character varying(64),
disch_dept_no character varying(32),
disch_dept_name character varying(64),
primary_diag_no character varying(64),
primary_diag_name character varying(128),
nm_thy_malign_prim_dx_flag character varying(8),
nm_thy_dtc_ca_flag character varying(8),
nm_i131_treat_flag character varying(8),
nm_i131_pre_tsh_qual_flag character varying(8),
current_status character varying(64),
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
PRIMARY KEY (encounter_id,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (encounter_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_qctag_inp_nm_99_final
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
discharge_at,
disch_dept_id,
disch_dept_no,
disch_dept_name,
primary_diag_no,
primary_diag_name,
nm_thy_malign_prim_dx_flag,
nm_thy_dtc_ca_flag,
nm_i131_treat_flag,
nm_i131_pre_tsh_qual_flag,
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
local_table_created_at
)
SELECT
CAST(v.encounter_id AS character varying(64)) AS encounter_id,
CAST(v.encounter_type_code AS character varying(64)) AS encounter_type_code,
CAST(v.encounter_type_no AS character varying(64)) AS encounter_type_no,
CAST(v.encounter_type_name AS character varying(128)) AS encounter_type_name,
CAST(v.person_id AS character varying(64)) AS person_id,
CAST(v.full_name AS character varying(128)) AS full_name,
CAST(v.birth_date AS date) AS birth_date,
CAST(v.gender_code AS character varying(64)) AS gender_code,
CAST(v.gender_no AS character varying(64)) AS gender_no,
CAST(v.gender_name AS character varying(128)) AS gender_name,
CAST(v.record_at AS timestamp without time zone) AS record_at,
CAST(v.discharge_at AS timestamp without time zone) AS discharge_at,
CAST(v.disch_dept_id AS character varying(64)) AS disch_dept_id,
CAST(v.disch_dept_no AS character varying(32)) AS disch_dept_no,
CAST(v.disch_dept_name AS character varying(64)) AS disch_dept_name,
CAST(p.primary_diag_no AS character varying(64)) AS primary_diag_no,
CAST(p.primary_diag_name AS character varying(128)) AS primary_diag_name,
CAST(p.nm_thy_malign_prim_dx_flag AS character varying(8)) AS nm_thy_malign_prim_dx_flag,
CAST(v.nm_thy_dtc_ca_flag AS character varying(8)) AS nm_thy_dtc_ca_flag,
CAST(v.nm_i131_treat_flag AS character varying(8)) AS nm_i131_treat_flag,
CAST(v.nm_i131_pre_tsh_qual_flag AS character varying(8)) AS nm_i131_pre_tsh_qual_flag,
CAST(v.current_status AS character varying(64)) AS current_status,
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
WHEN p.encounter_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at
FROM tmp.tmp_medtech_qctag_inp_nm_90_values v
LEFT JOIN public.medtech_qctag_inp_nm p
ON p.encounter_id = v.encounter_id 
AND p.sys_soid = v.sys_soid 
AND p.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.medtech_qctag_inp_nm t
USING tmp.tmp_medtech_qctag_inp_nm_99_final f
WHERE t.encounter_id = f.encounter_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_qctag_inp_nm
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
discharge_at,
disch_dept_id,
disch_dept_no,
disch_dept_name,
primary_diag_no,
primary_diag_name,
nm_thy_malign_prim_dx_flag,
nm_thy_dtc_ca_flag,
nm_i131_treat_flag,
nm_i131_pre_tsh_qual_flag,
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
f.discharge_at,
     -- 出院时间(统计用)
f.disch_dept_id,
     -- 出院科室标识
f.disch_dept_no,
     -- 出院科室编码
f.disch_dept_name,
     -- 出院科室名称
f.primary_diag_no,
     -- 出院主诊断编码
f.primary_diag_name,
     -- 出院主诊断名称
f.nm_thy_malign_prim_dx_flag,
     -- 甲状腺恶性肿瘤主诊断标志
f.nm_thy_dtc_ca_flag,
     -- 分化型甲状腺癌标志
f.nm_i131_treat_flag,
     -- 131I治疗标志
f.nm_i131_pre_tsh_qual_flag,
     -- 131I治疗前TSH达标标志
f.current_status,
     -- 当前记录状态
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
FROM tmp.tmp_medtech_qctag_inp_nm_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_04_record_rank;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_12_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_11_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_02_2_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_02_1_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_02_0_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_inp_nm_main;
```

## 子作业 3 (job498995674181265411 - MEDTECH_QCTAG_RPT_NM_60)

目标表：PUBLIC.MEDTECH_QCTAG_RPT_NM


```sql
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_main;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_main
(
exam_task_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_main
(
exam_task_id
)
SELECT DISTINCT e.exam_task_id
FROM ods_wn_ris.exam_task e
LEFT JOIN ods_wn_ris.exam_report er ON er.exam_task_id = e.exam_task_id
LEFT JOIN ods_wn_ris.exam_diag_treat dt ON dt.exam_task_id = e.exam_task_id
LEFT JOIN ods_wn_ris.exam_diag_treat_result x ON x.exam_diag_treat_id = dt.exam_diag_treat_id
LEFT JOIN ods_wn_ris.instrument i ON i.instid = e.exam_equipment_id
LEFT JOIN ods_wn_ris.exam_encounter en ON en.exam_encounter_id = e.exam_encounter_id
AND en.hospital_soid = e.hospital_soid
LEFT JOIN ods_wn_ris.exam_task prev ON prev.patient_no = e.patient_no
AND prev.hospital_soid = e.hospital_soid
WHERE e.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR er.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR dt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR x.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR en.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR prev.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR EXISTS (
SELECT 1
FROM ods_win60.person person
WHERE person.biz_role_id = en.biz_role_id
AND person.hospital_soid = en.hospital_soid
AND person.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_nm_rpt_nm_1_key ON tmp.tmp_medtech_qctag_rpt_nm_main (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_main;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_0_active;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_02_0_active
(
exam_report_id numeric(19,
    0),
exam_task_id numeric(19,
    0),
system_source_no character varying(32),
writer_by numeric(19,
    0),
writer_no character varying(32),
writer_name character varying(32),
write_at timestamp without time zone,
reporter_by numeric(19,
    0),
reporter_no character varying(32),
reporter_name character varying(32),
report_at timestamp without time zone,
reviewer_by numeric(19,
    0),
reviewer_no character varying(32),
reviewer_name character varying(32),
review_at timestamp without time zone,
second_reviewer_by numeric(19,
    0),
second_reviewer_no character varying(32),
second_reviewer_name character varying(32),
second_review_at timestamp without time zone,
publisher_by numeric(19,
    0),
publisher_name character varying(32),
public_at timestamp without time zone,
observation_text text,
observation_html text,
exam_findings_plain_text text,
exam_findings_rich_text text,
exam_conclusion_plain_text text,
exam_conclusion_rich_text text,
neg_pos_code character varying(10),
exam_contagion_type character varying(50),
dem_4 character varying(500),
dem_5 character varying(500),
dem_6 character varying(500),
hospital_soid numeric(19,
    0),
hospital_name character varying(128),
is_del integer,
created_at timestamp without time zone,
created_by numeric(19,
    0),
created_name character varying(64),
modified_at timestamp without time zone,
modified_by numeric(19,
    0),
modified_name character varying(64),
recovery_by numeric(19,
    0),
recovery_name character varying(64),
recovery_no character varying(32),
recovery_at timestamp without time zone,
recovery_reason character varying(500),
recovery_desc character varying(1000),
recorder_by numeric(19,
    0),
recorder_name character varying(32),
recorder_no character varying(32),
first_report_open_at timestamp without time zone,
first_review_open_at timestamp without time zone,
consultant_by numeric(19,
    0),
consultant_name character varying(64),
consultant_no character varying(32),
report_quality character varying(32),
film_quality character varying(32),
lake_modified_at timestamp without time zone,
lake_del_flag integer
)
DISTRIBUTED BY (exam_report_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_02_0_active
(
exam_report_id,
exam_task_id,
system_source_no,
writer_by,
writer_no,
writer_name,
write_at,
reporter_by,
reporter_no,
reporter_name,
report_at,
reviewer_by,
reviewer_no,
reviewer_name,
review_at,
second_reviewer_by,
second_reviewer_no,
second_reviewer_name,
second_review_at,
publisher_by,
publisher_name,
public_at,
observation_text,
observation_html,
exam_findings_plain_text,
exam_findings_rich_text,
exam_conclusion_plain_text,
exam_conclusion_rich_text,
neg_pos_code,
exam_contagion_type,
dem_4,
dem_5,
dem_6,
hospital_soid,
hospital_name,
is_del,
created_at,
created_by,
created_name,
modified_at,
modified_by,
modified_name,
recovery_by,
recovery_name,
recovery_no,
recovery_at,
recovery_reason,
recovery_desc,
recorder_by,
recorder_name,
recorder_no,
first_report_open_at,
first_review_open_at,
consultant_by,
consultant_name,
consultant_no,
report_quality,
film_quality,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT
a.exam_report_id,
a.exam_task_id,
a.system_source_no,
a.writer_by,
a.writer_no,
a.writer_name,
a.write_at,
a.reporter_by,
a.reporter_no,
a.reporter_name,
a.report_at,
a.reviewer_by,
a.reviewer_no,
a.reviewer_name,
a.review_at,
a.second_reviewer_by,
a.second_reviewer_no,
a.second_reviewer_name,
a.second_review_at,
a.publisher_by,
a.publisher_name,
a.public_at,
a.observation_text,
a.observation_html,
a.exam_findings_plain_text,
a.exam_findings_rich_text,
a.exam_conclusion_plain_text,
a.exam_conclusion_rich_text,
a.neg_pos_code,
a.exam_contagion_type,
a.dem_4,
a.dem_5,
a.dem_6,
a.hospital_soid,
a.hospital_name,
a.is_del,
a.created_at,
a.created_by,
a.created_name,
a.modified_at,
a.modified_by,
a.modified_name,
a.recovery_by,
a.recovery_name,
a.recovery_no,
a.recovery_at,
a.recovery_reason,
a.recovery_desc,
a.recorder_by,
a.recorder_name,
a.recorder_no,
a.first_report_open_at,
a.first_review_open_at,
a.consultant_by,
a.consultant_name,
a.consultant_no,
a.report_quality,
a.film_quality,
a.lake_modified_at,
a.lake_del_flag
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_report a ON a.exam_task_id = changed.exam_task_id
WHERE COALESCE(a.is_del,
    0) = 0
;
CREATE INDEX idx_nm_rpt_nm_2_key ON tmp.tmp_medtech_qctag_rpt_nm_02_0_active (exam_report_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_02_0_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_1_active;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_02_1_active
(
exam_diag_treat_id numeric(19,
    0),
exam_task_id numeric(19,
    0),
diag_treat_status_no character varying(256),
seq_no integer,
is_del integer,
created_at timestamp without time zone,
created_by numeric(19,
    0),
created_name character varying(64),
modified_at timestamp without time zone,
modified_by numeric(19,
    0),
modified_name character varying(64),
hospital_soid numeric(19,
    0),
hospital_name character varying(64),
system_source_no character varying(64),
lake_modified_at timestamp without time zone,
lake_del_flag integer
)
DISTRIBUTED BY (exam_diag_treat_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_02_1_active
(
exam_diag_treat_id,
exam_task_id,
diag_treat_status_no,
seq_no,
is_del,
created_at,
created_by,
created_name,
modified_at,
modified_by,
modified_name,
hospital_soid,
hospital_name,
system_source_no,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT
a.exam_diag_treat_id,
a.exam_task_id,
a.diag_treat_status_no,
a.seq_no,
a.is_del,
a.created_at,
a.created_by,
a.created_name,
a.modified_at,
a.modified_by,
a.modified_name,
a.hospital_soid,
a.hospital_name,
a.system_source_no,
a.lake_modified_at,
a.lake_del_flag
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_diag_treat a ON a.exam_task_id = changed.exam_task_id
WHERE COALESCE(a.is_del,
    0) = 0
;
CREATE INDEX idx_nm_rpt_nm_3_key ON tmp.tmp_medtech_qctag_rpt_nm_02_1_active (exam_diag_treat_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_02_1_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_2_active;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_02_2_active
(
exam_diag_treat_result_id numeric(19,
    0),
exam_diag_treat_id numeric(19,
    0),
exam_element_item_id numeric(19,
    0),
diag_treat_item_no character varying(32),
seq_no integer,
diag_treat_item_name character varying(128),
is_del integer,
diag_treat_item_result_no character varying(32),
created_at timestamp without time zone,
diag_treat_item_result character varying(128),
created_by numeric(19,
    0),
created_name character varying(64),
modified_at timestamp without time zone,
modified_by numeric(19,
    0),
modified_name character varying(64),
hospital_soid numeric(19,
    0),
hospital_name character varying(64),
system_source_no character varying(64),
lake_modified_at timestamp without time zone,
lake_del_flag integer,
result_clean text
)
DISTRIBUTED BY (exam_diag_treat_result_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_02_2_active
(
exam_diag_treat_result_id,
exam_diag_treat_id,
exam_element_item_id,
diag_treat_item_no,
seq_no,
diag_treat_item_name,
is_del,
diag_treat_item_result_no,
created_at,
diag_treat_item_result,
created_by,
created_name,
modified_at,
modified_by,
modified_name,
hospital_soid,
hospital_name,
system_source_no,
lake_modified_at,
lake_del_flag,
result_clean
)
SELECT DISTINCT
a.exam_diag_treat_result_id,
a.exam_diag_treat_id,
a.exam_element_item_id,
a.diag_treat_item_no,
a.seq_no,
a.diag_treat_item_name,
a.is_del,
a.diag_treat_item_result_no,
a.created_at,
a.diag_treat_item_result,
a.created_by,
a.created_name,
a.modified_at,
a.modified_by,
a.modified_name,
a.hospital_soid,
a.hospital_name,
a.system_source_no,
a.lake_modified_at,
a.lake_del_flag,
REPLACE(a.diag_treat_item_result,
     '"',
     '') AS result_clean
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_diag_treat parent ON parent.exam_task_id = changed.exam_task_id
JOIN ods_wn_ris.exam_diag_treat_result a ON a.exam_diag_treat_id = parent.exam_diag_treat_id
WHERE COALESCE(a.is_del,
    0) = 0
;
CREATE INDEX idx_nm_rpt_nm_4_key ON tmp.tmp_medtech_qctag_rpt_nm_02_2_active (exam_diag_treat_result_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_02_2_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_3_active;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_02_3_active
(
instid integer,
instcode character varying(20),
instname character varying(40),
subsyscode character varying(20),
examcode integer,
graphflag character(1),
execdept character varying(12),
modality character varying(100),
instorder integer,
hospitalcode character varying(50),
parentinstid character varying(50),
lake_modified_at timestamp(6) without time zone,
lake_del_flag integer
)
DISTRIBUTED BY (instid);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_02_3_active
(
instid,
instcode,
instname,
subsyscode,
examcode,
graphflag,
execdept,
modality,
instorder,
hospitalcode,
parentinstid,
lake_modified_at,
lake_del_flag
)
SELECT DISTINCT
a.instid,
a.instcode,
a.instname,
a.subsyscode,
a.examcode,
a.graphflag,
a.execdept,
a.modality,
a.instorder,
a.hospitalcode,
a.parentinstid,
a.lake_modified_at,
a.lake_del_flag
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task parent ON parent.exam_task_id = changed.exam_task_id
JOIN ods_wn_ris.instrument a ON a.instid = parent.exam_equipment_id
WHERE COALESCE(a.lake_del_flag,
    0) = 0
;
CREATE INDEX idx_nm_rpt_nm_5_key ON tmp.tmp_medtech_qctag_rpt_nm_02_3_active (instid);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_02_3_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_03_org_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_03_org_keys
(
exam_task_id numeric(19,
    0),
area_code character varying,
hospital_soid numeric(19,
    0),
person_id varchar(64)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_03_org_keys
(
exam_task_id,
area_code,
hospital_soid,
person_id
)
SELECT
e.exam_task_id,
CAST(e.source_hospital_soid AS varchar) AS area_code,
e.hospital_soid,
CASE 
WHEN COUNT(DISTINCT person.person_id) = 1
THEN CAST(MIN(person.person_id) AS varchar) 
END AS person_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN ods_wn_ris.exam_encounter en
ON en.exam_encounter_id = e.exam_encounter_id
AND en.hospital_soid = e.hospital_soid
AND en.is_del = 0
LEFT JOIN ods_win60.person person
ON person.biz_role_id = en.biz_role_id
AND person.hospital_soid = en.hospital_soid
AND person.is_del = 0
AND 
CASE 
WHEN person.lake_del_flag IS NULL 
THEN TRUE 
ELSE person.lake_del_flag = 0 
END
GROUP BY e.exam_task_id,
     e.source_hospital_soid,
     e.hospital_soid
;
CREATE INDEX idx_nm_rpt_nm_6_key ON tmp.tmp_medtech_qctag_rpt_nm_03_org_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_03_org_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_01_elements;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_01_elements
(
exam_task_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_01_elements
(
exam_task_id
)
SELECT dt.exam_task_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_diag_treat dt ON dt.exam_task_id = changed.exam_task_id
JOIN ods_wn_ris.exam_diag_treat_result x ON x.exam_diag_treat_id = dt.exam_diag_treat_id
WHERE COALESCE(dt.is_del,
    0) = 0 
AND COALESCE(x.is_del,
    0) = 0
GROUP BY dt.exam_task_id
HAVING COUNT(DISTINCT x.diag_treat_item_no) = 21
;
CREATE INDEX idx_nm_rpt_nm_7_key ON tmp.tmp_medtech_qctag_rpt_nm_01_elements (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_01_elements;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_09_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_09_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_09_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt
ON dt.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active x
ON x.exam_diag_treat_id = dt.exam_diag_treat_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND e.exam_category_no IN ('724',
     '2576')
AND x.diag_treat_item_no = 'SLQK'
AND x.result_clean IN ('外渗',
     '外漏')
;
CREATE INDEX idx_nm_rpt_nm_8_key ON tmp.tmp_medtech_qctag_rpt_nm_09_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_09_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_10_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_10_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_10_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND e.exam_category_no IN ('724',
     '2576')
;
CREATE INDEX idx_nm_rpt_nm_9_key ON tmp.tmp_medtech_qctag_rpt_nm_10_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_10_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_15_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_15_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_15_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_3_active i
ON i.instid = e.exam_equipment_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt
ON dt.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active r
ON r.exam_diag_treat_id = dt.exam_diag_treat_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND i.modality IN ('1202')
AND r.diag_treat_item_no IN ('SFWY')
AND r.diag_treat_item_result_no IN ('1')
;
CREATE INDEX idx_nm_rpt_nm_10_key ON tmp.tmp_medtech_qctag_rpt_nm_15_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_15_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_16_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_16_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_16_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_3_active i
ON i.instid = e.exam_equipment_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND i.modality IN ('1202')
;
CREATE INDEX idx_nm_rpt_nm_11_key ON tmp.tmp_medtech_qctag_rpt_nm_16_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_16_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_17_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_17_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_17_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_3_active i
ON i.instid = e.exam_equipment_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt
ON dt.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active r
ON r.exam_diag_treat_id = dt.exam_diag_treat_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND i.modality IN ('1201',
     '1203')
AND r.diag_treat_item_no IN ('SFWY')
AND r.diag_treat_item_result_no IN ('1')
;
CREATE INDEX idx_nm_rpt_nm_12_key ON tmp.tmp_medtech_qctag_rpt_nm_17_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_17_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_18_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_18_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_18_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_3_active i
ON i.instid = e.exam_equipment_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND i.modality IN ('1201',
     '1203')
;
CREATE INDEX idx_nm_rpt_nm_13_key ON tmp.tmp_medtech_qctag_rpt_nm_18_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_18_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_19_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_19_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_19_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt_dx
ON dt_dx.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active dx
ON dx.exam_diag_treat_id = dt_dx.exam_diag_treat_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt_v
ON dt_v.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active v
ON v.exam_diag_treat_id = dt_v.exam_diag_treat_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND e.exam_category_no IN ('1395',
     '643')
AND dx.diag_treat_item_no = 'NM_LYMPHOMA_DIAG'
AND dx.diag_treat_item_result IN ('C81',
     'C82',
     'C83',
     'C84',
     'C85',
     'C86')
AND v.diag_treat_item_no = 'NM_DEAUVILLE'
AND v.diag_treat_item_result IN ('1',
     '2',
     '3',
     '4',
     '5',
     'X')
;
CREATE INDEX idx_nm_rpt_nm_14_key ON tmp.tmp_medtech_qctag_rpt_nm_19_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_19_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_20_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_20_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_20_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt_dx
ON dt_dx.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active dx
ON dx.exam_diag_treat_id = dt_dx.exam_diag_treat_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND e.exam_category_no IN ('1395',
     '643')
AND dx.diag_treat_item_no = 'NM_LYMPHOMA_DIAG'
AND dx.diag_treat_item_result IN ('C81',
     'C82',
     'C83',
     'C84',
     'C85',
     'C86')
;
CREATE INDEX idx_nm_rpt_nm_15_key ON tmp.tmp_medtech_qctag_rpt_nm_20_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_20_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_21_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_21_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_21_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_01_elements x
ON x.exam_task_id = e.exam_task_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND e.exam_category_no IN ('643',
     '1395',
     '2')
;
CREATE INDEX idx_nm_rpt_nm_16_key ON tmp.tmp_medtech_qctag_rpt_nm_21_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_21_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_22_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_22_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_22_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND e.exam_category_no IN ('643',
     '1395',
     '2')
;
CREATE INDEX idx_nm_rpt_nm_17_key ON tmp.tmp_medtech_qctag_rpt_nm_22_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_22_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_23_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_23_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_23_metric
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT e.exam_task_id,
     er.exam_report_id
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt_p
ON dt_p.exam_task_id = e.exam_task_id
AND dt_p.hospital_soid = e.hospital_soid
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active p
ON p.exam_diag_treat_id = dt_p.exam_diag_treat_id
AND p.hospital_soid = dt_p.hospital_soid
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt_m
ON dt_m.exam_task_id = e.exam_task_id
AND dt_m.hospital_soid = e.hospital_soid
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active m
ON m.exam_diag_treat_id = dt_m.exam_diag_treat_id
AND m.hospital_soid = dt_m.hospital_soid
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND e.exam_task_status >= 50
AND e.exam_category_name ~* '(^|[^a-z0-9])18[[:space:]-]*f[[:space:]-]*fdg([^a-z0-9]|$)'
AND e.exam_category_name ~* '(^|[^a-z0-9])pet[[:space:]/-]*ct([^a-z0-9]|$)'
AND e.encounter_type_no IN ('138138',
     '138139',
     '145235')
AND NOT EXISTS (
SELECT 1
FROM ods_wn_ris.exam_task prev
WHERE prev.patient_no = e.patient_no
AND prev.hospital_soid = e.hospital_soid
AND prev.exam_category_name ~* '(^|[^a-z0-9])18[[:space:]-]*f[[:space:]-]*fdg([^a-z0-9]|$)'
AND prev.exam_category_name ~* '(^|[^a-z0-9])pet[[:space:]/-]*ct([^a-z0-9]|$)'
AND COALESCE(prev.lake_del_flag,
     0) = 0
AND COALESCE(prev.exam_completion_at,
     prev.register_at,
     prev.apply_at)
< COALESCE(e.exam_completion_at,
     e.register_at,
     e.apply_at)
)
AND p.diag_treat_item_no = 'NM_PATH_RESULT'
AND p.diag_treat_item_result_no = '1'
AND m.diag_treat_item_no = 'NM_PATH_CONCORD'
AND m.diag_treat_item_result_no = '1'
;
CREATE INDEX idx_nm_rpt_nm_18_key ON tmp.tmp_medtech_qctag_rpt_nm_23_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_23_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_24_metric;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_24_metric
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
fdg_petct_flag varchar(8),
hosp_first_exam_flag varchar(8),
path_exist_flag varchar(8)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_24_metric
(
exam_task_id,
exam_report_id,
hospital_soid,
fdg_petct_flag,
hosp_first_exam_flag,
path_exist_flag
)
SELECT
e.exam_task_id,
er.exam_report_id,
e.hospital_soid,
CASE 
WHEN e.exam_task_status >= 50 
AND e.exam_category_name ~* '(^|[^a-z0-9])18[[:space:]-]*f[[:space:]-]*fdg([^a-z0-9]|$)'
AND e.exam_category_name ~* '(^|[^a-z0-9])pet[[:space:]/-]*ct([^a-z0-9]|$)'
THEN '98175' 
ELSE '98176' 
END AS fdg_petct_flag,
CASE
WHEN e.exam_task_status >= 50
AND e.exam_category_name ~* '(^|[^a-z0-9])18[[:space:]-]*f[[:space:]-]*fdg([^a-z0-9]|$)'
AND e.exam_category_name ~* '(^|[^a-z0-9])pet[[:space:]/-]*ct([^a-z0-9]|$)'
AND e.encounter_type_no IN ('138138',
     '138139',
     '145235')
AND NULLIF(BTRIM(e.patient_no),
     '') IS NOT NULL
AND COALESCE(e.exam_completion_at,
     e.register_at,
     e.apply_at) IS NOT NULL
AND NOT EXISTS (
SELECT 1
FROM ods_wn_ris.exam_task prev
WHERE prev.patient_no = e.patient_no
AND prev.hospital_soid = e.hospital_soid
AND prev.exam_category_name ~* '(^|[^a-z0-9])18[[:space:]-]*f[[:space:]-]*fdg([^a-z0-9]|$)'
AND prev.exam_category_name ~* '(^|[^a-z0-9])pet[[:space:]/-]*ct([^a-z0-9]|$)'
AND COALESCE(prev.lake_del_flag,
     0) = 0
AND COALESCE(prev.exam_completion_at,
     prev.register_at,
     prev.apply_at)
< COALESCE(e.exam_completion_at,
     e.register_at,
     e.apply_at)
)
THEN '98175' 
ELSE '98176'
END AS hosp_first_exam_flag,
CASE
WHEN MAX(
CASE 
WHEN p.diag_treat_item_result_no = '1' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98175'
WHEN MAX(
CASE 
WHEN p.diag_treat_item_result_no = '0' 
THEN 1 
ELSE 0 
END) = 1 
THEN '98176'
END AS path_exist_flag
FROM tmp.tmp_medtech_qctag_rpt_nm_main changed
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = changed.exam_task_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_02_0_active er
ON er.exam_task_id = e.exam_task_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_1_active dt
ON dt.exam_task_id = e.exam_task_id
AND dt.hospital_soid = e.hospital_soid
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_02_2_active p
ON p.exam_diag_treat_id = dt.exam_diag_treat_id
AND p.hospital_soid = dt.hospital_soid
AND p.diag_treat_item_no = 'NM_PATH_RESULT'
WHERE COALESCE(e.lake_del_flag,
     0) = 0
AND (er.hospital_soid = e.hospital_soid 
OR er.hospital_soid IS NULL)
GROUP BY e.exam_task_id,
     er.exam_report_id,
     e.hospital_soid,
     e.exam_task_status,
e.exam_category_name,
     e.encounter_type_no,
     e.patient_no,
e.exam_completion_at,
     e.register_at,
     e.apply_at
;
CREATE INDEX idx_nm_rpt_nm_19_key ON tmp.tmp_medtech_qctag_rpt_nm_24_metric (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_24_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_09_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_09_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_09_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_09_metric
;
CREATE INDEX idx_nm_rpt_nm_20_key ON tmp.tmp_medtech_qctag_rpt_nm_09_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_09_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_10_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_10_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_10_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_10_metric
;
CREATE INDEX idx_nm_rpt_nm_21_key ON tmp.tmp_medtech_qctag_rpt_nm_10_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_10_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_15_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_15_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_15_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_15_metric
;
CREATE INDEX idx_nm_rpt_nm_22_key ON tmp.tmp_medtech_qctag_rpt_nm_15_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_15_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_16_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_16_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_16_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_16_metric
;
CREATE INDEX idx_nm_rpt_nm_23_key ON tmp.tmp_medtech_qctag_rpt_nm_16_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_16_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_17_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_17_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_17_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_17_metric
;
CREATE INDEX idx_nm_rpt_nm_24_key ON tmp.tmp_medtech_qctag_rpt_nm_17_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_17_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_18_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_18_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_18_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_18_metric
;
CREATE INDEX idx_nm_rpt_nm_25_key ON tmp.tmp_medtech_qctag_rpt_nm_18_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_18_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_19_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_19_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_19_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_19_metric
;
CREATE INDEX idx_nm_rpt_nm_26_key ON tmp.tmp_medtech_qctag_rpt_nm_19_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_19_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_20_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_20_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_20_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_20_metric
;
CREATE INDEX idx_nm_rpt_nm_27_key ON tmp.tmp_medtech_qctag_rpt_nm_20_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_20_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_21_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_21_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_21_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_21_metric
;
CREATE INDEX idx_nm_rpt_nm_28_key ON tmp.tmp_medtech_qctag_rpt_nm_21_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_21_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_22_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_22_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_22_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_22_metric
;
CREATE INDEX idx_nm_rpt_nm_29_key ON tmp.tmp_medtech_qctag_rpt_nm_22_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_22_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_23_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_23_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_23_keys
(
exam_task_id,
exam_report_id
)
SELECT DISTINCT exam_task_id,
     exam_report_id 
FROM tmp.tmp_medtech_qctag_rpt_nm_23_metric
;
CREATE INDEX idx_nm_rpt_nm_30_key ON tmp.tmp_medtech_qctag_rpt_nm_23_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_23_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_24_keys;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_24_keys
(
exam_task_id numeric(19,
    0),
exam_report_id numeric(19,
    0),
hospital_soid numeric(19,
    0),
fdg_petct_flag varchar(8),
hosp_first_exam_flag varchar(8),
path_exist_flag varchar(8)
)
DISTRIBUTED BY (exam_task_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_24_keys
(
exam_task_id,
exam_report_id,
hospital_soid,
fdg_petct_flag,
hosp_first_exam_flag,
path_exist_flag
)
SELECT DISTINCT exam_task_id,
     exam_report_id,
     hospital_soid,
fdg_petct_flag,
     hosp_first_exam_flag,
     path_exist_flag
FROM tmp.tmp_medtech_qctag_rpt_nm_24_metric
;
CREATE INDEX idx_nm_rpt_nm_31_key ON tmp.tmp_medtech_qctag_rpt_nm_24_keys (exam_task_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_24_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_90_values;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_90_values
(
sys_soid character varying,
hosp_scope_soid character varying,
hospital_soid character varying(255),
is_del smallint,
current_status character varying,
created_at timestamp without time zone,
modified_at timestamp without time zone,
sys_data_source character varying,
is_sync character varying,
local_created_at timestamp without time zone,
local_modified_at timestamp without time zone,
source_table_created_at character varying,
local_table_created_at character varying,
medtech_rpt_id character varying,
medtech_rpt_no character varying,
encounter_id character varying(64),
encounter_type_code varchar(64),
encounter_type_no varchar(64),
encounter_type_name varchar(128),
person_id varchar(64),
full_name character varying(128),
birth_date date,
gender_code character varying,
gender_no character varying(256),
gender_name character varying(512),
ward_id character varying,
ward_no character varying(64),
ward_name character varying(50),
dept_id character varying,
dept_no character varying(64),
dept_name character varying(50),
exam_name character varying(50),
exam_category_no character varying(50),
exam_category_name character varying(50),
exam_start_at timestamp without time zone,
exam_end_at timestamp without time zone,
report_at timestamp without time zone,
nm_bone_scint_flag text,
nm_rad_pharm_extrav_flag text,
nm_spect_exam_flag text,
nm_spect_img_qc_flag text,
nm_petct_exam_flag text,
nm_petct_img_qc_flag text,
nm_fdg_petct_flag text,
nm_lymphoma_dx_flag text,
nm_deauville_score_flag text,
nm_petct_rpt_elem_comp_flag text,
nm_hosp_first_exam_flag text,
nm_path_exist_flag text,
nm_rpt_path_concord_flag text,
nm_exam_flag text
)
DISTRIBUTED BY (medtech_rpt_id);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_90_values
(
sys_soid,
hosp_scope_soid,
hospital_soid,
is_del,
current_status,
created_at,
modified_at,
sys_data_source,
is_sync,
local_created_at,
local_modified_at,
source_table_created_at,
local_table_created_at,
medtech_rpt_id,
medtech_rpt_no,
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
ward_id,
ward_no,
ward_name,
dept_id,
dept_no,
dept_name,
exam_name,
exam_category_no,
exam_category_name,
exam_start_at,
exam_end_at,
report_at,
nm_bone_scint_flag,
nm_rad_pharm_extrav_flag,
nm_spect_exam_flag,
nm_spect_img_qc_flag,
nm_petct_exam_flag,
nm_petct_img_qc_flag,
nm_fdg_petct_flag,
nm_lymphoma_dx_flag,
nm_deauville_score_flag,
nm_petct_rpt_elem_comp_flag,
nm_hosp_first_exam_flag,
nm_path_exist_flag,
nm_rpt_path_concord_flag,
nm_exam_flag
)
SELECT
CAST('WIN60' AS varchar) AS sys_soid,
CAST(COALESCE(org.id,
     '1') AS varchar) AS hosp_scope_soid,
CAST(hos.id AS varchar) AS hospital_soid,
CAST(0 AS smallint) AS is_del,
CAST('1' AS varchar) AS current_status,
er.created_at AS created_at,
er.modified_at AS modified_at,
CAST('EXAM_REPORT' AS varchar) AS sys_data_source,
CAST('0' AS varchar) AS is_sync,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_created_at,
CAST(CURRENT_TIMESTAMP AS timestamp) AS local_modified_at,
CAST(er.lake_modified_at AS varchar) AS source_table_created_at,
CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at,
CAST(er.exam_report_id AS varchar) AS medtech_rpt_id,
CAST(e.exam_task_id AS varchar) AS medtech_rpt_no,
en.encounter_no AS encounter_id,
NULLIF(BTRIM(e.encounter_type_no),
     '') AS encounter_type_code,
visit_type.value_no AS encounter_type_no,
visit_type.value_desc AS encounter_type_name,
ok.person_id AS person_id,
e.full_name AS full_name,
CAST(e.birth_date AS date) AS birth_date,
CAST(e.gender_code AS varchar) AS gender_code,
g.value_no AS gender_no,
g.value_desc AS gender_name,
CAST(e.ward_id AS varchar) AS ward_id,
e.ward_no AS ward_no,
e.ward_name AS ward_name,
CAST(e.apply_dept_id AS varchar) AS dept_id,
e.apply_dept_no AS dept_no,
e.apply_dept_name AS dept_name,
e.exam_category_name AS exam_name,
e.exam_category_no AS exam_category_no,
e.exam_category_name AS exam_category_name,
e.exam_start_at AS exam_start_at,
e.exam_completion_at AS exam_end_at,
er.public_at AS report_at,
CASE 
WHEN m10.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_bone_scint_flag,
CASE 
WHEN m9.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_rad_pharm_extrav_flag,
CASE 
WHEN m16.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_spect_exam_flag,
CASE 
WHEN m15.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_spect_img_qc_flag,
CASE 
WHEN m22.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_petct_exam_flag,
CASE 
WHEN m17.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_petct_img_qc_flag,
COALESCE(m24.fdg_petct_flag,
     '98176') AS nm_fdg_petct_flag,
CASE 
WHEN m20.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_lymphoma_dx_flag,
CASE 
WHEN m19.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_deauville_score_flag,
CASE 
WHEN m21.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_petct_rpt_elem_comp_flag,
COALESCE(m24.hosp_first_exam_flag,
     '98176') AS nm_hosp_first_exam_flag,
m24.path_exist_flag AS nm_path_exist_flag,
CASE 
WHEN m23.exam_report_id IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS nm_rpt_path_concord_flag,
CASE 
WHEN m10.exam_report_id IS NOT NULL 
OR m16.exam_report_id IS NOT NULL 
OR m18.exam_report_id IS NOT NULL 
OR m20.exam_report_id IS NOT NULL 
OR m22.exam_report_id IS NOT NULL 
OR m24.fdg_petct_flag = '98175' 
THEN '98175' 
ELSE '98176' 
END AS nm_exam_flag
FROM tmp.tmp_medtech_qctag_rpt_nm_main k
JOIN ods_wn_ris.exam_task e ON e.exam_task_id = k.exam_task_id
JOIN ods_wn_ris.exam_report er ON er.exam_task_id = e.exam_task_id
LEFT JOIN ods_wn_ris.exam_encounter en ON en.exam_encounter_id = e.exam_encounter_id 
AND en.is_del = 0
AND en.hospital_soid = e.hospital_soid
LEFT JOIN public.value_set visit_type
ON e.encounter_type_no = visit_type.value_id
AND visit_type.code_system_id = '97746'
AND visit_type.is_del = 0
LEFT JOIN public.value_set g ON CAST(e.gender_code AS varchar) = g.value_id
JOIN tmp.tmp_medtech_qctag_rpt_nm_03_org_keys ok ON ok.exam_task_id = e.exam_task_id
AND ok.hospital_soid IS NOT DISTINCT 
FROM e.hospital_soid
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_09_keys m9 ON m9.exam_task_id = e.exam_task_id 
AND m9.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_10_keys m10 ON m10.exam_task_id = e.exam_task_id 
AND m10.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_15_keys m15 ON m15.exam_task_id = e.exam_task_id 
AND m15.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_16_keys m16 ON m16.exam_task_id = e.exam_task_id 
AND m16.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_17_keys m17 ON m17.exam_task_id = e.exam_task_id 
AND m17.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_18_keys m18 ON m18.exam_task_id = e.exam_task_id 
AND m18.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_19_keys m19 ON m19.exam_task_id = e.exam_task_id 
AND m19.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_20_keys m20 ON m20.exam_task_id = e.exam_task_id 
AND m20.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_21_keys m21 ON m21.exam_task_id = e.exam_task_id 
AND m21.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_22_keys m22 ON m22.exam_task_id = e.exam_task_id 
AND m22.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_23_keys m23 ON m23.exam_task_id = e.exam_task_id 
AND m23.exam_report_id = er.exam_report_id
LEFT JOIN tmp.tmp_medtech_qctag_rpt_nm_24_keys m24 ON m24.exam_task_id = e.exam_task_id 
AND m24.exam_report_id = er.exam_report_id
AND m24.hospital_soid = e.hospital_soid
LEFT JOIN public.basedata_organization org ON CAST(e.hospital_soid AS varchar) = org.code 
AND org.is_del = '0'
LEFT JOIN public.basedata_organization hos ON ok.area_code = hos.code 
AND hos.is_del = '0'
WHERE COALESCE(e.lake_del_flag,
    0) = 0 
AND COALESCE(er.is_del,
    0) = 0
AND (m10.exam_report_id IS NOT NULL 
OR m16.exam_report_id IS NOT NULL 
OR m18.exam_report_id IS NOT NULL 
OR m20.exam_report_id IS NOT NULL 
OR m22.exam_report_id IS NOT NULL 
OR m24.fdg_petct_flag = '98175')
;
CREATE INDEX idx_nm_rpt_nm_32_key ON tmp.tmp_medtech_qctag_rpt_nm_90_values (medtech_rpt_id);
ANALYZE tmp.tmp_medtech_qctag_rpt_nm_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_99_final;
CREATE TABLE tmp.tmp_medtech_qctag_rpt_nm_99_final
(
medtech_rpt_id character varying(64) NOT NULL,
medtech_rpt_no character varying(64),
encounter_id character varying(64),
encounter_type_code character varying(64),
encounter_type_no character varying(64),
encounter_type_name character varying(128),
person_id character varying(64),
full_name character varying(128),
birth_date date,
gender_code character varying(64),
gender_no character varying(64),
gender_name character varying(128),
ward_id character varying(64),
ward_no character varying(32),
ward_name character varying(64),
dept_id character varying(64),
dept_no character varying(32),
dept_name character varying(64),
exam_name character varying(128),
exam_category_no character varying(64),
exam_category_name character varying(128),
nm_exam_flag character varying(8),
nm_fdg_petct_flag character varying(8),
nm_petct_exam_flag character varying(8),
nm_spect_exam_flag character varying(8),
nm_bone_scint_flag character varying(8),
exam_start_at timestamp without time zone,
exam_end_at timestamp without time zone,
abnormal_flag character varying(8),
critical_flag character varying(8),
critical_at timestamp without time zone,
critical_circulate_flag character varying(8),
critical_circulate_at timestamp without time zone,
critical_circulate_in10m_flag character varying(8),
positive_flag character varying(8),
emg_order_flag character varying(8),
emg_2h_complete_flag character varying(8),
report_at timestamp without time zone,
rpt_write_std_flag character varying(8),
nm_hosp_first_exam_flag character varying(8),
nm_deauville_score_flag character varying(8),
nm_spect_img_qc_flag character varying(8),
nm_petct_img_qc_flag character varying(8),
nm_petct_rpt_elem_comp_flag character varying(8),
nm_path_exist_flag character varying(8),
nm_rpt_path_concord_flag character varying(8),
nm_lymphoma_dx_flag character varying(8),
nm_rad_pharm_extrav_flag character varying(8),
current_status character varying(64),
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
PRIMARY KEY (medtech_rpt_id,
     sys_soid,
     hosp_scope_soid)
)
DISTRIBUTED BY (medtech_rpt_id,
     sys_soid,
     hosp_scope_soid);
INSERT INTO tmp.tmp_medtech_qctag_rpt_nm_99_final
(
medtech_rpt_id,
medtech_rpt_no,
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
ward_id,
ward_no,
ward_name,
dept_id,
dept_no,
dept_name,
exam_name,
exam_category_no,
exam_category_name,
nm_exam_flag,
nm_fdg_petct_flag,
nm_petct_exam_flag,
nm_spect_exam_flag,
nm_bone_scint_flag,
exam_start_at,
exam_end_at,
abnormal_flag,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
emg_order_flag,
emg_2h_complete_flag,
report_at,
rpt_write_std_flag,
nm_hosp_first_exam_flag,
nm_deauville_score_flag,
nm_spect_img_qc_flag,
nm_petct_img_qc_flag,
nm_petct_rpt_elem_comp_flag,
nm_path_exist_flag,
nm_rpt_path_concord_flag,
nm_lymphoma_dx_flag,
nm_rad_pharm_extrav_flag,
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
local_table_created_at
)
SELECT
CAST(v.medtech_rpt_id AS character varying(64)) AS medtech_rpt_id,
CAST(v.medtech_rpt_no AS character varying(64)) AS medtech_rpt_no,
CAST(v.encounter_id AS character varying(64)) AS encounter_id,
CAST(v.encounter_type_code AS character varying(64)) AS encounter_type_code,
CAST(v.encounter_type_no AS character varying(64)) AS encounter_type_no,
CAST(v.encounter_type_name AS character varying(128)) AS encounter_type_name,
CAST(v.person_id AS character varying(64)) AS person_id,
CAST(v.full_name AS character varying(128)) AS full_name,
CAST(v.birth_date AS date) AS birth_date,
CAST(v.gender_code AS character varying(64)) AS gender_code,
CAST(v.gender_no AS character varying(64)) AS gender_no,
CAST(v.gender_name AS character varying(128)) AS gender_name,
CAST(v.ward_id AS character varying(64)) AS ward_id,
CAST(v.ward_no AS character varying(32)) AS ward_no,
CAST(v.ward_name AS character varying(64)) AS ward_name,
CAST(v.dept_id AS character varying(64)) AS dept_id,
CAST(v.dept_no AS character varying(32)) AS dept_no,
CAST(v.dept_name AS character varying(64)) AS dept_name,
CAST(v.exam_name AS character varying(128)) AS exam_name,
CAST(v.exam_category_no AS character varying(64)) AS exam_category_no,
CAST(v.exam_category_name AS character varying(128)) AS exam_category_name,
CAST(v.nm_exam_flag AS character varying(8)) AS nm_exam_flag,
CAST(v.nm_fdg_petct_flag AS character varying(8)) AS nm_fdg_petct_flag,
CAST(v.nm_petct_exam_flag AS character varying(8)) AS nm_petct_exam_flag,
CAST(v.nm_spect_exam_flag AS character varying(8)) AS nm_spect_exam_flag,
CAST(v.nm_bone_scint_flag AS character varying(8)) AS nm_bone_scint_flag,
CAST(v.exam_start_at AS timestamp without time zone) AS exam_start_at,
CAST(v.exam_end_at AS timestamp without time zone) AS exam_end_at,
CAST(p.abnormal_flag AS character varying(8)) AS abnormal_flag,
CAST(p.critical_flag AS character varying(8)) AS critical_flag,
CAST(p.critical_at AS timestamp without time zone) AS critical_at,
CAST(p.critical_circulate_flag AS character varying(8)) AS critical_circulate_flag,
CAST(p.critical_circulate_at AS timestamp without time zone) AS critical_circulate_at,
CAST(p.critical_circulate_in10m_flag AS character varying(8)) AS critical_circulate_in10m_flag,
CAST(p.positive_flag AS character varying(8)) AS positive_flag,
CAST(p.emg_order_flag AS character varying(8)) AS emg_order_flag,
CAST(p.emg_2h_complete_flag AS character varying(8)) AS emg_2h_complete_flag,
CAST(v.report_at AS timestamp without time zone) AS report_at,
CAST(p.rpt_write_std_flag AS character varying(8)) AS rpt_write_std_flag,
CAST(v.nm_hosp_first_exam_flag AS character varying(8)) AS nm_hosp_first_exam_flag,
CAST(v.nm_deauville_score_flag AS character varying(8)) AS nm_deauville_score_flag,
CAST(v.nm_spect_img_qc_flag AS character varying(8)) AS nm_spect_img_qc_flag,
CAST(v.nm_petct_img_qc_flag AS character varying(8)) AS nm_petct_img_qc_flag,
CAST(v.nm_petct_rpt_elem_comp_flag AS character varying(8)) AS nm_petct_rpt_elem_comp_flag,
CAST(v.nm_path_exist_flag AS character varying(8)) AS nm_path_exist_flag,
CAST(v.nm_rpt_path_concord_flag AS character varying(8)) AS nm_rpt_path_concord_flag,
CAST(v.nm_lymphoma_dx_flag AS character varying(8)) AS nm_lymphoma_dx_flag,
CAST(v.nm_rad_pharm_extrav_flag AS character varying(8)) AS nm_rad_pharm_extrav_flag,
CAST(v.current_status AS character varying(64)) AS current_status,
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
WHEN p.medtech_rpt_id IS NOT NULL 
THEN p.local_created_at 
ELSE v.local_created_at 
END AS timestamp without time zone) AS local_created_at,
CAST(v.local_modified_at AS timestamp without time zone) AS local_modified_at,
CAST(v.source_table_created_at AS character varying(64)) AS source_table_created_at,
CAST(v.local_table_created_at AS character varying(64)) AS local_table_created_at
FROM tmp.tmp_medtech_qctag_rpt_nm_90_values v
LEFT JOIN public.medtech_qctag_rpt_nm p
ON p.medtech_rpt_id = v.medtech_rpt_id 
AND p.sys_soid = v.sys_soid 
AND p.hosp_scope_soid = v.hosp_scope_soid
;
DELETE 
FROM public.medtech_qctag_rpt_nm t
USING tmp.tmp_medtech_qctag_rpt_nm_99_final f
WHERE t.medtech_rpt_id = f.medtech_rpt_id 
AND t.sys_soid = f.sys_soid 
AND t.hosp_scope_soid = f.hosp_scope_soid
;
INSERT INTO public.medtech_qctag_rpt_nm
(
medtech_rpt_id,
medtech_rpt_no,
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
ward_id,
ward_no,
ward_name,
dept_id,
dept_no,
dept_name,
exam_name,
exam_category_no,
exam_category_name,
nm_exam_flag,
nm_fdg_petct_flag,
nm_petct_exam_flag,
nm_spect_exam_flag,
nm_bone_scint_flag,
exam_start_at,
exam_end_at,
abnormal_flag,
critical_flag,
critical_at,
critical_circulate_flag,
critical_circulate_at,
critical_circulate_in10m_flag,
positive_flag,
emg_order_flag,
emg_2h_complete_flag,
report_at,
rpt_write_std_flag,
nm_hosp_first_exam_flag,
nm_deauville_score_flag,
nm_spect_img_qc_flag,
nm_petct_img_qc_flag,
nm_petct_rpt_elem_comp_flag,
nm_path_exist_flag,
nm_rpt_path_concord_flag,
nm_lymphoma_dx_flag,
nm_rad_pharm_extrav_flag,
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
local_table_created_at
)
SELECT
f.medtech_rpt_id,
     -- 医技报告标识
f.medtech_rpt_no,
     -- 医技报告单号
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
f.ward_id,
     -- 所属病区标识
f.ward_no,
     -- 所属病区编码
f.ward_name,
     -- 所属病区名称
f.dept_id,
     -- 所属科室标识
f.dept_no,
     -- 所属科室编码
f.dept_name,
     -- 所属科室名称
f.exam_name,
     -- 检查名称
f.exam_category_no,
     -- 检查类别编码
f.exam_category_name,
     -- 检查类别名称
f.nm_exam_flag,
     -- 核医学检查业务标志
f.nm_fdg_petct_flag,
     -- 18F-FDG PET/CT检查类型标志
f.nm_petct_exam_flag,
     -- PET/CT 检查类型标志
f.nm_spect_exam_flag,
     -- SPECT 检查类型标志
f.nm_bone_scint_flag,
     -- 核医学全身骨显像检查标志
f.exam_start_at,
     -- 检查开始时间
f.exam_end_at,
     -- 检查结束时间
f.abnormal_flag,
     -- 异常标志
f.critical_flag,
     -- 危急标志
f.critical_at,
     -- 危急值发现时间
f.critical_circulate_flag,
     -- 危急值通报标志
f.critical_circulate_at,
     -- 危急值通报时间
f.critical_circulate_in10m_flag,
     -- 危急值10分钟内通报标志
f.positive_flag,
     -- 阳性标志
f.emg_order_flag,
     -- 急诊开单标志
f.emg_2h_complete_flag,
     -- 急诊2小时完成标志
f.report_at,
     -- 报告时间
f.rpt_write_std_flag,
     -- 报告书写规范标志
f.nm_hosp_first_exam_flag,
     -- 本院首次同类检查标志
f.nm_deauville_score_flag,
     -- 多维尔评分完成标志
f.nm_spect_img_qc_flag,
     -- SPECT图像质量合格标志
f.nm_petct_img_qc_flag,
     -- PET/CT图像质量合格标志
f.nm_petct_rpt_elem_comp_flag,
     -- PET/CT报告要素完整标志
f.nm_path_exist_flag,
     -- 有病理结果标志
f.nm_rpt_path_concord_flag,
     -- 检查报告与病理符合标志
f.nm_lymphoma_dx_flag,
     -- 淋巴瘤诊断标志
f.nm_rad_pharm_extrav_flag,
     -- 核医学放射性药物静脉外渗标志
f.current_status,
     -- 当前记录状态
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
FROM tmp.tmp_medtech_qctag_rpt_nm_99_final f
;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_99_final;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_90_values;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_24_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_23_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_22_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_21_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_20_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_19_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_18_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_17_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_16_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_15_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_10_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_09_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_24_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_23_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_22_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_21_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_20_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_19_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_18_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_17_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_16_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_15_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_10_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_09_metric;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_01_elements;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_03_org_keys;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_3_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_2_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_1_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_02_0_active;
DROP TABLE IF EXISTS tmp.tmp_medtech_qctag_rpt_nm_main;
```

