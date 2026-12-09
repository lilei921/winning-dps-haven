-- D-WedoLIS 到 HDW 检验域字段映射 SQL（SELECT 映射脚本）
-- 来源表结构：D-WedoLIS数据结构字典.doc
-- 目标表结构：HDW表结构说明-检验.xlsx

-- MEDTECH_LIS_REPORT（检验医技报告）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    COALESCE(oa.TestSN, o.Barcode, o.ExtID) AS MEDTECH_RPT_ID, -- 报告主键规则；置信度:中；目标说明允许复合构成；当前以核收流水/条码/外部医嘱号兜底
    COALESCE(oa.TestSN, o.ExtID, o.Barcode) AS MEDTECH_RPT_NO, -- 报告单号规则；置信度:中
    o.TestsOrdered AS MEDTECH_RPT_TITLE, -- 人工规则；置信度:高
    o.TestsNote AS MEDTECH_RPT_TITLE_INFO, -- 人工规则；置信度:高
    o.TestsNote AS MEDTECH_RPT_DESC, -- 人工规则；置信度:高
    'LIS' AS MEDTECH_RPT_TYPE_ID, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    'LIS' AS MEDTECH_RPT_TYPE_NO, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    '检验报告' AS MEDTECH_RPT_TYPE_NAME, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    CONCAT(r.ReportDate, ' ', r.ReportTime) AS REPORT_AT, -- 时间组合规则；置信度:中
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    NULL AS ENCOUNTER_TYPE_CODE, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENC_REG_SEQ_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    o.MRN AS MRN, -- 人工规则；置信度:高
    o.PtName AS FULL_NAME, -- 人工规则；置信度:高
    o.PtGender AS GENDER_CODE, -- 人工规则；置信度:高
    o.PtGender AS GENDER_NO, -- 人工规则；置信度:高
    o.PtGender AS GENDER_NAME, -- 人工规则；置信度:高
    o.PtAge AS AGE, -- 人工规则；置信度:高
    NULL AS IDCARD_TYPE_CODE, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS IDCARD_TYPE_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS IDCARD_TYPE_NAME, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS IDCARD_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    o.ExtIDDept AS DEPT_ID, -- 人工规则；置信度:高
    o.ExtIDDept AS DEPT_NO, -- 人工规则；置信度:高
    o.OrderDept AS DEPT_NAME, -- 人工规则；置信度:高
    o.WardRoom AS WARD_ID, -- 人工规则；置信度:高
    o.WardRoom AS WARD_NO, -- 人工规则；置信度:高
    o.WardRoom AS WARD_NAME, -- 人工规则；置信度:高
    o.WardRoom AS BED_ID, -- 人工规则；置信度:高
    o.WardRoom AS BED_NO, -- 人工规则；置信度:高
    o.Diagnosis AS DX_NAME, -- 人工规则；置信度:高
    o.TestsNote AS CLINICAL_SUMMARY, -- 人工规则；置信度:高
    o.TestsOrdered AS EXAM_PURPOSE, -- 人工规则；置信度:高
    COALESCE(oa.Barcode, o.Barcode) AS LABTEST_BARCODE_NO, -- 条码规则；置信度:高
    o.Specimen AS SPECI_NO, -- 人工规则；置信度:高
    o.Specimen AS SPECI_NAME, -- 人工规则；置信度:高
    o.SampleNote AS SPECI_TEXT, -- 人工规则；置信度:高
    o.DtSample AS SAMPLED_AT, -- 人工规则；置信度:高
    o.DtSendSample AS SUBMITTED_AT, -- 人工规则；置信度:高
    COALESCE(oa.DtCreated, CONCAT(oa.AcptDate, ' ', oa.AcptTime)) AS RECEIVE_AT, -- 核收时间规则；置信度:中
    o.ExtIDDoc AS REQ_DOCTOR_BY, -- 人工规则；置信度:高
    o.ExtIDDoc AS REQ_DOCTOR_BY_NO, -- 人工规则；置信度:高
    o.OrderDoc AS REQ_DOCTOR_BY_NAME, -- 人工规则；置信度:高
    CONCAT(o.OrderDate, ' ', o.OrderTime) AS REQ_AT, -- 申请时间组合规则；置信度:高
    o.ProcessLab AS EXEC_DEPT_ID, -- 人工规则；置信度:高
    o.ProcessLab AS EXEC_DEPT_NO, -- 人工规则；置信度:高
    o.ProcessLab AS EXEC_DEPT_NAME, -- 人工规则；置信度:高
    oa.TechTest AS INSPECTION_OPERATOR_ID, -- 人工规则；置信度:高
    oa.TechTest AS INSPECTION_BY_NO, -- 人工规则；置信度:高
    oa.TechTest AS INSPECTION_BY_NAME, -- 人工规则；置信度:高
    oa.DtCreated AS INSPECTION_AT, -- 人工规则；置信度:高
    oa.TechValid AS CHECK_OPERATOR_ID, -- 人工规则；置信度:高
    oa.TechValid AS CHECK_BY_NO, -- 人工规则；置信度:高
    oa.TechValid AS CHECK_BY_NAME, -- 人工规则；置信度:高
    oa.DtValidate AS CHECK_OPERATOR_AT, -- 人工规则；置信度:高
    oa.RptReader AS EVALUATION_OPERATOR_ID, -- 人工规则；置信度:高
    oa.RptReader AS EVALUATION_BY_NO, -- 人工规则；置信度:高
    oa.RptReader AS EVALUATION_BY_NAME, -- 人工规则；置信度:高
    CONCAT(r.ReportDate, ' ', r.ReportTime) AS EVALUATION_AT, -- 报告时间规则；置信度:中
    r.KeepResult AS EVALUATION_CONTENT, -- 人工规则；置信度:高
    NULL AS INFECTIOUS_DISEASE_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS CRITICAL_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS CV_REPORT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    oa.Status AS MEDTECH_RPT_STATUS, -- 人工规则；置信度:高
    oa.Status AS MEDTECH_RPT_STATUS_NO, -- 人工规则；置信度:高
    oa.Status AS MEDTECH_RPT_STATUS_NAME, -- 人工规则；置信度:高
    o.TestsNote AS MEMO, -- 人工规则；置信度:高
    NULL AS CA_AT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS CA_SIGN_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS MEDTECH_RPT_RECEIVE_AT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    dev.ReportFile AS IMAGE_FTP_ADDRESS, -- 人工规则；置信度:高
    o.ExtID AS CLIN_REQ_NO, -- 人工规则；置信度:高
    o.ExtID AS CLIN_ORDER_NO, -- 人工规则；置信度:高
    o.OrdLabs AS CLIN_ORDER_ITEM_NO, -- 人工规则；置信度:高
    o.ExtIDDoc AS CLI_ORDER_REQ_BY_NO, -- 人工规则；置信度:高
    o.OrderDoc AS CLI_ORDER_REQ_BY_NAME, -- 人工规则；置信度:高
    CONCAT(o.OrderDate, ' ', o.OrderTime) AS CLI_ORDER_REQ_AT, -- 申请时间组合规则；置信度:高
    CONCAT(r.ReportDate, ' ', r.ReportTime) AS PUBLISH_AT, -- 报告时间规则；置信度:中
    oa.RptReader AS PUBLISHER_BY, -- 人工规则；置信度:高
    oa.RptReader AS PUBLISHER_BY_NO, -- 人工规则；置信度:高
    oa.RptReader AS PUBLISHER_BY_NAME, -- 人工规则；置信度:高
    NULL AS RPT_CORRECT_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    oa.DtValidate AS APPROVE_AT, -- 人工规则；置信度:高
    o.IsCharged AS CHARGE_FLAG, -- 人工规则；置信度:高
    NULL AS HOSPITAL_AREA_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS MC_LMP_DESC, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.COrderAcpt] oa
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.COrderAcpt 的业务关联条件
LEFT JOIN [PLab.CReport] r ON 1 = 1 -- TODO: 补充 PLab.CReport 与 PLab.COrderAcpt 的业务关联条件
LEFT JOIN [PTangible.CLabDevice] dev ON 1 = 1 -- TODO: 补充 PTangible.CLabDevice 与 PLab.COrderAcpt 的业务关联条件
;

