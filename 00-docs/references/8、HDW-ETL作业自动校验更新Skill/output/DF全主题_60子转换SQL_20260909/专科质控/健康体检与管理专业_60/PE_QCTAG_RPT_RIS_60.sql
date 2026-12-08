-- ============================================================
-- PE_QCTAG_RPT_RIS 健康体检专业质控 HDW 抽取脚本
-- 目标表：public.pe_qctag_rpt_ris
-- 源库：按 source-schema-routing.md 路由
-- 目标库：public
-- 规则：使用 tmp.tmp_pe_qctag_rpt_ris_main 捕获增量主键，使用 tmp.tmp_pe_qctag_rpt_ris_final 暂存目标数据，最终按主键删除后插入
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_pe_qctag_rpt_ris_main;

CREATE TABLE tmp.tmp_pe_qctag_rpt_ris_main
(
    pe_ris_report_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_pe_qctag_rpt_ris_main
(
    pe_ris_report_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    CAST(rr.PE_RIS_REPORT_ID AS varchar) AS pe_ris_report_id,
    CAST(basedata_organization1.id AS varchar) AS hosp_scope_soid,
    CAST('WIN60' AS varchar) AS sys_soid
FROM ods_win60.PE_RIS_REPORT rr
LEFT JOIN ods_win60.PE_ENCOUNTER pe ON pe.ENCOUNTER_ID = rr.ENCOUNTER_ID
LEFT JOIN ods_win60.PE_ORDER_ITEM poi ON poi.PE_RIS_REPORT_ID = rr.PE_RIS_REPORT_ID
LEFT JOIN public.basedata_organization basedata_organization1 ON basedata_organization1.code = CAST(rr.HOSPITAL_SOID AS varchar)
    AND basedata_organization1.is_del='0'
WHERE rr.IS_DEL = 0
    AND (
        rr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pe.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR poi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_rpt_ris_final;

CREATE TABLE tmp.tmp_pe_qctag_rpt_ris_final
(
    pe_ris_report_id varchar(64),
    person_id varchar(64),
    pe_encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    exam_item_no varchar(64),
    exam_item_name varchar(128),
    exam_dept_id varchar(64),
    exam_dept_no varchar(32),
    exam_dept_name varchar(64),
    exam_completed_at timestamp,
    exam_position varchar(256),
    exam_position_qty numeric(9,2),
    ultrasound_exam_flag varchar(8),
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

INSERT INTO tmp.tmp_pe_qctag_rpt_ris_final
(
    pe_ris_report_id,
    person_id,
    pe_encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    exam_item_no,
    exam_item_name,
    exam_dept_id,
    exam_dept_no,
    exam_dept_name,
    exam_completed_at,
    exam_position,
    exam_position_qty,
    ultrasound_exam_flag,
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
    PE_RIS_REPORT.PE_RIS_REPORT_ID AS PE_RIS_REPORT_ID,
    PE_ENCOUNTER.PERSON_ID AS PERSON_ID,
    PE_RIS_REPORT.ENCOUNTER_ID AS PE_ENCOUNTER_ID,
    (SELECT vs.value_id FROM public.value_set vs WHERE vs.code_system_id = '97746' AND vs.value_no = '3' LIMIT 1) AS ENCOUNTER_TYPE_CODE,
    '3' AS ENCOUNTER_TYPE_NO,
    '体检' AS ENCOUNTER_TYPE_NAME,
    PE_RIS_REPORT.MEDTECH_RPT_TYPE_NO AS EXAM_ITEM_NO,
    PE_RIS_REPORT.MEDTECH_RPT_TYPE_NAME AS EXAM_ITEM_NAME,
    CAST(PE_ENCOUNTER.department_id AS varchar) AS EXAM_DEPT_ID,
    NULL AS EXAM_DEPT_NO,
    PE_ENCOUNTER.department_name AS EXAM_DEPT_NAME,
    PE_RIS_REPORT.INSPECTION_AT AS EXAM_COMPLETED_AT,
    PE_RIS_REPORT.EXAM_POSITION AS EXAM_POSITION,
    1 AS EXAM_POSITION_QTY,
    CASE WHEN PE_RIS_REPORT.MEDTECH_RPT_TYPE_NAME LIKE '%超声%' THEN '98175' ELSE '98176' END AS ULTRASOUND_EXAM_FLAG,
    '1' AS CURRENT_STATUS,
    basedata_organization1.id AS HOSP_SCOPE_SOID,
    basedata_organization2.id AS HOSPITAL_SOID,
    'WIN60' AS SYS_SOID,
    PE_RIS_REPORT.IS_DEL AS IS_DEL,
    PE_RIS_REPORT.CREATED_AT AS CREATED_AT,
    PE_RIS_REPORT.MODIFIED_AT AS MODIFIED_AT,
    'WIN60_PE' AS SYS_DATA_SOURCE,
    '1' AS IS_SYNC,
    CURRENT_TIMESTAMP AS LOCAL_CREATED_AT,
    CURRENT_TIMESTAMP AS LOCAL_MODIFIED_AT,
    PE_RIS_REPORT.LAKE_MODIFIED_AT AS SOURCE_TABLE_CREATED_AT,
    CURRENT_TIMESTAMP AS LOCAL_TABLE_CREATED_AT
FROM
  tmp.tmp_pe_qctag_rpt_ris_main main
  INNER JOIN ods_win60.PE_RIS_REPORT ON main.pe_ris_report_id = CAST(PE_RIS_REPORT.PE_RIS_REPORT_ID AS varchar)
  LEFT JOIN ods_win60.PE_ENCOUNTER ON PE_RIS_REPORT.ENCOUNTER_ID = PE_ENCOUNTER.ENCOUNTER_ID 
  left join ods_win60.pe_order_item poi on main.pe_ris_report_id = CAST(poi.pe_ris_report_id AS varchar)  
  AND PE_RIS_REPORT.HOSPITAL_SOID = PE_ENCOUNTER.HOSPITAL_SOID
  LEFT JOIN public.basedata_organization basedata_organization1 ON basedata_organization1.code = CAST(PE_RIS_REPORT.HOSPITAL_SOID AS VARCHAR(50))
    AND basedata_organization1.is_del='0'
  LEFT JOIN public.basedata_organization basedata_organization2 ON basedata_organization2.code = CAST(COALESCE(PE_ENCOUNTER.HOSPITAL_AREA_ID, PE_RIS_REPORT.HOSPITAL_SOID) AS VARCHAR(50))
    AND basedata_organization2.is_del='0';

DELETE FROM public.pe_qctag_rpt_ris t
USING tmp.tmp_pe_qctag_rpt_ris_main m
WHERE
    t.pe_ris_report_id = m.pe_ris_report_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.pe_qctag_rpt_ris
(
    pe_ris_report_id,
    person_id,
    pe_encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    exam_item_no,
    exam_item_name,
    exam_dept_id,
    exam_dept_no,
    exam_dept_name,
    exam_completed_at,
    exam_position,
    exam_position_qty,
    ultrasound_exam_flag,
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
    DISTINCT ON (f.pe_ris_report_id, f.hosp_scope_soid, f.sys_soid)
    f.pe_ris_report_id AS pe_ris_report_id,
    f.person_id AS person_id,
    f.pe_encounter_id AS pe_encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.exam_item_no AS exam_item_no,
    f.exam_item_name AS exam_item_name,
    f.exam_dept_id AS exam_dept_id,
    f.exam_dept_no AS exam_dept_no,
    f.exam_dept_name AS exam_dept_name,
    f.exam_completed_at AS exam_completed_at,
    f.exam_position AS exam_position,
    f.exam_position_qty AS exam_position_qty,
    f.ultrasound_exam_flag AS ultrasound_exam_flag,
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
FROM tmp.tmp_pe_qctag_rpt_ris_final f
INNER JOIN tmp.tmp_pe_qctag_rpt_ris_main m
    ON f.pe_ris_report_id = m.pe_ris_report_id
        AND f.hosp_scope_soid = m.hosp_scope_soid
        AND f.sys_soid = m.sys_soid
ORDER BY
    f.pe_ris_report_id, f.hosp_scope_soid, f.sys_soid
;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_rpt_ris_final;

DROP TABLE IF EXISTS tmp.tmp_pe_qctag_rpt_ris_main;

