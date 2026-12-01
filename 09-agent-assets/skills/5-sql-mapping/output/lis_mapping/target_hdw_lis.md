# HDW表结构说明-检验

> 文档转换自: HDW表结构说明-检验.xlsx


## 表清单概览

| 表编码 | 表名称 | 域 | 主题 | 表序号 |
| --- | --- | --- | --- | --- |
| MEDTECH_LIS_REPORT | 检验医技报告 | 12-检验域 | 检验信息 | C1201301001 |
| MEDTECH_LIS_REPORT_RESULT | 检验医技报告结果 | 12-检验域 | 检验信息 | C1201301002 |
| MEDTECH_LIS_REPORT_EXT | 检验报告扩展信息 | 12-检验域 | 检验信息 | C1201301003 |
| MEDTECH_MIS_REPORT | 微生物医技报告 | 12-检验域 | 检验信息 | C1201302001 |
| MEDTECH_MIS_REPORT_RESULT | 微生物医技报告结果 | 12-检验域 | 检验信息 | C1201302002 |
| MEDTECH_MIS_REPORT_AUT_RESULT | 微生物医技报告鉴定结果 | 12-检验域 | 检验信息 | C1201302003 |
| MEDTECH_MIS_DRUG_SENS_RESULT | 微生物药敏结果 | 12-检验域 | 检验信息 | C1201302004 |
| MEDTECH_LAB_RPT_X_CLIN_ORDER | 实验室报告与医嘱对应关系 | 12-检验域 | 检验信息 | C1201303001 |
| MEDTECH_LIS_REQ_ITEM | 医技检验申请项目 | 12-检验域 | 检验申请 | C1211301002 |

**共 9 张表**


## 字段结构详情


