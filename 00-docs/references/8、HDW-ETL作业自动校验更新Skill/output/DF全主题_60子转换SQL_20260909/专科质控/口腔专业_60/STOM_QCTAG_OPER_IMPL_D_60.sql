-- ============================================================
-- STOM_QCTAG_OPER_IMPL_D 口腔专业 HDW 抽取脚本
-- 目标表: public.STOM_QCTAG_OPER_IMPL_D
-- 源表: 仅使用已验证 ODS 60/WN 域表，字典映射使用 public.value_set/public.basedata_organization
-- 增量条件: 主源表 lake_modified_at >= ${QCTAG_INCREMENT_TIME}
-- 标志值域: 98175=是，98176=否
-- 流程: _main 捕获增量主键 -> _01_base 生成业务字段 -> _99_final 对齐目标列 -> 插入目标表
-- ============================================================
DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_oper_impl_d_main;

CREATE TABLE
    tmp.tmp_stom_qctag_oper_impl_d_main
(
    IMPL_TRT_ID VARCHAR(64),
    SOURCE_REGOPTID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO
    tmp.tmp_stom_qctag_oper_impl_d_main
(
    IMPL_TRT_ID,
    SOURCE_REGOPTID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT
    DISTINCT CAST(op.regoptid || '_IMPL' AS VARCHAR(64)) AS IMPL_TRT_ID,
    CAST(op.regoptid AS VARCHAR(64)) AS SOURCE_REGOPTID,
    CAST(COALESCE(scope_org.id, '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID
FROM
    ods_wn_sm.th_busi_operation_info op
LEFT JOIN
    ods_win60.outpatient_encounter oe
    ON (
        op.visitid = oe.enc_reg_seq_no
        OR op.visitid = CAST(oe.encounter_id AS VARCHAR)
    )
    AND oe.is_del = 0
LEFT JOIN
    ods_win60.inpatient_encounter ie
    ON op.inhospitalno = ie.inpat_enc_reg_seq_no
    AND ie.is_del = 0
LEFT JOIN
    public.basedata_organization scope_org
    ON COALESCE(NULLIF(op.beid, ''), NULLIF(op.hid, ''), CAST(oe.hospital_soid AS VARCHAR), CAST(ie.hospital_soid AS VARCHAR)) = scope_org.code
    AND scope_org.is_del = '0'
WHERE
    op.regoptid IS NOT NULL
    AND COALESCE(op.lake_del_flag, 0) = 0
    AND op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植)'
;

CREATE INDEX idx_stom_qctag_oper_impl_d_main_key ON tmp.tmp_stom_qctag_oper_impl_d_main (IMPL_TRT_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_oper_impl_d_01_base;

CREATE TABLE
    tmp.tmp_stom_qctag_oper_impl_d_01_base
(
    IMPL_TRT_ID varchar(64),
    OPER_EXEC_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    VISIT_AT TIMESTAMP,
    OPER_END_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DOCTOR_ID varchar(64),
    DOCTOR_NO varchar(64),
    DOCTOR_NAME varchar(128),
    TOOTH_POSITION_NO varchar(32),
    IMPL_PROD_NO varchar(64),
    IMPL_PROD_NAME varchar(64),
    IMPL_TRT_QTY numeric(9,2),
    IMPL_TRT_FLAG varchar(8),
    IMPL_PREP_LOSS_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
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

INSERT INTO
    tmp.tmp_stom_qctag_oper_impl_d_01_base
(
    IMPL_TRT_ID,
    OPER_EXEC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    VISIT_AT,
    OPER_END_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    TOOTH_POSITION_NO,
    IMPL_PROD_NO,
    IMPL_PROD_NAME,
    IMPL_TRT_QTY,
    IMPL_TRT_FLAG,
    IMPL_PREP_LOSS_FLAG,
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
    -- IMPL_TRT_ID: 种植诊疗明细ID
    CAST(op.regoptid || '_IMPL' AS VARCHAR(64)) AS IMPL_TRT_ID,
    -- OPER_EXEC_ID: 口腔诊疗操作标识ID
    CAST(op.regoptid AS VARCHAR(64)) AS OPER_EXEC_ID,
    -- ENCOUNTER_ID: 就诊标识注释与示例：关联INP_ENCOUNTER表
    CAST(COALESCE(CAST(oe.encounter_id AS VARCHAR), CAST(ie.encounter_id AS VARCHAR), NULLIF(op.visitid, ''), NULLIF(op.inhospitalno, ''), op.regoptid) AS VARCHAR(64)) AS ENCOUNTER_ID,
    -- ENCOUNTER_TYPE_CODE: 就诊类型代码术语或枚举：97746注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    CAST(COALESCE(
    CAST(oe.encounter_type_code AS VARCHAR(64)),
    CAST(ie.encounter_type_code AS VARCHAR(64)),
    CASE
        WHEN NULLIF(op.inhospitalno, '') IS NOT NULL THEN '145235'
        ELSE '138138'
    END
) AS VARCHAR(64)) AS ENCOUNTER_TYPE_CODE,
    -- ENCOUNTER_TYPE_NO: 就诊类型编码术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    CAST(CASE
    WHEN COALESCE(CAST(ie.encounter_type_code AS VARCHAR(64)), '') = '145235' OR NULLIF(op.inhospitalno, '') IS NOT NULL THEN '4'
    WHEN COALESCE(CAST(oe.encounter_type_code AS VARCHAR(64)), '') = '138139' THEN '2'
    ELSE '1'
END AS VARCHAR(64)) AS ENCOUNTER_TYPE_NO,
    -- ENCOUNTER_TYPE_NAME: 就诊类型名称
    CAST(CASE
    WHEN COALESCE(CAST(ie.encounter_type_code AS VARCHAR(64)), '') = '145235' OR NULLIF(op.inhospitalno, '') IS NOT NULL THEN '住院'
    WHEN COALESCE(CAST(oe.encounter_type_code AS VARCHAR(64)), '') = '138139' THEN '急诊'
    ELSE '门诊'
END AS VARCHAR(128)) AS ENCOUNTER_TYPE_NAME,
    -- PERSON_ID: 个人信息标识注释与示例：关联PERSON表
    CAST(COALESCE(CAST(p.person_id AS VARCHAR), NULLIF(op.patientid, ''), NULLIF(op.cid, '')) AS VARCHAR(64)) AS PERSON_ID,
    -- FULL_NAME: 姓名
    CAST(COALESCE(p.full_name, op.name) AS VARCHAR(128)) AS FULL_NAME,
    -- VISIT_AT: 就诊时间
    COALESCE(op.opertime, oe.visited_at, ie.admitted_at, op.lake_modified_at) AS VISIT_AT,
    -- OPER_END_AT: 操作结束时间
    COALESCE(CASE
    WHEN NULLIF(op.endtime, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN CAST(SUBSTRING(op.endtime FROM 1 FOR 19) AS TIMESTAMP)
    WHEN NULLIF(op.endtime, '') ~ '^[0-9]{8}$' THEN TO_DATE(op.endtime, 'YYYYMMDD')
    ELSE NULL
END, op.opertime, op.lake_modified_at) AS OPER_END_AT,
    -- DEPT_ID: 科室标识注释与示例：关联字典表科室DICT_DEPT
    CAST(COALESCE(NULLIF(op.deptid, ''), CAST(oe.visited_dept_id AS VARCHAR), CAST(ie.current_dept_id AS VARCHAR)) AS VARCHAR(64)) AS DEPT_ID,
    -- DEPT_NO: 科室编码注释与示例：关联字典表科室DICT_DEPT
    CAST(COALESCE(oe.visited_dept_no, ie.current_dept_no, NULLIF(op.deptid, '')) AS VARCHAR(32)) AS DEPT_NO,
    -- DEPT_NAME: 科室名称
    CAST(COALESCE(NULLIF(op.deptname, ''), oe.visited_dept_name, ie.current_dept_name) AS VARCHAR(64)) AS DEPT_NAME,
    -- DOCTOR_ID: 医生标识注释与示例：关联DICT_EMPLOYEE字典-员工代码
    CAST(COALESCE(NULLIF(op.operatorid, ''), CAST(oe.visited_doctor_id AS VARCHAR)) AS VARCHAR(64)) AS DOCTOR_ID,
    -- DOCTOR_NO: 医生工号注释与示例：关联DICT_EMPLOYEE字典-员工代码
    CAST(COALESCE(oe.visited_doctor_no, NULLIF(op.operatorid, '')) AS VARCHAR(64)) AS DOCTOR_NO,
    -- DOCTOR_NAME: 医生姓名
    CAST(COALESCE(NULLIF(op.operatorname, ''), oe.visited_doctor_name) AS VARCHAR(128)) AS DOCTOR_NAME,
    -- TOOTH_POSITION_NO: 牙位编号注释与示例：种植体牙位定位
    CAST(COALESCE(NULLIF(op.site, ''), NULLIF(op.side, ''), NULLIF(op.optbody, '')) AS VARCHAR(32)) AS TOOTH_POSITION_NO,
    -- IMPL_PROD_NO: 种植体编码
    CAST(NULLIF(op.designedoptcode, '') AS VARCHAR(64)) AS IMPL_PROD_NO,
    -- IMPL_PROD_NAME: 种植体名称
    CAST(NULLIF(op.designedoptname, '') AS VARCHAR(64)) AS IMPL_PROD_NAME,
    -- IMPL_TRT_QTY: 种植体数量注释与示例：默认为1
    CAST(1 AS NUMERIC(9,2)) AS IMPL_TRT_QTY,
    -- IMPL_TRT_FLAG: 口腔种植诊疗标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植)' THEN '98175' ELSE '98176' END AS IMPL_TRT_FLAG,
    -- IMPL_PREP_LOSS_FLAG: 修复前种植体脱落标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(修复前)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(脱落)' THEN '98175' ELSE '98176' END AS IMPL_PREP_LOSS_FLAG,
    -- CURRENT_STATUS: 当前记录状态术语或枚举：1:启用；2:停用
    CAST(CASE WHEN COALESCE(op.lake_del_flag, 0) = 1 THEN '2' ELSE '1' END AS VARCHAR(64)) AS CURRENT_STATUS,
    -- HOSP_SCOPE_SOID: 医疗机构SOID注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    CAST(COALESCE(scope_org.id, '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    -- HOSPITAL_SOID: 医院SOID注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    CAST(COALESCE(hos.id, scope_org.id, NULLIF(op.hid, ''), NULLIF(op.beid, ''), '1') AS VARCHAR(64)) AS HOSPITAL_SOID,
    -- SYS_SOID: 系统SOID
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID,
    -- IS_DEL: 逻辑删除
    CAST(COALESCE(op.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
    -- CREATED_AT: 创建日期时间
    COALESCE(op.opertime, op.lake_modified_at, CURRENT_TIMESTAMP) AS CREATED_AT,
    -- MODIFIED_AT: 最后修改日期时间
    CURRENT_TIMESTAMP AS MODIFIED_AT,
    -- SYS_DATA_SOURCE: 系统数据来源
    CAST('WIN60' AS VARCHAR(32)) AS SYS_DATA_SOURCE,
    -- IS_SYNC: 同步标志
    CAST('0' AS VARCHAR(8)) AS IS_SYNC,
    -- LOCAL_CREATED_AT: 本地创建时间
    COALESCE(op.opertime, op.lake_modified_at, CURRENT_TIMESTAMP) AS LOCAL_CREATED_AT,
    -- LOCAL_MODIFIED_AT: 本地修改时间
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
    -- SOURCE_TABLE_CREATED_AT: 源表更新时间
    CAST(TO_CHAR(op.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
    -- LOCAL_TABLE_CREATED_AT: 本地表创建时间
    CAST(TO_CHAR(COALESCE(op.opertime, op.lake_modified_at, CURRENT_TIMESTAMP), 'YYYY-MM-DD HH24:MI:SS') AS VARCHAR(64)) AS LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_stom_qctag_oper_impl_d_main m
INNER JOIN
    ods_wn_sm.th_busi_operation_info op
    ON op.regoptid = m.SOURCE_REGOPTID
LEFT JOIN
    ods_win60.outpatient_encounter oe
    ON (
        op.visitid = oe.enc_reg_seq_no
        OR op.visitid = CAST(oe.encounter_id AS VARCHAR)
    )
    AND oe.is_del = 0
LEFT JOIN
    ods_win60.inpatient_encounter ie
    ON op.inhospitalno = ie.inpat_enc_reg_seq_no
    AND ie.is_del = 0
LEFT JOIN
    ods_win60.person p
    ON (
        p.person_id = COALESCE(oe.person_id, ie.person_id)
        OR op.patientid = CAST(p.person_id AS VARCHAR)
        OR op.identityno = p.idcard_no
    )
    AND p.is_del = 0
LEFT JOIN
    ods_win60.diagnosis_encounter de
    ON de.encounter_id = oe.encounter_id
    AND de.hospital_soid = oe.hospital_soid
    AND de.is_del = 0
LEFT JOIN
    ods_win60.diagnosis_principal dp
    ON dp.diagnosis_encounter_id = de.diagnosis_encounter_id
    AND dp.hospital_soid = de.hospital_soid
    AND dp.is_del = 0
    AND dp.diagnosis_pri_sec_code = 98451
LEFT JOIN
    ods_win60.inp_patient_enc_diagnosis dx
    ON dx.encounter_id = ie.encounter_id
    AND dx.hospital_soid = ie.hospital_soid
    AND dx.is_del = 0
    AND dx.diagnosis_pri_sec_code = 98451
LEFT JOIN
    public.value_set gender_vs
    ON CAST(p.gender_code AS VARCHAR) = gender_vs.value_id
    AND gender_vs.is_del = '0'
LEFT JOIN
    public.basedata_organization hos
    ON COALESCE(NULLIF(op.hid, ''), NULLIF(op.beid, ''), CAST(oe.hospital_area_id AS VARCHAR), CAST(ie.source_hospital_area_id AS VARCHAR)) = hos.code
    AND hos.is_del = '0'
LEFT JOIN
    public.basedata_organization scope_org
    ON COALESCE(NULLIF(op.beid, ''), NULLIF(op.hid, ''), CAST(oe.hospital_soid AS VARCHAR), CAST(ie.hospital_soid AS VARCHAR)) = scope_org.code
    AND scope_org.is_del = '0'
;

CREATE INDEX idx_stom_qctag_oper_impl_d_01_base_key ON tmp.tmp_stom_qctag_oper_impl_d_01_base (IMPL_TRT_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_oper_impl_d_99_final;

CREATE TABLE
    tmp.tmp_stom_qctag_oper_impl_d_99_final
(
    IMPL_TRT_ID varchar(64),
    OPER_EXEC_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    VISIT_AT TIMESTAMP,
    OPER_END_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DOCTOR_ID varchar(64),
    DOCTOR_NO varchar(64),
    DOCTOR_NAME varchar(128),
    TOOTH_POSITION_NO varchar(32),
    IMPL_PROD_NO varchar(64),
    IMPL_PROD_NAME varchar(64),
    IMPL_TRT_QTY numeric(9,2),
    IMPL_TRT_FLAG varchar(8),
    IMPL_PREP_LOSS_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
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

INSERT INTO
    tmp.tmp_stom_qctag_oper_impl_d_99_final
(
    IMPL_TRT_ID,
    OPER_EXEC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    VISIT_AT,
    OPER_END_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    TOOTH_POSITION_NO,
    IMPL_PROD_NO,
    IMPL_PROD_NAME,
    IMPL_TRT_QTY,
    IMPL_TRT_FLAG,
    IMPL_PREP_LOSS_FLAG,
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
    b.IMPL_TRT_ID,
    b.OPER_EXEC_ID,
    b.ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME,
    b.PERSON_ID,
    b.FULL_NAME,
    b.VISIT_AT,
    b.OPER_END_AT,
    b.DEPT_ID,
    b.DEPT_NO,
    b.DEPT_NAME,
    b.DOCTOR_ID,
    b.DOCTOR_NO,
    b.DOCTOR_NAME,
    b.TOOTH_POSITION_NO,
    b.IMPL_PROD_NO,
    b.IMPL_PROD_NAME,
    b.IMPL_TRT_QTY,
    b.IMPL_TRT_FLAG,
    b.IMPL_PREP_LOSS_FLAG,
    b.CURRENT_STATUS,
    b.HOSP_SCOPE_SOID,
    b.HOSPITAL_SOID,
    b.SYS_SOID,
    b.IS_DEL,
    b.CREATED_AT,
    b.MODIFIED_AT,
    b.SYS_DATA_SOURCE,
    b.IS_SYNC,
    b.LOCAL_CREATED_AT,
    b.LOCAL_MODIFIED_AT,
    b.SOURCE_TABLE_CREATED_AT,
    b.LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_stom_qctag_oper_impl_d_01_base b
;

CREATE INDEX idx_stom_qctag_oper_impl_d_99_final_key ON tmp.tmp_stom_qctag_oper_impl_d_99_final (IMPL_TRT_ID, SYS_SOID, HOSP_SCOPE_SOID);

INSERT INTO
    public.STOM_QCTAG_OPER_IMPL_D
(
    IMPL_TRT_ID,
    OPER_EXEC_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    FULL_NAME,
    VISIT_AT,
    OPER_END_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    TOOTH_POSITION_NO,
    IMPL_PROD_NO,
    IMPL_PROD_NAME,
    IMPL_TRT_QTY,
    IMPL_TRT_FLAG,
    IMPL_PREP_LOSS_FLAG,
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
    f.IMPL_TRT_ID,
    f.OPER_EXEC_ID,
    f.ENCOUNTER_ID,
    f.ENCOUNTER_TYPE_CODE,
    f.ENCOUNTER_TYPE_NO,
    f.ENCOUNTER_TYPE_NAME,
    f.PERSON_ID,
    f.FULL_NAME,
    f.VISIT_AT,
    f.OPER_END_AT,
    f.DEPT_ID,
    f.DEPT_NO,
    f.DEPT_NAME,
    f.DOCTOR_ID,
    f.DOCTOR_NO,
    f.DOCTOR_NAME,
    f.TOOTH_POSITION_NO,
    f.IMPL_PROD_NO,
    f.IMPL_PROD_NAME,
    f.IMPL_TRT_QTY,
    f.IMPL_TRT_FLAG,
    f.IMPL_PREP_LOSS_FLAG,
    f.CURRENT_STATUS,
    f.HOSP_SCOPE_SOID,
    f.HOSPITAL_SOID,
    f.SYS_SOID,
    f.IS_DEL,
    f.CREATED_AT,
    f.MODIFIED_AT,
    f.SYS_DATA_SOURCE,
    f.IS_SYNC,
    f.LOCAL_CREATED_AT,
    f.LOCAL_MODIFIED_AT,
    f.SOURCE_TABLE_CREATED_AT,
    f.LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_stom_qctag_oper_impl_d_99_final f
;

