# HDW表结构说明 - 输血

> 文档转换自: HDW表结构说明 - 输血.xlsx


## 表清单概览

| 表编码 | 表名称 | 域 | 主题 | 表序号 |
| --- | --- | --- | --- | --- |
| BLD_TRANSFUSION_REQ | 输血申请单 | 09-输血域 | 输血申请 | C0901301001 |
| BLD_TRANSFUSION_REQ_ITEM | 输血申请项目 | 09-输血域 | 输血申请 | C0901301002 |
| BLD_TRANSFUSION | 输血报告 | 09-输血域 | 输血信息 | C0902301001 |
| BLD_GROUP_TEST | 血型鉴定 | 09-输血域 | 输血信息 | C0902302001 |
| BLD_CROSSMATCHING | 交叉配血 | 09-输血域 | 输血信息 | C0902302002 |
| BLD_DISPENSE | 发血 | 09-输血域 | 输血信息 | C0902302003 |
| BLD_IN_OUT | 血袋出入库 | 09-输血域 | 输血信息 | C0902302004 |
| BLD_TRANSFUSION_AR | 输血不良反应 | 09-输血域 | 输血质控 | C0903401002 |
| BLD_DICT_TYPE | 血类型字典表 | 09-输血域 | 输血字典 | C0990901001 |

**共 9 张表**


## 字段结构详情


