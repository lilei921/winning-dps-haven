-- group: QC-感染性疾病专业
-- job_id: 500791176669423620
-- job_name: INFECT_QCTAG_INP_ENC_60
-- job_update_time: 2026-06-30 19:04:40
-- exported_at: 2026-07-07T10:28:04
-- ============================================================
-- INFECT_QCTAG_INP_ENC 抽取脚本
-- 专业: 感染性疾病专业
-- 目标表: public.INFECT_QCTAG_INP_ENC (感染性疾病_住院就诊记录表)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表仅捕获增量 key；参与 ODS 表使用 lake_modified_at >= ${QCTAG_INCREMENT_TIME}。
-- ODS profile: GA2601 已验证 inpatient/outpatient/lis/employee/aers 等表。
-- flag 值域：98175=是，98176=否
-- 住院主表 ods_win60.inpatient_encounter；主诊断 diagnosis_pri_sec_code=98451；inpat_discharge 取最新一条；_99_final DISTINCT ON 主键。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_main;

CREATE TABLE tmp.tmp_infect_qctag_inp_enc_main
(
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_infect_qctag_inp_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        source_hospital_area_id,
        lake_modified_at
    FROM ods_win60.inpatient_encounter
) ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        source_hospital_area_id,
        lake_modified_at
    FROM ods_win60.inpatient_encounter
) ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
WHERE
    ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        source_hospital_area_id,
        lake_modified_at
    FROM ods_win60.inpatient_encounter
) ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        source_hospital_area_id,
        lake_modified_at
    FROM ods_win60.inpatient_encounter
) ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order ord
    ON ie.encounter_id = ord.encounter_id
    AND ie.hospital_soid = ord.hospital_soid
WHERE
    ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        source_hospital_area_id,
        lake_modified_at
    FROM ods_win60.inpatient_encounter
) ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order ord
    ON ie.encounter_id = ord.encounter_id
    AND ie.hospital_soid = ord.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ord.cli_order_id = oi.cli_order_id
    AND ord.hospital_soid = oi.hospital_soid
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        source_hospital_area_id,
        lake_modified_at
    FROM ods_win60.inpatient_encounter
) ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll
    ON ie.encounter_id_text = ll.cureno
WHERE
    ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        source_hospital_area_id,
        lake_modified_at
    FROM ods_win60.inpatient_encounter
) ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_wn_lis.lis_list ll
    ON ie.encounter_id_text = ll.cureno
INNER JOIN ods_wn_lis.lis_result lr
    ON ll.applyno = lr.applyno
    AND ll.hospitalcode = lr.hospitalcode
WHERE
    lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_infect_qctag_inp_enc_main_key
ON tmp.tmp_infect_qctag_inp_enc_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_01_base;

