-- 朗伽病理到 HDW 检查域字段映射 SQL（纯 SELECT 映射脚本）
-- 来源结构：表清单及字段含义、数据库表结构-朗伽病理.docx
-- 目标结构：HDW表结构说明-检查.xlsx
-- 规则：不生成插入语句；每段 SELECT 头部包含映射率、主源表、候选源表和表关联。

-- MEDTECH_RIS_REPORT（检查医技报告）
-- 映射率：82.6%（已匹配 95/115，未匹配 20；高 72，中 19，低 24）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    jc.F_BLH AS MEDTECH_RPT_ID, -- 病理号/报告主键；置信度:高
    jc.F_BLH AS MEDTECH_RPT_NO, -- 病理号；置信度:高
    COALESCE(jc.F_YZXM, jc.F_BBMC, jc.F_BLK) AS MEDTECH_RPT_TITLE, -- 多字段兜底；置信度:高；医嘱项目/标本名称
    jc.F_BBMC AS MEDTECH_RPT_TITLE_INFO, -- 标本名称；置信度:高
    jc.F_BLZD AS MEDTECH_RPT_DESC, -- 病理诊断；置信度:高
    'PATHOLOGY' AS MEDTECH_RPT_TYPE_ID, -- 默认值/常量；置信度:中；病理报告类别
    'PATHOLOGY' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；病理报告类别
    '病理报告' AS MEDTECH_RPT_TYPE_NAME, -- 默认值/常量；置信度:中；病理报告类别
    jc.F_BGRQ AS REPORT_AT, -- 报告日期；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    jc.F_BRLB AS ENCOUNTER_TYPE_CODE, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NAME, -- 病人类别；置信度:高
    jc.F_SQXH AS ENC_REG_SEQ_NO, -- 申请序号；置信度:高
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源表未见婴儿序号字段
    COALESCE(jc.F_ZYH, jc.F_MZH, jc.F_BRBH) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/病人编号
    jc.F_XM AS FULL_NAME, -- 姓名；置信度:高
    jc.F_XB AS GENDER_CODE, -- 性别；置信度:高
    jc.F_XB AS GENDER_NO, -- 性别；置信度:高
    jc.F_XB AS GENDER_NAME, -- 性别；置信度:高
    COALESCE(jc.F_NL, CAST(jc.F_AGE AS VARCHAR)) AS AGE, -- 多字段兜底；置信度:高；年龄
    '身份证' AS IDCARD_TYPE_CODE, -- 默认值/常量；置信度:中；源表仅有身份证号，证件类型按身份证兜底
    '身份证' AS IDCARD_TYPE_NO, -- 默认值/常量；置信度:中；源表仅有身份证号，证件类型按身份证兜底
    '身份证' AS IDCARD_TYPE_NAME, -- 默认值/常量；置信度:中；源表仅有身份证号，证件类型按身份证兜底
    jc.F_SFZH AS IDCARD_NO, -- 身份证号；置信度:高
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS DEPT_ID, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS DEPT_NO, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS DEPT_NAME, -- 多字段兜底；置信度:高；送检科室/单位
    jc.F_BQ AS WARD_ID, -- 病区；置信度:高
    jc.F_BQ AS WARD_NO, -- 病区；置信度:高
    jc.F_BQ AS WARD_NAME, -- 病区；置信度:高
    jc.F_CH AS BED_ID, -- 床号；置信度:高
    jc.F_CH AS BED_NO, -- 床号；置信度:高
    jc.F_LCZD AS DX_NAME, -- 临床诊断；置信度:高
    jc.F_LCZL AS CLINICAL_SUMMARY, -- 临床资料；置信度:高
    COALESCE(jc.F_YZXM, jc.F_BBLX) AS EXAM_PURPOSE, -- 多字段兜底；置信度:高；医嘱项目/标本类型
    COALESCE(jc.F_BLK, jc.F_BBLX, jc.F_BGGS) AS PATHOLOGY_TYPE_DESC, -- 多字段兜底；置信度:高；病例库/标本类型/报告格式
    jc.F_BLH AS SPECI_NO, -- 病理号作为标本编码兜底；置信度:中
    jc.F_BBMC AS SPECI_NAME, -- 标本名称；置信度:高
    COALESCE(jc.F_SJCL, jc.F_BBLX, jc.F_BBQK) AS SPECI_TEXT, -- 多字段兜底；置信度:高；送检材料/标本类型/标本情况
    jc.F_SJYS AS REQ_DOCTOR_BY, -- 送检医生；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY_NO, -- 送检医生；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY_NAME, -- 送检医生；置信度:高
    jc.F_SDRQ AS REQ_AT, -- 收到日期/申请接收时间；置信度:高
    jc.F_BLK AS EXEC_DEPT_ID, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_BLK AS EXEC_DEPT_NO, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_BLK AS EXEC_DEPT_NAME, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_QCYS AS INSPECTION_OPERATOR_ID, -- 取材/检查医生；置信度:高
    jc.F_QCYS AS INSPECTION_BY_NO, -- 取材/检查医生；置信度:高
    jc.F_QCYS AS INSPECTION_BY_NAME, -- 取材/检查医生；置信度:高
    jc.F_QCRQ AS INSPECTION_AT, -- 取材日期；置信度:高
    jc.F_SHYS AS CHECK_OPERATOR_ID, -- 审核医生；置信度:高
    jc.F_SHYS AS CHECK_BY_NO, -- 审核医生；置信度:高
    jc.F_SHYS AS CHECK_BY_NAME, -- 审核医生；置信度:高
    COALESCE(jc.F_SPARE5, jc.F_BGRQ) AS CHECK_OPERATOR_AT, -- 多字段兜底；置信度:高；审核时间/报告日期
    jc.F_BGYS AS EVALUATION_OPERATOR_ID, -- 报告医生；置信度:高
    jc.F_BGYS AS EVALUATION_BY_NO, -- 报告医生；置信度:高
    jc.F_BGYS AS EVALUATION_BY_NAME, -- 报告医生；置信度:高
    jc.F_BGRQ AS EVALUATION_AT, -- 报告日期；置信度:高
    jc.F_BLZD AS EVALUATION_CONTENT, -- 病理诊断；置信度:高
    NULL AS INFECTIOUS_DISEASE_RPT_INFO, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS INFECTIOUS_DISEASE_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS CRITICAL_CODE, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS CRITICAL_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS CV_REPORT_ID, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS CV_REPORT_NO, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS CV_REPORT_ES, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    jc.F_BGZT AS MEDTECH_RPT_STATUS, -- 报告状态；置信度:高
    jc.F_BGZT AS MEDTECH_RPT_STATUS_NO, -- 报告状态；置信度:高
    jc.F_BGZT AS MEDTECH_RPT_STATUS_NAME, -- 报告状态；置信度:高
    COALESCE(jc.F_YZXM, jc.F_BBMC, jc.F_BLH) AS MEDTECH_RPT_NAME, -- 多字段兜底；置信度:高；报告名称
    COALESCE(jc.F_BZ, jc.F_FY, jc.F_SPARE10) AS MEMO, -- 多字段兜底；置信度:高；备注/附言
    jc.F_BGYS AS CA_INFO, -- 报告医生签名信息兜底；置信度:中
    COALESCE(jc.F_SPARE5, jc.F_BGRQ) AS CA_AT, -- 多字段兜底；置信度:中；CA时间兜底
    jc.F_SDRQ AS MEDTECH_RPT_RECEIVE_AT, -- 收到日期；置信度:高
    COALESCE(jc.F_TXML, tx.F_TXM) AS EXAM_RPT_LIST, -- 多字段兜底；置信度:高；图像目录/图像名
    COALESCE(jc.F_TXML, tx.F_TXM) AS IMAGE_FTP_ADDRESS, -- 多字段兜底；置信度:高；图像目录/图像名
    jc.F_SQXH AS CLI_ORDER_REQUISITION_NO, -- 申请序号；置信度:高
    jc.F_SQXH AS CLIN_REQ_NO, -- 申请序号；置信度:高
    jc.F_YZID AS CLIN_ORDER_NO, -- 医嘱ID；置信度:高
    jc.F_YZXM AS CLIN_ORDER_ITEM_NO, -- 医嘱项目；置信度:高
    jc.F_SJYS AS CLI_ORDER_REQ_BY_NO, -- 送检医生；置信度:高
    jc.F_SJYS AS CLI_ORDER_REQ_BY_NAME, -- 送检医生；置信度:高
    jc.F_SDRQ AS CLI_ORDER_REQ_AT, -- 收到日期；置信度:高
    jc.F_BGRQ AS PUBLIC_AT, -- 报告日期；置信度:高
    jc.F_BGYS AS PUBLISHER_BY, -- 报告医生；置信度:高
    jc.F_BGYS AS PUBLISHER_BY_NO, -- 报告医生；置信度:高
    jc.F_BGYS AS PUBLISHER_BY_NAME, -- 报告医生；置信度:高
    COALESCE(jc.F_SPARE5, jc.F_BGRQ) AS APPROVE_AT, -- 多字段兜底；置信度:高；审核时间/报告日期
    jc.F_WFBGYY AS URGENT_FLAG, -- 未发报告原因兜底紧急/延期；置信度:低；语义需复核
    COALESCE(jc.F_SPARE5, jc.F_BGRQ) AS SIGN_AT, -- 多字段兜底；置信度:中；签名时间兜底
    jc.F_SFFH AS QC_PASS_FLAG, -- 是否符合；置信度:中
    jc.F_SPARE4 AS QC_RESULT_NO, -- 复片结果；置信度:中
    NULL AS RADS_CHECK_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS IMAGE_ART_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS PL_MRI_RPT_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS PI_RADS_RISK_ASSESS_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS MG_RPT_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS BI_RADS_RISK_ASSESS_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS CE_CT_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS CE_CT_CME_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    jc.F_BLK AS DEVICE_NO, -- 病例库名称兜底设备编号；置信度:低；源未见检查设备字段
    jc.F_BLK AS DEVICE_NAME, -- 病例库名称兜底设备名称；置信度:低；源未见检查设备字段
    jc.F_SFDY AS PRINTED_COUNT, -- 是否打印；置信度:中
    jc.F_YYX AS POSTIVE_FLAG, -- 阴阳性；置信度:高
    jc.F_JBMC AS TUMOR_FLAG, -- 疾病名称推断肿瘤标志；置信度:低；需按病种字典转换
    jc.F_SF AS CHARGE_FLAG, -- 收费金额/收费标志；置信度:中
    NULL AS HOSPITAL_AREA_NO, -- 未匹配；置信度:低；源表未见院区编码字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;

