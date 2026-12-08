-- group: QC-临床营养专业
-- job_id: 500821778311407625
-- job_name: NTR_QCTAG_TREAT_REC_60
-- job_update_time: 2026-07-03 14:19:25
-- exported_at: 2026-07-07T10:28:14
-- ============================================================
-- NTR_QCTAG_TREAT_REC 抽取脚本
-- 专业: 临床营养专业
-- 目标表: public.NTR_QCTAG_TREAT_REC (营养学专项_床旁治疗记录表)
-- 数据源: HDW ods schema
-- 规则: 主临时表仅捕获增量重建 key；住院类目标表从 ods_win60.inpatient_encounter 取 key 和 org.id。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_treat_rec_main;

CREATE TABLE tmp.tmp_ntr_qctag_treat_rec_main
(
    NTR_TREAT_REC_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_ntr_qctag_treat_rec_main
(
    NTR_TREAT_REC_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(oi.cli_order_item_id AS VARCHAR) AS NTR_TREAT_REC_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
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
    CAST(oi.cli_order_item_id AS VARCHAR) AS NTR_TREAT_REC_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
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
    CAST(oi.cli_order_item_id AS VARCHAR) AS NTR_TREAT_REC_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_cli_order o
    ON ie.encounter_id = o.encounter_id
    AND ie.hospital_soid = o.hospital_soid
INNER JOIN ods_win60.inp_cli_order_item oi
    ON o.cli_order_id = oi.cli_order_id
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_ntr_qctag_treat_rec_main_key
ON tmp.tmp_ntr_qctag_treat_rec_main
(
    NTR_TREAT_REC_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_treat_rec_01_detail;

CREATE TABLE tmp.tmp_ntr_qctag_treat_rec_01_detail
(
    NTR_TREAT_REC_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    NTR_TREAT_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    PN_THERAPY_FLAG varchar(8),
    EN_THERAPY_FLAG varchar(8),
    DN_THERAPY_FLAG varchar(8),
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

INSERT INTO tmp.tmp_ntr_qctag_treat_rec_01_detail
(
    NTR_TREAT_REC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    NTR_TREAT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    PN_THERAPY_FLAG,
    EN_THERAPY_FLAG,
    DN_THERAPY_FLAG,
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
    m.NTR_TREAT_REC_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(o.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    CAST(COALESCE(ie.full_name, ie.encounter_id_text) AS VARCHAR) AS FULL_NAME,
    COALESCE(o.start_at, o.prescribed_at, oi.created_at) AS NTR_TREAT_AT,
    CAST(COALESCE(o.prescribing_dept_id, ie.current_dept_id) AS VARCHAR) AS DEPT_ID,
    CAST(COALESCE(o.prescribing_dept_id, ie.current_dept_id) AS VARCHAR) AS DEPT_NO,
    CAST(ie.current_dept_name AS VARCHAR) AS DEPT_NAME,
    CASE WHEN LOWER(COALESCE(oi.order_item_content, '')) ~ '(肠外|tpn|pn)' OR COALESCE(o.tpn_order_flag, 0) <> 0 THEN '98175' ELSE '98176' END AS PN_THERAPY_FLAG,
    CASE WHEN LOWER(COALESCE(oi.order_item_content, '')) ~ '(肠内|en)' THEN '98175' ELSE '98176' END AS EN_THERAPY_FLAG,
    CASE WHEN LOWER(COALESCE(oi.order_item_content, '')) ~ '(膳食|饮食)' THEN '98175' ELSE '98176' END AS DN_THERAPY_FLAG,
    CAST(o.cli_order_status AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID,
    CAST(COALESCE(oi.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    COALESCE(oi.created_at, o.created_at) AS CREATED_AT,
    COALESCE(oi.modified_at, o.modified_at, oi.lake_modified_at) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(oi.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_ntr_qctag_treat_rec_main m
INNER JOIN (
    SELECT
        CAST(cli_order_item_id AS VARCHAR) AS cli_order_item_id_text,
        cli_order_id,
        order_item_content,
        created_at,
        modified_at,
        lake_modified_at,
        lake_del_flag
    FROM ods_win60.inp_cli_order_item
    WHERE
        COALESCE(lake_del_flag, 0) = 0
) oi
    ON m.NTR_TREAT_REC_ID = oi.cli_order_item_id_text
INNER JOIN ods_win60.inp_cli_order o
    ON oi.cli_order_id = o.cli_order_id
LEFT JOIN public.value_set enc_type_vs
    ON CAST(o.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
INNER JOIN (
    SELECT
        CAST(encounter_id AS VARCHAR) AS encounter_id_text,
        CAST(hospital_soid AS VARCHAR) AS hospital_soid_text,
        encounter_id,
        encounter_type_code,
        person_id,
        full_name,
        current_dept_id,
        current_dept_name,
        source_hospital_area_id
    FROM ods_win60.inpatient_encounter
    WHERE
        COALESCE(lake_del_flag, 0) = 0
) ie
    ON o.encounter_id = ie.encounter_id
WHERE
    LOWER(COALESCE(oi.order_item_content, '')) ~ '(营养|肠内|肠外|膳食|饮食|tpn|pn|en)'
    OR COALESCE(o.tpn_order_flag, 0) <> 0
;

CREATE INDEX idx_tmp_ntr_qctag_treat_rec_01_key
ON tmp.tmp_ntr_qctag_treat_rec_01_detail
(
    NTR_TREAT_REC_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_ntr_qctag_treat_rec_99_final;

CREATE TABLE tmp.tmp_ntr_qctag_treat_rec_99_final
(
    NTR_TREAT_REC_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    NTR_TREAT_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    PN_THERAPY_FLAG varchar(8),
    EN_THERAPY_FLAG varchar(8),
    DN_THERAPY_FLAG varchar(8),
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

INSERT INTO tmp.tmp_ntr_qctag_treat_rec_99_final
(
    NTR_TREAT_REC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    NTR_TREAT_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    PN_THERAPY_FLAG,
    EN_THERAPY_FLAG,
    DN_THERAPY_FLAG,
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
    d.NTR_TREAT_REC_ID AS NTR_TREAT_REC_ID, -- 营养治疗记录ID
    d.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    d.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    d.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    d.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    d.PERSON_ID AS PERSON_ID, -- 患者ID
    d.FULL_NAME AS FULL_NAME, -- 患者姓名
    d.NTR_TREAT_AT AS NTR_TREAT_AT, -- 营养治疗时间
    d.DEPT_ID AS DEPT_ID, -- 科室ID
    d.DEPT_NO AS DEPT_NO, -- 科室编号
    d.DEPT_NAME AS DEPT_NAME, -- 科室名称
    d.PN_THERAPY_FLAG AS PN_THERAPY_FLAG, -- 肠外营养治疗标志，98175=是，98176=否
    d.EN_THERAPY_FLAG AS EN_THERAPY_FLAG, -- 肠内营养治疗标志，98175=是，98176=否
    d.DN_THERAPY_FLAG AS DN_THERAPY_FLAG, -- 膳食营养治疗标志，98175=是，98176=否
    d.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    d.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区ID
    d.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编号
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    d.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
    d.SYS_SOID AS SYS_SOID, -- 系统SOID
    d.IS_DEL AS IS_DEL, -- 删除标志
    d.CREATED_AT AS CREATED_AT, -- 创建时间
    d.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    d.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    d.IS_SYNC AS IS_SYNC, -- 同步标志
    d.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    d.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    d.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    d.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ntr_qctag_treat_rec_01_detail d
;

DELETE FROM public.NTR_QCTAG_TREAT_REC t
USING tmp.tmp_ntr_qctag_treat_rec_99_final f
WHERE
    t.NTR_TREAT_REC_ID = f.NTR_TREAT_REC_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.NTR_QCTAG_TREAT_REC
(
    NTR_TREAT_REC_ID, -- 营养治疗记录ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    NTR_TREAT_AT, -- 营养治疗时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    PN_THERAPY_FLAG, -- 肠外营养治疗标志，98175=是，98176=否
    EN_THERAPY_FLAG, -- 肠内营养治疗标志，98175=是，98176=否
    DN_THERAPY_FLAG, -- 膳食营养治疗标志，98175=是，98176=否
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
    f.NTR_TREAT_REC_ID AS NTR_TREAT_REC_ID, -- 营养治疗记录ID
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.NTR_TREAT_AT AS NTR_TREAT_AT, -- 营养治疗时间
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.PN_THERAPY_FLAG AS PN_THERAPY_FLAG, -- 肠外营养治疗标志，98175=是，98176=否
    f.EN_THERAPY_FLAG AS EN_THERAPY_FLAG, -- 肠内营养治疗标志，98175=是，98176=否
    f.DN_THERAPY_FLAG AS DN_THERAPY_FLAG, -- 膳食营养治疗标志，98175=是，98176=否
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
FROM tmp.tmp_ntr_qctag_treat_rec_99_final f
;

