-- ============================================================
-- ICU_QCTAG_VENT 重症医学专业质控 HDW 抽取脚本
-- 目标表: public.icu_qctag_vent
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
--
-- 修复说明:
-- 1. 实现拔管后48h内再插管的时间差计算逻辑
-- 2. reintubation_at 从同患者下一次插管记录获取
-- 3. reintub_48h_flag 基于时间差计算而非系统字段
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_main;

CREATE TABLE tmp.tmp_icu_qctag_vent_main
(
    icu_vent_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_icu_qctag_vent_main
(
    icu_vent_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    cat.CATHETER_RECORD_ID AS icu_vent_id,
    concat(org.id, '') AS hosp_scope_soid,
    'ICU' AS sys_soid
FROM ods_wn_icu.icis_busi_catheter_record cat
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON cat.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_busi_patient pat ON pat.patient_id = inpat.patient_id
INNER JOIN ods_wn_icu.icis_base_catheter base ON cat.catheter_code = base.catheter_code
INNER JOIN ods_wn_icu.icis_sys_dict_item item ON item.dict_code = base.catheter_type_dict
    AND item.dict_group_code = 'ICIS_DICT_CATHETER_TYPE'
    AND (item.dict_code = 'WN_ICIS_DIC_DGFL_10103' OR item.dict_code = 'WN_ICIS_DIC_DGFL_10104')
LEFT JOIN ods_wn_icu.icis_config_icu_ward ward ON ward.ward_code = info.icu_area_code
LEFT JOIN ods_wn_icu.icis_his_area hisarea ON hisarea.area_code = ward.area_code
LEFT JOIN ods_wn_icu.icis_sys_enty ise ON ise.beid = ward.beid
LEFT JOIN public.basedata_organization org ON org.code = ise.code
    AND org.is_del='0'
WHERE
    (
        cat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR info.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR inpat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR pat.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR base.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR item.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ward.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR hisarea.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
        OR ise.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
    )
;

-- ============================================================
-- 新增：计算拔管后48h内再插管的临时表
-- 调试口径说明: 重新插管时间-拔管时间≤48H，从上一条医嘱结束时间到下一条医嘱重新开始时间计算
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_reintub_calc;

CREATE TABLE tmp.tmp_icu_qctag_vent_reintub_calc
(
    icu_vent_id varchar(64),
    reintubation_at timestamp,
    reintub_48h_flag varchar(8)
);

INSERT INTO tmp.tmp_icu_qctag_vent_reintub_calc
(
    icu_vent_id,
    reintubation_at,
    reintub_48h_flag
)
SELECT
    curr_cat.CATHETER_RECORD_ID AS icu_vent_id,
    next_cat.start_time AS reintubation_at,
    CASE
        WHEN next_cat.start_time IS NOT NULL
             AND EXTRACT(EPOCH FROM (next_cat.start_time - curr_cat.end_time)) / 3600 <= 48
        THEN '98175'
        ELSE '98176'
    END AS reintub_48h_flag
FROM ods_wn_icu.icis_busi_catheter_record curr_cat
INNER JOIN ods_wn_icu.icis_busi_icu_info curr_info ON curr_cat.icu_record_id = curr_info.icu_record_id
-- 关联同患者的下一次插管记录
LEFT JOIN LATERAL (
    SELECT next_cat2.start_time
    FROM ods_wn_icu.icis_busi_catheter_record next_cat2
    INNER JOIN ods_wn_icu.icis_busi_icu_info next_info ON next_cat2.icu_record_id = next_info.icu_record_id
    INNER JOIN ods_wn_icu.icis_base_catheter next_base ON next_cat2.catheter_code = next_base.catheter_code
    INNER JOIN ods_wn_icu.icis_sys_dict_item next_item
        ON next_item.dict_code = next_base.catheter_type_dict
        AND next_item.dict_group_code = 'ICIS_DICT_CATHETER_TYPE'
        AND (next_item.dict_code = 'WN_ICIS_DIC_DGFL_10103' OR next_item.dict_code = 'WN_ICIS_DIC_DGFL_10104')
    WHERE next_info.inpatient_id = curr_info.inpatient_id  -- 同一住院患者
        AND next_cat2.start_time > curr_cat.end_time  -- 在下一次插管
        AND next_cat2.end_time IS NOT NULL  -- 有结束时间说明是完整的插管
        AND COALESCE(next_cat2.is_del, '0') = '0'
    ORDER BY next_cat2.start_time ASC
    LIMIT 1
) next_cat ON true
WHERE curr_cat.end_time IS NOT NULL  -- 当前记录已拔管
    AND COALESCE(curr_cat.is_del, '0') = '0'
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_final;

CREATE TABLE tmp.tmp_icu_qctag_vent_final
(
    icu_vent_id varchar(64),
    icu_patient_id varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    vent_start_at timestamp,
    vent_end_at timestamp,
    vent_days numeric(9,2),
    vent_type_no varchar(32),
    intubation_type_no varchar(32),
    invasive_flag varchar(8),
    extubation_at timestamp,
    reintubation_at timestamp,
    unplanned_extub_flag varchar(8),
    reintub_48h_flag varchar(8),
    vap_flag varchar(8),
    vent_g30degree_day_count numeric(9,2),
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

INSERT INTO tmp.tmp_icu_qctag_vent_final
(
    icu_vent_id,
    icu_patient_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    dept_id,
    dept_no,
    dept_name,
    vent_start_at,
    vent_end_at,
    vent_days,
    vent_type_no,
    intubation_type_no,
    invasive_flag,
    extubation_at,
    reintubation_at,
    unplanned_extub_flag,
    reintub_48h_flag,
    vap_flag,
    vent_g30degree_day_count,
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
cat.CATHETER_RECORD_ID as icu_vent_id,
info.icu_record_id as icu_patient_id,
pat.patient_id as person_id,
inpat.his_inpatient_id as encounter_id,
null as encounter_type_code,
'4' as encounter_type_no,
'住院' as encounter_type_name,
null as dept_id,
info.current_dept_code as dept_no,
info.current_dept_name as dept_name,
cat.start_time as vent_start_at,
cat.end_time as vent_end_at,
round( (extract(EPOCH from (coalesce(cat.end_time, now()) - cat.start_time)) / 86400)::numeric, 2) as vent_days,
'1' as vent_type_no,
'2' as intubation_type_no,
'98175' as invasive_flag,
cat.end_time as extubation_at,
-- 修复: 从临时表获取重新插管时间
reintub.reintubation_at,
case when cat.cath_status_dict = '0' then '98175' else '98176' end as unplanned_extub_flag,
-- 修复: 从临时表获取48h内再插管标志（基于时间差计算）
COALESCE(reintub.reintub_48h_flag, '98176') as reintub_48h_flag,
case when base.catheter_group_dict = 'VAP' and cat.infect_risk_status_dict='1' then '98175' else '98176' end as vap_flag,
null as vent_g30degree_day_count,
'1' as current_status,
  concat(org.id, '') as hosp_scope_soid,
  concat(org.id, '') as hospital_soid,
 'ICU' as sys_soid,
cat.is_del::smallint as is_del,
now() as created_at,
now() as modified_at,
now() as local_table_created_at,
cat.lake_modified_at as lake_modified_at
FROM tmp.tmp_icu_qctag_vent_main m
INNER JOIN ods_wn_icu.icis_busi_catheter_record cat ON cat.CATHETER_RECORD_ID = m.icu_vent_id
inner join ods_wn_icu.icis_busi_icu_info info on cat.icu_record_id = info.icu_record_id
inner join ods_wn_icu.icis_busi_inpatient inpat on info.inpatient_id = inpat.inpatient_id
inner join ods_wn_icu.icis_busi_patient pat on pat.patient_id = inpat.patient_id
inner join ods_wn_icu.icis_base_catheter base on cat.catheter_code = base.catheter_code
inner join ods_wn_icu.icis_sys_dict_item item
  on item.dict_code = base.catheter_type_dict
  and item.dict_group_code = 'ICIS_DICT_CATHETER_TYPE'
  and (item.dict_code ='WN_ICIS_DIC_DGFL_10103' or item.dict_code ='WN_ICIS_DIC_DGFL_10104')
left join ods_wn_icu.icis_config_icu_ward ward on ward.ward_code = info.icu_area_code
left join ods_wn_icu.icis_his_area hisarea on hisarea.area_code = ward.area_code
  left join ods_wn_icu.icis_sys_enty ise on ise.beid = ward.beid
      left join public.basedata_organization org on org.code = ise.code
    AND org.is_del='0'
-- 修复: 关联重新插管计算临时表
LEFT JOIN tmp.tmp_icu_qctag_vent_reintub_calc reintub ON reintub.icu_vent_id = cat.CATHETER_RECORD_ID
;

DELETE FROM public.icu_qctag_vent t
USING tmp.tmp_icu_qctag_vent_main m
WHERE
    t.icu_vent_id = m.icu_vent_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.icu_qctag_vent
(
    icu_vent_id,
    icu_patient_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    dept_id,
    dept_no,
    dept_name,
    vent_start_at,
    vent_end_at,
    vent_days,
    vent_type_no,
    intubation_type_no,
    invasive_flag,
    extubation_at,
    reintubation_at,
    unplanned_extub_flag,
    reintub_48h_flag,
    vap_flag,
    vent_g30degree_day_count,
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
    f.icu_vent_id AS icu_vent_id,
    f.icu_patient_id AS icu_patient_id,
    f.person_id AS person_id,
    f.encounter_id AS encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.dept_id AS dept_id,
    f.dept_no AS dept_no,
    f.dept_name AS dept_name,
    f.vent_start_at AS vent_start_at,
    f.vent_end_at AS vent_end_at,
    f.vent_days AS vent_days,
    f.vent_type_no AS vent_type_no,
    f.intubation_type_no AS intubation_type_no,
    f.invasive_flag AS invasive_flag,
    f.extubation_at AS extubation_at,
    f.reintubation_at AS reintubation_at,
    f.unplanned_extub_flag AS unplanned_extub_flag,
    f.reintub_48h_flag AS reintub_48h_flag,
    f.vap_flag AS vap_flag,
    f.vent_g30degree_day_count AS vent_g30degree_day_count,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.local_table_created_at AS local_table_created_at,
  f.lake_modified_at AS source_table_created_at
FROM tmp.tmp_icu_qctag_vent_final f
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_final;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_reintub_calc;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_vent_main;

