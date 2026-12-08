-- ============================================================
-- PHARM_QCTAG_OUTP_REVW 药事管理 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_OUTP_REVW
-- 源库: HDW source schema（药事系统命中路由清单按 ods_ys）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_outp_revw_main;

CREATE TABLE
  tmp.tmp_pharm_qctag_outp_revw_main (
    PHARM_OUTP_REVW_ID varchar(128),
    RESULT_ID integer,
    RECIPE_NO varchar(64),
    ENCOUNTER_ID varchar(64),
    HOSP_CODE integer,
    HOSP_GROUP varchar(32),
    SYS_SOID varchar(64)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_outp_revw_main (
    PHARM_OUTP_REVW_ID,
    RESULT_ID,
    RECIPE_NO,
    ENCOUNTER_ID,
    HOSP_CODE,
    HOSP_GROUP,
    SYS_SOID
  )
SELECT
  DISTINCT CAST(b.resultid AS VARCHAR) || CAST(a.presno AS VARCHAR) AS PHARM_OUTP_REVW_ID,
  b.resultid AS RESULT_ID,
  a.presno AS RECIPE_NO,
  a.admno AS ENCOUNTER_ID,
  a.hospcode AS HOSP_CODE,
  a.hospgroup AS HOSP_GROUP,
  'WIN60' AS SYS_SOID
FROM
  ods_ys.hos_dpcontentdetail_op a
  INNER JOIN ods_ys.hos_dpresultdetail b ON a.presno = b.presno
  AND a.admno = b.admno
WHERE
  (
    a.lake_modified_at >= ${TIMESTAMP}
    OR b.lake_modified_at >= ${TIMESTAMP}
  );

CREATE INDEX idx_tmp_pharm_qctag_outp_revw_main_key ON tmp.tmp_pharm_qctag_outp_revw_main (PHARM_OUTP_REVW_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_outp_revw_00_content;

CREATE TABLE
  tmp.tmp_pharm_qctag_outp_revw_00_content (
    RECIPE_NO varchar(64),
    ENCOUNTER_ID varchar(64),
    JZFLAG integer,
    PATID varchar(64),
    PATNAME varchar(128),
    DOB varchar(32),
    GENDER_CODE varchar(64),
    ADMINTIME timestamp,
    DOCTCODE varchar(64),
    DOCTNAME varchar(128),
    DEPTCODE varchar(64),
    DEPTNAME varchar(128),
    ISCYPRES integer,
    PRESTYPE varchar(8),
    DRUGTYPE integer,
    DRUGSTORECODE varchar(64),
    DRUGSTORENAME varchar(128),
    HOSPGROUP varchar(32),
    HOSPCODE integer
  );

INSERT INTO
  tmp.tmp_pharm_qctag_outp_revw_00_content (
    RECIPE_NO,
    ENCOUNTER_ID,
    JZFLAG,
    PATID,
    PATNAME,
    DOB,
    GENDER_CODE,
    ADMINTIME,
    DOCTCODE,
    DOCTNAME,
    DEPTCODE,
    DEPTNAME,
    ISCYPRES,
    PRESTYPE,
    DRUGTYPE,
    DRUGSTORECODE,
    DRUGSTORENAME,
    HOSPGROUP,
    HOSPCODE
  )
SELECT
  DISTINCT ON (m.RECIPE_NO, m.ENCOUNTER_ID) m.RECIPE_NO AS RECIPE_NO,
  m.ENCOUNTER_ID AS ENCOUNTER_ID,
  a.jzflag AS JZFLAG,
  CAST(a.patid AS VARCHAR) AS PATID,
  a.patname AS PATNAME,
  a.dob AS DOB,
  CASE
    WHEN a.gender = '1' THEN '50602'
    WHEN a.gender = '2' THEN '50603'
    ELSE '50601'
  END AS GENDER_CODE,
  a.admintime AS ADMINTIME,
  CAST(a.doctcode AS VARCHAR) AS DOCTCODE,
  a.doctname AS DOCTNAME,
  CAST(a.deptcode AS VARCHAR) AS DEPTCODE,
  a.deptname AS DEPTNAME,
  a.iscypres AS ISCYPRES,
  a.prestype AS PRESTYPE,
  a.drugtype AS DRUGTYPE,
  CAST(a.drugstorecode AS VARCHAR) AS DRUGSTORECODE,
  a.drugstorename AS DRUGSTORENAME,
  a.hospgroup AS HOSPGROUP,
  a.hospcode AS HOSPCODE
FROM
  tmp.tmp_pharm_qctag_outp_revw_main m
  INNER JOIN ods_ys.hos_dpcontentdetail_op a ON m.RECIPE_NO = a.presno
  AND m.ENCOUNTER_ID = a.admno
WHERE
  COALESCE(a.lake_del_flag, 0) = 0
ORDER BY
  m.RECIPE_NO,
  m.ENCOUNTER_ID,
  a.admintime DESC;

CREATE INDEX idx_tmp_pharm_qctag_outp_revw_00_content_key ON tmp.tmp_pharm_qctag_outp_revw_00_content (RECIPE_NO, ENCOUNTER_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_outp_revw_01_result;

CREATE TABLE
  tmp.tmp_pharm_qctag_outp_revw_01_result (
    RESULT_ID integer,
    AUTODPRESULT varchar(16),
    MANUALDPRESULT varchar(16),
    DPUSERID integer,
    DPUSERNAME varchar(256),
    DPLASTTIME timestamp
  );

INSERT INTO
  tmp.tmp_pharm_qctag_outp_revw_01_result (
    RESULT_ID,
    AUTODPRESULT,
    MANUALDPRESULT,
    DPUSERID,
    DPUSERNAME,
    DPLASTTIME
  )
SELECT
  DISTINCT m.RESULT_ID AS RESULT_ID,
  b.autodpresult AS AUTODPRESULT,
  b.manualdpresult AS MANUALDPRESULT,
  b.dpuserid AS DPUSERID,
  b.dpusername AS DPUSERNAME,
  b.dplasttime AS DPLASTTIME
FROM
  tmp.tmp_pharm_qctag_outp_revw_main m
  INNER JOIN ods_ys.hos_dpresultdetail b ON m.RESULT_ID = b.resultid
WHERE
  COALESCE(b.lake_del_flag, 0) = 0;

CREATE INDEX idx_tmp_pharm_qctag_outp_revw_01_result_key ON tmp.tmp_pharm_qctag_outp_revw_01_result (RESULT_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_outp_revw_99_final;

CREATE TABLE
  tmp.tmp_pharm_qctag_outp_revw_99_final (
    PHARM_OUTP_REVW_ID varchar(64),
    RECIPE_NO varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    SCHEDULED_AT timestamp,
    RECIPE_DOC_BY varchar(64),
    RECIPE_DOC_BY_NO varchar(64),
    RECIPE_DOC_BY_NAME varchar(128),
    RECIPE_DEPT_ID varchar(64),
    RECIPE_DEPT_NO varchar(32),
    RECIPE_DEPT_NAME varchar(64),
    RECIPE_TYPE_CODE varchar(64),
    RECIPE_TYPE_NO varchar(32),
    RECIPE_TYPE_NAME varchar(64),
    MED_TYPE_CODE varchar(64),
    MED_TYPE_NO varchar(64),
    MED_TYPE_NAME varchar(128),
    PHARMACY_ID varchar(64),
    PHARMACY_NO varchar(64),
    PHARMACY_NAME varchar(128),
    REVIEWER_DOCTOR_ID varchar(64),
    REVIEWER_DOCTOR_NO varchar(64),
    REVIEWER_DOCTOR_NAME varchar(128),
    REVIEW_AT timestamp,
    STAT_DATE timestamp,
    OP_RX_FLAG varchar(8),
    EMG_RX_FLAG varchar(8),
    REVIEWED_FLAG varchar(8),
    REASONABLE_FLAG varchar(8),
    QUALIFIED_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp
  );

INSERT INTO
  tmp.tmp_pharm_qctag_outp_revw_99_final (
    PHARM_OUTP_REVW_ID,
    RECIPE_NO,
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
    SCHEDULED_AT,
    RECIPE_DOC_BY,
    RECIPE_DOC_BY_NO,
    RECIPE_DOC_BY_NAME,
    RECIPE_DEPT_ID,
    RECIPE_DEPT_NO,
    RECIPE_DEPT_NAME,
    RECIPE_TYPE_CODE,
    RECIPE_TYPE_NO,
    RECIPE_TYPE_NAME,
    MED_TYPE_CODE,
    MED_TYPE_NO,
    MED_TYPE_NAME,
    PHARMACY_ID,
    PHARMACY_NO,
    PHARMACY_NAME,
    REVIEWER_DOCTOR_ID,
    REVIEWER_DOCTOR_NO,
    REVIEWER_DOCTOR_NAME,
    REVIEW_AT,
    STAT_DATE,
    OP_RX_FLAG,
    EMG_RX_FLAG,
    REVIEWED_FLAG,
    REASONABLE_FLAG,
    QUALIFIED_FLAG,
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
  m.PHARM_OUTP_REVW_ID AS PHARM_OUTP_REVW_ID,
  m.RECIPE_NO AS RECIPE_NO,
  m.ENCOUNTER_ID AS ENCOUNTER_ID,
  CASE
    WHEN c.JZFLAG = 1 THEN '138139'
    ELSE '138138'
  END AS ENCOUNTER_TYPE_CODE,
  CASE
    WHEN c.JZFLAG = 1 THEN '2'
    ELSE '1'
  END AS ENCOUNTER_TYPE_NO,
  CASE
    WHEN c.JZFLAG = 1 THEN '急诊'
    ELSE '门诊'
  END AS ENCOUNTER_TYPE_NAME,
  c.PATID AS PERSON_ID,
  c.PATNAME AS FULL_NAME,
  CAST(c.DOB AS DATE) AS BIRTH_DATE,
  c.GENDER_CODE AS GENDER_CODE,
  gender_vs.value_no AS GENDER_NO,
  gender_vs.value_desc AS GENDER_NAME,
  c.ADMINTIME AS SCHEDULED_AT,
  c.DOCTCODE AS RECIPE_DOC_BY,
  c.DOCTCODE AS RECIPE_DOC_BY_NO,
  c.DOCTNAME AS RECIPE_DOC_BY_NAME,
  c.DEPTCODE AS RECIPE_DEPT_ID,
  c.DEPTCODE AS RECIPE_DEPT_NO,
  c.DEPTNAME AS RECIPE_DEPT_NAME,
  CASE
    WHEN c.JZFLAG != 1
    AND c.ISCYPRES = 0 THEN '399680620'
    WHEN c.JZFLAG != 1
    AND c.ISCYPRES = 1 THEN '399680621'
    WHEN c.JZFLAG = 1
    AND c.ISCYPRES = 0 THEN '399680622'
    WHEN c.JZFLAG = 1
    AND c.ISCYPRES = 1 THEN '399680623'
    WHEN c.PRESTYPE = '2'
    AND c.ISCYPRES = 0 THEN '399680624'
    WHEN c.PRESTYPE = '2'
    AND c.ISCYPRES = 1 THEN '399680625'
    WHEN c.PRESTYPE = '3' THEN '399680626'
    WHEN c.PRESTYPE = '4' THEN '399680627'
  END AS RECIPE_TYPE_CODE,
  CASE
    WHEN c.JZFLAG != 1
    AND c.ISCYPRES = 0 THEN '399680620'
    WHEN c.JZFLAG != 1
    AND c.ISCYPRES = 1 THEN '399680621'
    WHEN c.JZFLAG = 1
    AND c.ISCYPRES = 0 THEN '399680622'
    WHEN c.JZFLAG = 1
    AND c.ISCYPRES = 1 THEN '399680623'
    WHEN c.PRESTYPE = '2'
    AND c.ISCYPRES = 0 THEN '399680624'
    WHEN c.PRESTYPE = '2'
    AND c.ISCYPRES = 1 THEN '399680625'
    WHEN c.PRESTYPE = '3' THEN '399680626'
    WHEN c.PRESTYPE = '4' THEN '399680627'
  END AS RECIPE_TYPE_NO,
  CASE
    WHEN c.JZFLAG != 1
    AND c.ISCYPRES = 0 THEN '门诊西药'
    WHEN c.JZFLAG != 1
    AND c.ISCYPRES = 1 THEN '门诊中草药'
    WHEN c.JZFLAG = 1
    AND c.ISCYPRES = 0 THEN '急诊西药'
    WHEN c.JZFLAG = 1
    AND c.ISCYPRES = 1 THEN '急诊中草药'
    WHEN c.PRESTYPE = '2'
    AND c.ISCYPRES = 0 THEN '儿科西药'
    WHEN c.PRESTYPE = '2'
    AND c.ISCYPRES = 1 THEN '儿科中草药'
    WHEN c.PRESTYPE = '3' THEN '麻、精一'
    WHEN c.PRESTYPE = '4' THEN '精二'
  END AS RECIPE_TYPE_NAME,
  CASE
    WHEN c.DRUGTYPE = 1 THEN '98363'
    WHEN c.DRUGTYPE = 2 THEN '98364'
    WHEN c.DRUGTYPE = 3 THEN '98365'
  END AS MED_TYPE_CODE,
  CAST(c.DRUGTYPE AS VARCHAR) AS MED_TYPE_NO,
  CASE
    WHEN c.DRUGTYPE = 1 THEN '西药'
    WHEN c.DRUGTYPE = 2 THEN '中成药'
    WHEN c.DRUGTYPE = 3 THEN '中草药'
  END AS MED_TYPE_NAME,
  c.DRUGSTORECODE AS PHARMACY_ID,
  c.DRUGSTORECODE AS PHARMACY_NO,
  c.DRUGSTORENAME AS PHARMACY_NAME,
  CAST(r.DPUSERID AS VARCHAR) AS REVIEWER_DOCTOR_ID,
  CAST(r.DPUSERID AS VARCHAR) AS REVIEWER_DOCTOR_NO,
  r.DPUSERNAME AS REVIEWER_DOCTOR_NAME,
  r.DPLASTTIME AS REVIEW_AT,
  clock_timestamp() AS STAT_DATE,
  CASE
    WHEN c.JZFLAG != 1 THEN '98175'
    ELSE '98176'
  END AS OP_RX_FLAG,
  CASE
    WHEN c.JZFLAG = 1 THEN '98175'
    ELSE '98176'
  END AS EMG_RX_FLAG,
  '98175' AS REVIEWED_FLAG,
  CASE
    WHEN COALESCE(r.MANUALDPRESULT, r.AUTODPRESULT) = '合理' THEN '98175'
    ELSE '98176'
  END AS REASONABLE_FLAG,
  CASE
    WHEN COALESCE(r.MANUALDPRESULT, r.AUTODPRESULT) = '合格' THEN '98175'
    ELSE '98176'
  END AS QUALIFIED_FLAG,
  '1' AS CURRENT_STATUS,
  m.HOSP_GROUP AS HOSPITAL_AREA_ID,
  CAST(m.HOSP_CODE AS VARCHAR) AS HOSPITAL_AREA_NO,
  CAST(m.HOSP_CODE AS VARCHAR) AS HOSP_SCOPE_SOID,
  CAST(m.HOSP_CODE AS VARCHAR) AS HOSPITAL_SOID,
  m.SYS_SOID AS SYS_SOID,
  CAST(0 AS SMALLINT) AS IS_DEL,
  r.DPLASTTIME AS CREATED_AT,
  clock_timestamp() AS MODIFIED_AT
FROM
  tmp.tmp_pharm_qctag_outp_revw_main m
  INNER JOIN tmp.tmp_pharm_qctag_outp_revw_00_content c ON m.RECIPE_NO = c.RECIPE_NO
  AND m.ENCOUNTER_ID = c.ENCOUNTER_ID
  INNER JOIN tmp.tmp_pharm_qctag_outp_revw_01_result r ON m.RESULT_ID = r.RESULT_ID
  LEFT JOIN public.value_set gender_vs ON CAST(c.GENDER_CODE AS varchar) = gender_vs.value_id;

CREATE INDEX idx_tmp_pharm_qctag_outp_revw_99_final_key ON tmp.tmp_pharm_qctag_outp_revw_99_final (PHARM_OUTP_REVW_ID);

-- 增量删除目标表
DELETE FROM
  public.PHARM_QCTAG_OUTP_REVW AS t USING tmp.tmp_pharm_qctag_outp_revw_99_final AS f
WHERE
  t.PHARM_OUTP_REVW_ID = f.PHARM_OUTP_REVW_ID;

INSERT INTO
  public.PHARM_QCTAG_OUTP_REVW (
    PHARM_OUTP_REVW_ID,
    -- 门诊药学点评主键
    RECIPE_NO,
    -- 处方号
    ENCOUNTER_ID,
    -- 就诊号
    ENCOUNTER_TYPE_CODE,
    -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊
    ENCOUNTER_TYPE_NO,
    -- 就诊类型编码 注释与示例：1:门诊,2:急诊
    ENCOUNTER_TYPE_NAME,
    -- 就诊类型名称
    PERSON_ID,
    -- 患者标识
    FULL_NAME,
    -- 患者姓名
    BIRTH_DATE,
    -- 出生日期
    GENDER_CODE,
    -- 性别代码 术语或枚举：12535 注释与示例：50601:未知,50602:男,50603:女
    GENDER_NO,
    -- 性别编码
    GENDER_NAME,
    -- 性别名称
    SCHEDULED_AT,
    -- 就诊时间
    RECIPE_DOC_BY,
    -- 开方医生标识
    RECIPE_DOC_BY_NO,
    -- 开方医生工号
    RECIPE_DOC_BY_NAME,
    -- 开方医生姓名
    RECIPE_DEPT_ID,
    -- 开方科室标识
    RECIPE_DEPT_NO,
    -- 开方科室编码
    RECIPE_DEPT_NAME,
    -- 开方科室名称
    RECIPE_TYPE_CODE,
    -- 处方类型代码 术语或枚举：399680616
    RECIPE_TYPE_NO,
    -- 处方类型编码
    RECIPE_TYPE_NAME,
    -- 处方类型名称
    MED_TYPE_CODE,
    -- 药品类型代码 术语或枚举：98362 注释与示例：98363:西药,98364:中成药,98365:中草药
    MED_TYPE_NO,
    -- 药品类型编码
    MED_TYPE_NAME,
    -- 药品类型名称
    PHARMACY_ID,
    -- 药房标识
    PHARMACY_NO,
    -- 药房编码
    PHARMACY_NAME,
    -- 药房名称
    REVIEWER_DOCTOR_ID,
    -- 点评医生标识
    REVIEWER_DOCTOR_NO,
    -- 点评医生工号
    REVIEWER_DOCTOR_NAME,
    -- 点评医生姓名
    REVIEW_AT,
    -- 点评时间
    STAT_DATE,
    -- 统计日期
    OP_RX_FLAG,
    -- 门诊处方标志 术语或枚举：98175:是,98176:否
    EMG_RX_FLAG,
    -- 急诊处方标志 术语或枚举：98175:是,98176:否
    REVIEWED_FLAG,
    -- 已点评标志 术语或枚举：98175:是,98176:否
    REASONABLE_FLAG,
    -- 合理标志 术语或枚举：98175:是,98176:否
    QUALIFIED_FLAG,
    -- 合格标志 术语或枚举：98175:是,98176:否 注释与示例：是否符合处方管理办法、医保规定和医院内部行政规范
    CURRENT_STATUS,
    -- 当前记录状态 术语或枚举：1:启用,2:停用
    HOSPITAL_AREA_ID,
    -- 院区标识
    HOSPITAL_AREA_NO,
    -- 院区编码
    HOSP_SCOPE_SOID,
    -- 医疗机构SOID
    HOSPITAL_SOID,
    -- 医院SOID
    SYS_SOID,
    -- 系统SOID
    IS_DEL,
    -- 逻辑删除
    CREATED_AT,
    -- 创建日期时间
    MODIFIED_AT -- 最后修改日期时间
  )
SELECT
  f.PHARM_OUTP_REVW_ID,
  -- 门诊药学点评主键
  f.RECIPE_NO,
  -- 处方号
  f.ENCOUNTER_ID,
  -- 就诊号
  f.ENCOUNTER_TYPE_CODE,
  -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊
  f.ENCOUNTER_TYPE_NO,
  -- 就诊类型编码 注释与示例：1:门诊,2:急诊
  f.ENCOUNTER_TYPE_NAME,
  -- 就诊类型名称
  f.PERSON_ID,
  -- 患者标识
  f.FULL_NAME,
  -- 患者姓名
  f.BIRTH_DATE,
  -- 出生日期
  f.GENDER_CODE,
  -- 性别代码 术语或枚举：12535 注释与示例：50601:未知,50602:男,50603:女
  f.GENDER_NO,
  -- 性别编码
  f.GENDER_NAME,
  -- 性别名称
  f.SCHEDULED_AT,
  -- 就诊时间
  f.RECIPE_DOC_BY,
  -- 开方医生标识
  f.RECIPE_DOC_BY_NO,
  -- 开方医生工号
  f.RECIPE_DOC_BY_NAME,
  -- 开方医生姓名
  f.RECIPE_DEPT_ID,
  -- 开方科室标识
  f.RECIPE_DEPT_NO,
  -- 开方科室编码
  f.RECIPE_DEPT_NAME,
  -- 开方科室名称
  f.RECIPE_TYPE_CODE,
  -- 处方类型代码 术语或枚举：399680616
  f.RECIPE_TYPE_NO,
  -- 处方类型编码
  f.RECIPE_TYPE_NAME,
  -- 处方类型名称
  f.MED_TYPE_CODE,
  -- 药品类型代码 术语或枚举：98362 注释与示例：98363:西药,98364:中成药,98365:中草药
  f.MED_TYPE_NO,
  -- 药品类型编码
  f.MED_TYPE_NAME,
  -- 药品类型名称
  f.PHARMACY_ID,
  -- 药房标识
  f.PHARMACY_NO,
  -- 药房编码
  f.PHARMACY_NAME,
  -- 药房名称
  f.REVIEWER_DOCTOR_ID,
  -- 点评医生标识
  f.REVIEWER_DOCTOR_NO,
  -- 点评医生工号
  f.REVIEWER_DOCTOR_NAME,
  -- 点评医生姓名
  f.REVIEW_AT,
  -- 点评时间
  f.STAT_DATE,
  -- 统计日期
  f.OP_RX_FLAG,
  -- 门诊处方标志 术语或枚举：98175:是,98176:否
  f.EMG_RX_FLAG,
  -- 急诊处方标志 术语或枚举：98175:是,98176:否
  f.REVIEWED_FLAG,
  -- 已点评标志 术语或枚举：98175:是,98176:否
  f.REASONABLE_FLAG,
  -- 合理标志 术语或枚举：98175:是,98176:否
  f.QUALIFIED_FLAG,
  -- 合格标志 术语或枚举：98175:是,98176:否 注释与示例：是否符合处方管理办法、医保规定和医院内部行政规范
  f.CURRENT_STATUS,
  -- 当前记录状态 术语或枚举：1:启用,2:停用
  f.HOSPITAL_AREA_ID,
  -- 院区标识
  f.HOSPITAL_AREA_NO,
  -- 院区编码
  f.HOSP_SCOPE_SOID,
  -- 医疗机构SOID
  f.HOSPITAL_SOID,
  -- 医院SOID
  f.SYS_SOID,
  -- 系统SOID
  f.IS_DEL,
  -- 逻辑删除
  f.CREATED_AT,
  -- 创建日期时间
  f.MODIFIED_AT -- 最后修改日期时间
FROM
  tmp.tmp_pharm_qctag_outp_revw_99_final AS f;

