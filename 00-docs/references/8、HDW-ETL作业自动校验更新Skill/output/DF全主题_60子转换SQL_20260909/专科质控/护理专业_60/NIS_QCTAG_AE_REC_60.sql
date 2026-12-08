-- ============================================================ 
-- NIS_QCTAG_AE_REC 护理专业质控 HDW 抽取脚本 
-- 目标表：public.nis_qctag_ae_rec 
-- 源库：按 ods_table_manifest.md 和 source-schema-routing.md 路由 
-- 目标库：public 
-- 规则：使用 tmp.tmp_nis_qctag_ae_rec_main 捕获增量主键，使用 tmp.tmp_nis_qctag_ae_rec_final 暂存目标数据，最终按主键删除后插入 
-- ============================================================ 
-- 需求 PL_60805_V24_20240102（需求号：238365）本次新增字段(10个)： 
--   NURSE_SHARP_INJ_FLAG    护士锐器伤标志              <- 事件类型/二级类型/诊断文本含锐器伤类关键词 
--   DIAPER_DER_FLAG         尿布性皮炎标志(含新生儿)     <- 事件文本含尿布性皮炎类关键词 
--   DIAPER_MOD_UP_FLAG      中重度尿布性皮炎标志(含新生儿) <- 尿布性皮炎 且 损伤分级/文本为中度及以上 
--   NEO_DIAPER_DER_FLAG     新生儿尿布性皮炎标志         <- 尿布性皮炎 且 新生儿场景 
--   NEO_DIAPER_MOD_UP_FLAG  新生儿中重度尿布性皮炎标志    <- 新生儿尿布性皮炎 且 中度及以上 
--   PED_PIV_INFIL_FLAG      患儿外周静脉输液渗出标志(儿科) <- 外周静脉渗出 且 儿科场景 
--   PED_PIV_EXTRAV_FLAG     患儿外周静脉输液外渗标志(儿科) <- 外周静脉外渗 且 儿科场景 
--   PIV_INFIL_FLAG          外周静脉输液渗出标志         <- 外周静脉渗出(不限年龄) 
--   PIV_EXTRAV_FLAG         外周静脉输液外渗标志         <- 外周静脉外渗(不限年龄) 
--   PIV_PHLEBITIS_FLAG      外周静脉炎标志               <- 事件文本含静脉炎(不区分成人/患儿) 
-- ============================================================ 
-- 数据来源与口径说明: 
--   1) 唯一可用源为 ods_nms.nsqi_aers_info 的 EVENT_TYPE / EVENT_SECONDARY_TYPE / DIAG_NAME / 
--      EXUDATION_TYPE(渗出类型) / DAMAGE_GRADE(损伤分级)，业务字典中的 OTHER_NURSE_EVENT_TYPE、 
--      STATIC_DRUGS_EXTRAVASATION_EVENT、REPORTER_PROFESSION_TITLE 尚未落入 ODS，故不可用。 
--   2) 职业暴露/锐器伤专用源表(NSQI_HIMIS_EMP_EXPOSURE)未落 ODS；不良事件系统 ods_blsj.aers_event 
--      与本表无法按 EVENT_ID 关联，跨库模糊关联会造成行数膨胀，故锐器伤仅在本表文本内判定。 
--   3) 上述源字段均为自由文本且当前为空表，无法采样枚举值，判定采用关键词匹配，属可迭代口径。 
--   4) 儿科/新生儿场景由发生病区名称、上报科室名称及事件文本共同判定。 
--   5) 渗出与外渗为两个互不相同的子类：渗出=非腐蚀性药液漏出，外渗=腐蚀性药液漏出，分别独立成标志。 
--   6) 所有标志按目标表值域输出 98175:是 / 98176:否；判定所依赖的文本全为空时置 NULL(未采集)， 
--      避免把"没采集到"误报成"否"。 
-- ============================================================ 
-- Step 0: 不良事件文本特征预解析（新增字段的判定基础） 
DROP TABLE 
  IF EXISTS tmp.tmp_ae_rec_tags; 

CREATE TABLE 
  tmp.tmp_ae_rec_tags AS 
