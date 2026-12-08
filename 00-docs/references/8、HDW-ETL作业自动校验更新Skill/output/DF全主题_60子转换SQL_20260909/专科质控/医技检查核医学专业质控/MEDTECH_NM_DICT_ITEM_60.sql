-- ============================================================
-- MEDTECH_NM_DICT_ITEM 核医学专业 HDW 抽取脚本
-- 目标表: public.MEDTECH_NM_DICT_ITEM
-- 源库: HDW source schema 按最新 ODS 域路由
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是、98176=否 输出，不使用病案表和旧增量参数
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_medtech_nm_dict_item_main;
CREATE TABLE tmp.tmp_medtech_nm_dict_item_main
(
    hospitalcode varchar(64),
    itemcode varchar(64),
    instid numeric,
    SYS_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64)
);

INSERT INTO tmp.tmp_medtech_nm_dict_item_main
(
    hospitalcode,
    itemcode,
    instid,
    SYS_SOID,
    HOSP_SCOPE_SOID
)
SELECT DISTINCT
    li.hospitalcode,
    li.itemcode,
    COALESCE(ii.instid, 0) AS instid,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID
FROM ods_wn_lis.lis_item li
LEFT JOIN ods_wn_lis.lis_institem ii
    ON li.hospitalcode = ii.hospitalcode
    AND li.itemcode = ii.itemcode
LEFT JOIN ods_wn_lis.lis_result lr
    ON li.hospitalcode = lr.hospitalcode
    AND li.itemcode = lr.itemcode
LEFT JOIN ods_wn_lis.lis_list ll
    ON lr.hospitalcode = ll.hospitalcode
    AND lr.applyno = ll.applyno
LEFT JOIN public.basedata_organization org
    ON li.hospitalcode = org.code
