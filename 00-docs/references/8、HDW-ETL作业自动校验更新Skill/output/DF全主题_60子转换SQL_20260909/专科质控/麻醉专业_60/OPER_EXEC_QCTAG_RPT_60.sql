-- 儿科参考 HDW ETL：基于 DataFactory 历史作业 麻醉专业_60 OPER_EXEC_QCTAG_RPT_60 重生成 
-- 历史作业：public.datatransfer_job.id = 498765010815150082 
-- 增量参数：${TIMESTAMP}，由调度系统替换为 timestamp 字面量。 
-- ============================================================ 
-- OPER_EXEC_QCTAG_RPT 麻醉专业质控 HDW 抽取脚本 
-- 目标表：public.oper_exec_qctag_rpt 
-- 源库：ods 
-- 目标库：public 
-- 规则：主临时表按 lake_modified_at >= ${TIMESTAMP} 捕获增量主键，临时表显式建表并显式列投影 
-- ============================================================ 
DROP TABLE 
  IF EXISTS tmp.tmp_oper_exec_qctag_rpt_main; 

CREATE TABLE 
  tmp.tmp_oper_exec_qctag_rpt_main ( 
    oper_exec_qctag_rpt_id varchar(64), 
    sys_soid varchar(64), 
    hosp_scope_soid varchar(64), 
    regoptid varchar(64) 
  ); 

INSERT INTO 
  tmp.tmp_oper_exec_qctag_rpt_main ( 
    oper_exec_qctag_rpt_id, 
    sys_soid, 
    hosp_scope_soid, 
    regoptid 
  ) 
SELECT 
  DISTINCT CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id, 
  CAST('WN_ACIS' AS varchar) AS sys_soid, 
  CAST(H.CODE AS varchar) AS hosp_scope_soid, 
  CAST(A.REGOPTID AS varchar) AS regoptid 
FROM 
  ods_wn_sm.TH_BUSI_OPERATION_INFO A 
  LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H ON A.BEID = H.BEID 
WHERE 
  A.lake_modified_at >= ${TIMESTAMP} 
UNION 
SELECT 
  DISTINCT CAST(A.REGOPTID AS varchar) AS oper_exec_qctag_rpt_id, 
  CAST('WN_ACIS' AS varchar) AS sys_soid, 
  CAST(H.CODE AS varchar) AS hosp_scope_soid, 
  CAST(A.REGOPTID AS varchar) AS regoptid 
FROM 
  ods_wn_sm.TH_BUSI_EVT_ANAES E 
  INNER JOIN ods_wn_sm.TH_BUSI_DOC_ANAES_REC R ON E.DOCID = R.ANARECORDID 
  INNER JOIN ods_wn_sm.TH_BUSI_OPERATION_INFO A ON R.REGOPTID = A.REGOPTID 
  LEFT JOIN ods_wn_sm.TH_BASIC_SYS_ENTY H ON A.BEID = H.BEID 
WHERE 
  E.lake_modified_at >= ${TIMESTAMP}; 

DROP TABLE 
  IF EXISTS tmp.tmp_oper_exec_qctag_rpt_evt_flags; 

CREATE TABLE 
  tmp.tmp_oper_exec_qctag_rpt_evt_flags ( 
    regoptid varchar(64), 
    major_compl_hit smallint, 
    ai_robot_hit smallint, 
    intraop_dev_ae_hit smallint 
  ); 

INSERT INTO 
  tmp.tmp_oper_exec_qctag_rpt_evt_flags ( 
    regoptid, 
    major_compl_hit, 
    ai_robot_hit, 
    intraop_dev_ae_hit 
  ) 