-- MEDTECH_RIS_REPORT_RESULT（检查医技报告结果）
-- 映射率：75.0%（已匹配 24/32，未匹配 8；高 20，中 4，低 8）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    jc.F_BLH AS MEDTECH_RPT_RESULT_ID, -- 病理号作为结果主键；置信度:高
    jc.F_BLH AS MEDTECH_RPT_RESULT_NO, -- 病理号；置信度:高
    jc.F_BLH AS MEDTECH_RPT_ID, -- 病理号；置信度:高
    jc.F_BLH AS MEDTECH_RPT_NO, -- 病理号；置信度:高
    'PATHOLOGY' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；病理报告类别
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    COALESCE(jc.F_BBMC, jc.F_SJCL, qc.F_ZZMC) AS EXAM_POSITION, -- 多字段兜底；置信度:高；标本名称/送检材料/组织名称
    COALESCE(jc.F_CKZS, qc.F_CKS) AS EXAM_POSITION_QTY, -- 多字段兜底；置信度:高；材块总数/材块数
    jc.F_TSJC AS EXAM_PROPERTY_DESC, -- 特殊检查；置信度:高
    COALESCE(jc.F_RYSJ, jc.F_JXSJ) AS EXAM_FINDINGS, -- 多字段兜底；置信度:高；肉眼所见/镜下所见
    jc.F_BLZD AS EXAM_RESULT, -- 病理诊断；置信度:高
    NULL AS EXAM_RESULT_UNIT_CODE, -- 未匹配；置信度:低；病理诊断结果无结果单位
    NULL AS EXAM_RESULT_UNIT_NO, -- 未匹配；置信度:低；病理诊断结果无结果单位
    NULL AS EXAM_RESULT_UNIT, -- 未匹配；置信度:低；病理诊断结果无结果单位
    jc.F_YYX AS EXCEPTION_FLAG, -- 阴阳性/异常标志；置信度:中
    tx.F_TXM AS EXAM_IMG_NO, -- 图像名；置信度:高
    COALESCE(jc.F_TXML, tx.F_TXM) AS EXAM_IMG_LIST, -- 多字段兜底；置信度:高；图像目录/图像名
    jc.F_YZID AS EXAM_ITEM_NO, -- 医嘱ID；置信度:高
    jc.F_YZXM AS EXAM_ITEM_NAME, -- 医嘱项目；置信度:高
    jc.F_BBLX AS EXAM_TYPE_NO, -- 标本类型；置信度:高
    jc.F_BBLX AS EXAM_TYPE_NAME, -- 标本类型；置信度:高
    jc.F_BGRQ AS COMPLETED_AT, -- 报告日期；置信度:高
    NULL AS INFECTIOUS_DISEASE_RPT_INFO, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS INFECTIOUS_DISEASE_FLAG, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；病理源表未见传染病/危急值/RADS/增强影像结构化字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;

