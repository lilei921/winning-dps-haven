-- group: QC-临床检验专业
-- job_id: 493922866833618946
-- job_name: MEDTECH_LAB_DICT_BARCODE_GROUP_60
-- job_update_time: 2026-07-06 15:47:29
-- exported_at: 2026-07-07T10:28:09
-- ============================================================
-- MEDTECH_LAB_DICT_BARCODE_GROUP 医技检验质控 HDW 抽取脚本
-- 目标表：public.medtech_lab_dict_barcode_group
-- 源库：ods
-- 目标库：public
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_main;

CREATE TABLE tmp.tmp_medtech_lab_dict_barcode_group_main
(
    barcode_group_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_medtech_lab_dict_barcode_group_main
(
    barcode_group_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    src.barexamcode AS barcode_group_id,
    COALESCE(bop.parent_id, bop.id) as hosp_scope_soid,
    'WN_LIS' as sys_soid
from ods_wn_lis.lis_barexamclass src inner join public.basedata_organization bop on(src.hospitalcode = bop.code ) AND bop.is_del = '0'
WHERE
    (
        src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_final;

CREATE TABLE tmp.tmp_medtech_lab_dict_barcode_group_final
(
    remark varchar(128),
    current_status varchar(32),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    barcode_group_id varchar(64),
    barcode_group_no varchar(64),
    barcode_group_name varchar(128),
    local_table_created_at timestamp,
    source_table_created_at timestamp
);

INSERT INTO tmp.tmp_medtech_lab_dict_barcode_group_final
(
    remark,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    barcode_group_id,
    barcode_group_no,
    barcode_group_name,
    local_table_created_at,
    source_table_created_at
)
SELECT
    src.barnotice AS remark,
    '1' as current_status,
    COALESCE(bop.parent_id, bop.id) as hosp_scope_soid,
    bop.id as hospital_soid,
    'WN_LIS' as sys_soid,
    0::smallint AS is_del,
    now() as created_at,
    now() as modified_at,
    src.barexamcode AS barcode_group_id,
    src.barexamcode AS barcode_group_no,
    src.barexamname AS barcode_group_name,
    now() as local_table_created_at,
    src.lake_modified_at AS source_table_created_at
from ods_wn_lis.lis_barexamclass src inner join public.basedata_organization bop on(src.hospitalcode = bop.code ) AND bop.is_del = '0'
WHERE
    (
        src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DELETE FROM public.medtech_lab_dict_barcode_group t
USING tmp.tmp_medtech_lab_dict_barcode_group_main m
WHERE
    t.barcode_group_id = m.barcode_group_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.medtech_lab_dict_barcode_group
(
    remark,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    barcode_group_id,
    barcode_group_no,
    barcode_group_name,
    local_table_created_at,
    source_table_created_at
)
SELECT
    DISTINCT ON (f.barcode_group_id, f.hosp_scope_soid, f.sys_soid)
    f.remark AS remark,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.barcode_group_id AS barcode_group_id,
    f.barcode_group_no AS barcode_group_no,
    f.barcode_group_name AS barcode_group_name,
    f.local_table_created_at AS local_table_created_at,
    f.source_table_created_at AS source_table_created_at
FROM tmp.tmp_medtech_lab_dict_barcode_group_final f
INNER JOIN tmp.tmp_medtech_lab_dict_barcode_group_main m
    ON f.barcode_group_id = m.barcode_group_id
        AND f.hosp_scope_soid = m.hosp_scope_soid
        AND f.sys_soid = m.sys_soid
ORDER BY
    f.barcode_group_id, f.hosp_scope_soid, f.sys_soid
;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_final;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_barcode_group_main;

