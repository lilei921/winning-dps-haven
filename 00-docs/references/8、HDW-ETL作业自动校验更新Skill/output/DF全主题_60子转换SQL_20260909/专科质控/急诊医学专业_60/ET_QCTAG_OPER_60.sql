-- group: QC-急诊医学专业
-- job_id: 503268305499842562
-- job_name: ET_QCTAG_OPER_60
-- job_update_time: 2026-06-25 21:41:21
-- exported_at: 2026-07-07T10:28:07
-- ============================================================
-- ET_QCTAG_OPER 抽取脚本
-- 专业: 急诊医学专业
-- 目标表: public.ET_QCTAG_OPER (急诊急救专项_急诊操作记录)
-- 数据源: HDW ods schema
-- 规则: 主临时表仅捕获增量重建 key；所有参与 ODS 表使用 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量。
-- EM ODS source profile (auto-detected at generation time)
-- profile_source: 172.16.7.163:5436/HOSPITAL_HDW_GA2601
--   ods_win60.cis_outpatient_encounter: no
--   ods_win60.emergency_outcome: no
--   ods_win60.cycle_emergency_rescue_status: yes
--   ods_win60.emg_emr_data_element: yes
--   ods_win60.emg_emr_set: yes
-- RESUS mapping mode: formal
-- ENCOUNTER visit_way: proxy, return_to: proxy
-- RESUS EMG flags: formal (join: emg_emr_data_element -> emg_emr_set -> encounter_id)
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_main;

CREATE TABLE tmp.tmp_et_qctag_oper_main
(
    ET_OPER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_et_qctag_oper_main
(
    ET_OPER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oi.cli_order_item_id AS VARCHAR) AS ET_OPER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.clinical_order_item oi
INNER JOIN ods_win60.clinical_order co
    ON oi.cli_order_id = co.cli_order_id
    AND oi.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON co.encounter_id = oe.encounter_id
    AND co.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oi.cli_order_item_id AS VARCHAR) AS ET_OPER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.clinical_order_item oi
INNER JOIN ods_win60.clinical_order co
    ON oi.cli_order_id = co.cli_order_id
    AND oi.hospital_soid = co.hospital_soid
INNER JOIN ods_win60.outpatient_encounter oe
    ON co.encounter_id = oe.encounter_id
    AND co.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_et_qctag_oper_main_key
