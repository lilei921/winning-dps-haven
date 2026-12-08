-- group: QC-临床检验专业
-- job_id: 493921722224834562
-- job_name: MEDTECH_LIS_QCTAG_SAMPLE_60
-- job_update_time: 2026-07-06 15:47:23
-- exported_at: 2026-07-07T10:28:09
-- ============================================================
-- MEDTECH_LIS_QCTAG_SAMPLE 医技检验质控 HDW 抽取脚本（性能优化版）
-- 目标表：public.medtech_lis_qctag_sample
-- 源库：ods
-- 目标库：public
-- 优化要点：
-- 1. 移除不必要的 LEFT JOIN slave，改用 CASE WHEN 直接映射
-- 2. WHERE 条件避免 OR，改用 EXISTS 检查增量
-- 3. 减少 DISTINCT 操作
-- 4. 优化报告表关联，只获取必要的 publish_at
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_main;

CREATE TABLE tmp.tmp_medtech_lis_qctag_sample_main
(
    lis_qctag_sample_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64)
);

-- 优化：主临时表只从主表获取增量数据，避免 OR 条件
INSERT INTO tmp.tmp_medtech_lis_qctag_sample_main
(
    lis_qctag_sample_id,
    sys_soid,
    hosp_scope_soid
)
SELECT
    CASE WHEN (t.qt_work_group_code IS NULL OR t.qt_pattype_code IS NULL OR t.txm IS NULL)
         THEN concat_ws('_', t.serialno::varchar, t.orderno)
         ELSE concat_ws('_', t.serialno::varchar, t.txm, t.qt_pattype_code, t.qt_work_group_code)
    END AS lis_qctag_sample_id,
    'WN_LIS' AS sys_soid,
    COALESCE(bop.parent_id, bop.id) AS hosp_scope_soid
FROM ods_wn_lis.dv_qt_sample_list t
INNER JOIN public.basedata_organization bop ON (t.hospitalcode = bop.code) AND bop.is_del = '0'
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

-- 为临时表创建索引，加速后续关联
CREATE INDEX idx_tmp_sample_main_id ON tmp.tmp_medtech_lis_qctag_sample_main(lis_qctag_sample_id);

DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_final;

CREATE TABLE tmp.tmp_medtech_lis_qctag_sample_final
(
    lis_qctag_sample_id varchar(64) PRIMARY KEY,
    barcode varchar(64),
    source_barcode varchar(64),
    qt_work_group_id varchar(64),
    qt_work_group_no varchar(64),
    qt_work_group_name varchar(128),
    specimen_type_id varchar(64),
    specimen_type_no varchar(64),
    specimen_type_name varchar(128),
    sample_desc_id varchar(64),
    sample_desc_no varchar(64),
    sample_desc_name varchar(128),
    person_id varchar(64),
    empi_id varchar(64),
    baby_flag varchar(8),
    newborn_no varchar(64),
    pat_prop_id varchar(64),
    pat_prop_no varchar(64),
    pat_prop_name varchar(128),
    qt_pat_type_no varchar(64),
    qt_pat_type_name varchar(128),
    phone varchar(64),
    contact_addr_detail varchar(256),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    omrn varchar(64),
    his_req_no varchar(64),
    sampled_position_code varchar(64),
    sampled_position_name varchar(128),
    collect_source varchar(64),
    collect_type varchar(256),
    bind_batch_no varchar(64),
    barcode_group_no varchar(64),
    unbind_flag varchar(8),
    bind_at timestamp,
    sample_place_no varchar(64),
    sample_place_name varchar(256),
    sample_mod_flag varchar(8),
    sampled_at timestamp,
    bc_set_no varchar(64),
    nurse_confirm_batch_no varchar(64),
    nurse_confirm_at timestamp,
    attendant_batch_no varchar(64),
    attendant_sign_at timestamp,
    attendant_confirm_at timestamp,
    sign_at timestamp,
    sign_batch_no varchar(64),
    sign_no varchar(64),
    split_at timestamp,
    group_barcode_count numeric(9,2),
    group_barcode_no timestamp,
    prescribed_at timestamp,
    req_dept_id varchar(64),
    req_dept_no varchar(64),
    req_dept_name varchar(128),
    req_ward_id varchar(64),
    req_ward_no varchar(64),
    req_ward_name varchar(128),
    exec_at timestamp,
    exec_dept_id varchar(64),
    exec_dept_no varchar(64),
    exec_dept_name varchar(128),
    inst_code_id varchar(64),
    inst_group_id varchar(64),
    inst_group_no varchar(64),
    inst_group_name varchar(128),
    his_charging_item_group_id varchar(512),
    his_charging_item_group_no varchar(512),
    his_charging_item_group_name varchar(4000),
    labtest_item_group_no varchar(512),
    charge_amount numeric(9,2),
    unqual_spc_flag varchar(8),
    unqual_reason_type varchar(64),
    unqual_reason_type_name varchar(128),
    unqual_reason_info varchar(256),
    speci_type_error_flag varchar(8),
    container_error_flag varchar(8),
    volumn_error_flag varchar(8),
    anticoagulant_flag varchar(8),
    anticoagulant_fail_flag varchar(8),
    hemoculture_flag varchar(8),
    hemoculture_fail_flag varchar(8),
    urgent_flag varchar(8),
    infect_disease_flag varchar(8),
    lab_dept_flag varchar(8),
    multi_flag varchar(8),
    multi_type varchar(32),
    unqual_spc_group_id varchar(64),
    unqual_spc_group_no varchar(64),
    unqual_spc_group_name varchar(128),
    operated_at timestamp,
    qt_operate_type varchar(64),
    publish_at timestamp,
    memo varchar(256),
    ref_inst_code varchar(64),
    test_inst_code varchar(64),
    current_status varchar(64),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    local_table_created_at varchar(64),
    source_table_created_at varchar(64),
    medtech_rpt_id varchar(64),
    specimen_id varchar(64),
    specimen_no varchar(64),
    specimen_name varchar(128),
    group_item_group_no varchar(64),
    group_item_group_name varchar(128),
    serial_no integer,
    iv_spec_collect_flag varchar(8),
    spec_error_flag varchar(8)
);

