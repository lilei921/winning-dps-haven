# 修饰词新建需求清单（V1.2）

| 
序号 | 修饰词后缀 | 修饰词中文名 | 修饰词类型 | 业务含义 | 适用指标编码 | 适用指标中文名 | 优先级
 |
| 
--- | --- | --- | --- | --- | --- | --- | ---
 |
| 1 | _NIT | 国家质控 | 业务修饰 | 来源于国家级医疗质量控制指标体系 | 全部48行指标 | 全部指标 | 高 |
| 2 | _EMMD | 急诊执业医师 | 业务修饰 | 限定为在急诊科注册且全职从事急诊工作的执业医师 | HR_HCM_MGT_DOC_DCNT_NIT_EMMD | 急诊专职医师人数 | 高 |
| 3 | _EMNUR | 急诊护士 | 业务修饰 | 限定为在急诊科注册且全职从事急诊护理工作的注册护士 | HR_HCM_MGT_NUR_DCNT_NIT_EMNUR | 急诊专职护士人数 | 高 |
| 4 | _EXEC | 执行分级分诊 | 业务修饰 | 限定为依据科学标准完成I-IV级分级分诊的患者 | EM_IHR_TRI_PAT_CNT_NIT_EXEC | 执行分级分诊的急诊预检分诊人次 | 高 |
| 5 | _IV | IV级 | 业务修饰 | 限定急诊分级为IV级（非急症/亚急症）的患者 | EM_IHR_VST_PAT_CNT_NIT_IV | 急诊IV级接诊人次 | 高 |
| 6 | _IVF | 静脉输液 | 业务修饰 | 限定接受了静脉输液治疗的患者 | EM_IHR_VST_PAT_CNT_NIT_IV_IVF | 接受静脉输液治疗的急诊IV级接诊人次 | 高 |
| 7 | _CPR | 心肺复苏 | 业务修饰 | 限定接受了心肺复苏术（CPR）的患者 | EM_IHR_RSC_PAT_CNT_NIT_CPR | 行CPR的急诊抢救人次 | 高 |
| 8 | _QM | 质量监测 | 业务修饰 | 限定在CPR过程中完成了质量监测（按压深度/频率/ETCO2）的患者 | EM_IHR_RSC_PAT_CNT_NIT_CPR_QM | 进行CPR质量监测的急诊抢救人次 | 高 |
| 9 | _OHCA | 院前心脏骤停 | 业务修饰 | 限定心脏骤停首次发生于医院外的患者 | EM_IHR_RSC_PAT_CNT_NIT_OHCA | 行CPR的院前心脏骤停急诊抢救人次 | 高 |
| 10 | _IHCA | 院内心脏骤停 | 业务修饰 | 限定心脏骤停事件首发于医院内的患者 | EM_IHR_RSC_PAT_CNT_NIT_IHCA | 行CPR的院内心脏骤停急诊抢救人次 | 高 |
| 11 | _ROSC | 复苏成功 | 业务修饰 | 限定胸外按压停止后自主循环或ECMO支持下循环维持≥20min的患者 | EM_IHR_RSC_PAT_CNT_NIT_OHCA_ROSC; EM_IHR_RSC_PAT_CNT_NIT_IHCA_ROSC | 复苏成功的心脏骤停急诊抢救人次 | 高 |
| 12 | _COMA | 昏迷 | 业务修饰 | 限定复苏成功后仍处于昏迷状态的患者 | EM_IHR_RSC_PAT_CNT_NIT_ROSC_COMA; EM_IHR_RSC_PAT_CNT_NIT_ROSC_COMA_TTM | 复苏成功后昏迷相关指标 | 高 |
| 13 | _TTM | 目标体温管理 | 业务修饰 | 限定实施了目标体温管理（维持体温32℃-36℃至少24小时）的患者 | EM_IHR_RSC_PAT_CNT_NIT_ROSC_COMA_TTM | 实施目标体温管理的复苏成功后昏迷急诊抢救人次 | 高 |
| 14 | _ALL | 全部（不限CPR），业务修饰 | 限定某类心脏骤停的全部患者（不限于行CPR的患者），用于出院存活率分母 | EM_IHR_RSC_PAT_CNT_NIT_OHCA_ALL; EM_IHR_RSC_PAT_CNT_NIT_IHCA_ALL | 院前/院内心脏骤停总人数 | 高 |  |
| 15 | _ALIVE | 出院存活 | 业务修饰 | 限定出院方式非死亡的患者 | IP_WDO_DIS_PAT_CNT_NIT_OHCA_ALIVE; IP_WDO_DIS_PAT_CNT_NIT_IHCA_ALIVE | 心脏骤停出院存活人次 | 高 |
| 16 | _SEPSHK | 脓毒性休克 | 业务修饰 | 限定急诊就诊时即存在脓毒性休克/感染性休克的初诊患者 | EM_IHR_VST_PAT_CNT_NIT_SEPSHK; EM_IHR_VST_PAT_CNT_NIT_SEPSHK_ABX1H; IP_WDO_DIS_PAT_CNT_NIT_EICU_SEPSHK; IP_WDO_DIS_PAT_CNT_NIT_EICU_SEPSHK_DTH | 脓毒性休克相关指标 | 高 |
| 17 | _ABX1H | 1小时内抗菌药物 | 业务修饰 | 限定就诊1小时内给予了抗菌药物治疗的患者 | EM_IHR_VST_PAT_CNT_NIT_SEPSHK_ABX1H | 脓毒性休克1小时内使用抗菌药物的急诊接诊人次 | 高 |
| 18 | _EICU | 急诊重症监护病房 | 业务修饰 | 限定收住EICU的患者 | IP_WDO_DIS_PAT_CNT_NIT_EICU_SEPSHK; IP_WDO_DIS_PAT_CNT_NIT_EICU_SEPSHK_DTH | EICU脓毒性休克相关指标 | 高 |
| 19 | _DTH | 死亡 | 业务修饰 | 限定出院方式为死亡的患者 | IP_WDO_DIS_PAT_CNT_NIT_EICU_SEPSHK_DTH | EICU脓毒性休克死亡出院人次 | 高 |
| 20 | _TRAUMA | 创伤 | 业务修饰 | 限定急诊就诊且主诉/诊断为创伤的患者 | EM_IHR_VST_PAT_CNT_NIT_TRAUMA; EM_IHR_VST_PAT_CNT_NIT_TRAUMA_QA | 急诊创伤相关指标 | 高 |
| 21 | _QA | 量化评估 | 业务修饰 | 限定应用创伤评分系统（RTS/AIS/ISS/TRISS/ICISS/ASCOT之一）完成量化评估的患者 | EM_IHR_VST_PAT_CNT_NIT_TRAUMA_QA | 完成创伤量化评估的急诊创伤接诊人次 | 高 |
| 22 | _SVTRAUMA | 严重创伤 | 业务修饰 | 限定ISS≥16或RTS＜11或发生创伤性休克（至少符合其一）的严重创伤患者 | EM_IHR_VST_PAT_MED_NIT_SVTRAUMA_D2S; EM_IHR_VST_PAT_CNT_NIT_SVTRAUMA; EM_IHR_VST_PAT_CNT_NIT_SVTRAUMA_24HALIVE | 严重创伤相关指标 | 高 |
| 23 | _D2S | 就诊至手术 | 业务修饰 | 限定严重创伤患者从急诊就诊至开始施行手术的时间维度 | EM_IHR_VST_PAT_MED_NIT_SVTRAUMA_D2S | 严重创伤患者就诊至手术时长中位数 | 高 |
| 24 | _24HALIVE | 24小时存活 | 业务修饰 | 限定急诊就诊24小时后仍存活的患者 | EM_IHR_VST_PAT_CNT_NIT_SVTRAUMA_24HALIVE | 就诊24小时后存活的严重创伤急诊接诊人次 | 高 |
| 25 | _CVC | 中心静脉置管 | 业务修饰 | 限定在急诊科实施了中心静脉导管置入操作的患者 | EM_IHR_TRT_PAT_CNT_NIT_CVC; EM_IHR_TRT_PAT_CNT_NIT_CVC_COMP | 急诊中心静脉置管相关指标 | 高 |
| 26 | _COMP | 并发症 | 业务修饰 | 限定发生了早期血管并发症（置入时及置入24小时内）的患者 | EM_IHR_TRT_PAT_CNT_NIT_CVC_COMP | 发生早期血管并发症的急诊中心静脉置管治疗人次 | 高 |
| 27 | _ECPR | 体外膜肺氧合辅助心肺复苏 | 业务修饰 | 限定接受了ECPR的患者 | EM_IHR_RSC_PAT_MED_NIT_ECPR | ECPR实施时长中位数 | 高 |
| 28 | _DPAT | 医患比（医生/患者） | 复合修饰 | 表示医师人数与患者人次之比的复合指标 | RATE_EM_IHR_VST_PAT_NIT_DPAT | 急诊科医患比 | 中 |
| 29 | _NPAT | 护患比（护士/患者） | 复合修饰 | 表示护士人数与患者人次之比的复合指标 | RATE_EM_IHR_VST_PAT_NIT_NPAT | 急诊科护患比 | 中 |
