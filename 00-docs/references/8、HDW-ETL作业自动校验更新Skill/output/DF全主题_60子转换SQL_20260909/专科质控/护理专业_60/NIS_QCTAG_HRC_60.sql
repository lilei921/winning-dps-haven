-- ============================================================ 
-- 护理专项_人员配置统计(NIS_QCTAG_HRC) 数据获取SQL 
-- 源表: ods.nsqi_nhrs_employee, ods.nsqi_org_structure_node, ods.nsqi_nhrs_employee_cert 
-- 目标表: public.nis_qctag_hrc 
-- 生成日期: 2026-05-14 
-- ============================================================ 
-- 需求 PL_60805_V24_20240102（需求号：238365）本次新增字段(4个)： 
--   EDUCATION_CODE  学历代码      <- ods_nms.nsqi_nhrs_employee.highest_education 文本映射为术语 97844 代码 
--   EDUCATION_NO    学历编码      <- ods_nms.nsqi_nhrs_employee.highest_education 源文本编码原样保留 
--   EDUCATION_NAME  学历名称      <- ods_nms.nsqi_nhrs_employee.highest_education（硕士/博士兼容 highest_degree） 
--   WORK_YEARS      护龄年限(整数) <- 按 AGE(CURRENT_DATE, in_hosp_at) 取满整年，SMALLINT 
-- 口径说明: 
--   1) 学历代码值域按目标表说明文档 术语97844 硬编码映射: 
--      145478:中等职业教育 / 145472:大学专科教育 / 145467:大学本科教育 
--      145461:硕士研究生毕业 / 145458:博士研究生毕业 
--      源字段为自由文本，采用"先长后短"的互斥模糊匹配，未识别时置 NULL 而非兜底值。 
--   2) 研究生学历在 highest_education 中可能只写"研究生"，需借 highest_degree(学位)区分硕士/博士。 
--   3) WORK_YEARS 与既有 working_years 同源但类型不同：working_years 为原有字段(NUMERIC，
--      入职为空时兜底 0)，WORK_YEARS 为本次新增的 SMALLINT 护龄，入职为空时置 NULL 以区分"未采集"。 
-- ============================================================ 
-- Step 1: 创建临时表存储源数据，预先计算所有复杂字段 
DROP TABLE 
  IF EXISTS tmp.tmp_nsqi_nhrs_employee_hrc; 

CREATE TABLE 
  tmp.tmp_nsqi_nhrs_employee_hrc AS 
