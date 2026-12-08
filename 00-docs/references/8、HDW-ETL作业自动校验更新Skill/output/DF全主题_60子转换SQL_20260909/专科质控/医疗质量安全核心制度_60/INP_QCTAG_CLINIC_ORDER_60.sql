-- group: QC-医疗质量安全核心制度
-- job_id: 503468047248910341
-- job_name: INP_QCTAG_CLINIC_ORDER_60
-- job_update_time: 2026-07-01 20:20:32
-- exported_at: 2026-07-07T10:28:10
-- ============================================================
-- INP_QCTAG_CLINIC_ORDER 抽取脚本 - 修复版本
-- 专业: 医疗质量安全核心制度
-- 目标表: public.INP_QCTAG_CLINIC_ORDER (住院医嘱事实记录表)
-- 数据源: HDW ods schema -> public
-- 规则: 三段增量捕获 ${QCTAG_INCREMENT_TIME} 写入主临时表并按唯一索引去重；tmp_99_final；DELETE USING；INSERT INTO public
-- flag 值域：98175=是，98176=否
-- 修复: 抗菌药物等级FLAG判断逻辑 - antibactrl_level_code使用value_id而非value_no
-- 映射: 263885=非抗菌药物, 138399=非限制使用, 138400=限制使用, 138401=特殊使用
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_main;

