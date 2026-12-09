# 朗伽病理源表结构

## T_JCXX（检查信息）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_BLK | 病例库名称 | VARCHAR（20） |  |
| F_BLH | 病理号 | VARCHAR（20） | 主键 |
| F_BRBH | 病人编号 | VARCHAR（40） | 就诊卡号 |
| F_SQXH | 申请序号 | VARCHAR（40） |  |
| F_YZID | 医嘱ID | VARCHAR（20） |  |
| F_YZXM | 医嘱项目 | VARCHAR（200） |  |
| F_STUDY_UID | STUDY_UID | VARCHAR（40） |  |
| F_XM | 姓名 | VARCHAR（20） |  |
| F_XB | 性别 | VARCHAR（4） | 男/女/其他 |
| F_NL | 年龄 | VARCHAR（8） | 岁/月/天/小时 |
| F_AGE | 年龄数字 | FLOAT |  |
| F_HY | 婚姻 | VARCHAR（4） |  |
| F_MZ | 民族 | VARCHAR（20） |  |
| F_ZY | 职业 | VARCHAR（20） | 农民,干部,退休,个体,工人,教师,学生,商人,驾驶员,军人,警察 |
| F_SFZH | 身份证号 | VARCHAR（20） |  |
| F_LXXX | 联系信息 | VARCHAR（200） | 包括地址，电话，邮编等 |
| F_BRLB | 病人类别 | VARCHAR（20） | 门诊，住院，体检,急诊，转院 |
| F_FB | 费别 | VARCHAR（20） | 医保，自费 |
| F_ZYH | 住院号 | VARCHAR（20） |  |
| F_MZH | 门诊号 | VARCHAR（20） |  |
| F_BQ | 病区 | VARCHAR（50） |  |
| F_SJKS | 送检单位 | VARCHAR（50） |  |
| F_CH | 床号 | VARCHAR（8） |  |
| F_SJDW | 送检单位 | VARCHAR（50） |  |
| F_SJYS | 送检医生 | VARCHAR（20） |  |
| F_SDRQ | 收到日期 | VARCHAR（20） |  |
| F_JSY | 接收员 | VARCHAR（20） |  |
| F_BBLX | 标本类型 | VARCHAR（20） |  |
| F_BBQK | 标本情况 | VARCHAR（50） | 满意/不满意 |
| F_JSYY | 拒收原因 | VARCHAR（100） |  |
| F_SF | 收费 | FLOAT |  |
| F_BBMC | 标本名称 | VARCHAR(50) |  |
| F_LCZD | 临床诊断 | VARCHAR(100) |  |
| F_LCZL | 临床资料 | VARCHAR（4000） | 包括临床病史，手术范围，标本采取部位 |
| F_RYSJ | 肉眼所见 | VARCHAR（2000） |  |
| F_QCYS | 取材医生 | VARCHAR（20） |  |
| F_QCRQ | 取材日期 | VARCHAR（20） |  |
| F_JLY | 记录员 | VARCHAR（20） |  |
| F_LKZS | 待包埋数 | INT |  |
| F_CKZS | 材块总数 | INT | 和取材的工作量有关 |
| F_FY | 附言 | VARCHAR（40） | 脱钙，保留，用完 |
| F_JXSJ | 镜下所见 | VARCHAR（2000） |  |
| F_BLZD | 病理诊断 | VARCHAR（2000） | 细胞学诊断 |
| F_TSJC | 特殊检查 | VARCHAR（300） |  |
| F_CZYJ | 初诊意见 | VARCHAR（1000） |  |
| F_XGYJ | 修改意见 | VARCHAR（500） |  |
| F_BGYS | 报告医生 | VARCHAR（20） |  |
| F_SHYS | 审核医生 | VARCHAR（20） |  |
| F_BGRQ | 报告日期 | VARCHAR（20） |  |
| F_ZDGJC | 诊断关键词 | VARCHAR（100） |  |
| F_YYX | 阴阳性 | VARCHAR（10） |  |
| F_WFBGYY | 未发报告原因 | VARCHAR（50） |  |
| F_BZ | 备注 | VARCHAR（50） |  |
| F_BGZT | 报告状态 | VARCHAR（10） | 已登记/已取材/已包埋/已制片/报告延期/已写报告/已审核 |
| F_SFCT | 是否采图 | VARCHAR（2） | "是","" |
| F_TXML | 图像目录 | VARCHAR（30） |  |
| F_SFDY | 是否打印 | VARCHAR（2） | "是","" |
| F_BGGS | 报告格式 | VARCHAR（50） |  |
| F_GDZT | 归档状态 | VARCHAR（10） | "已归档","" |
| F_KNHZ | 科内会诊 | INT | 0:不需要会诊，1：会诊进行中，2：结束复核 |
| F_ZJYJ | 专家意见 | VARCHAR（500） |  |
| F_WYYJ | 外院意见 | VARCHAR（500） |  |
| F_SFZT | 随访状态 | INT | 0:不需要随访，1：随访进行中，2：结束随访 |
| F_SFJG | 随访结果 | VARCHAR（1000） |  |
| F_JBBM_CN | 疾病编码（中文） | VARCHAR（1000） |  |
| F_JBBM_ENG | 疾病编码（E文） | VARCHAR（1000） |  |
| F_JBMC | 疾病名称（部位） | VARCHAR（500） |  |
| F_YBLH | 原病理号 | VARCHAR（20） |  |
| F_SJCL | 送检材料 | VARCHAR(100) | 切片号，蜡块号 |
| F_YBLZD | 原病理诊断 | VARCHAR（500） |  |
| F_BGFSFS | 报告发送方式 | VARCHAR（20） | 自取/邮寄 |
| F_SCYS | 收藏医生 | VARCHAR（200） |  |
| F_SFFH | 是否符合 | VARCHAR（2） | 临床和病理；原诊断和会诊结果 |
| F_BD_SFFH | 冰冻是否符合 |  |  |
| F_BY1 | 备用1 | VARCHAR（50） |  |
| F_BY2 | 备用2 | VARCHAR（50） |  |
| F_QSB_DYZT | 签收本打印状态 | varchar(10) |  |
| F_BGWZ | 报告位置 | varchar(100) |  |
| F_BGWZ_QRSJ | 报告位置的确认时间 | varchar(50) |  |
| F_BGWZ_QRCZY | 报告位置的确认操作员 | varchar(20) |  |
| F_BBWZ | 标本位置 | varchar(50) |  |
| F_LKWZ | 蜡块位置 | varchar(50) |  |
| F_QPWZ | 切片位置 | varchar(50) |  |
| F_GDCZY | 归档操作员 | varchar(20) |  |
| F_GDSJ | 归档时间 | varchar(50) |  |
| F_GDBZ | 归档备注 | varchar(50) |  |
| F_ZPZT | 制片状态 | varchar(10) | 用于细胞学打标签用 |
| F_MCYJ | 末次月经 | varchar(20) |  |
| F_SFJJ | 是否绝经 | varchar(5) |  |
| F_TBSID | 结构化报告ID | int |  |
| F_TBSMC | 结构化报告名称 | varchar(50) |  |
| F_SPARE1 | 复片状态 | varchar(50) | "1":申请复片;"2":复片结束 |
| F_SPARE2 | 复片医生 | varchar(50) |  |
| F_SPARE3 | 评价医生 | varchar(50) |  |
| F_SPARE4 | 复片结果 | varchar(50) | “符合”，“基本符合”，“不符合” |
| F_SPARE5 | 审核时间 | varchar(50) |  |
| F_SPARE6 | 复片申请时间 | varchar(200) |  |
| F_SPARE7 | 报告到期时间 | varchar(200) |  |
| F_SPARE8 |  | varchar(200) |  |
| F_SPARE9 |  | varchar(500) |  |
| F_SPARE10 | 结构化报告中的备注 | varchar(500) |  |

