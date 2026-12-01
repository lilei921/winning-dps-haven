--- TARGET_TABLE: medtech_ris_report ---
-- MEDTECH_RIS_REPORT（检查医技报告）
-- 映射率：94.4%（已匹配 119/126，未匹配 7；高 18，中 72，低 36）
-- 主源表：[VisionCenter].[dbo].[PatientCheckInfo] p
-- 候选源表：PatientCheckInfo, ReportImage, doctor_info_dict, department_dict, EXAM_ITEM_DICT
-- 增量字段：COALESCE(p.approvedate, p.report_time, p.register_time) BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：报告头与结果共用 record_id + registerreportcode；图片视图使用 RegID + reportID 对齐同一报告。
-- 表关联：当前各段主源对象已完成所需汇总，无额外无依据关联。
SELECT
    COALESCE(NULLIF(p.record_id, ''), p.SERVERCODE + p.MAIN_KEY) + '-' + COALESCE(NULLIF(p.registerreportcode, ''), p.SERVERCODE + p.MAIN_KEY) AS medtech_rpt_id, -- 检查登记号与报告号组合为稳定主键；置信度:高
    COALESCE(NULLIF(p.registerreportcode, ''), p.SERVERCODE + p.MAIN_KEY) AS medtech_rpt_no, -- 检查报告号；置信度:高
    COALESCE(NULLIF(p.examname, ''), NULLIF(p.exam_item_name, ''), '检查报告') AS medtech_rpt_title, -- 检查项目名称；置信度:中
    NULLIF(p.exam_class_name, '') AS medtech_rpt_title_info, -- 检查类别补充信息；置信度:中
    NULLIF(p.examdesc, '') AS medtech_rpt_desc, -- 检查所见作为报告说明；置信度:中
    'RIS' AS medtech_rpt_type_id, -- RIS 报告类别常量；置信度:中
    'RIS' AS medtech_rpt_type_no, -- RIS 报告类别常量；置信度:中
    '检查' AS medtech_rpt_type_name, -- RIS 报告类别名称；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS report_at, -- 审批、报告、登记时间回退；置信度:高
    COALESCE(NULLIF(p.patient_id, ''), NULLIF(p.identity_id, ''), NULLIF(p.clinic_id, ''), NULLIF(p.check_number, '')) AS person_id, -- 患者标识按患者号、证件号、就诊号、检查号回退；置信度:中
    CASE WHEN p.patient_source_code = 2 OR p.patient_source_name = '住院' THEN 'ZY-' WHEN p.patient_source_code = 1 OR p.patient_source_name = '门诊' THEN 'MZ-' WHEN p.patient_source_code = 4 OR p.patient_source_name = '体检' THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.clinic_id, ''), NULLIF(p.check_number, ''), p.SERVERCODE + p.MAIN_KEY) AS encounter_id, -- 患者来源与就诊号组合；置信度:中
    CONVERT(varchar(64), ISNULL(p.patient_source_code, 0)) AS encounter_type_code, -- 患者来源代码；置信度:中
    CONVERT(varchar(64), ISNULL(p.patient_source_code, 0)) AS encounter_type_no, -- 患者来源代码；置信度:中
    COALESCE(NULLIF(p.patient_source_name, ''), CASE p.patient_source_code WHEN 1 THEN '门诊' WHEN 2 THEN '住院' WHEN 4 THEN '体检' ELSE '其他' END) AS encounter_type_name, -- 患者来源名称；置信度:中
    NULLIF(p.clinic_id, '') AS enc_reg_seq_no, -- 就诊登记流水；置信度:中
    NULL AS newborn_no, -- 源结构无可确认字段；置信度:低
    COALESCE(NULLIF(p.clinic_id, ''), NULLIF(p.patient_id, ''), NULLIF(p.check_number, ''), p.SERVERCODE + p.MAIN_KEY) AS mrn, -- 门诊/住院病历号回退；置信度:中
    p.name AS full_name, -- 患者姓名；置信度:高
    CASE p.gender WHEN '男' THEN '1' WHEN '女' THEN '2' ELSE '0' END AS gender_code, -- 性别枚举转换；置信度:中
    CASE p.gender WHEN '男' THEN '1' WHEN '女' THEN '2' ELSE '0' END AS gender_no, -- 性别枚举转换；置信度:中
    COALESCE(NULLIF(p.gender, ''), '未知') AS gender_name, -- 源性别名称；置信度:中
    CONVERT(varchar(16), p.age) AS age, -- 患者年龄；置信度:高
    CASE WHEN NULLIF(p.identity_id, '') IS NULL THEN NULL ELSE '01' END AS idcard_type_code, -- 有证件号时按居民身份证；置信度:低
    CASE WHEN NULLIF(p.identity_id, '') IS NULL THEN NULL ELSE '01' END AS idcard_type_no, -- 有证件号时按居民身份证；置信度:低
    CASE WHEN NULLIF(p.identity_id, '') IS NULL THEN NULL ELSE '居民身份证' END AS idcard_type_name, -- 有证件号时按居民身份证；置信度:低
    NULLIF(p.identity_id, '') AS idcard_no, -- 患者证件号；置信度:高
    NULLIF(p.dept_code, '') AS dept_id, -- 申请科室标识；置信度:中
    NULLIF(p.dept_code, '') AS dept_no, -- 申请科室编码；置信度:高
    NULLIF(p.dept_name, '') AS dept_name, -- 申请科室名称；置信度:高
    NULLIF(p.patienthousecode, '') AS ward_id, -- 病区标识；置信度:中
    NULLIF(p.patienthousecode, '') AS ward_no, -- 病区编码；置信度:中
    NULLIF(p.patienthousename, '') AS ward_name, -- 病区名称；置信度:中
    NULLIF(p.bed_no, '') AS bed_id, -- 床号作为床位标识；置信度:中
    NULLIF(p.bed_no, '') AS bed_no, -- 床号；置信度:高
    COALESCE(NULLIF(p.beddiagnosis, ''), NULLIF(p.examdiagnosis, '')) AS dx_name, -- 临床/检查诊断；置信度:中
    NULLIF(p.beddiagnosis, '') AS clinical_summary, -- 临床诊断摘要；置信度:中
    COALESCE(NULLIF(p.examname, ''), NULLIF(p.exam_item_name, '')) AS exam_purpose, -- 检查项目作为检查目的；置信度:中
    CASE WHEN p.SERVERCODE = 'J' THEN COALESCE(NULLIF(p.exam_item_name, ''), NULLIF(p.exam_class_name, '')) END AS pathology_type_desc, -- 病理系统检查类别；置信度:中
    CASE WHEN p.specimens_num IS NULL THEN NULL ELSE CONVERT(varchar(64), p.specimens_num) END AS speci_no, -- 标本序号；置信度:中
    NULLIF(p.specimens_name, '') AS speci_name, -- 标本名称；置信度:高
    NULLIF(p.specimens_examdesc, '') AS speci_text, -- 标本说明；置信度:高
    COALESCE(NULLIF(p.senddoctor_code, ''), '') AS req_doctor_by, -- 申请医生代码；置信度:中
    COALESCE(NULLIF(p.senddoctor_code, ''), '') AS req_doctor_by_no, -- 申请医生编码；置信度:中
    COALESCE(NULLIF(p.senddoctor_name, ''), '') AS req_doctor_by_name, -- 申请医生姓名；置信度:中
    p.register_time AS req_at, -- 检查登记/申请时间；置信度:中
    COALESCE(NULLIF(p.areaCode, ''), p.SERVERCODE) AS exec_dept_id, -- 执行科室/检查系统编码；置信度:低
    COALESCE(NULLIF(p.areaCode, ''), p.SERVERCODE) AS exec_dept_no, -- 执行科室/检查系统编码；置信度:低
    COALESCE(NULLIF(p.areaName, ''), NULLIF(p.servername, ''), '检查科室') AS exec_dept_name, -- 执行科室名称；置信度:低
    COALESCE(NULLIF(p.makercode, ''), NULLIF(p.doctor_code, '')) AS inspection_operator_id, -- 检查医生标识；置信度:中
    COALESCE(NULLIF(p.makercode, ''), NULLIF(p.doctor_code, ''), '') AS inspection_by_no, -- 检查医生编码；置信度:中
    COALESCE(NULLIF(p.makername, ''), NULLIF(p.doctor_name, ''), '') AS inspection_by_name, -- 检查医生姓名；置信度:中
    COALESCE(p.photo_date, p.Arrival_time, p.register_time) AS inspection_at, -- 检查时间回退；置信度:中
    COALESCE(NULLIF(p.UpdatePeople, ''), NULLIF(p.approvepeople, '')) AS check_operator_id, -- 审核人员标识；置信度:低
    COALESCE(NULLIF(p.UpdatePeople, ''), NULLIF(p.approvepeople, ''), '') AS check_by_no, -- 审核人员编码；置信度:低
    COALESCE(NULLIF(p.approvepeople, ''), '') AS check_by_name, -- 审核人员姓名；置信度:中
    COALESCE(p.approvedate, p.report_time) AS check_operator_at, -- 审核时间；置信度:高
    COALESCE(NULLIF(p.doctor_code, ''), NULLIF(p.doctor_name, '')) AS evaluation_operator_id, -- 报告医生标识；置信度:中
    COALESCE(NULLIF(p.doctor_code, ''), NULLIF(p.doctor_name, ''), '') AS evaluation_by_no, -- 报告医生编码；置信度:中
    COALESCE(NULLIF(p.doctor_name, ''), '') AS evaluation_by_name, -- 报告医生姓名；置信度:中
    COALESCE(p.report_time, p.approvedate, p.register_time) AS evaluation_at, -- 报告评价时间；置信度:中
    NULLIF(p.examdiagnosis, '') AS evaluation_content, -- 检查诊断/评价内容；置信度:高
    NULL AS infectious_disease_rpt_info, -- 源结构无可确认字段；置信度:低
    '0' AS infectious_disease_flag, -- 源端无传染病标志，默认否；置信度:低
    NULL AS infectious_disease_rpt_no, -- 源结构无可确认字段；置信度:低
    NULLIF(p.CriticalID, '') AS critical_code, -- 危急值源标识；置信度:中
    CASE WHEN NULLIF(p.CriticalID, '') IS NULL THEN '0' ELSE '1' END AS critical_flag, -- 根据危急值标识判断；置信度:中
    NULLIF(p.CriticalID, '') AS cv_report_id, -- 危急值报告标识；置信度:中
    NULLIF(p.CriticalID, '') AS cv_report_no, -- 危急值报告号；置信度:中
    CASE WHEN NULLIF(p.CriticalID, '') IS NULL THEN NULL ELSE COALESCE(p.approvedate, p.report_time) END AS cv_report_es, -- 危急值报告时间；置信度:低
    NULL AS color_level_no, -- 源结构无可确认字段；置信度:低
    CASE WHEN p.approvedate IS NOT NULL OR ISNULL(p.savereport, 0) = 1 THEN '2' ELSE '1' END AS medtech_rpt_status, -- 报告审核/保存状态；置信度:中
    CASE WHEN p.approvedate IS NOT NULL OR ISNULL(p.savereport, 0) = 1 THEN '2' ELSE '1' END AS medtech_rpt_status_no, -- 报告审核/保存状态；置信度:中
    CASE WHEN p.approvedate IS NOT NULL OR ISNULL(p.savereport, 0) = 1 THEN '已审核' ELSE '登记' END AS medtech_rpt_status_name, -- 报告审核/保存状态；置信度:中
    COALESCE(NULLIF(p.examname, ''), NULLIF(p.exam_item_name, '')) AS medtech_rpt_name, -- 报告名称；置信度:中
    COALESCE(NULLIF(p.remark, ''), NULLIF(p.memo, '')) AS memo, -- 报告备注；置信度:中
    NULL AS ca_info, -- 源结构无可确认字段；置信度:低
    NULL AS ca_at, -- 源结构无可确认字段；置信度:低
    COALESCE(p.approvedate, p.report_time) AS medtech_rpt_receive_at, -- 报告可领取时间；置信度:低
    NULLIF(p.ReportImg, '') AS exam_rpt_list, -- 检查报告图片集合；置信度:中
    COALESCE(NULLIF(p.ReportImg, ''), '') AS image_ftp_address, -- 检查报告图片/原始报告地址；置信度:低
    NULLIF(p.ApplySheetID, '') AS cli_order_requisition_no, -- 临床申请单号；置信度:高
    NULLIF(p.ApplySheetID, '') AS clin_req_no, -- 电子申请单号；置信度:高
    COALESCE(NULLIF(p.MAIN_KEY, ''), NULLIF(p.check_number, '')) AS clin_order_no, -- 医嘱/检查流水号；置信度:中
    NULLIF(p.exam_item_code, '') AS clin_order_item_no, -- 检查项目编码；置信度:中
    NULLIF(p.senddoctor_code, '') AS cli_order_req_by_no, -- 临床申请人编码；置信度:中
    NULLIF(p.senddoctor_name, '') AS cli_order_req_by_name, -- 临床申请人姓名；置信度:中
    COALESCE(p.register_time, p.report_time) AS cli_order_req_at, -- 临床申请时间回退；置信度:中
    NULLIF(p.record_id, '') AS exam_ext_no, -- 外部检查号；置信度:中
    COALESCE(NULLIF(p.examname, ''), NULLIF(p.exam_item_name, '')) AS exam_ext_name, -- 外部检查名称；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS public_at, -- 报告发布时间；置信度:中
    NULLIF(p.approvepeople, '') AS publisher_by, -- 发布医生标识；置信度:中
    NULLIF(p.approvepeople, '') AS publisher_by_no, -- 发布医生编码；置信度:低
    NULLIF(p.approvepeople, '') AS publisher_by_name, -- 发布医生姓名；置信度:中
    p.approvedate AS approve_at, -- 报告批准时间；置信度:高
    CASE WHEN p.flag LIKE '%急%' THEN '1' ELSE '0' END AS urgent_flag, -- 源标志中的加急信息；置信度:低
    p.Arrival_time AS sign_at, -- 患者签到/到达时间；置信度:中
    '0' AS qc_pass_flag, -- 源端无 QC 完成标志，默认否；置信度:低
    '0' AS qc_result_no, -- 源端无 QC 规范标志，默认否；置信度:低
    CASE WHEN p.SERVERCODE IN ('A','B') THEN '1' ELSE '0' END AS rads_check_flag, -- 影像系统代码判断；置信度:低
    '0' AS image_art_flag, -- 源端无伪影标志，默认否；置信度:低
    '0' AS pl_mri_rpt_flag, -- 源端无前列腺 MRI 专项标志，默认否；置信度:低
    '0' AS pi_rads_risk_assess_flag, -- 源端无 PI-RADS 标志，默认否；置信度:低
    '0' AS mg_rpt_flag, -- 源端无钼靶专项标志，默认否；置信度:低
    '0' AS bi_rads_risk_assess_flag, -- 源端无 BI-RADS 标志，默认否；置信度:低
    CASE WHEN p.examname LIKE '%增强%' AND p.examname LIKE '%CT%' THEN '1' ELSE '0' END AS ce_ct_flag, -- 检查名称判断增强 CT；置信度:低
    '0' AS ce_ct_cme_flag, -- 源端无造影剂外渗标志，默认否；置信度:低
    NULLIF(p.dev_code, '') AS device_no, -- 检查设备编码；置信度:高
    NULLIF(p.Dev_Name, '') AS device_name, -- 检查设备名称；置信度:高
    CASE WHEN ISNULL(p.PrintFlag, 0) = 1 THEN 1 ELSE 0 END AS printed_count, -- 打印标志折算打印次数；置信度:低
    CASE WHEN ISNULL(p.ExamResult, 0) = 1 OR p.ExamResultdetail LIKE '%阳%' THEN '1' ELSE '0' END AS postive_flag, -- 检查结果阳性判断；置信度:低
    NULL AS tumor_flag, -- 源结构无可确认字段；置信度:低
    CASE WHEN ISNULL(p.payflag, 0) = 1 OR ISNULL(p.paycount, 0) > 0 THEN '1' ELSE '0' END AS charge_flag, -- 缴费标志/金额判断；置信度:中
    NULLIF(p.areaCode, '') AS hospital_area_no, -- 院区代码；置信度:中
    '0' AS hospital_soid, -- 无机构 SOID 源字段，使用平台默认值；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，使用平台默认值；置信度:低
    0 AS is_del, -- 源记录为有效记录；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS created_at, -- 采用源记录业务时间；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值；置信度:低
    'RIS' AS sys_data_source, -- 平台来源系统常量；置信度:中
    0 AS is_sync, -- 平台同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at, -- 本地落表时间；置信度:中
    'RIS' AS message_type_no -- 平台消息类型常量；置信度:中
