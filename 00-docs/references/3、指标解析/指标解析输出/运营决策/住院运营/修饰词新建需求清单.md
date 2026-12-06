# 修饰词新建需求清单

> 专业：住院运营  
> 输入文件：指标清单.csv  
> 标准版本：V1.2  
> 生成日期：2026-09-01

> 注：以下为触发 `G1-字典缺失:修饰词` 的**新增原子修饰词**（已剔除已登记修饰词 `_IP` 住院、`_DAY` 日间、`_DRUG` 药品；复合后缀如 `_IP_L34`/`_DRG_DRUG` 仅取其新增分量）。按修饰词去重，"首次出现指标"填指标编码。
>
> 更新（2026-09-01，V5.40 联动）：`_IP` 经核对确在修饰词字典（第 202 行启用），手术取消台次/术前住院天数两派生已随基础原子入 V5.40 后 Gap 清为 `/`；`_APPR`（核定）原误列为"已登记"，经核对**不在**修饰词字典，须新增，补入下表。

| 修饰词后缀 | 建议含义 | 首次出现指标 | 指标中文名 |
| --- | --- | --- | --- |
| `_DAMA` | 自动出院（出院方式 ∈ {自动出院}，Discharge Against Medical Advice） | `IP_WDO_DIS_PAT_CNT_DAMA` | 自动出院人次 |
| `_TCM` | 中医为主治疗（中医治疗费用占比 ≥ 60%） | `IP_WDO_DIS_PAT_CNT_TCM` | 住院中医为主出院人次 |
| `_L34` | 三四级手术（手术级别 ∈ {三级,四级}） | `SUR_IOP_OPR_SURG_CNT_IP_L34` | 住院三四级手术台次 |
| `_L1` | 一级手术（手术级别 ∈ {一级}） | `SUR_IOP_OPR_SURG_CNT_IP_L1` | 住院一级手术台次 |
| `_L2` | 二级手术（手术级别 ∈ {二级}） | `SUR_IOP_OPR_SURG_CNT_IP_L2` | 住院二级手术台次 |
| `_L3` | 三级手术（手术级别 ∈ {三级}） | `SUR_IOP_OPR_SURG_CNT_IP_L3` | 住院三级手术台次 |
| `_L4` | 四级手术（手术级别 ∈ {四级}） | `SUR_IOP_OPR_SURG_CNT_IP_L4` | 住院四级手术台次 |
| `_MIS` | 微创手术（手术入路 ∈ {腔镜,介入,内镜}） | `SUR_IOP_OPR_SURG_CNT_IP_MIS` | 住院微创手术台次 |
| `_EMRG` | 临时新增手术（临时新增手术标志=是，非计划排程的加台） | `SUR_SAP_ORD_SURG_CNT_IP_EMRG` | 住院临时新增手术台次 |
| `_DELAY` | 延迟结束手术（实际结束时间 > 计划结束时间） | `SUR_IOP_OPR_SURG_CNT_IP_DELAY` | 住院延迟结束手术台次 |
| `_FST` | 首台手术（每间手术室当日排序第一台） | `SUR_IOP_OPR_SURG_CNT_IP_FST` | 住院首台手术台次 |
| `_FSTOT` | 首台准时开台（首台手术且实际开台时间 ≤ 计划开台时间） | `SUR_IOP_OPR_SURG_CNT_IP_FSTOT` | 住院首台准时开台台次 |
| `_DRG` | DRG 入组（已完成 DRG 分组入组） | `IP_WDO_DIS_PAT_CNT_DRG` | DRG出院人次 |
| `_APPR` | 核定/编制床位（`DICT:DICT_BED_TYPE.类别 ∈ {核定/编制}`，独立填报口径、非开放床位子集）；已登记为 V5.40 派生 `IP_WDI_ADM_BED_S_DCNT_APPR` | `IP_WDI_ADM_BED_S_DCNT_APPR` | 核定床位数 |
