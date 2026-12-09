# 输血信息管理系统数据库结构设计文档（OCR）

> OCR source: C:\Users\shiyi\Desktop\天津一中心\输血信息管理系统数据库结构设计文档(1).pdf

**共 60 张表**

### Address（地址）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | address | 地址 | varchar2 255 | 1 |  |  |  |
| 3 | zip | 邮编 | varchar2 255 | 1 |  |  |  |

### ApplyBloodRecord（输血申请）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | patientHospitalStatus | 患者就诊记录 | number 19 0 | 1 | FKAB28D2BDF9973FD9 |  |  |
| 3 | applyNo | 申请号 | varchar2 255 | 1 |  |  |  |
| 4 | applyDatetime | 申请时间 | datetime 23 3 | 1 |  |  |  |
| 5 | applyDepartment | 申请科室 | number 19 0 | 1 | FKAB28D2BD397A25BD |  |  |
| 9 | applyDoctor | 申请医师 | number 19 0 | 1 | FKAB28D2BD21198CA6 |  |  |
| 7 | clinicalDiagnose | 临床诊断 | number 19 0 | 1 | FKAB28D2BD2D4D3B7A |  |  |
| 8 | applyBloodGroup | 申请ABO | number 19 0 | 1 | FKAB28D2BD2A54195 |  |  |
| 9 | importantRank | 紧急程度 | number 19 0 | 1 | FKAB28D2BD81776630 |  |  |
| 10 | usingDatetime | 用血时间 | datetime 23 3 | 1 |  |  |  |
| 11 | collectSpecimenEmployee | 标本采集员 | number 19 | 1 | FKAB28D2BD1FA57179 |  |  |
| 12 | acceptSpecimenDatetime | 接受标本时间 | datetime 23 3 | 1 |  |  |  |
| 13 | applyAmount | 申请血量 | number 19 2 | 1 |  |  |  |
| 14 | approveDoctor | 主治医师 | number 19 0 | 1 | FKAB28D2BDD8FB6945 |  |  |
| 15 | approveDatetime | 审核时间 | datetime 23 3 | 1 |  |  |  |
| 16 | operator | 操作员 | number 19 0 | 1 | FKAB28D2BD48F4C2DC |  |  |
| 17 | operatorDatetime | 操作时间 | datetime 23 3 |  |  |  |  |
| 18 | bedNo | 床号 | varchar2 255 | 1 |  |  |  |
| 19 | applyBloodType | 申请血液分类 | number 19 0 | 1 | FKAB28D2BDF037063D |  |  |
| 20 | applyRh | Rh(D) | number 19 0 | 1 | FKAB28D2BD41DD4106 |  |  |
| 21 | unit | 单位 | number 19 0 | 1 | FKAB28D2BD52B2BC73 |  |  |
| 22 | useStatus | 使用状态 | number 19 0 | 1 | FKAB28D2BD8835E71B |  |  |
| 23 | fromHospital | 来源 | number 19 0 | 1 | FKAB28D2BD832DECB7 |  |  |
| 24 | bloodDonorNo | 献血证号 | varchar2 255 | 1 |  |  |  |
| 25 | bloodHistory | 输血史 | varchar2 255 | 1 |  |  |  |
| 26 | isSelfDonor | 是否自采血 | tinyint 3 0 | 1 |  |  |  |
| 27 | apanage | 病人属地 | number 19 0 | 1 | FKAB28D2BD410A6DC5 |  |  |
| 28 | usePurpose | 用血目的 | number 19 0 | 1 | FKAB28D2BD58AD628A |  |  |
| 29 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 30 | operation | 拟行手术 | number 19 0 | 1 | FKBABB_ApplyBloodRecord_0 |  |  |
| 31 | batchNo | 申请单批次号 | varchar2 255 | 1 |  |  |  |
| 32 | execDepartment | 执行科室 | number 19 0 | 1 | FKAB28D2BDEB648B20 |  |  |
| 33 | backFlag | 医瞩作废标记 | varchar2 255 | 1 |  |  |  |
| 34 | docNum | 医瞩号 | varchar2 255 | 1 |  |  |  |

### BasicCategory（基础科目）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 3 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 4 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 5 | name | 基础科目 | varchar2 255 | 1 |  |  |  |
| 6 | type | 类型 | number 19 0 | 1 | FKDA47172C715B621C |  |  |
| 7 | code | 编码 | varchar2 255 | 1 |  |  |  |

### Blood（血）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | type | 血型 | number 19 o | 1 | FK3D4D5DA715B621C |  |  |
| 3 | collectDatetime | 采血时间 | datetime 23 3 | 1 |  |  |  |
| 4 | expireDatetime | 失效时间 | datetime 23 3 | 1 |  |  |  |
| 5 | version | version | number 19 0 | 1 |  |  |  |
| 6 | checkList | 检查清单 | varchar2 255 | 1 |  |  |  |

### BloodAdditionalFee（血样附加费）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | action | 操作类型 | number 19 0 | 0 | FK1BD902251C545118 |  |  |
| 3 | bloodType | 血液分类 | number 19 0 | 0 | FK1BD902255CF08DEB |  |  |
| 4 | addWay | 加收方法 | number 19 0 | 0 | FK1BD902251C5B5590 |  |  |
| 5 | bloodFee | 费用 | number 19 | 0 | FK1BD90225A8285CB5 |  |  |
| 6 | amount | 容量或数量 | number 19 2 | 0 |  |  |  |
| 7 | note | 备注 | varchar2 255 | 1 |  |  |  |

### BloodCheckDetail（血样检查细节）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | testItem | 检验项目 | number 19 0 | 1 | FKE259893F9DB88683 |  |  |
| 4 | testResultUnit | 结果单位 | number 19 o | 1 | FKE259893F8F146422 |  |  |
| 5 | result | 检验结果 | number 19 0 | 1 | FKE259893F39729AFF |  |  |
| 9 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 7 | parentBloodCheckDetail | 血液检查 | number 19 0 |  | FKE259893F520B1C25 |  |  |
| 8 | applyBloodRecordid | applyBloodRecord id | number 19 0 |  | FKE259893F3590EA98 |  |  |
| 9 | applyBloodRecordindex | applyBloodRecordindex | int 10 0 |  |  |  |  |
| 10 | bloodTest id | bloodTest_id | number 19 0 | 1 | FKE259893F4BF6F3BD |  |  |
| 11 | bloodTest index | bloodTestindex | int 10 0 |  |  |  |  |
| 12 | bloodCheckDetail id | bloodCheckDetail id | number 19 0 | 1 | FKE259893F86DB2E97 |  |  |
| 13 | bloodCheckDetail_index | bloodCheckDetail_index | int 10 0 | 1 |  |  |  |
| 14 | BloodCross id | BloodCross id | number 19 0 | 1 | FKE259893FF4E24ED7 |  |  |
| 15 | BloodCross_index | BloodCross_index | int 10 0 | 1 |  |  |  |
| 16 | testResult | 数值结果 | number 19 5 | 1 |  |  |  |
| 17 | gelationClass | 凝集强度 | number 19 0 | 1 | FKE259893F4CCE1853 |  |  |

