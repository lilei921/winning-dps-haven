-- 消化内镜质量标签报表















-- 过滤增量变更的主表







DROP TABLE IF EXISTS TMP.TEMP_medtech_ris_qc_rpt_gie_main;







CREATE TABLE  TMP.TEMP_medtech_ris_qc_rpt_gie_main







as 







select DISTINCT







 EXAM_REPORT.EXAM_TASK_ID   AS MEDTECH_RPT_ID







 from  ods_win60.EXAM_REPORT







INNER JOIN ods_win60.EXAM_TASK            ON EXAM_REPORT.EXAM_TASK_ID = EXAM_TASK.EXAM_TASK_ID 







INNER JOIN ods_win60.EXAM_ENCOUNTER EXAM_ENCOUNTER on EXAM_TASK.EXAM_ENCOUNTER_ID = EXAM_ENCOUNTER.EXAM_ENCOUNTER_ID and  EXAM_ENCOUNTER.IS_DEL = 0







LEFT JOIN ods_win60.EXAM_CRITICAL_VALUES  on EXAM_REPORT.EXAM_TASK_ID = EXAM_CRITICAL_VALUES.EXAM_TASK_ID and EXAM_CRITICAL_VALUES.IS_DEL = 0







WHERE EXAM_REPORT.SYSTEM_SOURCE_NO = 'EIS' AND EXAM_REPORT.IS_DEL = 0 and EXAM_TASK.ENCOUNTER_TYPE_NO <> '138140' and  EXAM_TASK.IS_DEL = 0







  and EXAM_TASK.EXAM_TASK_STATUS > 10







  and ( EXAM_REPORT.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}







  or  EXAM_TASK.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}







  or  EXAM_ENCOUNTER.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME}







  or  EXAM_CRITICAL_VALUES.lake_modified_at:: TIMESTAMP > ${QCTAG_INCREMENT_TIME});























DROP TABLE 







  IF EXISTS TMP.TEMP_medtech_ris_qc_rpt_gie; 







 







