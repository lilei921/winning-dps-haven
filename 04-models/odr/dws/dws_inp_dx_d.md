# dws_inp_dx_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | DWS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `dws_inp_dx_d` |
| 对象类型 | TABLE |
| 表注释 | dws_住院(INP)_诊断事实模型 |
| 字段数 | 70 |
| 主键 | `dx_id`, `encounter_id`, `sys_soid`, `hosp_scope_soid` |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `hosp_scope_soid` | character varying | 64 | — | — | 是 | 是 | — | 医疗机构SOID |
| 2 | `sys_soid` | character varying | 64 | — | — | 是 | 是 | — | 系统SOID |
| 3 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗机构代理键 |
| 4 | `hospital_no` | character varying | 64 | — | — | 否 | 否 | — | 医院代码 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `source_etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 源表时间戳 |
| 7 | `sys_data_source` | character varying | 64 | — | — | 否 | 否 | — | 业务数据来源 |
| 8 | `is_del` | numeric | — | 4 | 0 | 否 | 否 | — | 逻辑删除标志 |
| 9 | `created_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 创建时间 |
| 10 | `modified_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 最后修改时间 |
| 11 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 12 | `encounter_id` | character varying | 64 | — | — | 是 | 是 | — | 就诊标识 |
| 13 | `person_id` | character varying | 64 | — | — | 否 | 否 | — | 患者标识 |
| 14 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 15 | `dx_id` | character varying | 64 | — | — | 是 | 是 | — | 诊断标识 |
| 16 | `discharged_at` | timestamp without time zone | — | — | — | 否 | 否 | — | 出院时间 |
| 17 | `dx_date` | timestamp without time zone | — | — | — | 否 | 否 | — | 诊断时间 |
| 18 | `dx_no` | character varying | 256 | — | — | 否 | 否 | — | 诊断编码 |
| 19 | `dx_name` | character varying | 256 | — | — | 否 | 否 | — | 诊断名称 |
| 20 | `admission_condition_code` | character varying | 64 | — | — | 否 | 否 | — | 入院病情代码 |
| 21 | `no_on_admission_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 入院病情无标志 |
| 22 | `surgery_patient_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者标志 |
| 23 | `pe_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后肺栓塞发生标志 |
| 24 | `dvt_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后深静脉血栓发生标志 |
| 25 | `sepsis_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后脓毒症发生标志 |
| 26 | `hemor_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后出血或血肿发生标志 |
| 27 | `dehisc_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后伤口裂开发生标志 |
| 28 | `sudden_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后猝死发生标志 |
| 29 | `respfail_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后呼吸衰竭发生标志 |
| 30 | `metab_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者术后生理/代谢紊乱发生标志 |
| 31 | `ssinfect_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 与手术/操作相关感染发生标志 |
| 32 | `frgn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术过程中异物遗留发生标志 |
| 33 | `anescomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者麻醉并发症发生标志 |
| 34 | `pulm_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术患者肺部感染与肺机能不全发生标志 |
| 35 | `punct_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术意外穿刺伤或撕裂伤发生标志 |
| 36 | `aki_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 手术后急性肾衰竭发生标志 |
| 38 | `circcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 循环系统术后并发症发生标志 |
| 39 | `neurocomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 神经系统术后并发症发生标志 |
| 40 | `eyecomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 眼和附器术后并发症发生标志 |
| 41 | `earcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 耳和乳突术后并发症发生标志 |
| 42 | `musccomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 肌肉骨骼系统术后并发症发生标志 |
| 43 | `urocomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 泌尿生殖系统术后并发症发生标志 |
| 44 | `oralcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 口腔术后并发症发生标志 |
| 45 | `implcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 植入物的并发症（不包括脓毒症）发生标志 |
| 46 | `cvimplcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心脏和血管植入物并发症发生标志 |
| 47 | `guimplcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 泌尿生殖道植入物并发症发生标志 |
| 48 | `ortimplcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 骨科植入物并发症发生标志 |
| 49 | `othimplcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 其他植入物并发症发生标志 |
| 50 | `txcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 移植并发症发生标志 |
| 51 | `raimplcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 再植和截肢并发症发生标志 |
| 52 | `othsurgcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 介入操作与手术后患者其他并发症发生标志 |
| 53 | `neotrauma_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发生产伤的新生儿标志 |
| 54 | `vagdelcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 阴道分娩产妇分娩或产褥期并发症发生标志 |
| 55 | `csdelcomp_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 剖宫产分娩产妇分娩或产褥期并发症发生标志 |
| 56 | `pressinj_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 2期及以上院内压力性损伤新发标志 |
| 57 | `infusrxn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发生输注反应的出院患者标志 |
| 58 | `trfusrxn_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发生输血反应的出院患者标志 |
| 59 | `iatroptx_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 发生医源性气胸标志 |
| 60 | `fallhip_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院患者医院内跌倒/坠床所致髋部骨折发生标志 |
| 61 | `icu_vap_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院ICU患者呼吸机相关性肺炎发生标志 |
| 62 | `icu_clabsi_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院ICU患者血管导管相关性感染发生标志 |
| 63 | `icu_cauti_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 住院ICU患者导尿管相关性尿路感染发生标志 |
| 64 | `drugae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 临床用药所致的有害效应发生标志 |
| 65 | `abxae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 全身性抗菌药物所致有害效应发生标志 |
| 66 | `dmae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 降血糖药物所致有害效应发生标志 |
| 67 | `chemoae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗肿瘤药物所致有害效应发生标志 |
| 68 | `acoagae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 抗凝剂所致有害效应发生标志 |
| 69 | `analae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 镇痛药和解热药所致有害效应发生标志 |
| 70 | `cvdae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | 心血管系统用药所致有害效应发生标志 |
| 71 | `contae_flag` | numeric | — | 4 | 0 | 否 | 否 | — | X线造影剂及其他诊断性制剂所致有害效应发生标志 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；70 列，主键 dx_id, encounter_id, sys_soid, hosp_scope_soid。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
