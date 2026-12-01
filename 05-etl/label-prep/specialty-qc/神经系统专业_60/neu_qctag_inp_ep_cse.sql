-- ============================================================
-- NEU_QCTAG_INP_EP_CSE 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_EP_CSE
-- 源库: HDW source schema（ods_win60 / ods_sf，按 references/ods-schema-routing.json 路由）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_EP_CSE，第6-65行）
-- 指标清单: 神经系统_08/指标清单_V1.2.csv（癫痫 G40 系列、惊厥性癫痫持续状态 G41.0 系列）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_ep_cse，现场 70 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 行粒度: 一行一次病案首页已提交的住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表严格沿用 ODS_SQL 列指定的表（逐条对应，不做“标准源替换”）:
--   病案首页主表      ods_win60.mahp_dmts_main m            （主实体、出院时间/离院方式、入院途径、出院科室、病案状态门禁）
--   病案首页诊断表    ods_win60.mahp_dmts_icd_diagnosis idg  （主诊断 G40/G41.0、难治描述、术后新发诊断）
--   病案首页手术表    ods_win60.mahp_dmts_icd_operation io   （癫痫手术操作编码、手术开始/结束时间）
--   病案患者表        ods_win60.mahp_dmts_patient pt         （性别、出生日期）
--   住院医嘱          ods_win60.inp_cli_order co + ods_win60.inp_cli_order_item oi（抗癫痫药、出院带药、麻醉药、气管插管/机械通气、初始治疗方案）
--   生命体征          ods_win60.inpat_health_condition hc    （体重，用于难治性三线治疗剂量判定）
--   频次字典          ods_win60.frequency fq                 （泵注医嘱换算每小时剂量；字典表，不入增量水位）
--   检查报告          ods_win60.medtech_report mr + ods_win60.medtech_ris_report_result rres（神经影像、脑电、脑脊液、病理）
--   病历表单          ods_win60.inpatient_emr_set es          （入院记录、首次病程、日常病程、出院记录）
--   病历内容          ods_win60.inpatient_emr_content ec      （病程/出院记录全文）
--   病历段落          ods_win60.inpatient_emr_section sec     （入院记录月经史段落）
--   护理文书          ods_win60.chart_main cm + ods_win60.nis_chart_base_template tpl + ods_win60.chart_item_value civ（精神行为量表、妊娠宣教）
--   急诊病历          ods_win60.emg_emr_set ems + ods_win60.emg_emr_data_element emde（发病时间、发作控制时间）
--   随访三表          ods_sf.p_visit_plan_patient pp + ods_sf.p_visit_record vr（出院30天内死亡，ODS_SQL 该行为 `/`，按指标清单标签需求落地）
--   住院就诊主表      ods_win60.inpatient_encounter ie        （仅补齐目标 ENCOUNTER_TYPE_* 与随访回连键 biz_role_id，不参与标签口径）
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   EP_FLAG             主诊断（957005）DIAGNOSIS_NO LIKE 'G40%'
--   EP_FREQ_FLAG        病程类病历文本按实际发作类型逐类识别，并要求各类型均有发作频率或发作间隔记录
--   EP_3M_FLAG          病历文本提取确诊日期，确诊日期 <= 本次入院时间 - 3 个月
--   EP_3M_AEDSTD_FLAG   确诊3月及以上 + 抗癫痫药物规范服用：确诊时间不晚于入院时间前3个月，且住院期间或出院带药存在抗癫痫药物医嘱
--   EP_AEDSAE_FLAG      抗癫痫药物医嘱存在且病程文本同时命中不良反应与减停药/延长住院/出生缺陷
--   EP_ETIEX_FLAG       头部CT/MRI 与 脑电图 均有已发布/已阅报告（AND）
--   EP_PSYSCR_FLAG      护理已提交文书中量表模板命中 NDDI/HAMD/HAMA/GAD/PHQ 且量表内容存在
--   EP_WCA_FLAG         女性、入院时满18周岁未满45周岁、入院记录月经史段落未记录绝经
--   EP_WCA_PREG_FLAG    育龄期女性 且 护理文书或病程文本命中妊娠/避孕宣教
--   EP_SURG_FLAG        病案首页手术操作命中癫痫手术编码集合
--   EP_ELE_SURG_FLAG    癫痫手术 且 入院途径 <> 急诊（399582246）
--   EP_ELE_SURG_DTH_FLAG 癫痫择期手术 且 离院方式=死亡（136924）
--   EP_SURG_COMP_FLAG   癫痫手术 且 存在入院病情=无（64642）的新发并发症诊断
--   EP_SURG_PATH_FLAG   癫痫手术 且 已发布病理报告结果命中病理明确关键词
--   EP_SURG_AEDCONT_FLAG 癫痫手术 且 出院带药（399201295）含抗癫痫药物
--   CSE_FLAG            主诊断（957005）DIAGNOSIS_NO LIKE 'G41.0%'
--   CSE_CTRL1H_FLAG     急诊病历发病时间与发作控制时间均有记录且间隔 <= 60 分钟
--   CSE_INITRX_FLAG     单次医嘱地西泮 10mg，或肌注咪达唑仑 10mg
--   CSE_EEGMON_FLAG     脑电报告发布日期 <= 入院时间 + 24 小时
--   CSE_NIMG_FLAG       头部CT/MRI 报告发布日期 <= 入院时间 + 72 小时
--   CSE_CSF_FLAG        脑脊液常规、生化、细胞学、病原学四类报告均在入院72小时内发布（AND）
--   CSE_ETIOL_FLAG      出院记录文本命中病因结论关键词（感染/脑血管病/肿瘤/中毒/代谢紊乱）
--   CSE_DTH_FLAG        离院方式 = 死亡（136924）
--   RCSE_FLAG           G41.0 且（主诊断描述含“难治” 或 咪达唑仑/丙泊酚三阶段剂量条件成立）
--   RCSE_ANESRX_FLAG    存在丙泊酚或咪达唑仑药品医嘱
--   RCSE_INTUB_FLAG     存在气管插管或机械通气医嘱
--   CSE_DTH30D_FLAG     出院后30天内随访记录文本命中死亡
-- ============================================================
-- 口径说明:
-- 1. 统计期: 指标统计时间为出院时间，ODS_SQL 用 2026-01-01 至 2027-01-01 固定区间。本抽取为增量取数，
--    不在抽取阶段裁剪统计期，出院时间已落入 DISCHARGE_AT，由 BI 按分析期汇总。
-- 2. 病案口径保留: 主口径限定 mahp_status = 958566（病案室已提交）与 is_del = 0，与 ODS_SQL 一致。
-- 3. 主诊断取 mahp_dmts_icd_diagnosis.diagnosis_type_code = 957005；其他诊断取 957006。
-- 4. 入院病情=无取 admission_condition_code = 64642；离院方式=死亡取 mahp_dmts_main.discharge_type_code = 136924。
-- 5. 手术类型值域 97776: 日间手术 399623259、急诊手术 138380，其余记择期手术 138378。
-- 6. 目标 surg_* 字段取本次住院命中癫痫手术编码集合中最早开始的那台手术。
-- 7. ods_win60.frequency 为医嘱频次字典，与 public.value_set 同类，不纳入主临时表增量水位。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_main
(
    source_mahp_dmts_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    encounter_id varchar(64),
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_main
(
    source_mahp_dmts_id,
    source_encounter_id,
    source_hospital_soid,
    encounter_id,
    hospital_soid,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
    ON m.mahp_dmts_id = idg.mahp_dmts_id
    AND m.hospital_soid = idg.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    idg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_patient pt
    ON m.mahp_dmts_id = pt.mahp_dmts_id
    AND m.hospital_soid = pt.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    pt.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
    ON m.mahp_dmts_id = io.mahp_dmts_id
    AND m.hospital_soid = io.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    io.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.encounter_id = oi.encounter_id
    AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.inpat_health_condition hc
    ON m.encounter_id = hc.encounter_id
    AND m.hospital_soid = hc.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR hc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.encounter_id = oi.encounter_id
    AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
INNER JOIN ods_win60.medtech_report mr
    ON co.cli_order_requisition_no = mr.ext_medtech_rpt_assoc_no
    AND m.hospital_soid = mr.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    mr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.medtech_report mr
    ON m.encounter_id = mr.encounter_id
    AND m.hospital_soid = mr.hospital_soid
INNER JOIN ods_win60.medtech_ris_report_result rres
    ON mr.medtech_rpt_id = rres.medtech_rpt_id
    AND m.hospital_soid = rres.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    mr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR rres.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.chart_main cm
    ON m.encounter_id = cm.encounter_id
    AND m.hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
    AND m.hospital_soid = tpl.hospital_soid
LEFT JOIN ods_win60.chart_item_value civ
    ON cm.chart_main_id = civ.chart_main_id
    AND m.hospital_soid = civ.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR tpl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.encounter_id = es.encounter_id
    AND m.hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
    ON es.inp_emr_set_id = ec.inp_emr_set_id
    AND m.hospital_soid = ec.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_section sec
    ON es.inp_emr_set_id = sec.inp_emr_set_id
    AND m.hospital_soid = sec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.emg_emr_set ems
    ON m.encounter_id = ems.encounter_id
    AND m.hospital_soid = ems.hospital_soid
LEFT JOIN ods_win60.emg_emr_data_element emde
    ON ems.emg_emr_set_id = emde.emg_emr_set_id
    AND m.hospital_soid = emde.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ems.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR emde.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    m.mahp_dmts_id AS source_mahp_dmts_id,
    m.encounter_id AS source_encounter_id,
    m.hospital_soid AS source_hospital_soid,
    CAST(m.encounter_id AS VARCHAR(64)) AS encounter_id,
    CAST(hos.id AS VARCHAR(64)) AS hospital_soid,
    CAST(COALESCE(org.id, '1') AS VARCHAR(64)) AS hosp_scope_soid,
    'WIN60' AS sys_soid
FROM ods_win60.mahp_dmts_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.encounter_id = ie.encounter_id
    AND m.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_main_key
ON tmp.tmp_neu_qctag_inp_ep_cse_main
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_01_base
(
    source_mahp_dmts_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    person_id varchar(64),
    full_name varchar(128),
    birth_date date,
    gender_code varchar(64),
    gender_no varchar(64),
    gender_name varchar(128),
    record_at timestamp,
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    admit_at timestamp,
    discharge_at timestamp,
    discharge_type_code varchar(64),
    emergency_path integer,
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    lake_modified_at timestamp,
    created_at timestamp,
    modified_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_01_base
(
    source_mahp_dmts_id,
    source_encounter_id,
    source_hospital_soid,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    birth_date,
    gender_code,
    gender_no,
    gender_name,
    record_at,
    dept_id,
    dept_no,
    dept_name,
    admit_at,
    discharge_at,
    discharge_type_code,
    emergency_path,
    hospital_area_id,
    hospital_area_no,
    hospital_soid,
    hosp_scope_soid,
    sys_soid,
    lake_modified_at,
    created_at,
    modified_at
)
SELECT
    m.source_mahp_dmts_id,
    m.source_encounter_id,
    m.source_hospital_soid,
    m.encounter_id,
    CAST(ie.encounter_type_code AS VARCHAR(64)) AS encounter_type_code,
    enc_type_vs.value_no AS encounter_type_no,
    enc_type_vs.value_desc AS encounter_type_name,
    CAST(mm.person_id AS VARCHAR(64)) AS person_id,
    mm.full_name AS full_name,
    CAST(pt.birth_date AS DATE) AS birth_date,
    CAST(pt.gender_code AS VARCHAR(64)) AS gender_code,
    gender_vs.value_no AS gender_no,
    gender_vs.value_desc AS gender_name,
    COALESCE(mm.discharged_at, mm.discharged_date) AS record_at,
    CAST(mm.discharged_dept_id AS VARCHAR(64)) AS dept_id,
    mm.discharged_dept_no AS dept_no,
    mm.discharged_dept_name AS dept_name,
    COALESCE(mm.admitted_at, mm.admitted_date) AS admit_at,
    COALESCE(mm.discharged_at, mm.discharged_date) AS discharge_at,
    CAST(mm.discharge_type_code AS VARCHAR(64)) AS discharge_type_code,
    CASE WHEN COALESCE(mm.admitted_path_code, 0) = 399582246 THEN 1 ELSE 0 END AS emergency_path,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_id,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_no,
    m.hospital_soid AS hospital_soid,
    m.hosp_scope_soid AS hosp_scope_soid,
    m.sys_soid AS sys_soid,
    mm.lake_modified_at AS lake_modified_at,
    COALESCE(mm.created_at, mm.lake_modified_at) AS created_at,
    COALESCE(mm.modified_at, mm.lake_modified_at) AS modified_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
    ON m.source_mahp_dmts_id = mm.mahp_dmts_id
    AND m.source_hospital_soid = mm.hospital_soid
LEFT JOIN ods_win60.mahp_dmts_patient pt
    ON mm.mahp_dmts_id = pt.mahp_dmts_id
    AND mm.hospital_soid = pt.hospital_soid
LEFT JOIN ods_win60.inpatient_encounter ie
    ON mm.encounter_id = ie.encounter_id
    AND mm.hospital_soid = ie.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(pt.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
    COALESCE(mm.is_del, 0) = 0
    AND mm.mahp_status = 958566
    AND mm.discharged_date IS NOT NULL
    AND COALESCE(pt.is_del, 0) = 0
    AND COALESCE(ie.is_del, 0) = 0;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_01_base_key
ON tmp.tmp_neu_qctag_inp_ep_cse_01_base
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_02_dx;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_02_dx
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    ep_dx integer,
    cse_dx integer,
    rcse_desc integer,
    surg_comp_dx integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_02_dx
(
    source_encounter_id,
    source_hospital_soid,
    ep_dx,
    cse_dx,
    rcse_desc,
    surg_comp_dx
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN idg.diagnosis_type_code = 957005
            AND TRIM(idg.diagnosis_no) LIKE 'G40%' THEN 1 ELSE 0 END) AS ep_dx,
    MAX(CASE WHEN idg.diagnosis_type_code = 957005
            AND TRIM(idg.diagnosis_no) LIKE 'G41.0%' THEN 1 ELSE 0 END) AS cse_dx,
    MAX(CASE WHEN idg.diagnosis_type_code = 957005
            AND TRIM(idg.diagnosis_no) LIKE 'G41.0%'
            AND COALESCE(idg.doctor_diagnosis_desc, '') LIKE '%难治%' THEN 1 ELSE 0 END) AS rcse_desc,
    MAX(CASE WHEN idg.diagnosis_type_code IN (957005, 957006)
            AND idg.admission_condition_code = 64642
            AND (
                COALESCE(idg.diagnosis_name, '') ~ '脑脊液漏|脑积水|颅内感染|颅外感染|颅内脓肿|硬膜外脓肿|缺血性脑血管病|脑缺血|颅内血肿|硬膜外血肿|硬膜下血肿|静脉窦血栓|深静脉血栓|肺栓塞|肺部感染|代谢紊乱|语言障碍|记忆障碍|偏瘫|精神障碍|视野缺损'
                OR COALESCE(idg.diagnosis_no, '') ~ '^(G91|G93|G94|I60|I61|I62|I63|I26|J18|E87|R47|R48)'
            ) THEN 1 ELSE 0 END) AS surg_comp_dx
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
    ON m.source_mahp_dmts_id = idg.mahp_dmts_id
    AND m.source_hospital_soid = idg.hospital_soid
WHERE
    COALESCE(idg.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_02_dx_key
ON tmp.tmp_neu_qctag_inp_ep_cse_02_dx
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_03_surg;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_03_surg
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    ep_surg_cnt integer,
    surg_start_at timestamp,
    surg_end_at timestamp,
    surg_oprt_code varchar(64),
    surg_oprt_no varchar(128),
    surg_oprt_name varchar(256),
    surg_type_code varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_03_surg
(
    source_encounter_id,
    source_hospital_soid,
    ep_surg_cnt,
    surg_start_at,
    surg_end_at,
    surg_oprt_code,
    surg_oprt_no,
    surg_oprt_name,
    surg_type_code
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    COUNT(*) AS ep_surg_cnt,
    MIN(COALESCE(io.operation_start_at, io.operation_performed_at)) AS surg_start_at,
    MAX(COALESCE(io.operation_end_at, io.operation_start_at, io.operation_performed_at)) AS surg_end_at,
    (ARRAY_AGG(io.operation_code ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.mahp_dmts_icd_operation_id))[1] AS surg_oprt_code,
    (ARRAY_AGG(io.operation_no ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.mahp_dmts_icd_operation_id))[1] AS surg_oprt_no,
    (ARRAY_AGG(io.operation_name ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.mahp_dmts_icd_operation_id))[1] AS surg_oprt_name,
    CASE WHEN MAX(CASE WHEN COALESCE(io.days_urgery_flag, 0) = 1 THEN 1 ELSE 0 END) = 1 THEN '399623259'
         WHEN MAX(CASE WHEN COALESCE(io.emergency_operation_flag, 0) = 1 THEN 1 ELSE 0 END) = 1 THEN '138380'
         ELSE '138378' END AS surg_type_code
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
    ON m.source_mahp_dmts_id = io.mahp_dmts_id
    AND m.source_hospital_soid = io.hospital_soid
WHERE
    COALESCE(io.is_del, 0) = 0
    AND (
        io.operation_no LIKE '01.52%'
        OR io.operation_no LIKE '01.53%'
        OR io.operation_no LIKE '01.59%'
        OR io.operation_no LIKE '01.3205%'
        OR io.operation_no LIKE '86.9600x002%'
        OR io.operation_no LIKE '02.93%'
        OR io.operation_no LIKE '04.92%'
        OR io.operation_no LIKE '86.94%'
        OR io.operation_no LIKE '86.95%'
        OR io.operation_no LIKE '86.96%'
        OR io.operation_no LIKE '86.97%'
        OR io.operation_no LIKE '86.98%'
        OR io.operation_no LIKE '17.61%'
        OR io.operation_no LIKE '92.3%'
    )
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_03_surg_key
ON tmp.tmp_neu_qctag_inp_ep_cse_03_surg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_04_order;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_04_order
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    weight_kg numeric,
    has_aed integer,
    has_aed_discharge integer,
    has_intub_mv integer,
    has_anes_drug integer,
    has_initrx integer,
    mid_bolus_mg numeric,
    mid_bolus_at timestamp,
    mid_pump_rate numeric,
    mid_pump_at timestamp,
    prop_bolus_mg numeric,
    prop_bolus_at timestamp,
    prop_extra_mg numeric,
    prop_extra_at timestamp,
    prop_pump_rate numeric,
    prop_pump_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_04_order
(
    source_encounter_id,
    source_hospital_soid,
    weight_kg,
    has_aed,
    has_aed_discharge,
    has_intub_mv,
    has_anes_drug,
    has_initrx,
    mid_bolus_mg,
    mid_bolus_at,
    mid_pump_rate,
    mid_pump_at,
    prop_bolus_mg,
    prop_bolus_at,
    prop_extra_mg,
    prop_extra_at,
    prop_pump_rate,
    prop_pump_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(hc.phy_exam_wt) AS weight_kg,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙戊酸|卡马西平|奥卡西平|苯妥英|苯巴比妥|扑米酮|乙琥胺|氯硝西泮|氯巴占|左乙拉西坦|拉莫三嗪|托吡酯|加巴喷丁|普瑞巴林|唑尼沙胺|氨己烯酸|拉考沙胺|吡仑帕奈|布瓦西坦|卢非酰胺|司替戊醇' THEN 1 ELSE 0 END) AS has_aed,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙戊酸|卡马西平|奥卡西平|苯妥英|苯巴比妥|扑米酮|乙琥胺|氯硝西泮|氯巴占|左乙拉西坦|拉莫三嗪|托吡酯|加巴喷丁|普瑞巴林|唑尼沙胺|氨己烯酸|拉考沙胺|吡仑帕奈|布瓦西坦|卢非酰胺|司替戊醇'
            AND co.cli_order_scenario_code = 399201295 THEN 1 ELSE 0 END) AS has_aed_discharge,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '气管插管|机械通气' THEN 1 ELSE 0 END) AS has_intub_mv,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚|咪达唑仑' THEN 1 ELSE 0 END) AS has_anes_drug,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '地西泮'
            AND oi.dose = 10
            AND unit_vs.value_desc = 'mg' THEN 1
        WHEN COALESCE(oi.order_item_content, '') ~ '咪达唑仑'
            AND oi.dose = 10
            AND unit_vs.value_desc = 'mg'
            AND route_vs.value_desc ~ '肌注|肌肉注射' THEN 1
        ELSE 0 END) AS has_initrx,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '咪达唑仑'
            AND route_vs.value_desc ~ '静注|静推|静脉注射'
            AND unit_vs.value_desc = 'mg' THEN oi.dose
        WHEN COALESCE(oi.order_item_content, '') ~ '咪达唑仑'
            AND route_vs.value_desc ~ '静注|静推|静脉注射'
            AND unit_vs.value_desc = 'g' THEN oi.dose * 1000
        END) AS mid_bolus_mg,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ~ '咪达唑仑'
            AND route_vs.value_desc ~ '静注|静推|静脉注射' THEN co.start_at
        END) AS mid_bolus_at,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '咪达唑仑'
            AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
            AND unit_vs.value_desc = 'mg' THEN oi.dose * COALESCE(fq.executed_times_per_week, 0) / 168
        WHEN COALESCE(oi.order_item_content, '') ~ '咪达唑仑'
            AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
            AND unit_vs.value_desc = 'g' THEN oi.dose * 1000 * COALESCE(fq.executed_times_per_week, 0) / 168
        END) AS mid_pump_rate,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ~ '咪达唑仑'
            AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入' THEN co.start_at
        END) AS mid_pump_at,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静注|静推|静脉注射'
            AND unit_vs.value_desc = 'mg' THEN oi.dose
        WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静注|静推|静脉注射'
            AND unit_vs.value_desc = 'g' THEN oi.dose * 1000
        END) AS prop_bolus_mg,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静注|静推|静脉注射' THEN co.start_at
        END) AS prop_bolus_at,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静注|静推|静脉注射'
            AND unit_vs.value_desc = 'mg'
            AND hc.phy_exam_wt > 0
            AND oi.dose >= 1 * hc.phy_exam_wt
            AND oi.dose < 2 * hc.phy_exam_wt THEN oi.dose
        WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静注|静推|静脉注射'
            AND unit_vs.value_desc = 'g'
            AND hc.phy_exam_wt > 0
            AND oi.dose * 1000 >= 1 * hc.phy_exam_wt
            AND oi.dose * 1000 < 2 * hc.phy_exam_wt THEN oi.dose * 1000
        END) AS prop_extra_mg,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静注|静推|静脉注射'
            AND hc.phy_exam_wt > 0
            AND COALESCE(CASE WHEN unit_vs.value_desc = 'mg' THEN oi.dose WHEN unit_vs.value_desc = 'g' THEN oi.dose * 1000 END, 0) >= 1 * hc.phy_exam_wt
            AND COALESCE(CASE WHEN unit_vs.value_desc = 'mg' THEN oi.dose WHEN unit_vs.value_desc = 'g' THEN oi.dose * 1000 END, 0) < 2 * hc.phy_exam_wt THEN co.start_at
        END) AS prop_extra_at,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
            AND unit_vs.value_desc = 'mg' THEN oi.dose * COALESCE(fq.executed_times_per_week, 0) / 168
        WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入'
            AND unit_vs.value_desc = 'g' THEN oi.dose * 1000 * COALESCE(fq.executed_times_per_week, 0) / 168
        END) AS prop_pump_rate,
    MIN(CASE WHEN COALESCE(oi.order_item_content, '') ~ '丙泊酚'
            AND route_vs.value_desc ~ '静脉泵注|静脉微量泵入|静脉麻醉泵入|静脉输液（泵入）|泵入' THEN co.start_at
        END) AS prop_pump_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.inpat_health_condition hc
    ON m.source_encounter_id = hc.encounter_id
    AND m.source_hospital_soid = hc.hospital_soid
