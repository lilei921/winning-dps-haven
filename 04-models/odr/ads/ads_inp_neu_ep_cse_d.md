# ads_inp_neu_ep_cse_d

> 核实状态：由 odr-139 MCP 直读数据库 catalog（PostgreSQL 13.4）生成；字段、类型、非空、默认值、主键与注释已核实。未推断业务语义、外键约束与实际分区。

## 基本信息

| 属性 | 内容 |
| --- | --- |
| 模型归属 | ODR（运营决策库） |
| 分层 | ADS |
| 数据库 | `HOSPITAL_CUBEDB_2606_BASE` |
| 数据库类型 | PostgreSQL 13.4 |
| Schema | `odr60` |
| 表名 | `ads_inp_neu_ep_cse_d` |
| 对象类型 | TABLE |
| 表注释 | ads_神经系统(neu)_癫痫与惊厥性癫痫持续状态汇总 |
| 字段数 | 41 |
| 主键 | 无 |

## 字段定义

| 位置 | 字段 | 数据类型 | 长度 | precision | scale | 主键 | 非空 | 默认值 | 注释 |
| ---: | --- | --- | ---: | ---: | ---: | --- | --- | --- | --- |
| 1 | `etl_time` | timestamp without time zone | — | — | — | 否 | 否 | — | 数据加载时间 |
| 2 | `hospital_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医院维度键 |
| 3 | `time_key` | timestamp without time zone | — | — | — | 否 | 否 | — | 时间代理键（出院时间） |
| 4 | `dept_key` | numeric | — | 19 | 0 | 否 | 否 | — | 科室维度键 |
| 5 | `hospital_soid` | character varying | 64 | — | — | 否 | 否 | — | 医院SOID |
| 6 | `sys_soid` | character varying | 64 | — | — | 否 | 否 | — | 系统SOID |
| 7 | `encounter_type_key` | numeric | — | 19 | 0 | 否 | 否 | — | 就诊类型代理键 |
| 8 | `gender_key` | numeric | — | 19 | 0 | 否 | 否 | — | 性别代理键 |
| 9 | `age_segment_key` | numeric | — | 19 | 0 | 否 | 否 | — | 年龄分段代理键 |
| 10 | `doctor_key` | numeric | — | 19 | 0 | 否 | 否 | — | 医生代理键 |
| 11 | `ward_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前病区代理键 |
| 12 | `current_medical_group_key` | numeric | — | 19 | 0 | 否 | 否 | — | 当前医疗组代理键 |
| 13 | `discharge_outcome_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院情况代理键 |
| 14 | `discharge_diag_key` | numeric | — | 19 | 0 | 否 | 否 | — | 出院诊断代理键 |
| 15 | `ep_freq_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 癫痫发作频率记录住院患者例数 |
| 16 | `ep_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院癫痫患者例数 |
| 17 | `ep_3m_aedstd_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 近3月规范服用抗癫痫药物确诊3月及以上住院癫痫患者例数 |
| 18 | `ep_3m_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 确诊3月及以上住院癫痫患者例数 |
| 19 | `ep_aedsae_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 抗癫痫药物严重不良反应住院癫痫患者例数 |
| 20 | `ep_etiex_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 神经影像学及脑电图学检查完成住院癫痫患者例数 |
| 21 | `ep_psyscr_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 精神行为共患病筛查住院癫痫患者例数 |
| 22 | `ep_wca_preg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 每年至少1次接受避孕或妊娠咨询育龄期女性住院癫痫患者例数 |
| 23 | `ep_wca_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 育龄期女性住院癫痫患者例数 |
| 24 | `dth_ep_ele_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 癫痫择期手术后在院死亡例数 |
| 25 | `ep_ele_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院行癫痫择期手术患者例数 |
| 26 | `ep_surg_comp_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 癫痫手术后并发症患者例数 |
| 27 | `ep_surg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院行癫痫手术患者例数 |
| 28 | `ep_surg_path_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 癫痫手术后病理明确患者例数 |
| 29 | `ep_surg_aedcont_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院继续抗癫痫药物癫痫手术患者例数 |
| 30 | `cse_ctrl1h_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 接诊后1小时内发作控制惊厥性癫痫持续状态患者例数 |
| 31 | `cse_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院惊厥性癫痫持续状态患者例数 |
| 32 | `cse_initrx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 初始治疗标准方案惊厥性癫痫持续状态患者例数 |
| 33 | `rcse_anesrx_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 麻醉药物应用难治性惊厥性癫痫持续状态患者例数 |
| 34 | `rcse_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院难治性惊厥性癫痫持续状态患者例数 |
| 35 | `rcse_intub_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 气管插管或机械通气难治性惊厥性癫痫持续状态患者例数 |
| 36 | `cse_eegmon_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院24小时内脑电监测完成惊厥性癫痫持续状态患者例数 |
| 37 | `cse_nimg_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院72小时内神经影像检查完成惊厥性癫痫持续状态患者例数 |
| 38 | `cse_csf_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 入院72小时内脑脊液检查完成惊厥性癫痫持续状态患者例数 |
| 39 | `cse_etiol_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 住院期间病因明确惊厥性癫痫持续状态患者例数 |
| 40 | `dth_cse_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 惊厥性癫痫持续状态在院死亡例数 |
| 41 | `cse_dth30d_cnt` | numeric | — | 19 | 0 | 否 | 否 | — | 出院30天内死亡惊厥性癫痫持续状态患者例数 |

## 来源与核实

- 来源：odr-139 MCP（DBX），数据库 `HOSPITAL_CUBEDB_2606_BASE` / schema `odr60` 的 `pg_catalog` + `information_schema`。
- 查询时间：2026-12-10 16:59；41 列，无主键。
- 未核实项：业务语义、外键/唯一约束、默认值变更历史、分区与物理存储属性。
