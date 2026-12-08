# 作业: 肿瘤专业_60 - SQL脚本

共 10 个子作业

## 子作业 1 (job501173372924192771 - ONC_QCTAG_INP_BC_60)

目标表：PUBLIC.ONC_QCTAG_INP_BC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT 
CASE 
WHEN BTRIM(yg.visit_no) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(yg.visit_no)::numeric 
END,
CASE 
WHEN BTRIM(yg.hospital_soid) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(yg.hospital_soid)::numeric 
END
FROM
ods_yg.inpat_operation_info_final yg
WHERE
yg.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND 
CASE 
WHEN BTRIM(yg.visit_no) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(yg.visit_no)::numeric 
END IS NOT NULL
AND 
CASE 
WHEN BTRIM(yg.hospital_soid) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(yg.hospital_soid)::numeric 
END IS NOT NULL
;
ANALYZE tmp.tmp_onc_qctag_inp_bc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C50%'])
)
;
CREATE INDEX idx_onc_qctag_inp_bc_01_cases ON tmp.tmp_onc_qctag_inp_bc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_bc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 7、8、34、35 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND             a1.DIAGNOSIS_NO LIKE 'C50%'
)
)
;
-- 条件 02，来源 ODS_SQL 第 7、8、10、11、28、29 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 7 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 04，来源 ODS_SQL 第 7 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 05，来源 ODS_SQL 第 7 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 06，来源 ODS_SQL 第 10、11、13、14、16、17、19、20、22、23、25、26、28、29、31、32、37、38、40、41 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C50%'
)
)
;
-- 条件 07，来源 ODS_SQL 第 10 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (
(yzx.ORDER_ITEM_CONTENT like '%乳腺%' and yzx.CS_NAME like '%超声%')
OR (yzx.ORDER_ITEM_CONTENT like '%乳腺%' and yzx.CS_NAME like '%X线%')
OR (yzx.ORDER_ITEM_CONTENT like '%乳腺%' and yzx.CS_NAME like '%MRI%')
)
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 08，来源 ODS_SQL 第 10 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
(
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND yzx.ORDER_ITEM_CONTENT LIKE '%PET/CT%'
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
OR
(
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT LIKE '%胸部CT%' and yzx.CS_NAME like '%CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND  (
(yzx.ORDER_ITEM_CONTENT LIKE '%腹部%' and yzx.CS_NAME like '%超声%')
OR (yzx.ORDER_ITEM_CONTENT LIKE '%腹部%' and yzx.CS_NAME like '%CT%')
OR (yzx.ORDER_ITEM_CONTENT LIKE '%腹部%' and yzx.CS_NAME like '%MRI%')
)
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
)
)
;
-- 条件 09，来源 ODS_SQL 第 13、14 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 10，来源 ODS_SQL 第 13 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 11，来源 ODS_SQL 第 16、17 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957284|T1|957285|T2')
)
)
;
-- 条件 12，来源 ODS_SQL 第 16、17 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957289|N0')
)
)
;
-- 条件 13，来源 ODS_SQL 第 16、17 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957294|M0')
)
)
;
-- 条件 14，来源 ODS_SQL 第 16、17 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '85.21%'
OR ot.OPERATION_NO LIKE '85.22%'
OR ot.OPERATION_NO LIKE '85.23%'
OR ot.OPERATION_NO LIKE '85.4%'
)
)
)
;
-- 条件 15，来源 ODS_SQL 第 16 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND  ot.OPERATION_NO LIKE '85.45%'
)
)
;
-- 条件 16，来源 ODS_SQL 第 19、20 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation a5
WHERE
a5.hospital_soid = m.hospital_soid
AND ( a5.is_del = 0
AND a5.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( a5.OPERATION_NO LIKE '85.21%' or a5.OPERATION_NO LIKE '85.22%' or a5.OPERATION_NO LIKE '85.23%')
)
)
;
-- 条件 17，来源 ODS_SQL 第 19、22 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inpatient_emr_set es
WHERE
es.hospital_soid = m.hospital_soid
AND ( es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
)
)
;
-- 条件 18，来源 ODS_SQL 第 22、23 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( ot.OPERATION_NO LIKE '85.43%' or ot.OPERATION_NO LIKE '85.44%')
)
)
;
-- 条件 19，来源 ODS_SQL 第 22、23 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)TNM分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)T3|T4')
)
)
;
-- 条件 20，来源 ODS_SQL 第 25、26 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤临床分期代码'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)64137|Ⅲ期')
)
)
;
-- 条件 21，来源 ODS_SQL 第 25、26 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
NOT ( EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957286|T3')
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957290|N1')
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957294|M0')
)
))
;
-- 条件 22，来源 ODS_SQL 第 25 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)化学|靶向|内分泌')
)
)
;
-- 条件 23，来源 ODS_SQL 第 28、29 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957295|M1')
)
)
;
-- 条件 24，来源 ODS_SQL 第 28 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
24
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)化学|靶向|免疫|内分泌')
)
)
;
-- 条件 25，来源 ODS_SQL 第 28 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
25
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)用药评估')
AND se.INP_EMR_DATA_ELEMENT_NAME='现病史'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤')
)
)
;
-- 条件 26，来源 ODS_SQL 第 31、32 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
26
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( ot.OPERATION_NO LIKE '85.21%' or ot.OPERATION_NO LIKE '85.22%'
or ot.OPERATION_NO LIKE '85.23%' or ot.OPERATION_NO LIKE '85.43%' or ot.OPERATION_NO LIKE '85.44%')
)
)
;
-- 条件 27，来源 ODS_SQL 第 31、32 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
27
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM public.medtech_ris_pathol_exam rpt
WHERE
rpt.is_del = 0
AND (rpt.report_status_no = '60' 
OR rpt.publish_at IS NOT NULL)
AND rpt.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND CONCAT_WS(' ',
     rpt.exam_site_desc,
     rpt.speci_name) ~ '乳腺|乳房'
AND CONCAT_WS(' ',
     rpt.diag_content,
     rpt.general_findings,
     rpt.microscope_findings)
~* '(^|[^[:alpha:]])(ER|PR)[[:space:]]*([:：=][[:space:]]*)?([(（][[:space:]]*[+＋]+[[:space:]]*[)）]|阳性)'
)
;
-- 条件 28，来源 ODS_SQL 第 31 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
28
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)内分泌')
)
)
;
-- 条件 29，来源 ODS_SQL 第 34、35 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
29
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1  
FROM ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yz.is_del = 0
AND yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.IS_DEL = 0
AND  (
(yzx.GOODS_NAME LIKE '%曲妥珠%'
OR yzx.GOODS_NAME like '%帕妥珠%'
OR yzx.GOODS_NAME like '%拉帕替尼%'
OR yzx.GOODS_NAME like '%吡咯替尼%'
OR yzx.GOODS_NAME like '%来那替尼%'
OR yzx.GOODS_NAME like '%奈拉替尼%'
OR yzx.GOODS_NAME like '%德曲妥珠%'
OR yzx.GOODS_NAME like '%伊尼妥%'
)
))
)
;
-- 条件 30，来源 ODS_SQL 第 34 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
30
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)HER2.*阳性|HER2基因扩增|IHC3+')
)
)
;
-- 条件 31，来源 ODS_SQL 第 37、38 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
31
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation a5
WHERE
a5.hospital_soid = m.hospital_soid
AND ( a5.is_del = 0
AND a5.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( a5.OPERATION_NO LIKE '85.4401%' or a5.OPERATION_NO LIKE '85.4402%'
or a5.OPERATION_NO LIKE '85.4403%' or a5.OPERATION_NO LIKE '85.4300x003%' or a5.OPERATION_NO LIKE '85.4300x004%' or a5.OPERATION_NO LIKE '85.4301%' or a5.OPERATION_NO LIKE '85.4302%' or a5.OPERATION_NO LIKE '85.4303%')
)
)
;
-- 条件 32，来源 ODS_SQL 第 37 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
32
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告|手术记录')
AND SUBSTRING((se.INP_EMR_DATA_ELEMENT_VALUE)::text 
FROM '(?ip)淋巴结.*(\d+).*枚')::numeric>=10
)
)
;
-- 条件 33，来源 ODS_SQL 第 40、41 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
33
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ot.INCISION_GRADE_CODE ='136611' 
AND ( ot.OPERATION_NO LIKE '85.2100%' or ot.OPERATION_NO LIKE '85.4100%'
or ot.OPERATION_NO LIKE '85.4200' or ot.OPERATION_NO LIKE '85.4300' or ot.OPERATION_NO LIKE '85.4400')
)
)
;
-- 条件 34，来源 ODS_SQL 第 40 行。
INSERT INTO tmp.tmp_onc_qctag_inp_bc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
34
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_yg.inpat_operation_info_final yg
WHERE
yg.lake_del_flag = 0
AND yg.incision = '1'
AND NULLIF(BTRIM(yg.infect_state),
     '') IS NOT NULL
AND 
CASE 
WHEN BTRIM(yg.visit_no) ~ '^[+-]?[0-9]+([.][0-9]+)?$' 
THEN BTRIM(yg.visit_no)::numeric 
END  = m.ENCOUNTER_ID
AND 
CASE 
WHEN BTRIM(yg.hospital_soid) ~ '^[+-]?[0-9]+([.][0-9]+)?$' 
THEN BTRIM(yg.hospital_soid)::numeric 
END  = m.hospital_soid 
AND ( yg.OPERATION_CODE LIKE '85.2100%' or yg.OPERATION_CODE LIKE '85.4100%'
or yg.OPERATION_CODE LIKE '85.4200' or yg.OPERATION_CODE LIKE '85.4300' or yg.OPERATION_CODE LIKE '85.4400')
)
;
CREATE INDEX idx_onc_qctag_inp_bc_predicates ON tmp.tmp_onc_qctag_inp_bc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN,
CONDITION_24 BOOLEAN,
CONDITION_25 BOOLEAN,
CONDITION_26 BOOLEAN,
CONDITION_27 BOOLEAN,
CONDITION_28 BOOLEAN,
CONDITION_29 BOOLEAN,
CONDITION_30 BOOLEAN,
CONDITION_31 BOOLEAN,
CONDITION_32 BOOLEAN,
CONDITION_33 BOOLEAN,
CONDITION_34 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23,
CONDITION_24,
CONDITION_25,
CONDITION_26,
CONDITION_27,
CONDITION_28,
CONDITION_29,
CONDITION_30,
CONDITION_31,
CONDITION_32,
CONDITION_33,
CONDITION_34
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23,
BOOL_OR(condition_id = 24) AS condition_24,
BOOL_OR(condition_id = 25) AS condition_25,
BOOL_OR(condition_id = 26) AS condition_26,
BOOL_OR(condition_id = 27) AS condition_27,
BOOL_OR(condition_id = 28) AS condition_28,
BOOL_OR(condition_id = 29) AS condition_29,
BOOL_OR(condition_id = 30) AS condition_30,
BOOL_OR(condition_id = 31) AS condition_31,
BOOL_OR(condition_id = 32) AS condition_32,
BOOL_OR(condition_id = 33) AS condition_33,
BOOL_OR(condition_id = 34) AS condition_34
FROM
tmp.tmp_onc_qctag_inp_bc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_bc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
BC_FLAG BOOLEAN,
ODS_ROW_007 BOOLEAN,
ODS_ROW_008 BOOLEAN,
ODS_ROW_010 BOOLEAN,
ODS_ROW_011 BOOLEAN,
ODS_ROW_013 BOOLEAN,
ODS_ROW_014 BOOLEAN,
ODS_ROW_016 BOOLEAN,
ODS_ROW_017 BOOLEAN,
ODS_ROW_019 BOOLEAN,
ODS_ROW_020 BOOLEAN,
ODS_ROW_022 BOOLEAN,
ODS_ROW_023 BOOLEAN,
ODS_ROW_025 BOOLEAN,
ODS_ROW_026 BOOLEAN,
ODS_ROW_028 BOOLEAN,
ODS_ROW_029 BOOLEAN,
ODS_ROW_031 BOOLEAN,
ODS_ROW_032 BOOLEAN,
ODS_ROW_034 BOOLEAN,
ODS_ROW_035 BOOLEAN,
ODS_ROW_037 BOOLEAN,
ODS_ROW_038 BOOLEAN,
ODS_ROW_040 BOOLEAN,
ODS_ROW_041 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
EARLY_BC_FLAG BOOLEAN,
SLN_BIOPSY_SURG_FLAG BOOLEAN,
BCS_POST_RT_FLAG BOOLEAN,
MRM_POST_RT_FLAG BOOLEAN,
LABC_FLAG BOOLEAN,
NEOADJ_TRT_FLAG BOOLEAN,
ADV_META_BC_FLAG BOOLEAN,
SYS_TRT_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
BC_FLAG,
ODS_ROW_007,
ODS_ROW_008,
ODS_ROW_010,
ODS_ROW_011,
ODS_ROW_013,
ODS_ROW_014,
ODS_ROW_016,
ODS_ROW_017,
ODS_ROW_019,
ODS_ROW_020,
ODS_ROW_022,
ODS_ROW_023,
ODS_ROW_025,
ODS_ROW_026,
ODS_ROW_028,
ODS_ROW_029,
ODS_ROW_031,
ODS_ROW_032,
ODS_ROW_034,
ODS_ROW_035,
ODS_ROW_037,
ODS_ROW_038,
ODS_ROW_040,
ODS_ROW_041,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
EARLY_BC_FLAG,
SLN_BIOPSY_SURG_FLAG,
BCS_POST_RT_FLAG,
MRM_POST_RT_FLAG,
LABC_FLAG,
NEOADJ_TRT_FLAG,
ADV_META_BC_FLAG,
SYS_TRT_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_06,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_06,
     false)) AS bc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_007,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_008,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_010,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_011,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_013,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_014,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_016,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false)) AS ods_row_017,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_019,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_020,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_17,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_022,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_023,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_025,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_026,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_23,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_24,
     false) 
AND COALESCE(p.condition_25,
     false)) AS ods_row_028,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_23,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_029,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_26,
     false) 
AND COALESCE(p.condition_27,
     false) 
AND COALESCE(p.condition_28,
     false)) AS ods_row_031,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_26,
     false) 
AND COALESCE(p.condition_27,
     false)) AS ods_row_032,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_29,
     false) 
AND COALESCE(p.condition_30,
     false)) AS ods_row_034,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_29,
     false)) AS ods_row_035,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_31,
     false) 
AND COALESCE(p.condition_32,
     false)) AS ods_row_037,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_31,
     false)) AS ods_row_038,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_33,
     false) 
AND COALESCE(p.condition_34,
     false)) AS ods_row_040,
(COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_33,
     false)) AS ods_row_041,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_09,
     false))) AS first_nonsurg_trt_flag,
((COALESCE(p.condition_14,
     false)) 
OR (COALESCE(p.condition_26,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false))) AS pre_nonsurg_path_dx_flag,
((COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false))) AS early_bc_flag,
((COALESCE(p.condition_15,
     false))) AS sln_biopsy_surg_flag,
((COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_17,
     false))) AS bcs_post_rt_flag,
((COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_17,
     false) 
AND COALESCE(p.condition_19,
     false))) AS mrm_post_rt_flag,
((COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false))) AS labc_flag,
((COALESCE(p.condition_22,
     false))) AS neoadj_trt_flag,
((COALESCE(p.condition_23,
     false))) AS adv_meta_bc_flag,
((COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_23,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_24,
     false) 
AND COALESCE(p.condition_25,
     false))) AS sys_trt_flag,
((COALESCE(p.condition_27,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_28,
     false))) AS onc_qc_016_flag,
((COALESCE(p.condition_29,
     false))) AS onc_qc_017_flag,
((COALESCE(p.condition_30,
     false))) AS onc_qc_018_flag,
((COALESCE(p.condition_32,
     false))) AS onc_qc_019_flag,
(COALESCE(p.condition_33,
     false) 
AND COALESCE(p.condition_34,
     false)) AS onc_qc_020_flag