**共 101 个字段**

## T_BCBG（补充报告）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int]IDENTITY(1,1)NOTNULL, | 递增+1 | 递增+1 |
| F_BLH | [varchar](20) | 病理号 | 病理号 |
| F_BC_BGXH | [int] | 序号 | 序号 |
| F_BC_BGYS | [varchar](20) | 补充报告的报告医生 | 补充报告的报告医生 |
| F_BC_SHYS | [varchar](20) | 补充报告的审核医生 | 补充报告的审核医生 |
| F_BC_BGRQ | [varchar](20) | 补充报告的报告日期 | 补充报告的报告日期 |
| F_BCZD | [varchar](500) | 补充诊断 | 补充诊断 |
| F_BC_BGZT | [varchar](10) | 补充报告的报告状态 | 补充报告的报告状态 |

**共 8 个字段**

## T_BLK_CS（病例库参数）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_BLKMC | [varchar](20) | 病例库名称 | 病例库名称 |
| F_BGGS | [varchar](20) | 默认的报告格式 | 默认的报告格式 |
| F_TABID | [varchar](20) | 默认TAB的ID | 默认TAB的ID |
| F_BBLC_FL | [varchar](20) | 常用词分类 | 常用词分类 |
| F_BSM | [varchar](10) | 标识码 | 标识码 |
| F_BLHMC | [varchar](20) | 病理号名称 | 病理号名称 |
| F_SF | [int] | 默认收费金额 | 默认收费金额 |
| F_ZPS | [int] | 默认制片数 | 默认制片数 |
| F_TBSID | [int] | TBS报告的ID | TBS报告的ID |
| F_TBSMC | [varchar] | TBS报告的名称 | TBS报告的名称 |
| F_DJBGS | [varchar](50) | 登记本格式 | 登记本格式 |