SELECT 
  s.event_id, 
  s.hosp_code, 
  -- 判定文本整体是否为空：为空则各标志置 NULL 而非 '98176' 
  CASE 
    WHEN BTRIM(s.match_text) = '' THEN 1 
    ELSE 0 
  END AS text_empty, 
  -- 锐器伤：针刺/刀割/安瓶/玻璃等锐器所致职业伤害 
  CASE 
    WHEN POSITION('锐器' IN s.match_text) > 0 
    OR POSITION('针刺' IN s.match_text) > 0 
    OR POSITION('针扎' IN s.match_text) > 0 
    OR POSITION('刀割' IN s.match_text) > 0 
    OR POSITION('割伤' IN s.match_text) > 0 
    OR POSITION('刺伤' IN s.match_text) > 0 
    OR POSITION('安瓶' IN s.match_text) > 0 
    OR POSITION('玻璃损伤' IN s.match_text) > 0 THEN 1 
    ELSE 0 
  END AS is_sharp_inj, 
  -- 锐器伤当事人为护士/护理人员（上报文本中体现护理岗位时才计入护士锐器伤） 
  CASE 
    WHEN POSITION('护士' IN s.match_text) > 0 
    OR POSITION('护师' IN s.match_text) > 0 
    OR POSITION('护理' IN s.match_text) > 0 THEN 1 
    ELSE 0 
  END AS is_nurse_party, 
  -- 尿布性皮炎（尿布疹/红臀等同义表述） 
  CASE 
    WHEN POSITION('尿布性皮炎' IN s.match_text) > 0 
    OR POSITION('尿布皮炎' IN s.match_text) > 0 
    OR POSITION('尿布疹' IN s.match_text) > 0 
    OR POSITION('红臀' IN s.match_text) > 0 
    OR ( 
      POSITION('尿布' IN s.match_text) > 0 
      AND POSITION('皮炎' IN s.match_text) > 0 
    ) THEN 1 
    ELSE 0 
  END AS is_diaper_der, 
  -- 中度及以上：损伤分级或文本体现中度/重度/破损/溃疡 
  CASE 
    WHEN POSITION('中度' IN s.match_text) > 0 
    OR POSITION('重度' IN s.match_text) > 0 
    OR POSITION('中重度' IN s.match_text) > 0 
    OR POSITION('破损' IN s.match_text) > 0 
    OR POSITION('溃疡' IN s.match_text) > 0 
    OR POSITION('糜烂' IN s.match_text) > 0 
    OR POSITION('2级' IN COALESCE(s.damage_grade, '')) > 0 
    OR POSITION('3级' IN COALESCE(s.damage_grade, '')) > 0 
    OR POSITION('中度' IN COALESCE(s.damage_grade, '')) > 0 
    OR POSITION('重度' IN COALESCE(s.damage_grade, '')) > 0 THEN 1 
    ELSE 0 
  END AS is_moderate_up, 
  -- 新生儿场景：发生病区/上报科室/事件文本体现新生儿或 NICU 
  CASE 
    WHEN POSITION('新生儿' IN s.scene_text) > 0 
    OR POSITION('新生儿' IN s.match_text) > 0 
    OR UPPER(s.scene_text) LIKE '%NICU%' THEN 1 
    ELSE 0 
  END AS is_neonate, 
  -- 儿科场景：新生儿属于患儿范围，故儿科场景包含新生儿场景 
  CASE 
    WHEN POSITION('儿科' IN s.scene_text) > 0 
    OR POSITION('儿童' IN s.scene_text) > 0 
    OR POSITION('小儿' IN s.scene_text) > 0 
    OR POSITION('新生儿' IN s.scene_text) > 0 
    OR POSITION('患儿' IN s.match_text) > 0 
    OR POSITION('新生儿' IN s.match_text) > 0 
    OR UPPER(s.scene_text) LIKE '%NICU%' 
    OR UPPER(s.scene_text) LIKE '%PICU%' THEN 1 
    ELSE 0 
  END AS is_pediatric, 
  -- 外周静脉输液场景：需排除中心静脉/PICC，避免把中心静脉事件计入外周指标 
  CASE 
    WHEN ( 
      POSITION('外周静脉' IN s.match_text) > 0 
      OR POSITION('留置针' IN s.match_text) > 0 
      OR POSITION('头皮针' IN s.match_text) > 0 
      OR POSITION('输液' IN s.match_text) > 0 
      OR POSITION('静脉' IN s.match_text) > 0 
      OR POSITION('静疗' IN s.match_text) > 0 
      OR BTRIM(COALESCE(s.exudation_type, '')) <> '' 
    ) 
    AND UPPER(s.match_text) NOT LIKE '%PICC%' 
    AND UPPER(s.match_text) NOT LIKE '%CVC%' 
    AND POSITION('中心静脉' IN s.match_text) = 0 
    AND POSITION('深静脉' IN s.match_text) = 0 THEN 1 
    ELSE 0 
  END AS is_piv_scene, 
  -- 渗出（非腐蚀性药液漏出至周围组织） 
  CASE 
    WHEN POSITION('渗出' IN s.match_text) > 0 
    OR POSITION('渗出' IN COALESCE(s.exudation_type, '')) > 0 
    OR POSITION('渗漏' IN s.match_text) > 0 THEN 1 
    ELSE 0 
  END AS is_infiltration, 
  -- 外渗（腐蚀性药液漏出至周围组织） 
  CASE 
    WHEN POSITION('外渗' IN s.match_text) > 0 
    OR POSITION('外渗' IN COALESCE(s.exudation_type, '')) > 0 THEN 1 
    ELSE 0 
  END AS is_extravasation, 
  -- 静脉炎（不区分成人/患儿） 
  CASE 
    WHEN POSITION('静脉炎' IN s.match_text) > 0 THEN 1 
    ELSE 0 
  END AS is_phlebitis 
