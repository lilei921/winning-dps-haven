-- 内镜检查技术等级字典（MEDTECH_DICT_ENDO_LEVEL）


-- 数据来源：ods_win60.EXAM_SPECIAL_ITEM


-- 目标表结构依据 PL_60422_V24_20240102-消化内镜质量标签.docx TABLE 7





-- 1. 删除临时表


DROP TABLE IF EXISTS tmp.temp_dict_endo_level;





-- 2. 创建临时表（与MEDTECH_DICT_ENDO_LEVEL结构一致）


CREATE TABLE tmp.temp_dict_endo_level (


    ENDO_LEVEL_ID       VARCHAR(64)  NOT NULL, -- 内镜技术等级标识


    ENDO_LEVEL_NO       VARCHAR(64)  NULL,     -- 内镜技术等级编码


    ENDO_LEVEL_NAME     VARCHAR(128) NULL,     -- 内镜技术等级名称


    ENDO_GRADE_NO       VARCHAR(64)  NOT NULL, -- 技术类别编码(1:检查类,2:治疗类)


    CURRENT_STATUS      VARCHAR(64)  NOT NULL, -- 当前记录状态(1:启用,2:停用)


    HOSP_SCOPE_SOID     VARCHAR(64)  NOT NULL, -- 医疗机构SOID


    HOSPITAL_SOID       VARCHAR(64)  NOT NULL, -- 医院SOID


    SYS_SOID            VARCHAR(64)  NOT NULL, -- 系统SOID


    IS_DEL              SMALLINT     NOT NULL, -- 逻辑删除


    CREATED_AT          TIMESTAMP    NOT NULL, -- 创建日期时间


    MODIFIED_AT         TIMESTAMP    NULL      -- 最后修改日期时间


);





-- 3. 数据插入临时表


-- ENDO_GRADE_NO根据SPECIAL_ITEM_NAME关键词判断检查类(1)/治疗类(2)


INSERT INTO tmp.temp_dict_endo_level (


    ENDO_LEVEL_ID,


    ENDO_LEVEL_NO,


    ENDO_LEVEL_NAME,


    ENDO_GRADE_NO,


    CURRENT_STATUS,


    HOSP_SCOPE_SOID,


    HOSPITAL_SOID,


    SYS_SOID,


    IS_DEL,


    CREATED_AT,


    MODIFIED_AT


)


SELECT DISTINCT case 


	when SPECIAL_ITEM_CLASS_NAME like '%一%' then '1'


	when SPECIAL_ITEM_CLASS_NAME like '%二%' then '2'


	when SPECIAL_ITEM_CLASS_NAME like '%三%' then '3'


	when SPECIAL_ITEM_CLASS_NAME like '%四%' then '4' else '9'  end     AS ENDO_LEVEL_ID,


    case 


	when SPECIAL_ITEM_CLASS_NAME like '%一%' then '1'


	when SPECIAL_ITEM_CLASS_NAME like '%二%' then '2'


	when SPECIAL_ITEM_CLASS_NAME like '%三%' then '3'


	when SPECIAL_ITEM_CLASS_NAME like '%四%' then '4' else '9' end AS ENDO_LEVEL_NO,


    case 


	when SPECIAL_ITEM_CLASS_NAME like '%一%' then 'GIE_L1'


	when SPECIAL_ITEM_CLASS_NAME like '%二%' then 'GIE_L2'


	when SPECIAL_ITEM_CLASS_NAME like '%三%' then 'GIE_L3'


	when SPECIAL_ITEM_CLASS_NAME like '%四%' then 'GIE_L4'  else '其它' end  AS ENDO_LEVEL_NAME,


    '2'                          AS ENDO_GRADE_NO,


    CAST('1' AS VARCHAR(20))     AS CURRENT_STATUS,


    COALESCE( cast(basedata_organization1.id as varchar) ,cast(s.hospital_soid as varchar) ) AS HOSP_SCOPE_SOID, 


    COALESCE( cast(basedata_organization2.id as varchar) ,cast(s.hospital_soid as varchar) ) AS HOSPITAL_SOID, 


    CAST('WIN60' AS VARCHAR(20)) AS SYS_SOID,


    CAST(s.IS_DEL AS INT2)       AS IS_DEL,


    CURRENT_TIMESTAMP   AS CREATED_AT,


    CURRENT_TIMESTAMP  AS MODIFIED_AT


FROM


    ods_win60.EXAM_SPECIAL_ITEM s


LEFT JOIN public.basedata_organization basedata_organization1 on basedata_organization1.code = cast(s.hospital_soid as varchar) 


LEFT JOIN public.basedata_organization basedata_organization2 on basedata_organization2.code = cast(s.hospital_soid as varchar)


WHERE s.SPECIAL_ITEM_CLASS_NAME LIKE '%诊疗技术%'


  AND s.SYSTEM_SOURCE_NO = 'EIS'


  AND s.IS_DEL = 0;





-- 4. 删除目标表中的旧数据


DELETE FROM public.MEDTECH_DICT_ENDO_LEVEL


WHERE exists(select 1 from tmp.temp_dict_endo_level where MEDTECH_DICT_ENDO_LEVEL.ENDO_LEVEL_ID = temp_dict_endo_level.ENDO_LEVEL_ID and  


MEDTECH_DICT_ENDO_LEVEL.HOSPITAL_SOID = temp_dict_endo_level.HOSPITAL_SOID);





-- 5. 写入目标表


INSERT INTO public.MEDTECH_DICT_ENDO_LEVEL (


    ENDO_LEVEL_ID,


    ENDO_LEVEL_NO,


    ENDO_LEVEL_NAME,


    ENDO_GRADE_NO,


    CURRENT_STATUS,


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


    ENDO_LEVEL_ID,


    ENDO_LEVEL_NO,


    ENDO_LEVEL_NAME,


    ENDO_GRADE_NO,


    CURRENT_STATUS,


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


FROM tmp.temp_dict_endo_level;





-- 6. 删除临时表


DROP TABLE IF EXISTS tmp.temp_dict_endo_level;


