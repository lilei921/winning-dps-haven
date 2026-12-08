-- ============================================================
-- MED_BEAU_OUTP_QCTAG_ENC 烧伤医美_医美门诊就诊事实表 HDW 抽取脚本
-- 目标表: public.MED_BEAU_OUTP_QCTAG_ENC
-- 源库: ods_win60
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；
--       医美项目标志按临床服务项目名称及临床服务手术/药品子表关键词判定；
--       flag 字段按 98175=是、98176=否 输出；
--       仅写入有整形美容治疗项目的门诊就诊；
--       不使用通配字段和公共表表达式。
-- ============================================================
-- ------------------------------------------------------------
-- Step 0: 主增量临时表 —— 捕获所有涉及的门诊就诊
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_main;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_main (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC NUMERIC,
    HOSPITAL_SOID VARCHAR(64),
    HOSPITAL_SOID_SRC NUMERIC,
    HOSP_SCOPE_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64)
  );

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_main (
    ENCOUNTER_ID,
    ENCOUNTER_ID_SRC,
    HOSPITAL_SOID,
    HOSPITAL_SOID_SRC,
    HOSP_SCOPE_SOID,
    SYS_SOID
  )
SELECT
  DISTINCT CAST(oe.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
  oe.encounter_id AS ENCOUNTER_ID_SRC,
  CAST(COALESCE(hos.id, '1') AS VARCHAR) AS HOSPITAL_SOID,
  oe.hospital_soid AS HOSPITAL_SOID_SRC,
  CAST(COALESCE(org.id, '1') AS VARCHAR) AS HOSP_SCOPE_SOID,
  'WIN60' AS SYS_SOID
FROM
  ods_win60.outpatient_encounter oe
  LEFT JOIN public.basedata_organization AS hos
    ON CAST(oe.hospital_area_id AS VARCHAR) = hos.code
    AND hos.is_del = '0'
  LEFT JOIN public.basedata_organization AS org
    ON CAST(oe.hospital_soid AS VARCHAR) = org.code
    AND org.is_del = '0'
  LEFT JOIN ods_win60.outpatient_record orc
    ON oe.encounter_id = orc.encounter_id
    AND oe.hospital_soid = orc.hospital_soid
  LEFT JOIN ods_win60.diagnosis_encounter de
    ON oe.encounter_id = de.encounter_id
    AND oe.hospital_soid = de.hospital_soid
  LEFT JOIN ods_win60.diagnosis_principal dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
  LEFT JOIN ods_win60.clinical_order co
    ON oe.encounter_id = co.encounter_id
    AND oe.hospital_soid = co.hospital_soid
  LEFT JOIN ods_win60.clinical_order_item coi
    ON co.cli_order_id = coi.cli_order_id
  LEFT JOIN ods_win60.clinical_service cs
    ON coi.cs_id = cs.cs_id
  LEFT JOIN ods_win60.clinical_service_surgery css
    ON cs.cs_id = css.cs_id
  LEFT JOIN ods_win60.clinical_service_medication csm
    ON cs.cs_id = csm.cs_id
  LEFT JOIN ods_win60.emr_set es
    ON oe.encounter_id = es.encounter_id
    AND oe.hospital_soid = es.hospital_soid
  LEFT JOIN ods_win60.emr_record_content erc
    ON es.emr_id = erc.emr_id
  LEFT JOIN ods_win60.outp_med_dispense_detail omd
    ON oe.encounter_id = omd.encounter_id
    AND oe.hospital_soid = omd.hospital_soid
WHERE
  COALESCE(oe.lake_del_flag, 0) = 0
  AND (
    oe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR orc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR dp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR co.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR coi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR cs.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR css.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR csm.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR erc.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR omd.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
  );

CREATE INDEX idx_tmp_med_beau_outp_main_key
  ON tmp.tmp_med_beau_outp_qctag_enc_main (ENCOUNTER_ID, SYS_SOID, HOSP_SCOPE_SOID);

-- ------------------------------------------------------------
-- Step 1: 基础信息临时表
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_01_base;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_01_base (
    ENCOUNTER_ID VARCHAR(64),
    ENCOUNTER_ID_SRC NUMERIC,
    ENCOUNTER_TYPE_CODE VARCHAR(64),
    ENCOUNTER_TYPE_NO VARCHAR(64),
    ENCOUNTER_TYPE_NAME VARCHAR(128),
    PERSON_ID VARCHAR(64),
    FULL_NAME VARCHAR(128),
    BIRTH_DATE DATE,
    GENDER_CODE VARCHAR(64),
    GENDER_NO VARCHAR(64),
    GENDER_NAME VARCHAR(128),
    RECORD_AT TIMESTAMP,
    VISIT_AT TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    HOSP_SCOPE_SOID VARCHAR(64),
    HOSPITAL_SOID VARCHAR(64),
    SYS_SOID VARCHAR(64),
    IS_DEL SMALLINT,
    CREATED_AT TIMESTAMP,
    MODIFIED_AT TIMESTAMP,
    SOURCE_TABLE_CREATED_AT VARCHAR(64)
  );

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_01_base (
    ENCOUNTER_ID,
    ENCOUNTER_ID_SRC,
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    MODIFIED_AT,
    SOURCE_TABLE_CREATED_AT
  )
SELECT
  m.ENCOUNTER_ID,
  m.ENCOUNTER_ID_SRC,
  CAST(oe.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
  CAST(oe.person_id AS VARCHAR) AS PERSON_ID,
  CAST(COALESCE(oe.patient_name, orc.full_name) AS VARCHAR) AS FULL_NAME,
  CAST(orc.birth_date AS DATE) AS BIRTH_DATE,
  CAST(orc.gender_code AS VARCHAR) AS GENDER_CODE,
  gender_vs.value_no AS GENDER_NO,
  gender_vs.value_desc AS GENDER_NAME,
  COALESCE(oe.first_finish_at, oe.last_finish_at, oe.visited_at) AS RECORD_AT,
  COALESCE(oe.visited_at, oe.scheduled_at, oe.first_visited_at) AS VISIT_AT,
  CAST(COALESCE(oe.visited_dept_id, oe.enc_dept_id) AS VARCHAR) AS DEPT_ID,
  COALESCE(oe.visited_dept_no, oe.enc_dept_no) AS DEPT_NO,
  COALESCE(oe.visited_dept_name, oe.enc_dept_name) AS DEPT_NAME,
  CAST(oe.visited_doctor_id AS VARCHAR) AS DOCTOR_ID,
  oe.visited_doctor_no AS DOCTOR_NO,
  oe.visited_doctor_name AS DOCTOR_NAME,
  m.HOSP_SCOPE_SOID,
  m.HOSPITAL_SOID,
  m.SYS_SOID,
  CAST(COALESCE(oe.lake_del_flag, 0) AS SMALLINT) AS IS_DEL,
  oe.created_at AS CREATED_AT,
  oe.modified_at AS MODIFIED_AT,
  CAST(oe.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT
FROM
  tmp.tmp_med_beau_outp_qctag_enc_main AS m
  INNER JOIN ods_win60.outpatient_encounter AS oe
    ON m.ENCOUNTER_ID_SRC = oe.encounter_id
    AND m.HOSPITAL_SOID_SRC = oe.hospital_soid
  LEFT JOIN ods_win60.outpatient_record AS orc
    ON oe.encounter_id = orc.encounter_id
    AND oe.hospital_soid = orc.hospital_soid
  LEFT JOIN public.value_set AS enc_type_vs
    ON CAST(oe.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
  LEFT JOIN public.value_set AS gender_vs
    ON CAST(orc.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
  COALESCE(oe.lake_del_flag, 0) = 0;

CREATE INDEX idx_tmp_med_beau_outp_01_base_key
  ON tmp.tmp_med_beau_outp_qctag_enc_01_base (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- Step 2: 诊断信息临时表
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_02_diag;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_02_diag (
    ENCOUNTER_ID VARCHAR(64),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(128),
    STD_DX_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_02_diag (
    ENCOUNTER_ID,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    STD_DX_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  MAX(
    CASE
      WHEN dp.diagnosis_pri_sec_code = 98451 THEN dp.diagnosis_no
    END
  ) AS PRIMARY_DIAG_NO,
  MAX(
    CASE
      WHEN dp.diagnosis_pri_sec_code = 98451 THEN dp.diagnosis_desc
    END
  ) AS PRIMARY_DIAG_NAME,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(dp.standard_diagnosis_flag, 0) = 1 THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS STD_DX_FLAG
FROM
  tmp.tmp_med_beau_outp_qctag_enc_main AS m
  LEFT JOIN ods_win60.diagnosis_encounter AS de
    ON m.ENCOUNTER_ID_SRC = de.encounter_id
    AND m.HOSPITAL_SOID_SRC = de.hospital_soid
  LEFT JOIN ods_win60.diagnosis_principal AS dp
    ON de.diagnosis_encounter_id = dp.diagnosis_encounter_id
   AND COALESCE(dp.lake_del_flag, 0) = 0
WHERE
  COALESCE(de.lake_del_flag, 0) = 0
   OR de.encounter_id IS NULL
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_med_beau_outp_02_diag_key
  ON tmp.tmp_med_beau_outp_qctag_enc_02_diag (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- Step 3: 医美项目标志临时表
--   依据 clinical_order_item + clinical_service + 子表
--   按项目名称关键词判定整形美容手术/注射美容/光电治疗/材料类型
--   使用 LEFT JOIN 保证无医嘱的就诊也能获得默认 98176 标志
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_03_item;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_03_item (
    ENCOUNTER_ID VARCHAR(64),
    AESTH_SURG_FLAG VARCHAR(8),
    AESTH_INJ_FLAG VARCHAR(8),
    AESTH_PHOTO_THER_FLAG VARCHAR(8),
    AESTH_THER_FLAG VARCHAR(8),
    AESTH_INJ_BTX_FLAG VARCHAR(8),
    AESTH_INJ_HA_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_03_item (
    ENCOUNTER_ID,
    AESTH_SURG_FLAG,
    AESTH_INJ_FLAG,
    AESTH_PHOTO_THER_FLAG,
    AESTH_THER_FLAG,
    AESTH_INJ_BTX_FLAG,
    AESTH_INJ_HA_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN css.cs_id IS NOT NULL
          AND (
            COALESCE(cs.cs_name, '') ~ '重睑|睑袋|脂肪抽吸|吸脂|面部提拉|隆乳|乳房再造|肿瘤切除|瘢痕修整|毛发移植|阴道紧缩|皮瓣|假体隆|隆鼻|隆颏|吸脂填充|眼综合|鼻综合|除皱|拉皮|眼袋|切眉|酒窝|唇形|乳头|乳晕|包茎|包皮|处女膜|小阴唇'
            OR COALESCE(coi.cli_order_item_content, '') ~ '重睑|睑袋|脂肪抽吸|吸脂|面部提拉|隆乳|乳房再造|肿瘤切除|瘢痕修整|毛发移植|阴道紧缩|皮瓣|假体隆|隆鼻|隆颏|吸脂填充|眼综合|鼻综合|除皱|拉皮|眼袋|切眉'
          ) THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_SURG_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN (
          COALESCE(cs.cs_name, '') ~ '注射|肉毒|玻尿|透明质酸|填充|水光|针剂'
          OR COALESCE(coi.cli_order_item_content, '') ~ '注射|肉毒|玻尿|透明质酸|填充|水光|针剂'
          OR (
            csm.cs_id IS NOT NULL
            AND (
              COALESCE(csm.cadn_chinese, '') ~ '肉毒|玻尿|透明质酸'
              OR COALESCE(csm.chemical_name, '') ~ '肉毒|玻尿|透明质酸|Botox|hyaluronic'
            )
          )
        ) THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN (
          COALESCE(cs.cs_name, '') ~ '激光|光子|射频|超声|光电|热玛吉|脱毛|祛斑|嫩肤|红蓝光|光动力|点阵|皮秒|冰点|电波拉皮|E光|IPL|OPT|DPL'
          OR COALESCE(coi.cli_order_item_content, '') ~ '激光|光子|射频|超声|光电|热玛吉|脱毛|祛斑|嫩肤|红蓝光|光动力|点阵|皮秒|冰点|电波拉皮|E光|IPL|OPT|DPL'
        ) THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_PHOTO_THER_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN css.cs_id IS NOT NULL
          AND (
            COALESCE(cs.cs_name, '') ~ '重睑|睑袋|脂肪抽吸|吸脂|面部提拉|隆乳|乳房再造|肿瘤切除|瘢痕修整|毛发移植|阴道紧缩|皮瓣|假体隆|隆鼻|隆颏|吸脂填充|眼综合|鼻综合|除皱|拉皮|眼袋|切眉|酒窝|唇形|乳头|乳晕|包茎|包皮|处女膜|小阴唇'
            OR COALESCE(coi.cli_order_item_content, '') ~ '重睑|睑袋|脂肪抽吸|吸脂|面部提拉|隆乳|乳房再造|肿瘤切除|瘢痕修整|毛发移植|阴道紧缩|皮瓣|假体隆|隆鼻|隆颏|吸脂填充|眼综合|鼻综合|除皱|拉皮|眼袋|切眉'
          ) THEN 1
        WHEN (
          COALESCE(cs.cs_name, '') ~ '注射|肉毒|玻尿|透明质酸|填充|水光|针剂'
          OR COALESCE(coi.cli_order_item_content, '') ~ '注射|肉毒|玻尿|透明质酸|填充|水光|针剂'
          OR (
            csm.cs_id IS NOT NULL
            AND (
              COALESCE(csm.cadn_chinese, '') ~ '肉毒|玻尿|透明质酸'
              OR COALESCE(csm.chemical_name, '') ~ '肉毒|玻尿|透明质酸|Botox|hyaluronic'
            )
          )
        ) THEN 1
        WHEN (
          COALESCE(cs.cs_name, '') ~ '激光|光子|射频|超声|光电|热玛吉|脱毛|祛斑|嫩肤|红蓝光|光动力|点阵|皮秒|冰点|电波拉皮|E光|IPL|OPT|DPL'
          OR COALESCE(coi.cli_order_item_content, '') ~ '激光|光子|射频|超声|光电|热玛吉|脱毛|祛斑|嫩肤|红蓝光|光动力|点阵|皮秒|冰点|电波拉皮|E光|IPL|OPT|DPL'
        ) THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_THER_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN (
          COALESCE(csm.cadn_chinese, '') ~ '肉毒'
          OR COALESCE(csm.chemical_name, '') ~ '肉毒|Botox|botulinum|onabotulinum|abobotulinum|incobotulinum'
          OR COALESCE(cs.cs_name, '') ~ '肉毒'
          OR COALESCE(coi.cli_order_item_content, '') ~ '肉毒|保妥适|衡力|吉适|乐提葆'
        ) THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_BTX_FLAG,
  CASE
    WHEN MAX(
      CASE
        WHEN (
          COALESCE(csm.cadn_chinese, '') ~ '玻尿|透明质酸'
          OR COALESCE(csm.chemical_name, '') ~ '玻尿|透明质酸|hyaluronic|Hyaluronic|HYALURONIC'
          OR COALESCE(cs.cs_name, '') ~ '玻尿|透明质酸'
          OR COALESCE(coi.cli_order_item_content, '') ~ '玻尿|透明质酸|瑞蓝|乔雅登|海薇|润百颜|艾莉薇|伊婉|法思丽|姣兰|嗨体'
        ) THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_HA_FLAG
FROM
  tmp.tmp_med_beau_outp_qctag_enc_main AS m
  LEFT JOIN ods_win60.clinical_order AS co
    ON m.ENCOUNTER_ID_SRC = co.encounter_id
    AND m.HOSPITAL_SOID_SRC = co.hospital_soid
    AND COALESCE(co.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.clinical_order_item AS coi
    ON co.cli_order_id = coi.cli_order_id
    AND COALESCE(coi.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.clinical_service AS cs
    ON coi.cs_id = cs.cs_id
  LEFT JOIN ods_win60.clinical_service_surgery AS css
    ON cs.cs_id = css.cs_id
  LEFT JOIN ods_win60.clinical_service_medication AS csm
    ON cs.cs_id = csm.cs_id
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_med_beau_outp_03_item_key
  ON tmp.tmp_med_beau_outp_qctag_enc_03_item (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- Step 4: 电子病历使用标志临时表
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_04_emr;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_04_emr (
    ENCOUNTER_ID VARCHAR(64),
    EMR_RECORD_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_04_emr (
    ENCOUNTER_ID,
    EMR_RECORD_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN es.emr_id IS NOT NULL THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS EMR_RECORD_FLAG
FROM
  tmp.tmp_med_beau_outp_qctag_enc_main AS m
  LEFT JOIN ods_win60.emr_set AS es
    ON m.ENCOUNTER_ID_SRC = es.encounter_id
    AND m.HOSPITAL_SOID_SRC = es.hospital_soid
    AND COALESCE(es.lake_del_flag, 0) = 0
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_med_beau_outp_04_emr_key
  ON tmp.tmp_med_beau_outp_qctag_enc_04_emr (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- Step 5: 门诊用药标志临时表
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_05_med;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_05_med (
    ENCOUNTER_ID VARCHAR(64),
    OUTP_MED_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_05_med (
    ENCOUNTER_ID,
    OUTP_MED_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN omd.outp_med_disp_detail_id IS NOT NULL THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS OUTP_MED_FLAG
FROM
  tmp.tmp_med_beau_outp_qctag_enc_main AS m
  LEFT JOIN ods_win60.outp_med_dispense_detail AS omd
    ON m.ENCOUNTER_ID_SRC = omd.encounter_id
    AND m.HOSPITAL_SOID_SRC = omd.hospital_soid
    AND COALESCE(omd.lake_del_flag, 0) = 0
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_med_beau_outp_05_med_key
  ON tmp.tmp_med_beau_outp_qctag_enc_05_med (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- Step 6: 注射美容并发症标志临时表
--   通过电子病历内容关键词判定注射美容后不良反应/并发症
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_06_compl;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_06_compl (
    ENCOUNTER_ID VARCHAR(64),
    AESTH_INJ_COMPL_FLAG VARCHAR(8)
  );

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_06_compl (
    ENCOUNTER_ID,
    AESTH_INJ_COMPL_FLAG
  )
SELECT
  m.ENCOUNTER_ID,
  CASE
    WHEN MAX(
      CASE
        WHEN COALESCE(erc.emr_content_plain_text, '') ~ '注射.*(并发症|不良反应|过敏|感染|坏死|栓塞|血管危象|肉芽肿|结节|脓肿|溃烂|色素沉着|皮肤坏死)'
          OR COALESCE(oes.emr_section_plain_text, '') ~ '注射.*(并发症|不良反应|过敏|感染|坏死|栓塞|血管危象|肉芽肿|结节|脓肿|溃烂|色素沉着|皮肤坏死)'
        THEN 1
        ELSE 0
      END
    ) = 1 THEN '98175'
    ELSE '98176'
  END AS AESTH_INJ_COMPL_FLAG
FROM
  tmp.tmp_med_beau_outp_qctag_enc_main AS m
  LEFT JOIN ods_win60.emr_set AS es
    ON m.ENCOUNTER_ID_SRC = es.encounter_id
    AND m.HOSPITAL_SOID_SRC = es.hospital_soid
    AND COALESCE(es.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.emr_record_content AS erc
    ON es.emr_id = erc.emr_id
    AND es.hospital_soid = erc.hospital_soid
    AND COALESCE(erc.lake_del_flag, 0) = 0
  LEFT JOIN ods_win60.outp_emr_section AS oes
    ON es.emr_id = oes.emr_id
    AND es.hospital_soid = oes.hospital_soid
    AND COALESCE(oes.lake_del_flag, 0) = 0
GROUP BY
  m.ENCOUNTER_ID;

CREATE INDEX idx_tmp_med_beau_outp_06_compl_key
  ON tmp.tmp_med_beau_outp_qctag_enc_06_compl (ENCOUNTER_ID);

-- ------------------------------------------------------------
-- Step 99: 最终汇总临时表 —— 仅包含有整形美容治疗项目的就诊
-- ------------------------------------------------------------
DROP TABLE
  IF EXISTS tmp.tmp_med_beau_outp_qctag_enc_99_final;

CREATE TABLE
  tmp.tmp_med_beau_outp_qctag_enc_99_final (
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
    RECORD_AT TIMESTAMP,
    VISIT_AT TIMESTAMP,
    DEPT_ID VARCHAR(64),
    DEPT_NO VARCHAR(32),
    DEPT_NAME VARCHAR(64),
    DOCTOR_ID VARCHAR(64),
    DOCTOR_NO VARCHAR(64),
    DOCTOR_NAME VARCHAR(128),
    EMR_RECORD_FLAG VARCHAR(8),
    STD_DX_FLAG VARCHAR(8),
    PRIMARY_DIAG_NO VARCHAR(64),
    PRIMARY_DIAG_NAME VARCHAR(128),
    OUTP_MED_FLAG VARCHAR(8),
    AESTH_DEPT_FLAG VARCHAR(8),
    AESTH_SURG_FLAG VARCHAR(8),
    AESTH_INJ_FLAG VARCHAR(8),
    AESTH_PHOTO_THER_FLAG VARCHAR(8),
    AESTH_THER_FLAG VARCHAR(8),
    AESTH_INJ_BTX_FLAG VARCHAR(8),
    AESTH_INJ_HA_FLAG VARCHAR(8),
    AESTH_INJ_COMPL_FLAG VARCHAR(8),
    CURRENT_STATUS VARCHAR(64),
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

INSERT INTO
  tmp.tmp_med_beau_outp_qctag_enc_99_final (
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    DOCTOR_ID,
    DOCTOR_NO,
    DOCTOR_NAME,
    EMR_RECORD_FLAG,
    STD_DX_FLAG,
    PRIMARY_DIAG_NO,
    PRIMARY_DIAG_NAME,
    OUTP_MED_FLAG,
    AESTH_DEPT_FLAG,
    AESTH_SURG_FLAG,
    AESTH_INJ_FLAG,
    AESTH_PHOTO_THER_FLAG,
    AESTH_THER_FLAG,
    AESTH_INJ_BTX_FLAG,
    AESTH_INJ_HA_FLAG,
    AESTH_INJ_COMPL_FLAG,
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
  b.RECORD_AT AS RECORD_AT,
  b.VISIT_AT AS VISIT_AT,
  b.DEPT_ID AS DEPT_ID,
  b.DEPT_NO AS DEPT_NO,
  b.DEPT_NAME AS DEPT_NAME,
  b.DOCTOR_ID AS DOCTOR_ID,
  b.DOCTOR_NO AS DOCTOR_NO,
  b.DOCTOR_NAME AS DOCTOR_NAME,
  COALESCE(e.EMR_RECORD_FLAG, '98176') AS EMR_RECORD_FLAG,
  COALESCE(d.STD_DX_FLAG, '98176') AS STD_DX_FLAG,
  d.PRIMARY_DIAG_NO AS PRIMARY_DIAG_NO,
  d.PRIMARY_DIAG_NAME AS PRIMARY_DIAG_NAME,
  COALESCE(md.OUTP_MED_FLAG, '98176') AS OUTP_MED_FLAG,
  '98175' AS AESTH_DEPT_FLAG,
  COALESCE(it.AESTH_SURG_FLAG, '98176') AS AESTH_SURG_FLAG,
  COALESCE(it.AESTH_INJ_FLAG, '98176') AS AESTH_INJ_FLAG,
  COALESCE(it.AESTH_PHOTO_THER_FLAG, '98176') AS AESTH_PHOTO_THER_FLAG,
  COALESCE(it.AESTH_THER_FLAG, '98176') AS AESTH_THER_FLAG,
  COALESCE(it.AESTH_INJ_BTX_FLAG, '98176') AS AESTH_INJ_BTX_FLAG,
  COALESCE(it.AESTH_INJ_HA_FLAG, '98176') AS AESTH_INJ_HA_FLAG,
  COALESCE(cm.AESTH_INJ_COMPL_FLAG, '98176') AS AESTH_INJ_COMPL_FLAG,
  CASE
    WHEN COALESCE(b.IS_DEL, 0) = 0 THEN '1'
    ELSE '2'
  END AS CURRENT_STATUS,
  b.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
  b.HOSPITAL_SOID AS HOSPITAL_SOID,
  b.SYS_SOID AS SYS_SOID,
  b.IS_DEL AS IS_DEL,
  b.CREATED_AT AS CREATED_AT,
  b.MODIFIED_AT AS MODIFIED_AT,
  'WIN60' AS SYS_DATA_SOURCE,
  '0' AS IS_SYNC,
  clock_timestamp() AS LOCAL_CREATED_AT,
  clock_timestamp() AS LOCAL_MODIFIED_AT,
  b.SOURCE_TABLE_CREATED_AT AS SOURCE_TABLE_CREATED_AT,
  CAST(clock_timestamp() AS VARCHAR) AS LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_med_beau_outp_qctag_enc_01_base AS b
  INNER JOIN tmp.tmp_med_beau_outp_qctag_enc_03_item AS it
    ON b.ENCOUNTER_ID = it.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_outp_qctag_enc_02_diag AS d
    ON b.ENCOUNTER_ID = d.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_outp_qctag_enc_04_emr AS e
    ON b.ENCOUNTER_ID = e.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_outp_qctag_enc_05_med AS md
    ON b.ENCOUNTER_ID = md.ENCOUNTER_ID
  LEFT JOIN tmp.tmp_med_beau_outp_qctag_enc_06_compl AS cm
    ON b.ENCOUNTER_ID = cm.ENCOUNTER_ID
WHERE
  it.AESTH_THER_FLAG = '98175';

-- ------------------------------------------------------------
-- 增量删除目标表
-- ------------------------------------------------------------
DELETE FROM
  public.MED_BEAU_OUTP_QCTAG_ENC AS t
  USING tmp.tmp_med_beau_outp_qctag_enc_99_final AS f
WHERE
  t.ENCOUNTER_ID = f.ENCOUNTER_ID
  AND t.SYS_SOID = f.SYS_SOID
  AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID;

-- ------------------------------------------------------------
-- 最终写入目标表
-- ------------------------------------------------------------
INSERT INTO
  public.MED_BEAU_OUTP_QCTAG_ENC (
    ENCOUNTER_ID,
    -- 就诊标识 注释与示例：关联OUTP_ENCOUNTER表
    ENCOUNTER_TYPE_CODE,
    -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
    ENCOUNTER_TYPE_NO,
    -- 就诊类型编码 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
    ENCOUNTER_TYPE_NAME,
    -- 就诊类型名称
    PERSON_ID,
    -- 个人信息标识 注释与示例：关联PERSON表
    FULL_NAME,
    -- 姓名
    BIRTH_DATE,
    -- 出生日期
    GENDER_CODE,
    -- 性别代码 术语或枚举：12535 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别
    GENDER_NO,
    -- 性别编码
    GENDER_NAME,
    -- 性别名称
    RECORD_AT,
    -- 记录时间
    VISIT_AT,
    -- 就诊时间
    DEPT_ID,
    -- 科室标识 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NO,
    -- 科室编码 注释与示例：关联字典表科室DICT_DEPT
    DEPT_NAME,
    -- 科室名称
    DOCTOR_ID,
    -- 医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    DOCTOR_NO,
    -- 医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码
    DOCTOR_NAME,
    -- 医生姓名
    EMR_RECORD_FLAG,
    -- 电子病历使用标志 术语或枚举：98175:是,98176:否 注释与示例：门诊就诊使用电子病历系统书写病历
    STD_DX_FLAG,
    -- 标准诊断使用标志 术语或枚举：98175:是,98176:否 注释与示例：门诊病历诊断使用符合《疾病分类与代码国家临床版》规范的标准诊断编码
    PRIMARY_DIAG_NO,
    -- 主诊断编码 注释与示例：ICD-10编码
    PRIMARY_DIAG_NAME,
    -- 主诊断名称 注释与示例：ICD-10诊断名称
    OUTP_MED_FLAG,
    -- 门诊用药标志 术语或枚举：98175:是,98176:否 注释与示例：配合药学统计门诊用药人次
    AESTH_DEPT_FLAG,
    -- 医疗美容就诊标志 术语或枚举：98175:是,98176:否
    AESTH_SURG_FLAG,
    -- 整形美容手术项目标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_FLAG,
    -- 注射美容项目标志 术语或枚举：98175:是,98176:否
    AESTH_PHOTO_THER_FLAG,
    -- 光电治疗项目标志 术语或枚举：98175:是,98176:否
    AESTH_THER_FLAG,
    -- 整形美容治疗标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_BTX_FLAG,
    -- A型肉毒毒素注射标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_HA_FLAG,
    -- 玻尿酸注射标志 术语或枚举：98175:是,98176:否
    AESTH_INJ_COMPL_FLAG,
    -- 注射美容并发症标志 术语或枚举：98175:是,98176:否
    CURRENT_STATUS,
    -- 当前记录状态 术语或枚举：1:启用,2:停用
    HOSP_SCOPE_SOID,
    -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
    HOSPITAL_SOID,
    -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID
    SYS_SOID,
    -- 系统SOID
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
  f.ENCOUNTER_ID,
  -- 就诊标识 注释与示例：关联OUTP_ENCOUNTER表
  f.ENCOUNTER_TYPE_CODE,
  -- 就诊类型代码 术语或枚举：97746 注释与示例：138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他
  f.ENCOUNTER_TYPE_NO,
  -- 就诊类型编码 术语或枚举：1:门诊,2:急诊,3:体检,4:住院,10:临床试验
  f.ENCOUNTER_TYPE_NAME,
  -- 就诊类型名称
  f.PERSON_ID,
  -- 个人信息标识 注释与示例：关联PERSON表
  f.FULL_NAME,
  -- 姓名
  f.BIRTH_DATE,
  -- 出生日期
  f.GENDER_CODE,
  -- 性别代码 术语或枚举：12535 注释与示例：50601:未知的性别,50602:男性,50603:女性,50604:未说明的性别
  f.GENDER_NO,
  -- 性别编码
  f.GENDER_NAME,
  -- 性别名称
  f.RECORD_AT,
  -- 记录时间
  f.VISIT_AT,
  -- 就诊时间
  f.DEPT_ID,
  -- 科室标识 注释与示例：关联字典表科室DICT_DEPT
  f.DEPT_NO,
  -- 科室编码 注释与示例：关联字典表科室DICT_DEPT
  f.DEPT_NAME,
  -- 科室名称
  f.DOCTOR_ID,
  -- 医生标识 注释与示例：关联DICT_EMPLOYEE字典-员工代码
  f.DOCTOR_NO,
  -- 医生工号 注释与示例：关联DICT_EMPLOYEE字典-员工代码
  f.DOCTOR_NAME,
  -- 医生姓名
  f.EMR_RECORD_FLAG,
  -- 电子病历使用标志 术语或枚举：98175:是,98176:否 注释与示例：门诊就诊使用电子病历系统书写病历
  f.STD_DX_FLAG,
  -- 标准诊断使用标志 术语或枚举：98175:是,98176:否 注释与示例：门诊病历诊断使用符合《疾病分类与代码国家临床版》规范的标准诊断编码
  f.PRIMARY_DIAG_NO,
  -- 主诊断编码 注释与示例：ICD-10编码
  f.PRIMARY_DIAG_NAME,
  -- 主诊断名称 注释与示例：ICD-10诊断名称
  f.OUTP_MED_FLAG,
  -- 门诊用药标志 术语或枚举：98175:是,98176:否 注释与示例：配合药学统计门诊用药人次
  f.AESTH_DEPT_FLAG,
  -- 医疗美容就诊标志 术语或枚举：98175:是,98176:否
  f.AESTH_SURG_FLAG,
  -- 整形美容手术项目标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_FLAG,
  -- 注射美容项目标志 术语或枚举：98175:是,98176:否
  f.AESTH_PHOTO_THER_FLAG,
  -- 光电治疗项目标志 术语或枚举：98175:是,98176:否
  f.AESTH_THER_FLAG,
  -- 整形美容治疗标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_BTX_FLAG,
  -- A型肉毒毒素注射标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_HA_FLAG,
  -- 玻尿酸注射标志 术语或枚举：98175:是,98176:否
  f.AESTH_INJ_COMPL_FLAG,
  -- 注射美容并发症标志 术语或枚举：98175:是,98176:否
  f.CURRENT_STATUS,
  -- 当前记录状态 术语或枚举：1:启用,2:停用
  f.HOSP_SCOPE_SOID,
  -- 医疗机构SOID 注释与示例：填写业务数据所属医疗机构(具体ID值由主数据管理提供)
  f.HOSPITAL_SOID,
  -- 医院SOID 注释与示例：填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID
  f.SYS_SOID,
  -- 系统SOID
  f.IS_DEL,
  -- 逻辑删除
  f.CREATED_AT,
  -- 创建日期时间
  f.MODIFIED_AT,
  -- 最后修改日期时间
  f.SYS_DATA_SOURCE,
  -- SYS_DATA_SOURCE
  f.IS_SYNC,
  -- IS_SYNC
  f.LOCAL_CREATED_AT,
  -- LOCAL_CREATED_AT
  f.LOCAL_MODIFIED_AT,
  -- LOCAL_MODIFIED_AT
  f.SOURCE_TABLE_CREATED_AT,
  -- SOURCE_TABLE_CREATED_AT
  f.LOCAL_TABLE_CREATED_AT
  -- LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_med_beau_outp_qctag_enc_99_final AS f;