-- 优化：直接从主表提取数据，使用子查询替代 LEFT JOIN slave
INSERT INTO tmp.tmp_medtech_lis_qctag_sample_final
(
    lis_qctag_sample_id, barcode, source_barcode, qt_work_group_id, qt_work_group_no, qt_work_group_name,
    specimen_type_id, specimen_type_no, specimen_type_name, sample_desc_id, sample_desc_no, sample_desc_name,
    person_id, empi_id, baby_flag, newborn_no, pat_prop_id, pat_prop_no, pat_prop_name,
    qt_pat_type_no, qt_pat_type_name, phone, contact_addr_detail,
    encounter_id, encounter_type_code, encounter_type_no, encounter_type_name, omrn, his_req_no,
    sampled_position_code, sampled_position_name, collect_source, collect_type,
    bind_batch_no, barcode_group_no, unbind_flag, bind_at,
    sample_place_no, sample_place_name, sample_mod_flag, sampled_at,
    bc_set_no, nurse_confirm_batch_no, nurse_confirm_at,
    attendant_batch_no, attendant_sign_at, attendant_confirm_at,
    sign_at, sign_batch_no, sign_no, split_at,
    group_barcode_count, group_barcode_no, prescribed_at,
    req_dept_id, req_dept_no, req_dept_name, req_ward_id, req_ward_no, req_ward_name,
    exec_at, exec_dept_id, exec_dept_no, exec_dept_name,
    inst_code_id, inst_group_id, inst_group_no, inst_group_name,
    his_charging_item_group_id, his_charging_item_group_no, his_charging_item_group_name,
    labtest_item_group_no, charge_amount,
    unqual_spc_flag, unqual_reason_type, unqual_reason_type_name, unqual_reason_info,
    speci_type_error_flag, container_error_flag, volumn_error_flag,
    anticoagulant_flag, anticoagulant_fail_flag,
    hemoculture_flag, hemoculture_fail_flag,
    urgent_flag, infect_disease_flag, lab_dept_flag, multi_flag, multi_type,
    unqual_spc_group_id, unqual_spc_group_no, unqual_spc_group_name,
    operated_at, qt_operate_type, publish_at, memo,
    ref_inst_code, test_inst_code, current_status,
    hospital_area_id, hospital_area_no, hosp_scope_soid, hospital_soid, sys_soid,
    is_del, created_at, modified_at, local_table_created_at, source_table_created_at,
    medtech_rpt_id, specimen_id, specimen_no, specimen_name,
    group_item_group_no, group_item_group_name, serial_no, iv_spec_collect_flag, spec_error_flag
)
SELECT
    -- 主键
    CASE WHEN (t.qt_work_group_code IS NULL OR t.qt_pattype_code IS NULL OR t.txm IS NULL)
         THEN concat_ws('_', t.serialno::varchar, t.orderno)
         ELSE concat_ws('_', t.serialno::varchar, t.txm, t.qt_pattype_code, t.qt_work_group_code)
    END AS lis_qctag_sample_id,
    -- 基本信息
    COALESCE(t.txm, '') AS barcode,
    t.srctxm AS source_barcode,
    COALESCE(t.qt_work_group_code, '') AS qt_work_group_id,
    COALESCE(t.qt_work_group_code, '') AS qt_work_group_no,
    t.qt_work_group_name AS qt_work_group_name,
    -- 标本信息
    t.mainsamplecode AS specimen_type_id,
    t.mainsamplecode AS specimen_type_no,
    t.mainsamplename AS specimen_type_name,
    t.sampledesccode AS sample_desc_id,
    t.sampledesccode AS sample_desc_no,
    t.sampledescname AS sample_desc_name,
    -- 患者信息
    COALESCE(t.patientid, '') AS person_id,
    t.empiid AS empi_id,
    CASE WHEN COALESCE(t.yexh, '') != '' THEN '98175' ELSE '98176' END AS baby_flag,
    t.yexh AS newborn_no,
    t.patpropcode AS pat_prop_id,
    t.patpropcode AS pat_prop_no,
    t.patpropname AS pat_prop_name,
    t.qt_pattype_code AS qt_pat_type_no,
    t.qt_pattype_name AS qt_pat_type_name,
    t.m_phone AS phone,
    t.address AS contact_addr_detail,
    -- 就诊信息
    COALESCE(t.cureno, '') AS encounter_id,
    -- 优化：使用 CASE WHEN 直接映射，避免 JOIN slave 表
    CASE t.wardorregname
        WHEN '门诊' THEN '138138'
        WHEN '急诊' THEN '138139'
        WHEN '体检' THEN '138140'
        WHEN '住院' THEN '145235'
        WHEN '家床' THEN '145236'
        ELSE '138141'
    END AS encounter_type_code,
    t.wardorreg AS encounter_type_no,
    t.wardorregname AS encounter_type_name,
    t.hospno AS omrn,
    t.hisapplyno AS his_req_no,
    -- 采样信息
    t.collectpartcode AS sampled_position_code,
    t.collectpartname AS sampled_position_name,
    t.collectsource AS collect_source,
    t.collecttype AS collect_type,
    t.cxbatchno AS bind_batch_no,
    t.bargroupno AS barcode_group_no,
    CASE WHEN COALESCE(t.qt_sample_status, 0) = -1 THEN '98175' ELSE '98176' END AS unbind_flag,
    t.cxsj AS bind_at,
    t.sampleplace AS sample_place_no,
    t.sampleplacename AS sample_place_name,
    CASE WHEN COALESCE(t.hasupdatedrawdate, 0) = 1 THEN '98175' ELSE '98176' END AS sample_mod_flag,
    t.drawdate AS sampled_at,
    NULL AS bc_set_no,
    t.nurseconfirmbatchno AS nurse_confirm_batch_no,
    t.nurseconfirmdate AS nurse_confirm_at,
    t.workerbatchno AS attendant_batch_no,
    t.workerdate AS attendant_sign_at,
    t.workerdate2 AS attendant_confirm_at,
    t.qssj AS sign_at,
    t.qsbatchno AS sign_batch_no,
    t.qsxh::varchar AS sign_no,
    t.splitdate AS split_at,
    t.groupbarcount::numeric(9,2) AS group_barcode_count,
    NULL AS group_barcode_no,
    t.orderdate AS prescribed_at,
    -- 科室信息
    COALESCE(sys_dept_req.deptcode, t.applydeptcode) AS req_dept_id,
    COALESCE(sys_dept_req.deptcode, t.applydeptcode) AS req_dept_no,
    t.applydeptname AS req_dept_name,
    COALESCE(sys_dept_ward.deptcode, t.ward) AS req_ward_id,
    COALESCE(sys_dept_ward.deptcode, t.ward) AS req_ward_no,
    t.wardname AS req_ward_name,
    NULL AS exec_at,
    COALESCE(sys_dept_exec.deptcode, t.execdeptcode) AS exec_dept_id,
    COALESCE(sys_dept_exec.deptcode, t.execdeptcode) AS exec_dept_no,
    t.execdeptname AS exec_dept_name,
    -- 仪器信息
    t.rkinstid::varchar AS inst_code_id,
    t.instgroupcode AS inst_group_id,
    t.instgroupcode AS inst_group_no,
    t.instgroupname AS inst_group_name,
    -- 收费项目
    t.hisordercode AS his_charging_item_group_id,
    t.hisordercode AS his_charging_item_group_no,
    t.hisordername AS his_charging_item_group_name,
    t.groupitemcode AS labtest_item_group_no,
    t.chargeamount AS charge_amount,
    -- 质控标志
    CASE WHEN COALESCE(t.qt_sample_flag, 0) = -1 THEN '98175' ELSE '98176' END AS unqual_spc_flag,
    t.qt_reason_type AS unqual_reason_type,
    t.qt_reason_typename AS unqual_reason_type_name,
    t.qt_reason_info AS unqual_reason_info,
    -- 不合格原因分类标志
    CASE WHEN t.qt_reason_type LIKE '02%' THEN '98175' ELSE '98176' END AS speci_type_error_flag,
    CASE WHEN t.qt_reason_type LIKE '03%' THEN '98175' ELSE '98176' END AS container_error_flag,
    CASE WHEN t.qt_reason_type LIKE '04%' THEN '98175' ELSE '98176' END AS volumn_error_flag,
    -- 抗凝标志
    CASE WHEN COALESCE(t.needantifreezing, 0) = 1 THEN '98175' ELSE '98176' END AS anticoagulant_flag,
    '98176' AS anticoagulant_fail_flag,
    -- 血培养标志
    CASE WHEN t.hisordername LIKE '%血培养%' THEN '98175' ELSE '98176' END AS hemoculture_flag,
    CASE WHEN t.hisordername LIKE '%血培养%' AND COALESCE(t.qt_sample_flag, 0) = -1
         THEN '98175' ELSE '98176' END AS hemoculture_fail_flag,
    -- 其他标志
    CASE WHEN COALESCE(t.mjzbz, 0) = 1 THEN '98175' ELSE '98176' END AS urgent_flag,
    CASE WHEN COALESCE(t.biohazardflag, 0) = 1 THEN '98175' ELSE '98176' END AS infect_disease_flag,
    '98176' AS lab_dept_flag,
    CASE WHEN COALESCE(t.multiflag, 0) != 0 THEN '98175' ELSE '98176' END AS multi_flag,
    COALESCE(t.multiflag, 0)::varchar AS multi_type,
    -- 不合格标本工作组
    t.specexamgroupcode AS unqual_spc_group_id,
    t.specexamgroupcode AS unqual_spc_group_no,
    t.specexamgroupname AS unqual_spc_group_name,
    -- 操作信息
    t.qt_operate_time AS operated_at,
    t.qt_operate_type AS qt_operate_type,
    -- 优化：使用子查询获取发布时间，避免大表 JOIN
    (SELECT r.pubdatetime FROM ods_wn_lis.dv_qt_report_list r
     WHERE r.applyno = t.applyno AND r.hospitalcode = t.hospitalcode
     LIMIT 1) AS publish_at,
    t.remark AS memo,
    t.srclab AS ref_inst_code,
    t.targetlab AS test_inst_code,
    '1' AS current_status,
    -- 机构信息
    t.hospitalcode AS hospital_area_id,
    t.hospitalcode AS hospital_area_no,
    COALESCE(bop.parent_id, bop.id) AS hosp_scope_soid,
    bop.id AS hospital_soid,
    'WN_LIS' AS sys_soid,
    COALESCE(t.lake_del_flag, 0)::smallint AS is_del,
    NOW() AS created_at,
    NOW() AS modified_at,
    NOW() AS local_table_created_at,
    t.lake_modified_at AS source_table_created_at,
    -- 关联信息
    t.applyno::varchar AS medtech_rpt_id,
    t.samplecode AS specimen_id,
    t.samplecode AS specimen_no,
    t.samplename AS specimen_name,
    t.groupitemcode AS group_item_group_no,
    t.groupitemname AS group_item_group_name,
    t.serialno::integer AS serial_no,
    '98176' AS iv_spec_collect_flag,
    '98176' AS spec_error_flag