WHERE
    (
        li.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ii.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND li.lake_del_flag = 0
    AND (ii.lake_del_flag = 0 OR ii.itemcode IS NULL)
    AND (lr.lake_del_flag = 0 OR lr.itemcode IS NULL)
    AND (ll.lake_del_flag = 0 OR ll.applyno IS NULL)
    AND (
        LOWER(COALESCE(li.itemname, '') || ' ' || COALESCE(li.examname, '') || ' ' || COALESCE(li.meanofclinic, '')) ~ '(核医学|pet|spect|骨显像|甲状腺|碘131|131i|放射性)'
        OR COALESCE(ll.execdeptname, '') LIKE '%核医学%'
        OR COALESCE(ll.applydeptname, '') LIKE '%核医学%'
    )
;

DROP TABLE IF EXISTS tmp.tmp_medtech_nm_dict_item_01_use_dept;
CREATE TABLE tmp.tmp_medtech_nm_dict_item_01_use_dept
(
    hospitalcode varchar(64),
    itemcode varchar(64),
    dept_ids text,
    dept_nos text,
    dept_names text
);

INSERT INTO tmp.tmp_medtech_nm_dict_item_01_use_dept
(
    hospitalcode,
    itemcode,
    dept_ids,
    dept_nos,
    dept_names
)
SELECT
    m.hospitalcode,
    m.itemcode,
    STRING_AGG(DISTINCT COALESCE(ll.execdeptcode, ll.applydeptcode, ''), ' ') AS dept_ids,
    STRING_AGG(DISTINCT COALESCE(ll.execdeptcode, ll.applydeptcode, ''), ' ') AS dept_nos,
    STRING_AGG(DISTINCT COALESCE(ll.execdeptname, '') || ' ' || COALESCE(ll.applydeptname, ''), ' ') AS dept_names
FROM tmp.tmp_medtech_nm_dict_item_main m
INNER JOIN ods_wn_lis.lis_result lr
    ON m.hospitalcode = lr.hospitalcode
    AND m.itemcode = lr.itemcode
INNER JOIN ods_wn_lis.lis_list ll
    ON lr.hospitalcode = ll.hospitalcode
    AND lr.applyno = ll.applyno
WHERE
    lr.lake_del_flag = 0
    AND ll.lake_del_flag = 0
    AND (
        COALESCE(ll.execdeptname, '') LIKE '%核医学%'
        OR COALESCE(ll.applydeptname, '') LIKE '%核医学%'
    )
GROUP BY
    m.hospitalcode,
    m.itemcode
;

DROP TABLE IF EXISTS tmp.tmp_medtech_nm_dict_item_99_final;
CREATE TABLE tmp.tmp_medtech_nm_dict_item_99_final
(
    INST_ID varchar(64),
    INST_NO varchar(64),
    INST_NAME varchar(128),
    ITEM_ID varchar(64),
    ITEM_NO varchar(64),
    ITEM_NAME varchar(128),
    NM_EXM_ITEM_FLAG varchar(8),
    DEPT_ID varchar(64),
    DEPT_NO varchar(64),
    DEPT_NAME varchar(128),
    NM_LAB_DEPT_FLAG varchar(8),
    IQC_REQ_FLAG varchar(8),
    IQC_DONE_FLAG varchar(8),
    EQA_JOIN_FLAG varchar(8),
    EQA_OFFERED_ELIGIBLE_FLAG varchar(8),
    BT_COMPAT_FLAG varchar(8),
    INTERLAB_FLAG varchar(8),
    TARGET_VALUE varchar(128),
    CV_NEED_FLAG varchar(8),
    EQA_SPEC_ORG_FLAG varchar(8),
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

INSERT INTO tmp.tmp_medtech_nm_dict_item_99_final
SELECT
    CAST(COALESCE(ii.instid, 0) AS varchar) AS INST_ID,
    CAST(COALESCE(ii.institemcode, CAST(ii.instid AS varchar), 'NA') AS varchar) AS INST_NO,
    CAST(COALESCE(li.examname, '核医学实验室') AS varchar) AS INST_NAME,
    CAST(li.itemcode AS varchar) AS ITEM_ID,
    CAST(li.itemcode AS varchar) AS ITEM_NO,
    CAST(li.itemname AS varchar) AS ITEM_NAME,
    CASE WHEN LOWER(COALESCE(li.itemname, '') || ' ' || COALESCE(li.examname, '') || ' ' || COALESCE(li.meanofclinic, '') || ' ' || COALESCE(use_dept.dept_names, '')) ~ '(核医学|pet|spect|骨显像|甲状腺|碘131|131i|放射性)' THEN '98175' ELSE '98176' END AS NM_EXM_ITEM_FLAG,
    CAST(COALESCE(use_dept.dept_ids, li.hospitalcode, 'NA') AS varchar) AS DEPT_ID,
    CAST(COALESCE(use_dept.dept_nos, li.hospitalcode, 'NA') AS varchar) AS DEPT_NO,
    CAST(COALESCE(use_dept.dept_names, 'NA') AS varchar) AS DEPT_NAME,
    CASE WHEN COALESCE(use_dept.dept_names, '') LIKE '%核医学%' THEN '98175' ELSE '98176' END AS NM_LAB_DEPT_FLAG,
    CASE WHEN COALESCE(CAST(ii.iqcflag AS varchar), '') IN ('1', 'Y', 'y', '是', '98175', 'true', 'TRUE') THEN '98175' ELSE '98176' END AS IQC_REQ_FLAG,
    CASE WHEN NULLIF(BTRIM(COALESCE(ii.qcevaluation, '') || COALESCE(ii.qcevaluation2, '')), '') IS NOT NULL THEN '98175' ELSE '98176' END AS IQC_DONE_FLAG,
    CASE WHEN COALESCE(CAST(ii.eqaflag AS varchar), '') IN ('1', 'Y', 'y', '是', '98175', 'true', 'TRUE') THEN '98175' ELSE '98176' END AS EQA_JOIN_FLAG,
    CASE WHEN NULLIF(BTRIM(COALESCE(ii.eqaflag, '')), '') IS NOT NULL THEN '98175' ELSE '98176' END AS EQA_OFFERED_ELIGIBLE_FLAG,
    CASE WHEN COALESCE(CAST(ii.btcompatibility AS varchar), '') IN ('1', 'Y', 'y', '是', '98175', 'true', 'TRUE') THEN '98175' ELSE '98176' END AS BT_COMPAT_FLAG,
    CASE WHEN NULLIF(BTRIM(COALESCE(ii.qcevaluation2, '')), '') IS NOT NULL THEN '98175' ELSE '98176' END AS INTERLAB_FLAG,
    CAST(COALESCE(ii.charrefer, ii.printrefer, CONCAT(CAST(ii.lowlimit AS varchar), '-', CAST(ii.upplimit AS varchar)), ii.unit) AS varchar) AS TARGET_VALUE,
    CASE WHEN ii.paniclow IS NOT NULL OR ii.panichigh IS NOT NULL OR NULLIF(BTRIM(COALESCE(ii.panicchar, '')), '') IS NOT NULL THEN '98175' ELSE '98176' END AS CV_NEED_FLAG,
    CASE WHEN COALESCE(CAST(ii.eqaflag AS varchar), '') IN ('1', 'Y', 'y', '是', '98175', 'true', 'TRUE') THEN '98175' ELSE '98176' END AS EQA_SPEC_ORG_FLAG,
    CAST(COALESCE(li.stopflag, '0') AS varchar) AS CURRENT_STATUS,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(org.id, '1') AS varchar) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    CAST(CASE WHEN COALESCE(li.stopflag, '0') IN ('1', 'Y', 'y') THEN 1 ELSE 0 END AS smallint) AS IS_DEL,
    clock_timestamp() AS CREATED_AT,
    clock_timestamp() AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(li.lake_modified_at AS varchar) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS varchar) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_medtech_nm_dict_item_main m