-- MEDTECH_RIS_REPORT_EXT（检查报告扩展信息）
-- 映射率：90.5%（已匹配 19/21，未匹配 2；高 13，中 6，低 2）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    COALESCE(CAST(bc.F_ID AS VARCHAR), CAST(xg.F_ID AS VARCHAR), CAST(kn.F_ID AS VARCHAR), CAST(hj.F_ID AS VARCHAR), jc.F_BLH) AS MEDTECH_RPT_EXT_ID, -- 多字段兜底；置信度:高；扩展记录ID
    COALESCE(CAST(bc.F_BC_BGXH AS VARCHAR), CAST(xg.F_XH AS VARCHAR), CAST(hj.F_ID AS VARCHAR), jc.F_TBSID) AS MEDTECH_RPT_EXT_NO, -- 多字段兜底；置信度:高；扩展序号
    jc.F_BLH AS MEDTECH_RPT_ID, -- 病理号；置信度:高
    jc.F_BLH AS MEDTECH_RPT_NO, -- 病理号；置信度:高
    'PATHOLOGY' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；病理报告类别
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    CASE WHEN bc.F_ID IS NOT NULL THEN '补充报告' WHEN xg.F_ID IS NOT NULL THEN '修改意见' WHEN kn.F_ID IS NOT NULL THEN '科内会诊' WHEN hj.F_ID IS NOT NULL THEN '报告痕迹' ELSE '结构化报告' END AS EXAM_EXTENSION_TYPE_NO, -- 扩展类型判定；置信度:高
    CASE WHEN bc.F_ID IS NOT NULL THEN '补充报告' WHEN xg.F_ID IS NOT NULL THEN '修改意见' WHEN kn.F_ID IS NOT NULL THEN '科内会诊' WHEN hj.F_ID IS NOT NULL THEN '报告痕迹' ELSE '结构化报告' END AS EXAM_EXTENSION_TYPE_NAME, -- 扩展类型判定；置信度:高
    COALESCE(CAST(bc.F_BC_BGXH AS VARCHAR), CAST(xg.F_XH AS VARCHAR), jc.F_TBSMC) AS EXAM_EXTENSION_NO, -- 多字段兜底；置信度:高；扩展编码
    COALESCE(jc.F_TBSMC, bc.F_BC_BGZT, xg.F_FPJG) AS EXAM_EXTENSION_NAME, -- 多字段兜底；置信度:高；扩展名称
    COALESCE(bc.F_BCZD, xg.F_XGYJ, kn.F_YJ, hj.F_NR, jc.F_SPARE10) AS EXAM_EXTENSION_DESC, -- 多字段兜底；置信度:高；扩展内容
    tx.F_TXM AS EXAM_EXTENSION_OBJ_NO, -- 图像对象名；置信度:中
    COALESCE(tx.F_TXSM, tx.F_TXM, jc.F_TXML) AS EXAM_EXTENSION_OBJ, -- 多字段兜底；置信度:中；扩展文件/图像对象
    COALESCE(CAST(bc.F_BC_BGXH AS VARCHAR), CAST(xg.F_XH AS VARCHAR), CAST(hj.F_ID AS VARCHAR)) AS SEQ_NO, -- 多字段兜底；置信度:中；排序序号
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;

