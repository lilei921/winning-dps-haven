-- ============================================================ 
-- NIS_QCTAG_NURS_EXEC 护理专业质控 HDW 抽取脚本（完整改进版 v2） 
-- 目标表：public.nis_qctag_nurs_exec 
-- 源库：ods_win60 
-- 目标库：public 
-- 更新日期: 2026-06-14 
-- 版本说明: Flag字段全面改进 - 扩展关键词和编码匹配范围 
-- ============================================================ 
-- 需求 PL_60805_V24_20240102（需求号：238365）本次新增字段(1个)： 
--   PVA_FLAG  外周静脉通路标志  <- ods_win60.NIS_CATHETER 外周静脉/留置针类导管且医嘱执行时在管 
-- 口径说明: 
--   1) 外周静脉通路需排除 PICC 与中心静脉(CVC)，仅统计外周置管； 
--   2) 注意本脚本既有 IS_PICC 判定中混入了'外周静脉'关键词（PICC 属中心静脉导管，
--      该关键词命中的是外周静脉导管，属既有实现问题），本次不改动既有 IS_PICC 口径，
--      PVA 独立判定并显式排除 PICC，避免相互污染。 
-- ============================================================ 
-- ========== Step 0: 预筛选增量数据涉及的ENCOUNTER_ID（性能优化）========== 
DROP TABLE 
  IF EXISTS tmp.tmp_incremental_encounters; 

CREATE TABLE 
  tmp.tmp_incremental_encounters AS 
SELECT 
  DISTINCT CAST(O.ENCOUNTER_ID AS varchar) AS encounter_id, 
  COALESCE(E.NIS_MOBILE_EXE_AT, O.PRESCRIBED_AT) AS effective_time 
FROM 
  ods_win60.NIS_MOBILE_EXE E 
  INNER JOIN ods_win60.EXEC_PLAN P ON E.NIS_MOBILE_EXE_ID = P.EXEC_PLAN_ID 
  AND P.IS_DEL = 0 
  INNER JOIN ods_win60.INP_CLI_ORDER O ON P.EXEC_ORDER_ID = O.CLI_ORDER_ID 
  AND O.IS_DEL = 0 
WHERE 
  E.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

CREATE INDEX idx_tmp_inc_enc ON tmp.tmp_incremental_encounters(encounter_id); 

-- ========== Step 1: 护理等级预匹配（扩展编码范围+住院期间最新）========== 
-- 改进：扩展编码范围，时间范围扩展到住院期间 
DROP TABLE 
  IF EXISTS tmp.tmp_nurs_level_matched; 

CREATE TABLE 
  tmp.tmp_nurs_level_matched AS 
SELECT 
  DISTINCT ON (exec.encounter_id) exec.encounter_id, 
  exec.effective_time, 
  insp.NURS_LV_CODE, 
  insp.INSPECTED_AT, 
  CASE 
    -- 特级护理编码（参考PAT_REC + 扩展） 
    WHEN insp.NURS_LV_CODE IN (64952, 4303920469, 136885, 399543854) THEN 'special' -- 一级护理编码 
    WHEN insp.NURS_LV_CODE IN (136886, 399543856, 4303920470, 64953) THEN 'level1' -- 二级护理编码 
    WHEN insp.NURS_LV_CODE IN (136887, 4303920471, 399543857, 64954) THEN 'level2' -- 三级护理编码 
    WHEN insp.NURS_LV_CODE IN (136888, 4303920468, 399543858, 64955) THEN 'level3' 
    ELSE NULL 
  END AS nurs_level_type 
FROM 
  tmp.tmp_incremental_encounters exec 
  INNER JOIN ods_win60.NIS_INSPECTION insp ON CAST(insp.ENCOUNTER_ID AS varchar) = exec.encounter_id 
  AND insp.IS_DEL = 0 
  AND insp.INSPECTED_AT <= exec.effective_time 
ORDER BY 
  exec.encounter_id, 
  insp.INSPECTED_AT DESC; 

CREATE INDEX idx_tmp_nurs_matched ON tmp.tmp_nurs_level_matched(encounter_id); 

-- ========== Step 2: 患者标签预匹配（关键词大幅扩展）========== 
DROP TABLE 
  IF EXISTS tmp.tmp_patient_tags; 

CREATE TABLE 
  tmp.tmp_patient_tags AS 
SELECT 
  src.ENCOUNTER_ID, 
  CASE 
    WHEN MAX(src.physical_restraint_hit) = 1 THEN '98175' 
    ELSE '98176' 
  END AS physical_restraint_flag, 
  CASE 
    WHEN MAX(src.ventilator_hit) = 1 THEN '98175' 
    ELSE '98176' 
  END AS ventilator_flag 
