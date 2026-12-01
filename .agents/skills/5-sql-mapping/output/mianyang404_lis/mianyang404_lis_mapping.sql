--- TARGET_TABLE: medtech_lis_report ---
-- MEDTECH_LIS_REPORT（检验医技报告）
-- 映射率：93.3%（已匹配 97/104，未匹配 7；高 21，中 55，低 28）
-- 主源表：[ndlmis15].[dbo].[Pat_patient] p
-- 候选源表：Pat_patient, Interface_EmrLISResult, XJ, Organ, Cod_Lab, Cod_Dep, Med_User, Pat_patinfo
-- 增量字段：p.InputDate BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：按 LIS 患者报告流水关联结果，微生物链路按 CheckNoId + CheckId 关联 XJ，药敏再按 XJID 关联菌种。
-- 表关联：详见正文 JOIN / APPLY，未使用无依据的笛卡尔关联。
SELECT
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_id, -- LIS 报告流水主键；置信度:高
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_no, -- LIS 报告流水号；置信度:高
    COALESCE(NULLIF(lab.Name, ''), '检验') AS medtech_rpt_title, -- 检验组合名称；置信度:中
    NULLIF(p.Content, '') AS medtech_rpt_title_info, -- LIS 报告补充内容；置信度:中
    NULLIF(p.LabCheck, '') AS medtech_rpt_desc, -- LIS 检验备注；置信度:中
    'LIS' AS medtech_rpt_type_id, -- 报告类型常量；置信度:中
    'LIS' AS medtech_rpt_type_no, -- 报告类型常量；置信度:中
    '检验' AS medtech_rpt_type_name, -- 报告类型名称常量；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS report_at, -- 报告时间优先取 RepDate；置信度:高
    COALESCE(NULLIF(p.CardNO, ''), NULLIF(p.MedicalNo, ''), CONVERT(varchar(64), p.PatietntId)) AS person_id, -- 卡号/病历号回退到 LIS 患者流水；置信度:中
    CASE WHEN p.PayType = 6 THEN 'ZY-' WHEN p.PayType = 5 THEN 'MZ-' WHEN p.PayType = 4 THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS encounter_id, -- 支付类型与就诊号组合为跨场景就诊标识；置信度:中
    CONVERT(varchar(64), ISNULL(p.PayType, 0)) AS encounter_type_code, -- LIS PayType；置信度:中
    CONVERT(varchar(64), ISNULL(p.PayType, 0)) AS encounter_type_no, -- LIS PayType；置信度:中
    CASE p.PayType WHEN 4 THEN '体检' WHEN 5 THEN '门诊' WHEN 6 THEN '住院' ELSE '其他' END AS encounter_type_name, -- LIS PayType 枚举；置信度:中
    NULLIF(p.MedicalNo, '') AS enc_reg_seq_no, -- 就诊登记流水号；置信度:中
    NULL AS newborn_no, -- 源结构未提供可确认字段；置信度:低
    COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS mrn, -- 门诊/住院病历号回退规则；置信度:中
    p.PatientName AS full_name, -- 患者姓名；置信度:高
    CASE p.PatientFemale WHEN 0 THEN '1' WHEN 1 THEN '2' ELSE '0' END AS gender_code, -- LIS 性别枚举转换；置信度:中
    CASE p.PatientFemale WHEN 0 THEN '1' WHEN 1 THEN '2' ELSE '0' END AS gender_no, -- LIS 性别枚举转换；置信度:中
    CASE p.PatientFemale WHEN 0 THEN '男' WHEN 1 THEN '女' ELSE '未知' END AS gender_name, -- LIS 性别枚举转换；置信度:中
    p.PatientAge AS age, -- 患者年龄；置信度:高
    CASE WHEN NULLIF(pi.IDCard, '') IS NULL THEN NULL ELSE '01' END AS idcard_type_code, -- 有身份证号时使用居民身份证类别；置信度:低
    CASE WHEN NULLIF(pi.IDCard, '') IS NULL THEN NULL ELSE '01' END AS idcard_type_no, -- 有身份证号时使用居民身份证类别；置信度:低
    CASE WHEN NULLIF(pi.IDCard, '') IS NULL THEN NULL ELSE '居民身份证' END AS idcard_type_name, -- 有身份证号时使用居民身份证类别；置信度:低
    NULLIF(pi.IDCard, '') AS idcard_no, -- 患者补充信息身份证号；置信度:中
    CONVERT(varchar(64), p.SquareId) AS dept_id, -- 申请科室标识；置信度:高
    CONVERT(varchar(32), p.SquareId) AS dept_no, -- 申请科室编码；置信度:高
    dep.DepartName AS dept_name, -- 申请科室名称；置信度:高
    NULLIF(pi.WardID, '') AS ward_id, -- 患者补充信息病区标识；置信度:中
    NULLIF(pi.WardID, '') AS ward_no, -- 患者补充信息病区编码；置信度:中
    NULLIF(pi.WardName, '') AS ward_name, -- 患者补充信息病区名称；置信度:中
    NULLIF(p.PatientBedNo, '') AS bed_id, -- 床号作为床位标识；置信度:中
    NULLIF(p.PatientBedNo, '') AS bed_no, -- 床号；置信度:高
    NULLIF(p.BedCheck, '') AS dx_name, -- LIS 床旁诊断/备注；置信度:低
    NULLIF(p.Content, '') AS clinical_summary, -- LIS 临床信息；置信度:中
    NULL AS exam_purpose, -- 源结构未提供可确认字段；置信度:低
    NULLIF(p.AppendNo, '') AS labtest_barcode_no, -- 检验条码；置信度:高
    CONVERT(varchar(64), p.SampleId) AS speci_no, -- 标本类型编码；置信度:高
    sample.Name AS speci_name, -- 标本名称；置信度:高
    NULLIF(p.Content, '') AS speci_text, -- 标本/临床说明；置信度:低
    p.GetSampleDate AS sampled_at, -- 采样时间；置信度:高
    p.AppenDate AS submitted_at, -- 申请/送检时间；置信度:中
    COALESCE(p.ReceiveDate, p.GetSampleDate, p.AppenDate, p.InputDate) AS receive_at, -- 接收时间按业务时间回退；置信度:中
    COALESCE(NULLIF(p.Accept, ''), '') AS req_doctor_by, -- LIS 申请医生代码；置信度:低
    COALESCE(NULLIF(p.Accept, ''), '') AS req_doctor_by_no, -- LIS 申请医生编码；置信度:低
    COALESCE(NULLIF(p.Accept, ''), '') AS req_doctor_by_name, -- LIS 仅提供申请人文本；置信度:低
    p.AppenDate AS req_at, -- 申请时间；置信度:高
    CONVERT(varchar(64), p.CheckDepId) AS exec_dept_id, -- 检验科室标识；置信度:高
    CONVERT(varchar(32), p.CheckDepId) AS exec_dept_no, -- 检验科室编码；置信度:高
    cd.Name AS exec_dept_name, -- 检验科室名称；置信度:高
    CONVERT(varchar(64), p.CheckMan) AS inspection_operator_id, -- 检验人员标识；置信度:高
    COALESCE(NULLIF(uc.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.CheckMan, 0))) AS inspection_by_no, -- 检验人员编码；置信度:中
    COALESCE(NULLIF(uc.UserName, ''), NULLIF(uc.CheckMan, ''), '') AS inspection_by_name, -- 检验人员姓名；置信度:中
    COALESCE(p.CheckDate, p.InputDate) AS inspection_at, -- 检验时间；置信度:高
    CONVERT(varchar(64), p.ReCheckMan) AS check_operator_id, -- 审核人员标识；置信度:高
    COALESCE(NULLIF(ur.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.ReCheckMan, 0))) AS check_by_no, -- 审核人员编码；置信度:中
    COALESCE(NULLIF(ur.UserName, ''), NULLIF(ur.CheckMan, ''), '') AS check_by_name, -- 审核人员姓名；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS check_operator_at, -- 审核时间；置信度:中
    CONVERT(varchar(64), p.ReCheckMan) AS evaluation_operator_id, -- 报告医生标识；置信度:中
    COALESCE(NULLIF(ur.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.ReCheckMan, 0))) AS evaluation_by_no, -- 报告医生编码；置信度:中
    COALESCE(NULLIF(ur.UserName, ''), NULLIF(ur.CheckMan, ''), '') AS evaluation_by_name, -- 报告医生姓名；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS evaluation_at, -- 报告评价时间；置信度:中
    NULLIF(p.LabCheck, '') AS evaluation_content, -- 报告评价/备注；置信度:低
    '0' AS infectious_disease_flag, -- 源系统无传染病标志，默认否；置信度:低
    NULL AS infectious_disease_rpt_no, -- 源结构未提供可确认字段；置信度:低
    CASE WHEN ISNULL(p.dangermark, 0) = 1 OR danger.patientid IS NOT NULL THEN '1' ELSE '0' END AS critical_flag, -- LIS 危急标志/危急值记录；置信度:中
    CASE WHEN danger.patientid IS NULL THEN NULL ELSE CONVERT(varchar(64), danger.patientid) END AS cv_report_no, -- 危急值记录关联号；置信度:低
    NULL AS color_level_no, -- 源结构未提供可确认字段；置信度:低
    CASE WHEN ISNULL(p.ReCheckMan, 0) > 0 THEN '2' ELSE '1' END AS medtech_rpt_status, -- 复核状态转换；置信度:中
    CASE WHEN ISNULL(p.ReCheckMan, 0) > 0 THEN '2' ELSE '1' END AS medtech_rpt_status_no, -- 复核状态转换；置信度:中
    CASE WHEN ISNULL(p.ReCheckMan, 0) > 0 THEN '已发布' ELSE '登记' END AS medtech_rpt_status_name, -- 复核状态转换；置信度:中
    NULLIF(p.LabCheck, '') AS memo, -- 检验备注；置信度:高
    NULL AS ca_at, -- 源结构未提供可确认字段；置信度:低
    NULL AS ca_sign_name, -- 源结构未提供可确认字段；置信度:低
    p.RepDate AS medtech_rpt_receive_at, -- 报告生成/可领取时间；置信度:低
    COALESCE(NULLIF(pdf.PdfName, ''), '') AS image_ftp_address, -- PDF 报告文件名；源端无完整 FTP 地址；置信度:低
    NULLIF(gd.HLID, '') AS clin_req_no, -- 中间接口申请单号；置信度:中
    NULLIF(p.AppendNo, '') AS clin_order_no, -- 检验申请条码作为医嘱号；置信度:低
    CONVERT(varchar(256), p.ComId) AS clin_order_item_no, -- 检验组合项目号；置信度:中
    NULLIF(p.Accept, '') AS cli_order_req_by_no, -- 临床申请人编码；置信度:低
    NULLIF(p.Accept, '') AS cli_order_req_by_name, -- 临床申请人文本；置信度:低
    COALESCE(p.AppenDate, p.InputDate) AS cli_order_req_at, -- 临床申请时间回退；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS publish_at, -- 报告发布时间；置信度:中
    CONVERT(varchar(64), p.ReCheckMan) AS publisher_by, -- 发布医生标识；置信度:中
    COALESCE(NULLIF(ur.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.ReCheckMan, 0))) AS publisher_by_no, -- 发布医生编码；置信度:中
    COALESCE(NULLIF(ur.UserName, ''), NULLIF(ur.CheckMan, '')) AS publisher_by_name, -- 发布医生姓名；置信度:中
    '1' AS rpt_correct_flag, -- 已复核报告按正确报告处理；置信度:低
    p.RepDate AS approve_at, -- 报告批准时间；置信度:中
    CASE WHEN ISNULL(p.Fee, 0) > 0 THEN '1' ELSE '0' END AS charge_flag, -- 收费金额判断；置信度:中
    CONVERT(varchar(64), p.MedId) AS hospital_area_no, -- LIS 医疗机构/院区标识；置信度:低
    NULL AS mc_lmp_desc, -- 源结构未提供可确认字段；置信度:低
    '0' AS hospital_soid, -- 无机构 SOID 源字段，按平台默认值 0；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，按平台默认值 0；置信度:低
    0 AS is_del, -- 源端为有效业务记录；置信度:中
    p.InputDate AS created_at, -- 采用源记录业务时间；置信度:中
    p.InputDate AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值 0；置信度:低
    'LIS' AS sys_data_source, -- 平台扩展来源系统常量；置信度:中
    0 AS is_sync, -- 平台扩展同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    p.InputDate AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM [ndlmis15].[dbo].[Pat_patient] p WITH (NOLOCK)
