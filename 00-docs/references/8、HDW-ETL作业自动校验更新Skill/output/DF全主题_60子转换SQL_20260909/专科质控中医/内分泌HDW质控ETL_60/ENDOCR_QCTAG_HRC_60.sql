

-- ============================================================================
-- 00_main: 捕获增量范围内的内分泌科室维度 KEY
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_qctag_hrc_main;
CREATE TABLE tmp.tmp_endocr_qctag_hrc_main
(
    REPORT_DETAIL_ID VARCHAR(64),
    DEPT_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_endocr_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    DEPT_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(MD5(
        CAST(org.org_id AS VARCHAR)
        || '|'
        || COALESCE(CAST(org.hospital_soid AS VARCHAR), '')
    ) AS VARCHAR) AS REPORT_DETAIL_ID,
    CAST(org.org_id AS VARCHAR) AS DEPT_ID,
    COALESCE(CAST(orgb.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    COALESCE(CAST(orgb.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.organization org
LEFT JOIN public.basedata_organization orgb
    ON CAST(org.hospital_soid AS VARCHAR) = orgb.code
INNER JOIN ods_win60.organization_x_employee oxe
    ON oxe.org_id = org.org_id
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.employee_info ei
    ON ei.employee_id = oxe.employee_id
    AND COALESCE(CAST(ei.employment_status AS VARCHAR), '') IN ('152437')
    AND COALESCE(CAST(NULLIF(CAST(ei.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
WHERE
    CAST(COALESCE(org.org_name, '') AS VARCHAR) LIKE '%内分泌%'
    AND COALESCE(CAST(NULLIF(CAST(org.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
    AND (
        org.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR oxe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ei.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

-- ============================================================================
-- 01_base: 科室维度基础信息
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_qctag_hrc_01_base;
CREATE TABLE tmp.tmp_endocr_qctag_hrc_01_base
(
    REPORT_DETAIL_ID VARCHAR(64),
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(64),
    DEPT_NAME VARCHAR(128),
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE VARCHAR(32),
    IS_SYNC VARCHAR(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT VARCHAR(64),
    LOCAL_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_endocr_qctag_hrc_01_base
(
    REPORT_DETAIL_ID,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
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
    m.REPORT_DETAIL_ID,
    CAST(org.org_id AS VARCHAR) AS DEPT_ID,
    CAST(COALESCE(org.org_no, CAST(org.org_id AS VARCHAR)) AS VARCHAR) AS DEPT_NO,
    CAST(COALESCE(org.org_name, '') AS VARCHAR) AS DEPT_NAME,
    CAST(COALESCE(org.org_status, 1) AS VARCHAR) AS CURRENT_STATUS,
    COALESCE(CAST(org.hospital_soid AS VARCHAR), '1') AS HOSPITAL_AREA_ID,
    COALESCE(CAST(org.hospital_soid AS VARCHAR), '1') AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(org.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    org.lake_modified_at AS CREATED_AT,
    COALESCE(org.modified_at, org.lake_modified_at) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(org.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_endocr_qctag_hrc_main m
INNER JOIN ods_win60.organization org
    ON m.DEPT_ID = CAST(org.org_id AS VARCHAR)
;

-- ============================================================================
-- 02_doctor: 内分泌科室在岗医师标志
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_qctag_hrc_02_doctor;
CREATE TABLE tmp.tmp_endocr_qctag_hrc_02_doctor
(
    REPORT_DETAIL_ID VARCHAR(64),
    ENDO_DOCTOR_FLAG INT
);

INSERT INTO tmp.tmp_endocr_qctag_hrc_02_doctor
(
    REPORT_DETAIL_ID,
    ENDO_DOCTOR_FLAG
)
SELECT
    b.REPORT_DETAIL_ID,
    MAX(CASE
        WHEN CAST(COALESCE(ei.employee_specialty, '') AS VARCHAR) LIKE '%医师%'
          OR CAST(COALESCE(ei.employee_specialty, '') AS VARCHAR) LIKE '%医生%'
        THEN 1
        ELSE 0
    END) AS ENDO_DOCTOR_FLAG
FROM tmp.tmp_endocr_qctag_hrc_01_base b
INNER JOIN ods_win60.organization_x_employee oxe
    ON b.DEPT_ID = CAST(oxe.org_id AS VARCHAR)
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.employee_info ei
    ON ei.employee_id = oxe.employee_id
    AND COALESCE(CAST(ei.employment_status AS VARCHAR), '')IN ('152437')
    AND COALESCE(CAST(NULLIF(CAST(ei.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
GROUP BY b.REPORT_DETAIL_ID
;

-- ============================================================================
-- 03_nurse: 内分泌科室在岗护士标志
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_qctag_hrc_03_nurse;
CREATE TABLE tmp.tmp_endocr_qctag_hrc_03_nurse
(
    REPORT_DETAIL_ID VARCHAR(64),
    ENDO_NURSE_FLAG INT
);

INSERT INTO tmp.tmp_endocr_qctag_hrc_03_nurse
(
    REPORT_DETAIL_ID,
    ENDO_NURSE_FLAG
)
SELECT
    b.REPORT_DETAIL_ID,
    MAX(CASE
        WHEN CAST(COALESCE(ei.employee_specialty, '') AS VARCHAR) LIKE '%护士%'
          OR CAST(COALESCE(ei.employee_specialty, '') AS VARCHAR) LIKE '%护理%'
        THEN 1
        ELSE 0
    END) AS ENDO_NURSE_FLAG
FROM tmp.tmp_endocr_qctag_hrc_01_base b
INNER JOIN ods_win60.organization_x_employee oxe
    ON b.DEPT_ID = CAST(oxe.org_id AS VARCHAR)
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.employee_info ei
    ON ei.employee_id = oxe.employee_id
    AND COALESCE(CAST(ei.employment_status AS VARCHAR), '')IN ('152437')
    AND COALESCE(CAST(NULLIF(CAST(ei.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
GROUP BY b.REPORT_DETAIL_ID
;

-- ============================================================================
-- 04_clinic: 内分泌科室医师门诊出诊天数（近30天）
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_qctag_hrc_04_clinic;
CREATE TABLE tmp.tmp_endocr_qctag_hrc_04_clinic
(
    REPORT_DETAIL_ID VARCHAR(64),
    CLINIC_DAYS NUMERIC(9,2)
);

INSERT INTO tmp.tmp_endocr_qctag_hrc_04_clinic
(
    REPORT_DETAIL_ID,
    CLINIC_DAYS
)
SELECT
    b.REPORT_DETAIL_ID,
    COUNT(DISTINCT CAST(oe.visited_at AS DATE)) AS CLINIC_DAYS
FROM tmp.tmp_endocr_qctag_hrc_01_base b
INNER JOIN ods_win60.organization_x_employee oxe
    ON b.DEPT_ID = CAST(oxe.org_id AS VARCHAR)
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.employee_info ei
    ON ei.employee_id = oxe.employee_id
    AND COALESCE(CAST(ei.employment_status AS VARCHAR), '')IN ('152437')
    AND COALESCE(CAST(NULLIF(CAST(ei.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.outpatient_encounter oe
    ON oe.visited_doctor_id = ei.employee_id
LEFT JOIN public.basedata_organization oe_org
    ON CAST(oe.hospital_area_id AS VARCHAR) = oe_org.code
WHERE
    b.HOSPITAL_SOID = COALESCE(CAST(oe_org.id AS VARCHAR), '')
    AND CAST(oe.encounter_type_code AS VARCHAR) = '1000'
    AND oe.visited_at IS NOT NULL
    AND oe.visited_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY b.REPORT_DETAIL_ID
;

-- ============================================================================
-- 99_final: 目标表32列对齐
-- ============================================================================
DROP TABLE IF EXISTS tmp.tmp_endocr_qctag_hrc_99_final;
CREATE TABLE tmp.tmp_endocr_qctag_hrc_99_final
(
    REPORT_DETAIL_ID VARCHAR(64),
    STAT_DATE_AT VARCHAR(8),
    STAT_TYPE_NO VARCHAR(64),
    STAT_TYPE_NAME VARCHAR(128),
    STAT_SOURCE_NO VARCHAR(64),
    STAT_SOURCE_NAME VARCHAR(128),
    STAT_DAT_VER TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(64),
    DEPT_NAME VARCHAR(128),
    ENDO_DEPT_FLAG VARCHAR(16),
    ENDO_DOCTOR_FLAG VARCHAR(16),
    ENDO_NURSE_FLAG VARCHAR(16),
    CERT_VALID_FLAG VARCHAR(16),
    CLINIC_DAYS NUMERIC(9,2),
    ON_DUTY_FLAG VARCHAR(16),
    FIXED_DUTY_FLAG VARCHAR(16),
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE VARCHAR(32),
    IS_SYNC VARCHAR(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT VARCHAR(64),
    LOCAL_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_endocr_qctag_hrc_99_final
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    STAT_TYPE_NO,
    STAT_TYPE_NAME,
    STAT_SOURCE_NO,
    STAT_SOURCE_NAME,
    STAT_DAT_VER,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ENDO_DEPT_FLAG,
    ENDO_DOCTOR_FLAG,
    ENDO_NURSE_FLAG,
    CERT_VALID_FLAG,
    CLINIC_DAYS,
    ON_DUTY_FLAG,
    FIXED_DUTY_FLAG,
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
    b.REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE, 'YYYYMMDD') AS STAT_DATE_AT,
    'HRC' AS STAT_TYPE_NO,
    '人力资本' AS STAT_TYPE_NAME,
    'WIN60' AS STAT_SOURCE_NO,
    'Win60系统' AS STAT_SOURCE_NAME,
    CAST(clock_timestamp() AS TIMESTAMP) AS STAT_DAT_VER,
    b.DEPT_ID,
    b.DEPT_NO,
    b.DEPT_NAME,
    CASE
        WHEN b.DEPT_NAME LIKE '%内分泌%' THEN '98175'
        ELSE '98176'
    END AS ENDO_DEPT_FLAG,
    CASE
        WHEN COALESCE(d.ENDO_DOCTOR_FLAG, 0) > 0 THEN '98175'
        ELSE '98176'
    END AS ENDO_DOCTOR_FLAG,
    CASE
        WHEN COALESCE(n.ENDO_NURSE_FLAG, 0) > 0 THEN '98175'
        ELSE '98176'
    END AS ENDO_NURSE_FLAG,
    CASE
        WHEN COALESCE(b.IS_DEL, 0) = 0 THEN '98175'
        ELSE '98176'
    END AS CERT_VALID_FLAG,
    COALESCE(c.CLINIC_DAYS, 0) AS CLINIC_DAYS,
    CASE
        WHEN COALESCE(d.ENDO_DOCTOR_FLAG, 0) > 0
          OR COALESCE(n.ENDO_NURSE_FLAG, 0) > 0 THEN '98175'
        ELSE '98176'
    END AS ON_DUTY_FLAG,
    CASE
        WHEN COALESCE(c.CLINIC_DAYS, 0) >= 5 THEN '98175'
        ELSE '98176'
    END AS FIXED_DUTY_FLAG,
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
FROM tmp.tmp_endocr_qctag_hrc_01_base b
LEFT JOIN tmp.tmp_endocr_qctag_hrc_02_doctor d
    ON b.REPORT_DETAIL_ID = d.REPORT_DETAIL_ID
LEFT JOIN tmp.tmp_endocr_qctag_hrc_03_nurse n
    ON b.REPORT_DETAIL_ID = n.REPORT_DETAIL_ID
LEFT JOIN tmp.tmp_endocr_qctag_hrc_04_clinic c
    ON b.REPORT_DETAIL_ID = c.REPORT_DETAIL_ID
;

-- ============================================================================
-- UPSERT: DELETE by PK + INSERT 全列（增量覆盖，STAT_DATE_AT 为当日快照）
-- ============================================================================
DELETE FROM public.endocr_qctag_hrc t
USING tmp.tmp_endocr_qctag_hrc_99_final f
WHERE
    t.report_detail_id = f.report_detail_id
    AND t.sys_soid = f.sys_soid
    AND t.hosp_scope_soid = f.hosp_scope_soid
;

INSERT INTO public.endocr_qctag_hrc
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    STAT_TYPE_NO,
    STAT_TYPE_NAME,
    STAT_SOURCE_NO,
    STAT_SOURCE_NAME,
    STAT_DAT_VER,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ENDO_DEPT_FLAG,
    ENDO_DOCTOR_FLAG,
    ENDO_NURSE_FLAG,
    CERT_VALID_FLAG,
    CLINIC_DAYS,
    ON_DUTY_FLAG,
    FIXED_DUTY_FLAG,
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
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    STAT_TYPE_NO,
    STAT_TYPE_NAME,
    STAT_SOURCE_NO,
    STAT_SOURCE_NAME,
    CAST(STAT_DAT_VER AS TIMESTAMP) AS STAT_DAT_VER,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ENDO_DEPT_FLAG,
    ENDO_DOCTOR_FLAG,
    ENDO_NURSE_FLAG,
    CERT_VALID_FLAG,
    CLINIC_DAYS,
    ON_DUTY_FLAG,
    FIXED_DUTY_FLAG,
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
FROM tmp.tmp_endocr_qctag_hrc_99_final
;