CREATE TABLE 







  IF NOT EXISTS TMP.TEMP_medtech_ris_qc_rpt_gie ( 







    -- 业务主标识 







    MEDTECH_RPT_ID VARCHAR(64) NOT NULL, 







    -- 医技报告标识 







    MEDTECH_RPT_NO VARCHAR(64) NULL, 







    -- 医技报告单号 







    ENC_REG_SEQ_NO VARCHAR(64) NULL, 







    -- 就诊登记流水号 







    MRN VARCHAR(64) NOT NULL, 







    -- 门诊/住院病历号 







    EXAM_START_AT TIMESTAMP(0) NOT NULL, 







    -- 检查开始时间 







    EXAM_END_AT TIMESTAMP(0)  NULL, 







    -- 检查结束时间 







    ABNORMAL_FLAG VARCHAR(8) NULL, 







    -- 异常标志 







    CRITICAL_FLAG VARCHAR(8) NULL, 







    -- 危急标志 







    CRITICAL_AT TIMESTAMP(0) NULL, 







    -- 危急值发现时间 







    CRITICAL_CIRCULATE_FLAG VARCHAR(8) NULL, 







    -- 危急值通报标志 







    CRITICAL_CIRCULATE_AT TIMESTAMP(0) NULL, 







    -- 危急值通报时间 







    CRITICAL_CIRCULATE_IN10M_FLAG VARCHAR(8) NULL, 







    -- 危急值10分钟内通报标志 







    POSITIVE_FLAG VARCHAR(8) NULL, 







    -- 阳性标志 







    REPORT_AT TIMESTAMP(0) NULL, 







    --报告时间 







    GIE_RPT_FLAG VARCHAR(8) NULL, 







    --消化内镜报告标志 







    EXAM_COUNT_FLAG VARCHAR(8) NULL, 







    --检查计数标志 







    ENDO_CENTER_DEPT_FLAG VARCHAR(8) NULL, 







    --消化内镜中心科室标志 







    GIE_RPT_TYPE_NO VARCHAR(64) NOT NULL, 







    --消化内镜报告类型编码 







    GIE_RPT_TYPE_NAME VARCHAR(128) NULL, 







    --消化内镜报告类型名称 







    TECH_GRADE_NO VARCHAR(64) NULL, 







    --技术分级编号 







    TECH_GRADE_NAME VARCHAR(128) NULL, 







    --技术分级名称 







    GIE_L3_FLAG VARCHAR(8) NULL, 







    --三级消化内镜标志 







    GIE_L4_FLAG VARCHAR(8) NULL, 







    --四级消化内镜标志 







    WITHDRAWAL_TIME_MIN NUMERIC(9, 2) NULL, 







    --退镜检查时间（分钟） 







    WITHDRAWAL_GE6MIN_FLAG VARCHAR(8) NULL, 







    --退镜时间≥6分钟标志 







    BOSTON_SCORE NUMERIC(9, 2) NULL, 







    --波士顿量表评分 







    UGI_EXAM_FLAG VARCHAR(8) NULL, 







    --上消化道内镜检查标志 







    UGI_EXAM_COMPLETE_FLAG VARCHAR(8) NULL, 







    --上消化道内镜检查完整标志 







    EUS_EXAM_FLAG VARCHAR(8) NULL, 







    --超声内镜检查标志 







    COLO_EXAM_FLAG VARCHAR(8) NULL, 







    --结肠镜检查标志 







    MCCE_EXAM_FLAG VARCHAR(8) NULL, 







    --磁控胶囊胃镜检查标志 







    CAPSULE_COMPLETE_FLAG VARCHAR(8) NULL, 







    --磁控胶囊胃镜检查完整标志 







    BOWEL_PREP_GOOD_FLAG VARCHAR(8) NULL, 







    --肠道准备优良标志 







    CECAL_INTUB_FLAG VARCHAR(8) NULL, 







    --到达盲肠标志 







    EUS_EXAM_COMPLETE_FLAG VARCHAR(8) NULL, 







    --EUS检查完整标志 







    SEV_COMPLIC_FLAG VARCHAR(8) NULL, 







    --相关严重并发症标志 







    ESOPH_CA_DIAG_FLAG VARCHAR(8) NULL, 







    --食管癌诊断标志 







    EARLY_ESOPH_CA_FLAG VARCHAR(8) NULL, 







    --早期食管癌标志 







    GASTRIC_CA_DIAG_FLAG VARCHAR(8) NULL, 







    --胃癌诊断标志 







    EARLY_GASTRIC_CA_FLAG VARCHAR(8) NULL, 







    --早期胃癌标志 







    CRC_DIAG_FLAG VARCHAR(8) NULL, 







    --结直肠癌诊断标志 







    EARLY_CRC_FLAG VARCHAR(8) NULL, 







    --早期结直肠癌标志 







    ADENOMA_DETECT_FLAG VARCHAR(8) NULL, 







    --结直肠腺瘤检出标志 







    CURRENT_STATUS VARCHAR(64) NOT NULL DEFAULT '1', 







    --当前记录状态 







    HOSPITAL_AREA_ID VARCHAR(64) NULL, 







    -- 院区标识 







    HOSPITAL_AREA_NO VARCHAR(64) NULL, 







    -- 院区编码 







    HOSP_SCOPE_SOID VARCHAR(64) NOT NULL, 







    -- 医疗机构SOID 







    HOSPITAL_SOID VARCHAR(64) NOT NULL, 







    -- 医院SOID 







    SYS_SOID VARCHAR(64) NOT NULL, 







    -- 系统SOID 







    IS_DEL SMALLINT DEFAULT 0 NOT NULL, 







    -- 逻辑删除 







    CREATED_AT TIMESTAMP(0) NOT NULL, 







    -- 创建日期时间 







    MODIFIED_AT TIMESTAMP(0)  NULL, 







    -- 最后修改日期时间 







    EXAM_CONCLUSION_PLAIN_TEXT VARCHAR(7000) NULL --检查结论 







  ); 







 







-- 插入初始数据，数据源来自EXAM_REPORT / EXAM_TASK / EXAM_ENCOUNTER/EXAM_CRITICAL_VALUES/EXAM_CATEGORY 







