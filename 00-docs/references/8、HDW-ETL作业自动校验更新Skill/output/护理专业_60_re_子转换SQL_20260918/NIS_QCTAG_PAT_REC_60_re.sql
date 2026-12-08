-- ============================================================
-- NIS_QCTAG_PAT_REC 护理专项_患者在院台账记录 HDW 抽取脚本
-- 目标表: public.nis_qctag_pat_rec
-- 主键: nis_pat_rec_id, sys_soid, hosp_scope_soid
-- 数据源: ods_win60.NST_RECORD / NST_ENCOUNTER / INPATIENT_ENCOUNTER / EMPLOYEE_INFO
--         / NIS_INSPECTION / NIS_CATHETER
-- 规则: 主临时表捕获增量(lake_modified_at >= ${TIMESTAMP})；
--       flag 98175=是/98176=否；母乳喂养按 DIET_DESC 关键词判定；
--       外周静脉通路(PVA)排除 PICC/CVC/中心静脉；新生儿标志按 NEWBORN_FLAG 转换。
-- ============================================================
-- ========== 01 主键增量捕获 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_pat_rec_main;

CREATE TABLE tmp.tmp_nis_qctag_pat_rec_main
(
    nis_pat_rec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    nst_record_id numeric
);

INSERT INTO tmp.tmp_nis_qctag_pat_rec_main
(
    nis_pat_rec_id,
    sys_soid,
    hosp_scope_soid,
    nst_record_id
)
SELECT DISTINCT
    TO_CHAR(r.NST_RECORD_DAY, 'YYYYMMDD')
        || '_' || COALESCE(r.NST_SHIFT_TYPE_CODE::text, 'NA')
        || '_' || COALESCE(ie.PERSON_ID::text, ne.ENCOUNTER_ID::text) AS nis_pat_rec_id,
    'WN_NMS' AS sys_soid,
    COALESCE(org.id, '1') AS hosp_scope_soid,
    r.NST_RECORD_ID AS nst_record_id
FROM ods_win60.NST_RECORD r
INNER JOIN ods_win60.NST_ENCOUNTER ne
    ON r.NST_RECORD_ID = ne.NST_RECORD_ID
    AND ne.IS_DEL = 0
LEFT JOIN ods_win60.INPATIENT_ENCOUNTER ie
    ON ne.ENCOUNTER_ID = ie.ENCOUNTER_ID
    AND ie.IS_DEL = 0
