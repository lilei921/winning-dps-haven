-- VW_SF_YS_MZBLZDK 门诊病历诊断；一行一条患者主辅诊断
-- 映射率：13/27 = 48.1%
-- 主表：WINDBA.DIAGNOSIS_PRINCIPAL；按主表主键保持诊断粒度
-- 关联：DIAGNOSIS_ENCOUNTER_ID -> ENCOUNTER_ID -> OUTPATIENT_ENCOUNTER
-- 保留主表逻辑删除行用于下游同步；未确认的枚举/字段不猜测赋值
SELECT
    TO_CHAR(d."HOSPITAL_SOID") AS yljgdm, -- 诊断记录医院标识; 置信度:高
    e."ENC_REG_SEQ_NO" AS ghxh, -- 患者诊断关联的门诊就诊登记流水号; 置信度:高
    CASE WHEN LENGTH(d."DIAGNOSIS_NO") <= 64 THEN d."DIAGNOSIS_NO" END AS zddm, -- 诊断编码；超长时置空待核对; 置信度:中
    CASE WHEN LENGTH(d."DIAGNOSIS_DESC") <= 256 THEN d."DIAGNOSIS_DESC" END AS zdmc, -- 诊断描述；超长时置空待核对; 置信度:中
    NULL AS zdlx, -- 来源诊断类型是代码体系 ID，目标 smallint 值域未确认; 置信度:未匹配
    CASE WHEN d."SEQ_NO" BETWEEN 0 AND 9999 THEN TO_CHAR(d."SEQ_NO") END AS zdsx, -- 诊断排序序号；只写入目标 char(4) 范围; 置信度:中
    NULL AS memo, -- 无可靠来源字段或业务转换规则; 置信度:未匹配
    NULL AS ysdm, -- 来源有诊断医师 ID，但没有已验证的医师编码关联; 置信度:未匹配
    NULL AS cfzbz, -- 无可靠来源字段或业务转换规则; 置信度:未匹配
    CASE WHEN d."DIAGNOSIS_PRI_SEC_CODE" = 98202 THEN 1 END AS zdlb, -- WXP 字典 98202=门诊诊断，外部编码 1；其他枚举待确认; 置信度:中
    d."ONSET_DATE" AS fbrq, -- 诊断发病日期; 置信度:高
    d."CREATED_AT" AS lrrq, -- 诊断录入时间; 置信度:高
    NULL AS bsdmjh, -- 无可靠来源字段或业务转换规则; 置信度:未匹配
    NULL AS bldybz, -- 无可靠来源字段或业务转换规则; 置信度:未匹配
    NULL AS cfxh, -- 诊断记录不含处方序号，不用就诊号冒充; 置信度:未匹配
    NULL AS dcbz, -- 无可靠来源字段或业务转换规则; 置信度:未匹配
    NULL AS dpybz, -- 无可靠来源字段或业务转换规则; 置信度:未匹配
    NULL AS zhmc, -- 无可靠来源字段或业务转换规则; 置信度:未匹配
    NULL AS isnew, -- 来源初诊标志为代码体系 ID，目标 bit 值域未确认; 置信度:未匹配
    TO_CHAR(d."MODIFIED_AT", 'YYYY-MM-DD HH24:MI:SS') AS gxrqtimestr, -- 主表更新时间字符串; 置信度:高
    NULL AS timetempstr, -- 目标为 varbinary(8)，不能写入来源时间戳; 置信度:未匹配
    d."CREATED_AT" AS createtime, -- 主表创建时间; 置信度:高
    d."MODIFIED_AT" AS gxrq, -- 主表更新时间; 置信度:高
    'WIN60' AS sys_id, -- 约定系统标志; 置信度:高
    NULL AS lsnid, -- 目标复制流水号无可靠来源; 置信度:未匹配
    TO_CHAR(d."IS_DEL") AS isdelete, -- 主表逻辑删除状态; 置信度:高
    NULL AS timetempstr_cdc -- 目标为 varbinary(10)，无来源 CDC 二进制值; 置信度:未匹配
FROM WINDBA."DIAGNOSIS_PRINCIPAL" d
JOIN WINDBA."DIAGNOSIS_ENCOUNTER" de
  ON de."DIAGNOSIS_ENCOUNTER_ID" = d."DIAGNOSIS_ENCOUNTER_ID"
 AND de."HOSPITAL_SOID" = d."HOSPITAL_SOID"
JOIN WINDBA."OUTPATIENT_ENCOUNTER" e
  ON e."ENCOUNTER_ID" = de."ENCOUNTER_ID"
 AND e."HOSPITAL_SOID" = de."HOSPITAL_SOID"