FROM
tmp.tmp_onc_qctag_inp_bc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_04_case_flags ON tmp.tmp_onc_qctag_inp_bc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
BC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
EARLY_BC_FLAG BOOLEAN,
SLN_BIOPSY_SURG_FLAG BOOLEAN,
BCS_POST_RT_FLAG BOOLEAN,
MRM_POST_RT_FLAG BOOLEAN,
LABC_FLAG BOOLEAN,
NEOADJ_TRT_FLAG BOOLEAN,
ADV_META_BC_FLAG BOOLEAN,
SYS_TRT_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
BC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
EARLY_BC_FLAG,
SLN_BIOPSY_SURG_FLAG,
BCS_POST_RT_FLAG,
MRM_POST_RT_FLAG,
LABC_FLAG,
NEOADJ_TRT_FLAG,
ADV_META_BC_FLAG,
SYS_TRT_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(bc_flag) AS bc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_nonsurg_trt_flag) AS first_nonsurg_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(pre_nonsurg_path_dx_flag) AS pre_nonsurg_path_dx_flag,
BOOL_OR(early_bc_flag) AS early_bc_flag,
BOOL_OR(sln_biopsy_surg_flag) AS sln_biopsy_surg_flag,
BOOL_OR(bcs_post_rt_flag) AS bcs_post_rt_flag,
BOOL_OR(mrm_post_rt_flag) AS mrm_post_rt_flag,
BOOL_OR(labc_flag) AS labc_flag,
BOOL_OR(neoadj_trt_flag) AS neoadj_trt_flag,
BOOL_OR(adv_meta_bc_flag) AS adv_meta_bc_flag,
BOOL_OR(sys_trt_flag) AS sys_trt_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag,
BOOL_OR(onc_qc_017_flag) AS onc_qc_017_flag,
BOOL_OR(onc_qc_018_flag) AS onc_qc_018_flag,
BOOL_OR(onc_qc_019_flag) AS onc_qc_019_flag,
BOOL_OR(onc_qc_020_flag) AS onc_qc_020_flag
FROM
tmp.tmp_onc_qctag_inp_bc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_bc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_bc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_bc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_bc_06_representative_case ON tmp.tmp_onc_qctag_inp_bc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_bc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_08_emr_display ON tmp.tmp_onc_qctag_inp_bc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_09_order_display ON tmp.tmp_onc_qctag_inp_bc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_bc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_10_operation_display ON tmp.tmp_onc_qctag_inp_bc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_bc_14_pathology_report ON tmp.tmp_onc_qctag_inp_bc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_bc_15_tnm_values ON tmp.tmp_onc_qctag_inp_bc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_bc_12_visit_base ON tmp.tmp_onc_qctag_inp_bc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_bc_main changed
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_bc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_bc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_bc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
BC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_NONSURG_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
PRE_NONSURG_PATH_DX_FLAG VARCHAR(8),
EARLY_BC_FLAG VARCHAR(8),
SLN_BIOPSY_SURG_FLAG VARCHAR(8),
BCS_POST_RT_FLAG VARCHAR(8),
MRM_POST_RT_FLAG VARCHAR(8),
LABC_FLAG VARCHAR(8),
NEOADJ_TRT_FLAG VARCHAR(8),
ADV_META_BC_FLAG VARCHAR(8),
SYS_TRT_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
ONC_QC_017_FLAG VARCHAR(8),
ONC_QC_018_FLAG VARCHAR(8),
ONC_QC_019_FLAG VARCHAR(8),
ONC_QC_020_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_bc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
BC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
EARLY_BC_FLAG,
SLN_BIOPSY_SURG_FLAG,
BCS_POST_RT_FLAG,
MRM_POST_RT_FLAG,
LABC_FLAG,
NEOADJ_TRT_FLAG,
ADV_META_BC_FLAG,
SYS_TRT_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.bc_flag 
THEN '98175' 
ELSE '98176' 
END AS BC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
CASE 
WHEN f.first_nonsurg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_NONSURG_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
previous.first_tumor_drug_flag AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.pre_nonsurg_path_dx_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_NONSURG_PATH_DX_FLAG,
CASE 
WHEN f.early_bc_flag 
THEN '98175' 
ELSE '98176' 
END AS EARLY_BC_FLAG,
CASE 
WHEN f.sln_biopsy_surg_flag 
THEN '98175' 
ELSE '98176' 
END AS SLN_BIOPSY_SURG_FLAG,
CASE 
WHEN f.bcs_post_rt_flag 
THEN '98175' 
ELSE '98176' 
END AS BCS_POST_RT_FLAG,
CASE 
WHEN f.mrm_post_rt_flag 
THEN '98175' 
ELSE '98176' 
END AS MRM_POST_RT_FLAG,
CASE 
WHEN f.labc_flag 
THEN '98175' 
ELSE '98176' 
END AS LABC_FLAG,
CASE 
WHEN f.neoadj_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS NEOADJ_TRT_FLAG,
CASE 
WHEN f.adv_meta_bc_flag 
THEN '98175' 
ELSE '98176' 
END AS ADV_META_BC_FLAG,
CASE 
WHEN f.sys_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SYS_TRT_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
CASE 
WHEN f.onc_qc_017_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_017_FLAG,
CASE 
WHEN f.onc_qc_018_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_018_FLAG,
CASE 
WHEN f.onc_qc_019_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_019_FLAG,
CASE 
WHEN f.onc_qc_020_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_020_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_onc_qctag_inp_bc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_bc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_bc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_bc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_bc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_BC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_BC t
USING
tmp.tmp_onc_qctag_inp_bc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_BC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
BC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
EARLY_BC_FLAG,
SLN_BIOPSY_SURG_FLAG,
BCS_POST_RT_FLAG,
MRM_POST_RT_FLAG,
LABC_FLAG,
NEOADJ_TRT_FLAG,
ADV_META_BC_FLAG,
SYS_TRT_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.BC_FLAG AS BC_FLAG,
     -- 乳腺癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_NONSURG_TRT_FLAG AS FIRST_NONSURG_TRT_FLAG,
     -- 首次非手术治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(乳腺癌)
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(乳腺癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(乳腺癌)
f.PRE_NONSURG_PATH_DX_FLAG AS PRE_NONSURG_PATH_DX_FLAG,
     -- 首次非手术治疗前完成病理学诊断标志
f.EARLY_BC_FLAG AS EARLY_BC_FLAG,
     -- 早期乳腺癌标志
f.SLN_BIOPSY_SURG_FLAG AS SLN_BIOPSY_SURG_FLAG,
     -- 前哨淋巴结活检手术标志
f.BCS_POST_RT_FLAG AS BCS_POST_RT_FLAG,
     -- 保乳术后放疗标志
f.MRM_POST_RT_FLAG AS MRM_POST_RT_FLAG,
     -- 改良根治术后放疗标志
f.LABC_FLAG AS LABC_FLAG,
     -- 局部晚期乳腺癌标志
f.NEOADJ_TRT_FLAG AS NEOADJ_TRT_FLAG,
     -- 新辅助治疗标志
f.ADV_META_BC_FLAG AS ADV_META_BC_FLAG,
     -- 晚期转移性乳腺癌标志
f.SYS_TRT_FLAG AS SYS_TRT_FLAG,
     -- 全身系统性治疗标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- 术后激素受体阳性标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 辅助内分泌治疗标志
f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG,
     -- 抗HER-2靶向治疗标志
f.ONC_QC_018_FLAG AS ONC_QC_018_FLAG,
     -- HER-2阳性标志
f.ONC_QC_019_FLAG AS ONC_QC_019_FLAG,
     -- 腋窝淋巴结清扫≥10个标志
f.ONC_QC_020_FLAG AS ONC_QC_020_FLAG,
     -- 手术部位感染标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM
tmp.tmp_onc_qctag_inp_bc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_bc_main;
```

## 子作业 2 (job501198592972154883 - ONC_QCTAG_INP_CC_60)

目标表：PUBLIC.ONC_QCTAG_INP_CC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_CC 肿瘤专业（宫颈癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
;
ANALYZE tmp.tmp_onc_qctag_inp_cc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C53%'])
)
;
CREATE INDEX idx_onc_qctag_inp_cc_01_cases ON tmp.tmp_onc_qctag_inp_cc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_cc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 118、119、121、122、124、125、127、128、130、131、133、134、136、137、139、140、142、143、145、146、148、149、151、152 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C53%'
)
)
;
-- 条件 02，来源 ODS_SQL 第 118、119、121、122、124、125、136、137 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 118、121 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)FIGO')
)
)
;
-- 条件 04，来源 ODS_SQL 第 121 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
((EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (
(yzx.ORDER_ITEM_CONTENT like '%盆腔%' and yzx.CS_NAME like '%MRI%')
)
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (
(yzx.ORDER_ITEM_CONTENT like '%颈部%增强%' and yzx.CS_NAME like '%CT%')
OR (yzx.ORDER_ITEM_CONTENT like '%胸部%增强%' and yzx.CS_NAME like '%CT%')
OR (yzx.ORDER_ITEM_CONTENT like '%腹部%增强%' and yzx.CS_NAME like '%CT%')
OR (yzx.ORDER_ITEM_CONTENT like '%盆腔%增强%' and yzx.CS_NAME like '%CT%')
)
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
))
OR EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (
(yzx.ORDER_ITEM_CONTENT like '%PET-CT%' and yzx.CS_NAME like '%PET-CT%')
)
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
))
;
-- 条件 05，来源 ODS_SQL 第 124 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 06，来源 ODS_SQL 第 127、128 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation a5
WHERE
a5.hospital_soid = m.hospital_soid
AND ( a5.is_del = 0
AND a5.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( a5.OPERATION_NO LIKE '68.6%' or a5.OPERATION_NO LIKE '68.7%')
)
)
;
-- 条件 07，来源 ODS_SQL 第 127、128 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?ip)FIGO.*(IA1|IA2|IB1|IB2|IB3|IIA1|IIA2)')
)
)
;
-- 条件 08，来源 ODS_SQL 第 127 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation a5
WHERE
a5.hospital_soid = m.hospital_soid
AND ( a5.is_del = 0
AND a5.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( a5.OPERATION_NO LIKE '40.3%' or a5.OPERATION_NO LIKE '40.5%')
)
)
;
-- 条件 09，来源 ODS_SQL 第 130、131、133、134 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '67.2%'
OR ot.OPERATION_NO LIKE '67.3%'
OR ot.OPERATION_NO LIKE '68.4%'
OR ot.OPERATION_NO LIKE '68.5%'
OR ot.OPERATION_NO LIKE '68.6%'
OR ot.OPERATION_NO LIKE '68.7%'
OR ot.OPERATION_NO LIKE '68.8%'
)
)
)
;
-- 条件 10，来源 ODS_SQL 第 130、131 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)(淋巴结转移|切缘阳性|宫旁受侵)')
)
)
;
-- 条件 11，来源 ODS_SQL 第 130、136、145、146 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊疗计划')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)(同步放化疗|同步放化|CCRT)')
)
)
;
-- 条件 12，来源 ODS_SQL 第 133、134 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se_p
JOIN
ods_win60.inpatient_emr_set es_p
ON es_p.hospital_soid = se_p.hospital_soid 
AND es_p.INP_EMR_SET_ID = se_p.INP_EMR_SET_ID
WHERE
se_p.hospital_soid = m.hospital_soid
AND ( se_p.IS_DEL = '0' 
AND es_p.IS_DEL = '0'
AND se_p.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es_p.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告|入院记录')
AND  ((se_p.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?ip)淋巴结未见癌转移|切缘阴性|宫旁未见癌|脉管癌栓|浸润至宫颈间质浅')
)
)
;
-- 条件 13，来源 ODS_SQL 第 133 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
)
)
;
-- 条件 14，来源 ODS_SQL 第 136、137 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?ip)FIGO.*(IIB|IIIA|IIIB|IIIC1|IIIC2|IV)')
)
)
;
-- 条件 15，来源 ODS_SQL 第 139、140 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)宫颈癌')
)
)
;
-- 条件 16，来源 ODS_SQL 第 139 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)三维适形放疗|调强放疗|容积弧形调强放疗|立体定向放疗|螺旋断层放疗')
)
)
;
-- 条件 17，来源 ODS_SQL 第 142 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗方案|后装治疗计划|近距离放疗记录|放疗记录|放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)三维后装|三维近距离后装|图像引导近距离放疗|IGBT|三维插植后装|CT引导后装|MRI引导后装|三维腔内近距离放疗')
)
)
;
-- 条件 18，来源 ODS_SQL 第 143 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗方案|后装治疗计划|近距离放疗记录|放疗记录|放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)后装|近距离放疗|腔内后装|插植后装')
)
)
;
-- 条件 19，来源 ODS_SQL 第 145 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊疗计划')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)顺铂')
)
)
;
-- 条件 20，来源 ODS_SQL 第 148、149 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '67.2%'
OR ot.OPERATION_NO LIKE '68.4%'
OR ot.OPERATION_NO LIKE '68.5%'
OR ot.OPERATION_NO LIKE '68.6%'
OR ot.OPERATION_NO LIKE '68.7%'
OR ot.OPERATION_NO LIKE '68.8%'
)
)
)
;
-- 条件 21，来源 ODS_SQL 第 148 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)淋巴囊肿|淋巴水肿|尿潴留|感染|静脉血栓|伤口裂开|血肿|肠梗阻|输尿管瘘|膀胱阴道瘘|直肠阴道瘘|大出血|败血症|休克|死亡')
)
)
;
-- 条件 22，来源 ODS_SQL 第 151、152 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射治疗')
)
)
;
-- 条件 23，来源 ODS_SQL 第 151 行。
INSERT INTO tmp.tmp_onc_qctag_inp_cc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)头痛|眩晕|乏力|食欲不振|恶心|呕吐|白细胞减少|血小板减少|里急后重|腹泻|粘液便|大便疼痛|便血|尿频|尿急|尿痛|血尿|内照射相关出血|子宫穿孔|肠瘘|肠炎|阴道炎|外阴炎')
)
)
;
CREATE INDEX idx_onc_qctag_inp_cc_predicates ON tmp.tmp_onc_qctag_inp_cc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23
FROM
tmp.tmp_onc_qctag_inp_cc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_cc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
CC_FLAG BOOLEAN,
ODS_ROW_118 BOOLEAN,
ODS_ROW_119 BOOLEAN,
ODS_ROW_121 BOOLEAN,
ODS_ROW_122 BOOLEAN,
ODS_ROW_124 BOOLEAN,
ODS_ROW_125 BOOLEAN,
ODS_ROW_127 BOOLEAN,
ODS_ROW_128 BOOLEAN,
ODS_ROW_130 BOOLEAN,
ODS_ROW_131 BOOLEAN,
ODS_ROW_133 BOOLEAN,
ODS_ROW_134 BOOLEAN,
ODS_ROW_136 BOOLEAN,
ODS_ROW_137 BOOLEAN,
ODS_ROW_139 BOOLEAN,
ODS_ROW_140 BOOLEAN,
ODS_ROW_142 BOOLEAN,
ODS_ROW_143 BOOLEAN,
ODS_ROW_145 BOOLEAN,
ODS_ROW_146 BOOLEAN,
ODS_ROW_148 BOOLEAN,
ODS_ROW_149 BOOLEAN,
ODS_ROW_151 BOOLEAN,
ODS_ROW_152 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
ONC_QC_002_FLAG BOOLEAN,
ONC_QC_003_FLAG BOOLEAN,
ONC_QC_004_FLAG BOOLEAN,
ONC_QC_005_FLAG BOOLEAN,
ONC_QC_006_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
CC_FLAG,
ODS_ROW_118,
ODS_ROW_119,
ODS_ROW_121,
ODS_ROW_122,
ODS_ROW_124,
ODS_ROW_125,
ODS_ROW_127,
ODS_ROW_128,
ODS_ROW_130,
ODS_ROW_131,
ODS_ROW_133,
ODS_ROW_134,
ODS_ROW_136,
ODS_ROW_137,
ODS_ROW_139,
ODS_ROW_140,
ODS_ROW_142,
ODS_ROW_143,
ODS_ROW_145,
ODS_ROW_146,
ODS_ROW_148,
ODS_ROW_149,
ODS_ROW_151,
ODS_ROW_152,
FIRST_TRT_FLAG,
SURG_TRT_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false)) AS cc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false)) AS ods_row_118,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_119,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false)) AS ods_row_121,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_122,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_124,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_125,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_127,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false)) AS ods_row_128,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_130,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_131,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false)) AS ods_row_133,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_12,
     false)) AS ods_row_134,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_136,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_137,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_139,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_140,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_142,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_143,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_145,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_146,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_148,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_149,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_22,
     false) 
AND COALESCE(p.condition_23,
     false)) AS ods_row_151,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_152,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_20,
     false)) 
OR (COALESCE(p.condition_06,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false))) AS onc_qc_002_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false))) AS onc_qc_003_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_05,
     false))) AS onc_qc_004_flag,
((COALESCE(p.condition_07,
     false))) AS onc_qc_005_flag,
((COALESCE(p.condition_08,
     false))) AS onc_qc_006_flag,
((COALESCE(p.condition_10,
     false))) AS onc_qc_008_flag,
((COALESCE(p.condition_11,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_12,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_22,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_14,
     false))) AS onc_qc_012_flag,
((COALESCE(p.condition_15,
     false))) AS onc_qc_013_flag,
((COALESCE(p.condition_16,
     false))) AS onc_qc_014_flag,
((COALESCE(p.condition_18,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false))) AS onc_qc_016_flag,
((COALESCE(p.condition_19,
     false))) AS onc_qc_017_flag,
((COALESCE(p.condition_21,
     false))) AS onc_qc_018_flag,
((COALESCE(p.condition_23,
     false))) AS onc_qc_019_flag
FROM
tmp.tmp_onc_qctag_inp_cc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_04_case_flags ON tmp.tmp_onc_qctag_inp_cc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
ONC_QC_002_FLAG BOOLEAN,
ONC_QC_003_FLAG BOOLEAN,
ONC_QC_004_FLAG BOOLEAN,
ONC_QC_005_FLAG BOOLEAN,
ONC_QC_006_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CC_FLAG,
FIRST_TRT_FLAG,
SURG_TRT_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(cc_flag) AS cc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(onc_qc_002_flag) AS onc_qc_002_flag,
BOOL_OR(onc_qc_003_flag) AS onc_qc_003_flag,
BOOL_OR(onc_qc_004_flag) AS onc_qc_004_flag,
BOOL_OR(onc_qc_005_flag) AS onc_qc_005_flag,
BOOL_OR(onc_qc_006_flag) AS onc_qc_006_flag,
BOOL_OR(onc_qc_008_flag) AS onc_qc_008_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag,
BOOL_OR(onc_qc_013_flag) AS onc_qc_013_flag,
BOOL_OR(onc_qc_014_flag) AS onc_qc_014_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag,
BOOL_OR(onc_qc_017_flag) AS onc_qc_017_flag,
BOOL_OR(onc_qc_018_flag) AS onc_qc_018_flag,
BOOL_OR(onc_qc_019_flag) AS onc_qc_019_flag
FROM
tmp.tmp_onc_qctag_inp_cc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_cc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_cc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_cc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_cc_06_representative_case ON tmp.tmp_onc_qctag_inp_cc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_cc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_08_emr_display ON tmp.tmp_onc_qctag_inp_cc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_09_order_display ON tmp.tmp_onc_qctag_inp_cc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_cc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_10_operation_display ON tmp.tmp_onc_qctag_inp_cc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_cc_14_pathology_report ON tmp.tmp_onc_qctag_inp_cc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_cc_15_tnm_values ON tmp.tmp_onc_qctag_inp_cc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_cc_12_visit_base ON tmp.tmp_onc_qctag_inp_cc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_cc_main changed
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_cc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_cc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_cc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
CC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
ONC_QC_002_FLAG VARCHAR(8),
ONC_QC_003_FLAG VARCHAR(8),
ONC_QC_004_FLAG VARCHAR(8),
ONC_QC_005_FLAG VARCHAR(8),
ONC_QC_006_FLAG VARCHAR(8),
ONC_QC_008_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_012_FLAG VARCHAR(8),
ONC_QC_013_FLAG VARCHAR(8),
ONC_QC_014_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
ONC_QC_017_FLAG VARCHAR(8),
ONC_QC_018_FLAG VARCHAR(8),
ONC_QC_019_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
POST_TNM_FLAG CHARACTER VARYING(8),
CLIN_FIGO_CODE CHARACTER VARYING(64),
CLIN_FIGO_NO CHARACTER VARYING(64),
PE_EVAL_FLAG CHARACTER VARYING(8),
ALT_INFORM_FLAG CHARACTER VARYING(8),
TB_DONE_FLAG CHARACTER VARYING(8),
STD_MR_FLAG CHARACTER VARYING(8),
NO_REC_FLAG CHARACTER VARYING(8),
CASE_SUM_FLAG CHARACTER VARYING(8),
CLIN_RSC_FLAG CHARACTER VARYING(8),
HPV_VACC_FLAG CHARACTER VARYING(8),
LT45_FLAG CHARACTER VARYING(8),
GT45_FLAG CHARACTER VARYING(8),
FIRST_TNM_FLAG CHARACTER VARYING(8),
MOL_NEED_FLAG CHARACTER VARYING(8),
MOL_DONE_FLAG CHARACTER VARYING(8),
MOL_INFO_FLAG CHARACTER VARYING(8),
PATH_RPT_FLAG CHARACTER VARYING(8),
MDT_NEED_FLAG CHARACTER VARYING(8),
MDT_DONE_FLAG CHARACTER VARYING(8),
RADCHM_IMM_FLAG CHARACTER VARYING(8),
RT_FLAG CHARACTER VARYING(8),
ERLY_RH_FLAG CHARACTER VARYING(8),
RT_QUAL_FLAG CHARACTER VARYING(8),
SURG_IND_FLAG CHARACTER VARYING(8),
PEVAL_FLAG CHARACTER VARYING(8),
SRCD_FLAG CHARACTER VARYING(8),
ABX_FLAG CHARACTER VARYING(8),
ABX_NORM_FLAG CHARACTER VARYING(8),
MG_NEG_FLAG CHARACTER VARYING(8),
MG_NEG_3Y_FLAG CHARACTER VARYING(8),
LT2B_FLAG CHARACTER VARYING(8),
UPGRD_FLAG CHARACTER VARYING(8),
PT1B1_FLAG CHARACTER VARYING(8),
PT1B1N0_FLAG CHARACTER VARYING(8),
PT1B1N0_RCHM_FLAG CHARACTER VARYING(8),
LN_NEG_FLAG CHARACTER VARYING(8),
T1_SURG_FLAG CHARACTER VARYING(8),
LN_STG_DONE_FLAG CHARACTER VARYING(8),
STEP_DX_FLAG CHARACTER VARYING(8),
FERT_WISH_FLAG CHARACTER VARYING(8),
FERT_IMPL_FLAG CHARACTER VARYING(8),
FERT_FLAG CHARACTER VARYING(8),
FERT_COM_FLAG CHARACTER VARYING(8),
IB1_FERT_FLAG CHARACTER VARYING(8),
IB1_FERT_COM_FLAG CHARACTER VARYING(8),
FERT_ELIG_FLAG CHARACTER VARYING(8),
POSTTX_TYPE CHARACTER VARYING(8),
VTE_EVAL_FLAG CHARACTER VARYING(8),
VTE_HI_FLAG CHARACTER VARYING(8),
BLEED_EVAL_FLAG CHARACTER VARYING(8),
VTE_PREV_FLAG CHARACTER VARYING(8),
VTE_OCC_FLAG CHARACTER VARYING(8),
FUP2Y_FLAG CHARACTER VARYING(8),
FUP30D_FLAG CHARACTER VARYING(8),
FISTULA_FLAG CHARACTER VARYING(8),
PEDU_FLAG CHARACTER VARYING(8),
IB1_MG_NEG_FUP2Y_RECUR_FLAG CHARACTER VARYING(8),
RECUR2Y_FLAG CHARACTER VARYING(8),
FUP5Y_FLAG CHARACTER VARYING(8),
FUP5Y_NORM_FLAG CHARACTER VARYING(8),
RT_3Y_FLAG CHARACTER VARYING(8),
SURG_3Y_FLAG CHARACTER VARYING(8),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_cc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
CC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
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
POST_TNM_FLAG,
CLIN_FIGO_CODE,
CLIN_FIGO_NO,
PE_EVAL_FLAG,
ALT_INFORM_FLAG,
TB_DONE_FLAG,
STD_MR_FLAG,
NO_REC_FLAG,
CASE_SUM_FLAG,
CLIN_RSC_FLAG,
HPV_VACC_FLAG,
LT45_FLAG,
GT45_FLAG,
FIRST_TNM_FLAG,
MOL_NEED_FLAG,
MOL_DONE_FLAG,
MOL_INFO_FLAG,
PATH_RPT_FLAG,
MDT_NEED_FLAG,
MDT_DONE_FLAG,
RADCHM_IMM_FLAG,
RT_FLAG,
ERLY_RH_FLAG,
RT_QUAL_FLAG,
SURG_IND_FLAG,
PEVAL_FLAG,
SRCD_FLAG,
ABX_FLAG,
ABX_NORM_FLAG,
MG_NEG_FLAG,
MG_NEG_3Y_FLAG,
LT2B_FLAG,
UPGRD_FLAG,
PT1B1_FLAG,
PT1B1N0_FLAG,
PT1B1N0_RCHM_FLAG,
LN_NEG_FLAG,
T1_SURG_FLAG,
LN_STG_DONE_FLAG,
STEP_DX_FLAG,
FERT_WISH_FLAG,
FERT_IMPL_FLAG,
FERT_FLAG,
FERT_COM_FLAG,
IB1_FERT_FLAG,
IB1_FERT_COM_FLAG,
FERT_ELIG_FLAG,
POSTTX_TYPE,
VTE_EVAL_FLAG,
VTE_HI_FLAG,
BLEED_EVAL_FLAG,
VTE_PREV_FLAG,
VTE_OCC_FLAG,
FUP2Y_FLAG,
FUP30D_FLAG,
FISTULA_FLAG,
PEDU_FLAG,
IB1_MG_NEG_FUP2Y_RECUR_FLAG,
RECUR2Y_FLAG,
FUP5Y_FLAG,
FUP5Y_NORM_FLAG,
RT_3Y_FLAG,
SURG_3Y_FLAG
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.cc_flag 
THEN '98175' 
ELSE '98176' 
END AS CC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
previous.first_tumor_drug_flag AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.onc_qc_002_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_002_FLAG,
CASE 
WHEN f.onc_qc_003_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_003_FLAG,
CASE 
WHEN f.onc_qc_004_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_004_FLAG,
CASE 
WHEN f.onc_qc_005_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_005_FLAG,
CASE 
WHEN f.onc_qc_006_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_006_FLAG,
CASE 
WHEN f.onc_qc_008_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_008_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG,
CASE 
WHEN f.onc_qc_013_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_013_FLAG,
CASE 
WHEN f.onc_qc_014_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_014_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
CASE 
WHEN f.onc_qc_017_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_017_FLAG,
CASE 
WHEN f.onc_qc_018_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_018_FLAG,
CASE 
WHEN f.onc_qc_019_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_019_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
previous.post_tnm_flag AS POST_TNM_FLAG,
previous.clin_figo_code AS CLIN_FIGO_CODE,
previous.clin_figo_no AS CLIN_FIGO_NO,
previous.pe_eval_flag AS PE_EVAL_FLAG,
previous.alt_inform_flag AS ALT_INFORM_FLAG,
previous.tb_done_flag AS TB_DONE_FLAG,
previous.std_mr_flag AS STD_MR_FLAG,
previous.no_rec_flag AS NO_REC_FLAG,
previous.case_sum_flag AS CASE_SUM_FLAG,
previous.clin_rsc_flag AS CLIN_RSC_FLAG,
previous.hpv_vacc_flag AS HPV_VACC_FLAG,
previous.lt45_flag AS LT45_FLAG,
previous.gt45_flag AS GT45_FLAG,
previous.first_tnm_flag AS FIRST_TNM_FLAG,
previous.mol_need_flag AS MOL_NEED_FLAG,
previous.mol_done_flag AS MOL_DONE_FLAG,
previous.mol_info_flag AS MOL_INFO_FLAG,
previous.path_rpt_flag AS PATH_RPT_FLAG,
previous.mdt_need_flag AS MDT_NEED_FLAG,
previous.mdt_done_flag AS MDT_DONE_FLAG,
previous.radchm_imm_flag AS RADCHM_IMM_FLAG,
previous.rt_flag AS RT_FLAG,
previous.erly_rh_flag AS ERLY_RH_FLAG,
previous.rt_qual_flag AS RT_QUAL_FLAG,
previous.surg_ind_flag AS SURG_IND_FLAG,
previous.peval_flag AS PEVAL_FLAG,
previous.srcd_flag AS SRCD_FLAG,
previous.abx_flag AS ABX_FLAG,
previous.abx_norm_flag AS ABX_NORM_FLAG,
previous.mg_neg_flag AS MG_NEG_FLAG,
previous.mg_neg_3y_flag AS MG_NEG_3Y_FLAG,
previous.lt2b_flag AS LT2B_FLAG,
previous.upgrd_flag AS UPGRD_FLAG,
previous.pt1b1_flag AS PT1B1_FLAG,
previous.pt1b1n0_flag AS PT1B1N0_FLAG,
previous.pt1b1n0_rchm_flag AS PT1B1N0_RCHM_FLAG,
previous.ln_neg_flag AS LN_NEG_FLAG,
previous.t1_surg_flag AS T1_SURG_FLAG,
previous.ln_stg_done_flag AS LN_STG_DONE_FLAG,
previous.step_dx_flag AS STEP_DX_FLAG,
previous.fert_wish_flag AS FERT_WISH_FLAG,
previous.fert_impl_flag AS FERT_IMPL_FLAG,
previous.fert_flag AS FERT_FLAG,
previous.fert_com_flag AS FERT_COM_FLAG,
previous.ib1_fert_flag AS IB1_FERT_FLAG,
previous.ib1_fert_com_flag AS IB1_FERT_COM_FLAG,
previous.fert_elig_flag AS FERT_ELIG_FLAG,
previous.posttx_type AS POSTTX_TYPE,
previous.vte_eval_flag AS VTE_EVAL_FLAG,
previous.vte_hi_flag AS VTE_HI_FLAG,
previous.bleed_eval_flag AS BLEED_EVAL_FLAG,
previous.vte_prev_flag AS VTE_PREV_FLAG,
previous.vte_occ_flag AS VTE_OCC_FLAG,
previous.fup2y_flag AS FUP2Y_FLAG,
previous.fup30d_flag AS FUP30D_FLAG,
previous.fistula_flag AS FISTULA_FLAG,
previous.pedu_flag AS PEDU_FLAG,
previous.ib1_mg_neg_fup2y_recur_flag AS IB1_MG_NEG_FUP2Y_RECUR_FLAG,
previous.recur2y_flag AS RECUR2Y_FLAG,
previous.fup5y_flag AS FUP5Y_FLAG,
previous.fup5y_norm_flag AS FUP5Y_NORM_FLAG,
previous.rt_3y_flag AS RT_3Y_FLAG,
previous.surg_3y_flag AS SURG_3Y_FLAG
FROM
tmp.tmp_onc_qctag_inp_cc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_cc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_cc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_cc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_cc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_CC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_CC t
USING
tmp.tmp_onc_qctag_inp_cc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_CC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
CC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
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
POST_TNM_FLAG,
CLIN_FIGO_CODE,
CLIN_FIGO_NO,
PE_EVAL_FLAG,
ALT_INFORM_FLAG,
TB_DONE_FLAG,
STD_MR_FLAG,
NO_REC_FLAG,
CASE_SUM_FLAG,
CLIN_RSC_FLAG,
HPV_VACC_FLAG,
LT45_FLAG,
GT45_FLAG,
FIRST_TNM_FLAG,
MOL_NEED_FLAG,
MOL_DONE_FLAG,
MOL_INFO_FLAG,
PATH_RPT_FLAG,
MDT_NEED_FLAG,
MDT_DONE_FLAG,
RADCHM_IMM_FLAG,
RT_FLAG,
ERLY_RH_FLAG,
RT_QUAL_FLAG,
SURG_IND_FLAG,
PEVAL_FLAG,
SRCD_FLAG,
ABX_FLAG,
ABX_NORM_FLAG,
MG_NEG_FLAG,
MG_NEG_3Y_FLAG,
LT2B_FLAG,
UPGRD_FLAG,
PT1B1_FLAG,
PT1B1N0_FLAG,
PT1B1N0_RCHM_FLAG,
LN_NEG_FLAG,
T1_SURG_FLAG,
LN_STG_DONE_FLAG,
STEP_DX_FLAG,
FERT_WISH_FLAG,
FERT_IMPL_FLAG,
FERT_FLAG,
FERT_COM_FLAG,
IB1_FERT_FLAG,
IB1_FERT_COM_FLAG,
FERT_ELIG_FLAG,
POSTTX_TYPE,
VTE_EVAL_FLAG,
VTE_HI_FLAG,
BLEED_EVAL_FLAG,
VTE_PREV_FLAG,
VTE_OCC_FLAG,
FUP2Y_FLAG,
FUP30D_FLAG,
FISTULA_FLAG,
PEDU_FLAG,
IB1_MG_NEG_FUP2Y_RECUR_FLAG,
RECUR2Y_FLAG,
FUP5Y_FLAG,
FUP5Y_NORM_FLAG,
RT_3Y_FLAG,
SURG_3Y_FLAG
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.CC_FLAG AS CC_FLAG,
     -- 宫颈癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(宫颈癌)
f.ONC_QC_002_FLAG AS ONC_QC_002_FLAG,
     -- 首次治疗前完成FIGO分期标志
f.ONC_QC_003_FLAG AS ONC_QC_003_FLAG,
     -- 首次治疗前FIGO分期检查策略符合标志
f.ONC_QC_004_FLAG AS ONC_QC_004_FLAG,
     -- 首次治疗前完成病理学诊断标志
f.ONC_QC_005_FLAG AS ONC_QC_005_FLAG,
     -- 早期宫颈癌标志
f.ONC_QC_006_FLAG AS ONC_QC_006_FLAG,
     -- 术中淋巴结切除标志(含前哨)标志
f.ONC_QC_008_FLAG AS ONC_QC_008_FLAG,
     -- 术后病理高危因素标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- 同步放化疗标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 术后病理Sedlis标准中危因素标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- 放疗标志(宫颈癌)标志
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG,
     -- 中晚期宫颈癌标志
f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG,
     -- 体外放疗标志
f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG,
     -- 精确体外放疗标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- 近距离放疗标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 精确近距离放疗标志
f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG,
     -- 标准增敏化疗方案标志
f.ONC_QC_018_FLAG AS ONC_QC_018_FLAG,
     -- 手术并发症标志(宫颈癌)标志
f.ONC_QC_019_FLAG AS ONC_QC_019_FLAG,
     -- 放疗近期并发症标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.POST_TNM_FLAG AS POST_TNM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.CLIN_FIGO_CODE AS CLIN_FIGO_CODE,
     -- 保留 GA2604 目标表已有的扩展值
f.CLIN_FIGO_NO AS CLIN_FIGO_NO,
     -- 保留 GA2604 目标表已有的扩展值
f.PE_EVAL_FLAG AS PE_EVAL_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.ALT_INFORM_FLAG AS ALT_INFORM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.TB_DONE_FLAG AS TB_DONE_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.STD_MR_FLAG AS STD_MR_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.NO_REC_FLAG AS NO_REC_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.CASE_SUM_FLAG AS CASE_SUM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.CLIN_RSC_FLAG AS CLIN_RSC_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.HPV_VACC_FLAG AS HPV_VACC_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.LT45_FLAG AS LT45_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.GT45_FLAG AS GT45_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FIRST_TNM_FLAG AS FIRST_TNM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.MOL_NEED_FLAG AS MOL_NEED_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.MOL_DONE_FLAG AS MOL_DONE_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.MOL_INFO_FLAG AS MOL_INFO_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.PATH_RPT_FLAG AS PATH_RPT_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.MDT_NEED_FLAG AS MDT_NEED_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.MDT_DONE_FLAG AS MDT_DONE_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.RADCHM_IMM_FLAG AS RADCHM_IMM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.RT_FLAG AS RT_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.ERLY_RH_FLAG AS ERLY_RH_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.RT_QUAL_FLAG AS RT_QUAL_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.SURG_IND_FLAG AS SURG_IND_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.PEVAL_FLAG AS PEVAL_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.SRCD_FLAG AS SRCD_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.ABX_FLAG AS ABX_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.ABX_NORM_FLAG AS ABX_NORM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.MG_NEG_FLAG AS MG_NEG_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.MG_NEG_3Y_FLAG AS MG_NEG_3Y_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.LT2B_FLAG AS LT2B_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.UPGRD_FLAG AS UPGRD_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.PT1B1_FLAG AS PT1B1_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.PT1B1N0_FLAG AS PT1B1N0_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.PT1B1N0_RCHM_FLAG AS PT1B1N0_RCHM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.LN_NEG_FLAG AS LN_NEG_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.T1_SURG_FLAG AS T1_SURG_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.LN_STG_DONE_FLAG AS LN_STG_DONE_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.STEP_DX_FLAG AS STEP_DX_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FERT_WISH_FLAG AS FERT_WISH_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FERT_IMPL_FLAG AS FERT_IMPL_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FERT_FLAG AS FERT_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FERT_COM_FLAG AS FERT_COM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.IB1_FERT_FLAG AS IB1_FERT_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.IB1_FERT_COM_FLAG AS IB1_FERT_COM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FERT_ELIG_FLAG AS FERT_ELIG_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.POSTTX_TYPE AS POSTTX_TYPE,
     -- 保留 GA2604 目标表已有的扩展值
f.VTE_EVAL_FLAG AS VTE_EVAL_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.VTE_HI_FLAG AS VTE_HI_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.BLEED_EVAL_FLAG AS BLEED_EVAL_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.VTE_PREV_FLAG AS VTE_PREV_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.VTE_OCC_FLAG AS VTE_OCC_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FUP2Y_FLAG AS FUP2Y_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FUP30D_FLAG AS FUP30D_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FISTULA_FLAG AS FISTULA_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.PEDU_FLAG AS PEDU_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.IB1_MG_NEG_FUP2Y_RECUR_FLAG AS IB1_MG_NEG_FUP2Y_RECUR_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.RECUR2Y_FLAG AS RECUR2Y_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FUP5Y_FLAG AS FUP5Y_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.FUP5Y_NORM_FLAG AS FUP5Y_NORM_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.RT_3Y_FLAG AS RT_3Y_FLAG,
     -- 保留 GA2604 目标表已有的扩展值
f.SURG_3Y_FLAG AS SURG_3Y_FLAG -- 保留 GA2604 目标表已有的扩展值
FROM
tmp.tmp_onc_qctag_inp_cc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_cc_main;
```

## 子作业 3 (job503029855358019585 - ONC_QCTAG_INP_CRC_60)

目标表：PUBLIC.ONC_QCTAG_INP_CRC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_CRC 肿瘤专业（结直肠癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_vte.scale_report vte
CROSS 
JOIN
ods_win60.mahp_dmts_main m
WHERE
vte.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
AND m.encounter_id = 
CASE 
WHEN BTRIM(vte.jzlsh) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(vte.jzlsh)::numeric 
END
;
ANALYZE tmp.tmp_onc_qctag_inp_crc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C18%',
     'C19%',
     'C20%'])
)
;
CREATE INDEX idx_onc_qctag_inp_crc_01_cases ON tmp.tmp_onc_qctag_inp_crc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_crc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 187、188、190、191、193、194、199、200、202、203、205、206、208、209、211、212、214、215、217、218、220、221 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND (
a1.DIAGNOSIS_NO LIKE 'C18%'  
OR
a1.DIAGNOSIS_NO LIKE 'C19%'  
OR
a1.DIAGNOSIS_NO LIKE 'C20%'
)
)
)
;
-- 条件 02，来源 ODS_SQL 第 187、188、190、191、193、194 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 187 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 04，来源 ODS_SQL 第 187 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 05，来源 ODS_SQL 第 187 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 06，来源 ODS_SQL 第 190 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%胸部%增强%' and yzx.CS_NAME like '%CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 07，来源 ODS_SQL 第 190 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%腹部%增强%' and yzx.CS_NAME like '%CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 08，来源 ODS_SQL 第 190 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%盆腔%增强%' and yzx.CS_NAME like '%CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 09，来源 ODS_SQL 第 193、194 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 10，来源 ODS_SQL 第 193 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 11，来源 ODS_SQL 第 196、197 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C20%'
)
)
;
-- 条件 12，来源 ODS_SQL 第 196、197 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957286|T3|957287|T4')
)
)
;
-- 条件 13，来源 ODS_SQL 第 196、197 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957290|N1|957291|N2')
)
)
;
-- 条件 14，来源 ODS_SQL 第 196、197 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957294|M0')
)
)
;
-- 条件 15，来源 ODS_SQL 第 196、197 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '48.3%'
OR ot.OPERATION_NO LIKE '48.4%'
OR ot.OPERATION_NO LIKE '48.5%'
OR ot.OPERATION_NO LIKE '48.61%'
OR ot.OPERATION_NO LIKE '48.62%'
OR ot.OPERATION_NO LIKE '48.63%'
OR ot.OPERATION_NO LIKE '48.64%'
OR ot.OPERATION_NO LIKE '48.65%'
OR ot.OPERATION_NO LIKE '48.69%'
)
)
)
;
-- 条件 16，来源 ODS_SQL 第 196 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)(卡培他滨|氟尿嘧啶|同步放疗)')
)
)
;
-- 条件 17，来源 ODS_SQL 第 199、200 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)靶向治疗|免疫治疗')
)
)
;
-- 条件 18，来源 ODS_SQL 第 199 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程记录')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)KRAS|NRAS|BRAF|MLH1|PMS2|MSH2|MSH6蛋白|MSI')
)
)
;
-- 条件 19，来源 ODS_SQL 第 199 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)分子病理|免疫组化|特殊染色|基因检测')
)
)
;
-- 条件 20，来源 ODS_SQL 第 202、203、208、209、211、212、214、215、220、221 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '17.3%'
OR ot.OPERATION_NO LIKE '45.4%'
OR ot.OPERATION_NO LIKE '45.7%'
OR ot.OPERATION_NO LIKE '45.8%'
OR ot.OPERATION_NO LIKE '48.3%'
OR ot.OPERATION_NO LIKE '48.4%'
OR ot.OPERATION_NO LIKE '48.5%'
OR ot.OPERATION_NO LIKE '48.61%'
OR ot.OPERATION_NO LIKE '48.62%'
OR ot.OPERATION_NO LIKE '48.63%'
OR ot.OPERATION_NO LIKE '48.64%'
OR ot.OPERATION_NO LIKE '48.65%'
OR ot.OPERATION_NO LIKE '48.69%'
)
)
)
;
-- 条件 21，来源 ODS_SQL 第 202、203 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
NOT EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)(卡培他滨|氟尿嘧啶|同步放疗)')
)
)
;
-- 条件 22，来源 ODS_SQL 第 202 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND SUBSTRING((se.INP_EMR_DATA_ELEMENT_VALUE)::text 
FROM '(?ip)淋巴结.*(\d+).*枚')::numeric>=12
)
)
;
-- 条件 23，来源 ODS_SQL 第 205、206 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND (( se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957295|M1'))
OR
( se.INP_EMR_DATA_ELEMENT_NAME='肿瘤临床分期代码'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)64138|Ⅳ期')))
)
)
;
-- 条件 24，来源 ODS_SQL 第 205、206 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
24
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)化学治疗')
)
)
;
-- 条件 25，来源 ODS_SQL 第 205 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
25
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程记录')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)FOLFOX|FOLFIRI|CapeOx|XELOX|奥沙利铂|伊立替康|氟尿嘧啶|卡培他滨|贝伐珠单抗')
)
)
;
-- 条件 26，来源 ODS_SQL 第 208 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
26
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)死亡记录')
)
)
;
-- 条件 27，来源 ODS_SQL 第 211 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
27
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)日常病程|手术记录')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)吻合口瘘.*手术')
)
)
;
-- 条件 28，来源 ODS_SQL 第 214 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
28
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)pT*N*M')
)
)
;
-- 条件 29，来源 ODS_SQL 第 217、218 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
29
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND NOT ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)手术治疗')
)
)
;
-- 条件 30，来源 ODS_SQL 第 217 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
30
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
(EXISTS (
select  1
FROM
ods_vte.scale_report vte
WHERE
CASE 
WHEN BTRIM(vte.JZLSH) ~ '^[+-]?[0-9]+([.][0-9]+)?$' 
THEN BTRIM(vte.JZLSH)::numeric 
END  = m.ENCOUNTER_ID
AND vte.SCALE_NAME='非手术患者Padua评分' and vte.IS_DELETED IS FALSE
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_main other_case
WHERE
other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.inpatient_encounter other_visit
WHERE
other_visit.encounter_id = m.encounter_id
AND other_visit.hospital_soid IS DISTINCT 
FROM m.hospital_soid
))
;
-- 条件 31，来源 ODS_SQL 第 220 行。
INSERT INTO tmp.tmp_onc_qctag_inp_crc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
31
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)术前讨论记录')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)非计划.*手术')
)
)
;
CREATE INDEX idx_onc_qctag_inp_crc_predicates ON tmp.tmp_onc_qctag_inp_crc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN,
CONDITION_24 BOOLEAN,
CONDITION_25 BOOLEAN,
CONDITION_26 BOOLEAN,
CONDITION_27 BOOLEAN,
CONDITION_28 BOOLEAN,
CONDITION_29 BOOLEAN,
CONDITION_30 BOOLEAN,
CONDITION_31 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23,
CONDITION_24,
CONDITION_25,
CONDITION_26,
CONDITION_27,
CONDITION_28,
CONDITION_29,
CONDITION_30,
CONDITION_31
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23,
BOOL_OR(condition_id = 24) AS condition_24,
BOOL_OR(condition_id = 25) AS condition_25,
BOOL_OR(condition_id = 26) AS condition_26,
BOOL_OR(condition_id = 27) AS condition_27,
BOOL_OR(condition_id = 28) AS condition_28,
BOOL_OR(condition_id = 29) AS condition_29,
BOOL_OR(condition_id = 30) AS condition_30,
BOOL_OR(condition_id = 31) AS condition_31
FROM
tmp.tmp_onc_qctag_inp_crc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_crc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
CRC_FLAG BOOLEAN,
ODS_ROW_187 BOOLEAN,
ODS_ROW_188 BOOLEAN,
ODS_ROW_190 BOOLEAN,
ODS_ROW_191 BOOLEAN,
ODS_ROW_193 BOOLEAN,
ODS_ROW_194 BOOLEAN,
ODS_ROW_196 BOOLEAN,
ODS_ROW_197 BOOLEAN,
ODS_ROW_199 BOOLEAN,
ODS_ROW_200 BOOLEAN,
ODS_ROW_202 BOOLEAN,
ODS_ROW_203 BOOLEAN,
ODS_ROW_205 BOOLEAN,
ODS_ROW_206 BOOLEAN,
ODS_ROW_208 BOOLEAN,
ODS_ROW_209 BOOLEAN,
ODS_ROW_211 BOOLEAN,
ODS_ROW_212 BOOLEAN,
ODS_ROW_214 BOOLEAN,
ODS_ROW_215 BOOLEAN,
ODS_ROW_217 BOOLEAN,
ODS_ROW_218 BOOLEAN,
ODS_ROW_220 BOOLEAN,
ODS_ROW_221 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
NEOADJ_TRT_FLAG BOOLEAN,
ONC_QC_006_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN,
ONC_QC_021_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
CRC_FLAG,
ODS_ROW_187,
ODS_ROW_188,
ODS_ROW_190,
ODS_ROW_191,
ODS_ROW_193,
ODS_ROW_194,
ODS_ROW_196,
ODS_ROW_197,
ODS_ROW_199,
ODS_ROW_200,
ODS_ROW_202,
ODS_ROW_203,
ODS_ROW_205,
ODS_ROW_206,
ODS_ROW_208,
ODS_ROW_209,
ODS_ROW_211,
ODS_ROW_212,
ODS_ROW_214,
ODS_ROW_215,
ODS_ROW_217,
ODS_ROW_218,
ODS_ROW_220,
ODS_ROW_221,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_006_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_11,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_11,
     false)) AS crc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_187,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_188,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_190,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_191,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_193,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_194,
(COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_196,
(COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_197,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_199,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_200,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_202,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_203,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_23,
     false) 
AND COALESCE(p.condition_24,
     false) 
AND COALESCE(p.condition_25,
     false)) AS ods_row_205,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_23,
     false) 
AND COALESCE(p.condition_24,
     false)) AS ods_row_206,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_26,
     false)) AS ods_row_208,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_209,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_27,
     false)) AS ods_row_211,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_212,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_28,
     false)) AS ods_row_214,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_215,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_29,
     false) 
AND COALESCE(p.condition_30,
     false)) AS ods_row_217,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_29,
     false)) AS ods_row_218,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_31,
     false)) AS ods_row_220,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_221,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false))) AS first_nonsurg_trt_flag,
((COALESCE(p.condition_20,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false))) AS pre_nonsurg_path_dx_flag,
((COALESCE(p.condition_16,
     false))) AS neoadj_trt_flag,
((COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false))) AS onc_qc_006_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_21,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_22,
     false))) AS onc_qc_012_flag,
((COALESCE(p.condition_23,
     false))) AS onc_qc_013_flag,
((COALESCE(p.condition_24,
     false))) AS onc_qc_014_flag,
((COALESCE(p.condition_25,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_26,
     false))) AS onc_qc_016_flag,
((COALESCE(p.condition_27,
     false))) AS onc_qc_017_flag,
((COALESCE(p.condition_28,
     false))) AS onc_qc_018_flag,
((COALESCE(p.condition_29,
     false))) AS onc_qc_019_flag,
((COALESCE(p.condition_30,
     false))) AS onc_qc_020_flag,
((COALESCE(p.condition_31,
     false))) AS onc_qc_021_flag
FROM
tmp.tmp_onc_qctag_inp_crc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_04_case_flags ON tmp.tmp_onc_qctag_inp_crc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CRC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
NEOADJ_TRT_FLAG BOOLEAN,
ONC_QC_006_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN,
ONC_QC_021_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CRC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_006_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(crc_flag) AS crc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_nonsurg_trt_flag) AS first_nonsurg_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(pre_nonsurg_path_dx_flag) AS pre_nonsurg_path_dx_flag,
BOOL_OR(neoadj_trt_flag) AS neoadj_trt_flag,
BOOL_OR(onc_qc_006_flag) AS onc_qc_006_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag,
BOOL_OR(onc_qc_013_flag) AS onc_qc_013_flag,
BOOL_OR(onc_qc_014_flag) AS onc_qc_014_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag,
BOOL_OR(onc_qc_017_flag) AS onc_qc_017_flag,
BOOL_OR(onc_qc_018_flag) AS onc_qc_018_flag,
BOOL_OR(onc_qc_019_flag) AS onc_qc_019_flag,
BOOL_OR(onc_qc_020_flag) AS onc_qc_020_flag,
BOOL_OR(onc_qc_021_flag) AS onc_qc_021_flag
FROM
tmp.tmp_onc_qctag_inp_crc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_crc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_crc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_crc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_crc_06_representative_case ON tmp.tmp_onc_qctag_inp_crc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_crc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_08_emr_display ON tmp.tmp_onc_qctag_inp_crc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_09_order_display ON tmp.tmp_onc_qctag_inp_crc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_crc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_10_operation_display ON tmp.tmp_onc_qctag_inp_crc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_crc_14_pathology_report ON tmp.tmp_onc_qctag_inp_crc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_crc_15_tnm_values ON tmp.tmp_onc_qctag_inp_crc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_crc_12_visit_base ON tmp.tmp_onc_qctag_inp_crc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_crc_main changed
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_crc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_crc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_crc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
CRC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_NONSURG_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
PRE_NONSURG_PATH_DX_FLAG VARCHAR(8),
NEOADJ_TRT_FLAG VARCHAR(8),
ONC_QC_006_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_012_FLAG VARCHAR(8),
ONC_QC_013_FLAG VARCHAR(8),
ONC_QC_014_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
ONC_QC_017_FLAG VARCHAR(8),
ONC_QC_018_FLAG VARCHAR(8),
ONC_QC_019_FLAG VARCHAR(8),
ONC_QC_020_FLAG VARCHAR(8),
ONC_QC_021_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_crc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
CRC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_006_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.crc_flag 
THEN '98175' 
ELSE '98176' 
END AS CRC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
CASE 
WHEN f.first_nonsurg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_NONSURG_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
previous.first_tumor_drug_flag AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.pre_nonsurg_path_dx_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_NONSURG_PATH_DX_FLAG,
CASE 
WHEN f.neoadj_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS NEOADJ_TRT_FLAG,
CASE 
WHEN f.onc_qc_006_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_006_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG,
CASE 
WHEN f.onc_qc_013_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_013_FLAG,
CASE 
WHEN f.onc_qc_014_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_014_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
CASE 
WHEN f.onc_qc_017_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_017_FLAG,
CASE 
WHEN f.onc_qc_018_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_018_FLAG,
CASE 
WHEN f.onc_qc_019_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_019_FLAG,
CASE 
WHEN f.onc_qc_020_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_020_FLAG,
CASE 
WHEN f.onc_qc_021_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_021_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_onc_qctag_inp_crc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_crc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_crc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_crc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_crc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_CRC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_CRC t
USING
tmp.tmp_onc_qctag_inp_crc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_CRC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
CRC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_006_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.CRC_FLAG AS CRC_FLAG,
     -- 结直肠癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_NONSURG_TRT_FLAG AS FIRST_NONSURG_TRT_FLAG,
     -- 首次非手术治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(结直肠癌)
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(结直肠癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(结直肠癌)
f.PRE_NONSURG_PATH_DX_FLAG AS PRE_NONSURG_PATH_DX_FLAG,
     -- 首次非手术治疗前完成病理学诊断标志
f.NEOADJ_TRT_FLAG AS NEOADJ_TRT_FLAG,
     -- 新辅助治疗标志
f.ONC_QC_006_FLAG AS ONC_QC_006_FLAG,
     -- 首诊局部进展期直肠癌标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- 靶向治疗和/或免疫治疗标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 治疗前基因检测和/或分子检测完成标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- 未接受新辅助治疗标志
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG,
     -- 术中淋巴结清扫≥12枚标志
f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG,
     -- 首诊转移性结直肠癌标志
f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG,
     -- 首次化疗标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- 一线化疗方案标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 术中死亡标志
f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG,
     -- 术后C级吻合口瘘标志
f.ONC_QC_018_FLAG AS ONC_QC_018_FLAG,
     -- 术后完成病理TNM分期标志(结直肠癌)标志
f.ONC_QC_019_FLAG AS ONC_QC_019_FLAG,
     -- 非手术治疗标志(结直肠癌)标志
f.ONC_QC_020_FLAG AS ONC_QC_020_FLAG,
     -- 非手术治疗后疗效评价标志(结直肠癌)标志
f.ONC_QC_021_FLAG AS ONC_QC_021_FLAG,
     -- 同次住院非计划二次手术标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM
tmp.tmp_onc_qctag_inp_crc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_crc_main;
```

## 子作业 4 (job503049683074541571 - ONC_QCTAG_INP_EC_60)

目标表：PUBLIC.ONC_QCTAG_INP_EC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_EC 肿瘤专业（食管及食管胃交界部癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT s.encounter_id,
     s.hospital_soid
FROM
ods_win60.inpatient_emr_section s
WHERE
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND s.encounter_id IS NOT NULL
AND s.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT s.encounter_id,
     s.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inpatient_emr_section s
ON s.inp_emr_set_id = es.inp_emr_set_id 
AND s.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND s.encounter_id IS NOT NULL
AND s.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_section s
JOIN
ods_win60.inpatient_emr_set es
ON s.inp_emr_set_id = es.inp_emr_set_id 
AND s.hospital_soid = es.hospital_soid
WHERE
s.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
;
ANALYZE tmp.tmp_onc_qctag_inp_ec_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C15%',
     'C16.0%'])
)
;
CREATE INDEX idx_onc_qctag_inp_ec_01_cases ON tmp.tmp_onc_qctag_inp_ec_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_ec_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 223、224、226、227、230、235、236、238、239、241、242、247、250、251 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND (
a1.DIAGNOSIS_NO LIKE 'C15%'
)
)
)
;
-- 条件 02，来源 ODS_SQL 第 223、224、226、227、229 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 223 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 04，来源 ODS_SQL 第 223 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 05，来源 ODS_SQL 第 223 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 06，来源 ODS_SQL 第 226 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
(
(   EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND ((yzx.ORDER_ITEM_CONTENT like '%胸部%' 
OR yzx.ORDER_ITEM_CONTENT like '%上腹部%') and yzx.CS_NAME like '%CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%颈部%' and (yzx.CS_NAME like '%彩超%' 
OR yzx.CS_NAME like '%CT%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
))
OR
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%PET/CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
)
;
-- 条件 07，来源 ODS_SQL 第 226 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.CS_NAME like '%胃镜%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 08，来源 ODS_SQL 第 229 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C15%'
)
)
;
-- 条件 09，来源 ODS_SQL 第 229 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 10，来源 ODS_SQL 第 230 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inpatient_emr_section a3
INNER JOIN
ods_win60.inpatient_emr_set a4
ON a4.hospital_soid = a3.hospital_soid 
AND a3.INP_EMR_SET_ID= a4.INP_EMR_SET_ID
WHERE
a3.hospital_soid = m.hospital_soid
AND ( a3.is_del = 0 
AND a4.is_del = 0
AND a3.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a3.INP_EMR_SECTION_NAME like '%既往史%' and a4.INP_EMR_SET_TITLE like '%入院记录%'
and NOT ((a3.INP_EMR_SECTION_PLAIN_TEXT)::text ~ '(?p)(食管).*?(肿瘤|癌)|(肿瘤|癌).*?(食管)')
)
)
;
-- 条件 11，来源 ODS_SQL 第 232、233 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND (a1.DIAGNOSIS_NO LIKE 'C16.0%')
)
)
;
-- 条件 12，来源 ODS_SQL 第 232 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)Siewert')
)
)
;
-- 条件 13，来源 ODS_SQL 第 235、236、238 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)FLOT|紫杉醇|多西他赛|顺铂|氟尿嘧啶|放疗|化疗')
)
)
;
-- 条件 14，来源 ODS_SQL 第 235、236、241、242 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '42.40%'
OR ot.OPERATION_NO LIKE '42.41%'
OR ot.OPERATION_NO LIKE '42.42%'
OR ot.OPERATION_NO LIKE '42.51%'
OR ot.OPERATION_NO LIKE '42.52%'
OR ot.OPERATION_NO LIKE '42.53%'
OR ot.OPERATION_NO LIKE '42.54%'
OR ot.OPERATION_NO LIKE '42.55%'
OR ot.OPERATION_NO LIKE '42.59%'
OR ot.OPERATION_NO LIKE '42.61%'
OR ot.OPERATION_NO LIKE '42.62%'
OR ot.OPERATION_NO LIKE '42.63%'
OR ot.OPERATION_NO LIKE '42.65%'
OR ot.OPERATION_NO LIKE '42.69%'
)
)
)
;
-- 条件 15，来源 ODS_SQL 第 235 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
)
)
;
-- 条件 16，来源 ODS_SQL 第 238、239 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
((EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957286|T3|957287|T4')
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957289|N0')
)
)) 
OR
(EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957284|T1|957285|T2|957286|T3|957287|T4')
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957290|N1|957291|N2|957292|N3')
)
)))
;
-- 条件 17，来源 ODS_SQL 第 241 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND SUBSTRING((se.INP_EMR_DATA_ELEMENT_VALUE)::text 
FROM '(?ip)淋巴结.*(\d+).*枚')::numeric>=15
)
)
;
-- 条件 18，来源 ODS_SQL 第 244、245 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND (
a1.DIAGNOSIS_NO LIKE 'C15%'
OR a1.DIAGNOSIS_NO LIKE 'C16.0%'
)
)
)
;
-- 条件 19，来源 ODS_SQL 第 244、245 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957295|M1')
)
)
;
-- 条件 20，来源 ODS_SQL 第 244、245 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤(免疫治疗|化疗|靶向治疗)')
)
)
;
-- 条件 21，来源 ODS_SQL 第 244 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)HER-2')
)
)
;
-- 条件 22，来源 ODS_SQL 第 247、248 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射治疗')
)
)
;
-- 条件 23，来源 ODS_SQL 第 247 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)IMRT|IGRT|DGRT|TOMO|SBRT|IORT|VMAT|质子或重离子放疗')
)
)
;
-- 条件 24，来源 ODS_SQL 第 248 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
24
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C15%'
)
)
;
-- 条件 25，来源 ODS_SQL 第 250、251 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
25
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)目的')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)根治')
)
)
;
-- 条件 26，来源 ODS_SQL 第 250 行。
INSERT INTO tmp.tmp_onc_qctag_inp_ec_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
26
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)受照剂量')
AND (se.INP_EMR_DATA_ELEMENT_VALUE)::text>='50'
)
)
;
CREATE INDEX idx_onc_qctag_inp_ec_predicates ON tmp.tmp_onc_qctag_inp_ec_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN,
CONDITION_24 BOOLEAN,
CONDITION_25 BOOLEAN,
CONDITION_26 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23,
CONDITION_24,
CONDITION_25,
CONDITION_26
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23,
BOOL_OR(condition_id = 24) AS condition_24,
BOOL_OR(condition_id = 25) AS condition_25,
BOOL_OR(condition_id = 26) AS condition_26
FROM
tmp.tmp_onc_qctag_inp_ec_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_03_predicate_flags ON tmp.tmp_onc_qctag_inp_ec_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
EC_FLAG BOOLEAN,
ODS_ROW_223 BOOLEAN,
ODS_ROW_224 BOOLEAN,
ODS_ROW_226 BOOLEAN,
ODS_ROW_227 BOOLEAN,
ODS_ROW_229 BOOLEAN,
ODS_ROW_230 BOOLEAN,
ODS_ROW_232 BOOLEAN,
ODS_ROW_233 BOOLEAN,
ODS_ROW_235 BOOLEAN,
ODS_ROW_236 BOOLEAN,
ODS_ROW_238 BOOLEAN,
ODS_ROW_239 BOOLEAN,
ODS_ROW_241 BOOLEAN,
ODS_ROW_242 BOOLEAN,
ODS_ROW_244 BOOLEAN,
ODS_ROW_245 BOOLEAN,
ODS_ROW_247 BOOLEAN,
ODS_ROW_248 BOOLEAN,
ODS_ROW_250 BOOLEAN,
ODS_ROW_251 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
NEOADJ_TRT_FLAG BOOLEAN,
ONC_QC_004_FLAG BOOLEAN,
ONC_QC_005_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
EC_FLAG,
ODS_ROW_223,
ODS_ROW_224,
ODS_ROW_226,
ODS_ROW_227,
ODS_ROW_229,
ODS_ROW_230,
ODS_ROW_232,
ODS_ROW_233,
ODS_ROW_235,
ODS_ROW_236,
ODS_ROW_238,
ODS_ROW_239,
ODS_ROW_241,
ODS_ROW_242,
ODS_ROW_244,
ODS_ROW_245,
ODS_ROW_247,
ODS_ROW_248,
ODS_ROW_250,
ODS_ROW_251,
FIRST_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_08,
     false) 
OR COALESCE(p.condition_11,
     false) 
OR COALESCE(p.condition_18,
     false) 
OR COALESCE(p.condition_24,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false)) AS ec_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_223,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_224,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false)) AS ods_row_226,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_227,
(COALESCE(p.condition_08,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_229,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_230,
(COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false)) AS ods_row_232,
(COALESCE(p.condition_11,
     false)) AS ods_row_233,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_235,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false)) AS ods_row_236,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_13,
     false)) AS ods_row_238,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_239,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_241,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_14,
     false)) AS ods_row_242,
(COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_244,
(COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_245,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_22,
     false) 
AND COALESCE(p.condition_23,
     false)) AS ods_row_247,
(COALESCE(p.condition_24,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_248,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_25,
     false) 
AND COALESCE(p.condition_26,
     false)) AS ods_row_250,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_25,
     false)) AS ods_row_251,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_20,
     false))) AS first_tumor_drug_flag,
((COALESCE(p.condition_14,
     false)) 
OR (COALESCE(p.condition_14,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_13,
     false))) AS neoadj_trt_flag,
((COALESCE(p.condition_08,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false))) AS onc_qc_004_flag,
((COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false))) AS onc_qc_005_flag,
((COALESCE(p.condition_15,
     false))) AS onc_qc_008_flag,
((COALESCE(p.condition_16,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_14,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_19,
     false))) AS onc_qc_012_flag,
((COALESCE(p.condition_21,
     false))) AS onc_qc_014_flag,
((COALESCE(p.condition_22,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_23,
     false))) AS onc_qc_016_flag,
((COALESCE(p.condition_25,
     false))) AS onc_qc_017_flag,
((COALESCE(p.condition_26,
     false))) AS onc_qc_018_flag
FROM
tmp.tmp_onc_qctag_inp_ec_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_04_case_flags ON tmp.tmp_onc_qctag_inp_ec_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
EC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
NEOADJ_TRT_FLAG BOOLEAN,
ONC_QC_004_FLAG BOOLEAN,
ONC_QC_005_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
EC_FLAG,
FIRST_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(ec_flag) AS ec_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_tumor_drug_flag) AS first_tumor_drug_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(neoadj_trt_flag) AS neoadj_trt_flag,
BOOL_OR(onc_qc_004_flag) AS onc_qc_004_flag,
BOOL_OR(onc_qc_005_flag) AS onc_qc_005_flag,
BOOL_OR(onc_qc_008_flag) AS onc_qc_008_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag,
BOOL_OR(onc_qc_014_flag) AS onc_qc_014_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag,
BOOL_OR(onc_qc_017_flag) AS onc_qc_017_flag,
BOOL_OR(onc_qc_018_flag) AS onc_qc_018_flag
FROM
tmp.tmp_onc_qctag_inp_ec_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_05_encounter_flags ON tmp.tmp_onc_qctag_inp_ec_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_ec_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_ec_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_ec_06_representative_case ON tmp.tmp_onc_qctag_inp_ec_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_ec_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_08_emr_display ON tmp.tmp_onc_qctag_inp_ec_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_09_order_display ON tmp.tmp_onc_qctag_inp_ec_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_ec_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_10_operation_display ON tmp.tmp_onc_qctag_inp_ec_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_ec_14_pathology_report ON tmp.tmp_onc_qctag_inp_ec_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_ec_15_tnm_values ON tmp.tmp_onc_qctag_inp_ec_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_ec_12_visit_base ON tmp.tmp_onc_qctag_inp_ec_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_ec_main changed
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_ec_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_ec_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_ec_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
EC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
NEOADJ_TRT_FLAG VARCHAR(8),
ONC_QC_004_FLAG VARCHAR(8),
ONC_QC_005_FLAG VARCHAR(8),
ONC_QC_008_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_012_FLAG VARCHAR(8),
ONC_QC_014_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
ONC_QC_017_FLAG VARCHAR(8),
ONC_QC_018_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_ec_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
EC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.ec_flag 
THEN '98175' 
ELSE '98176' 
END AS EC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
CASE 
WHEN f.first_tumor_drug_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.neoadj_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS NEOADJ_TRT_FLAG,
CASE 
WHEN f.onc_qc_004_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_004_FLAG,
CASE 
WHEN f.onc_qc_005_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_005_FLAG,
CASE 
WHEN f.onc_qc_008_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_008_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG,
CASE 
WHEN f.onc_qc_014_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_014_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
CASE 
WHEN f.onc_qc_017_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_017_FLAG,
CASE 
WHEN f.onc_qc_018_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_018_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_onc_qctag_inp_ec_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_ec_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_ec_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_ec_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_ec_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_EC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_EC t
USING
tmp.tmp_onc_qctag_inp_ec_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_EC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
EC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
NEOADJ_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_005_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.EC_FLAG AS EC_FLAG,
     -- 食管癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(食管癌)
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(食管癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(食管癌)
f.NEOADJ_TRT_FLAG AS NEOADJ_TRT_FLAG,
     -- 新辅助治疗标志
f.ONC_QC_004_FLAG AS ONC_QC_004_FLAG,
     -- 首次治疗前完成病理学诊断标志（食管癌）标志
f.ONC_QC_005_FLAG AS ONC_QC_005_FLAG,
     -- Siewert分型完成标志
f.ONC_QC_008_FLAG AS ONC_QC_008_FLAG,
     -- 新辅助治疗后手术前分期评估标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- T3-4N0/T1-4aN+期食管癌标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 根治性手术标志（食管癌）标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- 术中淋巴结清扫≥15枚标志
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG,
     -- 晚期食管/食管胃交界部腺癌标志
f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG,
     -- 首次抗肿瘤药物治疗前HER-2检测完成标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- 放疗标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 精确放疗标志
f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG,
     -- 拟行根治性放疗标志
f.ONC_QC_018_FLAG AS ONC_QC_018_FLAG,
     -- 放疗剂量≥50Gy标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM
tmp.tmp_onc_qctag_inp_ec_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_ec_main;
```

## 子作业 5 (job503050127603656707 - ONC_QCTAG_INP_GC_60)

目标表：PUBLIC.ONC_QCTAG_INP_GC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_GC 肿瘤专业（胃癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_vte.scale_report vte
CROSS 
JOIN
ods_win60.mahp_dmts_main m
WHERE
vte.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
AND m.encounter_id = 
CASE 
WHEN BTRIM(vte.jzlsh) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(vte.jzlsh)::numeric 
END
;
ANALYZE tmp.tmp_onc_qctag_inp_gc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C16%'])
)
;
CREATE INDEX idx_onc_qctag_inp_gc_01_cases ON tmp.tmp_onc_qctag_inp_gc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_gc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 154、155、157、158、160、161、163、164、166、167、169、170、172、173、175、176、178、179、181、182、184、185 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C16%'
)
)
;
-- 条件 02，来源 ODS_SQL 第 154、155、157、158、160、161、172、173 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 154 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 04，来源 ODS_SQL 第 154 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 05，来源 ODS_SQL 第 154 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 06，来源 ODS_SQL 第 157 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%腹部%增强%' and (yzx.CS_NAME like '%CT%' 
OR yzx.CS_NAME like '%MRI%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 07，来源 ODS_SQL 第 157 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%胸部平扫%' and yzx.CS_NAME like '%CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 08，来源 ODS_SQL 第 157 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%盆腔%增强%' and (yzx.CS_NAME like '%CT%' 
OR yzx.CS_NAME like '%MRI%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 09，来源 ODS_SQL 第 160 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 10，来源 ODS_SQL 第 163、164、169、170、172、175、176 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '43.4%'
OR ot.OPERATION_NO LIKE '43.5%'
OR ot.OPERATION_NO LIKE '43.6%'
OR ot.OPERATION_NO LIKE '43.7%'
OR ot.OPERATION_NO LIKE '43.8%'
OR ot.OPERATION_NO LIKE '43.9%'
)
)
)
;
-- 条件 11，来源 ODS_SQL 第 163 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)pT*N*M')
)
)
;
-- 条件 12，来源 ODS_SQL 第 166、167 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select 1
FROM
ods_win60.mahp_dmts_icd_operation a2
WHERE
a2.hospital_soid = m.hospital_soid
AND ( a2.is_del = 0
AND a2.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
a2.OPERATION_NO LIKE '43.41%'
OR a2.OPERATION_NO LIKE '44.5x03%'
OR a2.OPERATION_NO LIKE '44.5x04%'
OR a2.OPERATION_NO LIKE '44.5x05%'
OR a2.OPERATION_NO LIKE '44.5x06%'
OR a2.OPERATION_NO LIKE '44.5x07%'
OR a2.OPERATION_NO LIKE '44.9900x001%'
OR a2.OPERATION_NO LIKE '43.4100%'
OR a2.OPERATION_NO LIKE '44.2200x001%'
OR a2.OPERATION_NO LIKE '44.4100x009%'
OR a2.OPERATION_NO LIKE '44.4200x004%'
)
)
)
;
-- 条件 13，来源 ODS_SQL 第 166 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)切缘阳性|侧切缘阳性|基底切缘阳性|切缘见癌|肿瘤细胞浸润|水平切缘|垂直切缘')
)
)
;
-- 条件 14，来源 ODS_SQL 第 169、170 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)Ⅰ|Ⅱ|Ⅲ')
)
)
;
-- 条件 15，来源 ODS_SQL 第 169 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND SUBSTRING((se.INP_EMR_DATA_ELEMENT_VALUE)::text 
FROM '(?ip)淋巴结.*(\d+).*枚')::numeric>=16
)
)
;
-- 条件 16，来源 ODS_SQL 第 172、173、178、179、184、185 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957295|M1')
)
)
;
-- 条件 17，来源 ODS_SQL 第 175 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inpatient_emr_set es
WHERE
es.hospital_soid = m.hospital_soid
AND ( es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)营养风险筛查表')
)
)
;
-- 条件 18，来源 ODS_SQL 第 178、179 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤(免疫治疗|化疗|靶向治疗)')
)
)
;
-- 条件 19，来源 ODS_SQL 第 178 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND se.INP_EMR_DATA_ELEMENT_NAME='现病史'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)FP|PF|XP|SP|FOLFOX|XELOX|SOX|FOLFIRI|卡培他滨|紫杉醇|卡培他滨|多西他赛|ECF|EOX|ECX|EOF|DCF|FLOT|DOX|DOS|替吉奥|卡培他滨|紫杉醇|多西他赛|曲妥珠单抗|氟尿嘧啶|卡培他滨|顺铂')
)
)
;
-- 条件 20，来源 ODS_SQL 第 181、182 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 21，来源 ODS_SQL 第 181 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
(EXISTS (
select  1
FROM
ods_vte.scale_report vte
WHERE
CASE 
WHEN BTRIM(vte.JZLSH) ~ '^[+-]?[0-9]+([.][0-9]+)?$' 
THEN BTRIM(vte.JZLSH)::numeric 
END  = m.ENCOUNTER_ID
AND vte.SCALE_NAME='非手术患者Padua评分' and vte.IS_DELETED IS FALSE
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_main other_case
WHERE
other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.inpatient_encounter other_visit
WHERE
other_visit.encounter_id = m.encounter_id
AND other_visit.hospital_soid IS DISTINCT 
FROM m.hospital_soid
))
;
-- 条件 22，来源 ODS_SQL 第 184、185 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND se.INP_EMR_DATA_ELEMENT_NAME='操作记录'
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤(免疫治疗|化疗|靶向治疗)')
)
)
;
-- 条件 23，来源 ODS_SQL 第 184 行。
INSERT INTO tmp.tmp_onc_qctag_inp_gc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)分子病理|免疫组化|特殊染色|基因检测')
)
)
;
CREATE INDEX idx_onc_qctag_inp_gc_predicates ON tmp.tmp_onc_qctag_inp_gc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23
FROM
tmp.tmp_onc_qctag_inp_gc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_gc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
GC_FLAG BOOLEAN,
ODS_ROW_154 BOOLEAN,
ODS_ROW_155 BOOLEAN,
ODS_ROW_157 BOOLEAN,
ODS_ROW_158 BOOLEAN,
ODS_ROW_160 BOOLEAN,
ODS_ROW_161 BOOLEAN,
ODS_ROW_163 BOOLEAN,
ODS_ROW_164 BOOLEAN,
ODS_ROW_166 BOOLEAN,
ODS_ROW_167 BOOLEAN,
ODS_ROW_169 BOOLEAN,
ODS_ROW_170 BOOLEAN,
ODS_ROW_172 BOOLEAN,
ODS_ROW_173 BOOLEAN,
ODS_ROW_175 BOOLEAN,
ODS_ROW_176 BOOLEAN,
ODS_ROW_178 BOOLEAN,
ODS_ROW_179 BOOLEAN,
ODS_ROW_181 BOOLEAN,
ODS_ROW_182 BOOLEAN,
ODS_ROW_184 BOOLEAN,
ODS_ROW_185 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
LINE1_PLAN_FLAG BOOLEAN,
ENDO_TRT_FLAG BOOLEAN,
ONC_QC_004_FLAG BOOLEAN,
ONC_QC_006_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
GC_FLAG,
ODS_ROW_154,
ODS_ROW_155,
ODS_ROW_157,
ODS_ROW_158,
ODS_ROW_160,
ODS_ROW_161,
ODS_ROW_163,
ODS_ROW_164,
ODS_ROW_166,
ODS_ROW_167,
ODS_ROW_169,
ODS_ROW_170,
ODS_ROW_172,
ODS_ROW_173,
ODS_ROW_175,
ODS_ROW_176,
ODS_ROW_178,
ODS_ROW_179,
ODS_ROW_181,
ODS_ROW_182,
ODS_ROW_184,
ODS_ROW_185,
FIRST_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
LINE1_PLAN_FLAG,
ENDO_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false)) AS gc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_154,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_155,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_157,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_158,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_160,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_161,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_163,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_164,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false)) AS ods_row_166,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_12,
     false)) AS ods_row_167,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_169,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_170,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_172,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_173,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_175,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_176,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_178,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_179,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_181,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_182,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_22,
     false) 
