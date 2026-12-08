-- ============================================================ 
-- RESP_QCTAG_INP_ENC 抽取脚本 
-- 专业: 呼吸内科 
-- 目标表: public.RESP_QCTAG_INP_ENC (呼吸内科_住院就诊记录表) 
-- 数据源: HDW ods schema 
-- 规则: 使用通用ETL抽取模板规则.md；显式创建tmp表；主临时表只捕获增量key。 
-- 替换: 病案首页、病案患者、病案诊断、病案手术均改用HDW ods新表。 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_ris_src; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_ris_src ( 
    ENCOUNTER_ID numeric, 
    PTE_DIAG_CHK_NUM smallint, 
    DVT_EXAM_NUM smallint, 
    CHEST_IMG_EXAM_NUM smallint, 
    ECG_EXAM_NUM smallint, 
    ECHO_EXAM_NUM smallint 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_ris_src ( 
    ENCOUNTER_ID, 
    PTE_DIAG_CHK_NUM, 
    DVT_EXAM_NUM, 
    CHEST_IMG_EXAM_NUM, 
    ECG_EXAM_NUM, 
    ECHO_EXAM_NUM 
  ) 
SELECT 
  CASE 
    WHEN ee.encounter_no ~ '^[0-9]+$' THEN ee.encounter_no:: numeric 
  END AS ENCOUNTER_ID, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        et.exam_category_name, 
        et.clinic_diag_desc, 
        ci.exam_item_name, 
        ri.exam_item_name, 
        ri.position_name, 
        er.exam_findings_plain_text, 
        er.exam_conclusion_plain_text, 
        er.observation_text 
      ) ~ * '(CT肺动脉造影|肺动脉CTA|肺动脉CTA|肺动脉造影|通气灌注|核素肺通气|磁共振肺动脉|MR肺动脉|CTPA)' THEN 1 
      ELSE 0 
    END 
  ) AS PTE_DIAG_CHK_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        et.exam_category_name, 
        et.clinic_diag_desc, 
        ci.exam_item_name, 
        ri.exam_item_name, 
        ri.position_name, 
        er.exam_findings_plain_text, 
        er.exam_conclusion_plain_text, 
        er.observation_text 
      ) ~ * '(下肢.*静脉|深静脉|静脉超声|静脉彩超|血管超声|CT静脉造影|磁共振静脉|MRV|核素静脉|静脉显像|静脉造影)' THEN 1 
      ELSE 0 
    END 
  ) AS DVT_EXAM_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        et.exam_category_name, 
        et.clinic_diag_desc, 
        ci.exam_item_name, 
        ri.exam_item_name, 
        ri.position_name, 
        er.exam_findings_plain_text, 
        er.exam_conclusion_plain_text, 
        er.observation_text 
      ) ~ * '(胸部CT|胸部X线|胸片|胸部平片|肺部CT|肺CT|胸部影像|胸部DR|胸部正侧位)' THEN 1 
      ELSE 0 
    END 
  ) AS CHEST_IMG_EXAM_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        et.exam_category_name, 
        et.clinic_diag_desc, 
        ci.exam_item_name, 
        ri.exam_item_name, 
        ri.position_name, 
        er.exam_findings_plain_text, 
        er.exam_conclusion_plain_text, 
        er.observation_text 
      ) ~ * '(心电图|十二导联心电|动态心电|Holter)' THEN 1 
      ELSE 0 
    END 
  ) AS ECG_EXAM_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        et.exam_category_name, 
        et.clinic_diag_desc, 
        ci.exam_item_name, 
        ri.exam_item_name, 
        ri.position_name, 
        er.exam_findings_plain_text, 
        er.exam_conclusion_plain_text, 
        er.observation_text 
      ) ~ * '(超声心动|心脏彩超|心脏超声|心脏多普勒|UCG)' THEN 1 
      ELSE 0 
    END 
  ) AS ECHO_EXAM_NUM 
FROM 
  ods_win60.exam_report er 
  INNER JOIN ods_win60.exam_task et ON er.exam_task_id = et.exam_task_id 
  AND er.hospital_soid = et.hospital_soid 
  INNER JOIN ods_win60.exam_encounter ee ON et.exam_encounter_id = ee.exam_encounter_id 
  AND et.hospital_soid = ee.hospital_soid 
  LEFT JOIN ods_win60.exam_charge_item ci ON et.exam_task_id = ci.exam_task_id 
  AND et.hospital_soid = ci.hospital_soid 
  LEFT JOIN ods_win60.exam_register_item ri ON et.exam_task_id = ri.exam_task_id 
  AND et.hospital_soid = ri.hospital_soid 
WHERE 
  ee.encounter_no ~ '^[0-9]+$' 
  AND COALESCE(er.lake_del_flag, er.is_del, 0) = 0 
  AND COALESCE(et.lake_del_flag, et.is_del, 0) = 0 
  AND COALESCE(ee.lake_del_flag, ee.is_del, 0) = 0 
  AND ( 
    er.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR et.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ee.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ci.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ri.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
GROUP BY 
  CASE 
    WHEN ee.encounter_no ~ '^[0-9]+$' THEN ee.encounter_no:: numeric 
  END; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_ris_src_key ON tmp.tmp_resp_qctag_inp_enc_ris_src (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_lis_src; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_lis_src ( 
    ENCOUNTER_ID numeric, 
    ABG_EXAM_NUM smallint, 
    BNP_TROP_NUM smallint, 
    PATHOGEN_SAMPLE_AT timestamp 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_lis_src ( 
    ENCOUNTER_ID, 
    ABG_EXAM_NUM, 
    BNP_TROP_NUM, 
    PATHOGEN_SAMPLE_AT 
  ) 
SELECT 
  CASE 
    WHEN ll.cureno ~ '^[0-9]+$' THEN ll.cureno:: numeric 
  END AS ENCOUNTER_ID, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        ll.examname, 
        ll.reporttitle, 
        lr.itemname, 
        lr.result, 
        lr.resultchar 
      ) ~ * '(动脉血气|血气分析|ABG)' THEN 1 
      ELSE 0 
    END 
  ) AS ABG_EXAM_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        ll.examname, 
        ll.reporttitle, 
        lr.itemname, 
        lr.result, 
        lr.resultchar 
      ) ~ * '(BNP|NT-proBNP|NT proBNP|肌钙蛋白|TnI|TnT|Troponin)' THEN 1 
      ELSE 0 
    END 
  ) AS BNP_TROP_NUM, 
  MIN( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        ll.examname, 
        ll.reporttitle, 
        ll.samplename, 
        lr.itemname 
      ) ~ * '(痰涂片|痰培养|肺泡灌洗|胸腔积液|鼻咽拭子|咽拭子|病毒检测|非典型病原体|血培养|病原学)' THEN COALESCE( 
        ll.sampletime, 
        ll.receivetime, 
        ll.reporttime, 
        ll.applytime 
      ) 
      ELSE NULL 
    END 
  ) AS PATHOGEN_SAMPLE_AT 
