-- ============================================================
-- IOC_OUTP_QCTAG_ENC 互联网诊疗 HDW 抽取脚本
-- 目标表: public.IOC_OUTP_QCTAG_ENC
-- 源库: HDW source schema，命中路由清单按 ods_win60/ods_blsj
-- 目标库: public
-- 规则: 线上就诊事实以 cis_outpatient_encounter 为主表，互联网标识来自 internet_encounter 字段和 internet_buy_flag。
-- ============================================================
CREATE SCHEMA IF NOT EXISTS tmp;

DROP TABLE IF EXISTS tmp.tmp_ioc_outp_qctag_enc_main;

CREATE TABLE tmp.tmp_ioc_outp_qctag_enc_main
(
    source_encounter_id NUMERIC(19, 0),
    source_hospital_soid NUMERIC(19, 0),
    source_visit_doctor_id NUMERIC(19, 0),
    source_reg_doctor_id NUMERIC(19, 0),
    ENCOUNTER_ID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    SOURCE_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_ioc_outp_qctag_enc_main
(
    source_encounter_id,
    source_hospital_soid,
    source_visit_doctor_id,
    source_reg_doctor_id,
    ENCOUNTER_ID,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    SOURCE_TABLE_CREATED_AT
)
SELECT DISTINCT
    CE.encounter_id,
    CE.hospital_soid,
    COALESCE(CE.visited_doctor_id, CE.first_visited_doctor_id, CE.scheduled_doctor_id, OE.visited_doctor_id, OE.first_visited_doctor_id, OE.scheduled_doctor_id) AS source_visit_doctor_id,
    COALESCE(CE.scheduled_doctor_id, OE.scheduled_doctor_id) AS source_reg_doctor_id,
    CAST(CE.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
    CAST(COALESCE(hos.id, org.id, '1') AS VARCHAR) AS HOSPITAL_SOID,
    CAST('WIN60' AS VARCHAR) AS SYS_SOID,
    TO_CHAR(CE.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM ods_win60.cis_outpatient_encounter CE
LEFT JOIN ods_win60.outpatient_encounter OE
    ON CE.encounter_id = OE.encounter_id
    AND CE.hospital_soid = OE.hospital_soid
LEFT JOIN ods_win60.outpatient_record ORC
    ON CE.encounter_id = ORC.encounter_id
    AND CE.hospital_soid = ORC.hospital_soid
LEFT JOIN ods_win60.emr_set ES
    ON CE.encounter_id = ES.encounter_id
    AND CE.hospital_soid = ES.hospital_soid
LEFT JOIN ods_win60.emr_record_content ERC
    ON ES.emr_set_id = ERC.emr_set_id
    AND ES.hospital_soid = ERC.hospital_soid
LEFT JOIN ods_win60.diagnosis_principal DP
    ON CE.encounter_id = DP.diagnosis_encounter_id
    AND CE.hospital_soid = DP.hospital_soid
LEFT JOIN ods_win60.clinical_order CO
    ON CE.encounter_id = CO.encounter_id
    AND CE.hospital_soid = CO.hospital_soid
LEFT JOIN ods_win60.drug_order DRO
    ON CO.cli_order_id = DRO.cli_order_id
    AND CO.hospital_soid = DRO.hospital_soid
LEFT JOIN ods_win60.outp_med_dispense_detail OMD
    ON CE.encounter_id = OMD.encounter_id
    AND CE.hospital_soid = OMD.hospital_soid
LEFT JOIN ods_win60.settlement_detail SD
    ON CE.encounter_id = SD.encounter_id
    AND CE.hospital_soid = SD.hospital_soid
LEFT JOIN ods_win60.service_purch_order_detail SPOD
    ON SD.service_purch_order_detail_id = SPOD.service_purch_order_detail_id
    AND SD.hospital_soid = SPOD.hospital_soid
LEFT JOIN ods_win60.settlement ST
    ON SD.settlement_id = ST.settlement_id
    AND SD.hospital_soid = ST.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(CE.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN public.basedata_organization org
    ON CAST(CE.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    (
        CE.lake_modified_at >= ${TIMESTAMP}
        OR OE.lake_modified_at >= ${TIMESTAMP}
        OR ORC.lake_modified_at >= ${TIMESTAMP}
        OR ES.lake_modified_at >= ${TIMESTAMP}
        OR ERC.lake_modified_at >= ${TIMESTAMP}
        OR DP.lake_modified_at >= ${TIMESTAMP}
        OR CO.lake_modified_at >= ${TIMESTAMP}
        OR DRO.lake_modified_at >= ${TIMESTAMP}
        OR OMD.lake_modified_at >= ${TIMESTAMP}
        OR SD.lake_modified_at >= ${TIMESTAMP}
        OR SPOD.lake_modified_at >= ${TIMESTAMP}
        OR ST.lake_modified_at >= ${TIMESTAMP}
    )
    AND (
        CE.internet_encounter_type_code IS NOT NULL
        OR CE.internet_encounter_no IS NOT NULL
        OR CE.online_status_flag IS NOT NULL
        OR COALESCE(OE.internet_buy_flag, 0) <> 0
        OR COALESCE(ORC.internet_buy_flag, 0) <> 0
        OR COALESCE(ERC.internet_buy_flag, 0) <> 0
        OR COALESCE(ST.internet_buy_flag, 0) <> 0
    );

DROP TABLE IF EXISTS tmp.tmp_ioc_outp_qctag_enc_final;

CREATE TABLE tmp.tmp_ioc_outp_qctag_enc_final
(
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_TYPE_CODE VARCHAR(64),
    ENCOUNTER_TYPE_NO VARCHAR(64),
    ENCOUNTER_TYPE_NAME VARCHAR(128),
    PERSON_ID VARCHAR(64),
    FULL_NAME VARCHAR(128),
    BIRTH_DATE DATE,
    GENDER_CODE VARCHAR(64),
    GENDER_NO VARCHAR(64),
    GENDER_NAME VARCHAR(128),
    RECORD_AT TIMESTAMP,
    VISIT_AT TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    EMR_RECORD_FLAG VARCHAR(8),
    STD_DX_FLAG VARCHAR(8),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(128),
    REGISTER_ID VARCHAR(64),
    REGISTER_AT TIMESTAMP,
    REG_DEPT_ID VARCHAR(64),
    REG_DEPT_NO VARCHAR(32),
    REG_DEPT_NAME VARCHAR(64),
    REG_DOCTOR_ID VARCHAR(64),
    REG_DOCTOR_NO VARCHAR(64),
    REG_DOCTOR_NAME VARCHAR(128),
    IOC_REG_FLAG VARCHAR(8),
    IOC_REG_QTY NUMERIC(9,2),
    IOC_REG_AMT NUMERIC(9,2),
    TIMEOUT_NO_RESP_FLAG VARCHAR(8),
    SUCC_VISIT_FLAG VARCHAR(8),
    VISIT_QTY NUMERIC(9,2),
    OFF_HOUR_FLAG VARCHAR(8),
    SENIOR_DOC_FLAG VARCHAR(8),
    IOC_PHAR_SERV_FLAG VARCHAR(8),
    IOC_PRES_FLAG VARCHAR(8),
    DRUG_DELIV_FLAG VARCHAR(8),
    SATISFACT_FLAG VARCHAR(8),
    COMPLAINT_FLAG VARCHAR(8),
    CHG_DEPT_ID VARCHAR(64),
    CHG_DEPT_NO VARCHAR(32),
    CHG_DEPT_NAME VARCHAR(64),
    ONLINE_PAY_AT TIMESTAMP,
    PAY_AMOUNT NUMERIC(9,2),
    CURRENT_STATUS VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SYS_DATA_SOURCE VARCHAR(32),
    IS_SYNC VARCHAR(8),
    LOCAL_CREATED_AT TIMESTAMP,
    LOCAL_MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT VARCHAR(64),
    LOCAL_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_ioc_outp_qctag_enc_final
(
    ENCOUNTER_ID, -- 就诊标识 / 注释与示例：关联OUTP_ENCOUNTER表
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码 / 术语或枚举：97746 / 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    ENCOUNTER_TYPE_NO, -- 就诊类型编码 / 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识 / 注释与示例：关联PERSON表
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码 / 术语或枚举：12535 / 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别
    GENDER_NO, -- 性别编码
    GENDER_NAME, -- 性别名称
    RECORD_AT, -- 记录时间
    VISIT_AT, -- 就诊时间
    DEPT_ID, -- 科室标识(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NO, -- 科室编码(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NAME, -- 科室名称(就诊)
    DOCTOR_ID, -- 医生标识(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    DOCTOR_NO, -- 医生工号(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    DOCTOR_NAME, -- 医生姓名(就诊)
    EMR_RECORD_FLAG, -- 电子病历使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊就诊使用电子病历系统书写病历
    STD_DX_FLAG, -- 标准诊断使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊病历诊断使用符合《疾病分类与代码国家临床版》规范的标准诊断编码
    PRIMARY_DIAG_NO, -- 主诊断编码 / 注释与示例：ICD-10编码
    PRIMARY_DIAG_NAME, -- 主诊断名称 / 注释与示例：ICD-10诊断名称
    REGISTER_ID, -- 挂号记录标识(线上) / 注释与示例：关联OUTP_REGISTER表
    REGISTER_AT, -- 挂号时间(线上)
    REG_DEPT_ID, -- 挂号科室标识 / 注释与示例：关联字典表科室DICT_DEPT
    REG_DEPT_NO, -- 挂号科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    REG_DEPT_NAME, -- 挂号科室名称
    REG_DOCTOR_ID, -- 挂号医生标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    REG_DOCTOR_NO, -- 挂号医生编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    REG_DOCTOR_NAME, -- 挂号医生姓名
    IOC_REG_FLAG, -- 挂号标志(互联网) / 术语或枚举：98175:是,98176:否
    IOC_REG_QTY, -- 挂号人次(默认为1)
    IOC_REG_AMT, -- 挂号金额
    TIMEOUT_NO_RESP_FLAG, -- 超时未接诊标志 / 术语或枚举：98175:是,98176:否
    SUCC_VISIT_FLAG, -- 问诊执行标志 / 术语或枚举：98175:是,98176:否
    VISIT_QTY, -- 问诊人次(默认为1)
    OFF_HOUR_FLAG, -- 非工作时间标志 / 术语或枚举：98175:是,98176:否
    SENIOR_DOC_FLAG, -- 专家医师接诊标志 / 术语或枚举：98175:是,98176:否
    IOC_PHAR_SERV_FLAG, -- 互联网提供药品服务标志 / 术语或枚举：98175:是,98176:否
    IOC_PRES_FLAG, -- 互联网开具药品处方标志 / 术语或枚举：98175:是,98176:否
    DRUG_DELIV_FLAG, -- 药品配送标志 / 术语或枚举：98175:是,98176:否
    SATISFACT_FLAG, -- 患者满意标志 / 术语或枚举：98175:是,98176:否
    COMPLAINT_FLAG, -- 患者投诉标志 / 术语或枚举：98175:是,98176:否
    CHG_DEPT_ID, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    CHG_DEPT_NO, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    CHG_DEPT_NAME, -- 收费科室名称
    ONLINE_PAY_AT, -- 在线支付时间
    PAY_AMOUNT, -- 支付金额
    CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT, -- 最后修改日期时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表入湖时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    CAST(CE.encounter_id AS VARCHAR) AS ENCOUNTER_ID, -- 就诊标识 / 注释与示例：关联OUTP_ENCOUNTER表
    CAST(CE.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码 / 术语或枚举：97746 / 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO, -- 就诊类型编码 / 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    CAST(CE.person_id AS VARCHAR) AS PERSON_ID, -- 个人信息标识 / 注释与示例：关联PERSON表
    CAST(COALESCE(CE.full_name, ORC.full_name, OE.patient_name) AS VARCHAR) AS FULL_NAME, -- 姓名
    COALESCE(CE.birth_date, ORC.birth_date) AS BIRTH_DATE, -- 出生日期
    CAST(COALESCE(CE.gender_code, ORC.gender_code) AS VARCHAR) AS GENDER_CODE, -- 性别代码 / 术语或枚举：12535 / 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别
    gender_vs.value_no AS GENDER_NO, -- 性别编码
    gender_vs.value_desc AS GENDER_NAME, -- 性别名称
    COALESCE(CE.first_visited_at, CE.visited_at, OE.first_visited_at, OE.visited_at, CE.lake_modified_at) AS RECORD_AT, -- 记录时间
    COALESCE(CE.visited_at, CE.first_visited_at, OE.visited_at, OE.first_visited_at, CE.lake_modified_at) AS VISIT_AT, -- 就诊时间
    CAST(COALESCE(CE.visited_dept_id, CE.first_visited_dept_id, CE.enc_dept_id, OE.visited_dept_id, OE.first_visited_dept_id, OE.enc_dept_id) AS VARCHAR) AS DEPT_ID, -- 科室标识(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    CAST(COALESCE(OE.visited_dept_no, OE.first_visited_dept_no, OE.enc_dept_no, CAST(CE.visited_dept_id AS VARCHAR), CAST(CE.first_visited_dept_id AS VARCHAR), CAST(CE.enc_dept_id AS VARCHAR)) AS VARCHAR) AS DEPT_NO, -- 科室编码(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    CAST(COALESCE(CE.visited_dept_name, CE.first_visited_dept_name, CE.enc_dept_name, OE.visited_dept_name, OE.first_visited_dept_name, OE.enc_dept_name) AS VARCHAR) AS DEPT_NAME, -- 科室名称(就诊)
    CAST(M.source_visit_doctor_id AS VARCHAR) AS DOCTOR_ID, -- 医生标识(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    CAST(COALESCE(DOC.employee_no, OE.visited_doctor_no, OE.first_visited_doctor_no, OE.scheduled_doctor_no, CAST(CE.visited_doctor_id AS VARCHAR), CAST(CE.first_visited_doctor_id AS VARCHAR), CAST(CE.scheduled_doctor_id AS VARCHAR)) AS VARCHAR) AS DOCTOR_NO, -- 医生工号(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    CAST(COALESCE(DOC.employee_name, CE.visited_doctor_name, CE.first_visited_doctor_name, CE.scheduled_doctor_name, OE.visited_doctor_name, OE.first_visited_doctor_name, OE.scheduled_doctor_name) AS VARCHAR) AS DOCTOR_NAME, -- 医生姓名(就诊)
    CASE WHEN MAX(ES.emr_set_id) IS NOT NULL OR MAX(ERC.emr_record_content_id) IS NOT NULL THEN '98175' ELSE '98176' END AS EMR_RECORD_FLAG, -- 电子病历使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊就诊使用电子病历系统书写病历
    CASE WHEN MAX(CASE WHEN CAST(DP.standard_diagnosis_flag AS VARCHAR) = '98175' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS STD_DX_FLAG, -- 标准诊断使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊病历诊断使用符合《疾病分类与代码国家临床版》规范的标准诊断编码
    CAST(MAX(DP.diagnosis_no) AS VARCHAR) AS PRIMARY_DIAG_NO, -- 主诊断编码 / 注释与示例：ICD-10编码
    CAST(MAX(DP.diagnosis_desc) AS VARCHAR) AS PRIMARY_DIAG_NAME, -- 主诊断名称 / 注释与示例：ICD-10诊断名称
    CAST(COALESCE(CE.internet_encounter_no, CE.enc_reg_seq_no, OE.enc_reg_seq_no, CAST(CE.encounter_id AS VARCHAR)) AS VARCHAR) AS REGISTER_ID, -- 挂号记录标识(线上) / 注释与示例：关联OUTP_REGISTER表
    COALESCE(CE.scheduled_at, OE.scheduled_at, CE.lake_modified_at) AS REGISTER_AT, -- 挂号时间(线上)
    CAST(COALESCE(CE.enc_dept_id, OE.enc_dept_id) AS VARCHAR) AS REG_DEPT_ID, -- 挂号科室标识 / 注释与示例：关联字典表科室DICT_DEPT
    CAST(COALESCE(OE.enc_dept_no, CAST(CE.enc_dept_id AS VARCHAR)) AS VARCHAR) AS REG_DEPT_NO, -- 挂号科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    CAST(COALESCE(CE.enc_dept_name, OE.enc_dept_name) AS VARCHAR) AS REG_DEPT_NAME, -- 挂号科室名称
    CAST(M.source_reg_doctor_id AS VARCHAR) AS REG_DOCTOR_ID, -- 挂号医生标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    CAST(COALESCE(REG_DOC.employee_no, OE.scheduled_doctor_no, CAST(CE.scheduled_doctor_id AS VARCHAR)) AS VARCHAR) AS REG_DOCTOR_NO, -- 挂号医生编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    CAST(COALESCE(REG_DOC.employee_name, CE.scheduled_doctor_name, OE.scheduled_doctor_name) AS VARCHAR) AS REG_DOCTOR_NAME, -- 挂号医生姓名
    CASE WHEN CE.internet_encounter_no IS NOT NULL OR CE.internet_encounter_type_code IS NOT NULL OR COALESCE(OE.internet_buy_flag, 0) <> 0 THEN '98175' ELSE '98176' END AS IOC_REG_FLAG, -- 挂号标志(互联网) / 术语或枚举：98175:是,98176:否
    CAST(1 AS NUMERIC(9, 2)) AS IOC_REG_QTY, -- 挂号人次(默认为1)
    CAST(MAX(COALESCE(SD.retail_amount, CE.charge_amount, 0)) AS NUMERIC(9, 2)) AS IOC_REG_AMT, -- 挂号金额
    CAST('98176' AS VARCHAR) AS TIMEOUT_NO_RESP_FLAG, -- 超时未接诊标志 / 术语或枚举：98175:是,98176:否
    CASE WHEN COALESCE(CE.visited_at, CE.first_visited_at, OE.visited_at, OE.first_visited_at) IS NOT NULL THEN '98175' ELSE '98176' END AS SUCC_VISIT_FLAG, -- 问诊执行标志 / 术语或枚举：98175:是,98176:否
    CAST(1 AS NUMERIC(9, 2)) AS VISIT_QTY, -- 问诊人次(默认为1)
    CASE WHEN EXTRACT(ISODOW FROM COALESCE(CE.visited_at, CE.first_visited_at, OE.visited_at, OE.first_visited_at, CE.lake_modified_at)) IN (6, 7) OR EXTRACT(HOUR FROM COALESCE(CE.visited_at, CE.first_visited_at, OE.visited_at, OE.first_visited_at, CE.lake_modified_at)) < 8 OR EXTRACT(HOUR FROM COALESCE(CE.visited_at, CE.first_visited_at, OE.visited_at, OE.first_visited_at, CE.lake_modified_at)) >= 18 THEN '98175' ELSE '98176' END AS OFF_HOUR_FLAG, -- 非工作时间标志 / 术语或枚举：98175:是,98176:否
    CASE WHEN MAX(CASE WHEN COALESCE(title_vs.value_desc, '') LIKE '%主任%' OR COALESCE(title_vs.value_desc, '') LIKE '%副高%' OR COALESCE(title_vs.value_desc, '') LIKE '%专家%' THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS SENIOR_DOC_FLAG, -- 专家医师接诊标志 / 术语或枚举：98175:是,98176:否
    CASE WHEN MAX(CASE WHEN DRO.cli_order_id IS NOT NULL OR OMD.outp_med_disp_detail_id IS NOT NULL THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IOC_PHAR_SERV_FLAG, -- 互联网提供药品服务标志 / 术语或枚举：98175:是,98176:否
    CASE WHEN MAX(CASE WHEN DRO.cli_order_id IS NOT NULL THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IOC_PRES_FLAG, -- 互联网开具药品处方标志 / 术语或枚举：98175:是,98176:否
    CASE WHEN MAX(CASE WHEN SPOD.drug_disp_flag IS NOT NULL OR OMD.outp_med_disp_detail_id IS NOT NULL THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS DRUG_DELIV_FLAG, -- 药品配送标志 / 术语或枚举：98175:是,98176:否
    CAST('98176' AS VARCHAR) AS SATISFACT_FLAG, -- 患者满意标志 / 术语或枚举：98175:是,98176:否
    CAST('98176' AS VARCHAR) AS COMPLAINT_FLAG, -- 患者投诉标志 / 术语或枚举：98175:是,98176:否
    CAST(MAX(COALESCE(SD.cost_center_dept_id, SD.exec_dept_id, SD.prescribing_dept_id)) AS VARCHAR) AS CHG_DEPT_ID, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    CAST(MAX(COALESCE(SD.cost_center_dept_no, SD.exec_dept_no, SD.prescribing_dept_no)) AS VARCHAR) AS CHG_DEPT_NO, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    CAST(MAX(COALESCE(SD.cost_center_dept_name, SD.exec_dept_name, SD.prescribing_dept_name)) AS VARCHAR) AS CHG_DEPT_NAME, -- 收费科室名称
    MAX(ST.settled_at) AS ONLINE_PAY_AT, -- 在线支付时间
    CAST(MAX(COALESCE(ST.settlement_retail_amount, SD.retail_amount, CE.charge_amount, 0)) AS NUMERIC(9, 2)) AS PAY_AMOUNT, -- 支付金额
    CAST('1' AS VARCHAR) AS CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    M.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    M.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    M.SYS_SOID AS SYS_SOID, -- 系统SOID
    CAST(COALESCE(CE.lake_del_flag, CE.is_del, 0) AS SMALLINT) AS IS_DEL, -- 逻辑删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 创建日期时间
    CURRENT_TIMESTAMP AS MODIFIED_AT, -- 最后修改日期时间
    CAST('WIN60' AS VARCHAR) AS SYS_DATA_SOURCE, -- 系统数据来源
    CAST('0' AS VARCHAR) AS IS_SYNC, -- 同步标志
    CURRENT_TIMESTAMP AS LOCAL_CREATED_AT, -- 本地创建时间
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT, -- 本地修改时间
    M.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表入湖时间
    TO_CHAR(CURRENT_TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ioc_outp_qctag_enc_main M
INNER JOIN ods_win60.cis_outpatient_encounter CE
    ON M.source_encounter_id = CE.encounter_id
    AND M.source_hospital_soid = CE.hospital_soid
LEFT JOIN ods_win60.outpatient_encounter OE
    ON M.source_encounter_id = OE.encounter_id
    AND M.source_hospital_soid = OE.hospital_soid
LEFT JOIN ods_win60.outpatient_record ORC
    ON M.source_encounter_id = ORC.encounter_id
    AND M.source_hospital_soid = ORC.hospital_soid
LEFT JOIN ods_win60.emr_set ES
    ON M.source_encounter_id = ES.encounter_id
    AND M.source_hospital_soid = ES.hospital_soid
LEFT JOIN ods_win60.emr_record_content ERC
    ON ES.emr_set_id = ERC.emr_set_id
    AND ES.hospital_soid = ERC.hospital_soid
LEFT JOIN ods_win60.diagnosis_principal DP
    ON M.source_encounter_id = DP.diagnosis_encounter_id
    AND M.source_hospital_soid = DP.hospital_soid
    AND DP.is_del = 0
LEFT JOIN ods_win60.clinical_order CO
    ON M.source_encounter_id = CO.encounter_id
    AND M.source_hospital_soid = CO.hospital_soid
    AND CO.is_del = 0
LEFT JOIN ods_win60.drug_order DRO
    ON CO.cli_order_id = DRO.cli_order_id
    AND CO.hospital_soid = DRO.hospital_soid
    AND DRO.is_del = 0
LEFT JOIN ods_win60.outp_med_dispense_detail OMD
    ON M.source_encounter_id = OMD.encounter_id
    AND M.source_hospital_soid = OMD.hospital_soid
    AND OMD.is_del = 0
LEFT JOIN ods_win60.settlement_detail SD
    ON M.source_encounter_id = SD.encounter_id
    AND M.source_hospital_soid = SD.hospital_soid
    AND SD.is_del = 0
LEFT JOIN ods_win60.service_purch_order_detail SPOD
    ON SD.service_purch_order_detail_id = SPOD.service_purch_order_detail_id
    AND SD.hospital_soid = SPOD.hospital_soid
    AND SPOD.is_del = 0
LEFT JOIN ods_win60.settlement ST
    ON SD.settlement_id = ST.settlement_id
    AND SD.hospital_soid = ST.hospital_soid
    AND ST.is_del = 0
LEFT JOIN ods_win60.employee_info DOC
    ON M.source_visit_doctor_id = DOC.employee_id
    AND M.source_hospital_soid = DOC.hospital_soid
LEFT JOIN ods_win60.employee_info REG_DOC
    ON M.source_reg_doctor_id = REG_DOC.employee_id
    AND M.source_hospital_soid = REG_DOC.hospital_soid
LEFT JOIN public.value_set enc_type_vs
    ON CAST(CE.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(CE.gender_code AS varchar) = gender_vs.value_id
LEFT JOIN public.value_set title_vs
    ON CAST(CE.professional_title_code AS VARCHAR) = title_vs.value_id
GROUP BY
    CE.encounter_id, CE.encounter_type_code, enc_type_vs.value_no, enc_type_vs.value_desc, CE.person_id, CE.full_name, ORC.full_name, OE.patient_name, CE.birth_date, ORC.birth_date, CE.gender_code, ORC.gender_code, gender_vs.value_no, gender_vs.value_desc, CE.first_visited_at, CE.visited_at, OE.first_visited_at, OE.visited_at, CE.lake_modified_at, CE.visited_dept_id, CE.first_visited_dept_id, CE.enc_dept_id, OE.visited_dept_id, OE.first_visited_dept_id, OE.enc_dept_id, OE.visited_dept_no, OE.first_visited_dept_no, OE.enc_dept_no, CE.visited_dept_name, CE.first_visited_dept_name, CE.enc_dept_name, OE.visited_dept_name, OE.first_visited_dept_name, OE.enc_dept_name, M.source_visit_doctor_id, M.source_reg_doctor_id, DOC.employee_no, OE.visited_doctor_no, OE.first_visited_doctor_no, OE.scheduled_doctor_no, DOC.employee_name, CE.visited_doctor_name, CE.first_visited_doctor_name, CE.scheduled_doctor_name, OE.visited_doctor_name, OE.first_visited_doctor_name, OE.scheduled_doctor_name, CE.internet_encounter_no, CE.enc_reg_seq_no, OE.enc_reg_seq_no, CE.scheduled_at, OE.scheduled_at, REG_DOC.employee_no, REG_DOC.employee_name, CE.internet_encounter_type_code, OE.internet_buy_flag, CE.charge_amount, M.HOSP_SCOPE_SOID, M.HOSPITAL_SOID, M.SYS_SOID, CE.lake_del_flag, CE.is_del, M.SOURCE_TABLE_CREATED_AT;

DELETE FROM public.IOC_OUTP_QCTAG_ENC T
USING tmp.tmp_ioc_outp_qctag_enc_final D
WHERE
    T.ENCOUNTER_ID = D.ENCOUNTER_ID
    AND T.SYS_SOID = D.SYS_SOID
    AND T.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID;

INSERT INTO public.IOC_OUTP_QCTAG_ENC
(
    ENCOUNTER_ID, -- 就诊标识 / 注释与示例：关联OUTP_ENCOUNTER表
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码 / 术语或枚举：97746 / 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    ENCOUNTER_TYPE_NO, -- 就诊类型编码 / 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识 / 注释与示例：关联PERSON表
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码 / 术语或枚举：12535 / 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别
    GENDER_NO, -- 性别编码
    GENDER_NAME, -- 性别名称
    RECORD_AT, -- 记录时间
    VISIT_AT, -- 就诊时间
    DEPT_ID, -- 科室标识(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NO, -- 科室编码(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NAME, -- 科室名称(就诊)
    DOCTOR_ID, -- 医生标识(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    DOCTOR_NO, -- 医生工号(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    DOCTOR_NAME, -- 医生姓名(就诊)
    EMR_RECORD_FLAG, -- 电子病历使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊就诊使用电子病历系统书写病历
    STD_DX_FLAG, -- 标准诊断使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊病历诊断使用符合《疾病分类与代码国家临床版》规范的标准诊断编码
    PRIMARY_DIAG_NO, -- 主诊断编码 / 注释与示例：ICD-10编码
    PRIMARY_DIAG_NAME, -- 主诊断名称 / 注释与示例：ICD-10诊断名称
    REGISTER_ID, -- 挂号记录标识(线上) / 注释与示例：关联OUTP_REGISTER表
    REGISTER_AT, -- 挂号时间(线上)
    REG_DEPT_ID, -- 挂号科室标识 / 注释与示例：关联字典表科室DICT_DEPT
    REG_DEPT_NO, -- 挂号科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    REG_DEPT_NAME, -- 挂号科室名称
    REG_DOCTOR_ID, -- 挂号医生标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    REG_DOCTOR_NO, -- 挂号医生编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    REG_DOCTOR_NAME, -- 挂号医生姓名
    IOC_REG_FLAG, -- 挂号标志(互联网) / 术语或枚举：98175:是,98176:否
    IOC_REG_QTY, -- 挂号人次(默认为1)
    IOC_REG_AMT, -- 挂号金额
    TIMEOUT_NO_RESP_FLAG, -- 超时未接诊标志 / 术语或枚举：98175:是,98176:否
    SUCC_VISIT_FLAG, -- 问诊执行标志 / 术语或枚举：98175:是,98176:否
    VISIT_QTY, -- 问诊人次(默认为1)
    OFF_HOUR_FLAG, -- 非工作时间标志 / 术语或枚举：98175:是,98176:否
    SENIOR_DOC_FLAG, -- 专家医师接诊标志 / 术语或枚举：98175:是,98176:否
    IOC_PHAR_SERV_FLAG, -- 互联网提供药品服务标志 / 术语或枚举：98175:是,98176:否
    IOC_PRES_FLAG, -- 互联网开具药品处方标志 / 术语或枚举：98175:是,98176:否
    DRUG_DELIV_FLAG, -- 药品配送标志 / 术语或枚举：98175:是,98176:否
    SATISFACT_FLAG, -- 患者满意标志 / 术语或枚举：98175:是,98176:否
    COMPLAINT_FLAG, -- 患者投诉标志 / 术语或枚举：98175:是,98176:否
    CHG_DEPT_ID, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    CHG_DEPT_NO, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    CHG_DEPT_NAME, -- 收费科室名称
    ONLINE_PAY_AT, -- 在线支付时间
    PAY_AMOUNT, -- 支付金额
    CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT, -- 最后修改日期时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表入湖时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    D.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识 / 注释与示例：关联OUTP_ENCOUNTER表
    D.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码 / 术语或枚举：97746 / 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    D.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编码 / 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    D.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    D.PERSON_ID AS PERSON_ID, -- 个人信息标识 / 注释与示例：关联PERSON表
    D.FULL_NAME AS FULL_NAME, -- 姓名
    D.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
    D.GENDER_CODE AS GENDER_CODE, -- 性别代码 / 术语或枚举：12535 / 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别
    D.GENDER_NO AS GENDER_NO, -- 性别编码
    D.GENDER_NAME AS GENDER_NAME, -- 性别名称
    D.RECORD_AT AS RECORD_AT, -- 记录时间
    D.VISIT_AT AS VISIT_AT, -- 就诊时间
    D.DEPT_ID AS DEPT_ID, -- 科室标识(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    D.DEPT_NO AS DEPT_NO, -- 科室编码(就诊) / 注释与示例：关联字典表科室DICT_DEPT
    D.DEPT_NAME AS DEPT_NAME, -- 科室名称(就诊)
    D.DOCTOR_ID AS DOCTOR_ID, -- 医生标识(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    D.DOCTOR_NO AS DOCTOR_NO, -- 医生工号(就诊) / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    D.DOCTOR_NAME AS DOCTOR_NAME, -- 医生姓名(就诊)
    D.EMR_RECORD_FLAG AS EMR_RECORD_FLAG, -- 电子病历使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊就诊使用电子病历系统书写病历
    D.STD_DX_FLAG AS STD_DX_FLAG, -- 标准诊断使用标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：门诊病历诊断使用符合《疾病分类与代码国家临床版》规范的标准诊断编码
    D.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO, -- 主诊断编码 / 注释与示例：ICD-10编码
    D.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME, -- 主诊断名称 / 注释与示例：ICD-10诊断名称
    D.REGISTER_ID AS REGISTER_ID, -- 挂号记录标识(线上) / 注释与示例：关联OUTP_REGISTER表
    D.REGISTER_AT AS REGISTER_AT, -- 挂号时间(线上)
    D.REG_DEPT_ID AS REG_DEPT_ID, -- 挂号科室标识 / 注释与示例：关联字典表科室DICT_DEPT
    D.REG_DEPT_NO AS REG_DEPT_NO, -- 挂号科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    D.REG_DEPT_NAME AS REG_DEPT_NAME, -- 挂号科室名称
    D.REG_DOCTOR_ID AS REG_DOCTOR_ID, -- 挂号医生标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    D.REG_DOCTOR_NO AS REG_DOCTOR_NO, -- 挂号医生编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    D.REG_DOCTOR_NAME AS REG_DOCTOR_NAME, -- 挂号医生姓名
    D.IOC_REG_FLAG AS IOC_REG_FLAG, -- 挂号标志(互联网) / 术语或枚举：98175:是,98176:否
    D.IOC_REG_QTY AS IOC_REG_QTY, -- 挂号人次(默认为1)
    D.IOC_REG_AMT AS IOC_REG_AMT, -- 挂号金额
    D.TIMEOUT_NO_RESP_FLAG AS TIMEOUT_NO_RESP_FLAG, -- 超时未接诊标志 / 术语或枚举：98175:是,98176:否
    D.SUCC_VISIT_FLAG AS SUCC_VISIT_FLAG, -- 问诊执行标志 / 术语或枚举：98175:是,98176:否
    D.VISIT_QTY AS VISIT_QTY, -- 问诊人次(默认为1)
    D.OFF_HOUR_FLAG AS OFF_HOUR_FLAG, -- 非工作时间标志 / 术语或枚举：98175:是,98176:否
    D.SENIOR_DOC_FLAG AS SENIOR_DOC_FLAG, -- 专家医师接诊标志 / 术语或枚举：98175:是,98176:否
    D.IOC_PHAR_SERV_FLAG AS IOC_PHAR_SERV_FLAG, -- 互联网提供药品服务标志 / 术语或枚举：98175:是,98176:否
    D.IOC_PRES_FLAG AS IOC_PRES_FLAG, -- 互联网开具药品处方标志 / 术语或枚举：98175:是,98176:否
    D.DRUG_DELIV_FLAG AS DRUG_DELIV_FLAG, -- 药品配送标志 / 术语或枚举：98175:是,98176:否
    D.SATISFACT_FLAG AS SATISFACT_FLAG, -- 患者满意标志 / 术语或枚举：98175:是,98176:否
    D.COMPLAINT_FLAG AS COMPLAINT_FLAG, -- 患者投诉标志 / 术语或枚举：98175:是,98176:否
    D.CHG_DEPT_ID AS CHG_DEPT_ID, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    D.CHG_DEPT_NO AS CHG_DEPT_NO, -- 收费科室编码 / 注释与示例：关联字典表科室DICT_DEPT
    D.CHG_DEPT_NAME AS CHG_DEPT_NAME, -- 收费科室名称
    D.ONLINE_PAY_AT AS ONLINE_PAY_AT, -- 在线支付时间
    D.PAY_AMOUNT AS PAY_AMOUNT, -- 支付金额
    D.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    D.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    D.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    D.SYS_SOID AS SYS_SOID, -- 系统SOID
    D.IS_DEL AS IS_DEL, -- 逻辑删除
    D.CREATED_AT AS CREATED_AT, -- 创建日期时间
    D.MODIFIED_AT AS MODIFIED_AT, -- 最后修改日期时间
    D.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    D.IS_SYNC AS IS_SYNC, -- 同步标志
    D.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    D.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    D.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表入湖时间
    D.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ioc_outp_qctag_enc_final D;

DROP TABLE IF EXISTS tmp.tmp_ioc_outp_qctag_enc_final;

DROP TABLE IF EXISTS tmp.tmp_ioc_outp_qctag_enc_main;