LEFT JOIN [ndlmis15].[dbo].[Cod_Lab] lab WITH (NOLOCK) ON lab.ComId = p.ComId
LEFT JOIN [ndlmis15].[dbo].[Cod_SampleInfo] sample WITH (NOLOCK) ON sample.SampleId = p.SampleId
LEFT JOIN [ndlmis15].[dbo].[Med_Depart] dep WITH (NOLOCK) ON dep.DepartmentId = p.SquareId
LEFT JOIN [ndlmis15].[dbo].[Cod_Dep] cd WITH (NOLOCK) ON cd.CheckDepId = p.CheckDepId
LEFT JOIN [ndlmis15].[dbo].[Med_User] uc WITH (NOLOCK) ON uc.UserId = p.CheckMan
LEFT JOIN [ndlmis15].[dbo].[Med_User] ur WITH (NOLOCK) ON ur.UserId = p.ReCheckMan
OUTER APPLY (SELECT TOP (1) pi0.* FROM [ndlmis15].[dbo].[Pat_patinfo] pi0 WITH (NOLOCK) WHERE pi0.MedicalNo = p.MedicalNo ORDER BY pi0.ID DESC) pi
OUTER APPLY (SELECT TOP (1) gd0.HLID FROM [ndlmis15].[dbo].[Interface_GD_ID] gd0 WITH (NOLOCK) WHERE gd0.BARCODE = p.AppendNo AND CONVERT(varchar(50), p.ComId) = gd0.COMID ORDER BY gd0.id DESC) gd
OUTER APPLY (SELECT TOP (1) pdf0.PdfName FROM [ndlmis15].[dbo].[Pat_PatientPdfReport] pdf0 WITH (NOLOCK) WHERE pdf0.PatietntId = p.PatietntId ORDER BY pdf0.ID DESC) pdf
OUTER APPLY (SELECT TOP (1) d0.patientid FROM [ndlmis15].[dbo].[TblDanger] d0 WITH (NOLOCK) WHERE d0.patientid = p.PatietntId ORDER BY d0.id DESC) danger
WHERE p.ReCheckMan > 0
  AND NULLIF(p.AppendNo, '') IS NOT NULL
  AND ISNULL(cd.Class, 0) <> 3
  AND p.InputDate BETWEEN ${lowerbound} AND ${upperbound};

