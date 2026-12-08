-- ============================================================
-- ET_QCTAG_RESUS 抽取脚本
-- 专业: 急诊医学专业
-- 目标表: public.ET_QCTAG_RESUS (急诊急救专项_急诊抢救记录)
-- 数据源: HDW ods schema -> public
-- 规则: 主临时表 UNION 增量捕获 ${QCTAG_INCREMENT_TIME}，tmp_99_final，DELETE USING，INSERT INTO public
-- flag 值域：98175=是，98176=否
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_main;

CREATE TABLE tmp.tmp_et_qctag_resus_main
(
    ET_RESUS_ID varchar(64),
    source_resus_id numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric
);

INSERT INTO tmp.tmp_et_qctag_resus_main
(
    ET_RESUS_ID,
    source_resus_id,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    source_encounter_id,
    source_hospital_soid
)
SELECT DISTINCT
    CAST(rs.cycle_emergency_rescue_status_id AS VARCHAR) AS ET_RESUS_ID,
    rs.cycle_emergency_rescue_status_id AS source_resus_id,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    rs.encounter_id AS source_encounter_id,
    rs.hospital_soid AS source_hospital_soid
FROM ods_win60.cycle_emergency_rescue_status rs
INNER JOIN ods_win60.outpatient_encounter oe
    ON rs.encounter_id = oe.encounter_id AND rs.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
