# ads_inp_onc_crc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_onc_crc_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_肿瘤专业(onc)_结直肠癌住院质量指标汇总表 |
| 字段数 | 38 |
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
| 19 | `crc_1trt_tnm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前完成临床TNM分期的结直肠癌出院人次 |
| 20 | `crc_1trt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次治疗的结直肠癌出院人次 |
| 21 | `crc_1trt_tnmstrat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次治疗前临床TNM分期检查评估策略符合的结直肠癌出院人次 |
| 22 | `crc_nsurg_pathdx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次非手术治疗前完成病理诊断的结直肠癌出院人次 |
| 23 | `crc_nsurg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受首次非手术治疗的结直肠癌出院人次 |
| 24 | `rc_ladv_surg_neoadj_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受新辅助治疗的首诊局部进展期直肠癌手术出院人次 |
| 25 | `rc_ladv_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受手术治疗的首诊局部进展期直肠癌出院人次 |
| 26 | `crc_tgtimm_gene_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 靶向/免疫治疗前完成基因/分子检测的结直肠癌出院人次 |
| 27 | `crc_tgtimm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受靶向和/或免疫治疗的结直肠癌出院人次 |
| 28 | `crc_surg_noneoadj_lndge12_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 淋巴结清扫≥12枚的结直肠癌手术出院人次 |
| 29 | `crc_surg_noneoadj_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 结直肠癌手术出院人次 |
| 30 | `crc_1dxmeta_1chemo_1lrec_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次化疗采用一线方案的首诊转移性结直肠癌出院人次 |
| 31 | `crc_1dxmeta_1chemo_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 首次接受化疗的首诊转移性结直肠癌出院人次 |
| 32 | `crc_surg_intradth_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中死亡的结直肠癌手术出院人次 |
| 33 | `crc_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受手术治疗的结直肠癌出院人次 |
| 34 | `crc_surg_anastleak_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后C级吻合口瘘的结直肠癌手术出院人次 |
| 35 | `crc_surg_ptnm_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术后完成病理TNM分期的结直肠癌出院人次 |
| 36 | `crc_nsurgtrt_eval_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非手术治疗后完成疗效评价的结直肠癌出院人次 |
| 37 | `crc_nsurgtrt_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受非手术治疗的结直肠癌出院人次 |
| 38 | `crc_surg_unplan2nd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划二次手术的结直肠癌手术出院人次 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；38 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
