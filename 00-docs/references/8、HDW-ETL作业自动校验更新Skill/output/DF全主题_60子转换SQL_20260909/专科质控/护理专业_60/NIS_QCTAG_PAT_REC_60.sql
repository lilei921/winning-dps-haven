-- ============================================================    
-- 护理专项_患者护理评估记录(NIS_QCTAG_PAT_REC) 数据获取SQL    
-- 源表: ods_win60.NIS_INSPECTION, ods_win60.NIS_CATHETER, ods_win60.NST_RECORD, ods_win60.NST_ENCOUNTER, ods_win60.INPATIENT_ENCOUNTER, ods_win60.EMPLOYEE_INFO    
-- 目标表: NIS_QCTAG_PAT_REC    
-- 增量抽取方式: 基于 lake_modified_at    
-- 生成日期: 2026-06-02    
-- ============================================================    
-- 需求 PL_60805_V24_20240102（需求号：238365）本次新增字段(4个)：    
--   AGE_LE6M_FLAG          年龄小于等于6月标志      <- ods_win60.NST_ENCOUNTER.BIRTH_AT 与入院时间之差 <= 6 个月    
--   ADM_BREAST_FEED_FLAG   入院时母乳喂养标志       <- ods_win60.NST_ENCOUNTER.DIET_DESC（就诊内最早一条记录）关键词'母乳'    
--   HOSP_BREAST_FEED_FLAG  住院期间持续母乳喂养标志 <- ods_win60.NST_ENCOUNTER.DIET_DESC（就诊内最晚一条记录）关键词'母乳'    
--   PVA_FLAG               外周静脉通路标志         <- ods_win60.NIS_CATHETER 外周静脉/留置针类导管且当日在管    
-- 本次顺带修正:    
--   NEWBORN_FLAG 原实现硬编码 '0'（既不符合 98175/98176 值域也丢失了真实语义），    
--                改为取 ods_win60.NST_ENCOUNTER.NEWBORN_FLAG 并按值域转换。    
-- 口径说明:    
--   1) 母乳喂养系统无专用源表（NSQI_BIZ_PATIENT_BREAST_FEEDING 未落 ODS），    
--      现依据饮食医嘱描述 DIET_DESC 关键词判定，属临时口径，待业务补表后替换。    
--   2) 月龄按"入院日期 - 出生日期 <= 6 个月"计算，出生日期缺失时置 NULL 而非 '98176'，避免假阴性。    
--   3) 外周静脉通路需排除 PICC / CVC（中心静脉），仅统计外周置管。    
-- ============================================================    
-- Step 1: 创建临时表存储导管数据，预先计算活跃导管及类型判断    
DROP TABLE 
  IF EXISTS tmp.tmp_active_catheter; 

CREATE TABLE 
  tmp.tmp_active_catheter AS 