FROM 
  ods_wn_lis.lis_list ll 
  LEFT JOIN ods_wn_lis.lis_result lr ON ll.applyno = lr.applyno 
WHERE 
  ll.cureno ~ '^[0-9]+$' 
  AND COALESCE(ll.lake_del_flag, 0) = 0 
  AND ( 
    ll.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR lr.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) 
GROUP BY 
  CASE 
    WHEN ll.cureno ~ '^[0-9]+$' THEN ll.cureno:: numeric 
  END; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_lis_src_key ON tmp.tmp_resp_qctag_inp_enc_lis_src (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_main; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_main ( 
    ENCOUNTER_ID numeric, 
    HOSP_SCOPE_SOID varchar(64), 
    SYS_SOID varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID) 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpatient_record ir ON ie.encounter_id = ir.encounter_id 
  AND ie.hospital_soid = ir.hospital_soid 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id 
  AND ie.hospital_soid = dx.hospital_soid 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inp_cli_order ord ON ie.encounter_id = ord.encounter_id 
  AND ie.hospital_soid = ord.hospital_soid 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  ord.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id 
  AND ie.hospital_soid = oi.hospital_soid 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN ods_win60.inpatient_emr_section sec ON ie.encounter_id = sec.encounter_id 
  AND ie.hospital_soid = sec.hospital_soid 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN tmp.tmp_resp_qctag_inp_enc_ris_src ris_src ON ie.encounter_id = ris_src.ENCOUNTER_ID 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  TRUE 
UNION 
SELECT 
  DISTINCT ie.encounter_id AS ENCOUNTER_ID, 
  COALESCE(org.id, '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_win60.inpatient_encounter ie 
  INNER JOIN tmp.tmp_resp_qctag_inp_enc_lis_src lis_src ON ie.encounter_id = lis_src.ENCOUNTER_ID 
  LEFT JOIN public.basedata_organization org ON CAST(ie.HOSPITAL_SOID AS VARCHAR) = org.code 
WHERE 
  TRUE; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_main_key ON tmp.tmp_resp_qctag_inp_enc_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_01_base; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_01_base ( 
    ENCOUNTER_ID numeric, 
    HOSP_SCOPE_SOID varchar(64), 
    SYS_SOID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    PERSON_ID varchar(64), 
    FULL_NAME varchar(128), 
    BIRTH_DATE date, 
    ADMITTED_AT timestamp, 
    DISCHARGED_AT timestamp, 
    STAT_DATE date, 
    DEPT_ID varchar(64), 
    DEPT_NO varchar(32), 
    DEPT_NAME varchar(64), 
    ATND_DOC_ID varchar(64), 
    ATND_DOC_NO varchar(64), 
    ATND_DOC_NAME varchar(128), 
    CURRENT_STATUS varchar(64), 
    HOSPITAL_AREA_ID varchar(64), 
    HOSPITAL_AREA_NO varchar(64), 
    HOSPITAL_SOID varchar(64), 
    IS_DEL smallint, 
    CREATED_AT timestamp, 
    LOCAL_CREATED_AT timestamp, 
    LOCAL_MODIFIED_AT timestamp, 
    SOURCE_TABLE_CREATED_AT varchar(64), 
    LOCAL_TABLE_CREATED_AT varchar(64), 
    INP_DEATH_NUM smallint 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_01_base ( 
    ENCOUNTER_ID, 
    HOSP_SCOPE_SOID, 
    SYS_SOID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    BIRTH_DATE, 
    ADMITTED_AT, 
    DISCHARGED_AT, 
    STAT_DATE, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    ATND_DOC_ID, 
    ATND_DOC_NO, 
    ATND_DOC_NAME, 
    CURRENT_STATUS, 
    HOSPITAL_AREA_ID, 
    HOSPITAL_AREA_NO, 
    HOSPITAL_SOID, 
    IS_DEL, 
    CREATED_AT, 
    LOCAL_CREATED_AT, 
    LOCAL_MODIFIED_AT, 
    SOURCE_TABLE_CREATED_AT, 
    LOCAL_TABLE_CREATED_AT, 
    INP_DEATH_NUM 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  m.HOSP_SCOPE_SOID, 
  m.SYS_SOID, 
  CAST(ie.encounter_type_code AS varchar) AS ENCOUNTER_TYPE_CODE, 
  CAST(enc_type_vs.value_no AS varchar) AS ENCOUNTER_TYPE_NO, 
  CAST(enc_type_vs.value_desc AS varchar) AS ENCOUNTER_TYPE_NAME, 
  CAST(COALESCE(ir.person_id, ie.person_id) AS varchar) AS PERSON_ID, 
  CAST(COALESCE(ir.full_name, ie.full_name) AS varchar) AS FULL_NAME, 
  COALESCE(ir.birth_date, ie.birth_date) AS BIRTH_DATE, 
  COALESCE( 
    ie.first_admitted_to_ward_at, 
    ie.admitted_at, 
    ie.inpat_registered_at 
  ) AS ADMITTED_AT, 
  COALESCE( 
    ie.discharged_from_hospital_at, 
    ie.discharged_at, 
    ie.discharged_from_ward_at 
  ) AS DISCHARGED_AT, 
  COALESCE( 
    ie.discharged_from_hospital_at, 
    ie.discharged_at, 
    ie.discharged_from_ward_at 
  ):: date AS STAT_DATE, 
  CAST(ie.current_dept_id AS varchar) AS DEPT_ID, 
  CAST(ie.current_dept_no AS varchar) AS DEPT_NO, 
  CAST(ie.current_dept_name AS varchar) AS DEPT_NAME, 
  CAST(COALESCE(ie.biz_role_id, 0) AS varchar) AS ATND_DOC_ID, 
  CAST(COALESCE(ie.biz_role_id, 0) AS varchar) AS ATND_DOC_NO, 
  CAST(COALESCE(ie.biz_role_id, 0) AS varchar) AS ATND_DOC_NAME, 
  CAST(ie.inpatient_status AS varchar) AS CURRENT_STATUS, 
  CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_ID, 
  CAST(ie.source_hospital_area_id AS varchar) AS HOSPITAL_AREA_NO, 
  CAST(hos.id AS varchar) AS HOSPITAL_SOID, 
  COALESCE(ie.lake_del_flag, ie.is_del, 0):: smallint AS IS_DEL, 
  COALESCE(ie.created_at, ir.created_at, clock_timestamp()) AS CREATED_AT, 
  COALESCE(ie.created_at, ir.created_at, clock_timestamp()) AS LOCAL_CREATED_AT, 
  COALESCE(ie.modified_at, ir.modified_at, clock_timestamp()) AS LOCAL_MODIFIED_AT, 
  TO_CHAR( 
    COALESCE(ie.created_at, ir.created_at, clock_timestamp()), 
    'YYYY-MM-DD HH24:MI:SS.MS' 
  ) AS SOURCE_TABLE_CREATED_AT, 
  TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS.MS') AS LOCAL_TABLE_CREATED_AT, 
  CASE 
    WHEN ie.discharge_outcome_code = 136571 THEN 1 
    ELSE 0 
  END AS INP_DEATH_NUM 
FROM 
  tmp.tmp_resp_qctag_inp_enc_main m 
  INNER JOIN ods_win60.inpatient_encounter ie ON m.ENCOUNTER_ID = ie.encounter_id 
  LEFT JOIN ods_win60.inpatient_record ir ON ie.encounter_id = ir.encounter_id 
  AND ie.hospital_soid = ir.hospital_soid 
  LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS varchar) = enc_type_vs.value_id 
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS varchar) = hos.code 
WHERE 
  COALESCE(ie.lake_del_flag, ie.is_del, 0) = 0; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_01_key ON tmp.tmp_resp_qctag_inp_enc_01_base (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_02_dx; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_02_dx ( 
    ENCOUNTER_ID numeric, 
    MAIN_DX_CODE varchar(64), 
    MAIN_DX_NO varchar(64), 
    MAIN_DX_NAME varchar(256), 
    PTE_NUM smallint, 
    COPD_NUM smallint, 
    AECOPD_NUM smallint, 
    CAP_NUM smallint 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_02_dx ( 
    ENCOUNTER_ID, 
    MAIN_DX_CODE, 
    MAIN_DX_NO, 
    MAIN_DX_NAME, 
    PTE_NUM, 
    COPD_NUM, 
    AECOPD_NUM, 
    CAP_NUM 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  COALESCE( 
    MAX( 
      CASE 
        WHEN dx.diagnosis_pri_sec_code = 98451 
        OR dx.seq_no = 1 THEN CAST(dx.diagnosis_code AS varchar) 
      END 
    ), 
    MAX(CAST(dx.diagnosis_code AS varchar)), 
    'NA' 
  ) AS MAIN_DX_CODE, 
  COALESCE( 
    MAX( 
      CASE 
        WHEN dx.diagnosis_pri_sec_code = 98451 
        OR dx.seq_no = 1 THEN CAST(dx.diagnosis_no AS varchar) 
      END 
    ), 
    MAX(CAST(dx.diagnosis_no AS varchar)), 
    'NA' 
  ) AS MAIN_DX_NO, 
  COALESCE( 
    MAX( 
      CASE 
        WHEN dx.diagnosis_pri_sec_code = 98451 
        OR dx.seq_no = 1 THEN CAST(dx.diagnosis_desc AS varchar) 
      END 
    ), 
    MAX(CAST(dx.diagnosis_desc AS varchar)), 
    '未记录' 
  ) AS MAIN_DX_NAME, 
  MAX( 
    CASE 
      WHEN ( 
        CAST(dx.diagnosis_no AS varchar) LIKE 'I26%' 
        OR CAST(dx.diagnosis_code AS varchar) LIKE 'I26%' 
        OR CAST(dx.diagnosis_desc AS varchar) ~ * '(肺血栓栓塞|肺栓塞|PTE)' 
      ) THEN 1 
      ELSE 0 
    END 
  ) AS PTE_NUM, 
  MAX( 
    CASE 
      WHEN ( 
        CAST(dx.diagnosis_no AS varchar) LIKE 'J44%' 
        OR CAST(dx.diagnosis_code AS varchar) LIKE 'J44%' 
        OR CAST(dx.diagnosis_desc AS varchar) ~ * '(慢性阻塞|慢阻肺|COPD)' 
      ) THEN 1 
      ELSE 0 
    END 
  ) AS COPD_NUM, 
  MAX( 
    CASE 
      WHEN ( 
        ( 
          CAST(dx.diagnosis_no AS varchar) LIKE 'J44%' 
          OR CAST(dx.diagnosis_code AS varchar) LIKE 'J44%' 
          OR CAST(dx.diagnosis_desc AS varchar) ~ * '(慢性阻塞|慢阻肺|COPD)' 
        ) 
        AND CAST(dx.diagnosis_desc AS varchar) ~ * '(急性加重|AECOPD)' 
      ) THEN 1 
      ELSE 0 
    END 
  ) AS AECOPD_NUM, 
  MAX( 
    CASE 
      WHEN ( 
        CAST(dx.diagnosis_no AS varchar) LIKE 'J18.9%' 
        OR CAST(dx.diagnosis_code AS varchar) LIKE 'J18.9%' 
        OR CAST(dx.diagnosis_desc AS varchar) ~ * '(社区获得性肺炎|CAP|肺炎)' 
      ) THEN 1 
      ELSE 0 
    END 
  ) AS CAP_NUM 
FROM 
  tmp.tmp_resp_qctag_inp_enc_main m 
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON m.ENCOUNTER_ID = dx.encounter_id 
WHERE 
  COALESCE(dx.lake_del_flag, dx.is_del, 0) = 0 
GROUP BY 
  m.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_02_key ON tmp.tmp_resp_qctag_inp_enc_02_dx (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_03_ris; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_03_ris ( 
    ENCOUNTER_ID numeric, 
    PTE_DIAG_CHK_NUM smallint, 
    DVT_EXAM_NUM smallint, 
    CHEST_IMG_EXAM_NUM smallint, 
    ECG_EXAM_NUM smallint, 
    ECHO_EXAM_NUM smallint 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_03_ris ( 
    ENCOUNTER_ID, 
    PTE_DIAG_CHK_NUM, 
    DVT_EXAM_NUM, 
    CHEST_IMG_EXAM_NUM, 
    ECG_EXAM_NUM, 
    ECHO_EXAM_NUM 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  COALESCE(src.PTE_DIAG_CHK_NUM, 0) AS PTE_DIAG_CHK_NUM, 
  COALESCE(src.DVT_EXAM_NUM, 0) AS DVT_EXAM_NUM, 
  COALESCE(src.CHEST_IMG_EXAM_NUM, 0) AS CHEST_IMG_EXAM_NUM, 
  COALESCE(src.ECG_EXAM_NUM, 0) AS ECG_EXAM_NUM, 
  COALESCE(src.ECHO_EXAM_NUM, 0) AS ECHO_EXAM_NUM 
FROM 
  tmp.tmp_resp_qctag_inp_enc_main m 
  LEFT JOIN tmp.tmp_resp_qctag_inp_enc_ris_src src ON m.ENCOUNTER_ID = src.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_03_key ON tmp.tmp_resp_qctag_inp_enc_03_ris (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_04_lis; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_04_lis ( 
    ENCOUNTER_ID numeric, 
    ABG_EXAM_NUM smallint, 
    BNP_TROP_NUM smallint, 
    PATHOGEN_SAMPLE_AT timestamp 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_04_lis ( 
    ENCOUNTER_ID, 
    ABG_EXAM_NUM, 
    BNP_TROP_NUM, 
    PATHOGEN_SAMPLE_AT 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  COALESCE(src.ABG_EXAM_NUM, 0) AS ABG_EXAM_NUM, 
  COALESCE(src.BNP_TROP_NUM, 0) AS BNP_TROP_NUM, 
  src.PATHOGEN_SAMPLE_AT 
FROM 
  tmp.tmp_resp_qctag_inp_enc_main m 
  LEFT JOIN tmp.tmp_resp_qctag_inp_enc_lis_src src ON m.ENCOUNTER_ID = src.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_04_key ON tmp.tmp_resp_qctag_inp_enc_04_lis (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_05_order; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_05_order ( 
    ENCOUNTER_ID numeric, 
    FIRST_ANTI_INF_AT timestamp, 
    THROMBOLYSIS_NUM smallint, 
    ANTI_COAG_NUM smallint, 
    NEB_BRONCHDIL_NUM smallint, 
    MV_THERAPY_NUM smallint, 
    IMV_THERAPY_NUM smallint, 
    ECG_ORDER_NUM smallint, 
    ECHO_ORDER_NUM smallint 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_05_order ( 
    ENCOUNTER_ID, 
    FIRST_ANTI_INF_AT, 
    THROMBOLYSIS_NUM, 
    ANTI_COAG_NUM, 
    NEB_BRONCHDIL_NUM, 
    MV_THERAPY_NUM, 
    IMV_THERAPY_NUM, 
    ECG_ORDER_NUM, 
    ECHO_ORDER_NUM 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  MIN( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.goods_name, 
        oi.cs_name 
      ) ~ * '(头孢|青霉素|美罗培南|亚胺培南|左氧氟沙星|莫西沙星|阿奇霉素|万古霉素|抗感染|抗菌|抗生素)' THEN COALESCE(ord.prescribed_at, ord.start_at, oi.created_at) 
      ELSE NULL 
    END 
  ) AS FIRST_ANTI_INF_AT, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.goods_name, 
        oi.cs_name 
      ) ~ * '(阿替普酶|瑞替普酶|尿激酶|链激酶|替奈普酶)' THEN 1 
      ELSE 0 
    END 
  ) AS THROMBOLYSIS_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.goods_name, 
        oi.cs_name 
      ) ~ * '(肝素|低分子肝素|华法林|利伐沙班|达比加群|依度沙班|艾多沙班|阿哌沙班|抗凝)' THEN 1 
      ELSE 0 
    END 
  ) AS ANTI_COAG_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.goods_name, 
        oi.cs_name, 
        ord.dosage_route_code 
      ) ~ * '(雾化)' 
      AND CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.goods_name, 
        oi.cs_name 
      ) ~ * '(支气管扩张|沙丁胺醇|特布他林|异丙托溴铵|噻托溴铵|福莫特罗|沙美特罗)' THEN 1 
      ELSE 0 
    END 
  ) AS NEB_BRONCHDIL_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.goods_name, 
        oi.cs_name 
      ) ~ * '(机械通气|无创通气|无创呼吸机|有创通气|呼吸机|气管插管|气管切开)' THEN 1 
      ELSE 0 
    END 
  ) AS MV_THERAPY_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.goods_name, 
        oi.cs_name 
      ) ~ * '(有创机械通气|气管插管机械通气|经气管切开机械通气|气管插管|气管切开)' THEN 1 
      ELSE 0 
    END 
  ) AS IMV_THERAPY_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.cs_name 
      ) ~ * '(心电图|十二导联心电)' THEN 1 
      ELSE 0 
    END 
  ) AS ECG_ORDER_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        oi.order_item_content, 
        oi.order_search_content, 
        oi.cs_name 
      ) ~ * '(超声心动|心脏彩超|心脏超声)' THEN 1 
      ELSE 0 
    END 
  ) AS ECHO_ORDER_NUM 