-- MEDTECH_LIS_REPORT_RESULT（检验医技报告结果）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    CONCAT_WS('_', COALESCE(oa.TestSN, o.Barcode, o.ExtID), r.TestItem) AS MEDTECH_RPT_RESULT_ID, -- 结果主键规则；置信度:中；源报告项未见独立明细 ID，使用报告单号+检验项目构造
    r.TestItem AS MEDTECH_RPT_RESULT_NO, -- 人工规则；置信度:高
    COALESCE(oa.TestSN, o.Barcode, o.ExtID) AS MEDTECH_RPT_ID, -- 报告主键规则；置信度:中；目标说明允许复合构成；当前以核收流水/条码/外部医嘱号兜底
    COALESCE(oa.TestSN, o.ExtID, o.Barcode) AS MEDTECH_RPT_NO, -- 报告单号规则；置信度:中
    'LIS' AS MEDTECH_RPT_TYPE_NO, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    r.TestItem AS LABTEST_INDEX_ID, -- 人工规则；置信度:高
    r.TestItem AS LABTEST_INDEX_CODE, -- 人工规则；置信度:高
    r.TestItem AS LABTEST_INDEX_NO, -- 人工规则；置信度:高
    r.TestName AS LABTEST_INDEX_NAME, -- 人工规则；置信度:高
    dt.DisplayCode AS LABTEST_INDEX_ABBR, -- 人工规则；置信度:高
    r.TestResult AS LABTEST_RESULT, -- 人工规则；置信度:高
    r.ValueUnit AS LABTEST_RESULT_UNIT_CODE, -- 人工规则；置信度:高
    r.ValueUnit AS LABTEST_RESULT_UNIT_NO, -- 人工规则；置信度:高
    r.ValueUnit AS LABTEST_RESULT_UNIT, -- 人工规则；置信度:高
    NULL AS LABTEST_RESULT_TYPE_CODE, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS LABTEST_RESULT_TYPE_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS LABTEST_RESULT_TYPE_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    r.RefRange AS LABTEST_REF_VALUE, -- 人工规则；置信度:高
    r.TestResultFlag AS LABTEST_RESULT_STATUS, -- 人工规则；置信度:高
    r.TestResultFlag AS LABTEST_RESULT_STATUS_NO, -- 人工规则；置信度:高
    r.TestResultFlag AS LABTEST_RESULT_STATUS_NAME, -- 人工规则；置信度:高
    lt.TestMethod AS LAB_EXAM_METHOD_CODE, -- 人工规则；置信度:高
    lt.TestMethod AS LAB_EXAM_METHOD_NO, -- 人工规则；置信度:高
    lt.TestMethod AS LAB_EXAM_METHOD_NAME, -- 人工规则；置信度:高
    r.RefRange AS CRITICAL_VALUE, -- 人工规则；置信度:高
    NULL AS CRITICAL_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS CV_REPORT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS INFECTIOUS_DISEASE_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    dt.OrderPrt AS PRINT_SERIAL_NUMBER, -- 人工规则；置信度:高
    dt.OrderPrt AS PRINT_GROUP_NUMBER, -- 人工规则；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.CReport] r
