# 作业: 临床营养_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500821778311407623 - NTR_QCTAG_INP_ENC_60)

目标表：PUBLIC.NTR_QCTAG_INP_ENC


```sql
-- ============================================================
-- NTR_QCTAG_INP_ENC 临床营养专业 60 HDW 抽取脚本
-- 目标表: public.NTR_QCTAG_INP_ENC （营养学专项_住院就诊记录表）
-- 指标基线: 临床营养.xlsx（Sheet1 SQL/ODS_SQL 列）
-- 源库: ods_win60.inpatient_encounter,
     inpatient_record,
     inp_patient_enc_diagnosis,
     inp_cli_order_item,
     inpatient_emr_content,
     inpatient_participant,
     employee_info；字典 public.dict_dept（入院科室编号/名称）、public.value_set（性别、就诊类型）
-- 入院科室三列同源：ADMIT_DEPT_ID/NO/NAME 均取 inpatient_encounter.adm_dept_id 及其 dict_dept 记录，不再混用 current_dept_*（当前科室只用于出院科室三列）
-- 目标库: public
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- FLAG 口径: NTR_NRS_SCREEN_FLAG / NTR_RISK_POS_FLAG / NTR_ASSESS_FLAG / NTR_TREAT_FLAG / DM_DIAG_FLAG / DM_INSULIN_TREAT_FLAG / NTR_POST_INSULIN_DOWN_FLAG 按临床营养.xlsx 口径重算
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段、公共表表达式和派生子查询。
-- 其余 10 个历史新增字段（NTR24、能量代谢、人体成分、肠内外出院口径、特医食品、匀浆、
-- CKD、营养不良、营养治疗效果）本次未提供新口径，沿用原有判定表达式，未作调整。
-- 糖尿病诊断口径说明: 按 xlsx 取出院诊断 diagnosis_type_code = '256917'，不再限定主诊断 98451。
-- ============================================================
-- ------------------------------------------------------------
-- 00 主临时表: 只保留增量重建所需的就诊 key 与机构字段
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_main;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_main
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric(19,
     0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON ie.encounter_id = dx.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
ON ie.encounter_id = ec.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_participant ip
ON ie.encounter_id = ip.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_main;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_main ON tmp.tmp_ntr_qctag_inp_enc_main
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 01 就诊基础信息: 就诊类型与性别经 public.value_set 取值域
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_01_base;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_01_base
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
NEWBORN_FLAG varchar(8),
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
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_01_base
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_FLAG,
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
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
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
SELECT DISTINCT ON (m.ENCOUNTER_ID,
     m.HOSP_SCOPE_SOID,
     m.SYS_SOID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
-- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
CAST(COALESCE(ir.person_id,
     ie.person_id) AS VARCHAR) AS PERSON_ID,
-- 患者ID
CASE
WHEN COALESCE(ie.newborn_mother_one_bed_flag,
     0) <> 0
OR ie.mother_encounter_id IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS NEWBORN_FLAG,
-- 新生儿标志
CAST(COALESCE(ir.full_name,
     ie.full_name,
     m.ENCOUNTER_ID) AS VARCHAR) AS FULL_NAME,
-- 患者姓名
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS BIRTH_DATE,
-- 出生日期
CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
-- 性别代码
gender_vs.value_no AS GENDER_NO,
-- 性别编号
gender_vs.value_desc AS GENDER_NAME,
-- 性别名称
COALESCE(ie.modified_at,
     ie.created_at,
     ie.discharged_from_hospital_at,
     ie.first_admitted_to_ward_at) AS RECORD_AT,
-- 记录时间
ie.first_admitted_to_ward_at AS ADMIT_AT,
-- 入院时间
CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
-- 入院科室ID 取 inpatient_encounter.adm_dept_id
COALESCE(CAST(adm_dd.dept_no AS VARCHAR),
     'NA') AS ADMIT_DEPT_NO,
-- 入院科室编号 与 ID 同源：adm_dept_id 经 public.dict_dept 取 dept_no，字典未命中落 NA，不回落当前科室
COALESCE(CAST(adm_dd.dept_name AS VARCHAR),
     '未知科室') AS ADMIT_DEPT_NAME,
-- 入院科室名称 与 ID 同源：adm_dept_id 经 public.dict_dept 取 dept_name
ie.discharged_from_hospital_at AS DISCHARGE_AT,
-- 出院时间
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
-- 出院科室ID
CAST(ie.current_dept_no AS VARCHAR) AS DISCH_DEPT_NO,
-- 出院科室编号
CAST(ie.current_dept_name AS VARCHAR) AS DISCH_DEPT_NAME,
-- 出院科室名称
CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
-- 主治医生ID
emp.employee_no AS ATTENDING_DOCTOR_NO,
-- 主治医生编号
emp.employee_name AS ATTENDING_DOCTOR_NAME,
-- 主治医生姓名
CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
-- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
-- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
-- 院区编号
m.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医院SOID
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 医疗机构SOID
m.SYS_SOID AS SYS_SOID,
-- 系统SOID
CAST(COALESCE(ie.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
-- 删除标志
ie.created_at AS CREATED_AT,
-- 创建时间
COALESCE(ie.modified_at,
     ie.lake_modified_at) AS MODIFIED_AT,
-- 修改时间
'WIN60' AS SYS_DATA_SOURCE,
-- 系统数据来源
'0' AS IS_SYNC,
-- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
-- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
-- 本地修改时间
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
FROM tmp.tmp_ntr_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN ods_win60.inpatient_participant ip
ON ie.encounter_id = ip.encounter_id
AND ip.is_del = 0
AND ip.inpat_participant_type_code = 1000096
LEFT JOIN ods_win60.employee_info emp
ON ip.employee_id = emp.employee_id
LEFT JOIN public.dict_dept adm_dd
ON CAST(ie.adm_dept_id AS VARCHAR) = CAST(adm_dd.dept_id AS VARCHAR)
AND adm_dd.is_del = '0'
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
ORDER BY
m.ENCOUNTER_ID,
m.HOSP_SCOPE_SOID,
m.SYS_SOID,
ip.order_num NULLS LAST,
ip.participant_at DESC NULLS LAST
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_01_base;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_01_base ON tmp.tmp_ntr_qctag_inp_enc_01_base
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 02 主诊断: 取主要诊断标志 diagnosis_pri_sec_code = 98451 的首条
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_02_dxmain;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_02_dxmain
(
ENCOUNTER_ID varchar(64),
PRIMARY_DIAG_NO varchar(64),
PRIMARY_DIAG_NAME varchar(128)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_02_dxmain
(
ENCOUNTER_ID,
PRIMARY_DIAG_NO,
PRIMARY_DIAG_NAME
)
SELECT DISTINCT ON (m.ENCOUNTER_ID)
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
CAST(dx.diagnosis_no AS VARCHAR) AS PRIMARY_DIAG_NO,
-- 主诊断编码
CAST(COALESCE(dx.diagnosis_desc,
     dx.diagnosis_prefix_name,
     dx.diagnosis_no) AS VARCHAR) AS PRIMARY_DIAG_NAME
-- 主诊断名称
FROM tmp.tmp_ntr_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_pri_sec_code = 98451
ORDER BY
m.ENCOUNTER_ID,
dx.seq_no NULLS LAST,
dx.patient_encounter_diagnosis_id
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_02_dxmain;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_02_dxmain ON tmp.tmp_ntr_qctag_inp_enc_02_dxmain
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 03 糖尿病诊断标志: 口径按 xlsx 取出院诊断 diagnosis_type_code = 256917
--    命中条件: ICD 前三位 E10-E14 或诊断名称含糖尿病
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_03_dmdiag;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_03_dmdiag
(
ENCOUNTER_ID varchar(64),
DM_DIAG_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_03_dmdiag
(
ENCOUNTER_ID,
DM_DIAG_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
CASE
WHEN MAX(
CASE
WHEN LEFT(COALESCE(dx.diagnosis_no,
     ''),
     3) IN ('E10',
     'E11',
     'E12',
     'E13',
     'E14') 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%糖尿病%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_DIAG_FLAG
-- 糖尿病诊断标志，98175=是，98176=否
FROM tmp.tmp_ntr_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
AND dx.diagnosis_type_code = 256917
GROUP BY
m.ENCOUNTER_ID
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_03_dmdiag;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_03_dmdiag ON tmp.tmp_ntr_qctag_inp_enc_03_dmdiag
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 04 住院医嘱明细: 物化有效医嘱行，供本表全部医嘱类标志共用
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_04_oisrc;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_04_oisrc
(
ENCOUNTER_ID varchar(64),
ORDER_ITEM_CONTENT varchar(1024),
NUTRITION_CATEGORY_CODE numeric(19,
     0),
PRESCRIBED_QTY numeric(24,
     6)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_04_oisrc
(
ENCOUNTER_ID,
ORDER_ITEM_CONTENT,
NUTRITION_CATEGORY_CODE,
PRESCRIBED_QTY
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
CAST(oi.order_item_content AS VARCHAR) AS ORDER_ITEM_CONTENT,
-- 医嘱项目内容
oi.nutrition_category_code AS NUTRITION_CATEGORY_CODE,
-- 营养分类代码
oi.prescribed_qty AS PRESCRIBED_QTY
-- 医嘱数量
FROM tmp.tmp_ntr_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID_NUM = oi.encounter_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_04_oisrc;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_04_oisrc ON tmp.tmp_ntr_qctag_inp_enc_04_oisrc
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 05 医嘱类标志: 前 4 个按 xlsx 口径重算，后 7 个为历史字段沿用原表达式
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_05_order;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_05_order
(
ENCOUNTER_ID varchar(64),
NTR_ASSESS_FLAG varchar(8),
NTR_TREAT_FLAG varchar(8),
DM_INSULIN_TREAT_FLAG varchar(8),
NTR_POST_INSULIN_DOWN_FLAG varchar(8),
EMM_TEST_COMP_FLAG varchar(8),
BCA_TEST_COMP_FLAG varchar(8),
PN_ORDER_FLAG varchar(8),
EN_ORDER_FLAG varchar(8),
FSMP_USE_FLAG varchar(8),
HTF_USE_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_05_order
(
ENCOUNTER_ID,
NTR_ASSESS_FLAG,
NTR_TREAT_FLAG,
DM_INSULIN_TREAT_FLAG,
NTR_POST_INSULIN_DOWN_FLAG,
EMM_TEST_COMP_FLAG,
BCA_TEST_COMP_FLAG,
PN_ORDER_FLAG,
EN_ORDER_FLAG,
FSMP_USE_FLAG,
HTF_USE_FLAG
)
SELECT
oi.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(营养评估|人体成分|间接能量|膳食评估)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_ASSESS_FLAG,
-- 营养评估完成标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(营养|肠内|肠外|膳食|\mtpn\M|\men\M)'
OR COALESCE(oi.NUTRITION_CATEGORY_CODE,
     0) <> 0 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_TREAT_FLAG,
-- 接受营养治疗标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS DM_INSULIN_TREAT_FLAG,
-- 糖尿病胰岛素治疗标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN COALESCE(oi.PRESCRIBED_QTY,
     0)
ELSE 0
END
) > 0
AND MIN(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN COALESCE(oi.PRESCRIBED_QTY,
     0)
END
) < MAX(
CASE
WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT,
     '')) ~ '(胰岛素)' 
THEN COALESCE(oi.PRESCRIBED_QTY,
     0)
END
) 
THEN '98175'
ELSE '98176'
END AS NTR_POST_INSULIN_DOWN_FLAG,
-- 营养治疗后胰岛素剂量减少标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN COALESCE(oi.ORDER_ITEM_CONTENT,
     '') ~ '(能量代谢|间接测热|间接能量)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS EMM_TEST_COMP_FLAG,
-- 完成能量代谢测定标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN COALESCE(oi.ORDER_ITEM_CONTENT,
     '') LIKE '%人体成分%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS BCA_TEST_COMP_FLAG,
-- 完成人体成分分析标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN COALESCE(oi.ORDER_ITEM_CONTENT,
     '') ~ '(肠外营养|静脉营养|全合一|脂肪乳|复方氨基酸)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS PN_ORDER_FLAG,
-- PN_ORDER_FLAG
CASE
WHEN MAX(
CASE
WHEN COALESCE(oi.ORDER_ITEM_CONTENT,
     '') ~ '(肠内营养|鼻饲|管饲|要素膳|口服营养补充)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS EN_ORDER_FLAG,
-- EN_ORDER_FLAG
CASE
WHEN MAX(
CASE
WHEN COALESCE(oi.ORDER_ITEM_CONTENT,
     '') ~ '(特殊医学用途|特医食品|全营养配方食品)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS FSMP_USE_FLAG,
-- 使用特殊医学用途配方食品标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN COALESCE(oi.ORDER_ITEM_CONTENT,
     '') LIKE '%匀浆%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS HTF_USE_FLAG
-- 使用食物匀浆标志，98175=是，98176=否
FROM tmp.tmp_ntr_qctag_inp_enc_04_oisrc oi
GROUP BY
oi.ENCOUNTER_ID
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_05_order;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_05_order ON tmp.tmp_ntr_qctag_inp_enc_05_order
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 06 病历文本: 物化有效病历正文行，供 NRS 与 24 小时筛查标志共用
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_06_ecsrc;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_06_ecsrc
(
ENCOUNTER_ID varchar(64),
EMR_TEXT text,
EMR_CREATED_AT TIMESTAMP,
ADMIT_AT TIMESTAMP
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_06_ecsrc
(
ENCOUNTER_ID,
EMR_TEXT,
EMR_CREATED_AT,
ADMIT_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
ec.inp_emr_content_plain_text AS EMR_TEXT,
-- 病历正文纯文本
ec.created_at AS EMR_CREATED_AT,
-- 病历创建时间
b.ADMIT_AT AS ADMIT_AT
-- 入院时间
FROM tmp.tmp_ntr_qctag_inp_enc_main m
INNER JOIN ods_win60.inpatient_emr_content ec
ON m.ENCOUNTER_ID_NUM = ec.encounter_id
LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_01_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
WHERE
COALESCE(ec.lake_del_flag,
     0) = 0
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_06_ecsrc;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_06_ecsrc ON tmp.tmp_ntr_qctag_inp_enc_06_ecsrc
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 07 病历文本标志: NRS 筛查与风险阳性按 xlsx 口径，24 小时筛查为历史字段
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_07_emr;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_07_emr
(
ENCOUNTER_ID varchar(64),
NTR_NRS_SCREEN_FLAG varchar(8),
NTR_RISK_POS_FLAG varchar(8),
NTR_NRS24_SCREEN_FLAG varchar(8),
NTR_EFF_TEXT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_07_emr
(
ENCOUNTER_ID,
NTR_NRS_SCREEN_FLAG,
NTR_RISK_POS_FLAG,
NTR_NRS24_SCREEN_FLAG,
NTR_EFF_TEXT_FLAG
)
SELECT
ec.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(ec.EMR_TEXT,
     '')) ~ '(营养风险筛查|nrs)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_NRS_SCREEN_FLAG,
-- 营养风险筛查完成标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(ec.EMR_TEXT,
     '')) ~ '(营养风险)'
AND LOWER(COALESCE(ec.EMR_TEXT,
     '')) ~ '(阳性|高风险|存在风险)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_RISK_POS_FLAG,
-- 营养风险阳性标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN LOWER(COALESCE(ec.EMR_TEXT,
     '')) ~ '(营养风险筛查|nrs)'
AND ec.EMR_CREATED_AT >= ec.ADMIT_AT
AND ec.EMR_CREATED_AT <= ec.ADMIT_AT + INTERVAL '24 hour' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_NRS24_SCREEN_FLAG,
-- 入院24小时内完成营养风险筛查标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN COALESCE(ec.EMR_TEXT,
     '') ~ '(营养治疗有效|营养状况改善|营养指标改善|营养状态好转)' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS NTR_EFF_TEXT_FLAG
-- NTR_EFF_TEXT_FLAG
FROM tmp.tmp_ntr_qctag_inp_enc_06_ecsrc ec
GROUP BY
ec.ENCOUNTER_ID
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_07_emr;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_07_emr ON tmp.tmp_ntr_qctag_inp_enc_07_emr
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 08 诊断类历史标志: 慢性肾脏病、营养不良，按全部住院诊断判断
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_08_newdx;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_08_newdx
(
ENCOUNTER_ID varchar(64),
CKD_DIAG_FLAG varchar(8),
MND_DIAG_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_08_newdx
(
ENCOUNTER_ID,
CKD_DIAG_FLAG,
MND_DIAG_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
CASE
WHEN MAX(
CASE
WHEN COALESCE(dx.diagnosis_no,
     '') ~ '^N18' 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%慢性肾脏病%' 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%慢性肾功能%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS CKD_DIAG_FLAG,
-- 慢性肾脏病诊断标志，98175=是，98176=否
CASE
WHEN MAX(
CASE
WHEN COALESCE(dx.diagnosis_no,
     '') ~ '^E4[0-6]' 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%营养不良%' 
THEN 1
WHEN COALESCE(dx.diagnosis_desc,
     '') LIKE '%蛋白质能量缺乏%' 
THEN 1
ELSE 0
END
) = 1 
THEN '98175'
ELSE '98176'
END AS MND_DIAG_FLAG
-- 营养不良诊断标志，98175=是，98176=否
FROM tmp.tmp_ntr_qctag_inp_enc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
COALESCE(dx.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_08_newdx;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_08_newdx ON tmp.tmp_ntr_qctag_inp_enc_08_newdx
(
ENCOUNTER_ID
);
-- ------------------------------------------------------------
-- 99 业务结果表: 汇总全部标志后写入最终临时表
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_inp_enc_99_final;
CREATE TABLE tmp.tmp_ntr_qctag_inp_enc_99_final
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
NEWBORN_FLAG varchar(8),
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
NTR_NRS_SCREEN_FLAG varchar(8),
NTR_RISK_POS_FLAG varchar(8),
NTR_ASSESS_FLAG varchar(8),
NTR_TREAT_FLAG varchar(8),
DM_DIAG_FLAG varchar(8),
DM_INSULIN_TREAT_FLAG varchar(8),
NTR_POST_INSULIN_DOWN_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSP_SCOPE_SOID varchar(64),
HOSPITAL_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL smallint,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE varchar(32),
IS_SYNC varchar(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT varchar(64),
LOCAL_TABLE_CREATED_AT varchar(64),
NTR_NRS24_SCREEN_FLAG varchar(8),
EMM_TEST_COMP_FLAG varchar(8),
BCA_TEST_COMP_FLAG varchar(8),
PN_THERAPY_DISCH_FLAG varchar(8),
EN_THERAPY_DISCH_FLAG varchar(8),
FSMP_USE_FLAG varchar(8),
HTF_USE_FLAG varchar(8),
CKD_DIAG_FLAG varchar(8),
MND_DIAG_FLAG varchar(8),
NTR_THERA_EFF_FLAG varchar(8)
);
INSERT INTO tmp.tmp_ntr_qctag_inp_enc_99_final
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_FLAG,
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
NTR_NRS_SCREEN_FLAG,
NTR_RISK_POS_FLAG,
NTR_ASSESS_FLAG,
NTR_TREAT_FLAG,
DM_DIAG_FLAG,
DM_INSULIN_TREAT_FLAG,
NTR_POST_INSULIN_DOWN_FLAG,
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
LOCAL_TABLE_CREATED_AT,
NTR_NRS24_SCREEN_FLAG,
EMM_TEST_COMP_FLAG,
BCA_TEST_COMP_FLAG,
PN_THERAPY_DISCH_FLAG,
EN_THERAPY_DISCH_FLAG,
FSMP_USE_FLAG,
HTF_USE_FLAG,
CKD_DIAG_FLAG,
MND_DIAG_FLAG,
NTR_THERA_EFF_FLAG
)
SELECT
b.ENCOUNTER_ID AS ENCOUNTER_ID,
-- 就诊ID
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
-- 就诊类型编号
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
b.PERSON_ID AS PERSON_ID,
-- 患者ID
b.NEWBORN_FLAG AS NEWBORN_FLAG,
-- 新生儿标志
b.FULL_NAME AS FULL_NAME,
-- 患者姓名
b.BIRTH_DATE AS BIRTH_DATE,
-- 出生日期
b.GENDER_CODE AS GENDER_CODE,
-- 性别代码
b.GENDER_NO AS GENDER_NO,
-- 性别编号
b.GENDER_NAME AS GENDER_NAME,
-- 性别名称
b.RECORD_AT AS RECORD_AT,
-- 记录时间
b.ADMIT_AT AS ADMIT_AT,
-- 入院时间
b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
-- 入院科室ID
b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
-- 入院科室编号
b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
-- 入院科室名称
b.DISCHARGE_AT AS DISCHARGE_AT,
-- 出院时间
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
-- 出院科室ID
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
-- 出院科室编号
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
-- 出院科室名称
b.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
-- 主治医生ID
b.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
-- 主治医生编号
b.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
-- 主治医生姓名
COALESCE(d.PRIMARY_DIAG_NO,
     'NA') AS PRIMARY_DIAG_NO,
-- 主诊断编码
COALESCE(d.PRIMARY_DIAG_NAME,
     '未记录主诊断') AS PRIMARY_DIAG_NAME,
-- 主诊断名称
COALESCE(em.NTR_NRS_SCREEN_FLAG,
     '98176') AS NTR_NRS_SCREEN_FLAG,
-- 营养风险筛查完成标志，98175=是，98176=否
COALESCE(em.NTR_RISK_POS_FLAG,
     '98176') AS NTR_RISK_POS_FLAG,
-- 营养风险阳性标志，98175=是，98176=否
COALESCE(o.NTR_ASSESS_FLAG,
     '98176') AS NTR_ASSESS_FLAG,
-- 营养评估完成标志，98175=是，98176=否
COALESCE(o.NTR_TREAT_FLAG,
     '98176') AS NTR_TREAT_FLAG,
-- 接受营养治疗标志，98175=是，98176=否
COALESCE(x.DM_DIAG_FLAG,
     '98176') AS DM_DIAG_FLAG,
-- 糖尿病诊断标志，98175=是，98176=否
CASE
WHEN COALESCE(x.DM_DIAG_FLAG,
     '98176') = '98175'
AND COALESCE(o.DM_INSULIN_TREAT_FLAG,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS DM_INSULIN_TREAT_FLAG,
-- 糖尿病胰岛素治疗标志，98175=是，98176=否
CASE
WHEN COALESCE(x.DM_DIAG_FLAG,
     '98176') = '98175'
AND COALESCE(o.NTR_TREAT_FLAG,
     '98176') = '98175'
AND COALESCE(o.NTR_POST_INSULIN_DOWN_FLAG,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS NTR_POST_INSULIN_DOWN_FLAG,
-- 营养治疗后胰岛素剂量减少标志，98175=是，98176=否
b.CURRENT_STATUS AS CURRENT_STATUS,
-- 当前状态
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
-- 院区ID
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
-- 院区编号
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 医疗机构SOID
b.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医院SOID
b.SYS_SOID AS SYS_SOID,
-- 系统SOID
b.IS_DEL AS IS_DEL,
-- 删除标志
b.CREATED_AT AS CREATED_AT,
-- 创建时间
b.MODIFIED_AT AS MODIFIED_AT,
-- 修改时间
b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
-- 系统数据来源
b.IS_SYNC AS IS_SYNC,
-- 同步标志
b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
-- 本地创建时间
b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
-- 本地修改时间
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT,
-- 本地表创建时间
COALESCE(em.NTR_NRS24_SCREEN_FLAG,
     '98176') AS NTR_NRS24_SCREEN_FLAG,
-- 入院24小时内完成营养风险筛查标志，98175=是，98176=否
COALESCE(o.EMM_TEST_COMP_FLAG,
     '98176') AS EMM_TEST_COMP_FLAG,
-- 完成能量代谢测定标志，98175=是，98176=否
COALESCE(o.BCA_TEST_COMP_FLAG,
     '98176') AS BCA_TEST_COMP_FLAG,
-- 完成人体成分分析标志，98175=是，98176=否
CASE
WHEN COALESCE(o.PN_ORDER_FLAG,
     '98176') = '98175'
AND b.DISCHARGE_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS PN_THERAPY_DISCH_FLAG,
-- 实施肠外营养治疗标志(出院口径)，98175=是，98176=否
CASE
WHEN COALESCE(o.EN_ORDER_FLAG,
     '98176') = '98175'
AND b.DISCHARGE_AT IS NOT NULL 
THEN '98175'
ELSE '98176'
END AS EN_THERAPY_DISCH_FLAG,
-- 实施肠内营养治疗标志(出院口径)，98175=是，98176=否
COALESCE(o.FSMP_USE_FLAG,
     '98176') AS FSMP_USE_FLAG,
-- 使用特殊医学用途配方食品标志，98175=是，98176=否
COALESCE(o.HTF_USE_FLAG,
     '98176') AS HTF_USE_FLAG,
-- 使用食物匀浆标志，98175=是，98176=否
COALESCE(nd.CKD_DIAG_FLAG,
     '98176') AS CKD_DIAG_FLAG,
-- 慢性肾脏病诊断标志，98175=是，98176=否
COALESCE(nd.MND_DIAG_FLAG,
     '98176') AS MND_DIAG_FLAG,
-- 营养不良诊断标志，98175=是，98176=否
CASE
WHEN COALESCE(o.NTR_TREAT_FLAG,
     '98176') = '98175'
AND COALESCE(em.NTR_EFF_TEXT_FLAG,
     '98176') = '98175' 
THEN '98175'
ELSE '98176'
END AS NTR_THERA_EFF_FLAG
-- 营养治疗有效标志，98175=是，98176=否
FROM tmp.tmp_ntr_qctag_inp_enc_01_base b
LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_02_dxmain d
ON b.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_03_dmdiag x
ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_05_order o
ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_07_emr em
ON b.ENCOUNTER_ID = em.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_08_newdx nd
ON b.ENCOUNTER_ID = nd.ENCOUNTER_ID
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_inp_enc_99_final;
CREATE INDEX idx_tmp_ntr_qctag_inp_enc_99_final ON tmp.tmp_ntr_qctag_inp_enc_99_final
(
ENCOUNTER_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DELETE 
FROM public.NTR_QCTAG_INP_ENC t
USING tmp.tmp_ntr_qctag_inp_enc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.NTR_QCTAG_INP_ENC
(
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
NEWBORN_FLAG,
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
NTR_NRS_SCREEN_FLAG,
NTR_RISK_POS_FLAG,
NTR_ASSESS_FLAG,
NTR_TREAT_FLAG,
DM_DIAG_FLAG,
DM_INSULIN_TREAT_FLAG,
NTR_POST_INSULIN_DOWN_FLAG,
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
LOCAL_TABLE_CREATED_AT,
NTR_NRS24_SCREEN_FLAG,
EMM_TEST_COMP_FLAG,
BCA_TEST_COMP_FLAG,
PN_THERAPY_DISCH_FLAG,
EN_THERAPY_DISCH_FLAG,
FSMP_USE_FLAG,
HTF_USE_FLAG,
CKD_DIAG_FLAG,
MND_DIAG_FLAG,
NTR_THERA_EFF_FLAG
)
SELECT
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.NEWBORN_FLAG,
f.FULL_NAME,
f.BIRTH_DATE,
f.GENDER_CODE,
f.GENDER_NO,
f.GENDER_NAME,
f.RECORD_AT,
f.ADMIT_AT,
f.ADMIT_DEPT_ID,
f.ADMIT_DEPT_NO,
f.ADMIT_DEPT_NAME,
f.DISCHARGE_AT,
f.DISCH_DEPT_ID,
f.DISCH_DEPT_NO,
f.DISCH_DEPT_NAME,
f.ATTENDING_DOCTOR_ID,
f.ATTENDING_DOCTOR_NO,
f.ATTENDING_DOCTOR_NAME,
f.PRIMARY_DIAG_NO,
f.PRIMARY_DIAG_NAME,
f.NTR_NRS_SCREEN_FLAG,
f.NTR_RISK_POS_FLAG,
f.NTR_ASSESS_FLAG,
f.NTR_TREAT_FLAG,
f.DM_DIAG_FLAG,
f.DM_INSULIN_TREAT_FLAG,
f.NTR_POST_INSULIN_DOWN_FLAG,
f.CURRENT_STATUS,
f.HOSPITAL_AREA_ID,
f.HOSPITAL_AREA_NO,
f.HOSP_SCOPE_SOID,
f.HOSPITAL_SOID,
f.SYS_SOID,
f.IS_DEL,
f.CREATED_AT,
f.MODIFIED_AT,
f.SYS_DATA_SOURCE,
f.IS_SYNC,
f.LOCAL_CREATED_AT,
f.LOCAL_MODIFIED_AT,
f.SOURCE_TABLE_CREATED_AT,
f.LOCAL_TABLE_CREATED_AT,
f.NTR_NRS24_SCREEN_FLAG,
f.EMM_TEST_COMP_FLAG,
f.BCA_TEST_COMP_FLAG,
f.PN_THERAPY_DISCH_FLAG,
f.EN_THERAPY_DISCH_FLAG,
f.FSMP_USE_FLAG,
f.HTF_USE_FLAG,
f.CKD_DIAG_FLAG,
f.MND_DIAG_FLAG,
f.NTR_THERA_EFF_FLAG
FROM tmp.tmp_ntr_qctag_inp_enc_99_final f
;
```