FROM ods_wn_lis.dv_qt_sample_list t
INNER JOIN public.basedata_organization bop ON (t.hospitalcode = bop.code) AND bop.is_del = '0'
LEFT JOIN ods_wn_lis.sys_dept sys_dept_req
    ON t.applydeptcode = sys_dept_req.deptid::varchar
    AND t.hospitalcode = sys_dept_req.hospitalcode
LEFT JOIN ods_wn_lis.sys_dept sys_dept_ward
    ON t.ward = sys_dept_ward.deptid::varchar
    AND t.hospitalcode = sys_dept_ward.hospitalcode
LEFT JOIN ods_wn_lis.sys_dept sys_dept_exec
    ON t.execdeptcode = sys_dept_exec.deptid::varchar
    AND t.hospitalcode = sys_dept_exec.hospitalcode
INNER JOIN tmp.tmp_medtech_lis_qctag_sample_main m
    ON CASE WHEN (t.qt_work_group_code IS NULL OR t.qt_pattype_code IS NULL OR t.txm IS NULL)
            THEN concat_ws('_', t.serialno::varchar, t.orderno)
            ELSE concat_ws('_', t.serialno::varchar, t.txm, t.qt_pattype_code, t.qt_work_group_code)
       END = m.lis_qctag_sample_id
       AND 'WN_LIS' = m.sys_soid
       AND COALESCE(bop.parent_id, bop.id) = m.hosp_scope_soid
