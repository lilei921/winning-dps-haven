-- ============================================================
-- NIS_QCTAG_HRC_TURNOVER 护理专项_人员流动记录 HDW 抽取脚本
-- 目标表: public.nis_qctag_hrc_turnover
-- 主键: nis_hrc_turnover_id, sys_soid, hosp_scope_soid
-- 数据源: ods_nms.nsqi_nhrs_employee_leave / nsqi_nhrs_employee / nsqi_nhrs_employee_allocation
-- 规则: 主临时表捕获增量(lake_modified_at >= ${TIMESTAMP})；离职=98175，调配=98176。
-- ============================================================
-- ========== 01 主键增量捕获 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_main;

CREATE TABLE tmp.tmp_nis_qctag_hrc_turnover_main
(
    nis_hrc_turnover_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    source_leave_id varchar(64),
    source_alloc_id varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_turnover_main
(
    nis_hrc_turnover_id,
    sys_soid,
    hosp_scope_soid,
    source_leave_id,
    source_alloc_id
)
SELECT DISTINCT
    'LEAVE_' || l.leave_id AS nis_hrc_turnover_id,
    'WN_NIS' AS sys_soid,
    bop.id AS hosp_scope_soid,
    l.leave_id AS source_leave_id,
    NULLIF('', '') AS source_alloc_id
FROM ods_nms.nsqi_nhrs_employee_leave l
INNER JOIN public.basedata_organization bop
    ON l.hosp_code = bop.code
    AND bop.is_del = '0'
WHERE COALESCE(l.lake_del_flag, 0) = 0
  AND l.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT DISTINCT
    'ALLOC_' || a.allocation_id AS nis_hrc_turnover_id,
    'WN_NIS' AS sys_soid,
    bop.id AS hosp_scope_soid,
    NULLIF('', '') AS source_leave_id,
    a.allocation_id AS source_alloc_id
FROM ods_nms.nsqi_nhrs_employee_allocation a
INNER JOIN public.basedata_organization bop
    ON a.hosp_code = bop.code
    AND bop.is_del = '0'
WHERE COALESCE(a.lake_del_flag, 0) = 0
  AND a.lake_modified_at >= ${TIMESTAMP}
;

CREATE INDEX idx_tmp_nis_qctag_hrc_turnover_main_key ON tmp.tmp_nis_qctag_hrc_turnover_main(nis_hrc_turnover_id, sys_soid, hosp_scope_soid);

-- ========== 01 离职记录（从 main 驱动） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_01_leave;

CREATE TABLE tmp.tmp_nis_qctag_hrc_turnover_01_leave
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
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    lake_modified_at timestamp,
    lake_del_flag integer
);

INSERT INTO tmp.tmp_nis_qctag_hrc_turnover_01_leave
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
    hosp_scope_soid,
    sys_soid,
    lake_modified_at,
    lake_del_flag
)
SELECT
    m.nis_hrc_turnover_id,
    l.emp_id AS employee_id,
    e.emp_no AS employee_no,
    e.emp_name AS employee_name,
    NULLIF('', '') AS ward_id,
    NULLIF('', '') AS ward_no,
    NULLIF('', '') AS ward_name,
    NULLIF('', '') AS dept_id,
    e.dept_code AS dept_no,
    e.dept_name AS dept_name,
    '98175' AS nurse_resign_flag,
    l.leave_at::date AS turnover_at,
    l.leave_reason AS turnover_reason,
    m.hosp_scope_soid AS hosp_scope_soid,
    m.sys_soid AS sys_soid,
    l.lake_modified_at AS lake_modified_at,
    l.lake_del_flag AS lake_del_flag
FROM tmp.tmp_nis_qctag_hrc_turnover_main m
INNER JOIN ods_nms.nsqi_nhrs_employee_leave l
    ON m.source_leave_id = l.leave_id
LEFT JOIN ods_nms.nsqi_nhrs_employee e
    ON l.emp_id = e.emp_id
    AND l.hosp_code = e.hosp_code
WHERE COALESCE(l.lake_del_flag, 0) = 0
;

-- ========== 01 调配记录（从 main 驱动） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_01_alloc;

CREATE TABLE tmp.tmp_nis_qctag_hrc_turnover_01_alloc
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
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    lake_modified_at timestamp,
    lake_del_flag integer
);