insert into 







  TMP.TEMP_medtech_ris_qc_rpt_gie( 







    MEDTECH_RPT_ID, 







    MEDTECH_RPT_NO, 







    ENC_REG_SEQ_NO, 







    MRN, 







    EXAM_START_AT, 







    EXAM_END_AT, 







    ABNORMAL_FLAG, 







    CRITICAL_FLAG, 







    CRITICAL_AT, 







    CRITICAL_CIRCULATE_FLAG, 







    CRITICAL_CIRCULATE_AT, 







    CRITICAL_CIRCULATE_IN10M_FLAG, 







    POSITIVE_FLAG, 







    REPORT_AT, 







    GIE_RPT_FLAG, 







    EXAM_COUNT_FLAG, 







    ENDO_CENTER_DEPT_FLAG, 







    GIE_RPT_TYPE_NO, 







    GIE_RPT_TYPE_NAME, 







    TECH_GRADE_NO, 







    TECH_GRADE_NAME, 







    GIE_L3_FLAG, 







    GIE_L4_FLAG, 







    WITHDRAWAL_TIME_MIN, 







    WITHDRAWAL_GE6MIN_FLAG, 







    BOSTON_SCORE, 







    UGI_EXAM_FLAG, 







    UGI_EXAM_COMPLETE_FLAG, 







    EUS_EXAM_FLAG, 







    COLO_EXAM_FLAG, 







    MCCE_EXAM_FLAG, 







    CAPSULE_COMPLETE_FLAG, 







    BOWEL_PREP_GOOD_FLAG, 







    CECAL_INTUB_FLAG, 







    EUS_EXAM_COMPLETE_FLAG, 







    SEV_COMPLIC_FLAG, 







    ESOPH_CA_DIAG_FLAG, 







    EARLY_ESOPH_CA_FLAG, 







    GASTRIC_CA_DIAG_FLAG, 







    EARLY_GASTRIC_CA_FLAG, 







    CRC_DIAG_FLAG, 







    EARLY_CRC_FLAG, 







    ADENOMA_DETECT_FLAG, 







    CURRENT_STATUS, 







    HOSPITAL_AREA_ID, 







    HOSPITAL_AREA_NO, 







    HOSP_SCOPE_SOID, 







    HOSPITAL_SOID, 







    SYS_SOID, 







    IS_DEL, 







    CREATED_AT, 







    MODIFIED_AT, 







    EXAM_CONCLUSION_PLAIN_TEXT 







  ) 







