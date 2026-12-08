-- group: QC-临床营养专业
-- job_id: 500821778311407618
-- job_name: NTR_QCTAG_AE_RPT_60
-- job_update_time: 2026-07-03 14:19:25
-- exported_at: 2026-07-07T10:28:14
-- ============================================================
-- NTR_QCTAG_AE_RPT 抽取脚本
-- 专业: 临床营养专业
-- 目标表: public.NTR_QCTAG_AE_RPT (营养学专项_不良事件报告(冻结))
-- 数据源: HDW ods schema
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_ae_rpt_main;

CREATE TABLE tmp.tmp_ntr_qctag_ae_rpt_main
(
    NTR_AE_RPT_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_ntr_qctag_ae_rpt_main
(
    NTR_AE_RPT_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    a.id AS NTR_AE_RPT_ID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_blsj.aers_event a
LEFT JOIN ods_blsj.aers_yydmk b
    ON a.yydm = b.yydm
LEFT JOIN public.basedata_organization hos
    ON b.soid = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON b.jgbm = org.code
    AND org.is_del='0'
WHERE
    a.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    a.id AS NTR_AE_RPT_ID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_blsj.aers_event_litigant lt
INNER JOIN ods_blsj.aers_event a
    ON lt.eventid = a.id
LEFT JOIN ods_blsj.aers_yydmk b
    ON a.yydm = b.yydm
LEFT JOIN public.basedata_organization hos
    ON b.soid = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON b.jgbm = org.code
    AND org.is_del='0'
WHERE
    lt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_ntr_qctag_ae_rpt_main_key
ON tmp.tmp_ntr_qctag_ae_rpt_main
(
    NTR_AE_RPT_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_ae_rpt_00_litigant;

CREATE TABLE tmp.tmp_ntr_qctag_ae_rpt_00_litigant
(
    eventid varchar(64),
    dsrid varchar(64),
    dsrxm varchar(128),
    dsrksdm varchar(64),
    dsrks varchar(128),
    dsrzcdm varchar(64),
    dsrzc varchar(128),
    dsrsfdm varchar(64),
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_ntr_qctag_ae_rpt_00_litigant
(
    eventid,
    dsrid,
    dsrxm,
    dsrksdm,
    dsrks,
    dsrzcdm,
    dsrzc,
    dsrsfdm,
    lake_modified_at
)
SELECT DISTINCT ON (lt.eventid)
    lt.eventid,
    lt.dsrid,
    lt.dsrxm,
    lt.dsrksdm,
    lt.dsrks,
    lt.dsrzcdm,
    lt.dsrzc,
    lt.dsrsfdm,
    lt.lake_modified_at
FROM tmp.tmp_ntr_qctag_ae_rpt_main m
INNER JOIN ods_blsj.aers_event_litigant lt
    ON m.NTR_AE_RPT_ID = CAST(lt.eventid AS VARCHAR)
WHERE
    COALESCE(lt.lake_del_flag, 0) = 0
ORDER BY
    lt.eventid,
    lt.lake_modified_at DESC NULLS LAST,
    lt.id
;

CREATE INDEX idx_tmp_ntr_qctag_ae_rpt_00_litigant_key
ON tmp.tmp_ntr_qctag_ae_rpt_00_litigant
(
    eventid
);

DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_ae_rpt_01_detail;

CREATE TABLE tmp.tmp_ntr_qctag_ae_rpt_01_detail
(
    NTR_AE_RPT_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    EVENT_DEPT_ID varchar(64),
    EVENT_DEPT_NO varchar(32),
    EVENT_DEPT_NAME varchar(64),
    EVENT_WARD_ID varchar(64),
    EVENT_WARD_NO varchar(32),
    EVENT_WARD_NAME varchar(64),
    EVENT_AT TIMESTAMP,
    EVENT_PLACE varchar(128),
    EVENT_SUBJECT varchar(256),
    AE_TYPE_NO varchar(64),
    AE_TYPE_NAME varchar(128),
    EVENT_LEVEL_NO varchar(64),
    EVENT_LEVEL_NAME varchar(128),
    EVENT_SEVERITY_NO varchar(64),
    EVENT_SEVERITY_NAME varchar(128),
    RPT_BY_NO varchar(16),
    RPT_BY_NAME varchar(64),
    RPT_BY_DEPT_NO varchar(16),
    RPT_BY_DEPT_NAME varchar(64),
    PARTY_BY_FLAG varchar(8),
    ANON_RPT_FLAG varchar(8),
    PROACT_RPT_FLAG varchar(8),
    PARTY_BY_NO varchar(64),
    PARTY_BY_NAME varchar(64),
    PARTY_BY_TITLE_NO varchar(16),
    PARTY_BY_TITLE_NAME varchar(32),
    PARTY_BY_DEPT_NO varchar(16),
    PARTY_BY_DEPT_NAME varchar(32),
    AE_NTR_CATEGORY_FLAG varchar(8),
    PN_AE_SOURCE_FLAG varchar(8),
    EN_AE_SOURCE_FLAG varchar(8),
    DN_AE_SOURCE_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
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
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ntr_qctag_ae_rpt_01_detail
(
    NTR_AE_RPT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    EVENT_DEPT_ID,
    EVENT_DEPT_NO,
    EVENT_DEPT_NAME,
    EVENT_WARD_ID,
    EVENT_WARD_NO,
    EVENT_WARD_NAME,
    EVENT_AT,
    EVENT_PLACE,
    EVENT_SUBJECT,
    AE_TYPE_NO,
    AE_TYPE_NAME,
    EVENT_LEVEL_NO,
    EVENT_LEVEL_NAME,
    EVENT_SEVERITY_NO,
    EVENT_SEVERITY_NAME,
    RPT_BY_NO,
    RPT_BY_NAME,
    RPT_BY_DEPT_NO,
    RPT_BY_DEPT_NAME,
    PARTY_BY_FLAG,
    ANON_RPT_FLAG,
    PROACT_RPT_FLAG,
    PARTY_BY_NO,
    PARTY_BY_NAME,
    PARTY_BY_TITLE_NO,
    PARTY_BY_TITLE_NAME,
    PARTY_BY_DEPT_NO,
    PARTY_BY_DEPT_NAME,
    AE_NTR_CATEGORY_FLAG,
    PN_AE_SOURCE_FLAG,
    EN_AE_SOURCE_FLAG,
    DN_AE_SOURCE_FLAG,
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
    m.NTR_AE_RPT_ID,
    COALESCE(CAST(a.zyh AS VARCHAR), CAST(a.mzh AS VARCHAR), CAST(a.id AS VARCHAR)) AS ENCOUNTER_ID,
    enc_type_vs.value_id AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    COALESCE(CAST(a.patid AS VARCHAR), CAST(a.blh AS VARCHAR), CAST(a.zyh AS VARCHAR), CAST(a.mzh AS VARCHAR), CAST(a.id AS VARCHAR)) AS PERSON_ID,
    COALESCE(a.brxm, '未记录患者姓名') AS FULL_NAME,
    gender_vs.value_id AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    a.sjfsksdm AS EVENT_DEPT_ID,
    a.sjfsksdm AS EVENT_DEPT_NO,
    a.sjfsks AS EVENT_DEPT_NAME,
    a.sjfsbqdm AS EVENT_WARD_ID,
    a.sjfsbqdm AS EVENT_WARD_NO,
    a.sjfsbq AS EVENT_WARD_NAME,
    CASE WHEN COALESCE(a.fsrq, a.sbrq, '') ~ '^\d{4}-\d{2}-\d{2}' THEN CAST(COALESCE(a.fsrq, a.sbrq) AS TIMESTAMP) ELSE a.lake_modified_at END AS EVENT_AT,
    COALESCE(a.fsdd, a.qtfsdd, '未记录发生地点') AS EVENT_PLACE,
    COALESCE(a.sjzt, a.sjzybx, '营养治疗不良事件') AS EVENT_SUBJECT,
    COALESCE(CAST(a.sjlx AS VARCHAR), CAST(a.sjejlx AS VARCHAR), 'NA') AS AE_TYPE_NO,
    COALESCE(CAST(a.sjlx AS VARCHAR), CAST(a.sjejlx AS VARCHAR), '未记录事件类型') AS AE_TYPE_NAME,
    COALESCE(CAST(a.blsjdj AS VARCHAR), CAST(a.hlbsjdj AS VARCHAR), CAST(a.hszsjdj AS VARCHAR), 'NA') AS EVENT_LEVEL_NO,
    COALESCE(CAST(a.blsjdj AS VARCHAR), CAST(a.hlbsjdj AS VARCHAR), CAST(a.hszsjdj AS VARCHAR), '未记录事件等级') AS EVENT_LEVEL_NAME,
    COALESCE(CAST(a.sjyzcd AS VARCHAR), CAST(a.sjyzcdpg AS VARCHAR), 'NA') AS EVENT_SEVERITY_NO,
    COALESCE(CAST(a.sjyzcdpg AS VARCHAR), CAST(a.sjyzcd AS VARCHAR), '未记录严重程度') AS EVENT_SEVERITY_NAME,
    a.sbrid AS RPT_BY_NO,
    a.sbrxm AS RPT_BY_NAME,
    a.sbrksdm AS RPT_BY_DEPT_NO,
    a.sbrks AS RPT_BY_DEPT_NAME,
    CASE WHEN COALESCE(CAST(a.sfwdsr AS VARCHAR), '0') IN ('1','t','true','TRUE') THEN '98175' ELSE '98176' END AS PARTY_BY_FLAG,
    CASE WHEN COALESCE(CAST(a.nmsbbz AS VARCHAR), '0') IN ('1','t','true','TRUE') THEN '98175' ELSE '98176' END AS ANON_RPT_FLAG,
    CASE WHEN COALESCE(CAST(a.zdsbbz AS VARCHAR), '0') IN ('1','t','true','TRUE') THEN '98175' ELSE '98176' END AS PROACT_RPT_FLAG,
    COALESCE(CAST(lt.dsrid AS VARCHAR), CAST(lt.dsrsfdm AS VARCHAR), CAST(a.patid AS VARCHAR), CAST(a.sbrid AS VARCHAR), CAST(a.id AS VARCHAR)) AS PARTY_BY_NO,
    COALESCE(lt.dsrxm, a.brxm, a.sbrxm, '未记录当事人') AS PARTY_BY_NAME,
    COALESCE(lt.dsrzcdm, a.fxrzcdm, a.sbrzcdm, 'NA') AS PARTY_BY_TITLE_NO,
    COALESCE(lt.dsrzc, a.fxrzc, a.sbrzc, '未记录职称') AS PARTY_BY_TITLE_NAME,
    COALESCE(lt.dsrksdm, a.fxrksdm, a.sjfsksdm) AS PARTY_BY_DEPT_NO,
    COALESCE(lt.dsrks, a.fxrksmc, a.sjfsks) AS PARTY_BY_DEPT_NAME,
    CASE WHEN COALESCE(CAST(a.sjfsks AS VARCHAR), '') ~ '(营养)' OR LOWER(COALESCE(CAST(a.sjlx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzt AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzybx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjfsyy AS VARCHAR), '') || ' ' || COALESCE(CAST(a.jgms AS VARCHAR), '')) ~ '(营养)' THEN '98175' ELSE '98176' END AS AE_NTR_CATEGORY_FLAG,
    CASE WHEN LOWER(COALESCE(CAST(a.sjlx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzt AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzybx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjfsyy AS VARCHAR), '') || ' ' || COALESCE(CAST(a.jgms AS VARCHAR), '')) ~ '(肠外|tpn|pn)' THEN '98175' ELSE '98176' END AS PN_AE_SOURCE_FLAG,
    CASE WHEN LOWER(COALESCE(CAST(a.sjlx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzt AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzybx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjfsyy AS VARCHAR), '') || ' ' || COALESCE(CAST(a.jgms AS VARCHAR), '')) ~ '(肠内|en)' THEN '98175' ELSE '98176' END AS EN_AE_SOURCE_FLAG,
    CASE WHEN LOWER(COALESCE(CAST(a.sjlx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzt AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjzybx AS VARCHAR), '') || ' ' || COALESCE(CAST(a.sjfsyy AS VARCHAR), '') || ' ' || COALESCE(CAST(a.jgms AS VARCHAR), '')) ~ '(膳食|饮食)' THEN '98175' ELSE '98176' END AS DN_AE_SOURCE_FLAG,
    COALESCE(CAST(a.status AS VARCHAR), CAST(a.sjzt AS VARCHAR), 'NA') AS CURRENT_STATUS,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(a.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    COALESCE(CASE WHEN COALESCE(a.fsrq, a.sbrq, '') ~ '^\d{4}-\d{2}-\d{2}' THEN CAST(COALESCE(a.fsrq, a.sbrq) AS TIMESTAMP) ELSE a.lake_modified_at END, a.lake_modified_at) AS CREATED_AT,
    COALESCE(a.lake_modified_at, CASE WHEN COALESCE(a.fsrq, a.sbrq, '') ~ '^\d{4}-\d{2}-\d{2}' THEN CAST(COALESCE(a.fsrq, a.sbrq) AS TIMESTAMP) ELSE a.lake_modified_at END) AS MODIFIED_AT,
    'AERS_EVENT' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(a.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ntr_qctag_ae_rpt_main m
INNER JOIN ods_blsj.aers_event a
    ON m.NTR_AE_RPT_ID = CAST(a.id AS VARCHAR)
LEFT JOIN tmp.tmp_ntr_qctag_ae_rpt_00_litigant lt
    ON lt.eventid = CAST(a.id AS VARCHAR)
LEFT JOIN public.value_set gender_vs
    ON a.brxb = gender_vs.value_no
    AND gender_vs.code_system_id = '12535'
    AND gender_vs.is_del = '0'
LEFT JOIN public.value_set enc_type_vs
    ON a.brjzxs = enc_type_vs.value_no
    AND enc_type_vs.code_system_id = '97746'
    AND enc_type_vs.is_del = '0'
WHERE
    COALESCE(a.lake_del_flag, 0) = 0
    AND COALESCE(CAST(a.sjfsks AS VARCHAR), '') ~ '(营养)'
;

CREATE INDEX idx_tmp_ntr_qctag_ae_rpt_01_key
ON tmp.tmp_ntr_qctag_ae_rpt_01_detail
(
    NTR_AE_RPT_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_ae_rpt_99_final;

CREATE TABLE tmp.tmp_ntr_qctag_ae_rpt_99_final
(
    NTR_AE_RPT_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    EVENT_DEPT_ID varchar(64),
    EVENT_DEPT_NO varchar(32),
    EVENT_DEPT_NAME varchar(64),
    EVENT_WARD_ID varchar(64),
    EVENT_WARD_NO varchar(32),
    EVENT_WARD_NAME varchar(64),
    EVENT_AT TIMESTAMP,
    EVENT_PLACE varchar(128),
    EVENT_SUBJECT varchar(256),
    AE_TYPE_NO varchar(64),
    AE_TYPE_NAME varchar(128),
    EVENT_LEVEL_NO varchar(64),
    EVENT_LEVEL_NAME varchar(128),
    EVENT_SEVERITY_NO varchar(64),
    EVENT_SEVERITY_NAME varchar(128),
    RPT_BY_NO varchar(16),
    RPT_BY_NAME varchar(64),
    RPT_BY_DEPT_NO varchar(16),
    RPT_BY_DEPT_NAME varchar(64),
    PARTY_BY_FLAG varchar(8),
    ANON_RPT_FLAG varchar(8),
    PROACT_RPT_FLAG varchar(8),
    PARTY_BY_NO varchar(64),
    PARTY_BY_NAME varchar(64),
    PARTY_BY_TITLE_NO varchar(16),
    PARTY_BY_TITLE_NAME varchar(32),
    PARTY_BY_DEPT_NO varchar(16),
    PARTY_BY_DEPT_NAME varchar(32),
    AE_NTR_CATEGORY_FLAG varchar(8),
    PN_AE_SOURCE_FLAG varchar(8),
    EN_AE_SOURCE_FLAG varchar(8),
    DN_AE_SOURCE_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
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
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ntr_qctag_ae_rpt_99_final
(
    NTR_AE_RPT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    EVENT_DEPT_ID,
    EVENT_DEPT_NO,
    EVENT_DEPT_NAME,
    EVENT_WARD_ID,
    EVENT_WARD_NO,
    EVENT_WARD_NAME,
    EVENT_AT,
    EVENT_PLACE,
    EVENT_SUBJECT,
    AE_TYPE_NO,
    AE_TYPE_NAME,
    EVENT_LEVEL_NO,
    EVENT_LEVEL_NAME,
    EVENT_SEVERITY_NO,
    EVENT_SEVERITY_NAME,
    RPT_BY_NO,
    RPT_BY_NAME,
    RPT_BY_DEPT_NO,
    RPT_BY_DEPT_NAME,
    PARTY_BY_FLAG,
    ANON_RPT_FLAG,
    PROACT_RPT_FLAG,
    PARTY_BY_NO,
    PARTY_BY_NAME,
    PARTY_BY_TITLE_NO,
    PARTY_BY_TITLE_NAME,
    PARTY_BY_DEPT_NO,
    PARTY_BY_DEPT_NAME,
    AE_NTR_CATEGORY_FLAG,
    PN_AE_SOURCE_FLAG,
    EN_AE_SOURCE_FLAG,
    DN_AE_SOURCE_FLAG,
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
    d.NTR_AE_RPT_ID AS NTR_AE_RPT_ID, -- 营养不良事件报告ID
    d.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    d.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    d.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    d.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    d.PERSON_ID AS PERSON_ID, -- 患者ID
    d.FULL_NAME AS FULL_NAME, -- 患者姓名
    d.GENDER_CODE AS GENDER_CODE, -- 性别代码
    d.GENDER_NO AS GENDER_NO, -- 性别编号
    d.GENDER_NAME AS GENDER_NAME, -- 性别名称
    d.EVENT_DEPT_ID AS EVENT_DEPT_ID, -- 事件科室ID
    d.EVENT_DEPT_NO AS EVENT_DEPT_NO, -- 事件科室编号
    d.EVENT_DEPT_NAME AS EVENT_DEPT_NAME, -- 事件科室名称
    d.EVENT_WARD_ID AS EVENT_WARD_ID, -- 事件病区ID
    d.EVENT_WARD_NO AS EVENT_WARD_NO, -- 事件病区编号
    d.EVENT_WARD_NAME AS EVENT_WARD_NAME, -- 事件病区名称
    d.EVENT_AT AS EVENT_AT, -- 事件发生时间
    d.EVENT_PLACE AS EVENT_PLACE, -- 事件发生地点
    d.EVENT_SUBJECT AS EVENT_SUBJECT, -- 事件主题
    d.AE_TYPE_NO AS AE_TYPE_NO, -- 不良事件类型编号
    d.AE_TYPE_NAME AS AE_TYPE_NAME, -- 不良事件类型名称
    d.EVENT_LEVEL_NO AS EVENT_LEVEL_NO, -- 事件等级编号
    d.EVENT_LEVEL_NAME AS EVENT_LEVEL_NAME, -- 事件等级名称
    d.EVENT_SEVERITY_NO AS EVENT_SEVERITY_NO, -- 事件严重程度编号
    d.EVENT_SEVERITY_NAME AS EVENT_SEVERITY_NAME, -- 事件严重程度名称
    d.RPT_BY_NO AS RPT_BY_NO, -- 报告人编号
    d.RPT_BY_NAME AS RPT_BY_NAME, -- 报告人姓名
    d.RPT_BY_DEPT_NO AS RPT_BY_DEPT_NO, -- 报告人科室编号
    d.RPT_BY_DEPT_NAME AS RPT_BY_DEPT_NAME, -- 报告人科室名称
    d.PARTY_BY_FLAG AS PARTY_BY_FLAG, -- 当事人标志，98175=是，98176=否
    d.ANON_RPT_FLAG AS ANON_RPT_FLAG, -- 匿名上报标志，98175=是，98176=否
    d.PROACT_RPT_FLAG AS PROACT_RPT_FLAG, -- 主动上报标志，98175=是，98176=否
    d.PARTY_BY_NO AS PARTY_BY_NO, -- 当事人编号
    d.PARTY_BY_NAME AS PARTY_BY_NAME, -- 当事人姓名
    d.PARTY_BY_TITLE_NO AS PARTY_BY_TITLE_NO, -- 当事人职称编号
    d.PARTY_BY_TITLE_NAME AS PARTY_BY_TITLE_NAME, -- 当事人职称名称
    d.PARTY_BY_DEPT_NO AS PARTY_BY_DEPT_NO, -- 当事人科室编号
    d.PARTY_BY_DEPT_NAME AS PARTY_BY_DEPT_NAME, -- 当事人科室名称
    d.AE_NTR_CATEGORY_FLAG AS AE_NTR_CATEGORY_FLAG, -- 营养治疗不良事件分类标志，98175=是，98176=否
    d.PN_AE_SOURCE_FLAG AS PN_AE_SOURCE_FLAG, -- 肠外营养不良事件来源标志，98175=是，98176=否
    d.EN_AE_SOURCE_FLAG AS EN_AE_SOURCE_FLAG, -- 肠内营养不良事件来源标志，98175=是，98176=否
    d.DN_AE_SOURCE_FLAG AS DN_AE_SOURCE_FLAG, -- 膳食营养不良事件来源标志，98175=是，98176=否
    d.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    d.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    d.SYS_SOID AS SYS_SOID, -- 系统SOID
    d.IS_DEL AS IS_DEL, -- 删除标志
    d.CREATED_AT AS CREATED_AT, -- 创建时间
    d.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    d.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    d.IS_SYNC AS IS_SYNC, -- 同步标志
    d.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    d.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    d.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    d.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ntr_qctag_ae_rpt_01_detail d
;

DELETE FROM public.NTR_QCTAG_AE_RPT t
USING tmp.tmp_ntr_qctag_ae_rpt_99_final f
WHERE
    t.NTR_AE_RPT_ID = f.NTR_AE_RPT_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.NTR_QCTAG_AE_RPT
(
    NTR_AE_RPT_ID, -- 营养不良事件报告ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    EVENT_DEPT_ID, -- 事件科室ID
    EVENT_DEPT_NO, -- 事件科室编号
    EVENT_DEPT_NAME, -- 事件科室名称
    EVENT_WARD_ID, -- 事件病区ID
    EVENT_WARD_NO, -- 事件病区编号
    EVENT_WARD_NAME, -- 事件病区名称
    EVENT_AT, -- 事件发生时间
    EVENT_PLACE, -- 事件发生地点
    EVENT_SUBJECT, -- 事件主题
    AE_TYPE_NO, -- 不良事件类型编号
    AE_TYPE_NAME, -- 不良事件类型名称
    EVENT_LEVEL_NO, -- 事件等级编号
    EVENT_LEVEL_NAME, -- 事件等级名称
    EVENT_SEVERITY_NO, -- 事件严重程度编号
    EVENT_SEVERITY_NAME, -- 事件严重程度名称
    RPT_BY_NO, -- 报告人编号
    RPT_BY_NAME, -- 报告人姓名
    RPT_BY_DEPT_NO, -- 报告人科室编号
    RPT_BY_DEPT_NAME, -- 报告人科室名称
    PARTY_BY_FLAG, -- 当事人标志，98175=是，98176=否
    ANON_RPT_FLAG, -- 匿名上报标志，98175=是，98176=否
    PROACT_RPT_FLAG, -- 主动上报标志，98175=是，98176=否
    PARTY_BY_NO, -- 当事人编号
    PARTY_BY_NAME, -- 当事人姓名
    PARTY_BY_TITLE_NO, -- 当事人职称编号
    PARTY_BY_TITLE_NAME, -- 当事人职称名称
    PARTY_BY_DEPT_NO, -- 当事人科室编号
    PARTY_BY_DEPT_NAME, -- 当事人科室名称
    AE_NTR_CATEGORY_FLAG, -- 营养治疗不良事件分类标志，98175=是，98176=否
    PN_AE_SOURCE_FLAG, -- 肠外营养不良事件来源标志，98175=是，98176=否
    EN_AE_SOURCE_FLAG, -- 肠内营养不良事件来源标志，98175=是，98176=否
    DN_AE_SOURCE_FLAG, -- 膳食营养不良事件来源标志，98175=是，98176=否
    CURRENT_STATUS, -- 当前状态
    HOSP_SCOPE_SOID, -- 医院范围SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.NTR_AE_RPT_ID AS NTR_AE_RPT_ID, -- 营养不良事件报告ID
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编号
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.EVENT_DEPT_ID AS EVENT_DEPT_ID, -- 事件科室ID
    f.EVENT_DEPT_NO AS EVENT_DEPT_NO, -- 事件科室编号
    f.EVENT_DEPT_NAME AS EVENT_DEPT_NAME, -- 事件科室名称
    f.EVENT_WARD_ID AS EVENT_WARD_ID, -- 事件病区ID
    f.EVENT_WARD_NO AS EVENT_WARD_NO, -- 事件病区编号
    f.EVENT_WARD_NAME AS EVENT_WARD_NAME, -- 事件病区名称
    f.EVENT_AT AS EVENT_AT, -- 事件发生时间
    f.EVENT_PLACE AS EVENT_PLACE, -- 事件发生地点
    f.EVENT_SUBJECT AS EVENT_SUBJECT, -- 事件主题
    f.AE_TYPE_NO AS AE_TYPE_NO, -- 不良事件类型编号
    f.AE_TYPE_NAME AS AE_TYPE_NAME, -- 不良事件类型名称
    f.EVENT_LEVEL_NO AS EVENT_LEVEL_NO, -- 事件等级编号
    f.EVENT_LEVEL_NAME AS EVENT_LEVEL_NAME, -- 事件等级名称
    f.EVENT_SEVERITY_NO AS EVENT_SEVERITY_NO, -- 事件严重程度编号
    f.EVENT_SEVERITY_NAME AS EVENT_SEVERITY_NAME, -- 事件严重程度名称
    f.RPT_BY_NO AS RPT_BY_NO, -- 报告人编号
    f.RPT_BY_NAME AS RPT_BY_NAME, -- 报告人姓名
    f.RPT_BY_DEPT_NO AS RPT_BY_DEPT_NO, -- 报告人科室编号
    f.RPT_BY_DEPT_NAME AS RPT_BY_DEPT_NAME, -- 报告人科室名称
    f.PARTY_BY_FLAG AS PARTY_BY_FLAG, -- 当事人标志，98175=是，98176=否
    f.ANON_RPT_FLAG AS ANON_RPT_FLAG, -- 匿名上报标志，98175=是，98176=否
    f.PROACT_RPT_FLAG AS PROACT_RPT_FLAG, -- 主动上报标志，98175=是，98176=否
    f.PARTY_BY_NO AS PARTY_BY_NO, -- 当事人编号
    f.PARTY_BY_NAME AS PARTY_BY_NAME, -- 当事人姓名
    f.PARTY_BY_TITLE_NO AS PARTY_BY_TITLE_NO, -- 当事人职称编号
    f.PARTY_BY_TITLE_NAME AS PARTY_BY_TITLE_NAME, -- 当事人职称名称
    f.PARTY_BY_DEPT_NO AS PARTY_BY_DEPT_NO, -- 当事人科室编号
    f.PARTY_BY_DEPT_NAME AS PARTY_BY_DEPT_NAME, -- 当事人科室名称
    f.AE_NTR_CATEGORY_FLAG AS AE_NTR_CATEGORY_FLAG, -- 营养治疗不良事件分类标志，98175=是，98176=否
    f.PN_AE_SOURCE_FLAG AS PN_AE_SOURCE_FLAG, -- 肠外营养不良事件来源标志，98175=是，98176=否
    f.EN_AE_SOURCE_FLAG AS EN_AE_SOURCE_FLAG, -- 肠内营养不良事件来源标志，98175=是，98176=否
    f.DN_AE_SOURCE_FLAG AS DN_AE_SOURCE_FLAG, -- 膳食营养不良事件来源标志，98175=是，98176=否
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ntr_qctag_ae_rpt_99_final f
;

