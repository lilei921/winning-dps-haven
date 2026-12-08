-- 操作类型字典（MEDTECH_DICT_OPER_TYPE）


-- 数据来源：ods_win60.EXAM_SPECIAL_ITEM





-- 1. 删除临时表


DROP TABLE IF EXISTS tmp.temp_dict_oper_type;





-- 2. 创建临时表（与MEDTECH_DICT_OPER_TYPE结构一致，增加SPECIAL_ITEM_CLASS_NAME）


CREATE TABLE tmp.temp_dict_oper_type (


    OPER_TYPE_ID        VARCHAR(64)  NOT NULL, -- 操作类型标识


    OPER_TYPE_NO        VARCHAR(64)  NULL,     -- 操作类型编码


    OPER_TYPE_NAME      VARCHAR(128) NULL,     -- 操作类型名称


    OPER_LEVEL_NO       VARCHAR(64)  NULL,     -- 操作技术等级编码（01:一级,02:二级,03:三级,04:四级）


    OPER_LEVEL_NAME     VARCHAR(128) NULL,     -- 操作技术等级名称


    CURRENT_STATUS      VARCHAR(64)  NOT NULL, -- 当前记录状态（1:启用,2:停用）


    HOSP_SCOPE_SOID     VARCHAR(64)  NOT NULL, -- 医疗机构SOID


    HOSPITAL_SOID       VARCHAR(64)  NOT NULL, -- 医院SOID


    SYS_SOID            VARCHAR(64)  NOT NULL, -- 系统SOID


    IS_DEL              SMALLINT     NOT NULL, -- 逻辑删除


    CREATED_AT          TIMESTAMP    NOT NULL, -- 创建日期时间


    MODIFIED_AT         TIMESTAMP    NULL,     -- 最后修改日期时间


    SPECIAL_ITEM_CLASS_NAME VARCHAR(64) NOT NULL


);





-- 3. 插入数据到临时表


INSERT INTO tmp.temp_dict_oper_type (


    OPER_TYPE_ID,


    OPER_TYPE_NO,


    OPER_TYPE_NAME,


    OPER_LEVEL_NO,


    OPER_LEVEL_NAME,


    CURRENT_STATUS,


    HOSP_SCOPE_SOID,


    HOSPITAL_SOID,


    SYS_SOID,


    IS_DEL,


    CREATED_AT,


    MODIFIED_AT,


    SPECIAL_ITEM_CLASS_NAME


)


SELECT DISTINCT


    s.EXAM_SPECIAL_ITEM_ID           AS OPER_TYPE_ID,


    s.SPECIAL_ITEM_NO                AS OPER_TYPE_NO,


    s.SPECIAL_ITEM_NAME              AS OPER_TYPE_NAME,


    case 


	when SPECIAL_ITEM_CLASS_NAME like '%一%' then '1'


    when SPECIAL_ITEM_CLASS_NAME like '%二%' then '2'


    when SPECIAL_ITEM_CLASS_NAME like '%三%' then '3'


    when SPECIAL_ITEM_CLASS_NAME like '%四%' then '4'


    else NULL  end                   AS OPER_LEVEL_NO,


    case 


	when SPECIAL_ITEM_CLASS_NAME like '%一%' then '1'


    when SPECIAL_ITEM_CLASS_NAME like '%二%' then '2'


    when SPECIAL_ITEM_CLASS_NAME like '%三%' then '3'


    when SPECIAL_ITEM_CLASS_NAME like '%四%' then '4'


    else NULL  end                             AS OPER_LEVEL_NAME,


    CAST('1' AS VARCHAR(20))         AS CURRENT_STATUS,


    COALESCE( cast(basedata_organization1.id as varchar) ,cast(s.hospital_soid as varchar) ) AS HOSP_SCOPE_SOID, 


    COALESCE( cast(basedata_organization2.id as varchar) ,cast(s.hospital_soid as varchar) ) AS HOSPITAL_SOID, 


    CAST('WIN60' AS VARCHAR(20))     AS SYS_SOID,


    CAST(s.IS_DEL AS INT2)           AS IS_DEL,


    CURRENT_TIMESTAMP                AS CREATED_AT,


    CURRENT_TIMESTAMP                AS MODIFIED_AT,


    s.SPECIAL_ITEM_CLASS_NAME


FROM


    ods_win60.EXAM_SPECIAL_ITEM s


LEFT JOIN public.basedata_organization basedata_organization1 on basedata_organization1.code = cast(s.hospital_soid as varchar) 


LEFT JOIN public.basedata_organization basedata_organization2 on basedata_organization2.code = cast(s.hospital_soid as varchar)


WHERE s.SPECIAL_ITEM_CLASS_NAME LIKE '%诊疗技术%'


  AND s.SYSTEM_SOURCE_NO = 'EIS'


  AND s.IS_DEL = 0;





-- 4. 删除目标表中的旧数据


DELETE FROM public.MEDTECH_DICT_OPER_TYPE


WHERE exists(select 1 from tmp.temp_dict_oper_type where MEDTECH_DICT_OPER_TYPE.OPER_TYPE_ID = temp_dict_oper_type.OPER_TYPE_ID and  


MEDTECH_DICT_OPER_TYPE.HOSPITAL_SOID = temp_dict_oper_type.HOSPITAL_SOID);





-- 5. 写入目标表


INSERT INTO public.MEDTECH_DICT_OPER_TYPE (


    OPER_TYPE_ID,


    OPER_TYPE_NO,


    OPER_TYPE_NAME,


    OPER_LEVEL_NO,


    OPER_LEVEL_NAME,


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


    OPER_TYPE_ID,


    OPER_TYPE_NO,


    OPER_TYPE_NAME,


    OPER_LEVEL_NO,


    OPER_LEVEL_NAME,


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


FROM tmp.temp_dict_oper_type;





-- 6. 删除临时表


DROP TABLE IF EXISTS tmp.temp_dict_oper_type;


