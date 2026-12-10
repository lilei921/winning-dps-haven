# ads_inp_discharge_qc_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_discharge_qc_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院(inp)_出院病例质量汇总表 |
| 字段数 | 47 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `vte_assess_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受VTE风险评估的出院患者人次 |
| 2 | `vte_prevent_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 采取VTE恰当预防措施的出院患者人次 |
| 3 | `vte_highrisk_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | VTE风险评估为高危和/或中危出院患者人次 |
| 4 | `reop48h_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后48小时内非预期重返手术室再次手术例数 |
| 5 | `reop31d_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后31天内非预期重返手术室再次手术例数 |
| 6 | `death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院总死亡患者人数 |
| 7 | `neo_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 新生儿住院死亡人数 |
| 8 | `neo_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 新生儿出院患者人次 |
| 9 | `surg_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者住院死亡人数 |
| 10 | `readmit31d_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院后0-31天非预期再住院患者人次 |
| 11 | `alive_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非死亡出院人次 |
| 12 | `transfusion_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受输血出院人次 |
| 13 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 14 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 15 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 16 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 17 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 18 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 19 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 20 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 21 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 22 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 23 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 24 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 25 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 26 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 27 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 28 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 29 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 30 | `nursing_level_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院护理级别维度键 |
| 31 | `senior_round_norm_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 查房记录规范完整病例数 |
| 32 | `unplanned_surgery_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划手术人次 |
| 33 | `surgery_discharge_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院手术患者人次 |
| 34 | `surgery_nursing_lv1_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者特级/一级护理出院数 |
| 35 | `replan_diff_discuss_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划再次住院/手术疑难讨论数 |
| 36 | `replan_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划再次住院/手术数 |
| 37 | `replan_diff_record_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 非计划再次住院/手术疑难讨论记录完整数 |
| 38 | `high_cost_diff_discuss_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 高额费用患者疑难讨论数 |
| 39 | `high_cost_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 高额异常费用患者数 |
| 40 | `surgery_lv4_comp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 四级手术并发症人次 |
| 41 | `surgery_lv4_discharge_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 四级手术出院人次 |
| 42 | `surgery_lv3_comp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 三级手术并发症人次 |
| 43 | `surgery_lv3_discharge_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 三级手术出院人次 |
| 44 | `intraop_auto_bld_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中自体血回输出院人次 |
| 45 | `intraop_bld_disch_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术中输血出院人次 |
| 46 | `bf_maintained_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院患者中持续母乳喂养的6个月内患儿数（6个月内标志=是 且 入院母乳喂养标志=是 且 出院持续母乳喂养标志=是） |
| 47 | `bf_admission_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院患者中入院时母乳喂养的6个月内患儿数（6个月内标志=是 且 入院母乳喂养标志=是） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；47 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
