# dws_inp_onc_cc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_onc_cc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_onc(肿瘤)_宫颈癌 |
| 字段数 | 104 |
| 主键 | `encounter_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医疗机构代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `discharge_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 13 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 14 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 15 | `clin_tnm_stage_code` | character varying | 128 | — | — | 否 | 否 | — | 临床TNM分期编码 |
| 16 | `clin_tnm_stage_name` | character varying | 128 | — | — | 否 | 否 | — | 临床TNM分期名称 |
| 17 | `path_tnm_stage_code` | character varying | 128 | — | — | 否 | 否 | — | 病理TNM分期编码 |
| 18 | `path_tnm_stage_name` | character varying | 128 | — | — | 否 | 否 | — | 病理TNM分期名称 |
| 19 | `first_trt_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次治疗时间 |
| 20 | `first_anti_tumor_drug_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 首次抗肿瘤药物治疗时间 |
| 21 | `surgery_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 肿瘤相关手术时间 |
| 22 | `path_report_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 病理报告时间 |
| 23 | `cc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈癌主诊断标志 |
| 24 | `first_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗标志 |
| 25 | `onc_qc_002_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前完成FIGO分期标志 |
| 26 | `onc_qc_003_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前FIGO分期检查策略符合标志 |
| 27 | `onc_qc_004_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前完成病理学诊断标志 |
| 28 | `onc_qc_005_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期宫颈癌标志 |
| 29 | `onc_qc_006_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中淋巴结切除标志（含前哨）标志 |
| 30 | `surg_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术治疗标志（宫颈癌）标志 |
| 31 | `onc_qc_008_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后病理高危因素标志 |
| 32 | `onc_qc_009_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 同步放化疗标志 |
| 33 | `onc_qc_010_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后病理Sedlis标准中危因素标志 |
| 34 | `onc_qc_011_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放疗标志（宫颈癌）标志 |
| 35 | `onc_qc_012_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 中晚期宫颈癌标志 |
| 36 | `onc_qc_013_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 体外放疗标志 |
| 37 | `onc_qc_014_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 精确体外放疗标志 |
| 38 | `onc_qc_015_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 近距离放疗标志 |
| 39 | `onc_qc_016_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 精确近距离放疗标志 |
| 40 | `onc_qc_017_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 标准增敏化疗方案标志 |
| 41 | `onc_qc_018_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术并发症标志（宫颈癌）标志 |
| 42 | `onc_qc_019_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 放疗近期并发症标志 |
| 43 | `abx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用抗菌药物标志 |
| 44 | `abx_norm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 预防性抗菌药物使用规范标志 |
| 45 | `alt_inform_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前知情同意书完成标志 |
| 46 | `bleed_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 出血风险评估完成标志 |
| 47 | `case_sum_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病案小结书写完成标志 |
| 48 | `clin_rsc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 参加临床研究标志 |
| 49 | `erly_rh_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期宫颈癌根治性手术标志 |
| 50 | `fert_com_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 保留生育功能书面沟通完成标志 |
| 51 | `fert_elig_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 符合保留生育功能适应症标志 |
| 52 | `fert_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 可能保留生育功能标志 |
| 53 | `fert_impl_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 实施保留生育功能手术标志 |
| 54 | `fert_wish_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有生育愿望标志 |
| 55 | `figo_stage_pre` | character varying | 32 | — | — | 否 | 否 | — | 术前FIGO分期 |
| 56 | `first_tnm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期诊断标志 |
| 57 | `fistula_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内泌尿系统瘘标志 |
| 58 | `fup2y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后至少随访2年标志 |
| 59 | `fup30d_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后30天内接受随访标志 |
| 60 | `fup5y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后5年内随访对象标志 |
| 61 | `fup5y_norm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后5年内按规范随访完成标志 |
| 62 | `gt45_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 年龄≥45岁标志 |
| 63 | `hpv_vacc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | HPV疫苗接种标志 |
| 64 | `ib1_fert_com_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ⅠB1期且病灶≤2cm书面沟通完成标志 |
| 65 | `ib1_fert_flag` | numeric | — | 4 | 0 | 否 | 否 | — | ⅠB1期且病灶≤2cm可保留生育功能标志 |
| 66 | `ib1_mg_neg_fup2y_recur_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 淋巴结阴性ⅠB1期术后2年内复发标志 |
| 67 | `ln_neg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 淋巴结阴性标志 |
| 68 | `ln_stg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 淋巴结切除完成标志 |
| 69 | `lt2b_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前FIGO分期<ⅡB期标志 |
| 70 | `lt45_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 年龄<45岁标志 |
| 71 | `mdt_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | MDT团队治疗干预完成标志 |
| 72 | `mdt_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需MDT治疗干预标志 |
| 73 | `mg_neg_3y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 过去3年切缘阴性标志-浸润性癌 |
| 74 | `mg_neg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 初次手术后切缘阴性标志 |
| 75 | `mol_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理分子分型检测完成标志 |
| 76 | `mol_info_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理报告含分子检测建议标志 |
| 77 | `mol_need_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 需行病理分子分型检测标志 |
| 78 | `no_rec_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非复发宫颈癌标志 |
| 79 | `path_rpt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 病理报告规范完整标志 |
| 80 | `pe_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 体能评估完成标志 |
| 81 | `pedu_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后随访宣教完成标志 |
| 82 | `peval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前评估完成标志 |
| 83 | `post_tnm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后完成病理TNM分期诊断标志 |
| 84 | `posttx_type` | character varying | 64 | — | — | 否 | 否 | — | 术后治疗方式 |
| 85 | `pt1b1_flag` | numeric | — | 4 | 0 | 否 | 否 | — | pT1b1期标志 |
| 86 | `pt1b1n0_flag` | numeric | — | 4 | 0 | 否 | 否 | — | pT1b1 pN0期手术标志 |
| 87 | `pt1b1n0_rchm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | pT1b1 pN0期术后放化疗标志 |
| 88 | `radchm_imm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受规范同步放化疗±免疫治疗标志 |
| 89 | `recur2y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后2年内复发标志 |
| 90 | `rt_3y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 过去3年内接受宫颈癌根治术标志 |
| 91 | `rt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 接受宫颈癌根治术标志 |
| 92 | `rt_qual_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 有资质医师主刀标志 |
| 93 | `srcd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术记录结构化完整标志 |
| 94 | `std_mr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 使用标准格式化病史标志 |
| 95 | `step_dx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 宫颈活检-宫颈锥切阶梯诊断完成标志 |
| 96 | `surg_3y_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 过去3年内接受手术治疗标志 |
| 97 | `surg_ind_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前符合手术指征标志 |
| 98 | `t1_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | T1期手术标志 |
| 99 | `tb_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | Tumor Board讨论完成标志 |
| 100 | `upgrd_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后分期升级≥ⅡB期标志-排除淋巴结 |
| 101 | `vte_eval_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE风险评估完成标志 |
| 102 | `vte_hi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE中高危标志 |
| 103 | `vte_occ_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院期间VTE发生标志 |
| 104 | `vte_prev_flag` | numeric | — | 4 | 0 | 否 | 否 | — | VTE预防措施实施标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；104 列，主键 encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