SELECT 
  t.emp_id, 
  t.emp_no, 
  t.emp_name, 
  t.hosp_code, 
  t.in_hosp_at, 
  t.dept_code, 
  t.dept_name, 
  t.work_dept_code, 
  t.work_dept_name, 
  t.sex, 
  t.nurs_title_now, 
  t.work_status, 
  t.cert_end_date_now, 
  t.highest_education, 
  t.highest_degree, 
  t.lake_modified_at, 
  t.lake_del_flag, 
  -- 组织节点信息 
  osn.node_id AS org_node_id, 
  COALESCE(osn.ward_code, osn.dept_code, t.work_dept_code, '') AS ward_no, 
  COALESCE(osn.ward_name, osn.dept_name, t.work_dept_name, '') AS ward_name, 
  COALESCE(osn.dept_code, t.work_dept_code, '') AS org_dept_no, 
  COALESCE(osn.dept_name, t.work_dept_name, '') AS org_dept_name, 
  -- 报告明细ID：emp_id作为主键 
  t.emp_id AS report_detail_id, 
  -- 统计日期：当前日期 
  --TO_CHAR(NOW(), 'YYYYMMDD') AS stat_date_at, 
  TO_CHAR(CURRENT_DATE, 'YYYYMMDD') AS stat_date_at, 
  -- 统计报告类型编码/名称（日报） 
  '01' AS stat_type_no, 
  '日报' AS stat_type_name, 
  -- 统计数据来源编码/名称 
  '01' AS stat_source_no, 
  '业务定期汇总' AS stat_source_name, 
  -- 报告刷新时间戳 
  NOW() AS stat_dat_ver, 
  -- 性别代码/编码/名称 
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
  -- 护士等级代码/编码/名称（术语65783） 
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
  -- 护士级别代码/编码/名称（术语97324） 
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
  -- 入职日期 
  t.in_hosp_at:: date AS entry_date_at, 
  -- 工作年限（从入职日期计算，单位年） 
  CASE 
    WHEN t.in_hosp_at IS NOT NULL THEN EXTRACT( 
      YEAR 
      FROM 
        AGE(NOW(), t.in_hosp_at) 
    ) 
    ELSE 0 
  END AS working_years, 
  -- 护士执照有效标识（cert_end_date_now为NULL默认有效，未过期则有效） 
  CASE 
    WHEN t.cert_end_date_now IS NULL THEN '98175' -- NULL 默认有效 
    WHEN t.cert_end_date_now >= NOW() THEN '98175' -- 未过期有效 
    ELSE '98176' -- 过期无效 
  END AS nurse_cert_flag, 
  -- 病区护士标识（根据科室名称判断，有病区的为病区护士） 
  CASE 
    WHEN osn.ward_code IS NOT NULL 
    AND osn.ward_code != '' THEN '98175' 
    ELSE '98176' 
  END AS ward_nurse_flag, 
  -- ICU护士标识（科室名称包含ICU） 
  CASE 
    WHEN COALESCE(osn.ward_name, osn.dept_name, t.work_dept_name, '') LIKE '%ICU%' THEN '98175' 
    ELSE '98176' 
  END AS icu_flag, 
  -- 儿科护士标识（科室名称包含儿科） 
  CASE 
    WHEN COALESCE(osn.ward_name, osn.dept_name, t.work_dept_name, '') LIKE '%儿科%' THEN '98175' 
    ELSE '98176' 
  END AS pediatric_dept_flag, 
  -- 5年以下护士标识 
  CASE 
    WHEN EXTRACT( 
      YEAR 
      FROM 
        AGE(NOW(), t.in_hosp_at) 
    ) < 5 THEN '98175' 
    ELSE '98176' 
  END AS work_year_lt_5_flag, 
  -- 20年及以上护士标识 
  CASE 
    WHEN EXTRACT( 
      YEAR 
      FROM 
        AGE(NOW(), t.in_hosp_at) 
    ) >= 20 THEN '98175' 
    ELSE '98176' 
  END AS work_year_ge_20_flag, 
  -- 新增: 学历代码（术语97844，按学历文本互斥模糊匹配，先长后短，未识别置 NULL） 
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
  -- 新增: 学历编码（源系统原始编码/文本，为空串时归一为 NULL） 
  CASE 
    WHEN COALESCE(BTRIM(t.highest_education), '') = '' THEN NULL 
    ELSE BTRIM(t.highest_education) 
  END AS education_no, 
  -- 新增: 学历名称（标准化名称，未识别时回落到源文本，保留原始信息可追溯） 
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
  -- 新增: 护龄年限（满整年，入职日期缺失时置 NULL） 
  CASE 
    WHEN t.in_hosp_at IS NULL THEN NULL 
    ELSE EXTRACT( 
      YEAR 
      FROM 
        AGE(CURRENT_DATE, t.in_hosp_at:: date) 
    ):: smallint 
  END AS work_years 
FROM 
  ods_nms.nsqi_nhrs_employee t 
  INNER JOIN public.basedata_organization bop ON ( 
    t.hosp_code = bop.code 
    AND bop.is_del = '0' --AND bop.parent_id IS NOT NULL 
  ) 
  LEFT JOIN LATERAL ( 
    SELECT 
      osn.node_id, 
      osn.ward_code, 
      osn.ward_name, 
      osn.dept_code, 
      osn.dept_name 
    FROM 
      ods_nms.nsqi_org_structure_node osn 
    WHERE 
      t.hosp_code = osn.hosp_code 
      AND ( 
        t.work_dept_code = osn.ward_code 
        OR t.work_dept_code = osn.dept_code 
        OR t.dept_code = osn.dept_code 
        OR t.work_dept_name = osn.dept_name 
        OR t.dept_name = osn.dept_name 
      ) 
    ORDER BY 
      CASE 
        WHEN t.work_dept_code = osn.ward_code THEN 1 
        WHEN t.work_dept_code = osn.dept_code THEN 2 
        WHEN t.dept_code = osn.dept_code THEN 3 
        WHEN t.work_dept_name = osn.dept_name THEN 4 
        WHEN t.dept_name = osn.dept_name THEN 5 
        ELSE 9 
      END, 
      osn.node_id 
    LIMIT 
      1 
  ) osn ON TRUE; 

-- Step 2: 更新目标表已存在的记录 
UPDATE 
  public.nis_qctag_hrc tgt 
