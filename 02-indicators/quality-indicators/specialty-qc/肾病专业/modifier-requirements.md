# 肾病专业 修饰词新建需求清单（合并版）

> 本文件由 IgA肾病、血液透析、腹膜透析 三个子专业修饰词需求合并生成。
> 合并时间：2026-05-14

---

## 一、IgA肾病

# 修饰词新建需求清单 — 肾病专业-IgA肾病

> 生成时间：2026-05-12  
> 适用标准：指标解析标准 V1.2  
> 来源：肾病专业指标清单_IgA肾病.csv（10项指标）

## 修饰词后缀一览

| 序号 | 修饰词后缀 | 中文名称 | 来源指标编码 | 说明 |
|------|-----------|----------|-------------|------|
| 1 | `_IGA` | IgA肾病 | IP_WDO_DIS_PAT_CNT_IGA | 基础人群筛选：ICD-10主诊断N02.2 |
| 2 | `_IGA_BIOPSY` | IgA肾病+肾活检 | IP_WDO_DIS_PAT_CNT_IGA_BIOPSY | 叠加ICD-9-CM-3手术操作55.23 |
| 3 | `_IGA_PREOP` | IgA肾病+术前检查完成 | IP_WDO_DIS_PAT_CNT_IGA_PREOP | 叠加TAG:术前检查完成标志 |
| 4 | `_IGA_STAINED` | IgA肾病+完成染色 | IP_WDO_DIS_PAT_CNT_IGA_STAINED | 叠加TAG:完成染色标志 |
| 5 | `_IGA_STAIN` | IgA肾病+规范染色完成 | IP_WDO_DIS_PAT_CNT_IGA_STAIN | 叠加TAG:规范染色完成标志 |
| 6 | `_IGA_PATHDIAG` | IgA肾病+病理诊断完成 | IP_WDO_DIS_PAT_CNT_IGA_PATHDIAG | 叠加TAG:病理诊断完成标志 |
| 7 | `_IGA_PATHTYPE` | IgA肾病+病理分型完成 | IP_WDO_DIS_PAT_CNT_IGA_PATHTYPE | 叠加TAG:病理分型诊断完成标志 |
| 8 | `_IGA_RASIND` | IgA肾病+RAS阻断剂适用 | IP_WDO_DIS_PAT_CNT_IGA_RASIND | 叠加TAG:RAS阻断剂适用标志 |
| 9 | `_IGA_RAS` | IgA肾病+使用RAS阻断剂 | IP_WDO_DIS_PAT_CNT_IGA_RAS | 叠加TAG:使用RAS阻断剂标志 |
| 10 | `_IGA_FUP` | IgA肾病+随访完成 | IP_IFW_VST_PAT_CNT_IGA_FUP | 基于随访完成原子，叠加TAG:随访完成标志 |
| 11 | `_IGA_BPCTRL` | IgA肾病+血压达标 | IP_IFW_VST_PAT_CNT_IGA_BPCTRL | 叠加TAG:血压控制达标标志 |
| 12 | `_IGA_CRDET` | IgA肾病+肌酐倍增 | IP_IFW_VST_PAT_CNT_IGA_CRDET | 叠加TAG:肾功能恶化标志 |
| 13 | `_IGA_UPLT1G` | IgA肾病+尿蛋白达标 | IP_IFW_VST_PAT_CNT_IGA_UPLT1G | 叠加TAG:尿蛋白控制达标标志 |
| 14 | `_IGA_BXCOMPL` | IgA肾病+肾活检严重并发症 | IP_WDO_DIS_PAT_CNT_IGA_BXCOMPL | 叠加TAG:肾活检严重并发症标志 |
| 15 | `_IGA_IMMUNOSUPP` | IgA肾病+使用激素免疫抑制剂 | IP_WDO_DIS_PAT_CNT_IGA_IMMUNOSUPP | 叠加TAG:使用激素或免疫抑制剂标志 |
| 16 | `_IGA_ISCOMPL` | IgA肾病+激素免疫抑制剂严重并发症 | IP_WDO_DIS_PAT_CNT_IGA_ISCOMPL | 叠加TAG:激素免疫抑制剂严重并发症标志 |

## 命名规则说明

- 所有修饰词后缀均以 `_IGA` 开头，表示该修饰词属于 IgA 肾病专项
- 后续叠加段使用缩写表达附加条件的业务语义
- 修饰词层次结构：`_IGA` → `_IGA_BIOPSY` → `_IGA_PREOP`（逐层叠加筛选条件）

## 涉及的原子指标

