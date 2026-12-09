# D-WedoLIS 数据结构字典（规范化）

> Source: C:\Users\shiyi\.codex\skills\5-sql-mapping\output\lis_mapping\source_wedolis.docx

**共 8 张源类表**

### PLab.COrder（医嘱表）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | Barcode | 对应样本的条形码 | %String | property | • property Barcode As %String |
| 2 | Container | 采样实际使用的容器 (在确认医嘱扫描条码时自动填入该字段的值) | PTangible.CContainer | property | • property Container As PTangible.CContainer |
| 3 | Diagnosis | 申请单上的诊断信息 | %String | property | • property Diagnosis As %String |
| 4 | DtBarcode | 匹配条码的时间 | %TimeStamp | property | • property DtBarcode As %TimeStamp |
| 5 | DtCreated | 该记录创建的日期和时间 | %TimeStamp | property | • property DtCreated As %TimeStamp  [InitialExpression = $zdt($h,3);] |
| 6 | DtDone | 申请处理完日期和时间 | %TimeStamp | property | • property DtDone As %TimeStamp |
| 7 | DtSample | 采样时间 | %TimeStamp | property | • property DtSample As %TimeStamp |
| 8 | DtSendSample | 打印送样单时间标记, 保存数据为$Piece($H,",",2) | %Integer | property | • property DtSendSample As %Integer |
| 9 | ExtID | 申请单来源的外部ID, 比如医嘱号 | %String | property | • property ExtID As %String |
| 10 | ExtIDDept | 对应的外部部门(申请部门或者病区)ID (应该是HMIS中的) | %String | property | • property ExtIDDept As %String |
| 11 | ExtIDDoc | 对应的外部医生ID (应该是HMIS中的) | %String | property | • property ExtIDDoc As %String |
| 12 | ExtIDPat | 对应的外部病人ID (应该是HMIS中的) | %String | property | • property ExtIDPat As %String |
| 13 | IsCharged | 是否已计过费用 | %Boolean | property | • property IsCharged As %Boolean  [InitialExpression = 0;] |
| 14 | MRN | 病案号 | %String | property | • property MRN As %String |
| 15 | MergeIDs | 合并医嘱后保存的被合并的Order的ID | %String | property | • property MergeIDs As %String |
| 16 | OrdLabs | 申请的项目对应的医嘱对象列表 | PClinic.COrdLab | list property | • list property OrdLabs As PClinic.COrdLab |
| 17 | OrderDate | 申请日期，主要以该日期来查询申请单 | %Date | property | • property OrderDate As %Date (FORMAT = 3)  [InitialExpression = +$H; Required;] |
| 18 | OrderDept | 申请部门名称 | %String | property | • property OrderDept As %String |
| 19 | OrderDoc | 申请医生姓名 | %String | property | • property OrderDoc As %String |
| 20 | OrderSystem | OrderSN 内部用, 就是ObjID 申请单来源，医生开单为"OE"，检验科内部录单为"LIS"，从HIS中同步医嘱为"HIS" ,从门诊中同步医嘱为"MZ", 从体检同步医嘱为"TJ" | %String | property | • property OrderSystem As %String  [InitialExpression = "LIS";] |
| 21 | OrderTime | 申请时间 | %Time | property | • property OrderTime As %Time (FORMAT = 2)  [InitialExpression = $P($H,",",2);] |
| 22 | Priority | 优先级 | %SmallInt | property | • property Priority As %SmallInt (DISPLAYLIST = ,常规,加急,VALUELIST = ,1,2)  [InitialExpression = 1;] |
| 23 | ProcessLab | 处理该申请的部门(检验科, 或专业实验室) | PHospital.CLaboratory | property | • property ProcessLab As PHospital.CLaboratory |
| 24 | PtAge | 病人年龄(一般按整数处理, 在单位为"岁-个月"时, 格式为xx-xx) | %String | property | • property PtAge As %String |
| 25 | PtAgeUnit | 病人年龄单位 | %SmallInt | property | • property PtAgeUnit As %SmallInt (DISPLAYLIST = ,岁,个月,岁-个月,月,周,天,VALUELIST = ,1,2,3,4,5,6) |
| 26 | PtGender | 病人性别 | %SmallInt | property | • property PtGender As %SmallInt (DISPLAYLIST = ,,男,女,VALUELIST = ,0,1,2) |
| 27 | PtName | 病人姓名 应肿瘤医院要求，病人姓名可以为空 Tan,Yingming 20081224 | %String | property | • property PtName As %String |
| 28 | SampleNote | 如果采集失败, 保存原因 | %String | property | • property SampleNote As %String (MAXLEN = 256) |
| 29 | Specimen | 样本类型 (送检物) | %String | property | • property Specimen As %String |
| 30 | Status | = ,10,20,25,30,35,40,50,0,-1)  [InitialExpression = 10;] 申请单状态 VALUELIST = "10, 20, 25, 30, 35, 40, 50, 0 ,-1" | %SmallInt | property | • property Status As %SmallInt (DISPLAYLIST = ,新建,已匹配,采集失败,已采集,核收失败,已核收,已报告,停止,已删除,VALUELIST |
| 31 | StoragePos | 标本管理新加字段样本存储位置 | %String | property | • property StoragePos As %String |
| 32 | StorageStatus | 标本管理新加字段样本存储状态。 | %SmallInt | property | • property StorageStatus As %SmallInt (DISPLAYLIST = ,未存储,已存储,已过期,VALUELIST = ,1,2,3)  [InitialExpression = 1;] |
| 33 | TestsNote | 附加注释 | %String | property | • property TestsNote As %String (MAXLEN = 1024) |
| 34 | TestsOrdered | 申请的项目 (对应送检项目) | %String | property | • property TestsOrdered As %String (MAXLEN = 1024) |
| 35 | WardRoom | 住院患者的病房 | %String | property | • property WardRoom As %String |

### PLab.COrderAcpt（检验科核收后的医嘱）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | AcptDate | 接受申请的日期, 可以是核收日期, 或实验室内部录单日期, 主要以该日期来查询 | %Date | property | • property AcptDate As %Date (FORMAT = 3)  [InitialExpression = +$H; Required;] |
| 2 | AcptTime | 接受申请的时间 | %Time | property | • property AcptTime As %Time (FORMAT = 2)  [InitialExpression = $P($H,",",2);] |
| 3 | Barcode | 对应样本的条形码 | %String | property | • property Barcode As %String |
| 4 | DtCreated | 记录创建日期和时间 | %TimeStamp | property | • property DtCreated As %TimeStamp  [InitialExpression = $zdt($h,3);] |
| 5 | DtCreatedDate | 记录生成的日期 | %Date | property | • property DtCreatedDate As %Date (FORMAT = 3)  [InitialExpression = +$H;] |
| 6 | DtValidate | 审核时间(报告时间) | %TimeStamp | property | • property DtValidate As %TimeStamp |
| 7 | ExtIDDept | 对应的外部部门(申请部门或者病区)ID (应该是HMIS中的) | %String | property | • property ExtIDDept As %String |
| 8 | ExtIDPat | 对应的外部病人ID (应该在HMIS中) | %String | property | • property ExtIDPat As %String |
| 9 | IsPartOf | 是不是一个Order需要在多台仪器上做, 1:主样本, 2:从样本 | %SmallInt | property | • property IsPartOf As %SmallInt (VALUELIST = ,0,1,2)  [InitialExpression = 0;] |
| 10 | NumOfPos | 阳性项目数 | %Integer | property | • property NumOfPos As %Integer  [InitialExpression = 0;] |
| 11 | NumOfTests | 应测项目数(根据开单中的OrdLab来定)，实测项目数从IsValid的ReportItems统计而来 • relationship ReportItems As PLab.CReport  [Inverse = TheOrderAcpt; Cardinality = many;] 报告项 • relationship RptImages As PLab.CRptImage  [Inverse = TheOrderAcpt; Cardinality = many;] | %Integer | property | • property NumOfTests As %Integer  [InitialExpression = 0;] |
| 12 | RptReader | 阅读报告的医生 | %String | property | • property RptReader As %String |
| 13 | Status | 状态 10, 15, 20, 30, 40. | %SmallInt | property | • property Status As %SmallInt (DISPLAYLIST = ,新建,核收失败,已核收,已审核,已打印,VALUELIST = ,10,15,20,30,40)  [InitialExpression = 10;] |
| 14 | TechAccept | 该样本的核收者 | %String | property | • property TechAccept As %String |
| 15 | TechTest | 报告上的检验师 | %String | property | • property TechTest As %String |
| 16 | TechValid | 报告的审核者 | %String | property | • property TechValid As %String |
| 17 | TestSN | 上机测试序号 | %String | property | • property TestSN As %String |
| 18 | TestsNote | 附加注释 | %String | property | • property TestsNote As %String (MAXLEN = 1024) |
| 19 | TestsOrdered | 样本的项目 (对应送检项目) | %String | property | • property TestsOrdered As %String (MAXLEN = 1024) |
| 20 | TheDevice | 分配做的仪器 | PTangible.CLabDevice | property | • property TheDevice As PTangible.CLabDevice |
| 21 | TheOrder | 对应的申请单，不为空 | PLab.COrder | property | • property TheOrder As PLab.COrder  [Required;] |

### PLab.CReport（报告项）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | CommFlag | 双向通讯标记，即为了支持双向，改成核收后即生成ReportItem | %SmallInt | property | • property CommFlag As %SmallInt |
| 2 | DtCreated | 该记录创建日期和时间 | %TimeStamp | property | • property DtCreated As %TimeStamp  [InitialExpression = $zdt($h,3);] |
| 3 | IsValid | 结果是否有效，无效为手工删除的结果 | %Boolean | property | • property IsValid As %Boolean  [InitialExpression = 1;] |
| 4 | KeepResult | 如果这里保存有值，这个值是原始测量值，那么TestResult是修改值 | %String | property | • property KeepResult As %String |
| 5 | LastResult | 该病人的前回值 | %String | property | • property LastResult As %String |
| 6 | RefRange | 参考值范围 | %String | property | • property RefRange As %String (MAXLEN = 200) |
| 7 | ReportDate | 报告日期，即接收到检验结果的日期，主要以该日期来查询, 也可用于Backup通过日期的index得到需要备份的数据 | %Date | property | • property ReportDate As %Date (FORMAT = 3)  [InitialExpression = +$H;] |
| 8 | ReportTime | 报告时间 | %Time | property | • property ReportTime As %Time (FORMAT = 2) |
| 9 | TestItem | 做的检验项目(包含有仪器) | PTangible.CLabDeviceTest | property | • property TestItem As PTangible.CLabDeviceTest |
| 10 | TestName | 用于项目名称显示，即这里存值的话，为多值处理时copy的名字，以此来显示测试名 | %String | property | • property TestName As %String |
| 11 | TestResult | 检验结果 | %String | property | • property TestResult As %String (MAXLEN = 950) |
| 12 | TestResultFlag | 检验结果的标记值为：L或H，代表高低。 • relationship TheOrderAcpt As PLab.COrderAcpt  [Inverse = ReportItems; Cardinality = one;] 对应的接收申请 | %String | property | • property TestResultFlag As %String |
| 13 | ValueUnit | 结果单位 基础设置：仪器、仪器项目相关类 表：PTangible.CLabDevice 表：PTangible.CLabDeviceTest | %String | property | • property ValueUnit As %String |

### PTangible.CLabDevice（仪器类）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | AssetType |  | %String | property | • property AssetType As %String  [InitialExpression = "检验仪器";] |
| 2 | ChargeMode | 是否通过HIS计费 | %Boolean | property | • property ChargeMode As %Boolean  [InitialExpression = 0;] |
| 3 | Code | 仪器编号 | %String | property | • property Code As %String |
| 4 | CommType | 通讯模式 | %String | property | • property CommType As %String (MAXLEN = 250) |
| 5 | DeviceType | 仪器类型(生化仪等) | PTangible.CEquipType | property | • property DeviceType As PTangible.CEquipType |
| 6 | DtTouchBase | 仪器接口程序与服务器上次联系的时间 | %TimeStamp | property | • property DtTouchBase As %TimeStamp |
| 7 | FlagsMid | 该仪器项目中各种中间结果标记，逗号分隔 | %String | property | • property FlagsMid As %String |
| 8 | FlagsNeg | 该仪器项目中各种正常结果标记，逗号分隔 | %String | property | • property FlagsNeg As %String |
| 9 | FlagsPos | 该仪器项目中各种异常结果标记，逗号分隔 | %String | property | • property FlagsPos As %String |
| 10 | HomePage | = ,DeviceTab,DeviceTab2,MicroTab,PathTab)  [InitialExpression = "DeviceTab";] 仪器主页 | %String | property | • property HomePage As %String (DISPLAYLIST = ,仪器主页,双向仪器主页,微生物主页,病理主页,VALUELIST |
| 11 | ImgFile | 仪器图片 | %String | property | • property ImgFile As %String (MAXLEN = 250) |
| 12 | IsActive | 是否有效 | %Boolean | property | • property IsActive As %Boolean  [InitialExpression = 1;] |
| 13 | IsTouchBase | 是否需要接口程序与服务器联系 | %Boolean | property | • property IsTouchBase As %Boolean |
| 14 | MatchType | 结果与样本匹配方式 | %String | property | • property MatchType As %String (MAXLEN = 250) |
| 15 | Name | 仪器名称 | %String | property | • property Name As %String |
| 16 | PrintMode | 打印模式 | %String | property | • property PrintMode As %String (DISPLAYLIST = ,单张批打模式,多张单打模式,VALUELIST = ,single,batch)  [InitialExpression = "batch";] |
| 17 | ReportFile | 对应的报告格式文件 | %String | property | • property ReportFile As %String (MAXLEN = 250) |
| 18 | ResultPage | 上传结果页 | %String | property | • property ResultPage As %String (MAXLEN = 250) |
| 19 | ResultView | 检验报告中结果显示页 • relationship Tests As PTangible.CLabDeviceTest  [Inverse = TheDevice; Cardinality = many;] 仪器所能做的检验项目 • relationship TheLab As PHospital.CLaboratory  [Inverse = LabDevices; Cardinality = one;] 仪器所属的实验室, 如: 常规,生化,免疫,细菌,放免,输血 | %String | property | • property ResultView As %String (MAXLEN = 250) |

### PTangible.CLabDeviceTest（仪器项目类）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | DecNum | 小数点位数个数为空时或负数时，不进行处理。为零时，取整。为1，2，，，时，依次取几位小数。 | %String | property | • property DecNum As %String |
| 2 | DisplayCode | 用于显示的编码 | %String | property | • property DisplayCode As %String |
| 3 | ExtCode | 对应于HIS或外系统的子项目编码 | %String | property | • property ExtCode As %String |
| 4 | Formula | 项目的计算公式,存储格式形如：[A] * [B] | %String | property | • property Formula As %String |
| 5 | IsActive | 是否有效 | %Boolean | property | • property IsActive As %Boolean  [InitialExpression = 1;] |
| 6 | IsQC | 是否需要质控 | %Boolean | property | • property IsQC As %Boolean  [InitialExpression = 0;] |
| 7 | LabTestCode | 对应到LIS系统中对于检验项目的统一编码 | %String | property | • property LabTestCode As %String |
| 8 | LoincCode | 对应到LOINC编码 | %String | property | • property LoincCode As %String |
| 9 | OrderPrt | 打印的项目需要按照指定的顺序打印出来 | %Integer | property | • property OrderPrt As %Integer |
| 10 | PinYin | 拼音码 | %String | property | • property PinYin As %String |
| 11 | RefRange | 参考值 | %String | property | • property RefRange As %String (MAXLEN = 300) |
| 12 | RefType | 参考值类型 | %SmallInt | property | • property RefType As %SmallInt (DISPLAYLIST = ,正常值,阳性值,说明,阴性值,VALUELIST = ,1,2,3,4)  [InitialExpression = 1;] |
| 13 | RptType | 报告项类型 | %String | property | • property RptType As %String (DISPLAYLIST = ,普通报告项,微生物鉴定项,微生物药敏项,检验信息,检验建议,血片,骨髓,底部注释,VALUELIST = ,CReport,CRptMB,CRptMBItem,CRptInfo,CRptTxt,XuePian,GuSui,FootText)  [InitialExpression = "CReport";] |
| 14 | StatusQC | 当天质控状态 | %String | property | • property StatusQC As %String (VALUELIST = ,正常,警告,失控) |
| 15 | StatusReagent | 当天试剂状态 | %String | property | • property StatusReagent As %String (VALUELIST = ,有,少,无) |
| 16 | TestChannel | 测试通道号, 或测试代码, 发往仪器串口 | %String | property | • property TestChannel As %String |
| 17 | TestCode | 测试代码 | %String | property | • property TestCode As %String |
| 18 | TestName | 用于UI显示的名称 | %String | property | • property TestName As %String |
| 19 | TestUnit | 测试单位 • relationship TheDevice As PTangible.CLabDevice  [Inverse = Tests; Cardinality = one;] 当前项目所在的设备 | %String | property | • property TestUnit As %String |
| 20 | VPrice | 仪器项目的单个费用 | %String | property | • property VPrice As %String |
| 21 | ValueList | 取值列表，首字符分隔。格式为：首字符分隔，然后第一个取值为默认值 | %String | property | • property ValueList As %String (MAXLEN = 500) |
| 22 | ValueType | 测试项目的类型 医嘱相关类 | %SmallInt | property | • property ValueType As %SmallInt (DISPLAYLIST = ,数值型,计算型,阴阳型,VALUELIST = ,0,1,2)  [InitialExpression = 0;] |

### PClinic.AOrderable

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | Abbr | 项目代码(简称) | %String | property | • property Abbr As %String |
| 2 | ChargeID | 对应的收费项目ID, 一般是各地的医保收费编码 | %String | property | • property ChargeID As %String |
| 3 | ExtID | 考虑与外部系统连接, 该医嘱的外部编码 | %String | property | • property ExtID As %String |
| 4 | IsActive | 表示该可开单项是否有效 | %Boolean | property | • property IsActive As %Boolean  [InitialExpression = 1;] |
| 5 | IsOrderable | 是否可单独开单 | %Boolean | property | • property IsOrderable As %Boolean  [InitialExpression = 1;] |
| 6 | Name | 项目中文名 | %String | property | • property Name As %String (MAXLEN = 250) |
| 7 | OrdCost | 医嘱的成本 | %String | property | • property OrdCost As %String |
| 8 | OrdPrice | 医嘱的收费 | %String | property | • property OrdPrice As %String |
| 9 | OrdType | 医嘱类型, 比如Lab/Med, 等等 | %String | property | • property OrdType As %String |
| 10 | PinYin | 拼音助记码 | %String | property | • property PinYin As %String |

### PClinic.ClabTest

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | Abbr | 项目代码(简称) | %String | property | • property Abbr As %String |
| 2 | Children | OVERRIDE this to be the right type, e.g. MyContentNode | PClinic.CLabTest | list property | • list property Children As PClinic.CLabTest |
| 3 | Code | 项目编码(内部), 唯一 | %String | property | • property Code As %String |
| 4 | LOINC | 项目LOINC编码 | %String | property | • property LOINC As %String |
| 5 | Name | 项目中文名 | %String | property | • property Name As %String (MAXLEN = 250) |
| 6 | NameEN | 项目英文名 | %String | property | • property NameEN As %String (MAXLEN = 512) |
| 7 | Parent | OVERRIDE this to be the right type, e.g. MyContentNode | PClinic.CLabTest | property | • property Parent As PClinic.CLabTest |
| 8 | Specimen | 适用样本 | %String | property | • property Specimen As %String |
| 9 | TestMethod | 使用的测试方法 | %String | property | • property TestMethod As %String |

### PClinic.CordLab

| 序号 | 字段名称 | 中文名称 | 数据类型 | 属性类型 | 原始定义 |
| --- | --- | --- | --- | --- | --- |
| 1 | Children | OVERRIDE this to be the right type, e.g. MyContentNode | PClinic.COrdLab | list property | • list property Children As PClinic.COrdLab |
| 2 | Containers | 采样容器 | PTangible.CContainer | list property | • list property Containers As PTangible.CContainer |
| 3 | DeptType | 所属部门类型这个属性决定了医嘱在哪个部门显示比如住院部只能显示住院部，体检中心只能显示体检中心的项目 zlsh,zhaong yuan,shan dong | %SmallInt | property | • property DeptType As %SmallInt (DISPLAYLIST = ,所有,体检中心,门诊,住院,VALUELIST = ,10,20,30,40) |
| 4 | ExeLabs | 可以执行该检验项目的实验室 | PHospital.CLaboratory | list property | • list property ExeLabs As PHospital.CLaboratory |
| 5 | IsOneSample | 是否这一条医嘱就要单独采一个样本 | %Boolean | property | • property IsOneSample As %Boolean |
| 6 | IsOutSrc |  | %Boolean | property | • property IsOutSrc As %Boolean  [InitialExpression = 0;] |
| 7 | Notes | 注释，可以放临床意义 | %String | property | • property Notes As %String (MAXLEN = 4096) |
| 8 | OrdType | 医嘱类型, 比如Lab/Med, 等等 | %String | property | • property OrdType As %String  [InitialExpression = "Lab";] |
| 9 | Parent | OVERRIDE this to be the right type, e.g. MyContentNode | PClinic.COrdLab | property | • property Parent As PClinic.COrdLab |
| 10 | RuleReport | 发报告日期的规则 | %String | property | • property RuleReport As %String |
| 11 | Specimen | 样本类型 (送检物) 原为String,应该为对象. yll@20071010 | PClinic.CSpecimenType | property | • property Specimen As PClinic.CSpecimenType |
| 12 | StatTo | 如果加急，该医嘱自动变为另一医嘱 | PClinic.COrdLab | property | • property StatTo As PClinic.COrdLab |
| 13 | TestType | 检验类型 | PClinic.CLabTestType | property | • property TestType As PClinic.CLabTestType |
| 14 | TheLabTest | 该医嘱对应的检验项目 | %String | property | • property TheLabTest As %String |
| 15 | TheMergeFlag | 合并标记 merged 305合并功能 | PClinic.CMergeFlag | property | • property TheMergeFlag As PClinic.CMergeFlag |