--- TARGET_TABLE: medtech_lis_report_result ---
-- MEDTECH_LIS_REPORT_RESULT（检验医技报告结果）
-- 映射率：85.1%（已匹配 40/47，未匹配 7；高 10，中 24，低 13）
-- 主源表：[ndlmis15].[dbo].[Interface_EmrLISResult] r
-- 候选源表：Pat_patient, Interface_EmrLISResult, XJ, Organ, Cod_Lab, Cod_Dep, Med_User, Pat_patinfo
-- 增量字段：r.查询日期 BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：按 LIS 患者报告流水关联结果，微生物链路按 CheckNoId + CheckId 关联 XJ，药敏再按 XJID 关联菌种。
-- 表关联：详见正文 JOIN / APPLY，未使用无依据的笛卡尔关联。
SELECT
    CONVERT(varchar(64), r.ID) AS medtech_rpt_result_id, -- LIS 结果明细主键；置信度:高
    CONVERT(varchar(64), ISNULL(r.序号, r.ID)) AS medtech_rpt_result_no, -- LIS 结果排序号/主键；置信度:中
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_id, -- 关联检验报告主键；置信度:高
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_no, -- 关联检验报告单号；置信度:高
    'LIS' AS medtech_rpt_type_no, -- 检验报告类型常量；置信度:中
    CONVERT(varchar(64), ISNULL(p.PayType, 0)) AS encounter_type_no, -- LIS PayType；置信度:中
    COALESCE(NULLIF(p.CardNO, ''), NULLIF(p.MedicalNo, ''), CONVERT(varchar(64), p.PatietntId)) AS person_id, -- 卡号/病历号回退到 LIS 患者流水；置信度:中
    CASE WHEN p.PayType = 6 THEN 'ZY-' WHEN p.PayType = 5 THEN 'MZ-' WHEN p.PayType = 4 THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS encounter_id, -- 支付类型与就诊号组合为跨场景就诊标识；置信度:中
    CONVERT(varchar(32), r.机器号) + '-' + CONVERT(varchar(32), r.项目号) AS labtest_index_id, -- 仪器号与项目号组合；置信度:高
    COALESCE(NULLIF(r.符号, ''), CONVERT(varchar(64), r.项目号)) AS labtest_index_code, -- LIS 项目符号；置信度:中
    CONVERT(varchar(64), r.项目号) AS labtest_index_no, -- LIS 项目号；置信度:高
    COALESCE(NULLIF(r.名称, ''), NULLIF(r.符号, ''), '') AS labtest_index_name, -- LIS 项目名称；置信度:高
    NULLIF(r.符号, '') AS labtest_index_abbr, -- LIS 项目符号；置信度:中
    r.检验值 AS labtest_result, -- LIS 检验值；置信度:高
    NULL AS labtest_result_unit_code, -- 源结构未提供可确认字段；置信度:低
    NULL AS labtest_result_unit_no, -- 源结构未提供可确认字段；置信度:低
    NULLIF(r.单位, '') AS labtest_result_unit, -- LIS 结果单位；置信度:高
    CASE WHEN ISNUMERIC(r.检验值) = 1 THEN 'N' ELSE 'T' END AS labtest_result_type_code, -- 按结果是否数值分类；置信度:中
    CASE WHEN ISNUMERIC(r.检验值) = 1 THEN 'N' ELSE 'T' END AS labtest_result_type_no, -- 按结果是否数值分类；置信度:中
    CASE WHEN ISNUMERIC(r.检验值) = 1 THEN '数值' ELSE '文本' END AS labtest_result_type_name, -- 按结果是否数值分类；置信度:中
    NULLIF(r.临界值, '') AS labtest_ref_value, -- LIS 参考范围；置信度:高
    CASE WHEN r.结论 IN ('↑', 'H', '高') THEN 'H' WHEN r.结论 IN ('↓', 'L', '低') THEN 'L' ELSE 'N' END AS labtest_result_status, -- LIS 结果标志标准化；置信度:中
    CASE WHEN r.结论 IN ('↑', 'H', '高') THEN 'H' WHEN r.结论 IN ('↓', 'L', '低') THEN 'L' ELSE 'N' END AS labtest_result_status_no, -- LIS 结果标志标准化；置信度:中
    CASE WHEN r.结论 IN ('↑', 'H', '高') THEN '偏高' WHEN r.结论 IN ('↓', 'L', '低') THEN '偏低' ELSE '正常' END AS labtest_result_status_name, -- LIS 结果标志标准化；置信度:中
    NULL AS lab_exam_method_code, -- 源结构未提供可确认字段；置信度:低
    NULL AS lab_exam_method_no, -- 源结构未提供可确认字段；置信度:低
    NULL AS lab_exam_method_name, -- 源结构未提供可确认字段；置信度:低
    NULLIF(r.临界值, '') AS critical_value, -- 源端仅提供参考/临界范围；置信度:低
    CASE WHEN ISNULL(p.dangermark, 0) = 1 OR danger.patientid IS NOT NULL THEN '1' ELSE '0' END AS critical_flag, -- LIS 危急标志/危急值记录；置信度:中
    CASE WHEN danger.patientid IS NULL THEN NULL ELSE CONVERT(varchar(64), danger.patientid) END AS cv_report_no, -- 危急值记录关联号；置信度:低
    NULL AS color_level_no, -- 源结构未提供可确认字段；置信度:低
    '0' AS infectious_disease_flag, -- 源系统无传染病标志，默认否；置信度:低
    NULL AS infectious_disease_rpt_no, -- 源结构未提供可确认字段；置信度:低
    r.序号 AS print_serial_number, -- LIS 结果序号；置信度:高
    r.组合编码 AS print_group_number, -- LIS 检验组合编码；置信度:中
    '0' AS hospital_soid, -- 无机构 SOID 源字段，按平台默认值 0；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，按平台默认值 0；置信度:低
    0 AS is_del, -- 源端为有效业务记录；置信度:中
    COALESCE(r.查询日期, p.InputDate) AS created_at, -- 采用源记录业务时间；置信度:中
    COALESCE(r.查询日期, p.InputDate) AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值 0；置信度:低
    'LIS' AS sys_data_source, -- 平台扩展来源系统常量；置信度:中
    0 AS is_sync, -- 平台扩展同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    COALESCE(r.查询日期, p.InputDate) AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM [ndlmis15].[dbo].[Interface_EmrLISResult] r WITH (NOLOCK)
