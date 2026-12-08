-- group: QC-急诊医学专业
-- job_id: 503267893182982146
-- job_name: ET_QCTAG_ENCOUNTER_60
-- job_update_time: 2026-06-25 21:41:21
-- exported_at: 2026-07-07T10:28:07
-- ============================================================
-- ET_QCTAG_ENCOUNTER 抽取脚本
-- 专业: 急诊医学专业
-- 目标表: public.ET_QCTAG_ENCOUNTER (急诊急救专项_急诊登记记录)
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
-- flag 值域：98175=是，98176=否
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_et_qctag_encounter_main;

CREATE TABLE tmp.tmp_et_qctag_encounter_main
(
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_et_qctag_encounter_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
INNER JOIN ods_win60.outpatient_record opr
    ON oe.encounter_id = opr.encounter_id
    AND oe.hospital_soid = opr.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    opr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_et_qctag_encounter_main_key
ON tmp.tmp_et_qctag_encounter_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_encounter_01_base;

CREATE TABLE tmp.tmp_et_qctag_encounter_01_base
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    IN_HOSP_AT TIMESTAMP,
    OUT_HOSP_AT TIMESTAMP,
    VISIT_WAY_CODE varchar(64),
    VISIT_WAY_NO varchar(64),
    VISIT_WAY_NAME varchar(128),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    FIRST_DOCTOR_ID varchar(64),
    FIRST_DOCTOR_NO varchar(64),
    FIRST_DOCTOR_NAME varchar(128),
    RETURN_TO_CODE varchar(64),
    RETURN_TO_NO varchar(64),
    RETURN_TO_NAME varchar(128),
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

INSERT INTO tmp.tmp_et_qctag_encounter_01_base
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    IN_HOSP_AT,
    OUT_HOSP_AT,
    VISIT_WAY_CODE,
    VISIT_WAY_NO,
    VISIT_WAY_NAME,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    FIRST_DOCTOR_ID,
    FIRST_DOCTOR_NO,
    FIRST_DOCTOR_NAME,
    RETURN_TO_CODE,
    RETURN_TO_NO,
    RETURN_TO_NAME,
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
    m.ENCOUNTER_ID,
    '138139' AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(opr.full_name, oe.patient_name) AS VARCHAR) AS FULL_NAME,
    CAST(opr.birth_date AS DATE) AS BIRTH_DATE,
    oe.first_visited_at AS IN_HOSP_AT,
    oe.last_finish_at AS OUT_HOSP_AT,
    CAST(oe.init_visit_flag AS VARCHAR) AS VISIT_WAY_CODE,
	visit_way_vs.value_no AS VISIT_WAY_NO,
   visit_way_vs.value_desc AS VISIT_WAY_NAME,
    CAST(COALESCE(oe.enc_dept_id, oe.first_visited_dept_id, oe.visited_dept_id) AS VARCHAR) AS DEPARTMENT_ID,
    CAST(COALESCE(oe.enc_dept_no, oe.first_visited_dept_no, oe.visited_dept_no) AS VARCHAR) AS DEPARTMENT_NO,
    CAST(COALESCE(oe.enc_dept_name, oe.first_visited_dept_name, oe.visited_dept_name) AS VARCHAR) AS DEPARTMENT_NAME,
    CAST(oe.first_visited_doctor_id AS VARCHAR) AS FIRST_DOCTOR_ID,
    CAST(oe.first_visited_doctor_no AS VARCHAR) AS FIRST_DOCTOR_NO,
    CAST(oe.first_visited_doctor_name AS VARCHAR) AS FIRST_DOCTOR_NAME,
    CAST(opr.outpatient_ret_code AS VARCHAR) AS RETURN_TO_CODE,
    CAST(opr.outpatient_ret_code AS VARCHAR) AS RETURN_TO_NO,
    CAST(opr.outpatient_ret_des AS VARCHAR) AS RETURN_TO_NAME,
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
FROM tmp.tmp_et_qctag_encounter_main m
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
    ON m.ENCOUNTER_ID = oe.encounter_id_text
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
LEFT JOIN ods_win60.outpatient_record opr
    ON oe.encounter_id = opr.encounter_id
    AND oe.hospital_soid = opr.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set visit_way_vs ON CAST(oe.init_visit_flag AS VARCHAR) = visit_way_vs.value_id 