### BloodCheckItem（血样检查项目）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 3 | name | 项目名称 | varchar2 255 | 1 |  |  |  |
| 4 | type | 类型 | number 19 0 | 1 | FKBB844F81715B621C |  |  |
| 5 | helpCode | 单位码 | varchar2 255 | 1 |  |  |  |
| 9 | otherHelpCode | 机器码 | varchar2 255 | 1 |  |  |  |
| 7 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 8 | parentBloodCheckItem | 检查项目 | number 19 0 | 1 | FKBB844F81A654E669 |  |  |
| 9 | useStatus | 使用状态 | number 19 o | 1 | FKBB844F818835E71B |  |  |
| 10 | BloodCheckItem_id | BloodCheckItem_id | number 19 0 | 1 | FKBB844F8114629A97 |  |  |
| 11 | BloodCheckItemindex | BloodCheckItemindex | int 10 | 1 |  |  |  |

### BloodCheckItemResult（血样检查项目结果）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | bloodCheckItem | 检查项目 | number 19 0 | 1 | FK4E839EFE61E34F3F |  |  |
| 3 | result | 检查结果 | number 19 | 1 | FK4E839EFE39729AFF |  |  |
| 4 | parentbioodcneckitemkes | 检查项目 | number 19 0 | 1 | FK4E839EFE7CFF3003 |  |  |
| 5 | useStatus | 使用状态 | number 19 0 | 1 | FK4E839EFE8835E71B |  |  |
| 6 | bloodCheckItemResultid | bloodCheckItemResult_id | number 19 0 | 1 | FK4E839EFE50E2DBD7 |  |  |
| 7 | biooucneckltemkesuit_im | biooucneckltemkesult_in | int 10 0 | 1 |  |  |  |

### BloodConfirm（血液签收）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | department | 申请科室 | number 19 0 | 1 | FK31AB3F8663F193CF |  |  |
| 3 | blood | 血袋信息 | number 19 0 | 1 | FK31AB3F86248B3ED7 |  |  |
| 4 | confirmType | 确认类型 | number 19 0 | 1 | FK31AB3F8685BAE8DC |  |  |
| 5 | operator | 操作员 | number 19 0 | 1 | FK31AB3F8648F4C2DC |  |  |
| 6 | operatorDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |
| 7 | reciveFlag | 接收标志 | tinyint 3 0 | 1 |  |  |  |
| 8 | note | 备注 | varchar2 255 | 1 |  |  |  |

### BloodCross（交叉配血）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | applyBloodRecord | 血液申请单 | number 19 0 | 1 | FK30CE6A8668EE4F38 |  |  |
| 3 | bloodSample | 血标本 | number 19 0 | 1 | FK30CE6A86DCF4590B |  |  |
| 4 | bloodStore | 血液库存 | number 19 | 1 | FK30CE6A864100712B |  |  |
| 5 | crossMethod | 配血方法 | number 19 0 | 1 | FK30CE6A86B63498FF |  |  |
| 6 | status | 配血状态 | number 19 0 | 11 | FK30CE6A863BF2A2D4 |  |  |
| 7 | result | 配血结果 | number 19 0 | 1 | FK30CE6A8639729AFF |  |  |
| 8 | crossDatetime | 配血时间 | datetime 23 3 | 1 |  |  |  |
| 9 | crossEmployee | 配血员 | number 19 0 | 1 | FK30CE6A864B6E8187 |  |  |
| 10 | approveDatetime | 审核时间 | datetime 23 3 | 1 |  |  |  |
| 11 | approveEmployee | 审核员 | number 19 0 | 1 | FK30CE6A8665F8F94 |  |  |
| 12 | expireDatetime | 失效时间 | datetime 23 3 | 1 |  |  |  |
| 13 | operatorDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |
| 14 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 15 | operator | 操作员 | number 19 0 | 1 | FK30CE6A8648F4C2DC |  |  |

### BloodFee（收费字典）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | type | 类型 | number 19 0 | 1 | FKDCE3374C715B621C |  |  |
| 3 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 4 | otherCode | 医院收费码 | varchar2 255 | 1 |  |  |  |
| 5 | name | 费用名称 | varchar2 255 | 1 |  |  |  |
| 6 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 7 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 8 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 9 | costPrice | 成本价 | number 19 2 | 1 |  |  |  |
| 10 | price | 单价 | number 19 2 | 1 |  |  |  |
| 11 | unit | 单位 | number 19 | 1 | FKDCE3374C52B2BC73 |  |  |
| 12 | useStatus | 状态 | number 19 0 | 1 | FKDCE3374C8835E71B |  |  |

### BloodFeeDefine（收费定义）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | bloodCheckItem | 检查项目 | number 19 0 | 1 | FKB80542761E34F3F |  |  |
| 3 | useStatus | 使用状态 | number 19 0 | 1 | FKB8054278835E71B |  |  |

### BloodFees（收费明细）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | bloodFeeDefine_id | bloodFeeDefine_id | number 19 0 | 0 | FKBF83B2A730C608D7 |  |  |
| 2 | bloodFee_id | bloodFee_id | number 19 0 | 0 | FKBF83B2A78FB1E457 |  |  |
| 3 | bloodFeeDefineindex | bloodFeeDefineindex | int 10 0 | 0 |  |  |  |

