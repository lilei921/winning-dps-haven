-- ============================================================
-- PHARM_QCTAG_INP_REVW 药事管理 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_REVW
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- ------------------------------------------------------------
-- 0. 主临时表：捕获住院药学点评增量 key
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_revw_main;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_revw_main (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC VARCHAR(64),
    HOSP_CODE VARCHAR(64),
    HOSP_GROUP VARCHAR(64),
    SYS_SOID VARCHAR(64)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_revw_main (
    ENCOUNTER_ID,
    ENCOUNTER_ID_SRC,
    HOSP_CODE,
    HOSP_GROUP,
    SYS_SOID
  )
SELECT DISTINCT
  CAST(a.admno AS VARCHAR) AS ENCOUNTER_ID,
  a.admno AS ENCOUNTER_ID_SRC,
  CAST(a.hospcode AS VARCHAR) AS HOSP_CODE,
  CAST(a.hospgroup AS VARCHAR) AS HOSP_GROUP,
  'USS_WINNING' AS SYS_SOID
FROM
  ods_ys.hos_dpcontentdetail_ip a
WHERE
  a.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT DISTINCT
  CAST(a.admno AS VARCHAR) AS ENCOUNTER_ID,
  a.admno AS ENCOUNTER_ID_SRC,
  CAST(a.hospcode AS VARCHAR) AS HOSP_CODE,
  CAST(a.hospgroup AS VARCHAR) AS HOSP_GROUP,
  'USS_WINNING' AS SYS_SOID
FROM
  ods_ys.hos_dpcontentdetail_ip a
  INNER JOIN ods_ys.hos_dpstat b ON a.admno = b.admno
WHERE
  b.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT DISTINCT
  CAST(a.admno AS VARCHAR) AS ENCOUNTER_ID,
  a.admno AS ENCOUNTER_ID_SRC,
  CAST(a.hospcode AS VARCHAR) AS HOSP_CODE,
  CAST(a.hospgroup AS VARCHAR) AS HOSP_GROUP,
  'USS_WINNING' AS SYS_SOID
FROM
  ods_ys.hos_dpcontentdetail_ip a
  INNER JOIN ods_ys.hos_rndrugattr c ON a.drugcode = c.drugcode
WHERE
  c.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT DISTINCT
  CAST(a.admno AS VARCHAR) AS ENCOUNTER_ID,
  a.admno AS ENCOUNTER_ID_SRC,
  CAST(a.hospcode AS VARCHAR) AS HOSP_CODE,
  CAST(a.hospgroup AS VARCHAR) AS HOSP_GROUP,
  'USS_WINNING' AS SYS_SOID
FROM
  ods_ys.hos_dpcontentdetail_ip a
  INNER JOIN ods_ys.hos_rndrugattr c ON a.drugcode = c.drugcode
  INNER JOIN ods_ys.hos_drugattrmain d ON c.drugattrid = d.id
WHERE
  d.lake_modified_at >= ${TIMESTAMP};

CREATE INDEX idx_tmp_pharm_qctag_inp_revw_main_key
  ON tmp.tmp_pharm_qctag_inp_revw_main (ENCOUNTER_ID, SYS_SOID);

-- ------------------------------------------------------------
-- 1. 原始点评明细：按就诊取最新出院时间记录，物化性别代码用于字典关联
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_revw_00_detail;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_revw_00_detail (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC VARCHAR(64),
    PERSON_ID VARCHAR(64),
    FULL_NAME VARCHAR(128),
    BIRTH_DATE DATE,
    GENDER_CODE VARCHAR(64),
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    DISCHARGE_AT TIMESTAMP,
    MRN VARCHAR(24),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    CREATED_AT TIMESTAMP
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_revw_00_detail (
    ENCOUNTER_ID,
    ENCOUNTER_ID_SRC,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    GENDER_CODE,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    DISCHARGE_AT,
    MRN,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    CREATED_AT
  )
SELECT DISTINCT ON (m.ENCOUNTER_ID)
  m.ENCOUNTER_ID AS ENCOUNTER_ID,
  m.ENCOUNTER_ID_SRC AS ENCOUNTER_ID_SRC,
  CAST(a.patid AS VARCHAR) AS PERSON_ID,
  CAST(a.patname AS VARCHAR) AS FULL_NAME,
  CAST(a.dob AS DATE) AS BIRTH_DATE,
  CASE
    WHEN a.gender = '1' THEN '50602'
    WHEN a.gender = '2' THEN '50603'
    ELSE '50601'
  END AS GENDER_CODE,
  CAST(a.indeptcode AS VARCHAR) AS DEPT_ID,
  CAST(a.indeptcode AS VARCHAR) AS DEPT_NO,
  CAST(a.indeptname AS VARCHAR) AS DEPT_NAME,
  CAST(a.attenddoctcode AS VARCHAR) AS DOCTOR_ID,
  CAST(a.attenddoctcode AS VARCHAR) AS DOCTOR_NO,
  CAST(a.attenddoctname AS VARCHAR) AS DOCTOR_NAME,
  a.cytime AS DISCHARGE_AT,
  CAST(a.mrn AS VARCHAR) AS MRN,
  CAST(a.hospgroup AS VARCHAR) AS HOSPITAL_AREA_ID,
  CAST(a.hospcode AS VARCHAR) AS HOSPITAL_AREA_NO,
  a.createdtime AS CREATED_AT
FROM
  tmp.tmp_pharm_qctag_inp_revw_main m
  INNER JOIN ods_ys.hos_dpcontentdetail_ip a ON m.ENCOUNTER_ID_SRC = a.admno
WHERE
  COALESCE(a.lake_del_flag, 0) = 0
ORDER BY
  m.ENCOUNTER_ID,
  a.cytime DESC;

CREATE INDEX idx_tmp_pharm_qctag_inp_revw_00_detail_key
  ON tmp.tmp_pharm_qctag_inp_revw_00_detail (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- 1b. 基础信息：关联性别字典取性别编号和名称
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_revw_01_base;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_revw_01_base (
    ENCOUNTER_ID VARCHAR(64),
    PERSON_ID VARCHAR(64),
    FULL_NAME VARCHAR(128),
    BIRTH_DATE DATE,
    GENDER_CODE VARCHAR(64),
    GENDER_NO VARCHAR(64),
    GENDER_NAME VARCHAR(128),
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    DISCHARGE_AT TIMESTAMP,
    STAT_DATE TIMESTAMP,
    MRN VARCHAR(24),
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    CREATED_AT TIMESTAMP
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_revw_01_base (
    ENCOUNTER_ID,
    PERSON_ID,
    FULL_NAME,
    BIRTH_DATE,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    DISCHARGE_AT,
    STAT_DATE,
    MRN,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    CREATED_AT
  )
SELECT
  d.ENCOUNTER_ID AS ENCOUNTER_ID,
  d.PERSON_ID AS PERSON_ID,
  d.FULL_NAME AS FULL_NAME,
  d.BIRTH_DATE AS BIRTH_DATE,
  d.GENDER_CODE AS GENDER_CODE,
  gender_vs.value_no AS GENDER_NO,
  gender_vs.value_desc AS GENDER_NAME,
  d.DEPT_ID AS DEPT_ID,
  d.DEPT_NO AS DEPT_NO,
  d.DEPT_NAME AS DEPT_NAME,
  d.DOCTOR_ID AS DOCTOR_ID,
  d.DOCTOR_NO AS DOCTOR_NO,
  d.DOCTOR_NAME AS DOCTOR_NAME,
  d.DISCHARGE_AT AS DISCHARGE_AT,
  now() AS STAT_DATE,
  d.MRN AS MRN,
  d.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
  d.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
  d.HOSPITAL_AREA_NO AS HOSP_SCOPE_SOID,
  d.HOSPITAL_AREA_NO AS HOSPITAL_SOID,
  'USS_WINNING' AS SYS_SOID,
  d.CREATED_AT AS CREATED_AT
FROM
  tmp.tmp_pharm_qctag_inp_revw_00_detail d
  LEFT JOIN public.value_set gender_vs ON CAST(d.GENDER_CODE AS VARCHAR) = gender_vs.value_id;

CREATE INDEX idx_tmp_pharm_qctag_inp_revw_01_base_key
  ON tmp.tmp_pharm_qctag_inp_revw_01_base (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- 2. 标志位：就诊级聚合点评结果与药品属性
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_revw_02_flags;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_revw_02_flags (
    ENCOUNTER_ID VARCHAR(64),
    DRUG_USE_FLAG VARCHAR(8),
    REVIEWED_FLAG VARCHAR(8),
    REASONABLE_FLAG VARCHAR(8),
    KEY_DRUG_MON_FLAG VARCHAR(8),
    KEY_DRUG_REVW_FLAG VARCHAR(8),
    KEY_DRUG_RSBL_FLAG VARCHAR(8),
    IVF_FLAG VARCHAR(8),
    IVPUMP_FLAG VARCHAR(8),
    AB_FLAG VARCHAR(8),
    NON_OP_PAT_FLAG VARCHAR(8),
    AB_INJ_IV_FLAG VARCHAR(8),
    TCM_INJ_IV_FLAG VARCHAR(8),
    PPI_INJ_IV_FLAG VARCHAR(8),
    PN_USE_FLAG VARCHAR(8),
    PN_SINGLE_VIAL_FLAG VARCHAR(8),
    ANTIEM_INJ_IV_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_revw_02_flags (
    ENCOUNTER_ID,
    DRUG_USE_FLAG,
    REVIEWED_FLAG,
    REASONABLE_FLAG,
    KEY_DRUG_MON_FLAG,
    KEY_DRUG_REVW_FLAG,
    KEY_DRUG_RSBL_FLAG,
    IVF_FLAG,
    IVPUMP_FLAG,
    AB_FLAG,
    NON_OP_PAT_FLAG,
    AB_INJ_IV_FLAG,
    TCM_INJ_IV_FLAG,
    PPI_INJ_IV_FLAG,
    PN_USE_FLAG,
    PN_SINGLE_VIAL_FLAG,
    ANTIEM_INJ_IV_FLAG
  )
SELECT
  m.ENCOUNTER_ID AS ENCOUNTER_ID,
  CASE
    WHEN MAX(COALESCE(a.inhosdrugcost, 0)) > 0 THEN '98175'
    ELSE '98176'
  END AS DRUG_USE_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN b.blresult IS NOT NULL THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS REVIEWED_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN b.blresult = 0 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98176'
    WHEN MAX(
      CASE
        WHEN b.blresult = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS REASONABLE_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN (d.issys = 1 AND d.sysid = 12)
          OR COALESCE(d.name, '') LIKE '%重点监控药品%' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS KEY_DRUG_MON_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN (
          (d.issys = 1 AND d.sysid = 12)
          OR COALESCE(d.name, '') LIKE '%重点监控药品%'
        )
        AND b.result IS NOT NULL THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS KEY_DRUG_REVW_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN (
          (d.issys = 1 AND d.sysid = 12)
          OR COALESCE(d.name, '') LIKE '%重点监控药品%'
        )
        AND b.result = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS KEY_DRUG_RSBL_FLAG,
  CASE
    WHEN MAX(COALESCE(a.presjmsytype, 0)) = 1 THEN '98175'
    ELSE '98176'
  END AS IVF_FLAG,
  CASE
    WHEN MAX(COALESCE(a.presjmsytype, 0)) = 1 THEN '98175'
    ELSE '98176'
  END AS IVPUMP_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(a.preskj, false) = true THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AB_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(a.isoper, false) = false THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS NON_OP_PAT_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(a.preskj, false) = true
          AND COALESCE(a.presjmsytype, 0) = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AB_INJ_IV_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(b.iszsj, 0) = 1
          AND COALESCE(a.presjmsytype, 0) = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS TCM_INJ_IV_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(a.drugname, '') ~ '奥美拉唑|泮托拉唑|兰索拉唑|雷贝拉唑|埃索美拉唑|艾司奥美拉唑|泮托|质子泵'
          AND COALESCE(a.presjmsytype, 0) = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS PPI_INJ_IV_FLAG,
  CASE
    WHEN MAX(COALESCE(a.istpn, 0)) = 1 THEN '98175'
    ELSE '98176'
  END AS PN_USE_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(a.istpn, 0) = 1
          AND COALESCE(a.presjmsytype, 0) = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS PN_SINGLE_VIAL_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(a.drugname, '') ~ '昂丹司琼|格拉司琼|托烷司琼|帕洛诺司琼|甲氧氯普胺|胃复安|雷莫司琼|阿扎司琼|止吐'
          AND COALESCE(a.presjmsytype, 0) = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS ANTIEM_INJ_IV_FLAG
FROM
  tmp.tmp_pharm_qctag_inp_revw_main m
  INNER JOIN ods_ys.hos_dpcontentdetail_ip a ON m.ENCOUNTER_ID_SRC = a.admno
  LEFT JOIN ods_ys.hos_dpstat b ON a.admno = b.admno
  AND a.drugcode = b.drugcode
  LEFT JOIN ods_ys.hos_rndrugattr c ON a.drugcode = c.drugcode
  AND a.hospcode = c.hospcode
  LEFT JOIN ods_ys.hos_drugattrmain d ON c.drugattrid = d.id
WHERE
  COALESCE(a.lake_del_flag, 0) = 0
  AND (b.admno IS NULL OR COALESCE(b.lake_del_flag, 0) = 0)
  AND (c.drugcode IS NULL OR COALESCE(c.lake_del_flag, 0) = 0)
  AND (d.id IS NULL OR COALESCE(d.lake_del_flag, 0) = 0)
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_pharm_qctag_inp_revw_02_flags_key
  ON tmp.tmp_pharm_qctag_inp_revw_02_flags (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- 99. 最终结果临时表
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_revw_99_final;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_revw_99_final (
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
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    DISCHARGE_AT TIMESTAMP,
    STAT_DATE TIMESTAMP,
    MRN VARCHAR(24),
    NON_OP_PAT_FLAG VARCHAR(8),
    DRUG_USE_FLAG VARCHAR(8),
    REVIEWED_FLAG VARCHAR(8),
    REASONABLE_FLAG VARCHAR(8),
    KEY_DRUG_MON_FLAG VARCHAR(8),
    KEY_DRUG_REVW_FLAG VARCHAR(8),
    KEY_DRUG_RSBL_FLAG VARCHAR(8),
    PHARM_CARE_FLAG VARCHAR(8),
    IVF_FLAG VARCHAR(8),
    IVPUMP_FLAG VARCHAR(8),
    AB_FLAG VARCHAR(8),
    AB_INJ_IV_FLAG VARCHAR(8),
    TCM_INJ_IV_FLAG VARCHAR(8),
    PPI_INJ_IV_FLAG VARCHAR(8),
    PN_USE_FLAG VARCHAR(8),
    PN_SINGLE_VIAL_FLAG VARCHAR(8),
    ANTIEM_INJ_IV_FLAG VARCHAR(8),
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
  tmp.tmp_pharm_qctag_inp_revw_99_final (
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    DISCHARGE_AT,
    STAT_DATE,
    MRN,
    NON_OP_PAT_FLAG,
    DRUG_USE_FLAG,
    REVIEWED_FLAG,
    REASONABLE_FLAG,
    KEY_DRUG_MON_FLAG,
    KEY_DRUG_REVW_FLAG,
    KEY_DRUG_RSBL_FLAG,
    PHARM_CARE_FLAG,
    IVF_FLAG,
    IVPUMP_FLAG,
    AB_FLAG,
    AB_INJ_IV_FLAG,
    TCM_INJ_IV_FLAG,
    PPI_INJ_IV_FLAG,
    PN_USE_FLAG,
    PN_SINGLE_VIAL_FLAG,
    ANTIEM_INJ_IV_FLAG,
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
  b.ENCOUNTER_ID AS ENCOUNTER_ID,
  '145235' AS ENCOUNTER_TYPE_CODE,
  '4' AS ENCOUNTER_TYPE_NO,
  '住院' AS ENCOUNTER_TYPE_NAME,
  b.PERSON_ID AS PERSON_ID,
  b.FULL_NAME AS FULL_NAME,
  b.BIRTH_DATE AS BIRTH_DATE,
  b.GENDER_CODE AS GENDER_CODE,
  COALESCE(b.GENDER_NO, b.GENDER_CODE) AS GENDER_NO,
  COALESCE(b.GENDER_NAME, '未知') AS GENDER_NAME,
  b.DEPT_ID AS DEPT_ID,
  b.DEPT_NO AS DEPT_NO,
  b.DEPT_NAME AS DEPT_NAME,
  b.DOCTOR_ID AS DOCTOR_ID,
  b.DOCTOR_NO AS DOCTOR_NO,
  b.DOCTOR_NAME AS DOCTOR_NAME,
  b.DISCHARGE_AT AS DISCHARGE_AT,
  b.STAT_DATE AS STAT_DATE,
  b.MRN AS MRN,
  COALESCE(f.NON_OP_PAT_FLAG, '98176') AS NON_OP_PAT_FLAG,
  COALESCE(f.DRUG_USE_FLAG, '98176') AS DRUG_USE_FLAG,
  COALESCE(f.REVIEWED_FLAG, '98176') AS REVIEWED_FLAG,
  COALESCE(f.REASONABLE_FLAG, '98176') AS REASONABLE_FLAG,
  COALESCE(f.KEY_DRUG_MON_FLAG, '98176') AS KEY_DRUG_MON_FLAG,
  COALESCE(f.KEY_DRUG_REVW_FLAG, '98176') AS KEY_DRUG_REVW_FLAG,
  COALESCE(f.KEY_DRUG_RSBL_FLAG, '98176') AS KEY_DRUG_RSBL_FLAG,
  '98176' AS PHARM_CARE_FLAG,
  COALESCE(f.IVF_FLAG, '98176') AS IVF_FLAG,
  COALESCE(f.IVPUMP_FLAG, '98176') AS IVPUMP_FLAG,
  COALESCE(f.AB_FLAG, '98176') AS AB_FLAG,
  COALESCE(f.AB_INJ_IV_FLAG, '98176') AS AB_INJ_IV_FLAG,
  COALESCE(f.TCM_INJ_IV_FLAG, '98176') AS TCM_INJ_IV_FLAG,
  COALESCE(f.PPI_INJ_IV_FLAG, '98176') AS PPI_INJ_IV_FLAG,
  COALESCE(f.PN_USE_FLAG, '98176') AS PN_USE_FLAG,
  COALESCE(f.PN_SINGLE_VIAL_FLAG, '98176') AS PN_SINGLE_VIAL_FLAG,
  COALESCE(f.ANTIEM_INJ_IV_FLAG, '98176') AS ANTIEM_INJ_IV_FLAG,
  '1' AS CURRENT_STATUS,
  b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
  b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
  b.HOSPITAL_SOID AS HOSPITAL_SOID,
  b.SYS_SOID AS SYS_SOID,
  CAST(0 AS SMALLINT) AS IS_DEL,
  b.CREATED_AT AS CREATED_AT,
  b.CREATED_AT AS MODIFIED_AT
FROM
  tmp.tmp_pharm_qctag_inp_revw_01_base b
  LEFT JOIN tmp.tmp_pharm_qctag_inp_revw_02_flags f ON b.ENCOUNTER_ID = f.ENCOUNTER_ID;

-- ------------------------------------------------------------
-- 100. 删除目标表增量历史并插入
-- ------------------------------------------------------------
DELETE FROM public.PHARM_QCTAG_INP_REVW t
USING tmp.tmp_pharm_qctag_inp_revw_main m
WHERE
  t.ENCOUNTER_ID = m.ENCOUNTER_ID;

INSERT INTO
  public.PHARM_QCTAG_INP_REVW (
    ENCOUNTER_ID, -- 就诊标识
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码 枚举：145235住院
    ENCOUNTER_TYPE_NO, -- 就诊类型编码 枚举：4住院
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码 枚举：50601未知,50602男,50603女
    GENDER_NO, -- 性别编码
    GENDER_NAME, -- 性别名称
    DEPT_ID, -- 科室标识
    DEPT_NO, -- 科室编码
    DEPT_NAME, -- 科室名称
    DOCTOR_ID, -- 医生标识
    DOCTOR_NO, -- 医生工号
    DOCTOR_NAME, -- 医生姓名
    DISCHARGE_AT, -- 出院时间
    STAT_DATE, -- 统计日期
    MRN, -- 病案号
    NON_OP_PAT_FLAG, -- 非手术患者标志 枚举：98175是,98176否
    DRUG_USE_FLAG, -- 用药标志 枚举：98175是,98176否
    REVIEWED_FLAG, -- 已点评标志 枚举：98175是,98176否
    REASONABLE_FLAG, -- 合理标志 枚举：98175是,98176否
    KEY_DRUG_MON_FLAG, -- 重点监控药品标志 枚举：98175是,98176否
    KEY_DRUG_REVW_FLAG, -- 重点监控药品点评标志 枚举：98175是,98176否
    KEY_DRUG_RSBL_FLAG, -- 重点监控药品合理标志 枚举：98175是,98176否
    PHARM_CARE_FLAG, -- 药学监护标志 枚举：98175是,98176否
    IVF_FLAG, -- 静脉输液标志 枚举：98175是,98176否
    IVPUMP_FLAG, -- 静脉泵标志 同源presjmsytype 枚举：98175是,98176否
    AB_FLAG, -- 抗菌药物标志 枚举：98175是,98176否
    AB_INJ_IV_FLAG, -- 抗菌药物注射剂静脉输液标志 枚举：98175是,98176否
    TCM_INJ_IV_FLAG, -- 中药注射剂静脉输液标志 枚举：98175是,98176否
    PPI_INJ_IV_FLAG, -- 质子泵抑制剂注射剂静脉使用标志 枚举：98175是,98176否
    PN_USE_FLAG, -- 肠外营养使用标志 枚举：98175是,98176否
    PN_SINGLE_VIAL_FLAG, -- 单瓶输注肠外营养标志 枚举：98175是,98176否
    ANTIEM_INJ_IV_FLAG, -- 止吐药注射剂静脉输液标志 枚举：98175是,98176否
    CURRENT_STATUS, -- 当前记录状态 枚举：1启用,2停用
    HOSPITAL_AREA_ID, -- 院区标识
    HOSPITAL_AREA_NO, -- 院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT -- 最后修改日期时间
  )
SELECT
  f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识
  f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码 枚举：145235住院
  f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编码 枚举：4住院
  f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
  f.PERSON_ID AS PERSON_ID, -- 个人信息标识
  f.FULL_NAME AS FULL_NAME, -- 姓名
  f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
  f.GENDER_CODE AS GENDER_CODE, -- 性别代码 枚举：50601未知,50602男,50603女
  f.GENDER_NO AS GENDER_NO, -- 性别编码
  f.GENDER_NAME AS GENDER_NAME, -- 性别名称
  f.DEPT_ID AS DEPT_ID, -- 科室标识
  f.DEPT_NO AS DEPT_NO, -- 科室编码
  f.DEPT_NAME AS DEPT_NAME, -- 科室名称
  f.DOCTOR_ID AS DOCTOR_ID, -- 医生标识
  f.DOCTOR_NO AS DOCTOR_NO, -- 医生工号
  f.DOCTOR_NAME AS DOCTOR_NAME, -- 医生姓名
  f.DISCHARGE_AT AS DISCHARGE_AT, -- 出院时间
  f.STAT_DATE AS STAT_DATE, -- 统计日期
  f.MRN AS MRN, -- 病案号
  f.NON_OP_PAT_FLAG AS NON_OP_PAT_FLAG, -- 非手术患者标志 枚举：98175是,98176否
  f.DRUG_USE_FLAG AS DRUG_USE_FLAG, -- 用药标志 枚举：98175是,98176否
  f.REVIEWED_FLAG AS REVIEWED_FLAG, -- 已点评标志 枚举：98175是,98176否
  f.REASONABLE_FLAG AS REASONABLE_FLAG, -- 合理标志 枚举：98175是,98176否
  f.KEY_DRUG_MON_FLAG AS KEY_DRUG_MON_FLAG, -- 重点监控药品标志 枚举：98175是,98176否
  f.KEY_DRUG_REVW_FLAG AS KEY_DRUG_REVW_FLAG, -- 重点监控药品点评标志 枚举：98175是,98176否
  f.KEY_DRUG_RSBL_FLAG AS KEY_DRUG_RSBL_FLAG, -- 重点监控药品合理标志 枚举：98175是,98176否
  f.PHARM_CARE_FLAG AS PHARM_CARE_FLAG, -- 药学监护标志 枚举：98175是,98176否
  f.IVF_FLAG AS IVF_FLAG, -- 静脉输液标志 枚举：98175是,98176否
  f.IVPUMP_FLAG AS IVPUMP_FLAG, -- 静脉泵标志 同源presjmsytype 枚举：98175是,98176否
  f.AB_FLAG AS AB_FLAG, -- 抗菌药物标志 枚举：98175是,98176否
  f.AB_INJ_IV_FLAG AS AB_INJ_IV_FLAG, -- 抗菌药物注射剂静脉输液标志 枚举：98175是,98176否
  f.TCM_INJ_IV_FLAG AS TCM_INJ_IV_FLAG, -- 中药注射剂静脉输液标志 枚举：98175是,98176否
  f.PPI_INJ_IV_FLAG AS PPI_INJ_IV_FLAG, -- 质子泵抑制剂注射剂静脉使用标志 枚举：98175是,98176否
  f.PN_USE_FLAG AS PN_USE_FLAG, -- 肠外营养使用标志 枚举：98175是,98176否
  f.PN_SINGLE_VIAL_FLAG AS PN_SINGLE_VIAL_FLAG, -- 单瓶输注肠外营养标志 枚举：98175是,98176否
  f.ANTIEM_INJ_IV_FLAG AS ANTIEM_INJ_IV_FLAG, -- 止吐药注射剂静脉输液标志 枚举：98175是,98176否
  f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态 枚举：1启用,2停用
  f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
  f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编码
  f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
  f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
  f.SYS_SOID AS SYS_SOID, -- 系统SOID
  f.IS_DEL AS IS_DEL, -- 逻辑删除
  f.CREATED_AT AS CREATED_AT, -- 创建日期时间
  f.MODIFIED_AT AS MODIFIED_AT -- 最后修改日期时间
FROM
  tmp.tmp_pharm_qctag_inp_revw_99_final f;