SELECT 
  c.ENCOUNTER_ID, 
  c.INTUBATED_AT, 
  c.EXTUBATED_AT, 
  c.lake_modified_at, 
  c.NIS_CATHETER_NAME AS CATHETER_NAME_N, 
  c.CATHETER_TYPE_DESC AS CATHETER_TYPE_DESC_N, 
  c.PRUNCTURE_VEIN_DESC AS PRUNCTURE_VEIN_DESC_N, 
  CASE 
    WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%CVC%' 
    OR POSITION('中心静脉' IN c.NIS_CATHETER_NAME) > 0 
    OR POSITION('中心静脉' IN c.CATHETER_TYPE_DESC) > 0 THEN 1 
    ELSE 0 
  END AS IS_CVC, 
  CASE 
    WHEN UPPER(c.NIS_CATHETER_NAME) LIKE '%PICC%' 
    OR UPPER(c.CATHETER_TYPE_DESC) LIKE '%PICC%' THEN 1 
    ELSE 0 
  END AS IS_PICC, 
  CASE 
    WHEN POSITION('导尿' IN c.NIS_CATHETER_NAME) > 0 
    OR POSITION('导尿' IN c.CATHETER_TYPE_DESC) > 0 THEN 1 
    ELSE 0 
  END AS IS_CATHETER, 
  CASE 
    WHEN POSITION('气管插管' IN c.NIS_CATHETER_NAME) > 0 
    OR POSITION('气管插管' IN c.CATHETER_TYPE_DESC) > 0 THEN 1 
    ELSE 0 
  END AS IS_TRACHEAL_TUBE, 
  CASE 
    WHEN POSITION('胃肠' IN c.NIS_CATHETER_NAME) > 0 
    OR POSITION('胃肠' IN c.CATHETER_TYPE_DESC) > 0 
    OR POSITION('胃管' IN c.NIS_CATHETER_NAME) > 0 
    OR POSITION('胃管' IN c.CATHETER_TYPE_DESC) > 0 THEN 1 
    ELSE 0 
  END AS IS_GASTRO_CATHETER, 
  CASE 
    WHEN POSITION('胃肠减压' IN c.NIS_CATHETER_NAME) > 0 
    OR POSITION('胃肠减压' IN c.CATHETER_TYPE_DESC) > 0 THEN 1 
    ELSE 0 
  END AS IS_GI_TUBE, 
  -- 新增: 外周静脉通路判定(外周静脉留置针/外周静脉导管/头皮针等)，需排除 PICC 与中心静脉 
  CASE 
    WHEN ( 
      POSITION('外周静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
      OR POSITION('外周静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
      OR POSITION('留置针' IN COALESCE(c.NIS_CATHETER_NAME, '')) > 0 
      OR POSITION('留置针' IN COALESCE(c.CATHETER_TYPE_DESC, '')) > 0 
      OR POSITION('外周' IN COALESCE(c.PRUNCTURE_VEIN_DESC, '')) > 0 
      OR UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) LIKE '%PIV%' 
      OR UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) LIKE '%PIV%' 
    ) 
    AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%PICC%' 
    AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%PICC%' 
    AND UPPER(COALESCE(c.NIS_CATHETER_NAME, '')) NOT LIKE '%CVC%' 
    AND UPPER(COALESCE(c.CATHETER_TYPE_DESC, '')) NOT LIKE '%CVC%' 
    AND POSITION('中心静脉' IN COALESCE(c.NIS_CATHETER_NAME, '')) = 0 
    AND POSITION('中心静脉' IN COALESCE(c.CATHETER_TYPE_DESC, '')) = 0 THEN 1 
    ELSE 0 
  END AS IS_PVA 
FROM 
  ods_win60.NIS_CATHETER c 
WHERE 
  c.IS_DEL = 0; 

-- Step 2: 创建临时表存储最新护理评估记录    
DROP TABLE 
  IF EXISTS tmp.tmp_latest_inspection; 

CREATE TABLE 
  tmp.tmp_latest_inspection AS 
SELECT 
  i.ENCOUNTER_ID, 
  i.NURS_LV_CODE, 
  i.NIS_INSPECTION_ID, 
  i.INSPECTED_AT, 
  i.lake_modified_at 
FROM 
  ( 
    SELECT 
      i.*, 
      ROW_NUMBER() OVER ( 
        PARTITION BY 
          i.ENCOUNTER_ID 
        ORDER BY 
          i.INSPECTED_AT DESC, 
          i.NIS_INSPECTION_ID DESC 
      ) AS rn 
    FROM 
      ods_win60.NIS_INSPECTION i 
    WHERE 
      i.IS_DEL = 0 
  ) i 
WHERE 
  i.rn = 1; 

-- Step 2.1: 创建临时表存储就诊级母乳喂养判定（新增）    
-- 口径: 入院时母乳喂养取该就诊最早一条护理记录的饮食医嘱描述；    
--       住院期间持续母乳喂养取该就诊最晚一条护理记录的饮食医嘱描述。    
--       饮食描述整体为空时置 NULL（未采集），不误判为'否'。    
DROP TABLE 
  IF EXISTS tmp.tmp_breast_feed; 

CREATE TABLE 
  tmp.tmp_breast_feed AS 
SELECT 
  d.ENCOUNTER_ID, 
  CASE 
    WHEN d.FIRST_DIET_DESC IS NULL 
    OR BTRIM(d.FIRST_DIET_DESC) = '' THEN NULL 
    WHEN POSITION('母乳' IN d.FIRST_DIET_DESC) > 0 THEN '98175' 
    ELSE '98176' 
  END AS ADM_BREAST_FEED_FLAG, 
  CASE 
    WHEN d.LAST_DIET_DESC IS NULL 
    OR BTRIM(d.LAST_DIET_DESC) = '' THEN NULL 
    WHEN POSITION('母乳' IN d.LAST_DIET_DESC) > 0 THEN '98175' 
    ELSE '98176' 
  END AS HOSP_BREAST_FEED_FLAG, 
  d.max_lake_modified_at AS lake_modified_at 