LEFT JOIN public.value_set unit_vs
    ON CAST(oi.dose_unit_code AS VARCHAR) = unit_vs.value_id
LEFT JOIN public.value_set route_vs
    ON CAST(oi.dosage_route_code AS VARCHAR) = route_vs.value_id
LEFT JOIN ods_win60.frequency fq
    ON co.freq_code = fq.freq_code
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
    AND COALESCE(co.cli_order_status, 0) <> 98440
    AND COALESCE(hc.is_del, 0) = 0
    AND COALESCE(fq.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_04_order_key
ON tmp.tmp_neu_qctag_inp_ep_cse_04_order
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_05_exam;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_05_exam
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    img_published integer,
    eeg_published integer,
    eeg_24h integer,
    nimg_72h integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_05_exam
(
    source_encounter_id,
    source_hospital_soid,
    img_published,
    eeg_published,
    eeg_24h,
    nimg_72h
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '(CT|MRI|磁共振|核磁)'
            AND COALESCE(oi.order_item_content, '') ~ '(头|颅|脑)'
            AND mr.medtech_rpt_status IN (436610, 867698) THEN 1 ELSE 0 END) AS img_published,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '脑电'
            AND mr.medtech_rpt_status IN (436610, 867698) THEN 1 ELSE 0 END) AS eeg_published,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '脑电'
            AND mr.medtech_rpt_status IN (436610, 867698)
            AND mr.release_at <= mm.admitted_at + INTERVAL '24 hour' THEN 1 ELSE 0 END) AS eeg_24h,
    MAX(CASE WHEN COALESCE(oi.order_item_content, '') ~ '(CT|MRI|磁共振|核磁)'
            AND COALESCE(oi.order_item_content, '') ~ '(头|颅|脑)'
            AND mr.medtech_rpt_status IN (436610, 867698)
            AND mr.release_at <= mm.admitted_at + INTERVAL '72 hour' THEN 1 ELSE 0 END) AS nimg_72h
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
    ON m.source_mahp_dmts_id = mm.mahp_dmts_id
    AND m.source_hospital_soid = mm.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
