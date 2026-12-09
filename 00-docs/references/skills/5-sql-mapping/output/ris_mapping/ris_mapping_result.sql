-- RIS5.3 到 HDW 检查域字段映射 SQL（纯 SELECT 映射脚本）
-- 来源结构：3、RIS5.3常用表结构.docx
-- 目标结构：HDW表结构说明-检查.xlsx
-- 规则：不生成插入语句；每段 SELECT 头部包含映射率、主源表、候选源表和表关联。

-- MEDTECH_RIS_REPORT（检查医技报告）
-- 映射率：54.8%（已匹配 63/115，未匹配 52；高 10，中 29，低 76）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_ID AS MEDTECH_RPT_ID, -- 检查ID；置信度:高
    s.F_STU_NO AS MEDTECH_RPT_NO, -- 检查号；置信度:高
    s.F_STU_PLACE AS MEDTECH_RPT_TITLE, -- 检查项目；置信度:高
    s.F_MACHINE_NAME_LIST AS MEDTECH_RPT_TITLE_INFO, -- 设备名称列表；置信度:中
    s.F_STU_SPARE1 AS MEDTECH_RPT_DESC, -- 保留列兜底；置信度:低；需确认实际含义
    'RIS' AS MEDTECH_RPT_TYPE_ID, -- 默认值/常量；置信度:中；检查报告类别
    'RIS' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；检查报告类别
    '检查报告' AS MEDTECH_RPT_TYPE_NAME, -- 默认值/常量；置信度:中；检查报告类别
    log.F_LOG_TIME AS REPORT_AT, -- 日志时间兜底；置信度:低；源常用表未见明确报告时间
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_CODE, -- 检查/就诊类型ID；置信度:中
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    type_word.F_WORD_NAME AS ENCOUNTER_TYPE_NAME, -- 类型字典名称；置信度:中
    s.F_VST_ID AS ENC_REG_SEQ_NO, -- 就诊ID作登记流水号兜底；置信度:中
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源常用表未见证件类型/新生儿序号字段
    p.F_PAT_NO AS MRN, -- 病人编号；置信度:低；与 T_R_STUDY 关联键需复核
    p.F_PAT_NAME AS FULL_NAME, -- 患者姓名；置信度:低；与 T_R_STUDY 关联键需复核
    p.F_SEX_ID AS GENDER_CODE, -- 性别ID；置信度:低；与 T_R_STUDY 关联键需复核
    p.F_SEX_ID AS GENDER_NO, -- 性别ID；置信度:低；与 T_R_STUDY 关联键需复核
    sex_word.F_WORD_NAME AS GENDER_NAME, -- 性别字典名称；置信度:低；与 T_R_STUDY 关联键需复核
    s.F_AGE AS AGE, -- 年龄；置信度:高
    NULL AS IDCARD_TYPE_CODE, -- 未匹配；置信度:低；源常用表未见证件类型/新生儿序号字段
    NULL AS IDCARD_TYPE_NO, -- 未匹配；置信度:低；源常用表未见证件类型/新生儿序号字段
    NULL AS IDCARD_TYPE_NAME, -- 未匹配；置信度:低；源常用表未见证件类型/新生儿序号字段
    p.F_PAT_ID_CARD AS IDCARD_NO, -- 身份证号；置信度:低；与 T_R_STUDY 关联键需复核
    prac.F_DEPT_ID AS DEPT_ID, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS DEPT_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS DEPT_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS WARD_ID, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS WARD_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS WARD_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS BED_ID, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS BED_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    NULL AS DX_NAME, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    NULL AS CLINICAL_SUMMARY, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    s.F_STU_PLACE AS EXAM_PURPOSE, -- 检查项目；置信度:高
    NULL AS PATHOLOGY_TYPE_DESC, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    NULL AS SPECI_NO, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    NULL AS SPECI_NAME, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    NULL AS SPECI_TEXT, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    phys.F_USER_ID AS REQ_DOCTOR_BY, -- 申请/临床医生；置信度:中
    phys.F_USER_NAME AS REQ_DOCTOR_BY_NO, -- 申请/临床医生；置信度:中
    phys.F_USER_TITLE AS REQ_DOCTOR_BY_NAME, -- 申请/临床医生；置信度:中
    (s.F_STU_DATE || ' ' || s.F_STU_TIME) AS REQ_AT, -- 登记日期+时间；置信度:高
    prac.F_DEPT_ID AS EXEC_DEPT_ID, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS EXEC_DEPT_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS EXEC_DEPT_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_USER_ID AS INSPECTION_OPERATOR_ID, -- 执行/检查医生；置信度:中
    prac.F_USER_NAME AS INSPECTION_BY_NO, -- 执行/检查医生；置信度:中
    prac.F_USER_TITLE AS INSPECTION_BY_NAME, -- 执行/检查医生；置信度:中
    NULL AS INSPECTION_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    prac.F_USER_ID AS CHECK_OPERATOR_ID, -- 审核/报告医生兜底；置信度:中
    prac.F_USER_NAME AS CHECK_BY_NO, -- 审核/报告医生兜底；置信度:中
    prac.F_USER_TITLE AS CHECK_BY_NAME, -- 审核/报告医生兜底；置信度:中
    NULL AS CHECK_OPERATOR_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    prac.F_USER_ID AS EVALUATION_OPERATOR_ID, -- 审核/报告医生兜底；置信度:中
    prac.F_USER_NAME AS EVALUATION_BY_NO, -- 审核/报告医生兜底；置信度:中
    prac.F_USER_TITLE AS EVALUATION_BY_NAME, -- 审核/报告医生兜底；置信度:中
    log.F_LOG_TIME AS EVALUATION_AT, -- 日志时间兜底；置信度:低
    NULL AS EVALUATION_CONTENT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS INFECTIOUS_DISEASE_RPT_INFO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS INFECTIOUS_DISEASE_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CRITICAL_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CRITICAL_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CV_REPORT_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CV_REPORT_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CV_REPORT_ES, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    s.F_STATUS_ID AS MEDTECH_RPT_STATUS, -- 状态ID；置信度:高
    s.F_STATUS_ID AS MEDTECH_RPT_STATUS_NO, -- 状态ID；置信度:高
    status_word.F_WORD_NAME AS MEDTECH_RPT_STATUS_NAME, -- 状态字典名称；置信度:中
    NULL AS MEDTECH_RPT_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    s.F_STU_SPARE1 AS MEMO, -- 保留列兜底；置信度:低
    NULL AS CA_INFO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS CA_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS MEDTECH_RPT_RECEIVE_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_RPT_LIST, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    s.F_STU_UID AS IMAGE_FTP_ADDRESS, -- 检查UID兜底；置信度:低；需PACS图像路径补充
    NULL AS CLI_ORDER_REQUISITION_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    s.F_VST_ID AS CLIN_REQ_NO, -- 就诊ID作申请号兜底；置信度:中
    s.F_STU_NO AS CLIN_ORDER_NO, -- 检查号作医嘱号兜底；置信度:中
    s.F_STU_SER_NO AS CLIN_ORDER_ITEM_NO, -- 检查序号；置信度:中
    NULL AS CLI_ORDER_REQ_BY_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CLI_ORDER_REQ_BY_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CLI_ORDER_REQ_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS PUBLIC_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    prac.F_USER_ID AS PUBLISHER_BY, -- 审核/报告医生兜底；置信度:中
    prac.F_USER_NAME AS PUBLISHER_BY_NO, -- 审核/报告医生兜底；置信度:中
    prac.F_USER_TITLE AS PUBLISHER_BY_NAME, -- 审核/报告医生兜底；置信度:中
    log.F_LOG_TIME AS APPROVE_AT, -- 日志时间兜底；置信度:低
    NULL AS URGENT_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS SIGN_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS QC_PASS_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS QC_RESULT_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS RADS_CHECK_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS IMAGE_ART_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS PL_MRI_RPT_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS PI_RADS_RISK_ASSESS_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS MG_RPT_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS BI_RADS_RISK_ASSESS_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CE_CT_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CE_CT_CME_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS DEVICE_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS DEVICE_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS PRINTED_COUNT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS POSTIVE_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS TUMOR_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CHARGE_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS HOSPITAL_AREA_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;

