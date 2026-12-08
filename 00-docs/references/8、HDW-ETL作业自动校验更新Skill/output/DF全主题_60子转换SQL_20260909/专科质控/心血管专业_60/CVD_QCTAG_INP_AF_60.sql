CREATE SCHEMA IF NOT EXISTS TMP;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_af_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_cvd_qctag_inp_af_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.inpatient_encounter a
WHERE (
    a.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.inpatient_encounter a
INNER JOIN ods_win60.chart_main g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.inpatient_encounter a
INNER JOIN ods_win60.inpatient_participant g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.inpatient_encounter a
INNER JOIN ods_win60.inpatient_record g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
UNION
SELECT DISTINCT
    CAST(a.ENCOUNTER_ID AS VARCHAR) AS ENCOUNTER_ID,
    CAST(a.HOSPITAL_SOID AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID
FROM ods_win60.inpatient_encounter a
INNER JOIN ods_win60.inp_patient_enc_diagnosis g1 ON g1.ENCOUNTER_ID = a.ENCOUNTER_ID
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
;

CREATE INDEX idx_tmp_cvd_qctag_inp_af_main ON tmp.tmp_cvd_qctag_inp_af_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked;

CREATE TABLE tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID VARCHAR(64),
    CURRENT_DIAGNOSIS_SEQ_NO INT4,
    DIAGNOSIS_CODE VARCHAR(64),
    DIAGNOSIS_CYCLE_STATUS VARCHAR(64),
    DIAGNOSIS_DATE TIMESTAMP,
    DIAGNOSIS_DESC VARCHAR(512),
    DIAGNOSIS_PRI_SEC_CODE VARCHAR(64),
    ENCOUNTER_ID VARCHAR(64),
    IS_DEL INT4,
    PATIENT_ROLE_ID VARCHAR(64),
    SEQ_NO INT4,
    rn INT8
);

INSERT INTO tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID,
    CURRENT_DIAGNOSIS_SEQ_NO,
    DIAGNOSIS_CODE,
    DIAGNOSIS_CYCLE_STATUS,
    DIAGNOSIS_DATE,
    DIAGNOSIS_DESC,
    DIAGNOSIS_PRI_SEC_CODE,
    ENCOUNTER_ID,
    IS_DEL,
    PATIENT_ROLE_ID,
    SEQ_NO,
    rn
)
select
            d.PATIENT_ENCOUNTER_DIAGNOSIS_ID,
            d.CURRENT_DIAGNOSIS_SEQ_NO,
            d.DIAGNOSIS_CODE,
            d.DIAGNOSIS_CYCLE_STATUS,
            d.DIAGNOSIS_DATE,
            d.DIAGNOSIS_DESC,
            d.DIAGNOSIS_PRI_SEC_CODE,
            d.ENCOUNTER_ID,
            d.IS_DEL,
            d.PATIENT_ROLE_ID,
            d.SEQ_NO,
            row_number() over (partition by d.ENCOUNTER_ID order by d.SEQ_NO nulls last, d.CURRENT_DIAGNOSIS_SEQ_NO nulls last, d.DIAGNOSIS_DATE desc nulls last, d.PATIENT_ENCOUNTER_DIAGNOSIS_ID nulls last) as rn
from ods_win60.inp_patient_enc_diagnosis d
where
            CAST(d.DIAGNOSIS_PRI_SEC_CODE AS VARCHAR) = '98451'
            and COALESCE(d.IS_DEL, 0) = 0
;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_af_primary_diagnosis;

CREATE TABLE tmp.tmp_cvd_qctag_inp_af_primary_diagnosis
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID VARCHAR(64),
    CURRENT_DIAGNOSIS_SEQ_NO INT4,
    DIAGNOSIS_CODE VARCHAR(64),
    DIAGNOSIS_CYCLE_STATUS VARCHAR(64),
    DIAGNOSIS_DATE TIMESTAMP,
    DIAGNOSIS_DESC VARCHAR(512),
    DIAGNOSIS_PRI_SEC_CODE VARCHAR(64),
    ENCOUNTER_ID VARCHAR(64),
    IS_DEL INT4,
    PATIENT_ROLE_ID VARCHAR(64),
    SEQ_NO INT4
);

