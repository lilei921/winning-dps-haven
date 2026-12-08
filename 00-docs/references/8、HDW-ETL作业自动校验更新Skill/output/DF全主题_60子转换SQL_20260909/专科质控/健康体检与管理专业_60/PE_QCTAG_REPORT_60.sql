-- ============================================================
-- PE_QCTAG_REPORT 健康体检专业质控 HDW 抽取脚本
-- 目标表：public.pe_qctag_report
-- 源库：按 source-schema-routing.md 路由
-- 目标库：public
-- 规则：使用 tmp.tmp_pe_qctag_report_main 捕获增量主键，使用 tmp.tmp_pe_qctag_report_final 暂存目标数据，最终按主键删除后插入
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_pe_qctag_report_main;

CREATE TABLE tmp.tmp_pe_qctag_report_main
(
    pe_report_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    encounter_id varchar(64)
);

INSERT INTO tmp.tmp_pe_qctag_report_main
(
    pe_report_id,
    hosp_scope_soid,
    sys_soid,
    encounter_id
)
SELECT DISTINCT
    CAST(pr.PE_REPORT_ID AS varchar) AS pe_report_id,
    CAST(basedata_organization1.id AS varchar) AS hosp_scope_soid,
    CAST('WIN60' AS varchar) AS sys_soid,
    CAST(pr.ENCOUNTER_ID AS varchar) AS encounter_id
FROM ods_win60.PE_REPORT pr
LEFT JOIN ods_win60.PE_ENCOUNTER pe ON pe.ENCOUNTER_ID = pr.ENCOUNTER_ID
LEFT JOIN ods_win60.PE_CRITICAL_REPORT pcr ON pcr.ENCOUNTER_ID = pr.ENCOUNTER_ID
LEFT JOIN public.basedata_organization basedata_organization1 ON basedata_organization1.code = CAST(pr.HOSPITAL_SOID AS varchar)
    AND basedata_organization1.is_del='0'