FROM [VisionCenter].[dbo].[PatientCheckInfo] p WITH (NOLOCK)
WHERE NULLIF(p.registerreportcode, '') IS NOT NULL
  AND COALESCE(p.approvedate, p.report_time, p.register_time) BETWEEN ${lowerbound} AND ${upperbound};

--- TARGET_TABLE: medtech_ris_report_result ---
-- MEDTECH_RIS_REPORT_RESULT（检查医技报告结果）
-- 映射率：87.2%（已匹配 34/39，未匹配 5；高 7，中 22，低 10）
-- 主源表：[VisionCenter].[dbo].[PatientCheckInfo] p
-- 候选源表：PatientCheckInfo, ReportImage, doctor_info_dict, department_dict, EXAM_ITEM_DICT
-- 增量字段：COALESCE(p.approvedate, p.report_time, p.register_time) BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：报告头与结果共用 record_id + registerreportcode；图片视图使用 RegID + reportID 对齐同一报告。
-- 表关联：当前各段主源对象已完成所需汇总，无额外无依据关联。
SELECT
    COALESCE(NULLIF(p.record_id, ''), p.SERVERCODE + p.MAIN_KEY) + '-' + COALESCE(NULLIF(p.registerreportcode, ''), p.SERVERCODE + p.MAIN_KEY) + '-RESULT' AS medtech_rpt_result_id, -- 报告主键追加结果后缀；置信度:高
    '1' AS medtech_rpt_result_no, -- 每份检查报告一条文本结果；置信度:中
    COALESCE(NULLIF(p.record_id, ''), p.SERVERCODE + p.MAIN_KEY) + '-' + COALESCE(NULLIF(p.registerreportcode, ''), p.SERVERCODE + p.MAIN_KEY) AS medtech_rpt_id, -- 关联检查报告主键；置信度:高
    COALESCE(NULLIF(p.registerreportcode, ''), p.SERVERCODE + p.MAIN_KEY) AS medtech_rpt_no, -- 关联报告单号；置信度:高
    'RIS' AS medtech_rpt_type_no, -- RIS 报告类别常量；置信度:中
    CONVERT(varchar(64), ISNULL(p.patient_source_code, 0)) AS encounter_type_no, -- 患者来源代码；置信度:中
    COALESCE(NULLIF(p.patient_id, ''), NULLIF(p.identity_id, ''), NULLIF(p.clinic_id, ''), NULLIF(p.check_number, '')) AS person_id, -- 患者标识按患者号、证件号、就诊号、检查号回退；置信度:中
    CASE WHEN p.patient_source_code = 2 OR p.patient_source_name = '住院' THEN 'ZY-' WHEN p.patient_source_code = 1 OR p.patient_source_name = '门诊' THEN 'MZ-' WHEN p.patient_source_code = 4 OR p.patient_source_name = '体检' THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.clinic_id, ''), NULLIF(p.check_number, ''), p.SERVERCODE + p.MAIN_KEY) AS encounter_id, -- 患者来源与就诊号组合；置信度:中
    COALESCE(NULLIF(p.exam_class_name, ''), NULLIF(p.exam_part_code, '')) AS exam_position, -- 检查部位/类别；置信度:中
    1 AS exam_position_qty, -- 每行按一组检查部位；置信度:中
    NULLIF(p.exammethod, '') AS exam_property_desc, -- 检查方法/参数；置信度:中
    NULLIF(p.examdesc, '') AS exam_findings, -- 检查所见；置信度:高
    NULLIF(p.examdiagnosis, '') AS exam_result, -- 检查诊断结果；置信度:高
    NULL AS exam_result_unit_code, -- 源结构无可确认字段；置信度:低
    NULL AS exam_result_unit_no, -- 源结构无可确认字段；置信度:低
    NULL AS exam_result_unit, -- 源结构无可确认字段；置信度:低
    CASE WHEN ISNULL(p.ExamResult, 0) = 1 OR p.ExamResultdetail LIKE '%异常%' OR p.ExamResultdetail LIKE '%阳%' THEN '1' ELSE '0' END AS exception_flag, -- 检查结果异常判断；置信度:低
    NULLIF(p.record_id, '') AS exam_img_no, -- 检查影像号；置信度:高
    NULLIF(p.ReportImg, '') AS exam_img_list, -- 检查影像代码/地址集合；置信度:中
    COALESCE(NULLIF(p.exam_item_code, ''), p.SERVERCODE) AS exam_item_no, -- 检查项目编码；置信度:中
    COALESCE(NULLIF(p.examname, ''), NULLIF(p.exam_item_name, ''), '') AS exam_item_name, -- 检查项目名称；置信度:高
    COALESCE(NULLIF(p.SERVERCODE, ''), 'RIS') AS exam_type_no, -- 检查系统/分类编码；置信度:中
    COALESCE(NULLIF(p.exam_item_name, ''), NULLIF(p.exam_class_name, ''), '检查') AS exam_type_name, -- 检查分类名称；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS completed_at, -- 检查完成/报告时间；置信度:中
    NULL AS infectious_disease_rpt_info, -- 源结构无可确认字段；置信度:低
    '0' AS infectious_disease_flag, -- 源端无传染病标志，默认否；置信度:低
    NULL AS infectious_disease_rpt_no, -- 源结构无可确认字段；置信度:低
    '0' AS hospital_soid, -- 无机构 SOID 源字段，使用平台默认值；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，使用平台默认值；置信度:低
    0 AS is_del, -- 源记录为有效记录；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS created_at, -- 采用源记录业务时间；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值；置信度:低
    'RIS' AS sys_data_source, -- 平台来源系统常量；置信度:中
    0 AS is_sync, -- 平台同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    COALESCE(p.approvedate, p.report_time, p.register_time) AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM [VisionCenter].[dbo].[PatientCheckInfo] p WITH (NOLOCK)
