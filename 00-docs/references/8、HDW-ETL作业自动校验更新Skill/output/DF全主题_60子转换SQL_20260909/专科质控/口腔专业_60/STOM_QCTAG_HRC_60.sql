-- ============================================================
-- STOM_QCTAG_HRC 口腔专业 HDW 抽取脚本
-- 目标表: public.STOM_QCTAG_HRC
-- 源表: 仅使用已验证 ODS 60/WN 域表，字典映射使用 public.value_set/public.basedata_organization
-- 增量条件: 主源表 lake_modified_at >= ${QCTAG_INCREMENT_TIME}
-- 标志值域: 98175=是，98176=否
-- 流程: _main 捕获增量主键 -> _01_base 生成业务字段 -> _99_final 对齐目标列 -> 插入目标表
-- ============================================================
DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_hrc_main;

CREATE TABLE
    tmp.tmp_stom_qctag_hrc_main
(
    REPORT_DETAIL_ID VARCHAR(64),
    STAT_DATE_AT VARCHAR(8),
    SYS_SOID VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SOURCE_EMPLOYEE_ID NUMERIC,
    SOURCE_ORG_X_EMPLOYEE_ID NUMERIC
);

INSERT INTO
    tmp.tmp_stom_qctag_hrc_main
(
    REPORT_DETAIL_ID,
    STAT_DATE_AT,
    SYS_SOID,
    HOSP_SCOPE_SOID,
    SOURCE_EMPLOYEE_ID,
    SOURCE_ORG_X_EMPLOYEE_ID
)
SELECT
    DISTINCT CAST(ei.employee_id AS VARCHAR(64)) AS REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE - INTERVAL '1 day', 'YYYYMMDD') AS STAT_DATE_AT,
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID,
    CAST(COALESCE(scope_org.id, '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    ei.employee_id AS SOURCE_EMPLOYEE_ID,
    oxe.organization_x_employee_id AS SOURCE_ORG_X_EMPLOYEE_ID
FROM
    ods_win60.employee_info ei
INNER JOIN
    ods_win60.organization_x_employee oxe
    ON ei.employee_id = oxe.employee_id
    AND ei.hospital_soid = oxe.hospital_soid
    AND oxe.is_del = 0
LEFT JOIN
    ods_win60.organization dept
    ON oxe.org_id = dept.org_id
    AND oxe.hospital_soid = dept.hospital_soid
    AND dept.is_del = 0
LEFT JOIN
    public.basedata_organization scope_org
    ON CAST(ei.hospital_soid AS VARCHAR) = scope_org.code
    AND scope_org.is_del = '0'
WHERE
    ei.employee_id IS NOT NULL
    AND COALESCE(ei.lake_del_flag, 0) = 0
    AND (
        ei.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR oxe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
    AND COALESCE(dept.org_name, '') ~ '(口腔|牙科)'
;

CREATE INDEX idx_stom_qctag_hrc_main_key ON tmp.tmp_stom_qctag_hrc_main (REPORT_DETAIL_ID, STAT_DATE_AT, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_hrc_01_base;

CREATE TABLE
    tmp.tmp_stom_qctag_hrc_01_base
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    STAT_TYPE_NO varchar(64),
    STAT_TYPE_NAME varchar(64),
    STAT_SOURCE_NO varchar(64),
    STAT_SOURCE_NAME varchar(64),
    STAT_DAT_VER TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DENT_DEPT_FLAG varchar(8),
    STOM_DOCTOR_FLAG varchar(8),
    STOM_NURSE_FLAG varchar(8),
    CERT_VALID_FLAG varchar(8),
    CLINIC_DAYS numeric(9,2),
    ON_DUTY_FLAG varchar(8),
    FIXED_DUTY_FLAG varchar(8),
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

INSERT INTO
    tmp.tmp_stom_qctag_hrc_01_base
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
    DENT_DEPT_FLAG,
    STOM_DOCTOR_FLAG,
    STOM_NURSE_FLAG,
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
    -- REPORT_DETAIL_ID: 报告明细标识注释与示例：根据报告规范要求，可利用科室+院区+...的方式进行合成，确保报告明细记录的可追溯
    CAST(ei.employee_id AS VARCHAR(64)) AS REPORT_DETAIL_ID,
    -- STAT_DATE_AT: 报告统计日期注释与示例：根据报告类型选择不同的格式(日报-YYYYMMDD；月报-YYYYMM；年报YYYY)
    TO_CHAR(CURRENT_DATE - INTERVAL '1 day', 'YYYYMMDD') AS STAT_DATE_AT,
    -- STAT_TYPE_NO: 统计报告类型编码注释与示例：01:日报,02:月报,03:年报,09:其它
    CAST('01' AS VARCHAR(64)) AS STAT_TYPE_NO,
    -- STAT_TYPE_NAME: 统计报告类型名称
    CAST('日报' AS VARCHAR(64)) AS STAT_TYPE_NAME,
    -- STAT_SOURCE_NO: 统计数据来源编码注释与示例：01:业务定期汇总,02:管理报告采集,09其它数据来源
    CAST('01' AS VARCHAR(64)) AS STAT_SOURCE_NO,
    -- STAT_SOURCE_NAME: 统计数据来源名称
    CAST('业务定期汇总' AS VARCHAR(64)) AS STAT_SOURCE_NAME,
    -- STAT_DAT_VER: 报告刷新时间戳
    CURRENT_TIMESTAMP AS STAT_DAT_VER,
    -- DEPT_ID: 科室标识注释与示例：关联科室字典表DICT_DEPT
    CAST(dept.org_id AS VARCHAR(64)) AS DEPT_ID,
    -- DEPT_NO: 科室编码-冗注释与示例：关联科室字典表DICT_DEPT
    CAST(dept.org_no AS VARCHAR(32)) AS DEPT_NO,
    -- DEPT_NAME: 科室名称-冗
    CAST(dept.org_name AS VARCHAR(64)) AS DEPT_NAME,
    -- DENT_DEPT_FLAG: 牙科就诊标志术语或枚举：98175:是,98176:否
    CASE WHEN COALESCE(dept.org_name, '') ~ '(口腔|牙科)' THEN '98175' ELSE '98176' END AS DENT_DEPT_FLAG,
    -- STOM_DOCTOR_FLAG: 口腔医学医师标志术语或枚举：98175:是,98176:否注释与示例：具备执业资质
    CASE WHEN COALESCE(dept.org_name, '') ~ '(口腔|牙科)' AND (COALESCE(ei.employee_specialty, '') || ' ' || COALESCE(emp_type_vs.value_desc, '') || ' ' || COALESCE(ei.employee_name, '')) ~ '(医师|医生|医)' THEN '98175' ELSE '98176' END AS STOM_DOCTOR_FLAG,
    -- STOM_NURSE_FLAG: 口腔医学护士标志术语或枚举：98175:是,98176:否注释与示例：具备执业资质
    CASE WHEN COALESCE(dept.org_name, '') ~ '(口腔|牙科)' AND (COALESCE(ei.employee_specialty, '') || ' ' || COALESCE(emp_type_vs.value_desc, '') || ' ' || COALESCE(ei.employee_name, '')) ~ '(护士|护理)' THEN '98175' ELSE '98176' END AS STOM_NURSE_FLAG,
    -- CERT_VALID_FLAG: 执业证书有效标志术语或枚举：98175:是,98176:否
    CASE WHEN (COALESCE(dept.org_name, '') ~ '(口腔|牙科)' AND (COALESCE(ei.employee_specialty, '') || ' ' || COALESCE(emp_type_vs.value_desc, '') || ' ' || COALESCE(ei.employee_name, '')) ~ '(医师|医生|医)' OR COALESCE(dept.org_name, '') ~ '(口腔|牙科)' AND (COALESCE(ei.employee_specialty, '') || ' ' || COALESCE(emp_type_vs.value_desc, '') || ' ' || COALESCE(ei.employee_name, '')) ~ '(护士|护理)') AND COALESCE(ei.lake_del_flag, 0) = 0 AND ei.is_del = 0 AND COALESCE(ei.employment_status, ei.employee_status, 98360) = 98360 THEN '98175' ELSE '98176' END AS CERT_VALID_FLAG,
    -- CLINIC_DAYS: 出诊天数
    CAST(1 AS NUMERIC(9,2)) AS CLINIC_DAYS,
    -- ON_DUTY_FLAG: 在岗标志术语或枚举：98175:是,98176:否
    CASE WHEN COALESCE(ei.lake_del_flag, 0) = 0 AND ei.is_del = 0 AND COALESCE(ei.employment_status, ei.employee_status, 98360) = 98360 THEN '98175' ELSE '98176' END AS ON_DUTY_FLAG,
    -- FIXED_DUTY_FLAG: 固定在岗标志术语或枚举：98175:是,98176:否
    CASE WHEN oxe.organization_x_employee_id IS NOT NULL AND COALESCE(oxe.lake_del_flag, 0) = 0 AND oxe.is_del = 0 THEN '98175' ELSE '98176' END AS FIXED_DUTY_FLAG,
    -- CURRENT_STATUS: 当前记录状态术语或枚举：1:启用；2:停用
    CAST(CASE WHEN COALESCE(ei.lake_del_flag, 0) = 1 OR ei.is_del <> 0 THEN '2' ELSE '1' END AS VARCHAR(64)) AS CURRENT_STATUS,
    -- HOSPITAL_AREA_ID: 院区标识注释与示例：填写业务活动发生院区ID(具体ID值由主数据管理提供)
    CAST(dept.org_id AS VARCHAR(64)) AS HOSPITAL_AREA_ID,
    -- HOSPITAL_AREA_NO: 院区编码注释与示例：填写业务活动发生院区编码
    CAST(dept.org_no AS VARCHAR(64)) AS HOSPITAL_AREA_NO,
    -- HOSP_SCOPE_SOID: 医疗机构SOID注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    CAST(COALESCE(scope_org.id, '1') AS VARCHAR(64)) AS HOSP_SCOPE_SOID,
    -- HOSPITAL_SOID: 医院SOID注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。
    CAST(COALESCE(hos.id, scope_org.id, CAST(ei.hospital_soid AS VARCHAR), '1') AS VARCHAR(64)) AS HOSPITAL_SOID,
    -- SYS_SOID: 系统SOID注释与示例：默认值:"USS_"+应用商缩写+版本号(不宜超过10个字符)
    CAST('WIN60' AS VARCHAR(64)) AS SYS_SOID,
    -- IS_DEL: 逻辑删除
    CAST(COALESCE(ei.lake_del_flag, ei.is_del, 0) AS SMALLINT) AS IS_DEL,
    -- CREATED_AT: 创建日期时间
    COALESCE(ei.created_at, ei.lake_modified_at, CURRENT_TIMESTAMP) AS CREATED_AT,
    -- MODIFIED_AT: 最后修改日期时间
    CURRENT_TIMESTAMP AS MODIFIED_AT,
    -- SYS_DATA_SOURCE: 系统数据来源
    CAST('WIN60' AS VARCHAR(32)) AS SYS_DATA_SOURCE,
    -- IS_SYNC: 同步标志
    CAST('0' AS VARCHAR(8)) AS IS_SYNC,
    -- LOCAL_CREATED_AT: 本地创建时间
    COALESCE(ei.created_at, ei.lake_modified_at, CURRENT_TIMESTAMP) AS LOCAL_CREATED_AT,
    -- LOCAL_MODIFIED_AT: 本地修改时间
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
    -- SOURCE_TABLE_CREATED_AT: 源表更新时间
    CAST(TO_CHAR(ei.lake_modified_at, 'YYYY-MM-DD HH24:MI:SS') AS VARCHAR(64)) AS SOURCE_TABLE_CREATED_AT,
    -- LOCAL_TABLE_CREATED_AT: 本地表创建时间
    CAST(TO_CHAR(COALESCE(ei.created_at, ei.lake_modified_at, CURRENT_TIMESTAMP), 'YYYY-MM-DD HH24:MI:SS') AS VARCHAR(64)) AS LOCAL_TABLE_CREATED_AT
FROM
    tmp.tmp_stom_qctag_hrc_main m
INNER JOIN
    ods_win60.employee_info ei
    ON ei.employee_id = m.SOURCE_EMPLOYEE_ID
LEFT JOIN
    ods_win60.organization_x_employee oxe
    ON oxe.organization_x_employee_id = m.SOURCE_ORG_X_EMPLOYEE_ID
    AND oxe.employee_id = ei.employee_id
    AND oxe.hospital_soid = ei.hospital_soid
    AND oxe.is_del = 0
LEFT JOIN
    ods_win60.organization dept
    ON oxe.org_id = dept.org_id
    AND oxe.hospital_soid = dept.hospital_soid
    AND dept.is_del = 0
LEFT JOIN
    public.value_set emp_type_vs
    ON CAST(ei.employment_type_code AS VARCHAR) = emp_type_vs.value_id
    AND emp_type_vs.is_del = '0'
LEFT JOIN
    public.basedata_organization hos
    ON CAST(ei.hospital_soid AS VARCHAR) = hos.code
    AND hos.is_del = '0'
LEFT JOIN
    public.basedata_organization scope_org
    ON CAST(ei.hospital_soid AS VARCHAR) = scope_org.code
    AND scope_org.is_del = '0'
;

CREATE INDEX idx_stom_qctag_hrc_01_base_key ON tmp.tmp_stom_qctag_hrc_01_base (REPORT_DETAIL_ID, STAT_DATE_AT, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE
    IF EXISTS tmp.tmp_stom_qctag_hrc_99_final;

CREATE TABLE
    tmp.tmp_stom_qctag_hrc_99_final
(
    REPORT_DETAIL_ID varchar(64),
    STAT_DATE_AT varchar(8),
    STAT_TYPE_NO varchar(64),
    STAT_TYPE_NAME varchar(64),
    STAT_SOURCE_NO varchar(64),
    STAT_SOURCE_NAME varchar(64),
    STAT_DAT_VER TIMESTAMP,
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    DENT_DEPT_FLAG varchar(8),
    STOM_DOCTOR_FLAG varchar(8),
    STOM_NURSE_FLAG varchar(8),
    CERT_VALID_FLAG varchar(8),
    CLINIC_DAYS numeric(9,2),
    ON_DUTY_FLAG varchar(8),
    FIXED_DUTY_FLAG varchar(8),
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

INSERT INTO
    tmp.tmp_stom_qctag_hrc_99_final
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
    DENT_DEPT_FLAG,
    STOM_DOCTOR_FLAG,
    STOM_NURSE_FLAG,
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
    b.REPORT_DETAIL_ID,
    b.STAT_DATE_AT,
    b.STAT_TYPE_NO,
    b.STAT_TYPE_NAME,
    b.STAT_SOURCE_NO,
    b.STAT_SOURCE_NAME,
    b.STAT_DAT_VER,
    b.DEPT_ID,
    b.DEPT_NO,
    b.DEPT_NAME,
    b.DENT_DEPT_FLAG,
    b.STOM_DOCTOR_FLAG,
    b.STOM_NURSE_FLAG,
    b.CERT_VALID_FLAG,
    b.CLINIC_DAYS,
    b.ON_DUTY_FLAG,
    b.FIXED_DUTY_FLAG,
    b.CURRENT_STATUS,
    b.HOSPITAL_AREA_ID,
    b.HOSPITAL_AREA_NO,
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
    tmp.tmp_stom_qctag_hrc_01_base b
;

CREATE INDEX idx_stom_qctag_hrc_99_final_key ON tmp.tmp_stom_qctag_hrc_99_final (REPORT_DETAIL_ID, STAT_DATE_AT, SYS_SOID, HOSP_SCOPE_SOID);

INSERT INTO
    public.STOM_QCTAG_HRC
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
    DENT_DEPT_FLAG,
    STOM_DOCTOR_FLAG,
    STOM_NURSE_FLAG,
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
    f.REPORT_DETAIL_ID,
    f.STAT_DATE_AT,
    f.STAT_TYPE_NO,
    f.STAT_TYPE_NAME,
    f.STAT_SOURCE_NO,
    f.STAT_SOURCE_NAME,
    f.STAT_DAT_VER,
    f.DEPT_ID,
    f.DEPT_NO,
    f.DEPT_NAME,
    f.DENT_DEPT_FLAG,
    f.STOM_DOCTOR_FLAG,
    f.STOM_NURSE_FLAG,
    f.CERT_VALID_FLAG,
    f.CLINIC_DAYS,
    f.ON_DUTY_FLAG,
    f.FIXED_DUTY_FLAG,
    f.CURRENT_STATUS,
    f.HOSPITAL_AREA_ID,
    f.HOSPITAL_AREA_NO,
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
    tmp.tmp_stom_qctag_hrc_99_final f
;