AND COALESCE(p.condition_23,
     false)) AS ods_row_184,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_185,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_18,
     false))) AS first_tumor_drug_flag,
((COALESCE(p.condition_10,
     false)) 
OR (COALESCE(p.condition_10,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_19,
     false))) AS line1_plan_flag,
((COALESCE(p.condition_12,
     false))) AS endo_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_09,
     false))) AS onc_qc_004_flag,
((COALESCE(p.condition_11,
     false))) AS onc_qc_006_flag,
((COALESCE(p.condition_13,
     false))) AS onc_qc_008_flag,
((COALESCE(p.condition_14,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_15,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_16,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_012_flag,
((COALESCE(p.condition_16,
     false))) AS onc_qc_013_flag,
((COALESCE(p.condition_20,
     false))) AS onc_qc_016_flag,
((COALESCE(p.condition_21,
     false))) AS onc_qc_017_flag,
((COALESCE(p.condition_23,
     false))) AS onc_qc_018_flag
FROM
tmp.tmp_onc_qctag_inp_gc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_04_case_flags ON tmp.tmp_onc_qctag_inp_gc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
GC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
LINE1_PLAN_FLAG BOOLEAN,
ENDO_TRT_FLAG BOOLEAN,
ONC_QC_004_FLAG BOOLEAN,
ONC_QC_006_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
GC_FLAG,
FIRST_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
LINE1_PLAN_FLAG,
ENDO_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(gc_flag) AS gc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_tumor_drug_flag) AS first_tumor_drug_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(line1_plan_flag) AS line1_plan_flag,
BOOL_OR(endo_trt_flag) AS endo_trt_flag,
BOOL_OR(onc_qc_004_flag) AS onc_qc_004_flag,
BOOL_OR(onc_qc_006_flag) AS onc_qc_006_flag,
BOOL_OR(onc_qc_008_flag) AS onc_qc_008_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag,
BOOL_OR(onc_qc_013_flag) AS onc_qc_013_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag,
BOOL_OR(onc_qc_017_flag) AS onc_qc_017_flag,
BOOL_OR(onc_qc_018_flag) AS onc_qc_018_flag
FROM
tmp.tmp_onc_qctag_inp_gc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_gc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_gc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_gc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_gc_06_representative_case ON tmp.tmp_onc_qctag_inp_gc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_gc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_08_emr_display ON tmp.tmp_onc_qctag_inp_gc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_09_order_display ON tmp.tmp_onc_qctag_inp_gc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_gc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_10_operation_display ON tmp.tmp_onc_qctag_inp_gc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_gc_14_pathology_report ON tmp.tmp_onc_qctag_inp_gc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_gc_15_tnm_values ON tmp.tmp_onc_qctag_inp_gc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_gc_12_visit_base ON tmp.tmp_onc_qctag_inp_gc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_gc_main changed
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_gc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_gc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_gc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
GC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
LINE1_PLAN_FLAG VARCHAR(8),
ENDO_TRT_FLAG VARCHAR(8),
ONC_QC_004_FLAG VARCHAR(8),
ONC_QC_006_FLAG VARCHAR(8),
ONC_QC_008_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_012_FLAG VARCHAR(8),
ONC_QC_013_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
ONC_QC_017_FLAG VARCHAR(8),
ONC_QC_018_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_gc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
GC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
LINE1_PLAN_FLAG,
ENDO_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.gc_flag 
THEN '98175' 
ELSE '98176' 
END AS GC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
CASE 
WHEN f.first_tumor_drug_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.line1_plan_flag 
THEN '98175' 
ELSE '98176' 
END AS LINE1_PLAN_FLAG,
CASE 
WHEN f.endo_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS ENDO_TRT_FLAG,
CASE 
WHEN f.onc_qc_004_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_004_FLAG,
CASE 
WHEN f.onc_qc_006_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_006_FLAG,
CASE 
WHEN f.onc_qc_008_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_008_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG,
CASE 
WHEN f.onc_qc_013_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_013_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
CASE 
WHEN f.onc_qc_017_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_017_FLAG,
CASE 
WHEN f.onc_qc_018_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_018_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_onc_qctag_inp_gc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_gc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_gc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_gc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_gc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_GC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_GC t
USING
tmp.tmp_onc_qctag_inp_gc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_GC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
GC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
LINE1_PLAN_FLAG,
ENDO_TRT_FLAG,
ONC_QC_004_FLAG,
ONC_QC_006_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_018_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.GC_FLAG AS GC_FLAG,
     -- 胃癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(胃癌)
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(胃癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(胃癌)
f.LINE1_PLAN_FLAG AS LINE1_PLAN_FLAG,
     -- 一线推荐方案标志(胃癌)
f.ENDO_TRT_FLAG AS ENDO_TRT_FLAG,
     -- 内镜治疗标志
f.ONC_QC_004_FLAG AS ONC_QC_004_FLAG,
     -- 首次治疗前完成病理学诊断标志
f.ONC_QC_006_FLAG AS ONC_QC_006_FLAG,
     -- 术后完成病理TNM分期标志
f.ONC_QC_008_FLAG AS ONC_QC_008_FLAG,
     -- 术后切缘阳性标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- I-III期胃癌标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 术中淋巴结清扫≥16枚标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- 转移性胃癌标志
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG,
     -- 术前营养风险筛查评估完成标志
f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG,
     -- 晚期转移性胃癌标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 非手术治疗标志（胃癌）标志
f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG,
     -- 非手术治疗后疗效评价标志
f.ONC_QC_018_FLAG AS ONC_QC_018_FLAG,
     -- 首次抗肿瘤药物治疗前病理生物标志物诊断完成标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM
tmp.tmp_onc_qctag_inp_gc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_gc_main;
```

## 子作业 6 (job503050512003229699 - ONC_QCTAG_INP_HCC_60)

目标表：PUBLIC.ONC_QCTAG_INP_HCC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_HCC 肿瘤专业（肝癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
;
ANALYZE tmp.tmp_onc_qctag_inp_hcc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C22%'])
)
;
CREATE INDEX idx_onc_qctag_inp_hcc_01_cases ON tmp.tmp_onc_qctag_inp_hcc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_hcc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 82、83、85、86 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C22.0%'
)
)
;
-- 条件 02，来源 ODS_SQL 第 82、83、85、86、88、89、91、92、109、110 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 82 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)中国肝癌分期|CNLC|A期')
)
)
;
-- 条件 04，来源 ODS_SQL 第 85、91 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_ris_report a5
INNER JOIN
public.medtech_ris_report_result a5r
ON a5r.medtech_rpt_id = a5.medtech_rpt_id 
AND a5r.hospital_soid = a5.hospital_soid
WHERE
a5.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( a5.medtech_rpt_status = '436610'
and a5.is_del = 0
and ((a5r.exam_position like '%上腹部增强%' and concat_ws(' ',
     a5.medtech_rpt_title,
     a5.medtech_rpt_desc) like '%MRI%')
OR (a5r.exam_position like '%上腹部增强%' and concat_ws(' ',
     a5.medtech_rpt_title,
     a5.medtech_rpt_desc) like '%CT%')
OR (a5r.exam_position like '%腹部%' and concat_ws(' ',
     a5.medtech_rpt_title,
     a5.medtech_rpt_desc) like '%彩超%')
OR (a5r.exam_position like '%胸部%' and concat_ws(' ',
     a5.medtech_rpt_title,
     a5.medtech_rpt_desc) like '%CT%')
)
)
)
;
-- 条件 05，来源 ODS_SQL 第 88、89、91、92、94、95、97、98、100、101 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C22.1%'
)
)
;
-- 条件 06，来源 ODS_SQL 第 88 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 07，来源 ODS_SQL 第 88 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 08，来源 ODS_SQL 第 88 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 09，来源 ODS_SQL 第 94、95 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 10，来源 ODS_SQL 第 94 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 11，来源 ODS_SQL 第 97、98、103、104、106、107 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( ot.OPERATION_NO LIKE '50.22%' 
OR ot.OPERATION_NO LIKE '50.3%' 
OR ot.OPERATION_NO LIKE '50.4%' )
)
)
;
-- 条件 12，来源 ODS_SQL 第 97 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)pT*N*M')
)
)
;
-- 条件 13，来源 ODS_SQL 第 100、101 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_icd_operation a5
WHERE
a5.hospital_soid = m.hospital_soid
AND ( a5.is_del = 0
AND a5.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ( a5.OPERATION_NO LIKE '50.22%' or a5.OPERATION_NO LIKE '50.3%'
or a5.OPERATION_NO LIKE '50.4%')
)
)
;
-- 条件 14，来源 ODS_SQL 第 100 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)手术记录')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)淋巴结.*清扫')
)
)
;
-- 条件 15，来源 ODS_SQL 第 103、104、106、107、109、110、112、113、115、116 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C22%'
)
)
;
-- 条件 16，来源 ODS_SQL 第 103 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '50.2203%'
OR ot.OPERATION_NO LIKE '50.2205%'
OR ot.OPERATION_NO LIKE '50.3x05%'
OR ot.OPERATION_NO LIKE '50.3x06%'
OR ot.OPERATION_NO LIKE '50.2206%'
OR ot.OPERATION_NO LIKE '50.3x07%'
OR ot.OPERATION_NO LIKE '50.25%'
OR ot.OPERATION_NO LIKE '54.2101%'
)
)
)
;
-- 条件 17，来源 ODS_SQL 第 106 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_main a3
INNER JOIN
ods_win60.mahp_dmts_icd_operation a4
ON a4.hospital_soid = a3.hospital_soid 
AND a3.MAHP_DMTS_ID = a4.MAHP_DMTS_ID
WHERE
a3.hospital_soid = m.hospital_soid
AND ( a3.is_del = 0 
AND a4.is_del = 0
AND a3.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND a3.DISCHARGE_TYPE_NO ='5' and (a3.DISCHARGED_DATE)::date - (a4.OPERATION_START_AT)::date between 0 and 12
)
)
;
-- 条件 18，来源 ODS_SQL 第 109、110 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM ods_win60.inp_emr_section_data_element se
JOIN ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = se.inp_emr_set_id
AND es.hospital_soid = se.hospital_soid
WHERE se.hospital_soid = m.hospital_soid
AND es.encounter_id = m.encounter_id
AND se.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND (
BTRIM(se.inp_emr_data_element_value) ~* '^(CNLC([[:space:]]*分期)?|中国肝癌分期([[:space:]]*[(（]CNLC[)）])?)[[:space:]:：=/-]*(IIb|IIIa|Ⅱb|Ⅲa|2B|3A)[[:space:]]*期?$'
OR (se.inp_emr_data_element_name ~* 'CNLC|中国肝癌分期'
AND BTRIM(se.inp_emr_data_element_value) ~* '^(IIb|IIIa|Ⅱb|Ⅲa|2B|3A)[[:space:]]*期?$')
)
)
;
-- 条件 19，来源 ODS_SQL 第 109 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)其他|介入')
)
)
;
-- 条件 20，来源 ODS_SQL 第 109 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ot.OPERATION_NO LIKE '39.7901%'
)
)
;
-- 条件 21，来源 ODS_SQL 第 112、113 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)肿瘤临床分期代码|其他')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?ip)2A|2B|3A|3B|4|Ⅱ|64136|Ⅲ|64137|Ⅳ|64138')
)
)
;
-- 条件 22，来源 ODS_SQL 第 112 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM ods_win60.inp_emr_section_data_element se
JOIN ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = se.inp_emr_set_id
AND es.hospital_soid = se.hospital_soid
WHERE se.hospital_soid = m.hospital_soid
AND es.encounter_id = m.encounter_id
AND se.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND se.inp_emr_data_element_name = '治疗方案'
GROUP BY es.encounter_id,
     es.hospital_soid
HAVING MAX(
CASE 
WHEN se.inp_emr_data_element_value ~* '手术' 
THEN 1 
ELSE 0 
END)
+ MAX(
CASE 
WHEN se.inp_emr_data_element_value ~* '消融' 
THEN 1 
ELSE 0 
END)
+ MAX(
CASE 
WHEN se.inp_emr_data_element_value ~* '无水(酒精|乙醇)(瘤内)?注射' 
THEN 1 
ELSE 0 
END)
+ MAX(
CASE 
WHEN se.inp_emr_data_element_value ~* '介入|TACE|化疗栓塞' 
THEN 1 
ELSE 0 
END)
+ MAX(
CASE 
WHEN se.inp_emr_data_element_value ~* '放疗|放射治疗' 
THEN 1 
ELSE 0 
END)
+ MAX(
CASE 
WHEN REGEXP_REPLACE(se.inp_emr_data_element_value,
     '介入[[:space:]]*化疗|化疗栓塞',
     '',
     'g') ~* '化疗|化学治疗' 
THEN 1 
ELSE 0 
END)
+ MAX(
CASE 
WHEN se.inp_emr_data_element_value ~* '靶向' 
THEN 1 
ELSE 0 
END)
+ MAX(
CASE 
WHEN se.inp_emr_data_element_value ~* '免疫' 
THEN 1 
ELSE 0 
END) >= 2
)
;
-- 条件 23，来源 ODS_SQL 第 115、116 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射')
)
)
;
-- 条件 24，来源 ODS_SQL 第 115 行。
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
24
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)CRT|IMRT|SBRT|VMAT|IGRT|TOMO|质子远距离|重离子|中子远距离放疗|X刀|多源光子|伽马刀|立体定向γ|粒子放射外科|钴-60|他立体定向放射外科')
)
)
;
CREATE INDEX idx_onc_qctag_inp_hcc_predicates ON tmp.tmp_onc_qctag_inp_hcc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN,
CONDITION_24 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23,
CONDITION_24
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23,
BOOL_OR(condition_id = 24) AS condition_24
FROM
tmp.tmp_onc_qctag_inp_hcc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_hcc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
HCC_FLAG BOOLEAN,
ODS_ROW_082 BOOLEAN,
ODS_ROW_083 BOOLEAN,
ODS_ROW_085 BOOLEAN,
ODS_ROW_086 BOOLEAN,
ODS_ROW_088 BOOLEAN,
ODS_ROW_089 BOOLEAN,
ODS_ROW_091 BOOLEAN,
ODS_ROW_092 BOOLEAN,
ODS_ROW_094 BOOLEAN,
ODS_ROW_095 BOOLEAN,
ODS_ROW_097 BOOLEAN,
ODS_ROW_098 BOOLEAN,
ODS_ROW_100 BOOLEAN,
ODS_ROW_101 BOOLEAN,
ODS_ROW_103 BOOLEAN,
ODS_ROW_104 BOOLEAN,
ODS_ROW_106 BOOLEAN,
ODS_ROW_107 BOOLEAN,
ODS_ROW_109 BOOLEAN,
ODS_ROW_110 BOOLEAN,
ODS_ROW_112 BOOLEAN,
ODS_ROW_113 BOOLEAN,
ODS_ROW_115 BOOLEAN,
ODS_ROW_116 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
ONC_QC_002_FLAG BOOLEAN,
ONC_QC_003_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
COMP_TRT_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
MINI_OPER_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
HCC_FLAG,
ODS_ROW_082,
ODS_ROW_083,
ODS_ROW_085,
ODS_ROW_086,
ODS_ROW_088,
ODS_ROW_089,
ODS_ROW_091,
ODS_ROW_092,
ODS_ROW_094,
ODS_ROW_095,
ODS_ROW_097,
ODS_ROW_098,
ODS_ROW_100,
ODS_ROW_101,
ODS_ROW_103,
ODS_ROW_104,
ODS_ROW_106,
ODS_ROW_107,
ODS_ROW_109,
ODS_ROW_110,
ODS_ROW_112,
ODS_ROW_113,
ODS_ROW_115,
ODS_ROW_116,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
COMP_TRT_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
MINI_OPER_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_05,
     false) 
OR COALESCE(p.condition_15,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_15,
     false)) AS hcc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false)) AS ods_row_082,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_083,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_04,
     false)) AS ods_row_085,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_086,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_088,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_089,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_04,
     false)) AS ods_row_091,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_092,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_094,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_095,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false)) AS ods_row_097,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_098,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false)) AS ods_row_100,
(COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_13,
     false)) AS ods_row_101,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_103,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_104,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_106,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_107,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_19,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_109,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_110,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_112,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_113,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_23,
     false) 
AND COALESCE(p.condition_24,
     false)) AS ods_row_115,
(COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_23,
     false)) AS ods_row_116,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_09,
     false))) AS first_nonsurg_trt_flag,
((COALESCE(p.condition_11,
     false)) 
OR (COALESCE(p.condition_11,
     false)) 
OR (COALESCE(p.condition_13,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false))) AS pre_nonsurg_path_dx_flag,
((COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_04,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false))) AS onc_qc_002_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_04,
     false))) AS onc_qc_003_flag,
((COALESCE(p.condition_12,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_14,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_18,
     false))) AS onc_qc_012_flag,
((COALESCE(p.condition_19,
     false) 
AND COALESCE(p.condition_20,
     false))) AS onc_qc_013_flag,
((COALESCE(p.condition_21,
     false))) AS onc_qc_014_flag,
((COALESCE(p.condition_22,
     false))) AS comp_trt_flag,
((COALESCE(p.condition_23,
     false))) AS onc_qc_016_flag,
((COALESCE(p.condition_24,
     false))) AS onc_qc_017_flag,
((COALESCE(p.condition_16,
     false))) AS mini_oper_flag
FROM
tmp.tmp_onc_qctag_inp_hcc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_04_case_flags ON tmp.tmp_onc_qctag_inp_hcc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
HCC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
ONC_QC_002_FLAG BOOLEAN,
ONC_QC_003_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
COMP_TRT_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
MINI_OPER_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
HCC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
COMP_TRT_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
MINI_OPER_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(hcc_flag) AS hcc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_nonsurg_trt_flag) AS first_nonsurg_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_nonsurg_path_dx_flag) AS pre_nonsurg_path_dx_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(onc_qc_002_flag) AS onc_qc_002_flag,
BOOL_OR(onc_qc_003_flag) AS onc_qc_003_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag,
BOOL_OR(onc_qc_013_flag) AS onc_qc_013_flag,
BOOL_OR(onc_qc_014_flag) AS onc_qc_014_flag,
BOOL_OR(comp_trt_flag) AS comp_trt_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag,
BOOL_OR(onc_qc_017_flag) AS onc_qc_017_flag,
BOOL_OR(mini_oper_flag) AS mini_oper_flag
FROM
tmp.tmp_onc_qctag_inp_hcc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_hcc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_hcc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_hcc_06_representative_case ON tmp.tmp_onc_qctag_inp_hcc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_hcc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_08_emr_display ON tmp.tmp_onc_qctag_inp_hcc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_09_order_display ON tmp.tmp_onc_qctag_inp_hcc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_hcc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_10_operation_display ON tmp.tmp_onc_qctag_inp_hcc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_hcc_14_pathology_report ON tmp.tmp_onc_qctag_inp_hcc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_hcc_15_tnm_values ON tmp.tmp_onc_qctag_inp_hcc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_hcc_12_visit_base ON tmp.tmp_onc_qctag_inp_hcc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_hcc_main changed
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_hcc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_hcc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_hcc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
HCC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_NONSURG_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
PRE_NONSURG_PATH_DX_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
ONC_QC_002_FLAG VARCHAR(8),
ONC_QC_003_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_012_FLAG VARCHAR(8),
ONC_QC_013_FLAG VARCHAR(8),
ONC_QC_014_FLAG VARCHAR(8),
COMP_TRT_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
ONC_QC_017_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
MINI_OPER_FLAG CHARACTER VARYING(8),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_hcc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
HCC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
COMP_TRT_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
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
MINI_OPER_FLAG
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.hcc_flag 
THEN '98175' 
ELSE '98176' 
END AS HCC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
CASE 
WHEN f.first_nonsurg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_NONSURG_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
previous.first_tumor_drug_flag AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_nonsurg_path_dx_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_NONSURG_PATH_DX_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.onc_qc_002_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_002_FLAG,
CASE 
WHEN f.onc_qc_003_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_003_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG,
CASE 
WHEN f.onc_qc_013_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_013_FLAG,
CASE 
WHEN f.onc_qc_014_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_014_FLAG,
CASE 
WHEN f.comp_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS COMP_TRT_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
CASE 
WHEN f.onc_qc_017_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_017_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
CASE 
WHEN f.mini_oper_flag 
THEN '98175' 
ELSE '98176' 
END AS MINI_OPER_FLAG
FROM
tmp.tmp_onc_qctag_inp_hcc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_hcc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_hcc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_hcc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_HCC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_HCC t
USING
tmp.tmp_onc_qctag_inp_hcc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_HCC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
HCC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
COMP_TRT_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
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
MINI_OPER_FLAG
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.HCC_FLAG AS HCC_FLAG,
     -- 肝癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_NONSURG_TRT_FLAG AS FIRST_NONSURG_TRT_FLAG,
     -- 首次非手术治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(肝癌)
f.PRE_NONSURG_PATH_DX_FLAG AS PRE_NONSURG_PATH_DX_FLAG,
     -- 首次非手术治疗前完成病理学诊断标志
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(肝癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(肝癌)
f.ONC_QC_002_FLAG AS ONC_QC_002_FLAG,
     -- 首次治疗前完成中国肝癌分期标志
f.ONC_QC_003_FLAG AS ONC_QC_003_FLAG,
     -- 首次治疗前中国肝癌分期检查策略符合标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- 术后完成病理TNM分期标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 术中淋巴结清扫标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- 围手术期死亡标志
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG,
     -- 中国肝癌分期IIb或IIIa期标志
f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG,
     -- TACE治疗标志
f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG,
     -- 中晚期肝癌标志
f.COMP_TRT_FLAG AS COMP_TRT_FLAG,
     -- 综合治疗标志(肝癌)
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 放疗标志
f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG,
     -- 精确放疗标志(肝癌)标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.MINI_OPER_FLAG AS MINI_OPER_FLAG -- 微创手术标志
FROM
tmp.tmp_onc_qctag_inp_hcc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_hcc_main;
```

## 子作业 7 (job503053022411614210 - ONC_QCTAG_INP_LC_60)

目标表：PUBLIC.ONC_QCTAG_INP_LC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_LC 肿瘤专业（肺癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_vte.scale_report vte
CROSS 
JOIN
ods_win60.mahp_dmts_main m
WHERE
vte.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
AND m.encounter_id = 
CASE 
WHEN BTRIM(vte.jzlsh) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(vte.jzlsh)::numeric 
END
;
ANALYZE tmp.tmp_onc_qctag_inp_lc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C34%'])
)
;
CREATE INDEX idx_onc_qctag_inp_lc_01_cases ON tmp.tmp_onc_qctag_inp_lc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_lc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 43、44、46、47、49、50、52、53、55、56、58、59、61、62、64、65、67、68、70、71、73、74、76、77、79、80 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C34%'
)
)
;
-- 条件 02，来源 ODS_SQL 第 43、44、46、47、61、62 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 43 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 04，来源 ODS_SQL 第 43 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 05，来源 ODS_SQL 第 43 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 06，来源 ODS_SQL 第 46 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
(
(
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%胸部%' and yzx.CS_NAME like '%CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%颈部%' and (yzx.CS_NAME like '%CT%' 
OR yzx.CS_NAME like '%超声%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%骨扫描%' 
OR yzx.CS_NAME like '%骨扫描%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%腹部%' and (yzx.CS_NAME like '%CT%' 
OR yzx.CS_NAME like '%超声%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%脑部%' and (yzx.CS_NAME like '%CT%' 
OR yzx.CS_NAME like '%MRI%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
)
OR
(
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%PET/CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%脑部%' and yzx.CS_NAME like '%MRI%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
)
)
;
-- 条件 07，来源 ODS_SQL 第 49、50 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 08，来源 ODS_SQL 第 49 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 09，来源 ODS_SQL 第 52、53、55、56、58、59、76、77、79、80 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '32.2001%'
OR ot.OPERATION_NO LIKE '32.2904%'
OR ot.OPERATION_NO LIKE '32.3001%'
OR ot.OPERATION_NO LIKE '32.3902%'
OR ot.OPERATION_NO LIKE '32.4100%'
OR ot.OPERATION_NO LIKE '32.4902%'
OR ot.OPERATION_NO LIKE '32.4903%'
OR ot.OPERATION_NO LIKE '32.5000%'
OR ot.OPERATION_NO LIKE '32.5901%'
))
)
;
-- 条件 10，来源 ODS_SQL 第 52 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)pT*N*M')
)
)
;
-- 条件 11，来源 ODS_SQL 第 55 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)手术记录')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)淋巴结.*清扫')
)
)
;
-- 条件 12，来源 ODS_SQL 第 58 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)纵隔.*(组|站).*(组|站).*(组|站)')
)
)
;
-- 条件 13，来源 ODS_SQL 第 61、62 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤临床分期代码'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)64137|Ⅲ期')
)
)
;
-- 条件 14，来源 ODS_SQL 第 61 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)手术|放射')
)
)
;
-- 条件 15，来源 ODS_SQL 第 61 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND se.INP_EMR_DATA_ELEMENT_NAME='操作记录'
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤(免疫治疗|化疗|靶向治疗)')
)
)
;
-- 条件 16，来源 ODS_SQL 第 64、65 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射治疗')
)
)
;
-- 条件 17，来源 ODS_SQL 第 64 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)IMRT|IGRT|DGRT|TOMO|3DCRT|SRT|SBRT|IORT|VMAT|质子放疗|重离子放疗')
)
)
;
-- 条件 18，来源 ODS_SQL 第 67、68 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤临床分期代码'
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)64138|Ⅳ期')
)
)
;
-- 条件 19，来源 ODS_SQL 第 67、68 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤(免疫治疗|化疗|靶向治疗)')
)
)
;
-- 条件 20，来源 ODS_SQL 第 67 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND se.INP_EMR_DATA_ELEMENT_NAME='现病史'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)奥希替尼|埃克替尼|阿美替尼|克唑替尼|塞瑞替尼|培美曲塞|紫杉醇|卡铂|顺铂|帕博利珠单抗|信迪利单抗|替雷利珠单抗|卡瑞利珠单抗')
)
)
;
-- 条件 21，来源 ODS_SQL 第 70、71 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND se.INP_EMR_DATA_ELEMENT_NAME='手术及操作名称'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)399184563|分子靶向治疗')
)
)
;
-- 条件 22，来源 ODS_SQL 第 70 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND( ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)EGFR.*突变')
OR ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)(ALK|ROS1|RET).*融合')
OR ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)MET.*突变')
) )
)
;
-- 条件 23，来源 ODS_SQL 第 73、74 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 24，来源 ODS_SQL 第 73 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
24
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
(EXISTS (
select  1
FROM
ods_vte.scale_report vte
WHERE
CASE 
WHEN BTRIM(vte.JZLSH) ~ '^[+-]?[0-9]+([.][0-9]+)?$' 
THEN BTRIM(vte.JZLSH)::numeric 
END  = m.ENCOUNTER_ID
AND vte.SCALE_NAME='非手术患者Padua评分' and vte.IS_DELETED IS FALSE
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_main other_case
WHERE
other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.inpatient_encounter other_visit
WHERE
other_visit.encounter_id = m.encounter_id
AND other_visit.hospital_soid IS DISTINCT 
FROM m.hospital_soid
))
;
-- 条件 25，来源 ODS_SQL 第 76 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
25
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND se.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告|手术记录')
AND (
se.INP_EMR_DATA_ELEMENT_VALUE LIKE '%R0%'
OR se.INP_EMR_DATA_ELEMENT_VALUE LIKE '%切缘阴性%'
OR se.INP_EMR_DATA_ELEMENT_VALUE LIKE '%切缘未见癌%'
OR se.INP_EMR_DATA_ELEMENT_VALUE LIKE '%未见肿瘤残留%'
)
AND se.INP_EMR_DATA_ELEMENT_VALUE NOT LIKE '%R1%'
AND se.INP_EMR_DATA_ELEMENT_VALUE NOT LIKE '%R2%'
)
)
;
-- 条件 26，来源 ODS_SQL 第 79 行。
INSERT INTO tmp.tmp_onc_qctag_inp_lc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
26
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_main a3
WHERE
a3.hospital_soid = m.hospital_soid
AND ( a3.is_del = 0
AND a3.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND a3.DISCHARGE_TYPE_NO ='5'
)
)
;
CREATE INDEX idx_onc_qctag_inp_lc_predicates ON tmp.tmp_onc_qctag_inp_lc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN,
CONDITION_24 BOOLEAN,
CONDITION_25 BOOLEAN,
CONDITION_26 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23,
CONDITION_24,
CONDITION_25,
CONDITION_26
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23,
BOOL_OR(condition_id = 24) AS condition_24,
BOOL_OR(condition_id = 25) AS condition_25,
BOOL_OR(condition_id = 26) AS condition_26
FROM
tmp.tmp_onc_qctag_inp_lc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_lc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
LC_FLAG BOOLEAN,
ODS_ROW_043 BOOLEAN,
ODS_ROW_044 BOOLEAN,
ODS_ROW_046 BOOLEAN,
ODS_ROW_047 BOOLEAN,
ODS_ROW_049 BOOLEAN,
ODS_ROW_050 BOOLEAN,
ODS_ROW_052 BOOLEAN,
ODS_ROW_053 BOOLEAN,
ODS_ROW_055 BOOLEAN,
ODS_ROW_056 BOOLEAN,
ODS_ROW_058 BOOLEAN,
ODS_ROW_059 BOOLEAN,
ODS_ROW_061 BOOLEAN,
ODS_ROW_062 BOOLEAN,
ODS_ROW_064 BOOLEAN,
ODS_ROW_065 BOOLEAN,
ODS_ROW_067 BOOLEAN,
ODS_ROW_068 BOOLEAN,
ODS_ROW_070 BOOLEAN,
ODS_ROW_071 BOOLEAN,
ODS_ROW_073 BOOLEAN,
ODS_ROW_074 BOOLEAN,
ODS_ROW_076 BOOLEAN,
ODS_ROW_077 BOOLEAN,
ODS_ROW_079 BOOLEAN,
ODS_ROW_080 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
LINE1_PLAN_FLAG BOOLEAN,
INIT_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
COMP_TRT_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN,
ONC_QC_021_FLAG BOOLEAN,
R0_RESECTION_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
LC_FLAG,
ODS_ROW_043,
ODS_ROW_044,
ODS_ROW_046,
ODS_ROW_047,
ODS_ROW_049,
ODS_ROW_050,
ODS_ROW_052,
ODS_ROW_053,
ODS_ROW_055,
ODS_ROW_056,
ODS_ROW_058,
ODS_ROW_059,
ODS_ROW_061,
ODS_ROW_062,
ODS_ROW_064,
ODS_ROW_065,
ODS_ROW_067,
ODS_ROW_068,
ODS_ROW_070,
ODS_ROW_071,
ODS_ROW_073,
ODS_ROW_074,
ODS_ROW_076,
ODS_ROW_077,
ODS_ROW_079,
ODS_ROW_080,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
LINE1_PLAN_FLAG,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
COMP_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
R0_RESECTION_FLAG,
ONC_QC_012_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false)) AS lc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_043,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_044,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false)) AS ods_row_046,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_047,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_049,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_07,
     false)) AS ods_row_050,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_052,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_053,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_055,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_056,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_12,
     false)) AS ods_row_058,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_059,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_061,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_062,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_064,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_065,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_067,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_068,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_070,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_071,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_23,
     false) 
