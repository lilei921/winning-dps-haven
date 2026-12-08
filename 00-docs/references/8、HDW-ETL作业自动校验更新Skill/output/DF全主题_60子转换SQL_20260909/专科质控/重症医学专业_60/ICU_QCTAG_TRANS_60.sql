-- ============================================================
-- ICU_QCTAG_TRANS 重症医学专业质控 HDW 抽取脚本
-- 目标表: public.icu_qctag_trans
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
--
-- 修复说明:
-- 1. 实现转出ICU后48h内重返的时间差计算逻辑
-- 2. return_48h_flag 基于转入-转出时间差计算而非系统字段
-- 调试口径说明: 转入-转出时间≤48H
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_main;

CREATE TABLE tmp.tmp_icu_qctag_trans_main
(
    icu_trans_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_icu_qctag_trans_main
(
    icu_trans_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    info.icu_record_id AS icu_trans_id,
    concat(org.id, '') AS hosp_scope_soid,
    'ICU' AS sys_soid
FROM ods_wn_icu.icis_busi_icu_info info
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_busi_patient pat ON pat.patient_id = inpat.patient_id
LEFT JOIN ods_wn_icu.icis_config_icu_ward ward ON ward.ward_code = info.icu_area_code
LEFT JOIN ods_wn_icu.icis_his_area hisarea ON hisarea.area_code = ward.area_code
LEFT JOIN ods_wn_icu.icis_sys_enty ise ON ise.beid = ward.beid
LEFT JOIN public.basedata_organization org ON org.code = ise.code
    AND org.is_del='0'
WHERE info.icu_leave_time IS NOT NULL
    AND info.icu_leave_to_dict IS NOT NULL
    AND (
        info.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR inpat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ward.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR hisarea.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ise.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

-- ============================================================
-- 新增：计算转出ICU后48h内重返的临时表
-- 调试口径说明: 转入-转出时间≤48H
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_return_calc;

CREATE TABLE tmp.tmp_icu_qctag_trans_return_calc
(
    icu_trans_id varchar(64),
    return_time timestamp,
    return_48h_flag varchar(8)
);

INSERT INTO tmp.tmp_icu_qctag_trans_return_calc
(
    icu_trans_id,
    return_time,
    return_48h_flag
)
SELECT
    curr_info.icu_record_id AS icu_trans_id,
    MIN(next_info.icu_area_time) AS return_time,
    CASE
        WHEN MIN(next_info.icu_area_time) IS NOT NULL
             AND EXTRACT(EPOCH FROM (MIN(next_info.icu_area_time) - curr_info.icu_leave_time)) / 3600 <= 48
        THEN '98175'
        ELSE '98176'
    END AS return_48h_flag
FROM tmp.tmp_icu_qctag_trans_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info curr_info
    ON curr_info.icu_record_id = m.icu_trans_id
INNER JOIN ods_wn_icu.icis_busi_inpatient curr_inpat
    ON curr_info.inpatient_id = curr_inpat.inpatient_id
LEFT JOIN ods_wn_icu.icis_busi_inpatient next_inpat
    ON next_inpat.his_inpatient_id = curr_inpat.his_inpatient_id
LEFT JOIN ods_wn_icu.icis_busi_icu_info next_info
    ON next_info.inpatient_id = next_inpat.inpatient_id
   AND next_info.icu_area_time > curr_info.icu_leave_time
   AND next_info.icu_area_time IS NOT NULL
WHERE curr_info.icu_leave_time IS NOT NULL
GROUP BY curr_info.icu_record_id, curr_info.icu_leave_time
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_final;

CREATE TABLE tmp.tmp_icu_qctag_trans_final
(
    icu_trans_id varchar(64),
    icu_patient_id varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    icu_transfer_at timestamp,
    trans_type_no varchar(64),
    origin_dept_id varchar(64),
    origin_dept_no varchar(32),
    origin_dept_name varchar(64),
    origin_ward_id varchar(64),
    origin_ward_no varchar(32),
    origin_ward_name varchar(64),
    destination_dept_id varchar(64),
    destination_dept_no varchar(32),
    destination_dept_name varchar(64),
    destination_ward_id varchar(64),
    destination_ward_no varchar(32),
    destination_ward_name varchar(64),
    duty_doctor_by varchar(64),
    duty_doctor_by_no varchar(64),
    duty_doctor_by_name varchar(128),
    trans_flag varchar(8),
    is_surgery_trans varchar(8),
    unplanned_icu_flag varchar(8),
    return_48h_flag varchar(8),
    current_status varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    local_table_created_at varchar(64),
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_icu_qctag_trans_final
(
    icu_trans_id,
    icu_patient_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    icu_transfer_at,
    trans_type_no,
    origin_dept_id,
    origin_dept_no,
    origin_dept_name,
    origin_ward_id,
    origin_ward_no,
    origin_ward_name,
    destination_dept_id,
    destination_dept_no,
    destination_dept_name,
    destination_ward_id,
    destination_ward_no,
    destination_ward_name,
    duty_doctor_by,
    duty_doctor_by_no,
    duty_doctor_by_name,
    trans_flag,
    is_surgery_trans,
    unplanned_icu_flag,
    return_48h_flag,
    current_status,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_table_created_at,
    lake_modified_at
)
select
info.icu_record_id as icu_trans_id,
info.icu_record_id as icu_patient_id,
pat.patient_id as person_id,
inpat.his_inpatient_id as encounter_id,
null as encounter_type_code,
'4' as encounter_type_no,
'住院' as encounter_type_name,
info.icu_leave_time as icu_transfer_at,
null as trans_type_no,
null as origin_dept_id,
null as origin_dept_no,
null as origin_dept_name,
null as origin_ward_id,
null as origin_ward_no,
null as origin_ward_name,
null as destination_dept_id,
null as destination_dept_no,
null as destination_dept_name,
null as destination_ward_id,
null as destination_ward_no,
null as destination_ward_name,
null as duty_doctor_by,
null as duty_doctor_by_no,
null as duty_doctor_by_name,
'98175' as trans_flag,
case when info.icu_source_dict='2' then '98175' else '98176' end as is_surgery_trans,
case when info.un_plan_trans_in_dict='1' then '98175' else '98176' end as unplanned_icu_flag,
-- 修复: 从临时表获取48h内重返标志（基于时间差计算）
COALESCE(return_calc.return_48h_flag, '98176') as return_48h_flag,
'1' as current_status,
  concat(org.id, '') as hosp_scope_soid,
  concat(org.id, '') as hospital_soid,
 'ICU' as sys_soid,
case when info.icu_status_dict ='4' then 1 else  0 end as is_del,
now() as created_at,
now() as modified_at,
now() as local_table_created_at,
info.lake_modified_at as lake_modified_at
FROM tmp.tmp_icu_qctag_trans_main m
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON info.icu_record_id = m.icu_trans_id
inner join ods_wn_icu.icis_busi_inpatient inpat on info.inpatient_id = inpat.inpatient_id
inner join ods_wn_icu.icis_busi_patient pat on pat.patient_id = inpat.patient_id
left join ods_wn_icu.icis_config_icu_ward ward on ward.ward_code = info.icu_area_code
left join ods_wn_icu.icis_his_area hisarea on hisarea.area_code = ward.area_code
  left join ods_wn_icu.icis_sys_enty ise on ise.beid = ward.beid
  left join public.basedata_organization org on org.code = ise.code
    AND org.is_del='0'
-- 修复: 关联48h内重返计算临时表
LEFT JOIN tmp.tmp_icu_qctag_trans_return_calc return_calc ON return_calc.icu_trans_id = info.icu_record_id
where info.icu_leave_time is not null and info.icu_leave_to_dict is not null
;

DELETE FROM public.icu_qctag_trans t
USING tmp.tmp_icu_qctag_trans_main m
WHERE
    t.icu_trans_id = m.icu_trans_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.icu_qctag_trans
(
    icu_trans_id,
    icu_patient_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    icu_transfer_at,
    trans_type_no,
    origin_dept_id,
    origin_dept_no,
    origin_dept_name,
    origin_ward_id,
    origin_ward_no,
    origin_ward_name,
    destination_dept_id,
    destination_dept_no,
    destination_dept_name,
    destination_ward_id,
    destination_ward_no,
    destination_ward_name,
    duty_doctor_by,
    duty_doctor_by_no,
    duty_doctor_by_name,
    trans_flag,
    is_surgery_trans,
    unplanned_icu_flag,
    return_48h_flag,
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
    f.icu_trans_id AS icu_trans_id,
    f.icu_patient_id AS icu_patient_id,
    f.person_id AS person_id,
    f.encounter_id AS encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.icu_transfer_at AS icu_transfer_at,
    f.trans_type_no AS trans_type_no,
    f.origin_dept_id AS origin_dept_id,
    f.origin_dept_no AS origin_dept_no,
    f.origin_dept_name AS origin_dept_name,
    f.origin_ward_id AS origin_ward_id,
    f.origin_ward_no AS origin_ward_no,
    f.origin_ward_name AS origin_ward_name,
    f.destination_dept_id AS destination_dept_id,
    f.destination_dept_no AS destination_dept_no,
    f.destination_dept_name AS destination_dept_name,
    f.destination_ward_id AS destination_ward_id,
    f.destination_ward_no AS destination_ward_no,
    f.destination_ward_name AS destination_ward_name,
    f.duty_doctor_by AS duty_doctor_by,
    f.duty_doctor_by_no AS duty_doctor_by_no,
    f.duty_doctor_by_name AS duty_doctor_by_name,
    f.trans_flag AS trans_flag,
    f.is_surgery_trans AS is_surgery_trans,
    f.unplanned_icu_flag AS unplanned_icu_flag,
    f.return_48h_flag AS return_48h_flag,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.local_table_created_at AS local_table_created_at,
    f.lake_modified_at AS source_table_created_at
FROM tmp.tmp_icu_qctag_trans_final f
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_final;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_return_calc;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_trans_main;

