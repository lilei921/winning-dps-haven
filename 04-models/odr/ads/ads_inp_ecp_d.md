# ads_inp_ecp_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_ecp_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_异位妊娠手术出院质控汇总 |
| 字段数 | 45 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（来自就诊模型current_dept_key） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 8 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 9 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 10 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 11 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 13 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 主治医生代理键 |
| 14 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 15 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 16 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 17 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 18 | `ecp_diagevid_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病史中记录诊断依据的异位妊娠出院患者人次 |
| 19 | `ecp_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 异位妊娠手术出院患者总人次 |
| 20 | `ecp_indrec_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病史中记录手术指征的异位妊娠手术出院患者人次 |
| 21 | `ecp_preexam_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 及时完成术前检查的异位妊娠患者人次 |
| 22 | `ecp_prelab_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前完善血常规凝血功能血型检查的异位妊娠手术出院患者人次 |
| 23 | `ecp_preass_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前评估完整的异位妊娠患者人次 |
| 24 | `ecp_mdt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 经 MDT 进行手术治疗的特殊部位异位妊娠患者人次 |
| 25 | `ecp_specneed_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 需要手术治疗的特殊部位异位妊娠患者人次 |
| 26 | `ecp_docqual_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 医师执业证及手术资质符合的异位妊娠手术出院患者人次 |
| 27 | `ecp_altcons_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前谈话含替代方案可行性及风险告知的异位妊娠手术出院患者人次 |
| 28 | `ecp_opcons_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 术前谈话含手术具体方案告知的异位妊娠手术出院患者人次 |
| 29 | `ecp_oprec_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术记录完整规范的异位妊娠患者人次 |
| 30 | `ecp_pep_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 保守手术后发生持续性异位妊娠的患者人次 |
| 31 | `ecp_cons_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 异位妊娠保守手术患者人次 |
| 32 | `ecp_path_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 病理报告记录完整的异位妊娠手术患者人次 |
| 33 | `ecp_edu_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院小结中包含完整规范出院告知内容的患者人次 |
| 34 | `ecp_death_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 因异位妊娠死亡的出院患者人次 |
| 35 | `ecp_rescue_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抢救成功的异位妊娠休克患者人次 |
| 36 | `ecp_shock_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 休克的异位妊娠患者人次 |
| 37 | `ecp_neg_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术中未发现明显病灶的患者人次 |
| 38 | `ecp_delay_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 有手术指征未及时手术导致休克的异位妊娠患者人次 |
| 39 | `ecp_cspearly_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 孕早期安全终止妊娠的剖宫产切口妊娠出院患者人次 |
| 40 | `ecp_csp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产切口妊娠手术出院患者人次 |
| 41 | `ecp_stay_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 异位妊娠手术出院患者占用总床日数 |
| 42 | `ecp_inp_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 异位妊娠手术出院患者住院总费用 |
| 43 | `ecp_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 异位妊娠手术出院患者住院药品总费用 |
| 44 | `ecp_oper_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 异位妊娠手术出院患者住院手术治疗总费用 |
| 45 | `ecp_dspmat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 异位妊娠手术出院患者住院手术用一次性医用材料总费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；45 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
