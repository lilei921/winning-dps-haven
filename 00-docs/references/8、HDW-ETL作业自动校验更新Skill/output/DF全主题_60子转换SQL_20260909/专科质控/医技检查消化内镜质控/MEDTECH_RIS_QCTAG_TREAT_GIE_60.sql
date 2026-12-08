-- 消化内镜治疗操作质量标签



-- 数据来源：EXAM_DIAG_TREAT（诊疗记录）、EXAM_DIAG_TREAT_RESULT（诊疗结果明细）、



--          EXAM_SPECIAL_ITEM（特殊项目字典）、EXAM_TASK（检查任务）







-- 过滤增量变更的主表



DROP TABLE IF EXISTS TMP.TEMP_medtech_ris_qc_treat_gie_main;



CREATE TABLE TMP.TEMP_medtech_ris_qc_treat_gie_main



as



select



    A.EXAM_DIAG_TREAT_ID AS PROCEDURE_ID



from ods_win60.EXAM_DIAG_TREAT A,



ods_win60.EXAM_TASK T,



ods_win60.EXAM_ENCOUNTER enc,



ods_win60.EXAM_DIAG_TREAT_RESULT E,



ods_win60.EXAM_SPECIAL_ITEM C



WHERE A.EXAM_TASK_ID = T.EXAM_TASK_ID



	AND T.EXAM_ENCOUNTER_ID = enc.EXAM_ENCOUNTER_ID



	AND A.EXAM_DIAG_TREAT_ID = E.EXAM_DIAG_TREAT_ID



	AND E.DIAG_TREAT_ITEM_RESULT = C.SPECIAL_ITEM_NO



	AND E.DIAG_TREAT_ITEM_NO = 'zljsjb'



	AND C.HOSPITAL_SOID = E.HOSPITAL_SOID



	AND C.EXAM_MAIN_CATEGORY_NO = T.EXAM_MAIN_CATEGORY_NO



	AND C.SPECIAL_ITEM_CLASS_NAME LIKE '%诊疗技术%'



	AND C.SYSTEM_SOURCE_NO = 'EIS'



	AND C.IS_DEL = 0



	AND (A.lake_modified_at::TIMESTAMP > ${QCTAG_INCREMENT_TIME}



    OR T.lake_modified_at::TIMESTAMP > ${QCTAG_INCREMENT_TIME}



    OR enc.lake_modified_at::TIMESTAMP > ${QCTAG_INCREMENT_TIME}



    OR C.lake_modified_at::TIMESTAMP > ${QCTAG_INCREMENT_TIME});







DROP TABLE IF EXISTS TMP.TEMP_medtech_ris_qc_treat_gie;







