# 校验报告

**批次**：乳腺癌手术治疗_SH01
**标准版本**：V1.2.32
**输入**：上海市三级妇产医院评审标准_乳腺癌（手术治疗）指标解读.csv（39行，13个指标×3行/组）
**生成时间**：2026-06-02（V3 修正：手术治疗标志 TAG → TERM:ICD-9-CM-3.主要手术 ∈ {85.2~85.4}）

## 一、批次概览

| 项目 | 数量 |
| --- | --- |
| 输出行数 | 39 |
| 发文指标数 | 13 |
| 复合指标行 | 13 |
| 派生指标行 | 26 |
| 标签需求条目 | 9（V3移除手术治疗标志2条） |
| G1-字典缺失 | 21 |

## 二、历次修正要点

### V2 修正（参考宫颈癌 V1.13，2026-06-01）

| 字段 | 修正前 | 修正后 |
| --- | --- | --- |
| 费用分子-业务场景 | WDT/住院诊疗 | **WDO/出院结算** |
| 费用分子-业务活动 | ACK/医嘱接受确认 | **DIS/出院** |
| 费用分子-度量对象 | INC/计费金额 | **INC_AMT/收入金额** |
| 费用分子-度量方式 | AMT/金额 | **SUM/求和** |
| 费用分子-原子名称 | 住院计费金额 | **出院患者金额** |
| 费用分子-编码模式 | IP_WDT_ACK_INC_AMT | **D_IP_WDO_DIS_INC_AMT** |
| 费用分子-主实体 | INC | **PAT** |
| 费用分子-事实粒度 | 一行一笔计费 | **一行一次出院** |
| 费用分子-唯一键 | pat_id+visit_id+charge_item_id | **pat_id+visit_id** |
| 费用分子-DICT | DICT_CHARGE_ITEM_CATEGORY | **DICT_FEE** |
| 床日分子-主实体 | BED | **PAT** |
| 床日分子-单位 | UNIT_BED_DAY/床日 | **UNIT_DAY/天** |
| AVG复合-费用单位 | UNIT_RMB/元 | **UNIT_CNY/元** |
| 派生编码前缀 | 无 | **D_** |

### V3 修正（手术筛选条件精确化，2026-06-02）

| 字段 | 修正前 | 修正后 |
| --- | --- | --- |
| 筛选条件-手术判定 | `TAG:手术治疗标志 = 是`（需临床判定） | **`TERM:ICD-9-CM-3.主要手术 ∈ {85.2~85.4 乳房手术}`**（ICD编码可判定） |
| 标签需求 | 含「手术治疗标志」2条（短/长形式） | **移除**（改为TERM标准术语直接筛选） |
| TERM依赖 | 部分行仅 ICD-10 | **全部补齐 ICD-10;ICD-9-CM-3** |
| 影响范围 | 16行（指标1/2/6的分子分母 + 5个AVG分子分母） | — |
| 标签需求条目 | 11 → **9** | 移除「手术治疗标志」「手术治疗标志（住院期间接受乳腺癌相关手术治疗）」 |
| 未影响行 | 指标3(全乳切除术)、指标7(腋窝淋巴结清扫)、指标8(I类切口)已有专属TERM；指标4/5(TNM分期)用TAG:首次治疗标志 | — |

## 三、指标结构概览

