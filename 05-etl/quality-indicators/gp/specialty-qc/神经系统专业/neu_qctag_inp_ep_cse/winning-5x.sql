-- ============================================================

-- NEU_QCTAG_INP_EP_CSE 神经系统专业 5X HDW 抽取脚本

-- 目标表: public.NEU_QCTAG_INP_EP_CSE

-- 源库: HOSPITAL_HDW_GA2604 ods_* 5X业务源表

-- 目标库: HOSPITAL_HDW_GA2604 public

-- 规则: 主临时表捕获参与ODS表lake_modified_at增量；flag字段按98175=是、98176=否输出；不使用通配字段和公共表表达式；不使用BA_*病案表。

-- ============================================================



DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_main
(
    ENCOUNTER_ID_SRC numeric(9,0),
    PERSON_ID_SRC numeric(9,0),
    HOSP_NO varchar(64),
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_main
(
    ENCOUNTER_ID_SRC,
    PERSON_ID_SRC,
    HOSP_NO,
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
WHERE
    c.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_his.zy_brzdqk d ON c.syxh = d.syxh
WHERE
    d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_his.ss_ssdjk s ON c.syxh = s.syxh
WHERE
    s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_his.bq_cqyzk o ON c.syxh = o.syxh
WHERE
    o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_his.bq_lsyzk o ON c.syxh = o.syxh
WHERE
    o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_cis.emr_qtbljlk q ON c.syxh = q.syxh
WHERE
    q.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_cis.emr_blwjjgnrk e ON c.syxh = e.syxh
WHERE
    e.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_wn_lis.lis_list l ON c.blh = l.hospno
WHERE
    l.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_wn_lis.lis_list l ON c.blh = l.hospno
INNER JOIN ods_wn_lis.lis_result r ON l.applyno = r.applyno
WHERE
    r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_wn_ris.ris_list l ON c.blh = l.hospno
WHERE
    l.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_wn_ris.ris_list l ON c.blh = l.hospno
INNER JOIN ods_wn_ris.ris_result r ON l.applyno = r.applyno
WHERE
    r.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_sf.p_visit_plan_patient pp ON c.patid = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE
    pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_sf.p_visit_plan_patient pp ON c.patid = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE
    vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    c.syxh AS ENCOUNTER_ID_SRC,
    c.patid AS PERSON_ID_SRC,
    c.blh AS HOSP_NO,
    CAST(c.syxh AS varchar) AS ENCOUNTER_ID,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS5X' AS SYS_SOID
FROM ods_cis.cpoe_brsyk c
INNER JOIN ods_sf.p_visit_plan_patient pp ON c.patid = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE
    sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_main_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_main (ENCOUNTER_ID_SRC, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_01_base
(
    ENCOUNTER_ID_SRC numeric(9,0),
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
    RECORD_AT timestamp,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    CURRENT_STATUS varchar(64),
    IN_HOSP_DEATH integer,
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_01_base
(
    ENCOUNTER_ID_SRC,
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
    RECORD_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    CURRENT_STATUS,
    IN_HOSP_DEATH,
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
    m.ENCOUNTER_ID_SRC,
    m.ENCOUNTER_ID,
    '145235' AS ENCOUNTER_TYPE_CODE,
    '4' AS ENCOUNTER_TYPE_NO,
    '住院' AS ENCOUNTER_TYPE_NAME,
    CAST(c.patid AS varchar) AS PERSON_ID,
    c.hzxm AS FULL_NAME,
    CASE WHEN BTRIM(c.birth) ~ '^[0-9]{8}$' THEN TO_DATE(BTRIM(c.birth), 'YYYYMMDD') WHEN BTRIM(c.birth) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN LEFT(BTRIM(c.birth), 10)::date END AS BIRTH_DATE,
    CAST(c.sex AS varchar) AS GENDER_CODE,
    CAST(c.sex AS varchar) AS GENDER_NO,
    CASE BTRIM(c.sex) WHEN '1' THEN '男' WHEN '2' THEN '女' ELSE BTRIM(c.sex) END AS GENDER_NAME,
    c.lake_modified_at AS RECORD_AT,
    BTRIM(c.ksdm) AS DEPT_ID,
    BTRIM(c.ksdm) AS DEPT_NO,
    c.ksmc AS DEPT_NAME,
    CASE WHEN BTRIM(c.rqrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(c.rqrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(c.rqrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(c.rqrq), 'YYYYMMDD') WHEN BTRIM(c.rqrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(c.rqrq)::timestamp END AS ADMIT_AT,
    CASE WHEN BTRIM(c.cyrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(c.cyrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(c.cyrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(c.cyrq), 'YYYYMMDD') WHEN BTRIM(c.cyrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(c.cyrq)::timestamp END AS DISCHARGE_AT,
    CAST(c.brzt AS varchar) AS CURRENT_STATUS,
    CASE WHEN BTRIM(COALESCE(c.cyfs, '')) = '5' OR BTRIM(COALESCE(c.cyqk, '')) = '5' THEN 1 ELSE 0 END AS IN_HOSP_DEATH,
    CAST(m.HOSPITAL_SOID AS varchar) AS HOSPITAL_AREA_ID,
    CAST(m.HOSPITAL_SOID AS varchar) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(c.lake_del_flag, 0) AS smallint) AS IS_DEL,
    c.lake_modified_at AS CREATED_AT,
    c.lake_modified_at AS MODIFIED_AT,
    'HIS5X' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(c.lake_modified_at AS varchar) AS SOURCE_TABLE_CREATED_AT,
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_cis.cpoe_brsyk c ON m.ENCOUNTER_ID_SRC = c.syxh
WHERE COALESCE(c.lake_del_flag, 0) = 0
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_01_base_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_01_base (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_02_dx;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_02_dx
(
    ENCOUNTER_ID_SRC numeric(9,0),
    DIAGNOSIS_NO varchar(128),
    DIAGNOSIS_NAME varchar(256),
    DIAGNOSED_AT timestamp,
    HAS_CI integer,
    HAS_EP integer,
    HAS_CSE integer,
    HAS_PD integer,
    HAS_AF integer,
    HAS_HTN integer,
    HAS_DM integer,
    HAS_ETIOLOGY integer,
    HAS_STROKE integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_02_dx
(
    ENCOUNTER_ID_SRC,
    DIAGNOSIS_NO,
    DIAGNOSIS_NAME,
    DIAGNOSED_AT,
    HAS_CI,
    HAS_EP,
    HAS_CSE,
    HAS_PD,
    HAS_AF,
    HAS_HTN,
    HAS_DM,
    HAS_ETIOLOGY,
    HAS_STROKE
)
SELECT
    m.ENCOUNTER_ID_SRC,
    (ARRAY_AGG(d.zddm ORDER BY d.zdlx, d.zdlb, d.zdrq, d.zddm))[1] AS DIAGNOSIS_NO,
    (ARRAY_AGG(d.zdmc ORDER BY d.zdlx, d.zdlb, d.zdrq, d.zddm))[1] AS DIAGNOSIS_NAME,
    MIN(CASE WHEN BTRIM(d.zdrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(d.zdrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(d.zdrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(d.zdrq), 'YYYYMMDD') WHEN BTRIM(d.zdrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(d.zdrq)::timestamp END) AS DIAGNOSED_AT,
    MAX(CASE WHEN d.zdlx = 0 AND (d.zddm LIKE 'I63%' OR d.zdmc LIKE '%脑梗死%') THEN 1 ELSE 0 END) AS HAS_CI,
    MAX(CASE WHEN d.zdlx = 0 AND (d.zddm LIKE 'G40%' OR d.zdmc LIKE '%癫痫%') THEN 1 ELSE 0 END) AS HAS_EP,
    MAX(CASE WHEN d.zdlx = 0 AND (d.zddm LIKE 'G41%' OR d.zdmc LIKE '%癫痫持续状态%') THEN 1 ELSE 0 END) AS HAS_CSE,
    MAX(CASE WHEN d.zdlx = 0 AND (d.zddm LIKE 'G20%' OR d.zdmc LIKE '%帕金森病%') THEN 1 ELSE 0 END) AS HAS_PD,
    MAX(CASE WHEN d.zddm LIKE 'I48%' OR d.zdmc ~ '(房颤|心房颤动)' THEN 1 ELSE 0 END) AS HAS_AF,
    MAX(CASE WHEN d.zddm ~ '^I(10|11|12|13|15)' OR d.zdmc LIKE '%高血压%' THEN 1 ELSE 0 END) AS HAS_HTN,
    MAX(CASE WHEN d.zddm ~ '^E1[0-4]' OR d.zdmc LIKE '%糖尿病%' THEN 1 ELSE 0 END) AS HAS_DM,
    MAX(CASE WHEN d.zdmc ~ '(感染|脑血管病|肿瘤|中毒|代谢紊乱)' THEN 1 ELSE 0 END) AS HAS_ETIOLOGY,
    MAX(CASE WHEN d.zddm ~ '^I6[0-9]' OR d.zdmc ~ '(脑卒中|脑梗死|脑出血)' THEN 1 ELSE 0 END) AS HAS_STROKE
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_his.zy_brzdqk d ON m.ENCOUNTER_ID_SRC = d.syxh
WHERE COALESCE(d.lake_del_flag, 0) = 0
GROUP BY m.ENCOUNTER_ID_SRC
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_02_dx_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_02_dx (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_03_surg;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_03_surg
(
    ENCOUNTER_ID_SRC numeric(9,0),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURG_TYPE_CODE varchar(64),
    SURG_TYPE_NO varchar(64),
    SURG_TYPE_NAME varchar(128),
    PUNCTURE_SITE varchar(128),
    ANGIO_PHASE_DESC varchar(512),
    HAS_DSA integer,
    HAS_CAS integer,
    HAS_ENDOVASCULAR integer,
    HAS_RECANALIZATION integer,
    HAS_EP_SURGERY integer,
    HAS_ELECTIVE_SURGERY integer,
    HAS_DBS integer,
    HAS_COMPLICATION integer,
    HAS_POST_COMPLICATION integer,
    HAS_PROTECTOR integer,
    HAS_NEW_EMBOLISM integer,
    HAS_SICH integer,
    FIRST_PUNCTURE_AT timestamp,
    FIRST_REPERFUSION_AT timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_03_surg
(
    ENCOUNTER_ID_SRC,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURG_TYPE_CODE,
    SURG_TYPE_NO,
    SURG_TYPE_NAME,
    PUNCTURE_SITE,
    ANGIO_PHASE_DESC,
    HAS_DSA,
    HAS_CAS,
    HAS_ENDOVASCULAR,
    HAS_RECANALIZATION,
    HAS_EP_SURGERY,
    HAS_ELECTIVE_SURGERY,
    HAS_DBS,
    HAS_COMPLICATION,
    HAS_POST_COMPLICATION,
    HAS_PROTECTOR,
    HAS_NEW_EMBOLISM,
    HAS_SICH,
    FIRST_PUNCTURE_AT,
    FIRST_REPERFUSION_AT
)
SELECT
    m.ENCOUNTER_ID_SRC,
    MIN(CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END) AS SURG_START_AT,
    MIN(CASE WHEN BTRIM(s.jssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.jssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.jssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.jssj), 'YYYYMMDD') WHEN BTRIM(s.jssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.jssj)::timestamp END) AS SURG_END_AT,
    (ARRAY_AGG(CAST(s.xh AS varchar) ORDER BY CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END, s.xh))[1] AS SURG_OPRT_CODE,
    (ARRAY_AGG(COALESCE(s.ssdm, CAST(s.xh AS varchar)) ORDER BY CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END, s.xh))[1] AS SURG_OPRT_NO,
    (ARRAY_AGG(COALESCE(s.ssmc, s.xssmc) ORDER BY CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END, s.xh))[1] AS SURG_OPRT_NAME,
    (ARRAY_AGG(CAST(s.sslb AS varchar) ORDER BY CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END, s.xh))[1] AS SURG_TYPE_CODE,
    (ARRAY_AGG(CAST(s.sslb AS varchar) ORDER BY CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END, s.xh))[1] AS SURG_TYPE_NO,
    (ARRAY_AGG(COALESCE(s.qkdj, CAST(s.sslb AS varchar)) ORDER BY CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END, s.xh))[1] AS SURG_TYPE_NAME,
    MAX(SUBSTRING(COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') FROM '(桡动脉|股动脉|肱动脉|颈动脉)')) AS PUNCTURE_SITE,
    MAX(COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '')) AS ANGIO_PHASE_DESC,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~* '(DSA|脑血管造影|全脑血管造影)' THEN 1 ELSE 0 END) AS HAS_DSA,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~* '(CAS|颈动脉.*(支架|置入))' THEN 1 ELSE 0 END) AS HAS_CAS,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(动脉溶栓|取栓|抽吸|球囊扩张|血管内治疗|支架)' THEN 1 ELSE 0 END) AS HAS_ENDOVASCULAR,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(成功再通|再灌注|取栓)' THEN 1 ELSE 0 END) AS HAS_RECANALIZATION,
    MAX(CASE WHEN s.ssdm LIKE '01.5%' OR COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(癫痫手术|致痫灶|病灶切除)' THEN 1 ELSE 0 END) AS HAS_EP_SURGERY,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') LIKE '%择期%' THEN 1 ELSE 0 END) AS HAS_ELECTIVE_SURGERY,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~* '(DBS|脑深部电刺激)' THEN 1 ELSE 0 END) AS HAS_DBS,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(术中并发症|血管穿孔|夹层|血肿|感染)' THEN 1 ELSE 0 END) AS HAS_COMPLICATION,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(术后并发症|术后出血|术后感染|术后血肿)' THEN 1 ELSE 0 END) AS HAS_POST_COMPLICATION,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(保护装置|脑保护)' THEN 1 ELSE 0 END) AS HAS_PROTECTOR,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(新发部位栓塞|新发栓塞)' THEN 1 ELSE 0 END) AS HAS_NEW_EMBOLISM,
    MAX(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(症状性颅内出血|sICH)' THEN 1 ELSE 0 END) AS HAS_SICH,
    MIN(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(穿刺|取栓|血管内治疗)' THEN CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END END) AS FIRST_PUNCTURE_AT,
    MIN(CASE WHEN COALESCE(s.ssmc, '') || ' ' || COALESCE(s.xssmc, '') || ' ' || COALESCE(s.memo, '') ~ '(成功再通|再灌注|取栓)' THEN COALESCE(CASE WHEN BTRIM(s.jssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.jssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.jssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.jssj), 'YYYYMMDD') WHEN BTRIM(s.jssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.jssj)::timestamp END, CASE WHEN BTRIM(s.kssj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(s.kssj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(s.kssj), 'YYYYMMDD') WHEN BTRIM(s.kssj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(s.kssj)::timestamp END) END) AS FIRST_REPERFUSION_AT
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_his.ss_ssdjk s ON m.ENCOUNTER_ID_SRC = s.syxh
WHERE COALESCE(s.lake_del_flag, 0) = 0
GROUP BY m.ENCOUNTER_ID_SRC
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_03_surg_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_03_surg (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order_detail;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order_detail
(
    ENCOUNTER_ID_SRC numeric(9,0),
    ORDER_AT timestamp,
    EXECUTE_AT timestamp,
    STOP_AT timestamp,
    ORDER_TEXT text
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order_detail
(
    ENCOUNTER_ID_SRC,
    ORDER_AT,
    EXECUTE_AT,
    STOP_AT,
    ORDER_TEXT
)
SELECT
    m.ENCOUNTER_ID_SRC,
    COALESCE(CASE WHEN BTRIM(o.ksrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.ksrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.ksrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.ksrq), 'YYYYMMDD') WHEN BTRIM(o.ksrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.ksrq)::timestamp END, CASE WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDD') WHEN BTRIM(o.zxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.zxrq)::timestamp END, o.lake_modified_at) AS ORDER_AT,
    CASE WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDD') WHEN BTRIM(o.zxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.zxrq)::timestamp END AS EXECUTE_AT,
    CASE WHEN BTRIM(o.tzrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.tzrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.tzrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.tzrq), 'YYYYMMDD') WHEN BTRIM(o.tzrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.tzrq)::timestamp END AS STOP_AT,
    COALESCE(o.yznr, '') || ' ' || COALESCE(o.ypmc, '') || ' ' || COALESCE(o.ssxmdm, '') AS ORDER_TEXT
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_his.bq_cqyzk o ON m.ENCOUNTER_ID_SRC = o.syxh
WHERE COALESCE(o.lake_del_flag, 0) = 0
;

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order_detail
(
    ENCOUNTER_ID_SRC,
    ORDER_AT,
    EXECUTE_AT,
    STOP_AT,
    ORDER_TEXT
)
SELECT
    m.ENCOUNTER_ID_SRC,
    COALESCE(CASE WHEN BTRIM(o.ksrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.ksrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.ksrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.ksrq), 'YYYYMMDD') WHEN BTRIM(o.ksrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.ksrq)::timestamp END, CASE WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDD') WHEN BTRIM(o.zxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.zxrq)::timestamp END, o.lake_modified_at) AS ORDER_AT,
    CASE WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.zxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.zxrq), 'YYYYMMDD') WHEN BTRIM(o.zxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.zxrq)::timestamp END AS EXECUTE_AT,
    CASE WHEN BTRIM(o.tzrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(o.tzrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(o.tzrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(o.tzrq), 'YYYYMMDD') WHEN BTRIM(o.tzrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(o.tzrq)::timestamp END AS STOP_AT,
    COALESCE(o.yznr, '') || ' ' || COALESCE(o.ypmc, '') || ' ' || COALESCE(o.ssxmdm, '') AS ORDER_TEXT
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_his.bq_lsyzk o ON m.ENCOUNTER_ID_SRC = o.syxh
WHERE COALESCE(o.lake_del_flag, 0) = 0
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_04_order_detail_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order_detail (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order
(
    ENCOUNTER_ID_SRC numeric(9,0),
    FIRST_THROMBOLYSIS_AT timestamp,
    FIRST_ANTIPLATELET_AT timestamp,
    FIRST_DVT_PREVENTION_AT timestamp,
    HAS_THROMBOLYSIS integer,
    HAS_ANTIPLATELET integer,
    HAS_DAPT integer,
    HAS_STATIN integer,
    HAS_ANTIHYPERTENSIVE integer,
    HAS_DIABETES_DRUG integer,
    HAS_ANTICOAGULANT integer,
    HAS_ANTIEPILEPTIC integer,
    HAS_ANESTHETIC integer,
    HAS_LEVODOPA integer,
    HAS_EEG integer,
    HAS_CSF integer,
    HAS_INTUBATION_OR_MV integer,
    HAS_REHAB integer,
    HAS_SWALLOW integer,
    HAS_VASCULAR_ASSESSMENT integer,
    HAS_DVT_PREVENTION integer,
    HAS_CONTRAST integer,
    HAS_NONIONIC_CONTRAST integer,
    HAS_NEURO_IMAGE integer,
    HAS_LAB integer,
    HAS_PATHOLOGY integer,
    HAS_DISCHARGE_ANTIPLATELET integer,
    HAS_DISCHARGE_STATIN integer,
    HAS_DISCHARGE_ANTICOAGULANT integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order
(
    ENCOUNTER_ID_SRC,
    FIRST_THROMBOLYSIS_AT,
    FIRST_ANTIPLATELET_AT,
    FIRST_DVT_PREVENTION_AT,
    HAS_THROMBOLYSIS,
    HAS_ANTIPLATELET,
    HAS_DAPT,
    HAS_STATIN,
    HAS_ANTIHYPERTENSIVE,
    HAS_DIABETES_DRUG,
    HAS_ANTICOAGULANT,
    HAS_ANTIEPILEPTIC,
    HAS_ANESTHETIC,
    HAS_LEVODOPA,
    HAS_EEG,
    HAS_CSF,
    HAS_INTUBATION_OR_MV,
    HAS_REHAB,
    HAS_SWALLOW,
    HAS_VASCULAR_ASSESSMENT,
    HAS_DVT_PREVENTION,
    HAS_CONTRAST,
    HAS_NONIONIC_CONTRAST,
    HAS_NEURO_IMAGE,
    HAS_LAB,
    HAS_PATHOLOGY,
    HAS_DISCHARGE_ANTIPLATELET,
    HAS_DISCHARGE_STATIN,
    HAS_DISCHARGE_ANTICOAGULANT
)
SELECT
    m.ENCOUNTER_ID_SRC,
    MIN(CASE WHEN d.ORDER_TEXT ~ '(阿替普酶|尿激酶|替奈普酶|静脉溶栓)' THEN d.ORDER_AT END) AS FIRST_THROMBOLYSIS_AT,
    MIN(CASE WHEN d.ORDER_TEXT ~ '(阿司匹林|氯吡格雷|替格瑞洛|抗血小板)' THEN d.ORDER_AT END) AS FIRST_ANTIPLATELET_AT,
    MIN(CASE WHEN d.ORDER_TEXT ~ '(DVT|深静脉血栓|气压治疗|间歇充气)' THEN d.ORDER_AT END) AS FIRST_DVT_PREVENTION_AT,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(阿替普酶|尿激酶|替奈普酶|静脉溶栓)' THEN 1 ELSE 0 END) AS HAS_THROMBOLYSIS,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(阿司匹林|氯吡格雷|替格瑞洛|抗血小板)' THEN 1 ELSE 0 END) AS HAS_ANTIPLATELET,
    CASE WHEN MAX(CASE WHEN d.ORDER_TEXT LIKE '%阿司匹林%' THEN 1 ELSE 0 END) = 1
          AND MAX(CASE WHEN d.ORDER_TEXT ~ '(氯吡格雷|替格瑞洛)' THEN 1 ELSE 0 END) = 1 THEN 1 ELSE 0 END AS HAS_DAPT,
    MAX(CASE WHEN d.ORDER_TEXT LIKE '%他汀%' THEN 1 ELSE 0 END) AS HAS_STATIN,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(降压|硝苯地平|氨氯地平|缬沙坦|厄贝沙坦)' THEN 1 ELSE 0 END) AS HAS_ANTIHYPERTENSIVE,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(胰岛素|二甲双胍|降糖)' THEN 1 ELSE 0 END) AS HAS_DIABETES_DRUG,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(华法林|利伐沙班|达比加群|阿哌沙班|抗凝)' THEN 1 ELSE 0 END) AS HAS_ANTICOAGULANT,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(抗癫痫|卡马西平|丙戊酸|左乙拉西坦|拉莫三嗪)' THEN 1 ELSE 0 END) AS HAS_ANTIEPILEPTIC,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(丙泊酚|咪达唑仑)' THEN 1 ELSE 0 END) AS HAS_ANESTHETIC,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(左旋多巴|多巴丝肼|普拉克索|吡贝地尔)' THEN 1 ELSE 0 END) AS HAS_LEVODOPA,
    MAX(CASE WHEN d.ORDER_TEXT ~* '(脑电图|EEG)' THEN 1 ELSE 0 END) AS HAS_EEG,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(脑脊液|腰穿)' THEN 1 ELSE 0 END) AS HAS_CSF,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(气管插管|机械通气|呼吸机)' THEN 1 ELSE 0 END) AS HAS_INTUBATION_OR_MV,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(康复|步行训练|运动治疗)' THEN 1 ELSE 0 END) AS HAS_REHAB,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(吞咽功能评估|吞咽筛查)' THEN 1 ELSE 0 END) AS HAS_SWALLOW,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(颈动脉超声|CTA|MRA|脑血管成像|血管评估)' THEN 1 ELSE 0 END) AS HAS_VASCULAR_ASSESSMENT,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(DVT|深静脉血栓|气压治疗|间歇充气)' THEN 1 ELSE 0 END) AS HAS_DVT_PREVENTION,
    MAX(CASE WHEN d.ORDER_TEXT LIKE '%造影剂%' THEN 1 ELSE 0 END) AS HAS_CONTRAST,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(非离子|碘海醇|碘普罗胺|碘克沙醇)' THEN 1 ELSE 0 END) AS HAS_NONIONIC_CONTRAST,
    MAX(CASE WHEN d.ORDER_TEXT ~* '(头颅CT|颅脑CT|头颅MRI|磁共振|脑血管成像)' THEN 1 ELSE 0 END) AS HAS_NEURO_IMAGE,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(检验|血常规|凝血|生化)' THEN 1 ELSE 0 END) AS HAS_LAB,
    MAX(CASE WHEN d.ORDER_TEXT LIKE '%病理%' THEN 1 ELSE 0 END) AS HAS_PATHOLOGY,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(出院带药|出院医嘱)' AND d.ORDER_TEXT ~ '(阿司匹林|氯吡格雷|替格瑞洛|抗血小板)' THEN 1 ELSE 0 END) AS HAS_DISCHARGE_ANTIPLATELET,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(出院带药|出院医嘱)' AND d.ORDER_TEXT LIKE '%他汀%' THEN 1 ELSE 0 END) AS HAS_DISCHARGE_STATIN,
    MAX(CASE WHEN d.ORDER_TEXT ~ '(出院带药|出院医嘱)' AND d.ORDER_TEXT ~ '(华法林|利伐沙班|达比加群|阿哌沙班|抗凝)' THEN 1 ELSE 0 END) AS HAS_DISCHARGE_ANTICOAGULANT
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order_detail d ON m.ENCOUNTER_ID_SRC = d.ENCOUNTER_ID_SRC
GROUP BY m.ENCOUNTER_ID_SRC
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_04_order_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_05_emr;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_05_emr
(
    ENCOUNTER_ID_SRC numeric(9,0),
    HAS_SEIZURE_FREQUENCY integer,
    HAS_ADVERSE_REACTION integer,
    HAS_DEPRESSION_SCREEN integer,
    HAS_ANXIETY_SCREEN integer,
    HAS_PREGNANCY_EDUCATION integer,
    HAS_REHAB integer,
    HAS_SWALLOW integer,
    HAS_UNABLE_WALK integer,
    HAS_NONDISABLING integer,
    HAS_REFRACTORY integer,
    HAS_INTUBATION_OR_MV integer,
    HAS_COMPLICATION integer,
    HAS_POST_COMPLICATION integer,
    HAS_NEW_EMBOLISM integer,
    HAS_SICH integer,
    HAS_ASYMPTOMATIC integer,
    HAS_SYMPTOMATIC integer,
    HAS_SURGICAL_INDICATION integer,
    HAS_STANDARD_PD_DX integer,
    HAS_LEVODOPA_TEST integer,
    HAS_MOVEMENT_SCREEN integer,
    HAS_MOVEMENT_COMPLICATION integer,
    HAS_POSTURAL_HYPOTENSION integer,
    HAS_DBS_ASSESSMENT integer,
    HAS_PATHOLOGY integer,
    ONSET_AT timestamp,
    EM_VISIT_AT timestamp,
    SEIZURE_ONSET_AT timestamp,
    SEIZURE_CONTROL_AT timestamp,
    EP_DIAG_CONFIRM_AT timestamp,
    NIHSS_SCORE numeric(9,2),
    MRS_PRE_SCORE numeric(9,2),
    MRS_90D_SCORE numeric(9,2),
    STENOSIS_RATE numeric(9,2),
    MTICI_GRADE varchar(32),
    HOEHN_YAHR_STAGE varchar(64),
    UPDRS_SCORE numeric(9,2),
    MMSE_SCORE numeric(9,2),
    MOCA_SCORE numeric(9,2)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_05_emr
(
    ENCOUNTER_ID_SRC,
    HAS_SEIZURE_FREQUENCY,
    HAS_ADVERSE_REACTION,
    HAS_DEPRESSION_SCREEN,
    HAS_ANXIETY_SCREEN,
    HAS_PREGNANCY_EDUCATION,
    HAS_REHAB,
    HAS_SWALLOW,
    HAS_UNABLE_WALK,
    HAS_NONDISABLING,
    HAS_REFRACTORY,
    HAS_INTUBATION_OR_MV,
    HAS_COMPLICATION,
    HAS_POST_COMPLICATION,
    HAS_NEW_EMBOLISM,
    HAS_SICH,
    HAS_ASYMPTOMATIC,
    HAS_SYMPTOMATIC,
    HAS_SURGICAL_INDICATION,
    HAS_STANDARD_PD_DX,
    HAS_LEVODOPA_TEST,
    HAS_MOVEMENT_SCREEN,
    HAS_MOVEMENT_COMPLICATION,
    HAS_POSTURAL_HYPOTENSION,
    HAS_DBS_ASSESSMENT,
    HAS_PATHOLOGY,
    ONSET_AT,
    EM_VISIT_AT,
    SEIZURE_ONSET_AT,
    SEIZURE_CONTROL_AT,
    EP_DIAG_CONFIRM_AT,
    NIHSS_SCORE,
    MRS_PRE_SCORE,
    MRS_90D_SCORE,
    STENOSIS_RATE,
    MTICI_GRADE,
    HOEHN_YAHR_STAGE,
    UPDRS_SCORE,
    MMSE_SCORE,
    MOCA_SCORE
)
SELECT
    m.ENCOUNTER_ID_SRC,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') LIKE '%发作频率%' THEN 1 ELSE 0 END) AS HAS_SEIZURE_FREQUENCY,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(抗癫痫药物.*严重不良反应|药物严重不良反应)' THEN 1 ELSE 0 END) AS HAS_ADVERSE_REACTION,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(抑郁.*筛查|PHQ-9|汉密尔顿抑郁)' THEN 1 ELSE 0 END) AS HAS_DEPRESSION_SCREEN,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(焦虑.*筛查|GAD-7|汉密尔顿焦虑)' THEN 1 ELSE 0 END) AS HAS_ANXIETY_SCREEN,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(妊娠宣教|避孕.*咨询|妊娠.*咨询)' THEN 1 ELSE 0 END) AS HAS_PREGNANCY_EDUCATION,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(康复评估|康复治疗|步行训练)' THEN 1 ELSE 0 END) AS HAS_REHAB,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(吞咽功能评估|吞咽筛查)' THEN 1 ELSE 0 END) AS HAS_SWALLOW,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(不能独立行走|无法独立行走|卧床)' THEN 1 ELSE 0 END) AS HAS_UNABLE_WALK,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(非致残性脑梗死|非致残性缺血性脑卒中)' THEN 1 ELSE 0 END) AS HAS_NONDISABLING,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(难治性惊厥性癫痫持续状态|一线.*二线.*无效)' THEN 1 ELSE 0 END) AS HAS_REFRACTORY,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(气管插管|机械通气|呼吸机)' THEN 1 ELSE 0 END) AS HAS_INTUBATION_OR_MV,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(并发症|血管穿孔|夹层|血肿|感染)' THEN 1 ELSE 0 END) AS HAS_COMPLICATION,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(术后并发症|术后出血|术后感染|术后血肿)' THEN 1 ELSE 0 END) AS HAS_POST_COMPLICATION,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(新发部位栓塞|新发栓塞)' THEN 1 ELSE 0 END) AS HAS_NEW_EMBOLISM,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~* '(症状性颅内出血|sICH)' THEN 1 ELSE 0 END) AS HAS_SICH,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') LIKE '%无症状%' THEN 1 ELSE 0 END) AS HAS_ASYMPTOMATIC,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(症状性颈动脉狭窄|一过性脑缺血|脑卒中)' THEN 1 ELSE 0 END) AS HAS_SYMPTOMATIC,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(手术指征|支架置入指征)' THEN 1 ELSE 0 END) AS HAS_SURGICAL_INDICATION,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~* '(MDS-2015|中国帕金森病诊断标准-?2016)' THEN 1 ELSE 0 END) AS HAS_STANDARD_PD_DX,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(急性左旋多巴试验|左旋多巴.*试验)' THEN 1 ELSE 0 END) AS HAS_LEVODOPA_TEST,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(运动并发症.*筛查|运动波动.*筛查|异动症.*筛查)' THEN 1 ELSE 0 END) AS HAS_MOVEMENT_SCREEN,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(运动波动|异动症|剂末现象|开关现象)' THEN 1 ELSE 0 END) AS HAS_MOVEMENT_COMPLICATION,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(体位性低血压|卧立位血压|三位血压)' THEN 1 ELSE 0 END) AS HAS_POSTURAL_HYPOTENSION,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~* '(DBS.*(筛选|评估)|脑深部电刺激.*(筛选|评估))' THEN 1 ELSE 0 END) AS HAS_DBS_ASSESSMENT,
    MAX(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(皮质发育畸形|局灶性皮质发育不良|结节性硬化|海马硬化|灰质异位|胶质瘢痕|血管畸形)' THEN 1 ELSE 0 END) AS HAS_PATHOLOGY,
    MIN(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(发病时间|起病时间)' THEN COALESCE(CASE WHEN BTRIM(q.shsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.shsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDD') WHEN BTRIM(q.shsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.shsj)::timestamp END, CASE WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDD') WHEN BTRIM(q.tjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.tjsj)::timestamp END, CASE WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDD') WHEN BTRIM(q.cjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.cjsj)::timestamp END, CASE WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDD') WHEN BTRIM(q.gxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.gxrq)::timestamp END, q.lake_modified_at) END) AS ONSET_AT,
    MIN(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(急诊接诊|到达急诊)' THEN COALESCE(CASE WHEN BTRIM(q.shsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.shsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDD') WHEN BTRIM(q.shsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.shsj)::timestamp END, CASE WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDD') WHEN BTRIM(q.tjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.tjsj)::timestamp END, CASE WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDD') WHEN BTRIM(q.cjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.cjsj)::timestamp END, CASE WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDD') WHEN BTRIM(q.gxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.gxrq)::timestamp END, q.lake_modified_at) END) AS EM_VISIT_AT,
    MIN(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(癫痫发作|惊厥发作)' THEN COALESCE(CASE WHEN BTRIM(q.shsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.shsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDD') WHEN BTRIM(q.shsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.shsj)::timestamp END, CASE WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDD') WHEN BTRIM(q.tjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.tjsj)::timestamp END, CASE WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDD') WHEN BTRIM(q.cjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.cjsj)::timestamp END, CASE WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDD') WHEN BTRIM(q.gxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.gxrq)::timestamp END, q.lake_modified_at) END) AS SEIZURE_ONSET_AT,
    MIN(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(发作控制|发作终止)' THEN COALESCE(CASE WHEN BTRIM(q.shsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.shsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDD') WHEN BTRIM(q.shsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.shsj)::timestamp END, CASE WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDD') WHEN BTRIM(q.tjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.tjsj)::timestamp END, CASE WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDD') WHEN BTRIM(q.cjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.cjsj)::timestamp END, CASE WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDD') WHEN BTRIM(q.gxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.gxrq)::timestamp END, q.lake_modified_at) END) AS SEIZURE_CONTROL_AT,
    MIN(CASE WHEN COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') ~ '(癫痫确诊|确诊癫痫)' THEN COALESCE(CASE WHEN BTRIM(q.shsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.shsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.shsj), 'YYYYMMDD') WHEN BTRIM(q.shsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.shsj)::timestamp END, CASE WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.tjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.tjsj), 'YYYYMMDD') WHEN BTRIM(q.tjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.tjsj)::timestamp END, CASE WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.cjsj) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.cjsj), 'YYYYMMDD') WHEN BTRIM(q.cjsj) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.cjsj)::timestamp END, CASE WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}[0-9]{2}:[0-9]{2}:[0-9]{2}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDDHH24:MI:SS') WHEN BTRIM(q.gxrq) ~ '^[0-9]{8}$' THEN TO_TIMESTAMP(BTRIM(q.gxrq), 'YYYYMMDD') WHEN BTRIM(q.gxrq) ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN BTRIM(q.gxrq)::timestamp END, q.lake_modified_at) END) AS EP_DIAG_CONFIRM_AT,
    MAX(NULLIF(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM 'NIHSS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '')::numeric) AS NIHSS_SCORE,
    MAX(NULLIF(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM '(?:术前|入院)[^mM]{0,20}mRS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '')::numeric) AS MRS_PRE_SCORE,
    MAX(NULLIF(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM '90[^0-9]{0,20}(?:天|d)[^mM]{0,20}mRS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '')::numeric) AS MRS_90D_SCORE,
    MAX(NULLIF(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM '狭窄[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)%'), '')::numeric) AS STENOSIS_RATE,
    MAX(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM '(mTICI\s*[0-3][a-cA-C]?)')) AS MTICI_GRADE,
    MAX(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM '(Hoehn[- ]?Yahr[^，,。；\n]{0,32})')) AS HOEHN_YAHR_STAGE,
    MAX(NULLIF(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM '(?:MDS-)?UPDRS[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '')::numeric) AS UPDRS_SCORE,
    MAX(NULLIF(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM 'MMSE[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '')::numeric) AS MMSE_SCORE,
    MAX(NULLIF(SUBSTRING(COALESCE(q.blmc, '') || ' ' || COALESCE(q.blxsmc, '') || ' ' || COALESCE(q.blnr, '') || ' ' || COALESCE(e.wjjgmc, '') || ' ' || COALESCE(e.wbnr, '') FROM 'MoCA[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)'), '')::numeric) AS MOCA_SCORE
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_cis.emr_qtbljlk q ON m.ENCOUNTER_ID_SRC = q.syxh
LEFT JOIN ods_cis.emr_blwjjgnrk e ON q.syxh = e.syxh AND q.qtbljlxh = e.qtbljlxh
WHERE COALESCE(q.lake_del_flag, 0) = 0
  AND COALESCE(e.lake_del_flag, 0) = 0
GROUP BY m.ENCOUNTER_ID_SRC
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_05_emr_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_05_emr (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_07_followup;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_07_followup
(
    ENCOUNTER_ID_SRC numeric(9,0),
    FOLLOWUP_30D_AT timestamp,
    FOLLOWUP_1Y_AT timestamp,
    HAS_FOLLOWUP_DEATH integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_07_followup
(
    ENCOUNTER_ID_SRC,
    FOLLOWUP_30D_AT,
    FOLLOWUP_1Y_AT,
    HAS_FOLLOWUP_DEATH
)
SELECT
    m.ENCOUNTER_ID_SRC,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp) BETWEEN b.DISCHARGE_AT AND b.DISCHARGE_AT + INTERVAL '45 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp) END) AS FOLLOWUP_30D_AT,
    MIN(CASE WHEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp) BETWEEN b.DISCHARGE_AT + INTERVAL '300 days' AND b.DISCHARGE_AT + INTERVAL '425 days' THEN COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp) END) AS FOLLOWUP_1Y_AT,
    MAX(CASE WHEN vr.record_code IS NOT NULL AND COALESCE(pp.plan_name, sp.plan_name, '') ~ '(死亡|病故)' THEN 1 ELSE 0 END) AS HAS_FOLLOWUP_DEATH
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_01_base b ON m.ENCOUNTER_ID_SRC = b.ENCOUNTER_ID_SRC
INNER JOIN ods_cis.cpoe_brsyk c ON m.ENCOUNTER_ID_SRC = c.syxh
INNER JOIN ods_sf.p_visit_plan_patient pp ON pp.biz_patid = c.patid
LEFT JOIN ods_sf.p_visit_record vr ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp ON pp.plan_code = sp.plan_code
WHERE COALESCE(pp.lake_del_flag, 0) = 0
  AND COALESCE(vr.lake_del_flag, 0) = 0
  AND COALESCE(sp.lake_del_flag, 0) = 0
  AND COALESCE(vr.visit_date::timestamp, pp.actual_visit_date, pp.visit_date::timestamp) IS NOT NULL
GROUP BY m.ENCOUNTER_ID_SRC
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_07_followup_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_07_followup (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_08_lis;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_08_lis
(
    ENCOUNTER_ID_SRC numeric(9,0),
    LAB_REPORT_AT timestamp,
    CSF_REPORT_AT timestamp,
    HAS_LAB integer,
    HAS_CSF integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_08_lis
(
    ENCOUNTER_ID_SRC,
    LAB_REPORT_AT,
    CSF_REPORT_AT,
    HAS_LAB,
    HAS_CSF
)
SELECT
    m.ENCOUNTER_ID_SRC,
    MIN(COALESCE(l.reporttime, l.pubdatetime, l.verifydate, r.resulttime, l.exectime)) AS LAB_REPORT_AT,
    MIN(CASE WHEN COALESCE(l.reporttitle, '') || ' ' || COALESCE(r.itemname, '') || ' ' || COALESCE(r.result, '') LIKE '%脑脊液%' THEN COALESCE(l.reporttime, l.pubdatetime, l.verifydate, r.resulttime, l.exectime) END) AS CSF_REPORT_AT,
    1 AS HAS_LAB,
    MAX(CASE WHEN COALESCE(l.reporttitle, '') || ' ' || COALESCE(r.itemname, '') || ' ' || COALESCE(r.result, '') LIKE '%脑脊液%' THEN 1 ELSE 0 END) AS HAS_CSF
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_cis.cpoe_brsyk c ON m.ENCOUNTER_ID_SRC = c.syxh
INNER JOIN ods_wn_lis.lis_list l ON c.blh = l.hospno
LEFT JOIN ods_wn_lis.lis_result r ON l.applyno = r.applyno
WHERE COALESCE(l.lake_del_flag, 0) = 0
  AND COALESCE(r.lake_del_flag, 0) = 0
GROUP BY m.ENCOUNTER_ID_SRC
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_08_lis_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_08_lis (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_09_ris;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_09_ris
(
    ENCOUNTER_ID_SRC numeric(9,0),
    CT_REPORT_AT timestamp,
    NEURO_IMAGE_AT timestamp,
    EEG_REPORT_AT timestamp,
    HAS_CT integer,
    HAS_MRI integer,
    HAS_NEURO_IMAGE integer,
    HAS_EEG integer,
    MTICI_GRADE varchar(32),
    STENOSIS_RATE numeric(9,2)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_09_ris
(
    ENCOUNTER_ID_SRC,
    CT_REPORT_AT,
    NEURO_IMAGE_AT,
    EEG_REPORT_AT,
    HAS_CT,
    HAS_MRI,
    HAS_NEURO_IMAGE,
    HAS_EEG,
    MTICI_GRADE,
    STENOSIS_RATE
)
SELECT
    m.ENCOUNTER_ID_SRC,
    MIN(CASE WHEN COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') ~* '(头颅CT|颅脑CT|脑CT|CTA)' THEN COALESCE(l.reporttime, l.publictime, l.auditingtime, l.examtime, l.exectime) END) AS CT_REPORT_AT,
    MIN(CASE WHEN COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') ~* '(头颅CT|颅脑CT|脑CT|CTA|头颅MRI|磁共振|MRA)' THEN COALESCE(l.reporttime, l.publictime, l.auditingtime, l.examtime, l.exectime) END) AS NEURO_IMAGE_AT,
    MIN(CASE WHEN COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') ~* '(脑电图|EEG)' THEN COALESCE(l.reporttime, l.publictime, l.auditingtime, l.examtime, l.exectime) END) AS EEG_REPORT_AT,
    MAX(CASE WHEN COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') ~* '(头颅CT|颅脑CT|脑CT|CTA)' THEN 1 ELSE 0 END) AS HAS_CT,
    MAX(CASE WHEN COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') ~* '(头颅MRI|磁共振|MRA)' THEN 1 ELSE 0 END) AS HAS_MRI,
    MAX(CASE WHEN COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') ~* '(头颅CT|颅脑CT|脑CT|CTA|头颅MRI|磁共振|MRA)' THEN 1 ELSE 0 END) AS HAS_NEURO_IMAGE,
    MAX(CASE WHEN COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') ~* '(脑电图|EEG)' THEN 1 ELSE 0 END) AS HAS_EEG,
    MAX(SUBSTRING(COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') FROM '(mTICI\s*[0-3][a-cA-C]?)')) AS MTICI_GRADE,
    MAX(NULLIF(SUBSTRING(COALESCE(r.itemname, '') || ' ' || COALESCE(r.itemresult, '') || ' ' || COALESCE(l.reportformat, '') FROM '狭窄[^0-9]{0,20}([0-9]+(?:\.[0-9]+)?)%'), '')::numeric) AS STENOSIS_RATE
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
INNER JOIN ods_cis.cpoe_brsyk c ON m.ENCOUNTER_ID_SRC = c.syxh
INNER JOIN ods_wn_ris.ris_list l ON c.blh = l.hospno
LEFT JOIN ods_wn_ris.ris_result r ON l.applyno = r.applyno
WHERE COALESCE(l.lake_del_flag, 0) = 0
  AND COALESCE(r.lake_del_flag, 0) = 0
GROUP BY m.ENCOUNTER_ID_SRC
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_5x_09_ris_key
ON tmp.tmp_neu_qctag_inp_ep_cse_5x_09_ris (ENCOUNTER_ID_SRC);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_5x_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_5x_99_final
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
    RECORD_AT timestamp,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURG_TYPE_CODE varchar(64),
    SURG_TYPE_NO varchar(64),
    SURG_TYPE_NAME varchar(128),
    SEIZURE_ONSET_AT timestamp,
    SEIZURE_CONTROL_AT timestamp,
    EP_DIAG_CONFIRM_AT timestamp,
    EP_FLAG varchar(8),
    EP_FREQ_FLAG varchar(8),
    EP_3M_AEDSTD_FLAG varchar(8),
    EP_3M_FLAG varchar(8),
    EP_AEDSAE_FLAG varchar(8),
    EP_ETIEX_FLAG varchar(8),
    EP_PSYSCR_FLAG varchar(8),
    EP_WCA_PREG_FLAG varchar(8),
    EP_WCA_FLAG varchar(8),
    EP_ELE_SURG_FLAG varchar(8),
    EP_ELE_SURG_DTH_FLAG varchar(8),
    EP_SURG_FLAG varchar(8),
    EP_SURG_COMP_FLAG varchar(8),
    EP_SURG_PATH_FLAG varchar(8),
    EP_SURG_AEDCONT_FLAG varchar(8),
    CSE_FLAG varchar(8),
    CSE_CTRL1H_FLAG varchar(8),
    CSE_INITRX_FLAG varchar(8),
    CSE_EEGMON_FLAG varchar(8),
    CSE_NIMG_FLAG varchar(8),
    CSE_CSF_FLAG varchar(8),
    CSE_ETIOL_FLAG varchar(8),
    CSE_DTH_FLAG varchar(8),
    RCSE_FLAG varchar(8),
    RCSE_ANESRX_FLAG varchar(8),
    RCSE_INTUB_FLAG varchar(8),
    DEATH_AT timestamp,
    CSE_DTH30D_FLAG varchar(8),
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_5x_99_final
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
    RECORD_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURG_TYPE_CODE,
    SURG_TYPE_NO,
    SURG_TYPE_NAME,
    SEIZURE_ONSET_AT,
    SEIZURE_CONTROL_AT,
    EP_DIAG_CONFIRM_AT,
    EP_FLAG,
    EP_FREQ_FLAG,
    EP_3M_AEDSTD_FLAG,
    EP_3M_FLAG,
    EP_AEDSAE_FLAG,
    EP_ETIEX_FLAG,
    EP_PSYSCR_FLAG,
    EP_WCA_PREG_FLAG,
    EP_WCA_FLAG,
    EP_ELE_SURG_FLAG,
    EP_ELE_SURG_DTH_FLAG,
    EP_SURG_FLAG,
    EP_SURG_COMP_FLAG,
    EP_SURG_PATH_FLAG,
    EP_SURG_AEDCONT_FLAG,
    CSE_FLAG,
    CSE_CTRL1H_FLAG,
    CSE_INITRX_FLAG,
    CSE_EEGMON_FLAG,
    CSE_NIMG_FLAG,
    CSE_CSF_FLAG,
    CSE_ETIOL_FLAG,
    CSE_DTH_FLAG,
    RCSE_FLAG,
    RCSE_ANESRX_FLAG,
    RCSE_INTUB_FLAG,
    DEATH_AT,
    CSE_DTH30D_FLAG,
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
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    b.PERSON_ID AS PERSON_ID,
    b.FULL_NAME AS FULL_NAME,
    b.BIRTH_DATE AS BIRTH_DATE,
    b.GENDER_CODE AS GENDER_CODE,
    b.GENDER_NO AS GENDER_NO,
    b.GENDER_NAME AS GENDER_NAME,
    b.RECORD_AT AS RECORD_AT,
    b.DEPT_ID AS DEPT_ID,
    b.DEPT_NO AS DEPT_NO,
    b.DEPT_NAME AS DEPT_NAME,
    b.ADMIT_AT AS ADMIT_AT,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    surg.SURG_START_AT AS SURG_START_AT,
    surg.SURG_END_AT AS SURG_END_AT,
    surg.SURG_OPRT_CODE AS SURG_OPRT_CODE,
    surg.SURG_OPRT_NO AS SURG_OPRT_NO,
    surg.SURG_OPRT_NAME AS SURG_OPRT_NAME,
    surg.SURG_TYPE_CODE AS SURG_TYPE_CODE,
    surg.SURG_TYPE_NO AS SURG_TYPE_NO,
    surg.SURG_TYPE_NAME AS SURG_TYPE_NAME,
    emr.SEIZURE_ONSET_AT AS SEIZURE_ONSET_AT,
    emr.SEIZURE_CONTROL_AT AS SEIZURE_CONTROL_AT,
    COALESCE(emr.EP_DIAG_CONFIRM_AT, dx.DIAGNOSED_AT) AS EP_DIAG_CONFIRM_AT,
    CASE WHEN COALESCE(dx.HAS_EP, 0) = 1 THEN '98175' ELSE '98176' END AS EP_FLAG,
    CASE WHEN COALESCE(emr.HAS_SEIZURE_FREQUENCY, 0) = 1 THEN '98175' ELSE '98176' END AS EP_FREQ_FLAG,
    CASE WHEN COALESCE(emr.EP_DIAG_CONFIRM_AT, dx.DIAGNOSED_AT) <= COALESCE(b.DISCHARGE_AT, b.RECORD_AT) - INTERVAL '90 days' AND COALESCE(ord.HAS_ANTIEPILEPTIC, 0) = 1 THEN '98175' ELSE '98176' END AS EP_3M_AEDSTD_FLAG,
    CASE WHEN COALESCE(emr.EP_DIAG_CONFIRM_AT, dx.DIAGNOSED_AT) <= COALESCE(b.DISCHARGE_AT, b.RECORD_AT) - INTERVAL '90 days' THEN '98175' ELSE '98176' END AS EP_3M_FLAG,
    CASE WHEN COALESCE(emr.HAS_ADVERSE_REACTION, 0) = 1 THEN '98175' ELSE '98176' END AS EP_AEDSAE_FLAG,
    CASE WHEN COALESCE(ris.HAS_NEURO_IMAGE, ord.HAS_NEURO_IMAGE, 0) = 1 AND (COALESCE(ris.HAS_EEG, 0) = 1 OR COALESCE(ord.HAS_EEG, 0) = 1) THEN '98175' ELSE '98176' END AS EP_ETIEX_FLAG,
    CASE WHEN COALESCE(emr.HAS_DEPRESSION_SCREEN, 0) = 1 AND COALESCE(emr.HAS_ANXIETY_SCREEN, 0) = 1 THEN '98175' ELSE '98176' END AS EP_PSYSCR_FLAG,
    CASE WHEN b.GENDER_NAME = '女' AND EXTRACT(YEAR FROM AGE(COALESCE(b.DISCHARGE_AT, b.RECORD_AT), b.BIRTH_DATE)) BETWEEN 18 AND 44 AND COALESCE(emr.HAS_PREGNANCY_EDUCATION, 0) = 1 THEN '98175' ELSE '98176' END AS EP_WCA_PREG_FLAG,
    CASE WHEN b.GENDER_NAME = '女' AND EXTRACT(YEAR FROM AGE(COALESCE(b.DISCHARGE_AT, b.RECORD_AT), b.BIRTH_DATE)) BETWEEN 18 AND 44 THEN '98175' ELSE '98176' END AS EP_WCA_FLAG,
    CASE WHEN COALESCE(surg.HAS_EP_SURGERY, 0) = 1 AND COALESCE(surg.HAS_ELECTIVE_SURGERY, 0) = 1 THEN '98175' ELSE '98176' END AS EP_ELE_SURG_FLAG,
    CASE WHEN COALESCE(surg.HAS_EP_SURGERY, 0) = 1 AND COALESCE(surg.HAS_ELECTIVE_SURGERY, 0) = 1 AND b.IN_HOSP_DEATH = 1 THEN '98175' ELSE '98176' END AS EP_ELE_SURG_DTH_FLAG,
    CASE WHEN COALESCE(surg.HAS_EP_SURGERY, 0) = 1 THEN '98175' ELSE '98176' END AS EP_SURG_FLAG,
    CASE WHEN COALESCE(surg.HAS_EP_SURGERY, 0) = 1 AND (COALESCE(surg.HAS_POST_COMPLICATION, 0) = 1 OR COALESCE(emr.HAS_POST_COMPLICATION, 0) = 1) THEN '98175' ELSE '98176' END AS EP_SURG_COMP_FLAG,
    CASE WHEN COALESCE(surg.HAS_EP_SURGERY, 0) = 1 AND (COALESCE(emr.HAS_PATHOLOGY, 0) = 1 OR COALESCE(ord.HAS_PATHOLOGY, 0) = 1) THEN '98175' ELSE '98176' END AS EP_SURG_PATH_FLAG,
    CASE WHEN COALESCE(surg.HAS_EP_SURGERY, 0) = 1 AND COALESCE(ord.HAS_ANTIEPILEPTIC, 0) = 1 THEN '98175' ELSE '98176' END AS EP_SURG_AEDCONT_FLAG,
    CASE WHEN COALESCE(dx.HAS_CSE, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_FLAG,
    CASE WHEN emr.SEIZURE_CONTROL_AT <= COALESCE(emr.EM_VISIT_AT, b.ADMIT_AT) + INTERVAL '60 minutes' THEN '98175' ELSE '98176' END AS CSE_CTRL1H_FLAG,
    CASE WHEN COALESCE(ord.HAS_ANTIEPILEPTIC, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_INITRX_FLAG,
    CASE WHEN COALESCE(ris.EEG_REPORT_AT, b.RECORD_AT + INTERVAL '100 years') <= b.ADMIT_AT + INTERVAL '24 hours' THEN '98175' ELSE '98176' END AS CSE_EEGMON_FLAG,
    CASE WHEN ris.NEURO_IMAGE_AT <= b.ADMIT_AT + INTERVAL '72 hours' THEN '98175' ELSE '98176' END AS CSE_NIMG_FLAG,
    CASE WHEN lis.CSF_REPORT_AT <= b.ADMIT_AT + INTERVAL '72 hours' THEN '98175' ELSE '98176' END AS CSE_CSF_FLAG,
    CASE WHEN COALESCE(dx.HAS_ETIOLOGY, 0) = 1 THEN '98175' ELSE '98176' END AS CSE_ETIOL_FLAG,
    CASE WHEN b.IN_HOSP_DEATH = 1 THEN '98175' ELSE '98176' END AS CSE_DTH_FLAG,
    CASE WHEN COALESCE(dx.HAS_CSE, 0) = 1 AND COALESCE(emr.HAS_REFRACTORY, 0) = 1 THEN '98175' ELSE '98176' END AS RCSE_FLAG,
    CASE WHEN COALESCE(emr.HAS_REFRACTORY, 0) = 1 AND COALESCE(ord.HAS_ANESTHETIC, 0) = 1 THEN '98175' ELSE '98176' END AS RCSE_ANESRX_FLAG,
    CASE WHEN COALESCE(emr.HAS_REFRACTORY, 0) = 1 AND (COALESCE(ord.HAS_INTUBATION_OR_MV, 0) = 1 OR COALESCE(emr.HAS_INTUBATION_OR_MV, 0) = 1) THEN '98175' ELSE '98176' END AS RCSE_INTUB_FLAG,
    CASE WHEN b.IN_HOSP_DEATH = 1 THEN b.DISCHARGE_AT WHEN COALESCE(fu.HAS_FOLLOWUP_DEATH, 0) = 1 THEN COALESCE(fu.FOLLOWUP_30D_AT, fu.FOLLOWUP_1Y_AT) END AS DEATH_AT,
    CASE WHEN COALESCE(fu.HAS_FOLLOWUP_DEATH, 0) = 1 AND fu.FOLLOWUP_30D_AT IS NOT NULL THEN '98175' ELSE '98176' END AS CSE_DTH30D_FLAG,
    b.CURRENT_STATUS AS CURRENT_STATUS,
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID AS HOSPITAL_SOID,
    b.SYS_SOID AS SYS_SOID,
    b.IS_DEL AS IS_DEL,
    b.CREATED_AT AS CREATED_AT,
    b.MODIFIED_AT AS MODIFIED_AT,
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    b.IS_SYNC AS IS_SYNC,
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_02_dx dx
    ON b.ENCOUNTER_ID_SRC = dx.ENCOUNTER_ID_SRC
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_03_surg surg
    ON b.ENCOUNTER_ID_SRC = surg.ENCOUNTER_ID_SRC
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_04_order ord
    ON b.ENCOUNTER_ID_SRC = ord.ENCOUNTER_ID_SRC
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_05_emr emr
    ON b.ENCOUNTER_ID_SRC = emr.ENCOUNTER_ID_SRC
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_07_followup fu
    ON b.ENCOUNTER_ID_SRC = fu.ENCOUNTER_ID_SRC
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_08_lis lis
    ON b.ENCOUNTER_ID_SRC = lis.ENCOUNTER_ID_SRC
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_5x_09_ris ris
    ON b.ENCOUNTER_ID_SRC = ris.ENCOUNTER_ID_SRC
WHERE
    COALESCE(dx.has_ep, 0) = 1 OR COALESCE(dx.has_cse, 0) = 1
;

DELETE FROM public.NEU_QCTAG_INP_EP_CSE t
USING tmp.tmp_neu_qctag_inp_ep_cse_5x_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND t.SYS_SOID = m.SYS_SOID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;

INSERT INTO public.NEU_QCTAG_INP_EP_CSE
(
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    RECORD_AT, -- 记录时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    SURG_START_AT, -- 手术开始时间
    SURG_END_AT, -- 手术结束时间
    SURG_OPRT_CODE, -- 手术操作代码
    SURG_OPRT_NO, -- 手术操作编号
    SURG_OPRT_NAME, -- 手术操作名称
    SURG_TYPE_CODE, -- 手术类型代码
    SURG_TYPE_NO, -- 手术类型编号
    SURG_TYPE_NAME, -- 手术类型名称
    SEIZURE_ONSET_AT, -- 癫痫发作时间
    SEIZURE_CONTROL_AT, -- 癫痫发作控制时间
    EP_DIAG_CONFIRM_AT, -- 癫痫确诊时间
    EP_FLAG, -- 癫痫病例标志，术语值域：是=98175，否=98176
    EP_FREQ_FLAG, -- 癫痫+发作频率记录标志，术语值域：是=98175，否=98176
    EP_3M_AEDSTD_FLAG, -- 癫痫+确诊3月及以上+抗癫痫药物规范标志，术语值域：是=98175，否=98176
    EP_3M_FLAG, -- 癫痫+确诊3月及以上标志，术语值域：是=98175，否=98176
    EP_AEDSAE_FLAG, -- 癫痫+抗癫痫药物严重不良反应标志，术语值域：是=98175，否=98176
    EP_ETIEX_FLAG, -- 癫痫+病因学检查完成标志，术语值域：是=98175，否=98176
    EP_PSYSCR_FLAG, -- 癫痫+精神行为共患病筛查标志，术语值域：是=98175，否=98176
    EP_WCA_PREG_FLAG, -- 癫痫+育龄期女性+妊娠宣教标志，术语值域：是=98175，否=98176
    EP_WCA_FLAG, -- 癫痫+育龄期女性标志，术语值域：是=98175，否=98176
    EP_ELE_SURG_FLAG, -- 癫痫+择期+手术标志，术语值域：是=98175，否=98176
    EP_ELE_SURG_DTH_FLAG, -- EP_ELE_SURG_DTH_FLAG，术语值域：是=98175，否=98176
    EP_SURG_FLAG, -- 癫痫+手术标志，术语值域：是=98175，否=98176
    EP_SURG_COMP_FLAG, -- 癫痫+手术+术后并发症标志，术语值域：是=98175，否=98176
    EP_SURG_PATH_FLAG, -- 癫痫+手术+术后病理明确标志，术语值域：是=98175，否=98176
    EP_SURG_AEDCONT_FLAG, -- 癫痫+手术+继续抗癫痫药物标志，术语值域：是=98175，否=98176
    CSE_FLAG, -- 惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    CSE_CTRL1H_FLAG, -- 惊厥性癫痫持续状态+1小时内发作控制标志，术语值域：是=98175，否=98176
    CSE_INITRX_FLAG, -- 惊厥性癫痫持续状态+初始治疗标准方案标志，术语值域：是=98175，否=98176
    CSE_EEGMON_FLAG, -- 惊厥性癫痫持续状态+入院24小时内脑电监测标志，术语值域：是=98175，否=98176
    CSE_NIMG_FLAG, -- 惊厥性癫痫持续状态+入院72小时内神经影像检查标志，术语值域：是=98175，否=98176
    CSE_CSF_FLAG, -- 惊厥性癫痫持续状态+入院72小时内脑脊液检查标志，术语值域：是=98175，否=98176
    CSE_ETIOL_FLAG, -- 惊厥性癫痫持续状态+病因明确标志，术语值域：是=98175，否=98176
    CSE_DTH_FLAG, -- CSE_DTH_FLAG，术语值域：是=98175，否=98176
    RCSE_FLAG, -- 难治性惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    RCSE_ANESRX_FLAG, -- 难治性惊厥性癫痫持续状态+麻醉药物应用标志，术语值域：是=98175，否=98176
    RCSE_INTUB_FLAG, -- 难治性惊厥性癫痫持续状态+气管插管/机械通气标志，术语值域：是=98175，否=98176
    DEATH_AT, -- 死亡时间
    CSE_DTH30D_FLAG, -- 惊厥性癫痫持续状态+出院30天内死亡标志，术语值域：是=98175，否=98176
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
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
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编号
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.RECORD_AT AS RECORD_AT, -- 记录时间
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.SURG_START_AT AS SURG_START_AT, -- 手术开始时间
    f.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    f.SURG_OPRT_CODE AS SURG_OPRT_CODE, -- 手术操作代码
    f.SURG_OPRT_NO AS SURG_OPRT_NO, -- 手术操作编号
    f.SURG_OPRT_NAME AS SURG_OPRT_NAME, -- 手术操作名称
    f.SURG_TYPE_CODE AS SURG_TYPE_CODE, -- 手术类型代码
    f.SURG_TYPE_NO AS SURG_TYPE_NO, -- 手术类型编号
    f.SURG_TYPE_NAME AS SURG_TYPE_NAME, -- 手术类型名称
    f.SEIZURE_ONSET_AT AS SEIZURE_ONSET_AT, -- 癫痫发作时间
    f.SEIZURE_CONTROL_AT AS SEIZURE_CONTROL_AT, -- 癫痫发作控制时间
    f.EP_DIAG_CONFIRM_AT AS EP_DIAG_CONFIRM_AT, -- 癫痫确诊时间
    f.EP_FLAG AS EP_FLAG, -- 癫痫病例标志，术语值域：是=98175，否=98176
    f.EP_FREQ_FLAG AS EP_FREQ_FLAG, -- 癫痫+发作频率记录标志，术语值域：是=98175，否=98176
    f.EP_3M_AEDSTD_FLAG AS EP_3M_AEDSTD_FLAG, -- 癫痫+确诊3月及以上+抗癫痫药物规范标志，术语值域：是=98175，否=98176
    f.EP_3M_FLAG AS EP_3M_FLAG, -- 癫痫+确诊3月及以上标志，术语值域：是=98175，否=98176
    f.EP_AEDSAE_FLAG AS EP_AEDSAE_FLAG, -- 癫痫+抗癫痫药物严重不良反应标志，术语值域：是=98175，否=98176
    f.EP_ETIEX_FLAG AS EP_ETIEX_FLAG, -- 癫痫+病因学检查完成标志，术语值域：是=98175，否=98176
    f.EP_PSYSCR_FLAG AS EP_PSYSCR_FLAG, -- 癫痫+精神行为共患病筛查标志，术语值域：是=98175，否=98176
    f.EP_WCA_PREG_FLAG AS EP_WCA_PREG_FLAG, -- 癫痫+育龄期女性+妊娠宣教标志，术语值域：是=98175，否=98176
    f.EP_WCA_FLAG AS EP_WCA_FLAG, -- 癫痫+育龄期女性标志，术语值域：是=98175，否=98176
    f.EP_ELE_SURG_FLAG AS EP_ELE_SURG_FLAG, -- 癫痫+择期+手术标志，术语值域：是=98175，否=98176
    f.EP_ELE_SURG_DTH_FLAG AS EP_ELE_SURG_DTH_FLAG, -- EP_ELE_SURG_DTH_FLAG，术语值域：是=98175，否=98176
    f.EP_SURG_FLAG AS EP_SURG_FLAG, -- 癫痫+手术标志，术语值域：是=98175，否=98176
    f.EP_SURG_COMP_FLAG AS EP_SURG_COMP_FLAG, -- 癫痫+手术+术后并发症标志，术语值域：是=98175，否=98176
    f.EP_SURG_PATH_FLAG AS EP_SURG_PATH_FLAG, -- 癫痫+手术+术后病理明确标志，术语值域：是=98175，否=98176
    f.EP_SURG_AEDCONT_FLAG AS EP_SURG_AEDCONT_FLAG, -- 癫痫+手术+继续抗癫痫药物标志，术语值域：是=98175，否=98176
    f.CSE_FLAG AS CSE_FLAG, -- 惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    f.CSE_CTRL1H_FLAG AS CSE_CTRL1H_FLAG, -- 惊厥性癫痫持续状态+1小时内发作控制标志，术语值域：是=98175，否=98176
    f.CSE_INITRX_FLAG AS CSE_INITRX_FLAG, -- 惊厥性癫痫持续状态+初始治疗标准方案标志，术语值域：是=98175，否=98176
    f.CSE_EEGMON_FLAG AS CSE_EEGMON_FLAG, -- 惊厥性癫痫持续状态+入院24小时内脑电监测标志，术语值域：是=98175，否=98176
    f.CSE_NIMG_FLAG AS CSE_NIMG_FLAG, -- 惊厥性癫痫持续状态+入院72小时内神经影像检查标志，术语值域：是=98175，否=98176
    f.CSE_CSF_FLAG AS CSE_CSF_FLAG, -- 惊厥性癫痫持续状态+入院72小时内脑脊液检查标志，术语值域：是=98175，否=98176
    f.CSE_ETIOL_FLAG AS CSE_ETIOL_FLAG, -- 惊厥性癫痫持续状态+病因明确标志，术语值域：是=98175，否=98176
    f.CSE_DTH_FLAG AS CSE_DTH_FLAG, -- CSE_DTH_FLAG，术语值域：是=98175，否=98176
    f.RCSE_FLAG AS RCSE_FLAG, -- 难治性惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    f.RCSE_ANESRX_FLAG AS RCSE_ANESRX_FLAG, -- 难治性惊厥性癫痫持续状态+麻醉药物应用标志，术语值域：是=98175，否=98176
    f.RCSE_INTUB_FLAG AS RCSE_INTUB_FLAG, -- 难治性惊厥性癫痫持续状态+气管插管/机械通气标志，术语值域：是=98175，否=98176
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.CSE_DTH30D_FLAG AS CSE_DTH30D_FLAG, -- 惊厥性癫痫持续状态+出院30天内死亡标志，术语值域：是=98175，否=98176
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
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
FROM tmp.tmp_neu_qctag_inp_ep_cse_5x_99_final f
;