CREATE TABLE IF NOT EXISTS TMP.TEMP_medtech_ris_qc_treat_gie (



    PROCEDURE_ID            VARCHAR(64)  NOT NULL, -- 内镜治疗操作标识



    ENCOUNTER_ID            VARCHAR(64)  NULL,     -- 就诊标识



    ENCOUNTER_TYPE_CODE     VARCHAR(64)  NULL,     -- 就诊类型编码



    ENCOUNTER_TYPE_NO       VARCHAR(64)  NULL,     -- 就诊类型代码



    ENCOUNTER_TYPE_NAME     VARCHAR(128) NULL,     -- 就诊类型名称



    PERSON_ID               VARCHAR(64)  NULL,     -- 人员信息标识



    FULL_NAME               VARCHAR(128) NULL,     -- 姓名



    PROCEDURE_TIME          TIMESTAMP    NULL,     -- 操作时间



    EXEC_DEPT_ID            VARCHAR(64)  NULL,     -- 执行科室标识



    EXEC_DEPT_NO            VARCHAR(64)  NULL,     -- 执行科室编号



    EXEC_DEPT_NAME          VARCHAR(128) NULL,     -- 执行科室名称



    PROCEDURE_TYPE_ID       VARCHAR(64)  NOT NULL, -- 操作类型标识



    PROCEDURE_TYPE_NO       VARCHAR(64)  NULL,     -- 操作类型编码



    PROCEDURE_TYPE_NAME     VARCHAR(128) NULL,     -- 操作类型名称



    GIE_RPT_FLAG            VARCHAR(64)  NULL,     -- 消化内镜报告标志



    EXAM_COUNT_FLAG         VARCHAR(64)  NULL,     -- 检查计数标志



    ENDO_CENTER_DEPT_FLAG   VARCHAR(64)  NULL,     -- 消化内镜中心科室标志



    TECH_GRADE_NO           VARCHAR(64)  NULL,     -- 技术等级编号



    TECH_GRADE_NAME         VARCHAR(128) NULL,     -- 技术等级名称



    GIE_L3_FLAG             VARCHAR(64)  NULL,     -- 内镜三级治疗标志



    GIE_L4_FLAG             VARCHAR(64)  NULL,     -- 内镜四级治疗标志



    ERCP_PROC_FLAG          VARCHAR(64)  NULL,     -- ERCP操作标志



    ERCP_DEEP_CANNUL_FLAG   VARCHAR(64)  NULL,     -- ERCP深插管标志



    ESD_PROC_FLAG           VARCHAR(64)  NULL,     -- ESD操作标志



    ESD_R0_FLAG             VARCHAR(64)  NULL,     -- ESD R0切除标志



    EUSFNA_PROC_FLAG        VARCHAR(64)  NULL,     -- EUS-FNA操作标志



    FNA_PATH_POS_FLAG       VARCHAR(64)  NULL,     -- FNA病理阳性标志



    BILE_DUCT_STONE_FLAG    VARCHAR(64)  NULL,     -- 胆总管结石标志



    BILE_DUCT_STONE_CLEAR_FLAG VARCHAR(64) NULL,   -- 胆总管结石清除标志



    PANCREATIC_CA_FLAG      VARCHAR(64)  NULL,     -- 胰腺癌标志



    EARLY_DIGEST_CA_FLAG    VARCHAR(64)  NULL,     -- 早期消化道癌标志



    SEV_COMPLIC_FLAG        VARCHAR(64)  NULL,     -- 相关严重并发症标志



    CURRENT_STATUS          VARCHAR(64)  NOT NULL, -- 当前记录状态



    HOSPITAL_AREA_ID        VARCHAR(64)  NULL,     -- 院区标识



    HOSPITAL_AREA_NO        VARCHAR(64)  NULL,     -- 院区编码



    HOSP_SCOPE_SOID         VARCHAR(64)  NOT NULL, -- 医疗机构SOID



    HOSPITAL_SOID           VARCHAR(64)  NOT NULL, -- 医院SOID



    SYS_SOID                VARCHAR(64)  NOT NULL, -- 系统SOID



    IS_DEL                  SMALLINT     NOT NULL, -- 逻辑删除



    CREATED_AT              TIMESTAMP    NOT NULL, -- 创建日期时间



    MODIFIED_AT             TIMESTAMP    NULL,      -- 最后修改日期时间



	SPECIAL_ITEM_CLASS_NAME VARCHAR(64)  NOT NULL



);







-- ===================== 插入初始记录 ==========================



INSERT INTO TMP.TEMP_medtech_ris_qc_treat_gie (



    PROCEDURE_ID,



    ENCOUNTER_ID,



    ENCOUNTER_TYPE_CODE,



    ENCOUNTER_TYPE_NO,



    ENCOUNTER_TYPE_NAME,



    PERSON_ID,



    FULL_NAME,



    PROCEDURE_TIME,



    EXEC_DEPT_ID,



    EXEC_DEPT_NO,



    EXEC_DEPT_NAME,



    PROCEDURE_TYPE_ID,



    PROCEDURE_TYPE_NO,



    PROCEDURE_TYPE_NAME,



    GIE_RPT_FLAG,



    EXAM_COUNT_FLAG,



    ENDO_CENTER_DEPT_FLAG,



    TECH_GRADE_NO,



    TECH_GRADE_NAME,



    GIE_L3_FLAG,



    GIE_L4_FLAG,



    ERCP_PROC_FLAG,



    ERCP_DEEP_CANNUL_FLAG,



    ESD_PROC_FLAG,



    ESD_R0_FLAG,



    EUSFNA_PROC_FLAG,



    FNA_PATH_POS_FLAG,



    BILE_DUCT_STONE_FLAG,



    BILE_DUCT_STONE_CLEAR_FLAG,



    PANCREATIC_CA_FLAG,



    EARLY_DIGEST_CA_FLAG,



    SEV_COMPLIC_FLAG,



    CURRENT_STATUS,



    HOSPITAL_AREA_ID,



    HOSPITAL_AREA_NO,



    HOSP_SCOPE_SOID,



    HOSPITAL_SOID,



    SYS_SOID,



    IS_DEL,



    CREATED_AT,



    MODIFIED_AT,



	SPECIAL_ITEM_CLASS_NAME



)



