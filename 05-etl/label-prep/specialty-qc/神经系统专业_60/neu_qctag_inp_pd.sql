-- ============================================================
-- NEU_QCTAG_INP_PD 神经系统疾病 HDW 抽取脚本
-- 目标表: public.NEU_QCTAG_INP_PD
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- 业务基线: outputs/01 质量指标核查协作_神经系统疾病ODS_SQL补全.xlsx 神经系统疾病页 ODS_SQL 列（HDW标签表=NEU_QCTAG_INP_PD，第159-191行）
-- 目标契约: HOSPITAL_HDW_GA2604 public.neu_qctag_inp_pd，现场 58 字段，主键 encounter_id + sys_soid + hosp_scope_soid
-- 增量参数: ${QCTAG_INCREMENT_TIME}
-- ============================================================
-- 行粒度: 一行一次病案首页已提交的住院出院就诊。
-- 主键: encounter_id + sys_soid + hosp_scope_soid。
-- 源表严格沿用 ODS_SQL 列指定的表（逐条对应，不做“标准源替换”）:
--   病案首页主表      ods_win60.mahp_dmts_main m            （主实体、出院日期、出院科室、离院方式、病案状态门禁）
--   病案首页诊断表    ods_win60.mahp_dmts_icd_diagnosis dg   （主要诊断 957005，G20 帕金森病）
--   病案患者表        ods_win60.mahp_dmts_patient pt         （性别、出生日期，ODS_SQL 只做计数，人口学字段由本表落地）
--   病案首页手术表    ods_win60.mahp_dmts_icd_operation io    （目标手术字段落地，PD 指标不依赖手术口径）
--   病历表单          ods_win60.inpatient_emr_set es         （入院记录/出院记录/病程记录标题与量表标题）
--   病历内容          ods_win60.inpatient_emr_content ec      （核心证据、支持证据、左旋多巴试验、运动并发症文本）
--   住院医嘱          ods_win60.inp_cli_order co + ods_win60.inp_cli_order_item oi
--   科室字典          ods_win60.organization od               （康复评定执行科室名称）
--   检查报告          ods_win60.medtech_report mr             （头颅 MRI/CT 报告状态）
--   住院就诊主表      ods_win60.inpatient_encounter ie        （仅补齐目标 ENCOUNTER_TYPE_*，病案首页表无就诊类型字段）
-- ============================================================
-- 标签口径（逐条对应 ODS_SQL 列）:
--   PD_FLAG          帕金森病病例标志：主要诊断 diagnosis_type_code = 957005 且 diagnosis_no LIKE 'G20%'
--   PD_STDDX_FLAG    规范诊断标准使用标志：入院记录/出院记录同时命中核心必备证据与支持证据（标签需求口径）
--   PD_MRICT_FLAG    头颅 MRI/CT 完成：医嘱项目含头颅 MRI/CT，且对应检查报告状态为已发布/已阅
--   PD_LDOPA_FLAG    急性左旋多巴试验完成：出院记录/出院小结/病程记录文本含“急性左旋多巴试验”
--   PD_HYST_FLAG     Hoehn-Yahr 分期完成：病程记录文本含“Hoehn”
--   PD_UPDRS_FLAG    全面神经功能缺损评估完成：病历表单标题含 UPDRS
--   PD_MCSCR_FLAG    运动并发症筛查完成：病历表单标题命中 UPDRS/AIMS/RDRS/Obeso/CDRS/PDYS/UDysRS 等量表
--   PD_COGSCR_FLAG   认知功能障碍筛查完成：病历表单标题命中 MMSE 或 MoCA 系列量表
--   PD_OHSCR_FLAG    体位性低血压筛查完成：病历文本存在卧立位血压记录（体温单结构化来源未部署，按标签需求文本落地）
--   PD_MC_FLAG       运动并发症标志：入院记录/出院记录/病程记录/查房记录/会诊记录文本命中症状波动或异动症
--   PD_MC_DBS_FLAG   运动并发症且完成 DBS 适应症筛选评估：运动并发症标志成立且病历表单含帕金森病评定量表/UPDRS
--   PD_REHAB_FLAG    康复评估完成：康复评定医嘱且执行科室名称含“康复”
--   PD_ADSCR_FLAG    焦虑抑郁症状筛查完成：病历表单标题同时命中焦虑量表与抑郁量表
-- ============================================================
-- 口径说明:
-- 1. 统计期: 指标统计时间为出院时间，ODS_SQL 用 2026-01-01 至 2027-01-01 固定区间。本抽取为增量取数，
--    不在抽取阶段裁剪统计期，出院时间已落入 DISCHARGE_AT，由 BI 按分析期汇总。
-- 2. 病案口径保留: 主口径限定 mahp_status = 958566（病案室已提交）与 is_del = 0，与 ODS_SQL 一致。
-- 3. 主诊断取 mahp_dmts_icd_diagnosis.diagnosis_type_code = 957005（主要诊断），不使用旧值 1。
-- 4. 院区/机构: m.hospital_area_id 经 public.basedata_organization.code 映射为 hos.id，记 HOSPITAL_SOID；
--    m.hospital_soid 经 public.basedata_organization.code 映射为 org.id，记 HOSP_SCOPE_SOID，取不到时记 '1'。
-- 5. 手术字段取本次住院最早一台病案手术；手术类型值域 97776，日间手术记 399623259、急诊手术记 138380、其余记 138378。
-- 6. Hoehn-Yahr 分期与 UPDRS/MMSE/MoCA 分值从病历文本抽取，未取到时为空值（目标字段可空）。
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_main;