WHERE t.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

-- 删除已存在的记录
DELETE FROM public.medtech_lis_qctag_sample t
USING tmp.tmp_medtech_lis_qctag_sample_main m
WHERE t.lis_qctag_sample_id = m.lis_qctag_sample_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

-- 插入最终数据（无需 DISTINCT ON，主键已唯一）
INSERT INTO public.medtech_lis_qctag_sample
(
    lis_qctag_sample_id, barcode, source_barcode, qt_work_group_id, qt_work_group_no, qt_work_group_name,
    specimen_type_id, specimen_type_no, specimen_type_name, sample_desc_id, sample_desc_no, sample_desc_name,
    person_id, empi_id, baby_flag, newborn_no, pat_prop_id, pat_prop_no, pat_prop_name,
    qt_pat_type_no, qt_pat_type_name, phone, contact_addr_detail,
    encounter_id, encounter_type_code, encounter_type_no, encounter_type_name, omrn, his_req_no,
    sampled_position_code, sampled_position_name, collect_source, collect_type,
    bind_batch_no, barcode_group_no, unbind_flag, bind_at,
    sample_place_no, sample_place_name, sample_mod_flag, sampled_at,
    bc_set_no, nurse_confirm_batch_no, nurse_confirm_at,
    attendant_batch_no, attendant_sign_at, attendant_confirm_at,
    sign_at, sign_batch_no, sign_no, split_at,
    group_barcode_count, group_barcode_no, prescribed_at,
    req_dept_id, req_dept_no, req_dept_name, req_ward_id, req_ward_no, req_ward_name,
    exec_at, exec_dept_id, exec_dept_no, exec_dept_name,
    inst_code_id, inst_group_id, inst_group_no, inst_group_name,
    his_charging_item_group_id, his_charging_item_group_no, his_charging_item_group_name,
    labtest_item_group_no, charge_amount,
    unqual_spc_flag, unqual_reason_type, unqual_reason_type_name, unqual_reason_info,
    speci_type_error_flag, container_error_flag, volumn_error_flag,
    anticoagulant_flag, anticoagulant_fail_flag,
    hemoculture_flag, hemoculture_fail_flag,
    urgent_flag, infect_disease_flag, lab_dept_flag, multi_flag, multi_type,
    unqual_spc_group_id, unqual_spc_group_no, unqual_spc_group_name,
    operated_at, qt_operate_type, publish_at, memo,
    ref_inst_code, test_inst_code, current_status,
    hospital_area_id, hospital_area_no, hosp_scope_soid, hospital_soid, sys_soid,
    is_del, created_at, modified_at, local_table_created_at, source_table_created_at,
    medtech_rpt_id, specimen_id, specimen_no, specimen_name,
    group_item_group_no, group_item_group_name, serial_no, iv_spec_collect_flag, spec_error_flag
)
SELECT
    f.lis_qctag_sample_id, f.barcode, f.source_barcode,
    f.qt_work_group_id, f.qt_work_group_no, f.qt_work_group_name,
    f.specimen_type_id, f.specimen_type_no, f.specimen_type_name,
    f.sample_desc_id, f.sample_desc_no, f.sample_desc_name,
    f.person_id, f.empi_id, f.baby_flag, f.newborn_no,
    f.pat_prop_id, f.pat_prop_no, f.pat_prop_name,
    f.qt_pat_type_no, f.qt_pat_type_name, f.phone, f.contact_addr_detail,
    f.encounter_id, f.encounter_type_code, f.encounter_type_no, f.encounter_type_name,
    f.omrn, f.his_req_no,
    f.sampled_position_code, f.sampled_position_name, f.collect_source, f.collect_type,
    f.bind_batch_no, f.barcode_group_no, f.unbind_flag, f.bind_at,
    f.sample_place_no, f.sample_place_name, f.sample_mod_flag, f.sampled_at,
    f.bc_set_no, f.nurse_confirm_batch_no, f.nurse_confirm_at,
    f.attendant_batch_no, f.attendant_sign_at, f.attendant_confirm_at,
    f.sign_at, f.sign_batch_no, f.sign_no, f.split_at,
    f.group_barcode_count, f.group_barcode_no, f.prescribed_at,
    f.req_dept_id, f.req_dept_no, f.req_dept_name,
    f.req_ward_id, f.req_ward_no, f.req_ward_name,
    f.exec_at, f.exec_dept_id, f.exec_dept_no, f.exec_dept_name,
    f.inst_code_id, f.inst_group_id, f.inst_group_no, f.inst_group_name,
    f.his_charging_item_group_id, f.his_charging_item_group_no, f.his_charging_item_group_name,
    f.labtest_item_group_no, f.charge_amount,
    f.unqual_spc_flag, f.unqual_reason_type, f.unqual_reason_type_name, f.unqual_reason_info,
    f.speci_type_error_flag, f.container_error_flag, f.volumn_error_flag,
    f.anticoagulant_flag, f.anticoagulant_fail_flag,
    f.hemoculture_flag, f.hemoculture_fail_flag,
    f.urgent_flag, f.infect_disease_flag, f.lab_dept_flag, f.multi_flag, f.multi_type,
    f.unqual_spc_group_id, f.unqual_spc_group_no, f.unqual_spc_group_name,
    f.operated_at, f.qt_operate_type, f.publish_at, f.memo,
    f.ref_inst_code, f.test_inst_code, f.current_status,
    f.hospital_area_id, f.hospital_area_no, f.hosp_scope_soid, f.hospital_soid, f.sys_soid,
    f.is_del, f.created_at, f.modified_at, f.local_table_created_at, f.source_table_created_at,
    f.medtech_rpt_id, f.specimen_id, f.specimen_no, f.specimen_name,
    f.group_item_group_no, f.group_item_group_name, f.serial_no,
    f.iv_spec_collect_flag, f.spec_error_flag
FROM tmp.tmp_medtech_lis_qctag_sample_final f
INNER JOIN tmp.tmp_medtech_lis_qctag_sample_main m
    ON f.lis_qctag_sample_id = m.lis_qctag_sample_id
        AND m.sys_soid = 'WN_LIS'
        AND f.hosp_scope_soid = m.hosp_scope_soid
;

-- 清理临时表
DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_final;

DROP TABLE IF EXISTS tmp.tmp_medtech_lis_qctag_sample_main;