SELECT DISTINCT



    A.EXAM_DIAG_TREAT_ID                                     AS PROCEDURE_ID,



    enc.ENCOUNTER_NO										 AS ENCOUNTER_ID,



    T.ENCOUNTER_TYPE_NO										 AS ENCOUNTER_TYPE_CODE,



    (select case DICT_ITEM_NAME when '门诊' then '1' when '急诊' then '2' when '体检' then '3' when '住院' then '4' else '1' end 



	from ods_win60.EXAM_DICTIONARY d where DICT_CLASS_NAME ='就诊类型代码' and DICT_ITEM_NO=T.ENCOUNTER_TYPE_NO and d.SYSTEM_SOURCE_NO=T.SYSTEM_SOURCE_NO and 



	d.HOSPITAL_SOID=T.HOSPITAL_SOID)                         AS ENCOUNTER_TYPE_NO,



    (select DICT_ITEM_NAME from ods_win60.EXAM_DICTIONARY d where DICT_CLASS_NAME ='就诊类型代码' and DICT_ITEM_NO=T.ENCOUNTER_TYPE_NO and d.SYSTEM_SOURCE_NO=T.SYSTEM_SOURCE_NO 



	and d.HOSPITAL_SOID=T.HOSPITAL_SOID)                     AS ENCOUNTER_TYPE_NAME,



    T.PATIENT_NO                                             AS PERSON_ID,



    T.FULL_NAME                                              AS FULL_NAME,



    A.CREATED_AT											 AS PROCEDURE_TIME,



    CAST(T.EXEC_DEPT_ID AS VARCHAR(64))                      AS EXEC_DEPT_ID,



    T.EXEC_DEPT_NO                                           AS EXEC_DEPT_NO,



    COALESCE(
        (SELECT ORG.ORG_NAME
           FROM ods_win60.ORGANIZATION ORG
          WHERE ORG.ORG_ID = T.EXEC_DEPT_ID
            AND COALESCE(ORG.LAKE_DEL_FLAG, 0) = 0
          LIMIT 1),
        (SELECT ORG.ORG_NAME
           FROM ods_win60.ORGANIZATION ORG
          WHERE ORG.ORG_NO = T.EXEC_DEPT_NO
            AND COALESCE(ORG.LAKE_DEL_FLAG, 0) = 0
          LIMIT 1)
    )                                                        AS EXEC_DEPT_NAME,


    C.EXAM_SPECIAL_ITEM_ID                                   AS PROCEDURE_TYPE_ID,



    C.SPECIAL_ITEM_NO                                        AS PROCEDURE_TYPE_NO,



    C.SPECIAL_ITEM_NAME                                      AS PROCEDURE_TYPE_NAME,



    CAST('98175' AS VARCHAR(20))                             AS GIE_RPT_FLAG,



    CAST('98175' AS VARCHAR(20))                             AS EXAM_COUNT_FLAG,



    CAST('98175' AS VARCHAR(20))                             AS ENDO_CENTER_DEPT_FLAG,



    NULL                                                     AS TECH_GRADE_NO,



    NULL                                                     AS TECH_GRADE_NAME,



    CAST('98176' AS VARCHAR(20))                             AS GIE_L3_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS GIE_L4_FLAG,



    CAST('98176' AS VARCHAR(20))							 AS ERCP_PROC_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS ERCP_DEEP_CANNUL_FLAG,



    CAST('98176' AS VARCHAR(20))							 AS ESD_PROC_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS ESD_R0_FLAG,



    CAST('98176' AS VARCHAR(20))							 AS EUSFNA_PROC_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS FNA_PATH_POS_FLAG,



    CAST('98176' AS VARCHAR(20))							 AS BILE_DUCT_STONE_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS BILE_DUCT_STONE_CLEAR_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS PANCREATIC_CA_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS EARLY_DIGEST_CA_FLAG,



    CAST('98176' AS VARCHAR(20))                             AS SEV_COMPLIC_FLAG,



    CAST('1' AS VARCHAR(20))                                 AS CURRENT_STATUS,



    T.HOSPITAL_SOID                                          AS HOSPITAL_AREA_ID,



    T.HOSPITAL_SOID                                          AS HOSPITAL_AREA_NO,



    basedata_organization1.id                                AS HOSP_SCOPE_SOID,



    basedata_organization2.id                                AS HOSPITAL_SOID,



    'WIN60'                                                  AS SYS_SOID,



    CAST(0 AS INT)                                           AS IS_DEL,



    CURRENT_TIMESTAMP                                        AS CREATED_AT,



    CURRENT_TIMESTAMP                                        AS MODIFIED_AT,



	C.SPECIAL_ITEM_CLASS_NAME                                AS SPECIAL_ITEM_CLASS_NAME



