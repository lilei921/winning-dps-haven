-- ============================================================
-- OUTP_QCTAG_ENC 门诊管理专业 5X HDW 抽取脚本
-- 目标表: public.OUTP_QCTAG_ENC
-- 源库: GA2604 5X ODS 路由 schema
-- 目标库: public
-- 规则: ODS lake_modified_at 增量；flag 按98175=是/98176=否；不使用BA_*、通配字段或CTE。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_5x_main;
CREATE TABLE tmp.tmp_outp_qctag_enc_5x_main
(
    ENCOUNTER_ID numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_outp_qctag_enc_5x_main
(
    ENCOUNTER_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    a.xh,
    'HIS',
    '${HOSPITAL_SOID}'
FROM ods_his.gh_ghzdk a
LEFT JOIN ods_his.sf_brxxk p ON p.patid = a.patid AND p.blh = a.blh
LEFT JOIN ods_his.gh_ghlbk et ON et.lbxh = a.ghlb
LEFT JOIN ods_his.yy_ksbmk dept ON dept.id = a.ksdm
LEFT JOIN ods_his.yy_zgbmk doc ON doc.id = a.jzysdm
LEFT JOIN ods_his.sf_ys_mzblzdk dx ON dx.ghxh = a.xh AND dx.zdlx = 0
WHERE COALESCE(a.lake_del_flag,0)=0 
AND (a.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
OR p.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
);

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_enc_01_result;
CREATE TABLE tmp.tmp_outp_qctag_enc_01_result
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
    VISIT_AT timestamp,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DOCTOR_ID varchar(64),
    DOCTOR_NO varchar(64),
    DOCTOR_NAME varchar(128),
    EMR_RECORD_FLAG varchar(8),
    STD_DX_FLAG varchar(8),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    NTR_DEPT_FLAG varchar(8),
    NTR_OP_COMPLAINT_FLAG varchar(8),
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

INSERT INTO tmp.tmp_outp_qctag_enc_01_result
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
    VISIT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    EMR_RECORD_FLAG,
    STD_DX_FLAG,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    NTR_DEPT_FLAG,
    NTR_OP_COMPLAINT_FLAG,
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
SELECT DISTINCT ON (a.xh)
    a.xh::varchar AS ENCOUNTER_ID,
    a.ghlb::varchar AS ENCOUNTER_TYPE_CODE,
    CASE WHEN et.lbmc='急诊' THEN '2' ELSE '1' END AS ENCOUNTER_TYPE_NO,
    CASE WHEN et.lbmc='急诊' THEN '急诊' ELSE '门诊' END AS ENCOUNTER_TYPE_NAME,
    a.patid::varchar AS PERSON_ID,
    COALESCE(p.hzxm,a.hzxm) AS FULL_NAME,
    CASE WHEN p.birth ~ '^\d{8}$' THEN to_date(p.birth,'YYYYMMDD') END AS BIRTH_DATE,
    p.sex AS GENDER_CODE,
    p.sex AS GENDER_NO,
    CASE WHEN p.sex IN ('1','M','男') THEN '男' WHEN p.sex IN ('2','F','女') THEN '女' END AS GENDER_NAME,
    a.lake_modified_at AS RECORD_AT,
    a.lake_modified_at AS VISIT_AT,
    a.ksdm AS DEPT_ID,
    a.ksdm AS DEPT_NO,
    COALESCE(dept.name,a.ksmc) AS DEPT_NAME,
    COALESCE(a.jzysdm,a.scjzysdm) AS DOCTOR_ID,
    COALESCE(a.jzysdm,a.scjzysdm) AS DOCTOR_NO,
    COALESCE(doc.name,a.ysmc) AS DOCTOR_NAME,
    '98176' AS EMR_RECORD_FLAG,
    CASE WHEN dx.ghxh IS NOT NULL AND COALESCE(dx.zddm,'')<>'' THEN '98175' ELSE '98176' END AS STD_DX_FLAG,
    dx.zddm AS PRIMARY_DIAG_NO,
    dx.zdmc AS PRIMARY_DIAG_NAME,
    CASE WHEN COALESCE(dept.name,a.ksmc,'') LIKE '%营养%' THEN '98175' ELSE '98176' END AS NTR_DEPT_FLAG,
    '98176' AS NTR_OP_COMPLAINT_FLAG,
    a.jlzt::varchar AS CURRENT_STATUS,
    '${HOSPITAL_SOID}' AS HOSP_SCOPE_SOID,
    ${YQDM_5XHIS} AS HOSPITAL_SOID,
    'HIS' AS SYS_SOID,
    0::smallint AS IS_DEL,
    a.lake_modified_at AS CREATED_AT,
    clock_timestamp() AS MODIFIED_AT,
    '5XHIS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    a.lake_modified_at::varchar AS SOURCE_TABLE_CREATED_AT,
    clock_timestamp()::varchar AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_outp_qctag_enc_5x_main main_keys
INNER JOIN ods_his.gh_ghzdk a
    ON a.xh = main_keys.ENCOUNTER_ID

LEFT JOIN ods_his.sf_brxxk p ON p.patid = a.patid AND p.blh = a.blh
LEFT JOIN ods_his.gh_ghlbk et ON et.lbxh = a.ghlb
LEFT JOIN ods_his.yy_ksbmk dept ON dept.id = a.ksdm
LEFT JOIN ods_his.yy_zgbmk doc ON doc.id = a.jzysdm
LEFT JOIN ods_his.sf_ys_mzblzdk dx ON dx.ghxh = a.xh AND dx.zdlx = 0
WHERE COALESCE(a.lake_del_flag,0)=0 AND (a.lake_modified_at >= ${QCTAG_INCREMENT_TIME} OR p.lake_modified_at >= ${QCTAG_INCREMENT_TIME})
ORDER BY a.xh, a.xh DESC;

DELETE FROM public.OUTP_QCTAG_ENC t
USING tmp.tmp_outp_qctag_enc_01_result s
WHERE t.ENCOUNTER_ID=s.ENCOUNTER_ID AND t.SYS_SOID=s.SYS_SOID AND t.HOSP_SCOPE_SOID=s.HOSP_SCOPE_SOID;

INSERT INTO public.OUTP_QCTAG_ENC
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
    VISIT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    EMR_RECORD_FLAG,
    STD_DX_FLAG,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    NTR_DEPT_FLAG,
    NTR_OP_COMPLAINT_FLAG,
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
    VISIT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    EMR_RECORD_FLAG,
    STD_DX_FLAG,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    NTR_DEPT_FLAG,
    NTR_OP_COMPLAINT_FLAG,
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
FROM tmp.tmp_outp_qctag_enc_01_result;
