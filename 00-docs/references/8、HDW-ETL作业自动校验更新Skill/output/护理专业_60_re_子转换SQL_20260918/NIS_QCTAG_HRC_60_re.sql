-- ============================================================
-- NIS_QCTAG_HRC 护理专项_人员配置统计(快照) HDW 抽取脚本
-- 目标表: public.nis_qctag_hrc
-- 主键: report_detail_id, stat_date_at, hosp_scope_soid, sys_soid
-- 数据源: ods_nms.nsqi_nhrs_employee / nsqi_org_structure_node / nsqi_nhrs_employee_leave
-- 规则: 每日快照重建，STAT_DATE_AT=TO_CHAR(CURRENT_DATE-1,'YYYYMMDD')；flag 98175=是/98176=否。
--       nurse_cert_flag 执业证书有效标志：证书号码非空 且 (有效截止日为空或未过期)。
--       新增字段: non_nurse_post_flag 非护理岗标识(默认否，待现场核实岗位值域)
--                 new_hire_flag 新入职标识(入职日期距当前<=1年)
--                 new_leave_flag 新离职标识(近1年内存在离职记录)
--                 vol_resign_flg 自愿离职标识(离职原因含自愿/主动/辞职)
-- ============================================================
-- ========== 01 主集合捕获（每日全量快照） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_main;

