-- 输血信息管理系统到 HDW 输血域字段映射 SQL（纯 SELECT 映射脚本）
-- 来源结构：source_输血信息管理系统数据库结构_ocr.md
-- 目标结构：target_HDW表结构说明_输血.md
-- 规则：不生成插入语句；每段 SELECT 头部包含映射率、主源表、候选源表和表关联。

-- BLD_TRANSFUSION_REQ（输血申请单）
-- 映射率：57.5%（已匹配 46/80，未匹配 34；高 20，中 24，低 36）
-- 主源表：ApplyBloodRecord abr
-- 候选源表：ApplyBloodRecord, PatientHospitalStatus, Patient, Person, Department, Unit, BloodType, SystemAttribute, Diagnose, Employee
-- 关联说明：主源表 ApplyBloodRecord；通过 patientHospitalStatus 关联就诊/患者，通过申请科室、申请医生、血型、Rh、单位等外键补充维度字段
-- 表关联：
--   LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id；申请科室关联
--   LEFT JOIN Department exec_dept ON abr.execDepartment = exec_dept.id；执行/检查科室关联
--   LEFT JOIN Unit unit ON abr.unit = unit.id；申请血量单位关联
--   LEFT JOIN BloodType req_bt ON abr.applyBloodType = req_bt.id；申请血液分类关联；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
--   LEFT JOIN SystemAttribute abo_attr ON abr.applyBloodGroup = abo_attr.id；申请 ABO 字典关联
--   LEFT JOIN SystemAttribute rh_attr ON abr.applyRh = rh_attr.id；申请 Rh 字典关联
--   LEFT JOIN Diagnose diag ON abr.clinicalDiagnose = diag.id；临床诊断关联
--   LEFT JOIN Employee req_emp ON abr.applyDoctor = req_emp.id；申请医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person req_emp_person ON req_emp.id = req_emp_person.id；申请医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee approve_emp ON abr.approveDoctor = approve_emp.id；审核/主治医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person approve_emp_person ON approve_emp.id = approve_emp_person.id；审核/主治医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee collect_emp ON abr.collectSpecimenEmployee = collect_emp.id；采血/采样人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person collect_emp_person ON collect_emp.id = collect_emp_person.id；采血/采样人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee op_emp ON abr.operator = op_emp.id；操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id；操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
SELECT
    abr.id AS BLD_TRANSFUSION_REQ_ID, -- 申请单主键；置信度:高
    phs.id AS ENCOUNTER_ID, -- 就诊记录主键；置信度:高
    phs.patientType AS ENCOUNTER_TYPE_CODE, -- 就诊类型外键；置信度:中
    phs.patientType AS ENCOUNTER_TYPE_NO, -- 就诊类型外键；置信度:中
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构仅有 PatientHospitalStatus.patientType 外键，名称需字典补充
    phs.registerNo AS ENC_REG_SEQ_NO, -- 挂号流水号；置信度:高
    per.id AS PERSON_ID, -- 人员主键；置信度:高
    per.name AS FULL_NAME, -- 患者姓名；置信度:高
    COALESCE(pat.inpatientNo, pat.outpatientNo, pat.pid) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/PID 兜底
    pat.outpatientNo AS OUTP_MED_RECORD_NO, -- 门诊号；置信度:高
    pat.inpatientNo AS INP_MED_RECORD_NO, -- 住院号；置信度:高
    pat.birthorder AS NEWBORN_NO, -- 出生顺序/婴儿序号；置信度:中
    abr.applyNo AS HIS_REQ_NO, -- HIS/源申请号；置信度:高
    abr.applyBloodType AS REQ_TYPE_CODE, -- 申请血液分类；置信度:中
    req_bt.name AS REQ_TYPE_NAME, -- 血液分类名称兜底；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    abr.applyDatetime AS REQ_AT, -- 申请时间；置信度:高
    req_dept.code AS REQ_DEPT_CODE, -- 申请科室编码；置信度:高
    req_dept.code AS REQ_DEPT_NO, -- 申请科室编码；置信度:高
    req_dept.name AS REQ_DEPT_NAME, -- 申请科室名称；置信度:高
    NULL AS REQ_WARD_CODE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS REQ_WARD_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS REQ_WARD_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.bedNo AS BED_NO, -- 床号；置信度:高
    req_emp.id AS REQ_DOCTOR_BY, -- 申请医生关联；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    req_emp.employeeNo AS REQ_DOCTOR_BY_NO, -- 申请医生编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    req_emp_person.name AS REQ_DOCTOR_BY_NAME, -- 申请医生姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    exec_dept.code AS EXAM_DEPT_CODE, -- 执行/检查科室编码；置信度:中
    exec_dept.code AS EXAM_DEPT_NO, -- 执行/检查科室编码；置信度:中
    exec_dept.name AS EXAM_DEPT_NAME, -- 执行/检查科室名称；置信度:中
    NULL AS VOID_BY, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS VOID_BY_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS VOID_AT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.backFlag AS CONFIRM_FLAG, -- 医嘱作废标记反推确认/作废状态；置信度:低；语义需确认
    abr.importantRank AS URGENT_FLAG, -- 紧急程度；置信度:高
    diag.name AS PAST_DISEASE_DESC, -- 临床诊断名称；置信度:中
    abr.usePurpose AS EXAM_PURPOSE_DESC, -- 用血目的外键；置信度:中
    NULL AS BT_CONSENT_FLAG, -- 未匹配；置信度:低；源结构未见明确标志字段
    NULL AS BT_LOCATION_CODE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BT_LOCATION_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BT_LOCATION_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.usingDatetime AS BT_AT, -- 用血时间；置信度:高
    approve_emp.id AS SUPERIOR_DOCTOR_BY, -- 主治/上级医生；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    approve_emp.employeeNo AS SUPERIOR_DOCTOR_BY_NO, -- 主治/上级医生编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    approve_emp_person.name AS SUPERIOR_DOCTOR_BY_NAME, -- 主治/上级医生姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    NULL AS DIRECTOR_DOCTOR_BY, -- 未匹配；置信度:低；源结构未见主任医生字段
    NULL AS DIRECTOR_DOCTOR_BY_NO, -- 未匹配；置信度:低；源结构未见主任医生字段
    NULL AS DIRECTOR_DOCTOR_BY_NAME, -- 未匹配；置信度:低；源结构未见主任医生字段
    abr.applyBloodGroup AS PAT_BLD_TYPE, -- 申请 ABO；置信度:中
    abr.applyBloodGroup AS PAT_BLD_TYPE_NO, -- 申请 ABO；置信度:中
    abo_attr.name AS PAT_BLD_TYPE_NAME, -- ABO 字典名称；置信度:中
    abr.applyRh AS RH_BLD_TYPE, -- 申请 Rh；置信度:中
    abr.applyRh AS RH_BLD_TYPE_NO, -- 申请 Rh；置信度:中
    rh_attr.name AS RH_BLD_TYPE_NAME, -- Rh 字典名称；置信度:中
    NULL AS BLD_ANTIBODY_SCREENING, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS HBSAG, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.useStatus AS REQ_STATUS_NO, -- 申请使用状态；置信度:高
    NULL AS REQ_STATUS_NAME, -- 未匹配；置信度:低；源结构仅有 ApplyBloodRecord.useStatus 外键，状态名称需字典补充
    NULL AS HIV, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS ANTI_HCV, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS SYPHILIS, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS PLT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS PAST_MAT_HX, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS HGB, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS HCT_PERCENT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS ALT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.bloodHistory AS BT_HX, -- 输血史；置信度:高
    NULL AS RESERVE_BLD_APPT_CODE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.useStatus AS REQ_STATUS, -- 申请使用状态；置信度:高
    abr.acceptSpecimenDatetime AS REQ_RECEIVE_AT, -- 接收标本时间；置信度:中
    NULL AS REQ_RECEIVE_BY, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS REQ_RECEIVE_BY_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS REQ_RECEIVE_BY_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS REQ_RECEIVE_STATUS, -- 未匹配；置信度:低；源结构仅有状态外键或未见状态名称，需字典补充
    NULL AS REQ_RECEIVE_STATUS_NO, -- 未匹配；置信度:低；源结构仅有状态外键或未见状态名称，需字典补充
    NULL AS REQ_RECEIVE_STATUS_NAME, -- 未匹配；置信度:低；源结构仅有状态外键或未见状态名称，需字典补充
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM ApplyBloodRecord abr
LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id -- 申请科室关联
LEFT JOIN Department exec_dept ON abr.execDepartment = exec_dept.id -- 执行/检查科室关联
LEFT JOIN Unit unit ON abr.unit = unit.id -- 申请血量单位关联
LEFT JOIN BloodType req_bt ON abr.applyBloodType = req_bt.id -- 申请血液分类关联；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
LEFT JOIN SystemAttribute abo_attr ON abr.applyBloodGroup = abo_attr.id -- 申请 ABO 字典关联
LEFT JOIN SystemAttribute rh_attr ON abr.applyRh = rh_attr.id -- 申请 Rh 字典关联
LEFT JOIN Diagnose diag ON abr.clinicalDiagnose = diag.id -- 临床诊断关联
LEFT JOIN Employee req_emp ON abr.applyDoctor = req_emp.id -- 申请医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person req_emp_person ON req_emp.id = req_emp_person.id -- 申请医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee approve_emp ON abr.approveDoctor = approve_emp.id -- 审核/主治医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person approve_emp_person ON approve_emp.id = approve_emp_person.id -- 审核/主治医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee collect_emp ON abr.collectSpecimenEmployee = collect_emp.id -- 采血/采样人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person collect_emp_person ON collect_emp.id = collect_emp_person.id -- 采血/采样人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee op_emp ON abr.operator = op_emp.id -- 操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id -- 操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
;

