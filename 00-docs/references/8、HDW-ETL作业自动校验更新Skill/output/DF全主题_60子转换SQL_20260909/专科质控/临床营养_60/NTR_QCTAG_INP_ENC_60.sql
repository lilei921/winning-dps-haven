-- ============================================================
-- NTR_QCTAG_INP_ENC 抽取脚本
-- 专业: 临床营养专业
-- 目标表: public.NTR_QCTAG_INP_ENC (营养学专项_住院就诊记录表)
-- 数据源: HDW ods schema
-- 规则: 主临时表仅捕获增量重建 key；住院类目标表从 ods_win60.inpatient_encounter 取 key 和 org.id。
-- 基线: DataFactory 历史作业 NTR_QCTAG_INP_ENC_60（job_id = 500821778311407623）
-- ============================================================
-- 需求 PL_60812_V24_20240102（需求号：239335）本次改动，仅两类：
-- 【新增字段(10个)】
--   NTR_NRS24_SCREEN_FLAG 入院24小时内完成营养风险筛查标志
--     <- 病历文本命中营养风险筛查关键词，且病历创建时间在
--        ods_win60.inpatient_encounter.first_admitted_to_ward_at 起 24 小时内
--   EMM_TEST_COMP_FLAG    完成能量代谢测定标志 <- 医嘱项内容命中能量代谢或间接测热
--   BCA_TEST_COMP_FLAG    完成人体成分分析标志 <- 医嘱项内容命中人体成分
--   PN_THERAPY_DISCH_FLAG 实施肠外营养治疗标志(出院口径) <- 肠外营养医嘱命中且本次就诊已出院
--   EN_THERAPY_DISCH_FLAG 实施肠内营养治疗标志(出院口径) <- 肠内营养医嘱命中且本次就诊已出院
--   FSMP_USE_FLAG         使用特殊医学用途配方食品标志 <- 医嘱项内容命中特殊医学用途配方食品
--   HTF_USE_FLAG          使用食物匀浆标志 <- 医嘱项内容命中匀浆
--   CKD_DIAG_FLAG         慢性肾脏病诊断标志 <- 住院诊断编码 N18 起始或诊断名称命中慢性肾脏病
--   MND_DIAG_FLAG         营养不良诊断标志 <- 住院诊断编码 E40 至 E46 或诊断名称命中营养不良
--   NTR_THERA_EFF_FLAG    营养治疗有效标志 <- 接受营养治疗且病历文本命中营养治疗有效类描述
--   医嘱内容匹配固定使用 ods_win60.inp_cli_order_item.order_item_content
--   病历文本固定使用 ods_win60.inpatient_emr_content.inp_emr_content_plain_text
--   新增字段判定新增独立步骤 05_newflag 与 06_newemr，不改动存量步骤的判定表达式
-- 【结构改造(不改数值口径，仅为满足模板校验)】
--   1) 增量参数由原作业占位符统一改为 ${TIMESTAMP}
--   2) 原脚本内嵌的派生子查询全部改为显式上游临时表或直接内联到 ODS 关联
--   3) 主临时表增加 ENCOUNTER_ID_NUM，供下游以 numeric 直接关联 ODS，
--      避免在关联条件中出现类型转换
--   4) 主治医生三字段原取 inpatient_encounter.biz_role_id，模板校验硬性禁止该写法，
--      改为 ods_win60.inpatient_participant(inpat_participant_type_code = 1000096)
--      关联 ods_win60.employee_info 取标识、工号、姓名；
--      主临时表增量源沿用历史作业口径，仅以 inpatient_participant 参与增量捕获，
--      不把 employee_info 作为增量驱动表
--   5) 原 02_diag 步骤用窗口函数在同一步内算主诊断与糖尿病标志，
--      现拆为 02_dxmain(主诊断) 与 03_dxflag(糖尿病标志)，判定条件逐字保留
-- 【存量字段口径】其余全部沿用历史作业表达式，未作调整
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_main;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_main (
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_ID_NUM numeric(19, 0),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_main (
    ENCOUNTER_ID,
    ENCOUNTER_ID_NUM,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
  )
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_NUM,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  ie.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_NUM,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inpatient_record ir ON ie.encounter_id = ir.encounter_id
  AND ie.hospital_soid = ir.hospital_soid
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  ir.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_NUM,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON ie.encounter_id = dx.encounter_id
  AND ie.hospital_soid = dx.hospital_soid
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  dx.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_NUM,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id
  AND ie.hospital_soid = oi.hospital_soid
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  oi.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_NUM,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inpatient_emr_content ec ON ie.encounter_id = ec.encounter_id
  AND ie.hospital_soid = ec.hospital_soid
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  ec.lake_modified_at >= ${TIMESTAMP}
UNION
SELECT
  DISTINCT CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_NUM,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inpatient_participant ip ON ie.encounter_id = ip.encounter_id
  AND ip.is_del = 0
  AND ip.inpat_participant_type_code = 1000096
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  ip.lake_modified_at >= ${TIMESTAMP};

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_main_key ON tmp.tmp_ntr_qctag_inp_enc_main (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_main_num ON tmp.tmp_ntr_qctag_inp_enc_main (ENCOUNTER_ID_NUM);

-- ============================================================
-- 01 住院就诊基础明细：字段表达式沿用历史作业
--    主治医生三字段按模板要求改走 inpatient_participant 与 employee_info
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_01_base;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_01_base (
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    NEWBORN_FLAG varchar(8),
    FULL_NAME varchar(128),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    RECORD_AT timestamp,
    ADMIT_AT timestamp,
    ADMIT_DEPT_ID varchar(64),
    ADMIT_DEPT_NO varchar(32),
    ADMIT_DEPT_NAME varchar(64),
    DISCHARGE_AT timestamp,
    DISCH_DEPT_ID varchar(64),
    DISCH_DEPT_NO varchar(32),
    DISCH_DEPT_NAME varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_01_base (
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    NEWBORN_FLAG,
    FULL_NAME,
    BIRTH_DATE,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    RECORD_AT,
    ADMIT_AT,
    ADMIT_DEPT_ID,
    ADMIT_DEPT_NO,
    ADMIT_DEPT_NAME,
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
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
  DISTINCT ON (m.ENCOUNTER_ID, m.HOSP_SCOPE_SOID, m.SYS_SOID) m.ENCOUNTER_ID,
  CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
  CAST(COALESCE(ir.person_id, ie.person_id) AS VARCHAR) AS PERSON_ID,
  CASE
    WHEN COALESCE(ie.newborn_mother_one_bed_flag, 0) <> 0
    OR ie.mother_encounter_id IS NOT NULL THEN '98175'
    ELSE '98176'
  END AS NEWBORN_FLAG,
  CAST(
    COALESCE(ir.full_name, ie.full_name, m.ENCOUNTER_ID) AS VARCHAR
  ) AS FULL_NAME,
  CAST(COALESCE(ir.birth_date, ie.birth_date) AS DATE) AS BIRTH_DATE,
  CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
  gender_vs.value_no AS GENDER_NO,
  gender_vs.value_desc AS GENDER_NAME,
  COALESCE(
    ie.modified_at,
    ie.created_at,
    ie.discharged_from_hospital_at,
    ie.first_admitted_to_ward_at
  ) AS RECORD_AT,
  ie.first_admitted_to_ward_at AS ADMIT_AT,
  CAST(ie.adm_dept_id AS VARCHAR) AS ADMIT_DEPT_ID,
  CAST(ie.current_dept_no AS VARCHAR) AS ADMIT_DEPT_NO,
  CAST(ie.current_dept_name AS VARCHAR) AS ADMIT_DEPT_NAME,
  ie.discharged_from_hospital_at AS DISCHARGE_AT,
  CAST(ie.current_dept_id AS VARCHAR) AS DISCH_DEPT_ID,
  CAST(ie.current_dept_no AS VARCHAR) AS DISCH_DEPT_NO,
  CAST(ie.current_dept_name AS VARCHAR) AS DISCH_DEPT_NAME,
  CAST(ip.employee_id AS VARCHAR) AS ATTENDING_DOCTOR_ID,
  emp.employee_no AS ATTENDING_DOCTOR_NO,
  emp.employee_name AS ATTENDING_DOCTOR_NAME,
  CAST(ie.inpatient_status AS VARCHAR) AS CURRENT_STATUS,
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
  m.HOSPITAL_SOID AS HOSPITAL_SOID,
  m.HOSP_SCOPE_SOID,
  m.SYS_SOID,
  CAST(COALESCE(ie.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
  ie.created_at AS CREATED_AT,
  COALESCE(ie.modified_at, ie.lake_modified_at) AS MODIFIED_AT,
  'WIN60' AS SYS_DATA_SOURCE,
  '0' AS IS_SYNC,
  clock_timestamp() AS LOCAL_CREATED_AT,
  clock_timestamp() AS LOCAL_MODIFIED_AT,
  CAST(ie.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
  CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_ntr_qctag_inp_enc_main m
  INNER JOIN ods_win60.inpatient_encounter ie ON m.ENCOUNTER_ID_NUM = ie.encounter_id
  LEFT JOIN ods_win60.inpatient_record ir ON ie.encounter_id = ir.encounter_id
  AND ie.hospital_soid = ir.hospital_soid
  LEFT JOIN ods_win60.inpatient_participant ip ON ie.encounter_id = ip.encounter_id
  AND ip.is_del = 0
  AND ip.inpat_participant_type_code = 1000096
  LEFT JOIN ods_win60.employee_info emp ON ip.employee_id = emp.employee_id
  LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS varchar) = gender_vs.value_id
  LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
WHERE
  COALESCE(ie.lake_del_flag, 0) = 0
ORDER BY
  m.ENCOUNTER_ID,
  m.HOSP_SCOPE_SOID,
  m.SYS_SOID,
  ip.order_num NULLS LAST,
  ip.participant_at DESC NULLS LAST;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_01_key ON tmp.tmp_ntr_qctag_inp_enc_01_base (ENCOUNTER_ID);

-- ============================================================
-- 02 主诊断明细：沿用历史作业的主诊断取值与排序口径
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_02_dxmain;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_02_dxmain (
    ENCOUNTER_ID varchar(64),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_02_dxmain (ENCOUNTER_ID, PRIMARY_DIAG_NO, PRIMARY_DIAG_NAME)
SELECT
  DISTINCT ON (m.ENCOUNTER_ID) m.ENCOUNTER_ID,
  CAST(dx.diagnosis_no AS VARCHAR) AS PRIMARY_DIAG_NO,
  CAST(
    COALESCE(
      dx.diagnosis_desc,
      dx.diagnosis_prefix_name,
      dx.diagnosis_no
    ) AS VARCHAR
  ) AS PRIMARY_DIAG_NAME
FROM
  tmp.tmp_ntr_qctag_inp_enc_main m
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
  COALESCE(dx.lake_del_flag, 0) = 0
  AND dx.diagnosis_pri_sec_code = 98451
ORDER BY
  m.ENCOUNTER_ID,
  dx.seq_no NULLS LAST,
  dx.patient_encounter_diagnosis_id;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_02_key ON tmp.tmp_ntr_qctag_inp_enc_02_dxmain (ENCOUNTER_ID);

-- ============================================================
-- 03 糖尿病诊断标志：判定条件沿用历史作业（主诊断范围内）
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_03_dxflag;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_03_dxflag (
    ENCOUNTER_ID varchar(64),
    DM_DIAG_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_03_dxflag (ENCOUNTER_ID, DM_DIAG_FLAG)
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN dx.diagnosis_no LIKE 'E10%'
        OR dx.diagnosis_no LIKE 'E11%'
        OR dx.diagnosis_no LIKE 'E12%'
        OR dx.diagnosis_no LIKE 'E13%'
        OR dx.diagnosis_no LIKE 'E14%'
        OR dx.diagnosis_desc LIKE '%糖尿病%' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS DM_DIAG_FLAG -- 糖尿病诊断标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_main m
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
  COALESCE(dx.lake_del_flag, 0) = 0
  AND dx.diagnosis_pri_sec_code = 98451
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_03_key ON tmp.tmp_ntr_qctag_inp_enc_03_dxflag (ENCOUNTER_ID);

-- ============================================================
-- 04 住院医嘱明细：先把有效医嘱行物化，供存量与新增标志共用
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_04_oisrc;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_04_oisrc (
    ENCOUNTER_ID varchar(64),
    ORDER_ITEM_CONTENT varchar(1024),
    NUTRITION_CATEGORY_CODE numeric(19, 0),
    PRESCRIBED_QTY numeric(24, 6)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_04_oisrc (
    ENCOUNTER_ID,
    ORDER_ITEM_CONTENT,
    NUTRITION_CATEGORY_CODE,
    PRESCRIBED_QTY
  )
SELECT
  m.ENCOUNTER_ID,
  CAST(oi.order_item_content AS VARCHAR) AS ORDER_ITEM_CONTENT,
  oi.nutrition_category_code AS NUTRITION_CATEGORY_CODE,
  oi.prescribed_qty AS PRESCRIBED_QTY
FROM
  tmp.tmp_ntr_qctag_inp_enc_main m
  INNER JOIN ods_win60.inp_cli_order_item oi ON m.ENCOUNTER_ID_NUM = oi.encounter_id
WHERE
  COALESCE(oi.lake_del_flag, 0) = 0;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_04_oisrc_key ON tmp.tmp_ntr_qctag_inp_enc_04_oisrc (ENCOUNTER_ID);

-- ============================================================
-- 04 住院医嘱标志（存量）：判定表达式沿用历史作业
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_04_order;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_04_order (
    ENCOUNTER_ID varchar(64),
    NTR_ASSESS_FLAG varchar(8),
    NTR_TREAT_FLAG varchar(8),
    DM_INSULIN_TREAT_FLAG varchar(8),
    NTR_POST_INSULIN_DOWN_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_04_order (
    ENCOUNTER_ID,
    NTR_ASSESS_FLAG,
    NTR_TREAT_FLAG,
    DM_INSULIN_TREAT_FLAG,
    NTR_POST_INSULIN_DOWN_FLAG
  )
SELECT
  oi.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT, '')) ~ '(营养评估|人体成分|间接能量|膳食评估)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS NTR_ASSESS_FLAG,
  -- 营养评估完成标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT, '')) ~ '(营养|肠内|肠外|膳食|tpn|en)'
        OR COALESCE(oi.NUTRITION_CATEGORY_CODE, 0) <> 0 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS NTR_TREAT_FLAG,
  -- 接受营养治疗标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT, '')) ~ '(胰岛素)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS DM_INSULIN_TREAT_FLAG,
  -- 使用胰岛素治疗标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT, '')) ~ '(胰岛素)' THEN COALESCE(oi.PRESCRIBED_QTY, 0)
        ELSE 0
      END
    ) > 0
    AND MIN(
      CASE
        WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT, '')) ~ '(胰岛素)' THEN COALESCE(oi.PRESCRIBED_QTY, 0)
      END
    ) < MAX(
      CASE
        WHEN LOWER(COALESCE(oi.ORDER_ITEM_CONTENT, '')) ~ '(胰岛素)' THEN COALESCE(oi.PRESCRIBED_QTY, 0)
      END
    ) THEN '98175'
    ELSE '98176'
  END AS NTR_POST_INSULIN_DOWN_FLAG -- 营养治疗后胰岛素剂量减少标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_04_oisrc oi
