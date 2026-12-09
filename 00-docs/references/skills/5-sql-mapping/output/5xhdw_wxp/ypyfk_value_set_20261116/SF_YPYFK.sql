-- TARGET_TABLE: SF_YPYFK
-- 映射率：11/16 = 68.8%
-- 主表WINDBA.VALUE_SET；参考2604-winex的dict_medicine_outp_route抽取
-- WXP术语：97829=给药途径代码；参考住院与门诊任务均未设置其它途径范围条件
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 值集所属医院SOID；机构代码口径待核; 置信度:中
    s."VALUE_ID" AS ypyfkey, -- 给药途径值标识；WXP值集97829最大ID为399840708; 置信度:中
    s."VALUE_NO" AS id, -- 给药途径值编码；保留前导零; 置信度:高
    s."VALUE_DESC" AS name, -- 给药途径值含义; 置信度:高
    s."PINYIN" AS py, -- 值集拼音码; 置信度:高
    s."WUBI" AS wb, -- 值集五笔码; 置信度:高
    NULL AS zbz, -- 参考住院给药途径未定义组标志; 置信度:未匹配
    NULL AS lb, -- 参考任务给药途径类别未映射，不能用值集ID代替小整数类别; 置信度:未匹配
    NULL AS jlzt, -- VALUE_STATUS与目标记录状态的编码规则未核实; 置信度:未匹配
    s."DESCRIPTION" AS memo, -- 值集描述，目标备注口径待核; 置信度:中
    NULL AS dyyplb, -- 参考门诊给药途径未定义对应药品类别; 置信度:未匹配
    NULL AS jlkzbz, -- 参考门诊给药途径未定义记录控制标志; 置信度:未匹配
    1 AS iscurrent, -- 参考任务current_status固定为1; 置信度:中
    COALESCE(s."MODIFIED_AT", s."CREATED_AT") AS gxrq, -- 值集修改时间回退创建时间; 置信度:高
    'WIN60' AS sys_id, -- 参考任务固定系统标识; 置信度:高
    s."VALUE_ID" AS lsnid -- 值标识作为来源流水号；当前WXP值集最大9位; 置信度:中
FROM WINDBA."VALUE_SET" s
WHERE s."CODE_SYSTEM_ID" = 97829
