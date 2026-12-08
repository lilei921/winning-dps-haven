-- group: QC-临床检验专业 
-- job_id: 493921200386308099 
-- job_name: MEDTECH_LIS_ITEM_MEASURED_60 
-- job_update_time: 2026-07-06 15:47:24 
-- exported_at: 2026-07-07T10:28:09 
-- ============================================================ 
-- MEDTECH_LIS_ITEM_MEASURED FIXED SQL 
-- Generated: Database-verified column additions 
-- Timestamp: 2026-06-13 
-- ============================================================ 
-- ============================================================ 
-- MEDTECH_LIS_ITEM_MEASURED 医技检验质控 HDW 抽取脚本 
-- 目标表：public.medtech_lis_item_measured 
-- 源库：ods 
-- 目标库：public 
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_item_measured_main; 

CREATE TABLE 
  tmp.tmp_medtech_lis_item_measured_main ( 
    item_measured_id varchar(64), 
    hosp_scope_soid varchar(64), 
    sys_soid varchar(64), 
    test_id varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_medtech_lis_item_measured_main ( 
    item_measured_id, 
    hosp_scope_soid, 
    sys_soid, 
    test_id 
  ) 
SELECT 
  DISTINCT qc.resultno:: varchar as item_measured_id, 
  COALESCE(bop.parent_id, bop.id) as hosp_scope_soid, 
  'WN_LIS' as sys_soid, 
  tt.testid:: varchar AS test_id 
from 
  ods_wn_lis.qc_result qc 
  inner join public.basedata_organization bop on (qc.hospitalcode = bop.code) 
  AND bop.is_del = '0' 
  INNER join ods_wn_lis.lis_instrument i on qc.instid:: varchar = i.instid:: varchar 
  and qc.hospitalcode = i.hospitalcode 
  INNER join ods_wn_lis.lis_item li on qc.itemcode = li.itemcode 
  and qc.hospitalcode = li.hospitalcode 
  INNER join ods_wn_lis.qc_testtarget tt on qc.instid:: varchar = tt.instid:: varchar 
  and qc.itemcode = tt.itemcode 
WHERE 
  ( 
    qc.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR li.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR tt.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_item_measured_final; 

CREATE TABLE 
  tmp.tmp_medtech_lis_item_measured_final ( 
    item_measured_id varchar(64), 
    test_id varchar(64), 
    hospital_area_id varchar(64), 
    hospital_area_no varchar(64), 
    hosp_scope_soid varchar(64), 
    hospital_soid varchar(64), 
    sys_soid varchar(64), 
    is_del smallint, 
    created_at timestamp, 
    modified_at timestamp, 
    qc_at timestamp, 
    dept_id varchar(64), 
    dept_no varchar(64), 
    dept_name varchar(64), 
    inst_id varchar(64), 
    inst_code varchar(64), 
    inst_name varchar(64), 
    item_id varchar(64), 
    item_no varchar(64), 
    item_name varchar(128), 
    lab_dept_flag varchar(8), 
    cv_value numeric, 
    target_value numeric, 
    cv_need_flag varchar(8), 
    local_table_created_at timestamp, 
    source_table_created_at timestamp, 
    current_status varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_medtech_lis_item_measured_final ( 
    item_measured_id, 
    test_id, 
    hospital_area_id, 
    hospital_area_no, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    qc_at, 
    dept_id, 
    dept_no, 
    dept_name, 
    inst_id, 
    inst_code, 
    inst_name, 
    item_id, 
    item_no, 
    item_name, 
    lab_dept_flag, 
    cv_value, 
    target_value, 
    cv_need_flag, 
    local_table_created_at, 
    source_table_created_at, 
    current_status 
  ) 
SELECT 
  qc.resultno:: varchar as item_measured_id, 
  tt.testid:: varchar AS test_id, 
  qc.hospitalcode as hospital_area_id, 
  qc.hospitalcode as hospital_area_no, 
  COALESCE(bop.parent_id, bop.id) as hosp_scope_soid, 
  bop.id as hospital_soid, 
  'WN_LIS' as sys_soid, 
  0:: smallint as is_del, 
  now() as created_at, 
  now() as modified_at, 
  qc.testdate as qc_at, 
  COALESCE(sys_dept.deptcode, i.deptno) AS dept_id, 
  COALESCE(sys_dept.deptcode, i.deptno) AS dept_no, 
  sys_dept.deptname AS dept_name, 
  qc.instid:: varchar || '_' || bop.code as inst_id, 
  -- FIXED: 与MEDTECH_LAB_DICT_ITEM格式一致 
  i.instcode as inst_code, 
  i.instname as inst_name, 
  qc.itemcode as item_id, 
  qc.itemcode as item_no, 
  li.itemname as item_name, 
  '98176' as lab_dept_flag, 
  tt.cv as cv_value, 
  tt.target as target_value, 
  case 
    when tt.target is not null then '98175' 
    else '98176' 
  end as cv_need_flag, 
  now() as local_table_created_at, 
  qc.lake_modified_at AS source_table_created_at, 
  '1' AS current_status -- TODO: Need KB for current status logic 
from 
  ods_wn_lis.qc_result qc 
  inner join public.basedata_organization bop on (qc.hospitalcode = bop.code) 
  AND bop.is_del = '0' 
  INNER join ods_wn_lis.lis_instrument i on qc.instid:: varchar = i.instid:: varchar 
  and qc.hospitalcode = i.hospitalcode 
  LEFT join ods_wn_lis.sys_dept sys_dept on i.deptno = sys_dept.deptid:: varchar 
  and i.hospitalcode = sys_dept.hospitalcode 
  INNER join ods_wn_lis.lis_item li on qc.itemcode = li.itemcode 
  and qc.hospitalcode = li.hospitalcode 
  INNER join ods_wn_lis.qc_testtarget tt on qc.instid:: varchar = tt.instid:: varchar 
  and qc.itemcode = tt.itemcode 
WHERE 
  ( 
    qc.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR li.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR tt.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

DELETE FROM 
  public.medtech_lis_item_measured t USING tmp.tmp_medtech_lis_item_measured_main m 
WHERE 
  t.item_measured_id = m.item_measured_id 
  AND t.hosp_scope_soid = m.hosp_scope_soid 
  AND t.sys_soid = m.sys_soid 
  AND t.test_id = m.test_id; 

INSERT INTO 
  public.medtech_lis_item_measured ( 
    item_measured_id, 
    test_id, 
    hospital_area_id, 
    hospital_area_no, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    qc_at, 
    dept_id, 
    dept_no, 
    dept_name, 
    inst_id, 
    inst_code, 
    inst_name, 
    item_id, 
    item_no, 
    item_name, 
    lab_dept_flag, 
    cv_value, 
    target_value, 
    cv_need_flag, 
    local_table_created_at, 
    source_table_created_at, 
    current_status 
  ) 
SELECT 
  DISTINCT ON ( 
    f.item_measured_id, 
    f.hosp_scope_soid, 
    f.sys_soid, 
    f.test_id 
  ) f.item_measured_id AS item_measured_id, 
  f.test_id AS test_id, 
  f.hospital_area_id AS hospital_area_id, 
  f.hospital_area_no AS hospital_area_no, 
  f.hosp_scope_soid AS hosp_scope_soid, 
  f.hospital_soid AS hospital_soid, 
  f.sys_soid AS sys_soid, 
  f.is_del AS is_del, 
  f.created_at AS created_at, 
  f.modified_at AS modified_at, 
  f.qc_at AS qc_at, 
  f.dept_id AS dept_id, 
  f.dept_no AS dept_no, 
  f.dept_name AS dept_name, 
  f.inst_id AS inst_id, 
  f.inst_code AS inst_code, 
  f.inst_name AS inst_name, 
  f.item_id AS item_id, 
  f.item_no AS item_no, 
  f.item_name AS item_name, 
  f.lab_dept_flag AS lab_dept_flag, 
  f.cv_value AS cv_value, 
  f.target_value AS target_value, 
  f.cv_need_flag AS cv_need_flag, 
  f.local_table_created_at AS local_table_created_at, 
  f.source_table_created_at AS source_table_created_at, 
  f.current_status AS current_status 
FROM 
  tmp.tmp_medtech_lis_item_measured_final f 
  INNER JOIN tmp.tmp_medtech_lis_item_measured_main m ON f.item_measured_id = m.item_measured_id 
  AND f.hosp_scope_soid = m.hosp_scope_soid 
  AND f.sys_soid = m.sys_soid 
  AND f.test_id = m.test_id 
ORDER BY 
  f.item_measured_id, 
  f.hosp_scope_soid, 
  f.sys_soid, 
  f.test_id; 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_item_measured_final; 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_item_measured_main;