CREATE TABLE tmp.tmp_infect_qctag_inp_enc_01_base
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    ADMITTED_AT TIMESTAMP,
    DISCHARGED_AT TIMESTAMP,
    STAT_DATE DATE,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    MAIN_DX_CODE varchar(64),
    MAIN_DX_NO varchar(64),
    MAIN_DX_NAME varchar(256),
    DISCHARGE_OUTCOME_CODE varchar(64),
    DISCHARGE_OUTCOME_NO varchar(64),
    DISCHARGE_OUTCOME_NAME varchar(128),
    FLU_DIAG_FLAG varchar(8),
    FLU_ANTIVIRAL_DRUG_FLAG varchar(8),
    FLU_ANTIVIRAL_PREPATHPOS_FLAG varchar(8),
    FLU_SEV_FLAG varchar(8),
    ABX_SYS_USE_FLAG varchar(8),
    DIARR_DIAG_FLAG varchar(8),
    DIARR_PATHPOS_FLAG varchar(8),
    FLUID_THER_FLAG varchar(8),
    ORS_USE_FLAG varchar(8),
    HCV_DIAG_FLAG varchar(8),
    HCV_AB_FIRST_POS_FLAG varchar(8),
    HCV_RNA_TEST_FLAG varchar(8),
    HCV_RNA_POS_FLAG varchar(8),
    HCV_ANTIVIRAL_THER_FLAG varchar(8),
    ABX_SYSTEMIC_FLAG varchar(8),
    INP_DEATH_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_infect_qctag_inp_enc_01_base
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    ADMITTED_AT,
    DISCHARGED_AT,
    STAT_DATE,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    MAIN_DX_CODE,
    MAIN_DX_NO,
    MAIN_DX_NAME,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    FLU_DIAG_FLAG,
    FLU_ANTIVIRAL_DRUG_FLAG,
    FLU_ANTIVIRAL_PREPATHPOS_FLAG,
    FLU_SEV_FLAG,
    ABX_SYS_USE_FLAG,
    DIARR_DIAG_FLAG,
    DIARR_PATHPOS_FLAG,
    FLUID_THER_FLAG,
    ORS_USE_FLAG,
    HCV_DIAG_FLAG,
    HCV_AB_FIRST_POS_FLAG,
    HCV_RNA_TEST_FLAG,
    HCV_RNA_POS_FLAG,
    HCV_ANTIVIRAL_THER_FLAG,
    ABX_SYSTEMIC_FLAG,
    INP_DEATH_FLAG,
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
SELECT DISTINCT ON (m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID)
    m.ENCOUNTER_ID,
    CAST(COALESCE(ie.encounter_type_code, 145235) AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    COALESCE(enc_vs.value_no, CAST(COALESCE(ie.encounter_type_code, 145235) AS VARCHAR), '4') AS ENCOUNTER_TYPE_NO,
    COALESCE(enc_vs.value_desc, '住院') AS ENCOUNTER_TYPE_NAME,
    ie.person_id_text AS PERSON_ID,
    CAST(ie.full_name AS VARCHAR) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS DATE) AS BIRTH_DATE,
    ie.first_admitted_to_ward_at AS ADMITTED_AT,
    COALESCE(ie.discharged_from_hospital_at, ie.discharged_at) AS DISCHARGED_AT,
    CAST(COALESCE(ie.discharged_from_hospital_at, ie.discharged_at) AS DATE) AS STAT_DATE,
    CAST(COALESCE(ie.current_dept_id) AS VARCHAR) AS DEPT_ID,
    CAST(COALESCE(ie.current_dept_no) AS VARCHAR) AS DEPT_NO,
    CAST(COALESCE(ie.current_dept_name) AS VARCHAR) AS DEPT_NAME,
    CAST('NA' AS VARCHAR) AS MAIN_DX_CODE,
    CAST('NA' AS VARCHAR) AS MAIN_DX_NO,
    CAST('NA' AS VARCHAR) AS MAIN_DX_NAME,
    CAST(COALESCE(idc.discharge_outcome_code, ie.discharge_outcome_code) AS VARCHAR) AS DISCHARGE_OUTCOME_CODE,
    COALESCE(disc_vs_idc.value_no, disc_vs_ie.value_no, CAST(COALESCE(idc.discharge_outcome_code, ie.discharge_outcome_code) AS VARCHAR)) AS DISCHARGE_OUTCOME_NO,
    COALESCE(disc_vs_idc.value_desc, disc_vs_ie.value_desc, CAST(COALESCE(idc.discharge_outcome_code, ie.discharge_outcome_code) AS VARCHAR)) AS DISCHARGE_OUTCOME_NAME,
    '98176' AS FLU_DIAG_FLAG,
    '98176' AS FLU_ANTIVIRAL_DRUG_FLAG,
    '98176' AS FLU_ANTIVIRAL_PREPATHPOS_FLAG,
    '98176' AS FLU_SEV_FLAG,
    '98176' AS ABX_SYS_USE_FLAG,
    '98176' AS DIARR_DIAG_FLAG,
    '98176' AS DIARR_PATHPOS_FLAG,
    '98176' AS FLUID_THER_FLAG,
    '98176' AS ORS_USE_FLAG,
    '98176' AS HCV_DIAG_FLAG,
    '98176' AS HCV_AB_FIRST_POS_FLAG,
    '98176' AS HCV_RNA_TEST_FLAG,
    '98176' AS HCV_RNA_POS_FLAG,
    '98176' AS HCV_ANTIVIRAL_THER_FLAG,
    '98176' AS ABX_SYSTEMIC_FLAG,
    '98176' AS INP_DEATH_FLAG,
    CAST(COALESCE(CAST(ie.inpatient_status AS VARCHAR), '0') AS VARCHAR) AS CURRENT_STATUS,
    ie.source_hospital_area_id_text AS HOSPITAL_AREA_ID,
    ie.source_hospital_area_id_text AS HOSPITAL_AREA_NO,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    COALESCE(ie.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(ie.modified_at, ie.lake_modified_at, clock_timestamp()) AS MODIFIED_AT,
    'ODS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_infect_qctag_inp_enc_main m
INNER JOIN (
    SELECT
        ie.encounter_id,
        CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
        ie.hospital_soid,
        CAST(ie.hospital_soid AS VARCHAR) AS hospital_soid_text,
        ie.person_id,
        CAST(ie.person_id AS VARCHAR) AS person_id_text,
        ie.full_name,
        ie.birth_date,
        ie.first_admitted_to_ward_at,
        ie.discharged_from_hospital_at,
        ie.discharged_at,
        ie.current_dept_id,
        ie.current_dept_no,
        ie.current_dept_name,
        ie.discharge_outcome_code,
        ie.encounter_type_code,
        ie.inpatient_status,
        ie.source_hospital_area_id,
        CAST(ie.source_hospital_area_id AS VARCHAR) AS source_hospital_area_id_text,
        ie.lake_del_flag,
        ie.is_del,
        ie.created_at,
        ie.modified_at,
        ie.lake_modified_at
    FROM ods_win60.inpatient_encounter ie
    WHERE COALESCE(ie.lake_del_flag, 0) = 0
) ie
    ON m.ENCOUNTER_ID = ie.encounter_id_text
LEFT JOIN public.basedata_organization hos
    ON ie.source_hospital_area_id_text = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON ie.hospital_soid_text = org.code
    AND org.is_del='0'
LEFT JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN (
    SELECT DISTINCT ON (encounter_id, hospital_soid)
        encounter_id,
        hospital_soid,
        discharge_outcome_code,
        lake_del_flag,
        lake_modified_at
    FROM ods_win60.inpat_discharge
    WHERE COALESCE(lake_del_flag, 0) = 0
    ORDER BY encounter_id, hospital_soid, lake_modified_at DESC NULLS LAST
) idc
    ON ie.encounter_id = idc.encounter_id
    AND ie.hospital_soid = idc.hospital_soid
LEFT JOIN public.value_set enc_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_vs.value_id
LEFT JOIN public.value_set disc_vs_ie
    ON CAST(ie.discharge_outcome_code AS VARCHAR) = disc_vs_ie.value_id
LEFT JOIN public.value_set disc_vs_idc
    ON CAST(idc.discharge_outcome_code AS VARCHAR) = disc_vs_idc.value_id
WHERE
    m.HOSP_SCOPE_SOID = CAST(org.id AS VARCHAR)
    AND org.id IS NOT NULL
    AND (ir.encounter_id IS NULL OR COALESCE(ir.lake_del_flag, 0) = 0)
ORDER BY
    m.ENCOUNTER_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    ie.lake_modified_at DESC NULLS LAST
;

CREATE INDEX idx_tmp_infect_qctag_inp_enc_01_key
ON tmp.tmp_infect_qctag_inp_enc_01_base
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_02_diag;

CREATE TABLE tmp.tmp_infect_qctag_inp_enc_02_diag
(
    ENCOUNTER_ID varchar(64),
    FLU_DIAG_HIT smallint,
    DIARR_DIAG_HIT smallint,
    HCV_DIAG_HIT smallint,
    FLU_SEV_HIT smallint,
    MAIN_DX_CODE varchar(64),
    MAIN_DX_NO varchar(64),
    MAIN_DX_NAME varchar(256)
);

INSERT INTO tmp.tmp_infect_qctag_inp_enc_02_diag
(
    ENCOUNTER_ID,
    FLU_DIAG_HIT,
    DIARR_DIAG_HIT,
    HCV_DIAG_HIT,
    FLU_SEV_HIT,
    MAIN_DX_CODE,
    MAIN_DX_NO,
    MAIN_DX_NAME
)
SELECT
    d.ENCOUNTER_ID,
    MAX(CASE WHEN LEFT(COALESCE(d.DIAGNOSIS_NO, ''), 3) IN ('J09', 'J10', 'J11') THEN 1 ELSE 0 END) AS FLU_DIAG_HIT,
    MAX(CASE WHEN LEFT(COALESCE(d.DIAGNOSIS_NO, ''), 3) BETWEEN 'A00' AND 'A09' THEN 1 ELSE 0 END) AS DIARR_DIAG_HIT,
    MAX(CASE WHEN COALESCE(d.DIAGNOSIS_NO, '') LIKE 'B17.1%' OR COALESCE(d.DIAGNOSIS_NO, '') LIKE 'B18.2%' OR COALESCE(d.DIAGNOSIS_DESC, '') LIKE '%丙%肝%' THEN 1 ELSE 0 END) AS HCV_DIAG_HIT,
    MAX(CASE WHEN COALESCE(d.DIAGNOSIS_DESC, '') LIKE '%重症%' OR COALESCE(d.DIAGNOSIS_DESC, '') LIKE '%危重%' THEN 1 ELSE 0 END) AS FLU_SEV_HIT,
    MAX(CASE WHEN d.rn = 1 THEN CAST(d.DIAGNOSIS_CODE AS VARCHAR) END) AS MAIN_DX_CODE,
    MAX(CASE WHEN d.rn = 1 THEN CAST(d.DIAGNOSIS_NO AS VARCHAR) END) AS MAIN_DX_NO,
    MAX(CASE WHEN d.rn = 1 THEN CAST(d.DIAGNOSIS_DESC AS VARCHAR) END) AS MAIN_DX_NAME
FROM (
    SELECT
        m.ENCOUNTER_ID,
        dx.diagnosis_code AS DIAGNOSIS_CODE,
        dx.diagnosis_no AS DIAGNOSIS_NO,
        dx.diagnosis_desc AS DIAGNOSIS_DESC,
        ROW_NUMBER() OVER (
            PARTITION BY m.ENCOUNTER_ID
            ORDER BY
                CASE WHEN CAST(COALESCE(dx.diagnosis_pri_sec_code, 0) AS VARCHAR) = '98451' THEN 0 ELSE 1 END,
                COALESCE(dx.seq_no, 999999)
        ) AS rn
    FROM tmp.tmp_infect_qctag_inp_enc_main m
    INNER JOIN (
    SELECT
        ie.encounter_id,
        CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
        ie.hospital_soid,
        CAST(ie.hospital_soid AS VARCHAR) AS hospital_soid_text,
        ie.person_id,
        CAST(ie.person_id AS VARCHAR) AS person_id_text,
        ie.full_name,
        ie.birth_date,
        ie.first_admitted_to_ward_at,
        ie.discharged_from_hospital_at,
        ie.discharged_at,
        ie.current_dept_id,
        ie.current_dept_no,
        ie.current_dept_name,
        ie.discharge_outcome_code,
        ie.encounter_type_code,
        ie.inpatient_status,
        ie.source_hospital_area_id,
        CAST(ie.source_hospital_area_id AS VARCHAR) AS source_hospital_area_id_text,
        ie.lake_del_flag,
        ie.is_del,
        ie.created_at,
        ie.modified_at,
        ie.lake_modified_at
    FROM ods_win60.inpatient_encounter ie
    WHERE COALESCE(ie.lake_del_flag, 0) = 0
) ie
        ON m.ENCOUNTER_ID = ie.encounter_id_text
    INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
        ON ie.encounter_id = dx.encounter_id
        AND ie.hospital_soid = dx.hospital_soid
    WHERE COALESCE(dx.lake_del_flag, 0) = 0
) d
GROUP BY d.ENCOUNTER_ID
;

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_03_order;

CREATE TABLE tmp.tmp_infect_qctag_inp_enc_03_order
(
    ENCOUNTER_ID varchar(64),
    FIRST_FLU_ANTIVIRAL_AT timestamp,
    FLU_ANTIVIRAL_DRUG_FLAG varchar(8),
    ABX_SYS_USE_FLAG varchar(8),
    ABX_SYSTEMIC_FLAG varchar(8),
    FLUID_THER_FLAG varchar(8),
    ORS_USE_FLAG varchar(8),
    HCV_ANTIVIRAL_THER_FLAG varchar(8)
);

INSERT INTO tmp.tmp_infect_qctag_inp_enc_03_order
(
    ENCOUNTER_ID,
    FIRST_FLU_ANTIVIRAL_AT,
    FLU_ANTIVIRAL_DRUG_FLAG,
    ABX_SYS_USE_FLAG,
    ABX_SYSTEMIC_FLAG,
    FLUID_THER_FLAG,
    ORS_USE_FLAG,
    HCV_ANTIVIRAL_THER_FLAG
)
SELECT
    m.ENCOUNTER_ID,
    MIN(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.goods_name, '') || ' ' || COALESCE(oi.order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(奥司他韦|扎那米韦|帕拉米韦|玛巴洛沙韦|阿比多尔|金刚烷胺|oseltamivir|zanamivir|peramivir|baloxavir|arbidol)' THEN COALESCE(ord.prescribed_at, oi.created_at) END) AS FIRST_FLU_ANTIVIRAL_AT,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.goods_name, '') || ' ' || COALESCE(oi.order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(奥司他韦|扎那米韦|帕拉米韦|玛巴洛沙韦|阿比多尔|金刚烷胺|oseltamivir|zanamivir|peramivir|baloxavir|arbidol)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS FLU_ANTIVIRAL_DRUG_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(oi.antibactrl_level_code, oi.antibact_therapy_class_code, oi.antibact_prev_class_code, oi.antibact_surg_prev_class_code) IS NOT NULL OR LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.goods_name, '') || ' ' || COALESCE(oi.order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(抗菌|抗生素|头孢|青霉素|阿莫西林|左氧|莫西沙星|阿奇霉素|克拉霉素|万古霉素|美罗培南|亚胺培南|哌拉西林|他唑巴坦|antibiotic)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABX_SYS_USE_FLAG,
    CASE WHEN MAX(CASE WHEN COALESCE(oi.antibactrl_level_code, oi.antibact_therapy_class_code, oi.antibact_prev_class_code, oi.antibact_surg_prev_class_code) IS NOT NULL OR LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.goods_name, '') || ' ' || COALESCE(oi.order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(抗菌|抗生素|头孢|青霉素|阿莫西林|左氧|莫西沙星|阿奇霉素|克拉霉素|万古霉素|美罗培南|亚胺培南|哌拉西林|他唑巴坦|antibiotic)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ABX_SYSTEMIC_FLAG,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.goods_name, '') || ' ' || COALESCE(oi.order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(补液|口服补液|ORS|葡萄糖|氯化钠|林格|乳酸钠|碳酸氢钠)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS FLUID_THER_FLAG,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.goods_name, '') || ' ' || COALESCE(oi.order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(ORS|口服补液盐)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS ORS_USE_FLAG,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.goods_name, '') || ' ' || COALESCE(oi.order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(索磷布韦|维帕他韦|伏西瑞韦|来迪派韦|艾尔巴韦|格拉瑞韦|依米他韦|达诺瑞韦|拉维达韦|可洛派韦|格卡瑞韦|哌仑他韦|sofosbuvir|velpatasvir|voxilaprevir|ledipasvir|glecaprevir|pibrentasvir)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS HCV_ANTIVIRAL_THER_FLAG
FROM tmp.tmp_infect_qctag_inp_enc_main m
INNER JOIN (
    SELECT
        cli_order_id,
        hospital_soid,
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        cs_name,
        goods_name,
        order_item_content,
        advice,
        antibactrl_level_code,
        antibact_therapy_class_code,
        antibact_prev_class_code,
        antibact_surg_prev_class_code,
        created_at,
        lake_del_flag
    FROM ods_win60.inp_cli_order_item
) oi
    ON m.ENCOUNTER_ID = oi.encounter_id_text
LEFT JOIN ods_win60.inp_cli_order ord
    ON oi.cli_order_id = ord.cli_order_id
    AND oi.hospital_soid = ord.hospital_soid
WHERE
    COALESCE(oi.lake_del_flag, 0) = 0
    AND (ord.cli_order_id IS NULL OR COALESCE(ord.lake_del_flag, 0) = 0)
GROUP BY m.ENCOUNTER_ID
;

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_04_lis;

CREATE TABLE tmp.tmp_infect_qctag_inp_enc_04_lis
(
    ENCOUNTER_ID varchar(64),
    FIRST_FLU_POSITIVE_AT timestamp,
    FLU_PATH_POS_FLAG varchar(8),
    DIARR_PATHPOS_FLAG varchar(8),
    HCV_AB_FIRST_POS_FLAG varchar(8),
    HCV_RNA_TEST_FLAG varchar(8),
    HCV_RNA_POS_FLAG varchar(8)
);

INSERT INTO tmp.tmp_infect_qctag_inp_enc_04_lis
(
    ENCOUNTER_ID,
    FIRST_FLU_POSITIVE_AT,
    FLU_PATH_POS_FLAG,
    DIARR_PATHPOS_FLAG,
    HCV_AB_FIRST_POS_FLAG,
    HCV_RNA_TEST_FLAG,
    HCV_RNA_POS_FLAG
)
SELECT
    x.ENCOUNTER_ID,
    MIN(x.FLU_POSITIVE_AT) AS FIRST_FLU_POSITIVE_AT,
    CASE WHEN MAX(x.FLU_POSITIVE_HIT) = 1 THEN '98175' ELSE '98176' END AS FLU_PATH_POS_FLAG,
    CASE WHEN MAX(x.DIARR_PATH_POS_HIT) = 1 THEN '98175' ELSE '98176' END AS DIARR_PATHPOS_FLAG,
    CASE WHEN MIN(x.HCV_AB_POSITIVE_AT) IS NOT NULL AND MIN(x.HCV_AB_POSITIVE_AT) = MIN(x.FIRST_HCV_AB_POSITIVE_AT) THEN '98175' ELSE '98176' END AS HCV_AB_FIRST_POS_FLAG,
    CASE WHEN MAX(x.HCV_RNA_TEST_HIT) = 1 THEN '98175' ELSE '98176' END AS HCV_RNA_TEST_FLAG,
    CASE WHEN MAX(x.HCV_RNA_POS_HIT) = 1 THEN '98175' ELSE '98176' END AS HCV_RNA_POS_FLAG
FROM (
    SELECT
        m.ENCOUNTER_ID,
        CASE WHEN (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.reporttitle, '')) ~ '(流感病毒A型|流感病毒B型|甲型流感|乙型流感|副流感病毒|呼吸道合胞病毒|腺病毒|支原体抗体)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) !~ '(未检出|阴性|negative|not detected)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) ~ '(阳性|[+]|positive|检出)' THEN 1 ELSE 0 END AS FLU_POSITIVE_HIT,
        CASE WHEN (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.samplename, '') || ' ' || COALESCE(ll.reporttitle, '')) ~ '(血培养|粪便培养|粪便镜检|病原|细菌|病毒|真菌|寄生虫|核酸|抗原|抗体)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) !~ '(未检出|阴性|negative|not detected)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) ~ '(阳性|[+]|positive|检出)' THEN 1 ELSE 0 END AS DIARR_PATH_POS_HIT,
        CASE WHEN (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.reporttitle, '')) ~ '(HCV-RNA|HCV RNA|HCVRNA|丙型肝炎病毒核酸|丙型肝炎RNA|丙肝RNA)' AND (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.reporttitle, '')) !~ '(分型|亚型|基因型)' THEN 1 ELSE 0 END AS HCV_RNA_TEST_HIT,
        CASE WHEN (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.reporttitle, '')) ~ '(HCV-RNA|HCV RNA|HCVRNA|丙型肝炎病毒核酸|丙型肝炎RNA|丙肝RNA)' AND (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.reporttitle, '')) !~ '(分型|亚型|基因型)' AND ((LOWER(COALESCE(lr.result, lr.resultchar, '')) !~ '(未检出|阴性|negative|not detected)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) ~ '(阳性|[+]|positive|检出)') OR (BTRIM(REPLACE(COALESCE(lr.result, lr.resultchar, ''), ',', '')) ~ '^>?[0-9]+([.][0-9]+)?([eE][+-]?[0-9]+)?$' AND REGEXP_REPLACE(BTRIM(REPLACE(COALESCE(lr.result, lr.resultchar, ''), ',', '')), '^>', '')::double precision > 0)) THEN 1 ELSE 0 END AS HCV_RNA_POS_HIT,
        CASE WHEN (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.reporttitle, '')) ~ '(流感病毒A型|流感病毒B型|甲型流感|乙型流感|副流感病毒|呼吸道合胞病毒|腺病毒|支原体抗体)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) !~ '(未检出|阴性|negative|not detected)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) ~ '(阳性|[+]|positive|检出)' THEN COALESCE(ll.reporttime, lr.resulttime, ll.verifydate, ll.receivetime) END AS FLU_POSITIVE_AT,
        CASE WHEN (COALESCE(lr.itemname, '') || ' ' || COALESCE(ll.examname, '') || ' ' || COALESCE(ll.reporttitle, '')) ~ '(HCV抗体|丙型肝炎抗体|丙肝抗体|抗-HCV|抗HCV|HCV-Ab)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) !~ '(未检出|阴性|negative|not detected)' AND LOWER(COALESCE(lr.result, lr.resultchar, '')) ~ '(阳性|[+]|positive|检出)' THEN COALESCE(ll.reporttime, lr.resulttime, ll.verifydate, ll.receivetime) END AS HCV_AB_POSITIVE_AT,
        fh.FIRST_HCV_AB_POSITIVE_AT
    FROM tmp.tmp_infect_qctag_inp_enc_main m
    INNER JOIN (
    SELECT
        ie.encounter_id,
        CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
        ie.hospital_soid,
        CAST(ie.hospital_soid AS VARCHAR) AS hospital_soid_text,
        ie.person_id,
        CAST(ie.person_id AS VARCHAR) AS person_id_text,
        ie.full_name,
        ie.birth_date,
        ie.first_admitted_to_ward_at,
        ie.discharged_from_hospital_at,
        ie.discharged_at,
        ie.current_dept_id,
        ie.current_dept_no,
        ie.current_dept_name,
        ie.discharge_outcome_code,
        ie.encounter_type_code,
        ie.inpatient_status,
        ie.source_hospital_area_id,
        CAST(ie.source_hospital_area_id AS VARCHAR) AS source_hospital_area_id_text,
        ie.lake_del_flag,
        ie.is_del,
        ie.created_at,
        ie.modified_at,
        ie.lake_modified_at
    FROM ods_win60.inpatient_encounter ie
    WHERE COALESCE(ie.lake_del_flag, 0) = 0
) ie
        ON m.ENCOUNTER_ID = ie.encounter_id_text
    LEFT JOIN ods_wn_lis.lis_list ll
        ON m.ENCOUNTER_ID = ll.cureno
    LEFT JOIN ods_wn_lis.lis_result lr
        ON ll.applyno = lr.applyno
        AND ll.hospitalcode = lr.hospitalcode
    LEFT JOIN (
        SELECT
            ll2.patientid,
            MIN(COALESCE(ll2.reporttime, lr2.resulttime, ll2.verifydate, ll2.receivetime)) AS FIRST_HCV_AB_POSITIVE_AT
        FROM ods_wn_lis.lis_list ll2
        INNER JOIN ods_wn_lis.lis_result lr2
            ON ll2.applyno = lr2.applyno
            AND ll2.hospitalcode = lr2.hospitalcode
        WHERE
            COALESCE(ll2.lake_del_flag, 0) = 0
            AND COALESCE(lr2.lake_del_flag, 0) = 0
            AND (COALESCE(lr2.itemname, '') || ' ' || COALESCE(ll2.examname, '') || ' ' || COALESCE(ll2.reporttitle, '')) ~ '(HCV抗体|丙型肝炎抗体|丙肝抗体|抗-HCV|抗HCV|HCV-Ab)'
            AND LOWER(COALESCE(lr2.result, lr2.resultchar, '')) !~ '(未检出|阴性|negative|not detected)'
            AND LOWER(COALESCE(lr2.result, lr2.resultchar, '')) ~ '(阳性|[+]|positive|检出)'
        GROUP BY ll2.patientid
    ) fh
        ON fh.patientid = ie.person_id_text
    WHERE
        (ll.applyno IS NULL OR COALESCE(ll.lake_del_flag, 0) = 0)
        AND (lr.applyno IS NULL OR COALESCE(lr.lake_del_flag, 0) = 0)
) x
GROUP BY x.ENCOUNTER_ID
;