-- MEDTECH_RIS_REPORT_INDEX（检查报告指标信息）
-- 映射率：75.0%（已匹配 18/24，未匹配 6；高 14，中 4，低 6）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    COALESCE(CAST(tj.F_ID AS VARCHAR), jc.F_BLH) AS MEDTECH_RPT_INDEX_ID, -- 多字段兜底；置信度:高；特检医嘱/病理号
    COALESCE(tj.F_TJYZH, jc.F_JBBM_CN, jc.F_BLH) AS MEDTECH_RPT_INDEX_NO, -- 多字段兜底；置信度:高；特检医嘱号/疾病编码
    jc.F_BLH AS MEDTECH_RPT_ID, -- 病理号；置信度:高
    jc.F_BLH AS MEDTECH_RPT_NO, -- 病理号；置信度:高
    'PATHOLOGY' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；病理报告类别
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    COALESCE(tj.F_YZLX, jc.F_JBBM_CN) AS CLASS_CODE, -- 多字段兜底；置信度:高；医嘱类型/疾病编码
    COALESCE(tj.F_YZLX, jc.F_JBMC) AS CLASS_NAME, -- 多字段兜底；置信度:高；医嘱类型/疾病名称
    COALESCE(tj.F_BJW, jc.F_JBBM_ENG, jc.F_ZDGJC) AS INDEX_NO, -- 多字段兜底；置信度:高；标记物/疾病编码/诊断关键词
    COALESCE(tj.F_BJW, jc.F_JBMC, jc.F_ZDGJC) AS INDEX_NAME, -- 多字段兜底；置信度:高；标记物/疾病名称/诊断关键词
    COALESCE(tj.F_WCRQ, jc.F_BGRQ) AS INDEX_AT, -- 多字段兜底；置信度:高；完成日期/报告日期
    COALESCE(tj.F_BX, jc.F_YYX, jc.F_BLZD) AS INDEX_RESULT, -- 多字段兜底；置信度:高；表型/阴阳性/诊断
    NULL AS INDEX_RESULT_UNIT_NO, -- 未匹配；置信度:低；病理指标结果通常无单位
    NULL AS INDEX_RESULT_UNIT, -- 未匹配；置信度:低；病理指标结果通常无单位
    NULL AS INDEX_REF_VALUE1, -- 未匹配；置信度:低；源表未见病理指标参考值
    NULL AS INDEX_REF_VALUE2, -- 未匹配；置信度:低；源表未见病理指标参考值
    COALESCE(CAST(tj.F_ID AS VARCHAR), jc.F_BLH) AS SEQ_NO, -- 多字段兜底；置信度:中；排序序号
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;

