# 宫颈癌（手术治疗）指标解析校验报告

**生成时间**：2026-05-19
**标准版本**：指标解析标准 V1.2.30
**输入文件**：宫颈癌（手术治疗）指标清单.csv（3来源77条发文指标）

## 一、总体统计

| 项目 | 数量 |
| --- | --- |
| 输出总行数 | 223 |
| 复合指标 | 74 |
| 派生指标 | 149 |
| 标签需求 | 67 |
| 修饰词新建 | 77 |
| G1-字典缺失 | 223 |
| G4-冲突 | 0 |

## 二、来源分布

| 来源 | 复合指标数 | 说明 |
| --- | --- | --- |
| 上海市三级妇产医院评审标准 | 19 | |
| 长三角妇幼质控 | 16 | |
| 宫颈癌COC平台指标 | 39 | 含1条改为派生（术后治疗方案），已删除2条无公式指标 |

## 三、处理说明

### 3.1 术后治疗方案
- **原状态**：无分子/分母公式
- **处理**：改为派生指标 `D_IP_WDO_DIS_PAT_CNT_CC_SURG_POSTTX`（宫颈癌手术患者术后治疗方案人次）
- **分析维度**：新增「术后治疗方式」维度
- **维度取值**：定期随访/盆腔外照射/近距离放疗/延伸野放疗/同步放化疗/化疗/基因检测/遗传咨询/靶向治疗/免疫治疗/临床试验/内分泌治疗

### 3.2 已删除指标
- 宫颈癌患者放疗记录规范率（无计算公式定义）
- 宫颈癌放疗患者近期严重并发症发生率（无计算公式定义）

## 四、跨源指标统一情况

以下 **18** 个指标在多个来源中出现，已统一指标编码和中文名称：

| 统一指标编码 | 统一中文名 | 涉及来源 |
| --- | --- | --- |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_IND` | 手术指征符合率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_SRCD` | 手术记录规范率 | COC, 上海, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_ABXN` | 抗菌药物使用规范率 | COC, 上海, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_FERT_COM` | 保留生育功能医患沟通率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_PEDU` | 术后随访宣教率 | COC, 上海, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_COMP` | 手术并发症发生率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_FUP5Y_NORM` | 术后长期随访率 | COC, 上海, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_MGNEG` | 切缘阴性率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_LT2B_UPGRD` | 术后分期升级率 | COC, 上海, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_RECUR2Y` | 术后2年内复发率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_FIRST_FIGO` | 宫颈癌患者首次治疗前临床FIGO分期诊断率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_FIRST_FIGOEV` | 宫颈癌患者首次治疗前临床FIGO分期检查评估策略符合率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_FIRST_PATH` | 宫颈癌患者首次治疗前病理学诊断率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_ERLY_RH_LN` | 早期宫颈癌根治性手术治疗患者淋巴结切除率 | COC, 上海 |
| `RATE_IP_WDO_DIS_PAT_CC_RT_QUAL` | 医师资质 | COC, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_MDT_DONE` | 疑难患者MDT治疗率 | COC, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_SURG_PATHRPT` | 病理报告规范率 | COC, 长三角 |
| `RATE_IP_WDO_DIS_PAT_CC_PT1B1N0_RADCHM` | 辅助放化疗率 | COC, 长三角 |

## 五、L0-L5 校验结果

| 校验层 | 结果 | 说明 |
| --- | --- | --- |
| L0 级联结构 | ✓ 通过 | 复合行业务字段自动置空 |
| L1 字段格式 | ✓ 通过 | 编码5段式+三段式筛选+输入覆盖 |
| L2 字典匹配 | 223 G1 | 修饰词后缀待新建 |
| L3 语义一致 | ✓ 通过 | 同编码行一致+编码↔名称绑定 |
| L4 血缘校验 | ✓ 通过 | 分子标签⊇分母标签 |
| L5 跨产物 | ✓ 通过 | 67标签全覆盖 |

## 六、待确认事项

1. 所有新增修饰词后缀待业务域编码字典审批后正式入库
2. COC来源部分指标与上海/长三角来源口径存在细微差异，已统一编码，差异保留在原文字段中
3. 「术后治疗方式」维度需新建数据字典 `DICT_POSTTX_TYPE`