LEFT JOIN [PLab.COrderAcpt] oa ON 1 = 1 -- TODO: 补充 PLab.COrderAcpt 与 PLab.CReport 的业务关联条件
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.CReport 的业务关联条件
LEFT JOIN [PTangible.CLabDeviceTest] dt ON 1 = 1 -- TODO: 补充 PTangible.CLabDeviceTest 与 PLab.CReport 的业务关联条件
LEFT JOIN [PClinic.ClabTest] lt ON 1 = 1 -- TODO: 补充 PClinic.ClabTest 与 PLab.CReport 的业务关联条件
;

-- MEDTECH_LIS_REPORT_EXT（检验报告扩展信息）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    NULL AS MEDTECH_RPT_EXT_ID, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS MEDTECH_RPT_EXT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    COALESCE(oa.TestSN, o.Barcode, o.ExtID) AS MEDTECH_RPT_ID, -- 报告主键规则；置信度:中；目标说明允许复合构成；当前以核收流水/条码/外部医嘱号兜底
    COALESCE(oa.TestSN, o.ExtID, o.Barcode) AS MEDTECH_RPT_NO, -- 报告单号规则；置信度:中
    'LIS' AS MEDTECH_RPT_TYPE_NO, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    NULL AS LABTEST_EXTENSION_TYPE_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS LABTEST_EXTENSION_TYPE_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS LABTEST_EXTENSION_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS LABTEST_EXTENSION_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS LABTEST_EXTENSION_DESC, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS LABTEST_EXTENSION_OBJ_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS LABTEST_EXTENSION_OBJ, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS SEQ_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.COrderAcpt] oa
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.COrderAcpt 的业务关联条件
;

