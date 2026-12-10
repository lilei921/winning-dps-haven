# ads_inp_onc_ec_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_onc_ec_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_肿瘤专业(onc)_食管癌住院质量指标汇总表 |
| 字段数 | 36 |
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
| 19 | `ec_1trt_tnm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期的食管癌出院人次 |
| 20 | `ec_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次治疗的食管癌出院人次 |
| 21 | `ec_1trt_tnmstrat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前临床TNM分期检查评估策略符合的食管癌出院人次 |
| 22 | `ec_1trt_pathdx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次抗肿瘤治疗前完成病理诊断的食管癌出院人次 |
| 23 | `egj_siewert_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成Siewert分型的食管胃交界部癌出院人次 |
| 24 | `egj_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 食管胃交界部癌出院人次 |
| 25 | `ec_neoadj_surg_stgeval_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 新辅助后手术前完成分期评估的食管癌出院人次 |
| 26 | `ec_neoadj_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 新辅助治疗后接受手术的食管癌出院人次 |
| 27 | `ec_ladv_neoadj_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | T3-4N0/T1-4aN+期行新辅助治疗的食管癌出院人次 |
| 28 | `ec_ladv_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | T3-4N0/T1-4aN+期食管癌出院人次 |
| 29 | `ec_radsurg_lndge15_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 根治性手术淋巴结清扫≥15枚的食管癌出院人次 |
| 30 | `ec_radsurg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受根治性手术的食管癌出院人次 |
| 31 | `ecegj_adv_1drug_her2_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次抗肿瘤药物治疗前完成HER-2检测的晚期食管/食管胃交界部腺癌出院人次 |
| 32 | `ecegj_adv_1drug_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次接受抗肿瘤药物治疗的晚期食管/食管胃交界部腺癌出院人次 |
| 33 | `ec_rt_prec_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行精确放疗的食管癌出院人次 |
| 34 | `ec_rt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受放疗的食管癌出院人次 |
| 35 | `ec_radrt_dosege50_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 根治性放疗剂量≥50Gy的食管癌出院人次 |
| 36 | `ec_radrt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 拟行根治性放疗的食管癌出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；36 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