AND COALESCE(p.condition_24,
     false)) AS ods_row_073,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_23,
     false)) AS ods_row_074,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_25,
     false)) AS ods_row_076,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_077,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_26,
     false)) AS ods_row_079,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_080,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_07,
     false))) AS first_nonsurg_trt_flag,
((COALESCE(p.condition_19,
     false))) AS first_tumor_drug_flag,
((COALESCE(p.condition_20,
     false))) AS line1_plan_flag,
((COALESCE(p.condition_02,
     false))) AS init_trt_flag,
((COALESCE(p.condition_09,
     false)) 
OR (COALESCE(p.condition_09,
     false)) 
OR (COALESCE(p.condition_09,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false))) AS comp_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false))) AS pre_nonsurg_path_dx_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_10,
     false))) AS onc_qc_007_flag,
((COALESCE(p.condition_11,
     false))) AS onc_qc_008_flag,
((COALESCE(p.condition_12,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_13,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_16,
     false))) AS onc_qc_013_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_014_flag,
((COALESCE(p.condition_18,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_21,
     false))) AS onc_qc_018_flag,
((COALESCE(p.condition_22,
     false))) AS onc_qc_019_flag,
((COALESCE(p.condition_23,
     false))) AS onc_qc_020_flag,
((COALESCE(p.condition_24,
     false))) AS onc_qc_021_flag,
((COALESCE(p.condition_25,
     false))) AS r0_resection_flag,
((COALESCE(p.condition_26,
     false))) AS onc_qc_012_flag
FROM
tmp.tmp_onc_qctag_inp_lc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_04_case_flags ON tmp.tmp_onc_qctag_inp_lc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
LC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
LINE1_PLAN_FLAG BOOLEAN,
INIT_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
COMP_TRT_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_018_FLAG BOOLEAN,
ONC_QC_019_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN,
ONC_QC_021_FLAG BOOLEAN,
R0_RESECTION_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
LC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
LINE1_PLAN_FLAG,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
COMP_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
R0_RESECTION_FLAG,
ONC_QC_012_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(lc_flag) AS lc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_nonsurg_trt_flag) AS first_nonsurg_trt_flag,
BOOL_OR(first_tumor_drug_flag) AS first_tumor_drug_flag,
BOOL_OR(line1_plan_flag) AS line1_plan_flag,
BOOL_OR(init_trt_flag) AS init_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(comp_trt_flag) AS comp_trt_flag,
BOOL_OR(pre_nonsurg_path_dx_flag) AS pre_nonsurg_path_dx_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(onc_qc_007_flag) AS onc_qc_007_flag,
BOOL_OR(onc_qc_008_flag) AS onc_qc_008_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_013_flag) AS onc_qc_013_flag,
BOOL_OR(onc_qc_014_flag) AS onc_qc_014_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_018_flag) AS onc_qc_018_flag,
BOOL_OR(onc_qc_019_flag) AS onc_qc_019_flag,
BOOL_OR(onc_qc_020_flag) AS onc_qc_020_flag,
BOOL_OR(onc_qc_021_flag) AS onc_qc_021_flag,
BOOL_OR(r0_resection_flag) AS r0_resection_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag
FROM
tmp.tmp_onc_qctag_inp_lc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_lc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_lc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_lc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_lc_06_representative_case ON tmp.tmp_onc_qctag_inp_lc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_lc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_08_emr_display ON tmp.tmp_onc_qctag_inp_lc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_09_order_display ON tmp.tmp_onc_qctag_inp_lc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_lc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_10_operation_display ON tmp.tmp_onc_qctag_inp_lc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_lc_14_pathology_report ON tmp.tmp_onc_qctag_inp_lc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_lc_15_tnm_values ON tmp.tmp_onc_qctag_inp_lc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_lc_12_visit_base ON tmp.tmp_onc_qctag_inp_lc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_lc_main changed
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_lc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_lc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_lc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
LC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_NONSURG_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
LINE1_PLAN_FLAG VARCHAR(8),
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
INIT_TRT_FLAG VARCHAR(8),
SURG_TRT_FLAG VARCHAR(8),
COMP_TRT_FLAG VARCHAR(8),
PRE_NONSURG_PATH_DX_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
ONC_QC_007_FLAG VARCHAR(8),
ONC_QC_008_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_013_FLAG VARCHAR(8),
ONC_QC_014_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_018_FLAG VARCHAR(8),
ONC_QC_019_FLAG VARCHAR(8),
ONC_QC_020_FLAG VARCHAR(8),
ONC_QC_021_FLAG VARCHAR(8),
R0_RESECTION_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
ONC_QC_012_FLAG CHARACTER VARYING(8),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_lc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
LC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
LINE1_PLAN_FLAG,
ONC_SURG_AT,
PATH_REPORT_AT,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
COMP_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
R0_RESECTION_FLAG,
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
ONC_QC_012_FLAG
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.lc_flag 
THEN '98175' 
ELSE '98176' 
END AS LC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
CASE 
WHEN f.first_nonsurg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_NONSURG_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
CASE 
WHEN f.first_tumor_drug_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
CASE 
WHEN f.line1_plan_flag 
THEN '98175' 
ELSE '98176' 
END AS LINE1_PLAN_FLAG,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.init_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS INIT_TRT_FLAG,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.comp_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS COMP_TRT_FLAG,
CASE 
WHEN f.pre_nonsurg_path_dx_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_NONSURG_PATH_DX_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.onc_qc_007_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_007_FLAG,
CASE 
WHEN f.onc_qc_008_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_008_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_013_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_013_FLAG,
CASE 
WHEN f.onc_qc_014_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_014_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_018_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_018_FLAG,
CASE 
WHEN f.onc_qc_019_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_019_FLAG,
CASE 
WHEN f.onc_qc_020_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_020_FLAG,
CASE 
WHEN f.onc_qc_021_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_021_FLAG,
CASE 
WHEN f.r0_resection_flag 
THEN '98175' 
ELSE '98176' 
END AS R0_RESECTION_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG
FROM
tmp.tmp_onc_qctag_inp_lc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_lc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_lc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_lc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_lc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_LC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_LC t
USING
tmp.tmp_onc_qctag_inp_lc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_LC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
LC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
LINE1_PLAN_FLAG,
ONC_SURG_AT,
PATH_REPORT_AT,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
COMP_TRT_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_018_FLAG,
ONC_QC_019_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
R0_RESECTION_FLAG,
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
ONC_QC_012_FLAG
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.LC_FLAG AS LC_FLAG,
     -- 肺癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_NONSURG_TRT_FLAG AS FIRST_NONSURG_TRT_FLAG,
     -- 首次非手术治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.LINE1_PLAN_FLAG AS LINE1_PLAN_FLAG,
     -- 一线推荐方案标志(肺癌)
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.INIT_TRT_FLAG AS INIT_TRT_FLAG,
     -- 初始治疗标志
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(肺癌)
f.COMP_TRT_FLAG AS COMP_TRT_FLAG,
     -- 综合治疗标志(肺癌)