-- MEDTECH_RIS_REPORT_RESULT（检查医技报告结果）
-- 映射率：34.4%（已匹配 11/32，未匹配 21；高 4，中 6，低 22）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_ID AS MEDTECH_RPT_RESULT_ID, -- 源未见独立结果表，用检查ID兜底；置信度:中
    s.F_STU_SER_NO AS MEDTECH_RPT_RESULT_NO, -- 检查序号；置信度:中
    s.F_STU_ID AS MEDTECH_RPT_ID, -- 检查ID；置信度:高
    s.F_STU_NO AS MEDTECH_RPT_NO, -- 检查号；置信度:高
    'RIS' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；检查报告类别
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    NULL AS EXAM_POSITION, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS EXAM_POSITION_QTY, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS EXAM_PROPERTY_DESC, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_FINDINGS, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS EXAM_RESULT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS EXAM_RESULT_UNIT_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_RESULT_UNIT_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_RESULT_UNIT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS EXCEPTION_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_IMG_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_IMG_LIST, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS EXAM_ITEM_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_ITEM_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_TYPE_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_TYPE_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS COMPLETED_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INFECTIOUS_DISEASE_RPT_INFO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS INFECTIOUS_DISEASE_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;

-- MEDTECH_RIS_REPORT_EXT（检查报告扩展信息）
-- 映射率：52.4%（已匹配 11/21，未匹配 10；高 4，中 6，低 11）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_ID AS MEDTECH_RPT_EXT_ID, -- 报告扩展ID兜底；置信度:中
    s.F_STU_SER_NO_EX AS MEDTECH_RPT_EXT_NO, -- 扩展序号；置信度:中
    s.F_STU_ID AS MEDTECH_RPT_ID, -- 检查ID；置信度:高
    s.F_STU_NO AS MEDTECH_RPT_NO, -- 检查号；置信度:高
    'RIS' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；检查报告类别
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    NULL AS EXAM_EXTENSION_TYPE_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_EXTENSION_TYPE_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_EXTENSION_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_EXTENSION_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_EXTENSION_DESC, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_EXTENSION_OBJ_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_EXTENSION_OBJ, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS SEQ_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;

