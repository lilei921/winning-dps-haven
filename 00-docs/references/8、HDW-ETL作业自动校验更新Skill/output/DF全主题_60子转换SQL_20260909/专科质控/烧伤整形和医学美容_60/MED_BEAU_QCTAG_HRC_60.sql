-- ============================================================
-- MED_BEAU_QCTAG_HRC 烧伤整形和医学美容专业 HDW 抽取脚本
-- 目标表: public.MED_BEAU_QCTAG_HRC
-- 源库: ods_win60
-- 目标库: public
-- 规则: _HRC 人员配置快照表，按快照重建；STAT_DATE_AT 取 CURRENT_DATE - 1；
--       flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_med_beau_qctag_hrc_main;

CREATE TABLE tmp.tmp_med_beau_qctag_hrc_main
(
    REPORT_DETAIL_ID VARCHAR(64),
    STAT_DATE_AT VARCHAR(8),
    EMPLOYEE_ID NUMERIC,
    ORG_ID NUMERIC,
    HOSPITAL_SOID_NUM NUMERIC,
    HOSPITAL_SOID_TEXT VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
);

INSERT INTO tmp.tmp_med_beau_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    EMPLOYEE_ID,
    ORG_ID,
    HOSPITAL_SOID_NUM,
    HOSPITAL_SOID_TEXT,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    MD5(
        CAST(A.employee_id AS VARCHAR)
        || '|' || CAST(OXE.org_id AS VARCHAR)
        || '|' || CAST(A.hospital_soid AS VARCHAR)
        || '|' || TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD')
        || '|WIN60'
    ) AS REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS STAT_DATE_AT,
    A.employee_id AS EMPLOYEE_ID,
    OXE.org_id AS ORG_ID,
    A.hospital_soid AS HOSPITAL_SOID_NUM,
    CAST(A.hospital_soid AS VARCHAR) AS HOSPITAL_SOID_TEXT,
    COALESCE(org.id, '1') AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM
    ods_win60.employee_info A
INNER JOIN ods_win60.organization_x_employee OXE
    ON OXE.employee_id = A.employee_id
    AND OXE.hospital_soid = A.hospital_soid
    AND COALESCE(OXE.is_del, 0) = 0
INNER JOIN ods_win60.organization DEPT
    ON DEPT.org_id = OXE.org_id
    AND DEPT.hospital_soid = A.hospital_soid
    AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267', '152638')
    AND CAST(DEPT.org_status AS VARCHAR) = '98360'
    AND COALESCE(DEPT.is_del, 0) = 0
LEFT JOIN public.basedata_organization org
    ON CAST(A.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
WHERE
    COALESCE(A.is_del, 0) = 0
    AND COALESCE(A.lake_del_flag, 0) = 0
    AND (
        DEPT.org_name LIKE '%烧伤%'
        OR DEPT.org_name LIKE '%整形%'
        OR DEPT.org_name LIKE '%美容%'
        OR DEPT.org_name LIKE '%医美%'
    )
;

CREATE INDEX idx_tmp_med_beau_qctag_hrc_main_key
ON tmp.tmp_med_beau_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    EMPLOYEE_ID,
    ORG_ID,
    HOSPITAL_SOID_NUM
);

DROP TABLE IF EXISTS tmp.tmp_med_beau_qctag_hrc_01_detail;

CREATE TABLE tmp.tmp_med_beau_qctag_hrc_01_detail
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
    MED_BEAU_DOC_FLAG VARCHAR(8),
    BURN_DOCTOR_FLAG VARCHAR(8),
    MED_BEAU_NUR_FLAG VARCHAR(8),
    BURN_NURSE_FLAG VARCHAR(8),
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

