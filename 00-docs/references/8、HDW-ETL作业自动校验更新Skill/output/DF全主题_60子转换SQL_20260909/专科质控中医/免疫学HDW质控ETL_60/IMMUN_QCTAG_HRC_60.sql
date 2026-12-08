
-- ============================================================
-- 主临时表：增量 key 捕获（员工级别，按 REPORT_DETAIL_ID 聚合）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_qctag_hrc_main;

CREATE TABLE tmp.tmp_immun_qctag_hrc_main
(
    REPORT_DETAIL_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    DEPT_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_immun_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    EMPLOYEE_ID,
    HOSPITAL_SOID,
    DEPT_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(MD5(
        CAST(ei.employee_id AS VARCHAR)
        || COALESCE(CAST(ei.hospital_soid AS VARCHAR), '')
        || COALESCE(CAST(oxe.org_id AS VARCHAR), '')
    ) AS VARCHAR) AS REPORT_DETAIL_ID,
    CAST(ei.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    COALESCE(CAST(hosp.id AS VARCHAR), '1') AS HOSPITAL_SOID,
    COALESCE(CAST(oxe.org_id AS VARCHAR), '') AS DEPT_ID,
    COALESCE(CAST(scope_org.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.employee_info ei
INNER JOIN ods_win60.organization_x_employee oxe
    ON ei.employee_id = oxe.employee_id
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.organization org
    ON oxe.org_id = org.org_id
    AND (
        CAST(org.org_name AS VARCHAR) LIKE '%免疫%'
        OR CAST(org.org_name AS VARCHAR) LIKE '%风湿%'
        OR CAST(org.org_name AS VARCHAR) LIKE '%变态反应%'
    )
    AND COALESCE(CAST(NULLIF(CAST(org.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
LEFT JOIN public.basedata_organization hosp
    ON CAST(ei.hospital_soid AS VARCHAR) = hosp.code
LEFT JOIN public.basedata_organization scope_org
    ON CAST(oxe.hospital_soid AS VARCHAR) = scope_org.code
WHERE
    COALESCE(CAST(ei.employment_status AS VARCHAR), '') IN ('152437')
    AND COALESCE(CAST(NULLIF(CAST(ei.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
    AND (
        ei.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR oxe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR org.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

CREATE INDEX idx_tmp_immun_qctag_hrc_main_id
ON tmp.tmp_immun_qctag_hrc_main
(
    REPORT_DETAIL_ID
);

-- ============================================================
-- 01_base：人员基本信息 + 组织归属（列序匹配DB实际结构）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_qctag_hrc_01_base;

CREATE TABLE tmp.tmp_immun_qctag_hrc_01_base
(
    REPORT_DETAIL_ID VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(128),
    EMPL_TYPE_CODE VARCHAR(64),
    EMPL_TYPE_NO VARCHAR(64),
    EMPL_TYPE_NAME VARCHAR(128),
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(128),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    CURRENT_STATUS VARCHAR(64),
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

INSERT INTO tmp.tmp_immun_qctag_hrc_01_base
(
    REPORT_DETAIL_ID,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    EMPL_TYPE_NO,
    EMPL_TYPE_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    CURRENT_STATUS,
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
    CAST(ei.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    CAST(COALESCE(ei.employee_no, CAST(ei.employee_id AS VARCHAR)) AS VARCHAR) AS EMPLOYEE_NO,
    CAST(COALESCE(ei.employee_name, '') AS VARCHAR) AS EMPLOYEE_NAME,
    CAST(ei.employee_specialty AS VARCHAR) AS EMPL_TYPE_CODE,
    CAST(ei.employee_specialty AS VARCHAR) AS EMPL_TYPE_NO,
    CAST(ei.employee_specialty AS VARCHAR) AS EMPL_TYPE_NAME,
    CAST(org.org_id AS VARCHAR) AS DEPT_ID,
    CAST(org.org_no AS VARCHAR) AS DEPT_NO,
    CAST(org.org_name AS VARCHAR) AS DEPT_NAME,
    CAST(ei.hospital_soid AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ei.hospital_soid AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(ei.employment_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(COALESCE(NULLIF(CAST(ei.lake_del_flag AS VARCHAR), ''), '0') AS SMALLINT) AS IS_DEL,
    ei.lake_modified_at AS CREATED_AT,
    COALESCE(ei.modified_at, ei.lake_modified_at) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ei.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_immun_qctag_hrc_main m
INNER JOIN ods_win60.employee_info ei
    ON m.EMPLOYEE_ID = CAST(ei.employee_id AS VARCHAR)
INNER JOIN ods_win60.organization_x_employee oxe
    ON ei.employee_id = oxe.employee_id
    AND m.DEPT_ID = CAST(oxe.org_id AS VARCHAR)
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.organization org
    ON oxe.org_id = org.org_id
    AND COALESCE(CAST(NULLIF(CAST(org.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
;

CREATE INDEX idx_tmp_immun_qctag_hrc_01_key
ON tmp.tmp_immun_qctag_hrc_01_base
(
    REPORT_DETAIL_ID
);

-- ============================================================
-- 02_doctor：免疫科医师在岗标志
-- 判定：employee_specialty 包含医师/医生 AND 组织名称含免疫/风湿等关键词
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_qctag_hrc_02_doctor;

CREATE TABLE tmp.tmp_immun_qctag_hrc_02_doctor
(
    REPORT_DETAIL_ID VARCHAR(64),
    IMMU_DOCTOR_FLAG INT
);

INSERT INTO tmp.tmp_immun_qctag_hrc_02_doctor
(
    REPORT_DETAIL_ID,
    IMMU_DOCTOR_FLAG
)
SELECT
    b.REPORT_DETAIL_ID,
    MAX(CASE
        WHEN CAST(ei.employee_specialty AS VARCHAR) LIKE '%医师%'
            OR CAST(ei.employee_specialty AS VARCHAR) LIKE '%医生%'
        THEN 1 ELSE 0
    END) AS IMMU_DOCTOR_FLAG
FROM tmp.tmp_immun_qctag_hrc_01_base b
INNER JOIN ods_win60.employee_info ei
    ON b.EMPLOYEE_ID = CAST(ei.employee_id AS VARCHAR)
    AND COALESCE(CAST(ei.employment_status AS VARCHAR), '') IN ('152437')
    AND COALESCE(CAST(NULLIF(CAST(ei.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.organization_x_employee oxe
    ON ei.employee_id = oxe.employee_id
    AND b.DEPT_ID = CAST(oxe.org_id AS VARCHAR)
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.organization org
    ON oxe.org_id = org.org_id
    AND (
        CAST(org.org_name AS VARCHAR) LIKE '%免疫%'
        OR CAST(org.org_name AS VARCHAR) LIKE '%风湿%'
        OR CAST(org.org_name AS VARCHAR) LIKE '%变态反应%'
    )
    AND COALESCE(CAST(NULLIF(CAST(org.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
GROUP BY
    b.REPORT_DETAIL_ID
;

CREATE INDEX idx_tmp_immun_qctag_hrc_02_key
ON tmp.tmp_immun_qctag_hrc_02_doctor
(
    REPORT_DETAIL_ID
);

-- ============================================================
-- 03_nurse：免疫科护士在岗标志
-- 判定：employee_specialty 包含护士/护理 AND 组织名称含免疫/风湿等关键词
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_qctag_hrc_03_nurse;

CREATE TABLE tmp.tmp_immun_qctag_hrc_03_nurse
(
    REPORT_DETAIL_ID VARCHAR(64),
    IMMU_NURSE_FLAG INT
);

INSERT INTO tmp.tmp_immun_qctag_hrc_03_nurse
(
    REPORT_DETAIL_ID,
    IMMU_NURSE_FLAG
)
SELECT
    b.REPORT_DETAIL_ID,
    MAX(CASE
        WHEN CAST(ei.employee_specialty AS VARCHAR) LIKE '%护士%'
            OR CAST(ei.employee_specialty AS VARCHAR) LIKE '%护理%'
        THEN 1 ELSE 0
    END) AS IMMU_NURSE_FLAG
FROM tmp.tmp_immun_qctag_hrc_01_base b
INNER JOIN ods_win60.employee_info ei
    ON b.EMPLOYEE_ID = CAST(ei.employee_id AS VARCHAR)
    AND COALESCE(CAST(ei.employment_status AS VARCHAR), '') IN ('152437')
    AND COALESCE(CAST(NULLIF(CAST(ei.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.organization_x_employee oxe
    ON ei.employee_id = oxe.employee_id
    AND b.DEPT_ID = CAST(oxe.org_id AS VARCHAR)
    AND COALESCE(CAST(NULLIF(CAST(oxe.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
INNER JOIN ods_win60.organization org
    ON oxe.org_id = org.org_id
    AND (
        CAST(org.org_name AS VARCHAR) LIKE '%免疫%'
        OR CAST(org.org_name AS VARCHAR) LIKE '%风湿%'
        OR CAST(org.org_name AS VARCHAR) LIKE '%变态反应%'
    )
    AND COALESCE(CAST(NULLIF(CAST(org.is_del AS VARCHAR), '') AS NUMERIC), 0) = 0
GROUP BY
    b.REPORT_DETAIL_ID
;

CREATE INDEX idx_tmp_immun_qctag_hrc_03_key
ON tmp.tmp_immun_qctag_hrc_03_nurse
(
    REPORT_DETAIL_ID
);

-- ============================================================
-- 04_clinic：免疫科门诊出诊天数（按员工+组织维度统计）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_qctag_hrc_04_clinic;

CREATE TABLE tmp.tmp_immun_qctag_hrc_04_clinic
(
    REPORT_DETAIL_ID VARCHAR(64),
    CLINIC_DAYS NUMERIC(9,2)
);

INSERT INTO tmp.tmp_immun_qctag_hrc_04_clinic
(
    REPORT_DETAIL_ID,
    CLINIC_DAYS
)
SELECT
    b.REPORT_DETAIL_ID,
    COUNT(DISTINCT CAST(oe.visited_at AS DATE)) AS CLINIC_DAYS
FROM tmp.tmp_immun_qctag_hrc_01_base b
INNER JOIN ods_win60.outpatient_encounter oe
    ON b.EMPLOYEE_ID = CAST(oe.visited_doctor_id AS VARCHAR)
LEFT JOIN public.basedata_organization oe_org
    ON CAST(oe.hospital_area_id AS VARCHAR) = oe_org.code
WHERE
    b.HOSPITAL_SOID = COALESCE(CAST(oe_org.id AS VARCHAR), '')
    AND CAST(oe.encounter_type_code AS VARCHAR) = '1000'
    AND oe.visited_at IS NOT NULL
    AND oe.visited_at >= CURRENT_DATE - INTERVAL '30 days'
GROUP BY
    b.REPORT_DETAIL_ID
;

CREATE INDEX idx_tmp_immun_qctag_hrc_04_key
ON tmp.tmp_immun_qctag_hrc_04_clinic
(
    REPORT_DETAIL_ID
);

-- ============================================================
-- 99_final：最终汇总（列序与 public.IMMUN_QCTAG_HRC 完全对齐）
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_immun_qctag_hrc_99_final;

CREATE TABLE tmp.tmp_immun_qctag_hrc_99_final
(
    REPORT_DETAIL_ID VARCHAR(64),
    STAT_DATE_AT VARCHAR(8),
    STAT_TYPE_NO VARCHAR(64),
    STAT_TYPE_NAME VARCHAR(64),
    STAT_SOURCE_NO VARCHAR(64),
    STAT_SOURCE_NAME VARCHAR(64),
    STAT_DAT_VER TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(128),
    EMPL_TYPE_CODE VARCHAR(64),
    EMPL_TYPE_NO VARCHAR(64),
    EMPL_TYPE_NAME VARCHAR(128),
    IMMU_DOCTOR_FLAG VARCHAR(8),
    IMMU_NURSE_FLAG VARCHAR(8),
    CERT_VALID_FLAG VARCHAR(8),
    CLINIC_DAYS NUMERIC(9,2),
    ON_DUTY_FLAG VARCHAR(8),
    FIXED_DUTY_FLAG VARCHAR(8),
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

INSERT INTO tmp.tmp_immun_qctag_hrc_99_final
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
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    EMPL_TYPE_NO,
    EMPL_TYPE_NAME,
    IMMU_DOCTOR_FLAG,
    IMMU_NURSE_FLAG,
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
    m.REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE, 'YYYYMMDD') AS STAT_DATE_AT,
    'HRC' AS STAT_TYPE_NO,
    '人力资本' AS STAT_TYPE_NAME,
    'WIN60' AS STAT_SOURCE_NO,
    'Win60系统' AS STAT_SOURCE_NAME,
    clock_timestamp() AS STAT_DAT_VER,
    b.DEPT_ID,
    b.DEPT_NO,
    b.DEPT_NAME,
    b.EMPLOYEE_ID,
    b.EMPLOYEE_NO,
    b.EMPLOYEE_NAME,
    b.EMPL_TYPE_CODE,
    b.EMPL_TYPE_NO,
    b.EMPL_TYPE_NAME,
    CASE WHEN COALESCE(d.IMMU_DOCTOR_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS IMMU_DOCTOR_FLAG,
    CASE WHEN COALESCE(n.IMMU_NURSE_FLAG, 0) = 1 THEN '98175' ELSE '98176' END AS IMMU_NURSE_FLAG,
    '98176' AS CERT_VALID_FLAG,
    COALESCE(c.CLINIC_DAYS, 0) AS CLINIC_DAYS,
    CASE WHEN COALESCE(d.IMMU_DOCTOR_FLAG, 0) = 1 OR COALESCE(n.IMMU_NURSE_FLAG, 0) = 1
         THEN '98175' ELSE '98176' END AS ON_DUTY_FLAG,
    '98176' AS FIXED_DUTY_FLAG,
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
FROM tmp.tmp_immun_qctag_hrc_main m
INNER JOIN tmp.tmp_immun_qctag_hrc_01_base b
    ON m.REPORT_DETAIL_ID = b.REPORT_DETAIL_ID
LEFT JOIN tmp.tmp_immun_qctag_hrc_02_doctor d
    ON m.REPORT_DETAIL_ID = d.REPORT_DETAIL_ID
LEFT JOIN tmp.tmp_immun_qctag_hrc_03_nurse n
    ON m.REPORT_DETAIL_ID = n.REPORT_DETAIL_ID
LEFT JOIN tmp.tmp_immun_qctag_hrc_04_clinic c
    ON m.REPORT_DETAIL_ID = c.REPORT_DETAIL_ID
;

CREATE INDEX idx_tmp_immun_qctag_hrc_99_key
ON tmp.tmp_immun_qctag_hrc_99_final
(
    REPORT_DETAIL_ID
);

-- ============================================================
-- UPSERT：先删除再插入（INSERT 列序与 public.IMMUN_QCTAG_HRC 完全对齐）
-- ============================================================
DELETE FROM public.IMMUN_QCTAG_HRC t
USING tmp.tmp_immun_qctag_hrc_main m
WHERE
    t.REPORT_DETAIL_ID = m.REPORT_DETAIL_ID
    AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
    AND t.SYS_SOID = m.SYS_SOID
;

INSERT INTO public.IMMUN_QCTAG_HRC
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
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    EMPL_TYPE_NO,
    EMPL_TYPE_NAME,
    IMMU_DOCTOR_FLAG,
    IMMU_NURSE_FLAG,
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
    f.REPORT_DETAIL_ID,
    f.STAT_DATE_AT,
    f.STAT_TYPE_NO,
    f.STAT_TYPE_NAME,
    f.STAT_SOURCE_NO,
    f.STAT_SOURCE_NAME,
    f.STAT_DAT_VER,
    f.DEPT_ID,
    f.DEPT_NO,
    f.DEPT_NAME,
    f.EMPLOYEE_ID,
    f.EMPLOYEE_NO,
    f.EMPLOYEE_NAME,
    f.EMPL_TYPE_CODE,
    f.EMPL_TYPE_NO,
    f.EMPL_TYPE_NAME,
    f.IMMU_DOCTOR_FLAG,
    f.IMMU_NURSE_FLAG,
    f.CERT_VALID_FLAG,
    f.CLINIC_DAYS,
    f.ON_DUTY_FLAG,
    f.FIXED_DUTY_FLAG,
    f.CURRENT_STATUS,
    f.HOSPITAL_AREA_ID,
    f.HOSPITAL_AREA_NO,
    f.HOSP_SCOPE_SOID,
    f.HOSPITAL_SOID,
    f.SYS_SOID,
    f.IS_DEL,
    f.CREATED_AT,
    f.MODIFIED_AT,
    f.SYS_DATA_SOURCE,
    f.IS_SYNC,
    f.LOCAL_CREATED_AT,
    f.LOCAL_MODIFIED_AT,
    f.SOURCE_TABLE_CREATED_AT,
    f.LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_immun_qctag_hrc_99_final f
;