-- MEDTECH_MIS_REPORT（微生物医技报告）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    COALESCE(oa.TestSN, o.Barcode, o.ExtID) AS MEDTECH_RPT_ID, -- 报告主键规则；置信度:中；目标说明允许复合构成；当前以核收流水/条码/外部医嘱号兜底
    COALESCE(oa.TestSN, o.ExtID, o.Barcode) AS MEDTECH_RPT_NO, -- 报告单号规则；置信度:中
    o.TestsOrdered AS MEDTECH_RPT_TITLE, -- 人工规则；置信度:高
    o.TestsNote AS MEDTECH_RPT_TITLE_INFO, -- 人工规则；置信度:高
    o.TestsNote AS MEDTECH_RPT_DESC, -- 人工规则；置信度:高
    'MIS' AS MEDTECH_RPT_TYPE_ID, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    'MIS' AS MEDTECH_RPT_TYPE_NO, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    '微生物报告' AS MEDTECH_RPT_TYPE_NAME, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    CONCAT(r.ReportDate, ' ', r.ReportTime) AS REPORT_AT, -- 时间组合规则；置信度:中
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    NULL AS ENCOUNTER_TYPE_CODE, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENC_REG_SEQ_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    o.MRN AS MRN, -- 人工规则；置信度:高
    o.PtName AS FULL_NAME, -- 人工规则；置信度:高
    o.PtGender AS GENDER_CODE, -- 人工规则；置信度:高
    o.PtGender AS GENDER_NO, -- 人工规则；置信度:高
    o.PtGender AS GENDER_NAME, -- 人工规则；置信度:高
    o.PtAge AS AGE, -- 人工规则；置信度:高
    NULL AS IDCARD_TYPE_CODE, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS IDCARD_TYPE_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS IDCARD_TYPE_NAME, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    NULL AS IDCARD_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    o.ExtIDDept AS DEPT_ID, -- 人工规则；置信度:高
    o.ExtIDDept AS DEPT_NO, -- 人工规则；置信度:高
    o.OrderDept AS DEPT_NAME, -- 人工规则；置信度:高
    o.WardRoom AS WARD_ID, -- 人工规则；置信度:高
    o.WardRoom AS WARD_NO, -- 人工规则；置信度:高
    o.WardRoom AS WARD_NAME, -- 人工规则；置信度:高
    o.WardRoom AS BED_ID, -- 人工规则；置信度:高
    o.WardRoom AS BED_NO, -- 人工规则；置信度:高
    o.Diagnosis AS DX_NAME, -- 人工规则；置信度:高
    o.TestsNote AS CLINICAL_SUMMARY, -- 人工规则；置信度:高
    o.TestsOrdered AS EXAM_PURPOSE, -- 人工规则；置信度:高
    COALESCE(oa.Barcode, o.Barcode) AS LABTEST_BARCODE_NO, -- 条码规则；置信度:高
    o.Specimen AS SPECI_NO, -- 人工规则；置信度:高
    o.Specimen AS SPECI_NAME, -- 人工规则；置信度:高
    o.SampleNote AS SPECI_TEXT, -- 人工规则；置信度:高
    o.DtSample AS SAMPLED_AT, -- 人工规则；置信度:高
    o.DtSendSample AS SUBMITTED_AT, -- 人工规则；置信度:高
    COALESCE(oa.DtCreated, CONCAT(oa.AcptDate, ' ', oa.AcptTime)) AS RECEIVE_AT, -- 核收时间规则；置信度:中
    o.ExtIDDoc AS REQ_DOCTOR_BY, -- 人工规则；置信度:高
    o.ExtIDDoc AS REQ_DOCTOR_BY_NO, -- 人工规则；置信度:高
    o.OrderDoc AS REQ_DOCTOR_BY_NAME, -- 人工规则；置信度:高
    CONCAT(o.OrderDate, ' ', o.OrderTime) AS REQ_AT, -- 申请时间组合规则；置信度:高
    o.ProcessLab AS EXEC_DEPT_ID, -- 人工规则；置信度:高
    o.ProcessLab AS EXEC_DEPT_NO, -- 人工规则；置信度:高
    o.ProcessLab AS EXEC_DEPT_NAME, -- 人工规则；置信度:高
    oa.TechTest AS INSPECTION_OPERATOR_ID, -- 人工规则；置信度:高
    oa.TechTest AS INSPECTION_BY_NO, -- 人工规则；置信度:高
    oa.TechTest AS INSPECTION_BY_NAME, -- 人工规则；置信度:高
    oa.DtCreated AS INSPECTION_AT, -- 人工规则；置信度:高
    oa.TechValid AS CHECK_OPERATOR_ID, -- 人工规则；置信度:高
    oa.TechValid AS CHECK_BY_NO, -- 人工规则；置信度:高
    oa.TechValid AS CHECK_BY_NAME, -- 人工规则；置信度:高
    oa.DtValidate AS CHECK_OPERATOR_AT, -- 人工规则；置信度:高
    oa.RptReader AS EVALUATION_OPERATOR_ID, -- 人工规则；置信度:高
    oa.RptReader AS EVALUATION_BY_NO, -- 人工规则；置信度:高
    oa.RptReader AS EVALUATION_BY_NAME, -- 人工规则；置信度:高
    CONCAT(r.ReportDate, ' ', r.ReportTime) AS EVALUATION_AT, -- 报告时间规则；置信度:中
    r.KeepResult AS EVALUATION_CONTENT, -- 人工规则；置信度:高
    NULL AS INFECTIOUS_DISEASE_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS CRITICAL_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS CV_REPORT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    oa.Status AS MEDTECH_RPT_STATUS, -- 人工规则；置信度:高
    oa.Status AS MEDTECH_RPT_STATUS_NO, -- 人工规则；置信度:高
    oa.Status AS MEDTECH_RPT_STATUS_NAME, -- 人工规则；置信度:高
    o.TestsNote AS MEMO, -- 人工规则；置信度:高
    NULL AS CA_AT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS CA_SIGN_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS MEDTECH_RPT_RECEIVE_AT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    dev.ReportFile AS EXAM_RPT_LIST, -- 人工规则；置信度:高
    dev.ReportFile AS IMAGE_FTP_ADDRESS, -- 人工规则；置信度:高
    o.ExtID AS CLIN_REQ_NO, -- 人工规则；置信度:高
    o.ExtID AS CLIN_ORDER_NO, -- 人工规则；置信度:高
    o.OrdLabs AS CLIN_ORDER_ITEM_NO, -- 人工规则；置信度:高
    o.ExtIDDoc AS CLI_ORDER_REQ_BY_NO, -- 人工规则；置信度:高
    o.OrderDoc AS CLI_ORDER_REQ_BY_NAME, -- 人工规则；置信度:高
    CONCAT(o.OrderDate, ' ', o.OrderTime) AS CLI_ORDER_REQ_AT, -- 申请时间组合规则；置信度:高
    CONCAT(r.ReportDate, ' ', r.ReportTime) AS PUBLISH_AT, -- 报告时间规则；置信度:中
    oa.RptReader AS PUBLISHER_BY, -- 人工规则；置信度:高
    oa.RptReader AS PUBLISHER_BY_NO, -- 人工规则；置信度:高
    oa.RptReader AS PUBLISHER_BY_NAME, -- 人工规则；置信度:高
    NULL AS RPT_CORRECT_FLAG, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    oa.DtValidate AS APPROVE_AT, -- 人工规则；置信度:高
    o.IsCharged AS CHARGE_FLAG, -- 人工规则；置信度:高
    NULL AS HOSPITAL_AREA_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.COrderAcpt] oa
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.COrderAcpt 的业务关联条件
LEFT JOIN [PLab.CReport] r ON 1 = 1 -- TODO: 补充 PLab.CReport 与 PLab.COrderAcpt 的业务关联条件
LEFT JOIN [PTangible.CLabDevice] dev ON 1 = 1 -- TODO: 补充 PTangible.CLabDevice 与 PLab.COrderAcpt 的业务关联条件
;

