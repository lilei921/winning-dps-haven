


-- 1. 【安全删除】先判断临时表是否存在，再删除 


DROP TABLE 


  IF EXISTS TMP.TEMP_MEDTECH_RIS_QCTAG_HRC_USS; 


 


-- 2. 创建临时表 


CREATE TABLE 


  TMP.TEMP_MEDTECH_RIS_QCTAG_HRC_USS ( 


    report_detail_id VARCHAR(64), 


    stat_date_at VARCHAR(8), 


    stat_type_no VARCHAR(64), 


    stat_type_name VARCHAR(64), 


    stat_source_no VARCHAR(64), 


    stat_source_name VARCHAR(64), 


    stat_dat_ver TIMESTAMP(6), 


    dept_id VARCHAR(64), 


    dept_no VARCHAR(32), 


    dept_name VARCHAR(64), 


    inspection_operator_id VARCHAR(64), 


    inspection_by_no VARCHAR(64), 


    inspection_by_name VARCHAR(128), 


    inspection_case_qty NUMERIC(19, 2), 


    hospital_area_id VARCHAR(64), 


    hospital_area_no VARCHAR(64), 


    hosp_scope_soid VARCHAR(64), 


    hospital_soid VARCHAR(64), 


    sys_soid VARCHAR(64), 


    is_del INT2, 


    created_at TIMESTAMP(6), 


    modified_at TIMESTAMP(6), 


    sys_data_source VARCHAR(32), 


    is_sync VARCHAR(8), 


    local_created_at TIMESTAMP(6), 


    local_modified_at TIMESTAMP(6), 


    source_table_created_at TIMESTAMP(6), 


    local_table_created_at TIMESTAMP(6), 


    inspection_by_id VARCHAR(64), 


    doctor_count NUMERIC(19, 0) 


  ); 


 


-- 3. 插入临时表 


INSERT INTO 


  TMP.TEMP_MEDTECH_RIS_QCTAG_HRC_USS ( 


    report_detail_id, 


    stat_date_at, 


    stat_type_no, 


    stat_type_name, 


    stat_source_no, 


    stat_source_name, 


    stat_dat_ver, 


    dept_id, 


    dept_no, 


    dept_name, 


    inspection_by_id, 


    inspection_by_no, 


    inspection_by_name, 


    inspection_case_qty, 


    hospital_area_id, 


    hospital_area_no, 


    hosp_scope_soid, 


    hospital_soid, 


    sys_soid, 


    is_del, 


    created_at, 


    modified_at, 


    doctor_count ,


	local_created_at, 


   local_modified_at, 


   source_table_created_at, 


   local_table_created_at


  ) 


SELECT 


  A.EMPLOYEE_NO || '_' || C.ORG_ID:: VARCHAR AS REPORT_DETAIL_ID, 


  TO_CHAR(CURRENT_TIMESTAMP, 'YYYYMMDD') AS STAT_DATE_AT, 


  '01' AS STAT_TYPE_NO, 


  '日报' AS STAT_TYPE_NAME, 


  '01' AS STAT_SOURCE_NO, 


  '业务定期汇总' AS STAT_SOURCE_NAME, 


  CURRENT_TIMESTAMP(3) AS STAT_DAT_VER, 


  C.ORG_ID:: VARCHAR AS DEPT_ID, 


  B.ORG_NO AS DEPT_NO, 


  B.ORG_NAME AS DEPT_NAME, 


  A.EMPLOYEE_ID:: VARCHAR AS INSPECTION_BY_ID, 


  A.EMPLOYEE_NO AS INSPECTION_BY_NO, 


  A.EMPLOYEE_NAME AS INSPECTION_BY_NAME, 


  0:: NUMERIC(19, 2) AS INSPECTION_CASE_QTY, 


  NULL AS HOSPITAL_AREA_ID, 


  NULL AS HOSPITAL_AREA_NO, 


	basedata_organization.id AS HOSP_SCOPE_SOID, 


	basedata_organization.id AS HOSPITAL_SOID,


  'WIN60' AS SYS_SOID, 


  A.IS_DEL:: SMALLINT AS IS_DEL, 


  A.CREATED_AT, 


  A.MODIFIED_AT, 


 1 AS DOCTOR_COUNT,


 CURRENT_TIMESTAMP local_created_at, 


 CURRENT_TIMESTAMP local_modified_at, 


 CURRENT_TIMESTAMP source_table_created_at, 


 CURRENT_TIMESTAMP local_table_created_at


FROM 


  ods_win60.EMPLOYEE_INFO A 


  INNER JOIN ods_win60.ORGANIZATION_X_EMPLOYEE C ON A.EMPLOYEE_ID = C.EMPLOYEE_ID 


  AND A.IS_DEL = 0 


  AND C.IS_DEL = 0 


  INNER JOIN ods_win60.ORGANIZATION B ON C.ORG_ID = B.ORG_ID


	LEFT JOIN public.basedata_organization basedata_organization on basedata_organization.code =cast(A.HOSPITAL_SOID as varchar)


  where  B.ORG_NAME Like '%超声%'; 


 


-- 4. 幂等删除正式表旧数据 


DELETE FROM 


  public.MEDTECH_RIS_QCTAG_HRC_USS 


WHERE 


  ( 


    STAT_DATE_AT, 


    REPORT_DETAIL_ID, 


    HOSP_SCOPE_SOID, 


    SYS_SOID 


  ) IN ( 


    SELECT 


      STAT_DATE_AT, 


      REPORT_DETAIL_ID, 


      HOSP_SCOPE_SOID, 


      SYS_SOID 


    FROM 


      TMP.TEMP_MEDTECH_RIS_QCTAG_HRC_USS 


  ); 


 


-- 5. 写入正式表 


INSERT INTO 


  public.MEDTECH_RIS_QCTAG_HRC_USS ( 


    report_detail_id, 


    stat_date_at, 


    stat_type_no, 


    stat_type_name, 


    stat_source_no, 


    stat_source_name, 


    stat_dat_ver, 


    dept_id, 


    dept_no, 


    dept_name, 


    inspection_by_id, 


    inspection_by_no, 


    inspection_by_name, 


    inspection_case_qty, 


    hospital_area_id, 


    hospital_area_no, 


    hosp_scope_soid, 


    hospital_soid, 


    sys_soid, 


    is_del, 


    created_at, 


    modified_at, 


    doctor_count,


	local_created_at, 


   local_modified_at, 


   source_table_created_at, 


   local_table_created_at


  ) 


SELECT 


  report_detail_id, 


  stat_date_at, 


  stat_type_no, 


  stat_type_name, 


  stat_source_no, 


  stat_source_name, 


  stat_dat_ver, 


  dept_id, 


  dept_no, 


  dept_name, 


  inspection_by_id, 


  inspection_by_no, 


  inspection_by_name, 


  inspection_case_qty, 


  hospital_area_id, 


  hospital_area_no, 


  hosp_scope_soid, 


  hospital_soid, 


  sys_soid, 


  is_del, 


  created_at, 


  modified_at, 


  doctor_count ,


	local_created_at, 


   local_modified_at, 


   source_table_created_at, 


   local_table_created_at


FROM 


  TMP.TEMP_MEDTECH_RIS_QCTAG_HRC_USS; 


 


-- 6. 【安全删除】最后清理临时表（判断存在） 


DROP TABLE 


  IF EXISTS TMP.TEMP_MEDTECH_RIS_QCTAG_HRC_USS;