FROM 
  tmp.tmp_resp_qctag_inp_enc_main m 
  INNER JOIN ods_win60.inp_cli_order_item oi ON m.ENCOUNTER_ID = oi.encounter_id 
  LEFT JOIN ods_win60.inp_cli_order ord ON oi.cli_order_id = ord.cli_order_id 
WHERE 
  COALESCE(oi.lake_del_flag, oi.is_del, 0) = 0 
GROUP BY 
  m.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_05_key ON tmp.tmp_resp_qctag_inp_enc_05_order (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_06_emr; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_06_emr ( 
    ENCOUNTER_ID numeric, 
    PTE_HIGH_RISK_NUM smallint, 
    PTE_MAJOR_BLEED_NUM smallint, 
    CAP_SEV_EVAL_NUM smallint, 
    CAP_LOW_RISK_NUM smallint 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_06_emr ( 
    ENCOUNTER_ID, 
    PTE_HIGH_RISK_NUM, 
    PTE_MAJOR_BLEED_NUM, 
    CAP_SEV_EVAL_NUM, 
    CAP_LOW_RISK_NUM 
  ) 
SELECT 
  m.ENCOUNTER_ID, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        sec.inp_emr_section_name, 
        sec.inp_emr_section_display_name, 
        sec.inp_emr_section_plain_text, 
        sec.inp_emr_section_content 
      ) ~ * '(高危.*(PTE|肺栓塞|肺血栓栓塞)|休克|持续性低血压|收缩压.?<.?90)' THEN 1 
      ELSE 0 
    END 
  ) AS PTE_HIGH_RISK_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        sec.inp_emr_section_name, 
        sec.inp_emr_section_display_name, 
        sec.inp_emr_section_plain_text, 
        sec.inp_emr_section_content 
      ) ~ * '(大出血|严重出血|major bleed|major bleeding)' THEN 1 
      ELSE 0 
    END 
  ) AS PTE_MAJOR_BLEED_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        sec.inp_emr_section_name, 
        sec.inp_emr_section_display_name, 
        sec.inp_emr_section_plain_text, 
        sec.inp_emr_section_content 
      ) ~ * '(CURB-?65|\bCRB\b|\bPSI\b|CAP严重程度|肺炎严重程度|社区获得性肺炎.*评分)' THEN 1 
      ELSE 0 
    END 
  ) AS CAP_SEV_EVAL_NUM, 
  MAX( 
    CASE 
      WHEN CONCAT_WS( 
        ' ', 
        sec.inp_emr_section_name, 
        sec.inp_emr_section_display_name, 
        sec.inp_emr_section_plain_text, 
        sec.inp_emr_section_content 
      ) ~ * '(低危.*CAP|低危.*社区获得性肺炎|CURB-?65[^0-9]*(0|1)分|\bCRB\b[^0-9]*0分|\bPSI\b[^0-9]*([0-8]?[0-9]|90)分)' THEN 1 
      ELSE 0 
    END 
  ) AS CAP_LOW_RISK_NUM 
