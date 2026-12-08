-- ============================================================ 
-- CRV_QCTAG_RPT 抽取脚本 
-- 专业: 门诊管理专业 
-- 数据源: HDW ods schema 
-- 目标表: HDW public schema CRV_QCTAG_RPT 
-- 规则: 通用ETL抽取模板规则，显式tmp建表，增量字段lake_modified_at，不使用病案源表 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_crv_qctag_rpt_main; 

CREATE TABLE 
  tmp.tmp_crv_qctag_rpt_main ( 
    CV_REPORT_ID varchar(64), 
    HOSP_SCOPE_SOID varchar(64), 
    SYS_SOID varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_crv_qctag_rpt_main (CV_REPORT_ID, HOSP_SCOPE_SOID, SYS_SOID) 
SELECT 
  DISTINCT CASE 
    WHEN p.qt_work_group_code IS NULL 
    OR p.qt_pattype_code IS NULL THEN concat_ws('_', p.serialno:: varchar, p.reportno:: varchar) 
    ELSE concat_ws( 
      '_', 
      p.serialno:: varchar, 
      p.reportno:: varchar, 
      p.qt_pattype_code, 
      p.qt_work_group_code 
    ) 
  END AS CV_REPORT_ID, 
  COALESCE( 
    CAST(org.parent_id AS VARCHAR), 
    CAST(org.id AS VARCHAR), 
    '1' 
  ) AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ods_wn_lis.dv_qt_panic_list p 
  LEFT JOIN public.basedata_organization org ON p.hospitalcode = org.code 
WHERE 
  p.subsyscode IN ('LIMS', 'BIS') 
  AND p.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
UNION 
SELECT 
  DISTINCT CAST( 
    COALESCE(ecv.exam_critical_values_id, er.exam_task_id) AS VARCHAR 
  ) AS CV_REPORT_ID, 
  COALESCE(CAST(org_scope.id AS VARCHAR), '1') AS HOSP_SCOPE_SOID, 
  'WIN60' AS SYS_SOID 
FROM 
  ( 
    SELECT 
      exam_task_id, 
      hospital_soid:: varchar AS hospital_soid_text, 
      is_del, 
      lake_modified_at 
    FROM 
      ods_win60.exam_report 
  ) er 
  INNER JOIN ods_win60.exam_task task ON er.exam_task_id = task.exam_task_id 
  INNER JOIN ods_win60.exam_encounter encounter ON task.exam_encounter_id = encounter.exam_encounter_id 
  INNER JOIN ods_win60.exam_critical_values ecv ON er.exam_task_id = ecv.exam_task_id 
  LEFT JOIN public.basedata_organization org_scope ON er.hospital_soid_text = org_scope.code 
WHERE 
  COALESCE(er.is_del, 0) = 0 
  AND COALESCE(task.is_del, 0) = 0 
  AND COALESCE(encounter.is_del, 0) = 0 
  AND COALESCE(ecv.is_del, 0) = 0 
  AND COALESCE(task.exam_task_status, 0) > 10 
  AND COALESCE(task.encounter_type_no, '') <> '138140' 
  AND ( 
    er.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR task.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR encounter.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ecv.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

CREATE INDEX idx_tmp_crv_qctag_rpt_main_key ON tmp.tmp_crv_qctag_rpt_main (CV_REPORT_ID, HOSP_SCOPE_SOID, SYS_SOID); 

DROP TABLE 
  IF EXISTS tmp.tmp_crv_qctag_rpt_99_final; 

CREATE TABLE 
  tmp.tmp_crv_qctag_rpt_99_final ( 
    CV_REPORT_ID varchar(64), 
    ENCOUNTER_ID varchar(64), 
    ENCOUNTER_TYPE_CODE varchar(64), 
    ENCOUNTER_TYPE_NO varchar(64), 
    ENCOUNTER_TYPE_NAME varchar(128), 
    PERSON_ID varchar(64), 
    FULL_NAME varchar(128), 
    GENDER_CODE varchar(64), 
    GENDER_NO varchar(64), 
    GENDER_NAME varchar(128), 
    DEPT_ID varchar(64), 
    DEPT_NO varchar(32), 
    DEPT_NAME varchar(64), 
    INP_CRITICAL_FLAG varchar(8), 
    OP_CRITICAL_FLAG varchar(8), 
    ER_CRITICAL_FLAG varchar(8), 
    CRITICAL_ITEM_NO varchar(64), 
    CRITICAL_ITEM_NAME varchar(128), 
    CRITICAL_AT TIMESTAMP, 
    NOTIFY_AT TIMESTAMP, 
    TREAT_AT TIMESTAMP, 
    CRITICAL_RPT_COST_MIN numeric(9, 2), 
    NOTIFY_30MIN_FLAG varchar(8), 
    CRITICAL_TYPE_NO varchar(64), 
    CRITICAL_TYPE_NAME varchar(128), 
    LAB_CRITICAL_FLAG varchar(8), 
    LAB_CRITICAL_RPT_ID varchar(64), 
    EXAM_CRITICAL_FLAG varchar(8), 
    EXAM_CRITICAL_RPT_ID varchar(64), 
    MICRO_CRITICAL_FLAG varchar(8), 
    MICRO_CRITICAL_RPT_ID varchar(64), 
    TODAY_TREAT_FLAG varchar(8), 
    CURRENT_STATUS varchar(64), 
    HOSP_SCOPE_SOID varchar(64), 
    HOSPITAL_SOID varchar(64), 
    SYS_SOID varchar(64), 
    IS_DEL SMALLINT, 
    CREATED_AT TIMESTAMP, 
    MODIFIED_AT TIMESTAMP, 
    SYS_DATA_SOURCE varchar(32), 
    IS_SYNC varchar(8), 
    LOCAL_CREATED_AT TIMESTAMP, 
    LOCAL_MODIFIED_AT TIMESTAMP, 
    SOURCE_TABLE_CREATED_AT varchar(64), 
    LOCAL_TABLE_CREATED_AT varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_crv_qctag_rpt_99_final ( 
    CV_REPORT_ID, 
    ENCOUNTER_ID, 
    ENCOUNTER_TYPE_CODE, 
    ENCOUNTER_TYPE_NO, 
    ENCOUNTER_TYPE_NAME, 
    PERSON_ID, 
    FULL_NAME, 
    GENDER_CODE, 
    GENDER_NO, 
    GENDER_NAME, 
    DEPT_ID, 
    DEPT_NO, 
    DEPT_NAME, 
    INP_CRITICAL_FLAG, 
    OP_CRITICAL_FLAG, 
    ER_CRITICAL_FLAG, 
    CRITICAL_ITEM_NO, 
    CRITICAL_ITEM_NAME, 
    CRITICAL_AT, 
    NOTIFY_AT, 
    TREAT_AT, 
    CRITICAL_RPT_COST_MIN, 
    NOTIFY_30MIN_FLAG, 
    CRITICAL_TYPE_NO, 
    CRITICAL_TYPE_NAME, 
    LAB_CRITICAL_FLAG, 
    LAB_CRITICAL_RPT_ID, 
    EXAM_CRITICAL_FLAG, 
    EXAM_CRITICAL_RPT_ID, 
    MICRO_CRITICAL_FLAG, 
    MICRO_CRITICAL_RPT_ID, 
    TODAY_TREAT_FLAG, 
    CURRENT_STATUS, 
    HOSP_SCOPE_SOID, 
    HOSPITAL_SOID, 
    SYS_SOID, 
    IS_DEL, 
    CREATED_AT, 
    MODIFIED_AT, 
    SYS_DATA_SOURCE, 
    IS_SYNC, 
    LOCAL_CREATED_AT, 
    LOCAL_MODIFIED_AT, 
    SOURCE_TABLE_CREATED_AT, 
    LOCAL_TABLE_CREATED_AT 
  ) 
SELECT 
  DISTINCT ON (b.CV_REPORT_ID, COALESCE(b.hosp_scope_soid, '1')) substring(b.CV_REPORT_ID, 1, 64) AS CV_REPORT_ID, 
  -- 危急值报告ID 
  substring( 
    COALESCE(b.encounter_id_text, b.CV_REPORT_ID), 
    1, 
    64 
  ) AS ENCOUNTER_ID, 
  -- 就诊ID 
  substring(b.encounter_type_code_text, 1, 64) AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  substring( 
    COALESCE( 
      b.encounter_type_no_text, 
      b.encounter_type_code_text, 
      'NA' 
    ), 
    1, 
    64 
  ) AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编号 
  substring(COALESCE(b.encounter_type_name_text, 'NA'), 1, 128) AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  substring(COALESCE(b.person_id_text, 'NA'), 1, 64) AS PERSON_ID, 
  -- 患者ID 
  substring(COALESCE(b.full_name, 'NA'), 1, 128) AS FULL_NAME, 
  -- 患者姓名 
  substring(COALESCE(b.gender_code_text, 'NA'), 1, 64) AS GENDER_CODE, 
  -- 性别代码 
  substring( 
    COALESCE( 
      g.value_no, 
      b.gender_no_text, 
      b.gender_code_text, 
      'NA' 
    ), 
    1, 
    64 
  ) AS GENDER_NO, 
  -- 性别编号 
  substring( 
    COALESCE( 
      g.value_desc, 
      b.gender_name_text, 
      b.gender_code_text, 
      'NA' 
    ), 
    1, 
    128 
  ) AS GENDER_NAME, 
  -- 性别名称 
  substring(COALESCE(b.dept_id_text, 'NA'), 1, 64) AS DEPT_ID, 
  -- 科室ID 
  substring(COALESCE(b.dept_no, b.dept_id_text, 'NA'), 1, 32) AS DEPT_NO, 
  -- 科室编号 
  substring(COALESCE(b.dept_name, 'NA'), 1, 64) AS DEPT_NAME, 
  -- 科室名称 
  CASE 
    WHEN COALESCE(b.encounter_type_name_text, '') ~ '(住院|家床)' 
    OR b.encounter_type_code_text IN ('145235', '145236') THEN '98175' 
    ELSE '98176' 
  END AS INP_CRITICAL_FLAG, 
  -- 住院危急值标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(b.encounter_type_name_text, '') ~ '(门诊)' 
    OR b.encounter_type_code_text = '138138' THEN '98175' 
    ELSE '98176' 
  END AS OP_CRITICAL_FLAG, 
  -- 门诊危急值标志，98175=是，98176=否 
  CASE 
    WHEN COALESCE(b.encounter_type_name_text, '') ~ '(急诊)' 
    OR b.encounter_type_code_text = '138139' THEN '98175' 
    ELSE '98176' 
  END AS ER_CRITICAL_FLAG, 
  -- 急诊危急值标志，98175=是，98176=否 
  substring(COALESCE(b.critical_item_no, b.CV_REPORT_ID), 1, 64) AS CRITICAL_ITEM_NO, 
  -- 危急值项目编号 
  substring( 
    COALESCE( 
      COALESCE(b.critical_item_name_text, b.cv_content_text, ''), 
      '危急值项目未记录' 
    ), 
    1, 
    128 
  ) AS CRITICAL_ITEM_NAME, 
  -- 危急值项目名称 
  COALESCE(b.critical_at, b.created_at, clock_timestamp()) AS CRITICAL_AT, 
  -- 危急值发现时间 
  COALESCE( 
    b.notify_at, 
    b.modified_at, 
    b.created_at, 
    clock_timestamp() 
  ) AS NOTIFY_AT, 
  -- 危急值通知时间 
  COALESCE( 
    b.treat_at, 
    b.notify_at, 
    b.modified_at, 
    b.created_at, 
    clock_timestamp() 
  ) AS TREAT_AT, 
  -- 危急值处置时间 
  ROUND( 
    ( 
      EXTRACT( 
        EPOCH 
        FROM 
          ( 
            COALESCE( 
              b.notify_at, 
              b.modified_at, 
              b.created_at, 
              clock_timestamp() 
            ) - COALESCE(b.critical_at, b.created_at, clock_timestamp()) 
          ) 
      ) / 60.0 
    ):: numeric, 
    2 
  ) AS CRITICAL_RPT_COST_MIN, 
  -- 危急值报告耗时分钟 
  CASE 
    WHEN COALESCE( 
      b.notify_at, 
      b.modified_at, 
      b.created_at, 
      clock_timestamp() 
    ) <= COALESCE(b.critical_at, b.created_at, clock_timestamp()) + INTERVAL '30 minutes' THEN '98175' 
    ELSE '98176' 
  END AS NOTIFY_30MIN_FLAG, 
  -- 30分钟内通知标志，98175=是，98176=否 
  substring(COALESCE(b.critical_type_no_text, 'NA'), 1, 64) AS CRITICAL_TYPE_NO, 
  -- 危急值类型编号 
  substring(COALESCE(b.critical_type_name_text, '危急值'), 1, 128) AS CRITICAL_TYPE_NAME, 
  -- 危急值类型名称 
  CASE 
    WHEN b.lab_hit = 1 THEN '98175' 
    ELSE '98176' 
  END AS LAB_CRITICAL_FLAG, 
  -- 检验危急值标志，98175=是，98176=否 
  substring( 
    CASE 
      WHEN b.lab_hit = 1 THEN b.CV_REPORT_ID 
      ELSE 'NA' 
    END, 
    1, 
    64 
  ) AS LAB_CRITICAL_RPT_ID, 
  -- 检验危急值报告ID 
  CASE 
    WHEN b.exam_hit = 1 THEN '98175' 
    ELSE '98176' 
  END AS EXAM_CRITICAL_FLAG, 
  -- 检查危急值标志，98175=是，98176=否 
  substring( 
    CASE 
      WHEN b.exam_hit = 1 THEN COALESCE(b.exam_report_id_text, b.CV_REPORT_ID) 
      ELSE 'NA' 
    END, 
    1, 
    64 
  ) AS EXAM_CRITICAL_RPT_ID, 
  -- 检查危急值报告ID 
  CASE 
    WHEN COALESCE(b.critical_item_name_text, b.cv_content_text, '') ~ '(微生物|培养|细菌|真菌)' THEN '98175' 
    ELSE '98176' 
  END AS MICRO_CRITICAL_FLAG, 
  -- 微生物危急值标志，98175=是，98176=否 
  substring( 
    CASE 
      WHEN COALESCE(b.critical_item_name_text, b.cv_content_text, '') ~ '(微生物|培养|细菌|真菌)' THEN b.CV_REPORT_ID 
      ELSE 'NA' 
    END, 
    1, 
    64 
  ) AS MICRO_CRITICAL_RPT_ID, 
  -- 微生物危急值报告ID 
  CASE 
    WHEN DATE( 
      COALESCE( 
        b.treat_at, 
        b.notify_at, 
        b.modified_at, 
        b.created_at, 
        clock_timestamp() 
      ) 
    ) = DATE( 
      COALESCE(b.critical_at, b.created_at, clock_timestamp()) 
    ) THEN '98175' 
    ELSE '98176' 
  END AS TODAY_TREAT_FLAG, 
  -- 当日处置标志，98175=是，98176=否 
  substring(COALESCE(b.current_status_text, 'NA'), 1, 64) AS CURRENT_STATUS, 
  -- 当前状态 
  substring(COALESCE(b.hosp_scope_soid, '1'), 1, 64) AS HOSP_SCOPE_SOID, 
  -- 医疗机构SOID 
  substring(COALESCE(b.hospital_area_soid, '1'), 1, 64) AS HOSPITAL_SOID, 
  -- 院区SOID 
  substring('WIN60', 1, 64) AS SYS_SOID, 
  -- 系统SOID 
  COALESCE(b.is_del, 0):: SMALLINT AS IS_DEL, 
  -- 删除标志 
  COALESCE(b.created_at, clock_timestamp()) AS CREATED_AT, 
  -- 创建时间 
  COALESCE(b.modified_at, b.created_at, clock_timestamp()) AS MODIFIED_AT, 
  -- 修改时间 
  substring(b.source_table_name, 1, 32) AS SYS_DATA_SOURCE, 
  -- 系统数据来源 
  '0' AS IS_SYNC, 
  -- 同步标志 
  clock_timestamp() AS LOCAL_CREATED_AT, 
  -- 本地创建时间 
  clock_timestamp() AS LOCAL_MODIFIED_AT, 
  -- 本地修改时间 
  substring( 
    TO_CHAR( 
      COALESCE(b.created_at, clock_timestamp()), 
      'YYYY-MM-DD HH24:MI:SS' 
    ), 
    1, 
    64 
  ) AS SOURCE_TABLE_CREATED_AT, 
  -- 源表创建时间 
  substring( 
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS'), 
    1, 
    64 
  ) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
FROM 
  tmp.tmp_crv_qctag_rpt_main m 
  INNER JOIN ( 
    SELECT 
      substring( 
        CASE 
          WHEN p.qt_work_group_code IS NULL 
          OR p.qt_pattype_code IS NULL THEN concat_ws('_', p.serialno:: varchar, p.reportno:: varchar) 
          ELSE concat_ws( 
            '_', 
            p.serialno:: varchar, 
            p.reportno:: varchar, 
            p.qt_pattype_code, 
            p.qt_work_group_code 
          ) 
        END, 
        1, 
        64 
      ) AS CV_REPORT_ID, 
      substring( 
        COALESCE( 
          p.hospno, 
          p.orgapplyno, 
          p.reportno:: varchar, 
          p.serialno:: varchar 
        ), 
        1, 
        64 
      ) AS encounter_id_text, 
      substring( 
        CASE 
          WHEN ss.slavename = '门诊' THEN '138138' 
          WHEN ss.slavename = '急诊' THEN '138139' 
          WHEN ss.slavename = '体检' THEN '138140' 
          WHEN ss.slavename = '住院' THEN '145235' 
          WHEN ss.slavename = '家床' THEN '145236' 
          ELSE '138141' 
        END, 
        1, 
        64 
      ) AS encounter_type_code_text, 
      substring(p.wardorreg, 1, 64) AS encounter_type_no_text, 
      substring(COALESCE(ss.slavename, p.wardorregname), 1, 128) AS encounter_type_name_text, 
      substring(COALESCE(p.patname, p.cardno), 1, 64) AS person_id_text, 
      substring(p.patname, 1, 128) AS full_name, 
      substring(p.sexdesc, 1, 64) AS gender_code_text, 
      substring(p.sexdesc, 1, 64) AS gender_no_text, 
      substring(p.sexdesc, 1, 128) AS gender_name_text, 
      substring( 
        COALESCE(p.execdeptcode, p.confirmdept, p.applydeptcode), 
        1, 
        64 
      ) AS dept_id_text, 
      substring( 
        COALESCE(p.execdeptcode, p.confirmdept, p.applydeptcode), 
        1, 
        32 
      ) AS dept_no, 
      substring( 
        COALESCE(p.execdeptname, p.confirmdeptname, p.applydeptname), 
        1, 
        64 
      ) AS dept_name, 
      substring( 
        COALESCE(p.examcode, p.samplecode, p.reportno:: varchar), 
        1, 
        64 
      ) AS critical_item_no, 
      substring( 
        COALESCE( 
          p.examname, 
          p.reportdesc, 
          p.samplename, 
          p.mainsamplename 
        ), 
        1, 
        128 
      ) AS critical_item_name_text, 
      substring(p.reportdesc, 1, 128) AS cv_content_text, 
      p.firstchecktime AS critical_at, 
      COALESCE( 
        p.notifydoctortime, 
        p.calldate, 
        p.pubdate, 
        p.verifydate 
      ) AS notify_at, 
      COALESCE( 
        p.handletime, 
        p.execconfirmtime, 
        p.confirmdate, 
        p.notifydoctortime, 
        p.calldate 
      ) AS treat_at, 
      substring(COALESCE(p.subsyscode, p.systype, 'LIS'), 1, 64) AS critical_type_no_text, 
      substring( 
        CASE 
          WHEN p.subsyscode = 'BIS' THEN '检验危急值-BIS' 
          ELSE '检验危急值' 
        END, 
        1, 
        128 
      ) AS critical_type_name_text, 
      1 AS lab_hit, 
      0 AS exam_hit, 
      substring(NULL:: varchar, 1, 64) AS exam_report_id_text, 
      substring( 
        COALESCE(p.status, p.verifystatus, p.recallstatus, '1'), 
        1, 
        64 
      ) AS current_status_text, 
      substring( 
        COALESCE( 
          CAST(org.parent_id AS VARCHAR), 
          CAST(org.id AS VARCHAR), 
          '1' 
        ), 
        1, 
        64 
      ) AS hosp_scope_soid, 
      substring(COALESCE(CAST(org.id AS VARCHAR), '1'), 1, 64) AS hospital_area_soid, 
      COALESCE(p.lake_del_flag, 0) AS is_del, 
      COALESCE( 
        p.bussinessdate, 
        p.firstchecktime, 
        p.lake_modified_at, 
        clock_timestamp() 
      ) AS created_at, 
      COALESCE( 
        p.lake_modified_at, 
        p.verifydate, 
        p.pubdate, 
        p.firstchecktime, 
        clock_timestamp() 
      ) AS modified_at, 
      substring('DV_QT_PANIC_LIST', 1, 32) AS source_table_name 
    FROM 
      ods_wn_lis.dv_qt_panic_list p 
      LEFT JOIN public.basedata_organization org ON p.hospitalcode = org.code 
      LEFT JOIN ods_wn_lis.slave ss ON p.wardorreg = ss.slaveno 
      AND p.hospitalcode = ss.hospitalcode 
      AND p.subsyscode = ss.subsyscode 
      AND ss.classcode = '病人类型' 
    WHERE 
      p.subsyscode IN ('LIMS', 'BIS') 
      AND COALESCE(p.lake_del_flag, 0) = 0 
    UNION ALL 
    SELECT 
      substring( 
        CAST( 
          COALESCE(ecv.exam_critical_values_id, er.exam_task_id) AS VARCHAR 
        ), 
        1, 
        64 
      ) AS CV_REPORT_ID, 
      substring( 
        COALESCE( 
          encounter.enc_reg_seq_no, 
          task.admission_number, 
          task.patient_no, 
          task.exam_task_id:: varchar 
        ), 
        1, 
        64 
      ) AS encounter_id_text, 
      substring(task.encounter_type_no, 1, 64) AS encounter_type_code_text, 
      substring(task.encounter_type_no, 1, 64) AS encounter_type_no_text, 
      substring( 
        CASE 
          task.encounter_type_no 
          WHEN '138138' THEN '门诊' 
          WHEN '138139' THEN '急诊' 
          WHEN '138140' THEN '体检' 
          WHEN '145235' THEN '住院' 
          WHEN '145236' THEN '家床' 
          ELSE '检查' 
        END, 
        1, 
        128 
      ) AS encounter_type_name_text, 
      substring( 
        COALESCE( 
          encounter.biz_role_id:: varchar, 
          task.patient_no, 
          task.card_no 
        ), 
        1, 
        64 
      ) AS person_id_text, 
      substring(task.full_name, 1, 128) AS full_name, 
      substring(task.gender_code:: varchar, 1, 64) AS gender_code_text, 
      substring(NULL:: varchar, 1, 64) AS gender_no_text, 
      substring(NULL:: varchar, 1, 128) AS gender_name_text, 
      substring( 
        COALESCE( 
          ecv.informed_dept_id:: varchar, 
          task.exec_dept_id:: varchar, 
          task.apply_dept_id:: varchar 
        ), 
        1, 
        64 
      ) AS dept_id_text, 
      substring( 
        COALESCE( 
          ecv.informed_dept_no, 
          task.exec_dept_no, 
          task.apply_dept_no 
        ), 
        1, 
        32 
      ) AS dept_no, 
      substring( 
        COALESCE( 
          ecv.informed_dept_name, 
          task.apply_dept_name, 
          task.apply_dept_name 
        ), 
        1, 
        64 
      ) AS dept_name, 
      substring( 
        COALESCE( 
          ecv.critical_values_no, 
          task.exam_category_no, 
          er.exam_task_id:: varchar 
        ), 
        1, 
        64 
      ) AS critical_item_no, 
      substring( 
        COALESCE( 
          ecv.critical_values_desc, 
          task.exam_category_name, 
          cat.exam_category_name, 
          er.exam_conclusion_plain_text 
        ), 
        1, 
        128 
      ) AS critical_item_name_text, 
      substring(er.exam_conclusion_plain_text, 1, 128) AS cv_content_text, 
      ecv.created_at AS critical_at, 
      COALESCE( 
        ecv.publish_at, 
        ecv.called_at, 
        ecv.review_at, 
        er.report_at, 
        er.modified_at 
      ) AS notify_at, 
      COALESCE( 
        ecv.processed_at, 
        ecv.notified_procedure_at, 
        ecv.comformed_at, 
        ecv.dept_confirm_at, 
        ecv.publish_at, 
        er.report_at 
      ) AS treat_at, 
      substring( 
        COALESCE( 
          er.system_source_no, 
          task.system_source_no, 
          ecv.system_source_no, 
          task.exam_category_no, 
          'EXAM' 
        ), 
        1, 
        64 
      ) AS critical_type_no_text, 
      substring( 
        CASE 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%WTWJ%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%无痛胃镜%' THEN '检查危急值-无痛胃镜' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%WJ%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%胃镜%' THEN '检查危急值-胃镜' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%WTCJ%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%无痛肠镜%' THEN '检查危急值-无痛肠镜' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%CJ%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%肠镜%' THEN '检查危急值-肠镜' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%ERCP%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%ERCP%' THEN '检查危急值-ERCP' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%EUS%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%超声%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%EUS%' THEN '检查危急值-超声' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%CAPSULE%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%胶囊%' THEN '检查危急值-胶囊胃镜' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%ESD%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%ESD%' THEN '检查危急值-ESD' 
          WHEN UPPER( 
            COALESCE(cat.exam_category_no, task.exam_category_no, '') 
          ) LIKE '%ENDOSCO%' 
          OR COALESCE( 
            cat.exam_category_name, 
            task.exam_category_name, 
            '' 
          ) LIKE '%内镜%' THEN '检查危急值-内镜' 
          ELSE '检查危急值' 
        END, 
        1, 
        128 
      ) AS critical_type_name_text, 
      0 AS lab_hit, 
      1 AS exam_hit, 
      substring( 
        CAST( 
          COALESCE(ecv.exam_critical_values_id, er.exam_task_id) AS VARCHAR 
        ), 
        1, 
        64 
      ) AS exam_report_id_text, 
      substring( 
        COALESCE( 
          ecv.critical_values_status:: varchar, 
          task.exam_task_status:: varchar, 
          '1' 
        ), 
        1, 
        64 
      ) AS current_status_text, 
      substring(COALESCE(CAST(org_scope.id AS VARCHAR), '1'), 1, 64) AS hosp_scope_soid, 
      substring(COALESCE(CAST(org_area.id AS VARCHAR), '1'), 1, 64) AS hospital_area_soid, 
      COALESCE(ecv.is_del, er.is_del, task.is_del, 0) AS is_del, 
      COALESCE( 
        er.created_at, 
        task.created_at, 
        ecv.created_at, 
        clock_timestamp() 
      ) AS created_at, 
      COALESCE( 
        ecv.lake_modified_at, 
        er.lake_modified_at, 
        task.lake_modified_at, 
        encounter.lake_modified_at, 
        clock_timestamp() 
      ) AS modified_at, 
      substring('EXAM_CRITICAL_VALUES', 1, 32) AS source_table_name 
    FROM 
      ( 
        SELECT 
          exam_task_id, 
          system_source_no, 
          exam_conclusion_plain_text, 
          report_at, 
          hospital_soid, 
          hospital_soid:: varchar AS hospital_soid_text, 
          is_del, 
          created_at, 
          modified_at, 
          lake_modified_at 
        FROM 
          ods_win60.exam_report 
      ) er 
      INNER JOIN ( 
        SELECT 
          exam_task_id, 
          exam_encounter_id, 
          system_source_no, 
          encounter_type_no, 
          patient_no, 
          full_name, 
          gender_code, 
          card_no, 
          admission_number, 
          exam_category_id, 
          exam_category_no, 
          exam_category_name, 
          exam_task_status, 
          exec_dept_id, 
          exec_dept_no, 
          apply_dept_name AS exec_dept_name, 
          apply_dept_id, 
          apply_dept_no, 
          apply_dept_name, 
          source_hospital_soid, 
          hospital_soid, 
          is_del, 
          created_at, 
          lake_modified_at, 
          COALESCE(source_hospital_soid, hospital_soid):: varchar AS source_hospital_soid_text 
        FROM 
          ods_win60.exam_task 
      ) task ON er.exam_task_id = task.exam_task_id 
      INNER JOIN ods_win60.exam_encounter encounter ON task.exam_encounter_id = encounter.exam_encounter_id 
      INNER JOIN ods_win60.exam_critical_values ecv ON er.exam_task_id = ecv.exam_task_id 
      LEFT JOIN ods_win60.exam_category cat ON task.exam_category_id = cat.exam_category_id 
      LEFT JOIN public.basedata_organization org_scope ON er.hospital_soid_text = org_scope.code 
      LEFT JOIN public.basedata_organization org_area ON task.source_hospital_soid_text = org_area.code 
    WHERE 
      COALESCE(er.is_del, 0) = 0 
      AND COALESCE(task.is_del, 0) = 0 
      AND COALESCE(encounter.is_del, 0) = 0 
      AND COALESCE(ecv.is_del, 0) = 0 
      AND COALESCE(task.exam_task_status, 0) > 10 
      AND COALESCE(task.encounter_type_no, '') <> '138140' 
  ) b ON m.CV_REPORT_ID = b.CV_REPORT_ID 
  AND m.HOSP_SCOPE_SOID = b.hosp_scope_soid 
  LEFT JOIN public.value_set g ON b.gender_code_text = g.value_id; 

DELETE FROM 
  public.CRV_QCTAG_RPT t USING tmp.tmp_crv_qctag_rpt_99_final f 
WHERE 
  t.CV_REPORT_ID = f.CV_REPORT_ID 
  AND t.SYS_SOID = f.SYS_SOID 
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID; 

INSERT INTO 
  public.CRV_QCTAG_RPT ( 
    CV_REPORT_ID, 
    -- 危急值报告ID 
    ENCOUNTER_ID, 
    -- 就诊ID 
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
    GENDER_CODE, 
    -- 性别代码 
    GENDER_NO, 
    -- 性别编号 
    GENDER_NAME, 
    -- 性别名称 
    DEPT_ID, 
    -- 科室ID 
    DEPT_NO, 
    -- 科室编号 
    DEPT_NAME, 
    -- 科室名称 
    INP_CRITICAL_FLAG, 
    -- 住院危急值标志，98175=是，98176=否 
    OP_CRITICAL_FLAG, 
    -- 门诊危急值标志，98175=是，98176=否 
    ER_CRITICAL_FLAG, 
    -- 急诊危急值标志，98175=是，98176=否 
    CRITICAL_ITEM_NO, 
    -- 危急值项目编号 
    CRITICAL_ITEM_NAME, 
    -- 危急值项目名称 
    CRITICAL_AT, 
    -- 危急值发现时间 
    NOTIFY_AT, 
    -- 危急值通知时间 
    TREAT_AT, 
    -- 危急值处置时间 
    CRITICAL_RPT_COST_MIN, 
    -- 危急值报告耗时分钟 
    NOTIFY_30MIN_FLAG, 
    -- 30分钟内通知标志，98175=是，98176=否 
    CRITICAL_TYPE_NO, 
    -- 危急值类型编号 
    CRITICAL_TYPE_NAME, 
    -- 危急值类型名称 
    LAB_CRITICAL_FLAG, 
    -- 检验危急值标志，98175=是，98176=否 
    LAB_CRITICAL_RPT_ID, 
    -- 检验危急值报告ID 
    EXAM_CRITICAL_FLAG, 
    -- 检查危急值标志，98175=是，98176=否 
    EXAM_CRITICAL_RPT_ID, 
    -- 检查危急值报告ID 
    MICRO_CRITICAL_FLAG, 
    -- 微生物危急值标志，98175=是，98176=否 
    MICRO_CRITICAL_RPT_ID, 
    -- 微生物危急值报告ID 
    TODAY_TREAT_FLAG, 
    -- 当日处置标志，98175=是，98176=否 
    CURRENT_STATUS, 
    -- 当前状态 
    HOSP_SCOPE_SOID, 
    -- 医疗机构SOID 
    HOSPITAL_SOID, 
    -- 院区SOID 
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
  f.CV_REPORT_ID AS CV_REPORT_ID, 
  -- 危急值报告ID 
  f.ENCOUNTER_ID AS ENCOUNTER_ID, 
  -- 就诊ID 
  f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, 
  -- 就诊类型代码 
  f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, 
  -- 就诊类型编号 
  f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, 
  -- 就诊类型名称 
  f.PERSON_ID AS PERSON_ID, 
  -- 患者ID 
  f.FULL_NAME AS FULL_NAME, 
  -- 患者姓名 
  f.GENDER_CODE AS GENDER_CODE, 
  -- 性别代码 
  f.GENDER_NO AS GENDER_NO, 
  -- 性别编号 
  f.GENDER_NAME AS GENDER_NAME, 
  -- 性别名称 
  f.DEPT_ID AS DEPT_ID, 
  -- 科室ID 
  f.DEPT_NO AS DEPT_NO, 
  -- 科室编号 
  f.DEPT_NAME AS DEPT_NAME, 
  -- 科室名称 
  f.INP_CRITICAL_FLAG AS INP_CRITICAL_FLAG, 
  -- 住院危急值标志，98175=是，98176=否 
  f.OP_CRITICAL_FLAG AS OP_CRITICAL_FLAG, 
  -- 门诊危急值标志，98175=是，98176=否 
  f.ER_CRITICAL_FLAG AS ER_CRITICAL_FLAG, 
  -- 急诊危急值标志，98175=是，98176=否 
  f.CRITICAL_ITEM_NO AS CRITICAL_ITEM_NO, 
  -- 危急值项目编号 
  f.CRITICAL_ITEM_NAME AS CRITICAL_ITEM_NAME, 
  -- 危急值项目名称 
  f.CRITICAL_AT AS CRITICAL_AT, 
  -- 危急值发现时间 
  f.NOTIFY_AT AS NOTIFY_AT, 
  -- 危急值通知时间 
  f.TREAT_AT AS TREAT_AT, 
  -- 危急值处置时间 
  f.CRITICAL_RPT_COST_MIN AS CRITICAL_RPT_COST_MIN, 
  -- 危急值报告耗时分钟 
  f.NOTIFY_30MIN_FLAG AS NOTIFY_30MIN_FLAG, 
  -- 30分钟内通知标志，98175=是，98176=否 
  f.CRITICAL_TYPE_NO AS CRITICAL_TYPE_NO, 
  -- 危急值类型编号 
  f.CRITICAL_TYPE_NAME AS CRITICAL_TYPE_NAME, 
  -- 危急值类型名称 
  f.LAB_CRITICAL_FLAG AS LAB_CRITICAL_FLAG, 
  -- 检验危急值标志，98175=是，98176=否 
  f.LAB_CRITICAL_RPT_ID AS LAB_CRITICAL_RPT_ID, 
  -- 检验危急值报告ID 
  f.EXAM_CRITICAL_FLAG AS EXAM_CRITICAL_FLAG, 
  -- 检查危急值标志，98175=是，98176=否 
  f.EXAM_CRITICAL_RPT_ID AS EXAM_CRITICAL_RPT_ID, 
  -- 检查危急值报告ID 
  f.MICRO_CRITICAL_FLAG AS MICRO_CRITICAL_FLAG, 
  -- 微生物危急值标志，98175=是，98176=否 
  f.MICRO_CRITICAL_RPT_ID AS MICRO_CRITICAL_RPT_ID, 
  -- 微生物危急值报告ID 
  f.TODAY_TREAT_FLAG AS TODAY_TREAT_FLAG, 
  -- 当日处置标志，98175=是，98176=否 
  f.CURRENT_STATUS AS CURRENT_STATUS, 
  -- 当前状态 
  f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, 
  -- 医疗机构SOID 
  f.HOSPITAL_SOID AS HOSPITAL_SOID, 
  -- 院区SOID 
  f.SYS_SOID AS SYS_SOID, 
  -- 系统SOID 
  f.IS_DEL AS IS_DEL, 
  -- 删除标志 
  f.CREATED_AT AS CREATED_AT, 
  -- 创建时间 
  f.MODIFIED_AT AS MODIFIED_AT, 
  -- 修改时间 
  f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, 
  -- 系统数据来源 
  f.IS_SYNC AS IS_SYNC, 
  -- 同步标志 
  f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, 
  -- 本地创建时间 
  f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, 
  -- 本地修改时间 
  f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, 
  -- 源表创建时间 
  f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间 
FROM 
  tmp.tmp_crv_qctag_rpt_99_final f; 

DROP TABLE 
  IF EXISTS tmp.tmp_crv_qctag_rpt_main; 

DROP TABLE 
  IF EXISTS tmp.tmp_crv_qctag_rpt_99_final;

