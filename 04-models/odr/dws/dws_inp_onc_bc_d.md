# dws_inp_onc_bc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_onc_bc_d` |
| 对象类型 | TABLE |
| 表注释 | dws_onc(肿瘤)_乳腺癌 |
| 字段数 | 48 |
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
| 23 | `bc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺癌主诊断标志 |
| 24 | `first_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗标志 |
| 25 | `pre_trt_clin_tnm_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期标志 |
| 26 | `pre_trt_tnm_exam_strat_ok_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次治疗前TNM分期检查策略符合标志 |
| 27 | `first_nonsurg_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次非手术治疗标志 |
| 28 | `pre_nonsurg_path_dx_done_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 首次非手术治疗前完成病理学诊断标志 |
| 29 | `early_bc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 早期乳腺癌标志 |
| 30 | `surg_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术治疗标志 |
| 31 | `sln_biopsy_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 前哨淋巴结活检手术标志 |
| 32 | `bcs_post_rt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 保乳术后放疗标志 |
| 33 | `mrm_post_rt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 改良根治术后放疗标志 |
| 34 | `labc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 局部晚期乳腺癌标志 |
| 35 | `neoadj_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 新辅助治疗标志 |
| 36 | `adv_meta_bc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 晚期转移性乳腺癌标志 |
| 37 | `sys_trt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全身系统性治疗标志 |
| 38 | `onc_qc_015_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 术后激素受体阳性标志 |
| 39 | `onc_qc_016_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 辅助内分泌治疗标志 |
| 40 | `onc_qc_017_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗HER-2靶向治疗标志 |
| 41 | `onc_qc_018_flag` | numeric | — | 4 | 0 | 否 | 否 | — | HER-2阳性标志 |
| 42 | `onc_qc_019_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 腋窝淋巴结清扫≥10个标志 |
| 43 | `onc_qc_020_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术部位感染标志 |
| 44 | `mrm_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺癌改良根治术手术标志(1=是,0=否) |
| 45 | `bcs_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺癌保乳术手术标志(1=是,0=否) |
| 46 | `alnd_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺癌腋窝淋巴结清扫术手术标志(1=是,0=否) |
| 47 | `incis_c1_surg_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 乳腺癌I类切口手术标志(1=是,0=否) |
| 48 | `mrm_post_path_hr_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 改良根治术后病理高风险标志(1=是,0=否) |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；48 列，主键 encounter_id, hosp_scope_soid, sys_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
