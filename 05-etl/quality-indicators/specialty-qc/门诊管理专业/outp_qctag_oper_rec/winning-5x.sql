-- ============================================================
-- OUTP_QCTAG_OPER_REC 门诊管理专业 5X HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_OPER_REC
-- 源库: GA2604 5X ODS 路由 schema
-- 目标库: public
-- 规则: ODS lake_modified_at 增量；flag 按98175=是/98176=否；不使用BA_*、通配字段或CTE。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_5x_main;
CREATE TABLE tmp.tmp_outp_qctag_oper_rec_5x_main
(
    OPER_EXEC_ID numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_outp_qctag_oper_rec_5x_main
(
    OPER_EXEC_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    s.xh,
    'HIS',
    '${HOSPITAL_SOID}'
FROM ods_his.ss_ssdjk s LEFT JOIN ods_his.yy_ksbmk d ON d.id=s.ssksdm LEFT JOIN ods_his.yy_zgbmk doc ON doc.id=s.ysdm
WHERE COALESCE(s.lake_del_flag,0)=0 AND COALESCE(s.mjbz,'')<>'' AND (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME} );

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_01_result;
CREATE TABLE tmp.tmp_outp_qctag_oper_rec_01_result
(
    OPER_EXEC_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    OPER_DEPT_ID varchar(64),
    OPER_DEPT_NO varchar(32),
    OPER_DEPT_NAME varchar(64),
    OPER_END_AT timestamp,
    OPER_OPRT_CODE varchar(64),
    OPER_OPRT_NO varchar(128),
    OPER_OPRT_NAME varchar(256),
    OPER_ID varchar(64),
    OPER_NO varchar(64),
    OPER_NAME varchar(128),
    OPER_LEVEL_CODE varchar(64),
    OPER_LEVEL_NO varchar(64),
    OPER_LEVEL_NAME varchar(128),
    CMPL_FLAG varchar(8),
    OPER_CMPL_TYPE_NO varchar(32),
    OPER_CMPL_TYPE_NAME varchar(64),
    OPER_CMPL_FLAG varchar(8),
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

INSERT INTO tmp.tmp_outp_qctag_oper_rec_01_result
(
    OPER_EXEC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    OPER_DEPT_ID,
    OPER_DEPT_NO,
    OPER_DEPT_NAME,
    OPER_END_AT,
    OPER_OPRT_CODE,
    OPER_OPRT_NO,
    OPER_OPRT_NAME,
    OPER_ID,
    OPER_NO,
    OPER_NAME,
    OPER_LEVEL_CODE,
    OPER_LEVEL_NO,
    OPER_LEVEL_NAME,
    CMPL_FLAG,
    OPER_CMPL_TYPE_NO,
    OPER_CMPL_TYPE_NAME,
    OPER_CMPL_FLAG,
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
SELECT DISTINCT ON (s.xh)
    s.xh::varchar AS OPER_EXEC_ID,
    COALESCE(s.yzxh,s.syxh)::varchar AS ENCOUNTER_ID,
    '1' AS ENCOUNTER_TYPE_CODE,
    '1' AS ENCOUNTER_TYPE_NO,
    '门诊' AS ENCOUNTER_TYPE_NAME,
    s.patid::varchar AS PERSON_ID,
    s.hzxm AS FULL_NAME,
    s.sex AS GENDER_CODE,
    s.sex AS GENDER_NO,
    CASE WHEN s.sex IN ('1','M','男') THEN '男' WHEN s.sex IN ('2','F','女') THEN '女' END AS GENDER_NAME,
    s.ssksdm AS OPER_DEPT_ID,
    s.ssksdm AS OPER_DEPT_NO,
    d.name AS OPER_DEPT_NAME,
    s.lake_modified_at AS OPER_END_AT,
    s.ssdm AS OPER_OPRT_CODE,
    s.ssdm AS OPER_OPRT_NO,
    s.ssmc AS OPER_OPRT_NAME,
    s.ysdm AS OPER_ID,
    s.ysdm AS OPER_NO,
    COALESCE(doc.name,s.yssmc) AS OPER_NAME,
    s.ssdjdm AS OPER_LEVEL_CODE,
    s.ssdjdm AS OPER_LEVEL_NO,
    s.ssdj AS OPER_LEVEL_NAME,
    CASE WHEN COALESCE(s.ssbzsm,'')<>'' THEN '98175' ELSE '98176' END AS CMPL_FLAG,
    s.ssbzsm AS OPER_CMPL_TYPE_NO,
    s.ssbzsm AS OPER_CMPL_TYPE_NAME,
    CASE WHEN COALESCE(s.ssbzsm,'')<>'' THEN '98175' ELSE '98176' END AS OPER_CMPL_FLAG,
    s.sszt::varchar AS CURRENT_STATUS,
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
FROM tmp.tmp_outp_qctag_oper_rec_5x_main main_keys
INNER JOIN ods_his.ss_ssdjk s
    ON s.xh = main_keys.OPER_EXEC_ID
 LEFT JOIN ods_his.yy_ksbmk d ON d.id=s.ssksdm LEFT JOIN ods_his.yy_zgbmk doc ON doc.id=s.ysdm
WHERE COALESCE(s.lake_del_flag,0)=0 AND COALESCE(s.mjbz,'')<>'' AND (s.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
ORDER BY s.xh, s.xh DESC;

DELETE FROM public.OUTP_QCTAG_OPER_REC t
USING tmp.tmp_outp_qctag_oper_rec_01_result s
WHERE t.OPER_EXEC_ID=s.OPER_EXEC_ID AND t.SYS_SOID=s.SYS_SOID AND t.HOSP_SCOPE_SOID=s.HOSP_SCOPE_SOID;

INSERT INTO public.OUTP_QCTAG_OPER_REC
(
    OPER_EXEC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    OPER_DEPT_ID,
    OPER_DEPT_NO,
    OPER_DEPT_NAME,
    OPER_END_AT,
    OPER_OPRT_CODE,
    OPER_OPRT_NO,
    OPER_OPRT_NAME,
    OPER_ID,
    OPER_NO,
    OPER_NAME,
    OPER_LEVEL_CODE,
    OPER_LEVEL_NO,
    OPER_LEVEL_NAME,
    CMPL_FLAG,
    OPER_CMPL_TYPE_NO,
    OPER_CMPL_TYPE_NAME,
    OPER_CMPL_FLAG,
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
    OPER_EXEC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    OPER_DEPT_ID,
    OPER_DEPT_NO,
    OPER_DEPT_NAME,
    OPER_END_AT,
    OPER_OPRT_CODE,
    OPER_OPRT_NO,
    OPER_OPRT_NAME,
    OPER_ID,
    OPER_NO,
    OPER_NAME,
    OPER_LEVEL_CODE,
    OPER_LEVEL_NO,
    OPER_LEVEL_NAME,
    CMPL_FLAG,
    OPER_CMPL_TYPE_NO,
    OPER_CMPL_TYPE_NAME,
    OPER_CMPL_FLAG,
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
FROM tmp.tmp_outp_qctag_oper_rec_01_result;
