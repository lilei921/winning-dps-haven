-- ============================================================
-- STOM_QCTAG_OPER_REC 口腔专业 HDW 抽取脚本
-- 目标表: public.STOM_QCTAG_OPER_REC
-- 源表: 仅使用已验证 ODS 60/WN 域表，字典映射使用 public.value_set/public.basedata_organization
-- 增量条件: 主源表 lake_modified_at >= ${QCTAG_INCREMENT_TIME}
-- 标志值域: 98175=是，98176=否
-- 流程: _main 捕获增量主键 -> _01_base 生成业务字段 -> _99_final 对齐目标列 -> 插入目标表
-- ============================================================
DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_oper_rec_main;

CREATE TABLE
    tmp.tmp_stom_qctag_oper_rec_main
(
    OPER_EXEC_ID VARCHAR(64),
    SOURCE_REGOPTID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO
    tmp.tmp_stom_qctag_oper_rec_main
(
    OPER_EXEC_ID,
    SOURCE_REGOPTID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT
    DISTINCT CAST(op.regoptid AS VARCHAR(64)) AS OPER_EXEC_ID,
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
    AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(口腔|牙|根管|种植|义齿|洁治|正畸|矫治|拔牙|拔除|充填|补牙|牙周)'
;

CREATE INDEX idx_stom_qctag_oper_rec_main_key ON tmp.tmp_stom_qctag_oper_rec_main (OPER_EXEC_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_oper_rec_01_base;

CREATE TABLE
    tmp.tmp_stom_qctag_oper_rec_01_base
(
    OPER_EXEC_ID varchar(64),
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
    VISIT_AT TIMESTAMP,
    OPER_END_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DOCTOR_ID varchar(64),
    DOCTOR_NO varchar(64),
    DOCTOR_NAME varchar(128),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    CHILD_ADOLESCENT_FLAG varchar(8),
    STOM_TRT_CODE varchar(64),
    STOM_TRT_NO varchar(64),
    STOM_TRT_NAME varchar(128),
    ENDO_TRT_FLAG varchar(8),
    RCF_TRT_FLAG varchar(8),
    RCF_PAIN_1W_FLAG varchar(8),
    RESTOR_FILL_FLAG varchar(8),
    FILL_LOSS_1Y_FLAG varchar(8),
    RUBBER_DAM_FLAG varchar(8),
    SUPRA_SCALE_FLAG varchar(8),
    SCALE_BLEED_2H_FLAG varchar(8),
    PERIO_SCALE_FLAG varchar(8),
    PERIO_ABSCESS_FLAG varchar(8),
    TOOTH_EXT_FLAG varchar(8),
    EXT_BLEED_2H_FLAG varchar(8),
    EXT_INFECT_FLAG varchar(8),
    EXT_WRONG_TOOTH_FLAG varchar(8),
    PROSTH_REPAIR_FLAG varchar(8),
    PROSTH_REWORK_FLAG varchar(8),
    FIX_PROSTH_FLAG varchar(8),
    FPD_LOSS_1Y_FLAG varchar(8),
    REM_PROSTH_FLAG varchar(8),
    RPD_DAM_1Y_FLAG varchar(8),
    IMPL_TRT_FLAG varchar(8),
    IMPL_PLACE_FLAG varchar(8),
    IMPL_PROSTH_FLAG varchar(8),
    IMPL_POST_BLEED_FLAG varchar(8),
    IMPL_POST_INFECT_FLAG varchar(8),
    PERI_IMPLANTITIS_FLAG varchar(8),
    ORTHO_TRT_FLAG varchar(8),
    ORTHO_DEMINERAL_1Y_FLAG varchar(8),
    ORTHO_GINGIV_1Y_FLAG varchar(8),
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
    tmp.tmp_stom_qctag_oper_rec_01_base
(
    OPER_EXEC_ID,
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
    VISIT_AT,
    OPER_END_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    CHILD_ADOLESCENT_FLAG,
    STOM_TRT_CODE,
    STOM_TRT_NO,
    STOM_TRT_NAME,
    ENDO_TRT_FLAG,
    RCF_TRT_FLAG,
    RCF_PAIN_1W_FLAG,
    RESTOR_FILL_FLAG,
    FILL_LOSS_1Y_FLAG,
    RUBBER_DAM_FLAG,
    SUPRA_SCALE_FLAG,
    SCALE_BLEED_2H_FLAG,
    PERIO_SCALE_FLAG,
    PERIO_ABSCESS_FLAG,
    TOOTH_EXT_FLAG,
    EXT_BLEED_2H_FLAG,
    EXT_INFECT_FLAG,
    EXT_WRONG_TOOTH_FLAG,
    PROSTH_REPAIR_FLAG,
    PROSTH_REWORK_FLAG,
    FIX_PROSTH_FLAG,
    FPD_LOSS_1Y_FLAG,
    REM_PROSTH_FLAG,
    RPD_DAM_1Y_FLAG,
    IMPL_TRT_FLAG,
    IMPL_PLACE_FLAG,
    IMPL_PROSTH_FLAG,
    IMPL_POST_BLEED_FLAG,
    IMPL_POST_INFECT_FLAG,
    PERI_IMPLANTITIS_FLAG,
    ORTHO_TRT_FLAG,
    ORTHO_DEMINERAL_1Y_FLAG,
    ORTHO_GINGIV_1Y_FLAG,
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
    -- BIRTH_DATE: 出生日期
    COALESCE(
    p.birth_date,
    CASE
        WHEN NULLIF(op.birthday, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN CAST(SUBSTRING(op.birthday FROM 1 FOR 10) AS DATE)
        WHEN NULLIF(op.birthday, '') ~ '^[0-9]{8}$' THEN TO_DATE(op.birthday, 'YYYYMMDD')
        ELSE NULL
    END
) AS BIRTH_DATE,
    -- GENDER_CODE: 性别代码术语或枚举：12535注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别
    CAST(COALESCE(
    CAST(p.gender_code AS VARCHAR(64)),
    CASE
        WHEN op.sex IN ('男', '男性', 'M', '1') THEN '50602'
        WHEN op.sex IN ('女', '女性', 'F', '2') THEN '50603'
        WHEN NULLIF(op.sex, '') IS NOT NULL THEN CAST(op.sex AS VARCHAR(64))
        ELSE '50601'
    END
) AS VARCHAR(64)) AS GENDER_CODE,
    -- GENDER_NO: 性别编码
    CAST(COALESCE(
    gender_vs.value_no,
    CASE
        WHEN op.sex IN ('男', '男性', 'M', '1') THEN '1'
        WHEN op.sex IN ('女', '女性', 'F', '2') THEN '2'
        ELSE '0'
    END
) AS VARCHAR(64)) AS GENDER_NO,
    -- GENDER_NAME: 性别名称
    CAST(COALESCE(
    gender_vs.value_desc,
    CASE
        WHEN op.sex IN ('男', '男性', 'M', '1') THEN '男性'
        WHEN op.sex IN ('女', '女性', 'F', '2') THEN '女性'
        WHEN NULLIF(op.sex, '') IS NOT NULL THEN op.sex
        ELSE '未知的性别'
    END
) AS VARCHAR(128)) AS GENDER_NAME,
    -- RECORD_AT: 记录时间
    COALESCE(CASE
    WHEN NULLIF(op.createtime, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN CAST(SUBSTRING(op.createtime FROM 1 FOR 19) AS TIMESTAMP)
    WHEN NULLIF(op.createtime, '') ~ '^[0-9]{8}$' THEN TO_DATE(op.createtime, 'YYYYMMDD')
    ELSE NULL
END, op.opertime, op.lake_modified_at) AS RECORD_AT,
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
    -- PRIMARY_DIAG_NO: 主诊断编码注释与示例：ICD-10编码
    CAST(COALESCE(NULLIF(op.diagnosiscode, ''), dp.diagnosis_no, dx.diagnosis_no) AS VARCHAR(64)) AS PRIMARY_DIAG_NO,
    -- PRIMARY_DIAG_NAME: 主诊断名称注释与示例：ICD-10诊断名称
    CAST(COALESCE(NULLIF(op.diagnosisname, ''), dp.diagnosis_desc, dx.diagnosis_desc) AS VARCHAR(128)) AS PRIMARY_DIAG_NAME,
    -- CHILD_ADOLESCENT_FLAG: 儿童青少年标志术语或枚举：98175:是,98176:否
    CASE WHEN COALESCE(
    p.birth_date,
    CASE
        WHEN NULLIF(op.birthday, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN CAST(SUBSTRING(op.birthday FROM 1 FOR 10) AS DATE)
        WHEN NULLIF(op.birthday, '') ~ '^[0-9]{8}$' THEN TO_DATE(op.birthday, 'YYYYMMDD')
        ELSE NULL
    END
) IS NOT NULL AND COALESCE(
    p.birth_date,
    CASE
        WHEN NULLIF(op.birthday, '') ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}' THEN CAST(SUBSTRING(op.birthday FROM 1 FOR 10) AS DATE)
        WHEN NULLIF(op.birthday, '') ~ '^[0-9]{8}$' THEN TO_DATE(op.birthday, 'YYYYMMDD')
        ELSE NULL
    END
) > CURRENT_DATE - INTERVAL '18 years' THEN '98175' ELSE '98176' END AS CHILD_ADOLESCENT_FLAG,
    -- STOM_TRT_CODE: 口腔治疗技术代码术语或枚举：399789042注释与示例：399789057:患牙拔除术,399789212:根管治疗术,399789113:牙体充填术,399789688:龈上洁治术,399789690:龈下刮治术,399789348:义齿修复术,399789726:种植覆盖义齿,399789727:种植固定义齿,399789729:种植修复术
    CAST(NULLIF(op.designedoptcode, '') AS VARCHAR(64)) AS STOM_TRT_CODE,
    -- STOM_TRT_NO: 口腔治疗技术编码
    CAST(NULLIF(op.designedoptcode, '') AS VARCHAR(64)) AS STOM_TRT_NO,
    -- STOM_TRT_NAME: 口腔治疗技术名称
    CAST(NULLIF(op.designedoptname, '') AS VARCHAR(128)) AS STOM_TRT_NAME,
    -- ENDO_TRT_FLAG: 根管治疗标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(根管)' THEN '98175' ELSE '98176' END AS ENDO_TRT_FLAG,
    -- RCF_TRT_FLAG: 根管充填标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(根管充填|根充)' THEN '98175' ELSE '98176' END AS RCF_TRT_FLAG,
    -- RCF_PAIN_1W_FLAG: 根管充填后1周疼痛标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(根管充填|根充)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(疼痛)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(1周|一周)' THEN '98175' ELSE '98176' END AS RCF_PAIN_1W_FLAG,
    -- RESTOR_FILL_FLAG: 牙体充填标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(牙体充填|充填|补牙)' THEN '98175' ELSE '98176' END AS RESTOR_FILL_FLAG,
    -- FILL_LOSS_1Y_FLAG: 充填物1年内脱落标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(充填|补牙)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(脱落|丢失)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(1年|一年)' THEN '98175' ELSE '98176' END AS FILL_LOSS_1Y_FLAG,
    -- RUBBER_DAM_FLAG: 橡皮障隔离术标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(橡皮障)' THEN '98175' ELSE '98176' END AS RUBBER_DAM_FLAG,
    -- SUPRA_SCALE_FLAG: 龈上洁治术标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(龈上洁治|洁治)' THEN '98175' ELSE '98176' END AS SUPRA_SCALE_FLAG,
    -- SCALE_BLEED_2H_FLAG: 龈上洁治后2小时出血标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(龈上洁治|洁治)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(出血)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(2小时|两小时)' THEN '98175' ELSE '98176' END AS SCALE_BLEED_2H_FLAG,
    -- PERIO_SCALE_FLAG: 牙周刮治标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(牙周刮治|龈下刮治|根面平整)' THEN '98175' ELSE '98176' END AS PERIO_SCALE_FLAG,
    -- PERIO_ABSCESS_FLAG: 牙周刮治后牙周脓肿标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(牙周)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(脓肿)' THEN '98175' ELSE '98176' END AS PERIO_ABSCESS_FLAG,
    -- TOOTH_EXT_FLAG: 患牙拔除标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(拔牙|拔除)' THEN '98175' ELSE '98176' END AS TOOTH_EXT_FLAG,
    -- EXT_BLEED_2H_FLAG: 拔牙后2小时出血标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(拔牙|拔除)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(出血)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(2小时|两小时)' THEN '98175' ELSE '98176' END AS EXT_BLEED_2H_FLAG,
    -- EXT_INFECT_FLAG: 拔牙后感染标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(拔牙|拔除)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(感染)' THEN '98175' ELSE '98176' END AS EXT_INFECT_FLAG,
    -- EXT_WRONG_TOOTH_FLAG: 拔牙错误标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(拔牙|拔除)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(错误|错牙|误拔)' THEN '98175' ELSE '98176' END AS EXT_WRONG_TOOTH_FLAG,
    -- PROSTH_REPAIR_FLAG: 义齿修复标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(义齿修复|修复体|义齿)' THEN '98175' ELSE '98176' END AS PROSTH_REPAIR_FLAG,
    -- PROSTH_REWORK_FLAG: 修复体返工标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(修复|义齿)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(返工|重做|重修)' THEN '98175' ELSE '98176' END AS PROSTH_REWORK_FLAG,
    -- FIX_PROSTH_FLAG: 固定义齿修复标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(固定义齿|固定修复)' THEN '98175' ELSE '98176' END AS FIX_PROSTH_FLAG,
    -- FPD_LOSS_1Y_FLAG: 固定义齿1年内脱落标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(固定义齿|固定修复)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(脱落)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(1年|一年)' THEN '98175' ELSE '98176' END AS FPD_LOSS_1Y_FLAG,
    -- REM_PROSTH_FLAG: 活动义齿修复标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(活动义齿|活动修复)' THEN '98175' ELSE '98176' END AS REM_PROSTH_FLAG,
    -- RPD_DAM_1Y_FLAG: 活动义齿1年内损坏标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(活动义齿|活动修复)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(损坏|折裂|破损)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(1年|一年)' THEN '98175' ELSE '98176' END AS RPD_DAM_1Y_FLAG,
    -- IMPL_TRT_FLAG: 口腔种植诊疗标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植)' THEN '98175' ELSE '98176' END AS IMPL_TRT_FLAG,
    -- IMPL_PLACE_FLAG: 口腔种植体植入标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植体植入|植入|种植术)' THEN '98175' ELSE '98176' END AS IMPL_PLACE_FLAG,
    -- IMPL_PROSTH_FLAG: 种植修复标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植修复)' THEN '98175' ELSE '98176' END AS IMPL_PROSTH_FLAG,
    -- IMPL_POST_BLEED_FLAG: 种植术后手术部位出血标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(出血)' THEN '98175' ELSE '98176' END AS IMPL_POST_BLEED_FLAG,
    -- IMPL_POST_INFECT_FLAG: 种植术后手术部位感染标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(感染)' THEN '98175' ELSE '98176' END AS IMPL_POST_INFECT_FLAG,
    -- PERI_IMPLANTITIS_FLAG: 种植体周围炎标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(种植体周围炎|种植周围炎)' THEN '98175' ELSE '98176' END AS PERI_IMPLANTITIS_FLAG,
    -- ORTHO_TRT_FLAG: 口腔正畸治疗标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(正畸|矫治)' THEN '98175' ELSE '98176' END AS ORTHO_TRT_FLAG,
    -- ORTHO_DEMINERAL_1Y_FLAG: 正畸1年内牙齿脱矿标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(正畸|矫治)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(脱矿)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(1年|一年)' THEN '98175' ELSE '98176' END AS ORTHO_DEMINERAL_1Y_FLAG,
    -- ORTHO_GINGIV_1Y_FLAG: 正畸1年内牙龈炎标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(正畸|矫治)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(牙龈炎)' AND (COALESCE(op.designedoptname, '') || ' ' || COALESCE(op.designedoptcode, '') || ' ' || COALESCE(op.diagnosisname, '') || ' ' || COALESCE(op.diagnosiscode, '') || ' ' || COALESCE(op.optbody, '') || ' ' || COALESCE(op.site, '') || ' ' || COALESCE(op.side, '') || ' ' || COALESCE(op.remark, '') || ' ' || COALESCE(op.reasons, '') || ' ' || COALESCE(op.memo, '') || ' ' || COALESCE(op.mainsuit, '') || ' ' || COALESCE(op.pasthistory, '') || ' ' || COALESCE(op.presenthistory, '') || ' ' || COALESCE(op.specialequip, '')) ~ '(1年|一年)' THEN '98175' ELSE '98176' END AS ORTHO_GINGIV_1Y_FLAG,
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
    tmp.tmp_stom_qctag_oper_rec_main m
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

CREATE INDEX idx_stom_qctag_oper_rec_01_base_key ON tmp.tmp_stom_qctag_oper_rec_01_base (OPER_EXEC_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_oper_rec_99_final;

CREATE TABLE
    tmp.tmp_stom_qctag_oper_rec_99_final
(
    OPER_EXEC_ID varchar(64),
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
    VISIT_AT TIMESTAMP,
    OPER_END_AT TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DOCTOR_ID varchar(64),
    DOCTOR_NO varchar(64),
    DOCTOR_NAME varchar(128),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    CHILD_ADOLESCENT_FLAG varchar(8),
    STOM_TRT_CODE varchar(64),
    STOM_TRT_NO varchar(64),
    STOM_TRT_NAME varchar(128),
    ENDO_TRT_FLAG varchar(8),
    RCF_TRT_FLAG varchar(8),
    RCF_PAIN_1W_FLAG varchar(8),
    RESTOR_FILL_FLAG varchar(8),
    FILL_LOSS_1Y_FLAG varchar(8),
    RUBBER_DAM_FLAG varchar(8),
    SUPRA_SCALE_FLAG varchar(8),
    SCALE_BLEED_2H_FLAG varchar(8),
    PERIO_SCALE_FLAG varchar(8),
    PERIO_ABSCESS_FLAG varchar(8),
    TOOTH_EXT_FLAG varchar(8),
    EXT_BLEED_2H_FLAG varchar(8),
    EXT_INFECT_FLAG varchar(8),
    EXT_WRONG_TOOTH_FLAG varchar(8),
    PROSTH_REPAIR_FLAG varchar(8),
    PROSTH_REWORK_FLAG varchar(8),
    FIX_PROSTH_FLAG varchar(8),
    FPD_LOSS_1Y_FLAG varchar(8),
    REM_PROSTH_FLAG varchar(8),
    RPD_DAM_1Y_FLAG varchar(8),
    IMPL_TRT_FLAG varchar(8),
    IMPL_PLACE_FLAG varchar(8),
    IMPL_PROSTH_FLAG varchar(8),
    IMPL_POST_BLEED_FLAG varchar(8),
    IMPL_POST_INFECT_FLAG varchar(8),
    PERI_IMPLANTITIS_FLAG varchar(8),
    ORTHO_TRT_FLAG varchar(8),
    ORTHO_DEMINERAL_1Y_FLAG varchar(8),
    ORTHO_GINGIV_1Y_FLAG varchar(8),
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
    tmp.tmp_stom_qctag_oper_rec_99_final
(
    OPER_EXEC_ID,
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
    VISIT_AT,
    OPER_END_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    CHILD_ADOLESCENT_FLAG,
    STOM_TRT_CODE,
    STOM_TRT_NO,
    STOM_TRT_NAME,
    ENDO_TRT_FLAG,
    RCF_TRT_FLAG,
    RCF_PAIN_1W_FLAG,
    RESTOR_FILL_FLAG,
    FILL_LOSS_1Y_FLAG,
    RUBBER_DAM_FLAG,
    SUPRA_SCALE_FLAG,
    SCALE_BLEED_2H_FLAG,
    PERIO_SCALE_FLAG,
    PERIO_ABSCESS_FLAG,
    TOOTH_EXT_FLAG,
    EXT_BLEED_2H_FLAG,
    EXT_INFECT_FLAG,
    EXT_WRONG_TOOTH_FLAG,
    PROSTH_REPAIR_FLAG,
    PROSTH_REWORK_FLAG,
    FIX_PROSTH_FLAG,
    FPD_LOSS_1Y_FLAG,
    REM_PROSTH_FLAG,
    RPD_DAM_1Y_FLAG,
    IMPL_TRT_FLAG,
    IMPL_PLACE_FLAG,
    IMPL_PROSTH_FLAG,
    IMPL_POST_BLEED_FLAG,
    IMPL_POST_INFECT_FLAG,
    PERI_IMPLANTITIS_FLAG,
    ORTHO_TRT_FLAG,
    ORTHO_DEMINERAL_1Y_FLAG,
    ORTHO_GINGIV_1Y_FLAG,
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
    b.OPER_EXEC_ID,
    b.ENCOUNTER_ID,
    b.ENCOUNTER_TYPE_CODE,
    b.ENCOUNTER_TYPE_NO,
    b.ENCOUNTER_TYPE_NAME,
    b.PERSON_ID,
    b.FULL_NAME,
    b.BIRTH_DATE,
    b.GENDER_CODE,
    b.GENDER_NO,
    b.GENDER_NAME,
    b.RECORD_AT,
    b.VISIT_AT,
    b.OPER_END_AT,
    b.DEPT_ID,
    b.DEPT_NO,
    b.DEPT_NAME,
    b.DOCTOR_ID,
    b.DOCTOR_NO,
    b.DOCTOR_NAME,
    b.PRIMARY_DIAG_NO,
    b.PRIMARY_DIAG_NAME,
    b.CHILD_ADOLESCENT_FLAG,
    b.STOM_TRT_CODE,
    b.STOM_TRT_NO,
    b.STOM_TRT_NAME,
    b.ENDO_TRT_FLAG,
    b.RCF_TRT_FLAG,
    b.RCF_PAIN_1W_FLAG,
    b.RESTOR_FILL_FLAG,
    b.FILL_LOSS_1Y_FLAG,
    b.RUBBER_DAM_FLAG,
    b.SUPRA_SCALE_FLAG,
    b.SCALE_BLEED_2H_FLAG,
    b.PERIO_SCALE_FLAG,
    b.PERIO_ABSCESS_FLAG,
    b.TOOTH_EXT_FLAG,
    b.EXT_BLEED_2H_FLAG,
    b.EXT_INFECT_FLAG,
    b.EXT_WRONG_TOOTH_FLAG,
    b.PROSTH_REPAIR_FLAG,
    b.PROSTH_REWORK_FLAG,
    b.FIX_PROSTH_FLAG,
    b.FPD_LOSS_1Y_FLAG,
    b.REM_PROSTH_FLAG,
    b.RPD_DAM_1Y_FLAG,
    b.IMPL_TRT_FLAG,
    b.IMPL_PLACE_FLAG,
    b.IMPL_PROSTH_FLAG,
    b.IMPL_POST_BLEED_FLAG,
    b.IMPL_POST_INFECT_FLAG,
    b.PERI_IMPLANTITIS_FLAG,
    b.ORTHO_TRT_FLAG,
    b.ORTHO_DEMINERAL_1Y_FLAG,
    b.ORTHO_GINGIV_1Y_FLAG,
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
    tmp.tmp_stom_qctag_oper_rec_01_base b
;

CREATE INDEX idx_stom_qctag_oper_rec_99_final_key ON tmp.tmp_stom_qctag_oper_rec_99_final (OPER_EXEC_ID, SYS_SOID, HOSP_SCOPE_SOID);

INSERT INTO
    public.STOM_QCTAG_OPER_REC
(
    OPER_EXEC_ID,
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
    VISIT_AT,
    OPER_END_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    CHILD_ADOLESCENT_FLAG,
    STOM_TRT_CODE,
    STOM_TRT_NO,
    STOM_TRT_NAME,
    ENDO_TRT_FLAG,
    RCF_TRT_FLAG,
    RCF_PAIN_1W_FLAG,
    RESTOR_FILL_FLAG,
    FILL_LOSS_1Y_FLAG,
    RUBBER_DAM_FLAG,
    SUPRA_SCALE_FLAG,
    SCALE_BLEED_2H_FLAG,
    PERIO_SCALE_FLAG,
    PERIO_ABSCESS_FLAG,
    TOOTH_EXT_FLAG,
    EXT_BLEED_2H_FLAG,
    EXT_INFECT_FLAG,
    EXT_WRONG_TOOTH_FLAG,
    PROSTH_REPAIR_FLAG,
    PROSTH_REWORK_FLAG,
    FIX_PROSTH_FLAG,
    FPD_LOSS_1Y_FLAG,
    REM_PROSTH_FLAG,
    RPD_DAM_1Y_FLAG,
    IMPL_TRT_FLAG,
    IMPL_PLACE_FLAG,
    IMPL_PROSTH_FLAG,
    IMPL_POST_BLEED_FLAG,
    IMPL_POST_INFECT_FLAG,
    PERI_IMPLANTITIS_FLAG,
    ORTHO_TRT_FLAG,
    ORTHO_DEMINERAL_1Y_FLAG,
    ORTHO_GINGIV_1Y_FLAG,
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
    f.OPER_EXEC_ID,
    f.ENCOUNTER_ID,
    f.ENCOUNTER_TYPE_CODE,
    f.ENCOUNTER_TYPE_NO,
    f.ENCOUNTER_TYPE_NAME,
    f.PERSON_ID,
    f.FULL_NAME,
    f.BIRTH_DATE,
    f.GENDER_CODE,
    f.GENDER_NO,
    f.GENDER_NAME,
    f.RECORD_AT,
    f.VISIT_AT,
    f.OPER_END_AT,
    f.DEPT_ID,
    f.DEPT_NO,
    f.DEPT_NAME,
    f.DOCTOR_ID,
    f.DOCTOR_NO,
    f.DOCTOR_NAME,
    f.PRIMARY_DIAG_NO,
    f.PRIMARY_DIAG_NAME,
    f.CHILD_ADOLESCENT_FLAG,
    f.STOM_TRT_CODE,
    f.STOM_TRT_NO,
    f.STOM_TRT_NAME,
    f.ENDO_TRT_FLAG,
    f.RCF_TRT_FLAG,
    f.RCF_PAIN_1W_FLAG,
    f.RESTOR_FILL_FLAG,
    f.FILL_LOSS_1Y_FLAG,
    f.RUBBER_DAM_FLAG,
    f.SUPRA_SCALE_FLAG,
    f.SCALE_BLEED_2H_FLAG,
    f.PERIO_SCALE_FLAG,
    f.PERIO_ABSCESS_FLAG,
    f.TOOTH_EXT_FLAG,
    f.EXT_BLEED_2H_FLAG,
    f.EXT_INFECT_FLAG,
    f.EXT_WRONG_TOOTH_FLAG,
    f.PROSTH_REPAIR_FLAG,
    f.PROSTH_REWORK_FLAG,
    f.FIX_PROSTH_FLAG,
    f.FPD_LOSS_1Y_FLAG,
    f.REM_PROSTH_FLAG,
    f.RPD_DAM_1Y_FLAG,
    f.IMPL_TRT_FLAG,
    f.IMPL_PLACE_FLAG,
    f.IMPL_PROSTH_FLAG,
    f.IMPL_POST_BLEED_FLAG,
    f.IMPL_POST_INFECT_FLAG,
    f.PERI_IMPLANTITIS_FLAG,
    f.ORTHO_TRT_FLAG,
    f.ORTHO_DEMINERAL_1Y_FLAG,
    f.ORTHO_GINGIV_1Y_FLAG,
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
    tmp.tmp_stom_qctag_oper_rec_99_final f
;

