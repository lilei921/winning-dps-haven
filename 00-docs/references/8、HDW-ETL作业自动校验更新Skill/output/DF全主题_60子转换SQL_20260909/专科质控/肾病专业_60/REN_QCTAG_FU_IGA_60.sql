-- REN_QCTAG_FU_IGA HDW ODS extraction
-- source schema ods target schema public
DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_main;

CREATE TABLE tmp.tmp_ren_qctag_fu_iga_main
(
    source_followup_id varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    source_person_id numeric,
    FOLLOWUP_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    HOSPITAL_SOID varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    SYS_SOID varchar(64)
);

INSERT INTO tmp.tmp_ren_qctag_fu_iga_main
(
    source_followup_id,
    source_encounter_id,
    source_hospital_soid,
    source_person_id,
    FOLLOWUP_ID,
    ENCOUNTER_ID,
    HOSPITAL_SOID,
    HOSP_SCOPE_SOID,
    SYS_SOID
)
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    ie.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    pp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    vr.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    sp.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON ie.encounter_id = dx.encounter_id
    AND ie.hospital_soid = dx.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    dx.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inp_cli_order_item oi
    ON ie.encounter_id = oi.encounter_id
    AND ie.hospital_soid = oi.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    oi.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.inp_emr_section_data_element de
    ON ie.encounter_id = de.encounter_id
    AND ie.hospital_soid = de.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    de.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
UNION
SELECT DISTINCT
    COALESCE(vr.record_code, pp.plan_patient_code) AS source_followup_id,
    ie.encounter_id AS source_encounter_id,
    ie.hospital_soid AS source_hospital_soid,
    ie.person_id AS source_person_id,
    COALESCE(vr.record_code, pp.plan_patient_code) AS FOLLOWUP_ID,
    CAST(ie.encounter_id AS VARCHAR) AS ENCOUNTER_ID,
    CAST(hos.id AS VARCHAR) AS HOSPITAL_SOID,
    CAST(org.id AS VARCHAR) AS HOSP_SCOPE_SOID,
    'WIN60' AS SYS_SOID
FROM ods_win60.inpatient_encounter ie
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
INNER JOIN ods_win60.chart_item_value civ
    ON ie.encounter_id = civ.encounter_id
    AND ie.hospital_soid = civ.hospital_soid
LEFT JOIN public.basedata_organization hos
    ON CAST(ie.source_hospital_area_id AS VARCHAR) = hos.code
LEFT JOIN public.basedata_organization org
    ON CAST(ie.hospital_soid AS VARCHAR) = org.code
WHERE
    civ.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