LEFT JOIN public.value_set return_to_vs ON CAST(eo.outcome_destn_code AS VARCHAR) = return_to_vs.value_id 
WHERE
    oe.encounter_type_code = 138139
    AND COALESCE(oe.lake_del_flag, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND (opr.encounter_id IS NULL OR COALESCE(opr.lake_del_flag, 0) = 0)
;

CREATE INDEX idx_tmp_et_qctag_encounter_01_key
ON tmp.tmp_et_qctag_encounter_01_base
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_encounter_99_final;

CREATE TABLE tmp.tmp_et_qctag_encounter_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    IN_HOSP_AT TIMESTAMP,
    OUT_HOSP_AT TIMESTAMP,
    VISIT_WAY_CODE varchar(64),
    VISIT_WAY_NO varchar(64),
    VISIT_WAY_NAME varchar(128),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    FIRST_DOCTOR_ID varchar(64),
    FIRST_DOCTOR_NO varchar(64),
    FIRST_DOCTOR_NAME varchar(128),
    RETURN_TO_CODE varchar(64),
    RETURN_TO_NO varchar(64),
    RETURN_TO_NAME varchar(128),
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

INSERT INTO tmp.tmp_et_qctag_encounter_99_final
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    IN_HOSP_AT,
    OUT_HOSP_AT,
    VISIT_WAY_CODE,
    VISIT_WAY_NO,
    VISIT_WAY_NAME,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    FIRST_DOCTOR_ID,
    FIRST_DOCTOR_NO,
    FIRST_DOCTOR_NAME,
    RETURN_TO_CODE,
    RETURN_TO_NO,
    RETURN_TO_NAME,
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
    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.PERSON_ID AS PERSON_ID, -- 患者ID
    b.FULL_NAME AS FULL_NAME, -- 患者姓名
    b.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    b.IN_HOSP_AT AS IN_HOSP_AT, -- 到院/入急诊时间
    b.OUT_HOSP_AT AS OUT_HOSP_AT, -- 离院/出急诊时间
    b.VISIT_WAY_CODE AS VISIT_WAY_CODE, -- 来院方式代码
    b.VISIT_WAY_NO AS VISIT_WAY_NO, -- 来院方式编号
    b.VISIT_WAY_NAME AS VISIT_WAY_NAME, -- 来院方式名称
    b.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    b.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    b.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    b.FIRST_DOCTOR_ID AS FIRST_DOCTOR_ID, -- 首诊医生ID
    b.FIRST_DOCTOR_NO AS FIRST_DOCTOR_NO, -- 首诊医生编号
    b.FIRST_DOCTOR_NAME AS FIRST_DOCTOR_NAME, -- 首诊医生姓名
    b.RETURN_TO_CODE AS RETURN_TO_CODE, -- 急诊转归代码
    b.RETURN_TO_NO AS RETURN_TO_NO, -- 急诊转归编号
    b.RETURN_TO_NAME AS RETURN_TO_NAME, -- 急诊转归名称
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
FROM tmp.tmp_et_qctag_encounter_01_base b
;

DELETE FROM public.ET_QCTAG_ENCOUNTER t
USING tmp.tmp_et_qctag_encounter_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.ET_QCTAG_ENCOUNTER
(
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    IN_HOSP_AT, -- 到院/入急诊时间
    OUT_HOSP_AT, -- 离院/出急诊时间
    VISIT_WAY_CODE, -- 来院方式代码
    VISIT_WAY_NO, -- 来院方式编号
    VISIT_WAY_NAME, -- 来院方式名称
    DEPARTMENT_ID, -- 急诊科室ID
    DEPARTMENT_NO, -- 急诊科室编号
    DEPARTMENT_NAME, -- 急诊科室名称
    FIRST_DOCTOR_ID, -- 首诊医生ID
    FIRST_DOCTOR_NO, -- 首诊医生编号
    FIRST_DOCTOR_NAME, -- 首诊医生姓名
    RETURN_TO_CODE, -- 急诊转归代码
    RETURN_TO_NO, -- 急诊转归编号
    RETURN_TO_NAME, -- 急诊转归名称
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
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.IN_HOSP_AT AS IN_HOSP_AT, -- 到院/入急诊时间
    f.OUT_HOSP_AT AS OUT_HOSP_AT, -- 离院/出急诊时间
    f.VISIT_WAY_CODE AS VISIT_WAY_CODE, -- 来院方式代码
    f.VISIT_WAY_NO AS VISIT_WAY_NO, -- 来院方式编号
    f.VISIT_WAY_NAME AS VISIT_WAY_NAME, -- 来院方式名称
    f.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    f.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    f.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    f.FIRST_DOCTOR_ID AS FIRST_DOCTOR_ID, -- 首诊医生ID
    f.FIRST_DOCTOR_NO AS FIRST_DOCTOR_NO, -- 首诊医生编号
    f.FIRST_DOCTOR_NAME AS FIRST_DOCTOR_NAME, -- 首诊医生姓名
    f.RETURN_TO_CODE AS RETURN_TO_CODE, -- 急诊转归代码
    f.RETURN_TO_NO AS RETURN_TO_NO, -- 急诊转归编号
    f.RETURN_TO_NAME AS RETURN_TO_NAME, -- 急诊转归名称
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
FROM tmp.tmp_et_qctag_encounter_99_final f
;

-- group: QC-急诊医学专业
-- job_id: 503267893182982146
-- job_name: ET_QCTAG_ENCOUNTER_60
-- job_update_time: 2026-06-25 21:41:21
-- exported_at: 2026-07-07T10:28:07
-- ============================================================
-- ET_QCTAG_ENCOUNTER 抽取脚本
-- 专业: 急诊医学专业
-- 目标表: public.ET_QCTAG_ENCOUNTER (急诊急救专项_急诊登记记录)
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
-- flag 值域：98175=是，98176=否
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_et_qctag_encounter_main;

CREATE TABLE tmp.tmp_et_qctag_encounter_main
(
    ENCOUNTER_ID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_et_qctag_encounter_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.outpatient_encounter oe
INNER JOIN ods_win60.outpatient_record opr
    ON oe.encounter_id = opr.encounter_id
    AND oe.hospital_soid = opr.hospital_soid
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    opr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_et_qctag_encounter_main_key
ON tmp.tmp_et_qctag_encounter_main
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_encounter_01_base;

CREATE TABLE tmp.tmp_et_qctag_encounter_01_base
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    IN_HOSP_AT TIMESTAMP,
    OUT_HOSP_AT TIMESTAMP,
    VISIT_WAY_CODE varchar(64),
    VISIT_WAY_NO varchar(64),
    VISIT_WAY_NAME varchar(128),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    FIRST_DOCTOR_ID varchar(64),
    FIRST_DOCTOR_NO varchar(64),
    FIRST_DOCTOR_NAME varchar(128),
    RETURN_TO_CODE varchar(64),
    RETURN_TO_NO varchar(64),
    RETURN_TO_NAME varchar(128),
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

INSERT INTO tmp.tmp_et_qctag_encounter_01_base
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    IN_HOSP_AT,
    OUT_HOSP_AT,
    VISIT_WAY_CODE,
    VISIT_WAY_NO,
    VISIT_WAY_NAME,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    FIRST_DOCTOR_ID,
    FIRST_DOCTOR_NO,
    FIRST_DOCTOR_NAME,
    RETURN_TO_CODE,
    RETURN_TO_NO,
    RETURN_TO_NAME,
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
    m.ENCOUNTER_ID,
    '138139' AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(opr.full_name, oe.patient_name) AS VARCHAR) AS FULL_NAME,
    CAST(opr.birth_date AS DATE) AS BIRTH_DATE,
    oe.first_visited_at AS IN_HOSP_AT,
    oe.last_finish_at AS OUT_HOSP_AT,
    CAST(oe.init_visit_flag AS VARCHAR) AS VISIT_WAY_CODE,
	visit_way_vs.value_no AS VISIT_WAY_NO,
   visit_way_vs.value_desc AS VISIT_WAY_NAME,
    CAST(COALESCE(oe.enc_dept_id, oe.first_visited_dept_id, oe.visited_dept_id) AS VARCHAR) AS DEPARTMENT_ID,
    CAST(COALESCE(oe.enc_dept_no, oe.first_visited_dept_no, oe.visited_dept_no) AS VARCHAR) AS DEPARTMENT_NO,
    CAST(COALESCE(oe.enc_dept_name, oe.first_visited_dept_name, oe.visited_dept_name) AS VARCHAR) AS DEPARTMENT_NAME,
    CAST(oe.first_visited_doctor_id AS VARCHAR) AS FIRST_DOCTOR_ID,
    CAST(oe.first_visited_doctor_no AS VARCHAR) AS FIRST_DOCTOR_NO,
    CAST(oe.first_visited_doctor_name AS VARCHAR) AS FIRST_DOCTOR_NAME,
    CAST(opr.outpatient_ret_code AS VARCHAR) AS RETURN_TO_CODE,
    CAST(opr.outpatient_ret_code AS VARCHAR) AS RETURN_TO_NO,
    CAST(opr.outpatient_ret_des AS VARCHAR) AS RETURN_TO_NAME,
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
FROM tmp.tmp_et_qctag_encounter_main m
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
    ON m.ENCOUNTER_ID = oe.encounter_id_text
LEFT JOIN public.basedata_organization hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
LEFT JOIN ods_win60.outpatient_record opr
    ON oe.encounter_id = opr.encounter_id
    AND oe.hospital_soid = opr.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set visit_way_vs ON CAST(oe.init_visit_flag AS VARCHAR) = visit_way_vs.value_id 
LEFT JOIN public.value_set return_to_vs ON CAST(eo.outcome_destn_code AS VARCHAR) = return_to_vs.value_id 
WHERE
    oe.encounter_type_code = 138139
    AND COALESCE(oe.lake_del_flag, 0) = 0
    AND COALESCE(oe.is_del, 0) = 0
    AND (opr.encounter_id IS NULL OR COALESCE(opr.lake_del_flag, 0) = 0)
;

CREATE INDEX idx_tmp_et_qctag_encounter_01_key
ON tmp.tmp_et_qctag_encounter_01_base
(
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_et_qctag_encounter_99_final;

CREATE TABLE tmp.tmp_et_qctag_encounter_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    IN_HOSP_AT TIMESTAMP,
    OUT_HOSP_AT TIMESTAMP,
    VISIT_WAY_CODE varchar(64),
    VISIT_WAY_NO varchar(64),
    VISIT_WAY_NAME varchar(128),
    DEPARTMENT_ID varchar(64),
    DEPARTMENT_NO varchar(32),
    DEPARTMENT_NAME varchar(64),
    FIRST_DOCTOR_ID varchar(64),
    FIRST_DOCTOR_NO varchar(64),
    FIRST_DOCTOR_NAME varchar(128),
    RETURN_TO_CODE varchar(64),
    RETURN_TO_NO varchar(64),
    RETURN_TO_NAME varchar(128),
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

INSERT INTO tmp.tmp_et_qctag_encounter_99_final
(
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    IN_HOSP_AT,
    OUT_HOSP_AT,
    VISIT_WAY_CODE,
    VISIT_WAY_NO,
    VISIT_WAY_NAME,
    DEPARTMENT_ID,
    DEPARTMENT_NO,
    DEPARTMENT_NAME,
    FIRST_DOCTOR_ID,
    FIRST_DOCTOR_NO,
    FIRST_DOCTOR_NAME,
    RETURN_TO_CODE,
    RETURN_TO_NO,
    RETURN_TO_NAME,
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
    b.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    b.PERSON_ID AS PERSON_ID, -- 患者ID
    b.FULL_NAME AS FULL_NAME, -- 患者姓名
    b.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    b.IN_HOSP_AT AS IN_HOSP_AT, -- 到院/入急诊时间
    b.OUT_HOSP_AT AS OUT_HOSP_AT, -- 离院/出急诊时间
    b.VISIT_WAY_CODE AS VISIT_WAY_CODE, -- 来院方式代码
    b.VISIT_WAY_NO AS VISIT_WAY_NO, -- 来院方式编号
    b.VISIT_WAY_NAME AS VISIT_WAY_NAME, -- 来院方式名称
    b.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    b.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    b.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    b.FIRST_DOCTOR_ID AS FIRST_DOCTOR_ID, -- 首诊医生ID
    b.FIRST_DOCTOR_NO AS FIRST_DOCTOR_NO, -- 首诊医生编号
    b.FIRST_DOCTOR_NAME AS FIRST_DOCTOR_NAME, -- 首诊医生姓名
    b.RETURN_TO_CODE AS RETURN_TO_CODE, -- 急诊转归代码
    b.RETURN_TO_NO AS RETURN_TO_NO, -- 急诊转归编号
    b.RETURN_TO_NAME AS RETURN_TO_NAME, -- 急诊转归名称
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
FROM tmp.tmp_et_qctag_encounter_01_base b
;

DELETE FROM public.ET_QCTAG_ENCOUNTER t
USING tmp.tmp_et_qctag_encounter_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.ET_QCTAG_ENCOUNTER
(
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    IN_HOSP_AT, -- 到院/入急诊时间
    OUT_HOSP_AT, -- 离院/出急诊时间
    VISIT_WAY_CODE, -- 来院方式代码
    VISIT_WAY_NO, -- 来院方式编号
    VISIT_WAY_NAME, -- 来院方式名称
    DEPARTMENT_ID, -- 急诊科室ID
    DEPARTMENT_NO, -- 急诊科室编号
    DEPARTMENT_NAME, -- 急诊科室名称
    FIRST_DOCTOR_ID, -- 首诊医生ID
    FIRST_DOCTOR_NO, -- 首诊医生编号
    FIRST_DOCTOR_NAME, -- 首诊医生姓名
    RETURN_TO_CODE, -- 急诊转归代码
    RETURN_TO_NO, -- 急诊转归编号
    RETURN_TO_NAME, -- 急诊转归名称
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
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    f.IN_HOSP_AT AS IN_HOSP_AT, -- 到院/入急诊时间
    f.OUT_HOSP_AT AS OUT_HOSP_AT, -- 离院/出急诊时间
    f.VISIT_WAY_CODE AS VISIT_WAY_CODE, -- 来院方式代码
    f.VISIT_WAY_NO AS VISIT_WAY_NO, -- 来院方式编号
    f.VISIT_WAY_NAME AS VISIT_WAY_NAME, -- 来院方式名称
    f.DEPARTMENT_ID AS DEPARTMENT_ID, -- 急诊科室ID
    f.DEPARTMENT_NO AS DEPARTMENT_NO, -- 急诊科室编号
    f.DEPARTMENT_NAME AS DEPARTMENT_NAME, -- 急诊科室名称
    f.FIRST_DOCTOR_ID AS FIRST_DOCTOR_ID, -- 首诊医生ID
    f.FIRST_DOCTOR_NO AS FIRST_DOCTOR_NO, -- 首诊医生编号
    f.FIRST_DOCTOR_NAME AS FIRST_DOCTOR_NAME, -- 首诊医生姓名
    f.RETURN_TO_CODE AS RETURN_TO_CODE, -- 急诊转归代码
    f.RETURN_TO_NO AS RETURN_TO_NO, -- 急诊转归编号
    f.RETURN_TO_NAME AS RETURN_TO_NAME, -- 急诊转归名称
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
FROM tmp.tmp_et_qctag_encounter_99_final f
;

