-- ============================================================
-- NEU_QCTAG_INP_CAS 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_CAS
-- 源库: HDW source schema（ods_win60 / ods_sf，按 references/ods-schema-routing.json 路由）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_CAS，第192-248行）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_cas，现场 70 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 行粒度: 一行一次病案首页已提交的住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表严格沿用 ODS_SQL 列指定的表（逐条对应，不做“标准源替换”）:
--   病案首页主表      ods_win60.mahp_dmts_main m
--   病案首页手术表    ods_win60.mahp_dmts_icd_operation io   （CAS_FLAG: operation_no LIKE '00.63%'）
--   病案首页诊断表    ods_win60.mahp_dmts_icd_diagnosis idg  （合并高血压/糖尿病、术后卒中）
--   病案患者表        ods_win60.mahp_dmts_patient pt          （性别、出生日期；ODS_SQL 未涉及人口学字段，用于目标字段落地）
--   病历表单          ods_win60.inpatient_emr_set es          （mRS/Rankin、NCDR、入院记录、手术记录标题）
--   病历段落          ods_win60.inpatient_emr_section sec     （O2 段落名“现病史/既往史”+ 段落文本，用于症状性/无症状性判定）
--   病历内容          ods_win60.inpatient_emr_content ec      （O5 手术记录全文，用于技术成功）
--   护理评估          ods_win60.chart_main cm + ods_win60.nis_chart_base_template tpl（O1 mRS 评估模板）
--   住院医嘱          ods_win60.inp_cli_order co + ods_win60.inp_cli_order_item oi
--   检查报告          ods_win60.medtech_report mr + ods_win60.medtech_ris_report_result rres
--   费用明细          ods_win60.inpatient_bill_detail bill    （O2 保护装置）
--   随访三表          ods_sf.p_visit_plan_patient pp + ods_sf.p_visit_record vr
--     （随访类 ODS_SQL 为 `/`，按指标清单“标签需求”与模板随访三表规则落地）
--   住院就诊主表      ods_win60.inpatient_encounter ie        （仅用于补齐目标 ENCOUNTER_TYPE_* 与随访回连键 biz_role_id，
--                                                            病案首页表无就诊类型字段，不参与任何标签口径）
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   CAS_FLAG            颈动脉支架置入术标志：病案首页手术 operation_no LIKE '00.63%'
--   CAS_PREMRS_FLAG     术前 mRS 评估完成：术前存在 mRS/Rankin 病历表单，或术前护理评估模板含 mRS/Rankin
--   CAS_PREIMG_FLAG     术前颈动脉无创影像完成：颈动脉超声/CTA/MRA 医嘱对应影像报告在手术开始前发布
--   CAS_SYM_FLAG        症状性颈动脉狭窄：入院记录“现病史/既往史”段落文本含“近半年/6个月内短暂性脑缺血/一过性黑矇/脑梗死”
--   CAS_ASYM_FLAG       无症状性颈动脉狭窄：入院记录“现病史/既往史”段落文本不含上述症状表述
--   CAS_SYM_SURIND_FLAG 症状性手术指征符合：影像狭窄度≥70%（超声/TCD/MRA）或 CTA 狭窄＞50%，且术前完成 NCDR 评估
--   CAS_ASYM_SURIND_FLAG 无症状性手术指征符合：影像狭窄度≥70%（超声/TCD/MRA）或 CTA 狭窄＞60%，且术前完成 NCDR 评估
--   CAS_SURIND_FLAG     手术指征符合：上述症状性/无症状性任一成立
--   CAS_PREDRG_FLAG     术前规范化药物治疗：术前双重抗血小板达标且术前他汀用药
--   CAS_PREDAPT_FLAG    术前双重抗血小板：阿司匹林与氯吡格雷术前联合≥4天，或氯吡格雷单次 300/600mg 且术前有阿司匹林
--   CAS_PRESTAT_FLAG    术前他汀类药物治疗：术前存在他汀类医嘱
--   CAS_PROTDEV_FLAG    保护装置使用：费用明细含栓塞保护/滤伞/脑保护/血流逆转等脑保护装置
--   CAS_TECHSUC_FLAG    技术成功：手术记录同时含残余狭窄≤30%与血流分级/mTICI 3级
--   CAS_COMPL_FLAG      术后并发症：术后新发诊断（入院病情=无）命中颈动脉支架并发症关键词
--   CAS_DISDAPT_FLAG    出院双重抗血小板：出院带药同时含阿司匹林与氯吡格雷
--   CAS_DISSTAT_FLAG    出院他汀类药物治疗：出院带药含他汀类
--   CAS_HTN_FLAG        合并高血压：其他诊断（诊断类型 957006）含 I10-I15
--   CAS_HTN_AHTN_FLAG   合并高血压出院降压药：合并高血压且出院带药含降压药
--   CAS_DM_FLAG         合并糖尿病：其他诊断（诊断类型 957006）含 E10-E14
--   CAS_DM_ADM_FLAG     合并糖尿病出院降糖药：合并糖尿病且出院带药含降糖药
--   CAS_STRDTH_FLAG     术后住院期间卒中和死亡：出院诊断 I60-I64 且入院病情=无（64642），或离院方式=死亡（136924）
--   CAS_FU30_FLAG / CAS_FU1Y_FLAG                 随访三表在术后 30 天 / 365 天内完成随访
--   CAS_FU30_STRDTH_FLAG / CAS_FU1Y_IPSSTK_FLAG   随访记录文本命中卒中/死亡或同侧缺血性卒中表述
-- ============================================================
-- 口径说明:
-- 1. 统计期: 指标统计时间为出院时间，ODS_SQL 用 2026-01-01 至 2027-01-01 固定区间。本抽取为增量取数，
--    不在抽取阶段裁剪统计期，出院时间已落入 DISCHARGE_AT，由 BI 按分析期汇总。
-- 2. 病案口径保留: 主口径限定 mahp_status = 958566（病案室已提交）与 is_del = 0，与 ODS_SQL 一致。
-- 3. 其他诊断取 mahp_dmts_icd_diagnosis.diagnosis_type_code = 957006；出院诊断取 957005/957006。
-- 4. 入院病情=无取 admission_condition_code = 64642，离院方式=死亡取 mahp_dmts_main.discharge_type_code = 136924。
-- 5. 手术类型: 目标值域 97776，病案 days_urgery_flag = 1 记 399623259（日间手术），
--    emergency_operation_flag = 1 记 138380（急诊手术），其余记 138378（择期手术）。
-- 6. 术前窗口一律以本次 CAS 病案手术最早 operation_start_at（为空时取 operation_performed_at）为基准。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_main
(
    source_mahp_dmts_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    encounter_id varchar(64),
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_main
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
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.encounter_id = es.encounter_id
    AND m.hospital_soid = es.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inpatient_emr_section sec
    ON m.encounter_id = sec.encounter_id
    AND m.hospital_soid = sec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    sec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.encounter_id = ec.encounter_id
    AND m.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        cm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR tpl.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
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
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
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
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        mr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR rres.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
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
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON m.encounter_id = bill.encounter_id
    AND m.hospital_soid = bill.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    bill.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON ie.biz_role_id = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    );

