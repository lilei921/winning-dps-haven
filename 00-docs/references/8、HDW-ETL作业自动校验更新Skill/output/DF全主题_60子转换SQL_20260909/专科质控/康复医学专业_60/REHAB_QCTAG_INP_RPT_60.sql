-- ============================================================
-- REHAB_QCTAG_INP_RPT 康复医学专业 HDW 抽取脚本
-- 目标表 public.REHAB_QCTAG_INP_RPT
-- 源库 HDW source schema 按 ods_win60 和 ods_wn_sm 路由
-- 目标库 public
-- 规则 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是 98176=否 输出，不使用通配字段和公共表表达式
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_main;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_main
(
    encounter_id numeric,
    encounter_id_text varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_main
(
    encounter_id,
    encounter_id_text,
    hosp_scope_soid,
    hospital_soid,
    sys_soid
)
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_set emr
    ON ie.encounter_id = emr.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    emr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_participant ip
    ON ie.encounter_id = ip.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ip.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_participant ip
    ON ie.encounter_id = ip.encounter_id
INNER JOIN ods_win60.employee_info emp
    ON ip.employee_id = emp.employee_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON ie.inpat_enc_reg_seq_no = op.inhospitalno
INNER JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ar.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.chart_item_value civ
    ON ie.encounter_id = civ.encounter_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.organization adm_dept
    ON ie.adm_dept_id = adm_dept.org_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    adm_dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    ie.encounter_id,
    CAST(ie.encounter_id AS VARCHAR) AS encounter_id_text,
    CAST(COALESCE(org.id, '1996110143433568257') AS VARCHAR) AS hosp_scope_soid,
    CAST(COALESCE(hos.id, org.id) AS VARCHAR) AS hospital_soid,
    'WIN60' AS sys_soid
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.organization disch_dept
    ON ie.current_dept_id = disch_dept.org_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    disch_dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_main_key
ON tmp.tmp_rehab_qctag_inp_rpt_main(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01_base;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_01_base
(
    encounter_id numeric,
    encounter_id_text varchar(64),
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
    admit_at timestamp,
    admit_dept_id varchar(64),
    admit_dept_no varchar(32),
    admit_dept_name varchar(64),
    discharge_at timestamp,
    disch_dept_id varchar(64),
    disch_dept_no varchar(32),
    disch_dept_name varchar(64),
    discharge_outcome_code varchar(64),
    discharge_outcome_no varchar(64),
    discharge_outcome_name varchar(128),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    created_at timestamp,
    modified_at timestamp,
    source_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_01_base
(
    encounter_id,
    encounter_id_text,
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
    admit_at,
    admit_dept_id,
    admit_dept_no,
    admit_dept_name,
    discharge_at,
    disch_dept_id,
    disch_dept_no,
    disch_dept_name,
    discharge_outcome_code,
    discharge_outcome_no,
    discharge_outcome_name,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    created_at,
    modified_at,
    source_table_created_at
)
SELECT
    m.encounter_id,
    m.encounter_id_text,
    CAST(ie.encounter_type_code AS VARCHAR) AS encounter_type_code,
    enc_type_vs.value_no AS encounter_type_no,
    enc_type_vs.value_desc AS encounter_type_name,
    CAST(ie.person_id AS VARCHAR) AS person_id,
    ie.full_name AS full_name,
    ie.birth_date AS birth_date,
    CAST(ie.gender_code AS VARCHAR) AS gender_code,
    gender_vs.value_no AS gender_no,
    gender_vs.value_desc AS gender_name,
    COALESCE(ie.discharged_from_hospital_at, ie.modified_at, ie.created_at) AS record_at,
    ie.first_admitted_to_ward_at AS admit_at,
    CAST(ie.adm_dept_id AS VARCHAR) AS admit_dept_id,
    adm_dept.org_no AS admit_dept_no,
    adm_dept.org_name AS admit_dept_name,
    ie.discharged_from_hospital_at AS discharge_at,
    CAST(ie.current_dept_id AS VARCHAR) AS disch_dept_id,
    disch_dept.org_no AS disch_dept_no,
    disch_dept.org_name AS disch_dept_name,
    CAST(ie.discharge_outcome_code AS VARCHAR) AS discharge_outcome_code,
    outcome_vs.value_no AS discharge_outcome_no,
    outcome_vs.value_desc AS discharge_outcome_name,
    CAST(ie.inpatient_status AS VARCHAR) AS current_status,
    m.hosp_scope_soid,
    m.hospital_soid,
    m.sys_soid,
    COALESCE(ie.created_at, ie.lake_modified_at) AS created_at,
    COALESCE(ie.modified_at, ie.lake_modified_at) AS modified_at,
    TO_CHAR(ie.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS source_table_created_at
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.encounter_id = ie.encounter_id
LEFT JOIN ods_win60.organization adm_dept
    ON ie.adm_dept_id = adm_dept.org_id
LEFT JOIN ods_win60.organization disch_dept
    ON ie.current_dept_id = disch_dept.org_id
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set outcome_vs
    ON CAST(ie.discharge_outcome_code AS VARCHAR) = outcome_vs.value_id
WHERE
    COALESCE(ie.is_del, 0) = 0
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_01_key
ON tmp.tmp_rehab_qctag_inp_rpt_01_base(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_02_attending;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_02_attending
(
    encounter_id numeric,
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    attending_doctor_id varchar(64),
    attending_doctor_no varchar(64),
    attending_doctor_name varchar(128)
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_02_attending
(
    encounter_id,
    hosp_scope_soid,
    sys_soid,
    attending_doctor_id,
    attending_doctor_no,
    attending_doctor_name
)
SELECT
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid,
    CAST(MAX(ip.employee_id) AS VARCHAR) AS attending_doctor_id,
    MAX(COALESCE(emp.employee_no, ip.employee_no)) AS attending_doctor_no,
    MAX(COALESCE(emp.employee_name, ip.employee_name)) AS attending_doctor_name
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inpatient_participant ip
    ON m.encounter_id = ip.encounter_id
LEFT JOIN ods_win60.employee_info emp
    ON ip.employee_id = emp.employee_id
WHERE
    COALESCE(ip.is_del, 0) = 0
    AND ip.inpat_participant_type_code = 1000096
GROUP BY
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_02_key
ON tmp.tmp_rehab_qctag_inp_rpt_02_attending(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_03_diag;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_03_diag
(
    encounter_id numeric,
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    primary_diag_no varchar(64),
    primary_diag_name varchar(128),
    stroke_flag smallint,
    sci_flag smallint,
    uti_flag smallint,
    neuro_bladder_flag smallint,
    vte_flag smallint,
    shoulder_pain_flag smallint
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_03_diag
(
    encounter_id,
    hosp_scope_soid,
    sys_soid,
    primary_diag_no,
    primary_diag_name,
    stroke_flag,
    sci_flag,
    uti_flag,
    neuro_bladder_flag,
    vte_flag,
    shoulder_pain_flag
)
SELECT
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid,
    MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_no END) AS primary_diag_no,
    MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 THEN dx.diagnosis_desc END) AS primary_diag_name,
    MAX(CASE WHEN SUBSTRING(dx.diagnosis_no, 1, 3) BETWEEN 'I60' AND 'I69' THEN 1 ELSE 0 END) AS stroke_flag,
    MAX(CASE WHEN SUBSTRING(dx.diagnosis_no, 1, 3) IN ('S14', 'S24', 'S34') OR SUBSTRING(dx.diagnosis_no, 1, 5) IN ('T09.3', 'T91.3') THEN 1 ELSE 0 END) AS sci_flag,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'T83.5%' OR dx.diagnosis_no LIKE 'N39.0%' OR dx.diagnosis_desc LIKE '%泌尿系感染%' OR dx.diagnosis_desc LIKE '%泌尿道感染%' OR dx.diagnosis_desc LIKE '%尿路感染%' THEN 1 ELSE 0 END) AS uti_flag,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'N31%' OR dx.diagnosis_desc LIKE '%神经源性膀胱%' THEN 1 ELSE 0 END) AS neuro_bladder_flag,
    MAX(CASE WHEN dx.diagnosis_no LIKE 'I82%' OR dx.diagnosis_no LIKE 'I26%' OR dx.diagnosis_desc LIKE '%深静脉血栓%' OR dx.diagnosis_desc LIKE '%肺栓塞%' THEN 1 ELSE 0 END) AS vte_flag,
    MAX(CASE WHEN dx.diagnosis_desc LIKE '%肩痛%' OR dx.diagnosis_desc LIKE '%肩手综合征%' THEN 1 ELSE 0 END) AS shoulder_pain_flag
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.encounter_id = dx.encounter_id
WHERE
    COALESCE(dx.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_03_key
ON tmp.tmp_rehab_qctag_inp_rpt_03_diag(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_04_order;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_04_order
(
    encounter_id numeric,
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    first_rehab_order_at timestamp,
    iv_infusion_flag smallint,
    shoulder_prev_flag smallint,
    intermittent_cath_flag smallint,
    vte_order_prevention_flag smallint
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_04_order
(
    encounter_id,
    hosp_scope_soid,
    sys_soid,
    first_rehab_order_at,
    iv_infusion_flag,
    shoulder_prev_flag,
    intermittent_cath_flag,
    vte_order_prevention_flag
)
SELECT
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid,
    MIN(CASE WHEN oi.order_item_content LIKE '%康复%' THEN oi.created_at END) AS first_rehab_order_at,
    MAX(CASE WHEN oi.order_item_content LIKE '%静脉输液%' THEN 1 ELSE 0 END) AS iv_infusion_flag,
    MAX(CASE WHEN oi.order_item_content LIKE '%运动疗法%' OR oi.order_item_content LIKE '%关节松动训练%' OR oi.order_item_content LIKE '%低频脉冲%' THEN 1 ELSE 0 END) AS shoulder_prev_flag,
    MAX(CASE WHEN oi.order_item_content LIKE '%间歇性导尿%' THEN 1 ELSE 0 END) AS intermittent_cath_flag,
    MAX(CASE
        WHEN oi.order_item_content LIKE '%踝泵%' THEN 1
        WHEN oi.order_item_content LIKE '%气压治疗%' THEN 1
        WHEN oi.order_item_content LIKE '%间歇充气%' THEN 1
        WHEN oi.order_item_content LIKE '%弹力袜%' THEN 1
        WHEN oi.order_item_content LIKE '%低分子肝素%' THEN 1
        WHEN oi.order_item_content LIKE '%依诺肝素%' THEN 1
        WHEN oi.order_item_content LIKE '%利伐沙班%' THEN 1
        WHEN oi.order_item_content LIKE '%抗凝%' THEN 1
        ELSE 0
    END) AS vte_order_prevention_flag
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.encounter_id = oi.encounter_id
WHERE
    COALESCE(oi.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_04_key
ON tmp.tmp_rehab_qctag_inp_rpt_04_order(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_05_emr;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_05_emr
(
    encounter_id numeric,
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    motor_assess_flag smallint,
    speech_assess_flag smallint,
    swallow_assess_flag smallint,
    neuro_assess_flag smallint,
    postop_assess_flag smallint,
    vte_proph_flag smallint
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_05_emr
(
    encounter_id,
    hosp_scope_soid,
    sys_soid,
    motor_assess_flag,
    speech_assess_flag,
    swallow_assess_flag,
    neuro_assess_flag,
    postop_assess_flag,
    vte_proph_flag
)
SELECT
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid,
    MAX(CASE WHEN emr.inp_emr_set_title LIKE '%运动功能%' THEN 1 ELSE 0 END) AS motor_assess_flag,
    MAX(CASE WHEN emr.inp_emr_set_title LIKE '%言语功能%' THEN 1 ELSE 0 END) AS speech_assess_flag,
    MAX(CASE WHEN emr.inp_emr_set_title LIKE '%吞咽功能%' THEN 1 ELSE 0 END) AS swallow_assess_flag,
    MAX(CASE WHEN emr.inp_emr_set_title LIKE '%神经功能%' THEN 1 ELSE 0 END) AS neuro_assess_flag,
    MAX(CASE WHEN emr.inp_emr_set_title LIKE '%术后功能%' THEN 1 ELSE 0 END) AS postop_assess_flag,
    MAX(CASE WHEN emr.inp_emr_set_title LIKE '%VTE%' OR emr.inp_emr_set_title LIKE '%静脉血栓%' THEN 1 ELSE 0 END) AS vte_proph_flag
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inpatient_emr_set emr
    ON m.encounter_id = emr.encounter_id
WHERE
    COALESCE(emr.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_05_key
ON tmp.tmp_rehab_qctag_inp_rpt_05_emr(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_06_surg;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_06_surg
(
    encounter_id numeric,
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    primary_oper_no varchar(64),
    primary_oper_name varchar(128),
    first_surgery_end_at timestamp,
    tka_hip_joint_flag smallint
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_06_surg
(
    encounter_id,
    hosp_scope_soid,
    sys_soid,
    primary_oper_no,
    primary_oper_name,
    first_surgery_end_at,
    tka_hip_joint_flag
)
SELECT
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid,
 LEFT(CAST(MAX(op.designedoptcode) AS VARCHAR), 64) AS primary_oper_no,  -- 截断到64
    LEFT(MAX(COALESCE(ar.realopername, op.designedoptname)), 128) AS primary_oper_name,  -- 截断到128
    MIN(COALESCE(ar.update_time, op.opertime, op.orderexectime)) AS first_surgery_end_at,
    MAX(CASE
        WHEN op.designedoptcode LIKE '81.51%' THEN 1
        WHEN op.designedoptcode LIKE '81.52%' THEN 1
        WHEN op.designedoptcode LIKE '81.53%' THEN 1
        WHEN op.designedoptcode LIKE '81.54%' THEN 1
        WHEN op.designedoptname LIKE '%髋关节置换%' THEN 1
        WHEN op.designedoptname LIKE '%膝关节置换%' THEN 1
        WHEN op.designedoptname LIKE '%关节置换%' THEN 1
        WHEN ar.realopername LIKE '%髋关节置换%' THEN 1
        WHEN ar.realopername LIKE '%膝关节置换%' THEN 1
        WHEN ar.realopername LIKE '%关节置换%' THEN 1
        ELSE 0
    END) AS tka_hip_joint_flag
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_wn_sm.th_busi_operation_info op
    ON m.encounter_id_text = op.inhospitalno
LEFT JOIN ods_wn_sm.th_busi_doc_anaes_rec ar
    ON op.regoptid = ar.regoptid
WHERE
    COALESCE(op.lake_del_flag, 0) = 0
GROUP BY
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_06_key
ON tmp.tmp_rehab_qctag_inp_rpt_06_surg(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_07_emr_content;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_07_emr_content
(
    encounter_id numeric,
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    shoulder_pain_flag smallint,
    intermittent_cath_flag smallint,
    motor_assess_flag smallint,
    speech_assess_flag smallint,
    swallow_assess_flag smallint,
    neuro_assess_flag smallint,
    postop_assess_flag smallint,
    adl_assess_flag smallint,
    adl_improve_flag smallint
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_07_emr_content
(
    encounter_id,
    hosp_scope_soid,
    sys_soid,
    shoulder_pain_flag,
    intermittent_cath_flag,
    motor_assess_flag,
    speech_assess_flag,
    swallow_assess_flag,
    neuro_assess_flag,
    postop_assess_flag,
    adl_assess_flag,
    adl_improve_flag
)
SELECT
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%肩痛%' OR ec.inp_emr_content_plain_text LIKE '%肩手综合征%' THEN 1 ELSE 0 END) AS shoulder_pain_flag,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%间歇性导尿%' THEN 1 ELSE 0 END) AS intermittent_cath_flag,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%运动功能%' OR ec.inp_emr_content_plain_text LIKE '%运动评定%' OR ec.inp_emr_content_plain_text LIKE '%Fugl-Meyer%' THEN 1 ELSE 0 END) AS motor_assess_flag,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%言语功能%' OR ec.inp_emr_content_plain_text LIKE '%语言功能%' OR ec.inp_emr_content_plain_text LIKE '%言语评定%' THEN 1 ELSE 0 END) AS speech_assess_flag,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%吞咽功能%' OR ec.inp_emr_content_plain_text LIKE '%吞咽评定%' THEN 1 ELSE 0 END) AS swallow_assess_flag,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%神经功能%' OR ec.inp_emr_content_plain_text LIKE '%NIHSS%' OR ec.inp_emr_content_plain_text LIKE '%ASIA%' THEN 1 ELSE 0 END) AS neuro_assess_flag,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%术后功能%' OR ec.inp_emr_content_plain_text LIKE '%HHS%' OR ec.inp_emr_content_plain_text LIKE '%HSS%' OR ec.inp_emr_content_plain_text LIKE '%Knee Score%' THEN 1 ELSE 0 END) AS postop_assess_flag,
    MAX(CASE WHEN ec.inp_emr_content_plain_text LIKE '%ADL%' OR ec.inp_emr_content_plain_text LIKE '%Barthel%' OR ec.inp_emr_content_plain_text LIKE '%巴氏%' OR ec.inp_emr_content_plain_text LIKE '%日常生活活动%' THEN 1 ELSE 0 END) AS adl_assess_flag,
    MAX(CASE
        WHEN (ec.inp_emr_content_plain_text LIKE '%ADL%' OR ec.inp_emr_content_plain_text LIKE '%Barthel%' OR ec.inp_emr_content_plain_text LIKE '%巴氏%' OR ec.inp_emr_content_plain_text LIKE '%日常生活活动%')
            AND (ec.inp_emr_content_plain_text LIKE '%改善%' OR ec.inp_emr_content_plain_text LIKE '%提高%' OR ec.inp_emr_content_plain_text LIKE '%好转%')
        THEN 1
        ELSE 0
    END) AS adl_improve_flag
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.inpatient_emr_content ec
    ON m.encounter_id = ec.encounter_id
WHERE
    COALESCE(ec.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_07_key
ON tmp.tmp_rehab_qctag_inp_rpt_07_emr_content(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_08_chart;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_08_chart
(
    encounter_id numeric,
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    vte_assess_flag smallint,
    vte_chart_prevention_flag smallint
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_08_chart
(
    encounter_id,
    hosp_scope_soid,
    sys_soid,
    vte_assess_flag,
    vte_chart_prevention_flag
)
SELECT
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid,
    MAX(CASE
        WHEN COALESCE(civ.chart_item_name, '') LIKE '%VTE%' THEN 1
        WHEN COALESCE(civ.chart_item_value_content_desc, civ.chart_item_value_content, civ.string_value, '') LIKE '%VTE评估%' THEN 1
        WHEN COALESCE(civ.chart_item_value_content_desc, civ.chart_item_value_content, civ.string_value, '') LIKE '%VTE评分%' THEN 1
        ELSE 0
    END) AS vte_assess_flag,
    MAX(CASE
        WHEN COALESCE(civ.chart_item_value_content_desc, civ.chart_item_value_content, civ.string_value, '') LIKE '%VTE%预防%' THEN 1
        WHEN COALESCE(civ.chart_item_value_content_desc, civ.chart_item_value_content, civ.string_value, '') LIKE '%防下肢静脉血栓%' THEN 1
        WHEN COALESCE(civ.chart_item_value_content_desc, civ.chart_item_value_content, civ.string_value, '') LIKE '%弹力袜%' THEN 1
        ELSE 0
    END) AS vte_chart_prevention_flag
FROM tmp.tmp_rehab_qctag_inp_rpt_main m
INNER JOIN ods_win60.chart_item_value civ
    ON m.encounter_id = civ.encounter_id
WHERE
    COALESCE(civ.is_del, 0) = 0
GROUP BY
    m.encounter_id,
    m.hosp_scope_soid,
    m.sys_soid
;

CREATE INDEX idx_tmp_rehab_qctag_inp_rpt_08_key
ON tmp.tmp_rehab_qctag_inp_rpt_08_chart(encounter_id, hosp_scope_soid, sys_soid);

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_99_final;

CREATE TABLE tmp.tmp_rehab_qctag_inp_rpt_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    RECORD_AT timestamp,
    ADMIT_AT timestamp,
    ADMIT_DEPT_ID varchar(64),
    ADMIT_DEPT_NO varchar(32),
    ADMIT_DEPT_NAME varchar(64),
    DISCHARGE_AT timestamp,
    DISCH_DEPT_ID varchar(64),
    DISCH_DEPT_NO varchar(32),
    DISCH_DEPT_NAME varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    PRIMARY_OPER_NO varchar(64),
    PRIMARY_OPER_NAME varchar(128),
    DISCHARGE_OUTCOME_CODE varchar(64),
    DISCHARGE_OUTCOME_NO varchar(64),
    DISCHARGE_OUTCOME_NAME varchar(128),
    REHAB_DISCH_DEPT_FLAG varchar(8),
    IV_INFUSION_TREAT_FLAG varchar(8),
    VTE_PROPH_STD_FLAG varchar(8),
    VTE_OCCUR_FLAG varchar(8),
    STROKE_DX_FLAG varchar(8),
    ERH_STROKE_REHAB_FLAG varchar(8),
    STROKE_SHOULDER_PREV_FLAG varchar(8),
    STROKE_SHOULDER_PAIN_FLAG varchar(8),
    TKA_HIP_JOINT_OP_FLAG varchar(8),
    TKA_POSTOP_FUNC_ASSESS_FLAG varchar(8),
    ERH_TKA_REHAB_FLAG varchar(8),
    SCI_DX_FLAG varchar(8),
    SCI_NEURO_FUNC_ASSESS_FLAG varchar(8),
    ERH_SCI_REHAB_FLAG varchar(8),
    SCI_UTI_INFECT_FLAG varchar(8),
    NEURO_BLADDER_DX_FLAG varchar(8),
    INTERMITTENT_CATH_IMPL_FLAG varchar(8),
    MOTOR_FUNC_ASSESS_FLAG varchar(8),
    SPEECH_FUNC_ASSESS_FLAG varchar(8),
    SWALLOW_FUNC_ASSESS_FLAG varchar(8),
    ADL_IMPROVE_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_rehab_qctag_inp_rpt_99_final
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    RECORD_AT,
    ADMIT_AT,
    ADMIT_DEPT_ID,
    ADMIT_DEPT_NO,
    ADMIT_DEPT_NAME,
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    PRIMARY_OPER_NO,
    PRIMARY_OPER_NAME,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    REHAB_DISCH_DEPT_FLAG,
    IV_INFUSION_TREAT_FLAG,
    VTE_PROPH_STD_FLAG,
    VTE_OCCUR_FLAG,
    STROKE_DX_FLAG,
    ERH_STROKE_REHAB_FLAG,
    STROKE_SHOULDER_PREV_FLAG,
    STROKE_SHOULDER_PAIN_FLAG,
    TKA_HIP_JOINT_OP_FLAG,
    TKA_POSTOP_FUNC_ASSESS_FLAG,
    ERH_TKA_REHAB_FLAG,
    SCI_DX_FLAG,
    SCI_NEURO_FUNC_ASSESS_FLAG,
    ERH_SCI_REHAB_FLAG,
    SCI_UTI_INFECT_FLAG,
    NEURO_BLADDER_DX_FLAG,
    INTERMITTENT_CATH_IMPL_FLAG,
    MOTOR_FUNC_ASSESS_FLAG,
    SPEECH_FUNC_ASSESS_FLAG,
    SWALLOW_FUNC_ASSESS_FLAG,
    ADL_IMPROVE_FLAG,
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
    b.encounter_id_text AS ENCOUNTER_ID, -- 住院就诊ID
    b.encounter_type_code AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.encounter_type_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.encounter_type_name AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.person_id AS PERSON_ID, -- 患者ID
    b.full_name AS FULL_NAME, -- 患者姓名
    b.birth_date AS BIRTH_DATE, -- 出生日期
    b.gender_code AS GENDER_CODE, -- 性别代码
    b.gender_no AS GENDER_NO, -- 性别编号
    b.gender_name AS GENDER_NAME, -- 性别名称
    b.record_at AS RECORD_AT, -- 记录时间
    b.admit_at AS ADMIT_AT, -- 入院时间
    b.admit_dept_id AS ADMIT_DEPT_ID, -- 入院科室ID
    b.admit_dept_no AS ADMIT_DEPT_NO, -- 入院科室编号
    b.admit_dept_name AS ADMIT_DEPT_NAME, -- 入院科室名称
    b.discharge_at AS DISCHARGE_AT, -- 出院时间
    b.disch_dept_id AS DISCH_DEPT_ID, -- 出院科室ID
    b.disch_dept_no AS DISCH_DEPT_NO, -- 出院科室编号
    b.disch_dept_name AS DISCH_DEPT_NAME, -- 出院科室名称
    att.attending_doctor_id AS ATTENDING_DOCTOR_ID, -- 主治医生ID
    att.attending_doctor_no AS ATTENDING_DOCTOR_NO, -- 主治医生编号
    att.attending_doctor_name AS ATTENDING_DOCTOR_NAME, -- 主治医生姓名
    diag.primary_diag_no AS PRIMARY_DIAG_NO, -- 主要诊断编码
    diag.primary_diag_name AS PRIMARY_DIAG_NAME, -- 主要诊断名称
    surg.primary_oper_no AS PRIMARY_OPER_NO, -- 主要手术编码
    surg.primary_oper_name AS PRIMARY_OPER_NAME, -- 主要手术名称
    b.discharge_outcome_code AS DISCHARGE_OUTCOME_CODE, -- 出院转归代码
    b.discharge_outcome_no AS DISCHARGE_OUTCOME_NO, -- 出院转归编号
    b.discharge_outcome_name AS DISCHARGE_OUTCOME_NAME, -- 出院转归名称
    CASE WHEN b.disch_dept_name LIKE '%康复%' THEN '98175' ELSE '98176' END AS REHAB_DISCH_DEPT_FLAG, -- 康复医学科出院标志
    CASE WHEN COALESCE(ord.iv_infusion_flag, 0) = 1 THEN '98175' ELSE '98176' END AS IV_INFUSION_TREAT_FLAG, -- 静脉输液治疗标志
    CASE WHEN COALESCE(chart.vte_assess_flag, 0) = 1 AND (COALESCE(chart.vte_chart_prevention_flag, 0) = 1 OR COALESCE(ord.vte_order_prevention_flag, 0) = 1) THEN '98175' ELSE '98176' END AS VTE_PROPH_STD_FLAG, -- VTE规范预防标志
    CASE WHEN COALESCE(diag.vte_flag, 0) = 1 THEN '98175' ELSE '98176' END AS VTE_OCCUR_FLAG, -- VTE发生标志
    CASE WHEN COALESCE(diag.stroke_flag, 0) = 1 THEN '98175' ELSE '98176' END AS STROKE_DX_FLAG, -- 脑卒中诊断标志
    CASE WHEN COALESCE(diag.stroke_flag, 0) = 1 AND ord.first_rehab_order_at <= b.admit_at + INTERVAL '48 hours' THEN '98175' ELSE '98176' END AS ERH_STROKE_REHAB_FLAG, -- 脑卒中早期康复介入标志
    CASE WHEN COALESCE(diag.stroke_flag, 0) = 1 AND COALESCE(ord.shoulder_prev_flag, 0) = 1 THEN '98175' ELSE '98176' END AS STROKE_SHOULDER_PREV_FLAG, -- 脑卒中肩痛预防标志
    CASE WHEN COALESCE(diag.stroke_flag, 0) = 1 AND (COALESCE(diag.shoulder_pain_flag, 0) = 1 OR COALESCE(emrc.shoulder_pain_flag, 0) = 1) THEN '98175' ELSE '98176' END AS STROKE_SHOULDER_PAIN_FLAG, -- 脑卒中肩痛发生标志
    CASE WHEN COALESCE(surg.tka_hip_joint_flag, 0) = 1 THEN '98175' ELSE '98176' END AS TKA_HIP_JOINT_OP_FLAG, -- 髋膝关节置换手术标志
    CASE WHEN COALESCE(surg.tka_hip_joint_flag, 0) = 1 AND (COALESCE(emr.postop_assess_flag, 0) = 1 OR COALESCE(emrc.postop_assess_flag, 0) = 1) THEN '98175' ELSE '98176' END AS TKA_POSTOP_FUNC_ASSESS_FLAG, -- 关节置换术后功能评定标志
    CASE WHEN COALESCE(surg.tka_hip_joint_flag, 0) = 1 AND ord.first_rehab_order_at <= surg.first_surgery_end_at + INTERVAL '24 hours' THEN '98175' ELSE '98176' END AS ERH_TKA_REHAB_FLAG, -- 关节置换术后早期康复介入标志
    CASE WHEN COALESCE(diag.sci_flag, 0) = 1 THEN '98175' ELSE '98176' END AS SCI_DX_FLAG, -- 脊髓损伤诊断标志
    CASE WHEN COALESCE(diag.sci_flag, 0) = 1 AND (COALESCE(emr.neuro_assess_flag, 0) = 1 OR COALESCE(emrc.neuro_assess_flag, 0) = 1) THEN '98175' ELSE '98176' END AS SCI_NEURO_FUNC_ASSESS_FLAG, -- 脊髓损伤神经功能评定标志
    CASE WHEN COALESCE(diag.sci_flag, 0) = 1 AND ord.first_rehab_order_at <= b.admit_at + INTERVAL '48 hours' THEN '98175' ELSE '98176' END AS ERH_SCI_REHAB_FLAG, -- 脊髓损伤早期康复介入标志
    CASE WHEN COALESCE(diag.sci_flag, 0) = 1 AND COALESCE(diag.uti_flag, 0) = 1 THEN '98175' ELSE '98176' END AS SCI_UTI_INFECT_FLAG, -- 脊髓损伤泌尿系感染标志
    CASE WHEN COALESCE(diag.neuro_bladder_flag, 0) = 1 THEN '98175' ELSE '98176' END AS NEURO_BLADDER_DX_FLAG, -- 神经源性膀胱诊断标志
    CASE WHEN COALESCE(diag.neuro_bladder_flag, 0) = 1 AND (COALESCE(ord.intermittent_cath_flag, 0) = 1 OR COALESCE(emrc.intermittent_cath_flag, 0) = 1) THEN '98175' ELSE '98176' END AS INTERMITTENT_CATH_IMPL_FLAG, -- 间歇性导尿实施标志
    CASE WHEN COALESCE(emr.motor_assess_flag, 0) = 1 OR COALESCE(emrc.motor_assess_flag, 0) = 1 THEN '98175' ELSE '98176' END AS MOTOR_FUNC_ASSESS_FLAG, -- 运动功能评定标志
    CASE WHEN COALESCE(emr.speech_assess_flag, 0) = 1 OR COALESCE(emrc.speech_assess_flag, 0) = 1 THEN '98175' ELSE '98176' END AS SPEECH_FUNC_ASSESS_FLAG, -- 言语功能评定标志
    CASE WHEN COALESCE(emr.swallow_assess_flag, 0) = 1 OR COALESCE(emrc.swallow_assess_flag, 0) = 1 THEN '98175' ELSE '98176' END AS SWALLOW_FUNC_ASSESS_FLAG, -- 吞咽功能评定标志
    CASE WHEN COALESCE(emrc.adl_improve_flag, 0) = 1 THEN '98175' ELSE '98176' END AS ADL_IMPROVE_FLAG, -- ADL改善标志，按病历正文ADL/Barthel改善描述模糊匹配
    b.current_status AS CURRENT_STATUS, -- 当前状态
    b.hosp_scope_soid AS HOSP_SCOPE_SOID, -- 医疗机构范围SOID
    b.hospital_soid AS HOSPITAL_SOID, -- 院区SOID
    b.sys_soid AS SYS_SOID, -- 系统SOID
    0 AS IS_DEL, -- 删除标志
    b.created_at AS CREATED_AT, -- 创建时间
    clock_timestamp() AS MODIFIED_AT, -- 修改时间
    'HDW' AS SYS_DATA_SOURCE, -- 数据来源
    '0' AS IS_SYNC, -- 同步标志
    b.created_at AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    b.source_table_created_at AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    TO_CHAR(clock_timestamp(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地入库时间
FROM tmp.tmp_rehab_qctag_inp_rpt_01_base b
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_02_attending att
    ON b.encounter_id = att.encounter_id
    AND b.hosp_scope_soid = att.hosp_scope_soid
    AND b.sys_soid = att.sys_soid
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_03_diag diag
    ON b.encounter_id = diag.encounter_id
    AND b.hosp_scope_soid = diag.hosp_scope_soid
    AND b.sys_soid = diag.sys_soid
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_04_order ord
    ON b.encounter_id = ord.encounter_id
    AND b.hosp_scope_soid = ord.hosp_scope_soid
    AND b.sys_soid = ord.sys_soid
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_05_emr emr
    ON b.encounter_id = emr.encounter_id
    AND b.hosp_scope_soid = emr.hosp_scope_soid
    AND b.sys_soid = emr.sys_soid
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_06_surg surg
    ON b.encounter_id = surg.encounter_id
    AND b.hosp_scope_soid = surg.hosp_scope_soid
    AND b.sys_soid = surg.sys_soid
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_07_emr_content emrc
    ON b.encounter_id = emrc.encounter_id
    AND b.hosp_scope_soid = emrc.hosp_scope_soid
    AND b.sys_soid = emrc.sys_soid
LEFT JOIN tmp.tmp_rehab_qctag_inp_rpt_08_chart chart
    ON b.encounter_id = chart.encounter_id
    AND b.hosp_scope_soid = chart.hosp_scope_soid
    AND b.sys_soid = chart.sys_soid
;

DELETE FROM public.REHAB_QCTAG_INP_RPT t
USING tmp.tmp_rehab_qctag_inp_rpt_main m
WHERE
    t.ENCOUNTER_ID = m.encounter_id_text
    AND t.HOSP_SCOPE_SOID = m.hosp_scope_soid
    AND t.SYS_SOID = m.sys_soid
;

INSERT INTO public.REHAB_QCTAG_INP_RPT
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    RECORD_AT,
    ADMIT_AT,
    ADMIT_DEPT_ID,
    ADMIT_DEPT_NO,
    ADMIT_DEPT_NAME,
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    PRIMARY_OPER_NO,
    PRIMARY_OPER_NAME,
    DISCHARGE_OUTCOME_CODE,
    DISCHARGE_OUTCOME_NO,
    DISCHARGE_OUTCOME_NAME,
    REHAB_DISCH_DEPT_FLAG,
    IV_INFUSION_TREAT_FLAG,
    VTE_PROPH_STD_FLAG,
    VTE_OCCUR_FLAG,
    STROKE_DX_FLAG,
    ERH_STROKE_REHAB_FLAG,
    STROKE_SHOULDER_PREV_FLAG,
    STROKE_SHOULDER_PAIN_FLAG,
    TKA_HIP_JOINT_OP_FLAG,
    TKA_POSTOP_FUNC_ASSESS_FLAG,
    ERH_TKA_REHAB_FLAG,
    SCI_DX_FLAG,
    SCI_NEURO_FUNC_ASSESS_FLAG,
    ERH_SCI_REHAB_FLAG,
    SCI_UTI_INFECT_FLAG,
    NEURO_BLADDER_DX_FLAG,
    INTERMITTENT_CATH_IMPL_FLAG,
    MOTOR_FUNC_ASSESS_FLAG,
    SPEECH_FUNC_ASSESS_FLAG,
    SWALLOW_FUNC_ASSESS_FLAG,
    ADL_IMPROVE_FLAG,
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
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 住院就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编号
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.RECORD_AT AS RECORD_AT, -- 记录时间
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID, -- 入院科室ID
    f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO, -- 入院科室编号
    f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME, -- 入院科室名称
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.DISCH_DEPT_ID AS DISCH_DEPT_ID, -- 出院科室ID
    f.DISCH_DEPT_NO AS DISCH_DEPT_NO, -- 出院科室编号
    f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME, -- 出院科室名称
    f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID, -- 主治医生ID
    f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO, -- 主治医生编号
    f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME, -- 主治医生姓名
    f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, -- 主要诊断编码
    f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, -- 主要诊断名称
    f.PRIMARY_OPER_NO AS PRIMARY_OPER_NO, -- 主要手术编码
    f.PRIMARY_OPER_NAME AS PRIMARY_OPER_NAME, -- 主要手术名称
    f.DISCHARGE_OUTCOME_CODE AS DISCHARGE_OUTCOME_CODE, -- 出院转归代码
    f.DISCHARGE_OUTCOME_NO AS DISCHARGE_OUTCOME_NO, -- 出院转归编号
    f.DISCHARGE_OUTCOME_NAME AS DISCHARGE_OUTCOME_NAME, -- 出院转归名称
    f.REHAB_DISCH_DEPT_FLAG AS REHAB_DISCH_DEPT_FLAG, -- 康复医学科出院标志
    f.IV_INFUSION_TREAT_FLAG AS IV_INFUSION_TREAT_FLAG, -- 静脉输液治疗标志
    f.VTE_PROPH_STD_FLAG AS VTE_PROPH_STD_FLAG, -- VTE规范预防标志
    f.VTE_OCCUR_FLAG AS VTE_OCCUR_FLAG, -- VTE发生标志
    f.STROKE_DX_FLAG AS STROKE_DX_FLAG, -- 脑卒中诊断标志
    f.ERH_STROKE_REHAB_FLAG AS ERH_STROKE_REHAB_FLAG, -- 脑卒中早期康复介入标志
    f.STROKE_SHOULDER_PREV_FLAG AS STROKE_SHOULDER_PREV_FLAG, -- 脑卒中肩痛预防标志
    f.STROKE_SHOULDER_PAIN_FLAG AS STROKE_SHOULDER_PAIN_FLAG, -- 脑卒中肩痛发生标志
    f.TKA_HIP_JOINT_OP_FLAG AS TKA_HIP_JOINT_OP_FLAG, -- 髋膝关节置换手术标志
    f.TKA_POSTOP_FUNC_ASSESS_FLAG AS TKA_POSTOP_FUNC_ASSESS_FLAG, -- 关节置换术后功能评定标志
    f.ERH_TKA_REHAB_FLAG AS ERH_TKA_REHAB_FLAG, -- 关节置换术后早期康复介入标志
    f.SCI_DX_FLAG AS SCI_DX_FLAG, -- 脊髓损伤诊断标志
    f.SCI_NEURO_FUNC_ASSESS_FLAG AS SCI_NEURO_FUNC_ASSESS_FLAG, -- 脊髓损伤神经功能评定标志
    f.ERH_SCI_REHAB_FLAG AS ERH_SCI_REHAB_FLAG, -- 脊髓损伤早期康复介入标志
    f.SCI_UTI_INFECT_FLAG AS SCI_UTI_INFECT_FLAG, -- 脊髓损伤泌尿系感染标志
    f.NEURO_BLADDER_DX_FLAG AS NEURO_BLADDER_DX_FLAG, -- 神经源性膀胱诊断标志
    f.INTERMITTENT_CATH_IMPL_FLAG AS INTERMITTENT_CATH_IMPL_FLAG, -- 间歇性导尿实施标志
    f.MOTOR_FUNC_ASSESS_FLAG AS MOTOR_FUNC_ASSESS_FLAG, -- 运动功能评定标志
    f.SPEECH_FUNC_ASSESS_FLAG AS SPEECH_FUNC_ASSESS_FLAG, -- 言语功能评定标志
    f.SWALLOW_FUNC_ASSESS_FLAG AS SWALLOW_FUNC_ASSESS_FLAG, -- 吞咽功能评定标志
    f.ADL_IMPROVE_FLAG AS ADL_IMPROVE_FLAG, -- ADL改善标志
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 院区SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地入库时间
FROM tmp.tmp_rehab_qctag_inp_rpt_99_final f
;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_99_final;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_08_chart;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_07_emr_content;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_06_surg;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_05_emr;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_04_order;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_03_diag;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_02_attending;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_01_base;

DROP TABLE IF EXISTS tmp.tmp_rehab_qctag_inp_rpt_main;

