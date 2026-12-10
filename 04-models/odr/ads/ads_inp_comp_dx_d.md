# ads_inp_comp_dx_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_comp_dx_d` |
| 对象类型 | TABLE |
| 表注释 | ads_住院并发症质量安全指标表 |
| 字段数 | 66 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 2 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（DISCHARGE_AT） |
| 3 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 4 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型维度键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别维度键 |
| 9 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生维度键 |
| 10 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区维度键 |
| 11 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组维度键 |
| 12 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况维度键 |
| 13 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断维度键 |
| 14 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别维度键 |
| 15 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址省份维度键 |
| 16 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址城市维度键 |
| 17 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址区县维度键 |
| 18 | `pe_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后肺栓塞发生例数 |
| 19 | `dvt_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后深静脉血栓发生例数 |
| 20 | `sepsis_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后脓毒症发生例数 |
| 21 | `hemor_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后出血或血肿发生例数 |
| 22 | `dehisc_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后伤口裂开发生例数 |
| 23 | `sudden_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后猝死发生例数 |
| 24 | `respfail_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后呼吸衰竭发生例数 |
| 25 | `metab_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者术后生理/代谢紊乱发生例数 |
| 26 | `ssinfect_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 与手术/操作相关感染发生例数 |
| 27 | `frgn_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术过程中异物遗留发生例数 |
| 28 | `anescomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者麻醉并发症发生例数 |
| 29 | `pulm_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术患者肺部感染与肺机能不全发生例数 |
| 30 | `punct_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术意外穿刺伤或撕裂伤发生例数 |
| 31 | `aki_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 手术后急性肾衰竭发生例数 |
| 32 | `digestcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 消化系统术后并发症发生例数 |
| 33 | `circcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 循环系统术后并发症发生例数 |
| 34 | `neurocomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 神经系统术后并发症发生例数 |
| 35 | `eyecomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 眼和附器术后并发症发生例数 |
| 36 | `earcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 耳和乳突术后并发症发生例数 |
| 37 | `musccomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 肌肉骨骼系统术后并发症发生例数 |
| 38 | `urocomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 泌尿生殖系统术后并发症发生例数 |
| 39 | `oralcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 口腔术后并发症发生例数 |
| 40 | `implcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 植入物的并发症（不包括脓毒症）发生例数 |
| 41 | `cvimplcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 心脏和血管植入物并发症发生例数 |
| 42 | `guimplcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 泌尿生殖道植入物并发症发生例数 |
| 43 | `ortimplcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 骨科植入物并发症发生例数 |
| 44 | `othimplcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 其他植入物并发症发生例数 |
| 45 | `txcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 移植并发症发生例数 |
| 46 | `raimplcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 再植和截肢并发症发生例数 |
| 47 | `othsurgcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 介入操作与手术后患者其他并发症发生例数 |
| 48 | `neotrauma_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生产伤的新生儿出院患者人次 |
| 49 | `vagdelcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 阴道分娩产妇分娩或产褥期并发症发生例数 |
| 50 | `csdelcomp_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 剖宫产分娩产妇分娩或产褥期并发症发生例数 |
| 51 | `pressinj_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 2期及以上院内压力性损伤新发病例数 |
| 52 | `infusrxn_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生输注反应的出院患者例次 |
| 53 | `trfusrxn_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生输血反应的出院患者例次 |
| 54 | `iatroptx_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发生医源性气胸出院患者人次 |
| 55 | `fallhip_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院患者医院内跌倒/坠床所致髋部骨折发生例数 |
| 56 | `icu_vap_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院ICU患者呼吸机相关性肺炎发生例数 |
| 57 | `icu_clabsi_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院ICU患者血管导管相关性感染发生例数 |
| 58 | `icu_cauti_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院ICU患者导尿管相关性尿路感染发生例数 |
| 59 | `drugae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 临床用药所致的有害效应发生例数 |
| 60 | `abxae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 全身性抗菌药物所致有害效应发生例数 |
| 61 | `dmae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 降血糖药物所致有害效应发生例数 |
| 62 | `chemoae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗肿瘤药物所致有害效应发生例数 |
| 63 | `acoagae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗凝剂所致有害效应发生例数 |
| 64 | `analae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 镇痛药和解热药所致有害效应发生例数 |
| 65 | `cvdae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 心血管系统用药所致有害效应发生例数 |
| 66 | `contae_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | X线造影剂及其他诊断性制剂所致有害效应发生例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；66 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