FROM 
  ( 
    SELECT 
      i.event_id, 
      i.hosp_code, 
      i.exudation_type:: varchar AS exudation_type, 
      i.damage_grade:: varchar AS damage_grade, 
      CONCAT_WS( 
        ' ', 
        COALESCE(i.event_type:: varchar, ''), 
        COALESCE(i.event_secondary_type:: varchar, ''), 
        COALESCE(i.diag_name, ''), 
        COALESCE(i.exudation_type:: varchar, ''), 
        COALESCE(i.party_name, '') 
      ) AS match_text, 
      CONCAT_WS( 
        ' ', 
        COALESCE(w1.ward_name, ''), 
        COALESCE(w2.ward_name, '') 
      ) AS scene_text 
    FROM 
      ods_nms.nsqi_aers_info i 
      LEFT JOIN ods_nms.nsqi_aers_ward w1 ON i.happen_ward_code = w1.ward_code 
      AND i.hosp_code = w1.hosp_code 
      LEFT JOIN ods_nms.nsqi_aers_ward w2 ON i.reporter_dept_code = w2.ward_code 
      AND i.hosp_code = w2.hosp_code 
  ) s; 

CREATE INDEX idx_tmp_ae_rec_tags ON tmp.tmp_ae_rec_tags (event_id, hosp_code); 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_ae_rec_main;

