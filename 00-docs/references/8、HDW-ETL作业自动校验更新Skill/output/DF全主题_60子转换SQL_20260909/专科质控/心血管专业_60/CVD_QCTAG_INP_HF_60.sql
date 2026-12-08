CREATE SCHEMA IF NOT EXISTS TMP;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_hf_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_hf_main
AS
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
WHERE (
    a.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_win60.CHART_MAIN g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_win60.INPATIENT_PARTICIPANT g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_win60.INPATIENT_RECORD g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_win60.INP_PATIENT_ENC_DIAGNOSIS g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_wn_lis.lis_list g1 ON g1.cureno = CAST(a.ENCOUNTER_ID AS VARCHAR)
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_wn_lis.lis_list ll ON ll.cureno = CAST(a.ENCOUNTER_ID AS VARCHAR)
INNER JOIN ods_wn_lis.lis_result g1 ON g1.applyno = ll.applyno AND g1.hospitalcode = ll.hospitalcode
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_win60.INP_CLI_ORDER g1
    ON CAST(g1.ENCOUNTER_ID AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
   AND COALESCE(g1.IS_DEL, 0) = 0
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.INPATIENT_ENCOUNTER a
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM g1
    ON CAST(g1.ENCOUNTER_ID AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
   AND COALESCE(g1.IS_DEL, 0) = 0
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.hospital_soid AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID
FROM public.inp_encounter a
WHERE (
    NULLIF(a.local_table_created_at, '')::timestamp >= ${QCTAG_INCREMENT_TIME}
    OR a.local_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
;

CREATE INDEX idx_tmp_cvd_qctag_inp_hf_main ON tmp.tmp_cvd_qctag_inp_hf_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

drop table if exists tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis_ranked;

create table tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis_ranked
as
select
            d.PATIENT_ENCOUNTER_DIAGNOSIS_ID,
            d.CURRENT_DIAGNOSIS_SEQ_NO,
            d.DIAGNOSIS_CODE,
            d.DIAGNOSIS_NO,
            d.DIAGNOSIS_CYCLE_STATUS,
            d.DIAGNOSIS_DATE,
            d.DIAGNOSIS_DESC,
            d.DIAGNOSIS_PRI_SEC_CODE,
            d.ENCOUNTER_ID,
            d.IS_DEL,
            d.PATIENT_ROLE_ID,
            d.SEQ_NO,
            row_number() over (partition by d.ENCOUNTER_ID order by d.SEQ_NO nulls last, d.CURRENT_DIAGNOSIS_SEQ_NO nulls last, d.DIAGNOSIS_DATE desc nulls last, d.PATIENT_ENCOUNTER_DIAGNOSIS_ID nulls last) as rn
from ods_win60.INP_PATIENT_ENC_DIAGNOSIS d
where
            CAST(d.DIAGNOSIS_PRI_SEC_CODE AS VARCHAR) = '98451'
            and COALESCE(d.IS_DEL, 0) = 0
;

drop table if exists tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis;

create table tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis
as
select
        dx.PATIENT_ENCOUNTER_DIAGNOSIS_ID,
        dx.CURRENT_DIAGNOSIS_SEQ_NO,
        dx.DIAGNOSIS_CODE,
        dx.DIAGNOSIS_NO,
        dx.DIAGNOSIS_CYCLE_STATUS,
        dx.DIAGNOSIS_DATE,
        dx.DIAGNOSIS_DESC,
        dx.DIAGNOSIS_PRI_SEC_CODE,
        dx.ENCOUNTER_ID,
        dx.IS_DEL,
        dx.PATIENT_ROLE_ID,
        dx.SEQ_NO
from tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis_ranked dx
where dx.rn = 1
;

drop table if exists TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_PROVIDER_ATTRIBUTE_RANKED;

create table TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_PROVIDER_ATTRIBUTE_RANKED
as
select
            p.ENCOUNTER_ID,
            p.EMPLOYEE_ID,
            DE.EMPLOYEE_NO,
            DE.EMPLOYEE_NAME,
            row_number() over (partition by p.ENCOUNTER_ID order by p.ORDER_NUM asc nulls last, p.PARTICIPANT_AT desc nulls last, p.CREATED_AT desc nulls last, p.MODIFIED_AT desc nulls last) as rn
from ods_win60.INPATIENT_PARTICIPANT p
LEFT JOIN public.value_set vs_participant_type
    ON CAST(p.INPAT_PARTICIPANT_TYPE_CODE AS VARCHAR) = CAST(vs_participant_type.value_id AS VARCHAR)
LEFT JOIN public.DICT_EMPLOYEE DE
    ON DE.EMPLOYEE_ID = CAST(p.EMPLOYEE_ID AS VARCHAR)
where
            COALESCE(p.IS_DEL, 0) = 0
            and vs_participant_type.code_system_id = '1000094'
            and vs_participant_type.value_id = '1000096'
            and vs_participant_type.is_del = 0
            and (p.EMPLOYEE_ID IS NOT NULL OR DE.EMPLOYEE_NO IS NOT NULL OR DE.EMPLOYEE_NAME IS NOT NULL)
;

drop table if exists TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_PROVIDER_ATTRIBUTE;

create table TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_PROVIDER_ATTRIBUTE
as
select
        r.ENCOUNTER_ID,
        r.EMPLOYEE_ID,
        r.EMPLOYEE_NO,
        r.EMPLOYEE_NAME
from TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_PROVIDER_ATTRIBUTE_RANKED r
where
        r.rn = 1
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    hf_flag_value VARCHAR(8),
    hf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_hf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    hf_flag_value,
    hf_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS hf_flag_value,
    1 AS hf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis_ranked src_hf_flag
    ON K.ENCOUNTER_ID = CAST(src_hf_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_hf_flag.IS_DEL, 0) = 0
   AND regexp_replace(upper(COALESCE(CAST(src_hf_flag.DIAGNOSIS_NO AS VARCHAR), '')), '\.', '', 'g') LIKE 'I50%'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_UCG_48H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_UCG_48H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    ucg_48h_flag_value VARCHAR(8),
    ucg_48h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_ucg_48h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_UCG_48H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_UCG_48H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    ucg_48h_flag_value,
    ucg_48h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS ucg_48h_flag_value,
    1 AS ucg_48h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.EXAM_TASK src_exam_task
    ON K.ENCOUNTER_ID = CAST(src_exam_task.EXAM_ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_exam_task.IS_DEL, 0) = 0
INNER JOIN ods_win60.EXAM_REPORT src_exam_report
    ON src_exam_task.EXAM_TASK_ID = src_exam_report.EXAM_TASK_ID
INNER JOIN ods_win60.PLATFORM_REPORT src_exam_platform
    ON src_exam_report.EXAM_REPORT_ID = src_exam_platform.PLATFORM_REPORT_ID
   AND (CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%超声心动图%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%经食管超声心动图%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%M型超声心动图%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%二维超声心动图%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%多普勒超声心动图%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%经胸超声心动图%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%胎儿超声心动图%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%超声心动图检查%' OR CAST(src_exam_platform.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%入院48小时内完成超声心动图检查%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_VOL_OVERLOAD_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_VOL_OVERLOAD_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    vol_overload_flag_value VARCHAR(8),
    vol_overload_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_vol_overload_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_VOL_OVERLOAD_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_VOL_OVERLOAD_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    vol_overload_flag_value,
    vol_overload_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS vol_overload_flag_value,
    1 AS vol_overload_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.CHART_MAIN src_vol_overload_flag
    ON K.ENCOUNTER_ID = CAST(src_vol_overload_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_vol_overload_flag.IS_DEL, 0) = 0
   AND src_vol_overload_flag.CHART_MAIN_AT IS NOT NULL
INNER JOIN public.value_set vs_vol_overload_flag
    ON CAST(src_vol_overload_flag.CHART_TEMPLATE_TYPE_CODE AS VARCHAR) = vs_vol_overload_flag.value_id
   AND vs_vol_overload_flag.code_system_id = '399282923'
   AND COALESCE(vs_vol_overload_flag.is_del, 0) = 0
   AND (CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%临床症状不明显［亚临床］的%' OR CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%亚临床的%' OR CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%B超脏器功能评估%' OR CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%精神科B类量表测查%' OR CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%简易智能精神状态量表%' OR CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%精神科量表测查%' OR CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%认知功能量表%' OR CAST(vs_vol_overload_flag.value_desc AS VARCHAR) ILIKE '%心理测评量表%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIURETIC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIURETIC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    diuretic_flag_value VARCHAR(8),
    diuretic_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_diuretic_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIURETIC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIURETIC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    diuretic_flag_value,
    diuretic_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS diuretic_flag_value,
    1 AS diuretic_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM src_diuretic_flag
    ON K.ENCOUNTER_ID = CAST(src_diuretic_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_diuretic_flag.IS_DEL, 0) = 0
   AND (CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%十八味诃子利尿%' OR CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%利尿八味%' OR CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%螺内酯%' OR CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%托拉塞米%' OR CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%呋塞米%' OR CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方呋塞米%' OR CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氢氯噻嗪%' OR CAST(src_diuretic_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%螺内酯等利尿剂%')
   AND src_diuretic_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_INP_CRT_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_INP_CRT_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    inp_crt_flag_value VARCHAR(8),
    inp_crt_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_inp_crt_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_INP_CRT_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_INP_CRT_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    inp_crt_flag_value,
    inp_crt_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS inp_crt_flag_value,
    1 AS inp_crt_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO src_inp_crt_flag
    ON K.ENCOUNTER_ID = src_inp_crt_flag.INHOSPITALNO
   AND COALESCE(src_inp_crt_flag.ARCHSTATE, '0') = '0'
   AND (src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步起搏器置入未提及去除心脏纤颤，全系统[CRT-P]%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步起搏器置换术%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步除颤器置入术%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%仅置入或置换心脏再同步起搏器脉冲发生器[CRT-P]%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步起搏器脉冲发生器置入术%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步起搏器脉冲发生器置换术%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步除颤器脉冲发生器置入术%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步除颤器脉冲发生器置换术%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步化治疗(CRT)%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%住院期间行心脏再同步化治疗(CRT)%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%心脏再同步化治疗(CRT%' OR src_inp_crt_flag.DESIGNEDOPTNAME ILIKE '%住院期间行心脏再同步化治疗(CRT%')
   AND src_inp_crt_flag.APPLY_OPERATOR_TIME IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_arni_flag_value VARCHAR(8),
    dis_arni_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_arni_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_arni_flag_value,
    dis_arni_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_arni_flag_value,
    1 AS dis_arni_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM src_dis_arni_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_arni_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_arni_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%缬沙坦%' OR CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%缬沙坦氢氯噻嗪%' OR CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%缬沙坦氨氯地平%' OR CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%沙库巴曲缬沙坦钠%' OR CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素受体脑啡肽酶抑制剂%' OR CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素受体脑啡肽酶抑制剂(ARNI)%' OR CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%沙库巴曲缬沙坦等ARNI类药物%' OR CAST(src_dis_arni_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素受体脑啡肽酶抑制剂(ARNI%')
   AND src_dis_arni_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_acei_flag_value VARCHAR(8),
    dis_acei_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_acei_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_acei_flag_value,
    dis_acei_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_acei_flag_value,
    1 AS dis_acei_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM src_dis_acei_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_acei_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_acei_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%贝那普利%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%培哚普利吲达帕胺%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%卡托普利%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%依那普利叶酸%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%咪达普利%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方卡托普利%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%依那普利氢氯噻嗪%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%莫西普利%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素转换酶抑制剂%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素转换酶抑制剂(ACEI)%' OR CAST(src_dis_acei_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素转换酶抑制剂(ACEI%')
   AND src_dis_acei_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_arb_flag_value VARCHAR(8),
    dis_arb_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_arb_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_arb_flag_value,
    dis_arb_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_arb_flag_value,
    1 AS dis_arb_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM src_dis_arb_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_arb_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_arb_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%奥美沙坦酯氢氯噻嗪%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%厄贝沙坦氢氯噻嗪%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氯沙坦钾%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氯沙坦钾氢氯噻嗪%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%缬沙坦%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%缬沙坦氢氯噻嗪%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氯沙坦%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%缬沙坦氨氯地平%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素受体拮抗剂%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素受体拮抗剂(ARB)%' OR CAST(src_dis_arb_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素受体拮抗剂(ARB%')
   AND src_dis_arb_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_bb_hf_flag_value VARCHAR(8),
    dis_bb_hf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_bb_hf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_bb_hf_flag_value,
    dis_bb_hf_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_bb_hf_flag_value,
    1 AS dis_bb_hf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM src_dis_bb_hf_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_bb_hf_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_bb_hf_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%美托洛尔%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普萘洛尔%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔氢氯噻嗪%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方普萘洛尔咖啡因%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%β受体阻滞剂(美托洛尔%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替洛尔等)%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替洛尔等β受体阻滞剂%' OR CAST(src_dis_bb_hf_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替洛尔%')
   AND src_dis_bb_hf_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_disch_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    disch_death_flag_value,
    disch_death_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS disch_death_flag_value,
    1 AS disch_death_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INPATIENT_EMR_SET emr_set
    ON K.ENCOUNTER_ID = CAST(emr_set.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(emr_set.IS_DEL, 0) = 0
INNER JOIN ods_win60.EMR_TEMPLATE_MONITORING tmpl
    ON emr_set.INP_MRT_MONITOR_ID = tmpl.EMR_MRT_MONITOR_ID
   AND (CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录单%' OR CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录%')
   AND COALESCE(tmpl.IS_DEL, 0) = 0
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    death_flag_value VARCHAR(8),
    death_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    death_flag_value,
    death_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS death_flag_value,
    1 AS death_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INPATIENT_EMR_SET emr_set
    ON K.ENCOUNTER_ID = CAST(emr_set.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(emr_set.IS_DEL, 0) = 0
INNER JOIN ods_win60.EMR_TEMPLATE_MONITORING tmpl
    ON emr_set.INP_MRT_MONITOR_ID = tmpl.EMR_MRT_MONITOR_ID
   AND (CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录单%' OR CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录%')
   AND COALESCE(tmpl.IS_DEL, 0) = 0
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    hf_readmit_30d_flag_value VARCHAR(8),
    hf_readmit_30d_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_hf_readmit_30d_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    hf_readmit_30d_flag_value,
    hf_readmit_30d_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS hf_readmit_30d_flag_value,
    1 AS hf_readmit_30d_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis_ranked src_hf_readmit_30d_flag
    ON K.ENCOUNTER_ID = CAST(src_hf_readmit_30d_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_hf_readmit_30d_flag.IS_DEL, 0) = 0
   AND CAST(src_hf_readmit_30d_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I50%'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DTH_30D_DIS_HF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DTH_30D_DIS_HF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dth_30d_dis_hf_flag_value VARCHAR(8),
    dth_30d_dis_hf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dth_30d_dis_hf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DTH_30D_DIS_HF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DTH_30D_DIS_HF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dth_30d_dis_hf_flag_value,
    dth_30d_dis_hf_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dth_30d_dis_hf_flag_value,
    1 AS dth_30d_dis_hf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INPATIENT_EMR_SET emr_set
    ON K.ENCOUNTER_ID = CAST(emr_set.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(emr_set.IS_DEL, 0) = 0
INNER JOIN ods_win60.EMR_TEMPLATE_MONITORING tmpl
    ON emr_set.INP_MRT_MONITOR_ID = tmpl.EMR_MRT_MONITOR_ID
   AND (CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录单%' OR CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录%')
   AND COALESCE(tmpl.IS_DEL, 0) = 0
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS dis_arni_flag_value,
       1 AS dis_arni_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER O
    ON CAST(O.ENCOUNTER_ID AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(O.IS_DEL, 0) = 0
   AND CAST(O.cli_order_scenario_code AS VARCHAR) = '399201295'
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.cli_order_id = O.cli_order_id
   AND COALESCE(OI.IS_DEL, 0) = 0
WHERE (COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%沙库巴曲%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%脑啡肽%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%ARNI%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_arni_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS dis_acei_flag_value,
       1 AS dis_acei_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER O
    ON CAST(O.ENCOUNTER_ID AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(O.IS_DEL, 0) = 0
   AND CAST(O.cli_order_scenario_code AS VARCHAR) = '399201295'
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.cli_order_id = O.cli_order_id
   AND COALESCE(OI.IS_DEL, 0) = 0
WHERE (COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%普利%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%血管紧张素转换酶%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%ACEI%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_acei_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS dis_arb_flag_value,
       1 AS dis_arb_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER O
    ON CAST(O.ENCOUNTER_ID AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(O.IS_DEL, 0) = 0
   AND CAST(O.cli_order_scenario_code AS VARCHAR) = '399201295'
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.cli_order_id = O.cli_order_id
   AND COALESCE(OI.IS_DEL, 0) = 0
WHERE (COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%沙坦%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%血管紧张素受体拮抗剂%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%ARB%')
  AND COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') NOT ILIKE '%沙库巴曲%'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_arb_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS dis_bb_hf_flag_value,
       1 AS dis_bb_hf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER O
    ON CAST(O.ENCOUNTER_ID AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(O.IS_DEL, 0) = 0
   AND CAST(O.cli_order_scenario_code AS VARCHAR) = '399201295'
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.cli_order_id = O.cli_order_id
   AND COALESCE(OI.IS_DEL, 0) = 0
WHERE (COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%美托洛尔%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%比索洛尔%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%卡维地洛%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%普萘洛尔%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%阿替洛尔%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%洛尔%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%β受体阻滞%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_bb_hf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_MRA_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_MRA_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS dis_mra_flag_value,
       1 AS dis_mra_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INP_CLI_ORDER O
    ON CAST(O.ENCOUNTER_ID AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(O.IS_DEL, 0) = 0
   AND CAST(O.cli_order_scenario_code AS VARCHAR) = '399201295'
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM OI
    ON OI.cli_order_id = O.cli_order_id
   AND COALESCE(OI.IS_DEL, 0) = 0
WHERE (COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%螺内酯%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%依普利酮%'
    OR COALESCE(OI.order_item_content, OI.cs_name, OI.goods_name, '') ILIKE '%醛固酮受体拮抗%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_dis_mra_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_MRA_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS disch_death_flag_value,
       1 AS disch_death_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN public.inp_encounter IE
    ON IE.encounter_id = K.ENCOUNTER_ID
   AND COALESCE(IE.is_del, 0) = 0
WHERE COALESCE(IE.discharge_outcome_name, '') ILIKE '%死亡%'
   OR COALESCE(IE.discharge_outcome_no, '') = '5'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_disch_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS AS
SELECT ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS death_flag_value,
       1 AS death_flag_flag
FROM TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS
GROUP BY ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS hf_readmit_30d_flag_value,
       1 AS hf_readmit_30d_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_FLAG_EXISTS F_HF
    ON F_HF.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_HF.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_HF.SYS_SOID = K.SYS_SOID
INNER JOIN public.inp_encounter E0
    ON E0.encounter_id = K.ENCOUNTER_ID
   AND COALESCE(E0.is_del, 0) = 0
INNER JOIN public.inp_encounter E1
    ON E1.person_id = E0.person_id
   AND COALESCE(E1.is_del, 0) = 0
   AND E1.encounter_id <> E0.encounter_id
   AND E1.admitted_at > COALESCE(E0.discharged_from_hospital_at, E0.discharged_at)
   AND E1.admitted_at <= COALESCE(E0.discharged_from_hospital_at, E0.discharged_at) + INTERVAL '30 days'
INNER JOIN ods_win60.INP_PATIENT_ENC_DIAGNOSIS D1
    ON CAST(D1.ENCOUNTER_ID AS VARCHAR) = E1.encounter_id
   AND COALESCE(D1.IS_DEL, 0) = 0
   AND regexp_replace(upper(COALESCE(CAST(D1.DIAGNOSIS_NO AS VARCHAR), CAST(D1.DIAGNOSIS_CODE AS VARCHAR), '')), '\.', '', 'g') LIKE 'I50%'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_hf_readmit_30d_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_NP_24H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_NP_24H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    np_24h_flag_value VARCHAR(8),
    np_24h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_hf_60_np_24h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_NP_24H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_NP_24H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    np_24h_flag_value,
    np_24h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS np_24h_flag_value,
    1 AS np_24h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_FLAG_EXISTS F_HF
    ON F_HF.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_HF.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_HF.SYS_SOID = K.SYS_SOID
INNER JOIN ods_win60.INPATIENT_ENCOUNTER IE_NP
    ON K.ENCOUNTER_ID = CAST(IE_NP.ENCOUNTER_ID AS VARCHAR)
   AND COALESCE(IE_NP.IS_DEL, 0) = 0
INNER JOIN ods_wn_lis.lis_list LL
    ON LL.cureno = K.ENCOUNTER_ID
   AND COALESCE(LL.lake_del_flag, 0) = 0
   AND COALESCE(LL.applytime, LL.exectime, LL.reporttime, LL.pubdatetime, LL.verifydate) >= IE_NP.ADMITTED_AT
   AND COALESCE(LL.applytime, LL.exectime, LL.reporttime, LL.pubdatetime, LL.verifydate) < IE_NP.ADMITTED_AT + INTERVAL '24 hours'
INNER JOIN ods_wn_lis.lis_result LR
    ON LR.applyno = LL.applyno
   AND LR.hospitalcode = LL.hospitalcode
   AND COALESCE(LR.lake_del_flag, 0) = 0
   AND (
          COALESCE(CAST(LR.itemname AS VARCHAR), '') ILIKE ANY (ARRAY['%BNP%','%NT-pro%','%NTpro%','%脑钠%','%利钠%'])
       OR COALESCE(CAST(LL.examname AS VARCHAR), '') ILIKE ANY (ARRAY['%BNP%','%NT-pro%','%NTpro%','%脑钠%','%利钠%'])
       OR COALESCE(CAST(LL.reporttitle AS VARCHAR), '') ILIKE ANY (ARRAY['%BNP%','%NT-pro%','%NTpro%','%脑钠%','%利钠%'])
   )
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_FLAG_CALIBER;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_FLAG_CALIBER (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    hf_flag_value VARCHAR(8),
    hf_flag_flag INT4 NOT NULL,
    hf_flag_caliber_source VARCHAR(128) NOT NULL,
    hf_flag_caliber_priority INT4 NOT NULL,
    ucg_48h_flag_value VARCHAR(8),
    ucg_48h_flag_flag INT4 NOT NULL,
    ucg_48h_flag_caliber_source VARCHAR(128) NOT NULL,
    ucg_48h_flag_caliber_priority INT4 NOT NULL,
    vol_overload_flag_value VARCHAR(8),
    vol_overload_flag_flag INT4 NOT NULL,
    vol_overload_flag_caliber_source VARCHAR(128) NOT NULL,
    vol_overload_flag_caliber_priority INT4 NOT NULL,
    diuretic_flag_value VARCHAR(8),
    diuretic_flag_flag INT4 NOT NULL,
    diuretic_flag_caliber_source VARCHAR(128) NOT NULL,
    diuretic_flag_caliber_priority INT4 NOT NULL,
    inp_crt_flag_value VARCHAR(8),
    inp_crt_flag_flag INT4 NOT NULL,
    inp_crt_flag_caliber_source VARCHAR(128) NOT NULL,
    inp_crt_flag_caliber_priority INT4 NOT NULL,
    dis_arni_flag_value VARCHAR(8),
    dis_arni_flag_flag INT4 NOT NULL,
    dis_arni_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_arni_flag_caliber_priority INT4 NOT NULL,
    dis_acei_flag_value VARCHAR(8),
    dis_acei_flag_flag INT4 NOT NULL,
    dis_acei_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_acei_flag_caliber_priority INT4 NOT NULL,
    dis_arb_flag_value VARCHAR(8),
    dis_arb_flag_flag INT4 NOT NULL,
    dis_arb_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_arb_flag_caliber_priority INT4 NOT NULL,
    dis_bb_hf_flag_value VARCHAR(8),
    dis_bb_hf_flag_flag INT4 NOT NULL,
    dis_bb_hf_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_bb_hf_flag_caliber_priority INT4 NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL,
    disch_death_flag_caliber_source VARCHAR(128) NOT NULL,
    disch_death_flag_caliber_priority INT4 NOT NULL,
    death_flag_value VARCHAR(8),
    death_flag_flag INT4 NOT NULL,
    death_flag_caliber_source VARCHAR(128) NOT NULL,
    death_flag_caliber_priority INT4 NOT NULL,
    hf_readmit_30d_flag_value VARCHAR(8),
    hf_readmit_30d_flag_flag INT4 NOT NULL,
    hf_readmit_30d_flag_caliber_source VARCHAR(128) NOT NULL,
    hf_readmit_30d_flag_caliber_priority INT4 NOT NULL,
    dth_30d_dis_hf_flag_value VARCHAR(8),
    dth_30d_dis_hf_flag_flag INT4 NOT NULL,
    dth_30d_dis_hf_flag_caliber_source VARCHAR(128) NOT NULL,
    dth_30d_dis_hf_flag_caliber_priority INT4 NOT NULL
);

CREATE INDEX IDX_TMP_HDW_CVD_QCTAG_INP_HF_60_FLAG_CALIBER ON TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_FLAG_CALIBER (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_FLAG_CALIBER (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    hf_flag_value,
    hf_flag_flag,
    hf_flag_caliber_source,
    hf_flag_caliber_priority,
    ucg_48h_flag_value,
    ucg_48h_flag_flag,
    ucg_48h_flag_caliber_source,
    ucg_48h_flag_caliber_priority,
    vol_overload_flag_value,
    vol_overload_flag_flag,
    vol_overload_flag_caliber_source,
    vol_overload_flag_caliber_priority,
    diuretic_flag_value,
    diuretic_flag_flag,
    diuretic_flag_caliber_source,
    diuretic_flag_caliber_priority,
    inp_crt_flag_value,
    inp_crt_flag_flag,
    inp_crt_flag_caliber_source,
    inp_crt_flag_caliber_priority,
    dis_arni_flag_value,
    dis_arni_flag_flag,
    dis_arni_flag_caliber_source,
    dis_arni_flag_caliber_priority,
    dis_acei_flag_value,
    dis_acei_flag_flag,
    dis_acei_flag_caliber_source,
    dis_acei_flag_caliber_priority,
    dis_arb_flag_value,
    dis_arb_flag_flag,
    dis_arb_flag_caliber_source,
    dis_arb_flag_caliber_priority,
    dis_bb_hf_flag_value,
    dis_bb_hf_flag_flag,
    dis_bb_hf_flag_caliber_source,
    dis_bb_hf_flag_caliber_priority,
    disch_death_flag_value,
    disch_death_flag_flag,
    disch_death_flag_caliber_source,
    disch_death_flag_caliber_priority,
    death_flag_value,
    death_flag_flag,
    death_flag_caliber_source,
    death_flag_caliber_priority,
    hf_readmit_30d_flag_value,
    hf_readmit_30d_flag_flag,
    hf_readmit_30d_flag_caliber_source,
    hf_readmit_30d_flag_caliber_priority,
    dth_30d_dis_hf_flag_value,
    dth_30d_dis_hf_flag_flag,
    dth_30d_dis_hf_flag_caliber_source,
    dth_30d_dis_hf_flag_caliber_priority
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    COALESCE(F_HF_FLAG.hf_flag_value, CAST('98176' AS VARCHAR(64))) AS hf_flag_value,
    COALESCE(F_HF_FLAG.hf_flag_flag, 0) AS hf_flag_flag,
    'hf_flag_caliber_01' AS hf_flag_caliber_source,
    10 AS hf_flag_caliber_priority,
    COALESCE(F_UCG_48H_FLAG.ucg_48h_flag_value, CAST('98176' AS VARCHAR(64))) AS ucg_48h_flag_value,
    COALESCE(F_UCG_48H_FLAG.ucg_48h_flag_flag, 0) AS ucg_48h_flag_flag,
    'ucg_48h_flag_caliber_01' AS ucg_48h_flag_caliber_source,
    10 AS ucg_48h_flag_caliber_priority,
    COALESCE(F_VOL_OVERLOAD_FLAG.vol_overload_flag_value, CAST('98176' AS VARCHAR(64))) AS vol_overload_flag_value,
    COALESCE(F_VOL_OVERLOAD_FLAG.vol_overload_flag_flag, 0) AS vol_overload_flag_flag,
    'vol_overload_flag_caliber_01' AS vol_overload_flag_caliber_source,
    10 AS vol_overload_flag_caliber_priority,
    COALESCE(F_DIURETIC_FLAG.diuretic_flag_value, CAST('98176' AS VARCHAR(64))) AS diuretic_flag_value,
    COALESCE(F_DIURETIC_FLAG.diuretic_flag_flag, 0) AS diuretic_flag_flag,
    'diuretic_flag_caliber_01' AS diuretic_flag_caliber_source,
    10 AS diuretic_flag_caliber_priority,
    COALESCE(F_INP_CRT_FLAG.inp_crt_flag_value, CAST('98176' AS VARCHAR(64))) AS inp_crt_flag_value,
    COALESCE(F_INP_CRT_FLAG.inp_crt_flag_flag, 0) AS inp_crt_flag_flag,
    'inp_crt_flag_caliber_01' AS inp_crt_flag_caliber_source,
    10 AS inp_crt_flag_caliber_priority,
    COALESCE(F_DIS_ARNI_FLAG.dis_arni_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_arni_flag_value,
    COALESCE(F_DIS_ARNI_FLAG.dis_arni_flag_flag, 0) AS dis_arni_flag_flag,
    'dis_arni_flag_caliber_01' AS dis_arni_flag_caliber_source,
    10 AS dis_arni_flag_caliber_priority,
    COALESCE(F_DIS_ACEI_FLAG.dis_acei_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_acei_flag_value,
    COALESCE(F_DIS_ACEI_FLAG.dis_acei_flag_flag, 0) AS dis_acei_flag_flag,
    'dis_acei_flag_caliber_01' AS dis_acei_flag_caliber_source,
    10 AS dis_acei_flag_caliber_priority,
    COALESCE(F_DIS_ARB_FLAG.dis_arb_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_arb_flag_value,
    COALESCE(F_DIS_ARB_FLAG.dis_arb_flag_flag, 0) AS dis_arb_flag_flag,
    'dis_arb_flag_caliber_01' AS dis_arb_flag_caliber_source,
    10 AS dis_arb_flag_caliber_priority,
    COALESCE(F_DIS_BB_HF_FLAG.dis_bb_hf_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_bb_hf_flag_value,
    COALESCE(F_DIS_BB_HF_FLAG.dis_bb_hf_flag_flag, 0) AS dis_bb_hf_flag_flag,
    'dis_bb_hf_flag_caliber_01' AS dis_bb_hf_flag_caliber_source,
    10 AS dis_bb_hf_flag_caliber_priority,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_value, CAST('98176' AS VARCHAR(64))) AS disch_death_flag_value,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_flag, 0) AS disch_death_flag_flag,
    'disch_death_flag_caliber_01' AS disch_death_flag_caliber_source,
    10 AS disch_death_flag_caliber_priority,
    COALESCE(F_DEATH_FLAG.death_flag_value, CAST('98176' AS VARCHAR(64))) AS death_flag_value,
    COALESCE(F_DEATH_FLAG.death_flag_flag, 0) AS death_flag_flag,
    'death_flag_caliber_01' AS death_flag_caliber_source,
    10 AS death_flag_caliber_priority,
    COALESCE(F_HF_READMIT_30D_FLAG.hf_readmit_30d_flag_value, CAST('98176' AS VARCHAR(64))) AS hf_readmit_30d_flag_value,
    COALESCE(F_HF_READMIT_30D_FLAG.hf_readmit_30d_flag_flag, 0) AS hf_readmit_30d_flag_flag,
    'hf_readmit_30d_flag_caliber_01' AS hf_readmit_30d_flag_caliber_source,
    10 AS hf_readmit_30d_flag_caliber_priority,
    COALESCE(F_DTH_30D_DIS_HF_FLAG.dth_30d_dis_hf_flag_value, CAST('98176' AS VARCHAR(64))) AS dth_30d_dis_hf_flag_value,
    COALESCE(F_DTH_30D_DIS_HF_FLAG.dth_30d_dis_hf_flag_flag, 0) AS dth_30d_dis_hf_flag_flag,
    'dth_30d_dis_hf_flag_caliber_01' AS dth_30d_dis_hf_flag_caliber_source,
    10 AS dth_30d_dis_hf_flag_caliber_priority
FROM tmp.tmp_cvd_qctag_inp_hf_main K
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_FLAG_EXISTS F_HF_FLAG
    ON F_HF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_HF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_HF_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_UCG_48H_FLAG_EXISTS F_UCG_48H_FLAG
    ON F_UCG_48H_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_UCG_48H_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_UCG_48H_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_VOL_OVERLOAD_FLAG_EXISTS F_VOL_OVERLOAD_FLAG
    ON F_VOL_OVERLOAD_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_VOL_OVERLOAD_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_VOL_OVERLOAD_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIURETIC_FLAG_EXISTS F_DIURETIC_FLAG
    ON F_DIURETIC_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIURETIC_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIURETIC_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_INP_CRT_FLAG_EXISTS F_INP_CRT_FLAG
    ON F_INP_CRT_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_INP_CRT_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_INP_CRT_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARNI_FLAG_EXISTS F_DIS_ARNI_FLAG
    ON F_DIS_ARNI_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_ARNI_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_ARNI_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ACEI_FLAG_EXISTS F_DIS_ACEI_FLAG
    ON F_DIS_ACEI_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_ACEI_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_ACEI_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_ARB_FLAG_EXISTS F_DIS_ARB_FLAG
    ON F_DIS_ARB_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_ARB_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_ARB_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_BB_HF_FLAG_EXISTS F_DIS_BB_HF_FLAG
    ON F_DIS_BB_HF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_BB_HF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_BB_HF_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DISCH_DEATH_FLAG_EXISTS F_DISCH_DEATH_FLAG
    ON F_DISCH_DEATH_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DISCH_DEATH_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DISCH_DEATH_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DEATH_FLAG_EXISTS F_DEATH_FLAG
    ON F_DEATH_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DEATH_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DEATH_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_HF_READMIT_30D_FLAG_EXISTS F_HF_READMIT_30D_FLAG
    ON F_HF_READMIT_30D_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_HF_READMIT_30D_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_HF_READMIT_30D_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DTH_30D_DIS_HF_FLAG_EXISTS F_DTH_30D_DIS_HF_FLAG
    ON F_DTH_30D_DIS_HF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DTH_30D_DIS_HF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DTH_30D_DIS_HF_FLAG.SYS_SOID = K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TEMP_HDW_CVD_QCTAG_INP_HF_60;

CREATE TABLE TMP.TEMP_HDW_CVD_QCTAG_INP_HF_60 (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_TYPE_CODE VARCHAR(64),
    ENCOUNTER_TYPE_NO VARCHAR(64),
    ENCOUNTER_TYPE_NAME VARCHAR(128),
    PERSON_ID VARCHAR(64),
    FULL_NAME VARCHAR(128),
    BIRTH_DATE DATE,
    GENDER_CODE VARCHAR(64),
    GENDER_NO VARCHAR(64),
    GENDER_NAME VARCHAR(128),
    RECORD_AT TIMESTAMP,
    ADMIT_AT TIMESTAMP,
    ADMIT_DEPT_ID VARCHAR(64),
    ADMIT_DEPT_NO VARCHAR(32),
    ADMIT_DEPT_NAME VARCHAR(64),
    DISCHARGE_AT TIMESTAMP,
    DISCH_DEPT_ID VARCHAR(64),
    DISCH_DEPT_NO VARCHAR(32),
    DISCH_DEPT_NAME VARCHAR(64),
    ATTENDING_DOCTOR_ID VARCHAR(64),
    ATTENDING_DOCTOR_NO VARCHAR(64),
    ATTENDING_DOCTOR_NAME VARCHAR(128),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(128),
    HF_FLAG VARCHAR(8),
    NP_24H_FLAG VARCHAR(8),
    UCG_48H_FLAG VARCHAR(8),
    VOL_OVERLOAD_FLAG VARCHAR(8),
    DIURETIC_FLAG VARCHAR(8),
    INP_CRT_FLAG VARCHAR(8),
    DIS_ARNI_FLAG VARCHAR(8),
    DIS_ACEI_FLAG VARCHAR(8),
    DIS_ARB_FLAG VARCHAR(8),
    DIS_BB_HF_FLAG VARCHAR(8),
    DIS_MRA_FLAG VARCHAR(8),
    DISCH_DEATH_FLAG VARCHAR(8),
    DEATH_FLAG VARCHAR(8),
    DEATH_AT TIMESTAMP,
    FU_30D_FLAG VARCHAR(8),
    HF_READMIT_30D_FLAG VARCHAR(8),
    DTH_30D_DIS_HF_FLAG VARCHAR(8),
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    LOCAL_TABLE_CREATED_AT TIMESTAMP,
    LAKE_MODIFIED_AT TIMESTAMP,
    hf_flag_flag INT4,
    ucg_48h_flag_flag INT4,
    vol_overload_flag_flag INT4,
    diuretic_flag_flag INT4,
    inp_crt_flag_flag INT4,
    dis_arni_flag_flag INT4,
    dis_acei_flag_flag INT4,
    dis_arb_flag_flag INT4,
    dis_bb_hf_flag_flag INT4,
    disch_death_flag_flag INT4,
    death_flag_flag INT4,
    hf_readmit_30d_flag_flag INT4,
    dth_30d_dis_hf_flag_flag INT4
);

CREATE INDEX IDX_TEMP_HDW_CVD_QCTAG_INP_HF_60 ON TMP.TEMP_HDW_CVD_QCTAG_INP_HF_60 (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TEMP_HDW_CVD_QCTAG_INP_HF_60 (
    ENCOUNTER_ID, ENCOUNTER_TYPE_CODE, ENCOUNTER_TYPE_NO, ENCOUNTER_TYPE_NAME,
    PERSON_ID, FULL_NAME, BIRTH_DATE, GENDER_CODE, GENDER_NO, GENDER_NAME,
    RECORD_AT, ADMIT_AT, ADMIT_DEPT_ID, ADMIT_DEPT_NO, ADMIT_DEPT_NAME,
    DISCHARGE_AT, DISCH_DEPT_ID, DISCH_DEPT_NO, DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID, ATTENDING_DOCTOR_NO, ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO, PRIMARY_DIAG_NAME, HF_FLAG, NP_24H_FLAG, UCG_48H_FLAG,
    VOL_OVERLOAD_FLAG, DIURETIC_FLAG, INP_CRT_FLAG, DIS_ARNI_FLAG, DIS_ACEI_FLAG,
    DIS_ARB_FLAG, DIS_BB_HF_FLAG, DIS_MRA_FLAG, DISCH_DEATH_FLAG, DEATH_FLAG, DEATH_AT,
    FU_30D_FLAG, HF_READMIT_30D_FLAG, DTH_30D_DIS_HF_FLAG, CURRENT_STATUS,
    HOSPITAL_AREA_ID, HOSPITAL_AREA_NO, HOSP_SCOPE_SOID, HOSPITAL_SOID, SYS_SOID,
    IS_DEL, CREATED_AT, MODIFIED_AT, LOCAL_TABLE_CREATED_AT, LAKE_MODIFIED_AT,
    hf_flag_flag, ucg_48h_flag_flag, vol_overload_flag_flag, diuretic_flag_flag,
    inp_crt_flag_flag, dis_arni_flag_flag, dis_acei_flag_flag, dis_arb_flag_flag,
    dis_bb_hf_flag_flag, disch_death_flag_flag, death_flag_flag,
    hf_readmit_30d_flag_flag, dth_30d_dis_hf_flag_flag
)
SELECT
    a.ENCOUNTER_ID,
    a.ENCOUNTER_TYPE_CODE,
    vs_encounter_type.value_no,
    vs_encounter_type.value_desc,
    a.PERSON_ID,
    a.FULL_NAME,
    a.BIRTH_DATE,
    a.GENDER_CODE,
    vs_gender.value_no,
    vs_gender.value_desc,
    NULL::TIMESTAMP,
    a.ADMITTED_AT,
    a.CURRENT_DEPT_ID,
    admit_dept_org.code,
    admit_dept_org.name,
    a.DISCHARGED_FROM_HOSPITAL_AT,
    a.CURRENT_DEPT_ID,
    disch_dept_org.code,
    disch_dept_org.name,
    P_PROVIDER_1.EMPLOYEE_ID::VARCHAR(64),
    P_PROVIDER_1.EMPLOYEE_NO::VARCHAR(64),
    P_PROVIDER_1.EMPLOYEE_NAME::VARCHAR(128),
    src_inp_patient_enc_diagnosis.DIAGNOSIS_NO,
    src_inp_patient_enc_diagnosis.DIAGNOSIS_DESC,
    F_FLAGS.hf_flag_value,
    COALESCE(F_NP_24H_FLAG.np_24h_flag_value, '98176'),
    F_FLAGS.ucg_48h_flag_value,
    F_FLAGS.vol_overload_flag_value,
    F_FLAGS.diuretic_flag_value,
    F_FLAGS.inp_crt_flag_value,
    F_FLAGS.dis_arni_flag_value,
    F_FLAGS.dis_acei_flag_value,
    F_FLAGS.dis_arb_flag_value,
    F_FLAGS.dis_bb_hf_flag_value,
    COALESCE(F_DIS_MRA_FLAG.dis_mra_flag_value, '98176'),
    F_FLAGS.disch_death_flag_value,
    F_FLAGS.death_flag_value,
    CASE WHEN COALESCE(F_FLAGS.disch_death_flag_value, '98176') = '98175'
         THEN COALESCE(a.DISCHARGED_FROM_WARD_AT, a.DISCHARGED_FROM_HOSPITAL_AT, a.DISCHARGED_AT)::TIMESTAMP
         ELSE NULL END,
    '98176',
    F_FLAGS.hf_readmit_30d_flag_value,
    F_FLAGS.dth_30d_dis_hf_flag_value,
    CASE WHEN COALESCE(a.IS_DEL, 0) = 0 THEN '1' ELSE '2' END,
    a.SOURCE_HOSPITAL_AREA_ID,
    hospital_area_org.code,
    org.id,
    COALESCE(org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    'ods',
    a.IS_DEL,
    a.CREATED_AT,
    a.MODIFIED_AT,
    NOW(),
    a.LAKE_MODIFIED_AT,
    COALESCE(F_FLAGS.hf_flag_flag, 0),
    COALESCE(F_FLAGS.ucg_48h_flag_flag, 0),
    COALESCE(F_FLAGS.vol_overload_flag_flag, 0),
    COALESCE(F_FLAGS.diuretic_flag_flag, 0),
    COALESCE(F_FLAGS.inp_crt_flag_flag, 0),
    COALESCE(F_FLAGS.dis_arni_flag_flag, 0),
    COALESCE(F_FLAGS.dis_acei_flag_flag, 0),
    COALESCE(F_FLAGS.dis_arb_flag_flag, 0),
    COALESCE(F_FLAGS.dis_bb_hf_flag_flag, 0),
    COALESCE(F_FLAGS.disch_death_flag_flag, 0),
    COALESCE(F_FLAGS.death_flag_flag, 0),
    COALESCE(F_FLAGS.hf_readmit_30d_flag_flag, 0),
    COALESCE(F_FLAGS.dth_30d_dis_hf_flag_flag, 0)
FROM tmp.tmp_cvd_qctag_inp_hf_main K
INNER JOIN ods_win60.INPATIENT_ENCOUNTER a ON K.ENCOUNTER_ID = a.ENCOUNTER_ID::VARCHAR
LEFT JOIN tmp.tmp_cvd_qctag_inp_hf_primary_diagnosis src_inp_patient_enc_diagnosis ON K.ENCOUNTER_ID = src_inp_patient_enc_diagnosis.ENCOUNTER_ID::VARCHAR
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_PROVIDER_ATTRIBUTE P_PROVIDER_1 ON K.ENCOUNTER_ID = P_PROVIDER_1.ENCOUNTER_ID::VARCHAR
LEFT JOIN public.basedata_organization org ON a.HOSPITAL_SOID::VARCHAR = org.code
    AND org.is_del='0'
LEFT JOIN public.basedata_organization admit_dept_org ON a.CURRENT_DEPT_ID::VARCHAR = admit_dept_org.code
    AND admit_dept_org.is_del='0'
LEFT JOIN public.basedata_organization disch_dept_org ON a.CURRENT_DEPT_ID::VARCHAR = disch_dept_org.code
    AND disch_dept_org.is_del='0'
LEFT JOIN public.basedata_organization hospital_area_org ON a.SOURCE_HOSPITAL_AREA_ID::VARCHAR = hospital_area_org.id
    AND hospital_area_org.is_del='0'
LEFT JOIN public.value_set vs_encounter_type ON a.ENCOUNTER_TYPE_CODE::VARCHAR = vs_encounter_type.value_id
LEFT JOIN public.value_set vs_gender ON a.GENDER_CODE::VARCHAR = vs_gender.value_id
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_DIS_MRA_FLAG_EXISTS F_DIS_MRA_FLAG
    ON F_DIS_MRA_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
    AND F_DIS_MRA_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
    AND F_DIS_MRA_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_FLAG_CALIBER F_FLAGS
    ON F_FLAGS.ENCOUNTER_ID = K.ENCOUNTER_ID
    AND F_FLAGS.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
    AND F_FLAGS.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_HF_60_NP_24H_FLAG_EXISTS F_NP_24H_FLAG
    ON F_NP_24H_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
    AND F_NP_24H_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
    AND F_NP_24H_FLAG.SYS_SOID = K.SYS_SOID;

;

DELETE FROM public.cvd_qctag_inp_hf TGT
USING TMP.TEMP_HDW_CVD_QCTAG_INP_HF_60 SRC
WHERE TGT.ENCOUNTER_ID = SRC.ENCOUNTER_ID
  AND TGT.HOSP_SCOPE_SOID = SRC.HOSP_SCOPE_SOID
  AND TGT.SYS_SOID = SRC.SYS_SOID
;

INSERT INTO public.cvd_qctag_inp_hf (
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
    ADMIT_AT,
    ADMIT_DEPT_ID,
    ADMIT_DEPT_NO,
    ADMIT_DEPT_NAME,
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    HF_FLAG,
    NP_24H_FLAG,
    UCG_48H_FLAG,
    VOL_OVERLOAD_FLAG,
    DIURETIC_FLAG,
    INP_CRT_FLAG,
    DIS_ARNI_FLAG,
    DIS_ACEI_FLAG,
    DIS_ARB_FLAG,
    DIS_BB_HF_FLAG,
    DIS_MRA_FLAG,
    DISCH_DEATH_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    FU_30D_FLAG,
    HF_READMIT_30D_FLAG,
    DTH_30D_DIS_HF_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    LOCAL_TABLE_CREATED_AT
,
    SOURCE_TABLE_CREATED_AT
)
SELECT
    SRC.ENCOUNTER_ID,
    SRC.ENCOUNTER_TYPE_CODE,
    SRC.ENCOUNTER_TYPE_NO,
    SRC.ENCOUNTER_TYPE_NAME,
    SRC.PERSON_ID,
    SRC.FULL_NAME,
    SRC.BIRTH_DATE,
    SRC.GENDER_CODE,
    SRC.GENDER_NO,
    SRC.GENDER_NAME,
    SRC.RECORD_AT,
    SRC.ADMIT_AT,
    SRC.ADMIT_DEPT_ID,
    SRC.ADMIT_DEPT_NO,
    SRC.ADMIT_DEPT_NAME,
    SRC.DISCHARGE_AT,
    SRC.DISCH_DEPT_ID,
    SRC.DISCH_DEPT_NO,
    SRC.DISCH_DEPT_NAME,
    SRC.ATTENDING_DOCTOR_ID,
    SRC.ATTENDING_DOCTOR_NO,
    SRC.ATTENDING_DOCTOR_NAME,
    SRC.PRIMARY_DIAG_NO,
    SRC.PRIMARY_DIAG_NAME,
    SRC.HF_FLAG,
    SRC.NP_24H_FLAG,
    SRC.UCG_48H_FLAG,
    SRC.VOL_OVERLOAD_FLAG,
    SRC.DIURETIC_FLAG,
    SRC.INP_CRT_FLAG,
    SRC.DIS_ARNI_FLAG,
    SRC.DIS_ACEI_FLAG,
    SRC.DIS_ARB_FLAG,
    SRC.DIS_BB_HF_FLAG,
    SRC.DIS_MRA_FLAG,
    SRC.DISCH_DEATH_FLAG,
    SRC.DEATH_FLAG,
    SRC.DEATH_AT,
    SRC.FU_30D_FLAG,
    SRC.HF_READMIT_30D_FLAG,
    SRC.DTH_30D_DIS_HF_FLAG,
    SRC.CURRENT_STATUS,
    SRC.HOSPITAL_AREA_ID,
    SRC.HOSPITAL_AREA_NO,
    SRC.HOSP_SCOPE_SOID,
    SRC.HOSPITAL_SOID,
    SRC.SYS_SOID,
    SRC.IS_DEL,
    SRC.CREATED_AT,
    SRC.MODIFIED_AT,
    NOW() AS LOCAL_TABLE_CREATED_AT
,
    SRC.LAKE_MODIFIED_AT AS SOURCE_TABLE_CREATED_AT
FROM (
    SELECT DISTINCT ON (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID)
        *
    FROM TMP.TEMP_HDW_CVD_QCTAG_INP_HF_60
    ORDER BY ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST, CREATED_AT DESC NULLS LAST
) SRC;

