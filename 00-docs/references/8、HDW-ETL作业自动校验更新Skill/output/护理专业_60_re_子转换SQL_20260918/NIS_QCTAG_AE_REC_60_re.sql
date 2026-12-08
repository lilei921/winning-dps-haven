-- ============================================================
-- NIS_QCTAG_AE_REC 护理专项_不良事件 HDW 抽取脚本
-- 目标表: public.nis_qctag_ae_rec
-- 主键: nis_ae_rec_id, sys_soid, hosp_scope_soid
-- 数据源: ods_nms.nsqi_aers_info / nsqi_aers_pressure_sore / nsqi_aers_uex / nsqi_aers_ward
-- 规则: 主临时表捕获增量(lake_modified_at >= ${TIMESTAMP})；flag 98175=是/98176=否；
--       跌倒/压力性损伤/非计划拔管按事件类型判定；锐器伤/尿布皮炎/外周静脉输液按文本关键词判定；
--       文本全为空时对应标志置 NULL(未采集)；
--       new_ae_flg 院内新发：关联住院主表入院时间判定"入院 24 小时后新发"（关联不到置 NULL）；
--       非计划拔管三类导管(导尿/CVC/PICC) pipe_type 值域待数据落地后采样核实，暂按文本关键词兜底判定。
-- ============================================================
-- ========== 辅助: 不良事件文本特征预解析 ==========
DROP TABLE IF EXISTS tmp.tmp_ae_rec_tags;

CREATE TABLE tmp.tmp_ae_rec_tags
(
    event_id varchar(64),
    hosp_code varchar(64),
    text_empty integer,
    is_sharp_inj integer,
    is_nurse_party integer,
    is_diaper_der integer,
    is_moderate_up integer,
    is_neonate integer,
    is_pediatric integer,
    is_piv_scene integer,
    is_infiltration integer,
    is_extravasation integer,
    is_phlebitis integer
);

