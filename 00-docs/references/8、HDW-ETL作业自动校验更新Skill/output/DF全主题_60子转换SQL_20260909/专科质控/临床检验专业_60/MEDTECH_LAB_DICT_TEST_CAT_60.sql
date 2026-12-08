-- group: QC-临床检验专业
-- job_id: 493922478139078658
-- job_name: MEDTECH_LAB_DICT_TEST_CAT_60
-- job_update_time: 2026-07-06 15:47:27
-- exported_at: 2026-07-07T10:28:10
-- ============================================================
-- MEDTECH_LAB_DICT_TEST_CAT 医技检验质控 HDW 抽取脚本
-- 目标表：public.medtech_lab_dict_test_cat
-- 源库：ods
-- 目标库：public
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_main;

CREATE TABLE tmp.tmp_medtech_lab_dict_test_cat_main
(
    test_cat_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_medtech_lab_dict_test_cat_main
(
    test_cat_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    src.slaveno AS test_cat_id,
    COALESCE(bop.parent_id, bop.id) as hosp_scope_soid,
    case when src.subsyscode='BIS' then 'WN_SX' else 'WN_LIS' end as sys_soid
from ods_wn_lis.slave src inner join public.basedata_organization bop on(src.hospitalcode = bop.code ) AND bop.is_del = '0'
WHERE
    (
        src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_final;

CREATE TABLE tmp.tmp_medtech_lab_dict_test_cat_final
(
    remark varchar(128),
    current_status varchar(32),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    test_cat_id varchar(64),
    test_cat_no varchar(64),
    test_cat_name varchar(2000),
    local_table_created_at timestamp,
    source_table_created_at timestamp
);

INSERT INTO tmp.tmp_medtech_lab_dict_test_cat_final
(
    remark,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    test_cat_id,
    test_cat_no,
    test_cat_name,
    local_table_created_at,
    source_table_created_at
)
SELECT
    NULL AS remark,
    '1' as current_status,
    COALESCE(bop.parent_id, bop.id) as hosp_scope_soid,
    bop.id as hospital_soid,
    case when src.subsyscode='BIS' then 'WN_SX' else 'WN_LIS' end as sys_soid,
    0::smallint AS is_del,
    now() as created_at,
    now() as modified_at,
    src.slaveno AS test_cat_id,
    src.slaveno AS test_cat_no,
    src.slavename AS test_cat_name,
    now() as local_table_created_at,
    src.lake_modified_at AS source_table_created_at
from ods_wn_lis.slave src inner join public.basedata_organization bop on(src.hospitalcode = bop.code ) AND bop.is_del = '0'
WHERE
    (
        src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DELETE FROM public.medtech_lab_dict_test_cat t
USING tmp.tmp_medtech_lab_dict_test_cat_main m
WHERE
    t.test_cat_id = m.test_cat_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.medtech_lab_dict_test_cat
(
    remark,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    test_cat_id,
    test_cat_no,
    test_cat_name,
    local_table_created_at,
    source_table_created_at
)
SELECT
    DISTINCT ON (f.test_cat_id, f.hosp_scope_soid, f.sys_soid)
    f.remark AS remark,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.test_cat_id AS test_cat_id,
    f.test_cat_no AS test_cat_no,
    f.test_cat_name AS test_cat_name,
    f.local_table_created_at AS local_table_created_at,
    f.source_table_created_at AS source_table_created_at
FROM tmp.tmp_medtech_lab_dict_test_cat_final f
INNER JOIN tmp.tmp_medtech_lab_dict_test_cat_main m
    ON f.test_cat_id = m.test_cat_id
        AND f.hosp_scope_soid = m.hosp_scope_soid
        AND f.sys_soid = m.sys_soid
ORDER BY
    f.test_cat_id, f.hosp_scope_soid, f.sys_soid
;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_final;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_cat_main;

