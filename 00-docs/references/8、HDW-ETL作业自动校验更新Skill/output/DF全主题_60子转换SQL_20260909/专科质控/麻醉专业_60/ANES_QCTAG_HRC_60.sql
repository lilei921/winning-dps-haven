-- ============================================================
-- ANES_QCTAG_HRC 麻醉专业质控 HDW 抽取脚本
-- 目标表：public.anes_qctag_hrc
-- 源库：ods
-- 目标库：public
-- 规则：_HRC 按快照重建，STAT_DATE_AT 使用 CURRENT_DATE - 1，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_main;

CREATE TABLE tmp.tmp_anes_qctag_hrc_main
(
    report_detail_id varchar(64),
    stat_date_at varchar(8),
    hosp_scope_soid varchar(64),
    sys_soid varchar(64),
    hospital_soid varchar(64)
);

INSERT INTO tmp.tmp_anes_qctag_hrc_main
(
    report_detail_id,
    stat_date_at,
    hosp_scope_soid,
    sys_soid,
    hospital_soid
)
SELECT DISTINCT
    CAST(U.USERNAME || U.BEID AS varchar) AS report_detail_id,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') AS stat_date_at,
    CAST(org.id AS varchar) AS hosp_scope_soid,
    CAST('WN_SM' AS varchar) AS sys_soid,
    CAST(org.id AS varchar) AS hospital_soid
FROM ods_wn_sm.TH_BASIC_SYS_USER U
LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H ON U.BEID = H.BEID
LEFT JOIN public.basedata_organization org ON H.BEID = org.CODE
AND org.is_del='0';

DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_doctor;

CREATE TABLE tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_doctor
(
    userid varchar(50),
    beid varchar(50),
    anes_doctor_flag numeric
);

INSERT INTO tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_doctor
(
    userid,
    beid,
    anes_doctor_flag
)
select 
      t.USERID, 
      t.BEID, 
      1 as ANES_DOCTOR_FLAG 
    from 
      ods_wn_sm.TH_BASIC_SYS_USER_ROLE t 
      join ods_wn_sm.TH_BASIC_SYS_ROLE r on t.ROLEID = r.ID 
      and t.BEID = r.BEID 
    where 
      r.ROLETYPE = 'ANAES_DOCTOR'
;

DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_nurse;

CREATE TABLE tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_nurse
(
    userid varchar(50),
    beid varchar(50),
    anes_nurse_flag numeric
);

INSERT INTO tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_nurse
(
    userid,
    beid,
    anes_nurse_flag
)
select 
      t.USERID, 
      t.BEID, 
      1 as ANES_NURSE_FLAG 
    from 
      ods_wn_sm.TH_BASIC_SYS_USER_ROLE t 
      join ods_wn_sm.TH_BASIC_SYS_ROLE r on t.ROLEID = r.ID 
      and t.BEID = r.BEID 
    where 
      r.ROLETYPE = 'ANAES_NURSE'
;

DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_final;

CREATE TABLE tmp.tmp_anes_qctag_hrc_final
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
    anes_dept_flag varchar(8),
    anes_doctor_flag varchar(8),
    anes_nurse_flag varchar(8),
    cert_valid_flag varchar(8),
    on_duty_flag varchar(8),
    fixed_duty_flag varchar(8),
    hospital_area_id varchar(64),
    hospital_area_no varchar(64),
    hosp_scope_soid varchar(64),
    hospital_soid varchar(64),
    sys_soid varchar(64),
    is_del smallint,
    created_at timestamp,
    modified_at timestamp,
    sys_data_source varchar(32),
    is_sync varchar(8),
    local_created_at timestamp,
    local_modified_at timestamp,
    source_table_created_at varchar(64),
    local_table_created_at varchar(64)
);