**共 11 个字段**

## T_QCMX（取材明细）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int] |  |  |
| F_PXID | [int] | 排序号 | 排序号 |
| F_BLH | [varchar](20) | 病理号 | 病理号 |
| F_RWLY | [varchar](10) | 任务来源 | 任务来源 |
| F_QCXH | [varchar](10) | 取材序号 | 取材序号 |
| F_ZZMC | [varchar](20) | 组织名称 | 组织名称 |
| F_CKS | [varchar](20) | 材块数 | 材块数 |
| F_QCYS | [varchar](20) | 取材医生 | 取材医生 |
| F_QCRQ | [varchar](20) | 取材日期 | 取材日期 |
| F_BMZT | [varchar](10) | 包埋状态 | 包埋状态 |
| F_SM | [varchar](100) | 说明 | 说明 |
| F_BZ | [varchar](50) | 备注 | 备注 |
| F_SJZT | [varchar](50) | 上机状态 | 上机状态 |

**共 13 个字段**

## T_JHP（借还片）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int] IDENTITY (1, 1) NOT NULL , |  |  |
| F_BLH | [varchar] (200) | 病理号 | 病理号 |
| F_JHPBH | [varchar] (20) | 借还片编号 | 借还片编号 |
| F_XM | [varchar] (500) | 姓名 | 姓名 |
| F_BM | [varchar] (500) | 病名 | 病名 |
| F_JHP_QPSM | [varchar] (500) | 切片说明 | 切片说明 |
| F_JHP_QPTMH | [varchar] (500) | 切片条码号 | 切片条码号 |
| F_JHP_LKSM | [varchar] (500) | 蜡块说明 | 蜡块说明 |
| F_JHP_LKH | [varchar] (500) | 蜡块号 | 蜡块号 |
| F_YJ | [int] | 押金 | 押金 |
| F_JHPZT | [varchar] (30) | 借还片状态 | 借还片状态 |
| F_JCCZY | [varchar] (20) | 借出操作员 | 借出操作员 |
| F_JCSJ | [varchar] (30) | 借出时间 | 借出时间 |
| F_GHCZY | [varchar] (20) | 归还操作员 | 归还操作员 |
| F_GHSJ | [varchar] (30) | 归还时间 | 归还时间 |
| F_JHPLX | [varchar] (10) | 借还片类型 | 借还片类型 |
| F_JHPYY | [varchar] (50) | 借还片原因 | 借还片原因 |
| F_SFZH | [varchar] (30) | 身份证号 | 身份证号 |
| F_HZGX | [varchar] (30) | 患者关系 | 患者关系 |
| F_JYR | [varchar] (20) | 借阅人 | 借阅人 |
| F_LXXX | [varchar] (100) | 联系信息 | 联系信息 |
| F_BZ | [varchar] (50) | 备注 | 备注 |