INNER JOIN [ndlmis15].[dbo].[Pat_patient] p WITH (NOLOCK) ON p.PatietntId = r.标本号
LEFT JOIN [ndlmis15].[dbo].[Cod_Dep] cd WITH (NOLOCK) ON cd.CheckDepId = p.CheckDepId
OUTER APPLY (SELECT TOP (1) d0.patientid FROM [ndlmis15].[dbo].[TblDanger] d0 WITH (NOLOCK) WHERE d0.patientid = p.PatietntId ORDER BY d0.id DESC) danger
WHERE p.ReCheckMan > 0
  AND NULLIF(p.AppendNo, '') IS NOT NULL
  AND ISNULL(cd.Class, 0) <> 3
  AND r.查询日期 BETWEEN ${lowerbound} AND ${upperbound};

--- TARGET_TABLE: medtech_mis_report ---
-- MEDTECH_MIS_REPORT（微生物医技报告）
-- 映射率：95.1%（已匹配 98/103，未匹配 5；高 21，中 55，低 27）
-- 主源表：[ndlmis15].[dbo].[Pat_patient] p + XJ 存在性过滤
-- 候选源表：Pat_patient, Interface_EmrLISResult, XJ, Organ, Cod_Lab, Cod_Dep, Med_User, Pat_patinfo
-- 增量字段：p.InputDate BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：按 LIS 患者报告流水关联结果，微生物链路按 CheckNoId + CheckId 关联 XJ，药敏再按 XJID 关联菌种。
-- 表关联：详见正文 JOIN / APPLY，未使用无依据的笛卡尔关联。
SELECT
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_id, -- LIS 报告流水主键；置信度:高
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_no, -- LIS 报告流水号；置信度:高
    COALESCE(NULLIF(lab.Name, ''), '微生物检验') AS medtech_rpt_title, -- 检验组合名称；置信度:中
    NULLIF(p.Content, '') AS medtech_rpt_title_info, -- LIS 报告补充内容；置信度:中
    NULLIF(p.LabCheck, '') AS medtech_rpt_desc, -- LIS 检验备注；置信度:中
    'MIS' AS medtech_rpt_type_id, -- 报告类型常量；置信度:中
    'MIS' AS medtech_rpt_type_no, -- 报告类型常量；置信度:中
    '微生物检验' AS medtech_rpt_type_name, -- 报告类型名称常量；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS report_at, -- 报告时间优先取 RepDate；置信度:高
    COALESCE(NULLIF(p.CardNO, ''), NULLIF(p.MedicalNo, ''), CONVERT(varchar(64), p.PatietntId)) AS person_id, -- 卡号/病历号回退到 LIS 患者流水；置信度:中
    CASE WHEN p.PayType = 6 THEN 'ZY-' WHEN p.PayType = 5 THEN 'MZ-' WHEN p.PayType = 4 THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS encounter_id, -- 支付类型与就诊号组合为跨场景就诊标识；置信度:中
    CONVERT(varchar(64), ISNULL(p.PayType, 0)) AS encounter_type_code, -- LIS PayType；置信度:中
    CONVERT(varchar(64), ISNULL(p.PayType, 0)) AS encounter_type_no, -- LIS PayType；置信度:中
    CASE p.PayType WHEN 4 THEN '体检' WHEN 5 THEN '门诊' WHEN 6 THEN '住院' ELSE '其他' END AS encounter_type_name, -- LIS PayType 枚举；置信度:中
    NULLIF(p.MedicalNo, '') AS enc_reg_seq_no, -- 就诊登记流水号；置信度:中
    NULL AS newborn_no, -- 源结构未提供可确认字段；置信度:低
    COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS mrn, -- 门诊/住院病历号回退规则；置信度:中
    p.PatientName AS full_name, -- 患者姓名；置信度:高
    CASE p.PatientFemale WHEN 0 THEN '1' WHEN 1 THEN '2' ELSE '0' END AS gender_code, -- LIS 性别枚举转换；置信度:中
    CASE p.PatientFemale WHEN 0 THEN '1' WHEN 1 THEN '2' ELSE '0' END AS gender_no, -- LIS 性别枚举转换；置信度:中
    CASE p.PatientFemale WHEN 0 THEN '男' WHEN 1 THEN '女' ELSE '未知' END AS gender_name, -- LIS 性别枚举转换；置信度:中
    p.PatientAge AS age, -- 患者年龄；置信度:高
    CASE WHEN NULLIF(pi.IDCard, '') IS NULL THEN NULL ELSE '01' END AS idcard_type_code, -- 有身份证号时使用居民身份证类别；置信度:低
    CASE WHEN NULLIF(pi.IDCard, '') IS NULL THEN NULL ELSE '01' END AS idcard_type_no, -- 有身份证号时使用居民身份证类别；置信度:低
    CASE WHEN NULLIF(pi.IDCard, '') IS NULL THEN NULL ELSE '居民身份证' END AS idcard_type_name, -- 有身份证号时使用居民身份证类别；置信度:低
    NULLIF(pi.IDCard, '') AS idcard_no, -- 患者补充信息身份证号；置信度:中
    CONVERT(varchar(64), p.SquareId) AS dept_id, -- 申请科室标识；置信度:高
    CONVERT(varchar(32), p.SquareId) AS dept_no, -- 申请科室编码；置信度:高
    dep.DepartName AS dept_name, -- 申请科室名称；置信度:高
    NULLIF(pi.WardID, '') AS ward_id, -- 患者补充信息病区标识；置信度:中
    NULLIF(pi.WardID, '') AS ward_no, -- 患者补充信息病区编码；置信度:中
    NULLIF(pi.WardName, '') AS ward_name, -- 患者补充信息病区名称；置信度:中
    NULLIF(p.PatientBedNo, '') AS bed_id, -- 床号作为床位标识；置信度:中
    NULLIF(p.PatientBedNo, '') AS bed_no, -- 床号；置信度:高
    NULLIF(p.BedCheck, '') AS dx_name, -- LIS 床旁诊断/备注；置信度:低
    NULLIF(p.Content, '') AS clinical_summary, -- LIS 临床信息；置信度:中
    NULL AS exam_purpose, -- 源结构未提供可确认字段；置信度:低
    NULLIF(p.AppendNo, '') AS labtest_barcode_no, -- 检验条码；置信度:高
    CONVERT(varchar(64), p.SampleId) AS speci_no, -- 标本类型编码；置信度:高
    sample.Name AS speci_name, -- 标本名称；置信度:高
    NULLIF(p.Content, '') AS speci_text, -- 标本/临床说明；置信度:低
    p.GetSampleDate AS sampled_at, -- 采样时间；置信度:高
    p.AppenDate AS submitted_at, -- 申请/送检时间；置信度:中
    COALESCE(p.ReceiveDate, p.GetSampleDate, p.AppenDate, p.InputDate) AS receive_at, -- 接收时间按业务时间回退；置信度:中
    COALESCE(NULLIF(p.Accept, ''), '') AS req_doctor_by, -- LIS 申请医生代码；置信度:低
    COALESCE(NULLIF(p.Accept, ''), '') AS req_doctor_by_no, -- LIS 申请医生编码；置信度:低
    COALESCE(NULLIF(p.Accept, ''), '') AS req_doctor_by_name, -- LIS 仅提供申请人文本；置信度:低
    p.AppenDate AS req_at, -- 申请时间；置信度:高
    CONVERT(varchar(64), p.CheckDepId) AS exec_dept_id, -- 检验科室标识；置信度:高
    CONVERT(varchar(32), p.CheckDepId) AS exec_dept_no, -- 检验科室编码；置信度:高
    cd.Name AS exec_dept_name, -- 检验科室名称；置信度:高
    CONVERT(varchar(64), p.CheckMan) AS inspection_operator_id, -- 检验人员标识；置信度:高
    COALESCE(NULLIF(uc.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.CheckMan, 0))) AS inspection_by_no, -- 检验人员编码；置信度:中
    COALESCE(NULLIF(uc.UserName, ''), NULLIF(uc.CheckMan, ''), '') AS inspection_by_name, -- 检验人员姓名；置信度:中
    COALESCE(p.CheckDate, p.InputDate) AS inspection_at, -- 检验时间；置信度:高
    CONVERT(varchar(64), p.ReCheckMan) AS check_operator_id, -- 审核人员标识；置信度:高
    COALESCE(NULLIF(ur.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.ReCheckMan, 0))) AS check_by_no, -- 审核人员编码；置信度:中
    COALESCE(NULLIF(ur.UserName, ''), NULLIF(ur.CheckMan, ''), '') AS check_by_name, -- 审核人员姓名；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS check_operator_at, -- 审核时间；置信度:中
    CONVERT(varchar(64), p.ReCheckMan) AS evaluation_operator_id, -- 报告医生标识；置信度:中
    COALESCE(NULLIF(ur.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.ReCheckMan, 0))) AS evaluation_by_no, -- 报告医生编码；置信度:中
    COALESCE(NULLIF(ur.UserName, ''), NULLIF(ur.CheckMan, ''), '') AS evaluation_by_name, -- 报告医生姓名；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS evaluation_at, -- 报告评价时间；置信度:中
    NULLIF(p.LabCheck, '') AS evaluation_content, -- 报告评价/备注；置信度:低
    '0' AS infectious_disease_flag, -- 源系统无传染病标志，默认否；置信度:低
    NULL AS infectious_disease_rpt_no, -- 源结构未提供可确认字段；置信度:低
    CASE WHEN ISNULL(p.dangermark, 0) = 1 OR danger.patientid IS NOT NULL THEN '1' ELSE '0' END AS critical_flag, -- LIS 危急标志/危急值记录；置信度:中
    CASE WHEN danger.patientid IS NULL THEN NULL ELSE CONVERT(varchar(64), danger.patientid) END AS cv_report_no, -- 危急值记录关联号；置信度:低
    CASE WHEN ISNULL(p.ReCheckMan, 0) > 0 THEN '2' ELSE '1' END AS medtech_rpt_status, -- 复核状态转换；置信度:中
    CASE WHEN ISNULL(p.ReCheckMan, 0) > 0 THEN '2' ELSE '1' END AS medtech_rpt_status_no, -- 复核状态转换；置信度:中
    CASE WHEN ISNULL(p.ReCheckMan, 0) > 0 THEN '已发布' ELSE '登记' END AS medtech_rpt_status_name, -- 复核状态转换；置信度:中
    NULLIF(p.LabCheck, '') AS memo, -- 检验备注；置信度:高
    NULL AS ca_at, -- 源结构未提供可确认字段；置信度:低
    NULL AS ca_sign_name, -- 源结构未提供可确认字段；置信度:低
    p.RepDate AS medtech_rpt_receive_at, -- 报告生成/可领取时间；置信度:低
    NULLIF(pdf.PdfName, '') AS exam_rpt_list, -- 微生物报告图片文件名；置信度:低
    COALESCE(NULLIF(pdf.PdfName, ''), '') AS image_ftp_address, -- PDF 报告文件名；源端无完整 FTP 地址；置信度:低
    NULLIF(gd.HLID, '') AS clin_req_no, -- 中间接口申请单号；置信度:中
    NULLIF(p.AppendNo, '') AS clin_order_no, -- 检验申请条码作为医嘱号；置信度:低
    CONVERT(varchar(256), p.ComId) AS clin_order_item_no, -- 检验组合项目号；置信度:中
    NULLIF(p.Accept, '') AS cli_order_req_by_no, -- 临床申请人编码；置信度:低
    NULLIF(p.Accept, '') AS cli_order_req_by_name, -- 临床申请人文本；置信度:低
    COALESCE(p.AppenDate, p.InputDate) AS cli_order_req_at, -- 临床申请时间回退；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS publish_at, -- 报告发布时间；置信度:中
    CONVERT(varchar(64), p.ReCheckMan) AS publisher_by, -- 发布医生标识；置信度:中
    COALESCE(NULLIF(ur.CheckMan, ''), CONVERT(varchar(64), ISNULL(p.ReCheckMan, 0))) AS publisher_by_no, -- 发布医生编码；置信度:中
    COALESCE(NULLIF(ur.UserName, ''), NULLIF(ur.CheckMan, '')) AS publisher_by_name, -- 发布医生姓名；置信度:中
    '1' AS rpt_correct_flag, -- 已复核报告按正确报告处理；置信度:低
    p.RepDate AS approve_at, -- 报告批准时间；置信度:中
    CASE WHEN ISNULL(p.Fee, 0) > 0 THEN '1' ELSE '0' END AS charge_flag, -- 收费金额判断；置信度:中
    CONVERT(varchar(64), p.MedId) AS hospital_area_no, -- LIS 医疗机构/院区标识；置信度:低
    '0' AS hospital_soid, -- 无机构 SOID 源字段，按平台默认值 0；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，按平台默认值 0；置信度:低
    0 AS is_del, -- 源端为有效业务记录；置信度:中
    p.InputDate AS created_at, -- 采用源记录业务时间；置信度:中
    p.InputDate AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值 0；置信度:低
    'LIS' AS sys_data_source, -- 平台扩展来源系统常量；置信度:中
    0 AS is_sync, -- 平台扩展同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    p.InputDate AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM [ndlmis15].[dbo].[Pat_patient] p WITH (NOLOCK)