| 原子指标编码 | 原子指标名称 | 对应修饰词 |
|-------------|-------------|-----------|
| IP_WDO_DIS_PAT_CNT | 出院人次 | `_IGA`, `_IGA_BIOPSY`, `_IGA_PREOP`, `_IGA_STAINED`, `_IGA_STAIN`, `_IGA_PATHDIAG`, `_IGA_PATHTYPE`, `_IGA_RASIND`, `_IGA_RAS`, `_IGA_BXCOMPL`, `_IGA_IMMUNOSUPP`, `_IGA_ISCOMPL` |
| IP_IFW_VST_PAT_CNT | 出院随访完成人次 | `_IGA_FUP`, `_IGA_BPCTRL`, `_IGA_CRDET`, `_IGA_UPLT1G` |

---

## 二、血液透析

# 修饰词新建需求清单

> 批次号: HD_2026_001  
> 生成时间: 2026-05-12  
> 来源专业: 肾病专业-血液透析  
> 未命中修饰词总数: 22 个

---

## 1. 需新建的修饰词后缀

| 序号 | 后缀代码（建议） | 含义（建议中文名） | 后缀分类 | 来源发文指标 | 引用指标编码 | 引用次数 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | _HD_STERILE_PASS | 血液透析+消毒合格 | 环境监测 | 血液透析治疗室消毒合格率 | THR_HDT_AUD_ITM_CNT_HD_STERILE_PASS | 1 |
| 2 | _HD_STERILE_TOTAL | 血液透析+消毒应检总数 | 环境监测 | 血液透析治疗室消毒合格率 | THR_HDT_AUD_ITM_CNT_HD_STERILE_TOTAL | 1 |
| 3 | _HD_WATER_PASS | 血液透析+用水检验合格 | 环境监测 | 透析用水生物污染检验合格率 | THR_HDT_AUD_ITM_CNT_HD_WATER_PASS | 1 |
| 4 | _HD_WATER_TOTAL | 血液透析+用水应检总数 | 环境监测 | 透析用水生物污染检验合格率 | THR_HDT_AUD_ITM_CNT_HD_WATER_TOTAL | 1 |
| 5 | _HD_NEW | 血液透析新入 | 患者人群 | 新入血液透析患者血源性传染病标志物检验完成率 | THR_HDT_TRT_PAT_DCNT_HD_NEW | 1 |
| 6 | _HD_NEW_BBPTEST | 血液透析新入+血源性传染病检验完成 | 检验完成 | 新入血液透析患者血源性传染病标志物检验完成率 | THR_HDT_TRT_PAT_DCNT_HD_NEW_BBPTEST | 1 |
| 7 | _MHD_BBPTEST | 维持性血液透析+血源性传染病定时检验完成 | 检验完成 | 维持性血液透析患者血源性传染病标志物定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_BBPTEST | 1 |
| 8 | _MHD_HBHCV | 维持性血液透析+乙肝丙肝新发 | 疾病/感染事件 | 维持性血液透析患者的乙型肝炎和丙型肝炎发病率 | THR_HDT_TRT_PAT_DCNT_MHD_HBHCV | 1 |
| 9 | _MHD_KTVURR | 维持性血液透析+Kt/V和URR达标 | 临床达标 | 血液透析患者尿素清除指数（Kt/V）和尿素下降率（URR）控制率 | THR_HDT_TRT_PAT_DCNT_MHD_KTVURR | 1 |
| 10 | _MHD_B2M | 维持性血液透析+β2微球蛋白定时检验完成 | 检验完成 | 维持性血液透析患者β2微球蛋白定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_B2M | 1 |
| 11 | _MHD_IDWG | 维持性血液透析+透析间期体重增长控制达标 | 临床达标 | 血液透析患者透析间期体重增长控制率 | THR_HDT_TRT_PAT_DCNT_MHD_IDWG | 1 |
| 12 | _MHD_AVFLONG | 维持性血液透析+动静脉内瘘长期使用 | 血管通路 | 维持性血液透析患者的动静脉内瘘长期使用率 | THR_HDT_TRT_PAT_DCNT_MHD_AVFLONG | 1 |
| 13 | _MHD_CBC | 维持性血液透析+血常规定时检验完成 | 检验完成 | 维持性血液透析患者血常规定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_CBC | 1 |
| 14 | _MHD_BIOCHEM | 维持性血液透析+血液生化定时检验完成 | 检验完成 | 维持性血液透析患者血液生化定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_BIOCHEM | 1 |
| 15 | _MHD_IPTH | 维持性血液透析+iPTH定时检验完成 | 检验完成 | 维持性血液透析患者iPTH定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_IPTH | 1 |
| 16 | _MHD_FRTSAT | 维持性血液透析+铁蛋白转铁蛋白饱和度定时检验完成 | 检验完成 | 维持性血液透析患者的血清铁蛋白和转铁蛋白饱和度定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_FRTSAT | 1 |
| 17 | _MHD_PREALB | 维持性血液透析+血清前白蛋白定时检验完成 | 检验完成 | 维持性血液透析患者的血清前白蛋白定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_PREALB | 1 |
| 18 | _MHD_CRP | 维持性血液透析+CRP定时检验完成 | 检验完成 | 维持性血液透析患者的C反应蛋白（CRP）定时检验完成率 | THR_HDT_TRT_PAT_DCNT_MHD_CRP | 1 |
| 19 | _MHD_BPCTRL | 维持性血液透析+血压控制达标 | 临床达标 | 维持性血液透析患者高血压控制率 | THR_HDT_TRT_PAT_DCNT_MHD_BPCTRL | 1 |
| 20 | _MHD_HGBCTRL | 维持性血液透析+血红蛋白达标 | 临床达标 | 维持性血液透析患者肾性贫血控制率 | THR_HDT_TRT_PAT_DCNT_MHD_HGBCTRL | 1 |
| 21 | _MHD_CKDMBD | 维持性血液透析+CKD-MBD指标达标 | 临床达标 | 维持性血液透析患者CKD-MBD指标控制率 | THR_HDT_TRT_PAT_DCNT_MHD_CKDMBD | 1 |
| 22 | _MHD_ALBCTRL | 维持性血液透析+血清白蛋白达标 | 临床达标 | 维持性血液透析患者血清白蛋白控制率 | THR_HDT_TRT_PAT_DCNT_MHD_ALBCTRL | 1 |

