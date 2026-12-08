----12. 

drop table 

  IF EXISTS tmp.MEDTECH_RIS_QCTAG_REQ_USS_mz_main; 

 

CREATE TABLE 

  tmp.MEDTECH_RIS_QCTAG_REQ_USS_mz_main as 

select 

  distinct EXAM_ORDER_ITEM.CLI_ORDER_ITEM_ID AS MEDTECH_RIS_REQ_ID 

FROM 

  ods_win60.EXAM_ORDER_ITEM 

  INNER JOIN ods_win60.CLINICAL_ORDER_ITEM ON EXAM_ORDER_ITEM.CLI_ORDER_ITEM_ID = CLINICAL_ORDER_ITEM.CLI_ORDER_ITEM_ID 

  AND EXAM_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_ORDER_ITEM.HOSPITAL_SOID 

  INNER JOIN ods_win60.CLINICAL_ORDER ON CLINICAL_ORDER_ITEM.CLI_ORDER_ID = CLINICAL_ORDER.CLI_ORDER_ID 

  AND CLINICAL_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_ORDER.HOSPITAL_SOID 

  LEFT JOIN ods_win60.OUTPATIENT_ENCOUNTER ON CLINICAL_ORDER.ENCOUNTER_ID = OUTPATIENT_ENCOUNTER.ENCOUNTER_ID 

  AND CLINICAL_ORDER.HOSPITAL_SOID = OUTPATIENT_ENCOUNTER.HOSPITAL_SOID 

  LEFT JOIN ods_win60.PERSON ON OUTPATIENT_ENCOUNTER.PERSON_ID = PERSON.PERSON_ID 

  AND OUTPATIENT_ENCOUNTER.HOSPITAL_SOID = PERSON.HOSPITAL_SOID 

  LEFT JOIN ods_win60.OUTPATIENT_RECORD ON OUTPATIENT_ENCOUNTER.ENCOUNTER_ID = OUTPATIENT_RECORD.ENCOUNTER_ID 

  AND OUTPATIENT_ENCOUNTER.HOSPITAL_SOID = OUTPATIENT_RECORD.HOSPITAL_SOID 

  LEFT JOIN ods_win60.CLINICAL_SERVICE ON CLINICAL_ORDER_ITEM.CS_ID = CLINICAL_SERVICE.CS_ID 

  AND CLINICAL_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_SERVICE.HOSPITAL_SOID 

where 

  ( 

    EXAM_ORDER_ITEM.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or CLINICAL_ORDER_ITEM.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or CLINICAL_ORDER.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or OUTPATIENT_ENCOUNTER.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or PERSON.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or OUTPATIENT_RECORD.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or CLINICAL_SERVICE.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

  ); 

 

drop table 

  IF EXISTS tmp.MEDTECH_RIS_QCTAG_REQ_USS_mz; 

 

--  检查质量标签表_超声申请记录 DROP TABLE 门诊     

CREATE TABLE 

  tmp.MEDTECH_RIS_QCTAG_REQ_USS_mz as 

