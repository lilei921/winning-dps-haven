-- ============================================================
-- NIS_QCTAG_HRC_TURNOVER 护理专业质控 HDW 抽取脚本
-- 目标表：public.nis_qctag_hrc_turnover
-- 源库：按 ods_table_manifest.md 和 source-schema-routing.md 路由
-- 目标库：public
-- 规则：使用 tmp.tmp_nis_qctag_hrc_turnover_main 捕获增量主键，使用 tmp.tmp_nis_qctag_hrc_turnover_final 暂存目标数据，最终按主键删除后插入
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_main;

CREATE TABLE tmp.tmp_nis_qctag_hrc_turnover_main
(
    nis_hrc_turnover_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_turnover_main
(
    nis_hrc_turnover_id,
    sys_soid,
    hosp_scope_soid
)
SELECT DISTINCT
    f.nis_hrc_turnover_id,
    f.sys_soid,
    f.hosp_scope_soid
FROM (
SELECT
    t.turnover_id AS nis_hrc_turnover_id,
    'WN_NIS' AS sys_soid,
    bop.id AS hosp_scope_soid,
    t.lake_modified_at AS lake_modified_at
FROM (
SELECT
    'LEAVE_' || l.leave_id AS turnover_id,
    l.emp_id AS employee_id,
    e.emp_no AS employee_no,
    e.emp_name AS employee_name,
    NULL AS ward_id,
    NULL AS ward_no,
    NULL AS ward_name,
    NULL AS dept_id,
    e.dept_code AS dept_no,
    e.dept_name AS dept_name,
    '98175' AS nurse_resign_flag,  
    l.leave_at::date AS turnover_at,
    l.leave_reason AS turnover_reason,
    l.hosp_code AS hospital_code,
    l.lake_modified_at,
    l.lake_del_flag,
    'LEAVE' AS turnover_type
FROM ods_nms.nsqi_nhrs_employee_leave l
LEFT JOIN ods_nms.nsqi_nhrs_employee e ON l.emp_id = e.emp_id AND l.hosp_code = e.hosp_code
WHERE l.lake_del_flag = 0
UNION ALL
SELECT
    'ALLOC_' || a.allocation_id AS turnover_id,
    a.emp_id AS employee_id,
    a.emp_no AS employee_no,
    a.emp_name AS employee_name,
    a.ward_to_code AS ward_id,
    a.ward_to_code AS ward_no,
    NULL AS ward_name,
    NULL AS dept_id,
    a.dept_to_code AS dept_no,
    NULL AS dept_name,
    '98176' AS nurse_resign_flag,  
    a.allocation_at::date AS turnover_at,
    '调配' AS turnover_reason,
    a.hosp_code AS hospital_code,
    a.lake_modified_at,
    a.lake_del_flag,
    'ALLOC' AS turnover_type
FROM ods_nms.nsqi_nhrs_employee_allocation a
WHERE a.lake_del_flag = 0
) t
INNER JOIN public.basedata_organization bop ON t.hospital_code = bop.code
) f
;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_final;

CREATE TABLE tmp.tmp_nis_qctag_hrc_turnover_final
(
    nis_hrc_turnover_id varchar(64),
    employee_id varchar(64),
    employee_no varchar(64),
    employee_name varchar(128),
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    nurse_resign_flag varchar(8),
    turnover_at date,
    turnover_reason varchar(128),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    local_table_created_at varchar(64),
    source_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_turnover_final
(
    nis_hrc_turnover_id,
    employee_id,
    employee_no,
    employee_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    nurse_resign_flag,
    turnover_at,
    turnover_reason,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
    source_table_created_at
)
SELECT
    f.nis_hrc_turnover_id,
    f.employee_id,
    f.employee_no,
    f.employee_name,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.nurse_resign_flag,
    f.turnover_at,
    f.turnover_reason,
    f.current_status,
    f.hosp_scope_soid,
    f.hospital_soid,
    f.sys_soid,
    f.is_del,
    f.created_at,
    f.modified_at,
    f.local_table_created_at,
    f.source_table_created_at
FROM (
SELECT
    t.turnover_id AS nis_hrc_turnover_id,
    COALESCE(t.employee_id, '') AS employee_id,
    t.employee_no AS employee_no,
    t.employee_name AS employee_name,
    t.ward_id AS ward_id,
    COALESCE(t.ward_no, '') AS ward_no,
    t.ward_name AS ward_name,
    t.dept_id AS dept_id,
    COALESCE(t.dept_no, '') AS dept_no,
    COALESCE(t.dept_name, '') AS dept_name,
    COALESCE(t.nurse_resign_flag, '98176') AS nurse_resign_flag,
    t.turnover_at AS turnover_at,
    t.turnover_reason AS turnover_reason,
    '1' AS current_status,
    bop.id AS hosp_scope_soid,
    bop.id AS hospital_soid,
    'WN_NIS' AS sys_soid,
    COALESCE(t.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    CURRENT_TIMESTAMP AS local_table_created_at,
    t.lake_modified_at AS source_table_created_at
FROM (
SELECT
    'LEAVE_' || l.leave_id AS turnover_id,
    l.emp_id AS employee_id,
    e.emp_no AS employee_no,
    e.emp_name AS employee_name,
    NULL AS ward_id,
    NULL AS ward_no,
    NULL AS ward_name,
    NULL AS dept_id,
    e.dept_code AS dept_no,
    e.dept_name AS dept_name,
    '98175' AS nurse_resign_flag,  
    l.leave_at::date AS turnover_at,
    l.leave_reason AS turnover_reason,
    l.hosp_code AS hospital_code,
    l.lake_modified_at,
    l.lake_del_flag,
    'LEAVE' AS turnover_type
FROM ods_nms.nsqi_nhrs_employee_leave l
LEFT JOIN ods_nms.nsqi_nhrs_employee e ON l.emp_id = e.emp_id AND l.hosp_code = e.hosp_code
WHERE l.lake_del_flag = 0
UNION ALL
SELECT
    'ALLOC_' || a.allocation_id AS turnover_id,
    a.emp_id AS employee_id,
    a.emp_no AS employee_no,
    a.emp_name AS employee_name,
    a.ward_to_code AS ward_id,
    a.ward_to_code AS ward_no,
    NULL AS ward_name,
    NULL AS dept_id,
    a.dept_to_code AS dept_no,
    NULL AS dept_name,
    '98176' AS nurse_resign_flag,  
    a.allocation_at::date AS turnover_at,
    '调配' AS turnover_reason,
    a.hosp_code AS hospital_code,
    a.lake_modified_at,
    a.lake_del_flag,
    'ALLOC' AS turnover_type
FROM ods_nms.nsqi_nhrs_employee_allocation a
WHERE a.lake_del_flag = 0
) t
INNER JOIN public.basedata_organization bop ON t.hospital_code = bop.code
) f
INNER JOIN tmp.tmp_nis_qctag_hrc_turnover_main m
    ON f.nis_hrc_turnover_id = m.nis_hrc_turnover_id
        AND f.sys_soid = m.sys_soid
        AND f.hosp_scope_soid = m.hosp_scope_soid
;

DELETE FROM public.nis_qctag_hrc_turnover t
USING tmp.tmp_nis_qctag_hrc_turnover_main m
WHERE
    t.nis_hrc_turnover_id = m.nis_hrc_turnover_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.nis_qctag_hrc_turnover
(
    nis_hrc_turnover_id,
    employee_id,
    employee_no,
    employee_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    nurse_resign_flag,
    turnover_at,
    turnover_reason,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
    source_table_created_at
)
SELECT
    DISTINCT ON (f.nis_hrc_turnover_id, f.sys_soid, f.hosp_scope_soid)
    f.nis_hrc_turnover_id AS nis_hrc_turnover_id,
    f.employee_id AS employee_id,
    f.employee_no AS employee_no,
    f.employee_name AS employee_name,
    f.ward_id AS ward_id,
    f.ward_no AS ward_no,
    f.ward_name AS ward_name,
    f.dept_id AS dept_id,
    f.dept_no AS dept_no,
    f.dept_name AS dept_name,
    f.nurse_resign_flag AS nurse_resign_flag,
    f.turnover_at AS turnover_at,
    f.turnover_reason AS turnover_reason,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.local_table_created_at AS local_table_created_at,
    f.source_table_created_at AS source_table_created_at
FROM tmp.tmp_nis_qctag_hrc_turnover_final f
INNER JOIN tmp.tmp_nis_qctag_hrc_turnover_main m
    ON f.nis_hrc_turnover_id = m.nis_hrc_turnover_id
        AND f.sys_soid = m.sys_soid
        AND f.hosp_scope_soid = m.hosp_scope_soid
ORDER BY
    f.nis_hrc_turnover_id, f.sys_soid, f.hosp_scope_soid
;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_main;