SELECT 







  DISTINCT EXAM_REPORT.EXAM_TASK_ID AS MEDTECH_RPT_ID, 







  EXAM_REPORT.EXAM_TASK_ID AS MEDTECH_RPT_NO, 







  EXAM_ENCOUNTER.ENC_REG_SEQ_NO AS ENC_REG_SEQ_NO, 







  EXAM_TASK.ADMISSION_NUMBER AS MRN, 







  EXAM_TASK.REGISTER_AT AS EXAM_START_AT, 







  COALESCE( 







    EXAM_TASK.EXAM_COMPLETION_AT, 







    EXAM_REPORT.REPORT_AT 







  ) AS EXAM_END_AT, 







  '98176' AS ABNORMAL_FLAG, 







  case 







    when CRITICAL_VALUES_STATUS <> '399282026' then '98175' 







    else '98176' 







  end AS CRITICAL_FLAG, 







  CRI.CREATED_AT AS CRITICAL_AT, 







  case 







    when (CRITICAL_VALUES_STATUS = '399282029') 







    or (CRITICAL_VALUES_STATUS > '399282030') then '98175' 







    else '98176' 







  end AS CRITICAL_CIRCULATE_FLAG, 







  CRI.PUBLISH_AT AS CRITICAL_CIRCULATE_AT, 







  case 







    when EXTRACT( 







      epoch 







      FROM 







        ( 







          CRI.PUBLISH_AT - CRI.CREATED_AT 







        ) 







    ) / 60 < 10 then '98175' 







    else '98176' 







  end AS CRITICAL_CIRCULATE_IN10M_FLAG, 







  case 







    EXAM_REPORT.NEG_POS_CODE 







    when '383926' then '98176' 







    when '383927' then '98175' 







    else NULL 







  end AS POSITIVE_FLAG, 







  EXAM_REPORT.REPORT_AT AS REPORT_AT, 







  CAST('98175' AS VARCHAR(20)) AS GIE_RPT_FLAG, 







  CAST('98175' AS VARCHAR(20)) AS EXAM_COUNT_FLAG, 







  CAST('98175' AS VARCHAR(20)) AS ENDO_CENTER_DEPT_FLAG, 







  CASE 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%WTWJ%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%无痛胃镜%' THEN '2' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%WJ%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%胃镜%' THEN '1' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%WTCJ%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%无痛肠镜%' THEN '4' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%CJ%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%肠镜%' THEN '3' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%ERCP%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%ERCP%' THEN '5' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%EUS%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%超声%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%EUS%' THEN '6' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%CAPSULE%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%胶囊%' THEN '7' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%ESD%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%ESD%' THEN '8' 







    ELSE '9' 







  END AS GIE_RPT_TYPE_NO, 







  CASE 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%WTWJ%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%无痛胃镜%' THEN '无痛胃镜' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%GASTROSCO%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%胃镜%' THEN '胃镜' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%WTCJ%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%无痛肠镜%' THEN '无痛肠镜' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%CJ%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%肠镜%' THEN '肠镜' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%ERCP%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%ERCP%' THEN 'ERCP' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%EUS%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%超声%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%EUS%' THEN 'EUS' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%CAPSULE%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%胶囊%' THEN '磁控胶囊胃镜' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%ESD%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%ESD%' THEN 'ESD' 







    WHEN UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NO) LIKE '%ENDOSCO%' 







    OR UPPER(EXAM_CATEGORY.EXAM_CATEGORY_NAME) LIKE '%内镜%' THEN '其它' 







    ELSE '其它' 







  END AS GIE_RPT_TYPE_NAME, 







  NULL AS TECH_GRADE_NO, 







  NULL AS TECH_GRADE_NAME, 







  CAST('98176' AS VARCHAR(20)) AS GIE_L3_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS GIE_L4_FLAG, 







  CAST(NULL AS NUMERIC(9, 2)) AS WITHDRAWAL_TIME_MIN, 







  CAST('98176' AS VARCHAR(20)) AS WITHDRAWAL_GE6MIN_FLAG, 







  CAST(NULL AS NUMERIC(9, 2)) AS BOSTON_SCORE, 







  CAST('98176' AS VARCHAR(20)) AS UGI_EXAM_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS UGI_EXAM_COMPLETE_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS EUS_EXAM_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS COLO_EXAM_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS MCCE_EXAM_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS CAPSULE_COMPLETE_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS BOWEL_PREP_GOOD_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS CECAL_INTUB_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS EUS_EXAM_COMPLETE_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS SEV_COMPLIC_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS ESOPH_CA_DIAG_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS EARLY_ESOPH_CA_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS GASTRIC_CA_DIAG_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS EARLY_GASTRIC_CA_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS CRC_DIAG_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS EARLY_CRC_FLAG, 







  CAST('98176' AS VARCHAR(20)) AS ADENOMA_DETECT_FLAG, 







  CAST('1' AS VARCHAR(20)) AS CURRENT_STATUS, 







  EXAM_REPORT.HOSPITAL_SOID AS HOSPITAL_AREA_ID, 







  EXAM_REPORT.HOSPITAL_SOID AS HOSPITAL_AREA_NO, 







  basedata_organization1.id AS HOSP_SCOPE_SOID, 







  basedata_organization2.id AS HOSPITAL_SOID, 







  'WIN60' AS SYS_SOID, 







  CAST(EXAM_REPORT.IS_DEL AS INT) AS IS_DEL, 







  EXAM_REPORT.CREATED_AT AS CREATED_AT, 







  EXAM_REPORT.MODIFIED_AT AS MODIFIED_AT, 







  EXAM_REPORT.EXAM_CONCLUSION_PLAIN_TEXT 