INNER JOIN ods_win60.medtech_report mr
    ON co.cli_order_requisition_no = mr.ext_medtech_rpt_assoc_no
    AND m.source_hospital_soid = mr.hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
    AND COALESCE(co.cli_order_status, 0) <> 98440
    AND COALESCE(mr.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_05_exam_key
ON tmp.tmp_neu_qctag_inp_ep_cse_05_exam
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_06_report;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_06_report
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    csf_routine integer,
    csf_bio integer,
    csf_cyto integer,
    csf_patho integer,
    path_clear integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_06_report
(
    source_encounter_id,
    source_hospital_soid,
    csf_routine,
    csf_bio,
    csf_cyto,
    csf_patho,
    path_clear
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN COALESCE(mr.speci_text, '') LIKE '%脑脊液%'
            AND mr.medtech_rpt_status IN (436610, 867698)
            AND mr.release_at <= mm.admitted_at + INTERVAL '72 hour'
            AND COALESCE(mr.medtech_rpt_name, '') ~ '常规|细胞计数' THEN 1 ELSE 0 END) AS csf_routine,
    MAX(CASE WHEN COALESCE(mr.speci_text, '') LIKE '%脑脊液%'
            AND mr.medtech_rpt_status IN (436610, 867698)
            AND mr.release_at <= mm.admitted_at + INTERVAL '72 hour'
            AND COALESCE(mr.medtech_rpt_name, '') ~ '生化' THEN 1 ELSE 0 END) AS csf_bio,
    MAX(CASE WHEN COALESCE(mr.speci_text, '') LIKE '%脑脊液%'
            AND mr.medtech_rpt_status IN (436610, 867698)
            AND mr.release_at <= mm.admitted_at + INTERVAL '72 hour'
            AND COALESCE(mr.medtech_rpt_name, '') ~ '细胞学|细胞形态|脱落细胞|细胞分类' THEN 1 ELSE 0 END) AS csf_cyto,
    MAX(CASE WHEN COALESCE(mr.speci_text, '') LIKE '%脑脊液%'
            AND mr.medtech_rpt_status IN (436610, 867698)
            AND mr.release_at <= mm.admitted_at + INTERVAL '72 hour'
            AND COALESCE(mr.medtech_rpt_name, '') ~ '病原|涂片|染色|镜检|培养' THEN 1 ELSE 0 END) AS csf_patho,
    MAX(CASE WHEN COALESCE(mr.medtech_rpt_name, '') LIKE '%病理%'
            AND mr.medtech_rpt_status IN (436610, 867698)
            AND COALESCE(rres.exam_result, '') ~ '皮质发育畸形|局灶性皮质发育不良|结节性硬化|海马硬化|灰质异位|肿瘤|软化灶|胶质瘢痕|炎症|血管畸形|感染性病变|非特异性改变' THEN 1 ELSE 0 END) AS path_clear
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
    ON m.source_mahp_dmts_id = mm.mahp_dmts_id
    AND m.source_hospital_soid = mm.hospital_soid
INNER JOIN ods_win60.medtech_report mr
    ON m.source_encounter_id = mr.encounter_id
    AND m.source_hospital_soid = mr.hospital_soid
LEFT JOIN ods_win60.medtech_ris_report_result rres
    ON mr.medtech_rpt_id = rres.medtech_rpt_id
    AND m.source_hospital_soid = rres.hospital_soid
WHERE
    COALESCE(mr.is_del, 0) = 0
    AND COALESCE(rres.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_06_report_key
ON tmp.tmp_neu_qctag_inp_ep_cse_06_report
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    course_text text,
    discharge_text text
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text
(
    source_encounter_id,
    source_hospital_soid,
    course_text,
    discharge_text
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    STRING_AGG(
        CASE WHEN COALESCE(es.inp_emr_set_title, '') ~ '入院记录|首次病程|日常病程|病程记录|查房记录|癫痫发作记录'
            THEN COALESCE(ec.inp_emr_content_plain_text, '') END,
        ' '
    ) AS course_text,
    STRING_AGG(
        CASE WHEN COALESCE(es.inp_emr_set_title, '') LIKE '%出院记录%'
            THEN COALESCE(ec.inp_emr_content_plain_text, '') END,
        ' '
    ) AS discharge_text
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_encounter_id = es.encounter_id
    AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
    ON es.inp_emr_set_id = ec.inp_emr_set_id
    AND m.source_hospital_soid = ec.hospital_soid
WHERE
    COALESCE(es.is_del, 0) = 0
    AND COALESCE(ec.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_07_emr_text_key
ON tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    menses_cnt integer,
    menses_menopause_cnt integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec
(
    source_encounter_id,
    source_hospital_soid,
    menses_cnt,
    menses_menopause_cnt
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    COUNT(*) AS menses_cnt,
    MAX(CASE WHEN REGEXP_REPLACE(COALESCE(sec.inp_emr_section_plain_text, ''), '(无|未|否认|尚未|未见)[^。；]{0,6}绝经', ' ', 'g') ~ '绝经' THEN 1 ELSE 0 END) AS menses_menopause_cnt
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_encounter_id = es.encounter_id
    AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_section sec
    ON es.inp_emr_set_id = sec.inp_emr_set_id
    AND m.source_hospital_soid = sec.hospital_soid
WHERE
    COALESCE(es.is_del, 0) = 0
    AND COALESCE(sec.is_del, 0) = 0
    AND COALESCE(es.inp_emr_set_title, '') LIKE '%入院记录%'
    AND COALESCE(sec.inp_emr_section_name, '') LIKE '%月经史%'
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_08_emr_sec_key
ON tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    t_shishen integer,
    t_jizhenluan integer,
    t_qiangzhi integer,
    t_jiandan integer,
    t_fuzha integer,
    t_qita integer,
    freq_shishen integer,
    freq_jizhenluan integer,
    freq_qiangzhi integer,
    freq_jiandan integer,
    freq_fuzha integer,
    freq_qita integer,
    type_cnt integer,
    ep_diag_confirm_at timestamp,
    aedsae integer,
    cse_etiol integer,
    preg_edu_emr integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag
(
    source_encounter_id,
    source_hospital_soid,
    t_shishen,
    t_jizhenluan,
    t_qiangzhi,
    t_jiandan,
    t_fuzha,
    t_qita,
    freq_shishen,
    freq_jizhenluan,
    freq_qiangzhi,
    freq_jiandan,
    freq_fuzha,
    freq_qita,
    type_cnt,
    ep_diag_confirm_at,
    aedsae,
    cse_etiol,
    preg_edu_emr
)
SELECT
    t.source_encounter_id,
    t.source_hospital_soid,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '失神' THEN 1 ELSE 0 END AS t_shishen,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '肌阵挛' THEN 1 ELSE 0 END AS t_jizhenluan,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '强直[-\s]?阵挛|全面性强直|全面性发作' THEN 1 ELSE 0 END AS t_qiangzhi,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '简单部分性|局灶性发作|局灶性癫痫|局灶性起源' THEN 1 ELSE 0 END AS t_jiandan,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '复杂部分性' THEN 1 ELSE 0 END AS t_fuzha,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '痉挛发作|失张力发作|自动症|继发全面性' THEN 1 ELSE 0 END AS t_qita,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(失神)[^。；]{0,60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
            OR REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,60}(失神)' THEN 1 ELSE 0 END AS freq_shishen,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(肌阵挛)[^。；]{0,60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
            OR REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,60}(肌阵挛)' THEN 1 ELSE 0 END AS freq_jizhenluan,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(强直[-\s]?阵挛|全面性强直)[^。；]{0,60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
            OR REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,60}(强直[-\s]?阵挛|全面性强直)' THEN 1 ELSE 0 END AS freq_qiangzhi,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(简单部分性|局灶性发作|局灶性癫痫)[^。；]{0,60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
            OR REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,60}(简单部分性|局灶性发作|局灶性癫痫)' THEN 1 ELSE 0 END AS freq_jiandan,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(复杂部分性)[^。；]{0,60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
            OR REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,60}(复杂部分性)' THEN 1 ELSE 0 END AS freq_fuzha,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(痉挛发作|失张力发作|自动症|继发全面性)[^。；]{0,60}(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))'
            OR REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '(每日|每天|每晚|每周|每月|每年|间隔\s*[0-9]+\s*(天|日|周|月)|[0-9]+(\.[0-9]+)?\s*([-~—至]\s*[0-9]+(\.[0-9]+)?)?\s*次\s*/?\s*(日|天|周|月|年))[^。；]{0,60}(痉挛发作|失张力发作|自动症|继发全面性)' THEN 1 ELSE 0 END AS freq_qita,
    CASE WHEN REGEXP_REPLACE(COALESCE(t.course_text, ''), '(否认|未出现|未发生|无|家属有|家属诉|计划观察|考虑可能|疑为|待排)[^。；]{0,25}(失神|肌阵挛|强直|部分性|局灶|全面性)', ' ', 'g') ~ '失神|肌阵挛|强直[-\s]?阵挛|全面性强直|简单部分性|局灶性发作|局灶性癫痫|复杂部分性|痉挛发作|失张力发作|自动症|继发全面性' THEN 1 ELSE 0 END AS type_cnt,
    CASE WHEN POSITION('确诊' IN COALESCE(t.course_text, '')) > 0
        THEN CAST(TO_DATE(REGEXP_REPLACE(REGEXP_REPLACE(SUBSTRING(SUBSTRING(COALESCE(t.course_text, '') FROM POSITION('确诊' IN COALESCE(t.course_text, ''))) FROM '[^0-9]{0,15}((19|20)[0-9]{2}[-年./][0-9]{1,2}[-月./][0-9]{1,2})'), '[年月/.]', '-', 'g'), '-+$', ''), 'YYYY-MM-DD') AS TIMESTAMP)
        END AS ep_diag_confirm_at,
    CASE WHEN COALESCE(t.course_text, '') ~ '不良反应|药物不良|副作用'
            AND COALESCE(t.course_text, '') ~ '停药|减量|减药|换药|延长住院|住院时间延长|致畸|先天畸形|出生缺陷' THEN 1 ELSE 0 END AS aedsae,
    CASE WHEN COALESCE(t.discharge_text, '') ~ '感染|脑血管病|肿瘤|中毒|代谢紊乱' THEN 1 ELSE 0 END AS cse_etiol,
    CASE WHEN COALESCE(t.course_text, '') ~ '避孕|妊娠|生育|致畸|叶酸|备孕' THEN 1 ELSE 0 END AS preg_edu_emr
FROM tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text t;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_09_emr_flag_key
ON tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_10_nursing;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_10_nursing
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    psych_screen integer,
    preg_edu_nursing integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_10_nursing
(
    source_encounter_id,
    source_hospital_soid,
    psych_screen,
    preg_edu_nursing
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN COALESCE(civ.chart_item_value_content, '') <> ''
            AND (
                COALESCE(tpl.chart_template_show_name, '') ~ 'NDDI|HAMD|HAMA|GAD|PHQ'
                OR (COALESCE(tpl.chart_template_show_name, '') LIKE '%癫痫%' AND COALESCE(tpl.chart_template_show_name, '') LIKE '%抑郁%')
                OR (COALESCE(tpl.chart_template_show_name, '') LIKE '%汉密尔顿%' AND COALESCE(tpl.chart_template_show_name, '') ~ '抑郁|焦虑')
            ) THEN 1 ELSE 0 END) AS psych_screen,
    MAX(CASE WHEN COALESCE(tpl.chart_template_show_name, '') ~ '健康教育|护理记录'
            AND COALESCE(civ.chart_item_value_content, '') ~ '妊娠|避孕' THEN 1 ELSE 0 END) AS preg_edu_nursing
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.chart_main cm
    ON m.source_encounter_id = cm.encounter_id
    AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
    AND m.source_hospital_soid = tpl.hospital_soid
LEFT JOIN ods_win60.chart_item_value civ
    ON cm.chart_main_id = civ.chart_main_id
    AND m.source_hospital_soid = civ.hospital_soid
WHERE
    COALESCE(cm.is_del, 0) = 0
    AND cm.chart_main_status = 399297061
    AND COALESCE(tpl.is_del, 0) = 0
    AND COALESCE(civ.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_10_nursing_key
ON tmp.tmp_neu_qctag_inp_ep_cse_10_nursing
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_11_emg;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_11_emg
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    seizure_onset_at timestamp,
    seizure_control_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_11_emg
(
    source_encounter_id,
    source_hospital_soid,
    seizure_onset_at,
    seizure_control_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(CASE WHEN COALESCE(emde.data_element_name, '') ~ '发病时间|发作时间|抽搐开始|首次发作时间' THEN emde.data_element_value_date END) AS seizure_onset_at,
    MIN(CASE WHEN COALESCE(emde.data_element_name, '') ~ '抽搐停止|发作控制|控制时间|抽搐终止|意识恢复' THEN emde.data_element_value_date END) AS seizure_control_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.emg_emr_set ems
    ON m.source_encounter_id = ems.encounter_id
    AND m.source_hospital_soid = ems.hospital_soid
LEFT JOIN ods_win60.emg_emr_data_element emde
    ON ems.emg_emr_set_id = emde.emg_emr_set_id
    AND m.source_hospital_soid = emde.hospital_soid
WHERE
    COALESCE(ems.is_del, 0) = 0
    AND COALESCE(emde.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_11_emg_key
ON tmp.tmp_neu_qctag_inp_ep_cse_11_emg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_12_fu;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_12_fu
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    fu30_death integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_12_fu
(
    source_encounter_id,
    source_hospital_soid,
    fu30_death
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1
            AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) >= COALESCE(mm.discharged_at, mm.discharged_date)
            AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) < COALESCE(mm.discharged_at, mm.discharged_date) + INTERVAL '30 day'
            AND (COALESCE(vr.remark, '') || ' ' || COALESCE(pp.remark, '')) ~ '死亡' THEN 1 ELSE 0 END) AS fu30_death
FROM tmp.tmp_neu_qctag_inp_ep_cse_main m
INNER JOIN ods_win60.mahp_dmts_main mm
    ON m.source_mahp_dmts_id = mm.mahp_dmts_id
    AND m.source_hospital_soid = mm.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
    ON mm.encounter_id = ie.encounter_id
    AND mm.hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON ie.biz_role_id = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
WHERE
    COALESCE(pp.is_delete, 0) = 0
    AND COALESCE(vr.is_delete, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_12_fu_key
ON tmp.tmp_neu_qctag_inp_ep_cse_12_fu
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_ep_cse_99_final
(
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    person_id varchar(64),
    full_name varchar(128),
    birth_date date,
    gender_code varchar(64),
    gender_no varchar(64),
    gender_name varchar(128),
    record_at timestamp,
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    admit_at timestamp,
    discharge_at timestamp,
    surg_start_at timestamp,
    surg_end_at timestamp,
    surg_oprt_code varchar(64),
    surg_oprt_no varchar(128),
    surg_oprt_name varchar(256),
    surg_type_code varchar(64),
    surg_type_no varchar(64),
    surg_type_name varchar(128),
    seizure_onset_at timestamp,
    seizure_control_at timestamp,
    ep_diag_confirm_at timestamp,
    ep_flag varchar(8),
    ep_freq_flag varchar(8),
    ep_3m_aedstd_flag varchar(8),
    ep_3m_flag varchar(8),
    ep_aedsae_flag varchar(8),
    ep_etiex_flag varchar(8),
    ep_psyscr_flag varchar(8),
    ep_wca_preg_flag varchar(8),
    ep_wca_flag varchar(8),
    ep_ele_surg_flag varchar(8),
    ep_ele_surg_dth_flag varchar(8),
    ep_surg_flag varchar(8),
    ep_surg_comp_flag varchar(8),
    ep_surg_path_flag varchar(8),
    ep_surg_aedcont_flag varchar(8),
    cse_flag varchar(8),
    cse_ctrl1h_flag varchar(8),
    cse_initrx_flag varchar(8),
    cse_eegmon_flag varchar(8),
    cse_nimg_flag varchar(8),
    cse_csf_flag varchar(8),
    cse_etiol_flag varchar(8),
    cse_dth_flag varchar(8),
    rcse_flag varchar(8),
    rcse_anesrx_flag varchar(8),
    rcse_intub_flag varchar(8),
    death_at timestamp,
    cse_dth30d_flag varchar(8),
    current_status varchar(64),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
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

INSERT INTO tmp.tmp_neu_qctag_inp_ep_cse_99_final
(
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    birth_date,
    gender_code,
    gender_no,
    gender_name,
    record_at,
    dept_id,
    dept_no,
    dept_name,
    admit_at,
    discharge_at,
    surg_start_at,
    surg_end_at,
    surg_oprt_code,
    surg_oprt_no,
    surg_oprt_name,
    surg_type_code,
    surg_type_no,
    surg_type_name,
    seizure_onset_at,
    seizure_control_at,
    ep_diag_confirm_at,
    ep_flag,
    ep_freq_flag,
    ep_3m_aedstd_flag,
    ep_3m_flag,
    ep_aedsae_flag,
    ep_etiex_flag,
    ep_psyscr_flag,
    ep_wca_preg_flag,
    ep_wca_flag,
    ep_ele_surg_flag,
    ep_ele_surg_dth_flag,
    ep_surg_flag,
    ep_surg_comp_flag,
    ep_surg_path_flag,
    ep_surg_aedcont_flag,
    cse_flag,
    cse_ctrl1h_flag,
    cse_initrx_flag,
    cse_eegmon_flag,
    cse_nimg_flag,
    cse_csf_flag,
    cse_etiol_flag,
    cse_dth_flag,
    rcse_flag,
    rcse_anesrx_flag,
    rcse_intub_flag,
    death_at,
    cse_dth30d_flag,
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
    b.encounter_id AS encounter_id,
    b.encounter_type_code AS encounter_type_code,
    b.encounter_type_no AS encounter_type_no,
    b.encounter_type_name AS encounter_type_name,
    b.person_id AS person_id,
    b.full_name AS full_name,
    b.birth_date AS birth_date,
    b.gender_code AS gender_code,
    b.gender_no AS gender_no,
    b.gender_name AS gender_name,
    b.record_at AS record_at,
    b.dept_id AS dept_id,
    b.dept_no AS dept_no,
    b.dept_name AS dept_name,
    b.admit_at AS admit_at,
    b.discharge_at AS discharge_at,
    s.surg_start_at AS surg_start_at,
    s.surg_end_at AS surg_end_at,
    s.surg_oprt_code AS surg_oprt_code,
    s.surg_oprt_no AS surg_oprt_no,
    s.surg_oprt_name AS surg_oprt_name,
    s.surg_type_code AS surg_type_code,
    surg_type_vs.value_no AS surg_type_no,
    surg_type_vs.value_desc AS surg_type_name,
    em.seizure_onset_at AS seizure_onset_at,
    em.seizure_control_at AS seizure_control_at,
    ef.ep_diag_confirm_at AS ep_diag_confirm_at,
    CASE WHEN COALESCE(d.ep_dx, 0) = 1 THEN '98175' ELSE '98176' END AS ep_flag,
    CASE WHEN COALESCE(ef.type_cnt, 0) >= 1
            AND (COALESCE(ef.t_shishen, 0) = 0 OR COALESCE(ef.freq_shishen, 0) = 1)
            AND (COALESCE(ef.t_jizhenluan, 0) = 0 OR COALESCE(ef.freq_jizhenluan, 0) = 1)
            AND (COALESCE(ef.t_qiangzhi, 0) = 0 OR COALESCE(ef.freq_qiangzhi, 0) = 1)
            AND (COALESCE(ef.t_jiandan, 0) = 0 OR COALESCE(ef.freq_jiandan, 0) = 1)
            AND (COALESCE(ef.t_fuzha, 0) = 0 OR COALESCE(ef.freq_fuzha, 0) = 1)
            AND (COALESCE(ef.t_qita, 0) = 0 OR COALESCE(ef.freq_qita, 0) = 1)
        THEN '98175' ELSE '98176' END AS ep_freq_flag,
    CASE WHEN ef.ep_diag_confirm_at IS NOT NULL
            AND b.admit_at IS NOT NULL
            AND ef.ep_diag_confirm_at <= b.admit_at - INTERVAL '3 month'
            AND (COALESCE(o.has_aed, 0) = 1 OR COALESCE(o.has_aed_discharge, 0) = 1)
        THEN '98175' ELSE '98176' END AS ep_3m_aedstd_flag,
    CASE WHEN ef.ep_diag_confirm_at IS NOT NULL
            AND b.admit_at IS NOT NULL
            AND ef.ep_diag_confirm_at <= b.admit_at - INTERVAL '3 month'
        THEN '98175' ELSE '98176' END AS ep_3m_flag,
    CASE WHEN COALESCE(o.has_aed, 0) = 1 AND COALESCE(ef.aedsae, 0) = 1 THEN '98175' ELSE '98176' END AS ep_aedsae_flag,
    CASE WHEN COALESCE(x.img_published, 0) = 1 AND COALESCE(x.eeg_published, 0) = 1 THEN '98175' ELSE '98176' END AS ep_etiex_flag,
    CASE WHEN COALESCE(nu.psych_screen, 0) = 1 THEN '98175' ELSE '98176' END AS ep_psyscr_flag,
    CASE WHEN COALESCE(sec.menses_cnt, 0) >= 1
            AND COALESCE(sec.menses_menopause_cnt, 0) = 0
            AND b.gender_code = '956524'
            AND b.birth_date IS NOT NULL
            AND b.admit_at >= CAST(b.birth_date AS TIMESTAMP) + INTERVAL '18 year'
            AND b.admit_at < CAST(b.birth_date AS TIMESTAMP) + INTERVAL '45 year'
            AND (COALESCE(nu.preg_edu_nursing, 0) = 1 OR COALESCE(ef.preg_edu_emr, 0) = 1)
        THEN '98175' ELSE '98176' END AS ep_wca_preg_flag,
    CASE WHEN COALESCE(sec.menses_cnt, 0) >= 1
            AND COALESCE(sec.menses_menopause_cnt, 0) = 0
            AND b.gender_code = '956524'
            AND b.birth_date IS NOT NULL
            AND b.admit_at >= CAST(b.birth_date AS TIMESTAMP) + INTERVAL '18 year'
            AND b.admit_at < CAST(b.birth_date AS TIMESTAMP) + INTERVAL '45 year'
        THEN '98175' ELSE '98176' END AS ep_wca_flag,
    CASE WHEN COALESCE(s.ep_surg_cnt, 0) >= 1 AND COALESCE(b.emergency_path, 0) = 0 THEN '98175' ELSE '98176' END AS ep_ele_surg_flag,
    CASE WHEN COALESCE(s.ep_surg_cnt, 0) >= 1 AND COALESCE(b.emergency_path, 0) = 0 AND b.discharge_type_code = '136924' THEN '98175' ELSE '98176' END AS ep_ele_surg_dth_flag,
    CASE WHEN COALESCE(s.ep_surg_cnt, 0) >= 1 THEN '98175' ELSE '98176' END AS ep_surg_flag,
    CASE WHEN COALESCE(s.ep_surg_cnt, 0) >= 1 AND COALESCE(d.surg_comp_dx, 0) = 1 THEN '98175' ELSE '98176' END AS ep_surg_comp_flag,
    CASE WHEN COALESCE(s.ep_surg_cnt, 0) >= 1 AND COALESCE(rp.path_clear, 0) = 1 THEN '98175' ELSE '98176' END AS ep_surg_path_flag,
    CASE WHEN COALESCE(s.ep_surg_cnt, 0) >= 1 AND COALESCE(o.has_aed_discharge, 0) = 1 THEN '98175' ELSE '98176' END AS ep_surg_aedcont_flag,
    CASE WHEN COALESCE(d.cse_dx, 0) = 1 THEN '98175' ELSE '98176' END AS cse_flag,
    CASE WHEN em.seizure_onset_at IS NOT NULL
            AND em.seizure_control_at IS NOT NULL
            AND em.seizure_control_at >= em.seizure_onset_at
            AND em.seizure_control_at <= em.seizure_onset_at + INTERVAL '60 minute'
        THEN '98175' ELSE '98176' END AS cse_ctrl1h_flag,
    CASE WHEN COALESCE(o.has_initrx, 0) = 1 THEN '98175' ELSE '98176' END AS cse_initrx_flag,
    CASE WHEN COALESCE(x.eeg_24h, 0) = 1 THEN '98175' ELSE '98176' END AS cse_eegmon_flag,
    CASE WHEN COALESCE(x.nimg_72h, 0) = 1 THEN '98175' ELSE '98176' END AS cse_nimg_flag,
    CASE WHEN COALESCE(rp.csf_routine, 0) = 1
            AND COALESCE(rp.csf_bio, 0) = 1
            AND COALESCE(rp.csf_cyto, 0) = 1
            AND COALESCE(rp.csf_patho, 0) = 1 THEN '98175' ELSE '98176' END AS cse_csf_flag,
    CASE WHEN COALESCE(ef.cse_etiol, 0) = 1 THEN '98175' ELSE '98176' END AS cse_etiol_flag,
    CASE WHEN b.discharge_type_code = '136924' THEN '98175' ELSE '98176' END AS cse_dth_flag,
    CASE WHEN COALESCE(d.cse_dx, 0) = 1
            AND (
                COALESCE(d.rcse_desc, 0) = 1
                OR (
                    COALESCE(o.weight_kg, 0) > 0
                    AND (
                        (
                            COALESCE(o.mid_bolus_mg, 0) >= 0.2 * o.weight_kg
                            AND COALESCE(o.mid_pump_rate, 0) >= 0.05 * o.weight_kg
                            AND o.mid_pump_at >= o.mid_bolus_at
                        )
                        OR (
                            COALESCE(o.prop_bolus_mg, 0) >= 2 * o.weight_kg
                            AND COALESCE(o.prop_extra_mg, 0) >= 1 * o.weight_kg
                            AND o.prop_extra_at >= o.prop_bolus_at
                            AND COALESCE(o.prop_pump_rate, 0) >= 1 * o.weight_kg
                            AND o.prop_pump_at >= o.prop_extra_at
                        )
                    )
                )
            )
        THEN '98175' ELSE '98176' END AS rcse_flag,
    CASE WHEN COALESCE(o.has_anes_drug, 0) = 1 THEN '98175' ELSE '98176' END AS rcse_anesrx_flag,
    CASE WHEN COALESCE(o.has_intub_mv, 0) = 1 THEN '98175' ELSE '98176' END AS rcse_intub_flag,
    CASE WHEN b.discharge_type_code = '136924' THEN b.discharge_at END AS death_at,
    CASE WHEN COALESCE(fu.fu30_death, 0) = 1 THEN '98175' ELSE '98176' END AS cse_dth30d_flag,
    '1' AS current_status,
    b.hospital_area_id AS hospital_area_id,
    b.hospital_area_no AS hospital_area_no,
    b.hosp_scope_soid AS hosp_scope_soid,
    b.hospital_soid AS hospital_soid,
    b.sys_soid AS sys_soid,
    0 AS is_del,
    b.created_at AS created_at,
    COALESCE(b.modified_at, b.created_at) AS modified_at,
    'WIN60' AS sys_data_source,
    '0' AS is_sync,
    NOW() AS local_created_at,
    NOW() AS local_modified_at,
    CAST(b.lake_modified_at AS VARCHAR(64)) AS source_table_created_at,
    CAST(NOW() AS VARCHAR(64)) AS local_table_created_at
FROM tmp.tmp_neu_qctag_inp_ep_cse_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_02_dx d
    ON b.source_encounter_id = d.source_encounter_id
    AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_03_surg s
    ON b.source_encounter_id = s.source_encounter_id
    AND b.source_hospital_soid = s.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_04_order o
    ON b.source_encounter_id = o.source_encounter_id
    AND b.source_hospital_soid = o.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_05_exam x
    ON b.source_encounter_id = x.source_encounter_id
    AND b.source_hospital_soid = x.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_06_report rp
    ON b.source_encounter_id = rp.source_encounter_id
    AND b.source_hospital_soid = rp.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec sec
    ON b.source_encounter_id = sec.source_encounter_id
    AND b.source_hospital_soid = sec.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag ef
    ON b.source_encounter_id = ef.source_encounter_id
    AND b.source_hospital_soid = ef.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_10_nursing nu
    ON b.source_encounter_id = nu.source_encounter_id
    AND b.source_hospital_soid = nu.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_11_emg em
    ON b.source_encounter_id = em.source_encounter_id
    AND b.source_hospital_soid = em.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_ep_cse_12_fu fu
    ON b.source_encounter_id = fu.source_encounter_id
    AND b.source_hospital_soid = fu.source_hospital_soid
LEFT JOIN public.value_set surg_type_vs
    ON s.surg_type_code = surg_type_vs.value_id
WHERE
    COALESCE(d.ep_dx, 0) = 1
    OR COALESCE(d.cse_dx, 0) = 1;

CREATE INDEX idx_tmp_neu_qctag_inp_ep_cse_99_final_key
ON tmp.tmp_neu_qctag_inp_ep_cse_99_final
(
    encounter_id,
    sys_soid,
    hosp_scope_soid
);

DELETE FROM public.NEU_QCTAG_INP_EP_CSE t
USING tmp.tmp_neu_qctag_inp_ep_cse_main m
WHERE
    t.encounter_id = m.encounter_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.NEU_QCTAG_INP_EP_CSE
(
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    birth_date,
    gender_code,
    gender_no,
    gender_name,
    record_at,
    dept_id,
    dept_no,
    dept_name,
    admit_at,
    discharge_at,
    surg_start_at,
    surg_end_at,
    surg_oprt_code,
    surg_oprt_no,
    surg_oprt_name,
    surg_type_code,
    surg_type_no,
    surg_type_name,
    seizure_onset_at,
    seizure_control_at,
    ep_diag_confirm_at,
    ep_flag,
    ep_freq_flag,
    ep_3m_aedstd_flag,
    ep_3m_flag,
    ep_aedsae_flag,
    ep_etiex_flag,
    ep_psyscr_flag,
    ep_wca_preg_flag,
    ep_wca_flag,
    ep_ele_surg_flag,
    ep_ele_surg_dth_flag,
    ep_surg_flag,
    ep_surg_comp_flag,
    ep_surg_path_flag,
    ep_surg_aedcont_flag,
    cse_flag,
    cse_ctrl1h_flag,
    cse_initrx_flag,
    cse_eegmon_flag,
    cse_nimg_flag,
    cse_csf_flag,
    cse_etiol_flag,
    cse_dth_flag,
    rcse_flag,
    rcse_anesrx_flag,
    rcse_intub_flag,
    death_at,
    cse_dth30d_flag,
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
    f.encounter_id AS encounter_id, -- 就诊ID
    f.encounter_type_code AS encounter_type_code, -- 就诊类型代码
    f.encounter_type_no AS encounter_type_no, -- 就诊类型编号
    f.encounter_type_name AS encounter_type_name, -- 就诊类型名称
    f.person_id AS person_id, -- 患者ID
    f.full_name AS full_name, -- 患者姓名
    f.birth_date AS birth_date, -- 出生日期
    f.gender_code AS gender_code, -- 性别代码
    f.gender_no AS gender_no, -- 性别编号
    f.gender_name AS gender_name, -- 性别名称
    f.record_at AS record_at, -- 记录时间
    f.dept_id AS dept_id, -- 科室ID
    f.dept_no AS dept_no, -- 科室编号
    f.dept_name AS dept_name, -- 科室名称
    f.admit_at AS admit_at, -- 入院时间
    f.discharge_at AS discharge_at, -- 出院时间
    f.surg_start_at AS surg_start_at, -- 手术开始时间
    f.surg_end_at AS surg_end_at, -- 手术结束时间
    f.surg_oprt_code AS surg_oprt_code, -- 手术操作代码
    f.surg_oprt_no AS surg_oprt_no, -- 手术操作编号
    f.surg_oprt_name AS surg_oprt_name, -- 手术操作名称
    f.surg_type_code AS surg_type_code, -- 手术类型代码
    f.surg_type_no AS surg_type_no, -- 手术类型编号
    f.surg_type_name AS surg_type_name, -- 手术类型名称
    f.seizure_onset_at AS seizure_onset_at, -- 癫痫发作时间
    f.seizure_control_at AS seizure_control_at, -- 癫痫发作控制时间
    f.ep_diag_confirm_at AS ep_diag_confirm_at, -- 癫痫确诊时间
    f.ep_flag AS ep_flag, -- 癫痫病例标志，术语值域：是=98175，否=98176
    f.ep_freq_flag AS ep_freq_flag, -- 癫痫+发作频率记录标志，术语值域：是=98175，否=98176
    f.ep_3m_aedstd_flag AS ep_3m_aedstd_flag, -- 癫痫+确诊3月及以上+抗癫痫药物规范标志，术语值域：是=98175，否=98176
    f.ep_3m_flag AS ep_3m_flag, -- 癫痫+确诊3月及以上标志，术语值域：是=98175，否=98176
    f.ep_aedsae_flag AS ep_aedsae_flag, -- 癫痫+抗癫痫药物严重不良反应标志，术语值域：是=98175，否=98176
    f.ep_etiex_flag AS ep_etiex_flag, -- 癫痫+病因学检查完成标志，术语值域：是=98175，否=98176
    f.ep_psyscr_flag AS ep_psyscr_flag, -- 癫痫+精神行为共患病筛查标志，术语值域：是=98175，否=98176
    f.ep_wca_preg_flag AS ep_wca_preg_flag, -- 癫痫+育龄期女性+妊娠宣教标志，术语值域：是=98175，否=98176
    f.ep_wca_flag AS ep_wca_flag, -- 癫痫+育龄期女性标志，术语值域：是=98175，否=98176
    f.ep_ele_surg_flag AS ep_ele_surg_flag, -- 癫痫+择期+手术标志，术语值域：是=98175，否=98176
    f.ep_ele_surg_dth_flag AS ep_ele_surg_dth_flag, -- 癫痫+择期手术+在院死亡标志，术语值域：是=98175，否=98176
    f.ep_surg_flag AS ep_surg_flag, -- 癫痫+手术标志，术语值域：是=98175，否=98176
    f.ep_surg_comp_flag AS ep_surg_comp_flag, -- 癫痫+手术+术后并发症标志，术语值域：是=98175，否=98176
    f.ep_surg_path_flag AS ep_surg_path_flag, -- 癫痫+手术+术后病理明确标志，术语值域：是=98175，否=98176
    f.ep_surg_aedcont_flag AS ep_surg_aedcont_flag, -- 癫痫+手术+继续抗癫痫药物标志，术语值域：是=98175，否=98176
    f.cse_flag AS cse_flag, -- 惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    f.cse_ctrl1h_flag AS cse_ctrl1h_flag, -- 惊厥性癫痫持续状态+1小时内发作控制标志，术语值域：是=98175，否=98176
    f.cse_initrx_flag AS cse_initrx_flag, -- 惊厥性癫痫持续状态+初始治疗标准方案标志，术语值域：是=98175，否=98176
    f.cse_eegmon_flag AS cse_eegmon_flag, -- 惊厥性癫痫持续状态+入院24小时内脑电监测标志，术语值域：是=98175，否=98176
    f.cse_nimg_flag AS cse_nimg_flag, -- 惊厥性癫痫持续状态+入院72小时内神经影像检查标志，术语值域：是=98175，否=98176
    f.cse_csf_flag AS cse_csf_flag, -- 惊厥性癫痫持续状态+入院72小时内脑脊液检查标志，术语值域：是=98175，否=98176
    f.cse_etiol_flag AS cse_etiol_flag, -- 惊厥性癫痫持续状态+病因明确标志，术语值域：是=98175，否=98176
    f.cse_dth_flag AS cse_dth_flag, -- 惊厥性癫痫持续状态+在院死亡标志，术语值域：是=98175，否=98176
    f.rcse_flag AS rcse_flag, -- 难治性惊厥性癫痫持续状态标志，术语值域：是=98175，否=98176
    f.rcse_anesrx_flag AS rcse_anesrx_flag, -- 难治性惊厥性癫痫持续状态+麻醉药物应用标志，术语值域：是=98175，否=98176
    f.rcse_intub_flag AS rcse_intub_flag, -- 难治性惊厥性癫痫持续状态+气管插管/机械通气标志，术语值域：是=98175，否=98176
    f.death_at AS death_at, -- 死亡时间
    f.cse_dth30d_flag AS cse_dth30d_flag, -- 惊厥性癫痫持续状态+出院30天内死亡标志，术语值域：是=98175，否=98176
    f.current_status AS current_status, -- 当前状态
    f.hospital_area_id AS hospital_area_id, -- 院区ID
    f.hospital_area_no AS hospital_area_no, -- 院区编号
    f.hosp_scope_soid AS hosp_scope_soid, -- 医院范围SOID
    f.hospital_soid AS hospital_soid, -- 医院SOID
    f.sys_soid AS sys_soid, -- 系统SOID
    f.is_del AS is_del, -- 删除标志
    f.created_at AS created_at, -- 创建时间
    f.modified_at AS modified_at, -- 修改时间
    f.sys_data_source AS sys_data_source, -- 系统数据来源
    f.is_sync AS is_sync, -- 同步标志
    f.local_created_at AS local_created_at, -- 本地创建时间
    f.local_modified_at AS local_modified_at, -- 本地修改时间
    f.source_table_created_at AS source_table_created_at, -- 源表创建时间
    f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_neu_qctag_inp_ep_cse_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_99_final;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_12_fu;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_11_emg;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_10_nursing;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_09_emr_flag;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_08_emr_sec;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_07_emr_text;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_06_report;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_05_exam;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_04_order;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_03_surg;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_02_dx;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_01_base;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_ep_cse_main;
