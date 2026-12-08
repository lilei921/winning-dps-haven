-- group: QC-临床检验专业 
-- job_id: 493921621293103107 
-- job_name: MEDTECH_LIS_QCTAG_RPT_60 
-- job_update_time: 2026-07-06 15:47:22 
-- exported_at: 2026-07-07T10:28:10 
-- ============================================================ 
-- MEDTECH_LIS_QCTAG_RPT FIXED SQL 
-- Generated: Database-verified column additions 
-- Timestamp: 2026-06-13 
-- ============================================================ 
-- ============================================================ 
-- MEDTECH_LIS_QCTAG_RPT 医技检验质控 HDW 抽取脚本 
-- 目标表：public.medtech_lis_qctag_rpt 
-- 源库：ods 
-- 目标库：public 
-- 规则：主临时表按 lake_modified_at >= ${QCTAG_INCREMENT_TIME} 捕获增量主键，临时表显式建表并显式列投影  
-- 变更(PL_60805_V24_20240102 需求号238211)：新增 SAMPLED_AT 标本采集时间、PRE_ANALYTIC_TAT_MIN 检验前周转时长分钟数、INTRA_ANALYTIC_TAT_MIN 实验室内周转时长分钟数  
--   SAMPLED_AT             <- dv_qt_report_list.sampletime(标本采样时间)  
--   SIGN_AT(标本签收时间)  <- dv_qt_report_list.workersigntime(工作字段签名时间)，驱动 TAT 计算(原为 NULL)  
--   PRE_ANALYTIC_TAT_MIN   = SIGN_AT - SAMPLED_AT (分钟)  
--   INTRA_ANALYTIC_TAT_MIN = PUBLISH_AT - SIGN_AT (分钟) 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_main; 