-- BLD_TRANSFUSION_REQ_ITEM（输血申请项目）
-- 映射率：62.2%（已匹配 23/37，未匹配 14；高 11，中 11，低 15）
-- 主源表：ApplyBloodRecord abr
-- 候选源表：ApplyBloodRecord, PatientHospitalStatus, Patient, Person, Department, Unit, BloodType, SystemAttribute, Diagnose, Employee
-- 关联说明：主源表 ApplyBloodRecord；一张申请单按申请血液分类/申请量生成申请项目映射
-- 表关联：
--   LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id；申请科室关联
--   LEFT JOIN Department exec_dept ON abr.execDepartment = exec_dept.id；执行/检查科室关联
--   LEFT JOIN Unit unit ON abr.unit = unit.id；申请血量单位关联
--   LEFT JOIN BloodType req_bt ON abr.applyBloodType = req_bt.id；申请血液分类关联；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
--   LEFT JOIN SystemAttribute abo_attr ON abr.applyBloodGroup = abo_attr.id；申请 ABO 字典关联
--   LEFT JOIN SystemAttribute rh_attr ON abr.applyRh = rh_attr.id；申请 Rh 字典关联
--   LEFT JOIN Diagnose diag ON abr.clinicalDiagnose = diag.id；临床诊断关联
--   LEFT JOIN Employee req_emp ON abr.applyDoctor = req_emp.id；申请医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person req_emp_person ON req_emp.id = req_emp_person.id；申请医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee approve_emp ON abr.approveDoctor = approve_emp.id；审核/主治医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person approve_emp_person ON approve_emp.id = approve_emp_person.id；审核/主治医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee collect_emp ON abr.collectSpecimenEmployee = collect_emp.id；采血/采样人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person collect_emp_person ON collect_emp.id = collect_emp_person.id；采血/采样人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee op_emp ON abr.operator = op_emp.id；操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id；操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
SELECT
    CONCAT(abr.id, '_', abr.applyBloodType) AS REQ_ITEM_ID, -- 多字段兜底；置信度:中；源无独立申请项目表，用申请单+血液分类构造
    abr.id AS BLD_TRANSFUSION_REQ_ID, -- 申请单主键；置信度:高
    NULL AS ENCOUNTER_ID, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS ENCOUNTER_TYPE_CODE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS ENCOUNTER_TYPE_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS ENC_REG_SEQ_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS PERSON_ID, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS FULL_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS OUTP_MED_RECORD_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS INP_MED_RECORD_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.applyDatetime AS REQ_AT, -- 申请时间；置信度:高
    abr.applyBloodType AS BLD_TRANSFUSION_REQ_ITEM_NO, -- 申请血液分类作为项目序号；置信度:中
    req_dept.code AS REQ_DEPT_CODE, -- 申请科室编码；置信度:高
    req_dept.code AS REQ_DEPT_NO, -- 申请科室编码；置信度:高
    req_dept.name AS REQ_DEPT_NAME, -- 申请科室名称；置信度:高
    NULL AS REQ_WARD_CODE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS REQ_WARD_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS REQ_WARD_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    abr.bedNo AS BED_NO, -- 床号；置信度:高
    req_emp.id AS REQ_DOCTOR_BY, -- 申请医生关联；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    req_emp.employeeNo AS REQ_DOCTOR_BY_NO, -- 申请医生编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    req_emp_person.name AS REQ_DOCTOR_BY_NAME, -- 申请医生姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    abr.applyBloodType AS ITEM_TYPE_CODE, -- 申请血液分类；置信度:中
    abr.applyBloodType AS ITEM_CODE, -- 申请血液分类；置信度:中
    abr.applyBloodType AS ITEM_NO, -- 申请血液分类；置信度:中
    req_bt.name AS ITEM_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    abr.applyAmount AS ITEM_QTY, -- 申请血量；置信度:高
    unit.name AS ITEM_UNIT, -- 申请单位名称；置信度:中
    abr.importantRank AS URGENT_FLAG, -- 紧急程度；置信度:高
    abr.useStatus AS REQ_STATUS_CODE, -- 申请状态；置信度:高
    abr.useStatus AS REQ_STATUS_FLAG, -- 申请状态；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM ApplyBloodRecord abr
LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id -- 申请科室关联
LEFT JOIN Department exec_dept ON abr.execDepartment = exec_dept.id -- 执行/检查科室关联
LEFT JOIN Unit unit ON abr.unit = unit.id -- 申请血量单位关联
LEFT JOIN BloodType req_bt ON abr.applyBloodType = req_bt.id -- 申请血液分类关联；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
LEFT JOIN SystemAttribute abo_attr ON abr.applyBloodGroup = abo_attr.id -- 申请 ABO 字典关联
LEFT JOIN SystemAttribute rh_attr ON abr.applyRh = rh_attr.id -- 申请 Rh 字典关联
LEFT JOIN Diagnose diag ON abr.clinicalDiagnose = diag.id -- 临床诊断关联
LEFT JOIN Employee req_emp ON abr.applyDoctor = req_emp.id -- 申请医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person req_emp_person ON req_emp.id = req_emp_person.id -- 申请医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee approve_emp ON abr.approveDoctor = approve_emp.id -- 审核/主治医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person approve_emp_person ON approve_emp.id = approve_emp_person.id -- 审核/主治医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee collect_emp ON abr.collectSpecimenEmployee = collect_emp.id -- 采血/采样人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person collect_emp_person ON collect_emp.id = collect_emp_person.id -- 采血/采样人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee op_emp ON abr.operator = op_emp.id -- 操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id -- 操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
;

