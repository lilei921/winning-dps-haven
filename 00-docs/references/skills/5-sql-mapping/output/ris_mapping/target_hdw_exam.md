# HDW表结构说明-检查

> 文档转换自: HDW表结构说明-检查.xlsx


## 表清单概览

| 表编码 | 表名称 | 域 | 主题 | 表序号 |
| --- | --- | --- | --- | --- |
| MEDTECH_RIS_REPORT | 检查医技报告 | 13-检查域 | 检查信息 | C1301301001 |
| MEDTECH_RIS_REPORT_RESULT | 检查医技报告结果 | 13-检查域 | 检查信息 | C1301301002 |
| MEDTECH_RIS_REPORT_EXT | 检查报告扩展信息 | 13-检查域 | 检查信息 | C1301301003 |
| MEDTECH_RIS_REPORT_INDEX | 检查报告指标信息 | 13-检查域 | 检查信息 | C1301301004 |
| MEDTECH_RIS_REPORT_PICTURE | 检查报告医学图片 | 13-检查域 | 检查信息 | C1301301005 |
| MEDTECH_RIS_APPT | 医技检查预约 | 13-检查域 | 检查信息 | C1301321001 |
| MEDTECH_RIS_REQ | 医技检查申请单 | 13-检查域 | 检查申请 | C1311301001 |
| MEDTECH_RIS_REQ_ITEM | 医技检查申请项目 | 13-检查域 | 检查申请 | C1311301002 |

**共 8 张表**


## 字段结构详情


