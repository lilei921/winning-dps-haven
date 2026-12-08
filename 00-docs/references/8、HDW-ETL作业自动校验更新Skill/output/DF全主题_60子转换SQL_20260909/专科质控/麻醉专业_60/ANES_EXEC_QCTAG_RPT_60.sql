-- ============================================================
-- ANES_EXEC_QCTAG_RPT 麻醉专业质控 HDW 抽取脚本
-- 目标表：public.anes_exec_qctag_rpt
-- 源库：ods
-- 目标库：public
-- 规则：主临时表按参与 ODS 表 lake_modified_at >= ${TIMESTAMP} 捕获增量主键，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_main;

CREATE TABLE
  tmp.tmp_anes_exec_qctag_rpt_main (
    anes_exec_qctag_rpt_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    regoptid varchar(64)
  );

INSERT INTO
  tmp.tmp_anes_exec_qctag_rpt_main (
    anes_exec_qctag_rpt_id,
    sys_soid,
    hosp_scope_soid,
    regoptid
  )
SELECT
  DISTINCT CAST(a.REGOPTID AS varchar) AS anes_exec_qctag_rpt_id,
  CAST('WN_SM' AS varchar) AS sys_soid,
  CAST(org.id AS varchar) AS hosp_scope_soid,
  CAST(a.REGOPTID AS varchar) AS regoptid
FROM
  ods_wn_sm.TH_BUSI_OPERATION_INFO a
  LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY h ON a.BEID = h.BEID
  LEFT JOIN public.basedata_organization org ON h.BEID = org.CODE
  AND org.is_del = '0'
  LEFT JOIN ods_wn_sm.TH_BUSI_DOC_ANAES_REC c ON a.REGOPTID = c.REGOPTID
  LEFT JOIN ods_wn_sm.TH_BUSI_ANAES_QUALITY_CONTROL e ON a.REGOPTID = e.REGOPTID
  LEFT JOIN ods_wn_sm.TH_BUSI_EVT_ANAES_METHOD am_src ON c.ANARECORDID = am_src.DOCID
WHERE
  (
    a.lake_modified_at >= ${TIMESTAMP}
    OR c.lake_modified_at >= ${TIMESTAMP}
    OR e.lake_modified_at >= ${TIMESTAMP}
    OR am_src.lake_modified_at >= ${TIMESTAMP}
    OR h.lake_modified_at >= ${TIMESTAMP}
  );

DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_enc_type;

CREATE TABLE
  tmp.tmp_anes_exec_qctag_rpt_enc_type (
    regoptid varchar(64),
    encounter_type_code varchar(64)
  );

INSERT INTO
  tmp.tmp_anes_exec_qctag_rpt_enc_type (
    regoptid,
    encounter_type_code
  )
SELECT
  m.regoptid,
  CASE
    WHEN COALESCE(a.OPERSOURCE:: text, '') = '1' THEN '138138'
    WHEN COALESCE(a.EMERGENCY:: text, '') = '1' THEN '138139'
    WHEN COALESCE(a.OPERSOURCE:: text, '') = '0' THEN '145235'
    ELSE '138141'
  END AS encounter_type_code
FROM
  tmp.tmp_anes_exec_qctag_rpt_main m
  INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO a ON m.regoptid = a.REGOPTID;

DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_temp_anes_exec_anes_method;

CREATE TABLE
  tmp.tmp_anes_exec_qctag_rpt_temp_anes_exec_anes_method (
    docid varchar(50),
    anamedid varchar(80),
    name varchar(400),
    editname varchar(400),
    method_text varchar(4000)
  );

INSERT INTO
  tmp.tmp_anes_exec_qctag_rpt_temp_anes_exec_anes_method (
    docid,
    anamedid,
    name,
    editname,
    method_text
  )
SELECT
  t.DOCID,
  MAX(t.ANAMEDID) AS ANAMEDID,
  MAX(t.NAME) AS NAME,
  MAX(t.EDITNAME) AS EDITNAME,
  STRING_AGG(
    DISTINCT CONCAT(
      COALESCE(t.NAME, ''),
      ' ',
      COALESCE(t.EDITNAME, '')
    ),
    ' '
  ) AS METHOD_TEXT
FROM
  ods_wn_sm.TH_BUSI_EVT_ANAES_METHOD t
WHERE
  COALESCE(t.lake_del_flag, 0) = 0
GROUP BY
  t.DOCID;

DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_final;