### BLD_TRANSFUSION_REQ（输血申请单）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_TRANSFUSION_REQ_ID | 输血申请单标识 | 全院唯一输血申请序号 | VARCHAR | 64 | ✓ |
| 2 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 6 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | FULL_NAME | 患者姓名 |  | VARCHAR | 128 |  |
| 9 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 10 | OUTP_MED_RECORD_NO | 门诊病历号（住院患者可以为空） |  | VARCHAR | 64 |  |
| 11 | INP_MED_RECORD_NO | 住院病历号（门诊患者可以为空） |  | VARCHAR | 64 |  |
| 12 | NEWBORN_NO | 婴儿序号 |  | VARCHAR | 64 |  |
| 13 | HIS_REQ_NO | His申请单号 | 作为BLD_TRANSFUSION表HIS_REQ_NO来源满足业务闭环要求 | VARCHAR | 64 |  |
| 14 | REQ_TYPE_CODE | 源申请单分类代码 |  | VARCHAR | 64 |  |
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
| 27 | EXAM_DEPT_CODE | 检查科室代码 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 28 | EXAM_DEPT_NO | 检查科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 29 | EXAM_DEPT_NAME | 检查科室名称-冗 |  | VARCHAR | 64 |  |
| 30 | VOID_BY | 作废操作员号 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 31 | VOID_BY_NAME | 作废操作员名称 |  | VARCHAR | 128 |  |
| 32 | VOID_AT | 作废日期 |  | TIMESTAMP | 8 |  |
| 33 | CONFIRM_FLAG | 确认标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 34 | URGENT_FLAG | 加急标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 35 | PAST_DISEASE_DESC | 临床信息(病史资料) |  | VARCHAR | 255 |  |
| 36 | EXAM_PURPOSE_DESC | 检查目的 |  | VARCHAR | 255 |  |
| 37 | BT_CONSENT_FLAG | 输血知情同意书标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 38 | BT_LOCATION_CODE | 输血地点代码 |  | VARCHAR | 64 |  |
| 39 | BT_LOCATION_NO | 输血地点编码-冗 |  | VARCHAR | 64 |  |
| 40 | BT_LOCATION_NAME | 输血地点名称-冗 |  | VARCHAR | 128 |  |
| 41 | BT_AT | 输血时间 |  | TIMESTAMP | 8 |  |
| 42 | SUPERIOR_DOCTOR_BY | 上级医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 43 | SUPERIOR_DOCTOR_BY_NO | 上级医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 44 | SUPERIOR_DOCTOR_BY_NAME | 上级医生名称-冗 |  | VARCHAR | 128 |  |
| 45 | DIRECTOR_DOCTOR_BY | 主任医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 46 | DIRECTOR_DOCTOR_BY_NO | 主任医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 47 | DIRECTOR_DOCTOR_BY_NAME | 主任医生名称-冗 |  | VARCHAR | 128 |  |
| 48 | PAT_BLD_TYPE | 受血者ABO血型代码 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 8 |  |
| 49 | PAT_BLD_TYPE_NO | 受血者ABO血型编码 |  | VARCHAR | 8 |  |
| 50 | PAT_BLD_TYPE_NAME | 受血者ABO血型名称 |  | VARCHAR | 32 |  |
| 51 | RH_BLD_TYPE | RH 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 8 |  |
| 52 | RH_BLD_TYPE_NO | RH 血型编码 |  | VARCHAR | 8 |  |
| 53 | RH_BLD_TYPE_NAME | RH 血型名称 |  | VARCHAR | 32 |  |
| 54 | BLD_ANTIBODY_SCREENING | 血清抗筛 |  | VARCHAR | 256 |  |
| 55 | HBSAG | 乙肝表面抗原 |  | VARCHAR | 256 |  |
| 56 | REQ_STATUS_NO | 申请单状态编码 |  | VARCHAR | 64 |  |
| 57 | REQ_STATUS_NAME | 申请单状态名称 |  | VARCHAR | 128 |  |
| 58 | HIV | HIV 检查结果 |  | VARCHAR | 256 |  |
| 59 | ANTI_HCV | Anti-HCV |  | VARCHAR | 256 |  |
| 60 | SYPHILIS | 梅毒 |  | VARCHAR | 256 |  |
| 61 | PLT | 血小板 |  | VARCHAR | 256 |  |
| 62 | PAST_MAT_HX | 生育史 |  | VARCHAR | 256 |  |
| 63 | HGB | 血红蛋白 |  | VARCHAR | 256 |  |
| 64 | HCT_PERCENT | 血细胞比容 |  | VARCHAR | 256 |  |
| 65 | ALT | ALT |  | VARCHAR | 256 |  |
| 66 | BT_HX | 输血史 |  | VARCHAR | 256 |  |
| 67 | RESERVE_BLD_APPT_CODE | 备血预约 |  | VARCHAR | 64 |  |
| 68 | REQ_STATUS | 申请单状态 |  | VARCHAR | 64 |  |
| 69 | REQ_RECEIVE_AT | 申请单接收时间 |  | TIMESTAMP | 8 |  |
| 70 | REQ_RECEIVE_BY | 申请单接受操作员 |  | VARCHAR | 64 |  |
| 71 | REQ_RECEIVE_BY_NO | 申请单接受操作员编码 |  | VARCHAR | 64 |  |
| 72 | REQ_RECEIVE_BY_NAME | 申请单接受操作员名称 |  | VARCHAR | 128 |  |
| 73 | REQ_RECEIVE_STATUS | 申请单接受状态 |  | VARCHAR | 64 |  |
| 74 | REQ_RECEIVE_STATUS_NO | 申请单接受状态编码 |  | VARCHAR | 64 |  |
| 75 | REQ_RECEIVE_STATUS_NAME | 申请单接受状态名称 |  | VARCHAR | 128 |  |
| 76 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 77 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 78 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 79 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 80 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_TRANSFUSION_REQ_ITEM（输血申请项目）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | REQ_ITEM_ID | 输血申请单项目标识 | 输血申请单申请项目唯一序号 | VARCHAR | 64 | ✓ |
| 2 | BLD_TRANSFUSION_REQ_ID | 输血申请单标识 | 全院唯一输血申请序号，关联BLD_TRANSFUSION_REQ表 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 7 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 8 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 9 | FULL_NAME | 患者姓名 |  | VARCHAR | 128 |  |
| 10 | OUTP_MED_RECORD_NO | 门诊病历号（住院患者可以为空） |  | VARCHAR | 64 |  |
| 11 | INP_MED_RECORD_NO | 住院病历号（门诊患者可以为空） |  | VARCHAR | 64 |  |
| 12 | REQ_AT | 申请日期 |  | TIMESTAMP | 8 |  |
| 13 | BLD_TRANSFUSION_REQ_ITEM_NO | 源系统申请明细序号 |  | VARCHAR | 64 |  |
| 14 | REQ_DEPT_CODE | 申请科室代码 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 15 | REQ_DEPT_NO | 申请科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 16 | REQ_DEPT_NAME | 申请科室名称-冗 |  | VARCHAR | 64 |  |
| 17 | REQ_WARD_CODE | 申请病区代码 | 关联字典-病区代码 | VARCHAR | 64 |  |
| 18 | REQ_WARD_NO | 申请病区编码-冗 | 关联字典-病区代码 | VARCHAR | 32 |  |
| 19 | REQ_WARD_NAME | 申请病区名称-冗 |  | VARCHAR | 64 |  |
| 20 | BED_NO | 床位号 | 关联字典-床位DICT_BED | VARCHAR | 32 |  |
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
| 31 | REQ_STATUS_CODE | 申请单状态 |  | VARCHAR | 64 |  |
| 32 | REQ_STATUS_FLAG | 申请单有效标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 33 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 34 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 35 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 36 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 37 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_TRANSFUSION（输血报告）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_TRANFUSION_ID | 输血报告标识 | 院内输血报告唯一序号 | VARCHAR | 64 | ✓ |
| 2 | BLD_TRANFUSION_NO | 源系统输血序号 |  | VARCHAR | 64 |  |
| 3 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 7 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 8 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 9 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 10 | OUTP_MED_RECORD_NO | 门诊病历号（住院患者可以为空） |  | VARCHAR | 64 |  |
| 11 | INP_MED_RECORD_NO | 住院病历号（门诊患者可以为空） |  | VARCHAR | 64 |  |
| 12 | NEWBORN_NO | 婴儿序号 |  | VARCHAR | 64 |  |
| 13 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 14 | CLIN_ORDER_ID | 医嘱标识 |  | VARCHAR | 64 |  |
| 15 | CLIN_ORDER_ITEM_ID | 医嘱项标识 |  | VARCHAR | 64 |  |
| 16 | CLI_ORDER_NO | 医嘱序号 |  | VARCHAR | 64 |  |
| 17 | CLI_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 64 |  |
| 18 | HIS_REQ_NO | His申请单号 |  | VARCHAR | 64 |  |
| 19 | RHE_BLD_TYPE_CODE | RHE 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 20 | RHE_BLD_TYPE_NO | RHE 血型编码 |  | VARCHAR | 64 |  |
| 21 | RHE_BLD_TYPE_NAME | RHE 血型名称 |  | VARCHAR | 128 |  |
| 22 | RHC_BLD_TYPE_CODE | RHC 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 23 | RHC_BLD_TYPE_NO | RHC 血型编码 |  | VARCHAR | 64 |  |
| 24 | RHC_BLD_TYPE_NAME | RHC 血型名称 |  | VARCHAR | 128 |  |
| 25 | ABO_BLD_TYPE_CODE | ABO 血型 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 26 | ABO_BLD_TYPE_NO | ABO 血型编码-冗 |  | VARCHAR | 64 |  |
| 27 | ABO_BLD_TYPE_NAME | ABO 血型名称-冗 |  | VARCHAR | 128 |  |
| 28 | RHD_BLD_TYPE_CODE | RH(D)血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 29 | RHD_BLD_TYPE_NO | RH(D)血型编码-冗 |  | VARCHAR | 64 |  |
| 30 | RHD_BLD_TYPE_NAME | RH(D)血型名称-冗 |  | VARCHAR | 128 |  |
| 31 | BLD_DONATION_NO | 献血码 |  | VARCHAR | 32 |  |
| 32 | BLD_COMPONENT_NO | 成分码编码 |  | VARCHAR | 64 |  |
| 33 | BLD_COMPONENT_NAME | 成分码名称（血类型名称） |  | VARCHAR | 128 |  |
| 34 | BLD_TRAN_VOL | 输血量 |  | NUMERIC | 10 |  |
| 35 | BLD_TRAN_VOL_UNIT | 输血量单位 |  | VARCHAR | 10 |  |
| 36 | BLD_RECEIVE_CHECK_AT | 领血核对时间 |  | TIMESTAMP | 8 |  |
| 37 | BLD_RECEIVE_CHECK_1_BY | 核对护士 1 代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 38 | BLD_RECEIVE_CHECK_1_BY_NO | 核对护士 1 编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 39 | BLD_RECEIVE_CHECK_1_BY_NAME | 核对护士 1 名称-冗 |  | VARCHAR | 128 |  |
| 40 | BLD_RECEIVE_CHECK_2_BY | 核对护士 2 代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 41 | BLD_RECEIVE_CHECK_2_BY_NO | 核对护士 2 编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 42 | BLD_RECEIVE_CHECK_2_BY_NAME | 核对护士 2 名称-冗 |  | VARCHAR | 128 |  |
| 43 | BLD_TRANFUSION_BY | 输血人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 44 | BLD_TRANFUSION_BY_NO | 输血人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 45 | BLD_TRANFUSION_BY_NAME | 输血人名称-冗 |  | VARCHAR | 128 |  |
| 46 | BLD_TRANFUSION_CHECK_BY | 输血核对人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 47 | BLD_TRANFUSION_CHECK_BY_NO | 输血核对人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 48 | BLD_TRANFUSION_CHECK_BY_NAME | 输血核对人名称-冗 |  | VARCHAR | 128 |  |
| 49 | BLD_TRANFUSION_START_AT | 输血开始时间 |  | TIMESTAMP | 8 |  |
| 50 | BLD_TRANFUSION_END_AT | 输血结束时间 |  | TIMESTAMP | 8 |  |
| 51 | END_BY | 结束操作员代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 52 | END_BY_NO | 结束操作员编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 53 | END_BY_NAME | 结束操作员名称-冗 |  | VARCHAR | 128 |  |
| 54 | BLD_TRANFUSION_STATUS | 输血状态 | 399203380:已领血,399203381:输血中,399203382:输血结束 | VARCHAR | 64 |  |
| 55 | BLD_TRANFUSION_STATUS_NO | 输血状态编码 |  | VARCHAR | 64 |  |
| 56 | BLD_TRANFUSION_STATUS_NAME | 输血状态名称 |  | VARCHAR | 128 |  |
| 57 | DRIP_RATE | 滴速 |  | VARCHAR | 32 |  |
| 58 | BLD_TRANFUSION_FLAG | 输血史标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 59 | BLD_TRANFUSION_NATURE_NO | 输血性质编码 |  | VARCHAR | 64 |  |
| 60 | BLD_TRANFUSION_NATURE_NAME | 输血性质名称 |  | VARCHAR | 128 |  |
| 61 | BLD_TRANFUSION_COUNT | 输血次数 |  | INTEGER | 4 |  |
| 62 | BLD_TRANFUSION_REASON_DESC | 输血原因 |  | VARCHAR | 100 |  |
| 63 | BLD_TRANFUSION_PROCESS_DESC | 输血过程记录 |  | VARCHAR | 200 |  |
| 64 | BLD_BAGS_BARCODE_NO | 血袋编码 |  | VARCHAR | 128 |  |
| 65 | BLD_TRAN_REACT_FLAG | 输血反应标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 66 | BLD_TRAN_INDICATOR_DESC | 输血指征 |  | VARCHAR | 200 |  |
| 67 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 68 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 69 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 70 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 71 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_GROUP_TEST（血型鉴定）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_GROUP_TEST_ID | 血型鉴定标识 | 血型鉴定测试操作唯一编号 | VARCHAR | 64 | ✓ |
| 2 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 6 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 9 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 10 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 64 |  |
| 11 | CLIN_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 64 |  |
| 12 | BLD_GROUP_TEST_RPT_NO | 报告单号 |  | VARCHAR | 64 |  |
| 13 | HIS_REQ_NO | His申请单号 | 同BLD_TRANSFUSION表HIS_REQ_NO关联满足业务闭环要求 | VARCHAR | 64 |  |
| 14 | REQ_DEPT_CODE | 申请科室代码 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 64 |  |
| 15 | REQ_DEPT_NO | 申请科室编码-冗 | 关联科室字典表DICT_DEPT,该项目必填 | VARCHAR | 32 |  |
| 16 | REQ_DEPT_NAME | 申请科室名称-冗 |  | VARCHAR | 64 |  |
| 17 | REQ_DOC_BY | 申请医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 18 | REQ_DOC_NO | 申请医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 19 | REQ_DOC_NAME | 申请医生名称-冗 |  | VARCHAR | 128 |  |
| 20 | COLLECT_DOC_BY | 采集人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 21 | COLLECT_DOC_NO | 采集人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 22 | COLLECT_DOC_NAME | 采集人名称-冗 |  | VARCHAR | 128 |  |
| 23 | COLLECT_AT | 采集时间 |  | TIMESTAMP | 8 |  |
| 24 | SPECI_NO | 标本编码 |  | VARCHAR | 64 |  |
| 25 | TEST_DOC_BY | 检测医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 26 | TEST_DOC_NO | 检测医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 27 | TEST_DOC_NAME | 检查医生名称-冗 |  | VARCHAR | 128 |  |
| 28 | TEST_START_AT | 开始检测时间 |  | TIMESTAMP | 8 |  |
| 29 | LABTEST_METHOD_CODE | 检验方法代码 |  | VARCHAR | 64 |  |
| 30 | LABTEST_METHOD_NO | 检验方法编码 |  | VARCHAR | 64 |  |
| 31 | LABTEST_METHOD_NAME | 检验方法名称 |  | VARCHAR | 128 |  |
| 32 | AUDIT_DOC_BY | 审核人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 33 | AUDIT_DOC_NO | 审核人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 34 | AUDIT_DOC_NAME | 审核人名称-冗 |  | VARCHAR | 128 |  |
| 35 | RPT_REVIEW_AT | 报告审核时间 |  | TIMESTAMP | 8 |  |
| 36 | RPT_RELEASE_AT | 报告发布时间 |  | TIMESTAMP | 8 |  |
| 37 | ABO_BLD_TYPE_CODE | ABO 血型代码 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 38 | ABO_BLD_TYPE_NO | ABO 血型编码-冗 |  | VARCHAR | 64 |  |
| 39 | ABO_BLD_TYPE_NAME | ABO 血型名称-冗 |  | VARCHAR | 128 |  |
| 40 | ABO_REVERSE_BLD_TYPING_CODE | ABO 反定型血型代码 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 41 | ABO_REVERSE_BLD_TYPING_NO | ABO 反定型血型编码 |  | VARCHAR | 64 |  |
| 42 | RHD_BLD_TYPE_CODE | RH(D)血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 43 | RHD_BLD_TYPE_NO | RH(D)血型编码-冗 |  | VARCHAR | 64 |  |
| 44 | RHD_BLD_TYPE_NAME | RH(D)血型名称-冗 |  | VARCHAR | 128 |  |
| 45 | RHE_BLD_TYPE_CODE | RHE 血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 46 | RHE_BLD_TYPE_NO | RHE 血型编码-冗 |  | VARCHAR | 64 |  |
| 47 | RHE_BLD_TYPE_NAME | RHE 血型名称-冗 |  | VARCHAR | 128 |  |
| 48 | RHC_BLD_TYPE_CODE | RHC 血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 49 | RHC_BLD_TYPE_NO | RHC 血型编码-冗 |  | VARCHAR | 64 |  |
| 50 | RHC_BLD_TYPE_NAME | RHC 血型名称-冗 |  | VARCHAR | 128 |  |
| 51 | BLD_ANTIBODY_SCREENING_DESC | 血清抗筛 |  | VARCHAR | 64 |  |
| 52 | HBSAG_DESC | HBsAg |  | VARCHAR | 64 |  |
| 53 | HCV_ANTIGEN_DESC | 抗 HCV |  | VARCHAR | 64 |  |
| 54 | HIV_ANTIGEN_DESC | 抗 HIV |  | VARCHAR | 64 |  |
| 55 | SYPHILIS_DESC | 梅毒 |  | VARCHAR | 64 |  |
| 56 | HCVCAG_DESC | HCVcAg |  | VARCHAR | 64 |  |
| 57 | A_CELL_ANTIGEN_DESC | 抗 A 细胞 |  | VARCHAR | 64 |  |
| 58 | B_CELL_ANTIGEN_DESC | 抗 B 细胞 |  | VARCHAR | 64 |  |
| 59 | A_CELL_DESC | A 细胞 |  | VARCHAR | 64 |  |
| 60 | B_CELL_DESC | B 细胞 |  | VARCHAR | 64 |  |
| 61 | O_CELL_DESC | O 细胞 |  | VARCHAR | 64 |  |
| 62 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 63 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 64 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 65 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 66 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_CROSSMATCHING（交叉配血）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_CROSSMATCHING_ID | 交叉配血标识 | 全院交叉配血操作唯一序号 | VARCHAR | 64 | ✓ |
| 2 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 6 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 9 | OUTP_MED_RECORD_NO | 门诊病历号（住院患者可以为空） |  | VARCHAR | 64 |  |
| 10 | INP_MED_RECORD_NO | 住院病历号（门诊患者可以为空） |  | VARCHAR | 64 |  |
| 11 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 12 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 64 |  |
| 13 | CLIN_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 64 |  |
| 14 | BLD_CROSSMATCHING_RPT_NO | 报告单号 |  | VARCHAR | 64 |  |
| 15 | HIS_REQ_NO | His申请单号 | 同BLD_TRANSFUSION表HIS_REQ_NO关联满足业务闭环要求 | VARCHAR | 64 |  |
| 16 | ABO_BLD_TYPE_CODE | ABO 血型 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 17 | ABO_BLD_TYPE_NO | ABO 血型编码-冗 |  | VARCHAR | 64 |  |
| 18 | ABO_BLD_TYPE_NAME | ABO 血型名称-冗 |  | VARCHAR | 128 |  |
| 19 | RHD_BLD_TYPE_CODE | RH(D)血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 20 | RHD_BLD_TYPE_NO | RH(D)血型编码-冗 |  | VARCHAR | 64 |  |
| 21 | RHD_BLD_TYPE_NAME | RH(D)血型名称-冗 |  | VARCHAR | 128 |  |
| 22 | RHE_BLD_TYPE_CODE | RHE 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 23 | RHE_BLD_TYPE_NO | RHE 血型编码 |  | VARCHAR | 64 |  |
| 24 | RHE_BLD_TYPE_NAME | RHE 血型名称 |  | VARCHAR | 128 |  |
| 25 | RHC_BLD_TYPE_CODE | RHC 血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 26 | RHC_BLD_TYPE_NO | RHC 血型编码-冗 |  | VARCHAR | 64 |  |
| 27 | RHC_BLD_TYPE_NAME | RHC 血型名称-冗 |  | VARCHAR | 128 |  |
| 28 | BLD_DONATION_NO | 献血码 |  | VARCHAR | 32 |  |
| 29 | COMPONENT_NO | 成分码编码 |  | VARCHAR | 64 |  |
| 30 | COMPONENT_NAME | 成分码名称 |  | VARCHAR | 128 |  |
| 31 | BLD_BAG_NO | 血袋编号 |  | VARCHAR | 64 |  |
| 32 | ITEM_QTY | 配血量 |  | NUMERIC | 16 |  |
| 32 | ITEM_UNIT | 配血量单位 |  | VARCHAR | 32 |  |
| 33 | ABO_RECHECK_CODE | ABO血型复检代码 |  | VARCHAR | 64 |  |
| 34 | ABO_RECHECK_NO | ABO血型复检编码-冗 |  | VARCHAR | 64 |  |
| 35 | ABO_RECHECK_NAME | ABO血型复检名称-冗 |  | VARCHAR | 128 |  |
| 36 | RHD_RECHECK_CODE | RHD 复检代码 |  | VARCHAR | 64 |  |
| 37 | RHD_RECHECK_NO | RHD 复检编码-冗 |  | VARCHAR | 64 |  |
| 38 | RHD_RECHECK_NAME | RHD 复检名称-冗 |  | VARCHAR | 128 |  |
| 39 | BLD_CROSSMATCHING_TEST_DESC | 交叉配血实验结果 |  | VARCHAR | 200 |  |
| 40 | BLD_CROSSMATCHING_TEST_AT | 交叉配血试验时间 |  | TIMESTAMP | 8 |  |
| 41 | TEST_BY | 实验人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 42 | TEST_BY_NO | 实验人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 43 | TEST_BY_NAME | 实验人名称-冗 |  | VARCHAR | 128 |  |
| 44 | AUDIT_DOCTOR_BY | 审核者 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 45 | AUDIT_DOCTOR_BY_NO | 审核者编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 46 | AUDIT_DOCTOR_BY_NAME | 审核者姓名 |  | VARCHAR | 128 |  |
| 47 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 48 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 49 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 50 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 51 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_DISPENSE（发血）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_DISPENSE_ID | 发血标识 | 输血发血操作唯一序号 | VARCHAR | 64 | ✓ |
| 2 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 3 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 4 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 6 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 7 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 8 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 9 | OUTP_MED_RECORD_NO | 门诊病历号（住院患者可以为空） |  | VARCHAR | 64 |  |
| 10 | INP_MED_RECORD_NO | 住院病历号（门诊患者可以为空） |  | VARCHAR | 64 |  |
| 11 | CLIN_REQ_NO | 电子申请单序号 |  | VARCHAR | 64 |  |
| 12 | CLIN_ORDER_NO | 医嘱序号 |  | VARCHAR | 64 |  |
| 13 | CLIN_ORDER_ITEM_NO | 医嘱项序号 |  | VARCHAR | 64 |  |
| 14 | BLD_GROUP_EXAM_RPT_NO | 报告单号 |  | VARCHAR | 64 |  |
| 15 | HIS_REQ_NO | His申请单号 | 同BLD_TRANSFUSION表HIS_REQ_NO关联满足业务闭环要求 | VARCHAR | 64 |  |
| 16 | ABO_BLD_TYPE_CODE | ABO 血型 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 17 | ABO_BLD_TYPE_NO | ABO 血型编码-冗 |  | VARCHAR | 64 |  |
| 18 | ABO_BLD_TYPE_NAME | ABO 血型名称-冗 |  | VARCHAR | 128 |  |
| 19 | RHD_BLD_TYPE_CODE | RH(D)血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 20 | RHD_BLD_TYPE_NO | RH(D)血型编码-冗 |  | VARCHAR | 64 |  |
| 21 | RHD_BLD_TYPE_NAME | RH(D)血型名称-冗 |  | VARCHAR | 128 |  |
| 22 | RHE_BLD_TYPE_CODE | RHE 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 23 | RHE_BLD_TYPE_NO | RHE 血型编码 |  | VARCHAR | 64 |  |
| 24 | RHE_BLD_TYPE_NAME | RHE 血型名称 |  | VARCHAR | 128 |  |
| 25 | RHC_BLD_TYPE_CODE | RHC 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 26 | RHC_BLD_TYPE_NO | RHC 血型编码 |  | VARCHAR | 64 |  |
| 27 | RHC_BLD_TYPE_NAME | RHC 血型名称 |  | VARCHAR | 128 |  |
| 28 | BLD_DONATION_NO | 献血码 |  | VARCHAR | 32 |  |
| 29 | BLD_COMPONENT_NO | 成分码编码 |  | VARCHAR | 64 |  |
| 30 | BLD_COMPONENT_NAME | 成分码名称（血类型名称） |  | VARCHAR | 128 |  |
| 31 | BLD_BAG_NO | 血袋编号 |  | VARCHAR | 64 |  |
| 32 | BLD_DISPENSE_VOL | 发血量 |  | NUMERIC | 10 |  |
| 33 | BLD_DISPENSE_VOL_UNIT | 发血量单位 |  | VARCHAR | 10 |  |
| 34 | ABO_RECHECK_CODE | ABO血型复检代码 |  | VARCHAR | 64 |  |
| 35 | ABO_RECHECK_NO | ABO血型复检编码-冗 |  | VARCHAR | 64 |  |
| 36 | ABO_RECHECK_NAME | ABO血型复检名称-冗 |  | VARCHAR | 128 |  |
| 37 | RHD_RECHECK_CODE | RHD 复检代码 |  | VARCHAR | 64 |  |
| 38 | RHD_RECHECK_NO | RHD 复检编码-冗 |  | VARCHAR | 64 |  |
| 39 | RHD_RECHECK_NAME | RHD 复检名称-冗 |  | VARCHAR | 128 |  |
| 40 | BLD_CROSSMATCHING_TEST_DESC | 交叉配血实验结果 |  | VARCHAR | 200 |  |
| 41 | BLD_CROSSMATCHING_TEST_AT | 交叉配血试验时间 |  | TIMESTAMP | 8 |  |
| 42 | TEST_BY | 实验人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 43 | TEST_BY_NO | 实验人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 44 | TEST_BY_NAME | 实验人名称-冗 |  | VARCHAR | 128 |  |
| 45 | RETEST_DOC_BY | 复检医生代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 46 | RETEST_DOC_BY_NO | 复检医生编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 47 | RETEST_DOC_BY_NAME | 复检医生名称-冗 |  | VARCHAR | 128 |  |
| 48 | BLD_DISP_AT | 发血时间 |  | TIMESTAMP | 8 |  |
| 49 | BLD_DISP_BY | 发血人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 50 | BLD_DISP_BY_NO | 发血人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 51 | BLD_DISP_BY_NAME | 发血人名称-冗 |  | VARCHAR | 128 |  |
| 52 | BLD_RECEIVE_AT | 领血时间 |  | TIMESTAMP | 8 |  |
| 53 | BLD_RECEIVE_BY | 领血人代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 54 | BLD_RECEIVE_BY_NO | 领血人编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 55 | BLD_RECEIVE_BY_NAME | 领血人名称-冗 |  | VARCHAR | 128 |  |
| 56 | BLD_BREED_NO | 血型号编码 | 关联字典血类型BLD_DICT_TYPE | VARCHAR | 64 |  |
| 57 | BLD_BREED_NAME | 血型号名称 |  | VARCHAR | 128 |  |
| 58 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 59 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 60 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 61 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 62 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_IN_OUT（血袋出入库）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_IN_OUT_ID | 血袋出入库标识 |  | VARCHAR | 64 | ✓ |
| 2 | PROVIDE_CODE | 献血码 |  | VARCHAR | 64 |  |
| 3 | COMPONENT_CODE | 成分码 |  | VARCHAR | 64 |  |
| 4 | COMPONENT_NO | 成分码编码 |  | VARCHAR | 64 |  |
| 5 | COMPONENT_NAME | 成分码名称 |  | VARCHAR | 128 |  |
| 6 | DONOR_BY_NAME | 献血人姓名 |  | VARCHAR | 128 |  |
| 7 | BLD_BREED_CODE | 血小类型码 |  | VARCHAR | 64 |  |
| 8 | BLD_BREED_NO | 血类型编码 | 关联血类型字典表BLD_DICT_TYPE | VARCHAR | 64 |  |
| 9 | BLD_BREED_NAME | 血类型名称 |  | VARCHAR | 128 |  |
| 10 | ABO_TYPE_CODE | 血型 |  | VARCHAR | 64 |  |
| 11 | ABO_BLD_TYPE_CODE | ABO 血型代码 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 12 | ABO_BLD_TYPE_NO | ABO 血型编码 |  | VARCHAR | 64 |  |
| 13 | ABO_BLD_TYPE_NAME | ABO 血型名称 |  | VARCHAR | 128 |  |
| 14 | RH_TYPE_CODE | rh血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 15 | RHD_BLD_TYPE_CODE | RH(D)血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 16 | RHD_BLD_TYPE_NO | RH(D)血型编码 |  | VARCHAR | 64 |  |
| 17 | RHD_BLD_TYPE_NAME | RH(D)血型名称 |  | VARCHAR | 128 |  |
| 18 | RHE_BLD_TYPE_CODE | RHE 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 19 | RHE_BLD_TYPE_NO | RHE 血型编码 |  | VARCHAR | 64 |  |
| 20 | RHE_BLD_TYPE_NAME | RHE 血型名称 |  | VARCHAR | 128 |  |
| 21 | RHC_BLD_TYPE_CODE | RHC 血型代码 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 22 | RHC_BLD_TYPE_NO | RHC 血型编码 |  | VARCHAR | 64 |  |
| 23 | RHC_BLD_TYPE_NAME | RHC 血型名称 |  | VARCHAR | 128 |  |
| 24 | BLOOD_AMOUNT | 血浆数 |  | NUMERIC | 9 |  |
| 25 | SUM_PRICE | 总计价格 |  | NUMERIC | 15 |  |
| 26 | COLLECT_AT | 采集时间 |  | TIMESTAMP | 8 |  |
| 27 | EXPIRE_AT | 过期时间 |  | TIMESTAMP | 8 |  |
| 28 | IN_OUT_STATUS | 进出状态 |  | VARCHAR | 64 |  |
| 29 | IN_DOCTOR_BY | 入库医生 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 30 | IN_DOCTOR_BY_NO | 入库医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 31 | IN_DOCTOR_BY_NAME | 入库医生名称 |  | VARCHAR | 128 |  |
| 32 | IN_AT | 入库时间 |  | TIMESTAMP | 8 |  |
| 33 | OUT_DOCTOR_BY | 报废医生 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 34 | OUT_DOCTOR_BY_NO | 报废医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 35 | OUT_DOCTOR_BY_NAME | 报废医生姓名 |  | VARCHAR | 128 |  |
| 36 | OUT_AT | 报废时间 |  | TIMESTAMP | 8 |  |
| 37 | OUT_REASON_DESC | 报废原因 |  | VARCHAR | 1024 |  |
| 38 | DONOR_BY | 献血人码 |  | VARCHAR | 64 |  |
| 39 | BLD_BAG_NO | 血袋编号 |  | VARCHAR | 64 |  |
| 40 | BLD_BAG_PROCESS_FLAG | 包装袋处理标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 41 | BLD_BAG_PROCESS_BY | 血袋处理医生 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 42 | BLD_BAG_PROCESS_BY_NO | 血袋处理医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 43 | BLD_BAG_PROCESS_BY_NAME | 血袋处理医生姓名 |  | VARCHAR | 128 |  |
| 44 | BLD_BAG_PROCESS_AT | 血袋处理时间 |  | TIMESTAMP | 8 |  |
| 45 | CONFIRM_DOCTOR_BY | 确认医生 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 46 | CONFIRM_DOCTOR_BY_NO | 确认医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 47 | CONFIRM_DOCTOR_BY_NAME | 确认医生姓名 |  | VARCHAR | 128 |  |
| 48 | IN_TYPE_CODE | 入库类型 |  | VARCHAR | 64 |  |
| 49 | IN_TYPE_NO | 入库类型编码 |  | VARCHAR | 64 |  |
| 50 | IN_TYPE_NAME | 入库类型名称 |  | VARCHAR | 128 |  |
| 51 | IN_REASON_DESC | 入库原因 |  | VARCHAR | 64 |  |
| 52 | OUT_TYPE_CODE | 出库类型 |  | VARCHAR | 64 |  |
| 53 | OUT_TYPE_NO | 出库类型编码 |  | VARCHAR | 64 |  |
| 54 | OUT_TYPE_NAME | 出库类型名称 |  | VARCHAR | 128 |  |
| 55 | VERIFY_ABO_TYPE_CODE | 复审血型 |  | VARCHAR | 64 |  |
| 56 | VERIFY_ABO_TYPE_NO | 复审ABO血型 |  | VARCHAR | 64 |  |
| 57 | VERIFY_RH_TYPE_CODE | 复审rh血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 58 | VERIFY_RH_TYPE_NO | 复审RH血型 |  | VARCHAR | 64 |  |
| 59 | COMMENT | 备注 |  | VARCHAR | 2000 |  |
| 60 | AUDIT_STATUS | 审核状态 |  | VARCHAR | 64 |  |
| 61 | AUDIT_STATUS_NO | 审核状态编码 |  | VARCHAR | 64 |  |
| 62 | AUDIT_STATUS_NAME | 审核状态名称 |  | VARCHAR | 64 |  |
| 63 | AUDIT_AT | 审核时间 |  | TIMESTAMP | 8 |  |
| 64 | AUDIT_DOCTOR_BY | 审核者 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 65 | AUDIT_DOCTOR_BY_NO | 审核者编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 66 | AUDIT_DOCTOR_BY_NAME | 审核者姓名 |  | VARCHAR | 128 |  |
| 67 | AUDIT_COMMENT_DESC | 审核备注 |  | VARCHAR | 1024 |  |
| 68 | AUDIT_APPLY_AT | 审核申请时间 |  | TIMESTAMP | 8 |  |
| 69 | AUDIT_APPLY_DOCTOR_BY | 审核申请医生 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 70 | AUDIT_APPLY_DOCTOR_BY_NO | 审核申请医生编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 71 | AUDIT_APPLY_DOCTOR_BY_NAME | 审核申请医生姓名 |  | VARCHAR | 128 |  |
| 72 | BLEACH_FLAG | 滤白 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 73 | RADIATE_FLAG | 辐射 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 74 | INACTIVIATE_FLAG | 灭活 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 75 | STORE_CODE | 库位号 |  | VARCHAR | 64 |  |
| 76 | STORE_ORDER_NO | 库位序号 |  | VARCHAR | 64 |  |
| 77 | PRE_STORE_CODE | 原库位代码 |  | VARCHAR | 64 |  |
| 78 | PRE_STORE_ORDER | 原库位序号 |  | VARCHAR | 64 |  |
| 79 | CONFIRM_AT | 确认时间 |  | TIMESTAMP | 8 |  |
| 80 | SELF_BLOOD_ID | 自体血id |  | VARCHAR | 64 |  |
| 81 | BLOOD_TAKE_BY | 领血人 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 82 | BLOOD_TAKE_BY_NO | 领血人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 83 | BLOOD_TAKE_BY_NAME | 领血人姓名 |  | VARCHAR | 128 |  |
| 84 | EXTERIOR | 物理外观 |  | VARCHAR | 64 |  |
| 85 | PACKAGE | 封装 |  | VARCHAR | 64 |  |
| 86 | TRANSPORT_CONDITION | 运输条件 |  | VARCHAR | 64 |  |
| 87 | LABEL | 标签 |  | VARCHAR | 64 |  |
| 88 | BLOOD_SEND_BY | 送血人 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 89 | BLOOD_SEND_BY_NO | 送血人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 90 | BLOOD_SEND_BY_NAME | 送血人姓名 |  | VARCHAR | 128 |  |
| 91 | STORE_TYPE_CODE | 库存类型 |  | VARCHAR | 64 |  |
| 92 | STORE_TYPE_NO | 库存类型编码 |  | VARCHAR | 64 |  |
| 93 | STORE_TYPE_NAME | 库存类型名称 |  | VARCHAR | 128 |  |
| 94 | STORE_PLACE | 存放地 |  | VARCHAR | 32 |  |
| 95 | DESTROY_BY | 销毁人 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 96 | DESTROY_BY_NO | 销毁人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 97 | DESTROY_BY_NAME | 销毁人名称 |  | VARCHAR | 128 |  |
| 98 | DESTROY_AT | 销毁时间 |  | TIMESTAMP | 8 |  |
| 99 | FAIL_DESC | 不合格项 |  | VARCHAR | 512 |  |
| 100 | RESTORE_BY | 送还护士代码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 101 | RESTORE_BY_NO | 送还护士编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 102 | RESTORE_BY_NAME | 送还护士名称 |  | VARCHAR | 128 |  |
| 103 | SELF_BLOOD_FLAG | 自体血标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 104 | RESTORE_AT | 病人退血时间 |  | TIMESTAMP | 8 |  |
| 105 | RESTORE_REASON_DESC | 病人退血原因 |  | VARCHAR | 256 |  |
| 106 | BAG_PROCESS_DESC | 包装袋处理备注 |  | VARCHAR | 512 |  |
| 107 | BAG_RETURN_BY | 送还血袋护工 |  | VARCHAR | 64 |  |
| 108 | BAG_RETURN_BY_NAME | 送还血袋护工姓名 |  | VARCHAR | 128 |  |
| 109 | BAG_RETURN_BY_NO | 送还血袋护工编码 |  | VARCHAR | 64 |  |
| 110 | BAG_RETURN_AT | 送还血袋时间 |  | TIMESTAMP | 8 |  |
| 111 | BAG_PROCESS_BATCH_NO | 处理批次号 |  | VARCHAR | 64 |  |
| 112 | ACCEPT_DESTROY_BY | 销毁血袋接收人(销毁由第三方操作，这里记录第三方操作人员) | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 113 | ACCEPT_DESTROY_BY_NO | 销毁血袋接收人编码(销毁由第三方操作，这里记录第三方操作人员) | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 114 | ACCEPT_DESTROY_BY_NAME | 销毁血袋接收人姓名(销毁由第三方操作，这里记录第三方操作人员) |  | VARCHAR | 128 |  |
| 115 | ACCEPT_DESTROY_AT | 销毁血袋接收时间 |  | TIMESTAMP | 8 |  |
| 116 | DONOR_SEX | 献血人性别 |  | VARCHAR | 64 |  |
| 117 | DONOR_SEX_CODE | 献血人性别代码 | 50601:未知的性别,50602:男性, 50603:女性,50604:未说明的性别 | VARCHAR | 64 |  |
| 118 | DONOR_SEX_NO | 献血人性别编码 |  | VARCHAR | 64 |  |
| 119 | DONOR_SEX_NAME | 献血人性别名称 |  | VARCHAR | 128 |  |
| 120 | DONOR_AGE | 献血人年龄 |  | SMALLINT | 2 |  |
| 121 | DONATE_COUNT | 献血次数 |  | SMALLINT | 2 |  |
| 122 | IN_PRICE | 入库价 |  | NUMERIC | 9 |  |
| 123 | OUT_PRICE | 出库价 |  | NUMERIC | 9 |  |
| 124 | BLOOD_BAG_NO | 血袋编码 |  | VARCHAR | 64 |  |
| 125 | INVOICE_BATCH_NO | 发票批号 |  | VARCHAR | 64 |  |
| 126 | BLOOD_BAG_ID | 血站血袋编号 |  | VARCHAR | 64 |  |
| 127 | BLOOD_STATION_OUT_ID | 血站血袋出库单号 |  | VARCHAR | 64 |  |
| 128 | BLOOD_STATION_OUT_NO | 血站血袋出库单号 |  | VARCHAR | 64 |  |
| 129 | RHE_TYPE_RESULT | 血袋的RHE结果 |  | VARCHAR | 64 |  |
| 130 | RHC_TYPE_RESULT | 血袋的RHC结果 |  | VARCHAR | 64 |  |
| 131 | BAG_NOT_CLEAR_FLAG | 血袋编号删除标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 132 | OPERATOR_BY | 操作人 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 133 | OPERATOR_BY_NO | 操作人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 134 | OPERATOR_BY_NAME | 操作人名称 |  | VARCHAR | 128 |  |
| 135 | OPERATE_AT | 操作时间 |  | TIMESTAMP | 8 |  |
| 136 | OPERATE_PC_DESC | 操作电脑信息 |  | VARCHAR | 128 |  |
| 137 | LIS_IN_NO | lis内部入库单号 按单次保存存储，如果是批量导入模式入库，则导入一次多带血为同一个 lisinno |  | VARCHAR | 64 |  |
| 138 | PREPARE_AT | 制备时间 |  | TIMESTAMP | 8 |  |
| 139 | TAKE_USER_BY | 病区取血人，血库迁移功能接口使用 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 140 | TAKE_USER_BY_NO | 病区取血人，血库迁移功能接口使用 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 141 | TAKE_USER_BY_NAME | 病区取血人工姓名 |  | VARCHAR | 128 |  |
| 142 | TAKE_AT | 病区取血时间 |  | TIMESTAMP | 8 |  |
| 143 | LABEL_PRINT_FLAG | 标签打印标记 献血源复核时使用 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 144 | LABEL_PRINT_AT | 标签打印时间 |  | TIMESTAMP | 8 |  |
| 145 | LABEL_PRINT_BY | 标签打印人 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 146 | LABEL_PRINT_BY_NO | 标签打印人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 147 | LABEL_PRINT_BY_NAME | 标签打印人姓名 |  | VARCHAR | 128 |  |
| 148 | SOURCE_VERIFY_FLAG | 献血源审核标记 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 149 | SOURCE_VERIFY_AT | 献血源审核时间 |  | TIMESTAMP | 8 |  |
| 150 | SOURCE_VERIFY_DOC_BY | 献血源审核人 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 151 | SOURCE_VERIFY_DOC_BY_NAME | 献血源审核人姓名 |  | VARCHAR | 128 |  |
| 152 | SOURCE_ABO_TYPE_CODE | 献血源审核ABO正定型 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 153 | SOURCE_ABO_TYPE_NO | 献血源审核ABO正定型 |  | VARCHAR | 64 |  |
| 154 | SOURCE_RHD_TYPE_CODE | 献血源审核RHD血型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 155 | SOURCE_RHD_TYPE_NO | 献血源审核RHD血型 |  | VARCHAR | 64 |  |
| 156 | SOURCE_OPPO_ABO_CODE | 献血源审核ABO反定型 | 57605:A型,57606:B型,57607:O型,57608:AB型,57609:不详,399467538:未查 | VARCHAR | 64 |  |
| 157 | SOURCE_OPPO_ABO_NO | 献血源审核ABO反定型 |  | VARCHAR | 64 |  |
| 158 | SOURCE_RHE_TYPE_CODE | 献血源RH(E) | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 159 | SOURCE_RHE_TYPE_NO | 献血源RH(E) |  | VARCHAR | 64 |  |
| 160 | SOURCE_RHLE_TYPE_CODE | 献血源RH(e) | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 161 | SOURCE_RHLE_TYPE_NO | 献血源RH(e) |  | VARCHAR | 64 |  |
| 162 | SOURCE_RHC_TYPE_CODE | 献血源RH(C) | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 163 | SOURCE_RHC_TYPE_NO | 献血源RH(C) |  | VARCHAR | 64 |  |
| 164 | SOURCE_RHLC_TYPE_CODE | 献血源RH(c) | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 165 | SOURCE_RHLC_TYPE_NO | 献血源RH(c) |  | VARCHAR | 64 |  |
| 166 | RHLE_TYPE_CODE | RH(e) | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 167 | RHLE_TYPE_NO | RH(e) |  | VARCHAR | 64 |  |
| 168 | RHLC_TYPE_CODE | RH(c) | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 169 | RHLC_TYPE_NO | RH(c) |  | VARCHAR | 64 |  |
| 170 | RH_PHENO_TYPE_CODE | RH表型 | 64243:阴性,136233:阳性,136234:不详,136235:未查 | VARCHAR | 64 |  |
| 171 | RH_PHENO_TYPE_NO | RH表型 |  | VARCHAR | 64 |  |
| 172 | BLD_DEPT_PROCESS_BY | 输血科处理人 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 173 | BLD_DEPT_PROCESS_BY_NO | 输血科处理人编码 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 174 | BLD_DEPT_PROCESS_BY_NAME | 输血科处理人姓名 |  | VARCHAR | 128 |  |
| 175 | BLD_DEPT_PROCESS_AT | 输血科处理时间 |  | TIMESTAMP | 8 |  |
| 176 | SERUM_ANTI_BODY_CODE | 不规则抗筛 |  | VARCHAR | 64 |  |
| 177 | SERUM_ANTI_BODY_NO | 不规则抗筛编码 |  | VARCHAR | 64 |  |
| 178 | SERUM_ANTI_BODY_NAME | 不规则抗筛名称 |  | VARCHAR | 128 |  |
| 179 | HOSPITAL_AREA_CODE | 院区代码 |  | VARCHAR | 64 |  |
| 180 | HOSPITAL_AREA_NO | 院区编码 |  | VARCHAR | 64 |  |
| 181 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 182 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 183 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 184 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 185 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_TRANSFUSION_AR（输血不良反应）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_ADVERSE_REACTION_ID | 输血不良反应标识 | 院内输血不良反应报告唯一序号 | VARCHAR | 64 | ✓ |
| 2 | BLD_TRANFUSION_ID | 输血报告标识 | 院内输血报告唯一序号,关联BLD_TRANSFUSION | VARCHAR | 64 |  |
| 3 | BLD_TRANFUSION_NO | 输血报告序号 |  | VARCHAR | 64 |  |
| 4 | ENCOUNTER_ID | 就诊标识 | 全院就诊唯一编号 | VARCHAR | 64 |  |
| 5 | ENCOUNTER_TYPE_CODE | 就诊类型代码 | 138138:门诊,138139:急诊,138140:体检,145235:住院,145236:家床,138141:其他 | VARCHAR | 64 |  |
| 6 | ENCOUNTER_TYPE_NO | 就诊类型编码-冗 |  | VARCHAR | 64 |  |
| 7 | ENCOUNTER_TYPE_NAME | 就诊类型名称-冗 |  | VARCHAR | 128 |  |
| 8 | ENC_REG_SEQ_NO | 就诊登记流水号 |  | VARCHAR | 64 |  |
| 9 | PERSON_ID | 患者ID | 全院患者唯一标识，关联患者信息表 | VARCHAR | 64 |  |
| 10 | MRN | 门诊/住院病历号 |  | VARCHAR | 64 |  |
| 11 | OUTP_MED_RECORD_NO | 门诊病历号（住院患者可以为空） |  | VARCHAR | 64 |  |
| 12 | INP_MED_RECORD_NO | 住院病历号（门诊患者可以为空） |  | VARCHAR | 64 |  |
| 13 | SOURCE_RECORD_SEQ_NO | 源记录序号 |  | VARCHAR | 64 |  |
| 14 | BLD_DONATION_NO | 献血码 |  | VARCHAR | 32 |  |
| 15 | BLD_COMPONENT_NO | 成分码编码 |  | VARCHAR | 64 |  |
| 16 | BLD_COMPONENT_NAME | 成分码名称 |  | VARCHAR | 128 |  |
| 17 | BLD_TRANFUSION_START_AT | 输血开始时间 |  | TIMESTAMP | 8 |  |
| 18 | BLD_TRANFUSION_END_AT | 输血结束时间 |  | TIMESTAMP | 8 |  |
| 19 | BLD_ADVERSE_REACTION_AT | 输血反应时间 |  | TIMESTAMP | 8 |  |
| 20 | BLD_ADVERSE_REACTION_TYPE_CODE | 输血反应类型代码 |  | VARCHAR | 64 |  |
| 21 | BLD_ADVERSE_REACTION_TYPE_NO | 输血反应类型编码-冗 |  | VARCHAR | 64 |  |
| 22 | BLD_ADVERSE_REACTION_TYPE_NAME | 输血反应类型名称-冗 |  | VARCHAR | 128 |  |
| 23 | BLD_ADVERSE_REACTION_DESC | 输血反应描述 |  | VARCHAR | 1024 |  |
| 24 | BLD_ADVERSE_REACTION_BY | 不良反应人代码 | 患者标识PERSON_ID | VARCHAR | 64 |  |
| 25 | BLD_ADVERSE_REACTION_BY_NO | 不良反应人编码-冗 | 患者标识PERSON_ID | VARCHAR | 64 |  |
| 26 | BLD_ADVERSE_REACTION_BY_NAME | 不良反应人名称-冗 |  | VARCHAR | 128 |  |
| 27 | BLD_TRAN_VOL | 输血量 |  | NUMERIC | 10 |  |
| 28 | BLD_TRAN_VOL_UNIT | 输血量单位 |  | VARCHAR | 10 |  |
| 29 | CREATED_BY | 创建人员标识 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 30 | CREATED_BY_NO | 创建人员编码-冗 | 关联DICT_EMPLOYEE字典-员工代码 | VARCHAR | 64 |  |
| 31 | CREATED_BY_NAME | 创建人员名称-冗 |  | VARCHAR | 128 |  |
| 32 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 33 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 34 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 35 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 36 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |

### BLD_DICT_TYPE（血类型字典表）

| 序号 | 字段编码 | 字段名称 | 字段说明 | 数据类型 | 长度 | 主键 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | BLD_BREED_ID | 血类型号标识 | 血类型号唯一编码 | VARCHAR | 64 | ✓ |
| 2 | BLD_BREED_NO | 血类型编码 |  | VARCHAR | 64 |  |
| 3 | BLD_BREED_CODE | 血类型代码 |  | VARCHAR | 64 |  |
| 4 | BLD_BREED_NAME | 血类型名称 |  | VARCHAR | 128 |  |
| 5 | UNIT | 单位 |  | VARCHAR | 32 |  |
| 6 | UNIT_PRICE | 单位售价 |  | NUMERIC | 9 |  |
| 7 | PINYIN | 拼音码 |  | VARCHAR | 64 |  |
| 8 | WUBI | 五笔码 |  | VARCHAR | 64 |  |
| 9 | BLD_BREED_ABBR | 血型简称 |  | VARCHAR | 128 |  |
| 10 | MAIN_TYPE_CODE | 血大类型代码 |  | VARCHAR | 64 |  |
| 11 | DETAIL_TYPE_CODE | 血小类型代码 |  | VARCHAR | 64 |  |
| 12 | EXTERNAL_CODE | 外部码 |  | VARCHAR | 64 |  |
| 13 | LIS_ORDER_CODE | 申请单项目 |  | VARCHAR | 64 |  |
| 14 | DEFAULT_AMOUNT | 默认规格 |  | NUMERIC | 9 |  |
| 15 | DEFAULT_CROSS_MATCH_CODE | 交叉默认值 |  | VARCHAR | 64 |  |
| 16 | CROSS_MATCH_FLAG | 交叉配血标记 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 17 | KEEP_TIME_UNIT | 有效期单位 | 只有年和天 两种 | VARCHAR | 8 |  |
| 18 | KEEP_TIME | 有效期 |  | SMALLINT | 2 |  |
| 19 | ALERT_DAY_QTY | 预警天数 |  | SMALLINT | 2 |  |
| 20 | BLEACH_FLAG | 滤白 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 21 | RADIATE_FLAG | 辐射 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 22 | INACTIVATE_FLAG | 灭活 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 23 | PREPARE_BLD_FLAG | 备血标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 24 | CHECK_BLD_NEED_FLAG | 血型复查标志 | 98175:是,98176:否 | VARCHAR | 8 |  |
| 25 | RH_PRICE | rh阴性单价 |  | NUMERIC | 9 |  |
| 26 | RH_POS_PRICE | Rh阳性价 |  | NUMERIC | 9 |  |
| 27 | RH_NEG_PRICE | Rh阴性价 |  | NUMERIC | 9 |  |
| 28 | RH_POS_OUT_PRICE | Rh阳性出库价 |  | NUMERIC | 9 |  |
| 29 | RH_NEG_OUT_PRICE | Rh阴性出库价 |  | NUMERIC | 9 |  |
| 30 | BLD_STATION_TYPE_ID | 血站血类型ID（和外部码对应） |  | VARCHAR | 64 |  |
| 31 | CURRENT_STATUS | 当前记录状态 |  | VARCHAR | 32 |  |
| 32 | HOSPITAL_SOID | 医院SOID | 填写业务数据所属院区或医疗机构,能区分院区填院区，不能区分填医疗机构ID。 | VARCHAR | 64 | ✓ |
| 33 | SYS_SOID | 系统SOID |  | VARCHAR | 64 | ✓ |
| 34 | IS_DEL | 逻辑删除 |  | SMALLINT | 2 |  |
| 35 | CREATED_AT | 创建日期时间 |  | TIMESTAMP | 8 |  |
| 36 | MODIFIED_AT | 最后修改日期时间 |  | TIMESTAMP | 8 |  |