SET 
  --stat_date_at = TO_TIMESTAMP(src.stat_date_at, 'YYYYMMDD')  
  stat_date_at = src.stat_date_at, 
  stat_type_no = src.stat_type_no, 
  stat_type_name = src.stat_type_name, 
  stat_source_no = src.stat_source_no, 
  stat_source_name = src.stat_source_name, 
  stat_dat_ver = src.stat_dat_ver, 
  ward_id = src.org_node_id, 
  ward_no = src.ward_no, 
  ward_name = src.ward_name, 
  dept_id = src.org_node_id, 
  dept_no = src.org_dept_no, 
  dept_name = src.org_dept_name, 
  employee_id = src.emp_id, 
  employee_no = COALESCE(src.emp_no, ''), 
  employee_name = src.emp_name, 
  gender_code = src.gender_code, 
  gender_no = src.gender_no, 
  gender_name = src.gender_name, 
  nursing_grade_code = src.nursing_grade_code, 
  nursing_grade_no = src.nursing_grade_no, 
  nursing_grade_name = src.nursing_grade_name, 
  nursing_level_code = src.nursing_level_code, 
  nursing_level_no = src.nursing_level_no, 
  nursing_level_name = src.nursing_level_name, 
  entry_date_at = src.entry_date_at, 
  working_years = src.working_years, 
  nurse_cert_flag = src.nurse_cert_flag, 
  ward_nurse_flag = src.ward_nurse_flag, 
  icu_flag = src.icu_flag, 
  pediatric_dept_flag = src.pediatric_dept_flag, 
  work_year_lt_5_flag = src.work_year_lt_5_flag, 
  work_year_ge_20_flag = src.work_year_ge_20_flag, 
  education_code = src.education_code, 
  education_no = src.education_no, 
  education_name = src.education_name, 
  work_years = src.work_years, 
  hospital_area_id = bop.code, 
  hospital_area_no = bop.code, 
  is_del = COALESCE(src.lake_del_flag, 0):: smallint, 
  modified_at = NOW(), 
  local_modified_at = NOW(), 
  source_table_created_at = src.lake_modified_at:: varchar 
FROM 
  tmp.tmp_nsqi_nhrs_employee_hrc src 
  INNER JOIN public.basedata_organization bop ON ( 
    src.hosp_code = bop.code 
    AND bop.is_del = '0' --AND bop.parent_id IS NOT NULL 
  ) 
WHERE 
  tgt.report_detail_id = src.report_detail_id:: varchar 
  and tgt.stat_date_at = src.stat_date_at --AND tgt.hosp_scope_soid = bop.parent_id 
  AND tgt.hosp_scope_soid = bop.id --AND tgt.hospital_soid = bop.code 
  AND tgt.hospital_soid = bop.id 
  AND tgt.sys_soid = 'WN_NIS'; 

-- Step 3: 从临时表插入目标表（不存在记录时插入） 
INSERT INTO 
  public.nis_qctag_hrc ( 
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
    education_code, 
    education_no, 
    education_name, 
    work_years, 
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
    local_table_created_at 
  ) 
SELECT 
  src.report_detail_id:: varchar, 
  --TO_TIMESTAMP(src.stat_date_at, 'YYYYMMDD') 
  src.stat_date_at, 
  src.stat_type_no, 
  src.stat_type_name, 
  src.stat_source_no, 
  src.stat_source_name, 
  src.stat_dat_ver, 
  src.org_node_id, 
  src.ward_no, 
  src.ward_name, 
  src.org_node_id, 
  src.org_dept_no, 
  src.org_dept_name, 
  src.emp_id, 
  COALESCE(src.emp_no, ''), 
  src.emp_name, 
  src.gender_code, 
  src.gender_no, 
  src.gender_name, 
  src.nursing_grade_code, 
  src.nursing_grade_no, 
  src.nursing_grade_name, 
  src.nursing_level_code, 
  src.nursing_level_no, 
  src.nursing_level_name, 
  src.entry_date_at, 
  src.working_years, 
  src.nurse_cert_flag, 
  src.ward_nurse_flag, 
  src.icu_flag, 
  src.pediatric_dept_flag, 
  src.work_year_lt_5_flag, 
  src.work_year_ge_20_flag, 
  src.education_code, 
  src.education_no, 
  src.education_name, 
  src.work_years, 
  bop.code, 
  bop.code, 
  --bop.parent_id, 
  bop.id, 
  --bop.code, 
  bop.id, 
  'WN_NIS', 
  COALESCE(src.lake_del_flag, 0):: smallint, 
  NOW(), 
  NOW(), 
  'NIS_NHRS_EMPLOYEE', 
  '0', 
  NOW(), 
  NOW(), 
  src.lake_modified_at:: varchar, 
  NOW() 
FROM 
  tmp.tmp_nsqi_nhrs_employee_hrc src 
  INNER JOIN public.basedata_organization bop ON ( 
    src.hosp_code = bop.code 
    AND bop.is_del = '0' -- AND bop.parent_id IS NOT NULL 
  ) 
