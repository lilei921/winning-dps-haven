-- ============================================================
-- ICU_QCTAG_HRC 重症医学专业质控 HDW 抽取脚本
-- 目标表: public.icu_qctag_hrc
-- 源库: ods
-- 目标库: public
-- 规则: _HRC 按快照重建且 STAT_DATE_AT 按 CURRENT_DATE - 1 取值；flag 字段按 98175=是、98176=否 输出；不使用通配字段和公共表表达式。
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_icu_qctag_hrc_main;

CREATE TABLE tmp.tmp_icu_qctag_hrc_main
(
    report_detail_id varchar(64),
    stat_date_at varchar(8),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64)
);

INSERT INTO tmp.tmp_icu_qctag_hrc_main
(
    report_detail_id,
    stat_date_at,
    hosp_scope_soid,
    sys_soid
)
SELECT DISTINCT
    ise.name || '|' || to_char(CURRENT_DATE - 1, 'YYYYMMDD') || '|' || ward.ward_code || '|' || us.username AS report_detail_id,
    to_char(CURRENT_DATE - 1, 'YYYYMMDD') AS stat_date_at,
    concat(org.id, '') AS hosp_scope_soid,
    'ICU' AS sys_soid
FROM ods_wn_icu.icis_sys_user us
INNER JOIN ods_wn_icu.icis_config_user_ward ward ON us.username = ward.username
LEFT JOIN ods_wn_icu.icis_his_area hisarea ON hisarea.area_code = ward.ward_code
LEFT JOIN ods_wn_icu.icis_sys_enty ise ON ise.beid = us.beid
LEFT JOIN public.basedata_organization org ON org.code = ise.code
    AND org.is_del='0'
WHERE us.enable = '1'
    AND (
        us.in_area_time IS NULL
        OR date_trunc('month', us.in_area_time) = date_trunc('month', current_timestamp)
    )
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_hrc_employee;

CREATE TABLE tmp.tmp_icu_qctag_hrc_employee
(
    employee_no varchar(64),
    employee_id varchar(64)
);

INSERT INTO tmp.tmp_icu_qctag_hrc_employee
(
    employee_no,
    employee_id
)
SELECT
    de.employee_no,
    MIN(CAST(de.employee_id AS varchar)) AS employee_id
FROM public.dict_employee de
WHERE de.sys_soid <> 'ALL'
    AND de.is_del = '0'
GROUP BY
    de.employee_no;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_hrc_final;

CREATE TABLE tmp.tmp_icu_qctag_hrc_final
(
    report_detail_id varchar(64),
    stat_date_at varchar(8),
    stat_type_no varchar(64),
    stat_type_name varchar(64),
    stat_source_no varchar(64),
    stat_source_name varchar(64),
    stat_dat_ver timestamp,
    dept_id varchar(64),
    dept_no varchar(32),
    dept_name varchar(64),
    employee_id varchar(64),
    employee_no varchar(64),
    employee_name varchar(128),
    employee_type_code varchar(64),
    employee_type_no varchar(64),
    employee_type_name varchar(128),
    is_icu_doctor varchar(8),
    is_icu_nurse varchar(8),
    on_duty_flag varchar(8),
    full_time_flag varchar(8),
    work_days numeric(9,2),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    local_created_at timestamp,
    local_table_created_at varchar(64),
    lake_modified_at timestamp
);