FROM 
  ( 
    SELECT 
      ne.ENCOUNTER_ID, 
      MIN(r.NST_RECORD_DAY) AS FIRST_DAY, 
      MAX(r.NST_RECORD_DAY) AS LAST_DAY, 
      (ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY ASC, ne.NST_ENCOUNTER_ID ASC)) [1] AS FIRST_DIET_DESC, 
      (ARRAY_AGG(ne.DIET_DESC ORDER BY r.NST_RECORD_DAY DESC, ne.NST_ENCOUNTER_ID DESC)) [1] AS LAST_DIET_DESC, 
      MAX(ne.lake_modified_at) AS max_lake_modified_at 
    FROM 
      ods_win60.NST_ENCOUNTER ne 
      JOIN ods_win60.NST_RECORD r ON r.NST_RECORD_ID = ne.NST_RECORD_ID 
      AND r.IS_DEL = 0 
    WHERE 
      ne.IS_DEL = 0 
      AND ne.ENCOUNTER_ID IS NOT NULL 
    GROUP BY 
      ne.ENCOUNTER_ID 
  ) d; 

-- Step 3: 创建主数据临时表，关联所有基础信息并预计算各类标志    
DROP TABLE 
  IF EXISTS tmp.tmp_base_data; 

CREATE TABLE 
  tmp.tmp_base_data AS 