-- MEDTECH_RIS_REPORT_INDEX（检查报告指标信息）
-- 映射率：45.8%（已匹配 11/24，未匹配 13；高 4，中 6，低 14）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_ID AS MEDTECH_RPT_INDEX_ID, -- 指标ID兜底；置信度:中
    s.F_STU_SER_NO AS MEDTECH_RPT_INDEX_NO, -- 检查序号；置信度:中
    s.F_STU_ID AS MEDTECH_RPT_ID, -- 检查ID；置信度:高
    s.F_STU_NO AS MEDTECH_RPT_NO, -- 检查号；置信度:高
    'RIS' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；检查报告类别
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    NULL AS CLASS_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CLASS_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INDEX_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INDEX_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INDEX_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INDEX_RESULT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS INDEX_RESULT_UNIT_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS INDEX_RESULT_UNIT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS INDEX_REF_VALUE1, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS INDEX_REF_VALUE2, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS SEQ_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;

-- MEDTECH_RIS_REPORT_PICTURE（检查报告医学图片）
-- 映射率：37.9%（已匹配 11/29，未匹配 18；高 4，中 6，低 19）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_UID AS MEDTECH_RPT_PICTURE_ID, -- 图像/检查UID兜底；置信度:中
    s.F_STU_UID AS MEDTECH_RPT_PICTURE_NO, -- 图像/检查UID兜底；置信度:中
    s.F_STU_ID AS MEDTECH_RPT_ID, -- 检查ID；置信度:高
    s.F_STU_NO AS MEDTECH_RPT_NO, -- 检查号；置信度:高
    'RIS' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；检查报告类别
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    NULL AS PIC_CLASS_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS PIC_CLASS_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS PPS_STUDYUID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS STUDY_DESCRIPTION, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS IMAGE_STUDY_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS PPS_SERIESUID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS SERIES_DESCRIPTION, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS FORMAT_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS FORMAT_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS ATTACH_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS ATTACH_TITLE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS ATTACH_DESC, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS DIGITAL_IMAGE_URL, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS SIMULATED_IMAGE_URL, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS CURRENT_STATUS, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS SEQ_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;

