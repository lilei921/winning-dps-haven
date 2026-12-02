-- ============================================================
-- OUTP_QCTAG_SHIFT_REC 门诊管理专业 5X HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_SHIFT_REC
-- 源库: GA2604 5X ODS 路由 schema
-- 目标库: public
-- 规则: ODS lake_modified_at 增量；flag 按98175=是/98176=否；不使用BA_*、通配字段或CTE。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_5x_main;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_5x_main
(
    SCHEDULE_ID numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_outp_qctag_shift_rec_5x_main
(
    SCHEDULE_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    s.pbmxid,
    'HIS',
    '${HOSPITAL_SOID}'
FROM ods_his.gh_yy_pbzbmx s LEFT JOIN ods_his.gh_yy_pbzb h ON h.pbzbid=s.pbzbid LEFT JOIN ods_his.yy_ksbmk d ON d.id=s.jzksdm
WHERE COALESCE(s.lake_del_flag,0)=0 AND (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME});

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_shift_rec_01_result;
CREATE TABLE tmp.tmp_outp_qctag_shift_rec_01_result
(
    SCHEDULE_ID varchar(64),
    SCHEDULE_DATE timestamp,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DOCTOR_ID varchar(64),
    DOCTOR_NO varchar(64),
    DOCTOR_NAME varchar(128),
    VISIT_DATE timestamp,
    VISIT_PERIOD_CODE varchar(64),
    VISIT_PERIOD_NO varchar(64),
    VISIT_PERIOD_NAME varchar(128),
    SCHEDULED_FLAG varchar(8),
    APPT_OPEN_FLAG varchar(8),
    ACTUAL_VISIT_FLAG varchar(8),
    ONTIME_FLAG varchar(8),
    SUBSTITUTE_DOC_ID varchar(64),
    SUBSTITUTE_DOC_NO varchar(64),
    SUBSTITUTE_DOC_NAME varchar(128),
    STOP_FLAG varchar(8),
    STOP_REASON_CODE varchar(64),
    STOP_REASON_NAME varchar(128),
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

INSERT INTO tmp.tmp_outp_qctag_shift_rec_01_result
(
    SCHEDULE_ID,
    SCHEDULE_DATE,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    VISIT_DATE,
    VISIT_PERIOD_CODE,
    VISIT_PERIOD_NO,
    VISIT_PERIOD_NAME,
    SCHEDULED_FLAG,
    APPT_OPEN_FLAG,
    ACTUAL_VISIT_FLAG,
    ONTIME_FLAG,
    SUBSTITUTE_DOC_ID,
    SUBSTITUTE_DOC_NO,
    SUBSTITUTE_DOC_NAME,
    STOP_FLAG,
    STOP_REASON_CODE,
    STOP_REASON_NAME,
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
SELECT DISTINCT ON (s.pbmxid)
    s.pbmxid::varchar AS SCHEDULE_ID,
    s.zxrq::timestamp AS SCHEDULE_DATE,
    s.jzksdm AS DEPT_ID,
    s.jzksdm AS DEPT_NO,
    d.name AS DEPT_NAME,
    h.pbkm AS DOCTOR_ID,
    h.pbkm AS DOCTOR_NO,
    h.pbkmmc AS DOCTOR_NAME,
    s.zxrq::timestamp AS VISIT_DATE,
    s.zzlx::varchar AS VISIT_PERIOD_CODE,
    s.zzlx::varchar AS VISIT_PERIOD_NO,
    s.kssj||'-'||s.jssj AS VISIT_PERIOD_NAME,
    CASE WHEN COALESCE(s.jlzt,0)=0 THEN '98175' ELSE '98176' END AS SCHEDULED_FLAG,
    CASE WHEN COALESCE(s.ghhxzs,0)>0 THEN '98175' ELSE '98176' END AS APPT_OPEN_FLAG,
    '98176' AS ACTUAL_VISIT_FLAG,
    '98176' AS ONTIME_FLAG,
    NULL::varchar(64) AS SUBSTITUTE_DOC_ID,
    NULL::varchar(64) AS SUBSTITUTE_DOC_NO,
    NULL::varchar(128) AS SUBSTITUTE_DOC_NAME,
    CASE WHEN COALESCE(s.txbz,0)<>0 OR COALESCE(s.tzyy,'')<>'' THEN '98175' ELSE '98176' END AS STOP_FLAG,
    s.txbz::varchar AS STOP_REASON_CODE,
    s.tzyy AS STOP_REASON_NAME,
    s.jlzt::varchar AS CURRENT_STATUS,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS' AS SYS_SOID,
    0::smallint AS IS_DEL,
    s.lake_modified_at AS CREATED_AT,
    clock_timestamp() AS MODIFIED_AT,
    '5XHIS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    s.lake_modified_at::varchar AS SOURCE_TABLE_CREATED_AT,
    clock_timestamp()::varchar AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_outp_qctag_shift_rec_5x_main main_keys
INNER JOIN ods_his.gh_yy_pbzbmx s
    ON s.pbmxid = main_keys.SCHEDULE_ID
 LEFT JOIN ods_his.gh_yy_pbzb h ON h.pbzbid=s.pbzbid LEFT JOIN ods_his.yy_ksbmk d ON d.id=s.jzksdm
WHERE COALESCE(s.lake_del_flag,0)=0 AND (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
ORDER BY s.pbmxid, s.pbmxid DESC;

DELETE FROM public.OUTP_QCTAG_SHIFT_REC t
USING tmp.tmp_outp_qctag_shift_rec_01_result s
WHERE t.SCHEDULE_ID=s.SCHEDULE_ID AND t.SYS_SOID=s.SYS_SOID AND t.HOSP_SCOPE_SOID=s.HOSP_SCOPE_SOID;

INSERT INTO public.OUTP_QCTAG_SHIFT_REC
(
    SCHEDULE_ID,
    SCHEDULE_DATE,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    VISIT_DATE,
    VISIT_PERIOD_CODE,
    VISIT_PERIOD_NO,
    VISIT_PERIOD_NAME,
    SCHEDULED_FLAG,
    APPT_OPEN_FLAG,
    ACTUAL_VISIT_FLAG,
    ONTIME_FLAG,
    SUBSTITUTE_DOC_ID,
    SUBSTITUTE_DOC_NO,
    SUBSTITUTE_DOC_NAME,
    STOP_FLAG,
    STOP_REASON_CODE,
    STOP_REASON_NAME,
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
    SCHEDULE_ID,
    SCHEDULE_DATE,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    VISIT_DATE,
    VISIT_PERIOD_CODE,
    VISIT_PERIOD_NO,
    VISIT_PERIOD_NAME,
    SCHEDULED_FLAG,
    APPT_OPEN_FLAG,
    ACTUAL_VISIT_FLAG,
    ONTIME_FLAG,
    SUBSTITUTE_DOC_ID,
    SUBSTITUTE_DOC_NO,
    SUBSTITUTE_DOC_NAME,
    STOP_FLAG,
    STOP_REASON_CODE,
    STOP_REASON_NAME,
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
FROM tmp.tmp_outp_qctag_shift_rec_01_result;