-- MEDTECH_MIS_REPORT_RESULT（微生物医技报告结果）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    CONCAT_WS('_', COALESCE(oa.TestSN, o.Barcode, o.ExtID), r.TestItem) AS MEDTECH_RPT_RESULT_ID, -- 结果主键规则；置信度:中；源报告项未见独立明细 ID，使用报告单号+检验项目构造
    r.TestItem AS MEDTECH_RPT_RESULT_NO, -- 人工规则；置信度:高
    COALESCE(oa.TestSN, o.Barcode, o.ExtID) AS MEDTECH_RPT_ID, -- 报告主键规则；置信度:中；目标说明允许复合构成；当前以核收流水/条码/外部医嘱号兜底
    COALESCE(oa.TestSN, o.ExtID, o.Barcode) AS MEDTECH_RPT_NO, -- 报告单号规则；置信度:中
    'MIS' AS MEDTECH_RPT_TYPE_NO, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    NULL AS MIS_RPT_TYPE_CODE, -- 未匹配；置信度:低；源结构未见微生物报告分类字段
    NULL AS MIS_RPT_TYPE_NO, -- 未匹配；置信度:低；源结构未见微生物报告分类字段
    NULL AS MIS_RPT_TYPE_NAME, -- 未匹配；置信度:低；源结构未见微生物报告分类字段
    lt.TestMethod AS MIS_TEST_METHOD_CODE, -- 人工规则；置信度:高
    lt.TestMethod AS MIS_TEST_METHOD_NO, -- 人工规则；置信度:高
    lt.TestMethod AS MIS_TEST_METHOD_NAME, -- 人工规则；置信度:高
    r.TestResultFlag AS RESULT_FLAG, -- 人工规则；置信度:高
    r.TestResult AS MIS_CULTURE_RESULT, -- 人工规则；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.CReport] r
