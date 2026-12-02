-- ============================================================
-- CRV_QCTAG_RPT 门诊管理专业 5X HDW 抽取脚本
-- 目标表: public.CRV_QCTAG_RPT
-- 源库: GA2604 5X ODS 路由 schema
-- 目标库: public
-- 规则: ODS lake_modified_at 增量；flag 按98175=是/98176=否；不使用BA_*、通配字段或CTE。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_5x_main;
CREATE TABLE tmp.tmp_crv_qctag_rpt_5x_main
(
    CV_REPORT_ID numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_crv_qctag_rpt_5x_main
(
    CV_REPORT_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    p.serialno,
    'HIS',
    '${HOSPITAL_SOID}'
FROM ods_wn_lis.dv_qt_panic_list p
WHERE COALESCE(p.lake_del_flag,0)=0 AND (p.mjzbz=1 OR COALESCE(p.wardorregname,'') LIKE '%门诊%') AND p.lake_modified_at >= ${QCTAG_INCREMENT_TIME};

DROP TABLE IF EXISTS tmp.tmp_crv_qctag_rpt_01_result;
CREATE TABLE tmp.tmp_crv_qctag_rpt_01_result
(
    CV_REPORT_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    CRITICAL_AT timestamp,
    NOTIFY_AT timestamp,
    NOTIFY_30MIN_FLAG varchar(8),
    CRITICAL_TYPE_NO varchar(64),
    CRITICAL_TYPE_NAME varchar(128),
    LAB_CRITICAL_FLAG varchar(8),
    LAB_CRITICAL_RPT_ID varchar(64),
    EXAM_CRITICAL_FLAG varchar(8),
    EXAM_CRITICAL_RPT_ID varchar(64),
    MICRO_CRITICAL_FLAG varchar(8),
    MICRO_CRITICAL_RPT_ID varchar(64),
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

INSERT INTO tmp.tmp_crv_qctag_rpt_01_result
(
    CV_REPORT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    CRITICAL_AT,
    NOTIFY_AT,
    NOTIFY_30MIN_FLAG,
    CRITICAL_TYPE_NO,
    CRITICAL_TYPE_NAME,
    LAB_CRITICAL_FLAG,
    LAB_CRITICAL_RPT_ID,
    EXAM_CRITICAL_FLAG,
    EXAM_CRITICAL_RPT_ID,
    MICRO_CRITICAL_FLAG,
    MICRO_CRITICAL_RPT_ID,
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
SELECT DISTINCT ON (p.serialno)
    p.serialno::varchar AS CV_REPORT_ID,
    COALESCE(p.custodyno,p.cardno,p.reportno::varchar) AS ENCOUNTER_ID,
    '1' AS ENCOUNTER_TYPE_CODE,
    '1' AS ENCOUNTER_TYPE_NO,
    '门诊' AS ENCOUNTER_TYPE_NAME,
    COALESCE(p.cardno,p.custodyno) AS PERSON_ID,
    p.patname AS FULL_NAME,
    p.sexdesc AS GENDER_CODE,
    p.sexdesc AS GENDER_NO,
    p.sexdesc AS GENDER_NAME,
    p.applydeptcode AS DEPT_ID,
    p.applydeptcode AS DEPT_NO,
    p.applydeptname AS DEPT_NAME,
    COALESCE(p.firstchecktime,p.pubdate,p.exectime) AS CRITICAL_AT,
    COALESCE(p.notifydoctortime,p.calldate,p.confirmdate) AS NOTIFY_AT,
    CASE WHEN COALESCE(p.notifydoctortime,p.calldate,p.confirmdate) <= COALESCE(p.firstchecktime,p.pubdate,p.exectime)+interval '30 minute' THEN '98175' ELSE '98176' END AS NOTIFY_30MIN_FLAG,
    p.systype AS CRITICAL_TYPE_NO,
    p.qt_pattype_name AS CRITICAL_TYPE_NAME,
    '98175' AS LAB_CRITICAL_FLAG,
    p.reportno::varchar AS LAB_CRITICAL_RPT_ID,
    '98176' AS EXAM_CRITICAL_FLAG,
    NULL::varchar(64) AS EXAM_CRITICAL_RPT_ID,
    CASE WHEN COALESCE(p.examname,p.examgroupname,'') LIKE '%微生物%' THEN '98175' ELSE '98176' END AS MICRO_CRITICAL_FLAG,
    CASE WHEN COALESCE(p.examname,p.examgroupname,'') LIKE '%微生物%' THEN p.reportno::varchar END AS MICRO_CRITICAL_RPT_ID,
    p.status::varchar AS CURRENT_STATUS,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS' AS SYS_SOID,
    0::smallint AS IS_DEL,
    p.lake_modified_at AS CREATED_AT,
    clock_timestamp() AS MODIFIED_AT,
    '5XHIS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    p.lake_modified_at::varchar AS SOURCE_TABLE_CREATED_AT,
    clock_timestamp()::varchar AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_crv_qctag_rpt_5x_main main_keys
INNER JOIN ods_wn_lis.dv_qt_panic_list p
    ON p.serialno = main_keys.CV_REPORT_ID

WHERE COALESCE(p.lake_del_flag,0)=0 AND (p.mjzbz=1 OR COALESCE(p.wardorregname,'') LIKE '%门诊%') AND p.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
ORDER BY p.serialno, p.serialno DESC;

DELETE FROM public.CRV_QCTAG_RPT t
USING tmp.tmp_crv_qctag_rpt_01_result s
WHERE t.CV_REPORT_ID=s.CV_REPORT_ID AND t.SYS_SOID=s.SYS_SOID AND t.HOSP_SCOPE_SOID=s.HOSP_SCOPE_SOID;

INSERT INTO public.CRV_QCTAG_RPT
(
    CV_REPORT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    CRITICAL_AT,
    NOTIFY_AT,
    NOTIFY_30MIN_FLAG,
    CRITICAL_TYPE_NO,
    CRITICAL_TYPE_NAME,
    LAB_CRITICAL_FLAG,
    LAB_CRITICAL_RPT_ID,
    EXAM_CRITICAL_FLAG,
    EXAM_CRITICAL_RPT_ID,
    MICRO_CRITICAL_FLAG,
    MICRO_CRITICAL_RPT_ID,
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
    CV_REPORT_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    CRITICAL_AT,
    NOTIFY_AT,
    NOTIFY_30MIN_FLAG,
    CRITICAL_TYPE_NO,
    CRITICAL_TYPE_NAME,
    LAB_CRITICAL_FLAG,
    LAB_CRITICAL_RPT_ID,
    EXAM_CRITICAL_FLAG,
    EXAM_CRITICAL_RPT_ID,
    MICRO_CRITICAL_FLAG,
    MICRO_CRITICAL_RPT_ID,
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
FROM tmp.tmp_crv_qctag_rpt_01_result;