CREATE TABLE tmp.tmp_neu_qctag_inp_pd_main
(
    source_mahp_dmts_id numeric,
    source_encounter_id numeric,
    source_hospital_soid numeric,
    encounter_id varchar(64),
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_pd_main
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
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dg
    ON m.mahp_dmts_id = dg.mahp_dmts_id
    AND m.hospital_soid = dg.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    dg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.encounter_id = oi.encounter_id
    AND m.hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.organization od
    ON co.exec_dept_id = od.org_id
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
        OR od.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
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
LEFT JOIN public.basedata_organization hos
    ON CAST(m.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(m.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    mr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_neu_qctag_inp_pd_main_key
ON tmp.tmp_neu_qctag_inp_pd_main
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_01_base;

CREATE TABLE tmp.tmp_neu_qctag_inp_pd_01_base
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
    current_status varchar(64),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    source_table_created_at varchar(64),
    local_created_at timestamp,
    local_modified_at timestamp
);

INSERT INTO tmp.tmp_neu_qctag_inp_pd_01_base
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
    current_status,
    hospital_area_id,
    hospital_area_no,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    source_table_created_at,
    local_created_at,
    local_modified_at
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    m.encounter_id,
    CAST(MAX(ie.encounter_type_code) AS VARCHAR(64)) AS encounter_type_code,
    MAX(enc_type_vs.value_no) AS encounter_type_no,
    MAX(enc_type_vs.value_desc) AS encounter_type_name,
    CAST(MAX(mm.person_id) AS VARCHAR(64)) AS person_id,
    MAX(mm.full_name) AS full_name,
    CAST(MAX(pt.birth_date) AS DATE) AS birth_date,
    CAST(MAX(pt.gender_code) AS VARCHAR(64)) AS gender_code,
    MAX(gender_vs.value_no) AS gender_no,
    MAX(gender_vs.value_desc) AS gender_name,
    MAX(COALESCE(mm.modified_at, mm.created_at, mm.discharged_date)) AS record_at,
    CAST(MAX(mm.discharged_dept_id) AS VARCHAR(64)) AS dept_id,
    MAX(mm.discharged_dept_no) AS dept_no,
    MAX(mm.discharged_dept_name) AS dept_name,
    MAX(COALESCE(mm.admitted_at, mm.admitted_date)) AS admit_at,
    MAX(mm.discharged_date) AS discharge_at,
    CAST(MAX(mm.discharge_type_code) AS VARCHAR(64)) AS discharge_type_code,
    MAX(mm.patient_inpat_status_name) AS current_status,
    CAST(MAX(mm.hospital_area_id) AS VARCHAR(64)) AS hospital_area_id,
    CAST(MAX(mm.hospital_area_id) AS VARCHAR(64)) AS hospital_area_no,
    MAX(m.hosp_scope_soid) AS hosp_scope_soid,
    MAX(m.hospital_soid) AS hospital_soid,
    MAX(m.sys_soid) AS sys_soid,
    CAST(MAX(COALESCE(mm.is_del, 0)) AS SMALLINT) AS is_del,
    MAX(COALESCE(mm.created_at, mm.lake_modified_at)) AS created_at,
    MAX(COALESCE(mm.modified_at, mm.lake_modified_at)) AS modified_at,
    CAST(MAX(mm.lake_modified_at) AS VARCHAR(64)) AS source_table_created_at,
    clock_timestamp() AS local_created_at,
    clock_timestamp() AS local_modified_at
FROM tmp.tmp_neu_qctag_inp_pd_main m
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
    AND COALESCE(ie.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid,
    m.encounter_id
;

CREATE INDEX idx_tmp_neu_qctag_inp_pd_01_base_key
ON tmp.tmp_neu_qctag_inp_pd_01_base
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_02_diag;

CREATE TABLE tmp.tmp_neu_qctag_inp_pd_02_diag
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    has_pd integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_pd_02_diag
(
    source_encounter_id,
    source_hospital_soid,
    has_pd
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN dg.diagnosis_type_code = 957005 AND dg.diagnosis_no LIKE 'G20%' THEN 1 ELSE 0 END) AS has_pd
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.mahp_dmts_icd_diagnosis dg
    ON m.source_mahp_dmts_id = dg.mahp_dmts_id
    AND m.source_hospital_soid = dg.hospital_soid
WHERE
    COALESCE(dg.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_pd_02_diag_key
ON tmp.tmp_neu_qctag_inp_pd_02_diag
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_03_surg;

CREATE TABLE tmp.tmp_neu_qctag_inp_pd_03_surg
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    surg_start_at timestamp,
    surg_end_at timestamp,
    surg_oprt_code varchar(64),
    surg_oprt_no varchar(128),
    surg_oprt_name varchar(256),
    surg_type_code varchar(64)
);

INSERT INTO tmp.tmp_neu_qctag_inp_pd_03_surg
(
    source_encounter_id,
    source_hospital_soid,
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
    (ARRAY_AGG(COALESCE(io.operation_start_at, io.operation_performed_at) ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.seq_no))[1] AS surg_start_at,
    (ARRAY_AGG(io.operation_end_at ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.seq_no))[1] AS surg_end_at,
    CAST((ARRAY_AGG(io.operation_code ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.seq_no))[1] AS VARCHAR(64)) AS surg_oprt_code,
    (ARRAY_AGG(io.operation_no ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.seq_no))[1] AS surg_oprt_no,
    (ARRAY_AGG(io.operation_name ORDER BY COALESCE(io.operation_start_at, io.operation_performed_at), io.seq_no))[1] AS surg_oprt_name,
    CASE
        WHEN MAX(CASE WHEN COALESCE(io.days_urgery_flag, 0) = 1 THEN 1 ELSE 0 END) = 1 THEN '399623259'
        WHEN MAX(CASE WHEN COALESCE(io.emergency_operation_flag, 0) = 1 THEN 1 ELSE 0 END) = 1 THEN '138380'
        ELSE '138378'
    END AS surg_type_code
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.mahp_dmts_icd_operation io
    ON m.source_mahp_dmts_id = io.mahp_dmts_id
    AND m.source_hospital_soid = io.hospital_soid
WHERE
    COALESCE(io.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_pd_03_surg_key
ON tmp.tmp_neu_qctag_inp_pd_03_surg
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_04_emr;

CREATE TABLE tmp.tmp_neu_qctag_inp_pd_04_emr
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    has_pd_core_evidence integer,
    has_pd_support_evidence integer,
    has_ldopa integer,
    has_hyst integer,
    has_updrs_form integer,
    has_mcscr integer,
    has_mmse integer,
    has_moca integer,
    has_anxiety integer,
    has_depression integer,
    has_mc integer,
    has_mc_dbs_form integer,
    has_ohscr integer,
    hoehn_yahr_stage varchar(64),
    updrs_score numeric(9, 2),
    mmse_score numeric(9, 2),
    moca_score numeric(9, 2)
);

INSERT INTO tmp.tmp_neu_qctag_inp_pd_04_emr
(
    source_encounter_id,
    source_hospital_soid,
    has_pd_core_evidence,
    has_pd_support_evidence,
    has_ldopa,
    has_hyst,
    has_updrs_form,
    has_mcscr,
    has_mmse,
    has_moca,
    has_anxiety,
    has_depression,
    has_mc,
    has_mc_dbs_form,
    has_ohscr,
    hoehn_yahr_stage,
    updrs_score,
    mmse_score,
    moca_score
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|出院小结)'
        AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '(静止性震颤|运动迟缓|肌强直|肌肉僵硬|姿势不稳|平衡障碍)'
        THEN 1 ELSE 0 END) AS has_pd_core_evidence,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|出院小结)'
        AND COALESCE(ec.inp_emr_content_plain_text, '') ~* '(UPDRS|多巴胺能药物有效|左旋多巴治疗有效|改善[[:space:]]*30%|左旋多巴诱发异动|剂峰异动|双相异动|异动症|剂末现象|开[[:space:]]*[-－]?[[:space:]]*关现象|开关现象|单侧起病|不对称起病|症状不对称|进行性加重|缓慢进展|逐渐加重)'
        THEN 1 ELSE 0 END) AS has_pd_support_evidence,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(出院记录|出院小结|病程记录)'
        AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '急性左旋多巴试验'
        THEN 1 ELSE 0 END) AS has_ldopa,
    MAX(CASE WHEN es.inp_emr_set_title ~ '病程'
        AND COALESCE(ec.inp_emr_content_plain_text, '') ~ 'Hoehn'
        THEN 1 ELSE 0 END) AS has_hyst,
    MAX(CASE WHEN es.inp_emr_set_title ~* 'UPDRS'
        THEN 1 ELSE 0 END) AS has_updrs_form,
    MAX(CASE WHEN es.inp_emr_set_title ~* '(UPDRS|MDS[[:space:]]*[-－]?[[:space:]]*UPDRS|AIMS|异常不自主运动|RDRS|Rush|Obeso|CDRS|临床异动症|Lang[[:space:]]*[-－]?[[:space:]]*Fahn|PDYS|帕金森病异动症量表|UDysRS|统一异动症量表)'
        THEN 1 ELSE 0 END) AS has_mcscr,
    MAX(CASE WHEN es.inp_emr_set_title ~* '(MMSE|简易智能?精神状态|简易精神状态量表|简易精神状态)'
        THEN 1 ELSE 0 END) AS has_mmse,
    MAX(CASE WHEN es.inp_emr_set_title ~* '(MOCA|蒙特利尔认知)'
        THEN 1 ELSE 0 END) AS has_moca,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(焦虑|贝克焦虑问卷|医院焦虑和抑郁量表|Zung自评焦虑和抑郁量表|Spielberger焦虑量表|汉密尔顿焦虑量表|HAMA)'
        THEN 1 ELSE 0 END) AS has_anxiety,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(抑郁|汉密尔顿抑郁量表|HAMD|Beck抑郁问卷|BDI|医院焦虑抑郁量表|HADS|蒙哥马利－阿斯伯格抑郁量表|MADRS|老年抑郁量表|GDS)'
        THEN 1 ELSE 0 END) AS has_depression,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|病程记录|查房记录|会诊记录)'
        AND COALESCE(ec.inp_emr_content_plain_text, '') ~* '(剂末现象|剂末恶化|剂末效应|开关现象|开[[:space:]]*[-－]?[[:space:]]*关现象|开期延迟|起效延迟|起效推迟|冻结现象|冻结步态|起步困难|迈步不能|夜间疗效减退|异动症|剂峰异动|剂峰舞蹈|双相异动|呼吸肌异动|关期肌张力障碍|舞蹈样动作|不自主运动|痛性痉挛|肌肉痉挛|肢体抽筋|dyskinesia)'
        AND COALESCE(ec.inp_emr_content_plain_text, '') !~ '(无|未见|未出现|否认|未诉|未发生|不存在|不伴)[^。；]{0,12}(剂末|开关|开[[:space:]]*[-－]?[[:space:]]*关|异动|冻结|肌张力障碍|抽筋|痉挛)'
        THEN 1 ELSE 0 END) AS has_mc,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(帕金森病评定量表|UPDRS)'
        THEN 1 ELSE 0 END) AS has_mc_dbs_form,
    MAX(CASE WHEN es.inp_emr_set_title ~ '(入院记录|出院记录|病程记录|查房记录)'
        AND (
            COALESCE(ec.inp_emr_content_plain_text, '') ~ '卧立位'
            OR (
                COALESCE(ec.inp_emr_content_plain_text, '') ~ '(卧位|平卧)'
                AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '(立位|站立|直立)'
                AND COALESCE(ec.inp_emr_content_plain_text, '') ~ '血压'
            )
        )
        THEN 1 ELSE 0 END) AS has_ohscr,
    MAX(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text, '')) FROM 'HOEHN[^0-9]{0,20}([0-9]+(\.[0-9]+)?)')) AS hoehn_yahr_stage,
    MAX(CAST(NULLIF(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text, '')) FROM 'UPDRS[^0-9]{0,20}([0-9]+(\.[0-9]+)?)'), '') AS NUMERIC)) AS updrs_score,
    MAX(CAST(NULLIF(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text, '')) FROM 'MMSE[^0-9]{0,20}([0-9]+(\.[0-9]+)?)'), '') AS NUMERIC)) AS mmse_score,
    MAX(CAST(NULLIF(SUBSTRING(UPPER(COALESCE(ec.inp_emr_content_plain_text, '')) FROM 'MOCA[^0-9]{0,20}([0-9]+(\.[0-9]+)?)'), '') AS NUMERIC)) AS moca_score
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.inpatient_emr_set es
    ON m.source_encounter_id = es.encounter_id
    AND m.source_hospital_soid = es.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON es.inp_emr_set_id = ec.inp_emr_set_id
    AND ec.is_del = 0