**共 22 个字段**

## T_LK（蜡块表）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [F_ID] [int] IDENTITY (1, 1) NOT NULL , |  |  |
| F_BLH | [varchar] (20) | 病理号 | 病理号 |
| F_RWLY | [varchar] (20) | 任务来源 | 任务来源 |
| F_QCXH | [int] NULL , | 取材序号 | 取材序号 |
| F_LKH | [varchar] (30) | 蜡块号 | 蜡块号 |
| F_LKZT | [varchar] (10) | 蜡块状态 | 蜡块状态 |
| F_QPZT | [varchar] (10) | 切片状态 | 切片状态 |
| F_CZY | [varchar] (10) | 操作员 | 操作员 |
| F_BMSJ | [varchar] (20) | 包埋时间 | 包埋时间 |
| F_GDZT | [varchar] (30) | 归档状态 | 归档状态 |
| F_GDCZY | [varchar] (20) | 归档操作员 | 归档操作员 |
| F_GDSJ | [varchar] (30) | 归档时间 | 归档时间 |
| F_BZ | [varchar] (50) | 备注 | 备注 |

**共 13 个字段**

## T_QP（切片）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [F_ID] [int] IDENTITY (1, 1) NOT NULL , |  |  |
| F_BLH | [varchar] (20) | 病理号 | 病理号 |
| F_RWLY | [varchar] (20) | 任务来源 | 任务来源 |
| F_LKH | [varchar] (30) | 蜡块号 | 蜡块号 |
| F_YZH | [varchar] (100) | 医嘱号 | 医嘱号 |
| F_QPTMH | [varchar] (50) | 切片条码号 | 切片条码号 |
| F_QPXH | [int] NULL , | 切片序号 | 切片序号 |
| F_QPBH | [varchar] (50) | 切片编号 | 切片编号 |
| F_QPSM | [varchar] (50) | 切片说明 | 切片说明 |
| F_CZY | [varchar] (10) | 操作员 | 操作员 |
| F_QPSJ | [varchar] (20) | 切片时间 | 切片时间 |
| F_DYZT | [varchar] (2) | 打印状态 | 打印状态 |
| F_JGPJ | [varchar] (50) | 结果评价 | 结果评价 |
| F_PJR | [varchar] (20) | 评价人 | 评价人 |
| F_QPZT | [varchar] (10) | 切片状态 | 切片状态 |
| F_GDZT | [varchar] (50) | 归档状态 | 归档状态 |
| F_GDCZY | [varchar] (20) | 归档操作员 | 归档操作员 |
| F_GDSJ | [varchar] (30) | 归档时间 | 归档时间 |
| F_BZ | [varchar] (50) | 备注 | 备注 |
| F_QPTMH2 | [varchar] (10) | 切片条码号2 | 切片条码号2 |

**共 20 个字段**

## T_XGYJ（修改意见）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int] |  |  |
| F_BLH | [varchar](20) | 病理号 | 病理号 |
| F_XH | [int] | 序号 | 序号 |
| F_YSXM | [varchar](20) | 医生姓名 | 医生姓名 |
| F_XGSJ | [varchar](30) | 修改时间 | 修改时间 |
| F_XGYJ | [varchar](1000) | 修改意见 | 修改意见 |
| F_FPJG | [varchar](20) | 评价结果 | 评价结果 |
| F_PJYS | [varchar](20) | 评价医生 | 评价医生 |

**共 8 个字段**

## T_KNHZ（科内会诊）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int] |  |  |
| F_BLH | [varchar](20) | 病理号 | 病理号 |
| F_YSXM | [varchar](20) | 医生姓名 | 医生姓名 |
| F_RQ | [varchar](50) | 日期 | 日期 |
| F_YJ | [varchar](1000) | 意见 | 意见 |