## 2. 后缀分类建议

按《业务域编码字典 V2.10》§七的分类体系，建议将上述新建后缀归入以下分组：

| 分组 | 后缀列表 | 说明 |
| --- | --- | --- |
| 环境监测后缀 | _HD_STERILE_PASS, _HD_STERILE_TOTAL, _HD_WATER_PASS, _HD_WATER_TOTAL | 标识透析环境消毒/用水检测的合格与应检维度 |
| 患者人群后缀 | _HD_NEW | 标识新入血液透析患者亚群（与已有 _HD、_MHD 形成层次体系） |
| 检验完成后缀 | _HD_NEW_BBPTEST, _MHD_BBPTEST, _MHD_B2M, _MHD_CBC, _MHD_BIOCHEM, _MHD_IPTH, _MHD_FRTSAT, _MHD_PREALB, _MHD_CRP | 标识特定检验项目的定时完成状态 |
| 疾病/感染事件后缀 | _MHD_HBHCV | 标识乙型肝炎和丙型肝炎新发事件 |
| 临床达标后缀 | _MHD_KTVURR, _MHD_IDWG, _MHD_BPCTRL, _MHD_HGBCTRL, _MHD_CKDMBD, _MHD_ALBCTRL | 标识各类临床控制指标的达标状态 |
| 血管通路后缀 | _MHD_AVFLONG | 标识动静脉内瘘长期使用状态 |

## 3. 待确认事项

- **后缀层次关系**：`_HD` → `_HD_NEW` → `_HD_NEW_BBPTEST` 形成三级递进，建议在字典§七中明确层次关系
- **_MHD_* 系列命名规范**：建议统一为 `_MHD_<检验缩写>` 格式（检验完成类）和 `_MHD_<指标缩写>CTRL` 格式（临床达标类），需字典管理员确认缩写标准
- **环境监测后缀**：`_STERILE` 与 `_WATER` 为本批次首创的非患者维度后缀，建议评估是否需要拆分为独立命名空间

## 涉及的原子指标

| 原子指标编码 | 原子指标名称 | 对应修饰词 |
|-------------|-------------|-----------|
| THR_HDT_AUD_ITM_CNT | 透析质控检测次数 | `_HD_STERILE_PASS`, `_HD_STERILE_TOTAL`, `_HD_WATER_PASS`, `_HD_WATER_TOTAL` |
| THR_HDT_TRT_PAT_DCNT | 透析患者数 | `_HD_NEW`, `_HD_NEW_BBPTEST`, `_MHD_BBPTEST`, `_MHD_HBHCV`, `_MHD_KTVURR`, `_MHD_B2M`, `_MHD_IDWG`, `_MHD_AVFLONG`, `_MHD_CBC`, `_MHD_BIOCHEM`, `_MHD_IPTH`, `_MHD_FRTSAT`, `_MHD_PREALB`, `_MHD_CRP`, `_MHD_BPCTRL`, `_MHD_HGBCTRL`, `_MHD_CKDMBD`, `_MHD_ALBCTRL` |

---

## 三、腹膜透析

# 修饰词新建需求清单

> 批次号: 肾病专业_腹膜透析_01
> 生成时间: 2026-05-12 22:45:00
> 来源专业: 肾病专业
> 未命中修饰词总数: 13 个

---

## 1. 需新建的修饰词后缀