### BloodProduce（血液制品）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | bloodProduceNo | 血制品号 | varchar2 255 | 1 |  |  |  |
| 3 | bloodType | 血液分类 | number 19 0 | 1 | FKE68825A65CF08DEB |  |  |
| 4 | bloodGroup | 血型 | number 19 o | 1 | FKE68825A62D1CAFA7 |  |  |
| 5 | rh | Rh血型 | number 19 0 | 1 | FKE68825A67124E118 |  |  |
| 6 | capacity | 容量 | number 9 2 |  |  |  |  |
| 7 | inPrice | 进价 | number 19 2 | 1 |  |  |  |
| 8 | costPrice | 成本价 | number 19 2 | 1 |  |  |  |
| 9 | price | 价格 | number 19 2 |  |  |  |  |
| 10 | useStatus | 使用状态 | number 19 0 | 1 | FKE68825A68835E71B |  |  |
| 11 | otherCode | 医院收费码 | varchar2 255 | 1 |  |  |  |
| 12 | guarantee | 担保费 | number 19 0 | 1 | FKE68825A6C3E0CFF1 |  |  |

### BloodSample（血样）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | bloodSample_id | bloodSample_id | number 19 0 | 0 | FK35BEC24C958EFF3 |  |  |
| 2 | patientHospitalStatus | 患者就诊记录 | number 19 0 | 1 | FK35BEC24F9973FD9 |  |  |
| 3 | sampleNo | 标本号 | varchar2 255 | 1 |  |  |  |
| 4 | capacity | 容量 | number 19 2 | 1 |  |  |  |
| 5 | collector | 采集员 | number 19 0 | 1 | FK35BEC24E3E30F26 |  |  |
| 6 | sendEmployee | 送标本人 | number 19 0 | 1 | FK35BEC24D013F0CF |  |  |
| 7 | acceptEmployee | 标本接受人 | number 19 0 | 1 | FK35BEC245388564F |  |  |
| 8 | acceptDatetime | 接手时间 | datetime 23 3 | 1 |  |  |  |
| 9 | sampleType | 血样类型 | number 19 0 | 1 | FK35BEC24324340B7 |  |  |
| 10 | status | 标本状态 | number 19 0 | 1 | FK35BEC243BF2A2D4 |  |  |
| 11 | operator | 操作员 | number 19 0 | 1 | FK35BEC2448F4C2DC |  |  |
| 12 | operatorDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |

### BloodSource（血源）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | department | 血源 | varchar2 255 | 1 |  |  |  |
| 3 | licence | licence | varchar2 255 | 1 |  |  |  |
| 4 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 5 | useStatus | 使用状态 | number 19 0 | 1 | FK424DE958835E71B |  |  |

### BloodSpecialDeal（血液特殊处理）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | specialDeal | 特殊处理 | number 19 0 | 1 | FK9AED328B3D2C0B87 |  |  |
| 3 | ApplyBloodRecordid | ApplyBloodRecordid | number 19 0 | 1 | FK9AED328B3590EA98 |  |  |
| 4 | ApplyBloodRecordindex | ApplyBloodRecordindex | int 10 0 | 1 |  |  |  |
| 5 | note | note | varchar2 255 | 1 |  |  |  |

### BloodStockTransaction（血液操作记录）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | bloodStore | 库存 | number 19 0 | 1 | FK2097FE24100712B |  |  |
| 3 | action | 单据状态 | number 19 | 1 | FK2097FE21C545118 |  |  |
| 4 | stockTransactionNo | 单据号 | varchar2 255 | 1 |  |  |  |
| 5 | bloodCross | 交叉配血 | number 19 0 | 1 | FK2097FE23F3BAFE9 |  |  |
| 6 | bloodTest | 检验记录 | number 19 | 1 | FK2097FE25CEFF89B |  |  |
| 7 | outEmployee | 发血员 | number 19 0 | 1 | FK2097FE21E7EAA95 |  |  |
| 8 | getEmployee | 取血员 | number 19 0 | 1 | FK2097FE232C2029D |  |  |
| 9 | outDatetime | 发血时间 | datetime 23 3 | 1 |  |  |  |
| 10 | approveEmployee | 审核员 | number 19 0 | 1 | FK2097FE265F8F94 |  |  |
| 11 | approveDatetime | 审核时间 | datetime 23 3 | 1 |  |  |  |
| 12 | operator | 操作员 | number 19 0 | 1 | FK2097FE248F4C2DC |  |  |
| 13 | operatorDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |
| 14 | applyBloodRecord | 申请用血记录 | number 19 0 | 1 | FK2097FE268EE4F38 |  |  |
| 15 | reason | 原因 | varchar2 255 | 1 |  |  |  |
| 16 | toHospital | 外借医院 | number 19 0 | 1 | FK2097FE212868288 |  |  |
| 17 | patientHospitalStatus | 患者就诊记录 | number 19 0 | 1 | FK2097FE2F9973FD9 |  |  |
| 18 | matStockTransaction | 物资库存 | number 19 | 1 | FK2097FE27AA6D7B4 |  |  |
| 19 | execDepartment | 执行科室 | number 19 | 1 | FK2097FE2EB648B20 |  |  |

### BloodStore（血液库存）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | bloodStore_id | bloodStore_id | number 19 0 | 0 | FK31B0CB2778246610 |  |  |
| 2 | bloodProduce | 血液制品 | number 19 0 | 1 | FK31B0CB27BE63E2E9 |  |  |
| 3 | bloodNo | 血袋编号 | varchar2 255 | 1 |  |  |  |
| 4 | customNo | 成分编号 | varchar2 255 | 1 |  |  |  |
| 5 | batchNo | 批量编码 | varchar2 255 | 1 |  |  |  |
| 6 | donorNo | 捐献编码 | varchar2 255 | 1 |  |  |  |
| 7 | donorName | 捐献人 | varchar2 255 | 1 |  |  |  |
| 8 | collectorName | 采血员 | varchar2 255 |  |  |  |  |
| 9 | separateDatetime | 分离时间 | datetime 23 3 | 1 |  |  |  |
| 10 | status | 状态 | number 19 0 | 1 | FK31B0CB273BF2A2D4 |  |  |
| 11 | isSelfDonor | 是否自采血 | tinyint 3 0 |  |  |  |  |
| 12 | bloodSource | 血源 | number 19 0 | 1 | FK31B0CB27DE863DED |  |  |
| 13 | storePlace | 存放位置 | varchar2 255 | 1 |  |  |  |
| 14 | parentBloodStoreDetail | 相应全血 | number 19 0 | 1 | FK31B0CB27BFC2C4E6 |  |  |
| 15 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 16 | patientHospitalStatus | 患者就诊记录 | number 19 0 | 1 | FK31B0CB27F9973FD9 |  |  |
| 17 | inPrice | 进价 | number 19 2 | 1 |  |  |  |
| 18 | costPrice | 成本价 | number 19 2 | 1 |  |  |  |
| 19 | price | 单价 | number 19 2 | 1 |  |  |  |
| 20 | department | 科室 | number 19 0 | 1 | FK31B0CB2763F193CF |  |  |