**共 5 个字段**

## T_BGHJ（报告痕迹）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int]IDENTITY(1,1)NOTNULL, | 递增+1 | 递增+1 |
| F_BLH | [varchar](20) | 病理号 | 病理号 |
| F_RQ | [varchar](50) | 日期时间 | 日期时间 |
| F_CZY | [varchar](20) | 操作员 | 操作员 |
| F_WZ | [varchar](50) | 位置：计算机名 | 位置：计算机名 |
| F_DZ | [varchar](50) | 动作 | 动作 |
| F_NR | [varchar](2000) | 内容 | 内容 |
| F_EXEMC | [varchar](50) | QP，BM，BPS，RPT | QP，BM，BPS，RPT |
| F_CTMC | [varchar](50) | 窗体名称 | 窗体名称 |

**共 9 个字段**

## T_BDBG（冰冻报告）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int]IDENTITY(1,1)NOTNULL, | 递增+1 | 递增+1 |
| F_BLH | [varchar](20) | 病理号 | 病理号 |
| F_BD_BGXH | [int] | 序号 | 序号 |
| F_BD_BGYS | [varchar](30) | 冰冻报告的报告医生 | 冰冻报告的报告医生 |
| F_BD_SHYS | [varchar](20) | 冰冻报告的审核医生 | 冰冻报告的审核医生 |
| F_BD_BGRQ | [varchar](20) | 冰冻报告的报告日期 | 冰冻报告的报告日期 |
| F_BD_BGZT | [varchar](10) | 冰冻报告的报告状态 | 冰冻报告的报告状态 |
| F_BDZD | [varchar](200) | 冰冻诊断 | 冰冻诊断 |
| F_BD_ZPR | [varchar](20) | 冰冻制片人 | 冰冻制片人 |

**共 9 个字段**

## T_TJYZ（特检医嘱）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [int] |  |  |
| F_BLH | [varchar](20) | 病理号 | 病理号 |
| F_TJYZH | [varchar](30) | 特检医嘱号 | 特检医嘱号 |
| F_YZLX | [varchar](20) | 医嘱类型 | 医嘱类型 |
| F_LKH | [varchar](30) | 蜡块号 | 蜡块号 |
| F_BJW | [varchar](30) | 标记物 | 标记物 |
| F_SL | [int] | 数量 | 数量 |
| F_BX | [varchar](10) | 表型 | 表型 |
| F_QD | [varchar](20) | 轻度 | 轻度 |
| F_BZ | [varchar](30) | 备注 | 备注 |
| F_SQYS | [varchar](20) | 申请医生 | 申请医生 |
| F_SQSJ | [varchar](20) | 申请时间 | 申请时间 |
| F_YZZT | [varchar](10) | 医嘱状态 | 医嘱状态 |
| F_ZXSJ | [varchar](20) | 执行时间 | 执行时间 |
| F_ZXR | [varchar](20) | 执行人 | 执行人 |
| F_DKRH | [varchar](30) | 单科溶号 | 单科溶号 |
| F_LX | [varchar](20) | 类型 | 类型 |
| F_CJ | [varchar](20) | 厂家 | 厂家 |
| F_FF | [varchar](20) | 方法 | 方法 |

**共 19 个字段**

## T_TX（图像）

| 字段名 | 中文名称 | 数据类型 | 说明 |
| --- | --- | --- | --- |
| F_ID | [F_ID] [int] IDENTITY (1, 1) NOT NULL , |  |  |
| F_BLH | [varchar] (20) | 病理号 | 病理号 |
| F_TXM | [varchar] (40) | 图像名 | 图像名 |
| F_TXSM | [varchar] (50) | 图像说明 | 图像说明 |
| F_SFDY | [int] NOT NULL , | 是否打印 | 是否打印 |
| F_TXLB | [varchar] (20) | 图像类别 | 图像类别 |

**共 6 个字段**