-- MEDTECH_RIS_REPORT_PICTURE（检查报告医学图片）
-- 映射率：93.1%（已匹配 27/29，未匹配 2；高 17，中 10，低 2）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    COALESCE(CAST(tx.F_ID AS VARCHAR), jc.F_STUDY_UID, jc.F_BLH) AS MEDTECH_RPT_PICTURE_ID, -- 多字段兜底；置信度:高；图像ID/检查UID/病理号
    COALESCE(tx.F_TXM, jc.F_STUDY_UID, jc.F_BLH) AS MEDTECH_RPT_PICTURE_NO, -- 多字段兜底；置信度:高；图像名/检查UID/病理号
    jc.F_BLH AS MEDTECH_RPT_ID, -- 病理号；置信度:高
    jc.F_BLH AS MEDTECH_RPT_NO, -- 病理号；置信度:高
    'PATHOLOGY' AS MEDTECH_RPT_TYPE_NO, -- 默认值/常量；置信度:中；病理报告类别
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    tx.F_TXLB AS PIC_CLASS_CODE, -- 图像类别；置信度:高
    tx.F_TXLB AS PIC_CLASS_NAME, -- 图像类别；置信度:高
    jc.F_STUDY_UID AS PPS_STUDYUID, -- STUDY_UID；置信度:高
    COALESCE(jc.F_YZXM, jc.F_BBMC, tx.F_TXSM) AS STUDY_DESCRIPTION, -- 多字段兜底；置信度:高；医嘱项目/标本/图像说明
    jc.F_BGRQ AS IMAGE_STUDY_AT, -- 报告日期兜底图像检查时间；置信度:中
    tx.F_TXM AS PPS_SERIESUID, -- 图像名兜底序列UID；置信度:中
    tx.F_TXSM AS SERIES_DESCRIPTION, -- 图像说明；置信度:高
    tx.F_TXLB AS FORMAT_NO, -- 图像类别兜底格式；置信度:中
    tx.F_TXLB AS FORMAT_NAME, -- 图像类别兜底格式；置信度:中
    tx.F_TXM AS ATTACH_NO, -- 图像名；置信度:高
    tx.F_TXSM AS ATTACH_TITLE, -- 图像说明；置信度:高
    tx.F_TXSM AS ATTACH_DESC, -- 图像说明；置信度:高
    COALESCE(jc.F_TXML, tx.F_TXM) AS DIGITAL_IMAGE_URL, -- 多字段兜底；置信度:高；图像目录/图像名
    COALESCE(jc.F_TXML, tx.F_TXM) AS SIMULATED_IMAGE_URL, -- 多字段兜底；置信度:中；模拟图像地址兜底
    tx.F_SFDY AS CURRENT_STATUS, -- 是否打印/当前状态；置信度:中
    COALESCE(CAST(tx.F_ID AS VARCHAR), jc.F_BLH) AS SEQ_NO, -- 多字段兜底；置信度:中；排序序号
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;

