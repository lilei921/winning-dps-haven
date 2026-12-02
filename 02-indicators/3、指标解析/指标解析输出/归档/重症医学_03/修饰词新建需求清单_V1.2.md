# 修饰词新建需求清单

> 专业：重症医学  
> 标准版本：V1.2.17  
> 生成日期：2026-04-28

| 修饰词后缀 | 建议含义 | 首次出现指标 | 指标中文名 |
| --- | --- | --- | --- |
| `_APACHE15` | 重症+APACHEⅡ≥15 | `IP_WDT_WRN_PAT_CNT_ICU_APACHE15` | APACHEⅡ评分≥15分ICU入区人次 |
| `_SEPSIS` | 重症+感染性休克+bundle | `IP_WDT_WRN_PAT_CNT_ICU_SEPSIS_BUNDLE` | 完成bundle的感染性休克ICU入区人次 |
| `_BUNDLE` | 重症+感染性休克+bundle | `IP_WDT_WRN_PAT_CNT_ICU_SEPSIS_BUNDLE` | 完成bundle的感染性休克ICU入区人次 |
| `_ABX` | 重症+抗菌药物+送检 | `IP_WDT_WRN_PAT_CNT_ICU_ABX_CULTURE` | 抗菌药物治疗前病原学送检ICU入区人次 |
| `_CULTURE` | 重症+抗菌药物+送检 | `IP_WDT_WRN_PAT_CNT_ICU_ABX_CULTURE` | 抗菌药物治疗前病原学送检ICU入区人次 |
| `_DVT` | 重症+DVT预防 | `IP_WDT_WRN_PAT_CNT_ICU_DVT` | 进行DVT预防的ICU入区人次 |
| `_ARDS` | 重症+ARDS+俯卧位 | `IP_WDT_WRN_PAT_CNT_ICU_ARDS_PRONE` | 实施俯卧位通气的中重度ARDS ICU入区人次 |
| `_PRONE` | 重症+ARDS+俯卧位 | `IP_WDT_WRN_PAT_CNT_ICU_ARDS_PRONE` | 实施俯卧位通气的中重度ARDS ICU入区人次 |
| `_PAIN` | 重症+镇痛评估 | `IP_WDT_WRN_PAT_CNT_ICU_PAIN` | 进行镇痛评估的ICU入区人次 |
| `_SEDATION` | 重症+镇静评估 | `IP_WDT_WRN_PAT_CNT_ICU_SEDATION` | 进行镇静评估的ICU入区人次 |
| `_DTH` | 重症+死亡 | `IP_WDT_WRN_PAT_CNT_ICU_DTH` | ICU死亡人次 |
| `_SUM` | 重症+求和 | `IP_WDT_MON_PAT_IDX_ICU_SUM` | ICU患者死亡危险性总和 |
| `_UNPLAN` | 重症+非计划拔管 | `IP_WDT_TRT_ITM_CNT_ICU_UNPLAN_EXTUB` | ICU非计划气管插管拔管例数 |
| `_EXTUB` | 重症+非计划拔管 | `IP_WDT_TRT_ITM_CNT_ICU_UNPLAN_EXTUB` | ICU非计划气管插管拔管例数 |
| `_REINTUB48` | 重症+48h再插管 | `IP_WDT_TRT_ITM_CNT_ICU_REINTUB48` | ICU拔管后48h内再插管例数 |
| `_SURG` | 重症+手术+非计划 | `IP_WDT_WRN_PAT_CNT_ICU_SURG_UNPLAN` | 非计划转入ICU手术患者人次 |
| `_RETURN48` | 重症+48h重返 | `IP_WDT_WRX_PAT_CNT_ICU_RETURN48` | 转出ICU后48h内重返人次 |
| `_VAP` | 重症+VAP | `INF_ICS_MON_PAT_CNT_ICU_VAP` | ICU呼吸机相关肺炎例次数 |
| `_MV` | 重症+有创呼吸机 | `IP_WDT_ACK_ITM_CNT_ICU_MV` | ICU有创呼吸机使用天数 |
| `_CRBSI` | 重症+CRBSI | `INF_ICS_MON_PAT_CNT_ICU_CRBSI` | ICU血管导管相关血流感染例次数 |
| `_CVC` | 重症+血管导管 | `IP_WDT_ACK_ITM_CNT_ICU_CVC` | ICU血管导管使用天数 |
| `_ABI` | 重症+脑损伤+意识评估 | `IP_WDT_WRN_PAT_CNT_ICU_ABI_CONS` | 完成意识评估的急性脑损伤ICU入区人次 |
| `_CONS` | 重症+脑损伤+意识评估 | `IP_WDT_WRN_PAT_CNT_ICU_ABI_CONS` | 完成意识评估的急性脑损伤ICU入区人次 |
| `_48H` | 重症+48h+EN | `IP_WDT_WRN_PAT_CNT_ICU_48H_EN` | 48h内启动EN的ICU入区人次 |
| `_EN` | 重症+48h+EN | `IP_WDT_WRN_PAT_CNT_ICU_48H_EN` | 48h内启动EN的ICU入区人次 |
