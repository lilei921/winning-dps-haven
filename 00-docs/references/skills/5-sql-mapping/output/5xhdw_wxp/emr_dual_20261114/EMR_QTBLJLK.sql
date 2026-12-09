-- TARGET_TABLE: EMR_QTBLJLK
-- 门诊与住院分别按当前病历记录取数，UNION ALL 保留两路完整 NCLOB 正文
-- 旧目标表的短数字键无法容纳部分 WiNEX 19 位 ID，超范围置空，不截断
SELECT
    CASE WHEN LENGTH(TO_CHAR(s."HOSPITAL_SOID")) <= 32 THEN TO_CHAR(s."HOSPITAL_SOID") END AS yljgdm, -- 医院 SOID; 置信度:高
    CASE WHEN s."EMR_SET_ID" BETWEEN 0 AND 999999999999 THEN s."EMR_SET_ID" END AS qtbljlxh, -- 电子病历主键；超出目标 numeric(12) 则置空，不截断; 置信度:中
    CASE WHEN s."ENCOUNTER_ID" BETWEEN 0 AND 2147483647 THEN s."ENCOUNTER_ID" END AS syxh, -- 就诊 ID 对应首页序号；超出目标 int 则置空; 置信度:中
    NULL AS bldm, -- 来源只有病历模板 ID/文档类型概念 ID，没有已核实的目标病历代码口径; 置信度:未匹配
    CASE WHEN LENGTH(COALESCE(s."EMR_SET_TITLE", TO_CHAR(t."MRT_NAME"))) <= 64 THEN COALESCE(s."EMR_SET_TITLE", TO_CHAR(t."MRT_NAME")) END AS blmc, -- 病历标题，缺失时取模板名称；超长置空; 置信度:中
    CASE WHEN LENGTH(t."MRT_DESC") <= 256 THEN t."MRT_DESC" END AS blms, -- 病历模板描述; 置信度:中
    s."RECORD_JSON_TEXT" AS blnr, -- 电子病历 JSON 正文，保留原文; 置信度:高
    CASE WHEN LENGTH(TO_CHAR(c."EMR_CLASS_CODE")) <= 12 THEN TO_CHAR(c."EMR_CLASS_CODE") END AS mxfldm, -- 病历分类代码；超长置空; 置信度:中
    CASE WHEN LENGTH(e_create."EMPLOYEE_NO") <= 6 THEN e_create."EMPLOYEE_NO" END AS cjys, -- 创建医生职工编码；超长置空; 置信度:中
    CASE WHEN LENGTH(e_review."EMPLOYEE_NO") <= 6 THEN e_review."EMPLOYEE_NO" END AS shys, -- 审核医生职工编码；超长置空; 置信度:中
    s."CREATED_AT" AS cjsj, -- 病历创建时间; 置信度:高
    s."REVIEWED_AT" AS shsj, -- 病历审核时间; 置信度:高
    CASE WHEN s."IS_DEL" = 0 THEN 1 WHEN s."IS_DEL" = 1 THEN 0 END AS yxjl, -- 未逻辑删除视为有效；其他状态置空; 置信度:中
    CASE WHEN s."SUBMITTED_AT" IS NOT NULL THEN 1 ELSE 0 END AS tjzt, -- 按是否已有签署提交时间推断提交状态; 置信度:低
    CASE WHEN s."PRINTED_COUNT" > 0 THEN 1 WHEN s."PRINTED_COUNT" = 0 THEN 0 END AS dyzt, -- 按病历打印次数推断打印状态; 置信度:低
    CASE WHEN s."ES_ID" IS NOT NULL OR s."DOCTOR_ES_EXT_ID" IS NOT NULL THEN 1 ELSE 0 END AS dzqmbz, -- 按电子签名标识推断签名标志; 置信度:低
    NULL AS containerid, -- 病历文件夹可能一病历多条，缺少唯一文件夹选择规则; 置信度:未匹配
    s."SERVED_AT" AS fssj, -- 病历服务发生时间; 置信度:中
    CASE WHEN s."MAJOR_VERSION" BETWEEN 0 AND 2147483647 THEN s."MAJOR_VERSION" END AS instanceversion, -- 取病历主版本号；次版本及修订号未纳入; 置信度:低
    NULL AS dczt, -- 没有导出状态字段或规则; 置信度:未匹配
    NULL AS dcczsj, -- 没有导出操作时间字段; 置信度:未匹配
    CASE WHEN LENGTH(COALESCE(s."EMR_SET_TITLE", TO_CHAR(t."MRT_NAME"))) <= 64 THEN COALESCE(s."EMR_SET_TITLE", TO_CHAR(t."MRT_NAME")) END AS blxsmc, -- 病历显示标题；超长置空; 置信度:中
    CASE WHEN LENGTH(e_submit."EMPLOYEE_NO") <= 6 THEN e_submit."EMPLOYEE_NO" END AS tjys, -- 提交医生职工编码；超长置空; 置信度:中
    s."SUBMITTED_AT" AS tjsj, -- 病历签署提交时间; 置信度:高
    NULL AS yshysdm, -- 没有预审核医生编码来源; 置信度:未匹配
    NULL AS yshysxm, -- 没有预审核医生姓名来源; 置信度:未匹配
    NULL AS sfhlhtmb, -- 没有互联互通模板标志来源; 置信度:未匹配
    NULL AS isnew, -- 没有旧目标表 isNew 标志口径; 置信度:未匹配
    TO_CHAR(s."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 主表修改时间格式化为字符串; 置信度:高
    s."CREATED_AT" AS timetempstr, -- 沿用现有任务约定：主表创建时间；目标 varbinary 转换需运行验证; 置信度:中
    s."CREATED_AT" AS createtime, -- 主表创建时间; 置信度:高
    s."MODIFIED_AT" AS gxrq, -- 主表修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    s."EMR_SET_ID" AS lsnid, -- 电子病历主键保留于 bigint 血缘字段; 置信度:中
    CASE WHEN s."IS_DEL" IN (0, 1) THEN TO_CHAR(s."IS_DEL") END AS isdelete, -- 源逻辑删除标志; 置信度:中
    NULL AS timetempstr_cdc, -- 没有 CDC 时间戳二进制字段; 置信度:未匹配
    NULL AS gxrq_cis -- 没有独立 CIS 更新时间来源; 置信度:未匹配
FROM WINDBA."EMR_SET" s
LEFT JOIN WINDBA."MEDICAL_RECORD_TEMPLATE" t
  ON t."MRT_ID" = s."MRT_ID" AND t."HOSPITAL_SOID" = s."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMR_CLASS" c
  ON c."EMR_CLASS_ID" = s."EMR_CLASS_ID" AND c."HOSPITAL_SOID" = s."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMPLOYEE_INFO" e_create
  ON e_create."EMPLOYEE_ID" = s."CREATED_BY" AND e_create."HOSPITAL_SOID" = s."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMPLOYEE_INFO" e_submit
  ON e_submit."EMPLOYEE_ID" = s."SUBMITTED_BY" AND e_submit."HOSPITAL_SOID" = s."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMPLOYEE_INFO" e_review
  ON e_review."EMPLOYEE_ID" = s."REVIEWED_BY" AND e_review."HOSPITAL_SOID" = s."HOSPITAL_SOID"
UNION ALL
SELECT
    CASE WHEN LENGTH(TO_CHAR(i."HOSPITAL_SOID")) <= 32 THEN TO_CHAR(i."HOSPITAL_SOID") END AS yljgdm, -- 住院病历医院 SOID; 置信度:高
    CASE WHEN i."INP_EMR_SET_ID" BETWEEN 0 AND 999999999999 THEN i."INP_EMR_SET_ID" END AS qtbljlxh, -- 住院病历主键；超出目标 numeric(12) 置空; 置信度:中
    CASE WHEN i."ENCOUNTER_ID" BETWEEN 0 AND 2147483647 THEN i."ENCOUNTER_ID" END AS syxh, -- 就诊 ID；超出目标 int 置空; 置信度:中
    CASE WHEN LENGTH(t."EMR_MRT_NO") <= 64 THEN t."EMR_MRT_NO" END AS bldm, -- 住院病历模板编码; 置信度:中
    CASE WHEN LENGTH(COALESCE(TO_CHAR(i."INP_EMR_SET_TITLE"), TO_CHAR(t."EMR_MRT_NAME"))) <= 64 THEN COALESCE(TO_CHAR(i."INP_EMR_SET_TITLE"), TO_CHAR(t."EMR_MRT_NAME")) END AS blmc, -- 住院病历标题/模板名; 置信度:中
    CASE WHEN LENGTH(t."EMR_MRT_DESC") <= 256 THEN t."EMR_MRT_DESC" END AS blms, -- 住院病历模板描述; 置信度:中
    ic."INP_EMR_CONTENT_PLAIN_TEXT" AS blnr, -- 当前历史记录的住院病历完整纯文本; 置信度:中
    CASE WHEN LENGTH(TO_CHAR(c."EMR_CLASS_CODE")) <= 12 THEN TO_CHAR(c."EMR_CLASS_CODE") END AS mxfldm, -- 住院病历分类代码; 置信度:中
    CASE WHEN LENGTH(e_create."EMPLOYEE_NO") <= 6 THEN e_create."EMPLOYEE_NO" END AS cjys, -- 创建医生职工编码; 置信度:中
    CASE WHEN LENGTH(e_review."EMPLOYEE_NO") <= 6 THEN e_review."EMPLOYEE_NO" END AS shys, -- 阅改医生职工编码; 置信度:中
    COALESCE(i."INP_EMR_SET_CREATED_AT", i."CREATED_AT") AS cjsj, -- 住院病历创建时间; 置信度:高
    i."CHECKED_AT" AS shsj, -- 住院病历阅改时间; 置信度:中
    CASE WHEN i."IS_DEL" = 0 THEN 1 WHEN i."IS_DEL" = 1 THEN 0 END AS yxjl, -- 未删除为有效; 置信度:中
    CASE WHEN i."EMR_SET_SUBMIT_AT" IS NOT NULL THEN 1 ELSE 0 END AS tjzt, -- 根据提交时间推断提交状态; 置信度:低
    CASE WHEN i."PRINTED_COUNT" > 0 THEN 1 WHEN i."PRINTED_COUNT" = 0 THEN 0 END AS dyzt, -- 根据打印次数推断打印状态; 置信度:低
    CASE WHEN i."CA_ALL_SUCCESS_FLAG" IN (0, 1) THEN i."CA_ALL_SUCCESS_FLAG" END AS dzqmbz, -- CA 签名成功标志；不代表全部签名状态; 置信度:低
    NULL AS containerid, -- 病历文件夹可能一病历多条，缺少唯一文件夹选择规则; 置信度:未匹配
    i."INP_EMR_SET_CREATED_AT" AS fssj, -- 住院病历创建发生时间; 置信度:低
    NULL AS instanceversion, -- 无可靠来源或转换规则; 置信度:未匹配
    NULL AS dczt, -- 没有导出状态字段或规则; 置信度:未匹配
    NULL AS dcczsj, -- 没有导出操作时间字段; 置信度:未匹配
    CASE WHEN LENGTH(COALESCE(TO_CHAR(i."INP_EMR_SET_LIST_TITLE"), TO_CHAR(i."INP_EMR_SET_TITLE"))) <= 64 THEN COALESCE(TO_CHAR(i."INP_EMR_SET_LIST_TITLE"), TO_CHAR(i."INP_EMR_SET_TITLE")) END AS blxsmc, -- 住院病历列表显示标题; 置信度:中
    CASE WHEN LENGTH(e_submit."EMPLOYEE_NO") <= 6 THEN e_submit."EMPLOYEE_NO" END AS tjys, -- 提交医生职工编码; 置信度:中
    i."EMR_SET_SUBMIT_AT" AS tjsj, -- 住院病历提交时间; 置信度:高
    NULL AS yshysdm, -- 没有预审核医生编码来源; 置信度:未匹配
    NULL AS yshysxm, -- 没有预审核医生姓名来源; 置信度:未匹配
    NULL AS sfhlhtmb, -- 没有互联互通模板标志来源; 置信度:未匹配
    NULL AS isnew, -- 没有旧目标表 isNew 标志口径; 置信度:未匹配
    TO_CHAR(i."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 住院主表修改时间字符串; 置信度:高
    i."CREATED_AT" AS timetempstr, -- 沿用创建时间；目标 varbinary 需运行验证; 置信度:中
    i."CREATED_AT" AS createtime, -- 住院主表创建时间; 置信度:高
    i."MODIFIED_AT" AS gxrq, -- 住院主表修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标识; 置信度:高
    i."INP_EMR_SET_ID" AS lsnid, -- 住院病历主键保留于 bigint 血缘字段; 置信度:中
    CASE WHEN i."IS_DEL" IN (0, 1) THEN TO_CHAR(i."IS_DEL") END AS isdelete, -- 住院主表逻辑删除标志; 置信度:中
    NULL AS timetempstr_cdc, -- 没有 CDC 时间戳二进制字段; 置信度:未匹配
    NULL AS gxrq_cis -- 没有独立 CIS 更新时间来源; 置信度:未匹配
FROM WINDBA."INPATIENT_EMR_SET" i
LEFT JOIN WINDBA."EMR_TEMPLATE" t
  ON t."EMR_MRT_ID" = i."INP_MRT_ID" AND t."HOSPITAL_SOID" = i."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMR_CLASS" c
  ON c."EMR_CLASS_ID" = i."INP_EMR_CLASS_ID" AND c."HOSPITAL_SOID" = i."HOSPITAL_SOID"
LEFT JOIN (
    SELECT x.*, ROW_NUMBER() OVER (
        PARTITION BY x."INP_EMR_SET_ID", x."INP_EMR_RECORD_ID"
        ORDER BY x."MODIFIED_AT" DESC, x."INP_EMR_CONTENT_ID" DESC
    ) AS rn
    FROM WINDBA."INPATIENT_EMR_CONTENT" x
    WHERE x."IS_DEL" = 0
) ic ON ic."INP_EMR_SET_ID" = i."INP_EMR_SET_ID"
    AND ic."INP_EMR_RECORD_ID" = i."INP_EMR_RECORD_ID"
    AND ic."HOSPITAL_SOID" = i."HOSPITAL_SOID" AND ic.rn = 1
LEFT JOIN WINDBA."EMPLOYEE_INFO" e_create
  ON e_create."EMPLOYEE_ID" = i."CREATED_BY" AND e_create."HOSPITAL_SOID" = i."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMPLOYEE_INFO" e_submit
  ON e_submit."EMPLOYEE_ID" = i."EMR_SET_SUBMIT_BY" AND e_submit."HOSPITAL_SOID" = i."HOSPITAL_SOID"
LEFT JOIN WINDBA."EMPLOYEE_INFO" e_review
  ON e_review."EMPLOYEE_ID" = i."CHECKED_BY" AND e_review."HOSPITAL_SOID" = i."HOSPITAL_SOID"
