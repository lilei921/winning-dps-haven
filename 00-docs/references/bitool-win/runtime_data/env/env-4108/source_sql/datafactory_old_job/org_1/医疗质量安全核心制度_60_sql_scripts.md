# 作业: 医疗质量安全核心制度_60 - SQL脚本

共 4 个子作业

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

## 子作业 2 (job503468047248910341 - INP_QCTAG_CLINIC_ORDER_60)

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

## 子作业 3 (job503468047248910343 - INP_QCTAG_CONSULT_60)

目标表：PUBLIC.INP_QCTAG_CONSULT


```sql
-- ============================================================
-- INP_QCTAG_CONSULT 医疗质量安全核心制度 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_CONSULT
-- 源库: ods_win60
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- 指标口径: IP_WDR_CSL_PAT_CNT_ECSL10M、IP_WDR_CSL_PAT_CNT_ECSL、IP_WDR_CSL_PAT_CNT_ECSL_EFF、
--           IP_WDR_CSL_PAT_CNT_GEN24H、IP_WDR_CSL_PAT_CNT_GEN、IP_WDR_CSL_PAT_CNT_GEN_EFF
-- 业务源表: ods_win60.inpatient_consult_apply、ods_win60.inpatient_consult_reply、
--           ods_win60.inp_cli_order、ods_win60.inpatient_encounter
-- 时间口径: 请求时间取 apply_consult_at；到位时间取最早 consult_replay_at；
--           签章与完成时间取 consult_completed_at；
--           急会诊医嘱窗口为最早答复后 40 分钟内，普通会诊医嘱窗口为会诊完成后 24 小时内，均按 ODS_SQL 第 22、28 行。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_main;
CREATE TABLE tmp.tmp_inp_qctag_consult_main
(
CONSULT_ID VARCHAR(64),
SOURCE_INP_CONSULT_APPLY_ID NUMERIC,
HOSPITAL_SOID VARCHAR(64),
HOSPITAL_SOID_SRC NUMERIC,
HOSP_SCOPE_SOID VARCHAR(64),
SYS_SOID VARCHAR(64)
);
INSERT INTO tmp.tmp_inp_qctag_consult_main
(
CONSULT_ID,
SOURCE_INP_CONSULT_APPLY_ID,
HOSPITAL_SOID,
HOSPITAL_SOID_SRC,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
ca.inp_consult_apply_id AS SOURCE_INP_CONSULT_APPLY_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_consult_apply ca
ON ie.encounter_id = ca.encounter_id
AND ie.hospital_soid = ca.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ca.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
ca.inp_consult_apply_id AS SOURCE_INP_CONSULT_APPLY_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_consult_apply ca
ON ie.encounter_id = ca.encounter_id
AND ie.hospital_soid = ca.hospital_soid
INNER JOIN ods_win60.inpatient_consult_reply cr
ON ca.inp_consult_apply_id = cr.inp_consult_apply_id
AND ca.hospital_soid = cr.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ca.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR cr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
ca.inp_consult_apply_id AS SOURCE_INP_CONSULT_APPLY_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_consult_apply ca
ON ie.encounter_id = ca.encounter_id
AND ie.hospital_soid = ca.hospital_soid
INNER JOIN ods_win60.inp_cli_order o
ON ca.encounter_id = o.encounter_id
AND ca.hospital_soid = o.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ca.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
ca.inp_consult_apply_id AS SOURCE_INP_CONSULT_APPLY_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_consult_apply ca
ON ie.encounter_id = ca.encounter_id
AND ie.hospital_soid = ca.hospital_soid
INNER JOIN ods_win60.organization dept_org
ON ca.dept_id = dept_org.org_id
AND ca.hospital_soid = dept_org.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ca.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR dept_org.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
UNION
SELECT DISTINCT
CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
ca.inp_consult_apply_id AS SOURCE_INP_CONSULT_APPLY_ID,
CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
ie.hospital_soid AS HOSPITAL_SOID_SRC,
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_consult_apply ca
ON ie.encounter_id = ca.encounter_id
AND ie.hospital_soid = ca.hospital_soid
INNER JOIN ods_win60.inpatient_consult_reply cr
ON ca.inp_consult_apply_id = cr.inp_consult_apply_id
AND ca.hospital_soid = cr.hospital_soid
INNER JOIN ods_win60.employee_info super_emp
ON cr.created_by = super_emp.employee_id
AND ca.hospital_soid = super_emp.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
(
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ca.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR cr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR super_emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
)
;
CREATE INDEX idx_tmp_inp_qctag_consult_main_key
ON tmp.tmp_inp_qctag_consult_main
(
CONSULT_ID,
HOSP_SCOPE_SOID
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_01_apply;
CREATE TABLE tmp.tmp_inp_qctag_consult_01_apply
(
CONSULT_ID VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
INP_CONSULT_APPLY_ID NUMERIC,
ENCOUNTER_ID_SRC NUMERIC,
REQUEST_AT TIMESTAMP,
COMPLETED_AT TIMESTAMP,
CONSULT_TYPE_CODE VARCHAR(64),
CONSULT_TYPE_NO VARCHAR(64),
CONSULT_TYPE_NAME VARCHAR(128),
CONSULT_LEVEL_CODE NUMERIC,
CONSULT_LEVEL_NO VARCHAR(64),
CONSULT_LEVEL_NAME VARCHAR(128),
DEPT_ID_SRC NUMERIC,
APPLY_CONSULT_EMPLOYEE_ID VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_NO VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_NAME VARCHAR(128),
CONFIRM_DOCTOR_ID VARCHAR(64),
CONFIRM_DOCTOR_NO VARCHAR(64),
CONFIRM_DOCTOR_NAME VARCHAR(128),
CURRENT_STATUS VARCHAR(64),
APPLY_CREATED_AT TIMESTAMP,
APPLY_MODIFIED_AT TIMESTAMP,
APPLY_LAKE_MODIFIED_AT TIMESTAMP
);
INSERT INTO tmp.tmp_inp_qctag_consult_01_apply
(
CONSULT_ID,
HOSP_SCOPE_SOID,
INP_CONSULT_APPLY_ID,
ENCOUNTER_ID_SRC,
REQUEST_AT,
COMPLETED_AT,
CONSULT_TYPE_CODE,
CONSULT_TYPE_NO,
CONSULT_TYPE_NAME,
CONSULT_LEVEL_CODE,
CONSULT_LEVEL_NO,
CONSULT_LEVEL_NAME,
DEPT_ID_SRC,
APPLY_CONSULT_EMPLOYEE_ID,
APPLY_CONSULT_EMPLOYEE_NO,
APPLY_CONSULT_EMPLOYEE_NAME,
CONFIRM_DOCTOR_ID,
CONFIRM_DOCTOR_NO,
CONFIRM_DOCTOR_NAME,
CURRENT_STATUS,
APPLY_CREATED_AT,
APPLY_MODIFIED_AT,
APPLY_LAKE_MODIFIED_AT
)
SELECT
m.CONSULT_ID AS CONSULT_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
ca.inp_consult_apply_id AS INP_CONSULT_APPLY_ID,
ca.encounter_id AS ENCOUNTER_ID_SRC,
ca.apply_consult_at AS REQUEST_AT,
ca.consult_completed_at AS COMPLETED_AT,
CAST(ca.consult_type_code AS VARCHAR) AS CONSULT_TYPE_CODE,
SUBSTRING(ctype_vs.value_no,
     1,
     64) AS CONSULT_TYPE_NO,
SUBSTRING(ctype_vs.value_desc,
     1,
     128) AS CONSULT_TYPE_NAME,
ca.consult_level_code AS CONSULT_LEVEL_CODE,
SUBSTRING(clevel_vs.value_no,
     1,
     64) AS CONSULT_LEVEL_NO,
SUBSTRING(clevel_vs.value_desc,
     1,
     128) AS CONSULT_LEVEL_NAME,
ca.dept_id AS DEPT_ID_SRC,
CAST(ca.apply_consult_employee_id AS VARCHAR) AS APPLY_CONSULT_EMPLOYEE_ID,
SUBSTRING(ca.apply_consult_employee_no,
     1,
     64) AS APPLY_CONSULT_EMPLOYEE_NO,
SUBSTRING(ca.apply_consult_employee_name,
     1,
     128) AS APPLY_CONSULT_EMPLOYEE_NAME,
CAST(ca.confirm_doctor_id AS VARCHAR) AS CONFIRM_DOCTOR_ID,
SUBSTRING(ca.confirm_doctor_no,
     1,
     64) AS CONFIRM_DOCTOR_NO,
SUBSTRING(ca.confirm_doctor_name,
     1,
     128) AS CONFIRM_DOCTOR_NAME,
SUBSTRING(cstatus_vs.value_no,
     1,
     64) AS CURRENT_STATUS,
ca.created_at AS APPLY_CREATED_AT,
ca.modified_at AS APPLY_MODIFIED_AT,
ca.lake_modified_at AS APPLY_LAKE_MODIFIED_AT
FROM tmp.tmp_inp_qctag_consult_main m
INNER JOIN ods_win60.inpatient_consult_apply ca
ON m.SOURCE_INP_CONSULT_APPLY_ID = ca.inp_consult_apply_id
LEFT JOIN public.value_set ctype_vs
ON CAST(ca.consult_type_code AS VARCHAR) = ctype_vs.value_id
LEFT JOIN public.value_set clevel_vs
ON CAST(ca.consult_level_code AS VARCHAR) = clevel_vs.value_id
LEFT JOIN public.value_set cstatus_vs
ON CAST(ca.consult_status_code AS VARCHAR) = cstatus_vs.value_id
WHERE
ca.lake_del_flag = 0
AND ca.is_del = 0
AND ca.apply_consult_at IS NOT NULL
AND ca.consult_cancel_at IS NULL
AND COALESCE(ca.consult_cancel_flag,
     0) in (0,
    98176)
AND ca.foreign_org_code IS NULL
AND ca.foreign_employee_name IS NULL
AND (
cstatus_vs.value_desc IS NULL
OR (
cstatus_vs.value_desc NOT LIKE '%取消%'
AND cstatus_vs.value_desc NOT LIKE '%作废%'
AND cstatus_vs.value_desc NOT LIKE '%撤销%'
AND cstatus_vs.value_desc NOT LIKE '%退回%'
)
)
;
CREATE INDEX idx_tmp_inp_qctag_consult_01_key
ON tmp.tmp_inp_qctag_consult_01_apply
(
CONSULT_ID,
HOSP_SCOPE_SOID
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_02_reply;
CREATE TABLE tmp.tmp_inp_qctag_consult_02_reply
(
CONSULT_ID VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
CONSULT_REPLAY_AT TIMESTAMP,
REPLY_CREATED_BY NUMERIC,
REPLY_RN INTEGER
);
INSERT INTO tmp.tmp_inp_qctag_consult_02_reply
(
CONSULT_ID,
HOSP_SCOPE_SOID,
CONSULT_REPLAY_AT,
REPLY_CREATED_BY,
REPLY_RN
)
SELECT
m.CONSULT_ID AS CONSULT_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
cr.consult_replay_at AS CONSULT_REPLAY_AT,
cr.created_by AS REPLY_CREATED_BY,
ROW_NUMBER() OVER (PARTITION BY m.CONSULT_ID,
     m.HOSP_SCOPE_SOID 
ORDER BY cr.consult_replay_at ASC,
     cr.inpatient_consult_reply_id ASC) AS REPLY_RN
FROM tmp.tmp_inp_qctag_consult_main m
INNER JOIN ods_win60.inpatient_consult_apply ca
ON m.SOURCE_INP_CONSULT_APPLY_ID = ca.inp_consult_apply_id
INNER JOIN ods_win60.inpatient_consult_reply cr
ON ca.inp_consult_apply_id = cr.inp_consult_apply_id
AND ca.hospital_soid = cr.hospital_soid
WHERE
cr.lake_del_flag = 0
AND cr.is_del = 0
;
CREATE INDEX idx_tmp_inp_qctag_consult_02_key
ON tmp.tmp_inp_qctag_consult_02_reply
(
CONSULT_ID,
HOSP_SCOPE_SOID,
REPLY_RN
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_03_order;
CREATE TABLE tmp.tmp_inp_qctag_consult_03_order
(
CONSULT_ID VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
URG_ORDER_AT TIMESTAMP,
NOR_ORDER_AT TIMESTAMP
);
INSERT INTO tmp.tmp_inp_qctag_consult_03_order
(
CONSULT_ID,
HOSP_SCOPE_SOID,
URG_ORDER_AT,
NOR_ORDER_AT
)
SELECT
m.CONSULT_ID AS CONSULT_ID,
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
MIN(
CASE
WHEN r.CONSULT_REPLAY_AT IS NOT NULL
AND o.prescribed_at > r.CONSULT_REPLAY_AT
AND o.prescribed_at <= r.CONSULT_REPLAY_AT + INTERVAL '40 minutes'
THEN o.prescribed_at
END
) AS URG_ORDER_AT,
MIN(
CASE
WHEN a.COMPLETED_AT IS NOT NULL
AND o.prescribed_at > a.COMPLETED_AT
AND o.prescribed_at <= a.COMPLETED_AT + INTERVAL '24 hours'
THEN o.prescribed_at
END
) AS NOR_ORDER_AT
FROM tmp.tmp_inp_qctag_consult_main m
INNER JOIN tmp.tmp_inp_qctag_consult_01_apply a
ON m.CONSULT_ID = a.CONSULT_ID
AND m.HOSP_SCOPE_SOID = a.HOSP_SCOPE_SOID
INNER JOIN tmp.tmp_inp_qctag_consult_02_reply r
ON m.CONSULT_ID = r.CONSULT_ID
AND m.HOSP_SCOPE_SOID = r.HOSP_SCOPE_SOID
INNER JOIN ods_win60.inpatient_consult_apply ca
ON a.INP_CONSULT_APPLY_ID = ca.inp_consult_apply_id
INNER JOIN ods_win60.inp_cli_order o
ON ca.encounter_id = o.encounter_id
AND ca.hospital_soid = o.hospital_soid
WHERE
r.REPLY_RN = 1
AND o.lake_del_flag = 0
AND o.is_del = 0
AND (
ca.consult_order_id IS NULL
OR o.cli_order_id <> ca.consult_order_id
)
GROUP BY
m.CONSULT_ID,
m.HOSP_SCOPE_SOID
;
CREATE INDEX idx_tmp_inp_qctag_consult_03_key
ON tmp.tmp_inp_qctag_consult_03_order
(
CONSULT_ID,
HOSP_SCOPE_SOID
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_04_base;
CREATE TABLE tmp.tmp_inp_qctag_consult_04_base
(
CONSULT_ID VARCHAR(64),
REQUEST_AT TIMESTAMP,
ENCOUNTER_ID VARCHAR(64),
ENCOUNTER_TYPE_CODE VARCHAR(64),
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
PERSON_ID VARCHAR(64),
FULL_NAME VARCHAR(128),
ARRIVAL_AT TIMESTAMP,
SIGN_AT TIMESTAMP,
COMPLETED_AT TIMESTAMP,
CONSULT_TYPE_CODE VARCHAR(64),
CONSULT_TYPE_NO VARCHAR(64),
CONSULT_TYPE_NAME VARCHAR(128),
CONSULT_LEVEL_CODE VARCHAR(64),
CONSULT_LEVEL_NO VARCHAR(64),
CONSULT_LEVEL_NAME VARCHAR(128),
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_ID VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_NO VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_NAME VARCHAR(128),
CONFIRM_DOCTOR_ID VARCHAR(64),
CONFIRM_DOCTOR_NO VARCHAR(64),
CONFIRM_DOCTOR_NAME VARCHAR(128),
SUPER_DOCTOR_ID VARCHAR(64),
SUPER_DOCTOR_NO VARCHAR(64),
SUPER_DOCTOR_NAME VARCHAR(128),
URG_CONS_FLAG VARCHAR(8),
CONS_10M_ARR_FLAG VARCHAR(8),
URG_CONS_ORD_FLAG VARCHAR(8),
NOR_CONS_FLAG VARCHAR(8),
CONS_24H_FIN_FLAG VARCHAR(8),
NOR_CONS_ORD_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64),
APPLY_CREATED_AT TIMESTAMP,
APPLY_MODIFIED_AT TIMESTAMP,
APPLY_LAKE_MODIFIED_AT TIMESTAMP
);
INSERT INTO tmp.tmp_inp_qctag_consult_04_base
(
CONSULT_ID,
REQUEST_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ARRIVAL_AT,
SIGN_AT,
COMPLETED_AT,
CONSULT_TYPE_CODE,
CONSULT_TYPE_NO,
CONSULT_TYPE_NAME,
CONSULT_LEVEL_CODE,
CONSULT_LEVEL_NO,
CONSULT_LEVEL_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
APPLY_CONSULT_EMPLOYEE_ID,
APPLY_CONSULT_EMPLOYEE_NO,
APPLY_CONSULT_EMPLOYEE_NAME,
CONFIRM_DOCTOR_ID,
CONFIRM_DOCTOR_NO,
CONFIRM_DOCTOR_NAME,
SUPER_DOCTOR_ID,
SUPER_DOCTOR_NO,
SUPER_DOCTOR_NAME,
URG_CONS_FLAG,
CONS_10M_ARR_FLAG,
URG_CONS_ORD_FLAG,
NOR_CONS_FLAG,
CONS_24H_FIN_FLAG,
NOR_CONS_ORD_FLAG,
CURRENT_STATUS,
HOSPITAL_AREA_ID,
HOSPITAL_AREA_NO,
HOSP_SCOPE_SOID,
HOSPITAL_SOID,
SYS_SOID,
APPLY_CREATED_AT,
APPLY_MODIFIED_AT,
APPLY_LAKE_MODIFIED_AT
)
SELECT
m.CONSULT_ID AS CONSULT_ID,
a.REQUEST_AT AS REQUEST_AT,
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
SUBSTRING(enc_type_vs.value_no,
     1,
     64) AS ENCOUNTER_TYPE_NO,
SUBSTRING(enc_type_vs.value_desc,
     1,
     128) AS ENCOUNTER_TYPE_NAME,
CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
SUBSTRING(ie.full_name,
     1,
     128) AS FULL_NAME,
r.CONSULT_REPLAY_AT AS ARRIVAL_AT,
a.COMPLETED_AT AS SIGN_AT,
a.COMPLETED_AT AS COMPLETED_AT,
a.CONSULT_TYPE_CODE AS CONSULT_TYPE_CODE,
a.CONSULT_TYPE_NO AS CONSULT_TYPE_NO,
a.CONSULT_TYPE_NAME AS CONSULT_TYPE_NAME,
CAST(a.CONSULT_LEVEL_CODE AS VARCHAR) AS CONSULT_LEVEL_CODE,
a.CONSULT_LEVEL_NO AS CONSULT_LEVEL_NO,
a.CONSULT_LEVEL_NAME AS CONSULT_LEVEL_NAME,
CAST(a.DEPT_ID_SRC AS VARCHAR) AS DEPT_ID,
SUBSTRING(dept_org.org_no,
     1,
     32) AS DEPT_NO,
SUBSTRING(dept_org.org_name,
     1,
     64) AS DEPT_NAME,
a.APPLY_CONSULT_EMPLOYEE_ID AS APPLY_CONSULT_EMPLOYEE_ID,
a.APPLY_CONSULT_EMPLOYEE_NO AS APPLY_CONSULT_EMPLOYEE_NO,
a.APPLY_CONSULT_EMPLOYEE_NAME AS APPLY_CONSULT_EMPLOYEE_NAME,
a.CONFIRM_DOCTOR_ID AS CONFIRM_DOCTOR_ID,
a.CONFIRM_DOCTOR_NO AS CONFIRM_DOCTOR_NO,
a.CONFIRM_DOCTOR_NAME AS CONFIRM_DOCTOR_NAME,
CAST(r.REPLY_CREATED_BY AS VARCHAR) AS SUPER_DOCTOR_ID,
SUBSTRING(super_emp.employee_no,
     1,
     64) AS SUPER_DOCTOR_NO,
SUBSTRING(super_emp.employee_name,
     1,
     128) AS SUPER_DOCTOR_NAME,
CASE
WHEN a.CONSULT_LEVEL_CODE =977578
OR COALESCE(a.CONSULT_TYPE_NAME,
     '') LIKE '%急%'
OR COALESCE(a.CONSULT_LEVEL_NAME,
     '') LIKE '%急%'
THEN '98175'
ELSE '98176'
END AS URG_CONS_FLAG,
CASE
WHEN (
a.CONSULT_LEVEL_CODE =977578
OR COALESCE(a.CONSULT_TYPE_NAME,
     '') LIKE '%急%'
OR COALESCE(a.CONSULT_LEVEL_NAME,
     '') LIKE '%急%'
)
AND r.CONSULT_REPLAY_AT IS NOT NULL
AND r.CONSULT_REPLAY_AT >= a.REQUEST_AT
AND r.CONSULT_REPLAY_AT <= a.REQUEST_AT + INTERVAL '10 minutes'
THEN '98175'
ELSE '98176'
END AS CONS_10M_ARR_FLAG,
CASE
WHEN (
a.CONSULT_LEVEL_CODE =977578
OR COALESCE(a.CONSULT_TYPE_NAME,
     '') LIKE '%急%'
OR COALESCE(a.CONSULT_LEVEL_NAME,
     '') LIKE '%急%'
)
AND oor.URG_ORDER_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS URG_CONS_ORD_FLAG,
CASE
WHEN a.CONSULT_LEVEL_CODE =977577
OR (
COALESCE(a.CONSULT_LEVEL_CODE,
     0) <> 977578
AND COALESCE(a.CONSULT_TYPE_NAME,
     '') NOT LIKE '%急%'
AND COALESCE(a.CONSULT_LEVEL_NAME,
     '') NOT LIKE '%急%'
)
THEN '98175'
ELSE '98176'
END AS NOR_CONS_FLAG,
CASE
WHEN (
a.CONSULT_LEVEL_CODE =977577
OR (
COALESCE(a.CONSULT_LEVEL_CODE,
     0) <> 977578
AND COALESCE(a.CONSULT_TYPE_NAME,
     '') NOT LIKE '%急%'
AND COALESCE(a.CONSULT_LEVEL_NAME,
     '') NOT LIKE '%急%'
)
)
AND a.COMPLETED_AT IS NOT NULL
AND a.COMPLETED_AT >= a.REQUEST_AT
AND a.COMPLETED_AT <= a.REQUEST_AT + INTERVAL '24 hours'
THEN '98175'
ELSE '98176'
END AS CONS_24H_FIN_FLAG,
CASE
WHEN (
a.CONSULT_LEVEL_CODE =977577
OR (
COALESCE(a.CONSULT_LEVEL_CODE,
     0) <> 977578
AND COALESCE(a.CONSULT_TYPE_NAME,
     '') NOT LIKE '%急%'
AND COALESCE(a.CONSULT_LEVEL_NAME,
     '') NOT LIKE '%急%'
)
)
AND oor.NOR_ORDER_AT IS NOT NULL
THEN '98175'
ELSE '98176'
END AS NOR_CONS_ORD_FLAG,
a.CURRENT_STATUS AS CURRENT_STATUS,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
SUBSTRING(m.HOSP_SCOPE_SOID,
     1,
     64) AS HOSP_SCOPE_SOID,
SUBSTRING(m.HOSPITAL_SOID,
     1,
     64) AS HOSPITAL_SOID,
m.SYS_SOID AS SYS_SOID,
a.APPLY_CREATED_AT AS APPLY_CREATED_AT,
a.APPLY_MODIFIED_AT AS APPLY_MODIFIED_AT,
a.APPLY_LAKE_MODIFIED_AT AS APPLY_LAKE_MODIFIED_AT
FROM tmp.tmp_inp_qctag_consult_main m
INNER JOIN tmp.tmp_inp_qctag_consult_01_apply a
ON m.CONSULT_ID = a.CONSULT_ID
AND m.HOSP_SCOPE_SOID = a.HOSP_SCOPE_SOID
INNER JOIN ods_win60.inpatient_encounter ie
ON a.ENCOUNTER_ID_SRC = ie.encounter_id
AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
LEFT JOIN tmp.tmp_inp_qctag_consult_02_reply r
ON m.CONSULT_ID = r.CONSULT_ID
AND m.HOSP_SCOPE_SOID = r.HOSP_SCOPE_SOID
AND r.REPLY_RN = 1
LEFT JOIN tmp.tmp_inp_qctag_consult_03_order oor
ON m.CONSULT_ID = oor.CONSULT_ID
AND m.HOSP_SCOPE_SOID = oor.HOSP_SCOPE_SOID
LEFT JOIN ods_win60.organization dept_org
ON a.DEPT_ID_SRC = dept_org.org_id
AND m.HOSPITAL_SOID_SRC = dept_org.hospital_soid
LEFT JOIN ods_win60.employee_info super_emp
ON r.REPLY_CREATED_BY = super_emp.employee_id
AND m.HOSPITAL_SOID_SRC = super_emp.hospital_soid
LEFT JOIN public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
COALESCE(ie.lake_del_flag,
     0) = 0
AND (
dept_org.org_id IS NULL
OR COALESCE(dept_org.lake_del_flag,
     dept_org.is_del,
     0) = 0
)
AND (
super_emp.employee_id IS NULL
OR COALESCE(super_emp.lake_del_flag,
     super_emp.is_del,
     0) = 0
)
;
CREATE INDEX idx_tmp_inp_qctag_consult_04_key
ON tmp.tmp_inp_qctag_consult_04_base
(
CONSULT_ID,
HOSP_SCOPE_SOID
);
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_99_final;
CREATE TABLE tmp.tmp_inp_qctag_consult_99_final
(
CONSULT_ID VARCHAR(64),
REQUEST_AT TIMESTAMP,
ENCOUNTER_ID VARCHAR(64),
ENCOUNTER_TYPE_CODE VARCHAR(64),
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
PERSON_ID VARCHAR(64),
FULL_NAME VARCHAR(128),
ARRIVAL_AT TIMESTAMP,
SIGN_AT TIMESTAMP,
COMPLETED_AT TIMESTAMP,
CONSULT_TYPE_CODE VARCHAR(64),
CONSULT_TYPE_NO VARCHAR(64),
CONSULT_TYPE_NAME VARCHAR(128),
CONSULT_LEVEL_CODE VARCHAR(64),
CONSULT_LEVEL_NO VARCHAR(64),
CONSULT_LEVEL_NAME VARCHAR(128),
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_ID VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_NO VARCHAR(64),
APPLY_CONSULT_EMPLOYEE_NAME VARCHAR(128),
CONFIRM_DOCTOR_ID VARCHAR(64),
CONFIRM_DOCTOR_NO VARCHAR(64),
CONFIRM_DOCTOR_NAME VARCHAR(128),
SUPER_DOCTOR_ID VARCHAR(64),
SUPER_DOCTOR_NO VARCHAR(64),
SUPER_DOCTOR_NAME VARCHAR(128),
URG_CONS_FLAG VARCHAR(8),
CONS_10M_ARR_FLAG VARCHAR(8),
URG_CONS_ORD_FLAG VARCHAR(8),
NOR_CONS_FLAG VARCHAR(8),
CONS_24H_FIN_FLAG VARCHAR(8),
NOR_CONS_ORD_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64),
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64)
);
INSERT INTO tmp.tmp_inp_qctag_consult_99_final
(
CONSULT_ID,
REQUEST_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ARRIVAL_AT,
SIGN_AT,
COMPLETED_AT,
CONSULT_TYPE_CODE,
CONSULT_TYPE_NO,
CONSULT_TYPE_NAME,
CONSULT_LEVEL_CODE,
CONSULT_LEVEL_NO,
CONSULT_LEVEL_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
APPLY_CONSULT_EMPLOYEE_ID,
APPLY_CONSULT_EMPLOYEE_NO,
APPLY_CONSULT_EMPLOYEE_NAME,
CONFIRM_DOCTOR_ID,
CONFIRM_DOCTOR_NO,
CONFIRM_DOCTOR_NAME,
SUPER_DOCTOR_ID,
SUPER_DOCTOR_NO,
SUPER_DOCTOR_NAME,
URG_CONS_FLAG,
CONS_10M_ARR_FLAG,
URG_CONS_ORD_FLAG,
NOR_CONS_FLAG,
CONS_24H_FIN_FLAG,
NOR_CONS_ORD_FLAG,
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
b.CONSULT_ID AS CONSULT_ID,
     -- 会诊ID
b.REQUEST_AT AS REQUEST_AT,
     -- 会诊申请时间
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
b.FULL_NAME AS FULL_NAME,
     -- 患者姓名
b.ARRIVAL_AT AS ARRIVAL_AT,
     -- 会诊到达时间
b.SIGN_AT AS SIGN_AT,
     -- 会诊签章时间
b.COMPLETED_AT AS COMPLETED_AT,
     -- 会诊完成时间
b.CONSULT_TYPE_CODE AS CONSULT_TYPE_CODE,
     -- 会诊类型代码
b.CONSULT_TYPE_NO AS CONSULT_TYPE_NO,
     -- 会诊类型编号
b.CONSULT_TYPE_NAME AS CONSULT_TYPE_NAME,
     -- 会诊类型名称
b.CONSULT_LEVEL_CODE AS CONSULT_LEVEL_CODE,
     -- 会诊级别代码
b.CONSULT_LEVEL_NO AS CONSULT_LEVEL_NO,
     -- 会诊级别编号
b.CONSULT_LEVEL_NAME AS CONSULT_LEVEL_NAME,
     -- 会诊级别名称
b.DEPT_ID AS DEPT_ID,
     -- 科室ID
b.DEPT_NO AS DEPT_NO,
     -- 科室编号
b.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
b.APPLY_CONSULT_EMPLOYEE_ID AS APPLY_CONSULT_EMPLOYEE_ID,
     -- 申请会诊医生ID
b.APPLY_CONSULT_EMPLOYEE_NO AS APPLY_CONSULT_EMPLOYEE_NO,
     -- 申请会诊医生编号
b.APPLY_CONSULT_EMPLOYEE_NAME AS APPLY_CONSULT_EMPLOYEE_NAME,
     -- 申请会诊医生姓名
b.CONFIRM_DOCTOR_ID AS CONFIRM_DOCTOR_ID,
     -- 确认医生ID
b.CONFIRM_DOCTOR_NO AS CONFIRM_DOCTOR_NO,
     -- 确认医生编号
b.CONFIRM_DOCTOR_NAME AS CONFIRM_DOCTOR_NAME,
     -- 确认医生姓名
b.SUPER_DOCTOR_ID AS SUPER_DOCTOR_ID,
     -- 上级医生ID
b.SUPER_DOCTOR_NO AS SUPER_DOCTOR_NO,
     -- 上级医生编号
b.SUPER_DOCTOR_NAME AS SUPER_DOCTOR_NAME,
     -- 上级医生姓名
b.URG_CONS_FLAG AS URG_CONS_FLAG,
     -- 急会诊标志
b.CONS_10M_ARR_FLAG AS CONS_10M_ARR_FLAG,
     -- 10分钟内到位标志
b.URG_CONS_ORD_FLAG AS URG_CONS_ORD_FLAG,
     -- 急会诊后40分钟内开具医嘱标志
b.NOR_CONS_FLAG AS NOR_CONS_FLAG,
     -- 普通会诊标志
b.CONS_24H_FIN_FLAG AS CONS_24H_FIN_FLAG,
     -- 普通会诊24小时内完成标志
b.NOR_CONS_ORD_FLAG AS NOR_CONS_ORD_FLAG,
     -- 普通会诊后24小时内开具医嘱标志
b.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区ID
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
b.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
b.SYS_SOID AS SYS_SOID,
     -- 系统SOID
CAST(0 AS SMALLINT) AS IS_DEL,
     -- 删除标志
COALESCE(b.APPLY_CREATED_AT,
     b.APPLY_LAKE_MODIFIED_AT) AS CREATED_AT,
     -- 创建时间
COALESCE(b.APPLY_MODIFIED_AT,
     b.APPLY_LAKE_MODIFIED_AT) AS MODIFIED_AT,
     -- 修改时间
'WIN60' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
clock_timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
clock_timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(b.APPLY_LAKE_MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
     -- 源表创建时间
CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_consult_04_base b
;
DELETE 
FROM public.INP_QCTAG_CONSULT t
USING tmp.tmp_inp_qctag_consult_main m
WHERE
t.CONSULT_ID = m.CONSULT_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;
INSERT INTO public.INP_QCTAG_CONSULT
(
CONSULT_ID,
REQUEST_AT,
ENCOUNTER_ID,
ENCOUNTER_TYPE_CODE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
PERSON_ID,
FULL_NAME,
ARRIVAL_AT,
SIGN_AT,
COMPLETED_AT,
CONSULT_TYPE_CODE,
CONSULT_TYPE_NO,
CONSULT_TYPE_NAME,
CONSULT_LEVEL_CODE,
CONSULT_LEVEL_NO,
CONSULT_LEVEL_NAME,
DEPT_ID,
DEPT_NO,
DEPT_NAME,
APPLY_CONSULT_EMPLOYEE_ID,
APPLY_CONSULT_EMPLOYEE_NO,
APPLY_CONSULT_EMPLOYEE_NAME,
CONFIRM_DOCTOR_ID,
CONFIRM_DOCTOR_NO,
CONFIRM_DOCTOR_NAME,
SUPER_DOCTOR_ID,
SUPER_DOCTOR_NO,
SUPER_DOCTOR_NAME,
URG_CONS_FLAG,
CONS_10M_ARR_FLAG,
URG_CONS_ORD_FLAG,
NOR_CONS_FLAG,
CONS_24H_FIN_FLAG,
NOR_CONS_ORD_FLAG,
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
f.CONSULT_ID AS CONSULT_ID,
     -- 会诊ID
f.REQUEST_AT AS REQUEST_AT,
     -- 会诊申请时间
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.ARRIVAL_AT AS ARRIVAL_AT,
     -- 会诊到达时间
f.SIGN_AT AS SIGN_AT,
     -- 会诊签章时间
f.COMPLETED_AT AS COMPLETED_AT,
     -- 会诊完成时间
f.CONSULT_TYPE_CODE AS CONSULT_TYPE_CODE,
     -- 会诊类型代码
f.CONSULT_TYPE_NO AS CONSULT_TYPE_NO,
     -- 会诊类型编号
f.CONSULT_TYPE_NAME AS CONSULT_TYPE_NAME,
     -- 会诊类型名称
f.CONSULT_LEVEL_CODE AS CONSULT_LEVEL_CODE,
     -- 会诊级别代码
f.CONSULT_LEVEL_NO AS CONSULT_LEVEL_NO,
     -- 会诊级别编号
f.CONSULT_LEVEL_NAME AS CONSULT_LEVEL_NAME,
     -- 会诊级别名称
f.DEPT_ID AS DEPT_ID,
     -- 科室ID
f.DEPT_NO AS DEPT_NO,
     -- 科室编号
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.APPLY_CONSULT_EMPLOYEE_ID AS APPLY_CONSULT_EMPLOYEE_ID,
     -- 申请会诊医生ID
f.APPLY_CONSULT_EMPLOYEE_NO AS APPLY_CONSULT_EMPLOYEE_NO,
     -- 申请会诊医生编号
f.APPLY_CONSULT_EMPLOYEE_NAME AS APPLY_CONSULT_EMPLOYEE_NAME,
     -- 申请会诊医生姓名
f.CONFIRM_DOCTOR_ID AS CONFIRM_DOCTOR_ID,
     -- 确认医生ID
f.CONFIRM_DOCTOR_NO AS CONFIRM_DOCTOR_NO,
     -- 确认医生编号
f.CONFIRM_DOCTOR_NAME AS CONFIRM_DOCTOR_NAME,
     -- 确认医生姓名
f.SUPER_DOCTOR_ID AS SUPER_DOCTOR_ID,
     -- 上级医生ID
f.SUPER_DOCTOR_NO AS SUPER_DOCTOR_NO,
     -- 上级医生编号
f.SUPER_DOCTOR_NAME AS SUPER_DOCTOR_NAME,
     -- 上级医生姓名
f.URG_CONS_FLAG AS URG_CONS_FLAG,
     -- 急会诊标志
f.CONS_10M_ARR_FLAG AS CONS_10M_ARR_FLAG,
     -- 10分钟内到位标志
f.URG_CONS_ORD_FLAG AS URG_CONS_ORD_FLAG,
     -- 急会诊后40分钟内开具医嘱标志
f.NOR_CONS_FLAG AS NOR_CONS_FLAG,
     -- 普通会诊标志
f.CONS_24H_FIN_FLAG AS CONS_24H_FIN_FLAG,
     -- 普通会诊24小时内完成标志
f.NOR_CONS_ORD_FLAG AS NOR_CONS_ORD_FLAG,
     -- 普通会诊后24小时内开具医嘱标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医院范围SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_consult_99_final f
;
```