LEFT JOIN [PLab.COrderAcpt] oa ON 1 = 1 -- TODO: 补充 PLab.COrderAcpt 与 PLab.CReport 的业务关联条件
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.CReport 的业务关联条件
LEFT JOIN [PClinic.ClabTest] lt ON 1 = 1 -- TODO: 补充 PClinic.ClabTest 与 PLab.CReport 的业务关联条件
;

-- MEDTECH_MIS_REPORT_AUT_RESULT（微生物医技报告鉴定结果）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    CONCAT_WS('_', COALESCE(oa.TestSN, o.Barcode, o.ExtID), r.TestItem) AS MIS_RPT_AUT_RESULT_ID, -- 鉴定结果主键兜底；置信度:低；源结构未见细菌/鉴定专表，以报告项目兜底，需微生物接口表补充后复核
    CONCAT_WS('_', COALESCE(oa.TestSN, o.Barcode, o.ExtID), r.TestItem) AS MIS_RPT_AUT_RESULT_NO, -- 鉴定结果主键兜底；置信度:低；源结构未见细菌/鉴定专表，以报告项目兜底，需微生物接口表补充后复核
    COALESCE(oa.TestSN, o.Barcode, o.ExtID) AS MEDTECH_RPT_ID, -- 报告主键规则；置信度:中；目标说明允许复合构成；当前以核收流水/条码/外部医嘱号兜底
    COALESCE(oa.TestSN, o.ExtID, o.Barcode) AS MEDTECH_RPT_NO, -- 报告单号规则；置信度:中
    CONCAT_WS('_', COALESCE(oa.TestSN, o.Barcode, o.ExtID), r.TestItem) AS MEDTECH_RPT_RESULT_ID, -- 结果主键规则；置信度:中；源报告项未见独立明细 ID，使用报告单号+检验项目构造
    'MIS' AS MEDTECH_RPT_TYPE_NO, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    r.TestItem AS MEDTECH_RPT_RESULT_NO, -- 人工规则；置信度:高
    NULL AS BACTERIA_ID, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    NULL AS BACTERIA_CODE, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    NULL AS BACTERIA_NO, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    r.TestResult AS BACTERIA_ABBREV_ENG_NAME, -- 人工规则；置信度:高
    r.TestResult AS BACTERIA_ENG_NAME, -- 人工规则；置信度:高
    r.TestResult AS BACTERIA_NAME, -- 人工规则；置信度:高
    NULL AS RPT_RESULT_AT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS MULTI_DRUG_RESISTANT_FLAG, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    NULL AS MULTIPLE_RESISTANT_CODE, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    NULL AS MULTIPLE_RESISTANT_NO, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    r.TestResult AS MULTIPLE_RESISTANT_NAME, -- 人工规则；置信度:高
    NULL AS BACTERIAL_QUANTITY_LEVEL, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    NULL AS COLONY_COUNT_DESC, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    r.TestResult AS BACTERIA_EVALUATION, -- 人工规则；置信度:高
    r.TestResult AS BACTERIA_MEMO, -- 人工规则；置信度:高
    NULL AS DRUG_RSS_MECH_DESC, -- 未匹配；置信度:低；源结构未见独立细菌鉴定字段，需补充微生物明细表
    r.KeepResult AS EVALUATION_CONTENT, -- 人工规则；置信度:高
    NULL AS INFECTIOUS_DISEASE_RPT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    o.IsCharged AS CHARGE_FLAG, -- 人工规则；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.CReport] r
