-- ============================================================
-- ICU_QCTAG_CATH 重症医学专业质控 HDW 抽取脚本
-- 目标表: public.icu_qctag_cath
-- 源库: ods
-- 目标库: public
-- 规则: 主临时表捕获参与 ODS 表 lake_modified_at 增量；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_main;

CREATE TABLE tmp.tmp_icu_qctag_cath_main
(
    icu_cath_id varchar(64),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_icu_qctag_cath_main
(
    icu_cath_id,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    cat.CATHETER_RECORD_ID AS icu_cath_id,
    concat(org.id, '') AS hosp_scope_soid,
    'ICU' AS sys_soid
FROM ods_wn_icu.icis_busi_catheter_record cat
INNER JOIN ods_wn_icu.icis_busi_icu_info info ON cat.icu_record_id = info.icu_record_id
INNER JOIN ods_wn_icu.icis_busi_inpatient inpat ON info.inpatient_id = inpat.inpatient_id
INNER JOIN ods_wn_icu.icis_busi_patient pat ON pat.patient_id = inpat.patient_id
INNER JOIN ods_wn_icu.icis_base_catheter base ON cat.catheter_code = base.catheter_code
LEFT JOIN ods_wn_icu.icis_sys_dict_item item ON item.dict_code = base.catheter_group_dict
    AND base.catheter_group_dict = 'CRBSI'
    AND item.dict_group_code = 'ICIS_DICT_CATHETER_GROUP'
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

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_final;

CREATE TABLE tmp.tmp_icu_qctag_cath_final
(
    icu_cath_id varchar(64),
    icu_patient_id varchar(64),
    person_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    record_at timestamp,
    bld_cath_type_code varchar(64),
    bld_cath_type_no varchar(64),
    bld_cath_type_name varchar(128),
    bld_cath_flag varchar(8),
    bld_cath_days numeric(9,2),
    extubation_at timestamp,
    crbsi_flag varchar(8),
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

INSERT INTO tmp.tmp_icu_qctag_cath_final
(
    icu_cath_id,
    icu_patient_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    dept_id,
    dept_no,
    dept_name,
    record_at,
    bld_cath_type_code,
    bld_cath_type_no,
    bld_cath_type_name,
    bld_cath_flag,
    bld_cath_days,
    extubation_at,
    crbsi_flag,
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
  cat.CATHETER_RECORD_ID as icu_cath_id, 
  info.icu_record_id as icu_patient_id, 
  pat.patient_id as person_id, 
  inpat.his_inpatient_id as encounter_id, 
  null as encounter_type_code, 
  '4' as encounter_type_no, 
  '住院' as encounter_type_name, 
  null as dept_id, 
  info.current_dept_code as dept_no, 
  info.current_dept_name as dept_name, 
  cat.start_time as record_at,
  null as bld_cath_type_code, 
  null as bld_cath_type_no, 
  null as bld_cath_type_name, 
  case 
    when item.dict_code = 'CRBSI' then '98175' 
    else '98176' 
  end as bld_cath_flag, 
      round( 
    extract( 
      EPOCH 
      from 
        ( 
          coalesce(cat.end_time, now()) - cat.start_time 
        ) / 86400 
	    ):: numeric, 
	    2 
	  ) as bld_cath_days, 
  cat.end_time as extubation_at,
  case 
    when item.dict_code  = 'CRBSI' 
    and cat.infect_status_dict = '1' then '98175' 
    else '98176' 
  end as crbsi_flag, 
  '1' as current_status, 
  concat(org.id, '') as hosp_scope_soid, 
  concat(org.id, '') as hospital_soid, 
 'ICU' as sys_soid, 
  cat.is_del:: smallint as is_del, 
  now() as created_at, 
  now() as modified_at,
  now() as local_table_created_at,
  cat.lake_modified_at as lake_modified_at
FROM tmp.tmp_icu_qctag_cath_main m
INNER JOIN ods_wn_icu.icis_busi_catheter_record cat ON cat.CATHETER_RECORD_ID = m.icu_cath_id 
  inner join ods_wn_icu.icis_busi_icu_info info on cat.icu_record_id = info.icu_record_id 
  inner join ods_wn_icu.icis_busi_inpatient inpat on info.inpatient_id = inpat.inpatient_id 
  inner join ods_wn_icu.icis_busi_patient pat on pat.patient_id = inpat.patient_id 
  inner join ods_wn_icu.icis_base_catheter base on cat.catheter_code = base.catheter_code 
  --left join ods_wn_icu.icis_sys_dict_item item on item.dict_code = base.catheter_type_dict 
  --and item.dict_group_code = 'ICIS_DICT_CATHETER_GROUP' 
  left join ods_wn_icu.icis_sys_dict_item item on item.dict_code = base.catheter_group_dict  
  and  base.catheter_group_dict = 'CRBSI'
  AND item.dict_group_code = 'ICIS_DICT_CATHETER_GROUP'  -- 明确指定字典组
  left join ods_wn_icu.icis_config_icu_ward ward on ward.ward_code = info.icu_area_code 
  left join ods_wn_icu.icis_his_area hisarea on hisarea.area_code = ward.area_code 
  left join ods_wn_icu.icis_sys_enty ise on ise.beid = ward.beid
	  left join public.basedata_organization org on org.code = ise.code
    AND org.is_del='0'
;

DELETE FROM public.icu_qctag_cath t
USING tmp.tmp_icu_qctag_cath_main m
WHERE
    t.icu_cath_id = m.icu_cath_id
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.icu_qctag_cath
(
    icu_cath_id,
    icu_patient_id,
    person_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    dept_id,
    dept_no,
    dept_name,
    record_at,
    bld_cath_type_code,
    bld_cath_type_no,
    bld_cath_type_name,
    bld_cath_flag,
    bld_cath_days,
    crbsi_flag,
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
    f.icu_cath_id AS icu_cath_id,
    f.icu_patient_id AS icu_patient_id,
    f.person_id AS person_id,
    f.encounter_id AS encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.dept_id AS dept_id,
    f.dept_no AS dept_no,
    f.dept_name AS dept_name,
    f.record_at AS record_at,
    f.bld_cath_type_code AS bld_cath_type_code,
    f.bld_cath_type_no AS bld_cath_type_no,
    f.bld_cath_type_name AS bld_cath_type_name,
    f.bld_cath_flag AS bld_cath_flag,
    f.bld_cath_days AS bld_cath_days,
    f.crbsi_flag AS crbsi_flag,
    f.current_status AS current_status,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.local_table_created_at AS local_table_created_at, 
    f.lake_modified_at as source_table_created_at 
FROM tmp.tmp_icu_qctag_cath_final f
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_final;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_cath_main;

