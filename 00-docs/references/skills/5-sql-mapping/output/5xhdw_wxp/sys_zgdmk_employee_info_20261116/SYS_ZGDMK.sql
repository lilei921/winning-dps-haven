-- TARGET_TABLE: SYS_ZGDMK
-- 映射率：14/39 = 35.9%
-- 主表WINDBA.EMPLOYEE_INFO；参照卫宁集团YY_ZGBMK当前抽取
-- PERSON仅在同医院、同员工恰好一条有效记录时补充身份证和手机，避免行倍增
-- 性别、职工类别、卫生技术职务仅转换参考任务已核实的值集项
SELECT
    TO_CHAR(s."HOSPITAL_SOID") AS yljgdm, -- 沿用YY_ZGBMK员工所属医院SOID; 置信度:高
    TO_CHAR(s."EMPLOYEE_ID") AS id, -- 沿用YY_ZGBMK员工主键；目标varchar(12)需验证实际值长; 置信度:中
    s."EMPLOYEE_NAME" AS name, -- 沿用YY_ZGBMK员工姓名; 置信度:高
    s."PINYIN" AS py, -- 沿用YY_ZGBMK姓名拼音码; 置信度:高
    s."WUBI" AS wb, -- 沿用YY_ZGBMK姓名五笔码; 置信度:高
    TO_CHAR(s."BIRTH_DATE", 'YYYYMMDD') AS birth, -- 沿用YY_ZGBMK出生日期格式; 置信度:高
    p."IDCARD_NO" AS sfzh, -- 同医院唯一有效PERSON的身份证号；目标varchar(20)需验长; 置信度:中
    CASE s."GENDER_CODE" WHEN 50601 THEN 0 WHEN 50602 THEN 1 WHEN 50603 THEN 2 WHEN 50604 THEN 9 END AS sex, -- 沿用YY_ZGBMK性别值集映射，改为目标整数类型; 置信度:高
    NULL AS ksdm, -- YY_ZGBMK未确定员工主科室选择规则; 置信度:未匹配
    NULL AS ks_mc, -- YY_ZGBMK未确定员工主科室选择规则; 置信度:未匹配
    NULL AS bqdm, -- 员工主表无唯一病区; 置信度:未匹配
    NULL AS bq_mc, -- 员工主表无唯一病区; 置信度:未匹配
    NULL AS xzks_id, -- 行政科室归属关系未核实; 置信度:未匹配
    NULL AS xzks_mc, -- 行政科室归属关系未核实; 置信度:未匹配
    CASE s."EMPLOYMENT_TYPE_CODE" WHEN 152436 THEN 1 WHEN 253530 THEN 101 WHEN 253531 THEN 102 WHEN 253532 THEN 103 WHEN 253533 THEN 105 WHEN 253534 THEN 10501 WHEN 253535 THEN 2 WHEN 253536 THEN 3 WHEN 253537 THEN 99 WHEN 253545 THEN 104 WHEN 263894 THEN 98 WHEN 399582173 THEN 97 WHEN 399582244 THEN 10503 WHEN 399695524 THEN 4 WHEN 399695525 THEN 5 WHEN 399767227 THEN 201 WHEN 399786181 THEN 10504 WHEN 399915232 THEN 6 END AS zglb, -- 沿用YY_ZGBMK已核实的职工类别值集; 置信度:中
    NULL AS isdl, -- 员工状态不能直接推断登录标志; 置信度:未匹配
    NULL AS lxdz, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lxdh, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS yzbm, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lxsj, -- 无可靠字段或业务转换规则; 置信度:未匹配
    CASE s."EXPERTISE_CODE" WHEN 101738 THEN '230' WHEN 101739 THEN '231' WHEN 101740 THEN '232' WHEN 101741 THEN '233' WHEN 101742 THEN '234' WHEN 101743 THEN '235' WHEN 101744 THEN '240' WHEN 101745 THEN '241' WHEN 101746 THEN '242' WHEN 101747 THEN '243' WHEN 101748 THEN '244' WHEN 101749 THEN '245' WHEN 101750 THEN '250' WHEN 101751 THEN '251' WHEN 101752 THEN '252' WHEN 101753 THEN '253' WHEN 101754 THEN '254' WHEN 101755 THEN '255' WHEN 101756 THEN '260' WHEN 101757 THEN '261' WHEN 101758 THEN '262' WHEN 101759 THEN '263' WHEN 101760 THEN '264' WHEN 101761 THEN '265' END AS zcdm, -- 沿用YY_ZGBMK已核实的卫生技术职务代码; 置信度:中
    CASE s."EXPERTISE_CODE" WHEN 101738 THEN '卫生技术人员（医师）' WHEN 101739 THEN '主任医师' WHEN 101740 THEN '副主任医师' WHEN 101741 THEN '主治医师' WHEN 101742 THEN '医师' WHEN 101743 THEN '医士' WHEN 101744 THEN '卫生技术人员（药剂）' WHEN 101745 THEN '主任药师' WHEN 101746 THEN '副主任药师' WHEN 101747 THEN '主管药师' WHEN 101748 THEN '药师' WHEN 101749 THEN '药士' WHEN 101750 THEN '卫生技术人员（护理）' WHEN 101751 THEN '主任护师' WHEN 101752 THEN '副主任护师' WHEN 101753 THEN '主管护师' WHEN 101754 THEN '护师' WHEN 101755 THEN '护士' WHEN 101756 THEN '卫生技术人员（技师）' WHEN 101757 THEN '主任技师' WHEN 101758 THEN '副主任技师' WHEN 101759 THEN '主管技师' WHEN 101760 THEN '技师' WHEN 101761 THEN '技士' END AS zcmc, -- 沿用YY_ZGBMK已核实的卫生技术职务名称; 置信度:中
    NULL AS email, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS role_id, -- 员工与系统角色不是一对一关系; 置信度:未匹配
    NULL AS password, -- 不可从员工字典推断或生成口令; 置信度:未匹配
    NULL AS regist_time, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS jlzt, -- 员工在职状态与旧表记录状态枚举未核实; 置信度:未匹配
    p."PHONE_NO" AS phone, -- 同医院唯一有效PERSON的手机号；目标varchar(16)需验长; 置信度:中
    NULL AS memo, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS czry, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS mmksrq, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS mmjsrq, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS issd, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS lsyhbz, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS zyzz, -- 无可靠字段或业务转换规则; 置信度:未匹配
    NULL AS iscurrent, -- 历史维当前状态不能直接由员工在职状态推断; 置信度:未匹配
    s."MODIFIED_AT" AS gxrq, -- 沿用YY_ZGBMK员工主表修改时间; 置信度:高
    'WIN60' AS sys_id, -- 沿用YY_ZGBMK固定系统标识; 置信度:高
    NULL AS lsnid -- 员工主键numeric(19)与目标bigint值域需核实; 置信度:未匹配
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