FROM 







  TMP.TEMP_medtech_ris_qc_rpt_gie_main main 







  inner join ods_win60.EXAM_REPORT on main.MEDTECH_RPT_ID = EXAM_REPORT.EXAM_TASK_ID  AND EXAM_REPORT.IS_DEL = 0







  INNER JOIN ods_win60.EXAM_TASK ON EXAM_REPORT.EXAM_TASK_ID = EXAM_TASK.EXAM_TASK_ID  AND EXAM_TASK.IS_DEL = 0







  INNER JOIN ods_win60.EXAM_CATEGORY on EXAM_CATEGORY.EXAM_CATEGORY_ID = EXAM_TASK.EXAM_CATEGORY_ID 







  INNER JOIN ods_win60.EXAM_ENCOUNTER EXAM_ENCOUNTER on EXAM_TASK.EXAM_ENCOUNTER_ID = EXAM_ENCOUNTER.EXAM_ENCOUNTER_ID AND EXAM_ENCOUNTER.IS_DEL = 0







  LEFT JOIN LATERAL ( SELECT E.* FROM ods_win60.EXAM_CRITICAL_VALUES E WHERE E.EXAM_TASK_ID = EXAM_REPORT.EXAM_TASK_ID AND E.IS_DEL = 0 ORDER BY E.CREATED_AT DESC LIMIT 1 ) CRI ON TRUE  







  LEFT JOIN public.basedata_organization basedata_organization1 on basedata_organization1.code = cast(EXAM_REPORT.HOSPITAL_SOID as varchar) 







  LEFT JOIN public.basedata_organization basedata_organization2 on basedata_organization2.code = cast( 







    COALESCE( 







      EXAM_TASK.SOURCE_HOSPITAL_SOID, 







      EXAM_REPORT.HOSPITAL_SOID 







    ) as varchar 







  ); 







 







--=======================诊疗技术级别======================================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  TECH_GRADE_NO = ( 







    select 







      case 







        when c.SPECIAL_ITEM_CLASS_NAME like '%一级%' then '1' 







        when c.SPECIAL_ITEM_CLASS_NAME like '%二级%' then '2' 







        when c.SPECIAL_ITEM_CLASS_NAME like '%三级%' then '3' 







        when c.SPECIAL_ITEM_CLASS_NAME like '%四级%' then '4' 







        else NULL 







      END 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a, 







      ods_win60.EXAM_SPECIAL_ITEM c 







    where 







      a.DIAG_TREAT_ITEM_RESULT = c.SPECIAL_ITEM_NO 







	  and a.DIAG_TREAT_ITEM_NO = 'zljsjb'







	  and c.HOSPITAL_SOID = a.HOSPITAL_SOID







      and a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST( 







        TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT 







      ) 







      and c.SYSTEM_SOURCE_NO = 'EIS' 







      and cast(c.HOSPITAL_SOID as VARCHAR) = TEMP_medtech_ris_qc_rpt_gie.HOSPITAL_SOID 







      and a.DIAG_TREAT_ITEM_NO = 'levelScoreTable' 







      and c.SPECIAL_ITEM_CLASS_NAME like '%诊疗技术%' 







  ); 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  TECH_GRADE_NAME = case 







    TECH_GRADE_NO 







    when '1' then 'GIE_L1' 







    when '2' then 'GIE_L2' 







    when '3' then 'GIE_L3' 







    when '4' then 'GIE_L4' 







    else null 







  end 







where 







  TECH_GRADE_NO IS NOT NULL; 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  GIE_L3_FLAG = '98175' 







where 







  TECH_GRADE_NAME = 'GIE_L3'; 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  GIE_L4_FLAG = '98175' 







where 







  TECH_GRADE_NAME = 'GIE_L4'; 







 







-- ===================== WITHDRAWAL_GE6MIN_FLAG 退镜时间 ===================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  WITHDRAWAL_TIME_MIN = ( 







    select 







      EXTRACT( 







        EPOCH 







        FROM 







          a.DIAG_TREAT_ITEM_RESULT:: TIME 







      ) / 60 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'tjsc' 







      and a.DIAG_TREAT_ITEM_RESULT_NO = 'backEndoscopeValue' 







  ); 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  WITHDRAWAL_GE6MIN_FLAG = case 







    when WITHDRAWAL_TIME_MIN >= 6 then '98175' 







    else '98176' 







  end 







where 







  WITHDRAWAL_TIME_MIN IS NOT NULL; 







 







-- ===================== BOSTON_SCORE 波士顿评分============================================= 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  BOSTON_SCORE = ( 







    select 







      sum(CAST(a.DIAG_TREAT_ITEM_RESULT as smallint)) 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a







    where  a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'gutScoreTable' 







  ); 







 