CREATE TABLE 
  tmp.tmp_medtech_lis_qctag_rpt_main ( 
    lis_qctag_rpt_id varchar(64), 
    hosp_scope_soid varchar(64), 
    sys_soid varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_medtech_lis_qctag_rpt_main (lis_qctag_rpt_id, hosp_scope_soid, sys_soid) 
SELECT 
  DISTINCT case 
    when ( 
      t.qt_work_group_code is null 
      or t.qt_pattype_code is null 
    ) then concat_ws('_', t.serialno:: varchar, t.applyno) 
    else concat_ws( 
      '_', 
      t.serialno:: varchar, 
      t.applyno, 
      t.qt_pattype_code, 
      t.qt_work_group_code 
    ) 
  end AS LIS_QCTAG_RPT_ID, 
  COALESCE(bop.parent_id, bop.id) AS HOSP_SCOPE_SOID, 
  case 
    when t.subsyscode = 'BIS' then 'WN_SX' 
    else 'WN_LIS' 
  end AS SYS_SOID 
FROM 
  ods_wn_lis.dv_qt_report_list t 
  inner join public.basedata_organization bop on (t.hospitalcode = bop.code) 
  AND bop.is_del = '0' 
  left join ods_wn_lis.slave ss on ( 
    t.wardorreg = ss.slaveno 
    and t.hospitalcode = ss.hospitalcode 
    and t.subsyscode = ss.subsyscode 
    and ss.classcode = '病人类型' 
  ) 
WHERE 
  ( 
    t.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ss.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_final; 

CREATE TABLE 
  tmp.tmp_medtech_lis_qctag_rpt_final ( 
    lis_qctag_rpt_id varchar(64), 
    medtech_rpt_id varchar(64), 
    medtech_rpt_no varchar(64), 
    qt_work_group_id varchar(32), 
    qt_work_group_no varchar(32), 
    qt_work_group_name varchar(64), 
    test_cat_no varchar(64), 
    test_cat_name varchar(128), 
    person_id varchar(64), 
    empi_id varchar(64), 
    baby_flag varchar(8), 
    newborn_no varchar(64), 
    pat_prop_id varchar(64), 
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
    specimen_type_no varchar(64), 
    specimen_type_name varchar(128), 
    sample_desc_id varchar(64), 
    sample_desc_name varchar(128), 
    attendant_sign_at timestamp, 
    group_sign_at timestamp, 
    group_sec_sign_at timestamp, 
    in_at timestamp, 
    inst_group_id varchar(64), 
    inst_group_name varchar(128), 
    first_pub_at timestamp, 
    publish_at timestamp, 
    recovery_flag varchar(8), 
    recovery_at timestamp, 
    recovery_by_no varchar(64), 
    recovery_by_name varchar(128), 
    pub_recovery numeric(9, 2), 
    recovery_content varchar(256), 
    his_charging_item_group_no varchar(512), 
    his_charging_item_group_name varchar(4000), 
    charge_amount numeric(9, 2), 
    auto_verify_flag varchar(8), 
    abnormal_flag varchar(8), 
    critical_flag varchar(8), 
    incorrect_rpt_flag varchar(8), 
    correct_flag varchar(8), 
    critical_circulate_flag varchar(8), 
    cv_report_ontime_item_flag varchar(8), 
    urgent_flag varchar(8), 
    cbc_flag varchar(8), 
    abg_flag varchar(8), 
    e_exam_flag varchar(8), 
    submi_t_rpt_45m_flag varchar(8), 
    blood_culture_flag varchar(8), 
    biohazard_flag varchar(8), 
    lab_dept_flag varchar(8), 
    statistic_flag varchar(8), 
    qt_print_access_status varchar(8), 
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
    inst_id bigint, 
    inst_no varchar(64), 
    inst_name varchar(64), 
    tech_no varchar(20), 
    critical_need_circulate_flag varchar(8), 
    local_table_created_at timestamp, 
    source_table_created_at timestamp, 
    test_cat_id varchar(64), 
    -- ADDED 
    pat_prop_no varchar(64), 
    -- ADDED 
    specimen_type_id varchar(64), 
    -- ADDED 
    specimen_id varchar(64), 
    -- ADDED 
    specimen_no varchar(64), 
    -- ADDED 
    specimen_name varchar(128), 
    -- ADDED 
    sample_desc_no varchar(64), 
    -- ADDED 
    inst_group_no varchar(64), 
    -- ADDED 
    his_charging_item_group_id varchar(512), 
    -- ADDED 
    serial_no integer, 
    -- ADDED 
    sign_at timestamp, -- ADDED 原为 NULL，现映射 workersigntime 
    sampled_at timestamp, -- 新增 标本采集时间 
    pre_analytic_tat_min numeric(9, 2), -- 新增 检验前周转时长分钟数(SIGN_AT-SAMPLED_AT) 
    intra_analytic_tat_min numeric(9, 2) -- 新增 实验室内周转时长分钟数(PUBLISH_AT-SIGN_AT) 
  ); 

INSERT INTO 
  tmp.tmp_medtech_lis_qctag_rpt_final ( 
    lis_qctag_rpt_id, 
    medtech_rpt_id, 
    medtech_rpt_no, 
    qt_work_group_id, 
    qt_work_group_no, 
    qt_work_group_name, 
    test_cat_no, 
    test_cat_name, 
    person_id, 
    empi_id, 
    baby_flag, 
    newborn_no, 
    pat_prop_id, 
    pat_prop_name, 
    qt_pat_type_no, 
    qt_pat_type_name, 
    phone, 
    contact_addr_detail, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    omrn, 
    his_req_no, 
    specimen_type_no, 
    specimen_type_name, 
    sample_desc_id, 
    sample_desc_name, 
    attendant_sign_at, 
    group_sign_at, 
    group_sec_sign_at, 
    in_at, 
    inst_group_id, 
    inst_group_name, 
    first_pub_at, 
    publish_at, 
    recovery_flag, 
    recovery_at, 
    recovery_by_no, 
    recovery_by_name, 
    pub_recovery, 
    recovery_content, 
    his_charging_item_group_no, 
    his_charging_item_group_name, 
    charge_amount, 
    auto_verify_flag, 
    abnormal_flag, 
    critical_flag, 
    incorrect_rpt_flag, 
    correct_flag, 
    critical_circulate_flag, 
    cv_report_ontime_item_flag, 
    urgent_flag, 
    cbc_flag, 
    abg_flag, 
    e_exam_flag, 
    submi_t_rpt_45m_flag, 
    blood_culture_flag, 
    biohazard_flag, 
    lab_dept_flag, 
    statistic_flag, 
    qt_print_access_status, 
    ref_inst_code, 
    test_inst_code, 
    current_status, 
    hospital_area_id, 
    hospital_area_no, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    inst_id, 
    inst_no, 
    inst_name, 
    tech_no, 
    critical_need_circulate_flag, 
    local_table_created_at, 
    source_table_created_at, 
    test_cat_id, 
    pat_prop_no, 
    specimen_type_id, 
    specimen_id, 
    specimen_no, 
    specimen_name, 
    sample_desc_no, 
    inst_group_no, 
    his_charging_item_group_id, 
    serial_no, 
    sign_at, 
    sampled_at, -- 新增 标本采集时间 
    pre_analytic_tat_min, -- 新增 检验前周转时长分钟数 
    intra_analytic_tat_min -- 新增 实验室内周转时长分钟数 
  ) 
SELECT 
  case 
    when ( 
      t.qt_work_group_code is null 
      or t.qt_pattype_code is null 
    ) then concat_ws('_', t.serialno:: varchar, t.applyno) 
    else concat_ws( 
      '_', 
      t.serialno:: varchar, 
      t.applyno, 
      t.qt_pattype_code, 
      t.qt_work_group_code 
    ) 
  end AS LIS_QCTAG_RPT_ID, 
  t.applyno AS MEDTECH_RPT_ID, 
  t.applyno AS MEDTECH_RPT_NO, 
  COALESCE(t.qt_work_group_code, '') AS QT_WORK_GROUP_ID, 
  COALESCE(t.qt_work_group_code, '') AS QT_WORK_GROUP_NO, 
  COALESCE(t.qt_work_group_name, '') AS QT_WORK_GROUP_NAME, 
  t.examcode AS TEST_CAT_NO, 
  t.examname AS TEST_CAT_NAME, 
  t.patientid AS PERSON_ID, 
  t.empiid AS EMPI_ID, 
  CASE 
    WHEN t.babyflag = 1 THEN '98175' 
    ELSE '98176' 
  END AS BABY_FLAG, 
  t.yexh AS NEWBORN_NO, 
  t.patpropcode AS PAT_PROP_ID, 
  t.patpropname AS PAT_PROP_NAME, 
  t.qt_pattype_code AS QT_PAT_TYPE_NO, 
  t.qt_pattype_name AS QT_PAT_TYPE_NAME, 
  t.m_phone AS PHONE, 
  t.address AS CONTACT_ADDR_DETAIL, 
  t.cureno AS ENCOUNTER_ID, 
  case 
    when ss.slavename = '门诊' then '138138' 
    when ss.slavename = '急诊' then '138139' 
    when ss.slavename = '体检' then '138140' 
    when ss.slavename = '住院' then '145235' 
    when ss.slavename = '家床' then '145236' 
    else '138141' 
  end AS ENCOUNTER_TYPE_CODE, 
  t.wardorreg AS ENCOUNTER_TYPE_NO, 
  t.wardorregname AS ENCOUNTER_TYPE_NAME, 
  t.hospno AS OMRN, 
  t.orgapplyno AS HIS_REQ_NO, 
  t.mainsamplecode AS SPECIMEN_TYPE_NO, 
  t.mainsamplename AS SPECIMEN_TYPE_NAME, 
  t.sampledesccode AS SAMPLE_DESC_ID, 
  t.sampledescname AS SAMPLE_DESC_NAME, 
  case 
    when t.workersigntime is null then now() 
    else t.workersigntime 
  end AS ATTENDANT_SIGN_AT, 
  t.groupsigntime AS GROUP_SIGN_AT, 
  t.groupsecsigntime AS GROUP_SEC_SIGN_AT, 
  t.receivetime AS IN_AT, 
  t.instgroupcode AS INST_GROUP_ID, 
  t.instgroupname AS INST_GROUP_NAME, 
  t.firstpubtime AS FIRST_PUB_AT, 
  t.pubdatetime AS PUBLISH_AT, 
  CASE 
    WHEN COALESCE(t.recycleflag, 0) != 0 THEN '98175' 
    ELSE '98176' 
  END AS RECOVERY_FLAG, 
  t.recycletime AS RECOVERY_AT, 
  t.recycleuserid AS RECOVERY_BY_NO, 
  t.recycleusername AS RECOVERY_BY_NAME, 
  t.pub_recycle:: NUMERIC(9, 2) AS PUB_RECOVERY, 
  t.recyclecontent AS RECOVERY_CONTENT, 
  t.hisordercode AS HIS_CHARGING_ITEM_GROUP_NO, 
  t.hisordername AS HIS_CHARGING_ITEM_GROUP_NAME, 
  t.chargeamount AS CHARGE_AMOUNT, 
  CASE 
    WHEN t.autoverifyflag = '1' THEN '98175' 
    ELSE '98176' 
  END AS AUTO_VERIFY_FLAG, 
  -- FIXED: ABNORMAL_FLAG - 从 lis_result 表获取异常标志（highlowflag='H'/'L'/'HH'/'LL'等表示异常） 
  CASE 
    WHEN EXISTS ( 
      SELECT 
        1 
      FROM 
        ods_wn_lis.lis_result lr 
      WHERE 
        lr.applyno = t.applyno 
        AND lr.hospitalcode = t.hospitalcode 
        AND lr.highlowflag IN ('H', 'L', 'HH', 'LL', 'A') 
    ) THEN '98175' 
    ELSE '98176' 
  END AS ABNORMAL_FLAG, 
  CASE 
    WHEN t.panicflag = 1 THEN '98175' 
    ELSE '98176' 
  END AS CRITICAL_FLAG, 
  -- FIXED: INCORRECT_RPT_FLAG - 报告回收时打标（recycleflag!=0表示存在回收记录，含-1） 
  CASE 
    WHEN COALESCE(t.recycleflag, 0) != 0 THEN '98175' 
    ELSE '98176' 
  END AS INCORRECT_RPT_FLAG, 
  -- FIXED: CORRECT_FLAG - 未回收且已发布时打标（recycleflag=0 AND status>=50） 
  CASE 
    WHEN COALESCE(t.recycleflag, 0) = 0 
    AND t.status >= 50 THEN '98175' 
    ELSE '98176' 
  END AS CORRECT_FLAG, 
  -- FIXED: CRITICAL_CIRCULATE_FLAG - 危急值已通报（危急值已发布） 
  -- 需要关联 dv_qt_panic_list 表获取 pubdate (发布危急值到临床时间) 
  CASE 
    WHEN pl.pubdate IS NOT NULL THEN '98175' 
    ELSE '98176' 
  END AS CRITICAL_CIRCULATE_FLAG, 
  '98176' AS CV_REPORT_ONTIME_ITEM_FLAG, 
  -- 保留硬编码，暂不修改 
  CASE 
    WHEN t.mjzbz = 1 THEN '98175' 
    ELSE '98176' 
  END AS URGENT_FLAG, 
  '98176' AS CBC_FLAG, 
  '98176' AS ABG_FLAG, 
  '98176' AS E_EXAM_FLAG, 
  '98176' AS SUBMI_T_RPT_45M_FLAG, 
  '98176' AS BLOOD_CULTURE_FLAG, 
  CASE 
    WHEN t.biohazardflag = 1 THEN '98175' 
    ELSE '98176' 
  END AS BIOHAZARD_FLAG, 
  '98176' AS LAB_DEPT_FLAG, 
  '98176' AS STATISTIC_FLAG, 
  CASE 
    WHEN t.qt_printaccess_status = 1 THEN '98175' 
    ELSE '98176' 
  END AS QT_PRINT_ACCESS_STATUS, 
  t.srclab AS REF_INST_CODE, 
  t.targetlab AS TEST_INST_CODE, 
  '1' AS CURRENT_STATUS, 
  t.hospitalcode AS HOSPITAL_AREA_ID, 
  t.hospitalcode AS HOSPITAL_AREA_NO, 
  COALESCE(bop.parent_id, bop.id) AS HOSP_SCOPE_SOID, 
  bop.id AS HOSPITAL_SOID, 
  case 
    when t.subsyscode = 'BIS' then 'WN_SX' 
    else 'WN_LIS' 
  end AS SYS_SOID, 
  0:: SMALLINT AS IS_DEL, 
  NOW() AS CREATED_AT, 
  NOW() AS MODIFIED_AT, 
  t.instid AS INST_ID, 
  t.instcode AS INST_NO, 
  t.instname AS INST_NAME, 
  t.techno AS TECH_NO, 
  '98176' AS CRITICAL_NEED_CIRCULATE_FLAG, 
  now() AS local_table_created_at, 
  t.lake_modified_at AS source_table_created_at, 
  t.examcode AS TEST_CAT_ID, 
  -- ADDED 
  t.patpropcode AS PAT_PROP_NO, 
  -- ADDED 
  t.mainsamplecode AS SPECIMEN_TYPE_ID, 
  -- ADDED 
  t.samplecode AS SPECIMEN_ID, 
  -- ADDED 
  t.samplecode AS SPECIMEN_NO, 
  -- ADDED 
  t.samplename AS SPECIMEN_NAME, 
  -- ADDED 
  t.sampledesccode AS SAMPLE_DESC_NO, 
  -- ADDED 
  t.instgroupcode AS INST_GROUP_NO, 
  -- ADDED 
  t.hisordercode AS HIS_CHARGING_ITEM_GROUP_ID, 
  -- ADDED 
  t.serialno:: integer AS SERIAL_NO, 
  -- ADDED 
  t.workersigntime AS SIGN_AT, -- ADDED 原为 NULL，现映射工作字段签名时间(标本签收时间)，驱动 TAT 计算 
  t.sampletime AS SAMPLED_AT, -- 新增 标本采集时间 
  CASE WHEN t.workersigntime IS NOT NULL AND t.sampletime IS NOT NULL AND t.workersigntime >= t.sampletime 
       THEN (EXTRACT(EPOCH FROM (t.workersigntime - t.sampletime)) / 60):: NUMERIC(9, 2) 
       ELSE NULL 
  END AS PRE_ANALYTIC_TAT_MIN, -- 新增 检验前周转时长分钟数 = SIGN_AT - SAMPLED_AT 
  CASE WHEN t.pubdatetime IS NOT NULL AND t.workersigntime IS NOT NULL AND t.pubdatetime >= t.workersigntime 
       THEN (EXTRACT(EPOCH FROM (t.pubdatetime - t.workersigntime)) / 60):: NUMERIC(9, 2) 
       ELSE NULL 
  END AS INTRA_ANALYTIC_TAT_MIN -- 新增 实验室内周转时长分钟数 = PUBLISH_AT - SIGN_AT 
FROM 
  ods_wn_lis.dv_qt_report_list t 
  inner join public.basedata_organization bop on (t.hospitalcode = bop.code) 
  AND bop.is_del = '0' 
  left join ods_wn_lis.slave ss on ( 
    t.wardorreg = ss.slaveno 
    and t.hospitalcode = ss.hospitalcode 
    and t.subsyscode = ss.subsyscode 
    and ss.classcode = '病人类型' 
  ) 
  left join ods_wn_lis.dv_qt_panic_list pl on ( 
    t.applyno = pl.reportno 
    and t.hospitalcode = pl.hospitalcode 
  ) 
WHERE 
  ( 
    t.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
    OR ss.lake_modified_at >= ${QCTAG_INCREMENT_TIME} 
  ); 

DELETE FROM 
  public.medtech_lis_qctag_rpt t USING tmp.tmp_medtech_lis_qctag_rpt_main m 
WHERE 
  t.lis_qctag_rpt_id = m.lis_qctag_rpt_id 
  AND t.hosp_scope_soid = m.hosp_scope_soid 
  AND t.sys_soid = m.sys_soid; 

INSERT INTO 
  public.medtech_lis_qctag_rpt ( 
    lis_qctag_rpt_id, 
    medtech_rpt_id, 
    medtech_rpt_no, 
    qt_work_group_id, 
    qt_work_group_no, 
    qt_work_group_name, 
    test_cat_no, 
    test_cat_name, 
    person_id, 
    empi_id, 
    baby_flag, 
    newborn_no, 
    pat_prop_id, 
    pat_prop_name, 
    qt_pat_type_no, 
    qt_pat_type_name, 
    phone, 
    contact_addr_detail, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    omrn, 
    his_req_no, 
    specimen_type_no, 
    specimen_type_name, 
    sample_desc_id, 
    sample_desc_name, 
    attendant_sign_at, 
    group_sign_at, 
    group_sec_sign_at, 
    in_at, 
    inst_group_id, 
    inst_group_name, 
    first_pub_at, 
    publish_at, 
    recovery_flag, 
    recovery_at, 
    recovery_by_no, 
    recovery_by_name, 
    pub_recovery, 
    recovery_content, 
    his_charging_item_group_no, 
    his_charging_item_group_name, 
    charge_amount, 
    auto_verify_flag, 
    abnormal_flag, 
    critical_flag, 
    incorrect_rpt_flag, 
    correct_flag, 
    critical_circulate_flag, 
    cv_report_ontime_item_flag, 
    urgent_flag, 
    cbc_flag, 
    abg_flag, 
    e_exam_flag, 
    submi_t_rpt_45m_flag, 
    blood_culture_flag, 
    biohazard_flag, 
    lab_dept_flag, 
    statistic_flag, 
    qt_print_access_status, 
    ref_inst_code, 
    test_inst_code, 
    current_status, 
    hospital_area_id, 
    hospital_area_no, 
    hosp_scope_soid, 
    hospital_soid, 
    sys_soid, 
    is_del, 
    created_at, 
    modified_at, 
    inst_id, 
    inst_no, 
    inst_name, 
    tech_no, 
    critical_need_circulate_flag, 
    local_table_created_at, 
    source_table_created_at, 
    test_cat_id, 
    pat_prop_no, 
    specimen_type_id, 
    specimen_id, 
    specimen_no, 
    specimen_name, 
    sample_desc_no, 
    inst_group_no, 
    his_charging_item_group_id, 
    serial_no, 
    sign_at, 
    sampled_at, -- 新增 标本采集时间 
    pre_analytic_tat_min, -- 新增 检验前周转时长分钟数 
    intra_analytic_tat_min -- 新增 实验室内周转时长分钟数 
  ) 
SELECT 
  DISTINCT ON (f.lis_qctag_rpt_id, f.hosp_scope_soid, f.sys_soid) f.lis_qctag_rpt_id AS lis_qctag_rpt_id, 
  f.medtech_rpt_id AS medtech_rpt_id, 
  f.medtech_rpt_no AS medtech_rpt_no, 
  f.qt_work_group_id AS qt_work_group_id, 
  f.qt_work_group_no AS qt_work_group_no, 
  f.qt_work_group_name AS qt_work_group_name, 
  f.test_cat_no AS test_cat_no, 
  f.test_cat_name AS test_cat_name, 
  f.person_id AS person_id, 
  f.empi_id AS empi_id, 
  f.baby_flag AS baby_flag, 
  f.newborn_no AS newborn_no, 
  f.pat_prop_id AS pat_prop_id, 
  f.pat_prop_name AS pat_prop_name, 
  f.qt_pat_type_no AS qt_pat_type_no, 
  f.qt_pat_type_name AS qt_pat_type_name, 
  f.phone AS phone, 
  f.contact_addr_detail AS contact_addr_detail, 
  f.encounter_id AS encounter_id, 
  f.encounter_type_code AS encounter_type_code, 
  f.encounter_type_no AS encounter_type_no, 
  f.encounter_type_name AS encounter_type_name, 
  f.omrn AS omrn, 
  f.his_req_no AS his_req_no, 
  f.specimen_type_no AS specimen_type_no, 
  f.specimen_type_name AS specimen_type_name, 
  f.sample_desc_id AS sample_desc_id, 
  f.sample_desc_name AS sample_desc_name, 
  f.attendant_sign_at AS attendant_sign_at, 
  f.group_sign_at AS group_sign_at, 
  f.group_sec_sign_at AS group_sec_sign_at, 
  f.in_at AS in_at, 
  f.inst_group_id AS inst_group_id, 
  f.inst_group_name AS inst_group_name, 
  f.first_pub_at AS first_pub_at, 
  f.publish_at AS publish_at, 
  f.recovery_flag AS recovery_flag, 
  f.recovery_at AS recovery_at, 
  f.recovery_by_no AS recovery_by_no, 
  f.recovery_by_name AS recovery_by_name, 
  f.pub_recovery AS pub_recovery, 
  f.recovery_content AS recovery_content, 
  f.his_charging_item_group_no AS his_charging_item_group_no, 
  f.his_charging_item_group_name AS his_charging_item_group_name, 
  f.charge_amount AS charge_amount, 
  f.auto_verify_flag AS auto_verify_flag, 
  f.abnormal_flag AS abnormal_flag, 
  f.critical_flag AS critical_flag, 
  f.incorrect_rpt_flag AS incorrect_rpt_flag, 
  f.correct_flag AS correct_flag, 
  f.critical_circulate_flag AS critical_circulate_flag, 
  f.cv_report_ontime_item_flag AS cv_report_ontime_item_flag, 
  f.urgent_flag AS urgent_flag, 
  f.cbc_flag AS cbc_flag, 
  f.abg_flag AS abg_flag, 
  f.e_exam_flag AS e_exam_flag, 
  f.submi_t_rpt_45m_flag AS submi_t_rpt_45m_flag, 
  f.blood_culture_flag AS blood_culture_flag, 
  f.biohazard_flag AS biohazard_flag, 
  f.lab_dept_flag AS lab_dept_flag, 
  f.statistic_flag AS statistic_flag, 
  f.qt_print_access_status AS qt_print_access_status, 
  f.ref_inst_code AS ref_inst_code, 
  f.test_inst_code AS test_inst_code, 
  f.current_status AS current_status, 
  f.hospital_area_id AS hospital_area_id, 
  f.hospital_area_no AS hospital_area_no, 
  f.hosp_scope_soid AS hosp_scope_soid, 
  f.hospital_soid AS hospital_soid, 
  f.sys_soid AS sys_soid, 
  f.is_del AS is_del, 
  f.created_at AS created_at, 
  f.modified_at AS modified_at, 
  f.inst_id AS inst_id, 
  f.inst_no AS inst_no, 
  f.inst_name AS inst_name, 
  f.tech_no AS tech_no, 
  f.critical_need_circulate_flag AS critical_need_circulate_flag, 
  f.local_table_created_at AS local_table_created_at, 
  f.source_table_created_at AS source_table_created_at, 
  f.test_cat_id AS test_cat_id, 
  f.pat_prop_no AS pat_prop_no, 
  f.specimen_type_id AS specimen_type_id, 
  f.specimen_id AS specimen_id, 
  f.specimen_no AS specimen_no, 
  f.specimen_name AS specimen_name, 
  f.sample_desc_no AS sample_desc_no, 
  f.inst_group_no AS inst_group_no, 
  f.his_charging_item_group_id AS his_charging_item_group_id, 
  f.serial_no AS serial_no, 
  f.sign_at AS sign_at, 
  f.sampled_at AS sampled_at, -- 新增 标本采集时间 
  f.pre_analytic_tat_min AS pre_analytic_tat_min, -- 新增 检验前周转时长分钟数 
  f.intra_analytic_tat_min AS intra_analytic_tat_min -- 新增 实验室内周转时长分钟数 
FROM 
  tmp.tmp_medtech_lis_qctag_rpt_final f 
  INNER JOIN tmp.tmp_medtech_lis_qctag_rpt_main m ON f.lis_qctag_rpt_id = m.lis_qctag_rpt_id 
  AND f.hosp_scope_soid = m.hosp_scope_soid 
  AND f.sys_soid = m.sys_soid 
ORDER BY 
  f.lis_qctag_rpt_id, 
  f.hosp_scope_soid, 
  f.sys_soid; 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_final; 

DROP TABLE 
  IF EXISTS tmp.tmp_medtech_lis_qctag_rpt_main;

