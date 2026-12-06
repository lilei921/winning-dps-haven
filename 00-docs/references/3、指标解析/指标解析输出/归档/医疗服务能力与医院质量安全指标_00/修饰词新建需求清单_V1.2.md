# 修饰词新建需求清单

> **来源**: 医疗服务能力与医院质量安全指标_00 批次解析
> **需求数量**: 92 个
> **落地位置**: 《修饰词字典-专科扩展附录.md》§48 医院综合质量安全（DRG/绩效考核）（V1.2 补登）
> **评审状态**: 88 条 `待评审`；4 条标注 `主字典已收录`（_DRG / _DEATH / _NEO / _ICU / _HD 与主字典 §二 同义，建议新建指标编码优先复用主字典启用项）
> **业务归属规则**: 凡有业务域归属的修饰词必须填写「归属业务域 + 业务场景 + 业务活动」三列，且业务活动全院唯一；纯时间修饰类无业务属性则填 `/`

| # | 后缀代码 | 中文名 | 归属业务域 | 业务场景 | 业务活动 | 说明 |
|---|---|---|---|---|---|---|
| 1 | `_ICD10_4DIGIT` | ICD-10四位亚目 | MR | MRA | RCD | 出院主诊断按 ICD-10 四位亚目编码 |
| 2 | `_ICD9CM3_4DIGIT` | ICD-9-CM-3四位亚目 | SUR | IOP | OPR | 主手术操作按 ICD-9-CM-3 四位亚目编码 |
| 3 | `_DRG` | DRG入组 | QC | NQI | MON | 与主字典 §二 #16 同义 |
| 4 | `_ELOS` | DRG标杆住院日 | QC | NQI | MON | DRG 病组标杆住院日数 |
| 5 | `_ECOST` | DRG标杆费用 | QC | NQI | MON | DRG 病组标杆费用 |
| 6 | `_AIS_REPERFUSE` | 急性脑梗死+再灌注 | EM | IHR | RSC | 静脉溶栓 / 血管内再灌注 |
| 7 | `_AIS_6H` | 急性脑梗死+发病6h内 | EM | IHR | RSC | 发病 6 h 内到院 |
| 8 | `_TUMOR_TNM` | 肿瘤TNM分期 | IP | WDO | DIS | 已完成 TNM 分期记录 |
| 9 | `_TUMOR` | 肿瘤 | IP | WDO | DIS | 出院主诊断为肿瘤（ICD-10 C00-D48） |
| 10 | `_VTE_ASSESS` | VTE风险评估 | IP | WDO | DIS | 住院期间完成 VTE 风险评估 |
| 11 | `_VTE_PREVENT` | VTE恰当预防 | IP | WDO | DIS | 高中危患者接受恰当预防 |
| 12 | `_VTE_HIGHRISK` | VTE高中危 | IP | WDO | DIS | VTE 风险评估为高/中危 |
| 13 | `_SEPSIS3H_BUNDLE` | 感染性休克3h-bundle | IP | WDT | WRN | 3h 集束化治疗依从 |
| 14 | `_SEPSIS3H` | 感染性休克3h | IP | WDT | WRN | 识别后 3h 窗口 |
| 15 | `_SEPSIS6H_BUNDLE` | 感染性休克6h-bundle | IP | WDT | WRN | 6h 集束化治疗依从 |
| 16 | `_SEPSIS6H` | 感染性休克6h | IP | WDT | WRN | 识别后 6h 窗口 |
| 17 | `_IV_USE` | 静脉输液使用 | IP | WDO | DIS | 住院期间使用静脉输液 |
| 18 | `_SURG4_MDT` | 四级手术MDT | IP | WDO | DIS | 四级手术患者完成 MDT |
| 19 | `_SURG4` | 四级手术 | IP | WDO | DIS | 接受四级手术 |
| 20 | `_KEY_RECORD` | 关键诊疗记录完整 | IP | WDO | DIS | 关键诊疗记录齐全 |
| 21 | `_REOP48H` | 术后48h非预期再手术 | IP | WDO | DIS | 术后 48h 内非预期再手术 |
| 22 | `_SURG` | 手术 | IP | WDO | DIS | 本次住院接受任何手术 |
| 23 | `_REOP31D` | 术后31天非预期再手术 | IP | WDO | DIS | 术后 31 天内非预期再手术 |
| 24 | `_MUTUAL_RECOG` | 互认采纳 | EXM | IEX | RPT | 检查检验互认且本次诊疗采纳 |
| 25 | `_MUTUAL_SCOPE` | 互认范围 | EXM | IEX | RPT | 属于互认范围项目（分母） |
| 26 | `_DEATH` | 住院死亡 | IP | WDO | DIS | 与主字典 §二 #21 `_DTH` 同义 |
| 27 | `_NEO_DEATH` | 新生儿死亡 | IP | WDO | DIS | 新生儿在院死亡 |
| 28 | `_NEO` | 新生儿 | IP | WDO | DIS | 与主字典 §二 #35 同义 |
| 29 | `_SURG_DEATH` | 手术患者死亡 | IP | WDO | DIS | 接受手术后在院死亡 |
| 30 | `_READMIT31D` | 31天非预期再住院 | IP | WDO | DIS | 出院后 31 天内非预期再入院 |
| 31 | `_ALIVE` | 非死亡 | IP | WDO | DIS | 出院方式 ≠ 死亡（用于 DRG 低风险死亡分母对偶） |
| 32 | `_DRG_LOWRISK_DEATH` | DRG低风险组死亡 | QC | NQI | MON | DRG 低风险组在院死亡 |
| 33 | `_DRG_LOWRISK` | DRG低风险组 | QC | NQI | MON | DRG 病组风险分级=低风险 |
| 34 | `_PE` | 术后肺栓塞 | IP | WDO | DIS | AHRQ-PSI |
| 35 | `_DVT` | 术后深静脉血栓 | IP | WDO | DIS | AHRQ-PSI |
| 36 | `_SEPSIS` | 术后脓毒症 | IP | WDO | DIS | AHRQ-PSI |
| 37 | `_HEMOR` | 术后出血或血肿 | IP | WDO | DIS | AHRQ-PSI |
| 38 | `_DEHISC` | 术后伤口裂开 | IP | WDO | DIS | AHRQ-PSI |
| 39 | `_SUDDEN` | 术后猝死 | IP | WDO | DIS | AHRQ-PSI |
| 40 | `_RESPFAIL` | 术后呼吸衰竭 | IP | WDO | DIS | AHRQ-PSI |
| 41 | `_METAB` | 术后生理/代谢紊乱 | IP | WDO | DIS | AHRQ-PSI |
| 42 | `_SSINFECT` | 手术/操作相关感染 | IP | WDO | DIS | AHRQ-PSI SSI / 操作部位感染 |
| 43 | `_FRGN` | 术中异物遗留 | IP | WDO | DIS | AHRQ-PSI |
| 44 | `_ANESCOMP` | 麻醉并发症 | IP | WDO | DIS | AHRQ-PSI |
| 45 | `_PULM` | 术后肺部感染与肺机能不全 | IP | WDO | DIS | AHRQ-PSI |
| 46 | `_PUNCT` | 术中意外穿刺伤或撕裂伤 | IP | WDO | DIS | AHRQ-PSI |
| 47 | `_AKI` | 术后急性肾衰竭 | IP | WDO | DIS | AHRQ-PSI |
| 48 | `_DIGESTCOMP` | 消化系统术后并发症 | IP | WDO | DIS | 消化系统手术后并发症 |
| 49 | `_CIRCCOMP` | 循环系统术后并发症 | IP | WDO | DIS | 循环系统手术后并发症 |
| 50 | `_NEUROCOMP` | 神经系统术后并发症 | IP | WDO | DIS | 神经系统手术后并发症 |
| 51 | `_EYECOMP` | 眼和附器术后并发症 | IP | WDO | DIS | 眼科手术后并发症 |
| 52 | `_EARCOMP` | 耳和乳突术后并发症 | IP | WDO | DIS | 耳鼻喉手术后并发症 |
| 53 | `_MUSCCOMP` | 肌肉骨骼系统术后并发症 | IP | WDO | DIS | 骨科手术后并发症 |
| 54 | `_UROCOMP` | 泌尿生殖系统术后并发症 | IP | WDO | DIS | 泌尿生殖系统手术后并发症 |
| 55 | `_ORALCOMP` | 口腔术后并发症 | IP | WDO | DIS | 口腔颌面手术后并发症 |
| 56 | `_IMPLCOMP` | 植入物并发症(不含脓毒症) | IP | WDO | DIS | 植入物相关并发症 |
| 57 | `_CVIMPLCOMP` | 心脏和血管植入物并发症 | IP | WDO | DIS | 心脏 / 血管植入物相关并发症 |
| 58 | `_GUIMPLCOMP` | 泌尿生殖道植入物并发症 | IP | WDO | DIS | 泌尿生殖道植入物相关并发症 |
| 59 | `_ORTIMPLCOMP` | 骨科植入物并发症 | IP | WDO | DIS | 骨科植入物相关并发症 |
| 60 | `_OTHIMPLCOMP` | 其他植入物并发症 | IP | WDO | DIS | 其他植入物相关并发症 |
| 61 | `_TXCOMP` | 移植并发症 | IP | WDO | DIS | 器官移植相关并发症 |
| 62 | `_RAIMPLCOMP` | 再植和截肢并发症 | IP | WDO | DIS | 再植 / 截肢相关并发症 |
| 63 | `_OTHSURGCOMP` | 介入与手术后其他并发症 | IP | WDO | DIS | 未细分的介入及手术并发症 |
| 64 | `_NEOTRAUMA` | 新生儿产伤 | IP | WDO | DIS | AHRQ-PSI 17 类 |
| 65 | `_LIVEBIRTH` | 活产儿 | IP | WDO | DIS | 活产儿（生命体征定义） |
| 66 | `_VAGDELCOMP` | 阴道分娩产褥期并发症 | IP | WDO | DIS | 阴道分娩产褥期并发症 |
| 67 | `_VAGDEL` | 阴道分娩 | IP | WDO | DIS | 经阴道分娩（与 §99 麻醉_06 同名同义） |
| 68 | `_CSDELCOMP` | 剖宫产分娩产褥期并发症 | IP | WDO | DIS | 剖宫产分娩产褥期并发症 |
| 69 | `_CSDEL` | 剖宫产分娩 | IP | WDO | DIS | 剖宫产分娩 |
| 70 | `_PRESSINJ` | 院内压力性损伤 | IP | WDO | DIS | 住院期间发生压疮 |
| 71 | `_INFUSRXN` | 输注反应 | IP | WDO | DIS | 静脉输注后输注反应 |
| 72 | `_INFUSION` | 接受输注 | IP | WDO | DIS | 接受静脉输注（分母锚点） |
| 73 | `_TRFUSRXN` | 输血反应 | IP | WDO | DIS | 输血后输血反应 |
| 74 | `_TRANSFUSION` | 接受输血 | IP | WDO | DIS | 接受输血（分母锚点） |
| 75 | `_IATROPTX` | 医源性气胸 | IP | WDO | DIS | AHRQ-PSI |
| 76 | `_FALLHIP` | 跌倒/坠床致髋部骨折 | IP | WDO | DIS | 跌倒 / 坠床致髋部骨折 |
| 77 | `_ICU_VAP` | ICU+ICU呼吸机相关性肺炎 | IP | WDO | DIS | VAP（与 §99 重症医学_03 同源） |
| 78 | `_ICU` | ICU | IP | WDO | DIS | 与主字典 §二 #15 同义 |
| 79 | `_ICU_CLABSI` | ICU+ICU血管导管相关性感染 | IP | WDO | DIS | CLABSI |
| 80 | `_ICU_CVC` | ICU+血管导管 | IP | WDO | DIS | 使用中心静脉导管（分母锚点） |
| 81 | `_ICU_CAUTI` | ICU+ICU导尿管相关性尿路感染 | IP | WDO | DIS | CAUTI |
| 82 | `_ICU_UC` | ICU+导尿管 | IP | WDO | DIS | 使用导尿管（分母锚点） |
| 83 | `_DRUGAE` | 临床用药有害效应 | IP | WDO | DIS | AHRQ-PSI 临床用药 ADR 总类 |
| 84 | `_ABXAE` | 抗菌药物有害效应 | IP | WDO | DIS | 抗菌药物 ADR |
| 85 | `_DMAE` | 降血糖药物有害效应 | IP | WDO | DIS | 含低血糖事件 |
| 86 | `_CHEMOAE` | 抗肿瘤药物有害效应 | IP | WDO | DIS | 抗肿瘤药物 ADR |
| 87 | `_ACOAGAE` | 抗凝剂有害效应 | IP | WDO | DIS | 含出血事件 |
| 88 | `_ANALAE` | 镇痛药和解热药有害效应 | IP | WDO | DIS | 镇痛/解热药 ADR |
| 89 | `_CVDAE` | 心血管系统用药有害效应 | IP | WDO | DIS | 心血管用药 ADR |
| 90 | `_CONTAE` | X线造影剂有害效应 | IP | WDO | DIS | 碘对比剂反应 |
| 91 | `_HDCOMP` | 血液透析并发症 | IP | WDO | DIS | 血液透析期间并发症 |
| 92 | `_HD` | 血液透析 | IP | WDO | DIS | 与主字典 §二 #39 同义 |
