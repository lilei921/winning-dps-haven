# 三级医院评审（2025年版）质量指标知识库

来源文件：`三级医院评审（2025年版）质量指标清单.csv`  
生成时间：`2026-06-12T21:55:03`

## 文件说明

- `hospital_review_2025_quality_indicators.records.jsonl`：逐指标记录知识库，一行一个 CSV 记录。
- `hospital_review_2025_quality_indicators.indicator_index.json`：按 `indicator_code` 聚合的指标索引。
- `hospital_review_2025_quality_indicators.dependency_index.json`：按依赖术语、依赖字典、来源系统/主题表聚合的依赖索引。
- `metadata.json`：来源、生成时间、规模统计和字段说明。

## 数据规模

- CSV 记录数：3151
- 指标编码数：2575
- 专业/章节数：73
- 业务域数：25
- 依赖术语项数：3
- 依赖字典项数：65
- 来源项数：253

## JSONL 字段说明

核心字段：

- `specialty`：专业/章节。
- `published_indicator_name`：发文指标名称。
- `definition_original` / `formula_original` / `explanation_original` / `meaning_original`：原文定义、公式、说明、意义。
- `business_domain_code/name`、`business_scenario_code/name`、`business_activity_code/name`：业务域、场景、活动。
- `measure_object_code/name`、`measure_method_code/name`：度量对象和度量方式。
- `modifier_suffix_code/name`：修饰词后缀。
- `indicator_code` / `indicator_name`：指标编码和指标中文名。
- `atomic_indicator_name` / `indicator_type`：原子指标名称、指标类型。
- `numerator_indicator_code` / `denominator_indicator_code`：分子、分母指标编码。
- `unit_code` / `unit_name`：单位。
- `biz_stat_time` / `event_time_field` / `biz_logic` / `biz_calculation` / `biz_filter_condition`：业务口径。
- `dependent_term_entries` / `dependent_dict_entries`：拆分后的依赖术语和数据字典。
- `main_entity` / `fact_grain` / `unique_key`：主实体、事实粒度、唯一键。
- `source_entries`：拆分后的源系统/源主题表。
- `analysis_dimension_entries`：拆分后的分析维度。
- `is_realtime`：实时属性是否为“是”。

## 建议检索方式

1. 查某个指标：先读 `indicator_index.json`，按 `indicator_code` 或 `indicator_name` 定位。
2. 查原文定义/公式/口径：用 `rg '"indicator_code":"指标编码"' hospital_review_2025_quality_indicators.records.jsonl`。
3. 查某个来源表服务哪些指标：读 `dependency_index.json` 的 `sources`，或用 `rg '来源表名' records.jsonl`。
4. 查依赖字典或术语：读 `dependency_index.json` 的 `dicts` / `terms`。

## 指标类型分布

| 指标类型 | 记录数 |
|---|---:|
| 派生指标 | 1458 |
| 复合指标 | 807 |
| 派生 | 449 |
| 复合 | 248 |
| 原子指标 | 150 |
| 原子 | 39 |

## 专业/章节 Top 30

| 专业/章节 | 记录数 |
|---|---:|
| 三级医院评审标准（2025年版）-医疗安全指标（年度医院获得性指标） | 150 |
| 肝脏移植技术 | 135 |
| 核心制度 | 112 |
| 神经系统-脑梗死 | 93 |
| 护理 | 91 |
| 药事管理 | 81 |
| 病案管理 | 81 |
| 麻醉 | 78 |
| 资源配置与运行-三、部分科室资源配置 | 66 |
| 康复医学专业 | 66 |
| 放射性粒子植入治疗技术 | 63 |
| 呼吸内科 | 60 |
| 神经系统-癫痫与惊厥性癫痫持续状态 | 60 |
| 人体器官捐献获取与移植技术 | 60 |
| 重症医学 | 59 |
| 神经系统-颈动脉支架置入术 | 57 |
| 肾病专业-血液透析 | 57 |
| 消化内镜 | 56 |
| 心脏移植技术 | 54 |
| 肺脏移植技术 | 54 |
| 急诊医学 | 48 |
| 心血管系统-急性ST段抬高型心肌梗死 | 48 |
| 肾脏移植技术 | 48 |
| 肾病专业-腹膜透析 | 45 |
| 体外膜肺氧合（ECMO）技术 | 45 |
| 检验 | 43 |
| 三级医院评审标准（2025年版）-2025年国家医疗质量安全改进目标 | 42 |
| 心血管系统-冠状动脉旁路移植术 | 39 |
| 肿瘤专业-肺癌 | 39 |
| 超声 | 39 |

## 业务域 Top 20