INSERT INTO tmp.tmp_med_beau_qctag_hrc_01_detail
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    STAT_TYPE_NO,
    STAT_TYPE_NAME,
    STAT_SOURCE_NO,
    STAT_SOURCE_NAME,
    STAT_DAT_VER,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    EMPL_TYPE_NO,
    EMPL_TYPE_NAME,
    MED_BEAU_DOC_FLAG,
    BURN_DOCTOR_FLAG,
    MED_BEAU_NUR_FLAG,
    BURN_NURSE_FLAG,
    CERT_VALID_FLAG,
    CLINIC_DAYS,
    ON_DUTY_FLAG,
    FIXED_DUTY_FLAG,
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
    m.REPORT_DETAIL_ID AS REPORT_DETAIL_ID,
    m.STAT_DATE_AT AS STAT_DATE_AT,
    '01' AS STAT_TYPE_NO,
    '日报' AS STAT_TYPE_NAME,
    '01' AS STAT_SOURCE_NO,
    '业务定期汇总' AS STAT_SOURCE_NAME,
    COALESCE(
        GREATEST(A.modified_at, OXE.modified_at, DEPT.modified_at),
        GREATEST(A.created_at, OXE.created_at, DEPT.created_at),
        A.lake_modified_at,
        clock_timestamp()
    ) AS STAT_DAT_VER,
    CAST(DEPT.org_id AS VARCHAR) AS DEPT_ID,
    DEPT.org_no AS DEPT_NO,
    DEPT.org_name AS DEPT_NAME,
    CAST(A.employee_id AS VARCHAR) AS EMPLOYEE_ID,
    A.employee_no AS EMPLOYEE_NO,
    A.employee_name AS EMPLOYEE_NAME,
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_CODE,
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_NO,
    CAST(A.employment_type_code AS VARCHAR) AS EMPL_TYPE_NAME,
    CASE
        WHEN (
            DEPT.org_name LIKE '%整形%'
            OR DEPT.org_name LIKE '%美容%'
            OR DEPT.org_name LIKE '%医美%'
        )
        AND CAST(A.employment_type_code AS VARCHAR) IN (
            '52436', '253530', '253531', '253532',
            '253533', '253534', '253536'
        )
        THEN '98175'
        ELSE '98176'
    END AS MED_BEAU_DOC_FLAG,
    CASE
        WHEN DEPT.org_name LIKE '%烧伤%'
        AND CAST(A.employment_type_code AS VARCHAR) IN (
            '52436', '253530', '253531', '253532',
            '253533', '253534', '253536'
        )
        THEN '98175'
        ELSE '98176'
    END AS BURN_DOCTOR_FLAG,
    CASE
        WHEN (
            DEPT.org_name LIKE '%整形%'
            OR DEPT.org_name LIKE '%美容%'
            OR DEPT.org_name LIKE '%医美%'
        )
        AND CAST(A.employment_type_code AS VARCHAR) = '253535'
        THEN '98175'
        ELSE '98176'
    END AS MED_BEAU_NUR_FLAG,
    CASE
        WHEN DEPT.org_name LIKE '%烧伤%'
        AND CAST(A.employment_type_code AS VARCHAR) = '253535'
        THEN '98175'
        ELSE '98176'
    END AS BURN_NURSE_FLAG,
    '98175' AS CERT_VALID_FLAG,
    CAST(1 AS NUMERIC(9, 2)) AS CLINIC_DAYS,
    CASE
        WHEN COALESCE(A.employment_status, 0) = 1
            AND A.deactivated_at IS NULL
            AND A.personal_work_end_date IS NULL
        THEN '98175'
        ELSE '98176'
    END AS ON_DUTY_FLAG,
    '98175' AS FIXED_DUTY_FLAG,
    '1' AS CURRENT_STATUS,
    m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_ID,
    m.HOSPITAL_SOID_TEXT AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID_TEXT AS HOSPITAL_SOID,
    m.SYS_SOID AS SYS_SOID,
    CAST(0 AS SMALLINT) AS IS_DEL,
    COALESCE(A.created_at, clock_timestamp()) AS CREATED_AT,
    COALESCE(
        GREATEST(A.modified_at, OXE.modified_at, DEPT.modified_at),
        GREATEST(A.created_at, OXE.created_at, DEPT.created_at),
        A.lake_modified_at,
        clock_timestamp()
    ) AS MODIFIED_AT,
    'WIN60' AS SYS_DATA_SOURCE,
    '0' AS IS_SYNC,
    clock_timestamp() AS LOCAL_CREATED_AT,
    clock_timestamp() AS LOCAL_MODIFIED_AT,
    CAST(A.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
    CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_med_beau_qctag_hrc_main m
INNER JOIN ods_win60.employee_info A
    ON m.EMPLOYEE_ID = A.employee_id
    AND m.HOSPITAL_SOID_NUM = A.hospital_soid
INNER JOIN ods_win60.organization_x_employee OXE
    ON OXE.employee_id = A.employee_id
    AND OXE.hospital_soid = A.hospital_soid
    AND m.ORG_ID = OXE.org_id
    AND COALESCE(OXE.is_del, 0) = 0
INNER JOIN ods_win60.organization DEPT
    ON DEPT.org_id = OXE.org_id
    AND DEPT.hospital_soid = A.hospital_soid
    AND CAST(DEPT.org_type_code AS VARCHAR) IN ('230267', '152638')
    AND CAST(DEPT.org_status AS VARCHAR) = '98360'
    AND COALESCE(DEPT.is_del, 0) = 0
WHERE
    COALESCE(A.is_del, 0) = 0
    AND (
        DEPT.org_name LIKE '%烧伤%'
        OR DEPT.org_name LIKE '%整形%'
        OR DEPT.org_name LIKE '%美容%'
        OR DEPT.org_name LIKE '%医美%'
    )
    AND m.HOSP_SCOPE_SOID IS NOT NULL
;

CREATE INDEX idx_tmp_med_beau_qctag_hrc_01_key
ON tmp.tmp_med_beau_qctag_hrc_01_detail
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    HOSP_SCOPE_SOID,
    SYS_SOID
);

