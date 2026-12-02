-- ============================================================
-- OUTP_QCTAG_LIS_SPEC 门诊管理专业 5X HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_LIS_SPEC
-- 源库: GA2604 5X ODS 路由 schema
-- 目标库: public
-- 规则: ODS lake_modified_at 增量；flag 按98175=是/98176=否；不使用BA_*、通配字段或CTE。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_lis_spec_5x_main;
CREATE TABLE tmp.tmp_outp_qctag_lis_spec_5x_main
(
    LIS_SPEC_ID numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_outp_qctag_lis_spec_5x_main
(
    LIS_SPEC_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    a.serialno,
    'HIS',
    '${HOSPITAL_SOID}'
FROM ods_wn_lis.lis_acceptitems a LEFT JOIN ods_wn_lis.lis_ordermaster o ON o.orderno=a.orderno AND o.cureno=a.cureno
WHERE COALESCE(a.lake_del_flag,0)=0 AND a.brlx IN ('0','1') AND (a.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR o.lake_modified_at >= ${QCTAG_INCREMENT_TIME});

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_lis_spec_01_result;
CREATE TABLE tmp.tmp_outp_qctag_lis_spec_01_result
(
    LIS_SPEC_ID varchar(64),
    LIS_SPEC_BARCODE varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    REQ_DEPT_ID varchar(64),
    REQ_DEPT_NO varchar(32),
    REQ_DEPT_NAME varchar(64),
    COLLECT_DEPT_ID varchar(64),
    COLLECT_DEPT_NO varchar(32),
    COLLECT_DEPT_NAME varchar(64),
    COLLECT_AT timestamp,
    COLLECT_METHOD_CODE varchar(64),
    COLLECT_METHOD_NO varchar(64),
    COLLECT_METHOD_NAME varchar(128),
    SPEC_TYPE_CODE varchar(64),
    SPEC_TYPE_NO varchar(64),
    SPEC_TYPE_NAME varchar(128),
    IV_SPEC_COLLECT_FLAG varchar(8),
    SPEC_ERROR_FLAG varchar(8),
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

INSERT INTO tmp.tmp_outp_qctag_lis_spec_01_result
(
    LIS_SPEC_ID,
    LIS_SPEC_BARCODE,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    REQ_DEPT_ID,
    REQ_DEPT_NO,
    REQ_DEPT_NAME,
    COLLECT_DEPT_ID,
    COLLECT_DEPT_NO,
    COLLECT_DEPT_NAME,
    COLLECT_AT,
    COLLECT_METHOD_CODE,
    COLLECT_METHOD_NO,
    COLLECT_METHOD_NAME,
    SPEC_TYPE_CODE,
    SPEC_TYPE_NO,
    SPEC_TYPE_NAME,
    IV_SPEC_COLLECT_FLAG,
    SPEC_ERROR_FLAG,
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
SELECT DISTINCT ON (a.serialno)
    a.serialno::varchar AS LIS_SPEC_ID,
    a.txm AS LIS_SPEC_BARCODE,
    COALESCE(a.cureno,a.ghxh::varchar,a.applyno::varchar) AS ENCOUNTER_ID,
    '1' AS ENCOUNTER_TYPE_CODE,
    '1' AS ENCOUNTER_TYPE_NO,
    '门诊' AS ENCOUNTER_TYPE_NAME,
    a.patientid AS PERSON_ID,
    o.patname AS FULL_NAME,
    o.sex AS GENDER_CODE,
    o.sex AS GENDER_NO,
    o.sexdesc AS GENDER_NAME,
    a.applydeptcode AS REQ_DEPT_ID,
    a.applydeptcode AS REQ_DEPT_NO,
    a.applydeptname AS REQ_DEPT_NAME,
    a.execdeptcode AS COLLECT_DEPT_ID,
    a.execdeptcode AS COLLECT_DEPT_NO,
    a.execdeptname AS COLLECT_DEPT_NAME,
    COALESCE(o.drawdate,a.accepttime,a.applytime) AS COLLECT_AT,
    o.collecttype AS COLLECT_METHOD_CODE,
    o.collecttype AS COLLECT_METHOD_NO,
    o.collectsource AS COLLECT_METHOD_NAME,
    o.samplecode AS SPEC_TYPE_CODE,
    o.samplecode AS SPEC_TYPE_NO,
    o.samplename AS SPEC_TYPE_NAME,
    CASE WHEN COALESCE(o.samplename,a.specimendesc,'') LIKE '%静脉%' OR COALESCE(a.hisordername,'') LIKE '%采血%' THEN '98175' ELSE '98176' END AS IV_SPEC_COLLECT_FLAG,
    CASE WHEN COALESCE(o.failflag,0::varchar) NOT IN ('','0') OR COALESCE(o.hasissue,0)<>0 THEN '98175' ELSE '98176' END AS SPEC_ERROR_FLAG,
    a.status::varchar AS CURRENT_STATUS,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS' AS SYS_SOID,
    0::smallint AS IS_DEL,
    a.applytime AS CREATED_AT,
    clock_timestamp() AS MODIFIED_AT,
    '5XHIS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    a.lake_modified_at::varchar AS SOURCE_TABLE_CREATED_AT,
    clock_timestamp()::varchar AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_outp_qctag_lis_spec_5x_main main_keys
INNER JOIN ods_wn_lis.lis_acceptitems a
    ON a.serialno = main_keys.LIS_SPEC_ID
 LEFT JOIN ods_wn_lis.lis_ordermaster o ON o.orderno=a.orderno AND o.cureno=a.cureno
WHERE COALESCE(a.lake_del_flag,0)=0 AND a.brlx IN ('0','1') AND (a.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR o.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
ORDER BY a.serialno, a.serialno DESC;

DELETE FROM public.OUTP_QCTAG_LIS_SPEC t
USING tmp.tmp_outp_qctag_lis_spec_01_result s
WHERE t.LIS_SPEC_ID=s.LIS_SPEC_ID AND t.SYS_SOID=s.SYS_SOID AND t.HOSP_SCOPE_SOID=s.HOSP_SCOPE_SOID;

INSERT INTO public.OUTP_QCTAG_LIS_SPEC
(
    LIS_SPEC_ID,
    LIS_SPEC_BARCODE,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    REQ_DEPT_ID,
    REQ_DEPT_NO,
    REQ_DEPT_NAME,
    COLLECT_DEPT_ID,
    COLLECT_DEPT_NO,
    COLLECT_DEPT_NAME,
    COLLECT_AT,
    COLLECT_METHOD_CODE,
    COLLECT_METHOD_NO,
    COLLECT_METHOD_NAME,
    SPEC_TYPE_CODE,
    SPEC_TYPE_NO,
    SPEC_TYPE_NAME,
    IV_SPEC_COLLECT_FLAG,
    SPEC_ERROR_FLAG,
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
    LIS_SPEC_ID,
    LIS_SPEC_BARCODE,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    REQ_DEPT_ID,
    REQ_DEPT_NO,
    REQ_DEPT_NAME,
    COLLECT_DEPT_ID,
    COLLECT_DEPT_NO,
    COLLECT_DEPT_NAME,
    COLLECT_AT,
    COLLECT_METHOD_CODE,
    COLLECT_METHOD_NO,
    COLLECT_METHOD_NAME,
    SPEC_TYPE_CODE,
    SPEC_TYPE_NO,
    SPEC_TYPE_NAME,
    IV_SPEC_COLLECT_FLAG,
    SPEC_ERROR_FLAG,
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
FROM tmp.tmp_outp_qctag_lis_spec_01_result;