FROM 
  tmp.tmp_resp_qctag_inp_enc_main m 
  INNER JOIN ods_win60.inpatient_emr_section sec ON m.ENCOUNTER_ID = sec.encounter_id 
WHERE 
  COALESCE(sec.lake_del_flag, sec.is_del, 0) = 0 
GROUP BY 
  m.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_resp_qctag_inp_enc_06_key ON tmp.tmp_resp_qctag_inp_enc_06_emr (ENCOUNTER_ID); 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_99_final; 

CREATE TABLE 
  tmp.tmp_resp_qctag_inp_enc_99_final ( 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    PERSON_ID varchar(64), 
    FULL_NAME varchar(128), 
    BIRTH_DATE DATE, 
    ADMITTED_AT TIMESTAMP, 
    DISCHARGED_AT TIMESTAMP, 
    STAT_DATE DATE, 
    DEPT_ID varchar(64), 
    DEPT_NO varchar(32), 
    DEPT_NAME varchar(64), 
    ATND_DOC_ID varchar(64), 
    ATND_DOC_NO varchar(64), 
    ATND_DOC_NAME varchar(128), 
    MAIN_DX_CODE varchar(64), 
    MAIN_DX_NO varchar(64), 
    MAIN_DX_NAME varchar(256), 
    PTE_FLAG varchar(8), 
    COPD_FLAG varchar(8), 
    AECOPD_FLAG varchar(8), 
    CAP_FLAG varchar(8), 
    DVT_EXAM_FLAG varchar(8), 
    PTE_DIAG_CHK_FLAG varchar(8), 
    PTE_RISK_STRAT_FLAG varchar(8), 
    PTE_HIGH_RISK_FLAG varchar(8), 
    PTE_MAJOR_BLEED_FLAG varchar(8), 
    ABG_EXAM_FLAG varchar(8), 
    CHEST_IMG_EXAM_FLAG varchar(8), 
    ECG_EXAM_FLAG varchar(8), 
    ECHO_EXAM_FLAG varchar(8), 
    ANTI_INF_PRE_SAMP_FLAG varchar(8), 
    THROMBOLYSIS_FLAG varchar(8), 
    ANTI_COAG_FLAG varchar(8), 
    NEB_BRONCHDIL_FLAG varchar(8), 
    MV_THERAPY_FLAG varchar(8), 
    IMV_THERAPY_FLAG varchar(8), 
    CAP_SEV_EVAL_FLAG varchar(8), 
    CAP_LOW_RISK_FLAG varchar(8), 
    INP_DEATH_FLAG varchar(8), 
    CURRENT_STATUS varchar(64), 
    HOSPITAL_AREA_ID varchar(64), 
    HOSPITAL_AREA_NO varchar(64), 
    HOSP_SCOPE_SOID varchar(64), 
    HOSPITAL_SOID varchar(64), 
    SYS_SOID varchar(64), 
    IS_DEL SMALLINT, 
    CREATED_AT TIMESTAMP, 
    MODIFIED_AT TIMESTAMP default Clock_Timestamp(), 
    SYS_DATA_SOURCE varchar(32), 
    IS_SYNC varchar(8) default '0', 
    LOCAL_CREATED_AT TIMESTAMP, 
    LOCAL_MODIFIED_AT TIMESTAMP, 
    SOURCE_TABLE_CREATED_AT varchar(64), 
    LOCAL_TABLE_CREATED_AT varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_resp_qctag_inp_enc_99_final ( 
    ENCOUNTER_ID, 
    -- 住院就诊ID 
    ENCOUNTER_TYPE_CODE, 
    -- 就诊类型代码 
    ENCOUNTER_TYPE_NO, 
    -- 就诊类型编号 
    ENCOUNTER_TYPE_NAME, 
    -- 就诊类型名称 
    PERSON_ID, 
    -- 患者ID 
    FULL_NAME, 
    -- 患者姓名 
    BIRTH_DATE, 
    -- 出生日期 
    ADMITTED_AT, 
    -- 入院时间 
    DISCHARGED_AT, 
    -- 出院时间 
    STAT_DATE, 
    -- 统计日期 
    DEPT_ID, 
    -- 当前/出院科室ID 
    DEPT_NO, 
    -- 当前/出院科室编号 
    DEPT_NAME, 
    -- 当前/出院科室名称 
    ATND_DOC_ID, 
    -- 主治医生ID 
    ATND_DOC_NO, 
    -- 主治医生编号 
    ATND_DOC_NAME, 
    -- 主治医生姓名 
    MAIN_DX_CODE, 
    -- 主诊断代码 
    MAIN_DX_NO, 
    -- 主诊断编码 
    MAIN_DX_NAME, 
    -- 主诊断名称 
    PTE_FLAG, 
    -- 急性肺血栓栓塞症标志 
    COPD_FLAG, 
    -- 慢阻肺标志 
    AECOPD_FLAG, 
    -- 慢阻肺急性加重标志 
    CAP_FLAG, 
    -- 社区获得性肺炎标志 
    DVT_EXAM_FLAG, 
    -- 深静脉血栓相关检查标志 
    PTE_DIAG_CHK_FLAG, 
    -- 急性PTE确诊检查标志 
    PTE_RISK_STRAT_FLAG, 
    -- 急性PTE危险分层相关检查标志 
    PTE_HIGH_RISK_FLAG, 
    -- 高危急性PTE标志 
    PTE_MAJOR_BLEED_FLAG, 
    -- 急性PTE大出血标志 
    ABG_EXAM_FLAG, 
    -- 动脉血气分析标志 
    CHEST_IMG_EXAM_FLAG, 
    -- 胸部影像学检查标志 
    ECG_EXAM_FLAG, 
    -- 心电图检查标志 
    ECHO_EXAM_FLAG, 
    -- 超声心动图检查标志 
    ANTI_INF_PRE_SAMP_FLAG, 
    -- 抗感染治疗前病原学送检标志 
    THROMBOLYSIS_FLAG, 
    -- 溶栓治疗标志 
    ANTI_COAG_FLAG, 
    -- 抗凝治疗标志 
    NEB_BRONCHDIL_FLAG, 
    -- 雾化吸入支气管扩张剂标志 
    MV_THERAPY_FLAG, 
    -- 机械通气治疗标志 
    IMV_THERAPY_FLAG, 
    -- 有创机械通气治疗标志 
    CAP_SEV_EVAL_FLAG, 
    -- CAP严重程度评估标志 
    CAP_LOW_RISK_FLAG, 
    -- 低危CAP标志 
    INP_DEATH_FLAG, 
    -- 住院死亡标志 
    CURRENT_STATUS, 
    -- 当前状态 
    HOSPITAL_AREA_ID, 
    -- 院区ID 
    HOSPITAL_AREA_NO, 
    -- 院区编号 
    HOSP_SCOPE_SOID, 
    -- 医院范围SOID 
    HOSPITAL_SOID, 
    -- 医院SOID 
    SYS_SOID, 
    -- 系统SOID 
    IS_DEL, 
    -- 删除标志 
    CREATED_AT, 
    -- 创建时间 
    MODIFIED_AT, 
    -- 修改时间 
    SYS_DATA_SOURCE, 
    -- 系统数据来源 
    IS_SYNC, 
    -- 同步标志 
    LOCAL_CREATED_AT, 
    -- 本地创建时间 
    LOCAL_MODIFIED_AT, 
    -- 本地修改时间 
    SOURCE_TABLE_CREATED_AT, 
    -- 源表创建时间 
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
  ) 
SELECT 
  CAST(b.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID, 
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  b.PERSON_ID AS PERSON_ID, 
  b.FULL_NAME AS FULL_NAME, 
  b.BIRTH_DATE AS BIRTH_DATE, 
  b.ADMITTED_AT AS ADMITTED_AT, 
  b.DISCHARGED_AT AS DISCHARGED_AT, 
  b.STAT_DATE AS STAT_DATE, 
  b.DEPT_ID AS DEPT_ID, 
  b.DEPT_NO AS DEPT_NO, 
  b.DEPT_NAME AS DEPT_NAME, 
  b.ATND_DOC_ID AS ATND_DOC_ID, 
  b.ATND_DOC_NO AS ATND_DOC_NO, 
  b.ATND_DOC_NAME AS ATND_DOC_NAME, 
  COALESCE(dx.MAIN_DX_CODE, 'NA') AS MAIN_DX_CODE, 
  COALESCE(dx.MAIN_DX_NO, 'NA') AS MAIN_DX_NO, 
  COALESCE(dx.MAIN_DX_NAME, '未记录') AS MAIN_DX_NAME, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PTE_FLAG, 
  CASE 
    WHEN COALESCE(dx.COPD_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS COPD_FLAG, 
  CASE 
    WHEN COALESCE(dx.AECOPD_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS AECOPD_FLAG, 
  CASE 
    WHEN COALESCE(dx.CAP_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CAP_FLAG, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 
    AND COALESCE(ris.DVT_EXAM_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS DVT_EXAM_FLAG, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 
    AND COALESCE(ris.PTE_DIAG_CHK_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PTE_DIAG_CHK_FLAG, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 
    AND ( 
      COALESCE(ris.ECHO_EXAM_NUM, 0) = 1 
      OR COALESCE(ris.PTE_DIAG_CHK_NUM, 0) = 1 
    ) 
    AND COALESCE(lis.BNP_TROP_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PTE_RISK_STRAT_FLAG, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 
    AND COALESCE(emr.PTE_HIGH_RISK_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PTE_HIGH_RISK_FLAG, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 
    AND COALESCE(emr.PTE_MAJOR_BLEED_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS PTE_MAJOR_BLEED_FLAG, 
  CASE 
    WHEN COALESCE(dx.AECOPD_NUM, 0) = 1 
    AND COALESCE(lis.ABG_EXAM_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ABG_EXAM_FLAG, 
  CASE 
    WHEN COALESCE(dx.AECOPD_NUM, 0) = 1 
    AND COALESCE(ris.CHEST_IMG_EXAM_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CHEST_IMG_EXAM_FLAG, 
  CASE 
    WHEN COALESCE(dx.COPD_NUM, 0) = 1 
    AND ( 
      COALESCE(ris.ECG_EXAM_NUM, 0) = 1 
      OR COALESCE(ord.ECG_ORDER_NUM, 0) = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS ECG_EXAM_FLAG, 
  CASE 
    WHEN COALESCE(dx.AECOPD_NUM, 0) = 1 
    AND ( 
      COALESCE(ris.ECHO_EXAM_NUM, 0) = 1 
      OR COALESCE(ord.ECHO_ORDER_NUM, 0) = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS ECHO_EXAM_FLAG, 
  CASE 
    WHEN ( 
      COALESCE(dx.AECOPD_NUM, 0) = 1 
      OR COALESCE(dx.CAP_NUM, 0) = 1 
    ) 
    AND lis.PATHOGEN_SAMPLE_AT IS NOT NULL 
    AND ord.FIRST_ANTI_INF_AT IS NOT NULL 
    AND lis.PATHOGEN_SAMPLE_AT < ord.FIRST_ANTI_INF_AT THEN '98175' 
    ELSE '98176' 
  END AS ANTI_INF_PRE_SAMP_FLAG, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 
    AND COALESCE(ord.THROMBOLYSIS_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS THROMBOLYSIS_FLAG, 
  CASE 
    WHEN COALESCE(dx.PTE_NUM, 0) = 1 
    AND COALESCE(ord.ANTI_COAG_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ANTI_COAG_FLAG, 
  CASE 
    WHEN COALESCE(dx.AECOPD_NUM, 0) = 1 
    AND COALESCE(ord.NEB_BRONCHDIL_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS NEB_BRONCHDIL_FLAG, 
  CASE 
    WHEN ( 
      COALESCE(dx.AECOPD_NUM, 0) = 1 
      OR COALESCE(dx.CAP_NUM, 0) = 1 
    ) 
    AND COALESCE(ord.MV_THERAPY_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS MV_THERAPY_FLAG, 
  CASE 
    WHEN COALESCE(dx.AECOPD_NUM, 0) = 1 
    AND COALESCE(ord.IMV_THERAPY_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS IMV_THERAPY_FLAG, 
  CASE 
    WHEN COALESCE(dx.CAP_NUM, 0) = 1 
    AND COALESCE(emr.CAP_SEV_EVAL_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CAP_SEV_EVAL_FLAG, 
  CASE 
    WHEN COALESCE(dx.CAP_NUM, 0) = 1 
    AND COALESCE(emr.CAP_LOW_RISK_NUM, 0) = 1 THEN '98175' 
    ELSE '98176' 
  END AS CAP_LOW_RISK_FLAG, 
  CASE 
    WHEN b.INP_DEATH_NUM = 1 THEN '98175' 
    ELSE '98176' 
  END AS INP_DEATH_FLAG, 
  b.CURRENT_STATUS AS CURRENT_STATUS, 
  b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, 
  b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, 
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  b.HOSPITAL_SOID AS HOSPITAL_SOID, 
  b.SYS_SOID AS SYS_SOID, 
  b.IS_DEL AS IS_DEL, 
  b.CREATED_AT AS CREATED_AT, 
  clock_timestamp() AS MODIFIED_AT, 
  'WIN60' AS SYS_DATA_SOURCE, 
  '0' AS IS_SYNC, 
  b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, 
  clock_timestamp() AS LOCAL_MODIFIED_AT, 
  b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, 
  b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT 
FROM 
  tmp.tmp_resp_qctag_inp_enc_01_base b 
  LEFT JOIN tmp.tmp_resp_qctag_inp_enc_02_dx dx ON b.ENCOUNTER_ID = dx.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_resp_qctag_inp_enc_03_ris ris ON b.ENCOUNTER_ID = ris.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_resp_qctag_inp_enc_04_lis lis ON b.ENCOUNTER_ID = lis.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_resp_qctag_inp_enc_05_order ord ON b.ENCOUNTER_ID = ord.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_resp_qctag_inp_enc_06_emr emr ON b.ENCOUNTER_ID = emr.ENCOUNTER_ID 
WHERE 
  COALESCE(dx.PTE_NUM, 0) = 1 
  OR COALESCE(dx.COPD_NUM, 0) = 1 
  OR COALESCE(dx.AECOPD_NUM, 0) = 1 
  OR COALESCE(dx.CAP_NUM, 0) = 1; 

DELETE FROM 
  public.RESP_QCTAG_INP_ENC t USING tmp.tmp_resp_qctag_inp_enc_99_final f 
WHERE 
  t.ENCOUNTER_ID = f.ENCOUNTER_ID 
  AND t.SYS_SOID = f.SYS_SOID 
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID; 

INSERT INTO 
  public.RESP_QCTAG_INP_ENC ( 
    ENCOUNTER_ID, 
    -- 住院就诊ID 
    ENCOUNTER_TYPE_CODE, 
    -- 就诊类型代码 
    ENCOUNTER_TYPE_NO, 
    -- 就诊类型编号 
    ENCOUNTER_TYPE_NAME, 
    -- 就诊类型名称 
    PERSON_ID, 
    -- 患者ID 
    FULL_NAME, 
    -- 患者姓名 
    BIRTH_DATE, 
    -- 出生日期 
    ADMITTED_AT, 
    -- 入院时间 
    DISCHARGED_AT, 
    -- 出院时间 
    STAT_DATE, 
    -- 统计日期 
    DEPT_ID, 
    -- 当前/出院科室ID 
    DEPT_NO, 
    -- 当前/出院科室编号 
    DEPT_NAME, 
    -- 当前/出院科室名称 
    ATND_DOC_ID, 
    -- 主治医生ID 
    ATND_DOC_NO, 
    -- 主治医生编号 
    ATND_DOC_NAME, 
    -- 主治医生姓名 
    MAIN_DX_CODE, 
    -- 主诊断代码 
    MAIN_DX_NO, 
    -- 主诊断编码 
    MAIN_DX_NAME, 
    -- 主诊断名称 
    PTE_FLAG, 
    -- 急性肺血栓栓塞症标志 
    COPD_FLAG, 
    -- 慢阻肺标志 
    AECOPD_FLAG, 
    -- 慢阻肺急性加重标志 
    CAP_FLAG, 
    -- 社区获得性肺炎标志 
    DVT_EXAM_FLAG, 
    -- 深静脉血栓相关检查标志 
    PTE_DIAG_CHK_FLAG, 
    -- 急性PTE确诊检查标志 
    PTE_RISK_STRAT_FLAG, 
    -- 急性PTE危险分层相关检查标志 
    PTE_HIGH_RISK_FLAG, 
    -- 高危急性PTE标志 
    PTE_MAJOR_BLEED_FLAG, 
    -- 急性PTE大出血标志 
    ABG_EXAM_FLAG, 
    -- 动脉血气分析标志 
    CHEST_IMG_EXAM_FLAG, 
    -- 胸部影像学检查标志 
    ECG_EXAM_FLAG, 
    -- 心电图检查标志 
    ECHO_EXAM_FLAG, 
    -- 超声心动图检查标志 
    ANTI_INF_PRE_SAMP_FLAG, 
    -- 抗感染治疗前病原学送检标志 
    THROMBOLYSIS_FLAG, 
    -- 溶栓治疗标志 
    ANTI_COAG_FLAG, 
    -- 抗凝治疗标志 
    NEB_BRONCHDIL_FLAG, 
    -- 雾化吸入支气管扩张剂标志 
    MV_THERAPY_FLAG, 
    -- 机械通气治疗标志 
    IMV_THERAPY_FLAG, 
    -- 有创机械通气治疗标志 
    CAP_SEV_EVAL_FLAG, 
    -- CAP严重程度评估标志 
    CAP_LOW_RISK_FLAG, 
    -- 低危CAP标志 
    INP_DEATH_FLAG, 
    -- 住院死亡标志 
    CURRENT_STATUS, 
    -- 当前状态 
    HOSPITAL_AREA_ID, 
    -- 院区ID 
    HOSPITAL_AREA_NO, 
    -- 院区编号 
    HOSP_SCOPE_SOID, 
    -- 医院范围SOID 
    HOSPITAL_SOID, 
    -- 医院SOID 
    SYS_SOID, 
    -- 系统SOID 
    IS_DEL, 
    -- 删除标志 
    CREATED_AT, 
    -- 创建时间 
    MODIFIED_AT, 
    -- 修改时间 
    SYS_DATA_SOURCE, 
    -- 系统数据来源 
    IS_SYNC, 
    -- 同步标志 
    LOCAL_CREATED_AT, 
    -- 本地创建时间 
    LOCAL_MODIFIED_AT, 
    -- 本地修改时间 
    SOURCE_TABLE_CREATED_AT, 
    -- 源表创建时间 
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
  ) 
SELECT 
  f.ENCOUNTER_ID, 
  -- 住院就诊ID 
  f.ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  f.ENCOUNTER_TYPE_NO, 
  -- 就诊类型编号 
  f.ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  f.PERSON_ID, 
  -- 患者ID 
  f.FULL_NAME, 
  -- 患者姓名 
  f.BIRTH_DATE, 
  -- 出生日期 
  f.ADMITTED_AT, 
  -- 入院时间 
  f.DISCHARGED_AT, 
  -- 出院时间 
  f.STAT_DATE, 
  -- 统计日期 
  f.DEPT_ID, 
  -- 当前/出院科室ID 
  f.DEPT_NO, 
  -- 当前/出院科室编号 
  f.DEPT_NAME, 
  -- 当前/出院科室名称 
  f.ATND_DOC_ID, 
  -- 主治医生ID 
  f.ATND_DOC_NO, 
  -- 主治医生编号 
  f.ATND_DOC_NAME, 
  -- 主治医生姓名 
  f.MAIN_DX_CODE, 
  -- 主诊断代码 
  f.MAIN_DX_NO, 
  -- 主诊断编码 
  f.MAIN_DX_NAME, 
  -- 主诊断名称 
  f.PTE_FLAG, 
  -- 急性肺血栓栓塞症标志 
  f.COPD_FLAG, 
  -- 慢阻肺标志 
  f.AECOPD_FLAG, 
  -- 慢阻肺急性加重标志 
  f.CAP_FLAG, 
  -- 社区获得性肺炎标志 
  f.DVT_EXAM_FLAG, 
  -- 深静脉血栓相关检查标志 
  f.PTE_DIAG_CHK_FLAG, 
  -- 急性PTE确诊检查标志 
  f.PTE_RISK_STRAT_FLAG, 
  -- 急性PTE危险分层相关检查标志 
  f.PTE_HIGH_RISK_FLAG, 
  -- 高危急性PTE标志 
  f.PTE_MAJOR_BLEED_FLAG, 
  -- 急性PTE大出血标志 
  f.ABG_EXAM_FLAG, 
  -- 动脉血气分析标志 
  f.CHEST_IMG_EXAM_FLAG, 
  -- 胸部影像学检查标志 
  f.ECG_EXAM_FLAG, 
  -- 心电图检查标志 
  f.ECHO_EXAM_FLAG, 
  -- 超声心动图检查标志 
  f.ANTI_INF_PRE_SAMP_FLAG, 
  -- 抗感染治疗前病原学送检标志 
  f.THROMBOLYSIS_FLAG, 
  -- 溶栓治疗标志 
  f.ANTI_COAG_FLAG, 
  -- 抗凝治疗标志 
  f.NEB_BRONCHDIL_FLAG, 
  -- 雾化吸入支气管扩张剂标志 
  f.MV_THERAPY_FLAG, 
  -- 机械通气治疗标志 
  f.IMV_THERAPY_FLAG, 
  -- 有创机械通气治疗标志 
  f.CAP_SEV_EVAL_FLAG, 
  -- CAP严重程度评估标志 
  f.CAP_LOW_RISK_FLAG, 
  -- 低危CAP标志 
  f.INP_DEATH_FLAG, 
  -- 住院死亡标志 
  f.CURRENT_STATUS, 
  -- 当前状态 
  f.HOSPITAL_AREA_ID, 
  -- 院区ID 
  f.HOSPITAL_AREA_NO, 
  -- 院区编号 
  f.HOSP_SCOPE_SOID, 
  -- 医院范围SOID 
  f.HOSPITAL_SOID, 
  -- 医院SOID 
  f.SYS_SOID, 
  -- 系统SOID 
  f.IS_DEL, 
  -- 删除标志 
  f.CREATED_AT, 
  -- 创建时间 
  f.MODIFIED_AT, 
  -- 修改时间 
  f.SYS_DATA_SOURCE, 
  -- 系统数据来源 
  f.IS_SYNC, 
  -- 同步标志 
  f.LOCAL_CREATED_AT, 
  -- 本地创建时间 
  f.LOCAL_MODIFIED_AT, 
  -- 本地修改时间 
  f.SOURCE_TABLE_CREATED_AT, 
  -- 源表创建时间 
  f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
FROM 
  tmp.tmp_resp_qctag_inp_enc_99_final f; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_99_final; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_06_emr; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_05_order; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_04_lis; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_03_ris; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_02_dx; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_01_base; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_main; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_lis_src; 

DROP TABLE 
  IF EXISTS tmp.tmp_resp_qctag_inp_enc_ris_src;