LEFT JOIN [PLab.COrderAcpt] oa ON 1 = 1 -- TODO: 补充 PLab.COrderAcpt 与 PLab.CReport 的业务关联条件
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.CReport 的业务关联条件
;

-- MEDTECH_MIS_DRUG_SENS_RESULT（微生物药敏结果）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    CONCAT_WS('_', COALESCE(oa.TestSN, o.Barcode, o.ExtID), r.TestItem) AS DRUG_SENS_RESULT_ID, -- 药敏主键兜底；置信度:低；源结构未见药敏专表，以报告项目兜底，需药敏接口表补充后复核
    CONCAT_WS('_', COALESCE(oa.TestSN, o.Barcode, o.ExtID), r.TestItem) AS DRUG_SENS_RESULT_NO, -- 药敏主键兜底；置信度:低；源结构未见药敏专表，以报告项目兜底，需药敏接口表补充后复核
    NULL AS MIS_RPT_AUT_RESULT_ID, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS MIS_RPT_AUT_RESULT_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    r.TestItem AS ANTIBIOTIC_CODE, -- 人工规则；置信度:高
    r.TestItem AS ANTIBIOTIC_NO, -- 人工规则；置信度:高
    r.TestName AS ANTIBIOTIC_NAME, -- 人工规则；置信度:高
    r.TestName AS ANTIBIOTIC_ABBR, -- 人工规则；置信度:高
    r.TestResult AS AST_RESULT, -- 人工规则；置信度:高
    r.TestResult AS AST_RESULT2, -- 人工规则；置信度:高
    r.RefRange AS AST_REF_VALUE, -- 人工规则；置信度:高
    r.ValueUnit AS AST_UNIT, -- 人工规则；置信度:高
    lt.TestMethod AS DRUG_SENS_METHOD_CODE, -- 人工规则；置信度:高
    lt.TestMethod AS DRUG_SENS_METHOD_NO, -- 人工规则；置信度:高
    lt.TestMethod AS DRUG_SENS_METHOD_NAME, -- 人工规则；置信度:高
    lt.TestMethod AS DRUG_SENS_METHOD_ABBR, -- 人工规则；置信度:高
    CONCAT(r.ReportDate, ' ', r.ReportTime) AS DRUG_SENS_RESULT_AT, -- 药敏时间兜底；置信度:低；源结构未见药敏结果时间，暂用报告时间
    r.TestResultFlag AS DRUG_SENS_RESULT_CODE, -- 人工规则；置信度:高
    r.TestResultFlag AS RESULT_NO, -- 人工规则；置信度:高
    r.TestResultFlag AS RESULT_NAME, -- 人工规则；置信度:高
    r.TestResult AS AST_RESULT2_NO, -- 人工规则；置信度:高
    r.TestResult AS AST_RESULT2_NAME, -- 人工规则；置信度:高
    o.IsCharged AS CHARGE_FLAG, -- 人工规则；置信度:高
    NULL AS SEQ_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段，建议接字典/业务维表补充
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.CReport] r
LEFT JOIN [PLab.COrderAcpt] oa ON 1 = 1 -- TODO: 补充 PLab.COrderAcpt 与 PLab.CReport 的业务关联条件
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.CReport 的业务关联条件
LEFT JOIN [PClinic.ClabTest] lt ON 1 = 1 -- TODO: 补充 PClinic.ClabTest 与 PLab.CReport 的业务关联条件
;

-- MEDTECH_LAB_RPT_X_CLIN_ORDER（实验室报告与医嘱对应关系）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    COALESCE(oa.TestSN, o.Barcode, o.ExtID) AS MEDTECH_RPT_ID, -- 报告主键规则；置信度:中；目标说明允许复合构成；当前以核收流水/条码/外部医嘱号兜底
    'LIS' AS MEDTECH_RPT_TYPE_NO, -- 常量规则；置信度:中；按目标表区分 LIS/MIS 报告类别
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    o.OrdLabs AS CLIN_ORDER_ITEM_NO, -- 人工规则；置信度:高
    o.ExtID AS CLIN_ORDER_NO, -- 人工规则；置信度:高
    o.ExtID AS CLIN_REQ_NO, -- 人工规则；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.COrderAcpt] oa