DROP TABLE IF EXISTS tmp.tmp_med_beau_qctag_hrc_99_final;

CREATE TABLE tmp.tmp_med_beau_qctag_hrc_99_final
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
    MED_BEAU_DOC_FLAG VARCHAR(8),
    BURN_DOCTOR_FLAG VARCHAR(8),
    MED_BEAU_NUR_FLAG VARCHAR(8),
    BURN_NURSE_FLAG VARCHAR(8),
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

INSERT INTO tmp.tmp_med_beau_qctag_hrc_99_final
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    STAT_TYPE_NO,
    STAT_TYPE_NAME,
    STAT_SOURCE_NO,
    STAT_SOURCE_NAME,
    STAT_DAT_VER,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    EMPLOYEE_ID,
    EMPLOYEE_NO,
    EMPLOYEE_NAME,
    EMPL_TYPE_CODE,
    EMPL_TYPE_NO,
    EMPL_TYPE_NAME,
    MED_BEAU_DOC_FLAG,
    BURN_DOCTOR_FLAG,
    MED_BEAU_NUR_FLAG,
    BURN_NURSE_FLAG,
    CERT_VALID_FLAG,
    CLINIC_DAYS,
    ON_DUTY_FLAG,
    FIXED_DUTY_FLAG,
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
    d.REPORT_DETAIL_ID AS REPORT_DETAIL_ID,
    -- 报告明细标识 注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    d.STAT_DATE_AT AS STAT_DATE_AT,
    -- 报告统计日期 注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    d.STAT_TYPE_NO AS STAT_TYPE_NO,
    -- 统计报告类型编码 注释与示例：01:日报,02:月报,03:年报,09:其它
    d.STAT_TYPE_NAME AS STAT_TYPE_NAME,
    -- 统计报告类型名称
    d.STAT_SOURCE_NO AS STAT_SOURCE_NO,
    -- 统计数据来源编码 注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    d.STAT_SOURCE_NAME AS STAT_SOURCE_NAME,
    -- 统计数据来源名称
    d.STAT_DAT_VER AS STAT_DAT_VER,
    -- 报告刷新时间戳
    d.DEPT_ID AS DEPT_ID,
    -- 科室标识 注释与示例：关联科室字典表DICT_DEPT
    d.DEPT_NO AS DEPT_NO,
    -- 科室编码 注释与示例：关联科室字典表DICT_DEPT
    d.DEPT_NAME AS DEPT_NAME,
    -- 科室名称
    d.EMPLOYEE_ID AS EMPLOYEE_ID,
    -- 员工标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    d.EMPLOYEE_NO AS EMPLOYEE_NO,
    -- 员工编码 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    d.EMPLOYEE_NAME AS EMPLOYEE_NAME,
    -- 员工名称
    d.EMPL_TYPE_CODE AS EMPL_TYPE_CODE,
    -- 职工类型代码 术语或枚举：97891 注释与示例：52436:医生,253530:普通医生,253531:专家医生,253532:进修医师,253533:实习医师,253534:研究生实习医师,253535:护士,253536:麻醉医师,253537:其他...
    d.EMPL_TYPE_NO AS EMPL_TYPE_NO,
    -- 职工类型编码
    d.EMPL_TYPE_NAME AS EMPL_TYPE_NAME,
    -- 职工类型名称
    d.MED_BEAU_DOC_FLAG AS MED_BEAU_DOC_FLAG,
    -- 医疗美容科诊疗医师标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    d.BURN_DOCTOR_FLAG AS BURN_DOCTOR_FLAG,
    -- 烧伤科诊疗医师标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    d.MED_BEAU_NUR_FLAG AS MED_BEAU_NUR_FLAG,
    -- 医疗美容科医学护士标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    d.BURN_NURSE_FLAG AS BURN_NURSE_FLAG,
    -- 烧伤科医学护士标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    d.CERT_VALID_FLAG AS CERT_VALID_FLAG,
    -- 执业证书有效标志 术语或枚举：98175:是,98176:否
    d.CLINIC_DAYS AS CLINIC_DAYS,
    -- 出诊天数
    d.ON_DUTY_FLAG AS ON_DUTY_FLAG,
    -- 在岗标志 术语或枚举：98175:是,98176:否
    d.FIXED_DUTY_FLAG AS FIXED_DUTY_FLAG,
    -- 固定在岗标志 术语或枚举：98175:是,98176:否
    d.CURRENT_STATUS AS CURRENT_STATUS,
    -- 当前记录状态 术语或枚举：1:启用；2:停用
    d.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    -- 院区标识 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    d.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    -- 院区编码 注释与示例：填写业务活动发生院区编码
    d.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    d.HOSPITAL_SOID AS HOSPITAL_SOID,
    -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    d.SYS_SOID AS SYS_SOID,
    -- 系统SOID 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    d.IS_DEL AS IS_DEL,
    -- 逻辑删除
    d.CREATED_AT AS CREATED_AT,
    -- 创建日期时间
    d.MODIFIED_AT AS MODIFIED_AT,
    -- 最后修改日期时间
    d.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    -- SYS_DATA_SOURCE
    d.IS_SYNC AS IS_SYNC,
    -- IS_SYNC
    d.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    -- LOCAL_CREATED_AT
    d.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    -- LOCAL_MODIFIED_AT
    d.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    -- SOURCE_TABLE_CREATED_AT
    d.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
    -- LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_med_beau_qctag_hrc_01_detail AS d;