WHERE
    COALESCE(es.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_pd_04_emr_key
ON tmp.tmp_neu_qctag_inp_pd_04_emr
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_05_order;

CREATE TABLE tmp.tmp_neu_qctag_inp_pd_05_order
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    has_mrict integer,
    has_rehab integer
);

INSERT INTO tmp.tmp_neu_qctag_inp_pd_05_order
(
    source_encounter_id,
    source_hospital_soid,
    has_mrict,
    has_rehab
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN oi.order_item_content ~* '(CT|MRI|磁共振|核磁)'
        AND oi.order_item_content ~ '(头|颅|脑)'
        AND COALESCE(co.cli_order_status, 0) <> 98440
        AND mr.medtech_rpt_status IN (436610, 867698)
        THEN 1 ELSE 0 END) AS has_mrict,
    MAX(CASE WHEN oi.order_item_content ~ '康复评定'
        AND COALESCE(co.cli_order_status, 0) <> 98440
        AND od.org_name LIKE '%康复%'
        THEN 1 ELSE 0 END) AS has_rehab
FROM tmp.tmp_neu_qctag_inp_pd_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
INNER JOIN ods_win60.inp_cli_order co
    ON oi.cli_order_id = co.cli_order_id
LEFT JOIN ods_win60.organization od
    ON co.exec_dept_id = od.org_id
    AND od.is_del = 0