DROP TABLE IF EXISTS tmp.tmp_infect_qctag_inp_enc_99_final;

CREATE TABLE tmp.tmp_infect_qctag_inp_enc_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    ADMITTED_AT TIMESTAMP,
    DISCHARGED_AT TIMESTAMP,
    STAT_DATE DATE,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    MAIN_DX_CODE varchar(64),
    MAIN_DX_NO varchar(64),
    MAIN_DX_NAME varchar(256),
    DISCHARGE_OUTCOME_CODE varchar(64),
    DISCHARGE_OUTCOME_NO varchar(64),
    DISCHARGE_OUTCOME_NAME varchar(128),
    FLU_DIAG_FLAG varchar(8),
    FLU_ANTIVIRAL_DRUG_FLAG varchar(8),
    FLU_ANTIVIRAL_PREPATHPOS_FLAG varchar(8),
    FLU_SEV_FLAG varchar(8),
    ABX_SYS_USE_FLAG varchar(8),
    DIARR_DIAG_FLAG varchar(8),
    DIARR_PATHPOS_FLAG varchar(8),
    FLUID_THER_FLAG varchar(8),
    ORS_USE_FLAG varchar(8),
    HCV_DIAG_FLAG varchar(8),
    HCV_AB_FIRST_POS_FLAG varchar(8),
    HCV_RNA_TEST_FLAG varchar(8),
    HCV_RNA_POS_FLAG varchar(8),
    HCV_ANTIVIRAL_THER_FLAG varchar(8),
    ABX_SYSTEMIC_FLAG varchar(8),
    INP_DEATH_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_infect_qctag_inp_enc_99_final
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    ADMITTED_AT,
    DISCHARGED_AT,
    STAT_DATE,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    MAIN_DX_CODE,
    MAIN_DX_NO,
    MAIN_DX_NAME,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    FLU_DIAG_FLAG,
    FLU_ANTIVIRAL_DRUG_FLAG,
    FLU_ANTIVIRAL_PREPATHPOS_FLAG,
    FLU_SEV_FLAG,
    ABX_SYS_USE_FLAG,
    DIARR_DIAG_FLAG,
    DIARR_PATHPOS_FLAG,
    FLUID_THER_FLAG,
    ORS_USE_FLAG,
    HCV_DIAG_FLAG,
    HCV_AB_FIRST_POS_FLAG,
    HCV_RNA_TEST_FLAG,
    HCV_RNA_POS_FLAG,
    HCV_ANTIVIRAL_THER_FLAG,
    ABX_SYSTEMIC_FLAG,
    INP_DEATH_FLAG,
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
    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.PERSON_ID AS PERSON_ID, -- 患者信息标识
    b.FULL_NAME AS FULL_NAME, -- 姓名
    b.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    b.ADMITTED_AT AS ADMITTED_AT, -- 入院时间
    b.DISCHARGED_AT AS DISCHARGED_AT, -- 出院时间
    b.STAT_DATE AS STAT_DATE, -- 统计日期
    b.DEPT_ID AS DEPT_ID, -- 科室标识
    b.DEPT_NO AS DEPT_NO, -- 科室编号
    b.DEPT_NAME AS DEPT_NAME, -- 科室名称
    d.MAIN_DX_CODE AS MAIN_DX_CODE, -- 主要诊断代码
    d.MAIN_DX_NO AS MAIN_DX_NO, -- 主要诊断编号
    d.MAIN_DX_NAME AS MAIN_DX_NAME, -- 主要诊断名称
    b.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE, -- 出院转归代码
    b.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO, -- 出院转归编号
    b.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME, -- 出院转归名称
    CASE WHEN COALESCE(d.FLU_DIAG_HIT, 0) = 1 THEN '98175' ELSE '98176' END AS FLU_DIAG_FLAG, -- 流感诊断标志
    COALESCE(o.FLU_ANTIVIRAL_DRUG_FLAG, '98176') AS FLU_ANTIVIRAL_DRUG_FLAG, -- 使用抗流感病毒药物标志
    CASE WHEN COALESCE(d.FLU_DIAG_HIT, 0) = 1 AND COALESCE(o.FLU_ANTIVIRAL_DRUG_FLAG, '98176') = '98175' AND l.FIRST_FLU_POSITIVE_AT IS NOT NULL AND o.FIRST_FLU_ANTIVIRAL_AT IS NOT NULL AND l.FIRST_FLU_POSITIVE_AT <= o.FIRST_FLU_ANTIVIRAL_AT THEN '98175' ELSE '98176' END AS FLU_ANTIVIRAL_PREPATHPOS_FLAG, -- 抗流感病毒药物使用前病原学诊断阳性标志
    CASE WHEN COALESCE(d.FLU_SEV_HIT, 0) = 1 THEN '98175' ELSE '98176' END AS FLU_SEV_FLAG, -- 流感重症标志
    COALESCE(o.ABX_SYS_USE_FLAG, '98176') AS ABX_SYS_USE_FLAG, -- 住院全身抗菌药物使用标志
    CASE WHEN COALESCE(d.DIARR_DIAG_HIT, 0) = 1 THEN '98175' ELSE '98176' END AS DIARR_DIAG_FLAG, -- 感染性腹泻诊断标志
    COALESCE(l.DIARR_PATHPOS_FLAG, '98176') AS DIARR_PATHPOS_FLAG, -- 感染性腹泻病原学诊断阳性标志
    COALESCE(o.FLUID_THER_FLAG, '98176') AS FLUID_THER_FLAG, -- 行补液治疗标志
    COALESCE(o.ORS_USE_FLAG, '98176') AS ORS_USE_FLAG, -- 口服补液盐使用标志
    CASE WHEN COALESCE(d.HCV_DIAG_HIT, 0) = 1 THEN '98175' ELSE '98176' END AS HCV_DIAG_FLAG, -- 丙肝诊断标志
    COALESCE(l.HCV_AB_FIRST_POS_FLAG, '98176') AS HCV_AB_FIRST_POS_FLAG, -- 首次检出HCV抗体阳性标志
    COALESCE(l.HCV_RNA_TEST_FLAG, '98176') AS HCV_RNA_TEST_FLAG, -- 行HCV-RNA检测标志
    COALESCE(l.HCV_RNA_POS_FLAG, '98176') AS HCV_RNA_POS_FLAG, -- HCV-RNA阳性标志
    COALESCE(o.HCV_ANTIVIRAL_THER_FLAG, '98176') AS HCV_ANTIVIRAL_THER_FLAG, -- 丙肝抗病毒治疗标志
    COALESCE(o.ABX_SYSTEMIC_FLAG, '98176') AS ABX_SYSTEMIC_FLAG, -- 全身使用抗菌药物标志
    CASE WHEN COALESCE(b.DISCHARGE_OUTCOME_NAME, '') LIKE '%死亡%' OR COALESCE(b.DISCHARGE_OUTCOME_NO, '') IN ('5', '136571', '死亡') THEN '98175' ELSE '98176' END AS INP_DEATH_FLAG, -- 住院死亡标志
    b.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
    b.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    b.SYS_SOID AS SYS_SOID, -- 系统SOID
    b.IS_DEL AS IS_DEL, -- 逻辑删除
    b.CREATED_AT AS CREATED_AT, -- 创建时间
    b.MODIFIED_AT AS MODIFIED_AT, -- 最后修改时间
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    b.IS_SYNC AS IS_SYNC, -- 同步标志
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_infect_qctag_inp_enc_main m
INNER JOIN tmp.tmp_infect_qctag_inp_enc_01_base b
    ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
    AND m.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID
    AND m.SYS_SOID = b.SYS_SOID
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_02_diag d
    ON m.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_03_order o
    ON m.ENCOUNTER_ID = o.ENCOUNTER_ID