INSERT INTO tmp.tmp_ae_rec_tags
(
    event_id,
    hosp_code,
    text_empty,
    is_sharp_inj,
    is_nurse_party,
    is_diaper_der,
    is_moderate_up,
    is_neonate,
    is_pediatric,
    is_piv_scene,
    is_infiltration,
    is_extravasation,
    is_phlebitis
)
SELECT
    i.event_id,
    i.hosp_code,
    CASE
        WHEN BTRIM(CONCAT_WS(' ',
            COALESCE(i.event_type, ''),
            COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''),
            COALESCE(i.exudation_type, ''),
            COALESCE(i.party_name, '')
        )) = '' THEN 1
        ELSE 0
    END AS text_empty,
    CASE
        WHEN POSITION('锐器' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('针刺' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('针扎' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('刀割' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('割伤' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('刺伤' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('安瓶' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('玻璃损伤' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0 THEN 1
        ELSE 0
    END AS is_sharp_inj,
    CASE
        WHEN POSITION('护士' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('护师' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('护理' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0 THEN 1
        ELSE 0
    END AS is_nurse_party,
    CASE
        WHEN POSITION('尿布性皮炎' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('尿布皮炎' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('尿布疹' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('红臀' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR (POSITION('尿布' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
              AND POSITION('皮炎' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0) THEN 1
        ELSE 0
    END AS is_diaper_der,
    CASE
        WHEN POSITION('中度' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('重度' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('中重度' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('破损' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('溃疡' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('糜烂' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('2级' IN COALESCE(i.damage_grade, '')) > 0
          OR POSITION('3级' IN COALESCE(i.damage_grade, '')) > 0
          OR POSITION('中度' IN COALESCE(i.damage_grade, '')) > 0
          OR POSITION('重度' IN COALESCE(i.damage_grade, '')) > 0 THEN 1
        ELSE 0
    END AS is_moderate_up,
    CASE
        WHEN POSITION('新生儿' IN CONCAT_WS(' ',
            COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) > 0
          OR POSITION('新生儿' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR UPPER(CONCAT_WS(' ', COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) LIKE '%NICU%' THEN 1
        ELSE 0
    END AS is_neonate,
    CASE
        WHEN POSITION('儿科' IN CONCAT_WS(' ', COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) > 0
          OR POSITION('儿童' IN CONCAT_WS(' ', COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) > 0
          OR POSITION('小儿' IN CONCAT_WS(' ', COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) > 0
          OR POSITION('新生儿' IN CONCAT_WS(' ', COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) > 0
          OR POSITION('患儿' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('新生儿' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR UPPER(CONCAT_WS(' ', COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) LIKE '%NICU%'
          OR UPPER(CONCAT_WS(' ', COALESCE(w1.ward_name, ''), COALESCE(w2.ward_name, ''))) LIKE '%PICU%' THEN 1
        ELSE 0
    END AS is_pediatric,
    CASE
        WHEN (
              POSITION('外周静脉' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
              OR POSITION('留置针' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
              OR POSITION('头皮针' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
              OR POSITION('输液' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
              OR POSITION('静脉' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
              OR POSITION('静疗' IN CONCAT_WS(' ',
                COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
                COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
              OR BTRIM(COALESCE(i.exudation_type, '')) <> ''
            )
            AND UPPER(CONCAT_WS(' ',
              COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
              COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) NOT LIKE '%PICC%'
            AND UPPER(CONCAT_WS(' ',
              COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
              COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) NOT LIKE '%CVC%'
            AND POSITION('中心静脉' IN CONCAT_WS(' ',
              COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
              COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) = 0
            AND POSITION('深静脉' IN CONCAT_WS(' ',
              COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
              COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) = 0 THEN 1
        ELSE 0
    END AS is_piv_scene,
    CASE
        WHEN POSITION('渗出' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('渗出' IN COALESCE(i.exudation_type, '')) > 0
          OR POSITION('渗漏' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0 THEN 1
        ELSE 0
    END AS is_infiltration,
    CASE
        WHEN POSITION('外渗' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0
          OR POSITION('外渗' IN COALESCE(i.exudation_type, '')) > 0 THEN 1
        ELSE 0
    END AS is_extravasation,
    CASE
        WHEN POSITION('静脉炎' IN CONCAT_WS(' ',
            COALESCE(i.event_type, ''), COALESCE(i.event_secondary_type, ''),
            COALESCE(i.diag_name, ''), COALESCE(i.exudation_type, ''), COALESCE(i.party_name, ''))) > 0 THEN 1
        ELSE 0
    END AS is_phlebitis
FROM ods_nms.nsqi_aers_info i
LEFT JOIN ods_nms.nsqi_aers_ward w1
    ON i.happen_ward_code = w1.ward_code
    AND i.hosp_code = w1.hosp_code
LEFT JOIN ods_nms.nsqi_aers_ward w2
    ON i.reporter_dept_code = w2.ward_code
    AND i.hosp_code = w2.hosp_code
;

CREATE INDEX idx_tmp_ae_rec_tags ON tmp.tmp_ae_rec_tags(event_id, hosp_code);

-- ========== 01 主键增量捕获 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_main;

CREATE TABLE tmp.tmp_nis_qctag_ae_rec_main
(
    nis_ae_rec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_ae_rec_main
(
    nis_ae_rec_id,
    sys_soid,
    hosp_scope_soid
)
SELECT DISTINCT
    i.event_id AS nis_ae_rec_id,
    'NIS' AS sys_soid,
    bop.id AS hosp_scope_soid
FROM ods_nms.nsqi_aers_info i
INNER JOIN public.basedata_organization bop
    ON i.hosp_code = bop.code
    AND bop.is_del = '0'
LEFT JOIN ods_nms.nsqi_aers_pressure_sore ps
    ON i.event_id = ps.event_id
    AND i.hosp_code = ps.hosp_code
LEFT JOIN ods_nms.nsqi_aers_uex u
    ON i.event_id = u.event_id
    AND i.hosp_code = u.hosp_code
WHERE i.lake_modified_at >= ${TIMESTAMP}
   OR ps.lake_modified_at >= ${TIMESTAMP}
   OR u.lake_modified_at >= ${TIMESTAMP}
;

CREATE INDEX idx_tmp_nis_qctag_ae_rec_main_key ON tmp.tmp_nis_qctag_ae_rec_main(nis_ae_rec_id, sys_soid, hosp_scope_soid);

-- ========== 01 业务宽表（从 main 驱动） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_01_base;

CREATE TABLE tmp.tmp_nis_qctag_ae_rec_01_base
(
    nis_ae_rec_id varchar(64),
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
    new_ae_flg varchar(8),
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

INSERT INTO tmp.tmp_nis_qctag_ae_rec_01_base
(
    nis_ae_rec_id,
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
    new_ae_flg,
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
    i.event_id AS nis_ae_rec_id,
    COALESCE(i.patient_info, '') AS person_id,
    COALESCE(i.inpatient_id, '') AS encounter_id,
    '145235' AS encounter_type_code,
    NULLIF('', '') AS encounter_type_no,
    NULLIF('', '') AS encounter_type_name,
    i.happen_ward_code AS ward_id,
    COALESCE(i.happen_ward_code, '') AS ward_no,
    w1.ward_name AS ward_name,
    i.reporter_dept_code AS dept_id,
    COALESCE(i.reporter_dept_code, '') AS dept_no,
    w2.ward_name AS dept_name,
    i.event_id AS adverse_event_id,
    CASE
        WHEN i.event_type = '1' THEN '399203139'
        WHEN i.event_type = '550' THEN '399203144'
        WHEN i.event_type = '300' THEN '399203138'
        ELSE i.event_type
    END AS ae_type_code,
    i.event_secondary_type AS ae_type_no,
    CASE
        WHEN i.event_type = '1' THEN '跌倒/坠床'
        WHEN i.event_type = '550' THEN '压力性损伤'
        WHEN i.event_type = '300' THEN '非计划拔管'
        ELSE i.event_type
    END AS ae_type_name,
    i.event_id AS ae_nursing_event_id,
    COALESCE(i.happen_at, ps.happen_at, u.uex_at) AS ae_occurred_at,
    i.reporte_at AS first_report_at,
    SUBSTR(COALESCE(i.diag_name, ''), 1, 512) AS ae_desc,
    i.damage_grade AS injury_level_no,
    i.severity_order AS injury_level_desc,
    CASE WHEN i.event_type = '1' THEN '98175' ELSE '98176' END AS fall_flag,
    CASE WHEN i.event_type = '1' AND i.damage_grade IS NOT NULL THEN '98175' ELSE '98176' END AS fall_injury_flag,
    CASE WHEN ps.by_stages IS NOT NULL THEN '98175' ELSE '98176' END AS pressure_injury_flag,
    CASE WHEN ps.by_stages IN ('1', '2', '3', '4', '5') THEN '98175' ELSE '98176' END AS pressure_injury_ge_stage2_flag,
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
    -- 非计划拔管导管类型：pipe_type 值域仅确认 '1'=气管/'2'=胃肠（既有映射，2026-08-20 采样 ODS 源表为空表，
    -- 导尿/CVC/PICC 对应 pipe_type 编码待数据落地后采样核实）。
    -- 为避免三类导管分子恒为 0，在 pipe_type 未命中时按事件文本关键词兜底判定（与锐器伤等文本口径一致，属可迭代口径）。
    CASE WHEN u.pipe_type = '1' THEN '98175'
         WHEN COALESCE(u.pipe_type, '') = '' AND (POSITION('气管' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0
              OR POSITION('插管' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0) THEN '98175'
         ELSE '98176' END AS unplanned_extub_tracheal_flag,
    CASE WHEN u.pipe_type = '2' THEN '98175'
         WHEN COALESCE(u.pipe_type, '') = '' AND (POSITION('胃肠' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0
              OR POSITION('胃管' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0
              OR POSITION('鼻饲' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0) THEN '98175'
         ELSE '98176' END AS unplanned_extub_gi_flag,
    CASE WHEN COALESCE(u.pipe_type, '') = '' AND (POSITION('导尿' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0
              OR POSITION('尿管' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0) THEN '98175'
         ELSE '98176' END AS unplanned_extub_urinary_flag,
    CASE WHEN COALESCE(u.pipe_type, '') = '' AND (POSITION('CVC' IN UPPER(CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,'')))) > 0
              OR POSITION('中心静脉' IN CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,''))) > 0) THEN '98175'
         ELSE '98176' END AS unplanned_extub_cvc_flag,
    CASE WHEN COALESCE(u.pipe_type, '') = '' AND POSITION('PICC' IN UPPER(CONCAT_WS(' ', COALESCE(i.event_type,''), COALESCE(i.event_secondary_type,''), COALESCE(i.diag_name,'')))) > 0 THEN '98175'
         ELSE '98176' END AS unplanned_extub_picc_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_sharp_inj = 1 AND tg.is_nurse_party = 1 THEN '98175' ELSE '98176' END AS nurse_sharp_inj_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_diaper_der = 1 THEN '98175' ELSE '98176' END AS diaper_der_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_diaper_der = 1 AND tg.is_moderate_up = 1 THEN '98175' ELSE '98176' END AS diaper_mod_up_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_diaper_der = 1 AND tg.is_neonate = 1 THEN '98175' ELSE '98176' END AS neo_diaper_der_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_diaper_der = 1 AND tg.is_neonate = 1 AND tg.is_moderate_up = 1 THEN '98175' ELSE '98176' END AS neo_diaper_mod_up_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_piv_scene = 1 AND tg.is_infiltration = 1 AND tg.is_pediatric = 1 THEN '98175' ELSE '98176' END AS ped_piv_infil_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_piv_scene = 1 AND tg.is_extravasation = 1 AND tg.is_pediatric = 1 THEN '98175' ELSE '98176' END AS ped_piv_extrav_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_piv_scene = 1 AND tg.is_infiltration = 1 THEN '98175' ELSE '98176' END AS piv_infil_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_piv_scene = 1 AND tg.is_extravasation = 1 THEN '98175' ELSE '98176' END AS piv_extrav_flag,
    CASE WHEN tg.text_empty = 1 THEN NULL WHEN tg.is_piv_scene = 1 AND tg.is_phlebitis = 1 THEN '98175' ELSE '98176' END AS piv_phlebitis_flag,
    -- 院内新发标志：发文口径为"入院 24 小时后新发"。关联住院主表(ods_win60.inpatient_encounter)入院时间判定；
    -- 关联不到入院时间时置 NULL(无法判定)，避免把"未关联到"误报成"否"。
    CASE
        WHEN i.happen_at IS NULL OR ie.admitted_at IS NULL THEN NULL
        WHEN i.happen_at >= ie.admitted_at + INTERVAL '24 hour' THEN '98175'
        ELSE '98176'
    END AS new_ae_flg,
    CASE WHEN i.lake_del_flag = 1 THEN '2' ELSE '1' END AS current_status,
    m.hosp_scope_soid AS hosp_scope_soid,
    bop.id AS hospital_soid,
    'NIS' AS sys_soid,
    COALESCE(i.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at,
    i.lake_modified_at::varchar AS source_table_created_at
FROM tmp.tmp_nis_qctag_ae_rec_main m
INNER JOIN ods_nms.nsqi_aers_info i
    ON m.nis_ae_rec_id = i.event_id
INNER JOIN public.basedata_organization bop
    ON i.hosp_code = bop.code
    AND bop.is_del = '0'
LEFT JOIN ods_nms.nsqi_aers_pressure_sore ps
    ON i.event_id = ps.event_id
    AND i.hosp_code = ps.hosp_code
LEFT JOIN ods_nms.nsqi_aers_uex u
    ON i.event_id = u.event_id
    AND i.hosp_code = u.hosp_code
LEFT JOIN ods_nms.nsqi_aers_ward w1
    ON i.happen_ward_code = w1.ward_code
    AND i.hosp_code = w1.hosp_code
LEFT JOIN ods_nms.nsqi_aers_ward w2
    ON i.reporter_dept_code = w2.ward_code
    AND i.hosp_code = w2.hosp_code
LEFT JOIN ods_win60.INPATIENT_ENCOUNTER ie
    ON CAST(NULLIF(BTRIM(COALESCE(i.inpatient_id, '')), '') AS NUMERIC) = ie.encounter_id
    AND ie.is_del = 0
LEFT JOIN tmp.tmp_ae_rec_tags tg
    ON i.event_id = tg.event_id
    AND i.hosp_code = tg.hosp_code
;

CREATE INDEX idx_tmp_nis_qctag_ae_rec_01_base_key ON tmp.tmp_nis_qctag_ae_rec_01_base(nis_ae_rec_id, sys_soid, hosp_scope_soid);

-- ========== 99 最终宽表（就诊类型经 value_set 转换） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_99_final;

CREATE TABLE tmp.tmp_nis_qctag_ae_rec_99_final
(
    nis_ae_rec_id varchar(64),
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
    new_ae_flg varchar(8),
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

INSERT INTO tmp.tmp_nis_qctag_ae_rec_99_final
(
    nis_ae_rec_id,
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
    new_ae_flg,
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
    etvs.value_no AS encounter_type_no,
    etvs.value_desc AS encounter_type_name,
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
    f.new_ae_flg,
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
FROM tmp.tmp_nis_qctag_ae_rec_01_base f
INNER JOIN tmp.tmp_nis_qctag_ae_rec_main m
    ON f.nis_ae_rec_id = m.nis_ae_rec_id
    AND f.sys_soid = m.sys_soid
    AND f.hosp_scope_soid = m.hosp_scope_soid
LEFT JOIN public.value_set etvs
    ON CAST(f.encounter_type_code AS VARCHAR) = etvs.value_id
;

-- ========== DELETE + INSERT ==========
DELETE FROM public.nis_qctag_ae_rec t
USING tmp.tmp_nis_qctag_ae_rec_main m
WHERE
    t.nis_ae_rec_id = m.nis_ae_rec_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.nis_qctag_ae_rec
(
    nis_ae_rec_id,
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
    new_ae_flg,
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
    f.encounter_type_name,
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
    f.new_ae_flg,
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
FROM tmp.tmp_nis_qctag_ae_rec_99_final f
;

-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_ae_rec_tags;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_01_base;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_99_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_ae_rec_main;

