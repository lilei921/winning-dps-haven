-- group: QC-临床检验专业
-- job_id: 493922755164469250
-- job_name: MEDTECH_LAB_DICT_TEST_CHARGE_SET_60
-- job_update_time: 2026-07-06 15:47:28
-- exported_at: 2026-07-07T10:28:10
-- ============================================================
-- MEDTECH_LAB_DICT_TEST_CHARGE_SET 医技检验质控 HDW 抽取脚本
-- 目标表：public.medtech_lab_dict_test_charge_set
-- 源库：ods
-- 目标库：public
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_main;

CREATE TABLE tmp.tmp_medtech_lab_dict_test_charge_set_main
(
    his_charging_item_group_id varchar(500),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_medtech_lab_dict_test_charge_set_main
(
    his_charging_item_group_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    src.lisordercode AS his_charging_item_group_id,
    COALESCE(bop.parent_id, bop.id) as hosp_scope_soid,
    'WN_LIS' as sys_soid
from ods_wn_lis.lis_hisitem src inner join public.basedata_organization bop on(src.hospitalcode = bop.code ) AND bop.is_del = '0'
WHERE
    (
        src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_final;

CREATE TABLE tmp.tmp_medtech_lab_dict_test_charge_set_final
(
    remark varchar(128),
    current_status varchar(32),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    his_charging_item_group_id varchar(500),
    his_charging_item_group_no varchar(500),
    his_charging_item_group_name varchar(4000),
    local_table_created_at timestamp,
    source_table_created_at timestamp
);

INSERT INTO tmp.tmp_medtech_lab_dict_test_charge_set_final
(
    remark,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    his_charging_item_group_id,
    his_charging_item_group_no,
    his_charging_item_group_name,
    local_table_created_at,
    source_table_created_at
)
SELECT
    null AS remark,
    case when src.stopflag='0' then '1' else '2' END as current_status,
    COALESCE(bop.parent_id, bop.id) as hosp_scope_soid,
    bop.id as hospital_soid,
    'WN_LIS' as sys_soid,
    0::smallint AS is_del,
    now() as created_at,
    now() as modified_at,
    src.lisordercode AS his_charging_item_group_id,
    src.lisordercode AS his_charging_item_group_no,
    src.hisordername AS his_charging_item_group_name,
    now() as local_table_created_at,
    src.lake_modified_at AS source_table_created_at
from ods_wn_lis.lis_hisitem src inner join public.basedata_organization bop on(src.hospitalcode = bop.code ) AND bop.is_del = '0'
WHERE
    (
        src.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

DELETE FROM public.medtech_lab_dict_test_charge_set t
USING tmp.tmp_medtech_lab_dict_test_charge_set_main m
WHERE
    t.his_charging_item_group_id = m.his_charging_item_group_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.medtech_lab_dict_test_charge_set
(
    remark,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    his_charging_item_group_id,
    his_charging_item_group_no,
    his_charging_item_group_name,
    local_table_created_at,
    source_table_created_at
)
SELECT
    DISTINCT ON (f.his_charging_item_group_id, f.hosp_scope_soid, f.sys_soid)
    f.remark AS remark,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.his_charging_item_group_id AS his_charging_item_group_id,
    f.his_charging_item_group_no AS his_charging_item_group_no,
    f.his_charging_item_group_name AS his_charging_item_group_name,
    f.local_table_created_at AS local_table_created_at,
    f.source_table_created_at AS source_table_created_at
FROM tmp.tmp_medtech_lab_dict_test_charge_set_final f
INNER JOIN tmp.tmp_medtech_lab_dict_test_charge_set_main m
    ON f.his_charging_item_group_id = m.his_charging_item_group_id
        AND f.hosp_scope_soid = m.hosp_scope_soid
        AND f.sys_soid = m.sys_soid
ORDER BY
    f.his_charging_item_group_id, f.hosp_scope_soid, f.sys_soid
;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_final;

DROP TABLE IF EXISTS tmp.tmp_medtech_lab_dict_test_charge_set_main;