CREATE INDEX idx_tmp_ren_qctag_fu_iga_main_key ON tmp.tmp_ren_qctag_fu_iga_main(source_followup_id, source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_01_base;

CREATE TABLE tmp.tmp_ren_qctag_fu_iga_01_base
(
    source_followup_id varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    source_person_id numeric,
    FOLLOWUP_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    FOLLOWUP_AT timestamp,
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ren_qctag_fu_iga_01_base
(
    source_followup_id,
    source_encounter_id,
    source_hospital_soid,
    source_person_id,
    FOLLOWUP_ID,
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
    DEPT_ID,
    DEPT_NO,
    DEPT_NAME,
    FOLLOWUP_AT,
    CURRENT_STATUS,
    HOSPITAL_AREA_ID,
    HOSPITAL_AREA_NO,
    HOSP_SCOPE_SOID,
    HOSPITAL_SOID,
    SYS_SOID,
    IS_DEL,
    CREATED_AT,
    SOURCE_TABLE_CREATED_AT
)
SELECT
    m.source_followup_id,
    m.source_encounter_id,
    m.source_hospital_soid,
    m.source_person_id,
    m.FOLLOWUP_ID,
    m.ENCOUNTER_ID,
    CAST(ie.encounter_type_code AS VARCHAR) AS ENCOUNTER_TYPE_CODE,
    enc_type_vs.value_no AS ENCOUNTER_TYPE_NO,
    enc_type_vs.value_desc AS ENCOUNTER_TYPE_NAME,
    CAST(ie.person_id AS VARCHAR) AS PERSON_ID,
    ie.full_name AS FULL_NAME,
    ie.birth_date AS BIRTH_DATE,
    CAST(ie.gender_code AS VARCHAR) AS GENDER_CODE,
    gender_vs.value_no AS GENDER_NO,
    gender_vs.value_desc AS GENDER_NAME,
    CAST(ie.current_dept_id AS VARCHAR) AS DEPT_ID,
    ie.current_dept_no AS DEPT_NO,
    ie.current_dept_name AS DEPT_NAME,
    COALESCE(vr.visit_date::TIMESTAMP, pp.actual_visit_date, pp.visit_date::TIMESTAMP) AS FOLLOWUP_AT,
    CAST(COALESCE(vr.exec_status, pp.exec_status) AS VARCHAR) AS CURRENT_STATUS,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_ID,
    CAST(ie.source_hospital_area_id AS VARCHAR) AS HOSPITAL_AREA_NO,
    m.HOSP_SCOPE_SOID,
    m.HOSPITAL_SOID,
    m.SYS_SOID,
    COALESCE(vr.is_delete, pp.is_delete, sp.is_delete, 0) AS IS_DEL,
    COALESCE(vr.create_time, pp.create_time, sp.create_time) AS CREATED_AT,
    TO_CHAR(COALESCE(vr.create_time, pp.create_time, sp.create_time), 'YYYY-MM-DD HH24:MI:SS') AS SOURCE_TABLE_CREATED_AT
FROM tmp.tmp_ren_qctag_fu_iga_main m
INNER JOIN ods_win60.inpatient_encounter ie
    ON m.source_encounter_id = ie.encounter_id
    AND m.source_hospital_soid = ie.hospital_soid
INNER JOIN ods_sf.p_visit_plan_patient pp
    ON pp.biz_patid = ie.biz_role_id
LEFT JOIN ods_sf.p_visit_record vr
    ON pp.plan_patient_code = vr.biz_code
LEFT JOIN ods_sf.p_specialized_plan sp
    ON pp.plan_code = sp.plan_code
LEFT JOIN public.value_set enc_type_vs
    ON CAST(ie.encounter_type_code AS VARCHAR) = enc_type_vs.value_id
LEFT JOIN public.value_set gender_vs
    ON CAST(ie.gender_code AS VARCHAR) = gender_vs.value_id
WHERE
    m.source_followup_id = COALESCE(vr.record_code, pp.plan_patient_code)
;

CREATE INDEX idx_tmp_ren_qctag_fu_iga_01_key ON tmp.tmp_ren_qctag_fu_iga_01_base(source_followup_id, source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_02_dx;

CREATE TABLE tmp.tmp_ren_qctag_fu_iga_02_dx
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    IGA_MAIN_DX_FLAG varchar(8)
);

INSERT INTO tmp.tmp_ren_qctag_fu_iga_02_dx
(
    source_encounter_id,
    source_hospital_soid,
    IGA_MAIN_DX_FLAG
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    CASE WHEN MAX(CASE WHEN dx.diagnosis_pri_sec_code = 98451 AND (CAST(dx.diagnosis_code AS VARCHAR) LIKE 'N02.2%' OR CAST(dx.diagnosis_no AS VARCHAR) LIKE 'N02.2%' OR dx.diagnosis_desc LIKE '%IgA%' OR dx.diagnosis_desc LIKE '%免疫球蛋白A%') THEN 1 ELSE 0 END) = 1 THEN '98175' ELSE '98176' END AS IGA_MAIN_DX_FLAG
FROM tmp.tmp_ren_qctag_fu_iga_main m
INNER JOIN ods_win60.inp_patient_enc_diagnosis dx
    ON m.source_encounter_id = dx.encounter_id
    AND m.source_hospital_soid = dx.hospital_soid
WHERE
    COALESCE(dx.lake_del_flag, dx.is_del, 0) = 0
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_fu_iga_02_key ON tmp.tmp_ren_qctag_fu_iga_02_dx(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_03_treat;

CREATE TABLE tmp.tmp_ren_qctag_fu_iga_03_treat
(
    source_encounter_id numeric,
    source_hospital_soid numeric,
    THPY_STRT_AT timestamp
);

INSERT INTO tmp.tmp_ren_qctag_fu_iga_03_treat
(
    source_encounter_id,
    source_hospital_soid,
    THPY_STRT_AT
)
SELECT
    m.source_encounter_id,
    m.source_hospital_soid,
    MIN(oi.created_at) AS THPY_STRT_AT
FROM tmp.tmp_ren_qctag_fu_iga_main m
INNER JOIN ods_win60.inp_cli_order_item oi
    ON m.source_encounter_id = oi.encounter_id
    AND m.source_hospital_soid = oi.hospital_soid
WHERE
    COALESCE(oi.lake_del_flag, oi.is_del, 0) = 0
    AND COALESCE(oi.order_item_content, '') ~ '(普利|沙坦|ACEI|ARB|激素|泼尼松|甲泼尼龙|环磷酰胺|他克莫司|环孢素|吗替麦考酚|免疫抑制)'
GROUP BY
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_fu_iga_03_key ON tmp.tmp_ren_qctag_fu_iga_03_treat(source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_04_obs_source;

CREATE TABLE tmp.tmp_ren_qctag_fu_iga_04_obs_source
(
    source_followup_id varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    record_at timestamp,
    item_name varchar(256),
    item_num numeric(18,4),
    item_text varchar(4000)
);

INSERT INTO tmp.tmp_ren_qctag_fu_iga_04_obs_source
(
    source_followup_id,
    source_encounter_id,
    source_hospital_soid,
    record_at,
    item_name,
    item_num,
    item_text
)
SELECT
    m.source_followup_id,
    m.source_encounter_id,
    m.source_hospital_soid,
    civ.chart_main_at AS record_at,
    civ.chart_item_name AS item_name,
    civ.number_value AS item_num,
    COALESCE(civ.string_value, civ.chart_item_value_content, civ.chart_item_value_custom_desc) AS item_text
FROM tmp.tmp_ren_qctag_fu_iga_main m
INNER JOIN ods_win60.chart_item_value civ
    ON m.source_encounter_id = civ.encounter_id
    AND m.source_hospital_soid = civ.hospital_soid
WHERE
    COALESCE(civ.lake_del_flag, civ.is_del, 0) = 0
UNION ALL
SELECT
    m.source_followup_id,
    m.source_encounter_id,
    m.source_hospital_soid,
    COALESCE(de.data_element_value_date, de.created_at) AS record_at,
    de.inp_emr_data_element_name AS item_name,
    de.data_element_value_num AS item_num,
    COALESCE(de.data_element_value_desc, de.inp_emr_data_element_value) AS item_text
FROM tmp.tmp_ren_qctag_fu_iga_main m
INNER JOIN ods_win60.inp_emr_section_data_element de
    ON m.source_encounter_id = de.encounter_id
    AND m.source_hospital_soid = de.hospital_soid
WHERE
    COALESCE(de.lake_del_flag, de.is_del, 0) = 0
;

CREATE INDEX idx_tmp_ren_qctag_fu_iga_04_obs_source_key ON tmp.tmp_ren_qctag_fu_iga_04_obs_source(source_followup_id, source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_04_value;

CREATE TABLE tmp.tmp_ren_qctag_fu_iga_04_value
(
    source_followup_id varchar(64),
    source_encounter_id numeric,
    source_hospital_soid numeric,
    SBP numeric(3),
    DBP numeric(3),
    BSL_CREA_UMOL numeric(9,2),
    FU_CREA_UMOL numeric(9,2),
    FU_24H_URP_G numeric(9,2),
    IGA_FU_DONE_FLAG varchar(8),
    IGA_BP_CTRL_FLAG varchar(8),
    IGA_REN_WORSEN_FLAG varchar(8),
    IGA_PROT_LT1G_FLAG varchar(8)
);

INSERT INTO tmp.tmp_ren_qctag_fu_iga_04_value
(
    source_followup_id,
    source_encounter_id,
    source_hospital_soid,
    SBP,
    DBP,
    BSL_CREA_UMOL,
    FU_CREA_UMOL,
    FU_24H_URP_G,
    IGA_FU_DONE_FLAG,
    IGA_BP_CTRL_FLAG,
    IGA_REN_WORSEN_FLAG,
    IGA_PROT_LT1G_FLAG
)
SELECT
    m.source_followup_id,
    m.source_encounter_id,
    m.source_hospital_soid,
    MAX(CASE WHEN obs.item_name ~ '(收缩压|SBP)' THEN obs.item_num END) AS SBP,
    MAX(CASE WHEN obs.item_name ~ '(舒张压|DBP)' THEN obs.item_num END) AS DBP,
    MAX(CASE WHEN obs.item_name ~ '(基线肌酐|入院肌酐|肌酐|CREA|Cr)' AND obs.record_at <= base.FOLLOWUP_AT THEN obs.item_num END) AS BSL_CREA_UMOL,
    MAX(CASE WHEN obs.item_name ~ '(随访肌酐|肌酐|CREA|Cr)' AND obs.record_at >= base.FOLLOWUP_AT THEN obs.item_num END) AS FU_CREA_UMOL,
    MAX(CASE WHEN obs.item_name ~ '(24小时尿蛋白|24h尿蛋白|尿蛋白定量)' AND obs.record_at >= base.FOLLOWUP_AT THEN obs.item_num END) AS FU_24H_URP_G,
    '98175' AS IGA_FU_DONE_FLAG,
    CASE WHEN MAX(CASE WHEN obs.item_name ~ '(收缩压|SBP)' THEN obs.item_num END) < 130
        AND MAX(CASE WHEN obs.item_name ~ '(舒张压|DBP)' THEN obs.item_num END) < 80 THEN '98175' ELSE '98176' END AS IGA_BP_CTRL_FLAG,
    CASE WHEN MAX(CASE WHEN obs.item_name ~ '(随访肌酐|肌酐|CREA|Cr)' AND obs.record_at >= base.FOLLOWUP_AT THEN obs.item_num END) >=
        MAX(CASE WHEN obs.item_name ~ '(基线肌酐|入院肌酐|肌酐|CREA|Cr)' AND obs.record_at <= base.FOLLOWUP_AT THEN obs.item_num END) * 2
        OR MAX(CASE WHEN COALESCE(obs.item_text, '') ~ '(肾功能恶化|肌酐倍增|进展至透析|终末期肾病)' THEN 1 ELSE 0 END) = 1
        THEN '98175' ELSE '98176' END AS IGA_REN_WORSEN_FLAG,
    CASE WHEN MAX(CASE WHEN obs.item_name ~ '(24小时尿蛋白|24h尿蛋白|尿蛋白定量)' AND obs.record_at >= base.FOLLOWUP_AT THEN obs.item_num END) < 1
        OR MAX(CASE WHEN COALESCE(obs.item_text, '') ~ '(尿蛋白.*小于.*1|尿蛋白.*<.*1)' THEN 1 ELSE 0 END) = 1
        THEN '98175' ELSE '98176' END AS IGA_PROT_LT1G_FLAG
FROM tmp.tmp_ren_qctag_fu_iga_main m
INNER JOIN tmp.tmp_ren_qctag_fu_iga_01_base base
    ON m.source_followup_id = base.source_followup_id
    AND m.source_encounter_id = base.source_encounter_id
    AND m.source_hospital_soid = base.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_04_obs_source obs
    ON m.source_followup_id = obs.source_followup_id
    AND m.source_encounter_id = obs.source_encounter_id
    AND m.source_hospital_soid = obs.source_hospital_soid
GROUP BY
    m.source_followup_id,
    m.source_encounter_id,
    m.source_hospital_soid
;

CREATE INDEX idx_tmp_ren_qctag_fu_iga_04_key ON tmp.tmp_ren_qctag_fu_iga_04_value(source_followup_id, source_encounter_id, source_hospital_soid);

DROP TABLE IF EXISTS tmp.tmp_ren_qctag_fu_iga_99_final;

CREATE TABLE tmp.tmp_ren_qctag_fu_iga_99_final
(
    FOLLOWUP_ID varchar(64),
    ENCOUNTER_ID varchar(64),
    ENCOUNTER_TYPE_CODE varchar(64),
    ENCOUNTER_TYPE_NO varchar(64),
    ENCOUNTER_TYPE_NAME varchar(128),
    PERSON_ID varchar(64),
    FULL_NAME varchar(128),
    BIRTH_DATE date,
    GENDER_CODE varchar(64),
    GENDER_NO varchar(64),
    GENDER_NAME varchar(128),
    DEPT_ID varchar(64),
    DEPT_NO varchar(32),
    DEPT_NAME varchar(64),
    IGA_MAIN_DX_FLAG varchar(8),
    FOLLOWUP_AT timestamp,
    THPY_STRT_AT timestamp,
    SBP numeric(3),
    DBP numeric(3),
    BSL_CREA_UMOL numeric(9,2),
    FU_CREA_UMOL numeric(9,2),
    FU_24H_URP_G numeric(9,2),
    IGA_FU_DONE_FLAG varchar(8),
    IGA_BP_CTRL_FLAG varchar(8),
    IGA_REN_WORSEN_FLAG varchar(8),
    IGA_PROT_LT1G_FLAG varchar(8),
    CURRENT_STATUS varchar(64),
    HOSPITAL_AREA_ID varchar(64),
    HOSPITAL_AREA_NO varchar(64),
    HOSP_SCOPE_SOID varchar(64),
    HOSPITAL_SOID varchar(64),
    SYS_SOID varchar(64),
    IS_DEL smallint,
    CREATED_AT timestamp,
    MODIFIED_AT timestamp,
    SYS_DATA_SOURCE varchar(32),
    IS_SYNC varchar(8),
    LOCAL_CREATED_AT timestamp,
    LOCAL_MODIFIED_AT timestamp,
    SOURCE_TABLE_CREATED_AT varchar(64),
    LOCAL_TABLE_CREATED_AT varchar(64)
);

INSERT INTO tmp.tmp_ren_qctag_fu_iga_99_final
(
    FOLLOWUP_ID, -- 随访ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    FOLLOWUP_AT, -- FOLLOWUP_AT
    THPY_STRT_AT, -- 治疗开始时间
    SBP, -- 收缩压
    DBP, -- 舒张压
    BSL_CREA_UMOL, -- 基线肌酐
    FU_CREA_UMOL, -- 随访肌酐
    FU_24H_URP_G, -- 随访24小时尿蛋白
    IGA_FU_DONE_FLAG, -- IgA肾病随访完成标志
    IGA_BP_CTRL_FLAG, -- IgA肾病血压控制达标标志
    IGA_REN_WORSEN_FLAG, -- IgA肾病肾功能恶化标志
    IGA_PROT_LT1G_FLAG, -- IgA肾病尿蛋白小于1g标志
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 院区SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    base.FOLLOWUP_ID, -- 随访ID
    base.ENCOUNTER_ID, -- 就诊ID
    base.ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    base.ENCOUNTER_TYPE_NO, -- 就诊类型编号
    base.ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    base.PERSON_ID, -- 患者ID
    base.FULL_NAME, -- 患者姓名
    base.BIRTH_DATE, -- 出生日期
    base.GENDER_CODE, -- 性别代码
    base.GENDER_NO, -- 性别编号
    base.GENDER_NAME, -- 性别名称
    base.DEPT_ID, -- 科室ID
    base.DEPT_NO, -- 科室编号
    base.DEPT_NAME, -- 科室名称
    COALESCE(dx.IGA_MAIN_DX_FLAG, '98176') AS IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    base.FOLLOWUP_AT, -- FOLLOWUP_AT
    treat.THPY_STRT_AT, -- 治疗开始时间
    val.SBP, -- 收缩压
    val.DBP, -- 舒张压
    val.BSL_CREA_UMOL, -- 基线肌酐
    val.FU_CREA_UMOL, -- 随访肌酐
    val.FU_24H_URP_G, -- 随访24小时尿蛋白
    COALESCE(val.IGA_FU_DONE_FLAG, '98176') AS IGA_FU_DONE_FLAG, -- IgA肾病随访完成标志
    COALESCE(val.IGA_BP_CTRL_FLAG, '98176') AS IGA_BP_CTRL_FLAG, -- IgA肾病血压控制达标标志
    COALESCE(val.IGA_REN_WORSEN_FLAG, '98176') AS IGA_REN_WORSEN_FLAG, -- IgA肾病肾功能恶化标志
    COALESCE(val.IGA_PROT_LT1G_FLAG, '98176') AS IGA_PROT_LT1G_FLAG, -- IgA肾病尿蛋白小于1g标志
    base.CURRENT_STATUS, -- 当前状态
    base.HOSPITAL_AREA_ID, -- 院区ID
    base.HOSPITAL_AREA_NO, -- 院区编号
    base.HOSP_SCOPE_SOID, -- 医疗机构SOID
    base.HOSPITAL_SOID, -- 院区SOID
    base.SYS_SOID, -- 系统SOID
    base.IS_DEL, -- 删除标志
    base.CREATED_AT, -- 创建时间
    CLOCK_TIMESTAMP() AS MODIFIED_AT, -- 修改时间
    'WIN60' AS SYS_DATA_SOURCE, -- 系统数据来源
    '0' AS IS_SYNC, -- 同步标志
    CLOCK_TIMESTAMP() AS LOCAL_CREATED_AT, -- 本地创建时间
    CLOCK_TIMESTAMP() AS LOCAL_MODIFIED_AT, -- 本地修改时间
    base.SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    TO_CHAR(CLOCK_TIMESTAMP(), 'YYYY-MM-DD HH24:MI:SS') AS LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ren_qctag_fu_iga_01_base base
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_02_dx dx
    ON base.source_encounter_id = dx.source_encounter_id
    AND base.source_hospital_soid = dx.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_03_treat treat
    ON base.source_encounter_id = treat.source_encounter_id
    AND base.source_hospital_soid = treat.source_hospital_soid
LEFT JOIN tmp.tmp_ren_qctag_fu_iga_04_value val
    ON base.source_followup_id = val.source_followup_id
    AND base.source_encounter_id = val.source_encounter_id
    AND base.source_hospital_soid = val.source_hospital_soid
WHERE
    COALESCE(dx.IGA_MAIN_DX_FLAG, '98176') = '98175'
;

DELETE FROM public.REN_QCTAG_FU_IGA t
USING tmp.tmp_ren_qctag_fu_iga_99_final f
WHERE
    t.FOLLOWUP_ID = f.FOLLOWUP_ID
    AND t.SYS_SOID = f.SYS_SOID
    AND t.HOSP_SCOPE_SOID = f.HOSP_SCOPE_SOID
;

INSERT INTO public.REN_QCTAG_FU_IGA
(
    FOLLOWUP_ID, -- 随访ID
    ENCOUNTER_ID, -- 就诊ID
    ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    ENCOUNTER_TYPE_NO, -- 就诊类型编号
    ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    PERSON_ID, -- 患者ID
    FULL_NAME, -- 患者姓名
    BIRTH_DATE, -- 出生日期
    GENDER_CODE, -- 性别代码
    GENDER_NO, -- 性别编号
    GENDER_NAME, -- 性别名称
    DEPT_ID, -- 科室ID
    DEPT_NO, -- 科室编号
    DEPT_NAME, -- 科室名称
    IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    FOLLOWUP_AT, -- FOLLOWUP_AT
    THPY_STRT_AT, -- 治疗开始时间
    SBP, -- 收缩压
    DBP, -- 舒张压
    BSL_CREA_UMOL, -- 基线肌酐
    FU_CREA_UMOL, -- 随访肌酐
    FU_24H_URP_G, -- 随访24小时尿蛋白
    IGA_FU_DONE_FLAG, -- IgA肾病随访完成标志
    IGA_BP_CTRL_FLAG, -- IgA肾病血压控制达标标志
    IGA_REN_WORSEN_FLAG, -- IgA肾病肾功能恶化标志
    IGA_PROT_LT1G_FLAG, -- IgA肾病尿蛋白小于1g标志
    CURRENT_STATUS, -- 当前状态
    HOSPITAL_AREA_ID, -- 院区ID
    HOSPITAL_AREA_NO, -- 院区编号
    HOSP_SCOPE_SOID, -- 医疗机构SOID
    HOSPITAL_SOID, -- 院区SOID
    SYS_SOID, -- 系统SOID
    IS_DEL, -- 删除标志
    CREATED_AT, -- 创建时间
    MODIFIED_AT, -- 修改时间
    SYS_DATA_SOURCE, -- 系统数据来源
    IS_SYNC, -- 同步标志
    LOCAL_CREATED_AT, -- 本地创建时间
    LOCAL_MODIFIED_AT, -- 本地修改时间
    SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    LOCAL_TABLE_CREATED_AT -- 本地表创建时间
)
SELECT
    f.FOLLOWUP_ID, -- 随访ID
    f.ENCOUNTER_ID, -- 就诊ID
    f.ENCOUNTER_TYPE_CODE, -- 就诊类型代码
    f.ENCOUNTER_TYPE_NO, -- 就诊类型编号
    f.ENCOUNTER_TYPE_NAME, -- 就诊类型名称
    f.PERSON_ID, -- 患者ID
    f.FULL_NAME, -- 患者姓名
    f.BIRTH_DATE, -- 出生日期
    f.GENDER_CODE, -- 性别代码
    f.GENDER_NO, -- 性别编号
    f.GENDER_NAME, -- 性别名称
    f.DEPT_ID, -- 科室ID
    f.DEPT_NO, -- 科室编号
    f.DEPT_NAME, -- 科室名称
    f.IGA_MAIN_DX_FLAG, -- IgA肾病主诊断标志
    f.FOLLOWUP_AT, -- FOLLOWUP_AT
    f.THPY_STRT_AT, -- 治疗开始时间
    f.SBP, -- 收缩压
    f.DBP, -- 舒张压
    f.BSL_CREA_UMOL, -- 基线肌酐
    f.FU_CREA_UMOL, -- 随访肌酐
    f.FU_24H_URP_G, -- 随访24小时尿蛋白
    f.IGA_FU_DONE_FLAG, -- IgA肾病随访完成标志
    f.IGA_BP_CTRL_FLAG, -- IgA肾病血压控制达标标志
    f.IGA_REN_WORSEN_FLAG, -- IgA肾病肾功能恶化标志
    f.IGA_PROT_LT1G_FLAG, -- IgA肾病尿蛋白小于1g标志
    f.CURRENT_STATUS, -- 当前状态
    f.HOSPITAL_AREA_ID, -- 院区ID
    f.HOSPITAL_AREA_NO, -- 院区编号
    f.HOSP_SCOPE_SOID, -- 医疗机构SOID
    f.HOSPITAL_SOID, -- 院区SOID
    f.SYS_SOID, -- 系统SOID
    f.IS_DEL, -- 删除标志
    f.CREATED_AT, -- 创建时间
    f.MODIFIED_AT, -- 修改时间
    f.SYS_DATA_SOURCE, -- 系统数据来源
    f.IS_SYNC, -- 同步标志
    f.LOCAL_CREATED_AT, -- 本地创建时间
    f.LOCAL_MODIFIED_AT, -- 本地修改时间
    f.SOURCE_TABLE_CREATED_AT, -- 源表创建时间
    f.LOCAL_TABLE_CREATED_AT -- 本地表创建时间
FROM tmp.tmp_ren_qctag_fu_iga_99_final f
;

