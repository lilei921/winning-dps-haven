-- TARGET_TABLE: czryk
-- 映射率：8/31 = 25.8%
-- 主源表：WINDBA.EMPLOYEE_INFO；参照当前YY_ZGBMK抽取口径
-- 一行一员工；无已核实的科室、病区或权限关联规则
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 沿用YY_ZGBMK：员工所属医院SOID; 置信度:高
    TO_CHAR(s."EMPLOYEE_ID") AS id, -- 沿用YY_ZGBMK：员工主键; 置信度:高
    s."EMPLOYEE_NAME" AS name, -- 沿用YY_ZGBMK：员工姓名; 置信度:高
    s."PINYIN" AS py, -- 沿用YY_ZGBMK：姓名拼音码; 置信度:高
    s."WUBI" AS wb, -- 沿用YY_ZGBMK：姓名五笔码; 置信度:高
    s."EMPLOYEE_NO" AS zgbm, -- 员工编码；YY_ZGBMK工作簿code未在当前DF物理表中; 置信度:高
    NULL AS passwd, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS gwdm, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS gzbz, -- 员工状态与旧系统工作标志的枚举口径未核实; 置信度:未匹配
    NULL AS jrsj, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS bdsj, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS menu, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS wldz, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS szry, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS isdl, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ks_id, -- YY_ZGBMK未确定员工主科室选择规则，不能任取所属组织; 置信度:未匹配
    NULL AS ks_mc, -- YY_ZGBMK未确定员工主科室选择规则，不能任取所属组织; 置信度:未匹配
    NULL AS bq_id, -- 员工主表无唯一病区编码; 置信度:未匹配
    NULL AS bq_mc, -- 员工主表无唯一病区名称; 置信度:未匹配
    NULL AS memo, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zyyzshqx, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jypasswd, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS memo2, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS pwdxgrq, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sdbz, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zxtdm, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zxtqx, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS iscurrent, -- 历史维当前状态不能由员工在职状态推断; 置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 沿用YY_ZGBMK：员工主表最后修改时间; 置信度:高
    'WIN60' AS sys_id, -- 沿用YY_ZGBMK：固定系统标识; 置信度:高
    NULL AS lsnid -- 员工主键精度可能超过目标bigint，未核实实际取值范围; 置信度:未匹配
FROM WINDBA."EMPLOYEE_INFO" s
