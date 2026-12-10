# ads_inp_onc_cc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_onc_cc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_肿瘤专业(onc)_宫颈癌住院质量指标汇总表 |
| 字段数 | 39 |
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
| 19 | `cc_1trt_figo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前完成临床FIGO分期的宫颈癌出院人次 |
| 20 | `cc_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次治疗的宫颈癌出院人次 |
| 21 | `cc_1trt_figostrat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前临床FIGO分期检查评估策略符合的宫颈癌出院人次 |
| 22 | `cc_1trt_pathdx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前完成病理诊断的宫颈癌出院人次 |
| 23 | `cc_early_radsurg_lnd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 根治术中接受淋巴结切除的早期宫颈癌出院人次 |
| 24 | `cc_early_radsurg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受根治性手术的早期宫颈癌出院人次 |
| 25 | `cc_surg_highrisk_ccrt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受同步放化疗的术后病理存在高危因素的宫颈癌出院人次 |
| 26 | `cc_surg_highrisk_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后病理存在高危因素的宫颈癌出院人次 |
| 27 | `cc_surg_sedlis_rt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受放疗的术后病理符合Sedlis标准中危因素宫颈癌出院人次 |
| 28 | `cc_surg_sedlis_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后病理符合Sedlis标准中危因素的宫颈癌出院人次 |
| 30 | `cc_adv_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次治疗的中晚期宫颈癌出院人次 |
| 31 | `cc_ebrt_precise_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行精确体外放疗的宫颈癌出院人次 |
| 32 | `cc_ebrt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受体外放疗的宫颈癌出院人次 |
| 33 | `cc_bracht_precise_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 行精确近距离放疗的宫颈癌出院人次 |
| 34 | `cc_bracht_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受近距离放疗的宫颈癌出院人次 |
| 35 | `cc_ccrt_stdreg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 采用标准增敏化疗方案的同步放化疗宫颈癌出院人次 |
| 36 | `cc_ccrt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受同步放化疗的宫颈癌出院人次 |
| 37 | `cc_surg_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生并发症的宫颈癌手术出院人次 |
| 38 | `cc_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 宫颈癌手术出院人次 |
| 39 | `cc_rt_earlycomp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生近期并发症的宫颈癌放疗出院人次 |
| 40 | `cc_rt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 宫颈癌放疗出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；39 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