SELECT 

  EXAM_ORDER_ITEM.CLI_ORDER_ITEM_ID AS MEDTECH_RIS_REQ_ID, 

  --OUTPATIENT_ENCOUNTER.ENCOUNTER_ID AS ENCOUNTER_ID, 

  --OUTPATIENT_ENCOUNTER.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 

  --OUTPATIENT_ENCOUNTER.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_NO, 

  --OUTPATIENT_ENCOUNTER.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_NAME, 

  --OUTPATIENT_ENCOUNTER.ENC_REG_SEQ_NO AS ENC_REG_SEQ_NO, 

  OUTPATIENT_ENCOUNTER.PERSON_ID AS PERSON_ID, 

  --PERSON.FULL_NAME AS FULL_NAME, 

  OUTPATIENT_RECORD.OMRN AS MRN, 

  --NULL AS NEWBORN_NO, 

  EXAM_ORDER_ITEM.CLI_ORDER_ITEM_ID AS HIS_REQ_NO, 

  EXAM_ORDER_ITEM.CLI_ORDER_ITEM_ID AS MEDTECH_RIS_REQ_NO, 

  NULL AS MEDTECH_RPT_STATUS, 

  NULL AS MEDTECH_RPT_STATUS_NO, 

  NULL AS MEDTECH_RPT_STATUS_NAME, 

  '98176' AS USS_REQ_FLAG, 

  CLINICAL_ORDER.PRESCRIBED_AT AS REQ_AT, 

  NULL AS INSPECTION_AT, 

  EXAM_ORDER_ITEM.IS_DEL AS CURRENT_STATUS, 

  OUTPATIENT_ENCOUNTER.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, 

  OUTPATIENT_ENCOUNTER.HOSPITAL_SOID AS HOSPITAL_AREA_NO, 

  --CAST(EXAM_ORDER_ITEM.HOSPITAL_SOID AS VARCHAR(50))  AS HOSP_SCOPE_SOID, 

  -- COALESCE( 

  --     CLINICAL_ORDER.PRESCRIBING_HOSP_AREA_ID,  

  --     EXAM_ORDER_ITEM.HOSPITAL_SOID 

  -- )  AS HOSPITAL_SOID, 

  basedata_organization1.id AS HOSP_SCOPE_SOID, 

  basedata_organization2.id AS HOSPITAL_SOID, 

  'WIN60' AS SYS_SOID, 

  EXAM_ORDER_ITEM.IS_DEL AS IS_DEL, 

  EXAM_ORDER_ITEM.CREATED_AT AS CREATED_AT, 

  EXAM_ORDER_ITEM.MODIFIED_AT AS MODIFIED_AT, 

  'WIN60_MZ' AS SYS_DATA_SOURCE, 

  '1' AS IS_SYNC, 

  CURRENT_TIMESTAMP AS LOCAL_CREATED_AT, 

  CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT, 

  EXAM_ORDER_ITEM.CREATED_AT AS SOURCE_TABLE_CREATED_AT, 

  CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT 

FROM 

  tmp.MEDTECH_RIS_QCTAG_REQ_USS_mz_main main 

  inner join ods_win60.EXAM_ORDER_ITEM EXAM_ORDER_ITEM on main.MEDTECH_RIS_REQ_ID = EXAM_ORDER_ITEM.CLI_ORDER_ITEM_ID 

  INNER JOIN ods_win60.CLINICAL_ORDER_ITEM ON EXAM_ORDER_ITEM.CLI_ORDER_ITEM_ID = CLINICAL_ORDER_ITEM.CLI_ORDER_ITEM_ID 

  AND EXAM_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_ORDER_ITEM.HOSPITAL_SOID 

  INNER JOIN ods_win60.CLINICAL_ORDER ON CLINICAL_ORDER_ITEM.CLI_ORDER_ID = CLINICAL_ORDER.CLI_ORDER_ID 

  AND CLINICAL_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_ORDER.HOSPITAL_SOID 

  LEFT JOIN ods_win60.OUTPATIENT_ENCOUNTER ON CLINICAL_ORDER.ENCOUNTER_ID = OUTPATIENT_ENCOUNTER.ENCOUNTER_ID 

  AND CLINICAL_ORDER.HOSPITAL_SOID = OUTPATIENT_ENCOUNTER.HOSPITAL_SOID 

  LEFT JOIN ods_win60.PERSON ON OUTPATIENT_ENCOUNTER.PERSON_ID = PERSON.PERSON_ID 

  AND OUTPATIENT_ENCOUNTER.HOSPITAL_SOID = PERSON.HOSPITAL_SOID 

  LEFT JOIN ods_win60.OUTPATIENT_RECORD ON OUTPATIENT_ENCOUNTER.ENCOUNTER_ID = OUTPATIENT_RECORD.ENCOUNTER_ID 

  AND OUTPATIENT_ENCOUNTER.HOSPITAL_SOID = OUTPATIENT_RECORD.HOSPITAL_SOID 

  LEFT JOIN ods_win60.CLINICAL_SERVICE ON CLINICAL_ORDER_ITEM.CS_ID = CLINICAL_SERVICE.CS_ID 

  AND CLINICAL_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_SERVICE.HOSPITAL_SOID 

  LEFT JOIN public.basedata_organization basedata_organization1 on basedata_organization1.code = CAST(EXAM_ORDER_ITEM.HOSPITAL_SOID AS VARCHAR(50)) 

 LEFT JOIN public.basedata_organization basedata_organization2 on basedata_organization2.code = CAST(COALESCE( 

    CLINICAL_ORDER.PRESCRIBING_HOSP_AREA_ID, 

    EXAM_ORDER_ITEM.HOSPITAL_SOID 

  )AS VARCHAR(50)) 

