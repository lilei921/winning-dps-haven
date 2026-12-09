-- TARGET_TABLE: YY_KSBMK
-- 映射率：26.9%（已匹配 18/67，未匹配 49）
-- 主源表：WINDBA.ORGANIZATION；只取科室相关组织类型，保留逻辑删除记录用于iscurrent
-- 表关联：PARENT_ORG_ID -> ORGANIZATION.ORG_ID（上级科室）；ORG_ID -> BUSINESS_UNIT.ORG_ID（一对一业务单元类型）
-- 表关联：BUSINESS_UNIT.BU_TYPE_CODE -> VALUE_SET.VALUE_ID（编码体系97889）
-- 组织类型值ID：152638行政科室、152639核算科室、152640病案科室、152641医保科室、230267业务单元
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 医院SOID对应机构编码; 置信度:高
    s."ORG_ID" AS kskey, -- 组织主键对应科室键；目标numeric(12)需验证值域; 置信度:中
    s."ORG_NO" AS id, -- 组织编码对应科室编码；目标varchar(32)需验证长度; 置信度:高
    s."ORG_NAME" AS name, -- 组织名称对应科室名称；目标varchar(128)需验证长度; 置信度:高
    s."PINYIN" AS py, -- 组织拼音码；目标varchar(64)需验证长度; 置信度:高
    s."WUBI" AS wb, -- 组织五笔码；目标varchar(64)需验证长度; 置信度:高
    NULL AS yydm, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    p."ORG_NO" AS yjks_id, -- 上级组织编码近似一级科室编码；需核对层级口径; 置信度:中
    p."ORG_NAME" AS yjks_mc, -- 上级组织名称近似一级科室名称；需核对层级口径; 置信度:中
    NULL AS ybks_id, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ybks_mc, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    s."ORG_NO" AS ejks_id, -- 当前组织编码近似二级科室编码；需核对层级口径; 置信度:中
    s."ORG_NAME" AS ejks_mc, -- 当前组织名称近似二级科室名称；需核对层级口径; 置信度:中
    CASE WHEN b."BU_TYPE_CODE" IS NOT NULL THEN TO_NUMBER(v."VALUE_NO") WHEN s."ORG_TYPE_CODE" = 152638 THEN 3 WHEN s."ORG_TYPE_CODE" = 152639 THEN 4 WHEN s."ORG_TYPE_CODE" = 152640 THEN 5 WHEN s."ORG_TYPE_CODE" = 152641 THEN 6 END AS kslb, -- 业务单元类型值编码或组织类型值编码转科室类别；需核对目标码制; 置信度:中
    NULL AS ksbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ghf_pt, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ghf_jz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ghf_ts, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zlf_pt, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zlf_jz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS xhs, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zryss, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zyyss, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zzyss, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS hss, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS cws, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS yjbj, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS yjty, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    CASE WHEN s."ORG_STATUS" = 98360 THEN 1 ELSE 0 END AS jlzt, -- 组织状态启用/其他转记录状态；需核对目标枚举; 置信度:中
    s."ORG_DESC" AS memo, -- 组织介绍近似科室备注；源NCLOB需验证驱动转换; 置信度:低
    NULL AS zyblbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ip, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS hdcws, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS hdjcs, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ekbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS qrksbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS cfxe, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zkbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS tjks_id, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS tjks_mc, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS plfs, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ghbrlx, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS isqfkz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS yydm2, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zlf_ts, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS dyhsksdm, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS mjzbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS sfxh, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS syqkbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS czry, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS fzhxqz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS gysbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ksdlwz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS kssyaljk, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS mxpbbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    s."SEQ_NO" AS orderno, -- 组织排序序号; 置信度:高
    NULL AS sfyy, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS sjdpbbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS yfbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS ys_ip, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS yxj, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zbbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    NULL AS zzghbz, -- ORGANIZATION无可靠同义字段或转换口径; 置信度:未匹配
    CASE WHEN s."IS_DEL" = 0 THEN 1 ELSE 0 END AS iscurrent, -- 逻辑删除标志转历史维状态; 置信度:高
    COALESCE(s."MODIFIED_AT", s."CREATED_AT") AS gxrq, -- 修改时间回退创建时间; 置信度:高
    'WIN60' AS sys_id, -- 现有作业约定的系统标识; 置信度:高
    s."ORG_ID" AS lsnid -- 组织主键作为来源流水号; 置信度:高
FROM WINDBA."ORGANIZATION" s
LEFT JOIN WINDBA."ORGANIZATION" p ON p."ORG_ID" = s."PARENT_ORG_ID"
    AND p."HOSPITAL_SOID" = s."HOSPITAL_SOID" AND p."IS_DEL" = 0
LEFT JOIN WINDBA."BUSINESS_UNIT" b ON b."ORG_ID" = s."ORG_ID"
    AND b."HOSPITAL_SOID" = s."HOSPITAL_SOID" AND b."IS_DEL" = 0
LEFT JOIN WINDBA."VALUE_SET" v ON v."VALUE_ID" = b."BU_TYPE_CODE"
    AND v."CODE_SYSTEM_ID" = 97889 AND v."IS_DEL" = 0
WHERE s."ORG_TYPE_CODE" IN (152638, 152639, 152640, 152641, 230267)
