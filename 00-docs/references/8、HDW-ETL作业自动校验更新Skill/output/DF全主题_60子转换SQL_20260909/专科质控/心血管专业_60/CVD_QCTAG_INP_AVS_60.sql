CREATE SCHEMA IF NOT EXISTS TMP;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_main;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_main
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
INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO g1
    ON CAST(g1.INHOSPITALNO AS VARCHAR) = CAST(a.ENCOUNTER_ID AS VARCHAR)
   AND COALESCE(g1.lake_del_flag, 0) = 0 AND COALESCE(g1.archstate, '0') <> '9' AND COALESCE(g1.state, '') NOT IN ('9', '99') AND COALESCE(g1.cancletime, '') = ''
   AND (COALESCE(CAST(g1.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(g1.designedoptcode AS VARCHAR), '') ILIKE '%35.05%' OR COALESCE(CAST(g1.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(g1.designedoptcode AS VARCHAR), '') ILIKE '%35.06%' OR COALESCE(CAST(g1.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(g1.designedoptcode AS VARCHAR), '') ILIKE '%35.21%' OR COALESCE(CAST(g1.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(g1.designedoptcode AS VARCHAR), '') ILIKE '%35.22%' OR CAST(g1.designedoptname AS VARCHAR) ILIKE '%主动脉瓣成形%' OR CAST(g1.designedoptname AS VARCHAR) ILIKE '%主动脉瓣置换%' OR CAST(g1.designedoptname AS VARCHAR) ILIKE '%主动脉瓣手术%')
WHERE (
    g1.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME}
)
AND a.ENCOUNTER_ID IS NOT NULL
;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_main ON tmp.tmp_cvd_qctag_inp_avs_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

drop table if exists tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis_ranked;

create table tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis_ranked
as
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
from ods_win60.INP_PATIENT_ENC_DIAGNOSIS d
inner join tmp.tmp_cvd_qctag_inp_avs_main k_diag
    on k_diag.ENCOUNTER_ID = CAST(d.ENCOUNTER_ID AS VARCHAR(64))
where
            CAST(d.DIAGNOSIS_PRI_SEC_CODE AS VARCHAR) = '98451'
            and COALESCE(d.IS_DEL, 0) = 0
;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_primary_diagnosis_ranked_enc ON tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis_ranked (ENCOUNTER_ID);

drop table if exists tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis;

create table tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis
as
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
from tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis_ranked dx
where dx.rn = 1
;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_primary_diagnosis_enc ON tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis (ENCOUNTER_ID);

drop table if exists TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_PROVIDER_ATTRIBUTE_RANKED;

create table TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_PROVIDER_ATTRIBUTE_RANKED
as
select
            p.ENCOUNTER_ID,
            p.EMPLOYEE_ID,
            DE.EMPLOYEE_NO,
            DE.EMPLOYEE_NAME,
            row_number() over (partition by p.ENCOUNTER_ID order by p.ORDER_NUM asc nulls last, p.PARTICIPANT_AT desc nulls last, p.CREATED_AT desc nulls last, p.MODIFIED_AT desc nulls last) as rn
from ods_win60.INPATIENT_PARTICIPANT p
inner join tmp.tmp_cvd_qctag_inp_avs_main k_provider
    on k_provider.ENCOUNTER_ID = CAST(p.ENCOUNTER_ID AS VARCHAR(64))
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

drop table if exists TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_PROVIDER_ATTRIBUTE;

create table TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_PROVIDER_ATTRIBUTE
as
select
        r.ENCOUNTER_ID,
        r.EMPLOYEE_ID,
        r.EMPLOYEE_NO,
        r.EMPLOYEE_NAME
from TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_PROVIDER_ATTRIBUTE_RANKED r
where
        r.rn = 1
;

CREATE INDEX idx_tmp_hdw_cvd_qctag_inp_avs_60_provider_attr_enc ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_PROVIDER_ATTRIBUTE (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_avs_surgery_matched;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_avs_surgery_matched
AS
SELECT
    CAST(op.INHOSPITALNO AS VARCHAR(64)) AS ENCOUNTER_ID,
    op.DESIGNEDOPTCODE,
    op.DESIGNEDOPTNAME,
    op.REGOPTID,
    CAST(op.APPLY_OPERATOR_TIME AS TIMESTAMP) AS APPLY_OPERATOR_TIME,
    CAST(op.STARTTIME AS TIMESTAMP) AS STARTTIME,
    CAST(op.ENDTIME AS TIMESTAMP) AS ENDTIME,
    ROW_NUMBER() OVER (
        PARTITION BY CAST(op.INHOSPITALNO AS VARCHAR(64))
        ORDER BY (op.APPLY_OPERATOR_TIME IS NULL), CAST(op.APPLY_OPERATOR_TIME AS TIMESTAMP) ASC,
                 (op.REGOPTID IS NULL), op.REGOPTID ASC
    ) AS rn
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO op
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_main k_surg
    ON k_surg.ENCOUNTER_ID = CAST(op.INHOSPITALNO AS VARCHAR(64))
WHERE COALESCE(op.ARCHSTATE, '0') = '0'
  AND op.APPLY_OPERATOR_TIME IS NOT NULL
  AND (
        CAST(op.DESIGNEDOPTCODE AS VARCHAR) LIKE '35.05%'
     OR CAST(op.DESIGNEDOPTCODE AS VARCHAR) LIKE '35.06%'
     OR CAST(op.DESIGNEDOPTCODE AS VARCHAR) LIKE '35.11%'
     OR CAST(op.DESIGNEDOPTCODE AS VARCHAR) LIKE '35.21%'
     OR CAST(op.DESIGNEDOPTCODE AS VARCHAR) LIKE '35.22%'
     OR CAST(op.DESIGNEDOPTNAME AS VARCHAR) ILIKE '%主动脉瓣成形%'
     OR CAST(op.DESIGNEDOPTNAME AS VARCHAR) ILIKE '%主动脉瓣置换%'
     OR CAST(op.DESIGNEDOPTNAME AS VARCHAR) ILIKE '%主动脉瓣生物瓣膜置换%'
     OR CAST(op.DESIGNEDOPTNAME AS VARCHAR) ILIKE '%主动脉瓣机械瓣膜置换%'
     OR CAST(op.DESIGNEDOPTNAME AS VARCHAR) ILIKE '%血管内主动脉瓣置换%'
  )
  AND CAST(op.DESIGNEDOPTNAME AS VARCHAR) NOT ILIKE '%二尖瓣%'
  AND CAST(op.DESIGNEDOPTNAME AS VARCHAR) NOT ILIKE '%三尖瓣%'
;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor
AS
SELECT
    ENCOUNTER_ID,
    MIN(APPLY_OPERATOR_TIME) AS avs_surgery_at,
    MIN(STARTTIME) AS avs_surgery_start_at,
    MAX(ENDTIME) AS avs_surgery_end_at
FROM tmp.tmp_cvd_qctag_inp_avs_avs_surgery_matched
GROUP BY ENCOUNTER_ID
;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_avs_surgery_primary;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_avs_surgery_primary
AS
SELECT
    ENCOUNTER_ID,
    DESIGNEDOPTCODE,
    DESIGNEDOPTNAME,
    REGOPTID,
    APPLY_OPERATOR_TIME,
    STARTTIME,
    ENDTIME
FROM tmp.tmp_cvd_qctag_inp_avs_avs_surgery_matched
WHERE rn = 1
;

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_avs_surgery_matched;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_avs_surgery_anchor_enc ON tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor (ENCOUNTER_ID);

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_avs_surgery_primary_enc ON tmp.tmp_cvd_qctag_inp_avs_avs_surgery_primary (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_exam_report_batch;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_exam_report_batch
AS
SELECT
    CAST(t.EXAM_ENCOUNTER_ID AS VARCHAR(64)) AS ENCOUNTER_ID,
    r.REPORT_AT,
    r.EXAM_CONCLUSION_PLAIN_TEXT,
    p.EXAM_ITEM_NAMES
FROM ods_win60.EXAM_TASK t
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_main k_exam
    ON k_exam.ENCOUNTER_ID = CAST(t.EXAM_ENCOUNTER_ID AS VARCHAR(64))
INNER JOIN ods_win60.EXAM_REPORT r
    ON t.EXAM_TASK_ID = r.EXAM_TASK_ID
INNER JOIN ods_win60.PLATFORM_REPORT p
    ON r.EXAM_REPORT_ID = p.PLATFORM_REPORT_ID
WHERE COALESCE(t.IS_DEL, 0) = 0
;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_exam_report_batch_enc ON tmp.tmp_cvd_qctag_inp_avs_exam_report_batch (ENCOUNTER_ID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_unplan_reop_hit;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_unplan_reop_hit
AS
SELECT DISTINCT CAST(op.INHOSPITALNO AS VARCHAR(64)) AS ENCOUNTER_ID
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO op
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_main k_unplan
    ON k_unplan.ENCOUNTER_ID = CAST(op.INHOSPITALNO AS VARCHAR(64))
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor a_unplan
    ON a_unplan.ENCOUNTER_ID = k_unplan.ENCOUNTER_ID
WHERE COALESCE(op.ARCHSTATE, '0') = '0'
  AND CAST(op.OPERATENUMBER AS INT) >= 2
  AND (
        COALESCE(op.EMERGENCY, '0') = '1'
     OR CAST(op.REASONS AS VARCHAR) ILIKE '%非计划%'
     OR CAST(op.MEMO AS VARCHAR) ILIKE '%非计划%'
  )
  AND op.APPLY_OPERATOR_TIME IS NOT NULL
  AND CAST(op.APPLY_OPERATOR_TIME AS TIMESTAMP) > a_unplan.avs_surgery_at
;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_unplan_reop_hit_enc ON tmp.tmp_cvd_qctag_inp_avs_unplan_reop_hit (ENCOUNTER_ID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    avs_flag_value VARCHAR(8),
    avs_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_avs_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    avs_flag_value,
    avs_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS avs_flag_value,
    1 AS avs_flag_flag
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor src_avs_flag
    ON K.ENCOUNTER_ID = src_avs_flag.ENCOUNTER_ID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_UNPLAN_SURG_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_UNPLAN_SURG_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    unplan_surg_flag_value VARCHAR(8),
    unplan_surg_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_unplan_surg_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_UNPLAN_SURG_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_UNPLAN_SURG_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_unplan_reop_hit src_unplan_surg_flag
    ON K.ENCOUNTER_ID = src_unplan_surg_flag.ENCOUNTER_ID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_TEE_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_TEE_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    tee_flag_value VARCHAR(8),
    tee_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_tee_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_TEE_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_TEE_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    tee_flag_value,
    tee_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS tee_flag_value,
    1 AS tee_flag_flag
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor avs_anchor_tee
    ON K.ENCOUNTER_ID = avs_anchor_tee.ENCOUNTER_ID
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_exam_report_batch src_exam_report
    ON K.ENCOUNTER_ID = src_exam_report.ENCOUNTER_ID
   AND (
        CAST(src_exam_report.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%经食管超声%'
     OR CAST(src_exam_report.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%经食道超声%'
     OR CAST(src_exam_report.EXAM_ITEM_NAMES AS VARCHAR) ILIKE '%TEE%'
   )
   AND src_exam_report.REPORT_AT IS NOT NULL
   AND CAST(src_exam_report.REPORT_AT AS TIMESTAMP) >= COALESCE(avs_anchor_tee.avs_surgery_start_at, avs_anchor_tee.avs_surgery_at)
   AND CAST(src_exam_report.REPORT_AT AS TIMESTAMP) <= COALESCE(avs_anchor_tee.avs_surgery_end_at, avs_anchor_tee.avs_surgery_at)
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_EOAI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_EOAI_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    eoai_flag_value VARCHAR(8),
    eoai_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_eoai_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_EOAI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_EOAI_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    eoai_flag_value,
    eoai_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS eoai_flag_value,
    1 AS eoai_flag_flag
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor avs_anchor_eoai
    ON K.ENCOUNTER_ID = avs_anchor_eoai.ENCOUNTER_ID
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_exam_report_batch src_eoai_exam_report
    ON K.ENCOUNTER_ID = src_eoai_exam_report.ENCOUNTER_ID
   AND (
        (
            CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%EOAI%'
            AND (
                CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%>0.85%'
             OR CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%≥0.85%'
             OR CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%大于0.85%'
            )
        )
     OR (
            CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%有效瓣口面积指数%'
            AND (
                CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%>0.85%'
             OR CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%≥0.85%'
             OR CAST(src_eoai_exam_report.EXAM_CONCLUSION_PLAIN_TEXT AS VARCHAR) ILIKE '%大于0.85%'
            )
        )
   )
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DEEP_INF_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DEEP_INF_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    deep_inf_flag_value VARCHAR(8),
    deep_inf_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_deep_inf_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DEEP_INF_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DEEP_INF_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor avs_anchor_deep_inf
    ON K.ENCOUNTER_ID = avs_anchor_deep_inf.ENCOUNTER_ID
INNER JOIN ods_win60.INP_PATIENT_ENC_DIAGNOSIS src_deep_inf_flag
    ON K.ENCOUNTER_ID = CAST(src_deep_inf_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_deep_inf_flag.IS_DEL, 0) = 0
   AND (
        CAST(src_deep_inf_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'T81.4%'
     OR CAST(src_deep_inf_flag.DIAGNOSIS_DESC AS VARCHAR) ILIKE '%胸骨深部%'
     OR CAST(src_deep_inf_flag.DIAGNOSIS_DESC AS VARCHAR) ILIKE '%纵膈%'
     OR CAST(src_deep_inf_flag.DIAGNOSIS_DESC AS VARCHAR) ILIKE '%纵隔%'
   )
   AND src_deep_inf_flag.DIAGNOSIS_DATE IS NOT NULL
   AND CAST(src_deep_inf_flag.DIAGNOSIS_DATE AS TIMESTAMP) > COALESCE(avs_anchor_deep_inf.avs_surgery_end_at, avs_anchor_deep_inf.avs_surgery_at)
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_STROKE_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_STROKE_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    stroke_flag_value VARCHAR(8),
    stroke_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_stroke_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_STROKE_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_STROKE_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor avs_anchor_stroke
    ON K.ENCOUNTER_ID = avs_anchor_stroke.ENCOUNTER_ID
INNER JOIN ods_win60.INP_PATIENT_ENC_DIAGNOSIS src_stroke_flag
    ON K.ENCOUNTER_ID = CAST(src_stroke_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_stroke_flag.IS_DEL, 0) = 0
   AND (CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I60%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I61%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I63%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I62%' OR CAST(src_stroke_flag.DIAGNOSIS_CODE AS VARCHAR) LIKE 'I64%')
   AND src_stroke_flag.DIAGNOSIS_DATE IS NOT NULL
   AND CAST(src_stroke_flag.DIAGNOSIS_DATE AS TIMESTAMP) > COALESCE(avs_anchor_stroke.avs_surgery_end_at, avs_anchor_stroke.avs_surgery_at)
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AKI_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AKI_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    aki_flag_value VARCHAR(8),
    aki_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_aki_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AKI_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_aki_hit;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_aki_hit
AS
SELECT DISTINCT k_aki.ENCOUNTER_ID
FROM tmp.tmp_cvd_qctag_inp_avs_main k_aki
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor a_aki
    ON a_aki.ENCOUNTER_ID = k_aki.ENCOUNTER_ID
INNER JOIN ods_win60.INP_PATIENT_ENC_DIAGNOSIS d_aki
    ON k_aki.ENCOUNTER_ID = CAST(d_aki.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(d_aki.IS_DEL, 0) = 0
   AND CAST(d_aki.DIAGNOSIS_CODE AS VARCHAR) LIKE 'N17%'
   AND d_aki.DIAGNOSIS_DATE IS NOT NULL
   AND CAST(d_aki.DIAGNOSIS_DATE AS TIMESTAMP) > COALESCE(a_aki.avs_surgery_end_at, a_aki.avs_surgery_at)
UNION
SELECT DISTINCT k_aki_ord.ENCOUNTER_ID
FROM tmp.tmp_cvd_qctag_inp_avs_main k_aki_ord
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor a_aki_ord
    ON a_aki_ord.ENCOUNTER_ID = k_aki_ord.ENCOUNTER_ID
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM o_aki
    ON k_aki_ord.ENCOUNTER_ID = CAST(o_aki.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(o_aki.IS_DEL, 0) = 0
   AND (
        CAST(o_aki.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%血液透析%'
     OR CAST(o_aki.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%肾脏替代%'
     OR CAST(o_aki.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%CRRT%'
   )
   AND o_aki.CONTINUOUS_ADMIN_AT IS NOT NULL
   AND CAST(o_aki.CONTINUOUS_ADMIN_AT AS TIMESTAMP) > COALESCE(a_aki_ord.avs_surgery_end_at, a_aki_ord.avs_surgery_at)
;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_aki_hit_enc ON tmp.tmp_cvd_qctag_inp_avs_aki_hit (ENCOUNTER_ID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AKI_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_aki_hit src_aki_hit
    ON K.ENCOUNTER_ID = src_aki_hit.ENCOUNTER_ID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_MV_24H_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_MV_24H_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    mv_24h_flag_value VARCHAR(8),
    mv_24h_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_mv_24h_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_MV_24H_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS tmp.tmp_cvd_qctag_inp_avs_mv_24h_hit;

CREATE TABLE tmp.tmp_cvd_qctag_inp_avs_mv_24h_hit
AS
SELECT DISTINCT k_mv.ENCOUNTER_ID
FROM tmp.tmp_cvd_qctag_inp_avs_main k_mv
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor a_mv
    ON a_mv.ENCOUNTER_ID = k_mv.ENCOUNTER_ID
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM o_mv
    ON k_mv.ENCOUNTER_ID = CAST(o_mv.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(o_mv.IS_DEL, 0) = 0
   AND o_mv.CONTINUOUS_ADMIN_AT IS NOT NULL
   AND CAST(o_mv.CONTINUOUS_ADMIN_AT AS TIMESTAMP) > COALESCE(a_mv.avs_surgery_end_at, a_mv.avs_surgery_at)
   AND (
        CAST(o_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%呼吸机治疗[大于等于96小时]%'
     OR CAST(o_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%呼吸机治疗[≥96小时]%'
     OR (
            (
                CAST(o_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%呼吸机%'
             OR CAST(o_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%机械通气%'
            )
        AND (
             FALSE
          OR CAST(o_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%≥24%'
          OR CAST(o_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%大于等于24%'
          OR CAST(o_mv.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%大于等于96%'
        )
     )
   )
;

CREATE INDEX idx_tmp_cvd_qctag_inp_avs_mv_24h_hit_enc ON tmp.tmp_cvd_qctag_inp_avs_mv_24h_hit (ENCOUNTER_ID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_MV_24H_FLAG_EXISTS (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    mv_24h_flag_value,
    mv_24h_flag_flag
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    CAST('98175' AS VARCHAR(64)) AS mv_24h_flag_value,
    1 AS mv_24h_flag_flag
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN tmp.tmp_cvd_qctag_inp_avs_mv_24h_hit src_mv_hit
    ON K.ENCOUNTER_ID = src_mv_hit.ENCOUNTER_ID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DIS_ACGL_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DIS_ACGL_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    dis_acgl_flag_value VARCHAR(8),
    dis_acgl_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_dis_acgl_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DIS_ACGL_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DIS_ACGL_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN ods_win60.INP_CLI_ORDER_ITEM src_dis_acgl_flag
    ON K.ENCOUNTER_ID = CAST(src_dis_acgl_flag.ENCOUNTER_ID AS VARCHAR(64))
   AND COALESCE(src_dis_acgl_flag.IS_DEL, 0) = 0
   AND (CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%达比加群酯%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%肝素钠%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%复方肝素钠尿囊素%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%低分子量肝素钠%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%肝素钙%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%贝米肝素钠%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%肝素钠维生素E%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%那曲肝素钙%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%华法林%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%利伐沙班%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%达比加群%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%艾多沙班%' OR CAST(src_dis_acgl_flag.ORDER_ITEM_CONTENT AS VARCHAR) ILIKE '%阿哌沙班等抗凝药物%')
   AND src_dis_acgl_flag.CONTINUOUS_ADMIN_AT IS NOT NULL
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DISCH_DEATH_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DISCH_DEATH_FLAG_EXISTS (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL
);

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_disch_death_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DISCH_DEATH_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DISCH_DEATH_FLAG_EXISTS (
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
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN public.inp_encounter IE
    ON CAST(IE.encounter_id AS VARCHAR) = K.ENCOUNTER_ID
   AND COALESCE(IE.is_del, 0) = 0
WHERE COALESCE(IE.discharge_outcome_name, '') ILIKE '%死亡%'
   OR COALESCE(CAST(IE.discharge_outcome_no AS VARCHAR), '') = '5'
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS AS
SELECT K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID,
       CAST('98175' AS VARCHAR(64)) AS avs_flag_value,
       1 AS avs_flag_flag
FROM tmp.tmp_cvd_qctag_inp_avs_main K
WHERE EXISTS (
    SELECT 1
    FROM ods_win60.MAHP_DMTS_MAIN A
    INNER JOIN ods_win60.MAHP_DMTS_ICD_OPERATION SURG
        ON SURG.MAHP_DMTS_ID = A.MAHP_DMTS_ID
       AND SURG.HOSPITAL_SOID = A.HOSPITAL_SOID
    WHERE CAST(A.ENCOUNTER_ID AS VARCHAR) = K.ENCOUNTER_ID
      AND COALESCE(A.IS_DEL, 0) = 0
      AND (CAST(SURG.operation_no AS VARCHAR) LIKE '35.05%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '35.06%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '35.21%' OR CAST(SURG.operation_no AS VARCHAR) LIKE '35.22%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉瓣成形%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉瓣置换%' OR CAST(SURG.operation_name AS VARCHAR) ILIKE '%主动脉瓣手术%')
)
OR EXISTS (
    SELECT 1
    FROM ods_wn_sm.TH_BUSI_OPERATION_INFO SM
    WHERE CAST(SM.INHOSPITALNO AS VARCHAR) = K.ENCOUNTER_ID
      AND COALESCE(SM.lake_del_flag, 0) = 0 AND COALESCE(SM.archstate, '0') <> '9' AND COALESCE(SM.state, '') NOT IN ('9', '99') AND COALESCE(SM.cancletime, '') = ''
      AND (COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.05%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.06%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.21%' OR COALESCE(CAST(SM.designedoptname AS VARCHAR), '') || ' ' || COALESCE(CAST(SM.designedoptcode AS VARCHAR), '') ILIKE '%35.22%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉瓣成形%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉瓣置换%' OR CAST(SM.designedoptname AS VARCHAR) ILIKE '%主动脉瓣手术%')
)
GROUP BY K.ENCOUNTER_ID, K.HOSP_SCOPE_SOID, K.SYS_SOID;

CREATE INDEX IDX_tmp_hdw_cvd_qctag_inp_avs_60_avs_flag_exists ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DROP TABLE IF EXISTS TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_FLAG_CALIBER;

CREATE TABLE TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_FLAG_CALIBER (
    ENCOUNTER_ID VARCHAR(64) NOT NULL,
    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
    SYS_SOID VARCHAR(64) NOT NULL,
    avs_flag_value VARCHAR(8),
    avs_flag_flag INT4 NOT NULL,
    avs_flag_caliber_source VARCHAR(128) NOT NULL,
    avs_flag_caliber_priority INT4 NOT NULL,
    unplan_surg_flag_value VARCHAR(8),
    unplan_surg_flag_flag INT4 NOT NULL,
    unplan_surg_flag_caliber_source VARCHAR(128) NOT NULL,
    unplan_surg_flag_caliber_priority INT4 NOT NULL,
    tee_flag_value VARCHAR(8),
    tee_flag_flag INT4 NOT NULL,
    tee_flag_caliber_source VARCHAR(128) NOT NULL,
    tee_flag_caliber_priority INT4 NOT NULL,
    eoai_flag_value VARCHAR(8),
    eoai_flag_flag INT4 NOT NULL,
    eoai_flag_caliber_source VARCHAR(128) NOT NULL,
    eoai_flag_caliber_priority INT4 NOT NULL,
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
    dis_acgl_flag_value VARCHAR(8),
    dis_acgl_flag_flag INT4 NOT NULL,
    dis_acgl_flag_caliber_source VARCHAR(128) NOT NULL,
    dis_acgl_flag_caliber_priority INT4 NOT NULL,
    disch_death_flag_value VARCHAR(8),
    disch_death_flag_flag INT4 NOT NULL,
    disch_death_flag_caliber_source VARCHAR(128) NOT NULL,
    disch_death_flag_caliber_priority INT4 NOT NULL,
    mv_24h_flag_value VARCHAR(8),
    mv_24h_flag_flag INT4 NOT NULL,
    mv_24h_flag_caliber_source VARCHAR(128) NOT NULL,
    mv_24h_flag_caliber_priority INT4 NOT NULL
);

CREATE INDEX IDX_TMP_HDW_CVD_QCTAG_INP_AVS_60_FLAG_CALIBER ON TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_FLAG_CALIBER (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_FLAG_CALIBER (
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    avs_flag_value,
    avs_flag_flag,
    avs_flag_caliber_source,
    avs_flag_caliber_priority,
    unplan_surg_flag_value,
    unplan_surg_flag_flag,
    unplan_surg_flag_caliber_source,
    unplan_surg_flag_caliber_priority,
    tee_flag_value,
    tee_flag_flag,
    tee_flag_caliber_source,
    tee_flag_caliber_priority,
    eoai_flag_value,
    eoai_flag_flag,
    eoai_flag_caliber_source,
    eoai_flag_caliber_priority,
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
    dis_acgl_flag_value,
    dis_acgl_flag_flag,
    dis_acgl_flag_caliber_source,
    dis_acgl_flag_caliber_priority,
    disch_death_flag_value,
    disch_death_flag_flag,
    disch_death_flag_caliber_source,
    disch_death_flag_caliber_priority,
    mv_24h_flag_value,
    mv_24h_flag_flag,
    mv_24h_flag_caliber_source,
    mv_24h_flag_caliber_priority
)
SELECT
    K.ENCOUNTER_ID,
    K.HOSP_SCOPE_SOID,
    K.SYS_SOID,
    COALESCE(F_AVS_FLAG.avs_flag_value, CAST('98176' AS VARCHAR(64))) AS avs_flag_value,
    COALESCE(F_AVS_FLAG.avs_flag_flag, 0) AS avs_flag_flag,
    'avs_flag_caliber_01' AS avs_flag_caliber_source,
    10 AS avs_flag_caliber_priority,
    COALESCE(F_UNPLAN_SURG_FLAG.unplan_surg_flag_value, CAST('98176' AS VARCHAR(64))) AS unplan_surg_flag_value,
    COALESCE(F_UNPLAN_SURG_FLAG.unplan_surg_flag_flag, 0) AS unplan_surg_flag_flag,
    'unplan_surg_flag_caliber_01' AS unplan_surg_flag_caliber_source,
    10 AS unplan_surg_flag_caliber_priority,
    COALESCE(F_TEE_FLAG.tee_flag_value, CAST('98176' AS VARCHAR(64))) AS tee_flag_value,
    COALESCE(F_TEE_FLAG.tee_flag_flag, 0) AS tee_flag_flag,
    'tee_flag_caliber_01' AS tee_flag_caliber_source,
    10 AS tee_flag_caliber_priority,
    COALESCE(F_EOAI_FLAG.eoai_flag_value, CAST('98176' AS VARCHAR(64))) AS eoai_flag_value,
    COALESCE(F_EOAI_FLAG.eoai_flag_flag, 0) AS eoai_flag_flag,
    'eoai_flag_caliber_01' AS eoai_flag_caliber_source,
    10 AS eoai_flag_caliber_priority,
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
    COALESCE(F_DIS_ACGL_FLAG.dis_acgl_flag_value, CAST('98176' AS VARCHAR(64))) AS dis_acgl_flag_value,
    COALESCE(F_DIS_ACGL_FLAG.dis_acgl_flag_flag, 0) AS dis_acgl_flag_flag,
    'dis_acgl_flag_caliber_01' AS dis_acgl_flag_caliber_source,
    10 AS dis_acgl_flag_caliber_priority,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_value, CAST('98176' AS VARCHAR(64))) AS disch_death_flag_value,
    COALESCE(F_DISCH_DEATH_FLAG.disch_death_flag_flag, 0) AS disch_death_flag_flag,
    'disch_death_flag_caliber_01' AS disch_death_flag_caliber_source,
    10 AS disch_death_flag_caliber_priority,
    COALESCE(F_MV_24H_FLAG.mv_24h_flag_value, CAST('98176' AS VARCHAR(64))) AS mv_24h_flag_value,
    COALESCE(F_MV_24H_FLAG.mv_24h_flag_flag, 0) AS mv_24h_flag_flag,
    'mv_24h_flag_caliber_01' AS mv_24h_flag_caliber_source,
    10 AS mv_24h_flag_caliber_priority
FROM tmp.tmp_cvd_qctag_inp_avs_main K
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AVS_FLAG_EXISTS F_AVS_FLAG
    ON F_AVS_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_AVS_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_AVS_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_UNPLAN_SURG_FLAG_EXISTS F_UNPLAN_SURG_FLAG
    ON F_UNPLAN_SURG_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_UNPLAN_SURG_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_UNPLAN_SURG_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_TEE_FLAG_EXISTS F_TEE_FLAG
    ON F_TEE_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_TEE_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_TEE_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_EOAI_FLAG_EXISTS F_EOAI_FLAG
    ON F_EOAI_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_EOAI_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_EOAI_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DEEP_INF_FLAG_EXISTS F_DEEP_INF_FLAG
    ON F_DEEP_INF_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DEEP_INF_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DEEP_INF_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_STROKE_FLAG_EXISTS F_STROKE_FLAG
    ON F_STROKE_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_STROKE_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_STROKE_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_AKI_FLAG_EXISTS F_AKI_FLAG
    ON F_AKI_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_AKI_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_AKI_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DIS_ACGL_FLAG_EXISTS F_DIS_ACGL_FLAG
    ON F_DIS_ACGL_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DIS_ACGL_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DIS_ACGL_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_DISCH_DEATH_FLAG_EXISTS F_DISCH_DEATH_FLAG
    ON F_DISCH_DEATH_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_DISCH_DEATH_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_DISCH_DEATH_FLAG.SYS_SOID = K.SYS_SOID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_MV_24H_FLAG_EXISTS F_MV_24H_FLAG
    ON F_MV_24H_FLAG.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_MV_24H_FLAG.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_MV_24H_FLAG.SYS_SOID = K.SYS_SOID
;

DROP TABLE IF EXISTS TMP.TEMP_HDW_CVD_QCTAG_INP_AVS_60;

CREATE TABLE TMP.TEMP_HDW_CVD_QCTAG_INP_AVS_60 (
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
    AVS_FLAG VARCHAR(8),
    UNPLAN_SURG_FLAG VARCHAR(8),
    TEE_FLAG VARCHAR(8),
    EOAI_FLAG VARCHAR(8),
    MV_24H_FLAG VARCHAR(8),
    DEEP_INF_FLAG VARCHAR(8),
    STROKE_FLAG VARCHAR(8),
    AKI_FLAG VARCHAR(8),
    DIS_ACGL_FLAG VARCHAR(8),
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
    avs_flag_flag INT4,
    unplan_surg_flag_flag INT4,
    tee_flag_flag INT4,
    eoai_flag_flag INT4,
    deep_inf_flag_flag INT4,
    stroke_flag_flag INT4,
    aki_flag_flag INT4,
    dis_acgl_flag_flag INT4,
    disch_death_flag_flag INT4
);

CREATE INDEX IDX_TEMP_HDW_CVD_QCTAG_INP_AVS_60 ON TMP.TEMP_HDW_CVD_QCTAG_INP_AVS_60 (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

INSERT INTO TMP.TEMP_HDW_CVD_QCTAG_INP_AVS_60 (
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
    AVS_FLAG,
    UNPLAN_SURG_FLAG,
    TEE_FLAG,
    EOAI_FLAG,
    MV_24H_FLAG,
    DEEP_INF_FLAG,
    STROKE_FLAG,
    AKI_FLAG,
    DIS_ACGL_FLAG,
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
    avs_flag_flag,
    unplan_surg_flag_flag,
    tee_flag_flag,
    eoai_flag_flag,
    deep_inf_flag_flag,
    stroke_flag_flag,
    aki_flag_flag,
    dis_acgl_flag_flag,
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
    CAST(avs_anchor.avs_surgery_at AS TIMESTAMP) AS SURGERY_AT,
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
    CAST(src_surgery.DESIGNEDOPTCODE AS VARCHAR(64)) AS SURGERY_ID,
    CAST(dict_surgery_no.SURG_OPERATION_NO AS VARCHAR(64)) AS SURGERY_NO,
    CAST(src_surgery.DESIGNEDOPTNAME AS VARCHAR(128)) AS SURGERY_NAME,
    F_FLAGS.avs_flag_value AS AVS_FLAG,
    F_FLAGS.unplan_surg_flag_value AS UNPLAN_SURG_FLAG,
    F_FLAGS.tee_flag_value AS TEE_FLAG,
    F_FLAGS.eoai_flag_value AS EOAI_FLAG,
    F_FLAGS.mv_24h_flag_value AS MV_24H_FLAG,
    F_FLAGS.deep_inf_flag_value AS DEEP_INF_FLAG,
    F_FLAGS.stroke_flag_value AS STROKE_FLAG,
    F_FLAGS.aki_flag_value AS AKI_FLAG,
    F_FLAGS.dis_acgl_flag_value AS DIS_ACGL_FLAG,
    F_FLAGS.disch_death_flag_value AS DISCH_DEATH_FLAG,
    CASE WHEN COALESCE(F_FLAGS.disch_death_flag_value, CAST('98176' AS VARCHAR(64))) = '98175' THEN CAST(COALESCE(a.DISCHARGED_FROM_WARD_AT, a.DISCHARGED_FROM_HOSPITAL_AT, a.DISCHARGED_AT) AS TIMESTAMP) ELSE CAST(NULL AS TIMESTAMP) END AS DEATH_AT,
    CASE WHEN COALESCE(a.IS_DEL, 0) = 0 THEN CAST('1' AS VARCHAR(64)) ELSE CAST('2' AS VARCHAR(64)) END AS CURRENT_STATUS,
    a.SOURCE_HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    hospital_area_org.code AS HOSPITAL_AREA_NO,
    org.id AS HOSP_SCOPE_SOID,
    COALESCE(org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    CAST('ods' AS VARCHAR(64)) AS SYS_SOID,
    a.IS_DEL AS IS_DEL,
    a.CREATED_AT AS CREATED_AT,
    a.MODIFIED_AT AS MODIFIED_AT,
    NOW() AS LOCAL_TABLE_CREATED_AT,
    a.LAKE_MODIFIED_AT AS LAKE_MODIFIED_AT,
    COALESCE(F_FLAGS.avs_flag_flag, 0) AS avs_flag_flag,
    COALESCE(F_FLAGS.unplan_surg_flag_flag, 0) AS unplan_surg_flag_flag,
    COALESCE(F_FLAGS.tee_flag_flag, 0) AS tee_flag_flag,
    COALESCE(F_FLAGS.eoai_flag_flag, 0) AS eoai_flag_flag,
    COALESCE(F_FLAGS.deep_inf_flag_flag, 0) AS deep_inf_flag_flag,
    COALESCE(F_FLAGS.stroke_flag_flag, 0) AS stroke_flag_flag,
    COALESCE(F_FLAGS.aki_flag_flag, 0) AS aki_flag_flag,
    COALESCE(F_FLAGS.dis_acgl_flag_flag, 0) AS dis_acgl_flag_flag,
    COALESCE(F_FLAGS.disch_death_flag_flag, 0) AS disch_death_flag_flag
FROM tmp.tmp_cvd_qctag_inp_avs_main K
INNER JOIN ods_win60.INPATIENT_ENCOUNTER a
    ON K.ENCOUNTER_ID = CAST(a.ENCOUNTER_ID AS VARCHAR(64))
LEFT JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_anchor avs_anchor
    ON K.ENCOUNTER_ID = avs_anchor.ENCOUNTER_ID
left join tmp.tmp_cvd_qctag_inp_avs_primary_diagnosis src_inp_patient_enc_diagnosis
    on K.ENCOUNTER_ID = CAST(src_inp_patient_enc_diagnosis.ENCOUNTER_ID AS VARCHAR(64))
LEFT JOIN tmp.tmp_cvd_qctag_inp_avs_avs_surgery_primary src_surgery
    ON K.ENCOUNTER_ID = src_surgery.ENCOUNTER_ID
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_PROVIDER_ATTRIBUTE P_PROVIDER_1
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
    ON CAST(src_surgery.DESIGNEDOPTCODE AS VARCHAR) = CAST(dict_surgery_no.SURG_OPERATION_ID AS VARCHAR)
LEFT JOIN TMP.TMP_HDW_CVD_QCTAG_INP_AVS_60_FLAG_CALIBER F_FLAGS
    ON F_FLAGS.ENCOUNTER_ID = K.ENCOUNTER_ID
   AND F_FLAGS.HOSP_SCOPE_SOID = K.HOSP_SCOPE_SOID
   AND F_FLAGS.SYS_SOID = K.SYS_SOID
;

DELETE FROM public.cvd_qctag_inp_avs TGT
USING TMP.TEMP_HDW_CVD_QCTAG_INP_AVS_60 SRC
WHERE TGT.ENCOUNTER_ID = SRC.ENCOUNTER_ID
  AND TGT.HOSP_SCOPE_SOID = SRC.HOSP_SCOPE_SOID
  AND TGT.SYS_SOID = SRC.SYS_SOID
;

INSERT INTO public.cvd_qctag_inp_avs (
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
    AVS_FLAG,
    UNPLAN_SURG_FLAG,
    TEE_FLAG,
    EOAI_FLAG,
    MV_24H_FLAG,
    DEEP_INF_FLAG,
    STROKE_FLAG,
    AKI_FLAG,
    DIS_ACGL_FLAG,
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
    SRC.AVS_FLAG,
    SRC.UNPLAN_SURG_FLAG,
    SRC.TEE_FLAG,
    SRC.EOAI_FLAG,
    SRC.MV_24H_FLAG,
    SRC.DEEP_INF_FLAG,
    SRC.STROKE_FLAG,
    SRC.AKI_FLAG,
    SRC.DIS_ACGL_FLAG,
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
    FROM TMP.TEMP_HDW_CVD_QCTAG_INP_AVS_60
    ORDER BY ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST, CREATED_AT DESC NULLS LAST
) SRC;

