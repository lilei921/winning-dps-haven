-- 1. 安全删除临时表（判断存在） 
DROP TABLE 
  IF EXISTS tmp.temp_dict_exam_inst; 
 
-- 2. 创建临时表（规范、非空、字段对齐） 
CREATE TABLE 
  tmp.temp_dict_exam_inst ( 
    exam_inst_id VARCHAR(64) NOT NULL, 
    exam_inst_no VARCHAR(64) NOT NULL, 
    exam_inst_name VARCHAR(128) NOT NULL, 
    pinyin VARCHAR(64) NULL, 
    wubi VARCHAR(64) NULL, 
    current_status VARCHAR(64) NOT NULL, 
    hospital_soid VARCHAR(64) NOT NULL, 
    sys_soid VARCHAR(64) NOT NULL, 
    is_del INT2 NOT NULL, 
    created_at TIMESTAMP(6) NULL, 
    modified_at TIMESTAMP(6) NULL, 
    hosp_scope_soid VARCHAR(64) NULL, 
    sys_data_source VARCHAR(32) NULL, 
    is_sync VARCHAR(8) NULL, 
    local_created_at TIMESTAMP(6) NULL, 
    local_modified_at TIMESTAMP(6) NULL, 
    source_table_created_at TIMESTAMP(6) NULL, 
    local_table_created_at TIMESTAMP(6) NULL, 
    dept_id VARCHAR(64) NULL, 
    dept_no VARCHAR(32) NULL, 
    dept_name VARCHAR(64) NULL, 
    device_type_no VARCHAR(32) NULL, 
    device_type_name VARCHAR(64) NULL, 
    inspection_date TIMESTAMP(6) NOT NULL, 
    next_inspection_date TIMESTAMP(6) NOT NULL, 
    use_status_no VARCHAR(32) NULL, 
    rn INT 
  ); 
 
-- 3. 插入临时表（语法修复、字段对齐、去重逻辑） 
INSERT INTO 
  tmp.temp_dict_exam_inst ( 
    exam_inst_id, 
    exam_inst_no, 
    exam_inst_name, 
    pinyin, 
    wubi, 
    current_status, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    hosp_scope_soid, 
    sys_data_source, 
    local_created_at, 
    local_modified_at, 
    source_table_created_at, 
    local_table_created_at, 
    dept_id, 
    dept_no, 
    dept_name, 
    device_type_no, 
    device_type_name, 
    inspection_date, 
    next_inspection_date, 
    use_status_no, 
    rn 
  ) 
SELECT 
  a.EXAM_EQUIPMENT_ID AS exam_inst_id, 
  a.EXAM_EQUIPMENT_ID AS exam_inst_no, 
  a.EQUIPMENT_NAME AS exam_inst_name, 
  NULL AS pinyin, 
  NULL AS wubi, 
  b.ENABLED_FLAG AS current_status, 
  '${HOSPITAL_SOID}' AS hospital_soid,  
  'WIN60' AS sys_soid, 
  a.IS_DEL AS is_del, 
  a.CREATED_AT AS created_at, 
  a.MODIFIED_AT AS modified_at, 
  '${HOSPITAL_SOID}' AS hosp_scope_soid, 
  'EXAM_EQUIPMENT' AS sys_data_source, 
  NULL AS local_created_at, 
  NULL AS local_modified_at, 
  a.CREATED_AT AS source_table_created_at, 
  NULL AS local_table_created_at, 
  -- 科室映射 
  CASE 
    WHEN a.EXAM_EQUIPMENT_ID = '453454797982472192' THEN '453484154125891584' 
    ELSE NULL 
  END AS dept_id, 
  CASE 
    WHEN a.EXAM_EQUIPMENT_ID = '4534547982472192' THEN '1001' 
    ELSE NULL 
  END AS dept_no, 
  CASE 
    WHEN a.EXAM_EQUIPMENT_ID = '453454797982472192' THEN '超声' 
    ELSE NULL 
  END AS dept_name, 
  -- 设备类型映射 
  CASE 
    a.MODALITY_NO 
    WHEN 'DEVICE_US' THEN '03' 
    WHEN 'DEVICE_CT' THEN '02' 
    WHEN 'DEVICE_DX' THEN '01' 
    ELSE '00' 
  END AS device_type_no, 
  CASE 
    a.MODALITY_NO 
    WHEN 'DEVICE_US' THEN '超声成像' 
    WHEN 'DEVICE_CT' THEN '磁共振成像' 
    WHEN 'DEVICE_DX' THEN 'X射线成像' 
    ELSE '其他类型' 
  END AS device_type_name, 
  '2026-01-01 00:00:00':: TIMESTAMP AS inspection_date, 
  '2099-01-01 00:00:00':: TIMESTAMP AS next_inspection_date, 
  -- 使用状态 
  CASE 
    WHEN b.ENABLED_FLAG = '98175' THEN '1' 
    ELSE '0' 
  END AS use_status_no, 
  -- 去重标记：同一设备取最新一条 
  ROW_NUMBER() OVER ( 
    PARTITION BY 
      a.EXAM_EQUIPMENT_ID 
    ORDER BY 
      a.MODIFIED_AT DESC 
  ) AS rn 
FROM 
  ods_win60.EXAM_EQUIPMENT a 
  INNER JOIN ods_win60.EXAM_EQUIPMENT_OPERATION b ON a.EXAM_EQUIPMENT_ID = b.EXAM_EQUIPMENT_ID 
WHERE 
  1 = 1; 
 
-- 4. 幂等删除：删除目标表旧数据（避免重复） 
DELETE FROM 
  public.dict_exam_inst 
WHERE 
  exam_inst_id IN ( 
    SELECT 
      exam_inst_id 
    FROM 
      tmp.temp_dict_exam_inst 
  ); 
 
-- 5. 写入正式表（只取最新一条 rn=1） 
INSERT INTO 
  public.dict_exam_inst ( 
    exam_inst_id, 
    exam_inst_no, 
    exam_inst_name, 
    pinyin, 
    wubi, 
    current_status, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    hosp_scope_soid, 
    sys_data_source, 
    local_created_at, 
    local_modified_at, 
    source_table_created_at, 
    local_table_created_at, 
    dept_id, 
    dept_no, 
    dept_name, 
    device_type_no, 
    device_type_name, 
    inspection_date, 
    next_inspection_date, 
    use_status_no 
  ) 
SELECT 
  exam_inst_id, 
  exam_inst_no, 
  exam_inst_name, 
  pinyin, 
  wubi, 
  current_status, 
  hospital_soid, 
  sys_soid, 
  is_del, 
  created_at, 
  modified_at, 
  hosp_scope_soid, 
  sys_data_source, 
  local_created_at, 
  local_modified_at, 
  source_table_created_at, 
  local_table_created_at, 
  dept_id, 
  dept_no, 
  dept_name, 
  device_type_no, 
  device_type_name, 
  inspection_date, 
  next_inspection_date, 
  use_status_no 
FROM 
  tmp.temp_dict_exam_inst 
WHERE 
  rn = 1; 
 
-- 6. 安全删除临时表 
DROP TABLE 
  IF EXISTS tmp.temp_dict_exam_inst;