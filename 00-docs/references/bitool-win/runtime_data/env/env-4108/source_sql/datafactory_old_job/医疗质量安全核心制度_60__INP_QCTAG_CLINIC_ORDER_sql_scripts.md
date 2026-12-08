# 作业: 医疗质量安全核心制度_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503468047248910341 - INP_QCTAG_CLINIC_ORDER_60)

目标表：PUBLIC.INP_QCTAG_CLINIC_ORDER


```sql
-- ============================================================
-- INP_QCTAG_CLINIC_ORDER 医疗质量安全核心制度 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_CLINIC_ORDER
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 粒度: 医嘱项粒度，CLI_ORDER_ITEM_ID 取 ods_win60.inp_cli_order_item.cli_order_item_id
-- 口径: 指标口径取 指标清单_V1.2.csv（医疗质量安全核心制度_33）与 01 质量指标核查协作_医疗质量安全核心制度ODS_SQL补全.xlsx
--       医疗质量安全核心制度 sheet 的 ODS_SQL 列，命中 4 行：第 73、74、110、111 行
--       IP_WDT_STP_ITM_CNT_D0 长期医嘱当日终止数（TAG 长期医嘱 + TAG 当日终止）
--       IP_WDT_ORD_ITM_CNT_LONG 长期医嘱总数（TAG 长期医嘱）
--       PHM_PDM_AUD_ITM_CNT_ABXSP_CSL 特殊级抗菌药物有会诊医嘱数（TAG 特殊使用级抗菌药物 + TAG 有对应会诊记录）
--       PHM_PDM_AUD_ITM_CNT_ABXSP 特殊级抗菌药物医嘱总数（TAG 特殊使用级抗菌药物）
-- 字典: 97743 医嘱长期临时（138128 长期医嘱、138129 临时医嘱）
--       256193 医嘱类型（256194 普通药品、256195 输液医嘱、256197 检验医嘱、256199 治疗医嘱、256200 手术医嘱、384036 会诊医嘱）
--       97779 抗菌药物等级（263885 非抗菌药物、138399 非限制使用、138400 限制使用、138401 特殊使用、399632529 一般特殊级抗菌、399632530 个别特殊级抗菌）
--       97871 收费项目类别按 value_no 对齐 98362 药品类型（ZL0101 西药、ZL0102 中成药、ZL0103 中草药、ZL0104 生物制品）
--       以上字典值均取自 HOSPITAL_HDW_GA2604 实际 public.value_set 逐条核对
-- 说明: LONG_TERM_ORDER_FLAG 按 ODS_SQL 第 74 行的 order_period_code = 138128 落地
--       SAME_DAY_STOP_FLAG 按 ODS_SQL 第 73 行的 terminated_at 与 prescribed_at 同日比较落地，并补 标签需求「停止时间不早于开具时间」
--       ANTIBA_CONS_FLAG 按 ODS_SQL 第 110 行的 inp_cli_order_item_ext.anti_med_consult_apply_id 非空落地
--       第 73、74 行冻结 SQL 取自临床医嘱表，本表为住院医嘱事实表，按住院医嘱主链 inp_cli_order + inp_cli_order_item 落地
-- ============================================================
-- 主临时表：捕获参与 ODS 表增量 key，不承载业务字段，不加入删除标志与业务过滤
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_main;
CREATE TABLE tmp.tmp_inp_qctag_clinic_order_main
(
CLI_ORDER_ITEM_ID varchar(64),
SOURCE_CLI_ORDER_ITEM_ID numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_clinic_order_main
(
CLI_ORDER_ITEM_ID,
SOURCE_CLI_ORDER_ITEM_ID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
oi.cli_order_item_id AS SOURCE_CLI_ORDER_ITEM_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
oi.cli_order_item_id AS SOURCE_CLI_ORDER_ITEM_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
oi.cli_order_item_id AS SOURCE_CLI_ORDER_ITEM_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
ON ie.encounter_id = oi.encounter_id
AND ie.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item_ext oe
ON oe.cli_order_item_id = oi.cli_order_item_id
AND oe.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_clinic_order_main_key
ON tmp.tmp_inp_qctag_clinic_order_main (CLI_ORDER_ITEM_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
-- 下游基础业务临时表：住院医嘱项主链事实，从主临时表驱动
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_01_base;
CREATE TABLE tmp.tmp_inp_qctag_clinic_order_01_base
(
CLI_ORDER_ITEM_ID varchar(64),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
ORDER_TIME TIMESTAMP,
ORDER_START_TIME TIMESTAMP,
ORDER_STOP_TIME TIMESTAMP,
ORDER_TYPE_CODE varchar(64),
ORDER_PERIOD_CODE varchar(64),
SERVICE_ID varchar(64),
SERVICE_NO varchar(128),
SERVICE_NAME varchar(128),
ORDER_ITEM_CONTENT varchar(1024),
PRESCRIBING_DEPT_ID varchar(64),
PRESCRIBING_WARD_ID varchar(64),
PRESCRIBED_BY varchar(64),
PRESCRIBED_NO varchar(64),
PRESCRIBED_NAME varchar(128),
MEDICINE_ID varchar(64),
MEDICINE_PRIMARY_NO varchar(64),
MEDICINE_NAME varchar(128),
MED_TYPE_SOURCE_CODE varchar(64),
ANTIBACTRL_LEVEL_CODE varchar(64),
LONG_TERM_ORDER_FLAG varchar(8),
SAME_DAY_STOP_FLAG varchar(8),
CURRENT_STATUS varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_clinic_order_01_base
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ORDER_TIME,
ORDER_START_TIME,
ORDER_STOP_TIME,
ORDER_TYPE_CODE,
ORDER_PERIOD_CODE,
SERVICE_ID,
SERVICE_NO,
SERVICE_NAME,
ORDER_ITEM_CONTENT,
PRESCRIBING_DEPT_ID,
PRESCRIBING_WARD_ID,
PRESCRIBED_BY,
PRESCRIBED_NO,
PRESCRIBED_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
MED_TYPE_SOURCE_CODE,
ANTIBACTRL_LEVEL_CODE,
LONG_TERM_ORDER_FLAG,
SAME_DAY_STOP_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SOURCE_TABLE_CREATED_AT
)
SELECT
m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
CAST(o.cli_order_id AS VARCHAR) AS CLI_ORDER_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
o.prescribed_at AS ORDER_TIME,
o.start_at AS ORDER_START_TIME,
o.terminated_at AS ORDER_STOP_TIME,
CAST(o.cli_order_type_code AS VARCHAR) AS ORDER_TYPE_CODE,
CAST(o.order_period_code AS VARCHAR) AS ORDER_PERIOD_CODE,
CAST(oi.cs_id AS VARCHAR) AS SERVICE_ID,
oi.cs_no AS SERVICE_NO,
oi.cs_name AS SERVICE_NAME,
oi.order_item_content AS ORDER_ITEM_CONTENT,
CAST(o.prescribing_dept_id AS VARCHAR) AS PRESCRIBING_DEPT_ID,
CAST(o.prescribing_ward_id AS VARCHAR) AS PRESCRIBING_WARD_ID,
CAST(o.prescribing_doctor_id AS VARCHAR) AS PRESCRIBED_BY,
o.prescribing_doctor_no AS PRESCRIBED_NO,
o.prescribing_doctor_name AS PRESCRIBED_NAME,
CAST(oi.goods_id AS VARCHAR) AS MEDICINE_ID,
oi.goods_no AS MEDICINE_PRIMARY_NO,
oi.goods_name AS MEDICINE_NAME,
CAST(oi.cs_type_code AS VARCHAR) AS MED_TYPE_SOURCE_CODE,
CAST(oi.antibactrl_level_code AS VARCHAR) AS ANTIBACTRL_LEVEL_CODE,
CASE 
WHEN CAST(o.order_period_code AS VARCHAR) = '138128' 
THEN '98175' 
ELSE '98176' 
END AS LONG_TERM_ORDER_FLAG,
CASE 
WHEN CAST(o.order_period_code AS VARCHAR) = '138128'
AND o.terminated_at IS NOT NULL
AND o.prescribed_at IS NOT NULL
AND DATE_TRUNC('day',
     o.terminated_at) = DATE_TRUNC('day',
     o.prescribed_at)
AND o.terminated_at >= o.prescribed_at
THEN '98175' 
ELSE '98176' 
END AS SAME_DAY_STOP_FLAG,
CAST(o.cli_order_status AS VARCHAR) AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID,
CAST(COALESCE(oi.is_del,
     0) AS SMALLINT) AS IS_DEL,
oi.created_at AS CREATED_AT,
oi.modified_at AS MODIFIED_AT,
CAST(oi.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_clinic_order_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.SOURCE_CLI_ORDER_ITEM_ID = oi.cli_order_item_id
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
AND oi.hospital_soid = o.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(oi.is_del,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(o.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
;
CREATE INDEX idx_tmp_inp_qctag_clinic_order_01_base_key
ON tmp.tmp_inp_qctag_clinic_order_01_base (CLI_ORDER_ITEM_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
-- 抗菌药物会诊临时表：取 ODS_SQL 第 110 行已确认的会诊申请标识来源
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_02_consult;
CREATE TABLE tmp.tmp_inp_qctag_clinic_order_02_consult
(
CLI_ORDER_ITEM_ID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_clinic_order_02_consult
(
CLI_ORDER_ITEM_ID
)
SELECT DISTINCT
m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID
FROM tmp.tmp_inp_qctag_clinic_order_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.SOURCE_CLI_ORDER_ITEM_ID = oi.cli_order_item_id
INNER JOIN ods_win60.inp_cli_order_item_ext oe
ON oe.cli_order_item_id = oi.cli_order_item_id
AND oe.hospital_soid = oi.hospital_soid
WHERE
oe.anti_med_consult_apply_id IS NOT NULL
AND COALESCE(oe.lake_del_flag,
     0) = 0
AND COALESCE(oe.is_del,
     0) = 0
;
CREATE INDEX idx_tmp_inp_qctag_clinic_order_02_consult_key
ON tmp.tmp_inp_qctag_clinic_order_02_consult (CLI_ORDER_ITEM_ID);
-- 字典临时表：医嘱长期临时、医嘱类型、抗菌药物等级、药品类型，按已核对字典码表逐表关联
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_03_dict;
CREATE TABLE tmp.tmp_inp_qctag_clinic_order_03_dict
(
CLI_ORDER_ITEM_ID varchar(64),
ORDER_PERIOD_NO varchar(64),
ORDER_PERIOD_NAME varchar(128),
ORDER_TYPE_NO varchar(64),
ORDER_TYPE_NAME varchar(128),
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
ANTIBACTRL_LEVEL_NO varchar(64),
ANTIBACTRL_LEVEL_NAME varchar(128)
);
INSERT INTO tmp.tmp_inp_qctag_clinic_order_03_dict
(
CLI_ORDER_ITEM_ID,
ORDER_PERIOD_NO,
ORDER_PERIOD_NAME,
ORDER_TYPE_NO,
ORDER_TYPE_NAME,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
ANTIBACTRL_LEVEL_NO,
ANTIBACTRL_LEVEL_NAME
)
SELECT
b.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
order_period_vs.value_no AS ORDER_PERIOD_NO,
order_period_vs.value_desc AS ORDER_PERIOD_NAME,
order_type_vs.value_no AS ORDER_TYPE_NO,
order_type_vs.value_desc AS ORDER_TYPE_NAME,
med_type_vs.value_id AS MED_TYPE_CODE,
med_type_vs.value_no AS MED_TYPE_NO,
med_type_vs.value_desc AS MED_TYPE_NAME,
antiba_vs.value_no AS ANTIBACTRL_LEVEL_NO,
antiba_vs.value_desc AS ANTIBACTRL_LEVEL_NAME
FROM tmp.tmp_inp_qctag_clinic_order_01_base b
LEFT JOIN public.value_set order_period_vs
ON b.ORDER_PERIOD_CODE = order_period_vs.value_id
AND order_period_vs.code_system_id = '97743'
AND order_period_vs.is_del = 0
LEFT JOIN public.value_set order_type_vs
ON b.ORDER_TYPE_CODE = order_type_vs.value_id
AND order_type_vs.code_system_id = '256193'
AND order_type_vs.is_del = 0
LEFT JOIN public.value_set source_med_type_vs
ON b.MED_TYPE_SOURCE_CODE = source_med_type_vs.value_id
AND source_med_type_vs.code_system_id = '97871'
AND source_med_type_vs.is_del = 0
LEFT JOIN public.value_set med_type_vs
ON source_med_type_vs.value_no = med_type_vs.value_no
AND med_type_vs.code_system_id = '98362'
AND med_type_vs.is_del = 0
LEFT JOIN public.value_set antiba_vs
ON b.ANTIBACTRL_LEVEL_CODE = antiba_vs.value_id
AND antiba_vs.code_system_id = '97779'
AND antiba_vs.is_del = 0
;
CREATE INDEX idx_tmp_inp_qctag_clinic_order_03_dict_key
ON tmp.tmp_inp_qctag_clinic_order_03_dict (CLI_ORDER_ITEM_ID);
-- 科室病区字典临时表：开立科室与开立病区编号名称
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_04_dept;
CREATE TABLE tmp.tmp_inp_qctag_clinic_order_04_dept
(
CLI_ORDER_ITEM_ID varchar(64),
PRESCRIBING_DEPT_NO varchar(64),
PRESCRIBING_DEPT_NAME varchar(64),
PRESCRIBING_WARD_NO varchar(64),
PRESCRIBING_WARD_NAME varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_clinic_order_04_dept
(
CLI_ORDER_ITEM_ID,
PRESCRIBING_DEPT_NO,
PRESCRIBING_DEPT_NAME,
PRESCRIBING_WARD_NO,
PRESCRIBING_WARD_NAME
)
SELECT
b.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
dept.dept_no AS PRESCRIBING_DEPT_NO,
dept.dept_name AS PRESCRIBING_DEPT_NAME,
ward.ward_no AS PRESCRIBING_WARD_NO,
ward.ward_name AS PRESCRIBING_WARD_NAME
FROM tmp.tmp_inp_qctag_clinic_order_01_base b
LEFT JOIN public.dict_dept dept
ON b.PRESCRIBING_DEPT_ID = dept.dept_id
AND dept.is_del = 0
AND dept.sys_soid = b.SYS_SOID
LEFT JOIN public.dict_ward ward
ON b.PRESCRIBING_WARD_ID = ward.ward_id
AND ward.is_del = 0
AND ward.sys_soid = b.SYS_SOID
;
CREATE INDEX idx_tmp_inp_qctag_clinic_order_04_dept_key
ON tmp.tmp_inp_qctag_clinic_order_04_dept (CLI_ORDER_ITEM_ID);
-- 业务结果临时表：按目标表 DDL 字段顺序组装全部目标字段
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_99_final;
CREATE TABLE tmp.tmp_inp_qctag_clinic_order_99_final
(
CLI_ORDER_ITEM_ID varchar(64),
CLI_ORDER_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
ORDER_TIME TIMESTAMP,
ORDER_START_TIME TIMESTAMP,
ORDER_STOP_TIME TIMESTAMP,
ORDER_TYPE_CODE varchar(64),
ORDER_TYPE_NO varchar(64),
ORDER_TYPE_NAME varchar(128),
ORDER_PERIOD_CODE varchar(64),
ORDER_PERIOD_NO varchar(64),
ORDER_PERIOD_NAME varchar(128),
SERVICE_ID varchar(64),
SERVICE_NO varchar(128),
SERVICE_NAME varchar(128),
ORDER_ITEM_CONTENT varchar(1024),
PRESCRIBING_DEPT_ID varchar(64),
PRESCRIBING_DEPT_NO varchar(32),
PRESCRIBING_DEPT_NAME varchar(64),
PRESCRIBING_WARD_ID varchar(64),
PRESCRIBING_WARD_NO varchar(32),
PRESCRIBING_WARD_NAME varchar(64),
PRESCRIBED_BY varchar(64),
PRESCRIBED_NO varchar(64),
PRESCRIBED_NAME varchar(128),
MEDICINE_ID varchar(64),
MEDICINE_PRIMARY_NO varchar(64),
MEDICINE_NAME varchar(128),
MED_TYPE_CODE varchar(64),
MED_TYPE_NO varchar(64),
MED_TYPE_NAME varchar(128),
ANTIBACTRL_LEVEL_CODE varchar(64),
ANTIBACTRL_LEVEL_NO varchar(64),
ANTIBACTRL_LEVEL_NAME varchar(128),
NON_ANTIBA_FLAG varchar(8),
ANTIBA_REST_FLAG varchar(8),
ANTIBA_UNREST_FLAG varchar(8),
ANTIBA_SPEC_FLAG varchar(8),
ANTIBA_CONS_FLAG varchar(8),
LONG_TERM_ORDER_FLAG varchar(8),
SAME_DAY_STOP_FLAG varchar(8),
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
LOCAL_TABLE_CREATED_AT varchar(64),
RN numeric
);
INSERT INTO tmp.tmp_inp_qctag_clinic_order_99_final
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ORDER_TIME,
ORDER_START_TIME,
ORDER_STOP_TIME,
ORDER_TYPE_CODE,
ORDER_TYPE_NO,
ORDER_TYPE_NAME,
ORDER_PERIOD_CODE,
ORDER_PERIOD_NO,
ORDER_PERIOD_NAME,
SERVICE_ID,
SERVICE_NO,
SERVICE_NAME,
ORDER_ITEM_CONTENT,
PRESCRIBING_DEPT_ID,
PRESCRIBING_DEPT_NO,
PRESCRIBING_DEPT_NAME,
PRESCRIBING_WARD_ID,
PRESCRIBING_WARD_NO,
PRESCRIBING_WARD_NAME,
PRESCRIBED_BY,
PRESCRIBED_NO,
PRESCRIBED_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
ANTIBACTRL_LEVEL_CODE,
ANTIBACTRL_LEVEL_NO,
ANTIBACTRL_LEVEL_NAME,
NON_ANTIBA_FLAG,
ANTIBA_REST_FLAG,
ANTIBA_UNREST_FLAG,
ANTIBA_SPEC_FLAG,
ANTIBA_CONS_FLAG,
LONG_TERM_ORDER_FLAG,
SAME_DAY_STOP_FLAG,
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
RN
)
SELECT
b.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
b.CLI_ORDER_ID AS CLI_ORDER_ID,
b.ENCOUNTER_ID AS ENCOUNTER_ID,
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
b.PERSON_ID AS PERSON_ID,
b.FULL_NAME AS FULL_NAME,
b.ORDER_TIME AS ORDER_TIME,
b.ORDER_START_TIME AS ORDER_START_TIME,
b.ORDER_STOP_TIME AS ORDER_STOP_TIME,
b.ORDER_TYPE_CODE AS ORDER_TYPE_CODE,
d.ORDER_TYPE_NO AS ORDER_TYPE_NO,
d.ORDER_TYPE_NAME AS ORDER_TYPE_NAME,
b.ORDER_PERIOD_CODE AS ORDER_PERIOD_CODE,
d.ORDER_PERIOD_NO AS ORDER_PERIOD_NO,
d.ORDER_PERIOD_NAME AS ORDER_PERIOD_NAME,
b.SERVICE_ID AS SERVICE_ID,
b.SERVICE_NO AS SERVICE_NO,
b.SERVICE_NAME AS SERVICE_NAME,
b.ORDER_ITEM_CONTENT AS ORDER_ITEM_CONTENT,
b.PRESCRIBING_DEPT_ID AS PRESCRIBING_DEPT_ID,
w.PRESCRIBING_DEPT_NO AS PRESCRIBING_DEPT_NO,
w.PRESCRIBING_DEPT_NAME AS PRESCRIBING_DEPT_NAME,
b.PRESCRIBING_WARD_ID AS PRESCRIBING_WARD_ID,
w.PRESCRIBING_WARD_NO AS PRESCRIBING_WARD_NO,
w.PRESCRIBING_WARD_NAME AS PRESCRIBING_WARD_NAME,
b.PRESCRIBED_BY AS PRESCRIBED_BY,
b.PRESCRIBED_NO AS PRESCRIBED_NO,
b.PRESCRIBED_NAME AS PRESCRIBED_NAME,
b.MEDICINE_ID AS MEDICINE_ID,
b.MEDICINE_PRIMARY_NO AS MEDICINE_PRIMARY_NO,
b.MEDICINE_NAME AS MEDICINE_NAME,
d.MED_TYPE_CODE AS MED_TYPE_CODE,
d.MED_TYPE_NO AS MED_TYPE_NO,
d.MED_TYPE_NAME AS MED_TYPE_NAME,
b.ANTIBACTRL_LEVEL_CODE AS ANTIBACTRL_LEVEL_CODE,
d.ANTIBACTRL_LEVEL_NO AS ANTIBACTRL_LEVEL_NO,
d.ANTIBACTRL_LEVEL_NAME AS ANTIBACTRL_LEVEL_NAME,
CASE 
WHEN b.ANTIBACTRL_LEVEL_CODE = '263885' 
THEN '98175' 
ELSE '98176' 
END AS NON_ANTIBA_FLAG,
CASE 
WHEN b.ANTIBACTRL_LEVEL_CODE = '138400' 
THEN '98175' 
ELSE '98176' 
END AS ANTIBA_REST_FLAG,
CASE 
WHEN b.ANTIBACTRL_LEVEL_CODE = '138399' 
THEN '98175' 
ELSE '98176' 
END AS ANTIBA_UNREST_FLAG,
CASE 
WHEN b.ANTIBACTRL_LEVEL_CODE IN ('138401',
     '399632529',
     '399632530') 
THEN '98175' 
ELSE '98176' 
END AS ANTIBA_SPEC_FLAG,
CASE 
WHEN c.CLI_ORDER_ITEM_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS ANTIBA_CONS_FLAG,
b.LONG_TERM_ORDER_FLAG AS LONG_TERM_ORDER_FLAG,
b.SAME_DAY_STOP_FLAG AS SAME_DAY_STOP_FLAG,
b.CURRENT_STATUS AS CURRENT_STATUS,
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
b.HOSPITAL_SOID AS HOSPITAL_SOID,
b.SYS_SOID AS SYS_SOID,
b.IS_DEL AS IS_DEL,
b.CREATED_AT AS CREATED_AT,
b.MODIFIED_AT AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
clock_timestamp() AS LOCAL_CREATED_AT,
clock_timestamp() AS LOCAL_MODIFIED_AT,
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT,
ROW_NUMBER() OVER (PARTITION BY b.CLI_ORDER_ITEM_ID,
     b.SYS_SOID,
     b.HOSP_SCOPE_SOID 
ORDER BY b.MODIFIED_AT DESC NULLS LAST) AS RN
FROM tmp.tmp_inp_qctag_clinic_order_01_base b
LEFT JOIN tmp.tmp_inp_qctag_clinic_order_02_consult c
ON c.CLI_ORDER_ITEM_ID = b.CLI_ORDER_ITEM_ID
LEFT JOIN tmp.tmp_inp_qctag_clinic_order_03_dict d
ON d.CLI_ORDER_ITEM_ID = b.CLI_ORDER_ITEM_ID
LEFT JOIN tmp.tmp_inp_qctag_clinic_order_04_dept w
ON w.CLI_ORDER_ITEM_ID = b.CLI_ORDER_ITEM_ID
;
CREATE INDEX idx_tmp_inp_qctag_clinic_order_99_final_key
ON tmp.tmp_inp_qctag_clinic_order_99_final (CLI_ORDER_ITEM_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
DELETE 
FROM public.INP_QCTAG_CLINIC_ORDER t
USING tmp.tmp_inp_qctag_clinic_order_main m
WHERE
t.CLI_ORDER_ITEM_ID = m.CLI_ORDER_ITEM_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.INP_QCTAG_CLINIC_ORDER
(
CLI_ORDER_ITEM_ID,
CLI_ORDER_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ORDER_TIME,
ORDER_START_TIME,
ORDER_STOP_TIME,
ORDER_TYPE_CODE,
ORDER_TYPE_NO,
ORDER_TYPE_NAME,
ORDER_PERIOD_CODE,
ORDER_PERIOD_NO,
ORDER_PERIOD_NAME,
SERVICE_ID,
SERVICE_NO,
SERVICE_NAME,
ORDER_ITEM_CONTENT,
PRESCRIBING_DEPT_ID,
PRESCRIBING_DEPT_NO,
PRESCRIBING_DEPT_NAME,
PRESCRIBING_WARD_ID,
PRESCRIBING_WARD_NO,
PRESCRIBING_WARD_NAME,
PRESCRIBED_BY,
PRESCRIBED_NO,
PRESCRIBED_NAME,
MEDICINE_ID,
MEDICINE_PRIMARY_NO,
MEDICINE_NAME,
MED_TYPE_CODE,
MED_TYPE_NO,
MED_TYPE_NAME,
ANTIBACTRL_LEVEL_CODE,
ANTIBACTRL_LEVEL_NO,
ANTIBACTRL_LEVEL_NAME,
NON_ANTIBA_FLAG,
ANTIBA_REST_FLAG,
ANTIBA_UNREST_FLAG,
ANTIBA_SPEC_FLAG,
ANTIBA_CONS_FLAG,
LONG_TERM_ORDER_FLAG,
SAME_DAY_STOP_FLAG,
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
f.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
     -- 医嘱项目标识
f.CLI_ORDER_ID AS CLI_ORDER_ID,
     -- 医嘱标识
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
f.ORDER_TIME AS ORDER_TIME,
     -- 医嘱开具时间
f.ORDER_START_TIME AS ORDER_START_TIME,
     -- 医嘱开始时间
f.ORDER_STOP_TIME AS ORDER_STOP_TIME,
     -- 医嘱停止时间，取停止执行生效时间
f.ORDER_TYPE_CODE AS ORDER_TYPE_CODE,
     -- 医嘱类型代码
f.ORDER_TYPE_NO AS ORDER_TYPE_NO,
     -- 医嘱类型编码
f.ORDER_TYPE_NAME AS ORDER_TYPE_NAME,
     -- 医嘱类型名称
f.ORDER_PERIOD_CODE AS ORDER_PERIOD_CODE,
     -- 医嘱长期临时代码，138128=长期医嘱，138129=临时医嘱
f.ORDER_PERIOD_NO AS ORDER_PERIOD_NO,
     -- 医嘱长期临时编码
f.ORDER_PERIOD_NAME AS ORDER_PERIOD_NAME,
     -- 医嘱长期临时名称
f.SERVICE_ID AS SERVICE_ID,
     -- 服务项目标识
f.SERVICE_NO AS SERVICE_NO,
     -- 服务项目编码
f.SERVICE_NAME AS SERVICE_NAME,
     -- 服务项目名称
f.ORDER_ITEM_CONTENT AS ORDER_ITEM_CONTENT,
     -- 医嘱项目内容
f.PRESCRIBING_DEPT_ID AS PRESCRIBING_DEPT_ID,
     -- 开立科室标识
f.PRESCRIBING_DEPT_NO AS PRESCRIBING_DEPT_NO,
     -- 开立科室编码
f.PRESCRIBING_DEPT_NAME AS PRESCRIBING_DEPT_NAME,
     -- 开立科室名称
f.PRESCRIBING_WARD_ID AS PRESCRIBING_WARD_ID,
     -- 开立病区标识
f.PRESCRIBING_WARD_NO AS PRESCRIBING_WARD_NO,
     -- 开立病区编码
f.PRESCRIBING_WARD_NAME AS PRESCRIBING_WARD_NAME,
     -- 开立病区名称
f.PRESCRIBED_BY AS PRESCRIBED_BY,
     -- 开立医师标识
f.PRESCRIBED_NO AS PRESCRIBED_NO,
     -- 开立医师编码
f.PRESCRIBED_NAME AS PRESCRIBED_NAME,
     -- 开立医师姓名
f.MEDICINE_ID AS MEDICINE_ID,
     -- 药品标识
f.MEDICINE_PRIMARY_NO AS MEDICINE_PRIMARY_NO,
     -- 药品主编码
f.MEDICINE_NAME AS MEDICINE_NAME,
     -- 药品名称
f.MED_TYPE_CODE AS MED_TYPE_CODE,
     -- 药品类型代码
f.MED_TYPE_NO AS MED_TYPE_NO,
     -- 药品类型编码
f.MED_TYPE_NAME AS MED_TYPE_NAME,
     -- 药品类型名称
f.ANTIBACTRL_LEVEL_CODE AS ANTIBACTRL_LEVEL_CODE,
     -- 抗菌药物等级代码
f.ANTIBACTRL_LEVEL_NO AS ANTIBACTRL_LEVEL_NO,
     -- 抗菌药物等级编码
f.ANTIBACTRL_LEVEL_NAME AS ANTIBACTRL_LEVEL_NAME,
     -- 抗菌药物等级名称
f.NON_ANTIBA_FLAG AS NON_ANTIBA_FLAG,
     -- 非抗菌药物标志，98175=是，98176=否
f.ANTIBA_REST_FLAG AS ANTIBA_REST_FLAG,
     -- 限制使用级抗菌药物标志，98175=是，98176=否
f.ANTIBA_UNREST_FLAG AS ANTIBA_UNREST_FLAG,
     -- 非限制使用级抗菌药物标志，98175=是，98176=否
f.ANTIBA_SPEC_FLAG AS ANTIBA_SPEC_FLAG,
     -- 特殊使用级抗菌药物标志，98175=是，98176=否
f.ANTIBA_CONS_FLAG AS ANTIBA_CONS_FLAG,
     -- 抗菌药物会诊标志，按会诊申请标识非空判定，98175=是，98176=否
f.LONG_TERM_ORDER_FLAG AS LONG_TERM_ORDER_FLAG,
     -- 长期医嘱标志，98175=是，98176=否
f.SAME_DAY_STOP_FLAG AS SAME_DAY_STOP_FLAG,
     -- 长期医嘱当日终止执行标志，98175=是，98176=否
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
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
     -- 源表创建时间，取源端主表 lake_modified_at
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_clinic_order_99_final f
WHERE
f.RN = 1
;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_04_dept;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_03_dict;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_02_consult;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_main;
```

