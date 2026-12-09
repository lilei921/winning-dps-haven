-- TARGET_TABLE: YY_ZGBMK
-- 映射率：16/77 = 20.8%
-- 主表 WINDBA.EMPLOYEE_INFO；一行一员工主键
-- PERSON 仅在同医院、同员工恰好一条有效记录时补充身份证和手机，避免员工行倍增
-- WXP 值集 ID 转外部代码仅覆盖已核实项；其余枚举和权限不猜测
-- 工作簿包含 code（职工编码），但当前 DF 目标物理表无 code 列，本次不改目标结构
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 职工所属医院 SOID; 置信度:高
    NULL AS yskey, -- 目标 numeric(12) 的医生键口径未明确，不直接截取 19 位员工标识; 置信度:未匹配
    TO_CHAR(s."EMPLOYEE_ID") AS id, -- 员工主键；目标工作簿标注为职工 ID; 置信度:高
    CASE WHEN LENGTH(s."EMPLOYEE_NAME") <= 64 THEN s."EMPLOYEE_NAME" END AS name, -- 员工姓名，超长置空; 置信度:高
    s."PINYIN" AS py, -- 员工姓名拼音码; 置信度:高
    s."WUBI" AS wb, -- 员工姓名五笔码; 置信度:高
    CASE s."GENDER_CODE" WHEN 50601 THEN '0' WHEN 50602 THEN '1' WHEN 50603 THEN '2' WHEN 50604 THEN '9' END AS sex, -- 按 WXP 生理性别值集 ID 转换成代码; 置信度:高
    TO_CHAR(s."BIRTH_DATE", 'YYYYMMDD') AS birth, -- 出生日期按目标八字符格式; 置信度:高
    CASE s."MARITAL_STATUS_CODE" WHEN 50605 THEN 10 WHEN 50606 THEN 20 WHEN 50607 THEN 21 WHEN 50608 THEN 22 WHEN 50609 THEN 23 WHEN 50610 THEN 30 WHEN 101247 THEN 40 WHEN 101248 THEN 90 END AS hyzk, -- 按 WXP 国标婚姻状况值集 ID 转换; 置信度:中
    CASE WHEN LENGTH(p."IDCARD_NO") <= 50 THEN p."IDCARD_NO" END AS sfzh, -- 仅在同院区唯一有效 PERSON 关联时取身份证号; 置信度:中
    NULL AS ks_id, -- 员工可能关联多个科室，缺少主科室选择规则; 置信度:未匹配
    NULL AS ks_mc, -- 员工可能关联多个科室，缺少主科室选择规则; 置信度:未匹配
    NULL AS bq_id, -- 员工主表没有唯一病区编码; 置信度:未匹配
    NULL AS bq_mc, -- 员工主表没有唯一病区名称; 置信度:未匹配
    CASE s."EMPLOYMENT_TYPE_CODE" WHEN 152436 THEN 1 WHEN 253530 THEN 101 WHEN 253531 THEN 102 WHEN 253532 THEN 103 WHEN 253533 THEN 105 WHEN 253534 THEN 10501 WHEN 253535 THEN 2 WHEN 253536 THEN 3 WHEN 253537 THEN 99 WHEN 253545 THEN 104 WHEN 263894 THEN 98 WHEN 399582173 THEN 97 WHEN 399582244 THEN 10503 WHEN 399695524 THEN 4 WHEN 399695525 THEN 5 WHEN 399767227 THEN 201 WHEN 399786181 THEN 10504 WHEN 399915232 THEN 6 END AS zglb, -- 按 WXP 职工类型值集 ID 转换; 置信度:中
    CASE s."EXPERTISE_CODE" WHEN 101738 THEN '230' WHEN 101739 THEN '231' WHEN 101740 THEN '232' WHEN 101741 THEN '233' WHEN 101742 THEN '234' WHEN 101743 THEN '235' WHEN 101744 THEN '240' WHEN 101745 THEN '241' WHEN 101746 THEN '242' WHEN 101747 THEN '243' WHEN 101748 THEN '244' WHEN 101749 THEN '245' WHEN 101750 THEN '250' WHEN 101751 THEN '251' WHEN 101752 THEN '252' WHEN 101753 THEN '253' WHEN 101754 THEN '254' WHEN 101755 THEN '255' WHEN 101756 THEN '260' WHEN 101757 THEN '261' WHEN 101758 THEN '262' WHEN 101759 THEN '263' WHEN 101760 THEN '264' WHEN 101761 THEN '265' END AS zc_id, -- 仅映射已核实的卫生技术职务外部编码; 置信度:中
    CASE s."EXPERTISE_CODE" WHEN 101738 THEN '卫生技术人员（医师）' WHEN 101739 THEN '主任医师' WHEN 101740 THEN '副主任医师' WHEN 101741 THEN '主治医师' WHEN 101742 THEN '医师' WHEN 101743 THEN '医士' WHEN 101744 THEN '卫生技术人员（药剂）' WHEN 101745 THEN '主任药师' WHEN 101746 THEN '副主任药师' WHEN 101747 THEN '主管药师' WHEN 101748 THEN '药师' WHEN 101749 THEN '药士' WHEN 101750 THEN '卫生技术人员（护理）' WHEN 101751 THEN '主任护师' WHEN 101752 THEN '副主任护师' WHEN 101753 THEN '主管护师' WHEN 101754 THEN '护师' WHEN 101755 THEN '护士' WHEN 101756 THEN '卫生技术人员（技师）' WHEN 101757 THEN '主任技师' WHEN 101758 THEN '副主任技师' WHEN 101759 THEN '主管技师' WHEN 101760 THEN '技师' WHEN 101761 THEN '技士' END AS zc_mc, -- 仅映射已核实的卫生技术职务名称; 置信度:中
    NULL AS cfbz, -- 处方权限不在员工主表，不能由职工类别推断; 置信度:未匹配
    NULL AS mzcfbz, -- 麻醉处方权限不在员工主表; 置信度:未匹配
    NULL AS ghf, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ghf1, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zlf, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS xhs, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jlzt, -- 员工在职状态与旧表记录状态的枚举口径不同; 置信度:未匹配
    CASE WHEN LENGTH(s."PRESCRIPTION_CHAPTER") <= 32 THEN s."PRESCRIPTION_CHAPTER" END AS cfzh, -- 处方章号，超长置空; 置信度:高
    NULL AS memo, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS wzzxbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS amxhs, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS pmxhs, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cfxgbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS dzcflrbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zmxhs, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ysjb, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ghf_jz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zlf_jz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jzghf, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jzzlf, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    CASE WHEN LENGTH(p."PHONE_NO") <= 32 THEN p."PHONE_NO" END AS ydhm, -- 仅在同院区唯一有效 PERSON 关联时取手机号; 置信度:中
    NULL AS ismsg, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sszc_id, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sszc_mc, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS xzks_id, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ipaddress, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS dzyzimage, -- 源签名是 URL，目标是二进制，不能直接写入; 置信度:未匹配
    NULL AS sfxh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS cwyyywcfq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS czry, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS fzhxqz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS isdbrqx, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS iszkhs, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ksscfq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS kzlywcfq, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lsgbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS mxpbbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS mz_tfbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS photo, -- 源照片是 URL，目标是二进制，不能直接写入; 置信度:未匹配
    NULL AS sfyy, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sjdpbbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS sqxtypbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ssfl, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS ssyzqx, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS txbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yxj, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zgkh, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zjlx, -- 人员证件类型值集与目标 smallint 枚举未核实; 置信度:未匹配
    NULL AS zkxtypbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zxksdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zxysdm, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zyzz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zzghbz, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS iscurrent, -- 历史渐变维度状态不能由员工在职状态代替; 置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 员工信息最后修改时间; 置信度:高
    'WIN60' AS sys_id, -- 约定的系统标志; 置信度:高
    NULL AS lsnid, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS mzkjsqx, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jzkjsqx, -- 来源无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zykjsqx -- 来源无可靠字段或业务转换规则; 置信度:未匹配
FROM WINDBA."EMPLOYEE_INFO" s
LEFT JOIN (
    SELECT "EMPLOYEE_ID", "HOSPITAL_SOID",
           MAX("IDCARD_NO") AS "IDCARD_NO", MAX("PHONE_NO") AS "PHONE_NO"
    FROM WINDBA."PERSON"
    WHERE "EMPLOYEE_ID" IS NOT NULL AND "IS_DEL" = 0
    GROUP BY "EMPLOYEE_ID", "HOSPITAL_SOID"
    HAVING COUNT(*) = 1
) p ON p."EMPLOYEE_ID" = s."EMPLOYEE_ID"
   AND p."HOSPITAL_SOID" = s."HOSPITAL_SOID"
