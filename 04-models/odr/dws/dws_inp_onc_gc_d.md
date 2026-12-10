# dws_inp_onc_gc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_onc_gc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_onc(肿瘤)_胃癌 |
| 字段数 | 41 |
| 主键 | `encounter_id`, `hosp_scope_soid`, `sys_soid` |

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
| 23 | `gc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 胃癌主诊断标志 |
| 24 | `first_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗标志 |
| 25 | `pre_trt_clin_tnm_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期标志 |
| 26 | `pre_trt_tnm_exam_strat_ok_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前TNM分期检查策略符合标志（胃癌）标志 |
| 27 | `onc_qc_004_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前完成病理学诊断标志 |
| 28 | `surg_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术治疗标志 |
| 29 | `onc_qc_006_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后完成病理TNM分期标志 |
| 30 | `endoscopic_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 内镜治疗标志 |
| 31 | `onc_qc_008_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后切缘阳性标志 |
| 32 | `onc_qc_009_flag` | numeric | — | 4 | 0 | 否 | 否 | — | I-III期胃癌标志 |
| 33 | `onc_qc_010_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术中淋巴结清扫≥16枚标志 |
| 34 | `onc_qc_011_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 转移性胃癌标志 |
| 35 | `onc_qc_012_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术前营养风险筛查评估完成标志 |
| 36 | `onc_qc_013_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 晚期转移性胃癌标志 |
| 37 | `first_anti_tumor_drug_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次抗肿瘤药物治疗标志 |
| 38 | `first_line_recomm_plan_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 一线推荐方案标志（胃癌）标志 |
| 39 | `onc_qc_016_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非手术治疗标志（胃癌）标志 |
| 40 | `onc_qc_017_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 非手术治疗后疗效评价标志 |
| 41 | `onc_qc_018_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次抗肿瘤药物治疗前病理生物标志物诊断完成标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