INNER JOIN ods_wn_lis.lis_item li
    ON li.hospitalcode = m.hospitalcode
    AND li.itemcode = m.itemcode
LEFT JOIN ods_wn_lis.lis_institem ii
    ON li.hospitalcode = ii.hospitalcode
    AND li.itemcode = ii.itemcode
LEFT JOIN tmp.tmp_medtech_nm_dict_item_01_use_dept use_dept
    ON li.hospitalcode = use_dept.hospitalcode
    AND li.itemcode = use_dept.itemcode
LEFT JOIN public.basedata_organization org
    ON li.hospitalcode = org.code
WHERE
    li.lake_del_flag = 0
    AND (ii.lake_del_flag = 0 OR ii.itemcode IS NULL)
;

DELETE FROM public.MEDTECH_NM_DICT_ITEM a
USING tmp.tmp_medtech_nm_dict_item_99_final b
WHERE
    a.INST_ID = b.INST_ID
    AND a.ITEM_ID = b.ITEM_ID
    AND a.SYS_SOID = b.SYS_SOID
    AND a.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
;

INSERT INTO public.MEDTECH_NM_DICT_ITEM (
    INST_ID,
    INST_NO,
    INST_NAME,
    ITEM_ID,
    ITEM_NO,
    ITEM_NAME,
    NM_EXM_ITEM_FLAG,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    NM_LAB_DEPT_FLAG,
    IQC_REQ_FLAG,
    IQC_DONE_FLAG,
    EQA_JOIN_FLAG,
    EQA_OFFERED_ELIGIBLE_FLAG,
    BT_COMPAT_FLAG,
    INTERLAB_FLAG,
    TARGET_VALUE,
    CV_NEED_FLAG,
    EQA_SPEC_ORG_FLAG,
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
    a.INST_ID,
    a.INST_NO,
    a.INST_NAME,
    a.ITEM_ID,
    a.ITEM_NO,
    a.ITEM_NAME,
    a.NM_EXM_ITEM_FLAG,
    a.DEPT_ID,
    a.DEPT_NO,
    a.DEPT_NAME,
    a.NM_LAB_DEPT_FLAG,
    a.IQC_REQ_FLAG,
    a.IQC_DONE_FLAG,
    a.EQA_JOIN_FLAG,
    a.EQA_OFFERED_ELIGIBLE_FLAG,
    a.BT_COMPAT_FLAG,
    a.INTERLAB_FLAG,
    a.TARGET_VALUE,
    a.CV_NEED_FLAG,
    a.EQA_SPEC_ORG_FLAG,
    a.CURRENT_STATUS,
    a.HOSP_SCOPE_SOID,
    a.HOSPITAL_SOID,
    a.SYS_SOID,
    a.IS_DEL,
    a.CREATED_AT,
    a.MODIFIED_AT,
    a.SYS_DATA_SOURCE,
    a.IS_SYNC,
    a.LOCAL_CREATED_AT,
    a.LOCAL_MODIFIED_AT,
    a.SOURCE_TABLE_CREATED_AT,
    a.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_medtech_nm_dict_item_99_final a
;
