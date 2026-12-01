-- ============================================================
-- INP_QCTAG_CP inpatient-special 60 HDW ETL
-- Target: public.inp_qctag_cp
-- Source: ods_win60
-- Rule: ODS incremental key capture uses ${QCTAG_INCREMENT_TIME}? flags use 98175/98176? explicit columns only.
-- ============================================================

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_cp_org_map;
CREATE TABLE tmp.tmp_inp_qctag_cp_org_map
(
    code_num numeric,
    id varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_cp_org_map (code_num,id)
SELECT code::numeric,id
FROM public.basedata_organization
WHERE is_del='0' AND code ~ '^[0-9]+$';
CREATE INDEX idx_inp_qctag_cp_org_code ON tmp.tmp_inp_qctag_cp_org_map(code_num);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_cp_value_map;
CREATE TABLE tmp.tmp_inp_qctag_cp_value_map
(
    value_id_num numeric,
    value_no varchar(64),
    value_desc varchar(256),
    code_system_id varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_cp_value_map (value_id_num,value_no,value_desc,code_system_id)
SELECT value_id::numeric,value_no,value_desc,code_system_id
FROM public.value_set
WHERE value_id ~ '^[0-9]+$';
CREATE INDEX idx_inp_qctag_cp_value_id ON tmp.tmp_inp_qctag_cp_value_map(value_id_num);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_cp_main;
CREATE TABLE tmp.tmp_inp_qctag_cp_main
(
    business_id numeric,
    hospital_soid varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_cp_main (business_id,hospital_soid,hosp_scope_soid,sys_soid)
SELECT DISTINCT x.cli_path_execution_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.cli_path_execution x JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id=x.encounter_id AND ie.hospital_soid=x.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_cp_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_cp_org_map org ON ie.hospital_soid=org.code_num WHERE x.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION SELECT DISTINCT x.cli_path_execution_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.inpatient_encounter ie JOIN ods_win60.cli_path_execution x ON x.encounter_id=ie.encounter_id AND x.hospital_soid=ie.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_cp_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_cp_org_map org ON ie.hospital_soid=org.code_num WHERE ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION SELECT DISTINCT x.cli_path_execution_id,CAST(hos.id AS varchar),CAST(COALESCE(org.id,'1') AS varchar),'WIN60' FROM ods_win60.clinical_pathway p JOIN ods_win60.cli_path_execution x ON x.cli_path_id=p.cli_path_id AND x.hospital_soid=p.hospital_soid JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id=x.encounter_id AND ie.hospital_soid=x.hospital_soid LEFT JOIN tmp.tmp_inp_qctag_cp_org_map hos ON ie.source_hospital_area_id=hos.code_num LEFT JOIN tmp.tmp_inp_qctag_cp_org_map org ON ie.hospital_soid=org.code_num WHERE p.lake_modified_at >= ${QCTAG_INCREMENT_TIME};
CREATE UNIQUE INDEX idx_inp_qctag_cp_main_key ON tmp.tmp_inp_qctag_cp_main(business_id,hosp_scope_soid,sys_soid);

DROP TABLE IF EXISTS tmp.tmp_inp_qctag_cp_base;
CREATE TABLE tmp.tmp_inp_qctag_cp_base
(
    inp_cli_path_id varchar(64),
    inp_cli_path_no varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    inpat_enc_reg_seq_no varchar(64),
    cli_path_id varchar(64),
    clin_pathway_no varchar(64),
    clin_pathway_name varchar(128),
    inpat_cost_min numeric(10,2),
    inpat_cost_max numeric(10,2),
    inpat_std_days_max smallint,
    inpat_std_days_min smallint,
    cli_path_start_at timestamp without time zone,
    cli_path_close_at timestamp without time zone,
    cp_eligible_flag varchar(8),
    cp_entry_flag varchar(8),
    cp_variation_flag varchar(8),
    cp_variation_qty smallint,
    cp_exit_flag varchar(8),
    cli_path_exit_reason_type_code varchar(64),
    cli_path_exit_reason_type_no varchar(64),
    cli_path_exit_reason_type_name varchar(128),
    cp_complete_flag varchar(8),
    cure_flag varchar(8),
    improve_flag varchar(8),
    death_flag varchar(8),
    death_at timestamp without time zone,
    current_status varchar(64),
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
    local_table_created_at varchar(64)
);
INSERT INTO tmp.tmp_inp_qctag_cp_base (
    inp_cli_path_id,
    inp_cli_path_no,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    inpat_enc_reg_seq_no,
    cli_path_id,
    clin_pathway_no,
    clin_pathway_name,
    inpat_cost_min,
    inpat_cost_max,
    inpat_std_days_max,
    inpat_std_days_min,
    cli_path_start_at,
    cli_path_close_at,
    cp_eligible_flag,
    cp_entry_flag,
    cp_variation_flag,
    cp_variation_qty,
    cp_exit_flag,
    cli_path_exit_reason_type_code,
    cli_path_exit_reason_type_no,
    cli_path_exit_reason_type_name,
    cp_complete_flag,
    cure_flag,
    improve_flag,
    death_flag,
    death_at,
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
    x.cli_path_execution_id AS inp_cli_path_id,
    x.cli_path_execution_id AS inp_cli_path_no,
    CAST(ie.person_id AS varchar) AS person_id,
    ie.encounter_id AS encounter_id,
    CAST(ie.encounter_type_code AS varchar) AS encounter_type_code,
    encvs.value_no AS encounter_type_no,
    encvs.value_desc AS encounter_type_name,
    ie.inpat_enc_reg_seq_no AS inpat_enc_reg_seq_no,
    CAST(x.cli_path_id AS varchar) AS cli_path_id,
    CAST(p.cli_path_id AS varchar) AS clin_pathway_no,
    p.cli_path_name AS clin_pathway_name,
    x.inpat_cost_min AS inpat_cost_min,
    x.inpat_cost_max AS inpat_cost_max,
    CAST(x.inpat_std_days_max AS smallint) AS inpat_std_days_max,
    CAST(x.inpat_std_days_min AS smallint) AS inpat_std_days_min,
    x.cli_path_start_at AS cli_path_start_at,
    x.cli_path_close_at AS cli_path_close_at,
    CASE WHEN ie.clinical_pathway_flag=98175 THEN '98175' ELSE '98176' END AS cp_eligible_flag,
    CASE WHEN x.cli_path_start_at IS NOT NULL THEN '98175' ELSE '98176' END AS cp_entry_flag,
    CASE WHEN x.cli_path_exit_reason_code IS NOT NULL THEN '98175' ELSE '98176' END AS cp_variation_flag,
    CAST(CASE WHEN x.cli_path_exit_reason_code IS NOT NULL THEN 1 ELSE 0 END AS smallint) AS cp_variation_qty,
    CASE WHEN st.value_no='3' THEN '98175' ELSE '98176' END AS cp_exit_flag,
    CAST(x.cli_path_exit_reason_type_code AS varchar) AS cli_path_exit_reason_type_code,
    exitvs.value_no AS cli_path_exit_reason_type_no,
    exitvs.value_desc AS cli_path_exit_reason_type_name,
    CASE WHEN st.value_no='4' THEN '98175' ELSE '98176' END AS cp_complete_flag,
    CASE WHEN dis.value_no='1' THEN '98175' ELSE '98176' END AS cure_flag,
    CASE WHEN dis.value_no='2' THEN '98175' ELSE '98176' END AS improve_flag,
    CASE WHEN dis.value_no='5' THEN '98175' ELSE '98176' END AS death_flag,
    CASE WHEN dis.value_no='5' THEN ie.discharged_from_hospital_at END AS death_at,
    CASE WHEN COALESCE(x.is_del,0)=0 THEN '1' ELSE '2' END AS current_status,
    CAST(COALESCE(org.id,'1') AS varchar) AS hosp_scope_soid,
    CAST(hos.id AS varchar) AS hospital_soid,
    'WIN60' AS sys_soid,
    CAST(COALESCE(x.is_del,0) AS smallint) AS is_del,
    x.created_at AS created_at,
    x.modified_at AS modified_at,
    'WIN60' AS sys_data_source,
    '0' AS is_sync,
    CURRENT_TIMESTAMP AS local_created_at,
    CURRENT_TIMESTAMP AS local_modified_at,
    CAST(x.lake_modified_at AS varchar) AS source_table_created_at,
    CAST(CURRENT_TIMESTAMP AS varchar) AS local_table_created_at
FROM tmp.tmp_inp_qctag_cp_main k
JOIN ods_win60.cli_path_execution x ON x.cli_path_execution_id=k.business_id
JOIN ods_win60.inpatient_encounter ie ON ie.encounter_id=x.encounter_id AND ie.hospital_soid=x.hospital_soid
LEFT JOIN ods_win60.clinical_pathway p ON p.cli_path_id=x.cli_path_id AND p.hospital_soid=x.hospital_soid AND p.is_del=0
LEFT JOIN public.value_set encvs ON CAST(ie.encounter_type_code AS VARCHAR) = encvs.value_id
LEFT JOIN tmp.tmp_inp_qctag_cp_value_map st ON x.cli_path_exec_status=st.value_id_num
LEFT JOIN tmp.tmp_inp_qctag_cp_value_map exitvs ON x.cli_path_exit_reason_type_code=exitvs.value_id_num AND exitvs.code_system_id='399574072'
LEFT JOIN tmp.tmp_inp_qctag_cp_value_map dis ON ie.discharge_outcome_code=dis.value_id_num
LEFT JOIN tmp.tmp_inp_qctag_cp_org_map hos ON ie.source_hospital_area_id=hos.code_num
LEFT JOIN tmp.tmp_inp_qctag_cp_org_map org ON ie.hospital_soid=org.code_num
WHERE COALESCE(x.is_del,0)=0;

DELETE FROM public.inp_qctag_cp target
USING tmp.tmp_inp_qctag_cp_main k
WHERE target.inp_cli_path_id=CAST(k.business_id AS varchar)
  AND target.hosp_scope_soid=k.hosp_scope_soid
  AND target.sys_soid=k.sys_soid;

INSERT INTO public.inp_qctag_cp (
    inp_cli_path_id,
    inp_cli_path_no,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    inpat_enc_reg_seq_no,
    cli_path_id,
    clin_pathway_no,
    clin_pathway_name,
    inpat_cost_min,
    inpat_cost_max,
    inpat_std_days_max,
    inpat_std_days_min,
    cli_path_start_at,
    cli_path_close_at,
    cp_eligible_flag,
    cp_entry_flag,
    cp_variation_flag,
    cp_variation_qty,
    cp_exit_flag,
    cli_path_exit_reason_type_code,
    cli_path_exit_reason_type_no,
    cli_path_exit_reason_type_name,
    cp_complete_flag,
    cure_flag,
    improve_flag,
    death_flag,
    death_at,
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
    inp_cli_path_id,
    inp_cli_path_no,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    inpat_enc_reg_seq_no,
    cli_path_id,
    clin_pathway_no,
    clin_pathway_name,
    inpat_cost_min,
    inpat_cost_max,
    inpat_std_days_max,
    inpat_std_days_min,
    cli_path_start_at,
    cli_path_close_at,
    cp_eligible_flag,
    cp_entry_flag,
    cp_variation_flag,
    cp_variation_qty,
    cp_exit_flag,
    cli_path_exit_reason_type_code,
    cli_path_exit_reason_type_no,
    cli_path_exit_reason_type_name,
    cp_complete_flag,
    cure_flag,
    improve_flag,
    death_flag,
    death_at,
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
FROM tmp.tmp_inp_qctag_cp_base
;