LEFT JOIN [ndlmis15].[dbo].[Cod_Lab] lab WITH (NOLOCK) ON lab.ComId = p.ComId
LEFT JOIN [ndlmis15].[dbo].[Cod_SampleInfo] sample WITH (NOLOCK) ON sample.SampleId = p.SampleId
LEFT JOIN [ndlmis15].[dbo].[Med_Depart] dep WITH (NOLOCK) ON dep.DepartmentId = p.SquareId
LEFT JOIN [ndlmis15].[dbo].[Cod_Dep] cd WITH (NOLOCK) ON cd.CheckDepId = p.CheckDepId
LEFT JOIN [ndlmis15].[dbo].[Med_User] uc WITH (NOLOCK) ON uc.UserId = p.CheckMan
LEFT JOIN [ndlmis15].[dbo].[Med_User] ur WITH (NOLOCK) ON ur.UserId = p.ReCheckMan
OUTER APPLY (SELECT TOP (1) pi0.* FROM [ndlmis15].[dbo].[Pat_patinfo] pi0 WITH (NOLOCK) WHERE pi0.MedicalNo = p.MedicalNo ORDER BY pi0.ID DESC) pi
OUTER APPLY (SELECT TOP (1) gd0.HLID FROM [ndlmis15].[dbo].[Interface_GD_ID] gd0 WITH (NOLOCK) WHERE gd0.BARCODE = p.AppendNo AND CONVERT(varchar(50), p.ComId) = gd0.COMID ORDER BY gd0.id DESC) gd
OUTER APPLY (SELECT TOP (1) pdf0.PdfName FROM [ndlmis15].[dbo].[Pat_PatientPdfReport] pdf0 WITH (NOLOCK) WHERE pdf0.PatietntId = p.PatietntId ORDER BY pdf0.ID DESC) pdf
OUTER APPLY (SELECT TOP (1) d0.patientid FROM [ndlmis15].[dbo].[TblDanger] d0 WITH (NOLOCK) WHERE d0.patientid = p.PatietntId ORDER BY d0.id DESC) danger
WHERE p.ReCheckMan > 0
  AND NULLIF(p.AppendNo, '') IS NOT NULL
  AND EXISTS (SELECT 1 FROM [ndlmis15].[dbo].[XJ] xe WITH (NOLOCK) WHERE xe.CheckNoId = p.CheckNoId AND xe.checkId = p.CheckId)
  AND p.InputDate BETWEEN ${lowerbound} AND ${upperbound};