; 

 

----2 

drop table 

  IF EXISTS tmp.MEDTECH_RIS_QCTAG_REQ_USS_zy_main; 

 

CREATE TABLE 

  tmp.MEDTECH_RIS_QCTAG_REQ_USS_zy_main as 

SELECT 

  INP_CLI_ORDER_ITEM.CLI_ORDER_ITEM_ID AS MEDTECH_RIS_REQ_ID 

FROM 

  ods_win60.INP_CLI_ORDER_ITEM 

  INNER JOIN ods_win60.INP_CLI_ORDER ON INP_CLI_ORDER_ITEM.CLI_ORDER_ID = INP_CLI_ORDER.CLI_ORDER_ID 

  AND INP_CLI_ORDER_ITEM.HOSPITAL_SOID = INP_CLI_ORDER.HOSPITAL_SOID 

  AND INP_CLI_ORDER.CLI_ORDER_TYPE_CODE IN ('256198', '384030') 

  LEFT JOIN ods_win60.INPATIENT_ENCOUNTER ON INP_CLI_ORDER.ENCOUNTER_ID = INPATIENT_ENCOUNTER.ENCOUNTER_ID 

  AND INP_CLI_ORDER.HOSPITAL_SOID = INPATIENT_ENCOUNTER.HOSPITAL_SOID 

  LEFT JOIN ods_win60.CLINICAL_SERVICE ON INP_CLI_ORDER_ITEM.CS_ID = CLINICAL_SERVICE.CS_ID 

  AND INP_CLI_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_SERVICE.HOSPITAL_SOID 

where 

  ( 

    INP_CLI_ORDER_ITEM.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or INP_CLI_ORDER.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or INPATIENT_ENCOUNTER.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

    or CLINICAL_SERVICE.MODIFIED_AT:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}

  ); 

 

drop table 

  IF EXISTS tmp.MEDTECH_RIS_QCTAG_REQ_USS_zy; 

 

-- 检查质量标签表_超声申请记录 DROP TABLE   住院 

CREATE TABLE 

  tmp.MEDTECH_RIS_QCTAG_REQ_USS_zy as 

SELECT 

  INP_CLI_ORDER_ITEM.CLI_ORDER_ITEM_ID AS MEDTECH_RIS_REQ_ID, 

  INPATIENT_ENCOUNTER.PERSON_ID AS PERSON_ID, 

  INPATIENT_ENCOUNTER.IMRN AS MRN, 

  INP_CLI_ORDER.CLI_ORDER_REQUISITION_NO AS HIS_REQ_NO, 

  INP_CLI_ORDER_ITEM.CLI_ORDER_ITEM_ID AS MEDTECH_RIS_REQ_NO, 

  NULL AS MEDTECH_RPT_STATUS, 

  NULL AS MEDTECH_RPT_STATUS_NO, 

  NULL AS MEDTECH_RPT_STATUS_NAME, 

  '98176' AS USS_REQ_FLAG, 

  INP_CLI_ORDER.PRESCRIBED_AT AS REQ_AT, 

  NULL AS INSPECTION_AT, 

  INP_CLI_ORDER_ITEM.IS_DEL AS CURRENT_STATUS, 

  COALESCE( 

    INP_CLI_ORDER.HOSPITAL_AREA_ID, 

    INP_CLI_ORDER_ITEM.HOSPITAL_SOID 

  ) AS HOSPITAL_AREA_ID, 

  INPATIENT_ENCOUNTER.HOSPITAL_SOID AS HOSPITAL_AREA_NO, 

  --     CAST(INP_CLI_ORDER_ITEM.HOSPITAL_SOID AS VARCHAR(50)) AS HOSP_SCOPE_SOID, 

  --     COALESCE( 

  --         INP_CLI_ORDER.HOSPITAL_AREA_ID,  

  --         INP_CLI_ORDER_ITEM.HOSPITAL_SOID 

  --     ) AS HOSPITAL_SOID, 

  basedata_organization1.id HOSP_SCOPE_SOID, 

  basedata_organization2.id HOSPITAL_SOID, 

  'WIN60' AS SYS_SOID, 

  INP_CLI_ORDER_ITEM.IS_DEL AS IS_DEL, 

  INP_CLI_ORDER_ITEM.CREATED_AT AS CREATED_AT, 

  INP_CLI_ORDER_ITEM.MODIFIED_AT AS MODIFIED_AT, 

  'WIN60_ZY' AS SYS_DATA_SOURCE, 

  '0' AS IS_SYNC, 

  CURRENT_TIMESTAMP AS LOCAL_CREATED_AT, 

  CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT, 

  INP_CLI_ORDER_ITEM.CREATED_AT AS SOURCE_TABLE_CREATED_AT, 

  CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT 