SELECT 
  m.regoptid AS regoptid, 
  CAST( 
    MAX( 
      CASE 
        WHEN COALESCE(t.NAME, '') ~ '(大出血|失血性休克|术后出血|再次手术止血|重要脏器损伤|脏器功能不全|重症感染|脓毒症|感染性休克|吻合口瘘|麻醉意外|心跳骤停|心脏骤停|抢救|死亡)' 
        OR COALESCE(t.NOTES, '') ~ '(大出血|失血性休克|术后出血|再次手术止血|重要脏器损伤|脏器功能不全|重症感染|脓毒症|感染性休克|吻合口瘘|麻醉意外|心跳骤停|心脏骤停|抢救|死亡)' THEN 1 
        ELSE 0 
      END 
    ) AS smallint 
  ) AS major_compl_hit, 
  CAST( 
    MAX( 
      CASE 
        WHEN COALESCE(t.NAME, '') ~ '(机器人|达芬奇|人工智能|AI|ai)' 
        OR COALESCE(t.NOTES, '') ~ '(机器人|达芬奇|人工智能|AI|ai)' THEN 1 
        ELSE 0 
      END 
    ) AS smallint 
  ) AS ai_robot_hit, 
  CAST( 
    MAX( 
      CASE 
        WHEN COALESCE(t.NAME, '') ~ '(设备故障|器械损坏|器械断裂|机器人故障|达芬奇故障|机械臂故障|系统故障|设备失灵|术中停机|设备报警|影响手术操作|手术中断)' 
        OR COALESCE(t.NOTES, '') ~ '(设备故障|器械损坏|器械断裂|机器人故障|达芬奇故障|机械臂故障|系统故障|设备失灵|术中停机|设备报警|影响手术操作|手术中断)' THEN 1 
        ELSE 0 
      END 
    ) AS smallint 
  ) AS intraop_dev_ae_hit 
FROM 
  tmp.tmp_oper_exec_qctag_rpt_main m 
  INNER JOIN ods_wn_sm.TH_BUSI_DOC_ANAES_REC R ON m.regoptid = R.REGOPTID 
  LEFT JOIN ods_wn_sm.TH_BUSI_EVT_ANAES t ON R.ANARECORDID = t.DOCID 
GROUP BY 
  m.regoptid; 

CREATE INDEX idx_tmp_oper_exec_qctag_rpt_evt_flags_key ON tmp.tmp_oper_exec_qctag_rpt_evt_flags(regoptid); 

DROP TABLE 
  IF EXISTS tmp.tmp_oper_exec_qctag_rpt_final; 

