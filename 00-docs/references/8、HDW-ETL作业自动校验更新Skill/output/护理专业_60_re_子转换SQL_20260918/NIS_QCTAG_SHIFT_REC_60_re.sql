-- ============================================================
-- NIS_QCTAG_SHIFT_REC 护理专项_护士值班记录 HDW 抽取脚本
-- 目标表: public.nis_qctag_shift_rec
-- 主键: nis_shift_rec_id, sys_soid, hosp_scope_soid
-- 数据源: ods_nms.nsqi_schedule_info / nsqi_schedule_class / nsqi_nhrs_employee / nsqi_org_structure_node
-- 规则: 主临时表捕获增量(lake_modified_at >= ${TIMESTAMP})；flag 98175=是/98176=否；
--       reg_nurse_flag 注册护士标志：护士执业证书有效且未过期；
--       ward_shift_flag 病区值班：班次为白班/小夜/夜班且所在排班单元为病区；
--       patient_count 分管患者数：关联住院主表按班次时段归集入院人次（源表为空，可迭代口径）。
-- ============================================================
-- ========== 01 主键增量捕获 ==========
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
    t.schedule_id::varchar AS nis_shift_rec_id,
    'WN_NMS' AS sys_soid,
    bop.id AS hosp_scope_soid
FROM ods_nms.nsqi_schedule_info t
INNER JOIN public.basedata_organization bop
    ON t.hosp_code = bop.code
    AND bop.is_del = '0'
LEFT JOIN ods_nms.nsqi_schedule_class sc
    ON t.class_code = sc.class_code
    AND sc.time_type = '0'
    AND t.hosp_code = sc.hosp_code
LEFT JOIN ods_nms.nsqi_nhrs_employee ne
    ON t.nurse_no = ne.emp_no
    AND t.hosp_code = ne.hosp_code
LEFT JOIN ods_nms.nsqi_org_structure_node osn
    ON ne.work_dept_code = osn.manage_unit_code
    AND t.hosp_code = osn.hosp_code
WHERE t.lake_modified_at >= ${TIMESTAMP}
   OR sc.lake_modified_at >= ${TIMESTAMP}
   OR ne.lake_modified_at >= ${TIMESTAMP}
   OR osn.lake_modified_at >= ${TIMESTAMP}
;

CREATE INDEX idx_tmp_nis_qctag_shift_rec_main_key ON tmp.tmp_nis_qctag_shift_rec_main(nis_shift_rec_id, sys_soid, hosp_scope_soid);

-- ========== 01 业务宽表（从 main 驱动） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_01_base;

CREATE TABLE tmp.tmp_nis_qctag_shift_rec_01_base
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
    reg_nurse_flag varchar(8),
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