INSERT INTO tmp.tmp_nis_qctag_hrc_turnover_01_alloc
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
    hosp_scope_soid,
    sys_soid,
    lake_modified_at,
    lake_del_flag
)
SELECT
    m.nis_hrc_turnover_id,
    a.emp_id AS employee_id,
    a.emp_no AS employee_no,
    a.emp_name AS employee_name,
    a.ward_to_code AS ward_id,
    a.ward_to_code AS ward_no,
    NULLIF('', '') AS ward_name,
    NULLIF('', '') AS dept_id,
    a.dept_to_code AS dept_no,
    NULLIF('', '') AS dept_name,
    '98176' AS nurse_resign_flag,
    a.allocation_at::date AS turnover_at,
    '调配' AS turnover_reason,
    m.hosp_scope_soid AS hosp_scope_soid,
    m.sys_soid AS sys_soid,
    a.lake_modified_at AS lake_modified_at,
    a.lake_del_flag AS lake_del_flag
FROM tmp.tmp_nis_qctag_hrc_turnover_main m
INNER JOIN ods_nms.nsqi_nhrs_employee_allocation a
    ON m.source_alloc_id = a.allocation_id
WHERE COALESCE(a.lake_del_flag, 0) = 0
;

-- ========== 01 业务宽表（两段合并） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_01_base;

CREATE TABLE tmp.tmp_nis_qctag_hrc_turnover_01_base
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
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp,
    local_modified_at timestamp,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_turnover_01_base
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
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT
    x.nis_hrc_turnover_id,
    COALESCE(x.employee_id, '') AS employee_id,
    x.employee_no AS employee_no,
    x.employee_name AS employee_name,
    x.ward_id AS ward_id,
    COALESCE(x.ward_no, '') AS ward_no,
    x.ward_name AS ward_name,
    x.dept_id AS dept_id,
    COALESCE(x.dept_no, '') AS dept_no,
    COALESCE(x.dept_name, '') AS dept_name,
    COALESCE(x.nurse_resign_flag, '98176') AS nurse_resign_flag,
    x.turnover_at AS turnover_at,
    x.turnover_reason AS turnover_reason,
    '1' AS current_status,
    x.hosp_scope_soid AS hosp_scope_soid,
    x.hosp_scope_soid AS hospital_soid,
    x.sys_soid AS sys_soid,
    COALESCE(x.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    'NIS_NHRS_TURNOVER' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    x.lake_modified_at::varchar AS source_table_created_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at
FROM tmp.tmp_nis_qctag_hrc_turnover_01_leave x
UNION ALL
SELECT
    x.nis_hrc_turnover_id,
    COALESCE(x.employee_id, '') AS employee_id,
    x.employee_no AS employee_no,
    x.employee_name AS employee_name,
    x.ward_id AS ward_id,
    COALESCE(x.ward_no, '') AS ward_no,
    x.ward_name AS ward_name,
    x.dept_id AS dept_id,
    COALESCE(x.dept_no, '') AS dept_no,
    COALESCE(x.dept_name, '') AS dept_name,
    COALESCE(x.nurse_resign_flag, '98176') AS nurse_resign_flag,
    x.turnover_at AS turnover_at,
    x.turnover_reason AS turnover_reason,
    '1' AS current_status,
    x.hosp_scope_soid AS hosp_scope_soid,
    x.hosp_scope_soid AS hospital_soid,
    x.sys_soid AS sys_soid,
    COALESCE(x.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    'NIS_NHRS_TURNOVER' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    x.lake_modified_at::varchar AS source_table_created_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at
FROM tmp.tmp_nis_qctag_hrc_turnover_01_alloc x
;

CREATE INDEX idx_tmp_nis_qctag_hrc_turnover_01_base_key ON tmp.tmp_nis_qctag_hrc_turnover_01_base(nis_hrc_turnover_id, sys_soid, hosp_scope_soid);

-- ========== 99 最终宽表 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_99_final;

CREATE TABLE tmp.tmp_nis_qctag_hrc_turnover_99_final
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
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp,
    local_modified_at timestamp,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_turnover_99_final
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
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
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
    f.sys_data_source,
    f.is_sync,
    f.local_created_at,
    f.local_modified_at,
    f.source_table_created_at,
    f.local_table_created_at
FROM tmp.tmp_nis_qctag_hrc_turnover_01_base f
INNER JOIN tmp.tmp_nis_qctag_hrc_turnover_main m
    ON f.nis_hrc_turnover_id = m.nis_hrc_turnover_id
    AND f.sys_soid = m.sys_soid
    AND f.hosp_scope_soid = m.hosp_scope_soid
;

-- ========== DELETE + INSERT ==========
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
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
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
    f.sys_data_source,
    f.is_sync,
    f.local_created_at,
    f.local_modified_at,
    f.source_table_created_at,
    f.local_table_created_at
FROM tmp.tmp_nis_qctag_hrc_turnover_99_final f
;

-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_01_leave;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_01_alloc;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_01_base;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_99_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_turnover_main;