LEFT JOIN ods_win60.medtech_report mr
    ON mr.ext_medtech_rpt_assoc_no = co.cli_order_requisition_no
    AND mr.is_del = 0
WHERE
    COALESCE(oi.is_del, 0) = 0
    AND COALESCE(co.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_neu_qctag_inp_pd_05_order_key
ON tmp.tmp_neu_qctag_inp_pd_05_order
(
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_99_final;

CREATE TABLE tmp.tmp_neu_qctag_inp_pd_99_final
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
    hoehn_yahr_stage varchar(64),
    updrs_score numeric(9, 2),
    mmse_score numeric(9, 2),
    moca_score numeric(9, 2),
    pd_stddx_flag varchar(8),
    pd_flag varchar(8),
    pd_mrict_flag varchar(8),
    pd_ldopa_flag varchar(8),
    pd_hyst_flag varchar(8),
    pd_updrs_flag varchar(8),
    pd_mcscr_flag varchar(8),
    pd_cogscr_flag varchar(8),
    pd_ohscr_flag varchar(8),
    pd_mc_dbs_flag varchar(8),
    pd_mc_flag varchar(8),
    pd_rehab_flag varchar(8),
    pd_adscr_flag varchar(8),
    disch_death_flag varchar(8),
    death_at timestamp,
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

INSERT INTO tmp.tmp_neu_qctag_inp_pd_99_final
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
    hoehn_yahr_stage,
    updrs_score,
    mmse_score,
    moca_score,
    pd_stddx_flag,
    pd_flag,
    pd_mrict_flag,
    pd_ldopa_flag,
    pd_hyst_flag,
    pd_updrs_flag,
    pd_mcscr_flag,
    pd_cogscr_flag,
    pd_ohscr_flag,
    pd_mc_dbs_flag,
    pd_mc_flag,
    pd_rehab_flag,
    pd_adscr_flag,
    disch_death_flag,
    death_at,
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
    st.value_no AS surg_type_no,
    st.value_desc AS surg_type_name,
    e.hoehn_yahr_stage AS hoehn_yahr_stage,
    e.updrs_score AS updrs_score,
    e.mmse_score AS mmse_score,
    e.moca_score AS moca_score,
    CASE WHEN COALESCE(e.has_pd_core_evidence, 0) = 1 AND COALESCE(e.has_pd_support_evidence, 0) = 1 THEN '98175' ELSE '98176' END AS pd_stddx_flag,
    CASE WHEN COALESCE(d.has_pd, 0) = 1 THEN '98175' ELSE '98176' END AS pd_flag,
    CASE WHEN COALESCE(o.has_mrict, 0) = 1 THEN '98175' ELSE '98176' END AS pd_mrict_flag,
    CASE WHEN COALESCE(e.has_ldopa, 0) = 1 THEN '98175' ELSE '98176' END AS pd_ldopa_flag,
    CASE WHEN COALESCE(e.has_hyst, 0) = 1 THEN '98175' ELSE '98176' END AS pd_hyst_flag,
    CASE WHEN COALESCE(e.has_updrs_form, 0) = 1 THEN '98175' ELSE '98176' END AS pd_updrs_flag,
    CASE WHEN COALESCE(e.has_mcscr, 0) = 1 THEN '98175' ELSE '98176' END AS pd_mcscr_flag,
    CASE WHEN COALESCE(e.has_mmse, 0) = 1 OR COALESCE(e.has_moca, 0) = 1 THEN '98175' ELSE '98176' END AS pd_cogscr_flag,
    CASE WHEN COALESCE(e.has_ohscr, 0) = 1 THEN '98175' ELSE '98176' END AS pd_ohscr_flag,
    CASE WHEN COALESCE(e.has_mc, 0) = 1 AND COALESCE(e.has_mc_dbs_form, 0) = 1 THEN '98175' ELSE '98176' END AS pd_mc_dbs_flag,
    CASE WHEN COALESCE(e.has_mc, 0) = 1 THEN '98175' ELSE '98176' END AS pd_mc_flag,
    CASE WHEN COALESCE(o.has_rehab, 0) = 1 THEN '98175' ELSE '98176' END AS pd_rehab_flag,
    CASE WHEN COALESCE(e.has_anxiety, 0) = 1 AND COALESCE(e.has_depression, 0) = 1 THEN '98175' ELSE '98176' END AS pd_adscr_flag,
    CASE WHEN b.discharge_type_code IN ('136571', '136924') THEN '98175' ELSE '98176' END AS disch_death_flag,
    CASE WHEN b.discharge_type_code IN ('136571', '136924') THEN b.discharge_at END AS death_at,
    b.current_status AS current_status,
    b.hospital_area_id AS hospital_area_id,
    b.hospital_area_no AS hospital_area_no,
    b.hosp_scope_soid AS hosp_scope_soid,
    b.hospital_soid AS hospital_soid,
    b.sys_soid AS sys_soid,
    b.is_del AS is_del,
    b.created_at AS created_at,
    b.modified_at AS modified_at,
    'WIN60' AS sys_data_source,
    '0' AS is_sync,
    b.local_created_at AS local_created_at,
    b.local_modified_at AS local_modified_at,
    b.source_table_created_at AS source_table_created_at,
    TO_CHAR(b.local_created_at, 'YYYY-MM-DD HH24:MI:SS') AS local_table_created_at
FROM tmp.tmp_neu_qctag_inp_pd_01_base b
INNER JOIN tmp.tmp_neu_qctag_inp_pd_02_diag d
    ON b.source_encounter_id = d.source_encounter_id
    AND b.source_hospital_soid = d.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_pd_03_surg s
    ON b.source_encounter_id = s.source_encounter_id
    AND b.source_hospital_soid = s.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_pd_04_emr e
    ON b.source_encounter_id = e.source_encounter_id
    AND b.source_hospital_soid = e.source_hospital_soid
LEFT JOIN tmp.tmp_neu_qctag_inp_pd_05_order o
    ON b.source_encounter_id = o.source_encounter_id
    AND b.source_hospital_soid = o.source_hospital_soid
LEFT JOIN public.value_set st
    ON s.surg_type_code = st.value_id
WHERE
    COALESCE(d.has_pd, 0) = 1
;

CREATE INDEX idx_tmp_neu_qctag_inp_pd_99_final_key
ON tmp.tmp_neu_qctag_inp_pd_99_final
(
    encounter_id,
    sys_soid,
    hosp_scope_soid
);

DELETE FROM public.neu_qctag_inp_pd t
USING tmp.tmp_neu_qctag_inp_pd_main m
WHERE
    t.encounter_id = m.encounter_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.neu_qctag_inp_pd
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
    hoehn_yahr_stage,
    updrs_score,
    mmse_score,
    moca_score,
    pd_stddx_flag,
    pd_flag,
    pd_mrict_flag,
    pd_ldopa_flag,
    pd_hyst_flag,
    pd_updrs_flag,
    pd_mcscr_flag,
    pd_cogscr_flag,
    pd_ohscr_flag,
    pd_mc_dbs_flag,
    pd_mc_flag,
    pd_rehab_flag,
    pd_adscr_flag,
    disch_death_flag,
    death_at,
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
    f.hoehn_yahr_stage AS hoehn_yahr_stage, -- Hoehn-Yahr分期
    f.updrs_score AS updrs_score, -- UPDRS评分
    f.mmse_score AS mmse_score, -- MMSE评分
    f.moca_score AS moca_score, -- MoCA评分
    f.pd_stddx_flag AS pd_stddx_flag, -- 帕金森病+规范诊断标志，术语值域：是=98175，否=98176
    f.pd_flag AS pd_flag, -- 帕金森病病例标志，术语值域：是=98175，否=98176
    f.pd_mrict_flag AS pd_mrict_flag, -- 帕金森病+头颅MRI/CT检查标志，术语值域：是=98175，否=98176
    f.pd_ldopa_flag AS pd_ldopa_flag, -- 帕金森病+急性左旋多巴试验标志，术语值域：是=98175，否=98176
    f.pd_hyst_flag AS pd_hyst_flag, -- 帕金森病+临床分期标志，术语值域：是=98175，否=98176
    f.pd_updrs_flag AS pd_updrs_flag, -- 帕金森病+全面神经功能评估标志，术语值域：是=98175，否=98176
    f.pd_mcscr_flag AS pd_mcscr_flag, -- 帕金森病+运动并发症筛查标志，术语值域：是=98175，否=98176
    f.pd_cogscr_flag AS pd_cogscr_flag, -- 帕金森病+认知功能障碍筛查标志，术语值域：是=98175，否=98176
    f.pd_ohscr_flag AS pd_ohscr_flag, -- 帕金森病+体位性低血压筛查标志，术语值域：是=98175，否=98176
    f.pd_mc_dbs_flag AS pd_mc_dbs_flag, -- 帕金森病+运动并发症+DBS适应症评估标志，术语值域：是=98175，否=98176
    f.pd_mc_flag AS pd_mc_flag, -- 帕金森病+运动并发症标志，术语值域：是=98175，否=98176
    f.pd_rehab_flag AS pd_rehab_flag, -- 帕金森病+康复评估标志，术语值域：是=98175，否=98176
    f.pd_adscr_flag AS pd_adscr_flag, -- 帕金森病+焦虑抑郁筛查标志，术语值域：是=98175，否=98176
    f.disch_death_flag AS disch_death_flag, -- 出院死亡标志，术语值域：是=98175，否=98176
    f.death_at AS death_at, -- 死亡时间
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
FROM tmp.tmp_neu_qctag_inp_pd_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_05_order;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_04_emr;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_03_surg;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_02_diag;
DROP TABLE IF EXISTS tmp.tmp_neu_qctag_inp_pd_01_base;
