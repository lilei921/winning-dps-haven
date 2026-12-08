CREATE SCHEMA IF NOT EXISTS TMP;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_main
(
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_main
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
INNER JOIN ods_win60.inpatient_participant g1 ON CAST(g1.ENCOUNTER_ID AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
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
INNER JOIN ods_win60.inpatient_record g1 ON CAST(g1.ENCOUNTER_ID AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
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
INNER JOIN ods_win60.inp_patient_enc_diagnosis g1 ON CAST(g1.ENCOUNTER_ID AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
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
INNER JOIN ods_win60.inp_cli_order_item g1 ON CAST(g1.ENCOUNTER_ID AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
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
INNER JOIN ods_win60.inp_cli_order g1 ON CAST(g1.ENCOUNTER_ID AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
;

CREATE INDEX idx_tmp_cvd_qctag_inp_stemi_main ON tmp.tmp_cvd_qctag_inp_stemi_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis_ranked;

CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis_ranked
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID VARCHAR(64),
    CURRENT_DIAGNOSIS_SEQ_NO INT4,
    DIAGNOSIS_CODE VARCHAR(64),
    DIAGNOSIS_NO VARCHAR(64),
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

INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis_ranked
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID,
    CURRENT_DIAGNOSIS_SEQ_NO,
    DIAGNOSIS_CODE,
    DIAGNOSIS_NO,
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
from ods_win60.inp_patient_enc_diagnosis d
where
            CAST(d.DIAGNOSIS_PRI_SEC_CODE AS VARCHAR) = '98451'
            and COALESCE(d.IS_DEL, 0, 0) = 0
;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis;

CREATE TABLE tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID VARCHAR(64),
    CURRENT_DIAGNOSIS_SEQ_NO INT4,
    DIAGNOSIS_CODE VARCHAR(64),
    DIAGNOSIS_NO VARCHAR(64),
    DIAGNOSIS_CYCLE_STATUS VARCHAR(64),
    DIAGNOSIS_DATE TIMESTAMP,
    DIAGNOSIS_DESC VARCHAR(512),
    DIAGNOSIS_PRI_SEC_CODE VARCHAR(64),
    ENCOUNTER_ID VARCHAR(64),
    IS_DEL INT4,
    PATIENT_ROLE_ID VARCHAR(64),
    SEQ_NO INT4
);

INSERT INTO tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis
(
    PATIENT_ENCOUNTER_DIAGNOSIS_ID,
    CURRENT_DIAGNOSIS_SEQ_NO,
    DIAGNOSIS_CODE,
    DIAGNOSIS_NO,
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
        dx.DIAGNOSIS_NO,
        dx.DIAGNOSIS_CYCLE_STATUS,
        dx.DIAGNOSIS_DATE,
        dx.DIAGNOSIS_DESC,
        dx.DIAGNOSIS_PRI_SEC_CODE,
        dx.ENCOUNTER_ID,
        dx.IS_DEL,
        dx.PATIENT_ROLE_ID,
        dx.SEQ_NO
from tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis_ranked dx
where dx.rn = 1
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE_RANKED;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE_RANKED
(
    ENCOUNTER_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(256),
    rn INT8
);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE_RANKED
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
            COALESCE(p.IS_DEL, 0, 0) = 0
            and vs_participant_type.code_system_id = '1000094'
            and vs_participant_type.value_id = '1000096'
            and COALESCE(vs_participant_type.is_del, 0) = 0
            and (p.EMPLOYEE_ID IS NOT NULL OR DE.EMPLOYEE_NO IS NOT NULL OR DE.EMPLOYEE_NAME IS NOT NULL)
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE
(
    ENCOUNTER_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(256)
);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE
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
from TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE_RANKED r
where
        r.rn = 1
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_flag_value VARCHAR(8),
    stemi_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_flag_value,
    stemi_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_flag_value,
    1 AS stemi_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis_ranked src_stemi_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_flag.IS_DEL, 0, 0) = 0
   AND (
        CAST(src_stemi_flag.DIAGNOSIS_NO AS VARCHAR) ~ '^I21\.[0-3]'
        OR (
            CAST(src_stemi_flag.DIAGNOSIS_DESC AS VARCHAR) ~* '(STEMI|(^|[^非])ST段抬高|(^|[^非])ST 段抬高|急性ST段抬高|急性ST 段抬高)'
            AND CAST(src_stemi_flag.DIAGNOSIS_DESC AS VARCHAR) !~* '(非ST段抬高|非 ST段抬高|NSTEMI)'
        )
   )
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ECG10_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ECG10_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_ecg10_flag_value VARCHAR(8),
    stemi_ecg10_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_ecg10_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ECG10_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ECG10_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_ecg10_flag_value,
    stemi_ecg10_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_ecg10_flag_value,
    1 AS stemi_ecg10_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN public.MEDTECH_RIS_REQ src_exam_task
    ON K.ENCOUNTER_ID = CAST(src_exam_task.encounter_id AS VARCHAR(64))
   AND COALESCE(src_exam_task.is_del, 0, 0) = 0
INNER JOIN public.MEDTECH_RIS_REPORT src_exam_report
    ON src_exam_report.clin_req_no = src_exam_task.his_req_no  and src_exam_report.encounter_id = src_exam_task.encounter_id
INNER JOIN public.MEDTECH_RIS_REPORT_RESULT src_exam_platform
    ON CAST(src_exam_report.medtech_rpt_id AS VARCHAR) = CAST(src_exam_platform.medtech_rpt_id AS VARCHAR)
   AND (CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%24h动态心电图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%12导联心电图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%18导联心电图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%体表窦房结心电图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%床旁心电图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%心电图运动负荷试验%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%心电图平板运动试验%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%动态心电图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%到院10分钟内完成≥12导联心电图%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP1H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP1H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_asp1h_flag_value VARCHAR(8),
    stemi_asp1h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_asp1h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP1H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP1H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_asp1h_flag_value,
    stemi_asp1h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_asp1h_flag_value,
    1 AS stemi_asp1h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_asp1h_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_asp1h_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_asp1h_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿司匹林%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林双嘧达莫%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方忍冬藤阿司匹林%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林可待因%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林维生素C%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿魏酸钠阿司匹林%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方贯众阿司匹林%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林锌%' OR CAST(src_stemi_asp1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林%')
   AND src_stemi_asp1h_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_1H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_1H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_p2y12_1h_flag_value VARCHAR(8),
    stemi_p2y12_1h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_p2y12_1h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_1H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_1H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_p2y12_1h_flag_value,
    stemi_p2y12_1h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_p2y12_1h_flag_value,
    1 AS stemi_p2y12_1h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_p2y12_1h_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_p2y12_1h_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_p2y12_1h_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_p2y12_1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氯吡格雷%' OR CAST(src_stemi_p2y12_1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%替格瑞洛%' OR CAST(src_stemi_p2y12_1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普拉格雷%' OR CAST(src_stemi_p2y12_1h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普拉格雷等P2Y12受体拮抗剂%')
   AND src_stemi_p2y12_1h_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_REPF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_REPF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_24h_repf_flag_value VARCHAR(8),
    stemi_24h_repf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_24h_repf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_REPF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_REPF_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_24h_repf_flag_value,
    stemi_24h_repf_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_24h_repf_flag_value,
    1 AS stemi_24h_repf_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_wn_sm.th_busi_operation_info src_stemi_24h_repf_flag
    ON CAST(K.ENCOUNTER_ID AS VARCHAR) = CAST(src_stemi_24h_repf_flag.VISITID AS VARCHAR)
   AND COALESCE(src_stemi_24h_repf_flag.ARCHSTATE, '0') = '0'
   AND (src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉腔内血管成形术[PTCA]%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉球囊扩张成形术%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉药物球囊扩张成形术%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉粥样斑块切除术%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉血栓抽吸术%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉旋磨术%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉-右房瘘封堵术%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉瘘栓塞术%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%直接PCI%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%PPCI%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%溶栓药物%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%接受直接PCI(PPCI)%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%静脉溶栓%' OR src_stemi_24h_repf_flag.DESIGNEDOPTNAME ILIKE '%接受直接PCI(PPCI%')
   AND src_stemi_24h_repf_flag.APPLY_OPERATOR_TIME IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_24h_throm_flag_value VARCHAR(8),
    stemi_24h_throm_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_24h_throm_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_24h_throm_flag_value,
    stemi_24h_throm_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_24h_throm_flag_value,
    1 AS stemi_24h_throm_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_24h_throm_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_24h_throm_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_24h_throm_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%龙芪溶栓%' OR CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%溶栓%' OR CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%溶栓脑通%' OR CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替普酶%' OR CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%尿激酶%' OR CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%重组人尿激酶原%' OR CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%瑞替普酶%' OR CAST(src_stemi_24h_throm_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%链激酶等溶栓药物%')
   AND src_stemi_24h_throm_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_DTD90_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_DTD90_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_24h_dtd90_flag_value VARCHAR(8),
    stemi_24h_dtd90_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_24h_dtd90_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_DTD90_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_DTD90_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_24h_dtd90_flag_value,
    stemi_24h_dtd90_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_24h_dtd90_flag_value,
    1 AS stemi_24h_dtd90_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_wn_sm.th_busi_operation_info src_stemi_24h_dtd90_flag
    ON CAST(K.ENCOUNTER_ID AS VARCHAR) = CAST(src_stemi_24h_dtd90_flag.VISITID AS VARCHAR)
   AND COALESCE(src_stemi_24h_dtd90_flag.ARCHSTATE, '0') = '0'
   AND (src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉腔内血管成形术[PTCA]%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉球囊扩张成形术%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉药物球囊扩张成形术%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉粥样斑块切除术%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉血栓抽吸术%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉旋磨术%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉-右房瘘封堵术%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%经皮冠状动脉瘘栓塞术%' OR src_stemi_24h_dtd90_flag.DESIGNEDOPTNAME ILIKE '%到院至导丝通过靶血管时间≤90分钟%')
   AND src_stemi_24h_dtd90_flag.APPLY_OPERATOR_TIME IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_DTN30_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_DTN30_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_24h_throm_dtn30_flag_value VARCHAR(8),
    stemi_24h_throm_dtn30_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_24h_throm_dtn30_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_DTN30_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_DTN30_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_24h_throm_dtn30_flag_value,
    stemi_24h_throm_dtn30_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_24h_throm_dtn30_flag_value,
    1 AS stemi_24h_throm_dtn30_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_24h_throm_dtn30_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_24h_throm_dtn30_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_24h_throm_dtn30_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%龙芪溶栓%' OR CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%溶栓%' OR CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%溶栓脑通%' OR CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替普酶%' OR CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%尿激酶%' OR CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%重组人尿激酶原%' OR CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%瑞替普酶%' OR CAST(src_stemi_24h_throm_dtn30_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%到院至溶栓给药时间≤30分钟%')
   AND src_stemi_24h_throm_dtn30_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB24H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB24H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_bb24h_flag_value VARCHAR(8),
    stemi_bb24h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_bb24h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB24H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB24H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_bb24h_flag_value,
    stemi_bb24h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_bb24h_flag_value,
    1 AS stemi_bb24h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_bb24h_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_bb24h_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_bb24h_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_bb24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%美托洛尔%' OR CAST(src_stemi_bb24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔%' OR CAST(src_stemi_bb24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普萘洛尔%' OR CAST(src_stemi_bb24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔氢氯噻嗪%' OR CAST(src_stemi_bb24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方普萘洛尔咖啡因%' OR CAST(src_stemi_bb24h_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替洛尔等β受体阻滞剂%')
   AND src_stemi_bb24h_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_UCG_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_UCG_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_ucg_flag_value VARCHAR(8),
    stemi_ucg_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_ucg_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_UCG_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_UCG_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_ucg_flag_value,
    stemi_ucg_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_ucg_flag_value,
    1 AS stemi_ucg_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN public.MEDTECH_RIS_REQ src_exam_task
    ON K.ENCOUNTER_ID = CAST(src_exam_task.encounter_id AS VARCHAR(64))
   AND COALESCE(src_exam_task.is_del, 0, 0) = 0
INNER JOIN public.MEDTECH_RIS_REPORT src_exam_report
    ON src_exam_report.clin_req_no  = src_exam_task.his_req_no  and src_exam_report.encounter_id = src_exam_task.encounter_id
INNER JOIN public.MEDTECH_RIS_REPORT_RESULT src_exam_platform
    ON CAST(src_exam_report.medtech_rpt_id AS VARCHAR) = CAST(src_exam_platform.medtech_rpt_id AS VARCHAR)
   AND (CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%超声心动图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%经食管超声心动图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%M型超声心动图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%二维超声心动图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%多普勒超声心动图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%经胸超声心动图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%胎儿超声心动图%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%超声心动图检查%' OR CAST(src_exam_platform.exam_item_name AS VARCHAR) ILIKE '%住院期间行超声心动图并评价左心室射血分数%')
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP_DC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP_DC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_asp_dc_flag_value VARCHAR(8),
    stemi_asp_dc_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_asp_dc_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP_DC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP_DC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_asp_dc_flag_value,
    stemi_asp_dc_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_asp_dc_flag_value,
    1 AS stemi_asp_dc_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_asp_dc_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_asp_dc_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_asp_dc_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿司匹林%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林双嘧达莫%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方忍冬藤阿司匹林%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林可待因%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林维生素C%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方阿魏酸钠阿司匹林%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方贯众阿司匹林%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林锌%' OR CAST(src_stemi_asp_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿司匹林%')
INNER JOIN ods_win60.inp_cli_order src_stemi_asp_dc_order
    ON CAST(src_stemi_asp_dc_order.CLI_ORDER_ID AS VARCHAR) = CAST(src_stemi_asp_dc_flag.CLI_ORDER_ID AS VARCHAR)
   AND COALESCE(src_stemi_asp_dc_order.IS_DEL, 0, 0) = 0
   AND src_stemi_asp_dc_order.CLI_ORDER_SCENARIO_CODE = 399201295
   AND COALESCE(src_stemi_asp_dc_order.CLI_ORDER_STATUS, 0) <> 98440
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_DC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_DC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_p2y12_dc_flag_value VARCHAR(8),
    stemi_p2y12_dc_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_p2y12_dc_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_DC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_DC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_p2y12_dc_flag_value,
    stemi_p2y12_dc_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_p2y12_dc_flag_value,
    1 AS stemi_p2y12_dc_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_p2y12_dc_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_p2y12_dc_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_p2y12_dc_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_p2y12_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氯吡格雷%' OR CAST(src_stemi_p2y12_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%替格瑞洛%' OR CAST(src_stemi_p2y12_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普拉格雷%' OR CAST(src_stemi_p2y12_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%噻氯匹定%' OR CAST(src_stemi_p2y12_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%P2Y12拮抗剂%' OR CAST(src_stemi_p2y12_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普拉格雷等P2Y12受体拮抗剂%')
INNER JOIN ods_win60.inp_cli_order src_stemi_p2y12_dc_order
    ON CAST(src_stemi_p2y12_dc_order.CLI_ORDER_ID AS VARCHAR) = CAST(src_stemi_p2y12_dc_flag.CLI_ORDER_ID AS VARCHAR)
   AND COALESCE(src_stemi_p2y12_dc_order.IS_DEL, 0, 0) = 0
   AND src_stemi_p2y12_dc_order.CLI_ORDER_SCENARIO_CODE = 399201295
   AND COALESCE(src_stemi_p2y12_dc_order.CLI_ORDER_STATUS, 0) <> 98440
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB_DC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB_DC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_bb_dc_flag_value VARCHAR(8),
    stemi_bb_dc_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_bb_dc_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB_DC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB_DC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_bb_dc_flag_value,
    stemi_bb_dc_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_bb_dc_flag_value,
    1 AS stemi_bb_dc_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_bb_dc_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_bb_dc_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_bb_dc_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%美托洛尔%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%普萘洛尔%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替洛尔%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%卡维地洛%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%拉贝洛尔%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%倍他乐克%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%比索洛尔氢氯噻嗪%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方普萘洛尔咖啡因%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%β受体阻滞剂%' OR CAST(src_stemi_bb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿替洛尔等β受体阻滞剂%')
INNER JOIN ods_win60.inp_cli_order src_stemi_bb_dc_order
    ON CAST(src_stemi_bb_dc_order.CLI_ORDER_ID AS VARCHAR) = CAST(src_stemi_bb_dc_flag.CLI_ORDER_ID AS VARCHAR)
   AND COALESCE(src_stemi_bb_dc_order.IS_DEL, 0, 0) = 0
   AND src_stemi_bb_dc_order.CLI_ORDER_SCENARIO_CODE = 399201295
   AND COALESCE(src_stemi_bb_dc_order.CLI_ORDER_STATUS, 0) <> 98440
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_STATIN_DC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_STATIN_DC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_statin_dc_flag_value VARCHAR(8),
    stemi_statin_dc_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_statin_dc_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_STATIN_DC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_STATIN_DC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_statin_dc_flag_value,
    stemi_statin_dc_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_statin_dc_flag_value,
    1 AS stemi_statin_dc_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_statin_dc_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_statin_dc_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_statin_dc_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氨氯地平阿托伐他汀钙%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿托伐他汀钙%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%瑞舒伐他汀钙%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%依折麦布辛伐他汀%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿托伐他汀%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%瑞舒伐他汀%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%匹伐他汀%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氟伐他汀%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%他汀类%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%他汀类药物%' OR CAST(src_stemi_statin_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%辛伐他汀等他汀类药物%')
INNER JOIN ods_win60.inp_cli_order src_stemi_statin_dc_order
    ON CAST(src_stemi_statin_dc_order.CLI_ORDER_ID AS VARCHAR) = CAST(src_stemi_statin_dc_flag.CLI_ORDER_ID AS VARCHAR)
   AND COALESCE(src_stemi_statin_dc_order.IS_DEL, 0, 0) = 0
   AND src_stemi_statin_dc_order.CLI_ORDER_SCENARIO_CODE = 399201295
   AND COALESCE(src_stemi_statin_dc_order.CLI_ORDER_STATUS, 0) <> 98440
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ACEI_DC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ACEI_DC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_acei_dc_flag_value VARCHAR(8),
    stemi_acei_dc_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_acei_dc_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ACEI_DC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ACEI_DC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_acei_dc_flag_value,
    stemi_acei_dc_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_acei_dc_flag_value,
    1 AS stemi_acei_dc_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_acei_dc_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_acei_dc_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_acei_dc_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%贝那普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%培哚普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%卡托普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%依那普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%咪达普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%莫西普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%福辛普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%雷米普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%赖诺普利%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素转换酶抑制剂%' OR CAST(src_stemi_acei_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%ACEI%')
INNER JOIN ods_win60.inp_cli_order src_stemi_acei_dc_order
    ON CAST(src_stemi_acei_dc_order.CLI_ORDER_ID AS VARCHAR) = CAST(src_stemi_acei_dc_flag.CLI_ORDER_ID AS VARCHAR)
   AND COALESCE(src_stemi_acei_dc_order.IS_DEL, 0, 0) = 0
   AND src_stemi_acei_dc_order.CLI_ORDER_SCENARIO_CODE = 399201295
   AND COALESCE(src_stemi_acei_dc_order.CLI_ORDER_STATUS, 0) <> 98440
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ARB_DC_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ARB_DC_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_arb_dc_flag_value VARCHAR(8),
    stemi_arb_dc_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_arb_dc_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ARB_DC_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ARB_DC_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_arb_dc_flag_value,
    stemi_arb_dc_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_arb_dc_flag_value,
    1 AS stemi_arb_dc_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inp_cli_order_item src_stemi_arb_dc_flag
    ON K.ENCOUNTER_ID = CAST(src_stemi_arb_dc_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stemi_arb_dc_flag.IS_DEL, 0, 0) = 0
   AND (CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%奥美沙坦%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%厄贝沙坦%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%氯沙坦%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%缬沙坦%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%替米沙坦%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%坎地沙坦%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿利沙坦%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血管紧张素受体拮抗剂%' OR CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%ARB%')
   AND CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) NOT ILIKE '%沙库巴曲%'
   AND CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) NOT ILIKE '%诺欣妥%'
   AND CAST(src_stemi_arb_dc_flag.ORDER_ITEM_CONTENT AS VARCHAR) NOT ILIKE '%ARNI%'
INNER JOIN ods_win60.inp_cli_order src_stemi_arb_dc_order
    ON CAST(src_stemi_arb_dc_order.CLI_ORDER_ID AS VARCHAR) = CAST(src_stemi_arb_dc_flag.CLI_ORDER_ID AS VARCHAR)
   AND COALESCE(src_stemi_arb_dc_order.IS_DEL, 0, 0) = 0
   AND src_stemi_arb_dc_order.CLI_ORDER_SCENARIO_CODE = 399201295
   AND COALESCE(src_stemi_arb_dc_order.CLI_ORDER_STATUS, 0) <> 98440
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DISCH_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DISCH_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_disch_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DISCH_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DISCH_DEATH_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN public.inp_encounter IE
    ON CAST(IE.encounter_id AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(IE.is_del, 0) = 0
WHERE COALESCE(IE.discharge_outcome_name, '') ILIKE '%死亡%'
   OR COALESCE(CAST(IE.discharge_outcome_no AS VARCHAR), '') = '5'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    death_flag_value VARCHAR(8),
    death_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DEATH_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inpatient_emr_set emr_set
    ON K.ENCOUNTER_ID = CAST(emr_set.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(emr_set.IS_DEL, 0, 0) = 0
INNER JOIN ods_win60.emr_template_monitoring tmpl
    ON emr_set.INP_MRT_MONITOR_ID = tmpl.EMR_MRT_MONITOR_ID
   AND (CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录单%' OR CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录%')
   AND COALESCE(tmpl.IS_DEL, 0, 0) = 0
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_30D_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_30D_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_30d_death_flag_value VARCHAR(8),
    stemi_30d_death_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_stemi_60_stemi_30d_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_30D_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_30D_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_30d_death_flag_value,
    stemi_30d_death_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS stemi_30d_death_flag_value,
    1 AS stemi_30d_death_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inpatient_emr_set emr_set
    ON K.ENCOUNTER_ID = CAST(emr_set.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(emr_set.IS_DEL, 0, 0) = 0
INNER JOIN ods_win60.emr_template_monitoring tmpl
    ON emr_set.INP_MRT_MONITOR_ID = tmpl.EMR_MRT_MONITOR_ID
   AND (CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录单%' OR CAST(tmpl.EMR_MRT_MONITOR_NAME AS VARCHAR) ILIKE '%死亡记录%')
   AND COALESCE(tmpl.IS_DEL, 0, 0) = 0
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_FLAG_CALIBER;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_FLAG_CALIBER (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stemi_flag_value VARCHAR(8),
    stemi_flag_flag INT4 NOT NULL,
    stemi_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_flag_caliber_priority INT4 NOT NULL,
    stemi_ecg10_flag_value VARCHAR(8),
    stemi_ecg10_flag_flag INT4 NOT NULL,
    stemi_ecg10_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_ecg10_flag_caliber_priority INT4 NOT NULL,
    stemi_asp1h_flag_value VARCHAR(8),
    stemi_asp1h_flag_flag INT4 NOT NULL,
    stemi_asp1h_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_asp1h_flag_caliber_priority INT4 NOT NULL,
    stemi_p2y12_1h_flag_value VARCHAR(8),
    stemi_p2y12_1h_flag_flag INT4 NOT NULL,
    stemi_p2y12_1h_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_p2y12_1h_flag_caliber_priority INT4 NOT NULL,
    stemi_24h_repf_flag_value VARCHAR(8),
    stemi_24h_repf_flag_flag INT4 NOT NULL,
    stemi_24h_repf_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_24h_repf_flag_caliber_priority INT4 NOT NULL,
    stemi_24h_throm_flag_value VARCHAR(8),
    stemi_24h_throm_flag_flag INT4 NOT NULL,
    stemi_24h_throm_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_24h_throm_flag_caliber_priority INT4 NOT NULL,
    stemi_24h_dtd90_flag_value VARCHAR(8),
    stemi_24h_dtd90_flag_flag INT4 NOT NULL,
    stemi_24h_dtd90_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_24h_dtd90_flag_caliber_priority INT4 NOT NULL,
    stemi_24h_throm_dtn30_flag_value VARCHAR(8),
    stemi_24h_throm_dtn30_flag_flag INT4 NOT NULL,
    stemi_24h_throm_dtn30_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_24h_throm_dtn30_flag_caliber_priority INT4 NOT NULL,
    stemi_bb24h_flag_value VARCHAR(8),
    stemi_bb24h_flag_flag INT4 NOT NULL,
    stemi_bb24h_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_bb24h_flag_caliber_priority INT4 NOT NULL,
    stemi_ucg_flag_value VARCHAR(8),
    stemi_ucg_flag_flag INT4 NOT NULL,
    stemi_ucg_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_ucg_flag_caliber_priority INT4 NOT NULL,
    stemi_asp_dc_flag_value VARCHAR(8),
    stemi_asp_dc_flag_flag INT4 NOT NULL,
    stemi_asp_dc_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_asp_dc_flag_caliber_priority INT4 NOT NULL,
    stemi_p2y12_dc_flag_value VARCHAR(8),
    stemi_p2y12_dc_flag_flag INT4 NOT NULL,
    stemi_p2y12_dc_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_p2y12_dc_flag_caliber_priority INT4 NOT NULL,
    stemi_bb_dc_flag_value VARCHAR(8),
    stemi_bb_dc_flag_flag INT4 NOT NULL,
    stemi_bb_dc_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_bb_dc_flag_caliber_priority INT4 NOT NULL,
    stemi_statin_dc_flag_value VARCHAR(8),
    stemi_statin_dc_flag_flag INT4 NOT NULL,
    stemi_statin_dc_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_statin_dc_flag_caliber_priority INT4 NOT NULL,
    stemi_acei_dc_flag_value VARCHAR(8),
    stemi_acei_dc_flag_flag INT4 NOT NULL,
    stemi_acei_dc_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_acei_dc_flag_caliber_priority INT4 NOT NULL,
    stemi_arb_dc_flag_value VARCHAR(8),
    stemi_arb_dc_flag_flag INT4 NOT NULL,
    stemi_arb_dc_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_arb_dc_flag_caliber_priority INT4 NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL,
    disch_death_flag_caliber_source VARCHAR(128) NOT NULL,
    disch_death_flag_caliber_priority INT4 NOT NULL,
    death_flag_value VARCHAR(8),
    death_flag_flag INT4 NOT NULL,
    death_flag_caliber_source VARCHAR(128) NOT NULL,
    death_flag_caliber_priority INT4 NOT NULL,
    stemi_30d_death_flag_value VARCHAR(8),
    stemi_30d_death_flag_flag INT4 NOT NULL,
    stemi_30d_death_flag_caliber_source VARCHAR(128) NOT NULL,
    stemi_30d_death_flag_caliber_priority INT4 NOT NULL
);

CREATE INDEX IDX_TMP_HDW_CVD_QCTAG_INP_STEMI_60_FLAG_CALIBER ON TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_FLAG_CALIBER (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_FLAG_CALIBER (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    stemi_flag_value,
    stemi_flag_flag,
    stemi_flag_caliber_source,
    stemi_flag_caliber_priority,
    stemi_ecg10_flag_value,
    stemi_ecg10_flag_flag,
    stemi_ecg10_flag_caliber_source,
    stemi_ecg10_flag_caliber_priority,
    stemi_asp1h_flag_value,
    stemi_asp1h_flag_flag,
    stemi_asp1h_flag_caliber_source,
    stemi_asp1h_flag_caliber_priority,
    stemi_p2y12_1h_flag_value,
    stemi_p2y12_1h_flag_flag,
    stemi_p2y12_1h_flag_caliber_source,
    stemi_p2y12_1h_flag_caliber_priority,
    stemi_24h_repf_flag_value,
    stemi_24h_repf_flag_flag,
    stemi_24h_repf_flag_caliber_source,
    stemi_24h_repf_flag_caliber_priority,
    stemi_24h_throm_flag_value,
    stemi_24h_throm_flag_flag,
    stemi_24h_throm_flag_caliber_source,
    stemi_24h_throm_flag_caliber_priority,
    stemi_24h_dtd90_flag_value,
    stemi_24h_dtd90_flag_flag,
    stemi_24h_dtd90_flag_caliber_source,
    stemi_24h_dtd90_flag_caliber_priority,
    stemi_24h_throm_dtn30_flag_value,
    stemi_24h_throm_dtn30_flag_flag,
    stemi_24h_throm_dtn30_flag_caliber_source,
    stemi_24h_throm_dtn30_flag_caliber_priority,
    stemi_bb24h_flag_value,
    stemi_bb24h_flag_flag,
    stemi_bb24h_flag_caliber_source,
    stemi_bb24h_flag_caliber_priority,
    stemi_ucg_flag_value,
    stemi_ucg_flag_flag,
    stemi_ucg_flag_caliber_source,
    stemi_ucg_flag_caliber_priority,
    stemi_asp_dc_flag_value,
    stemi_asp_dc_flag_flag,
    stemi_asp_dc_flag_caliber_source,
    stemi_asp_dc_flag_caliber_priority,
    stemi_p2y12_dc_flag_value,
    stemi_p2y12_dc_flag_flag,
    stemi_p2y12_dc_flag_caliber_source,
    stemi_p2y12_dc_flag_caliber_priority,
    stemi_bb_dc_flag_value,
    stemi_bb_dc_flag_flag,
    stemi_bb_dc_flag_caliber_source,
    stemi_bb_dc_flag_caliber_priority,
    stemi_statin_dc_flag_value,
    stemi_statin_dc_flag_flag,
    stemi_statin_dc_flag_caliber_source,
    stemi_statin_dc_flag_caliber_priority,
    stemi_acei_dc_flag_value,
    stemi_acei_dc_flag_flag,
    stemi_acei_dc_flag_caliber_source,
    stemi_acei_dc_flag_caliber_priority,
    stemi_arb_dc_flag_value,
    stemi_arb_dc_flag_flag,
    stemi_arb_dc_flag_caliber_source,
    stemi_arb_dc_flag_caliber_priority,
    disch_death_flag_value,
    disch_death_flag_flag,
    disch_death_flag_caliber_source,
    disch_death_flag_caliber_priority,
    death_flag_value,
    death_flag_flag,
    death_flag_caliber_source,
    death_flag_caliber_priority,
    stemi_30d_death_flag_value,
    stemi_30d_death_flag_flag,
    stemi_30d_death_flag_caliber_source,
    stemi_30d_death_flag_caliber_priority
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    COALESCE(F_STEMI_FLAG.stemi_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_flag_value,
    COALESCE(F_STEMI_FLAG.stemi_flag_flag, 0) AS stemi_flag_flag,
    'stemi_flag_caliber_01' AS stemi_flag_caliber_source,
    10 AS stemi_flag_caliber_priority,
    COALESCE(F_STEMI_ECG10_FLAG.stemi_ecg10_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_ecg10_flag_value,
    COALESCE(F_STEMI_ECG10_FLAG.stemi_ecg10_flag_flag, 0) AS stemi_ecg10_flag_flag,
    'stemi_ecg10_flag_caliber_01' AS stemi_ecg10_flag_caliber_source,
    10 AS stemi_ecg10_flag_caliber_priority,
    COALESCE(F_STEMI_ASP1H_FLAG.stemi_asp1h_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_asp1h_flag_value,
    COALESCE(F_STEMI_ASP1H_FLAG.stemi_asp1h_flag_flag, 0) AS stemi_asp1h_flag_flag,
    'stemi_asp1h_flag_caliber_01' AS stemi_asp1h_flag_caliber_source,
    10 AS stemi_asp1h_flag_caliber_priority,
    COALESCE(F_STEMI_P2Y12_1H_FLAG.stemi_p2y12_1h_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_p2y12_1h_flag_value,
    COALESCE(F_STEMI_P2Y12_1H_FLAG.stemi_p2y12_1h_flag_flag, 0) AS stemi_p2y12_1h_flag_flag,
    'stemi_p2y12_1h_flag_caliber_01' AS stemi_p2y12_1h_flag_caliber_source,
    10 AS stemi_p2y12_1h_flag_caliber_priority,
    COALESCE(F_STEMI_24H_REPF_FLAG.stemi_24h_repf_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_24h_repf_flag_value,
    COALESCE(F_STEMI_24H_REPF_FLAG.stemi_24h_repf_flag_flag, 0) AS stemi_24h_repf_flag_flag,
    'stemi_24h_repf_flag_caliber_01' AS stemi_24h_repf_flag_caliber_source,
    10 AS stemi_24h_repf_flag_caliber_priority,
    COALESCE(F_STEMI_24H_THROM_FLAG.stemi_24h_throm_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_24h_throm_flag_value,
    COALESCE(F_STEMI_24H_THROM_FLAG.stemi_24h_throm_flag_flag, 0) AS stemi_24h_throm_flag_flag,
    'stemi_24h_throm_flag_caliber_01' AS stemi_24h_throm_flag_caliber_source,
    10 AS stemi_24h_throm_flag_caliber_priority,
    COALESCE(F_STEMI_24H_DTD90_FLAG.stemi_24h_dtd90_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_24h_dtd90_flag_value,
    COALESCE(F_STEMI_24H_DTD90_FLAG.stemi_24h_dtd90_flag_flag, 0) AS stemi_24h_dtd90_flag_flag,
    'stemi_24h_dtd90_flag_caliber_01' AS stemi_24h_dtd90_flag_caliber_source,
    10 AS stemi_24h_dtd90_flag_caliber_priority,
    COALESCE(F_STEMI_24H_THROM_DTN30_FLAG.stemi_24h_throm_dtn30_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_24h_throm_dtn30_flag_value,
    COALESCE(F_STEMI_24H_THROM_DTN30_FLAG.stemi_24h_throm_dtn30_flag_flag, 0) AS stemi_24h_throm_dtn30_flag_flag,
    'stemi_24h_throm_dtn30_flag_caliber_01' AS stemi_24h_throm_dtn30_flag_caliber_source,
    10 AS stemi_24h_throm_dtn30_flag_caliber_priority,
    COALESCE(F_STEMI_BB24H_FLAG.stemi_bb24h_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_bb24h_flag_value,
    COALESCE(F_STEMI_BB24H_FLAG.stemi_bb24h_flag_flag, 0) AS stemi_bb24h_flag_flag,
    'stemi_bb24h_flag_caliber_01' AS stemi_bb24h_flag_caliber_source,
    10 AS stemi_bb24h_flag_caliber_priority,
    COALESCE(F_STEMI_UCG_FLAG.stemi_ucg_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_ucg_flag_value,
    COALESCE(F_STEMI_UCG_FLAG.stemi_ucg_flag_flag, 0) AS stemi_ucg_flag_flag,
    'stemi_ucg_flag_caliber_01' AS stemi_ucg_flag_caliber_source,
    10 AS stemi_ucg_flag_caliber_priority,
    COALESCE(F_STEMI_ASP_DC_FLAG.stemi_asp_dc_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_asp_dc_flag_value,
    COALESCE(F_STEMI_ASP_DC_FLAG.stemi_asp_dc_flag_flag, 0) AS stemi_asp_dc_flag_flag,
    'stemi_asp_dc_flag_caliber_01' AS stemi_asp_dc_flag_caliber_source,
    10 AS stemi_asp_dc_flag_caliber_priority,
    COALESCE(F_STEMI_P2Y12_DC_FLAG.stemi_p2y12_dc_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_p2y12_dc_flag_value,
    COALESCE(F_STEMI_P2Y12_DC_FLAG.stemi_p2y12_dc_flag_flag, 0) AS stemi_p2y12_dc_flag_flag,
    'stemi_p2y12_dc_flag_caliber_01' AS stemi_p2y12_dc_flag_caliber_source,
    10 AS stemi_p2y12_dc_flag_caliber_priority,
    COALESCE(F_STEMI_BB_DC_FLAG.stemi_bb_dc_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_bb_dc_flag_value,
    COALESCE(F_STEMI_BB_DC_FLAG.stemi_bb_dc_flag_flag, 0) AS stemi_bb_dc_flag_flag,
    'stemi_bb_dc_flag_caliber_01' AS stemi_bb_dc_flag_caliber_source,
    10 AS stemi_bb_dc_flag_caliber_priority,
    COALESCE(F_STEMI_STATIN_DC_FLAG.stemi_statin_dc_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_statin_dc_flag_value,
    COALESCE(F_STEMI_STATIN_DC_FLAG.stemi_statin_dc_flag_flag, 0) AS stemi_statin_dc_flag_flag,
    'stemi_statin_dc_flag_caliber_01' AS stemi_statin_dc_flag_caliber_source,
    10 AS stemi_statin_dc_flag_caliber_priority,
    COALESCE(F_STEMI_ACEI_DC_FLAG.stemi_acei_dc_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_acei_dc_flag_value,
    COALESCE(F_STEMI_ACEI_DC_FLAG.stemi_acei_dc_flag_flag, 0) AS stemi_acei_dc_flag_flag,
    'stemi_acei_dc_flag_caliber_01' AS stemi_acei_dc_flag_caliber_source,
    10 AS stemi_acei_dc_flag_caliber_priority,
    COALESCE(F_STEMI_ARB_DC_FLAG.stemi_arb_dc_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_arb_dc_flag_value,
    COALESCE(F_STEMI_ARB_DC_FLAG.stemi_arb_dc_flag_flag, 0) AS stemi_arb_dc_flag_flag,
    'stemi_arb_dc_flag_caliber_01' AS stemi_arb_dc_flag_caliber_source,
    10 AS stemi_arb_dc_flag_caliber_priority,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_value, CAST('98176' AS VARCHAR(64))) AS disch_death_flag_value,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_flag, 0) AS disch_death_flag_flag,
    'disch_death_flag_caliber_01' AS disch_death_flag_caliber_source,
    10 AS disch_death_flag_caliber_priority,
    COALESCE(F_DEATH_FLAG.death_flag_value, CAST('98176' AS VARCHAR(64))) AS death_flag_value,
    COALESCE(F_DEATH_FLAG.death_flag_flag, 0) AS death_flag_flag,
    'death_flag_caliber_01' AS death_flag_caliber_source,
    10 AS death_flag_caliber_priority,
    COALESCE(F_STEMI_30D_DEATH_FLAG.stemi_30d_death_flag_value, CAST('98176' AS VARCHAR(64))) AS stemi_30d_death_flag_value,
    COALESCE(F_STEMI_30D_DEATH_FLAG.stemi_30d_death_flag_flag, 0) AS stemi_30d_death_flag_flag,
    'stemi_30d_death_flag_caliber_01' AS stemi_30d_death_flag_caliber_source,
    10 AS stemi_30d_death_flag_caliber_priority
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_FLAG_EXISTS F_STEMI_FLAG
    ON CAST(F_STEMI_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ECG10_FLAG_EXISTS F_STEMI_ECG10_FLAG
    ON CAST(F_STEMI_ECG10_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_ECG10_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_ECG10_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP1H_FLAG_EXISTS F_STEMI_ASP1H_FLAG
    ON CAST(F_STEMI_ASP1H_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_ASP1H_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_ASP1H_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_1H_FLAG_EXISTS F_STEMI_P2Y12_1H_FLAG
    ON CAST(F_STEMI_P2Y12_1H_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_P2Y12_1H_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_P2Y12_1H_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_REPF_FLAG_EXISTS F_STEMI_24H_REPF_FLAG
    ON CAST(F_STEMI_24H_REPF_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_24H_REPF_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_24H_REPF_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_FLAG_EXISTS F_STEMI_24H_THROM_FLAG
    ON CAST(F_STEMI_24H_THROM_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_24H_THROM_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_24H_THROM_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_DTD90_FLAG_EXISTS F_STEMI_24H_DTD90_FLAG
    ON CAST(F_STEMI_24H_DTD90_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_24H_DTD90_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_24H_DTD90_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_24H_THROM_DTN30_FLAG_EXISTS F_STEMI_24H_THROM_DTN30_FLAG
    ON CAST(F_STEMI_24H_THROM_DTN30_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_24H_THROM_DTN30_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_24H_THROM_DTN30_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB24H_FLAG_EXISTS F_STEMI_BB24H_FLAG
    ON CAST(F_STEMI_BB24H_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_BB24H_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_BB24H_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_UCG_FLAG_EXISTS F_STEMI_UCG_FLAG
    ON CAST(F_STEMI_UCG_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_UCG_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_UCG_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ASP_DC_FLAG_EXISTS F_STEMI_ASP_DC_FLAG
    ON CAST(F_STEMI_ASP_DC_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_ASP_DC_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_ASP_DC_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_P2Y12_DC_FLAG_EXISTS F_STEMI_P2Y12_DC_FLAG
    ON CAST(F_STEMI_P2Y12_DC_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_P2Y12_DC_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_P2Y12_DC_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_BB_DC_FLAG_EXISTS F_STEMI_BB_DC_FLAG
    ON CAST(F_STEMI_BB_DC_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_BB_DC_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_BB_DC_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_STATIN_DC_FLAG_EXISTS F_STEMI_STATIN_DC_FLAG
    ON CAST(F_STEMI_STATIN_DC_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_STATIN_DC_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_STATIN_DC_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ACEI_DC_FLAG_EXISTS F_STEMI_ACEI_DC_FLAG
    ON CAST(F_STEMI_ACEI_DC_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_ACEI_DC_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_ACEI_DC_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_ARB_DC_FLAG_EXISTS F_STEMI_ARB_DC_FLAG
    ON CAST(F_STEMI_ARB_DC_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_ARB_DC_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_ARB_DC_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DISCH_DEATH_FLAG_EXISTS F_DISCH_DEATH_FLAG
    ON CAST(F_DISCH_DEATH_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_DISCH_DEATH_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_DISCH_DEATH_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_DEATH_FLAG_EXISTS F_DEATH_FLAG
    ON CAST(F_DEATH_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_DEATH_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_DEATH_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_STEMI_30D_DEATH_FLAG_EXISTS F_STEMI_30D_DEATH_FLAG
    ON CAST(F_STEMI_30D_DEATH_FLAG.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_STEMI_30D_DEATH_FLAG.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_STEMI_30D_DEATH_FLAG.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
;

DROP TABLE IF EXISTS TMP.TEMP_HDW_CVD_QCTAG_INP_STEMI_60;

CREATE TABLE TMP.TEMP_HDW_CVD_QCTAG_INP_STEMI_60 (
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
    STEMI_FLAG VARCHAR(8),
    STEMI_ECG10_FLAG VARCHAR(8),
    STEMI_ASP1H_FLAG VARCHAR(8),
    STEMI_P2Y12_1H_FLAG VARCHAR(8),
    STEMI_24H_FLAG VARCHAR(8),
    STEMI_24H_REPF_FLAG VARCHAR(8),
    STEMI_24H_THROM_FLAG VARCHAR(8),
    STEMI_24H_DTD90_FLAG VARCHAR(8),
    STEMI_24H_THROM_DTN30_FLAG VARCHAR(8),
    STEMI_BB24H_FLAG VARCHAR(8),
    STEMI_UCG_FLAG VARCHAR(8),
    STEMI_ASP_DC_FLAG VARCHAR(8),
    STEMI_P2Y12_DC_FLAG VARCHAR(8),
    STEMI_BB_DC_FLAG VARCHAR(8),
    STEMI_STATIN_DC_FLAG VARCHAR(8),
    STEMI_ACEI_DC_FLAG VARCHAR(8),
    STEMI_ARB_DC_FLAG VARCHAR(8),
    DISCH_DEATH_FLAG VARCHAR(8),
    DEATH_FLAG VARCHAR(8),
    DEATH_AT TIMESTAMP,
    FU_30D_FLAG VARCHAR(8),
    STEMI_30D_DEATH_FLAG VARCHAR(8),
    STEMI_30D_READMIT_FLAG VARCHAR(8),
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
    stemi_flag_flag INT4,
    stemi_ecg10_flag_flag INT4,
    stemi_asp1h_flag_flag INT4,
    stemi_p2y12_1h_flag_flag INT4,
    stemi_24h_repf_flag_flag INT4,
    stemi_24h_throm_flag_flag INT4,
    stemi_24h_dtd90_flag_flag INT4,
    stemi_24h_throm_dtn30_flag_flag INT4,
    stemi_bb24h_flag_flag INT4,
    stemi_ucg_flag_flag INT4,
    stemi_asp_dc_flag_flag INT4,
    stemi_p2y12_dc_flag_flag INT4,
    stemi_bb_dc_flag_flag INT4,
    stemi_statin_dc_flag_flag INT4,
    stemi_acei_dc_flag_flag INT4,
    stemi_arb_dc_flag_flag INT4,
    disch_death_flag_flag INT4,
    death_flag_flag INT4,
    stemi_30d_death_flag_flag INT4
);

CREATE INDEX IDX_TEMP_HDW_CVD_QCTAG_INP_STEMI_60 ON TMP.TEMP_HDW_CVD_QCTAG_INP_STEMI_60 (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TEMP_HDW_CVD_QCTAG_INP_STEMI_60 (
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
    STEMI_FLAG,
    STEMI_ECG10_FLAG,
    STEMI_ASP1H_FLAG,
    STEMI_P2Y12_1H_FLAG,
    STEMI_24H_FLAG,
    STEMI_24H_REPF_FLAG,
    STEMI_24H_THROM_FLAG,
    STEMI_24H_DTD90_FLAG,
    STEMI_24H_THROM_DTN30_FLAG,
    STEMI_BB24H_FLAG,
    STEMI_UCG_FLAG,
    STEMI_ASP_DC_FLAG,
    STEMI_P2Y12_DC_FLAG,
    STEMI_BB_DC_FLAG,
    STEMI_STATIN_DC_FLAG,
    STEMI_ACEI_DC_FLAG,
    STEMI_ARB_DC_FLAG,
    DISCH_DEATH_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    FU_30D_FLAG,
    STEMI_30D_DEATH_FLAG,
    STEMI_30D_READMIT_FLAG,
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
    stemi_flag_flag,
    stemi_ecg10_flag_flag,
    stemi_asp1h_flag_flag,
    stemi_p2y12_1h_flag_flag,
    stemi_24h_repf_flag_flag,
    stemi_24h_throm_flag_flag,
    stemi_24h_dtd90_flag_flag,
    stemi_24h_throm_dtn30_flag_flag,
    stemi_bb24h_flag_flag,
    stemi_ucg_flag_flag,
    stemi_asp_dc_flag_flag,
    stemi_p2y12_dc_flag_flag,
    stemi_bb_dc_flag_flag,
    stemi_statin_dc_flag_flag,
    stemi_acei_dc_flag_flag,
    stemi_arb_dc_flag_flag,
    disch_death_flag_flag,
    death_flag_flag,
    stemi_30d_death_flag_flag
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
    COALESCE(src_inp_patient_enc_diagnosis.DIAGNOSIS_NO, src_inp_patient_enc_diagnosis.DIAGNOSIS_CODE) AS PRIMARY_DIAG_NO,
    src_inp_patient_enc_diagnosis.DIAGNOSIS_DESC AS PRIMARY_DIAG_NAME,
    F_FLAGS.stemi_flag_value AS STEMI_FLAG,
    F_FLAGS.stemi_ecg10_flag_value AS STEMI_ECG10_FLAG,
    F_FLAGS.stemi_asp1h_flag_value AS STEMI_ASP1H_FLAG,
    F_FLAGS.stemi_p2y12_1h_flag_value AS STEMI_P2Y12_1H_FLAG,
    CAST('98176' AS VARCHAR(64)) AS STEMI_24H_FLAG,
    F_FLAGS.stemi_24h_repf_flag_value AS STEMI_24H_REPF_FLAG,
    F_FLAGS.stemi_24h_throm_flag_value AS STEMI_24H_THROM_FLAG,
    F_FLAGS.stemi_24h_dtd90_flag_value AS STEMI_24H_DTD90_FLAG,
    F_FLAGS.stemi_24h_throm_dtn30_flag_value AS STEMI_24H_THROM_DTN30_FLAG,
    F_FLAGS.stemi_bb24h_flag_value AS STEMI_BB24H_FLAG,
    F_FLAGS.stemi_ucg_flag_value AS STEMI_UCG_FLAG,
    F_FLAGS.stemi_asp_dc_flag_value AS STEMI_ASP_DC_FLAG,
    F_FLAGS.stemi_p2y12_dc_flag_value AS STEMI_P2Y12_DC_FLAG,
    F_FLAGS.stemi_bb_dc_flag_value AS STEMI_BB_DC_FLAG,
    F_FLAGS.stemi_statin_dc_flag_value AS STEMI_STATIN_DC_FLAG,
    F_FLAGS.stemi_acei_dc_flag_value AS STEMI_ACEI_DC_FLAG,
    F_FLAGS.stemi_arb_dc_flag_value AS STEMI_ARB_DC_FLAG,
    F_FLAGS.disch_death_flag_value AS DISCH_DEATH_FLAG,
    F_FLAGS.death_flag_value AS DEATH_FLAG,
    CASE WHEN COALESCE(F_FLAGS.disch_death_flag_value, CAST('98176' AS VARCHAR(64))) = '98175' THEN CAST(COALESCE(a.DISCHARGED_FROM_WARD_AT, a.DISCHARGED_FROM_HOSPITAL_AT, a.DISCHARGED_AT) AS TIMESTAMP) ELSE CAST(NULL AS TIMESTAMP) END AS DEATH_AT,
    CAST('98176' AS VARCHAR(64)) AS FU_30D_FLAG,
    F_FLAGS.stemi_30d_death_flag_value AS STEMI_30D_DEATH_FLAG,
    CAST('98176' AS VARCHAR(64)) AS STEMI_30D_READMIT_FLAG,
    CASE WHEN COALESCE(a.IS_DEL, 0, 0) = 0 THEN CAST('1' AS VARCHAR(64)) ELSE CAST('2' AS VARCHAR(64)) END AS CURRENT_STATUS,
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
    COALESCE(F_FLAGS.stemi_flag_flag, 0) AS stemi_flag_flag,
    COALESCE(F_FLAGS.stemi_ecg10_flag_flag, 0) AS stemi_ecg10_flag_flag,
    COALESCE(F_FLAGS.stemi_asp1h_flag_flag, 0) AS stemi_asp1h_flag_flag,
    COALESCE(F_FLAGS.stemi_p2y12_1h_flag_flag, 0) AS stemi_p2y12_1h_flag_flag,
    COALESCE(F_FLAGS.stemi_24h_repf_flag_flag, 0) AS stemi_24h_repf_flag_flag,
    COALESCE(F_FLAGS.stemi_24h_throm_flag_flag, 0) AS stemi_24h_throm_flag_flag,
    COALESCE(F_FLAGS.stemi_24h_dtd90_flag_flag, 0) AS stemi_24h_dtd90_flag_flag,
    COALESCE(F_FLAGS.stemi_24h_throm_dtn30_flag_flag, 0) AS stemi_24h_throm_dtn30_flag_flag,
    COALESCE(F_FLAGS.stemi_bb24h_flag_flag, 0) AS stemi_bb24h_flag_flag,
    COALESCE(F_FLAGS.stemi_ucg_flag_flag, 0) AS stemi_ucg_flag_flag,
    COALESCE(F_FLAGS.stemi_asp_dc_flag_flag, 0) AS stemi_asp_dc_flag_flag,
    COALESCE(F_FLAGS.stemi_p2y12_dc_flag_flag, 0) AS stemi_p2y12_dc_flag_flag,
    COALESCE(F_FLAGS.stemi_bb_dc_flag_flag, 0) AS stemi_bb_dc_flag_flag,
    COALESCE(F_FLAGS.stemi_statin_dc_flag_flag, 0) AS stemi_statin_dc_flag_flag,
    COALESCE(F_FLAGS.stemi_acei_dc_flag_flag, 0) AS stemi_acei_dc_flag_flag,
    COALESCE(F_FLAGS.stemi_arb_dc_flag_flag, 0) AS stemi_arb_dc_flag_flag,
    COALESCE(F_FLAGS.disch_death_flag_flag, 0) AS disch_death_flag_flag,
    COALESCE(F_FLAGS.death_flag_flag, 0) AS death_flag_flag,
    COALESCE(F_FLAGS.stemi_30d_death_flag_flag, 0) AS stemi_30d_death_flag_flag
FROM tmp.tmp_cvd_qctag_inp_stemi_main K
INNER JOIN ods_win60.inpatient_encounter a
    ON K.ENCOUNTER_ID = CAST(a.ENCOUNTER_ID AS VARCHAR(64))
left join tmp.tmp_cvd_qctag_inp_stemi_primary_diagnosis src_inp_patient_enc_diagnosis
    on K.ENCOUNTER_ID = CAST(src_inp_patient_enc_diagnosis.ENCOUNTER_ID AS VARCHAR(64))
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_PROVIDER_ATTRIBUTE P_PROVIDER_1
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
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_STEMI_60_FLAG_CALIBER F_FLAGS
    ON CAST(F_FLAGS.ENCOUNTER_ID AS VARCHAR) = CAST(K.ENCOUNTER_ID AS VARCHAR)
   AND CAST(F_FLAGS.HOSP_SCOPE_SOID AS VARCHAR) = CAST(K.HOSP_SCOPE_SOID AS VARCHAR)
   AND CAST(F_FLAGS.SYS_SOID AS VARCHAR) = CAST(K.SYS_SOID AS VARCHAR)
;

DELETE FROM public.cvd_qctag_inp_stemi TGT
USING TMP.TEMP_HDW_CVD_QCTAG_INP_STEMI_60 SRC
WHERE CAST(TGT.ENCOUNTER_ID AS VARCHAR) = CAST(SRC.ENCOUNTER_ID AS VARCHAR)
  AND CAST(TGT.HOSP_SCOPE_SOID AS VARCHAR) = CAST(SRC.HOSP_SCOPE_SOID AS VARCHAR)
  AND CAST(TGT.SYS_SOID AS VARCHAR) = CAST(SRC.SYS_SOID AS VARCHAR)
;

INSERT INTO public.cvd_qctag_inp_stemi (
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
    STEMI_FLAG,
    STEMI_ECG10_FLAG,
    STEMI_ASP1H_FLAG,
    STEMI_P2Y12_1H_FLAG,
    STEMI_24H_FLAG,
    STEMI_24H_REPF_FLAG,
    STEMI_24H_THROM_FLAG,
    STEMI_24H_DTD90_FLAG,
    STEMI_24H_THROM_DTN30_FLAG,
    STEMI_BB24H_FLAG,
    STEMI_UCG_FLAG,
    STEMI_ASP_DC_FLAG,
    STEMI_P2Y12_DC_FLAG,
    STEMI_BB_DC_FLAG,
    STEMI_STATIN_DC_FLAG,
    STEMI_ACEI_DC_FLAG,
    STEMI_ARB_DC_FLAG,
    DISCH_DEATH_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    FU_30D_FLAG,
    STEMI_30D_DEATH_FLAG,
    STEMI_30D_READMIT_FLAG,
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
    SRC.STEMI_FLAG,
    SRC.STEMI_ECG10_FLAG,
    SRC.STEMI_ASP1H_FLAG,
    SRC.STEMI_P2Y12_1H_FLAG,
    SRC.STEMI_24H_FLAG,
    SRC.STEMI_24H_REPF_FLAG,
    SRC.STEMI_24H_THROM_FLAG,
    SRC.STEMI_24H_DTD90_FLAG,
    SRC.STEMI_24H_THROM_DTN30_FLAG,
    SRC.STEMI_BB24H_FLAG,
    SRC.STEMI_UCG_FLAG,
    SRC.STEMI_ASP_DC_FLAG,
    SRC.STEMI_P2Y12_DC_FLAG,
    SRC.STEMI_BB_DC_FLAG,
    SRC.STEMI_STATIN_DC_FLAG,
    SRC.STEMI_ACEI_DC_FLAG,
    SRC.STEMI_ARB_DC_FLAG,
    SRC.DISCH_DEATH_FLAG,
    SRC.DEATH_FLAG,
    SRC.DEATH_AT,
    SRC.FU_30D_FLAG,
    SRC.STEMI_30D_DEATH_FLAG,
    SRC.STEMI_30D_READMIT_FLAG,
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
    FROM TMP.TEMP_HDW_CVD_QCTAG_INP_STEMI_60
    ORDER BY ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST, CREATED_AT DESC NULLS LAST
) SRC;