-- MEDTECH_RIS_APPT（医技检查预约）
-- 映射率：40.8%（已匹配 20/49，未匹配 29；高 3，中 10，低 36）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_ID AS MEDTECH_RIS_APPT_ID, -- 预约ID用检查ID兜底；置信度:中
    s.F_STU_NO AS MEDTECH_RIS_APPT_NO, -- 检查号；置信度:高
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_CODE, -- 检查/就诊类型ID；置信度:中
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    type_word.F_WORD_NAME AS ENCOUNTER_TYPE_NAME, -- 类型字典名称；置信度:中
    s.F_VST_ID AS ENC_REG_SEQ_NO, -- 就诊ID作登记流水号兜底；置信度:中
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    NULL AS PERSON_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS BIZ_ROLE_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    s.F_VST_ID AS CLIN_REQ_NO, -- 就诊ID作申请号兜底；置信度:中
    NULL AS CLI_ORDER_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    s.F_STU_NO AS CLIN_ORDER_NO, -- 检查号作医嘱号兜底；置信度:中
    s.F_STU_SER_NO AS CLIN_ORDER_ITEM_NO, -- 检查序号；置信度:中
    NULL AS APPT_EXAM_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS APPT_TIME_PERIOD, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS APPT_DEVICE_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS APPT_DEVICE_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS APPT_RESOURCE_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS APPT_RESOURCE_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS SELF_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    prac.F_DEPT_ID AS REQ_DEPT_CODE, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS REQ_DEPT_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS REQ_DEPT_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    NULL AS REQ_AREA_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_AREA_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_AREA_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    prac.F_DEPT_ID AS EXEC_DEPT_ID, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS EXEC_DEPT_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS EXEC_DEPT_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    NULL AS APPT_SEQ_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_ITEM_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_ITEM_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_ITEM_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CS_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CS_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CS_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_TYPE_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_TYPE_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS EXAM_TYPE_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS APPT_DATE_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS APPT_BY, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS APPT_BY_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS APPT_BY_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;

-- MEDTECH_RIS_REQ（医技检查申请单）
-- 映射率：50.0%（已匹配 26/52，未匹配 26；高 6，中 10，低 36）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_ID AS MEDTECH_RIS_REQ_ID, -- 申请单ID用检查ID兜底；置信度:高
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_CODE, -- 检查/就诊类型ID；置信度:中
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    type_word.F_WORD_NAME AS ENCOUNTER_TYPE_NAME, -- 类型字典名称；置信度:中
    s.F_VST_ID AS ENC_REG_SEQ_NO, -- 就诊ID作登记流水号兜底；置信度:中
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    p.F_PAT_NAME AS FULL_NAME, -- 患者姓名；置信度:低；与 T_R_STUDY 关联键需复核
    p.F_PAT_NO AS MRN, -- 病人编号；置信度:低；与 T_R_STUDY 关联键需复核
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源常用表未见证件类型/新生儿序号字段
    s.F_VST_ID AS HIS_REQ_NO, -- 就诊ID作HIS申请号兜底；置信度:中
    s.F_STU_NO AS MEDTECH_RIS_REQ_NO, -- 检查号；置信度:高
    NULL AS REQ_TYPE_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_TYPE_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_TYPE_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    (s.F_STU_DATE || ' ' || s.F_STU_TIME) AS REQ_AT, -- 登记时间；置信度:高
    prac.F_DEPT_ID AS REQ_DEPT_CODE, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS REQ_DEPT_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS REQ_DEPT_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    NULL AS REQ_WARD_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_WARD_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_WARD_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    prac.F_DEPT_ID AS BED_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    phys.F_USER_ID AS REQ_DOCTOR_BY, -- 申请/临床医生；置信度:中
    phys.F_USER_NAME AS REQ_DOCTOR_BY_NO, -- 申请/临床医生；置信度:中
    phys.F_USER_TITLE AS REQ_DOCTOR_BY_NAME, -- 申请/临床医生；置信度:中
    NULL AS MS_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS MS_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CLI_ORDER_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CLI_ORDER_ITEM_ID, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    prac.F_DEPT_ID AS EXEC_DEPT_ID, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS EXEC_DEPT_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS EXEC_DEPT_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    NULL AS CLINICAL_SUMMARY, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    NULL AS EXAM_POSITION, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    s.F_STU_PLACE AS EXAM_PURPOSE, -- 检查项目；置信度:高
    NULL AS PATHOLOGY_TYPE_DESC, -- 未匹配；置信度:低；源 RIS 常用表未见诊断/临床摘要/标本字段
    NULL AS NOTES, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS URGENT_FLAG, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_STATUS_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_STATUS_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_RECEIVE_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS VOID_BY, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS VOID_BY_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS VOID_BY_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS VOID_AT, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS CURRENT_STATUS, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;

