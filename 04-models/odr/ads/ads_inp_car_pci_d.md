# ads_inp_car_pci_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_car_pci_d` |
| 对象类型 | TABLE |
| 表注释 | ADS_car(car)_心血管-经皮冠状动脉介入治疗（PCI）出院质控指标汇总表（关联住院就诊模型） |
| 字段数 | 29 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | ETL执行时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院日） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键（分析维度-出院科室） |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院范围标识 |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统标识 |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 9 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 病区代理键 |
| 10 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医疗组代理键 |
| 11 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 12 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 13 | `car_pci_recv_pat_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受冠脉介入治疗出院患者人数（pci_flag=1，person_id 去重） |
| 14 | `car_pci_recv_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受冠脉介入治疗出院人次（pci_flag=1） |
| 15 | `car_pci_immed_angio_succ_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冠脉介入术后即刻造影成功出院人次（pci_flag=1 且 angio_success_flag=1） |
| 16 | `car_pci_clin_succ_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冠脉介入临床成功出院人次（pci_flag=1 且 clin_success_flag=1） |
| 17 | `car_pci_inp_death_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冠脉介入住院死亡出院人次（pci_flag=1 且 pci_inp_death_flag=1） |
| 18 | `car_pci_severe_comp_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冠脉介入严重并发症出院人次（pci_flag=1 且 pci_comp_flag=1） |
| 19 | `car_pci_pre_dapt_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冠脉介入术前使用DAPT出院人次（pci_flag=1 且 pre_dapt_flag=1） |
| 20 | `car_pci_inp_statin_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 冠脉介入住院期间使用他汀类药物出院人次（pci_flag=1 且 inp_statin_flag=1） |
| 21 | `car_pci_elect_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受择期冠脉介入治疗出院人次（pci_flag=1 且 elect_pci_flag=1） |
| 22 | `car_pci_elect_inp_death_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 择期冠脉介入住院死亡出院人次（pci_flag=1 且 elect_pci_flag=1 且 pci_inp_death_flag=1） |
| 23 | `car_pci_stemi_ppci_within12h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | STEMI发病12h内接受直接PCI出院人次（pci_flag=1 且 stemi_ppci_flag=1 且 ppci_12h_flag=1） |
| 24 | `car_pci_stemi_arrival_within12h_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 发病12小时内到院STEMI出院人次（PCI明细口径：pci_flag=1 且 stemi_ppci_flag=1 且 onset_12h_flag=1；未行PCI的STEMI请用stemi_d） |
| 25 | `car_pci_stemi_ppci_dtd_min_sum` | numeric | — | 19 | 4 | 否 | 否 | — | STEMI直接PCI DTD时间总和（分钟，stemi_ppci_flag=1 时对 pci_dtd_minutes 或到院-导丝时间回算求和） |
| 26 | `car_pci_stemi_ppci_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | STEMI行直接PCI出院人次（pci_flag=1 且 stemi_ppci_flag=1） |
| 27 | `car_pci_nste_risk_strat_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | NSTE ACS PCI后完成危险分层出院人次（pci_flag=1 且 nste_acs_flag=1 且 nste_risk_flag=1） |
| 28 | `car_pci_nste_acs_pci_visit_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接受PCI治疗NSTE ACS出院人次（pci_flag=1 且 nste_acs_flag=1） |
| 29 | `car_pci_stent_qty_sum` | numeric | — | 19 | 0 | 否 | 否 | — | 冠脉介入植入总支架数（pci_flag=1 就诊上对 stent_implant_qty 求和，缺明细时可退化为 stent_flag） |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；29 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
