-- group: QC-医疗服务能力与医院质量安全
-- job_id: 503594942057670659
-- job_name: INP_QCTAG_ONC_60
-- job_update_time: 2026-07-03 14:18:38
-- exported_at: 2026-07-07T10:28:13
-- ============================================================
-- INP_QCTAG_ONC 抽取脚本
-- 服务能力与质量安全
-- 源库 HDW ods schema
-- 目标库 HDW public schema
-- 口径 不使用病案表，肿瘤诊断来自 ods_win60.inp_patient_enc_diagnosis，TNM 来自 ods_win60.inpatient_emr_content
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_99_final;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_03_tnm;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_02_diag;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_01_base;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_main;

CREATE TABLE tmp.tmp_inp_qctag_onc_main
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_NUM numeric,
    SOURCE_HOSPITAL_SOID numeric,
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_inp_qctag_onc_main
(
    ENCOUNTER_ID,
    ENCOUNTER_ID_NUM,
    SOURCE_HOSPITAL_SOID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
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
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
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
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    ie.encounter_id AS ENCOUNTER_ID_NUM,
    ie.hospital_soid AS SOURCE_HOSPITAL_SOID,
    COALESCE(hos.id, org.hospital_district_id, org.id) AS HOSPITAL_SOID,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_win60.inpatient_emr_content ec
    ON ie.encounter_id = ec.encounter_id
    AND ie.hospital_soid = ec.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
WHERE
    ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME};

CREATE INDEX idx_tmp_inp_qctag_onc_main_key
    ON tmp.tmp_inp_qctag_onc_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

CREATE TABLE tmp.tmp_inp_qctag_onc_01_base
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_NUM numeric,
    SOURCE_HOSPITAL_SOID numeric,
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    RECORD_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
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