-- MEDTECH_RIS_APPT（医技检查预约）
-- 映射率：87.8%（已匹配 43/49，未匹配 6；高 27，中 16，低 6）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    jc.F_BLH AS MEDTECH_RIS_APPT_ID, -- 病理号兜底预约ID；置信度:中
    jc.F_SQXH AS MEDTECH_RIS_APPT_NO, -- 申请序号兜底预约号；置信度:中
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    jc.F_BRLB AS ENCOUNTER_TYPE_CODE, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NAME, -- 病人类别；置信度:高
    jc.F_SQXH AS ENC_REG_SEQ_NO, -- 申请序号；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    jc.F_XM AS PERSON_NAME, -- 姓名；置信度:高
    jc.F_BLK AS BIZ_ROLE_ID, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_SQXH AS CLIN_REQ_NO, -- 申请序号；置信度:高
    jc.F_YZID AS CLI_ORDER_ID, -- 医嘱ID；置信度:高
    jc.F_YZID AS CLIN_ORDER_NO, -- 医嘱ID；置信度:高
    jc.F_YZXM AS CLIN_ORDER_ITEM_NO, -- 医嘱项目；置信度:高
    jc.F_SDRQ AS APPT_EXAM_AT, -- 病理未见预约时间，收到日期兜底；置信度:中
    NULL AS APPT_TIME_PERIOD, -- 未匹配；置信度:低；病理源表未见预约时段
    NULL AS APPT_DEVICE_NO, -- 未匹配；置信度:低；病理源表未见预约设备编号
    NULL AS APPT_DEVICE_NAME, -- 未匹配；置信度:低；病理源表未见预约设备名称
    jc.F_BLK AS APPT_RESOURCE_NO, -- 病例库名称兜底预约资源；置信度:中
    jc.F_BLK AS APPT_RESOURCE_NAME, -- 病例库名称兜底预约资源；置信度:中
    NULL AS SELF_FLAG, -- 未匹配；置信度:低；病理源表未见自助预约标志
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_CODE, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_NO, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_NAME, -- 多字段兜底；置信度:高；送检科室/单位
    jc.F_BQ AS REQ_AREA_ID, -- 病区；置信度:高
    jc.F_BQ AS REQ_AREA_NO, -- 病区；置信度:高
    jc.F_BQ AS REQ_AREA_NAME, -- 病区；置信度:高
    jc.F_BLK AS EXEC_DEPT_ID, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_BLK AS EXEC_DEPT_NO, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_BLK AS EXEC_DEPT_NAME, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_SQXH AS APPT_SEQ_NO, -- 申请序号兜底预约序号；置信度:中
    jc.F_YZID AS EXAM_ITEM_ID, -- 医嘱ID；置信度:高
    jc.F_YZID AS EXAM_ITEM_NO, -- 医嘱ID；置信度:高
    jc.F_YZXM AS EXAM_ITEM_NAME, -- 医嘱项目；置信度:高
    jc.F_BBLX AS CS_ID, -- 标本类型兜底检查方法；置信度:中
    jc.F_BBLX AS CS_NO, -- 标本类型兜底检查方法；置信度:中
    jc.F_BBLX AS CS_NAME, -- 标本类型兜底检查方法；置信度:中
    jc.F_BLK AS EXAM_TYPE_CODE, -- 病理类型/病例库；置信度:高
    jc.F_BLK AS EXAM_TYPE_NO, -- 病理类型/病例库；置信度:高
    jc.F_BLK AS EXAM_TYPE_NAME, -- 病理类型/病例库；置信度:高
    jc.F_SDRQ AS APPT_DATE_AT, -- 收到日期兜底预约日期；置信度:中
    jc.F_BGYS AS APPT_BY, -- 报告医生；置信度:高
    jc.F_BGYS AS APPT_BY_NO, -- 报告医生；置信度:高
    jc.F_BGYS AS APPT_BY_NAME, -- 报告医生；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;