| 业务域 | 记录数 |
|---|---:|
| 住院诊疗 | 1344 |
| / | 1049 |
| 专科治疗 | 141 |
| 手术与麻醉 | 130 |
| 检查与诊断 | 87 |
| 人力资本 | 67 |
| 病案管理 | 56 |
| 医疗质量控制 | 52 |
| 急救医学 | 36 |
| 检验医学 | 33 |
| 门急诊诊疗 | 24 |
| 病理诊断 | 22 |
| 公共服务 | 22 |
| 药事服务 | 19 |
| 临床用血 | 19 |
| 医院感染控制 | 18 |
| 健康体检 | 12 |
| 临床护理 | 7 |
| 成本核算 | 2 |
| 绩效考核 | 2 |

## 来源系统/主题表 Top 20

| 来源 | 记录数 |
|---|---:|
| HIS.IP_DISCHARGE | 1197 |
| EMR.IP_VISIT | 311 |
| EMR.IP_DIAGNOSIS | 176 |
| HIS.IP_SURGERY | 122 |
| HIS.IP_DIAGNOSIS | 59 |
| MR.MR_RECORD | 50 |
| HIS.IP_ORDER | 44 |
| HIS.BED_MANAGEMENT | 43 |
| HIS.HR_EMPLOYEE | 42 |
| HIS.ANES_RECORD | 42 |
| THR.RAD_TREATMENT | 42 |
| EMR.ENDOSCOPY_REPORT | 37 |
| HDR.DIALYSIS_REGISTRY | 34 |
| FOLLOW.FOLLOW_RECORD | 32 |
| ECMO.ECMO_RUN_RECORD | 30 |
| DIM.PATIENT_DIALYSIS_STATUS | 29 |
| HIS.ENDOSCOPY_EXAM | 29 |
| HIS.PD_TREATMENT | 28 |
| HIS.SURGERY | 26 |
| HIS.IP_WARD_TRANSFER | 25 |

## 指标索引样例

| 指标编码 | 指标名称 | 类型 | 专业/章节 |
|---|---|---|---|
| AVG_EXM_USX_RPT_RPTD_CNT_WORKLOAD | 超声医师月均工作量 | 复合 | 超声 |
| AVG_EXM_USX_TST_ORG_PE | 超声医师日均负担超声检查部位数 | 复合 | 健康体检与管理 |
| AVG_HR_HCM_MGT_DOC_S_DCNT_MD | 每百张床位病理医师数 | 复合 | 病理 |
| AVG_HR_HCM_MGT_DOC_S_DCNT_TEC | 每百张床位病理技术人员数 | 复合 | 病理 |
| AVG_IP_WDO_CHG_INC_AHSCT | 异基因造血干细胞移植平均住院费用 | 复合指标 | 异基因造血干细胞移植技术 |
| AVG_IP_WDO_CHG_INC_AHSCT_DRUG | 异基因造血干细胞移植平均住院药费 | 复合指标 | 异基因造血干细胞移植技术 |
| AVG_IP_WDO_DIS_BED_AHSCT | 异基因造血干细胞移植平均住院日 | 复合指标 | 异基因造血干细胞移植技术 |
| AVG_IP_WDO_DIS_BED_DAY_AIRT | AI辅助治疗平均住院日 | 复合指标 | 人工智能辅助治疗技术 |
| AVG_IP_WDO_DIS_PAT_DAY_ABLT | 肿瘤消融治疗平均住院日 | 复合指标 | 肿瘤消融治疗技术 |
| AVG_IP_WDO_DIS_PAT_PCI_STENTAVG | 冠心病介入治疗技术例次平均支架数 | 复合指标 | 心血管系统-冠心病介入治疗技术 |
| AVG_IP_WDO_DIS_PAT_PPCI_DTD | STEMI直接PCI DTD平均时间 | 复合指标 | 心血管系统-冠心病介入治疗技术 |
| AVG_IP_WDT_TRT_DRUG_DCNT_IVF | 住院患者人均静脉用药品种数 | 复合指标 | 药事管理 |
| AVG_IP_WDT_TRT_DRUG_DDD_AB | 住院患者抗菌药物使用强度（DDDs） | 复合指标 | 药事管理 |
| AVG_IP_WDT_TRT_DRUG_DDD_SAB | 住院患者特殊使用级抗菌药物使用强度（DDDs） | 复合指标 | 药事管理 |
| AVG_IP_WDT_TRT_DRUG_VOL_IVF | 住院患者静脉输液平均每床日使用体积 | 复合指标 | 药事管理 |
| AVG_MR_MRA_RCD_RPTD_COD | 病案编码人员月均负担出院患者病历数 | 复合指标 | 病案管理 |
| AVG_MR_MRA_RCD_RPTD_IP_ADMIN | 住院病案管理人员月均负担出院患者病历数 | 复合指标 | 病案管理 |
| AVG_MR_MRA_RCD_RPTD_OP_ADMIN | 门诊病案管理人员月均负担门诊患者病历数 | 复合指标 | 病案管理 |
| AVG_NUR_NCA_TRT_NUR_DUR_WARD | 每住院患者24小时平均护理时数 | 复合指标 | 护理 |
| AVG_PE_HCK_TAT_RPTD | 健康体检报告平均完成时间 | 复合 | 健康体检与管理 |