FROM



    TMP.TEMP_medtech_ris_qc_treat_gie_main main,



    ods_win60.EXAM_DIAG_TREAT A,



    ods_win60.EXAM_TASK T,



    ods_win60.EXAM_ENCOUNTER enc,



	ods_win60.EXAM_DIAG_TREAT_RESULT E,



    ods_win60.EXAM_SPECIAL_ITEM C,



    public.basedata_organization basedata_organization1,



    public.basedata_organization basedata_organization2



WHERE main.PROCEDURE_ID = A.EXAM_DIAG_TREAT_ID



  AND A.EXAM_TASK_ID = T.EXAM_TASK_ID



  AND T.EXAM_ENCOUNTER_ID = enc.EXAM_ENCOUNTER_ID



  AND A.EXAM_DIAG_TREAT_ID = E.EXAM_DIAG_TREAT_ID



  AND E.DIAG_TREAT_ITEM_RESULT = C.SPECIAL_ITEM_NO



  AND E.DIAG_TREAT_ITEM_NO = 'zljsjb'



  AND C.HOSPITAL_SOID = E.HOSPITAL_SOID



  AND C.EXAM_MAIN_CATEGORY_NO = T.EXAM_MAIN_CATEGORY_NO



  AND basedata_organization1.code = CAST(T.HOSPITAL_SOID AS VARCHAR)



  AND basedata_organization2.code = CAST(COALESCE(T.SOURCE_HOSPITAL_SOID, T.HOSPITAL_SOID) AS VARCHAR)



  AND C.SPECIAL_ITEM_CLASS_NAME LIKE '%诊疗技术%'



  AND C.SYSTEM_SOURCE_NO = 'EIS'



  AND C.IS_DEL = 0;







-- ===================== 技术等级 ========================================



Update TMP.TEMP_medtech_ris_qc_treat_gie



set TECH_GRADE_NO =  case when SPECIAL_ITEM_CLASS_NAME like '%一级%' then '1'



                                  when SPECIAL_ITEM_CLASS_NAME like '%二级%' then '2'



                                  when SPECIAL_ITEM_CLASS_NAME like '%三级%' then '3'



                                  when SPECIAL_ITEM_CLASS_NAME like '%四级%' then '4'



                             else NULL END;







Update TMP.TEMP_medtech_ris_qc_treat_gie



set TECH_GRADE_NAME = case TECH_GRADE_NO when '1' then 'GIE_L1' when '2' then 'GIE_L2'



                                          when '3' then 'GIE_L3' when '4' then 'GIE_L4'



                     else null end



where TECH_GRADE_NO IS NOT NULL;







Update TMP.TEMP_medtech_ris_qc_treat_gie set GIE_L3_FLAG = '98175' where TECH_GRADE_NAME = 'GIE_L3';







Update TMP.TEMP_medtech_ris_qc_treat_gie set GIE_L4_FLAG = '98175' where TECH_GRADE_NAME = 'GIE_L4';