-- BLD_TRANSFUSION（输血报告）
-- 映射率：76.1%（已匹配 54/71，未匹配 17；高 17，中 35，低 19）
-- 主源表：BloodStockTransaction tx
-- 候选源表：BloodStockTransaction, ApplyBloodRecord, PatientHospitalStatus, Patient, Person, BloodCross, BloodStore, BloodProduce, BloodType, SystemAttribute, BloodSource, Department, Unit, Employee
-- 关联说明：主源表 BloodStockTransaction；关联申请单、交叉配血、库存、血制品、血源、科室和人员
-- 表关联：
--   LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id；操作记录关联申请单
--   LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN BloodCross bc ON tx.bloodCross = bc.id；操作记录关联交叉配血
--   LEFT JOIN BloodStore store ON tx.bloodStore = store.bloodStore_id；操作记录关联血液库存
--   LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id；库存关联血液制品
--   LEFT JOIN BloodType btp ON bp.bloodType = btp.id；血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
--   LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id；血制品 ABO 字典关联
--   LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id；血制品 Rh 字典关联
--   LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id；库存血源关联
--   LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id；执行科室关联
--   LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id；申请科室关联
--   LEFT JOIN Unit unit ON abr.unit = unit.id；申请/输血量单位关联
--   LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id；发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id；发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id；取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id；取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee tx_approve_emp ON tx.approveEmployee = tx_approve_emp.id；发血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person tx_approve_emp_person ON tx_approve_emp.id = tx_approve_emp_person.id；发血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee op_emp ON tx.operator = op_emp.id；操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id；操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id；配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id；配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id；配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id；配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
SELECT
    COALESCE(tx.id, bc.id) AS BLD_TRANFUSION_ID, -- 多字段兜底；置信度:高；发血/配血记录主键
    tx.stockTransactionNo AS BLD_TRANFUSION_NO, -- 单据号；置信度:高
    phs.id AS ENCOUNTER_ID, -- 就诊记录主键；置信度:高
    phs.patientType AS ENCOUNTER_TYPE_CODE, -- 就诊类型外键；置信度:中
    phs.patientType AS ENCOUNTER_TYPE_NO, -- 就诊类型外键；置信度:中
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构仅有 PatientHospitalStatus.patientType 外键，名称需字典补充
    phs.registerNo AS ENC_REG_SEQ_NO, -- 挂号流水号；置信度:高
    per.id AS PERSON_ID, -- 人员主键；置信度:高
    COALESCE(pat.inpatientNo, pat.outpatientNo, pat.pid) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/PID 兜底
    pat.outpatientNo AS OUTP_MED_RECORD_NO, -- 门诊号；置信度:高
    pat.inpatientNo AS INP_MED_RECORD_NO, -- 住院号；置信度:高
    pat.birthorder AS NEWBORN_NO, -- 出生顺序/婴儿序号；置信度:中
    abr.applyNo AS CLIN_REQ_NO, -- 申请号；置信度:高
    abr.docNum AS CLIN_ORDER_ID, -- 医嘱号；置信度:高
    abr.docNum AS CLIN_ORDER_ITEM_ID, -- 源无独立医嘱项，暂用医嘱号；置信度:中
    abr.docNum AS CLI_ORDER_NO, -- 医嘱号；置信度:高
    abr.docNum AS CLI_ORDER_ITEM_NO, -- 源无独立医嘱项，暂用医嘱号；置信度:中
    abr.applyNo AS HIS_REQ_NO, -- 申请号；置信度:高
    NULL AS RHE_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    bp.bloodGroup AS ABO_BLD_TYPE_CODE, -- 血制品 ABO；置信度:中
    bp.bloodGroup AS ABO_BLD_TYPE_NO, -- 血制品 ABO；置信度:中
    abo_attr.name AS ABO_BLD_TYPE_NAME, -- ABO 字典名称；置信度:中
    bp.rh AS RHD_BLD_TYPE_CODE, -- 血制品 Rh；置信度:中
    bp.rh AS RHD_BLD_TYPE_NO, -- 血制品 Rh；置信度:中
    rh_attr.name AS RHD_BLD_TYPE_NAME, -- Rh 字典名称；置信度:中
    store.donorNo AS BLD_DONATION_NO, -- 献血/捐献编码；置信度:高
    COALESCE(store.customNo, bp.bloodProduceNo) AS BLD_COMPONENT_NO, -- 多字段兜底；置信度:高；成分编号/血制品号
    btp.name AS BLD_COMPONENT_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    COALESCE(bp.capacity, abr.applyAmount) AS BLD_TRAN_VOL, -- 多字段兜底；置信度:中；血制品容量/申请量兜底
    COALESCE(unit.name, abr.unit) AS BLD_TRAN_VOL_UNIT, -- 多字段兜底；置信度:中；单位名称/单位外键
    tx.outDatetime AS BLD_RECEIVE_CHECK_AT, -- 发血/接收核对时间；置信度:中
    get_emp.id AS BLD_RECEIVE_CHECK_1_BY, -- 取血人；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    get_emp.employeeNo AS BLD_RECEIVE_CHECK_1_BY_NO, -- 取血人编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    get_emp_person.name AS BLD_RECEIVE_CHECK_1_BY_NAME, -- 取血人姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp.id AS BLD_RECEIVE_CHECK_2_BY, -- 审核员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp.employeeNo AS BLD_RECEIVE_CHECK_2_BY_NO, -- 审核员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp_person.name AS BLD_RECEIVE_CHECK_2_BY_NAME, -- 审核员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    out_emp.id AS BLD_TRANFUSION_BY, -- 发血/输血执行人；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    out_emp.employeeNo AS BLD_TRANFUSION_BY_NO, -- 发血/输血执行人编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    out_emp_person.name AS BLD_TRANFUSION_BY_NAME, -- 发血/输血执行人姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp.id AS BLD_TRANFUSION_CHECK_BY, -- 输血核对人；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp.employeeNo AS BLD_TRANFUSION_CHECK_BY_NO, -- 输血核对人编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp_person.name AS BLD_TRANFUSION_CHECK_BY_NAME, -- 输血核对人姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx.outDatetime AS BLD_TRANFUSION_START_AT, -- 发血时间作为输血开始时间兜底；置信度:中
    tx.approveDatetime AS BLD_TRANFUSION_END_AT, -- 审核时间作为结束时间兜底；置信度:低；语义需确认
    tx_approve_emp.id AS END_BY, -- 结束/审核人；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp.employeeNo AS END_BY_NO, -- 结束/审核人编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx_approve_emp_person.name AS END_BY_NAME, -- 结束/审核人姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx.action AS BLD_TRANFUSION_STATUS, -- 单据状态；置信度:中
    tx.action AS BLD_TRANFUSION_STATUS_NO, -- 单据状态；置信度:中
    NULL AS BLD_TRANFUSION_STATUS_NAME, -- 未匹配；置信度:低；源结构仅有 BloodStockTransaction.action 外键，状态名称需字典补充
    NULL AS DRIP_RATE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BLD_TRANFUSION_FLAG, -- 未匹配；置信度:低；源结构未见明确标志字段
    NULL AS BLD_TRANFUSION_NATURE_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BLD_TRANFUSION_NATURE_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BLD_TRANFUSION_COUNT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    tx.reason AS BLD_TRANFUSION_REASON_DESC, -- 原因；置信度:高
    tx.reason AS BLD_TRANFUSION_PROCESS_DESC, -- 过程描述兜底；置信度:中
    store.bloodNo AS BLD_BAGS_BARCODE_NO, -- 血袋编号；置信度:高
    NULL AS BLD_TRAN_REACT_FLAG, -- 未匹配；置信度:低；源结构未见输血反应记录表/反应标志字段
    NULL AS BLD_TRAN_INDICATOR_DESC, -- 未匹配；置信度:低；源结构未见对应描述字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM BloodStockTransaction tx
LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id -- 操作记录关联申请单
LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN BloodCross bc ON tx.bloodCross = bc.id -- 操作记录关联交叉配血
LEFT JOIN BloodStore store ON tx.bloodStore = store.bloodStore_id -- 操作记录关联血液库存
LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id -- 库存关联血液制品
LEFT JOIN BloodType btp ON bp.bloodType = btp.id -- 血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id -- 血制品 ABO 字典关联
LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id -- 血制品 Rh 字典关联
LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id -- 库存血源关联
LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id -- 执行科室关联
LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id -- 申请科室关联
LEFT JOIN Unit unit ON abr.unit = unit.id -- 申请/输血量单位关联
LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id -- 发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id -- 发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id -- 取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id -- 取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee tx_approve_emp ON tx.approveEmployee = tx_approve_emp.id -- 发血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person tx_approve_emp_person ON tx_approve_emp.id = tx_approve_emp_person.id -- 发血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee op_emp ON tx.operator = op_emp.id -- 操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id -- 操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id -- 配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id -- 配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id -- 配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id -- 配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
;

