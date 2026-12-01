-- ============================================================
-- INP_QCTAG_BILL_DTL inpatient-special 60 HDW ETL
-- Target: public.inp_qctag_bill_dtl
-- Source: ods_win60
-- Rule: ODS incremental key capture uses ${QCTAG_INCREMENT_TIME}? flags use 98175/98176? explicit columns only.
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_bill_dtl_org_map;
CREATE TABLE tmp.tmp_inp_qctag_bill_dtl_org_map
(
    code_num numeric,
    id varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_bill_dtl_org_map (code_num,id)
SELECT code::numeric,id
FROM public.basedata_organization
WHERE is_del='0' AND code ~ '^[0-9]+$';
CREATE INDEX idx_inp_qctag_bill_dtl_org_code ON tmp.tmp_inp_qctag_bill_dtl_org_map(code_num);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_bill_dtl_value_map;
CREATE TABLE tmp.tmp_inp_qctag_bill_dtl_value_map
(
    value_id_num numeric,
    value_no varchar(64),
    value_desc varchar(256),
    code_system_id varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_bill_dtl_value_map (value_id_num,value_no,value_desc,code_system_id)
SELECT value_id::numeric,value_no,value_desc,code_system_id
FROM public.value_set
WHERE value_id ~ '^[0-9]+$';
CREATE INDEX idx_inp_qctag_bill_dtl_value_id ON tmp.tmp_inp_qctag_bill_dtl_value_map(value_id_num);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_bill_dtl_main;
CREATE TABLE tmp.tmp_inp_qctag_bill_dtl_main
(
    business_id numeric,
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_bill_dtl_main (business_id,hospital_soid,hosp_scope_soid,sys_soid)
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid  LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE d.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid JOIN ods_win60.inpatient_bill_detail_ext eext ON eext.inpatient_bill_detail_id=d.inpatient_bill_detail_id AND eext.hospital_soid=d.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE eext.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid JOIN ods_win60.medicine_detail md ON md.medicine_id=d.billing_resource_id AND md.hospital_soid=d.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE md.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid JOIN ods_win60.employee_info emp ON emp.employee_id=d.prescribed_by AND emp.hospital_soid=d.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE emp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid JOIN ods_win60.organization dept ON dept.org_id=d.prescribing_dept_id AND dept.hospital_soid=d.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE dept.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid JOIN ods_win60.organization ward ON ward.org_id=d.prescribing_ward_id AND ward.hospital_soid=d.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE ward.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid JOIN ods_win60.organization exec_org ON exec_org.org_id=d.exec_dept_id AND exec_org.hospital_soid=d.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE exec_org.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT d.inpatient_bill_detail_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.inpatient_bill_detail d ON d.encounter_id=ie.encounter_id AND d.hospital_soid=ie.hospital_soid  LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
CREATE UNIQUE INDEX idx_inp_qctag_bill_dtl_main_key ON tmp.tmp_inp_qctag_bill_dtl_main(business_id,hosp_scope_soid,sys_soid);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_bill_dtl_base;
CREATE TABLE tmp.tmp_inp_qctag_bill_dtl_base
(
    inpatient_bill_detail_id varchar(64),
    inpatient_bill_id varchar(64),
    encounter_id varchar(64),
    person_id varchar(64),
    produce_fee_encounter_id varchar(64),
    fee_encounter_type_code varchar(64),
    fee_encounter_type_no varchar(64),
    fee_encounter_type_name varchar(128),
    bed_id varchar(64),
    bed_no varchar(64),
    prescribed_by varchar(64),
    prescribed_no varchar(64),
    prescribed_name varchar(128),
    prescribing_dept_id varchar(64),
    prescribing_dept_no varchar(32),
    prescribing_dept_name varchar(64),
    prescribing_ward_id varchar(64),
    prescribing_ward_no varchar(32),
    prescribing_ward_name varchar(64),
    prescribed_at timestamp without time zone,
    exec_dept_id varchar(64),
    exec_dept_no varchar(32),
    exec_dept_name varchar(64),
    cli_order_id varchar(64),
    cli_order_item_id varchar(64),
    cli_order_item_qty numeric(16,2),
    standard_price numeric(16,6),
    retail_price numeric(16,6),
    retail_qty numeric(16,2),
    standard_amount numeric(16,6),
    retail_amount numeric(16,6),
    rounding_amount numeric(16,6),
    ms_id varchar(64),
    ms_no varchar(64),
    ms_name varchar(128),
    insur_high_price_flag varchar(8),
    wm_flag varchar(8),
    tcmpat_flag varchar(8),
    tcmherb_flag varchar(8),
    essential_drug_flag varchar(8),
    medical_service_flag varchar(8),
    use_tcm_treat_tech_flag varchar(8),
    clin_diag_reagent_flag varchar(8),
    matl_flag varchar(8),
    surg_matl_flag varchar(8),
    op_matl_flag varchar(8),
    diag_flag varchar(8),
    op_diag_flag varchar(8),
    icu_diag_flag varchar(8),
    herb_prepa_flag varchar(8),
    statistic_flag varchar(8),
    current_status varchar(64),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp without time zone,
    modified_at timestamp without time zone,
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp without time zone,
    local_modified_at timestamp without time zone,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64),
    lab_flag varchar(8),
    exam_flag varchar(8)
);
INSERT INTO tmp.tmp_inp_qctag_bill_dtl_base (
    inpatient_bill_detail_id,
    inpatient_bill_id,
    encounter_id,
    person_id,
    produce_fee_encounter_id,
    fee_encounter_type_code,
    fee_encounter_type_no,
    fee_encounter_type_name,
    bed_id,
    bed_no,
    prescribed_by,
    prescribed_no,
    prescribed_name,
    prescribing_dept_id,
    prescribing_dept_no,
    prescribing_dept_name,
    prescribing_ward_id,
    prescribing_ward_no,
    prescribing_ward_name,
    prescribed_at,
    exec_dept_id,
    exec_dept_no,
    exec_dept_name,
    cli_order_id,
    cli_order_item_id,
    cli_order_item_qty,
    standard_price,
    retail_price,
    retail_qty,
    standard_amount,
    retail_amount,
    rounding_amount,
    ms_id,
    ms_no,
    ms_name,
    insur_high_price_flag,
    wm_flag,
    tcmpat_flag,
    tcmherb_flag,
    essential_drug_flag,
    medical_service_flag,
    use_tcm_treat_tech_flag,
    clin_diag_reagent_flag,
    matl_flag,
    surg_matl_flag,
    op_matl_flag,
    diag_flag,
    op_diag_flag,
    icu_diag_flag,
    herb_prepa_flag,
    statistic_flag,
    current_status,
    hospital_area_id,
    hospital_area_no,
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
    local_table_created_at,
    lab_flag,
    exam_flag
)
SELECT
    d.inpatient_bill_detail_id AS inpatient_bill_detail_id,
    CAST(d.inpatient_bill_id AS varchar) AS inpatient_bill_id,
    CAST(d.encounter_id AS varchar) AS encounter_id,
    CAST(ie.person_id AS varchar) AS person_id,
    CAST(d.produce_fee_encounter_id AS varchar) AS produce_fee_encounter_id,
    CAST(ie.encounter_type_code AS varchar) AS fee_encounter_type_code,
    encvs.value_no AS fee_encounter_type_no,
    encvs.value_desc AS fee_encounter_type_name,
    CAST(d.bed_id AS varchar) AS bed_id,
    ie.bed_no AS bed_no,
    CAST(d.prescribed_by AS varchar) AS prescribed_by,
    prescribed_emp.employee_no AS prescribed_no,
    prescribed_emp.employee_name AS prescribed_name,
    CAST(d.prescribing_dept_id AS varchar) AS prescribing_dept_id,
    prescribing_dept.org_no AS prescribing_dept_no,
    prescribing_dept.org_name AS prescribing_dept_name,
    CAST(d.prescribing_ward_id AS varchar) AS prescribing_ward_id,
    prescribing_ward.org_no AS prescribing_ward_no,
    prescribing_ward.org_name AS prescribing_ward_name,
    d.prescribed_at AS prescribed_at,
    CAST(d.exec_dept_id AS varchar) AS exec_dept_id,
    exec_dept.org_no AS exec_dept_no,
    exec_dept.org_name AS exec_dept_name,
    CAST(d.cli_order_id AS varchar) AS cli_order_id,
    CAST(d.cli_order_item_id AS varchar) AS cli_order_item_id,
    d.cli_order_item_qty AS cli_order_item_qty,
    d.standard_price AS standard_price,
    d.retail_price AS retail_price,
    d.retail_qty AS retail_qty,
    d.standard_amount AS standard_amount,
    d.retail_amount AS retail_amount,
    d.rounding_amount AS rounding_amount,
    CAST(COALESCE(d.ms_id,d.billing_resource_id) AS varchar) AS ms_id,
    d.billing_resource_no AS ms_no,
    COALESCE(eext.ms_name,d.billing_resource_name) AS ms_name,
    CASE WHEN COALESCE(d.insurance_limit_price,0)>0 THEN '98175' ELSE '98176' END AS insur_high_price_flag,
    CASE WHEN fee.value_no='01' THEN '98175' ELSE '98176' END AS wm_flag,
    CASE WHEN fee.value_no='2' THEN '98175' ELSE '98176' END AS tcmpat_flag,
    CASE WHEN fee.value_no='3' THEN '98175' ELSE '98176' END AS tcmherb_flag,
    CASE WHEN md.nedl_flag=98175 THEN '98175' ELSE '98176' END AS essential_drug_flag,
    CASE WHEN fee.value_no IN ('6','8','9','10','25') THEN '98175' ELSE '98176' END AS medical_service_flag,
    '98176' AS use_tcm_treat_tech_flag,
    CASE WHEN fee.value_no='11' THEN '98175' ELSE '98176' END AS clin_diag_reagent_flag,
    CASE WHEN fee.value_no IN ('15','16','17') THEN '98175' ELSE '98176' END AS matl_flag,
    CASE WHEN fee.value_no IN ('15','16','17') AND COALESCE(exec_dept.org_name,'') ILIKE '%手术%' THEN '98175' ELSE '98176' END AS surg_matl_flag,
    CASE WHEN fee.value_no IN ('15','16','17') AND COALESCE(exec_dept.org_name,'') ILIKE '%手术%' THEN '98175' ELSE '98176' END AS op_matl_flag,
    CASE WHEN fee.value_no='6' THEN '98175' ELSE '98176' END AS diag_flag,
    CASE WHEN fee.value_no IN ('6','8','9','10','25') AND COALESCE(exec_dept.org_name,'') ILIKE '%门诊%' THEN '98175' ELSE '98176' END AS op_diag_flag,
    CASE WHEN fee.value_no IN ('6','8','9','10','25') AND COALESCE(exec_dept.org_name,'') ~* '(ICU|重症)' THEN '98175' ELSE '98176' END AS icu_diag_flag,
    CASE WHEN fee.value_no='3' THEN '98175' ELSE '98176' END AS herb_prepa_flag,
    '98175' AS statistic_flag,
    CASE WHEN COALESCE(d.is_del,0)=0 THEN '1' ELSE '2' END AS current_status,
    CAST(ie.source_hospital_area_id AS varchar) AS hospital_area_id,
    CAST(ie.source_hospital_area_id AS varchar) AS hospital_area_no,
    CAST(COALESCE(org.id,'1') AS varchar) AS hosp_scope_soid,
    CAST(hos.id AS varchar) AS hospital_soid,
    'WIN60' AS sys_soid,
    CAST(COALESCE(d.is_del,0) AS smallint) AS is_del,
    d.created_at AS created_at,
    d.modified_at AS modified_at,
    'WIN60' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    CAST(d.lake_modified_at AS varchar) AS source_table_created_at,
    CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at,
    CASE WHEN fee.value_no='11' THEN '98175' ELSE '98176' END AS lab_flag,
    CASE WHEN fee.value_no IN ('7','21','23','31') THEN '98175' ELSE '98176' END AS exam_flag
FROM tmp.tmp_inp_qctag_bill_dtl_main k
JOIN ods_win60.inpatient_bill_detail d ON d.inpatient_bill_detail_id=k.business_id
JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id=d.encounter_id AND ie.hospital_soid=d.hospital_soid
LEFT JOIN ods_win60.inpatient_bill_detail_ext eext ON eext.inpatient_bill_detail_id=d.inpatient_bill_detail_id AND eext.hospital_soid=d.hospital_soid AND eext.is_del=0
LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_value_map fee ON eext.inp_accounting_subject_code=fee.value_id_num AND fee.code_system_id='399299391'
LEFT JOIN ods_win60.medicine_detail md ON md.medicine_id=d.billing_resource_id AND md.hospital_soid=d.hospital_soid AND md.is_del=0
LEFT JOIN public.value_set encvs ON CAST(ie.encounter_type_code AS VARCHAR) = encvs.value_id
LEFT JOIN ods_win60.employee_info prescribed_emp ON prescribed_emp.employee_id=d.prescribed_by
LEFT JOIN ods_win60.organization prescribing_dept ON prescribing_dept.org_id=d.prescribing_dept_id
LEFT JOIN ods_win60.organization prescribing_ward ON prescribing_ward.org_id=d.prescribing_ward_id
LEFT JOIN ods_win60.organization exec_dept ON exec_dept.org_id=d.exec_dept_id
LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map hos ON ie.source_hospital_area_id=hos.code_num
LEFT JOIN tmp.tmp_inp_qctag_bill_dtl_org_map org ON ie.hospital_soid=org.code_num
WHERE COALESCE(d.is_del,0)=0;

DELETE FROM public.inp_qctag_bill_dtl target
USING tmp.tmp_inp_qctag_bill_dtl_main k
WHERE target.inpatient_bill_detail_id=CAST(k.business_id AS varchar)
  AND target.hosp_scope_soid=k.hosp_scope_soid
  AND target.sys_soid=k.sys_soid;

INSERT INTO public.inp_qctag_bill_dtl (
    inpatient_bill_detail_id,
    inpatient_bill_id,
    encounter_id,
    person_id,
    produce_fee_encounter_id,
    fee_encounter_type_code,
    fee_encounter_type_no,
    fee_encounter_type_name,
    bed_id,
    bed_no,
    prescribed_by,
    prescribed_no,
    prescribed_name,
    prescribing_dept_id,
    prescribing_dept_no,
    prescribing_dept_name,
    prescribing_ward_id,
    prescribing_ward_no,
    prescribing_ward_name,
    prescribed_at,
    exec_dept_id,
    exec_dept_no,
    exec_dept_name,
    cli_order_id,
    cli_order_item_id,
    cli_order_item_qty,
    standard_price,
    retail_price,
    retail_qty,
    standard_amount,
    retail_amount,
    rounding_amount,
    ms_id,
    ms_no,
    ms_name,
    insur_high_price_flag,
    wm_flag,
    tcmpat_flag,
    tcmherb_flag,
    essential_drug_flag,
    medical_service_flag,
    use_tcm_treat_tech_flag,
    clin_diag_reagent_flag,
    matl_flag,
    surg_matl_flag,
    op_matl_flag,
    diag_flag,
    op_diag_flag,
    icu_diag_flag,
    herb_prepa_flag,
    statistic_flag,
    current_status,
    hospital_area_id,
    hospital_area_no,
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
    local_table_created_at,
    lab_flag,
    exam_flag
)
SELECT
    inpatient_bill_detail_id,
    inpatient_bill_id,
    encounter_id,
    person_id,
    produce_fee_encounter_id,
    fee_encounter_type_code,
    fee_encounter_type_no,
    fee_encounter_type_name,
    bed_id,
    bed_no,
    prescribed_by,
    prescribed_no,
    prescribed_name,
    prescribing_dept_id,
    prescribing_dept_no,
    prescribing_dept_name,
    prescribing_ward_id,
    prescribing_ward_no,
    prescribing_ward_name,
    prescribed_at,
    exec_dept_id,
    exec_dept_no,
    exec_dept_name,
    cli_order_id,
    cli_order_item_id,
    cli_order_item_qty,
    standard_price,
    retail_price,
    retail_qty,
    standard_amount,
    retail_amount,
    rounding_amount,
    ms_id,
    ms_no,
    ms_name,
    insur_high_price_flag,
    wm_flag,
    tcmpat_flag,
    tcmherb_flag,
    essential_drug_flag,
    medical_service_flag,
    use_tcm_treat_tech_flag,
    clin_diag_reagent_flag,
    matl_flag,
    surg_matl_flag,
    op_matl_flag,
    diag_flag,
    op_diag_flag,
    icu_diag_flag,
    herb_prepa_flag,
    statistic_flag,
    current_status,
    hospital_area_id,
    hospital_area_no,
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
    local_table_created_at,
    lab_flag,
    exam_flag
FROM tmp.tmp_inp_qctag_bill_dtl_base
;