-- ===================== UGI_EXAM_FLAG 上消化道内镜检查标志 ===================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  UGI_EXAM_FLAG = '98175' 







where 







  exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'sxhdjcsfwz' 







      and a.DIAG_TREAT_ITEM_RESULT in ('是', '否') 







  ); 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  UGI_EXAM_FLAG = '98175' 







where 







  GIE_RPT_TYPE_NO in ('1', '2') 







  and UGI_EXAM_FLAG = '98176'; 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  UGI_EXAM_COMPLETE_FLAG = '98175' 







where 







  UGI_EXAM_FLAG = '98175' 







  and exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'sxhdjcsfwz' 







      and a.DIAG_TREAT_ITEM_RESULT in ('是') 







  ); 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  EUS_EXAM_FLAG = '98175' 







where 







  GIE_RPT_TYPE_NO = '6'; 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  COLO_EXAM_FLAG = '98175' 







where 







  exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'sxhdjcsfwz' 







      and a.DIAG_TREAT_ITEM_RESULT in ('是', '否') 







  ); 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  COLO_EXAM_FLAG = '98175' 







where 







  GIE_RPT_TYPE_NO in ('3', '4') 







  and COLO_EXAM_FLAG = '98176'; 







 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  MCCE_EXAM_FLAG = '98175' 







where 







  GIE_RPT_TYPE_NO = '7'; 







 







-- ===================== CAPSULE_COMPLETE_FLAG 磁控胶囊胃镜检查完整标志 ===================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  CAPSULE_COMPLETE_FLAG = '98175' 







where 







  MCCE_EXAM_FLAG = '98175' 







  and exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'jnnjjcwz' 







      and a.DIAG_TREAT_ITEM_RESULT in ('是') 







  ); 







 







-- ===================== BOWEL_PREP_GOOD_FLAG 肠道准备优良标志 ===================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  BOWEL_PREP_GOOD_FLAG = '98175' 







where 







  COLO_EXAM_FLAG = '98175' 







  and ( 







    EXAM_CONCLUSION_PLAIN_TEXT LIKE '%好%' 







    or EXAM_CONCLUSION_PLAIN_TEXT LIKE '%优%' 







    or EXAM_CONCLUSION_PLAIN_TEXT LIKE '%良好%' 







  ); 







 







-- ===================== CECAL_INTUB_FLAG 到达盲肠标志 ===================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  CECAL_INTUB_FLAG = '98175' 







where 







  COLO_EXAM_FLAG = '98175' 







  and exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'ddmc' 







      and a.DIAG_TREAT_ITEM_RESULT in ('是') 







  ); 







 







-- ===================== EUS_EXAM_COMPLETE_FLAG EUS检查完整标志 ===================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  EUS_EXAM_COMPLETE_FLAG = '98175' 







where 







  EUS_EXAM_FLAG = '98175' 







  and exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'EUS_jcwz' 







      and a.DIAG_TREAT_ITEM_RESULT in ('是') 







  ); 







 







-- ===================== SEV_COMPLIC_FLAG 相关严重并发症标志 ===================== 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  SEV_COMPLIC_FLAG = '98175' 







where 







  exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS'  







      and a.DIAG_TREAT_ITEM_NO = 'xgyzbfz' 







      and COALESCE(DIAG_TREAT_ITEM_RESULT, '') <> '' 







  ); 







 







-- ===================== 癌症相关诊断标志 ===================== 







-- ESOPH_CA_DIAG_FLAG 食管癌诊断标志 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  ESOPH_CA_DIAG_FLAG = '98175' 







where 







  exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'sgablzd' 







      and COALESCE(DIAG_TREAT_ITEM_RESULT, '') not in ('', '不是癌症') 







  ); 







 







-- EARLY_ESOPH_CA_FLAG 早期食管癌标志 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  EARLY_ESOPH_CA_FLAG = '98175' 







where 







  ESOPH_CA_DIAG_FLAG = '98175' 







  and exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'sgablzd' 







      and COALESCE(DIAG_TREAT_ITEM_RESULT, '') = '确诊早期食管癌' 







  ); 







 