### BloodStoreSet（库存设置）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | bloodType | 血液分类 | number 19 0 | 1 | FK8CAA53BB5CF08DEB |  |  |
| 3 | bloodGroup | ABO血型 | number 19 0 | 1 | FK8CAA53BB2D1CAFA7 |  |  |
| 4 | rh | Rh(D) | number 19 0 | 1 | FK8CAA53BB7124E118 |  |  |
| 5 | lowerStocks | 库存下限 | number 19 2 | 1 |  |  |  |
| 9 | upperStocks | 库存上限 | number 19 2 | 1 |  |  |  |
| 7 | optimalStocks | 最佳库存 | number 19 2 | 1 |  |  |  |
| 8 | department | 科室 | number 19 0 | 1 | FK8CAA53BB63F193CF |  |  |

### BloodTest（验血）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | blood | 血型 | number 19 0 | 1 | FKBF8A118C248B3ED7 |  |  |
| 3 | testMethod | 检验方法 | number 19 0 | 1 | FKBF8A118C74903FD1 |  |  |
| 4 | testDatetime | 检验时间 | datetime 23 3 | 1 |  |  |  |
| 5 | testEmployee | 检验员 | number 19 0 | 1 | FKBF8A118CE17BBBD9 |  |  |
| 9 | approveDatetime | 审核时间 | datetime 23 3 | 1 |  |  |  |
| 7 | approveEmployee | 审核员 | number 19 0 |  | FKBF8A118C65F8F94 |  |  |
| 8 | operator | 操作员 | number 19 o | 1 | FKBF8A118C48F4C2DC |  |  |
| 9 | operatorDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |
| 10 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 11 | applyBloodRecord | 用血申请 | number 19 0 | 1 | FKBF8A118C68EE4F38 |  |  |
| 12 | isUpload | isUpload | int 10 0 | 1 |  |  |  |
| 13 | upLoadDate | upLoadDate | datetime 23 3 | 1 |  |  |  |

### BloodType（血液分类）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | storeTemperature | 保存温度 | varchar2 255 | 1 |  |  |  |
| 3 | isCross | 是否配血 | tinyint 3 0 | 1 |  |  |  |
| 4 | validDays | 有效天数 | int 10 0 |  |  |  |  |
| 5 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 6 | characteristic | 特征 | varchar2 1000 | 1 |  |  |  |
| 7 | indication | 适应征 | varchar2 1000 | 1 |  |  |  |
| 8 | others | 其它 | varchar2 1000 | 1 |  |  |  |
| 9 | canApply | 可申请标志 | tinyint 3 0 | 1 |  |  |  |
| 10 | conversion | 转换比 | number 19 4 | 1 |  |  |  |
| 11 | parentBloodType | 上级种类 | number 19 0 | 1 | FKBF8A5C342CF3A481 |  |  |

### BloodTypeCustomItem（血型自定义项）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | bloodCheckItem_id | bloodCheckItem_id | number 19 0 | 0 | FKE241E17814629A97 |  |  |
| 3 | bloodTypeindex | bloodTypeindex | int 10 |  |  |  |  |

### ChargeBlood（血库收费）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | applyBloodRecord | 用血申请 | number 19 0 | 1 | FK9EB4EB8668EE4F38 |  |  |
| 3 | bloodFee | 费用 | number 19 | 1 | FK9EB4EB86A8285CB5 |  |  |
| 4 | department | 科室 | number 19 0 | 1 | FK9EB4EB8663F193CF |  |  |
| 5 | quantity | 数量 | number 19 2 | 1 |  |  |  |
| 6 | unit | 单位 | number 19 0 | 1 | FK9EB4EB8652B2BC73 |  |  |
| 7 | costPrice | 成本价 | number 19 2 | 1 |  |  |  |
| 8 | price | 零售价 | number 19 2 | 1 |  |  |  |
| 9 | costTotal | 成本总价 | number 19 2 | 1 |  |  |  |
| 10 | total | 零售总价 | number 19 2 | 1 |  |  |  |
| 11 | executeEquipment | 仪器 | number 19 0 | 1 | FK9EB4EB86B6BC88BC |  |  |
| 12 | chargeCreateDatetime | 费用生成时间 | datetime 23 3 | 1 |  |  |  |
| 13 | useStatus | 使用状态 | number 19 0 | 1 | FK9EB4EB868835E71B |  |  |
| 14 | operator | 操作员 | number 19 0 | 1 | FK9EB4EB8648F4C2DC |  |  |
| 15 | operatorDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |
| 16 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 17 | otherCode | 医院收费码 | varchar2 255 | 1 |  |  |  |
| 18 | hisxh | hisxh | varchar2 255 | 1 |  |  |  |
| 19 | wnApply | wnApply | number 19 0 | 1 |  |  |  |
| 20 | wnDetail | wnDetail | number 19 0 | 1 |  |  |  |
| 21 | execDepartment | 执行科室 | number 19 0 | 1 | FK9EB4EB86EB648B20 |  |  |

### CheckBlood（盘点记录）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | checkNo | 盘点号 | varchar2 255 | 1 |  |  |  |
| 3 | checkResult | 盘点结果 | varchar2 4000 | 1 |  |  |  |
| 4 | operator | 操作员 | number 19 0 | 1 | FK5650B1F248F4C2DC |  |  |
| 5 | operatorDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |
| 6 | note | 备注 | varchar2 255 | 1 |  |  |  |

### CommFile（文件）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | fileName | 名称 | varchar2 255 | 1 |  |  |  |
| 3 | fileType | 类型 | varchar2 255 | 1 |  |  |  |
| 4 | fileData | 数据 | image | 1 |  |  |  |
| 5 | filePath | 存储路径 | varchar2 255 | 1 |  |  |  |
| 6 | extend | 扩展名 | varchar2 255 | 1 |  |  |  |

### CommImage（图像）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | width | 宽度 | int 10 0 | 1 |  |  |  |
| 3 | length | 长度 | int 10 0 | 1 |  |  |  |

### Contact（联系方式）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | address | 地址 | number 19 0 | 1 | FK9BEFBC004712329D |  |  |
| 3 | telephone | 电话 | varchar2 255 |  |  |  |  |
| 4 | mobile | 手机 | varchar2 255 | 1 |  |  |  |
| 5 | email | 邮箱 | varchar2 255 |  |  |  |  |
| 6 | fax | 传真 | varchar2 255 | 1 |  |  |  |

