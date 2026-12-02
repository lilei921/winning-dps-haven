# 修饰词新建需求清单 — 康复医学专业_14

> **批次**：康复医学专业_14
> **对齐标准**：《业务域编码字典.md》V2.13 → §7.2 业务限定修饰词
> **生成日期**：2026-05-11

## 已有修饰词（无需新建）

| 后缀 | 含义 | 字典版本 |
| --- | --- | --- |
| `_STROKE` | 脑卒中 | V2.9+ |
| `_SCI` | 脊髓损伤 | V2.9+ |
| `_TKA` | 关节置换术后 | V2.9+ |
| `_MD` | 执业医师 | V5.0+（派生清单） |

## 需要新建的修饰词

| 序号 | 后缀 | 含义 | 说明 | 引用指标编码示例 |
| --- | --- | --- | --- | --- |
| 1 | `_RHB` | 康复医学科 | 科室维度筛选，限定出院科室/所属科室为康复医学科 | IP_WDI_ADM_BED_S_DCNT_RHB |
| 2 | `_THPT` | 康复治疗师 | 人员类别筛选，限定为专门从事康复治疗工作的治疗师 | HR_HCM_MGT_DOC_S_DCNT_RHB_THPT |
| 3 | `_ERH` | 早期康复介入 | 事件限定，规定时间窗内首次接受康复诊疗 | IP_WDO_DIS_PAT_CNT_STROKE_ERH |
| 4 | `_ADLI` | ADL改善 | 结局限定，出院ADL评分高于入院ADL评分 | IP_WDO_DIS_PAT_CNT_RHB_ADLI |
| 5 | `_MOTOR` | 运动功能评定 | 干预限定，住院期间进行运动功能评定 | IP_WDO_DIS_PAT_CNT_RHB_STROKE_MOTOR |
| 6 | `_SPEECH` | 言语功能评定 | 干预限定，住院期间进行言语功能评定 | IP_WDO_DIS_PAT_CNT_RHB_STROKE_SPEECH |
| 7 | `_SWALL` | 吞咽功能评定 | 干预限定，住院期间进行吞咽功能评定 | IP_WDO_DIS_PAT_CNT_RHB_STROKE_SWALL |
| 8 | `_NEURO` | 神经功能评定 | 干预限定，住院期间进行NLI和AIS评定 | IP_WDO_DIS_PAT_CNT_RHB_SCI_NEURO |
| 9 | `_FUNCT` | 术后功能评定 | 干预限定，住院期间进行术后功能评定 | IP_WDO_DIS_PAT_CNT_RHB_TKA_FUNCT |
| 10 | `_IV` | 静脉输液 | 干预限定，住院期间接受静脉输液治疗 | IP_WDO_DIS_PAT_CNT_RHB_IV |
| 11 | `_SHPN` | 肩痛 | 事件限定，住院期间发生肩痛 | IP_WDO_DIS_PAT_CNT_RHB_STROKE_SHPN |
| 12 | `_SHPV` | 肩痛预防 | 干预限定，进行脑卒中后肩痛预防措施 | IP_WDO_DIS_PAT_CNT_RHB_STROKE_SHPV |
| 13 | `_UTI` | 泌尿系感染 | 事件限定，住院期间发生泌尿系感染 | IP_WDO_DIS_PAT_CNT_RHB_SCI_UTI |
| 14 | `_NGB` | 神经源性膀胱 | 诊断限定，合并神经源性膀胱诊断 | IP_WDO_DIS_PAT_CNT_RHB_SCI_NGB |
| 15 | `_IC` | 间歇性导尿 | 干预限定，住院期间进行间歇性导尿 | IP_WDO_DIS_PAT_CNT_RHB_SCI_NGB_IC |
| 16 | `_VTE` | 静脉血栓栓塞症 | 事件限定，住院期间发生DVT或PE | IP_WDO_DIS_PAT_CNT_RHB_VTE |
| 17 | `_VTEP` | VTE规范预防 | 干预限定，进行VTE规范预防措施 | IP_WDO_DIS_PAT_CNT_RHB_VTEP |