SELECT 
  r.NST_RECORD_DAY, 
  r.NST_SHIFT_TYPE_CODE, 
  r.lake_modified_at AS r_lake_modified_at, 
  r.NST_SHIFT_ITEM_NAME AS NST_SHIFT_ITEM_NAME_N, 
  ne.ENCOUNTER_ID, 
  ne.ADMITTED_AT AS NE_ADMITTED_AT, 
  ne.ADMITTED_TO_WARD_AT AS NE_ADMITTED_TO_WARD_AT, 
  ne.DISCHARGED_FROM_WARD_AT AS NE_DISCHARGED_FROM_WARD_AT, 
  ne.DISCHARGED_FROM_HOSPITAL_AT AS NE_DISCHARGED_FROM_HOSPITAL_AT, 
  ne.CURRENT_WARD_ID AS NE_CURRENT_WARD_ID, 
  ne.CURRENT_WARD_NAME AS NE_CURRENT_WARD_NAME_N, 
  ne.CURRENT_DEPT_ID AS NE_CURRENT_DEPT_ID, 
  ne.CURRENT_DEPT_NAME AS NE_CURRENT_DEPT_NAME_N, 
  ne.BED_NO AS NE_BED_NO, 
  ne.RESPONSIBLE_NURSE_ID, 
  ne.RESPONSIBLE_NURSE_NAME AS RESPONSIBLE_NURSE_NAME_N, 
  SUBSTR(ne.NST_ENCOUNTER_TAGS, 1, 2000) AS NST_ENCOUNTER_TAGS_N, 
  SUBSTR(ne.NST_ENCOUNTER_CONTENT, 1, 2000) AS NST_ENCOUNTER_CONTENT_N, 
  ne.lake_modified_at AS ne_lake_modified_at, 
  ie.PERSON_ID, 
  ie.ENCOUNTER_TYPE_CODE, 
  ie.ADMITTED_AT AS IE_ADMITTED_AT, 
  ie.ADMITTED_TO_WARD_AT AS IE_ADMITTED_TO_WARD_AT, 
  ie.DISCHARGED_FROM_WARD_AT AS IE_DISCHARGED_FROM_WARD_AT, 
  ie.DISCHARGED_FROM_HOSPITAL_AT AS IE_DISCHARGED_FROM_HOSPITAL_AT, 
  ie.CURRENT_WARD_ID AS IE_CURRENT_WARD_ID, 
  ie.CURRENT_WARD_NO, 
  ie.CURRENT_WARD_NAME AS IE_CURRENT_WARD_NAME_N, 
  ie.CURRENT_DEPT_ID AS IE_CURRENT_DEPT_ID, 
  ie.CURRENT_DEPT_NO, 
  ie.CURRENT_DEPT_NAME AS IE_CURRENT_DEPT_NAME_N, 
  ie.INPAT_BED_SERVICE_ID, 
  ie.BED_NO AS IE_BED_NO, 
  ie.lake_modified_at AS ie_lake_modified_at, 
  li.NURS_LV_CODE, 
  li.lake_modified_at AS li_lake_modified_at, 
  emp.EMPLOYEE_NO, 
  emp.EMPLOYEE_NAME AS EMPLOYEE_NAME_N, 
  emp.lake_modified_at AS emp_lake_modified_at, 
  CASE 
    WHEN DATE_TRUNC('day', COALESCE(ne.ADMITTED_AT, ie.ADMITTED_AT)) = DATE_TRUNC('day', r.NST_RECORD_DAY) THEN '98175' 
    ELSE '98176' 
  END AS ADMITTED_FLAG, 
  CASE 
    WHEN DATE_TRUNC( 
      'day', 
      COALESCE(ne.ADMITTED_TO_WARD_AT, ie.ADMITTED_TO_WARD_AT) 
    ) = DATE_TRUNC('day', r.NST_RECORD_DAY) THEN '98175' 
    ELSE '98176' 
  END AS ADMITTED_TO_WARD_FLAG, 
  CASE 
    WHEN DATE_TRUNC( 
      'day', 
      COALESCE( 
        ne.DISCHARGED_FROM_WARD_AT, 
        ne.DISCHARGED_FROM_HOSPITAL_AT, 
        ie.DISCHARGED_FROM_WARD_AT, 
        ie.DISCHARGED_FROM_HOSPITAL_AT 
      ) 
    ) = DATE_TRUNC('day', r.NST_RECORD_DAY) THEN '98175' 
    ELSE '98176' 
  END AS DISCHARGE_FLAG, 
  CASE 
    WHEN POSITION('呼吸机' IN ne.NST_ENCOUNTER_TAGS) > 0 
    OR POSITION('呼吸机' IN ne.NST_ENCOUNTER_CONTENT) > 0 THEN '98175' 
    ELSE '98176' 
  END AS VENTILATOR_FLAG, 
  CASE 
    WHEN POSITION('身体约束' IN ne.NST_ENCOUNTER_TAGS) > 0 
    OR POSITION('身体约束' IN ne.NST_ENCOUNTER_CONTENT) > 0 
    OR POSITION('约束' IN ne.NST_ENCOUNTER_TAGS) > 0 
    OR POSITION('约束' IN ne.NST_ENCOUNTER_CONTENT) > 0 THEN '98175' 
    ELSE '98176' 
  END AS PHYSICAL_RESTRAINT_FLAG, 
  -- 修正: 新生儿标志取源系统真实值并按值域 98175:是 / 98176:否 转换 
  CASE 
    WHEN ne.NEWBORN_FLAG = 1 THEN '98175' 
    WHEN ne.NEWBORN_FLAG = 0 THEN '98176' 
    ELSE NULL 
  END AS NEWBORN_FLAG, 
  -- 新增: 年龄小于等于6月标志，按"入院日期 - 出生日期 <= 6 个月"判定 
  CASE 
    WHEN ne.BIRTH_AT IS NULL THEN NULL 
    WHEN COALESCE(ne.ADMITTED_AT, ie.ADMITTED_AT) IS NULL THEN NULL 
    WHEN ne.BIRTH_AT > COALESCE(ne.ADMITTED_AT, ie.ADMITTED_AT) - INTERVAL '6 month' THEN '98175' 
    ELSE '98176' 
  END AS AGE_LE6M_FLAG, 
  -- 新增: 入院时母乳喂养标志(就诊级，来自 Step 2.1) 
  bf.ADM_BREAST_FEED_FLAG, 
  -- 新增: 住院期间持续母乳喂养标志(就诊级，来自 Step 2.1) 
  bf.HOSP_BREAST_FEED_FLAG, 
  GREATEST( 
    COALESCE(r.lake_modified_at, '1970-01-01':: timestamp), 
    COALESCE(ne.lake_modified_at, '1970-01-01':: timestamp), 
    COALESCE(ie.lake_modified_at, '1970-01-01':: timestamp), 
    COALESCE(li.lake_modified_at, '1970-01-01':: timestamp), 
    COALESCE(emp.lake_modified_at, '1970-01-01':: timestamp), 
    COALESCE(bf.lake_modified_at, '1970-01-01':: timestamp) 
  ) AS max_lake_modified_at, 
  r.hospital_soid AS hospital_soid 