INSERT INTO tmp.tmp_inp_qctag_onc_01_base
(
    ENCOUNTER_ID,
    ENCOUNTER_ID_NUM,
    SOURCE_HOSPITAL_SOID,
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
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
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    m.ENCOUNTER_ID_NUM AS ENCOUNTER_ID_NUM,
    m.SOURCE_HOSPITAL_SOID AS SOURCE_HOSPITAL_SOID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    encounter_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    encounter_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(COALESCE(ir.person_id, ie.person_id) AS VARCHAR) AS PERSON_ID,
    COALESCE(ir.full_name, ie.full_name) AS FULL_NAME,
    CAST(COALESCE(ir.birth_date, ie.birth_date) AS DATE) AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    COALESCE(ie.modified_at, ie.created_at) AS RECORD_AT,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    ie.current_dept_no AS DEPT_NO,
    ie.current_dept_name AS DEPT_NAME,
    ie.first_admitted_to_ward_at AS ADMIT_AT,
    ie.discharged_from_hospital_at AS DISCHARGE_AT,
    status_vs.value_desc AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID AS HOSPITAL_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(COALESCE(ie.lake_del_flag, ie.is_del, 0) AS SMALLINT) AS IS_DEL,
    ie.created_at AS CREATED_AT,
    ie.modified_at AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    Clock_Timestamp() AS LOCAL_CREATED_AT,
    Clock_Timestamp() AS LOCAL_MODIFIED_AT,
    CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(Clock_Timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.ENCOUNTER_ID_NUM = ie.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_record ir
    ON ie.encounter_id = ir.encounter_id
    AND ie.hospital_soid = ir.hospital_soid
LEFT JOIN public.value_set encounter_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = encounter_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set status_vs
    ON CAST(ie.inpatient_status AS VARCHAR) = status_vs.value_id
WHERE
    COALESCE(ie.is_del, 0) = 0
    AND (ir.encounter_id IS NULL OR COALESCE(ir.is_del, 0) = 0);

CREATE TABLE tmp.tmp_inp_qctag_onc_02_diag
(
    ENCOUNTER_ID varchar(64),
    TUMOR_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_onc_02_diag
(
    ENCOUNTER_ID,
    TUMOR_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    CASE WHEN MAX(CASE WHEN CONCAT_WS(' ', dx.diagnosis_no, CAST(dx.diagnosis_code AS VARCHAR), dx.diagnosis_desc) ~* '(C[0-9][0-9]|D0[0-9]|D1[0-9]|D2[0-9]|D3[0-9]|D4[0-8]|恶性肿瘤|癌|肉瘤|白血病|淋巴瘤)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS TUMOR_FLAG
FROM tmp.tmp_inp_qctag_onc_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.ENCOUNTER_ID_NUM = dx.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = dx.hospital_soid
WHERE
    COALESCE(dx.is_del, 0) = 0
    AND dx.diagnosis_pri_sec_code = 98451
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_onc_03_tnm
(
    ENCOUNTER_ID varchar(64),
    CLIN_TNM_CODE varchar(64),
    CLIN_TNM_NO varchar(64),
    PATH_TNM_CODE varchar(64),
    PATH_TNM_NO varchar(64),
    PRE_TNM_FIN_FLAG varchar(8)
);

INSERT INTO tmp.tmp_inp_qctag_onc_03_tnm
(
    ENCOUNTER_ID,
    CLIN_TNM_CODE,
    CLIN_TNM_NO,
    PATH_TNM_CODE,
    PATH_TNM_NO,
    PRE_TNM_FIN_FLAG
)
SELECT
    m.ENCOUNTER_ID AS ENCOUNTER_ID,
    COALESCE(MAX(CASE WHEN COALESCE(ec.is_del, 0) = 0 AND COALESCE(ec.inp_emr_content_plain_text, '') ~* '(cTNM|临床TNM|临床分期|治疗前TNM)' THEN 'CLIN_TNM' END), 'NA') AS CLIN_TNM_CODE,
    COALESCE(MAX(CASE WHEN COALESCE(ec.is_del, 0) = 0 AND COALESCE(ec.inp_emr_content_plain_text, '') ~* '(cTNM|临床TNM|临床分期|治疗前TNM)' THEN 'CLIN_TNM' END), 'NA') AS CLIN_TNM_NO,
    COALESCE(MAX(CASE WHEN COALESCE(ec.is_del, 0) = 0 AND COALESCE(ec.inp_emr_content_plain_text, '') ~* '(pTNM|病理TNM|病理分期)' THEN 'PATH_TNM' END), 'NA') AS PATH_TNM_CODE,
    COALESCE(MAX(CASE WHEN COALESCE(ec.is_del, 0) = 0 AND COALESCE(ec.inp_emr_content_plain_text, '') ~* '(pTNM|病理TNM|病理分期)' THEN 'PATH_TNM' END), 'NA') AS PATH_TNM_NO,
    CASE WHEN MAX(CASE WHEN COALESCE(ec.is_del, 0) = 0 AND COALESCE(ec.inp_emr_content_plain_text, '') ~* '(TNM|临床分期|病理分期|治疗前TNM|恶性肿瘤治疗前TNM分期评估表)' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS PRE_TNM_FIN_FLAG
FROM tmp.tmp_inp_qctag_onc_main m
LEFT JOIN ods_win60.inpatient_emr_content ec
    ON m.ENCOUNTER_ID_NUM = ec.encounter_id
    AND m.SOURCE_HOSPITAL_SOID = ec.hospital_soid
GROUP BY
    m.ENCOUNTER_ID;

CREATE TABLE tmp.tmp_inp_qctag_onc_99_final
(
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    RECORD_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    ADMIT_AT TIMESTAMP,
    DISCHARGE_AT TIMESTAMP,
    CLIN_TNM_CODE varchar(64),
    CLIN_TNM_NO varchar(64),
    PATH_TNM_CODE varchar(64),
    PATH_TNM_NO varchar(64),
    TUMOR_FLAG varchar(8),
    PRE_TNM_FIN_FLAG varchar(8),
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

INSERT INTO tmp.tmp_inp_qctag_onc_99_final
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    ADMIT_AT,
    DISCHARGE_AT,
    CLIN_TNM_CODE,
    CLIN_TNM_NO,
    PATH_TNM_CODE,
    PATH_TNM_NO,
    TUMOR_FLAG,
    PRE_TNM_FIN_FLAG,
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
    b.ENCOUNTER_ID AS ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
    b.PERSON_ID AS PERSON_ID,
    b.FULL_NAME AS FULL_NAME,
    b.BIRTH_DATE AS BIRTH_DATE,
    b.GENDER_CODE AS GENDER_CODE,
    b.GENDER_NO AS GENDER_NO,
    b.GENDER_NAME AS GENDER_NAME,
    b.RECORD_AT AS RECORD_AT,
    b.DEPT_ID AS DEPT_ID,
    b.DEPT_NO AS DEPT_NO,
    b.DEPT_NAME AS DEPT_NAME,
    b.ADMIT_AT AS ADMIT_AT,
    b.DISCHARGE_AT AS DISCHARGE_AT,
    COALESCE(t.CLIN_TNM_CODE, 'NA') AS CLIN_TNM_CODE,
    COALESCE(t.CLIN_TNM_NO, 'NA') AS CLIN_TNM_NO,
    COALESCE(t.PATH_TNM_CODE, 'NA') AS PATH_TNM_CODE,
    COALESCE(t.PATH_TNM_NO, 'NA') AS PATH_TNM_NO,
    CASE WHEN COALESCE(d.TUMOR_FLAG, '98176') = '98175' OR COALESCE(t.PRE_TNM_FIN_FLAG, '98176') = '98175' THEN '98175' ELSE '98176' END AS TUMOR_FLAG,
    COALESCE(t.PRE_TNM_FIN_FLAG, '98176') AS PRE_TNM_FIN_FLAG,
    b.CURRENT_STATUS AS CURRENT_STATUS,
    b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID AS HOSPITAL_SOID,
    b.SYS_SOID AS SYS_SOID,
    b.IS_DEL AS IS_DEL,
    b.CREATED_AT AS CREATED_AT,
    b.MODIFIED_AT AS MODIFIED_AT,
    b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    b.IS_SYNC AS IS_SYNC,
    b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
FROM tmp.tmp_inp_qctag_onc_01_base b
LEFT JOIN tmp.tmp_inp_qctag_onc_02_diag d
    ON b.ENCOUNTER_ID = d.ENCOUNTER_ID
LEFT JOIN tmp.tmp_inp_qctag_onc_03_tnm t
    ON b.ENCOUNTER_ID = t.ENCOUNTER_ID
WHERE
    COALESCE(d.TUMOR_FLAG, '98176') = '98175'
    OR COALESCE(t.PRE_TNM_FIN_FLAG, '98176') = '98175';

DELETE FROM public.INP_QCTAG_ONC t
USING tmp.tmp_inp_qctag_onc_99_final f
WHERE
    t.ENCOUNTER_ID = f.ENCOUNTER_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

INSERT INTO public.INP_QCTAG_ONC
(
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    RECORD_AT, -- 记录时间
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    ADMIT_AT, -- 入院时间
    DISCHARGE_AT, -- 出院时间
    CLIN_TNM_CODE, -- 临床TNM分期代码
    CLIN_TNM_NO, -- 临床TNM分期编号
    PATH_TNM_CODE, -- 病理TNM分期代码
    PATH_TNM_NO, -- 病理TNM分期编号
    TUMOR_FLAG, -- 肿瘤患者标志
    PRE_TNM_FIN_FLAG, -- 治疗前TNM完成标志
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 源院区ID
    HOSPITAL_AREA_NO, -- 源院区编号
    HOSP_SCOPE_SOID, -- 机构SOID
    HOSPITAL_SOID, -- 院区SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表时间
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
    f.GENDER_CODE AS GENDER_CODE, -- 性别代码
    f.GENDER_NO AS GENDER_NO, -- 性别编号
    f.GENDER_NAME AS GENDER_NAME, -- 性别名称
    f.RECORD_AT AS RECORD_AT, -- 记录时间
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.ADMIT_AT AS ADMIT_AT, -- 入院时间
    f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
    f.CLIN_TNM_CODE AS CLIN_TNM_CODE, -- 临床TNM分期代码
    f.CLIN_TNM_NO AS CLIN_TNM_NO, -- 临床TNM分期编号
    f.PATH_TNM_CODE AS PATH_TNM_CODE, -- 病理TNM分期代码
    f.PATH_TNM_NO AS PATH_TNM_NO, -- 病理TNM分期编号
    f.TUMOR_FLAG AS TUMOR_FLAG, -- 肿瘤患者标志
    f.PRE_TNM_FIN_FLAG AS PRE_TNM_FIN_FLAG, -- 治疗前TNM完成标志
    f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 源院区ID
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 源院区编号
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 机构SOID
    f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 院区SOID
    f.SYS_SOID AS SYS_SOID, -- 系统SOID
    f.IS_DEL AS IS_DEL, -- 删除标志
    f.CREATED_AT AS CREATED_AT, -- 创建时间
    f.MODIFIED_AT AS MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC AS IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表时间
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_onc_99_final f;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_99_final;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_03_tnm;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_02_diag;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_01_base;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_onc_main;

