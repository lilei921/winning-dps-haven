# 表清单及字段含义、数据库表结构-朗伽病理

> 文档转换自: 表清单及字段含义、数据库表结构-朗伽病理.docx

表清单及字段涵义、数据库表结构及作业情况
T_JCXX（检查信息）
[T_BCBG]（补充报告）
[T_BLK_CS]（病例库参数）
[T_QCMX]取材明细
[T_JHP]（借还片）
[T_LK]（蜡块表）
[T_QP]（切片）
[T_XGYJ]修改意见
[T_KNHZ]科内会诊
[T_BGHJ]（报告痕迹）
[T_BDBG]（冰冻报告）
[T_TJYZ]特检医嘱
[T_TX]（图像）


## T_JCXX（检查信息）

| 字段名 | 中文名称 | 数据类型 | 可空 |
| --- | --- | --- | --- |
| F_BLK | 病例库名称 | VARCHAR（20） |  |
| F_BLH | 病理号 | VARCHAR（20） | 主键 |
| F_BRBH | 病人编号 | VARCHAR（40） | 就诊卡号 |
| F_SQXH | 申请序号 | VARCHAR（40） |  |
| F_YZID | 医嘱ID | VARCHAR（20） |  |
| F_YZXM | 医嘱项目 | VARCHAR（200） |  |
| F_STUDY_UID | STUDY_UID | VARCHAR（40） |  |
|  |  |  |  |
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

**共 102 个字段**