## 子作业 4 (job503468047248910345 - INP_QCTAG_ENCOUNTER_60)

目标表：PUBLIC.INP_QCTAG_ENCOUNTER


```sql
-- ============================================================
-- INP_QCTAG_ENCOUNTER 医疗质量安全核心制度 HDW 抽取脚本
-- 目标表: public.INP_QCTAG_ENCOUNTER
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 口径: 标签逻辑逐条对应《01 质量指标核查协作_医疗质量安全核心制度ODS_SQL补全.xlsx》[医疗质量安全核心制度]![ODS_SQL]。
-- 指标口径: IP_WDT_TNO_PAT_CNT_48H、IP_WDT_ORD_PAT_CNT_8H、IP_WDR_VST_PAT_CNT_NORM、SUR_IOP_OPR_PAT_CNT_UNPLAN、
--           IP_WDO_DIS_PAT_CNT_SUR_NL1、IP_WDO_DIS_PAT_CNT_REPLAN、QC_NQI_MON_PAT_CNT_REPLAN_DIFF、QC_NQI_MON_PAT_CNT_REPLAN_DIFFREC、
--           QC_NQI_MON_PAT_CNT_HICOST_DIFF、IP_WDO_DIS_PAT_CNT_HICOST、QC_NQI_MON_PAT_CNT_DTH5D、IP_WDO_DTH_PAT_CNT、
--           QC_NQI_MON_PAT_CNT_DTH_ADMIN、IP_WDO_DTH_PAT_CNT_DISP、QC_NQI_MON_PAT_CNT_DTH_CHIEF、MR_MRA_RPT_RPTD_CNT_DTH、
--           SUR_IOP_OPR_PAT_CNT_LV3_COMP、SUR_IOP_OPR_PAT_CNT_LV4_COMP、TRN_BTU_TRT_PAT_CNT_IOP、
--           EM_IHR_RSC_PAT_CNT、EM_IHR_RSC_PAT_CNT_SUCC。
-- 业务源表: ods_win60.inpatient_encounter、inpatient_record、inpat_admitted、inpat_transfer、inp_cli_order、inp_cli_order_item、
--           inpatient_bill、inp_emr_mahp、inp_emr_mahp_diag、inp_emr_mahp_surgery、inp_emr_ex_info、inp_emr_section_data_element、
--           mahp_dmts_main、mahp_dmts_clinical_operation、mahp_dmts_icd_diagnosis、maupld_result、inpatient_emr_set、
--           inpatient_emr_content、mras_business_diffi_emr、mras_business_death、inpat_encounter_newborn、organization。
-- 时间口径: 入院取 first_admitted_to_ward_at，出院取 discharged_from_hospital_at；抵达病区取 inpat_admitted 入区登记最早 operated_at；
--           转科取 inpat_transfer.inpat_transfer_at；医嘱时限取 prescribed_at；死亡取病案首页 death_at 回退 discharged_time、out_hosp_dtime。
-- 目标表契约: 以 HOSPITAL_HDW_GA2604.public.inp_qctag_enconter 实库 113 列为准，本脚本写入其中有口径证据的 94 列。
-- 未写入列（指标清单与 ODS_SQL 均无口径，实库现有数据亦全为空值）共 19 列，见同目录覆盖说明缺口章节：
--   oper_sched_flag、sur_d0_death_flag、post24h_death_flag、post48h_death_flag、low_risk_disease_flag、clinical_pathway_flag、
--   tcm_main_treat_flag、critical_care_flag、critically_ill_days、auto_disch_flag、cure_flag、improve_flag、
--   single_disease_flag、single_disease_no、single_disease_name、admitted_path_code、admitted_path_no、
--   admitted_path_name、iv_comply_flag。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_21_hqms;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_20_readmit;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_19_newborn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_18_mras;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_17_unplan_op;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_16_emr_txt;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_15_disc_wd;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_14_emr_sup;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13_mahp_ex;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_12_mahp;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_11_dx_compl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_10_surg_lvl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_09_surg;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_08_surg_seq;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_07_cost;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_06_nurse;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_05_nurse_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_04_order;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_03_transfer;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_02_arrive;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_main;
CREATE TABLE tmp.tmp_inp_qctag_encounter_main
(
ENCOUNTER_ID varchar(64),
ENCOUNTER_ID_NUM numeric,
SOURCE_HOSPITAL_SOID numeric,
HOSPITAL_SOID varchar(64),
HOSP_SCOPE_SOID varchar(64),
SYS_SOID varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_main
(
ENCOUNTER_ID,
ENCOUNTER_ID_NUM,
SOURCE_HOSPITAL_SOID,
HOSPITAL_SOID,
HOSP_SCOPE_SOID,
SYS_SOID
)
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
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
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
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
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_admitted ia
ON ie.encounter_id = ia.encounter_id
AND ie.hospital_soid = ia.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ia.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_transfer tr
ON ie.encounter_id = tr.encounter_id
AND ie.hospital_soid = tr.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
tr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
oc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR oci.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill ib
ON ie.encounter_id = ib.encounter_id
AND ie.hospital_soid = ib.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
ib.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
sur.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mdm
ON ie.encounter_id = mdm.encounter_id
AND ie.hospital_soid = mdm.hospital_soid
INNER JOIN ods_win60.mahp_dmts_clinical_operation mdco
ON mdm.mahp_dmts_id = mdco.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mdm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mdco.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mdm2
ON ie.encounter_id = mdm2.encounter_id
AND ie.hospital_soid = mdm2.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis mdic
ON mdm2.mahp_dmts_id = mdic.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mdm2.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mdic.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_emr_mahp mahp
ON ie.encounter_id = mahp.encounter_id
AND ie.hospital_soid = mahp.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_diag mahpdg
ON mahp.inp_emr_mahp_id = mahpdg.inp_emr_mahp_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mahp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mahpdg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_emr_ex_info exi
ON ie.encounter_id = exi.encounter_id
AND ie.hospital_soid = exi.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
exi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set es0
ON ie.encounter_id = es0.encounter_id
AND ie.hospital_soid = es0.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec0
ON es0.inp_emr_set_id = ec0.inp_emr_set_id
AND es0.hospital_soid = ec0.hospital_soid
INNER JOIN ods_win60.inp_emr_section_data_element de0
ON ie.encounter_id = de0.encounter_id
AND ie.hospital_soid = de0.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
es0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR ec0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR de0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mras_business_diffi_emr mde0
ON ie.encounter_id = mde0.encounter_id
AND ie.hospital_soid = mde0.hospital_soid
INNER JOIN ods_win60.mras_business_death mbd0
ON ie.encounter_id = mbd0.encounter_id
AND ie.hospital_soid = mbd0.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mde0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mbd0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_encounter_newborn nw0
ON ie.encounter_id = nw0.mother_encounter_id
AND ie.hospital_soid = nw0.hospital_soid
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
nw0.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
     -- 就诊ID
ie.encounter_id AS ENCOUNTER_ID_NUM,
     -- 就诊ID数值键
ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
     -- 源机构SOID数值键
hos.id AS HOSPITAL_SOID,
     -- 院区SOID取机构字典ID
CAST(COALESCE(org.id,
     '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
     -- 机构SOID取机构字典ID
'WIN60' AS SYS_SOID -- 系统SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.mahp_dmts_main mdm3
ON ie.encounter_id = mdm3.encounter_id
AND ie.hospital_soid = mdm3.hospital_soid
INNER JOIN ods_win60.maupld_result mur
ON mdm3.mahp_dmts_id = mur.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
ON CAST(ie.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE
mdm3.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
OR mur.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;
CREATE INDEX idx_tmp_inp_qctag_encounter_main_key
ON tmp.tmp_inp_qctag_encounter_main (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_01_base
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADM_DEPT_ID varchar(64),
ADM_DEPT_NO varchar(32),
ADM_DEPT_NAME varchar(64),
ADM_WARD_ID varchar(64),
ADM_WARD_NO varchar(32),
ADM_WARD_NAME varchar(64),
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
DISCH_WARD_ID varchar(64),
DISCH_WARD_NO varchar(32),
DISCH_WARD_NAME varchar(64),
EICU_DISCH_FLAG varchar(8),
PED_DEPT_FLAG varchar(8),
ADMIT_AT timestamp,
ORD_ADMIT_AT timestamp,
DISCHARGE_AT timestamp,
MAHP_UPLOAD_AT timestamp,
HQMS_FEED_AT timestamp,
CASE_NO varchar(32),
IRREV_DISCH_FLAG varchar(8),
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
INSERT INTO tmp.tmp_inp_qctag_encounter_01_base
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADM_DEPT_ID,
ADM_DEPT_NO,
ADM_DEPT_NAME,
ADM_WARD_ID,
ADM_WARD_NO,
ADM_WARD_NAME,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
DISCH_WARD_ID,
DISCH_WARD_NO,
DISCH_WARD_NAME,
EICU_DISCH_FLAG,
PED_DEPT_FLAG,
ADMIT_AT,
ORD_ADMIT_AT,
DISCHARGE_AT,
MAHP_UPLOAD_AT,
HQMS_FEED_AT,
CASE_NO,
IRREV_DISCH_FLAG,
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
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
CAST(COALESCE(ir.person_id,
     ie.person_id) AS VARCHAR) AS PERSON_ID,
     -- 患者ID
COALESCE(ir.full_name,
     ie.full_name) AS FULL_NAME,
     -- 患者姓名
CAST(COALESCE(ir.birth_date,
     ie.birth_date) AS DATE) AS BIRTH_DATE,
     -- 出生日期
CAST(COALESCE(ir.gender_code,
     ie.gender_code) AS VARCHAR) AS GENDER_CODE,
     -- 性别代码
gender_vs.value_no AS GENDER_NO,
     -- 性别编号
gender_vs.value_desc AS GENDER_NAME,
     -- 性别名称
CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
     -- 科室ID
ie.current_dept_no AS DEPT_NO,
     -- 科室编号
ie.current_dept_name AS DEPT_NAME,
     -- 科室名称
CAST(ie.adm_dept_id AS VARCHAR) AS ADM_DEPT_ID,
     -- 入院科室ID
adm_dept_org.org_no AS ADM_DEPT_NO,
     -- 入院科室编号
adm_dept_org.org_name AS ADM_DEPT_NAME,
     -- 入院科室名称
CAST(ie.adm_ward_id AS VARCHAR) AS ADM_WARD_ID,
     -- 入院病区ID
adm_ward_org.org_no AS ADM_WARD_NO,
     -- 入院病区编号
adm_ward_org.org_name AS ADM_WARD_NAME,
     -- 入院病区名称
CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
     -- 出院科室ID取离院时点科室
ie.current_dept_no AS DISCH_DEPT_NO,
     -- 出院科室编号
ie.current_dept_name AS DISCH_DEPT_NAME,
     -- 出院科室名称
CAST(ie.current_ward_id AS VARCHAR) AS DISCH_WARD_ID,
     -- 出院病区ID取离院时点病区
ie.current_ward_no AS DISCH_WARD_NO,
     -- 出院病区编号
ie.current_ward_name AS DISCH_WARD_NAME,
     -- 出院病区名称
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(adm_dept_org.org_name,
     '') LIKE '%EICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%急诊ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%EICU%'
THEN '98175' 
ELSE '98176'
END AS EICU_DISCH_FLAG,
     -- 急诊ICU出院标志按科室名称识别
CASE
WHEN COALESCE(adm_dept_org.org_name,
     '') LIKE '%儿科%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%儿科%'
THEN '98175' 
ELSE '98176'
END AS PED_DEPT_FLAG,
     -- 儿科科室标志按科室名称识别
ie.first_admitted_to_ward_at AS ADMIT_AT,
     -- 入院时间取首次入区时间
COALESCE(ie.admitted_at,
     ie.inpat_registered_at) AS ORD_ADMIT_AT,
     -- 医嘱时限判定用入院时间
ie.discharged_from_hospital_at AS DISCHARGE_AT,
     -- 出院时间取离院时间
ie.identity_review_at AS MAHP_UPLOAD_AT,
     -- 病案审核时间替代病案首页上传时间
ie.medical_record_archived_at AS HQMS_FEED_AT,
     -- 病案归档时间替代HQMS反馈时间
COALESCE(ir.case_no,
     ie.case_no,
     ie.imrn) AS CASE_NO,
     -- 病案号
CASE
WHEN COALESCE(discharge_vs.value_desc,
     '') LIKE '%死亡%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%非医嘱%'
OR COALESCE(discharge_vs.value_desc,
     '') LIKE '%自动出院%'
THEN '98175' 
ELSE '98176'
END AS IRREV_DISCH_FLAG,
     -- 非医嘱离院或不可逆转归标志
status_vs.value_desc AS CURRENT_STATUS,
     -- 当前状态
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
     -- 源院区ID
CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
     -- 源院区编号
m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构SOID
m.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
m.SYS_SOID AS SYS_SOID,
     -- 系统SOID
CAST(COALESCE(ie.lake_del_flag,
     ie.is_del,
     0) AS SMALLINT) AS IS_DEL,
     -- 删除标志
ie.created_at AS CREATED_AT,
     -- 创建时间
ie.modified_at AS MODIFIED_AT,
     -- 修改时间
'WIN60' AS SYS_DATA_SOURCE,
     -- 系统数据来源
'0' AS IS_SYNC,
     -- 同步标志
Clock_Timestamp() AS LOCAL_CREATED_AT,
     -- 本地创建时间
Clock_Timestamp() AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
     -- 源表时间取住院就诊增量时间
CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
ON ie.encounter_id = ir.encounter_id
AND ie.hospital_soid = ir.hospital_soid
AND ir.is_del = 0
LEFT JOIN ods_win60.organization adm_dept_org
ON ie.adm_dept_id = adm_dept_org.org_id
LEFT JOIN ods_win60.organization adm_ward_org
ON ie.adm_ward_id = adm_ward_org.org_id
LEFT JOIN public.value_set encounter_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set discharge_vs
ON CAST(ie.discharge_outcome_code AS VARCHAR) = discharge_vs.value_id
LEFT JOIN public.value_set status_vs
ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_inp_qctag_encounter_01_key
ON tmp.tmp_inp_qctag_encounter_01_base (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_02_arrive
(
ENCOUNTER_ID varchar(64),
ARRIVE_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_encounter_02_arrive
(
ENCOUNTER_ID,
ARRIVE_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
COALESCE(
MIN(
CASE 
WHEN ia.inpat_admitted_oper_type_code = 3 
AND ia.operated_at IS NOT NULL 
THEN ia.operated_at 
END),
MIN(ie.first_admitted_to_ward_at)
) AS ARRIVE_AT -- 抵达病区时间取入区登记最早操作时间
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_admitted ia
ON ie.encounter_id = ia.encounter_id
AND ie.hospital_soid = ia.hospital_soid
AND ia.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_02_key
ON tmp.tmp_inp_qctag_encounter_02_arrive (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_03_transfer
(
ENCOUNTER_ID varchar(64),
FIRST_TRANS_AT timestamp,
INP_48H_TRANS_FLAG varchar(8),
ICU_TRANS_FLAG varchar(8),
ICU_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_03_transfer
(
ENCOUNTER_ID,
FIRST_TRANS_AT,
INP_48H_TRANS_FLAG,
ICU_TRANS_FLAG,
ICU_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
MIN(
CASE 
WHEN tr.inpat_transfer_at IS NOT NULL 
AND COALESCE(tr.destination_rejected_by,
     0) = 0 
THEN tr.inpat_transfer_at 
END) AS FIRST_TRANS_AT,
     -- 首次转科时间取有效流转最早时间
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND COALESCE(tr.origin_dept_id,
     -1) <> COALESCE(tr.destination_dept_id,
     -2)
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_from.org_name,
     '') NOT LIKE '%重症%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%ICU%'
AND COALESCE(tr_org_to.org_name,
     '') NOT LIKE '%重症%'
AND ar.ARRIVE_AT IS NOT NULL
AND tr.inpat_transfer_at >= ar.ARRIVE_AT
AND tr.inpat_transfer_at <= ar.ARRIVE_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INP_48H_TRANS_FLAG,
     -- 入院48小时内转科标志排除ICU转科
CASE
WHEN MAX(
CASE
WHEN tr.inpat_transfer_at IS NOT NULL
AND COALESCE(tr.destination_rejected_by,
     0) = 0
AND (COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%' 
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_TRANS_FLAG,
     -- ICU转科标志取转入科室为ICU
CASE
WHEN MAX(
CASE
WHEN (tr.inpat_transfer_at IS NOT NULL
AND (COALESCE(tr_org_from.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_from.org_name,
     '') LIKE '%重症%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%ICU%'
OR COALESCE(tr_org_to.org_name,
     '') LIKE '%重症%'))
OR COALESCE(ie.current_dept_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_dept_name,
     '') LIKE '%重症%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%ICU%'
OR COALESCE(ie.current_ward_name,
     '') LIKE '%重症%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS ICU_FLAG -- ICU入住标志含转科与当前科室病区
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpat_transfer tr
ON ie.encounter_id = tr.encounter_id
AND ie.hospital_soid = tr.hospital_soid
AND tr.is_del = 0
LEFT JOIN ods_win60.organization tr_org_from
ON tr.origin_dept_id = tr_org_from.org_id
LEFT JOIN ods_win60.organization tr_org_to
ON tr.destination_dept_id = tr_org_to.org_id
LEFT JOIN tmp.tmp_inp_qctag_encounter_02_arrive ar
ON m.ENCOUNTER_ID = ar.ENCOUNTER_ID
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_03_key
ON tmp.tmp_inp_qctag_encounter_03_transfer (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_04_order
(
ENCOUNTER_ID varchar(64),
FIRST_EXAM_THER_AT timestamp,
INP_8H_ORD_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_04_order
(
ENCOUNTER_ID,
FIRST_EXAM_THER_AT,
INP_8H_ORD_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) AS FIRST_EXAM_THER_AT,
     -- 首次检查或治疗医嘱时间
CASE
WHEN MIN(
CASE 
WHEN oci.cs_type_code IN (98078,
     98098) 
AND oc.prescribed_at IS NOT NULL 
THEN oc.prescribed_at 
END) IS NOT NULL
AND MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) IS NOT NULL
AND MIN(
CASE
WHEN oci.cs_type_code IN (98078,
     98098)
AND oc.prescribed_at >= COALESCE(ie.admitted_at,
     ie.inpat_registered_at)
THEN oc.prescribed_at
END) <= MIN(COALESCE(ie.admitted_at,
     ie.inpat_registered_at)) + INTERVAL '8 hours'
THEN '98175' 
ELSE '98176'
END AS INP_8H_ORD_FLAG -- 入院8小时内检查或治疗医嘱标志
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
LEFT JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_04_key
ON tmp.tmp_inp_qctag_encounter_04_order (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_05_nurse_rn
(
ENCOUNTER_ID varchar(64),
NURSING_GRADE_CODE varchar(64),
NURSING_GRADE_NO varchar(32),
NURSING_GRADE_NAME varchar(64),
NURSING_CONTENT varchar(1024),
NURSE_RN numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_05_nurse_rn
(
ENCOUNTER_ID,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
NURSING_CONTENT,
NURSE_RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(oci.cs_id AS VARCHAR) AS NURSING_GRADE_CODE,
     -- 护理级别代码取医嘱项目标识
oci.cs_no AS NURSING_GRADE_NO,
     -- 护理级别编号
SUBSTRING(COALESCE(oci.cs_name,
     oci.order_item_content),
     1,
     64) AS NURSING_GRADE_NAME,
     -- 护理级别名称
oci.order_item_content AS NURSING_CONTENT,
     -- 护理级别医嘱内容
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY oc.prescribed_at DESC,
     oc.cli_order_id DESC,
     oci.cli_order_item_id DESC) AS NURSE_RN -- 出院前最后一条护理级别医嘱序号
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_cli_order oc
ON ie.encounter_id = oc.encounter_id
AND ie.hospital_soid = oc.hospital_soid
AND oc.is_del = 0
INNER JOIN ods_win60.inp_cli_order_item oci
ON oc.cli_order_id = oci.cli_order_id
AND oc.hospital_soid = oci.hospital_soid
AND oci.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
AND oc.prescribed_at IS NOT NULL
AND oc.prescribed_at <= COALESCE(ie.discharged_from_hospital_at,
     Clock_Timestamp())
AND COALESCE(oci.order_item_content,
     '') LIKE '%级护理%';
CREATE INDEX idx_tmp_inp_qctag_encounter_05_key
ON tmp.tmp_inp_qctag_encounter_05_nurse_rn (ENCOUNTER_ID,
     NURSE_RN);
CREATE TABLE tmp.tmp_inp_qctag_encounter_06_nurse
(
ENCOUNTER_ID varchar(64),
NURSING_GRADE_CODE varchar(64),
NURSING_GRADE_NO varchar(32),
NURSING_GRADE_NAME varchar(64),
DISCH_NUR_LV1_SPEC_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_06_nurse
(
ENCOUNTER_ID,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
DISCH_NUR_LV1_SPEC_FLAG
)
SELECT
nr.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
nr.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
     -- 护理级别代码
nr.NURSING_GRADE_NO AS NURSING_GRADE_NO,
     -- 护理级别编号
nr.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
     -- 护理级别名称
CASE
WHEN COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%特级%'
OR COALESCE(nr.NURSING_CONTENT,
     '') LIKE '%一级%'
THEN '98175' 
ELSE '98176'
END AS DISCH_NUR_LV1_SPEC_FLAG -- 出院时特级或一级护理标志
FROM tmp.tmp_inp_qctag_encounter_05_nurse_rn nr
WHERE
nr.NURSE_RN = 1;
CREATE INDEX idx_tmp_inp_qctag_encounter_06_key
ON tmp.tmp_inp_qctag_encounter_06_nurse (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_07_cost
(
ENCOUNTER_ID varchar(64),
TOTAL_COST numeric(19,
    4),
HIGH_ABN_COST_PAT_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_07_cost
(
ENCOUNTER_ID,
TOTAL_COST,
HIGH_ABN_COST_PAT_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) AS TOTAL_COST,
     -- 住院账单费用合计
CASE
WHEN COALESCE(SUM(COALESCE(ib.aggregate_amount,
     0)),
     0) > 200000
THEN '98175' 
ELSE '98176'
END AS HIGH_ABN_COST_PAT_FLAG -- 高额异常费用患者标志按20万元阈值
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inpatient_bill ib
ON m.ENCOUNTER_ID_NUM = ib.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ib.hospital_soid
AND ib.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_07_key
ON tmp.tmp_inp_qctag_encounter_07_cost (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_08_surg_seq
(
ENCOUNTER_ID varchar(64),
SURGERY_ID numeric,
SURGERY_AT timestamp,
SURGERY_NAME varchar(512),
PREV_SURGERY_AT timestamp,
SURG_SEQ numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_08_surg_seq
(
ENCOUNTER_ID,
SURGERY_ID,
SURGERY_AT,
SURGERY_NAME,
PREV_SURGERY_AT,
SURG_SEQ
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
sur.inp_emr_mahp_surgery_id AS SURGERY_ID,
     -- 病案首页手术ID
sur.surgery_date AS SURGERY_AT,
     -- 手术日期
sur.surgery_name AS SURGERY_NAME,
     -- 手术名称
LAG(sur.surgery_date) OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS PREV_SURGERY_AT,
     -- 同次住院前一次手术日期
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY sur.surgery_date NULLS LAST,
     sur.seq_no NULLS LAST,
     sur.inp_emr_mahp_surgery_id) AS SURG_SEQ -- 手术序号
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_mahp_surgery sur
ON ie.encounter_id = sur.encounter_id
AND ie.hospital_soid = sur.hospital_soid
AND sur.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_inp_qctag_encounter_08_key
ON tmp.tmp_inp_qctag_encounter_08_surg_seq (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_09_surg
(
ENCOUNTER_ID varchar(64),
SURGERY_FLAG varchar(8),
FIRST_SURGERY_AT timestamp,
LAST_SURGERY_AT timestamp,
UNPLAN_REOP_FLAG varchar(8),
UNPLAN_REOP48H_FLAG varchar(8),
UNPLAN_REOP31D_FLAG varchar(8),
AIRT_SURG_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_09_surg
(
ENCOUNTER_ID,
SURGERY_FLAG,
FIRST_SURGERY_AT,
LAST_SURGERY_AT,
UNPLAN_REOP_FLAG,
UNPLAN_REOP48H_FLAG,
UNPLAN_REOP31D_FLAG,
AIRT_SURG_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE 
WHEN COUNT(ss.SURGERY_ID) > 0 
THEN '98175' 
ELSE '98176' 
END AS SURGERY_FLAG,
     -- 手术患者标志
MIN(ss.SURGERY_AT) AS FIRST_SURGERY_AT,
     -- 首次手术时间
MAX(ss.SURGERY_AT) AS LAST_SURGERY_AT,
     -- 末次手术时间
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP_FLAG,
     -- 非计划再次手术标志
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP48H_FLAG,
     -- 48小时内非计划再次手术标志
CASE
WHEN MAX(
CASE
WHEN ss.PREV_SURGERY_AT IS NOT NULL
AND ss.SURGERY_AT > ss.PREV_SURGERY_AT
AND ss.SURGERY_AT <= ss.PREV_SURGERY_AT + INTERVAL '31 days'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_REOP31D_FLAG,
     -- 31天内非计划再次手术标志
CASE
WHEN MAX(
CASE
WHEN COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管插管%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%气管切开%'
OR COALESCE(ss.SURGERY_NAME,
     '') LIKE '%人工气道%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS AIRT_SURG_FLAG -- 人工气道相关手术标志
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN tmp.tmp_inp_qctag_encounter_08_surg_seq ss
ON m.ENCOUNTER_ID = ss.ENCOUNTER_ID
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_09_key
ON tmp.tmp_inp_qctag_encounter_09_surg (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_10_surg_lvl
(
ENCOUNTER_ID varchar(64),
OPER_L3_FLAG varchar(8),
OPER_L4_FLAG varchar(8),
INTRAOP_TRANS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_10_surg_lvl
(
ENCOUNTER_ID,
OPER_L3_FLAG,
OPER_L4_FLAG,
INTRAOP_TRANS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136618
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%三级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L3_FLAG,
     -- 三级手术标志
CASE
WHEN MAX(
CASE
WHEN mdco.operation_grade_code = 136619
OR COALESCE(mdco.operation_grade_name,
     '') LIKE '%四级%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS OPER_L4_FLAG,
     -- 四级手术标志
CASE
WHEN MAX(
CASE
WHEN COALESCE(mdco.intra_blood_flag,
     0) = 98175
OR COALESCE(mdco.intra_blood_transfusion_name,
     '') <> ''
OR (
CASE 
WHEN COALESCE(mdco.intra_blood_transfusion_vol,
     '') ~ '^[0-9]+(\.[0-9]+)?$'
THEN CAST(mdco.intra_blood_transfusion_vol AS NUMERIC) 
ELSE 0 
END) > 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS INTRAOP_TRANS_FLAG -- 术中输血标志
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_clinical_operation mdco
ON mdm.mahp_dmts_id = mdco.mahp_dmts_id
AND mdco.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_10_key
ON tmp.tmp_inp_qctag_encounter_10_surg_lvl (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_11_dx_compl
(
ENCOUNTER_ID varchar(64),
COMPL_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_11_dx_compl
(
ENCOUNTER_ID,
COMPL_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN mdic.mahp_dmts_icd_diagnosis_id IS NOT NULL
AND COALESCE(mdic.admission_condition_name,
     '') = '无'
AND (mdic.diagnosis_no LIKE 'T8%'
OR mdic.diagnosis_no LIKE 'I26%'
OR mdic.diagnosis_no LIKE 'J95%'
OR mdic.diagnosis_no LIKE 'K91%'
OR mdic.diagnosis_no LIKE 'N99%'
OR mdic.diagnosis_no LIKE 'G97%'
OR mdic.diagnosis_no LIKE 'M96%'
OR mdic.diagnosis_no LIKE 'I80%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%术后%'
OR COALESCE(mdic.diagnosis_name,
     '') LIKE '%并发症%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS COMPL_FLAG -- 并发症诊断标志取入院情况为无的并发症诊断
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.mahp_dmts_icd_diagnosis mdic
ON mdm.mahp_dmts_id = mdic.mahp_dmts_id
AND mdic.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_11_key
ON tmp.tmp_inp_qctag_encounter_11_dx_compl (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_12_mahp
(
ENCOUNTER_ID varchar(64),
DEATH_FLAG varchar(8),
DEATH_AT timestamp,
ACTUAL_INPAT_DAYS numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_12_mahp
(
ENCOUNTER_ID,
DEATH_FLAG,
DEATH_AT,
ACTUAL_INPAT_DAYS
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN mahp.death_at IS NOT NULL
OR COALESCE(mahp.discharge_name,
     '') LIKE '%死亡%'
OR COALESCE(mahpdg.discharge_condition_name,
     '') LIKE '%死亡%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DEATH_FLAG,
     -- 死亡标志取病案首页死亡时间与离院方式及出院情况
MAX(COALESCE(mahp.death_at,
     mahp.discharged_time,
     mahp.out_hosp_dtime)) AS DEATH_AT,
     -- 死亡时间
MAX(mahp.actual_inpat_days) AS ACTUAL_INPAT_DAYS -- 病案首页实际住院天数
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inp_emr_mahp mahp
ON m.ENCOUNTER_ID_NUM = mahp.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mahp.hospital_soid
AND mahp.is_del = 0
LEFT JOIN ods_win60.inp_emr_mahp_diag mahpdg
ON mahp.inp_emr_mahp_id = mahpdg.inp_emr_mahp_id
AND mahpdg.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_12_key
ON tmp.tmp_inp_qctag_encounter_12_mahp (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_13_mahp_ex
(
ENCOUNTER_ID varchar(64),
TRANS_EX_FLAG varchar(8),
AUTOTRANS_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_13_mahp_ex
(
ENCOUNTER_ID,
TRANS_EX_FLAG,
AUTOTRANS_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN COALESCE(SUM(COALESCE(exi.bld_tran_vol_rbc,
     0)
+ COALESCE(exi.bld_tran_vol_plas,
     0)
+ COALESCE(exi.bld_tran_vol_plat,
     0)
+ COALESCE(exi.whole_blood_trans_vol,
     0)
+ COALESCE(exi.else_blood_trans_vol,
     0)
+ COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS TRANS_EX_FLAG,
     -- 病案首页输血或用血标志
CASE
WHEN COALESCE(SUM(COALESCE(exi.auto_blood_trans_vol,
     0)),
     0) > 0
THEN '98175' 
ELSE '98176'
END AS AUTOTRANS_FLAG -- 自体输血标志取自体输血量
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inp_emr_ex_info exi
ON m.ENCOUNTER_ID_NUM = exi.encounter_id
AND m.SOURCE_HOSPITAL_SOID = exi.hospital_soid
AND exi.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_13_key
ON tmp.tmp_inp_qctag_encounter_13_mahp_ex (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn
(
ENCOUNTER_ID varchar(64),
EMERGENCY_COUNT numeric,
EMERGENCY_SUCCESS_COUNT numeric,
EX_RN numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn
(
ENCOUNTER_ID,
EMERGENCY_COUNT,
EMERGENCY_SUCCESS_COUNT,
EX_RN
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
exi.emergency_count AS EMERGENCY_COUNT,
     -- 病案首页附页抢救次数
exi.emergency_success_count AS EMERGENCY_SUCCESS_COUNT,
     -- 病案首页附页抢救成功次数
ROW_NUMBER() OVER (PARTITION BY m.ENCOUNTER_ID 
ORDER BY exi.filled_in_at DESC NULLS LAST,
     exi.modified_at DESC NULLS LAST,
     exi.inp_emr_ex_info_id DESC) AS EX_RN -- 附页记录序号取最新一条
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inp_emr_ex_info exi
ON ie.encounter_id = exi.encounter_id
AND ie.hospital_soid = exi.hospital_soid
AND exi.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0;
CREATE INDEX idx_tmp_inp_qctag_encounter_13a_key
ON tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn (ENCOUNTER_ID,
     EX_RN);
CREATE TABLE tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last
(
ENCOUNTER_ID varchar(64),
EMERG_TOTAL_CNT smallint,
EMERG_SUCC_CNT smallint
);
INSERT INTO tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last
(
ENCOUNTER_ID,
EMERG_TOTAL_CNT,
EMERG_SUCC_CNT
)
SELECT
rn.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(COALESCE(rn.EMERGENCY_COUNT,
     0) AS SMALLINT) AS EMERG_TOTAL_CNT,
     -- 抢救总次数取附页最新一条
CAST(COALESCE(rn.EMERGENCY_SUCCESS_COUNT,
     0) AS SMALLINT) AS EMERG_SUCC_CNT -- 抢救成功次数取附页最新一条
FROM tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn rn
WHERE
rn.EX_RN = 1;
CREATE INDEX idx_tmp_inp_qctag_encounter_13b_key
ON tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_14_emr_sup
(
ENCOUNTER_ID varchar(64),
SUP_DOC_ROUND_STD_FLAG varchar(8),
MED_DISPUTE_FLAG varchar(8),
DISC_AT timestamp
);
INSERT INTO tmp.tmp_inp_qctag_encounter_14_emr_sup
(
ENCOUNTER_ID,
SUP_DOC_ROUND_STD_FLAG,
MED_DISPUTE_FLAG,
DISC_AT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%查房%')
AND (COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%上级%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主任%'
OR COALESCE(es.inp_emr_set_title,
     es.inp_emr_set_list_title,
     '') LIKE '%主治%')
AND es.emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at IS NOT NULL
AND es.first_emr_set_submit_at <= b.ORD_ADMIT_AT + INTERVAL '48 hours'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS SUP_DOC_ROUND_STD_FLAG,
     -- 上级医师查房记录规范完整标志
CASE
WHEN MAX(
CASE
WHEN COALESCE(ie.medical_record_sealed_flag,
     0) = 1
OR COALESCE(es.sealed_status,
     0) <> 0
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_DISPUTE_FLAG,
     -- 医疗纠纷标志取病历封存状态
MIN(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at) IS NOT NULL
THEN COALESCE(es.first_emr_set_submit_at,
     es.emr_set_submit_at)
END) AS DISC_AT -- 死亡讨论记录提交时间
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN tmp.tmp_inp_qctag_encounter_01_base b
ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
LEFT JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID,
b.ORD_ADMIT_AT;
CREATE INDEX idx_tmp_inp_qctag_encounter_14_key
ON tmp.tmp_inp_qctag_encounter_14_emr_sup (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_15_disc_wd
(
ENCOUNTER_ID varchar(64),
N_DAYS numeric,
Q_WEEKS numeric,
R_DAYS numeric,
S_DOW numeric
);
INSERT INTO tmp.tmp_inp_qctag_encounter_15_disc_wd
(
ENCOUNTER_ID,
N_DAYS,
Q_WEEKS,
R_DAYS,
S_DOW
)
SELECT
es.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CAST(CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE) AS NUMERIC) AS N_DAYS,
     -- 死亡到讨论的自然日数
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7 AS NUMERIC) AS Q_WEEKS,
     -- 完整周数
CAST((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE))
- 7 * ((CAST(es.DISC_AT AS DATE) - CAST(mh.DEATH_AT AS DATE)) / 7) AS NUMERIC) AS R_DAYS,
     -- 余数天数
CAST(EXTRACT(ISODOW 
FROM CAST(mh.DEATH_AT AS DATE)) AS NUMERIC) AS S_DOW -- 死亡日星期序号
FROM tmp.tmp_inp_qctag_encounter_14_emr_sup es
INNER JOIN tmp.tmp_inp_qctag_encounter_12_mahp mh
ON es.ENCOUNTER_ID = mh.ENCOUNTER_ID
WHERE
es.DISC_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND CAST(es.DISC_AT AS DATE) >= CAST(mh.DEATH_AT AS DATE);
CREATE INDEX idx_tmp_inp_qctag_encounter_15_key
ON tmp.tmp_inp_qctag_encounter_15_disc_wd (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_16_emr_txt
(
ENCOUNTER_ID varchar(64),
MED_ORG_DEATH_DISC_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_16_emr_txt
(
ENCOUNTER_ID,
MED_ORG_DEATH_DISC_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%死亡%'
AND COALESCE(es.inp_emr_set_title,
     '') LIKE '%讨论%'
AND (COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务科%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务处%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医务部%'
OR COALESCE(ec.inp_emr_content_plain_text,
     '') LIKE '%医疗管理部门%')
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS MED_ORG_DEATH_DISC_FLAG -- 医务部门组织死亡讨论标志
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inpatient_emr_content ec
ON es.inp_emr_set_id = ec.inp_emr_set_id
AND es.hospital_soid = ec.hospital_soid
AND ec.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_16_key
ON tmp.tmp_inp_qctag_encounter_16_emr_txt (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_17_unplan_op
(
ENCOUNTER_ID varchar(64),
UNPLAN_OP_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_17_unplan_op
(
ENCOUNTER_ID,
UNPLAN_OP_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE
WHEN COALESCE(es.inp_emr_set_title,
     '') LIKE '%术前讨论%'
AND COALESCE(de.inp_emr_data_element_value,
     '') LIKE '%非计划%'
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS UNPLAN_OP_FLAG -- 非计划手术标志取术前讨论数据元
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter ie
ON m.ENCOUNTER_ID_NUM = ie.encounter_id
AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
INNER JOIN ods_win60.inpatient_emr_set es
ON ie.encounter_id = es.encounter_id
AND ie.hospital_soid = es.hospital_soid
AND es.is_del = 0
INNER JOIN ods_win60.inp_emr_section_data_element de
ON es.inp_emr_set_id = de.inp_emr_set_id
AND es.hospital_soid = de.hospital_soid
AND de.is_del = 0
WHERE
COALESCE(ie.is_del,
     0) = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_17_key
ON tmp.tmp_inp_qctag_encounter_17_unplan_op (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_18_mras
(
ENCOUNTER_ID varchar(64),
DIFF_CASE_DISC_FLAG varchar(8),
DISC_CONC_REC_FLAG varchar(8),
DIR_HOST_DEATH_DISC_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_18_mras
(
ENCOUNTER_ID,
DIFF_CASE_DISC_FLAG,
DISC_CONC_REC_FLAG,
DIR_HOST_DEATH_DISC_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE 
WHEN mde.mras_business_diffi_emr_id IS NOT NULL 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIFF_CASE_DISC_FLAG,
     -- 疑难病例讨论标志
CASE
WHEN MAX(
CASE
WHEN mde.mras_business_diffi_emr_id IS NOT NULL
AND mde.emr_set_submit_at IS NOT NULL
AND mde.actual_finish_at IS NOT NULL
THEN 1 
ELSE 0
END) = 1
THEN '98175' 
ELSE '98176'
END AS DISC_CONC_REC_FLAG,
     -- 讨论结论记入病历标志
CASE
WHEN MAX(
CASE 
WHEN COALESCE(mbd.chief_physician_chaired,
     0) = 1 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS DIR_HOST_DEATH_DISC_FLAG -- 科主任主持死亡讨论标志
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mras_business_diffi_emr mde
ON m.ENCOUNTER_ID_NUM = mde.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mde.hospital_soid
AND mde.is_del = 0
LEFT JOIN ods_win60.mras_business_death mbd
ON m.ENCOUNTER_ID_NUM = mbd.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mbd.hospital_soid
AND mbd.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_18_key
ON tmp.tmp_inp_qctag_encounter_18_mras (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_19_newborn
(
ENCOUNTER_ID varchar(64),
NEWBORN_COUNT numeric(9,
    2)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_19_newborn
(
ENCOUNTER_ID,
NEWBORN_COUNT
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
COUNT(nb.mat_dlv_newborn_id) AS NEWBORN_COUNT -- 新生儿数量
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.inpat_encounter_newborn nb
ON m.ENCOUNTER_ID_NUM = nb.mother_encounter_id
AND m.SOURCE_HOSPITAL_SOID = nb.hospital_soid
AND nb.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_19_key
ON tmp.tmp_inp_qctag_encounter_19_newborn (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_20_readmit
(
ENCOUNTER_ID varchar(64),
UNPLAN_READMIT_FLAG varchar(8),
UNPLAN_READMIT31D_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_20_readmit
(
ENCOUNTER_ID,
UNPLAN_READMIT_FLAG,
UNPLAN_READMIT31D_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT_FLAG,
     -- 非计划再次住院标志取同人前次出院后31天内再入院
CASE
WHEN MAX(prev.discharged_from_hospital_at) IS NOT NULL
AND MAX(prev.discharged_from_hospital_at) >= MAX(cur.admitted_at) - INTERVAL '31 days'
THEN '98175' 
ELSE '98176'
END AS UNPLAN_READMIT31D_FLAG -- 31天内非计划再次住院标志
FROM tmp.tmp_inp_qctag_encounter_main m
INNER JOIN ods_win60.inpatient_encounter cur
ON m.ENCOUNTER_ID_NUM = cur.encounter_id
AND m.SOURCE_HOSPITAL_SOID = cur.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter prev
ON prev.person_id = cur.person_id
AND prev.hospital_soid = cur.hospital_soid
AND prev.encounter_id <> cur.encounter_id
AND prev.is_del = 0
AND prev.discharged_from_hospital_at IS NOT NULL
AND prev.discharged_from_hospital_at < cur.admitted_at
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_20_key
ON tmp.tmp_inp_qctag_encounter_20_readmit (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_21_hqms
(
ENCOUNTER_ID varchar(64),
HQMS_UPLOAD_FLAG varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_encounter_21_hqms
(
ENCOUNTER_ID,
HQMS_UPLOAD_FLAG
)
SELECT
m.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
CASE
WHEN MAX(
CASE 
WHEN mur.maupld_prov_id = 309165925800615937 
THEN 1 
ELSE 0 
END) = 1
THEN '98175' 
ELSE '98176'
END AS HQMS_UPLOAD_FLAG -- HQMS病案上传标志取HQMS上报结果
FROM tmp.tmp_inp_qctag_encounter_main m
LEFT JOIN ods_win60.mahp_dmts_main mdm
ON m.ENCOUNTER_ID_NUM = mdm.encounter_id
AND m.SOURCE_HOSPITAL_SOID = mdm.hospital_soid
AND mdm.is_del = 0
LEFT JOIN ods_win60.maupld_result mur
ON mdm.mahp_dmts_id = mur.mahp_dmts_id
AND mur.is_del = 0
GROUP BY
m.ENCOUNTER_ID;
CREATE INDEX idx_tmp_inp_qctag_encounter_21_key
ON tmp.tmp_inp_qctag_encounter_21_hqms (ENCOUNTER_ID);
CREATE TABLE tmp.tmp_inp_qctag_encounter_99_final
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
DEPT_ID varchar(64),
DEPT_NO varchar(32),
DEPT_NAME varchar(64),
ADMIT_AT timestamp,
ADM_DEPT_ID varchar(64),
ADM_DEPT_NO varchar(32),
ADM_DEPT_NAME varchar(64),
ADM_WARD_ID varchar(64),
ADM_WARD_NO varchar(32),
ADM_WARD_NAME varchar(64),
DISCHARGE_AT timestamp,
DISCH_DEPT_ID varchar(64),
DISCH_DEPT_NO varchar(32),
DISCH_DEPT_NAME varchar(64),
DISCH_WARD_ID varchar(64),
DISCH_WARD_NO varchar(32),
DISCH_WARD_NAME varchar(64),
EICU_DISCH_FLAG varchar(8),
FIRST_EXAM_THER_AT timestamp,
FIRST_TRANS_AT timestamp,
DEATH_AT timestamp,
MAHP_UPLOAD_AT timestamp,
HQMS_FEED_AT timestamp,
TOTAL_COST numeric(19,
    4),
NURSING_GRADE_CODE varchar(64),
NURSING_GRADE_NO varchar(32),
NURSING_GRADE_NAME varchar(64),
CASE_NO varchar(32),
HQMS_UPLOAD_FLAG varchar(8),
OPER_L3_COMPL_FLAG varchar(8),
OPER_L3_FLAG varchar(8),
OPER_L4_COMPL_FLAG varchar(8),
OPER_L4_FLAG varchar(8),
INP_48H_TRANS_FLAG varchar(8),
ICU_FLAG varchar(8),
ICU_TRANS_FLAG varchar(8),
INP_8H_ORD_FLAG varchar(8),
SUP_DOC_ROUND_STD_FLAG varchar(8),
SURGERY_FLAG varchar(8),
UNPLAN_OP_FLAG varchar(8),
UNPLAN_REOP_FLAG varchar(8),
UNPLAN_REOP48H_FLAG varchar(8),
UNPLAN_REOP31D_FLAG varchar(8),
UNPLAN_READMIT_FLAG varchar(8),
UNPLAN_READMIT31D_FLAG varchar(8),
DISCH_NUR_LV1_SPEC_FLAG varchar(8),
DIFF_CASE_DISC_FLAG varchar(8),
DISC_CONC_REC_FLAG varchar(8),
HIGH_ABN_COST_PAT_FLAG varchar(8),
DEATH_CASE_5D_DISC_FLAG varchar(8),
MED_ORG_DEATH_DISC_FLAG varchar(8),
MED_DISPUTE_FLAG varchar(8),
DIR_HOST_DEATH_DISC_FLAG varchar(8),
HQMS_DEATH_UPLOAD_FLAG varchar(8),
DEATH_UPLOAD_FLAG varchar(8),
OPER_CMPL_FLAG varchar(8),
TRANS_FLAG varchar(8),
INTRAOP_TRANS_FLAG varchar(8),
AUTOTRANS_FLAG varchar(8),
AIRT_SURG_FLAG varchar(8),
IRREV_DISCH_FLAG varchar(8),
DEATH_FLAG varchar(8),
PERIOP_DEATH_FLAG varchar(8),
NEWBORN_COUNT numeric(9,
    2),
INP_DAY_COUNT numeric(9,
    2),
ACTUAL_INPAT_DAYS numeric(9,
    2),
EMERG_TOTAL_CNT smallint,
EMERG_SUCC_CNT smallint,
PED_DEPT_FLAG varchar(8),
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
INSERT INTO tmp.tmp_inp_qctag_encounter_99_final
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
ADM_DEPT_ID,
ADM_DEPT_NO,
ADM_DEPT_NAME,
ADM_WARD_ID,
ADM_WARD_NO,
ADM_WARD_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
DISCH_WARD_ID,
DISCH_WARD_NO,
DISCH_WARD_NAME,
EICU_DISCH_FLAG,
FIRST_EXAM_THER_AT,
FIRST_TRANS_AT,
DEATH_AT,
MAHP_UPLOAD_AT,
HQMS_FEED_AT,
TOTAL_COST,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
CASE_NO,
HQMS_UPLOAD_FLAG,
OPER_L3_COMPL_FLAG,
OPER_L3_FLAG,
OPER_L4_COMPL_FLAG,
OPER_L4_FLAG,
INP_48H_TRANS_FLAG,
ICU_FLAG,
ICU_TRANS_FLAG,
INP_8H_ORD_FLAG,
SUP_DOC_ROUND_STD_FLAG,
SURGERY_FLAG,
UNPLAN_OP_FLAG,
UNPLAN_REOP_FLAG,
UNPLAN_REOP48H_FLAG,
UNPLAN_REOP31D_FLAG,
UNPLAN_READMIT_FLAG,
UNPLAN_READMIT31D_FLAG,
DISCH_NUR_LV1_SPEC_FLAG,
DIFF_CASE_DISC_FLAG,
DISC_CONC_REC_FLAG,
HIGH_ABN_COST_PAT_FLAG,
DEATH_CASE_5D_DISC_FLAG,
MED_ORG_DEATH_DISC_FLAG,
MED_DISPUTE_FLAG,
DIR_HOST_DEATH_DISC_FLAG,
HQMS_DEATH_UPLOAD_FLAG,
DEATH_UPLOAD_FLAG,
OPER_CMPL_FLAG,
TRANS_FLAG,
INTRAOP_TRANS_FLAG,
AUTOTRANS_FLAG,
AIRT_SURG_FLAG,
IRREV_DISCH_FLAG,
DEATH_FLAG,
PERIOP_DEATH_FLAG,
NEWBORN_COUNT,
INP_DAY_COUNT,
ACTUAL_INPAT_DAYS,
EMERG_TOTAL_CNT,
EMERG_SUCC_CNT,
PED_DEPT_FLAG,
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
b.DEPT_ID AS DEPT_ID,
     -- 科室ID
b.DEPT_NO AS DEPT_NO,
     -- 科室编号
b.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
b.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
b.ADM_DEPT_ID AS ADM_DEPT_ID,
     -- 入院科室ID
b.ADM_DEPT_NO AS ADM_DEPT_NO,
     -- 入院科室编号
b.ADM_DEPT_NAME AS ADM_DEPT_NAME,
     -- 入院科室名称
b.ADM_WARD_ID AS ADM_WARD_ID,
     -- 入院病区ID
b.ADM_WARD_NO AS ADM_WARD_NO,
     -- 入院病区编号
b.ADM_WARD_NAME AS ADM_WARD_NAME,
     -- 入院病区名称
b.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID
b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
b.DISCH_WARD_ID AS DISCH_WARD_ID,
     -- 出院病区ID
b.DISCH_WARD_NO AS DISCH_WARD_NO,
     -- 出院病区编号
b.DISCH_WARD_NAME AS DISCH_WARD_NAME,
     -- 出院病区名称
COALESCE(b.EICU_DISCH_FLAG,
     '98176') AS EICU_DISCH_FLAG,
     -- 急诊ICU出院标志
od.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
     -- 首次检查或治疗医嘱时间
tr.FIRST_TRANS_AT AS FIRST_TRANS_AT,
     -- 首次转科时间
mh.DEATH_AT AS DEATH_AT,
     -- 死亡时间
b.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
     -- 病案审核时间
b.HQMS_FEED_AT AS HQMS_FEED_AT,
     -- 病案归档时间
COALESCE(cst.TOTAL_COST,
     0) AS TOTAL_COST,
     -- 住院账单费用合计
nu.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
     -- 护理级别代码
nu.NURSING_GRADE_NO AS NURSING_GRADE_NO,
     -- 护理级别编号
nu.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
     -- 护理级别名称
b.CASE_NO AS CASE_NO,
     -- 病案号
COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') AS HQMS_UPLOAD_FLAG,
     -- HQMS病案上传标志
CASE
WHEN COALESCE(sl.OPER_L3_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L3_COMPL_FLAG,
     -- 三级手术并发症标志
COALESCE(sl.OPER_L3_FLAG,
     '98176') AS OPER_L3_FLAG,
     -- 三级手术标志
CASE
WHEN COALESCE(sl.OPER_L4_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_L4_COMPL_FLAG,
     -- 四级手术并发症标志
COALESCE(sl.OPER_L4_FLAG,
     '98176') AS OPER_L4_FLAG,
     -- 四级手术标志
COALESCE(tr.INP_48H_TRANS_FLAG,
     '98176') AS INP_48H_TRANS_FLAG,
     -- 入院48小时内转科标志
COALESCE(tr.ICU_FLAG,
     '98176') AS ICU_FLAG,
     -- ICU入住标志
COALESCE(tr.ICU_TRANS_FLAG,
     '98176') AS ICU_TRANS_FLAG,
     -- ICU转科标志
COALESCE(od.INP_8H_ORD_FLAG,
     '98176') AS INP_8H_ORD_FLAG,
     -- 入院8小时内检查或治疗医嘱标志
COALESCE(es.SUP_DOC_ROUND_STD_FLAG,
     '98176') AS SUP_DOC_ROUND_STD_FLAG,
     -- 上级医师查房记录标志
COALESCE(sg.SURGERY_FLAG,
     '98176') AS SURGERY_FLAG,
     -- 手术患者标志
COALESCE(uo.UNPLAN_OP_FLAG,
     '98176') AS UNPLAN_OP_FLAG,
     -- 非计划手术标志
COALESCE(sg.UNPLAN_REOP_FLAG,
     '98176') AS UNPLAN_REOP_FLAG,
     -- 非计划再次手术标志
COALESCE(sg.UNPLAN_REOP48H_FLAG,
     '98176') AS UNPLAN_REOP48H_FLAG,
     -- 48小时内非计划再次手术标志
COALESCE(sg.UNPLAN_REOP31D_FLAG,
     '98176') AS UNPLAN_REOP31D_FLAG,
     -- 31天内非计划再次手术标志
COALESCE(rd.UNPLAN_READMIT_FLAG,
     '98176') AS UNPLAN_READMIT_FLAG,
     -- 非计划再次住院标志
COALESCE(rd.UNPLAN_READMIT31D_FLAG,
     '98176') AS UNPLAN_READMIT31D_FLAG,
     -- 31天内非计划再次住院标志
COALESCE(nu.DISCH_NUR_LV1_SPEC_FLAG,
     '98176') AS DISCH_NUR_LV1_SPEC_FLAG,
     -- 出院时特级或一级护理标志
COALESCE(mr.DIFF_CASE_DISC_FLAG,
     '98176') AS DIFF_CASE_DISC_FLAG,
     -- 疑难病例讨论标志
COALESCE(mr.DISC_CONC_REC_FLAG,
     '98176') AS DISC_CONC_REC_FLAG,
     -- 讨论结论记入病历标志
COALESCE(cst.HIGH_ABN_COST_PAT_FLAG,
     '98176') AS HIGH_ABN_COST_PAT_FLAG,
     -- 高额异常费用患者标志
CASE
WHEN wd.N_DAYS IS NOT NULL
AND (5 * wd.Q_WEEKS
+ 
CASE
WHEN wd.R_DAYS <= 7 - wd.S_DOW
THEN GREATEST(0,
     LEAST(wd.R_DAYS,
     5 - wd.S_DOW))
ELSE GREATEST(0,
     5 - wd.S_DOW) + LEAST(wd.R_DAYS - (7 - wd.S_DOW),
     5)
END) <= 5
THEN '98175' 
ELSE '98176'
END AS DEATH_CASE_5D_DISC_FLAG,
     -- 死亡病例5个工作日内讨论标志
COALESCE(et.MED_ORG_DEATH_DISC_FLAG,
     '98176') AS MED_ORG_DEATH_DISC_FLAG,
     -- 医疗机构死亡讨论标志
COALESCE(es.MED_DISPUTE_FLAG,
     '98176') AS MED_DISPUTE_FLAG,
     -- 医疗纠纷标志
COALESCE(mr.DIR_HOST_DEATH_DISC_FLAG,
     '98176') AS DIR_HOST_DEATH_DISC_FLAG,
     -- 科主任主持死亡讨论标志
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS HQMS_DEATH_UPLOAD_FLAG,
     -- HQMS死亡病例上传标志
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND COALESCE(hq.HQMS_UPLOAD_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS DEATH_UPLOAD_FLAG,
     -- 死亡病例上传标志
CASE
WHEN COALESCE(sg.SURGERY_FLAG,
     '98176') = '98175'
AND COALESCE(dc.COMPL_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS OPER_CMPL_FLAG,
     -- 手术并发症标志
CASE
WHEN COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') = '98175'
OR COALESCE(ex.TRANS_EX_FLAG,
     '98176') = '98175'
THEN '98175' 
ELSE '98176'
END AS TRANS_FLAG,
     -- 输血或用血标志
COALESCE(sl.INTRAOP_TRANS_FLAG,
     '98176') AS INTRAOP_TRANS_FLAG,
     -- 术中输血标志
COALESCE(ex.AUTOTRANS_FLAG,
     '98176') AS AUTOTRANS_FLAG,
     -- 自体输血标志
COALESCE(sg.AIRT_SURG_FLAG,
     '98176') AS AIRT_SURG_FLAG,
     -- 人工气道相关手术标志
b.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG,
     -- 非医嘱离院或不可逆转归标志
COALESCE(mh.DEATH_FLAG,
     '98176') AS DEATH_FLAG,
     -- 死亡标志
CASE
WHEN COALESCE(mh.DEATH_FLAG,
     '98176') = '98175'
AND sg.FIRST_SURGERY_AT IS NOT NULL
AND sg.LAST_SURGERY_AT IS NOT NULL
AND mh.DEATH_AT IS NOT NULL
AND mh.DEATH_AT >= sg.FIRST_SURGERY_AT - INTERVAL '1 day'
AND mh.DEATH_AT <= sg.LAST_SURGERY_AT + INTERVAL '30 days'
THEN '98175' 
ELSE '98176'
END AS PERIOP_DEATH_FLAG,
     -- 围手术期死亡标志取术中至术后30日内死亡
COALESCE(nb.NEWBORN_COUNT,
     0) AS NEWBORN_COUNT,
     -- 新生儿数量
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END AS INP_DAY_COUNT,
     -- 住院天数
COALESCE(
mh.ACTUAL_INPAT_DAYS,
CASE
WHEN b.ADMIT_AT IS NOT NULL 
AND b.DISCHARGE_AT IS NOT NULL
THEN CAST(EXTRACT(EPOCH 
FROM (b.DISCHARGE_AT - b.ADMIT_AT)) / 86400.0 AS NUMERIC(9,
    2))
ELSE 0
END
) AS ACTUAL_INPAT_DAYS,
     -- 实际住院天数取病案首页并回退住院天数
COALESCE(exl.EMERG_TOTAL_CNT,
     0) AS EMERG_TOTAL_CNT,
     -- 抢救总次数
COALESCE(exl.EMERG_SUCC_CNT,
     0) AS EMERG_SUCC_CNT,
     -- 抢救成功次数
COALESCE(b.PED_DEPT_FLAG,
     '98176') AS PED_DEPT_FLAG,
     -- 儿科标志
b.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 源院区ID
b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 源院区编号
b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构SOID
b.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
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
     -- 源表时间
b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_encounter_01_base b
LEFT JOIN tmp.tmp_inp_qctag_encounter_03_transfer tr
ON b.ENCOUNTER_ID = tr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_04_order od
ON b.ENCOUNTER_ID = od.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_06_nurse nu
ON b.ENCOUNTER_ID = nu.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_07_cost cst
ON b.ENCOUNTER_ID = cst.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_09_surg sg
ON b.ENCOUNTER_ID = sg.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_10_surg_lvl sl
ON b.ENCOUNTER_ID = sl.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_11_dx_compl dc
ON b.ENCOUNTER_ID = dc.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_12_mahp mh
ON b.ENCOUNTER_ID = mh.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_13_mahp_ex ex
ON b.ENCOUNTER_ID = ex.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last exl
ON b.ENCOUNTER_ID = exl.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_14_emr_sup es
ON b.ENCOUNTER_ID = es.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_15_disc_wd wd
ON b.ENCOUNTER_ID = wd.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_16_emr_txt et
ON b.ENCOUNTER_ID = et.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_17_unplan_op uo
ON b.ENCOUNTER_ID = uo.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_18_mras mr
ON b.ENCOUNTER_ID = mr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_19_newborn nb
ON b.ENCOUNTER_ID = nb.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_20_readmit rd
ON b.ENCOUNTER_ID = rd.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_encounter_21_hqms hq
ON b.ENCOUNTER_ID = hq.ENCOUNTER_ID;
DELETE 
FROM public.INP_QCTAG_ENCOUNTER t
USING tmp.tmp_inp_qctag_encounter_main m
WHERE
t.ENCOUNTER_ID = m.ENCOUNTER_ID
AND t.SYS_SOID = m.SYS_SOID
AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID;
INSERT INTO public.INP_QCTAG_ENCOUNTER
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
ADM_DEPT_ID,
ADM_DEPT_NO,
ADM_DEPT_NAME,
ADM_WARD_ID,
ADM_WARD_NO,
ADM_WARD_NAME,
DISCHARGE_AT,
DISCH_DEPT_ID,
DISCH_DEPT_NO,
DISCH_DEPT_NAME,
DISCH_WARD_ID,
DISCH_WARD_NO,
DISCH_WARD_NAME,
EICU_DISCH_FLAG,
FIRST_EXAM_THER_AT,
FIRST_TRANS_AT,
DEATH_AT,
MAHP_UPLOAD_AT,
HQMS_FEED_AT,
TOTAL_COST,
NURSING_GRADE_CODE,
NURSING_GRADE_NO,
NURSING_GRADE_NAME,
CASE_NO,
HQMS_UPLOAD_FLAG,
OPER_L3_COMPL_FLAG,
OPER_L3_FLAG,
OPER_L4_COMPL_FLAG,
OPER_L4_FLAG,
INP_48H_TRANS_FLAG,
ICU_FLAG,
ICU_TRANS_FLAG,
INP_8H_ORD_FLAG,
SUP_DOC_ROUND_STD_FLAG,
SURGERY_FLAG,
UNPLAN_OP_FLAG,
UNPLAN_REOP_FLAG,
UNPLAN_REOP48H_FLAG,
UNPLAN_REOP31D_FLAG,
UNPLAN_READMIT_FLAG,
UNPLAN_READMIT31D_FLAG,
DISCH_NUR_LV1_SPEC_FLAG,
DIFF_CASE_DISC_FLAG,
DISC_CONC_REC_FLAG,
HIGH_ABN_COST_PAT_FLAG,
DEATH_CASE_5D_DISC_FLAG,
MED_ORG_DEATH_DISC_FLAG,
MED_DISPUTE_FLAG,
DIR_HOST_DEATH_DISC_FLAG,
HQMS_DEATH_UPLOAD_FLAG,
DEATH_UPLOAD_FLAG,
OPER_CMPL_FLAG,
TRANS_FLAG,
INTRAOP_TRANS_FLAG,
AUTOTRANS_FLAG,
AIRT_SURG_FLAG,
IRREV_DISCH_FLAG,
DEATH_FLAG,
PERIOP_DEATH_FLAG,
NEWBORN_COUNT,
INP_DAY_COUNT,
ACTUAL_INPAT_DAYS,
EMERG_TOTAL_CNT,
EMERG_SUCC_CNT,
PED_DEPT_FLAG,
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
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊ID
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编号
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 患者ID
f.FULL_NAME AS FULL_NAME,
     -- 患者姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编号
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.DEPT_ID AS DEPT_ID,
     -- 科室ID
f.DEPT_NO AS DEPT_NO,
     -- 科室编号
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.ADM_DEPT_ID AS ADM_DEPT_ID,
     -- 入院科室ID
f.ADM_DEPT_NO AS ADM_DEPT_NO,
     -- 入院科室编号
f.ADM_DEPT_NAME AS ADM_DEPT_NAME,
     -- 入院科室名称
f.ADM_WARD_ID AS ADM_WARD_ID,
     -- 入院病区ID
f.ADM_WARD_NO AS ADM_WARD_NO,
     -- 入院病区编号
f.ADM_WARD_NAME AS ADM_WARD_NAME,
     -- 入院病区名称
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
     -- 出院科室ID
f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
     -- 出院科室编号
f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
     -- 出院科室名称
f.DISCH_WARD_ID AS DISCH_WARD_ID,
     -- 出院病区ID
f.DISCH_WARD_NO AS DISCH_WARD_NO,
     -- 出院病区编号
f.DISCH_WARD_NAME AS DISCH_WARD_NAME,
     -- 出院病区名称
f.EICU_DISCH_FLAG AS EICU_DISCH_FLAG,
     -- 急诊ICU出院标志
f.FIRST_EXAM_THER_AT AS FIRST_EXAM_THER_AT,
     -- 首次检查或治疗医嘱时间
f.FIRST_TRANS_AT AS FIRST_TRANS_AT,
     -- 首次转科时间
f.DEATH_AT AS DEATH_AT,
     -- 死亡时间
f.MAHP_UPLOAD_AT AS MAHP_UPLOAD_AT,
     -- 病案审核时间
f.HQMS_FEED_AT AS HQMS_FEED_AT,
     -- 病案归档时间
f.TOTAL_COST AS TOTAL_COST,
     -- 住院账单费用合计
f.NURSING_GRADE_CODE AS NURSING_GRADE_CODE,
     -- 护理级别代码
f.NURSING_GRADE_NO AS NURSING_GRADE_NO,
     -- 护理级别编号
f.NURSING_GRADE_NAME AS NURSING_GRADE_NAME,
     -- 护理级别名称
f.CASE_NO AS CASE_NO,
     -- 病案号
f.HQMS_UPLOAD_FLAG AS HQMS_UPLOAD_FLAG,
     -- HQMS病案上传标志
f.OPER_L3_COMPL_FLAG AS OPER_L3_COMPL_FLAG,
     -- 三级手术并发症标志
f.OPER_L3_FLAG AS OPER_L3_FLAG,
     -- 三级手术标志
f.OPER_L4_COMPL_FLAG AS OPER_L4_COMPL_FLAG,
     -- 四级手术并发症标志
f.OPER_L4_FLAG AS OPER_L4_FLAG,
     -- 四级手术标志
f.INP_48H_TRANS_FLAG AS INP_48H_TRANS_FLAG,
     -- 入院48小时内转科标志
f.ICU_FLAG AS ICU_FLAG,
     -- ICU入住标志
f.ICU_TRANS_FLAG AS ICU_TRANS_FLAG,
     -- ICU转科标志
f.INP_8H_ORD_FLAG AS INP_8H_ORD_FLAG,
     -- 入院8小时内检查或治疗医嘱标志
f.SUP_DOC_ROUND_STD_FLAG AS SUP_DOC_ROUND_STD_FLAG,
     -- 上级医师查房记录标志
f.SURGERY_FLAG AS SURGERY_FLAG,
     -- 手术患者标志
f.UNPLAN_OP_FLAG AS UNPLAN_OP_FLAG,
     -- 非计划手术标志
f.UNPLAN_REOP_FLAG AS UNPLAN_REOP_FLAG,
     -- 非计划再次手术标志
f.UNPLAN_REOP48H_FLAG AS UNPLAN_REOP48H_FLAG,
     -- 48小时内非计划再次手术标志
f.UNPLAN_REOP31D_FLAG AS UNPLAN_REOP31D_FLAG,
     -- 31天内非计划再次手术标志
f.UNPLAN_READMIT_FLAG AS UNPLAN_READMIT_FLAG,
     -- 非计划再次住院标志
f.UNPLAN_READMIT31D_FLAG AS UNPLAN_READMIT31D_FLAG,
     -- 31天内非计划再次住院标志
f.DISCH_NUR_LV1_SPEC_FLAG AS DISCH_NUR_LV1_SPEC_FLAG,
     -- 出院时特级或一级护理标志
f.DIFF_CASE_DISC_FLAG AS DIFF_CASE_DISC_FLAG,
     -- 疑难病例讨论标志
f.DISC_CONC_REC_FLAG AS DISC_CONC_REC_FLAG,
     -- 讨论结论记入病历标志
f.HIGH_ABN_COST_PAT_FLAG AS HIGH_ABN_COST_PAT_FLAG,
     -- 高额异常费用患者标志
f.DEATH_CASE_5D_DISC_FLAG AS DEATH_CASE_5D_DISC_FLAG,
     -- 死亡病例5个工作日内讨论标志
f.MED_ORG_DEATH_DISC_FLAG AS MED_ORG_DEATH_DISC_FLAG,
     -- 医务部门组织死亡讨论标志
f.MED_DISPUTE_FLAG AS MED_DISPUTE_FLAG,
     -- 医疗纠纷标志
f.DIR_HOST_DEATH_DISC_FLAG AS DIR_HOST_DEATH_DISC_FLAG,
     -- 科主任主持死亡讨论标志
f.HQMS_DEATH_UPLOAD_FLAG AS HQMS_DEATH_UPLOAD_FLAG,
     -- HQMS死亡病例上传标志
f.DEATH_UPLOAD_FLAG AS DEATH_UPLOAD_FLAG,
     -- 死亡病例上传标志
f.OPER_CMPL_FLAG AS OPER_CMPL_FLAG,
     -- 手术并发症标志
f.TRANS_FLAG AS TRANS_FLAG,
     -- 输血或用血标志
f.INTRAOP_TRANS_FLAG AS INTRAOP_TRANS_FLAG,
     -- 术中输血标志
f.AUTOTRANS_FLAG AS AUTOTRANS_FLAG,
     -- 自体输血标志
f.AIRT_SURG_FLAG AS AIRT_SURG_FLAG,
     -- 人工气道相关手术标志
f.IRREV_DISCH_FLAG AS IRREV_DISCH_FLAG,
     -- 非医嘱离院或不可逆转归标志
f.DEATH_FLAG AS DEATH_FLAG,
     -- 死亡标志
f.PERIOP_DEATH_FLAG AS PERIOP_DEATH_FLAG,
     -- 围手术期死亡标志
f.NEWBORN_COUNT AS NEWBORN_COUNT,
     -- 新生儿数量
f.INP_DAY_COUNT AS INP_DAY_COUNT,
     -- 住院天数
f.ACTUAL_INPAT_DAYS AS ACTUAL_INPAT_DAYS,
     -- 实际住院天数
f.EMERG_TOTAL_CNT AS EMERG_TOTAL_CNT,
     -- 抢救总次数
f.EMERG_SUCC_CNT AS EMERG_SUCC_CNT,
     -- 抢救成功次数
f.PED_DEPT_FLAG AS PED_DEPT_FLAG,
     -- 儿科标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 源院区ID
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 源院区编号
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 院区SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 删除标志
f.CREATED_AT AS CREATED_AT,
     -- 创建时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 修改时间
f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
     -- 系统数据来源
f.IS_SYNC AS IS_SYNC,
     -- 同步标志
f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
     -- 本地创建时间
f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
     -- 本地修改时间
f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
     -- 源表时间
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_encounter_99_final f;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_99_final;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_21_hqms;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_20_readmit;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_19_newborn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_18_mras;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_17_unplan_op;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_16_emr_txt;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_15_disc_wd;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_14_emr_sup;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13_mahp_ex;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13b_mahp_ex_last;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_13a_mahp_ex_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_12_mahp;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_11_dx_compl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_10_surg_lvl;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_09_surg;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_08_surg_seq;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_07_cost;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_06_nurse;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_05_nurse_rn;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_04_order;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_03_transfer;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_02_arrive;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_01_base;
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_encounter_main;
```

