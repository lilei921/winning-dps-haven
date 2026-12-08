-- ============================================================
-- PHARM_QCTAG_INP_DRUG 药事管理 HDW 抽取脚本
-- 目标表: public.PHARM_QCTAG_INP_DRUG
-- 源库: HDW source schema（默认 ods，命中路由清单按 ods_win60/ods_wn_sm/ods_wn_icu）
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
-- ------------------------------------------------------------
-- 0. 主临时表：捕获增量用药明细 key
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_drug_main;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_drug_main (
    CLI_ORDER_ITEM_ID VARCHAR(64),
    CLI_ORDER_ITEM_ID_SRC NUMERIC,
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC NUMERIC,
    HOSPITAL_SOID VARCHAR(64),
    HOSPITAL_SOID_SRC NUMERIC,
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_drug_main (
    CLI_ORDER_ITEM_ID, CLI_ORDER_ITEM_ID_SRC,
    ENCOUNTER_ID, ENCOUNTER_ID_SRC,
    HOSPITAL_SOID, HOSPITAL_SOID_SRC,
    HOSP_SCOPE_SOID, SYS_SOID
  )
SELECT DISTINCT
  CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
  oi.cli_order_item_id AS CLI_ORDER_ITEM_ID_SRC,
  CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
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
  (
    ie.lake_modified_at >= ${TIMESTAMP}
    OR oi.lake_modified_at >= ${TIMESTAMP}
  )
UNION
SELECT DISTINCT
  CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
  oi.cli_order_item_id AS CLI_ORDER_ITEM_ID_SRC,
  CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inp_cli_order co ON ie.encounter_id = co.encounter_id
  AND ie.hospital_soid = co.hospital_soid
  INNER JOIN ods_win60.inp_cli_order_item oi ON co.cli_order_id = oi.cli_order_id
  AND co.hospital_soid = oi.hospital_soid
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  (
    co.lake_modified_at >= ${TIMESTAMP}
  )
UNION
SELECT DISTINCT
  CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
  oi.cli_order_item_id AS CLI_ORDER_ITEM_ID_SRC,
  CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id
  AND ie.hospital_soid = oi.hospital_soid
  INNER JOIN ods_win60.medicine m ON oi.cs_id = m.cs_id
  AND oi.hospital_soid = m.hospital_soid
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  (
    m.lake_modified_at >= ${TIMESTAMP}
  )
UNION
SELECT DISTINCT
  CAST(oi.cli_order_item_id AS VARCHAR) AS CLI_ORDER_ITEM_ID,
  oi.cli_order_item_id AS CLI_ORDER_ITEM_ID_SRC,
  CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  ie.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
  ie.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.inpatient_encounter ie
  INNER JOIN ods_win60.inp_cli_order_item oi ON ie.encounter_id = oi.encounter_id
  AND ie.hospital_soid = oi.hospital_soid
  INNER JOIN ods_win60.medicine m ON oi.cs_id = m.cs_id
  AND oi.hospital_soid = m.hospital_soid
  INNER JOIN ods_win60.medicine_detail md ON m.medicine_id = md.medicine_id
  AND m.hospital_soid = md.hospital_soid
  LEFT JOIN public.basedata_organization hos ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
  AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization org ON CAST(ie.hospital_soid AS VARCHAR) = org.code
  AND org.is_del = '0'
WHERE
  (
    md.lake_modified_at >= ${TIMESTAMP}
  )
;

CREATE INDEX idx_tmp_pharm_qctag_inp_drug_main_key
  ON tmp.tmp_pharm_qctag_inp_drug_main (CLI_ORDER_ITEM_ID, SYS_SOID, HOSP_SCOPE_SOID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_drug_01_base;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_drug_01_base (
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
    MED_DISPENSED_AT TIMESTAMP,
    STAT_DATE TIMESTAMP,
    CS_ID NUMERIC,
    GOODS_NAME VARCHAR(128),
    GOODS_SPEC VARCHAR(128),
    CS_NAME VARCHAR(128),
    DOSE NUMERIC(16, 4),
    DOSE_UNIT_CODE VARCHAR(64),
    DOSAGE_ROUTE_CODE VARCHAR(64),
    PRESCRIBED_QTY NUMERIC(16, 4),
    ANTIBACTRL_LEVEL_CODE VARCHAR(64),
    NUTRITION_CATEGORY_CODE VARCHAR(64),
    TPN_ORDER_FLAG VARCHAR(8),
    TOTAL_BAGS INTEGER,
    EACH_DOSE_BAGS INTEGER,
    DRIP_RATE NUMERIC(10, 2),
    ANTIBACTRL_OVER_LEVEL_USE_FLAG VARCHAR(8),
    ADM_DEPT_NAME VARCHAR(256),
    CURRENT_DEPT_NAME VARCHAR(256),
    OI_CREATED_AT TIMESTAMP,
    OI_MODIFIED_AT TIMESTAMP,
    OI_LAKE_MODIFIED_AT TIMESTAMP,
    HOSPITAL_AREA_ID VARCHAR(64),
    HOSPITAL_AREA_NO VARCHAR(64),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_drug_01_base (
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
    MED_DISPENSED_AT,
    STAT_DATE,
    CS_ID,
    GOODS_NAME,
    GOODS_SPEC,
    CS_NAME,
    DOSE,
    DOSE_UNIT_CODE,
    DOSAGE_ROUTE_CODE,
    PRESCRIBED_QTY,
    ANTIBACTRL_LEVEL_CODE,
    NUTRITION_CATEGORY_CODE,
    TPN_ORDER_FLAG,
    TOTAL_BAGS,
    EACH_DOSE_BAGS,
    DRIP_RATE,
    ANTIBACTRL_OVER_LEVEL_USE_FLAG,
    ADM_DEPT_NAME,
    CURRENT_DEPT_NAME,
    OI_CREATED_AT,
    OI_MODIFIED_AT,
    OI_LAKE_MODIFIED_AT,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL
  )
SELECT
  m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
  CAST(oi.cli_order_id AS VARCHAR) AS CLI_ORDER_ID,
  m.ENCOUNTER_ID AS ENCOUNTER_ID,
  CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
  CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
  CAST(ie.full_name AS VARCHAR) AS FULL_NAME,
  CAST(ie.birth_date AS DATE) AS BIRTH_DATE,
  CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
  gender_vs.value_no AS GENDER_NO,
  gender_vs.value_desc AS GENDER_NAME,
  COALESCE(co.start_at, co.prescribed_at) AS MED_DISPENSED_AT,
  CAST(COALESCE(co.start_at, co.prescribed_at) AS DATE) AS STAT_DATE,
  oi.cs_id AS CS_ID,
  CAST(oi.goods_name AS VARCHAR) AS GOODS_NAME,
  CAST(oi.goods_spec AS VARCHAR) AS GOODS_SPEC,
  CAST(oi.cs_name AS VARCHAR) AS CS_NAME,
  oi.dose AS DOSE,
  CAST(oi.dose_unit_code AS VARCHAR) AS DOSE_UNIT_CODE,
  CAST(COALESCE(oi.dosage_route_code, co.dosage_route_code) AS VARCHAR) AS DOSAGE_ROUTE_CODE,
  oi.prescribed_qty AS PRESCRIBED_QTY,
  CAST(oi.antibactrl_level_code AS VARCHAR) AS ANTIBACTRL_LEVEL_CODE,
  CAST(oi.nutrition_category_code AS VARCHAR) AS NUTRITION_CATEGORY_CODE,
  CAST(co.tpn_order_flag AS VARCHAR) AS TPN_ORDER_FLAG,
  co.total_bags AS TOTAL_BAGS,
  co.each_dose_bags AS EACH_DOSE_BAGS,
  co.drip_rate AS DRIP_RATE,
  CAST(oi.antibactrl_over_level_use_flag AS VARCHAR) AS ANTIBACTRL_OVER_LEVEL_USE_FLAG,
  org_adm.org_name AS ADM_DEPT_NAME,
  org_cur.org_name AS CURRENT_DEPT_NAME,
  oi.created_at AS OI_CREATED_AT,
  oi.modified_at AS OI_MODIFIED_AT,
  oi.lake_modified_at AS OI_LAKE_MODIFIED_AT,
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
  CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
  m.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
  m.HOSPITAL_SOID AS HOSPITAL_SOID,
  m.SYS_SOID AS SYS_SOID,
  CAST(COALESCE(oi.lake_del_flag, 0) AS SMALLINT) AS IS_DEL
FROM
  tmp.tmp_pharm_qctag_inp_drug_main m
  INNER JOIN ods_win60.inp_cli_order_item oi ON m.CLI_ORDER_ITEM_ID_SRC = oi.cli_order_item_id
  INNER JOIN ods_win60.inp_cli_order co ON oi.cli_order_id = co.cli_order_id
  AND oi.hospital_soid = co.hospital_soid
  INNER JOIN ods_win60.inpatient_encounter ie ON m.ENCOUNTER_ID_SRC = ie.encounter_id
  AND m.HOSPITAL_SOID_SRC = ie.hospital_soid
  LEFT JOIN ods_win60.organization org_adm ON ie.adm_dept_id = org_adm.org_id
  LEFT JOIN ods_win60.organization org_cur ON ie.current_dept_id = org_cur.org_id
  LEFT JOIN public.value_set enc_type_vs ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
  LEFT JOIN public.value_set gender_vs ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
  COALESCE(oi.lake_del_flag, 0) = 0
  AND COALESCE(co.lake_del_flag, 0) = 0
  AND oi.goods_id IS NOT NULL;

CREATE INDEX idx_tmp_pharm_qctag_inp_drug_01_base_key
  ON tmp.tmp_pharm_qctag_inp_drug_01_base (CLI_ORDER_ITEM_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_drug_02_med;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_drug_02_med (
    CLI_ORDER_ITEM_ID VARCHAR(64),
    MEDICINE_ID VARCHAR(64),
    MEDICINE_PRIMARY_NO VARCHAR(64),
    MEDICINE_NAME VARCHAR(256),
    MEDICINE_SPEC VARCHAR(128),
    MED_TYPE_CODE VARCHAR(64),
    MED_TYPE_NO VARCHAR(64),
    MED_TYPE_NAME VARCHAR(128),
    APPROVAL_NO VARCHAR(256),
    DDD_VALUE NUMERIC(12, 4),
    DDD_UNIT_CODE VARCHAR(64),
    DDD_UNIT_NO VARCHAR(64),
    DDD_UNIT_DESC VARCHAR(128),
    LIQUOR_VOLUME NUMERIC(16, 4),
    ANTIBACTRL_LEVEL_CODE_MD VARCHAR(64),
    NATION_MONITORED_MED_FLAG VARCHAR(8),
    HIGH_WARNING_MED_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_drug_02_med (
    CLI_ORDER_ITEM_ID,
    MEDICINE_ID,
    MEDICINE_PRIMARY_NO,
    MEDICINE_NAME,
    MEDICINE_SPEC,
    MED_TYPE_CODE,
    MED_TYPE_NO,
    MED_TYPE_NAME,
    APPROVAL_NO,
    DDD_VALUE,
    DDD_UNIT_CODE,
    DDD_UNIT_NO,
    DDD_UNIT_DESC,
    LIQUOR_VOLUME,
    ANTIBACTRL_LEVEL_CODE_MD,
    NATION_MONITORED_MED_FLAG,
    HIGH_WARNING_MED_FLAG
  )
SELECT
  m.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
  CAST(med.medicine_id AS VARCHAR) AS MEDICINE_ID,
  med.medicine_primary_no AS MEDICINE_PRIMARY_NO,
  CAST(COALESCE(med.med_goods_name, b.GOODS_NAME, b.CS_NAME) AS VARCHAR) AS MEDICINE_NAME,
  CAST(COALESCE(med.pack_spec, b.GOODS_SPEC) AS VARCHAR) AS MEDICINE_SPEC,
  CAST(csm.medicine_type_code AS VARCHAR) AS MED_TYPE_CODE,
  med_type_vs.value_no AS MED_TYPE_NO,
  med_type_vs.value_desc AS MED_TYPE_NAME,
  md.approval_no AS APPROVAL_NO,
  md.ddd_value AS DDD_VALUE,
  CAST(md.ddd_unit_code AS VARCHAR) AS DDD_UNIT_CODE,
  ddd_unit_vs.value_no AS DDD_UNIT_NO,
  ddd_unit_vs.value_desc AS DDD_UNIT_DESC,
  md.liquor_volume AS LIQUOR_VOLUME,
  CAST(md.antibactrl_level_code AS VARCHAR) AS ANTIBACTRL_LEVEL_CODE_MD,
  CAST(md.nation_monitored_medicine_flag AS VARCHAR) AS NATION_MONITORED_MED_FLAG,
  CAST(md.high_warning_medicine_flag AS VARCHAR) AS HIGH_WARNING_MED_FLAG
FROM
  tmp.tmp_pharm_qctag_inp_drug_main m
  INNER JOIN tmp.tmp_pharm_qctag_inp_drug_01_base b ON m.CLI_ORDER_ITEM_ID = b.CLI_ORDER_ITEM_ID
  LEFT JOIN ods_win60.medicine med ON b.CS_ID = med.cs_id
  AND m.HOSPITAL_SOID_SRC = med.hospital_soid
  LEFT JOIN ods_win60.medicine_detail md ON med.medicine_id = md.medicine_id
  AND med.hospital_soid = md.hospital_soid
  LEFT JOIN ods_win60.clinical_service_medication csm ON med.cs_id = csm.cs_id
  AND med.hospital_soid = csm.hospital_soid
  LEFT JOIN public.value_set med_type_vs ON CAST(csm.medicine_type_code AS VARCHAR) = med_type_vs.value_id
  LEFT JOIN public.value_set ddd_unit_vs ON CAST(md.ddd_unit_code AS VARCHAR) = ddd_unit_vs.value_id
WHERE
  (med.medicine_id IS NULL OR COALESCE(med.is_del, 0) = 0)
  AND (md.medicine_detail_id IS NULL OR COALESCE(md.is_del, 0) = 0)
  AND (csm.cs_id IS NULL OR COALESCE(csm.is_del, 0) = 0);

CREATE INDEX idx_tmp_pharm_qctag_inp_drug_02_med_key
  ON tmp.tmp_pharm_qctag_inp_drug_02_med (CLI_ORDER_ITEM_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_drug_03_route;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_drug_03_route (
    CLI_ORDER_ITEM_ID VARCHAR(64),
    DOSAGE_ROUTE_ID VARCHAR(64),
    DOSAGE_ROUTE_NO VARCHAR(64),
    DOSAGE_ROUTE_NAME VARCHAR(128),
    IS_IV_ROUTE SMALLINT
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_drug_03_route (
    CLI_ORDER_ITEM_ID, DOSAGE_ROUTE_ID, DOSAGE_ROUTE_NO, DOSAGE_ROUTE_NAME, IS_IV_ROUTE
  )
SELECT
  m.CLI_ORDER_ITEM_ID,
  b.DOSAGE_ROUTE_CODE AS DOSAGE_ROUTE_ID,
  tw.code AS DOSAGE_ROUTE_NO,
  tw.name AS DOSAGE_ROUTE_NAME,
  CASE
    WHEN COALESCE(tw.name, '') LIKE '%静脉%' THEN 1
    ELSE 0
  END AS IS_IV_ROUTE
FROM
  tmp.tmp_pharm_qctag_inp_drug_main m
  INNER JOIN tmp.tmp_pharm_qctag_inp_drug_01_base b ON m.CLI_ORDER_ITEM_ID = b.CLI_ORDER_ITEM_ID
  LEFT JOIN ods_wn_sm.th_basic_drug_take_way tw ON b.DOSAGE_ROUTE_CODE = tw.code
WHERE
  tw.medtakewayid IS NULL OR COALESCE(tw.lake_del_flag, 0) = 0;

CREATE INDEX idx_tmp_pharm_qctag_inp_drug_03_route_key
  ON tmp.tmp_pharm_qctag_inp_drug_03_route (CLI_ORDER_ITEM_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_drug_04_unit;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_drug_04_unit (
    CLI_ORDER_ITEM_ID VARCHAR(64),
    DOSE_UNIT_NO VARCHAR(64),
    DOSE_UNIT_NAME VARCHAR(128)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_drug_04_unit (CLI_ORDER_ITEM_ID, DOSE_UNIT_NO, DOSE_UNIT_NAME)
SELECT
  m.CLI_ORDER_ITEM_ID,
  dose_unit_vs.value_no AS DOSE_UNIT_NO,
  dose_unit_vs.value_desc AS DOSE_UNIT_NAME
FROM
  tmp.tmp_pharm_qctag_inp_drug_main m
  INNER JOIN tmp.tmp_pharm_qctag_inp_drug_01_base b ON m.CLI_ORDER_ITEM_ID = b.CLI_ORDER_ITEM_ID
  LEFT JOIN public.value_set dose_unit_vs ON b.DOSE_UNIT_CODE = dose_unit_vs.value_id;

CREATE INDEX idx_tmp_pharm_qctag_inp_drug_04_unit_key
  ON tmp.tmp_pharm_qctag_inp_drug_04_unit (CLI_ORDER_ITEM_ID);

DROP TABLE
  IF EXISTS tmp.tmp_pharm_qctag_inp_drug_99_final;

CREATE TABLE
  tmp.tmp_pharm_qctag_inp_drug_99_final (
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
    MED_DISPENSED_AT TIMESTAMP,
    STAT_DATE TIMESTAMP,
    MED_TYPE_CODE VARCHAR(64),
    MED_TYPE_NO VARCHAR(64),
    MED_TYPE_NAME VARCHAR(128),
    MEDICINE_ID VARCHAR(64),
    MEDICINE_PRIMARY_NO VARCHAR(64),
    MEDICINE_NAME VARCHAR(256),
    MEDICINE_SPEC VARCHAR(128),
    DOSAGE_ROUTE_ID VARCHAR(64),
    DOSAGE_ROUTE_NO VARCHAR(64),
    DOSAGE_ROUTE_NAME VARCHAR(128),
    DOSE NUMERIC(16, 4),
    DOSE_UNIT_ID VARCHAR(64),
    DOSE_UNIT_NO VARCHAR(64),
    DOSE_UNIT_NAME VARCHAR(128),
    VOLUME_ML NUMERIC(9, 2),
    QTY NUMERIC(9, 2),
    DDD_VALUE NUMERIC(16, 4),
    DDD_UNIT_CODE VARCHAR(64),
    DDD_UNIT_NO VARCHAR(64),
    DDD_UNIT_DESC VARCHAR(128),
    DDD_COUNT NUMERIC(16, 4),
    IVF_FLAG VARCHAR(8),
    IV_ROUTE_FLAG VARCHAR(8),
    IVPUMP_FLAG VARCHAR(8),
    AB_FLAG VARCHAR(8),
    AB_SPECIAL_FLAG VARCHAR(8),
    KEY_DRUG_MON_FLAG VARCHAR(8),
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
    LOCAL_TABLE_CREATED_AT VARCHAR(64),
    PED_DEPT_FLAG VARCHAR(8),
    AB_INJ_IV_FLAG VARCHAR(8),
    TCM_INJ_IV_FLAG VARCHAR(8),
    PPI_INJ_IV_FLAG VARCHAR(8),
    PN_USE_FLAG VARCHAR(8),
    PN_SINGLE_VIAL_FLAG VARCHAR(8),
    ANTIEM_INJ_IV_FLAG VARCHAR(8),
    GC_INJ_IV_FLAG VARCHAR(8),
    ERTAPENEM_FLAG VARCHAR(8),
    IMIPENEM_FLAG VARCHAR(8),
    MEROPENEM_FLAG VARCHAR(8),
    BIAPENEM_FLAG VARCHAR(8),
    TIGECYCLINE_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_pharm_qctag_inp_drug_99_final (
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
    MED_DISPENSED_AT,
    STAT_DATE,
    MED_TYPE_CODE,
    MED_TYPE_NO,
    MED_TYPE_NAME,
    MEDICINE_ID,
    MEDICINE_PRIMARY_NO,
    MEDICINE_NAME,
    MEDICINE_SPEC,
    DOSAGE_ROUTE_ID,
    DOSAGE_ROUTE_NO,
    DOSAGE_ROUTE_NAME,
    DOSE,
    DOSE_UNIT_ID,
    DOSE_UNIT_NO,
    DOSE_UNIT_NAME,
    VOLUME_ML,
    QTY,
    DDD_VALUE,
    DDD_UNIT_CODE,
    DDD_UNIT_NO,
    DDD_UNIT_DESC,
    DDD_COUNT,
    IVF_FLAG,
    IV_ROUTE_FLAG,
    IVPUMP_FLAG,
    AB_FLAG,
    AB_SPECIAL_FLAG,
    KEY_DRUG_MON_FLAG,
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
    PED_DEPT_FLAG,
    AB_INJ_IV_FLAG,
    TCM_INJ_IV_FLAG,
    PPI_INJ_IV_FLAG,
    PN_USE_FLAG,
    PN_SINGLE_VIAL_FLAG,
    ANTIEM_INJ_IV_FLAG,
    GC_INJ_IV_FLAG,
    ERTAPENEM_FLAG,
    IMIPENEM_FLAG,
    MEROPENEM_FLAG,
    BIAPENEM_FLAG,
    TIGECYCLINE_FLAG
  )
SELECT
  b.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID,
  b.CLI_ORDER_ID AS CLI_ORDER_ID,
  b.ENCOUNTER_ID AS ENCOUNTER_ID,
  b.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
  b.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
  b.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
  b.PERSON_ID AS PERSON_ID,
  b.FULL_NAME AS FULL_NAME,
  b.BIRTH_DATE AS BIRTH_DATE,
  b.GENDER_CODE AS GENDER_CODE,
  b.GENDER_NO AS GENDER_NO,
  b.GENDER_NAME AS GENDER_NAME,
  b.MED_DISPENSED_AT AS MED_DISPENSED_AT,
  b.STAT_DATE AS STAT_DATE,
  m.MED_TYPE_CODE AS MED_TYPE_CODE,
  m.MED_TYPE_NO AS MED_TYPE_NO,
  m.MED_TYPE_NAME AS MED_TYPE_NAME,
  m.MEDICINE_ID AS MEDICINE_ID,
  m.MEDICINE_PRIMARY_NO AS MEDICINE_PRIMARY_NO,
  m.MEDICINE_NAME AS MEDICINE_NAME,
  m.MEDICINE_SPEC AS MEDICINE_SPEC,
  r.DOSAGE_ROUTE_ID AS DOSAGE_ROUTE_ID,
  r.DOSAGE_ROUTE_NO AS DOSAGE_ROUTE_NO,
  r.DOSAGE_ROUTE_NAME AS DOSAGE_ROUTE_NAME,
  b.DOSE AS DOSE,
  b.DOSE_UNIT_CODE AS DOSE_UNIT_ID,
  u.DOSE_UNIT_NO AS DOSE_UNIT_NO,
  u.DOSE_UNIT_NAME AS DOSE_UNIT_NAME,
  m.LIQUOR_VOLUME AS VOLUME_ML,
  b.PRESCRIBED_QTY AS QTY,
  m.DDD_VALUE AS DDD_VALUE,
  m.DDD_UNIT_CODE AS DDD_UNIT_CODE,
  m.DDD_UNIT_NO AS DDD_UNIT_NO,
  m.DDD_UNIT_DESC AS DDD_UNIT_DESC,
  CASE
    WHEN m.DDD_VALUE IS NOT NULL
    AND m.DDD_VALUE > 0
    AND b.DOSE IS NOT NULL
    AND b.PRESCRIBED_QTY IS NOT NULL THEN ROUND(b.DOSE * b.PRESCRIBED_QTY / m.DDD_VALUE, 4)
    ELSE NULL
  END AS DDD_COUNT,
  CASE
    WHEN r.IS_IV_ROUTE = 1
    AND COALESCE(m.LIQUOR_VOLUME, 0) >= 50 THEN '98175'
    ELSE '98176'
  END AS IVF_FLAG,
  CASE
    WHEN r.IS_IV_ROUTE = 1 THEN '98175'
    ELSE '98176'
  END AS IV_ROUTE_FLAG,
  CASE
    WHEN b.DRIP_RATE IS NOT NULL
    AND b.DRIP_RATE > 0 THEN '98175'
    ELSE '98176'
  END AS IVPUMP_FLAG,
  CASE
    WHEN COALESCE(b.ANTIBACTRL_LEVEL_CODE, '') <> ''
    AND b.ANTIBACTRL_LEVEL_CODE <> '0' THEN '98175'
    WHEN COALESCE(m.ANTIBACTRL_LEVEL_CODE_MD, '') <> ''
    AND m.ANTIBACTRL_LEVEL_CODE_MD <> '0' THEN '98175'
    ELSE '98176'
  END AS AB_FLAG,
  CASE
    WHEN b.ANTIBACTRL_LEVEL_CODE IN ('3', '4', '5') THEN '98175'
    WHEN COALESCE(b.ANTIBACTRL_OVER_LEVEL_USE_FLAG, '0') = '1' THEN '98175'
    ELSE '98176'
  END AS AB_SPECIAL_FLAG,
  CASE
    WHEN COALESCE(m.NATION_MONITORED_MED_FLAG, '0') = '1' THEN '98175'
    ELSE '98176'
  END AS KEY_DRUG_MON_FLAG,
  CASE
    WHEN b.IS_DEL = 0 THEN '1'
    ELSE '2'
  END AS CURRENT_STATUS,
  b.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
  b.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
  b.HOSPITAL_SOID AS HOSPITAL_SOID,
  b.SYS_SOID AS SYS_SOID,
  b.IS_DEL AS IS_DEL,
  b.OI_CREATED_AT AS CREATED_AT,
  b.OI_MODIFIED_AT AS MODIFIED_AT,
  'WIN60' AS SYS_DATA_SOURCE,
  '0' AS IS_SYNC,
  clock_timestamp() AS LOCAL_CREATED_AT,
  clock_timestamp() AS LOCAL_MODIFIED_AT,
  CAST(b.OI_LAKE_MODIFIED_AT AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
  CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT,
  CASE
    WHEN COALESCE(b.ADM_DEPT_NAME, '') LIKE '%儿科%'
    OR COALESCE(b.ADM_DEPT_NAME, '') LIKE '%儿童%'
    OR COALESCE(b.ADM_DEPT_NAME, '') LIKE '%新生儿%'
    OR COALESCE(b.ADM_DEPT_NAME, '') LIKE '%PICU%'
    OR COALESCE(b.ADM_DEPT_NAME, '') LIKE '%NICU%'
    OR COALESCE(b.CURRENT_DEPT_NAME, '') LIKE '%儿科%'
    OR COALESCE(b.CURRENT_DEPT_NAME, '') LIKE '%儿童%'
    OR COALESCE(b.CURRENT_DEPT_NAME, '') LIKE '%新生儿%'
    OR COALESCE(b.CURRENT_DEPT_NAME, '') LIKE '%PICU%'
    OR COALESCE(b.CURRENT_DEPT_NAME, '') LIKE '%NICU%' THEN '98175'
    ELSE '98176'
  END AS PED_DEPT_FLAG,
  CASE
    WHEN (
      COALESCE(b.ANTIBACTRL_LEVEL_CODE, '') <> ''
      AND b.ANTIBACTRL_LEVEL_CODE <> '0'
    )
    AND r.IS_IV_ROUTE = 1
    AND COALESCE(m.MEDICINE_NAME, '') LIKE '%注射%' THEN '98175'
    ELSE '98176'
  END AS AB_INJ_IV_FLAG,
  CASE
    WHEN r.IS_IV_ROUTE = 1
    AND COALESCE(m.APPROVAL_NO, '') LIKE 'Z%'
    AND COALESCE(m.MEDICINE_NAME, '') LIKE '%注射%' THEN '98175'
    ELSE '98176'
  END AS TCM_INJ_IV_FLAG,
  CASE
    WHEN r.IS_IV_ROUTE = 1
    AND (
      COALESCE(m.MEDICINE_NAME, '') LIKE '%奥美拉唑%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%艾司奥美拉唑%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%泮托拉唑%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%兰索拉唑%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%雷贝拉唑%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%艾普拉唑%'
    )
    AND COALESCE(m.MEDICINE_NAME, '') LIKE '%注射%' THEN '98175'
    ELSE '98176'
  END AS PPI_INJ_IV_FLAG,
  CASE
    WHEN COALESCE(b.TPN_ORDER_FLAG, '0') = '1'
    OR COALESCE(b.NUTRITION_CATEGORY_CODE, '') <> '' THEN '98175'
    ELSE '98176'
  END AS PN_USE_FLAG,
  CASE
    WHEN COALESCE(b.TPN_ORDER_FLAG, '0') = '1'
    AND (
      COALESCE(b.TOTAL_BAGS, 0) = 1
      OR COALESCE(b.EACH_DOSE_BAGS, 0) = 1
    ) THEN '98175'
    ELSE '98176'
  END AS PN_SINGLE_VIAL_FLAG,
  CASE
    WHEN r.IS_IV_ROUTE = 1
    AND (
      COALESCE(m.MEDICINE_NAME, '') LIKE '%昂丹司琼%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%格拉司琼%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%托烷司琼%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%帕洛诺司琼%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%阿扎司琼%'
    )
    AND COALESCE(m.MEDICINE_NAME, '') LIKE '%注射%' THEN '98175'
    ELSE '98176'
  END AS ANTIEM_INJ_IV_FLAG,
  CASE
    WHEN r.IS_IV_ROUTE = 1
    AND (
      COALESCE(m.MEDICINE_NAME, '') LIKE '%地塞米松%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%甲泼尼龙%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%泼尼松%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%氢化可的松%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%倍他米松%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%曲安奈德%'
      OR COALESCE(m.MEDICINE_NAME, '') LIKE '%布地奈德%'
    ) THEN '98175'
    ELSE '98176'
  END AS GC_INJ_IV_FLAG,
  CASE
    WHEN COALESCE(m.MEDICINE_NAME, '') LIKE '%厄他培南%' THEN '98175'
    ELSE '98176'
  END AS ERTAPENEM_FLAG,
  CASE
    WHEN COALESCE(m.MEDICINE_NAME, '') LIKE '%亚胺培南%' THEN '98175'
    ELSE '98176'
  END AS IMIPENEM_FLAG,
  CASE
    WHEN COALESCE(m.MEDICINE_NAME, '') LIKE '%美罗培南%' THEN '98175'
    ELSE '98176'
  END AS MEROPENEM_FLAG,
  CASE
    WHEN COALESCE(m.MEDICINE_NAME, '') LIKE '%比阿培南%' THEN '98175'
    ELSE '98176'
  END AS BIAPENEM_FLAG,
  CASE
    WHEN COALESCE(m.MEDICINE_NAME, '') LIKE '%替加环素%' THEN '98175'
    ELSE '98176'
  END AS TIGECYCLINE_FLAG
FROM
  tmp.tmp_pharm_qctag_inp_drug_01_base b
  LEFT JOIN tmp.tmp_pharm_qctag_inp_drug_02_med m ON b.CLI_ORDER_ITEM_ID = m.CLI_ORDER_ITEM_ID
  LEFT JOIN tmp.tmp_pharm_qctag_inp_drug_03_route r ON b.CLI_ORDER_ITEM_ID = r.CLI_ORDER_ITEM_ID
  LEFT JOIN tmp.tmp_pharm_qctag_inp_drug_04_unit u ON b.CLI_ORDER_ITEM_ID = u.CLI_ORDER_ITEM_ID;

-- ------------------------------------------------------------
-- 6. 删除目标表增量历史数据并插入
-- ------------------------------------------------------------
DELETE FROM public.PHARM_QCTAG_INP_DRUG t
USING tmp.tmp_pharm_qctag_inp_drug_main m
WHERE
  t.CLI_ORDER_ITEM_ID = m.CLI_ORDER_ITEM_ID
  AND t.HOSP_SCOPE_SOID = m.HOSP_SCOPE_SOID
  AND t.SYS_SOID = m.SYS_SOID;

INSERT INTO
  public.PHARM_QCTAG_INP_DRUG (
    CLI_ORDER_ITEM_ID, -- 医嘱明细标识
    CLI_ORDER_ID, -- 医嘱标识
    ENCOUNTER_ID, -- 就诊标识 关联INP_ENCOUNTER表
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码 术语：97746 枚举：138138门诊,138139急诊,145235住院
    ENCOUNTER_TYPE_NO, -- 就诊类型编码
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 个人信息标识 关联PERSON表
    FULL_NAME, -- 姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码 术语：12535 枚举：50601未知,50602男,50603女
    GENDER_NO, -- 性别编码
    GENDER_NAME, -- 性别名称
    MED_DISPENSED_AT, -- 发药/用药时间
    STAT_DATE, -- 统计日期
    MED_TYPE_CODE, -- 药品类型代码
    MED_TYPE_NO, -- 药品类型编码
    MED_TYPE_NAME, -- 药品类型名称
    MEDICINE_ID, -- 药品标识
    MEDICINE_PRIMARY_NO, -- 药品主编码
    MEDICINE_NAME, -- 药品名称
    MEDICINE_SPEC, -- 药品规格
    DOSAGE_ROUTE_ID, -- 给药途径标识
    DOSAGE_ROUTE_NO, -- 给药途径编码
    DOSAGE_ROUTE_NAME, -- 给药途径名称
    DOSE, -- 单次剂量
    DOSE_UNIT_ID, -- 剂量单位标识
    DOSE_UNIT_NO, -- 剂量单位编码
    DOSE_UNIT_NAME, -- 剂量单位名称
    VOLUME_ML, -- 容量(毫升)
    QTY, -- 数量
    DDD_VALUE, -- DDD值 限定日剂量
    DDD_UNIT_CODE, -- DDD单位代码
    DDD_UNIT_NO, -- DDD单位编码
    DDD_UNIT_DESC, -- DDD单位描述
    DDD_COUNT, -- DDD数 消耗DDD数=剂量*数量/DDD值
    IVF_FLAG, -- 静脉输液标志 枚举：98175是,98176否
    IV_ROUTE_FLAG, -- 静脉途径标志 枚举：98175是,98176否
    IVPUMP_FLAG, -- 静脉泵标志 枚举：98175是,98176否
    AB_FLAG, -- 抗菌药物标志 枚举：98175是,98176否
    AB_SPECIAL_FLAG, -- 特殊抗菌药物标志 枚举：98175是,98176否
    KEY_DRUG_MON_FLAG, -- 重点监控药品标志 枚举：98175是,98176否
    CURRENT_STATUS, -- 当前记录状态 枚举：1启用,2停用
    HOSPITAL_AREA_ID, -- 院区标识
    HOSPITAL_AREA_NO, -- 院区编码
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 医院SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 逻辑删除
    CREATED_AT, -- 创建日期时间
    MODIFIED_AT, -- 最后修改日期时间
    SYS_DATA_SOURCE, -- 数据来源
    IS_SYNC, -- 是否同步
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT, -- 本地表创建时间
    PED_DEPT_FLAG, -- 儿科科室标志 枚举：98175是,98176否
    AB_INJ_IV_FLAG, -- 抗菌药物注射剂静脉输液标志 枚举：98175是,98176否
    TCM_INJ_IV_FLAG, -- 中药注射剂静脉输液标志 枚举：98175是,98176否
    PPI_INJ_IV_FLAG, -- 质子泵抑制剂注射剂静脉使用标志 枚举：98175是,98176否
    PN_USE_FLAG, -- 肠外营养使用标志 枚举：98175是,98176否
    PN_SINGLE_VIAL_FLAG, -- 单瓶输注肠外营养标志 枚举：98175是,98176否
    ANTIEM_INJ_IV_FLAG, -- 止吐药注射剂静脉输液标志 枚举：98175是,98176否
    GC_INJ_IV_FLAG, -- 糖皮质激素静脉输液标志 枚举：98175是,98176否
    ERTAPENEM_FLAG, -- 厄他培南标志 枚举：98175是,98176否
    IMIPENEM_FLAG, -- 亚胺培南标志 枚举：98175是,98176否
    MEROPENEM_FLAG, -- 美罗培南标志 枚举：98175是,98176否
    BIAPENEM_FLAG, -- 比阿培南标志 枚举：98175是,98176否
    TIGECYCLINE_FLAG -- 替加环素标志 枚举：98175是,98176否
  )
SELECT
  f.CLI_ORDER_ITEM_ID AS CLI_ORDER_ITEM_ID, -- 医嘱明细标识
  f.CLI_ORDER_ID AS CLI_ORDER_ID, -- 医嘱标识
  f.ENCOUNTER_ID AS ENCOUNTER_ID, -- 就诊标识 关联INP_ENCOUNTER表
  f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE, -- 就诊类型代码 术语：97746 枚举：138138门诊,138139急诊,145235住院
  f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO, -- 就诊类型编码
  f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME, -- 就诊类型名称
  f.PERSON_ID AS PERSON_ID, -- 个人信息标识 关联PERSON表
  f.FULL_NAME AS FULL_NAME, -- 姓名
  f.BIRTH_DATE AS BIRTH_DATE, -- 出生日期
  f.GENDER_CODE AS GENDER_CODE, -- 性别代码 术语：12535 枚举：50601未知,50602男,50603女
  f.GENDER_NO AS GENDER_NO, -- 性别编码
  f.GENDER_NAME AS GENDER_NAME, -- 性别名称
  f.MED_DISPENSED_AT AS MED_DISPENSED_AT, -- 发药/用药时间
  f.STAT_DATE AS STAT_DATE, -- 统计日期
  f.MED_TYPE_CODE AS MED_TYPE_CODE, -- 药品类型代码
  f.MED_TYPE_NO AS MED_TYPE_NO, -- 药品类型编码
  f.MED_TYPE_NAME AS MED_TYPE_NAME, -- 药品类型名称
  f.MEDICINE_ID AS MEDICINE_ID, -- 药品标识
  f.MEDICINE_PRIMARY_NO AS MEDICINE_PRIMARY_NO, -- 药品主编码
  f.MEDICINE_NAME AS MEDICINE_NAME, -- 药品名称
  f.MEDICINE_SPEC AS MEDICINE_SPEC, -- 药品规格
  f.DOSAGE_ROUTE_ID AS DOSAGE_ROUTE_ID, -- 给药途径标识
  f.DOSAGE_ROUTE_NO AS DOSAGE_ROUTE_NO, -- 给药途径编码
  f.DOSAGE_ROUTE_NAME AS DOSAGE_ROUTE_NAME, -- 给药途径名称
  f.DOSE AS DOSE, -- 单次剂量
  f.DOSE_UNIT_ID AS DOSE_UNIT_ID, -- 剂量单位标识
  f.DOSE_UNIT_NO AS DOSE_UNIT_NO, -- 剂量单位编码
  f.DOSE_UNIT_NAME AS DOSE_UNIT_NAME, -- 剂量单位名称
  f.VOLUME_ML AS VOLUME_ML, -- 容量(毫升)
  f.QTY AS QTY, -- 数量
  f.DDD_VALUE AS DDD_VALUE, -- DDD值 限定日剂量
  f.DDD_UNIT_CODE AS DDD_UNIT_CODE, -- DDD单位代码
  f.DDD_UNIT_NO AS DDD_UNIT_NO, -- DDD单位编码
  f.DDD_UNIT_DESC AS DDD_UNIT_DESC, -- DDD单位描述
  f.DDD_COUNT AS DDD_COUNT, -- DDD数 消耗DDD数=剂量*数量/DDD值
  f.IVF_FLAG AS IVF_FLAG, -- 静脉输液标志 枚举：98175是,98176否
  f.IV_ROUTE_FLAG AS IV_ROUTE_FLAG, -- 静脉途径标志 枚举：98175是,98176否
  f.IVPUMP_FLAG AS IVPUMP_FLAG, -- 静脉泵标志 枚举：98175是,98176否
  f.AB_FLAG AS AB_FLAG, -- 抗菌药物标志 枚举：98175是,98176否
  f.AB_SPECIAL_FLAG AS AB_SPECIAL_FLAG, -- 特殊抗菌药物标志 枚举：98175是,98176否
  f.KEY_DRUG_MON_FLAG AS KEY_DRUG_MON_FLAG, -- 重点监控药品标志 枚举：98175是,98176否
  f.CURRENT_STATUS AS CURRENT_STATUS, -- 当前记录状态 枚举：1启用,2停用
  f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID, -- 院区标识
  f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO, -- 院区编码
  f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID, -- 医疗机构SOID
  f.HOSPITAL_SOID AS HOSPITAL_SOID, -- 医院SOID
  f.SYS_SOID AS SYS_SOID, -- 系统SOID
  f.IS_DEL AS IS_DEL, -- 逻辑删除
  f.CREATED_AT AS CREATED_AT, -- 创建日期时间
  f.MODIFIED_AT AS MODIFIED_AT, -- 最后修改日期时间
  f.SYS_DATA_SOURCE AS SYS_DATA_SOURCE, -- 数据来源
  f.IS_SYNC AS IS_SYNC, -- 是否同步
  f.LOCAL_CREATED_AT AS LOCAL_CREATED_AT, -- 本地创建时间
  f.LOCAL_MODIFIED_AT AS LOCAL_MODIFIED_AT, -- 本地修改时间
  f.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT, -- 源表创建时间
  f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT, -- 本地表创建时间
  f.PED_DEPT_FLAG AS PED_DEPT_FLAG, -- 儿科科室标志 枚举：98175是,98176否
  f.AB_INJ_IV_FLAG AS AB_INJ_IV_FLAG, -- 抗菌药物注射剂静脉输液标志 枚举：98175是,98176否
  f.TCM_INJ_IV_FLAG AS TCM_INJ_IV_FLAG, -- 中药注射剂静脉输液标志 枚举：98175是,98176否
  f.PPI_INJ_IV_FLAG AS PPI_INJ_IV_FLAG, -- 质子泵抑制剂注射剂静脉使用标志 枚举：98175是,98176否
  f.PN_USE_FLAG AS PN_USE_FLAG, -- 肠外营养使用标志 枚举：98175是,98176否
  f.PN_SINGLE_VIAL_FLAG AS PN_SINGLE_VIAL_FLAG, -- 单瓶输注肠外营养标志 枚举：98175是,98176否
  f.ANTIEM_INJ_IV_FLAG AS ANTIEM_INJ_IV_FLAG, -- 止吐药注射剂静脉输液标志 枚举：98175是,98176否
  f.GC_INJ_IV_FLAG AS GC_INJ_IV_FLAG, -- 糖皮质激素静脉输液标志 枚举：98175是,98176否
  f.ERTAPENEM_FLAG AS ERTAPENEM_FLAG, -- 厄他培南标志 枚举：98175是,98176否
  f.IMIPENEM_FLAG AS IMIPENEM_FLAG, -- 亚胺培南标志 枚举：98175是,98176否
  f.MEROPENEM_FLAG AS MEROPENEM_FLAG, -- 美罗培南标志 枚举：98175是,98176否
  f.BIAPENEM_FLAG AS BIAPENEM_FLAG, -- 比阿培南标志 枚举：98175是,98176否
  f.TIGECYCLINE_FLAG AS TIGECYCLINE_FLAG -- 替加环素标志 枚举：98175是,98176否
FROM
  tmp.tmp_pharm_qctag_inp_drug_99_final f;

