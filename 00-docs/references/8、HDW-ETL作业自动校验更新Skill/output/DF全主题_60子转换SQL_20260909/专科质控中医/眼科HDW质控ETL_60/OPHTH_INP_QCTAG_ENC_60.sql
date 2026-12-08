/*
 * OPHTH_INP_QCTAG_ENC - target: public.ophth_inp_qctag_enc
 * sources: ods_win60.inpatient_encounter, inpat_discharge, organization,
 *          inpat_transfer, inp_cli_order, inp_cli_order_item,
 *          inpatient_bill_detail, inpatient_emr_content,
 *          inp_patient_enc_diagnosis
 * flags: 98175/98176 format
 * 说明：眼科住院就诊事实表。眼部肿瘤→C69诊断码匹配；TNM→病历文本TNM分期匹配；
 *       手术→医嘱含"手术"；非计划再手术→病历文本关键词匹配。
 */

-- ============================================================
-- 00_main：主临时表，捕获增量
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_main;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_main
(
    ENCOUNTER_ID      VARCHAR(64),
    HOSP_SCOPE_SOID   VARCHAR(64),
    HOSPITAL_SOID     VARCHAR(64),
    SYS_SOID          VARCHAR(64)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id                 AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1')           AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60'                                          AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN ods_win60.inpat_discharge dis
    ON ie.encounter_id = dis.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR dis.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION

SELECT DISTINCT
    CAST(ie.encounter_id                 AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1')           AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60'                                          AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpat_transfer tr
    ON ie.encounter_id = tr.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    tr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION

SELECT DISTINCT
    CAST(ie.encounter_id                 AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1')           AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60'                                          AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
    ON ie.encounter_id = o.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION

SELECT DISTINCT
    CAST(ie.encounter_id                 AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1')           AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60'                                          AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION

SELECT DISTINCT
    CAST(ie.encounter_id                 AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1')           AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60'                                          AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_bill_detail bd
    ON ie.encounter_id = bd.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    bd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION

SELECT DISTINCT
    CAST(ie.encounter_id                 AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1')           AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60'                                          AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content sec
    ON ie.encounter_id = sec.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}

UNION

SELECT DISTINCT
    CAST(ie.encounter_id                 AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1')           AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60'                                          AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_ophth_inp_qctag_enc_main_key
ON tmp.tmp_ophth_inp_qctag_enc_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

-- ============================================================
-- 01_base：患者基础信息 + 住院天数 + DEATH_FLAG + OPH_DEPT_FLAG
--          通过 public.value_set 维度表关联填充维度字段
--          IRREV_DISCH_FLAG 通过 discharge_vs 直接计算
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_01_base;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_01_base
(
    ENCOUNTER_ID           VARCHAR(64),
    ENCOUNTER_TYPE_CODE    VARCHAR(64),
    ENCOUNTER_TYPE_NO      VARCHAR(64),
    ENCOUNTER_TYPE_NAME    VARCHAR(128),
    PERSON_ID              VARCHAR(64),
    FULL_NAME              VARCHAR(128),
    BIRTH_DATE             DATE,
    GENDER_CODE            VARCHAR(64),
    GENDER_NO              VARCHAR(64),
    GENDER_NAME            VARCHAR(128),
    DEPT_ID                VARCHAR(64),
    DEPT_NO                VARCHAR(32),
    DEPT_NAME              VARCHAR(64),
    ADMIT_AT               TIMESTAMP,
    DISCHARGE_AT           TIMESTAMP,
    CURRENT_STATUS         VARCHAR(64),
    INP_DAY_COUNT          NUMERIC(9,2),
    OPH_DEPT_FLAG          INT,           -- 眼科科室标志：1=是
    DEATH_FLAG             INT,           -- 死亡标志：1=死亡
    DEATH_AT               TIMESTAMP,     -- 死亡时间
    IRREV_DISCH_FLAG       VARCHAR(8),    -- 非医嘱离院标志：98175/98176
    HOSPITAL_AREA_ID       VARCHAR(64),
    HOSPITAL_AREA_NO       VARCHAR(64),
    HOSP_SCOPE_SOID        VARCHAR(64),
    HOSPITAL_SOID          VARCHAR(64),
    SYS_SOID               VARCHAR(64),
    IS_DEL                 SMALLINT,
    CREATED_AT             TIMESTAMP,
    MODIFIED_AT            TIMESTAMP,
    SYS_DATA_SOURCE        VARCHAR(32),
    IS_SYNC                VARCHAR(8),
    LOCAL_CREATED_AT       TIMESTAMP,
    LOCAL_MODIFIED_AT      TIMESTAMP,
    SOURCE_TABLE_CREATED_AT VARCHAR(64),
    LOCAL_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_01_base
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    CURRENT_STATUS,
    INP_DAY_COUNT,
    OPH_DEPT_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    IRREV_DISCH_FLAG,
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
    m.ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR)                                  AS ENCOUNTER_TYPE_CODE,
    encounter_type_vs.value_no                                               AS ENCOUNTER_TYPE_NO,
    encounter_type_vs.value_desc                                             AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id            AS VARCHAR)                                 AS PERSON_ID,
    CAST(ie.full_name            AS VARCHAR)                                 AS FULL_NAME,
    ie.birth_date                                                           AS BIRTH_DATE,
    CAST(ie.gender_code          AS VARCHAR)                                 AS GENDER_CODE,
    gender_vs.value_no                                                       AS GENDER_NO,
    gender_vs.value_desc                                                     AS GENDER_NAME,
    CAST(COALESCE(dis.discharge_dept_id, ie.current_dept_id) AS VARCHAR)     AS DEPT_ID,
    CAST(dept.org_no             AS VARCHAR)                                 AS DEPT_NO,
    CAST(dept.org_name           AS VARCHAR)                                 AS DEPT_NAME,
    ie.first_admitted_to_ward_at                                            AS ADMIT_AT,
    ie.discharged_from_hospital_at                                          AS DISCHARGE_AT,
    status_vs.value_desc                                                     AS CURRENT_STATUS,
    -- INP_DAY_COUNT: 住院天数
    CASE
        WHEN ie.first_admitted_to_ward_at IS NOT NULL
         AND ie.discharged_from_hospital_at IS NOT NULL
        THEN EXTRACT(EPOCH FROM (ie.discharged_from_hospital_at - ie.first_admitted_to_ward_at)) / 86400.0
    END                                                                     AS INP_DAY_COUNT,
    -- OPH_DEPT_FLAG: 1=眼科科室
    CASE
        WHEN CAST(dept.org_name AS VARCHAR) LIKE '%眼科%' THEN 1
        ELSE 0
    END                                                                     AS OPH_DEPT_FLAG,
    -- DEATH_FLAG: 1=死亡出院
    CASE
        WHEN CAST(ie.discharge_outcome_code AS VARCHAR) IN ('5', '死亡') THEN 1
        ELSE 0
    END                                                                     AS DEATH_FLAG,
    -- DEATH_AT: 死亡时间
    CASE
        WHEN CAST(ie.discharge_outcome_code AS VARCHAR) IN ('5', '死亡')
        THEN ie.discharged_from_hospital_at
    END                                                                     AS DEATH_AT,
    -- IRREV_DISCH_FLAG: 非医嘱离院/自动出院/死亡
    CASE
        WHEN discharge_vs.value_desc LIKE '%非医嘱%'
          OR discharge_vs.value_desc LIKE '%自动出院%'
          OR discharge_vs.value_desc LIKE '%死亡%'
        THEN '98175'
        ELSE '98176'
    END                                                                     AS IRREV_DISCH_FLAG,
    CAST(ie.source_hospital_area_id       AS VARCHAR)                        AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id       AS VARCHAR)                        AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(ie.lake_del_flag, 0)    AS SMALLINT)                       AS IS_DEL,
    ie.lake_modified_at                                                      AS CREATED_AT,
    COALESCE(ie.modified_at, ie.lake_modified_at)                            AS MODIFIED_AT,
    'WIN60'                                                                  AS SYS_DATA_SOURCE,
    '0'                                                                      AS IS_SYNC,
    clock_timestamp()                                                        AS LOCAL_CREATED_AT,
    clock_timestamp()                                                        AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS VARCHAR)                                     AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp()   AS VARCHAR)                                     AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ophth_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inpat_discharge dis
    ON ie.encounter_id = dis.encounter_id
   AND COALESCE(dis.is_del, 0) = 0
LEFT JOIN ods_win60.organization dept
    ON dept.org_id = COALESCE(dis.discharge_dept_id, ie.current_dept_id)
   AND dept.hospital_soid = ie.hospital_soid
   AND COALESCE(dept.lake_del_flag, 0) = 0
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set discharge_vs
    ON CAST(ie.discharge_outcome_code AS VARCHAR) = discharge_vs.value_id
LEFT JOIN public.value_set status_vs
    ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE dept.org_name ILIKE '%眼科%'
;

CREATE INDEX idx_tmp_ophth_inp_qctag_enc_01_key
ON tmp.tmp_ophth_inp_qctag_enc_01_base (ENCOUNTER_ID);

-- ============================================================
-- 02_transfer：首次转科时间 + 入院48h转科标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_02_transfer;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_02_transfer
(
    ENCOUNTER_ID          VARCHAR(64),
    FIRST_TRANS_AT        TIMESTAMP,
    INP_48H_TRANS_FLAG    VARCHAR(8)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_02_transfer
(
    ENCOUNTER_ID,
    FIRST_TRANS_AT,
    INP_48H_TRANS_FLAG
)
SELECT
    m.ENCOUNTER_ID                                                             AS ENCOUNTER_ID,
    MIN(tr.inpat_transfer_at)                                                  AS FIRST_TRANS_AT,
    CASE
        WHEN MIN(tr.inpat_transfer_at) IS NOT NULL
         AND MIN(tr.inpat_transfer_at) <= MIN(ie.first_admitted_to_ward_at) + INTERVAL '48 hours'
        THEN '98175'
        ELSE '98176'
    END                                                                        AS INP_48H_TRANS_FLAG
FROM tmp.tmp_ophth_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inpat_transfer tr
    ON ie.encounter_id = tr.encounter_id
   AND tr.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

-- ============================================================
-- 03_order：首次检查/治疗医嘱时间 + 入院8h医嘱标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_03_order;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_03_order
(
    ENCOUNTER_ID          VARCHAR(64),
    FIRST_EXAM_THER_AT    TIMESTAMP,
    INP_8H_ORD_FLAG       VARCHAR(8),
    SURGERY_FLAG          VARCHAR(8)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_03_order
(
    ENCOUNTER_ID,
    FIRST_EXAM_THER_AT,
    INP_8H_ORD_FLAG,
    SURGERY_FLAG
)
SELECT
    m.ENCOUNTER_ID                                                                          AS ENCOUNTER_ID,
    MIN(CASE
        WHEN COALESCE(oi.order_item_content, '') ~ '(检查|检验|治疗|处置|手术)'
        THEN o.prescribed_at
    END)                                                                                    AS FIRST_EXAM_THER_AT,
    CASE
        WHEN MIN(CASE
            WHEN COALESCE(oi.order_item_content, '') ~ '(检查|检验|治疗|处置|手术)'
            THEN o.prescribed_at
        END) IS NOT NULL
        AND MIN(CASE
            WHEN COALESCE(oi.order_item_content, '') ~ '(检查|检验|治疗|处置|手术)'
            THEN o.prescribed_at
        END) <= MIN(ie.first_admitted_to_ward_at) + INTERVAL '8 hours'
        THEN '98175'
        ELSE '98176'
    END                                                                                     AS INP_8H_ORD_FLAG,
    CASE
        WHEN MAX(CASE
            WHEN COALESCE(oi.order_item_content, '') ~ '手术'
            THEN 1 ELSE 0
        END) = 1
        THEN '98175'
        ELSE '98176'
    END                                                                                     AS SURGERY_FLAG
FROM tmp.tmp_ophth_inp_qctag_enc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID = CAST(ie.encounter_id AS VARCHAR)
LEFT JOIN ods_win60.inp_cli_order o
    ON ie.encounter_id = o.encounter_id
   AND o.is_del = 0
LEFT JOIN ods_win60.inp_cli_order_item oi
    ON o.cli_order_id = oi.cli_order_id
   AND oi.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

-- ============================================================
-- 04_cost：住院费用合计 + 高额异常费用患者标志
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_04_cost;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_04_cost
(
    ENCOUNTER_ID               VARCHAR(64),
    TOTAL_COST                 NUMERIC(19,4),
    HIGH_ABN_COST_PAT_FLAG     VARCHAR(8)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_04_cost
(
    ENCOUNTER_ID,
    TOTAL_COST,
    HIGH_ABN_COST_PAT_FLAG
)
SELECT
    m.ENCOUNTER_ID                                                                                  AS ENCOUNTER_ID,
    SUM(CASE
        WHEN COALESCE(bd.calculate_direction_code, 1) >= 0
        THEN COALESCE(bd.retail_amount, 0)
        ELSE -COALESCE(bd.retail_amount, 0)
    END)                                                                                            AS TOTAL_COST,
    CASE
        WHEN SUM(CASE
            WHEN COALESCE(bd.calculate_direction_code, 1) >= 0
            THEN COALESCE(bd.retail_amount, 0)
            ELSE -COALESCE(bd.retail_amount, 0)
        END) >= 100000
        THEN '98175'
        ELSE '98176'
    END                                                                                             AS HIGH_ABN_COST_PAT_FLAG
FROM tmp.tmp_ophth_inp_qctag_enc_main m
LEFT JOIN ods_win60.inpatient_bill_detail bd
    ON m.ENCOUNTER_ID = CAST(bd.encounter_id AS VARCHAR)
   AND bd.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

-- ============================================================
-- 05_diag：眼部恶性肿瘤标志（ICD诊断码 C69 → 98175）
--          通过 inp_patient_enc_diagnosis 诊断码前缀匹配
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_05_diag;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_05_diag
(
    ENCOUNTER_ID              VARCHAR(64),
    EYE_MALIGNANT_TUMOR_FLAG  VARCHAR(8)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_05_diag
(
    ENCOUNTER_ID,
    EYE_MALIGNANT_TUMOR_FLAG
)
SELECT
    m.ENCOUNTER_ID                                                                      AS ENCOUNTER_ID,
    CASE
        WHEN MAX(CASE
            WHEN COALESCE(dx.diagnosis_no, '') LIKE 'C69%'
            THEN 1 ELSE 0
        END) = 1
        THEN '98175'
        ELSE '98176'
    END                                                                                 AS EYE_MALIGNANT_TUMOR_FLAG
FROM tmp.tmp_ophth_inp_qctag_enc_main m
LEFT JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.ENCOUNTER_ID = CAST(dx.encounter_id AS VARCHAR)
   AND dx.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

-- ============================================================
-- 07_emr：医疗纠纷 + TNM完成 + 非计划再手术标志（EMR文本匹配）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_07_emr;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_07_emr
(
    ENCOUNTER_ID               VARCHAR(64),
    MED_DISPUTE_FLAG           VARCHAR(8),
    EYE_TUMOR_TNM_DONE_FLAG    VARCHAR(8),
    UNPLAN_REOP31D_FLAG        VARCHAR(8)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_07_emr
(
    ENCOUNTER_ID,
    MED_DISPUTE_FLAG,
    EYE_TUMOR_TNM_DONE_FLAG,
    UNPLAN_REOP31D_FLAG
)
SELECT
    m.ENCOUNTER_ID                                                                      AS ENCOUNTER_ID,
    CASE
        WHEN MAX(CASE
            WHEN COALESCE(sec.inp_emr_content_plain_text, '') LIKE '%医疗纠纷%'
            THEN 1 ELSE 0
        END) = 1
        THEN '98175'
        ELSE '98176'
    END                                                                                 AS MED_DISPUTE_FLAG,
    CASE
        WHEN MAX(CASE
            WHEN COALESCE(sec.inp_emr_content_plain_text, '')
                 ~ '(TNM|T[0-9]N[0-9]|cTNM|pTNM|T分期|N分期|M分期|AJCC|UICC|病理分期|临床分期|T_[0-9]|N_[0-9]|M_[0-9])'
            THEN 1 ELSE 0
        END) = 1
        THEN '98175'
        ELSE '98176'
    END                                                                                 AS EYE_TUMOR_TNM_DONE_FLAG,
    CASE
        WHEN MAX(CASE
            WHEN COALESCE(sec.inp_emr_content_plain_text, '')
                 ~ '(非计划.*(再次手术|二次手术|重返手术)|再次手术|二次手术|非计划重返|非预期.*手术|重返手术室)'
            THEN 1 ELSE 0
        END) = 1
        THEN '98175'
        ELSE '98176'
    END                                                                                 AS UNPLAN_REOP31D_FLAG
FROM tmp.tmp_ophth_inp_qctag_enc_main m
LEFT JOIN ods_win60.inpatient_emr_content sec
    ON m.ENCOUNTER_ID = CAST(sec.encounter_id AS VARCHAR)
   AND sec.is_del = 0
GROUP BY
    m.ENCOUNTER_ID;

-- ============================================================
-- 99_final：最终汇编 — LEFT JOIN 所有中间步骤
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_99_final;
CREATE TABLE tmp.tmp_ophth_inp_qctag_enc_99_final
(
    ENCOUNTER_ID              VARCHAR(64),
    ENCOUNTER_TYPE_CODE       VARCHAR(64),
    ENCOUNTER_TYPE_NO         VARCHAR(64),
    ENCOUNTER_TYPE_NAME       VARCHAR(128),
    PERSON_ID                 VARCHAR(64),
    FULL_NAME                 VARCHAR(128),
    BIRTH_DATE                DATE,
    GENDER_CODE               VARCHAR(64),
    GENDER_NO                 VARCHAR(64),
    GENDER_NAME               VARCHAR(128),
    DEPT_ID                   VARCHAR(64),
    DEPT_NO                   VARCHAR(32),
    DEPT_NAME                 VARCHAR(64),
    ADMIT_AT                  TIMESTAMP,
    DISCHARGE_AT              TIMESTAMP,
    FIRST_EXAM_THER_AT        TIMESTAMP,
    FIRST_TRANS_AT            TIMESTAMP,
    MAHP_UPLOAD_AT            TIMESTAMP,
    TOTAL_COST                NUMERIC(19,4),
    INP_48H_TRANS_FLAG        VARCHAR(8),
    INP_8H_ORD_FLAG           VARCHAR(8),
    HIGH_ABN_COST_PAT_FLAG    VARCHAR(8),
    DEATH_FLAG                VARCHAR(8),
    DEATH_AT                  TIMESTAMP,
    IRREV_DISCH_FLAG          VARCHAR(8),
    MED_DISPUTE_FLAG          VARCHAR(8),
    INP_DAY_COUNT             NUMERIC(9,2),
    OPH_DEPT_FLAG             VARCHAR(8),
    EYE_MALIGNANT_TUMOR_FLAG  VARCHAR(8),
    EYE_TUMOR_TNM_DONE_FLAG   VARCHAR(8),
    SURGERY_FLAG              VARCHAR(8),
    UNPLAN_REOP31D_FLAG       VARCHAR(8),
    CURRENT_STATUS            VARCHAR(64),
    HOSPITAL_AREA_ID          VARCHAR(64),
    HOSPITAL_AREA_NO          VARCHAR(64),
    HOSP_SCOPE_SOID           VARCHAR(64),
    HOSPITAL_SOID             VARCHAR(64),
    SYS_SOID                  VARCHAR(64),
    IS_DEL                    SMALLINT,
    CREATED_AT                TIMESTAMP,
    MODIFIED_AT               TIMESTAMP,
    SYS_DATA_SOURCE           VARCHAR(32),
    IS_SYNC                   VARCHAR(8),
    LOCAL_CREATED_AT          TIMESTAMP,
    LOCAL_MODIFIED_AT         TIMESTAMP,
    SOURCE_TABLE_CREATED_AT   VARCHAR(64),
    LOCAL_TABLE_CREATED_AT    VARCHAR(64)
);

INSERT INTO tmp.tmp_ophth_inp_qctag_enc_99_final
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    FIRST_EXAM_THER_AT,
    FIRST_TRANS_AT,
    MAHP_UPLOAD_AT,
    TOTAL_COST,
    INP_48H_TRANS_FLAG,
    INP_8H_ORD_FLAG,
    HIGH_ABN_COST_PAT_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    IRREV_DISCH_FLAG,
    MED_DISPUTE_FLAG,
    INP_DAY_COUNT,
    OPH_DEPT_FLAG,
    EYE_MALIGNANT_TUMOR_FLAG,
    EYE_TUMOR_TNM_DONE_FLAG,
    SURGERY_FLAG,
    UNPLAN_REOP31D_FLAG,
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
    b.ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME,
    b.PERSON_ID,
    b.FULL_NAME,
    b.BIRTH_DATE,
    b.GENDER_CODE,
    b.GENDER_NO,
    b.GENDER_NAME,
    b.DEPT_ID,
    b.DEPT_NO,
    b.DEPT_NAME,
    b.ADMIT_AT,
    b.DISCHARGE_AT,
    od.FIRST_EXAM_THER_AT,
    tr.FIRST_TRANS_AT,
    NULL                                                   AS MAHP_UPLOAD_AT,
    COALESCE(cost.TOTAL_COST, 0)                           AS TOTAL_COST,
    COALESCE(tr.INP_48H_TRANS_FLAG, '98176')               AS INP_48H_TRANS_FLAG,
    COALESCE(od.INP_8H_ORD_FLAG, '98176')                  AS INP_8H_ORD_FLAG,
    COALESCE(cost.HIGH_ABN_COST_PAT_FLAG, '98176')         AS HIGH_ABN_COST_PAT_FLAG,
    -- DEATH_FLAG：01_base 计算 INT 值，此处做 98175/98176 转换
    CASE
        WHEN COALESCE(b.DEATH_FLAG, 0) = 1 THEN '98175'
        ELSE '98176'
    END                                                    AS DEATH_FLAG,
    b.DEATH_AT,
    b.IRREV_DISCH_FLAG                                     AS IRREV_DISCH_FLAG,
    COALESCE(emr.MED_DISPUTE_FLAG, '98176')                AS MED_DISPUTE_FLAG,
    b.INP_DAY_COUNT,
    -- OPH_DEPT_FLAG：01_base 计算 INT 值，此处转换为 98175/98176
    CASE
        WHEN COALESCE(b.OPH_DEPT_FLAG, 0) = 1 THEN '98175'
        ELSE '98176'
    END                                                    AS OPH_DEPT_FLAG,
    COALESCE(diag.EYE_MALIGNANT_TUMOR_FLAG, '98176')       AS EYE_MALIGNANT_TUMOR_FLAG,
    COALESCE(emr.EYE_TUMOR_TNM_DONE_FLAG, '98176')         AS EYE_TUMOR_TNM_DONE_FLAG,
    COALESCE(od.SURGERY_FLAG, '98176')                     AS SURGERY_FLAG,
    COALESCE(emr.UNPLAN_REOP31D_FLAG, '98176')             AS UNPLAN_REOP31D_FLAG,
    b.CURRENT_STATUS,
    b.HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID,
    b.SYS_SOID,
    b.IS_DEL,
    b.CREATED_AT,
    b.MODIFIED_AT,
    b.SYS_DATA_SOURCE,
    b.IS_SYNC,
    b.LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ophth_inp_qctag_enc_01_base b
LEFT JOIN tmp.tmp_ophth_inp_qctag_enc_02_transfer tr
    ON b.ENCOUNTER_ID = tr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ophth_inp_qctag_enc_03_order od
    ON b.ENCOUNTER_ID = od.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ophth_inp_qctag_enc_04_cost cost
    ON b.ENCOUNTER_ID = cost.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ophth_inp_qctag_enc_07_emr emr
    ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID
LEFT JOIN tmp.tmp_ophth_inp_qctag_enc_05_diag diag
    ON b.ENCOUNTER_ID = diag.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_ophth_inp_qctag_enc_99_key
ON tmp.tmp_ophth_inp_qctag_enc_99_final (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

-- ============================================================
-- UPSERT：先删后插
-- ============================================================
DELETE FROM public.ophth_inp_qctag_enc t
USING tmp.tmp_ophth_inp_qctag_enc_main m
WHERE t.encounter_id    = m.ENCOUNTER_ID
  AND t.hosp_scope_soid = m.HOSP_SCOPE_SOID
  AND t.sys_soid        = m.SYS_SOID
;

INSERT INTO public.ophth_inp_qctag_enc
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    FIRST_EXAM_THER_AT,
    FIRST_TRANS_AT,
    MAHP_UPLOAD_AT,
    TOTAL_COST,
    INP_48H_TRANS_FLAG,
    INP_8H_ORD_FLAG,
    HIGH_ABN_COST_PAT_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    IRREV_DISCH_FLAG,
    MED_DISPUTE_FLAG,
    INP_DAY_COUNT,
    OPH_DEPT_FLAG,
    EYE_MALIGNANT_TUMOR_FLAG,
    EYE_TUMOR_TNM_DONE_FLAG,
    SURGERY_FLAG,
    UNPLAN_REOP31D_FLAG,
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
SELECT DISTINCT ON (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID)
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    FIRST_EXAM_THER_AT,
    FIRST_TRANS_AT,
    MAHP_UPLOAD_AT,
    TOTAL_COST,
    INP_48H_TRANS_FLAG,
    INP_8H_ORD_FLAG,
    HIGH_ABN_COST_PAT_FLAG,
    DEATH_FLAG,
    DEATH_AT,
    IRREV_DISCH_FLAG,
    MED_DISPUTE_FLAG,
    INP_DAY_COUNT,
    OPH_DEPT_FLAG,
    EYE_MALIGNANT_TUMOR_FLAG,
    EYE_TUMOR_TNM_DONE_FLAG,
    SURGERY_FLAG,
    UNPLAN_REOP31D_FLAG,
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
FROM tmp.tmp_ophth_inp_qctag_enc_99_final
ORDER BY ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

-- ============================================================
-- 清理临时表
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_99_final;
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_07_emr;
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_05_diag;
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_04_cost;
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_03_order;
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_02_transfer;
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_01_base;
DROP TABLE IF EXISTS tmp.tmp_ophth_inp_qctag_enc_main;