-- ===================== ERCP深插管标志 =======================================



Update TMP.TEMP_medtech_ris_qc_treat_gie set ERCP_PROC_FLAG = '98175'



where exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and (B.DIAG_TREAT_ITEM_NAME Like '%ERCP%' or B.DIAG_TREAT_ITEM_NO Like '%ERCP%'));







Update TMP.TEMP_medtech_ris_qc_treat_gie set ERCP_DEEP_CANNUL_FLAG = '98175'



where ERCP_PROC_FLAG = '98175'



  and exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and B.DIAG_TREAT_ITEM_NO = 'ERCP_xzxscgcg'



                 and B.DIAG_TREAT_ITEM_RESULT = '是');







-- ===================== ESD R0切除标志 =======================================



Update TMP.TEMP_medtech_ris_qc_treat_gie set ESD_PROC_FLAG = '98175'



where exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and (B.DIAG_TREAT_ITEM_NAME Like '%ESD%' or B.DIAG_TREAT_ITEM_NO Like '%ESD%'));







Update TMP.TEMP_medtech_ris_qc_treat_gie set ESD_R0_FLAG = '98175'



where ESD_PROC_FLAG = '98175'



  and exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and B.DIAG_TREAT_ITEM_NO = 'hxhdzanjnmxbls_ESD' and B.DIAG_TREAT_ITEM_RESULT = '是');







-- ===================== FNA病理阳性标志 =======================================



Update TMP.TEMP_medtech_ris_qc_treat_gie set EUSFNA_PROC_FLAG = '98175'



where exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and (B.DIAG_TREAT_ITEM_NAME Like '%EUS%FNA%' or B.DIAG_TREAT_ITEM_NO Like '%EUS%FNA%'));







Update TMP.TEMP_medtech_ris_qc_treat_gie set FNA_PATH_POS_FLAG = '98175'



where EUSFNA_PROC_FLAG = '98175'



  and exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and B.DIAG_TREAT_ITEM_NO = 'eusblbb' and B.DIAG_TREAT_ITEM_RESULT = '阳性');







-- ===================== 胆总管结石清除标志 =======================================



Update TMP.TEMP_medtech_ris_qc_treat_gie set BILE_DUCT_STONE_FLAG = '98175'



where exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and (B.DIAG_TREAT_ITEM_NAME Like '%胆%管%结石%' or B.DIAG_TREAT_ITEM_NAME Like '%胆%道%结石%'));







Update TMP.TEMP_medtech_ris_qc_treat_gie set BILE_DUCT_STONE_CLEAR_FLAG = '98175' 



where BILE_DUCT_STONE_FLAG = '98175'



  and exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and B.DIAG_TREAT_ITEM_NO = 'ERCP_dzgjsqccg' and B.DIAG_TREAT_ITEM_RESULT = '是');







-- ===================== 相关严重并发症标志 =======================================



Update TMP.TEMP_medtech_ris_qc_treat_gie set SEV_COMPLIC_FLAG = '98175'



where exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and B.DIAG_TREAT_ITEM_NO = 'xgyzbfz' and B.DIAG_TREAT_ITEM_RESULT not in ('无',''));







-- ===================== 胰腺癌标志 =======================================



Update TMP.TEMP_medtech_ris_qc_treat_gie set PANCREATIC_CA_FLAG = '98175'



where exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B where  B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and B.DIAG_TREAT_ITEM_NO = 'yxablzd' and B.DIAG_TREAT_ITEM_RESULT like '%确诊%');







-- ===================== 早期消化道癌标志 =======================================



Update TMP.TEMP_medtech_ris_qc_treat_gie set EARLY_DIGEST_CA_FLAG = '98175'



where exists (select 1 from ods_win60.EXAM_DIAG_TREAT_RESULT B



               where B.EXAM_DIAG_TREAT_ID = CAST(TEMP_medtech_ris_qc_treat_gie.PROCEDURE_ID AS NUMERIC)



                 and B.DIAG_TREAT_ITEM_NO in ('sgablzd', 'sgblzd') and B.DIAG_TREAT_ITEM_RESULT like '%确诊%早期%');