LEFT JOIN tmp.tmp_infect_qctag_inp_enc_04_lis l
    ON m.ENCOUNTER_ID = l.ENCOUNTER_ID
ORDER BY
    ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID, b.MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.INFECT_QCTAG_INP_ENC t
WHERE EXISTS (
    SELECT 1
    FROM tmp.tmp_infect_qctag_inp_enc_99_final f
    WHERE t.ENCOUNTER_ID = f.ENCOUNTER_ID
        AND t.SYS_SOID = f.SYS_SOID
)
;

DELETE FROM public.INFECT_QCTAG_INP_ENC t
USING tmp.tmp_infect_qctag_inp_enc_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.INFECT_QCTAG_INP_ENC
(
    ENCOUNTER_ID, -- 就诊标识
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者信息标识
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    ADMITTED_AT, -- 入院时间
    DISCHARGED_AT, -- 出院时间
    STAT_DATE, -- 统计日期
    DEPT_ID, -- 科室标识
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    MAIN_DX_CODE, -- 主要诊断代码
    MAIN_DX_NO, -- 主要诊断编号
    MAIN_DX_NAME, -- 主要诊断名称
    DISCHARGE_OUTCOME_CODE, -- 出院转归代码
    DISCHARGE_OUTCOME_NO, -- 出院转归编号
    DISCHARGE_OUTCOME_NAME, -- 出院转归名称
    FLU_DIAG_FLAG, -- 流感诊断标志
    FLU_ANTIVIRAL_DRUG_FLAG, -- 使用抗流感病毒药物标志
    FLU_ANTIVIRAL_PREPATHPOS_FLAG, -- 抗流感病毒药物使用前病原学诊断阳性标志
    FLU_SEV_FLAG, -- 流感重症标志
    ABX_SYS_USE_FLAG, -- 住院全身抗菌药物使用标志
    DIARR_DIAG_FLAG, -- 感染性腹泻诊断标志
    DIARR_PATHPOS_FLAG, -- 感染性腹泻病原学诊断阳性标志
    FLUID_THER_FLAG, -- 行补液治疗标志
    ORS_USE_FLAG, -- 口服补液盐使用标志
    HCV_DIAG_FLAG, -- 丙肝诊断标志
    HCV_AB_FIRST_POS_FLAG, -- 首次检出HCV抗体阳性标志
    HCV_RNA_TEST_FLAG, -- 行HCV-RNA检测标志
    HCV_RNA_POS_FLAG, -- HCV-RNA阳性标志
    HCV_ANTIVIRAL_THER_FLAG, -- 丙肝抗病毒治疗标志
    ABX_SYSTEMIC_FLAG, -- 全身使用抗菌药物标志
    INP_DEATH_FLAG, -- 住院死亡标志
    CURRENT_STATUS, -- 当前记录状态
    HOSPITAL_AREA_ID, -- 院区标识
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 最后修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者信息标识
    f.FULL_NAME AS FULL_NAME, -- 姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.ADMITTED_AT AS ADMITTED_AT, -- 入院时间
    f.DISCHARGED_AT AS DISCHARGED_AT, -- 出院时间
    f.STAT_DATE AS STAT_DATE, -- 统计日期
    f.DEPT_ID AS DEPT_ID, -- 科室标识
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.MAIN_DX_CODE AS MAIN_DX_CODE, -- 主要诊断代码
    f.MAIN_DX_NO AS MAIN_DX_NO, -- 主要诊断编号
    f.MAIN_DX_NAME AS MAIN_DX_NAME, -- 主要诊断名称
    f.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE, -- 出院转归代码
    f.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO, -- 出院转归编号
    f.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME, -- 出院转归名称
    f.FLU_DIAG_FLAG AS FLU_DIAG_FLAG, -- 流感诊断标志
    f.FLU_ANTIVIRAL_DRUG_FLAG AS FLU_ANTIVIRAL_DRUG_FLAG, -- 使用抗流感病毒药物标志
    f.FLU_ANTIVIRAL_PREPATHPOS_FLAG AS FLU_ANTIVIRAL_PREPATHPOS_FLAG, -- 抗流感病毒药物使用前病原学诊断阳性标志
    f.FLU_SEV_FLAG AS FLU_SEV_FLAG, -- 流感重症标志
    f.ABX_SYS_USE_FLAG AS ABX_SYS_USE_FLAG, -- 住院全身抗菌药物使用标志
    f.DIARR_DIAG_FLAG AS DIARR_DIAG_FLAG, -- 感染性腹泻诊断标志
    f.DIARR_PATHPOS_FLAG AS DIARR_PATHPOS_FLAG, -- 感染性腹泻病原学诊断阳性标志
    f.FLUID_THER_FLAG AS FLUID_THER_FLAG, -- 行补液治疗标志
    f.ORS_USE_FLAG AS ORS_USE_FLAG, -- 口服补液盐使用标志
    f.HCV_DIAG_FLAG AS HCV_DIAG_FLAG, -- 丙肝诊断标志
    f.HCV_AB_FIRST_POS_FLAG AS HCV_AB_FIRST_POS_FLAG, -- 首次检出HCV抗体阳性标志
    f.HCV_RNA_TEST_FLAG AS HCV_RNA_TEST_FLAG, -- 行HCV-RNA检测标志
    f.HCV_RNA_POS_FLAG AS HCV_RNA_POS_FLAG, -- HCV-RNA阳性标志
    f.HCV_ANTIVIRAL_THER_FLAG AS HCV_ANTIVIRAL_THER_FLAG, -- 丙肝抗病毒治疗标志
    f.ABX_SYSTEMIC_FLAG AS ABX_SYSTEMIC_FLAG, -- 全身使用抗菌药物标志
    f.INP_DEATH_FLAG AS INP_DEATH_FLAG, -- 住院死亡标志
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
    coalesce(f.HOSPITAL_SOID,f.HOSP_SCOPE_SOID) AS  HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 逻辑删除
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 最后修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_infect_qctag_inp_enc_99_final f
;