INSERT INTO tmp.tmp_cvd_qctag_inp_af_primary_diagnosis
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID,
    CURRENT_DIAGNOSIS_SEQ_NO,
    DIAGNOSIS_CODE,
    DIAGNOSIS_CYCLE_STATUS,
    DIAGNOSIS_DATE,
    DIAGNOSIS_DESC,
    DIAGNOSIS_PRI_SEC_CODE,
    ENCOUNTER_ID,
    IS_DEL,
    PATIENT_ROLE_ID,
    SEQ_NO
)
select
        dx.PATIENT_ENCOUNTER_DIAGNOSIS_ID,
        dx.CURRENT_DIAGNOSIS_SEQ_NO,
        dx.DIAGNOSIS_CODE,
        dx.DIAGNOSIS_CYCLE_STATUS,
        dx.DIAGNOSIS_DATE,
        dx.DIAGNOSIS_DESC,
        dx.DIAGNOSIS_PRI_SEC_CODE,
        dx.ENCOUNTER_ID,
        dx.IS_DEL,
        dx.PATIENT_ROLE_ID,
        dx.SEQ_NO
from tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked dx
where dx.rn = 1
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE_RANKED;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE_RANKED
(
    ENCOUNTER_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(256),
    rn INT8
);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE_RANKED
(
    ENCOUNTER_ID,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    rn
)
select
            p.ENCOUNTER_ID,
            p.EMPLOYEE_ID,
            DE.EMPLOYEE_NO,
            DE.EMPLOYEE_NAME,
            row_number() over (partition by p.ENCOUNTER_ID order by p.ORDER_NUM asc nulls last, p.PARTICIPANT_AT desc nulls last, p.CREATED_AT desc nulls last, p.MODIFIED_AT desc nulls last) as rn
from ods_win60.inpatient_participant p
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

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE
(
    ENCOUNTER_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(256)
);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE
(
    ENCOUNTER_ID,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME
)
select
        r.ENCOUNTER_ID,
        r.EMPLOYEE_ID,
        r.EMPLOYEE_NO,
        r.EMPLOYEE_NAME
from TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE_RANKED r
where
        r.rn = 1
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_AF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_AF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    af_flag_value VARCHAR(8),
    af_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_af_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_AF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_AF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    af_flag_value,
    af_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS af_flag_value,
    1 AS af_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked src_af_flag
    ON K.ENCOUNTER_ID = CAST(src_af_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_af_flag.IS_DEL, 0) = 0
   AND CAST(src_af_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I48%'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_NVAF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_NVAF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    nvaf_flag_value VARCHAR(8),
    nvaf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_nvaf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_NVAF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_NVAF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    nvaf_flag_value,
    nvaf_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS nvaf_flag_value,
    1 AS nvaf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked src_nvaf_flag
    ON K.ENCOUNTER_ID = CAST(src_nvaf_flag.ENCOUNTER_ID AS VARCHAR(64)) AND COALESCE(src_nvaf_flag.IS_DEL, 0) = 0 AND CAST(src_nvaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I48%'
LEFT JOIN tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked nx_nvaf_flag
    ON nx_nvaf_flag.ENCOUNTER_ID = src_nvaf_flag.ENCOUNTER_ID AND COALESCE(nx_nvaf_flag.IS_DEL, 0) = 0 AND (CAST(nx_nvaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I08%' OR CAST(nx_nvaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I38%' OR CAST(nx_nvaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I97%' OR CAST(nx_nvaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'Q43%' OR CAST(nx_nvaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'T82%')
WHERE nx_nvaf_flag.ENCOUNTER_ID IS NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_VAF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_VAF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    vaf_flag_value VARCHAR(8),
    vaf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_vaf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_VAF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_VAF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    vaf_flag_value,
    vaf_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS vaf_flag_value,
    1 AS vaf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked src_vaf_flag
    ON K.ENCOUNTER_ID = CAST(src_vaf_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_vaf_flag.IS_DEL, 0) = 0
   AND CAST(src_vaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I48%'
INNER JOIN tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked ex_vaf_flag
    ON ex_vaf_flag.ENCOUNTER_ID = src_vaf_flag.ENCOUNTER_ID
   AND COALESCE(ex_vaf_flag.IS_DEL, 0) = 0
   AND (CAST(ex_vaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I08%' OR CAST(ex_vaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I38%' OR CAST(ex_vaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I97%' OR CAST(ex_vaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'Q43%' OR CAST(ex_vaf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'T82%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_TE_RISK_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_TE_RISK_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    te_risk_flag_value VARCHAR(8),
    te_risk_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_te_risk_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_TE_RISK_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_TE_RISK_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    te_risk_flag_value,
    te_risk_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS te_risk_flag_value,
    1 AS te_risk_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN ods_win60.chart_main src_te_risk_flag
    ON K.ENCOUNTER_ID = CAST(src_te_risk_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_te_risk_flag.IS_DEL, 0) = 0
   AND src_te_risk_flag.CHART_MAIN_AT IS NOT NULL
INNER JOIN public.value_set vs_te_risk_flag
    ON CAST(src_te_risk_flag.CHART_TEMPLATE_TYPE_CODE AS VARCHAR) = vs_te_risk_flag.value_id
   AND vs_te_risk_flag.code_system_id = '399282923'
   AND COALESCE(vs_te_risk_flag.is_del, 0) = 0
   AND (CAST(vs_te_risk_flag.value_desc AS VARCHAR) ILIKE '%CHA2DS2-VASc%' OR CAST(vs_te_risk_flag.value_desc AS VARCHAR) ILIKE '%CHA2DS2%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_ACGL_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_ACGL_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_acgl_flag_value VARCHAR(8),
    dis_acgl_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_dis_acgl_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_ACGL_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_ACGL_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_acgl_flag_value,
    dis_acgl_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_acgl_flag_value,
    1 AS dis_acgl_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN ods_win60.inp_cli_order_item src_dis_acgl_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_acgl_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_acgl_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%达比加群酯%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%肝素钠%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方肝素钠尿囊素%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%低分子量肝素钠%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%肝素钙%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%贝米肝素钠%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%肝素钠维生素E%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%那曲肝素钙%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%华法林%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%利伐沙班%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%达比加群%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%艾多沙班%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%抗凝药物(华法林%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%艾多沙班等)%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿哌沙班等抗凝药物%')
   AND src_dis_acgl_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_WARFARIN_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_WARFARIN_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_warfarin_flag_value VARCHAR(8),
    dis_warfarin_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_dis_warfarin_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_WARFARIN_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_WARFARIN_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_warfarin_flag_value,
    dis_warfarin_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_warfarin_flag_value,
    1 AS dis_warfarin_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN ods_win60.inp_cli_order_item src_dis_warfarin_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_warfarin_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_warfarin_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%华法林钠%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿片%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%睾丸片%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%硼酸氧化锌冰片%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%尿素13C胶囊呼气试验药盒%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%枸橼酸铋钾片/替硝唑片/克拉霉素片%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%吲哚美辛三七冰片%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氨基酸注射液%' OR CAST(src_dis_warfarin_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%华法林%')
   AND src_dis_warfarin_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_BLEED_RISK_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_BLEED_RISK_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    bleed_risk_flag_value VARCHAR(8),
    bleed_risk_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_bleed_risk_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_BLEED_RISK_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_BLEED_RISK_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    bleed_risk_flag_value,
    bleed_risk_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS bleed_risk_flag_value,
    1 AS bleed_risk_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN ods_win60.chart_main src_bleed_risk_flag
    ON K.ENCOUNTER_ID = CAST(src_bleed_risk_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_bleed_risk_flag.IS_DEL, 0) = 0
   AND src_bleed_risk_flag.CHART_MAIN_AT IS NOT NULL
INNER JOIN public.value_set vs_bleed_risk_flag
    ON CAST(src_bleed_risk_flag.CHART_TEMPLATE_TYPE_CODE AS VARCHAR) = vs_bleed_risk_flag.value_id
   AND vs_bleed_risk_flag.code_system_id = '399282923'
   AND COALESCE(vs_bleed_risk_flag.is_del, 0) = 0
   AND (CAST(vs_bleed_risk_flag.value_desc AS VARCHAR) ILIKE '%HAS-BLED%' OR CAST(vs_bleed_risk_flag.value_desc AS VARCHAR) ILIKE '%ORBIT%' OR CAST(vs_bleed_risk_flag.value_desc AS VARCHAR) ILIKE '%ABC%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    laac_flag_value VARCHAR(8),
    laac_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_laac_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    laac_flag_value,
    laac_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS laac_flag_value,
    1 AS laac_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN ods_wn_sm.th_busi_operation_info src_laac_flag
    ON K.ENCOUNTER_ID = src_laac_flag.VISITID
   AND COALESCE(src_laac_flag.ARCHSTATE, '0') = '0'
   AND (src_laac_flag.DESIGNEDOPTNAME ILIKE '%经胸房间隔缺损闭式封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%经皮主动脉肺动脉窗封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%室间隔缺损封堵器取出术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%经皮室壁瘤封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%股动脉穿刺部位封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%经皮垂直静脉封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%经皮动脉导管未闭封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%奇静脉封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%左心耳封堵术%' OR src_laac_flag.DESIGNEDOPTNAME ILIKE '%住院期间行左心耳封堵术%')
   AND src_laac_flag.APPLY_OPERATOR_TIME IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_COMP_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_COMP_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    laac_comp_flag_value VARCHAR(8),
    laac_comp_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_af_60_laac_comp_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_COMP_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_COMP_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    laac_comp_flag_value,
    laac_comp_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS laac_comp_flag_value,
    1 AS laac_comp_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_af_primary_diagnosis_ranked src_laac_comp_flag
    ON K.ENCOUNTER_ID = CAST(src_laac_comp_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_laac_comp_flag.IS_DEL, 0) = 0
   AND (CAST(src_laac_comp_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I97%' OR CAST(src_laac_comp_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'T82%' OR CAST(src_laac_comp_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'Z95%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_FLAG_CALIBER;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_FLAG_CALIBER (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    af_flag_value VARCHAR(8),
    af_flag_flag INT4 NOT NULL,
    af_flag_caliber_source VARCHAR(128) NOT NULL,
    af_flag_caliber_priority INT4 NOT NULL,
    nvaf_flag_value VARCHAR(8),
    nvaf_flag_flag INT4 NOT NULL,
    nvaf_flag_caliber_source VARCHAR(128) NOT NULL,
    nvaf_flag_caliber_priority INT4 NOT NULL,
    vaf_flag_value VARCHAR(8),
    vaf_flag_flag INT4 NOT NULL,
    vaf_flag_caliber_source VARCHAR(128) NOT NULL,
    vaf_flag_caliber_priority INT4 NOT NULL,
    te_risk_flag_value VARCHAR(8),
    te_risk_flag_flag INT4 NOT NULL,
    te_risk_flag_caliber_source VARCHAR(128) NOT NULL,
    te_risk_flag_caliber_priority INT4 NOT NULL,
    dis_acgl_flag_value VARCHAR(8),
    dis_acgl_flag_flag INT4 NOT NULL,
    dis_acgl_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_acgl_flag_caliber_priority INT4 NOT NULL,
    dis_warfarin_flag_value VARCHAR(8),
    dis_warfarin_flag_flag INT4 NOT NULL,
    dis_warfarin_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_warfarin_flag_caliber_priority INT4 NOT NULL,
    bleed_risk_flag_value VARCHAR(8),
    bleed_risk_flag_flag INT4 NOT NULL,
    bleed_risk_flag_caliber_source VARCHAR(128) NOT NULL,
    bleed_risk_flag_caliber_priority INT4 NOT NULL,
    laac_flag_value VARCHAR(8),
    laac_flag_flag INT4 NOT NULL,
    laac_flag_caliber_source VARCHAR(128) NOT NULL,
    laac_flag_caliber_priority INT4 NOT NULL,
    laac_comp_flag_value VARCHAR(8),
    laac_comp_flag_flag INT4 NOT NULL,
    laac_comp_flag_caliber_source VARCHAR(128) NOT NULL,
    laac_comp_flag_caliber_priority INT4 NOT NULL
);

CREATE INDEX IDX_TMP_HDW_CVD_QCTAG_INP_AF_60_FLAG_CALIBER ON TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_FLAG_CALIBER (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_FLAG_CALIBER (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    af_flag_value,
    af_flag_flag,
    af_flag_caliber_source,
    af_flag_caliber_priority,
    nvaf_flag_value,
    nvaf_flag_flag,
    nvaf_flag_caliber_source,
    nvaf_flag_caliber_priority,
    vaf_flag_value,
    vaf_flag_flag,
    vaf_flag_caliber_source,
    vaf_flag_caliber_priority,
    te_risk_flag_value,
    te_risk_flag_flag,
    te_risk_flag_caliber_source,
    te_risk_flag_caliber_priority,
    dis_acgl_flag_value,
    dis_acgl_flag_flag,
    dis_acgl_flag_caliber_source,
    dis_acgl_flag_caliber_priority,
    dis_warfarin_flag_value,
    dis_warfarin_flag_flag,
    dis_warfarin_flag_caliber_source,
    dis_warfarin_flag_caliber_priority,
    bleed_risk_flag_value,
    bleed_risk_flag_flag,
    bleed_risk_flag_caliber_source,
    bleed_risk_flag_caliber_priority,
    laac_flag_value,
    laac_flag_flag,
    laac_flag_caliber_source,
    laac_flag_caliber_priority,
    laac_comp_flag_value,
    laac_comp_flag_flag,
    laac_comp_flag_caliber_source,
    laac_comp_flag_caliber_priority
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    COALESCE(F_AF_FLAG.af_flag_value, CAST('98176' AS VARCHAR(64))) AS af_flag_value,
    COALESCE(F_AF_FLAG.af_flag_flag, 0) AS af_flag_flag,
    'af_flag_caliber_01' AS af_flag_caliber_source,
    10 AS af_flag_caliber_priority,
    COALESCE(F_NVAF_FLAG.nvaf_flag_value, CAST('98176' AS VARCHAR(64))) AS nvaf_flag_value,
    COALESCE(F_NVAF_FLAG.nvaf_flag_flag, 0) AS nvaf_flag_flag,
    'nvaf_flag_caliber_01' AS nvaf_flag_caliber_source,
    10 AS nvaf_flag_caliber_priority,
    COALESCE(F_VAF_FLAG.vaf_flag_value, CAST('98176' AS VARCHAR(64))) AS vaf_flag_value,
    COALESCE(F_VAF_FLAG.vaf_flag_flag, 0) AS vaf_flag_flag,
    'vaf_flag_caliber_01' AS vaf_flag_caliber_source,
    10 AS vaf_flag_caliber_priority,
    COALESCE(F_TE_RISK_FLAG.te_risk_flag_value, CAST('98176' AS VARCHAR(64))) AS te_risk_flag_value,
    COALESCE(F_TE_RISK_FLAG.te_risk_flag_flag, 0) AS te_risk_flag_flag,
    'te_risk_flag_caliber_01' AS te_risk_flag_caliber_source,
    10 AS te_risk_flag_caliber_priority,
    COALESCE(F_DIS_ACGL_FLAG.dis_acgl_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_acgl_flag_value,
    COALESCE(F_DIS_ACGL_FLAG.dis_acgl_flag_flag, 0) AS dis_acgl_flag_flag,
    'dis_acgl_flag_caliber_01' AS dis_acgl_flag_caliber_source,
    10 AS dis_acgl_flag_caliber_priority,
    COALESCE(F_DIS_WARFARIN_FLAG.dis_warfarin_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_warfarin_flag_value,
    COALESCE(F_DIS_WARFARIN_FLAG.dis_warfarin_flag_flag, 0) AS dis_warfarin_flag_flag,
    'dis_warfarin_flag_caliber_01' AS dis_warfarin_flag_caliber_source,
    10 AS dis_warfarin_flag_caliber_priority,
    COALESCE(F_BLEED_RISK_FLAG.bleed_risk_flag_value, CAST('98176' AS VARCHAR(64))) AS bleed_risk_flag_value,
    COALESCE(F_BLEED_RISK_FLAG.bleed_risk_flag_flag, 0) AS bleed_risk_flag_flag,
    'bleed_risk_flag_caliber_01' AS bleed_risk_flag_caliber_source,
    10 AS bleed_risk_flag_caliber_priority,
    COALESCE(F_LAAC_FLAG.laac_flag_value, CAST('98176' AS VARCHAR(64))) AS laac_flag_value,
    COALESCE(F_LAAC_FLAG.laac_flag_flag, 0) AS laac_flag_flag,
    'laac_flag_caliber_01' AS laac_flag_caliber_source,
    10 AS laac_flag_caliber_priority,
    COALESCE(F_LAAC_COMP_FLAG.laac_comp_flag_value, CAST('98176' AS VARCHAR(64))) AS laac_comp_flag_value,
    COALESCE(F_LAAC_COMP_FLAG.laac_comp_flag_flag, 0) AS laac_comp_flag_flag,
    'laac_comp_flag_caliber_01' AS laac_comp_flag_caliber_source,
    10 AS laac_comp_flag_caliber_priority
FROM tmp.tmp_cvd_qctag_inp_af_main K
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_AF_FLAG_EXISTS F_AF_FLAG
    ON F_AF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_AF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_AF_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_NVAF_FLAG_EXISTS F_NVAF_FLAG
    ON F_NVAF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_NVAF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_NVAF_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_VAF_FLAG_EXISTS F_VAF_FLAG
    ON F_VAF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_VAF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_VAF_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_TE_RISK_FLAG_EXISTS F_TE_RISK_FLAG
    ON F_TE_RISK_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_TE_RISK_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_TE_RISK_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_ACGL_FLAG_EXISTS F_DIS_ACGL_FLAG
    ON F_DIS_ACGL_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_ACGL_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_ACGL_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_DIS_WARFARIN_FLAG_EXISTS F_DIS_WARFARIN_FLAG
    ON F_DIS_WARFARIN_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_WARFARIN_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_WARFARIN_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_BLEED_RISK_FLAG_EXISTS F_BLEED_RISK_FLAG
    ON F_BLEED_RISK_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_BLEED_RISK_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_BLEED_RISK_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_FLAG_EXISTS F_LAAC_FLAG
    ON F_LAAC_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_LAAC_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_LAAC_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_LAAC_COMP_FLAG_EXISTS F_LAAC_COMP_FLAG
    ON F_LAAC_COMP_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_LAAC_COMP_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_LAAC_COMP_FLAG.SYS_SOID = K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TEMP_HDW_CVD_QCTAG_INP_AF_60;

CREATE TABLE TMP.TEMP_HDW_CVD_QCTAG_INP_AF_60 (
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
    AF_FLAG VARCHAR(8),
    NVAF_FLAG VARCHAR(8),
    VAF_FLAG VARCHAR(8),
    TE_RISK_FLAG VARCHAR(8),
    DIS_ACGL_FLAG VARCHAR(8),
    DIS_WARFARIN_FLAG VARCHAR(8),
    BLEED_RISK_FLAG VARCHAR(8),
    LAAC_FLAG VARCHAR(8),
    LAAC_COMP_FLAG VARCHAR(8),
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
    af_flag_flag INT4,
    nvaf_flag_flag INT4,
    vaf_flag_flag INT4,
    te_risk_flag_flag INT4,
    dis_acgl_flag_flag INT4,
    dis_warfarin_flag_flag INT4,
    bleed_risk_flag_flag INT4,
    laac_flag_flag INT4,
    laac_comp_flag_flag INT4
);

CREATE INDEX IDX_TEMP_HDW_CVD_QCTAG_INP_AF_60 ON TMP.TEMP_HDW_CVD_QCTAG_INP_AF_60 (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TEMP_HDW_CVD_QCTAG_INP_AF_60 (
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
    AF_FLAG,
    NVAF_FLAG,
    VAF_FLAG,
    TE_RISK_FLAG,
    DIS_ACGL_FLAG,
    DIS_WARFARIN_FLAG,
    BLEED_RISK_FLAG,
    LAAC_FLAG,
    LAAC_COMP_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    LOCAL_TABLE_CREATED_AT,
    LAKE_MODIFIED_AT,
    af_flag_flag,
    nvaf_flag_flag,
    vaf_flag_flag,
    te_risk_flag_flag,
    dis_acgl_flag_flag,
    dis_warfarin_flag_flag,
    bleed_risk_flag_flag,
    laac_flag_flag,
    laac_comp_flag_flag
)
SELECT
    a.ENCOUNTER_ID AS ENCOUNTER_ID,
    a.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    vs_encounter_type.value_no AS ENCOUNTER_TYPE_NO,
    vs_encounter_type.value_desc AS ENCOUNTER_TYPE_NAME,
    a.PERSON_ID AS PERSON_ID,
    a.FULL_NAME AS FULL_NAME,
    a.BIRTH_DATE AS BIRTH_DATE,
    a.GENDER_CODE AS GENDER_CODE,
    vs_gender.value_no AS GENDER_NO,
    vs_gender.value_desc AS GENDER_NAME,
    CAST(NULL AS TIMESTAMP) AS RECORD_AT,
    a.ADMITTED_AT AS ADMIT_AT,
    a.CURRENT_DEPT_ID AS ADMIT_DEPT_ID,
    admit_dept_org.code AS ADMIT_DEPT_NO,
    admit_dept_org.name AS ADMIT_DEPT_NAME,
    a.DISCHARGED_FROM_HOSPITAL_AT AS DISCHARGE_AT,
    a.CURRENT_DEPT_ID AS DISCH_DEPT_ID,
    disch_dept_org.code AS DISCH_DEPT_NO,
    disch_dept_org.name AS DISCH_DEPT_NAME,
    CAST(P_PROVIDER_1.EMPLOYEE_ID AS VARCHAR(64)) AS ATTENDING_DOCTOR_ID,
    CAST(P_PROVIDER_1.EMPLOYEE_NO AS VARCHAR(64)) AS ATTENDING_DOCTOR_NO,
    CAST(P_PROVIDER_1.EMPLOYEE_NAME AS VARCHAR(128)) AS ATTENDING_DOCTOR_NAME,
    src_inp_patient_enc_diagnosis.DIAGNOSIS_CODE AS PRIMARY_DIAG_NO,
    src_inp_patient_enc_diagnosis.DIAGNOSIS_DESC AS PRIMARY_DIAG_NAME,
    F_FLAGS.af_flag_value AS AF_FLAG,
    F_FLAGS.nvaf_flag_value AS NVAF_FLAG,
    F_FLAGS.vaf_flag_value AS VAF_FLAG,
    F_FLAGS.te_risk_flag_value AS TE_RISK_FLAG,
    F_FLAGS.dis_acgl_flag_value AS DIS_ACGL_FLAG,
    F_FLAGS.dis_warfarin_flag_value AS DIS_WARFARIN_FLAG,
    F_FLAGS.bleed_risk_flag_value AS BLEED_RISK_FLAG,
    F_FLAGS.laac_flag_value AS LAAC_FLAG,
    F_FLAGS.laac_comp_flag_value AS LAAC_COMP_FLAG,
    CASE WHEN COALESCE(a.IS_DEL, 0) = 0 THEN CAST('1' AS VARCHAR(64)) ELSE CAST('2' AS VARCHAR(64)) END AS CURRENT_STATUS,
    a.SOURCE_HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    hospital_area_org.code AS HOSPITAL_AREA_NO,
    org.id AS HOSP_SCOPE_SOID,
    COALESCE(org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID,
    a.IS_DEL AS IS_DEL,
    a.CREATED_AT AS CREATED_AT,
    a.MODIFIED_AT AS MODIFIED_AT,
    NOW() AS LOCAL_TABLE_CREATED_AT,
    a.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT,
    COALESCE(F_FLAGS.af_flag_flag, 0) AS af_flag_flag,
    COALESCE(F_FLAGS.nvaf_flag_flag, 0) AS nvaf_flag_flag,
    COALESCE(F_FLAGS.vaf_flag_flag, 0) AS vaf_flag_flag,
    COALESCE(F_FLAGS.te_risk_flag_flag, 0) AS te_risk_flag_flag,
    COALESCE(F_FLAGS.dis_acgl_flag_flag, 0) AS dis_acgl_flag_flag,
    COALESCE(F_FLAGS.dis_warfarin_flag_flag, 0) AS dis_warfarin_flag_flag,
    COALESCE(F_FLAGS.bleed_risk_flag_flag, 0) AS bleed_risk_flag_flag,
    COALESCE(F_FLAGS.laac_flag_flag, 0) AS laac_flag_flag,
    COALESCE(F_FLAGS.laac_comp_flag_flag, 0) AS laac_comp_flag_flag
FROM tmp.tmp_cvd_qctag_inp_af_main K
INNER JOIN ods_win60.inpatient_encounter a
    ON K.ENCOUNTER_ID = CAST(a.ENCOUNTER_ID AS VARCHAR(64))
left join tmp.tmp_cvd_qctag_inp_af_primary_diagnosis src_inp_patient_enc_diagnosis
    on K.ENCOUNTER_ID = CAST(src_inp_patient_enc_diagnosis.ENCOUNTER_ID AS VARCHAR(64))
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_PROVIDER_ATTRIBUTE P_PROVIDER_1
    ON K.ENCOUNTER_ID = CAST(P_PROVIDER_1.ENCOUNTER_ID AS VARCHAR(64))
LEFT JOIN public.basedata_organization org
    ON CAST(a.HOSPITAL_SOID AS VARCHAR) = org.code
    AND org.is_del='0'
LEFT JOIN public.basedata_organization admit_dept_org
    ON CAST(a.CURRENT_DEPT_ID AS VARCHAR) = admit_dept_org.code
    AND admit_dept_org.is_del='0'
LEFT JOIN public.basedata_organization disch_dept_org
    ON CAST(a.CURRENT_DEPT_ID AS VARCHAR) = disch_dept_org.code
    AND disch_dept_org.is_del='0'
LEFT JOIN public.basedata_organization hospital_area_org
    ON CAST(a.SOURCE_HOSPITAL_AREA_ID AS VARCHAR) = hospital_area_org.id
    AND hospital_area_org.is_del='0'
LEFT JOIN public.value_set vs_encounter_type
    ON CAST(a.ENCOUNTER_TYPE_CODE AS VARCHAR) = vs_encounter_type.value_id
LEFT JOIN public.value_set vs_gender
    ON CAST(a.GENDER_CODE AS VARCHAR) = vs_gender.value_id
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AF_60_FLAG_CALIBER F_FLAGS
    ON F_FLAGS.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_FLAGS.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_FLAGS.SYS_SOID = K.SYS_SOID
;

DELETE FROM public.cvd_qctag_inp_af TGT
USING TMP.TEMP_HDW_CVD_QCTAG_INP_AF_60 SRC
WHERE TGT.ENCOUNTER_ID = SRC.ENCOUNTER_ID
  AND TGT.HOSP_SCOPE_SOID = SRC.HOSP_SCOPE_SOID
  AND TGT.SYS_SOID = SRC.SYS_SOID
;

INSERT INTO public.cvd_qctag_inp_af (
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
    AF_FLAG,
    NVAF_FLAG,
    VAF_FLAG,
    TE_RISK_FLAG,
    DIS_ACGL_FLAG,
    DIS_WARFARIN_FLAG,
    BLEED_RISK_FLAG,
    LAAC_FLAG,
    LAAC_COMP_FLAG,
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
    SRC.AF_FLAG,
    SRC.NVAF_FLAG,
    SRC.VAF_FLAG,
    SRC.TE_RISK_FLAG,
    SRC.DIS_ACGL_FLAG,
    SRC.DIS_WARFARIN_FLAG,
    SRC.BLEED_RISK_FLAG,
    SRC.LAAC_FLAG,
    SRC.LAAC_COMP_FLAG,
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
    FROM TMP.TEMP_HDW_CVD_QCTAG_INP_AF_60
    ORDER BY ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST, CREATED_AT DESC NULLS LAST
) SRC;

