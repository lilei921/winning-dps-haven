-- TARGET_TABLE: ZY_BQDMK
-- 映射率：14/23 = 60.9%
-- 主表WINDBA.ORGANIZATION；参考2604-winex的dict_ward抽取
-- 病区筛选：护理业务单元256003及其未删除的子类；EXISTS避免一组织多类型导致重复
-- 医院关联：仅唯一有效的组织关系152637补充医院组织编码和名称
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 病区所属医院SOID；医疗机构代码口径待核; 置信度:中
    s."ORG_ID" AS bqkey, -- 参考病区主键ORG_ID；目标numeric(12)需核实值域; 置信度:中
    s."ORG_NO" AS id, -- 参考病区编码ORG_NO; 置信度:高
    s."ORG_NAME" AS name, -- 参考病区名称ORG_NAME; 置信度:高
    s."PINYIN" AS py, -- 组织拼音码; 置信度:高
    s."WUBI" AS wb, -- 组织五笔码; 置信度:高
    h."ORG_NO" AS yydm, -- 唯一有效医院关联的组织编码；院区/医院口径待核; 置信度:中
    h."ORG_NAME" AS yymc, -- 唯一有效医院关联的组织名称；院区/医院口径待核; 置信度:中
    NULL AS cws, -- 参考抽取未提供病区床位数; 置信度:未匹配
    NULL AS lb, -- 护理业务单元子类与目标病区类别smallint的码制未核实; 置信度:未匹配
    CASE WHEN s."ORG_STATUS" = 98360 THEN 1 ELSE 0 END AS jlzt, -- 组织状态启用转1、其他转0；目标枚举待核; 置信度:中
    NULL AS memo, -- 来源ORG_DESC为NCLOB，目标varchar(128)，不做无规则截断; 置信度:未匹配
    NULL AS yydm2, -- 无可靠字段或业务规则; 置信度:未匹配
    NULL AS sy_sdbz, -- 无可靠字段或业务规则; 置信度:未匹配
    NULL AS sy_netaddr, -- 无可靠字段或业务规则; 置信度:未匹配
    s."SEQ_NO" AS orderno, -- 组织排序序号；目标smallint需核实值域; 置信度:中
    NULL AS jcbz, -- 无可靠字段或业务规则; 置信度:未匹配
    NULL AS tsbqbz, -- 无可靠字段或业务规则; 置信度:未匹配
    NULL AS yzzxczyh, -- 无可靠字段或业务规则; 置信度:未匹配
    CASE WHEN s."IS_DEL" = 0 THEN 1 ELSE 0 END AS iscurrent, -- 沿用组织字典的逻辑删除转当前状态规则; 置信度:中
    COALESCE(s."MODIFIED_AT", s."CREATED_AT") AS gxrq, -- 修改时间回退创建时间; 置信度:高
    'WIN60' AS sys_id, -- 参考任务固定系统标识; 置信度:高
    s."ORG_ID" AS lsnid -- 组织主键作为来源流水号; 置信度:高
FROM WINDBA."ORGANIZATION" s
LEFT JOIN (
    SELECT c."SOURCE_ORG_ID", c."HOSPITAL_SOID",
           MIN(c."TARGET_ORG_ID") AS "TARGET_ORG_ID"
    FROM WINDBA."ORGANIZATION_CORRELATION" c
    WHERE c."TARGET_ORG_TYPE_CODE" = 152637 AND c."IS_DEL" = 0
    GROUP BY c."SOURCE_ORG_ID", c."HOSPITAL_SOID"
    HAVING COUNT(DISTINCT c."TARGET_ORG_ID") = 1
) hc ON hc."SOURCE_ORG_ID" = s."ORG_ID"
    AND hc."HOSPITAL_SOID" = s."HOSPITAL_SOID"
LEFT JOIN WINDBA."ORGANIZATION" h ON h."ORG_ID" = hc."TARGET_ORG_ID"
    AND h."ORG_TYPE_CODE" = 152637 AND h."IS_DEL" = 0
WHERE EXISTS (
    SELECT 1 FROM WINDBA."BUSINESS_UNIT_X_BU_TYPE" b
    WHERE b."ORG_ID" = s."ORG_ID"
      AND b."HOSPITAL_SOID" = s."HOSPITAL_SOID"
      AND b."IS_DEL" = s."IS_DEL"
      AND (b."BU_TYPE_CODE" = 256003 OR EXISTS (
          SELECT 1 FROM WINDBA."VALUE_SET" v
          WHERE v."VALUE_ID" = b."BU_TYPE_CODE"
            AND v."CODE_SYSTEM_ID" = 97889
            AND v."PARENT_VALUE_ID" = 256003 AND v."IS_DEL" = 0
      ))
)