-- MEDTECH_RIS_REQ（医技检查申请单）
-- 映射率：94.2%（已匹配 49/52，未匹配 3；高 40，中 7，低 5）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    jc.F_SQXH AS MEDTECH_RIS_REQ_ID, -- 申请序号；置信度:高
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    jc.F_BRLB AS ENCOUNTER_TYPE_CODE, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NAME, -- 病人类别；置信度:高
    jc.F_SQXH AS ENC_REG_SEQ_NO, -- 申请序号；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    jc.F_XM AS FULL_NAME, -- 姓名；置信度:高
    COALESCE(jc.F_ZYH, jc.F_MZH, jc.F_BRBH) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/病人编号
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源表未见婴儿序号字段
    jc.F_SQXH AS HIS_REQ_NO, -- 申请序号；置信度:高
    jc.F_SQXH AS MEDTECH_RIS_REQ_NO, -- 申请序号；置信度:高
    jc.F_BLK AS REQ_TYPE_CODE, -- 病例库/病理类型；置信度:高
    jc.F_BLK AS REQ_TYPE_NO, -- 病例库/病理类型；置信度:高
    jc.F_BLK AS REQ_TYPE_NAME, -- 病例库/病理类型；置信度:高
    jc.F_SDRQ AS REQ_AT, -- 收到日期；置信度:高
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_CODE, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_NO, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_NAME, -- 多字段兜底；置信度:高；送检科室/单位
    jc.F_BQ AS REQ_WARD_CODE, -- 病区；置信度:高
    jc.F_BQ AS REQ_WARD_NO, -- 病区；置信度:高
    jc.F_BQ AS REQ_WARD_NAME, -- 病区；置信度:高
    jc.F_CH AS BED_NO, -- 床号；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY, -- 送检医生；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY_NO, -- 送检医生；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY_NAME, -- 送检医生；置信度:高
    jc.F_BBLX AS MS_NO, -- 标本类型兜底检查方法编码；置信度:中
    jc.F_BBLX AS MS_NAME, -- 标本类型兜底检查方法；置信度:中
    jc.F_YZID AS CLI_ORDER_ID, -- 医嘱ID；置信度:高
    jc.F_YZXM AS CLI_ORDER_ITEM_ID, -- 医嘱项目；置信度:高
    jc.F_BLK AS EXEC_DEPT_ID, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_BLK AS EXEC_DEPT_NO, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_BLK AS EXEC_DEPT_NAME, -- 病例库/病理执行科室兜底；置信度:中
    jc.F_LCZL AS CLINICAL_SUMMARY, -- 临床资料；置信度:高
    COALESCE(jc.F_BBMC, jc.F_SJCL, qc.F_ZZMC) AS EXAM_POSITION, -- 多字段兜底；置信度:高；标本名称/送检材料/组织名称
    jc.F_YZXM AS EXAM_PURPOSE, -- 医嘱项目；置信度:高
    COALESCE(jc.F_BLK, jc.F_BBLX, jc.F_BGGS) AS PATHOLOGY_TYPE_DESC, -- 多字段兜底；置信度:高；病理类别
    COALESCE(jc.F_BZ, jc.F_FY, jc.F_LCZL) AS NOTES, -- 多字段兜底；置信度:高；备注/附言/临床资料
    jc.F_WFBGYY AS URGENT_FLAG, -- 未发报告原因兜底紧急标志；置信度:低；语义需复核
    jc.F_BGZT AS REQ_STATUS_NO, -- 报告状态；置信度:高
    jc.F_BGZT AS REQ_STATUS_NAME, -- 报告状态；置信度:高
    jc.F_SDRQ AS REQ_RECEIVE_AT, -- 收到日期；置信度:高
    jc.F_GDCZY AS VOID_BY, -- 归档/操作员兜底；置信度:高
    jc.F_GDCZY AS VOID_BY_NO, -- 归档/操作员兜底；置信度:高
    jc.F_GDCZY AS VOID_BY_NAME, -- 归档/操作员兜底；置信度:高
    jc.F_GDSJ AS VOID_AT, -- 归档时间兜底作废时间；置信度:低；语义需复核
    jc.F_BGZT AS CURRENT_STATUS, -- 报告状态；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;