INSERT INTO tmp.tmp_icu_qctag_hrc_final
(
    report_detail_id,
    stat_date_at,
    stat_type_no,
    stat_type_name,
    stat_source_no,
    stat_source_name,
    stat_dat_ver,
    dept_id,
    dept_no,
    dept_name,
    employee_id,
    employee_no,
    employee_name,
    employee_type_code,
    employee_type_no,
    employee_type_name,
    is_icu_doctor,
    is_icu_nurse,
    on_duty_flag,
    full_time_flag,
    work_days,
    hospital_area_id,
    hospital_area_no,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_created_at,
    local_table_created_at,
    lake_modified_at
)
select
    ise.name ||'|' || to_char(CURRENT_DATE - 1, 'YYYYMMDD')||'|' || ward.ward_code ||'|' || us.username as report_detail_id,
    to_char(CURRENT_DATE - 1, 'YYYYMMDD') as stat_date_at,
    '02' as stat_type_no,
    null as stat_type_name,
    '01' as stat_source_no,
    null as stat_source_name,
    now() as stat_dat_ver,
    null as dept_id,
    us.deptid as dept_no,
    us.deptname as dept_name,
    de.employee_id as employee_id,
    us.username as employee_no,
    us.name as employee_name,
    null as employee_type_code,
    us.usertype as employee_type_no,
    case when us.usertype='OPERATOR_ADMIN'
    then '运营管理员'
    when us.usertype='ADMIN'
    then '系统管理员'
    when us.usertype='DOCTOR'
    then '医生'
    when us.usertype='NURSE'
    then '护士'
    when us.usertype='HEAD_NURSE'
    then '护士长'
    when us.usertype='ANAES_DIRECTOR'
    then '主任医生'
    else '' end as employee_type_name,
    case when (us.usertype='DOCTOR' or us.usertype='ANAES_DIRECTOR')
    then '98175' else '98176' end as is_icu_doctor,
    case when (us.usertype='NURSE' or us.usertype='HEAD_NURSE')
    then '98175' else '98176' end as is_icu_nurse,
    case when us.in_area_time <= current_timestamp
    then '98175' else '98176' end as on_duty_flag,
    case when us.customer_type ='2'
    then '98176' else '98175' end as full_time_flag,
    null as work_days,
    null as hospital_area_id,
    null as hospital_area_no,
  concat(org.id, '') as hosp_scope_soid, 
  concat(org.id, '') as hospital_soid, 
 'ICU' as sys_soid, 
    case when us.lake_del_flag = '0' then 0 else 1 end as is_del, 
    now() as created_at, 
    now() as modified_at,
	 now() as local_created_at,
	now() as local_table_created_at,
	us.lake_modified_at as lake_modified_at
FROM tmp.tmp_icu_qctag_hrc_main m
INNER JOIN ods_wn_icu.icis_sys_user us ON TRUE
inner join ods_wn_icu.icis_config_user_ward ward
on us.username = ward.username
left join ods_wn_icu.icis_his_area hisarea on hisarea.area_code = ward.ward_code 
left join ods_wn_icu.icis_sys_enty ise on ise.beid = us.beid
left join public.basedata_organization org on org.code = ise.code
    AND org.is_del='0'
left join tmp.tmp_icu_qctag_hrc_employee de on us.username=de.employee_no
where us.enable = '1' 
and (us.in_area_time is null 
or date_trunc('month', us.in_area_time) = date_trunc('month', current_timestamp))
AND m.report_detail_id = ise.name || '|' || to_char(CURRENT_DATE - 1, 'YYYYMMDD') || '|' || ward.ward_code || '|' || us.username
AND m.stat_date_at = to_char(CURRENT_DATE - 1, 'YYYYMMDD')
;

DELETE FROM public.icu_qctag_hrc t
USING tmp.tmp_icu_qctag_hrc_main m
WHERE
    t.report_detail_id = m.report_detail_id
    AND t.stat_date_at = m.stat_date_at
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.icu_qctag_hrc
(
    report_detail_id,
    stat_date_at,
    stat_type_no,
    stat_type_name,
    stat_source_no,
    stat_source_name,
    stat_dat_ver,
    dept_id,
    dept_no,
    dept_name,
    employee_id,
    employee_no,
    employee_name,
    employee_type_code,
    employee_type_no,
    employee_type_name,
    is_icu_doctor,
    is_icu_nurse,
    on_duty_flag,
    full_time_flag,
    work_days,
    hospital_area_id,
    hospital_area_no,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    local_created_at,
    local_table_created_at,
    source_table_created_at
)
SELECT
    f.report_detail_id AS report_detail_id,
    f.stat_date_at AS stat_date_at,
    f.stat_type_no AS stat_type_no,
    f.stat_type_name AS stat_type_name,
    f.stat_source_no AS stat_source_no,
    f.stat_source_name AS stat_source_name,
    f.stat_dat_ver AS stat_dat_ver,
    f.dept_id AS dept_id,
    f.dept_no AS dept_no,
    f.dept_name AS dept_name,
    f.employee_id AS employee_id,
    f.employee_no AS employee_no,
    f.employee_name AS employee_name,
    f.employee_type_code AS employee_type_code,
    f.employee_type_no AS employee_type_no,
    f.employee_type_name AS employee_type_name,
    f.is_icu_doctor AS is_icu_doctor,
    f.is_icu_nurse AS is_icu_nurse,
    f.on_duty_flag AS on_duty_flag,
    f.full_time_flag AS full_time_flag,
    f.work_days AS work_days,
    f.hospital_area_id AS hospital_area_id,
    f.hospital_area_no AS hospital_area_no,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.local_created_at AS local_created_at,
    f.local_table_created_at AS local_table_created_at,
    f.lake_modified_at AS source_table_created_at
FROM tmp.tmp_icu_qctag_hrc_final f
;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_hrc_final;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_hrc_main;

DROP TABLE IF EXISTS tmp.tmp_icu_qctag_hrc_employee;

