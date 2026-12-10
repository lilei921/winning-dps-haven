# dws_outp_derm_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_outp_derm_d` |
| 对象类型 | TABLE |
| 表注释 | 皮肤科门急诊业务表 |
| 字段数 | 67 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID (主键组成部分) |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID (主键组成部分) |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 (关联dim_hospital) |
| 4 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 5 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 6 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 7 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 8 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊号 (业务主键) |
| 9 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 (患者唯一标识) |
| 10 | `full_name` | character varying | 128 | — | — | 否 | 否 | — | 患者姓名 (v3.0规范必备) |
| 11 | `mrn` | character varying | 64 | — | — | 否 | 否 | — | 病历号 (v3.0规范必备) |
| 12 | `encounter_type_key` | character varying | 32 | — | — | 否 | 否 | — | 就诊类型代理键 (门诊/急诊，用于区分门急诊指标) |
| 13 | `encounter_type_no` | character varying | 32 | — | — | 否 | 否 | — | 就诊类型编码 (门诊/急诊，用于区分门急诊指标) |
| 14 | `encounter_type_name` | character varying | 32 | — | — | 否 | 否 | — | 就诊类型名称 (门诊/急诊，用于区分门急诊指标) |
| 15 | `visit_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 就诊时间 (主要统计时间) |
| 16 | `exec_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 执行科室代理键 (关联dim_dept) |
| 17 | `exec_dept_name` | character varying | 128 | — | — | 否 | 否 | — | 执行科室名称 |
| 18 | `req_dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 开单科室代理键 (关联dim_dept) |
| 19 | `derm_oper_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 门诊手术标志 (1:是,0:否; 门急诊就诊中包含手术操作) |
| 20 | `derm_scopy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮肤镜检查标志 (1:是,0:否; 开展皮肤镜检查) |
| 21 | `derm_rcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮肤共聚焦显微镜检查标志 (1:是,0:否; 开展皮肤CT(共聚焦)检查) |
| 22 | `derm_histopath_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮肤组织病理检查标志 (1:是,0:否; 进行皮肤组织病理检查) |
| 23 | `derm_le_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 红斑狼疮标志 (1:是,0:否; 主要诊断∈{M32/L93.0/L93.1/L93.2}) |
| 24 | `derm_sle_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 系统性红斑狼疮标志 (1:是,0:否; 主要诊断∈{M32}) |
| 25 | `derm_dle_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 盘状红斑狼疮标志 (1:是,0:否; 主要诊断∈{L93.0}) |
| 26 | `derm_cle_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 皮肤型红斑狼疮标志 (1:是,0:否; 主要诊断∈{L93.1/L93.2}) |
| 27 | `derm_le_unspec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 亚型不明确红斑狼疮标志 (1:是,0:否; 红斑狼疮但无法归入SLE/DLE/CLE) |
| 28 | `derm_le_gcs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 系统使用糖皮质激素标志 (1:是,0:否; DERM_SLE_FLAG=1 AND 糖皮质激素处方存在) |
| 29 | `derm_le_isa2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 两种及以上免疫抑制剂使用标志 (1:是,0:否; DERM_SLE_FLAG=1 AND 免疫抑制剂品种≥2) |
| 30 | `derm_le_bio_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 生物制剂/小分子靶向药使用标志 (1:是,0:否; 目标生物制剂/靶向药处方存在) |
| 31 | `derm_le_hcq_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 羟氯喹使用标志 (1:是,0:否; DERM_SLE_FLAG=1 AND 羟氯喹处方存在) |
| 32 | `derm_dle_gcs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DLE系统使用糖皮质激素标志 (1:是,0:否; DERM_DLE_FLAG=1 AND 糖皮质激素处方存在) |
| 33 | `derm_dle_isa2_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DLE两种及以上免疫抑制剂使用标志 (1:是,0:否; DERM_DLE_FLAG=1 AND 免疫抑制剂品种≥2) |
| 34 | `derm_dle_bio_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DLE生物制剂/小分子靶向药使用标志 (1:是,0:否; 目标生物制剂/靶向药处方存在) |
| 35 | `derm_dle_hcq_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DLE羟氯喹使用标志 (1:是,0:否; DERM_DLE_FLAG=1 AND 羟氯喹处方存在) |
| 36 | `derm_dle_thal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | DLE沙利度胺使用标志 (1:是,0:否; DERM_DLE_FLAG=1 AND 沙利度胺处方存在) |
| 37 | `derm_cle_thal_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CLE沙利度胺使用标志 (1:是,0:否; DERM_CLE_FLAG=1 AND 沙利度胺处方存在) |
| 38 | `derm_cle_histopath_flag` | numeric | — | 4 | 0 | 否 | 否 | — | CLE皮肤组织病理检查标志 (1:是,0:否; DERM_CLE_FLAG=1 AND 组织病理检查存在) |
| 39 | `derm_psor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病标志 (1:是,0:否; 主要诊断为银屑病) |
| 40 | `derm_psor_plaq_ms_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度寻常型银屑病标志 (1:是,0:否; BSA>3%) |
| 41 | `derm_psor_eryth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 红皮病型银屑病标志 (1:是,0:否; 诊断编码L40.85) |
| 42 | `derm_psor_arth_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 关节病型银屑病标志 (1:是,0:否; 诊断编码L40.5) |
| 43 | `derm_psor_pust_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 脓疱型银屑病标志 (1:是,0:否; 诊断编码L40.1-L40.3) |
| 44 | `derm_psor_bio_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病生物制剂/靶向药使用标志 (1:是,0:否; DERM_PSOR_FLAG=1 AND 目标药物处方存在) |
| 45 | `derm_psor_trad_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病传统药物系统治疗标志 (1:是,0:否; DERM_PSOR_FLAG=1 AND 传统系统治疗药物处方存在) |
| 46 | `derm_psor_uv_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病紫外线治疗标志 (1:是,0:否; DERM_PSOR_FLAG=1 AND NB-UVB/PUVA/308nm光治疗存在) |
| 47 | `derm_psor_dermoscopy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病皮肤镜检查标志 (1:是,0:否; DERM_PSOR_FLAG=1 AND 皮肤镜检查存在) |
| 48 | `derm_psor_rcm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病皮肤共聚焦显微镜检查标志 (1:是,0:否; DERM_PSOR_FLAG=1 AND 皮肤CT检查存在) |
| 49 | `derm_psor_histopath_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 银屑病皮肤组织病理检查标志 (1:是,0:否; DERM_PSOR_FLAG=1 AND 组织病理检查存在) |
| 50 | `derm_syph12l_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一期/二期/隐性梅毒标志 (1:是,0:否; 诊断∈{A51.0-A51.5/A53.0}) |
| 51 | `derm_syph12l_bpg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 苄星青霉素使用标志 (1:是,0:否; DERM_SYPH12L_FLAG=1 AND 苄星青霉素处方存在) |
| 52 | `derm_syph12l_ctrx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 头孢曲松使用标志 (1:是,0:否; DERM_SYPH12L_FLAG=1 AND 头孢曲松处方存在) |
| 53 | `derm_syph12l_doxy_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 多西环素使用标志 (1:是,0:否; DERM_SYPH12L_FLAG=1 AND 多西环素处方存在) |
| 54 | `derm_ad_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 特应性皮炎标志 (1:是,0:否; 主要诊断为特应性皮炎) |
| 55 | `derm_ad_mild_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 轻度特应性皮炎标志 (1:是,0:否; DERM_AD_FLAG=1 AND 严重度评分轻度) |
| 56 | `derm_ad_ms_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度特应性皮炎标志 (1:是,0:否; DERM_AD_FLAG=1 AND 严重度评分中重度) |
| 57 | `derm_ad_comorbid_flag` | numeric | — | 4 | 0 | 否 | 否 | — | AD合并其他疾病标志 (1:是,0:否; DERM_AD_FLAG=1 AND 合并其他诊断) |
| 58 | `derm_ad_isa_jak_lab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | AD免疫抑制剂/JAK使用且检验检查标志 (1:是,0:否; ISA/JAK处方存在 AND 检验检查医嘱存在) |
| 59 | `derm_ad_ms_lab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度AD检验检查标志 (1:是,0:否; DERM_AD_MS_FLAG=1 AND 检验检查医嘱存在) |
| 60 | `derm_ad_ms_bio_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度AD生物制剂使用标志 (1:是,0:否; DERM_AD_MS_FLAG=1 AND 度普利尤单抗处方存在) |
| 61 | `derm_ad_ms_isa_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度AD免疫抑制剂使用标志 (1:是,0:否; DERM_AD_MS_FLAG=1 AND 甲氨蝶呤/硫唑嘌呤/吗替麦考酚酯/环孢素处方存在) |
| 62 | `derm_ad_ms_gcs_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度AD系统使用糖皮质激素标志 (1:是,0:否; DERM_AD_MS_FLAG=1 AND 口服/静脉糖皮质激素) |
| 63 | `derm_ad_ms_jak_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中重度AD JAK抑制剂使用标志 (1:是,0:否; DERM_AD_MS_FLAG=1 AND 乌帕替尼/阿布昔替尼/巴瑞替尼/托法替布处方存在) |
| 64 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 65 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 66 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 67 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；67 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