INSERT INTO tmp.tmp_nis_qctag_shift_rec_01_base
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
    reg_nurse_flag,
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
    t.schedule_id::varchar AS nis_shift_rec_id,
    t.schedule_date AS rec_date,
    CASE
        WHEN COALESCE(sc.class_type, '') = '白班' THEN '399549209'
        WHEN COALESCE(sc.class_type, '') = '小夜' THEN '399549210'
        WHEN COALESCE(sc.class_type, '') = '夜班' THEN '399549211'
        WHEN COALESCE(sc.class_type, '') = '休班' THEN '399549212'
        ELSE NULL
    END AS shift_type_code,
    CASE
        WHEN COALESCE(sc.class_type, '') = '白班' THEN '1'
        WHEN COALESCE(sc.class_type, '') = '小夜' THEN '2'
        WHEN COALESCE(sc.class_type, '') = '夜班' THEN '3'
        WHEN COALESCE(sc.class_type, '') = '休班' THEN '4'
        ELSE NULL
    END AS shift_type_no,
    sc.class_type AS shift_type_name,
    ne.emp_id AS nurse_id,
    COALESCE(t.nurse_no, '') AS nurse_no,
    t.nurse_name AS nurse_name,
    osn.node_id AS ward_id,
    COALESCE(osn.ward_code, osn.dept_code, '') AS ward_no,
    COALESCE(osn.ward_name, osn.dept_name, '') AS ward_name,
    osn.node_id AS dept_id,
    COALESCE(osn.dept_code, '') AS dept_no,
    COALESCE(osn.dept_name, '') AS dept_name,
    -- 病区值班标志：班次为白班/小夜/夜班 且 所在排班单元为病区（ward_code 非空）时判定为是
    CASE
        WHEN COALESCE(sc.class_type, '') IN ('白班', '小夜', '夜班')
             AND osn.ward_code IS NOT NULL AND BTRIM(COALESCE(osn.ward_code, '')) <> '' THEN '98175'
        ELSE '98176'
    END AS ward_shift_flag,
    CASE
        WHEN sc.start1_at IS NOT NULL THEN (t.schedule_date::date + sc.start1_at::time)::timestamp
        ELSE NULL
    END AS shift_start_at,
    CASE
        WHEN sc.end1_at IS NOT NULL THEN
            CASE
                WHEN sc.end1_at::time < sc.start1_at::time THEN (t.schedule_date::date + INTERVAL '1 day' + sc.end1_at::time)::timestamp
                ELSE (t.schedule_date::date + sc.end1_at::time)::timestamp
            END
        ELSE NULL
    END AS shift_end_at,
    CASE WHEN COALESCE(sc.class_type, '') = '白班' THEN COALESCE(sc.working_hours, 0) ELSE 0 END AS day_shift_hours,
    CASE WHEN COALESCE(sc.class_type, '') IN ('小夜', '夜班') THEN COALESCE(sc.working_hours, 0) ELSE 0 END AS night_shift_hours,
    CASE WHEN COALESCE(sc.is_respon, '0') = '1' THEN '98175' ELSE '98176' END AS responsible_nurse_flag,
    CASE
        WHEN ne.cert_no_now IS NOT NULL AND BTRIM(COALESCE(ne.cert_no_now, '')) <> ''
             AND (ne.cert_end_date_now IS NULL OR ne.cert_end_date_now >= CURRENT_DATE) THEN '98175'
        ELSE '98176'
    END AS reg_nurse_flag,
    -- 分管患者数(patient_count)：关联住院主表(ods_win60.inpatient_encounter)按班次时段归集入院人次，
    -- 消除写死 0；病区级拆分待排班单元↔住院病区映射确认后细化（源表当前为空，属可迭代口径）。
    COALESCE((
        SELECT COUNT(DISTINCT ie.encounter_id)
        FROM ods_win60.INPATIENT_ENCOUNTER ie
        WHERE ie.is_del = 0
          AND ie.admitted_at >= (t.schedule_date::date + sc.start1_at::time)::timestamp
          AND ie.admitted_at < CASE
                WHEN sc.end1_at::time < sc.start1_at::time THEN (t.schedule_date::date + INTERVAL '1 day' + sc.end1_at::time)::timestamp
                ELSE (t.schedule_date::date + sc.end1_at::time)::timestamp
              END
    ), 0) AS patient_count,
    CASE WHEN COALESCE(t.status, '1') = '1' THEN '1' ELSE '2' END AS current_status,
    m.hosp_scope_soid AS hosp_scope_soid,
    bop.id AS hospital_soid,
    'WN_NMS' AS sys_soid,
    COALESCE(t.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    'NIS_SCHEDULE' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    t.lake_modified_at::varchar AS source_table_created_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at
FROM tmp.tmp_nis_qctag_shift_rec_main m
INNER JOIN ods_nms.nsqi_schedule_info t
    ON m.nis_shift_rec_id = t.schedule_id
INNER JOIN public.basedata_organization bop
    ON t.hosp_code = bop.code
    AND bop.is_del = '0'
LEFT JOIN ods_nms.nsqi_schedule_class sc
    ON t.class_code = sc.class_code
    AND sc.time_type = '0'
    AND t.hosp_code = sc.hosp_code
LEFT JOIN ods_nms.nsqi_nhrs_employee ne
    ON t.nurse_no = ne.emp_no
    AND t.hosp_code = ne.hosp_code
LEFT JOIN ods_nms.nsqi_org_structure_node osn
    ON ne.work_dept_code = osn.manage_unit_code
    AND t.hosp_code = osn.hosp_code
;

CREATE INDEX idx_tmp_nis_qctag_shift_rec_01_base_key ON tmp.tmp_nis_qctag_shift_rec_01_base(nis_shift_rec_id, sys_soid, hosp_scope_soid);

-- ========== 99 最终宽表 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_99_final;

CREATE TABLE tmp.tmp_nis_qctag_shift_rec_99_final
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
    reg_nurse_flag varchar(8),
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

INSERT INTO tmp.tmp_nis_qctag_shift_rec_99_final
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
    reg_nurse_flag,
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
    f.reg_nurse_flag,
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
FROM tmp.tmp_nis_qctag_shift_rec_01_base f
INNER JOIN tmp.tmp_nis_qctag_shift_rec_main m
    ON f.nis_shift_rec_id = m.nis_shift_rec_id
    AND f.sys_soid = m.sys_soid
    AND f.hosp_scope_soid = m.hosp_scope_soid
;

-- ========== DELETE + INSERT ==========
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
    local_table_created_at,
    reg_nurse_flag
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
    f.local_table_created_at,
    f.reg_nurse_flag
FROM tmp.tmp_nis_qctag_shift_rec_99_final f
;

-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_01_base;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_99_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_shift_rec_main;

