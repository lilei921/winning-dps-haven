-- group: QC-临床检验专业 
-- job_id: 493920893296146434 
-- job_name: MEDTECH_LAB_DICT_ITEM_60 
-- job_update_time: 2026-07-06 15:47:31 
-- exported_at: 2026-07-07T10:28:09 
-- ============================================================ 
-- MEDTECH_LAB_DICT_ITEM FIXED SQL 
-- Generated: Database-verified column additions 
-- Timestamp: 2026-06-13 
-- ============================================================ 
-- ============================================================ 
-- MEDTECH_LAB_DICT_ITEM 医技检验质控 HDW 抽取脚本 
-- 目标表：public.medtech_lab_dict_item 
-- 源库：ods 
-- 目标库：public 
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lab_dict_item_main; 

CREATE TABLE 
  tmp.tmp_medtech_lab_dict_item_main ( 
    inst_id varchar(64), 
    item_id varchar(64), 
    hosp_scope_soid varchar(64), 
    sys_soid varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_medtech_lab_dict_item_main (inst_id, item_id, hosp_scope_soid, sys_soid) 
SELECT 
  DISTINCT COALESCE(r.instid:: varchar || '_' || bop.code, '-1_' || bop.code) AS inst_id, 
  l.itemcode AS item_id, 
  COALESCE(bop.parent_id, bop.id) AS hosp_scope_soid, 
  'WN_LIS' AS sys_soid 
FROM 
  ods_wn_lis.lis_item l 
  INNER JOIN public.basedata_organization bop ON (l.hospitalcode = bop.code) 
  AND bop.is_del = '0' 
  LEFT JOIN ods_wn_lis.lis_institem r ON ( 
    l.itemcode = r.itemcode 
    AND l.hospitalcode = r.hospitalcode 
  ) 
  LEFT JOIN ods_wn_lis.lis_instrument i ON ( 
    r.instid = i.instid 
    AND r.hospitalcode = i.hospitalcode 
  ) 
  LEFT JOIN ( 
    SELECT 
      DISTINCT ON (itemcode, instid) itemcode, 
      instid, 
      target 
    FROM 
      ods_wn_lis.qc_testtarget 
    ORDER BY 
      itemcode, 
      instid, 
      startdate DESC 
  ) qt ON ( 
    qt.itemcode = l.itemcode 
    AND qt.instid = i.instid 
  ) 
WHERE 
  l.itemcode IS NOT NULL 
  AND l.itemcode <> '' 
  AND ( 
    l.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lab_dict_item_final; 

CREATE TABLE 
  tmp.tmp_medtech_lab_dict_item_final ( 
    current_status smallint, 
    hosp_scope_soid varchar(64), 
    hospital_soid varchar(64), 
    sys_soid varchar(64), 
    is_del smallint, 
    created_at timestamp, 
    modified_at timestamp, 
    dept_id varchar(64), 
    dept_no varchar(64), 
    dept_name varchar(64), 
    inst_id varchar(64), 
    inst_no varchar(64), 
    inst_name varchar(128), 
    item_id varchar(64), 
    item_no varchar(64), 
    item_name varchar(128), 
    iqc_req_flag varchar(8), 
    iqc_done_flag varchar(8), 
    eqc_spec_inst_flag varchar(8), 
    eqc_join_flag varchar(8), 
    lab_dept_flag varchar(8), 
    target_value varchar(512), 
    cv_need_flag varchar(8), 
    interlab_flag varchar(8), 
    no_eqc_flag varchar(8), 
    stop_flag varchar(8), 
    local_table_created_at timestamp, 
    source_table_created_at timestamp, 
    bt_compat_flag varchar(8) 
  ); 

INSERT INTO 
  tmp.tmp_medtech_lab_dict_item_final ( 
    current_status, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    dept_id, 
    dept_no, 
    dept_name, 
    inst_id, 
    inst_no, 
    inst_name, 
    item_id, 
    item_no, 
    item_name, 
    iqc_req_flag, 
    iqc_done_flag, 
    eqc_spec_inst_flag, 
    eqc_join_flag, 
    lab_dept_flag, 
    target_value, 
    cv_need_flag, 
    interlab_flag, 
    no_eqc_flag, 
    stop_flag, 
    local_table_created_at, 
    source_table_created_at, 
    bt_compat_flag 
  ) 
SELECT 
  CASE 
    WHEN l.stopflag = '0' THEN 1 
    ELSE 2 
  END AS current_status, 
  COALESCE(bop.parent_id, bop.id) AS hosp_scope_soid, 
  bop.id AS hospital_soid, 
  'WN_LIS' AS sys_soid, 
  0:: smallint AS is_del, 
  now() AS created_at, 
  now() AS modified_at, 
  COALESCE(sys_dept.deptcode, i.deptno) AS dept_id, 
  COALESCE(sys_dept.deptcode, i.deptno) AS dept_no, 
  sys_dept.deptname AS dept_name, 
  COALESCE(r.instid:: varchar || '_' || bop.code, '-1_' || bop.code) AS inst_id, 
  i.instcode AS inst_no, 
  i.instname AS inst_name, 
  l.itemcode AS item_id, 
  l.itemcode AS item_no, 
  l.itemname AS item_name, 
  CASE 
    WHEN qt.itemcode IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS iqc_req_flag, 
  CASE 
    WHEN qt.itemcode IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS iqc_done_flag, 
  '98176' AS eqc_spec_inst_flag, 
  '98176' AS eqc_join_flag, 
  '98176' AS lab_dept_flag, 
  qt.target:: varchar AS target_value, 
  CASE 
    WHEN qt.target IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS cv_need_flag, 
  -- FIXED: 有质控目标且有target值则有CV要求 
  '98176' AS interlab_flag, 
  '98176' AS no_eqc_flag, 
  CASE 
    WHEN l.stopflag = '0' THEN '1' 
    ELSE '2' 
  END AS stop_flag, 
  now() AS local_table_created_at, 
  l.lake_modified_at AS source_table_created_at, 
  '98176' AS bt_compat_flag -- TODO: Need KB from blood type dictionary 
FROM 
  ods_wn_lis.lis_item l 
  INNER JOIN public.basedata_organization bop ON (l.hospitalcode = bop.code) 
  AND bop.is_del = '0' 
  LEFT JOIN ods_wn_lis.lis_institem r ON ( 
    l.itemcode = r.itemcode 
    AND l.hospitalcode = r.hospitalcode 
  ) 
  LEFT JOIN ods_wn_lis.lis_instrument i ON ( 
    r.instid = i.instid 
    AND r.hospitalcode = i.hospitalcode 
  ) 
  LEFT JOIN ods_wn_lis.sys_dept sys_dept ON i.deptno = sys_dept.deptid:: varchar 
  AND i.hospitalcode = sys_dept.hospitalcode 
  LEFT JOIN ( 
    SELECT 
      DISTINCT ON (itemcode, instid) itemcode, 
      instid, 
      target 
    FROM 
      ods_wn_lis.qc_testtarget 
    ORDER BY 
      itemcode, 
      instid, 
      startdate DESC 
  ) qt ON ( 
    qt.itemcode = l.itemcode 
    AND qt.instid = i.instid 
  ) 
WHERE 
  l.itemcode IS NOT NULL 
  AND l.itemcode <> '' 
  AND ( 
    l.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR r.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR i.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

DELETE FROM 
  public.medtech_lab_dict_item t USING tmp.tmp_medtech_lab_dict_item_main m 
WHERE 
  t.inst_id = m.inst_id 
  AND t.item_id = m.item_id 
  AND t.hosp_scope_soid = m.hosp_scope_soid 
  AND t.sys_soid = m.sys_soid; 

INSERT INTO 
  public.medtech_lab_dict_item ( 
    current_status, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    dept_id, 
    dept_no, 
    dept_name, 
    inst_id, 
    inst_no, 
    inst_name, 
    item_id, 
    item_no, 
    item_name, 
    iqc_req_flag, 
    iqc_done_flag, 
    eqc_spec_inst_flag, 
    eqc_join_flag, 
    lab_dept_flag, 
    target_value, 
    cv_need_flag, 
    interlab_flag, 
    no_eqc_flag, 
    stop_flag, 
    local_table_created_at, 
    source_table_created_at, 
    bt_compat_flag 
  ) 
SELECT 
  DISTINCT ON (f.inst_id, f.item_id, f.hosp_scope_soid, f.sys_soid) f.current_status AS current_status, 
  f.hosp_scope_soid AS hosp_scope_soid, 
  f.hospital_soid AS hospital_soid, 
  f.sys_soid AS sys_soid, 
  f.is_del AS is_del, 
  f.created_at AS created_at, 
  f.modified_at AS modified_at, 
  f.dept_id AS dept_id, 
  f.dept_no AS dept_no, 
  f.dept_name AS dept_name, 
  f.inst_id AS inst_id, 
  f.inst_no AS inst_no, 
  f.inst_name AS inst_name, 
  f.item_id AS item_id, 
  f.item_no AS item_no, 
  f.item_name AS item_name, 
  f.iqc_req_flag AS iqc_req_flag, 
  f.iqc_done_flag AS iqc_done_flag, 
  f.eqc_spec_inst_flag AS eqc_spec_inst_flag, 
  f.eqc_join_flag AS eqc_join_flag, 
  f.lab_dept_flag AS lab_dept_flag, 
  f.target_value AS target_value, 
  f.cv_need_flag AS cv_need_flag, 
  f.interlab_flag AS interlab_flag, 
  f.no_eqc_flag AS no_eqc_flag, 
  f.stop_flag AS stop_flag, 
  f.local_table_created_at AS local_table_created_at, 
  f.source_table_created_at AS source_table_created_at, 
  f.bt_compat_flag AS bt_compat_flag 
FROM 
  tmp.tmp_medtech_lab_dict_item_final f 
  INNER JOIN tmp.tmp_medtech_lab_dict_item_main m ON f.inst_id = m.inst_id 
  AND f.item_id = m.item_id 
  AND f.hosp_scope_soid = m.hosp_scope_soid 
  AND f.sys_soid = m.sys_soid 
ORDER BY 
  f.inst_id, 
  f.item_id, 
  f.hosp_scope_soid, 
  f.sys_soid; 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lab_dict_item_final; 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lab_dict_item_main;