FROM 

  tmp.MEDTECH_RIS_QCTAG_REQ_USS_zy_main main 

  INNER JOIN ods_win60.INP_CLI_ORDER_ITEM INP_CLI_ORDER_ITEM on main.MEDTECH_RIS_REQ_ID = INP_CLI_ORDER_ITEM.CLI_ORDER_ITEM_ID 

  INNER JOIN ods_win60.INP_CLI_ORDER ON INP_CLI_ORDER_ITEM.CLI_ORDER_ID = INP_CLI_ORDER.CLI_ORDER_ID 

  AND INP_CLI_ORDER_ITEM.HOSPITAL_SOID = INP_CLI_ORDER.HOSPITAL_SOID 

  AND INP_CLI_ORDER.CLI_ORDER_TYPE_CODE IN ('256198', '384030') 

  LEFT JOIN ods_win60.INPATIENT_ENCOUNTER ON INP_CLI_ORDER.ENCOUNTER_ID = INPATIENT_ENCOUNTER.ENCOUNTER_ID 

  AND INP_CLI_ORDER.HOSPITAL_SOID = INPATIENT_ENCOUNTER.HOSPITAL_SOID 

  LEFT JOIN ods_win60.CLINICAL_SERVICE ON INP_CLI_ORDER_ITEM.CS_ID = CLINICAL_SERVICE.CS_ID 

  AND INP_CLI_ORDER_ITEM.HOSPITAL_SOID = CLINICAL_SERVICE.HOSPITAL_SOID 

  left join public.basedata_organization basedata_organization1 on basedata_organization1.code = CAST(INP_CLI_ORDER_ITEM.HOSPITAL_SOID AS VARCHAR(50)) 

  left join public.basedata_organization basedata_organization2 on basedata_organization2.code = COALESCE( 

    INP_CLI_ORDER.HOSPITAL_AREA_ID, 

    INP_CLI_ORDER_ITEM.HOSPITAL_SOID 

  ):: varchar 

; 

 

----删除重复数据 

delete from 

  public.medtech_ris_qctag_req_uss a 

where 

  exists ( 

    select 

      1 

    from 

      tmp.medtech_ris_qctag_req_uss_mz b 

    where 

      a.medtech_ris_req_id = cast(b.medtech_ris_req_id as varchar) 

      and a.hosp_scope_soid = b.hosp_scope_soid 

      and a.sys_soid = b.sys_soid 

  ); 

 

delete from 

  public.medtech_ris_qctag_req_uss a 

where 

  exists ( 

    select 

      1 

    from 

      tmp.medtech_ris_qctag_req_uss_zy b 

    where 

      a.medtech_ris_req_id = cast(b.medtech_ris_req_id as varchar) 

      and a.hosp_scope_soid = b.hosp_scope_soid 

      and a.sys_soid = b.sys_soid 

  ); 

 

---导入增量数据 

---门诊 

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

  tmp.medtech_ris_qctag_req_uss_mz; 

 

---住院 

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

  tmp.medtech_ris_qctag_req_uss_zy;