--- TARGET_TABLE: medtech_mis_report_result ---
-- MEDTECH_MIS_REPORT_RESULT（微生物医技报告结果）
-- 映射率：89.3%（已匹配 25/28，未匹配 3；高 3，中 19，低 6）
-- 主源表：[ndlmis15].[dbo].[Pat_patient] p + XJ 首条菌种
-- 候选源表：Pat_patient, Interface_EmrLISResult, XJ, Organ, Cod_Lab, Cod_Dep, Med_User, Pat_patinfo
-- 增量字段：p.InputDate BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：按 LIS 患者报告流水关联结果，微生物链路按 CheckNoId + CheckId 关联 XJ，药敏再按 XJID 关联菌种。
-- 表关联：详见正文 JOIN / APPLY，未使用无依据的笛卡尔关联。
SELECT
    'MISRES-' + CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_result_id, -- 微生物报告结果稳定主键；置信度:高
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_result_no, -- 微生物报告结果序号；置信度:中
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_id, -- 关联微生物报告主键；置信度:高
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_no, -- 关联微生物报告单号；置信度:高
    'MIS' AS medtech_rpt_type_no, -- 微生物报告类型常量；置信度:中
    CONVERT(varchar(64), ISNULL(p.PayType, 0)) AS encounter_type_no, -- LIS PayType；置信度:中
    COALESCE(NULLIF(p.CardNO, ''), NULLIF(p.MedicalNo, ''), CONVERT(varchar(64), p.PatietntId)) AS person_id, -- 卡号/病历号回退到 LIS 患者流水；置信度:中
    CASE WHEN p.PayType = 6 THEN 'ZY-' WHEN p.PayType = 5 THEN 'MZ-' WHEN p.PayType = 4 THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS encounter_id, -- 支付类型与就诊号组合为跨场景就诊标识；置信度:中
    'CULTURE' AS mis_rpt_type_code, -- 培养报告分类常量；置信度:中
    'CULTURE' AS mis_rpt_type_no, -- 培养报告分类常量；置信度:中
    '培养' AS mis_rpt_type_name, -- 培养报告分类常量；置信度:中
    NULL AS mis_test_method_code, -- 源结构未提供可确认字段；置信度:低
    NULL AS mis_test_method_no, -- 源结构未提供可确认字段；置信度:低
    NULL AS mis_test_method_name, -- 源结构未提供可确认字段；置信度:低
    CASE WHEN xr.XJID IS NULL THEN '0' ELSE '1' END AS result_flag, -- 是否检出菌种；置信度:中
    COALESCE(NULLIF(xo.Remark, ''), NULLIF(xo.IdName, ''), NULLIF(xo.SPName, '')) AS mis_culture_result, -- 首个培养菌种名称；置信度:中
    '0' AS hospital_soid, -- 无机构 SOID 源字段，按平台默认值 0；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，按平台默认值 0；置信度:低
    0 AS is_del, -- 源端为有效业务记录；置信度:中
    p.InputDate AS created_at, -- 采用源记录业务时间；置信度:中
    p.InputDate AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值 0；置信度:低
    'LIS' AS sys_data_source, -- 平台扩展来源系统常量；置信度:中
    0 AS is_sync, -- 平台扩展同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    p.InputDate AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM [ndlmis15].[dbo].[Pat_patient] p WITH (NOLOCK)
