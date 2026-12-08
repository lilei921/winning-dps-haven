-- ============================================================
-- NIS_QCTAG_HAI_REC 护理专项_院内感染 HDW 抽取脚本
-- 目标表: public.nis_qctag_hai_rec
-- 主键: nis_hai_rec_id, sys_soid, hosp_scope_soid
-- 数据源: ods_nms.nsqi_biz_patient_infect_info
-- 规则: 主临时表捕获增量(lake_modified_at >= ${TIMESTAMP})；flag 98175=是/98176=否。
--       CAUTI/CLABSI_CVC/CLABSI_PICC/VAP 按感染类型关键词判定；就诊类型经 value_set 转换。
-- ============================================================
-- ========== 01 主键增量捕获 ==========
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
    t.infect_id AS nis_hai_rec_id,
    'WN_NIS' AS sys_soid,
    org.id AS hosp_scope_soid
FROM ods_nms.nsqi_biz_patient_infect_info t
INNER JOIN public.basedata_organization org
    ON t.hosp_code = org.code
    AND org.is_del = '0'
WHERE COALESCE(t.lake_del_flag, 0) = 0
  AND t.lake_modified_at >= ${TIMESTAMP}
;

CREATE INDEX idx_tmp_nis_qctag_hai_rec_main_key ON tmp.tmp_nis_qctag_hai_rec_main(nis_hai_rec_id, sys_soid, hosp_scope_soid);

-- ========== 01 业务宽表（从 main 驱动） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_01_base;

CREATE TABLE tmp.tmp_nis_qctag_hai_rec_01_base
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

INSERT INTO tmp.tmp_nis_qctag_hai_rec_01_base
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
    t.infect_id AS nis_hai_rec_id,
    t.infect_id AS report_fill_main_id,
    COALESCE(t.inpatient_id, '') AS person_id,
    COALESCE(t.inhospital_id, '') AS encounter_id,
    '145235' AS encounter_type_code,
    NULLIF('', '') AS encounter_type_no,
    NULLIF('', '') AS encounter_type_name,
    t.ward_code AS ward_id,
    COALESCE(t.ward_code, '') AS ward_no,
    COALESCE(t.ward_name, '') AS ward_name,
    t.dept_code AS dept_id,
    COALESCE(t.dept_code, '') AS dept_no,
    COALESCE(t.dept_name, '') AS dept_name,
    t.infect_at AS infection_at,
    t.diag_name AS infection_site,
    CASE
        WHEN t.infect_type LIKE '%导尿管相关%' THEN '399760398'
        WHEN t.infect_type LIKE '%CVC相关%' THEN '399760394'
        WHEN t.infect_type LIKE '%PICC相关%' THEN '399760394'
        WHEN t.infect_type LIKE '%呼吸机相关%' THEN '399760397'
        WHEN t.infect_type LIKE '%伤口感染%' THEN '399760396'
        WHEN t.infect_type LIKE '%局部感染%' THEN '399760395'
        ELSE '399760393'
    END AS infection_type_code,
    CASE
        WHEN t.infect_type LIKE '%导尿管相关%' THEN 'CAUTI'
        WHEN t.infect_type LIKE '%CVC相关%' THEN 'CLABSI_CVC'
        WHEN t.infect_type LIKE '%PICC相关%' THEN 'CLABSI_PICC'
        WHEN t.infect_type LIKE '%呼吸机相关%' THEN 'VAP'
        WHEN t.infect_type LIKE '%伤口感染%' THEN 'WOUND'
        WHEN t.infect_type LIKE '%局部感染%' THEN 'LOCAL'
        ELSE 'OTHER'
    END AS infection_type_no,
    COALESCE(t.infect_type, '') AS infection_type_name,
    '98175' AS reported_flag,
    CASE WHEN t.infect_type LIKE '%导尿管相关%' OR t.infect_type LIKE '%尿路感染%' THEN '98175' ELSE '98176' END AS cauti_flag,
    CASE WHEN t.infect_type LIKE '%CVC相关%' OR t.infect_type LIKE '%CVC%' THEN '98175' ELSE '98176' END AS clabsi_cvc_flag,
    CASE WHEN t.infect_type LIKE '%PICC相关%' OR t.infect_type LIKE '%PICC%' THEN '98175' ELSE '98176' END AS clabsi_picc_flag,
    CASE WHEN t.infect_type LIKE '%呼吸机相关%' OR t.infect_type LIKE '%VAP%' THEN '98175' ELSE '98176' END AS vap_flag,
    '1' AS current_status,
    m.hosp_scope_soid AS hosp_scope_soid,
    org.id AS hospital_soid,
    'WN_NIS' AS sys_soid,
    COALESCE(t.lake_del_flag, 0)::smallint AS is_del,
    CURRENT_TIMESTAMP AS created_at,
    CURRENT_TIMESTAMP AS modified_at,
    CURRENT_TIMESTAMP::varchar AS local_table_created_at,
    t.lake_modified_at::varchar AS source_table_created_at
FROM tmp.tmp_nis_qctag_hai_rec_main m
INNER JOIN ods_nms.nsqi_biz_patient_infect_info t
    ON m.nis_hai_rec_id = t.infect_id
INNER JOIN public.basedata_organization org
    ON t.hosp_code = org.code
    AND org.is_del = '0'
WHERE COALESCE(t.lake_del_flag, 0) = 0
;

CREATE INDEX idx_tmp_nis_qctag_hai_rec_01_base_key ON tmp.tmp_nis_qctag_hai_rec_01_base(nis_hai_rec_id, sys_soid, hosp_scope_soid);

-- ========== 99 最终宽表（就诊类型经 value_set 转换） ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_99_final;

CREATE TABLE tmp.tmp_nis_qctag_hai_rec_99_final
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

INSERT INTO tmp.tmp_nis_qctag_hai_rec_99_final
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
    etvs.value_no AS encounter_type_no,
    etvs.value_desc AS encounter_type_name,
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
FROM tmp.tmp_nis_qctag_hai_rec_01_base f
INNER JOIN tmp.tmp_nis_qctag_hai_rec_main m
    ON f.nis_hai_rec_id = m.nis_hai_rec_id
    AND f.sys_soid = m.sys_soid
    AND f.hosp_scope_soid = m.hosp_scope_soid
LEFT JOIN public.value_set etvs
    ON CAST(f.encounter_type_code AS VARCHAR) = etvs.value_id
;

-- ========== DELETE + INSERT ==========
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
FROM tmp.tmp_nis_qctag_hai_rec_99_final f
;

-- ========== 清理临时表 ==========
DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_01_base;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_99_final;

DROP TABLE IF EXISTS tmp.tmp_nis_qctag_hai_rec_main;

