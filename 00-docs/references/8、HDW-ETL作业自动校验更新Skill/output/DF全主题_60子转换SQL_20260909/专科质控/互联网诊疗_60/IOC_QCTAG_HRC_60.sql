-- ============================================================
-- IOC_QCTAG_HRC 互联网诊疗 HDW 抽取脚本
-- 目标表: public.IOC_QCTAG_HRC
-- 源库: HDW source schema，命中路由清单按 ods_win60/ods_blsj
-- 目标库: public
-- 规则: 人员配置统计为每日快照，职工和科室来自 employee_info、organization_x_employee、organization。
-- ============================================================
CREATE SCHEMA IF NOT EXISTS tmp;

DROP TABLE IF EXISTS tmp.tmp_ioc_qctag_hrc_main;

CREATE TABLE tmp.tmp_ioc_qctag_hrc_main
(
    REPORT_DETAIL_ID VARCHAR(64),
    STAT_DATE_AT VARCHAR(8),
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(128),
    EMPL_TYPE_CODE VARCHAR(64),
    source_hospital_soid VARCHAR(64),
    employee_active_flag VARCHAR(1),
    SYS_SOID VARCHAR(64),
    SOURCE_TABLE_CREATED_AT VARCHAR(64)
);

INSERT INTO tmp.tmp_ioc_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    source_hospital_soid,
    employee_active_flag,
    SYS_SOID,
    SOURCE_TABLE_CREATED_AT
)
SELECT DISTINCT
    CAST(A.employee_id AS VARCHAR) || '_' || CAST(DEPT.org_id AS VARCHAR) || '_' || TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS STAT_DATE_AT,
    CAST(DEPT.org_id AS VARCHAR) AS DEPT_ID,
    CAST(DEPT.org_no AS VARCHAR) AS DEPT_NO,
    CAST(DEPT.org_name AS VARCHAR) AS DEPT_NAME,
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    CAST(A.employee_no AS VARCHAR) AS EMPLOYEE_NO,
    CAST(A.employee_name AS VARCHAR) AS EMPLOYEE_NAME,
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_CODE,
    CAST(A.hospital_soid AS VARCHAR) AS source_hospital_soid,
    CASE WHEN COALESCE(A.is_del, 0) = 0 AND COALESCE(A.lake_del_flag, 0) = 0 THEN '1' ELSE '0' END AS employee_active_flag,
    CAST('WIN60' AS VARCHAR) AS SYS_SOID,
    TO_CHAR(A.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
    ON OXE.employee_id = A.employee_id
    AND OXE.hospital_soid = A.hospital_soid
    AND COALESCE(OXE.is_del, 0) = 0
INNER JOIN ods_win60.organization DEPT
    ON DEPT.org_id = OXE.org_id
    AND DEPT.hospital_soid = A.hospital_soid
    AND CAST(DEPT.org_status AS VARCHAR) = '98360'
    AND DEPT.org_name LIKE '%互联网%'
    AND COALESCE(DEPT.is_del, 0) = 0
WHERE
    COALESCE(A.is_del, 0) = 0
    AND COALESCE(A.lake_del_flag, 0) = 0;

DROP TABLE IF EXISTS tmp.tmp_ioc_qctag_hrc_final;

CREATE TABLE tmp.tmp_ioc_qctag_hrc_final
(
    REPORT_DETAIL_ID VARCHAR(64),
    STAT_DATE_AT VARCHAR(8),
    STAT_TYPE_NO VARCHAR(64),
    STAT_TYPE_NAME VARCHAR(64),
    STAT_SOURCE_NO VARCHAR(64),
    STAT_SOURCE_NAME VARCHAR(64),
    STAT_DAT_VER TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    EMPLOYEE_ID VARCHAR(64),
    EMPLOYEE_NO VARCHAR(64),
    EMPLOYEE_NAME VARCHAR(128),
    EMPL_TYPE_CODE VARCHAR(64),
    EMPL_TYPE_NO VARCHAR(64),
    EMPL_TYPE_NAME VARCHAR(128),
    IOC_ELIGIBLE_DOC_FLAG VARCHAR(8),
    IOC_REG_DOC_FLAG VARCHAR(8),
    IOC_CONSULT_DOC_FLAG VARCHAR(8),
    IOC_NURSE_FLAG VARCHAR(8),
    CERT_VALID_FLAG VARCHAR(8),
    CLINIC_DAYS NUMERIC(9,2),
    ON_DUTY_FLAG VARCHAR(8),
    FIXED_DUTY_FLAG VARCHAR(8),
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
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

INSERT INTO tmp.tmp_ioc_qctag_hrc_final
(
    REPORT_DETAIL_ID, -- 报告明细标识 / 注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    STAT_DATE_AT, -- 报告统计日期 / 注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    STAT_TYPE_NO, -- 统计报告类型编码 / 注释与示例：01:日报,02:月报,03:年报,09:其它
    STAT_TYPE_NAME, -- 统计报告类型名称
    STAT_SOURCE_NO, -- 统计数据来源编码 / 注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    STAT_SOURCE_NAME, -- 统计数据来源名称
    STAT_DAT_VER, -- 报告刷新时间戳
    DEPT_ID, -- 科室标识 / 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NO, -- 科室编码 / 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NAME, -- 科室名称
    EMPLOYEE_ID, -- 员工标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    EMPLOYEE_NO, -- 员工编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    EMPLOYEE_NAME, -- 员工名称
    EMPL_TYPE_CODE, -- 职工类型代码 / 术语或枚举：97891 / 注释与示例：52436:医生,253530:普通医生,253531:专家医生,253532:进修医师,253533:实习医师,253534:研究生实习医师,253535:护士,253536:麻醉医师,253537:其他...
    EMPL_TYPE_NO, -- 职工类型编码
    EMPL_TYPE_NAME, -- 职工类型名称
    IOC_ELIGIBLE_DOC_FLAG, -- 符合互联网诊疗注册要求医师标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    IOC_REG_DOC_FLAG, -- 互联网诊疗注册医师标志 / 术语或枚举：98175:是,98176:否
    IOC_CONSULT_DOC_FLAG, -- 互联网诊疗接诊医师标志 / 术语或枚举：98175:是,98176:否
    IOC_NURSE_FLAG, -- 医学护士标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    CERT_VALID_FLAG, -- 执业证书有效标志 / 术语或枚举：98175:是,98176:否
    CLINIC_DAYS, -- 出诊天数
    ON_DUTY_FLAG, -- 在岗标志 / 术语或枚举：98175:是,98176:否
    FIXED_DUTY_FLAG, -- 固定在岗标志 / 术语或枚举：98175:是,98176:否
    CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    HOSPITAL_AREA_ID, -- 院区标识 / 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    HOSPITAL_AREA_NO, -- 院区编码 / 注释与示例：填写业务活动发生院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    SYS_SOID, -- 系统SOID / 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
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
    M.REPORT_DETAIL_ID AS REPORT_DETAIL_ID, -- 报告明细标识 / 注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    M.STAT_DATE_AT AS STAT_DATE_AT, -- 报告统计日期 / 注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    CAST('01' AS VARCHAR) AS STAT_TYPE_NO, -- 统计报告类型编码 / 注释与示例：01:日报,02:月报,03:年报,09:其它
    CAST('日报' AS VARCHAR) AS STAT_TYPE_NAME, -- 统计报告类型名称
    CAST('01' AS VARCHAR) AS STAT_SOURCE_NO, -- 统计数据来源编码 / 注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    CAST('业务定期汇总' AS VARCHAR) AS STAT_SOURCE_NAME, -- 统计数据来源名称
    CURRENT_TIMESTAMP AS STAT_DAT_VER, -- 报告刷新时间戳
    M.DEPT_ID AS DEPT_ID, -- 科室标识 / 注释与示例：关联科室字典表DICT_DEPT
    M.DEPT_NO AS DEPT_NO, -- 科室编码 / 注释与示例：关联科室字典表DICT_DEPT
    M.DEPT_NAME AS DEPT_NAME, -- 科室名称
    M.EMPLOYEE_ID AS EMPLOYEE_ID, -- 员工标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    M.EMPLOYEE_NO AS EMPLOYEE_NO, -- 员工编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    M.EMPLOYEE_NAME AS EMPLOYEE_NAME, -- 员工名称
    M.EMPL_TYPE_CODE AS EMPL_TYPE_CODE, -- 职工类型代码 / 术语或枚举：97891 / 注释与示例：52436:医生,253530:普通医生,253531:专家医生,253532:进修医师,253533:实习医师,253534:研究生实习医师,253535:护士,253536:麻醉医师,253537:其他...
    emp_type_vs.value_no AS EMPL_TYPE_NO, -- 职工类型编码
    emp_type_vs.value_desc AS EMPL_TYPE_NAME, -- 职工类型名称
    CASE WHEN M.EMPL_TYPE_CODE IN ('52436', '253530', '253531', '253532', '253533', '253534', '253536') THEN '98175' ELSE '98176' END AS IOC_ELIGIBLE_DOC_FLAG, -- 符合互联网诊疗注册要求医师标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    CAST('98176' AS VARCHAR) AS IOC_REG_DOC_FLAG, -- 互联网诊疗注册医师标志 / 术语或枚举：98175:是,98176:否
    CAST('98176' AS VARCHAR) AS IOC_CONSULT_DOC_FLAG, -- 互联网诊疗接诊医师标志 / 术语或枚举：98175:是,98176:否
    CASE WHEN M.EMPL_TYPE_CODE = '253535' THEN '98175' ELSE '98176' END AS IOC_NURSE_FLAG, -- 医学护士标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    CASE WHEN M.employee_active_flag = '1' THEN '98175' ELSE '98176' END AS CERT_VALID_FLAG, -- 执业证书有效标志 / 术语或枚举：98175:是,98176:否
    CAST(CASE WHEN M.employee_active_flag = '1' THEN 1 ELSE 0 END AS NUMERIC(9, 2)) AS CLINIC_DAYS, -- 出诊天数
    CASE WHEN M.employee_active_flag = '1' THEN '98175' ELSE '98176' END AS ON_DUTY_FLAG, -- 在岗标志 / 术语或枚举：98175:是,98176:否
    CASE WHEN M.employee_active_flag = '1' THEN '98175' ELSE '98176' END AS FIXED_DUTY_FLAG, -- 固定在岗标志 / 术语或枚举：98175:是,98176:否
    CAST('1' AS VARCHAR) AS CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    M.source_hospital_soid AS HOSPITAL_AREA_ID, -- 院区标识 / 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    M.source_hospital_soid AS HOSPITAL_AREA_NO, -- 院区编码 / 注释与示例：填写业务活动发生院区编码
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    M.SYS_SOID AS SYS_SOID, -- 系统SOID / 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    CAST(0 AS SMALLINT) AS IS_DEL, -- 逻辑删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 创建日期时间
    CURRENT_TIMESTAMP AS MODIFIED_AT, -- 最后修改日期时间
    CAST('WIN60' AS VARCHAR) AS SYS_DATA_SOURCE, -- 系统数据来源
    CAST('0' AS VARCHAR) AS IS_SYNC, -- 同步标志
    CURRENT_TIMESTAMP AS LOCAL_CREATED_AT, -- 本地创建时间
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT, -- 本地修改时间
    M.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表入湖时间
    TO_CHAR(CURRENT_TIMESTAMP, 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ioc_qctag_hrc_main M
LEFT JOIN public.value_set emp_type_vs
    ON CAST(M.EMPL_TYPE_CODE AS VARCHAR) = emp_type_vs.value_id
    AND emp_type_vs.code_system_id = '97891'
    AND COALESCE(emp_type_vs.is_del, 0) = 0
LEFT JOIN public.basedata_organization org
    ON M.source_hospital_soid = org.code
    AND org.is_del = '0';

DELETE FROM public.IOC_QCTAG_HRC T
USING tmp.tmp_ioc_qctag_hrc_final D
WHERE
    T.REPORT_DETAIL_ID = D.REPORT_DETAIL_ID
    AND T.STAT_DATE_AT = D.STAT_DATE_AT
    AND T.SYS_SOID = D.SYS_SOID
    AND T.HOSP_SCOPE_SOID = D.HOSP_SCOPE_SOID;

INSERT INTO public.IOC_QCTAG_HRC
(
    REPORT_DETAIL_ID, -- 报告明细标识 / 注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    STAT_DATE_AT, -- 报告统计日期 / 注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    STAT_TYPE_NO, -- 统计报告类型编码 / 注释与示例：01:日报,02:月报,03:年报,09:其它
    STAT_TYPE_NAME, -- 统计报告类型名称
    STAT_SOURCE_NO, -- 统计数据来源编码 / 注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    STAT_SOURCE_NAME, -- 统计数据来源名称
    STAT_DAT_VER, -- 报告刷新时间戳
    DEPT_ID, -- 科室标识 / 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NO, -- 科室编码 / 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NAME, -- 科室名称
    EMPLOYEE_ID, -- 员工标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    EMPLOYEE_NO, -- 员工编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    EMPLOYEE_NAME, -- 员工名称
    EMPL_TYPE_CODE, -- 职工类型代码 / 术语或枚举：97891 / 注释与示例：52436:医生,253530:普通医生,253531:专家医生,253532:进修医师,253533:实习医师,253534:研究生实习医师,253535:护士,253536:麻醉医师,253537:其他...
    EMPL_TYPE_NO, -- 职工类型编码
    EMPL_TYPE_NAME, -- 职工类型名称
    IOC_ELIGIBLE_DOC_FLAG, -- 符合互联网诊疗注册要求医师标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    IOC_REG_DOC_FLAG, -- 互联网诊疗注册医师标志 / 术语或枚举：98175:是,98176:否
    IOC_CONSULT_DOC_FLAG, -- 互联网诊疗接诊医师标志 / 术语或枚举：98175:是,98176:否
    IOC_NURSE_FLAG, -- 医学护士标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    CERT_VALID_FLAG, -- 执业证书有效标志 / 术语或枚举：98175:是,98176:否
    CLINIC_DAYS, -- 出诊天数
    ON_DUTY_FLAG, -- 在岗标志 / 术语或枚举：98175:是,98176:否
    FIXED_DUTY_FLAG, -- 固定在岗标志 / 术语或枚举：98175:是,98176:否
    CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    HOSPITAL_AREA_ID, -- 院区标识 / 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    HOSPITAL_AREA_NO, -- 院区编码 / 注释与示例：填写业务活动发生院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    SYS_SOID, -- 系统SOID / 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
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
    D.REPORT_DETAIL_ID AS REPORT_DETAIL_ID, -- 报告明细标识 / 注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    D.STAT_DATE_AT AS STAT_DATE_AT, -- 报告统计日期 / 注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    D.STAT_TYPE_NO AS STAT_TYPE_NO, -- 统计报告类型编码 / 注释与示例：01:日报,02:月报,03:年报,09:其它
    D.STAT_TYPE_NAME AS STAT_TYPE_NAME, -- 统计报告类型名称
    D.STAT_SOURCE_NO AS STAT_SOURCE_NO, -- 统计数据来源编码 / 注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    D.STAT_SOURCE_NAME AS STAT_SOURCE_NAME, -- 统计数据来源名称
    D.STAT_DAT_VER AS STAT_DAT_VER, -- 报告刷新时间戳
    D.DEPT_ID AS DEPT_ID, -- 科室标识 / 注释与示例：关联科室字典表DICT_DEPT
    D.DEPT_NO AS DEPT_NO, -- 科室编码 / 注释与示例：关联科室字典表DICT_DEPT
    D.DEPT_NAME AS DEPT_NAME, -- 科室名称
    D.EMPLOYEE_ID AS EMPLOYEE_ID, -- 员工标识 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    D.EMPLOYEE_NO AS EMPLOYEE_NO, -- 员工编码 / 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    D.EMPLOYEE_NAME AS EMPLOYEE_NAME, -- 员工名称
    D.EMPL_TYPE_CODE AS EMPL_TYPE_CODE, -- 职工类型代码 / 术语或枚举：97891 / 注释与示例：52436:医生,253530:普通医生,253531:专家医生,253532:进修医师,253533:实习医师,253534:研究生实习医师,253535:护士,253536:麻醉医师,253537:其他...
    D.EMPL_TYPE_NO AS EMPL_TYPE_NO, -- 职工类型编码
    D.EMPL_TYPE_NAME AS EMPL_TYPE_NAME, -- 职工类型名称
    D.IOC_ELIGIBLE_DOC_FLAG AS IOC_ELIGIBLE_DOC_FLAG, -- 符合互联网诊疗注册要求医师标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    D.IOC_REG_DOC_FLAG AS IOC_REG_DOC_FLAG, -- 互联网诊疗注册医师标志 / 术语或枚举：98175:是,98176:否
    D.IOC_CONSULT_DOC_FLAG AS IOC_CONSULT_DOC_FLAG, -- 互联网诊疗接诊医师标志 / 术语或枚举：98175:是,98176:否
    D.IOC_NURSE_FLAG AS IOC_NURSE_FLAG, -- 医学护士标志 / 术语或枚举：98175:是,98176:否 / 注释与示例：具备执业资质
    D.CERT_VALID_FLAG AS CERT_VALID_FLAG, -- 执业证书有效标志 / 术语或枚举：98175:是,98176:否
    D.CLINIC_DAYS AS CLINIC_DAYS, -- 出诊天数
    D.ON_DUTY_FLAG AS ON_DUTY_FLAG, -- 在岗标志 / 术语或枚举：98175:是,98176:否
    D.FIXED_DUTY_FLAG AS FIXED_DUTY_FLAG, -- 固定在岗标志 / 术语或枚举：98175:是,98176:否
    D.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态 / 术语或枚举：1:启用；2:停用
    D.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识 / 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    D.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编码 / 注释与示例：填写业务活动发生院区编码
    D.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID / 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    D.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID / 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    D.SYS_SOID AS SYS_SOID, -- 系统SOID / 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    D.IS_DEL AS IS_DEL, -- 逻辑删除
    D.CREATED_AT AS CREATED_AT, -- 创建日期时间
    D.MODIFIED_AT AS MODIFIED_AT, -- 最后修改日期时间
    D.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 系统数据来源
    D.IS_SYNC AS IS_SYNC, -- 同步标志
    D.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
    D.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
    D.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表入湖时间
    D.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ioc_qctag_hrc_final D;

DROP TABLE IF EXISTS tmp.tmp_ioc_qctag_hrc_final;

DROP TABLE IF EXISTS tmp.tmp_ioc_qctag_hrc_main;