LEFT JOIN public.basedata_organization org
    ON CAST(r.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE r.IS_DEL = 0
  AND (
      r.lake_modified_at >= ${TIMESTAMP}
      OR ne.lake_modified_at >= ${TIMESTAMP}
      OR ie.lake_modified_at >= ${TIMESTAMP}
  )
;

CREATE INDEX idx_tmp_nis_qctag_pat_rec_main_key ON tmp.tmp_nis_qctag_pat_rec_main(nis_pat_rec_id, sys_soid, hosp_scope_soid);

-- ========== 辅助: 活跃导管及类型判断 ==========
DROP TABLE IF EXISTS tmp.tmp_pat_rec_active_catheter;

CREATE TABLE tmp.tmp_pat_rec_active_catheter
(
    encounter_id varchar(64),
    intubated_at timestamp,
    extubated_at timestamp,
    lake_modified_at timestamp,
    is_cvc integer,
    is_picc integer,
    is_catheter integer,
    is_tracheal_tube integer,
    is_gastro_catheter integer,
    is_gi_tube integer,
    is_pva integer
);

INSERT INTO tmp.tmp_pat_rec_active_catheter
(
    encounter_id,
    intubated_at,
    extubated_at,
    lake_modified_at,
    is_cvc,
    is_picc,
    is_catheter,
    is_tracheal_tube,
    is_gastro_catheter,
    is_gi_tube,
    is_pva
)
SELECT
    c.ENCOUNTER_ID,
    c.INTUBATED_AT,
    c.EXTUBATED_AT,
    c.lake_modified_at,
    CASE
        WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%CVC%'
          OR POSITION('中心静脉' IN c.NIS_CATHETER_NAME) > 0
          OR POSITION('中心静脉' IN c.CATHETER_TYPE_DESC) > 0 THEN 1
        ELSE 0
    END AS is_cvc,
    CASE
        WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%PICC%'
          OR UPPER(c.CATHETER_TYPE_DESC) LIKE '%PICC%' THEN 1
        ELSE 0
    END AS is_picc,
    CASE
        WHEN POSITION('导尿' IN c.NIS_CATHETER_NAME) > 0
          OR POSITION('导尿' IN c.CATHETER_TYPE_DESC) > 0 THEN 1
        ELSE 0
    END AS is_catheter,
    CASE
        WHEN POSITION('气管插管' IN c.NIS_CATHETER_NAME) > 0
          OR POSITION('气管插管' IN c.CATHETER_TYPE_DESC) > 0 THEN 1
        ELSE 0
    END AS is_tracheal_tube,
    CASE
        WHEN POSITION('胃肠' IN c.NIS_CATHETER_NAME) > 0
          OR POSITION('胃肠' IN c.CATHETER_TYPE_DESC) > 0
          OR POSITION('胃管' IN c.NIS_CATHETER_NAME) > 0
          OR POSITION('胃管' IN c.CATHETER_TYPE_DESC) > 0 THEN 1
        ELSE 0
    END AS is_gastro_catheter,
    CASE
        WHEN POSITION('胃肠减压' IN c.NIS_CATHETER_NAME) > 0
          OR POSITION('胃肠减压' IN c.CATHETER_TYPE_DESC) > 0 THEN 1
        ELSE 0
    END AS is_gi_tube,
    CASE
        WHEN (
              POSITION('外周静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
              OR POSITION('外周静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
              OR POSITION('留置针' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0
              OR POSITION('留置针' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0
              OR POSITION('外周' IN COALESCE(c.PRUNCTURE_VEIN_DESC, '')) > 0
              OR UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) LIKE '%PIV%'
              OR UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) LIKE '%PIV%'
            )
            AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%PICC%'
            AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%PICC%'
            AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%CVC%'
            AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%CVC%'
            AND POSITION('中心静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0
            AND POSITION('中心静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) = 0 THEN 1
        ELSE 0
    END AS is_pva
FROM ods_win60.NIS_CATHETER c
WHERE c.IS_DEL = 0
;

-- ========== 辅助: 每就诊最新护理评估 ==========
DROP TABLE IF EXISTS tmp.tmp_pat_rec_latest_inspection;

CREATE TABLE tmp.tmp_pat_rec_latest_inspection
(
    encounter_id numeric,
    nis_inspection_id numeric,
    nurs_lv_code numeric,
    inspected_at timestamp,
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_pat_rec_latest_inspection
(
    encounter_id,
    nis_inspection_id,
    nurs_lv_code,
    inspected_at,
    lake_modified_at
)
SELECT DISTINCT ON (i.ENCOUNTER_ID)
    i.ENCOUNTER_ID,
    i.NIS_INSPECTION_ID,
    i.NURS_LV_CODE,
    i.INSPECTED_AT,
    i.lake_modified_at
FROM ods_win60.NIS_INSPECTION i
WHERE i.IS_DEL = 0
ORDER BY i.ENCOUNTER_ID, i.INSPECTED_AT DESC, i.NIS_INSPECTION_ID DESC
;

-- ========== 辅助: 就诊级母乳喂养判定（直接聚合，无派生表） ==========
DROP TABLE IF EXISTS tmp.tmp_pat_rec_breast_feed;

CREATE TABLE tmp.tmp_pat_rec_breast_feed
(
    encounter_id varchar(64),
    adm_breast_feed_flag varchar(8),
    hosp_breast_feed_flag varchar(8),
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_pat_rec_breast_feed
(
    encounter_id,
    adm_breast_feed_flag,
    hosp_breast_feed_flag,
    lake_modified_at
)
SELECT
    ne.ENCOUNTER_ID,
    CASE
        WHEN (ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY ASC, ne.NST_ENCOUNTER_ID ASC))[1] IS NULL
          OR BTRIM((ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY ASC, ne.NST_ENCOUNTER_ID ASC))[1]) = '' THEN NULL
        WHEN POSITION('母乳' IN (ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY ASC, ne.NST_ENCOUNTER_ID ASC))[1]) > 0 THEN '98175'
        ELSE '98176'
    END AS adm_breast_feed_flag,
    CASE
        WHEN (ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY DESC, ne.NST_ENCOUNTER_ID DESC))[1] IS NULL
          OR BTRIM((ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY DESC, ne.NST_ENCOUNTER_ID DESC))[1]) = '' THEN NULL
        WHEN POSITION('母乳' IN (ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY DESC, ne.NST_ENCOUNTER_ID DESC))[1]) > 0 THEN '98175'
        ELSE '98176'
    END AS hosp_breast_feed_flag,
    MAX(ne.lake_modified_at) AS lake_modified_at
FROM ods_win60.NST_ENCOUNTER ne
INNER JOIN ods_win60.NST_RECORD r
    ON r.NST_RECORD_ID = ne.NST_RECORD_ID
    AND r.IS_DEL = 0
WHERE ne.IS_DEL = 0
  AND ne.ENCOUNTER_ID IS NOT NULL
GROUP BY ne.ENCOUNTER_ID
;

-- ========== 01 业务宽表（从 main 驱动） ==========
DROP TABLE IF EXISTS tmp.tmp_pat_rec_base;

CREATE TABLE tmp.tmp_pat_rec_base
(
    nis_pat_rec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    nst_record_day date,
    nst_shift_type_code varchar(64),
    nst_shift_item_name varchar(64),
    encounter_id varchar(64),
    person_id varchar(64),
    encounter_type_code varchar(64),
    ne_admitted_at timestamp,
    ne_admitted_to_ward_at timestamp,
    ne_discharged_from_ward_at timestamp,
    ne_discharged_from_hospital_at timestamp,
    ne_current_ward_id varchar(64),
    ne_current_ward_name varchar(64),
    ne_current_dept_id varchar(64),
    ne_current_dept_name varchar(64),
    ne_bed_no varchar(32),
    responsible_nurse_id varchar(64),
    responsible_nurse_name varchar(64),
    nst_encounter_tags varchar(2000),
    nst_encounter_content varchar(2000),
    ie_admitted_at timestamp,
    ie_admitted_to_ward_at timestamp,
    ie_discharged_from_ward_at timestamp,
    ie_discharged_from_hospital_at timestamp,
    ie_current_ward_id varchar(64),
    ie_current_ward_no varchar(32),
    ie_current_ward_name varchar(64),
    ie_current_dept_id varchar(64),
    ie_current_dept_no varchar(32),
    ie_current_dept_name varchar(64),
    ie_inpat_bed_service_id varchar(64),
    ie_bed_no varchar(32),
    nurs_lv_code varchar(64),
    employee_no varchar(64),
    employee_name varchar(64),
    hospital_soid varchar(64),
    newborn_flag integer,
    birth_at timestamp,
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_pat_rec_base
(
    nis_pat_rec_id,
    sys_soid,
    hosp_scope_soid,
    nst_record_day,
    nst_shift_type_code,
    nst_shift_item_name,
    encounter_id,
    person_id,
    encounter_type_code,
    ne_admitted_at,
    ne_admitted_to_ward_at,
    ne_discharged_from_ward_at,
    ne_discharged_from_hospital_at,
    ne_current_ward_id,
    ne_current_ward_name,
    ne_current_dept_id,
    ne_current_dept_name,
    ne_bed_no,
    responsible_nurse_id,
    responsible_nurse_name,
    nst_encounter_tags,
    nst_encounter_content,
    ie_admitted_at,
    ie_admitted_to_ward_at,
    ie_discharged_from_ward_at,
    ie_discharged_from_hospital_at,
    ie_current_ward_id,
    ie_current_ward_no,
    ie_current_ward_name,
    ie_current_dept_id,
    ie_current_dept_no,
    ie_current_dept_name,
    ie_inpat_bed_service_id,
    ie_bed_no,
    nurs_lv_code,
    employee_no,
    employee_name,
    hospital_soid,
    newborn_flag,
    birth_at,
    lake_modified_at
)
SELECT
    m.nis_pat_rec_id,
    m.sys_soid,
    m.hosp_scope_soid,
    r.NST_RECORD_DAY,
    r.NST_SHIFT_TYPE_CODE,
    r.NST_SHIFT_ITEM_NAME,
    ne.ENCOUNTER_ID,
    ie.PERSON_ID,
    ie.ENCOUNTER_TYPE_CODE,
    ne.ADMITTED_AT,
    ne.ADMITTED_TO_WARD_AT,
    ne.DISCHARGED_FROM_WARD_AT,
    ne.DISCHARGED_FROM_HOSPITAL_AT,
    ne.CURRENT_WARD_ID,
    ne.CURRENT_WARD_NAME,
    ne.CURRENT_DEPT_ID,
    ne.CURRENT_DEPT_NAME,
    ne.BED_NO,
    ne.RESPONSIBLE_NURSE_ID,
    ne.RESPONSIBLE_NURSE_NAME,
    SUBSTR(COALESCE(ne.NST_ENCOUNTER_TAGS, ''), 1, 2000),
    SUBSTR(COALESCE(ne.NST_ENCOUNTER_CONTENT, ''), 1, 2000),
    ie.ADMITTED_AT,
    ie.ADMITTED_TO_WARD_AT,
    ie.DISCHARGED_FROM_WARD_AT,
    ie.DISCHARGED_FROM_HOSPITAL_AT,
    ie.CURRENT_WARD_ID,
    ie.CURRENT_WARD_NO,
    ie.CURRENT_WARD_NAME,
    ie.CURRENT_DEPT_ID,
    ie.CURRENT_DEPT_NO,
    ie.CURRENT_DEPT_NAME,
    ie.INPAT_BED_SERVICE_ID,
    ie.BED_NO,
    li.NURS_LV_CODE,
    emp.EMPLOYEE_NO,
    emp.EMPLOYEE_NAME,
    r.hospital_soid,
    ne.NEWBORN_FLAG,
    ne.BIRTH_AT,
    r.lake_modified_at
FROM tmp.tmp_nis_qctag_pat_rec_main m
INNER JOIN ods_win60.NST_RECORD r
    ON m.nst_record_id = r.NST_RECORD_ID
    AND r.IS_DEL = 0
INNER JOIN ods_win60.NST_ENCOUNTER ne
    ON r.NST_RECORD_ID = ne.NST_RECORD_ID
    AND ne.IS_DEL = 0
LEFT JOIN ods_win60.INPATIENT_ENCOUNTER ie
    ON ne.ENCOUNTER_ID = ie.ENCOUNTER_ID
    AND ie.IS_DEL = 0
LEFT JOIN ods_win60.EMPLOYEE_INFO emp
    ON ne.RESPONSIBLE_NURSE_ID = emp.EMPLOYEE_ID
    AND emp.IS_DEL = 0
LEFT JOIN tmp.tmp_pat_rec_latest_inspection li
    ON ne.ENCOUNTER_ID = li.ENCOUNTER_ID
;

CREATE INDEX idx_tmp_pat_rec_base_key ON tmp.tmp_pat_rec_base(nis_pat_rec_id, sys_soid, hosp_scope_soid);

-- ========== 01 导管相关标志（EXISTS 判定） ==========
DROP TABLE IF EXISTS tmp.tmp_pat_rec_assessment;

CREATE TABLE tmp.tmp_pat_rec_assessment
(
    nis_pat_rec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    nst_record_day date,
    encounter_id varchar(64),
    cvc_flag varchar(8),
    picc_flag varchar(8),
    catheter_flag varchar(8),
    tracheal_tube_flag varchar(8),
    gastro_catheter_flag varchar(8),
    gi_tube_flag varchar(8),
    pva_flag varchar(8),
    breast_feed_lake_modified_at timestamp
);

INSERT INTO tmp.tmp_pat_rec_assessment
(
    nis_pat_rec_id,
    sys_soid,
    hosp_scope_soid,
    nst_record_day,
    encounter_id,
    cvc_flag,
    picc_flag,
    catheter_flag,
    tracheal_tube_flag,
    gastro_catheter_flag,
    gi_tube_flag,
    pva_flag,
    breast_feed_lake_modified_at
)
SELECT
    b.nis_pat_rec_id,
    b.sys_soid,
    b.hosp_scope_soid,
    b.nst_record_day,
    b.encounter_id,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM tmp.tmp_pat_rec_active_catheter c
            WHERE c.ENCOUNTER_ID = b.encounter_id
              AND c.INTUBATED_AT < DATE_TRUNC('day', b.nst_record_day) + INTERVAL '1 day'
              AND (c.EXTUBATED_AT IS NULL OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.nst_record_day))
              AND c.IS_CVC = 1
        ) THEN '98175'
        ELSE '98176'
    END AS cvc_flag,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM tmp.tmp_pat_rec_active_catheter c
            WHERE c.ENCOUNTER_ID = b.encounter_id
              AND c.INTUBATED_AT < DATE_TRUNC('day', b.nst_record_day) + INTERVAL '1 day'
              AND (c.EXTUBATED_AT IS NULL OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.nst_record_day))
              AND c.IS_PICC = 1
        ) THEN '98175'
        ELSE '98176'
    END AS picc_flag,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM tmp.tmp_pat_rec_active_catheter c
            WHERE c.ENCOUNTER_ID = b.encounter_id
              AND c.INTUBATED_AT < DATE_TRUNC('day', b.nst_record_day) + INTERVAL '1 day'
              AND (c.EXTUBATED_AT IS NULL OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.nst_record_day))
              AND c.IS_CATHETER = 1
        ) THEN '98175'
        ELSE '98176'
    END AS catheter_flag,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM tmp.tmp_pat_rec_active_catheter c
            WHERE c.ENCOUNTER_ID = b.encounter_id
              AND c.INTUBATED_AT < DATE_TRUNC('day', b.nst_record_day) + INTERVAL '1 day'
              AND (c.EXTUBATED_AT IS NULL OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.nst_record_day))
              AND c.IS_TRACHEAL_TUBE = 1
        ) THEN '98175'
        ELSE '98176'
    END AS tracheal_tube_flag,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM tmp.tmp_pat_rec_active_catheter c
            WHERE c.ENCOUNTER_ID = b.encounter_id
              AND c.INTUBATED_AT < DATE_TRUNC('day', b.nst_record_day) + INTERVAL '1 day'
              AND (c.EXTUBATED_AT IS NULL OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.nst_record_day))
              AND c.IS_GASTRO_CATHETER = 1
        ) THEN '98175'
        ELSE '98176'
    END AS gastro_catheter_flag,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM tmp.tmp_pat_rec_active_catheter c
            WHERE c.ENCOUNTER_ID = b.encounter_id
              AND c.INTUBATED_AT < DATE_TRUNC('day', b.nst_record_day) + INTERVAL '1 day'
              AND (c.EXTUBATED_AT IS NULL OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.nst_record_day))
              AND c.IS_GI_TUBE = 1
        ) THEN '98175'
        ELSE '98176'
    END AS gi_tube_flag,
    CASE
        WHEN EXISTS (
            SELECT 1
            FROM tmp.tmp_pat_rec_active_catheter c
            WHERE c.ENCOUNTER_ID = b.encounter_id
              AND c.INTUBATED_AT < DATE_TRUNC('day', b.nst_record_day) + INTERVAL '1 day'
              AND (c.EXTUBATED_AT IS NULL OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.nst_record_day))
              AND c.IS_PVA = 1
        ) THEN '98175'
        ELSE '98176'
    END AS pva_flag,
    bf.lake_modified_at