### CustomerAttribute（用户字典）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | status | 状态 | number 19 0 | 1 | FK9ACB843E29F8F3D9 |  |  |
| 3 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 4 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 5 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 6 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 7 | code | 编码 | varchar2 255 | 1 |  |  |  |

### CustomerCategory（用户字典目录）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 3 | type | 类型 | varchar2 255 | 1 |  |  |  |
| 4 | code | 编码 | varchar2 255 | 1 |  |  |  |

### Department（部门）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 3 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 4 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 5 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 9 | name | 科室名称 | varchar2 255 | 1 |  |  |  |
| 7 | leafFlag | 叶节点标志 | tinyint 3 0 | 1 |  |  |  |
| 8 | useStatus | 使用状态 | number 19 0 | 1 | FKA9601F728835E71B |  |  |
| 9 | departType | 部门类型 | number 19 0 |  | FKA9601F72A3B69010 |  |  |
| 10 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 11 | parentDepart | 父节点 | number 19 0 | 1 | FKA9601F728CF3F99B |  |  |
| 12 | address | 地址 | number 19 0 | 1 | FKA9601F72B85098F0 |  |  |
| 13 | rateBedCounts | 实际床 | int 10 0 | 1 |  |  |  |
| 14 | lawBedCounts | 编制床 | int 10 0 | 1 |  |  |  |

### Diagnose（诊断）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 3 | code | 编码 | varchar2 255 |  |  |  |  |
| 4 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 5 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 6 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 7 | medicineFlag | 诊断分类 | tinyint 3 0 | 1 |  |  |  |
| 8 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 9 | diagnoseStandardType | 诊断编码标准 | number 19 0 | 1 | FKF5A371DE431D3B17 |  |  |

### Employee（雇员）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | position | 岗位 | number 19 | 1 | FK4AFD4ACE9DB76COB |  |  |
| 3 | department | 所属部门 | number 19 0 | 1 | FK4AFD4ACE63F193CF |  |  |
| 4 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 5 | employeeNo | 职工号 | varchar2 255 | 1 |  |  |  |
| 6 | workNo | 胸牌号 | varchar2 255 | 1 |  |  |  |
| 7 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 8 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 9 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |

### FunctionRoleDefinition（功能角色定义）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | sqlfunction | 功能 | number 19 | 1 | FK28964881A70C882B |  |  |
| 3 | role | 角色 | number 19 0 | 1 | FK289648818A8B5C80 |  |  |

### LoginAdditionalAddress（操作员附加地址）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | operator | 操作员 | number 19 0 | 1 | FKA12EAD8448F4C2DC |  |  |
| 3 | department | 科室 | number 19 0 | 1 | FKA12EAD8463F193CF |  |  |
| 4 | Operator_id | Operator_id | number 19 o | 1 | FKA12EAD846EDB70CE |  |  |
| 5 | Operator_index | Operator_index | int 10 0 | 1 |  |  |  |

### NoCreator（流水号码）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | noType | 流水号类型 | varchar2 255 | 1 |  |  |  |
| 3 | prefix | 前缀 | varchar2 255 | 1 |  |  |  |
| 4 | dateNeed | 时间需求 | tinyint 3 0 | 1 |  |  |  |
| 5 | dateFormat | 最后时间 | varchar2 255 | 1 |  |  |  |
| 9 | dateString | dateString | varchar2 255 | 1 |  |  |  |
| 7 | noLength | 流水号长度 | int 10 0 | 1 |  |  |  |
| 8 | postfix | 后缀 | varchar2 255 | 1 |  |  |  |
| 9 | no | 流水号 | varchar2 255 |  |  |  |  |
| 10 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 11 | version | version | number 19 0 | 1 |  |  |  |

### Operation（操作）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 3 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 4 | standardPeriod | 手术时间 | number 19 2 | 1 |  |  |  |
| 5 | useStatus | 启用标志 | number 19 0 | 1 | FKDA8CF5478835E71B |  |  |
| 9 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 7 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 8 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 9 | icd10 | icd10码 | varchar2 255 | 1 |  |  |  |
| 10 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 11 | periodUnit | 时间单位 | number 19 0 | 1 | FKDA8CF547697369B4 |  |  |
| 12 | fee | 费用 | number 19 o | 1 | FKDA8CF5479F91B441 |  |  |
| 13 | grade | 手术等级 | number 19 lo | 1 | FKDA8CF5472F8CE0AA |  |  |

### Operator（操作员）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | employee | 职工 | number 19 0 | 1 | FKE6048CC4BAC22947 |  |  |
| 3 | password | 密码 | varchar2 255 | 1 |  |  |  |
| 4 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 5 | 1oginNo | 操作员号 | varchar2 255 | 1 |  |  |  |
| 6 | type | 所属类别 | number 19 0 | 1 | FKE6048CC429E2B00D |  |  |
| 7 | useStatus | 使用标志 | number 19 0 | 1 | FKE6048CC48835E71B |  |  |
| 8 | operatorPreference | 用户票据 | number 19 0 | 1 | FKE6048CC4B4BF35B2 |  |  |
| 9 | operationLevel | 用户级别 | number 19 0 | 1 | FKE6048CC41C6BE15F |  |  |

### OperatorRole（用户角色定义）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | operator | 操作员 | number 19 0 | 1 | FK3CF7F5A48F4C2DC |  |  |
| 3 | role | 角色 | number 19 0 | 1 | FK3CF7F5A8A8B5C80 |  |  |

