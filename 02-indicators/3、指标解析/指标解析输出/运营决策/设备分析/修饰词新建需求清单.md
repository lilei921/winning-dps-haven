# 修饰词新建需求清单

> 专业：设备分析  
> 输入文件：指标清单.csv  
> 标准版本：V1.2  
> 生成日期：2026-09-01

| 修饰词后缀 | 建议含义 | 首次出现指标 | 指标中文名 |
| --- | --- | --- | --- |
| `_MAINT` | 保养（维修类型 ∈ {日常保养}，`DICT_MNT_TYPE`） | `EQP_EMM_MNT_EQP_AMT_MAINT` | 设备保养费用 |
| `_PART` | 配件（费用项目 ∈ {配件费}，`DICT_FEE_ITEM`） | `EQP_EMM_MNT_EQP_AMT_PART` | 设备配件金额 |
| `_LRG` | 大型设备（设备等级 ∈ {万元以上}，`DICT_EQP_SCALE`） | `EQP_EMM_MON_INC_AMT_LRG` | 万元以上设备收费金额 |