FROM 
  ods_win60.NST_RECORD r 
  JOIN ods_win60.NST_ENCOUNTER ne ON ne.NST_RECORD_ID = r.NST_RECORD_ID 
  AND ne.IS_DEL = 0 
  LEFT JOIN ods_win60.INPATIENT_ENCOUNTER ie ON ie.ENCOUNTER_ID = ne.ENCOUNTER_ID 
  AND ie.IS_DEL = 0 
  LEFT JOIN ods_win60.EMPLOYEE_INFO emp ON emp.EMPLOYEE_ID = ne.RESPONSIBLE_NURSE_ID 
  AND emp.IS_DEL = 0 
  LEFT JOIN tmp.tmp_latest_inspection li ON li.ENCOUNTER_ID = ne.ENCOUNTER_ID 
  LEFT JOIN tmp.tmp_breast_feed bf ON bf.ENCOUNTER_ID = ne.ENCOUNTER_ID 
WHERE 
  r.IS_DEL = 0 
  AND ( 
    r.lake_modified_at:: timestamp > ${QCTAG_INCREMENT_TIME} 
    OR ne.lake_modified_at:: timestamp > ${QCTAG_INCREMENT_TIME} 
    OR ie.lake_modified_at:: timestamp > ${QCTAG_INCREMENT_TIME} 
    OR li.lake_modified_at:: timestamp > ${QCTAG_INCREMENT_TIME} 
    OR emp.lake_modified_at:: timestamp > ${QCTAG_INCREMENT_TIME} 
    OR bf.lake_modified_at:: timestamp > ${QCTAG_INCREMENT_TIME} 
  ); 

-- Step 3.1: 补充导管相关标志    
DROP TABLE 
  IF EXISTS tmp.tmp_assessment_flags; 

CREATE TABLE 
  tmp.tmp_assessment_flags AS 
SELECT 
  b.NST_RECORD_DAY, 
  b.ENCOUNTER_ID, 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        tmp.tmp_active_catheter c 
      WHERE 
        c.ENCOUNTER_ID = b.ENCOUNTER_ID 
        AND c.INTUBATED_AT < DATE_TRUNC('day', b.NST_RECORD_DAY) + INTERVAL '1 day' 
        AND ( 
          c.EXTUBATED_AT IS NULL 
          OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.NST_RECORD_DAY) 
        ) 
        AND c.IS_CVC = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS CVC_FLAG, 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        tmp.tmp_active_catheter c 
      WHERE 
        c.ENCOUNTER_ID = b.ENCOUNTER_ID 
        AND c.INTUBATED_AT < DATE_TRUNC('day', b.NST_RECORD_DAY) + INTERVAL '1 day' 
        AND ( 
          c.EXTUBATED_AT IS NULL 
          OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.NST_RECORD_DAY) 
        ) 
        AND c.IS_PICC = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS PICC_FLAG, 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        tmp.tmp_active_catheter c 
      WHERE 
        c.ENCOUNTER_ID = b.ENCOUNTER_ID 
        AND c.INTUBATED_AT < DATE_TRUNC('day', b.NST_RECORD_DAY) + INTERVAL '1 day' 
        AND ( 
          c.EXTUBATED_AT IS NULL 
          OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.NST_RECORD_DAY) 
        ) 
        AND c.IS_CATHETER = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS CATHETER_FLAG, 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        tmp.tmp_active_catheter c 
      WHERE 
        c.ENCOUNTER_ID = b.ENCOUNTER_ID 
        AND c.INTUBATED_AT < DATE_TRUNC('day', b.NST_RECORD_DAY) + INTERVAL '1 day' 
        AND ( 
          c.EXTUBATED_AT IS NULL 
          OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.NST_RECORD_DAY) 
        ) 
        AND c.IS_TRACHEAL_TUBE = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS TRACHEAL_TUBE_FLAG, 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        tmp.tmp_active_catheter c 
      WHERE 
        c.ENCOUNTER_ID = b.ENCOUNTER_ID 
        AND c.INTUBATED_AT < DATE_TRUNC('day', b.NST_RECORD_DAY) + INTERVAL '1 day' 
        AND ( 
          c.EXTUBATED_AT IS NULL 
          OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.NST_RECORD_DAY) 
        ) 
        AND c.IS_GASTRO_CATHETER = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS GASTRO_CATHETER_FLAG, 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        tmp.tmp_active_catheter c 
      WHERE 
        c.ENCOUNTER_ID = b.ENCOUNTER_ID 
        AND c.INTUBATED_AT < DATE_TRUNC('day', b.NST_RECORD_DAY) + INTERVAL '1 day' 
        AND ( 
          c.EXTUBATED_AT IS NULL 
          OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.NST_RECORD_DAY) 
        ) 
        AND c.IS_GI_TUBE = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS GI_TUBE_FLAG, 
  -- 新增: 外周静脉通路标志，当日存在在管的外周静脉导管即为'是' 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        tmp.tmp_active_catheter c 
      WHERE 
        c.ENCOUNTER_ID = b.ENCOUNTER_ID 
        AND c.INTUBATED_AT < DATE_TRUNC('day', b.NST_RECORD_DAY) + INTERVAL '1 day' 
        AND ( 
          c.EXTUBATED_AT IS NULL 
          OR c.EXTUBATED_AT >= DATE_TRUNC('day', b.NST_RECORD_DAY) 
        ) 
        AND c.IS_PVA = 1 
    ) THEN '98175' 
    ELSE '98176' 
  END AS PVA_FLAG 
