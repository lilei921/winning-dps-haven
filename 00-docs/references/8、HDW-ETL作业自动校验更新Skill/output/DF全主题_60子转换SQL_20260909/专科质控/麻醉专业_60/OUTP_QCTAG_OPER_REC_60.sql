-- ============================================================
-- OUTP_QCTAG_OPER_REC 麻醉专业质控 HDW 抽取脚本
-- 目标表：public.outp_qctag_oper_rec
-- 源库：ods
-- 目标库：public
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影
-- ============================================================
DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_main;

CREATE TABLE tmp.tmp_outp_qctag_oper_rec_main
(
    oper_exec_id varchar(64),
    sys_soid varchar(64),
    hosp_scope_soid varchar(64),
    regoptid varchar(64)
);

INSERT INTO tmp.tmp_outp_qctag_oper_rec_main
(
    oper_exec_id,
    sys_soid,
    hosp_scope_soid,
    regoptid
)
SELECT DISTINCT
    CAST(A.REGOPTID AS varchar) AS oper_exec_id,
    CAST('WN_SM' AS varchar) AS sys_soid,
  --  CAST('' AS varchar) AS hosp_scope_soid,
    org.id AS HOSP_SCOPE_SOID,  
    CAST(A.REGOPTID AS varchar) AS regoptid
FROM ods_wn_sm.TH_BUSI_OPERATION_INFO A
  left join ods_wn_sm.th_basic_sys_enty D on A.BEID = D.BEID 
  left join public.basedata_organization org on D.CODE = org.code
    AND org.is_del='0'
WHERE A.lake_modified_at >= ${QCTAG_INCREMENT_TIME}
;

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_temp_surg_opt_opername;

CREATE TABLE tmp.tmp_outp_qctag_oper_rec_temp_surg_opt_opername
(
    docid varchar(50),
    operdefid varchar(80),
    editname varchar(600)
);

INSERT INTO tmp.tmp_outp_qctag_oper_rec_temp_surg_opt_opername
(
    docid,
    operdefid,
    editname
)
select t.DOCID,
                max(t.OPERDEFID) as OPERDEFID,
                max(t.EDITNAME)  as EDITNAME
        from ods_wn_sm.TH_BUSI_EVT_OPT_OPERNAME t
        group by t.DOCID
;

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_temp_surg_staff_06;

CREATE TABLE tmp.tmp_outp_qctag_oper_rec_temp_surg_staff_06
(
    docid varchar(50),
    userloginname varchar(80),
    name varchar(80)
);

INSERT INTO tmp.tmp_outp_qctag_oper_rec_temp_surg_staff_06
(
    docid,
    userloginname,
    name
)
select t.DOCID,
                max(t.USERLOGINNAME) as USERLOGINNAME,
                max(t.NAME)          as NAME
        from ods_wn_sm.TH_BUSI_EVT_OPT_STAFF t
        where t.OPERATORTYPE = '06'
        group by t.DOCID
;

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_final;

