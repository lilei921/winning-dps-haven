# ads_inp_onc_bc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_onc_bc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_肿瘤专业(onc)_乳腺癌住院质量指标汇总表 |
| 字段数 | 41 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室代理键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `age_segment_key` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄段代理键 |
| 10 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 11 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 12 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 13 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 14 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前主治医生代理键 |
| 15 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 16 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 17 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 18 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 19 | `bc_1trt_tnm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期的乳腺癌出院人次 |
| 20 | `bc_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次治疗的乳腺癌出院人次 |
| 21 | `bc_1trt_tnmstrat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前临床TNM分期检查评估策略符合的乳腺癌出院人次 |
| 22 | `bc_nsurg_pathdx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次非手术治疗前完成病理诊断的乳腺癌出院人次 |
| 23 | `bc_nsurg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次非手术治疗的乳腺癌出院人次 |
| 24 | `bc_early_surg_sln_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行前哨淋巴结活检的早期乳腺癌手术出院人次 |
| 25 | `bc_early_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早期乳腺癌手术出院人次 |
| 26 | `bc_bcs_rt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 保乳术后行放疗的乳腺癌出院人次 |
| 27 | `bc_bcs_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌保乳术出院人次 |
| 28 | `bc_mrm_rt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 改良根治术后行放疗的乳腺癌出院人次 |
| 29 | `bc_mrm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌改良根治术出院人次 |
| 30 | `bc_labc_neoadj_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受新辅助治疗的局部晚期乳腺癌出院人次 |
| 31 | `bc_labc_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 局部晚期乳腺癌出院人次 |
| 32 | `bc_advm1_1trt_systrt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗接受全身系统性治疗的晚期转移性乳腺癌出院人次 |
| 33 | `bc_advm1_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗的晚期转移性乳腺癌出院人次 |
| 34 | `bc_surg_hrpos_endo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后接受辅助内分泌治疗的激素受体阳性乳腺癌出院人次 |
| 35 | `bc_surg_hrpos_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后激素受体阳性乳腺癌出院人次 |
| 36 | `bc_her2tgt_her2pos_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗HER-2靶向治疗且HER-2阳性的乳腺癌出院人次 |
| 37 | `bc_her2tgt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受抗HER-2靶向治疗的乳腺癌出院人次 |
| 38 | `bc_alnd_ge10_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 腋窝淋巴结清扫≥10个的乳腺癌出院人次 |
| 39 | `bc_alnd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行腋窝淋巴结清扫术的乳腺癌出院人次 |
| 40 | `bc_ic1_ssi_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生I类切口手术部位感染的乳腺癌出院人次 |
| 41 | `bc_ic1_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 乳腺癌I类切口手术出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