-- ===================== 删除重复记录 =======================================



delete from public.MEDTECH_RIS_QCTAG_TREAT_GIE a



where exists (select 1 from TMP.TEMP_medtech_ris_qc_treat_gie b



               where a.PROCEDURE_ID = cast(b.PROCEDURE_ID as varchar)



                 and a.HOSP_SCOPE_SOID = b.HOSP_SCOPE_SOID



                 and a.SYS_SOID = b.SYS_SOID);







-- ===================== 写入目标表 =======================================



INSERT INTO public.MEDTECH_RIS_QCTAG_TREAT_GIE (



    PROCEDURE_ID,



    ENCOUNTER_ID,



    ENCOUNTER_TYPE_CODE,



    ENCOUNTER_TYPE_NO,



    ENCOUNTER_TYPE_NAME,



    PERSON_ID,



    FULL_NAME,



    PROCEDURE_TIME,



    EXEC_DEPT_ID,



    EXEC_DEPT_NO,



    EXEC_DEPT_NAME,



    PROCEDURE_TYPE_ID,



    PROCEDURE_TYPE_NO,



    PROCEDURE_TYPE_NAME,



    GIE_RPT_FLAG,



    EXAM_COUNT_FLAG,



    ENDO_CENTER_DEPT_FLAG,



    TECH_GRADE_NO,



    TECH_GRADE_NAME,



    GIE_L3_FLAG,



    GIE_L4_FLAG,



    ERCP_PROC_FLAG,



    ERCP_DEEP_CANNUL_FLAG,



    ESD_PROC_FLAG,



    ESD_R0_FLAG,



    EUSFNA_PROC_FLAG,



    FNA_PATH_POS_FLAG,



    BILE_DUCT_STONE_FLAG,



    BILE_DUCT_STONE_CLEAR_FLAG,



    PANCREATIC_CA_FLAG,



    EARLY_DIGEST_CA_FLAG,



    SEV_COMPLIC_FLAG,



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



    PROCEDURE_ID,



    ENCOUNTER_ID,



    ENCOUNTER_TYPE_CODE,



    ENCOUNTER_TYPE_NO,



    ENCOUNTER_TYPE_NAME,



    PERSON_ID,



    FULL_NAME,



    PROCEDURE_TIME,



    EXEC_DEPT_ID,



    EXEC_DEPT_NO,



    EXEC_DEPT_NAME,



    PROCEDURE_TYPE_ID,



    PROCEDURE_TYPE_NO,



    PROCEDURE_TYPE_NAME,



    GIE_RPT_FLAG,



    EXAM_COUNT_FLAG,



    ENDO_CENTER_DEPT_FLAG,



    TECH_GRADE_NO,



    TECH_GRADE_NAME,



    GIE_L3_FLAG,



    GIE_L4_FLAG,



    ERCP_PROC_FLAG,



    ERCP_DEEP_CANNUL_FLAG,



    ESD_PROC_FLAG,



    ESD_R0_FLAG,



    EUSFNA_PROC_FLAG,



    FNA_PATH_POS_FLAG,



    BILE_DUCT_STONE_FLAG,



    BILE_DUCT_STONE_CLEAR_FLAG,



    PANCREATIC_CA_FLAG,



    EARLY_DIGEST_CA_FLAG,



    SEV_COMPLIC_FLAG,



    CURRENT_STATUS,



    HOSPITAL_AREA_ID,



    HOSPITAL_AREA_NO,



    HOSP_SCOPE_SOID,



    HOSPITAL_SOID,



    SYS_SOID,



    IS_DEL,



    CREATED_AT,



    MODIFIED_AT,



CAST('EXAM_DIAG_TREAT' AS VARCHAR ) AS SYS_DATA_SOURCE,



 '1' AS  IS_SYNC,



 NOW() AS  LOCAL_CREATED_AT,



 NOW() AS  LOCAL_MODIFIED_AT,



 CAST(MODIFIED_AT AS VARCHAR) AS  SOURCE_TABLE_CREATED_AT,



 CAST(NOW() AS VARCHAR)  AS  LOCAL_TABLE_CREATED_AT



FROM TMP.TEMP_medtech_ris_qc_treat_gie;



