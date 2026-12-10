# ads_inp_obs_maternal_sh_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_obs_maternal_sh_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_住院(inp)_上海三级妇产评审产妇出院汇总 |
| 字段数 | 66 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 是 | — | 时间代理键（出院） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（出院科室，来自就诊模型current_dept_key） |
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
| 17 | `gw28_cs_preass_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 完成术前评估的分娩孕周≥28周剖宫产产妇人次 |
| 18 | `gw28_cs_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周剖宫产分娩产妇人次 |
| 19 | `gw28_deliv_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周分娩产妇人次 |
| 20 | `nullip_cs_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周初产妇剖宫产分娩人次 |
| 21 | `nullip_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周初产妇分娩人次 |
| 22 | `gw28_cs_mreq_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 孕妇要求剖宫产产妇人次 |
| 23 | `gw28_cs_fdist_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 胎儿窘迫剖宫产产妇人次 |
| 24 | `gw28_cs_tolfail_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 阴道试产失败剖宫产产妇人次 |
| 25 | `gw28_cs_noscar_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 无瘢痕子宫剖宫产产妇人次 |
| 26 | `gw28_cs_abx_norm_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 围手术期预防性抗菌药物使用规范的剖宫产产妇人次 |
| 27 | `gw28_cs_abx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 围手术期使用预防性抗菌药物的剖宫产产妇人次 |
| 28 | `gw28_cs_pph_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周剖宫产产后出血产妇人次 |
| 29 | `gw28_cs_pph_tx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周剖宫产产后出血输血产妇人次 |
| 30 | `cs_comp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产分娩产妇分娩或产褥期并发症发生例数 |
| 31 | `cs_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产分娩出院产妇人次 |
| 32 | `gw28_cs_hyst_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周剖宫产妊娠相关子宫切除产妇人次 |
| 33 | `cs_dth_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产住院死亡产妇人次 |
| 34 | `gw28_cs_reop_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 分娩孕周≥28周剖宫产产后或术后非计划再次手术产妇人次 |
| 35 | `cs_readmit31d_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院后31天内非预期再住院的剖宫产产妇人次 |
| 36 | `cs_cw2_heala_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产Ⅱ类切口甲级愈合产妇人次 |
| 37 | `cs_cw2_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产Ⅱ类切口产妇人次 |
| 38 | `cs_stay_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产出院产妇住院总天数 |
| 39 | `cs_inp_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 剖宫产出院产妇住院费用总额 |
| 40 | `cs_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 剖宫产出院产妇住院药费总额 |
| 41 | `cs_oper_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 剖宫产出院产妇住院手术治疗费用总额 |
| 42 | `cs_dspmat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | 剖宫产出院产妇住院手术用一次性医用材料费用总额 |
| 43 | `vag_anes_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 实施椎管内麻醉的阴道分娩产妇人次 |
| 44 | `vag_deliv_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 阴道分娩产妇人次（不含中转剖宫产） |
| 45 | `preterm_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早产产妇人次 |
| 46 | `early_preterm_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 早期早产产妇人次 |
| 47 | `sev_pph_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重产后出血产妇人次 |
| 48 | `sev_pph_tx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 严重产后出血输血治疗人次 |
| 49 | `mat_dth_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 孕产妇死亡人次 |
| 50 | `preg_hyst_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 妊娠相关子宫切除人次 |
| 51 | `unplan_reop_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 产后或术后非计划再次手术人次 |
| 52 | `hbv_test_peri_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 孕期和（或）产时接受过乙肝检测的产妇人次 |
| 53 | `hbv_gw28_deliv_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HBV政策纳入分娩孕周≥28周分娩产妇人次 |
| 54 | `hbv_test_ante_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 孕期接受至少一次乙肝检测的孕产妇人次 |
| 55 | `hbv_test_early_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 孕早期接受至少一次乙肝检测的孕产妇人次 |
| 56 | `hbv_hvl_avt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 高病毒载量 HBV 感染产妇使用抗病毒治疗人次 |
| 57 | `hbv_hvl_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 所有高病毒载量 HBV 感染产妇人次 |
| 58 | `hbsag_bf_std_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间 HBsAg 阳性产妇规范母乳喂养人次 |
| 59 | `hbsag_bf_elig_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HBsAg 阳性且适宜母乳喂养的产妇人次 |
| 60 | `hbv_edu_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间 HBV 感染孕产妇接受健康教育的人次 |
| 61 | `hbv_stay_day_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HBV感染分娩出院患者占用总床日数 |
| 62 | `hbv_dis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | HBV感染分娩出院患者总人次 |
| 63 | `hbv_inp_amt` | numeric | — | 19 | 4 | 否 | 否 | — | HBV感染分娩出院患者住院总费用 |
| 64 | `hbv_drug_amt` | numeric | — | 19 | 4 | 否 | 否 | — | HBV感染分娩出院患者住院药品总费用 |
| 65 | `hbv_oper_amt` | numeric | — | 19 | 4 | 否 | 否 | — | HBV感染分娩出院患者住院手术治疗总费用 |
| 66 | `hbv_dspmat_amt` | numeric | — | 19 | 4 | 否 | 否 | — | HBV感染分娩出院患者住院手术用一次性医用材料总费用 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；66 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