-- GASTRIC_CA_DIAG_FLAG 胃癌诊断标志 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  GASTRIC_CA_DIAG_FLAG = '98175' 







where 







  exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'sgblzd' 







      and COALESCE(DIAG_TREAT_ITEM_RESULT, '') not in ('', '不是胃癌') 







  ); 







 







-- EARLY_GASTRIC_CA_FLAG 早期胃癌标志 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  EARLY_GASTRIC_CA_FLAG = '98175' 







where 







  GASTRIC_CA_DIAG_FLAG = '98175' 







  and exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'sgblzd' 







      and COALESCE(DIAG_TREAT_ITEM_RESULT, '') = '确诊早期胃癌' 







  ); 







 







-- CRC_DIAG_FLAG 结直肠癌诊断标志 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  CRC_DIAG_FLAG = '98175' 







where 







  exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'jcjblzd' 







      and COALESCE(DIAG_TREAT_ITEM_RESULT, '') not in ('', '不是癌症') 







  ); 







 







-- EARLY_CRC_FLAG 早期结直肠癌标志 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  EARLY_CRC_FLAG = '98175' 







where 







  CRC_DIAG_FLAG = '98175' 







  and exists ( 







    select 







      1 







    from 







      ods_win60.EXAM_DIAG_TREAT b, 







      ods_win60.EXAM_DIAG_TREAT_RESULT a 







    where a.EXAM_DIAG_TREAT_ID = b.EXAM_DIAG_TREAT_ID 







      and b.EXAM_TASK_ID = CAST(TEMP_medtech_ris_qc_rpt_gie.MEDTECH_RPT_ID as FLOAT ) 







      and b.SYSTEM_SOURCE_NO = 'EIS' 







      and a.DIAG_TREAT_ITEM_NO = 'jcjblzd' 







      and COALESCE(DIAG_TREAT_ITEM_RESULT, '') = '确诊早期癌症' 







  ); 







 







-- ADENOMA_DETECT_FLAG 结直肠腺瘤检出标志 







Update 







  TMP.TEMP_medtech_ris_qc_rpt_gie 







set 







  ADENOMA_DETECT_FLAG = '98175' 







where 







  COLO_EXAM_FLAG = '98175' 







  and EXAM_CONCLUSION_PLAIN_TEXT LIKE '%腺瘤%'; 







 







----删除重复记录  







delete from 







  public.MEDTECH_RIS_QCTAG_RPT_GIE a 







where 







  exists ( 







    select 







      1 







    from 







      tmp.TEMP_medtech_ris_qc_rpt_gie b 







    where 







      a.MEDTECH_RPT_ID = cast(b.MEDTECH_RPT_ID as varchar) 







      and a.hosp_scope_soid = b.hosp_scope_soid 







      and a.sys_soid = b.sys_soid 







  ); 







 







insert into 







  "public".MEDTECH_RIS_QCTAG_RPT_GIE( 







    MEDTECH_RPT_ID, 







    MEDTECH_RPT_NO, 







    ENC_REG_SEQ_NO, 







    MRN, 







    EXAM_START_AT, 







    EXAM_END_AT, 







    ABNORMAL_FLAG, 







    CRITICAL_FLAG, 







    CRITICAL_AT, 







    CRITICAL_CIRCULATE_FLAG, 







    CRITICAL_CIRCULATE_AT, 







    CRITICAL_CIRCULATE_IN10M_FLAG, 







    POSITIVE_FLAG, 







    REPORT_AT, 







    GIE_RPT_FLAG, 







    EXAM_COUNT_FLAG, 







    ENDO_CENTER_DEPT_FLAG, 







    GIE_RPT_TYPE_NO, 







    GIE_RPT_TYPE_NAME, 







    TECH_GRADE_NO, 







    TECH_GRADE_NAME, 







    GIE_L3_FLAG, 







    GIE_L4_FLAG, 







    WITHDRAWAL_TIME_MIN, 







    WITHDRAWAL_GE6MIN_FLAG, 







    BOSTON_SCORE, 







    UGI_EXAM_FLAG, 







    UGI_EXAM_COMPLETE_FLAG, 







    EUS_EXAM_FLAG, 







    COLO_EXAM_FLAG, 







    MCCE_EXAM_FLAG, 







    CAPSULE_COMPLETE_FLAG, 







    BOWEL_PREP_GOOD_FLAG, 







    CECAL_INTUB_FLAG, 







    EUS_EXAM_COMPLETE_FLAG, 







    SEV_COMPLIC_FLAG, 







    ESOPH_CA_DIAG_FLAG, 







    EARLY_ESOPH_CA_FLAG, 







    GASTRIC_CA_DIAG_FLAG, 







    EARLY_GASTRIC_CA_FLAG, 







    CRC_DIAG_FLAG, 







    EARLY_CRC_FLAG, 







    ADENOMA_DETECT_FLAG, 







    CURRENT_STATUS, 







    HOSPITAL_AREA_ID, 







    HOSPITAL_AREA_NO, 







    HOSP_SCOPE_SOID, 







    HOSPITAL_SOID, 







    SYS_SOID, 







    IS_DEL, 







    CREATED_AT, 







    MODIFIED_AT,







	 SYS_DATA_SOURCE,







    IS_SYNC,







    LOCAL_CREATED_AT,







    LOCAL_MODIFIED_AT,







    SOURCE_TABLE_CREATED_AT,







    LOCAL_TABLE_CREATED_AT







  ) 







