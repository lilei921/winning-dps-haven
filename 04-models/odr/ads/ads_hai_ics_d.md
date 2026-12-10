# ads_hai_ics_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_hai_ics_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_医院感染(hai)_医院感染病例确认汇总表（关联住院就诊模型） |
| 字段数 | 44 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（感染确诊时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（当前科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `infection_site_key` | numeric | — | 19 | 0 | 否 | 否 | — | 感染部位代理键 |
| 8 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 9 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 10 | `addr_province_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-省代理键 |
| 11 | `addr_city_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-市代理键 |
| 12 | `addr_county_key` | numeric | — | 19 | 0 | 否 | 否 | — | 地址-县代理键 |
| 13 | `medinsur_category_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医保类别代理键 |
| 14 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前床位医生代理键 |
| 15 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 16 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 17 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 18 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 19 | `hai_ics_hai_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 医院感染病例次数 |
| 20 | `hai_ics_neo_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 新生儿相关病例次数 |
| 21 | `hai_ics_clabsi_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CLABSI病例次数 |
| 22 | `hai_ics_cvc_clabsi_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CVC相关CLABSI病例次数 |
| 23 | `hai_ics_picc_clabsi_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | PICC相关CLABSI病例次数 |
| 24 | `hai_ics_port_clabsi_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 输液港相关CLABSI病例次数 |
| 25 | `hai_ics_umbili_clabsi_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 脐静脉相关CLABSI病例次数 |
| 26 | `hai_ics_vap_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | VAP病例次数 |
| 27 | `hai_ics_cauti_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CAUTI病例次数 |
| 28 | `hai_ics_mdro_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 多重耐药菌感染病例次数 |
| 29 | `hai_ics_miss_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 漏报相关病例次数 |
| 30 | `hai_ics_late_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 迟报相关病例次数 |
| 31 | `hai_ics_hd_inf_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 血透相关感染病例次数 |
| 32 | `hai_ics_mrsa_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | MRSA病例次数 |
| 33 | `hai_ics_vre_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | VRE病例次数 |
| 34 | `hai_ics_crkp_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CRKP病例次数 |
| 35 | `hai_ics_crec_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CREC病例次数 |
| 36 | `hai_ics_crpa_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CRPA病例次数 |
| 37 | `hai_ics_crab_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | CRAB病例次数 |
| 38 | `hai_ics_mdro_strain_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 多重耐药菌株次数合计 |
| 39 | `outp_hai_ics_hd_inf_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 门诊血液透析患者新发感染例次数 |
| 40 | `hai_ics_report_required_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 应报告医院感染病例数 |
| 41 | `hai_ics_report_confirmed_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 医院感染已确认上报病例数 |
| 42 | `hai_ics_dx_etiol_cnt` | numeric | — | 19 | 0 | 否 | 否 | 0 | 医院感染诊断相关病原学送检例数 |
| 43 | `hai_ics_inf_strain_sum` | numeric | — | 19 | 2 | 否 | 否 | 0 | 感染菌株计数合计（来自 DWS.inf_strain_count） |
| 44 | `hai_ics_clabsi_hdcvc_case_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 血液净化用CVC相关血流感染例次数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；44 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