CREATE TABLE
  tmp.tmp_anes_exec_qctag_rpt_final (
    anes_exec_qctag_rpt_id varchar(64),
    anes_exec_id varchar(64),
    surg_exec_id varchar(64),
    surg_schedule_no varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    anes_dept_id varchar(64),
    anes_dept_no varchar(32),
    anes_dept_name varchar(64),
    pre_visit_at timestamp,
    anes_started_at timestamp,
    anes_completed_at timestamp,
    oper_room_entered_at timestamp,
    oper_room_exited_at timestamp,
    pacu_entered_at timestamp,
    pacu_exited_at timestamp,
    anes_method_id varchar(64),
    anes_method_no varchar(64),
    anes_method_name varchar(128),
    anes_asa_grade_code varchar(64),
    anes_asa_grade_no varchar(64),
    anes_asa_grade_name varchar(128),
    anes_count_flag varchar(8),
    anes_dept_flag varchar(8),
    outside_or_flag varchar(8),
    elective_surg_flag varchar(8),
    craniotomy_flag varchar(8),
    delivery_vaginal_flag varchar(8),
    general_anes_flag varchar(8),
    intubation_flag varchar(8),
    regional_anes_flag varchar(8),
    nerve_block_flag varchar(8),
    intraspinal_anes_flag varchar(8),
    combined_anes_flag varchar(8),
    other_anes_flag varchar(8),
    pre_visit_flag varchar(8),
    post_anes_cancel_flag varchar(8),
    temp_monitor_flag varchar(8),
    active_warm_flag varchar(8),
    hypothermia_flag varchar(8),
    pacu_hypo_flag varchar(8),
    intraop_trans_flag varchar(8),
    autotrans_flag varchar(8),
    pacu_delay_flag varchar(8),
    unplan_airway_flag varchar(8),
    extubation_flag varchar(8),
    unplan_icu_flag varchar(8),
    cardiac_arrest_flag varchar(8),
    severe_allergy_flag varchar(8),
    allergy_epi_flag varchar(8),
    aspiration_flag varchar(8),
    tooth_injury_flag varchar(8),
    awareness_flag varchar(8),
    neuro_comp_flag varchar(8),
    hoarseness_flag varchar(8),
    coma_flag varchar(8),
    analgesia_flag varchar(8),
    vas_value numeric(9, 2),
    vas_le3_flag varchar(8),
    analgesia_sat_flag varchar(8),
    anes_24h_arrest_flag varchar(8),
    death_24h_flag varchar(8),
    labor_start_time timestamp,
    anes_start_time timestamp,
    delivery_time timestamp,
    labor_analgesia_flag varchar(8),
    spinal_labor_flag varchar(8),
    nullipara_flag varchar(8),
    vaginal_delivery_flag varchar(8),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp,
    local_modified_at timestamp,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64)
  );

INSERT INTO
  tmp.tmp_anes_exec_qctag_rpt_final (
    anes_exec_qctag_rpt_id,
    anes_exec_id,
    surg_exec_id,
    surg_schedule_no,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    anes_dept_id,
    anes_dept_no,
    anes_dept_name,
    pre_visit_at,
    anes_started_at,
    anes_completed_at,
    oper_room_entered_at,
    oper_room_exited_at,
    pacu_entered_at,
    pacu_exited_at,
    anes_method_id,
    anes_method_no,
    anes_method_name,
    anes_asa_grade_code,
    anes_asa_grade_no,
    anes_asa_grade_name,
    anes_count_flag,
    anes_dept_flag,
    outside_or_flag,
    elective_surg_flag,
    craniotomy_flag,
    delivery_vaginal_flag,
    general_anes_flag,
    intubation_flag,
    regional_anes_flag,
    nerve_block_flag,
    intraspinal_anes_flag,
    combined_anes_flag,
    other_anes_flag,
    pre_visit_flag,
    post_anes_cancel_flag,
    temp_monitor_flag,
    active_warm_flag,
    hypothermia_flag,
    pacu_hypo_flag,
    intraop_trans_flag,
    autotrans_flag,
    pacu_delay_flag,
    unplan_airway_flag,
    extubation_flag,
    unplan_icu_flag,
    cardiac_arrest_flag,
    severe_allergy_flag,
    allergy_epi_flag,
    aspiration_flag,
    tooth_injury_flag,
    awareness_flag,
    neuro_comp_flag,
    hoarseness_flag,
    coma_flag,
    analgesia_flag,
    vas_value,
    vas_le3_flag,
    analgesia_sat_flag,
    anes_24h_arrest_flag,
    death_24h_flag,
    labor_start_time,
    anes_start_time,
    delivery_time,
    labor_analgesia_flag,
    spinal_labor_flag,
    nullipara_flag,
    vaginal_delivery_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
  )