ON tmp.tmp_et_qctag_oper_main
(
    ET_OPER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_01_base;

CREATE TABLE tmp.tmp_et_qctag_oper_01_base
(
    ET_OPER_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    OPER_FLAG varchar(8),
    OPER_AT TIMESTAMP,
    OPER_TYPE_NO varchar(32),
    OPER_TYPE_NAME varchar(64),
    PVC_FLAG varchar(8),
    CVC_FLAG varchar(8),
    PICC_FLAG varchar(8),
    PORT_FLAG varchar(8),
    ARTERY_CATH_FLAG varchar(8),
    CATH_COMP_FLAG varchar(8),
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

INSERT INTO tmp.tmp_et_qctag_oper_01_base
(
    ET_OPER_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    OPER_FLAG,
    OPER_AT,
    OPER_TYPE_NO,
    OPER_TYPE_NAME,
    PVC_FLAG,
    CVC_FLAG,
    PICC_FLAG,
    PORT_FLAG,
    ARTERY_CATH_FLAG,
    CATH_COMP_FLAG,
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
SELECT
    m.ET_OPER_ID,
    oe.encounter_id_text AS ENCOUNTER_ID,
    '138139' AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(oe.enc_dept_id, oe.first_visited_dept_id, oe.visited_dept_id) AS VARCHAR) AS DEPARTMENT_ID,
    CAST(COALESCE(oe.enc_dept_no, oe.first_visited_dept_no, oe.visited_dept_no) AS VARCHAR) AS DEPARTMENT_NO,
    CAST(COALESCE(oe.enc_dept_name, oe.first_visited_dept_name, oe.visited_dept_name) AS VARCHAR) AS DEPARTMENT_NAME,
    CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(清创|缝合|切开|引流|气管插管|导尿|picc|cvc|中心静脉|动脉置管)' THEN '98175' ELSE '98176' END AS OPER_FLAG,
    COALESCE(co.prescribed_at, co.begin_at, oi.created_at) AS OPER_AT,
    CAST(oi.cs_type_code AS VARCHAR) AS OPER_TYPE_NO,
    CAST(COALESCE(oi.cs_name, oi.cli_order_item_content) AS VARCHAR) AS OPER_TYPE_NAME,
    CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(外周|pvc|留置针|静脉留置)' THEN '98175' ELSE '98176' END AS PVC_FLAG,
    CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(cvc|中心静脉|锁骨下|颈内|股静脉)' THEN '98175' ELSE '98176' END AS CVC_FLAG,
    CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ 'picc' THEN '98175' ELSE '98176' END AS PICC_FLAG,
    CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(输液港|port|植入式)' THEN '98175' ELSE '98176' END AS PORT_FLAG,
    CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(动脉置管|动脉导管|动脉穿刺)' THEN '98175' ELSE '98176' END AS ARTERY_CATH_FLAG,
    CASE WHEN LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(并发症|感染|气胸|血胸|误穿)' THEN '98175' ELSE '98176' END AS CATH_COMP_FLAG,
    CAST(COALESCE(oe.encounter_status_des, CAST(oe.encounter_status AS VARCHAR)) AS VARCHAR) AS CURRENT_STATUS,
    oe.hospital_area_id_text AS HOSPITAL_AREA_ID,
    oe.hospital_area_id_text AS HOSPITAL_AREA_NO,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    CAST(COALESCE(oe.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    COALESCE(oe.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(oe.modified_at, oe.lake_modified_at, clock_timestamp()) AS MODIFIED_AT,
    'ODS' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(oe.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_et_qctag_oper_main m
INNER JOIN (
    SELECT
        cli_order_item_id,
        CAST(cli_order_item_id AS VARCHAR) AS item_id_text,
        cli_order_id,
        hospital_soid,
        cs_name,
        cli_order_item_content,
        advice,
        cs_type_code,
        created_at,
        lake_del_flag
    FROM ods_win60.clinical_order_item
) oi
    ON m.ET_OPER_ID = oi.item_id_text
INNER JOIN ods_win60.clinical_order co
    ON oi.cli_order_id = co.cli_order_id
    AND oi.hospital_soid = co.hospital_soid
INNER JOIN (
    SELECT
        encounter_id,
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        hospital_soid,
        CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
        hospital_area_id,
        CAST(hospital_area_id AS VARCHAR) AS hospital_area_id_text,
        person_id,
        patient_name,
        encounter_type_code,
        encounter_type_des,
        enc_dept_id,
        first_visited_dept_id,
        visited_dept_id,
        enc_dept_no,
        first_visited_dept_no,
        visited_dept_no,
        enc_dept_name,
        first_visited_dept_name,
        visited_dept_name,
        first_visited_at,
        last_finish_at,
        first_finish_at,
        first_visited_doctor_id,
        first_visited_doctor_no,
        first_visited_doctor_name,
        encounter_status,
        encounter_status_des,
        visited_at,
        scheduled_at,
        init_visit_flag,
        lake_del_flag,
        is_del,
        created_at,
        modified_at,
        lake_modified_at
    FROM ods_win60.outpatient_encounter
) oe
    ON co.encounter_id = oe.encounter_id
    AND co.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
LEFT JOIN public.value_set enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
    oe.encounter_type_code = 138139
    AND COALESCE(oe.lake_del_flag, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND COALESCE(oi.lake_del_flag, 0) = 0
    AND COALESCE(co.lake_del_flag, 0) = 0
    AND LOWER(COALESCE(oi.cs_name, '') || ' ' || COALESCE(oi.cli_order_item_content, '') || ' ' || COALESCE(oi.advice, '')) ~ '(清创|缝合|切开|引流|气管插管|导尿|picc|cvc|中心静脉|动脉置管)'
;

CREATE INDEX idx_tmp_et_qctag_oper_01_key
ON tmp.tmp_et_qctag_oper_01_base
(
    ET_OPER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_oper_99_final;

CREATE TABLE tmp.tmp_et_qctag_oper_99_final
(
    ET_OPER_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    OPER_FLAG varchar(8),
    OPER_AT TIMESTAMP,
    OPER_TYPE_NO varchar(32),
    OPER_TYPE_NAME varchar(64),
    PVC_FLAG varchar(8),
    CVC_FLAG varchar(8),
    PICC_FLAG varchar(8),
    PORT_FLAG varchar(8),
    ARTERY_CATH_FLAG varchar(8),
    CATH_COMP_FLAG varchar(8),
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

INSERT INTO tmp.tmp_et_qctag_oper_99_final
(
    ET_OPER_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    OPER_FLAG,
    OPER_AT,
    OPER_TYPE_NO,
    OPER_TYPE_NAME,
    PVC_FLAG,
    CVC_FLAG,
    PICC_FLAG,
    PORT_FLAG,
    ARTERY_CATH_FLAG,
    CATH_COMP_FLAG,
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
SELECT
    b.ET_OPER_ID AS ET_OPER_ID, -- 急诊操作记录ID
    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.PERSON_ID AS PERSON_ID, -- 患者ID
    b.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    b.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    b.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    b.OPER_FLAG AS OPER_FLAG, -- 急诊操作标志，98175=是，98176=否
    b.OPER_AT AS OPER_AT, -- 操作时间
    b.OPER_TYPE_NO AS OPER_TYPE_NO, -- 操作类型编号
    b.OPER_TYPE_NAME AS OPER_TYPE_NAME, -- 操作类型名称
    b.PVC_FLAG AS PVC_FLAG, -- 外周静脉置管标志，98175=是，98176=否
    b.CVC_FLAG AS CVC_FLAG, -- 中心静脉置管标志，98175=是，98176=否
    b.PICC_FLAG AS PICC_FLAG, -- PICC置管标志，98175=是，98176=否
    b.PORT_FLAG AS PORT_FLAG, -- 输液港置管标志，98175=是，98176=否
    b.ARTERY_CATH_FLAG AS ARTERY_CATH_FLAG, -- 动脉置管标志，98175=是，98176=否
    b.CATH_COMP_FLAG AS CATH_COMP_FLAG, -- 置管并发症标志，98175=是，98176=否
    b.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    b.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    b.SYS_SOID AS SYS_SOID, -- 系统SOID
    b.IS_DEL AS IS_DEL, -- 删除标志
    b.CREATED_AT AS CREATED_AT, -- 创建时间
    b.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    b.IS_SYNC AS IS_SYNC, -- 同步标志
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_et_qctag_oper_01_base b
;

DELETE FROM public.ET_QCTAG_OPER t
USING tmp.tmp_et_qctag_oper_99_final f
WHERE
    t.ET_OPER_ID = f.ET_OPER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.ET_QCTAG_OPER
(
    ET_OPER_ID, -- 急诊操作记录ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    DEPARTMENT_ID, -- 急诊科室ID
    DEPARTMENT_NO, -- 急诊科室编号
    DEPARTMENT_NAME, -- 急诊科室名称
    OPER_FLAG, -- 急诊操作标志，98175=是，98176=否
    OPER_AT, -- 操作时间
    OPER_TYPE_NO, -- 操作类型编号
    OPER_TYPE_NAME, -- 操作类型名称
    PVC_FLAG, -- 外周静脉置管标志，98175=是，98176=否
    CVC_FLAG, -- 中心静脉置管标志，98175=是，98176=否
    PICC_FLAG, -- PICC置管标志，98175=是，98176=否
    PORT_FLAG, -- 输液港置管标志，98175=是，98176=否
    ARTERY_CATH_FLAG, -- 动脉置管标志，98175=是，98176=否
    CATH_COMP_FLAG, -- 置管并发症标志，98175=是，98176=否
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
    f.ET_OPER_ID AS ET_OPER_ID, -- 急诊操作记录ID
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    f.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    f.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    f.OPER_FLAG AS OPER_FLAG, -- 急诊操作标志，98175=是，98176=否
    f.OPER_AT AS OPER_AT, -- 操作时间
    f.OPER_TYPE_NO AS OPER_TYPE_NO, -- 操作类型编号
    f.OPER_TYPE_NAME AS OPER_TYPE_NAME, -- 操作类型名称
    f.PVC_FLAG AS PVC_FLAG, -- 外周静脉置管标志，98175=是，98176=否
    f.CVC_FLAG AS CVC_FLAG, -- 中心静脉置管标志，98175=是，98176=否
    f.PICC_FLAG AS PICC_FLAG, -- PICC置管标志，98175=是，98176=否
    f.PORT_FLAG AS PORT_FLAG, -- 输液港置管标志，98175=是，98176=否
    f.ARTERY_CATH_FLAG AS ARTERY_CATH_FLAG, -- 动脉置管标志，98175=是，98176=否
    f.CATH_COMP_FLAG AS CATH_COMP_FLAG, -- 置管并发症标志，98175=是，98176=否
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
FROM tmp.tmp_et_qctag_oper_99_final f
;