### MEDTECH_LIS_REPORT（检验医技报告）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_ID | 医技报告标识 | 检验医技报告单的唯一编码，可以由就诊类型+报告类别+报告编号复合构成 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_TITLE | 医技报告标题 |  | VARCHAR | 128 |  |
| 4 | MEDTECH_RPT_TITLE_INFO | 医技报告标题补充信息 |  | VARCHAR | 128 |  |
| 5 | MEDTECH_RPT_DESC | 医技报告说明 |  | VARCHAR | 1024 |  |
| 6 | MEDTECH_RPT_TYPE_ID | 医技报告类别标识(源于#MEDTECH_REPORT_TYPE#) |  | VARCHAR | 64 |  |
| 7 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 8 | MEDTECH_RPT_TYPE_NAME | 医技报告类别名称 |  | VARCHAR | 64 |  |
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
| 37 | EXAM_PURPOSE | 检验目的 |  | VARCHAR | 1024 |  |
| 38 | LABTEST_BARCODE_NO | 检验条行码 |  | VARCHAR | 256 |  |
| 39 | SPECI_NO | 标本编码 |  | VARCHAR | 64 |  |
| 40 | SPECI_NAME | 标本名称 |  | VARCHAR | 128 |  |
| 41 | SPECI_TEXT | 标本说明信息 |  | VARCHAR | 512 |  |
| 42 | SAMPLED_AT | 采样时间 |  | TIMESTAMP | 8 |  |
| 43 | SUBMITTED_AT | 送检时间 |  | TIMESTAMP | 8 |  |
| 44 | RECEIVE_AT | 接收时间 |  | TIMESTAMP | 8 |  |
| 45 | REQ_DOCTOR_BY | 申请医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 46 | REQ_DOCTOR_BY_NO | 申请医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 47 | REQ_DOCTOR_BY_NAME | 申请医生名称-冗 |  | VARCHAR | 128 |  |
| 48 | REQ_AT | 申请时间 |  | TIMESTAMP | 8 |  |
| 49 | EXEC_DEPT_ID | 检验/检查科室标识 | 关联字典表科室DICT_DEPT | VARCHAR | 64 |  |
| 50 | EXEC_DEPT_NO | 检验/检查科室编码-冗 | 关联字典表科室DICT_DEPT | VARCHAR | 32 |  |
| 51 | EXEC_DEPT_NAME | 检验/检查科室名称-冗 |  | VARCHAR | 64 |  |
| 52 | INSPECTION_OPERATOR_ID | 检验/检查医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 53 | INSPECTION_BY_NO | 检验/检查医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 54 | INSPECTION_BY_NAME | 检验/检查医生姓名 |  | VARCHAR | 128 |  |
| 55 | INSPECTION_AT | 检验/检查时间 |  | TIMESTAMP | 8 |  |
| 56 | CHECK_OPERATOR_ID | 核对人员标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 57 | CHECK_BY_NO | 核对/审核操作员编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 58 | CHECK_BY_NAME | 核对/审核姓名 |  | VARCHAR | 128 |  |
| 59 | CHECK_OPERATOR_AT | 核对日期时间 |  | TIMESTAMP | 8 |  |
| 60 | EVALUATION_OPERATOR_ID | 评价医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 61 | EVALUATION_BY_NO | 评价/报告医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 62 | EVALUATION_BY_NAME | 评价/报告医生姓名 |  | VARCHAR | 128 |  |
| 63 | EVALUATION_AT | 评价时间 |  | TIMESTAMP | 8 |  |
| 64 | EVALUATION_CONTENT | 评价内容 |  | VARCHAR | 1024 |  |
| 65 | INFECTIOUS_DISEASE_FLAG | 传染病标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 66 | INFECTIOUS_DISEASE_RPT_NO | 传染病报告单号 |  | VARCHAR | 64 |  |
| 67 | CRITICAL_FLAG | 危急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 68 | CV_REPORT_NO | 危急值报告单号 |  | VARCHAR | 64 |  |
| 69 | MEDTECH_RPT_STATUS | 医技报告状态代码 | 399210563:送检,399585589:预发布,436610:已发布,436595:撤销... | VARCHAR | 64 |  |
| 70 | MEDTECH_RPT_STATUS_NO | 医技报告状态编码 |  | VARCHAR | 64 |  |
| 71 | MEDTECH_RPT_STATUS_NAME | 医技报告状态名称 |  | VARCHAR | 64 |  |
| 72 | MEMO | 备注 |  | VARCHAR | 1024 |  |
| 73 | CA_AT | CA签名时间 |  | TIMESTAMP | 8 |  |
| 74 | CA_SIGN_NAME | CA签名信息 |  | VARCHAR | 256 |  |
| 75 | MEDTECH_RPT_RECEIVE_AT | 领取报告日期 |  | TIMESTAMP | 8 |  |
| 76 | IMAGE_FTP_ADDRESS | 检验原始报告地址 |  | VARCHAR | 2048 |  |
| 77 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 78 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 256 |  |
| 79 | CLIN_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 256 |  |
| 80 | CLI_ORDER_REQ_BY_NO | 临床医嘱申请人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 81 | CLI_ORDER_REQ_BY_NAME | 临床医嘱申请人名称 |  | VARCHAR | 128 |  |
| 82 | CLI_ORDER_REQ_AT | 临床医嘱申请时间 |  | TIMESTAMP | 8 |  |
| 83 | PUBLISH_AT | 发布时间 |  | TIMESTAMP | 8 |  |
| 84 | PUBLISHER_BY | 发布医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 85 | PUBLISHER_BY_NO | 发布医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 86 | PUBLISHER_BY_NAME | 发布医生姓名-冗 |  | VARCHAR | 128 |  |
| 87 | RPT_CORRECT_FLAG | 检验报告正确标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 88 | APPROVE_AT | 报告批准时间 |  | TIMESTAMP | 8 |  |
| 89 | CHARGE_FLAG | 收费标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 90 | HOSPITAL_AREA_NO | 院区编码-统计专用 |  | VARCHAR | 64 |  |
| 91 | MC_LMP_DESC | 生理周期描述信息 |  | VARCHAR | 64 |  |
| 92 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 93 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 94 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 95 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 96 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_LIS_REPORT_RESULT（检验医技报告结果）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_RESULT_ID | 医技报告结果标识 | 院内检验医技报告结果明细记录唯一编码 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_RESULT_NO | 医技报告结果序号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 检验医技报告单的唯一编码，关联MEDTECH_LIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 9 | LABTEST_INDEX_ID | 检验指标标识 |  | VARCHAR | 64 |  |
| 10 | LABTEST_INDEX_CODE | 检验指标代码 | DHCV00496 检验指标代码 | VARCHAR | 64 |  |
| 11 | LABTEST_INDEX_NO | 检验指标编码-冗 |  | VARCHAR | 64 |  |
| 12 | LABTEST_INDEX_NAME | 检验指标名称-冗 |  | VARCHAR | 128 |  |
| 13 | LABTEST_INDEX_ABBR | 检验指标英文缩写 |  | VARCHAR | 64 |  |
| 14 | LABTEST_RESULT | 检验结果 |  | VARCHAR | 8000 |  |
| 15 | LABTEST_RESULT_UNIT_CODE | 检验结果单位代码 | DHCV00755 检验结果单位代码 | VARCHAR | 64 |  |
| 16 | LABTEST_RESULT_UNIT_NO | 检验结果单位编码 |  | VARCHAR | 64 |  |
| 17 | LABTEST_RESULT_UNIT | 检验结果单位 |  | VARCHAR | 128 |  |
| 18 | LABTEST_RESULT_TYPE_CODE | 检验结果类型代码 | 377022:字符,377023:数值 | VARCHAR | 64 |  |
| 19 | LABTEST_RESULT_TYPE_NO | 检验结果类型编码-冗 |  | VARCHAR | 64 |  |
| 20 | LABTEST_RESULT_TYPE_NAME | 检验结果类型名称-冗 |  | VARCHAR | 128 |  |
| 21 | LABTEST_REF_VALUE | 检验结果参考值 |  | VARCHAR | 256 |  |
| 22 | LABTEST_RESULT_STATUS | 检验结果高低值状态代码 | 377028:正常,464932:异常,377029:偏低,377030:偏高,377031:阳性,377032:弱阳性,464933:不确定 | VARCHAR | 64 |  |
| 23 | LABTEST_RESULT_STATUS_NO | 检验结果高低值状态编码-冗 |  | VARCHAR | 64 |  |
| 24 | LABTEST_RESULT_STATUS_NAME | 检验结果高低值状态名称-冗 |  | VARCHAR | 64 |  |
| 25 | LAB_EXAM_METHOD_CODE | 检验方法 |  | VARCHAR | 64 |  |
| 26 | LAB_EXAM_METHOD_NO | 检验方法编码 |  | VARCHAR | 64 |  |
| 27 | LAB_EXAM_METHOD_NAME | 检验方法名称 |  | VARCHAR | 128 |  |
| 28 | CRITICAL_VALUE | 危急值参考值 |  | VARCHAR | 256 |  |
| 29 | CRITICAL_FLAG | 危急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 30 | CV_REPORT_NO | 危急值报告单号 |  | VARCHAR | 64 |  |
| 31 | INFECTIOUS_DISEASE_FLAG | 传染病标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 32 | INFECTIOUS_DISEASE_RPT_NO | 传染病报告单号 |  | VARCHAR | 64 |  |
| 33 | PRINT_SERIAL_NUMBER | 打印序号(排序序号） |  | INTEGER | 4 |  |
| 34 | PRINT_GROUP_NUMBER | 打印分组序号 |  | INTEGER | 4 |  |
| 35 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 36 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 37 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 38 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 39 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_LIS_REPORT_EXT（检验报告扩展信息）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_EXT_ID | 医技报告扩展信息标识 | 院内检验医技报告扩展明细信息唯一编码 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_EXT_NO | 医技报告扩展信息序号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 检验医技报告单的唯一编码，关联MEDTECH_LIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 9 | LABTEST_EXTENSION_TYPE_NO | 检验描述扩展信息类别编码 |  | VARCHAR | 64 |  |
| 10 | LABTEST_EXTENSION_TYPE_NAME | 检验描述扩展信息类别名称 |  | VARCHAR | 64 |  |
| 11 | LABTEST_EXTENSION_NO | 检验描述扩展信息编码 |  | VARCHAR | 64 |  |
| 12 | LABTEST_EXTENSION_NAME | 检验描述扩展信息名称 |  | VARCHAR | 128 |  |
| 13 | LABTEST_EXTENSION_DESC | 检验描述扩展信息详细描述 |  | VARCHAR | 2048 |  |
| 14 | LABTEST_EXTENSION_OBJ_NO | 检验描述扩展信息文件类型 |  | VARCHAR | 16 |  |
| 15 | LABTEST_EXTENSION_OBJ | 检验描述扩展信息文件对象 |  | TEXT | -1 |  |
| 16 | SEQ_NO | 排序序号 |  | VARCHAR | 64 |  |
| 17 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 18 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 19 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 20 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 21 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_MIS_REPORT（微生物医技报告）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_ID | 医技报告标识（医技报告单号） | 微生物医技报告单的唯一编码，可以由就诊类型+报告类别+报告编号复合构成 | VARCHAR | 64 | ✓ |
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
| 38 | LABTEST_BARCODE_NO | 检验条行码 |  | VARCHAR | 256 |  |
| 39 | SPECI_NO | 标本编码 |  | VARCHAR | 64 |  |
| 40 | SPECI_NAME | 标本名称 |  | VARCHAR | 128 |  |
| 41 | SPECI_TEXT | 标本说明信息 |  | VARCHAR | 512 |  |
| 42 | SAMPLED_AT | 采样时间 |  | TIMESTAMP | 8 |  |
| 43 | SUBMITTED_AT | 送检时间 |  | TIMESTAMP | 8 |  |
| 44 | RECEIVE_AT | 接收时间 |  | TIMESTAMP | 8 |  |
| 45 | REQ_DOCTOR_BY | 申请医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 46 | REQ_DOCTOR_BY_NO | 申请医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 47 | REQ_DOCTOR_BY_NAME | 申请医生名称-冗 |  | VARCHAR | 128 |  |
| 48 | REQ_AT | 申请时间 |  | TIMESTAMP | 8 |  |
| 49 | EXEC_DEPT_ID | 检验/检查科室标识 | 关联字典表科室DICT_DEPT | VARCHAR | 64 |  |
| 50 | EXEC_DEPT_NO | 检验/检查科室编码-冗 | 关联字典表科室DICT_DEPT | VARCHAR | 32 |  |
| 51 | EXEC_DEPT_NAME | 检验/检查科室名称-冗 |  | VARCHAR | 64 |  |
| 52 | INSPECTION_OPERATOR_ID | 检验/检查医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 53 | INSPECTION_BY_NO | 检验/检查医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 54 | INSPECTION_BY_NAME | 检验/检查医生姓名 |  | VARCHAR | 128 |  |
| 55 | INSPECTION_AT | 检验/检查时间 |  | TIMESTAMP | 8 |  |
| 56 | CHECK_OPERATOR_ID | 核对人员标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 57 | CHECK_BY_NO | 核对/审核操作员编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 58 | CHECK_BY_NAME | 核对/审核姓名 |  | VARCHAR | 128 |  |
| 59 | CHECK_OPERATOR_AT | 核对日期时间 |  | TIMESTAMP | 8 |  |
| 60 | EVALUATION_OPERATOR_ID | 评价医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 61 | EVALUATION_BY_NO | 评价/报告医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 62 | EVALUATION_BY_NAME | 评价/报告医生姓名 |  | VARCHAR | 128 |  |
| 63 | EVALUATION_AT | 评价时间 |  | TIMESTAMP | 8 |  |
| 64 | EVALUATION_CONTENT | 评价内容 |  | VARCHAR | 1024 |  |
| 65 | INFECTIOUS_DISEASE_FLAG | 传染病标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 66 | INFECTIOUS_DISEASE_RPT_NO | 传染病报告单号 |  | VARCHAR | 64 |  |
| 67 | CRITICAL_FLAG | 危急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 68 | CV_REPORT_NO | 危急值报告单号 |  | VARCHAR | 64 |  |
| 69 | MEDTECH_RPT_STATUS | 医技报告状态代码 | 399210563:送检,399585589:预发布,436610:已发布,436595:撤销... | VARCHAR | 64 |  |
| 70 | MEDTECH_RPT_STATUS_NO | 医技报告状态编码 |  | VARCHAR | 64 |  |
| 71 | MEDTECH_RPT_STATUS_NAME | 医技报告状态名称 |  | VARCHAR | 64 |  |
| 72 | MEMO | 备注 |  | VARCHAR | 256 |  |
| 73 | CA_AT | CA签名时间 |  | TIMESTAMP | 8 |  |
| 74 | CA_SIGN_NAME | CA签名信息 |  | VARCHAR | 256 |  |
| 75 | MEDTECH_RPT_RECEIVE_AT | 领取报告日期 |  | TIMESTAMP | 8 |  |
| 76 | EXAM_RPT_LIST | 检验项目报告图片集合 |  | VARCHAR | 2048 |  |
| 77 | IMAGE_FTP_ADDRESS | 检验原始报告地址 |  | VARCHAR | 2048 |  |
| 78 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 79 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 256 |  |
| 80 | CLIN_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 256 |  |
| 81 | CLI_ORDER_REQ_BY_NO | 临床医嘱申请人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 82 | CLI_ORDER_REQ_BY_NAME | 临床医嘱申请人名称 |  | VARCHAR | 128 |  |
| 83 | CLI_ORDER_REQ_AT | 临床医嘱申请时间 |  | TIMESTAMP | 8 |  |
| 84 | PUBLISH_AT | 发布时间 |  | TIMESTAMP | 8 |  |
| 85 | PUBLISHER_BY | 发布医生标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 86 | PUBLISHER_BY_NO | 发布医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 87 | PUBLISHER_BY_NAME | 发布医生姓名-冗 |  | VARCHAR | 128 |  |
| 88 | RPT_CORRECT_FLAG | 检验报告正确标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 89 | APPROVE_AT | 报告批准时间 |  | TIMESTAMP | 8 |  |
| 90 | CHARGE_FLAG | 收费标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 91 | HOSPITAL_AREA_NO | 院区编码-统计专用 |  | VARCHAR | 64 |  |
| 92 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 93 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 94 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 95 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 96 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_MIS_REPORT_RESULT（微生物医技报告结果）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_RESULT_ID | 医技报告结果标识 | 院内微生物医技报告结果明细记录唯一编码 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_RESULT_NO | 医技报告结果序号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 微生物医技报告单的唯一编码，关联MEDTECH_MIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 9 | MIS_RPT_TYPE_CODE | 微生物报告分类代码 | 377039:培养报告,377040:涂片报告,377041:鉴定阴性报告,377042:药敏阳性报告 | VARCHAR | 64 |  |
| 10 | MIS_RPT_TYPE_NO | 微生物报告分类编码-冗 |  | VARCHAR | 64 |  |
| 11 | MIS_RPT_TYPE_NAME | 微生物报告分类名称-冗 |  | VARCHAR | 128 |  |
| 12 | MIS_TEST_METHOD_CODE | 微生物检验方法代码 | 377045:仪器,377046:抗酸染色,377047:墨汁染色,377048:革兰染色,377049:标本涂片评估 | VARCHAR | 64 |  |
| 13 | MIS_TEST_METHOD_NO | 微生物检验方法编码-冗 |  | VARCHAR | 64 |  |
| 14 | MIS_TEST_METHOD_NAME | 微生物检验方法名称-冗 |  | VARCHAR | 128 |  |
| 15 | RESULT_FLAG | 培养有结果标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 16 | MIS_CULTURE_RESULT | 微生物培养结果 |  | VARCHAR | 1024 |  |
| 17 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 18 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 19 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 20 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 21 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_MIS_REPORT_AUT_RESULT（微生物医技报告鉴定结果）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MIS_RPT_AUT_RESULT_ID | 医技微生物检验鉴定结果标识 | 院内微生物鉴定结果明细记录唯一编码 | VARCHAR | 64 | ✓ |
| 2 | MIS_RPT_AUT_RESULT_NO | 微生物检验鉴定结果序号 |  | VARCHAR | 64 |  |
| 3 | MEDTECH_RPT_ID | 医技报告标识 | 微生物医技报告单的唯一编码，关联MEDTECH_MIS_REPORT | VARCHAR | 64 |  |
| 4 | MEDTECH_RPT_NO | 医技报告单号 |  | VARCHAR | 64 |  |
| 5 | MEDTECH_RPT_RESULT_ID | 医技报告结果标识 | 院内微生物医技报告结果明细记录唯一编码，关联MEDTECH_MIS_REPORT_RESULT | VARCHAR | 64 |  |
| 6 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 |  |
| 7 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 |  |
| 8 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 9 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 10 | MEDTECH_RPT_RESULT_NO | 医技报告结果序号 |  | VARCHAR | 64 |  |
| 11 | BACTERIA_ID | 细菌ID |  | VARCHAR | 64 |  |
| 12 | BACTERIA_CODE | 细菌代码 | 432938:铅黄肠球菌,432947:乳酪短杆菌,432948:非发酵棒杆菌非发酵亚种,... | VARCHAR | 64 |  |
| 13 | BACTERIA_NO | 细菌编码 |  | VARCHAR | 64 |  |
| 14 | BACTERIA_ABBREV_ENG_NAME | 细菌英文名（缩写） |  | VARCHAR | 64 |  |
| 15 | BACTERIA_ENG_NAME | 细菌英文名（全） |  | VARCHAR | 128 |  |
| 16 | BACTERIA_NAME | 细菌名称 |  | VARCHAR | 128 |  |
| 17 | RPT_RESULT_AT | 检出时间 |  | TIMESTAMP | 8 |  |
| 18 | MULTI_DRUG_RESISTANT_FLAG | 多重耐药菌标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 19 | MULTIPLE_RESISTANT_CODE | 多重耐药代码 |  | VARCHAR | 64 |  |
| 20 | MULTIPLE_RESISTANT_NO | 多重耐药编码 |  | VARCHAR | 64 |  |
| 21 | MULTIPLE_RESISTANT_NAME | 多重耐药名称 |  | VARCHAR | 64 |  |
| 22 | BACTERIAL_QUANTITY_LEVEL | 标本培养出的细菌数量程度 |  | VARCHAR | 64 |  |
| 23 | COLONY_COUNT_DESC | 菌落计数描述 |  | VARCHAR | 64 |  |
| 24 | BACTERIA_EVALUATION | 鉴定结果评价 |  | VARCHAR | 2000 |  |
| 25 | BACTERIA_MEMO | 细菌备注 |  | VARCHAR | 256 |  |
| 26 | DRUG_RSS_MECH_DESC | 耐药机制描述 |  | VARCHAR | 128 |  |
| 27 | EVALUATION_CONTENT | 综合评价 |  | VARCHAR | 2000 |  |
| 28 | INFECTIOUS_DISEASE_RPT_NO | 传染病报告单号 |  | VARCHAR | 64 |  |
| 29 | CHARGE_FLAG | 收费标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 30 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 31 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 32 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 33 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 34 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_MIS_DRUG_SENS_RESULT（微生物药敏结果）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | DRUG_SENS_RESULT_ID | 药敏结果标识 | 院内微生物药敏检验结果唯一编码 | VARCHAR | 64 | ✓ |
| 2 | DRUG_SENS_RESULT_NO | 药敏结果序号 |  | VARCHAR | 64 |  |
| 3 | MIS_RPT_AUT_RESULT_ID | 医技微生物检验鉴定结果标识 | 院内微生物鉴定结果明细记录唯一编码,关联MEDTECH_MIS_REPORT_AUT_RESULT表 | VARCHAR | 64 |  |
| 4 | MIS_RPT_AUT_RESULT_NO | 微生物检验鉴定结果序号 |  | VARCHAR | 64 |  |
| 5 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 6 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 7 | ANTIBIOTIC_CODE | 抗生素代码 |  | VARCHAR | 64 |  |
| 8 | ANTIBIOTIC_NO | 抗生素编码-冗 |  | VARCHAR | 64 |  |
| 9 | ANTIBIOTIC_NAME | 抗生素名称-冗 |  | VARCHAR | 128 |  |
| 10 | ANTIBIOTIC_ABBR | 抗生素英文缩写 |  | VARCHAR | 64 |  |
| 11 | AST_RESULT | 抗生素检测结果值 |  | VARCHAR | 64 |  |
| 12 | AST_RESULT2 | 抗生素检测结果值(定量结果) |  | VARCHAR | 64 |  |
| 13 | AST_REF_VALUE | 抗生素结果参考值 |  | VARCHAR | 64 |  |
| 14 | AST_UNIT | 抗生素检测结果单位 |  | VARCHAR | 64 |  |
| 15 | DRUG_SENS_METHOD_CODE | 药敏方法代码 | 377057:MIC,377058:E-TEST,377059:DISK | VARCHAR | 64 |  |
| 16 | DRUG_SENS_METHOD_NO | 药敏方法编码-冗 |  | VARCHAR | 64 |  |
| 17 | DRUG_SENS_METHOD_NAME | 药敏方法名称-冗 |  | VARCHAR | 128 |  |
| 18 | DRUG_SENS_METHOD_ABBR | 药敏方法英文缩写 |  | VARCHAR | 64 |  |
| 19 | DRUG_SENS_RESULT_AT | 药敏结果时间 |  | TIMESTAMP | 8 |  |
| 20 | DRUG_SENS_RESULT_CODE | 药敏结果代码 | 64236:耐药,136204:敏感,136205:污染,136206:未做 | VARCHAR | 64 |  |
| 21 | RESULT_NO | 药敏结果编码 |  | VARCHAR | 64 |  |
| 22 | RESULT_NAME | 药敏结果名称 |  | VARCHAR | 128 |  |
| 23 | AST_RESULT2_NO | 解释分类编码(定量结果) |  | VARCHAR | 64 |  |
| 24 | AST_RESULT2_NAME | 解释分类名称(定量结果) |  | VARCHAR | 128 |  |
| 25 | CHARGE_FLAG | 收费标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 26 | SEQ_NO | 排序序号 |  | VARCHAR | 64 |  |
| 27 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 28 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 29 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 30 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 31 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_LAB_RPT_X_CLIN_ORDER（实验室报告与医嘱对应关系）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | MEDTECH_RPT_ID | 医技报告单号 | 根据医技报告类别编码，关联LIS、MIS、RIS等医技报告 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_RPT_TYPE_NO | 医技报告类别编码 |  | VARCHAR | 64 | ✓ |
| 3 | ENCOUNTER_TYPE_NO | 就诊类型编码 |  | VARCHAR | 64 | ✓ |
| 4 | CLIN_ORDER_ITEM_NO | 医嘱项序号 | 依据就诊类型编码，关联门诊或住院临床医嘱项目 | VARCHAR | 64 | ✓ |
| 5 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 64 |  |
| 6 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 7 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 8 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 9 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 10 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 11 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### MEDTECH_LIS_REQ_ITEM（医技检验申请项目）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | REQ_ITEM_ID | 检验申请单项目标识 | 检验申请单申请项目唯一序号 | VARCHAR | 64 | ✓ |
| 2 | MEDTECH_LIS_REQ_ID | 检验申请单标识 | 全院唯一检验申请序号 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 7 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 8 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 9 | FULL_NAME | 患者姓名 |  | VARCHAR | 128 |  |
| 10 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 11 | NEWBORN_NO | 婴儿序号 |  | VARCHAR | 64 |  |
| 12 | HIS_REQ_NO | His申请单号 | 同MEDTECH_LIS_REPORT表的CLIN_REQ_NO关联 | VARCHAR | 64 |  |
| 13 | MEDTECH_LIS_REQ_NO | 源系统申请序号 |  | VARCHAR | 64 |  |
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