### Patient（病人）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | patientid | patient_id | number 19 0 | 0 | FK340C82E51F2FE295 |  |  |
| 2 | birthorder | 出生顺序 | int 10 | 1 |  |  |  |
| 3 | patientFee | 门诊费别 | number 19 0 | 1 | FK340C82E591CA1CD |  |  |
| 4 | disabilityInformation | 残疾信息 | number 19 0 | 1 | FK340C82E513AD9FA3 |  |  |
| 5 | outpatientNo | 门诊号 | varchar2 255 |  |  |  |  |
| 9 | deathFlag | 死亡标志 | tinyint 3 0 | 1 |  |  |  |
| 7 | multipleBirthFlag | 多胞胎标志 | tinyint 3 0 | 1 |  |  |  |
| 8 | pid | PID | varchar2 255 | 1 |  |  |  |
| 9 | inpatientNo | 住院号 | varchar2 255 | 1 |  |  |  |
| 10 | medicareNo | 医保号 | varchar2 255 | 1 |  |  |  |
| 11 | medicalPaperNo | 社保登记号 | varchar2 255 | 1 |  |  |  |
| 12 | motherIdentifier | 母亲标识 | tinyint 3 0 | 1 |  |  |  |
| 13 | deathDate | 死亡日期 | datetime 23 3 | 1 |  |  |  |
| 14 | cardNo | 诊疗卡号 | number 19 0 | 1 | FK340C82E5292AC94A |  |  |
| 15 | registerDatetime | 建档时间 | datetime 23 3 | 1 |  |  |  |
| 16 | registerOperator | 建档操作员 | number 19 0 | 1 | FK340C82E537559E7F |  |  |
| 17 | useStatus | 使用标志 | number 19 0 | 1 | FK340C82E58835E71B |  |  |
| 18 | species | 种类 | number 19 0 | 1 | FK340C82E5F96E141E |  |  |
| 19 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 20 | patientindex | patient_index | int 10 0 | 1 |  |  |  |

### PatientFee（费别）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | leafFlag | 叶节点标志 | tinyint 3 0 | 1 |  |  |  |
| 3 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 4 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 5 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 6 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 7 | code | 编码 | varchar2 255 |  |  |  |  |
| 8 | useStatus | 使用标志 | number 19 0 | 1 | FKFBF56A618835E71B |  |  |
| 9 | parentFee | 父节点 | number 19 0 | 1 | FKFBF56A61FF5F6608 |  |  |
| 10 | useScope | 使用范围 | number 19 0 | 1 | FKFBF56A616157A80F |  |  |
| 11 | computeInterface | 接口 | varchar2 255 | 1 |  |  |  |
| 12 | frontComputeInterface | 前端接口 | varchar2 255 | 1 |  |  |  |
| 13 | prepayPromptMoney | 欠费提示金额 | number 19 2 | 1 |  |  |  |
| 14 | prepayForbidMoney | 欠费禁输医瞩金额 | number 19 2 | 1 |  |  |  |

### PatientHospitalStatus（就诊记录）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | patient | 患者 | number 19 0 | 1 | FK291A81113886A801 |  |  |
| 3 | patientType | 病人类型 | number 19 0 | 1 | FK291A8111908842A1 |  |  |
| 4 | registerNo | 挂号流水号 | varchar2 255 | 1 |  |  |  |
| 5 | times | 次数 | int 10 0 | 1 |  |  |  |
| 6 | useFlag | 使用标志 | tinyint 3 0 | 1 |  |  |  |
| 7 | registerOutpatient | 门诊挂号 | number 19 0 | 1 | FK291A81116553099C |  |  |
| 8 | inpatientRegister | 住院登记 | number 19 lo | 1 | FK291A811124E8D7C2 |  |  |

### pbcatedt（pbcatedt公司）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | pbe_name | pbe_name | varchar2 30 | 0 |  |  |  |
| 2 | pbe_edit | pbe_edit | varchar2 254 | 1 |  |  |  |
| 3 | pbetype | pbetype | smallint 5 0 | 0 |  |  |  |
| 4 | pbe_cntr | pbe_cntr | int 10 0 | 1 |  |  |  |
| 5 | pbe_seqn | pbe_seqn | smallint 5 0 | 0 |  |  |  |
| 6 | pbeflag | pbeflag | int 10 0 | 1 |  |  |  |
| 7 | pbe_work | pbework | char 32 | 1 |  |  |  |

### pbcatfmt（pbcatfmt）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | pbf_name | pbf_name | varchar2 30 | 0 |  |  |  |
| 2 | pbf_frmt | pbffrmt | varchar2 254 | 0 |  |  |  |
| 3 | pbf_type | pbf_type | smallint 5 0 | 0 |  |  |  |
| 4 | pbfcntr | pbfcntr | int 10 0 | 1 |  |  |  |

### Person（人）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | passportId | 身份证号 | varchar2 255 | 1 |  |  |  |
| 3 | bloodGroup | 血型 | number 19 0 | 1 | FK8E4887752D1CAFA7 |  |  |
| 4 | bloodRh | Rh | number 19 0 | 1 | FK8E4887756FE31092 |  |  |
| 5 | nation | 民族 | number 19 0 | 1 | FK8E488775EAEE701A |  |  |
| 6 | company | 所属单位 | varchar2 255 |  |  |  |  |
| 7 | race | 种族 | number 19 0 | 1 | FK8E48877529E16BA4 |  |  |
| 8 | titleOfTech | 技术职务 | number 19 0 | 1 | FK8E4887757780AE18 |  |  |
| 9 | maritalStatus | 婚姻状况 | number 19 0 | 1 | FK8E488775C8FFAAB9 |  |  |
| 10 | nationality | 国籍 | number 19 0 | 1 | FK8E4887752F34DE8F |  |  |
| 11 | relation | 关系 | number 19 0 | 1 | FK8E4887758A01ACF |  |  |
| 12 | religion | 宗教 | number 19 0 | 1 | FK8E48877590AEE04 |  |  |
| 13 | contactor | 联系人 | varchar2 255 | 1 |  |  |  |
| 14 | companyContact | 单位地址 | number 19 0 | 1 | FK8E488775CE416FD8 |  |  |
| 15 | birthPlace | 出生地 | varchar2 255 | 1 |  |  |  |
| 16 | sex | 性别 | number 19 0 | 1 | FK8E48877571268F48 |  |  |
| 17 | contactContact | 联系人信息 | number 19 0 | 1 | FK8E488775C32F3AD5 |  |  |
| 18 | driverLicenseNumber | 驾照号码 | varchar2 255 | 1 |  |  |  |
| 19 | alias | 别名 | varchar2 255 | 1 |  |  |  |
| 20 | contact | 联系方式 | number 19 0 | 1 | FK8E488775415142F5 |  |  |
| 21 | dateOfBirth | 出生日期 | datetime 23 3 | 1 |  |  |  |
| 22 | area | 地区 | number 19 0 | 1 | FK8E48877529D9F160 |  |  |
| 23 | veteransStatus | 军人状态 | number 19 0 | 1 | FK8E488775C1F03B59 |  |  |
| 24 | profession | 职业 | number 19 0 | 1 | FK8E488775E18901CF |  |  |
| 25 | headship | 行政职务 | number 19 0 | 1 | FK8E488775E738D8EF |  |  |
| 26 | name | 姓名 | varchar2 255 | 1 |  |  |  |
| 27 | degree | 学位 | number 19 0 | 1 | FK8E488775DA108F9F |  |  |
| 28 | clan | 政治面貌 | number 19 0 | 1 | FK8E48877529DAC329 |  |  |
| 29 | Paper_id | Paper_id | number 19 | 1 | FK8E48877532B15924 |  |  |
| 30 | Paper_index | Paper_index | int 10 | 1 |  |  |  |
| 31 | personPic | 照片 | number 19 0 | 1 | FKperson_image |  |  |

