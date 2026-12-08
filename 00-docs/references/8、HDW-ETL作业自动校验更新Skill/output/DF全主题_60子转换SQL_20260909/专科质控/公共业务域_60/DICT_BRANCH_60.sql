-- group: QC-公共业务域
-- job_id: 501912461633906690
-- job_name: DICT_BRANCH_60
-- job_update_time: 2026-06-24 20:40:26
-- exported_at: 2026-07-07T10:28:10
DROP TABLE IF EXISTS tmp.tmp_dict_branch_main;

CREATE TABLE tmp.tmp_dict_branch_main AS
SELECT DISTINCT
    CAST(b.org_id AS VARCHAR) AS branch_id,
    CAST('WIN60' AS VARCHAR) AS sys_soid,
    CAST(b.hospital_soid AS VARCHAR) AS hospital_soid
FROM ods_win60.ORGANIZATION b
WHERE b.org_type_code=152637 and b.lake_modified_at::TIMESTAMP >= ${QCTAG_INCREMENT_TIME};

DROP TABLE IF EXISTS tmp.temp_dict_branch_data;

CREATE TABLE tmp.temp_dict_branch_data AS
SELECT
    ROW_NUMBER() OVER (ORDER BY b.org_id) AS serial_no,
    CAST(b.org_id AS VARCHAR) AS branch_id,
    CAST(b.org_no AS VARCHAR) AS branch_no,
    CAST(b.org_name AS VARCHAR) AS branch_name,
    CAST(b.pinyin AS VARCHAR) AS pinyin,
    CAST(b.wubi AS VARCHAR) AS wubi,
    CAST(COALESCE(b.shortcut, b.org_name) AS VARCHAR) AS branch_abbr,
    CAST('98176' AS VARCHAR) AS main_campus_flag,
    CAST('98175' AS VARCHAR) AS branch_campus_flag,
    CAST(CASE WHEN COALESCE(b.is_del, 0) = 0 THEN '98175' ELSE '98176' END AS VARCHAR) AS active_campus_flag,
    CAST(NULL AS VARCHAR) AS stat_standard_no,
    CAST(NULL AS VARCHAR) AS stat_standard_name,
    CAST(b.org_id AS VARCHAR) AS source_serial_no,
    CAST(b.org_status AS VARCHAR) AS current_status,
    CAST(b.hospital_soid AS VARCHAR) AS hospital_soid,
    CAST('WIN60' AS VARCHAR) AS sys_soid,
    CAST(COALESCE(b.is_del, 0) AS SMALLINT) AS is_del,
    b.created_at::TIMESTAMP AS created_at,
    b.modified_at::TIMESTAMP AS modified_at,
	COALESCE(CAST(org.id AS VARCHAR), '1') AS hosp_scope_soid 
FROM tmp.tmp_dict_branch_main m
INNER JOIN ods_win60.ORGANIZATION b
    ON CAST(b.org_id AS VARCHAR) = m.branch_id
   AND CAST(b.hospital_soid AS VARCHAR) = m.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(b.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE COALESCE(b.is_del, 0) = 0 OR b.is_del IS NOT NULL;

DELETE FROM public.dict_branch t
USING tmp.temp_dict_branch_data s
WHERE t.branch_id = s.branch_id
   AND t.sys_soid = s.sys_soid
   AND t.hospital_soid = s.hospital_soid;

INSERT INTO public.dict_branch (
    serial_no,
    branch_id,
    branch_no,
    branch_name,
    pinyin,
    wubi,
    branch_abbr,
    main_campus_flag,
    branch_campus_flag,
    active_campus_flag,
    stat_standard_no,
    stat_standard_name,
    source_serial_no,
    current_status,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
	hosp_scope_soid
)
SELECT
    s.serial_no,
    substr(s.branch_id, 1, 64) AS branch_id,
    substr(s.branch_no, 1, 64) AS branch_no,
    substr(s.branch_name, 1, 64) AS branch_name,
    substr(s.pinyin, 1, 64) AS pinyin,
    substr(s.wubi, 1, 64) AS wubi,
    substr(s.branch_abbr, 1, 64) AS branch_abbr,
    s.main_campus_flag,
    s.branch_campus_flag,
    s.active_campus_flag,
    substr(s.stat_standard_no, 1, 64) AS stat_standard_no,
    s.stat_standard_name,
    substr(s.source_serial_no, 1, 64) AS source_serial_no,
    substr(s.current_status, 1, 64) AS current_status,
    substr(s.hospital_soid, 1, 64) AS hospital_soid,
    substr(s.sys_soid, 1, 64) AS sys_soid,
    s.is_del,
    s.created_at,
    s.modified_at,
    NOW() local_table_created_at,
	s.hosp_scope_soid
FROM tmp.temp_dict_branch_data s;

DROP TABLE IF EXISTS tmp.tmp_dict_branch_main;

DROP TABLE IF EXISTS tmp.temp_dict_branch_data;