-- MEDTECH_RIS_REQ_ITEM（医技检查申请项目）
-- 映射率：77.8%（已匹配 28/36，未匹配 8；高 6，中 14，低 16）
-- 主源表：T_R_STUDY s
-- 候选源表：T_R_STUDY, T_R_PATIENT, T_R_USER, T_R_LOG_INFO, T_R_DICT_STATION, T_R_DICT_COLUMN, T_R_DICT_WORD
-- 关联说明：T_R_STUDY 作检查主表；通过 F_PHYS_ID/F_PRAC_ID 关联用户，通过 F_STU_ID 关联日志，通过字典列+字典项表转状态/性别/类型名称；患者关联键源文档不完整，已标注待确认
-- 表关联：
--   LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID；待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
--   LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID；申请/临床医生关联
--   LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID；执行/报告医生关联
--   LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID；锁定/操作用户关联
--   LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID；日志关联检查ID，可辅助报告时间/操作痕迹
--   LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID；站点关联
--   LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID'；状态字典列定义
--   LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID；检查状态字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID'；性别字典列定义
--   LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID；性别字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID'；年龄单位字典列定义
--   LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID；年龄单位字典关联
--   LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID'；就诊/检查类型字典列定义
--   LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID；类型字典关联
SELECT
    s.F_STU_ID AS REQ_ITEM_ID, -- 申请项ID用检查ID兜底；置信度:中
    s.F_STU_ID AS MEDTECH_RIS_REQ_ID, -- 申请单ID；置信度:高
    s.F_VST_ID AS ENCOUNTER_ID, -- 就诊ID；置信度:高
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_CODE, -- 检查/就诊类型ID；置信度:中
    s.F_STU_TYPE_ID AS ENCOUNTER_TYPE_NO, -- 检查/就诊类型ID；置信度:中
    type_word.F_WORD_NAME AS ENCOUNTER_TYPE_NAME, -- 类型字典名称；置信度:中
    s.F_VST_ID AS ENC_REG_SEQ_NO, -- 就诊ID作登记流水号兜底；置信度:中
    p.F_PAT_ID AS PERSON_ID, -- 患者ID；置信度:低；与 T_R_STUDY 关联键需复核
    p.F_PAT_NAME AS FULL_NAME, -- 患者姓名；置信度:低；与 T_R_STUDY 关联键需复核
    p.F_PAT_NO AS MRN, -- 病人编号；置信度:低；与 T_R_STUDY 关联键需复核
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源常用表未见证件类型/新生儿序号字段
    s.F_VST_ID AS HIS_REQ_NO, -- 就诊ID作HIS申请号兜底；置信度:中
    s.F_STU_NO AS MEDTECH_RIS_REQ_NO, -- 检查号；置信度:高
    (s.F_STU_DATE || ' ' || s.F_STU_TIME) AS REQ_AT, -- 登记时间；置信度:高
    prac.F_DEPT_ID AS REQ_DEPT_CODE, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS REQ_DEPT_NO, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    prac.F_DEPT_ID AS REQ_DEPT_NAME, -- 执行医生所属科室ID兜底；置信度:低；源未提供科室字典表
    NULL AS REQ_WARD_CODE, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_WARD_NO, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    NULL AS REQ_WARD_NAME, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段，需补充报告/申请/预约明细表或字典
    phys.F_USER_ID AS REQ_DOCTOR_BY, -- 申请/临床医生；置信度:中
    phys.F_USER_NAME AS REQ_DOCTOR_BY_NO, -- 申请/临床医生；置信度:中
    phys.F_USER_TITLE AS REQ_DOCTOR_BY_NAME, -- 申请/临床医生；置信度:中
    s.F_CLASS_ID AS ITEM_TYPE_CODE, -- 检查类别ID兜底；置信度:低
    s.F_STU_PLACE AS ITEM_CODE, -- 检查项目；置信度:中
    s.F_STU_SER_NO AS ITEM_NO, -- 检查序号；置信度:中
    s.F_STU_PLACE AS ITEM_NAME, -- 检查项目；置信度:高
    1 AS ITEM_QTY, -- 默认值/常量；置信度:中；源未见申请项数量，按单检查项兜底
    NULL AS ITEM_UNIT, -- 未匹配；置信度:低；源未见检查项单位
    s.F_OT_STATUS_ID AS URGENT_FLAG, -- 其他状态ID兜底加急标志；置信度:低；语义需复核
    NULL AS CURRENT_STATUS, -- 未匹配；置信度:低；源 RIS5.3 常用表未见可直接对应字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由任务参数或机构维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    s.F_STU_DEL_FLAG AS IS_DEL, -- 删除标志；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_R_STUDY s
