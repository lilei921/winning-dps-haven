# ads_inp_onc_lc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_onc_lc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_肿瘤专业(onc)_肺癌住院质量指标汇总表 |
| 字段数 | 40 |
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
| 19 | `lc_1trt_tnm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期的肺癌出院人次 |
| 20 | `lc_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次治疗的肺癌出院人次 |
| 21 | `lc_1trt_tnmstrat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前临床TNM分期检查评估策略符合的肺癌出院人次 |
| 22 | `lc_nsurg_pathdx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次非手术治疗前完成病理诊断的肺癌出院人次 |
| 23 | `lc_nsurg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次非手术治疗的肺癌出院人次 |
| 24 | `lc_surg_ptnm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后完成病理TNM分期的肺癌手术出院人次 |
| 25 | `lc_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肺癌手术出院人次 |
| 26 | `lc_resect_lnd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 切除术中接受淋巴结清扫的肺癌出院人次 |
| 27 | `lc_resect_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行肺癌切除术的出院人次 |
| 28 | `lc_resect_medln_ge3st_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 切除术中纵隔淋巴结清扫≥3站的肺癌出院人次 |
| 29 | `lc_s3_1trt_combo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 初始治疗行综合治疗的III期肺癌出院人次 |
| 30 | `lc_s3_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 初始治疗的III期肺癌出院人次 |
| 31 | `lc_rt_precise_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行精确放疗的肺癌出院人次 |
| 32 | `lc_rt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受放疗的肺癌出院人次 |
| 33 | `lc_s4_1drug_1lrec_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次抗肿瘤药物治疗采用一线推荐方案的Ⅳ期肺癌出院人次 |
| 34 | `lc_s4_1drug_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次接受抗肿瘤药物治疗的Ⅳ期肺癌出院人次 |
| 35 | `lc_tki_genepos_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分子靶向治疗前基因检测驱动基因突变阳性的肺癌出院人次 |
| 36 | `lc_tki_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受分子靶向治疗的肺癌出院人次 |
| 37 | `lc_nsurgtrt_eval_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非手术治疗后完成疗效评价的肺癌出院人次 |
| 38 | `lc_nsurgtrt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受非手术治疗的肺癌出院人次 |
| 39 | `lc_surg_r0_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肿瘤完整切除R0的肺癌手术出院人次 |
| 40 | `lc_surg_dth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后院内死亡的肺癌手术出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；40 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