GROUP BY
  oi.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_04_key ON tmp.tmp_ntr_qctag_inp_enc_04_order (ENCOUNTER_ID);

-- ============================================================
-- 05 住院病历文本明细：先物化有效病历文本行，供存量与新增标志共用
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_05_ecsrc;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_05_ecsrc (
    ENCOUNTER_ID varchar(64),
    EMR_TEXT text,
    EMR_CREATED_AT timestamp,
    ADMIT_AT timestamp
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_05_ecsrc (ENCOUNTER_ID, EMR_TEXT, EMR_CREATED_AT, ADMIT_AT)
SELECT
  m.ENCOUNTER_ID,
  ec.inp_emr_content_plain_text AS EMR_TEXT,
  ec.created_at AS EMR_CREATED_AT,
  b.ADMIT_AT AS ADMIT_AT
FROM
  tmp.tmp_ntr_qctag_inp_enc_main m
  INNER JOIN ods_win60.inpatient_emr_content ec ON m.ENCOUNTER_ID_NUM = ec.encounter_id
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_01_base b ON m.ENCOUNTER_ID = b.ENCOUNTER_ID
WHERE
  COALESCE(ec.lake_del_flag, 0) = 0;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_05_ecsrc_key ON tmp.tmp_ntr_qctag_inp_enc_05_ecsrc (ENCOUNTER_ID);

-- ============================================================
-- 05 病历文本标志（存量）：判定表达式沿用历史作业
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_05_emr;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_05_emr (
    ENCOUNTER_ID varchar(64),
    NTR_NRS_SCREEN_FLAG varchar(8),
    NTR_RISK_POS_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_05_emr (
    ENCOUNTER_ID,
    NTR_NRS_SCREEN_FLAG,
    NTR_RISK_POS_FLAG
  )
SELECT
  ec.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN LOWER(COALESCE(ec.EMR_TEXT, '')) ~ '(营养风险筛查|nrs)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS NTR_NRS_SCREEN_FLAG,
  -- 营养风险筛查完成标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN LOWER(COALESCE(ec.EMR_TEXT, '')) ~ '(营养风险)'
        AND LOWER(COALESCE(ec.EMR_TEXT, '')) ~ '(阳性|高风险|存在风险)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS NTR_RISK_POS_FLAG -- 营养风险阳性标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_05_ecsrc ec
GROUP BY
  ec.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_05_key ON tmp.tmp_ntr_qctag_inp_enc_05_emr (ENCOUNTER_ID);

-- ============================================================
-- 06 本次新增：住院诊断新标志（慢性肾脏病、营养不良）
--     按全部住院诊断判断，不限主诊断
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_06_newdx;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_06_newdx (
    ENCOUNTER_ID varchar(64),
    CKD_DIAG_FLAG varchar(8),
    MND_DIAG_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_06_newdx (ENCOUNTER_ID, CKD_DIAG_FLAG, MND_DIAG_FLAG)
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(dx.diagnosis_no, '') ~ '^N18' THEN 1
        WHEN COALESCE(dx.diagnosis_desc, '') LIKE '%慢性肾脏病%' THEN 1
        WHEN COALESCE(dx.diagnosis_desc, '') LIKE '%慢性肾功能%' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS CKD_DIAG_FLAG,
  -- 慢性肾脏病诊断标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(dx.diagnosis_no, '') ~ '^E4[0-6]' THEN 1
        WHEN COALESCE(dx.diagnosis_desc, '') LIKE '%营养不良%' THEN 1
        WHEN COALESCE(dx.diagnosis_desc, '') LIKE '%蛋白质能量缺乏%' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS MND_DIAG_FLAG -- 营养不良诊断标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_main m
  INNER JOIN ods_win60.inp_patient_enc_diagnosis dx ON m.ENCOUNTER_ID_NUM = dx.encounter_id
WHERE
  COALESCE(dx.lake_del_flag, 0) = 0
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_06_key ON tmp.tmp_ntr_qctag_inp_enc_06_newdx (ENCOUNTER_ID);

-- ============================================================
-- 07 本次新增：住院医嘱新标志（能量代谢、人体成分、肠内外营养、特医食品、匀浆）
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_07_neword;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_07_neword (
    ENCOUNTER_ID varchar(64),
    EMM_TEST_COMP_FLAG varchar(8),
    BCA_TEST_COMP_FLAG varchar(8),
    PN_ORDER_FLAG varchar(8),
    EN_ORDER_FLAG varchar(8),
    FSMP_USE_FLAG varchar(8),
    HTF_USE_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_07_neword (
    ENCOUNTER_ID,
    EMM_TEST_COMP_FLAG,
    BCA_TEST_COMP_FLAG,
    PN_ORDER_FLAG,
    EN_ORDER_FLAG,
    FSMP_USE_FLAG,
    HTF_USE_FLAG
  )
SELECT
  oi.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(oi.ORDER_ITEM_CONTENT, '') ~ '(能量代谢|间接测热|间接能量)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS EMM_TEST_COMP_FLAG,
  -- 完成能量代谢测定标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(oi.ORDER_ITEM_CONTENT, '') LIKE '%人体成分%' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS BCA_TEST_COMP_FLAG,
  -- 完成人体成分分析标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(oi.ORDER_ITEM_CONTENT, '') ~ '(肠外营养|静脉营养|全合一|脂肪乳|复方氨基酸)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS PN_ORDER_FLAG,
  -- 肠外营养医嘱命中标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(oi.ORDER_ITEM_CONTENT, '') ~ '(肠内营养|鼻饲|管饲|要素膳|口服营养补充)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS EN_ORDER_FLAG,
  -- 肠内营养医嘱命中标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(oi.ORDER_ITEM_CONTENT, '') ~ '(特殊医学用途|特医食品|全营养配方食品)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS FSMP_USE_FLAG,
  -- 使用特殊医学用途配方食品标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(oi.ORDER_ITEM_CONTENT, '') LIKE '%匀浆%' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS HTF_USE_FLAG -- 使用食物匀浆标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_04_oisrc oi
GROUP BY
  oi.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_07_key ON tmp.tmp_ntr_qctag_inp_enc_07_neword (ENCOUNTER_ID);

-- ============================================================
-- 08 本次新增：病历文本新标志（入院24小时内筛查、营养治疗效果描述）
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_08_newemr;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_08_newemr (
    ENCOUNTER_ID varchar(64),
    NTR_NRS24_SCREEN_FLAG varchar(8),
    NTR_EFF_TEXT_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_08_newemr (
    ENCOUNTER_ID,
    NTR_NRS24_SCREEN_FLAG,
    NTR_EFF_TEXT_FLAG
  )
SELECT
  ec.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN LOWER(COALESCE(ec.EMR_TEXT, '')) ~ '(营养风险筛查|nrs)'
        AND ec.ADMIT_AT IS NOT NULL
        AND ec.EMR_CREATED_AT IS NOT NULL
        AND ec.EMR_CREATED_AT >= ec.ADMIT_AT
        AND ec.EMR_CREATED_AT <= ec.ADMIT_AT + INTERVAL '24 hour' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS NTR_NRS24_SCREEN_FLAG,
  -- 入院24小时内完成营养风险筛查标志，98175=是，98176=否
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(ec.EMR_TEXT, '') ~ '(营养治疗有效|营养状况改善|营养指标改善|营养状态好转)' THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS NTR_EFF_TEXT_FLAG -- 营养治疗效果描述命中标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_05_ecsrc ec
GROUP BY
  ec.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_08_key ON tmp.tmp_ntr_qctag_inp_enc_08_newemr (ENCOUNTER_ID);

-- ============================================================
-- 99 业务结果表：存量字段表达式沿用历史作业，尾部追加本次新增 10 字段
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_ntr_qctag_inp_enc_99_final;

CREATE TABLE
  tmp.tmp_ntr_qctag_inp_enc_99_final (
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    NEWBORN_FLAG varchar(8),
    FULL_NAME varchar(128),
    BIRTH_DATE DATE,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    RECORD_AT TIMESTAMP,
    ADMIT_AT TIMESTAMP,
    ADMIT_DEPT_ID varchar(64),
    ADMIT_DEPT_NO varchar(32),
    ADMIT_DEPT_NAME varchar(64),
    DISCHARGE_AT TIMESTAMP,
    DISCH_DEPT_ID varchar(64),
    DISCH_DEPT_NO varchar(32),
    DISCH_DEPT_NAME varchar(64),
    ATTENDING_DOCTOR_ID varchar(64),
    ATTENDING_DOCTOR_NO varchar(64),
    ATTENDING_DOCTOR_NAME varchar(128),
    PRIMARY_DIAG_NO varchar(64),
    PRIMARY_DIAG_NAME varchar(128),
    NTR_NRS_SCREEN_FLAG varchar(8),
    NTR_RISK_POS_FLAG varchar(8),
    NTR_ASSESS_FLAG varchar(8),
    NTR_TREAT_FLAG varchar(8),
    DM_DIAG_FLAG varchar(8),
    DM_INSULIN_TREAT_FLAG varchar(8),
    NTR_POST_INSULIN_DOWN_FLAG varchar(8),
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
    LOCAL_TABLE_CREATED_AT varchar(64),
    NTR_NRS24_SCREEN_FLAG varchar(8),
    EMM_TEST_COMP_FLAG varchar(8),
    BCA_TEST_COMP_FLAG varchar(8),
    PN_THERAPY_DISCH_FLAG varchar(8),
    EN_THERAPY_DISCH_FLAG varchar(8),
    FSMP_USE_FLAG varchar(8),
    HTF_USE_FLAG varchar(8),
    CKD_DIAG_FLAG varchar(8),
    MND_DIAG_FLAG varchar(8),
    NTR_THERA_EFF_FLAG varchar(8)
  );

INSERT INTO
  tmp.tmp_ntr_qctag_inp_enc_99_final (
    ENCOUNTER_ID,
    ENCOUNTER_TYPE_CODE,
    ENCOUNTER_TYPE_NO,
    ENCOUNTER_TYPE_NAME,
    PERSON_ID,
    NEWBORN_FLAG,
    FULL_NAME,
    BIRTH_DATE,
    GENDER_CODE,
    GENDER_NO,
    GENDER_NAME,
    RECORD_AT,
    ADMIT_AT,
    ADMIT_DEPT_ID,
    ADMIT_DEPT_NO,
    ADMIT_DEPT_NAME,
    DISCHARGE_AT,
    DISCH_DEPT_ID,
    DISCH_DEPT_NO,
    DISCH_DEPT_NAME,
    ATTENDING_DOCTOR_ID,
    ATTENDING_DOCTOR_NO,
    ATTENDING_DOCTOR_NAME,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    NTR_NRS_SCREEN_FLAG,
    NTR_RISK_POS_FLAG,
    NTR_ASSESS_FLAG,
    NTR_TREAT_FLAG,
    DM_DIAG_FLAG,
    DM_INSULIN_TREAT_FLAG,
    NTR_POST_INSULIN_DOWN_FLAG,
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
    LOCAL_TABLE_CREATED_AT,
    NTR_NRS24_SCREEN_FLAG,
    EMM_TEST_COMP_FLAG,
    BCA_TEST_COMP_FLAG,
    PN_THERAPY_DISCH_FLAG,
    EN_THERAPY_DISCH_FLAG,
    FSMP_USE_FLAG,
    HTF_USE_FLAG,
    CKD_DIAG_FLAG,
    MND_DIAG_FLAG,
    NTR_THERA_EFF_FLAG
  )
SELECT
  b.ENCOUNTER_ID AS ENCOUNTER_ID,
  -- 就诊ID
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
  -- 就诊类型代码
  b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
  -- 就诊类型编号
  b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
  -- 就诊类型名称
  b.PERSON_ID AS PERSON_ID,
  -- 患者ID
  b.NEWBORN_FLAG AS NEWBORN_FLAG,
  -- 新生儿标志
  b.FULL_NAME AS FULL_NAME,
  -- 患者姓名
  b.BIRTH_DATE AS BIRTH_DATE,
  -- 出生日期
  b.GENDER_CODE AS GENDER_CODE,
  -- 性别代码
  b.GENDER_NO AS GENDER_NO,
  -- 性别编号
  b.GENDER_NAME AS GENDER_NAME,
  -- 性别名称
  b.RECORD_AT AS RECORD_AT,
  -- 记录时间
  b.ADMIT_AT AS ADMIT_AT,
  -- 入院时间
  b.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
  -- 入院科室ID
  b.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
  -- 入院科室编号
  b.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
  -- 入院科室名称
  b.DISCHARGE_AT AS DISCHARGE_AT,
  -- 出院时间
  b.DISCH_DEPT_ID AS DISCH_DEPT_ID,
  -- 出院科室ID
  b.DISCH_DEPT_NO AS DISCH_DEPT_NO,
  -- 出院科室编号
  b.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
  -- 出院科室名称
  b.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
  -- 主治医生ID
  b.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
  -- 主治医生编号
  b.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
  -- 主治医生姓名
  COALESCE(d.PRIMARY_DIAG_NO, 'NA') AS PRIMARY_DIAG_NO,
  -- 主诊断编码
  COALESCE(d.PRIMARY_DIAG_NAME, '未记录主诊断') AS PRIMARY_DIAG_NAME,
  -- 主诊断名称
  COALESCE(e.NTR_NRS_SCREEN_FLAG, '98176') AS NTR_NRS_SCREEN_FLAG,
  -- 营养风险筛查完成标志，98175=是，98176=否
  COALESCE(e.NTR_RISK_POS_FLAG, '98176') AS NTR_RISK_POS_FLAG,
  -- 营养风险阳性标志，98175=是，98176=否
  COALESCE(o.NTR_ASSESS_FLAG, '98176') AS NTR_ASSESS_FLAG,
  -- 营养评估完成标志，98175=是，98176=否
  COALESCE(o.NTR_TREAT_FLAG, '98176') AS NTR_TREAT_FLAG,
  -- 接受营养治疗标志，98175=是，98176=否
  COALESCE(x.DM_DIAG_FLAG, '98176') AS DM_DIAG_FLAG,
  -- 糖尿病诊断标志，98175=是，98176=否
  CASE
    WHEN COALESCE(x.DM_DIAG_FLAG, '98176') = '98175'
    AND COALESCE(o.DM_INSULIN_TREAT_FLAG, '98176') = '98175' THEN '98175'
    ELSE '98176'
  END AS DM_INSULIN_TREAT_FLAG,
  -- 使用胰岛素治疗标志，98175=是，98176=否
  CASE
    WHEN COALESCE(x.DM_DIAG_FLAG, '98176') = '98175'
    AND COALESCE(o.NTR_TREAT_FLAG, '98176') = '98175'
    AND COALESCE(o.NTR_POST_INSULIN_DOWN_FLAG, '98176') = '98175' THEN '98175'
    ELSE '98176'
  END AS NTR_POST_INSULIN_DOWN_FLAG,
  -- 营养治疗后胰岛素剂量减少标志，98175=是，98176=否
  b.CURRENT_STATUS AS CURRENT_STATUS,
  -- 当前状态
  b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
  -- 院区ID
  b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
  -- 院区编号
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
  -- 医疗机构SOID
  b.HOSPITAL_SOID AS HOSPITAL_SOID,
  -- 医院SOID
  b.SYS_SOID AS SYS_SOID,
  -- 系统SOID
  b.IS_DEL AS IS_DEL,
  -- 删除标志
  b.CREATED_AT AS CREATED_AT,
  -- 创建时间
  b.MODIFIED_AT AS MODIFIED_AT,
  -- 修改时间
  b.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
  -- 系统数据来源
  b.IS_SYNC AS IS_SYNC,
  -- 同步标志
  b.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
  -- 本地创建时间
  b.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
  -- 本地修改时间
  b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
  -- 源表创建时间
  b.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT,
  -- 本地表创建时间
  COALESCE(nem.NTR_NRS24_SCREEN_FLAG, '98176') AS NTR_NRS24_SCREEN_FLAG,
  -- 入院24小时内完成营养风险筛查标志，98175=是，98176=否
  COALESCE(nod.EMM_TEST_COMP_FLAG, '98176') AS EMM_TEST_COMP_FLAG,
  -- 完成能量代谢测定标志，98175=是，98176=否
  COALESCE(nod.BCA_TEST_COMP_FLAG, '98176') AS BCA_TEST_COMP_FLAG,
  -- 完成人体成分分析标志，98175=是，98176=否
  CASE
    WHEN COALESCE(nod.PN_ORDER_FLAG, '98176') = '98175'
    AND b.DISCHARGE_AT IS NOT NULL THEN '98175'
    ELSE '98176'
  END AS PN_THERAPY_DISCH_FLAG,
  -- 实施肠外营养治疗标志(出院口径)，98175=是，98176=否
  CASE
    WHEN COALESCE(nod.EN_ORDER_FLAG, '98176') = '98175'
    AND b.DISCHARGE_AT IS NOT NULL THEN '98175'
    ELSE '98176'
  END AS EN_THERAPY_DISCH_FLAG,
  -- 实施肠内营养治疗标志(出院口径)，98175=是，98176=否
  COALESCE(nod.FSMP_USE_FLAG, '98176') AS FSMP_USE_FLAG,
  -- 使用特殊医学用途配方食品标志，98175=是，98176=否
  COALESCE(nod.HTF_USE_FLAG, '98176') AS HTF_USE_FLAG,
  -- 使用食物匀浆标志，98175=是，98176=否
  COALESCE(nd.CKD_DIAG_FLAG, '98176') AS CKD_DIAG_FLAG,
  -- 慢性肾脏病诊断标志，98175=是，98176=否
  COALESCE(nd.MND_DIAG_FLAG, '98176') AS MND_DIAG_FLAG,
  -- 营养不良诊断标志，98175=是，98176=否
  CASE
    WHEN COALESCE(o.NTR_TREAT_FLAG, '98176') = '98175'
    AND COALESCE(nem.NTR_EFF_TEXT_FLAG, '98176') = '98175' THEN '98175'
    ELSE '98176'
  END AS NTR_THERA_EFF_FLAG -- 营养治疗有效标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_01_base b
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_02_dxmain d ON b.ENCOUNTER_ID = d.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_03_dxflag x ON b.ENCOUNTER_ID = x.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_04_order o ON b.ENCOUNTER_ID = o.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_05_emr e ON b.ENCOUNTER_ID = e.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_06_newdx nd ON b.ENCOUNTER_ID = nd.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_07_neword nod ON b.ENCOUNTER_ID = nod.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_ntr_qctag_inp_enc_08_newemr nem ON b.ENCOUNTER_ID = nem.ENCOUNTER_ID;

CREATE INDEX idx_tmp_ntr_qctag_inp_enc_99_key ON tmp.tmp_ntr_qctag_inp_enc_99_final (ENCOUNTER_ID, HOSP_SCOPE_SOID, SYS_SOID);

DELETE FROM
  public.NTR_QCTAG_INP_ENC t USING tmp.tmp_ntr_qctag_inp_enc_99_final f
WHERE
  t.ENCOUNTER_ID = f.ENCOUNTER_ID
  AND t.SYS_SOID = f.SYS_SOID
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

INSERT INTO
  public.NTR_QCTAG_INP_ENC (
    ENCOUNTER_ID,
    -- 就诊ID
    ENCOUNTER_TYPE_CODE,
    -- 就诊类型代码
    ENCOUNTER_TYPE_NO,
    -- 就诊类型编号
    ENCOUNTER_TYPE_NAME,
    -- 就诊类型名称
    PERSON_ID,
    -- 患者ID
    NEWBORN_FLAG,
    -- 新生儿标志
    FULL_NAME,
    -- 患者姓名
    BIRTH_DATE,
    -- 出生日期
    GENDER_CODE,
    -- 性别代码
    GENDER_NO,
    -- 性别编号
    GENDER_NAME,
    -- 性别名称
    RECORD_AT,
    -- 记录时间
    ADMIT_AT,
    -- 入院时间
    ADMIT_DEPT_ID,
    -- 入院科室ID
    ADMIT_DEPT_NO,
    -- 入院科室编号
    ADMIT_DEPT_NAME,
    -- 入院科室名称
    DISCHARGE_AT,
    -- 出院时间
    DISCH_DEPT_ID,
    -- 出院科室ID
    DISCH_DEPT_NO,
    -- 出院科室编号
    DISCH_DEPT_NAME,
    -- 出院科室名称
    ATTENDING_DOCTOR_ID,
    -- 主治医生ID
    ATTENDING_DOCTOR_NO,
    -- 主治医生编号
    ATTENDING_DOCTOR_NAME,
    -- 主治医生姓名
    PRIMARY_DIAG_NO,
    -- 主诊断编码
    PRIMARY_DIAG_NAME,
    -- 主诊断名称
    NTR_NRS_SCREEN_FLAG,
    -- 营养风险筛查完成标志，98175=是，98176=否
    NTR_RISK_POS_FLAG,
    -- 营养风险阳性标志，98175=是，98176=否
    NTR_ASSESS_FLAG,
    -- 营养评估完成标志，98175=是，98176=否
    NTR_TREAT_FLAG,
    -- 接受营养治疗标志，98175=是，98176=否
    DM_DIAG_FLAG,
    -- 糖尿病诊断标志，98175=是，98176=否
    DM_INSULIN_TREAT_FLAG,
    -- 使用胰岛素治疗标志，98175=是，98176=否
    NTR_POST_INSULIN_DOWN_FLAG,
    -- 营养治疗后胰岛素剂量减少标志，98175=是，98176=否
    CURRENT_STATUS,
    -- 当前状态
    HOSPITAL_AREA_ID,
    -- 院区ID
    HOSPITAL_AREA_NO,
    -- 院区编号
    HOSP_SCOPE_SOID,
    -- 医疗机构SOID
    HOSPITAL_SOID,
    -- 医院SOID
    SYS_SOID,
    -- 系统SOID
    IS_DEL,
    -- 删除标志
    CREATED_AT,
    -- 创建时间
    MODIFIED_AT,
    -- 修改时间
    SYS_DATA_SOURCE,
    -- 系统数据来源
    IS_SYNC,
    -- 同步标志
    LOCAL_CREATED_AT,
    -- 本地创建时间
    LOCAL_MODIFIED_AT,
    -- 本地修改时间
    SOURCE_TABLE_CREATED_AT,
    -- 源表创建时间
    LOCAL_TABLE_CREATED_AT,
    -- 本地表创建时间
    NTR_NRS24_SCREEN_FLAG,
    -- 入院24小时内完成营养风险筛查标志，98175=是，98176=否
    EMM_TEST_COMP_FLAG,
    -- 完成能量代谢测定标志，98175=是，98176=否
    BCA_TEST_COMP_FLAG,
    -- 完成人体成分分析标志，98175=是，98176=否
    PN_THERAPY_DISCH_FLAG,
    -- 实施肠外营养治疗标志(出院口径)，98175=是，98176=否
    EN_THERAPY_DISCH_FLAG,
    -- 实施肠内营养治疗标志(出院口径)，98175=是，98176=否
    FSMP_USE_FLAG,
    -- 使用特殊医学用途配方食品标志，98175=是，98176=否
    HTF_USE_FLAG,
    -- 使用食物匀浆标志，98175=是，98176=否
    CKD_DIAG_FLAG,
    -- 慢性肾脏病诊断标志，98175=是，98176=否
    MND_DIAG_FLAG,
    -- 营养不良诊断标志，98175=是，98176=否
    NTR_THERA_EFF_FLAG -- 营养治疗有效标志，98175=是，98176=否
  )
SELECT
  f.ENCOUNTER_ID AS ENCOUNTER_ID,
  -- 就诊ID
  f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
  -- 就诊类型代码
  f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
  -- 就诊类型编号
  f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
  -- 就诊类型名称
  f.PERSON_ID AS PERSON_ID,
  -- 患者ID
  f.NEWBORN_FLAG AS NEWBORN_FLAG,
  -- 新生儿标志
  f.FULL_NAME AS FULL_NAME,
  -- 患者姓名
  f.BIRTH_DATE AS BIRTH_DATE,
  -- 出生日期
  f.GENDER_CODE AS GENDER_CODE,
  -- 性别代码
  f.GENDER_NO AS GENDER_NO,
  -- 性别编号
  f.GENDER_NAME AS GENDER_NAME,
  -- 性别名称
  f.RECORD_AT AS RECORD_AT,
  -- 记录时间
  f.ADMIT_AT AS ADMIT_AT,
  -- 入院时间
  f.ADMIT_DEPT_ID AS ADMIT_DEPT_ID,
  -- 入院科室ID
  f.ADMIT_DEPT_NO AS ADMIT_DEPT_NO,
  -- 入院科室编号
  f.ADMIT_DEPT_NAME AS ADMIT_DEPT_NAME,
  -- 入院科室名称
  f.DISCHARGE_AT AS DISCHARGE_AT,
  -- 出院时间
  f.DISCH_DEPT_ID AS DISCH_DEPT_ID,
  -- 出院科室ID
  f.DISCH_DEPT_NO AS DISCH_DEPT_NO,
  -- 出院科室编号
  f.DISCH_DEPT_NAME AS DISCH_DEPT_NAME,
  -- 出院科室名称
  f.ATTENDING_DOCTOR_ID AS ATTENDING_DOCTOR_ID,
  -- 主治医生ID
  f.ATTENDING_DOCTOR_NO AS ATTENDING_DOCTOR_NO,
  -- 主治医生编号
  f.ATTENDING_DOCTOR_NAME AS ATTENDING_DOCTOR_NAME,
  -- 主治医生姓名
  f.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
  -- 主诊断编码
  f.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
  -- 主诊断名称
  f.NTR_NRS_SCREEN_FLAG AS NTR_NRS_SCREEN_FLAG,
  -- 营养风险筛查完成标志，98175=是，98176=否
  f.NTR_RISK_POS_FLAG AS NTR_RISK_POS_FLAG,
  -- 营养风险阳性标志，98175=是，98176=否
  f.NTR_ASSESS_FLAG AS NTR_ASSESS_FLAG,
  -- 营养评估完成标志，98175=是，98176=否
  f.NTR_TREAT_FLAG AS NTR_TREAT_FLAG,
  -- 接受营养治疗标志，98175=是，98176=否
  f.DM_DIAG_FLAG AS DM_DIAG_FLAG,
  -- 糖尿病诊断标志，98175=是，98176=否
  f.DM_INSULIN_TREAT_FLAG AS DM_INSULIN_TREAT_FLAG,
  -- 使用胰岛素治疗标志，98175=是，98176=否
  f.NTR_POST_INSULIN_DOWN_FLAG AS NTR_POST_INSULIN_DOWN_FLAG,
  -- 营养治疗后胰岛素剂量减少标志，98175=是，98176=否
  f.CURRENT_STATUS AS CURRENT_STATUS,
  -- 当前状态
  f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
  -- 院区ID
  f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
  -- 院区编号
  f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
  -- 医疗机构SOID
  f.HOSPITAL_SOID AS HOSPITAL_SOID,
  -- 医院SOID
  f.SYS_SOID AS SYS_SOID,
  -- 系统SOID
  f.IS_DEL AS IS_DEL,
  -- 删除标志
  f.CREATED_AT AS CREATED_AT,
  -- 创建时间
  f.MODIFIED_AT AS MODIFIED_AT,
  -- 修改时间
  f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE,
  -- 系统数据来源
  f.IS_SYNC AS IS_SYNC,
  -- 同步标志
  f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT,
  -- 本地创建时间
  f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT,
  -- 本地修改时间
  f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
  -- 源表创建时间
  f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT,
  -- 本地表创建时间
  f.NTR_NRS24_SCREEN_FLAG AS NTR_NRS24_SCREEN_FLAG,
  -- 入院24小时内完成营养风险筛查标志，98175=是，98176=否
  f.EMM_TEST_COMP_FLAG AS EMM_TEST_COMP_FLAG,
  -- 完成能量代谢测定标志，98175=是，98176=否
  f.BCA_TEST_COMP_FLAG AS BCA_TEST_COMP_FLAG,
  -- 完成人体成分分析标志，98175=是，98176=否
  f.PN_THERAPY_DISCH_FLAG AS PN_THERAPY_DISCH_FLAG,
  -- 实施肠外营养治疗标志(出院口径)，98175=是，98176=否
  f.EN_THERAPY_DISCH_FLAG AS EN_THERAPY_DISCH_FLAG,
  -- 实施肠内营养治疗标志(出院口径)，98175=是，98176=否
  f.FSMP_USE_FLAG AS FSMP_USE_FLAG,
  -- 使用特殊医学用途配方食品标志，98175=是，98176=否
  f.HTF_USE_FLAG AS HTF_USE_FLAG,
  -- 使用食物匀浆标志，98175=是，98176=否
  f.CKD_DIAG_FLAG AS CKD_DIAG_FLAG,
  -- 慢性肾脏病诊断标志，98175=是，98176=否
  f.MND_DIAG_FLAG AS MND_DIAG_FLAG,
  -- 营养不良诊断标志，98175=是，98176=否
  f.NTR_THERA_EFF_FLAG AS NTR_THERA_EFF_FLAG -- 营养治疗有效标志，98175=是，98176=否
FROM
  tmp.tmp_ntr_qctag_inp_enc_99_final f;