CREATE TABLE tmp.tmp_inp_qctag_clinic_order_main
(
    CLI_ORDER_ITEM_ID varchar(64),
    source_cli_order_item_id numeric,
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

CREATE UNIQUE INDEX idx_tmp_inp_qctag_clinic_order_main_key
ON tmp.tmp_inp_qctag_clinic_order_main
(
    source_cli_order_item_id,
    CLI_ORDER_ITEM_ID,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

INSERT INTO tmp.tmp_inp_qctag_clinic_order_main
(
    CLI_ORDER_ITEM_ID,
    source_cli_order_item_id,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT
    CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
    oi.cli_order_item_id AS source_cli_order_item_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code AND org.is_del='0'
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
WHERE COALESCE(ie.lake_del_flag, 0) = 0
    AND COALESCE(oi.lake_del_flag, 0) = 0
    AND ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

INSERT INTO tmp.tmp_inp_qctag_clinic_order_main
(
    CLI_ORDER_ITEM_ID,
    source_cli_order_item_id,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT
    CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
    oi.cli_order_item_id AS source_cli_order_item_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inp_cli_order_item oi
INNER JOIN ods_win60.inpatient_encounter ie
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
INNER JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code AND org.is_del='0'
WHERE COALESCE(oi.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

INSERT INTO tmp.tmp_inp_qctag_clinic_order_main
(
    CLI_ORDER_ITEM_ID,
    source_cli_order_item_id,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT
    CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
    oi.cli_order_item_id AS source_cli_order_item_id,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inp_cli_order o
INNER JOIN ods_win60.inp_cli_order_item oi
    ON oi.cli_order_id = o.cli_order_id
    AND oi.hospital_soid = o.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
INNER JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code AND org.is_del='0'
WHERE COALESCE(o.lake_del_flag, 0) = 0
    AND COALESCE(oi.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
    AND o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

ANALYZE tmp.tmp_inp_qctag_clinic_order_main;

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_clinic_order_99_final;

CREATE TABLE tmp.tmp_inp_qctag_clinic_order_99_final
(
    CLI_ORDER_ITEM_ID varchar(64),
    CLI_ORDER_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    ORDER_TIME TIMESTAMP,
    ORDER_START_TIME TIMESTAMP,
    ORDER_STOP_TIME TIMESTAMP,
    ORDER_TYPE_CODE varchar(64),
    ORDER_TYPE_NO varchar(64),
    ORDER_TYPE_NAME varchar(128),
    ORDER_PERIOD_CODE varchar(64),
    ORDER_PERIOD_NO varchar(64),
    ORDER_PERIOD_NAME varchar(128),
    SERVICE_ID varchar(64),
    SERVICE_NO varchar(64),
    SERVICE_NAME varchar(128),
    ORDER_ITEM_CONTENT varchar(1024),
    PRESCRIBING_DEPT_ID varchar(64),
    PRESCRIBING_DEPT_NO varchar(32),
    PRESCRIBING_DEPT_NAME varchar(64),
    PRESCRIBING_WARD_ID varchar(64),
    PRESCRIBING_WARD_NO varchar(32),
    PRESCRIBING_WARD_NAME varchar(64),
    PRESCRIBED_BY varchar(64),
    PRESCRIBED_NO varchar(64),
    PRESCRIBED_NAME varchar(128),
    MEDICINE_ID varchar(64),
    MEDICINE_PRIMARY_NO varchar(64),
    MEDICINE_NAME varchar(128),
    MED_TYPE_CODE varchar(64),
    MED_TYPE_NO varchar(64),
    MED_TYPE_NAME varchar(128),
    ANTIBACTRL_LEVEL_CODE varchar(64),
    ANTIBACTRL_LEVEL_NO varchar(64),
    ANTIBACTRL_LEVEL_NAME varchar(128),
    NON_ANTIBA_FLAG varchar(8),
    ANTIBA_REST_FLAG varchar(8),
    ANTIBA_UNREST_FLAG varchar(8),
    ANTIBA_SPEC_FLAG varchar(8),
    ANTIBA_CONS_FLAG varchar(8),
    LONG_TERM_ORDER_FLAG varchar(8),
    SAME_DAY_STOP_FLAG varchar(8),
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

INSERT INTO tmp.tmp_inp_qctag_clinic_order_99_final
(
    CLI_ORDER_ITEM_ID,
    CLI_ORDER_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    ORDER_TIME,
    ORDER_START_TIME,
    ORDER_STOP_TIME,
    ORDER_TYPE_CODE,
    ORDER_TYPE_NO,
    ORDER_TYPE_NAME,
    ORDER_PERIOD_CODE,
    ORDER_PERIOD_NO,
    ORDER_PERIOD_NAME,
    SERVICE_ID,
    SERVICE_NO,
    SERVICE_NAME,
    ORDER_ITEM_CONTENT,
    PRESCRIBING_DEPT_ID,
    PRESCRIBING_DEPT_NO,
    PRESCRIBING_DEPT_NAME,
    PRESCRIBING_WARD_ID,
    PRESCRIBING_WARD_NO,
    PRESCRIBING_WARD_NAME,
    PRESCRIBED_BY,
    PRESCRIBED_NO,
    PRESCRIBED_NAME,
    MEDICINE_ID,
    MEDICINE_PRIMARY_NO,
    MEDICINE_NAME,
    MED_TYPE_CODE,
    MED_TYPE_NO,
    MED_TYPE_NAME,
    ANTIBACTRL_LEVEL_CODE,
    ANTIBACTRL_LEVEL_NO,
    ANTIBACTRL_LEVEL_NAME,
    NON_ANTIBA_FLAG,
    ANTIBA_REST_FLAG,
    ANTIBA_UNREST_FLAG,
    ANTIBA_SPEC_FLAG,
    ANTIBA_CONS_FLAG,
    LONG_TERM_ORDER_FLAG,
    SAME_DAY_STOP_FLAG,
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
SELECT DISTINCT ON (CLI_ORDER_ITEM_ID, SYS_SOID, HOSP_SCOPE_SOID)
    m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID, -- 医嘱项目ID
    CAST(o.cli_order_id AS VARCHAR) AS CLI_ORDER_ID, -- 医嘱ID
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID, -- 就诊ID
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID, -- 患者ID
    CAST(ie.full_name AS VARCHAR) AS FULL_NAME, -- 患者姓名
    o.prescribed_at AS ORDER_TIME, -- 医嘱开立时间
    o.start_at AS ORDER_START_TIME, -- 医嘱开始时间
    COALESCE(o.terminated_at, o.termination_requested_at) AS ORDER_STOP_TIME, -- 医嘱停止时间
    CAST(o.cli_order_type_code AS VARCHAR) AS ORDER_TYPE_CODE, -- 医嘱类型代码
    CAST(o.cli_order_type_code AS VARCHAR) AS ORDER_TYPE_NO, -- 医嘱类型编号
    CAST(o.cli_order_type_code AS VARCHAR) AS ORDER_TYPE_NAME, -- 医嘱类型名称
    CAST(o.order_period_code AS VARCHAR) AS ORDER_PERIOD_CODE, -- 医嘱长期/临时代码
    order_period_vs.value_no AS ORDER_PERIOD_NO, -- 医嘱长期/临时编号
    order_period_vs.value_desc AS ORDER_PERIOD_NAME, -- 医嘱长期/临时名称
    CAST(oi.cs_id AS VARCHAR) AS SERVICE_ID, -- 服务项目ID
    oi.cs_no AS SERVICE_NO, -- 服务项目编号
    oi.order_item_content AS SERVICE_NAME, -- 服务项目名称
    oi.order_item_content AS ORDER_ITEM_CONTENT, -- 医嘱项目内容
    CAST(o.prescribing_dept_id AS VARCHAR) AS PRESCRIBING_DEPT_ID, -- 开立科室ID
    prescribing_dept.dept_no AS PRESCRIBING_DEPT_NO, -- 开立科室编号
    prescribing_dept.dept_name AS PRESCRIBING_DEPT_NAME, -- 开立科室名称
    CAST(o.prescribing_ward_id AS VARCHAR) AS PRESCRIBING_WARD_ID, -- 开立病区ID
    prescribing_ward.ward_no AS PRESCRIBING_WARD_NO, -- 开立病区编号
    prescribing_ward.ward_name AS PRESCRIBING_WARD_NAME, -- 开立病区名称
    CAST(o.prescribing_doctor_id AS VARCHAR) AS PRESCRIBED_BY, -- 开立医生ID
    o.prescribing_doctor_no AS PRESCRIBED_NO, -- 开立医生编号
    o.prescribing_doctor_name AS PRESCRIBED_NAME, -- 开立医生姓名
    CAST(oi.goods_id AS VARCHAR) AS MEDICINE_ID, -- 药品ID
    oi.goods_no AS MEDICINE_PRIMARY_NO, -- 药品主编号
    oi.order_item_content AS MEDICINE_NAME, -- 药品名称
    med_type_vs.value_id AS MED_TYPE_CODE, -- 药品类型代码
    med_type_vs.value_no AS MED_TYPE_NO, -- 药品类型编号
    med_type_vs.value_desc AS MED_TYPE_NAME, -- 药品类型名称
    CAST(COALESCE(oi.antibactrl_level_code, md.antibactrl_level_code) AS VARCHAR) AS ANTIBACTRL_LEVEL_CODE, -- 抗菌药物等级代码(value_id)
    antiba_level_vs.value_no AS ANTIBACTRL_LEVEL_NO, -- 抗菌药物等级编号(1=非抗菌,2=非限制,3=限制,4=特殊)
    antiba_level_vs.value_desc AS ANTIBACTRL_LEVEL_NAME, -- 抗菌药物等级名称
    -- === 修复FLAG判断逻辑: antibactrl_level_code存储的是value_id而非value_no ===
    -- 263885=非抗菌药物(value_no=1), 138399=非限制使用(value_no=2), 138400=限制使用(value_no=3), 138401=特殊使用(value_no=4)
    CASE WHEN CAST(COALESCE(oi.antibactrl_level_code, md.antibactrl_level_code) AS VARCHAR) = '263885' THEN '98175' ELSE '98176' END AS NON_ANTIBA_FLAG, -- 非抗菌药物标志
    CASE WHEN CAST(COALESCE(oi.antibactrl_level_code, md.antibactrl_level_code) AS VARCHAR) = '138400' THEN '98175' ELSE '98176' END AS ANTIBA_REST_FLAG, -- 限制级抗菌药物标志
    CASE WHEN CAST(COALESCE(oi.antibactrl_level_code, md.antibactrl_level_code) AS VARCHAR) = '138399' THEN '98175' ELSE '98176' END AS ANTIBA_UNREST_FLAG, -- 非限制级抗菌药物标志
    CASE WHEN CAST(COALESCE(oi.antibactrl_level_code, md.antibactrl_level_code) AS VARCHAR) IN ('138401', '399632529', '399632530') THEN '98175' ELSE '98176' END AS ANTIBA_SPEC_FLAG, -- 特殊级抗菌药物标志
    CASE WHEN ies.inp_emr_set_id is not null  THEN '98175' ELSE '98176' END AS ANTIBA_CONS_FLAG, -- 抗菌药会诊标志
    CASE WHEN CAST(o.order_period_code AS VARCHAR) = '138128' OR order_period_vs.value_no = '1' OR order_period_vs.value_desc LIKE '%长期%' THEN '98175' ELSE '98176' END AS LONG_TERM_ORDER_FLAG, -- 长期医嘱标志
    CASE WHEN (CAST(o.order_period_code AS VARCHAR) = '138128' OR order_period_vs.value_no = '1' OR order_period_vs.value_desc LIKE '%长期%') AND COALESCE(o.terminated_at, o.termination_requested_at) IS NOT NULL AND COALESCE(o.terminated_at, o.termination_requested_at)::DATE = o.prescribed_at::DATE THEN '98175' ELSE '98176' END AS SAME_DAY_STOP_FLAG, -- 当天停止长期医嘱标志
    CAST(o.cli_order_status AS VARCHAR) AS CURRENT_STATUS, -- 当前状态
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID, -- 院区ID
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO, -- 院区编号
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医院范围SOID
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID, -- 医院SOID
    m.SYS_SOID AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(oi.lake_del_flag, 0) AS SMALLINT) AS IS_DEL, -- 删除标志
    COALESCE(oi.created_at, oi.lake_modified_at) AS CREATED_AT, -- 创建时间
    COALESCE(oi.modified_at, oi.lake_modified_at, clock_timestamp()) AS MODIFIED_AT, -- 修改时间
    'ODS' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    clock_timestamp() AS LOCAL_CREATED_AT, -- 本地创建时间
    clock_timestamp() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    CAST(oi.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_inp_qctag_clinic_order_main m
INNER JOIN ods_win60.inp_cli_order_item oi    ON m.source_cli_order_item_id = oi.cli_order_item_id
INNER JOIN ods_win60.inp_cli_order o    ON oi.cli_order_id = o.cli_order_id    AND oi.hospital_soid = o.hospital_soid
INNER JOIN ods_win60.inpatient_encounter ie    ON oi.encounter_id = ie.encounter_id    AND oi.hospital_soid = ie.hospital_soid
LEFT JOIN ods_win60.inpatient_emr_set ies    ON oi.encounter_id = ies.encounter_id   AND oi.hospital_soid = ies.hospital_soid
and ies.inp_mrt_id=475014612614404096 and ies.is_del=0 
LEFT JOIN public.basedata_organization hos  ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code    AND hos.is_del='0'
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set order_period_vs
    ON CAST(o.order_period_code AS VARCHAR) = order_period_vs.value_id
    AND order_period_vs.code_system_id = '97743'
    AND COALESCE(order_period_vs.is_del, 0) = 0
LEFT JOIN public.dict_dept prescribing_dept
    ON CAST(o.prescribing_dept_id AS VARCHAR) = prescribing_dept.dept_id
    AND COALESCE(prescribing_dept.is_del, 0) = 0
LEFT JOIN public.dict_ward prescribing_ward
    ON CAST(o.prescribing_ward_id AS VARCHAR) = prescribing_ward.ward_id
    AND COALESCE(prescribing_ward.is_del, 0) = 0
LEFT JOIN ods_win60.medicine_detail md
    ON oi.goods_id = md.medicine_id
    AND oi.hospital_soid = md.hospital_soid
    AND COALESCE(md.lake_del_flag, 0) = 0
LEFT JOIN public.value_set source_med_type_vs
    ON CAST(oi.cs_type_code AS VARCHAR) = source_med_type_vs.value_id
    AND source_med_type_vs.code_system_id = '97871'
    AND COALESCE(source_med_type_vs.is_del, 0) = 0
LEFT JOIN public.value_set med_type_vs
    ON source_med_type_vs.value_no = med_type_vs.value_no
    AND med_type_vs.code_system_id = '98362'
    AND COALESCE(med_type_vs.is_del, 0) = 0
-- === 新增: JOIN抗菌药物等级字典获取名称 ===
LEFT JOIN public.value_set antiba_level_vs
    ON CAST(COALESCE(oi.antibactrl_level_code, md.antibactrl_level_code) AS VARCHAR) = antiba_level_vs.value_id
    AND antiba_level_vs.code_system_id = '97779'
    AND COALESCE(antiba_level_vs.is_del, 0) = 0
WHERE
    COALESCE(oi.lake_del_flag, 0) = 0
    AND COALESCE(o.lake_del_flag, 0) = 0
    AND COALESCE(ie.lake_del_flag, 0) = 0
ORDER BY
    CLI_ORDER_ITEM_ID, SYS_SOID, HOSP_SCOPE_SOID, MODIFIED_AT DESC NULLS LAST
;

CREATE INDEX idx_tmp_inp_qctag_clinic_order_99_final_key
ON tmp.tmp_inp_qctag_clinic_order_99_final
(
    CLI_ORDER_ITEM_ID,
    SYS_SOID,
    HOSP_SCOPE_SOID
);

ANALYZE tmp.tmp_inp_qctag_clinic_order_99_final;

DELETE FROM public.INP_QCTAG_CLINIC_ORDER t
USING tmp.tmp_inp_qctag_clinic_order_99_final f
WHERE
    t.CLI_ORDER_ITEM_ID = f.CLI_ORDER_ITEM_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.INP_QCTAG_CLINIC_ORDER
(
    CLI_ORDER_ITEM_ID, -- 医嘱项目ID
    CLI_ORDER_ID, -- 医嘱ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    ORDER_TIME, -- 医嘱开立时间
    ORDER_START_TIME, -- 医嘱开始时间
    ORDER_STOP_TIME, -- 医嘱停止时间
    ORDER_TYPE_CODE, -- 医嘱类型代码
    ORDER_TYPE_NO, -- 医嘱类型编号
    ORDER_TYPE_NAME, -- 医嘱类型名称
    ORDER_PERIOD_CODE, -- 医嘱长期/临时代码
    ORDER_PERIOD_NO, -- 医嘱长期/临时编号
    ORDER_PERIOD_NAME, -- 医嘱长期/临时名称
    SERVICE_ID, -- 服务项目ID
    SERVICE_NO, -- 服务项目编号
    SERVICE_NAME, -- 服务项目名称
    ORDER_ITEM_CONTENT, -- 医嘱项目内容
    PRESCRIBING_DEPT_ID, -- 开立科室ID
    PRESCRIBING_DEPT_NO, -- 开立科室编号
    PRESCRIBING_DEPT_NAME, -- 开立科室名称
    PRESCRIBING_WARD_ID, -- 开立病区ID
    PRESCRIBING_WARD_NO, -- 开立病区编号
    PRESCRIBING_WARD_NAME, -- 开立病区名称
    PRESCRIBED_BY, -- 开立医生ID
    PRESCRIBED_NO, -- 开立医生编号
    PRESCRIBED_NAME, -- 开立医生姓名
    MEDICINE_ID, -- 药品ID
    MEDICINE_PRIMARY_NO, -- 药品主编号
    MEDICINE_NAME, -- 药品名称
    MED_TYPE_CODE, -- 药品类型代码
    MED_TYPE_NO, -- 药品类型编号
    MED_TYPE_NAME, -- 药品类型名称
    ANTIBACTRL_LEVEL_CODE, -- 抗菌药物等级代码
    ANTIBACTRL_LEVEL_NO, -- 抗菌药物等级编号
    ANTIBACTRL_LEVEL_NAME, -- 抗菌药物等级名称
    NON_ANTIBA_FLAG, -- 非抗菌药物标志
    ANTIBA_REST_FLAG, -- 限制级抗菌药物标志
    ANTIBA_UNREST_FLAG, -- 非限制级抗菌药物标志
    ANTIBA_SPEC_FLAG, -- 特殊级抗菌药物标志
    ANTIBA_CONS_FLAG, -- 抗菌药会诊标志
    LONG_TERM_ORDER_FLAG, -- 长期医嘱标志
    SAME_DAY_STOP_FLAG, -- 当天停止医嘱标志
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
    f.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID, -- 医嘱项目ID
    f.CLI_ORDER_ID AS CLI_ORDER_ID, -- 医嘱ID
    f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID AS PERSON_ID, -- 患者ID
    f.FULL_NAME AS FULL_NAME, -- 患者姓名
    f.ORDER_TIME AS ORDER_TIME, -- 医嘱开立时间
    f.ORDER_START_TIME AS ORDER_START_TIME, -- 医嘱开始时间
    f.ORDER_STOP_TIME AS ORDER_STOP_TIME, -- 医嘱停止时间
    f.ORDER_TYPE_CODE AS ORDER_TYPE_CODE, -- 医嘱类型代码
    f.ORDER_TYPE_NO AS ORDER_TYPE_NO, -- 医嘱类型编号
    f.ORDER_TYPE_NAME AS ORDER_TYPE_NAME, -- 医嘱类型名称
    f.ORDER_PERIOD_CODE AS ORDER_PERIOD_CODE, -- 医嘱长期/临时代码
    f.ORDER_PERIOD_NO AS ORDER_PERIOD_NO, -- 医嘱长期/临时编号
    f.ORDER_PERIOD_NAME AS ORDER_PERIOD_NAME, -- 医嘱长期/临时名称
    f.SERVICE_ID AS SERVICE_ID, -- 服务项目ID
    f.SERVICE_NO AS SERVICE_NO, -- 服务项目编号
    f.SERVICE_NAME AS SERVICE_NAME, -- 服务项目名称
    f.ORDER_ITEM_CONTENT AS ORDER_ITEM_CONTENT, -- 医嘱项目内容
    f.PRESCRIBING_DEPT_ID AS PRESCRIBING_DEPT_ID, -- 开立科室ID
    f.PRESCRIBING_DEPT_NO AS PRESCRIBING_DEPT_NO, -- 开立科室编号
    f.PRESCRIBING_DEPT_NAME AS PRESCRIBING_DEPT_NAME, -- 开立科室名称
    f.PRESCRIBING_WARD_ID AS PRESCRIBING_WARD_ID, -- 开立病区ID
    f.PRESCRIBING_WARD_NO AS PRESCRIBING_WARD_NO, -- 开立病区编号
    f.PRESCRIBING_WARD_NAME AS PRESCRIBING_WARD_NAME, -- 开立病区名称
    f.PRESCRIBED_BY AS PRESCRIBED_BY, -- 开立医生ID
    f.PRESCRIBED_NO AS PRESCRIBED_NO, -- 开立医生编号
    f.PRESCRIBED_NAME AS PRESCRIBED_NAME, -- 开立医生姓名
    f.MEDICINE_ID AS MEDICINE_ID, -- 药品ID
    f.MEDICINE_PRIMARY_NO AS MEDICINE_PRIMARY_NO, -- 药品主编号
    f.MEDICINE_NAME AS MEDICINE_NAME, -- 药品名称
    f.MED_TYPE_CODE AS MED_TYPE_CODE, -- 药品类型代码
    f.MED_TYPE_NO AS MED_TYPE_NO, -- 药品类型编号
    f.MED_TYPE_NAME AS MED_TYPE_NAME, -- 药品类型名称
    f.ANTIBACTRL_LEVEL_CODE AS ANTIBACTRL_LEVEL_CODE, -- 抗菌药物等级代码
    f.ANTIBACTRL_LEVEL_NO AS ANTIBACTRL_LEVEL_NO, -- 抗菌药物等级编号
    f.ANTIBACTRL_LEVEL_NAME AS ANTIBACTRL_LEVEL_NAME, -- 抗菌药物等级名称
    f.NON_ANTIBA_FLAG AS NON_ANTIBA_FLAG, -- 非抗菌药物标志
    f.ANTIBA_REST_FLAG AS ANTIBA_REST_FLAG, -- 限制级抗菌药物标志
    f.ANTIBA_UNREST_FLAG AS ANTIBA_UNREST_FLAG, -- 非限制级抗菌药物标志
    f.ANTIBA_SPEC_FLAG AS ANTIBA_SPEC_FLAG, -- 特殊级抗菌药物标志
    f.ANTIBA_CONS_FLAG AS ANTIBA_CONS_FLAG, -- 抗菌药会诊标志
    f.LONG_TERM_ORDER_FLAG AS LONG_TERM_ORDER_FLAG, -- 长期医嘱标志
    f.SAME_DAY_STOP_FLAG AS SAME_DAY_STOP_FLAG, -- 当天停止医嘱标志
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
FROM tmp.tmp_inp_qctag_clinic_order_99_final f
;