WHERE 
  NOT EXISTS ( 
    SELECT 
      1 
    FROM 
      public.nis_qctag_hrc e 
    WHERE 
      e.report_detail_id = src.report_detail_id:: varchar 
      and e.stat_date_at = src.stat_date_at --AND e.hosp_scope_soid = bop.parent_id 
      AND e.hosp_scope_soid = bop.id -- AND e.hospital_soid = bop.code 
      AND e.hospital_soid = bop.id 
      AND e.sys_soid = 'WN_NIS' 
  ); 

-- Step 4: 清理临时表 
DROP TABLE 
  IF EXISTS tmp.tmp_nsqi_nhrs_employee_hrc; 

-- ============================================================ 
-- 字段映射说明: 
-- ============================================================ 
-- | 目标字段                | 源表字段                          | 说明 | 
-- |-------------------------|-----------------------------------|------| 
-- | report_detail_id        | emp_id                            | 报告明细标识(员工ID) | 
-- | stat_date_at            | NOW() -> YYYYMMDD                 | 统计日期(当前日期) | 
-- | stat_type_no            | '01'                              | 日报 | 
-- | stat_source_no          | '01'                              | 业务定期汇总 | 
-- | stat_dat_ver            | NOW()                             | 报告刷新时间戳 | 
-- | ward_id                 | org_node_id                       | 病区标识 | 
-- | ward_no                 | ward_code/dept_code/work_dept_code| 病区编码 | 
-- | ward_name               | ward_name/dept_name/work_dept_name| 病区名称 | 
-- | dept_id                 | org_node_id                       | 科室标识 | 
-- | dept_no                 | dept_code/work_dept_code          | 科室编码 | 
-- | dept_name               | dept_name/work_dept_name          | 科室名称 | 
-- | employee_id             | emp_id                            | 员工标识 | 
-- | employee_no             | emp_no                            | 员工工号 | 
-- | employee_name           | emp_name                          | 员工姓名 | 
-- | gender_code             | sex -> 预计算                      | 性别代码(术语12535) | 
-- | gender_no               | sex -> 预计算                      | 性别编码(1/2/0) | 
-- | gender_name             | sex -> 预计算                      | 性别名称 | 
-- | nursing_grade_code      | nurs_title_now -> 预计算           | 护士等级代码(术语65783) | 
-- | nursing_grade_no        | nurs_title_now -> 预计算           | 护士等级编码 | 
-- | nursing_grade_name      | nurs_title_now -> 预计算           | 护士等级名称 | 
-- | nursing_level_code      | nurs_title_now -> 预计算           | 护士级别代码(术语97324) | 
-- | nursing_level_no        | nurs_title_now -> 预计算           | 护士级别编码 | 
-- | nursing_level_name      | nurs_title_now -> 预计算           | 护士级别名称 | 
-- | entry_date_at           | in_hosp_at::date                  | 入职日期 | 
-- | working_years           | AGE(NOW(), in_hosp_at)            | 工作年限(年) | 
-- | nurse_cert_flag         | cert_end_date_now >= NOW()        | 护士执照有效标识 | 
-- | ward_nurse_flag         | ward_code IS NOT NULL             | 病区护士标识 | 
-- | icu_flag                | dept_name LIKE '%ICU%'            | ICU护士标识 | 
-- | pediatric_dept_flag     | dept_name LIKE '%儿科%'           | 儿科护士标识 | 
-- | work_year_lt_5_flag     | working_years < 5                 | 5年以下护士标识 | 
-- | work_year_ge_20_flag    | working_years >= 20               | 20年及以上护士标识 | 
-- | education_code          | highest_education -> 术语97844映射 | 学历代码(新增) | 
-- | education_no            | highest_education                 | 学历编码(新增) | 
-- | education_name          | highest_education/highest_degree   | 学历名称(新增) | 
-- | work_years              | AGE(CURRENT_DATE, in_hosp_at)     | 护龄年限(整数，新增) | 
-- | hosp_scope_soid         | bop.parent_id                     | 医疗机构SOID | 
-- | hospital_soid           | bop.code                          | 医院SOID | 
-- | sys_soid                | 'WN_NIS'                          | 系统SOID | 
-- ============================================================ 
-- 
-- 编码映射: 
-- 性别: NHR103-001=男(50602), NHR103-002=女(50603) 
-- 护士职称: NHR132-001=士级(137077), NHR132-002=师级(65787), 
--          NHR132-003=中级(65786), NHR132-004=副高(65785), 
--          NHR132-005=正高(65784) 
-- 学历(术语97844): 145478=中等职业教育, 145472=大学专科教育, 145467=大学本科教育, 
--                 145461=硕士研究生毕业, 145458=博士研究生毕业 
-- ============================================================