-- BLD_GROUP_TEST（血型鉴定）
-- 映射率：65.2%（已匹配 43/66，未匹配 23；高 14，中 25，低 27）
-- 主源表：BloodTest bt
-- 候选源表：BloodTest, ApplyBloodRecord, Blood, SystemAttribute, Unit, PatientHospitalStatus, Patient, Person, Employee, Department
-- 关联说明：主源表 BloodTest；通过申请单补齐患者/医嘱，通过 Blood/SystemAttribute 补齐血型结果
-- 表关联：
--   LEFT JOIN ApplyBloodRecord abr ON bt.applyBloodRecord = abr.id；验血记录关联申请单
--   LEFT JOIN Blood blood ON bt.blood = blood.id；验血记录关联血型/血液记录
--   LEFT JOIN SystemAttribute blood_type_attr ON blood.type = blood_type_attr.id；血型结果字典关联
--   LEFT JOIN SystemAttribute rh_attr ON abr.applyRh = rh_attr.id；申请 Rh 字典关联，用于 Rh 结果兜底
--   LEFT JOIN Unit unit ON abr.unit = unit.id；申请量单位关联
--   LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN Employee collect_emp ON abr.collectSpecimenEmployee = collect_emp.id；采集员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person collect_emp_person ON collect_emp.id = collect_emp_person.id；采集员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee test_emp ON bt.testEmployee = test_emp.id；检验员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person test_emp_person ON test_emp.id = test_emp_person.id；检验员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee audit_emp ON bt.approveEmployee = audit_emp.id；审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person audit_emp_person ON audit_emp.id = audit_emp_person.id；审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee req_emp ON abr.applyDoctor = req_emp.id；申请医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person req_emp_person ON req_emp.id = req_emp_person.id；申请医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id；申请科室关联
SELECT
    bt.id AS BLD_GROUP_TEST_ID, -- 验血记录主键；置信度:高
    phs.id AS ENCOUNTER_ID, -- 就诊记录主键；置信度:高
    phs.patientType AS ENCOUNTER_TYPE_CODE, -- 就诊类型外键；置信度:中
    phs.patientType AS ENCOUNTER_TYPE_NO, -- 就诊类型外键；置信度:中
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构仅有 PatientHospitalStatus.patientType 外键，名称需字典补充
    phs.registerNo AS ENC_REG_SEQ_NO, -- 挂号流水号；置信度:高
    per.id AS PERSON_ID, -- 人员主键；置信度:高
    COALESCE(pat.inpatientNo, pat.outpatientNo, pat.pid) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/PID 兜底
    abr.applyNo AS CLIN_REQ_NO, -- 申请号；置信度:高
    abr.docNum AS CLIN_ORDER_NO, -- 医嘱号；置信度:高
    abr.docNum AS CLIN_ORDER_ITEM_NO, -- 源无独立医嘱项，暂用医嘱号；置信度:中
    bt.id AS BLD_GROUP_TEST_RPT_NO, -- 血型鉴定报告号兜底；置信度:中
    abr.applyNo AS HIS_REQ_NO, -- 申请号；置信度:高
    req_dept.code AS REQ_DEPT_CODE, -- 申请科室编码；置信度:高
    req_dept.code AS REQ_DEPT_NO, -- 申请科室编码；置信度:高
    req_dept.name AS REQ_DEPT_NAME, -- 申请科室名称；置信度:高
    req_emp.id AS REQ_DOC_BY, -- 申请医生关联；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    req_emp.employeeNo AS REQ_DOC_NO, -- 申请医生编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    req_emp_person.name AS REQ_DOC_NAME, -- 申请医生姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    collect_emp.id AS COLLECT_DOC_BY, -- 采集员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    collect_emp.employeeNo AS COLLECT_DOC_NO, -- 采集员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    collect_emp_person.name AS COLLECT_DOC_NAME, -- 采集员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    abr.acceptSpecimenDatetime AS COLLECT_AT, -- 接受标本时间；置信度:中
    abr.applyNo AS SPECI_NO, -- 源未见血型鉴定标本号，暂用申请号；置信度:低；需确认
    test_emp.id AS TEST_DOC_BY, -- 检验员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    test_emp.employeeNo AS TEST_DOC_NO, -- 检验员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    test_emp_person.name AS TEST_DOC_NAME, -- 检验员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    bt.testDatetime AS TEST_START_AT, -- 检验时间；置信度:高
    bt.testMethod AS LABTEST_METHOD_CODE, -- 检验方法外键；置信度:中
    bt.testMethod AS LABTEST_METHOD_NO, -- 检验方法外键；置信度:中
    NULL AS LABTEST_METHOD_NAME, -- 未匹配；置信度:低；源结构仅有 BloodTest.testMethod 外键，方法名称需字典补充
    audit_emp.id AS AUDIT_DOC_BY, -- 审核员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    audit_emp.employeeNo AS AUDIT_DOC_NO, -- 审核员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    audit_emp_person.name AS AUDIT_DOC_NAME, -- 审核员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    bt.approveDatetime AS RPT_REVIEW_AT, -- 审核时间；置信度:高
    bt.approveDatetime AS RPT_RELEASE_AT, -- 报告发布时间兜底；置信度:中
    blood.type AS ABO_BLD_TYPE_CODE, -- 血型结果；置信度:中
    blood.type AS ABO_BLD_TYPE_NO, -- 血型结果；置信度:中
    blood_type_attr.name AS ABO_BLD_TYPE_NAME, -- 血型字典名称；置信度:中
    NULL AS ABO_REVERSE_BLD_TYPING_CODE, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS ABO_REVERSE_BLD_TYPING_NO, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    abr.applyRh AS RHD_BLD_TYPE_CODE, -- Rh 结果暂用申请 Rh；置信度:低；需确认
    abr.applyRh AS RHD_BLD_TYPE_NO, -- Rh 结果暂用申请 Rh；置信度:低；需确认
    rh_attr.name AS RHD_BLD_TYPE_NAME, -- Rh 名称暂用申请 Rh 字典；置信度:低；需确认
    NULL AS RHE_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS RHE_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS RHE_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS RHC_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS RHC_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS RHC_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS BLD_ANTIBODY_SCREENING_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS HBSAG_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS HCV_ANTIGEN_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS HIV_ANTIGEN_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS SYPHILIS_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS HCVCAG_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS A_CELL_ANTIGEN_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS B_CELL_ANTIGEN_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS A_CELL_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS B_CELL_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS O_CELL_DESC, -- 未匹配；置信度:低；源结构未见对应血型鉴定明细结果字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM BloodTest bt
LEFT JOIN ApplyBloodRecord abr ON bt.applyBloodRecord = abr.id -- 验血记录关联申请单
LEFT JOIN Blood blood ON bt.blood = blood.id -- 验血记录关联血型/血液记录
LEFT JOIN SystemAttribute blood_type_attr ON blood.type = blood_type_attr.id -- 血型结果字典关联
LEFT JOIN SystemAttribute rh_attr ON abr.applyRh = rh_attr.id -- 申请 Rh 字典关联，用于 Rh 结果兜底
LEFT JOIN Unit unit ON abr.unit = unit.id -- 申请量单位关联
LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN Employee collect_emp ON abr.collectSpecimenEmployee = collect_emp.id -- 采集员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person collect_emp_person ON collect_emp.id = collect_emp_person.id -- 采集员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee test_emp ON bt.testEmployee = test_emp.id -- 检验员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person test_emp_person ON test_emp.id = test_emp_person.id -- 检验员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee audit_emp ON bt.approveEmployee = audit_emp.id -- 审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person audit_emp_person ON audit_emp.id = audit_emp_person.id -- 审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee req_emp ON abr.applyDoctor = req_emp.id -- 申请医生关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person req_emp_person ON req_emp.id = req_emp_person.id -- 申请医生关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id -- 申请科室关联
;