FROM 
  tmp.tmp_base_data b; 

-- Step 4: 创建最终数据临时表并去重    
DROP TABLE 
  IF EXISTS tmp.tmp_final_data; 

CREATE TABLE 
  tmp.tmp_final_data AS 
SELECT 
  DISTINCT ON (nis_pat_rec_id, sys_soid, hospital_soid) nis_pat_rec_id, 
  rec_date, 
  shift_type_code, 
  shift_type_no, 
  shift_type_name, 
  person_id, 
  encounter_id, 
  encounter_type_code, 
  encounter_type_no, 
  encounter_type_name, 
  admitted_flag, 
  admitted_to_ward_flag, 
  discharge_flag, 
  ward_id, 
  ward_no, 
  ward_name, 
  dept_id, 
  dept_no, 
  dept_name, 
  bed_id, 
  bed_no, 
  nurs_level_code, 
  nurs_level_no, 
  nurs_level_name, 
  nurse_id, 
  nurse_no, 
  nurse_name, 
  cvc_flag, 
  picc_flag, 
  catheter_flag, 
  ventilator_flag, 
  tracheal_tube_flag, 
  gastro_catheter_flag, 
  gi_tube_flag, 
  physical_restraint_flag, 
  newborn_flag, 
  age_le6m_flag, 
  adm_breast_feed_flag, 
  hosp_breast_feed_flag, 
  pva_flag, 
  current_status, 
  source_table_created_at, 
  'WN_NMS' AS sys_soid, 
  org.id AS hosp_scope_soid, 
  org.id AS hospital_soid 
