# 作业: 临床营养_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job500821778311407625 - NTR_QCTAG_TREAT_REC_60)

目标表：PUBLIC.NTR_QCTAG_TREAT_REC


```sql
-- ============================================================
-- NTR_QCTAG_TREAT_REC 临床营养专业 60 HDW 抽取脚本
-- 目标表: public.NTR_QCTAG_TREAT_REC （营养学专项_床旁治疗记录表）
-- 指标基线: 临床营养.xlsx（Sheet1 SQL/ODS_SQL 列）
-- 源库: ods_win60.inp_cli_order_item,
     inp_cli_order,
     inpatient_encounter
-- 目标库: public
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- FLAG 口径: PN_THERAPY_FLAG / EN_THERAPY_FLAG / DN_THERAPY_FLAG 按临床营养.xlsx 治疗类分母口径
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段、公共表表达式和派生子查询。
-- 行粒度: 一条营养相关住院医嘱项一条记录，主键取 cli_order_item_id。
-- PN 命中口径: 医嘱内容包含静脉高营养或肠外营养；EN: 包含肠内或 en；DN: 包含膳食或饮食。
-- 旧脚本额外并入的 tpn_order_flag 不再参与 PN 判定，与 xlsx 口径保持一致。
-- 数据前置条件: 医嘱项所属就诊必须已同步至 inpatient_encounter（本表只覆盖住院就诊）。若该表与 inp_cli_order 的 encounter_id 区间不重叠，本表将无输出，需先排查 ODS 同步链路。
-- ============================================================
-- ------------------------------------------------------------
-- 00 主临时表: 营养相关住院医嘱项增量 key
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_treat_rec_main;
CREATE TABLE tmp.tmp_ntr_qctag_treat_rec_main
(
NTR_TREAT_REC_ID varchar(64),
NTR_TREAT_REC_ID_NUM numeric(19,
     0),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_ntr_qctag_treat_rec_main
(
NTR_TREAT_REC_ID,
NTR_TREAT_REC_ID_NUM,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(oi.cli_order_item_id AS VARCHAR) AS NTR_TREAT_REC_ID,
oi.cli_order_item_id AS NTR_TREAT_REC_ID_NUM,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
INNER JOIN ods_win60.inpatient_encounter ie
ON o.encounter_id = ie.encounter_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
AND (
LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(营养|肠内|肠外|膳食|饮食|静脉高营养|\mtpn\M)'
OR COALESCE(oi.nutrition_category_code,
     0) <> 0
)
AND (
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_treat_rec_main;
CREATE INDEX idx_tmp_ntr_qctag_treat_rec_main ON tmp.tmp_ntr_qctag_treat_rec_main
(
NTR_TREAT_REC_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
-- ------------------------------------------------------------
-- 01 业务结果表: 一条营养相关医嘱项一条床旁治疗记录
-- ------------------------------------------------------------
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_treat_rec_01_detail;
CREATE TABLE tmp.tmp_ntr_qctag_treat_rec_01_detail
(
NTR_TREAT_REC_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
NTR_TREAT_AT TIMESTAMP,
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
PN_THERAPY_FLAG varchar(8),
EN_THERAPY_FLAG varchar(8),
DN_THERAPY_FLAG varchar(8),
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
LOCAL_TABLE_CREATED_AT varchar(64)
);
INSERT INTO tmp.tmp_ntr_qctag_treat_rec_01_detail
(
NTR_TREAT_REC_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
NTR_TREAT_AT,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
PN_THERAPY_FLAG,
EN_THERAPY_FLAG,
DN_THERAPY_FLAG,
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
m.NTR_TREAT_REC_ID AS NTR_TREAT_REC_ID,
-- 营养治疗记录ID
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
-- 就诊ID
CAST(o.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
-- 就诊类型代码
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
-- 就诊类型编号
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
-- 就诊类型名称
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
-- 患者ID
CAST(COALESCE(ie.full_name,
     CAST(ie.encounter_id AS VARCHAR)) AS VARCHAR) AS FULL_NAME,
-- 患者姓名
COALESCE(o.start_at,
     o.prescribed_at,
     oi.created_at) AS NTR_TREAT_AT,
-- 营养治疗时间
CAST(COALESCE(o.prescribing_dept_id,
     ie.current_dept_id) AS VARCHAR) AS DEPT_ID,
-- 科室ID
CAST(COALESCE(o.prescribing_dept_id,
     ie.current_dept_id) AS VARCHAR) AS DEPT_NO,
-- 科室编号
CAST(ie.current_dept_name AS VARCHAR) AS DEPT_NAME,
-- 科室名称
CASE
WHEN LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(静脉高营养|肠外营养)' 
THEN '98175'
ELSE '98176'
END AS PN_THERAPY_FLAG,
-- 肠外营养治疗标志，98175=是，98176=否
CASE
WHEN LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(肠内|\men\M)' 
THEN '98175'  -- 词边界：避免商品牌名等词内 en 误命中
ELSE '98176'
END AS EN_THERAPY_FLAG,
-- 肠内营养治疗标志，98175=是，98176=否
CASE
WHEN LOWER(COALESCE(oi.order_item_content,
     '')) ~ '(膳食|饮食)' 
THEN '98175'
ELSE '98176'
END AS DN_THERAPY_FLAG,
-- 膳食营养治疗标志，98175=是，98176=否
CAST(o.cli_order_status AS VARCHAR) AS CURRENT_STATUS,
-- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
-- 院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
-- 院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
-- 医疗机构SOID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
-- 医院SOID
m.SYS_SOID AS SYS_SOID,
-- 系统SOID
CAST(COALESCE(oi.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
-- 删除标志
COALESCE(oi.created_at,
     o.created_at) AS CREATED_AT,
-- 创建时间
COALESCE(oi.modified_at,
     o.modified_at,
     oi.lake_modified_at) AS MODIFIED_AT,
-- 修改时间
'WIN60' AS SYS_DATA_SOURCE,
-- 系统数据来源
'0' AS IS_SYNC,
-- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
-- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
-- 本地修改时间
CAST(oi.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
-- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
-- 本地表创建时间
FROM tmp.tmp_ntr_qctag_treat_rec_main m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.NTR_TREAT_REC_ID_NUM = oi.cli_order_item_id
INNER JOIN ods_win60.inp_cli_order o
ON oi.cli_order_id = o.cli_order_id
INNER JOIN ods_win60.inpatient_encounter ie
ON o.encounter_id = ie.encounter_id
LEFT JOIN public.value_set enc_type_vs
ON CAST(o.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(o.lake_del_flag,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
;
DROP INDEX IF EXISTS tmp.idx_tmp_ntr_qctag_treat_rec_01_detail;
CREATE INDEX idx_tmp_ntr_qctag_treat_rec_01_detail ON tmp.tmp_ntr_qctag_treat_rec_01_detail
(
NTR_TREAT_REC_ID,
HOSP_SCOPE_SOID,
SYS_SOID
);
DELETE 
FROM public.NTR_QCTAG_TREAT_REC t
USING tmp.tmp_ntr_qctag_treat_rec_01_detail f
WHERE
t.NTR_TREAT_REC_ID = f.NTR_TREAT_REC_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
INSERT INTO public.NTR_QCTAG_TREAT_REC
(
NTR_TREAT_REC_ID,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
NTR_TREAT_AT,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
PN_THERAPY_FLAG,
EN_THERAPY_FLAG,
DN_THERAPY_FLAG,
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
f.NTR_TREAT_REC_ID,
f.ENCOUNTER_ID,
f.ENCOUNTER_TYPE_CODE,
f.ENCOUNTER_TYPE_NO,
f.ENCOUNTER_TYPE_NAME,
f.PERSON_ID,
f.FULL_NAME,
f.NTR_TREAT_AT,
f.DEPT_ID,
f.DEPT_NO,
f.DEPT_NAME,
f.PN_THERAPY_FLAG,
f.EN_THERAPY_FLAG,
f.DN_THERAPY_FLAG,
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
f.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ntr_qctag_treat_rec_01_detail f
;
```

