-- ============================================================
-- PE_QCTAG_ENCOUNTER 健康体检专业质控 HDW 抽取脚本
-- 目标表：public.pe_qctag_encounter
-- 源库：按 source-schema-routing.md 路由
-- 目标库：public
-- 规则：使用 tmp.tmp_pe_qctag_encounter_main 捕获增量主键，使用 tmp.tmp_pe_qctag_encounter_final 暂存目标数据，最终按主键删除后插入
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_pe_qctag_encounter_main;

CREATE TABLE tmp.tmp_pe_qctag_encounter_main
(
    pe_encounter_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_pe_qctag_encounter_main
(
    pe_encounter_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    CAST(pe.ENCOUNTER_ID AS varchar) AS pe_encounter_id,
    CAST(basedata_organization1.id AS varchar) AS hosp_scope_soid,
    CAST('WIN60' AS varchar) AS sys_soid
FROM ods_win60.PE_ENCOUNTER pe
LEFT JOIN ods_win60.PE_QUESTION_FORM_RECORD qfr ON qfr.ENCOUNTER_ID = pe.ENCOUNTER_ID
LEFT JOIN ods_win60.PE_ORDER_ITEM poi ON poi.ENCOUNTER_ID = pe.ENCOUNTER_ID
LEFT JOIN ods_win60.PE_CRITICAL_REPORT pcr ON pcr.ENCOUNTER_ID = pe.ENCOUNTER_ID
LEFT JOIN ods_win60.PE_FOLLOWUP_PLAN pfp ON pfp.ENCOUNTER_ID = pe.ENCOUNTER_ID
LEFT JOIN public.basedata_organization basedata_organization1 ON basedata_organization1.code = CAST(pe.HOSPITAL_SOID AS varchar)
    AND basedata_organization1.is_del='0'
WHERE
    pe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR qfr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR poi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR pcr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    OR pfp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

DROP TABLE IF EXISTS tmp.PE_QUESTION_FORM_RECORD_MAIN;

CREATE TABLE tmp.PE_QUESTION_FORM_RECORD_MAIN
(
    ENCOUNTER_ID varchar(64),
    QTY numeric
);

INSERT INTO tmp.PE_QUESTION_FORM_RECORD_MAIN
(
    ENCOUNTER_ID,
    QTY
)
SELECT
    CAST(qfr.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS QTY
FROM tmp.tmp_pe_qctag_encounter_main main
INNER JOIN ods_win60.PE_QUESTION_FORM_RECORD qfr ON CAST(qfr.ENCOUNTER_ID AS varchar) = main.pe_encounter_id
WHERE qfr.IS_DEL = 0
    AND qfr.PE_QUESTION_COMMIT_AT IS NOT NULL
GROUP BY qfr.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.STOOL_TEST_FLAG_MAIN;

CREATE TABLE tmp.STOOL_TEST_FLAG_MAIN
(
    ENCOUNTER_ID varchar(64),
    QTY numeric
);

INSERT INTO tmp.STOOL_TEST_FLAG_MAIN
(
    ENCOUNTER_ID,
    QTY
)
SELECT
    CAST(poi.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS QTY
FROM tmp.tmp_pe_qctag_encounter_main main
INNER JOIN ods_win60.PE_ORDER_ITEM poi ON CAST(poi.ENCOUNTER_ID AS varchar) = main.pe_encounter_id
WHERE poi.IS_DEL = 0
    AND (
        poi.PE_ITEM_NAME LIKE '%大便%'
        OR poi.PE_ITEM_NAME LIKE '%粪便%'
        OR poi.PE_ITEM_NAME LIKE '%便常规%'
    )
GROUP BY poi.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.STOOL_SPECIMEN_FLAG_MAIN;

CREATE TABLE tmp.STOOL_SPECIMEN_FLAG_MAIN
(
    ENCOUNTER_ID varchar(64),
    QTY numeric
);

INSERT INTO tmp.STOOL_SPECIMEN_FLAG_MAIN
(
    ENCOUNTER_ID,
    QTY
)
SELECT
    CAST(poi.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS QTY
FROM tmp.tmp_pe_qctag_encounter_main main
INNER JOIN ods_win60.PE_ORDER_ITEM poi ON CAST(poi.ENCOUNTER_ID AS varchar) = main.pe_encounter_id
WHERE poi.IS_DEL = 0
    AND (
        poi.PE_ITEM_NAME LIKE '%大便%'
        OR poi.PE_ITEM_NAME LIKE '%粪便%'
        OR poi.PE_ITEM_NAME LIKE '%便常规%'
    )
    AND poi.PE_ITEM_STATUS_CODE = 399560278
    AND (
        poi.PE_ITEM_COMPLETE_TYPE_CODE IS NULL
        OR poi.PE_ITEM_COMPLETE_TYPE_CODE NOT IN (399561369, 399561370)
    )
GROUP BY poi.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.critical_A_count_main;

CREATE TABLE tmp.critical_A_count_main
(
    ENCOUNTER_ID varchar(64),
    C_QTY numeric
);

INSERT INTO tmp.critical_A_count_main
(
    ENCOUNTER_ID,
    C_QTY
)
SELECT
    CAST(pcr.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS C_QTY
FROM tmp.tmp_pe_qctag_encounter_main main
INNER JOIN ods_win60.PE_CRITICAL_REPORT pcr ON CAST(pcr.ENCOUNTER_ID AS varchar) = main.pe_encounter_id
WHERE pcr.IS_DEL = 0
    AND pcr.CRITICAL_LEVEL = 98361
GROUP BY pcr.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.CRITICAL_A_NOTICE_COUNT_MAIN;

CREATE TABLE tmp.CRITICAL_A_NOTICE_COUNT_MAIN
(
    ENCOUNTER_ID varchar(64),
    C_QTY numeric
);

INSERT INTO tmp.CRITICAL_A_NOTICE_COUNT_MAIN
(
    ENCOUNTER_ID,
    C_QTY
)
SELECT
    CAST(pcr.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS C_QTY
FROM tmp.tmp_pe_qctag_encounter_main main
INNER JOIN ods_win60.PE_CRITICAL_REPORT pcr ON CAST(pcr.ENCOUNTER_ID AS varchar) = main.pe_encounter_id
WHERE pcr.IS_DEL = 0
    AND pcr.CRITICAL_LEVEL = 98361
    AND pcr.NOTIFIED_FLAG = 98175
GROUP BY pcr.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.critical_B_count_main;

CREATE TABLE tmp.critical_B_count_main
(
    ENCOUNTER_ID varchar(64),
    C_QTY numeric
);

INSERT INTO tmp.critical_B_count_main
(
    ENCOUNTER_ID,
    C_QTY
)
SELECT
    CAST(pcr.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS C_QTY
FROM tmp.tmp_pe_qctag_encounter_main main
INNER JOIN ods_win60.PE_CRITICAL_REPORT pcr ON CAST(pcr.ENCOUNTER_ID AS varchar) = main.pe_encounter_id
WHERE pcr.IS_DEL = 0
    AND pcr.CRITICAL_LEVEL = 98362
GROUP BY pcr.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.FOLLOWUP_FLAG_MAIN;

CREATE TABLE tmp.FOLLOWUP_FLAG_MAIN
(
    ENCOUNTER_ID varchar(64),
    QTY numeric
);

INSERT INTO tmp.FOLLOWUP_FLAG_MAIN
(
    ENCOUNTER_ID,
    QTY
)
SELECT
    CAST(pfp.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS QTY
FROM tmp.tmp_pe_qctag_encounter_main main
INNER JOIN ods_win60.PE_FOLLOWUP_PLAN pfp ON CAST(pfp.ENCOUNTER_ID AS varchar) = main.pe_encounter_id
WHERE pfp.IS_DEL = 0
GROUP BY pfp.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_encounter_final;

CREATE TABLE tmp.tmp_pe_qctag_encounter_final
(
    pe_encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    exam_no varchar(64),
    person_id varchar(64),
    full_name varchar(128),
    birth_date date,
    pe_appointed_flag varchar(8),
    pe_appointed_at timestamp,
    enc_dept_id varchar(64),
    enc_dept_no varchar(32),
    enc_dept_name varchar(64),
    pe_registered_at timestamp,
    gd_recovery_at timestamp,
    init_visit_flag varchar(8),
    pe_count_flag varchar(8),
    questionnaire_complete_flag varchar(8),
    stool_test_flag varchar(8),
    stool_specimen_flag varchar(8),
    high_risk_abnormal_flag varchar(8),
    high_risk_abnormal_notice_flag varchar(8),
    important_abnormal_flag varchar(8),
    followup_flag varchar(8),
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

INSERT INTO tmp.tmp_pe_qctag_encounter_final
(
    pe_encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    exam_no,
    person_id,
    full_name,
    birth_date,
    pe_appointed_flag,
    pe_appointed_at,
    enc_dept_id,
    enc_dept_no,
    enc_dept_name,
    pe_registered_at,
    gd_recovery_at,
    init_visit_flag,
    pe_count_flag,
    questionnaire_complete_flag,
    stool_test_flag,
    stool_specimen_flag,
    high_risk_abnormal_flag,
    high_risk_abnormal_notice_flag,
    important_abnormal_flag,
    followup_flag,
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
    PE_ENCOUNTER.ENCOUNTER_ID AS PE_ENCOUNTER_ID,
    (SELECT vs.value_id FROM public.value_set vs WHERE vs.code_system_id = '97746' AND vs.value_no = '3' LIMIT 1) AS ENCOUNTER_TYPE_CODE,
    '3' AS ENCOUNTER_TYPE_NO,
    '体检' AS ENCOUNTER_TYPE_NAME,
    PE_ENCOUNTER.EXAM_NO AS EXAM_NO,
    PE_ENCOUNTER.PERSON_ID AS PERSON_ID,
    PE_PERSON.FULL_NAME AS FULL_NAME,
    PE_PERSON.BIRTH_DATE AS BIRTH_DATE,
    PE_ENCOUNTER.PE_APPOINTED_FLAG AS PE_APPOINTED_FLAG,
    PE_ENCOUNTER.PE_APPOINTED_AT AS PE_APPOINTED_AT,
    null AS ENC_DEPT_ID,
    null AS ENC_DEPT_NO,
    null AS ENC_DEPT_NAME,
    PE_ENCOUNTER.PE_REGISTERED_AT AS PE_REGISTERED_AT,
    PE_ENCOUNTER.GD_RECOVERY_AT AS GD_RECOVERY_AT,
    '98175' AS INIT_VISIT_FLAG,
    '98175' AS PE_COUNT_FLAG,
    CASE 
    WHEN PE_QUESTION_FORM_RECORD_MAIN.QTY > 0 THEN '98175' 
    ELSE '98176' 
  END AS QUESTIONNAIRE_COMPLETE_FLAG,
    CASE 
    WHEN STOOL_TEST_FLAG_MAIN.QTY > 0 THEN '98175' 
    ELSE '98176' 
  END AS STOOL_TEST_FLAG,
    CASE 
    WHEN STOOL_SPECIMEN_FLAG_MAIN.QTY > 0 THEN '98175' 
    ELSE '98176' 
  END AS STOOL_SPECIMEN_FLAG,
    case 
    when critical_A_count_main.C_QTY > 0 then 98175 
    else 98176 
  end as HIGH_RISK_ABNORMAL_FLAG,
    case 
    when CRITICAL_A_NOTICE_COUNT_MAIN.C_QTY > 0 then 98175 
    else 98176 
  end as HIGH_RISK_ABNORMAL_NOTICE_FLAG,
    case 
    when critical_B_count_main.C_QTY > 0 then 98175 
    else 98176 
  end as IMPORTANT_ABNORMAL_FLAG,
    case 
    when FOLLOWUP_FLAG_MAIN.QTY > 0 then 98175 
    else 98176 
  end as FOLLOWUP_FLAG,
    case 
    when PE_ENCOUNTER.IS_DEL = 0 then 1 
    else 2 
  end as CURRENT_STATUS,
    basedata_organization1.id AS HOSP_SCOPE_SOID,
    basedata_organization2.id AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    PE_ENCOUNTER.IS_DEL AS IS_DEL,
    PE_ENCOUNTER.CREATED_AT AS CREATED_AT,
    PE_ENCOUNTER.MODIFIED_AT AS MODIFIED_AT,
    'WIN60_PE' AS SYS_DATA_SOURCE,
    '1' AS IS_SYNC,
    CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
    PE_ENCOUNTER.LAKE_MODIFIED_AT AS SOURCE_TABLE_CREATED_AT,
    CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT
FROM 
  tmp.tmp_pe_qctag_encounter_main main 
  INNER JOIN ods_win60.PE_ENCOUNTER ON main.pe_encounter_id = CAST(PE_ENCOUNTER.ENCOUNTER_ID AS varchar) 
  LEFT JOIN ods_win60.PE_PERSON ON PE_ENCOUNTER.PERSON_ID = PE_PERSON.PERSON_ID 
  AND PE_ENCOUNTER.HOSPITAL_SOID = PE_PERSON.HOSPITAL_SOID 
  left join tmp.PE_QUESTION_FORM_RECORD_MAIN on PE_QUESTION_FORM_RECORD_MAIN.ENCOUNTER_ID = main.pe_encounter_id 
  left join tmp.STOOL_TEST_FLAG_MAIN on STOOL_TEST_FLAG_MAIN.ENCOUNTER_ID = main.pe_encounter_id 
  left join tmp.STOOL_SPECIMEN_FLAG_MAIN on STOOL_SPECIMEN_FLAG_MAIN.ENCOUNTER_ID = main.pe_encounter_id 
  left join tmp.critical_A_count_main on critical_A_count_main.ENCOUNTER_ID = main.pe_encounter_id 
  left join tmp.CRITICAL_A_NOTICE_COUNT_MAIN on CRITICAL_A_NOTICE_COUNT_MAIN.ENCOUNTER_ID = main.pe_encounter_id 
  left join tmp.FOLLOWUP_FLAG_MAIN on main.pe_encounter_id = FOLLOWUP_FLAG_MAIN.ENCOUNTER_ID 
  left join tmp.critical_B_count_main on critical_B_count_main.ENCOUNTER_ID = main.pe_encounter_id 
  LEFT JOIN public.basedata_organization basedata_organization1 ON basedata_organization1.code = CAST(PE_ENCOUNTER.HOSPITAL_SOID AS VARCHAR(50)) 
    AND basedata_organization1.is_del='0'
  LEFT JOIN public.basedata_organization basedata_organization2 ON basedata_organization2.code = CAST( 
    COALESCE( 
      PE_ENCOUNTER.HOSPITAL_AREA_ID, 
      PE_ENCOUNTER.HOSPITAL_SOID 
    ) AS VARCHAR(50) 
  )    AND basedata_organization2.is_del='0';

DELETE FROM public.pe_qctag_encounter t
USING tmp.tmp_pe_qctag_encounter_main m
WHERE
    t.pe_encounter_id = m.pe_encounter_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.pe_qctag_encounter
(
    pe_encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    exam_no,
    person_id,
    full_name,
    birth_date,
    pe_appointed_flag,
    pe_appointed_at,
    enc_dept_id,
    enc_dept_no,
    enc_dept_name,
    pe_registered_at,
    gd_recovery_at,
    init_visit_flag,
    pe_count_flag,
    questionnaire_complete_flag,
    stool_test_flag,
    stool_specimen_flag,
    high_risk_abnormal_flag,
    high_risk_abnormal_notice_flag,
    important_abnormal_flag,
    followup_flag,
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
    DISTINCT ON (f.pe_encounter_id, f.hosp_scope_soid, f.sys_soid)
    f.pe_encounter_id AS pe_encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.exam_no AS exam_no,
    f.person_id AS person_id,
    f.full_name AS full_name,
    f.birth_date AS birth_date,
    f.pe_appointed_flag AS pe_appointed_flag,
    f.pe_appointed_at AS pe_appointed_at,
    f.enc_dept_id AS enc_dept_id,
    f.enc_dept_no AS enc_dept_no,
    f.enc_dept_name AS enc_dept_name,
    f.pe_registered_at AS pe_registered_at,
    f.gd_recovery_at AS gd_recovery_at,
    f.init_visit_flag AS init_visit_flag,
    f.pe_count_flag AS pe_count_flag,
    f.questionnaire_complete_flag AS questionnaire_complete_flag,
    f.stool_test_flag AS stool_test_flag,
    f.stool_specimen_flag AS stool_specimen_flag,
    f.high_risk_abnormal_flag AS high_risk_abnormal_flag,
    f.high_risk_abnormal_notice_flag AS high_risk_abnormal_notice_flag,
    f.important_abnormal_flag AS important_abnormal_flag,
    f.followup_flag AS followup_flag,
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
FROM tmp.tmp_pe_qctag_encounter_final f
INNER JOIN tmp.tmp_pe_qctag_encounter_main m
    ON f.pe_encounter_id = m.pe_encounter_id
        AND f.hosp_scope_soid = m.hosp_scope_soid
        AND f.sys_soid = m.sys_soid
ORDER BY
    f.pe_encounter_id, f.hosp_scope_soid, f.sys_soid
;

DROP TABLE IF EXISTS tmp.FOLLOWUP_FLAG_MAIN;

DROP TABLE IF EXISTS tmp.critical_B_count_main;

DROP TABLE IF EXISTS tmp.CRITICAL_A_NOTICE_COUNT_MAIN;

DROP TABLE IF EXISTS tmp.critical_A_count_main;

DROP TABLE IF EXISTS tmp.STOOL_SPECIMEN_FLAG_MAIN;

DROP TABLE IF EXISTS tmp.STOOL_TEST_FLAG_MAIN;

DROP TABLE IF EXISTS tmp.PE_QUESTION_FORM_RECORD_MAIN;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_encounter_final;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_encounter_main;