WHERE NULLIF(p.registerreportcode, '') IS NOT NULL
  AND COALESCE(p.approvedate, p.report_time, p.register_time) BETWEEN ${lowerbound} AND ${upperbound};

--- TARGET_TABLE: medtech_ris_report_picture ---
-- MEDTECH_RIS_REPORT_PICTURE（检查报告医学图片）
-- 映射率：100.0%（已匹配 36/36，未匹配 0；高 5，中 24，低 7）
-- 主源表：VisionUis.RegisterReport + Visionpis8.Reportcur/registermaincur
-- 候选源表：PatientCheckInfo, ReportImage, doctor_info_dict, department_dict, EXAM_ITEM_DICT
-- 增量字段：ri.reportTime BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：报告头与结果共用 record_id + registerreportcode；图片视图使用 RegID + reportID 对齐同一报告。
-- 表关联：当前各段主源对象已完成所需汇总，无额外无依据关联。
SELECT
    COALESCE(NULLIF(ri.RegID, ''), ri.ExamID) + '-' + COALESCE(NULLIF(ri.reportID, ''), ri.ExamID) + '-PIC' AS medtech_rpt_picture_id, -- 报告主键追加图片后缀；置信度:高
    COALESCE(NULLIF(ri.reportID, ''), NULLIF(ri.ExamID, '')) AS medtech_rpt_picture_no, -- 图片附件编码；置信度:中
    COALESCE(NULLIF(ri.RegID, ''), ri.ExamID) + '-' + COALESCE(NULLIF(ri.reportID, ''), ri.ExamID) AS medtech_rpt_id, -- 关联检查报告主键；置信度:高
    COALESCE(NULLIF(ri.reportID, ''), NULLIF(ri.ExamID, '')) AS medtech_rpt_no, -- 关联报告单号；置信度:高
    'RIS' AS medtech_rpt_type_no, -- RIS 报告类别常量；置信度:中
    CASE ri.PatientType WHEN '门诊' THEN '1' WHEN '住院' THEN '2' WHEN '体检' THEN '4' ELSE '0' END AS encounter_type_no, -- 患者来源枚举；置信度:中
    COALESCE(NULLIF(ri.Identityid, ''), NULLIF(ri.InNo, ''), NULLIF(ri.OutNo, ''), NULLIF(ri.TJNo, '')) AS person_id, -- 证件号/就诊号回退；置信度:中
    CASE WHEN ri.PatientType = '住院' THEN 'ZY-' WHEN ri.PatientType = '门诊' THEN 'MZ-' WHEN ri.PatientType = '体检' THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(ri.InNo, ''), NULLIF(ri.OutNo, ''), NULLIF(ri.TJNo, ''), NULLIF(ri.ExamID, '')) AS encounter_id, -- 患者来源与就诊号组合；置信度:中
    'REPORT_IMAGE' AS pic_class_code, -- 报告图片分类常量；置信度:中
    COALESCE(NULLIF(ri.examineCategoryName, ''), '检查报告图片') AS pic_class_name, -- 检查分类名称；置信度:中
    COALESCE(NULLIF(ri.RegID, ''), NULLIF(ri.ExamID, '')) AS pps_studyuid, -- 检查登记号作为 Study UID；置信度:中
    NULLIF(ri.projectName, '') AS study_description, -- 检查项目描述；置信度:高
    ri.reportTime AS image_study_at, -- 影像报告时间；置信度:中
    COALESCE(NULLIF(ri.RegID, ''), NULLIF(ri.ExamID, '')) AS pps_seriesuid, -- 源端无序列号，使用检查登记号；置信度:低
    NULLIF(ri.projectName, '') AS series_description, -- 检查项目作为序列描述；置信度:低
    'JPG' AS format_no, -- 视图生成 jpg 地址；置信度:中
    'JPEG图片' AS format_name, -- 附件格式名称；置信度:中
    '1' AS attach_no, -- 每条视图记录一张报告图片；置信度:中
    COALESCE(NULLIF(ri.projectName, ''), '检查报告') + '.jpg' AS attach_title, -- 检查项目图片名称；置信度:中
    NULLIF(ri.projectName, '') AS attach_desc, -- 检查项目描述；置信度:低
    NULLIF(ri.srcReportUrl, '') AS digital_image_url, -- 原报告图片 URL；置信度:高
    NULLIF(ri.srcReportUrl, '') AS simulated_image_url, -- 源端仅提供同一图片 URL；置信度:低
    '1' AS current_status, -- 已发布图片记录启用；置信度:中
    '1' AS seq_no, -- 每条视图记录顺序 1；置信度:中
    '0' AS hospital_soid, -- 无机构 SOID 源字段，使用平台默认值；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，使用平台默认值；置信度:低
    0 AS is_del, -- 源记录为有效记录；置信度:中
    ri.reportTime AS created_at, -- 采用源记录业务时间；置信度:中
    ri.reportTime AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值；置信度:低
    'RIS' AS sys_data_source, -- 平台来源系统常量；置信度:中
    0 AS is_sync, -- 平台同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    ri.reportTime AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM (
    SELECT
        a.patient_source_name AS PatientType,
        CASE WHEN a.patient_source_code = 1 THEN a.clinic_id ELSE '' END AS OutNo,
        CASE WHEN a.patient_source_code = 2 THEN a.clinic_id ELSE '' END AS InNo,
        CASE WHEN a.patient_source_code = 4 THEN a.clinic_id ELSE '' END AS TJNo,
        a.check_number AS ExamID,
        a.record_id AS RegID,
        a.registerreportcode AS reportID,
        a.Identity_id AS Identityid,
        a.examname AS projectName,
        '超声' AS examineCategoryName,
        a.register_time AS reportTime,
        'http://192.168.30.2:8082/' + LEFT(a.record_id, 8) + 'B/' + a.record_id + '/' + a.registerreportcode + '.jpg' AS srcReportUrl
    FROM [192.168.30.26].[VisionUis].[dbo].[RegisterReport] a WITH (NOLOCK)
    WHERE a.printflag = '1'
      AND a.register_time BETWEEN ${lowerbound} AND ${upperbound}

    UNION ALL

    SELECT
        a.patientsource AS PatientType,
        CASE WHEN a.patientsource = '门诊' THEN a.clinicid ELSE '' END AS OutNo,
        CASE WHEN a.patientsource = '住院' THEN a.clinicid ELSE '' END AS InNo,
        CASE WHEN a.patientsource = '体检' THEN a.clinicid ELSE '' END AS TJNo,
        a.checknumber AS ExamID,
        a.RegID AS RegID,
        a.RptID AS reportID,
        a.Identityid AS Identityid,
        b.ExamPlaceList AS projectName,
        a.ExamType AS examineCategoryName,
        a.reviewdate AS reportTime,
        'http://192.168.30.2:8082/' + LEFT(a.regid, 8) + 'J/' + a.regid + '/' + a.RptID + '.jpg' AS srcReportUrl
    FROM [192.168.30.15].[Visionpis8].[dbo].[Reportcur] a WITH (NOLOCK)
    LEFT JOIN [192.168.30.15].[Visionpis8].[dbo].[registermaincur] b WITH (NOLOCK)
        ON b.regid = a.regid
    WHERE a.ReleaseFlag = '已发布'
      AND a.reviewdate BETWEEN ${lowerbound} AND ${upperbound}
) ri
WHERE NULLIF(ri.srcReportUrl, '') IS NOT NULL;