CREATE TABLE tmp.tmp_nis_qctag_hrc_main
(
    report_detail_id varchar(64),
    employee_id varchar(64),
    hosp_scope_soid varchar(64),
    stat_date_at varchar(8),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_main
(
    report_detail_id,
    employee_id,
    hosp_scope_soid,
    stat_date_at,
    sys_soid
)
SELECT
    t.emp_id AS report_detail_id,
    t.emp_id AS employee_id,
    bop.id AS hosp_scope_soid,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS stat_date_at,
    'WN_NIS' AS sys_soid
FROM ods_nms.nsqi_nhrs_employee t
INNER JOIN public.basedata_organization bop
    ON t.hosp_code = bop.code
    AND bop.is_del = '0'
WHERE COALESCE(t.lake_del_flag, 0) = 0
;

CREATE INDEX idx_tmp_nis_qctag_hrc_main_key ON tmp.tmp_nis_qctag_hrc_main(report_detail_id, employee_id, hosp_scope_soid, stat_date_at, sys_soid);

-- ========== 01 离职信息（从 main 驱动，取每位员工最近一条离职记录） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_01_leave;

CREATE TABLE tmp.tmp_nis_qctag_hrc_01_leave
(
    employee_id varchar(64),
    hosp_scope_soid varchar(64),
    leave_at timestamp,
    leave_reason varchar(128)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_01_leave
(
    employee_id,
    hosp_scope_soid,
    leave_at,
    leave_reason
)
SELECT DISTINCT ON (m.employee_id)
    m.employee_id,
    m.hosp_scope_soid,
    lv.leave_at,
    lv.leave_reason
FROM tmp.tmp_nis_qctag_hrc_main m
INNER JOIN ods_nms.nsqi_nhrs_employee_leave lv
    ON m.employee_id = lv.emp_id
WHERE COALESCE(lv.lake_del_flag, 0) = 0
ORDER BY m.employee_id, lv.leave_at DESC
;

CREATE INDEX idx_tmp_nis_qctag_hrc_01_leave_key ON tmp.tmp_nis_qctag_hrc_01_leave(employee_id);

-- ========== 01 业务宽表（从 main 驱动，关联组织节点与离职信息） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_01_base;

CREATE TABLE tmp.tmp_nis_qctag_hrc_01_base
(
    report_detail_id varchar(64),
    stat_date_at varchar(8),
    stat_type_no varchar(64),
    stat_type_name varchar(64),
    stat_source_no varchar(64),
    stat_source_name varchar(64),
    stat_dat_ver timestamp,
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    employee_id varchar(64),
    employee_no varchar(64),
    employee_name varchar(128),
    gender_code varchar(64),
    gender_no varchar(64),
    gender_name varchar(128),
    nursing_grade_code varchar(64),
    nursing_grade_no varchar(64),
    nursing_grade_name varchar(128),
    nursing_level_code varchar(64),
    nursing_level_no varchar(64),
    nursing_level_name varchar(128),
    entry_date_at date,
    working_years numeric(9,2),
    nurse_cert_flag varchar(8),
    ward_nurse_flag varchar(8),
    icu_flag varchar(8),
    pediatric_dept_flag varchar(8),
    work_year_lt_5_flag varchar(8),
    work_year_ge_20_flag varchar(8),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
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
    local_table_created_at varchar(64),
    education_code varchar(64),
    education_no varchar(64),
    education_name varchar(128),
    work_years smallint,
    non_nurse_post_flag varchar(8),
    new_hire_flag varchar(8),
    new_leave_flag varchar(8),
    vol_resign_flg varchar(8)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_01_base
(
    report_detail_id,
    stat_date_at,
    stat_type_no,
    stat_type_name,
    stat_source_no,
    stat_source_name,
    stat_dat_ver,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    employee_id,
    employee_no,
    employee_name,
    gender_code,
    gender_no,
    gender_name,
    nursing_grade_code,
    nursing_grade_no,
    nursing_grade_name,
    nursing_level_code,
    nursing_level_no,
    nursing_level_name,
    entry_date_at,
    working_years,
    nurse_cert_flag,
    ward_nurse_flag,
    icu_flag,
    pediatric_dept_flag,
    work_year_lt_5_flag,
    work_year_ge_20_flag,
    hospital_area_id,
    hospital_area_no,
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
    education_code,
    education_no,
    education_name,
    work_years,
    non_nurse_post_flag,
    new_hire_flag,
    new_leave_flag,
    vol_resign_flg
)
SELECT DISTINCT ON (m.report_detail_id)
    m.report_detail_id,
    m.stat_date_at,
    '01' AS stat_type_no,
    '日报' AS stat_type_name,
    '01' AS stat_source_no,
    '业务定期汇总' AS stat_source_name,
    CURRENT_TIMESTAMP AS stat_dat_ver,
    osn.node_id AS ward_id,
    COALESCE(osn.ward_code, osn.dept_code, t.work_dept_code, '') AS ward_no,
    COALESCE(osn.ward_name, osn.dept_name, t.work_dept_name, '') AS ward_name,
    osn.node_id AS dept_id,
    COALESCE(osn.dept_code, t.work_dept_code, '') AS dept_no,
    COALESCE(osn.dept_name, t.work_dept_name, '') AS dept_name,
    m.employee_id AS employee_id,
    COALESCE(t.emp_no, '') AS employee_no,
    t.emp_name AS employee_name,
    CASE
        WHEN COALESCE(t.sex, '') = 'NHR103-001' THEN '50602'
        WHEN COALESCE(t.sex, '') = 'NHR103-002' THEN '50603'
        ELSE '50601'
    END AS gender_code,
    CASE
        WHEN COALESCE(t.sex, '') = 'NHR103-001' THEN '1'
        WHEN COALESCE(t.sex, '') = 'NHR103-002' THEN '2'
        ELSE '0'
    END AS gender_no,
    CASE
        WHEN COALESCE(t.sex, '') = 'NHR103-001' THEN '男'
        WHEN COALESCE(t.sex, '') = 'NHR103-002' THEN '女'
        ELSE '未知'
    END AS gender_name,
    CASE
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-001' THEN '137077'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-002' THEN '65787'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-003' THEN '65786'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-004' THEN '65785'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-005' THEN '65784'
        ELSE NULL
    END AS nursing_grade_code,
    CASE
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-001' THEN '1'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-002' THEN '2'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-003' THEN '3'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-004' THEN '4'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-005' THEN '5'
        ELSE NULL
    END AS nursing_grade_no,
    CASE
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-001' THEN '士级'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-002' THEN '师级/助理'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-003' THEN '中级'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-004' THEN '副高'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-005' THEN '正高'
        ELSE NULL
    END AS nursing_grade_name,
    CASE
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-001' THEN '101755'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-002' THEN '101754'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-003' THEN '101753'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-004' THEN '101752'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-005' THEN '101751'
        ELSE NULL
    END AS nursing_level_code,
    CASE
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-001' THEN '1'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-002' THEN '2'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-003' THEN '3'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-004' THEN '4'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-005' THEN '5'
        ELSE NULL
    END AS nursing_level_no,
    CASE
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-001' THEN '护士'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-002' THEN '护师'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-003' THEN '主管护师'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-004' THEN '副主任护师'
        WHEN COALESCE(t.nurs_title_now, '') = 'NHR132-005' THEN '主任护师'
        ELSE NULL
    END AS nursing_level_name,
    t.in_hosp_at::date AS entry_date_at,
    CASE
        WHEN t.in_hosp_at IS NOT NULL THEN EXTRACT(YEAR FROM AGE(NOW(), t.in_hosp_at))
        ELSE 0
    END AS working_years,
    CASE
        WHEN t.cert_no_now IS NOT NULL AND BTRIM(COALESCE(t.cert_no_now, '')) <> ''
             AND (t.cert_end_date_now IS NULL OR t.cert_end_date_now >= NOW()) THEN '98175'
        ELSE '98176'
    END AS nurse_cert_flag,
    CASE
        WHEN osn.ward_code IS NOT NULL AND osn.ward_code <> '' THEN '98175'
        ELSE '98176'
    END AS ward_nurse_flag,
    CASE
        WHEN COALESCE(osn.ward_name, osn.dept_name, t.work_dept_name, '') LIKE '%ICU%' THEN '98175'
        ELSE '98176'
    END AS icu_flag,
    CASE
        WHEN COALESCE(osn.ward_name, osn.dept_name, t.work_dept_name, '') LIKE '%儿科%' THEN '98175'
        ELSE '98176'
    END AS pediatric_dept_flag,
    CASE
        WHEN EXTRACT(YEAR FROM AGE(NOW(), t.in_hosp_at)) < 5 THEN '98175'
        ELSE '98176'
    END AS work_year_lt_5_flag,
    CASE
        WHEN EXTRACT(YEAR FROM AGE(NOW(), t.in_hosp_at)) >= 20 THEN '98175'
        ELSE '98176'
    END AS work_year_ge_20_flag,
    bop.code AS hospital_area_id,
    bop.code AS hospital_area_no,
    m.hosp_scope_soid AS hosp_scope_soid,
    bop.id AS hospital_soid,
    'WN_NIS' AS sys_soid,
    COALESCE(t.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    'NIS_NHRS_EMPLOYEE' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    t.lake_modified_at::varchar AS source_table_created_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at,
    CASE
        WHEN POSITION('博士' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('博士' IN COALESCE(t.highest_degree, '')) > 0 THEN '145458'
        WHEN POSITION('硕士' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('硕士' IN COALESCE(t.highest_degree, '')) > 0 THEN '145461'
        WHEN POSITION('研究生' IN COALESCE(t.highest_education, '')) > 0 THEN '145461'
        WHEN POSITION('本科' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('学士' IN COALESCE(t.highest_education, '')) > 0 THEN '145467'
        WHEN POSITION('大专' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('专科' IN COALESCE(t.highest_education, '')) > 0 THEN '145472'
        WHEN POSITION('中专' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('中等职业' IN COALESCE(t.highest_education, '')) > 0 THEN '145478'
        ELSE NULL
    END AS education_code,
    CASE
        WHEN COALESCE(BTRIM(t.highest_education), '') = '' THEN NULL
        ELSE BTRIM(t.highest_education)
    END AS education_no,
    CASE
        WHEN POSITION('博士' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('博士' IN COALESCE(t.highest_degree, '')) > 0 THEN '博士研究生毕业'
        WHEN POSITION('硕士' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('硕士' IN COALESCE(t.highest_degree, '')) > 0 THEN '硕士研究生毕业'
        WHEN POSITION('研究生' IN COALESCE(t.highest_education, '')) > 0 THEN '硕士研究生毕业'
        WHEN POSITION('本科' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('学士' IN COALESCE(t.highest_education, '')) > 0 THEN '大学本科教育'
        WHEN POSITION('大专' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('专科' IN COALESCE(t.highest_education, '')) > 0 THEN '大学专科教育'
        WHEN POSITION('中专' IN COALESCE(t.highest_education, '')) > 0
          OR POSITION('中等职业' IN COALESCE(t.highest_education, '')) > 0 THEN '中等职业教育'
        WHEN COALESCE(BTRIM(t.highest_education), '') = '' THEN NULL
        ELSE BTRIM(t.highest_education)
    END AS education_name,
    CASE
        WHEN t.in_hosp_at IS NULL THEN NULL
        ELSE EXTRACT(YEAR FROM AGE(CURRENT_DATE, t.in_hosp_at::date))::smallint
    END AS work_years,
    '98176' AS non_nurse_post_flag,
    CASE
        WHEN t.in_hosp_at IS NOT NULL AND t.in_hosp_at >= CURRENT_DATE - INTERVAL '1 year' THEN '98175'
        ELSE '98176'
    END AS new_hire_flag,
    CASE
        WHEN lv.leave_at IS NOT NULL AND lv.leave_at >= CURRENT_DATE - INTERVAL '1 year' THEN '98175'
        ELSE '98176'
    END AS new_leave_flag,
    CASE
        WHEN lv.leave_at IS NOT NULL AND lv.leave_at >= CURRENT_DATE - INTERVAL '1 year'
             AND (POSITION('自愿' IN COALESCE(lv.leave_reason, '')) > 0
                  OR POSITION('主动' IN COALESCE(lv.leave_reason, '')) > 0
                  OR POSITION('辞职' IN COALESCE(lv.leave_reason, '')) > 0) THEN '98175'
        ELSE '98176'
    END AS vol_resign_flg
FROM tmp.tmp_nis_qctag_hrc_main m
INNER JOIN ods_nms.nsqi_nhrs_employee t
    ON m.employee_id = t.emp_id
INNER JOIN public.basedata_organization bop
    ON t.hosp_code = bop.code
    AND bop.is_del = '0'
LEFT JOIN ods_nms.nsqi_org_structure_node osn
    ON t.hosp_code = osn.hosp_code
    AND t.work_dept_code = osn.ward_code
LEFT JOIN tmp.tmp_nis_qctag_hrc_01_leave lv
    ON m.employee_id = lv.employee_id
    AND m.hosp_scope_soid = lv.hosp_scope_soid
ORDER BY m.report_detail_id,
    CASE
        WHEN t.work_dept_code = osn.ward_code THEN 1
        ELSE 9
    END,
    osn.node_id
;

CREATE INDEX idx_tmp_nis_qctag_hrc_01_base_key ON tmp.tmp_nis_qctag_hrc_01_base(report_detail_id, stat_date_at, hosp_scope_soid, sys_soid);

-- ========== 99 最终宽表 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_99_final;

CREATE TABLE tmp.tmp_nis_qctag_hrc_99_final
(
    report_detail_id varchar(64),
    stat_date_at varchar(8),
    stat_type_no varchar(64),
    stat_type_name varchar(64),
    stat_source_no varchar(64),
    stat_source_name varchar(64),
    stat_dat_ver timestamp,
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    employee_id varchar(64),
    employee_no varchar(64),
    employee_name varchar(128),
    gender_code varchar(64),
    gender_no varchar(64),
    gender_name varchar(128),
    nursing_grade_code varchar(64),
    nursing_grade_no varchar(64),
    nursing_grade_name varchar(128),
    nursing_level_code varchar(64),
    nursing_level_no varchar(64),
    nursing_level_name varchar(128),
    entry_date_at date,
    working_years numeric(9,2),
    nurse_cert_flag varchar(8),
    ward_nurse_flag varchar(8),
    icu_flag varchar(8),
    pediatric_dept_flag varchar(8),
    work_year_lt_5_flag varchar(8),
    work_year_ge_20_flag varchar(8),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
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
    local_table_created_at varchar(64),
    education_code varchar(64),
    education_no varchar(64),
    education_name varchar(128),
    work_years smallint,
    non_nurse_post_flag varchar(8),
    new_hire_flag varchar(8),
    new_leave_flag varchar(8),
    vol_resign_flg varchar(8)
);

INSERT INTO tmp.tmp_nis_qctag_hrc_99_final
(
    report_detail_id,
    stat_date_at,
    stat_type_no,
    stat_type_name,
    stat_source_no,
    stat_source_name,
    stat_dat_ver,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    employee_id,
    employee_no,
    employee_name,
    gender_code,
    gender_no,
    gender_name,
    nursing_grade_code,
    nursing_grade_no,
    nursing_grade_name,
    nursing_level_code,
    nursing_level_no,
    nursing_level_name,
    entry_date_at,
    working_years,
    nurse_cert_flag,
    ward_nurse_flag,
    icu_flag,
    pediatric_dept_flag,
    work_year_lt_5_flag,
    work_year_ge_20_flag,
    hospital_area_id,
    hospital_area_no,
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
    education_code,
    education_no,
    education_name,
    work_years,
    non_nurse_post_flag,
    new_hire_flag,
    new_leave_flag,
    vol_resign_flg
)
SELECT
    f.report_detail_id,
    f.stat_date_at,
    f.stat_type_no,
    f.stat_type_name,
    f.stat_source_no,
    f.stat_source_name,
    f.stat_dat_ver,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.employee_id,
    f.employee_no,
    f.employee_name,
    f."gender_code",
    f."gender_no",
    f."gender_name",
    f.nursing_grade_code,
    f.nursing_grade_no,
    f.nursing_grade_name,
    f.nursing_level_code,
    f.nursing_level_no,
    f.nursing_level_name,
    f.entry_date_at,
    f.working_years,
    f.nurse_cert_flag,
    f.ward_nurse_flag,
    f.icu_flag,
    f.pediatric_dept_flag,
    f.work_year_lt_5_flag,
    f.work_year_ge_20_flag,
    f.hospital_area_id,
    f.hospital_area_no,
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
    f.education_code,
    f.education_no,
    f.education_name,
    f.work_years,
    f.non_nurse_post_flag,
    f.new_hire_flag,
    f.new_leave_flag,
    f.vol_resign_flg
FROM tmp.tmp_nis_qctag_hrc_01_base f
INNER JOIN tmp.tmp_nis_qctag_hrc_main m
    ON f.report_detail_id = m.report_detail_id
    AND f.stat_date_at = m.stat_date_at
    AND f.hosp_scope_soid = m.hosp_scope_soid
    AND f.sys_soid = m.sys_soid
;

-- ========== DELETE + INSERT（按统计日替换） ==========
DELETE FROM public.nis_qctag_hrc t
USING tmp.tmp_nis_qctag_hrc_main m
WHERE
    t.report_detail_id = m.report_detail_id
    AND t.stat_date_at = m.stat_date_at
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.nis_qctag_hrc
(
    report_detail_id,
    stat_date_at,
    stat_type_no,
    stat_type_name,
    stat_source_no,
    stat_source_name,
    stat_dat_ver,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    employee_id,
    employee_no,
    employee_name,
    gender_code,
    gender_no,
    gender_name,
    nursing_grade_code,
    nursing_grade_no,
    nursing_grade_name,
    nursing_level_code,
    nursing_level_no,
    nursing_level_name,
    entry_date_at,
    working_years,
    nurse_cert_flag,
    ward_nurse_flag,
    icu_flag,
    pediatric_dept_flag,
    work_year_lt_5_flag,
    work_year_ge_20_flag,
    hospital_area_id,
    hospital_area_no,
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
    education_code,
    education_no,
    education_name,
    work_years,
    non_nurse_post_flag,
    new_hire_flag,
    new_leave_flag,
    vol_resign_flg
)
SELECT
    f.report_detail_id,
    f.stat_date_at,
    f.stat_type_no,
    f.stat_type_name,
    f.stat_source_no,
    f.stat_source_name,
    f.stat_dat_ver,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.employee_id,
    f.employee_no,
    f.employee_name,
    f."gender_code",
    f."gender_no",
    f."gender_name",
    f.nursing_grade_code,
    f.nursing_grade_no,
    f.nursing_grade_name,
    f.nursing_level_code,
    f.nursing_level_no,
    f.nursing_level_name,
    f.entry_date_at,
    f.working_years,
    f.nurse_cert_flag,
    f.ward_nurse_flag,
    f.icu_flag,
    f.pediatric_dept_flag,
    f.work_year_lt_5_flag,
    f.work_year_ge_20_flag,
    f.hospital_area_id,
    f.hospital_area_no,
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
    f.education_code,
    f.education_no,
    f.education_name,
    f.work_years,
    f.non_nurse_post_flag,
    f.new_hire_flag,
    f.new_leave_flag,
    f.vol_resign_flg
FROM tmp.tmp_nis_qctag_hrc_99_final f
;

-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_01_leave;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_01_base;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_99_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hrc_main;

