-- ============================================================
-- NEU_QCTAG_INP_CAG 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_CAG
-- 源库: HDW source schema（使用 ods_win60）
-- 目标库: public
-- 规则: 按指定 Excel 的 ODS_SQL 对齐造影相关标签；ODS 变更按 lake_modified_at 增量捕获；flag 值域 98175=是、98176=否。
-- DSA_SCOMPL_FLAG 口径：脑血管造影术后发生严重并发症，取病案首页新发其他诊断（入院病情=无 64642）与术后病程、出院记录文本双源命中
--   严重并发症关键词集合：脑梗死、脑出血、蛛网膜下腔出血、颅内出血、颅内血肿、脑栓塞、脑血管痉挛、脑水肿、脑疝、
--   假性动脉瘤、动静脉瘘、腹膜后血肿、穿刺部位血肿、对比剂肾病、造影剂脑病、急性肾损伤、过敏性休克、心肌梗死、心搏骤停、肺栓塞、深静脉血栓
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_main
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    source_person_id NUMERIC(19, 0),
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_main
(
    source_encounter_id,
    source_hospital_soid,
    source_person_id,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h

LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    h.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.mahp_dmts_icd_operation ss
    ON h.mahp_dmts_id = ss.mahp_dmts_id
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ss.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_encounter ie
    ON h.encounter_id = ie.encounter_id
    AND h.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_record ir
    ON h.encounter_id = ir.encounter_id
    AND h.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inp_cli_order_item oi
    ON h.encounter_id = oi.encounter_id
    AND h.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inp_cli_order yz
    ON h.encounter_id = yz.encounter_id
    AND h.hospital_soid = yz.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    yz.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.medtech_report rpt
    ON h.encounter_id = rpt.encounter_id
    AND h.hospital_soid = rpt.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    rpt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.medtech_report rpt
    ON h.encounter_id = rpt.encounter_id
    AND h.hospital_soid = rpt.hospital_soid
INNER JOIN ods_win60.medtech_ris_report_result rr
    ON rpt.medtech_rpt_id = rr.medtech_rpt_id
    AND rpt.hospital_soid = rr.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    rr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON h.encounter_id = bill.encounter_id
    AND h.hospital_soid = bill.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_emr_set emr_set
    ON h.encounter_id = emr_set.encounter_id
    AND h.hospital_soid = emr_set.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    emr_set.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    h.encounter_id AS source_encounter_id,
    h.hospital_soid AS source_hospital_soid,
    h.person_id AS source_person_id,
    CAST(h.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.mahp_dmts_main h
INNER JOIN ods_win60.inpatient_emr_content emr_content
    ON h.encounter_id = emr_content.encounter_id
    AND h.hospital_soid = emr_content.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(h.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(h.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    emr_content.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_main_key
ON tmp.tmp_neu_qctag_inp_cag_main
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_01_base
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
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
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    DISCHARGE_TYPE_CODE varchar(64),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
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

INSERT INTO tmp.tmp_neu_qctag_inp_cag_01_base
(
    source_encounter_id,
    source_hospital_soid,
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    DISCHARGE_TYPE_CODE,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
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
    m.source_encounter_id,
    m.source_hospital_soid,
    m.ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(h.person_id, ir.person_id, ie.person_id, m.source_person_id) AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(h.full_name, ir.full_name, ie.full_name, m.ENCOUNTER_ID) AS VARCHAR) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS DATE) AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(h.modified_at, h.created_at, h.discharged_date, h.admitted_date, h.lake_modified_at) AS RECORD_AT,
    CAST(h.discharged_dept_id AS VARCHAR) AS DEPT_ID,
    CAST(h.discharged_dept_no AS VARCHAR) AS DEPT_NO,
    CAST(h.discharged_dept_name AS VARCHAR) AS DEPT_NAME,
    h.admitted_date AS ADMIT_AT,
    h.discharged_date AS DISCHARGE_AT,
    CAST(h.discharge_type_code AS VARCHAR) AS DISCHARGE_TYPE_CODE,
    CAST(h.patient_inpat_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(h.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(h.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(h.is_del, 0) AS smallint) AS IS_DEL,
    COALESCE(h.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(h.modified_at, clock_timestamp()) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(h.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
    ON m.source_encounter_id = h.encounter_id
    AND m.source_hospital_soid = h.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON m.source_encounter_id = ir.encounter_id
    AND m.source_hospital_soid = ir.hospital_soid
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
    COALESCE(h.is_del, 0) = 0
    AND h.mahp_status = 958566
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_01_base_key
ON tmp.tmp_neu_qctag_inp_cag_01_base
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_02_surg;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_02_surg
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURG_TYPE_CODE varchar(64),
    SURG_TYPE_NO varchar(64),
    SURG_TYPE_NAME varchar(128),
    PUNCTURE_SITE varchar(128),
    has_dsa integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_02_surg
(
    source_encounter_id,
    source_hospital_soid,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURG_TYPE_CODE,
    SURG_TYPE_NO,
    SURG_TYPE_NAME,
    PUNCTURE_SITE,
    has_dsa
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(ss.operation_start_at) AS SURG_START_AT,
    MIN(ss.operation_end_at) AS SURG_END_AT,
    (ARRAY_AGG(CAST(ss.operation_code AS VARCHAR) ORDER BY ss.operation_start_at NULLS LAST, ss.seq_no))[1] AS SURG_OPRT_CODE,
    (ARRAY_AGG(ss.operation_no ORDER BY ss.operation_start_at NULLS LAST, ss.seq_no))[1] AS SURG_OPRT_NO,
    (ARRAY_AGG(ss.operation_name ORDER BY ss.operation_start_at NULLS LAST, ss.seq_no))[1] AS SURG_OPRT_NAME,
    (ARRAY_AGG(CAST(ss.operation_grade_code AS VARCHAR) ORDER BY ss.operation_start_at NULLS LAST, ss.seq_no))[1] AS SURG_TYPE_CODE,
    (ARRAY_AGG(ss.operation_grade_no ORDER BY ss.operation_start_at NULLS LAST, ss.seq_no))[1] AS SURG_TYPE_NO,
    (ARRAY_AGG(ss.operation_grade_name ORDER BY ss.operation_start_at NULLS LAST, ss.seq_no))[1] AS SURG_TYPE_NAME,
    MAX(SUBSTRING(COALESCE(ss.operation_name, ss.doctor_operation_desc, '') FROM '(桡动脉|股动脉|肱动脉|颈动脉)')) AS PUNCTURE_SITE,
    1 AS has_dsa
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
    ON m.source_encounter_id = h.encounter_id
    AND m.source_hospital_soid = h.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation ss
    ON h.mahp_dmts_id = ss.mahp_dmts_id
WHERE
    COALESCE(h.is_del, 0) = 0
    AND h.mahp_status = 958566
    AND COALESCE(ss.is_del, 0) = 0
    AND ss.operation_no LIKE '88.41%'
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_02_surg_key
ON tmp.tmp_neu_qctag_inp_cag_02_surg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_03_preimg;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_03_preimg
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_preimg integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_03_preimg
(
    source_encounter_id,
    source_hospital_soid,
    has_preimg
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(
        CASE
            WHEN EXISTS
            (
                SELECT 1
                FROM ods_win60.inp_cli_order_item yzx
                INNER JOIN ods_win60.inp_cli_order yz
                    ON yz.cli_order_id = yzx.cli_order_id
                    AND yz.hospital_soid = yzx.hospital_soid
                INNER JOIN ods_win60.medtech_report rpt
                    ON rpt.ext_medtech_rpt_assoc_no = yz.cli_order_requisition_no
                    AND rpt.encounter_id = yz.encounter_id
                    AND rpt.hospital_soid = yz.hospital_soid
                WHERE
                    yzx.encounter_id = m.source_encounter_id
                    AND yzx.hospital_soid = m.source_hospital_soid
                    AND yzx.is_del = 0
                    AND yzx.order_item_content ~ '(颈.*(血管|动脉).*(超声|彩超|多普勒)|(颈|头|颅|脑).*(CTA|CTV|CT.*血管)|(颈|头|颅|脑).*(MRA|MRV|CE.*MRA|磁共振.*血管|核磁.*血管)|TCD|经颅多普勒|脑血流图)'
                    AND yz.is_del = 0
                    AND COALESCE(yz.cli_order_status, 0) <> 98440
                    AND rpt.medtech_rpt_status IN (436610, 867698)
                    AND rpt.is_del = 0
                    AND rpt.release_at <= ss.operation_start_at
            )
            THEN 1
            ELSE 0
        END
    ) AS has_preimg
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
    ON m.source_encounter_id = h.encounter_id
    AND m.source_hospital_soid = h.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_operation ss
    ON h.mahp_dmts_id = ss.mahp_dmts_id
WHERE
    ss.operation_no LIKE '88.41%'
    AND COALESCE(h.is_del, 0) = 0
    AND h.mahp_status = 958566
    AND COALESCE(ss.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_03_preimg_key
ON tmp.tmp_neu_qctag_inp_cag_03_preimg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_04_contrast;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_04_contrast
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_niocm integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_04_contrast
(
    source_encounter_id,
    source_hospital_soid,
    has_niocm
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(
        CASE
            WHEN COALESCE(bill.billing_resource_name, '') ~ '(碘普罗胺|碘海醇|碘帕醇|碘佛醇|碘比醇|碘美普尔|碘克沙醇)'
            THEN 1
            ELSE 0
        END
    ) AS has_niocm
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON m.source_encounter_id = bill.encounter_id
    AND m.source_hospital_soid = bill.hospital_soid
WHERE
    COALESCE(bill.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_04_contrast_key
ON tmp.tmp_neu_qctag_inp_cag_04_contrast
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_05_report;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_05_report
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    ANGIO_PHASE_DESC varchar(512),
    has_phase integer,
    has_positive integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_05_report
(
    source_encounter_id,
    source_hospital_soid,
    ANGIO_PHASE_DESC,
    has_phase,
    has_positive
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    CAST(LEFT(MAX(rr.exam_findings), 512) AS VARCHAR(512)) AS ANGIO_PHASE_DESC,
    MAX(
        CASE
            WHEN COALESCE(rr.exam_findings, '') ~ '动脉期、毛细血管期、静脉期(及|、)静脉窦期(依次|均)显影'
            THEN 1
            ELSE 0
        END
    ) AS has_phase,
    MAX(
        CASE
            WHEN COALESCE(rr.exam_findings, '') ~ '(动脉瘤|狭窄|闭塞|畸形|瘘|烟雾|痉挛|扩张|突起|增粗|迂曲|毛糙|串珠样|异常血管|血管团|血管网|血栓|栓塞|提前显影|早显|显影中断|未显影|显影减少|异常染色|肿瘤染色|充盈缺损|外溢|侧支循环|盗血)'
            THEN 1
            ELSE 0
        END
    ) AS has_positive
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.medtech_report rpt
    ON m.source_encounter_id = rpt.encounter_id
    AND m.source_hospital_soid = rpt.hospital_soid
INNER JOIN ods_win60.medtech_ris_report_result rr
    ON rpt.medtech_rpt_id = rr.medtech_rpt_id
    AND rpt.hospital_soid = rr.hospital_soid
WHERE
    rpt.medtech_rpt_status IN (436610, 867698)
    AND rpt.is_del = 0
    AND rr.is_del = 0
    AND EXISTS
    (
        SELECT 1
        FROM ods_win60.inp_cli_order_item yzx
        INNER JOIN ods_win60.inp_cli_order yz
            ON yz.cli_order_id = yzx.cli_order_id
            AND yz.hospital_soid = yzx.hospital_soid
        WHERE
            yz.cli_order_requisition_no = rpt.ext_medtech_rpt_assoc_no
            AND yzx.encounter_id = m.source_encounter_id
            AND yzx.hospital_soid = m.source_hospital_soid
            AND yzx.is_del = 0
            AND yzx.order_item_content ~ '(血管|静脉|动脉)'
            AND yzx.order_item_content ~ '(血管成像|血管造影|CTA|MRA|DSA)'
            AND yz.is_del = 0
            AND COALESCE(yz.cli_order_status, 0) <> 98440
    )
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_05_report_key
ON tmp.tmp_neu_qctag_inp_cag_05_report
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_06_pcompl;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_06_pcompl
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_pcompl integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_06_pcompl
(
    source_encounter_id,
    source_hospital_soid,
    has_pcompl
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(
        CASE
            WHEN COALESCE(emr_content.inp_emr_content_plain_text, '') ~ '(穿刺部位血肿|假性动脉瘤|穿刺动脉的夹层|痉挛|狭窄或闭塞|动静脉瘘|腹膜后血肿|血管迷走神经反射)'
            THEN 1
            ELSE 0
        END
    ) AS has_pcompl
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.inpatient_emr_set emr_set
    ON m.source_encounter_id = emr_set.encounter_id
    AND m.source_hospital_soid = emr_set.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content emr_content
    ON emr_set.inp_emr_set_id = emr_content.inp_emr_set_id
    AND emr_set.hospital_soid = emr_content.hospital_soid
WHERE
    emr_set.inp_emr_set_title ~ '(术后.*病程|出院记录)'
    AND COALESCE(emr_set.is_del, 0) = 0
    AND COALESCE(emr_content.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_06_pcompl_key
ON tmp.tmp_neu_qctag_inp_cag_06_pcompl
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_07_scompl_dx;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_07_scompl_dx
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_scompl_dx integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_07_scompl_dx
(
    source_encounter_id,
    source_hospital_soid,
    has_scompl_dx
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(
        CASE
            WHEN COALESCE(idg.admission_condition_code, 0) = 64642
                AND (
                    COALESCE(idg.diagnosis_name, '') ~ '(脑梗死|脑出血|蛛网膜下腔出血|颅内出血|颅内血肿|硬膜下血肿|硬膜外血肿|脑栓塞|脑血管痉挛|脑水肿|脑疝|假性动脉瘤|动静脉瘘|腹膜后血肿|穿刺部位血肿|对比剂肾病|造影剂脑病|急性肾损伤|过敏性休克|心肌梗死|心搏骤停|肺栓塞|深静脉血栓)'
                    OR COALESCE(idg.diagnosis_no, '') ~ '^(I63|I61|I60|I62|I21|I26|I80|G93|G91|N17|S06)'
                )
            THEN 1
            ELSE 0
        END
    ) AS has_scompl_dx
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.mahp_dmts_main h
    ON m.source_encounter_id = h.encounter_id
    AND m.source_hospital_soid = h.hospital_soid
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
    ON h.mahp_dmts_id = idg.mahp_dmts_id
    AND h.hospital_soid = idg.hospital_soid
WHERE
    COALESCE(h.is_del, 0) = 0
    AND h.mahp_status = 958566
    AND COALESCE(idg.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_07_scompl_dx_key
ON tmp.tmp_neu_qctag_inp_cag_07_scompl_dx
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_08_scompl_emr;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_08_scompl_emr
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    has_scompl_emr integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cag_08_scompl_emr
(
    source_encounter_id,
    source_hospital_soid,
    has_scompl_emr
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(
        CASE
            WHEN COALESCE(emr_content.inp_emr_content_plain_text, '') ~ '(脑梗死|脑出血|蛛网膜下腔出血|颅内出血|颅内血肿|硬膜下血肿|硬膜外血肿|脑栓塞|脑血管痉挛|脑水肿|脑疝|假性动脉瘤|动静脉瘘|腹膜后血肿|穿刺部位血肿|对比剂肾病|造影剂脑病|急性肾损伤|过敏性休克|心肌梗死|心搏骤停|肺栓塞|深静脉血栓)'
                AND (
                    COALESCE(emr_content.inp_emr_content_plain_text, '') ~ '(术后|造影后|DSA后|介入后|操作后)'
                    OR COALESCE(emr_content.inp_emr_content_plain_text, '') ~ '并发症'
                )
                AND COALESCE(emr_content.inp_emr_content_plain_text, '') !~ '(否认|未出现|未发生|无|待排|可能)([^。；]{0,20})(脑梗死|脑出血|颅内出血|脑栓塞|心肌梗死|肺栓塞|深静脉血栓)'
            THEN 1
            ELSE 0
        END
    ) AS has_scompl_emr
FROM tmp.tmp_neu_qctag_inp_cag_main m
INNER JOIN ods_win60.inpatient_emr_set emr_set
    ON m.source_encounter_id = emr_set.encounter_id
    AND m.source_hospital_soid = emr_set.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content emr_content
    ON emr_set.inp_emr_set_id = emr_content.inp_emr_set_id
    AND emr_set.hospital_soid = emr_content.hospital_soid
WHERE
    emr_set.inp_emr_set_title ~ '(术后.*病程|出院记录)'
    AND COALESCE(emr_set.is_del, 0) = 0
    AND COALESCE(emr_content.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_cag_08_scompl_emr_key
ON tmp.tmp_neu_qctag_inp_cag_08_scompl_emr
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cag_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_cag_99_final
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
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT timestamp,
    DISCHARGE_AT timestamp,
    SURG_START_AT timestamp,
    SURG_END_AT timestamp,
    SURG_OPRT_CODE varchar(64),
    SURG_OPRT_NO varchar(128),
    SURG_OPRT_NAME varchar(256),
    SURG_TYPE_CODE varchar(64),
    SURG_TYPE_NO varchar(64),
    SURG_TYPE_NAME varchar(128),
    DSA_FLAG varchar(8),
    DSA_PREIMG_FLAG varchar(8),
    CONTRAST_AGENT_TYPE_NO varchar(64),
    CONTRAST_AGENT_TYPE_NAME varchar(128),
    PUNCTURE_SITE varchar(128),
    ANGIO_PHASE_DESC varchar(512),
    DSA_NIOCM_FLAG varchar(8),
    DSA_PHASE_FLAG varchar(8),
    DSA_POS_FLAG varchar(8),
    DSA_SCOMPL_FLAG varchar(8),
    DSA_PCOMPL_FLAG varchar(8),
    DSA_DTH_FLAG varchar(8),
    DEATH_AT timestamp,
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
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

INSERT INTO tmp.tmp_neu_qctag_inp_cag_99_final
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    SURG_START_AT,
    SURG_END_AT,
    SURG_OPRT_CODE,
    SURG_OPRT_NO,
    SURG_OPRT_NAME,
    SURG_TYPE_CODE,
    SURG_TYPE_NO,
    SURG_TYPE_NAME,
    DSA_FLAG,
    DSA_PREIMG_FLAG,
    CONTRAST_AGENT_TYPE_NO,
    CONTRAST_AGENT_TYPE_NAME,
    PUNCTURE_SITE,
    ANGIO_PHASE_DESC,
    DSA_NIOCM_FLAG,
    DSA_PHASE_FLAG,
    DSA_POS_FLAG,
    DSA_SCOMPL_FLAG,
    DSA_PCOMPL_FLAG,
    DSA_DTH_FLAG,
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
    SYS_DATA_SOURCE,
    IS_SYNC,
    LOCAL_CREATED_AT,
    LOCAL_MODIFIED_AT,
    SOURCE_TABLE_CREATED_AT,
    LOCAL_TABLE_CREATED_AT
)
SELECT
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    b.PERSON_ID AS PERSON_ID,
    b.FULL_NAME AS FULL_NAME,
    b.BIRTH_DATE AS BIRTH_DATE,
    b.GENDER_CODE AS GENDER_CODE,
    b.GENDER_NO AS GENDER_NO,
    b.GENDER_NAME AS GENDER_NAME,
    b.RECORD_AT AS RECORD_AT,
    b.DEPT_ID AS DEPT_ID,
    b.DEPT_NO AS DEPT_NO,
    b.DEPT_NAME AS DEPT_NAME,
    b.ADMIT_AT AS ADMIT_AT,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    surg.SURG_START_AT AS SURG_START_AT,
    surg.SURG_END_AT AS SURG_END_AT,
    surg.SURG_OPRT_CODE AS SURG_OPRT_CODE,
    surg.SURG_OPRT_NO AS SURG_OPRT_NO,
    surg.SURG_OPRT_NAME AS SURG_OPRT_NAME,
    surg.SURG_TYPE_CODE AS SURG_TYPE_CODE,
    surg.SURG_TYPE_NO AS SURG_TYPE_NO,
    surg.SURG_TYPE_NAME AS SURG_TYPE_NAME,
    CASE WHEN COALESCE(surg.has_dsa, 0) = 1 THEN '98175' ELSE '98176' END AS DSA_FLAG,
    CASE WHEN COALESCE(pre.has_preimg, 0) = 1 THEN '98175' ELSE '98176' END AS DSA_PREIMG_FLAG,
    CASE WHEN COALESCE(contrast.has_niocm, 0) = 1 THEN 'NIOCM' END AS CONTRAST_AGENT_TYPE_NO,
    CASE WHEN COALESCE(contrast.has_niocm, 0) = 1 THEN '非离子型碘造影剂' END AS CONTRAST_AGENT_TYPE_NAME,
    surg.PUNCTURE_SITE AS PUNCTURE_SITE,
    rpt.ANGIO_PHASE_DESC AS ANGIO_PHASE_DESC,
    CASE WHEN COALESCE(contrast.has_niocm, 0) = 1 THEN '98175' ELSE '98176' END AS DSA_NIOCM_FLAG,
    CASE WHEN COALESCE(rpt.has_phase, 0) = 1 THEN '98175' ELSE '98176' END AS DSA_PHASE_FLAG,
    CASE WHEN COALESCE(rpt.has_positive, 0) = 1 THEN '98175' ELSE '98176' END AS DSA_POS_FLAG,
    CASE WHEN COALESCE(sdx.has_scompl_dx, 0) = 1 OR COALESCE(semr.has_scompl_emr, 0) = 1 THEN '98175' ELSE '98176' END AS DSA_SCOMPL_FLAG,
    CASE WHEN COALESCE(pcompl.has_pcompl, 0) = 1 THEN '98175' ELSE '98176' END AS DSA_PCOMPL_FLAG,
    CASE WHEN b.DISCHARGE_TYPE_CODE = '136924' THEN '98175' ELSE '98176' END AS DSA_DTH_FLAG,
    CASE WHEN b.DISCHARGE_TYPE_CODE = '136924' THEN b.DISCHARGE_AT END AS DEATH_AT,
    b.CURRENT_STATUS AS CURRENT_STATUS,
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID AS HOSPITAL_SOID,
    b.SYS_SOID AS SYS_SOID,
    b.IS_DEL AS IS_DEL,
    b.CREATED_AT AS CREATED_AT,
    b.MODIFIED_AT AS MODIFIED_AT,
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    b.IS_SYNC AS IS_SYNC,
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_neu_qctag_inp_cag_01_base b
INNER JOIN tmp.tmp_neu_qctag_inp_cag_02_surg surg
    ON b.source_encounter_id = surg.source_encounter_id
    AND b.source_hospital_soid = surg.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_03_preimg pre
    ON b.source_encounter_id = pre.source_encounter_id
    AND b.source_hospital_soid = pre.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_04_contrast contrast
    ON b.source_encounter_id = contrast.source_encounter_id
    AND b.source_hospital_soid = contrast.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_05_report rpt
    ON b.source_encounter_id = rpt.source_encounter_id
    AND b.source_hospital_soid = rpt.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_06_pcompl pcompl
    ON b.source_encounter_id = pcompl.source_encounter_id
    AND b.source_hospital_soid = pcompl.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_07_scompl_dx sdx
    ON b.source_encounter_id = sdx.source_encounter_id
    AND b.source_hospital_soid = sdx.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cag_08_scompl_emr semr
    ON b.source_encounter_id = semr.source_encounter_id
    AND b.source_hospital_soid = semr.source_hospital_soid
WHERE
    COALESCE(surg.has_dsa, 0) = 1
;

DELETE FROM public.NEU_QCTAG_INP_CAG t
USING tmp.tmp_neu_qctag_inp_cag_main m
WHERE
    t.ENCOUNTER_ID = m.ENCOUNTER_ID
    AND t.SYS_SOID = m.SYS_SOID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
;

INSERT INTO public.NEU_QCTAG_INP_CAG
(
-- 就诊ID
    ENCOUNTER_ID,
-- 就诊类型代码
    ENCOUNTER_TYPE_CODE,
-- 就诊类型编号
    ENCOUNTER_TYPE_NO,
-- 就诊类型名称
    ENCOUNTER_TYPE_NAME,
-- 患者ID
    PERSON_ID,
-- 患者姓名
    FULL_NAME,
-- 出生日期
    BIRTH_DATE,
-- 性别代码
    GENDER_CODE,
-- 性别编号
    GENDER_NO,
-- 性别名称
    GENDER_NAME,
-- 记录时间
    RECORD_AT,
-- 科室ID
    DEPT_ID,
-- 科室编号
    DEPT_NO,
-- 科室名称
    DEPT_NAME,
-- 入院时间
    ADMIT_AT,
-- 出院时间
    DISCHARGE_AT,
-- 手术开始时间
    SURG_START_AT,
-- 手术结束时间
    SURG_END_AT,
-- 手术操作代码
    SURG_OPRT_CODE,
-- 手术操作编号
    SURG_OPRT_NO,
-- 手术操作名称
    SURG_OPRT_NAME,
-- 手术类型代码
    SURG_TYPE_CODE,
-- 手术类型编号
    SURG_TYPE_NO,
-- 手术类型名称
    SURG_TYPE_NAME,
-- 脑血管造影术标志，术语值域：是=98175，否=98176
    DSA_FLAG,
-- 脑血管造影术+术前无创影像评估标志，术语值域：是=98175，否=98176
    DSA_PREIMG_FLAG,
-- 造影剂类型编号
    CONTRAST_AGENT_TYPE_NO,
-- 造影剂类型名称
    CONTRAST_AGENT_TYPE_NAME,
-- 穿刺部位
    PUNCTURE_SITE,
-- 造影期相描述
    ANGIO_PHASE_DESC,
-- 脑血管造影术+非离子型对比剂标志，术语值域：是=98175，否=98176
    DSA_NIOCM_FLAG,
-- 脑血管造影术+造影时相完整标志，术语值域：是=98175，否=98176
    DSA_PHASE_FLAG,
-- 脑血管造影术+造影阳性标志，术语值域：是=98175，否=98176
    DSA_POS_FLAG,
-- 严重并发症标志，按用户要求因 ODS_SQL 缺失暂置 NULL
    DSA_SCOMPL_FLAG,
-- 脑血管造影术+穿刺点并发症标志，术语值域：是=98175，否=98176
    DSA_PCOMPL_FLAG,
-- 脑血管造影术后住院期间死亡标志，术语值域：是=98175，否=98176
    DSA_DTH_FLAG,
-- 死亡时间
    DEATH_AT,
-- 当前状态
    CURRENT_STATUS,
-- 院区ID
    HOSPITAL_AREA_ID,
-- 院区编号
    HOSPITAL_AREA_NO,
-- 医院范围SOID
    HOSP_SCOPE_SOID,
-- 医院SOID
    HOSPITAL_SOID,
-- 系统SOID
    SYS_SOID,
-- 删除标志
    IS_DEL,
-- 创建时间
    CREATED_AT,
-- 修改时间
    MODIFIED_AT,
-- 系统数据来源
    SYS_DATA_SOURCE,
-- 同步标志
    IS_SYNC,
-- 本地创建时间
    LOCAL_CREATED_AT,
-- 本地修改时间
    LOCAL_MODIFIED_AT,
-- 源表修改时间
    SOURCE_TABLE_CREATED_AT,
-- 本地表创建时间
    LOCAL_TABLE_CREATED_AT
)
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编号
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.RECORD_AT AS RECORD_AT, -- 记录时间
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.SURG_START_AT AS SURG_START_AT, -- 手术开始时间
    f.SURG_END_AT AS SURG_END_AT, -- 手术结束时间
    f.SURG_OPRT_CODE AS SURG_OPRT_CODE, -- 手术操作代码
    f.SURG_OPRT_NO AS SURG_OPRT_NO, -- 手术操作编号
    f.SURG_OPRT_NAME AS SURG_OPRT_NAME, -- 手术操作名称
    f.SURG_TYPE_CODE AS SURG_TYPE_CODE, -- 手术类型代码
    f.SURG_TYPE_NO AS SURG_TYPE_NO, -- 手术类型编号
    f.SURG_TYPE_NAME AS SURG_TYPE_NAME, -- 手术类型名称
    f.DSA_FLAG AS DSA_FLAG, -- 脑血管造影术标志，术语值域：是=98175，否=98176
    f.DSA_PREIMG_FLAG AS DSA_PREIMG_FLAG, -- 脑血管造影术+术前无创影像评估标志，术语值域：是=98175，否=98176
    f.CONTRAST_AGENT_TYPE_NO AS CONTRAST_AGENT_TYPE_NO, -- 造影剂类型编号
    f.CONTRAST_AGENT_TYPE_NAME AS CONTRAST_AGENT_TYPE_NAME, -- 造影剂类型名称
    f.PUNCTURE_SITE AS PUNCTURE_SITE, -- 穿刺部位
    f.ANGIO_PHASE_DESC AS ANGIO_PHASE_DESC, -- 造影期相描述
    f.DSA_NIOCM_FLAG AS DSA_NIOCM_FLAG, -- 脑血管造影术+非离子型对比剂标志，术语值域：是=98175，否=98176
    f.DSA_PHASE_FLAG AS DSA_PHASE_FLAG, -- 脑血管造影术+造影时相完整标志，术语值域：是=98175，否=98176
    f.DSA_POS_FLAG AS DSA_POS_FLAG, -- 脑血管造影术+造影阳性标志，术语值域：是=98175，否=98176
    f.DSA_SCOMPL_FLAG AS DSA_SCOMPL_FLAG, -- 脑血管造影术严重并发症标志，取新发其他诊断与术后病程文本双源命中，98175=是，98176=否
    f.DSA_PCOMPL_FLAG AS DSA_PCOMPL_FLAG, -- 脑血管造影术+穿刺点并发症标志，术语值域：是=98175，否=98176
    f.DSA_DTH_FLAG AS DSA_DTH_FLAG, -- 脑血管造影术后住院期间死亡标志，术语值域：是=98175，否=98176
    f.DEATH_AT AS DEATH_AT, -- 死亡时间
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表修改时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_neu_qctag_inp_cag_99_final f
;