FROM tmp.tmp_pat_rec_base b
LEFT JOIN tmp.tmp_pat_rec_breast_feed bf
    ON b.encounter_id = bf.encounter_id
;

CREATE INDEX idx_tmp_pat_rec_assessment_key ON tmp.tmp_pat_rec_assessment(nis_pat_rec_id, sys_soid, hosp_scope_soid);

-- ========== 99 最终宽表（就诊类型经 value_set 转换） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_pat_rec_99_final;

CREATE TABLE tmp.tmp_nis_qctag_pat_rec_99_final
(
    nis_pat_rec_id varchar(64),
    rec_date timestamp,
    shift_type_code varchar(64),
    shift_type_no varchar(64),
    shift_type_name varchar(64),
    person_id varchar(64),
    newborn_flag varchar(8),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    admitted_flag varchar(8),
    admitted_to_ward_flag varchar(8),
    discharge_flag varchar(8),
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    bed_id varchar(64),
    bed_no varchar(32),
    nurs_level_code varchar(64),
    nurs_level_no varchar(32),
    nurs_level_name varchar(64),
    nurse_id varchar(64),
    nurse_no varchar(64),
    nurse_name varchar(128),
    cvc_flag varchar(8),
    picc_flag varchar(8),
    catheter_flag varchar(8),
    ventilator_flag varchar(8),
    tracheal_tube_flag varchar(8),
    gastro_catheter_flag varchar(8),
    gi_tube_flag varchar(8),
    physical_restraint_flag varchar(8),
    age_le6m_flag varchar(8),
    adm_breast_feed_flag varchar(8),
    hosp_breast_feed_flag varchar(8),
    pva_flag varchar(8),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp,
    local_modified_at timestamp,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_pat_rec_99_final
(
    nis_pat_rec_id,
    rec_date,
    shift_type_code,
    shift_type_no,
    shift_type_name,
    person_id,
    newborn_flag,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    admitted_flag,
    admitted_to_ward_flag,
    discharge_flag,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    bed_id,
    bed_no,
    nurs_level_code,
    nurs_level_no,
    nurs_level_name,
    nurse_id,
    nurse_no,
    nurse_name,
    cvc_flag,
    picc_flag,
    catheter_flag,
    ventilator_flag,
    tracheal_tube_flag,
    gastro_catheter_flag,
    gi_tube_flag,
    physical_restraint_flag,
    age_le6m_flag,
    adm_breast_feed_flag,
    hosp_breast_feed_flag,
    pva_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT DISTINCT ON (b.nis_pat_rec_id, b.sys_soid, b.hosp_scope_soid)
    b.nis_pat_rec_id,
    b.nst_record_day::timestamp AS rec_date,
    b.nst_shift_type_code AS shift_type_code,
    CASE
        WHEN b.nst_shift_type_code = '399549209' THEN '1'
        WHEN b.nst_shift_type_code = '399549211' THEN '2'
        ELSE b.nst_shift_type_code
    END AS shift_type_no,
    CASE
        WHEN b.nst_shift_type_code = '399549209' THEN '白班'
        WHEN b.nst_shift_type_code = '399549211' THEN '夜班'
        ELSE COALESCE(b.nst_shift_item_name, b.nst_shift_type_code)
    END AS shift_type_name,
    b.person_id AS person_id,
    CASE
        WHEN b.newborn_flag = 1 THEN '98175'
        WHEN b.newborn_flag = 0 THEN '98176'
        ELSE NULL
    END AS newborn_flag,
    b.encounter_id AS encounter_id,
    b.encounter_type_code AS encounter_type_code,
    etvs.value_no AS encounter_type_no,
    etvs.value_desc AS encounter_type_name,
    CASE
        WHEN DATE_TRUNC('day', COALESCE(b.ne_admitted_at, b.ie_admitted_at)) = DATE_TRUNC('day', b.nst_record_day) THEN '98175'
        ELSE '98176'
    END AS admitted_flag,
    CASE
        WHEN DATE_TRUNC('day', COALESCE(b.ne_admitted_to_ward_at, b.ie_admitted_to_ward_at)) = DATE_TRUNC('day', b.nst_record_day) THEN '98175'
        ELSE '98176'
    END AS admitted_to_ward_flag,
    CASE
        WHEN DATE_TRUNC('day', COALESCE(b.ne_discharged_from_ward_at, b.ne_discharged_from_hospital_at, b.ie_discharged_from_ward_at, b.ie_discharged_from_hospital_at)) = DATE_TRUNC('day', b.nst_record_day) THEN '98175'
        ELSE '98176'
    END AS discharge_flag,
    COALESCE(b.ne_current_ward_id, b.ie_current_ward_id) AS ward_id,
    COALESCE(b.ie_current_ward_no, b.ne_current_ward_id) AS ward_no,
    COALESCE(b.ne_current_ward_name, b.ie_current_ward_name) AS ward_name,
    COALESCE(b.ne_current_dept_id, b.ie_current_dept_id) AS dept_id,
    COALESCE(b.ie_current_dept_no, b.ne_current_dept_id) AS dept_no,
    COALESCE(b.ne_current_dept_name, b.ie_current_dept_name) AS dept_name,
    b.ie_inpat_bed_service_id AS bed_id,
    COALESCE(b.ne_bed_no, b.ie_bed_no) AS bed_no,
    b.nurs_lv_code AS nurs_level_code,
    CASE
        WHEN b.nurs_lv_code = '64952' THEN '1'
        WHEN b.nurs_lv_code = '136886' THEN '2'
        WHEN b.nurs_lv_code = '136887' THEN '3'
        WHEN b.nurs_lv_code = '136888' THEN '4'
        ELSE b.nurs_lv_code
    END AS nurs_level_no,
    CASE
        WHEN b.nurs_lv_code = '64952' THEN '特级护理'
        WHEN b.nurs_lv_code = '136886' THEN '一级护理'
        WHEN b.nurs_lv_code = '136887' THEN '二级护理'
        WHEN b.nurs_lv_code = '136888' THEN '三级护理'
        ELSE NULL
    END AS nurs_level_name,
    b.responsible_nurse_id AS nurse_id,
    b.employee_no AS nurse_no,
    COALESCE(b.employee_name, b.responsible_nurse_name) AS nurse_name,
    f.cvc_flag,
    f.picc_flag,
    f.catheter_flag,
    CASE
        WHEN POSITION('呼吸机' IN COALESCE(b.nst_encounter_tags, '')) > 0
          OR POSITION('呼吸机' IN COALESCE(b.nst_encounter_content, '')) > 0 THEN '98175'
        ELSE '98176'
    END AS ventilator_flag,
    f.tracheal_tube_flag,
    f.gastro_catheter_flag,
    f.gi_tube_flag,
    CASE
        WHEN POSITION('身体约束' IN COALESCE(b.nst_encounter_tags, '')) > 0
          OR POSITION('身体约束' IN COALESCE(b.nst_encounter_content, '')) > 0
          OR POSITION('约束' IN COALESCE(b.nst_encounter_tags, '')) > 0
          OR POSITION('约束' IN COALESCE(b.nst_encounter_content, '')) > 0 THEN '98175'
        ELSE '98176'
    END AS physical_restraint_flag,
    CASE
        WHEN b.birth_at IS NULL THEN NULL
        WHEN COALESCE(b.ne_admitted_at, b.ie_admitted_at) IS NULL THEN NULL
        WHEN b.birth_at > COALESCE(b.ne_admitted_at, b.ie_admitted_at) - INTERVAL '6 month' THEN '98175'
        ELSE '98176'
    END AS age_le6m_flag,
    bf.adm_breast_feed_flag,
    bf.hosp_breast_feed_flag,
    f.pva_flag,
    '1' AS current_status,
    b.hosp_scope_soid,
    org.id AS hospital_soid,
    b.sys_soid,
    0 AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    'NIS_PAT_REC' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    b.lake_modified_at::varchar AS source_table_created_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at
FROM tmp.tmp_pat_rec_base b
INNER JOIN tmp.tmp_nis_qctag_pat_rec_main m
    ON b.nis_pat_rec_id = m.nis_pat_rec_id
    AND b.sys_soid = m.sys_soid
    AND b.hosp_scope_soid = m.hosp_scope_soid
LEFT JOIN tmp.tmp_pat_rec_assessment f
    ON b.nis_pat_rec_id = f.nis_pat_rec_id
LEFT JOIN tmp.tmp_pat_rec_breast_feed bf
    ON b.encounter_id = bf.encounter_id
LEFT JOIN public.basedata_organization org
    ON CAST(b.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
LEFT JOIN public.value_set etvs
    ON CAST(b.encounter_type_code AS VARCHAR) = etvs.value_id
ORDER BY b.nis_pat_rec_id, b.sys_soid, b.hosp_scope_soid
;

-- ========== DELETE + INSERT ==========
DELETE FROM public.nis_qctag_pat_rec t
USING tmp.tmp_nis_qctag_pat_rec_main m
WHERE
    t.nis_pat_rec_id = m.nis_pat_rec_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.nis_qctag_pat_rec
(
    nis_pat_rec_id,
    rec_date,
    shift_type_code,
    shift_type_no,
    shift_type_name,
    person_id,
    newborn_flag,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    admitted_flag,
    admitted_to_ward_flag,
    discharge_flag,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    bed_id,
    bed_no,
    nurs_level_code,
    nurs_level_no,
    nurs_level_name,
    nurse_id,
    nurse_no,
    nurse_name,
    cvc_flag,
    picc_flag,
    catheter_flag,
    ventilator_flag,
    tracheal_tube_flag,
    gastro_catheter_flag,
    gi_tube_flag,
    physical_restraint_flag,
    age_le6m_flag,
    adm_breast_feed_flag,
    hosp_breast_feed_flag,
    pva_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT
    f.nis_pat_rec_id,
    f.rec_date,
    f.shift_type_code,
    f.shift_type_no,
    f.shift_type_name,
    f.person_id,
    f.newborn_flag,
    f.encounter_id,
    f.encounter_type_code,
    f.encounter_type_no,
    f.encounter_type_name,
    f.admitted_flag,
    f.admitted_to_ward_flag,
    f.discharge_flag,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.bed_id,
    f.bed_no,
    f.nurs_level_code,
    f.nurs_level_no,
    f.nurs_level_name,
    f.nurse_id,
    f.nurse_no,
    f.nurse_name,
    f.cvc_flag,
    f.picc_flag,
    f.catheter_flag,
    f.ventilator_flag,
    f.tracheal_tube_flag,
    f.gastro_catheter_flag,
    f.gi_tube_flag,
    f.physical_restraint_flag,
    f.age_le6m_flag,
    f.adm_breast_feed_flag,
    f.hosp_breast_feed_flag,
    f.pva_flag,
    f.current_status,
    f.hosp_scope_soid,
    f.hospital_soid,
    f.sys_soid,
    f.is_del,
    f.created_at,
    f.modified_at,
    f.sys_data_source,
    f.is_sync,
    f.local_created_at,
    f.local_modified_at,
    f.source_table_created_at,
    f.local_table_created_at
FROM tmp.tmp_nis_qctag_pat_rec_99_final f
;

-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_pat_rec_active_catheter;

DROP TABLE IF EXISTS tmp.tmp_pat_rec_latest_inspection;

DROP TABLE IF EXISTS tmp.tmp_pat_rec_breast_feed;

DROP TABLE IF EXISTS tmp.tmp_pat_rec_base;

DROP TABLE IF EXISTS tmp.tmp_pat_rec_assessment;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_pat_rec_99_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_pat_rec_main;

