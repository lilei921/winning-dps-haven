# 修饰词新建需求清单

> 批次号: CSDEL-20260920-V1.4
> 生成时间: 2026-09-20 18:48:33
> 来源专业: 剖宫产
> 未命中修饰词总数: 10 个

---

## 1. 需新建的修饰词后缀

| 序号 | 后缀代码（建议） | 含义（建议中文名） | 后缀分类 | 来源发文指标 | 引用指标编码 | 引用次数 |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | _PREASS | 术前评估完成 | 临床过程 | 剖宫产术前评估率 | D_IP_WDO_DIS_PAT_CNT_GW28_CSDEL_PREASS | 1 |
| 2 | _MREQ | 孕妇要求 | 手术指征 | 孕妇要求的剖宫产率 | D_IP_WDO_DIS_PAT_CNT_GW28_CSDEL_MREQ | 1 |
| 3 | _FDIST | 胎儿窘迫 | 手术指征 | 胎儿窘迫剖宫产率 (▲) | D_IP_WDO_DIS_PAT_CNT_GW28_CSDEL_FDIST | 1 |
| 4 | _TOLFAIL | 阴道试产失败 | 手术指征 | 阴道试产失败中转剖宫产率 | D_IP_WDO_DIS_PAT_CNT_GW28_CSDEL_TOLFAIL | 1 |
| 5 | _NOSCAR | 无瘢痕子宫 | 人群特征 | 除瘢痕子宫外的剖宫产率 | D_IP_WDO_DIS_PAT_CNT_GW28_CSDEL_NOSCAR | 1 |
| 6 | _APGARLE7 | 出生5分钟Apgar评分≤7分 | 结局事件 | 新生儿5分钟Apgar评分≤7分发生率 | D_IP_WDT_NEO_PAT_CNT_CSDEL_FULLTERM_LIVEBIRTH_APGARLE7 | 1 |
| 7 | _PPH | 产后出血 | 结局事件 | 产后出血发生率、产后出血输血治疗率 | D_IP_WDO_DIS_PAT_CNT_GW28_CSDEL_PPH、D_IP_WDO_DIS_PAT_CNT_GW28_CSDEL_PPH_TRANSFUSION | 2 |
| 8 | _CW2 | Ⅱ类切口 | 切口分类 | 切口Ⅱ/甲愈合率 | D_IP_WDO_DIS_PAT_CNT_CSDEL_CW2、D_IP_WDO_DIS_PAT_CNT_CSDEL_CW2_GRA | 2 |
| 9 | _OPFEE | 手术治疗费 | 费用类别 | 平均住院手术治疗费用 | D_IP_WDO_CHG_INC_AMT_CSDEL_OPFEE | 1 |
| 10 | _DSPMAT | 手术用一次性医用材料费 | 费用类别 | 平均住院手术用一次性医用材料费用 | D_IP_WDO_CHG_INC_AMT_CSDEL_DSPMAT | 1 |

## 2. 后缀分类建议

| 分组 | 后缀列表 | 说明 |
| --- | --- | --- |
| 临床过程 | _PREASS | 建议按临床过程纳入修饰词字典；通用条目优先进入主字典，产科专属条目进入专科扩展附录。 |
| 手术指征 | _MREQ, _FDIST, _TOLFAIL | 建议按手术指征纳入修饰词字典；通用条目优先进入主字典，产科专属条目进入专科扩展附录。 |
| 人群特征 | _NOSCAR | 建议按人群特征纳入修饰词字典；通用条目优先进入主字典，产科专属条目进入专科扩展附录。 |
| 结局事件 | _APGARLE7, _PPH | 建议按结局事件纳入修饰词字典；通用条目优先进入主字典，产科专属条目进入专科扩展附录。 |
| 切口分类 | _CW2 | 建议按切口分类纳入修饰词字典；通用条目优先进入主字典，产科专属条目进入专科扩展附录。 |
| 费用类别 | _OPFEE, _DSPMAT | 建议按费用类别纳入修饰词字典；通用条目优先进入主字典，产科专属条目进入专科扩展附录。 |

## 3. 待确认事项

- _NOSCAR 与既有标签“瘢痕子宫标志”反向使用不冲突：标签复用正向标签并取值“否”，后缀仍用于指标编码语义。
- _DSPMAT 沿用既有病种指标中的一次性医用材料命名模式，不再使用泛化的 _MAT。
- 上述后缀进入正式字典前，指标编码保持 D_ 草稿前缀。