CREATE INDEX idx_tmp_med_beau_qctag_hrc_99_final_key
ON tmp.tmp_med_beau_qctag_hrc_99_final
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    SYS_SOID,
    HOSP_SCOPE_SOID
);

DELETE FROM
    public.MED_BEAU_QCTAG_HRC AS t
USING
    tmp.tmp_med_beau_qctag_hrc_99_final AS f
WHERE
    t.REPORT_DETAIL_ID = f.REPORT_DETAIL_ID
    AND t.STAT_DATE_AT = f.STAT_DATE_AT
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

INSERT INTO
    public.MED_BEAU_QCTAG_HRC
(
    REPORT_DETAIL_ID,
    -- 报告明细标识 注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    STAT_DATE_AT,
    -- 报告统计日期 注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    STAT_TYPE_NO,
    -- 统计报告类型编码 注释与示例：01:日报,02:月报,03:年报,09:其它
    STAT_TYPE_NAME,
    -- 统计报告类型名称
    STAT_SOURCE_NO,
    -- 统计数据来源编码 注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    STAT_SOURCE_NAME,
    -- 统计数据来源名称
    STAT_DAT_VER,
    -- 报告刷新时间戳
    DEPT_ID,
    -- 科室标识 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NO,
    -- 科室编码 注释与示例：关联科室字典表DICT_DEPT
    DEPT_NAME,
    -- 科室名称
    EMPLOYEE_ID,
    -- 员工标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    EMPLOYEE_NO,
    -- 员工编码 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    EMPLOYEE_NAME,
    -- 员工名称
    EMPL_TYPE_CODE,
    -- 职工类型代码 术语或枚举：97891 注释与示例：52436:医生,253530:普通医生,253531:专家医生,253532:进修医师,253533:实习医师,253534:研究生实习医师,253535:护士,253536:麻醉医师,253537:其他...
    EMPL_TYPE_NO,
    -- 职工类型编码
    EMPL_TYPE_NAME,
    -- 职工类型名称
    MED_BEAU_DOC_FLAG,
    -- 医疗美容科诊疗医师标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    BURN_DOCTOR_FLAG,
    -- 烧伤科诊疗医师标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    MED_BEAU_NUR_FLAG,
    -- 医疗美容科医学护士标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    BURN_NURSE_FLAG,
    -- 烧伤科医学护士标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    CERT_VALID_FLAG,
    -- 执业证书有效标志 术语或枚举：98175:是,98176:否
    CLINIC_DAYS,
    -- 出诊天数
    ON_DUTY_FLAG,
    -- 在岗标志 术语或枚举：98175:是,98176:否
    FIXED_DUTY_FLAG,
    -- 固定在岗标志 术语或枚举：98175:是,98176:否
    CURRENT_STATUS,
    -- 当前记录状态 术语或枚举：1:启用；2:停用
    HOSPITAL_AREA_ID,
    -- 院区标识 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    HOSPITAL_AREA_NO,
    -- 院区编码 注释与示例：填写业务活动发生院区编码
    HOSP_SCOPE_SOID,
    -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID,
    -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    SYS_SOID,
    -- 系统SOID 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    IS_DEL,
    -- 逻辑删除
    CREATED_AT,
    -- 创建日期时间
    MODIFIED_AT,
    -- 最后修改日期时间
    SYS_DATA_SOURCE,
    -- SYS_DATA_SOURCE
    IS_SYNC,
    -- IS_SYNC
    LOCAL_CREATED_AT,
    -- LOCAL_CREATED_AT
    LOCAL_MODIFIED_AT,
    -- LOCAL_MODIFIED_AT
    SOURCE_TABLE_CREATED_AT,
    -- SOURCE_TABLE_CREATED_AT
    LOCAL_TABLE_CREATED_AT
    -- LOCAL_TABLE_CREATED_AT
)
SELECT
    f.REPORT_DETAIL_ID AS REPORT_DETAIL_ID,
    -- 报告明细标识 注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    f.STAT_DATE_AT AS STAT_DATE_AT,
    -- 报告统计日期 注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    f.STAT_TYPE_NO AS STAT_TYPE_NO,
    -- 统计报告类型编码 注释与示例：01:日报,02:月报,03:年报,09:其它
    f.STAT_TYPE_NAME AS STAT_TYPE_NAME,
    -- 统计报告类型名称
    f.STAT_SOURCE_NO AS STAT_SOURCE_NO,
    -- 统计数据来源编码 注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    f.STAT_SOURCE_NAME AS STAT_SOURCE_NAME,
    -- 统计数据来源名称
    f.STAT_DAT_VER AS STAT_DAT_VER,
    -- 报告刷新时间戳
    f.DEPT_ID AS DEPT_ID,
    -- 科室标识 注释与示例：关联科室字典表DICT_DEPT
    f.DEPT_NO AS DEPT_NO,
    -- 科室编码 注释与示例：关联科室字典表DICT_DEPT
    f.DEPT_NAME AS DEPT_NAME,
    -- 科室名称
    f.EMPLOYEE_ID AS EMPLOYEE_ID,
    -- 员工标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    f.EMPLOYEE_NO AS EMPLOYEE_NO,
    -- 员工编码 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    f.EMPLOYEE_NAME AS EMPLOYEE_NAME,
    -- 员工名称
    f.EMPL_TYPE_CODE AS EMPL_TYPE_CODE,
    -- 职工类型代码 术语或枚举：97891 注释与示例：52436:医生,253530:普通医生,253531:专家医生,253532:进修医师,253533:实习医师,253534:研究生实习医师,253535:护士,253536:麻醉医师,253537:其他...
    f.EMPL_TYPE_NO AS EMPL_TYPE_NO,
    -- 职工类型编码
    f.EMPL_TYPE_NAME AS EMPL_TYPE_NAME,
    -- 职工类型名称
    f.MED_BEAU_DOC_FLAG AS MED_BEAU_DOC_FLAG,
    -- 医疗美容科诊疗医师标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    f.BURN_DOCTOR_FLAG AS BURN_DOCTOR_FLAG,
    -- 烧伤科诊疗医师标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    f.MED_BEAU_NUR_FLAG AS MED_BEAU_NUR_FLAG,
    -- 医疗美容科医学护士标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    f.BURN_NURSE_FLAG AS BURN_NURSE_FLAG,
    -- 烧伤科医学护士标志 术语或枚举：98175:是,98176:否 注释与示例：具备执业资质
    f.CERT_VALID_FLAG AS CERT_VALID_FLAG,
    -- 执业证书有效标志 术语或枚举：98175:是,98176:否
    f.CLINIC_DAYS AS CLINIC_DAYS,
    -- 出诊天数
    f.ON_DUTY_FLAG AS ON_DUTY_FLAG,
    -- 在岗标志 术语或枚举：98175:是,98176:否
    f.FIXED_DUTY_FLAG AS FIXED_DUTY_FLAG,
    -- 固定在岗标志 术语或枚举：98175:是,98176:否
    f.CURRENT_STATUS AS CURRENT_STATUS,
    -- 当前记录状态 术语或枚举：1:启用；2:停用
    f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
    -- 院区标识 注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
    -- 院区编码 注释与示例：填写业务活动发生院区编码
    f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
    -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    f.HOSPITAL_SOID AS HOSPITAL_SOID,
    -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    f.SYS_SOID AS SYS_SOID,
    -- 系统SOID 注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    f.IS_DEL AS IS_DEL,
    -- 逻辑删除
    f.CREATED_AT AS CREATED_AT,
    -- 创建日期时间
    f.MODIFIED_AT AS MODIFIED_AT,
    -- 最后修改日期时间
    f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
    -- SYS_DATA_SOURCE
    f.IS_SYNC AS IS_SYNC,
    -- IS_SYNC
    f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
    -- LOCAL_CREATED_AT
    f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
    -- LOCAL_MODIFIED_AT
    f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
    -- SOURCE_TABLE_CREATED_AT
    f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT
    -- LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_med_beau_qctag_hrc_99_final AS f;