LEFT JOIN T_R_PATIENT p ON s.F_VST_ID = p.F_PAT_ID -- 待确认关联键：源文档仅有 T_R_STUDY.F_VST_ID（就诊ID），未给出患者/就诊表关系；暂按就诊ID与病人ID关联需复核
LEFT JOIN T_R_USER phys ON s.F_PHYS_ID = phys.F_USER_ID -- 申请/临床医生关联
LEFT JOIN T_R_USER prac ON s.F_PRAC_ID = prac.F_USER_ID -- 执行/报告医生关联
LEFT JOIN T_R_USER lock_user ON s.F_STU_LOCK_USER_ID = lock_user.F_USER_ID -- 锁定/操作用户关联
LEFT JOIN T_R_LOG_INFO log ON log.F_STU_ID = s.F_STU_ID -- 日志关联检查ID，可辅助报告时间/操作痕迹
LEFT JOIN T_R_DICT_STATION station ON s.F_STU_LOCK_STATION_ID = station.F_STATION_ID -- 站点关联
LEFT JOIN T_R_DICT_COLUMN dc_status ON dc_status.F_COL_NAME = 'F_STATUS_ID' -- 状态字典列定义
LEFT JOIN T_R_DICT_WORD status_word ON status_word.F_COL_ID = dc_status.F_COL_ID AND status_word.F_WORD_ID = s.F_STATUS_ID -- 检查状态字典关联
LEFT JOIN T_R_DICT_COLUMN dc_sex ON dc_sex.F_COL_NAME = 'F_SEX_ID' -- 性别字典列定义
LEFT JOIN T_R_DICT_WORD sex_word ON sex_word.F_COL_ID = dc_sex.F_COL_ID AND sex_word.F_WORD_ID = p.F_SEX_ID -- 性别字典关联
LEFT JOIN T_R_DICT_COLUMN dc_age ON dc_age.F_COL_NAME = 'F_AGE_ID' -- 年龄单位字典列定义
LEFT JOIN T_R_DICT_WORD age_word ON age_word.F_COL_ID = dc_age.F_COL_ID AND age_word.F_WORD_ID = s.F_AGE_ID -- 年龄单位字典关联
LEFT JOIN T_R_DICT_COLUMN dc_type ON dc_type.F_COL_NAME = 'F_STU_TYPE_ID' -- 就诊/检查类型字典列定义
LEFT JOIN T_R_DICT_WORD type_word ON type_word.F_COL_ID = dc_type.F_COL_ID AND type_word.F_WORD_ID = s.F_STU_TYPE_ID -- 类型字典关联
;