-- MEDTECH_RIS_REQ_ITEM（医技检查申请项目）
-- 映射率：88.9%（已匹配 32/36，未匹配 4；高 29，中 2，低 5）
-- 主源表：T_JCXX jc
-- 候选源表：T_JCXX, T_BCBG, T_BDBG, T_QCMX, T_LK, T_QP, T_TX, T_XGYJ, T_KNHZ, T_BGHJ, T_TJYZ, T_JHP
-- 关联说明：T_JCXX 是病理检查主表；病理号 F_BLH 贯穿补充报告、冰冻报告、取材、蜡块、切片、图像、修改意见、科内会诊、报告痕迹、特检医嘱、借还片等明细表。
-- 表关联：
--   LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH；补充报告通过病理号关联检查信息
--   LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH；冰冻报告通过病理号关联检查信息
--   LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH；取材明细通过病理号关联检查信息
--   LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH；蜡块通过病理号关联检查信息
--   LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH；切片通过病理号关联检查信息
--   LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH；图像通过病理号关联检查信息
--   LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH；修改意见通过病理号关联检查信息
--   LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH；科内会诊通过病理号关联检查信息
--   LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH；报告痕迹通过病理号关联检查信息
--   LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH；特检医嘱通过病理号关联检查信息
--   LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH；借还片通过病理号关联检查信息
SELECT
    COALESCE(tj.F_TJYZH, jc.F_YZID, jc.F_BLH) AS REQ_ITEM_ID, -- 多字段兜底；置信度:高；特检医嘱号/医嘱ID/病理号
    jc.F_SQXH AS MEDTECH_RIS_REQ_ID, -- 申请序号；置信度:高
    COALESCE(jc.F_SQXH, jc.F_BRBH) AS ENCOUNTER_ID, -- 多字段兜底；置信度:高；申请序号/病人编号
    jc.F_BRLB AS ENCOUNTER_TYPE_CODE, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NO, -- 病人类别；置信度:高
    jc.F_BRLB AS ENCOUNTER_TYPE_NAME, -- 病人类别；置信度:高
    jc.F_SQXH AS ENC_REG_SEQ_NO, -- 申请序号；置信度:高
    jc.F_BRBH AS PERSON_ID, -- 病人编号/就诊卡号；置信度:高
    jc.F_XM AS FULL_NAME, -- 姓名；置信度:高
    COALESCE(jc.F_ZYH, jc.F_MZH, jc.F_BRBH) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/病人编号
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源表未见婴儿序号字段
    jc.F_SQXH AS HIS_REQ_NO, -- 申请序号；置信度:高
    jc.F_SQXH AS MEDTECH_RIS_REQ_NO, -- 申请序号；置信度:高
    jc.F_SDRQ AS REQ_AT, -- 收到日期；置信度:高
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_CODE, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_NO, -- 多字段兜底；置信度:高；送检科室/单位
    COALESCE(jc.F_SJKS, jc.F_SJDW) AS REQ_DEPT_NAME, -- 多字段兜底；置信度:高；送检科室/单位
    jc.F_BQ AS REQ_WARD_CODE, -- 病区；置信度:高
    jc.F_BQ AS REQ_WARD_NO, -- 病区；置信度:高
    jc.F_BQ AS REQ_WARD_NAME, -- 病区；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY, -- 送检医生；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY_NO, -- 送检医生；置信度:高
    jc.F_SJYS AS REQ_DOCTOR_BY_NAME, -- 送检医生；置信度:高
    COALESCE(tj.F_YZLX, jc.F_BBLX, jc.F_BLK) AS ITEM_TYPE_CODE, -- 多字段兜底；置信度:高；医嘱类型/标本类型
    COALESCE(tj.F_TJYZH, jc.F_YZID) AS ITEM_CODE, -- 多字段兜底；置信度:高；特检医嘱号/医嘱ID
    COALESCE(tj.F_TJYZH, jc.F_YZID) AS ITEM_NO, -- 多字段兜底；置信度:高；特检医嘱号/医嘱ID
    COALESCE(tj.F_BJW, jc.F_YZXM, jc.F_BBMC) AS ITEM_NAME, -- 多字段兜底；置信度:高；标记物/医嘱项目/标本名称
    COALESCE(tj.F_SL, 1) AS ITEM_QTY, -- 多字段兜底；置信度:高；特检数量
    NULL AS ITEM_UNIT, -- 未匹配；置信度:低；病理源表未见申请项目单位
    jc.F_WFBGYY AS URGENT_FLAG, -- 未发报告原因兜底加急标志；置信度:低；语义需复核
    COALESCE(tj.F_WCZT, jc.F_BGZT) AS CURRENT_STATUS, -- 多字段兜底；置信度:高；特检完成状态/报告状态
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM T_JCXX jc
LEFT JOIN T_BCBG bc ON bc.F_BLH = jc.F_BLH -- 补充报告通过病理号关联检查信息
LEFT JOIN T_BDBG bd ON bd.F_BLH = jc.F_BLH -- 冰冻报告通过病理号关联检查信息
LEFT JOIN T_QCMX qc ON qc.F_BLH = jc.F_BLH -- 取材明细通过病理号关联检查信息
LEFT JOIN T_LK lk ON lk.F_BLH = jc.F_BLH -- 蜡块通过病理号关联检查信息
LEFT JOIN T_QP qp ON qp.F_BLH = jc.F_BLH -- 切片通过病理号关联检查信息
LEFT JOIN T_TX tx ON tx.F_BLH = jc.F_BLH -- 图像通过病理号关联检查信息
LEFT JOIN T_XGYJ xg ON xg.F_BLH = jc.F_BLH -- 修改意见通过病理号关联检查信息
LEFT JOIN T_KNHZ kn ON kn.F_BLH = jc.F_BLH -- 科内会诊通过病理号关联检查信息
LEFT JOIN T_BGHJ hj ON hj.F_BLH = jc.F_BLH -- 报告痕迹通过病理号关联检查信息
LEFT JOIN T_TJYZ tj ON tj.F_BLH = jc.F_BLH -- 特检医嘱通过病理号关联检查信息
LEFT JOIN T_JHP jhp ON jhp.F_BLH = jc.F_BLH -- 借还片通过病理号关联检查信息
;
