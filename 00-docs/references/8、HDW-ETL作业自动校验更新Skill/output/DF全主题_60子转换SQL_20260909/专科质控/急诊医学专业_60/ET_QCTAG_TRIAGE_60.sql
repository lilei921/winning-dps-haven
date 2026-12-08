-- group: QC-急诊医学专业
-- job_id: 503269344881928195
-- job_name: ET_QCTAG_TRIAGE_60
-- job_update_time: 2026-06-29 19:35:42
-- exported_at: 2026-07-07T10:28:06
-- ============================================================
-- ET_QCTAG_TRIAGE 抽取脚本
-- 专业: 急诊医学专业
-- 目标表: public.ET_QCTAG_TRIAGE (急诊急救专项_预检分诊记录)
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
DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_main;

CREATE TABLE tmp.tmp_et_qctag_triage_main
(
    ET_TRIAGE_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_et_qctag_triage_main
(
    ET_TRIAGE_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(t.triage_id AS VARCHAR) AS ET_TRIAGE_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.triage t
INNER JOIN ods_win60.outpatient_encounter oe
    ON t.encounter_id = oe.encounter_id
    AND t.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(t.triage_id AS VARCHAR) AS ET_TRIAGE_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.triage t
INNER JOIN ods_win60.outpatient_encounter oe
    ON t.encounter_id = oe.encounter_id
    AND t.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_et_qctag_triage_main_key
ON tmp.tmp_et_qctag_triage_main
(
    ET_TRIAGE_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_01_base;

CREATE TABLE tmp.tmp_et_qctag_triage_01_base
(
    ET_TRIAGE_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    RECEPTION_AT TIMESTAMP,
    TRIAGE_AT TIMESTAMP,
    DISCH_AT TIMESTAMP,
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    TRIAGE_EXEC_FLAG varchar(8),
    TRIAGE_CODE varchar(64),
    TRIAGE_NO varchar(64),
    TRIAGE_NAME varchar(128),
    TRIAGE_IV_FLAG varchar(8),
    TRIAGE_IV_INF_FLAG varchar(8),
    COST_TIME numeric(9,2),
    EMER_ADM_FLAG varchar(8),
    EMER_OBS_FLAG varchar(8),
    EMER_RESUS_FLAG varchar(8),
    EMER_DISCH_FLAG varchar(8),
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

INSERT INTO tmp.tmp_et_qctag_triage_01_base
(
    ET_TRIAGE_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    RECEPTION_AT,
    TRIAGE_AT,
    DISCH_AT,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    TRIAGE_EXEC_FLAG,
    TRIAGE_CODE,
    TRIAGE_NO,
    TRIAGE_NAME,
    TRIAGE_IV_FLAG,
    TRIAGE_IV_INF_FLAG,
    COST_TIME,
    EMER_ADM_FLAG,
    EMER_OBS_FLAG,
    EMER_RESUS_FLAG,
    EMER_DISCH_FLAG,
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
    m.ET_TRIAGE_ID,
    oe.encounter_id_text AS ENCOUNTER_ID,
    '138139' AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
    COALESCE(oe.first_visited_at, t.sign_at, t.first_triage_at) AS RECEPTION_AT,
    t.first_triage_at AS TRIAGE_AT,
    COALESCE(oe.last_finish_at, oe.first_finish_at) AS DISCH_AT,
    CAST(COALESCE(oe.enc_dept_id, oe.first_visited_dept_id, oe.visited_dept_id) AS VARCHAR) AS DEPARTMENT_ID,
    CAST(COALESCE(oe.enc_dept_no, oe.first_visited_dept_no, oe.visited_dept_no) AS VARCHAR) AS DEPARTMENT_NO,
    CAST(COALESCE(oe.enc_dept_name, oe.first_visited_dept_name, oe.visited_dept_name) AS VARCHAR) AS DEPARTMENT_NAME,
    CASE WHEN t.emergency_triage_level_code IS NOT NULL THEN '98175' ELSE '98176' END AS TRIAGE_EXEC_FLAG,
    CAST(t.emergency_triage_level_code AS VARCHAR) AS TRIAGE_CODE,
    CAST(triage_vs.value_no AS VARCHAR) AS TRIAGE_NO,
    CAST(triage_vs.value_desc AS VARCHAR) AS TRIAGE_NAME,
    CASE WHEN t.emergency_triage_level_code = 4 THEN '98175' ELSE '98176' END AS TRIAGE_IV_FLAG,
    CASE WHEN t.emergency_triage_level_code = 4 AND EXISTS (SELECT 1 FROM ods_win60.clinical_order_item iv WHERE iv.encounter_id = oe.encounter_id AND COALESCE(iv.lake_del_flag, 0) = 0 AND LOWER(COALESCE(iv.cs_name, '')) ~ '(输液|静脉)') THEN '98175' ELSE '98176' END AS TRIAGE_IV_INF_FLAG,
    CAST(
        CASE
            WHEN t.first_triage_at IS NOT NULL AND COALESCE(oe.first_visited_at, t.sign_at) IS NOT NULL
            THEN EXTRACT(EPOCH FROM (COALESCE(oe.first_visited_at, t.sign_at) - t.first_triage_at)) / 60.0
            ELSE 0
        END AS NUMERIC(9, 2)
    ) AS COST_TIME,
    CASE WHEN t.emergency_triage_destn_code IN (1, 2, 3) OR COALESCE(t.emergency_triage_destn_code, 0) <> 0 THEN '98175' ELSE '98176' END AS EMER_ADM_FLAG,
    CASE WHEN t.emergency_triage_destn_code = 2 THEN '98175' ELSE '98176' END AS EMER_OBS_FLAG,
    CASE WHEN t.emergency_triage_destn_code = 3 THEN '98175' ELSE '98176' END AS EMER_RESUS_FLAG,
    CASE WHEN oe.last_finish_at IS NOT NULL OR oe.first_finish_at IS NOT NULL THEN '98175' ELSE '98176' END AS EMER_DISCH_FLAG,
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
FROM tmp.tmp_et_qctag_triage_main m
INNER JOIN (
    SELECT
        triage_id,
        CAST(triage_id AS VARCHAR) AS triage_id_text,
        encounter_id,
        hospital_soid,
        sign_at,
        first_triage_at,
        emergency_triage_level_code,
        emergency_triage_destn_code,
        lake_del_flag
    FROM ods_win60.triage
) t
    ON m.ET_TRIAGE_ID = t.triage_id_text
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
    ON t.encounter_id = oe.encounter_id
    AND t.hospital_soid = oe.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
LEFT JOIN public.value_set enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set triage_vs
    ON CAST(t.emergency_triage_level_code AS VARCHAR) = triage_vs.value_id
WHERE
    oe.encounter_type_code = 138139
    AND COALESCE(oe.lake_del_flag, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND COALESCE(t.lake_del_flag, 0) = 0
;

CREATE INDEX idx_tmp_et_qctag_triage_01_key
ON tmp.tmp_et_qctag_triage_01_base
(
    ET_TRIAGE_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_triage_99_final;

CREATE TABLE tmp.tmp_et_qctag_triage_99_final
(
    ET_TRIAGE_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    RECEPTION_AT TIMESTAMP,
    TRIAGE_AT TIMESTAMP,
    DISCH_AT TIMESTAMP,
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    TRIAGE_EXEC_FLAG varchar(8),
    TRIAGE_CODE varchar(64),
    TRIAGE_NO varchar(64),
    TRIAGE_NAME varchar(128),
    TRIAGE_IV_FLAG varchar(8),
    TRIAGE_IV_INF_FLAG varchar(8),
    COST_TIME numeric(9,2),
    EMER_ADM_FLAG varchar(8),
    EMER_OBS_FLAG varchar(8),
    EMER_RESUS_FLAG varchar(8),
    EMER_DISCH_FLAG varchar(8),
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

INSERT INTO tmp.tmp_et_qctag_triage_99_final
(
    ET_TRIAGE_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    RECEPTION_AT,
    TRIAGE_AT,
    DISCH_AT,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    TRIAGE_EXEC_FLAG,
    TRIAGE_CODE,
    TRIAGE_NO,
    TRIAGE_NAME,
    TRIAGE_IV_FLAG,
    TRIAGE_IV_INF_FLAG,
    COST_TIME,
    EMER_ADM_FLAG,
    EMER_OBS_FLAG,
    EMER_RESUS_FLAG,
    EMER_DISCH_FLAG,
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
    b.ET_TRIAGE_ID AS ET_TRIAGE_ID, -- 急诊预检分诊ID
    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.PERSON_ID AS PERSON_ID, -- 患者ID
    b.RECEPTION_AT AS RECEPTION_AT, -- 接诊时间
    b.TRIAGE_AT AS TRIAGE_AT, -- 分诊时间
    b.DISCH_AT AS DISCH_AT, -- 离院时间
    b.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    b.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    b.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    b.TRIAGE_EXEC_FLAG AS TRIAGE_EXEC_FLAG, -- 分级分诊执行标志，98175=是，98176=否
    b.TRIAGE_CODE AS TRIAGE_CODE, -- 急诊分级代码
    b.TRIAGE_NO AS TRIAGE_NO, -- 急诊分级编号
    b.TRIAGE_NAME AS TRIAGE_NAME, -- 急诊分级名称
    b.TRIAGE_IV_FLAG AS TRIAGE_IV_FLAG, -- 急诊IV级患者标志，98175=是，98176=否
    b.TRIAGE_IV_INF_FLAG AS TRIAGE_IV_INF_FLAG, -- 急诊IV级静脉输液标志，98175=是，98176=否
    b.COST_TIME AS COST_TIME, -- 分诊耗时（分钟）
    b.EMER_ADM_FLAG AS EMER_ADM_FLAG, -- 急诊收治标志，98175=是，98176=否
    b.EMER_OBS_FLAG AS EMER_OBS_FLAG, -- 急诊留观标志，98175=是，98176=否
    b.EMER_RESUS_FLAG AS EMER_RESUS_FLAG, -- 急诊抢救标志，98175=是，98176=否
    b.EMER_DISCH_FLAG AS EMER_DISCH_FLAG, -- 急诊离院标志，98175=是，98176=否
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
FROM tmp.tmp_et_qctag_triage_01_base b
;

DELETE FROM public.ET_QCTAG_TRIAGE t
USING tmp.tmp_et_qctag_triage_99_final f
WHERE
    t.ET_TRIAGE_ID = f.ET_TRIAGE_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.ET_QCTAG_TRIAGE
(
    ET_TRIAGE_ID, -- 急诊预检分诊ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    RECEPTION_AT, -- 接诊时间
    TRIAGE_AT, -- 分诊时间
    DISCH_AT, -- 离院时间
    DEPARTMENT_ID, -- 急诊科室ID
    DEPARTMENT_NO, -- 急诊科室编号
    DEPARTMENT_NAME, -- 急诊科室名称
    TRIAGE_EXEC_FLAG, -- 分级分诊执行标志，98175=是，98176=否
    TRIAGE_CODE, -- 急诊分级代码
    TRIAGE_NO, -- 急诊分级编号
    TRIAGE_NAME, -- 急诊分级名称
    TRIAGE_IV_FLAG, -- 急诊IV级患者标志，98175=是，98176=否
    TRIAGE_IV_INF_FLAG, -- 急诊IV级静脉输液标志，98175=是，98176=否
    COST_TIME, -- 分诊耗时（分钟）
    EMER_ADM_FLAG, -- 急诊收治标志，98175=是，98176=否
    EMER_OBS_FLAG, -- 急诊留观标志，98175=是，98176=否
    EMER_RESUS_FLAG, -- 急诊抢救标志，98175=是，98176=否
    EMER_DISCH_FLAG, -- 急诊离院标志，98175=是，98176=否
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
    f.ET_TRIAGE_ID AS ET_TRIAGE_ID, -- 急诊预检分诊ID
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.RECEPTION_AT AS RECEPTION_AT, -- 接诊时间
    f.TRIAGE_AT AS TRIAGE_AT, -- 分诊时间
    f.DISCH_AT AS DISCH_AT, -- 离院时间
    f.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    f.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    f.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    f.TRIAGE_EXEC_FLAG AS TRIAGE_EXEC_FLAG, -- 分级分诊执行标志，98175=是，98176=否
    f.TRIAGE_CODE AS TRIAGE_CODE, -- 急诊分级代码
    f.TRIAGE_NO AS TRIAGE_NO, -- 急诊分级编号
    f.TRIAGE_NAME AS TRIAGE_NAME, -- 急诊分级名称
    f.TRIAGE_IV_FLAG AS TRIAGE_IV_FLAG, -- 急诊IV级患者标志，98175=是，98176=否
    f.TRIAGE_IV_INF_FLAG AS TRIAGE_IV_INF_FLAG, -- 急诊IV级静脉输液标志，98175=是，98176=否
    f.COST_TIME AS COST_TIME, -- 分诊耗时（分钟）
    f.EMER_ADM_FLAG AS EMER_ADM_FLAG, -- 急诊收治标志，98175=是，98176=否
    f.EMER_OBS_FLAG AS EMER_OBS_FLAG, -- 急诊留观标志，98175=是，98176=否
    f.EMER_RESUS_FLAG AS EMER_RESUS_FLAG, -- 急诊抢救标志，98175=是，98176=否
    f.EMER_DISCH_FLAG AS EMER_DISCH_FLAG, -- 急诊离院标志，98175=是，98176=否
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
FROM tmp.tmp_et_qctag_triage_99_final f
;