OUTER APPLY (SELECT TOP (1) x0.XJID FROM [ndlmis15].[dbo].[XJ] x0 WITH (NOLOCK) WHERE x0.CheckNoId = p.CheckNoId AND x0.checkId = p.CheckId ORDER BY x0.Id) xr
LEFT JOIN [ndlmis15].[dbo].[Organ] xo WITH (NOLOCK) ON xo.Id = xr.XJID
WHERE p.ReCheckMan > 0
  AND NULLIF(p.AppendNo, '') IS NOT NULL
  AND xr.XJID IS NOT NULL
  AND p.InputDate BETWEEN ${lowerbound} AND ${upperbound};

--- TARGET_TABLE: medtech_mis_report_aut_result ---
-- MEDTECH_MIS_REPORT_AUT_RESULT（微生物医技报告鉴定结果）
-- 映射率：85.4%（已匹配 35/41，未匹配 6；高 6，中 22，低 13）
-- 主源表：[ndlmis15].[dbo].[XJ] 按患者与菌种聚合
-- 候选源表：Pat_patient, Interface_EmrLISResult, XJ, Organ, Cod_Lab, Cod_Dep, Med_User, Pat_patinfo
-- 增量字段：p.InputDate BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：按 LIS 患者报告流水关联结果，微生物链路按 CheckNoId + CheckId 关联 XJ，药敏再按 XJID 关联菌种。
-- 表关联：详见正文 JOIN / APPLY，未使用无依据的笛卡尔关联。
SELECT
    'MISAUT-' + CONVERT(varchar(64), p.PatietntId) + '-' + CONVERT(varchar(64), xg.XJID) AS mis_rpt_aut_result_id, -- 报告流水与菌种 ID 组合；置信度:高
    CONVERT(varchar(64), xg.XJID) AS mis_rpt_aut_result_no, -- 菌种 ID；置信度:中
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_id, -- 关联微生物报告主键；置信度:高
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_no, -- 关联微生物报告单号；置信度:高
    'MISRES-' + CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_result_id, -- 关联微生物报告结果主键；置信度:高
    'MIS' AS medtech_rpt_type_no, -- 微生物报告类型常量；置信度:中
    CONVERT(varchar(64), ISNULL(p.PayType, 0)) AS encounter_type_no, -- LIS PayType；置信度:中
    COALESCE(NULLIF(p.CardNO, ''), NULLIF(p.MedicalNo, ''), CONVERT(varchar(64), p.PatietntId)) AS person_id, -- 卡号/病历号回退到 LIS 患者流水；置信度:中
    CASE WHEN p.PayType = 6 THEN 'ZY-' WHEN p.PayType = 5 THEN 'MZ-' WHEN p.PayType = 4 THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS encounter_id, -- 支付类型与就诊号组合为跨场景就诊标识；置信度:中
    CONVERT(varchar(64), p.PatietntId) AS medtech_rpt_result_no, -- 关联结果序号；置信度:中
    CONVERT(varchar(64), xg.XJID) AS bacteria_id, -- 菌种 ID；置信度:高
    COALESCE(NULLIF(xo.SPName, ''), CONVERT(varchar(64), xg.XJID)) AS bacteria_code, -- 菌种拼音/源 ID；置信度:中
    CONVERT(varchar(64), xg.XJID) AS bacteria_no, -- 菌种编码；置信度:高
    NULLIF(xo.SPName, '') AS bacteria_abbrev_eng_name, -- 菌种缩写；置信度:中
    NULL AS bacteria_eng_name, -- 源结构未提供可确认字段；置信度:低
    COALESCE(NULLIF(xo.Remark, ''), NULLIF(xo.IdName, ''), NULLIF(xo.SPName, '')) AS bacteria_name, -- 菌种名称；置信度:中
    COALESCE(p.RepDate, p.InputDate) AS rpt_result_at, -- 菌种检出/报告时间；置信度:中
    NULL AS multi_drug_resistant_flag, -- 源结构未提供可确认字段；置信度:低
    NULL AS multiple_resistant_code, -- 源结构未提供可确认字段；置信度:低
    NULL AS multiple_resistant_no, -- 源结构未提供可确认字段；置信度:低
    NULL AS multiple_resistant_name, -- 源结构未提供可确认字段；置信度:低
    NULLIF(xg.JiLiang, '') AS bacterial_quantity_level, -- XJ 菌量字段；置信度:中
    NULLIF(xg.bili, '') AS colony_count_desc, -- XJ 比例/菌落描述；置信度:低
    NULLIF(xg.other, '') AS bacteria_evaluation, -- XJ 其他鉴定说明；置信度:中
    NULLIF(xg.other, '') AS bacteria_memo, -- XJ 其他说明；置信度:低
    NULLIF(xg.YiJunHuanZhiJin, '') AS drug_rss_mech_desc, -- XJ 抑菌环直径信息；置信度:低
    NULLIF(p.LabCheck, '') AS evaluation_content, -- 报告综合评价/备注；置信度:低
    NULL AS infectious_disease_rpt_no, -- 源结构未提供可确认字段；置信度:低
    CASE WHEN ISNULL(p.Fee, 0) > 0 THEN '1' ELSE '0' END AS charge_flag, -- 收费金额判断；置信度:中
    '0' AS hospital_soid, -- 无机构 SOID 源字段，按平台默认值 0；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，按平台默认值 0；置信度:低
    0 AS is_del, -- 源端为有效业务记录；置信度:中
    p.InputDate AS created_at, -- 采用源记录业务时间；置信度:中
    p.InputDate AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值 0；置信度:低
    'LIS' AS sys_data_source, -- 平台扩展来源系统常量；置信度:中
    0 AS is_sync, -- 平台扩展同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    p.InputDate AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM [ndlmis15].[dbo].[Pat_patient] p WITH (NOLOCK)
CROSS APPLY (
    SELECT x0.XJID, MAX(x0.JiLiang) AS JiLiang, MAX(x0.bili) AS bili,
           MAX(x0.other) AS other, MAX(x0.YiJunHuanZhiJin) AS YiJunHuanZhiJin
    FROM [ndlmis15].[dbo].[XJ] x0 WITH (NOLOCK)
    WHERE x0.CheckNoId = p.CheckNoId AND x0.checkId = p.CheckId AND x0.XJID IS NOT NULL
    GROUP BY x0.XJID
) xg
LEFT JOIN [ndlmis15].[dbo].[Organ] xo WITH (NOLOCK) ON xo.Id = xg.XJID
WHERE p.ReCheckMan > 0
  AND NULLIF(p.AppendNo, '') IS NOT NULL
  AND p.InputDate BETWEEN ${lowerbound} AND ${upperbound};