f.PRE_NONSURG_PATH_DX_FLAG AS PRE_NONSURG_PATH_DX_FLAG,
     -- 首次非手术治疗前完成病理学诊断标志
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(肺癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(肺癌)
f.ONC_QC_007_FLAG AS ONC_QC_007_FLAG,
     -- 术后完成病理TNM分期标志
f.ONC_QC_008_FLAG AS ONC_QC_008_FLAG,
     -- 术中淋巴结清扫标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- 术中纵隔淋巴结清扫≥3站标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- III期肺癌标志
f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG,
     -- 放疗标志
f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG,
     -- 精确放疗标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- Ⅳ期肺癌标志
f.ONC_QC_018_FLAG AS ONC_QC_018_FLAG,
     -- 分子靶向治疗标志
f.ONC_QC_019_FLAG AS ONC_QC_019_FLAG,
     -- 基因检测驱动基因突变阳性标志
f.ONC_QC_020_FLAG AS ONC_QC_020_FLAG,
     -- 非手术治疗标志
f.ONC_QC_021_FLAG AS ONC_QC_021_FLAG,
     -- 非手术治疗后疗效评价标志
f.R0_RESECTION_FLAG AS R0_RESECTION_FLAG,
     -- 肿瘤完整切除R0标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG -- 术后院内死亡标志
FROM
tmp.tmp_onc_qctag_inp_lc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_lc_main;
```

## 子作业 8 (job503053265077266435 - ONC_QCTAG_INP_PC_60)

目标表：PUBLIC.ONC_QCTAG_INP_PC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_PC 肿瘤专业（前列腺癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_vte.scale_report vte
CROSS 
JOIN
ods_win60.mahp_dmts_main m
WHERE
vte.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
AND m.encounter_id = 
CASE 
WHEN BTRIM(vte.jzlsh) ~ '^[+-]?0*[0-9]{1,
    19}([.]0+)?$' 
THEN BTRIM(vte.jzlsh)::numeric 
END
;
ANALYZE tmp.tmp_onc_qctag_inp_pc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C61%'])
)
;
CREATE INDEX idx_onc_qctag_inp_pc_01_cases ON tmp.tmp_onc_qctag_inp_pc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_pc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 286、287、289、290、295、296、298、299、301、302、304、305、307、308、310、311、313、314 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND (
a1.DIAGNOSIS_NO LIKE 'C61%'
)
)
)
;
-- 条件 02，来源 ODS_SQL 第 286、287、289、290、301、302、304、305 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 286 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 04，来源 ODS_SQL 第 286 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 05，来源 ODS_SQL 第 286 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 06，来源 ODS_SQL 第 289 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
( (EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%PET/CT%' and yzx.CS_NAME like '%PET/CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
)
OR
( EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%胸部%' and (yzx.CS_NAME like '%CT%' or yzx.CS_NAME like '%X线%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%腹部%' and (yzx.CS_NAME like '%CT%' or yzx.CS_NAME like '%超声%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND ((yzx.ORDER_ITEM_CONTENT like '%盆腔%' and (yzx.CS_NAME like '%MRI%' or yzx.CS_NAME like '%CT%'))
OR   (yzx.ORDER_ITEM_CONTENT like '%盆腔%经直肠%' and yzx.CS_NAME like '%超声%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND yzx.ORDER_ITEM_CONTENT like '%全身骨显像%'
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
))
;
-- 条件 07，来源 ODS_SQL 第 292、293 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C61%'
)
)
;
-- 条件 08，来源 ODS_SQL 第 292、293 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 09，来源 ODS_SQL 第 292 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 10，来源 ODS_SQL 第 295、296、313、314 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '60.2%'
OR ot.OPERATION_NO LIKE '60.3%'
OR ot.OPERATION_NO LIKE '60.4%'
OR ot.OPERATION_NO LIKE '60.5%'
OR ot.OPERATION_NO LIKE '60.61%'
OR ot.OPERATION_NO LIKE '60.62%'
OR ot.OPERATION_NO LIKE '60.69%'
)
)
)
;
-- 条件 11，来源 ODS_SQL 第 295 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)pT*N*M')
)
)
;
-- 条件 12，来源 ODS_SQL 第 298、299 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957294|M0')
)
)
;
-- 条件 13，来源 ODS_SQL 第 298、299 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)目的')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)根治')
)
)
;
-- 条件 14，来源 ODS_SQL 第 298 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)放疗病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)IMRT|IGRT|DGRT|TOMO|3DCRT|SBRT|VMAT|质子|重离子|磁共振加速器自适应|LDR|HDR|IORT')
)
)
;
-- 条件 15，来源 ODS_SQL 第 301、302 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤临床分期代码'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)Ⅲ期|64137')
)
)
;
-- 条件 16，来源 ODS_SQL 第 301 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)手术治疗|放射治疗')
)
)
;
-- 条件 17，来源 ODS_SQL 第 304、305 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤临床分期代码'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)64138|Ⅳ期')
)
)
;
-- 条件 18，来源 ODS_SQL 第 304、305 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='治疗方案'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)化学治疗')
)
)
;
-- 条件 19，来源 ODS_SQL 第 304 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程记录')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)ADT|多西他赛|泼尼松|米托蒽醌|卡巴他赛')
)
)
;
-- 条件 20，来源 ODS_SQL 第 307、308 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957295|M1')
)
)
;
-- 条件 21，来源 ODS_SQL 第 307、308 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)去势抵抗|CRPC|mCRPC|内分泌治疗失败|内分泌治疗后进展|激素难治|mHSPC')
)
)
;
-- 条件 22，来源 ODS_SQL 第 307 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤(免疫治疗|化疗|靶向治疗)')
)
)
;
-- 条件 23，来源 ODS_SQL 第 307 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
( (
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yz.is_del = 0
AND yz.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.IS_DEL = 0
AND ((yzx.ORDER_ITEM_CONTENT)::text ~ '(?p)戈舍瑞林|亮丙瑞林|曲普瑞林|比卡鲁胺|氟他胺|恩扎卢胺|阿比特龙|阿帕他胺|达罗他胺')
)
)
AND  EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yz.is_del = 0
AND yz.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.IS_DEL = 0
AND ((yzx.ORDER_ITEM_CONTENT)::text ~ '(?p)多西他赛|多西紫杉醇')
)
) )
OR
(
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yz.is_del = 0
AND yz.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.IS_DEL = 0
AND ((yzx.ORDER_ITEM_CONTENT)::text ~ '(?p)戈舍瑞林|亮丙瑞林|曲普瑞林|比卡鲁胺|氟他胺')
)
)
AND  EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yz.is_del = 0
AND yz.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.IS_DEL = 0
AND ((yzx.ORDER_ITEM_CONTENT)::text ~ '(?p)阿比特龙|恩扎卢胺|阿帕他胺|达罗他胺')
)
) )
)
;
-- 条件 24，来源 ODS_SQL 第 308 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
24
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)操作记录')
AND se.INP_EMR_DATA_ELEMENT_NAME='操作记录'
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)抗肿瘤(免疫治疗|化疗|靶向治疗)')
)
)
;
-- 条件 25，来源 ODS_SQL 第 310、311 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
25
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND NOT ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)手术治疗')
)
)
;
-- 条件 26，来源 ODS_SQL 第 310 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
26
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
(EXISTS (
select  1
FROM
ods_vte.scale_report vte
WHERE
CASE 
WHEN BTRIM(vte.JZLSH) ~ '^[+-]?[0-9]+([.][0-9]+)?$' 
THEN BTRIM(vte.JZLSH)::numeric 
END  = m.ENCOUNTER_ID
AND vte.SCALE_NAME='非手术患者Padua评分' and vte.IS_DELETED IS FALSE
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_main other_case
WHERE
other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
)
AND NOT EXISTS (
SELECT 1
FROM
ods_win60.inpatient_encounter other_visit
WHERE
other_visit.encounter_id = m.encounter_id
AND other_visit.hospital_soid IS DISTINCT 
FROM m.hospital_soid
))
;
-- 条件 27，来源 ODS_SQL 第 313 行。
INSERT INTO tmp.tmp_onc_qctag_inp_pc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
27
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_main a3
INNER JOIN
ods_win60.mahp_dmts_icd_operation a4
ON a4.hospital_soid = a3.hospital_soid 
AND a3.MAHP_DMTS_ID = a4.MAHP_DMTS_ID
WHERE
a3.hospital_soid = m.hospital_soid
AND ( a3.is_del = 0 
AND a4.is_del = 0
AND a3.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND a3.DISCHARGE_TYPE_NO ='5' and (a3.DISCHARGED_DATE)::date - (a4.OPERATION_START_AT)::date between 0 and 12
)
)
;
CREATE INDEX idx_onc_qctag_inp_pc_predicates ON tmp.tmp_onc_qctag_inp_pc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN,
CONDITION_24 BOOLEAN,
CONDITION_25 BOOLEAN,
CONDITION_26 BOOLEAN,
CONDITION_27 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23,
CONDITION_24,
CONDITION_25,
CONDITION_26,
CONDITION_27
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23,
BOOL_OR(condition_id = 24) AS condition_24,
BOOL_OR(condition_id = 25) AS condition_25,
BOOL_OR(condition_id = 26) AS condition_26,
BOOL_OR(condition_id = 27) AS condition_27
FROM
tmp.tmp_onc_qctag_inp_pc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_pc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
PC_FLAG BOOLEAN,
ODS_ROW_286 BOOLEAN,
ODS_ROW_287 BOOLEAN,
ODS_ROW_289 BOOLEAN,
ODS_ROW_290 BOOLEAN,
ODS_ROW_292 BOOLEAN,
ODS_ROW_293 BOOLEAN,
ODS_ROW_295 BOOLEAN,
ODS_ROW_296 BOOLEAN,
ODS_ROW_298 BOOLEAN,
ODS_ROW_299 BOOLEAN,
ODS_ROW_301 BOOLEAN,
ODS_ROW_302 BOOLEAN,
ODS_ROW_304 BOOLEAN,
ODS_ROW_305 BOOLEAN,
ODS_ROW_307 BOOLEAN,
ODS_ROW_308 BOOLEAN,
ODS_ROW_310 BOOLEAN,
ODS_ROW_311 BOOLEAN,
ODS_ROW_313 BOOLEAN,
ODS_ROW_314 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
INIT_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
COMP_TRT_FLAG BOOLEAN,
LINE1_PLAN_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN,
ONC_QC_021_FLAG BOOLEAN,
ONC_QC_022_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
PC_FLAG,
ODS_ROW_286,
ODS_ROW_287,
ODS_ROW_289,
ODS_ROW_290,
ODS_ROW_292,
ODS_ROW_293,
ODS_ROW_295,
ODS_ROW_296,
ODS_ROW_298,
ODS_ROW_299,
ODS_ROW_301,
ODS_ROW_302,
ODS_ROW_304,
ODS_ROW_305,
ODS_ROW_307,
ODS_ROW_308,
ODS_ROW_310,
ODS_ROW_311,
ODS_ROW_313,
ODS_ROW_314,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
COMP_TRT_FLAG,
LINE1_PLAN_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
ONC_QC_022_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_07,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_07,
     false)) AS pc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_286,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_287,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false)) AS ods_row_289,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_290,
(COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_292,
(COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_293,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_295,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_296,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_14,
     false)) AS ods_row_298,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false)) AS ods_row_299,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_301,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_15,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_302,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_304,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_305,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_22,
     false) 
AND COALESCE(p.condition_23,
     false)) AS ods_row_307,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_24,
     false)) AS ods_row_308,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_25,
     false) 
AND COALESCE(p.condition_26,
     false)) AS ods_row_310,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_25,
     false)) AS ods_row_311,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_27,
     false)) AS ods_row_313,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_314,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false))) AS first_nonsurg_trt_flag,
((COALESCE(p.condition_24,
     false))) AS first_tumor_drug_flag,
((COALESCE(p.condition_02,
     false))) AS init_trt_flag,
((COALESCE(p.condition_10,
     false)) 
OR (COALESCE(p.condition_10,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false) 
AND COALESCE(p.condition_09,
     false))) AS pre_nonsurg_path_dx_flag,
((COALESCE(p.condition_16,
     false))) AS comp_trt_flag,
((COALESCE(p.condition_23,
     false))) AS line1_plan_flag,
((COALESCE(p.condition_11,
     false))) AS onc_qc_007_flag,
((COALESCE(p.condition_12,
     false))) AS onc_qc_008_flag,
((COALESCE(p.condition_13,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_14,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_15,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_014_flag,
((COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_18,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_19,
     false))) AS onc_qc_016_flag,
((COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false))) AS onc_qc_017_flag,
((COALESCE(p.condition_25,
     false))) AS onc_qc_020_flag,
((COALESCE(p.condition_26,
     false))) AS onc_qc_021_flag,
((COALESCE(p.condition_27,
     false))) AS onc_qc_022_flag
FROM
tmp.tmp_onc_qctag_inp_pc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_04_case_flags ON tmp.tmp_onc_qctag_inp_pc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
FIRST_TUMOR_DRUG_FLAG BOOLEAN,
INIT_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
COMP_TRT_FLAG BOOLEAN,
LINE1_PLAN_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN,
ONC_QC_017_FLAG BOOLEAN,
ONC_QC_020_FLAG BOOLEAN,
ONC_QC_021_FLAG BOOLEAN,
ONC_QC_022_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
PC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TUMOR_DRUG_FLAG,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
COMP_TRT_FLAG,
LINE1_PLAN_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
ONC_QC_022_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(pc_flag) AS pc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_nonsurg_trt_flag) AS first_nonsurg_trt_flag,
BOOL_OR(first_tumor_drug_flag) AS first_tumor_drug_flag,
BOOL_OR(init_trt_flag) AS init_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(pre_nonsurg_path_dx_flag) AS pre_nonsurg_path_dx_flag,
BOOL_OR(comp_trt_flag) AS comp_trt_flag,
BOOL_OR(line1_plan_flag) AS line1_plan_flag,
BOOL_OR(onc_qc_007_flag) AS onc_qc_007_flag,
BOOL_OR(onc_qc_008_flag) AS onc_qc_008_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_014_flag) AS onc_qc_014_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag,
BOOL_OR(onc_qc_017_flag) AS onc_qc_017_flag,
BOOL_OR(onc_qc_020_flag) AS onc_qc_020_flag,
BOOL_OR(onc_qc_021_flag) AS onc_qc_021_flag,
BOOL_OR(onc_qc_022_flag) AS onc_qc_022_flag
FROM
tmp.tmp_onc_qctag_inp_pc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_pc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_pc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_pc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_pc_06_representative_case ON tmp.tmp_onc_qctag_inp_pc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_pc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_08_emr_display ON tmp.tmp_onc_qctag_inp_pc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_09_order_display ON tmp.tmp_onc_qctag_inp_pc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_pc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_10_operation_display ON tmp.tmp_onc_qctag_inp_pc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_pc_14_pathology_report ON tmp.tmp_onc_qctag_inp_pc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_pc_15_tnm_values ON tmp.tmp_onc_qctag_inp_pc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_pc_12_visit_base ON tmp.tmp_onc_qctag_inp_pc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_pc_main changed
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_pc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_pc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_pc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
PC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_NONSURG_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
INIT_TRT_FLAG VARCHAR(8),
SURG_TRT_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
PRE_NONSURG_PATH_DX_FLAG VARCHAR(8),
COMP_TRT_FLAG VARCHAR(8),
LINE1_PLAN_FLAG VARCHAR(8),
ONC_QC_007_FLAG VARCHAR(8),
ONC_QC_008_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_014_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
ONC_QC_017_FLAG VARCHAR(8),
ONC_QC_020_FLAG VARCHAR(8),
ONC_QC_021_FLAG VARCHAR(8),
ONC_QC_022_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_pc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
PC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
COMP_TRT_FLAG,
LINE1_PLAN_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
ONC_QC_022_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.pc_flag 
THEN '98175' 
ELSE '98176' 
END AS PC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
CASE 
WHEN f.first_nonsurg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_NONSURG_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
CASE 
WHEN f.first_tumor_drug_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.init_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS INIT_TRT_FLAG,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.pre_nonsurg_path_dx_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_NONSURG_PATH_DX_FLAG,
CASE 
WHEN f.comp_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS COMP_TRT_FLAG,
CASE 
WHEN f.line1_plan_flag 
THEN '98175' 
ELSE '98176' 
END AS LINE1_PLAN_FLAG,
CASE 
WHEN f.onc_qc_007_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_007_FLAG,
CASE 
WHEN f.onc_qc_008_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_008_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_014_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_014_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
CASE 
WHEN f.onc_qc_017_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_017_FLAG,
CASE 
WHEN f.onc_qc_020_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_020_FLAG,
CASE 
WHEN f.onc_qc_021_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_021_FLAG,
CASE 
WHEN f.onc_qc_022_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_022_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_onc_qctag_inp_pc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_pc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_pc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_pc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_pc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_PC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_PC t
USING
tmp.tmp_onc_qctag_inp_pc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_PC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
PC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
INIT_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
COMP_TRT_FLAG,
LINE1_PLAN_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
ONC_QC_017_FLAG,
ONC_QC_020_FLAG,
ONC_QC_021_FLAG,
ONC_QC_022_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.PC_FLAG AS PC_FLAG,
     -- 前列腺癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_NONSURG_TRT_FLAG AS FIRST_NONSURG_TRT_FLAG,
     -- 首次非手术治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.INIT_TRT_FLAG AS INIT_TRT_FLAG,
     -- 初始治疗标志
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(前列腺癌)
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(前列腺癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(前列腺癌)
f.PRE_NONSURG_PATH_DX_FLAG AS PRE_NONSURG_PATH_DX_FLAG,
     -- 首次非手术治疗前完成病理学诊断标志
f.COMP_TRT_FLAG AS COMP_TRT_FLAG,
     -- 综合治疗标志(前列腺癌)
f.LINE1_PLAN_FLAG AS LINE1_PLAN_FLAG,
     -- 一线推荐方案标志(前列腺癌)
f.ONC_QC_007_FLAG AS ONC_QC_007_FLAG,
     -- 术后完成病理TNM分期标志
f.ONC_QC_008_FLAG AS ONC_QC_008_FLAG,
     -- M0期前列腺癌标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- 根治性放疗标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 根治性精确放疗标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- III期前列腺癌标志
f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG,
     -- IV期前列腺癌标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- 首次化疗标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 一线化疗方案标志(前列腺癌)标志
f.ONC_QC_017_FLAG AS ONC_QC_017_FLAG,
     -- 转移性激素敏感性前列腺癌标志
f.ONC_QC_020_FLAG AS ONC_QC_020_FLAG,
     -- 非手术治疗标志(前列腺癌)标志
f.ONC_QC_021_FLAG AS ONC_QC_021_FLAG,
     -- 非手术治疗后疗效评价标志(前列腺癌)标志
f.ONC_QC_022_FLAG AS ONC_QC_022_FLAG,
     -- 围手术期死亡标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM
tmp.tmp_onc_qctag_inp_pc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_pc_main;
```

## 子作业 9 (job503068024732379139 - ONC_QCTAG_INP_RC_60)

目标表：PUBLIC.ONC_QCTAG_INP_RC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_RC 肿瘤专业（肾癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
;
ANALYZE tmp.tmp_onc_qctag_inp_rc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C64%'])
)
;
CREATE INDEX idx_onc_qctag_inp_rc_01_cases ON tmp.tmp_onc_qctag_inp_rc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_rc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 316、317、319、320、325、326、328、329、331、332、334、335、337、338、340、341、343、344、346、347 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND (
a1.DIAGNOSIS_NO LIKE 'C64%'
)
)
)
;
-- 条件 02，来源 ODS_SQL 第 316、317、319、320 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 03，来源 ODS_SQL 第 316 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 04，来源 ODS_SQL 第 316 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 05，来源 ODS_SQL 第 316 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 06，来源 ODS_SQL 第 319 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
((EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%腹部%增强%' and yzx.CS_NAME like '%MRI/CT%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%腹部%' and yzx.CS_NAME like '%彩超%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%胸部%' and (yzx.CS_NAME like '%CT%' 
OR yzx.CS_NAME like '%X线%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
))
OR EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND yzx.ORDER_ITEM_CONTENT like 'PET-CT'
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
))
;
-- 条件 07，来源 ODS_SQL 第 322、323 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND a1.DIAGNOSIS_NO LIKE 'C64%'
)
)
;
-- 条件 08，来源 ODS_SQL 第 322、323 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)治疗方案')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)放射|化学|靶向|免疫|内分泌|其他')
)
)
;
-- 条件 09，来源 ODS_SQL 第 322 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)首次病程')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)诊断依据')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)病理')
)
)
;
-- 条件 10，来源 ODS_SQL 第 325、326、328、329、331、332、334、335、337、338、346、347 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '55.4%'
OR ot.OPERATION_NO LIKE '55.51%'
OR ot.OPERATION_NO LIKE '55.52%'
)
)
)
;
-- 条件 11，来源 ODS_SQL 第 325 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)pT*N*M')
)
)
;
-- 条件 12，来源 ODS_SQL 第 328 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '54.21%'
OR ot.OPERATION_NO LIKE '17.42%'
)
)
)
;
-- 条件 13，来源 ODS_SQL 第 331、332 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)957284|T1')
)
)
;
-- 条件 14，来源 ODS_SQL 第 331 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ot.OPERATION_NO LIKE '55.4%'
)
)
;
-- 条件 15，来源 ODS_SQL 第 334 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)输血病程')
)
)
;
-- 条件 16，来源 ODS_SQL 第 337 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.mahp_dmts_main a3
INNER JOIN
ods_win60.mahp_dmts_icd_operation a4
ON a4.hospital_soid = a3.hospital_soid 
AND a3.MAHP_DMTS_ID = a4.MAHP_DMTS_ID
WHERE
a3.hospital_soid = m.hospital_soid
AND ( a3.is_del = 0 
AND a4.is_del = 0
AND a3.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND a3.DISCHARGE_TYPE_NO ='5' and (a3.DISCHARGED_DATE)::date - (a4.OPERATION_START_AT)::date between 0 and 12
)
)
;
-- 条件 17，来源 ODS_SQL 第 340、341 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND ((se.INP_EMR_DATA_ELEMENT_NAME)::text ~ '(?p)肿瘤临床分期代码')
AND  ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)64138|Ⅳ')
)
)
;
-- 条件 18，来源 ODS_SQL 第 340、343、344 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yz.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yz.IS_DEL = 0
AND yzx.IS_DEL = 0
AND (
yzx.ORDER_ITEM_CONTENT LIKE '%舒尼替尼%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%培唑帕尼%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%阿昔替尼%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%索拉非尼%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%仑伐替尼%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%卡博替尼%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%依维莫司%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%替西罗莫司%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%纳武利尤单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%帕博利珠单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%阿替利珠单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%阿维鲁单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%伊匹木单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%信迪利单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%特瑞普利单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%替雷利珠单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%卡瑞利珠单抗%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%白介素-2%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%干扰素%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%吉西他滨%'
OR yzx.ORDER_ITEM_CONTENT LIKE '%顺铂%'
OR yzx.CS_NAME LIKE '%舒尼替尼%'
OR yzx.CS_NAME LIKE '%培唑帕尼%'
OR yzx.CS_NAME LIKE '%阿昔替尼%'
OR yzx.CS_NAME LIKE '%索拉非尼%'
OR yzx.CS_NAME LIKE '%仑伐替尼%'
OR yzx.CS_NAME LIKE '%卡博替尼%'
OR yzx.CS_NAME LIKE '%依维莫司%'
OR yzx.CS_NAME LIKE '%替西罗莫司%'
OR yzx.CS_NAME LIKE '%纳武利尤单抗%'
OR yzx.CS_NAME LIKE '%帕博利珠单抗%'
OR yzx.CS_NAME LIKE '%阿替利珠单抗%'
OR yzx.CS_NAME LIKE '%阿维鲁单抗%'
OR yzx.CS_NAME LIKE '%伊匹木单抗%'
OR yzx.CS_NAME LIKE '%信迪利单抗%'
OR yzx.CS_NAME LIKE '%特瑞普利单抗%'
OR yzx.CS_NAME LIKE '%替雷利珠单抗%'
OR yzx.CS_NAME LIKE '%卡瑞利珠单抗%'
OR yzx.CS_NAME LIKE '%白介素-2%'
OR yzx.CS_NAME LIKE '%干扰素%'
OR yzx.CS_NAME LIKE '%吉西他滨%'
OR yzx.CS_NAME LIKE '%顺铂%'
)
)
)
;
-- 条件 19，来源 ODS_SQL 第 343 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)日常病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)疗效评价|疗效评估|RECIST|治疗前评估|术前评估')
)
)
;
-- 条件 20，来源 ODS_SQL 第 346 行。
INSERT INTO tmp.tmp_onc_qctag_inp_rc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)术后出血|术后血肿|切口感染|切口裂开|肺部感染|肺栓塞|深静脉血栓|脓毒症|急性肾损伤|尿瘘|淋巴瘘|术后出血|手术相关感染')
)
)
;
CREATE INDEX idx_onc_qctag_inp_rc_predicates ON tmp.tmp_onc_qctag_inp_rc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20
FROM
tmp.tmp_onc_qctag_inp_rc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_rc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
RC_FLAG BOOLEAN,
ODS_ROW_316 BOOLEAN,
ODS_ROW_317 BOOLEAN,
ODS_ROW_319 BOOLEAN,
ODS_ROW_320 BOOLEAN,
ODS_ROW_322 BOOLEAN,
ODS_ROW_323 BOOLEAN,
ODS_ROW_325 BOOLEAN,
ODS_ROW_326 BOOLEAN,
ODS_ROW_328 BOOLEAN,
ODS_ROW_329 BOOLEAN,
ODS_ROW_331 BOOLEAN,
ODS_ROW_332 BOOLEAN,
ODS_ROW_334 BOOLEAN,
ODS_ROW_335 BOOLEAN,
ODS_ROW_337 BOOLEAN,
ODS_ROW_338 BOOLEAN,
ODS_ROW_340 BOOLEAN,
ODS_ROW_341 BOOLEAN,
ODS_ROW_343 BOOLEAN,
ODS_ROW_344 BOOLEAN,
ODS_ROW_346 BOOLEAN,
ODS_ROW_347 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
SYSTEMIC_TRT_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
RC_FLAG,
ODS_ROW_316,
ODS_ROW_317,
ODS_ROW_319,
ODS_ROW_320,
ODS_ROW_322,
ODS_ROW_323,
ODS_ROW_325,
ODS_ROW_326,
ODS_ROW_328,
ODS_ROW_329,
ODS_ROW_331,
ODS_ROW_332,
ODS_ROW_334,
ODS_ROW_335,
ODS_ROW_337,
ODS_ROW_338,
ODS_ROW_340,
ODS_ROW_341,
ODS_ROW_343,
ODS_ROW_344,
ODS_ROW_346,
ODS_ROW_347,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
SYSTEMIC_TRT_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_07,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_07,
     false)) AS rc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false)) AS ods_row_316,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_317,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false)) AS ods_row_319,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_320,
(COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false) 
AND COALESCE(p.condition_09,
     false)) AS ods_row_322,
(COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_323,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_11,
     false)) AS ods_row_325,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_326,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_12,
     false)) AS ods_row_328,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_329,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_14,
     false)) AS ods_row_331,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_13,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_332,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_334,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_335,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_337,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_338,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_340,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_341,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_343,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_344,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_20,
     false)) AS ods_row_346,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_347,
((COALESCE(p.condition_02,
     false))) AS first_trt_flag,
((COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false))) AS first_nonsurg_trt_flag,
((COALESCE(p.condition_10,
     false)) 
OR (COALESCE(p.condition_10,
     false)) 
OR (COALESCE(p.condition_10,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_06,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_07,
     false) 
AND COALESCE(p.condition_08,
     false) 
AND COALESCE(p.condition_09,
     false))) AS pre_nonsurg_path_dx_flag,
((COALESCE(p.condition_18,
     false))) AS systemic_trt_flag,
((COALESCE(p.condition_11,
     false))) AS onc_qc_007_flag,
((COALESCE(p.condition_12,
     false))) AS onc_qc_008_flag,
((COALESCE(p.condition_13,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_14,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_15,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_16,
     false))) AS onc_qc_012_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_013_flag,
((COALESCE(p.condition_19,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_20,
     false))) AS onc_qc_016_flag
FROM
tmp.tmp_onc_qctag_inp_rc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_04_case_flags ON tmp.tmp_onc_qctag_inp_rc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
RC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
FIRST_NONSURG_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
PRE_NONSURG_PATH_DX_FLAG BOOLEAN,
SYSTEMIC_TRT_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
RC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
SYSTEMIC_TRT_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(rc_flag) AS rc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(first_nonsurg_trt_flag) AS first_nonsurg_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(pre_nonsurg_path_dx_flag) AS pre_nonsurg_path_dx_flag,
BOOL_OR(systemic_trt_flag) AS systemic_trt_flag,
BOOL_OR(onc_qc_007_flag) AS onc_qc_007_flag,
BOOL_OR(onc_qc_008_flag) AS onc_qc_008_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag,
BOOL_OR(onc_qc_013_flag) AS onc_qc_013_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag
FROM
tmp.tmp_onc_qctag_inp_rc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_rc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_rc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_rc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_rc_06_representative_case ON tmp.tmp_onc_qctag_inp_rc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_rc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_08_emr_display ON tmp.tmp_onc_qctag_inp_rc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_09_order_display ON tmp.tmp_onc_qctag_inp_rc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_rc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_10_operation_display ON tmp.tmp_onc_qctag_inp_rc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_rc_14_pathology_report ON tmp.tmp_onc_qctag_inp_rc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_rc_15_tnm_values ON tmp.tmp_onc_qctag_inp_rc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_rc_12_visit_base ON tmp.tmp_onc_qctag_inp_rc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_rc_main changed
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_rc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_rc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_rc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
RC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_NONSURG_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
PRE_NONSURG_PATH_DX_FLAG VARCHAR(8),
SYSTEMIC_TRT_FLAG VARCHAR(8),
ONC_QC_007_FLAG VARCHAR(8),
ONC_QC_008_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_012_FLAG VARCHAR(8),
ONC_QC_013_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_rc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
RC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
SYSTEMIC_TRT_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.rc_flag 
THEN '98175' 
ELSE '98176' 
END AS RC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
CASE 
WHEN f.first_nonsurg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_NONSURG_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
previous.first_tumor_drug_flag AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.pre_nonsurg_path_dx_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_NONSURG_PATH_DX_FLAG,
CASE 
WHEN f.systemic_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SYSTEMIC_TRT_FLAG,
CASE 
WHEN f.onc_qc_007_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_007_FLAG,
CASE 
WHEN f.onc_qc_008_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_008_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG,
CASE 
WHEN f.onc_qc_013_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_013_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_onc_qctag_inp_rc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_rc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_rc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_rc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_rc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_RC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_RC t
USING
tmp.tmp_onc_qctag_inp_rc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_RC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
RC_FLAG,
FIRST_TRT_FLAG,
FIRST_NONSURG_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
PRE_NONSURG_PATH_DX_FLAG,
SYSTEMIC_TRT_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.RC_FLAG AS RC_FLAG,
     -- 肾癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_NONSURG_TRT_FLAG AS FIRST_NONSURG_TRT_FLAG,
     -- 首次非手术治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(肾癌)
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(肾癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(肾癌)
f.PRE_NONSURG_PATH_DX_FLAG AS PRE_NONSURG_PATH_DX_FLAG,
     -- 首次非手术治疗前完成病理学诊断标志
f.SYSTEMIC_TRT_FLAG AS SYSTEMIC_TRT_FLAG,
     -- 系统治疗标志(肾癌)标志
f.ONC_QC_007_FLAG AS ONC_QC_007_FLAG,
     -- 术后完成病理TNM分期标志
f.ONC_QC_008_FLAG AS ONC_QC_008_FLAG,
     -- 微创手术标志(肾癌)标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- T1a期肾癌标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 肾部分切除手术标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- 术中及术后输血标志
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG,
     -- 围手术期死亡标志
f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG,
     -- 晚期肾癌标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- 系统治疗后疗效评价标志(肾癌)标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 手术并发症标志(肾癌)标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM
tmp.tmp_onc_qctag_inp_rc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_rc_main;
```

## 子作业 10 (job501406224576145410 - ONC_QCTAG_INP_TC_60)

目标表：PUBLIC.ONC_QCTAG_INP_TC


```sql
-- ============================================================
-- ODS→HDW 替换（2026-12）：医技报告类 ODS 表 → HDW 口径表
--   ods_win60.medtech_report            → public.medtech_ris_report（检查报告）/
--                                          public.medtech_ris_pathol_exam（病理报告）/
--                                          public.medtech_lis_report（检验报告，仅 TC）
--   ods_win60.medtech_ris_report_result → public.medtech_ris_report_result
--   ods_win60.medtech_lis_report_result → public.medtech_lis_report_result
--   字段替换：ext_medtech_rpt_assoc_no→cli_order_requisition_no、ext_medtech_rpt_assoc_name→medtech_rpt_title、
--            release_at→public_at（检查）/publish_at（病理、检验）、
--            pathology_diagnosis_desc→diag_content、biopsy_site→exam_site_desc、speci_text→speci_name、
--            conclusion→general_findings、interpretation→microscope_findings、
--            pathology_test_flag/lake_del_flag/medtech_class_code 等 ODS 专有过滤条件去除、
--            medtech_rpt_status 只取已发布长码 '436610'、检验指标用长码 labtest_index_code（原 ODS 用 labtest_index_no，同源字段）、
--            lake_modified_at→local_table_created_at::timestamp。
--   关联：HDW 报告表按 encounter_id 关联（全院就诊唯一编号），不用 ODS hospital_soid 直接等值；
--         报告↔结果仍按 medtech_rpt_id + hospital_soid 关联。
-- ============================================================
-- ONC_QCTAG_INP_TC 肿瘤专业（甲状腺癌）HDW 抽取脚本
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_main;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_main
(
ENCOUNTER_ID NUMERIC(19,
    0) NOT NULL,
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
PRIMARY KEY (ENCOUNTER_ID,
     HOSPITAL_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_main
(
ENCOUNTER_ID,
HOSPITAL_SOID
)
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_main m
WHERE
m.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
ods_win60.inpatient_encounter ie
WHERE
ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ir.encounter_id,
     ir.hospital_soid
FROM
ods_win60.inpatient_record ir
WHERE
ir.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ir.encounter_id IS NOT NULL
AND ir.hospital_soid IS NOT NULL
UNION
SELECT dx.encounter_id,
     dx.hospital_soid
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND dx.encounter_id IS NOT NULL
AND dx.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inpatient_emr_set es
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT ec.encounter_id,
     ec.hospital_soid
FROM
ods_win60.inpatient_emr_content ec
WHERE
ec.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND ec.encounter_id IS NOT NULL
AND ec.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order_item oi
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_pathol_exam r
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT m.encounter_id,
     m.hospital_soid
FROM
ods_win60.mahp_dmts_icd_operation op
JOIN
ods_win60.mahp_dmts_main m
ON op.mahp_dmts_id = m.mahp_dmts_id 
AND op.hospital_soid = m.hospital_soid
WHERE
op.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND m.encounter_id IS NOT NULL
AND m.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_lis_report_result lis
JOIN
public.medtech_lis_report r
ON lis.medtech_rpt_id = r.medtech_rpt_id 
AND lis.hospital_soid = r.hospital_soid
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
lis.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT ie.encounter_id,
     ie.hospital_soid
FROM
public.medtech_ris_report_result ris
JOIN
public.medtech_ris_report r
ON ris.medtech_rpt_id = r.medtech_rpt_id 
AND ris.hospital_soid = r.hospital_soid
JOIN
ods_win60.inpatient_encounter ie
ON CAST(ie.encounter_id AS VARCHAR) = r.encounter_id 
AND ie.is_del = 0
WHERE
ris.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND ie.encounter_id IS NOT NULL
AND ie.hospital_soid IS NOT NULL
UNION
SELECT el.encounter_id,
     el.hospital_soid
FROM
ods_win60.inpatient_emr_set es
JOIN
ods_win60.inp_emr_section_data_element el
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
es.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND el.encounter_id IS NOT NULL
AND el.hospital_soid IS NOT NULL
UNION
SELECT es.encounter_id,
     es.hospital_soid
FROM
ods_win60.inp_emr_section_data_element el
JOIN
ods_win60.inpatient_emr_set es
ON el.inp_emr_set_id = es.inp_emr_set_id 
AND el.hospital_soid = es.hospital_soid
WHERE
el.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND es.encounter_id IS NOT NULL
AND es.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
o.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
ods_win60.inp_cli_order o
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT o.encounter_id,
     o.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND o.encounter_id IS NOT NULL
AND o.hospital_soid IS NOT NULL
UNION
SELECT oi.encounter_id,
     oi.hospital_soid
FROM
public.medtech_ris_report r
JOIN
ods_win60.inp_cli_order o
ON o.cli_order_requisition_no = r.cli_order_requisition_no 
AND CAST(o.encounter_id AS VARCHAR) = r.encounter_id
JOIN
ods_win60.inp_cli_order_item oi
ON oi.cli_order_id = o.cli_order_id 
AND oi.hospital_soid = o.hospital_soid
WHERE
r.local_table_created_at::timestamp >= ${QCTAG_INCREMENT_TIME}
AND oi.encounter_id IS NOT NULL
AND oi.hospital_soid IS NOT NULL
;
ANALYZE tmp.tmp_onc_qctag_inp_tc_main;
-- 先圈定变更就诊，再获取符合工作簿范围的已提交病案。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_01_cases;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_01_cases
(
MAHP_DMTS_ID NUMERIC(19,
    0),
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
DISCHARGED_DATE TIMESTAMP WITHOUT TIME ZONE,
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_AT TIMESTAMP WITHOUT TIME ZONE,
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
DISCHARGED_DEPT_ID NUMERIC(19,
    0),
DISCHARGED_DEPT_NO CHARACTER VARYING(32),
DISCHARGED_DEPT_NAME CHARACTER VARYING(128),
HOSPITAL_AREA_ID NUMERIC(19,
    0),
MAHP_STATUS NUMERIC(19,
    0),
CREATED_AT TIMESTAMP WITHOUT TIME ZONE,
MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE,
LAKE_MODIFIED_AT TIMESTAMP WITHOUT TIME ZONE
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_01_cases
(
MAHP_DMTS_ID,
ENCOUNTER_ID,
HOSPITAL_SOID,
DISCHARGED_DATE,
ADMITTED_AT,
DISCHARGED_AT,
PERSON_ID,
FULL_NAME,
DISCHARGED_DEPT_ID,
DISCHARGED_DEPT_NO,
DISCHARGED_DEPT_NAME,
HOSPITAL_AREA_ID,
MAHP_STATUS,
CREATED_AT,
MODIFIED_AT,
LAKE_MODIFIED_AT
)
SELECT
m.mahp_dmts_id,
m.encounter_id,
m.hospital_soid,
m.discharged_date,
m.admitted_at,
m.discharged_at,
m.person_id,
m.full_name,
m.discharged_dept_id,
m.discharged_dept_no,
m.discharged_dept_name,
m.hospital_area_id,
m.mahp_status,
m.created_at,
m.modified_at,
m.lake_modified_at
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
ods_win60.mahp_dmts_main m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
m.is_del = 0
AND m.mahp_status = 958566
AND EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis dx
WHERE
dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
AND dx.is_del = 0
AND dx.diagnosis_no LIKE ANY (ARRAY['C73%'])
)
;
CREATE INDEX idx_onc_qctag_inp_tc_01_cases ON tmp.tmp_onc_qctag_inp_tc_01_cases (mahp_dmts_id,
     encounter_id,
     hospital_soid);
ANALYZE tmp.tmp_onc_qctag_inp_tc_01_cases;
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_02_predicate_match;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_ID SMALLINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
-- 条件 01，来源 ODS_SQL 第 253、254、256、257、268、269、271、272、274、275、277、278、280、281、283、284 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
1
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND (a1.DIAGNOSIS_NO LIKE 'C73%')
)
)
;
-- 条件 02，来源 ODS_SQL 第 253、254、256、257 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
2
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '06.2%'
OR ot.OPERATION_NO LIKE '06.4%'
)
)
)
;
-- 条件 03，来源 ODS_SQL 第 253 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
3
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_lis_report report
INNER JOIN
public.medtech_lis_report_result result
ON result.hospital_soid = report.hospital_soid 
AND report.medtech_rpt_id = result.medtech_rpt_id
WHERE
report.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( report.is_del = 0 
AND result.is_del = 0
AND result.labtest_index_code = 'FT4'
)
)
;
-- 条件 04，来源 ODS_SQL 第 253 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
4
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_lis_report report
INNER JOIN
public.medtech_lis_report_result result
ON result.hospital_soid = report.hospital_soid 
AND report.medtech_rpt_id = result.medtech_rpt_id
WHERE
report.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( report.is_del = 0 
AND result.is_del = 0
AND result.labtest_index_code = 'FT3'
)
)
;
-- 条件 05，来源 ODS_SQL 第 253、271 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
5
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_lis_report report
INNER JOIN
public.medtech_lis_report_result result
ON result.hospital_soid = report.hospital_soid 
AND report.medtech_rpt_id = result.medtech_rpt_id
WHERE
report.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( report.is_del = 0 
AND result.is_del = 0
AND result.labtest_index_code = 'TSH'
)
)
;
-- 条件 06，来源 ODS_SQL 第 253、271 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
6
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_lis_report report
INNER JOIN
public.medtech_lis_report_result result
ON result.hospital_soid = report.hospital_soid 
AND report.medtech_rpt_id = result.medtech_rpt_id
WHERE
report.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( report.is_del = 0 
AND result.is_del = 0
AND result.labtest_index_code = 'Tg'
)
)
;
-- 条件 07，来源 ODS_SQL 第 253、271 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
7
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_lis_report report
INNER JOIN
public.medtech_lis_report_result result
ON result.hospital_soid = report.hospital_soid 
AND report.medtech_rpt_id = result.medtech_rpt_id
WHERE
report.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( report.is_del = 0 
AND result.is_del = 0
AND result.labtest_index_code = 'TgAb'
)
)
;
-- 条件 08，来源 ODS_SQL 第 256 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
8
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM public.medtech_ris_pathol_exam rpt
WHERE
rpt.is_del = 0
AND (rpt.report_status_no = '60' 
OR rpt.publish_at IS NOT NULL)
AND rpt.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND CONCAT_WS(' ',
     rpt.exam_site_desc,
     rpt.speci_name) ~ '甲状腺'
