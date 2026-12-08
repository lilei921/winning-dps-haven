
drop table IF EXISTS tmp.MEDTECH_RIS_QCTAG_REQ_USS_main; 
 
CREATE TABLE 
  tmp.MEDTECH_RIS_QCTAG_REQ_USS_main as 
select 
  distinct EXAM_CHARGE_ITEM.EXAM_ORDER_ITEM_NO AS MEDTECH_RIS_REQ_ID 
FROM 
  ods_win60.EXAM_CHARGE_ITEM EXAM_CHARGE_ITEM  
  INNER JOIN ods_win60.EXAM_TASK ON EXAM_CHARGE_ITEM.EXAM_TASK_ID = EXAM_TASK.EXAM_TASK_ID  
  LEFT JOIN public.basedata_organization basedata_organization1 on basedata_organization1.code = CAST(EXAM_CHARGE_ITEM.HOSPITAL_SOID AS VARCHAR(50)) 
  LEFT JOIN public.basedata_organization basedata_organization2 on basedata_organization2.code = CAST(EXAM_CHARGE_ITEM.HOSPITAL_SOID AS VARCHAR(50)) 
  where EXAM_CHARGE_ITEM.SYSTEM_SOURCE_NO = 'UIS' AND EXAM_CHARGE_ITEM.IS_DEL = 0 and EXAM_TASK.ENCOUNTER_TYPE_NO <> '138140'  
        and EXAM_TASK.EXAM_TASK_STATUS > 10
  and (  EXAM_CHARGE_ITEM.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}
      or EXAM_TASK.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}
      ); 
 
drop table IF EXISTS tmp.MEDTECH_RIS_QCTAG_REQ_USS; 
 
--  检查质量标签表_超声申请记录 
CREATE TABLE 
  tmp.MEDTECH_RIS_QCTAG_REQ_USS as 
SELECT 
  main.MEDTECH_RIS_REQ_ID AS MEDTECH_RIS_REQ_ID, 
  EXAM_TASK.PATIENT_NO AS PERSON_ID, 
  EXAM_TASK.ADMISSION_NUMBER AS MRN, 
  EXAM_CHARGE_ITEM.EXAM_REQUISITION_NO AS HIS_REQ_NO, 
  EXAM_CHARGE_ITEM.EXAM_REQUISITION_NO AS MEDTECH_RIS_REQ_NO, 
  case EXAM_TASK.EXAM_TASK_STATUS when '70' then '436610' else '432961' end AS MEDTECH_RPT_STATUS, 
  case EXAM_TASK.EXAM_TASK_STATUS when '70' then '7' else '10' end AS MEDTECH_RPT_STATUS_NO, 
  case EXAM_TASK.EXAM_TASK_STATUS when '70' then '已发布' else '已送检' end AS MEDTECH_RPT_STATUS_NAME, 
  case when EXAM_CHARGE_ITEM.EXAM_REQUISITION_NO <> '' then '98175' else '98176' end AS USS_REQ_FLAG, 
  COALESCE(EXAM_TASK.APPLY_AT,REGISTER_AT) AS REQ_AT, 
  EXAM_TASK.EXAM_COMPLETION_AT AS INSPECTION_AT, 
  0 AS CURRENT_STATUS, 
  EXAM_CHARGE_ITEM.HOSPITAL_SOID AS HOSPITAL_AREA_ID, 
  EXAM_CHARGE_ITEM.HOSPITAL_SOID AS HOSPITAL_AREA_NO, 
  basedata_organization1.id AS HOSP_SCOPE_SOID, 
  basedata_organization2.id AS HOSPITAL_SOID, 
  'WIN60' AS SYS_SOID, 
  EXAM_CHARGE_ITEM.IS_DEL AS IS_DEL, 
  EXAM_CHARGE_ITEM.CREATED_AT AS CREATED_AT, 
  EXAM_CHARGE_ITEM.MODIFIED_AT AS MODIFIED_AT, 
  case EXAM_TASK.ENCOUNTER_TYPE_NO when '138139' then 'WIN60_ZY' else 'WIN60_MZ' end AS SYS_DATA_SOURCE, 
  case EXAM_TASK.ENCOUNTER_TYPE_NO when '138139' then '0' else '1' end  AS IS_SYNC, 
  CURRENT_TIMESTAMP AS LOCAL_CREATED_AT, 
  CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT, 
  EXAM_CHARGE_ITEM.CREATED_AT AS SOURCE_TABLE_CREATED_AT, 
  CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT 
FROM 
  tmp.MEDTECH_RIS_QCTAG_REQ_USS_main main 
  INNER join ods_win60.EXAM_CHARGE_ITEM EXAM_CHARGE_ITEM on main.MEDTECH_RIS_REQ_ID = EXAM_CHARGE_ITEM.EXAM_ORDER_ITEM_NO 
  INNER JOIN ods_win60.EXAM_TASK ON EXAM_CHARGE_ITEM.EXAM_TASK_ID = EXAM_TASK.EXAM_TASK_ID  
  LEFT JOIN public.basedata_organization basedata_organization1 on basedata_organization1.code = CAST(EXAM_CHARGE_ITEM.HOSPITAL_SOID AS VARCHAR(50)) 
  LEFT JOIN public.basedata_organization basedata_organization2 on basedata_organization2.code = CAST(EXAM_CHARGE_ITEM.HOSPITAL_SOID AS VARCHAR(50)) 
; 
 
 
----删除重复数据 
delete from 
  public.medtech_ris_qctag_req_uss a 
where 
  exists ( 
    select 
      1 
    from 
      tmp.MEDTECH_RIS_QCTAG_REQ_USS b 
    where 
      a.medtech_ris_req_id = cast(b.medtech_ris_req_id as varchar) 
      and a.hosp_scope_soid = b.hosp_scope_soid 
      and a.sys_soid = b.sys_soid 
  ); 
---导入增量数据 
insert into 
  public.medtech_ris_qctag_req_uss ( 
    medtech_ris_req_id, 
    person_id, 
    mrn, 
    his_req_no, 
    medtech_ris_req_no, 
    medtech_rpt_status, 
    medtech_rpt_status_no, 
    medtech_rpt_status_name, 
    uss_req_flag, 
    req_at, 
    inspection_at, 
    current_status, 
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
  medtech_ris_req_id, 
  person_id, 
  mrn, 
  his_req_no, 
  medtech_ris_req_no, 
  medtech_rpt_status, 
  medtech_rpt_status_no, 
  medtech_rpt_status_name, 
  uss_req_flag, 
  req_at, 
  inspection_at, 
  current_status, 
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
from 
  tmp.medtech_ris_qctag_req_uss; 