FROM 
  ( 
    SELECT 
      TO_CHAR(b.NST_RECORD_DAY, 'YYYYMMDD') || '_' || COALESCE(b.NST_SHIFT_TYPE_CODE:: text, 'NA') || '_' || COALESCE(b.PERSON_ID:: text, b.ENCOUNTER_ID:: text) AS nis_pat_rec_id, 
      b.NST_RECORD_DAY AS rec_date, 
      b.NST_SHIFT_TYPE_CODE AS shift_type_code, 
      CASE 
        WHEN b.NST_SHIFT_TYPE_CODE = 399549209 THEN '1' 
        WHEN b.NST_SHIFT_TYPE_CODE = 399549211 THEN '2' 
        ELSE b.NST_SHIFT_TYPE_CODE:: text 
      END AS shift_type_no, 
      CASE 
        WHEN b.NST_SHIFT_TYPE_CODE = 399549209 THEN '白班' 
        WHEN b.NST_SHIFT_TYPE_CODE = 399549211 THEN '夜班' 
        ELSE b.NST_SHIFT_ITEM_NAME_N 
      END AS shift_type_name, 
      b.PERSON_ID AS person_id, 
      b.ENCOUNTER_ID AS encounter_id, 
      b.ENCOUNTER_TYPE_CODE AS encounter_type_code, 
      CASE 
        WHEN b.ENCOUNTER_TYPE_CODE = 138138 THEN '1' 
        WHEN b.ENCOUNTER_TYPE_CODE = 138139 THEN '2' 
        WHEN b.ENCOUNTER_TYPE_CODE = 138140 THEN '3' 
        WHEN b.ENCOUNTER_TYPE_CODE = 145235 THEN '4' 
        WHEN b.ENCOUNTER_TYPE_CODE = 145236 THEN '5' 
        ELSE b.ENCOUNTER_TYPE_CODE:: text 
      END AS encounter_type_no, 
      CASE 
        WHEN b.ENCOUNTER_TYPE_CODE = 138138 THEN '门诊' 
        WHEN b.ENCOUNTER_TYPE_CODE = 138139 THEN '急诊' 
        WHEN b.ENCOUNTER_TYPE_CODE = 138140 THEN '体检' 
        WHEN b.ENCOUNTER_TYPE_CODE = 145235 THEN '住院' 
        WHEN b.ENCOUNTER_TYPE_CODE = 145236 THEN '家床' 
        WHEN b.ENCOUNTER_TYPE_CODE = 138141 THEN '其他' 
        ELSE NULL 
      END AS encounter_type_name, 
      b.ADMITTED_FLAG AS admitted_flag, 
      b.ADMITTED_TO_WARD_FLAG AS admitted_to_ward_flag, 
      b.DISCHARGE_FLAG AS discharge_flag, 
      COALESCE(b.NE_CURRENT_WARD_ID, b.IE_CURRENT_WARD_ID) AS ward_id, 
      b.CURRENT_WARD_NO AS ward_no, 
      COALESCE( 
        b.NE_CURRENT_WARD_NAME_N, 
        b.IE_CURRENT_WARD_NAME_N 
      ) AS ward_name, 
      COALESCE(b.NE_CURRENT_DEPT_ID, b.IE_CURRENT_DEPT_ID) AS dept_id, 
      b.CURRENT_DEPT_NO AS dept_no, 
      COALESCE( 
        b.NE_CURRENT_DEPT_NAME_N, 
        b.IE_CURRENT_DEPT_NAME_N 
      ) AS dept_name, 
      b.INPAT_BED_SERVICE_ID AS bed_id, 
      COALESCE(b.NE_BED_NO, b.IE_BED_NO) AS bed_no, 
      b.NURS_LV_CODE AS nurs_level_code, 
      CASE 
        WHEN b.NURS_LV_CODE = 64952 THEN '1' 
        WHEN b.NURS_LV_CODE = 136886 THEN '2' 
        WHEN b.NURS_LV_CODE = 136887 THEN '3' 
        WHEN b.NURS_LV_CODE = 136888 THEN '4' 
        ELSE b.NURS_LV_CODE:: text 
      END AS nurs_level_no, 
      CASE 
        WHEN b.NURS_LV_CODE = 64952 THEN '特级护理' 
        WHEN b.NURS_LV_CODE = 136886 THEN '一级护理' 
        WHEN b.NURS_LV_CODE = 136887 THEN '二级护理' 
        WHEN b.NURS_LV_CODE = 136888 THEN '三级护理' 
        ELSE NULL 
      END AS nurs_level_name, 
      b.RESPONSIBLE_NURSE_ID AS nurse_id, 
      b.EMPLOYEE_NO AS nurse_no, 
      COALESCE(b.EMPLOYEE_NAME_N, b.RESPONSIBLE_NURSE_NAME_N) AS nurse_name, 
      f.CVC_FLAG AS cvc_flag, 
      f.PICC_FLAG AS picc_flag, 
      f.CATHETER_FLAG AS catheter_flag, 
      b.VENTILATOR_FLAG AS ventilator_flag, 
      f.TRACHEAL_TUBE_FLAG AS tracheal_tube_flag, 
      f.GASTRO_CATHETER_FLAG AS gastro_catheter_flag, 
      f.GI_TUBE_FLAG AS gi_tube_flag, 
      b.PHYSICAL_RESTRAINT_FLAG AS physical_restraint_flag, 
      b.NEWBORN_FLAG AS newborn_flag, 
      b.AGE_LE6M_FLAG AS age_le6m_flag, 
      b.ADM_BREAST_FEED_FLAG AS adm_breast_feed_flag, 
      b.HOSP_BREAST_FEED_FLAG AS hosp_breast_feed_flag, 
      f.PVA_FLAG AS pva_flag, 
      '1' AS current_status, 
      b.r_lake_modified_at AS source_table_created_at, 
      b.hospital_soid 
    FROM 
      tmp.tmp_base_data b 
      LEFT JOIN tmp.tmp_assessment_flags f ON b.NST_RECORD_DAY = f.NST_RECORD_DAY 
      AND b.ENCOUNTER_ID = f.ENCOUNTER_ID 
  ) t 
  LEFT JOIN public.basedata_organization org ON org.code = t.hospital_soid:: text 
  AND org.is_del = '0'; 

