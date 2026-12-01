-- TARGET_TABLE: YK_YPJXK
-- 映射率：80.0%（已匹配 12/15，未匹配 3）
-- 主源表：WINDBA.VALUE_SET；参照2604-winex的dict_medicine_dosage_form抽取
-- 值集：97830=药物剂型代码；98360=启用；仅取未逻辑删除值
-- 表关联：无；参考任务跨数据源组织展开节点不复制到本Oracle单源脚本
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 值集所属医院SOID；全局值10需核对机构展开口径; 置信度:中
    s."VALUE_ID" AS ypjxkey, -- 剂型值标识；WXP值集当前ID最多9位; 置信度:高
    s."VALUE_NO" AS id, -- 剂型值编码；保留前导零; 置信度:高
    s."VALUE_DESC" AS name, -- 剂型值含义; 置信度:高
    s."PINYIN" AS py, -- 剂型拼音码; 置信度:高
    s."WUBI" AS wb, -- 剂型五笔码; 置信度:高
    NULL AS color, -- VALUE_SET无可靠同义字段或转换规则; 置信度:未匹配
    1 AS bz, -- 参考抽取仅保留启用值并写当前状态1；目标标志口径需复核; 置信度:中
    s."DESCRIPTION" AS memo, -- 值集描述近似剂型备注；目标长度128需核对; 置信度:中
    NULL AS fzbz, -- VALUE_SET无可靠同义字段或转换规则; 置信度:未匹配
    NULL AS zxcbz, -- VALUE_SET无可靠同义字段或转换规则; 置信度:未匹配
    1 AS iscurrent, -- 仅取未逻辑删除记录，历史维当前状态为1; 置信度:高
    COALESCE(s."MODIFIED_AT", s."CREATED_AT") AS gxrq, -- 修改时间回退创建时间; 置信度:高
    'WIN60' AS sys_id, -- 参考抽取及现有作业使用的系统标识; 置信度:高
    s."VALUE_ID" AS lsnid -- 剂型值标识作为来源流水号; 置信度:高
FROM WINDBA."VALUE_SET" s
WHERE s."CODE_SYSTEM_ID" = 97830
  AND s."IS_DEL" = 0
  AND s."VALUE_STATUS" = 98360