WHERE pr.IS_DEL = 0
    AND (
        pr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pcr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DROP TABLE IF EXISTS tmp.report_day_main;

CREATE TABLE tmp.report_day_main
(
    ENCOUNTER_ID varchar(64),
    REPORT_DAY numeric
);

INSERT INTO tmp.report_day_main
(
    ENCOUNTER_ID,
    REPORT_DAY
)
SELECT
    CAST(main.encounter_id AS varchar) AS ENCOUNTER_ID,
    SUM(pr.PE_SUMMARY_AT::date - pe.VISITED_AT::date) AS REPORT_DAY
FROM tmp.tmp_pe_qctag_report_main main
LEFT JOIN ods_win60.PE_REPORT pr ON CAST(pr.ENCOUNTER_ID AS varchar) = main.encounter_id
LEFT JOIN ods_win60.PE_ENCOUNTER pe ON CAST(pe.ENCOUNTER_ID AS varchar) = main.encounter_id
WHERE pe.IS_DEL = 0
    AND pe.VISITED_AT IS NOT NULL
    AND pr.PE_SUMMARY_AT IS NOT NULL
    AND pr.PE_SUMMARY_AT > pe.VISITED_AT
GROUP BY main.encounter_id;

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
FROM tmp.tmp_pe_qctag_report_main main
INNER JOIN ods_win60.PE_CRITICAL_REPORT pcr ON CAST(pcr.ENCOUNTER_ID AS varchar) = main.encounter_id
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
FROM tmp.tmp_pe_qctag_report_main main
INNER JOIN ods_win60.PE_CRITICAL_REPORT pcr ON CAST(pcr.ENCOUNTER_ID AS varchar) = main.encounter_id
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
FROM tmp.tmp_pe_qctag_report_main main
INNER JOIN ods_win60.PE_CRITICAL_REPORT pcr ON CAST(pcr.ENCOUNTER_ID AS varchar) = main.encounter_id
WHERE pcr.IS_DEL = 0
    AND pcr.CRITICAL_LEVEL = 98362
GROUP BY pcr.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.CRITICAL_B_NOTICE_COUNT_MAIN;

CREATE TABLE tmp.CRITICAL_B_NOTICE_COUNT_MAIN
(
    ENCOUNTER_ID varchar(64),
    C_QTY numeric
);

INSERT INTO tmp.CRITICAL_B_NOTICE_COUNT_MAIN
(
    ENCOUNTER_ID,
    C_QTY
)
SELECT
    CAST(pcr.ENCOUNTER_ID AS varchar) AS ENCOUNTER_ID,
    COUNT(0) AS C_QTY
FROM tmp.tmp_pe_qctag_report_main main
INNER JOIN ods_win60.PE_CRITICAL_REPORT pcr ON CAST(pcr.ENCOUNTER_ID AS varchar) = main.encounter_id
WHERE pcr.IS_DEL = 0
    AND pcr.CRITICAL_LEVEL = 98362
    AND pcr.NOTIFIED_FLAG = 98175
GROUP BY pcr.ENCOUNTER_ID;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_report_final;

CREATE TABLE tmp.tmp_pe_qctag_report_final
(
    pe_report_id varchar(64),
    person_id varchar(64),
    pe_encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    enc_dept_id varchar(64),
    enc_dept_no varchar(32),
    enc_dept_name varchar(64),
    pe_completed_at timestamp,
    sign_doctor_id varchar(64),
    sign_doctor_no varchar(32),
    sign_doctor_name varchar(64),
    report_deliver_flag varchar(8),
    report_deliver_date timestamp,
    report_sign_date timestamp,
    highdoc_sign_flag varchar(8),
    pe_completion_days numeric(9,2),
    her_car_flag varchar(8),
    her_carn_flag varchar(8),
    her_csar_flag varchar(8),
    her_csar_fu_flag varchar(8),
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

INSERT INTO tmp.tmp_pe_qctag_report_final
(
    pe_report_id,
    person_id,
    pe_encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    enc_dept_id,
    enc_dept_no,
    enc_dept_name,
    pe_completed_at,
    sign_doctor_id,
    sign_doctor_no,
    sign_doctor_name,
    report_deliver_flag,
    report_deliver_date,
    report_sign_date,
    highdoc_sign_flag,
    pe_completion_days,
    her_car_flag,
    her_carn_flag,
    her_csar_flag,
    her_csar_fu_flag,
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
    PE_REPORT.PE_REPORT_ID AS PE_REPORT_ID,
    PE_ENCOUNTER.PERSON_ID AS PERSON_ID,
    PE_ENCOUNTER.ENCOUNTER_ID AS PE_ENCOUNTER_ID,
    (SELECT vs.value_id FROM public.value_set vs WHERE vs.code_system_id = '97746' AND vs.value_no = '3' LIMIT 1) AS ENCOUNTER_TYPE_CODE,
    '3' AS ENCOUNTER_TYPE_NO,
    '体检' AS ENCOUNTER_TYPE_NAME,
    NULL AS ENC_DEPT_ID,
    NULL AS ENC_DEPT_NO,
    '体检中心' AS ENC_DEPT_NAME,
    PE_ENCOUNTER.GD_RECOVERY_AT AS PE_COMPLETED_AT,
    PE_REPORT.SUMMARY_DOC_ID AS SIGN_DOCTOR_ID,
    PE_REPORT.SUMMARY_DOC_NO AS SIGN_DOCTOR_NO,
    PE_REPORT.SUMMARY_DOC_NAME AS SIGN_DOCTOR_NAME,
    CASE WHEN PE_REPORT.REPORT_DELIVER_STATUS IS NOT NULL THEN '98175' ELSE '98176' END AS REPORT_DELIVER_FLAG,
    PE_REPORT.REPORT_DELIVER_DATE AS REPORT_DELIVER_DATE,
    PE_REPORT.REPORT_SIGN_DATE AS REPORT_SIGN_DATE,
    --高级职称标志
  case when SUMMARY_DOC.EXPERTISE_CODE in (101739, 101740) then '98175' else '98176' end as  HIGHDOC_SIGN_FLAG,
    --报告时间
  report_day_main.REPORT_DAY AS PE_COMPLETION_DAYS,
    case when critical_A_count_main.C_QTY > 0 then 98175 else 98176 end as HER_CAR_FLAG,
    case when CRITICAL_A_NOTICE_COUNT_MAIN.C_QTY > 0 then 98175 else 98176 end as HER_CARN_FLAG,
    case when critical_A_count_main.C_QTY > 0 or critical_B_count_main.C_QTY > 0 then 98175 else 98176 end as HER_CSAR_FLAG,
    case when CRITICAL_A_NOTICE_COUNT_MAIN.C_QTY > 0 or CRITICAL_B_NOTICE_COUNT_MAIN.C_QTY > 0 then 98175 else 98176 end as HER_CSAR_FU_FLAG,
    case when  PE_ENCOUNTER.IS_DEL = 0 then  1 else 2 end as  CURRENT_STATUS,
    basedata_organization1.id AS HOSP_SCOPE_SOID,
    basedata_organization2.id AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    PE_REPORT.IS_DEL AS IS_DEL,
    PE_REPORT.CREATED_AT AS CREATED_AT,
    PE_REPORT.MODIFIED_AT AS MODIFIED_AT,
    'WIN60_PE' AS SYS_DATA_SOURCE,
    '1' AS IS_SYNC,
    CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
    PE_REPORT.LAKE_MODIFIED_AT AS SOURCE_TABLE_CREATED_AT,
    CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_pe_qctag_report_main main 
  INNER JOIN ods_win60.PE_REPORT ON main.encounter_id = CAST(PE_REPORT.encounter_id AS varchar)
  LEFT JOIN ods_win60.PE_ENCOUNTER ON PE_REPORT.ENCOUNTER_ID = PE_ENCOUNTER.ENCOUNTER_ID
  AND PE_REPORT.HOSPITAL_SOID = PE_ENCOUNTER.HOSPITAL_SOID 
  left join ods_win60.employee_info summary_doc on summary_doc.employee_id  = PE_REPORT.summary_doc_id 
  left join tmp.report_day_main on  main.ENCOUNTER_ID = report_day_main.ENCOUNTER_ID 
  left join tmp.critical_A_count_main on critical_A_count_main.ENCOUNTER_ID = report_day_main.ENCOUNTER_ID 
  left join tmp.critical_B_count_main on critical_B_count_main.ENCOUNTER_ID = report_day_main.ENCOUNTER_ID 
  left join tmp.CRITICAL_A_NOTICE_COUNT_MAIN on CRITICAL_A_NOTICE_COUNT_MAIN.ENCOUNTER_ID = report_day_main.ENCOUNTER_ID 
  left join tmp.CRITICAL_B_NOTICE_COUNT_MAIN on CRITICAL_B_NOTICE_COUNT_MAIN.ENCOUNTER_ID = report_day_main.ENCOUNTER_ID 
  LEFT JOIN public.basedata_organization basedata_organization1 ON basedata_organization1.code = CAST(PE_REPORT.HOSPITAL_SOID AS VARCHAR(50))
    AND basedata_organization1.is_del='0'
  LEFT JOIN public.basedata_organization basedata_organization2 ON basedata_organization2.code = CAST(COALESCE(PE_ENCOUNTER.HOSPITAL_AREA_ID, PE_REPORT.HOSPITAL_SOID) AS VARCHAR(50))
    AND basedata_organization2.is_del='0';

DELETE FROM public.pe_qctag_report t
USING tmp.tmp_pe_qctag_report_main m
WHERE
    t.pe_report_id = m.pe_report_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.pe_qctag_report
(
    pe_report_id,
    person_id,
    pe_encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    enc_dept_id,
    enc_dept_no,
    enc_dept_name,
    pe_completed_at,
    sign_doctor_id,
    sign_doctor_no,
    sign_doctor_name,
    report_deliver_flag,
    report_deliver_date,
    report_sign_date,
    highdoc_sign_flag,
    pe_completion_days,
    her_car_flag,
    her_carn_flag,
    her_csar_flag,
    her_csar_fu_flag,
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
    DISTINCT ON (f.pe_report_id, f.hosp_scope_soid, f.sys_soid)
    f.pe_report_id AS pe_report_id,
    f.person_id AS person_id,
    f.pe_encounter_id AS pe_encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.enc_dept_id AS enc_dept_id,
    f.enc_dept_no AS enc_dept_no,
    f.enc_dept_name AS enc_dept_name,
    f.pe_completed_at AS pe_completed_at,
    f.sign_doctor_id AS sign_doctor_id,
    f.sign_doctor_no AS sign_doctor_no,
    f.sign_doctor_name AS sign_doctor_name,
    f.report_deliver_flag AS report_deliver_flag,
    f.report_deliver_date AS report_deliver_date,
    f.report_sign_date AS report_sign_date,
    f.highdoc_sign_flag AS highdoc_sign_flag,
    f.pe_completion_days AS pe_completion_days,
    f.her_car_flag AS her_car_flag,
    f.her_carn_flag AS her_carn_flag,
    f.her_csar_flag AS her_csar_flag,
    f.her_csar_fu_flag AS her_csar_fu_flag,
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
FROM tmp.tmp_pe_qctag_report_final f
INNER JOIN tmp.tmp_pe_qctag_report_main m
    ON f.pe_report_id = m.pe_report_id
        AND f.hosp_scope_soid = m.hosp_scope_soid
        AND f.sys_soid = m.sys_soid
ORDER BY
    f.pe_report_id, f.hosp_scope_soid, f.sys_soid
;

DROP TABLE IF EXISTS tmp.CRITICAL_B_NOTICE_COUNT_MAIN;

DROP TABLE IF EXISTS tmp.critical_B_count_main;

DROP TABLE IF EXISTS tmp.CRITICAL_A_NOTICE_COUNT_MAIN;

DROP TABLE IF EXISTS tmp.critical_A_count_main;

DROP TABLE IF EXISTS tmp.report_day_main;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_report_final;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_report_main;