### MEDTECH_RIS_REPORT（检查医技报告）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_ID | 医技报告标识 | 检查医技报告单的唯一编码，可以由就诊类型+报告类别+报告编号复合构成 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_TITLE | 医技报告标题 |  | VARCHAR | 128 |  |
| 4 | MEDTECH_RPT_TITLE_INFO | 医技报告标题补充信息 |  | VARCHAR | 128 |  |
| 5 | MEDTECH_RPT_DESC | 医技报告说明 |  | VARCHAR | 256 |  |
| 6 | MEDTECH_RPT_TYPE_ID | 医技报告类别标识(源于#MEDTECH_REPORT_TYPE#) |  | VARCHAR | 64 |  |
| 7 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码-冗 |  | VARCHAR | 64 |  |
| 8 | MEDTECH_RPT_TYPE_NAME | 医技报告类别名称-冗 |  | VARCHAR | 64 |  |
| 9 | REPORT_AT | 报告时间 |  | TIMESTAMP | 8 |  |
| 10 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 11 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 12 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 13 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 14 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 15 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 16 | NEWBORN_NO | 婴儿序号 |  | VARCHAR | 64 |  |
| 17 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 18 | FULL_NAME | 姓名 |  | VARCHAR | 128 |  |
| 19 | GENDER_CODE | 性别代码 | 50601:未知的性别,50602:男性, 50603:女性,50604:未说明的性别 | VARCHAR | 64 |  |
| 20 | GENDER_NO | 性别编码-冗 |  | VARCHAR | 64 |  |
| 21 | GENDER_NAME | 性别名称-冗 |  | VARCHAR | 128 |  |
| 22 | AGE | 年龄 |  | VARCHAR | 16 |  |
| 23 | IDCARD_TYPE_CODE | 身份证件类别代码 |  | VARCHAR | 64 |  |
| 24 | IDCARD_TYPE_NO | 身份证件类别编码-冗 |  | VARCHAR | 64 |  |
| 25 | IDCARD_TYPE_NAME | 身份证件类别名称-冗 |  | VARCHAR | 128 |  |
| 26 | IDCARD_NO | 身份证件号码 |  | VARCHAR | 64 |  |
| 27 | DEPT_ID | 科室标识 | 关联字典表科室DICT_DEPT | VARCHAR | 64 |  |
| 28 | DEPT_NO | 科室编码-冗 | 关联字典表科室DICT_DEPT | VARCHAR | 32 |  |
| 29 | DEPT_NAME | 科室名称-冗 |  | VARCHAR | 64 |  |
| 30 | WARD_ID | 病区标识 | 关联字典-病区代码 | VARCHAR | 64 |  |
| 31 | WARD_NO | 病区编码-冗 | 关联字典-病区代码 | VARCHAR | 32 |  |
| 32 | WARD_NAME | 病区名称-冗 |  | VARCHAR | 64 |  |
| 33 | BED_ID | 床号标识 | 关联字典-床位 | VARCHAR | 64 |  |
| 34 | BED_NO | 床号编码 | 关联字典-床位 | VARCHAR | 32 |  |
| 35 | DX_NAME | 诊断名称 |  | VARCHAR | 128 |  |
| 36 | CLINICAL_SUMMARY | 临床摘要 |  | VARCHAR | 1024 |  |
| 37 | EXAM_PURPOSE | 检查目的 |  | VARCHAR | 1024 |  |
| 38 | PATHOLOGY_TYPE_DESC | 病理类别说明 |  | VARCHAR | 64 |  |
| 39 | SPECI_NO | 标本编码 |  | VARCHAR | 64 |  |
| 40 | SPECI_NAME | 标本名称 |  | VARCHAR | 128 |  |
| 41 | SPECI_TEXT | 标本说明信息 |  | VARCHAR | 512 |  |
| 42 | REQ_DOCTOR_BY | 申请医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 43 | REQ_DOCTOR_BY_NO | 申请医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 44 | REQ_DOCTOR_BY_NAME | 申请医生名称-冗 |  | VARCHAR | 128 |  |
| 45 | REQ_AT | 申请时间 |  | TIMESTAMP | 8 |  |
| 46 | EXEC_DEPT_ID | 检验/检查科室标识 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 47 | EXEC_DEPT_NO | 检验/检查科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 48 | EXEC_DEPT_NAME | 检验/检查科室名称-冗 |  | VARCHAR | 64 |  |
| 49 | INSPECTION_OPERATOR_ID | 检验/检查医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 50 | INSPECTION_BY_NO | 检查医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 51 | INSPECTION_BY_NAME | 检查医生姓名 |  | VARCHAR | 128 |  |
| 52 | INSPECTION_AT | 检验/检查时间 |  | TIMESTAMP | 8 |  |
| 53 | CHECK_OPERATOR_ID | 核对人员标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 54 | CHECK_BY_NO | 核对操作员编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 55 | CHECK_BY_NAME | 核对操作员姓名 |  | VARCHAR | 128 |  |
| 56 | CHECK_OPERATOR_AT | 核对日期时间 |  | TIMESTAMP | 8 |  |
| 57 | EVALUATION_OPERATOR_ID | 评价医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 58 | EVALUATION_BY_NO | 评价医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 59 | EVALUATION_BY_NAME | 评价医生姓名 |  | VARCHAR | 128 |  |
| 60 | EVALUATION_AT | 评价时间 |  | TIMESTAMP | 8 |  |
| 61 | EVALUATION_CONTENT | 评价内容 |  | VARCHAR | 1024 |  |
| 62 | INFECTIOUS_DISEASE_RPT_INFO | 传染病报告标志信息 |  | VARCHAR | 32 |  |
| 63 | INFECTIOUS_DISEASE_FLAG | 传染病标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 64 | INFECTIOUS_DISEASE_RPT_NO | 传染病报告单号 |  | VARCHAR | 64 |  |
| 65 | CRITICAL_CODE | 危急标志代码 | 399282018:检查危急值,399282020:病理检查危急值 | VARCHAR | 64 |  |
| 66 | CRITICAL_FLAG | 危急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 67 | CV_REPORT_ID | 危急值报告标识 |  | VARCHAR | 64 |  |
| 68 | CV_REPORT_NO | 危急值报告单号 |  | VARCHAR | 64 |  |
| 69 | CV_REPORT_ES | 危急值报告时间 | 检查科室启动危机值报告时间 | TIMESTAMP | 8 |  |
| 70 | MEDTECH_RPT_STATUS | 医技报告状态代码 | 399210563:送检,399585589:预发布,436610:已发布,436595:撤销... | VARCHAR | 64 |  |
| 71 | MEDTECH_RPT_STATUS_NO | 医技报告状态编码 |  | VARCHAR | 64 |  |
| 72 | MEDTECH_RPT_STATUS_NAME | 医技报告状态名称 |  | VARCHAR | 128 |  |
| 73 | MEDTECH_RPT_NAME | 医技报告状态名称-冗 |  | VARCHAR | 64 |  |
| 74 | MEMO | 备注 |  | VARCHAR | 256 |  |
| 75 | CA_INFO | CA签名信息 |  | VARCHAR | 256 |  |
| 76 | CA_AT | CA签名时间 |  | TIMESTAMP | 8 |  |
| 77 | MEDTECH_RPT_RECEIVE_AT | 领取报告日期 |  | TIMESTAMP | 8 |  |
| 78 | EXAM_RPT_LIST | 检查项目报告图片集合 |  | VARCHAR | 2048 |  |
| 79 | IMAGE_FTP_ADDRESS | 检查原始报告地址 |  | VARCHAR | 2048 |  |
| 80 | CLI_ORDER_REQUISITION_NO | 临床医嘱申请单号 |  | VARCHAR | 128 |  |
| 81 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 82 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 256 |  |
| 83 | CLIN_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 256 |  |
| 84 | CLI_ORDER_REQ_BY_NO | 临床医嘱申请人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 85 | CLI_ORDER_REQ_BY_NAME | 临床医嘱申请人名称 |  | VARCHAR | 128 |  |
| 86 | CLI_ORDER_REQ_AT | 临床医嘱申请时间 |  | TIMESTAMP | 8 |  |
| 87 | PUBLIC_AT | 发布时间 |  | TIMESTAMP | 8 |  |
| 88 | PUBLISHER_BY | 发布医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 89 | PUBLISHER_BY_NO | 发布医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 90 | PUBLISHER_BY_NAME | 发布医生姓名-冗 |  | VARCHAR | 128 |  |
| 91 | APPROVE_AT | 报告批准时间 |  | TIMESTAMP | 8 |  |
| 92 | URGENT_FLAG | 加急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 93 | SIGN_AT | 签到时间 | 需要精确到时分秒 | TIMESTAMP | 8 |  |
| 94 | QC_PASS_FLAG | 报告质控完成标志(QC) | 98175:是,98176:否 | VARCHAR | 8 |  |
| 95 | QC_RESULT_NO | 报告规范书写标志(QC) | 98175:是,98176:否(判定规范标准：1.有签名；2.结论描述相符；3.无明显错误) | VARCHAR | 8 |  |
| 96 | RADS_CHECK_FLAG | 放射影像检查标志(QC) | 98175:是,98176:否 | VARCHAR | 8 |  |
| 97 | IMAGE_ART_FLAG | 存在不良伪影标志(QC) | 98175:是,98176:否 | VARCHAR | 8 |  |
| 98 | PL_MRI_RPT_FLAG | 前列腺病变磁共振报告标志(QC) | 98175:是,98176:否 | VARCHAR | 8 |  |
| 99 | PI_RADS_RISK_ASSESS_FLAG | 行PI-RADS评分标志(QC) | 98175:是,98176:否(辅助诊断：PI-RADS评分可提高前列腺癌的检出率) | VARCHAR | 8 |  |
| 100 | MG_RPT_FLAG | 乳腺钼靶报告标志(QC) | 98175:是,98176:否 | VARCHAR | 8 |  |
| 101 | BI_RADS_RISK_ASSESS_FLAG | 行BI-RADS评分标志(QC) | 98175:是,98176:否(用于规范乳腺影像（钼靶、超声、MRI）的报告术语和风险评估) | VARCHAR | 8 |  |
| 102 | CE_CT_FLAG | 增强CT检查标志(QC) | 98175:是,98176:否 | VARCHAR | 8 |  |
| 103 | CE_CT_CME_FLAG | 增强CT检查造影剂外渗标志(QC) | 98175:是,98176:否 | VARCHAR | 8 |  |
| 104 | DEVICE_NO | 仪器型号 |  | VARCHAR | 64 |  |
| 105 | DEVICE_NAME | 仪器名称 |  | VARCHAR | 128 |  |
| 106 | PRINTED_COUNT | 打印计数 |  | SMALLINT | 2 |  |
| 107 | POSTIVE_FLAG | 阳性标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 108 | TUMOR_FLAG | 肿瘤标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 109 | CHARGE_FLAG | 收费标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 110 | HOSPITAL_AREA_NO | 院区编码-统计专用 |  | VARCHAR | 64 |  |
| 111 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 112 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 113 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 114 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 115 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_RIS_REPORT_RESULT（检查医技报告结果）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_RESULT_ID | 医技报告结果标识 | 院内检查医技报告结果明细记录唯一编码 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_RESULT_NO | 医技报告结果序号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 检查医技报告单的唯一编码，关联MEDTECH_RIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 9 | EXAM_POSITION | 检查部位(说明) |  | VARCHAR | 7000 |  |
| 10 | EXAM_POSITION_QTY | 检查部位数量 |  | NUMERIC | 9 |  |
| 11 | EXAM_PROPERTY_DESC | 检查参数 |  | VARCHAR | 128 |  |
| 12 | EXAM_FINDINGS | 检查所见 |  | VARCHAR | 7000 |  |
| 13 | EXAM_RESULT | 检查结果 |  | VARCHAR | 7000 |  |
| 14 | EXAM_RESULT_UNIT_CODE | 检查结果单位代码 |  | VARCHAR | 64 |  |
| 15 | EXAM_RESULT_UNIT_NO | 检查结果单位编码 |  | VARCHAR | 64 |  |
| 16 | EXAM_RESULT_UNIT | 检查结果单位 |  | VARCHAR | 128 |  |
| 17 | EXCEPTION_FLAG | 异常标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 18 | EXAM_IMG_NO | 检查项目影像号 |  | VARCHAR | 64 |  |
| 19 | EXAM_IMG_LIST | 检查项目影像代码集合 |  | VARCHAR | 2048 |  |
| 20 | EXAM_ITEM_NO | 检查项目编码 |  | VARCHAR | 64 |  |
| 21 | EXAM_ITEM_NAME | 检查项目名称 |  | VARCHAR | 128 |  |
| 22 | EXAM_TYPE_NO | 检查项目分类编码 |  | VARCHAR | 64 |  |
| 23 | EXAM_TYPE_NAME | 检查项目分类名称 |  | VARCHAR | 128 |  |
| 24 | COMPLETED_AT | 完成时间 |  | TIMESTAMP | 8 |  |
| 25 | INFECTIOUS_DISEASE_RPT_INFO | 传染病报告标志信息 |  | VARCHAR | 32 |  |
| 26 | INFECTIOUS_DISEASE_FLAG | 传染病标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 27 | INFECTIOUS_DISEASE_RPT_NO | 传染病报告单号 |  | VARCHAR | 64 |  |
| 28 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 29 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 30 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 31 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 32 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_RIS_REPORT_EXT（检查报告扩展信息）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_EXT_ID | 医技报告扩展信息标识 | 院内检查医技报告扩展明细信息唯一编码 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_EXT_NO | 医技报告扩展信息序号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 检查医技报告单的唯一编码，关联MEDTECH_RIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 9 | EXAM_EXTENSION_TYPE_NO | 检查描述扩展信息类别编码 |  | VARCHAR | 64 |  |
| 10 | EXAM_EXTENSION_TYPE_NAME | 检查描述扩展信息类别名称 |  | VARCHAR | 64 |  |
| 12 | EXAM_EXTENSION_NO | 检查描述扩展信息编码 |  | VARCHAR | 64 |  |
| 13 | EXAM_EXTENSION_NAME | 检查描述扩展信息名称 |  | VARCHAR | 128 |  |
| 14 | EXAM_EXTENSION_DESC | 检查描述扩展信息详细描述 |  | VARCHAR | 4000 |  |
| 15 | EXAM_EXTENSION_OBJ_NO | 检查描述扩展信息文件类型 |  | VARCHAR | 16 |  |
| 16 | EXAM_EXTENSION_OBJ | 检查描述扩展信息文件对象 |  | TEXT | -1 |  |
| 17 | SEQ_NO | 排序序号 |  | VARCHAR | 64 |  |
| 18 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 19 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 20 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 21 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 22 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_RIS_REPORT_INDEX（检查报告指标信息）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_INDEX_ID | 医技检查报告指标项ID | 院内检查医技报告指标项唯一编码 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_INDEX_NO | 医技检查报告指标项编码 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 检查医技报告单的唯一编码，关联MEDTECH_RIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 9 | CLASS_CODE | 分类编码 |  | VARCHAR | 32 |  |
| 10 | CLASS_NAME | 分类名称 |  | VARCHAR | 64 |  |
| 11 | INDEX_NO | 检查指标编码 |  | VARCHAR | 32 |  |
| 12 | INDEX_NAME | 检查指标名称 |  | VARCHAR | 64 |  |
| 13 | INDEX_AT | 指标检查时间 |  | TIMESTAMP | 8 |  |
| 14 | INDEX_RESULT | 指标检查结果 |  | VARCHAR | 256 |  |
| 15 | INDEX_RESULT_UNIT_NO | 检查结果单位编码 |  | VARCHAR | 64 |  |
| 16 | INDEX_RESULT_UNIT | 检查结果单位名称 |  | VARCHAR | 128 |  |
| 17 | INDEX_REF_VALUE1 | 检查结果参考值1 |  | VARCHAR | 256 |  |
| 18 | INDEX_REF_VALUE2 | 检查结果参考值2 |  | VARCHAR | 256 |  |
| 19 | SEQ_NO | 排序序号 |  | VARCHAR | 64 |  |
| 20 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 21 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 22 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 23 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 24 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_RIS_REPORT_PICTURE（检查报告医学图片）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_PICTURE_ID | 医技检查图片附件ID | 院内检查图片附件唯一编码"_"该图片对应引用序号（考虑图片可能会被多份报告同时引用） | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_PICTURE_NO | 医技检查图片附件编码 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 检查医技报告单的唯一编码，关联MEDTECH_RIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 9 | PIC_CLASS_CODE | 数据分类编码 |  | VARCHAR | 32 |  |
| 10 | PIC_CLASS_NAME | 数据分类名称 |  | VARCHAR | 64 |  |
| 11 | PPS_STUDYUID | 检查唯一号 |  | VARCHAR | 128 |  |
| 12 | STUDY_DESCRIPTION | 检查描述信息 |  | VARCHAR | 128 |  |
| 13 | IMAGE_STUDY_AT | 影像检查时间 |  | TIMESTAMP | 8 |  |
| 14 | PPS_SERIESUID | 检查序列号 |  | VARCHAR | 128 |  |
| 15 | SERIES_DESCRIPTION | 检查序列描述 |  | VARCHAR | 128 |  |
| 16 | FORMAT_NO | 附件格式编码 |  | VARCHAR | 64 |  |
| 17 | FORMAT_NAME | 附件格式名称 |  | VARCHAR | 128 |  |
| 18 | ATTACH_NO | 附件序号 |  | VARCHAR | 64 |  |
| 19 | ATTACH_TITLE | 附件名称 |  | VARCHAR | 128 |  |
| 20 | ATTACH_DESC | 附件内容 |  | TEXT | -1 |  |
| 21 | DIGITAL_IMAGE_URL | 数据化图像路径 |  | VARCHAR | 256 |  |
| 22 | SIMULATED_IMAGE_URL | 模拟图像路径 |  | VARCHAR | 256 |  |
| 23 | CURRENT_STATUS | 当前记录状态.1,启用，2停用 |  | VARCHAR | 32 |  |
| 24 | SEQ_NO | 排序序号 |  | VARCHAR | 64 |  |
| 25 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 26 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 27 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 28 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 29 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_RIS_APPT（医技检查预约）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RIS_APPT_ID | 检查预约标识 | 全院检查预约唯一序号 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RIS_APPT_NO | 检查预约序号 |  | VARCHAR | 64 |  |
| 3 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 7 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 8 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 9 | PERSON_NAME | 患者姓名 |  | VARCHAR | 128 |  |
| 10 | BIZ_ROLE_ID | 业务角色标识 |  | VARCHAR | 64 |  |
| 11 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 12 | CLI_ORDER_ID | 医嘱标识 |  | VARCHAR | 64 |  |
| 13 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 64 |  |
| 14 | CLIN_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 64 |  |
| 15 | APPT_EXAM_AT | 预约检查时间 |  | TIMESTAMP | 8 |  |
| 16 | APPT_TIME_PERIOD | 预约检查时间段 | 数据格式应确保(HH:MM-HH:MM) | VARCHAR | 64 |  |
| 17 | APPT_DEVICE_NO | 预约设备编码 | 关联字典-检查仪器DICT_EXAM_INST | VARCHAR | 64 |  |
| 18 | APPT_DEVICE_NAME | 预约设备名称 |  | VARCHAR | 128 |  |
| 19 | APPT_RESOURCE_NO | 预约资源编码 |  | VARCHAR | 64 |  |
| 20 | APPT_RESOURCE_NAME | 预约资源名称 |  | VARCHAR | 128 |  |
| 21 | SELF_FLAG | 自选标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 22 | REQ_DEPT_CODE | 申请科室代码 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 23 | REQ_DEPT_NO | 申请科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 24 | REQ_DEPT_NAME | 申请科室名称-冗 |  | VARCHAR | 64 |  |
| 25 | REQ_AREA_ID | 申请院区代码 | 关联字典-院区代码DICT_BRANCH | VARCHAR | 64 |  |
| 26 | REQ_AREA_NO | 申请院区编码-冗 | 关联字典-院区代码DICT_BRANCH | VARCHAR | 32 |  |
| 27 | REQ_AREA_NAME | 申请院区名称-冗 |  | VARCHAR | 64 |  |
| 28 | EXEC_DEPT_ID | 检查科室标识 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 29 | EXEC_DEPT_NO | 检查科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 30 | EXEC_DEPT_NAME | 检查科室名称-冗 |  | VARCHAR | 64 |  |
| 31 | APPT_SEQ_NO | 预约排序号 |  | VARCHAR | 64 |  |
| 32 | EXAM_ITEM_ID | 检查项目标识 |  | VARCHAR | 64 |  |
| 33 | EXAM_ITEM_NO | 检查项目编码 |  | VARCHAR | 64 |  |
| 34 | EXAM_ITEM_NAME | 检查项目名称 |  | VARCHAR | 128 |  |
| 35 | CS_ID | 临床服务标识 |  | VARCHAR | 64 |  |
| 36 | CS_NO | 临床服务编码 |  | VARCHAR | 128 |  |
| 37 | CS_NAME | 临床服务名称 |  | VARCHAR | 128 |  |
| 38 | EXAM_TYPE_CODE | 检查类型代码 | 98078:检查,98079:超声,98080:普放,98081:CT,98082:MRI,98083:电生理,98084:内镜,98085:核医学,98086:功能性检查,98087:其它检查, | VARCHAR | 64 |  |
| 39 | EXAM_TYPE_NO | 检查类型编码-冗 |  | VARCHAR | 64 |  |
| 40 | EXAM_TYPE_NAME | 检查类型名称-冗 |  | VARCHAR | 128 |  |
| 41 | APPT_DATE_AT | 预约操作日期 |  | TIMESTAMP | 8 |  |
| 42 | APPT_BY | 操作人标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 43 | APPT_BY_NO | 操作人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 44 | APPT_BY_NAME | 操作人名称-冗 |  | VARCHAR | 128 |  |
| 45 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 46 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 47 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 48 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 49 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_RIS_REQ（医技检查申请单）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RIS_REQ_ID | 检验申请单标识 | 全院唯一检验申请序号 | VARCHAR | 64 | ✓ |
| 2 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 6 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | FULL_NAME | 患者姓名 |  | VARCHAR | 128 |  |
| 9 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 10 | NEWBORN_NO | 婴儿序号 |  | VARCHAR | 64 |  |
| 11 | HIS_REQ_NO | His申请单号 | 同MEDTECH_RIS_REPORT表的CLIN_REQ_NO关联 | VARCHAR | 64 |  |
| 12 | MEDTECH_RIS_REQ_NO | 源系统申请序号 |  | VARCHAR | 64 |  |
| 13 | REQ_TYPE_CODE | 源申请单分类代码 |  | VARCHAR | 64 |  |
| 14 | REQ_TYPE_NO | 源申请单分类编码 |  | VARCHAR | 64 |  |
| 15 | REQ_TYPE_NAME | 源申请单分类名称 |  | VARCHAR | 64 |  |
| 16 | REQ_AT | 申请日期 |  | TIMESTAMP | 8 |  |
| 17 | REQ_DEPT_CODE | 申请科室代码 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 18 | REQ_DEPT_NO | 申请科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 19 | REQ_DEPT_NAME | 申请科室名称-冗 |  | VARCHAR | 64 |  |
| 20 | REQ_WARD_CODE | 申请病区代码 | 关联字典-病区代码 | VARCHAR | 64 |  |
| 21 | REQ_WARD_NO | 申请病区编码-冗 | 关联字典-病区代码 | VARCHAR | 32 |  |
| 22 | REQ_WARD_NAME | 申请病区名称-冗 |  | VARCHAR | 64 |  |
| 23 | BED_NO | 床位号 | 关联字典-床位DICT_BED | VARCHAR | 32 |  |
| 24 | REQ_DOCTOR_BY | 申请医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 25 | REQ_DOCTOR_BY_NO | 申请医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 26 | REQ_DOCTOR_BY_NAME | 申请医生名称-冗 |  | VARCHAR | 128 |  |
| 27 | MS_NO | 医疗服务编码 |  | VARCHAR | 64 |  |
| 28 | MS_NAME | 医疗服务名称 |  | VARCHAR | 128 |  |
| 29 | CLI_ORDER_ID | 医嘱标识 |  | VARCHAR | 64 |  |
| 30 | CLI_ORDER_ITEM_ID | 医嘱项标识 |  | VARCHAR | 64 |  |
| 31 | EXEC_DEPT_ID | 检验科室标识 | 关联字典表科室DICT_DEPT | VARCHAR | 64 |  |
| 32 | EXEC_DEPT_NO | 检验科室编码-冗 | 关联字典表科室DICT_DEPT | VARCHAR | 32 |  |
| 33 | EXEC_DEPT_NAME | 检验科室名称-冗 |  | VARCHAR | 64 |  |
| 34 | CLINICAL_SUMMARY | 临床摘要 |  | VARCHAR | 7000 |  |
| 35 | EXAM_POSITION | 检查部位 |  | VARCHAR | 256 |  |
| 36 | EXAM_PURPOSE | 检查目的 |  | VARCHAR | 1024 |  |
| 37 | PATHOLOGY_TYPE_DESC | 病理类别说明 |  | VARCHAR | 64 |  |
| 38 | NOTES | 注意事项 |  | VARCHAR | 4000 |  |
| 39 | URGENT_FLAG | 加急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 40 | REQ_STATUS_NO | 申请单状态编码 |  | VARCHAR | 64 |  |
| 41 | REQ_STATUS_NAME | 申请单状态名称 |  | VARCHAR | 128 |  |
| 42 | REQ_RECEIVE_AT | 申请单接收时间 |  | TIMESTAMP | 8 |  |
| 43 | VOID_BY | 作废操作员代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 44 | VOID_BY_NO | 作废操作员编码 |  | VARCHAR | 128 |  |
| 45 | VOID_BY_NAME | 作废操作员名称 |  | VARCHAR | 128 |  |
| 46 | VOID_AT | 作废日期 |  | TIMESTAMP | 8 |  |
| 47 | CURRENT_STATUS | 当前记录状态 |  | VARCHAR | 32 |  |
| 48 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 49 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 50 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 51 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 0 |  |
| 52 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 0 |  |

### MEDTECH_RIS_REQ_ITEM（医技检查申请项目）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | REQ_ITEM_ID | 检验申请单项目标识 | 检验申请单申请项目唯一序号 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RIS_REQ_ID | 检查申请单标识 | 全院唯一检查申请序号 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 7 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 8 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 9 | FULL_NAME | 患者姓名 |  | VARCHAR | 128 |  |
| 10 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 11 | NEWBORN_NO | 婴儿序号 |  | VARCHAR | 64 |  |
| 12 | HIS_REQ_NO | His申请单号 | 同MEDTECH_RIS_REPORT表的CLIN_REQ_NO关联 | VARCHAR | 64 |  |
| 13 | MEDTECH_RIS_REQ_NO | 源系统申请序号 |  | VARCHAR | 64 |  |
| 14 | REQ_AT | 申请日期 |  | TIMESTAMP | 8 |  |
| 15 | REQ_DEPT_CODE | 申请科室代码 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 16 | REQ_DEPT_NO | 申请科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 17 | REQ_DEPT_NAME | 申请科室名称-冗 |  | VARCHAR | 64 |  |
| 18 | REQ_WARD_CODE | 申请病区代码 | 关联字典-病区代码 | VARCHAR | 64 |  |
| 19 | REQ_WARD_NO | 申请病区编码-冗 | 关联字典-病区代码 | VARCHAR | 32 |  |
| 20 | REQ_WARD_NAME | 申请病区名称-冗 |  | VARCHAR | 64 |  |
| 21 | REQ_DOCTOR_BY | 申请医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 22 | REQ_DOCTOR_BY_NO | 申请医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 23 | REQ_DOCTOR_BY_NAME | 申请医生名称-冗 |  | VARCHAR | 128 |  |
| 24 | ITEM_TYPE_CODE | 申请项目类型 |  | VARCHAR | 64 |  |
| 25 | ITEM_CODE | 申请项目代码(参考:当申请项目类型为1 时为临床收费项目代码，为 0 项目代码) |  | VARCHAR | 64 |  |
| 26 | ITEM_NO | 申请项目编码 |  | VARCHAR | 64 |  |
| 27 | ITEM_NAME | 申请项目名称 |  | VARCHAR | 128 |  |
| 28 | ITEM_QTY | 申请项目数量 |  | NUMERIC | 16 |  |
| 29 | ITEM_UNIT | 申请项目单位 |  | VARCHAR | 32 |  |
| 30 | URGENT_FLAG | 加急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 31 | CURRENT_STATUS | 当前记录状态 |  | VARCHAR | 32 |  |
| 32 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 33 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 34 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 35 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 0 |  |
| 36 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 0 |  |