### Place（地点）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | address | 地址 | varchar2 255 | 1 |  |  |  |
| 3 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 4 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 5 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 9 | leafFlag | 叶节点标志 | tinyint 3 0 | 1 |  |  |  |
| 7 | parentPlace | 父节点 | number 19 0 | 1 | FK499E8E73A27A799 |  |  |
| 8 | useStatus | 使用状态 | number 19 0 | 1 | FK499E8E78835E71B |  |  |
| 9 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 10 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 11 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |

### Role（角色）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 3 | leafFlag | 叶子节点标志 | tinyint 3 0 | 1 |  |  |  |
| 4 | parentRole | 父节点标志 | number 19 0 | 1 | FK26F4967BCE002A |  |  |
| 5 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 6 | owner | 所有权 | number 19 0 | 1 | FK26F4967778C595 |  |  |

### Squad（班次）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | beginTime | 开始时间 | datetime 23 3 | 1 |  |  |  |
| 3 | endTime | 结束时间 | datetime 23 3 | 1 |  |  |  |
| 4 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 5 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 9 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |
| 7 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 8 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 9 | code | 编码 | varchar2 255 | 1 |  |  |  |

### SysLog（系统日志）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | workStation | 工作站 | number 19 0 | 1 | FK9480C957938E77D2 |  |  |
| 3 | sysName | 系统名称 | varchar2 255 | 1 |  |  |  |
| 4 | operateDatetime | 操作时间 | datetime 23 3 | 1 |  |  |  |
| 5 | sqlfunction | sqlfunction | varchar2 255 | 1 |  |  |  |
| 6 | operatorId | 操作员号 | varchar2 255 | 1 |  |  |  |
| 7 | note | 备注 | varchar2 255 |  |  |  |  |
| 8 | operatorName | 操作员名称 | varchar2 255 | 1 |  |  |  |
| 9 | departmentId | 科室id | varchar2 255 |  |  |  |  |
| 10 | departmentName | 科室名称 | varchar2 255 | 1 |  |  |  |

### SysModule（系统模块）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 3 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 4 | leafFlag | 叶节点标志 | tinyint 3 0 | 1 |  |  |  |
| 5 | parentSysModule | 父节点模块 | number 19 0 | 1 | FK78BB6379189E7294 |  |  |
| 6 | note | 备注 | varchar2 255 | 1 |  |  |  |
| 7 | shortcutKey | 快捷键 | varchar2 255 | 1 |  |  |  |

### SysParameter（系统参数）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 3 | defaultValue | 默认值 | varchar2 1000 | 1 |  |  |  |
| 4 | show | 参数说明 | varchar2 255 | 1 |  |  |  |
| 5 | Inote | 备注 | varchar2 255 | 1 |  |  |  |
| 6 | value | 值 | varchar2 4000 |  |  |  |  |
| 7 | sysType | 系统类别 | int 10 0 | 1 |  |  |  |

### SystemAttribute（系统字典）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | status | 状态 | number 19 0 | 1 | FKBF0C150DB8AA43EA |  |  |
| 3 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 4 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 5 | helpCode | helpCode | varchar2 255 | 1 |  |  |  |
| 6 | otherHelpCode | otherHelpCode | varchar2 255 | 1 |  |  |  |
| 7 | gbCode | gbCode | varchar2 255 | 1 |  |  |  |

### SystemCategory（系统字典目录）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | name | 名称 | varchar2 255 | 1 |  |  |  |
| 3 | code | 编码 | varchar2 255 | 1 |  |  |  |