-- BLD_CROSSMATCHING（交叉配血）
-- 映射率：82.7%（已匹配 43/52，未匹配 9；高 16，中 26，低 10）
-- 主源表：BloodCross bc
-- 候选源表：BloodCross, ApplyBloodRecord, BloodSample, BloodStore, BloodProduce, BloodType, SystemAttribute, Unit, PatientHospitalStatus, Patient, Person, Employee
-- 关联说明：主源表 BloodCross；通过申请单、血样和库存补齐患者、血制品、血型和人员
-- 表关联：
--   LEFT JOIN ApplyBloodRecord abr ON bc.applyBloodRecord = abr.id；交叉配血关联申请单
--   LEFT JOIN BloodSample sample ON bc.bloodSample = sample.bloodSample_id；交叉配血关联血样
--   LEFT JOIN BloodStore store ON bc.bloodStore = store.bloodStore_id；交叉配血关联血液库存
--   LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id；库存关联血液制品
--   LEFT JOIN BloodType btp ON bp.bloodType = btp.id；血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
--   LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id；血制品 ABO 字典关联
--   LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id；血制品 Rh 字典关联
--   LEFT JOIN Unit unit ON abr.unit = unit.id；申请量单位关联
--   LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id；配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id；配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id；配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id；配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
SELECT
    bc.id AS BLD_CROSSMATCHING_ID, -- 交叉配血主键；置信度:高
    phs.id AS ENCOUNTER_ID, -- 就诊记录主键；置信度:高
    phs.patientType AS ENCOUNTER_TYPE_CODE, -- 就诊类型外键；置信度:中
    phs.patientType AS ENCOUNTER_TYPE_NO, -- 就诊类型外键；置信度:中
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构仅有 PatientHospitalStatus.patientType 外键，名称需字典补充
    phs.registerNo AS ENC_REG_SEQ_NO, -- 挂号流水号；置信度:高
    per.id AS PERSON_ID, -- 人员主键；置信度:高
    COALESCE(pat.inpatientNo, pat.outpatientNo, pat.pid) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/PID 兜底
    pat.outpatientNo AS OUTP_MED_RECORD_NO, -- 门诊号；置信度:高
    pat.inpatientNo AS INP_MED_RECORD_NO, -- 住院号；置信度:高
    abr.applyNo AS CLIN_REQ_NO, -- 申请号；置信度:高
    abr.docNum AS CLIN_ORDER_NO, -- 医嘱号；置信度:高
    abr.docNum AS CLIN_ORDER_ITEM_NO, -- 源无独立医嘱项，暂用医嘱号；置信度:中
    bc.id AS BLD_CROSSMATCHING_RPT_NO, -- 交叉配血报告号兜底；置信度:中
    abr.applyNo AS HIS_REQ_NO, -- 申请号；置信度:高
    bp.bloodGroup AS ABO_BLD_TYPE_CODE, -- 血制品 ABO；置信度:中
    bp.bloodGroup AS ABO_BLD_TYPE_NO, -- 血制品 ABO；置信度:中
    abo_attr.name AS ABO_BLD_TYPE_NAME, -- ABO 字典名称；置信度:中
    bp.rh AS RHD_BLD_TYPE_CODE, -- 血制品 Rh；置信度:中
    bp.rh AS RHD_BLD_TYPE_NO, -- 血制品 Rh；置信度:中
    rh_attr.name AS RHD_BLD_TYPE_NAME, -- Rh 字典名称；置信度:中
    NULL AS RHE_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    store.donorNo AS BLD_DONATION_NO, -- 献血/捐献编码；置信度:高
    COALESCE(store.customNo, bp.bloodProduceNo) AS COMPONENT_NO, -- 多字段兜底；置信度:高；成分编号/血制品号
    btp.name AS COMPONENT_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    store.bloodNo AS BLD_BAG_NO, -- 血袋编号；置信度:高
    abr.applyAmount AS ITEM_QTY, -- 申请血量；置信度:高
    unit.name AS ITEM_UNIT, -- 单位名称；置信度:中
    bp.bloodGroup AS ABO_RECHECK_CODE, -- ABO 复核兜底；置信度:中
    bp.bloodGroup AS ABO_RECHECK_NO, -- ABO 复核兜底；置信度:中
    abo_attr.name AS ABO_RECHECK_NAME, -- ABO 字典名称；置信度:中
    bp.rh AS RHD_RECHECK_CODE, -- Rh 复核兜底；置信度:中
    bp.rh AS RHD_RECHECK_NO, -- Rh 复核兜底；置信度:中
    rh_attr.name AS RHD_RECHECK_NAME, -- Rh 字典名称；置信度:中
    bc.result AS BLD_CROSSMATCHING_TEST_DESC, -- 配血结果；置信度:中
    bc.crossDatetime AS BLD_CROSSMATCHING_TEST_AT, -- 配血时间；置信度:高
    cross_emp.id AS TEST_BY, -- 配血员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    cross_emp.employeeNo AS TEST_BY_NO, -- 配血员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    cross_emp_person.name AS TEST_BY_NAME, -- 配血员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    cross_approve_emp.id AS AUDIT_DOCTOR_BY, -- 配血审核员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    cross_approve_emp.employeeNo AS AUDIT_DOCTOR_BY_NO, -- 配血审核员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    cross_approve_emp_person.name AS AUDIT_DOCTOR_BY_NAME, -- 配血审核员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM BloodCross bc
LEFT JOIN ApplyBloodRecord abr ON bc.applyBloodRecord = abr.id -- 交叉配血关联申请单
LEFT JOIN BloodSample sample ON bc.bloodSample = sample.bloodSample_id -- 交叉配血关联血样
LEFT JOIN BloodStore store ON bc.bloodStore = store.bloodStore_id -- 交叉配血关联血液库存
LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id -- 库存关联血液制品
LEFT JOIN BloodType btp ON bp.bloodType = btp.id -- 血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id -- 血制品 ABO 字典关联
LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id -- 血制品 Rh 字典关联
LEFT JOIN Unit unit ON abr.unit = unit.id -- 申请量单位关联
LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id -- 配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id -- 配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id -- 配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id -- 配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
;

-- BLD_DISPENSE（发血）
-- 映射率：80.6%（已匹配 50/62，未匹配 12；高 17，中 31，低 14）
-- 主源表：BloodStockTransaction tx
-- 候选源表：BloodStockTransaction, ApplyBloodRecord, PatientHospitalStatus, Patient, Person, BloodCross, BloodStore, BloodProduce, BloodType, SystemAttribute, BloodSource, Department, Unit, Employee
-- 关联说明：主源表 BloodStockTransaction；关联申请单、交叉配血、库存、血制品、血源、科室和人员
-- 表关联：
--   LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id；操作记录关联申请单
--   LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN BloodCross bc ON tx.bloodCross = bc.id；操作记录关联交叉配血
--   LEFT JOIN BloodStore store ON tx.bloodStore = store.bloodStore_id；操作记录关联血液库存
--   LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id；库存关联血液制品
--   LEFT JOIN BloodType btp ON bp.bloodType = btp.id；血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
--   LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id；血制品 ABO 字典关联
--   LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id；血制品 Rh 字典关联
--   LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id；库存血源关联
--   LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id；执行科室关联
--   LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id；申请科室关联
--   LEFT JOIN Unit unit ON abr.unit = unit.id；申请/输血量单位关联
--   LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id；发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id；发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id；取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id；取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee tx_approve_emp ON tx.approveEmployee = tx_approve_emp.id；发血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person tx_approve_emp_person ON tx_approve_emp.id = tx_approve_emp_person.id；发血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee op_emp ON tx.operator = op_emp.id；操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id；操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id；配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id；配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id；配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id；配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
SELECT
    tx.id AS BLD_DISPENSE_ID, -- 发血/出库操作记录主键；置信度:高
    phs.id AS ENCOUNTER_ID, -- 就诊记录主键；置信度:高
    phs.patientType AS ENCOUNTER_TYPE_CODE, -- 就诊类型外键；置信度:中
    phs.patientType AS ENCOUNTER_TYPE_NO, -- 就诊类型外键；置信度:中
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构仅有 PatientHospitalStatus.patientType 外键，名称需字典补充
    phs.registerNo AS ENC_REG_SEQ_NO, -- 挂号流水号；置信度:高
    per.id AS PERSON_ID, -- 人员主键；置信度:高
    COALESCE(pat.inpatientNo, pat.outpatientNo, pat.pid) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/PID 兜底
    pat.outpatientNo AS OUTP_MED_RECORD_NO, -- 门诊号；置信度:高
    pat.inpatientNo AS INP_MED_RECORD_NO, -- 住院号；置信度:高
    abr.applyNo AS CLIN_REQ_NO, -- 申请号；置信度:高
    abr.docNum AS CLIN_ORDER_NO, -- 医嘱号；置信度:高
    abr.docNum AS CLIN_ORDER_ITEM_NO, -- 源无独立医嘱项，暂用医嘱号；置信度:中
    tx.bloodTest AS BLD_GROUP_EXAM_RPT_NO, -- 验血记录外键；置信度:中
    abr.applyNo AS HIS_REQ_NO, -- 申请号；置信度:高
    bp.bloodGroup AS ABO_BLD_TYPE_CODE, -- 血制品 ABO；置信度:中
    bp.bloodGroup AS ABO_BLD_TYPE_NO, -- 血制品 ABO；置信度:中
    abo_attr.name AS ABO_BLD_TYPE_NAME, -- ABO 字典名称；置信度:中
    bp.rh AS RHD_BLD_TYPE_CODE, -- 血制品 Rh；置信度:中
    bp.rh AS RHD_BLD_TYPE_NO, -- 血制品 Rh；置信度:中
    rh_attr.name AS RHD_BLD_TYPE_NAME, -- Rh 字典名称；置信度:中
    NULL AS RHE_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    store.donorNo AS BLD_DONATION_NO, -- 献血/捐献编码；置信度:高
    COALESCE(store.customNo, bp.bloodProduceNo) AS BLD_COMPONENT_NO, -- 多字段兜底；置信度:高；成分编号/血制品号
    btp.name AS BLD_COMPONENT_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    store.bloodNo AS BLD_BAG_NO, -- 血袋编号；置信度:高
    COALESCE(bp.capacity, abr.applyAmount) AS BLD_DISPENSE_VOL, -- 多字段兜底；置信度:中；血制品容量/申请量兜底
    COALESCE(unit.name, abr.unit) AS BLD_DISPENSE_VOL_UNIT, -- 多字段兜底；置信度:中；单位名称/单位外键
    bp.bloodGroup AS ABO_RECHECK_CODE, -- ABO 复核兜底；置信度:中
    bp.bloodGroup AS ABO_RECHECK_NO, -- ABO 复核兜底；置信度:中
    abo_attr.name AS ABO_RECHECK_NAME, -- ABO 字典名称；置信度:中
    bp.rh AS RHD_RECHECK_CODE, -- Rh 复核兜底；置信度:中
    bp.rh AS RHD_RECHECK_NO, -- Rh 复核兜底；置信度:中
    rh_attr.name AS RHD_RECHECK_NAME, -- Rh 字典名称；置信度:中
    bc.result AS BLD_CROSSMATCHING_TEST_DESC, -- 配血结果；置信度:中
    bc.crossDatetime AS BLD_CROSSMATCHING_TEST_AT, -- 配血时间；置信度:高
    cross_emp.id AS TEST_BY, -- 配血员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    cross_emp.employeeNo AS TEST_BY_NO, -- 配血员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    cross_emp_person.name AS TEST_BY_NAME, -- 配血员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    NULL AS RETEST_DOC_BY, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS RETEST_DOC_BY_NO, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS RETEST_DOC_BY_NAME, -- 未匹配；置信度:低；源结构未见可直接对应字段
    tx.outDatetime AS BLD_DISP_AT, -- 发血时间；置信度:高
    out_emp.id AS BLD_DISP_BY, -- 发血员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    out_emp.employeeNo AS BLD_DISP_BY_NO, -- 发血员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    out_emp_person.name AS BLD_DISP_BY_NAME, -- 发血员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    tx.outDatetime AS BLD_RECEIVE_AT, -- 发血时间作为接收时间兜底；置信度:中
    get_emp.id AS BLD_RECEIVE_BY, -- 取血/接收人员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    get_emp.employeeNo AS BLD_RECEIVE_BY_NO, -- 取血/接收人员编码；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    get_emp_person.name AS BLD_RECEIVE_BY_NAME, -- 取血/接收人员姓名；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    COALESCE(store.customNo, bp.bloodProduceNo) AS BLD_BREED_NO, -- 多字段兜底；置信度:高；成分编号/血制品号
    btp.name AS BLD_BREED_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM BloodStockTransaction tx
LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id -- 操作记录关联申请单
LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN BloodCross bc ON tx.bloodCross = bc.id -- 操作记录关联交叉配血
LEFT JOIN BloodStore store ON tx.bloodStore = store.bloodStore_id -- 操作记录关联血液库存
LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id -- 库存关联血液制品
LEFT JOIN BloodType btp ON bp.bloodType = btp.id -- 血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id -- 血制品 ABO 字典关联
LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id -- 血制品 Rh 字典关联
LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id -- 库存血源关联
LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id -- 执行科室关联
LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id -- 申请科室关联
LEFT JOIN Unit unit ON abr.unit = unit.id -- 申请/输血量单位关联
LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id -- 发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id -- 发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id -- 取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id -- 取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee tx_approve_emp ON tx.approveEmployee = tx_approve_emp.id -- 发血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person tx_approve_emp_person ON tx_approve_emp.id = tx_approve_emp_person.id -- 发血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee op_emp ON tx.operator = op_emp.id -- 操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id -- 操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id -- 配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id -- 配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id -- 配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id -- 配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
;

-- BLD_IN_OUT（血袋出入库）
-- 映射率：28.1%（已匹配 52/185，未匹配 133；高 18，中 20，低 147）
-- 主源表：BloodStore store
-- 候选源表：BloodStore, BloodProduce, BloodType, SystemAttribute, BloodSource, BloodStockTransaction, ApplyBloodRecord, Department, PatientHospitalStatus, Patient, Person, Employee
-- 关联说明：主源表 BloodStore；关联血制品、血型、血源和出入库操作记录
-- 表关联：
--   LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id；库存关联血液制品
--   LEFT JOIN BloodType btp ON bp.bloodType = btp.id；血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
--   LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id；血制品 ABO 字典关联
--   LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id；血制品 Rh 字典关联
--   LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id；库存血源关联
--   LEFT JOIN BloodStockTransaction tx ON tx.bloodStore = store.bloodStore_id；库存关联出入库操作记录
--   LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id；操作记录关联申请单
--   LEFT JOIN Department store_dept ON store.department = store_dept.id；库存科室关联
--   LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id；执行科室关联
--   LEFT JOIN PatientHospitalStatus phs ON store.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id；出库/发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id；出库/发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id；取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id；取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee audit_emp ON tx.approveEmployee = audit_emp.id；审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person audit_emp_person ON audit_emp.id = audit_emp_person.id；审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee op_emp ON tx.operator = op_emp.id；操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id；操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
SELECT
    store.bloodStore_id AS BLD_IN_OUT_ID, -- 库存主键；置信度:高
    NULL AS PROVIDE_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    COALESCE(store.customNo, bp.bloodProduceNo) AS COMPONENT_CODE, -- 多字段兜底；置信度:高；成分编号/血制品号
    COALESCE(store.customNo, bp.bloodProduceNo) AS COMPONENT_NO, -- 多字段兜底；置信度:高；成分编号/血制品号
    btp.name AS COMPONENT_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    store.donorName AS DONOR_BY_NAME, -- 献血者姓名；置信度:高
    COALESCE(store.customNo, bp.bloodProduceNo) AS BLD_BREED_CODE, -- 多字段兜底；置信度:高；成分编号/血制品号
    COALESCE(store.customNo, bp.bloodProduceNo) AS BLD_BREED_NO, -- 多字段兜底；置信度:高；成分编号/血制品号
    btp.name AS BLD_BREED_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    bp.bloodGroup AS ABO_TYPE_CODE, -- 血制品 ABO；置信度:中
    bp.bloodGroup AS ABO_BLD_TYPE_CODE, -- 血制品 ABO；置信度:中
    bp.bloodGroup AS ABO_BLD_TYPE_NO, -- 血制品 ABO；置信度:中
    abo_attr.name AS ABO_BLD_TYPE_NAME, -- ABO 字典名称；置信度:中
    bp.rh AS RH_TYPE_CODE, -- 血制品 Rh；置信度:中
    bp.rh AS RHD_BLD_TYPE_CODE, -- 血制品 Rh；置信度:中
    bp.rh AS RHD_BLD_TYPE_NO, -- 血制品 Rh；置信度:中
    rh_attr.name AS RHD_BLD_TYPE_NAME, -- Rh 字典名称；置信度:中
    NULL AS RHE_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHE_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_BLD_TYPE_NAME, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    bp.capacity AS BLOOD_AMOUNT, -- 血制品容量；置信度:高
    store.price AS SUM_PRICE, -- 库存价格；置信度:高
    NULL AS COLLECT_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS EXPIRE_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    store.status AS IN_OUT_STATUS, -- 库存状态；置信度:高
    op_emp.id AS IN_DOCTOR_BY, -- 入库操作员兜底；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    op_emp.employeeNo AS IN_DOCTOR_BY_NO, -- 入库操作员兜底；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    op_emp_person.name AS IN_DOCTOR_BY_NAME, -- 入库操作员兜底；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    NULL AS IN_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    out_emp.id AS OUT_DOCTOR_BY, -- 出库操作员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    out_emp.employeeNo AS OUT_DOCTOR_BY_NO, -- 出库操作员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    out_emp_person.name AS OUT_DOCTOR_BY_NAME, -- 出库操作员；置信度:中；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
    NULL AS OUT_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OUT_REASON_DESC, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    store.donorNo AS DONOR_BY, -- 献血/捐献编码；置信度:高
    store.bloodNo AS BLD_BAG_NO, -- 血袋编号；置信度:高
    NULL AS BLD_BAG_PROCESS_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLD_BAG_PROCESS_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLD_BAG_PROCESS_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLD_BAG_PROCESS_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLD_BAG_PROCESS_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS CONFIRM_DOCTOR_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS CONFIRM_DOCTOR_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS CONFIRM_DOCTOR_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS IN_TYPE_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS IN_TYPE_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS IN_TYPE_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS IN_REASON_DESC, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OUT_TYPE_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OUT_TYPE_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OUT_TYPE_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    bp.bloodGroup AS VERIFY_ABO_TYPE_CODE, -- ABO 核验/来源 ABO 兜底；置信度:中
    bp.bloodGroup AS VERIFY_ABO_TYPE_NO, -- ABO 核验/来源 ABO 兜底；置信度:中
    bp.rh AS VERIFY_RH_TYPE_CODE, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS VERIFY_RH_TYPE_NO, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    store.note AS COMMENT, -- 备注；置信度:高
    NULL AS AUDIT_STATUS, -- 未匹配；置信度:低；源结构仅有状态外键或未见状态名称，需字典补充
    NULL AS AUDIT_STATUS_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_STATUS_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_DOCTOR_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_DOCTOR_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_DOCTOR_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_COMMENT_DESC, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_APPLY_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_APPLY_DOCTOR_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_APPLY_DOCTOR_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS AUDIT_APPLY_DOCTOR_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLEACH_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS RADIATE_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS INACTIVIATE_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS STORE_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS STORE_ORDER_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS PRE_STORE_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS PRE_STORE_ORDER, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS CONFIRM_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SELF_BLOOD_ID, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BLOOD_TAKE_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLOOD_TAKE_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLOOD_TAKE_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS EXTERIOR, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS PACKAGE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS TRANSPORT_CONDITION, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS LABEL, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BLOOD_SEND_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLOOD_SEND_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLOOD_SEND_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS STORE_TYPE_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS STORE_TYPE_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS STORE_TYPE_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    store.storePlace AS STORE_PLACE, -- 存放位置；置信度:高
    NULL AS DESTROY_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS DESTROY_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS DESTROY_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS DESTROY_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS FAIL_DESC, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS RESTORE_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS RESTORE_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS RESTORE_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SELF_BLOOD_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS RESTORE_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS RESTORE_REASON_DESC, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BAG_PROCESS_DESC, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BAG_RETURN_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BAG_RETURN_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BAG_RETURN_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BAG_RETURN_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BAG_PROCESS_BATCH_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS ACCEPT_DESTROY_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS ACCEPT_DESTROY_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS ACCEPT_DESTROY_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS ACCEPT_DESTROY_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS DONOR_SEX, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS DONOR_SEX_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS DONOR_SEX_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS DONOR_SEX_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS DONOR_AGE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS DONATE_COUNT, -- 未匹配；置信度:低；源结构未见可直接对应字段
    store.inPrice AS IN_PRICE, -- 进价；置信度:高
    store.price AS OUT_PRICE, -- 出价/单价；置信度:高
    store.bloodNo AS BLOOD_BAG_NO, -- 血袋编号；置信度:高
    NULL AS INVOICE_BATCH_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    store.bloodStore_id AS BLOOD_BAG_ID, -- 血袋库存 ID；置信度:高
    NULL AS BLOOD_STATION_OUT_ID, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BLOOD_STATION_OUT_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS RHE_TYPE_RESULT, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHC_TYPE_RESULT, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS BAG_NOT_CLEAR_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OPERATOR_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OPERATOR_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OPERATOR_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OPERATE_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS OPERATE_PC_DESC, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS LIS_IN_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS PREPARE_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS TAKE_USER_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS TAKE_USER_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS TAKE_USER_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS TAKE_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS LABEL_PRINT_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS LABEL_PRINT_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS LABEL_PRINT_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS LABEL_PRINT_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS LABEL_PRINT_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SOURCE_VERIFY_FLAG, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SOURCE_VERIFY_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SOURCE_VERIFY_DOC_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SOURCE_VERIFY_DOC_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    bp.bloodGroup AS SOURCE_ABO_TYPE_CODE, -- ABO 核验/来源 ABO 兜底；置信度:中
    bp.bloodGroup AS SOURCE_ABO_TYPE_NO, -- ABO 核验/来源 ABO 兜底；置信度:中
    bp.rh AS SOURCE_RHD_TYPE_CODE, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHD_TYPE_NO, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    NULL AS SOURCE_OPPO_ABO_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SOURCE_OPPO_ABO_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    bp.rh AS SOURCE_RHE_TYPE_CODE, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHE_TYPE_NO, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHLE_TYPE_CODE, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHLE_TYPE_NO, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHC_TYPE_CODE, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHC_TYPE_NO, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHLC_TYPE_CODE, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    bp.rh AS SOURCE_RHLC_TYPE_NO, -- Rh 核验/来源 Rh 兜底；置信度:低；源仅见 Rh(D)，其他 Rh 表型需补充
    NULL AS RHLE_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHLE_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHLC_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RHLC_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RH_PHENO_TYPE_CODE, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS RH_PHENO_TYPE_NO, -- 未匹配；置信度:低；源结构仅见 Rh(D) 字段，未见 RhE/RhC/Rh 表型明细
    NULL AS BLD_DEPT_PROCESS_BY, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLD_DEPT_PROCESS_BY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLD_DEPT_PROCESS_BY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS BLD_DEPT_PROCESS_AT, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SERUM_ANTI_BODY_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SERUM_ANTI_BODY_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS SERUM_ANTI_BODY_NAME, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS HOSPITAL_AREA_CODE, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS HOSPITAL_AREA_NO, -- 未匹配；置信度:低；源结构未见对应出入库过程明细字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM BloodStore store
LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id -- 库存关联血液制品
LEFT JOIN BloodType btp ON bp.bloodType = btp.id -- 血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id -- 血制品 ABO 字典关联
LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id -- 血制品 Rh 字典关联
LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id -- 库存血源关联
LEFT JOIN BloodStockTransaction tx ON tx.bloodStore = store.bloodStore_id -- 库存关联出入库操作记录
LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id -- 操作记录关联申请单
LEFT JOIN Department store_dept ON store.department = store_dept.id -- 库存科室关联
LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id -- 执行科室关联
LEFT JOIN PatientHospitalStatus phs ON store.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id -- 出库/发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id -- 出库/发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id -- 取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id -- 取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee audit_emp ON tx.approveEmployee = audit_emp.id -- 审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person audit_emp_person ON audit_emp.id = audit_emp_person.id -- 审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee op_emp ON tx.operator = op_emp.id -- 操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id -- 操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
;

-- BLD_TRANSFUSION_AR（输血不良反应）
-- 映射率：58.3%（已匹配 21/36，未匹配 15；高 10，中 9，低 17）
-- 主源表：BloodStockTransaction tx
-- 候选源表：BloodStockTransaction, ApplyBloodRecord, PatientHospitalStatus, Patient, Person, BloodCross, BloodStore, BloodProduce, BloodType, SystemAttribute, BloodSource, Department, Unit, Employee
-- 关联说明：主源表 BloodStockTransaction；关联申请单、交叉配血、库存、血制品、血源、科室和人员
-- 表关联：
--   LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id；操作记录关联申请单
--   LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id；就诊记录关联
--   LEFT JOIN Patient pat ON phs.patient = pat.patientid；患者关联；Patient 主键 OCR 显示为 patientid
--   LEFT JOIN Person per ON pat.patientid = per.id；人员主索引关联；Patient.patient_id 指向 Person.id
--   LEFT JOIN BloodCross bc ON tx.bloodCross = bc.id；操作记录关联交叉配血
--   LEFT JOIN BloodStore store ON tx.bloodStore = store.bloodStore_id；操作记录关联血液库存
--   LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id；库存关联血液制品
--   LEFT JOIN BloodType btp ON bp.bloodType = btp.id；血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
--   LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id；血制品 ABO 字典关联
--   LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id；血制品 Rh 字典关联
--   LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id；库存血源关联
--   LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id；执行科室关联
--   LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id；申请科室关联
--   LEFT JOIN Unit unit ON abr.unit = unit.id；申请/输血量单位关联
--   LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id；发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id；发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id；取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id；取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee tx_approve_emp ON tx.approveEmployee = tx_approve_emp.id；发血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person tx_approve_emp_person ON tx_approve_emp.id = tx_approve_emp_person.id；发血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee op_emp ON tx.operator = op_emp.id；操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id；操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id；配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id；配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id；配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
--   LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id；配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
SELECT
    NULL AS BLD_ADVERSE_REACTION_ID, -- 未匹配；置信度:低；源结构未见输血不良反应专表/主键
    COALESCE(tx.id, bc.id) AS BLD_TRANFUSION_ID, -- 多字段兜底；置信度:中；关联输血报告
    tx.stockTransactionNo AS BLD_TRANFUSION_NO, -- 输血单据号；置信度:高
    phs.id AS ENCOUNTER_ID, -- 就诊记录主键；置信度:高
    phs.patientType AS ENCOUNTER_TYPE_CODE, -- 就诊类型外键；置信度:中
    phs.patientType AS ENCOUNTER_TYPE_NO, -- 就诊类型外键；置信度:中
    NULL AS ENCOUNTER_TYPE_NAME, -- 未匹配；置信度:低；源结构仅有 PatientHospitalStatus.patientType 外键，名称需字典补充
    phs.registerNo AS ENC_REG_SEQ_NO, -- 挂号流水号；置信度:高
    per.id AS PERSON_ID, -- 人员主键；置信度:高
    COALESCE(pat.inpatientNo, pat.outpatientNo, pat.pid) AS MRN, -- 多字段兜底；置信度:高；住院号/门诊号/PID 兜底
    pat.outpatientNo AS OUTP_MED_RECORD_NO, -- 门诊号；置信度:高
    pat.inpatientNo AS INP_MED_RECORD_NO, -- 住院号；置信度:高
    tx.id AS SOURCE_RECORD_SEQ_NO, -- 源记录序号；置信度:中
    store.donorNo AS BLD_DONATION_NO, -- 献血/捐献编码；置信度:高
    COALESCE(store.customNo, bp.bloodProduceNo) AS BLD_COMPONENT_NO, -- 多字段兜底；置信度:高；成分编号/血制品号
    btp.name AS BLD_COMPONENT_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    tx.outDatetime AS BLD_TRANFUSION_START_AT, -- 输血开始时间兜底；置信度:中
    tx.approveDatetime AS BLD_TRANFUSION_END_AT, -- 结束时间兜底；置信度:低；语义需确认
    NULL AS BLD_ADVERSE_REACTION_AT, -- 未匹配；置信度:低；源结构未见不良反应发生时间
    NULL AS BLD_ADVERSE_REACTION_TYPE_CODE, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS BLD_ADVERSE_REACTION_TYPE_NO, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS BLD_ADVERSE_REACTION_TYPE_NAME, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS BLD_ADVERSE_REACTION_DESC, -- 未匹配；置信度:低；源结构未见不良反应描述
    NULL AS BLD_ADVERSE_REACTION_BY, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS BLD_ADVERSE_REACTION_BY_NO, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS BLD_ADVERSE_REACTION_BY_NAME, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    COALESCE(bp.capacity, abr.applyAmount) AS BLD_TRAN_VOL, -- 多字段兜底；置信度:中；容量/申请量兜底
    COALESCE(unit.name, abr.unit) AS BLD_TRAN_VOL_UNIT, -- 多字段兜底；置信度:中；单位兜底
    NULL AS CREATED_BY, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS CREATED_BY_NO, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS CREATED_BY_NAME, -- 未匹配；置信度:低；源结构未见不良反应类型/记录人字段
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM BloodStockTransaction tx
LEFT JOIN ApplyBloodRecord abr ON tx.applyBloodRecord = abr.id -- 操作记录关联申请单
LEFT JOIN PatientHospitalStatus phs ON abr.patientHospitalStatus = phs.id -- 就诊记录关联
LEFT JOIN Patient pat ON phs.patient = pat.patientid -- 患者关联；Patient 主键 OCR 显示为 patientid
LEFT JOIN Person per ON pat.patientid = per.id -- 人员主索引关联；Patient.patient_id 指向 Person.id
LEFT JOIN BloodCross bc ON tx.bloodCross = bc.id -- 操作记录关联交叉配血
LEFT JOIN BloodStore store ON tx.bloodStore = store.bloodStore_id -- 操作记录关联血液库存
LEFT JOIN BloodProduce bp ON store.bloodProduce = bp.id -- 库存关联血液制品
LEFT JOIN BloodType btp ON bp.bloodType = btp.id -- 血制品关联血液分类；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
LEFT JOIN SystemAttribute abo_attr ON bp.bloodGroup = abo_attr.id -- 血制品 ABO 字典关联
LEFT JOIN SystemAttribute rh_attr ON bp.rh = rh_attr.id -- 血制品 Rh 字典关联
LEFT JOIN BloodSource bsrc ON store.bloodSource = bsrc.id -- 库存血源关联
LEFT JOIN Department exec_dept ON tx.execDepartment = exec_dept.id -- 执行科室关联
LEFT JOIN Department req_dept ON abr.applyDepartment = req_dept.id -- 申请科室关联
LEFT JOIN Unit unit ON abr.unit = unit.id -- 申请/输血量单位关联
LEFT JOIN Employee out_emp ON tx.outEmployee = out_emp.id -- 发血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person out_emp_person ON out_emp.id = out_emp_person.id -- 发血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee get_emp ON tx.getEmployee = get_emp.id -- 取血/接收人员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person get_emp_person ON get_emp.id = get_emp_person.id -- 取血/接收人员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee tx_approve_emp ON tx.approveEmployee = tx_approve_emp.id -- 发血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person tx_approve_emp_person ON tx_approve_emp.id = tx_approve_emp_person.id -- 发血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee op_emp ON tx.operator = op_emp.id -- 操作员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person op_emp_person ON op_emp.id = op_emp_person.id -- 操作员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee cross_emp ON bc.crossEmployee = cross_emp.id -- 配血员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_emp_person ON cross_emp.id = cross_emp_person.id -- 配血员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Employee cross_approve_emp ON bc.approveEmployee = cross_approve_emp.id -- 配血审核员关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
LEFT JOIN Person cross_approve_emp_person ON cross_approve_emp.id = cross_approve_emp_person.id -- 配血审核员关联姓名关联；OCR 源结构未展示 Employee 主键字段，按系统常见 id 继承键关联，需库表确认
;