CREATE TABLE 
  tmp.tmp_nis_qctag_ae_rec_main ( 
    nis_ae_rec_id varchar(64), 
    sys_soid varchar(64), 
    hosp_scope_soid varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_nis_qctag_ae_rec_main (nis_ae_rec_id, sys_soid, hosp_scope_soid) 
SELECT 
  DISTINCT f.nis_ae_rec_id, 
  f.sys_soid, 
  f.hosp_scope_soid 
FROM 
  ( 
    SELECT 
      i.event_id:: varchar AS nis_ae_rec_id, 
      'NIS' AS sys_soid, 
      bop.id AS hosp_scope_soid, 
      i.lake_modified_at AS lake_modified_at 
    FROM 
      ods_nms.nsqi_aers_info i 
      INNER JOIN public.basedata_organization bop ON ( 
        i.hosp_code = bop.code 
        AND bop.is_del = '0' 
      ) 
      LEFT JOIN ods_nms.nsqi_aers_pressure_sore ps ON i.event_id = ps.event_id 
      AND i.hosp_code = ps.hosp_code 
      LEFT JOIN ods_nms.nsqi_aers_uex u ON i.event_id = u.event_id 
      AND i.hosp_code = u.hosp_code 
      LEFT JOIN ods_nms.nsqi_aers_ward w1 ON i.happen_ward_code = w1.ward_code 
      AND i.hosp_code = w1.hosp_code 
      LEFT JOIN ods_nms.nsqi_aers_ward w2 ON i.reporter_dept_code = w2.ward_code 
      AND i.hosp_code = w2.hosp_code 
  ) f 
WHERE 
  f.lake_modified_at >= ${QCTAG_INCREMENT_TIME}; 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_ae_rec_final; 

CREATE TABLE 
  tmp.tmp_nis_qctag_ae_rec_final ( 
    nis_ae_rec_id varchar(64), 
    person_id varchar(64), 
    encounter_id varchar(64), 
    encounter_type_code varchar(64), 
    encounter_type_no varchar(64), 
    ward_id varchar(64), 
    ward_no varchar(32), 
    ward_name varchar(64), 
    dept_id varchar(64), 
    dept_no varchar(32), 
    dept_name varchar(64), 
    adverse_event_id varchar(64), 
    ae_type_code varchar(64), 
    ae_type_no varchar(64), 
    ae_type_name varchar(128), 
    ae_nursing_event_id varchar(64), 
    ae_occurred_at timestamp, 
    first_report_at timestamp, 
    ae_desc varchar(512), 
    injury_level_no varchar(64), 
    injury_level_desc varchar(128), 
    fall_flag varchar(8), 
    fall_injury_flag varchar(8), 
    pressure_injury_flag varchar(8), 
    pressure_injury_ge_stage2_flag varchar(8), 
    pressure_injury_stage_no varchar(64), 
    pressure_injury_stage_name varchar(128), 
    unplanned_extub_tracheal_flag varchar(8), 
    unplanned_extub_gi_flag varchar(8), 
    unplanned_extub_urinary_flag varchar(8), 
    unplanned_extub_cvc_flag varchar(8), 
    unplanned_extub_picc_flag varchar(8), 
    nurse_sharp_inj_flag varchar(8), 
    diaper_der_flag varchar(8), 
    diaper_mod_up_flag varchar(8), 
    neo_diaper_der_flag varchar(8), 
    neo_diaper_mod_up_flag varchar(8), 
    ped_piv_infil_flag varchar(8), 
    ped_piv_extrav_flag varchar(8), 
    piv_infil_flag varchar(8), 
    piv_extrav_flag varchar(8), 
    piv_phlebitis_flag varchar(8), 
    current_status varchar(64), 
    hosp_scope_soid varchar(64), 
    hospital_soid varchar(64), 
    sys_soid varchar(64), 
    is_del smallint, 
    created_at timestamp, 
    modified_at timestamp, 
    local_created_at timestamp, 
    local_modified_at timestamp, 
    local_table_created_at varchar(64), 
    source_table_created_at varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_nis_qctag_ae_rec_final ( 
    nis_ae_rec_id, 
    person_id, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    ward_id, 
    ward_no, 
    ward_name, 
    dept_id, 
    dept_no, 
    dept_name, 
    adverse_event_id, 
    ae_type_code, 
    ae_type_no, 
    ae_type_name, 
    ae_nursing_event_id, 
    ae_occurred_at, 
    first_report_at, 
    ae_desc, 
    injury_level_no, 
    injury_level_desc, 
    fall_flag, 
    fall_injury_flag, 
    pressure_injury_flag, 
    pressure_injury_ge_stage2_flag, 
    pressure_injury_stage_no, 
    pressure_injury_stage_name, 
    unplanned_extub_tracheal_flag, 
    unplanned_extub_gi_flag, 
    unplanned_extub_urinary_flag, 
    unplanned_extub_cvc_flag, 
    unplanned_extub_picc_flag, 
    nurse_sharp_inj_flag, 
    diaper_der_flag, 
    diaper_mod_up_flag, 
    neo_diaper_der_flag, 
    neo_diaper_mod_up_flag, 
    ped_piv_infil_flag, 
    ped_piv_extrav_flag, 
    piv_infil_flag, 
    piv_extrav_flag, 
    piv_phlebitis_flag, 
    current_status, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    local_created_at, 
    local_modified_at, 
    local_table_created_at, 
    source_table_created_at 
  ) 
SELECT 
  f.nis_ae_rec_id, 
  f.person_id, 
  f.encounter_id, 
  f.encounter_type_code, 
  f.encounter_type_no, 
  f.ward_id, 
  f.ward_no, 
  f.ward_name, 
  f.dept_id, 
  f.dept_no, 
  f.dept_name, 
  f.adverse_event_id, 
  f.ae_type_code, 
  f.ae_type_no, 
  f.ae_type_name, 
  f.ae_nursing_event_id, 
  f.ae_occurred_at, 
  f.first_report_at, 
  f.ae_desc, 
  f.injury_level_no, 
  f.injury_level_desc, 
  f.fall_flag, 
  f.fall_injury_flag, 
  f.pressure_injury_flag, 
  f.pressure_injury_ge_stage2_flag, 
  f.pressure_injury_stage_no, 
  f.pressure_injury_stage_name, 
  f.unplanned_extub_tracheal_flag, 
  f.unplanned_extub_gi_flag, 
  f.unplanned_extub_urinary_flag, 
  f.unplanned_extub_cvc_flag, 
  f.unplanned_extub_picc_flag, 
  f.nurse_sharp_inj_flag, 
  f.diaper_der_flag, 
  f.diaper_mod_up_flag, 
  f.neo_diaper_der_flag, 
  f.neo_diaper_mod_up_flag, 
  f.ped_piv_infil_flag, 
  f.ped_piv_extrav_flag, 
  f.piv_infil_flag, 
  f.piv_extrav_flag, 
  f.piv_phlebitis_flag, 
  f.current_status, 
  f.hosp_scope_soid, 
  f.hospital_soid, 
  f.sys_soid, 
  f.is_del, 
  f.created_at, 
  f.modified_at, 
  f.local_created_at, 
  f.local_modified_at, 
  f.local_table_created_at, 
  f.source_table_created_at 
FROM 
  ( 
    SELECT 
      i.event_id:: varchar AS nis_ae_rec_id, 
      COALESCE(i.patient_info, '') AS person_id, 
      COALESCE(i.inpatient_id:: varchar, '') AS encounter_id, 
      ( 
        SELECT 
          vs.value_id 
        FROM 
          public.value_set vs 
        WHERE 
          vs.code_system_id = '97746' 
          AND vs.value_no = '4' 
        LIMIT 
          1 
      ) AS encounter_type_code, 
      '4' AS encounter_type_no, 
      i.happen_ward_code AS ward_id, 
      i.happen_ward_code AS ward_no, 
      w1.ward_name AS ward_name, 
      i.reporter_dept_code AS dept_id, 
      i.reporter_dept_code AS dept_no, 
      w2.ward_name AS dept_name, 
      i.event_id:: varchar AS adverse_event_id, 
      CASE 
        WHEN i.event_type:: varchar = '1' THEN '399203139' 
        WHEN i.event_type:: varchar = '550' THEN '399203144' 
        WHEN i.event_type:: varchar = '300' THEN '399203138' 
        ELSE i.event_type:: varchar 
      END AS ae_type_code, 
      i.event_secondary_type:: varchar AS ae_type_no, 
      CASE 
        WHEN i.event_type:: varchar = '1' THEN '跌倒/坠床' 
        WHEN i.event_type:: varchar = '550' THEN '压力性损伤' 
        WHEN i.event_type:: varchar = '300' THEN '非计划拔管' 
        ELSE i.event_type:: varchar 
      END AS ae_type_name, 
      i.event_id:: varchar AS ae_nursing_event_id, 
      COALESCE(i.happen_at, ps.happen_at, u.uex_at) AS ae_occurred_at, 
      i.reporte_at AS first_report_at, 
      i.diag_name AS ae_desc, 
      i.damage_grade:: varchar AS injury_level_no, 
      i.severity_order:: varchar AS injury_level_desc, 
      CASE 
        WHEN i.event_type:: varchar = '1' THEN '98175' 
        ELSE '98176' 
      END AS fall_flag, 
      CASE 
        WHEN i.event_type:: varchar = '1' 
        AND i.damage_grade IS NOT NULL THEN '98175' 
        ELSE '98176' 
      END AS fall_injury_flag, 
      CASE 
        WHEN ps.by_stages IS NOT NULL THEN '98175' 
        ELSE '98176' 
      END AS pressure_injury_flag, 
      CASE 
        WHEN ps.by_stages IN ('1', '2', '3', '4', '5') THEN '98175' 
        ELSE '98176' 
      END AS pressure_injury_ge_stage2_flag, 
      ps.by_stages AS pressure_injury_stage_no, 
      CASE 
        WHEN ps.by_stages = '1' THEN '1期' 
        WHEN ps.by_stages = '2' THEN '2期' 
        WHEN ps.by_stages = '3' THEN '3期' 
        WHEN ps.by_stages = '4' THEN '4期' 
        WHEN ps.by_stages = '5' THEN '不可分期' 
        WHEN ps.by_stages = '6' THEN '深部组织损伤' 
        ELSE NULL 
      END AS pressure_injury_stage_name, 
      CASE 
        WHEN u.pipe_type:: varchar = '1' THEN '98175' 
        ELSE '98176' 
      END AS unplanned_extub_tracheal_flag, 
      CASE 
        WHEN u.pipe_type:: varchar = '2' THEN '98175' 
        ELSE '98176' 
      END AS unplanned_extub_gi_flag, 
      '98176' AS unplanned_extub_urinary_flag, 
      '98176' AS unplanned_extub_cvc_flag, 
      '98176' AS unplanned_extub_picc_flag, 
      -- 新增: 护士锐器伤标志（锐器伤事件 且 当事人为护理人员） 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_sharp_inj = 1 
        AND tg.is_nurse_party = 1 THEN '98175' 
        ELSE '98176' 
      END AS nurse_sharp_inj_flag, 
      -- 新增: 尿布性皮炎标志(含新生儿，不限年龄) 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_diaper_der = 1 THEN '98175' 
        ELSE '98176' 
      END AS diaper_der_flag, 
      -- 新增: 中重度尿布性皮炎标志(含新生儿) 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_diaper_der = 1 
        AND tg.is_moderate_up = 1 THEN '98175' 
        ELSE '98176' 
      END AS diaper_mod_up_flag, 
      -- 新增: 新生儿尿布性皮炎标志 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_diaper_der = 1 
        AND tg.is_neonate = 1 THEN '98175' 
        ELSE '98176' 
      END AS neo_diaper_der_flag, 
      -- 新增: 新生儿中重度尿布性皮炎标志 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_diaper_der = 1 
        AND tg.is_neonate = 1 
        AND tg.is_moderate_up = 1 THEN '98175' 
        ELSE '98176' 
      END AS neo_diaper_mod_up_flag, 
      -- 新增: 患儿外周静脉输液渗出标志(儿科) 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_piv_scene = 1 
        AND tg.is_infiltration = 1 
        AND tg.is_pediatric = 1 THEN '98175' 
        ELSE '98176' 
      END AS ped_piv_infil_flag, 
      -- 新增: 患儿外周静脉输液外渗标志(儿科) 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_piv_scene = 1 
        AND tg.is_extravasation = 1 
        AND tg.is_pediatric = 1 THEN '98175' 
        ELSE '98176' 
      END AS ped_piv_extrav_flag, 
      -- 新增: 外周静脉输液渗出标志(不限年龄) 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_piv_scene = 1 
        AND tg.is_infiltration = 1 THEN '98175' 
        ELSE '98176' 
      END AS piv_infil_flag, 
      -- 新增: 外周静脉输液外渗标志(不限年龄) 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_piv_scene = 1 
        AND tg.is_extravasation = 1 THEN '98175' 
        ELSE '98176' 
      END AS piv_extrav_flag, 
      -- 新增: 外周静脉炎标志(不区分成人/患儿) 
      CASE 
        WHEN tg.text_empty = 1 THEN NULL 
        WHEN tg.is_piv_scene = 1 
        AND tg.is_phlebitis = 1 THEN '98175' 
        ELSE '98176' 
      END AS piv_phlebitis_flag, 
      CASE 
        WHEN i.lake_del_flag = 1 THEN '2' 
        ELSE '1' 
      END AS current_status, 
      bop.id AS hosp_scope_soid, 
      bop.id AS hospital_soid, 
      'NIS' AS sys_soid, 
      COALESCE(i.lake_del_flag, 0):: smallint AS is_del, 
      CURRENT_TIMESTAMP AS created_at, 
      CURRENT_TIMESTAMP AS modified_at, 
      CURRENT_TIMESTAMP AS local_created_at, 
      CURRENT_TIMESTAMP AS local_modified_at, 
      CURRENT_TIMESTAMP:: varchar AS local_table_created_at, 
      i.lake_modified_at:: varchar AS source_table_created_at 
    FROM 
      ods_nms.nsqi_aers_info i 
      INNER JOIN public.basedata_organization bop ON ( 
        i.hosp_code = bop.code 
        AND bop.is_del = '0' 
      ) 
      LEFT JOIN ods_nms.nsqi_aers_pressure_sore ps ON i.event_id = ps.event_id 
      AND i.hosp_code = ps.hosp_code 
      LEFT JOIN ods_nms.nsqi_aers_uex u ON i.event_id = u.event_id 
      AND i.hosp_code = u.hosp_code 
      LEFT JOIN ods_nms.nsqi_aers_ward w1 ON i.happen_ward_code = w1.ward_code 
      AND i.hosp_code = w1.hosp_code 
      LEFT JOIN ods_nms.nsqi_aers_ward w2 ON i.reporter_dept_code = w2.ward_code 
      AND i.hosp_code = w2.hosp_code 
      LEFT JOIN tmp.tmp_ae_rec_tags tg ON i.event_id = tg.event_id 
      AND i.hosp_code = tg.hosp_code 
  ) f 
  INNER JOIN tmp.tmp_nis_qctag_ae_rec_main m ON f.nis_ae_rec_id = m.nis_ae_rec_id 
  AND f.sys_soid = m.sys_soid 
  AND f.hosp_scope_soid = m.hosp_scope_soid; 

DELETE FROM 
  public.nis_qctag_ae_rec t USING tmp.tmp_nis_qctag_ae_rec_main m 
WHERE 
  t.nis_ae_rec_id = m.nis_ae_rec_id 
  AND t.sys_soid = m.sys_soid 
  AND t.hosp_scope_soid = m.hosp_scope_soid; 

INSERT INTO 
  public.nis_qctag_ae_rec ( 
    nis_ae_rec_id, 
    person_id, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    ward_id, 
    ward_no, 
    ward_name, 
    dept_id, 
    dept_no, 
    dept_name, 
    adverse_event_id, 
    ae_type_code, 
    ae_type_no, 
    ae_type_name, 
    ae_nursing_event_id, 
    ae_occurred_at, 
    first_report_at, 
    ae_desc, 
    injury_level_no, 
    injury_level_desc, 
    fall_flag, 
    fall_injury_flag, 
    pressure_injury_flag, 
    pressure_injury_ge_stage2_flag, 
    pressure_injury_stage_no, 
    pressure_injury_stage_name, 
    unplanned_extub_tracheal_flag, 
    unplanned_extub_gi_flag, 
    unplanned_extub_urinary_flag, 
    unplanned_extub_cvc_flag, 
    unplanned_extub_picc_flag, 
    nurse_sharp_inj_flag, 
    diaper_der_flag, 
    diaper_mod_up_flag, 
    neo_diaper_der_flag, 
    neo_diaper_mod_up_flag, 
    ped_piv_infil_flag, 
    ped_piv_extrav_flag, 
    piv_infil_flag, 
    piv_extrav_flag, 
    piv_phlebitis_flag, 
    current_status, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    local_created_at, 
    local_modified_at, 
    local_table_created_at, 
    source_table_created_at 
  ) 
SELECT 
  DISTINCT ON (f.nis_ae_rec_id, f.sys_soid, f.hosp_scope_soid) f.nis_ae_rec_id AS nis_ae_rec_id, 
  f.person_id AS person_id, 
  f.encounter_id AS encounter_id, 
  f.encounter_type_code AS encounter_type_code, 
  f.encounter_type_no AS encounter_type_no, 
  f.ward_id AS ward_id, 
  f.ward_no AS ward_no, 
  f.ward_name AS ward_name, 
  f.dept_id AS dept_id, 
  f.dept_no AS dept_no, 
  f.dept_name AS dept_name, 
  f.adverse_event_id AS adverse_event_id, 
  f.ae_type_code AS ae_type_code, 
  f.ae_type_no AS ae_type_no, 
  f.ae_type_name AS ae_type_name, 
  f.ae_nursing_event_id AS ae_nursing_event_id, 
  f.ae_occurred_at AS ae_occurred_at, 
  f.first_report_at AS first_report_at, 
  f.ae_desc AS ae_desc, 
  f.injury_level_no AS injury_level_no, 
  f.injury_level_desc AS injury_level_desc, 
  f.fall_flag AS fall_flag, 
  f.fall_injury_flag AS fall_injury_flag, 
  f.pressure_injury_flag AS pressure_injury_flag, 
  f.pressure_injury_ge_stage2_flag AS pressure_injury_ge_stage2_flag, 
  f.pressure_injury_stage_no AS pressure_injury_stage_no, 
  f.pressure_injury_stage_name AS pressure_injury_stage_name, 
  f.unplanned_extub_tracheal_flag AS unplanned_extub_tracheal_flag, 
  f.unplanned_extub_gi_flag AS unplanned_extub_gi_flag, 
  f.unplanned_extub_urinary_flag AS unplanned_extub_urinary_flag, 
  f.unplanned_extub_cvc_flag AS unplanned_extub_cvc_flag, 
  f.unplanned_extub_picc_flag AS unplanned_extub_picc_flag, 
  f.nurse_sharp_inj_flag AS nurse_sharp_inj_flag, 
  f.diaper_der_flag AS diaper_der_flag, 
  f.diaper_mod_up_flag AS diaper_mod_up_flag, 
  f.neo_diaper_der_flag AS neo_diaper_der_flag, 
  f.neo_diaper_mod_up_flag AS neo_diaper_mod_up_flag, 
  f.ped_piv_infil_flag AS ped_piv_infil_flag, 
  f.ped_piv_extrav_flag AS ped_piv_extrav_flag, 
  f.piv_infil_flag AS piv_infil_flag, 
  f.piv_extrav_flag AS piv_extrav_flag, 
  f.piv_phlebitis_flag AS piv_phlebitis_flag, 
  f.current_status AS current_status, 
  f.hosp_scope_soid AS hosp_scope_soid, 
  f.hospital_soid AS hospital_soid, 
  f.sys_soid AS sys_soid, 
  f.is_del AS is_del, 
  f.created_at AS created_at, 
  f.modified_at AS modified_at, 
  f.local_created_at AS local_created_at, 
  f.local_modified_at AS local_modified_at, 
  f.local_table_created_at AS local_table_created_at, 
  f.source_table_created_at AS source_table_created_at 
FROM 
  tmp.tmp_nis_qctag_ae_rec_final f 
  INNER JOIN tmp.tmp_nis_qctag_ae_rec_main m ON f.nis_ae_rec_id = m.nis_ae_rec_id 
  AND f.sys_soid = m.sys_soid 
  AND f.hosp_scope_soid = m.hosp_scope_soid 
ORDER BY 
  f.nis_ae_rec_id, 
  f.sys_soid, 
  f.hosp_scope_soid; 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_ae_rec_final; 

DROP TABLE 
  IF EXISTS tmp.tmp_nis_qctag_ae_rec_main;

DROP TABLE 
  IF EXISTS tmp.tmp_ae_rec_tags;

