# 修饰词新建需求清单

> 批次号: PS_20_20260428
> 生成时间: 2026-04-28 23:50:00
> 来源专业: 整形美容专业
> 未命中修饰词总数: 15 个

---

## 1. 需新建的修饰词后缀

| 序号 | 后缀代码（建议） | 含义（建议中文名） | 后缀分类 | 来源发文指标 | 引用指标编码 | 引用次数 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | _IC1 | I类切口 | 切口分类 | 整形美容手术I类切口围手术期预防性抗生素使用率 | D_SUR_IOP_OPR_PAT_CNT_IC1, D_SUR_IOP_OPR_PAT_CNT_IC1_ABX | 2 |
| 2 | _ABX | 围手术期预防性抗菌药物 | 药物使用限定 | 整形美容手术I类切口围手术期预防性抗生素使用率 | D_SUR_IOP_OPR_PAT_CNT_IC1_ABX | 1 |
| 3 | _PS | 整形美容 | 科室/专业限定 | 整形美容手术切口甲级愈合率 | D_SUR_IOP_OPR_PAT_CNT_PS, D_SUR_IOP_OPR_PAT_CNT_PS_GRA | 2 |
| 4 | _GRA | 切口甲级愈合 | 临床结局 | 整形美容手术切口甲级愈合率 | D_SUR_IOP_OPR_PAT_CNT_PS_GRA | 1 |
| 5 | _IMPL | 假体植入 | 手术类型限定 | 假体植入手术早期手术部位感染发生率 | D_SUR_IOP_OPR_PAT_CNT_IMPL, D_SUR_IOP_OPR_PAT_CNT_IMPL_SSI | 2 |
| 6 | _SSI | 术后30天内手术部位感染 | 并发症类型 | 假体植入手术早期手术部位感染发生率 | D_SUR_IOP_OPR_PAT_CNT_IMPL_SSI | 1 |
| 7 | _HAIR | 毛发移植 | 手术类型限定 | 毛发移植术后早期毛囊炎发生率 | D_SUR_IOP_OPR_PAT_CNT_HAIR, D_SUR_IOP_OPR_PAT_CNT_HAIR_FOLL | 2 |
| 8 | _FOLL | 早期毛囊炎 | 并发症类型 | 毛发移植术后早期毛囊炎发生率 | D_SUR_IOP_OPR_PAT_CNT_HAIR_FOLL | 1 |
| 9 | _BLPH | 重睑 | 手术类型限定 | 重睑术二次手术率 | D_SUR_IOP_OPR_PAT_CNT_BLPH, D_SUR_IOP_OPR_PAT_CNT_BLPH_REOP | 2 |
| 10 | _REOP | 二次手术 | 临床事件 | 重睑术二次手术率 | D_SUR_IOP_OPR_PAT_CNT_BLPH_REOP | 1 |
| 11 | _VAGT | 阴道紧缩 | 手术类型限定 | 阴道紧缩术直肠损伤发生率 | D_SUR_IOP_OPR_PAT_CNT_VAGT, D_SUR_IOP_OPR_PAT_CNT_VAGT_RINJ | 2 |
| 12 | _RINJ | 直肠损伤 | 并发症类型 | 阴道紧缩术直肠损伤发生率 | D_SUR_IOP_OPR_PAT_CNT_VAGT_RINJ | 1 |
| 13 | _FLAP | 皮瓣移植 | 手术类型限定 | 皮瓣血管危象早期识别率; 皮瓣血管危象发生率 | D_SUR_IOP_OPR_PAT_CNT_FLAP, D_SUR_IOP_OPR_PAT_CNT_FLAP_VCRS, D_SUR_IOP_OPR_PAT_CNT_FLAP_VCRS_VCID | 4 |
| 14 | _VCRS | 血管危象 | 并发症类型 | 皮瓣血管危象早期识别率; 皮瓣血管危象发生率 | D_SUR_IOP_OPR_PAT_CNT_FLAP_VCRS, D_SUR_IOP_OPR_PAT_CNT_FLAP_VCRS_VCID | 3 |
| 15 | _VCID | 血管危象48小时内识别 | 临床事件 | 皮瓣血管危象早期识别率 | D_SUR_IOP_OPR_PAT_CNT_FLAP_VCRS_VCID | 1 |

## 2. 后缀分类建议

按《业务域编码字典 V2.8》§七 的分类体系，建议将上述新建后缀归入以下分组：

| 分组 | 后缀列表 | 说明 |
| --- | --- | --- |
| 切口分类后缀 | _IC1 | 标识手术切口等级分类（I类清洁切口）；与 QC 域已有的 _IC1 用法保持一致 |
| 药物使用限定后缀 | _ABX | 标识围手术期预防性抗菌药物使用 |
| 科室/专业限定后缀 | _PS | 标识整形美容科/整形美容专业 |
| 手术类型限定后缀 | _IMPL, _HAIR, _BLPH, _VAGT, _FLAP | 标识特定手术类型（假体植入、毛发移植、重睑、阴道紧缩、皮瓣移植） |
| 临床结局后缀 | _GRA | 标识手术切口愈合等级（甲级） |
| 并发症类型后缀 | _SSI, _FOLL, _RINJ, _VCRS | 标识特定并发症（手术部位感染、毛囊炎、直肠损伤、血管危象） |
| 临床事件后缀 | _REOP, _VCID | 标识特定临床事件（二次手术修复、血管危象48小时内识别） |

## 3. 待确认事项

- `_IC1`：QC 域派生指标已使用 `QC_NQI_OPR_SURG_CNT_IC1`（I类切口手术台次），建议在 §七 中正式收录并统一含义"I类清洁切口"
- `_ABX`：建议确认是否应区分"预防性"与"治疗性"用药场景；当前 _ABX 限定为围手术期预防性使用
- `_SSI`：含义已更新为"术后30天内手术部位感染"，时间窗限定直接体现在后缀名称中，与 TAG 语义一致
- `_REOP`：含义为"二次手术/翻修手术"，建议确认是否可扩展到其他专业的非计划再手术场景
- `_FLAP` + `_VCRS` + `_VCID` 组合链：最长后缀链达 3 段（_FLAP_VCRS_VCID），建议确认后缀链长度是否在编码规范可接受范围内