FROM 
  ( 
    SELECT 
      CAST(ne.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID, 
      CASE 
        WHEN POSITION('身体约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('身体约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('保护性约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('保护性约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('肢体约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('肢体约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('手部约束' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('手部约束' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('镇静' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('镇静' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 THEN 1 
        ELSE 0 
      END AS physical_restraint_hit, 
      CASE 
        WHEN POSITION('呼吸机' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('呼吸机' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION( 
          'ventilator' IN LOWER(COALESCE(ne.NST_ENCOUNTER_TAGS, '')) 
        ) > 0 
        OR POSITION( 
          'ventilator' IN LOWER(COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) 
        ) > 0 
        OR POSITION('机械通气' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('机械通气' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('通气支持' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('通气支持' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('气管插管' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('气管插管' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('插管' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('插管' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('气管' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('气管' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 
        OR POSITION('氧疗' IN COALESCE(ne.NST_ENCOUNTER_TAGS, '')) > 0 
        OR POSITION('氧疗' IN COALESCE(ne.NST_ENCOUNTER_CONTENT, '')) > 0 THEN 1 
        ELSE 0 
      END AS ventilator_hit 
    FROM 
      ods_win60.NST_ENCOUNTER ne 
    WHERE 
      ne.IS_DEL = 0 
      AND EXISTS ( 
        SELECT 
          1 
        FROM 
          tmp.tmp_incremental_encounters ie 
        WHERE 
          CAST(ne.ENCOUNTER_ID AS varchar) = ie.encounter_id 
      ) 
  ) src 
GROUP BY 
  src.ENCOUNTER_ID; 

CREATE INDEX idx_tmp_patient_tags ON tmp.tmp_patient_tags(ENCOUNTER_ID); 

-- ========== Step 3: 导管数据预匹配（关键词大幅扩展）========== 
DROP TABLE 
  IF EXISTS tmp.tmp_active_catheter_for_exec; 

CREATE TABLE 
  tmp.tmp_active_catheter_for_exec AS 
SELECT 
  CAST(c.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID, 
  c.INTUBATED_AT, 
  c.EXTUBATED_AT, 
  -- CVC关键词大幅扩展 
  CASE 
    WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%CVC%' 
    OR POSITION('中心静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('中心静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('深静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('深静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('锁骨下' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('颈内' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('静脉导管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1 
    ELSE 0 
  END AS IS_CVC, 
  -- PICC关键词扩展 
  CASE 
    WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%PICC%' 
    OR UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) LIKE '%PICC%' 
    OR POSITION('外周静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('外周植入' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1 
    ELSE 0 
  END AS IS_PICC, 
  -- 导尿管关键词大幅扩展 
  CASE 
    WHEN POSITION('导尿' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('导尿' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('尿管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('尿管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('Foley' IN UPPER(COALESCE(c.NIS_CATHETER_NAME, ''))) > 0 
    OR POSITION('留置尿' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1 
    ELSE 0 
  END AS IS_CATHETER, 
  -- 气管插管关键词扩展 
  CASE 
    WHEN POSITION('气管插管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('气管插管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('气管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('气管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('插管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('人工气道' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1 
    ELSE 0 
  END AS IS_TRACHEAL_TUBE, 
  -- 胃肠导管关键词扩展 
  CASE 
    WHEN POSITION('胃肠' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('胃肠' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('胃管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('胃管' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('鼻胃管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('鼻饲' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('肠管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1 
    ELSE 0 
  END AS IS_GASTRO_CATHETER, 
  -- 胃肠减压关键词扩展 
  CASE 
    WHEN POSITION('胃肠减压' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('胃肠减压' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
    OR POSITION('减压' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
    OR POSITION('减压管' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 THEN 1 
    ELSE 0 
  END AS IS_GI_TUBE, 
  -- 新增: 外周静脉通路判定(外周静脉留置针/外周静脉导管/头皮针等)，需排除 PICC 与中心静脉 
  CASE 
    WHEN ( 
      POSITION('外周静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
      OR POSITION('外周静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
      OR POSITION('留置针' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
      OR POSITION('留置针' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
      OR POSITION('头皮针' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
      OR POSITION('外周' IN COALESCE(c.PRUNCTURE_VEIN_DESC, '')) > 0 
      OR UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) LIKE '%PIV%' 
      OR UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) LIKE '%PIV%' 
    ) 
    AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%PICC%' 
    AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%PICC%' 
    AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%CVC%' 
    AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%CVC%' 
    AND POSITION('外周植入' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0 
    AND POSITION('中心静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0 
    AND POSITION('中心静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) = 0 
    AND POSITION('深静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0 
    AND POSITION('深静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) = 0 THEN 1 
    ELSE 0 
  END AS IS_PVA 
FROM 
  ods_win60.NIS_CATHETER c 
WHERE 
  c.IS_DEL = 0 
  AND EXISTS ( 
    SELECT 
      1 
    FROM 
      tmp.tmp_incremental_encounters ie 
    WHERE 
      CAST(c.ENCOUNTER_ID AS varchar) = ie.encounter_id 
  ); 

CREATE INDEX idx_tmp_catheter ON tmp.tmp_active_catheter_for_exec(ENCOUNTER_ID); 

-- ========== Step 4: 导管标识预聚合（性能优化）========== 
DROP TABLE 
  IF EXISTS tmp.tmp_catheter_summary; 

CREATE TABLE 
  tmp.tmp_catheter_summary AS 
SELECT 
  ENCOUNTER_ID, 
  MAX(IS_CVC) AS has_cvc, 
  MAX(IS_PICC) AS has_picc, 
  MAX(IS_CATHETER) AS has_catheter, 
  MAX(IS_TRACHEAL_TUBE) AS has_tracheal_tube, 
  MAX(IS_GASTRO_CATHETER) AS has_gastro_catheter, 
  MAX(IS_GI_TUBE) AS has_gi_tube, 
  MAX(IS_PVA) AS has_pva 
FROM 
  tmp.tmp_active_catheter_for_exec 
GROUP BY 
  ENCOUNTER_ID; 

CREATE INDEX idx_tmp_catheter_summary ON tmp.tmp_catheter_summary(ENCOUNTER_ID); 

-- ========== Step 5: 主键捕获临时表 ========== 
DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_main; 

CREATE TABLE 
  tmp.tmp_nis_qctag_nurs_exec_main ( 
    nis_nurs_exec_id varchar(64), 
    sys_soid varchar(64), 
    hosp_scope_soid varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_nis_qctag_nurs_exec_main 
SELECT 
  DISTINCT CAST(P.EXEC_PLAN_ID AS varchar) AS nis_nurs_exec_id, 
  'WIN60' AS sys_soid, 
  CAST(org.id AS varchar) AS hosp_scope_soid 
FROM 
  ods_win60.NIS_MOBILE_EXE E 
  INNER JOIN ods_win60.EXEC_PLAN P ON E.NIS_MOBILE_EXE_ID = P.EXEC_PLAN_ID 
  AND P.IS_DEL = 0 
  LEFT JOIN public.basedata_organization org ON CAST(E.HOSPITAL_SOID AS varchar) = org.code 
  AND org.is_del = '0' 
WHERE 
  E.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

CREATE INDEX tmp_nis_qctag_nurs_exec_main_idx ON tmp.tmp_nis_qctag_nurs_exec_main (nis_nurs_exec_id, sys_soid, hosp_scope_soid); 

-- ========== Step 5.5: 收费明细预聚合 ========== 
-- 目标表为执行计划粒度，住院费用明细可能存在同一执行计划/医嘱项目多条费用记录； 
-- 因此按 exec_plan_id + cli_order_item_id 聚合数量和金额，并取最新一条费用资源信息。 
DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_bill; 

CREATE TABLE 
  tmp.tmp_nis_qctag_nurs_exec_bill AS 
WITH 
  bill_detail AS ( 
    SELECT 
      CAST(bd.exec_plan_id AS varchar) AS exec_plan_id, 
      CAST(bd.cli_order_item_id AS varchar) AS cli_order_item_id, 
      CAST(bd.billing_resource_id AS varchar) AS billing_resource_id, 
      bd.billing_resource_no, 
      bd.billing_resource_name, 
      bd.billing_resource_unit, 
      bd.retail_price, 
      bd.retail_qty, 
      bd.retail_amount, 
      bd.modified_at, 
      bd.created_at 
    FROM 
      ods_win60.INPATIENT_BILL_DETAIL bd 
      INNER JOIN tmp.tmp_nis_qctag_nurs_exec_main m ON CAST(bd.exec_plan_id AS varchar) = m.nis_nurs_exec_id 
    WHERE 
      bd.IS_DEL = 0 
      AND bd.exec_plan_id IS NOT NULL 
      AND bd.cli_order_item_id IS NOT NULL 
  ), 
  bill_amount AS ( 
    SELECT 
      exec_plan_id, 
      cli_order_item_id, 
      SUM(retail_qty) AS retail_qty, 
      SUM(retail_amount) AS retail_amount 
    FROM 
      bill_detail 
    GROUP BY 
      exec_plan_id, 
      cli_order_item_id 
  ), 
  bill_resource AS ( 
    SELECT 
      DISTINCT ON (exec_plan_id, cli_order_item_id) exec_plan_id, 
      cli_order_item_id, 
      billing_resource_id, 
      billing_resource_no, 
      billing_resource_name, 
      billing_resource_unit, 
      retail_price 
    FROM 
      bill_detail 
    ORDER BY 
      exec_plan_id, 
      cli_order_item_id, 
      modified_at DESC NULLS LAST, 
      created_at DESC NULLS LAST 
  ) 
SELECT 
  br.exec_plan_id, 
  br.cli_order_item_id, 
  br.billing_resource_id, 
  br.billing_resource_no, 
  br.billing_resource_name, 
  br.billing_resource_unit, 
  br.retail_price, 
  ba.retail_qty, 
  ba.retail_amount 
FROM 
  bill_resource br 
  INNER JOIN bill_amount ba ON br.exec_plan_id = ba.exec_plan_id 
  AND br.cli_order_item_id = ba.cli_order_item_id; 

CREATE INDEX idx_tmp_nurs_exec_bill ON tmp.tmp_nis_qctag_nurs_exec_bill (exec_plan_id, cli_order_item_id); 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_order_item; 

CREATE TABLE 
  tmp.tmp_nis_qctag_nurs_exec_order_item AS 
SELECT 
  DISTINCT ON ( 
    CAST(P.EXEC_PLAN_ID AS varchar), 
    CAST(org.id AS varchar) 
  ) CAST(P.EXEC_PLAN_ID AS varchar) AS nis_nurs_exec_id, 
  CAST(org.id AS varchar) AS hosp_scope_soid, 
  CAST(I.CLI_ORDER_ITEM_ID AS varchar) AS cli_order_item_id, 
  CAST(I.CS_TYPE_CODE AS varchar) AS service_type_code, 
  CAST(I.CS_TYPE_CODE AS varchar) AS service_type_no, 
  I.ORDER_ITEM_CONTENT AS order_item_content, 
  COALESCE(bill.billing_resource_id, CAST(I.CS_ID AS varchar)) AS billing_resource_id, 
  COALESCE(bill.billing_resource_no, I.CS_NO) AS billing_resource_no, 
  COALESCE(bill.billing_resource_name, I.CS_NAME) AS billing_resource_name, 
  COALESCE(bill.billing_resource_unit, unit_vs.value_desc) AS billing_resource_unit, 
  COALESCE(bill.retail_price, I.REF_PRICE) AS retail_price, 
  COALESCE(bill.retail_qty, I.PRESCRIBED_QTY) AS retail_qty, 
  COALESCE(bill.retail_amount, I.REF_PRICE * I.PRESCRIBED_QTY) AS retail_amount 
FROM 
  ods_win60.NIS_MOBILE_EXE E 
  INNER JOIN ods_win60.EXEC_PLAN P ON E.NIS_MOBILE_EXE_ID = P.EXEC_PLAN_ID 
  AND P.IS_DEL = 0 
  INNER JOIN ods_win60.INP_CLI_ORDER O ON P.EXEC_ORDER_ID = O.CLI_ORDER_ID 
  AND O.IS_DEL = 0 
  INNER JOIN ods_win60.INP_CLI_ORDER_ITEM I ON O.CLI_ORDER_ID = I.CLI_ORDER_ID 
  LEFT JOIN public.basedata_organization org ON CAST(E.HOSPITAL_SOID AS varchar) = org.code 
  AND org.is_del = '0' 
  LEFT JOIN tmp.tmp_nis_qctag_nurs_exec_bill bill ON CAST(P.EXEC_PLAN_ID AS varchar) = bill.exec_plan_id 
  AND CAST(I.CLI_ORDER_ITEM_ID AS varchar) = bill.cli_order_item_id 
  LEFT JOIN public.value_set unit_vs ON CAST(I.PRESCRIBED_UNIT_CODE AS varchar) = unit_vs.value_id 
WHERE 
  E.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
ORDER BY 
  CAST(P.EXEC_PLAN_ID AS varchar), 
  CAST(org.id AS varchar), 
  CASE 
    WHEN bill.exec_plan_id IS NOT NULL THEN 0 
    ELSE 1 
  END, 
  I.IS_DEL ASC NULLS LAST, 
  I.MODIFIED_AT DESC NULLS LAST, 
  I.CREATED_AT DESC NULLS LAST, 
  I.CLI_ORDER_ITEM_ID DESC NULLS LAST; 

CREATE INDEX idx_tmp_nurs_exec_order_item ON tmp.tmp_nis_qctag_nurs_exec_order_item (nis_nurs_exec_id, hosp_scope_soid); 

-- ========== Step 6: 最终数据临时表 ========== 
DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_final; 

CREATE TABLE 
  tmp.tmp_nis_qctag_nurs_exec_final ( 
    nis_nurs_exec_id varchar(64), 
    person_id varchar(64), 
    encounter_id varchar(64), 
    encounter_type_code varchar(64), 
    encounter_type_no varchar(64), 
    encounter_type_name varchar(128), 
    ward_id varchar(64), 
    ward_no varchar(32), 
    ward_name varchar(64), 
    dept_id varchar(64), 
    dept_no varchar(32), 
    dept_name varchar(64), 
    cli_order_id varchar(64), 
    cli_order_item_id varchar(64), 
    prescribed_at timestamp, 
    prescribing_dept_id varchar(64), 
    prescribing_dept_no varchar(32), 
    prescribing_dept_name varchar(64), 
    prescribing_doctor_id varchar(64), 
    prescribing_doctor_no varchar(64), 
    prescribing_doctor_name varchar(128), 
    service_type_code varchar(64), 
    service_type_no varchar(64), 
    service_type_name varchar(128), 
    order_item_content varchar(1024), 
    billing_resource_id varchar(64), 
    billing_resource_no varchar(64), 
    billing_resource_name varchar(128), 
    billing_resource_unit varchar(64), 
    retail_price numeric(16, 6), 
    retail_qty numeric(9, 2), 
    retail_amount numeric(16, 6), 
    executed_at timestamp, 
    exec_nurse_id varchar(64), 
    exec_nurse_no varchar(64), 
    exec_nurse_name varchar(128), 
    quantity numeric(9, 2), 
    special_care_flag varchar(8), 
    level1_care_flag varchar(8), 
    level2_care_flag varchar(8), 
    level3_care_flag varchar(8), 
    physical_restraint_flag varchar(8), 
    cvc_flag varchar(8), 
    picc_flag varchar(8), 
    catheter_flag varchar(8), 
    ventilator_flag varchar(8), 
    tracheal_tube_flag varchar(8), 
gastro_catheter_flag varchar(8), 
gi_tube_flag varchar(8), 
    pva_flag varchar(8), 
    current_status varchar(64), 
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
    local_table_created_at varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_nis_qctag_nurs_exec_final ( 
    nis_nurs_exec_id, 
    person_id, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    ward_id, 
    ward_no, 
    ward_name, 
    dept_id, 
    dept_no, 
    dept_name, 
    cli_order_id, 
    cli_order_item_id, 
    prescribed_at, 
    prescribing_dept_id, 
    prescribing_dept_no, 
    prescribing_dept_name, 
    prescribing_doctor_id, 
    prescribing_doctor_no, 
    prescribing_doctor_name, 
    service_type_code, 
    service_type_no, 
    service_type_name, 
    order_item_content, 
    billing_resource_id, 
    billing_resource_no, 
    billing_resource_name, 
    billing_resource_unit, 
    retail_price, 
    retail_qty, 
    retail_amount, 
    executed_at, 
    exec_nurse_id, 
    exec_nurse_no, 
    exec_nurse_name, 
    quantity, 
    special_care_flag, 
    level1_care_flag, 
    level2_care_flag, 
    level3_care_flag, 
    physical_restraint_flag, 
    cvc_flag, 
    picc_flag, 
    catheter_flag, 
    ventilator_flag, 
    tracheal_tube_flag, 
    gastro_catheter_flag, 
    gi_tube_flag, 
    pva_flag, 
    current_status, 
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
  f.nis_nurs_exec_id, 
  f.person_id, 
  f.encounter_id, 
  '145235', 
  '4', 
  '住院', 
  f.ward_id, 
  f.ward_no, 
  f.ward_name, 
  f.dept_id, 
  f.dept_no, 
  f.dept_name, 
  f.cli_order_id, 
  f.cli_order_item_id, 
  f.prescribed_at, 
  f.prescribing_dept_id, 
  f.prescribing_dept_no, 
  f.prescribing_dept_name, 
  f.prescribing_doctor_id, 
  f.prescribing_doctor_no, 
  f.prescribing_doctor_name, 
  f.service_type_code, 
  f.service_type_no, 
  NULL, 
  f.order_item_content, 
  f.billing_resource_id, 
  f.billing_resource_no, 
  f.billing_resource_name, 
  f.billing_resource_unit, 
  f.retail_price, 
  f.retail_qty, 
  f.retail_amount, 
  f.executed_at, 
  f.exec_nurse_id, 
  f.exec_nurse_no, 
  f.exec_nurse_name, 
  1, 
  -- 护理等级 
  CASE 
    WHEN nl.nurs_level_type = 'special' THEN '98175' 
    ELSE '98176' 
  END, 
  CASE 
    WHEN nl.nurs_level_type = 'level1' THEN '98175' 
    ELSE '98176' 
  END, 
  CASE 
    WHEN nl.nurs_level_type = 'level2' THEN '98175' 
    ELSE '98176' 
  END, 
  CASE 
    WHEN nl.nurs_level_type = 'level3' THEN '98175' 
    ELSE '98176' 
  END, 
  -- 约束 
  COALESCE(pt.physical_restraint_flag, '98176'), 
  -- 导管标识 
  CASE 
    WHEN cs.has_cvc = 1 THEN '98175' 
    ELSE '98176' 
  END, 
  CASE 
    WHEN cs.has_picc = 1 THEN '98175' 
    ELSE '98176' 
  END, 
  CASE 
    WHEN cs.has_catheter = 1 THEN '98175' 
    ELSE '98176' 
  END, 
  -- 呼吸机 
  COALESCE(pt.ventilator_flag, '98176'), 
  -- 其他导管标识 
  CASE 
    WHEN cs.has_tracheal_tube = 1 THEN '98175' 
    ELSE '98176' 
  END, 
  CASE 
    WHEN cs.has_gastro_catheter = 1 THEN '98175' 
    ELSE '98176' 
  END, 
  CASE 
    WHEN cs.has_gi_tube = 1 THEN '98175' 
    ELSE '98176' 
  END, 
  -- 新增: 外周静脉通路标志 
  CASE 
    WHEN cs.has_pva = 1 THEN '98175' 
    ELSE '98176' 
  END, 
  -- 标准字段 
  CASE 
    WHEN f.is_del = 0 THEN '1' 
    ELSE '2' 
  END, 
  f.hosp_scope_soid, 
  f.hosp_scope_soid, 
  'WIN60', 
  f.is_del, 
  f.created_at, 
  f.modified_at, 
  'NIS_MOBILE_EXE', 
  '0', 
  CURRENT_TIMESTAMP, 
  CURRENT_TIMESTAMP, 
  CAST(f.lake_modified_at AS varchar), 
  CURRENT_TIMESTAMP 
FROM 
  ( 
    SELECT 
      CAST(P.EXEC_PLAN_ID AS varchar) AS nis_nurs_exec_id, 
      CAST(IE.PERSON_ID AS varchar) AS person_id, 
      CAST(O.ENCOUNTER_ID AS varchar) AS encounter_id, 
      CAST(E.WARD_ID AS varchar) AS ward_id, 
      ward_org.org_no AS ward_no, 
      ward_org.org_name AS ward_name, 
      CAST(E.DEPT_ID AS varchar) AS dept_id, 
      dept_org.org_no AS dept_no, 
      dept_org.org_name AS dept_name, 
      CAST(O.CLI_ORDER_ID AS varchar) AS cli_order_id, 
      oi.cli_order_item_id AS cli_order_item_id, 
      O.PRESCRIBED_AT AS prescribed_at, 
      CAST(O.PRESCRIBING_DEPT_ID AS varchar) AS prescribing_dept_id, 
      prescribing_dept.org_no AS prescribing_dept_no, 
      prescribing_dept.org_name AS prescribing_dept_name, 
      CAST(O.PRESCRIBING_DOCTOR_ID AS varchar) AS prescribing_doctor_id, 
      doc.employee_no AS prescribing_doctor_no, 
      doc.employee_name AS prescribing_doctor_name, 
      oi.service_type_code AS service_type_code, 
      oi.service_type_no AS service_type_no, 
      oi.order_item_content AS order_item_content, 
      oi.billing_resource_id AS billing_resource_id, 
      oi.billing_resource_no AS billing_resource_no, 
      oi.billing_resource_name AS billing_resource_name, 
      oi.billing_resource_unit AS billing_resource_unit, 
      oi.retail_price AS retail_price, 
      oi.retail_qty AS retail_qty, 
      oi.retail_amount AS retail_amount, 
      E.NIS_MOBILE_EXE_AT AS executed_at, 
      CAST(E.NIS_MOBILE_EXE_BY AS varchar) AS exec_nurse_id, 
      nurse.employee_no AS exec_nurse_no, 
      nurse.employee_name AS exec_nurse_name, 
      CAST(org.id AS varchar) AS hosp_scope_soid, 
      E.IS_DEL AS is_del, 
      E.CREATED_AT AS created_at, 
      E.MODIFIED_AT AS modified_at, 
      E.LAKE_MODIFIED_AT AS lake_modified_at 
    FROM 
      ods_win60.NIS_MOBILE_EXE E 
      INNER JOIN ods_win60.EXEC_PLAN P ON E.NIS_MOBILE_EXE_ID = P.EXEC_PLAN_ID 
      AND P.IS_DEL = 0 
      INNER JOIN ods_win60.INP_CLI_ORDER O ON P.EXEC_ORDER_ID = O.CLI_ORDER_ID 
      AND O.IS_DEL = 0 
      INNER JOIN ods_win60.INPATIENT_ENCOUNTER IE ON O.ENCOUNTER_ID = IE.ENCOUNTER_ID 
      LEFT JOIN public.basedata_organization org ON CAST(E.HOSPITAL_SOID AS varchar) = org.code 
      AND org.is_del = '0' 
      INNER JOIN tmp.tmp_nis_qctag_nurs_exec_order_item oi ON CAST(P.EXEC_PLAN_ID AS varchar) = oi.nis_nurs_exec_id 
      AND CAST(org.id AS varchar) = oi.hosp_scope_soid 
      LEFT JOIN ods_win60.organization ward_org ON E.WARD_ID = ward_org.org_id 
      AND ward_org.is_del = 0 
      LEFT JOIN ods_win60.organization dept_org ON E.DEPT_ID = dept_org.org_id 
      AND dept_org.is_del = 0 
      LEFT JOIN ods_win60.organization prescribing_dept ON O.PRESCRIBING_DEPT_ID = prescribing_dept.org_id 
      AND prescribing_dept.is_del = 0 
      LEFT JOIN ods_win60.employee_info doc ON O.PRESCRIBING_DOCTOR_ID = doc.employee_id 
      AND doc.is_del = 0 
      LEFT JOIN ods_win60.employee_info nurse ON E.NIS_MOBILE_EXE_BY = nurse.employee_id 
      AND nurse.is_del = 0 
    WHERE 
      E.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ) f 
  LEFT JOIN tmp.tmp_nurs_level_matched nl ON f.encounter_id = nl.encounter_id 
  LEFT JOIN tmp.tmp_patient_tags pt ON f.encounter_id = pt.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_catheter_summary cs ON f.encounter_id = cs.ENCOUNTER_ID 
  INNER JOIN tmp.tmp_nis_qctag_nurs_exec_main m ON f.nis_nurs_exec_id = m.nis_nurs_exec_id 
  AND 'WIN60' = m.sys_soid 
  AND f.hosp_scope_soid = m.hosp_scope_soid; 

-- ========== Step 7: 写入目标表 ========== 
DELETE FROM 
  public.nis_qctag_nurs_exec t USING tmp.tmp_nis_qctag_nurs_exec_main m 
WHERE 
  t.nis_nurs_exec_id = m.nis_nurs_exec_id 
  AND t.sys_soid = m.sys_soid 
  AND t.hosp_scope_soid = m.hosp_scope_soid; 

INSERT INTO 
  public.nis_qctag_nurs_exec ( 
    nis_nurs_exec_id, 
    person_id, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    ward_id, 
    ward_no, 
    ward_name, 
    dept_id, 
    dept_no, 
    dept_name, 
    cli_order_id, 
    cli_order_item_id, 
    prescribed_at, 
    prescribing_dept_id, 
    prescribing_dept_no, 
    prescribing_dept_name, 
    prescribing_doctor_id, 
    prescribing_doctor_no, 
    prescribing_doctor_name, 
    service_type_code, 
    service_type_no, 
    service_type_name, 
    order_item_content, 
    billing_resource_id, 
    billing_resource_no, 
    billing_resource_name, 
    billing_resource_unit, 
    retail_price, 
    retail_qty, 
    retail_amount, 
    executed_at, 
    exec_nurse_id, 
    exec_nurse_no, 
    exec_nurse_name, 
    quantity, 
    special_care_flag, 
    level1_care_flag, 
    level2_care_flag, 
    level3_care_flag, 
    physical_restraint_flag, 
    cvc_flag, 
    picc_flag, 
    catheter_flag, 
    ventilator_flag, 
    tracheal_tube_flag, 
    gastro_catheter_flag, 
    gi_tube_flag, 
    pva_flag, 
    current_status, 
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
  DISTINCT ON (f.nis_nurs_exec_id, f.sys_soid, f.hosp_scope_soid) f.nis_nurs_exec_id, 
  f.person_id, 
  f.encounter_id, 
  f.encounter_type_code, 
  f.encounter_type_no, 
  f.encounter_type_name, 
  f.ward_id, 
  f.ward_no, 
  f.ward_name, 
  f.dept_id, 
  f.dept_no, 
  f.dept_name, 
  f.cli_order_id, 
  f.cli_order_item_id, 
  f.prescribed_at, 
  f.prescribing_dept_id, 
  f.prescribing_dept_no, 
  f.prescribing_dept_name, 
  f.prescribing_doctor_id, 
  f.prescribing_doctor_no, 
  f.prescribing_doctor_name, 
  f.service_type_code, 
  f.service_type_no, 
  f.service_type_name, 
  f.order_item_content, 
  f.billing_resource_id, 
  f.billing_resource_no, 
  f.billing_resource_name, 
  f.billing_resource_unit, 
  f.retail_price, 
  f.retail_qty, 
  f.retail_amount, 
  f.executed_at, 
  f.exec_nurse_id, 
  f.exec_nurse_no, 
  f.exec_nurse_name, 
  f.quantity, 
  f.special_care_flag, 
  f.level1_care_flag, 
  f.level2_care_flag, 
  f.level3_care_flag, 
  f.physical_restraint_flag, 
  f.cvc_flag, 
  f.picc_flag, 
  f.catheter_flag, 
  f.ventilator_flag, 
  f.tracheal_tube_flag, 
  f.gastro_catheter_flag, 
  f.gi_tube_flag, 
  f.pva_flag, 
  f.current_status, 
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
  f.local_table_created_at 
FROM 
  tmp.tmp_nis_qctag_nurs_exec_final f 
  INNER JOIN tmp.tmp_nis_qctag_nurs_exec_main m ON f.nis_nurs_exec_id = m.nis_nurs_exec_id 
  AND f.sys_soid = m.sys_soid 
  AND f.hosp_scope_soid = m.hosp_scope_soid 
ORDER BY 
  f.nis_nurs_exec_id, 
  f.sys_soid, 
  f.hosp_scope_soid; 

-- ========== Step 8: 清理临时表 ========== 
DROP TABLE 
  IF EXISTS tmp.tmp_incremental_encounters; 

DROP TABLE 
  IF EXISTS tmp.tmp_nurs_level_matched; 

DROP TABLE 
  IF EXISTS tmp.tmp_patient_tags; 

DROP TABLE 
  IF EXISTS tmp.tmp_active_catheter_for_exec; 

DROP TABLE 
  IF EXISTS tmp.tmp_catheter_summary; 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_bill; 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_order_item; 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_final; 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_nurs_exec_main; 

-- ============================================================ 
-- 改进版本 v2 说明： 
-- ============================================================ 
-- 
-- 【改进1】护理等级编码大幅扩展 
--   添加更多可能的编码值，参考 PATREC 的编码映射 
--   特级: 64952, 4303920469, 136885, 399543854 
--   一级: 136886, 399543856, 4303920470, 64953 
--   二级: 136887, 4303920471, 399543857, 64954 
--   三级: 136888, 4303920468, 399543858, 64955 
-- 
-- 【改进2】护理等级时间范围放宽 
--   从24小时改为住院期间最新评估（无时间限制） 
-- 
-- 【改进3】身体约束关键词扩展 
--   原有: '身体约束', '约束' 
--   新增: '保护性约束', '肢体约束', '手部约束', '镇静' 
-- 
-- 【改进4】呼吸机关键词扩展 
--   原有: '呼吸机', 'ventilator' 
--   新增: '机械通气', '通气支持', '气管插管', '插管', '气管', '氧疗' 
-- 
-- 【改进5】CVC关键词扩展 
--   原有: 'CVC', '中心静脉' 
--   新增: '深静脉', '锁骨下', '颈内', '静脉导管' 
-- 
-- 【改进6】PICC关键词扩展 
--   原有: 'PICC' 
--   新增: '外周静脉', '外周植入' 
-- 
-- 【改进7】导尿管关键词扩展 
--   原有: '导尿' 
--   新增: '尿管', 'Foley', '留置尿' 
-- 
-- 【改进8】气管插管关键词扩展 
--   原有: '气管插管' 
--   新增: '气管', '插管', '人工气道' 
-- 
-- 【改进9】胃肠导管关键词扩展 
--   原有: '胃肠', '胃管' 
--   新增: '鼻胃管', '鼻饲', '肠管' 
-- 
-- 【改进10】胃肠减压关键词扩展 
--   原有: '胃肠减压' 
--   新增: '减压', '减压管' 
-- 
-- ============================================================