AND CONCAT_WS(' ',
     rpt.ris_report_type_name,
     rpt.pathol_exam_type_name,
     rpt.diag_content)
~* '细针[[:space:]]*(穿刺|抽吸)|(^|[^[:alnum:]])FNA(B|C)?($|[^[:alnum:]])'
AND NULLIF(BTRIM(CONCAT_WS(' ',
     rpt.diag_content,
     rpt.general_findings,
     rpt.microscope_findings)),
     '') IS NOT NULL
AND rpt.publish_at < (
SELECT 
CASE 
WHEN COUNT(*) = COUNT(ot.operation_start_at) 
THEN MIN(ot.operation_start_at) 
END
FROM ods_win60.mahp_dmts_icd_operation ot
WHERE ot.mahp_dmts_id = m.mahp_dmts_id
AND ot.hospital_soid = m.hospital_soid
AND ot.is_del = 0
AND ot.operation_no LIKE ANY (ARRAY['06.2%',
     '06.4%'])
)
)
;
-- 条件 09，来源 ODS_SQL 第 259、260、262、263、265、266 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
9
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_patient_enc_diagnosis a1
WHERE
a1.hospital_soid = m.hospital_soid
AND ( a1.ENCOUNTER_ID = m.ENCOUNTER_ID
AND a1.IS_DEL = 0
AND a1.DIAGNOSIS_PRI_SEC_CODE = 98451
AND  a1.DIAGNOSIS_NO LIKE 'C73%'
)
)
;
-- 条件 10，来源 ODS_SQL 第 259、260、262、263 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
10
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
select  1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( es.is_del = 0
AND se.IS_DEL = '0' 
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='首次确诊标志'
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)98175|是')
)
)
;
-- 条件 11，来源 ODS_SQL 第 259 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
11
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤T分期'
)
)
;
-- 条件 12，来源 ODS_SQL 第 259 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
12
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'   
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤N分期'
)
)
;
-- 条件 13，来源 ODS_SQL 第 259 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
13
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)肿瘤分期')
AND se.INP_EMR_DATA_ELEMENT_NAME='肿瘤M分期'
)
)
;
-- 条件 14，来源 ODS_SQL 第 262 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
14
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%甲状腺%' and yzx.CS_NAME like '%超声%')
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 15，来源 ODS_SQL 第 262 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
15
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yzx.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.is_del = 0
AND (yzx.ORDER_ITEM_CONTENT like '%胸部%' and (yzx.CS_NAME like '%CR%' or yzx.CS_NAME like '%CT%'))
AND yz.is_Del = 0
AND COALESCE(yz.cli_order_status,
     0) != 98440
AND EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
WHERE
report.encounter_id = CAST(yzx.encounter_id AS VARCHAR)
AND report.cli_order_requisition_no = yz.cli_order_requisition_no
AND report.medtech_rpt_status = '436610'
AND report.is_del = 0
)
)
)
;
-- 条件 16，来源 ODS_SQL 第 265、266 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
16
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND ot.OPERATION_NO LIKE '06.4%'
)
)
;
-- 条件 17，来源 ODS_SQL 第 265 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
17
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_lis_report rpt
INNER JOIN
public.medtech_lis_report_result res
ON res.hospital_soid = rpt.hospital_soid 
AND rpt.medtech_rpt_id = res.medtech_rpt_id
WHERE
rpt.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( rpt.is_del = 0
AND res.is_del = 0
AND (
res.labtest_index_code LIKE '%PTH%'
OR res.labtest_index_code LIKE '%甲状旁腺激素%'
OR res.labtest_index_code LIKE '%血钙%'
OR res.labtest_index_code LIKE '%Ca%'
)
)
)
;
-- 条件 18，来源 ODS_SQL 第 268、269、277、278、280、281、283、284 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
18
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation ot
WHERE
ot.hospital_soid = m.hospital_soid
AND ( ot.is_del = 0
AND ot.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
ot.OPERATION_NO LIKE '06.2%'
OR ot.OPERATION_NO LIKE '06.39%'
OR ot.OPERATION_NO LIKE '06.4%'
OR ot.OPERATION_NO LIKE '06.5%'
)
)
)
;
-- 条件 19，来源 ODS_SQL 第 268 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
19
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM public.medtech_ris_pathol_exam rpt
WHERE
rpt.is_del = 0
AND (rpt.report_status_no = '60' 
OR rpt.publish_at IS NOT NULL)
AND rpt.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND CONCAT_WS(' ',
     rpt.exam_site_desc,
     rpt.speci_name) ~ '甲状腺'
AND CONCAT_WS(' ',
     rpt.diag_content,
     rpt.general_findings,
     rpt.microscope_findings) ~* '(^|[^0-9A-Z])p[[:space:]]*T(IS|X|[0-4][A-D]?)[[:space:]/,
    ，-]*p?N(X|[0-3][A-C]?)[[:space:]/,
    ，-]*[cp]?M(X|[01][A-D]?)($|[^0-9A-Z])'
AND rpt.publish_at > (
SELECT 
CASE 
WHEN COUNT(*) = COUNT(ot.operation_start_at) 
THEN MIN(ot.operation_start_at) 
END
FROM ods_win60.mahp_dmts_icd_operation ot
WHERE ot.mahp_dmts_id = m.mahp_dmts_id
AND ot.hospital_soid = m.hospital_soid
AND ot.is_del = 0
AND ot.operation_no LIKE ANY (ARRAY['06.2%',
     '06.39%',
     '06.4%',
     '06.5%'])
)
)
;
-- 条件 20，来源 ODS_SQL 第 271、272、274、275 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
20
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0' 
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)病理检查报告')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)乳头状癌|滤泡状癌')
)
)
;
-- 条件 21，来源 ODS_SQL 第 271、272、274、275 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
21
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_cli_order_item yzx
INNER JOIN
ods_win60.inp_cli_order yz
ON yz.hospital_soid = yzx.hospital_soid 
AND yz.cli_order_id = yzx.cli_order_id
WHERE
yzx.hospital_soid = m.hospital_soid
AND ( yz.is_del = 0
AND yz.ENCOUNTER_ID = m.ENCOUNTER_ID
AND yzx.IS_DEL = 0  
AND yz.CLI_ORDER_TYPE_CODE in ('256194',
    '399392410',
    '256195')
AND ( ((yzx.ORDER_ITEM_CONTENT)::text ~ '(?p)碘\[131I\]治疗|碘131.*治疗|I-131.*治疗|放射性碘.*治疗')
OR
((yzx.CS_NAME)::text ~ '(?p)碘\[131I\]治疗|碘131.*治疗|I-131.*治疗|放射性碘.*治疗')
) )
)
;
-- 条件 22，来源 ODS_SQL 第 274 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
22
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
public.medtech_ris_report report
INNER JOIN
public.medtech_ris_report_result result
ON result.hospital_soid = report.hospital_soid 
AND report.medtech_rpt_id = result.medtech_rpt_id
WHERE
report.encounter_id = CAST(m.encounter_id AS VARCHAR)
AND ( report.is_del = 0 
AND result.is_del = 0
AND  ((result.EXAM_RESULT)::text ~ '(?p)全身显像|WB显像|全身显像SPECT|SPECT/CT')
)
)
;
-- 条件 23，来源 ODS_SQL 第 277 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
23
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.mahp_dmts_icd_operation op2
WHERE
op2.hospital_soid = m.hospital_soid
AND ( op2.is_del = 0
AND op2.MAHP_DMTS_ID = m.MAHP_DMTS_ID
AND (
op2.OPERATION_NO = '06.02'
OR op2.OPERATION_NO LIKE '06.09%'
)
)
)
;
-- 条件 24，来源 ODS_SQL 第 280 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
24
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)日常病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)感染')
)
)
;
-- 条件 25，来源 ODS_SQL 第 283 行。
INSERT INTO tmp.tmp_onc_qctag_inp_tc_02_predicate_match
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_ID
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
25
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
WHERE
EXISTS (
SELECT 1
FROM
ods_win60.inp_emr_section_data_element se
JOIN
ods_win60.inpatient_emr_set es
ON es.hospital_soid = se.hospital_soid 
AND es.INP_EMR_SET_ID = se.INP_EMR_SET_ID
WHERE
se.hospital_soid = m.hospital_soid
AND ( se.IS_DEL = '0'  
AND es.IS_DEL = '0'
AND es.ENCOUNTER_ID = m.ENCOUNTER_ID
AND ((es.INP_EMR_SET_TITLE)::text ~ '(?p)日常病程')
AND ((se.INP_EMR_DATA_ELEMENT_VALUE)::text ~ '(?p)发声|声音嘶哑|音调')
)
)
;
CREATE INDEX idx_onc_qctag_inp_tc_predicates ON tmp.tmp_onc_qctag_inp_tc_02_predicate_match (mahp_dmts_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_03_predicate_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_03_predicate_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CONDITION_01 BOOLEAN,
CONDITION_02 BOOLEAN,
CONDITION_03 BOOLEAN,
CONDITION_04 BOOLEAN,
CONDITION_05 BOOLEAN,
CONDITION_06 BOOLEAN,
CONDITION_07 BOOLEAN,
CONDITION_08 BOOLEAN,
CONDITION_09 BOOLEAN,
CONDITION_10 BOOLEAN,
CONDITION_11 BOOLEAN,
CONDITION_12 BOOLEAN,
CONDITION_13 BOOLEAN,
CONDITION_14 BOOLEAN,
CONDITION_15 BOOLEAN,
CONDITION_16 BOOLEAN,
CONDITION_17 BOOLEAN,
CONDITION_18 BOOLEAN,
CONDITION_19 BOOLEAN,
CONDITION_20 BOOLEAN,
CONDITION_21 BOOLEAN,
CONDITION_22 BOOLEAN,
CONDITION_23 BOOLEAN,
CONDITION_24 BOOLEAN,
CONDITION_25 BOOLEAN
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_03_predicate_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
CONDITION_01,
CONDITION_02,
CONDITION_03,
CONDITION_04,
CONDITION_05,
CONDITION_06,
CONDITION_07,
CONDITION_08,
CONDITION_09,
CONDITION_10,
CONDITION_11,
CONDITION_12,
CONDITION_13,
CONDITION_14,
CONDITION_15,
CONDITION_16,
CONDITION_17,
CONDITION_18,
CONDITION_19,
CONDITION_20,
CONDITION_21,
CONDITION_22,
CONDITION_23,
CONDITION_24,
CONDITION_25
)
SELECT mahp_dmts_id,
hospital_soid,
BOOL_OR(condition_id = 1) AS condition_01,
BOOL_OR(condition_id = 2) AS condition_02,
BOOL_OR(condition_id = 3) AS condition_03,
BOOL_OR(condition_id = 4) AS condition_04,
BOOL_OR(condition_id = 5) AS condition_05,
BOOL_OR(condition_id = 6) AS condition_06,
BOOL_OR(condition_id = 7) AS condition_07,
BOOL_OR(condition_id = 8) AS condition_08,
BOOL_OR(condition_id = 9) AS condition_09,
BOOL_OR(condition_id = 10) AS condition_10,
BOOL_OR(condition_id = 11) AS condition_11,
BOOL_OR(condition_id = 12) AS condition_12,
BOOL_OR(condition_id = 13) AS condition_13,
BOOL_OR(condition_id = 14) AS condition_14,
BOOL_OR(condition_id = 15) AS condition_15,
BOOL_OR(condition_id = 16) AS condition_16,
BOOL_OR(condition_id = 17) AS condition_17,
BOOL_OR(condition_id = 18) AS condition_18,
BOOL_OR(condition_id = 19) AS condition_19,
BOOL_OR(condition_id = 20) AS condition_20,
BOOL_OR(condition_id = 21) AS condition_21,
BOOL_OR(condition_id = 22) AS condition_22,
BOOL_OR(condition_id = 23) AS condition_23,
BOOL_OR(condition_id = 24) AS condition_24,
BOOL_OR(condition_id = 25) AS condition_25
FROM
tmp.tmp_onc_qctag_inp_tc_02_predicate_match
GROUP BY mahp_dmts_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_03_predicate_flags ON tmp.tmp_onc_qctag_inp_tc_03_predicate_flags (mahp_dmts_id,
     hospital_soid);
-- 分子和分母分别在同一病案内判断。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_04_case_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_04_case_flags
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID NUMERIC(19,
    0),
IN_SCOPE BOOLEAN,
TC_FLAG BOOLEAN,
ODS_ROW_253 BOOLEAN,
ODS_ROW_254 BOOLEAN,
ODS_ROW_256 BOOLEAN,
ODS_ROW_257 BOOLEAN,
ODS_ROW_259 BOOLEAN,
ODS_ROW_260 BOOLEAN,
ODS_ROW_262 BOOLEAN,
ODS_ROW_263 BOOLEAN,
ODS_ROW_265 BOOLEAN,
ODS_ROW_266 BOOLEAN,
ODS_ROW_268 BOOLEAN,
ODS_ROW_269 BOOLEAN,
ODS_ROW_271 BOOLEAN,
ODS_ROW_272 BOOLEAN,
ODS_ROW_274 BOOLEAN,
ODS_ROW_275 BOOLEAN,
ODS_ROW_277 BOOLEAN,
ODS_ROW_278 BOOLEAN,
ODS_ROW_280 BOOLEAN,
ODS_ROW_281 BOOLEAN,
ODS_ROW_283 BOOLEAN,
ODS_ROW_284 BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
ONC_QC_002_FLAG BOOLEAN,
ONC_QC_003_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_04_case_flags
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID,
IN_SCOPE,
TC_FLAG,
ODS_ROW_253,
ODS_ROW_254,
ODS_ROW_256,
ODS_ROW_257,
ODS_ROW_259,
ODS_ROW_260,
ODS_ROW_262,
ODS_ROW_263,
ODS_ROW_265,
ODS_ROW_266,
ODS_ROW_268,
ODS_ROW_269,
ODS_ROW_271,
ODS_ROW_272,
ODS_ROW_274,
ODS_ROW_275,
ODS_ROW_277,
ODS_ROW_278,
ODS_ROW_280,
ODS_ROW_281,
ODS_ROW_283,
ODS_ROW_284,
FIRST_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
m.encounter_id,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_09,
     false)) AS in_scope,
(COALESCE(p.condition_01,
     false) 
OR COALESCE(p.condition_09,
     false)) AS tc_flag,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false)) AS ods_row_253,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_254,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false) 
AND COALESCE(p.condition_08,
     false)) AS ods_row_256,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_02,
     false)) AS ods_row_257,
(COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false)) AS ods_row_259,
(COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_260,
(COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false)) AS ods_row_262,
(COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false)) AS ods_row_263,
(COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_16,
     false) 
AND COALESCE(p.condition_17,
     false)) AS ods_row_265,
(COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_16,
     false)) AS ods_row_266,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_19,
     false)) AS ods_row_268,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_269,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false)) AS ods_row_271,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_272,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false) 
AND COALESCE(p.condition_22,
     false)) AS ods_row_274,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_20,
     false) 
AND COALESCE(p.condition_21,
     false)) AS ods_row_275,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_23,
     false)) AS ods_row_277,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_278,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_24,
     false)) AS ods_row_280,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_281,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false) 
AND COALESCE(p.condition_25,
     false)) AS ods_row_283,
(COALESCE(p.condition_01,
     false) 
AND COALESCE(p.condition_18,
     false)) AS ods_row_284,
((COALESCE(p.condition_10,
     false))) AS first_trt_flag,
((COALESCE(p.condition_02,
     false)) 
OR (COALESCE(p.condition_18,
     false))) AS surg_trt_flag,
((COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_11,
     false) 
AND COALESCE(p.condition_12,
     false) 
AND COALESCE(p.condition_13,
     false))) AS pre_trt_clin_tnm_flag,
((COALESCE(p.condition_09,
     false) 
AND COALESCE(p.condition_10,
     false) 
AND COALESCE(p.condition_14,
     false) 
AND COALESCE(p.condition_15,
     false))) AS pre_trt_tnm_exam_flag,
((COALESCE(p.condition_03,
     false) 
AND COALESCE(p.condition_04,
     false) 
AND COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false))) AS onc_qc_002_flag,
((COALESCE(p.condition_08,
     false))) AS onc_qc_003_flag,
((COALESCE(p.condition_16,
     false))) AS onc_qc_007_flag,
((COALESCE(p.condition_17,
     false))) AS onc_qc_008_flag,
((COALESCE(p.condition_19,
     false))) AS onc_qc_009_flag,
((COALESCE(p.condition_20,
     false))) AS onc_qc_010_flag,
((COALESCE(p.condition_21,
     false))) AS onc_qc_011_flag,
((COALESCE(p.condition_05,
     false) 
AND COALESCE(p.condition_06,
     false) 
AND COALESCE(p.condition_07,
     false))) AS onc_qc_012_flag,
((COALESCE(p.condition_22,
     false))) AS onc_qc_013_flag,
((COALESCE(p.condition_23,
     false))) AS onc_qc_014_flag,
((COALESCE(p.condition_24,
     false))) AS onc_qc_015_flag,
((COALESCE(p.condition_25,
     false))) AS onc_qc_016_flag
FROM
tmp.tmp_onc_qctag_inp_tc_01_cases m
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_03_predicate_flags p
ON p.mahp_dmts_id = m.mahp_dmts_id
AND p.hospital_soid = m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_04_case_flags ON tmp.tmp_onc_qctag_inp_tc_04_case_flags (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_05_encounter_flags;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_05_encounter_flags
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
TC_FLAG BOOLEAN,
FIRST_TRT_FLAG BOOLEAN,
SURG_TRT_FLAG BOOLEAN,
PRE_TRT_CLIN_TNM_FLAG BOOLEAN,
PRE_TRT_TNM_EXAM_FLAG BOOLEAN,
ONC_QC_002_FLAG BOOLEAN,
ONC_QC_003_FLAG BOOLEAN,
ONC_QC_007_FLAG BOOLEAN,
ONC_QC_008_FLAG BOOLEAN,
ONC_QC_009_FLAG BOOLEAN,
ONC_QC_010_FLAG BOOLEAN,
ONC_QC_011_FLAG BOOLEAN,
ONC_QC_012_FLAG BOOLEAN,
ONC_QC_013_FLAG BOOLEAN,
ONC_QC_014_FLAG BOOLEAN,
ONC_QC_015_FLAG BOOLEAN,
ONC_QC_016_FLAG BOOLEAN
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_05_encounter_flags
(
ENCOUNTER_ID,
HOSPITAL_SOID,
TC_FLAG,
FIRST_TRT_FLAG,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG
)
SELECT encounter_id,
hospital_soid,
BOOL_OR(tc_flag) AS tc_flag,
BOOL_OR(first_trt_flag) AS first_trt_flag,
BOOL_OR(surg_trt_flag) AS surg_trt_flag,
BOOL_OR(pre_trt_clin_tnm_flag) AS pre_trt_clin_tnm_flag,
BOOL_OR(pre_trt_tnm_exam_flag) AS pre_trt_tnm_exam_flag,
BOOL_OR(onc_qc_002_flag) AS onc_qc_002_flag,
BOOL_OR(onc_qc_003_flag) AS onc_qc_003_flag,
BOOL_OR(onc_qc_007_flag) AS onc_qc_007_flag,
BOOL_OR(onc_qc_008_flag) AS onc_qc_008_flag,
BOOL_OR(onc_qc_009_flag) AS onc_qc_009_flag,
BOOL_OR(onc_qc_010_flag) AS onc_qc_010_flag,
BOOL_OR(onc_qc_011_flag) AS onc_qc_011_flag,
BOOL_OR(onc_qc_012_flag) AS onc_qc_012_flag,
BOOL_OR(onc_qc_013_flag) AS onc_qc_013_flag,
BOOL_OR(onc_qc_014_flag) AS onc_qc_014_flag,
BOOL_OR(onc_qc_015_flag) AS onc_qc_015_flag,
BOOL_OR(onc_qc_016_flag) AS onc_qc_016_flag
FROM
tmp.tmp_onc_qctag_inp_tc_04_case_flags
WHERE
in_scope
GROUP BY encounter_id,
     hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_05_encounter_flags ON tmp.tmp_onc_qctag_inp_tc_05_encounter_flags (encounter_id,
     hospital_soid);
-- 同次多份有效病案按出院日期和更新时间取一份作为目标明细。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_06_representative_case;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_06_representative_case
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ROW_NO BIGINT
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_06_representative_case
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ROW_NO
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
ROW_NUMBER() OVER (
PARTITION BY m.encounter_id,
     m.hospital_soid
ORDER BY m.discharged_date DESC,
     m.modified_at DESC NULLS LAST,
m.lake_modified_at DESC NULLS LAST,
     m.mahp_dmts_id DESC
) AS row_no
FROM
tmp.tmp_onc_qctag_inp_tc_01_cases m
JOIN
tmp.tmp_onc_qctag_inp_tc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid
WHERE
f.in_scope
;
CREATE INDEX idx_onc_qctag_inp_tc_06_representative_case ON tmp.tmp_onc_qctag_inp_tc_06_representative_case (mahp_dmts_id,
     row_no,
     hospital_soid);
-- 分期展示字段沿用原明细提取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_07_diagnosis_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_07_diagnosis_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_07_diagnosis_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
d.encounter_id,
d.hospital_soid,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%TNM%' 
OR d.diagnosis_desc LIKE '%分期%'
THEN d.diagnosis_desc 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN d.diagnosis_desc LIKE '%pTNM%' 
OR d.diagnosis_desc LIKE '%病理分期%'
THEN d.diagnosis_desc 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_patient_enc_diagnosis d
ON d.encounter_id = f.encounter_id
AND d.hospital_soid = f.hospital_soid
WHERE
d.is_del = 0 
AND d.diagnosis_pri_sec_code = 98451
GROUP BY d.encounter_id,
     d.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_07_diagnosis_display ON tmp.tmp_onc_qctag_inp_tc_07_diagnosis_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_08_emr_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_08_emr_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TEXT TEXT,
PATH_TNM_TEXT TEXT
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_08_emr_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TEXT,
PATH_TNM_TEXT
)
SELECT
ec.encounter_id,
ec.hospital_soid,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%TNM%'
OR ec.inp_emr_content_plain_text LIKE '%CNLC%'
OR ec.inp_emr_content_plain_text LIKE '%FIGO%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS clin_tnm_text,
MAX(
CASE 
WHEN ec.inp_emr_content_plain_text LIKE '%pTNM%'
OR ec.inp_emr_content_plain_text LIKE '%病理分期%'
THEN LEFT(ec.inp_emr_content_plain_text,
     128) 
END) AS path_tnm_text
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_content ec
ON ec.encounter_id = f.encounter_id
AND ec.hospital_soid = f.hospital_soid
WHERE
ec.is_del = 0 
AND COALESCE(ec.lake_del_flag,
     0) = 0
GROUP BY ec.encounter_id,
     ec.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_08_emr_display ON tmp.tmp_onc_qctag_inp_tc_08_emr_display (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_09_order_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_09_order_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_TUMOR_DRUG_AT TIMESTAMP,
FIRST_NONSURG_TREAT_AT TIMESTAMP,
FIRST_RADIOTHERAPY_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_09_order_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_TUMOR_DRUG_AT,
FIRST_NONSURG_TREAT_AT,
FIRST_RADIOTHERAPY_AT
)
SELECT
oi.encounter_id,
oi.hospital_soid,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%抗肿瘤%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%'])
THEN oi.created_at 
END) AS first_tumor_drug_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE ANY (
ARRAY['%化疗%',
     '%靶向%',
     '%免疫治疗%',
     '%内分泌治疗%',
     '%放疗%',
     '%介入%',
     '%消融%'])
