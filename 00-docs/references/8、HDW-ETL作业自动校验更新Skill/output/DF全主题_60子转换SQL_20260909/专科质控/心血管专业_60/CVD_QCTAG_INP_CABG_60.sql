CREATE SCHEMA IF NOT EXISTS TMP;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_main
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
UNION
SELECT DISTINCT
    CAST(bt.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(bt.hospital_soid AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID
FROM public.BLD_TRANSFUSION bt
WHERE NULLIF(bt.local_table_created_at, '')::timestamp >= ${QCTAG_INCREMENT_TIME}
AND bt.encounter_id IS NOT NULL
;

CREATE INDEX idx_tmp_cvd_qctag_inp_cabg_main ON tmp.tmp_cvd_qctag_inp_cabg_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis_ranked;

CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis_ranked
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID VARCHAR(64),
    CURRENT_DIAGNOSIS_SEQ_NO INT4,
    DIAGNOSIS_CODE VARCHAR(64),
    DIAGNOSIS_CYCLE_STATUS VARCHAR(64),
    DIAGNOSIS_DATE TIMESTAMP,
    DIAGNOSIS_DESC VARCHAR(512),
    DIAGNOSIS_PRI_SEC_CODE VARCHAR(64),
    DIAGNOSIS_STATUS VARCHAR(64),
    ENCOUNTER_ID VARCHAR(64),
    IS_DEL INT4,
    PATIENT_ROLE_ID VARCHAR(64),
    SEQ_NO INT4,
    rn INT8
);

INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis_ranked
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID,
    CURRENT_DIAGNOSIS_SEQ_NO,
    DIAGNOSIS_CODE,
    DIAGNOSIS_CYCLE_STATUS,
    DIAGNOSIS_DATE,
    DIAGNOSIS_DESC,
    DIAGNOSIS_PRI_SEC_CODE,
    DIAGNOSIS_STATUS,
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
            d.DIAGNOSIS_STATUS,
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

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis;

CREATE TABLE tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID VARCHAR(64),
    CURRENT_DIAGNOSIS_SEQ_NO INT4,
    DIAGNOSIS_CODE VARCHAR(64),
    DIAGNOSIS_CYCLE_STATUS VARCHAR(64),
    DIAGNOSIS_DATE TIMESTAMP,
    DIAGNOSIS_DESC VARCHAR(512),
    DIAGNOSIS_PRI_SEC_CODE VARCHAR(64),
    DIAGNOSIS_STATUS VARCHAR(64),
    ENCOUNTER_ID VARCHAR(64),
    IS_DEL INT4,
    PATIENT_ROLE_ID VARCHAR(64),
    SEQ_NO INT4
);

INSERT INTO tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID,
    CURRENT_DIAGNOSIS_SEQ_NO,
    DIAGNOSIS_CODE,
    DIAGNOSIS_CYCLE_STATUS,
    DIAGNOSIS_DATE,
    DIAGNOSIS_DESC,
    DIAGNOSIS_PRI_SEC_CODE,
    DIAGNOSIS_STATUS,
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
        dx.DIAGNOSIS_STATUS,
        dx.ENCOUNTER_ID,
        dx.IS_DEL,
        dx.PATIENT_ROLE_ID,
        dx.SEQ_NO
from tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis_ranked dx
where dx.rn = 1
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE_RANKED;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE_RANKED
(
    ENCOUNTER_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(256),
    rn INT8
);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE_RANKED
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

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE
(
    ENCOUNTER_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(256)
);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE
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
from TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE_RANKED r
where
        r.rn = 1
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_CABG_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_CABG_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    cabg_flag_value VARCHAR(8),
    cabg_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_cabg_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_CABG_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_CABG_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    cabg_flag_value,
    cabg_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS cabg_flag_value,
    1 AS cabg_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_wn_sm.th_busi_operation_info src_cabg_flag
    ON K.ENCOUNTER_ID = src_cabg_flag.VISITID
   AND COALESCE(src_cabg_flag.ARCHSTATE, '0') = '0'
   AND (src_cabg_flag.DESIGNEDOPTNAME ILIKE '%药物的静脉旁路移植[引导]加压疗法%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%主动脉冠状动脉旁路移植，为心脏血管再形成术%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%一根冠状动脉的(主动脉)冠状动脉旁路移植%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%三根冠状动脉的(主动脉)冠状动脉旁路移植%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%四根或以上冠状动脉的(主动脉)冠状动脉旁路移植%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%单乳房内动脉-冠状动脉旁路移植%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%双乳房内动脉-冠状动脉旁路移植%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%腹动脉-冠状动脉旁路移植%' OR src_cabg_flag.DESIGNEDOPTNAME ILIKE '%单纯冠状动脉旁路移植术%')
   AND src_cabg_flag.APPLY_OPERATOR_TIME IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_UNPLAN_SURG_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_UNPLAN_SURG_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    unplan_surg_flag_value VARCHAR(8),
    unplan_surg_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_unplan_surg_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_UNPLAN_SURG_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_UNPLAN_SURG_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    unplan_surg_flag_value,
    unplan_surg_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS unplan_surg_flag_value,
    1 AS unplan_surg_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_wn_sm.th_busi_operation_info src_unplan_surg_flag
    ON K.ENCOUNTER_ID = src_unplan_surg_flag.VISITID
   AND COALESCE(src_unplan_surg_flag.ARCHSTATE, '0') = '0'
   AND (src_unplan_surg_flag.DESIGNEDOPTNAME ILIKE '%因CABG相关原因非计划再次手术%')
   AND src_unplan_surg_flag.APPLY_OPERATOR_TIME IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PRE_BB_24H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PRE_BB_24H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    pre_bb_24h_flag_value VARCHAR(8),
    pre_bb_24h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_pre_bb_24h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PRE_BB_24H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PRE_BB_24H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    pre_bb_24h_flag_value,
    pre_bb_24h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS pre_bb_24h_flag_value,
    1 AS pre_bb_24h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_win60.inp_cli_order_item src_pre_bb_24h_flag
    ON K.ENCOUNTER_ID = CAST(src_pre_bb_24h_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_pre_bb_24h_flag.IS_DEL, 0) = 0
   AND (CAST(src_pre_bb_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%美托洛尔%' OR CAST(src_pre_bb_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔%' OR CAST(src_pre_bb_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普萘洛尔%' OR CAST(src_pre_bb_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔氢氯噻嗪%' OR CAST(src_pre_bb_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方普萘洛尔咖啡因%' OR CAST(src_pre_bb_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%β受体阻滞剂%')
   AND src_pre_bb_24h_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PERI_BLD_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PERI_BLD_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    peri_bld_flag_value VARCHAR(8),
    peri_bld_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_peri_bld_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PERI_BLD_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PERI_BLD_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    peri_bld_flag_value,
    peri_bld_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS peri_bld_flag_value,
    1 AS peri_bld_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON K.ENCOUNTER_ID = op.VISITID
   AND COALESCE(op.ARCHSTATE, '0') = '0'
   AND (op.DESIGNEDOPTNAME ILIKE '%药物的静脉旁路移植[引导]加压疗法%' OR op.DESIGNEDOPTNAME ILIKE '%主动脉冠状动脉旁路移植，为心脏血管再形成术%' OR op.DESIGNEDOPTNAME ILIKE '%一根冠状动脉的(主动脉)冠状动脉旁路移植%' OR op.DESIGNEDOPTNAME ILIKE '%三根冠状动脉的(主动脉)冠状动脉旁路移植%' OR op.DESIGNEDOPTNAME ILIKE '%四根或以上冠状动脉的(主动脉)冠状动脉旁路移植%' OR op.DESIGNEDOPTNAME ILIKE '%单乳房内动脉-冠状动脉旁路移植%' OR op.DESIGNEDOPTNAME ILIKE '%双乳房内动脉-冠状动脉旁路移植%' OR op.DESIGNEDOPTNAME ILIKE '%腹动脉-冠状动脉旁路移植%' OR op.DESIGNEDOPTNAME ILIKE '%单纯冠状动脉旁路移植术%')
   AND op.APPLY_OPERATOR_TIME IS NOT NULL
INNER JOIN public.BLD_TRANSFUSION bt
    ON CAST(bt.encounter_id AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(bt.is_del, 0) = 0
   AND bt.bld_tranfusion_start_at IS NOT NULL
   AND bt.bld_tranfusion_start_at >= COALESCE(CAST(op.STARTTIME AS TIMESTAMP), CAST(op.APPLY_OPERATOR_TIME AS TIMESTAMP))
   AND bt.bld_tranfusion_start_at <= COALESCE(CAST(op.ENDTIME AS TIMESTAMP), CAST(op.OUTAREATIME AS TIMESTAMP), CAST(op.STARTTIME AS TIMESTAMP) + INTERVAL '7 days', CAST(op.APPLY_OPERATOR_TIME AS TIMESTAMP) + INTERVAL '7 days')
   AND COALESCE(bt.bld_component_name, '') ~* '(异体|红细胞|血浆|血小板|冷沉淀|全血)'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_IMA_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_IMA_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    ima_flag_value VARCHAR(8),
    ima_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_ima_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_IMA_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_IMA_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    ima_flag_value,
    ima_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS ima_flag_value,
    1 AS ima_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_wn_sm.th_busi_operation_info src_ima_flag
    ON K.ENCOUNTER_ID = src_ima_flag.VISITID
   AND COALESCE(src_ima_flag.ARCHSTATE, '0') = '0'
   AND (src_ima_flag.DESIGNEDOPTNAME ILIKE '%左侧原位乳内动脉%' OR src_ima_flag.DESIGNEDOPTNAME ILIKE '%右侧原位乳内动脉%' OR src_ima_flag.DESIGNEDOPTNAME ILIKE '%游离乳内动脉%' OR src_ima_flag.DESIGNEDOPTNAME ILIKE '%使用乳内动脉血管桥%')
   AND src_ima_flag.APPLY_OPERATOR_TIME IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_POST_ASA_24H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_POST_ASA_24H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    post_asa_24h_flag_value VARCHAR(8),
    post_asa_24h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_post_asa_24h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_POST_ASA_24H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_POST_ASA_24H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    post_asa_24h_flag_value,
    post_asa_24h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS post_asa_24h_flag_value,
    1 AS post_asa_24h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_win60.inp_cli_order_item src_post_asa_24h_flag
    ON K.ENCOUNTER_ID = CAST(src_post_asa_24h_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_post_asa_24h_flag.IS_DEL, 0) = 0
   AND (CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿司匹林%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林双嘧达莫%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方忍冬藤阿司匹林%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林可待因%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林维生素C%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿魏酸钠阿司匹林%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方贯众阿司匹林%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林锌%' OR CAST(src_post_asa_24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林%')
   AND src_post_asa_24h_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DEEP_INF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DEEP_INF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    deep_inf_flag_value VARCHAR(8),
    deep_inf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_deep_inf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DEEP_INF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DEEP_INF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    deep_inf_flag_value,
    deep_inf_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS deep_inf_flag_value,
    1 AS deep_inf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_wn_sm.th_busi_operation_info op_deep_inf
    ON K.ENCOUNTER_ID = op_deep_inf.VISITID
   AND COALESCE(op_deep_inf.ARCHSTATE, '0') = '0'
   AND op_deep_inf.APPLY_OPERATOR_TIME IS NOT NULL
INNER JOIN ods_win60.inp_patient_enc_diagnosis src_deep_inf_flag
    ON K.ENCOUNTER_ID = CAST(src_deep_inf_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_deep_inf_flag.IS_DEL, 0) = 0
   AND (
        CAST(src_deep_inf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'T81.4%'
     OR CAST(src_deep_inf_flag.DIAGNOSIS_DESC AS VARCHAR) ILIKE '%胸骨深部%'
     OR CAST(src_deep_inf_flag.DIAGNOSIS_DESC AS VARCHAR) ILIKE '%纵膈%'
     OR CAST(src_deep_inf_flag.DIAGNOSIS_DESC AS VARCHAR) ILIKE '%纵隔%'
   )
   AND src_deep_inf_flag.DIAGNOSIS_DATE IS NOT NULL
   AND CAST(src_deep_inf_flag.DIAGNOSIS_DATE AS TIMESTAMP) > COALESCE(CAST(op_deep_inf.ENDTIME AS TIMESTAMP), CAST(op_deep_inf.APPLY_OPERATOR_TIME AS TIMESTAMP))
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_STROKE_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_STROKE_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stroke_flag_value VARCHAR(8),
    stroke_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_stroke_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_STROKE_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_STROKE_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stroke_flag_value,
    stroke_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stroke_flag_value,
    1 AS stroke_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_wn_sm.th_busi_operation_info op_stroke
    ON K.ENCOUNTER_ID = op_stroke.VISITID
   AND COALESCE(op_stroke.ARCHSTATE, '0') = '0'
   AND op_stroke.APPLY_OPERATOR_TIME IS NOT NULL
INNER JOIN ods_win60.inp_patient_enc_diagnosis src_stroke_flag
    ON K.ENCOUNTER_ID = CAST(src_stroke_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stroke_flag.IS_DEL, 0) = 0
   AND (CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I60%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I61%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I63%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I62%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I64%')
   AND src_stroke_flag.DIAGNOSIS_DATE IS NOT NULL
   AND CAST(src_stroke_flag.DIAGNOSIS_DATE AS TIMESTAMP) > COALESCE(CAST(op_stroke.ENDTIME AS TIMESTAMP), CAST(op_stroke.APPLY_OPERATOR_TIME AS TIMESTAMP))
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_AKI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_AKI_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    aki_flag_value VARCHAR(8),
    aki_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_aki_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_AKI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_AKI_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    aki_flag_value,
    aki_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS aki_flag_value,
    1 AS aki_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_wn_sm.th_busi_operation_info op_aki
    ON K.ENCOUNTER_ID = op_aki.VISITID
   AND COALESCE(op_aki.ARCHSTATE, '0') = '0'
   AND op_aki.APPLY_OPERATOR_TIME IS NOT NULL
INNER JOIN ods_win60.inp_patient_enc_diagnosis src_aki_flag
    ON K.ENCOUNTER_ID = CAST(src_aki_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_aki_flag.IS_DEL, 0) = 0
   AND CAST(src_aki_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'N17%'
   AND src_aki_flag.DIAGNOSIS_DATE IS NOT NULL
   AND CAST(src_aki_flag.DIAGNOSIS_DATE AS TIMESTAMP) > COALESCE(CAST(op_aki.ENDTIME AS TIMESTAMP), CAST(op_aki.APPLY_OPERATOR_TIME AS TIMESTAMP))
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_STATIN_CABG_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_STATIN_CABG_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_statin_cabg_flag_value VARCHAR(8),
    dis_statin_cabg_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_dis_statin_cabg_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_STATIN_CABG_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_STATIN_CABG_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_statin_cabg_flag_value,
    dis_statin_cabg_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_statin_cabg_flag_value,
    1 AS dis_statin_cabg_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_win60.inp_cli_order_item src_dis_statin_cabg_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_statin_cabg_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_statin_cabg_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氨氯地平阿托伐他汀钙%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿托伐他汀钙%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%瑞舒伐他汀钙%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%依折麦布辛伐他汀%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿托伐他汀%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%瑞舒伐他汀%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%匹伐他汀%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氟伐他汀%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%他汀类%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林%' OR CAST(src_dis_statin_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%β受体阻滞剂%')
   AND src_dis_statin_cabg_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_ASA_CABG_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_ASA_CABG_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_asa_cabg_flag_value VARCHAR(8),
    dis_asa_cabg_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_dis_asa_cabg_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_ASA_CABG_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_ASA_CABG_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_asa_cabg_flag_value,
    dis_asa_cabg_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_asa_cabg_flag_value,
    1 AS dis_asa_cabg_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_win60.inp_cli_order_item src_dis_asa_cabg_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_asa_cabg_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_asa_cabg_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿司匹林%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林双嘧达莫%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方忍冬藤阿司匹林%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林可待因%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林维生素C%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿魏酸钠阿司匹林%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方贯众阿司匹林%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林锌%' OR CAST(src_dis_asa_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林%')
   AND src_dis_asa_cabg_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_BB_CABG_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_BB_CABG_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_bb_cabg_flag_value VARCHAR(8),
    dis_bb_cabg_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_dis_bb_cabg_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_BB_CABG_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_BB_CABG_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    dis_bb_cabg_flag_value,
    dis_bb_cabg_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS dis_bb_cabg_flag_value,
    1 AS dis_bb_cabg_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_win60.inp_cli_order_item src_dis_bb_cabg_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_bb_cabg_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_bb_cabg_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_bb_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%美托洛尔%' OR CAST(src_dis_bb_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔%' OR CAST(src_dis_bb_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普萘洛尔%' OR CAST(src_dis_bb_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔氢氯噻嗪%' OR CAST(src_dis_bb_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方普萘洛尔咖啡因%' OR CAST(src_dis_bb_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%β受体阻滞剂%' OR CAST(src_dis_bb_cabg_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替洛尔等β受体阻滞剂%')
   AND src_dis_bb_cabg_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DISCH_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DISCH_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_cabg_60_disch_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DISCH_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DISCH_DEATH_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN public.inp_encounter IE
    ON CAST(IE.encounter_id AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(IE.is_del, 0) = 0
WHERE COALESCE(IE.discharge_outcome_name, '') ILIKE '%死亡%'
   OR COALESCE(CAST(IE.discharge_outcome_no AS VARCHAR), '') = '5'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_FLAG_CALIBER;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_FLAG_CALIBER (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    cabg_flag_value VARCHAR(8),
    cabg_flag_flag INT4 NOT NULL,
    cabg_flag_caliber_source VARCHAR(128) NOT NULL,
    cabg_flag_caliber_priority INT4 NOT NULL,
    unplan_surg_flag_value VARCHAR(8),
    unplan_surg_flag_flag INT4 NOT NULL,
    unplan_surg_flag_caliber_source VARCHAR(128) NOT NULL,
    unplan_surg_flag_caliber_priority INT4 NOT NULL,
    pre_bb_24h_flag_value VARCHAR(8),
    pre_bb_24h_flag_flag INT4 NOT NULL,
    pre_bb_24h_flag_caliber_source VARCHAR(128) NOT NULL,
    pre_bb_24h_flag_caliber_priority INT4 NOT NULL,
    peri_bld_flag_value VARCHAR(8),
    peri_bld_flag_flag INT4 NOT NULL,
    peri_bld_flag_caliber_source VARCHAR(128) NOT NULL,
    peri_bld_flag_caliber_priority INT4 NOT NULL,
    ima_flag_value VARCHAR(8),
    ima_flag_flag INT4 NOT NULL,
    ima_flag_caliber_source VARCHAR(128) NOT NULL,
    ima_flag_caliber_priority INT4 NOT NULL,
    post_asa_24h_flag_value VARCHAR(8),
    post_asa_24h_flag_flag INT4 NOT NULL,
    post_asa_24h_flag_caliber_source VARCHAR(128) NOT NULL,
    post_asa_24h_flag_caliber_priority INT4 NOT NULL,
    deep_inf_flag_value VARCHAR(8),
    deep_inf_flag_flag INT4 NOT NULL,
    deep_inf_flag_caliber_source VARCHAR(128) NOT NULL,
    deep_inf_flag_caliber_priority INT4 NOT NULL,
    stroke_flag_value VARCHAR(8),
    stroke_flag_flag INT4 NOT NULL,
    stroke_flag_caliber_source VARCHAR(128) NOT NULL,
    stroke_flag_caliber_priority INT4 NOT NULL,
    aki_flag_value VARCHAR(8),
    aki_flag_flag INT4 NOT NULL,
    aki_flag_caliber_source VARCHAR(128) NOT NULL,
    aki_flag_caliber_priority INT4 NOT NULL,
    dis_statin_cabg_flag_value VARCHAR(8),
    dis_statin_cabg_flag_flag INT4 NOT NULL,
    dis_statin_cabg_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_statin_cabg_flag_caliber_priority INT4 NOT NULL,
    dis_asa_cabg_flag_value VARCHAR(8),
    dis_asa_cabg_flag_flag INT4 NOT NULL,
    dis_asa_cabg_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_asa_cabg_flag_caliber_priority INT4 NOT NULL,
    dis_bb_cabg_flag_value VARCHAR(8),
    dis_bb_cabg_flag_flag INT4 NOT NULL,
    dis_bb_cabg_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_bb_cabg_flag_caliber_priority INT4 NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL,
    disch_death_flag_caliber_source VARCHAR(128) NOT NULL,
    disch_death_flag_caliber_priority INT4 NOT NULL
);

CREATE INDEX IDX_TMP_HDW_CVD_QCTAG_INP_CABG_60_FLAG_CALIBER ON TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_FLAG_CALIBER (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_FLAG_CALIBER (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    cabg_flag_value,
    cabg_flag_flag,
    cabg_flag_caliber_source,
    cabg_flag_caliber_priority,
    unplan_surg_flag_value,
    unplan_surg_flag_flag,
    unplan_surg_flag_caliber_source,
    unplan_surg_flag_caliber_priority,
    pre_bb_24h_flag_value,
    pre_bb_24h_flag_flag,
    pre_bb_24h_flag_caliber_source,
    pre_bb_24h_flag_caliber_priority,
    peri_bld_flag_value,
    peri_bld_flag_flag,
    peri_bld_flag_caliber_source,
    peri_bld_flag_caliber_priority,
    ima_flag_value,
    ima_flag_flag,
    ima_flag_caliber_source,
    ima_flag_caliber_priority,
    post_asa_24h_flag_value,
    post_asa_24h_flag_flag,
    post_asa_24h_flag_caliber_source,
    post_asa_24h_flag_caliber_priority,
    deep_inf_flag_value,
    deep_inf_flag_flag,
    deep_inf_flag_caliber_source,
    deep_inf_flag_caliber_priority,
    stroke_flag_value,
    stroke_flag_flag,
    stroke_flag_caliber_source,
    stroke_flag_caliber_priority,
    aki_flag_value,
    aki_flag_flag,
    aki_flag_caliber_source,
    aki_flag_caliber_priority,
    dis_statin_cabg_flag_value,
    dis_statin_cabg_flag_flag,
    dis_statin_cabg_flag_caliber_source,
    dis_statin_cabg_flag_caliber_priority,
    dis_asa_cabg_flag_value,
    dis_asa_cabg_flag_flag,
    dis_asa_cabg_flag_caliber_source,
    dis_asa_cabg_flag_caliber_priority,
    dis_bb_cabg_flag_value,
    dis_bb_cabg_flag_flag,
    dis_bb_cabg_flag_caliber_source,
    dis_bb_cabg_flag_caliber_priority,
    disch_death_flag_value,
    disch_death_flag_flag,
    disch_death_flag_caliber_source,
    disch_death_flag_caliber_priority
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    COALESCE(F_CABG_FLAG.cabg_flag_value, CAST('98176' AS VARCHAR(64))) AS cabg_flag_value,
    COALESCE(F_CABG_FLAG.cabg_flag_flag, 0) AS cabg_flag_flag,
    'cabg_flag_caliber_01' AS cabg_flag_caliber_source,
    10 AS cabg_flag_caliber_priority,
    COALESCE(F_UNPLAN_SURG_FLAG.unplan_surg_flag_value, CAST('98176' AS VARCHAR(64))) AS unplan_surg_flag_value,
    COALESCE(F_UNPLAN_SURG_FLAG.unplan_surg_flag_flag, 0) AS unplan_surg_flag_flag,
    'unplan_surg_flag_caliber_01' AS unplan_surg_flag_caliber_source,
    10 AS unplan_surg_flag_caliber_priority,
    COALESCE(F_PRE_BB_24H_FLAG.pre_bb_24h_flag_value, CAST('98176' AS VARCHAR(64))) AS pre_bb_24h_flag_value,
    COALESCE(F_PRE_BB_24H_FLAG.pre_bb_24h_flag_flag, 0) AS pre_bb_24h_flag_flag,
    'pre_bb_24h_flag_caliber_01' AS pre_bb_24h_flag_caliber_source,
    10 AS pre_bb_24h_flag_caliber_priority,
    COALESCE(F_PERI_BLD_FLAG.peri_bld_flag_value, CAST('98176' AS VARCHAR(64))) AS peri_bld_flag_value,
    COALESCE(F_PERI_BLD_FLAG.peri_bld_flag_flag, 0) AS peri_bld_flag_flag,
    'peri_bld_flag_caliber_01' AS peri_bld_flag_caliber_source,
    10 AS peri_bld_flag_caliber_priority,
    COALESCE(F_IMA_FLAG.ima_flag_value, CAST('98176' AS VARCHAR(64))) AS ima_flag_value,
    COALESCE(F_IMA_FLAG.ima_flag_flag, 0) AS ima_flag_flag,
    'ima_flag_caliber_01' AS ima_flag_caliber_source,
    10 AS ima_flag_caliber_priority,
    COALESCE(F_POST_ASA_24H_FLAG.post_asa_24h_flag_value, CAST('98176' AS VARCHAR(64))) AS post_asa_24h_flag_value,
    COALESCE(F_POST_ASA_24H_FLAG.post_asa_24h_flag_flag, 0) AS post_asa_24h_flag_flag,
    'post_asa_24h_flag_caliber_01' AS post_asa_24h_flag_caliber_source,
    10 AS post_asa_24h_flag_caliber_priority,
    COALESCE(F_DEEP_INF_FLAG.deep_inf_flag_value, CAST('98176' AS VARCHAR(64))) AS deep_inf_flag_value,
    COALESCE(F_DEEP_INF_FLAG.deep_inf_flag_flag, 0) AS deep_inf_flag_flag,
    'deep_inf_flag_caliber_01' AS deep_inf_flag_caliber_source,
    10 AS deep_inf_flag_caliber_priority,
    COALESCE(F_STROKE_FLAG.stroke_flag_value, CAST('98176' AS VARCHAR(64))) AS stroke_flag_value,
    COALESCE(F_STROKE_FLAG.stroke_flag_flag, 0) AS stroke_flag_flag,
    'stroke_flag_caliber_01' AS stroke_flag_caliber_source,
    10 AS stroke_flag_caliber_priority,
    COALESCE(F_AKI_FLAG.aki_flag_value, CAST('98176' AS VARCHAR(64))) AS aki_flag_value,
    COALESCE(F_AKI_FLAG.aki_flag_flag, 0) AS aki_flag_flag,
    'aki_flag_caliber_01' AS aki_flag_caliber_source,
    10 AS aki_flag_caliber_priority,
    COALESCE(F_DIS_STATIN_CABG_FLAG.dis_statin_cabg_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_statin_cabg_flag_value,
    COALESCE(F_DIS_STATIN_CABG_FLAG.dis_statin_cabg_flag_flag, 0) AS dis_statin_cabg_flag_flag,
    'dis_statin_cabg_flag_caliber_01' AS dis_statin_cabg_flag_caliber_source,
    10 AS dis_statin_cabg_flag_caliber_priority,
    COALESCE(F_DIS_ASA_CABG_FLAG.dis_asa_cabg_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_asa_cabg_flag_value,
    COALESCE(F_DIS_ASA_CABG_FLAG.dis_asa_cabg_flag_flag, 0) AS dis_asa_cabg_flag_flag,
    'dis_asa_cabg_flag_caliber_01' AS dis_asa_cabg_flag_caliber_source,
    10 AS dis_asa_cabg_flag_caliber_priority,
    COALESCE(F_DIS_BB_CABG_FLAG.dis_bb_cabg_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_bb_cabg_flag_value,
    COALESCE(F_DIS_BB_CABG_FLAG.dis_bb_cabg_flag_flag, 0) AS dis_bb_cabg_flag_flag,
    'dis_bb_cabg_flag_caliber_01' AS dis_bb_cabg_flag_caliber_source,
    10 AS dis_bb_cabg_flag_caliber_priority,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_value, CAST('98176' AS VARCHAR(64))) AS disch_death_flag_value,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_flag, 0) AS disch_death_flag_flag,
    'disch_death_flag_caliber_01' AS disch_death_flag_caliber_source,
    10 AS disch_death_flag_caliber_priority
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_CABG_FLAG_EXISTS F_CABG_FLAG
    ON F_CABG_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_CABG_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_CABG_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_UNPLAN_SURG_FLAG_EXISTS F_UNPLAN_SURG_FLAG
    ON F_UNPLAN_SURG_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_UNPLAN_SURG_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_UNPLAN_SURG_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PRE_BB_24H_FLAG_EXISTS F_PRE_BB_24H_FLAG
    ON F_PRE_BB_24H_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_PRE_BB_24H_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_PRE_BB_24H_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PERI_BLD_FLAG_EXISTS F_PERI_BLD_FLAG
    ON F_PERI_BLD_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_PERI_BLD_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_PERI_BLD_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_IMA_FLAG_EXISTS F_IMA_FLAG
    ON F_IMA_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_IMA_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_IMA_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_POST_ASA_24H_FLAG_EXISTS F_POST_ASA_24H_FLAG
    ON F_POST_ASA_24H_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_POST_ASA_24H_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_POST_ASA_24H_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DEEP_INF_FLAG_EXISTS F_DEEP_INF_FLAG
    ON F_DEEP_INF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DEEP_INF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DEEP_INF_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_STROKE_FLAG_EXISTS F_STROKE_FLAG
    ON F_STROKE_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_STROKE_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_STROKE_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_AKI_FLAG_EXISTS F_AKI_FLAG
    ON F_AKI_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_AKI_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_AKI_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_STATIN_CABG_FLAG_EXISTS F_DIS_STATIN_CABG_FLAG
    ON F_DIS_STATIN_CABG_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_STATIN_CABG_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_STATIN_CABG_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_ASA_CABG_FLAG_EXISTS F_DIS_ASA_CABG_FLAG
    ON F_DIS_ASA_CABG_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_ASA_CABG_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_ASA_CABG_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DIS_BB_CABG_FLAG_EXISTS F_DIS_BB_CABG_FLAG
    ON F_DIS_BB_CABG_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_BB_CABG_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_BB_CABG_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_DISCH_DEATH_FLAG_EXISTS F_DISCH_DEATH_FLAG
    ON F_DISCH_DEATH_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DISCH_DEATH_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DISCH_DEATH_FLAG.SYS_SOID = K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TEMP_HDW_CVD_QCTAG_INP_CABG_60;

CREATE TABLE TMP.TEMP_HDW_CVD_QCTAG_INP_CABG_60 (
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
    SURGERY_AT TIMESTAMP,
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
    SURGERY_ID VARCHAR(64),
    SURGERY_NO VARCHAR(64),
    SURGERY_NAME VARCHAR(128),
    CABG_FLAG VARCHAR(8),
    UNPLAN_SURG_FLAG VARCHAR(8),
    PRE_BB_24H_FLAG VARCHAR(8),
    PERI_BLD_FLAG VARCHAR(8),
    IMA_FLAG VARCHAR(8),
    POST_ASA_24H_FLAG VARCHAR(8),
    MV_24H_FLAG VARCHAR(8),
    DEEP_INF_FLAG VARCHAR(8),
    STROKE_FLAG VARCHAR(8),
    AKI_FLAG VARCHAR(8),
    DIS_STATIN_CABG_FLAG VARCHAR(8),
    DIS_ASA_CABG_FLAG VARCHAR(8),
    DIS_BB_CABG_FLAG VARCHAR(8),
    DISCH_DEATH_FLAG VARCHAR(8),
    DEATH_AT TIMESTAMP,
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
    cabg_flag_flag INT4,
    unplan_surg_flag_flag INT4,
    pre_bb_24h_flag_flag INT4,
    ima_flag_flag INT4,
    post_asa_24h_flag_flag INT4,
    deep_inf_flag_flag INT4,
    stroke_flag_flag INT4,
    aki_flag_flag INT4,
    dis_statin_cabg_flag_flag INT4,
    dis_asa_cabg_flag_flag INT4,
    dis_bb_cabg_flag_flag INT4,
    disch_death_flag_flag INT4
);

CREATE INDEX IDX_TEMP_HDW_CVD_QCTAG_INP_CABG_60 ON TMP.TEMP_HDW_CVD_QCTAG_INP_CABG_60 (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TEMP_HDW_CVD_QCTAG_INP_CABG_60 (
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
    SURGERY_AT,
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
    SURGERY_ID,
    SURGERY_NO,
    SURGERY_NAME,
    CABG_FLAG,
    UNPLAN_SURG_FLAG,
    PRE_BB_24H_FLAG,
    PERI_BLD_FLAG,
    IMA_FLAG,
    POST_ASA_24H_FLAG,
    MV_24H_FLAG,
    DEEP_INF_FLAG,
    STROKE_FLAG,
    AKI_FLAG,
    DIS_STATIN_CABG_FLAG,
    DIS_ASA_CABG_FLAG,
    DIS_BB_CABG_FLAG,
    DISCH_DEATH_FLAG,
    DEATH_AT,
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
    cabg_flag_flag,
    unplan_surg_flag_flag,
    pre_bb_24h_flag_flag,
    ima_flag_flag,
    post_asa_24h_flag_flag,
    deep_inf_flag_flag,
    stroke_flag_flag,
    aki_flag_flag,
    dis_statin_cabg_flag_flag,
    dis_asa_cabg_flag_flag,
    dis_bb_cabg_flag_flag,
    disch_death_flag_flag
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
    CAST(NULL AS TIMESTAMP) AS SURGERY_AT,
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
    CAST(src_surgery_id.DESIGNEDOPTCODE AS VARCHAR(64)) AS SURGERY_ID,
    CAST(dict_surgery_no.SURG_OPERATION_NO AS VARCHAR(64)) AS SURGERY_NO,
    CAST(src_surgery_name.DESIGNEDOPTNAME AS VARCHAR(128)) AS SURGERY_NAME,
    F_FLAGS.cabg_flag_value AS CABG_FLAG,
    F_FLAGS.unplan_surg_flag_value AS UNPLAN_SURG_FLAG,
    F_FLAGS.pre_bb_24h_flag_value AS PRE_BB_24H_FLAG,
    F_FLAGS.peri_bld_flag_value AS PERI_BLD_FLAG,
    F_FLAGS.ima_flag_value AS IMA_FLAG,
    F_FLAGS.post_asa_24h_flag_value AS POST_ASA_24H_FLAG,
    CASE WHEN EXISTS (
        SELECT 1
        FROM ods_wn_sm.th_busi_operation_info op_mv
        INNER JOIN ods_win60.inp_cli_order_item order_mv
            ON K.ENCOUNTER_ID = CAST(order_mv.ENCOUNTER_ID AS VARCHAR(64))
           AND COALESCE(order_mv.IS_DEL, 0) = 0
           AND order_mv.CONTINUOUS_ADMIN_AT IS NOT NULL
           AND CAST(order_mv.CONTINUOUS_ADMIN_AT AS TIMESTAMP) > COALESCE(CAST(op_mv.ENDTIME AS TIMESTAMP), CAST(op_mv.APPLY_OPERATOR_TIME AS TIMESTAMP))
           AND (
                CAST(order_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%呼吸机治疗[大于等于96小时]%'
             OR CAST(order_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%呼吸机治疗[≥96小时]%'
             OR (
                    (CAST(order_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%呼吸机%' OR CAST(order_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%机械通气%')
                AND (CAST(order_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%≥24%' OR CAST(order_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%大于等于24%' OR CAST(order_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%大于等于96%')
                )
           )
        WHERE K.ENCOUNTER_ID = op_mv.VISITID
          AND COALESCE(op_mv.ARCHSTATE, '0') = '0'
          AND op_mv.APPLY_OPERATOR_TIME IS NOT NULL
    ) THEN CAST('98175' AS VARCHAR(64)) ELSE CAST('98176' AS VARCHAR(64)) END AS MV_24H_FLAG,
    F_FLAGS.deep_inf_flag_value AS DEEP_INF_FLAG,
    F_FLAGS.stroke_flag_value AS STROKE_FLAG,
    F_FLAGS.aki_flag_value AS AKI_FLAG,
    F_FLAGS.dis_statin_cabg_flag_value AS DIS_STATIN_CABG_FLAG,
    F_FLAGS.dis_asa_cabg_flag_value AS DIS_ASA_CABG_FLAG,
    F_FLAGS.dis_bb_cabg_flag_value AS DIS_BB_CABG_FLAG,
    F_FLAGS.disch_death_flag_value AS DISCH_DEATH_FLAG,
    CASE WHEN COALESCE(F_FLAGS.disch_death_flag_value, CAST('98176' AS VARCHAR(64))) = '98175' THEN CAST(COALESCE(a.DISCHARGED_FROM_WARD_AT, a.DISCHARGED_FROM_HOSPITAL_AT, a.DISCHARGED_AT) AS TIMESTAMP) ELSE CAST(NULL AS TIMESTAMP) END AS DEATH_AT,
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
    COALESCE(F_FLAGS.cabg_flag_flag, 0) AS cabg_flag_flag,
    COALESCE(F_FLAGS.unplan_surg_flag_flag, 0) AS unplan_surg_flag_flag,
    COALESCE(F_FLAGS.pre_bb_24h_flag_flag, 0) AS pre_bb_24h_flag_flag,
    COALESCE(F_FLAGS.ima_flag_flag, 0) AS ima_flag_flag,
    COALESCE(F_FLAGS.post_asa_24h_flag_flag, 0) AS post_asa_24h_flag_flag,
    COALESCE(F_FLAGS.deep_inf_flag_flag, 0) AS deep_inf_flag_flag,
    COALESCE(F_FLAGS.stroke_flag_flag, 0) AS stroke_flag_flag,
    COALESCE(F_FLAGS.aki_flag_flag, 0) AS aki_flag_flag,
    COALESCE(F_FLAGS.dis_statin_cabg_flag_flag, 0) AS dis_statin_cabg_flag_flag,
    COALESCE(F_FLAGS.dis_asa_cabg_flag_flag, 0) AS dis_asa_cabg_flag_flag,
    COALESCE(F_FLAGS.dis_bb_cabg_flag_flag, 0) AS dis_bb_cabg_flag_flag,
    COALESCE(F_FLAGS.disch_death_flag_flag, 0) AS disch_death_flag_flag
FROM tmp.tmp_cvd_qctag_inp_cabg_main K
INNER JOIN ods_win60.inpatient_encounter a
    ON K.ENCOUNTER_ID = CAST(a.ENCOUNTER_ID AS VARCHAR(64))
left join tmp.tmp_cvd_qctag_inp_cabg_primary_diagnosis src_inp_patient_enc_diagnosis
    on K.ENCOUNTER_ID = CAST(src_inp_patient_enc_diagnosis.ENCOUNTER_ID AS VARCHAR(64))
LEFT JOIN (
    SELECT *
    FROM (
        SELECT src0.*,
               ROW_NUMBER() OVER (
                   PARTITION BY src0.VISITID
                   ORDER BY (src0.APPLY_OPERATOR_TIME IS NULL), src0.APPLY_OPERATOR_TIME ASC, (src0.REGOPTID IS NULL), src0.REGOPTID ASC
               ) AS rn
        FROM ods_wn_sm.th_busi_operation_info src0
    ) ranked
    WHERE ranked.rn = 1
) src_surgery_id
    ON K.ENCOUNTER_ID = src_surgery_id.VISITID
LEFT JOIN (
    SELECT *
    FROM (
        SELECT src0.*,
               ROW_NUMBER() OVER (
                   PARTITION BY src0.VISITID
                   ORDER BY (src0.APPLY_OPERATOR_TIME IS NULL), src0.APPLY_OPERATOR_TIME ASC, (src0.REGOPTID IS NULL), src0.REGOPTID ASC
               ) AS rn
        FROM ods_wn_sm.th_busi_operation_info src0
    ) ranked
    WHERE ranked.rn = 1
) src_surgery_name
    ON K.ENCOUNTER_ID = src_surgery_name.VISITID
LEFT JOIN (
    SELECT *
    FROM (
        SELECT src0.*,
               ROW_NUMBER() OVER (
                   PARTITION BY src0.VISITID
                   ORDER BY (src0.APPLY_OPERATOR_TIME IS NULL), src0.APPLY_OPERATOR_TIME ASC, (src0.REGOPTID IS NULL), src0.REGOPTID ASC
               ) AS rn
        FROM ods_wn_sm.th_busi_operation_info src0
    ) ranked
    WHERE ranked.rn = 1
) src_surgery_no
    ON K.ENCOUNTER_ID = src_surgery_no.VISITID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_PROVIDER_ATTRIBUTE P_PROVIDER_1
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
LEFT JOIN public.DICT_SURG_OPERATION dict_surgery_no
    ON CAST(src_surgery_no.DESIGNEDOPTCODE AS VARCHAR) = CAST(dict_surgery_no.SURG_OPERATION_ID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_CABG_60_FLAG_CALIBER F_FLAGS
    ON F_FLAGS.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_FLAGS.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_FLAGS.SYS_SOID = K.SYS_SOID
;

DELETE FROM public.cvd_qctag_inp_cabg TGT
USING TMP.TEMP_HDW_CVD_QCTAG_INP_CABG_60 SRC
WHERE TGT.ENCOUNTER_ID = SRC.ENCOUNTER_ID
  AND TGT.HOSP_SCOPE_SOID = SRC.HOSP_SCOPE_SOID
  AND TGT.SYS_SOID = SRC.SYS_SOID
;

INSERT INTO public.cvd_qctag_inp_cabg (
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
    SURGERY_AT,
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
    SURGERY_ID,
    SURGERY_NO,
    SURGERY_NAME,
    CABG_FLAG,
    UNPLAN_SURG_FLAG,
    PRE_BB_24H_FLAG,
    PERI_BLD_FLAG,
    IMA_FLAG,
    POST_ASA_24H_FLAG,
    MV_24H_FLAG,
    DEEP_INF_FLAG,
    STROKE_FLAG,
    AKI_FLAG,
    DIS_STATIN_CABG_FLAG,
    DIS_ASA_CABG_FLAG,
    DIS_BB_CABG_FLAG,
    DISCH_DEATH_FLAG,
    DEATH_AT,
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
    SRC.SURGERY_AT,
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
    SRC.SURGERY_ID,
    SRC.SURGERY_NO,
    SRC.SURGERY_NAME,
    SRC.CABG_FLAG,
    SRC.UNPLAN_SURG_FLAG,
    SRC.PRE_BB_24H_FLAG,
    SRC.PERI_BLD_FLAG,
    SRC.IMA_FLAG,
    SRC.POST_ASA_24H_FLAG,
    SRC.MV_24H_FLAG,
    SRC.DEEP_INF_FLAG,
    SRC.STROKE_FLAG,
    SRC.AKI_FLAG,
    SRC.DIS_STATIN_CABG_FLAG,
    SRC.DIS_ASA_CABG_FLAG,
    SRC.DIS_BB_CABG_FLAG,
    SRC.DISCH_DEATH_FLAG,
    SRC.DEATH_AT,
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
    FROM TMP.TEMP_HDW_CVD_QCTAG_INP_CABG_60
    ORDER BY ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST, CREATED_AT DESC NULLS LAST
) SRC;