### Szyb_data（自定义数据）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | tableName | tableName | varchar2 255 | 0 |  |  |  |
| 3 | col_1 | col_1 | varchar2 255 | 0 |  |  |  |
| 4 | co12 | co12 | varchar2 255 | 1 |  |  |  |
| 5 | co13 | co1_3 | varchar2 255 | 1 |  |  |  |
| 6 | co1_4 | co14 | varchar2 255 | 1 |  |  |  |
| 7 | co15 | co15 | varchar2 255 | 1 |  |  |  |
| 8 | co16 | co16 | varchar2 255 | 1 |  |  |  |
| 9 | col7 | col_7 | varchar2 255 | 1 |  |  |  |
| 10 | co18 | co18 | varchar2 255 | 1 |  |  |  |
| 11 | co1_9 | co1_9 | varchar2 255 | 1 |  |  |  |
| 12 | co1_10 | co1_10 | varchar2 255 | 1 |  |  |  |
| 13 | col_11 | col_11 | varchar2 255 | 1 |  |  |  |
| 14 | co1_12 | co1_12 | varchar2 255 | 1 |  |  |  |
| 15 | co113 | co113 | varchar2 255 | 1 |  |  |  |
| 16 | col_14 | co1_14 | varchar2 255 | 1 |  |  |  |
| 17 | col_15 | co1_15 | varchar2 255 | 1 |  |  |  |
| 18 | col_16 | col_16 | varchar2 255 | 1 |  |  |  |
| 19 | co1_17 | co1_17 | varchar2 255 | 1 |  |  |  |
| 20 | co1_18 | co1_18 | varchar2 255 | 1 |  |  |  |
| 21 | col_19 | col_19 | varchar2 255 | 1 |  |  |  |
| 22 | co1_20 | co1_20 | varchar2 255 | 1 |  |  |  |
| 23 | co121 | col_21 | varchar2 255 | 1 |  |  |  |
| 24 | co1_22 | co1_22 | varchar2 255 | 1 |  |  |  |
| 25 | col_23 | co123 | varchar2 255 | 1 |  |  |  |
| 26 | co1_24 | co124 | varchar2 255 | 1 |  |  |  |
| 27 | co125 | co125 | varchar2 255 | 1 |  |  |  |
| 28 | co126 | co126 | varchar2 255 | 1 |  |  |  |
| 29 | co1_27 | co1_27 | varchar2 255 | 1 |  |  |  |
| 30 | co128 | co128 | varchar2 255 | 1 |  |  |  |
| 31 | co129 | co129 | varchar2 255 | 1 |  |  |  |
| 32 | co1_30 | co130 | varchar2 255 | 1 |  |  |  |
| 33 | col_31 | col131 | varchar2 255 | 1 |  |  |  |
| 34 | co1_32 | co1_32 | varchar2 255 | 1 |  |  |  |
| 35 | co1_33 | co133 | varchar2 255 | 1 |  |  |  |
| 36 | co1_34 | co1_34 | varchar2 255 | 1 |  |  |  |
| 37 | co1_35 | co1_35 | varchar2 255 | 1 |  |  |  |
| 38 | co1_36 | co1_36 | varchar2 4000 | 1 |  |  |  |
| 39 | co1_37 | co137 | varchar2 255 | 1 |  |  |  |
| 40 | co1_38 | co1_38 | varchar2 255 | 1 |  |  |  |
| 41 | co139 | co1_39 | varchar2 255 | 1 |  |  |  |
| 42 | co1_40 | co1_40 | varchar2 255 | 1 |  |  |  |
| 43 | co1_41 | co1_41 | varchar2 255 | 1 |  |  |  |
| 44 | co142 | co142 | varchar2 255 | 1 |  |  |  |
| 45 | co1_43 | co1_43 | varchar2 255 | 1 |  |  |  |
| 46 | co1_44 | co1_44 | varchar2 255 | 1 |  |  |  |
| 47 | co145 | co145 | varchar2 255 | 1 |  |  |  |
| 48 | co1_46 | co1_46 | varchar2 255 | 1 |  |  |  |
| 49 | co1_47 | co1_47 | varchar2 255 | 1 |  |  |  |
| 50 | co1_48 | co1_48 | varchar2 255 | 1 |  |  |  |
| 51 | co1_49 | co1_49 | varchar2 255 | 1 |  |  |  |
| 52 | co1_50 | co150 | varchar2 255 | 1 |  |  |  |
| 53 | col_51 | co151 | varchar2 255 |  |  |  |  |
| 54 | co152 | co152 | varchar2 255 | 1 |  |  |  |
| 55 | co153 | co153 | varchar2 255 | 1 |  |  |  |
| 56 | co154 | co154 | varchar2 255 |  |  |  |  |
| 57 | co155 | co155 | varchar2 255 | 1 |  |  |  |
| 58 | co156 | co156 | varchar2 255 | 1 |  |  |  |
| 59 | co157 | co157 | varchar2 255 | 1 |  |  |  |
| 60 | co158 | co1_58 | varchar2 255 | 1 |  |  |  |
| 61 | co1_59 | co1_59 | varchar2 255 | 1 |  |  |  |
| 62 | co1_60 | co1_60 | varchar2 255 | 1 |  |  |  |

### Szyb_querys（自定义查询）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | id | id | number 19 0 | 0 |  |  |  |
| 2 | queryId | queryId | varchar2 255 | 0 |  |  |  |
| 3 | queryName | queryName | varchar2 255 | 0 |  |  |  |
| 4 | tableName | tableName | varchar2 255 | 0 |  |  |  |
| 5 | keyId | keyId | varchar2 255 | 0 |  |  |  |

### Szyb_tables（自定义表结构）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | tableName | tableName | varchar2 255 | 0 |  |  |  |
| 3 | colId | colId | varchar2 255 | 0 |  |  |  |
| 4 | colName | colName | varchar2 255 | 0 |  |  |  |
| 5 | colIsnull | colIsnull | varchar2 255 | 1 |  |  |  |
| 6 | colCode | colCode | varchar2 255 | 1 |  |  |  |
| 7 | colType | colType | varchar2 255 | 1 |  |  |  |
| 8 | colLen | colLen | varchar2 255 | 1 |  |  |  |
| 9 | colFlag | colFlag | varchar2 255 | 1 |  |  |  |
| 10 | colNote | colNote | varchar2 255 | 1 |  |  |  |

### tmp_Lis_Checkresult（检验数据）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | inpatientno | inpatientno | varchar2 60 | 1 |  |  |  |
| 3 | Outpatient_no | Outpatientno | varchar2 20 | 1 |  |  |  |
| 4 | CName | CName | varchar2 100 | 1 |  |  |  |
| 5 | ItemNo | ItemNo | varchar2 10 | 1 |  |  |  |
| 6 | ItemName | ItemName | varchar2 200 | 1 |  |  |  |
| 7 | ReportValue | ReportValue | varchar2 1050 | 1 |  |  |  |
| 8 | Unit | Unit | varchar2 10 | 1 |  |  |  |
| 9 | RefRange | RefRange | varchar2 400 | 1 |  |  |  |
| 10 | ReceiveDate | ReceiveDate | varchar2 51 | 1 |  |  |  |
| 11 | ItemTime | ItemTime | varchar2 51 | 1 |  |  |  |
| 12 | Checkop | CheckOp | varchar2 50 | 1 |  |  |  |
| 13 | tmh | tmh | varchar2 20 | 1 |  |  |  |

### tmp_mz_to_zy（门诊住院关联表）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | zy_patient_id | zy_patient_id | varchar2 12 | 1 |  |  |  |

### Unit（单位）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | name | 单位 | varchar2 255 | 1 |  |  |  |
| 3 | code | 编码 | varchar2 255 | 1 |  |  |  |
| 4 | helpCode | 拼音码 | varchar2 255 | 1 |  |  |  |
| 5 | otherHelpCode | 五笔码 | varchar2 255 | 1 |  |  |  |
| 6 | gbCode | 数字码 | varchar2 255 | 1 |  |  |  |

### WorkStation（工作站）

| 序号 | 字段名称 | 中文名称 | 数据类型 | 数据长度 | 小数位 | 是否可空 | 外键 |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 2 | computer | 计算机名 | varchar2 255 | 1 |  |  |  |
| 3 | name | 工作站名 | varchar2 255 | 1 |  |  |  |
| 4 | ip | IP地址 | varchar2 255 |  |  |  |  |
| 5 | mac | Mac地址 | varchar2 255 | 1 |  |  |  |
| 6 | useStatus | 使用状态 | number 19 0 |  | FKE94C94C38835E71B |  |  |
| 7 | department | 使用科室 | number 19 0 |  | FKE94C94C363F193CF |  |  |
