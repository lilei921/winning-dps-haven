# 作业: 医疗质量安全核心制度_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job503468047248910339 - EMR_QCTAG_INP_60)

目标表：PUBLIC.EMR_QCTAG_INP


```sql
-- ============================================================
-- EMR_QCTAG_INP 医疗质量安全核心制度 HDW 抽取脚本（优化版）
-- 目标表: public.EMR_QCTAG_INP
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 粒度: 文书粒度，MR_MANAGE_ID 取 ods_win60.inpatient_emr_set.inp_emr_set_id
-- 口径: 指标口径取 指标清单_V1.2.csv（医疗质量安全核心制度_33）与 01 质量指标核查协作_医疗质量安全核心制度ODS_SQL补全.xlsx
--       医疗质量安全核心制度 sheet 的 ODS_SQL 列，命中 10 行：第 34、49、52、53、55、58、76、79、96、113 行
--
-- 【本版优化说明】（原版在测试环境最终 
SELECT 输出 9045 亿行、76 秒写盘 70GB）
--   1. 早去重：原版 06_planop / 07_mdt / 11_key / 06_plan_hit / 06_surg_hit / 09_overlap
--      等表以文书粒度主临时表为驱动但没有聚合，按 ENCOUNTER_ID 回连后形成
--      文档数^4 的笛卡尔放大。改为以 (
SELECT DISTINCT ENCOUNTER_ID ...) 为驱动，
--      这些表的语义只依赖就诊号，结果不变，行数从 文档数 降为 1。
--   2. 显式统计：每张临时表落表后立即 ANALYZE。原版多数临时表 pg_statistic 为空、
--      计划器估行为 0，导致哈希表内存/连接方式全部失真并大量落盘。
--   3. 分布策略：小临时表 DISTRIBUTED REPLICATED、文档级表按 MR_MANAGE_ID 哈希分布，
--      消除与 ODS 表连接时的 Redistribute/Broadcast Motion。
--   4. 删除临时表上的 CREATE INDEX（Greenplum 下对这批小表无收益，只增加落盘与构建时间）。
--   5. 09_overlap 的术者/麻醉师自连接把重叠时间窗下推到 ON 条件，避免与全院历史台次交叉。
--   6. 主临时表把 mras_business_op_disc 与 inp_surgical_plan 两个无关联子表拆成两个 
UNION 分支。
--   7. OPER_CNT / SHIFT_CNT 改 COUNT(DISTINCT ...)，修正文书粒度导致的计数虚高。
-- ============================================================
-- ============================================================
-- EMR_QCTAG_INP 医疗质量安全核心制度 HDW 抽取脚本
-- 目标表: public.EMR_QCTAG_INP
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 粒度: 文书粒度，MR_MANAGE_ID 取 ods_win60.inpatient_emr_set.inp_emr_set_id
-- 口径: 指标口径取 指标清单_V1.2.csv（医疗质量安全核心制度_33）与 01 质量指标核查协作_医疗质量安全核心制度ODS_SQL补全.xlsx
--       医疗质量安全核心制度 sheet 的 ODS_SQL 列，命中 10 行：第 34、49、52、53、55、58、76、79、96、113 行
-- 说明: 手术、交接班、术前讨论、MDT、医师时间重合等按指标事实粒度为就诊级或手术级，本表为文书粒度，故按就诊级台账冗余到该就诊的每份文书行
--       下游指标按 COUNT(DISTINCT ENCOUNTER_ID) 或手术台账去重，不得直接对文书行计数作为手术例数
--       文书级指标（入院记录、出院小结、输血评估、输血后评估规范）按本文书自身属性输出
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_main;
CREATE TABLE tmp.tmp_emr_qctag_inp_main
(
MR_MANAGE_ID varchar(64),
SOURCE_INP_EMR_SET_ID numeric,
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_main
(
MR_MANAGE_ID,
SOURCE_INP_EMR_SET_ID,
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery ms
ON ms.encounter_id = ie.encounter_id
AND ms.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ms.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.shift_change_content sc
ON ie.encounter_id = sc.encounter_id
AND ie.hospital_soid = sc.hospital_soid
LEFT JOIN ods_win60.shift_change_record sr
ON sc.shift_change_record_id = sr.shift_change_record_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
sc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR sr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main dm
ON dm.encounter_id = ie.encounter_id
AND dm.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation dc
ON dc.mahp_dmts_id = dm.mahp_dmts_id
AND dc.hospital_soid = dm.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
dm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.mras_business_op_disc od
ON od.encounter_id = ie.encounter_id
AND od.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
od.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON co.encounter_id = ie.encounter_id
AND co.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.encounter_id = ie.encounter_id
AND oi.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.surgical_operator so
ON so.cli_order_item_id = oi.cli_order_item_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
so.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(es.inp_emr_set_id AS VARCHAR) AS MR_MANAGE_ID,
es.inp_emr_set_id AS SOURCE_INP_EMR_SET_ID,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
ie.encounter_id AS ENCOUNTER_ID_NUM,
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
COALESCE(hos.id,
     org.hospital_district_id,
     org.id) AS HOSPITAL_SOID,
COALESCE(org.id,
     '1') AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inp_surgical_plan sp
ON sp.encounter_id = ie.encounter_id
AND sp.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
ANALYZE tmp.tmp_emr_qctag_inp_main
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_01_base;
CREATE TABLE tmp.tmp_emr_qctag_inp_01_base
(
MR_MANAGE_ID varchar(64),
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
REQUEST_AT TIMESTAMP,
MR_SUBMIT_AT TIMESTAMP,
MR_TYPE_NO varchar(64),
MR_TYPE_NAME varchar(128),
MR_NAME varchar(256),
CURRENT_STATUS varchar(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT varchar(64),
HOSPITAL_AREA_ID varchar(64),
HOSPITAL_AREA_NO varchar(64),
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
)
DISTRIBUTED BY (MR_MANAGE_ID);
INSERT INTO tmp.tmp_emr_qctag_inp_01_base
(
MR_MANAGE_ID,
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
REQUEST_AT,
MR_SUBMIT_AT,
MR_TYPE_NO,
MR_TYPE_NAME,
MR_NAME,
CURRENT_STATUS,
IS_DEL,
CREATED_AT,
MODIFIED_AT,
SOURCE_TABLE_CREATED_AT,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT
m.MR_MANAGE_ID AS MR_MANAGE_ID,
m.ENCOUNTER_ID AS ENCOUNTER_ID,
m.ENCOUNTER_ID_NUM AS ENCOUNTER_ID_NUM,
m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
ie.full_name AS FULL_NAME,
es.inp_emr_set_created_at AS REQUEST_AT,
COALESCE(es.emr_set_submit_at,
     es.first_emr_set_submit_at) AS MR_SUBMIT_AT,
CAST(es.mrt_type_code AS VARCHAR) AS MR_TYPE_NO,
es.inp_emr_set_list_title AS MR_TYPE_NAME,
es.inp_emr_set_title AS MR_NAME,
CASE 
WHEN COALESCE(es.lake_del_flag,
     0) = 0 
THEN '1' 
ELSE '2' 
END AS CURRENT_STATUS,
CAST(COALESCE(es.lake_del_flag,
     0) AS SMALLINT) AS IS_DEL,
COALESCE(es.created_at,
     es.lake_modified_at) AS CREATED_AT,
COALESCE(es.modified_at,
     es.lake_modified_at) AS MODIFIED_AT,
CAST(es.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
hos.code AS HOSPITAL_AREA_NO,
m.HOSPITAL_SOID AS HOSPITAL_SOID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
m.SYS_SOID AS SYS_SOID
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
AND COALESCE(ie.lake_del_flag,
     0) = 0
;
ANALYZE tmp.tmp_emr_qctag_inp_01_base
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_02_surg;
CREATE TABLE tmp.tmp_emr_qctag_inp_02_surg
(
ENCOUNTER_ID varchar(64),
SURG_EXEC_ID varchar(64),
SURG_START_AT TIMESTAMP,
SURG_END_AT TIMESTAMP,
IS_L4 integer,
SURG_DATE DATE
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_02_surg
(
ENCOUNTER_ID,
SURG_EXEC_ID,
SURG_START_AT,
SURG_END_AT,
IS_L4,
SURG_DATE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(op.regoptid AS VARCHAR) AS SURG_EXEC_ID,
COALESCE(
CASE 
WHEN NULLIF(op.starttime,
     '') ~ '^[0-9]{4}[-/][0-9]{1,
    2}[-/][0-9]{1,
    2}' 
THEN CAST(NULLIF(op.starttime,
     '') AS TIMESTAMP) 
END,
op.opertime,
CASE 
WHEN NULLIF(op.operadate,
     '') ~ '^[0-9]{4}[-/][0-9]{1,
    2}[-/][0-9]{1,
    2}' 
THEN CAST(NULLIF(op.operadate,
     '') AS TIMESTAMP) 
END
) AS SURG_START_AT,
COALESCE(
CASE 
WHEN NULLIF(op.endtime,
     '') ~ '^[0-9]{4}[-/][0-9]{1,
    2}[-/][0-9]{1,
    2}' 
THEN CAST(NULLIF(op.endtime,
     '') AS TIMESTAMP) 
END,
op.outortime
) AS SURG_END_AT,
CASE 
WHEN CAST(op.optlevel AS VARCHAR) IN ('4',
     '04',
     '136619') 
OR CAST(op.optlevel AS VARCHAR) LIKE '%四%' 
THEN 1 
ELSE 0 
END AS IS_L4,
CAST(COALESCE(
CASE 
WHEN NULLIF(op.starttime,
     '') ~ '^[0-9]{4}[-/][0-9]{1,
    2}[-/][0-9]{1,
    2}' 
THEN CAST(NULLIF(op.starttime,
     '') AS TIMESTAMP) 
END,
op.opertime,
CASE 
WHEN NULLIF(op.operadate,
     '') ~ '^[0-9]{4}[-/][0-9]{1,
    2}[-/][0-9]{1,
    2}' 
THEN CAST(NULLIF(op.operadate,
     '') AS TIMESTAMP) 
END
) AS DATE) AS SURG_DATE
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_wn_sm.th_busi_operation_info op
ON ie.inpat_enc_reg_seq_no = op.inhospitalno
WHERE
COALESCE(op.lake_del_flag,
     0) = 0
;
ANALYZE tmp.tmp_emr_qctag_inp_02_surg
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_02_surg_rn;
CREATE TABLE tmp.tmp_emr_qctag_inp_02_surg_rn
(
ENCOUNTER_ID varchar(64),
SURG_EXEC_ID varchar(64),
SURG_START_AT TIMESTAMP,
SURG_END_AT TIMESTAMP,
IS_L4 integer,
SURG_DATE DATE,
RN numeric
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_02_surg_rn
(
ENCOUNTER_ID,
SURG_EXEC_ID,
SURG_START_AT,
SURG_END_AT,
IS_L4,
SURG_DATE,
RN
)
SELECT
ENCOUNTER_ID AS ENCOUNTER_ID,
SURG_EXEC_ID AS SURG_EXEC_ID,
SURG_START_AT AS SURG_START_AT,
SURG_END_AT AS SURG_END_AT,
IS_L4 AS IS_L4,
SURG_DATE AS SURG_DATE,
ROW_NUMBER() OVER (PARTITION BY ENCOUNTER_ID 
ORDER BY SURG_START_AT NULLS LAST,
     SURG_EXEC_ID) AS RN
FROM tmp.tmp_emr_qctag_inp_02_surg
;
ANALYZE tmp.tmp_emr_qctag_inp_02_surg_rn
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_02_surg_agg;
CREATE TABLE tmp.tmp_emr_qctag_inp_02_surg_agg
(
ENCOUNTER_ID varchar(64),
OP_PAT_FLAG varchar(8),
OPER_L4_FLAG varchar(8),
SURG_EXEC_ID varchar(64),
SURG_END_AT TIMESTAMP,
MIN_SURG_START_AT TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_02_surg_agg
(
ENCOUNTER_ID,
OP_PAT_FLAG,
OPER_L4_FLAG,
SURG_EXEC_ID,
SURG_END_AT,
MIN_SURG_START_AT
)
SELECT
ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN COUNT(SURG_EXEC_ID) > 0 
THEN '98175' 
ELSE '98176' 
END AS OP_PAT_FLAG,
CASE 
WHEN MAX(IS_L4) = 1 
THEN '98175' 
ELSE '98176' 
END AS OPER_L4_FLAG,
MAX(
CASE 
WHEN RN = 1 
THEN SURG_EXEC_ID 
END) AS SURG_EXEC_ID,
MAX(
CASE 
WHEN RN = 1 
THEN SURG_END_AT 
END) AS SURG_END_AT,
MIN(SURG_START_AT) AS MIN_SURG_START_AT
FROM tmp.tmp_emr_qctag_inp_02_surg_rn
GROUP BY
ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_02_surg_agg
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_03_hand;
CREATE TABLE tmp.tmp_emr_qctag_inp_03_hand
(
ENCOUNTER_ID varchar(64),
OP_DAY_HAND_FLAG varchar(8),
HANDOVER_AT TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_03_hand
(
ENCOUNTER_ID,
OP_DAY_HAND_FLAG,
HANDOVER_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN MAX(
CASE 
WHEN l4.SURG_DATE IS NOT NULL
AND CAST(DATE_TRUNC('day',
     COALESCE(sr.take_over_at,
     sr.hand_over_at,
     sr.shift_change_date)) AS DATE) = l4.SURG_DATE
AND COALESCE(sr.actual_hand_over_by,
     sr.hand_over_by) IS NOT NULL
AND COALESCE(sr.actual_take_over_by,
     sr.take_over_by) IS NOT NULL
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS OP_DAY_HAND_FLAG,
MAX(
CASE 
WHEN l4.SURG_DATE IS NOT NULL
AND CAST(DATE_TRUNC('day',
     COALESCE(sr.take_over_at,
     sr.hand_over_at,
     sr.shift_change_date)) AS DATE) = l4.SURG_DATE
AND COALESCE(sr.actual_hand_over_by,
     sr.hand_over_by) IS NOT NULL
AND COALESCE(sr.actual_take_over_by,
     sr.take_over_by) IS NOT NULL
THEN COALESCE(sr.take_over_at,
     sr.hand_over_at,
     sr.shift_change_date) 
END) AS HANDOVER_AT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.shift_change_content sc
ON ie.encounter_id = sc.encounter_id
AND ie.hospital_soid = sc.hospital_soid
INNER JOIN ods_win60.shift_change_record sr
ON sc.shift_change_record_id = sr.shift_change_record_id
LEFT JOIN tmp.tmp_emr_qctag_inp_02_surg l4
ON l4.ENCOUNTER_ID = m.ENCOUNTER_ID
AND l4.IS_L4 = 1
WHERE
COALESCE(sc.lake_del_flag,
     0) = 0
AND COALESCE(sr.lake_del_flag,
     0) = 0
AND sc.bed_side_flag = 98175
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_03_hand
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_04_trans;
CREATE TABLE tmp.tmp_emr_qctag_inp_04_trans
(
ENCOUNTER_ID varchar(64),
TRANS_FLAG varchar(8),
TRANS_AT TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_04_trans
(
ENCOUNTER_ID,
TRANS_FLAG,
TRANS_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%输血治疗同意%'
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%输血病程%'
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS TRANS_FLAG,
MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%输血治疗同意%'
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%输血病程%'
THEN COALESCE(es.emr_set_author_at,
     es.inp_emr_set_created_at) 
END) AS TRANS_AT
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_04_trans
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_04_emr;
CREATE TABLE tmp.tmp_emr_qctag_inp_04_emr
(
MR_MANAGE_ID varchar(64),
ADM_REC_FLAG varchar(8),
DISCH_SUM_FLAG varchar(8),
BLOOD_EVAL_FLAG varchar(8),
BLOOD_EVAL_NORM_FLAG varchar(8)
)
DISTRIBUTED BY (MR_MANAGE_ID);
INSERT INTO tmp.tmp_emr_qctag_inp_04_emr
(
MR_MANAGE_ID,
ADM_REC_FLAG,
DISCH_SUM_FLAG,
BLOOD_EVAL_FLAG,
BLOOD_EVAL_NORM_FLAG
)
SELECT DISTINCT
m.MR_MANAGE_ID AS MR_MANAGE_ID,
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%入院记录%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%入院记录%'
THEN '98175' 
ELSE '98176' 
END AS ADM_REC_FLAG,
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%出院小结%'
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%出院记录%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%出院小结%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%出院记录%'
THEN '98175' 
ELSE '98176' 
END AS DISCH_SUM_FLAG,
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%输血%'
AND (COALESCE(es.inp_emr_set_title,
     '') LIKE '%评估%' 
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%疗效%')
THEN '98175' 
ELSE '98176' 
END AS BLOOD_EVAL_FLAG,
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%输血%'
AND (COALESCE(es.inp_emr_set_title,
     '') LIKE '%评估%' 
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%疗效%')
AND t.TRANS_AT IS NOT NULL
AND COALESCE(es.emr_set_author_at,
     es.inp_emr_set_created_at,
     es.emr_set_submit_at) >= t.TRANS_AT
AND COALESCE(es.emr_set_author_at,
     es.inp_emr_set_created_at,
     es.emr_set_submit_at) <= t.TRANS_AT + INTERVAL '24 hours'
THEN '98175' 
ELSE '98176' 
END AS BLOOD_EVAL_NORM_FLAG
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
LEFT JOIN tmp.tmp_emr_qctag_inp_04_trans t
ON t.ENCOUNTER_ID = m.ENCOUNTER_ID
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
;
ANALYZE tmp.tmp_emr_qctag_inp_04_emr
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_emr_time;
CREATE TABLE tmp.tmp_emr_qctag_inp_05_emr_time
(
ENCOUNTER_ID varchar(64),
PREOP_DISC_AT TIMESTAMP,
CONSENT_AT TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_05_emr_time
(
ENCOUNTER_ID,
PREOP_DISC_AT,
CONSENT_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%术前讨论%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%术前讨论%'
THEN es.emr_set_submit_at 
END) AS PREOP_DISC_AT,
MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%手术同意书%'
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%手术知情同意%'
THEN es.emr_set_submit_at 
END) AS CONSENT_AT
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_05_emr_time
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_ord;
CREATE TABLE tmp.tmp_emr_qctag_inp_05_ord
(
ENCOUNTER_ID varchar(64),
ORDER_AT TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_05_ord
(
ENCOUNTER_ID,
ORDER_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(co.prescribed_at) AS ORDER_AT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
WHERE
COALESCE(co.lake_del_flag,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
AND oi.cs_type_code = 98103
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_05_ord
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_oper;
CREATE TABLE tmp.tmp_emr_qctag_inp_05_oper
(
ENCOUNTER_ID varchar(64),
OPER_CNT numeric,
MIN_SURGERY_DATE TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_05_oper
(
ENCOUNTER_ID,
OPER_CNT,
MIN_SURGERY_DATE
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(DISTINCT ms.inp_emr_mahp_surgery_id) AS OPER_CNT,
MIN(ms.surgery_date) AS MIN_SURGERY_DATE
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery ms
ON ms.encounter_id = ie.encounter_id
AND ms.hospital_soid = ie.hospital_soid
WHERE
COALESCE(ms.lake_del_flag,
     0) = 0
AND COALESCE(ms.is_del,
     0) = 0
AND COALESCE(ms.surgical_property_name,
     'x') NOT LIKE '%急诊%'
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_05_oper
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_preop;
CREATE TABLE tmp.tmp_emr_qctag_inp_05_preop
(
ENCOUNTER_ID varchar(64),
PREOP_DISC_FLAG varchar(8)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_05_preop
(
ENCOUNTER_ID,
PREOP_DISC_FLAG
)
SELECT
o.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN t.PREOP_DISC_AT IS NOT NULL
AND (r.ORDER_AT IS NULL 
OR t.PREOP_DISC_AT <= r.ORDER_AT)
AND (t.CONSENT_AT IS NULL 
OR t.PREOP_DISC_AT <= t.CONSENT_AT)
AND o.OPER_CNT > 0
THEN '98175' 
ELSE '98176' 
END AS PREOP_DISC_FLAG
FROM tmp.tmp_emr_qctag_inp_05_oper o
LEFT JOIN tmp.tmp_emr_qctag_inp_05_emr_time t
ON t.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_05_ord r
ON r.ENCOUNTER_ID = o.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_05_preop
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_plan;
CREATE TABLE tmp.tmp_emr_qctag_inp_06_plan
(
ENCOUNTER_ID varchar(64),
PLAN_KEY varchar(500)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_06_plan
(
ENCOUNTER_ID,
PLAN_KEY
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
REGEXP_REPLACE(
COALESCE(oi.order_item_content,
     ''),
'[[:space:]　（）［］，,
    、；' || CHR(59) || '：:。.－_/·…术-]',
'',
'g'
),
'[',
     ''),
     ']',
     ''),
     '麻醉',
     ''),
     '全麻',
     ''),
     '局麻',
     '') AS PLAN_KEY
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inp_cli_order_item oi
ON m.ENCOUNTER_ID_NUM = oi.encounter_id
AND m.SOURCE_HOSPITAL_SOID = oi.hospital_soid
WHERE
COALESCE(oi.lake_del_flag,
     0) = 0
AND oi.cs_type_code = 98103
;
ANALYZE tmp.tmp_emr_qctag_inp_06_plan
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_act;
CREATE TABLE tmp.tmp_emr_qctag_inp_06_act
(
ENCOUNTER_ID varchar(64),
ACT_KEY varchar(500),
CHIEF_ID varchar(500),
SURGERY_DATE TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_06_act
(
ENCOUNTER_ID,
ACT_KEY,
CHIEF_ID,
SURGERY_DATE
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
REGEXP_REPLACE(
COALESCE(ms.surgery_name,
     ''),
'[[:space:]　（）［］，,
    、；' || CHR(59) || '：:。.－_/·…术-]',
'',
'g'
),
'[',
     ''),
     ']',
     ''),
     '麻醉',
     ''),
     '全麻',
     ''),
     '局麻',
     '') AS ACT_KEY,
REPLACE(COALESCE(ms.surgery_chief_id_set,
     ''),
     ' ',
     '') AS CHIEF_ID,
ms.surgery_date AS SURGERY_DATE
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery ms
ON ms.encounter_id = ie.encounter_id
AND ms.hospital_soid = ie.hospital_soid
WHERE
COALESCE(ms.lake_del_flag,
     0) = 0
AND COALESCE(ms.is_del,
     0) = 0
;
ANALYZE tmp.tmp_emr_qctag_inp_06_act
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_emerg;
CREATE TABLE tmp.tmp_emr_qctag_inp_06_emerg
(
ENCOUNTER_ID varchar(64),
EMERG_FLAG integer
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_06_emerg
(
ENCOUNTER_ID,
EMERG_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MAX(
CASE 
WHEN sp.emergency_entrance_flag = 1 
THEN 1 
ELSE 0 
END) AS EMERG_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_surgical_plan sp
ON sp.encounter_id = ie.encounter_id
AND sp.hospital_soid = ie.hospital_soid
WHERE
COALESCE(sp.lake_del_flag,
     0) = 0
AND COALESCE(sp.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_06_emerg
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_plan_doc;
CREATE TABLE tmp.tmp_emr_qctag_inp_06_plan_doc
(
ENCOUNTER_ID varchar(64),
SURGEON_ID varchar(64),
PRESCRIBED_AT TIMESTAMP,
PLAN_KEY varchar(500)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_06_plan_doc
(
ENCOUNTER_ID,
SURGEON_ID,
PRESCRIBED_AT,
PLAN_KEY
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CAST(so.surgeon_id AS VARCHAR) AS SURGEON_ID,
co.prescribed_at AS PRESCRIBED_AT,
REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
REGEXP_REPLACE(
COALESCE(oi.order_item_content,
     ''),
'[[:space:]　（）［］，,
    、；' || CHR(59) || '：:。.－_/·…术-]',
'',
'g'
),
'[',
     ''),
     ']',
     ''),
     '麻醉',
     ''),
     '全麻',
     ''),
     '局麻',
     '') AS PLAN_KEY
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
ON ie.encounter_id = co.encounter_id
AND ie.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = co.cli_order_id
AND oi.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.surgical_operator so
ON so.cli_order_item_id = oi.cli_order_item_id
WHERE
COALESCE(co.lake_del_flag,
     0) = 0
AND COALESCE(oi.lake_del_flag,
     0) = 0
AND COALESCE(so.lake_del_flag,
     0) = 0
AND COALESCE(so.is_del,
     0) = 0
AND so.surgeon_id IS NOT NULL
AND oi.cs_type_code = 98103
;
ANALYZE tmp.tmp_emr_qctag_inp_06_plan_doc
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_plan_hit;
CREATE TABLE tmp.tmp_emr_qctag_inp_06_plan_hit
(
ENCOUNTER_ID varchar(64)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_06_plan_hit
(
ENCOUNTER_ID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID
FROM (
SELECT DISTINCT ENCOUNTER_ID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN tmp.tmp_emr_qctag_inp_06_plan p
ON p.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN tmp.tmp_emr_qctag_inp_06_act a
ON a.ENCOUNTER_ID = m.ENCOUNTER_ID
WHERE
LENGTH(a.ACT_KEY) >= 2
AND LENGTH(p.PLAN_KEY) >= 2
AND (STRPOS(a.ACT_KEY,
     p.PLAN_KEY) > 0 
OR STRPOS(p.PLAN_KEY,
     a.ACT_KEY) > 0)
;
ANALYZE tmp.tmp_emr_qctag_inp_06_plan_hit
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_surg_hit;
CREATE TABLE tmp.tmp_emr_qctag_inp_06_surg_hit
(
ENCOUNTER_ID varchar(64)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_06_surg_hit
(
ENCOUNTER_ID
)
SELECT DISTINCT
m.ENCOUNTER_ID AS ENCOUNTER_ID
FROM (
SELECT DISTINCT ENCOUNTER_ID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN tmp.tmp_emr_qctag_inp_06_plan_doc pd
ON pd.ENCOUNTER_ID = m.ENCOUNTER_ID
INNER JOIN tmp.tmp_emr_qctag_inp_06_act a
ON a.ENCOUNTER_ID = m.ENCOUNTER_ID
WHERE
a.CHIEF_ID <> ''
AND pd.SURGEON_ID = a.CHIEF_ID
AND pd.PRESCRIBED_AT <= a.SURGERY_DATE
AND pd.PRESCRIBED_AT >= a.SURGERY_DATE - INTERVAL '60 days'
AND LENGTH(a.ACT_KEY) >= 2
AND LENGTH(pd.PLAN_KEY) >= 2
AND (STRPOS(a.ACT_KEY,
     pd.PLAN_KEY) > 0 
OR STRPOS(pd.PLAN_KEY,
     a.ACT_KEY) > 0)
;
ANALYZE tmp.tmp_emr_qctag_inp_06_surg_hit
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_planop;
CREATE TABLE tmp.tmp_emr_qctag_inp_06_planop
(
ENCOUNTER_ID varchar(64),
PLAN_OP_MATCH_FLAG varchar(8),
SURG_MATCH_FLAG varchar(8)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_06_planop
(
ENCOUNTER_ID,
PLAN_OP_MATCH_FLAG,
SURG_MATCH_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN COALESCE(e.EMERG_FLAG,
     0) = 0 
AND ph.ENCOUNTER_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS PLAN_OP_MATCH_FLAG,
CASE 
WHEN COALESCE(e.EMERG_FLAG,
     0) = 0 
AND sh.ENCOUNTER_ID IS NOT NULL 
THEN '98175' 
ELSE '98176' 
END AS SURG_MATCH_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID
FROM tmp.tmp_emr_qctag_inp_main) m
LEFT JOIN tmp.tmp_emr_qctag_inp_06_emerg e
ON e.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_06_plan_hit ph
ON ph.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_06_surg_hit sh
ON sh.ENCOUNTER_ID = m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_06_planop
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_07_l4;
CREATE TABLE tmp.tmp_emr_qctag_inp_07_l4
(
ENCOUNTER_ID varchar(64),
L4_OPER_AT TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_07_l4
(
ENCOUNTER_ID,
L4_OPER_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(COALESCE(dc.operation_start_at,
     dc.operation_performed_at)) AS L4_OPER_AT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main dm
ON dm.encounter_id = ie.encounter_id
AND dm.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation dc
ON dc.mahp_dmts_id = dm.mahp_dmts_id
AND dc.hospital_soid = dm.hospital_soid
WHERE
COALESCE(dm.lake_del_flag,
     0) = 0
AND COALESCE(dc.lake_del_flag,
     0) = 0
AND (dc.operation_grade_code = 136619 
OR COALESCE(dc.operation_grade_name,
     '') LIKE '%四级%')
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_07_l4
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_07_mdt_doc;
CREATE TABLE tmp.tmp_emr_qctag_inp_07_mdt_doc
(
ENCOUNTER_ID varchar(64),
MDT_DOC_AT TIMESTAMP,
MDT_SUBMIT_AT TIMESTAMP
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_07_mdt_doc
(
ENCOUNTER_ID,
MDT_DOC_AT,
MDT_SUBMIT_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%多学科%'
OR UPPER(COALESCE(es.inp_emr_set_title,
     '')) LIKE '%MDT%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%多学科%'
OR UPPER(COALESCE(es.inp_emr_set_list_title,
     '')) LIKE '%MDT%'
THEN COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at) 
END) AS MDT_DOC_AT,
MIN(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%多学科%'
OR UPPER(COALESCE(es.inp_emr_set_title,
     '')) LIKE '%MDT%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%多学科%'
OR UPPER(COALESCE(es.inp_emr_set_list_title,
     '')) LIKE '%MDT%'
THEN es.emr_set_submit_at 
END) AS MDT_SUBMIT_AT
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_07_mdt_doc
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_07_mdt;
CREATE TABLE tmp.tmp_emr_qctag_inp_07_mdt
(
ENCOUNTER_ID varchar(64),
PREOP_MDT_DISC_FLAG varchar(8),
PREOP_L4_MDT_DISC_FLAG varchar(8),
SURG_L4_MDT_COMP_FLAG varchar(8)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_07_mdt
(
ENCOUNTER_ID,
PREOP_MDT_DISC_FLAG,
PREOP_L4_MDT_DISC_FLAG,
SURG_L4_MDT_COMP_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN d.MDT_DOC_AT IS NOT NULL
AND s.MIN_SURG_START_AT IS NOT NULL
AND d.MDT_DOC_AT < s.MIN_SURG_START_AT
THEN '98175' 
ELSE '98176' 
END AS PREOP_MDT_DISC_FLAG,
CASE 
WHEN l4.L4_OPER_AT IS NOT NULL
AND d.MDT_DOC_AT IS NOT NULL
AND d.MDT_DOC_AT < l4.L4_OPER_AT
THEN '98175' 
ELSE '98176' 
END AS PREOP_L4_MDT_DISC_FLAG,
CASE 
WHEN l4.L4_OPER_AT IS NOT NULL
AND d.MDT_SUBMIT_AT IS NOT NULL
AND d.MDT_SUBMIT_AT < l4.L4_OPER_AT
THEN '98175' 
ELSE '98176' 
END AS SURG_L4_MDT_COMP_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID
FROM tmp.tmp_emr_qctag_inp_main) m
LEFT JOIN tmp.tmp_emr_qctag_inp_07_mdt_doc d
ON d.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_07_l4 l4
ON l4.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_02_surg_agg s
ON s.ENCOUNTER_ID = m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_07_mdt
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_08_disrgn;
CREATE TABLE tmp.tmp_emr_qctag_inp_08_disrgn
(
ENCOUNTER_ID varchar(64),
SURG_IN_DISC_FLAG varchar(8)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_08_disrgn
(
ENCOUNTER_ID,
SURG_IN_DISC_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN MAX(COALESCE(od.preop_disc_attended,
     0)) >= 1 
THEN '98175' 
ELSE '98176' 
END AS SURG_IN_DISC_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.mras_business_op_disc od
ON od.encounter_id = ie.encounter_id
AND od.hospital_soid = ie.hospital_soid
WHERE
COALESCE(od.lake_del_flag,
     0) = 0
AND COALESCE(od.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_08_disrgn
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_09_overlap;
CREATE TABLE tmp.tmp_emr_qctag_inp_09_overlap
(
ENCOUNTER_ID varchar(64),
SURG_OVERLAP_FLAG varchar(8),
ANES_OVERLAP_FLAG varchar(8)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_09_overlap
(
ENCOUNTER_ID,
SURG_OVERLAP_FLAG,
ANES_OVERLAP_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN MAX(
CASE 
WHEN b.mahp_dmts_id IS NOT NULL
AND b.operation_start_at < a.operation_end_at
AND b.operation_start_at >= a.operation_start_at
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS SURG_OVERLAP_FLAG,
CASE 
WHEN MAX(
CASE 
WHEN c.mahp_dmts_id IS NOT NULL
AND c.anes_start_at < a.anesthesia_end_time
AND c.anes_start_at >= a.anes_start_at
THEN 1 
ELSE 0 
END) = 1 
THEN '98175' 
ELSE '98176' 
END AS ANES_OVERLAP_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_main dm
ON dm.encounter_id = ie.encounter_id
AND dm.hospital_soid = ie.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation a
ON a.mahp_dmts_id = dm.mahp_dmts_id
AND a.hospital_soid = dm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_clinical_operation b
ON b.surgeon_id = a.surgeon_id
AND b.hospital_soid = a.hospital_soid
AND b.mahp_dmts_id <> a.mahp_dmts_id
AND b.operation_start_at >= a.operation_start_at - INTERVAL '1 day'
AND b.operation_start_at <  a.operation_end_at
LEFT JOIN ods_win60.mahp_dmts_clinical_operation c
ON c.anes_doct_id = a.anes_doct_id
AND c.hospital_soid = a.hospital_soid
AND c.mahp_dmts_id <> a.mahp_dmts_id
AND c.anes_start_at >= a.anes_start_at - INTERVAL '1 day'
AND c.anes_start_at <  a.anesthesia_end_time
WHERE
COALESCE(dm.lake_del_flag,
     0) = 0
AND COALESCE(a.lake_del_flag,
     0) = 0
AND COALESCE(b.lake_del_flag,
     0) = 0
AND COALESCE(c.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_09_overlap
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_11_doc;
CREATE TABLE tmp.tmp_emr_qctag_inp_11_doc
(
ENCOUNTER_ID varchar(64),
ADM_DOC_FLAG integer,
DISCH_DOC_FLAG integer,
PROGRESS_DOC_FLAG integer,
SURG_DOC_FLAG integer,
ROUND_DOC_FLAG integer
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_11_doc
(
ENCOUNTER_ID,
ADM_DOC_FLAG,
DISCH_DOC_FLAG,
PROGRESS_DOC_FLAG,
SURG_DOC_FLAG,
ROUND_DOC_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%入院记录%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%入院记录%'
THEN 1 
ELSE 0 
END) AS ADM_DOC_FLAG,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%出院小结%'
OR COALESCE(es.inp_emr_set_title,
     '') LIKE '%出院记录%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%出院小结%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%出院记录%'
THEN 1 
ELSE 0 
END) AS DISCH_DOC_FLAG,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%病程记录%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%病程记录%'
THEN 1 
ELSE 0 
END) AS PROGRESS_DOC_FLAG,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%手术记录%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%手术记录%'
THEN 1 
ELSE 0 
END) AS SURG_DOC_FLAG,
MAX(
CASE 
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%查房%'
OR COALESCE(es.inp_emr_set_list_title,
     '') LIKE '%查房%'
THEN 1 
ELSE 0 
END) AS ROUND_DOC_FLAG
FROM tmp.tmp_emr_qctag_inp_main m
INNER JOIN ods_win60.inpatient_emr_set es
ON m.SOURCE_INP_EMR_SET_ID = es.inp_emr_set_id
AND m.SOURCE_HOSPITAL_SOID = es.hospital_soid
WHERE
COALESCE(es.lake_del_flag,
     0) = 0
AND COALESCE(es.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_11_doc
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_11_shift;
CREATE TABLE tmp.tmp_emr_qctag_inp_11_shift
(
ENCOUNTER_ID varchar(64),
SHIFT_CNT numeric
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_11_shift
(
ENCOUNTER_ID,
SHIFT_CNT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
COUNT(DISTINCT sc.shift_change_content_id) AS SHIFT_CNT
FROM (
SELECT DISTINCT ENCOUNTER_ID,
     ENCOUNTER_ID_NUM,
     SOURCE_HOSPITAL_SOID
FROM tmp.tmp_emr_qctag_inp_main) m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.shift_change_content sc
ON ie.encounter_id = sc.encounter_id
AND ie.hospital_soid = sc.hospital_soid
WHERE
COALESCE(sc.lake_del_flag,
     0) = 0
GROUP BY
m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_11_shift
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_11_key;
CREATE TABLE tmp.tmp_emr_qctag_inp_11_key
(
ENCOUNTER_ID varchar(64),
KEY_REC_COMP_FLAG varchar(8),
KEY_ACT_COMP_FLAG varchar(8)
)
DISTRIBUTED REPLICATED;
INSERT INTO tmp.tmp_emr_qctag_inp_11_key
(
ENCOUNTER_ID,
KEY_REC_COMP_FLAG,
KEY_ACT_COMP_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
CASE 
WHEN COALESCE(d.ADM_DOC_FLAG,
     0) = 1
AND COALESCE(d.DISCH_DOC_FLAG,
     0) = 1
AND COALESCE(d.PROGRESS_DOC_FLAG,
     0) = 1
AND (COALESCE(s.OP_PAT_FLAG,
     '98176') = '98176' 
OR COALESCE(d.SURG_DOC_FLAG,
     0) = 1)
THEN '98175' 
ELSE '98176' 
END AS KEY_REC_COMP_FLAG,
CASE 
WHEN COALESCE(d.ROUND_DOC_FLAG,
     0) = 1
AND COALESCE(sh.SHIFT_CNT,
     0) > 0
AND (COALESCE(s.OP_PAT_FLAG,
     '98176') = '98176' 
OR COALESCE(p.PREOP_DISC_FLAG,
     '98176') = '98175')
THEN '98175' 
ELSE '98176' 
END AS KEY_ACT_COMP_FLAG
FROM (
SELECT DISTINCT ENCOUNTER_ID
FROM tmp.tmp_emr_qctag_inp_main) m
LEFT JOIN tmp.tmp_emr_qctag_inp_11_doc d
ON d.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_11_shift sh
ON sh.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_02_surg_agg s
ON s.ENCOUNTER_ID = m.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_05_preop p
ON p.ENCOUNTER_ID = m.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_11_key
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_99_final;
CREATE TABLE tmp.tmp_emr_qctag_inp_99_final
(
MR_MANAGE_ID varchar(64),
REQUEST_AT TIMESTAMP,
ENCOUNTER_ID varchar(64),
ENCOUNTER_TYPE_CODE varchar(64),
ENCOUNTER_TYPE_NO varchar(64),
ENCOUNTER_TYPE_NAME varchar(128),
PERSON_ID varchar(64),
FULL_NAME varchar(128),
MR_SUBMIT_AT TIMESTAMP,
HANDOVER_AT TIMESTAMP,
MR_TYPE_NO varchar(64),
MR_TYPE_NAME varchar(128),
MR_NAME varchar(256),
SURG_EXEC_ID varchar(64),
SURG_END_AT TIMESTAMP,
BLD_TRANFUSION_ID varchar(8),
ADM_REC_FLAG varchar(8),
DISCH_SUM_FLAG varchar(8),
BLOOD_EVAL_FLAG varchar(8),
BLOOD_EVAL_NORM_FLAG varchar(8),
OP_PAT_FLAG varchar(8),
OP_DAY_HAND_FLAG varchar(8),
PREOP_DISC_FLAG varchar(8),
SURG_IN_DISC_FLAG varchar(8),
PLAN_OP_MATCH_FLAG varchar(8),
SURG_MATCH_FLAG varchar(8),
SURG_OVERLAP_FLAG varchar(8),
ANES_OVERLAP_FLAG varchar(8),
PREOP_MDT_DISC_FLAG varchar(8),
PREOP_L4_MDT_DISC_FLAG varchar(8),
SURG_L4_MDT_COMP_FLAG varchar(8),
KEY_REC_COMP_FLAG varchar(8),
KEY_ACT_COMP_FLAG varchar(8),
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
)
DISTRIBUTED BY (MR_MANAGE_ID);
INSERT INTO tmp.tmp_emr_qctag_inp_99_final
(
MR_MANAGE_ID,
REQUEST_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
MR_SUBMIT_AT,
HANDOVER_AT,
MR_TYPE_NO,
MR_TYPE_NAME,
MR_NAME,
SURG_EXEC_ID,
SURG_END_AT,
BLD_TRANFUSION_ID,
ADM_REC_FLAG,
DISCH_SUM_FLAG,
BLOOD_EVAL_FLAG,
BLOOD_EVAL_NORM_FLAG,
OP_PAT_FLAG,
OP_DAY_HAND_FLAG,
PREOP_DISC_FLAG,
SURG_IN_DISC_FLAG,
PLAN_OP_MATCH_FLAG,
SURG_MATCH_FLAG,
SURG_OVERLAP_FLAG,
ANES_OVERLAP_FLAG,
PREOP_MDT_DISC_FLAG,
PREOP_L4_MDT_DISC_FLAG,
SURG_L4_MDT_COMP_FLAG,
KEY_REC_COMP_FLAG,
KEY_ACT_COMP_FLAG,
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
b.MR_MANAGE_ID AS MR_MANAGE_ID,
     -- 病历文书管理标识
b.REQUEST_AT AS REQUEST_AT,
     -- 病历文书创建或申请时间
b.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
b.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
b.FULL_NAME AS FULL_NAME,
     -- 姓名
b.MR_SUBMIT_AT AS MR_SUBMIT_AT,
     -- 病历提交时间
h.HANDOVER_AT AS HANDOVER_AT,
     -- 床旁交接班记录时间
b.MR_TYPE_NO AS MR_TYPE_NO,
     -- 病历类型编码
b.MR_TYPE_NAME AS MR_TYPE_NAME,
     -- 病历类型名称
b.MR_NAME AS MR_NAME,
     -- 病历文书名称
s.SURG_EXEC_ID AS SURG_EXEC_ID,
     -- 手术执行记录标识
s.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
CASE 
WHEN COALESCE(t.TRANS_FLAG,
     '98176') = '98175' 
THEN '98175' 
ELSE '98176' 
END AS BLD_TRANFUSION_ID,
     -- 输血治疗标志，98175=是，98176=否
COALESCE(e.ADM_REC_FLAG,
     '98176') AS ADM_REC_FLAG,
     -- 入院记录标志
COALESCE(e.DISCH_SUM_FLAG,
     '98176') AS DISCH_SUM_FLAG,
     -- 出院小结标志
COALESCE(e.BLOOD_EVAL_FLAG,
     '98176') AS BLOOD_EVAL_FLAG,
     -- 输血记录评估单标志
COALESCE(e.BLOOD_EVAL_NORM_FLAG,
     '98176') AS BLOOD_EVAL_NORM_FLAG,
     -- 输血后评估记录规范标志
COALESCE(s.OP_PAT_FLAG,
     '98176') AS OP_PAT_FLAG,
     -- 手术患者标志
COALESCE(h.OP_DAY_HAND_FLAG,
     '98176') AS OP_DAY_HAND_FLAG,
     -- 手术当日床旁交接班标志
COALESCE(p.PREOP_DISC_FLAG,
     '98176') AS PREOP_DISC_FLAG,
     -- 术前讨论完成标志
CASE 
WHEN COALESCE(p.PREOP_DISC_FLAG,
     '98176') = '98175'
AND COALESCE(r.SURG_IN_DISC_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176' 
END AS SURG_IN_DISC_FLAG,
     -- 术者参加术前讨论标志
COALESCE(pl.PLAN_OP_MATCH_FLAG,
     '98176') AS PLAN_OP_MATCH_FLAG,
     -- 术前计划手术一致标志
COALESCE(pl.SURG_MATCH_FLAG,
     '98176') AS SURG_MATCH_FLAG,
     -- 术者一致标志
COALESCE(o.SURG_OVERLAP_FLAG,
     '98176') AS SURG_OVERLAP_FLAG,
     -- 手术医师时间重合标志
COALESCE(o.ANES_OVERLAP_FLAG,
     '98176') AS ANES_OVERLAP_FLAG,
     -- 麻醉医师时间重合标志
COALESCE(md.PREOP_MDT_DISC_FLAG,
     '98176') AS PREOP_MDT_DISC_FLAG,
     -- 术前MDT讨论完成标志
COALESCE(md.PREOP_L4_MDT_DISC_FLAG,
     '98176') AS PREOP_L4_MDT_DISC_FLAG,
     -- 四级手术术前MDT讨论标志
COALESCE(md.SURG_L4_MDT_COMP_FLAG,
     '98176') AS SURG_L4_MDT_COMP_FLAG,
     -- 四级手术MDT完成标志
COALESCE(k.KEY_REC_COMP_FLAG,
     '98176') AS KEY_REC_COMP_FLAG,
     -- 关键诊疗记录完整标志
COALESCE(k.KEY_ACT_COMP_FLAG,
     '98176') AS KEY_ACT_COMP_FLAG,
     -- 关键诊疗行为相关记录完整的住院标志
b.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态，1=启用，2=停用
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
b.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
b.SYS_SOID AS SYS_SOID,
     -- 系统SOID
b.IS_DEL AS IS_DEL,
     -- 逻辑删除
b.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
b.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
'WIN60' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间，取源端主表 lake_modified_at
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT,
     -- 本地表创建时间
ROW_NUMBER() OVER (PARTITION BY b.MR_MANAGE_ID,
     b.SYS_SOID 
ORDER BY b.MODIFIED_AT DESC NULLS LAST,
     b.HOSP_SCOPE_SOID) AS RN
FROM tmp.tmp_emr_qctag_inp_01_base b
LEFT JOIN tmp.tmp_emr_qctag_inp_02_surg_agg s
ON s.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_03_hand h
ON h.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_04_emr e
ON e.MR_MANAGE_ID = b.MR_MANAGE_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_04_trans t
ON t.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_05_preop p
ON p.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_06_planop pl
ON pl.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_07_mdt md
ON md.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_08_disrgn r
ON r.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_09_overlap o
ON o.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN tmp.tmp_emr_qctag_inp_11_key k
ON k.ENCOUNTER_ID = b.ENCOUNTER_ID
;
ANALYZE tmp.tmp_emr_qctag_inp_99_final
;
DELETE 
FROM public.EMR_QCTAG_INP t
USING tmp.tmp_emr_qctag_inp_main m
WHERE
t.MR_MANAGE_ID = m.MR_MANAGE_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.EMR_QCTAG_INP
(
MR_MANAGE_ID,
REQUEST_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
MR_SUBMIT_AT,
HANDOVER_AT,
MR_TYPE_NO,
MR_TYPE_NAME,
MR_NAME,
SURG_EXEC_ID,
SURG_END_AT,
BLD_TRANFUSION_ID,
ADM_REC_FLAG,
DISCH_SUM_FLAG,
BLOOD_EVAL_FLAG,
BLOOD_EVAL_NORM_FLAG,
OP_PAT_FLAG,
OP_DAY_HAND_FLAG,
PREOP_DISC_FLAG,
SURG_IN_DISC_FLAG,
PLAN_OP_MATCH_FLAG,
SURG_MATCH_FLAG,
SURG_OVERLAP_FLAG,
ANES_OVERLAP_FLAG,
PREOP_MDT_DISC_FLAG,
PREOP_L4_MDT_DISC_FLAG,
SURG_L4_MDT_COMP_FLAG,
KEY_REC_COMP_FLAG,
KEY_ACT_COMP_FLAG,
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
f.MR_MANAGE_ID AS MR_MANAGE_ID,
     -- 病历文书管理标识
f.REQUEST_AT AS REQUEST_AT,
     -- 病历文书创建或申请时间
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
f.MR_SUBMIT_AT AS MR_SUBMIT_AT,
     -- 病历提交时间
f.HANDOVER_AT AS HANDOVER_AT,
     -- 床旁交接班记录时间
f.MR_TYPE_NO AS MR_TYPE_NO,
     -- 病历类型编码
f.MR_TYPE_NAME AS MR_TYPE_NAME,
     -- 病历类型名称
f.MR_NAME AS MR_NAME,
     -- 病历文书名称
f.SURG_EXEC_ID AS SURG_EXEC_ID,
     -- 手术执行记录标识
f.SURG_END_AT AS SURG_END_AT,
     -- 手术结束时间
f.BLD_TRANFUSION_ID AS BLD_TRANFUSION_ID,
     -- 输血治疗标志，98175=是，98176=否
f.ADM_REC_FLAG AS ADM_REC_FLAG,
     -- 入院记录标志
f.DISCH_SUM_FLAG AS DISCH_SUM_FLAG,
     -- 出院小结标志
f.BLOOD_EVAL_FLAG AS BLOOD_EVAL_FLAG,
     -- 输血记录评估单标志
f.BLOOD_EVAL_NORM_FLAG AS BLOOD_EVAL_NORM_FLAG,
     -- 输血后评估记录规范标志
f.OP_PAT_FLAG AS OP_PAT_FLAG,
     -- 手术患者标志
f.OP_DAY_HAND_FLAG AS OP_DAY_HAND_FLAG,
     -- 手术当日床旁交接班标志
f.PREOP_DISC_FLAG AS PREOP_DISC_FLAG,
     -- 术前讨论完成标志
f.SURG_IN_DISC_FLAG AS SURG_IN_DISC_FLAG,
     -- 术者参加术前讨论标志
f.PLAN_OP_MATCH_FLAG AS PLAN_OP_MATCH_FLAG,
     -- 术前计划手术一致标志
f.SURG_MATCH_FLAG AS SURG_MATCH_FLAG,
     -- 术者一致标志
f.SURG_OVERLAP_FLAG AS SURG_OVERLAP_FLAG,
     -- 手术医师时间重合标志
f.ANES_OVERLAP_FLAG AS ANES_OVERLAP_FLAG,
     -- 麻醉医师时间重合标志
f.PREOP_MDT_DISC_FLAG AS PREOP_MDT_DISC_FLAG,
     -- 术前MDT讨论完成标志
f.PREOP_L4_MDT_DISC_FLAG AS PREOP_L4_MDT_DISC_FLAG,
     -- 四级手术术前MDT讨论标志
f.SURG_L4_MDT_COMP_FLAG AS SURG_L4_MDT_COMP_FLAG,
     -- 四级手术MDT完成标志
f.KEY_REC_COMP_FLAG AS KEY_REC_COMP_FLAG,
     -- 关键诊疗记录完整标志
f.KEY_ACT_COMP_FLAG AS KEY_ACT_COMP_FLAG,
     -- 关键诊疗行为相关记录完整的住院标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态，1=启用，2=停用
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
FROM tmp.tmp_emr_qctag_inp_99_final f
WHERE
f.RN = 1
;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_99_final;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_11_key;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_11_shift;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_11_doc;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_09_overlap;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_08_disrgn;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_07_mdt;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_07_mdt_doc;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_07_l4;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_planop;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_surg_hit;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_plan_hit;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_plan_doc;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_emerg;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_act;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_06_plan;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_preop;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_oper;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_ord;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_05_emr_time;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_04_emr;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_04_trans;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_03_hand;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_02_surg_agg;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_02_surg_rn;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_02_surg;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_01_base;
DROP TABLE IF EXISTS tmp.tmp_emr_qctag_inp_main;
```