WHERE COALESCE(rs.is_del, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND CAST(oe.encounter_type_code AS VARCHAR) = '138139'
    AND org.id IS NOT NULL
    AND rs.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(rs.cycle_emergency_rescue_status_id AS VARCHAR) AS ET_RESUS_ID,
    rs.cycle_emergency_rescue_status_id AS source_resus_id,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    rs.encounter_id AS source_encounter_id,
    rs.hospital_soid AS source_hospital_soid
FROM ods_win60.cycle_emergency_rescue_status rs
INNER JOIN ods_win60.outpatient_encounter oe
    ON rs.encounter_id = oe.encounter_id AND rs.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.cis_outpatient_encounter cis
    ON oe.encounter_id = cis.encounter_id AND oe.hospital_soid = cis.hospital_soid
WHERE COALESCE(rs.is_del, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND CAST(oe.encounter_type_code AS VARCHAR) = '138139'
    AND org.id IS NOT NULL
    AND COALESCE(cis.lake_del_flag, 0) = 0
    AND cis.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(rs.cycle_emergency_rescue_status_id AS VARCHAR) AS ET_RESUS_ID,
    rs.cycle_emergency_rescue_status_id AS source_resus_id,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    rs.encounter_id AS source_encounter_id,
    rs.hospital_soid AS source_hospital_soid
FROM ods_win60.cycle_emergency_rescue_status rs
INNER JOIN ods_win60.outpatient_encounter oe
    ON rs.encounter_id = oe.encounter_id AND rs.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
INNER JOIN ods_win60.emergency_outcome eo
    ON oe.encounter_id = eo.encounter_id AND oe.hospital_soid = eo.hospital_soid
WHERE COALESCE(rs.is_del, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND CAST(oe.encounter_type_code AS VARCHAR) = '138139'
    AND org.id IS NOT NULL
    AND eo.lake_del_flag = 0
    AND eo.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(rs.cycle_emergency_rescue_status_id AS VARCHAR) AS ET_RESUS_ID,
    rs.cycle_emergency_rescue_status_id AS source_resus_id,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID,
    rs.encounter_id AS source_encounter_id,
    rs.hospital_soid AS source_hospital_soid
FROM ods_win60.cycle_emergency_rescue_status rs
INNER JOIN ods_win60.outpatient_encounter oe
    ON rs.encounter_id = oe.encounter_id AND rs.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
WHERE COALESCE(rs.is_del, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND CAST(oe.encounter_type_code AS VARCHAR) = '138139'
    AND org.id IS NOT NULL
    AND oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_et_qctag_resus_main_key
ON tmp.tmp_et_qctag_resus_main
(
    ET_RESUS_ID,
    source_resus_id,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    source_encounter_id,
    source_hospital_soid
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_01_prior_resus;

CREATE TABLE tmp.tmp_et_qctag_resus_01_prior_resus
(
    ET_RESUS_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    PRIOR_RESUS_FLAG varchar(8)
);

INSERT INTO tmp.tmp_et_qctag_resus_01_prior_resus
(
    ET_RESUS_ID, HOSP_SCOPE_SOID, SYS_SOID, PRIOR_RESUS_FLAG
)
SELECT
    m.ET_RESUS_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    CASE WHEN COUNT(rs_prior.cycle_emergency_rescue_status_id) > 0 THEN '98175' ELSE '98176' END AS PRIOR_RESUS_FLAG
FROM tmp.tmp_et_qctag_resus_main m
INNER JOIN ods_win60.cycle_emergency_rescue_status rs
    ON m.source_resus_id = rs.cycle_emergency_rescue_status_id
LEFT JOIN ods_win60.cycle_emergency_rescue_status rs_prior
    ON rs.encounter_id = rs_prior.encounter_id
    AND rs.hospital_soid = rs_prior.hospital_soid
    AND rs_prior.busi_occur_time < rs.busi_occur_time
    AND rs_prior.is_del = 0
WHERE COALESCE(rs.is_del, 0) = 0
GROUP BY m.ET_RESUS_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_02_cpr_order;

CREATE TABLE tmp.tmp_et_qctag_resus_02_cpr_order
(
    ET_RESUS_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    CPR_FLAG varchar(8),
    CPR_EXEC_FLAG varchar(8),
    CPR_MONITOR_FLAG varchar(8)
);

INSERT INTO tmp.tmp_et_qctag_resus_02_cpr_order
(
    ET_RESUS_ID, HOSP_SCOPE_SOID, SYS_SOID, CPR_FLAG, CPR_EXEC_FLAG, CPR_MONITOR_FLAG
)
SELECT
    m.ET_RESUS_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(coi.cli_order_item_content, '')) ~ '(心肺复苏|cpr|cardiopulmonary)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CPR_FLAG,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(coi.cli_order_item_content, '')) ~ '(心肺复苏|cpr|cardiopulmonary)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CPR_EXEC_FLAG,
    CASE WHEN MAX(CASE WHEN LOWER(COALESCE(coi.cli_order_item_content, '')) ~ '(监测|etco2|按压|质量监测)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CPR_MONITOR_FLAG
FROM tmp.tmp_et_qctag_resus_main m
INNER JOIN ods_win60.cycle_emergency_rescue_status rs
    ON m.source_resus_id = rs.cycle_emergency_rescue_status_id
LEFT JOIN ods_win60.clinical_order co
    ON rs.encounter_id = co.encounter_id AND rs.hospital_soid = co.hospital_soid
LEFT JOIN ods_win60.clinical_order_item coi
    ON co.cli_order_id = coi.cli_order_id AND co.hospital_soid = coi.hospital_soid
WHERE COALESCE(rs.is_del, 0) = 0
    AND (co.cli_order_id IS NULL OR COALESCE(co.lake_del_flag, 0) = 0)
    AND (coi.cli_order_item_id IS NULL OR COALESCE(coi.lake_del_flag, 0) = 0)
GROUP BY m.ET_RESUS_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_03_emr_flags;

CREATE TABLE tmp.tmp_et_qctag_resus_03_emr_flags
(
    ET_RESUS_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    RESUS_SUCC_FLAG varchar(8),
    PREHOSP_CA_FLAG varchar(8),
    CA_FLAG varchar(8),
    RESUS_COMA_FLAG varchar(8),
    TTM_FLAG varchar(8),
    SURVIVE_FLAG varchar(8)
);

INSERT INTO tmp.tmp_et_qctag_resus_03_emr_flags
(
    ET_RESUS_ID, HOSP_SCOPE_SOID, SYS_SOID,
    RESUS_SUCC_FLAG, PREHOSP_CA_FLAG, CA_FLAG, RESUS_COMA_FLAG, TTM_FLAG, SURVIVE_FLAG
)
SELECT
    m.ET_RESUS_ID,
    m.HOSP_SCOPE_SOID,
    m.SYS_SOID,
    CASE WHEN MAX(CASE WHEN ed.data_element_ext_id = 'SJY.4.5141728501306212918' AND COALESCE(ed.data_element_plain_text, '') LIKE '%是%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS RESUS_SUCC_FLAG,
    CASE WHEN MAX(CASE WHEN ed.data_element_ext_id = 'SJY.4.4845751772607131804' AND COALESCE(ed.data_element_plain_text, '') LIKE '%院前%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS PREHOSP_CA_FLAG,
    CASE WHEN MAX(CASE WHEN ed.data_element_ext_id = 'SJY.4.4845751772607131804' AND COALESCE(ed.data_element_plain_text, '') LIKE '%院内%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS CA_FLAG,
    CASE WHEN MAX(CASE WHEN ed.data_element_ext_id = 'SJY.4.4966934295456902486' AND COALESCE(ed.data_element_plain_text, '') LIKE '%是%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS RESUS_COMA_FLAG,
    CASE WHEN MAX(CASE WHEN ed.data_element_ext_id = 'SJY.4.5756502724872745594' AND COALESCE(ed.data_element_plain_text, '') LIKE '%是%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS TTM_FLAG,
    CASE WHEN MAX(CASE WHEN ed.data_element_ext_id = 'SJY.4.4764079403365290291' AND COALESCE(ed.data_element_plain_text, '') LIKE '%是%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS SURVIVE_FLAG
FROM tmp.tmp_et_qctag_resus_main m
INNER JOIN ods_win60.cycle_emergency_rescue_status rs
    ON m.source_resus_id = rs.cycle_emergency_rescue_status_id
LEFT JOIN ods_win60.emg_emr_set ems
    ON rs.encounter_id = ems.encounter_id AND rs.hospital_soid = ems.hospital_soid
LEFT JOIN ods_win60.emg_emr_data_element ed
    ON ems.emg_emr_set_id = ed.emg_emr_set_id AND ems.hospital_soid = ed.hospital_soid
WHERE COALESCE(rs.is_del, 0) = 0
    AND (ems.emg_emr_set_id IS NULL OR COALESCE(ems.lake_del_flag, 0) = 0)
    AND (ed.emg_emr_data_element_id IS NULL OR COALESCE(ed.lake_del_flag, 0) = 0)
    AND (ed.data_element_type_code IS NULL OR CAST(ed.data_element_type_code AS VARCHAR) = 'EMR.5212141358867683328')
GROUP BY m.ET_RESUS_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID
;

DROP TABLE IF EXISTS tmp.tmp_et_qctag_resus_99_final;

CREATE TABLE tmp.tmp_et_qctag_resus_99_final
(
    ET_RESUS_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    RESUS_ADM_AT TIMESTAMP,
    RESUS_LEAVE_AT TIMESTAMP,
    RESUS_STAY_MINUTES numeric(9,2),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    CPR_FLAG varchar(8),
    CPR_MONITOR_FLAG varchar(8),
    CA_FLAG varchar(8),
    PREHOSP_CA_FLAG varchar(8),
    RESUS_SUCC_FLAG varchar(8),
    RESUS_COMA_FLAG varchar(8),
    TTM_FLAG varchar(8),
    SURVIVE_FLAG varchar(8),
    ECPR_FLAG varchar(8),
    ECPR_DUR_MIN numeric(9,2),
    RESUS_ADM_FLAG varchar(8),
    RESUS_LEAVE_FLAG varchar(8),
    CPR_EXEC_FLAG varchar(8),
    CA_RESUS_SUCC_FLAG varchar(8),
    SURVIVE_HOUR numeric(9,2),
    SURVIVE_NEXT_RESUS_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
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

INSERT INTO tmp.tmp_et_qctag_resus_99_final
(
    ET_RESUS_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    RESUS_ADM_AT,
    RESUS_LEAVE_AT,
    RESUS_STAY_MINUTES,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    CPR_FLAG,
    CPR_MONITOR_FLAG,
    CA_FLAG,
    PREHOSP_CA_FLAG,
    RESUS_SUCC_FLAG,
    RESUS_COMA_FLAG,
    TTM_FLAG,
    SURVIVE_FLAG,
    ECPR_FLAG,
    ECPR_DUR_MIN,
    RESUS_ADM_FLAG,
    RESUS_LEAVE_FLAG,
    CPR_EXEC_FLAG,
    CA_RESUS_SUCC_FLAG,
    SURVIVE_HOUR,
    SURVIVE_NEXT_RESUS_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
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
SELECT DISTINCT ON (ET_RESUS_ID, SYS_SOID, HOSP_SCOPE_SOID)
    m.ET_RESUS_ID AS ET_RESUS_ID, -- 急诊抢救ID
    CAST(rs.encounter_id AS VARCHAR) AS ENCOUNTER_ID, -- 就诊ID
    CAST(oe.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CAST(COALESCE(rs.person_id, oe.person_id) AS VARCHAR) AS PERSON_ID, -- 患者ID
    CASE WHEN rs.node_type_name LIKE '%入区%' THEN rs.busi_occur_time ELSE rs.busi_occur_time END AS RESUS_ADM_AT, -- 入抢救区时间
    CASE WHEN rs.node_type_name LIKE '%出区%' THEN rs.operate_time ELSE rs.operate_time END AS RESUS_LEAVE_AT, -- 出抢救区时间
    CASE WHEN CASE WHEN rs.node_type_name LIKE '%入区%' THEN rs.busi_occur_time ELSE rs.busi_occur_time END IS NOT NULL AND CASE WHEN rs.node_type_name LIKE '%出区%' THEN rs.operate_time ELSE rs.operate_time END IS NOT NULL THEN CAST(EXTRACT(EPOCH FROM (CASE WHEN rs.node_type_name LIKE '%出区%' THEN rs.operate_time ELSE rs.operate_time END - CASE WHEN rs.node_type_name LIKE '%入区%' THEN rs.busi_occur_time ELSE rs.busi_occur_time END)) / 60.0 AS NUMERIC(9,2)) END AS RESUS_STAY_MINUTES, -- 抢救停留分钟
    CAST(dept.org_id AS VARCHAR) AS DEPARTMENT_ID, -- 科室ID
    dept.org_no AS DEPARTMENT_NO, -- 科室编号
    dept.org_name AS DEPARTMENT_NAME, -- 科室名称
    CASE WHEN COALESCE(cpr.CPR_FLAG, '98176') = '98175' OR LOWER(COALESCE(rs.node_content, '')) ~ '(心肺复苏|cpr|cardiopulmonary)' THEN '98175' ELSE '98176' END AS CPR_FLAG, -- CPR标志
    CASE WHEN COALESCE(cpr.CPR_MONITOR_FLAG, '98176') = '98175' OR LOWER(COALESCE(rs.node_content, '')) ~ '(监测|etco2|按压|质量监测)' THEN '98175' ELSE '98176' END AS CPR_MONITOR_FLAG, -- CPR质量监测标志
    CASE WHEN COALESCE(emr.CA_FLAG, '98176') = '98175' OR LOWER(COALESCE(rs.node_content, '')) LIKE '%院内%' THEN '98175' ELSE '98176' END AS CA_FLAG, -- 院内心脏骤停标志
    CASE WHEN COALESCE(emr.PREHOSP_CA_FLAG, '98176') = '98175' OR LOWER(COALESCE(rs.node_content, '')) LIKE '%院前%' THEN '98175' ELSE '98176' END AS PREHOSP_CA_FLAG, -- 院前心脏骤停标志
    COALESCE(emr.RESUS_SUCC_FLAG, '98176') AS RESUS_SUCC_FLAG, -- 复苏成功标志
    COALESCE(emr.RESUS_COMA_FLAG, '98176') AS RESUS_COMA_FLAG, -- 复苏后昏迷标志
    COALESCE(emr.TTM_FLAG, '98176') AS TTM_FLAG, -- 目标体温管理标志
    COALESCE(emr.SURVIVE_FLAG, '98176') AS SURVIVE_FLAG, -- 存活标志
    '98176' AS ECPR_FLAG, -- ECPR标志
    CAST(0 AS NUMERIC(9,2)) AS ECPR_DUR_MIN, -- ECPR时长分钟
    CASE WHEN rs.node_type_name LIKE '%入区%' THEN '98175' ELSE '98176' END AS RESUS_ADM_FLAG, -- 入抢救区标志
    CASE WHEN rs.node_type_name LIKE '%出区%' THEN '98175' ELSE '98176' END AS RESUS_LEAVE_FLAG, -- 出抢救区标志
    CASE WHEN COALESCE(cpr.CPR_EXEC_FLAG, '98176') = '98175' OR LOWER(COALESCE(rs.node_content, '')) ~ '(心肺复苏|cpr|cardiopulmonary)' THEN '98175' ELSE '98176' END AS CPR_EXEC_FLAG, -- 执行CPR标志
    COALESCE(emr.RESUS_SUCC_FLAG, '98176') AS CA_RESUS_SUCC_FLAG, -- CA复苏成功标志
    CAST(0 AS NUMERIC(9,2)) AS SURVIVE_HOUR, -- 存活小时
    CASE WHEN COALESCE(pr.PRIOR_RESUS_FLAG, '98176') = '98175' AND COALESCE(emr.SURVIVE_FLAG, '98176') = '98175' THEN '98175' ELSE '98176' END AS SURVIVE_NEXT_RESUS_FLAG, -- 存活至下次抢救标志
    CAST(COALESCE(rs.node_type_name, rs.node_content) AS VARCHAR) AS CURRENT_STATUS, -- 当前状态
    CAST(oe.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(oe.hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    m.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    'WIN60' AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(rs.is_del, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(rs.created_at, rs.busi_occur_time) AS CREATED_AT, -- 创建时间
    COALESCE(rs.modified_at, rs.operate_time, rs.busi_occur_time, rs.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'WIN60' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(GREATEST(rs.lake_modified_at, oe.lake_modified_at, cis.lake_modified_at) AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_et_qctag_resus_main m
INNER JOIN ods_win60.cycle_emergency_rescue_status rs
    ON m.source_resus_id = rs.cycle_emergency_rescue_status_id
INNER JOIN ods_win60.outpatient_encounter oe
    ON m.source_encounter_id = oe.encounter_id AND m.source_hospital_soid = oe.hospital_soid
LEFT JOIN ods_win60.cis_outpatient_encounter cis
    ON oe.encounter_id = cis.encounter_id AND oe.hospital_soid = cis.hospital_soid
LEFT JOIN ods_win60.organization dept
    ON cis.enc_dept_id = dept.org_id AND cis.hospital_soid = dept.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN tmp.tmp_et_qctag_resus_01_prior_resus pr
    ON m.ET_RESUS_ID = pr.ET_RESUS_ID AND m.HOSP_SCOPE_SOID = pr.HOSP_SCOPE_SOID AND m.SYS_SOID = pr.SYS_SOID
LEFT JOIN tmp.tmp_et_qctag_resus_02_cpr_order cpr
    ON m.ET_RESUS_ID = cpr.ET_RESUS_ID AND m.HOSP_SCOPE_SOID = cpr.HOSP_SCOPE_SOID AND m.SYS_SOID = cpr.SYS_SOID
LEFT JOIN tmp.tmp_et_qctag_resus_03_emr_flags emr
    ON m.ET_RESUS_ID = emr.ET_RESUS_ID AND m.HOSP_SCOPE_SOID = emr.HOSP_SCOPE_SOID AND m.SYS_SOID = emr.SYS_SOID
WHERE COALESCE(rs.is_del, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND (cis.encounter_id IS NULL OR COALESCE(cis.lake_del_flag, 0) = 0)
ORDER BY
    ET_RESUS_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.ET_QCTAG_RESUS t
USING tmp.tmp_et_qctag_resus_99_final f
WHERE
    t.ET_RESUS_ID = f.ET_RESUS_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.ET_QCTAG_RESUS
(
    ET_RESUS_ID, -- 急诊抢救ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    RESUS_ADM_AT, -- 入抢救区时间
    RESUS_LEAVE_AT, -- 出抢救区时间
    RESUS_STAY_MINUTES, -- 抢救停留分钟
    DEPARTMENT_ID, -- 科室ID
    DEPARTMENT_NO, -- 科室编号
    DEPARTMENT_NAME, -- 科室名称
    CPR_FLAG, -- CPR标志
    CPR_MONITOR_FLAG, -- CPR质量监测标志
    CA_FLAG, -- 院内心脏骤停标志
    PREHOSP_CA_FLAG, -- 院前心脏骤停标志
    RESUS_SUCC_FLAG, -- 复苏成功标志
    RESUS_COMA_FLAG, -- 复苏后昏迷标志
    TTM_FLAG, -- 目标体温管理标志
    SURVIVE_FLAG, -- 存活标志
    ECPR_FLAG, -- ECPR标志
    ECPR_DUR_MIN, -- ECPR时长分钟
    RESUS_ADM_FLAG, -- 入抢救区标志
    RESUS_LEAVE_FLAG, -- 出抢救区标志
    CPR_EXEC_FLAG, -- 执行CPR标志
    CA_RESUS_SUCC_FLAG, -- CA复苏成功标志
    SURVIVE_HOUR, -- 存活小时
    SURVIVE_NEXT_RESUS_FLAG, -- 存活至下次抢救标志
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医院范围SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.ET_RESUS_ID AS ET_RESUS_ID, -- 急诊抢救ID
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.RESUS_ADM_AT AS RESUS_ADM_AT, -- 入抢救区时间
    f.RESUS_LEAVE_AT AS RESUS_LEAVE_AT, -- 出抢救区时间
    f.RESUS_STAY_MINUTES AS RESUS_STAY_MINUTES, -- 抢救停留分钟
    f.DEPARTMENT_ID AS DEPARTMENT_ID, -- 科室ID
    f.DEPARTMENT_NO AS DEPARTMENT_NO, -- 科室编号
    f.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 科室名称
    f.CPR_FLAG AS CPR_FLAG, -- CPR标志
    f.CPR_MONITOR_FLAG AS CPR_MONITOR_FLAG, -- CPR质量监测标志
    f.CA_FLAG AS CA_FLAG, -- 院内心脏骤停标志
    f.PREHOSP_CA_FLAG AS PREHOSP_CA_FLAG, -- 院前心脏骤停标志
    f.RESUS_SUCC_FLAG AS RESUS_SUCC_FLAG, -- 复苏成功标志
    f.RESUS_COMA_FLAG AS RESUS_COMA_FLAG, -- 复苏后昏迷标志
    f.TTM_FLAG AS TTM_FLAG, -- 目标体温管理标志
    f.SURVIVE_FLAG AS SURVIVE_FLAG, -- 存活标志
    f.ECPR_FLAG AS ECPR_FLAG, -- ECPR标志
    f.ECPR_DUR_MIN AS ECPR_DUR_MIN, -- ECPR时长分钟
    f.RESUS_ADM_FLAG AS RESUS_ADM_FLAG, -- 入抢救区标志
    f.RESUS_LEAVE_FLAG AS RESUS_LEAVE_FLAG, -- 出抢救区标志
    f.CPR_EXEC_FLAG AS CPR_EXEC_FLAG, -- 执行CPR标志
    f.CA_RESUS_SUCC_FLAG AS CA_RESUS_SUCC_FLAG, -- CA复苏成功标志
    f.SURVIVE_HOUR AS SURVIVE_HOUR, -- 存活小时
    f.SURVIVE_NEXT_RESUS_FLAG AS SURVIVE_NEXT_RESUS_FLAG, -- 存活至下次抢救标志
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_et_qctag_resus_99_final f
;

