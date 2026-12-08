-- ============================================================
-- NIS_QCTAG_HAI_REC 护理专业质控 HDW 抽取脚本
-- 目标表：public.nis_qctag_hai_rec
-- 源库：按 ods_table_manifest.md 和 source-schema-routing.md 路由
-- 目标库：public
-- 规则：使用 tmp.tmp_nis_qctag_hai_rec_main 捕获增量主键，使用 tmp.tmp_nis_qctag_hai_rec_final 暂存目标数据，最终按主键删除后插入
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_main;

CREATE TABLE tmp.tmp_nis_qctag_hai_rec_main
(
    nis_hai_rec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hai_rec_main
(
    nis_hai_rec_id,
    sys_soid,
    hosp_scope_soid
)
SELECT DISTINCT
    f.nis_hai_rec_id,
    f.sys_soid,
    f.hosp_scope_soid
FROM (
SELECT
    t.infect_id AS nis_hai_rec_id,
    'WN_NIS' AS sys_soid,
    bop.id AS hosp_scope_soid,
    t.lake_modified_at AS lake_modified_at
FROM (
SELECT
    infect_id,
    inpatient_id,
    baby_id,
    inhospital_id,
    patient_name,
    dept_code,
    dept_name,
    ward_code,
    ward_name,
    infect_type,
    infect_at,
    diag_name,
    hosp_code,
    lake_modified_at,
    lake_del_flag,
    CASE WHEN infect_type LIKE '%导尿管相关%' OR infect_type LIKE '%尿路感染%' THEN '98175' ELSE '98176' END AS cauti_flag,
    CASE WHEN infect_type LIKE '%CVC相关%' OR infect_type LIKE '%CVC%' THEN '98175' ELSE '98176' END AS clabsi_cvc_flag,
    CASE WHEN infect_type LIKE '%PICC相关%' OR infect_type LIKE '%PICC%' THEN '98175' ELSE '98176' END AS clabsi_picc_flag,
    CASE WHEN infect_type LIKE '%呼吸机相关%' OR infect_type LIKE '%VAP%' THEN '98175' ELSE '98176' END AS vap_flag,
    CASE
        WHEN infect_type LIKE '%导尿管相关%' THEN '399760398'
        WHEN infect_type LIKE '%CVC相关%' THEN '399760394'
        WHEN infect_type LIKE '%PICC相关%' THEN '399760394'
        WHEN infect_type LIKE '%呼吸机相关%' THEN '399760397'
        WHEN infect_type LIKE '%伤口感染%' THEN '399760396'
        WHEN infect_type LIKE '%局部感染%' THEN '399760395'
        ELSE '399760393'
    END AS infection_type_code,
    CASE
        WHEN infect_type LIKE '%导尿管相关%' THEN 'CAUTI'
        WHEN infect_type LIKE '%CVC相关%' THEN 'CLABSI_CVC'
        WHEN infect_type LIKE '%PICC相关%' THEN 'CLABSI_PICC'
        WHEN infect_type LIKE '%呼吸机相关%' THEN 'VAP'
        WHEN infect_type LIKE '%伤口感染%' THEN 'WOUND'
        WHEN infect_type LIKE '%局部感染%' THEN 'LOCAL'
        ELSE 'OTHER'
    END AS infection_type_no,
    infect_type AS infection_type_name
FROM ods_nms.nsqi_biz_patient_infect_info
WHERE lake_del_flag = 0
) t
INNER JOIN public.basedata_organization bop ON t.hosp_code = bop.code AND bop.is_del = '0'
) f
WHERE f.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_final;

CREATE TABLE tmp.tmp_nis_qctag_hai_rec_final
(
    nis_hai_rec_id varchar(64),
    report_fill_main_id varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    ward_id varchar(64),
    ward_no varchar(32),
    ward_name varchar(64),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    infection_at timestamp,
    infection_site varchar(256),
    infection_type_code varchar(64),
    infection_type_no varchar(64),
    infection_type_name varchar(128),
    reported_flag varchar(8),
    cauti_flag varchar(8),
    clabsi_cvc_flag varchar(8),
    clabsi_picc_flag varchar(8),
    vap_flag varchar(8),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    local_table_created_at varchar(64),
    source_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_nis_qctag_hai_rec_final
(
    nis_hai_rec_id,
    report_fill_main_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    infection_at,
    infection_site,
    infection_type_code,
    infection_type_no,
    infection_type_name,
    reported_flag,
    cauti_flag,
    clabsi_cvc_flag,
    clabsi_picc_flag,
    vap_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
    source_table_created_at
)
SELECT
    f.nis_hai_rec_id,
    f.report_fill_main_id,
    f.person_id,
    f.encounter_id,
    f.encounter_type_code,
    f.encounter_type_no,
    f.encounter_type_name,
    f.ward_id,
    f.ward_no,
    f.ward_name,
    f.dept_id,
    f.dept_no,
    f.dept_name,
    f.infection_at,
    f.infection_site,
    f.infection_type_code,
    f.infection_type_no,
    f.infection_type_name,
    f.reported_flag,
    f.cauti_flag,
    f.clabsi_cvc_flag,
    f.clabsi_picc_flag,
    f.vap_flag,
    f.current_status,
    f.hosp_scope_soid,
    f.hospital_soid,
    f.sys_soid,
    f.is_del,
    f.created_at,
    f.modified_at,
    f.local_table_created_at,
    f.source_table_created_at
FROM (
SELECT
    t.infect_id AS nis_hai_rec_id,
    t.infect_id AS report_fill_main_id,
    COALESCE(t.inpatient_id, '') AS person_id,
    COALESCE(t.inhospital_id, '') AS encounter_id,
    (SELECT vs.value_id FROM public.value_set vs WHERE vs.code_system_id = '97746' AND vs.value_no = '4' LIMIT 1) AS encounter_type_code,
    '4' AS encounter_type_no,
    '住院' AS encounter_type_name,
    t.ward_code AS ward_id,
    COALESCE(t.ward_code, '') AS ward_no,
    COALESCE(t.ward_name, '') AS ward_name,
    t.dept_code AS dept_id,
    COALESCE(t.dept_code, '') AS dept_no,
    COALESCE(t.dept_name, '') AS dept_name,
    t.infect_at AS infection_at,
    t.diag_name AS infection_site,
    t.infection_type_code AS infection_type_code,
    t.infection_type_no AS infection_type_no,
    COALESCE(t.infection_type_name, '') AS infection_type_name,
    '98175' AS reported_flag,
    t.cauti_flag AS cauti_flag,
    t.clabsi_cvc_flag AS clabsi_cvc_flag,
    t.clabsi_picc_flag AS clabsi_picc_flag,
    t.vap_flag AS vap_flag,
    '1' AS current_status,
    bop.id AS hosp_scope_soid,
    bop.id AS hospital_soid,
    'WN_NIS' AS sys_soid,
    COALESCE(t.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    CURRENT_TIMESTAMP AS local_table_created_at,
    t.lake_modified_at AS source_table_created_at
FROM (
SELECT
    infect_id,
    inpatient_id,
    baby_id,
    inhospital_id,
    patient_name,
    dept_code,
    dept_name,
    ward_code,
    ward_name,
    infect_type,
    infect_at,
    diag_name,
    hosp_code,
    lake_modified_at,
    lake_del_flag,
    CASE WHEN infect_type LIKE '%导尿管相关%' OR infect_type LIKE '%尿路感染%' THEN '98175' ELSE '98176' END AS cauti_flag,
    CASE WHEN infect_type LIKE '%CVC相关%' OR infect_type LIKE '%CVC%' THEN '98175' ELSE '98176' END AS clabsi_cvc_flag,
    CASE WHEN infect_type LIKE '%PICC相关%' OR infect_type LIKE '%PICC%' THEN '98175' ELSE '98176' END AS clabsi_picc_flag,
    CASE WHEN infect_type LIKE '%呼吸机相关%' OR infect_type LIKE '%VAP%' THEN '98175' ELSE '98176' END AS vap_flag,
    CASE
        WHEN infect_type LIKE '%导尿管相关%' THEN '399760398'
        WHEN infect_type LIKE '%CVC相关%' THEN '399760394'
        WHEN infect_type LIKE '%PICC相关%' THEN '399760394'
        WHEN infect_type LIKE '%呼吸机相关%' THEN '399760397'
        WHEN infect_type LIKE '%伤口感染%' THEN '399760396'
        WHEN infect_type LIKE '%局部感染%' THEN '399760395'
        ELSE '399760393'
    END AS infection_type_code,
    CASE
        WHEN infect_type LIKE '%导尿管相关%' THEN 'CAUTI'
        WHEN infect_type LIKE '%CVC相关%' THEN 'CLABSI_CVC'
        WHEN infect_type LIKE '%PICC相关%' THEN 'CLABSI_PICC'
        WHEN infect_type LIKE '%呼吸机相关%' THEN 'VAP'
        WHEN infect_type LIKE '%伤口感染%' THEN 'WOUND'
        WHEN infect_type LIKE '%局部感染%' THEN 'LOCAL'
        ELSE 'OTHER'
    END AS infection_type_no,
    infect_type AS infection_type_name
FROM ods_nms.nsqi_biz_patient_infect_info
WHERE lake_del_flag = 0
) t
INNER JOIN public.basedata_organization bop ON t.hosp_code = bop.code AND bop.is_del = '0'
) f
INNER JOIN tmp.tmp_nis_qctag_hai_rec_main m
    ON f.nis_hai_rec_id = m.nis_hai_rec_id
        AND f.sys_soid = m.sys_soid
        AND f.hosp_scope_soid = m.hosp_scope_soid
;

DELETE FROM public.nis_qctag_hai_rec t
USING tmp.tmp_nis_qctag_hai_rec_main m
WHERE
    t.nis_hai_rec_id = m.nis_hai_rec_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.nis_qctag_hai_rec
(
    nis_hai_rec_id,
    report_fill_main_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    ward_id,
    ward_no,
    ward_name,
    dept_id,
    dept_no,
    dept_name,
    infection_at,
    infection_site,
    infection_type_code,
    infection_type_no,
    infection_type_name,
    reported_flag,
    cauti_flag,
    clabsi_cvc_flag,
    clabsi_picc_flag,
    vap_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
    source_table_created_at
)
SELECT
    DISTINCT ON (f.nis_hai_rec_id, f.sys_soid, f.hosp_scope_soid)
    f.nis_hai_rec_id AS nis_hai_rec_id,
    f.report_fill_main_id AS report_fill_main_id,
    f.person_id AS person_id,
    f.encounter_id AS encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.ward_id AS ward_id,
    f.ward_no AS ward_no,
    f.ward_name AS ward_name,
    f.dept_id AS dept_id,
    f.dept_no AS dept_no,
    f.dept_name AS dept_name,
    f.infection_at AS infection_at,
    f.infection_site AS infection_site,
    f.infection_type_code AS infection_type_code,
    f.infection_type_no AS infection_type_no,
    f.infection_type_name AS infection_type_name,
    f.reported_flag AS reported_flag,
    f.cauti_flag AS cauti_flag,
    f.clabsi_cvc_flag AS clabsi_cvc_flag,
    f.clabsi_picc_flag AS clabsi_picc_flag,
    f.vap_flag AS vap_flag,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.local_table_created_at AS local_table_created_at,
    f.source_table_created_at AS source_table_created_at
FROM tmp.tmp_nis_qctag_hai_rec_final f
INNER JOIN tmp.tmp_nis_qctag_hai_rec_main m
    ON f.nis_hai_rec_id = m.nis_hai_rec_id
        AND f.sys_soid = m.sys_soid
        AND f.hosp_scope_soid = m.hosp_scope_soid
ORDER BY
    f.nis_hai_rec_id, f.sys_soid, f.hosp_scope_soid
;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_main;