| 序号 | 后缀代码（建议） | 含义（建议中文名） | 后缀分类 | 来源发文指标 | 引用指标编码 | 引用次数 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | _DISQ | 消毒合格 | 质量达标后缀 | 腹膜透析治疗室消毒合格率 | THR_PDT_MON_MTH_CNT_DISQ | 1 |
| 2 | _TOTAL | 总数 | 通用后缀 | 腹膜透析治疗室消毒合格率 | THR_PDT_MON_MTH_CNT_TOTAL | 1 |
| 3 | _KTV | Kt/V及Ccr达标 | 临床达标后缀 | 腹膜透析患者Kt/V及总Ccr控制率 | THR_PDT_TRT_PAT_DCNT_KTV | 1 |
| 4 | _B2M | β2微球蛋白检验完成 | 检验完成后缀 | 腹膜透析患者β2微球蛋白定时检验完成率 | THR_PDT_TRT_PAT_DCNT_B2M | 1 |
| 5 | _PET | 腹膜平衡试验完成 | 检验完成后缀 | 腹膜透析患者腹膜平衡试验记录定时完成率 | THR_PDT_TRT_PAT_DCNT_PET | 1 |
| 6 | _EXIT | 退出 | 状态事件后缀 | 腹膜透析退出患者治疗时间 | THR_PDT_TRT_PAT_DCNT_EXIT / THR_PDT_TRT_PAT_DUR_EXIT | 2 |
| 7 | _CBC | 血常规检验完成 | 检验完成后缀 | 腹膜透析患者血常规定时检验完成率 | THR_PDT_TRT_PAT_DCNT_CBC | 1 |
| 8 | _BIO | 血液生化检验完成 | 检验完成后缀 | 腹膜透析患者血液生化定时检验完成率 | THR_PDT_TRT_PAT_DCNT_BIO | 1 |
| 9 | _IPTH | iPTH检验完成 | 检验完成后缀 | 腹膜透析患者iPTH定时检验完成率 | THR_PDT_TRT_PAT_DCNT_IPTH | 1 |
| 10 | _FER | 铁代谢检验完成 | 检验完成后缀 | 腹膜透析患者铁代谢定时检验完成率 | THR_PDT_TRT_PAT_DCNT_FER | 1 |
| 11 | _PALB | 血清前白蛋白检验完成 | 检验完成后缀 | 腹膜透析患者血清前白蛋白定时检验完成率 | THR_PDT_TRT_PAT_DCNT_PALB | 1 |
| 12 | _CRP | CRP检验完成 | 检验完成后缀 | 腹膜透析患者CRP定时检验完成率 | THR_PDT_TRT_PAT_DCNT_CRP | 1 |
| 13 | _BP | 血压达标 | 临床达标后缀 | 腹膜透析患者高血压控制率 | THR_PDT_TRT_PAT_DCNT_BP | 1 |
| 14 | _HGB | 血红蛋白达标 | 临床达标后缀 | 腹膜透析患者肾性贫血控制率 | THR_PDT_TRT_PAT_DCNT_HGB | 1 |
| 15 | _MBD | CKD-MBD达标 | 临床达标后缀 | 腹膜透析患者CKD-MBD指标控制率 | THR_PDT_TRT_PAT_DCNT_MBD | 1 |
| 16 | _ALB | 血清白蛋白达标 | 临床达标后缀 | 腹膜透析患者血清白蛋白控制率 | THR_PDT_TRT_PAT_DCNT_ALB | 1 |

## 2. 后缀分类建议

按《业务域编码字典 V2.10》§七 的分类体系，建议将上述新建后缀归入以下分组：

| 分组 | 后缀列表 | 说明 |
| --- | --- | --- |
| 检验完成后缀 | _B2M, _PET, _CBC, _BIO, _IPTH, _FER, _PALB, _CRP | 标识定时检验/检查完成状态 |
| 临床达标后缀 | _KTV, _BP, _HGB, _MBD, _ALB | 标识临床指标控制达标 |
| 质量达标后缀 | _DISQ | 标识环境/设施质量合格 |
| 状态事件后缀 | _EXIT | 标识患者退出等生命周期事件 |
| 通用后缀 | _TOTAL | 标识总数/全集（建议评估是否已有等价后缀） |

## 3. 待确认事项

- `_EXIT` 与现有字典中是否有等价后缀需确认（如 `_QUIT` / `_STOP`）
- `_TOTAL` 含义为"总数"，可能与现有字典中已有后缀语义重叠，需确认
- 检验完成类后缀数量较多（8个），建议评估是否可通过 TAG 条件复用同一后缀（如统一使用 `_LAB_DONE` + 具体检验项 TAG），减少后缀膨胀
- 临床达标类后缀建议统一命名风格，如 `_<指标缩写>_CTRL`（控制达标）