-- Step 5: 先删除已存在的记录，再插入（避免ON CONFLICT问题）    
DELETE FROM 
  NIS_QCTAG_PAT_REC tgt USING tmp.tmp_final_data src 
WHERE 
  tgt.nis_pat_rec_id = src.nis_pat_rec_id 
  AND tgt.sys_soid = src.sys_soid 
  AND tgt.hosp_scope_soid = src.hosp_scope_soid; 

-- Step 6: 插入所有数据    
INSERT INTO 
  NIS_QCTAG_PAT_REC ( 
    nis_pat_rec_id, 
    rec_date, 
    shift_type_code, 
    shift_type_no, 
    shift_type_name, 
    person_id, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    admitted_flag, 
    admitted_to_ward_flag, 
    discharge_flag, 
    ward_id, 
    ward_no, 
    ward_name, 
    dept_id, 
    dept_no, 
    dept_name, 
    bed_id, 
    bed_no, 
    nurs_level_code, 
    nurs_level_no, 
    nurs_level_name, 
    nurse_id, 
    nurse_no, 
    nurse_name, 
    cvc_flag, 
    picc_flag, 
    catheter_flag, 
    ventilator_flag, 
    tracheal_tube_flag, 
    gastro_catheter_flag, 
    gi_tube_flag, 
    physical_restraint_flag, 
    newborn_flag, 
    age_le6m_flag, 
    adm_breast_feed_flag, 
    hosp_breast_feed_flag, 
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
  src.nis_pat_rec_id, 
  src.rec_date, 
  src.shift_type_code, 
  src.shift_type_no, 
  src.shift_type_name, 
  src.person_id, 
  src.encounter_id, 
  src.encounter_type_code, 
  src.encounter_type_no, 
  src.encounter_type_name, 
  src.admitted_flag, 
  src.admitted_to_ward_flag, 
  src.discharge_flag, 
  src.ward_id, 
  src.ward_no, 
  src.ward_name, 
  src.dept_id, 
  src.dept_no, 
  src.dept_name, 
  src.bed_id, 
  src.bed_no, 
  src.nurs_level_code, 
  src.nurs_level_no, 
  src.nurs_level_name, 
  src.nurse_id, 
  src.nurse_no, 
  src.nurse_name, 
  src.cvc_flag, 
  src.picc_flag, 
  src.catheter_flag, 
  src.ventilator_flag, 
  src.tracheal_tube_flag, 
  src.gastro_catheter_flag, 
  src.gi_tube_flag, 
  src.physical_restraint_flag, 
  src.newborn_flag, 
  src.age_le6m_flag, 
  src.adm_breast_feed_flag, 
  src.hosp_breast_feed_flag, 
  src.pva_flag, 
  src.current_status, 
  src.hosp_scope_soid, 
  src.hospital_soid, 
  src.sys_soid, 
  0, 
  NOW(), 
  NOW(), 
  'NIS_PAT_REC', 
  '0', 
  NOW(), 
  NOW(), 
  src.source_table_created_at:: text, 
  NOW() 
FROM 
  tmp.tmp_final_data src; 

-- Step 7: 清理临时表    
-- DROP TABLE IF EXISTS tmp.tmp_active_catheter;    
-- DROP TABLE IF EXISTS tmp.tmp_latest_inspection;    
-- DROP TABLE IF EXISTS tmp.tmp_breast_feed;    
-- DROP TABLE IF EXISTS tmp.tmp_base_data;    
-- DROP TABLE IF EXISTS tmp.tmp_assessment_flags;    
-- DROP TABLE IF EXISTS tmp.tmp_final_data;   
-- ============================================================    
-- 增量抽取参数说明:    
-- ============================================================    
-- ${QCTAG_INCREMENT_TIME}         上一次同步时间戳，只抽取 lake_modified_at >= 该时间的记录    
--    
-- ============================================================    
-- 主键说明:    
-- ============================================================    
-- 目标表主键为 (nis_pat_rec_id, sys_soid, hosp_scope_soid)    
-- 使用 DELETE + INSERT 方式避免主键冲突    
-- ============================================================