SELECT
  A.REGOPTID as ANES_EXEC_QCTAG_RPT_ID,
  C.ANARECORDID as ANES_EXEC_ID,
  A.REGOPTID as SURG_EXEC_ID,
  A.REGOPTID as SURG_SCHEDULE_NO,
  A.PATIENTID as PERSON_ID,
  A.INHOSPITALNO as ENCOUNTER_ID,
  enc_type.encounter_type_code AS ENCOUNTER_TYPE_CODE,
  enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
  enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
  A.DEPTID as ANES_DEPT_ID,
  A.DEPTID as ANES_DEPT_NO,
  A.DEPTNAME as ANES_DEPT_NAME,
  A.BEFORE_ANES_CHECK_TIME as PRE_VISIT_AT,
  CASE
    WHEN TRIM(COALESCE(C.ANAESSTARTTIME, '')) = '' THEN NULL
    ELSE C.ANAESSTARTTIME:: TIMESTAMP
  END as ANES_STARTED_AT,
  CASE
    WHEN TRIM(COALESCE(C.ANAESENDTIME, '')) = '' THEN NULL
    ELSE C.ANAESENDTIME:: TIMESTAMP
  END as ANES_COMPLETED_AT,
  CASE
    WHEN TRIM(COALESCE(C.INOPERROOMTIME, '')) = '' THEN NULL
    ELSE C.INOPERROOMTIME:: TIMESTAMP
  END as OPER_ROOM_ENTERED_AT,
  CASE
    WHEN TRIM(COALESCE(C.OUTOPERROOMTIME, '')) = '' THEN NULL
    ELSE C.OUTOPERROOMTIME:: TIMESTAMP
  END as OPER_ROOM_EXITED_AT,
  D.ENTERTIME as PACU_ENTERED_AT,
  D.EXITTIME as PACU_EXITED_AT,
  am.ANAMEDID as ANES_METHOD_ID,
  am.ANAMEDID as ANES_METHOD_NO,
  am.NAME as ANES_METHOD_NAME,
  asa.CODEVALUE as ANES_ASA_GRADE_CODE,
  asa.CODEVALUE as ANES_ASA_GRADE_NO,
  asa.CODENAME as ANES_ASA_GRADE_NAME,
  '98175' as ANES_COUNT_FLAG,
  CASE
    WHEN COALESCE(A.DEPTNAME, '') LIKE '%麻醉%'
    OR TRIM(COALESCE(B.ANESTHETISTID:: text, '')) <> ''
    OR TRIM(COALESCE(B.CIRCUANESTHETISTID:: text, '')) <> '' THEN '98175'
    ELSE '98176'
  END as ANES_DEPT_FLAG,
  CASE
    WHEN (E.OUT_OPERATION_ROOM):: int = 1 THEN '98175'
    ELSE '98176'
  END as OUTSIDE_OR_FLAG,
  case
    when COALESCE(A.EMERGENCY:: text, '') <> '1'
    and COALESCE(sslx.CODENAME, '') !~ '急诊' then '98175'
    else '98176'
  END as ELECTIVE_SURG_FLAG,
  CASE
    WHEN COALESCE(E.CRANIAL_SURGERY:: text, '') = '1'
    OR COALESCE(C.REALOPERNAME, '') ~ '(颅|脑|开颅|颅内|颅骨|脑室|脑膜|垂体|神经外)'
    OR COALESCE(A.DESIGNEDOPTNAME, '') ~ '(颅|脑|开颅|颅内|颅骨|脑室|脑膜|垂体|神经外)' THEN '98175'
    ELSE '98176'
  END as CRANIOTOMY_FLAG,
  CASE
    WHEN COALESCE(E.VAGINAL_DELIVERY:: text, '') = '1'
    AND COALESCE(E.SPINAL_CANAL_TO_CAESAREAN:: text, '0') <> '1' THEN '98175'
    ELSE '98176'
  END as DELIVERY_VAGINAL_FLAG,
  CASE
    WHEN COALESCE(A.ISLOCALANAES:: text, '') = '0'
    OR COALESCE(A.DESIGNEDANAESMETHODNAME, '') ~ '(全麻|全身麻醉)'
    OR COALESCE(am.NAME, '') ~ '(全麻|全身麻醉)'
    OR COALESCE(E.ANAESTYPEDETAIL:: text, '') ~ '(全麻|全身麻醉)'
    OR COALESCE(E.ANAESTYPE:: text, '') IN ('2', '3') THEN '98175'
    ELSE '98176'
  END as GENERAL_ANES_FLAG,
  CASE
    WHEN COALESCE(E.INTUBA_IN_OPER:: text, '') = '1'
    OR EXISTS (
      SELECT
        1
      FROM
        ods_wn_sm.TH_BUSI_EVT_ANAES intub_ev
      WHERE
        intub_ev.DOCID = C.ANARECORDID
        AND intub_ev.CODE = 3
        AND intub_ev.NAME ~ '气管.*插管'
    ) THEN '98175'
    ELSE '98176'
  END as INTUBATION_FLAG,
  CASE
    WHEN COALESCE(am.NAME, '') ~ '(区域|阻滞|神经|椎管|硬膜外|腰麻|蛛网膜|腰硬)'
    OR COALESCE(E.ANAESTYPEDETAIL:: text, '') ~ '(区域|阻滞|神经|椎管|硬膜外|腰麻|蛛网膜|腰硬)' THEN '98175'
    ELSE '98176'
  END as REGIONAL_ANES_FLAG,
  CASE
    WHEN COALESCE(am.NAME, '') ~ '(神经|臂丛|阻滞)'
    OR COALESCE(E.ANAESTYPEDETAIL:: text, '') ~ '(神经|臂丛|阻滞)' THEN '98175'
    ELSE '98176'
  END as NERVE_BLOCK_FLAG,
  CASE
    WHEN COALESCE(am.NAME, '') ~ '(椎管|硬膜外|腰麻|蛛网膜|腰硬)'
    OR COALESCE(E.ANAESTYPEDETAIL:: text, '') ~ '(椎管|硬膜外|腰麻|蛛网膜|腰硬)' THEN '98175'
    ELSE '98176'
  END as INTRASPINAL_ANES_FLAG,
  CASE
    WHEN COALESCE(am.METHOD_TEXT, '') ~ '(插管全麻\+椎管内麻醉|非插管全麻\+椎管内麻醉|插管全麻\+神经阻滞|非插管全麻\+神经阻滞|椎管内麻醉\+神经阻滞)'
    OR COALESCE(A.DESIGNEDANAESMETHODNAME, '') ~ '(插管全麻\+椎管内麻醉|非插管全麻\+椎管内麻醉|插管全麻\+神经阻滞|非插管全麻\+神经阻滞|椎管内麻醉\+神经阻滞)'
    OR COALESCE(E.ANAESTYPEDETAIL:: text, '') ~ '(插管全麻\+椎管内麻醉|非插管全麻\+椎管内麻醉|插管全麻\+神经阻滞|非插管全麻\+神经阻滞|椎管内麻醉\+神经阻滞)' THEN '98175'
    ELSE '98176'
  END as COMBINED_ANES_FLAG,
  CASE
    WHEN COALESCE(am.METHOD_TEXT, '') ~* '(^|[^A-Za-z])MAC([^A-Za-z]|$)'
    OR COALESCE(am.METHOD_TEXT, '') LIKE '%局麻强化MAC%'
    OR COALESCE(A.DESIGNEDANAESMETHODNAME, '') ~* '(^|[^A-Za-z])MAC([^A-Za-z]|$)'
    OR COALESCE(A.DESIGNEDANAESMETHODNAME, '') LIKE '%局麻强化MAC%'
    OR COALESCE(E.ANAESTYPEDETAIL:: text, '') ~* '(^|[^A-Za-z])MAC([^A-Za-z]|$)'
    OR COALESCE(E.ANAESTYPEDETAIL:: text, '') LIKE '%局麻强化MAC%' THEN '98175'
    ELSE '98176'
    END as OTHER_ANES_FLAG,
  CASE
    WHEN COALESCE(E.PRE_ANE_VISIT_SELECTIVE:: text, '') = '1'
    OR TRIM(COALESCE(E.PRE_ANE_VISIT_REASON:: text, '')) <> '' THEN '98175'
    ELSE '98176'
  END as PRE_VISIT_FLAG,
  CASE
    WHEN (E.CANCEL_OPERATE_AFT_ANES):: int = 1 THEN '98175'
    ELSE '98176'
  END as POST_ANES_CANCEL_FLAG,
  CASE
    WHEN TRIM(COALESCE(C.T:: text, '')) <> ''
    OR TRIM(COALESCE(E.DURING_ANES_LOW_TEMP:: text, '')) <> ''
    OR TRIM(COALESCE(E.DURING_LOW_TEMP_REASON:: text, '')) <> '' THEN '98175'
    ELSE '98176'
  END as TEMP_MONITOR_FLAG,
  CASE
    WHEN (E.ESTAB_ACT_HEAT_PRESERVE):: int = 1
    OR EXISTS (
      SELECT
        1
      FROM
        ods_wn_sm.TH_BUSI_EVT_ANAES ev
      WHERE
        ev.DOCID = C.ANARECORDID
        AND ev.CODE IN (50, 748)
    ) THEN '98175'
    ELSE '98176'
  END as ACTIVE_WARM_FLAG,
  CASE
    WHEN (E.DURING_ANES_LOW_TEMP):: int = 1 THEN '98175'
    ELSE '98176'
  END as HYPOTHERMIA_FLAG,
  CASE
    WHEN (E.PACU_INDOOR_LOW_TEMP):: int = 1 THEN '98175'
    ELSE '98176'
  END as PACU_HYPO_FLAG,
  CASE
    WHEN COALESCE(E.ALLOGNEIC_BLOOD_TRANSFUSION:: text, '') = '1'
    OR COALESCE(E.BLOOD_TRANSFUSION_400:: text, '') = '1'
    OR (
      COALESCE(C.BLOOD:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
      AND C.BLOOD:: numeric > 0
    )
    OR (
      COALESCE(C.BLOODIN:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
      AND C.BLOODIN:: numeric > 0
    )
    OR (
      COALESCE(C.REDSUSPENSION:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
      AND C.REDSUSPENSION:: numeric > 0
    )
    OR (
      COALESCE(C.PLASMA:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
      AND C.PLASMA:: numeric > 0
    )
    OR (
      COALESCE(C.CRYOPRECIPITATE:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
      AND C.CRYOPRECIPITATE:: numeric > 0
    )
    OR (
      COALESCE(C.BLOODPLATELET:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
      AND C.BLOODPLATELET:: numeric > 0
    ) THEN '98175'
    ELSE '98176'
  END as INTRAOP_TRANS_FLAG,
  CASE
    WHEN COALESCE(E.AUTOLOG_BLOOD_TRANSFUSN:: text, '') = '1'
    OR COALESCE(E.AUTOLOGOUS_BLOOD_400:: text, '') = '1'
    OR (
      COALESCE(C.AUTOBLOOD:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
      AND C.AUTOBLOOD:: numeric > 0
    ) THEN '98175'
    ELSE '98176'
  END as AUTOTRANS_FLAG,
  CASE
    WHEN (E.PACU_TRANS_OUT_DELAY):: int = 1 THEN '98175'
    ELSE '98176'
  END as PACU_DELAY_FLAG,
  CASE
    WHEN (E.ESTAB_ART_AIRWAY_UNPLND):: int = 1 THEN '98175'
    ELSE '98176'
  END as UNPLAN_AIRWAY_FLAG,
  CASE
    WHEN (E.TRCH_REMOVE_AFTER_OPER):: int = 1 THEN '98175'
    ELSE '98176'
  END as EXTUBATION_FLAG,
  CASE
    WHEN (E.TRANS_TO_ICU_UNPLND):: int = 1 THEN '98175'
    ELSE '98176'
  END as UNPLAN_ICU_FLAG,
  CASE
    WHEN (E.OPER_CARDIAC_ARREST):: int = 1 THEN '98175'
    ELSE '98176'
  END as CARDIAC_ARREST_FLAG,
  CASE
    WHEN (E.SEVERE_ALRGY_IN_ANES):: int = 1 THEN '98175'
    ELSE '98176'
  END as SEVERE_ALLERGY_FLAG,
  CASE
    WHEN COALESCE(E.SEVERE_ALRGY_IN_ANES:: text, '') = '1'
    AND TRIM(COALESCE(E.INTRAOPR_MED_EXEC:: text, '')) <> '' THEN '98175'
    ELSE '98176'
  END as ALLERGY_EPI_FLAG,
  CASE
    WHEN (E.SERIOUS_REFLUX_ASPIRATION):: int = 1 THEN '98175'
    ELSE '98176'
  END as ASPIRATION_FLAG,
  CASE
    WHEN (E.TOOTH_INJURY_DURNG_OPER):: int = 1 THEN '98175'
    ELSE '98176'
  END as TOOTH_INJURY_FLAG,
  CASE
    WHEN (E.GENR_ANES_INTRAOPER_AWR):: int = 1 THEN '98175'
    ELSE '98176'
  END as AWARENESS_FLAG,
  CASE
    WHEN (E.NEU_COMP_REGIONAL_ANES):: int = 1 THEN '98175'
    ELSE '98176'
  END as NEURO_COMP_FLAG,
  CASE
    WHEN (E.HOARS_GENER_ANES_EXTUBE):: int = 1 THEN '98175'
    ELSE '98176'
  END as HOARSENESS_FLAG,
  CASE
    WHEN (E.NEW_COMA_AFT_ANES):: int = 1 THEN '98175'
    ELSE '98176'
  END as COMA_FLAG,
  CASE
    WHEN EXISTS (
      SELECT
        1
      FROM
        ods_wn_sm.TH_BUSI_EVT_DRUG analgesia_drug
      WHERE
        analgesia_drug.DOCID:: text IN (A.REGOPTID:: text, C.ANARECORDID:: text)
        AND COALESCE(analgesia_drug.IS_DEL:: text, '0') NOT IN ('1', 'true', 't')
        AND TRIM(COALESCE(analgesia_drug.ANALGESIAID:: text, '')) <> ''
    ) THEN '98175'
    ELSE '98176'
  END as ANALGESIA_FLAG,
  CASE
    WHEN E.ANALGESIAEFFECT IS NOT NULL
    AND TRIM(COALESCE(E.ANALGESIAEFFECT:: TEXT, '')) <> '' THEN E.ANALGESIAEFFECT:: numeric
    ELSE NULL
  END as VAS_VALUE,
  CASE
    WHEN COALESCE(E.ANALGESIAEFFECT:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
    AND E.ANALGESIAEFFECT:: numeric <= 3 THEN '98175'
    WHEN COALESCE(E.VAS_SCORE_AFT_OPER:: text, '') ~ '^[0-9]+(\.[0-9]+)?$'
    AND E.VAS_SCORE_AFT_OPER:: numeric <= 3 THEN '98175'
    ELSE '98176'
  END as VAS_LE3_FLAG,
  CASE
    WHEN (E.SEVERE_ALRGY_IN_ANES):: int = 1 THEN '98175'
    ELSE '98176'
  END as ANALGESIA_SAT_FLAG,
  CASE
    WHEN (E.CARDIAC_ARREST_AFT_ANES):: int = 1 THEN '98175'
    ELSE '98176'
  END as ANES_24H_ARREST_FLAG,
  CASE
    WHEN (E.DEATH_24H_AFT_ANES):: int = 1 THEN '98175'
    ELSE '98176'
  END as DEATH_24H_FLAG,
  CAST(NULLIF('', '') AS TIMESTAMP) as LABOR_START_TIME,
  CASE
    WHEN TRIM(COALESCE(C.ANAESSTARTTIME, '')) = '' THEN NULL
    ELSE C.ANAESSTARTTIME:: TIMESTAMP
  END as ANES_START_TIME,
  CAST(NULLIF('', '') AS TIMESTAMP) as DELIVERY_TIME,
  CASE
    WHEN (E.SPINAL_CANAL_VD):: int = 1 THEN '98175'
    ELSE '98176'
  END as LABOR_ANALGESIA_FLAG,
  CASE
    WHEN (E.SPINAL_CANAL_VD):: int = 1 THEN '98175'
    ELSE '98176'
  END as SPINAL_LABOR_FLAG,
  '98176' as NULLIPARA_FLAG,
  CASE
    WHEN COALESCE(E.VAGINAL_DELIVERY:: text, '') = '1'
    AND COALESCE(E.SPINAL_CANAL_TO_CAESAREAN:: text, '0') <> '1' THEN '98175'
    ELSE '98176'
  END as VAGINAL_DELIVERY_FLAG,
  '1' as CURRENT_STATUS,
  org.id as HOSP_SCOPE_SOID,
  org.id as HOSPITAL_SOID,
  'WN_SM' as SYS_SOID,
  CAST(0 AS smallint) as IS_DEL,
  A.lake_modified_at as CREATED_AT,
  A.lake_modified_at as MODIFIED_AT,
  'WN_SM' as SYS_DATA_SOURCE,
  '1' as IS_SYNC,
  CURRENT_TIMESTAMP as LOCAL_CREATED_AT,
  CURRENT_TIMESTAMP as LOCAL_MODIFIED_AT,
  A.lake_modified_at as SOURCE_TABLE_CREATED_AT,
  CURRENT_TIMESTAMP as LOCAL_TABLE_CREATED_AT
from
  ods_wn_sm.TH_BUSI_OPERATION_INFO A
  inner join tmp.tmp_anes_exec_qctag_rpt_main m on A.REGOPTID = m.REGOPTID
  inner join ods_wn_sm.TH_BUSI_OPERATION_SCHED B on A.REGOPTID = B.REGOPTID
  left join tmp.tmp_anes_exec_qctag_rpt_enc_type enc_type on A.REGOPTID = enc_type.regoptid
  left join public.value_set enc_type_vs on CAST(enc_type.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
  inner join ods_wn_sm.TH_BUSI_DOC_ANAES_REC C on A.REGOPTID = C.REGOPTID
  left join ods_wn_sm.TH_BUSI_DOC_ANAES_PACU_REC D on A.REGOPTID = D.REGOPTID
  inner join ods_wn_sm.TH_BUSI_ANAES_QUALITY_CONTROL E on A.REGOPTID = E.REGOPTID
  left join ods_wn_sm.th_basic_sys_enty F on A.BEID = F.BEID
  left join public.basedata_organization org on org.code = F.code
  AND org.is_del = '0'
  left join ods_wn_sm.TH_BASIC_SYS_REGION brbq on A.REGIONID = brbq.REGIONID
  left join ods_wn_sm.TH_BASIC_SYS_DEPT ssks on B.OPERATINGROOMID = ssks.DEPTID
  left join ods_wn_sm.TH_DICT_ITEM ssbw on A.SITE = ssbw.CODEVALUE
  and ssbw.GROUPID = 'site_category'
  left join ods_wn_sm.TH_DICT_ITEM ssdj on A.OPTLEVEL = ssdj.CODEVALUE
  and ssdj.GROUPID = 'optLevelList'
  left join ods_wn_sm.TH_DICT_ITEM qkdj on A.CUTLEVEL = qkdj.CODEVALUE
  and qkdj.GROUPID = 'cutLevel_category'
  left join ods_wn_sm.TH_DICT_ITEM sslx on A.CUTLEVEL = sslx.CODEVALUE
  and sslx.GROUPID = 'operat_category_his'
  left join ods_wn_sm.TH_DICT_ITEM asa on C.ASALEVEL = asa.CODEVALUE
  and asa.GROUPID = 'asa_level'
  left join tmp.tmp_anes_exec_qctag_rpt_temp_anes_exec_anes_method am on am.DOCID = C.ANARECORDID;

;

DELETE FROM
  public.anes_exec_qctag_rpt t USING tmp.tmp_anes_exec_qctag_rpt_main m
WHERE
  t.anes_exec_qctag_rpt_id = m.anes_exec_qctag_rpt_id
  AND t.sys_soid = m.sys_soid
  AND t.hosp_scope_soid = m.hosp_scope_soid;

INSERT INTO
  public.anes_exec_qctag_rpt (
    anes_exec_qctag_rpt_id,
    anes_exec_id,
    surg_exec_id,
    surg_schedule_no,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    anes_dept_id,
    anes_dept_no,
    anes_dept_name,
    pre_visit_at,
    anes_started_at,
    anes_completed_at,
    oper_room_entered_at,
    oper_room_exited_at,
    pacu_entered_at,
    pacu_exited_at,
    anes_method_id,
    anes_method_no,
    anes_method_name,
    anes_asa_grade_code,
    anes_asa_grade_no,
    anes_asa_grade_name,
    anes_count_flag,
    anes_dept_flag,
    outside_or_flag,
    elective_surg_flag,
    craniotomy_flag,
    delivery_vaginal_flag,
    general_anes_flag,
    intubation_flag,
    regional_anes_flag,
    nerve_block_flag,
    intraspinal_anes_flag,
    -- 椎管内麻醉标志 术语或枚举：98175:是,98176:否
    combined_anes_flag,
    -- 联合麻醉标志 术语或枚举：98175:是,98176:否 注释与示例：DICT_ANES_METHOD.麻醉方式 ∈ {插管全麻+椎管内麻醉,非插管全麻+椎管内麻醉,插管全麻+神经阻滞,非插管全麻+神经阻滞,椎管内麻醉+神经阻滞}
    other_anes_flag,
    -- 其他麻醉方式标志 术语或枚举：98175:是,98176:否 注释与示例：DICT_ANES_METHOD.麻醉方式 ∈ {MAC,局麻强化MAC}
    pre_visit_flag,
    post_anes_cancel_flag,
    temp_monitor_flag,
    active_warm_flag,
    hypothermia_flag,
    pacu_hypo_flag,
    intraop_trans_flag,
    autotrans_flag,
    pacu_delay_flag,
    unplan_airway_flag,
    extubation_flag,
    unplan_icu_flag,
    cardiac_arrest_flag,
    severe_allergy_flag,
    allergy_epi_flag,
    aspiration_flag,
    tooth_injury_flag,
    awareness_flag,
    neuro_comp_flag,
    hoarseness_flag,
    coma_flag,
    analgesia_flag,
    vas_value,
    vas_le3_flag,
    analgesia_sat_flag,
    anes_24h_arrest_flag,
    death_24h_flag,
    labor_start_time,
    anes_start_time,
    delivery_time,
    labor_analgesia_flag,
    spinal_labor_flag,
    nullipara_flag,
    vaginal_delivery_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
  )
SELECT
  DISTINCT ON (
    f.anes_exec_qctag_rpt_id,
    f.sys_soid,
    f.hosp_scope_soid
  ) f.anes_exec_qctag_rpt_id AS anes_exec_qctag_rpt_id,
  f.anes_exec_id AS anes_exec_id,
  f.surg_exec_id AS surg_exec_id,
  f.surg_schedule_no AS surg_schedule_no,
  f.person_id AS person_id,
  f.encounter_id AS encounter_id,
  f.encounter_type_code AS encounter_type_code,
  f.encounter_type_no AS encounter_type_no,
  f.encounter_type_name AS encounter_type_name,
  f.anes_dept_id AS anes_dept_id,
  f.anes_dept_no AS anes_dept_no,
  f.anes_dept_name AS anes_dept_name,
  f.pre_visit_at AS pre_visit_at,
  f.anes_started_at AS anes_started_at,
  f.anes_completed_at AS anes_completed_at,
  f.oper_room_entered_at AS oper_room_entered_at,
  f.oper_room_exited_at AS oper_room_exited_at,
  f.pacu_entered_at AS pacu_entered_at,
  f.pacu_exited_at AS pacu_exited_at,
  f.anes_method_id AS anes_method_id,
  f.anes_method_no AS anes_method_no,
  f.anes_method_name AS anes_method_name,
  f.anes_asa_grade_code AS anes_asa_grade_code,
  f.anes_asa_grade_no AS anes_asa_grade_no,
  f.anes_asa_grade_name AS anes_asa_grade_name,
  f.anes_count_flag AS anes_count_flag,
  f.anes_dept_flag AS anes_dept_flag,
  f.outside_or_flag AS outside_or_flag,
  f.elective_surg_flag AS elective_surg_flag,
  f.craniotomy_flag AS craniotomy_flag,
  f.delivery_vaginal_flag AS delivery_vaginal_flag,
  f.general_anes_flag AS general_anes_flag,
  f.intubation_flag AS intubation_flag,
  f.regional_anes_flag AS regional_anes_flag,
  f.nerve_block_flag AS nerve_block_flag,
  f.intraspinal_anes_flag AS intraspinal_anes_flag,
  -- 椎管内麻醉标志 术语或枚举：98175:是,98176:否
  f.combined_anes_flag AS combined_anes_flag,
  -- 联合麻醉标志 术语或枚举：98175:是,98176:否 注释与示例：DICT_ANES_METHOD.麻醉方式 ∈ {插管全麻+椎管内麻醉,非插管全麻+椎管内麻醉,插管全麻+神经阻滞,非插管全麻+神经阻滞,椎管内麻醉+神经阻滞}
  f.other_anes_flag AS other_anes_flag,
  -- 其他麻醉方式标志 术语或枚举：98175:是,98176:否 注释与示例：DICT_ANES_METHOD.麻醉方式 ∈ {MAC,局麻强化MAC}
  f.pre_visit_flag AS pre_visit_flag,
  f.post_anes_cancel_flag AS post_anes_cancel_flag,
  f.temp_monitor_flag AS temp_monitor_flag,
  f.active_warm_flag AS active_warm_flag,
  f.hypothermia_flag AS hypothermia_flag,
  f.pacu_hypo_flag AS pacu_hypo_flag,
  f.intraop_trans_flag AS intraop_trans_flag,
  f.autotrans_flag AS autotrans_flag,
  f.pacu_delay_flag AS pacu_delay_flag,
  f.unplan_airway_flag AS unplan_airway_flag,
  f.extubation_flag AS extubation_flag,
  f.unplan_icu_flag AS unplan_icu_flag,
  f.cardiac_arrest_flag AS cardiac_arrest_flag,
  f.severe_allergy_flag AS severe_allergy_flag,
  f.allergy_epi_flag AS allergy_epi_flag,
  f.aspiration_flag AS aspiration_flag,
  f.tooth_injury_flag AS tooth_injury_flag,
  f.awareness_flag AS awareness_flag,
  f.neuro_comp_flag AS neuro_comp_flag,
  f.hoarseness_flag AS hoarseness_flag,
  f.coma_flag AS coma_flag,
  f.analgesia_flag AS analgesia_flag,
  f.vas_value AS vas_value,
  f.vas_le3_flag AS vas_le3_flag,
  f.analgesia_sat_flag AS analgesia_sat_flag,
  f.anes_24h_arrest_flag AS anes_24h_arrest_flag,
  f.death_24h_flag AS death_24h_flag,
  f.labor_start_time AS labor_start_time,
  f.anes_start_time AS anes_start_time,
  f.delivery_time AS delivery_time,
  f.labor_analgesia_flag AS labor_analgesia_flag,
  f.spinal_labor_flag AS spinal_labor_flag,
  f.nullipara_flag AS nullipara_flag,
  f.vaginal_delivery_flag AS vaginal_delivery_flag,
  f.current_status AS current_status,
  f.hosp_scope_soid AS hosp_scope_soid,
  f.hospital_soid AS hospital_soid,
  f.sys_soid AS sys_soid,
  f.is_del AS is_del,
  f.created_at AS created_at,
  f.modified_at AS modified_at,
  f.sys_data_source AS sys_data_source,
  f.is_sync AS is_sync,
  f.local_created_at AS local_created_at,
  f.local_modified_at AS local_modified_at,
  f.source_table_created_at AS source_table_created_at,
  f.local_table_created_at AS local_table_created_at
FROM
  tmp.tmp_anes_exec_qctag_rpt_final f
  INNER JOIN tmp.tmp_anes_exec_qctag_rpt_main m ON f.anes_exec_qctag_rpt_id = m.anes_exec_qctag_rpt_id
  AND f.sys_soid = m.sys_soid
  AND f.hosp_scope_soid = m.hosp_scope_soid
ORDER BY
  f.anes_exec_qctag_rpt_id,
  f.sys_soid,
  f.hosp_scope_soid;

DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_temp_anes_exec_anes_method;

DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_enc_type;

DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_final;

DROP TABLE
  IF EXISTS tmp.tmp_anes_exec_qctag_rpt_main;