CREATE INDEX idx_tmp_neu_qctag_inp_cas_main_key
ON tmp.tmp_neu_qctag_inp_cas_main
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_01_base
(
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
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    lake_modified_at timestamp,
    created_at timestamp,
    modified_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_01_base
(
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
    mm.discharged_date AS record_at,
    CAST(mm.discharged_dept_id AS VARCHAR(64)) AS dept_id,
    mm.discharged_dept_no AS dept_no,
    mm.discharged_dept_name AS dept_name,
    COALESCE(mm.admitted_at, mm.admitted_date) AS admit_at,
    mm.discharged_date AS discharge_at,
    CAST(mm.discharge_type_code AS VARCHAR(64)) AS discharge_type_code,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_id,
    CAST(mm.hospital_area_id AS VARCHAR(64)) AS hospital_area_no,
    m.hospital_soid AS hospital_soid,
    m.hosp_scope_soid AS hosp_scope_soid,
    m.sys_soid AS sys_soid,
    mm.lake_modified_at AS lake_modified_at,
    COALESCE(mm.created_at, mm.lake_modified_at) AS created_at,
    COALESCE(mm.modified_at, mm.lake_modified_at) AS modified_at
FROM tmp.tmp_neu_qctag_inp_cas_main m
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

CREATE INDEX idx_tmp_neu_qctag_inp_cas_01_base_key
ON tmp.tmp_neu_qctag_inp_cas_01_base
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_02_diag;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_02_diag
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    diag_htn integer,
    diag_dm integer,
    diag_postop_stroke integer,
    diag_compl integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_02_diag
(
    source_encounter_id,
    source_hospital_soid,
    diag_htn,
    diag_dm,
    diag_postop_stroke,
    diag_compl
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN idg.diagnosis_type_code = 957006 AND idg.diagnosis_no ~ '^(I10|I11|I12|I13|I15)' THEN 1 ELSE 0 END) AS diag_htn,
    MAX(CASE WHEN idg.diagnosis_type_code = 957006 AND idg.diagnosis_no ~ '^(E10|E11|E12|E13|E14)' THEN 1 ELSE 0 END) AS diag_dm,
    MAX(CASE WHEN idg.diagnosis_type_code IN (957005, 957006) AND idg.diagnosis_no ~ '^(I60|I61|I62|I63|I64)' AND idg.admission_condition_code = 64642 THEN 1 ELSE 0 END) AS diag_postop_stroke,
    MAX(CASE WHEN idg.diagnosis_type_code IN (957005, 957006) AND idg.admission_condition_code = 64642 AND idg.diagnosis_name ~ '穿刺点|穿刺部位|血肿|假性动脉瘤|动静脉瘘|夹层|支架内血栓|支架血栓|血管痉挛|过度灌注|造影剂肾病|对比剂肾病|脑出血|颅内出血|缺血性卒中|脑梗死|心肌梗死|心律失常|迷走反射' THEN 1 ELSE 0 END) AS diag_compl
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis idg
    ON m.source_mahp_dmts_id = idg.mahp_dmts_id
    AND m.source_hospital_soid = idg.hospital_soid
WHERE
    COALESCE(idg.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_02_diag_key
ON tmp.tmp_neu_qctag_inp_cas_02_diag
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_03_surg;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_03_surg
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    mahp_dmts_icd_operation_id numeric,
    surg_start_at timestamp,
    surg_end_at timestamp,
    surg_oprt_code varchar(64),
    surg_oprt_no varchar(128),
    surg_oprt_name varchar(256),
    day_surgery_flag numeric,
    emergency_flag numeric,
    is_cas integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_03_surg
(
    source_encounter_id,
    source_hospital_soid,
    mahp_dmts_icd_operation_id,
    surg_start_at,
    surg_end_at,
    surg_oprt_code,
    surg_oprt_no,
    surg_oprt_name,
    day_surgery_flag,
    emergency_flag,
    is_cas
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    io.mahp_dmts_icd_operation_id,
    COALESCE(io.operation_start_at, io.operation_performed_at) AS surg_start_at,
    io.operation_end_at AS surg_end_at,
    CAST(io.mahp_dmts_icd_operation_id AS VARCHAR(64)) AS surg_oprt_code,
    io.operation_no AS surg_oprt_no,
    io.operation_name AS surg_oprt_name,
    io.days_urgery_flag AS day_surgery_flag,
    io.emergency_operation_flag AS emergency_flag,
    CASE WHEN COALESCE(io.operation_no, '') LIKE '00.63%' THEN 1 ELSE 0 END AS is_cas
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
    ON m.source_mahp_dmts_id = io.mahp_dmts_id
    AND m.source_hospital_soid = io.hospital_soid
WHERE
    COALESCE(io.is_del, 0) = 0;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_03_surg_key
ON tmp.tmp_neu_qctag_inp_cas_03_surg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_04_surg_cas;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_04_surg_cas
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    surg_start_at timestamp,
    surg_end_at timestamp,
    surg_oprt_code varchar(64),
    surg_oprt_no varchar(128),
    surg_oprt_name varchar(256),
    surg_type_code varchar(64),
    cas_surg_cnt integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_04_surg_cas
(
    source_encounter_id,
    source_hospital_soid,
    surg_start_at,
    surg_end_at,
    surg_oprt_code,
    surg_oprt_no,
    surg_oprt_name,
    surg_type_code,
    cas_surg_cnt
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(s.surg_start_at) AS surg_start_at,
    MAX(s.surg_end_at) AS surg_end_at,
    (ARRAY_AGG(s.surg_oprt_code ORDER BY s.surg_start_at, s.mahp_dmts_icd_operation_id))[1] AS surg_oprt_code,
    (ARRAY_AGG(s.surg_oprt_no ORDER BY s.surg_start_at, s.mahp_dmts_icd_operation_id))[1] AS surg_oprt_no,
    (ARRAY_AGG(s.surg_oprt_name ORDER BY s.surg_start_at, s.mahp_dmts_icd_operation_id))[1] AS surg_oprt_name,
    CASE
        WHEN MAX(CASE WHEN s.day_surgery_flag = 1 THEN 1 ELSE 0 END) = 1 THEN '399623259'
        WHEN MAX(CASE WHEN s.emergency_flag = 1 THEN 1 ELSE 0 END) = 1 THEN '138380'
        ELSE '138378'
    END AS surg_type_code,
    COUNT(*) AS cas_surg_cnt
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN tmp.tmp_neu_qctag_inp_cas_03_surg s
    ON m.source_encounter_id = s.source_encounter_id
    AND m.source_hospital_soid = s.source_hospital_soid
WHERE
    s.is_cas = 1
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_04_surg_cas_key
ON tmp.tmp_neu_qctag_inp_cas_04_surg_cas
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_05_order;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_05_order
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    ord_aspr_4d integer,
    ord_clop_4d integer,
    ord_clop_ld integer,
    ord_aspr_any integer,
    ord_prestat integer,
    ord_dis_aspr integer,
    ord_dis_clop integer,
    ord_dis_statin integer,
    ord_dis_ahtn integer,
    ord_dis_adm integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_05_order
(
    source_encounter_id,
    source_hospital_soid,
    ord_aspr_4d,
    ord_clop_4d,
    ord_clop_ld,
    ord_aspr_any,
    ord_prestat,
    ord_dis_aspr,
    ord_dis_clop,
    ord_dis_statin,
    ord_dis_ahtn,
    ord_dis_adm
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') ~ '阿司匹林'
            AND co.start_at <= sc.surg_start_at - INTERVAL '4 day'
            AND co.terminated_at IS NOT NULL
            AND DATE_TRUNC('day', co.terminated_at) - DATE_TRUNC('day', co.start_at) >= INTERVAL '4 day'
        THEN 1 ELSE 0 END) AS ord_aspr_4d,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') ~ '氯吡格雷'
            AND co.start_at <= sc.surg_start_at - INTERVAL '4 day'
            AND co.terminated_at IS NOT NULL
            AND DATE_TRUNC('day', co.terminated_at) - DATE_TRUNC('day', co.start_at) >= INTERVAL '4 day'
        THEN 1 ELSE 0 END) AS ord_clop_4d,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') ~ '氯吡格雷'
            AND (CASE WHEN dose_vs.value_desc = 'mg' THEN oi.dose WHEN dose_vs.value_desc = 'g' THEN oi.dose * 1000 END) IN (300, 600)
            AND co.start_at < sc.surg_start_at
        THEN 1 ELSE 0 END) AS ord_clop_ld,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') ~ '阿司匹林'
            AND co.start_at < sc.surg_start_at
        THEN 1 ELSE 0 END) AS ord_aspr_any,
    MAX(CASE
        WHEN COALESCE(oi.order_item_content, '') ~ '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
            AND co.start_at <= sc.surg_start_at
        THEN 1 ELSE 0 END) AS ord_prestat,
    MAX(CASE
        WHEN co.cli_order_scenario_code = 399201295
            AND COALESCE(oi.order_item_content, '') ~ '阿司匹林'
        THEN 1 ELSE 0 END) AS ord_dis_aspr,
    MAX(CASE
        WHEN co.cli_order_scenario_code = 399201295
            AND COALESCE(oi.order_item_content, '') ~ '氯吡格雷'
        THEN 1 ELSE 0 END) AS ord_dis_clop,
    MAX(CASE
        WHEN co.cli_order_scenario_code = 399201295
            AND COALESCE(oi.order_item_content, '') ~ '阿托伐他汀|瑞舒伐他汀|氟伐他汀|洛伐他汀|匹伐他汀|普伐他汀|辛伐他汀'
        THEN 1 ELSE 0 END) AS ord_dis_statin,
    MAX(CASE
        WHEN co.cli_order_scenario_code = 399201295
            AND COALESCE(oi.order_item_content, '') ~ '氨氯地平|左旋氨氯地平|硝苯地平|非洛地平|尼群地平|拉西地平|尼卡地平|依那普利|贝那普利|培哚普利|福辛普利|雷米普利|卡托普利|缬沙坦|氯沙坦|厄贝沙坦|替米沙坦|奥美沙坦|氢氯噻嗪|吲达帕胺|呋塞米|螺内酯|美托洛尔|比索洛尔|阿替洛尔|卡维地洛|拉贝洛尔|特拉唑嗪|多沙唑嗪|可乐定|乌拉地尔|硝酸甘油|缬沙坦氨氯地平|厄贝沙坦氢氯噻嗪|氯沙坦钾氢氯噻嗪|培哚普利氨氯地平|氨氯地平贝那普利|缬沙坦氢氯噻嗪|替米沙坦氢氯噻嗪'
        THEN 1 ELSE 0 END) AS ord_dis_ahtn,
    MAX(CASE
        WHEN co.cli_order_scenario_code = 399201295
            AND COALESCE(oi.order_item_content, '') ~ '二甲双胍|格华止|美迪康|迪化糖锭|格列美脲|格列齐特|格列吡嗪|格列喹酮|格列本脲|瑞格列奈|那格列奈|米格列奈|阿卡波糖|伏格列波糖|米格列醇|拜唐苹|卡博平|吡格列酮|罗格列酮|西格列汀|沙格列汀|维格列汀|利格列汀|阿格列汀|达格列净|恩格列净|卡格列净|艾托格列净|司美格鲁肽|利拉鲁肽|度拉糖肽|艾塞那肽|贝那鲁肽|洛塞那肽|胰岛素|诺和锐|诺和灵|诺和达|优泌乐|优泌林|来得时|长秀霖|诺和平'
        THEN 1 ELSE 0 END) AS ord_dis_adm
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
    ON m.source_encounter_id = sc.source_encounter_id
    AND m.source_hospital_soid = sc.source_hospital_soid
LEFT JOIN public.value_set dose_vs
    ON CAST(oi.dose_unit_code AS VARCHAR) = dose_vs.value_id
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
    AND COALESCE(co.cli_order_status, 0) <> 98440
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_05_order_key
ON tmp.tmp_neu_qctag_inp_cas_05_order
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_06_img;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_06_img
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    img_preimg integer,
    img_a_sten70 integer,
    img_b_sten50 integer,
    img_b_sten60 integer,
    stenosis_rate numeric
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_06_img
(
    source_encounter_id,
    source_hospital_soid,
    img_preimg,
    img_a_sten70,
    img_b_sten50,
    img_b_sten60,
    stenosis_rate
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN (COALESCE(oi.order_item_content, '') ~ '颈.*(血管|动脉).*(超声|彩超|多普勒)|颈.*(CTA|CT.*血管成像|CT.*显像)|颈.*(MRA|磁共振.*血管|核磁.*血管)') AND mr.release_at <= sc.surg_start_at THEN 1 ELSE 0 END) AS img_preimg,
    MAX(CASE WHEN (COALESCE(mr.exam_position, '') ~ '多普勒|多普勒超声|TCD|磁共振血管造影|MRA' OR COALESCE(oi.order_item_content, '') ~ '多普勒|多普勒超声|TCD|磁共振血管造影|MRA') AND (COALESCE(rres.exam_result, '') ~ '颈动脉狭窄度[^0-9]{0,5}(≥|＞=|大于等于|＞|大于)[^0-9]{0,5}70' OR COALESCE(rres.exam_result, '') ~ '颈动脉狭窄度[^0-9]{0,5}([7-9][0-9]|100)') AND mr.release_at <= sc.surg_start_at THEN 1 ELSE 0 END) AS img_a_sten70,
    MAX(CASE WHEN (COALESCE(mr.exam_position, '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)' OR COALESCE(oi.order_item_content, '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)') AND (COALESCE(rres.exam_result, '') ~ '狭窄程度[^0-9]{0,5}(＞|大于)[^0-9]{0,5}50' OR COALESCE(rres.exam_result, '') ~ '狭窄程度[^0-9]{0,5}([5-9][0-9]|100)') AND mr.release_at <= sc.surg_start_at THEN 1 ELSE 0 END) AS img_b_sten50,
    MAX(CASE WHEN (COALESCE(mr.exam_position, '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)' OR COALESCE(oi.order_item_content, '') ~ '颈动脉.*(血管造影报告|CT血管造影|CTA)') AND (COALESCE(rres.exam_result, '') ~ '狭窄程度[^0-9]{0,5}(＞|大于)[^0-9]{0,5}60' OR COALESCE(rres.exam_result, '') ~ '狭窄程度[^0-9]{0,5}([6-9][0-9]|100)') AND mr.release_at <= sc.surg_start_at THEN 1 ELSE 0 END) AS img_b_sten60,
    MAX(CASE WHEN mr.release_at <= sc.surg_start_at THEN CAST(SUBSTRING(COALESCE(rres.exam_result, '') FROM '狭窄[^0-9]{0,10}([0-9]{1,3})[ ]*%') AS NUMERIC) END) AS stenosis_rate
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
INNER JOIN ods_win60.medtech_report mr
    ON co.cli_order_requisition_no = mr.ext_medtech_rpt_assoc_no
INNER JOIN ods_win60.medtech_ris_report_result rres
    ON mr.medtech_rpt_id = rres.medtech_rpt_id
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
    ON m.source_encounter_id = sc.source_encounter_id
    AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
    AND COALESCE(co.cli_order_status, 0) <> 98440
    AND COALESCE(mr.is_del, 0) = 0
    AND COALESCE(rres.is_del, 0) = 0
    AND mr.medtech_rpt_status IN (436610, 867698)
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_06_img_key
ON tmp.tmp_neu_qctag_inp_cas_06_img
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_07_emrset;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_07_emrset
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    emr_mrs_eval integer,
    emr_ncdr integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_07_emrset
(
    source_encounter_id,
    source_hospital_soid,
    emr_mrs_eval,
    emr_ncdr
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE
        WHEN es.inp_emr_set_title ~ 'mRS评分|改良Rankin评分量表|Rankin'
            AND es.first_emr_set_submit_at < sc.surg_start_at
        THEN 1 ELSE 0 END) AS emr_mrs_eval,
    MAX(CASE
        WHEN es.inp_emr_set_title ~ 'NCDR'
            AND es.first_emr_set_submit_at <= sc.surg_start_at
        THEN 1 ELSE 0 END) AS emr_ncdr
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_encounter_id = es.encounter_id
    AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
    ON m.source_encounter_id = sc.source_encounter_id
    AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
    COALESCE(es.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_07_emrset_key
ON tmp.tmp_neu_qctag_inp_cas_07_emrset
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_08_section;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_08_section
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    emr_section_cnt integer,
    emr_sym_cnt integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_08_section
(
    source_encounter_id,
    source_hospital_soid,
    emr_section_cnt,
    emr_sym_cnt
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    COUNT(CASE
        WHEN es.inp_emr_set_title LIKE '%入院记录%'
            AND sec.inp_emr_section_name ~ '现病史|既往史'
        THEN 1 END) AS emr_section_cnt,
    COUNT(CASE
        WHEN es.inp_emr_set_title LIKE '%入院记录%'
            AND sec.inp_emr_section_name ~ '现病史|既往史'
            AND COALESCE(sec.inp_emr_section_plain_text, '') ~ '(近半年|6个月内).*(短暂性脑缺血|一过性黑矇|脑梗死)'
        THEN 1 END) AS emr_sym_cnt
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_encounter_id = es.encounter_id
    AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_section sec
    ON es.inp_emr_set_id = sec.inp_emr_set_id
WHERE
    COALESCE(es.is_del, 0) = 0
    AND COALESCE(sec.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_08_section_key
ON tmp.tmp_neu_qctag_inp_cas_08_section
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_09_content;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_09_content
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    mrs_score numeric,
    emr_techsuc integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_09_content
(
    source_encounter_id,
    source_hospital_soid,
    mrs_score,
    emr_techsuc
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE
        WHEN es.inp_emr_set_title ~ 'mRS评分|改良Rankin评分量表|Rankin'
            AND es.first_emr_set_submit_at < sc.surg_start_at
        THEN COALESCE(
            CAST(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM 'mRS[^0-9]{0,12}([0-6])[ ]*分') AS NUMERIC),
            CAST(SUBSTRING(COALESCE(ec.inp_emr_content_plain_text, '') FROM 'Rankin[^0-9]{0,12}([0-6])[ ]*分') AS NUMERIC)
        )
        END) AS mrs_score,
    MAX(CASE
        WHEN es.inp_emr_set_title ~ '手术记录'
            AND (
                COALESCE(ec.inp_emr_content_plain_text, '') ~ '残余狭窄[^0-9]{0,5}(≤|＜＝|小于等于)[^0-9]{0,5}30'
                OR COALESCE(ec.inp_emr_content_plain_text, '') ~ '残余狭窄[^0-9]{0,5}([0-9]|[12][0-9]|30)([^0-9]|$)'
            )
            AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '(血流分级|mTICI)[^0-9]{0,5}(3|Ⅲ|III)'
        THEN 1 ELSE 0 END) AS emr_techsuc
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_encounter_id = es.encounter_id
    AND m.source_hospital_soid = es.hospital_soid
INNER JOIN ods_win60.inpatient_emr_content ec
    ON es.inp_emr_set_id = ec.inp_emr_set_id
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
    ON m.source_encounter_id = sc.source_encounter_id
    AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
    COALESCE(es.is_del, 0) = 0
    AND COALESCE(ec.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_09_content_key
ON tmp.tmp_neu_qctag_inp_cas_09_content
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_10_chart;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_10_chart
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    chart_mrs_eval integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_10_chart
(
    source_encounter_id,
    source_hospital_soid,
    chart_mrs_eval
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE
        WHEN tpl.chart_template_name ~ 'mRS评分|改良Rankin评分量表|Rankin'
            AND cm.chart_main_at < sc.surg_start_at
        THEN 1 ELSE 0 END) AS chart_mrs_eval
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.chart_main cm
    ON m.source_encounter_id = cm.encounter_id
    AND m.source_hospital_soid = cm.hospital_soid
INNER JOIN ods_win60.nis_chart_base_template tpl
    ON cm.chart_template_id = tpl.chart_template_id
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
    ON m.source_encounter_id = sc.source_encounter_id
    AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
    COALESCE(cm.is_del, 0) = 0
    AND COALESCE(tpl.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_10_chart_key
ON tmp.tmp_neu_qctag_inp_cas_10_chart
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_11_bill;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_11_bill
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    bill_protdev integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_11_bill
(
    source_encounter_id,
    source_hospital_soid,
    bill_protdev
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE
        WHEN COALESCE(bill.billing_resource_name, '') ~ '栓塞.*保护|血栓.*保护|脑.*保护|保护伞|滤伞|栓子.*保护|球囊.*导引导管|血流.*逆转|逆转流'
        THEN 1 ELSE 0 END) AS bill_protdev
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_bill_detail bill
    ON m.source_encounter_id = bill.encounter_id
    AND m.source_hospital_soid = bill.hospital_soid
WHERE
    COALESCE(bill.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_11_bill_key
ON tmp.tmp_neu_qctag_inp_cas_11_bill
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_12_fu;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_12_fu
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    fu30_at timestamp,
    fu1y_at timestamp,
    fu30_event integer,
    fu30_ipsstk integer,
    fu1y_ipsstk integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_cas_12_fu
(
    source_encounter_id,
    source_hospital_soid,
    fu30_at,
    fu1y_at,
    fu30_event,
    fu30_ipsstk,
    fu1y_ipsstk
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(CASE WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1 AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '30 day' THEN COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) END) AS fu30_at,
    MIN(CASE WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1 AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '365 day' THEN COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) END) AS fu1y_at,
    MAX(CASE WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1 AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '30 day' AND (COALESCE(vr.remark, '') || ' ' || COALESCE(pp.remark, '')) ~ '卒中|脑梗|死亡' THEN 1 ELSE 0 END) AS fu30_event,
    MAX(CASE WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1 AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '30 day' AND (COALESCE(vr.remark, '') || ' ' || COALESCE(pp.remark, '')) ~ '(同侧|靶血管)[^，。；]{0,12}(缺血性?卒中|脑梗死|脑梗)|缺血性卒中' THEN 1 ELSE 0 END) AS fu30_ipsstk,
    MAX(CASE WHEN COALESCE(vr.exec_status, pp.exec_status, 0) = 1 AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) >= sc.surg_start_at AND COALESCE(CAST(vr.visit_date AS TIMESTAMP), pp.actual_visit_date, CAST(pp.visit_date AS TIMESTAMP)) < sc.surg_start_at + INTERVAL '365 day' AND (COALESCE(vr.remark, '') || ' ' || COALESCE(pp.remark, '')) ~ '(同侧|靶血管)[^，。；]{0,12}(缺血性?卒中|脑梗死|脑梗)|缺血性卒中' THEN 1 ELSE 0 END) AS fu1y_ipsstk
FROM tmp.tmp_neu_qctag_inp_cas_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON ie.biz_role_id = pp.biz_patid
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
    ON m.source_encounter_id = sc.source_encounter_id
    AND m.source_hospital_soid = sc.source_hospital_soid
WHERE
    COALESCE(pp.is_delete, 0) = 0
    AND COALESCE(vr.is_delete, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_12_fu_key
ON tmp.tmp_neu_qctag_inp_cas_12_fu
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_cas_99_final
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
    mrs_pre_score numeric,
    stenosis_rate numeric,
    cas_flag varchar(8),
    cas_premrs_flag varchar(8),
    cas_preimg_flag varchar(8),
    cas_surind_flag varchar(8),
    cas_asym_surind_flag varchar(8),
    cas_asym_flag varchar(8),
    cas_sym_surind_flag varchar(8),
    cas_sym_flag varchar(8),
    cas_predrg_flag varchar(8),
    cas_predapt_flag varchar(8),
    cas_prestat_flag varchar(8),
    cas_protdev_flag varchar(8),
    cas_techsuc_flag varchar(8),
    cas_compl_flag varchar(8),
    cas_disdapt_flag varchar(8),
    cas_disstat_flag varchar(8),
    cas_htn_ahtn_flag varchar(8),
    cas_htn_flag varchar(8),
    cas_dm_adm_flag varchar(8),
    cas_dm_flag varchar(8),
    cas_strdth_flag varchar(8),
    death_at timestamp,
    followup_30d_at timestamp,
    cas_fu30_flag varchar(8),
    cas_fu30_strdth_flag varchar(8),
    cas_fu30_ipsstk_flag varchar(8),
    followup_1y_at timestamp,
    cas_fu1y_flag varchar(8),
    cas_fu1y_ipsstk_flag varchar(8),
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

INSERT INTO tmp.tmp_neu_qctag_inp_cas_99_final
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
    mrs_pre_score,
    stenosis_rate,
    cas_flag,
    cas_premrs_flag,
    cas_preimg_flag,
    cas_surind_flag,
    cas_asym_surind_flag,
    cas_asym_flag,
    cas_sym_surind_flag,
    cas_sym_flag,
    cas_predrg_flag,
    cas_predapt_flag,
    cas_prestat_flag,
    cas_protdev_flag,
    cas_techsuc_flag,
    cas_compl_flag,
    cas_disdapt_flag,
    cas_disstat_flag,
    cas_htn_ahtn_flag,
    cas_htn_flag,
    cas_dm_adm_flag,
    cas_dm_flag,
    cas_strdth_flag,
    death_at,
    followup_30d_at,
    cas_fu30_flag,
    cas_fu30_strdth_flag,
    cas_fu30_ipsstk_flag,
    followup_1y_at,
    cas_fu1y_flag,
    cas_fu1y_ipsstk_flag,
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
    sc.surg_start_at AS surg_start_at,
    sc.surg_end_at AS surg_end_at,
    sc.surg_oprt_code AS surg_oprt_code,
    sc.surg_oprt_no AS surg_oprt_no,
    sc.surg_oprt_name AS surg_oprt_name,
    sc.surg_type_code AS surg_type_code,
    surg_type_vs.value_no AS surg_type_no,
    surg_type_vs.value_desc AS surg_type_name,
    ec.mrs_score AS mrs_pre_score,
    im.stenosis_rate AS stenosis_rate,
    CASE WHEN COALESCE(sc.cas_surg_cnt, 0) >= 1 THEN '98175' ELSE '98176' END AS cas_flag,
    CASE WHEN COALESCE(es.emr_mrs_eval, 0) = 1 OR COALESCE(ch.chart_mrs_eval, 0) = 1 THEN '98175' ELSE '98176' END AS cas_premrs_flag,
    CASE WHEN COALESCE(im.img_preimg, 0) = 1 THEN '98175' ELSE '98176' END AS cas_preimg_flag,
    CASE WHEN (
            COALESCE(sec.emr_sym_cnt, 0) >= 1
            AND COALESCE(es.emr_ncdr, 0) = 1
            AND (COALESCE(im.img_a_sten70, 0) = 1 OR COALESCE(im.img_b_sten50, 0) = 1)
        )
        OR (
            (COALESCE(sec.emr_section_cnt, 0) >= 1 AND COALESCE(sec.emr_sym_cnt, 0) = 0)
            AND COALESCE(es.emr_ncdr, 0) = 1
            AND (COALESCE(im.img_a_sten70, 0) = 1 OR COALESCE(im.img_b_sten60, 0) = 1)
        )
        THEN '98175' ELSE '98176' END AS cas_surind_flag,
    CASE WHEN (COALESCE(sec.emr_section_cnt, 0) >= 1 AND COALESCE(sec.emr_sym_cnt, 0) = 0)
            AND COALESCE(es.emr_ncdr, 0) = 1
            AND (COALESCE(im.img_a_sten70, 0) = 1 OR COALESCE(im.img_b_sten60, 0) = 1)
        THEN '98175' ELSE '98176' END AS cas_asym_surind_flag,
    CASE WHEN (COALESCE(sec.emr_section_cnt, 0) >= 1 AND COALESCE(sec.emr_sym_cnt, 0) = 0) THEN '98175' ELSE '98176' END AS cas_asym_flag,
    CASE WHEN COALESCE(sec.emr_sym_cnt, 0) >= 1
            AND COALESCE(es.emr_ncdr, 0) = 1
            AND (COALESCE(im.img_a_sten70, 0) = 1 OR COALESCE(im.img_b_sten50, 0) = 1)
        THEN '98175' ELSE '98176' END AS cas_sym_surind_flag,
    CASE WHEN COALESCE(sec.emr_sym_cnt, 0) >= 1 THEN '98175' ELSE '98176' END AS cas_sym_flag,
    CASE WHEN (
            (COALESCE(od.ord_aspr_4d, 0) = 1 AND COALESCE(od.ord_clop_4d, 0) = 1)
            OR (COALESCE(od.ord_clop_ld, 0) = 1 AND COALESCE(od.ord_aspr_any, 0) = 1)
        ) AND COALESCE(od.ord_prestat, 0) = 1
        THEN '98175' ELSE '98176' END AS cas_predrg_flag,
    CASE WHEN (
            COALESCE(od.ord_aspr_4d, 0) = 1 AND COALESCE(od.ord_clop_4d, 0) = 1
        ) OR (
            COALESCE(od.ord_clop_ld, 0) = 1 AND COALESCE(od.ord_aspr_any, 0) = 1
        )
        THEN '98175' ELSE '98176' END AS cas_predapt_flag,
    CASE WHEN COALESCE(od.ord_prestat, 0) = 1 THEN '98175' ELSE '98176' END AS cas_prestat_flag,
    CASE WHEN COALESCE(bl.bill_protdev, 0) = 1 THEN '98175' ELSE '98176' END AS cas_protdev_flag,
    CASE WHEN COALESCE(ec.emr_techsuc, 0) = 1 THEN '98175' ELSE '98176' END AS cas_techsuc_flag,
    CASE WHEN COALESCE(d.diag_compl, 0) = 1 THEN '98175' ELSE '98176' END AS cas_compl_flag,
    CASE WHEN COALESCE(od.ord_dis_aspr, 0) = 1 AND COALESCE(od.ord_dis_clop, 0) = 1 THEN '98175' ELSE '98176' END AS cas_disdapt_flag,
    CASE WHEN COALESCE(od.ord_dis_statin, 0) = 1 THEN '98175' ELSE '98176' END AS cas_disstat_flag,
    CASE WHEN COALESCE(d.diag_htn, 0) = 1 AND COALESCE(od.ord_dis_ahtn, 0) = 1 THEN '98175' ELSE '98176' END AS cas_htn_ahtn_flag,
    CASE WHEN COALESCE(d.diag_htn, 0) = 1 THEN '98175' ELSE '98176' END AS cas_htn_flag,
    CASE WHEN COALESCE(d.diag_dm, 0) = 1 AND COALESCE(od.ord_dis_adm, 0) = 1 THEN '98175' ELSE '98176' END AS cas_dm_adm_flag,
    CASE WHEN COALESCE(d.diag_dm, 0) = 1 THEN '98175' ELSE '98176' END AS cas_dm_flag,
    CASE WHEN COALESCE(d.diag_postop_stroke, 0) = 1
            OR b.discharge_type_code = '136924'
        THEN '98175' ELSE '98176' END AS cas_strdth_flag,
    CASE WHEN b.discharge_type_code = '136924' THEN b.discharge_at END AS death_at,
    fu.fu30_at AS followup_30d_at,
    CASE WHEN fu.fu30_at IS NOT NULL THEN '98175' ELSE '98176' END AS cas_fu30_flag,
    CASE WHEN fu.fu30_at IS NOT NULL AND COALESCE(fu.fu30_event, 0) = 1 THEN '98175' ELSE '98176' END AS cas_fu30_strdth_flag,
    CASE WHEN fu.fu30_at IS NOT NULL AND COALESCE(fu.fu30_ipsstk, 0) = 1 THEN '98175' ELSE '98176' END AS cas_fu30_ipsstk_flag,
    fu.fu1y_at AS followup_1y_at,
    CASE WHEN fu.fu1y_at IS NOT NULL THEN '98175' ELSE '98176' END AS cas_fu1y_flag,
    CASE WHEN fu.fu1y_at IS NOT NULL AND COALESCE(fu.fu1y_ipsstk, 0) = 1 THEN '98175' ELSE '98176' END AS cas_fu1y_ipsstk_flag,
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
FROM tmp.tmp_neu_qctag_inp_cas_01_base b
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_02_diag d
    ON b.source_encounter_id = d.source_encounter_id
    AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_04_surg_cas sc
    ON b.source_encounter_id = sc.source_encounter_id
    AND b.source_hospital_soid = sc.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_05_order od
    ON b.source_encounter_id = od.source_encounter_id
    AND b.source_hospital_soid = od.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_06_img im
    ON b.source_encounter_id = im.source_encounter_id
    AND b.source_hospital_soid = im.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_07_emrset es
    ON b.source_encounter_id = es.source_encounter_id
    AND b.source_hospital_soid = es.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_08_section sec
    ON b.source_encounter_id = sec.source_encounter_id
    AND b.source_hospital_soid = sec.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_09_content ec
    ON b.source_encounter_id = ec.source_encounter_id
    AND b.source_hospital_soid = ec.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_10_chart ch
    ON b.source_encounter_id = ch.source_encounter_id
    AND b.source_hospital_soid = ch.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_11_bill bl
    ON b.source_encounter_id = bl.source_encounter_id
    AND b.source_hospital_soid = bl.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_cas_12_fu fu
    ON b.source_encounter_id = fu.source_encounter_id
    AND b.source_hospital_soid = fu.source_hospital_soid
LEFT JOIN public.value_set surg_type_vs
    ON CAST(sc.surg_type_code AS VARCHAR) = surg_type_vs.value_id;

CREATE INDEX idx_tmp_neu_qctag_inp_cas_99_final_key
ON tmp.tmp_neu_qctag_inp_cas_99_final
(
    encounter_id,
    sys_soid,
    hosp_scope_soid
);

DELETE FROM public.NEU_QCTAG_INP_CAS t
USING tmp.tmp_neu_qctag_inp_cas_main m
WHERE
    t.encounter_id = m.encounter_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.NEU_QCTAG_INP_CAS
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
    mrs_pre_score,
    stenosis_rate,
    cas_flag,
    cas_premrs_flag,
    cas_preimg_flag,
    cas_surind_flag,
    cas_asym_surind_flag,
    cas_asym_flag,
    cas_sym_surind_flag,
    cas_sym_flag,
    cas_predrg_flag,
    cas_predapt_flag,
    cas_prestat_flag,
    cas_protdev_flag,
    cas_techsuc_flag,
    cas_compl_flag,
    cas_disdapt_flag,
    cas_disstat_flag,
    cas_htn_ahtn_flag,
    cas_htn_flag,
    cas_dm_adm_flag,
    cas_dm_flag,
    cas_strdth_flag,
    death_at,
    followup_30d_at,
    cas_fu30_flag,
    cas_fu30_strdth_flag,
    cas_fu30_ipsstk_flag,
    followup_1y_at,
    cas_fu1y_flag,
    cas_fu1y_ipsstk_flag,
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
    f.encounter_id AS encounter_id, -- 就诊标识,
    f.encounter_type_code AS encounter_type_code, -- 就诊类型代码，值域 97746,
    f.encounter_type_no AS encounter_type_no, -- 就诊类型编码，取公共值域 value_no,
    f.encounter_type_name AS encounter_type_name, -- 就诊类型名称，取公共值域 value_desc,
    f.person_id AS person_id, -- 个人信息标识，取病案首页,
    f.full_name AS full_name, -- 姓名，取病案首页,
    f.birth_date AS birth_date, -- 出生日期，取病案患者表,
    f.gender_code AS gender_code, -- 性别代码，值域 12535，取病案患者表,
    f.gender_no AS gender_no, -- 性别编码，取公共值域 value_no,
    f.gender_name AS gender_name, -- 性别名称，取公共值域 value_desc,
    f.record_at AS record_at, -- 记录时间，取病案出院日期,
    f.dept_id AS dept_id, -- 科室标识，取病案出院科室,
    f.dept_no AS dept_no, -- 科室编码，取病案出院科室,
    f.dept_name AS dept_name, -- 科室名称，取病案出院科室,
    f.admit_at AS admit_at, -- 入院时间，取病案入院时间,
    f.discharge_at AS discharge_at, -- 出院时间，取病案出院日期,
    f.surg_start_at AS surg_start_at, -- 手术开始时间，取病案手术开始时间,
    f.surg_end_at AS surg_end_at, -- 手术结束时间，取病案手术结束时间,
    f.surg_oprt_code AS surg_oprt_code, -- 手术操作代码，取病案手术记录主键,
    f.surg_oprt_no AS surg_oprt_no, -- 手术操作编码，取病案手术操作编码,
    f.surg_oprt_name AS surg_oprt_name, -- 手术操作名称，取病案手术操作名称,
    f.surg_type_code AS surg_type_code, -- 手术类型编码，值域 97776,
    f.surg_type_no AS surg_type_no, -- 手术类型编码，取公共值域 value_no,
    f.surg_type_name AS surg_type_name, -- 手术类型名称，取公共值域 value_desc,
    f.mrs_pre_score AS mrs_pre_score, -- 术前mRS评分，从术前mRS评估病历抽取分值,
    f.stenosis_rate AS stenosis_rate, -- 颈动脉狭窄率，从术前影像报告结论抽取,
    f.cas_flag AS cas_flag, -- 颈动脉支架置入术标志，98175=是，98176=否,
    f.cas_premrs_flag AS cas_premrs_flag, -- 术前mRS评估完成标志，98175=是，98176=否,
    f.cas_preimg_flag AS cas_preimg_flag, -- 术前颈动脉无创影像评估完成标志，98175=是，98176=否,
    f.cas_surind_flag AS cas_surind_flag, -- 手术指征符合标志，98175=是，98176=否,
    f.cas_asym_surind_flag AS cas_asym_surind_flag, -- 手术指征符合无症状颈动脉狭窄行标志，98175=是，98176=否,
    f.cas_asym_flag AS cas_asym_flag, -- 无症状颈动脉狭窄行标志，98175=是，98176=否,
    f.cas_sym_surind_flag AS cas_sym_surind_flag, -- 手术指征符合症状性颈动脉狭窄行标志，98175=是，98176=否,
    f.cas_sym_flag AS cas_sym_flag, -- 症状性颈动脉狭窄行标志，98175=是，98176=否,
    f.cas_predrg_flag AS cas_predrg_flag, -- 术前规范化药物治疗标志，98175=是，98176=否,
    f.cas_predapt_flag AS cas_predapt_flag, -- 术前双重抗血小板药物治疗标志，98175=是，98176=否,
    f.cas_prestat_flag AS cas_prestat_flag, -- 术前他汀类药物治疗标志，98175=是，98176=否,
    f.cas_protdev_flag AS cas_protdev_flag, -- 保护装置使用标志，98175=是，98176=否,
    f.cas_techsuc_flag AS cas_techsuc_flag, -- 技术成功标志，98175=是，98176=否,
    f.cas_compl_flag AS cas_compl_flag, -- 术后并发症发生标志，98175=是，98176=否,
    f.cas_disdapt_flag AS cas_disdapt_flag, -- 出院双重抗血小板药物治疗标志，98175=是，98176=否,
    f.cas_disstat_flag AS cas_disstat_flag, -- 出院他汀类药物治疗标志，98175=是，98176=否,
    f.cas_htn_ahtn_flag AS cas_htn_ahtn_flag, -- 出院降压药物治疗合并高血压标志，98175=是，98176=否,
    f.cas_htn_flag AS cas_htn_flag, -- 合并高血压标志，98175=是，98176=否,
    f.cas_dm_adm_flag AS cas_dm_adm_flag, -- 出院降糖药物治疗合并糖尿病标志，98175=是，98176=否,
    f.cas_dm_flag AS cas_dm_flag, -- 合并糖尿病标志，98175=是，98176=否,
    f.cas_strdth_flag AS cas_strdth_flag, -- 术后住院期间卒中和死亡标志，98175=是，98176=否,
    f.death_at AS death_at, -- 死亡时间，离院方式为死亡时取出院日期,
    f.followup_30d_at AS followup_30d_at, -- 术后30天随访时间,
    f.cas_fu30_flag AS cas_fu30_flag, -- 术后30天随访完成标志，98175=是，98176=否,
    f.cas_fu30_strdth_flag AS cas_fu30_strdth_flag, -- 术后30天内卒中和死亡标志，98175=是，98176=否,
    f.cas_fu30_ipsstk_flag AS cas_fu30_ipsstk_flag, -- 术后30天内同侧缺血性卒中标志，98175=是，98176=否,
    f.followup_1y_at AS followup_1y_at, -- 术后1年随访时间,
    f.cas_fu1y_flag AS cas_fu1y_flag, -- 术后1年随访完成标志，98175=是，98176=否,
    f.cas_fu1y_ipsstk_flag AS cas_fu1y_ipsstk_flag, -- 术后1年内同侧缺血性卒中标志，98175=是，98176=否,
    f.current_status AS current_status, -- 当前记录状态，1=启用,
    f.hospital_area_id AS hospital_area_id, -- 院区标识，取病案院区,
    f.hospital_area_no AS hospital_area_no, -- 院区编码，取病案院区,
    f.hosp_scope_soid AS hosp_scope_soid, -- 医疗机构SOID，取公共机构字典 org.id,
    f.hospital_soid AS hospital_soid, -- 医院SOID，取院区字典 hos.id,
    f.sys_soid AS sys_soid, -- 系统SOID,
    f.is_del AS is_del, -- 逻辑删除，0=有效,
    f.created_at AS created_at, -- 创建日期时间,
    f.modified_at AS modified_at, -- 最后修改日期时间,
    f.sys_data_source AS sys_data_source, -- 系统数据来源,
    f.is_sync AS is_sync, -- 是否同步,
    f.local_created_at AS local_created_at, -- 本地创建时间,
    f.local_modified_at AS local_modified_at, -- 本地修改时间,
    f.source_table_created_at AS source_table_created_at, -- 源表更新时间，取病案首页源表湖更新时间,
    f.local_table_created_at AS local_table_created_at -- 本地表创建时间
FROM tmp.tmp_neu_qctag_inp_cas_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_99_final;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_12_fu;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_11_bill;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_10_chart;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_09_content;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_08_section;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_07_emrset;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_06_img;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_05_order;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_04_surg_cas;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_03_surg;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_02_diag;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_01_base;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_cas_main;