| # | 发文指标名称 | 复合类型 | 与归档关系 | 分子编码 | 分母编码 |
| --- | --- | --- | --- | --- | --- |
| 1 | 保乳手术比例 | RATE | 新建 | `IP_WDO_DIS_PAT_CNT_BC_SURG_BCS` | `IP_WDO_DIS_PAT_CNT_BC_SURG` |
| 2 | 前哨淋巴结活检率 | RATE | 新建 | `IP_WDO_DIS_PAT_CNT_BC_SURG_SLN` | `IP_WDO_DIS_PAT_CNT_BC_SURG` |
| 3 | 全乳切除术后乳房重建率 | RATE | 新建 | `IP_WDO_DIS_PAT_CNT_BC_MAST_RECON` | `IP_WDO_DIS_PAT_CNT_BC_MAST` |
| 4 | 乳腺癌患者首次治疗前临床TNM分期诊断率 | RATE | 归档一致 | `IP_WDO_DIS_PAT_CNT_BC_1TRT_TNM` | `IP_WDO_DIS_PAT_CNT_BC_1TRT` |
| 5 | 乳腺癌患者首次治疗前临床TNM分期检查评估策略符合率 | RATE | 归档一致 | `IP_WDO_DIS_PAT_CNT_BC_1TRT_TNMSTRAT` | `IP_WDO_DIS_PAT_CNT_BC_1TRT` |
| 6 | 早期乳腺癌患者前哨淋巴结活检率 | RATE | 归档一致 | `IP_WDO_DIS_PAT_CNT_BC_EARLY_SURG_SLN` | `IP_WDO_DIS_PAT_CNT_BC_EARLY_SURG` |
| 7 | 腋窝淋巴结清扫充分率 | RATE | 归档一致 | `IP_WDO_DIS_PAT_CNT_BC_ALND_GE10` | `IP_WDO_DIS_PAT_CNT_BC_ALND` |
| 8 | 乳腺癌I类切口手术部位感染率 | RATE | 归档一致 | `IP_WDO_DIS_PAT_CNT_BC_IC1_SSI` | `IP_WDO_DIS_PAT_CNT_BC_IC1` |
| 9 | 平均住院日 | AVG | 新建 | `D_IP_WDO_DIS_BED_DAY_BC_SURG` | `D_IP_WDO_DIS_PAT_CNT_BC_SURG` |
| 10 | 平均住院费用 | AVG | 新建 | `D_IP_WDO_DIS_INC_AMT_BC_SURG` | `D_IP_WDO_DIS_PAT_CNT_BC_SURG` |
| 11 | 平均住院药费 | AVG | 新建 | `D_IP_WDO_DIS_INC_AMT_BC_SURG_DRUG` | `D_IP_WDO_DIS_PAT_CNT_BC_SURG` |
| 12 | 平均住院手术治疗费用 | AVG | 新建 | `D_IP_WDO_DIS_INC_AMT_BC_SURG_OPFEE` | `D_IP_WDO_DIS_PAT_CNT_BC_SURG` |
| 13 | 平均住院手术用一次性医用材料费用 | AVG | 新建 | `D_IP_WDO_DIS_INC_AMT_BC_SURG_DSPMAT` | `D_IP_WDO_DIS_PAT_CNT_BC_SURG` |

## 四、L0-L4 校验结果

### L0 级联推导
- 复合行字段 7-13/22-24/26-29/31-34 已置 `/` — **PASS**

### L1 格式校验
- 编码 5 段式正则 — **PASS**
- 字段 17↔字段 2 语义保真 — **PASS**
- 编码↔中文名双向绑定 — **PASS**

### L2 字典校验
- G1-字典缺失:修饰词：21 处 — 🟡 软失败
- 费用原子 INC_AMT/SUM（出院结算视角）— **PASS**
- DICT_FEE 引用 — 待确认

### L3 语义校验
- 类型-公式一致 — **PASS**
- 单位-度量-计算一致 — **PASS**
- 主实体=PAT（出院人次粒度）— **PASS**
- 事实粒度=一行一次出院 — **PASS**

### L4 MECE/血缘
- 编码全局唯一 — **PASS**
- 字段 25 节点可回溯 — **PASS**

## 五、重复指标与归档一致性

| # | 指标名称 | 归档来源 | 一致性 |
| --- | --- | --- | --- |
| 4 | 乳腺癌患者首次治疗前临床TNM分期诊断率 | 肿瘤专业_11 | 编码/标签/筛选条件一致 |
| 5 | 乳腺癌患者首次治疗前临床TNM分期检查评估策略符合率 | 肿瘤专业_11 | 编码/标签/筛选条件一致 |
| 6 | 早期乳腺癌患者前哨淋巴结活检率 | 肿瘤专业_11 | 编码/标签/筛选条件一致 |
| 7 | 腋窝淋巴结清扫充分率 | 肿瘤专业_11 | 编码/标签/筛选条件一致 |
| 8 | 乳腺癌I类切口手术部位感染率 | 肿瘤专业_11 | 编码/标签/筛选条件一致 |