CREATE TABLE 
  tmp.tmp_oper_exec_qctag_rpt_final ( 
    oper_exec_qctag_rpt_id varchar(64), 
    anes_exec_id varchar(64), 
    surg_exec_id varchar(64), 
    surg_schedule_no varchar(64), 
    person_id varchar(64), 
    encounter_id varchar(64), 
    encounter_type_code varchar(64), 
    encounter_type_no varchar(64), 
    encounter_type_name varchar(128), 
    surg_dept_id varchar(64), 
    surg_dept_no varchar(32), 
    surg_dept_name varchar(64), 
    surg_applied_at timestamp, 
    surg_scheduled_at timestamp, 
    surg_count smallint, 
    surg_start_at timestamp, 
    surg_end_at timestamp, 
    surg_oprt_code varchar(64), 
    surg_oprt_no varchar(128), 
    surg_oprt_name varchar(256), 
    surg_type_code varchar(64), 
    surg_type_no varchar(64), 
    surg_type_name varchar(128), 
    surg_site_code varchar(64), 
    surg_site_no varchar(64), 
    surg_site_name varchar(128), 
    surg_pos_code varchar(64), 
    surg_pos_no varchar(64), 
    surg_pos_name varchar(128), 
    surg_level_code varchar(64), 
    surg_level_no varchar(64), 
    surg_level_name varchar(128), 
    surgical_incision_level_code varchar(64), 
    surgical_incision_level_no varchar(64), 
    surgical_incision_level_name varchar(128), 
    statistic_flag varchar(8), 
    oper_apply_flag varchar(8), 
    first_oper_flag varchar(8), 
    on_time_oper_flag varchar(8), 
    add_oper_flag varchar(8), 
    cancel_oper_flag varchar(8), 
    anes_surg_cancel_flag varchar(8), 
    delay_finish_oper_flag varchar(8), 
    oper_l1_flag varchar(8), 
    oper_l2_flag varchar(8), 
    oper_l3_flag varchar(8), 
    oper_l4_flag varchar(8), 
    major_oper_flag varchar(8), 
    mini_oper_flag varchar(8), 
    clinic_path_flag varchar(8), 
    back_oper_flag varchar(8), 
    plan_reop_flag varchar(8), 
    unplan_reop_flag varchar(8), 
    oper_success_flag varchar(8), 
    death_flag varchar(8), 
    sur_d0_death_flag varchar(8), 
    post24h_death_flag varchar(8), 
    post48h_death_flag varchar(8), 
    plan_icu_flag varchar(8), 
    blood_prep_flag varchar(8), 
    auto_blood_trans_flag varchar(8), 
    use_anti_flag varchar(8), 
    oper_comp_flag varchar(8), 
    major_compl_flag varchar(8), 
    infect_flag varchar(8), 
    unplan_reintub_flag varchar(8), 
    cvp_comp_flag varchar(8), 
    spinal_comp_72h_flag varchar(8), 
    intraop_dev_ae_flag varchar(8), 
    army_flag varchar(8), 
    workday_flag varchar(8), 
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

INSERT INTO 
  tmp.tmp_oper_exec_qctag_rpt_final ( 
    oper_exec_qctag_rpt_id, 
    anes_exec_id, 
    surg_exec_id, 
    surg_schedule_no, 
    person_id, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    surg_dept_id, 
    surg_dept_no, 
    surg_dept_name, 
    surg_applied_at, 
    surg_scheduled_at, 
    surg_count, 
    surg_start_at, 
    surg_end_at, 
    surg_oprt_code, 
    surg_oprt_no, 
    surg_oprt_name, 
    surg_type_code, 
    surg_type_no, 
    surg_type_name, 
    surg_site_code, 
    surg_site_no, 
    surg_site_name, 
    surg_pos_code, 
    surg_pos_no, 
    surg_pos_name, 
    surg_level_code, 
    surg_level_no, 
    surg_level_name, 
    surgical_incision_level_code, 
    surgical_incision_level_no, 
    surgical_incision_level_name, 
    statistic_flag, 
    oper_apply_flag, 
    first_oper_flag, 
    on_time_oper_flag, 
    add_oper_flag, 
    cancel_oper_flag, 
    anes_surg_cancel_flag, 
    delay_finish_oper_flag, 
    oper_l1_flag, 
    oper_l2_flag, 
    oper_l3_flag, 
    oper_l4_flag, 
    major_oper_flag, 
    mini_oper_flag, 
    clinic_path_flag, 
    back_oper_flag, 
    plan_reop_flag, 
    unplan_reop_flag, 
    oper_success_flag, 
    death_flag, 
    sur_d0_death_flag, 
    post24h_death_flag, 
    post48h_death_flag, 
    plan_icu_flag, 
    blood_prep_flag, 
    auto_blood_trans_flag, 
    use_anti_flag, 
    oper_comp_flag, 
    major_compl_flag, 
    infect_flag, 
    unplan_reintub_flag, 
    cvp_comp_flag, 
    spinal_comp_72h_flag, 
    intraop_dev_ae_flag, 
    army_flag, 
    workday_flag, 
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
  A.REGOPTID as OPER_EXEC_QCTAG_RPT_ID, 
  R.ANARECORDID as ANES_EXEC_ID, 
  A.REGOPTID as SURG_EXEC_ID, 
  A.REGOPTID as SURG_SCHEDULE_NO, 
  A.PATIENTID as PERSON_ID, 
  A.HID as ENCOUNTER_ID, 
  case 
    when A.OPERSOURCE = '1' then '138138' 
    when A.OPERSOURCE = '0' then ( 
      SELECT 
        vs.value_id 
      FROM 
        public.value_set vs 
      WHERE 
        vs.code_system_id = '97746' 
        AND vs.value_no = '4' 
    ) 
    when A.EMERGENCY = '1' then '138139' 
    else '138141' 
  end as ENCOUNTER_TYPE_CODE, 
  case 
    when A.OPERSOURCE = '1' then '1' 
    when A.OPERSOURCE = '0' then '4' 
    when A.EMERGENCY = '1' then '2' 
  end as ENCOUNTER_TYPE_NO, 
  case 
    when A.OPERSOURCE = '1' then '门诊' 
    when A.OPERSOURCE = '0' then '住院' 
    when A.EMERGENCY = '1' then '急诊' 
    else '日间' 
  end as ENCOUNTER_TYPE_NAME, 
  surg_dept_org.org_id as SURG_DEPT_ID, 
  D.DEPTID as SURG_DEPT_NO, 
  D.NAME as SURG_DEPT_NAME, 
  CASE 
    WHEN A.CREATETIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' THEN A.CREATETIME:: timestamp 
    ELSE NULL 
  END AS SURG_APPLIED_AT, 
  CASE 
    WHEN A.OPERADATE ~ '^\d{4}-\d{2}-\d{2}$' 
    AND S.STARTTIME ~ '^\d{2}:\d{2}:\d{2}$' THEN (A.OPERADATE || ' ' || S.STARTTIME):: timestamp 
    ELSE NULL 
  END AS SURG_SCHEDULED_AT, 
  S.PCS as SURG_COUNT, 
  CASE 
    WHEN R.OPERSTARTTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' THEN R.OPERSTARTTIME:: timestamp 
    ELSE NULL 
  END AS SURG_START_AT, 
  CASE 
    WHEN R.OPERENDTIME ~ '^\d{4}-\d{2}-\d{2}\s+\d{2}:\d{2}:\d{2}$' THEN R.OPERENDTIME:: timestamp 
    ELSE NULL 
  END AS SURG_END_AT, 
  LEFT(A.DESIGNEDOPTCODE, 64) as SURG_OPRT_CODE, 
  A.DESIGNEDOPTCODE as SURG_OPRT_NO, 
  A.DESIGNEDOPTNAME as SURG_OPRT_NAME, 
  sslx.PICPOSITION as SURG_TYPE_CODE, 
  sslx.PICPOSITION as SURG_TYPE_NO, 
  sslx.CODENAME as SURG_TYPE_NAME, 
  ssbw.SOID as SURG_SITE_CODE, 
  ssbw.CODEVALUE as SURG_SITE_NO, 
  ssbw.CODENAME as SURG_SITE_NAME, 
  '' as SURG_POS_CODE, 
  '' as SURG_POS_NO, 
  '' as SURG_POS_NAME, 
  ssdj.SOID as SURG_LEVEL_CODE, 
  ssdj.CODEVALUE as SURG_LEVEL_NO, 
  ssdj.CODENAME as SURG_LEVEL_NAME, 
  qkdj.SOID as SURGICAL_INCISION_LEVEL_CODE, 
  qkdj.CODEVALUE as SURGICAL_INCISION_LEVEL_NO, 
  qkdj.CODENAME as SURGICAL_INCISION_LEVEL_NAME, 
  '98175' as STATISTIC_FLAG, 
  '98175' as OPER_APPLY_FLAG, 
  case 
    S.PCS 
    when '1' then '98175' 
    else '98176' 
  end as FIRST_OPER_FLAG, 
  '98175' as ON_TIME_OPER_FLAG, 
  '98176' as ADD_OPER_FLAG, 
  case 
    A.STATE 
    when '08' then '98175' 
    else '98176' 
  end as CANCEL_OPER_FLAG, 
  case 
    when A.STATE = '08' 
    and R.ANAESSTARTTIME is not null then '98175' 
    else '98176' 
  end as ANES_SURG_CANCEL_FLAG, 
  '' as DELAY_FINISH_OPER_FLAG, 
  case 
    A.OPTLEVEL 
    when '1' then '98175' 
    else '98176' 
  end as OPER_L1_FLAG, 
  case 
    A.OPTLEVEL 
    when '2' then '98175' 
    else '98176' 
  end as OPER_L2_FLAG, 
  case 
    A.OPTLEVEL 
    when '3' then '98175' 
    else '98176' 
  end as OPER_L3_FLAG, 
  case 
    A.OPTLEVEL 
    when '4' then '98175' 
    else '98176' 
  end as OPER_L4_FLAG, 
  '' as MAJOR_OPER_FLAG, 
  '' as MINI_OPER_FLAG, 
  '' as CLINIC_PATH_FLAG, 
  case 
    R.RETURNSURGERY 
    when 1 then '98175' 
    else '98176' 
  end as BACK_OPER_FLAG, 
  '' as PLAN_REOP_FLAG, 
  case 
    C.SEC_SURGERY_UNPLND 
    when '1' then '98175' 
    else '98176' 
  end as UNPLAN_REOP_FLAG, 
  '' as OPER_SUCCESS_FLAG, 
  case 
    C.DEATH_AFTER_OPER 
    when '1' then '98175' 
    else '98176' 
  end as DEATH_FLAG, 
  '98176' as SUR_D0_DEATH_FLAG, 
  case 
    when COALESCE(C.DEATH_24H_AFT_ANES, C.DEATH_24H_ANES_INDUCED, 0):: text = '1' THEN '98175' 
    else '98176' 
  end as POST24H_DEATH_FLAG, 
  case 
    when COALESCE(C.DEATH_24H_AFT_ANES, C.DEATH_24H_ANES_INDUCED, 0):: text = '1' THEN '98175' 
    else '98176' 
  end as POST48H_DEATH_FLAG, 
  case 
    C.TRANS_TO_ICU_UNPLND 
    when '1' then '98175' 
    else '98176' 
  end as PLAN_ICU_FLAG, 
  '' as BLOOD_PREP_FLAG, 
  case 
    when ( 
      select 
        count( 
          case 
            when EVT.autoBlood > 0 then 1 
          end 
        ) 
      from 
        ( 
          select 
            DOCID, 
            count( 
              case 
                when CODE is null 
                or CAST(CODE as text) = '' then 1 
              end 
            ) as autoBlood 
          from 
            ods_wn_sm.TH_BUSI_EVT_ANAES 
          group by 
            DOCID 
        ) EVT 
      where 
        EVT.DOCID = A.REGOPTID 
    ) > 0 then '98175' 
    else '98176' 
  end as AUTO_BLOOD_TRANS_FLAG, 
  '' as USE_ANTI_FLAG, 
  case 
    C.IS_COMPLICATION 
    when '1' then '98175' 
    else '98176' 
  end as OPER_COMP_FLAG, 
  case 
    when C.DEATH_AFTER_OPER:: text = '1' 
    or C.SEC_SURGERY_UNPLND:: text = '1' 
    or C.TRANS_TO_ICU_UNPLND:: text = '1' 
    or COALESCE(evt.major_compl_hit, 0) = 1 then '98175' 
    else '98176' 
  end as MAJOR_COMPL_FLAG, 
  '' as INFECT_FLAG, 
  case 
    C.SEC_TRCH_INTUBE_UNPLND 
    when '1' then '98175' 
    else '98176' 
  end as UNPLAN_REINTUB_FLAG, 
  '' as CVP_COMP_FLAG, 
  '' as SPINAL_COMP_72H_FLAG, 
  case 
    when ( 
      COALESCE(A.DESIGNEDOPTNAME, '') ~ '(机器人|达芬奇|人工智能|AI|ai)' 
      or COALESCE(evt.ai_robot_hit, 0) = 1 
    ) 
    and COALESCE(evt.intraop_dev_ae_hit, 0) = 1 then '98175' 
    else '98176' 
  end as INTRAOP_DEV_AE_FLAG, 
  case 
    when A.IDTYPE in ('04', '100', '101') then '98175' 
    else '98176' 
  end as ARMY_FLAG, 
  '98175' as WORKDAY_FLAG, 
  case 
    when A.STATE = '08' then '2' 
    else '1' 
  end as CURRENT_STATUS, 
  H.CODE as HOSP_SCOPE_SOID, 
  H.CODE as HOSPITAL_SOID, 
  'WN_ACIS' as SYS_SOID, 
  0 as IS_DEL, 
  CURRENT_TIMESTAMP as CREATED_AT, 
  CURRENT_TIMESTAMP as MODIFIED_AT, 
  'WN_ACIS' as SYS_DATA_SOURCE, 
  '1' as IS_SYNC, 
  CURRENT_TIMESTAMP as LOCAL_CREATED_AT, 
  CURRENT_TIMESTAMP as LOCAL_MODIFIED_AT, 
  A.lake_modified_at as SOURCE_TABLE_CREATED_AT, 
  CURRENT_TIMESTAMP as LOCAL_TABLE_CREATED_AT 
from 
  ods_wn_sm.TH_BUSI_OPERATION_INFO A 
  inner join tmp.tmp_oper_exec_qctag_rpt_main m on A.REGOPTID = m.REGOPTID 
  join ods_wn_sm.TH_BUSI_DOC_ANAES_REC R on A.REGOPTID = R.REGOPTID 
  left join ods_wn_sm.TH_BUSI_OPERATION_SCHED S on A.REGOPTID = S.REGOPTID 
  left join ods_wn_sm.TH_BUSI_ANAES_QUALITY_CONTROL C on A.REGOPTID = C.REGOPTID 
  left join tmp.tmp_oper_exec_qctag_rpt_evt_flags evt on A.REGOPTID = evt.regoptid 
  left join ods_wn_sm.TH_BASIC_SYS_DEPT D on S.OPERATINGROOMID = D.DEPTID 
  and A.BEID = D.BEID 
  left join ods_win60.organization surg_dept_org on D.DEPTID = surg_dept_org.org_no 
  and surg_dept_org.is_del = 0 
  left join ods_wn_sm.TH_BASIC_SYS_ENTY H on A.BEID = H.BEID 
  left join ods_wn_sm.TH_DICT_ITEM sslx on A.CUTLEVEL = sslx.CODEVALUE 
  and sslx.GROUPID = 'operat_category_his' 
  left join ods_wn_sm.TH_DICT_ITEM ssbw on A.SITE = ssbw.CODEVALUE 
  and ssbw.GROUPID = 'site_category' 
  left join ods_wn_sm.TH_DICT_ITEM ssdj on A.OPTLEVEL = ssdj.CODEVALUE 
  and ssdj.GROUPID = 'optLevelList' 
  left join ods_wn_sm.TH_DICT_ITEM qkdj on A.CUTLEVEL = qkdj.CODEVALUE 
  and qkdj.GROUPID = 'cutLevel_category'; 

; 

DELETE FROM 
  public.oper_exec_qctag_rpt t USING tmp.tmp_oper_exec_qctag_rpt_main m 
WHERE 
  t.oper_exec_qctag_rpt_id = m.oper_exec_qctag_rpt_id 
  AND t.sys_soid = m.sys_soid 
  AND t.hosp_scope_soid = m.hosp_scope_soid; 

INSERT INTO 
  public.oper_exec_qctag_rpt ( 
    oper_exec_qctag_rpt_id, 
    anes_exec_id, 
    surg_exec_id, 
    surg_schedule_no, 
    person_id, 
    encounter_id, 
    encounter_type_code, 
    encounter_type_no, 
    encounter_type_name, 
    surg_dept_id, 
    surg_dept_no, 
    surg_dept_name, 
    surg_applied_at, 
    surg_scheduled_at, 
    surg_count, 
    surg_start_at, 
    surg_end_at, 
    surg_oprt_code, 
    surg_oprt_no, 
    surg_oprt_name, 
    surg_type_code, 
    surg_type_no, 
    surg_type_name, 
    surg_site_code, 
    surg_site_no, 
    surg_site_name, 
    surg_pos_code, 
    surg_pos_no, 
    surg_pos_name, 
    surg_level_code, 
    surg_level_no, 
    surg_level_name, 
    surgical_incision_level_code, 
    surgical_incision_level_no, 
    surgical_incision_level_name, 
    statistic_flag, 
    oper_apply_flag, 
    first_oper_flag, 
    on_time_oper_flag, 
    add_oper_flag, 
    cancel_oper_flag, 
    anes_surg_cancel_flag, 
    delay_finish_oper_flag, 
    oper_l1_flag, 
    oper_l2_flag, 
    oper_l3_flag, 
    oper_l4_flag, 
    major_oper_flag, 
    mini_oper_flag, 
    clinic_path_flag, 
    back_oper_flag, 
    plan_reop_flag, 
    unplan_reop_flag, 
    oper_success_flag, 
    death_flag, 
    sur_d0_death_flag, 
    post24h_death_flag, 
    post48h_death_flag, 
    plan_icu_flag, 
    blood_prep_flag, 
    auto_blood_trans_flag, 
    use_anti_flag, 
    oper_comp_flag, 
    major_compl_flag, 
    infect_flag, 
    unplan_reintub_flag, 
    cvp_comp_flag, 
    spinal_comp_72h_flag, 
    intraop_dev_ae_flag, 
    army_flag, 
    workday_flag, 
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
  DISTINCT ON ( 
    f.oper_exec_qctag_rpt_id, 
    f.sys_soid, 
    f.hosp_scope_soid 
  ) f.oper_exec_qctag_rpt_id AS oper_exec_qctag_rpt_id, 
  f.anes_exec_id AS anes_exec_id, 
  f.surg_exec_id AS surg_exec_id, 
  f.surg_schedule_no AS surg_schedule_no, 
  f.person_id AS person_id, 
  f.encounter_id AS encounter_id, 
  f.encounter_type_code AS encounter_type_code, 
  f.encounter_type_no AS encounter_type_no, 
  f.encounter_type_name AS encounter_type_name, 
  f.surg_dept_id AS surg_dept_id, 
  f.surg_dept_no AS surg_dept_no, 
  f.surg_dept_name AS surg_dept_name, 
  f.surg_applied_at AS surg_applied_at, 
  f.surg_scheduled_at AS surg_scheduled_at, 
  f.surg_count AS surg_count, 
  f.surg_start_at AS surg_start_at, 
  f.surg_end_at AS surg_end_at, 
  f.surg_oprt_code AS surg_oprt_code, 
  f.surg_oprt_no AS surg_oprt_no, 
  f.surg_oprt_name AS surg_oprt_name, 
  f.surg_type_code AS surg_type_code, 
  f.surg_type_no AS surg_type_no, 
  f.surg_type_name AS surg_type_name, 
  f.surg_site_code AS surg_site_code, 
  f.surg_site_no AS surg_site_no, 
  f.surg_site_name AS surg_site_name, 
  f.surg_pos_code AS surg_pos_code, 
  f.surg_pos_no AS surg_pos_no, 
  f.surg_pos_name AS surg_pos_name, 
  f.surg_level_code AS surg_level_code, 
  f.surg_level_no AS surg_level_no, 
  f.surg_level_name AS surg_level_name, 
  f.surgical_incision_level_code AS surgical_incision_level_code, 
  f.surgical_incision_level_no AS surgical_incision_level_no, 
  f.surgical_incision_level_name AS surgical_incision_level_name, 
  f.statistic_flag AS statistic_flag, 
  f.oper_apply_flag AS oper_apply_flag, 
  f.first_oper_flag AS first_oper_flag, 
  f.on_time_oper_flag AS on_time_oper_flag, 
  f.add_oper_flag AS add_oper_flag, 
  f.cancel_oper_flag AS cancel_oper_flag, 
  f.anes_surg_cancel_flag AS anes_surg_cancel_flag, 
  f.delay_finish_oper_flag AS delay_finish_oper_flag, 
  f.oper_l1_flag AS oper_l1_flag, 
  f.oper_l2_flag AS oper_l2_flag, 
  f.oper_l3_flag AS oper_l3_flag, 
  f.oper_l4_flag AS oper_l4_flag, 
  f.major_oper_flag AS major_oper_flag, 
  f.mini_oper_flag AS mini_oper_flag, 
  f.clinic_path_flag AS clinic_path_flag, 
  f.back_oper_flag AS back_oper_flag, 
  f.plan_reop_flag AS plan_reop_flag, 
  f.unplan_reop_flag AS unplan_reop_flag, 
  f.oper_success_flag AS oper_success_flag, 
  f.death_flag AS death_flag, 
  f.sur_d0_death_flag AS sur_d0_death_flag, 
  f.post24h_death_flag AS post24h_death_flag, 
  f.post48h_death_flag AS post48h_death_flag, 
  f.plan_icu_flag AS plan_icu_flag, 
  f.blood_prep_flag AS blood_prep_flag, 
  f.auto_blood_trans_flag AS auto_blood_trans_flag, 
  f.use_anti_flag AS use_anti_flag, 
  f.oper_comp_flag AS oper_comp_flag, 
  f.major_compl_flag AS major_compl_flag, 
  f.infect_flag AS infect_flag, 
  f.unplan_reintub_flag AS unplan_reintub_flag, 
  f.cvp_comp_flag AS cvp_comp_flag, 
  f.spinal_comp_72h_flag AS spinal_comp_72h_flag, 
  f.intraop_dev_ae_flag AS intraop_dev_ae_flag, 
  f.army_flag AS army_flag, 
  f.workday_flag AS workday_flag, 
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
FROM 
  tmp.tmp_oper_exec_qctag_rpt_final f 
  INNER JOIN tmp.tmp_oper_exec_qctag_rpt_main m ON f.oper_exec_qctag_rpt_id = m.oper_exec_qctag_rpt_id 
  AND f.sys_soid = m.sys_soid 
  AND f.hosp_scope_soid = m.hosp_scope_soid 
ORDER BY 
  f.oper_exec_qctag_rpt_id, 
  f.sys_soid, 
  f.hosp_scope_soid; 

DROP TABLE 
  IF EXISTS tmp.tmp_oper_exec_qctag_rpt_final; 

DROP TABLE 
  IF EXISTS tmp.tmp_oper_exec_qctag_rpt_evt_flags; 

DROP TABLE 
  IF EXISTS tmp.tmp_oper_exec_qctag_rpt_main;