THEN oi.created_at 
END) AS first_nonsurg_treat_at,
MIN(
CASE 
WHEN oi.order_item_content LIKE '%放疗%' 
THEN oi.created_at 
END) AS first_radiotherapy_at
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_cli_order_item oi
ON oi.encounter_id = f.encounter_id
AND oi.hospital_soid = f.hospital_soid
WHERE
oi.is_del = 0 
AND COALESCE(oi.lake_del_flag,
     0) = 0
GROUP BY oi.encounter_id,
     oi.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_09_order_display ON tmp.tmp_onc_qctag_inp_tc_09_order_display (encounter_id,
     hospital_soid);
-- 手术时间取对应病案的手术开始时间。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_10_operation_display;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_10_operation_display
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
FIRST_SURG_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_10_operation_display
(
ENCOUNTER_ID,
HOSPITAL_SOID,
FIRST_SURG_AT
)
SELECT
m.encounter_id,
m.hospital_soid,
MIN(op.operation_start_at) AS first_surg_at
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_tc_04_case_flags f
ON f.mahp_dmts_id = m.mahp_dmts_id
AND f.hospital_soid = m.hospital_soid 
AND f.in_scope
JOIN
ods_win60.mahp_dmts_icd_operation op
ON op.mahp_dmts_id = m.mahp_dmts_id
AND op.hospital_soid = m.hospital_soid
WHERE
op.is_del = 0
AND COALESCE(op.lake_del_flag,
     0) = 0
AND op.operation_category_code IN (957347,
     957348)
GROUP BY m.encounter_id,
     m.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_10_operation_display ON tmp.tmp_onc_qctag_inp_tc_10_operation_display (encounter_id,
     hospital_soid);
-- 病理报告时间使用已发布病理报告的 release_at。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_14_pathology_report;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_14_pathology_report
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
REPORT_AT TIMESTAMP
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_14_pathology_report
(
ENCOUNTER_ID,
HOSPITAL_SOID,
REPORT_AT
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(r.publish_at) AS report_at
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
public.medtech_ris_pathol_exam r
ON r.encounter_id = CAST(changed.encounter_id AS VARCHAR)
WHERE
r.is_del = 0
AND (r.report_status_no = '60' 
OR r.publish_at IS NOT NULL)
GROUP BY changed.encounter_id,
     changed.hospital_soid
;
CREATE INDEX idx_onc_qctag_inp_tc_14_pathology_report ON tmp.tmp_onc_qctag_inp_tc_14_pathology_report (encounter_id,
     hospital_soid);
-- 取工作簿已定位的结构化分期元素和目标字典交集。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_15_tnm_values;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_15_tnm_values
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
CLIN_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_15_tnm_values
(
ENCOUNTER_ID,
HOSPITAL_SOID,
CLIN_TNM_TERM,
CLIN_TNM_CODE
)
SELECT
changed.encounter_id,
changed.hospital_soid,
MIN(TRIM(el.inp_emr_data_element_value)) AS clin_tnm_term,
MIN(CAST(el.data_element_value_id AS VARCHAR(64))) AS clin_tnm_code
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_05_encounter_flags f
ON f.encounter_id = changed.encounter_id
AND f.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inp_emr_section_data_element el
ON el.encounter_id = changed.encounter_id
AND el.hospital_soid = changed.hospital_soid
JOIN
ods_win60.inpatient_emr_set es
ON es.inp_emr_set_id = el.inp_emr_set_id
AND es.hospital_soid = el.hospital_soid
WHERE
el.is_del = 0
AND es.is_del = 0
AND es.inp_emr_set_title LIKE '%肿瘤分期%'
AND el.inp_emr_data_element_name = '肿瘤T分期'
AND NULLIF(TRIM(el.inp_emr_data_element_value),
     '') IS NOT NULL
GROUP BY changed.encounter_id,
     changed.hospital_soid
HAVING COUNT(DISTINCT TRIM(el.inp_emr_data_element_value)) = 1
;
CREATE INDEX idx_onc_qctag_inp_tc_15_tnm_values ON tmp.tmp_onc_qctag_inp_tc_15_tnm_values (encounter_id,
     hospital_soid);
-- 住院信息与机构、性别和就诊类型字典。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_12_visit_base;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_12_visit_base
(
ENCOUNTER_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0),
ENCOUNTER_ID_TEXT VARCHAR(64),
ENCOUNTER_TYPE_CODE NUMERIC(19,
    0),
PERSON_ID NUMERIC(19,
    0),
FULL_NAME CHARACTER VARYING(256),
BIRTH_DATE TIMESTAMP WITHOUT TIME ZONE,
GENDER_CODE NUMERIC(19,
    0),
CURRENT_DEPT_ID NUMERIC(19,
    0),
CURRENT_DEPT_NO CHARACTER VARYING(64),
CURRENT_DEPT_NAME CHARACTER VARYING(256),
ADMITTED_AT TIMESTAMP WITHOUT TIME ZONE,
FIRST_ADMITTED_TO_WARD_AT TIMESTAMP WITHOUT TIME ZONE,
DISCHARGED_FROM_HOSPITAL_AT TIMESTAMP WITHOUT TIME ZONE,
INPATIENT_STATUS NUMERIC(19,
    0),
SOURCE_HOSPITAL_AREA_ID NUMERIC(19,
    0),
RECORD_FULL_NAME VARCHAR(128),
RECORD_BIRTH_DATE DATE,
ENCOUNTER_TYPE_NO VARCHAR(64),
ENCOUNTER_TYPE_NAME VARCHAR(128),
GENDER_NO VARCHAR(64),
GENDER_NAME VARCHAR(128),
MAPPED_HOSP_SCOPE VARCHAR(64),
MAPPED_HOSPITAL VARCHAR(64)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_12_visit_base
(
ENCOUNTER_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
ENCOUNTER_TYPE_CODE,
PERSON_ID,
FULL_NAME,
BIRTH_DATE,
GENDER_CODE,
CURRENT_DEPT_ID,
CURRENT_DEPT_NO,
CURRENT_DEPT_NAME,
ADMITTED_AT,
FIRST_ADMITTED_TO_WARD_AT,
DISCHARGED_FROM_HOSPITAL_AT,
INPATIENT_STATUS,
SOURCE_HOSPITAL_AREA_ID,
RECORD_FULL_NAME,
RECORD_BIRTH_DATE,
ENCOUNTER_TYPE_NO,
ENCOUNTER_TYPE_NAME,
GENDER_NO,
GENDER_NAME,
MAPPED_HOSP_SCOPE,
MAPPED_HOSPITAL
)
SELECT
changed.encounter_id,
changed.hospital_soid,
CAST(changed.encounter_id AS VARCHAR) AS encounter_id_text,
ie.encounter_type_code,
ie.person_id,
ie.full_name,
ie.birth_date,
ie.gender_code,
ie.current_dept_id,
ie.current_dept_no,
ie.current_dept_name,
ie.admitted_at,
ie.first_admitted_to_ward_at,
ie.discharged_from_hospital_at,
ie.inpatient_status,
ie.source_hospital_area_id,
ir.full_name AS record_full_name,
ir.birth_date AS record_birth_date,
enc_type_vs.value_no AS encounter_type_no,
enc_type_vs.value_desc AS encounter_type_name,
gender_vs.value_no AS gender_no,
gender_vs.value_desc AS gender_name,
COALESCE(org.id,
     '1') AS mapped_hosp_scope,
hos.id AS mapped_hospital
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
LEFT JOIN
ods_win60.inpatient_encounter ie
ON ie.encounter_id = changed.encounter_id
AND ie.hospital_soid = changed.hospital_soid
AND ie.is_del = 0
LEFT JOIN
ods_win60.inpatient_record ir
ON ir.encounter_id = ie.encounter_id
AND ir.hospital_soid = ie.hospital_soid
AND ir.is_del = 0
LEFT JOIN
public.value_set enc_type_vs
ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
AND enc_type_vs.is_del = '0'
LEFT JOIN
public.value_set gender_vs
ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
AND gender_vs.is_del = '0'
LEFT JOIN
public.basedata_organization hos
ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
AND hos.is_del = '0'
LEFT JOIN
public.basedata_organization org
ON CAST(changed.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
;
CREATE INDEX idx_onc_qctag_inp_tc_12_visit_base ON tmp.tmp_onc_qctag_inp_tc_12_visit_base (encounter_id,
     hospital_soid);
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_13_prior_key;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_13_prior_key
(
MAHP_DMTS_ID NUMERIC(19,
    0),
HOSPITAL_SOID NUMERIC(19,
    0) NOT NULL,
ENCOUNTER_ID_TEXT VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64),
HOSPITAL_AREA_CODE VARCHAR(64),
CLIN_TNM_TERM TEXT,
PATH_TNM_TERM TEXT,
CLIN_TNM_CODE VARCHAR(64),
PATH_TNM_CODE VARCHAR(64)
)
DISTRIBUTED BY (MAHP_DMTS_ID,
     HOSPITAL_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_13_prior_key
(
MAHP_DMTS_ID,
HOSPITAL_SOID,
ENCOUNTER_ID_TEXT,
HOSP_SCOPE_SOID,
HOSPITAL_AREA_CODE,
CLIN_TNM_TERM,
PATH_TNM_TERM,
CLIN_TNM_CODE,
PATH_TNM_CODE
)
SELECT
m.mahp_dmts_id,
m.hospital_soid,
CAST(m.encounter_id AS VARCHAR) AS encounter_id_text,
COALESCE(v.mapped_hosp_scope,
     '1') AS hosp_scope_soid,
CAST(COALESCE(v.source_hospital_area_id,
     m.hospital_area_id) AS VARCHAR) AS hospital_area_code,
NULLIF(TRIM(COALESCE(kv.clin_tnm_term,
     dx.clin_tnm_text,
     emr.clin_tnm_text)),
     '') AS clin_tnm_term,
NULLIF(TRIM(COALESCE(emr.path_tnm_text,
     dx.path_tnm_text)),
     '') AS path_tnm_term,
kv.clin_tnm_code AS clin_tnm_code,
CAST(NULL AS VARCHAR(64)) AS path_tnm_code
FROM
tmp.tmp_onc_qctag_inp_tc_main changed
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.encounter_id = changed.encounter_id
AND m.hospital_soid = changed.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_tc_06_representative_case picked
ON picked.mahp_dmts_id = m.mahp_dmts_id
AND picked.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_15_tnm_values kv
ON kv.encounter_id = m.encounter_id
AND kv.hospital_soid = m.hospital_soid
WHERE
picked.row_no = 1
AND (
v.mapped_hosp_scope <> '1'
OR NOT EXISTS (
SELECT 1
FROM ods_win60.mahp_dmts_main other_case
LEFT JOIN public.basedata_organization org
ON CAST(other_case.hospital_soid AS VARCHAR) = org.code
AND org.is_del = '0'
WHERE other_case.encounter_id = m.encounter_id
AND other_case.hospital_soid IS DISTINCT 
FROM m.hospital_soid
AND COALESCE(org.id,
     '1') = '1'
)
)
;
-- 按目标主键生成待写入结果。现场扩展字段从已有行读取。
DROP TABLE IF EXISTS tmp.tmp_onc_qctag_inp_tc_99_final;
CREATE TABLE tmp.tmp_onc_qctag_inp_tc_99_final
(
ENCOUNTER_ID VARCHAR(64) NOT NULL,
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
DEPT_ID VARCHAR(64),
DEPT_NO VARCHAR(32),
DEPT_NAME VARCHAR(64),
ADMIT_AT TIMESTAMP,
DISCHARGE_AT TIMESTAMP,
CLIN_TNM_CODE VARCHAR(64),
CLIN_TNM_NO VARCHAR(64),
PATH_TNM_CODE VARCHAR(64),
PATH_TNM_NO VARCHAR(64),
TC_FLAG VARCHAR(8),
FIRST_TRT_FLAG VARCHAR(8),
FIRST_TRT_AT TIMESTAMP,
FIRST_TUMOR_DRUG_FLAG VARCHAR(8),
FIRST_TUMOR_DRUG_AT TIMESTAMP,
ONC_SURG_AT TIMESTAMP,
PATH_REPORT_AT TIMESTAMP,
SURG_TRT_FLAG VARCHAR(8),
PRE_TRT_CLIN_TNM_FLAG VARCHAR(8),
PRE_TRT_TNM_EXAM_FLAG VARCHAR(8),
ONC_QC_002_FLAG VARCHAR(8),
ONC_QC_003_FLAG VARCHAR(8),
ONC_QC_007_FLAG VARCHAR(8),
ONC_QC_008_FLAG VARCHAR(8),
ONC_QC_009_FLAG VARCHAR(8),
ONC_QC_010_FLAG VARCHAR(8),
ONC_QC_011_FLAG VARCHAR(8),
ONC_QC_012_FLAG VARCHAR(8),
ONC_QC_013_FLAG VARCHAR(8),
ONC_QC_014_FLAG VARCHAR(8),
ONC_QC_015_FLAG VARCHAR(8),
ONC_QC_016_FLAG VARCHAR(8),
CURRENT_STATUS VARCHAR(64),
HOSPITAL_AREA_ID VARCHAR(64),
HOSPITAL_AREA_NO VARCHAR(64),
HOSP_SCOPE_SOID VARCHAR(64) NOT NULL,
HOSPITAL_SOID VARCHAR(64),
SYS_SOID VARCHAR(64) NOT NULL,
IS_DEL SMALLINT,
CREATED_AT TIMESTAMP,
MODIFIED_AT TIMESTAMP,
SYS_DATA_SOURCE VARCHAR(32),
IS_SYNC VARCHAR(8),
LOCAL_CREATED_AT TIMESTAMP,
LOCAL_MODIFIED_AT TIMESTAMP,
SOURCE_TABLE_CREATED_AT VARCHAR(64),
LOCAL_TABLE_CREATED_AT VARCHAR(64),
PRIMARY KEY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID)
)
DISTRIBUTED BY (ENCOUNTER_ID,
     SYS_SOID,
     HOSP_SCOPE_SOID);
INSERT INTO tmp.tmp_onc_qctag_inp_tc_99_final
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
TC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
CAST(m.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
CAST(v.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
v.encounter_type_no AS ENCOUNTER_TYPE_NO,
v.encounter_type_name AS ENCOUNTER_TYPE_NAME,
CAST(COALESCE(v.person_id,
     m.person_id) AS VARCHAR) AS PERSON_ID,
LEFT(COALESCE(v.full_name,
     v.record_full_name,
     m.full_name),
     128) AS FULL_NAME,
COALESCE(v.record_birth_date,
     v.birth_date) AS BIRTH_DATE,
CAST(v.gender_code AS VARCHAR) AS GENDER_CODE,
v.gender_no AS GENDER_NO,
v.gender_name AS GENDER_NAME,
COALESCE(m.modified_at,
     m.created_at,
     m.discharged_date::TIMESTAMP) AS RECORD_AT,
CAST(COALESCE(m.discharged_dept_id,
     v.current_dept_id) AS VARCHAR) AS DEPT_ID,
LEFT(COALESCE(m.discharged_dept_no,
     v.current_dept_no),
     32) AS DEPT_NO,
LEFT(COALESCE(m.discharged_dept_name,
     v.current_dept_name),
     64) AS DEPT_NAME,
COALESCE(v.first_admitted_to_ward_at,
     m.admitted_at,
     v.admitted_at) AS ADMIT_AT,
COALESCE(
CASE
WHEN CAST(v.discharged_from_hospital_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN v.discharged_from_hospital_at
END,
CASE
WHEN CAST(m.discharged_at AS DATE) = CAST(m.discharged_date AS DATE)
THEN m.discharged_at
END,
CAST(m.discharged_date AS TIMESTAMP)) AS DISCHARGE_AT,
COALESCE(cv.value_id,
     previous.clin_tnm_code) AS CLIN_TNM_CODE,
COALESCE(cv.value_no,
     previous.clin_tnm_no) AS CLIN_TNM_NO,
COALESCE(pv.value_id,
     previous.path_tnm_code) AS PATH_TNM_CODE,
COALESCE(pv.value_no,
     previous.path_tnm_no) AS PATH_TNM_NO,
CASE 
WHEN f.tc_flag 
THEN '98175' 
ELSE '98176' 
END AS TC_FLAG,
CASE 
WHEN f.first_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS FIRST_TRT_FLAG,
LEAST(op.first_surg_at,
     ord.first_tumor_drug_at,
     ord.first_radiotherapy_at) AS FIRST_TRT_AT,
previous.first_tumor_drug_flag AS FIRST_TUMOR_DRUG_FLAG,
ord.first_tumor_drug_at AS FIRST_TUMOR_DRUG_AT,
op.first_surg_at AS ONC_SURG_AT,
pr.report_at AS PATH_REPORT_AT,
CASE 
WHEN f.surg_trt_flag 
THEN '98175' 
ELSE '98176' 
END AS SURG_TRT_FLAG,
CASE 
WHEN f.pre_trt_clin_tnm_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_CLIN_TNM_FLAG,
CASE 
WHEN f.pre_trt_tnm_exam_flag 
THEN '98175' 
ELSE '98176' 
END AS PRE_TRT_TNM_EXAM_FLAG,
CASE 
WHEN f.onc_qc_002_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_002_FLAG,
CASE 
WHEN f.onc_qc_003_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_003_FLAG,
CASE 
WHEN f.onc_qc_007_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_007_FLAG,
CASE 
WHEN f.onc_qc_008_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_008_FLAG,
CASE 
WHEN f.onc_qc_009_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_009_FLAG,
CASE 
WHEN f.onc_qc_010_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_010_FLAG,
CASE 
WHEN f.onc_qc_011_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_011_FLAG,
CASE 
WHEN f.onc_qc_012_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_012_FLAG,
CASE 
WHEN f.onc_qc_013_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_013_FLAG,
CASE 
WHEN f.onc_qc_014_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_014_FLAG,
CASE 
WHEN f.onc_qc_015_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_015_FLAG,
CASE 
WHEN f.onc_qc_016_flag 
THEN '98175' 
ELSE '98176' 
END AS ONC_QC_016_FLAG,
'1' AS CURRENT_STATUS,
area.id AS HOSPITAL_AREA_ID,
k.hospital_area_code AS HOSPITAL_AREA_NO,
k.hosp_scope_soid AS HOSP_SCOPE_SOID,
v.mapped_hospital AS HOSPITAL_SOID,
'WIN60' AS SYS_SOID,
CAST(0 AS SMALLINT) AS IS_DEL,
COALESCE(m.created_at,
     CLOCK_TIMESTAMP()) AS CREATED_AT,
COALESCE(m.modified_at,
     CLOCK_TIMESTAMP()) AS MODIFIED_AT,
'WIN60' AS SYS_DATA_SOURCE,
'0' AS IS_SYNC,
CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT,
CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT,
CAST(m.lake_modified_at AS VARCHAR) AS SOURCE_TABLE_CREATED_AT,
TO_CHAR(CLOCK_TIMESTAMP(),
     'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT
FROM
tmp.tmp_onc_qctag_inp_tc_06_representative_case picked
JOIN
tmp.tmp_onc_qctag_inp_tc_01_cases m
ON m.mahp_dmts_id = picked.mahp_dmts_id
AND m.hospital_soid = picked.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_tc_05_encounter_flags f
ON f.encounter_id = m.encounter_id
AND f.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_12_visit_base v
ON v.encounter_id = m.encounter_id
AND v.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_07_diagnosis_display dx
ON dx.encounter_id = m.encounter_id
AND dx.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_08_emr_display emr
ON emr.encounter_id = m.encounter_id
AND emr.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_09_order_display ord
ON ord.encounter_id = m.encounter_id
AND ord.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_10_operation_display op
ON op.encounter_id = m.encounter_id
AND op.hospital_soid = m.hospital_soid
LEFT JOIN
tmp.tmp_onc_qctag_inp_tc_14_pathology_report pr
ON pr.encounter_id = m.encounter_id
AND pr.hospital_soid = m.hospital_soid
JOIN
tmp.tmp_onc_qctag_inp_tc_13_prior_key k
ON k.mahp_dmts_id = m.mahp_dmts_id
AND k.hospital_soid = m.hospital_soid
LEFT JOIN
public.basedata_organization area
ON area.code = k.hospital_area_code
AND area.is_del = '0'
LEFT JOIN
public.ONC_QCTAG_INP_TC previous
ON previous.encounter_id = k.encounter_id_text
AND previous.hosp_scope_soid = k.hosp_scope_soid
AND previous.sys_soid = 'WIN60'
LEFT JOIN
public.value_set cv
ON cv.value_id = k.clin_tnm_code
AND cv.is_del = '0'
LEFT JOIN
public.value_set pv
ON pv.value_id = k.path_tnm_code
AND pv.is_del = '0'
WHERE
picked.row_no = 1
;
DELETE 
FROM public.ONC_QCTAG_INP_TC t
USING
tmp.tmp_onc_qctag_inp_tc_99_final f
WHERE
t.ENCOUNTER_ID = f.ENCOUNTER_ID
AND t.SYS_SOID = f.SYS_SOID
AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;
-- 写入本批结果。
INSERT INTO public.ONC_QCTAG_INP_TC
(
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
DEPT_ID,
DEPT_NO,
DEPT_NAME,
ADMIT_AT,
DISCHARGE_AT,
CLIN_TNM_CODE,
CLIN_TNM_NO,
PATH_TNM_CODE,
PATH_TNM_NO,
TC_FLAG,
FIRST_TRT_FLAG,
FIRST_TRT_AT,
FIRST_TUMOR_DRUG_FLAG,
FIRST_TUMOR_DRUG_AT,
ONC_SURG_AT,
PATH_REPORT_AT,
SURG_TRT_FLAG,
PRE_TRT_CLIN_TNM_FLAG,
PRE_TRT_TNM_EXAM_FLAG,
ONC_QC_002_FLAG,
ONC_QC_003_FLAG,
ONC_QC_007_FLAG,
ONC_QC_008_FLAG,
ONC_QC_009_FLAG,
ONC_QC_010_FLAG,
ONC_QC_011_FLAG,
ONC_QC_012_FLAG,
ONC_QC_013_FLAG,
ONC_QC_014_FLAG,
ONC_QC_015_FLAG,
ONC_QC_016_FLAG,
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
LOCAL_TABLE_CREATED_AT
)
SELECT
f.ENCOUNTER_ID AS ENCOUNTER_ID,
     -- 就诊标识
f.ENCOUNTER_TYPE_CODE AS ENCOUNTER_TYPE_CODE,
     -- 就诊类型代码
f.ENCOUNTER_TYPE_NO AS ENCOUNTER_TYPE_NO,
     -- 就诊类型编码
f.ENCOUNTER_TYPE_NAME AS ENCOUNTER_TYPE_NAME,
     -- 就诊类型名称
f.PERSON_ID AS PERSON_ID,
     -- 个人信息标识
f.FULL_NAME AS FULL_NAME,
     -- 姓名
f.BIRTH_DATE AS BIRTH_DATE,
     -- 出生日期
f.GENDER_CODE AS GENDER_CODE,
     -- 性别代码
f.GENDER_NO AS GENDER_NO,
     -- 性别编码
f.GENDER_NAME AS GENDER_NAME,
     -- 性别名称
f.RECORD_AT AS RECORD_AT,
     -- 记录时间
f.DEPT_ID AS DEPT_ID,
     -- 科室标识
f.DEPT_NO AS DEPT_NO,
     -- 科室编码
f.DEPT_NAME AS DEPT_NAME,
     -- 科室名称
f.ADMIT_AT AS ADMIT_AT,
     -- 入院时间
f.DISCHARGE_AT AS DISCHARGE_AT,
     -- 出院时间
f.CLIN_TNM_CODE AS CLIN_TNM_CODE,
     -- 临床TNM分期代码(治疗前/治疗时临床TNM分期)
f.CLIN_TNM_NO AS CLIN_TNM_NO,
     -- 临床TNM分期编码
f.PATH_TNM_CODE AS PATH_TNM_CODE,
     -- 病理TNM分期代码(术后病理TNM分期)
f.PATH_TNM_NO AS PATH_TNM_NO,
     -- 病理TNM分期编码
f.TC_FLAG AS TC_FLAG,
     -- 甲状腺癌主诊断标志
f.FIRST_TRT_FLAG AS FIRST_TRT_FLAG,
     -- 首次治疗标志
f.FIRST_TRT_AT AS FIRST_TRT_AT,
     -- 首次治疗时间
f.FIRST_TUMOR_DRUG_FLAG AS FIRST_TUMOR_DRUG_FLAG,
     -- 首次抗肿瘤药物治疗标志
f.FIRST_TUMOR_DRUG_AT AS FIRST_TUMOR_DRUG_AT,
     -- 首次抗肿瘤药物治疗时间
f.ONC_SURG_AT AS ONC_SURG_AT,
     -- 肿瘤相关手术时间
f.PATH_REPORT_AT AS PATH_REPORT_AT,
     -- 病理报告时间
f.SURG_TRT_FLAG AS SURG_TRT_FLAG,
     -- 手术治疗标志(甲状腺癌)
f.PRE_TRT_CLIN_TNM_FLAG AS PRE_TRT_CLIN_TNM_FLAG,
     -- 首次治疗前完成临床TNM分期标志(甲状腺癌)
f.PRE_TRT_TNM_EXAM_FLAG AS PRE_TRT_TNM_EXAM_FLAG,
     -- 首次治疗前TNM分期检查策略符合标志(甲状腺癌)
f.ONC_QC_002_FLAG AS ONC_QC_002_FLAG,
     -- 术前甲状腺血清学检测完成标志
f.ONC_QC_003_FLAG AS ONC_QC_003_FLAG,
     -- 术前细胞病理学检查完成标志
f.ONC_QC_007_FLAG AS ONC_QC_007_FLAG,
     -- 甲状腺全切手术标志
f.ONC_QC_008_FLAG AS ONC_QC_008_FLAG,
     -- 全切术后甲状旁腺功能评估标志
f.ONC_QC_009_FLAG AS ONC_QC_009_FLAG,
     -- 术后完成病理TNM分期标志(甲状腺癌)标志
f.ONC_QC_010_FLAG AS ONC_QC_010_FLAG,
     -- 分化型甲状腺癌标志
f.ONC_QC_011_FLAG AS ONC_QC_011_FLAG,
     -- 131I治疗标志
f.ONC_QC_012_FLAG AS ONC_QC_012_FLAG,
     -- 131I治疗前生化检测完成标志
f.ONC_QC_013_FLAG AS ONC_QC_013_FLAG,
     -- 131I治疗后全身显像标志
f.ONC_QC_014_FLAG AS ONC_QC_014_FLAG,
     -- 术后血肿清除治疗标志
f.ONC_QC_015_FLAG AS ONC_QC_015_FLAG,
     -- 术后切口感染标志
f.ONC_QC_016_FLAG AS ONC_QC_016_FLAG,
     -- 术后发声质量评估标志
f.CURRENT_STATUS AS CURRENT_STATUS,
     -- 当前记录状态
f.HOSPITAL_AREA_ID AS HOSPITAL_AREA_ID,
     -- 院区标识
f.HOSPITAL_AREA_NO AS HOSPITAL_AREA_NO,
     -- 院区编码
f.HOSP_SCOPE_SOID AS HOSP_SCOPE_SOID,
     -- 医疗机构SOID
f.HOSPITAL_SOID AS HOSPITAL_SOID,
     -- 医院SOID
f.SYS_SOID AS SYS_SOID,
     -- 系统SOID
f.IS_DEL AS IS_DEL,
     -- 逻辑删除
f.CREATED_AT AS CREATED_AT,
     -- 创建日期时间
f.MODIFIED_AT AS MODIFIED_AT,
     -- 最后修改日期时间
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
f.LOCAL_TABLE_CREATED_AT AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM
tmp.tmp_onc_qctag_inp_tc_99_final f
;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_99_final;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_13_prior_key;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_12_visit_base;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_15_tnm_values;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_14_pathology_report;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_10_operation_display;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_09_order_display;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_08_emr_display;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_07_diagnosis_display;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_06_representative_case;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_05_encounter_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_04_case_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_03_predicate_flags;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_02_predicate_match;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_01_cases;
DROP TABLE tmp.tmp_onc_qctag_inp_tc_main;
```