--- TARGET_TABLE: medtech_mis_drug_sens_result ---
-- MEDTECH_MIS_DRUG_SENS_RESULT（微生物药敏结果）
-- 映射率：86.8%（已匹配 33/38，未匹配 5；高 7，中 21，低 10）
-- 主源表：[ndlmis15].[dbo].[XJ] x
-- 候选源表：Pat_patient, Interface_EmrLISResult, XJ, Organ, Cod_Lab, Cod_Dep, Med_User, Pat_patinfo
-- 增量字段：p.InputDate BETWEEN ${lowerbound} AND ${upperbound}
-- 关联说明：按 LIS 患者报告流水关联结果，微生物链路按 CheckNoId + CheckId 关联 XJ，药敏再按 XJID 关联菌种。
-- 表关联：详见正文 JOIN / APPLY，未使用无依据的笛卡尔关联。
SELECT
    'MISDRUG-' + CONVERT(varchar(64), x.Id) AS drug_sens_result_id, -- XJ 药敏明细主键；置信度:高
    CONVERT(varchar(64), x.Id) AS drug_sens_result_no, -- XJ 药敏明细序号；置信度:高
    'MISAUT-' + CONVERT(varchar(64), p.PatietntId) + '-' + CONVERT(varchar(64), x.XJID) AS mis_rpt_aut_result_id, -- 关联菌种鉴定结果主键；置信度:高
    CONVERT(varchar(64), x.XJID) AS mis_rpt_aut_result_no, -- 关联菌种序号；置信度:中
    COALESCE(NULLIF(p.CardNO, ''), NULLIF(p.MedicalNo, ''), CONVERT(varchar(64), p.PatietntId)) AS person_id, -- 卡号/病历号回退到 LIS 患者流水；置信度:中
    CASE WHEN p.PayType = 6 THEN 'ZY-' WHEN p.PayType = 5 THEN 'MZ-' WHEN p.PayType = 4 THEN 'TJ-' ELSE 'QT-' END + COALESCE(NULLIF(p.MedicalNo, ''), NULLIF(p.PatientNo, ''), CONVERT(varchar(64), p.PatietntId)) AS encounter_id, -- 支付类型与就诊号组合为跨场景就诊标识；置信度:中
    COALESCE(NULLIF(oa.SPName, ''), CONVERT(varchar(64), x.KSSID)) AS antibiotic_code, -- 抗生素拼音/源 ID；置信度:中
    CONVERT(varchar(64), ISNULL(x.KSSID, 0)) AS antibiotic_no, -- 抗生素源编码；置信度:高
    COALESCE(NULLIF(oa.Remark, ''), NULLIF(oa.IdName, ''), NULLIF(oa.SPName, ''), '') AS antibiotic_name, -- 抗生素名称；置信度:高
    NULLIF(oa.SPName, '') AS antibiotic_abbr, -- 抗生素缩写；置信度:中
    COALESCE(NULLIF(x.MingGanDu, ''), '') AS ast_result, -- XJ 敏感度结果；置信度:高
    NULLIF(x.MIC, '') AS ast_result2, -- XJ MIC 定量结果；置信度:高
    COALESCE(NULLIF(LTRIM(RTRIM(ISNULL(x.peak1, '') + ' ' + ISNULL(x.peak2, ''))), ''), '-') AS ast_ref_value, -- XJ 药敏参考范围；置信度:中
    NULL AS ast_unit, -- 源结构未提供可确认字段；置信度:低
    NULL AS drug_sens_method_code, -- 源结构未提供可确认字段；置信度:低
    NULL AS drug_sens_method_no, -- 源结构未提供可确认字段；置信度:低
    NULL AS drug_sens_method_name, -- 源结构未提供可确认字段；置信度:低
    NULL AS drug_sens_method_abbr, -- 源结构未提供可确认字段；置信度:低
    COALESCE(p.RepDate, p.InputDate) AS drug_sens_result_at, -- 药敏报告时间；置信度:中
    CASE WHEN x.MingGanDu IN ('敏感', 'S') THEN 'S' WHEN x.MingGanDu IN ('中介', 'I') THEN 'I' WHEN x.MingGanDu IN ('耐药', 'R') THEN 'R' ELSE x.MingGanDu END AS drug_sens_result_code, -- 药敏结果标准化；置信度:中
    COALESCE(CASE WHEN x.MingGanDu IN ('敏感', 'S') THEN 'S' WHEN x.MingGanDu IN ('中介', 'I') THEN 'I' WHEN x.MingGanDu IN ('耐药', 'R') THEN 'R' ELSE NULLIF(x.MingGanDu, '') END, '') AS result_no, -- 药敏结果编码标准化；置信度:中
    COALESCE(CASE WHEN x.MingGanDu IN ('敏感', 'S') THEN '敏感' WHEN x.MingGanDu IN ('中介', 'I') THEN '中介' WHEN x.MingGanDu IN ('耐药', 'R') THEN '耐药' ELSE NULLIF(x.MingGanDu, '') END, '') AS result_name, -- 药敏结果名称标准化；置信度:中
    NULLIF(x.MIC, '') AS ast_result2_no, -- MIC 定量结果作为解释编码；置信度:低
    NULLIF(x.MIC, '') AS ast_result2_name, -- MIC 定量结果作为解释名称；置信度:低
    CASE WHEN ISNULL(p.Fee, 0) > 0 THEN '1' ELSE '0' END AS charge_flag, -- 收费金额判断；置信度:中
    CONVERT(varchar(64), x.Id) AS seq_no, -- XJ 明细顺序；置信度:中
    '0' AS hospital_soid, -- 无机构 SOID 源字段，按平台默认值 0；置信度:低
    '0' AS sys_soid, -- 无系统 SOID 源字段，按平台默认值 0；置信度:低
    0 AS is_del, -- 源端为有效业务记录；置信度:中
    p.InputDate AS created_at, -- 采用源记录业务时间；置信度:中
    p.InputDate AS modified_at, -- 采用源记录业务时间；置信度:中
    '0' AS hosp_scope_soid, -- 平台扩展字段默认值 0；置信度:低
    'LIS' AS sys_data_source, -- 平台扩展来源系统常量；置信度:中
    0 AS is_sync, -- 平台扩展同步标志默认值；置信度:中
    GETDATE() AS local_created_at, -- 抽取执行时间；置信度:中
    GETDATE() AS local_modified_at, -- 抽取执行时间；置信度:中
    p.InputDate AS source_table_created_at, -- 源记录业务时间；置信度:中
    GETDATE() AS local_table_created_at -- 本地落表时间；置信度:中
FROM [ndlmis15].[dbo].[Pat_patient] p WITH (NOLOCK)
INNER JOIN [ndlmis15].[dbo].[XJ] x WITH (NOLOCK) ON x.CheckNoId = p.CheckNoId AND x.checkId = p.CheckId
LEFT JOIN [ndlmis15].[dbo].[Organ] oa WITH (NOLOCK) ON oa.Id = x.KSSID
WHERE p.ReCheckMan > 0
  AND NULLIF(p.AppendNo, '') IS NOT NULL
  AND x.XJID IS NOT NULL
  AND x.KSSID IS NOT NULL
  AND p.InputDate BETWEEN ${lowerbound} AND ${upperbound};