LEFT JOIN [PLab.COrder] o ON 1 = 1 -- TODO: 补充 PLab.COrder 与 PLab.COrderAcpt 的业务关联条件
;

-- MEDTECH_LIS_REQ_ITEM（医技检验申请项目）
-- 说明：JOIN 条件需结合实际 Cache 持久化表/对象引用补齐；字段映射依据源数据字典生成。
SELECT
    COALESCE(cl.TheLabTest, o.OrdLabs, o.ExtID) AS REQ_ITEM_ID, -- 申请项目主键规则；置信度:中
    o.ExtID AS MEDTECH_LIS_REQ_ID, -- 人工规则；置信度:高
    o.ExtID AS ENCOUNTER_ID, -- 人工规则；置信度:高
    NULL AS ENCOUNTER_TYPE_CODE, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构未见明确就诊类型字段，可由外部医嘱来源或登记信息补充
    NULL AS ENC_REG_SEQ_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    o.ExtIDPat AS PERSON_ID, -- 人工规则；置信度:高
    o.PtName AS FULL_NAME, -- 人工规则；置信度:高
    o.MRN AS MRN, -- 人工规则；置信度:高
    NULL AS NEWBORN_NO, -- 未匹配；置信度:低；源结构未见患者证件/登记流水字段
    o.ExtID AS HIS_REQ_NO, -- 人工规则；置信度:高
    o.Barcode AS MEDTECH_LIS_REQ_NO, -- 人工规则；置信度:高
    CONCAT(o.OrderDate, ' ', o.OrderTime) AS REQ_AT, -- 申请时间组合规则；置信度:高
    o.ExtIDDept AS REQ_DEPT_CODE, -- 人工规则；置信度:高
    o.ExtIDDept AS REQ_DEPT_NO, -- 人工规则；置信度:高
    o.OrderDept AS REQ_DEPT_NAME, -- 人工规则；置信度:高
    o.WardRoom AS REQ_WARD_CODE, -- 人工规则；置信度:高
    o.WardRoom AS REQ_WARD_NO, -- 人工规则；置信度:高
    o.WardRoom AS REQ_WARD_NAME, -- 人工规则；置信度:高
    o.ExtIDDoc AS REQ_DOCTOR_BY, -- 人工规则；置信度:高
    o.ExtIDDoc AS REQ_DOCTOR_BY_NO, -- 人工规则；置信度:高
    o.OrderDoc AS REQ_DOCTOR_BY_NAME, -- 人工规则；置信度:高
    cl.OrdType AS ITEM_TYPE_CODE, -- 人工规则；置信度:高
    COALESCE(lt.Code, ord.ExtID, cl.TheLabTest) AS ITEM_CODE, -- 申请项目代码规则；置信度:中
    COALESCE(lt.Code, ord.ExtID, cl.TheLabTest) AS ITEM_NO, -- 申请项目编码规则；置信度:中
    COALESCE(lt.Name, ord.Name, o.TestsOrdered) AS ITEM_NAME, -- 申请项目名称规则；置信度:中
    1 AS ITEM_QTY, -- 常量规则；置信度:中；源结构未见数量，默认单项目数量 1
    NULL AS ITEM_UNIT, -- 未匹配；置信度:低；源结构未见申请项目单位
    o.Priority AS URGENT_FLAG, -- 人工规则；置信度:高
    o.Status AS CURRENT_STATUS, -- 人工规则；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；机构/系统 SOID 需由任务参数或维表补充
    0 AS IS_DEL, -- 默认值规则；置信度:高
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值规则；置信度:中
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值规则；置信度:中
FROM [PLab.COrder] o
LEFT JOIN [PClinic.CordLab] cl ON 1 = 1 -- TODO: 补充 PClinic.CordLab 与 PLab.COrder 的业务关联条件
LEFT JOIN [PClinic.ClabTest] lt ON 1 = 1 -- TODO: 补充 PClinic.ClabTest 与 PLab.COrder 的业务关联条件
LEFT JOIN [PClinic.AOrderable] ord ON 1 = 1 -- TODO: 补充 PClinic.AOrderable 与 PLab.COrder 的业务关联条件
;