CREATE TABLE tmp.tmp_outp_qctag_oper_rec_final
(
    oper_exec_id varchar(64),
    encounter_id varchar(64),
    encounter_type_code varchar(64),
    encounter_type_no varchar(64),
    encounter_type_name varchar(128),
    person_id varchar(64),
    full_name varchar(128),
    gender_code varchar(64),
    gender_no varchar(64),
    gender_name varchar(128),
    oper_dept_id varchar(64),
    oper_dept_no varchar(32),
    oper_dept_name varchar(64),
    oper_end_at timestamp,
    oper_oprt_code varchar(64),
    oper_oprt_no varchar(128),
    oper_oprt_name varchar(256),
    oper_id varchar(64),
    oper_no varchar(64),
    oper_name varchar(128),
    oper_level_code varchar(64),
    oper_level_no varchar(64),
    oper_level_name varchar(128),
    cmpl_flag varchar(8),
    oper_cmpl_type_no varchar(32),
    oper_cmpl_type_name varchar(64),
    incis_c1_surg_flag varchar(8),
    oper_cmpl_flag varchar(8),
    current_status varchar(64),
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

INSERT INTO tmp.tmp_outp_qctag_oper_rec_final
(
    oper_exec_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    gender_code,
    gender_no,
    gender_name,
    oper_dept_id,
    oper_dept_no,
    oper_dept_name,
    oper_end_at,
    oper_oprt_code,
    oper_oprt_no,
    oper_oprt_name,
    oper_id,
    oper_no,
    oper_name,
    oper_level_code,
    oper_level_no,
    oper_level_name,
    cmpl_flag,
    oper_cmpl_type_no,
    oper_cmpl_type_name,
    incis_c1_surg_flag,
    oper_cmpl_flag,
    current_status,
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
    A.REGOPTID AS OPER_EXEC_ID,
    A.INHOSPITALNO AS ENCOUNTER_ID,
    '138138' AS ENCOUNTER_TYPE_CODE,
    '1' AS ENCOUNTER_TYPE_NO,
    '门诊' AS ENCOUNTER_TYPE_NAME,
    A.PATIENTID AS PERSON_ID,
    A.NAME AS FULL_NAME,
    CASE WHEN A.SEX='男' THEN '50602' WHEN A.SEX='女' THEN '50603' ELSE '50604' END AS
GENDER_CODE,
    CASE WHEN A.SEX='男' THEN '50602' WHEN A.SEX='女' THEN '50603' ELSE '50604' END AS GENDER_NO,
    A.SEX AS GENDER_NAME,
    oper_dept_org.org_id AS OPER_DEPT_ID,
    B.OPERATINGROOMID AS OPER_DEPT_NO,
    B.OPERATINGROOMNAME AS OPER_DEPT_NAME,
    CASE WHEN TRIM(C.OPERENDTIME::TEXT) = '' THEN NULL ELSE C.OPERENDTIME::TIMESTAMP END AS OPER_END_AT,
    oo.OPERDEFID AS OPER_OPRT_CODE,
    oo.OPERDEFID AS OPER_OPRT_NO,
    oo.EDITNAME AS OPER_OPRT_NAME,
    s06.USERLOGINNAME AS OPER_ID,
    s06.USERLOGINNAME AS OPER_NO,
    s06.NAME AS OPER_NAME,
    CASE WHEN  ssdj.CODENAME='一级手术' THEN '64656' WHEN  ssdj.CODENAME='二级手术' THEN '136617' WHEN
ssdj.CODENAME='三级手术' THEN '136618' WHEN  ssdj.CODENAME='四级手术' THEN '136619' ELSE '0' END AS
OPER_LEVEL_CODE,
    ssdj.CODEVALUE AS OPER_LEVEL_NO,
    ssdj.CODENAME AS OPER_LEVEL_NAME,
    '' AS CMPL_FLAG,
    '' AS OPER_CMPL_TYPE_NO,
    '' AS OPER_CMPL_TYPE_NAME,
    '' AS INCIS_C1_SURG_FLAG,
    '' AS OPER_CMPL_FLAG,
    CASE WHEN A.STATE='08' THEN '2' ELSE '1' END AS CURRENT_STATUS,
   -- '' AS HOSP_SCOPE_SOID,
    org.id AS HOSP_SCOPE_SOID, 
    org.id AS HOSPITAL_SOID, 
   -- A.BEID  AS HOSPITAL_SOID,
    'WN_SM' AS SYS_SOID,
    '0' AS IS_DEL,
    CASE WHEN TRIM(A.CREATETIME2::TEXT) = '' THEN NULL ELSE A.CREATETIME2::TIMESTAMP END as CREATED_AT,
    CASE WHEN TRIM(A.CREATETIME2::TEXT) = '' THEN NULL ELSE A.CREATETIME2::TIMESTAMP END as MODIFIED_AT,
    'WN_SM_SURG' as SYS_DATA_SOURCE,
    '1' as IS_SYNC,
    CURRENT_TIMESTAMP as LOCAL_CREATED_AT,
    CURRENT_TIMESTAMP as LOCAL_MODIFIED_AT,
    CASE WHEN TRIM(A.LAKE_MODIFIED_AT::TEXT) = '' THEN NULL ELSE A.LAKE_MODIFIED_AT::TIMESTAMP END as SOURCE_TABLE_CREATED_AT,
    CURRENT_TIMESTAMP as LOCAL_TABLE_CREATED_AT
from ods_wn_sm.TH_BUSI_OPERATION_INFO A
inner join tmp.tmp_outp_qctag_oper_rec_main m on A.REGOPTID = m.REGOPTID
inner join ods_wn_sm.TH_BUSI_OPERATION_SCHED B on A.REGOPTID = B.REGOPTID
left join ods_win60.organization oper_dept_org on B.OPERATINGROOMID = oper_dept_org.org_no and oper_dept_org.is_del = 0
inner join ods_wn_sm.TH_BUSI_DOC_ANAES_REC C on A.REGOPTID = C.REGOPTID
left join ods_wn_sm.TH_DICT_ITEM ssdj on A.OPTLEVEL = ssdj.CODEVALUE and ssdj.GROUPID = 'optLevelList'
left join tmp.tmp_outp_qctag_oper_rec_temp_surg_opt_opername oo on oo.DOCID = C.ANARECORDID
left join tmp.tmp_outp_qctag_oper_rec_temp_surg_staff_06 s06 on s06.DOCID = C.ANARECORDID
left join ods_wn_sm.th_basic_sys_enty D on A.BEID = D.BEID 
left join public.basedata_organization org on D.CODE = org.code AND org.is_del='0'
WHERE A.OPERSOURCE = 1; 

DELETE FROM public.outp_qctag_oper_rec t
USING tmp.tmp_outp_qctag_oper_rec_main m
WHERE
    t.oper_exec_id = m.oper_exec_id
    AND t.sys_soid = m.sys_soid
    AND t.hosp_scope_soid = m.hosp_scope_soid
;

INSERT INTO public.outp_qctag_oper_rec
(
    oper_exec_id,
    encounter_id,
    encounter_type_code,
    encounter_type_no,
    encounter_type_name,
    person_id,
    full_name,
    gender_code,
    gender_no,
    gender_name,
    oper_dept_id,
    oper_dept_no,
    oper_dept_name,
    oper_end_at,
    oper_oprt_code,
    oper_oprt_no,
    oper_oprt_name,
    oper_id,
    oper_no,
    oper_name,
    oper_level_code,
    oper_level_no,
    oper_level_name,
    cmpl_flag,
    oper_cmpl_type_no,
    oper_cmpl_type_name,
    incis_c1_surg_flag,
    oper_cmpl_flag,
    current_status,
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
    DISTINCT ON (f.oper_exec_id, f.sys_soid, f.hosp_scope_soid)
    f.oper_exec_id AS oper_exec_id,
    f.encounter_id AS encounter_id,
    f.encounter_type_code AS encounter_type_code,
    f.encounter_type_no AS encounter_type_no,
    f.encounter_type_name AS encounter_type_name,
    f.person_id AS person_id,
    f.full_name AS full_name,
    f.gender_code AS gender_code,
    f.gender_no AS gender_no,
    f.gender_name AS gender_name,
    f.oper_dept_id AS oper_dept_id,
    f.oper_dept_no AS oper_dept_no,
    f.oper_dept_name AS oper_dept_name,
    f.oper_end_at AS oper_end_at,
    f.oper_oprt_code AS oper_oprt_code,
    f.oper_oprt_no AS oper_oprt_no,
    f.oper_oprt_name AS oper_oprt_name,
    f.oper_id AS oper_id,
    f.oper_no AS oper_no,
    f.oper_name AS oper_name,
    f.oper_level_code AS oper_level_code,
    f.oper_level_no AS oper_level_no,
    f.oper_level_name AS oper_level_name,
    f.cmpl_flag AS cmpl_flag,
    f.oper_cmpl_type_no AS oper_cmpl_type_no,
    f.oper_cmpl_type_name AS oper_cmpl_type_name,
    f.incis_c1_surg_flag AS incis_c1_surg_flag,
    f.oper_cmpl_flag AS oper_cmpl_flag,
    f.current_status AS current_status,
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
FROM tmp.tmp_outp_qctag_oper_rec_final f
INNER JOIN tmp.tmp_outp_qctag_oper_rec_main m
    ON f.oper_exec_id = m.oper_exec_id
        AND f.sys_soid = m.sys_soid
        AND f.hosp_scope_soid = m.hosp_scope_soid
ORDER BY
    f.oper_exec_id, f.sys_soid, f.hosp_scope_soid
;

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_temp_surg_staff_06;

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_temp_surg_opt_opername;

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_final;

DROP TABLE IF EXISTS tmp.tmp_outp_qctag_oper_rec_main;

