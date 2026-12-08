# 作业: 肿瘤专业_60 - SQL脚本

共 1 个子作业

## 子作业 1 (job501198592972154883 - ONC_QCTAG_INP_CC_60)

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

