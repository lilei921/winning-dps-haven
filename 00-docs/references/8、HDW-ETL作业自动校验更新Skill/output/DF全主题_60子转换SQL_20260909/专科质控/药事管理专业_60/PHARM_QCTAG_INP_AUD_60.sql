-- group: QC-药事管理
-- job_id: PHARM_QCTAG_INP_AUD
-- job_name: PHARM_QCTAG_INP_AUD
-- job_update_time: 2026-08-11 00:00:00
-- exported_at: 2026-08-11T00:00:00
-- ============================================================
-- PHARM_QCTAG_INP_AUD 药事管理_住院医嘱审核 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_AUD
-- 源库: ods_ys (药事系统)
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量，flag 字段按 98175=是、98176=否 输出，不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_aud_dedup;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_aud_dedup (
    AUTOID INTEGER,
    ADMINID VARCHAR(36),
    PRESNO VARCHAR(64),
    ADMNO VARCHAR(64),
    RN BIGINT
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_aud_dedup (
    AUTOID,
    ADMINID,
    PRESNO,
    ADMNO,
    RN
  )
SELECT
  hcai.autoid AS AUTOID,
  hcpi.adminid AS ADMINID,
  hcpi.presno AS PRESNO,
  hcpi.admno AS ADMNO,
  ROW_NUMBER() OVER (
    PARTITION BY
      hcpi.admno,
      hcpi.presno
    ORDER BY
      hcai.autoid DESC
  ) AS RN
FROM
  ods_ys.hos_clientadmissionip hcai
  INNER JOIN ods_ys.hos_clientprescriptionip hcpi ON hcai.id = hcpi.adminid
  AND hcpi.isnew = 1;

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_aud_main;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_aud_main (
    CLI_ORDER_ITEM_ID VARCHAR(128),
    CLI_ORDER_ID VARCHAR(64),
    ENCOUNTER_ID VARCHAR(64),
    HOSP_CODE INTEGER,
    SYS_SOID VARCHAR(64)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_aud_main (
    CLI_ORDER_ITEM_ID,
    CLI_ORDER_ID,
    ENCOUNTER_ID,
    HOSP_CODE,
    SYS_SOID
  )
SELECT
  DISTINCT CAST(hcai.autoid AS VARCHAR) || '-' || hcpi.presno || '-' || d.ordinal || '-' || d.code AS CLI_ORDER_ITEM_ID,
  hcpi.presno AS CLI_ORDER_ID,
  hcpi.admno AS ENCOUNTER_ID,
  hcai.hospcode AS HOSP_CODE,
  'WIN60' AS SYS_SOID
FROM
  tmp.tmp_pharm_qctag_inp_aud_dedup dd
  INNER JOIN ods_ys.hos_clientadmissionip hcai ON hcai.autoid = dd.autoid
  INNER JOIN ods_ys.hos_clientprescriptionip hcpi ON hcpi.adminid = dd.adminid
  AND hcpi.presno = dd.presno
  AND hcpi.isnew = 1
  INNER JOIN ods_ys.hos_clientdrugip d ON d.adminid = hcpi.adminid
  AND d.presno = hcpi.presno
WHERE
  dd.rn = 1
  AND (
    hcai.lake_modified_at >= ${TIMESTAMP}
    OR hcpi.lake_modified_at >= ${TIMESTAMP}
    OR d.lake_modified_at >= ${TIMESTAMP}
  )
UNION
SELECT
  DISTINCT CAST(hcai.autoid AS VARCHAR) || '-' || hcpi.presno || '-' || d.ordinal || '-' || d.code AS CLI_ORDER_ITEM_ID,
  hcpi.presno AS CLI_ORDER_ID,
  hcpi.admno AS ENCOUNTER_ID,
  hcai.hospcode AS HOSP_CODE,
  'WIN60' AS SYS_SOID
FROM
  tmp.tmp_pharm_qctag_inp_aud_dedup dd
  INNER JOIN ods_ys.hos_clientadmissionip hcai ON hcai.autoid = dd.autoid
  INNER JOIN ods_ys.hos_clientprescriptionip hcpi ON hcpi.adminid = dd.adminid
  AND hcpi.presno = dd.presno
  AND hcpi.isnew = 1
  INNER JOIN ods_ys.hos_clientdrugip d ON d.adminid = hcpi.adminid
  AND d.presno = hcpi.presno
  LEFT JOIN ods_ys.cr_prescriptionstatusip cr ON cr.admno = hcpi.admno
  AND cr.presno = hcpi.presno
WHERE
  dd.rn = 1
  AND (
    hcai.lake_modified_at >= ${TIMESTAMP}
    OR hcpi.lake_modified_at >= ${TIMESTAMP}
    OR d.lake_modified_at >= ${TIMESTAMP}
    OR cr.lake_modified_at >= ${TIMESTAMP}
  )
UNION
SELECT
  DISTINCT CAST(hcai.autoid AS VARCHAR) || '-' || hcpi.presno || '-' || d.ordinal || '-' || d.code AS CLI_ORDER_ITEM_ID,
  hcpi.presno AS CLI_ORDER_ID,
  hcpi.admno AS ENCOUNTER_ID,
  hcai.hospcode AS HOSP_CODE,
  'WIN60' AS SYS_SOID
FROM
  tmp.tmp_pharm_qctag_inp_aud_dedup dd
  INNER JOIN ods_ys.hos_clientadmissionip hcai ON hcai.autoid = dd.autoid
  INNER JOIN ods_ys.hos_clientprescriptionip hcpi ON hcpi.adminid = dd.adminid
  AND hcpi.presno = dd.presno
  AND hcpi.isnew = 1
  INNER JOIN ods_ys.hos_clientdrugip d ON d.adminid = hcpi.adminid
  AND d.presno = hcpi.presno
  LEFT JOIN ods_ys.sys_user su ON su.id = hcpi.userid
WHERE
  dd.rn = 1
  AND (
    hcai.lake_modified_at >= ${TIMESTAMP}
    OR hcpi.lake_modified_at >= ${TIMESTAMP}
    OR d.lake_modified_at >= ${TIMESTAMP}
    OR su.lake_modified_at >= ${TIMESTAMP}
  );

CREATE INDEX idx_tmp_pharm_qctag_inp_aud_main_key ON tmp.tmp_pharm_qctag_inp_aud_main (CLI_ORDER_ITEM_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_aud_00_base;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_aud_00_base (
    CLI_ORDER_ITEM_ID VARCHAR(128),
    CLI_ORDER_ID VARCHAR(64),
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_TYPE_CODE VARCHAR(64),
    PERSON_ID VARCHAR(64),
    FULL_NAME VARCHAR(128),
    BIRTH_DATE DATE,
    GENDER_CODE VARCHAR(64),
    GENDER_NAME_SRC VARCHAR(128),
    PRESCRIBED_AT TIMESTAMP,
    RECIPE_DOC_BY_NO VARCHAR(64),
    RECIPE_DOC_BY_NAME VARCHAR(128),
    RECIPE_DEPT_NO VARCHAR(32),
    RECIPE_DEPT_NAME VARCHAR(64),
    AUDIT_BY_USERID INTEGER,
    AUDIT_AT_AUDITDATE TIMESTAMP,
    STAT_DATE TIMESTAMP,
    MED_TYPE_CODE VARCHAR(64),
    MEDICINE_PRIMARY_NO VARCHAR(64),
    MEDICINE_NAME VARCHAR(128),
    ABX_PROPHY_FLAG VARCHAR(8),
    INFUSION_FLAG VARCHAR(8),
    PIV_FLAG VARCHAR(8),
    MOD_PIV_FLAG VARCHAR(8),
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_aud_00_base (
    CLI_ORDER_ITEM_ID,
    CLI_ORDER_ID,
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    GENDER_CODE,
    GENDER_NAME_SRC,
    PRESCRIBED_AT,
    RECIPE_DOC_BY_NO,
    RECIPE_DOC_BY_NAME,
    RECIPE_DEPT_NO,
    RECIPE_DEPT_NAME,
    AUDIT_BY_USERID,
    AUDIT_AT_AUDITDATE,
    STAT_DATE,
    MED_TYPE_CODE,
    MEDICINE_PRIMARY_NO,
    MEDICINE_NAME,
    ABX_PROPHY_FLAG,
    INFUSION_FLAG,
    PIV_FLAG,
    MOD_PIV_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    SYS_SOID,
    IS_DEL
  )
SELECT
  m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
  m.CLI_ORDER_ID AS CLI_ORDER_ID,
  m.ENCOUNTER_ID AS ENCOUNTER_ID,
  '145235' AS ENCOUNTER_TYPE_CODE,
  CAST(hcai.patid AS VARCHAR) AS PERSON_ID,
  CAST(hcai.name AS VARCHAR) AS FULL_NAME,
  CAST(hcai.birthdate AS DATE) AS BIRTH_DATE,
  CASE
    hcai.gender
    WHEN '男' THEN '50602'
    WHEN '女' THEN '50603'
    ELSE '50604'
  END AS GENDER_CODE,
  CAST(hcai.gender AS VARCHAR) AS GENDER_NAME_SRC,
  hcai.submittime AS PRESCRIBED_AT,
  CAST(hcpi.doctorcode AS VARCHAR) AS RECIPE_DOC_BY_NO,
  CAST(hcpi.doctorname AS VARCHAR) AS RECIPE_DOC_BY_NAME,
  CAST(hcpi.deptcode AS VARCHAR) AS RECIPE_DEPT_NO,
  CAST(hcpi.deptname AS VARCHAR) AS RECIPE_DEPT_NAME,
  hcpi.userid AS AUDIT_BY_USERID,
  hcai.submittime AS STAT_DATE,
  CASE
    hcpi.type
    WHEN 'H' THEN '98365'
    ELSE '98363'
  END AS MED_TYPE_CODE,
  CAST(d.code AS VARCHAR) AS MEDICINE_PRIMARY_NO,
  CAST(d.name AS VARCHAR) AS MEDICINE_NAME,
  CASE
    WHEN COALESCE(d.purpose, 0) = 1 THEN '98175'
    ELSE '98176'
  END AS ABX_PROPHY_FLAG,
  CASE
    WHEN COALESCE(CAST(d.adminroute AS VARCHAR), '') LIKE '%静%'
    OR COALESCE(CAST(d.ivunit AS VARCHAR), '') <> '' THEN '98175'
    ELSE '98176'
  END AS INFUSION_FLAG,
  CASE
    WHEN COALESCE(hcpi.istogo, 0) = 1 THEN '98175'
    ELSE '98176'
  END AS PIV_FLAG,
  CASE
    WHEN COALESCE(hcpi.ismodifypresc, 0) = 1 THEN '98175'
    ELSE '98176'
  END AS MOD_PIV_FLAG,
  CASE
    WHEN COALESCE(hcpi.deleted, 0) = 1 THEN '2'
    ELSE '1'
  END AS CURRENT_STATUS,
  CAST(hcai.hospcode AS VARCHAR) AS HOSPITAL_AREA_NO,
  CAST(hcai.hospcode AS VARCHAR) AS HOSP_SCOPE_SOID,
  m.SYS_SOID AS SYS_SOID,
  CAST(
    CASE
      WHEN COALESCE(hcpi.deleted, 0) = 1 THEN 1
      ELSE 0
    END AS SMALLINT
  ) AS IS_DEL
FROM
  tmp.tmp_pharm_qctag_inp_aud_main m
  INNER JOIN ods_ys.hos_clientprescriptionip hcpi ON hcpi.presno = m.CLI_ORDER_ID
  AND hcpi.admno = m.ENCOUNTER_ID
  AND hcpi.isnew = 1
  INNER JOIN ods_ys.hos_clientadmissionip hcai ON hcai.id = hcpi.adminid
  INNER JOIN ods_ys.hos_clientdrugip d ON d.adminid = hcpi.adminid
  AND d.presno = hcpi.presno
WHERE
  CAST(hcai.autoid AS VARCHAR) || '-' || hcpi.presno || '-' || d.ordinal || '-' || d.code = m.CLI_ORDER_ITEM_ID;

CREATE INDEX idx_tmp_pharm_qctag_inp_aud_00_base_key ON tmp.tmp_pharm_qctag_inp_aud_00_base (CLI_ORDER_ITEM_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_aud_99_final;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_aud_99_final (
    CLI_ORDER_ITEM_ID VARCHAR(64),
    CLI_ORDER_ID VARCHAR(64),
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
    PRESCRIBED_AT TIMESTAMP,
    RECIPE_DOC_BY VARCHAR(64),
    RECIPE_DOC_BY_NO VARCHAR(64),
    RECIPE_DOC_BY_NAME VARCHAR(128),
    RECIPE_DEPT_ID VARCHAR(64),
    RECIPE_DEPT_NO VARCHAR(32),
    RECIPE_DEPT_NAME VARCHAR(64),
    AUDIT_BY VARCHAR(64),
    AUDIT_BY_NO VARCHAR(64),
    AUDIT_BY_NAME VARCHAR(128),
    AUDIT_AT TIMESTAMP,
    STAT_DATE TIMESTAMP,
    MED_TYPE_CODE VARCHAR(64),
    MED_TYPE_NO VARCHAR(64),
    MED_TYPE_NAME VARCHAR(128),
    MEDICINE_ID VARCHAR(64),
    MEDICINE_PRIMARY_NO VARCHAR(64),
    MEDICINE_NAME VARCHAR(128),
    PRE_CHARGE_AUDIT_FLAG VARCHAR(8),
    ABX_PROPHY_FLAG VARCHAR(8),
    ABX_PROPHY_HOURS NUMERIC(9,2),
    INFUSION_FLAG VARCHAR(8),
    PIV_FLAG VARCHAR(8),
    MOD_PIV_FLAG VARCHAR(8),
    CURRENT_STATUS VARCHAR(64),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_aud_99_final (
    CLI_ORDER_ITEM_ID,
    CLI_ORDER_ID,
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
    PRESCRIBED_AT,
    RECIPE_DOC_BY,
    RECIPE_DOC_BY_NO,
    RECIPE_DOC_BY_NAME,
    RECIPE_DEPT_ID,
    RECIPE_DEPT_NO,
    RECIPE_DEPT_NAME,
    AUDIT_BY,
    AUDIT_BY_NO,
    AUDIT_BY_NAME,
    AUDIT_AT,
    STAT_DATE,
    MED_TYPE_CODE,
    MED_TYPE_NO,
    MED_TYPE_NAME,
    MEDICINE_ID,
    MEDICINE_PRIMARY_NO,
    MEDICINE_NAME,
    PRE_CHARGE_AUDIT_FLAG,
    ABX_PROPHY_FLAG,
    ABX_PROPHY_HOURS,
    INFUSION_FLAG,
    PIV_FLAG,
    MOD_PIV_FLAG,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT
  )
SELECT
  b.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
  b.CLI_ORDER_ID AS CLI_ORDER_ID,
  b.ENCOUNTER_ID AS ENCOUNTER_ID,
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
  b.PERSON_ID AS PERSON_ID,
  b.FULL_NAME AS FULL_NAME,
  b.BIRTH_DATE AS BIRTH_DATE,
  b.GENDER_CODE AS GENDER_CODE,
  gender_vs.value_no AS GENDER_NO,
  gender_vs.value_desc AS GENDER_NAME,
  b.PRESCRIBED_AT AS PRESCRIBED_AT,
  ''::VARCHAR(64) AS RECIPE_DOC_BY,
  b.RECIPE_DOC_BY_NO AS RECIPE_DOC_BY_NO,
  b.RECIPE_DOC_BY_NAME AS RECIPE_DOC_BY_NAME,
  ''::VARCHAR(64) AS RECIPE_DEPT_ID,
  b.RECIPE_DEPT_NO AS RECIPE_DEPT_NO,
  b.RECIPE_DEPT_NAME AS RECIPE_DEPT_NAME,
  ''::VARCHAR(64) AS AUDIT_BY,
  COALESCE(CAST(su.username AS VARCHAR), ''::VARCHAR(64)) AS AUDIT_BY_NO,
  COALESCE(CAST(su.name AS VARCHAR), ''::VARCHAR(128)) AS AUDIT_BY_NAME,
  CASE
    WHEN cr.auditdate > b.PRESCRIBED_AT THEN cr.auditdate
    ELSE b.PRESCRIBED_AT
  END AS AUDIT_AT,
  b.STAT_DATE AS STAT_DATE,
  b.MED_TYPE_CODE AS MED_TYPE_CODE,
  b.MED_TYPE_CODE AS MED_TYPE_NO,
  CASE
    b.MED_TYPE_CODE
    WHEN '98365' THEN '中草药'
    ELSE '西药'
  END AS MED_TYPE_NAME,
  ''::VARCHAR(64) AS MEDICINE_ID,
  b.MEDICINE_PRIMARY_NO AS MEDICINE_PRIMARY_NO,
  b.MEDICINE_NAME AS MEDICINE_NAME,
  '98175' AS PRE_CHARGE_AUDIT_FLAG,
  b.ABX_PROPHY_FLAG AS ABX_PROPHY_FLAG,
  CAST(0 AS NUMERIC(9,2)) AS ABX_PROPHY_HOURS,
  b.INFUSION_FLAG AS INFUSION_FLAG,
  b.PIV_FLAG AS PIV_FLAG,
  b.MOD_PIV_FLAG AS MOD_PIV_FLAG,
  b.CURRENT_STATUS AS CURRENT_STATUS,
  ''::VARCHAR(64) AS HOSPITAL_AREA_ID,
  b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
  ''::VARCHAR(64) AS HOSPITAL_SOID,
  b.SYS_SOID AS SYS_SOID,
  b.IS_DEL AS IS_DEL,
  NOW() AS CREATED_AT,
  NOW() AS MODIFIED_AT
FROM
  tmp.tmp_pharm_qctag_inp_aud_00_base b
  LEFT JOIN ods_ys.cr_prescriptionstatusip cr ON cr.admno = b.ENCOUNTER_ID
  AND cr.presno = b.CLI_ORDER_ID
  LEFT JOIN ods_ys.sys_user su ON su.id = b.AUDIT_BY_USERID
  LEFT JOIN public.value_set enc_type_vs ON CAST(b.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
  LEFT JOIN public.value_set gender_vs ON CAST(b.gender_code AS VARCHAR) = gender_vs.value_id;

CREATE INDEX idx_tmp_pharm_qctag_inp_aud_99_final_key ON tmp.tmp_pharm_qctag_inp_aud_99_final (CLI_ORDER_ITEM_ID);

-- 增量删除目标表
DELETE FROM
  public.PHARM_QCTAG_INP_AUD AS t USING tmp.tmp_pharm_qctag_inp_aud_99_final AS f
WHERE
  t.CLI_ORDER_ITEM_ID = f.CLI_ORDER_ITEM_ID
  AND t.SYS_SOID = f.SYS_SOID;

INSERT INTO
  public.PHARM_QCTAG_INP_AUD (
    CLI_ORDER_ITEM_ID,
    -- 医嘱明细标识 由autoid-presno-ordinal-code拼接
    CLI_ORDER_ID,
    -- 医嘱标识 处方号presno
    ENCOUNTER_ID,
    -- 就诊标识 住院就诊号admno
    ENCOUNTER_TYPE_CODE,
    -- 就诊类型代码 145235:住院
    ENCOUNTER_TYPE_NO,
    -- 就诊类型编码 取值集
    ENCOUNTER_TYPE_NAME,
    -- 就诊类型名称 取值集
    PERSON_ID,
    -- 患者标识 patid
    FULL_NAME,
    -- 姓名
    BIRTH_DATE,
    -- 出生日期
    GENDER_CODE,
    -- 性别代码 50602:男 50603:女 50604:未知
    GENDER_NO,
    -- 性别编码 取值集
    GENDER_NAME,
    -- 性别名称 取值集
    PRESCRIBED_AT,
    -- 开嘱时间 submittime
    RECIPE_DOC_BY,
    -- 开方医生标识 源系统无员工ID
    RECIPE_DOC_BY_NO,
    -- 开方医生工号 doctorcode
    RECIPE_DOC_BY_NAME,
    -- 开方医生姓名
    RECIPE_DEPT_ID,
    -- 开方科室标识 源系统无科室ID
    RECIPE_DEPT_NO,
    -- 开方科室编码 deptcode
    RECIPE_DEPT_NAME,
    -- 开方科室名称
    AUDIT_BY,
    -- 审核人标识 源系统无员工ID
    AUDIT_BY_NO,
    -- 审核人工号 sys_user.username
    AUDIT_BY_NAME,
    -- 审核人姓名 sys_user.name
    AUDIT_AT,
    -- 审核时间 取审核时间与开嘱时间较晚者
    STAT_DATE,
    -- 统计时间 submittime
    MED_TYPE_CODE,
    -- 药品类型代码 98363:西药 98365:中草药
    MED_TYPE_NO,
    -- 药品类型编码 与代码一致
    MED_TYPE_NAME,
    -- 药品类型名称
    MEDICINE_ID,
    -- 药品标识 源系统无药品ID
    MEDICINE_PRIMARY_NO,
    -- 药品主编码 d.code
    MEDICINE_NAME,
    -- 药品名称
    PRE_CHARGE_AUDIT_FLAG,
    -- 预收费审核标志 98175:是 98176:否
    ABX_PROPHY_FLAG,
    -- 抗菌药预防使用标志 98175:是 98176:否
    ABX_PROPHY_HOURS,
    -- 抗菌药预防使用时长 单位小时 默认0
    INFUSION_FLAG,
    -- 输液标志 98175:是 98176:否 给药途径含静或ivunit非空
    PIV_FLAG,
    -- 静配医嘱标志 98175:是 98176:否 istogo=1
    MOD_PIV_FLAG,
    -- 医师同意修改静配医嘱标志 98175:是 98176:否 ismodifypresc=1
    CURRENT_STATUS,
    -- 当前记录状态 1:启用 2:停用
    HOSPITAL_AREA_ID,
    -- 院区标识 源系统无院区ID
    HOSPITAL_AREA_NO,
    -- 院区编码 hospcode
    HOSP_SCOPE_SOID,
    -- 医疗机构SOID hospcode
    HOSPITAL_SOID,
    -- 医院SOID 源系统无映射
    SYS_SOID,
    -- 系统SOID WIN60
    IS_DEL,
    -- 逻辑删除 deleted=1为删除
    CREATED_AT,
    -- 创建时间
    MODIFIED_AT -- 最后修改时间
  )
SELECT
  f.CLI_ORDER_ITEM_ID,
  -- 医嘱明细标识 由autoid-presno-ordinal-code拼接
  f.CLI_ORDER_ID,
  -- 医嘱标识 处方号presno
  f.ENCOUNTER_ID,
  -- 就诊标识 住院就诊号admno
  f.ENCOUNTER_TYPE_CODE,
  -- 就诊类型代码 145235:住院
  f.ENCOUNTER_TYPE_NO,
  -- 就诊类型编码 取值集
  f.ENCOUNTER_TYPE_NAME,
  -- 就诊类型名称 取值集
  f.PERSON_ID,
  -- 患者标识 patid
  f.FULL_NAME,
  -- 姓名
  f.BIRTH_DATE,
  -- 出生日期
  f.GENDER_CODE,
  -- 性别代码 50602:男 50603:女 50604:未知
  f.GENDER_NO,
  -- 性别编码 取值集
  f.GENDER_NAME,
  -- 性别名称 取值集
  f.PRESCRIBED_AT,
  -- 开嘱时间 submittime
  f.RECIPE_DOC_BY,
  -- 开方医生标识 源系统无员工ID
  f.RECIPE_DOC_BY_NO,
  -- 开方医生工号 doctorcode
  f.RECIPE_DOC_BY_NAME,
  -- 开方医生姓名
  f.RECIPE_DEPT_ID,
  -- 开方科室标识 源系统无科室ID
  f.RECIPE_DEPT_NO,
  -- 开方科室编码 deptcode
  f.RECIPE_DEPT_NAME,
  -- 开方科室名称
  f.AUDIT_BY,
  -- 审核人标识 源系统无员工ID
  f.AUDIT_BY_NO,
  -- 审核人工号 sys_user.username
  f.AUDIT_BY_NAME,
  -- 审核人姓名 sys_user.name
  f.AUDIT_AT,
  -- 审核时间 取审核时间与开嘱时间较晚者
  f.STAT_DATE,
  -- 统计时间 submittime
  f.MED_TYPE_CODE,
  -- 药品类型代码 98363:西药 98365:中草药
  f.MED_TYPE_NO,
  -- 药品类型编码 与代码一致
  f.MED_TYPE_NAME,
  -- 药品类型名称
  f.MEDICINE_ID,
  -- 药品标识 源系统无药品ID
  f.MEDICINE_PRIMARY_NO,
  -- 药品主编码 d.code
  f.MEDICINE_NAME,
  -- 药品名称
  f.PRE_CHARGE_AUDIT_FLAG,
  -- 预收费审核标志 98175:是 98176:否
  f.ABX_PROPHY_FLAG,
  -- 抗菌药预防使用标志 98175:是 98176:否
  f.ABX_PROPHY_HOURS,
  -- 抗菌药预防使用时长 单位小时 默认0
  f.INFUSION_FLAG,
  -- 输液标志 98175:是 98176:否 给药途径含静或ivunit非空
  f.PIV_FLAG,
  -- 静配医嘱标志 98175:是 98176:否 istogo=1
  f.MOD_PIV_FLAG,
  -- 医师同意修改静配医嘱标志 98175:是 98176:否 ismodifypresc=1
  f.CURRENT_STATUS,
  -- 当前记录状态 1:启用 2:停用
  f.HOSPITAL_AREA_ID,
  -- 院区标识 源系统无院区ID
  f.HOSPITAL_AREA_NO,
  -- 院区编码 hospcode
  f.HOSP_SCOPE_SOID,
  -- 医疗机构SOID hospcode
  f.HOSPITAL_SOID,
  -- 医院SOID 源系统无映射
  f.SYS_SOID,
  -- 系统SOID WIN60
  f.IS_DEL,
  -- 逻辑删除 deleted=1为删除
  f.CREATED_AT,
  -- 创建时间
  f.MODIFIED_AT -- 最后修改时间
FROM
  tmp.tmp_pharm_qctag_inp_aud_99_final AS f;