INSERT INTO tmp.tmp_anes_qctag_hrc_final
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
    anes_dept_flag,
    anes_doctor_flag,
    anes_nurse_flag,
    cert_valid_flag,
    on_duty_flag,
    fixed_duty_flag,
    hospital_area_id,
    hospital_area_no,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT
    concat(U.USERNAME, U.BEID) as REPORT_DETAIL_ID,
    TO_CHAR(CURRENT_DATE - 1, 'YYYYMMDD') as STAT_DATE_AT,
    '01' as STAT_TYPE_NO,
    '日报' as STAT_TYPE_NAME,
    '01' as STAT_SOURCE_NO,
    '业务系统获取' as STAT_SOURCE_NAME,
    CURRENT_TIMESTAMP as STAT_DAT_VER,
    dept_org.org_id as DEPT_ID,
    D.DEPTID as DEPT_NO,
    D.NAME as DEPT_NAME,
    U.username as EMPLOYEE_ID,
    U.USERNAME as EMPLOYEE_NO,
    U.NAME as EMPLOYEE_NAME,
    case 
    when D.NAME like '%麻醉%' then '98175' 
    else '98176' 
  end as ANES_DEPT_FLAG,
    case 
    when adr.ANES_DOCTOR_FLAG = 1 then 1 
    else 0 
  end as ANES_DOCTOR_FLAG,
    case 
    when anr.ANES_NURSE_FLAG = 1 then 1 
    else 0 
  end as ANES_NURSE_FLAG,
    '98175' as CERT_VALID_FLAG,
    case 
    when U.ENABLE = 1 then '98175' 
    else '98176' 
  end as ON_DUTY_FLAG,
    '98175' as FIXED_DUTY_FLAG,
    coalesce(H.BEID, U.BEID) as HOSPITAL_AREA_ID,
    coalesce(H.CODE, U.BEID) as HOSPITAL_AREA_NO,
    org.id as HOSP_SCOPE_SOID,
    org.id as HOSPITAL_SOID,
    'WN_SM' as SYS_SOID,
    0 as IS_DEL,
    CURRENT_TIMESTAMP as CREATED_AT,
    CURRENT_TIMESTAMP as MODIFIED_AT,
    'WN_SM' as SYS_DATA_SOURCE,
    '1' as IS_SYNC,
    CURRENT_TIMESTAMP as LOCAL_CREATED_AT,
    CURRENT_TIMESTAMP as LOCAL_MODIFIED_AT,
    U.lake_modified_at as SOURCE_TABLE_CREATED_AT,
    CURRENT_TIMESTAMP as LOCAL_TABLE_CREATED_AT
from 
  ods_wn_sm.TH_BASIC_SYS_USER U 
  inner join tmp.tmp_anes_qctag_hrc_main m on (U.USERNAME || U.BEID) = m.REPORT_DETAIL_ID 
  left join ods_wn_sm.TH_BASIC_SYS_DEPT D on U.DEPTID = D.DEPTID 
  left join ods_win60.organization dept_org on D.DEPTID = dept_org.org_no and dept_org.is_del = 0 
  left join ods_wn_sm.TH_BASIC_SYS_ENTY H on U.BEID = H.BEID 
  left join public.basedata_organization org on H.BEID = org.CODE 
    AND org.is_del='0'
  left join tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_doctor adr on adr.USERID = U.USERNAME 
  and adr.BEID = U.BEID 
  left join tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_nurse anr on anr.USERID = U.USERNAME 
  and anr.BEID = U.BEID; 

;

DELETE FROM public.anes_qctag_hrc t
USING tmp.tmp_anes_qctag_hrc_main m
WHERE
    t.report_detail_id = m.report_detail_id
    AND t.stat_date_at = m.stat_date_at
    AND t.hosp_scope_soid = m.hosp_scope_soid
    AND t.sys_soid = m.sys_soid
;

INSERT INTO public.anes_qctag_hrc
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
    anes_dept_flag,
    anes_doctor_flag,
    anes_nurse_flag,
    cert_valid_flag,
    on_duty_flag,
    fixed_duty_flag,
    hospital_area_id,
    hospital_area_no,
    hosp_scope_soid,
    hospital_soid,
    sys_soid,
    is_del,
    created_at,
    modified_at,
    sys_data_source,
    is_sync,
    local_created_at,
    local_modified_at,
    source_table_created_at,
    local_table_created_at
)
SELECT
    DISTINCT ON (f.report_detail_id, f.stat_date_at, f.hosp_scope_soid, f.sys_soid)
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
    f.anes_dept_flag AS anes_dept_flag,
    f.anes_doctor_flag AS anes_doctor_flag,
    f.anes_nurse_flag AS anes_nurse_flag,
    f.cert_valid_flag AS cert_valid_flag,
    f.on_duty_flag AS on_duty_flag,
    f.fixed_duty_flag AS fixed_duty_flag,
    f.hospital_area_id AS hospital_area_id,
    f.hospital_area_no AS hospital_area_no,
    f.hosp_scope_soid AS hosp_scope_soid,
    f.hospital_soid AS hospital_soid,
    f.sys_soid AS sys_soid,
    f.is_del AS is_del,
    f.created_at AS created_at,
    f.modified_at AS modified_at,
    f.sys_data_source AS sys_data_source,
    f.is_sync AS is_sync,
    f.local_created_at AS local_created_at,
    f.local_modified_at AS local_modified_at,
    f.source_table_created_at AS source_table_created_at,
    f.local_table_created_at AS local_table_created_at
FROM tmp.tmp_anes_qctag_hrc_final f
INNER JOIN tmp.tmp_anes_qctag_hrc_main m
    ON f.report_detail_id = m.report_detail_id
        AND f.stat_date_at = m.stat_date_at
        AND f.hosp_scope_soid = m.hosp_scope_soid
        AND f.sys_soid = m.sys_soid
ORDER BY
    f.report_detail_id, f.stat_date_at, f.hosp_scope_soid, f.sys_soid
;

DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_nurse;

DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_temp_anes_qctag_hrc_doctor;

DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_final;

DROP TABLE IF EXISTS tmp.tmp_anes_qctag_hrc_main;