SELECT 







  MEDTECH_RPT_ID, 







  MEDTECH_RPT_NO, 







  ENC_REG_SEQ_NO, 







  MRN, 







  EXAM_START_AT, 







  EXAM_END_AT, 







  ABNORMAL_FLAG, 







  CRITICAL_FLAG, 







  CRITICAL_AT, 







  CRITICAL_CIRCULATE_FLAG, 







  CRITICAL_CIRCULATE_AT, 







  CRITICAL_CIRCULATE_IN10M_FLAG, 







  POSITIVE_FLAG, 







  REPORT_AT, 







  GIE_RPT_FLAG, 







  EXAM_COUNT_FLAG, 







  ENDO_CENTER_DEPT_FLAG, 







  GIE_RPT_TYPE_NO, 







  GIE_RPT_TYPE_NAME, 







  TECH_GRADE_NO, 







  TECH_GRADE_NAME, 







  GIE_L3_FLAG, 







  GIE_L4_FLAG, 







  WITHDRAWAL_TIME_MIN, 







  WITHDRAWAL_GE6MIN_FLAG, 







  BOSTON_SCORE, 







  UGI_EXAM_FLAG, 







  UGI_EXAM_COMPLETE_FLAG, 







  EUS_EXAM_FLAG, 







  COLO_EXAM_FLAG, 







  MCCE_EXAM_FLAG, 







  CAPSULE_COMPLETE_FLAG, 







  BOWEL_PREP_GOOD_FLAG, 







  CECAL_INTUB_FLAG, 







  EUS_EXAM_COMPLETE_FLAG, 







  SEV_COMPLIC_FLAG, 







  ESOPH_CA_DIAG_FLAG, 







  EARLY_ESOPH_CA_FLAG, 







  GASTRIC_CA_DIAG_FLAG, 







  EARLY_GASTRIC_CA_FLAG, 







  CRC_DIAG_FLAG, 







  EARLY_CRC_FLAG, 







  ADENOMA_DETECT_FLAG, 







  CURRENT_STATUS, 







  HOSPITAL_AREA_ID, 







  HOSPITAL_AREA_NO, 







  HOSP_SCOPE_SOID, 







  HOSPITAL_SOID, 







  SYS_SOID, 







  IS_DEL, 







  CREATED_AT, 







  MODIFIED_AT,







 CAST('EXAM_REPORT' AS VARCHAR ) AS SYS_DATA_SOURCE,







 '1' AS  IS_SYNC,







 NOW() AS  LOCAL_CREATED_AT,







 NOW() AS  LOCAL_MODIFIED_AT,







 CAST(MODIFIED_AT AS VARCHAR) AS  SOURCE_TABLE_CREATED_AT,







 CAST(NOW() AS VARCHAR)  AS  LOCAL_TABLE_CREATED_AT







FROM 







  TMP.TEMP_medtech_ris_qc_rpt_gie;