-- BLD_DICT_TYPE（血类型字典表）
-- 映射率：27.8%（已匹配 10/36，未匹配 26；高 3，中 4，低 29）
-- 主源表：BloodType btp
-- 候选源表：BloodType
-- 关联说明：主源表 BloodType；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
-- 表关联：无；单源字典表映射
SELECT
    NULL AS BLD_BREED_ID, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    btp.id AS BLD_BREED_NO, -- 血液分类编码兜底；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    btp.id AS BLD_BREED_CODE, -- 血液分类代码兜底；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    btp.name AS BLD_BREED_NAME, -- 血液分类名称；置信度:低；OCR 源结构漏识别 BloodType 主键/名称，按字典基类 id/name 兜底，需库表确认
    NULL AS UNIT, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS UNIT_PRICE, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS PINYIN, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS WUBI, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS BLD_BREED_ABBR, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS MAIN_TYPE_CODE, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS DETAIL_TYPE_CODE, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS EXTERNAL_CODE, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    NULL AS LIS_ORDER_CODE, -- 未匹配；置信度:低；BloodType OCR 结构未见对应字段
    btp.conversion AS DEFAULT_AMOUNT, -- 转换比兜底；置信度:中
    NULL AS DEFAULT_CROSS_MATCH_CODE, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS CROSS_MATCH_FLAG, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    '天' AS KEEP_TIME_UNIT, -- 默认值/常量；置信度:中；BloodType.validDays 的单位
    btp.validDays AS KEEP_TIME, -- 有效天数；置信度:高
    NULL AS ALERT_DAY_QTY, -- 未匹配；置信度:低；源结构未见可直接对应字段
    NULL AS BLEACH_FLAG, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS RADIATE_FLAG, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS INACTIVATE_FLAG, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS PREPARE_BLD_FLAG, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS CHECK_BLD_NEED_FLAG, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS RH_PRICE, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS RH_POS_PRICE, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS RH_NEG_PRICE, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS RH_POS_OUT_PRICE, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS RH_NEG_OUT_PRICE, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    NULL AS BLD_STATION_TYPE_ID, -- 未匹配；置信度:低；源结构未见对应血液分类扩展字段
    btp.canApply AS CURRENT_STATUS, -- 可申请标志；置信度:高
    NULL AS HOSPITAL_SOID, -- 未匹配；置信度:低；医院 SOID 需由机构参数或院区维表补充
    NULL AS SYS_SOID, -- 未匹配；置信度:低；系统 SOID 需由采集任务参数补充
    0 AS IS_DEL, -- 默认值/常量；置信度:高；默认未删除
    CURRENT_TIMESTAMP AS CREATED_AT, -- 默认值/常量；置信度:中；抽取生成时间
    CURRENT_TIMESTAMP AS MODIFIED_AT -- 默认值/常量；置信度:中；抽取生成时间
FROM BloodType btp
;
