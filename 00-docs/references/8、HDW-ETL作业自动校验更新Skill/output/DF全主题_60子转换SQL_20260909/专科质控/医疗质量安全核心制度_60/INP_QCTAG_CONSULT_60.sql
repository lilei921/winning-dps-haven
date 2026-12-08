-- group: QC-医疗质量安全核心制度
-- job_id: 503468047248910343
-- job_name: INP_QCTAG_CONSULT_60
-- job_update_time: 2026-06-24 20:40:26
-- exported_at: 2026-07-07T10:28:10
-- ============================================================
-- INP_QCTAG_CONSULT 抽取脚本
-- 专业: 医疗质量安全核心制度
-- 目标表: public.INP_QCTAG_CONSULT (住院会诊事实记录表)
-- 数据源: HDW ods_win60. schema -> public
-- 规则: 主临时表 UNION 增量捕获 ${QCTAG_INCREMENT_TIME}；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- 业务: inpatient_consult_apply + reply, 急会诊 consult_type/level, 到达 confirm_at, 医嘱窗口 inp_cli_order
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_main;

CREATE TABLE tmp.tmp_inp_qctag_consult_main
(
    CONSULT_ID varchar(64),
    source_inp_consult_apply_id numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_inp_qctag_consult_main
(
    CONSULT_ID,
    source_inp_consult_apply_id,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
    ca.inp_consult_apply_id AS source_inp_consult_apply_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.inpatient_consult_apply ca
    ON ie.encounter_id = ca.encounter_id
    AND ie.hospital_soid = ca.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(ca.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
    ca.inp_consult_apply_id AS source_inp_consult_apply_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.inpatient_consult_apply ca
    ON ie.encounter_id = ca.encounter_id
    AND ie.hospital_soid = ca.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(ca.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND ca.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    CAST(ca.inp_consult_apply_id AS VARCHAR) AS CONSULT_ID,
    ca.inp_consult_apply_id AS source_inp_consult_apply_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
INNER JOIN ods_win60.inpatient_consult_apply ca
    ON ie.encounter_id = ca.encounter_id
    AND ie.hospital_soid = ca.hospital_soid
INNER JOIN ods_win60.inpatient_consult_reply cr
    ON ca.inp_consult_apply_id = cr.inp_consult_apply_id
    AND ca.hospital_soid = cr.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0 AND COALESCE(ca.lake_del_flag, 0) = 0 AND COALESCE(cr.lake_del_flag, 0) = 0 AND org.id IS NOT NULL AND cr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_inp_qctag_consult_main_key
ON tmp.tmp_inp_qctag_consult_main
(
    CONSULT_ID,
    source_inp_consult_apply_id,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_01_ord;

CREATE TABLE tmp.tmp_inp_qctag_consult_01_ord
(
    CONSULT_ID varchar(64),
    URG_FIRST_ORDER_AT timestamp,
    NOR_FIRST_ORDER_AT timestamp
);

INSERT INTO tmp.tmp_inp_qctag_consult_01_ord
SELECT
    m.CONSULT_ID,
    MIN(CASE WHEN (COALESCE(consult_type_vs.value_desc, '') LIKE '%急%' OR COALESCE(consult_level_vs.value_desc, '') LIKE '%急%') AND o.prescribed_at >= ca.apply_consult_at
              AND o.prescribed_at <= ca.apply_consult_at + INTERVAL '40 minutes'
         THEN o.prescribed_at END) AS URG_FIRST_ORDER_AT,
    MIN(CASE WHEN NOT (COALESCE(consult_type_vs.value_desc, '') LIKE '%急%' OR COALESCE(consult_level_vs.value_desc, '') LIKE '%急%') AND o.prescribed_at >= ca.apply_consult_at
              AND o.prescribed_at <= ca.apply_consult_at + INTERVAL '24 hours'
         THEN o.prescribed_at END) AS NOR_FIRST_ORDER_AT
FROM tmp.tmp_inp_qctag_consult_main m
INNER JOIN ods_win60.inpatient_consult_apply ca
    ON m.source_inp_consult_apply_id = ca.inp_consult_apply_id
LEFT JOIN public.value_set consult_type_vs
    ON CAST(ca.consult_type_code AS VARCHAR) = consult_type_vs.value_id
LEFT JOIN public.value_set consult_level_vs
    ON CAST(ca.consult_level_code AS VARCHAR) = consult_level_vs.value_id
INNER JOIN ods_win60.inp_cli_order o
    ON ca.encounter_id = o.encounter_id
    AND ca.hospital_soid = o.hospital_soid
WHERE COALESCE(o.lake_del_flag, 0) = 0
GROUP BY m.CONSULT_ID
;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_consult_99_final;

CREATE TABLE tmp.tmp_inp_qctag_consult_99_final
(
    CONSULT_ID varchar(64),
    REQUEST_AT TIMESTAMP,
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    ARRIVAL_AT TIMESTAMP,
    SIGN_AT TIMESTAMP,
    COMPLETED_AT TIMESTAMP,
    CONSULT_TYPE_CODE varchar(64),
    CONSULT_TYPE_NO varchar(64),
    CONSULT_TYPE_NAME varchar(128),
    CONSULT_LEVEL_CODE varchar(64),
    CONSULT_LEVEL_NO varchar(64),
    CONSULT_LEVEL_NAME varchar(128),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    APPLY_CONSULT_EMPLOYEE_ID varchar(64),
    APPLY_CONSULT_EMPLOYEE_NO varchar(64),
    APPLY_CONSULT_EMPLOYEE_NAME varchar(128),
    CONFIRM_DOCTOR_ID varchar(64),
    CONFIRM_DOCTOR_NO varchar(64),
    CONFIRM_DOCTOR_NAME varchar(128),
    SUPER_DOCTOR_ID varchar(64),
    SUPER_DOCTOR_NO varchar(64),
    SUPER_DOCTOR_NAME varchar(128),
    URG_CONS_FLAG varchar(8),
    CONS_10M_ARR_FLAG varchar(8),
    URG_CONS_ORD_FLAG varchar(8),
    NOR_CONS_FLAG varchar(8),
    CONS_24H_FIN_FLAG varchar(8),
    NOR_CONS_ORD_FLAG varchar(8),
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

INSERT INTO tmp.tmp_inp_qctag_consult_99_final
(
    CONSULT_ID,
    REQUEST_AT,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    ARRIVAL_AT,
    SIGN_AT,
    COMPLETED_AT,
    CONSULT_TYPE_CODE,
    CONSULT_TYPE_NO,
    CONSULT_TYPE_NAME,
    CONSULT_LEVEL_CODE,
    CONSULT_LEVEL_NO,
    CONSULT_LEVEL_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    APPLY_CONSULT_EMPLOYEE_ID,
    APPLY_CONSULT_EMPLOYEE_NO,
    APPLY_CONSULT_EMPLOYEE_NAME,
    CONFIRM_DOCTOR_ID,
    CONFIRM_DOCTOR_NO,
    CONFIRM_DOCTOR_NAME,
    SUPER_DOCTOR_ID,
    SUPER_DOCTOR_NO,
    SUPER_DOCTOR_NAME,
    URG_CONS_FLAG,
    CONS_10M_ARR_FLAG,
    URG_CONS_ORD_FLAG,
    NOR_CONS_FLAG,
    CONS_24H_FIN_FLAG,
    NOR_CONS_ORD_FLAG,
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
SELECT DISTINCT ON (CONSULT_ID, SYS_SOID, HOSP_SCOPE_SOID)
    m.CONSULT_ID AS CONSULT_ID, -- 会诊ID
    ca.apply_consult_at AS REQUEST_AT, -- 会诊申请时间
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, -- 就诊ID
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID, -- 患者ID
    CAST(ie.full_name AS VARCHAR) AS FULL_NAME, -- 患者姓名
    ca.confirm_at AS ARRIVAL_AT, -- 会诊到达时间
    COALESCE(cr.modified_at, ca.confirm_at) AS SIGN_AT, -- 会诊签章时间
    COALESCE(ca.consult_completed_at, cr.modified_at, ca.confirm_at) AS COMPLETED_AT, -- 会诊完成时间
    CAST(ca.consult_type_code AS VARCHAR) AS CONSULT_TYPE_CODE, -- 会诊类型代码
    consult_type_vs.value_no AS CONSULT_TYPE_NO, -- 会诊类型编号
    consult_type_vs.value_desc AS CONSULT_TYPE_NAME, -- 会诊类型名称
    CAST(ca.consult_level_code AS VARCHAR) AS CONSULT_LEVEL_CODE, -- 会诊级别代码
    consult_level_vs.value_no AS CONSULT_LEVEL_NO, -- 会诊级别编号
    consult_level_vs.value_desc AS CONSULT_LEVEL_NAME, -- 会诊级别名称
    CAST(ca.dept_id AS VARCHAR) AS DEPT_ID, -- 科室ID
    dept_org.org_no AS DEPT_NO, -- 科室编号
    dept_org.org_name AS DEPT_NAME, -- 科室名称
    CAST(ca.apply_consult_employee_id AS VARCHAR) AS APPLY_CONSULT_EMPLOYEE_ID, -- 申请会诊医生ID
    ca.apply_consult_employee_no AS APPLY_CONSULT_EMPLOYEE_NO, -- 申请会诊医生编号
    ca.apply_consult_employee_name AS APPLY_CONSULT_EMPLOYEE_NAME, -- 申请会诊医生姓名
    CAST(ca.confirm_doctor_id AS VARCHAR) AS CONFIRM_DOCTOR_ID, -- 确认医生ID
    confirm_doc.employee_no AS CONFIRM_DOCTOR_NO, -- 确认医生编号
    confirm_doc.employee_name AS CONFIRM_DOCTOR_NAME, -- 确认医生姓名
    CAST(cr.created_by AS VARCHAR) AS SUPER_DOCTOR_ID, -- 上级医生ID
    reply_doc.employee_no AS SUPER_DOCTOR_NO, -- 上级医生编号
    reply_doc.employee_name AS SUPER_DOCTOR_NAME, -- 上级医生姓名
    CASE WHEN COALESCE(consult_type_vs.value_desc, '') LIKE '%急%' OR COALESCE(consult_level_vs.value_desc, '') LIKE '%急%' THEN '98175' ELSE '98176' END AS URG_CONS_FLAG, -- 急会诊标志
    CASE WHEN (COALESCE(consult_type_vs.value_desc, '') LIKE '%急%' OR COALESCE(consult_level_vs.value_desc, '') LIKE '%急%') AND ca.confirm_at IS NOT NULL AND ca.confirm_at <= ca.apply_consult_at + INTERVAL '10 minutes' THEN '98175' ELSE '98176' END AS CONS_10M_ARR_FLAG, -- 10分钟内到位标志
    CASE WHEN ord.URG_FIRST_ORDER_AT IS NOT NULL THEN '98175' ELSE '98176' END AS URG_CONS_ORD_FLAG, -- 急会诊后40分钟内开具医嘱标志
    CASE WHEN NOT (COALESCE(consult_type_vs.value_desc, '') LIKE '%急%' OR COALESCE(consult_level_vs.value_desc, '') LIKE '%急%') THEN '98175' ELSE '98176' END AS NOR_CONS_FLAG, -- 普通会诊标志
    CASE WHEN NOT (COALESCE(consult_type_vs.value_desc, '') LIKE '%急%' OR COALESCE(consult_level_vs.value_desc, '') LIKE '%急%') AND COALESCE(ca.consult_completed_at, cr.modified_at) <= ca.apply_consult_at + INTERVAL '24 hours' THEN '98175' ELSE '98176' END AS CONS_24H_FIN_FLAG, -- 普通会诊24小时内完成标志
    CASE WHEN ord.NOR_FIRST_ORDER_AT IS NOT NULL THEN '98175' ELSE '98176' END AS NOR_CONS_ORD_FLAG, -- 普通会诊后24小时内开具医嘱标志
    consult_status_vs.value_no AS CURRENT_STATUS, -- 当前状态
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, -- 医院SOID
    m.SYS_SOID AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(ca.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(ca.created_at, ca.lake_modified_at) AS CREATED_AT, -- 创建时间
    COALESCE(ca.modified_at, ca.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'ods_win60.' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(ca.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_consult_main m
INNER JOIN ods_win60.inpatient_consult_apply ca
    ON m.source_inp_consult_apply_id = ca.inp_consult_apply_id
INNER JOIN ods_win60.inpatient_encounter ie
    ON ca.encounter_id = ie.encounter_id
    AND ca.hospital_soid = ie.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del='0'
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
    AND org.is_del='0'
LEFT JOIN ods_win60.inpatient_consult_reply cr
    ON ca.inp_consult_apply_id = cr.inp_consult_apply_id
    AND ca.hospital_soid = cr.hospital_soid
LEFT JOIN tmp.tmp_inp_qctag_consult_01_ord ord
    ON m.CONSULT_ID = ord.CONSULT_ID
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
LEFT JOIN public.value_set consult_type_vs
    ON CAST(ca.consult_type_code AS VARCHAR) = consult_type_vs.value_id
LEFT JOIN public.value_set consult_level_vs
    ON CAST(ca.consult_level_code AS VARCHAR) = consult_level_vs.value_id
LEFT JOIN public.value_set consult_status_vs
    ON CAST(ca.consult_status_code AS VARCHAR) = consult_status_vs.value_id
LEFT JOIN ods_win60.organization dept_org
    ON ca.dept_id = dept_org.org_id
    AND ca.hospital_soid = dept_org.hospital_soid
LEFT JOIN ods_win60.employee_info confirm_doc
    ON ca.confirm_doctor_id = confirm_doc.employee_id
    AND ca.hospital_soid = confirm_doc.hospital_soid
LEFT JOIN ods_win60.employee_info reply_doc
    ON cr.created_by = reply_doc.employee_id
    AND ca.hospital_soid = reply_doc.hospital_soid
WHERE
    m.HOSP_SCOPE_SOID = CAST(org.id AS VARCHAR)
    AND COALESCE(ca.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND (cr.inp_consult_apply_id IS NULL OR COALESCE(cr.lake_del_flag, 0) = 0)
    AND (dept_org.org_id IS NULL OR COALESCE(dept_org.lake_del_flag, dept_org.is_del, 0) = 0)
    AND (confirm_doc.employee_id IS NULL OR COALESCE(confirm_doc.lake_del_flag, confirm_doc.is_del, 0) = 0)
    AND (reply_doc.employee_id IS NULL OR COALESCE(reply_doc.lake_del_flag, reply_doc.is_del, 0) = 0)
ORDER BY
    CONSULT_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

DELETE FROM public.INP_QCTAG_CONSULT t
USING tmp.tmp_inp_qctag_consult_99_final f
WHERE
    t.CONSULT_ID = f.CONSULT_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.INP_QCTAG_CONSULT
(
    CONSULT_ID, -- 会诊ID
    REQUEST_AT, -- 会诊申请时间
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    ARRIVAL_AT, -- 会诊到达时间
    SIGN_AT, -- 会诊签章时间
    COMPLETED_AT, -- 会诊完成时间
    CONSULT_TYPE_CODE, -- 会诊类型代码
    CONSULT_TYPE_NO, -- 会诊类型编号
    CONSULT_TYPE_NAME, -- 会诊类型名称
    CONSULT_LEVEL_CODE, -- 会诊级别代码
    CONSULT_LEVEL_NO, -- 会诊级别编号
    CONSULT_LEVEL_NAME, -- 会诊级别名称
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    APPLY_CONSULT_EMPLOYEE_ID, -- 申请会诊医生ID
    APPLY_CONSULT_EMPLOYEE_NO, -- 申请会诊医生编号
    APPLY_CONSULT_EMPLOYEE_NAME, -- 申请会诊医生姓名
    CONFIRM_DOCTOR_ID, -- 确认医生ID
    CONFIRM_DOCTOR_NO, -- 确认医生编号
    CONFIRM_DOCTOR_NAME, -- 确认医生姓名
    SUPER_DOCTOR_ID, -- 上级医生ID
    SUPER_DOCTOR_NO, -- 上级医生编号
    SUPER_DOCTOR_NAME, -- 上级医生姓名
    URG_CONS_FLAG, -- 急会诊标志
    CONS_10M_ARR_FLAG, -- 10分钟内到位标志
    URG_CONS_ORD_FLAG, -- 急会诊后40分钟内开具医嘱标志
    NOR_CONS_FLAG, -- 普通会诊标志
    CONS_24H_FIN_FLAG, -- 普通会诊24小时内完成标志
    NOR_CONS_ORD_FLAG, -- 普通会诊后24小时内开具医嘱标志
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
    f.CONSULT_ID AS CONSULT_ID, -- 会诊ID
    f.REQUEST_AT AS REQUEST_AT, -- 会诊申请时间
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.ARRIVAL_AT AS ARRIVAL_AT, -- 会诊到达时间
    f.SIGN_AT AS SIGN_AT, -- 会诊签章时间
    f.COMPLETED_AT AS COMPLETED_AT, -- 会诊完成时间
    f.CONSULT_TYPE_CODE AS CONSULT_TYPE_CODE, -- 会诊类型代码
    f.CONSULT_TYPE_NO AS CONSULT_TYPE_NO, -- 会诊类型编号
    f.CONSULT_TYPE_NAME AS CONSULT_TYPE_NAME, -- 会诊类型名称
    f.CONSULT_LEVEL_CODE AS CONSULT_LEVEL_CODE, -- 会诊级别代码
    f.CONSULT_LEVEL_NO AS CONSULT_LEVEL_NO, -- 会诊级别编号
    f.CONSULT_LEVEL_NAME AS CONSULT_LEVEL_NAME, -- 会诊级别名称
    f.DEPT_ID AS DEPT_ID, -- 科室ID
    f.DEPT_NO AS DEPT_NO, -- 科室编号
    f.DEPT_NAME AS DEPT_NAME, -- 科室名称
    f.APPLY_CONSULT_EMPLOYEE_ID AS APPLY_CONSULT_EMPLOYEE_ID, -- 申请会诊医生ID
    f.APPLY_CONSULT_EMPLOYEE_NO AS APPLY_CONSULT_EMPLOYEE_NO, -- 申请会诊医生编号
    f.APPLY_CONSULT_EMPLOYEE_NAME AS APPLY_CONSULT_EMPLOYEE_NAME, -- 申请会诊医生姓名
    f.CONFIRM_DOCTOR_ID AS CONFIRM_DOCTOR_ID, -- 确认医生ID
    f.CONFIRM_DOCTOR_NO AS CONFIRM_DOCTOR_NO, -- 确认医生编号
    f.CONFIRM_DOCTOR_NAME AS CONFIRM_DOCTOR_NAME, -- 确认医生姓名
    f.SUPER_DOCTOR_ID AS SUPER_DOCTOR_ID, -- 上级医生ID
    f.SUPER_DOCTOR_NO AS SUPER_DOCTOR_NO, -- 上级医生编号
    f.SUPER_DOCTOR_NAME AS SUPER_DOCTOR_NAME, -- 上级医生姓名
    f.URG_CONS_FLAG AS URG_CONS_FLAG, -- 急会诊标志
    f.CONS_10M_ARR_FLAG AS CONS_10M_ARR_FLAG, -- 10分钟内到位标志
    f.URG_CONS_ORD_FLAG AS URG_CONS_ORD_FLAG, -- 急会诊后40分钟内开具医嘱标志
    f.NOR_CONS_FLAG AS NOR_CONS_FLAG, -- 普通会诊标志
    f.CONS_24H_FIN_FLAG AS CONS_24H_FIN_FLAG, -- 普通会诊24小时内完成标志
    f.NOR_CONS_ORD_FLAG AS NOR_CONS_ORD_FLAG, -- 普通会诊后24小时内开具医嘱标志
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
FROM tmp.tmp_inp_qctag_consult_99_final f
;

