-- ============================================================
-- NIS_QCTAG_SHIFT_REC 护理专业质控 HDW 抽取脚本
-- 目标表：public.nis_qctag_shift_rec
-- 源库：按 ods_table_manifest.md 和 source-schema-routing.md 路由
-- 目标库：public
-- 规则：使用 tmp.tmp_nis_qctag_shift_rec_main 捕获增量主键，使用 tmp.tmp_nis_qctag_shift_rec_final 暂存目标数据，最终按主键删除后插入
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_main;

CREATE TABLE tmp.tmp_nis_qctag_shift_rec_main
(
    nis_shift_rec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_shift_rec_main
(
    nis_shift_rec_id,
    sys_soid,
    hosp_scope_soid
)
SELECT DISTINCT
    f.nis_shift_rec_id,
    f.sys_soid,
    f.hosp_scope_soid
FROM (
SELECT
    src.schedule_id::varchar AS nis_shift_rec_id,
    'WN_NMS' AS sys_soid,
    bop.id AS hosp_scope_soid,
    src.lake_modified_at AS lake_modified_at
FROM (
SELECT
    t.schedule_id,
    t.hosp_code,
    t.schedule_date,
    t.nurse_no,
    t.nurse_name,
    t.class_code,
    t.status,
    t.lake_modified_at,
    t.lake_del_flag,
    CASE WHEN COALESCE(sc.class_type, '') = '白班' THEN '399549209' WHEN COALESCE(sc.class_type, '') = '小夜' THEN '399549210' WHEN COALESCE(sc.class_type, '') = '夜班' THEN '399549211' WHEN COALESCE(sc.class_type, '') = '休班' THEN '399549212' ELSE NULL END AS shift_type_code,
    CASE WHEN COALESCE(sc.class_type, '') = '白班' THEN '1' WHEN COALESCE(sc.class_type, '') = '小夜' THEN '2' WHEN COALESCE(sc.class_type, '') = '夜班' THEN '3' WHEN COALESCE(sc.class_type, '') = '休班' THEN '4' ELSE NULL END AS shift_type_no,
    class_type AS shift_type_name,
    '98176' AS ward_shift_flag,
    CASE WHEN COALESCE(sc.class_type, '') = '白班' THEN COALESCE(sc.working_hours, 0) ELSE 0 END AS day_shift_hours,
    CASE WHEN COALESCE(sc.class_type, '') IN ('小夜', '夜班') THEN COALESCE(sc.working_hours, 0) ELSE 0 END AS night_shift_hours,
    CASE WHEN COALESCE(sc.is_respon, '0') = '1' THEN '98175' ELSE '98176' END AS responsible_nurse_flag,
    CASE
        WHEN sc.start1_at IS NOT NULL THEN
            (t.schedule_date::date + sc.start1_at::time)::timestamp
        ELSE NULL
    END AS shift_start_at,
    CASE
        WHEN sc.end1_at IS NOT NULL THEN
            CASE
                WHEN sc.end1_at::time < sc.start1_at::time THEN
                    (t.schedule_date::date + INTERVAL '1 day' + sc.end1_at::time)::timestamp
                ELSE
                    (t.schedule_date::date + sc.end1_at::time)::timestamp
            END
        ELSE NULL
    END AS shift_end_at,
    ne.emp_id AS nurse_id,
    osn.node_id AS org_node_id,
    COALESCE(osn.ward_code, osn.dept_code, '') AS ward_no,
    COALESCE(osn.ward_name, osn.dept_name, '') AS ward_name,
    COALESCE(osn.dept_code, '') AS dept_no,
    COALESCE(osn.dept_name, '') AS dept_name
FROM ods_nms.nsqi_schedule_info t
INNER JOIN public.basedata_organization bop ON (t.hosp_code = bop.code AND bop.is_del = '0'
											   )
LEFT JOIN ods_nms.nsqi_schedule_class sc ON (t.class_code = sc.class_code and sc.time_type = '0' AND t.hosp_code = sc.hosp_code)
LEFT JOIN ods_nms.nsqi_nhrs_employee ne ON (t.nurse_no = ne.emp_no AND t.hosp_code = ne.hosp_code)
LEFT JOIN ods_nms.nsqi_org_structure_node osn ON (ne.work_dept_code = osn.manage_unit_code AND t.hosp_code = osn.hosp_code)
) src
INNER JOIN public.basedata_organization bop ON (src.hosp_code = bop.code
											   ) AND bop.is_del = '0'
) f
WHERE f.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_final;

CREATE TABLE tmp.tmp_nis_qctag_shift_rec_final
(
    nis_shift_rec_id varchar(64),
    rec_date timestamp,
    shift_type_code varchar(64),
    shift_type_no varchar(64),
    shift_type_name varchar(64),
    nurse_id varchar(64),
    nurse_no varchar(64),
    nurse_name varchar(128),
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    ward_shift_flag varchar(8),
    shift_start_at timestamp,
    shift_end_at timestamp,
    day_shift_hours numeric(9,2),
    night_shift_hours numeric(9,2),
    responsible_nurse_flag varchar(8),
    patient_count numeric(9,2),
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

INSERT INTO tmp.tmp_nis_qctag_shift_rec_final
(
    nis_shift_rec_id,
    rec_date,
    shift_type_code,
    shift_type_no,
    shift_type_name,
    nurse_id,
    nurse_no,
    nurse_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    ward_shift_flag,
    shift_start_at,
    shift_end_at,
    day_shift_hours,
    night_shift_hours,
    responsible_nurse_flag,
    patient_count,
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
    f.nis_shift_rec_id,
    f.rec_date,
    f.shift_type_code,
    f.shift_type_no,
    f.shift_type_name,
    f.nurse_id,
    f.nurse_no,
    f.nurse_name,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.ward_shift_flag,
    f.shift_start_at,
    f.shift_end_at,
    f.day_shift_hours,
    f.night_shift_hours,
    f.responsible_nurse_flag,
    f.patient_count,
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
FROM (
SELECT
    src.schedule_id::varchar AS nis_shift_rec_id,
    src.schedule_date AS rec_date,
    src.shift_type_code AS shift_type_code,
    src.shift_type_no AS shift_type_no,
    src.shift_type_name AS shift_type_name,
    src.nurse_id AS nurse_id,
    COALESCE(src.nurse_no, '') AS nurse_no,
    src.nurse_name AS nurse_name,
    src.org_node_id AS ward_id,
    src.ward_no AS ward_no,
    src.ward_name AS ward_name,
    src.org_node_id AS dept_id,
    src.dept_no AS dept_no,
    src.dept_name AS dept_name,
    src.ward_shift_flag AS ward_shift_flag,
    src.shift_start_at AS shift_start_at,
    src.shift_end_at AS shift_end_at,
    src.day_shift_hours AS day_shift_hours,
    src.night_shift_hours AS night_shift_hours,
    src.responsible_nurse_flag AS responsible_nurse_flag,
    0 AS patient_count,
    CASE WHEN COALESCE(src.status, '1') = '1' THEN '1' ELSE '2' END AS current_status,
    bop.id AS hosp_scope_soid,
    bop.id AS hospital_soid,
    'WN_NMS' AS sys_soid,
    COALESCE(src.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    'NIS_SCHEDULE' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    src.lake_modified_at::varchar AS source_table_created_at,
    CURRENT_TIMESTAMP AS local_table_created_at
FROM (
SELECT
    t.schedule_id,
    t.hosp_code,
    t.schedule_date,
    t.nurse_no,
    t.nurse_name,
    t.class_code,
    t.status,
    t.lake_modified_at,
    t.lake_del_flag,
    CASE WHEN COALESCE(sc.class_type, '') = '白班' THEN '399549209' WHEN COALESCE(sc.class_type, '') = '小夜' THEN '399549210' WHEN COALESCE(sc.class_type, '') = '夜班' THEN '399549211' WHEN COALESCE(sc.class_type, '') = '休班' THEN '399549212' ELSE NULL END AS shift_type_code,
    CASE WHEN COALESCE(sc.class_type, '') = '白班' THEN '1' WHEN COALESCE(sc.class_type, '') = '小夜' THEN '2' WHEN COALESCE(sc.class_type, '') = '夜班' THEN '3' WHEN COALESCE(sc.class_type, '') = '休班' THEN '4' ELSE NULL END AS shift_type_no,
    class_type AS shift_type_name,
    '98176' AS ward_shift_flag,
    CASE WHEN COALESCE(sc.class_type, '') = '白班' THEN COALESCE(sc.working_hours, 0) ELSE 0 END AS day_shift_hours,
    CASE WHEN COALESCE(sc.class_type, '') IN ('小夜', '夜班') THEN COALESCE(sc.working_hours, 0) ELSE 0 END AS night_shift_hours,
    CASE WHEN COALESCE(sc.is_respon, '0') = '1' THEN '98175' ELSE '98176' END AS responsible_nurse_flag,
    CASE
        WHEN sc.start1_at IS NOT NULL THEN
            (t.schedule_date::date + sc.start1_at::time)::timestamp
        ELSE NULL
    END AS shift_start_at,
    CASE
        WHEN sc.end1_at IS NOT NULL THEN
            CASE
                WHEN sc.end1_at::time < sc.start1_at::time THEN
                    (t.schedule_date::date + INTERVAL '1 day' + sc.end1_at::time)::timestamp
                ELSE
                    (t.schedule_date::date + sc.end1_at::time)::timestamp
            END
        ELSE NULL
    END AS shift_end_at,
    ne.emp_id AS nurse_id,
    osn.node_id AS org_node_id,
    COALESCE(osn.ward_code, osn.dept_code, '') AS ward_no,
    COALESCE(osn.ward_name, osn.dept_name, '') AS ward_name,
    COALESCE(osn.dept_code, '') AS dept_no,
    COALESCE(osn.dept_name, '') AS dept_name
FROM ods_nms.nsqi_schedule_info t
INNER JOIN public.basedata_organization bop ON (t.hosp_code = bop.code AND bop.is_del = '0'
											   )
LEFT JOIN ods_nms.nsqi_schedule_class sc ON (t.class_code = sc.class_code and sc.time_type = '0' AND t.hosp_code = sc.hosp_code)
LEFT JOIN ods_nms.nsqi_nhrs_employee ne ON (t.nurse_no = ne.emp_no AND t.hosp_code = ne.hosp_code)
LEFT JOIN ods_nms.nsqi_org_structure_node osn ON (ne.work_dept_code = osn.manage_unit_code AND t.hosp_code = osn.hosp_code)
) src
INNER JOIN public.basedata_organization bop ON (src.hosp_code = bop.code
											   ) AND bop.is_del = '0'
) f
INNER JOIN tmp.tmp_nis_qctag_shift_rec_main m
    ON f.nis_shift_rec_id = m.nis_shift_rec_id
        AND f.sys_soid = m.sys_soid
        AND f.hosp_scope_soid = m.hosp_scope_soid
;

DELETE FROM public.nis_qctag_shift_rec t
USING tmp.tmp_nis_qctag_shift_rec_main m
WHERE
    t.nis_shift_rec_id = m.nis_shift_rec_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.nis_qctag_shift_rec
(
    nis_shift_rec_id,
    rec_date,
    shift_type_code,
    shift_type_no,
    shift_type_name,
    nurse_id,
    nurse_no,
    nurse_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    ward_shift_flag,
    shift_start_at,
    shift_end_at,
    day_shift_hours,
    night_shift_hours,
    responsible_nurse_flag,
    patient_count,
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
    DISTINCT ON (f.nis_shift_rec_id, f.sys_soid, f.hosp_scope_soid)
    f.nis_shift_rec_id AS nis_shift_rec_id,
    f.rec_date AS rec_date,
    f.shift_type_code AS shift_type_code,
    f.shift_type_no AS shift_type_no,
    f.shift_type_name AS shift_type_name,
    f.nurse_id AS nurse_id,
    f.nurse_no AS nurse_no,
    f.nurse_name AS nurse_name,
    f.ward_id AS ward_id,
    f.ward_no AS ward_no,
    f.ward_name AS ward_name,
    f.dept_id AS dept_id,
    f.dept_no AS dept_no,
    f.dept_name AS dept_name,
    f.ward_shift_flag AS ward_shift_flag,
    f.shift_start_at AS shift_start_at,
    f.shift_end_at AS shift_end_at,
    f.day_shift_hours AS day_shift_hours,
    f.night_shift_hours AS night_shift_hours,
    f.responsible_nurse_flag AS responsible_nurse_flag,
    f.patient_count AS patient_count,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.sys_data_source AS sys_data_source,
    f.is_sync AS is_sync,
    f.local_created_at AS local_created_at,
    f.local_modified_at AS local_modified_at,
    f.source_table_created_at AS source_table_created_at,
    f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_nis_qctag_shift_rec_final f
INNER JOIN tmp.tmp_nis_qctag_shift_rec_main m
    ON f.nis_shift_rec_id = m.nis_shift_rec_id
        AND f.sys_soid = m.sys_soid
        AND f.hosp_scope_soid = m.hosp_scope_soid
ORDER BY
    f.nis_shift_rec_id, f.sys_soid, f.hosp_scope_soid
;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_main;

